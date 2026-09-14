"""Serves this folder (the GeoJSON) for an OpenRailwayMap instance to draw as an overlay,
and prints the links: the instance's own overlay support (`#overlay-url=`) draws it, hides
the replaced tracks and gives it hover and popups.

    python3 serve_overlay.py http://10.233.2.2:8000   # then open a URL it prints
"""
import base64, gzip, http.server, os, sys, urllib.parse

ORM = (sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000").rstrip("/")
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
HERE = os.path.dirname(os.path.abspath(__file__))
VIEW = "view=13/40.745/-73.9"

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **kw): super().__init__(*a, directory=HERE, **kw)

    def end_headers(self):
        # the file changes while iterating: never let the browser cache it; and the map is on
        # another origin
        self.send_header("Cache-Control", "no-store")
        self.send_header("Access-Control-Allow-Origin", "*")
        super().end_headers()

    def log_message(self, *a): pass

url = urllib.parse.quote(f"http://localhost:{PORT}/lirr_reroute.geojson", safe="")
print(f"served from here:  {ORM}/#{VIEW}&overlay-url={url}")
# the file itself in the link (gzip, base64), for sharing without a server
packed = base64.b64encode(gzip.compress(open(os.path.join(HERE, "lirr_reroute.geojson"), "rb").read())).decode()
link = f"{ORM}/#{VIEW}&overlay-base64={urllib.parse.quote(packed, safe='')}"
open(os.path.join(HERE, "lirr_reroute.link"), "w").write(link)
print(f"self-contained:    lirr_reroute.link ({len(link)} characters)")
http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
