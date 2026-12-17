#!/usr/bin/env python3
"""A Better Billion (NYU Marron Institute's Transit Costs Project, transitcosts.com/a-better-billion.html):
its lines and stations, from the ArcGIS layers behind the report's story map, as guides for the
crayons.

    abb.py fetch <dir>                       download the layers into <dir> (GeoJSON, WGS84)
    abb.py lines <dir>                       list the lines
    abb.py guide <dir> <name> [reverse]      a line's drawn points, [[lon, lat], ...]
    abb.py stations <dir> <guide.json> [m]   the stations within m metres (default 150) of a
                                             guide, in order along it, as Lean `Station`s
"""
import json, math, os, sys, urllib.request

SERVICE = 'https://services6.arcgis.com/OO2s4OoyCZkYJ6oE/arcgis/rest/services'
LINES = ['abb_current_line', 'abb_ph1_line', 'abb_ph2a_lines', 'abb_ph3a_lines', 'abb_ph4_line']
POINTS = ['abb_current_point', 'abb_ph1_point', 'abb_ph2_point', 'abb_ph3_point', 'abb_ph4_point']

def fetch(d):
    os.makedirs(d, exist_ok=True)
    for layer in LINES + POINTS:
        url = f'{SERVICE}/{layer}/FeatureServer/0/query?where=1%3D1&outFields=*&outSR=4326&f=geojson'
        body = urllib.request.urlopen(url, timeout=120).read()
        open(os.path.join(d, layer + '.geojson'), 'wb').write(body)
        print(layer, len(json.loads(body)['features']))

def features(d, layers):
    for layer in layers:
        for f in json.load(open(os.path.join(d, layer + '.geojson')))['features']:
            yield layer, f

def name(f): return (f['properties'].get('Name') or '').strip()

def parts(geom):
    return [geom['coordinates']] if geom['type'] == 'LineString' else geom['coordinates']

def lines(d):
    for layer, f in features(d, LINES):
        for p in parts(f['geometry']):
            print(f'{layer}\t{name(f)}\t{len(p)} points\t{p[0][:2]} -> {p[-1][:2]}')

def guide(d, wanted, reverse=False):
    for _, f in features(d, LINES):
        if name(f) == wanted:
            pts = [c[:2] for p in parts(f['geometry']) for c in p]
            print(json.dumps(pts[::-1] if reverse else pts))
            return
    raise SystemExit(f'no line {wanted}')

def stations(d, guidePath, maxDist=150.0):
    g = json.load(open(guidePath))
    lat0 = g[0][1]; m = 111320.0 * math.cos(math.radians(lat0))
    xy = lambda p: (p[0] * m, p[1] * 111320.0)
    G = [xy(p) for p in g]
    chain = [0.0]
    for a, b in zip(G, G[1:]): chain.append(chain[-1] + math.dist(a, b))
    found = []
    for layer, f in features(d, POINTS):
        p = xy(f['geometry']['coordinates'][:2]); best = None
        for k, (a, b) in enumerate(zip(G, G[1:])):
            dx, dy = b[0] - a[0], b[1] - a[1]; L2 = dx * dx + dy * dy or 1e-9
            t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / L2))
            dist = math.hypot(a[0] + t * dx - p[0], a[1] + t * dy - p[1])
            if best is None or dist < best[0]: best = (dist, chain[k] + t * math.sqrt(L2))
        if best[0] <= maxDist: found.append((best[1], best[0], name(f), f['geometry']['coordinates'][:2], layer))
    for s, dist, n, c, layer in sorted(found):
        ident = ''.join(w.capitalize() for w in ''.join(ch if ch.isalnum() else ' ' for ch in n).split())
        ident = ident[0].lower() + ident[1:] if ident else 'station'
        print(f'-- {layer}, {dist:.0f} m off the guide, at {s:.0f} m')
        print(f'def {ident} : Station := {{\n  name := "{n}"\n  on := "line"\n  near := ⟨{c[0]:.6f}, {c[1]:.6f}⟩\n'
              f'  length := 183\n  platforms := sides\n  edgeGap := 1.6\n}}\n')

if __name__ == '__main__':
    cmd, *a = sys.argv[1:]
    if cmd == 'fetch': fetch(a[0])
    elif cmd == 'lines': lines(a[0])
    elif cmd == 'guide': guide(a[0], a[1], len(a) > 2 and a[2] == 'reverse')
    elif cmd == 'stations': stations(a[0], a[1], float(a[2]) if len(a) > 2 else 150.0)
    else: print(__doc__)
