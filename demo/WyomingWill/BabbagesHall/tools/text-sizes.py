"""How tall the backboards' letters look, exhibit by exhibit, from where Tab
brings you (Babbage's Hall). From bpp's top folder:

  python3 demo/WyomingWill/BabbagesHall/tools/text-sizes.py [name ...]

For each exhibit in hall.lua's list, and each of its ways, it runs
tools/text-sizes.lua (the exhibit as it loads, with its own camera), and for
every tile with a picture from its slate/ folder finds how tall the letters
in that picture are (the tallest line of ink, among the pictures of the
same family: ch-*, digit-*, label-*, say-* ...) and how tall that is on the
screen: as a share of the view's height, and in pixels on a view 1000
pixels high. names: only the exhibits whose label or folder contains one.

The hall's standard (HANDOFF.md, section 6): from where Tab brings you,
a backboard's numbers 4.0 to 5.0% of the view's height (40 to 50 px in
1000), its labels and its line of what is happening 2.5 to 3.2% (25 to 32
px); the Galton and splitter boards' signs two thirds of that (SHARE,
William's choice, 2026-12-14). Lettering on the machines themselves (a slide adder's bands, the
linkages' scales) is listed as "machine" and not judged. Lettering
modelled in an exhibit's parts (OpenSCAD text: the Galton board's sign,
Lehmer's sieve's, the Digi-Comp II's) the exhibit lists in TEXT3D (see
text-sizes.lua); it's measured as "3d-number" and "3d-word". Glyphs waiting
out of sight (more than three tiles at one place) aren't measured; a row
of glyphs empty as the exhibit loads isn't either: to measure it, show
something in it for the run (a line after the slate is made), then take
that out.
"""
import math, os, re, subprocess, sys
from collections import defaultdict
from PIL import Image

HALL = "demo/WyomingWill/BabbagesHall/"
BPP = os.environ.get("BPP", "build/release/bpp")
STD = {"number": (0.040, 0.050), "word": (0.025, 0.032)}
# (exhibits whose backboards are a share of the standard, by William's choice: the Galton and
# splitter boards' signs at two thirds, 2026-12-14, so the boards are larger than their signs)
SHARE = {"galton": 2 / 3, "splitter": 2 / 3}
NUMBER = {"ch", "digit", "g"}                       # (the backboards' numbers and result glyphs)
WORD = {"label", "say", "state", "place", "rule", "foot"}   # (their labels, and the line of what is happening)
MACHINE = {"band", "cover", "window", "labels", "scale", "axis", "mark"}   # (lettering on the machines themselves)


def exhibits():
    src = open(HALL + "hall.lua").read()
    out = []
    parts = src.split('{ dir = "')[1:]
    for part in parts:
        m = re.match(r'(exhibits/[^"]+/)", file = "([^"]+)", name = "([^"]+)", label = "([^"]+)"', part)
        if not m: continue
        d, f, name, label = m.groups()
        rest = part
        if not os.path.exists(HALL + d + f): continue
        ways = []
        for mm in re.finditer(r'\{ key = "([^"]+)",[^\n]*?env = \{([^}]*)\}', rest):
            env = dict(re.findall(r'(\w+) = "([^"]*)"', mm.group(2)))
            ways.append((mm.group(1), env))
        out.append((label, HALL + d + f, ways or [("", {})]))
    return out


_ink = {}
def inkHeight(png):
    """The tallest run of rows with ink, as a share of the picture's height."""
    if png in _ink: return _ink[png]
    im = Image.open(png).convert("RGB")
    w, h = im.size
    bg = im.getpixel((0, 0))
    px = im.load()
    rows = []
    for y in range(h):
        n = sum(1 for x in range(0, w, 2) if sum(abs(a - b) for a, b in zip(px[x, y], bg)) > 90)
        rows.append(n > 0)
    best = run = 0
    for r in rows:
        run = run + 1 if r else 0
        best = max(best, run)
    _ink[png] = best / h
    return _ink[png]


def family(name):
    # (ch-7-green, digit-blank, label-start, say-outside-ready: ch, digit, label, say)
    return name.split("-")[0]


def kind(fam):
    if fam.startswith("3d-"): return fam[3:]          # (modelled lettering: "3d-number", "3d-word")
    return "number" if fam in NUMBER else "word" if fam in WORD else "machine"


def familyInk(folder, fam, size):
    best = 0
    for f in os.listdir(folder):
        if f.endswith(".png") and family(f[:-4]) == fam:
            p = os.path.join(folder, f)
            if Image.open(p).size == size: best = max(best, inkHeight(p))
    return best


def measure(path, env):
    e = dict(os.environ, TS_EXHIBIT=path, **env)
    r = subprocess.run([BPP, "-f", HALL + "tools/text-sizes.lua", "-n", "1"], env=e, capture_output=True, text=True, timeout=1200)
    tiles, cam, text3d, close = [], None, [], None
    for line in r.stdout.splitlines():
        f = line.split()
        if f and f[0] == "TILE": tiles.append((f[1], *map(float, f[2:])))
        elif f and f[0] == "CAMERA": cam = list(map(float, f[1:]))
        elif f and f[0] == "CLOSE": close = list(map(float, f[1:]))
        elif f and f[0] == "TEXT3D": text3d.append((f[1], *map(float, f[2:])))
    if cam is None: raise RuntimeError("no camera from " + path + ": " + r.stderr[-300:])
    if close: cam = close                           # (its close view: where its lettering is meant to be read)
    p, l, fov = cam[0:3], cam[3:6], cam[6]
    sub = lambda a, b: [a[i] - b[i] for i in range(3)]
    dot = lambda a, b: sum(a[i] * b[i] for i in range(3))
    cross = lambda a, b: [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
    norm = lambda a: [x / math.sqrt(dot(a, a)) for x in a]
    fw = norm(sub(l, p)); rt = norm(cross(fw, [0, 1, 0])); up = cross(rt, fw)
    def screenY(q):
        d = sub(q, p)
        return dot(d, up) / dot(d, fw) / math.tan(fov / 2)
    fams = defaultdict(list)
    # (glyphs not in use wait out of sight, all at one place: a place that
    # holds more than three tiles is such a store, and isn't measured)
    at = defaultdict(int)
    for t in tiles: at[(round(t[3], 3), round(t[4], 3), round(t[5], 3))] += 1
    tiles = [t for t in tiles if at[(round(t[3], 3), round(t[4], 3), round(t[5], 3))] <= 3]
    for tex, w, h, cx, cy, cz, ux, uy, uz, rx, ry, rz in tiles:
        name = os.path.basename(tex)[:-4]
        if name.startswith("paper-"): continue          # (labels on a machine's paper, not a backboard)
        if name.endswith("-point"): continue            # (a decimal point: a dot, not a letter's height)
        fam = family(name)
        size = Image.open(tex).size
        share = familyInk(os.path.dirname(tex), fam, size)
        if share == 0: continue                         # (a picture with no lettering: a drawn ruler)
        ink = share * h
        top = [cx + ux * ink / 2, cy + uy * ink / 2, cz + uz * ink / 2]
        bot = [cx - ux * ink / 2, cy - uy * ink / 2, cz - uz * ink / 2]
        fams[fam].append(abs(screenY(top) - screenY(bot)) / 2)
    # (lettering modelled in the parts, listed by the exhibit: its height is
    # its OpenSCAD text size, the ink of a capital or a digit)
    for k, h, cx, cy, cz, ux, uy, uz in text3d:
        top = [cx + ux * h / 2, cy + uy * h / 2, cz + uz * h / 2]
        bot = [cx - ux * h / 2, cy - uy * h / 2, cz - uz * h / 2]
        fams["3d-" + k].append(abs(screenY(top) - screenY(bot)) / 2)
    return fams


def main():
    want = [a.lower() for a in sys.argv[1:]]
    print(f"{'exhibit, way':34s} {'kind':6s} {'family':8s} {'tiles':>5s} {'share':>12s} {'px in 1000':>11s}")
    for label, path, ways in exhibits():
        if want and not any(w in label.lower() or w in path.lower() for w in want): continue
        for key, env in ways:
            try: fams = measure(path, env)
            except Exception as ex:
                print(f"{label + (', ' + key if key else ''):34s} (failed: {ex})"); continue
            if not fams: print(f"{label + (', ' + key if key else ''):34s} (no backboard)")
            for fam, hs in sorted(fams.items(), key=lambda kv: ("number word machine".split().index(kind(kv[0])), kv[0])):
                k = kind(fam)
                lo, hi = min(hs), max(hs)
                f = SHARE.get(label, 1)
                flag = "" if k == "machine" else "  below" if lo < f * STD[k][0] else "  above" if hi > f * STD[k][1] else "  ok"
                if f != 1 and flag: flag += f" (of {f:.2f} the standard)"
                print(f"{label + (', ' + key if key else ''):34s} {k:6s} {fam:8s} {len(hs):5d} {100 * lo:5.2f}-{100 * max(hs):5.2f}% {1000 * lo:6.0f}-{1000 * max(hs):3.0f}{flag}")


if __name__ == "__main__":
    main()
