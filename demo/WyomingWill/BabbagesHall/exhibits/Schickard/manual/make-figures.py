"""Schickard's calculating clock's manual figures, from the exhibit's own
geometry (lib/schickard-geometry.lua, parts/schickard.scad). Run from this
folder: python3 make-figures.py (needs lua, matplotlib, shapely, and
openscad under xvfb-run).

  fig-works.png   the works, rendered from parts/schickard.scad: six digits,
                  five intermediate wheels, the bell's lever
  fig-carry.png   a carry, face on: the single tooth meets a pin at 9.2,
                  pushes the intermediate wheel round, leaves it at 9.8; the
                  next digit turns on by one (the angles worked out here from
                  the parts' shapes, as the simulation's contacts would)
  fig-push.png    the hand's push: a plain step, one carry, three, six
                  (measured in the exhibit's tours: FINDINGS.md)

fig-exhibit.png and fig-close.png are screenshots of the exhibit (the hall's
tools/shots.sh; M for the close-up)."""
import json, math, os, subprocess
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as Poly, Circle
from shapely.geometry import Polygon, Point
from shapely.ops import unary_union

INK, RED, BRASS, PIN, DIM = "#1e1a14", "#aa281e", "#c8a456", "#8a6a2a", "#9a9488"
plt.rcParams.update({"font.family": "DejaVu Serif", "font.size": 11})

# the shapes, from lib/schickard-geometry.lua: every hull's points in the
# xy plane (the parts are prisms along z)
DUMP = r'''
local G = dofile("../lib/schickard-geometry.lua")
local function prims(P)
  local out = {}
  for _, p in ipairs(P) do
    if p[1] == "hull" then
      local pts = {}
      for k, q in ipairs(p[2]) do if k % 2 == 1 then pts[#pts + 1] = string.format("[%.5f,%.5f]", q[1], q[2]) end end
      out[#out + 1] = "[" .. table.concat(pts, ",") .. "]"
    end
  end
  return "[" .. table.concat(out, ",") .. "]"
end
local ix, iy = G.inter(0)
print(string.format('{"digit":%s,"pins":%s,"iwheel":%s,"S":%g,"ix":%g,"iy":%g,"step":%g,"rt":%g,"beta":%g}',
  prims(G.digit(0)), prims(G.pins(0)), prims(G.wheel(G.interPhase(0), 0, 0.5)), G.S, ix, iy, G.STEP, G.RTOOTH, G.BETA))
'''
D = json.loads(subprocess.run(["lua", "-e", DUMP], capture_output=True, text=True, check=True).stdout)
S, IX, IY, STEP = D["S"], D["ix"], D["iy"], D["step"]


def hulls(polys):
    return [Polygon(p).convex_hull for p in polys]


def turned(shapes, deg, cx=0.0, cy=0.0):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    out = []
    for g in shapes:
        out.append(Polygon([(cx + x * c - y * s, cy + x * s + y * c) for x, y in g.exterior.coords]))
    return out


digit = hulls(D["digit"])           # wheel, axle, hub, single tooth (the last)
tooth, wheel = digit[-1], digit[:-3]
pins = hulls(D["pins"])[2:]         # (the plate and hub first)
iwheel = hulls(D["iwheel"])


def interAngle(r, start=0.0):
    """The intermediate wheel's angle when digit 0 reads r (from 9.0 on),
    pushed by the single tooth: turned on, a little at a time, until its
    pins clear the tooth (as contact would)."""
    th = start
    for k in range(0, int(round((r - 9.0) / 0.005)) + 1):
        rr = 9.0 + k * 0.005
        t = turned([tooth], STEP * rr)[0]
        while unary_union(turned(pins, th, IX, IY)).intersects(t):
            th -= 0.05
    return th


# ---------------------------------------------------------------------
# fig-carry: three moments of a carry from the units into the tens
# ---------------------------------------------------------------------
fig, axs = plt.subplots(1, 3, figsize=(13, 4.8))
for ax, r, title in zip(axs, (9.2, 9.5, 9.8), ("9.2: the tooth meets a pin", "9.5: pushing the wheel round",
                                                 "9.8: it lets go; the tens read 1")):
    th = interAngle(r)
    nxt = -th / STEP                         # (the tens turn with the wheel, the other way)
    for g in turned(wheel, STEP * r): ax.add_patch(Poly(list(g.exterior.coords), fc="#e8dcc0", ec=INK, lw=0.6))
    ax.add_patch(Poly(list(turned([tooth], STEP * r)[0].exterior.coords), fc=RED, ec=INK, lw=0.8))
    for g in turned(iwheel, th, IX, IY): ax.add_patch(Poly(list(g.exterior.coords), fc="#f2ead6", ec=DIM, lw=0.5))
    for g in turned(pins, th, IX, IY): ax.add_patch(Poly(list(g.exterior.coords), fc=PIN, ec=INK, lw=0.6))
    for g in turned(wheel, STEP * nxt, -S, 0): ax.add_patch(Poly(list(g.exterior.coords), fc="#e8dcc0", ec=INK, lw=0.6))
    for (x, y, lab) in ((0, 0, "units"), (-S, 0, "tens"), (IX, IY, "")):
        ax.add_patch(Circle((x, y), 0.15, fc=INK))
        if lab: ax.text(x, 2.6, lab, ha="center", fontsize=11)
    # a mark on each digit at its 0, to see it turn
    for (x, ang) in ((0, STEP * r), (-S, STEP * nxt)):
        a = math.radians(90 + ang)
        ax.plot([x, x + 1.9 * math.cos(a)], [0, 1.9 * math.sin(a)], color=INK, lw=1.6)
    ax.set_title(title, fontsize=11)
    ax.set_xlim(-8.2, 2.6); ax.set_ylim(-5.6, 3.2); ax.set_aspect("equal"); ax.axis("off")
fig.suptitle("The single tooth (red), on the units' axle, pushes the intermediate wheel's pins: it turns the tens on by one",
             fontsize=12)
fig.tight_layout()
fig.savefig("fig-carry.png", dpi=130)
plt.close(fig)

# ---------------------------------------------------------------------
# fig-push: what the hand feels
# ---------------------------------------------------------------------
PUSH = [("a plain step\n(7 on the units)", 7), ("one carry\n(15: 7 + 8)", 30), ("three borrows\n(1,000 - 1)", 338),
        ("six carries\n(999,999 + 1)", 857)]
fig, ax = plt.subplots(figsize=(8.5, 4.2))
ax.bar(range(len(PUSH)), [p[1] for p in PUSH], color=[BRASS, BRASS, "#b07a3a", RED], edgecolor=INK)
for k, (lab, n) in enumerate(PUSH): ax.text(k, n + 15, f"{n} N cm", ha="center")
ax.set_xticks(range(len(PUSH))); ax.set_xticklabels([p[0] for p in PUSH])
ax.set_ylabel("the hand's push, at most (N cm)")
ax.set_title("Every digit a carry reaches turns with the hand's push, each faster than the last")
ax.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.savefig("fig-push.png", dpi=130)
plt.close(fig)

# ---------------------------------------------------------------------
# fig-works: the parts file's works, rendered
# ---------------------------------------------------------------------
scad = os.path.abspath("../parts/schickard.scad")
subprocess.run(["xvfb-run", "-a", "openscad", "-o", "fig-works.png", "-D", 'PART="works"',
                "--camera=-172,-15,0,50,0,0,540", "--imgsize=1600,760",
                "--colorscheme=Tomorrow", scad], capture_output=True)
print("fig-carry.png, fig-push.png, fig-works.png")
