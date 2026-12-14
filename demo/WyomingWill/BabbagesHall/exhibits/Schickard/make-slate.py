"""Schickard's calculating clock's slate: the pictures it shows, as PNGs in
slate/ (Babbage's Hall). Run from this folder: python3 make-slate.py
(Pillow, DejaVu fonts).

Chalk on slate, as the other exhibits' slates: what the console says,
behind the machine. Its numbers (what it reads, what the hand is doing, the
hand's push) are rows of glyphs; its labels, the wheel the hand is at, and
its line of what is happening are pictures, the line in two short lines.
Sized for the hall's standard for lettering (HANDOFF.md section 6, step 8)."""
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

# the labels, beside the rows (12.0 x 2.9 on the slate)
for name, text in [("reads", "IT READS"), ("hand", "THE HAND"), ("push", "PUSH")]:
    tile(f"label-{name}", 828, 200, [text], [inked(bold, text, 122, 790)], align="left")
tile("label-ncm", 483, 200, ["N cm"], [inked(serif, "N cm", 122, 440)], align="left")
# the wheel the hand is at, after THE HAND +n
for name, text in [("none", ""), ("units", "the units"), ("tens", "the tens"), ("hundreds", "the hundreds"),
                   ("thousands", "the thousands"), ("tenthousands", "ten thousands"), ("hundredthousands", "hundred thous.")]:
    tile(f"label-at-{name}", 1000, 200, [text], [inked(serif, text, 122, 960)], align="left")

# the line of what is happening: two short lines
SAYS = {
    "ready": ("Turn a dial on by n", ", . choose a wheel; 1 to 9 turn it"),
    "add1": ("Turn the units on by 7", "it should read 7"),
    "add2": ("Add 8: the units pass 9", "their single tooth carries one"),
    "add3": ("Add 85: 5, then 8 on the tens", "two carries: it should read 100"),
    "add4": ("Add 900: the hundreds pass 9", "and carry: it should read 1,000"),
    "sub1": ("Take away 1 from 1,000", "units, tens, hundreds all borrow"),
    "sub2": ("Take away 99", "9 off the units, 9 off the tens"),
    "sub3": ("Take away 85", "a borrow from the hundreds: 815"),
    "over1": ("999,999 + 1", "all six carry at once: the push!"),
    "over2": ("Take 1 away again", "all six borrow: 999,999"),
    "bell": ("The bell rings", "the machine has overflowed"),
    "right": ("Right", "each carry by the single tooth"),
    "wrong": ("Not what it should read", "see the console"),
    "reset": ("Set back to 000000", "every wheel turned back to 0"),
    "keys-sub": ("Subtracting", "1 to 9 now turn a dial back"),
    "keys-add": ("Adding", "1 to 9 now turn a dial on"),
}
for k, (a, b) in SAYS.items():
    tile(f"say-{k}", 1600, 300, [a, b], [fit(bold, 128, a, 1540), fit(italic, 104, b, 1540)], fill=[CHALK, DIM])
print(len(os.listdir(OUT)), "files in", OUT)
