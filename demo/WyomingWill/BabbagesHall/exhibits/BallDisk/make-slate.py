"""Thomson's integrator's slate: the pictures it shows, as PNGs in slate/
(Babbage's Hall). Run from this folder: python3 make-slate.py (Pillow,
DejaVu fonts).

Chalk on slate, as the other exhibits' slates (lib/slate-sign.lua): a line
of what is happening, in two short lines, then four rows: the disc's turns
x, the ball's y, what the cylinder reads and what it should. Sized for the
hall's standard for lettering (HANDOFF.md section 6, step 8)."""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = "slate"
FONTS = "/usr/share/fonts/truetype/dejavu/"
SLATE, CHALK, DIM = (34, 40, 42), (236, 232, 214), (208, 204, 186)
os.makedirs(OUT, exist_ok=True)
bold = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Bold.ttf", n)
italic = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Italic.ttf", n)


def fit(make, n, text, w):
    # the largest size up to n at which the text fits w
    while n > 20 and make(n).getlength(text) > w: n -= 2
    return make(n)


def inked(make, text, ink, w):
    # the largest size at which the text's ink is at most ink px high and it fits w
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
for name, text in [("x", "DISC  x"), ("y", "BALL  y"), ("reads", "READS"), ("should", "SHOULD")]:
    tile(f"label-{name}", 800, 200, [text], [inked(bold, text, 112, 760)], align="left")

# the line of what is happening: two short lines
SAYS = {
    "moving": ("The hand sets the ball", "the disc stands still"),
    "right": ("Right: the integral of y dx", "by rolling alone"),
    "wrong": ("Not the integral", "see the console"),
    "multiply-ready": ("Multiplying: 1 to 4", "the ball still, the disc turned"),
    "multiply-1": ("3 x 4: the ball at 3,", "the disc turned 4 times: 12"),
    "multiply-2": ("-2.5 x 2: past the centre,", "the cylinder turns back: -5"),
    "multiply-3": ("5.5 x 1.5: the ball at 5.5,", "a turn and a half: 8.25"),
    "multiply-4": ("1.2 x 5: the ball at 1.2,", "the disc turned 5 times: 6"),
    "square-ready": ("Squares: 1 to 4", "the ball led out 2 cm a turn"),
    "square-1": ("y = 2x for 3 turns:", "it reads 3 squared, 9"),
    "square-2": ("y = 2x for 2.5 turns:", "it reads 2.5 squared, 6.25"),
    "square-3": ("y = 2x for 1.5 turns:", "it reads 1.5 squared, 2.25"),
    "square-4": ("y = 2x - 5, through the centre:", "back and forth: 0"),
    "wave-ready": ("A wave: 1 to 4", "the ball led along it"),
    "wave-1": ("Half a wave, y = 5 sin:", "the area under it, 6.37"),
    "wave-2": ("A whole wave:", "up, and back down to 0"),
    "wave-3": ("A quarter, y = 5 cos:", "the area, 3.18"),
    "wave-4": ("Three quarters of a cosine:", "past the centre: -3.18"),
}
for k, (a, b) in SAYS.items():
    tile(f"say-{k}", 1600, 300, [a, b], [fit(bold, 128, a, 1540), fit(italic, 104, b, 1540)], fill=[CHALK, DIM])
print(len(os.listdir(OUT)), "files in", OUT)
