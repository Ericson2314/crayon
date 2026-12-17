#!/usr/bin/env python3
"""Lay out a crayon's alignment along a guide line: tangents and spiral-arc-spiral curves
through the guide's corners, from a start tie, as the `elements` of a design module.

    plan.py <spec.json>

The spec (JSON):
  osm         the crayon's osm_rail.json
  guide       the guide: [[lon, lat], ...] in the direction of travel (e.g. a proposal's
              drawn line), a file of them (as `abb.py guide` writes), or
              {"geojson": path, "name": feature name, "reverse": bool}
  start       {"way": id, "node": [lon, lat], "track": n} the reference start tie, or
              {"point": [lon, lat], "bearing": deg} a free start
  tracks      tracks in the band (default 2); spacing: metres between them
  end         "terminal" (default: run to the guide's end, plus `overrun` metres) or "fit"
              (the last straight, curve and tangent left to the fit onto an end tie)
  overrun     metres of straight past the guide's end at a terminal (default 60)
  tolerance   metres the simplified guide may stray from the drawn one (default 12)
  radii       the radii to try, largest first (default 3000 down to `minRadius`)
  minRadius   the tightest curve allowed (default 150, a subway's)
  cornerRadii {"k": R or [R, ...]}: the radius (or the radii to try, largest first) at corner
              k, as numbered in the output, in place of `radii` (e.g. to keep a platform off a
              curve)
  spiral      spiral length for curves of 600 m or more (default 60; 40 below)
  stations    [[name, [lon, lat]], ...]: reports how far each is off the line and how much
              straight it has either side
  startStraight  metres of straight kept after the start, where the test measures the
              slope at the tie (default 20)

It prints the elements (Lean), the corners with their turns and radii, and how far the
laid-out line strays from the guide. The frame is the tool's: metres around the start, as
`Crayon/Frame.lean`. A crayon's design is still the Lean module; this only fills in numbers.
"""
import json, math, sys

def frame(lon0, lat0):
    mLat = 111320.0; mLon = 111320.0 * math.cos(math.radians(lat0))
    return (lambda p: ((p[0] - lon0) * mLon, (p[1] - lat0) * mLat),
            lambda q: (lon0 + q[0] / mLon, lat0 + q[1] / mLat))

def bearing(a, b): return math.degrees(math.atan2(b[0] - a[0], b[1] - a[1])) % 360
def unit(brg): return (math.sin(math.radians(brg)), math.cos(math.radians(brg)))
def turn(b1, b2): return ((b2 - b1 + 180) % 360) - 180

def rdp(pts, tol):
    if len(pts) < 3: return pts
    a, b = pts[0], pts[-1]; dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy) or 1e-9
    d = [abs((p[0] - a[0]) * dy - (p[1] - a[1]) * dx) / L for p in pts[1:-1]]
    i = max(range(len(d)), key=d.__getitem__)
    if d[i] <= tol: return [a, b]
    return rdp(pts[:i + 2], tol)[:-1] + rdp(pts[i + 1:], tol)

def intersect(p, u, q, v):
    den = u[0] * v[1] - u[1] * v[0]
    if abs(den) < 1e-9: return None
    t = ((q[0] - p[0]) * v[1] - (q[1] - p[1]) * v[0]) / den
    return (p[0] + t * u[0], p[1] + t * u[1]), t

def tangentDistance(R, Ls, D):
    p = Ls * Ls / (24 * R); k = Ls / 2 - Ls ** 3 / (240 * R * R)
    return (R + p) * math.tan(math.radians(abs(D)) / 2) + k

def load_guide(g):
    if isinstance(g, list): return g
    if isinstance(g, str): return json.load(open(g))   # a file of [[lon, lat], ...], as `abb.py guide` writes
    fc = json.load(open(g["geojson"]))
    for f in fc["features"]:
        if f["properties"].get("Name", "").strip() == g["name"]:
            geom = f["geometry"]
            cs = geom["coordinates"] if geom["type"] == "LineString" else [c for part in geom["coordinates"] for c in part]
            cs = [c[:2] for c in cs]
            return cs[::-1] if g.get("reverse") else cs
    raise SystemExit(f"no guide {g['name']}")

def main(spec):
    osm = json.load(open(spec["osm"]))
    ways = {e["id"]: e for e in osm["elements"] if e["type"] == "way"}
    guide = load_guide(spec["guide"])
    tracks = spec.get("tracks", 2); spacing = spec["spacing"]
    offsets = [(i - (tracks - 1) / 2) * spacing for i in range(tracks)]   # left positive, track 1 rightmost
    st = spec["start"]
    if "way" in st:
        node = st["node"]; toXY, toLL = frame(*node)
        g = [(p["lon"], p["lat"]) for p in ways[st["way"]]["geometry"]]
        i = min(range(len(g)), key=lambda k: math.dist(g[k], node))
        # the way's direction at the node, turned towards the guide (as the fitter's start tie)
        a, b = (g[i], g[i + 1]) if i + 1 < len(g) else (g[i - 1], g[i])
        brg = bearing(toXY(a), toXY(b))
        towards = bearing(toXY(node), toXY(guide[min(len(guide) - 1, 1)]))
        if abs(turn(brg, towards)) > 90: brg = (brg + 180) % 360
        # the segment ahead of the node in our direction (as the fitter takes it)
        # (at the way's end node, leaving off its end: the last segment, continued)
        ahead = (g[i], g[i + 1]) if (i + 1 < len(g) and abs(turn(bearing(toXY(g[i]), toXY(g[i + 1])), brg)) < 90) else \
            ((g[i], g[i - 1]) if i > 0 and abs(turn(bearing(toXY(g[i]), toXY(g[i - 1])), brg)) < 90 else
             ((g[i - 1], g[i]) if i > 0 else (g[i], g[i + 1])))
        brg = bearing(toXY(ahead[0]), toXY(ahead[1]))
        d = offsets[st.get("track", 1) - 1]; u = unit(brg)
        n = toXY(node)
        c0 = (n[0] + d * u[1], n[1] - d * u[0])   # the centreline: the reference track shifted right by d
    else:
        toXY, toLL = frame(*st["point"]); c0 = (0.0, 0.0); brg = st["bearing"]
    G = [toXY(p) for p in guide]
    # start the guide where it passes the start
    j = min(range(len(G)), key=lambda k: math.dist(G[k], c0))
    G = [p for p in G[j:] if math.dist(p, c0) > 1.0]
    simp = rdp(G, spec.get("tolerance", 12.0))
    # the lines: the start ray, then the simplified guide's segments
    lines = [(c0, unit(brg))]
    for a, b in zip(simp, simp[1:]):
        lines.append((a, unit(bearing(a, b))))
    # corners: consecutive lines' intersections, dropping near-straight ones
    corners = []; cur = lines[0]
    for ln in lines[1:]:
        D = turn(math.degrees(math.atan2(cur[1][0], cur[1][1])), math.degrees(math.atan2(ln[1][0], ln[1][1])))
        if abs(D) < 0.3: continue
        hit = intersect(cur[0], cur[1], ln[0], ln[1])
        if hit is None or hit[1] < -1.0: continue
        corners.append((hit[0], D, math.degrees(math.atan2(ln[1][0], ln[1][1])) % 360)); cur = ln
    endPt = simp[-1]
    # the straights between corners, and so how much tangent each curve may take
    pts = [c0] + [c[0] for c in corners] + [endPt]
    seg = [math.dist(a, b) for a, b in zip(pts, pts[1:])]
    minR = spec.get("minRadius", 150.0)
    radii = spec.get("radii") or [r for r in [3000, 2500, 2000, 1500, 1200, 1000, 900, 800, 700, 600, 500, 450, 400, 350, 300, 250, 220, 200, 180, 160, 150, 130, 120, 110, 100] if r >= minR]
    # each curve may take what the previous curve left of the straight before it, and half the
    # straight after it (all of it if it is the last)
    chosen = []
    for k, (pi, D, _) in enumerate(corners):
        before = seg[k] - (chosen[-1][3] if chosen else spec.get("startStraight", 20.0))
        after = seg[k + 1] if k == len(corners) - 1 else seg[k + 1] / 2
        budget = min(before, after)
        pick = None
        rs = spec.get("cornerRadii", {}).get(str(k), radii)
        for R in (rs if isinstance(rs, list) else [rs]):
            Ls = spec.get("spiral", 60.0) if R >= 600 else 40.0
            Ls = min(Ls, R * math.radians(abs(D)))   # no negative arc
            T = tangentDistance(R, Ls, D)
            if T <= budget: pick = (R, Ls, D, T); break
        if pick is None:
            R = radii[-1]; Ls = min(40.0, R * math.radians(abs(D))); pick = (R, Ls, D, tangentDistance(R, Ls, D))
            print(f"-- WARNING corner {k}: even R {R} needs {pick[3]:.0f} m of tangent, {budget:.0f} m available", file=sys.stderr)
        chosen.append(pick)
    els = []; prevT = 0.0
    for k, ((pi, D, b2), (R, Ls, _, T)) in enumerate(zip(corners, chosen)):
        els.append(("tangent", seg[k] - prevT - T))
        els.append(("curve", R if D < 0 else -R, Ls, R * math.radians(abs(D)) - Ls, D))
        prevT = T
    els.append(("tangent", seg[-1] - prevT + (spec.get("overrun", 60.0) if spec.get("end", "terminal") == "terminal" else 0.0)))
    fitEnd = spec.get("end", "terminal") == "fit"
    out = []
    for n, e in enumerate(els):
        last3 = fitEnd and n >= len(els) - 3
        if e[0] == "tangent":
            out.append(f"    .tangent {'.fit' if last3 else f'{e[1]:.3f}'},")
        else:
            r = f"({e[1]:.0f})" if e[1] < 0 else f"{e[1]:.0f}"
            out.append(f"    .curve {r} {e[2]:.0f} {'.fit' if last3 else f'{e[3]:.3f}'},   -- {'left' if e[4] < 0 else 'right'} {abs(e[4]):.1f}°")
    out[-1] = out[-1].replace(",", "]", 1) if out[-1].rstrip().endswith(",") else out[-1].replace(",   --", "]   --", 1)
    print("  elements := [\n" + "\n".join(out))
    print(f"-- start {toLL(c0)} bearing {brg:.4f}")
    for k, ((pi, D, _), (R, Ls, _, T)) in enumerate(zip(corners, chosen)):
        print(f"-- corner {k}: {toLL(pi)} turn {D:+.2f}° R {R} spiral {Ls:.0f} tangent {T:.0f} m")
    # how far the guide's drawn points are from the laid-out line (as straights between the corners)
    worst = 0.0
    for p in G:
        best = min(abs((p[0] - a[0]) * (b[1] - a[1]) - (p[1] - a[1]) * (b[0] - a[0])) / max(1e-9, math.dist(a, b))
                   if 0 <= ((p[0] - a[0]) * (b[0] - a[0]) + (p[1] - a[1]) * (b[1] - a[1])) <= math.dist(a, b) ** 2 else min(math.dist(p, a), math.dist(p, b))
                   for a, b in zip(pts, pts[1:]))
        worst = max(worst, best)
    print(f"-- the guide strays at most {worst:.0f} m from the straights; length {sum(seg):.0f} m")
    # the stations: how far each is off the line, and how much straight it has either way
    # (a 183 m platform needs about 110 m clear of the curves either side of its centre)
    Ts = [0.0] + [c[3] for c in chosen]
    for name, ll in spec.get("stations", []):
        p = toXY(ll); best = None
        for k, (a, b) in enumerate(zip(pts, pts[1:])):
            L = math.dist(a, b); u = ((b[0] - a[0]) / L, (b[1] - a[1]) / L)
            s = (p[0] - a[0]) * u[0] + (p[1] - a[1]) * u[1]
            off = (p[0] - a[0]) * u[1] - (p[1] - a[1]) * u[0]   # positive: right of the line
            if not -50 <= s <= L + 50: continue
            past = 0.0 if fitEnd else spec.get("overrun", 60.0)   # the straight past a terminal
            clear = min(s - Ts[k], L - (Ts[k + 1] if k + 1 < len(Ts) else -past) - s)
            if best is None or abs(off) < abs(best[1]): best = (k, off, clear, s)
        if best is None: print(f"-- station {name}: not along the line"); continue
        k, off, clear, s = best
        print(f"-- station {name}: on straight {k}, {off:+.0f} m off (right +), {clear:.0f} m clear of the curves"
              + ("" if clear >= 110 else "  WARNING: platform on a curve"))

if __name__ == "__main__":
    main(json.load(open(sys.argv[1])))
