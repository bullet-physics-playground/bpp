"""Kelvin's tide predictor: the manual's figures (Babbage's Hall).

    python3 manual/make-figures.py [tour-log.txt]
        (from the exhibit's folder; Pillow, OpenSCAD, xvfb-run, ImageMagick,
         and lua for the sums)

fig-column.png is OpenSCAD's picture of one column's printed parts, put
together as in parts/tide-predictor.scad (manual/views.scad), labelled.
fig-waves.png is the idea drawn flat: four of Boston's waves for two days
from 0h GMT, 1 January 2027, and the sum of all twelve, worked by
lib/astro.lua (the same numbers the cranks are set from). fig-noaa.png is
the pen's line from a tour (the exhibit run with TP_LOG=1, its console
saved: tour-log.txt) against NOAA's predictions for those three days
(tests/noaa-boston-2027-01-01.csv). fig-exhibit.png is a screenshot of the
simulation (fig-exhibit-raw.png, from tools/shots.sh), cropped."""
import os, subprocess, sys, tempfile, re
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
EX = os.path.dirname(HERE)
FONTS = "/usr/share/fonts/truetype/dejavu/"
def font(px, bold=False): return ImageFont.truetype(FONTS + ("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"), int(px))
INK, BLUE, RED, GREY = (30, 30, 30), (30, 70, 170), (200, 30, 26), (150, 150, 150)
BG = (248, 248, 248)


def render(view, cam, size="1600,1600"):
    with tempfile.TemporaryDirectory() as d:
        raw, out = os.path.join(d, "raw.png"), os.path.join(d, "out.png")
        subprocess.run(["xvfb-run", "-a", "openscad", "-o", raw, "-D", f'VIEW="{view}"', f"--imgsize={size}",
                        f"--camera={cam}", "--viewall", "--autocenter", "--colorscheme=Tomorrow",
                        os.path.join(HERE, "views.scad")], check=True, capture_output=True)
        subprocess.run(["convert", raw, "-fuzz", "3%", "-trim", "+repage", "-bordercolor", "#f8f8f8", "-border", "30", out], check=True)
        return Image.open(out).convert("RGB")


def labelled(im, labels, pad_l=0, pad_r=0, size=22):
    """labels: (text, (x, y) pointed at, (x, y) of the text, anchor), as fractions of the picture"""
    out = Image.new("RGB", (im.width + pad_l + pad_r, im.height), BG)
    out.paste(im, (pad_l, 0))
    g = ImageDraw.Draw(out)
    W, H = im.size
    for text, (px, py), (tx, ty), anchor in labels:
        P = (pad_l + px * W, py * H)
        T = (pad_l + tx * W, ty * H)
        g.line([P, T], fill=BLUE, width=2)
        g.ellipse([P[0] - 4, P[1] - 4, P[0] + 4, P[1] + 4], fill=BLUE)
        g.text((T[0] + (6 if anchor[0] == "l" else -6), T[1]), text, font=font(size), fill=BLUE, anchor=anchor)
    return out


def save(im, name, width=None):
    if width and im.width != width:
        im = im.resize((width, round(im.height * width / im.width)), Image.LANCZOS)
    im.save(os.path.join(HERE, name), optimize=True)
    print("  manual/" + name, im.size)


def lua(code):
    r = subprocess.run(["lua", "-e", code], cwd=EX, check=True, capture_output=True, text=True)
    return r.stdout


def plot(series, w, h, ymin, ymax, xmax, xstep, title, ylabel, legend, marks=None):
    """series: (points [(x, y)], colour, width); a plain chart, hours along"""
    im = Image.new("RGB", (w, h), BG)
    g = ImageDraw.Draw(im)
    L, R, T, B = 90, 30, 50, 130
    def X(x): return L + (w - L - R) * x / xmax
    def Y(y): return T + (h - T - B) * (ymax - y) / (ymax - ymin)
    g.text((L, 14), title, font=font(24, True), fill=INK)
    y = ymin
    while y <= ymax + 1e-9:
        g.line([(L, Y(y)), (w - R, Y(y))], fill=(225, 225, 225) if abs(y) > 1e-9 else GREY, width=1)
        g.text((L - 10, Y(y)), f"{y:+.1f}" if y else "0", font=font(18), fill=INK, anchor="rm")
        y += 0.5
    x = 0
    while x <= xmax + 1e-9:
        g.line([(X(x), T), (X(x), h - B)], fill=(225, 225, 225) if x % 24 else GREY, width=1)
        g.text((X(x), h - B + 10), (f"day {x // 24 + 1}" if x % 24 == 0 else f"{x % 24}h"), font=font(18), fill=INK, anchor="mt")
        x += xstep
    g.text((20, T + (h - T - B) / 2), ylabel, font=font(18), fill=INK, anchor="lm")
    for pts, col, wid in series:
        g.line([(X(a), Y(b)) for a, b in pts], fill=col, width=wid, joint="curve")
    for m in marks or []:
        a, b, col = m
        g.ellipse([X(a) - 4, Y(b) - 4, X(a) + 4, Y(b) + 4], outline=col, width=2)
    # (the key, in rows under the chart)
    x0, yy = L, h - B + 44
    for text, col in legend:
        tw = g.textlength(text, font=font(18))
        if x0 + 50 + tw > w - R: x0, yy = L, yy + 28
        g.line([(x0, yy), (x0 + 36, yy)], fill=col, width=4)
        g.text((x0 + 44, yy), text, font=font(18), fill=INK, anchor="lm")
        x0 += 44 + tw + 30
    return im


# 1. a column
im = render("column", "0,0,0,70,0,-50,0")
save(labelled(im, [
    ("the frame: two straps, the shafts in both", (0.33, 0.06), (1.05, 0.04), "lm"),
    ("the yoke's rails", (0.45, 0.20), (1.05, 0.17), "lm"),
    ("the yoke, its pulley in front", (0.80, 0.42), (1.05, 0.40), "lm"),
    ("the train's spur gears", (0.30, 0.50), (1.05, 0.58), "lm"),
    ("the mitre gear, off the main shaft", (0.12, 0.70), (1.05, 0.78), "lm"),
], pad_l=0, pad_r=680, size=28), "fig-column.png", 760)

# 2. the waves and their sum (lib/astro.lua, two days from 0h GMT, 1 January 2027)
out = lua("""
local C = dofile("lib/constituents.lua")
local astro = dofile("lib/astro.lua")
local A = astro.args(2027, 1, 1, 0)
local lv = 0
for _, k in ipairs(astro.SEASONAL) do lv = lv + k.amp * math.cos(math.rad(A[k.name].vu - k.phase)) end
for h10 = 0, 480 do
  local h = h10 / 10
  local row = { string.format("%.1f", h) }
  for _, n in ipairs({ "M2", "S2", "K1", "O1" }) do
    for _, k in ipairs(C) do if k.name == n then
      local a = A[n]
      row[#row + 1] = string.format("%.4f", a.f * k.amp * math.cos(math.rad(a.vu + k.speed * h - k.phase)))
    end end
  end
  row[#row + 1] = string.format("%.4f", astro.tide(C, 2027, 1, 1, 0, h, A) + lv)
  print(table.concat(row, " "))
end""")
rows = [list(map(float, l.split())) for l in out.split("\n") if l.strip()]
cols = [(1, "M2, the Moon's, twice a day", (40, 90, 200)), (2, "S2, the Sun's, twice a day", (230, 150, 30)),
        (3, "K1, once a day", (60, 160, 90)), (4, "O1, once a day", (150, 90, 170))]
series = [([(r[0], r[i]) for r in rows], c, 2) for i, _, c in cols]
series.append(([(r[0], r[5]) for r in rows], INK, 4))
save(plot(series, 1400, 700, -1.5, 1.5, 48, 6, "Four of Boston's waves, and the sum of all twelve",
          "m", [(t, c) for _, t, c in cols] + [("the sum: the tide", INK)]), "fig-waves.png", 760)

# 3. the pen against NOAA's (a tour's log)
log = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "tour-log.txt")
pen = []
for l in open(log):
    m = re.match(r"\s*hour\s+([\d.]+)\s+the pen\s+([-+\d.]+) m\s+the sum\s+([-+\d.]+) m", l)
    if m: pen.append((float(m.group(1)), float(m.group(2))))
noaa = []
for l in open(os.path.join(EX, "tests", "noaa-boston-2027-01-01.csv")):
    m = re.match(r"2027-01-(\d\d) (\d\d):00,\s*([-\d.]+)", l)
    if m: noaa.append(((int(m.group(1)) - 1) * 24 + int(m.group(2)), float(m.group(3))))
hilo = []
for l in open(os.path.join(EX, "tests", "noaa-hilo-2027-01-01.csv")):
    m = re.match(r"2027-01-(\d\d) (\d\d):(\d\d),\s*([-\d.]+)", l)
    if m: hilo.append(((int(m.group(1)) - 1) * 24 + int(m.group(2)) + int(m.group(3)) / 60, float(m.group(4)), RED))
save(plot([(noaa, (200, 30, 26), 3), (pen, INK, 2)], 1400, 640, -1.5, 1.5, 72, 12,
          "The pen's line against NOAA's predictions, 1 to 3 January 2027",
          "m", [("the pen (each tide hour)", INK), ("NOAA (hourly)", (200, 30, 26)), ("NOAA's highs and lows", RED)],
          marks=hilo), "fig-noaa.png", 760)

# 4. the exhibit
raw = os.path.join(HERE, "fig-exhibit-raw.png")
if os.path.exists(raw):
    save(Image.open(raw).convert("RGB"), "fig-exhibit.png", 760)
