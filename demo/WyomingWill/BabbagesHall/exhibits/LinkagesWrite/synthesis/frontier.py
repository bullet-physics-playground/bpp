"""frontier.py -- for a few letters, every way we have to draw them, as moving
parts against error (William, 2026-12-02): the useful ones form a frontier,
and two scores pick a point on it for each of the two levels.

The error is the SHAPE error (William: the eye judges a line's bend, not
where it sits): each pen's path against its strokes after the best move and
turn (no scaling); how far that move is, its placement. A drawing's error is
its worst pen's. Below FLOOR (half a millimetre on an 8 cm letter) nobody
sees it, so it counts as FLOOR.

  fewest linkages:  parts^2 x error      (halving the parts is worth four times the error)
  most exact:       parts x error^2      (halving the error is worth four times the parts)

Moving parts: a four-bar or Hoecken's slider 3, a six-bar 5, the arm 1; the
exhibit's linkages 3 + 2 a dyad.

The candidates: the exhibit's own picks at its three old levels (each crank
over its range, a closed stroke the whole turn); the one-crank study's
single linkages (its error by the old measure: an upper bound); and drawings
made of family pieces (famfit/): lines by Hoecken's slider (its error goes
with the line's length), arcs by the arm (exact), bowls, D and S by the
families fitted to them.

  python3 frontier.py D B E H S     -> frontier.md, fig-frontier.png
"""
import os, sys, json, glob, math, itertools, numpy as np
from scipy.optimize import minimize
import stacking2 as S2, letters as LT, families as FM, fitfam as FF
HERE = os.path.dirname(os.path.abspath(__file__))
FLOOR = 0.006
PARTS = {"arm": 1, "four-bar": 3, "Hoecken": 3, "Watt": 5, "Stephenson": 5}
LEV = ["sloppy", "ok", "very good"]
TU = json.load(open(os.path.join(HERE, "stacking_turns.json")))
FAMS = {f["label"]: f for f in FM.families()}

def segd(P, A, B): return FF.segdist(P, A, B)

def both(P, strokes):
    """the farther of: the path from the strokes, the strokes from the path"""
    e1 = max(segd(P, np.array(s[:-1]), np.array(s[1:])).min(-1).max() for s in [np.array(s, float) for s in strokes])
    Q = np.vstack([FF.Shape.__new__(FF.Shape) and _probe(s) for s in strokes])
    e2 = segd(Q, P[:-1], P[1:]).min(-1).max()
    return max(e1, e2)

def _probe(s):
    s = np.array(s, float); d = np.r_[0, np.cumsum(np.hypot(*np.diff(s, axis=0).T))]
    q = np.linspace(0, d[-1], max(20, int(d[-1] / 0.01))); return np.c_[np.interp(q, d, s[:, 0]), np.interp(q, d, s[:, 1])]

def pen_to_strokes(P, strokes):
    """the path's distance to the nearest of the strokes, and the strokes' to the path (the strokes as one set)"""
    A = np.vstack([np.array(s[:-1], float) for s in strokes]); B = np.vstack([np.array(s[1:], float) for s in strokes])
    e1 = segd(P, A, B).min(-1).max()
    Q = np.vstack([_probe(s) for s in strokes]); e2 = segd(Q, P[:-1], P[1:]).min(-1).max()
    return max(e1, e2)

def shape_error(P, strokes):
    """(shape, placement): the error after the best move and turn of the path; how far that moved it"""
    P = np.asarray(P, float); c = P.mean(0)
    def moved(v):
        th = v[2]; R = np.array([[math.cos(th), -math.sin(th)], [math.sin(th), math.cos(th)]])
        return (P - c) @ R.T + c + v[:2]
    f = lambda v: pen_to_strokes(moved(v), strokes)
    e0 = f(np.zeros(3)); best = minimize(f, np.zeros(3), method="Nelder-Mead", options=dict(xatol=1e-6, fatol=1e-7, maxiter=600))
    if best.fun >= e0: return e0, 0.0
    disp = np.hypot(*(moved(best.x) - P).T).max()
    return float(best.fun), float(disp)

def _loop(strokes):
    """do the strokes join end to end into one closed loop (every end shared by exactly two strokes)?"""
    from collections import Counter
    k = Counter()
    for st in strokes: k[tuple(np.round(st[0], 6))] += 1; k[tuple(np.round(st[-1], 6))] += 1
    return all(v == 2 for v in k.values())

def exhibit(c):
    """the exhibit's picks at its three levels: [(name, parts, [(shape, placement) a pen], pens' paths)]"""
    out = []
    for lv, L in enumerate(LEV):
        pens = []; parts = 0
        for li, z in enumerate(S2.A[c][L]):
            r = TU[c][lv][li]
            if r.get("skip"): continue
            pts, bd, vert, pb, pp, frame = S2.linkage(z); P = np.asarray(pts[pp])
            w = LT.walk(z["strokes"])                       # (a closed loop, though drawn as several strokes, as D's one pen: the whole turn)
            closed = all(np.hypot(*(np.array(s[0]) - np.array(s[-1]))) < 1e-6 for s in z["strokes"]) or \
                     (len(z["strokes"]) > 1 and np.hypot(*(np.array(w[0]) - np.array(w[len(w) // 2]))) > 1e-6 and _loop(z["strokes"]))
            n = S2.NT if closed else r["sweep"] + 1
            idx = [(r["start"] + k) % S2.NT for k in range(n)] + ([r["start"]] if closed else [])
            path = P[idx]; pens.append((shape_error(path, z["strokes"]), path, z["strokes"], dict(kind="exhibit", letter=c, level=lv, index=li))); parts += 3 + 2 * z["D"]
        out.append(dict(name=f"the exhibit, {L}", parts=parts, pens=pens))
    return out

def onecrank(c):
    """the one-crank study's single linkages (all pens on one crank): error by the old measure"""
    fn = glob.glob(f"/tmp/oc/s-{c}-*.txt")
    out = []
    for f in fn:
        for line in open(f):
            if not line.startswith("DRESULT"): continue
            r = json.loads(line[8:]); out.append(dict(name=f"one linkage, all pens on one crank ({r['bars']} bars)", parts=r["bars"] - 1,
                                                       pens=[((max(r["h"]), 0.0), None, None)], bound=True))
    return out

FIT = {}
def fits(shape):
    """the family fits of a shape: [(family label, chain, member x)]"""
    if shape not in FIT:
        fn = os.path.join(HERE, "famfit", shape.replace(" ", "_") + ".jsonl"); FIT[shape] = []
        if os.path.exists(fn):
            for line in open(fn):
                r = json.loads(line)
                if r["cost"] < 1: FIT[shape].append(r)
    return FIT[shape]

def piece_by_family(shape, r):
    """a fitted member drawn and judged by shape: (parts, (shape, placement), path, strokes)"""
    f = FAMS[r["family"]]; fam = FM.make(f, 480); Js, Ps, ok = fam.trace(np.array(r["x"])[None])
    path = Ps[0]; strokes = [FF.SHAPES[shape]]
    return PARTS[f["chain"]], shape_error(path, strokes), path, strokes, r["family"], dict(kind="fam", family=r["family"], x=r["x"])

def line_piece(a, b):
    """a line by Hoecken's slider, its error as the line's length (0.04% of it, the half-turn member: below the floor)"""
    L = math.hypot(b[0] - a[0], b[1] - a[1])
    ink = np.array(a, float) + np.linspace(0, 1, 60)[:, None] * (np.array(b, float) - np.array(a, float))      # (dense: a crossing in its middle is on its ink, as X's)
    return 3, (0.000378 * L, 0.0), ink, [[list(a), list(b)]], "Hoecken's slider (line)", dict(kind="line", a=list(map(float, a)), b=list(map(float, b)))

def watt_piece(a, b):
    """a line by Watt's linkage (pieces.py): its pen's real path, the level-1 lines (William, 2026-12-02)"""
    import pieces as PC
    sp = dict(kind="watt", a=list(map(float, a)), b=list(map(float, b))); f, x = PC.member(sp); P = PC.trace(f, x, 240)[1]
    return 3, (0.0, 0.0), P, [[list(a), list(b)]], "Watt's linkage (line)", sp

def arc_piece(pts):
    return 1, (0.0, 0.0), np.array(pts, float), [pts], "arm (arc)", dict(kind="arc", pts=[list(map(float, q)) for q in pts])

def combos(c):
    """drawings made of family pieces: [(name, [pieces])]"""
    Lt = LT.LETTERS[c]; D = []
    def best_of(shape, k=None):
        rs = fits(shape); return [piece_by_family(shape, r) for r in rs]
    if c == "H":
        D.append(("three Hoecken lines", [line_piece(s[0], s[-1]) for s in Lt]))
    if c == "E":
        lines = [line_piece(Lt[0][0], Lt[0][-1])] + [line_piece(s[0], s[-1]) for s in Lt[1:]]
        D.append(("four Hoecken lines", lines))
        for p in best_of("corner"):
            D.append((f"the corner by {p[4]}, two Hoecken lines", [p, line_piece(Lt[1][0], Lt[1][-1]), line_piece(Lt[2][0], Lt[2][-1])]))
    if c == "D":
        stem = line_piece(Lt[0][0], Lt[0][-1]); bowl = Lt[1]
        k = [i for i in range(1, len(bowl)) if abs(bowl[i][1] - 1) > 1e-6][0]      # (the top line ends where the arc begins)
        k2 = len(bowl) - 1
        D.append(("exact: stem, top, bottom lines (Hoecken), the half circle (arm)",
                  [stem, line_piece(bowl[0], bowl[k - 1]), arc_piece(bowl[k - 1:k2]), line_piece(bowl[k2 - 1], bowl[k2])]))
        for p in best_of("D bowl"): D.append((f"stem (Hoecken), the bowl by {p[4]}", [stem, p]))
        for p in best_of("D whole"): D.append((f"the whole D, one linkage: {p[4]}", [p]))
    if c == "B":
        stem = line_piece(Lt[0][0], Lt[0][-1])
        tops, bots = best_of("B top bowl"), best_of("B bottom bowl")
        for t in tops:
            for b in bots:
                if t[4] == b[4]: D.append((f"stem (Hoecken), both bowls by {t[4]}", [stem, t, b]))
        bt = sorted(tops, key=lambda p: p[1][0])[0]; bb = sorted(bots, key=lambda p: p[1][0])[0]
        D.append((f"stem, top bowl by {bt[4]}, bottom by {bb[4]}", [stem, bt, bb]))
        # (exact: stem; the top line, its half circle, the middle bar, the bottom half circle, the bottom line)
        top = Lt[1]; k1 = [i for i in range(1, len(top)) if abs(top[i][1] - 1) > 1e-6][0]
        D.append(("exact: stem, four lines (Hoecken), two half circles (arm)",
                  [stem, line_piece(top[0], top[k1 - 1]), arc_piece(top[k1 - 1:-1]), line_piece((0.0, 0.5), (0.4, 0.5)),
                   arc_piece(Lt[2][1:-1]), line_piece(Lt[2][-2], Lt[2][-1])]))
    if c == "S":
        hs, hb = best_of("S top half"), best_of("S bottom half")
        for t in hs:
            for b in hb:
                if t[4] == b[4]: D.append((f"two halves by {t[4]}", [t, b]))
        for p in best_of("S whole"): D.append((f"the whole S, one linkage: {p[4]}", [p]))
    return [dict(name=n, parts=sum(p[0] for p in ps), pens=[(p[1], p[2], p[3], p[5]) for p in ps]) for n, ps in D]

def score(d):
    e = max(max(p[0][0] for p in d["pens"]), FLOOR)
    return e, d["parts"] ** 2 * e, d["parts"] * e ** 2

if __name__ == "__main__":
    letters = sys.argv[1:] or list("DBEHS")
    md = ["# Frontiers: moving parts against shape error", "",
          f"Shape error: each pen after the best move and turn; a drawing's worst pen; below {100 * FLOOR:.1f}% counted as {100 * FLOOR:.1f}%.",
          "Fewest: parts^2 x error; most exact: parts x error^2. * on the frontier (nothing has fewer parts and less error).", ""]
    ALL = {}
    for c in letters:
        cands = exhibit(c) + onecrank(c) + combos(c)
        for d in cands:
            d["err"] = max(p[0][0] for p in d["pens"]); d["place"] = max(p[0][1] for p in d["pens"])
            d["e"], d["fewest"], d["exact"] = score(d)
        for d in cands:
            d["front"] = not any((o["parts"] <= d["parts"] and o["e"] < d["e"]) or (o["parts"] < d["parts"] and o["e"] <= d["e"]) for o in cands)
        pf = min(cands, key=lambda d: d["fewest"]); pe = min(cands, key=lambda d: d["exact"])
        ALL[c] = (cands, pf, pe)
        md += [f"## {c}", "", "| drawing | parts | shape error | placement | fewest | most exact |", "|---|---|---|---|---|---|"]
        for d in sorted(cands, key=lambda d: (d["parts"], d["err"])):
            tag = ("*" if d["front"] else "") + (" **fewest**" if d is pf else "") + (" **most exact**" if d is pe else "")
            md.append(f"| {d['name']}{' (old measure)' if d.get('bound') else ''} {tag} | {d['parts']} | {100 * d['err']:.2f}% | "
                      f"{80 * d['place']:.1f} mm | {d['fewest'] * 1e2:.1f} | {d['exact'] * 1e4:.2f} |")
        md.append("")
        print(c, "fewest:", pf["name"], pf["parts"], "parts", f"{100 * pf['err']:.2f}%", "| most exact:", pe["name"], pe["parts"], "parts", f"{100 * pe['err']:.2f}%", flush=True)
    open(os.path.join(HERE, "frontier.md"), "w").write("\n".join(md).rstrip() + "\n")
    # (the figure: each letter's frontier, and its two picks drawn)
    import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    fig, axs = plt.subplots(len(letters), 3, figsize=(13, 3.6 * len(letters)), gridspec_kw=dict(width_ratios=[1.6, 1, 1]))
    axs = np.atleast_2d(axs)
    for row, c in zip(axs, letters):
        cands, pf, pe = ALL[c]; ax = row[0]
        for d in cands:
            col = "tab:gray" if d["name"].startswith("the exhibit") else ("tab:purple" if d.get("bound") else "tab:blue")
            ax.plot(d["parts"], 100 * d["e"], "o", color=col, mfc=col if d["front"] else "none", ms=6)
        fr = sorted([d for d in cands if d["front"]], key=lambda d: d["parts"])
        ax.plot([d["parts"] for d in fr], [100 * d["e"] for d in fr], "-", color="0.6", lw=0.8, zorder=0)
        for d, lab in ((pf, "fewest"), (pe, "most exact")):
            ax.annotate(lab, (d["parts"], 100 * d["e"]), xytext=(6, 6), textcoords="offset points", fontsize=8, color="tab:red")
            ax.plot(d["parts"], 100 * d["e"], "o", color="tab:red", mfc="none", ms=11)
        ax.axhline(100 * FLOOR, color="0.8", lw=0.8, ls="--"); ax.set_yscale("log"); ax.set_xlabel("moving parts"); ax.set_ylabel("shape error, % of the height")
        ax.set_title(f"{c}: grey the exhibit's picks, blue the families' (filled: on the frontier), purple one-crank (old measure)", fontsize=8)
        for ax2, d, lab in ((row[1], pf, "fewest"), (row[2], pe, "most exact")):
            for s in LT.LETTERS[c]: S = np.array(s); ax2.plot(S[:, 0], S[:, 1], color="0.85", lw=6)
            for k, (e, path, st, *_) in enumerate(d["pens"]):
                if path is not None: ax2.plot(path[:, 0], path[:, 1], lw=1.4, color=plt.cm.tab10(k % 10))
            ax2.set_title(f"{lab}: {d['name']}\n{d['parts']} parts, {100 * d['err']:.2f}%", fontsize=7); ax2.set_aspect("equal"); ax2.axis("off")
    plt.tight_layout(); plt.savefig(os.path.join(HERE, "fig-frontier.png"), dpi=95)
