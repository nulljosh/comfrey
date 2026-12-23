"""README pictures of the web app, on a phone-sized screen with a few days of made-up data.

    npm run build && uv run --with playwright python3 scripts/shots.py
"""
import base64, json, os, subprocess, time, urllib.request
from playwright.sync_api import sync_playwright
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "screenshots/web")
URL = "http://localhost:4199"
PAGES = {"today": "/", "looks": "/looksmaxxing", "feet": "/feet", "body": "/body", "more": "/browse"}
# A local stand-in session. No account is touched: every call to the API is blocked below.
jwt = "x." + base64.b64encode(json.dumps({"exp": 4102444800}).encode()).decode() + ".x"
SESSION = json.dumps({"access_token": jwt, "refresh_token": "x", "user": {"id": "local", "email": "you@example.com"}})
SEED = """(session) => {
  const day = (n) => { const d = new Date(); d.setDate(d.getDate() - n); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`; };
  const ids = ['skincare', 'teeth', 'strength', 'sleep'], done = {};
  [0, 1, 2, 4, 5].forEach((n) => { done[day(n)] = Object.fromEntries(ids.slice(0, 2 + n % 3).map((i) => [i, true])); });
  localStorage.setItem('spark.session', session);
  localStorage.setItem('dose:theme', 'light');
  localStorage.setItem('dose_whats_new_seen', VERSION);
  localStorage.setItem('dose:maxxing', JSON.stringify({ done }));
}"""
version = json.load(open(os.path.join(ROOT, "package.json")))["version"]
os.makedirs(OUT, exist_ok=True)
server = subprocess.Popen(["npx", "vite", "preview", "--port", "4199", "--strictPort"], cwd=ROOT, stdout=subprocess.DEVNULL, start_new_session=True)
try:
    for _ in range(50):
        try: urllib.request.urlopen(URL); break
        except OSError: time.sleep(.2)
    with sync_playwright() as p:
        b = p.chromium.launch(channel="chrome", headless=True)
        c = b.new_context(viewport={"width": 390, "height": 844}, device_scale_factor=2, is_mobile=True, has_touch=True, service_workers="block")
        c.route("**/*", lambda r: r.continue_() if r.request.url.startswith(URL) and "/api/" not in r.request.url else r.abort())
        g = c.new_page(); g.goto(URL + "/privacy.html")
        g.evaluate(SEED.replace("VERSION", json.dumps(version)), SESSION)
        for name, path in PAGES.items():
            g.goto(f"{URL}/#{path}"); g.reload(); g.wait_for_selector("nav.nav"); g.wait_for_timeout(2500)
            g.screenshot(path=os.path.join(OUT, name + ".png"))
        b.close()
finally:
    os.killpg(server.pid, 15)
print("saved", len(PAGES))
