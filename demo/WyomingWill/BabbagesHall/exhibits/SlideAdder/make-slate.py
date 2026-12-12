"""The slide adder's pictures, as PNGs in slate/ (Babbage's Hall). Run from
this folder: python3 make-slate.py (Pillow, DejaVu fonts).

The slate beside the adder shows what the windows read (read from the
bands, live), the number being added or subtracted (or typed), and what
the hand is doing: chalk on slate. Also the adder's own printing: the
digits on each band (0 at the bottom, a step apart), the labels beside
each slot (the digits to add, going up, on the right; the digits to
subtract, going down, on the left, in red), and the lines over the slots
and under the windows. Those are printed on paper and glued on (README)."""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = "slate"
FONTS = "/usr/share/fonts/truetype/dejavu/"
SLATE, CHALK, DIM = (34, 40, 42), (236, 232, 214), (208, 204, 186)
GREEN = (150, 214, 150)
COVER, INK, RED = (47, 58, 64), (236, 232, 214), (232, 96, 80)
os.makedirs(OUT, exist_ok=True)
bold = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Bold.ttf", n)
italic = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Italic.ttf", n)
sans = lambda n: ImageFont.truetype(FONTS + "DejaVuSans-Bold.ttf", n)


def tile(name, w, h, lines, fonts, fill=CHALK, align="center", bg=SLATE):
    im = Image.new("RGB", (w, h), bg)
    d = ImageDraw.Draw(im)
    fills = fill if isinstance(fill, list) else [fill] * len(lines)
    n = len(lines)
    for i, (line, f) in enumerate(zip(lines, fonts)):
        y = h * (i + 0.5) / n
        if align == "center": d.text((w / 2, y), line, font=f, fill=fills[i], anchor="mm")
        else: d.text((24, y), line, font=f, fill=fills[i], anchor="lm")
    im.save(f"{OUT}/{name}.png")


def fit(make, n, text, w):
    # the largest size up to n at which the text fits w
    while n > 20 and make(n).getlength(text) > w: n -= 2
    return make(n)


# the slate
for k in range(10):
    tile(f"digit-{k}", 100, 130, [str(k)], [bold(104)])
    tile(f"digit-{k}-green", 100, 130, [str(k)], [bold(104)], fill=GREEN)
tile("digit-blank", 100, 130, [""], [bold(104)])
tile("digit-plus", 100, 130, ["+"], [bold(104)])
tile("digit-minus", 100, 130, ["−"], [bold(104)])
for name, text in [("register", "THE WINDOWS"), ("typed", "TYPED"),
                   ("adding", "ADDING"), ("subtracting", "SUBTRACTING")]:
    tile(f"label-{name}", 1200, 200, [text], [fit(bold, 130, text, 1150)], align="left")

SAYS = {   # short, so the lettering can be big (HANDOFF.md section 6, step 8)
    "ready": ("Type a number, then Return", "+ adds, − subtracts, C clears"),
    "zeroing": ("The bar lifts every band to 0", "then it goes down again"),
    "entering": ("Putting the first number on", "by adding it to nothing"),
    "adding": ("Down to the bottom of the slot", "the window shows that many more"),
    "carry": ("Red gap: up and over the hook", "one step down carries the ten"),
    "chain": ("The next column shows 9", "add one there, and carry again"),
    "full": ("No column to carry into", "the adder is full"),
    "subtracting": ("Up to the top of the slot", "the window shows that many fewer"),
    "borrow": ("No red: down, along, one up", "the step up borrows the ten"),
    "chain-borrow": ("The next column shows 0", "take one there, and borrow again"),
    "negative": ("Nothing left to borrow from", "the answer is less than nothing"),
    "done": ("Done: the windows read it", "each carry by the hook, by hand"),
    "negative-done": ("Done, less than nothing", "the windows show its complement"),
    "wrong": ("Not the answer", "see the console"),
}
for k, (a, b) in SAYS.items():
    tile(f"say-{k}", 1600, 300, [a, b], [fit(bold, 128, a, 1540), fit(italic, 104, b, 1540)], fill=[CHALK, DIM])

# the adder's own printing: 40 px a millimetre's... (10 px a mm)
PX = 10                                  # pixels a millimetre
STEP = 8 * PX                            # a step


def strip(name, w_mm, digits, colour, bg, size):
    # digits[i] at the i-th step from the bottom (the strip is 10 steps tall
    # for the bands, 9 for the labels)
    n = len(digits)
    im = Image.new("RGB", (w_mm * PX, n * STEP), bg)
    d = ImageDraw.Draw(im)
    for i, t in enumerate(digits):
        y = (n - i - 0.5) * STEP
        d.text((w_mm * PX / 2, y), t, font=sans(size), fill=colour, anchor="mm")
    im.save(f"{OUT}/{name}.png")


strip("band-digits", 9, [str(k) for k in range(10)], (30, 30, 30), (232, 220, 192), 62)
strip("labels-add", 5, [str(k) for k in range(1, 10)], INK, COVER, 40)
strip("labels-sub", 5, [str(k) for k in range(9, 0, -1)], RED, COVER, 40)
# the cover's words, as large as the cover has room for (at 30 px in a 70 px
# line, one line, they were 6 px in 1000 from the Tab view; William,
# 2026-12-12). Above the slots, how to add and subtract and where a carry
# goes; below the windows, where a borrow goes, beside the bottom channel.
TOP = ["ADD: DOWN ↓       SUBTRACT: UP ↑", "← CARRY ALONG THE TOP"]
tile("cover-top", 1240, 200, TOP, [fit(sans, 74, TOP[0], 1200)] * 2, fill=INK, bg=COVER)
BOTTOM = "← BORROW ALONG THE BOTTOM"
tile("cover-bottom", 1240, 100, [BOTTOM], [fit(sans, 74, BOTTOM, 1200)], fill=INK, bg=COVER)
cond = lambda n: ImageFont.truetype(FONTS + "DejaVuSansCondensed-Bold.ttf", n)
WF = fit(cond, 64, "100 000s", 222)          # (one size for all six: the longest's, condensed, with room between)
for j, t in enumerate(["1s", "10s", "100s", "1000s", "10 000s", "100 000s"], 1):
    tile(f"window-{j}", 230, 70, [t], [WF], fill=INK, bg=COVER)
print(f"{len(os.listdir(OUT))} files in {OUT}")
