"""make-legend.py -- the alphabet of linkages' families: their names, colours and
legend, for built.lua (step 5, William, 2026-12-03). Run from this folder:
python3 make-legend.py (Pillow, DejaVu fonts).

The one source of each family's name, colour and line of description. Writes
legend/families.lua (read by built.lua: the colours of the links, the names in
the console and the status line) and the legend's pictures, legend/*.png: a
card on a stand behind the board, a row for each family (lit while one of its
linkages takes its turn, dim where the letter has none), the level, and the
name of the linkage drawing now with "linkage j of n". It reads the
capitals' data and the cursive letters' (cursive-built-data.lua), so the one
legend names every family either uses."""
import os, re
from PIL import Image, ImageDraw, ImageFont

OUT = "legend"
FONTS = "/usr/share/fonts/truetype/dejavu/"
CARD, INK, DIM, LIT = (226, 214, 186), (36, 30, 24), (128, 118, 100), (250, 240, 208)      # (bpp's light brightens them: keep the dim ink dark enough to read)
bold = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Bold.ttf", n)
italic = lambda n: ImageFont.truetype(FONTS + "DejaVuSerif-Italic.ttf", n)

# key, name (as in a sentence; the legend capitalises it), colour (hex), what it does. The arm is a crank and nothing else, so its colour is the cranks' gold.
FAMILIES = [
    ("hoecken", "Hoecken's slider", "#2b6cb0", "a crank, and a rod sliding through a collar that swivels: lines, arcs, bowls"),
    ("watt", "Watt's linkage", "#2e8b57", "two equal rockers, the pen mid-coupler: a line; its motor turns under half a turn"),
    ("arm", "the arm", "#f1c40f", "the pen on the crank itself: an exact arc (all crank, so gold)"),
    ("fourbar", "the four-bar", "#8e44ad", "a crank, a coupler carrying the pen, a rocker"),
    ("sixbar", "the six-bar", "#d35400", "a four-bar and one dyad more: a closer curve"),
    ("eightbar", "the eight-bar", "#00838f", "a four-bar and two dyads more"),
    ("tenbar", "the ten-bar", "#6d4c41", "a four-bar and three dyads more: a corner in one stroke"),
]
OLD = "the old exhibit's"
MAXN = 6                                   # (the most linkages a letter has: alphabet-built-data.lua)


def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def fit(make, n, text, w):
    while n > 14 and make(n).getlength(text) > w: n -= 2
    return make(n)


def swatch(d, x, y, w, h, col):
    """a bar in the family's colour, as the links are drawn (outlined, so the gold shows on the card)"""
    d.rounded_rectangle((x, y, x + w, y + h), radius=h // 2, fill=rgb(col), outline=INK, width=3)


def save(im, name):
    """a few dozen colours are enough for ink, a card and a swatch (a tenth of the bytes)"""
    im.quantize(48).save(f"{OUT}/{name}.png", optimize=True)


def card(w, h, bg=CARD):
    im = Image.new("RGB", (w, h), bg); return im, ImageDraw.Draw(im)


def row(key, name, col, desc, state, old):
    """a family's row: now (lit, a pointer), in (in the letter), off (not in the letter: dim)"""
    W, H = 2000, 150
    im, d = card(W, H, LIT if state == "now" else CARD)
    ink = DIM if state == "off" else INK
    if state == "now": d.polygon([(18, 45), (18, 105), (58, 75)], fill=INK)
    swatch(d, 75, 50, 220, 50, col if state != "off" else "#bfb194")
    nm = name + (" (" + OLD + ")" if old else "")
    d.text((325, 48), nm, font=fit(bold, 54, nm, 1640), fill=ink, anchor="lm")
    d.text((325, 112), desc, font=fit(italic, 40, desc, 1640), fill=ink, anchor="lm")
    if state == "now": d.rectangle((0, 0, W - 1, H - 1), outline=INK, width=5)
    save(im, f"row-{key}-{state}")


def tile(name, w, h, lines, fonts, fills=None, bg=CARD):
    im, d = card(w, h, bg)
    for i, (t, f) in enumerate(zip(lines, fonts)):
        d.text((w / 2, h * (i + 0.5) / len(lines)), t, font=f, fill=(fills or [INK] * len(lines))[i], anchor="mm")
    save(im, name)


def now(key, name, col, old):
    """the name of the linkage drawing now, big, with its colour"""
    W, H = 1000, 300
    im, d = card(W, H, LIT)
    swatch(d, 40, 40, 920, 56, col)
    d.text((W / 2, 175), name, font=fit(bold, 92, name, 940), fill=INK, anchor="mm")
    if old: d.text((W / 2, 255), "(" + OLD + ")", font=italic(46), fill=INK, anchor="mm")
    d.rectangle((0, 0, W - 1, H - 1), outline=INK, width=6)
    save(im, f"now-{key}")


DATA = ["data/alphabet-built-data.lua", "data/cursive-built-data.lua"]      # (the capitals', and the cursive letters' (2026-12-03): one legend for both)


def used():
    """the families the data uses: {(key, old): [variants]}"""
    out = {}
    text = "".join(open(f).read() for f in DATA if os.path.exists(f))
    for m in re.finditer(r'family = "(\w+)"(?:, variant = "([^"]+)")?(, old = true)?', text):
        vs = out.setdefault((m.group(1), bool(m.group(3))), [])
        if m.group(2) and m.group(2) not in vs: vs.append(m.group(2))
    return out


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        if f.endswith(".png"): os.remove(os.path.join(OUT, f))
    U = used()
    for key, name, col, desc in FAMILIES:
        for old in (False, True):
            if (key, old) not in U: continue
            nm = name[0].upper() + name[1:] + (" (" + ", ".join(U[key, old]) + ")" if U[key, old] else "")
            for st in ("now", "in", "off"): row(key + ("-old" if old else ""), nm, col, desc, st, old)
            now(key + ("-old" if old else ""), nm, col, old)
    tile("title", 1000, 130, ["THE ALPHABET OF LINKAGES"], [fit(bold, 64, "THE ALPHABET OF LINKAGES", 940)])
    tile("level-1", 1000, 130, ["1: FEWEST LINKAGES"], [bold(70)])
    tile("level-2", 1000, 130, ["2: MOST EXACT"], [bold(70)])
    tile("now-none", 1000, 300, ["Type a letter", "1, 2: the level"], [bold(80), italic(56)], bg=LIT)
    tile("now-done", 1000, 300, ["The letter is drawn", "Space: again"], [bold(80), italic(56)], bg=LIT)
    for n in range(1, MAXN + 1):
        for j in range(1, n + 1):
            tile(f"turn-{j}-{n}", 1000, 130, [f"linkage {j} of {n}"], [italic(66)])
    tile("turn-none", 1000, 130, [""], [italic(66)])
    lua = ["-- legend/families.lua: made by make-legend.py; do not edit",
           "-- (the alphabet of linkages' families, in the legend's order: built.lua's colours, names and legend)",
           "return {"]
    for key, name, col, desc in FAMILIES:
        lua.append(f'  {{ key = "{key}", name = "{name}", col = "{col}", desc = "{desc}" }},')
    lua += ["  OLD = \"" + OLD + "\", MAXN = " + str(MAXN) + ",", "}"]
    open(f"{OUT}/families.lua", "w").write("\n".join(lua) + "\n")
    open(f"{OUT}/.nomenu", "w").close()                               # (keeps families.lua out of bpp's Demos menu and the CI's smoke run)
    print(f"{len(os.listdir(OUT))} files in {OUT}")
