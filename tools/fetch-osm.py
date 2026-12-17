#!/usr/bin/env python3
"""Fetch a crayon's OSM extract from Overpass: the railway ways in a bounding box, as the raw
Overpass JSON (`out geom`), with disused and abandoned track too (for the snapshots of what an
overlay removes).

    fetch-osm.py <out.json> <south> <west> <north> <east>
    fetch-osm.py <out.json> --around <guide.json> [margin metres, default 400]

`--around` takes the bounding box of a guide line ([[lon, lat], ...]) grown by the margin.
Overpass needs a user agent and is often busy, so it retries, alternating two instances.
"""
import json, math, sys, time, urllib.parse, urllib.request

SERVERS = ['https://overpass-api.de/api/interpreter',
           'https://maps.mail.ru/osm/tools/overpass/api/interpreter']

def fetch(query):
    for _ in range(12):
        for url in SERVERS:
            try:
                req = urllib.request.Request(url, data=urllib.parse.urlencode({'data': query}).encode(),
                                             headers={'User-Agent': 'crayon-tool/1'})
                body = urllib.request.urlopen(req, timeout=600).read()
                json.loads(body)
                return body
            except Exception as e:
                print(f'retry {url}: {e}', file=sys.stderr, flush=True)
                time.sleep(20)
    raise SystemExit('Overpass failed')

def main(args):
    out = args[0]
    if args[1] == '--around':
        pts = json.load(open(args[2])); margin = float(args[3]) if len(args) > 3 else 400.0
        lat = sum(p[1] for p in pts) / len(pts)
        dlat = margin / 111320.0; dlon = margin / (111320.0 * math.cos(math.radians(lat)))
        s, w = min(p[1] for p in pts) - dlat, min(p[0] for p in pts) - dlon
        n, e = max(p[1] for p in pts) + dlat, max(p[0] for p in pts) + dlon
    else:
        s, w, n, e = map(float, args[1:5])
    q = (f'[out:json][timeout:300];way["railway"~"^(rail|light_rail|subway|disused|abandoned)$"]'
         f'({s:.5f},{w:.5f},{n:.5f},{e:.5f});out geom;')
    body = fetch(q)
    open(out, 'wb').write(body)
    print(f'{out}: {len(json.loads(body)["elements"])} ways')

if __name__ == '__main__':
    main(sys.argv[1:])
