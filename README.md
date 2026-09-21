# LIRR reroute sketch (Queens)

A proposal to reroute the LIRR Main Line from Harold interlocking along the CSX
Fremont Secondary to a new Jackson Heights station at Roosevelt Avenue, with a
connection to the Port Washington Branch, drawn as an overlay on OpenRailwayMap.

- `alignment.py` – the source: a railway horizontal alignment per line (start point
  and bearing, then tangents and spiral–arc–spiral curves with radii and lengths),
  the branch as a divergence from the main alignment, the station, and the *ties*: OSM
  ways and nodes that the tracks must join exactly at each end.
- `fit.py` – rewrites the numbers in `alignment.py` so the ties hold and the station sits
  over the corridor: start point and bearing, curve arcs and radii, tangent lengths.
- `export.py` – renders `lirr_reroute.geojson` (WGS84) in OpenRailwayMap's overlay
  format: one way per track, the station and platforms, each naming the tile layer whose
  style draws it, and `hides`, the existing tracks the proposal replaces. Also writes
  `lirr_reroute.link`, a link to an OpenRailwayMap instance with the gzipped GeoJSON in
  its URL (the GeoJSON can also be pasted into the map's overlay field). Prints the
  minimum curve radius of each line.
- `test.py` – the smoke test: at every tie, end point on the OSM node (1 cm) and final
  slope equal to the way's (0.01°).
- `crayon.py` – what those share: the alignment geometry (Euler spirals, integrated by
  curvature), the local metre frame, access to the OSM data, the replaced tracks.
- `osm_rail.json`, `osm_roads.json` – railway ways and stations, and the BQE, from
  OpenStreetMap (Overpass export, ODbL), which the alignment is fitted against.

Pipeline: `python3 fit.py && python3 export.py && python3 test.py`. The overlay needs
an OpenRailwayMap with overlay support (the `geojson-overlay` branch of the
OpenRailwayMap-vector fork).
