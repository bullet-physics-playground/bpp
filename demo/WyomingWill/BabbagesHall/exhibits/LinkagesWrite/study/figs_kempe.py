import numpy as np, json, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
import kempe_chain as K, linksolve as LS
from common import *
BF = json.load(open("billfit.json")); d = BF["8"]
coeffs = {int(k): complex(*v) for k, v in d["c"].items() if int(k) != 0}; c0 = complex(*d["c"]["0"])
res = {}
for braced, pred in ((True, True), (False, False)):
    B, pb, pl = K.build(coeffs, c0, 8, braced=braced); M = B.M
    steps = 2880; phis = B.th0 + 2 * np.pi * np.arange(1, steps + 1) / steps
    trace = []
    w = lambda m: (m.world(pb, pl), abs(complex(*m.world(pb, pl)) - K.ideal(coeffs, m.poses[m.drive[0]][2])))
    if pred: out, worst, jump, bad = LS.run_pred(M, phis, w)
    else: out, worst, jump = M.run(phis, w)
    tr = np.array([o[0] for o in out]) + [c0.real, c0.imag]; err = max(o[1] for o in out)
    print("braced" if braced else "unbraced (no inertia)", "bodies", len(M.poses) - 1, "pen off %.2e" % err, B.count)
    res[braced] = (B, M, pb, pl, tr, err)
# draw the braced one at some angle
B, M, pb, pl, tr, err = res[True]
LS.run_pred(M, B.th0 + np.linspace(0, 2.0, 400)[1:], lambda m: 0)
fig, axs = plt.subplots(1, 2, figsize=(15, 7))
ax = axs[0]
P = bill_curve(); ax.plot(P[:, 0], P[:, 1], color="#d0d0d0", lw=4)
ax.plot(tr[:, 0], tr[:, 1], color="#c0392b", lw=1.2)
pins = {}
for a, pa, b, pbl in M.pins:
    for body, loc in ((a, pa), (b, pbl)): pins.setdefault(body, []).append(loc)
col = {"brace": "#9ab0c8", "rev": "#d69e2e", "arm": "#2b6cb0", "dir": "#6b8e23", "carry": "#6b8e23", "crank": "#2b6cb0"}
for body, locs in pins.items():
    if body == 0: continue
    nm = M.names[body]; c = next((v for k, v in col.items() if nm.startswith(k)), "#555")
    W = np.array([M.world(body, l) for l in locs]) + [c0.real, c0.imag]
    # a body: lines from its first pin to the others
    for q in W[1:]: ax.plot([W[0][0], q[0]], [W[0][1], q[1]], color=c, lw=0.8 if c == "#9ab0c8" else 1.3, alpha=0.8)
allp = np.array([M.world(a, pa) for a, pa, b, pbl in M.pins]) + [c0.real, c0.imag]
ax.plot(allp[:, 0], allp[:, 1], "o", ms=2.4, mfc="white", mec="#222", mew=0.5, zorder=5)    # (the pins)
ax.set_aspect("equal"); ax.axis("off")
ax.set_title(f"Kempe's Bill, braced: {len(M.poses)-1} bars, 16 arms (k = -8..8)\npen off the arms' sum by {err:.0e} over a turn (solver: bodies and pins only)", fontsize=11)
ax = axs[1]
B2, M2, pb2, pl2, tr2, err2 = res[False]
ax.plot(P[:, 0], P[:, 1], color="#d0d0d0", lw=4); ax.plot(tr2[:, 0], tr2[:, 1], color="#c0392b", lw=1.2)
ax.set_aspect("equal"); ax.axis("off")
ax.set_title(f"The same, unbraced ({len(M2.poses)-1} bars), turned slowly with no momentum:\nat a flat moment its crossed parallelograms fold the wrong way (pen off by {err2:.2f})", fontsize=11)
fig.tight_layout(); fig.savefig("fig-kempe-bill.png", dpi=90)
