import asyncio, json, subprocess, time, urllib.request, sys, base64, websockets
url, sub_path, sub_file, shot = sys.argv[1:5]
url = open(url[1:]).read().strip() if url.startswith('@') else url
if 'expr' in dir() and isinstance(expr, str) and expr.startswith('@'): expr = open(expr[1:]).read()
body = open(sub_file,'rb').read()
chrome = subprocess.Popen(["chromium","--headless","--no-sandbox","--disable-gpu","--use-angle=swiftshader","--enable-unsafe-swiftshader","--window-size=1200,900","--remote-debugging-port=9333","about:blank"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
for _ in range(60):
    try: targets = json.load(urllib.request.urlopen("http://127.0.0.1:9333/json")); break
    except Exception: time.sleep(0.5)
ws_url = [t for t in targets if t["type"]=="page"][0]["webSocketDebuggerUrl"]
async def main():
    async with websockets.connect(ws_url, max_size=None) as ws:
        n = 0; pending = {}
        async def send(method, params=None):
            nonlocal n; n += 1
            await ws.send(json.dumps({"id": n, "method": method, "params": params or {}})); return n
        await send("Fetch.enable", {"patterns": [{"urlPattern": "*"+sub_path+"*", "requestStage": "Request"}]})
        await send("Page.navigate", {"url": url})
        deadline = time.time() + 25; hits = 0; shot_id = None
        while time.time() < deadline:
            try: m = json.loads(await asyncio.wait_for(ws.recv(), timeout=1))
            except asyncio.TimeoutError: continue
            if m.get("method") == "Fetch.requestPaused":
                hits += 1
                ct = "application/json" if sub_path.endswith("json") else "text/javascript"
                await send("Fetch.fulfillRequest", {"requestId": m["params"]["requestId"], "responseCode": 200,
                    "responseHeaders": [{"name":"Content-Type","value":ct},{"name":"Access-Control-Allow-Origin","value":"*"}],
                    "body": base64.b64encode(body).decode()})
        shot_id = await send("Page.captureScreenshot", {"format": "png"})
        while True:
            m = json.loads(await ws.recv())
            if m.get("id") == shot_id:
                open(shot, "wb").write(base64.b64decode(m["result"]["data"])); break
        print(f"substituted {sub_path} {hits}x; screenshot {shot} {len(open(shot,'rb').read())} bytes")
asyncio.run(main()); chrome.terminate()
