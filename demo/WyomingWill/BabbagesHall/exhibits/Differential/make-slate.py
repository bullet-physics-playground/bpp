"""The Differential's slate: the pictures it shows, as PNGs in slate/
(Babbage's Hall). Run from this folder: python3 make-slate.py (Pillow,
DejaVu fonts).

Chalk on slate, as the other exhibits' slates: what the console says, on
the table beside the machine. Its numbers (A, B, what the ring reads, and
A + B) are rows of glyphs; its labels and its line of what is happening
are pictures, the line in two short lines. Sized for the hall's standard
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
for name, text in [("a", "A"), ("b", "B"), ("ring", "RING"), ("sum", "A + B")]:
    tile(f"label-{name}", 600, 200, [text], [inked(bold, text, 112, 560)], align="left")

# the line of what is happening: two short lines
SAYS = {
    "ready": ("Turn A: 1 and Q; B: 2 and W", "the ring turns half as far: it reads A + B"),
    "step1": ("3 + 4: A to 3, B to 4", "the ring should read 7"),
    "step2": ("Add 5 to B: 3 + 9", "the ring should read 12"),
    "step3": ("Take 2 from A: 1 + 9", "the ring should read 10"),
    "step4": ("And back to 0 + 0", "both turned back"),
    "turning": ("The hand turns an input", "the spiders roll; the ring follows"),
    "right": ("Right: the ring reads A + B", "by the gears' teeth alone"),
    "wrong": ("Not A + B", "see the console"),
}
for k, (a, b) in SAYS.items():
    tile(f"say-{k}", 1600, 300, [a, b], [fit(bold, 128, a, 1540), fit(italic, 104, b, 1540)], fill=[CHALK, DIM])
print(len(os.listdir(OUT)), "files in", OUT)
