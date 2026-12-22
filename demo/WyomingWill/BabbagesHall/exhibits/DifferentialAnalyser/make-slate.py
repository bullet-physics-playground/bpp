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
for name, text in [("waves", "WAVES"), ("y", "y, cm"), ("dy", "y′, cm"), ("radius", "RADIUS"), ("x", "x"), ("exact", "EXACT y")]:
    tile(f"label-{name}", 600, 200, [text], [inked(bold, text, 112, 560)], align="left", fills=[DIM])
SAYS = {
    "circle-set": ("y″ = −y, started at y = 4", "two integrators, joined in a loop"),
    "circle-first": ("The first wave, frontlash off", "each ball lags: the circle grows"),
    "circle-second": ("The second wave, frontlash on", "each ball led ahead as far as it lags"),
    "circle-right": ("It solved y″ = −y", "and the circle closed"),
    "runaway-set": ("y″ = y, started at y = 1", "one cross shaft uncrossed"),
    "runaway-first": ("It runs away", "y = cosh x: the pen draws a hyperbola"),
    "runaway-right": ("It solved y″ = y", "Space: back, and out the other way"),
    "faster-set": ("y″ = −4y, started at y = 4", "both screws 2 cm a turn"),
    "faster-first": ("Twice as fast", "y′ twice y: the pen draws an ellipse"),
    "faster-right": ("It solved y″ = −4y", "two swings while x went round once"),
    "damped-set": ("y″ = −y − ¼y′, started at y = 4", "a differential takes a quarter off"),
    "damped-first": ("A swing that dies away", "the pen draws a spiral inward"),
    "damped-right": ("It solved y″ = −y − ¼y′", "each swing smaller than the last"),
    "falling-set": ("y″ = −g: a ball thrown up", "the left ball clamped: g"),
    "falling-first": ("Up, slowing, and down", "the pen draws its height against x"),
    "falling-right": ("It solved y″ = −g", "Space: back to the start"),
    "decay-set": ("y′ = −y, started at y = 5", "one integrator feeds itself"),
    "decay-first": ("Halving every 0.69 of x", "the pen draws y = 5 e^−x"),
    "decay-right": ("It solved y′ = −y", "Space: back to the start"),
    "wrong": ("Not the answer", "see the console"),
    "on": ("Running", "Space: stop"),
    "back": ("Running backwards", "it retraces its line"),
    "stopped": ("The discs have stopped", "Space: run on"),
    "new": ("A new sheet", "from where the machine stands"),
    "lash-on": ("Frontlash on", "each ball led ahead a little"),
    "lash-off": ("Frontlash off", "each ball lags a little"),
}
for k, (a, b) in SAYS.items():
    tile(f"say-{k}", 1600, 300, [a, b], [fit(bold, 128, a, 1540), fit(italic, 104, b, 1540)], [CHALK, DIM])

# the papers: 17 x 17 cm, 80 px a cm. The pen's place is in the carriages'
# centimetres, 1.5 of the paper's each; the exact curves are lib/equations.lua's pen(x)
S, N = 80, 17
INK, RED = (120, 112, 96), (160, 52, 40)
E, cosh, sinh = math.e, math.cosh, math.sinh
G, V0, Y0, R = 1.7, 5.5, 5, 3
WD = math.sqrt(1 - 0.25 ** 2 / 4)
PAPERS = {   # name: the curve, its x range, where the axes cross, tick steps across and up, the axes' names
    "circle":  (lambda x: (-4 * math.sin(x), 4 * math.cos(x)), (0, 2 * math.pi), (0, 0), (1, 1), ("y′", "y")),
    "runaway": (lambda x: (sinh(x), cosh(x)), (-2.32, 2.32), (0, 0), (1, 1), ("y′", "y")),
    "faster":  (lambda x: (-4 * math.sin(2 * x), 2 * math.cos(2 * x)), (0, math.pi), (0, 0), (1, 0.5), ("y′", "y")),
    "damped":  (lambda x: (-4 * math.exp(-x / 8) / WD * math.sin(WD * x), 4 * math.exp(-x / 8) * (math.cos(WD * x) + 0.125 / WD * math.sin(WD * x))), (0, 30), (0, 0), (1, 1), ("y′", "y")),
    "falling": (lambda x: (-V0 + G * x, -4.5 + V0 * x - G * x * x / 2), (0, 2 * V0 / G), (-V0, -4.5), (G, 1), ("x", "y")),
    "decay":   (lambda x: (-4.5 + R * x, Y0 * math.exp(-x) - 2.5), (0, 3.1), (-4.5, -2.5), (R, 1), ("x", "y")),
}
for name, (f, (a, b), (ox, oy), (tx, ty), (nx, ny)) in PAPERS.items():
    im = Image.new("RGB", (S * N * 2, S * N * 2), (240, 234, 216)); d = ImageDraw.Draw(im)
    c, u = S * N, 2 * S * 1.5                        # (the middle; pixels a carriage cm)
    P = lambda p, q: (c + p * u, c - q * u)
    L = int(7.9 * 2 * S)
    cx, cy = P(ox, oy)
    d.line((max(cx - L, 40) if (ox, oy) == (0, 0) else cx, cy, c + L, cy), fill=INK, width=9)
    d.line((cx, cy + (L if (ox, oy) == (0, 0) else 0), cx, c - L), fill=INK, width=9)
    if (ox, oy) == (0, 0): d.line((c - L, cy, c + L, cy), fill=INK, width=9); d.line((cx, c - L, cx, c + L), fill=INK, width=9)
    for k in range(-12, 13):
        for (px, py, hz) in ((ox + k * tx, oy, True), (ox, oy + k * ty, False)):
            X, Y = P(px, py)
            if k and abs(X - c) < L and abs(Y - c) < L and ((ox, oy) == (0, 0) or k > 0):
                d.line((X, Y - 12, X, Y + 12) if hz else (X - 12, Y, X + 12, Y), fill=INK, width=5)
    pts = [P(*f(a + (b - a) * k / 2000)) for k in range(2001)]
    run, on = 0.0, True                               # (dashed: 1.1 cm drawn, 0.6 left out)
    for p, q in zip(pts, pts[1:]):
        step = math.hypot(q[0] - p[0], q[1] - p[1]); run += step
        if on: d.line((p, q), fill=RED, width=16)
        if run > (1.1 if on else 0.6) * 2 * S: run, on = 0.0, not on
    fb = bold(190)
    d.text((cx + 60, c - L + 70), ny, font=fb, fill=INK, anchor="lm"); d.text((c + L - 70, cy - 130), nx, font=fb, fill=INK, anchor="mm")
    im.resize((S * N, S * N), Image.LANCZOS).save(f"{OUT}/axis-paper-{name}.png")
print(len(os.listdir(OUT)), "files in", OUT)
