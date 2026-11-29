"""fig-cranks.png: how the separate linkages of one letter are tied to one
crank. Every pen's crank carries a pulley; belts run from the first crank's
to each of the others: open where the two cranks turn the same way, crossed
(a figure eight) where they turn opposite ways (k = -1). Each linkage drawn
at the start of the turn, with its pins. python3 figs_cranks.py [E ...]"""
import os, sys, json, math, numpy as np, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "synthesis"))
import linkage_synthesis as ls
A = json.load(open(os.path.join(HERE, "..", "synthesis", "alphabet.json")))
COLS = ["#c0392b", "#2b6cb0", "#6b8e23", "#8e44ad", "#d35400"]
def pen_parts(z):
    p, D = np.array(z["params"]), z["D"]; mech = ls.unpack(p, D)
    T = dict(R=np.array(z["tf"]["R"]), scale=z["tf"]["scale"], mu_p=np.array(z["tf"]["mu_p"]), mu_t=np.array(z["tf"]["mu_t"]))
    W = lambda q: ls.apply_transform(np.array(q, float), T)
    chain, P0, dy, Pf = ls._mechanism_joint_chain(mech, 0.0); O2, A_, B, O4 = chain
    bodies = [[O2, A_], [A_, B, P0], [B, O4]]; pins = [O2, A_, B, O4]; ground = [O2, O4]
    for d in dy:
        bodies += [[d["prevP"], d["C"], d["P_out"]], [d["C"], d["O"]]]; pins += [d["prevP"], d["C"], d["O"]]; ground.append(d["O"])
    path = []
    for t in np.linspace(0, 2 * math.pi, 241):
        c, p0, dd, pf = ls._mechanism_joint_chain(mech, t); path.append(W(pf))
    return dict(k=int(mech.k), bodies=[[W(q) for q in b] for b in bodies], pins=[W(q) for q in pins],
                ground=[W(q) for q in ground], crank=W(O2), pen=W(Pf), path=np.array(path), strokes=z["strokes"])
def tangents(c1, c2, r, crossed):
    d = c2 - c1; L = np.linalg.norm(d); u = d / L; n = np.array([-u[1], u[0]])
    if not crossed: return [(c1 + r * n, c2 + r * n), (c1 - r * n, c2 - r * n)]
    a = math.asin(min(1, 2 * r / L)); out = []
    for sgn in (1, -1):
        rot = lambda v, t: np.array([v[0] * math.cos(t) - v[1] * math.sin(t), v[0] * math.sin(t) + v[1] * math.cos(t)])
        m = rot(n, -sgn * a) * sgn
        out.append((c1 + r * m, c2 - r * m))
    return out
def draw(ax, c, lev="very good"):
    pens = [pen_parts(z) for z in A[c][lev]]
    for P in pens:
        for s in P["strokes"]: S = np.array(s); ax.plot(S[:, 0], S[:, 1], color="#e4e4e4", lw=7, solid_capstyle="round", zorder=0)
    for j, P in enumerate(pens):
        col = COLS[j % len(COLS)]
        ax.plot(P["path"][:, 0], P["path"][:, 1], color=col, lw=1.2, zorder=1)
        for b in P["bodies"]:
            for q in b[1:]: ax.plot([b[0][0], q[0]], [b[0][1], q[1]], color="#555", lw=1.8, zorder=2)
        for q in P["pins"]: ax.plot(*q, "o", ms=5.5, mfc="white", mec="#222", mew=1.2, zorder=4)
        for q in P["ground"]: ax.plot(*q, "s", ms=6, mfc="#222", mec="#222", zorder=3)
        ax.plot(*P["pen"], "o", ms=6, color=col, zorder=5)
    # pulleys and belts, from the first pen's crank
    span = max(np.ptp(np.vstack([P["path"] for P in pens])[:, i]) for i in (0, 1)); r = 0.07 * max(1, span)
    c0 = pens[0]["crank"]
    for j, P in enumerate(pens):
        ax.add_patch(plt.Circle(P["crank"], r, fill=False, ec="#b07a1a", lw=2.2, zorder=3))
        ax.annotate("k = %+d" % P["k"], P["crank"], xytext=(8, -14), textcoords="offset points", fontsize=8, color="#b07a1a")
        if j == 0: continue
        crossed = P["k"] != pens[0]["k"]
        for a, b in tangents(c0, P["crank"], r, crossed): ax.plot([a[0], b[0]], [a[1], b[1]], color="#b07a1a", lw=1.4, zorder=3)
    ax.set_aspect("equal"); ax.axis("off")
    ax.set_title(f"{c}, {lev}: {len(pens)} linkages, {sum(4 + 2 * z['D'] for z in A[c][lev])} bars; their cranks tied by belts", fontsize=10.5)
if __name__ == "__main__":
    cs = sys.argv[1:] or ["E", "H", "K"]
    fig, axs = plt.subplots(1, len(cs), figsize=(6 * len(cs), 6.2))
    for ax, c in zip(np.atleast_1d(axs), cs): draw(ax, c)
    fig.text(0.5, 0.02, "Rings: pins. Black squares: pins fixed to the board. Brown: each crank's pulley, and the belts from the first crank's: "
             "open where both turn the same way, crossed where they turn opposite ways (k = -1).", ha="center", fontsize=10)
    fig.tight_layout(rect=(0, 0.04, 1, 1)); fig.savefig(os.path.join(HERE, "fig-cranks.png"), dpi=80)
