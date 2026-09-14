"""Smoke test: at every tie in alignment.py, each track ends on its OSM way with
the way's slope, and the reference track ends exactly on the tie node.
Run after fit.py and export_geojson.py:  python3 test_alignment.py"""
import json, math, sys
import osmdata
from alignment import alignments
from export_geojson import to_xy   # noqa (importing runs the export)

TOL_M = 0.02       # metres, for the reference track (coordinates are exported to ~1 mm)
TOL_M_OTHER = 0.1  # the other tracks: the OSM ways are not exactly parallel to the reference
TOL_DEG = 0.01     # degrees, for the reference track (the tie's node)
TOL_DEG_OTHER = 0.5  # the other tracks are parallel offsets; the OSM ways are not exactly parallel
BASELINE = 5       # points (~20 m) over which the final slope is measured

def nearest_on_way(way_id, p):
    """(distance, bearing of that segment) from p to the nearest point of the way"""
    pts = [to_xy(*q) for q in osmdata.way_nodes(way_id)]; best = (1e18, None)
    for a, b in zip(pts, pts[1:]):
        dx, dy = b[0]-a[0], b[1]-a[1]
        t = 0 if dx == dy == 0 else max(0, min(1, ((p[0]-a[0])*dx + (p[1]-a[1])*dy) / (dx*dx + dy*dy)))
        d = math.dist(p, (a[0]+t*dx, a[1]+t*dy))
        if d < best[0]: best = (d, math.degrees(math.atan2(dx, dy)) % 360)
    return best

g = json.load(open("lirr_reroute.geojson"))
# tracks are numbered across alignments (a connection's tracks run beside its parent's), so index by number
tracks = {f["properties"]["track"]: f["geometry"]["coordinates"] for f in g["features"] if f["properties"].get("crayon") == "track" and "alignment" in f["properties"]}
owner = {f["properties"]["track"]: f["properties"]["alignment"] for f in g["features"] if f["properties"].get("crayon") == "track" and "alignment" in f["properties"]}
failures = 0
for name, a in alignments.items():
    for which, tie in a.get("ties", {}).items():
        for n, t in tie["tracks"].items():
            coords = tracks[n]
            # a connection's track starts where its parent ends (it runs beside the parent from there)
            at_start = (which == "start") if owner[n] == name else (which == "end")
            p_end, p_in = (coords[0], coords[BASELINE]) if at_start else (coords[-1], coords[-1 - BASELINE])
            end = to_xy(*p_end)
            ours = osmdata.segment_bearing(to_xy, p_in, p_end)
            def slope_diff(b): return abs((ours - b + 90) % 180 - 90)      # way direction is arbitrary
            if "node" in t:
                # the reference track: exactly the node, and the slope of the way segment our tangent runs along
                dist = math.dist(end, to_xy(*t["node"]))
                pts = osmdata.way_nodes(t["way"]); i = osmdata.node_index(t["way"], t["node"])
                adjacent = [(pts[i], pts[i + 1])] if i + 1 < len(pts) else []
                adjacent += [(pts[i - 1], pts[i])] if i > 0 else []
                dbrg = min(slope_diff(osmdata.segment_bearing(to_xy, a_, b_)) for a_, b_ in adjacent)
            else:
                dist, way_bearing = nearest_on_way(t["way"], end)
                dbrg = slope_diff(way_bearing)
            ok = dist <= (TOL_M if "node" in t else TOL_M_OTHER) and dbrg <= (TOL_DEG if "node" in t else TOL_DEG_OTHER)
            if t.get("tail"): ok = dist <= TOL_M and dbrg <= TOL_DEG      # a tail ends exactly on its node
            if t.get("report_only"): status = "note" if not ok else "ok  "
            else: status = "ok  " if ok else "FAIL"; failures += not ok
            what = "on node" if "node" in t else "on way"
            print(f"{status} {name} {which} track {n} {what} {t['way']}: off by {dist:.4f} m, slope off by {dbrg:.4f}°")
sys.exit(1 if failures else 0)
