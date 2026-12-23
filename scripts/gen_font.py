"""Comfrey Sans: Inter (The Inter Project Authors, SIL Open Font License 1.1), renamed, with its full stop redrawn as a leaf.

Inter is the brief (Joshua, 2026-12-23): like San Francisco, with proportionally spaced letters and figures. San Francisco
itself may only be used on Apple's systems. Same method as Kernel Sans: pinned release, renamed, license shipped beside
the fonts, copyright kept in the name table. Four weights, Latin only, every build the same bytes.

    uv run --with fonttools --with brotli python3 scripts/gen_font.py           # fonts/ and public/fonts/
    uv run --with fonttools --with brotli python3 scripts/gen_font.py --check
"""
import io, os, sys, urllib.request
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TTF, WEB = os.path.join(HERE, "fonts"), os.path.join(HERE, "public", "fonts")
SOURCE = "https://cdn.jsdelivr.net/npm/@fontsource/inter@5.2.8/"
WEIGHTS = {"Regular": 400, "Medium": 500, "Semibold": 600, "Bold": 700}
NAME, FILE = "Comfrey Sans", "ComfreySans"
COPYRIGHT = "Copyright 2016 The Inter Project Authors (https://github.com/rsms/inter). Comfrey Sans is Inter, renamed."
LICENSE = "This Font Software is licensed under the SIL Open Font License, Version 1.1."
K = 0.5523


def fetch(path):
    with urllib.request.urlopen(SOURCE + path, timeout=60) as r:
        return r.read()


def leaf(pen, x0, y0, x1, y1):
    """A round dot with one point, at the top right."""
    cx, cy, r, s = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2
    pen.moveTo((x1, y1)); pen.lineTo((x1, cy))
    pen.curveTo((x1, cy - K * s), (cx + K * r, y0), (cx, y0))
    pen.curveTo((cx - K * r, y0), (x0, cy - K * s), (x0, cy))
    pen.curveTo((x0, cy + K * s), (cx - K * r, y1), (cx, y1))
    pen.closePath()


def build(weight, style):
    font = TTFont(io.BytesIO(fetch(f"files/inter-latin-{weight}-normal.woff2")))
    glyphs, name = font.getGlyphSet(), font.getBestCmap()[ord(".")]
    bp = BoundsPen(glyphs); glyphs[name].draw(bp)
    pen = TTGlyphPen(glyphs); leaf(Cu2QuPen(pen, 1), *bp.bounds)
    g = pen.glyph(); g.recalcBounds(font["glyf"])
    font["glyf"][name] = g
    font["hmtx"][name] = (font["hmtx"][name][0], g.xMin)
    table = font["name"]; table.names = []
    for nid, text in {0: COPYRIGHT, 1: NAME, 2: style, 3: f"{FILE}-{style}", 4: f"{NAME} {style}", 5: "Version 1.000",
                      6: f"{FILE}-{style}", 13: LICENSE, 14: "https://openfontlicense.org", 16: NAME, 17: style}.items():
        table.setName(text, nid, 3, 1, 0x409)
    font["head"].created = font["head"].modified = 3_700_000_000
    return font


def check():
    assert os.path.exists(os.path.join(TTF, "OFL.txt")) and os.path.exists(os.path.join(WEB, "OFL.txt")), "the license must ship with the fonts"
    for style in WEIGHTS:
        for path in (os.path.join(TTF, f"{FILE}-{style}.ttf"), os.path.join(WEB, f"{FILE}-{style}.woff2")):
            f = TTFont(path); cmap, w = f.getBestCmap(), lambda c: f["hmtx"][cmap[ord(c)]][0]
            assert f["name"].getDebugName(1) == NAME and "Inter Project" in f["name"].getDebugName(0) and "Open Font" in f["name"].getDebugName(13)
            assert w("i") < w("n") < w("m"), "letters are not proportional"
            assert w("1") < w("0"), "figures are not proportional"
    print(f"font ok: {NAME}, {len(WEIGHTS)} weights, proportional letters and figures")


def main():
    if "--check" in sys.argv:
        return check()
    for d in (TTF, WEB):
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, "OFL.txt"), "wb") as f:
            f.write(fetch("LICENSE"))
    for style, weight in WEIGHTS.items():
        font = build(weight, style)
        for flavor, path in ((None, os.path.join(TTF, f"{FILE}-{style}.ttf")), ("woff2", os.path.join(WEB, f"{FILE}-{style}.woff2"))):
            font.flavor = flavor; font.save(path, reorderTables=False)
    check()


main()
