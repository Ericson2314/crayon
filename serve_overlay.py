"""Dev server for overlay.html: serves this folder under /crayon/ and proxies
everything else to an OpenRailwayMap instance, so the page, the map's ES
modules and its worker are all same-origin.

    python3 serve_overlay.py http://10.233.2.2:8000   # then open http://localhost:8765/crayon/overlay.html
"""
import http.server, sys, urllib.request, urllib.error, os

ORM = (sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000").rstrip("/")
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
HERE = os.path.dirname(os.path.abspath(__file__))

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **kw): super().__init__(*a, directory=HERE, **kw)

    def do_GET(self):
        if self.path.startswith("/crayon/"):
            self.path = self.path[len("/crayon"):]
            return super().do_GET()
        req = urllib.request.Request(ORM + self.path, headers={"Referer": ORM + "/", "Accept-Encoding": "identity"})
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                body = r.read(); status, headers = r.status, r.headers
        except urllib.error.HTTPError as e:
            body = e.read(); status, headers = e.code, e.headers
        self.send_response(status)
        for k, v in headers.items():
            if k.lower() in ("content-type", "cache-control", "content-encoding"): self.send_header(k, v)
        self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)

    def log_message(self, *a): pass

print(f"overlay at http://localhost:{PORT}/crayon/overlay.html (map from {ORM})")
http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
