"""Render the OpenStreetMap railway data (osm_rail.json, from Overpass) as SVG,
following the OpenRailwayMap "infrastructure" CartoCSS style (standard.mss),
which is what the Railmap app overlays on its dark basemap.

Only the rules that matter at zoom >= 13 are implemented: fill colour/width by
railway type, usage and service; white casing (+2); black bridge casing (+4);
tunnels screened with grey; dashes for disused/abandoned/construction.
"""
import json
from spines import geo_to_svg, W, H

# widths are CartoCSS px at 1x; the screenshot was rendered at ~2x
WIDTH_SCALE = 2
BG = "#242f3e"           # Railmap dark basemap colour (what the UI patches used)
CASING = "#ffffff"; CASING_ADD = 2
BRIDGE_CASING = "#000000"; BRIDGE_ADD = 4
TUNNEL = "#979797"; TUNNEL_ADD = 2
COLORS = dict(main="#ff8100", highspeed="#ff0c00", branch="#c4b600", no_usage="#000000",
              disused="#70584d", abandoned="#7f6a62", razed="#94847e", tram="#d877b8",
              subway="#0300c3", light_rail="#00bd14", siding="#000000", yard="#000000",
              spur="#87491d", industrial="#87491d", construction="#000000")
DASH = dict(abandoned="5,5", razed="3,7", construction="9,9")

def classify(t):
    """-> (colour, width, dasharray) per standard.mss, or None if not drawn"""
    rw = t.get("railway"); usage = t.get("usage"); service = t.get("service")
    if rw in ("disused", "abandoned", "razed", "construction"):
        return COLORS[rw], 2, DASH.get(rw)
    if rw == "rail":
        if usage == "main" and not service: return COLORS["highspeed" if t.get("highspeed") == "yes" else "main"], 3.5, None
        if usage == "branch" and not service: return COLORS["branch"], 3.5, None
        if usage == "industrial": return COLORS["industrial"], 1.5 if service else 2, None
        if service in ("siding", "crossover"): return COLORS["siding"], 2, None
        if service == "yard": return COLORS["yard"], 1.5, None
        if service == "spur": return COLORS["spur"], 1.5, None
        if not usage and not service: return COLORS["no_usage"], 2, None
        return COLORS["no_usage"], 1.5, None
    if rw in ("subway", "light_rail", "tram"):
        return COLORS[rw], 1.5 if service else 3, None
    return None

def load(path="osm_rail.json"):
    data = json.load(open(path))
    ways, stations = [], []
    for el in data["elements"]:
        t = el.get("tags", {})
        if el["type"] == "way":
            pts = [geo_to_svg(p["lat"], p["lon"]) for p in el["geometry"]]
            if all(x < -50 or x > W + 50 or y < -50 or y > H + 50 for x, y in pts): continue
            sty = classify(t)
            if sty: ways.append((el["id"], t, pts, sty))
        elif el["type"] == "node" and t.get("name") and t.get("railway") == "station":
            x, y = geo_to_svg(el["lat"], el["lon"])
            if 0 <= x <= W and 0 <= y <= H: stations.append((el["id"], t, (x, y)))
    return ways, stations

def d_of(pts): return "M " + " L ".join(f"{x:.1f},{y:.1f}" for x, y in pts)

def esc(s): return s.replace("&", "&amp;").replace("<", "&lt;").replace('"', "&quot;")

def sw(w): return f"{w * WIDTH_SCALE:.1f}"

def originals(ways):
    """The one editable <path> per way, grouped by style so the group carries the stroke
    and clones don't inherit it."""
    groups = {}
    for wid, t, pts, sty in ways: groups.setdefault(sty, []).append((wid, t, pts))
    out = []
    for (col, w, dash), items in groups.items():
        attrs = f'stroke="{col}" stroke-width="{sw(w)}"'
        if dash: attrs += f' stroke-dasharray="{",".join(sw(float(v)) for v in dash.split(","))}"'
        out.append(f'      <g {attrs}>')
        for wid, t, pts in items:
            out.append(f'        <path id="osm-{wid}" d="{d_of(pts)}"><title>{esc(t.get("name", t.get("railway", "")))}</title></path>')
        out.append('      </g>')
    return "\n".join(out)

def clones(ways, stroke, add, blend=None):
    """Locked <use> clones of the originals, restyled for a casing/screen layer."""
    style = f' style="mix-blend-mode:{blend}"' if blend else ""
    return "\n".join(f'      <use xlink:href="#osm-{wid}" stroke="{stroke}" stroke-width="{sw(w + add)}"{style}/>'
                     for wid, t, pts, (col, w, dash) in ways)

LOCK = 'sodipodi:insensitive="true"'   # Inkscape: layer can't be selected, so drags grab the originals

def render(path="osm_rail.json"):
    ways, stations = load(path)
    tunnels = [w for w in ways if w[1].get("tunnel") == "yes"]
    bridges = [w for w in ways if w[1].get("bridge") == "yes" and w[1].get("tunnel") != "yes"]
    ground = [w for w in ways if w not in tunnels and w not in bridges]
    common = 'fill="none" stroke-linecap="round" stroke-linejoin="round"'
    g = ['  <g id="osm-basemap">', f'    <rect width="{W}" height="{H}" fill="{BG}"/>',
         '    <!-- Each OSM way is drawn once as an editable <path> in a *-fill group; the casing/screen',
         '         layers are locked <use> clones of it, so moving a line in Inkscape moves all its layers. -->',
         f'    <g id="osm-tunnel-casing" {common} {LOCK}>', clones(tunnels, CASING, CASING_ADD), '    </g>',
         f'    <g id="osm-tunnel-fill" {common}>', originals(tunnels), '    </g>',
         f'    <g id="osm-tunnel-screen" {common} {LOCK}>', clones(tunnels, TUNNEL, TUNNEL_ADD, blend="screen"), '    </g>',
         f'    <g id="osm-casing" {common} {LOCK}>', clones(ground, CASING, CASING_ADD), '    </g>',
         f'    <g id="osm-fill" {common}>', originals(ground), '    </g>',
         f'    <g id="osm-bridge-casing" fill="none" stroke-linecap="butt" stroke-linejoin="round" {LOCK}>', clones(bridges, BRIDGE_CASING, BRIDGE_ADD), '    </g>',
         f'    <g id="osm-bridge-fill" {common}>', originals(bridges), '    </g>',
         '    <g id="osm-stations" font-family="sans-serif" font-size="22" fill="#ffffff">']
    for nid, t, (x, y) in stations:
        g.append(f'      <circle cx="{x:.1f}" cy="{y:.1f}" r="6" fill="#ffffff" stroke="#000000" stroke-width="2"/>'
                 f'<text x="{x+10:.1f}" y="{y+8:.1f}" stroke="#000000" stroke-width="4" paint-order="stroke">{esc(t["name"])}</text>')
    g.append('    </g>\n  </g>')
    return "\n".join(g)

if __name__ == "__main__":
    ways, stations = load(); print(len(ways), "ways,", len(stations), "stations in frame")
