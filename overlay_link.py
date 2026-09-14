"""Writes `lirr_reroute.link`: a link to an OpenRailwayMap instance that draws the crayon as an
overlay (the GeoJSON travels gzipped in the link as `#overlay-base64=`; nothing is hosted).
The instance's own overlay support draws it with the map's style, hides the replaced tracks
and gives the features hover and popups.

    python3 overlay_link.py http://10.233.2.2:8000
"""
import base64, gzip, os, sys, urllib.parse

ORM = (sys.argv[1] if len(sys.argv) > 1 else "https://openrailwaymap.app").rstrip("/")
HERE = os.path.dirname(os.path.abspath(__file__))
VIEW = "view=13/40.745/-73.9"

packed = base64.b64encode(gzip.compress(open(os.path.join(HERE, "lirr_reroute.geojson"), "rb").read())).decode()
link = f"{ORM}/#{VIEW}&overlay-base64={urllib.parse.quote(packed, safe='')}"
open(os.path.join(HERE, "lirr_reroute.link"), "w").write(link)
print(f"lirr_reroute.link written ({len(link)} characters); the GeoJSON can also be pasted into the map's overlay field")
