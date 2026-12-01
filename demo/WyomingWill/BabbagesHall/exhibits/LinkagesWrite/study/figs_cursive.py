"""figs_cursive.py -- fig-cursive.png: the cursive letters (their cusps in
red), then each setting's picks (../synthesis/cursive.json), every pen's
path in its own colour over the letter in grey."""
import os, sys, json, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "synthesis"))
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
import cursive as CU, cursive_search, onecrank as OC
from final2 import LEVELS

def path(r):
    P = OC.Problem([r["piece"]], r["D"]); sh, ch, tg = P.decode(np.array(r["x"]))
    bodies, ok, mu = OC.kinematics(sh, r["D"]); w = OC.fit(bodies, tg, ch)[4][0]
    return np.r_[w, w[:1]]

picks = json.load(open(os.path.join(HERE, "..", "synthesis", "cursive.json")))
fig, axs = plt.subplots(4, 1, figsize=(15, 9.5))
cols = plt.cm.tab10.colors
for row, ax in enumerate(axs):
    x = 0.0; npens = nbars = 0
    for c, sts in CU.LETTERS.items():
        for st in sts:
            S = np.array(st); ax.plot(S[:, 0] + x, S[:, 1], color="k" if row == 0 else "0.8", lw=1.2 if row == 0 else 2.2)
            if row == 0:
                for p in CU.pieces(st)[1:]: ax.plot(p[0][0] + x, p[0][1], "o", ms=3, color="tab:red")
        if row:
            for i, r in enumerate(picks[c][LEVELS[row - 1][0]]):
                w = path(r); ax.plot(w.real + x, w.imag, color=cols[i % 10], lw=0.9); npens += 1; nbars += r["bars"]
        wid = max(p[0] for st in sts for p in st)
        ax.text(x + wid / 2, -0.85, c, fontsize=9, color="0.4", ha="center")
        x += wid + 0.15
    ax.set_aspect("equal"); ax.axis("off")
    ax.set_title("the letters (Hershey scripts), cusps in red" if row == 0 else
                 f"{LEVELS[row - 1][0]} (within {100 * LEVELS[row - 1][1]:.0f}% of the l's height): {npens} pens, {nbars} bars",
                 loc="left", fontsize=10)
plt.tight_layout(); plt.savefig(os.path.join(HERE, "fig-cursive.png"), dpi=110)
