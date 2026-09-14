"""Render alignment.py as GeoJSON (WGS84): one way per track, the station, and
a report of the curve radii. Output: lirr_reroute.geojson."""
import json, math
import geometry as G
from alignment import alignments, station, track_spacing

# local metres around the first alignment's start (fine at this scale)
LON0, LAT0 = alignments["lirr-main"]["start"]
M_LAT = 111320.0
M_LON = 111320.0 * math.cos(math.radians(LAT0))
to_xy = lambda lon, lat: ((lon - LON0) * M_LON, (lat - LAT0) * M_LAT)
to_lonlat = lambda x, y: [round(LON0 + x / M_LON, 6), round(LAT0 + y / M_LAT, 6)]

def offsets(count):
    return [(i - (count - 1) / 2) * track_spacing for i in range(count)]

traced, tracks = {}, {}
# through alignments first, then the ones diverging from them
order = [a for a in alignments if "diverges_from" not in alignments[a]] + [a for a in alignments if "diverges_from" in alignments[a]]
for name in order:
    a = alignments[name]
    if "diverges_from" not in a:
        pts = G.trace(to_xy(*a["start"]), a["bearing"], a["elements"])
        traced[name] = pts
        tracks[name] = [(n + 1, G.offset(pts, d)) for n, d in enumerate(offsets(a["tracks"]))]
    else:
        div = a["diverges_from"]; parent = alignments[div["alignment"]]; ppts = traced[div["alignment"]]
        s, i = G.chainage_of(ppts, to_xy(*div["near"]))
        x, y, bearing, _ = ppts[i]
        if div.get("reverse"): bearing = (bearing + 180) % 360
        pts = G.trace((x, y), bearing, a["elements"])
        traced[name] = pts
        # the branch's own tracks: numbered beyond the parent's, so they lie outside its
        # outermost track; from the merge point to the divergence they run parallel to
        # the parent alignment, tapering into the parent's outer track at the merge end
        all_offsets = offsets(max(div["tracks"]))
        sign = -1 if div.get("reverse") else 1
        s_merge, i_merge = G.chainage_of(ppts, to_xy(*div["merge_near"]))
        lo, hi = sorted((i, i_merge))
        TAPER = 80  # metres
        tracks[name] = []
        for n in div["tracks"]:
            d = all_offsets[n - 1]
            parallel = G.offset(ppts[lo:hi + 1], d)
            outer = G.offset(ppts[lo:hi + 1], all_offsets[parent["tracks"] - 1])
            # taper: blend from own offset to the parent's outer track over the last TAPER metres before the merge
            k = int(TAPER / G.STEP)
            merged = []
            for j, (pp, oo) in enumerate(zip(parallel, outer)):
                dist_to_merge = (len(parallel) - 1 - j) * G.STEP if i_merge > i else j * G.STEP
                f = min(1.0, dist_to_merge / TAPER)   # 1 = own offset, 0 = on the outer track
                merged.append((oo[0] + f * (pp[0] - oo[0]), oo[1] + f * (pp[1] - oo[1])))
            own = G.offset(pts, sign * d)
            line = (merged[::-1] if i_merge > i else merged) + own[1:]
            tracks[name].append((n, line))
        print(f"{name}: diverges from {div['alignment']} at chainage {s:.0f} m, bearing {bearing:.1f}°")
    print(f"{name}: length {len(pts) * G.STEP:.0f} m, end bearing {pts[-1][2]:.1f}°, minimum radius {G.min_radius(a['elements']):.0f} m, end at {to_lonlat(pts[-1][0], pts[-1][1])}")

features = []
for name, lines in tracks.items():
    for n, line in lines:
        features.append({"type": "Feature",
            "properties": {"crayon": "track", "alignment": name, "track": n, "railway": "proposed", "proposed:railway": "rail", "gauge": "1435", "electrified": "rail"},
            "geometry": {"type": "LineString", "coordinates": [to_lonlat(x, y) for x, y in line[::2]]}})

# station: a box along the alignment, and its centre point, with the properties the ORM style reads
ppts = traced[station["on"]]
s, i = G.chainage_of(ppts, to_xy(*station["near"]))
half = int(station["length"] / 2 / G.STEP)
seg = ppts[max(i - half, 0): i + half + 1]
w = station["width"] / 2
ring = [to_lonlat(x, y) for x, y in G.offset(seg, w)] + [to_lonlat(x, y) for x, y in reversed(G.offset(seg, -w))]
props = {"feature": "station", "station": "rail", "state": "proposed", "name": station["name"], "label": station["name"],
         "localized_name": station["name"], "station_size": "normal", "crayon": "station"}
features.append({"type": "Feature", "properties": props, "geometry": {"type": "Polygon", "coordinates": [ring + [ring[0]]]}})
features.append({"type": "Feature", "properties": props, "geometry": {"type": "Point", "coordinates": to_lonlat(ppts[i][0], ppts[i][1])}})
print(f"station at chainage {s:.0f} m of {station['on']}")

json.dump({"type": "FeatureCollection", "features": features}, open("lirr_reroute.geojson", "w"), indent=1)
print(len(features), "features written")
