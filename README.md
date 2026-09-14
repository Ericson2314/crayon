# LIRR reroute sketch (Queens)

Run from this folder (stdlib Python only):

```
python3 export_svg.py   # -> lirr_reroute.svg
```

- `spines.py` – the hand-drawn alignment (SVG path data for the two lines, the station rect,
  styling) plus the map frame: two pixel/lat-lon anchors that fix rotation, scale and offset,
  and a final view transform. Edit `lirr_reroute.svg` in Inkscape, then paste new `d` strings
  or transforms back in here.
- `osm_rail.json` – railway ways and stations from OpenStreetMap (Overpass export, ODbL).
- `osm_svg.py` – renders that data as SVG following the OpenRailwayMap CartoCSS style
  (colour/width by usage and service, white casings, black bridge casings, screened tunnels).
  Each way is one editable path; casing/screen layers are locked `<use>` clones of it.
- `export_svg.py` – assembles the basemap and the spines into `lirr_reroute.svg`.
- `export_geojson.py` – the spines as GeoJSON in WGS84 (`lirr_reroute.geojson`), one way per
  track (`TRACKS` sets how many, at 4.5 m spacing) plus the station, tagged as proposed railway.
  Usable in JOSM, uMap, geojson.io, or as an overlay:
- `serve_overlay.py` + `inject.js` – the crayon inside the OpenRailwayMap UI: the server proxies an
  instance (e.g. the NixOS container from the OpenRailwayMap-vector `nix` branch) and adds `inject.js`
  to its page, which draws the GeoJSON on the UI's map (tracks in green, the station through the
  style's own station layers, so it looks like a proposed station) and hides the existing tracks listed
  in `replaced.json` (OSM way ids). `python3 serve_overlay.py http://10.233.2.2:8000`, then open
  http://localhost:8765/. `overlay.html` (at `/crayon/overlay.html`) is a bare-MapLibre view without the UI.

Legacy (the original draft, traced off a Railmap app screenshot): `9099.png`, `9103.png`,
`osm.py`, `bway.py`, `osm_design2.py`, `osm_tracks.npz`, `bway_nw.npy`,
`jackson-heights-lirr-crayon.svg`. These need numpy/opencv/scikit-image and are no longer
part of the pipeline.
