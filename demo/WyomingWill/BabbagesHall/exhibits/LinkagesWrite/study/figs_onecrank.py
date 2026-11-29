"""fig-onecrank.png: each letter's best one-crank linkage (the fewest bars
within the tolerance given, else the best found), drawn at one moment with
every pen's path: python3 figs_onecrank.py RUNS_DIR [tol]"""
import sys, os, glob, json, numpy as np, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "synthesis"))
import onecrank as OC, multi as MU
COLS = ["#c0392b", "#2b6cb0", "#6b8e23", "#8e44ad", "#d35400", "#16a085"]
def load(dirs):
    out = {}
    files = [f for d in dirs.split(",") for f in sorted(glob.glob(os.path.join(d, "s-*.txt")))]
    for f in files:
        lines = open(f).read().splitlines()
        if not lines or not lines[0].startswith("LETTER"): continue
        c, split = lines[0].split()[1:3]
        st = (OC.fine_strokes(c) if split == "fine" else None) or (OC.LT.LETTERS[c] if split == "letters" else None) or MU.MULTI.get(c) or OC.LT.LETTERS[c]
        for l in lines:
            if l.startswith("DRESULT"):
                r = json.loads(l[8:]); out.setdefault(c, []).append((r, st, split))
    return out
def pick(rs, tol):
    ok = [q for q in rs if max(q[0]["h"]) <= tol]
    return min(ok, key=lambda q: (q[0]["bars"], max(q[0]["h"]))) if ok else min(rs, key=lambda q: max(q[0]["h"]))
def draw(ax, r, st, t0=1.0):
    D = r["D"]; x = np.array(r["shape"]); a = complex(*r["a"]); d = complex(*r["d"])
    bodies, ok, mu = OC.kinematics(x, D)
    i0 = int(t0 / (2 * np.pi) * OC.N)
    for s in st: S = np.array(s); ax.plot(S[:, 0], S[:, 1], color="#dddddd", lw=6, solid_capstyle="round", zorder=0)
    # the pens' paths
    for j, (b, p) in enumerate(zip(r["choice"], r["p"])):
        Tb, ph = bodies[b]; w = a * Tb + np.exp(1j * ph) * complex(*p) + d; w = np.r_[w, w[:1]]
        ax.plot(w.real, w.imag, color=COLS[j % len(COLS)], lw=1.4, zorder=2)
    # the linkage at one moment: each body as lines from its frame origin to its pins and pens
    W = lambda z: a * z + d
    o2 = complex(x[0], x[1]); A = np.exp(1j * OC.T[i0]); B = bodies[1][0][i0] + np.exp(1j * bodies[1][1][i0]) * x[2]
    segs = [(0, A), (A, B), (o2, B)]
    k = 5; nb = 3
    for j in range(D):
        l1 = x[k + 6]; P = bodies[nb][0][i0]; Q = bodies[nb + 1][0][i0]; E = P + np.exp(1j * bodies[nb][1][i0]) * l1
        segs += [(P, E), (Q, E)]; k += 9; nb += 2
    for j, (b, p) in enumerate(zip(r["choice"], r["p"])):
        Tb, ph = bodies[b]; pen = a * Tb[i0] + np.exp(1j * ph[i0]) * complex(*p) + d
        ax.plot([W(Tb[i0]).real, pen.real], [W(Tb[i0]).imag, pen.imag], ":", color=COLS[j % len(COLS)], lw=1)
        ax.plot(pen.real, pen.imag, "o", color=COLS[j % len(COLS)], ms=4, zorder=4)
    for p, q in segs:
        p, q = W(p), W(q); ax.plot([p.real, q.real], [p.imag, q.imag], "-", color="#555", lw=1.6, zorder=3)
        ax.plot([p.real, q.real], [p.imag, q.imag], "o", ms=5, mfc="white", mec="#222", mew=1.0, zorder=4)   # (the pins)
    gs = [0, o2]; k = 5; nb = 3
    for j in range(D):         # (a dyad hung from the board: its pin there is a ground pin too)
        bi, bj = int(x[k]) % (nb + 1), int(x[k + 1]) % (nb + 1)
        if bi == nb: gs.append(complex(x[k + 2], x[k + 3]))
        if bj == nb: gs.append(complex(x[k + 4], x[k + 5]))
        k += 9; nb += 2
    for g in gs: g = W(g); ax.plot(g.real, g.imag, "s", color="#222", ms=6, zorder=5)
    ax.set_aspect("equal"); ax.axis("off")
if __name__ == "__main__":
    runs = sys.argv[1]; tol = float(sys.argv[2]) if len(sys.argv) > 2 else 0.04
    R = load(runs); cs = sorted(R)
    cols = 6; rows = (len(cs) + cols - 1) // cols
    fig, axs = plt.subplots(rows, cols, figsize=(3 * cols, 3.2 * rows))
    for ax in np.ravel(axs): ax.axis("off")
    for ax, c in zip(np.ravel(axs), cs):
        r, st, split = pick(R[c], tol); draw(ax, r, st)
        ax.set_title(f"{c}: {r['bars']} bars, {r['pens']} pens, {100 * max(r['h']):.1f}%", fontsize=10)
    fig.tight_layout(); fig.savefig(os.path.join(HERE, "fig-onecrank.png"), dpi=80)
    print("\n".join(f"{c}: " + ", ".join(f"{q[0]['bars']} bars {100*max(q[0]['h']):.1f}%" for q in R[c]) for c in cs))
    # the table for STUDY.md: per letter, the fewest bars within each tolerance, and the best found
    import json as _j
    S = _j.load(open(os.path.join(HERE, "searchbars.json")))
    print("\n| letter | pens | sloppy | ok | very good | best found | the search's bars (s / ok / vg) |\n|---|---|---|---|---|---|---|")
    for c in cs:
        cells = []
        for tl in (0.08, 0.04, 0.02):
            ok = [q for q in R[c] if max(q[0]["h"]) <= tl]
            cells.append(f"{min(q[0]['bars'] for q in ok)} bars" if ok else "—")
        b = min(R[c], key=lambda q: max(q[0]["h"]))
        print(f"| {c} | {b[0]['pens']} | " + " | ".join(cells) + f" | {100*max(b[0]['h']):.1f}% ({b[0]['bars']} bars) | {S[c][0]} / {S[c][1]} / {S[c][2]} |")
