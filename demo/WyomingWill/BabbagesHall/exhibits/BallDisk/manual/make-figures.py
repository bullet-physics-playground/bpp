"""Thomson's integrator's manual figures, from the exhibit's own sizes and
problems (parts/ball-disk.scad, lib/ball-disk.lua). Run from this folder:
python3 make-figures.py (needs lua, matplotlib, and openscad under xvfb-run).

  fig-machine.png    the machine, rendered from parts/ball-disk.scad
  fig-principle.png  side and end views: the disc's face under the ball goes
                     2 pi y a turn; the ball carries it to the cylinder
  fig-ways.png       the three ways: y against x, and its integral, with
                     the four problems of each marked
  fig-radial.png     the ball moved along the radius: it rolls on the disc
                     and slides along the cylinder

fig-exhibit.png and fig-close.png are screenshots of the exhibit (the
hall's tools/shots.sh and tools/keys.sh, `M` for the close-up)."""
import json, math, os, subprocess
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, Rectangle, FancyArrowPatch, Ellipse

INK, RED, BRASS, DISC, STEEL, CYL = "#1e1a14", "#aa281e", "#b5a07a", "#d9cfb4", "#c8ccd0", "#a0692f"
plt.rcParams.update({"font.family": "DejaVu Serif", "font.size": 11})

# the problems, from lib/ball-disk.lua: y(x) and its integral sampled
DUMP = r'''
local B = dofile("../lib/ball-disk.lua")
local out = {}
for _, w in ipairs(B.ORDER) do
  local probs = {}
  for i, p in ipairs(B.WAYS[w].problems) do
    local xs, ys, is = {}, {}, {}
    for k = 0, 100 do
      local x = p.n * k / 100
      xs[#xs + 1] = string.format("%.5f", x); ys[#ys + 1] = string.format("%.5f", p.y(x))
      is[#is + 1] = string.format("%.5f", B.integral(p, x, 200))
    end
    probs[#probs + 1] = string.format('{"label":"%s","n":%g,"exact":%.6f,"x":[%s],"y":[%s],"i":[%s]}',
      p.label, p.n, p.exact, table.concat(xs, ","), table.concat(ys, ","), table.concat(is, ","))
  end
  out[#out + 1] = string.format('"%s":{"title":"%s","p":[%s]}', w, B.WAYS[w].title, table.concat(probs, ","))
end
print("{" .. table.concat(out, ",") .. "}")
'''
W = json.loads(subprocess.run(["lua", "-e", DUMP], capture_output=True, text=True, check=True).stdout)

# ---------------------------------------------------------------------
# fig-machine: the parts file's assembly, rendered
# ---------------------------------------------------------------------
scad = os.path.abspath("../parts/ball-disk.scad")
subprocess.run(["xvfb-run", "-a", "openscad", "-o", "fig-machine.png", "-D", 'PART="view"', "-D", "VIEW_Y=30",
                "--camera=0,0,0,55,0,25,700", "--viewall", "--autocenter", "--imgsize=1600,1100",
                "--colorscheme=Tomorrow", scad], capture_output=True)

# ---------------------------------------------------------------------
# fig-principle: side view (looking along the cylinder) and end view
# ---------------------------------------------------------------------
fig, (a1, a2) = plt.subplots(1, 2, figsize=(11, 4.6), gridspec_kw={"width_ratios": [1.35, 1]})
# side: the disc edge-on, the ball at y, the cylinder along x above it
R, T, RB, A, y = 8.0, 1.0, 1.27, 1.0, 3.0
a1.add_patch(Rectangle((-R, -T), 2 * R, T, fc=DISC, ec=INK))
a1.add_patch(Rectangle((-0.4, -T - 3), 0.8, 3, fc="#9a9da2", ec=INK))
a1.add_patch(Circle((y, RB), RB, fc=STEEL, ec=INK))
a1.add_patch(Rectangle((-8, 2 * RB), 16, 2 * A, fc=CYL, ec=INK))
a1.plot([0, 0], [-T - 3.4, 6.2], ls="-.", c=INK, lw=0.8)
a1.annotate("", (y, -T - 1.6), (0, -T - 1.6), arrowprops=dict(arrowstyle="<->", color=RED))
a1.text(y / 2, -T - 2.3, "y", color=RED, ha="center", fontsize=13, style="italic")
a1.text(0.3, 6.0, "the disc's axis", fontsize=9)
a1.text(-7.7, 2 * RB + A, "the cylinder, radius a = 1 cm", va="center", fontsize=10, color="white")
a1.text(y + 1.6, RB, "the ball", va="center", fontsize=10)
a1.text(-7.7, -T / 2, "the disc: it turns x", va="center", fontsize=10)
a1.set_xlim(-10, 10); a1.set_ylim(-4.8, 6.6); a1.set_aspect("equal"); a1.axis("off")
a1.set_title("From the front: the ball at y from the disc's centre", fontsize=11)
# end: looking along the cylinder's axis, the disc's surface moving under the ball
a2.add_patch(Rectangle((-5, -T), 10, T, fc=DISC, ec=INK))
a2.add_patch(Circle((0, RB), RB, fc=STEEL, ec=INK))
a2.add_patch(Circle((0, 2 * RB + A), A, fc=CYL, ec=INK))
for (x0, y0, dx, lab, va) in [(0.4, -0.45, 2.6, "the disc's face: 2πy a turn", "top"),
                              (-0.4, 2 * RB + 0.12, -2.6, "the cylinder's: the same", "bottom")]:
    a2.add_patch(FancyArrowPatch((x0, y0), (x0 + dx, y0), arrowstyle="-|>", mutation_scale=14, color=RED, lw=1.6))
    if va == "top": a2.text(x0 + dx / 2, -T - 0.25, lab, ha="center", va="top", fontsize=9.5, color=RED)
    else: a2.text(-1.2, y0 + 0.3, lab, ha="right", va="bottom", fontsize=9.5, color=RED)
a2.add_patch(FancyArrowPatch((0.75, RB + 0.95), (-0.75, RB + 0.95), connectionstyle="arc3,rad=-0.6", arrowstyle="-|>", mutation_scale=12, color=INK))
a2.text(0, -2.5, "the cylinder turns 2πy / 2πa = y a turn of the disc:\nover many turns, the integral of y dx",
        ha="center", va="top", fontsize=10)
a2.set_xlim(-5, 5); a2.set_ylim(-4.8, 6.6); a2.set_aspect("equal"); a2.axis("off")
a2.set_title("Along the cylinder: what rolls what", fontsize=11)
fig.tight_layout(); fig.savefig("fig-principle.png", dpi=150); plt.close(fig)

# ---------------------------------------------------------------------
# fig-ways: the three ways, y(x) above and its integral below
# ---------------------------------------------------------------------
fig, axes = plt.subplots(2, 3, figsize=(12, 6.4), sharex="col")
cols = ["#1f4e79", "#aa281e", "#3c7a3c", "#8a5a00"]
for j, w in enumerate(["multiply", "square", "wave"]):
    top, bot = axes[0][j], axes[1][j]
    for k, p in enumerate(W[w]["p"]):
        top.plot(p["x"], p["y"], c=cols[k], lw=1.8, label=f"{k + 1}: {p['label']}")
        bot.plot(p["x"], p["i"], c=cols[k], lw=1.8)
        bot.plot([p["n"]], [p["exact"]], "o", c=cols[k], ms=6)
        bot.annotate(f"{p['exact']:.2f}", (p["n"], p["exact"]), textcoords="offset points", xytext=(5, 3), fontsize=9, color=cols[k])
    for ax in (top, bot): ax.axhline(0, c=INK, lw=0.6); ax.grid(alpha=0.25)
    top.set_title(W[w]["title"], fontsize=12)
    top.legend(fontsize=8.5, loc={"multiply": "lower right", "square": "lower right", "wave": "upper right"}[w], frameon=False)
    bot.set_xlabel("x, the disc's turns")
axes[0][0].set_ylabel("y, the ball (cm)")
axes[1][0].set_ylabel("the cylinder's turns")
fig.tight_layout(); fig.savefig("fig-ways.png", dpi=150); plt.close(fig)

# ---------------------------------------------------------------------
# fig-radial: the ball moved along the radius, the disc still
# ---------------------------------------------------------------------
fig, ax = plt.subplots(figsize=(7.5, 4.2))
ax.add_patch(Rectangle((-6, -T), 12, T, fc=DISC, ec=INK))
ax.add_patch(Rectangle((-6, 2 * RB), 12, 2 * A, fc=CYL, ec=INK))
ax.add_patch(Circle((0, RB), RB, fc=STEEL, ec=INK))
ax.add_patch(FancyArrowPatch((0, RB), (2.2, RB), arrowstyle="-|>", mutation_scale=14, color=INK, lw=1.6))
ax.text(1.1, RB + 0.25, "v", ha="center", style="italic")
ax.add_patch(FancyArrowPatch((0, 2 * RB - 0.12), (4.4, 2 * RB - 0.12), arrowstyle="-|>", mutation_scale=14, color=RED, lw=1.6))
ax.plot([0], [2 * RB], "o", c=RED, ms=5)
ax.text(6.3, 2 * RB, "its top: 2v, sliding\nalong the cylinder", va="center", fontsize=9.5, color=RED)
ax.plot([0], [0], "o", c=RED, ms=5)
ax.text(0.3, -0.6, "its foot: still on the disc (rolling)", fontsize=9.5, color=RED)
ax.add_patch(FancyArrowPatch((-0.9, RB + 0.9), (-0.9, RB - 0.9), connectionstyle="arc3,rad=0.6", arrowstyle="-|>", mutation_scale=12, color=INK))
ax.set_xlim(-6.5, 10.5); ax.set_ylim(-1.6, 5); ax.set_aspect("equal"); ax.axis("off")
ax.set_title("Moved along the radius: rolling on the disc, sliding along the cylinder", fontsize=11)
fig.tight_layout(); fig.savefig("fig-radial.png", dpi=150); plt.close(fig)
print("fig-machine.png fig-principle.png fig-ways.png fig-radial.png")
