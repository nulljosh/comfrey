"""Draws the Comfrey icon, the flat mark and the meadow behind the landing page, all from the same bell flower.

    python3 scripts/gen_brand.py     # brand/ and public/. PNG sizes come from scripts/gen_png.py
"""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TUBE = "M-22,8C-26,50 -44,70 -42,118L-54,146Q-40,137 -30,151Q-15,136 0,153Q15,136 30,151Q40,137 54,146L42,118C44,70 26,50 22,8z"
SHINE = "M-12,20C-14,56 -28,76 -27,116Q-20,121 -13,117C-13,80 -3,56 -3,20z"
CALYX = "M-27,16Q-30,-14 0,-18Q30,-14 27,16L15,38L0,18L-15,38z"
LEAF = "M0,0C60,-84 190,-96 300,-20C200,56 74,66 0,0z"


def bell(x, y, s, rot, fill):
    return (f'<g transform="translate({x} {y}) rotate({rot}) scale({s})"><path d="{TUBE}" fill="url(#{fill})"/>'
            f'<path d="{SHINE}" fill="#fff" opacity=".32"/><path d="{CALYX}" fill="#2f9e58"/></g>')


def leaf(x, y, sx, sy, rot, fill="#35a861"):
    return (f'<g transform="translate({x} {y}) rotate({rot}) scale({sx} {sy})"><path d="{LEAF}" fill="{fill}"/>'
            f'<path d="M14,0Q150,-26 270,-18" fill="none" stroke="#fff" stroke-opacity=".4" stroke-width="7" stroke-linecap="round"/></g>')


def grad(i, a, b):
    return f'<linearGradient id="{i}" x1="0" y1="0" x2="0" y2="1"><stop stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'


DEFS = grad("pink", "#ff5c93", "#ffb3cc") + grad("blue", "#1d5fe0", "#7db8ff")
STEM = "M318,1040C318,720 300,470 430,320C530,206 730,196 806,330"
SPRIG = (f'<path d="{STEM}" fill="none" stroke="#2f9e58" stroke-width="34" stroke-linecap="round"/>'
         + leaf(322, 800, 1.5, 1.6, -8) + leaf(316, 690, -0.92, 1.25, 12, "#2f9e58")
         + bell(806, 334, 1.25, -10, "blue") + bell(684, 236, 1.95, -4, "pink") + bell(470, 288, 2.35, 5, "blue"))


def icon(rounded):
    bg = f'<rect width="1024" height="1024"{" rx=%s" % chr(34) + "229" + chr(34) if rounded else ""} fill="url(#sky)"/>'
    clip = '<clipPath id="tile"><rect width="1024" height="1024" rx="229"/></clipPath>' if rounded else ""
    g = '<g clip-path="url(#tile)">' if rounded else "<g>"
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" role="img" aria-label="Comfrey"><defs>{DEFS}{grad("sky", "#f4faff", "#a9daff")}{clip}</defs>'
            f'{bg}{g}<path d="M0,800C240,700 520,760 1024,690V1024H0z" fill="#c5ecc9"/><path d="M0,900C300,830 640,880 1024,810V1024H0z" fill="#8fd6a0"/><g transform="translate(-178 -92) scale(1.24)">{SPRIG}</g></g></svg>\n')


def mark():
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor"><path transform="translate(12 3.6) scale(.118)" '
            f'd="{TUBE}"/><path d="M11,4.4C11,2.6 12.2,1.2 14,.9L14.6,2.5C13.6,2.8 13,3.5 13,4.4z"/></svg>\n')


def meadow():
    """A Fraser Valley morning: mountains, fields, comfrey in front on the right."""
    hills = [("M0,520L180,430L300,480L470,360L640,470L820,340L1010,470L1190,390L1380,480L1600,400V1000H0z", "#7fb2ea"),
             ("M0,600C260,520 460,610 760,560S1300,520 1600,590V1000H0z", "#5fa6c9"),
             ("M0,680C320,610 640,720 960,660S1420,640 1600,690V1000H0z", "#4faf86"),
             ("M0,790C380,710 760,830 1100,770S1480,760 1600,790V1000H0z", "#379a63")]
    front = "".join(f'<g transform="translate({x} {y}) scale({s})">{SPRIG}</g>' for x, y, s in ((1240, 560, .44), (1010, 690, .32), (1430, 640, .36), (30, 760, .26), (250, 800, .21), (760, 790, .22)))
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 1000" preserveAspectRatio="xMidYMax slice"><defs>{DEFS}{grad("air", "#1c5fc4", "#ffd9e4")}</defs>'
            f'<rect width="1600" height="760" fill="url(#air)"/>' + "".join(f'<path d="{d}" fill="{c}"/>' for d, c in hills) + front + "</svg>\n")



def row():
    """Comfrey in a line, for the dotted picture that closes the landing page (src/components/FooterFlowers.jsx)."""
    stems = "".join(f'<g transform="translate({x} {y}) scale({k})">{SPRIG}</g>' for x, y, k in ((40, 150, .36), (330, 60, .45), (690, 0, .51), (1110, 80, .43), (1420, 170, .34)))
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="1800" height="500" viewBox="0 0 1800 500"><defs>{DEFS}</defs>{stems}</svg>\n'


for path, body in {"icon.svg": icon(True), "favicon.svg": icon(True), "brand/icon-tile.svg": icon(False), "brand/mark.svg": mark(), "public/icon.svg": icon(True),
                   "public/favicon.svg": icon(True), "public/brand/icon.svg": icon(True), "public/brand/mark.svg": mark(), "public/brand-mark.svg": mark(), "public/meadow.svg": meadow(), "public/footer.svg": row()}.items():
    with open(os.path.join(ROOT, path), "w") as f:
        f.write(body)
print("drawn")
