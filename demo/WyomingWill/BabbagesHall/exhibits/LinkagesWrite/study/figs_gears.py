"""fig-gears-daisy.png: Daisy drawn by a chain of turning arms on gears.
The arms in order of frequency, k = -n..-1, 1..n, so each turns once a
turn of the drawing against the arm behind it. Then every arm carries the
same pair of gears, equal, meshing at its middle: the one at its near
joint fixed to the arm behind, the one at its far joint fixed to the arm
ahead. One mesh reverses, so the arm ahead turns +1 against this arm as
the arm behind turns -1. Two arms differ: the first (the frame's gear at
O, an idler, and a gear n times as big on the first arm's far joint: the
first arm is the motor's), and the arm across k = 0 (a 2 : 1 pair).
python3 figs_gears.py [n ...]"""
import sys, os, json, math, numpy as np, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
DAISY = os.path.join(os.path.dirname(os.path.abspath(__file__)), "daisy"); sys.path.insert(0, DAISY)
import daisy as D
def gear(ax, c, r, ph, col, z=3):
    n = max(8, int(round(2 * math.pi * r / 0.9)))           # (teeth about 0.9 units apart)
    t = np.linspace(0, 2 * math.pi, 4 * n + 1) + ph
    rr = r + 0.28 * np.array([1, 1, -1, -1] * n + [1])[:len(t)] * min(1, r / 2)
    ax.fill(c[0] + rr * np.cos(t), c[1] + rr * np.sin(t), facecolor=col, edgecolor="#5a4a2a", lw=0.5, alpha=0.55, zorder=z)
    ax.plot(*c, "o", ms=3.5, mfc="white", mec="#222", mew=0.9, zorder=z + 2)
def chain(cc, th):
    order = [k for k in sorted(cc) if k < 0] + [k for k in sorted(cc) if k > 0]
    J = [np.array([0.0, 0.0]) + [cc[0].real, cc[0].imag]]
    for k in order:
        v = cc[k] * np.exp(1j * k * th); J.append(J[-1] + [v.real, v.imag])
    return order, J
def draw(ax, cc, th, n, err, show_gears=True):
    P = D.closed_poly(); ax.plot(P[:, 0], P[:, 1], color="#dcdcdc", lw=5, zorder=0)
    tt = np.linspace(0, 2 * math.pi, 1500); w = sum(c * np.exp(1j * k * tt) for k, c in cc.items())
    ax.plot(w.real, w.imag, color="#c0392b", lw=1.1, zorder=1)
    order, J = chain(cc, th)
    if show_gears:
        for j, k in enumerate(order[:-1]):          # (the last arm carries the pen, no gears)
            a, b = J[j], J[j + 1]; L = np.linalg.norm(b - a); ang = math.atan2(*(b - a)[::-1])
            if L < 1e-6: continue
            if j == 0:      # the first arm: the frame's gear at O, an idler, the big gear: ratio 1 : n
                rb = L / (2 + 2 / n) * 1.0; ra = rb / n; ri = (L - ra - rb) / 2
                gear(ax, a, ra, 0, "#9aa6b2"); gear(ax, a + (ra + ri) * (b - a) / L, ri, th, "#d9c48a"); gear(ax, b, rb, -th, "#c9a65a")
            else:
                knext = order[j + 1]; ratio = (knext - k) / ((order[j - 1]) - k)      # (B against A, both relative to this arm)
                ra = L / (1 + abs(ratio)) * abs(ratio); rb = L - ra     # (ra / rb = |ratio|)
                gear(ax, a, ra, k * th, "#c9a65a"); gear(ax, b, rb, -k * th, "#d9b56a")
    Jx = np.array(J)
    ax.plot(Jx[:, 0], Jx[:, 1], "-", color="#2b6cb0", lw=1.6, zorder=6)
    ax.plot(Jx[1:-1, 0], Jx[1:-1, 1], "o", ms=3.5, mfc="white", mec="#222", mew=0.9, zorder=7)
    ax.plot(*Jx[0], "s", ms=6, color="#222", zorder=7); ax.plot(*Jx[-1], "o", ms=5, color="#c0392b", zorder=8)
    ax.set_aspect("equal"); ax.axis("off"); ax.invert_yaxis()
    ax.set_title(f"Daisy on gears: {2*n} arms (k = -{n}..{n}), {100*err:.1f}% of its height", fontsize=11)
if __name__ == "__main__":
    F = json.load(open(os.path.join(DAISY, "daisyfit.json")))
    ns = [int(a) for a in sys.argv[1:]] or [6]
    fig, axs = plt.subplots(len(ns), 1, figsize=(13, 6.4 * len(ns)))
    for ax, n in zip(np.atleast_1d(axs), ns):
        d = F[str(n)]; cc = {int(k): complex(*v) for k, v in d["c"].items()}
        draw(ax, cc, 2.0, n, d["err"])
    fig.tight_layout(); fig.savefig(os.path.join(os.path.dirname(os.path.abspath(__file__)), "fig-gears-daisy.png"), dpi=85)
