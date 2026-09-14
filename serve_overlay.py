"""Dev server that shows the crayon on top of an OpenRailwayMap instance.

Serves this folder under /crayon/ and proxies everything else to the instance,
patching its front page so that inject.js runs after the UI and adds the
GeoJSON to the UI's own map (all of the UI's interaction keeps working).
overlay.html is a bare-MapLibre alternative without the UI.

    python3 serve_overlay.py http://10.233.2.2:8000   # then open http://localhost:8765/
"""
import http.server, sys, urllib.request, urllib.error, os

ORM = (sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000").rstrip("/")
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
HERE = os.path.dirname(os.path.abspath(__file__))

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **kw): super().__init__(*a, directory=HERE, **kw)

    crayon = False

    def end_headers(self):
        # the crayon files change while iterating; never let the browser cache them
        if self.crayon: self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_GET(self):
        if self.path.startswith("/crayon/"):
            self.crayon = True
            self.path = self.path[len("/crayon"):]
            return super().do_GET()
        req = urllib.request.Request(ORM + self.path, headers={"Referer": ORM + "/", "Accept-Encoding": "identity"})
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                body = r.read(); status, headers = r.status, r.headers
        except urllib.error.HTTPError as e:
            body = e.read(); status, headers = e.code, e.headers
        if self.path.split("?")[0].split("#")[0] in ("/", "/index.html") and status == 200:
            body = body.replace(b"</body>", b'<script src="/crayon/inject.js" defer></script>\n</body>')
        self.send_response(status)
        for k, v in headers.items():
            if k.lower() in ("content-type", "cache-control", "content-encoding"): self.send_header(k, v)
        self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)

    def log_message(self, *a): pass

print(f"OpenRailwayMap with the crayon at http://localhost:{PORT}/ (map from {ORM}; bare overlay at /crayon/overlay.html)")
http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
