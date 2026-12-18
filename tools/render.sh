#!/bin/sh
# render.sh <crayon> <output-basename> <view> [png-suffix]
# Screenshots a crayon's GeoJSON over the local OpenRailwayMap. Needs render-proxy.py
# running on 8768 (see CLAUDE.md), python3 with websockets, and chromium.
R=${R:-$(dirname "$0")/../crayons}
OUT=${OUT:-/tmp/ovtest}; mkdir -p "$OUT"
packed=$(gzip -c -n "$R/$1/$2.geojson" | base64 -w0 | python3 -c "import sys,urllib.parse;print(urllib.parse.quote(sys.stdin.read().strip(),safe=''))")
printf "http://localhost:8768/?overlay-base64=%s#view=%s" "$packed" "$3" > "$OUT/$1$4.url"
python3 "$(dirname "$0")/render-cdp.py" "@$OUT/$1$4.url" /nonexistent-sub /dev/null "$OUT/$1$4.png"
