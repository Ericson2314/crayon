"""The hand-drawn alignment as GeoJSON (WGS84), for use as a map overlay or in
OSM tools (JOSM, uMap, geojson.io). Coordinates come from inverting the frame
georeference in spines.py, so they are only as accurate as the anchor fit.

Each spine is a centerline; like OSM, the output has one way per track,
offset from the centerline at TRACK_SPACING. Set the track counts in TRACKS."""
import json, math
from spines import *

TRACKS = {"lirr-main": 4, "lirr-pw": 2}   # tracks per spine, edit to taste
TRACK_SPACING = 4.5                          # metres between track centres
STEP = 4.0                                   # px between sampled points along a spine

def merc_px(x, y):
    """SVG-frame px -> Web Mercator px at zoom 16 (the frame the georeference is fitted in)"""
    zx = (x - VIEW_TX) / VIEW_SX
    zy = (y - VIEW_TY) / VIEW_SY + Y0
    m = (complex(zx, zy) - FRAME_B) / FRAME_A
    return m.real, m.imag

def merc_to_lonlat(mx, my):
    n = 256 * 2**16
    lon = mx / n * 360 - 180
    lat = math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * my / n))))
    return round(lon, 6), round(lat, 6)

def offset_lines(pts, count, spacing):
    """`count` polylines parallel to `pts` (Mercator px), spaced `spacing` metres apart."""
    lat0 = merc_to_lonlat(*pts[len(pts) // 2])[1]
    metres_per_px = 156543.03 * math.cos(math.radians(lat0)) / 2**16
    step = spacing / metres_per_px
    offsets = [(i - (count - 1) / 2) * step for i in range(count)]
    out = []
    for d in offsets:
        line = []
        for i, (x, y) in enumerate(pts):
            (x0, y0), (x1, y1) = pts[max(i - 1, 0)], pts[min(i + 1, len(pts) - 1)]
            tx, ty = x1 - x0, y1 - y0
            norm = math.hypot(tx, ty) or 1.0
            line.append((x - ty / norm * d, y + tx / norm * d))
        out.append(line)
    return out

features = []
for sid, d in SPINES.items():
    pts = [merc_px(x, y) for x, y in flatten(d, step=STEP)]
    for n, line in enumerate(offset_lines(pts, TRACKS[sid], TRACK_SPACING), 1):
        features.append({
            "type": "Feature",
            "properties": {"crayon": "track", "spine": sid, "track": n, "railway": "proposed", "proposed:railway": "rail", "gauge": "1435", "electrified": "rail"},
            "geometry": {"type": "LineString", "coordinates": [merc_to_lonlat(*p) for p in line]},
        })
# The station, in the form the OpenRailwayMap style draws stations: an area (the
# blob) and a point (icon + label), with the properties its layers read.
STATION_PROPS = {"feature": "station", "station": "rail", "state": "proposed", "name": "Jackson Heights",
                 "label": "Jackson Heights", "localized_name": "Jackson Heights", "station_size": "normal", "crayon": "station"}
ring = [merc_to_lonlat(*merc_px(x, y)) for x, y in station_box()]
cx, cy = (sum(x for x, _ in station_box()) / 4, sum(y for _, y in station_box()) / 4)
features.append({"type": "Feature", "properties": STATION_PROPS, "geometry": {"type": "Polygon", "coordinates": [ring + [ring[0]]]}})
features.append({"type": "Feature", "properties": STATION_PROPS, "geometry": {"type": "Point", "coordinates": merc_to_lonlat(*merc_px(cx, cy))}})
json.dump({"type": "FeatureCollection", "features": features}, open("lirr_reroute.geojson", "w"), indent=1)
print(len(features), "features:", {sid: TRACKS[sid] for sid in SPINES}, "tracks + station area and point")
