"""Hand-drawn alignment ("spines") for the LIRR reroute.

The geometry below was drawn/edited in Inkscape on top of the exported SVG and
copied back here verbatim, so this file is the single source of truth: both the
raster (osm_design2.py) and the SVG (export_svg.py) are generated from it.
Coordinates are in the cropped SVG frame (y is offset by Y0 from the 9099.png
frame).  To change the alignment, edit lirr_reroute.svg in Inkscape and paste
the new `d` strings / station rect back in here.
"""
import math, re

Y0, Y1 = 340, 2095          # crop of 9099.png that the SVG frame covers
W, H = 1080, Y1 - Y0

MAIN_D = ("m 863.25082,1421.3495 -44.41013,-34.5981 c -73.64847,-57.3764 -141.1839,-169.226 "
          "-172.58343,-317.727 L 616.58371,928.68617 C 606.65188,881.71453 586.00396,841.48073 "
          "541.52833,800.42925 L 503.25322,765.10092 C 454.11701,719.74766 383.04538,697.47246 "
          "296.68749,697.13353 l -111.79708,-0.43878")
PW_D = ("m 916.93771,1145.4747 -51.54015,7.4813 C 742.98828,1170.7242 657.56373,1076.4249 "
        "631.54814,984.15599")
SPINES = {"lirr-main": MAIN_D, "lirr-pw": PW_D}

# station box: (x, y, w, h) in the rect's own frame, then rotated about the origin
STATION = dict(x=292.51187, y=1031.2037, w=30, h=90, angle=-17.473264)

# styling (shared by raster and SVG)
RAIL_COLOR = "#c5ff00"; RAIL_WIDTH = 20
HALO_COLOR = "#0a0e16"; HALO_WIDTH = RAIL_WIDTH + 9; HALO_OPACITY = 0.6

def hex_rgb(h): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5))

def _cubic(p0, p1, p2, p3, n):
    for i in range(1, n + 1):
        u = i / n; v = 1 - u
        yield (v*v*v*p0[0] + 3*v*v*u*p1[0] + 3*v*u*u*p2[0] + u*u*u*p3[0],
               v*v*v*p0[1] + 3*v*v*u*p1[1] + 3*v*u*u*p2[1] + u*u*u*p3[1])

def flatten(d, step=2.0):
    """SVG path data -> list of (x, y) points, roughly `step` px apart.
    Supports M/m L/l H/h V/v C/c Z/z (all Inkscape emits for these paths)."""
    toks = re.findall(r"[MmLlHhVvCcZz]|-?[\d.]+(?:e-?\d+)?", d)
    pts = []; cur = (0.0, 0.0); start = cur; cmd = None; i = 0
    def num():
        nonlocal i; i += 1; return float(toks[i-1])
    while i < len(toks):
        if toks[i].isalpha(): cmd = toks[i]; i += 1
        rel = cmd.islower(); c = cmd.upper()
        if c == "Z": cur = start; pts.append(cur); continue
        if c == "M":
            x, y = num(), num(); cur = (cur[0]+x, cur[1]+y) if rel else (x, y)
            start = cur; pts.append(cur); cmd = "l" if rel else "L"; continue
        if c in "LHV":
            if c == "L": x, y = num(), num()
            elif c == "H": x = num(); y = 0.0 if rel else cur[1]
            else: y = num(); x = 0.0 if rel else cur[0]
            nxt = (cur[0]+x, cur[1]+y) if rel else (x, y)
            n = max(1, int(math.dist(cur, nxt) / step))
            pts += [(cur[0]+(nxt[0]-cur[0])*k/n, cur[1]+(nxt[1]-cur[1])*k/n) for k in range(1, n+1)]
            cur = nxt; continue
        if c == "C":
            q = [(num(), num()) for _ in range(3)]
            if rel: q = [(cur[0]+a, cur[1]+b) for a, b in q]
            approx = math.dist(cur, q[0]) + math.dist(q[0], q[1]) + math.dist(q[1], q[2])
            n = max(4, int(approx / step))
            pts += list(_cubic(cur, q[0], q[1], q[2], n)); cur = q[2]; continue
        raise ValueError(f"unsupported path command {cmd!r}")
    return pts

def station_box():
    """Four corners of the station rectangle in SVG-frame coordinates."""
    s = STATION; a = math.radians(s["angle"]); ca, sa = math.cos(a), math.sin(a)
    corners = [(s["x"], s["y"]), (s["x"]+s["w"], s["y"]), (s["x"]+s["w"], s["y"]+s["h"]), (s["x"], s["y"]+s["h"])]
    return [(x*ca - y*sa, x*sa + y*ca) for x, y in corners]

if __name__ == "__main__":
    for k, d in SPINES.items():
        p = flatten(d); print(k, len(p), "pts", "from", tuple(round(v) for v in p[0]), "to", tuple(round(v) for v in p[-1]))
    print("station corners", [tuple(round(v) for v in c) for c in station_box()])
