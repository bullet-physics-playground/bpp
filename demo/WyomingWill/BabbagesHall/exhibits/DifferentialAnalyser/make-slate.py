"""The Differential Analyser's slate and paper: the pictures it shows, as PNGs
in slate/ (Babbage's Hall). Run from this folder: python3 make-slate.py
(Pillow, DejaVu fonts). Chalk on slate, sized as the hall's other slates
(HANDOFF.md section 6, step 8); the paper is ink on cream, with the exact
circle the pen should keep to."""
import math, os
from PIL import Image, ImageDraw, ImageFont

OUT = "slate"
FONTS = "/usr/share/fonts/truetype/dejavu/"
SLATE, CHALK, DIM = (34, 40, 42), (236, 232, 214), (208, 204, 186)
os.makedirs(OUT, exist_ok=True)
font = lambda f: (lambda n: ImageFont.truetype(FONTS + f, n))
bold, italic = font("DejaVuSerif-Bold.ttf"), font("DejaVuSerif-Italic.ttf")


def fit(make, n, text, w):
    while n > 20 and make(n).getlength(text) > w: n -= 2
    return make(n)


def inked(make, text, ink, w):
    n = 180
    while n > 20:
        f = make(n); b = f.getbbox(text)
        if b[3] - b[1] <= ink and f.getlength(text) <= w: return f
        n -= 2
    return make(n)


def tile(name, w, h, lines, fonts, fills=None, align="center"):
    im = Image.new("RGB", (w, h), SLATE); d = ImageDraw.Draw(im)
    for i, (line, f) in enumerate(zip(lines, fonts)):
        y = h * (i + 0.5) / len(lines); c = (fills or [CHALK] * 9)[i]
        if align == "center": d.text((w / 2, y), line, font=f, fill=c, anchor="mm")
        else: d.text((20, y), line, font=f, fill=c, anchor="lm")
    im.save(f"{OUT}/{name}.png")


for k in range(10): tile(f"g-{k}", 100, 130, [str(k)], [bold(104)])
for n, t, w in [("point", ".", 50), ("minus", "−", 100), ("plus", "+", 100), ("blank", "", 100)]:
    tile(f"g-{n}", w, 130, [t], [bold(104)])
for name, text in [("waves", "WAVES"), ("y", "y, cm"), ("dy", "y′, cm"), ("radius", "RADIUS")]:
    tile(f"label-{name}", 600, 200, [text], [inked(bold, text, 112, 560)], align="left", fills=[DIM])
SAYS = {
    "set": ("y″ = −y, started at y = 4", "two integrators, joined in a loop"),
    "first": ("The first wave", "the pen draws y against y′"),
    "second": ("Round again, a little wider", "the circle doesn't quite close"),
    "right": ("It solved y″ = −y", "but grows: each ball lags a little"),
    "wrong": ("Not y″ = −y", "see the console"),
    "on": ("Running on", "Space: stop"),
    "stopped": ("The discs have stopped", "Space: run on"),
    "lash-set": ("Now with frontlash units", "each ball is led ahead a little"),
    "lash-second": ("Round again, on the same line", "the lag is made up"),
    "lash-right": ("The circle closes", "each ball led as far as it lagged"),
    "new": ("A new sheet", "from where the machine stands"),
}
for k, (a, b) in SAYS.items():
    tile(f"say-{k}", 1600, 300, [a, b], [fit(bold, 128, a, 1540), fit(italic, 104, b, 1540)], [CHALK, DIM])

# the paper: 17 x 17 cm, 80 px a cm; the axes, and the exact circle (4 cm of ball, drawn 1.5 times)
S, N = 80, 17
im = Image.new("RGB", (S * N * 2, S * N * 2), (240, 234, 216)); d = ImageDraw.Draw(im)
c, u = S * N, 2 * S
INK, RED = (120, 112, 96), (160, 52, 40)
L = int(7.6 * u)
d.line((c - L, c, c + L, c), fill=INK, width=9); d.line((c, c - L, c, c + L), fill=INK, width=9)
for k in range(-5, 6):
    t = int(k * 1.5 * u)
    if k and abs(t) < L:
        d.line((c + t, c - 12, c + t, c + 12), fill=INK, width=5); d.line((c - 12, c + t, c + 12, c + t), fill=INK, width=5)
r = 6 * u
for a in range(0, 360, 4): d.arc((c - r, c - r, c + r, c + r), a, a + 2.2, fill=RED, width=16)
f = bold(190)
d.text((c + 60, c - L + 70), "y", font=f, fill=INK, anchor="lm"); d.text((c + L - 70, c - 130), "y′", font=f, fill=INK, anchor="mm")
im.resize((S * N, S * N), Image.LANCZOS).save(f"{OUT}/axis-paper.png")
print(len(os.listdir(OUT)), "files in", OUT)
