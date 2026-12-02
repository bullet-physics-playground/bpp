"""famtable.py -- step 2's results (famfit/*.jsonl, from fitfam.py): every
shape against every family, the best error each reached; for each level,
which families draw which shapes within its tolerance; and a figure of the
best member for each shape (fig-famfit.png).

  python3 famtable.py        -> famtable.md, fig-famfit.png
"""
import os, glob, json, math, numpy as np
import families as FM, fitfam as FF
HERE = os.path.dirname(os.path.abspath(__file__))
LEVELS = [("sloppy", 0.08), ("ok", 0.04), ("very good", 0.02)]
BARS = {"arm": 2, "four-bar": 4, "Watt": 6, "Stephenson": 6, "Hoecken": 4}        # (links, the ground counted; Hoecken's: crank, rod, collar)

def load():
    R = {}
    for fn in glob.glob(os.path.join(HERE, "famfit", "*.jsonl")):
        for line in open(fn):
            r = json.loads(line); R[(r["shape"], r["family"])] = r
    return R

def feasible(r):
    return r["ok"] and r["span"] <= FF.MAXSPAN + 1e-6 and r["speed"] <= FF.MAXSPEED + 1e-6 and r["trans"] >= FF.TRANS - 1e-6 and r["long"] <= FF.LONGER + 0.15 + 1e-6

if __name__ == "__main__":
    R = load(); F = {f["label"]: f for f in FM.families()}
    shapes = [s for s in FF.SHAPES if any(k[0] == s for k in R)]
    fams = [f for f in F if any(k[1] == f for k in R)]
    out = ["# The shapes against the families (step 2)", "",
           f"Each cell: the best error reached, in % of the letter's height ({len(fams)} families, {len(shapes)} shapes;"
           " '--' not feasible within the limits).", ""]
    out.append("| family | bars | " + " | ".join(shapes) + " |"); out.append("|---|---|" + "---|" * len(shapes))
    for f in fams:
        cells = []
        for s in shapes:
            r = R.get((s, f)); cells.append("" if r is None else (f"{100 * r['h']:.2f}" if feasible(r) else "--"))
        out.append(f"| {f} | {BARS[F[f]['chain']]} | " + " | ".join(cells) + " |")
    out += ["", "## Within each level's tolerance", ""]
    for lev, tol in LEVELS:
        out.append(f"**{lev}** (within {100 * tol:.0f}%):"); out.append("")
        for s in shapes:
            ok = sorted((BARS[F[f]["chain"]], R[(s, f)]["h"], f) for f in fams if (s, f) in R and feasible(R[(s, f)]) and R[(s, f)]["h"] <= tol)
            out.append(f"- {s}: " + (", ".join(f"{f} ({100 * h:.2f}%)" for b, h, f in ok[:6]) + (f", and {len(ok) - 6} more" if len(ok) > 6 else "") if ok else "**none**"))
        out.append("")
    open(os.path.join(HERE, "famtable.md"), "w").write("\n".join(out).rstrip() + "\n")
    print("\n".join(out))
    # (the figure: each shape, its best member)
    import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    fig, axs = plt.subplots(2, int(math.ceil(len(shapes) / 2)), figsize=(3.2 * math.ceil(len(shapes) / 2), 7))
    for ax, s in zip(axs.flat, shapes):
        cand = [(R[(s, f)]["h"], f) for f in fams if (s, f) in R and feasible(R[(s, f)])]
        S = np.array(FF.SHAPES[s]); ax.plot(S[:, 0], S[:, 1], color="0.8", lw=5)
        if cand:
            h, f = min(cand); fam = FM.make(F[f], 120); X = np.array(R[(s, f)]["x"])[None]
            Js, Ps, ok = fam.trace(X); J = Js[0, 0]
            if F[f]["chain"] == "Hoecken":
                O, A, C = J; ax.plot(*np.c_[O, A], "-o", color="tab:orange", ms=3)
                u = (C - A) / np.hypot(*(C - A)); P0 = Ps[0, 0]; far = A + u * max(np.hypot(*(C - A)), np.hypot(*(P0 - A))) * 1.05
                ax.plot(*np.c_[A, far], color="tab:blue"); ax.plot(*C, "s", color="0.4", mfc="none")
            else:
                for k, l in enumerate(F[f]["links"]):
                    if len(l) < 2: continue
                    pts = np.array([J[j] for j in l] + ([J[l[0]]] if len(l) == 3 else []))
                    c = "0.4" if k == F[f]["ground"] else ("tab:orange" if k == F[f]["input"] else ("tab:blue" if k == F[f]["pen"] else "k"))
                    ax.plot(pts[:, 0], pts[:, 1], "-o", color=c, ms=2.5, lw=1.2)
            ax.plot(Ps[0, :, 0], Ps[0, :, 1], color="tab:red", lw=1)
            ax.set_title(f"{s}: {100 * h:.2f}%\n{f}", fontsize=7)
        else: ax.set_title(f"{s}: none feasible", fontsize=7)
        ax.set_aspect("equal"); ax.axis("off")
    for ax in axs.flat[len(shapes):]: ax.axis("off")
    plt.tight_layout(); plt.savefig(os.path.join(HERE, "fig-famfit.png"), dpi=100)
