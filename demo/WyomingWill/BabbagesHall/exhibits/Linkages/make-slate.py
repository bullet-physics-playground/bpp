"""The linkages' pictures, as PNGs in slate/ (Babbage's Hall). Run from
this folder: python3 make-slate.py (Pillow, DejaVu fonts).

The slate behind the board shows three labelled numbers (what is set,
what is read, what it should be) and a line of what the hand is doing:
chalk on slate. Also the board's own printing, at 10 pixels a millimetre
(print it at that size and glue it on): the inverter's scale, the
multiplier's three scales (a along the board, b across it, a x b along the
bridge), and the straight line's rule."""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = "slate"
FONTS = "/usr/share/fonts/truetype/dejavu/"
SLATE, CHALK, DIM, GREEN = (34, 40, 42), (236, 232, 214), (208, 204, 186), (150, 214, 150)
PAPER, INK, RED = (244, 238, 220), (30, 26, 20), (180, 40, 30)
os.makedirs(OUT, exist_ok=True)
bold = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Bold.ttf", n)
italic = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Italic.ttf", n)
sans = lambda n: ImageFont.truetype(FONTS + "DejaVuSans.ttf", n)
sansb = lambda n: ImageFont.truetype(FONTS + "DejaVuSans-Bold.ttf", n)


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
# (the labels short, so they can be big: the hall's standard for lettering,
# HANDOFF.md section 6, step 8; sized by their ink, so all read alike)
def inked(make, text, ink, w):
    n = 180
    while n > 20:
        f = make(n)
        b = f.getbbox(text or "x")
        if b[3] - b[1] <= ink and f.getlength(text) <= w: return f
        n -= 2
    return make(n)


for name, text in [("blank", ""), ("x", "P SET AT x ="), ("q", "Q STOPS AT"), ("worked", "100 / x IS"),
                   ("crank", "CRANK, DEGREES"), ("off", "OFF THE LINE, mm"),
                   ("worst", "AT MOST, mm"),
                   ("arm", "ARM, DEGREES"), ("twice", "TWICE THE CRANK"),
                   ("a", "BRIDGE AT a ="), ("b", "CARRIAGE AT b ="), ("ab", "READS a × b =")]:
    im = Image.new("RGB", (1500, 200), SLATE)
    ImageDraw.Draw(im).text((24, 100), text, font=inked(bold, text, 112, 1450), fill=CHALK, anchor="lm")
    im.save(f"{OUT}/label-{name}.png")

SAYS = {   # (short, so they can be big)
    "inverter": {
        "ready": ("Type x, 5 to 9, and Return",
                  "the hand sets P at x; Q stops at 100 / x"),
        "setting": ("The hand moves P along",
                    "the rhombus changes; OP × OQ stays 100"),
        "reading": ("Reading where Q stops", "its distance from O, on the scale"),
        "done": ("Q stops at 100 / x", "the inverse, by bars and pins alone"),
        "wrong": ("Q is not at 100 / x", "see the console"),
    },
    "line": {
        "ready": ("Return turns the crank",
                  "P goes round a circle: watch Q's pen"),
        "turning": ("P goes round its circle",
                    "and Q, its inverse, along a straight line"),
        "done": ("A straight line, by bars alone",
                 "Peaucellier, 1864: Watt only came near"),
        "wrong": ("The pen left the line", "see the console"),
    },
    "kempe": {
        "ready": ("Return turns the crank",
                  "20 to 160 degrees; the arm turns twice as far"),
        "turning": ("The arm turns twice as far",
                    "two crossed parallelograms, one a quarter"),
        "done": ("Twice the angle, by bars alone",
                 "Kempe, 1876: a linkage can draw any curve"),
        "wrong": ("The arm or the pen went astray", "see the console"),
    },
    "multiply": {
        "ready": ("Type a, Space, b, Return",
                  "a 2 to 5, b −5 to 5; a = b squares"),
        "setting": ("Setting the bridge and carriage",
                    "the lever tilts by b; the cross carriage follows"),
        "reading": ("Reading the cross carriage", "on the bridge's scale: its height is a × b"),
        "done": ("It stands at a × b",
                 "similar triangles: a over D of what is at D"),
        "wrong": ("The cross carriage is not at a × b", "see the console"),
    },
}
for way, says in SAYS.items():
    for k, (a, b) in says.items():
        tile(f"say-{way}-{k}", 2400, 300, [a, b], [fit(bold, 128, a, 2340), fit(italic, 104, b, 2340)], fill=[CHALK, DIM])

# the board's printing, 10 px a millimetre
PX = 10


def scale(name, w_mm, h_mm, marks, horizontal=True, ticks_left=False, FONT=52):
    """marks: (position mm from the strip's start, label or None, length):
    along the board from its left, across it from its back"""
    W, H = (w_mm * PX, h_mm * PX) if horizontal else (w_mm * PX, h_mm * PX)
    im = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(im)
    for pos, lab, ln in marks:
        if horizontal:
            x = pos * PX
            d.line([(x, 0), (x, ln * PX)], fill=INK, width=4 if lab else 3)
            if lab: d.text((x, ln * PX + 6), lab, font=sansb(FONT), fill=INK, anchor="mt")
        else:
            # (across the board: the strip lies with its top away from you,
            # and a carriage moves toward you for larger numbers, so they
            # go down the strip)
            y = pos * PX
            if ticks_left:
                d.line([(0, y), (ln * PX, y)], fill=INK, width=4 if lab else 3)
                if lab: d.text((ln * PX + 8, y), lab, font=sansb(FONT), fill=INK, anchor="lm")
            else:
                d.line([(W - ln * PX, y), (W, y)], fill=INK, width=4 if lab else 3)
                if lab: d.text((W - ln * PX - 8, y), lab, font=sansb(FONT), fill=INK, anchor="rm")
    im.save(f"{OUT}/{name}.png")


# the inverter: a strip 210 mm from O + 40 mm; x from 5 to 9 (input), 11 to 20 (output)
marks = []
# (larger since 2026-12-14, William: 8 mm numbers on a strip 30 mm deep; above 10, the even ones)
for t in range(45, 95):                   # tenths of a cm, 4.5 .. 9.4: every 1 mm
    marks.append(((t - 40) * 1.0, str(t // 10) if t % 10 == 0 else None, 9 if t % 10 == 0 else (6 if t % 5 == 0 else 3.5)))
for t in range(105, 205):
    marks.append(((t - 40) * 1.0, str(t // 10) if t % 20 == 0 else None, 9 if t % 10 == 0 else (6 if t % 5 == 0 else 3.5)))
scale("scale-inverter", 210, 30, marks, FONT=115)
# the multiplier's a: along the board, 148 mm from O + 70 mm; a at 40 a mm from O
marks = []
for t in range(20, 51):                   # a in tenths, 2.0 .. 5.0
    marks.append((t * 4.0 - 70, f"{t // 10}" if t % 10 == 0 else ("½" if t % 10 == 5 else None), 6 if t % 10 == 0 else (4 if t % 5 == 0 else 2.5)))
scale("scale-a", 148, 26, marks, FONT=130)
# its b: across, 86 mm long, b at 7.5 b mm from the axis, -5 .. 5 (the strip's middle the axis)
marks = []
for t in range(-50, 51):
    if t % 5: continue
    marks.append((43 + t * 0.75, (f"{t // 10}" if t >= 0 else f"−{-t // 10}") if t % 20 == 0 else None, 6 if t % 10 == 0 else 3.5))
scale("scale-b", 24, 86, marks, horizontal=False, FONT=110)
# the product: fixed across the board at its right edge, 260 mm, a x b at
# 5 mm a unit, -25 .. 25; the ticks on its left, where the cross carriage's
# index rod comes to them
marks = []
for t in range(-25, 26):
    marks.append((130 + t * 5.0, (f"{t}" if t >= 0 else f"−{-t}") if t % 5 == 0 else None, 6 if t % 5 == 0 else 3))
scale("scale-product", 32, 260, marks, horizontal=False, ticks_left=True, FONT=110)
# the straight line's rule, and its label
im = Image.new("RGB", (8, 2600), RED); im.save(f"{OUT}/rule.png")
tile("paper-the-line", 500, 90, ["the straight line"], [italic(56)], fill=RED, bg=PAPER)
print(f"{len(os.listdir(OUT))} files in {OUT}")
