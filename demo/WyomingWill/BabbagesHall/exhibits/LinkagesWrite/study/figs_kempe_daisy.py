"""fig-kempe-daisy.png: Kempe's linkage for Daisy, every bar and every pin.
The braced, staggered chain for the arms fitted to Daisy, turned by
linksolve (bodies and pins only) to one moment, with the curve its pen
draws over a whole turn. python3 figs_kempe_daisy.py n [n ...]"""
import sys, os, json, numpy as np, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
HERE = os.path.dirname(os.path.abspath(__file__)); DAISY = os.path.join(HERE, "daisy")
sys.path.insert(0, HERE); sys.path.insert(0, DAISY)
import kempe_chain as K, linksolve as LS, daisy as D
COL = {"brace": "#9ab0c8", "rev": "#d69e2e", "arm": "#2b6cb0", "dir": "#6b8e23", "carry": "#6b8e23", "crank": "#2b6cb0"}
def draw(ax, n, th_go=2.0, pins=True, zoom=None):
    F = json.load(open(os.path.join(DAISY, "daisyfit.json")))[str(n)]
    cc = {int(k): complex(*v) for k, v in F["c"].items() if int(k) != 0}; c0 = complex(*F["c"]["0"])
    B, pb, pl = K.build(cc, c0, n, L=10.0, s=5.0, braced=True, stagger=True); M = B.M
    LS.run_pred(M, B.th0 + np.linspace(0, th_go, 300)[1:], lambda m: 0)
    P = D.closed_poly(); ax.plot(P[:, 0], P[:, 1], color="#e2e2e2", lw=5, zorder=0)
    path = np.load(os.path.join(DAISY, f"kempe_daisy_{n}.npy")); ax.plot(path[:, 0], path[:, 1], color="#c0392b", lw=1.1, zorder=1)
    off = np.array([c0.real, c0.imag])
    pts = {}
    for a, pa, b, pbl in M.pins:
        w = M.world(a, pa) + off
        for body in (a, b): pts.setdefault(body, []).append(w)
    for body, ws in pts.items():
        if body == 0: continue
        nm = M.names[body]; c = next((v for k, v in COL.items() if nm.startswith(k)), "#555")
        for q in ws[1:]: ax.plot([ws[0][0], q[0]], [ws[0][1], q[1]], color=c, lw=0.6 if c == "#9ab0c8" else 1.0, alpha=0.9, zorder=2)
    if pins:
        allp = np.array([M.world(a, pa) + off for a, pa, b, pbl in M.pins])
        ax.plot(allp[:, 0], allp[:, 1], "o", ms=7 if zoom else 2.6, mfc="white", mec="#222", mew=1.0 if zoom else 0.5, zorder=3)
        g = np.array([M.world(a, pa) + off for a, pa, b, pbl in M.pins if a == 0 or b == 0])
        ax.plot(g[:, 0], g[:, 1], "s", ms=9 if zoom else 5, color="#222", zorder=4)
    pen = M.world(pb, pl) + off; ax.plot(*pen, "o", ms=6, color="#c0392b", zorder=5)
    R = json.load(open(os.path.join(DAISY, f"kempe_daisy_{n}.json")))
    ax.set_title(f"Kempe's Daisy, {2*n} arms: {R['bars']} bars, {R['pins']} pins; drawn {100*R['err']:.1f}% from Daisy", fontsize=11)
    ax.set_aspect("equal"); ax.axis("off")
    if zoom:
        c, r = g.mean(0) + np.array(zoom[0]), zoom[1]
        ax.set_xlim(c[0] - r, c[0] + r); ax.set_ylim(c[1] - 0.62 * r, c[1] + 0.62 * r)
        ax.set_title(f"Close: its crank (black squares, the pins in the board) and first reversors, every pin a ring", fontsize=11)
        for line in ax.lines:
            if line.get_linewidth() < 1.2: line.set_linewidth(line.get_linewidth() * 2.2)
    ax.invert_yaxis()
if __name__ == "__main__":
    ns = [int(a) for a in sys.argv[1:]] or [6]
    fig = plt.figure(figsize=(22, 17)); gs = fig.add_gridspec(2, len(ns))
    for j, n in enumerate(ns): draw(fig.add_subplot(gs[0, j]), n)
    draw(fig.add_subplot(gs[1, :]), ns[0], zoom=((0, -4), 16))
    fig.text(0.5, 0.015, "Blue: the arms. Gold: the reversors. Green: the parallelograms that carry each direction along the chain. "
             "Pale blue: the braces. Rings: pins. Black squares: pins fixed to the board.", ha="center", fontsize=11)
    fig.tight_layout(rect=(0, 0.03, 1, 1)); fig.savefig(os.path.join(HERE, "fig-kempe-daisy.png"), dpi=75)
