"""Render alignment.py as lirr_reroute.geojson (WGS84), in OpenRailwayMap's overlay format:
one way per track, the station and platforms, each naming the tile layer whose style draws it,
and `hides`, the existing tracks the proposal replaces. Also writes lirr_reroute.link, a link
to an OpenRailwayMap instance with the gzipped GeoJSON in its URL.

    python3 export.py [instance URL, default https://openrailwaymap.app]
"""
import base64, gzip, json, math, sys, urllib.parse
import crayon as G
from crayon import to_xy, to_lonlat, offsets, replaced_ways
from alignment import alignments, station, track_spacing, extras

# --- station: platforms in Woodside's pattern, and the track spacing that makes room for them ---
def track_offset_base(n, main):
    o = offsets(main["tracks"])
    if n <= main["tracks"]: return o[n - 1]
    branch = next(b for b in alignments.values() if b.get("diverges_from", {}).get("alignment") == station["on"])
    div = branch["diverges_from"]; side = -1 if div["side"] == "east" else 1
    return side * ((main["tracks"] - 1) / 2 * track_spacing + (n - main["tracks"]) * track_spacing)

def station_shifts():
    """extra lateral offset per track through the station (metres, left positive), for island platforms"""
    main = alignments[station["on"]]; shifts = {}
    for pf in station.get("platforms", []):
        if "between" not in pf: continue
        a, b = pf["between"]; need = pf["width"] + 2 * station["edge_gap"]
        oa, ob = track_offset_base(a, main), track_offset_base(b, main)
        gap = abs(oa - ob)
        if gap < need:   # move track b (and everything beyond it on that side) outwards
            direction = 1 if ob > oa else -1
            for n in range(1, main["tracks"] + 3):
                on = track_offset_base(n, main)
                if (on - oa) * direction >= (ob - oa) * direction - 1e-9 and n != a:
                    shifts[n] = shifts.get(n, 0) + direction * (need - gap)
    return shifts
_shifts = station_shifts()
def station_shift(n): return _shifts.get(n, 0.0)

_station_s = None
def station_taper(s):
    """0 outside the station, 1 on the platforms, cosine ramps over `taper` before and after"""
    if _station_s is None: return 0.0
    half = station["length"] / 2; tp = station["taper"]; ds = abs(s - _station_s)
    if ds <= half: return 1.0
    if ds >= half + tp: return 0.0
    return 0.5 * (1 + math.cos(math.pi * (ds - half) / tp))

def offset_profile(points, d_of_s):
    res = []
    for k, (x, y, bearing, _) in enumerate(points):
        d = d_of_s(k * G.STEP); theta = math.radians(90 - bearing)
        res.append((x - d * math.sin(theta), y + d * math.cos(theta)))
    return res

traced, tracks = {}, {}
# through alignments first, then the ones diverging from them
order = [a for a in alignments if "diverges_from" not in alignments[a]] + [a for a in alignments if "diverges_from" in alignments[a]]
for name in order:
    a = alignments[name]
    if "diverges_from" not in a:
        pts = G.trace(to_xy(*a["start"]), a["bearing"], a["elements"])
        traced[name] = pts
        if name == station["on"]: _station_s = G.chainage_of(pts, to_xy(*station["near"]))[0]
        tracks[name] = [(n + 1, offset_profile(pts, lambda s, d=d, n=n: d + station_shift(n + 1) * station_taper(s))) for n, d in enumerate(offsets(a["tracks"]))]
    else:
        div = a["diverges_from"]; parent = alignments[div["alignment"]]; ppts = traced[div["alignment"]]
        # divergence chainage: exact ("at", written by fit.py) or the nearest point to "near"
        s = div["at"] if "at" in div else G.chainage_of(ppts, to_xy(*div["near"]))[0]
        i = int(round(s / G.STEP))
        x, y, bearing = G.point_at(ppts, s)
        if div.get("reverse"): bearing = (bearing + 180) % 360
        pts = G.trace((x, y), bearing, a["elements"])
        traced[name] = pts
        # the branch's own tracks: numbered beyond the parent's, so they lie outside its
        # outermost track; from the parent's end (Harold) to the divergence they run
        # parallel to the parent alignment, then follow the branch's own elements
        # positive offsets are to the left of the direction of travel; the parent runs
        # roughly north here, so east is negative. The branch's tracks sit outside the
        # parent's outermost track on the given side, and are numbered after the parent's.
        outer = (parent["tracks"] - 1) / 2 * track_spacing
        side = -1 if div["side"] == "east" else 1
        sign = -1 if div.get("reverse") else 1
        tracks[name] = []
        for k in range(div["tracks"]):
            d = side * (outer + (k + 1) * track_spacing)
            # through the station the pair moves outwards to make room for the island platform
            parallel = offset_profile(ppts[i:], lambda s, d=d: d + station_shift(parent["tracks"] + k + 1) * station_taper(s + i * G.STEP))
            own = G.offset(pts, sign * d)
            tracks[name].append((parent["tracks"] + k + 1, parallel[::-1] + own[1:]))
        print(f"{name}: diverges from {div['alignment']} at chainage {s:.0f} m, bearing {bearing:.1f}°")
    print(f"{name}: length {len(pts) * G.STEP:.0f} m, end bearing {pts[-1][2]:.1f}°, minimum radius {G.min_radius(a['elements']):.0f} m, end at {to_lonlat(pts[-1][0], pts[-1][1])}")

# --- tails: at a through alignment's end tie, tracks with their own node leave the band on a
#     curve + tangent onto their own way (the ladder into the existing tracks)
# radii a tail tries, gentlest first; a gentler curve wins over a later start
RADII = (3000.0, 2000.0, 1500.0, 1000.0, 700.0, 500.0, 350.0, 250.0)

def tail(points, node, way, spiral=40.0, n_back=None, leave=0.0):
    """replace the end of `points` (a track polyline in xy) with a reverse curve and a tangent
    that end exactly on `node` along `way`. The tail starts as late as possible (but at least
    `leave` metres before the end of `points`): the track stays
    parallel to its neighbours in the band until it has to leave, and leaves on the gentlest
    radius (1500 m) that still works; only if no start point works does the radius tighten."""
    nx, ny = to_xy(*node)
    wpts = [to_xy(*q) for q in G.way_nodes(way)]; k = min(range(len(wpts)), key=lambda j: math.dist(wpts[j], (nx, ny)))
    seg = (wpts[k - 1], wpts[k]) if k > 0 else (wpts[k], wpts[k + 1])
    wb0 = math.degrees(math.atan2(seg[1][0] - seg[0][0], seg[1][1] - seg[0][1])) % 360
    t_final = alignments[station["on"]]["elements"][-1]["tangent"]
    max_back = int(t_final / G.STEP) if n_back is None else n_back
    def curve(angle, R):
        if abs(angle) < 1e-9: return []
        Rr = R if angle > 0 else -R
        arc = math.radians(abs(angle)) * R - spiral
        if arc <= 0:
            sp = math.radians(abs(angle)) * R; return [{"curve": {"radius": Rr, "spiral": sp, "arc": 0.0}}]   # two spirals of length sp turn sp/R together
        return [{"curve": {"radius": Rr, "spiral": spiral, "arc": arc}}]
    def attempt(nb, R):
        """-> (base, curve trace, along) or None: leave the band nb points before its end, radius R"""
        base = points[:-nb] if nb < len(points) else points[:1]
        if len(base) < 2: return None
        bx, by = base[-1]; ax, ay = base[-2]
        brg = math.degrees(math.atan2(bx - ax, by - ay)) % 360
        wb = wb0 if abs((wb0 - brg + 180) % 360 - 180) <= 90 else (wb0 + 180) % 360
        turn = (brg - wb + 180) % 360 - 180
        def trace_tail(theta): return G.trace((bx, by), brg, curve(theta, R) + curve(turn - theta, R))
        def lat_err(theta):
            pts = trace_tail(theta); x, y, b, _ = pts[-1]; th = math.radians(90 - b)
            return -(nx - x) * math.sin(th) + (ny - y) * math.cos(th)
        lo, hi = -60.0, 60.0; flo, fhi = lat_err(lo), lat_err(hi)
        if flo * fhi > 0: return None
        for _ in range(60):
            mid = (lo + hi) / 2; fm = lat_err(mid)
            if flo * fm <= 0: hi, fhi = mid, fm
            else: lo, flo = mid, fm
        theta = (lo + hi) / 2; pts = trace_tail(theta); x, y, b, _ = pts[-1]; th = math.radians(90 - b)
        along = (nx - x) * math.cos(th) + (ny - y) * math.sin(th)
        if along < 25.0: return None
        return base, pts, along, R, nb
    best = None
    if n_back is not None:
        for R in RADII:
            best = attempt(n_back, R)
            if best: break
    else:
        for R in RADII:
            for nb in range(max(5, int(leave / G.STEP)), max_back + 1, 5):        # the latest start first, in 10 m steps
                best = attempt(nb, R)
                if best: break
            if best: break
    if not best:
        print(f"  tail to way {way}: no reverse curve lands on the node; straight extension instead")
        bx, by = points[-1]; ax, ay = points[-2]; brg = math.degrees(math.atan2(bx - ax, by - ay)) % 360
        return points + [(nx, ny)]
    base, pts, along, R, nb = best
    x, y, b, _ = pts[-1]; theta = math.radians(90 - b); ux, uy = math.cos(theta), math.sin(theta)
    tangent = [(x + ux * s_, y + uy * s_) for s_ in [j * G.STEP for j in range(1, int(along / G.STEP))]] + [(nx, ny)]
    print(f"  tail to way {way}: leaves the band {nb * G.STEP:.0f} m before its end, reverse curve at R {R:.0f} m, then {along:.0f} m straight to the node")
    return base + [(px, py) for px, py, _, _ in pts[1:]] + tangent

def chain_ways(way_ids):
    """the nodes of existing ways joined end to end, each flipped as needed to meet the previous"""
    chain = []
    for wid in way_ids:
        w = list(G.way_nodes(wid))
        if chain and math.dist(to_xy(*chain[-1]), to_xy(*w[0])) > math.dist(to_xy(*chain[-1]), to_xy(*w[-1])): w.reverse()
        chain += w[1:] if chain else w
    return chain

def densify(pts, step=None):
    """the polyline with points every `step` metres"""
    step = step or G.STEP; out = [pts[0]]
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        n = max(int(math.dist((ax, ay), (bx, by)) / step), 1)
        out += [(ax + (bx - ax) * t / n, ay + (by - ay) * t / n) for t in range(1, n + 1)]
    return out

def beside(points, node, way, guide_ways, spiral=40.0, leave=0.0):
    """like tail(), but the track first swings onto a line parallel to `guide_ways` (existing
    tracks), at the offset the node has from them, and follows that line in; tail() then makes
    the last metres land exactly on the node. Leaves the band at least `leave` m before its end."""
    nx, ny = to_xy(*node)
    guide = densify([to_xy(*q) for q in chain_ways(guide_ways)])
    k = min(range(len(guide)), key=lambda j: math.dist(guide[j], (nx, ny)))
    if k < len(guide) / 2: guide = guide[::-1]; k = len(guide) - 1 - k      # run it towards the node
    guide = guide[:k + 1]
    def bearing_at(g, j):
        (ax, ay), (bx, by) = g[max(j - 1, 0)], g[min(j + 1, len(g) - 1)]
        return math.degrees(math.atan2(bx - ax, by - ay)) % 360
    def lateral(g, j, x, y):    # signed offset of (x, y) from g's local line at point j (left positive)
        th = math.radians(90 - bearing_at(g, j)); gx, gy = g[j]
        return -(x - gx) * math.sin(th) + (y - gy) * math.cos(th)
    off = lateral(guide, len(guide) - 1, nx, ny)
    line = []
    for j, (x, y) in enumerate(guide):        # the guide shifted sideways by the node's offset
        th = math.radians(90 - bearing_at(guide, j)); line.append((x - off * math.sin(th), y + off * math.cos(th)))
    # only the stretch of the guide that runs roughly the band's way counts: where it bends
    # off (the NEC turning for Hell Gate) it is no target
    ax_, ay_ = points[-2]; bx_, by_ = points[-1]; band_brg = math.degrees(math.atan2(bx_ - ax_, by_ - ay_)) % 360
    first = next(j for j in range(len(line)) if abs((bearing_at(line, j) - band_brg + 180) % 360 - 180) <= 6.0)
    line = line[first:]
    def nearest(x, y): return min(range(len(line)), key=lambda j: math.dist(line[j], (x, y)))
    def curve(angle, R):
        if abs(angle) < 1e-9: return []
        Rr = R if angle > 0 else -R
        arc = math.radians(abs(angle)) * R - spiral
        if arc <= 0: return [{"curve": {"radius": Rr, "spiral": math.radians(abs(angle)) * R, "arc": 0.0}}]
        return [{"curve": {"radius": Rr, "spiral": spiral, "arc": arc}}]
    max_back = int((alignments[station["on"]]["elements"][-1]["tangent"] + 300) / G.STEP)   # may start within the end of the curve before the final tangent
    def attempt(nb, R):
        """leave the band nb points before its end: a reverse curve at radius R that lands
        tangentially on the line at some point, staying on the band's side of it throughout"""
        base = points[:-nb]
        if len(base) < 2: return None
        bx, by = base[-1]; ax, ay = base[-2]
        brg = math.degrees(math.atan2(bx - ax, by - ay)) % 360
        side = 1 if lateral(line, nearest(bx, by), bx, by) > 0 else -1     # which side of the line the band is on
        def curve_to(j):
            """the curve landing parallel to the line's tangent at point j: (its points, the
            signed distance along that tangent from line[j] to where the curve ends)"""
            wb = bearing_at(line, j); turn = (brg - wb + 180) % 360 - 180
            th = math.radians(90 - wb); gx, gy = line[j]
            def trace_tail(theta): return G.trace((bx, by), brg, curve(theta, R) + curve(turn - theta, R))
            def lat(theta):
                x, y, _, _ = trace_tail(theta)[-1]; return -(x - gx) * math.sin(th) + (y - gy) * math.cos(th)
            grid = [-60.0 + 0.5 * i for i in range(241)]; vals = [lat(t_) for t_ in grid]
            for a_, b_, fa, fb in zip(grid, grid[1:], vals, vals[1:]):
                if fa * fb > 0: continue
                lo, hi, flo = a_, b_, fa
                for _ in range(40):
                    mid = (lo + hi) / 2; fm = lat(mid)
                    if flo * fm <= 0: hi = mid
                    else: lo, flo = mid, fm
                cand = trace_tail((lo + hi) / 2)
                if min(side * lateral(line, nearest(x, y), x, y) for x, y, _, _ in cand[::5]) < -0.3: continue   # crosses the line
                x, y, _, _ = cand[-1]
                return cand, (x - gx) * math.cos(th) + (y - gy) * math.sin(th)
            return None
        # the landing point: where the curve built for line[j]'s tangent ends at line[j] itself
        prev = None
        for j in range(0, len(line) - 15, 5):
            r = curve_to(j)
            if r is None: prev = None; continue
            cand, along = r
            if prev is not None and prev[1] * along <= 0:
                cand = cand if abs(along) <= abs(prev[1]) else prev[0]
                x, y, _, _ = cand[-1]; jj = nearest(x, y)
                if abs(lateral(line, jj, x, y)) <= 0.3 and jj < len(line) - 15: return base, cand, jj, R, nb
            prev = (cand, along)
        return None
    best = None
    for R in RADII:
        for nb in range(max(5, int(leave / G.STEP)), max_back + 1, 5):
            best = attempt(nb, R)
            if best: break
        if best: break
    if not best:
        print(f"  beside {guide_ways}: no reverse curve reaches the guide; plain tail instead")
        return tail(points, node, way, spiral, leave=leave)
    base, pts, j, R, nb = best
    print(f"  tail to way {way}: leaves the band {nb * G.STEP:.0f} m before its end, reverse curve at R {R:.0f} m onto a line {off:+.1f} m beside {guide_ways}, then follows it {(len(line) - 1 - j) * G.STEP:.0f} m")
    return tail(base + [(px, py) for px, py, _, _ in pts[1:]] + line[j + 1:], node, way, spiral)

main_name = station["on"]
for which, tie in alignments[main_name].get("ties", {}).items():
    if which != "end": continue
    for n, t in tie["tracks"].items():
        if not t.get("tail"): continue
        owner = main_name if n <= alignments[main_name]["tracks"] else next(b for b in alignments if b != main_name)
        lines = tracks[owner]
        for idx, (num, line) in enumerate(lines):
            if num != n: continue
            fit = (lambda l: beside(l, t["node"], t["way"], t["beside"], leave=t.get("leave", 0))) if "beside" in t else (lambda l: tail(l, t["node"], t["way"], leave=t.get("leave", 0)))
            if owner == main_name: lines[idx] = (num, fit(line))
            else: lines[idx] = (num, fit(line[::-1])[::-1])   # a connection's track runs the other way

# OpenRailwayMap overlay format: `layer` names the tile layer whose style draws the feature,
# the rest are the properties that style keys on (see the OpenRailwayMap-vector README)
PROPOSED_TRACK = {"layer": "railway_line_high", "feature": "rail", "state": "present", "usage": "main", "highspeed": False, "crayon": "track"}   # drawn as built: the style's "proposed" is a dotted line

features = []
for name, lines in tracks.items():
    for n, line in lines:
        features.append({"type": "Feature",
            "properties": {**PROPOSED_TRACK, "alignment": name, "track": n},
            "geometry": {"type": "LineString", "coordinates": [to_lonlat(x, y) for x, y in (line[::2] if len(line) % 2 else line[::2] + line[-1:])]}})

# the eastern tie ways are hidden whole (they run on into the replaced stretch), so their
# kept parts are redrawn: from each track's start point along the way away from the alignment
kept = []
for name, a in alignments.items():
    side = "start" if name == station["on"] else "end"
    for n, t in a.get("ties", {}).get(side, {}).get("tracks", {}).items():
        line = next(l for num, l in tracks[name] if num == n)
        p0 = line[0] if side == "start" else line[-1]                      # the track's end on the tie
        p1 = line[1] if side == "start" else line[-2]
        wpts = [to_xy(*q) for q in G.way_nodes(t["way"])]
        ux, uy = p0[0] - p1[0], p0[1] - p1[1]                              # direction away from the alignment
        ahead = [j for j, (x, y) in enumerate(wpts) if (x - p0[0]) * ux + (y - p0[1]) * uy > 0.5]
        if not ahead: continue
        seq = wpts[min(ahead):] if ahead[0] > 0 and min(ahead) == ahead[0] and wpts.index(wpts[ahead[0]]) >= len(wpts) / 2 else wpts[:max(ahead) + 1][::-1]
        kept.append((f"{name} track {n}: the existing track east of the tie", [p0] + seq))
for k, (label, line) in enumerate(kept, 1):
    features.append({"type": "Feature",
        "properties": {"layer": "railway_line_high", "feature": "rail", "state": "present", "usage": "main", "highspeed": False,
                       "crayon": "kept", "track": f"kept-{k}", "name": label},
        "geometry": {"type": "LineString", "coordinates": [to_lonlat(x, y) for x, y in line]}})

# loose fix-up pieces in the existing throat
for k, ex in enumerate(extras, 1):
    if "join" in ex:
        j = ex["join"]; wpts = G.way_nodes(j["from_way"]); i0 = G.node_index(j["from_way"], j["from_node"])
        # the existing track from the leaving point on, walked in 2 m steps so the tail can
        # start as late as it likes; with `reverse` the line starts at the node itself, heading
        # against the way's direction, and only the next node is used for the bearing
        run = [to_xy(*q) for q in (wpts[i0 + 1: i0 - 1 if i0 else None: -1] if j.get("reverse") else wpts[i0:])]
        if len(run) < 2: raise SystemExit(f"join from way {j['from_way']}: need a neighbour node to take a bearing from")
        base = [run[0]]
        for (ax, ay), (bx, by) in zip(run, run[1:]):
            n = max(int(math.dist((ax, ay), (bx, by)) / G.STEP), 1)
            base += [(ax + (bx - ax) * t / n, ay + (by - ay) * t / n) for t in range(1, n + 1)]
        if "after" in j:   # the curve begins `after` metres of straight past the node
            (ax, ay), (bx, by) = base[-2], base[-1]; d = math.dist((ax, ay), (bx, by))
            base = base + [(bx + (bx - ax) / d * s_, by + (by - ay) / d * s_) for s_ in [k * G.STEP for k in range(1, int(j["after"] / G.STEP) + 1)]]
        line = tail(base, j["to_node"], j["to_way"], n_back=1 if j.get("at_node") or "after" in j else None)   # at_node: the curve begins at the node itself
        coords = [to_lonlat(x, y) for x, y in line]
    else:
        # existing ways chained end to end (each flipped as needed to meet the previous one),
        # optionally only the part `between` two nodes
        chain = []
        for wid in ex["along_ways"]:
            w = list(G.way_nodes(wid))
            if chain and math.dist(to_xy(*chain[-1]), to_xy(*w[0])) > math.dist(to_xy(*chain[-1]), to_xy(*w[-1])): w.reverse()
            chain += w[1:] if chain else w
        if "between" in ex:
            i, j = (min(range(len(chain)), key=lambda k: math.dist(to_xy(*chain[k]), to_xy(*n))) for n in ex["between"])
            chain = chain[i:j + 1] if i <= j else chain[j:i + 1][::-1]
        coords = [list(q) for q in chain]
    features.append({"type": "Feature",
        "properties": {**PROPOSED_TRACK, "track": f"extra-{k}", "name": ex["name"]},
        "geometry": {"type": "LineString", "coordinates": coords}})

# station: platforms, and the station area (the ORM-style blob) covering tracks and platforms
ppts = traced[station["on"]]; main = alignments[station["on"]]
s, i = G.chainage_of(ppts, to_xy(*station["near"]))
half = int(station["length"] / 2 / G.STEP)
seg = ppts[max(i - half, 0): i + half + 1]
def station_offset(n): return track_offset_base(n, main) + station_shift(n)
edges = []
for pf in station.get("platforms", []):
    gap = station["edge_gap"]
    if "between" in pf:
        a_, b_ = sorted(station_offset(n) for n in pf["between"])
        lo, hi = a_ + gap, b_ - gap
    else:
        o = station_offset(pf["outside"])
        # the side away from the other tracks
        others = [station_offset(n) for n in range(1, main["tracks"] + 3) if n != pf["outside"]]
        outward = 1 if o >= max(others) else -1
        lo, hi = sorted((o + outward * gap, o + outward * (gap + pf["width"])))
    edges += [lo, hi]
    ring = [to_lonlat(x, y) for x, y in G.offset(seg, hi)] + [to_lonlat(x, y) for x, y in reversed(G.offset(seg, lo))]
    features.append({"type": "Feature", "properties": {"layer": "standard_railway_platforms", "feature": "platform", "state": "present", "crayon": "platform", "ref": pf["ref"], "name": f"Platform {pf['ref']}"},
                     "geometry": {"type": "Polygon", "coordinates": [ring + [ring[0]]]}})
w_lo, w_hi = (min(edges) - 3, max(edges) + 3) if edges else (-station["width"] / 2, station["width"] / 2)
ring = [to_lonlat(x, y) for x, y in G.offset(seg, w_hi)] + [to_lonlat(x, y) for x, y in reversed(G.offset(seg, w_lo))]
props = {"feature": "station", "station": "rail", "state": "present", "name": station["name"], "label": station["name"],
         "localized_name": station["name"], "station_size": "normal", "crayon": "station"}
features.append({"type": "Feature", "properties": {**props, "layer": "standard_railway_grouped_stations"}, "geometry": {"type": "Polygon", "coordinates": [ring + [ring[0]]]}})
features.append({"type": "Feature", "properties": {**props, "layer": "standard_railway_text_stations"}, "geometry": {"type": "Point", "coordinates": to_lonlat(ppts[i][0], ppts[i][1])}})
print(f"station at chainage {s:.0f} m of {station['on']}; track shifts through it: {_shifts}; {len(station.get('platforms', []))} platforms")

# the existing tracks the proposal replaces, hidden under the overlay
hides = replaced_ways(to_xy)
collection = {"type": "FeatureCollection", "hides": hides, "features": features}
json.dump(collection, open("lirr_reroute.geojson", "w"), indent=1)
print(len(features), "features written,", len(hides), "existing ways hidden")

# the link: the GeoJSON travels gzipped in the URL, nothing is hosted (it can also be pasted
# into the map's overlay field)
ORM = (sys.argv[1] if len(sys.argv) > 1 else "https://openrailwaymap.app").rstrip("/")
packed = base64.b64encode(gzip.compress(json.dumps(collection).encode())).decode()
link = f"{ORM}/#view=13/40.745/-73.9&overlay-base64={urllib.parse.quote(packed, safe='')}"
open("lirr_reroute.link", "w").write(link)
print(f"lirr_reroute.link written ({len(link)} characters)")
