"""The README's one picture: a GIF that walks through the whole web app, with a few days of made-up data. Needs ffmpeg, and once: uv run --with playwright playwright install ffmpeg

    npm run build && uv run --with playwright python3 scripts/shots.py [face.mjpeg]

The face scan needs a camera, so give it a clip of a face you may use. Only the line drawing ends up in the GIF.
"""
import base64, json, os, subprocess, sys, tempfile, time, urllib.request
from playwright.sync_api import sync_playwright
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "screenshots/demo.gif")
URL = "http://localhost:4199"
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
CLIP = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else None
server = subprocess.Popen(["npx", "vite", "preview", "--port", "4199", "--strictPort"], cwd=ROOT, stdout=subprocess.DEVNULL, start_new_session=True)
try:
    for _ in range(50):
        try: urllib.request.urlopen(URL); break
        except OSError: time.sleep(.2)
    with sync_playwright() as p, tempfile.TemporaryDirectory() as tmp:
        cam = ["--use-fake-ui-for-media-stream", "--use-fake-device-for-media-stream", f"--use-file-for-fake-video-capture={CLIP}"] if CLIP else []
        b = p.chromium.launch(channel="chrome", headless=True, args=cam)
        size = {"width": 390, "height": 760}
        c = b.new_context(viewport=size, is_mobile=True, has_touch=True, service_workers="block", record_video_dir=tmp, record_video_size=size)
        c.route("**/*", lambda r: r.continue_() if r.request.url.startswith((URL, "blob:")) and "/api/" not in r.request.url else r.abort())
        g = c.new_page(); born = time.time(); cuts = []
        def scene(seconds, act=None):
            """Keep the next few seconds. Whatever happens between scenes is cut."""
            start = time.time() - born
            if act: act()
            g.wait_for_timeout(max(0, seconds * 1000 - (time.time() - born - start) * 1000)); cuts.append((start, time.time() - born))
        def glide(y): g.evaluate("(y) => scrollTo({ top: y, behavior: 'smooth' })", y); g.wait_for_timeout(700)
        def go(path): g.goto(f"{URL}/#{path}"); g.evaluate("scrollTo(0, 0)"); g.wait_for_timeout(700)
        g.goto(URL); g.wait_for_selector(".lp-hero h1"); g.wait_for_timeout(800)
        scene(2.6, lambda: (g.wait_for_timeout(900), glide(420)))
        g.evaluate(SEED.replace("VERSION", json.dumps(version)), SESSION); g.reload()
        scene(1.6)
        g.wait_for_timeout(700)
        scene(1.8, lambda: (g.wait_for_timeout(500), g.locator(".mx-today button").nth(1).click()))
        go("/looksmaxxing"); scene(2, lambda: (g.wait_for_timeout(500), glide(430)))
        if CLIP:
            go("/face-scan"); g.click(".fs-start"); g.click(".fs-rec:not([disabled])", timeout=30000); g.wait_for_selector(".fs-take", timeout=60000)
            g.evaluate("scrollTo(0, 0)"); scene(4, lambda: (g.wait_for_timeout(1800), glide(380)))
        go("/feet"); scene(2.6, lambda: (g.wait_for_timeout(500), g.locator(".bm-zone").nth(5).click(force=True), g.wait_for_timeout(500), glide(380)))
        go("/substances"); scene(1.6)
        go("/interactions"); scene(1.6)
        go("/browse"); scene(1.6)
        video = g.video; c.close()
        keep = "+".join(f"between(t,{a:.2f},{z:.2f})" for a, z in cuts)
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", video.path(), "-vf", f"select='{keep}',setpts=N/FRAME_RATE/TB,fps=12,scale=320:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=bayer:bayer_scale=4", OUT], check=True)
        b.close()
finally:
    os.killpg(server.pid, 15)
print("saved", OUT, os.path.getsize(OUT) // 1024, "KB")
