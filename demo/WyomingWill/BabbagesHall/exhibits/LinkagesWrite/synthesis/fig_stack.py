"""fig-stack-LETTER.png: a letter's linkages built: every link in its layer,
the bent pens (drop, foot, tip), the posts, the shafts from under the table;
from stacking2's best state. python3 fig_stack.py H 2"""
import sys, json, math, numpy as np, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
import stacking2 as S2
c, lev = sys.argv[1], int(sys.argv[2]); L = S2.LEVELS[lev]
st = json.load(open(f"stacking2-ABCDEFGHIJKLMNOPQRSTUVWXYZ-{lev}.json"))[c][0]["state"]
S = S2.Letter(S2.A[c][L], 0.04, 0.015)
lay, foot, cand, ph = st["layers"], st["feet"], st["cand"], st["phase"]; up = {int(k): v for k, v in st["up"].items()}
K, J = len(S.bodies), len(S.pens); DZ = 0.07          # (a layer apart: 0.07 letter heights, about 5 mm at 8 cm, a little exaggerated)
z_link = lambda k: (J + lay[k]) * DZ; z_foot = lambda j: foot[j] * DZ; TOP = (J + K + 1) * DZ
COLS = ["#2b6cb0", "#6b8e23", "#d35400", "#8e44ad", "#16a085"]
fig = plt.figure(figsize=(15, 7.5))
for pi, t0 in enumerate((0, 40)):
    ax = fig.add_subplot(1, 2, pi + 1, projection="3d")
    def at(traj, li): return traj[(t0 + ph[li] * S2.STEP) % S2.NT]
    for k, (li, name, bars) in enumerate(S.bodies):
        for a, b in bars:
            p, q = at(a, li), at(b, li); ax.plot([p[0], q[0]], [p[1], q[1]], [z_link(k)] * 2, color=COLS[li % 5], lw=2.2)
    for e, (li, kind, P, own, j, ci) in enumerate(S.verts):
        p = at(P, li)
        if kind == "drop" and ci != cand[j]: continue
        if kind == "pin": zs = sorted(z_link(o) for o in own)
        elif kind == "shaft": zs = (-0.25, z_link(own[0]))
        elif kind == "post": zs = (z_link(own[0]), TOP) if up.get(e) else (0, z_link(own[0]))
        elif kind == "drop": zs = (z_foot(j), z_link(own[0]))
        elif kind == "tip": zs = (0, z_foot(j))
        style = dict(pin=("#333", 1.2), shaft=("#000", 3.0), post=("#555", 2.2), drop=("#e0218a", 1.8), tip=("#e0218a", 1.8))[kind]
        ax.plot([p[0], p[0]], [p[1], p[1]], list(zs), color=style[0], lw=style[1])
    for fi, (j, ci, QA, QB) in enumerate(S.feet):
        if ci != cand[j]: continue
        li = S.pens[j][0]; a, b = at(QA, li), at(QB, li)
        ax.plot([a[0], b[0]], [a[1], b[1]], [z_foot(j)] * 2, color="#e0218a", lw=1.8)
    for ai, (j, ci, PA, QA) in enumerate(S.arms):          # (each pen's arm: its link, reaching out to the drop)
        if ci != cand[j] or ci == 0: continue
        li, k = S.pens[j]; a, b = at(PA, li), at(QA, li)
        ax.plot([a[0], b[0]], [a[1], b[1]], [z_link(k)] * 2, color=COLS[li % 5], lw=2.2)
    for s in S2.A[c][L]:
        for stroke in s["strokes"]:
            St = np.array(stroke); ax.plot(St[:, 0], St[:, 1], 0, color="#bbbbbb", lw=4)
    ax.set_box_aspect((1, 1, 0.55)); ax.view_init(elev=22, azim=-60 + 25 * pi); ax.set_axis_off()
    ax.set_title(f"{c}, {L}: {len(S.pens)} linkages, {K} links in {K} layers; moment {pi + 1}", fontsize=10)
fig.text(0.5, 0.02, "Coloured: each linkage's links, one layer each. Pink: the bent pens (an arm of the link out to a drop, a foot under all the links, a tip to the paper). "
         "Black: crank shafts from under the table. Grey: posts (from the board or the frame above) and pins.", ha="center", fontsize=9.5)
fig.tight_layout(rect=(0, 0.04, 1, 1)); fig.savefig(f"fig-stack-{c}.png", dpi=80)
