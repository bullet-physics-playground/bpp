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
SLATE, CHALK, DIM, GREEN = (34, 40, 42), (236, 232, 214), (150, 150, 140), (150, 214, 150)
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
    tile(f"ch-{name}", 100, 140, [c], [bold(110)])
    tile(f"ch-{name}-green", 100, 140, [c], [bold(110)], fill=GREEN)
tile("ch-blank", 100, 140, [""], [bold(110)])
for name, text in [("blank", ""), ("start", "THE WHEEL AT THE START, TURNS"), ("now", "THE WHEEL NOW, TURNS"),
                   ("read", "100 cm² × THE TURNS BETWEEN"), ("read-inside", "100 cm² × THE TURNS, + 2010.6 cm²"),
                   ("figure", "THE FIGURE'S AREA, WORKED OUT, cm²")]:
    tile(f"label-{name}", 1300, 80, [text], [fit(bold, 50, text, 1260)], align="left")

SAYS = {
    "outside": {
        "ready": ("Press 1 to 4: the hand leads the tracer round that figure",
                  "the pole stands outside them all; each figure is 100 cm²"),
        "moving": ("The hand brings the tracer to the figure's start",
                   "and reads the wheel there"),
        "tracing": ("The hand leads the tracer round the outline, clockwise",
                    "the wheel rolls as it is carried across its arm, and slides along it"),
        "done": ("Once round, the wheel has turned the area",
                 "one turn, 100 cm²: the tracer arm, 20 cm, times the rim, 5 cm round"),
        "wrong": ("The wheel does not read the area", "see the console"),
    },
    "inside": {
        "ready": ("Press 1 or 2: the hand leads the tracer round that circle",
                  "the pole stands inside: the zero circle's area is added"),
        "moving": ("The hand brings the tracer to the circle's start",
                   "and reads the wheel there"),
        "tracing": ("The hand leads the tracer round, clockwise",
                    "both arms go once round the pole as well"),
        "done": ("The wheel's turns, plus the zero circle, are the area",
                 "round the zero circle itself the wheel only slides"),
        "wrong": ("The wheel does not read the area", "see the console"),
    },
}
for way, says in SAYS.items():
    for k, (a, b) in says.items():
        tile(f"say-{way}-{k}", 2600, 250, [a, b], [fit(bold, 96, a, 2480), fit(italic, 72, b, 2480)], fill=[CHALK, DIM])

# the paper's labels, ink on paper, at 100 px a cm of the paper
for name, text, w, h in [("area", "100 cm²", 600, 150), ("big", "2463.0 cm²", 700, 150),
                         ("zero", "the zero circle, 2010.6 cm²", 1400, 150), ("pole", "the pole", 400, 100)]:
    tile(f"paper-{name}", w, h, [text], [italic(int(h * 0.62))], fill=RED if name == "zero" else INK, bg=PAPER)
print(f"{len(os.listdir(OUT))} files in {OUT}")
