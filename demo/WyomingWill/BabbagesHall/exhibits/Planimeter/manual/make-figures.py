"""The planimeter manual's figures, and the sheets of figures to print, from
lib/planimeter.lua (the simulation's own sizes and outlines). Run from
this folder: python3 make-figures.py (needs lua and matplotlib).

  fig-instrument.png  the instrument from above: the pole, the arms, the
                      wheel, the figures; R, L and a
  fig-wheel.png       what the wheel counts: its motion across the arm
                      (rolled) and along it (slid)
  fig-strips.png      why it gives the area: the arm sweeping out and back
  fig-zero.png        the pole inside: the zero circle, and the wheel on it
  sheet-outside.pdf   the four figures and the pole's place, true size
  sheet-inside.pdf    the circle of 28 cm, the zero circle and the pole"""
import json, math, subprocess
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyArrowPatch

LIB = "../lib/planimeter.lua"
DUMP = r'''
local P = dofile("%s")
local function pts(t) local o = {} for _, p in ipairs(t) do o[#o + 1] = string.format("[%%.4f,%%.4f]", p.x, p.z) end return "[" .. table.concat(o, ",") .. "]" end
local out = { string.format('"R":%%.6f,"L":%%.6f,"a":%%.6f,"w":%%.6f,"r":%%.6f,"ZERO":%%.6f,"C":%%.6f', P.R, P.L, P.a, P.w, P.r, P.ZERO, P.C) }
for way, W in pairs(P.WAYS) do
  local figs = {}
  for _, n in ipairs(W.names) do
    local f = P.figure(way, n, 0.1)
    local s, d = P.way(f).at(0)
    figs[#figs + 1] = string.format('{"name":"%%s","label":"%%s","area":%%.4f,"cx":%%.4f,"cz":%%.4f,"pts":%%s,"start":[%%.4f,%%.4f],"dir":[%%.4f,%%.4f]}',
      n, f.label, f.area, f.cx, f.cz, pts(f.pts), s.x, s.z, d.x, d.z)
    local E = P.elbow(W.pole, s, W.side)
    figs[#figs] = figs[#figs]:sub(1, -2) .. string.format(',"elbow":[%%.4f,%%.4f]}', E.x, E.z)
  end
  out[#out + 1] = string.format('"%%s":{"pole":[%%.4f,%%.4f],"figs":[%%s]}', way, W.pole.x, W.pole.z, table.concat(figs, ","))
end
print("{" .. table.concat(out, ",") .. "}")
''' % LIB
G = json.loads(subprocess.run(["lua", "-e", DUMP], capture_output=True, text=True, check=True).stdout)
INK, RED, ARM, WHEEL, PAPER = "#1e1a14", "#aa281e", "#a0692f", "#c8a040", "#f6f3e8"
plt.rcParams.update({"font.family": "DejaVu Serif", "font.size": 11})


def figure(w, h):
    fig, ax = plt.subplots(figsize=(w, h))
    ax.set_aspect("equal"); ax.axis("off")
    return fig, ax


# (the drawings are seen from above: x to the right, z towards you, so z down the page)
def P(x, z): return x, -z


def outline(ax, f, **kw):
    xs = [P(*p)[0] for p in f["pts"]] + [P(*f["pts"][0])[0]]
    ys = [P(*p)[1] for p in f["pts"]] + [P(*f["pts"][0])[1]]
    ax.plot(xs, ys, **kw)


def arms(ax, pole, E, T, lw=5):
    ax.plot(*zip(P(*pole), P(*E)), color=ARM, lw=lw, solid_capstyle="round")
    ax.plot(*zip(P(*E), P(*T)), color=ARM, lw=lw, solid_capstyle="round")
    ax.add_patch(Circle(P(*pole), 1.2, color="#3b3f44"))
    ax.add_patch(Circle(P(*E), 0.5, color="#c8ccd0", zorder=5))
    ax.add_patch(Circle(P(*T), 0.4, color=INK, zorder=5))


def wheelAt(E, T, side=-1):
    ux, uz = (T[0] - E[0]) / G["L"], (T[1] - E[1]) / G["L"]
    nx, nz = -uz, ux
    return (E[0] + G["a"] * ux + side * G["w"] * nx, E[1] + G["a"] * uz + side * G["w"] * nz), (ux, uz), (nx, nz)


def drawWheel(ax, W, u, n, size=1.0):
    # (from above: a thin rectangle across the arm, as long as the wheel is wide)
    hw, hl = 0.24 * size, 0.8 * size
    c = [(W[0] + s * hl * n[0] + t * hw * u[0], W[1] + s * hl * n[1] + t * hw * u[1]) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    ax.fill([P(*p)[0] for p in c], [P(*p)[1] for p in c], color=WHEEL, ec=INK, lw=0.8, zorder=6)


# ---------------------------------------------------------------------
# the instrument from above, the pole outside
# ---------------------------------------------------------------------
fig, ax = figure(8, 9.5)
way = G["outside"]
pole = way["pole"]
for f in way["figs"]:
    outline(ax, f, color=INK, lw=1.2)
    ax.text(*P(f["cx"], f["cz"]), "100 cm²", ha="center", va="center", fontsize=10, style="italic")
    s, d = f["start"], f["dir"]
    ax.add_patch(FancyArrowPatch(P(*s), P(s[0] + 2.2 * d[0], s[1] + 2.2 * d[1]), arrowstyle="-|>", mutation_scale=12, color=RED))
sq = way["figs"][0]
T, E = sq["start"], sq["elbow"]
arms(ax, pole, E, T)
W, u, n = wheelAt(E, T)
drawWheel(ax, W, u, n, 1.4)
lab = dict(fontsize=12, color=INK)
ax.text(*P(pole[0] - 1.5, pole[1] + 2.5), "the pole, O", ha="center", **lab)
ax.text(*P(E[0] - 1.0, E[1] - 1.6), "the elbow, E", ha="right", **lab)
ax.text(*P(T[0] + 1.0, T[1] - 1.4), "the tracer point, T", ha="left", **lab)
mx, mz = (pole[0] + E[0]) / 2, (pole[1] + E[1]) / 2
ax.text(*P(mx - 1.8, mz), "R = 20 cm", ha="right", rotation=0, **lab)
mx, mz = (E[0] + T[0]) / 2, (E[1] + T[1]) / 2
ax.text(*P(mx, mz - 1.6), "L = 20 cm", ha="center", **lab)
ax.annotate("the wheel, a = 4 cm\nfrom the elbow", P(*W), P(W[0] + 3, W[1] + 6), fontsize=11,
            arrowprops=dict(arrowstyle="-", color=INK, lw=0.8))
ax.set_xlim(-28, 26); ax.set_ylim(-33, 33)
ax.set_title("The planimeter from above: the pole outside the figures", fontsize=13)
fig.savefig("fig-instrument.png", dpi=110, bbox_inches="tight"); plt.close(fig)

# ---------------------------------------------------------------------
# what the wheel counts: its motion, across the arm and along it
# ---------------------------------------------------------------------
fig, ax = figure(8, 4.6)
E, T = (0.0, 0.0), (20.0, -3.0)
L = math.hypot(T[0] - E[0], T[1] - E[1])
u = ((T[0] - E[0]) / L, (T[1] - E[1]) / L); n = (-u[1], u[0])
ax.plot(*zip(P(*E), P(*T)), color=ARM, lw=6, solid_capstyle="round")
Wc = (E[0] + 7 * u[0], E[1] + 7 * u[1])
drawWheel(ax, Wc, u, n, 2.2)
mv = (3.0, 3.2)                                      # the wheel's step
along = mv[0] * u[0] + mv[1] * u[1]; across = mv[0] * n[0] + mv[1] * n[1]
def arrow(p, q, c, lw=2.2):
    ax.add_patch(FancyArrowPatch(P(*p), P(*q), arrowstyle="-|>", mutation_scale=16, color=c, lw=lw, zorder=8))
arrow(Wc, (Wc[0] + mv[0], Wc[1] + mv[1]), INK)
arrow(Wc, (Wc[0] + along * u[0], Wc[1] + along * u[1]), "#6c6f73")
arrow((Wc[0] + along * u[0], Wc[1] + along * u[1]), (Wc[0] + mv[0], Wc[1] + mv[1]), RED)
ax.text(*P(Wc[0] + mv[0] + 0.4, Wc[1] + mv[1] + 0.3), "where the wheel goes", fontsize=11, va="top")
ax.text(*P(Wc[0] - 3.5, Wc[1] - 2.6), "along the arm:\nthe rim slides", fontsize=11, ha="center", color="#4a4d52")
ax.text(*P(Wc[0] + along * u[0] + 0.5, Wc[1] + along * u[1] + 1.8), "across the arm:\nthe rim rolls,\nand the wheel counts it", fontsize=11, color=RED)
ax.text(*P(T[0], T[1] - 1.2), "the tracer arm", fontsize=11, ha="right", color=ARM)
ax.set_xlim(-2, 22); ax.set_ylim(-6, 7)
fig.savefig("fig-wheel.png", dpi=110, bbox_inches="tight"); plt.close(fig)

# ---------------------------------------------------------------------
# why it gives the area: strips swept going out, and coming back
# ---------------------------------------------------------------------
fig, ax = figure(8, 5)
f = way["figs"][0]
outline(ax, f, color=INK, lw=1.4)
pts = f["pts"]
# (the tracer arm at the top and bottom edges of the square: the strips it sweeps)
xs = [p[0] for p in pts]; zs = [p[1] for p in pts]
x0, x1, z0, z1 = min(xs), max(xs), min(zs), max(zs)
for k in range(6):
    zz = z0 + (z1 - z0) * (k + 0.5) / 6
    ax.plot(*zip(P(x0 - 22 + 4, zz), P(x0, zz)), color="#d8cfb8", lw=0.8)
ax.fill([P(x0, z0)[0], P(x1, z0)[0], P(x1, z1)[0], P(x0, z1)[0]], [P(x0, z0)[1], P(x1, z0)[1], P(x1, z1)[1], P(x0, z1)[1]], color="#f1e6c8", zorder=0)
for zz, txt, c in ((z0, "going right along the far edge, the arm sweeps\nthe strip from its elbow to here: the wheel rolls on", RED),
                   (z1, "coming back along the near edge, it sweeps the\nsame strip less the square: the wheel rolls back", "#6c6f73")):
    ax.add_patch(FancyArrowPatch(P(x0, zz) if zz == z0 else P(x1, zz), P(x1, zz) if zz == z0 else P(x0, zz), arrowstyle="-|>", mutation_scale=14, color=c, lw=2))
    ax.text(*P(x1 + 1.0, zz), txt, fontsize=10, va="center", color=c)
ax.text(*P((x0 + x1) / 2, (z0 + z1) / 2), "what is left:\nthe square", ha="center", va="center", fontsize=11, style="italic")
ax.set_xlim(x0 - 4, x1 + 26); ax.set_ylim(-z1 - 3, -z0 + 3)
fig.savefig("fig-strips.png", dpi=110, bbox_inches="tight"); plt.close(fig)

# ---------------------------------------------------------------------
# the pole inside: the zero circle
# ---------------------------------------------------------------------
fig, ax = figure(7.5, 7.5)
way = G["inside"]
pole = way["pole"]
for f in way["figs"]:
    outline(ax, f, color=RED if f["name"] == "zero" else INK, lw=1.4)
z = [f for f in way["figs"] if f["name"] == "zero"][0]
k = len(z["pts"]) // 8
T = z["pts"][k]
from math import acos, atan2, cos, sin
d = math.hypot(T[0] - pole[0], T[1] - pole[1])
b = acos((G["R"] ** 2 + d * d - G["L"] ** 2) / (2 * G["R"] * d))
ang = atan2(T[1] - pole[1], T[0] - pole[0]) - b
E = (pole[0] + G["R"] * cos(ang), pole[1] + G["R"] * sin(ang))
arms(ax, pole, E, T)
W, u, n = wheelAt(E, T)
drawWheel(ax, W, u, n, 1.6)
ax.text(*P(pole[0], pole[1] + 2.6), "the pole", ha="center", fontsize=11)
ax.text(*P(0, -G["ZERO"] + 1.8), "the zero circle, radius 25.30 cm", ha="center", color=RED, fontsize=11)
ax.text(*P(0, -28 - 1.6), "a circle, radius 28 cm", ha="center", fontsize=11)
ax.annotate("traced round the zero circle,\nthe wheel moves only along\nits axle: it slides, and\nreads nothing", P(*W), P(-22, -6), fontsize=10,
            arrowprops=dict(arrowstyle="-", color=INK, lw=0.8))
ax.set_xlim(-31, 31); ax.set_ylim(-31, 31)
ax.set_title("The pole inside: what the wheel reads, plus the zero circle's area", fontsize=12)
fig.savefig("fig-zero.png", dpi=110, bbox_inches="tight"); plt.close(fig)

# ---------------------------------------------------------------------
# the sheets to print, true size (1 cm = 1 cm), as vector PDFs
# ---------------------------------------------------------------------
def sheet(name, way, x0, x1, z0, z1):
    W_cm, H_cm = x1 - x0, z1 - z0
    fig = plt.figure(figsize=(W_cm / 2.54, H_cm / 2.54))
    ax = fig.add_axes([0, 0, 1, 1]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_xlim(x0, x1); ax.set_ylim(-z1, -z0)
    pole = G[way]["pole"]
    ax.plot(*P(*pole), "o", color=INK, ms=4)
    ax.text(*P(pole[0], pole[1] + 2.4), "the pole", ha="center", fontsize=14, style="italic")
    for f in G[way]["figs"]:
        outline(ax, f, color=RED if f["name"] == "zero" else INK, lw=0.8)
        s, d = f["start"], f["dir"]
        ax.add_patch(FancyArrowPatch(P(*s), P(s[0] + 1.6 * d[0], s[1] + 1.6 * d[1]), arrowstyle="-|>", mutation_scale=14, color=RED))
        if way == "outside":
            ax.text(*P(f["cx"], f["cz"]), f"{f['label']}\n{f['area']:.1f} cm²", ha="center", va="center", fontsize=11, style="italic")
        else:
            rr = 28 if f["name"] != "zero" else G["ZERO"]
            ax.text(*P(0, pole[1] + rr + (1.6 if f["name"] != "zero" else -1.6)), f"{f['label']}, {f['area']:.1f} cm²", ha="center", fontsize=12,
                    color=RED if f["name"] == "zero" else INK, style="italic")
    # (a 10 cm rule, to check the print's scale)
    ax.plot([x0 + 2, x0 + 12], [-(z1 - 2)] * 2, color=INK, lw=1)
    for t in range(11): ax.plot([x0 + 2 + t] * 2, [-(z1 - 2), -(z1 - 2) + (0.5 if t % 5 else 0.9)], color=INK, lw=0.6)
    ax.text(x0 + 7, -(z1 - 2) + 1.2, "10 cm: check the print's scale", ha="center", fontsize=10)
    fig.savefig(name); plt.close(fig)
sheet("sheet-outside.pdf", "outside", -25.5, 23.5, -31.5, 31.5)
sheet("sheet-inside.pdf", "inside", -32.5, 32.5, -32.5, 32.5)
print("wrote fig-instrument.png, fig-wheel.png, fig-strips.png, fig-zero.png, sheet-outside.pdf, sheet-inside.pdf")
