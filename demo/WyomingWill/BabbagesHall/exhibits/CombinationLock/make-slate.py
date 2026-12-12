"""The combination lock's slate: the pictures it shows, as PNGs in slate/
(Babbage's Hall). Run from this folder: python3 make-slate.py (Pillow,
DejaVu fonts).

As the slide rule's: chalk on slate, each picture swapped in by the script.
The combinations, the dial's reading and the gates' places are rows of
glyphs; each step is a picture of its own, two lines. Also writes
slate/says.lua, the steps' words for the script to print."""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = "slate"
FONTS = "/usr/share/fonts/truetype/dejavu/"
SLATE, CHALK, DIM = (34, 40, 42), (236, 232, 214), (208, 204, 186)
GREEN, RED = (150, 214, 150), (236, 140, 120)
os.makedirs(OUT, exist_ok=True)
serif = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif.ttf", n)
bold = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Bold.ttf", n)


def fit(d, line, f, w):
    """the font, made smaller until the line fits the tile's width"""
    while f.size > 20 and d.textlength(line, font=f) > w:
        f = ImageFont.truetype(f.path, f.size - 2)
    return f


def tile(name, w, h, lines, fonts, fill=CHALK, align="center", shrink=True):
    im = Image.new("RGB", (w, h), SLATE)
    d = ImageDraw.Draw(im)
    n = len(lines)
    fills = fill if isinstance(fill, list) else [fill] * n
    for i, (line, f) in enumerate(zip(lines, fonts)):
        if shrink: f = fit(d, line, f, w - 60)
        y = h * (i + 0.5) / n
        if align == "center": d.text((w / 2, y), line, font=f, fill=fills[i], anchor="mm")
        else: d.text((20, y), line, font=f, fill=fills[i], anchor="lm")
    im.quantize(colors=8).save(f"{OUT}/{name}.png", optimize=True)


# the glyphs (85 x 110 px; the point 45 wide): the script's codes
GLYPHS = {str(k): str(k) for k in range(10)}
GLYPHS.update({"dash": "–", "plus": "+", "minus": "−", "point": ".", "blank": "", "under": "_", "q": "?"})
for name, ch in GLYPHS.items():
    tile(f"g-{name}", 45 if name == "point" else 85, 110, [ch], [bold(88)],
         fill=DIM if name == "under" else CHALK, shrink=False)
# (and in colour, for what matters in the safecracker's way: blue, a
# reading narrower than the graph's level, as the chalk on the dial; gold,
# a number found; green, the lock opened)
BLUE, GOLD = (126, 200, 240), (240, 200, 90)
for code, col in (("b", BLUE), ("y", GOLD), ("g", GREEN)):
    for name, ch in GLYPHS.items():
        if name in ("blank", "under", "q"): continue
        tile(f"g{code}-{name}", 45 if name == "point" else 85, 110, [ch], [bold(88)], fill=col, shrink=False)

# the labels at the rows' left (sized to the hall's standard for lettering:
# HANDOFF.md section 6, step 8; by their ink, so all read alike)
def inked(make, text, ink, w):
    n = 180
    while n > 20:
        f = make(n)
        b = f.getbbox(text or "x")
        if b[3] - b[1] <= ink and f.getlength(text) <= w: return f
        n -= 2
    return make(n)


def label(name, w, text, make=bold, fill=CHALK, align="left"):
    im = Image.new("RGB", (w, 200), SLATE)
    d = ImageDraw.Draw(im)
    f = inked(make, text, 112, w - 40)
    if align == "left": d.text((20, 100), text, font=f, fill=fill, anchor="lm")
    else: d.text((w / 2, 100), text, font=f, fill=fill, anchor="mm")
    im.quantize(colors=8).save(f"{OUT}/{name}.png", optimize=True)


for key, text in [("set", "SET TO"), ("try", "TRYING"), ("found", "FOUND")]:
    label(f"label-{key}", 900, text)
label("label-gates", 4000, "The gates, from under the fence, in numbers: wheels 1, 2 and 3", make=serif, fill=DIM)
label("foot", 4000, "Turning left brings higher numbers to the index", make=serif, fill=DIM)
for key, text in [("dial", "DIAL"), ("low", "LOW"), ("high", "HIGH"), ("gap", "GAP")]:
    label(f"label-s{key}", 500, text)
for i in (1, 2, 3):
    label(f"label-w{i}", 200, str(i), make=serif, fill=DIM, align="center")
# the safecracker's graph: its title, and its axis (0 to 100 across 2050 px)
label("label-graph", 2760, "the gap between the contact points", make=serif, fill=DIM, align="center")
# (its numbers sized as the slate's words, in chalk: at 40 px, dim, they were
# 8 px in 1000 from the Tab view, barely seen. William, 2026-12-11)
im = Image.new("RGB", (2050, 200), SLATE)
d = ImageDraw.Draw(im)
d.line([(0, 6), (2049, 6)], fill=CHALK, width=6)
for n in range(0, 101, 5):
    x = min(2046, max(3, int(n / 100 * 2049)))
    d.line([(x, 6), (x, 36 if n % 25 else 56)], fill=CHALK, width=6)
    if n % 25 == 0:
        d.text((min(max(x, 70), 1980), 128), str(n), font=bold(128), fill=CHALK, anchor="mm")
im.quantize(colors=8).save(f"{OUT}/axis.png", optimize=True)

# the lock's state
tile("state-locked", 1100, 260, ["LOCKED", "the bolt is out"], [bold(120), serif(56)], fill=[RED, DIM])
tile("state-open", 1100, 260, ["OPEN", "the bolt is drawn back"], [bold(120), serif(56)], fill=[GREEN, DIM])
tile("state-moving", 1100, 260, ["...", "the bolt is moving"], [bold(120), serif(56)], fill=[CHALK, DIM])

# the steps
SAYS = [
    ("left4", "1. Left: pass the first number 3 times, stop on it the 4th",
     "the cam picks up all three wheels; wheel 1, at the back, is left there"),
    ("right3", "2. Right: pass the second number twice, stop on it the 3rd",
     "wheel 1 stays where it is; wheels 3 and 2 come round, and 2 is left there"),
    ("left2", "3. Left, passing the third number once; stop on it the second",
     "wheels 1 and 2 stay; wheel 3 is left on the third number"),
    ("open", "4. Right, until the dial stops",
     "the cam's notch comes round under the fence"),
    ("opened", "The fence fell into the gates: the bolt is drawn back",
     "every gate was under it, and the cam's notch caught it and pulled"),
    ("locked", "The dial turns on: the bolt stays out",
     "a wheel's rim holds the fence up, out of the cam's notch"),
    ("close", "Left, two turns: the bolt thrown, the wheels scrambled",
     "the cam pushes the fence back, then lifts it out of the gates"),
    ("t-own", "The lock's own combination",
     "watch each wheel's gate come round under the fence and stay"),
    ("t-wrong", "The last number five off",
     "wheel 3's gate will stop five numbers from the fence"),
    ("t-near", "Every number one off",
     "a gate one number from the fence still lets it fall"),
    ("warn-12", "The second number is too close above the first",
     "wheel 2, setting it, will come round to wheel 1 and carry it off"),
    ("warn-23", "The third number is too close below the second",
     "wheel 3, setting it, will come round to wheel 2 and carry it off"),
    ("warn-zone", "The last number is in the forbidden zone (90 to 99)",
     "turning right, the cam will carry wheel 3 off before it can draw the bolt"),
    # the safecracker's way
    ("s-intro", "The safecracker's way: a combination we aren't told",
     "the wheels aren't quite alike, and the dial tells which one holds the fence up"),
    ("s-graph1", "1. Park all three wheels on each number; feel the contacts",
     "left to the number; right to the notch; then gently, each way, until the dial stops"),
    ("s-fine1", "Narrower at one number: find its edges, half a number apart",
     "a gate under the wheel that held the fence up: it drops a hair onto the next"),
    ("s-graph2", "2. Wheel 1 left there; park wheels 2 and 3, number by number",
     "turning right, from just below wheel 1's number round to just above it"),
    ("s-fine2", "Narrower again: find its two edges",
     "wheel 2's gate: the fence drops onto wheel 3, the smallest"),
    ("s-last", "3. The last wheel: every second number, turning right",
     "a number one off still opens it"),
    ("s-opened", "Open: the combination read off the lock, never told",
     "the wheels' small differences leaked it; locks since are made to leak less"),
    ("s-nodip", "No narrowing to be felt", "the wheels too nearly alike: the safecracker gives up"),
]
lua = ["-- the slate's steps, in words (made by make-slate.py)", "return {"]
for key, l1, l2 in SAYS:
    tile(f"say-{key}", 3200, 300, [l1, l2], [bold(92), serif(76)])
    lua.append(f'  ["{key}"] = {{ "{l1}", "{l2}" }},')
tile("say-ready-safe", 3200, 300, ["T: the safecracker's tour;  F: feel the contact points where the wheels are",
                                   "L, R: the dial a number;  Space: right until it stops;  C: close"],
     [serif(88), serif(70)], fill=DIM)
tile("say-ready", 3200, 300, ["Type six figures (31 72 46) and press Return",
                              "L, R: the dial a number;  Space: right until it stops;  C: close;  T: the tour"],
     [serif(88), serif(70)], fill=DIM)
lua.append("}")
open(f"{OUT}/says.lua", "w").write("\n".join(lua) + "\n")
print(len(os.listdir(OUT)), "files in", OUT)
