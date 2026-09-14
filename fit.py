"""Fit the free numbers of alignment.py so that its ties hold: at each tie, our
reference track runs along the named OSM way and ends exactly on its node.

- a start tie sets the alignment's start point and bearing directly;
- an end tie on a diverging alignment solves the divergence chainage and the
  arc so the final tangent is collinear with the way, then sets the tangent
  length to land on the node.
Rewrites alignment.py in place. Run, then export_geojson.py, then test_alignment.py."""
import math, re, copy
import geometry as G
import osmdata
from alignment import alignments, track_spacing
from export_geojson import to_xy, to_lonlat, offsets   # noqa: E402  (importing runs the export once)

def way_direction_at(way_id, node, travel_bearing, which):
    """bearing of the way segment our tangent overlaps at `node`: for a start tie the
    segment we leave along, for an end tie the segment we arrive along (the way may
    kink at the node); oriented within 90° of travel_bearing"""
    pts = osmdata.way_nodes(way_id); i = osmdata.node_index(way_id, node)
    brg = osmdata.segment_bearing(to_xy, pts[i], pts[i + 1]) if i + 1 < len(pts) else osmdata.segment_bearing(to_xy, pts[i - 1], pts[i])
    forward = abs((brg - travel_bearing + 180) % 360 - 180) <= 90   # does the way run our way?
    # our tangent overlaps the segment behind the node (end tie) or ahead of it (start tie),
    # "behind/ahead" in our travel direction
    want_ahead = (which == "start")
    use_next = (want_ahead == forward)
    if use_next and i + 1 < len(pts): a, b = pts[i], pts[i + 1]
    elif not use_next and i > 0: a, b = pts[i - 1], pts[i]
    else: a, b = (pts[i], pts[i + 1]) if i + 1 < len(pts) else (pts[i - 1], pts[i])
    brg = osmdata.segment_bearing(to_xy, a, b)
    return brg if abs((brg - travel_bearing + 180) % 360 - 180) <= 90 else (brg + 180) % 360

def reference(tie):
    """the tie's track that carries a node: {track, way, node}"""
    for n, t in tie["tracks"].items():
        if "node" in t: return {"track": n, **t}
    raise ValueError("a tie needs one track with a node")

def track_offset(alignment, track):
    a = alignments[alignment]
    if "diverges_from" not in a: return offsets(a["tracks"])[track - 1]
    div = a["diverges_from"]; parent = alignments[div["alignment"]]
    outer = (parent["tracks"] - 1) / 2 * track_spacing
    side = -1 if div["side"] == "east" else 1
    d = side * (outer + (track - parent["tracks"]) * track_spacing)
    return -d if div.get("reverse") else d

src = open("alignment.py").read()

# --- start ties: put the reference track on the node, alignment bearing along the way
for name, a in alignments.items():
    tie = a.get("ties", {}).get("start")
    if not tie: continue
    tie = reference(tie)
    brg = way_direction_at(tie["way"], tie["node"], a["bearing"], "start")
    d = track_offset(name, tie["track"])          # track = centreline offset by d to the left
    theta = math.radians(90 - brg)
    nx, ny = to_xy(*tie["node"])
    cx, cy = nx + d * math.sin(theta), ny - d * math.cos(theta)   # centreline = track shifted right by d
    lon, lat = to_lonlat(cx, cy)
    src = re.sub(r'("start": \[)[-\d.]+, [-\d.]+(\])', rf'\g<1>{lon:.7f}, {lat:.7f}\2', src, count=1)
    src = re.sub(r'"bearing": [\d.]+,', f'"bearing": {brg:.4f},', src, count=1)
    a["start"] = [lon, lat]; a["bearing"] = brg
    print(f"{name} start: track {tie['track']} on way {tie['way']} node, bearing {brg:.4f}°")

# --- end ties on diverging alignments: solve (divergence chainage, arc), then the tangent length
for name, a in alignments.items():
    tie = a.get("ties", {}).get("end")
    if not tie or "diverges_from" not in a: continue
    tie = reference(tie)
    div = a["diverges_from"]; parent = alignments[div["alignment"]]
    ppts = G.trace(to_xy(*parent["start"]), parent["bearing"], parent["elements"])
    d = track_offset(name, tie["track"])
    nx, ny = to_xy(*tie["node"])
    def trace_for(s, arc):
        x, y, b = G.point_at(ppts, s)
        if div.get("reverse"): b = (b + 180) % 360
        els = copy.deepcopy(a["elements"]); els[0]["curve"]["arc"] = arc
        return G.trace((x, y), b, els)
    def error(s, arc):
        pts = trace_for(s, arc); x, y, brg, _ = pts[-1]
        wb = way_direction_at(tie["way"], tie["node"], brg, "end")
        theta = math.radians(90 - brg)
        tx, ty = x - d * math.sin(theta), y + d * math.cos(theta)     # reference track end
        ux, uy = math.cos(theta), math.sin(theta)                     # travel direction
        lateral = -(nx - tx) * uy + (ny - ty) * ux                    # node's offset left of the track line
        return (brg - wb + 180) % 360 - 180, lateral
    s0 = div["at"] if "at" in div else G.chainage_of(ppts, to_xy(*div["near"]))[0]
    vals = [s0, a["elements"][0]["curve"]["arc"]]
    for it in range(30):
        e0 = error(*vals); J = []
        for k in range(2):
            v2 = list(vals); v2[k] += 10.0; e = error(*v2); J.append([(e[0] - e0[0]) / 10, (e[1] - e0[1]) / 10])
        det = J[0][0] * J[1][1] - J[0][1] * J[1][0]
        d0 = (-e0[0] * J[1][1] + e0[1] * J[1][0]) / det; d1 = (-J[0][0] * e0[1] + J[0][1] * e0[0]) / det
        damp = max(1.0, abs(d0) / 100, abs(d1) / 100); vals = [vals[0] + d0 / damp, vals[1] + d1 / damp]
        if abs(e0[0]) < 1e-6 and abs(e0[1]) < 1e-4: break
    e = error(*vals)
    # tangent length: from the end of the curve, along the (now collinear) way, to the node
    els = copy.deepcopy(a["elements"]); els[0]["curve"]["arc"] = vals[1]
    pts = trace_for(vals[0], vals[1]); x, y, brg, _ = pts[-1]
    theta = math.radians(90 - brg); ux, uy = math.cos(theta), math.sin(theta)
    tx, ty = x - d * math.sin(theta), y + d * math.cos(theta)
    along = (nx - tx) * ux + (ny - ty) * uy
    tangent = a["elements"][-1]["tangent"] + along
    block_start = src.index(f'"{name}": {{')
    block = src[block_start:]
    if '"at":' in block[:block.index('"elements"')]:
        block = re.sub(r'("at": )[\d.]+', rf'\g<1>{vals[0]:.3f}', block, count=1)
    else:
        block = re.sub(r'(\n(\s*)"near": \[[^\]]*\],[^\n]*)', rf'\1\n\2"at": {vals[0]:.3f},   # exact divergence chainage, metres (fit.py)', block, count=1)
    block = re.sub(r'("arc": )[\d.]+', rf'\g<1>{vals[1]:.3f}', block, count=1)
    block = re.sub(r'("tangent": )[\d.]+', rf'\g<1>{tangent:.3f}', block, count=1)
    src = src[:block_start] + block
    print(f"{name} end: diverge at {vals[0]:.1f} m, arc {vals[1]:.3f} m, tangent {tangent:.3f} m -> residual bearing {e[0]:.2e}°, lateral {e[1]:.2e} m")

open("alignment.py", "w").write(src)
