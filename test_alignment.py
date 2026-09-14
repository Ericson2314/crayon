"""Smoke test: at every tie in alignment.py, the reference track's end point is
the OSM node and its final slope is the OSM way's slope. Run after fit.py and
export_geojson.py:  python3 test_alignment.py"""
import json, math, sys
import osmdata
from alignment import alignments
from export_geojson import to_xy   # noqa (importing runs the export)

TOL_M = 0.01       # metres
TOL_DEG = 0.01     # degrees

g = json.load(open("lirr_reroute.geojson"))
tracks = {(f["properties"]["alignment"], f["properties"]["track"]): f["geometry"]["coordinates"]
          for f in g["features"] if f["properties"].get("crayon") == "track"}
failures = 0
for name, a in alignments.items():
    for which, tie in a.get("ties", {}).items():
        coords = tracks[(name, tie["track"])]
        # slope over ~20 m of the final tangent, so millimetre rounding cannot fake a degree
        k = 5
        p_end, p_prev = (coords[0], coords[k]) if which == "start" else (coords[-1], coords[-1 - k])
        # exact node match
        dist = math.dist(to_xy(*p_end), to_xy(*tie["node"]))
        # slope: our last segment vs the way's segment through the node
        ours = osmdata.segment_bearing(to_xy, p_prev, p_end)
        pts = osmdata.way_nodes(tie["way"]); i = osmdata.node_index(tie["way"], tie["node"])
        a_, b_ = (pts[i], pts[i + 1]) if i + 1 < len(pts) else (pts[i - 1], pts[i])
        theirs = osmdata.segment_bearing(to_xy, a_, b_)
        dbrg = abs((ours - theirs + 90) % 180 - 90)    # direction of the way is arbitrary
        ok = dist <= TOL_M and dbrg <= TOL_DEG
        failures += not ok
        print(f"{'ok  ' if ok else 'FAIL'} {name} {which} tie (track {tie['track']}, way {tie['way']}): "
              f"point off by {dist:.4f} m, slope off by {dbrg:.4f}°")
sys.exit(1 if failures else 0)
