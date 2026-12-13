"""The Domino Half Adder's slate: the pictures it shows, as PNGs in slate/
(Babbage's Hall). Run from this folder: python3 make-slate.py (Pillow,
DejaVu fonts).

Chalk on slate, as the other exhibits' slates: which sum is running, its
answer, and, on the tour, how long till the next sum and when it is over.
The tour's sums ran one after another with a long still wait and nothing
to say what was coming (William, 2026-12-12). Its numbers are rows of
glyphs; its labels and its line of what is happening are pictures, the
line in two short lines. Sized for the hall's standard for lettering
(HANDOFF.md section 6, step 8)."""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = "slate"
FONTS = "/usr/share/fonts/truetype/dejavu/"
SLATE, CHALK, DIM = (34, 40, 42), (236, 232, 214), (208, 204, 186)
os.makedirs(OUT, exist_ok=True)
open(os.path.join(OUT, ".nomenu"), "w").close()
serif = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif.ttf", n)
bold = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Bold.ttf", n)
italic = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Italic.ttf", n)
condItalic = lambda n: ImageFont.truetype(FONTS + "DejaVuSerifCondensed-Italic.ttf", n)


def fit(make, n, text, w):
    # the largest size up to n at which the text fits w
    while n > 20 and make(n).getlength(text) > w: n -= 2
    return make(n)


def inked(make, text, ink, w):
    # the largest size at which the text's ink is at most ink px high and it
    # fits w (so labels with and without descenders read alike)
    n = 320
    while n > 20:
        f = make(n)
        b = f.getbbox(text or "x")
        if b[3] - b[1] <= ink and f.getlength(text) <= w: return f
        n -= 2
    return make(n)


def tile(name, w, h, lines, fonts, fill=CHALK, align="center"):
    im = Image.new("RGB", (w, h), SLATE)
    d = ImageDraw.Draw(im)
    fills = fill if isinstance(fill, list) else [fill] * len(lines)
    for i, (line, f) in enumerate(zip(lines, fonts)):
        y = h * (i + 0.5) / len(lines)
        if align == "center": d.text((w / 2, y), line, font=f, fill=fills[i], anchor="mm")
        else: d.text((20, y), line, font=f, fill=fills[i], anchor="lm")
    im.save(f"{OUT}/{name}.png")


# the glyphs (lib/slate-sign.lua's names)
for k in range(10): tile(f"g-{k}", 100, 130, [str(k)], [bold(104)])
tile("g-point", 50, 130, ["."], [bold(104)])
tile("g-minus", 100, 130, ["−"], [bold(104)])
tile("g-plus", 100, 130, ["+"], [bold(104)])
tile("g-blank", 100, 130, [""], [bold(104)])

# the labels, beside the rows (serif, as the other slates' labels; short:
# the slate is read from 2.4 m)
for name, text in [("sum", "the sum"), ("answer", "in binary"), ("none", "")]:
    tile(f"label-{name}", 900, 200, [text], [inked(serif, text, 150, 860)], align="left", fill=DIM)

# the count to the next sum, on the tour: a line of its own in the dimmer
# chalk, italic, so it doesn't read as part of the answer (William,
# 2026-12-12: "the 5 looks like part of the solution")
for n in range(1, 10):
    t = f"next sum: {n} s"
    tile(f"say-next-{n}", 1800, 220, [t], [inked(condItalic, t, 180, 1740)], fill=DIM)

# the line of what is happening: one short line
SAYS = {
    "ready": "G: GO,  T: the tour",
    "running": "GO: the waves run",
    "right": "Right",
    "wrong": "Wrong: see the console",
    "over": "The tour is over",
}
for k, a in SAYS.items():
    tile(f"say-{k}", 1600, 260, [a], [fit(bold, 150, a, 1540)])
print(len(os.listdir(OUT)), "files in", OUT)
