# LIRR reroute sketch (Queens)

Pipeline (run in order, all from this folder):

1. `python3 osm.py`        – traces the existing rail lines (CSXT, MLN, PWS, Harold, NYS) from 9099.png -> osm_tracks.npz
2. `python3 bway.py`      – traces the Broadway subway line NW of the station -> bway_nw.npy  (edit seed coords if needed)
3. `python3 osm_design2.py` – renders the alignment + station from spines.py over the map (UI patched from 9103.png) -> lirr_reroute_osm.png
4. `python3 export_svg.py`  – same geometry as an editable SVG (embedded base PNG + vector paths) -> lirr_reroute.svg

The alignment itself is hand-drawn: `spines.py` holds the SVG path data for the two lines and the station rect,
plus the shared styling. Edit `lirr_reroute.svg` in Inkscape, then paste the new `d` strings back into `spines.py`.
Steps 1-2 (track tracing) are no longer needed for the outputs; they were used to draft the original alignment.

Deps: pillow numpy opencv-python scikit-image scipy (cairosvg optional, to rasterize the SVG).
