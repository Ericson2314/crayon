# LIRR reroute sketch (Queens)

Pipeline (run in order, all from this folder):

1. `python3 osm.py`        – traces the existing rail lines (CSXT, MLN, PWS, Harold, NYS) from 9099.png -> osm_tracks.npz
2. `python3 bway.py`      – traces the Broadway subway line NW of the station -> bway_nw.npy  (edit seed coords if needed)
3. `python3 osm_design2.py` – builds the new green alignment + station, patches UI from 9103.png -> lirr_reroute_osm.png
4. `python3 export_svg.py`  – same geometry as an editable SVG (embedded base PNG + vector paths) -> lirr_reroute.svg

Tuning knobs are in osm_design2.py: `Y_TOP/Y_PWS/Y_MLN` (where each connection meets the elevated ROW),
the `bez(...)` handle lengths (bigger = more gradual curve), `ROW=offset(CSXT,-7)` (how far east of CSXT), and `st,sd=at(CSXT,y=...)` (station).

Deps: pillow numpy opencv-python scikit-image scipy (cairosvg optional, to rasterize the SVG).
Scripts write to /mnt/user-data/outputs by default – change those paths to `.`.
