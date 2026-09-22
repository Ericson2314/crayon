import http.server, sys, urllib.request, urllib.error, os, mimetypes
ORM="http://10.233.2.2:8000"; PORT=8768; WT=sys.argv[1]
mimetypes.add_type("text/javascript", ".mjs")
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        path=self.path.split("?")[0].split("#")[0]
        local=os.path.join(WT, "index.html" if path=="/" else path.lstrip("/"))
        if os.path.isfile(local):
            body=open(local,"rb").read(); ct=mimetypes.guess_type(local)[0] or "application/octet-stream"; st=200
        elif path=="/overlay.geojson":
            body=open("/tmp/ovtest/overlay.geojson","rb").read(); ct="application/geo+json"; st=200
        else:
            req=urllib.request.Request(ORM+self.path, headers={"Referer":ORM+"/","Accept-Encoding":"identity"})
            try:
                with urllib.request.urlopen(req, timeout=60) as r: body=r.read(); st=r.status; ct=r.headers.get("content-type","")
            except urllib.error.HTTPError as e: body=e.read(); st=e.code; ct=e.headers.get("content-type","")
        self.send_response(st); self.send_header("Content-Type",ct); self.send_header("Cache-Control","no-store"); self.send_header("Content-Length",str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self,*a): pass
http.server.ThreadingHTTPServer(("127.0.0.1",PORT),H).serve_forever()
