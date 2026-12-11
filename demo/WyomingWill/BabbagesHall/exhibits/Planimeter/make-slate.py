"""The planimeter's pictures, as PNGs in slate/ (Babbage's Hall). Run from
this folder: python3 make-slate.py (Pillow, DejaVu fonts).

The slate behind the board shows four labelled numbers (the wheel when
the tracer stood at the start, the wheel now, the area that reads, the
figure's own area) and a line of what the hand is doing: chalk on slate.
Also the labels printed on the paper beside each figure, ink on paper."""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = "slate"
FONTS = "/usr/share/fonts/truetype/dejavu/"
SLATE, CHALK, DIM, GREEN = (34, 40, 42), (236, 232, 214), (208, 204, 186), (150, 214, 150)
PAPER, INK, RED = (246, 243, 232), (30, 26, 20), (170, 40, 30)
os.makedirs(OUT, exist_ok=True)
bold = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Bold.ttf", n)
italic = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Italic.ttf", n)
sans = lambda n: ImageFont.truetype(FONTS + "DejaVuSans.ttf", n)


def tile(name, w, h, lines, fonts, fill=CHALK, align="center", bg=SLATE):
    im = Image.new("RGB", (w, h), bg)
    d = ImageDraw.Draw(im)
    fills = fill if isinstance(fill, list) else [fill] * len(lines)
    for i, (line, f) in enumerate(zip(lines, fonts)):
        y = h * (i + 0.5) / len(lines)
        if align == "center": d.text((w / 2, y), line, font=f, fill=fills[i], anchor="mm")
        else: d.text((20, y), line, font=f, fill=fills[i], anchor="lm")
    im.save(f"{OUT}/{name}.png")


def fit(make, n, text, w):
    while n > 18 and make(n).getlength(text) > w: n -= 2
    return make(n)


# the slate: characters, labels, what the hand is doing
for c, name in [(str(k), str(k)) for k in range(10)] + [(".", "dot"), ("−", "minus")]:
    tile(f"ch-{name}", 80, 140, [c], [bold(110)])
    tile(f"ch-{name}-green", 80, 140, [c], [bold(110)], fill=GREEN)
tile("ch-blank", 80, 140, [""], [bold(110)])
for name, text in [("blank", ""), ("start", "START, TURNS"), ("now", "NOW, TURNS"),
                   ("read", "READS, cm²"), ("read-inside", "READS, cm²"), ("figure", "FIGURE, cm²")]:
    tile(f"label-{name}", 1200, 200, [text], [fit(bold, 130, text, 1160)], align="left")

# (two short lines: the hall's standard wants the lettering large, so few words)
SAYS = {
    "outside": {
        "ready": ("Press 1 to 4", "the hand traces that figure"),
        "moving": ("To the figure's start", "where the wheel is read"),
        "tracing": ("Round, clockwise", "rolling across, sliding along"),
        "done": ("Once round: the area", "one turn is 100 cm²"),
        "wrong": ("Not the area", "see the console"),
    },
    "inside": {
        "ready": ("Press 1 or 2", "the pole inside each circle"),
        "moving": ("To the circle's start", "where the wheel is read"),
        "tracing": ("Round, clockwise", "the arms go round the pole too"),
        "done": ("Turns × 100, + 628.3", "the zero circle's area, added"),
        "wrong": ("Not the area", "see the console"),
    },
}
for way, says in SAYS.items():
    for k, (a, b) in says.items():
        tile(f"say-{way}-{k}", 1600, 300, [a, b], [fit(bold, 128, a, 1540), fit(italic, 104, b, 1540)], fill=[CHALK, DIM])

# the paper's labels, ink on paper, at 100 px a cm of the paper
for name, text, w, h in [("area", "100 cm²", 600, 150), ("big", "2463.0 cm²", 700, 150),
                         ("zero", "the zero circle, 628.3 cm²", 1400, 150), ("pole", "the pole", 400, 100)]:
    tile(f"paper-{name}", w, h, [text], [italic(int(h * 0.62))], fill=RED if name == "zero" else INK, bg=PAPER)
print(f"{len(os.listdir(OUT))} files in {OUT}")
