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

MAIN_D = ("m 908.24753,1501.54391 -45.78258,-34.72991 c -75.92452,-57.59499 -145.54709,-169.87071 -177.91699,-318.93747 L 653.95736,1007.00365 C 643.71859,959.85306 622.43256,919.46598 576.58244,878.25811 L 537.12448,842.79518 C 486.46975,797.26914 413.20171,774.90907 324.17499,774.56886 l -115.25209,-0.44045")
PW_D = ("m 963.59357,1224.61809 -53.13296,7.50980 C 784.26836,1249.96379 696.20383,1155.30523 669.38425,1062.68479")
SPINES = {"lirr-main": MAIN_D, "lirr-pw": PW_D}

# station box: (x, y, w, h) in the rect's own frame, then rotated about the origin
STATION = dict(x=304.17192, y=1116.97676, w=30.926, h=90.343, angle=-17.473264)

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
# Georeference of this frame, hand-fitted from two anchors: a pixel in the ORIGINAL 9099.png
# screenshot (full 1080x2410 frame, before the Y0 crop) paired with the lat/lon of the thing it
# shows. The map is a rotated Google Maps view, so the transform is rotation + scale + offset.
# Adjust these two pairs to refine the fit.
ANCHORS = [
    ((478, 1256), (40.7456359, -73.9030518)),   # 61st Street-Woodside (7 train), where MLN crosses Roosevelt Ave
    ((278, 400),  (40.7704417, -73.9176868)),   # Astoria Boulevard (N/W), 31st St at Astoria Blvd
]

def merc(lat, lon):
    """lat/lon -> Web Mercator pixel coordinates at zoom 16"""
    n = 256 * 2**16
    x = (lon + 180) / 360 * n
    y = (1 - math.log(math.tan(math.radians(lat)) + 1 / math.cos(math.radians(lat))) / math.pi) / 2 * n
    return x, y

def _frame():
    (p0, g0), (p1, g1) = ANCHORS
    m0, m1 = complex(*merc(*g0)), complex(*merc(*g1))
    q0, q1 = complex(*p0), complex(*p1)
    a = (q1 - q0) / (m1 - m0)          # rotation+scale as one complex factor
    return a, q0 - a * m0
FRAME_A, FRAME_B = _frame()
FRAME_ZOOM = 16 + math.log2(abs(FRAME_A)); FRAME_ROT = math.degrees(math.atan2(FRAME_A.imag, FRAME_A.real))

# Final view adjustment applied to everything (map and spines alike), in SVG-frame px:
# x' = VIEW_SX*x + VIEW_TX, y' = VIEW_SY*y + VIEW_TY.  Hand-tuned in Inkscape by dragging the
# whole drawing, then made uniform so the map keeps its true aspect ratio.
VIEW_SX, VIEW_SY, VIEW_TX, VIEW_TY = 0.9790981, 0.9790981, -21.682839, 89.792042

def geo_to_svg(lat, lon):
    z = FRAME_A * complex(*merc(lat, lon)) + FRAME_B
    return VIEW_SX * z.real + VIEW_TX, VIEW_SY * (z.imag - Y0) + VIEW_TY

def svg_to_geo(x, y):
    """inverse of geo_to_svg: SVG-frame px -> (lat, lon)"""
    zx = (x - VIEW_TX) / VIEW_SX
    zy = (y - VIEW_TY) / VIEW_SY + Y0
    m = (complex(zx, zy) - FRAME_B) / FRAME_A
    n = 256 * 2**16
    lon = m.real / n * 360 - 180
    lat = math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * m.imag / n))))
    return lat, lon
