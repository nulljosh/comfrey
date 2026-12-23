"""Draws the Comfrey icon, the flat mark and the meadow behind the landing page, all from the same heart-shaped flower.

    python3 scripts/gen_brand.py     # brand/ and public/. PNG sizes come from scripts/gen_png.py
"""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# One flower: two petals, blue and pink like real comfrey, that meet as a heart. The point is at 0,0.
PETAL = "M0,0C-190,-110 -300,-220 -300,-350C-300,-455 -225,-520 -145,-520C-70,-520 -18,-470 0,-400z"
SHINE = "M-236,-330C-240,-400 -200,-446 -150,-456"
LEAF = "M0,0C60,-84 190,-96 300,-20C200,56 74,66 0,0z"


def bloom(x, y, s, rot=0):
    return (f'<g transform="translate({x} {y}) rotate({rot}) scale({s})"><path d="{PETAL}" transform="scale(-1 1)" fill="url(#pink)"/><path d="{PETAL}" fill="url(#blue)"/>'
            f'<path d="{SHINE}" fill="none" stroke="#fff" stroke-opacity=".5" stroke-width="34" stroke-linecap="round"/></g>')


def leaf(x, y, sx, sy, rot, fill="#35a861"):
    return (f'<g transform="translate({x} {y}) rotate({rot}) scale({sx} {sy})"><path d="{LEAF}" fill="{fill}"/>'
            f'<path d="M14,0Q150,-26 270,-18" fill="none" stroke="#fff" stroke-opacity=".4" stroke-width="7" stroke-linecap="round"/></g>')


def grad(i, a, b):
    return f'<linearGradient id="{i}" x1="0" y1="0" x2="0" y2="1"><stop stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'


DEFS = grad("pink", "#ff5c93", "#ffb3cc") + grad("blue", "#1d5fe0", "#7db8ff")
STEM = "M512,640C512,780 496,900 500,1060"
SPRIG = (f'<path d="{STEM}" fill="none" stroke="#2f9e58" stroke-width="44" stroke-linecap="round"/>'
         + leaf(504, 930, 1.12, 1.35, -10) + leaf(500, 860, -0.98, 1.2, 10, "#2f9e58") + bloom(512, 668, 1))


def icon(rounded):
    bg = f'<rect width="1024" height="1024"{" rx=%s" % chr(34) + "229" + chr(34) if rounded else ""} fill="url(#sky)"/>'
    clip = '<clipPath id="tile"><rect width="1024" height="1024" rx="229"/></clipPath>' if rounded else ""
    g = '<g clip-path="url(#tile)">' if rounded else "<g>"
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" role="img" aria-label="Comfrey"><defs>{DEFS}{grad("sky", "#f4faff", "#a9daff")}{clip}</defs>'
            f'{bg}{g}<path d="M0,860C240,780 520,830 1024,770V1024H0z" fill="#c5ecc9"/><path d="M0,940C300,890 640,930 1024,880V1024H0z" fill="#8fd6a0"/>{SPRIG}</g></svg>\n')


def mark():
    t = 'transform="translate(12 14.6) scale(.0245)"'
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor"><g {t}><path d="{PETAL}"/><path d="{PETAL}" transform="scale(-1 1)"/></g>'
            '<path d="M11.2,13.5h1.6V23h-1.6z"/><path d="M12.4,21.6C13.4,18.6 16,17.4 19.4,17.8C18.4,20.8 15.6,22.2 12.4,21.6z"/></svg>\n')


# The meadow, back to front. The landing page moves each layer at its own speed; meadow.svg is all of them in one still.
HILLS = [("M0,520L180,430L300,480L470,360L640,470L820,340L1010,470L1190,390L1380,480L1600,400V1200H0z", "#7fb2ea"),
         ("M0,600C260,520 460,610 760,560S1300,520 1600,590V1200H0z", "#5fa6c9"),
         ("M0,680C320,610 640,720 960,660S1420,640 1600,690V1200H0z", "#4faf86"),
         ("M0,790C380,710 760,830 1100,770S1480,760 1600,790V1200H0z", "#379a63")]
FIELD = "".join(f'<g transform="translate({x} {y}) scale({k})">{SPRIG}</g>' for x, y, k in
                ((430, 800, .17), (640, 790, .2), (860, 770, .22), (1010, 660, .34), (1400, 700, .3), (1190, 540, .46)))
LAYERS = {"far": f'<path d="{HILLS[0][0]}" fill="{HILLS[0][1]}"/>', "mid": f'<path d="{HILLS[1][0]}" fill="{HILLS[1][1]}"/>',
          "near": f'<path d="{HILLS[2][0]}" fill="{HILLS[2][1]}"/>', "front": f'<path d="{HILLS[3][0]}" fill="{HILLS[3][1]}"/>{FIELD}'}


def meadow(body, sky=""):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 1000" preserveAspectRatio="xMidYMax slice"><defs>{DEFS}{grad("air", "#1c5fc4", "#ffd9e4")}</defs>{sky}{body}</svg>\n'


for path, body in {"icon.svg": icon(True), "brand/icon-tile.svg": icon(False), "brand/mark.svg": mark(), "public/icon.svg": icon(True),
                   "public/favicon.svg": icon(True), "public/brand/icon.svg": icon(True), "public/brand/mark.svg": mark(), "public/brand-mark.svg": mark(), "public/meadow.svg": meadow("".join(LAYERS.values()), '<rect width="1600" height="760" fill="url(#air)"/>'),
                   "public/bloom.svg": f'<svg xmlns="http://www.w3.org/2000/svg" width="700" height="1000" viewBox="162 100 700 1000"><defs>{DEFS}</defs>{SPRIG}</svg>\n',
                   **{f"public/meadow-{k}.svg": meadow(v) for k, v in LAYERS.items()}}.items():
    with open(os.path.join(ROOT, path), "w") as f:
        f.write(body)
print("drawn")
