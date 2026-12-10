"""The bead sort's slate: the pictures it shows, as PNGs in slate/ (Babbage's
Hall). Run from this folder: python3 make-slate.py (Pillow, DejaVu fonts).

The slate behind the frame shows the numbers as they were laid (the first
in the bottom row), the rows as they are now (counted from the beads,
live), and what the hand is doing. The small digits beside the frame's
rows are drawn the same (mark-*: lettering on the machine). Chalk on slate."""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = "slate"
FONTS = "/usr/share/fonts/truetype/dejavu/"
SLATE, CHALK, DIM = (34, 40, 42), (236, 232, 214), (150, 150, 140)
GREEN = (150, 214, 150)
os.makedirs(OUT, exist_ok=True)
serif = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif.ttf", n)
bold = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Bold.ttf", n)
italic = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Italic.ttf", n)


def tile(name, w, h, lines, fonts, fill=CHALK, align="center"):
    im = Image.new("RGB", (w, h), SLATE)
    d = ImageDraw.Draw(im)
    fills = fill if isinstance(fill, list) else [fill] * len(lines)
    n = len(lines)
    for i, (line, f) in enumerate(zip(lines, fonts)):
        y = h * (i + 0.5) / n
        if align == "center": d.text((w / 2, y), line, font=f, fill=fills[i], anchor="mm")
        else: d.text((24, y), line, font=f, fill=fills[i], anchor="lm")
    im.save(f"{OUT}/{name}.png")


for k in range(10):
    tile(f"digit-{k}", 100, 130, [str(k)], [bold(104)])
    tile(f"digit-{k}-green", 100, 130, [str(k)], [bold(104)], fill=GREEN)
tile("digit-blank", 100, 130, [""], [bold(104)])
# (the machines' own small digits: beside the frame's rows, under the
# spaghetti's slots, at the ends of the rods laid in its row)
for k in range(10):
    tile(f"mark-{k}", 100, 130, [str(k)], [bold(104)])
tile("mark-blank", 100, 130, [""], [bold(104)])


# the labels (sized to the hall's standard for lettering: HANDOFF.md section
# 6, step 8; by their ink, so all read alike)
def inked(make, text, ink, w):
    n = 180
    while n > 20:
        f = make(n)
        b = f.getbbox(text or "x")
        if b[3] - b[1] <= ink and f.getlength(text) <= w: return f
        n -= 2
    return make(n)


def label(name, text):
    im = Image.new("RGB", (2000, 200), SLATE)
    ImageDraw.Draw(im).text((24, 100), text, font=inked(bold, text, 112, 1950), fill=CHALK, anchor="lm")
    im.save(f"{OUT}/{name}.png")


label("label-laid", "LAID, BOTTOM ROW FIRST")
label("label-rows", "THE ROWS NOW")

# what the hand is doing (two lines: what, and why)
SAYS = {   # (short, so they can be big)
    "ready": ("Type up to eight numbers, 0-9",
              "Return sorts them: a row of beads each"),
    "laying": ("Laying the numbers",
               "n is a bead on each of rods 1 to n"),
    "tipping": ("Turning the frame upright",
                "each bead slides down as far as it can"),
    "settled": ("The beads have settled",
                "each row holds a number, largest lowest"),
    "sorted": ("Sorted: largest at the bottom",
               "the colours mixed: beads moved, not numbers"),
    "wrong": ("Not the numbers sorted",
              "a bead stuck on its rod: see the console"),
    "clearing": ("Laying the frame down",
                 "and taking the beads off"),
}
def fit(make, n, text, w):
    # the largest size up to n at which the text fits w
    while n > 20 and make(n).getlength(text) > w: n -= 2
    return make(n)


for k, (a, b) in SAYS.items():
    tile(f"say-{k}", 2400, 300, [a, b], [fit(bold, 128, a, 2340), fit(italic, 104, b, 2340)],
         fill=[CHALK, DIM])

# the spaghetti sort's (the second way): its labels, and what the hands are doing
label("label-cut", "CUT, SLOT 1 FIRST")
label("label-taken", "TAKEN BY THE PALM")
SAYS_SP = {   # (short, so they can be big)
    "ready": ("Type up to eight numbers, 0-9",
              "Return sorts them: a rod each"),
    "gathering": ("Cutting the rods",
                  "n is a rod 3 + 1.2 n cm long"),
    "standing": ("The rods stand, feet level",
                 "the tallest is the largest number"),
    "lowering": ("Lowering the palm",
                 "the first rod it touches is the tallest"),
    "taking": ("The palm touches: take it out",
               "and lay it after the ones before"),
    "sorted": ("Sorted: largest first",
               "the colours came too: the rods moved"),
    "wrong": ("Not the numbers sorted",
              "see the console"),
    "clearing": ("Putting the rods away",
                 "and raising the palm"),
}
for k, (a, b) in SAYS_SP.items():
    tile(f"say-sp-{k}", 2400, 300, [a, b], [fit(bold, 128, a, 2340), fit(italic, 104, b, 2340)],
         fill=[CHALK, DIM])
print(f"{len(os.listdir(OUT))} files in {OUT}")
