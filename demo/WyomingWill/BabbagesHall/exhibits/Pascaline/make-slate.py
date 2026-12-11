"""The Pascaline's slate: the pictures it shows, as PNGs in slate/
(Babbage's Hall). Run from this folder: python3 make-slate.py (Pillow,
DejaVu fonts).

Chalk on slate, as the other exhibits' slates: what the console says,
behind the machine. Its numbers (what it reads, what the hand is adding)
are rows of glyphs; its labels, the wheel the hand is at, and its line of
what is happening are pictures, the line in two short lines. Sized for the hall's standard
for lettering (HANDOFF.md section 6, step 8)."""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = "slate"
FONTS = "/usr/share/fonts/truetype/dejavu/"
SLATE, CHALK, DIM = (34, 40, 42), (236, 232, 214), (208, 204, 186)
os.makedirs(OUT, exist_ok=True)
serif = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif.ttf", n)
bold = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Bold.ttf", n)
italic = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Italic.ttf", n)


def fit(make, n, text, w):
    # the largest size up to n at which the text fits w
    while n > 20 and make(n).getlength(text) > w: n -= 2
    return make(n)


def inked(make, text, ink, w):
    # the largest size at which the text's ink is at most ink px high and it
    # fits w (so labels with and without descenders read alike)
    n = 180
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

# the labels, beside the rows
for name, text in [("reads", "IT READS"), ("adding", "ADDING")]:
    tile(f"label-{name}", 900, 200, [text], [inked(bold, text, 112, 860)], align="left")
# the wheel the hand is at, after ADDING n
for name, text in [("none", ""), ("units", "on the units"), ("tens", "on the tens"), ("hundreds", "on the hundreds")]:
    tile(f"label-at-{name}", 1000, 200, [text], [inked(serif, text, 112, 960)], align="left")

# the line of what is happening: two short lines
SAYS = {
    "ready": ("Dial a number round to the stop", "U, T, H choose a wheel; 1 to 9 add"),
    "step1": ("Dial 7 on the units", "it should read 7"),
    "step2": ("Add 8: the units pass 9", "their sautoir drops: it carries one"),
    "step3": ("Add 84: 4, then 8 on the tens", "it should read 99"),
    "step4": ("Add 1: the units carry", "the tens pass 9 and carry too: 100"),
    "right": ("Right", "each carry by a falling weight"),
    "wrong": ("Not what it should read", "see the console"),
    "reset": ("Set back to 000", "each wheel turned back to 0"),
}
for k, (a, b) in SAYS.items():
    tile(f"say-{k}", 1600, 300, [a, b], [fit(bold, 128, a, 1540), fit(italic, 104, b, 1540)], fill=[CHALK, DIM])
print(len(os.listdir(OUT)), "files in", OUT)
