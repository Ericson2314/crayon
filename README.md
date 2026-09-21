# LIRR reroute sketch (Queens)

A proposal to reroute the LIRR Main Line from Harold interlocking along the CSX
Fremont Secondary to a new Jackson Heights station at Roosevelt Avenue, with a
connection to the Port Washington Branch, drawn as an overlay on OpenRailwayMap.

Written in Lean 4 (a Lake project; `nix develop` gives the toolchain).

- `Crayon/Design.lean` – the source: a railway horizontal alignment per line (start point
  and bearing, then tangents and spiral–arc–spiral curves with radii and lengths), the
  branch as a divergence from the main alignment, the station, and the *ties*: OSM ways
  and nodes that the tracks must join exactly at each end. Numbers that follow from the
  design are marked `fit`.
- `fit` (`Crayon/Fit.lean`) – solves those numbers into `fit.json` so the ties hold and the
  station sits over the corridor: start point and bearing, curve arcs and radii, tangent
  lengths, the divergence chainage.
- `export` (`Crayon/Export.lean`) – renders `lirr_reroute.geojson` (WGS84) in OpenRailwayMap's
  overlay format: one way per track, the station and platforms, each naming the tile layer
  whose style draws it, and `hides`, the existing tracks the proposal replaces
  (`Crayon/Replaced.lean`). Prints the minimum curve radius of each line.
- `test` (`Crayon/Test.lean`) – the smoke test: at every tie, end point on the OSM node (1 cm)
  and final slope equal to the way's (0.01°).
- `Crayon/Geometry.lean`, `Frame.lean`, `Osm.lean`, `Resolve.lean` – what those share: the
  alignment geometry (Euler spirals, integrated by curvature), the local metre frame, access
  to the OSM data, and the design merged with `fit.json`.
- `osm_rail.json`, `osm_roads.json` – railway ways and stations, and the BQE, from
  OpenStreetMap (Overpass export, ODbL), which the alignment is fitted against.

Pipeline: `lake build && .lake/build/bin/fit && .lake/build/bin/export && .lake/build/bin/test`.
With Nix: `nix build` renders the GeoJSON, `nix build .#link` a link to openrailwaymap.app
that carries the gzipped GeoJSON in its URL (replace the host for another instance), and
`nix flake check` runs the smoke test. The overlay needs an OpenRailwayMap with overlay
support (the `geojson-overlay` branch of the OpenRailwayMap-vector fork); the GeoJSON can
also be pasted into that map's overlay field.
