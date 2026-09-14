# LIRR reroute sketch (Queens)

A proposal to reroute the LIRR Main Line from Harold interlocking along the CSX
Fremont Secondary to a new Jackson Heights station at Roosevelt Avenue, with a
connection to the Port Washington Branch. Drawn on top of OpenRailwayMap data.

- `alignment.py` – the source: a railway horizontal alignment per line (start point
  and bearing, then tangents and spiral–arc–spiral curves with radii and lengths),
  the branch as a divergence from the main alignment, and the station.
- `geometry.py` – integrates that into polylines (Euler spirals by curvature).
- `export_geojson.py` – renders `lirr_reroute.geojson` (WGS84): one way per track
  (four on the main line, the connection's two through the six-track station, merging
  north of it), the station in the form the OpenRailwayMap style draws stations, and
  prints the minimum curve radius of each line.
- `serve_overlay.py` + `inject.js` – shows the result inside the OpenRailwayMap UI: the
  server proxies an instance (e.g. the NixOS container from the OpenRailwayMap-vector
  `nix` branch) and adds `inject.js` to its page, which draws the GeoJSON on the UI's
  map and hides the existing tracks listed in `replaced.json` (OSM way ids).
  `python3 serve_overlay.py http://10.233.2.2:8000`, then open http://localhost:8765/.
  `overlay.html` (at `/crayon/overlay.html`) is a bare-MapLibre view without the UI.
- `osm_rail.json` – railway ways and stations from OpenStreetMap (Overpass export, ODbL),
  used to fit the alignment against the real tracks.

Legacy (earlier drafts): the Inkscape/pixel-frame pipeline (`spines.py`, `export_svg.py`,
`osm_svg.py`, `lirr_reroute.svg`) and the original screenshot tracing (`9099.png`, `9103.png`,
`osm.py`, `bway.py`, `osm_design2.py`, `osm_tracks.npz`, `bway_nw.npy`,
`jackson-heights-lirr-crayon.svg`); no longer part of the pipeline.
