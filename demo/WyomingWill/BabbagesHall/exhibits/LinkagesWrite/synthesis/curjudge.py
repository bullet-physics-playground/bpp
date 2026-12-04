"""curjudge.py -- the cursive letters through the alphabet of linkages, step 3:
two levels chosen by the judge (William, 2026-12-03: "a similar analysis of
cursive"), as judge.py chooses them for the capitals.

A drawing of a letter is a cut through its tree of pieces (cursive_search.py:
strokes, their pieces between cusps, halvings), each piece drawn by one
linkage taking its turn. A piece's linkages (curfit.py): each family's fit
(Hoecken's slider, the four-bar, the arm; six-bars where SIX=1 added them),
Watt's linkage on a piece that looks straight, and the old exhibit's pen
(the old search's, out and back over a turn: cur2). The rules, the capitals':
  - curves within CURVE (7%) for the fewest linkages; the most exact, the
    least curve error (below FLOOR, 0.6%, all count as exact);
  - a piece that is a line (Hershey's own straight strokes, off its chord by
    at most STRAIGHT) bends at most BEND (1.2%) and sits within PLACE (2%);
  - seams: where two pens meet, at most 1% in a smooth run (a halving), 2% at
    a cusp (a corner);
  - the pen's speed even and Hoecken's pen clear of its collar (curfit's fits
    keep them; Watt's checked here); every linkage traced at 480 steps over
    its sweep and dropped if lost there (the fit looks at 48: five of
    Hoecken's crank pins passed within GAP of the collar between them).
  fewest linkages: the fewest pens that pass, then the fewest moving parts
                   (old exhibit's pens and Watt's lines allowed; Watt's at a tie)
  most exact:      the least error, then the fewest parts; families only

  python3 curjudge.py [a b ...]    -> curjudge.md, fig-curjudge.png, curjudge-picks.json
"""
import os, sys, json, math, glob, itertools, numpy as np
import fitfam as FF, families as FM, pieces as PC, curfit as CF
HERE = os.path.dirname(os.path.abspath(__file__))
CURVE, BEND, PLACE, FLOOR = 0.07, 0.012, 0.020, 0.006
SEAM_SMOOTH, SEAM_CUSP = 0.010, 0.020
STRAIGHT = 0.006                                     # (a piece this close to its chord is a line: the font's straight strokes)
WATTOK = 0.02                                        # (Watt's line offered on a piece within this of its chord)
OLDSPAN, OLDSPEED = 4.0, 20.0                        # (the old search's own limits, as cursive_pick.py)
FAMS = {f["label"]: f for f in FM.families()}
PARTS = {"arm": 1, "four-bar": 3, "Hoecken": 3, "Watt": 5, "Stephenson": 5}
COL = {"hoecken": "#2b6cb0", "watt": "#2e8b57", "arm": "#f1c40f", "fourbar": "#8e44ad", "sixbar": "#d35400",
       "eightbar": "#00838f", "tenbar": "#6d4c41"}  # (legend/families.lua's colours)


def chain_family(label):
    ch = FAMS[label]["chain"]
    return {"Hoecken": "hoecken", "arm": "arm", "four-bar": "fourbar"}.get(ch, "sixbar")


def two_way(ink, piece):
    """the exhibit's error: the farthest the pen is from the piece, or the piece from the pen"""
    P = np.asarray(piece, float); Q = np.asarray(ink, float)
    a = FF.segdist(Q, P[:-1], P[1:]).min(-1).max(); b = FF.segdist(P, Q[:-1], Q[1:]).min(-1).max()
    return float(max(a, b))


def chord_off(piece):
    P = np.asarray(piece, float); a, b = P[0], P[-1]
    if np.hypot(*(b - a)) < 1e-9: return 9.0                     # (a closed piece, the i's and j's dots: no chord, not a line)
    u = (b - a) / np.hypot(*(b - a)); n = np.array([-u[1], u[0]])
    return float(np.abs((P - a) @ n).max())


def bend(ink, piece):
    """a line's ink: how far it bends off its own best line, middle 80% (judge.py)"""
    P = np.asarray(piece, float); a, b = P[0], P[-1]; L = np.hypot(*(b - a)); u = (b - a) / L
    Q = np.asarray(ink, float); t = (Q - a) @ u; Q = Q[(t > 0.1 * L) & (t < 0.9 * L)]
    if len(Q) < 3: return 0.0
    cq = Q.mean(0); _, _, Vt = np.linalg.svd(Q - cq); nn = np.array([-Vt[0][1], Vt[0][0]]); r = (Q - cq) @ nn
    return float((r.max() - r.min()) / 2)


def old_path(r, z):
    import onecrank as OC, cursive_search  # noqa: F401  (its LetterProblem: measured in the l's height)
    P = OC.Problem([r["piece"]], z["D"]); sh, ch, tg = P.decode(np.array(z["x"]))
    bodies, ok, mu = OC.kinematics(sh, z["D"]); w = OC.fit(bodies, tg, ch)[4][0]
    w = np.r_[w, w[:1]]; return np.c_[w.real, w.imag]


def options(c):
    """{node id: [option]}: each a linkage that draws the piece, with its error, ends' gaps and ink"""
    nodes = CF.load(c); fits = {}
    fn = os.path.join(HERE, "curfit", c + ".jsonl")
    for r in (map(json.loads, open(fn)) if os.path.exists(fn) else []): fits.setdefault(r["id"], []).append(r)
    out = {}
    for nid, nd in nodes.items():
        piece = nd["piece"]; P0, P1 = np.array(piece[0]), np.array(piece[-1]); line = chord_off(piece) <= STRAIGHT
        ops = []
        def add(kind, fam, parts, ink, spec, **kw):
            ink = np.asarray(ink, float); h = two_way(ink, piece)
            gaps = (float(np.hypot(*(ink - P0).T).min()), float(np.hypot(*(ink - P1).T).min()))
            o = dict(kind=kind, fam=fam, parts=parts, h=h, gaps=gaps, ink=ink, spec=dict(spec, id=nid), line=line, **kw)
            o["bend"] = bend(ink, piece) if line else 0.0
            ops.append(o)
        for r in fits.get(nid, []):
            if not r["ok"] or r["cost"] - r["h"] > 1e-9: continue           # (a rule broken: its penalty in the cost)
            f = FAMS[r["family"]]; Js, Ps, ok = FM.make(f, 480).trace(np.array(r["x"])[None])
            if not ok[0]: continue                                            # (lost between the fit's samples: Hoecken's pin within GAP of its collar, 2026-12-03)
            add("fam", chain_family(r["family"]), PARTS[f["chain"]], Ps[0], dict(kind="fam", family=r["family"], x=r["x"]), label=r["family"])
        if chord_off(piece) <= WATTOK:
            sp = dict(kind="watt", a=list(piece[0]), b=list(piece[-1]))
            ev, _ = PC.physical(sp)
            if ev <= FF.EVEN:
                f, x = PC.member(sp); add("watt", "watt", 3, PC.trace(f, x, 240)[1], sp, label="Watt's linkage")
        for z in nd["sizes"]:
            if z["span"] > OLDSPAN or z["speed"] > OLDSPEED: continue
            fam = {0: "fourbar", 1: "sixbar", 2: "eightbar", 3: "tenbar"}[z["D"]]
            add("old", fam, z["bars"] - 1, old_path(nd, z), dict(kind="old", D=z["D"], x=z["x"]), label=f"the old exhibit's {z['bars']}-bar")
        out[nid] = ops
    return nodes, out


def kids(nodes, nid):
    pre = nid + "."; return sorted((k for k in nodes if k.startswith(pre) and "." not in k[len(pre):]), key=lambda k: [int(q) if q.isdigit() else q for q in k[len(pre):].split(".")])


def cuts(nodes, nid):
    """every cut through the node's subtree: lists of node ids, in drawing order, and what joins them ('cusp' or 'smooth')"""
    out = [([nid], [])]
    ks = kids(nodes, nid)
    if ks:
        join = "cusp" if ks[0][len(nid) + 1:].startswith("c") else "smooth"
        for combo in itertools.product(*[cuts(nodes, k) for k in ks]):
            ids = [i for q in combo for i in q[0]]; js = []
            for n, q in enumerate(combo):
                js += q[1]
                if n < len(combo) - 1: js.append(join)
            out.append((ids, js))
    return out


def best_chain(ids, joins, ops, ok, key):
    """the best option for each piece of a cut, the seams between them kept: a chain DP; None if none passes"""
    best = {}
    for k, nid in enumerate(ids):
        nb = {}
        for i, o in enumerate(ops[nid]):
            if not ok(o): continue
            if k == 0: cand = [((o,), key((o,)))]
            else:
                lim = SEAM_CUSP if joins[k - 1] == "cusp" else SEAM_SMOOTH
                cand = [(ch + (o,), key(ch + (o,))) for ch, _ in best.values() if max(ch[-1]["gaps"][1], o["gaps"][0]) <= lim + 1e-9]
            if cand: nb[i] = min(cand, key=lambda t: t[1])
        best = nb
        if not best: return None
    return min(best.values(), key=lambda t: t[1])[0]


def passes_line(o): return (not o["line"]) or (o["bend"] <= BEND + 1e-9 and o["h"] <= PLACE + 1e-9)


def judge(c):
    nodes, ops = options(c)
    roots = sorted((k for k in nodes if "." not in k), key=lambda k: int(k[1:]))
    def level(ok, key_piece, key_total):
        chosen = []
        for r in roots:
            best = None
            for ids, js in cuts(nodes, r):
                ch = best_chain(ids, js, ops, ok, key_piece)
                if ch and (best is None or key_total(ch) < key_total(best)): best = ch
            if best is None: return None
            chosen += list(best)
        return chosen
    # level 1: the fewest pens, then parts; Watt's at a tie; then the least error
    k1 = lambda ch: (len(ch), sum(o["parts"] for o in ch), -sum(o["kind"] == "watt" for o in ch), max(o["h"] for o in ch))
    fewest = level(lambda o: o["h"] <= CURVE and passes_line(o), k1, k1)
    # level 2: families only; the least error (floored), then parts, then pens
    k2 = lambda ch: (max(round(max(o["h"] for o in ch), 3), FLOOR), sum(o["parts"] for o in ch), len(ch))
    exact = level(lambda o: o["kind"] == "fam" and passes_line(o), k2, k2)
    # the whole letter by one linkage, one stroke, passing or not (William: its elegance)
    one = None
    if len(roots) == 1:
        cand = [o for o in ops[roots[0]] if o["kind"] == "fam" or o["kind"] == "old"]
        if cand: one = [min(cand, key=lambda o: (o["h"], o["parts"]))]
    return nodes, ops, fewest, exact, one


def describe(ch):
    from collections import Counter
    n = Counter((o["label"] if o["kind"] != "fam" else o["label"].split(":")[0]) for o in ch)
    return ", ".join(f"{k} x{v}" if v > 1 else k for k, v in n.most_common())


if __name__ == "__main__":
    letters = sys.argv[1:] or sorted(os.path.basename(f)[:-6] for f in glob.glob(os.path.join(HERE, "cur2", "*.jsonl")))
    RES = {}
    for c in letters:
        RES[c] = judge(c)
        _, _, f1, f2, one = RES[c]
        say = lambda ch: f"{len(ch)} pens, {sum(o['parts'] for o in ch)} parts, {100 * max(o['h'] for o in ch):.2f}% ({describe(ch)})" if ch else "none passes"
        print(f"{c}: fewest {say(f1)} | most exact {say(f2)} | one linkage {say(one) if one else '-'}", flush=True)
    # (the old exhibit's cursive, for comparison: cursive.json from cursive_pick.py)
    oldp = json.load(open(os.path.join(HERE, "cursive.json"))) if os.path.exists(os.path.join(HERE, "cursive.json")) else {}
    md = ["# The cursive letters judged (the alphabet of linkages' way)", "",
          f"Each piece of a letter's tree (strokes, pieces between cusps, halvings) drawn by one linkage, taking turns. "
          f"Curves within {100 * CURVE:.0f}% for the fewest linkages; lines (the font's straight strokes) bend <= {100 * BEND:.1f}% and sit within {100 * PLACE:.0f}%; "
          f"seams <= {100 * SEAM_SMOOTH:.0f}% in a smooth run, {100 * SEAM_CUSP:.0f}% at a cusp. Most exact: least error (below {100 * FLOOR:.1f}% counts as exact), then fewest parts, families only. "
          "% of the l's height (a cursive l as tall as a capital). The old exhibit's cursive (cursive_pick.py) for comparison.", "",
          "| letter | fewest: pens, parts, worst | its linkages | most exact: pens, parts, error | its linkages | one linkage | old exhibit, sloppy / very good |",
          "|---|---|---|---|---|---|---|"]
    tot = dict(p1=0, q1=0, p2=0, q2=0, o1=0, ob1=0, o3=0, ob3=0)
    for c in letters:
        _, _, f1, f2, one = RES[c]
        cell = lambda ch: f"{len(ch)}, {sum(o['parts'] for o in ch)}, {100 * max(o['h'] for o in ch):.2f}%" if ch else "none"
        op = oldp.get(c, {}); s, v = op.get("sloppy"), op.get("very good")
        ocell = (f"{len(s)} pens {sum(q['bars'] for q in s)} bars" if s else "--") + " / " + (f"{len(v)} pens {sum(q['bars'] for q in v)} bars" if v else "--")
        onecell = (f"{100 * one[0]['h']:.1f}% ({one[0]['label'].split(':')[0]})" + ("" if one[0]["h"] <= CURVE else ", fails")) if one else "-"
        md.append(f"| {c} | {cell(f1)} | {describe(f1) if f1 else ''} | {cell(f2)} | {describe(f2) if f2 else ''} | {onecell} | {ocell} |")
        if f1: tot["p1"] += len(f1); tot["q1"] += sum(o["parts"] for o in f1)
        if f2: tot["p2"] += len(f2); tot["q2"] += sum(o["parts"] for o in f2)
        if s: tot["o1"] += len(s); tot["ob1"] += sum(q["bars"] for q in s)
        if v: tot["o3"] += len(v); tot["ob3"] += sum(q["bars"] for q in v)
    md.append(f"| **all** | **{tot['p1']} pens, {tot['q1']} parts** | | **{tot['p2']} pens, {tot['q2']} parts** | | | {tot['o1']} pens {tot['ob1']} bars / {tot['o3']} pens {tot['ob3']} bars |")
    from collections import Counter
    for lab, k in (("fewest", 2), ("most exact", 3)):
        cnt = Counter(o["fam"] + ("-old" if o["kind"] == "old" else "") for c in letters if RES[c][k] for o in RES[c][k])
        md += ["", f"Linkages at {lab}, by family: " + ", ".join(f"{a} {b}" for a, b in cnt.most_common()) + "."]
    open(os.path.join(HERE, "curjudge.md"), "w").write("\n".join(md) + "\n")
    picks = {}
    for c in letters:
        _, _, f1, f2, one = RES[c]
        pk = lambda ch: ch and dict(pens=len(ch), parts=sum(o["parts"] for o in ch), error=max(o["h"] for o in ch),
                                    specs=[dict(o["spec"], family_key=o["fam"], old=(o["kind"] == "old"), h=o["h"]) for o in ch])
        picks[c] = dict(fewest=pk(f1), exact=pk(f2), one=pk(one))
    json.dump(picks, open(os.path.join(HERE, "curjudge-picks.json"), "w"), indent=1)
    import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    cols = 3; rows = -(-len(letters) // cols)
    fig, axs = plt.subplots(rows, 3 * cols, figsize=(5.2 * 3 * cols, 4.4 * rows)); axs = np.atleast_2d(axs)
    for ax in axs.flat: ax.axis("off")
    for n, c in enumerate(letters):
        nodes, _, f1, f2, one = RES[c]; r, k = divmod(n, cols)
        for j, (ch, lab) in enumerate(((f1, "fewest"), (f2, "most exact"), (one, "one linkage"))):
            ax = axs[r, 3 * k + j]
            for nid in nodes:
                if "." not in nid: S = np.array(nodes[nid]["piece"]); ax.plot(S[:, 0], S[:, 1], color="0.85", lw=7, solid_capstyle="round")
            if j == 0: ax.text(-0.05, 1.05, c, fontsize=34, weight="bold", va="top", transform=ax.transAxes)
            if not ch: ax.set_title(f"{lab}\nnone" if lab != "one linkage" else "", fontsize=15, loc="right");
            else:
                for o in ch:
                    ax.plot(o["ink"][:, 0], o["ink"][:, 1], color=COL[o["fam"]], lw=1.8, ls="--" if o["kind"] == "old" else "-")
                    p = np.array(nodes[o["spec"]["id"]]["piece"]); ax.plot(*p[0], "k.", ms=4)
                bad = max(o["h"] for o in ch) > CURVE
                ax.set_title(f"{lab}\n{len(ch)} linkage{'s' if len(ch) > 1 else ''}, {sum(o['parts'] for o in ch)} parts, {100 * max(o['h'] for o in ch):.1f}%",
                             fontsize=15, loc="right", color="firebrick" if bad else "black")
            ax.set_aspect("equal"); ax.set_xlim(-0.25, 1.25); ax.set_ylim(-0.65, 1.1)
    from matplotlib.lines import Line2D
    hand = [Line2D([], [], color=v, lw=3, label=k) for k, v in (("Hoecken's slider", COL["hoecken"]), ("Watt's linkage", COL["watt"]), ("the arm", COL["arm"]),
            ("four-bar", COL["fourbar"]), ("six-bar", COL["sixbar"]), ("eight-bar", COL["eightbar"]), ("ten-bar", COL["tenbar"]))] + [Line2D([], [], color="0.3", ls="--", lw=2, label="the old exhibit's (dashed)")]
    fig.legend(handles=hand, loc="lower center", ncol=8, fontsize=16, frameon=False)
    plt.tight_layout(rect=(0, 0.02, 1, 1)); plt.savefig(os.path.join(HERE, "fig-curjudge.png"), dpi=50)
