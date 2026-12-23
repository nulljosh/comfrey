"""PNG copies of the icon, and the link preview. Uses the Chrome on this machine.

    uv run --with playwright --with pillow python3 scripts/gen_png.py
"""
import base64, io, os
from PIL import Image
from playwright.sync_api import sync_playwright
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
read = lambda p: open(os.path.join(ROOT, p), encoding="utf-8").read()
font = base64.b64encode(open(os.path.join(ROOT, "public/fonts/ComfreySans-Bold.woff2"), "rb").read()).decode()
CSS = f'<style>@font-face{{font-family:C;src:url(data:font/woff2;base64,{font})}}*{{margin:0}}svg{{display:block;width:100vw;height:100vh}}h1{{position:absolute;left:72px;top:84px;font:700 104px/1.02 C;letter-spacing:-.035em;color:#fff}}h1 em{{display:block;font-style:normal;color:#ffd0de}}b{{position:absolute;left:72px;bottom:56px;font:700 40px C;color:#fff}}</style>'
JOBS = [("brand/icon-1024.png", "brand/icon-tile.svg", 1024, 1024, ""), ("public/brand/icon-1024.png", "brand/icon-tile.svg", 1024, 1024, ""),
        ("public/apple-touch-icon.png", "brand/icon-tile.svg", 180, 180, ""), ("public/favicon-32.png", "icon.svg", 32, 32, ""),
        ("public/og.png", "public/meadow.svg", 1200, 630, "<h1>Feel better,<em>bit by bit.</em></h1><b>Comfrey</b>")]
with sync_playwright() as p:
    b = p.chromium.launch(channel="chrome", headless=True)
    for out, src, w, h, extra in JOBS:
        g = b.new_page(viewport={"width": w, "height": h}); g.set_content(CSS + read(src) + extra); g.wait_for_timeout(200)
        clear = src == "icon.svg"
        im = Image.open(io.BytesIO(g.screenshot(omit_background=clear)))
        (im if clear else im.convert("RGB")).save(os.path.join(ROOT, out), optimize=True)
    b.close()
print("saved", len(JOBS))
