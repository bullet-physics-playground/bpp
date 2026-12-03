"""judge.py -- a drawing of a letter judged as the eye judges it (William,
2026-12-02), and the two levels chosen by it, for a few letters.

What the eye picks up:
  1. straight lines look straight: each line's ink bends no more than BEND
     from its own best straight line;
  2. lines sit where they belong (a crossbar centred: H, E, A, F): each
     line's ink within PLACE of the true line;
  3. joins are seamless: at every junction and every stroke's end the ink
     reaches the point and does not run past it, within JOIN;
  4. symmetric parts are copies (the S's halves, a turn apart; equal lines):
     by construction, the same linkage turned or mirrored;
  5. curves may be inexact, as people draw them: a curve's ink within CURVE
     for the fewest linkages; the most exact, the least curve error.
The ink is judged where it lies on the letter (no moving it to fit). The
letter's parts come from letters.py: its straight runs are its lines, its
runs of short steps its curves, their ends its junctions.

  fewest linkages: the fewest linkages that pass, then the fewest moving parts, curves within CURVE
  most exact:      the least curve error that passes, then the fewest parts

  python3 judge.py D B E H S     -> judge.md, fig-judge.png
"""
import os, sys, math, numpy as np
import json
import frontier as FR, letters as LT, fitfam as FF, pieces as PC
PHYS = {}
HERE = os.path.dirname(os.path.abspath(__file__))
BEND, PLACE, CURVE = 0.012, 0.020, 0.07              # (William's judgments, 2026-12-02: H-a passes at 1.0, H-b fails at 1.5; D-a passes, its curve 6.9 with its bowl's top)
FLOOR = 0.006                                         # (below this nobody sees it: half a millimetre on 8 cm)
SEAM_SMOOTH, SEAM_CORNER = 0.010, 0.020               # (a break where separate pens meet: in a smooth run it shows (B-c's 1.8 fails), at a corner or T less (E-b's 1.6 passes))
NEAR = 0.06                # (a junction's neighbourhood, for its join)

def parts_of(c):
    """the letter's lines [(a, b)], curves [polyline] and junctions [point]"""
    lines, curves, ends = [], [], []
    for s in LT.LETTERS[c]:
        s = [tuple(map(float, q)) for q in s]; cur = []
        for a, b in zip(s[:-1], s[1:]):
            if math.hypot(b[0] - a[0], b[1] - a[1]) > 0.1:           # (a long step: a line; curves step <= 0.065, lines >= 0.15)
                if len(cur) > 1: curves.append(cur)
                cur = []; lines.append((a, b))
            else:
                if not cur: cur = [a]
                cur.append(b)
        if len(cur) > 1: curves.append(cur)
    for a, b in lines: ends += [a, b]
    for cv in curves: ends += [cv[0], cv[-1]]
    J = []
    for p in ends:
        if all(math.hypot(p[0] - q[0], p[1] - q[1]) > 1e-6 for q in J): J.append(p)
    # (consecutive collinear lines, as E's stem in two halves: one line, for straightness)
    merged = True
    while merged:
        merged = False
        for i, (a, b) in enumerate(lines):
            for k, (c2, d) in enumerate(lines):
                if k <= i: continue
                if max(math.hypot(b[0] - c2[0], b[1] - c2[1]), 0) < 1e-6:
                    u = np.subtract(b, a); w = np.subtract(d, c2)
                    if abs(u[0] * w[1] - u[1] * w[0]) < math.sin(math.radians(3)) * np.hypot(*u) * np.hypot(*w) and np.dot(u, w) > 0:   # (within 3 degrees: Q's tail, kinked 2)
                        lines[i] = (a, d); del lines[k]; merged = True; break
            if merged: break
    return lines, curves, J

def junctions(c):
    """each junction: its point, the parts meeting there [('line'|'curve', k)], and whether the run through it is smooth"""
    lines, curves, J = parts_of(c)
    def dirs_at(p):
        out = []
        for k, (a, b) in enumerate(lines):
            for e, o in ((a, b), (b, a)):
                if math.hypot(e[0] - p[0], e[1] - p[1]) < 1e-6: out.append((("line", k), np.subtract(o, e) / math.hypot(*np.subtract(o, e))))
            # (a T: the junction in the middle of a line)
            u = np.subtract(b, a); L = math.hypot(*u); t = np.dot(np.subtract(p, a), u) / L ** 2
            w = np.subtract(p, a)
            if 1e-6 < t < 1 - 1e-6 and abs(u[0] * w[1] - u[1] * w[0]) / L < 1e-6:
                out += [(("line", k), u / L), (("line", k), -u / L)]
        for k, cv in enumerate(curves):
            for e, o in ((cv[0], cv[1]), (cv[-1], cv[-2])):
                if math.hypot(e[0] - p[0], e[1] - p[1]) < 1e-6: out.append((("curve", k), np.subtract(o, e) / math.hypot(*np.subtract(o, e))))
        return out
    res = []
    for p in J:
        d = dirs_at(p)
        smooth = len(d) == 2 and np.dot(d[0][1], d[1][1]) < -math.cos(math.radians(15))     # (two parts, going on straight through)
        res.append(dict(p=p, parts=[x[0] for x in d], smooth=smooth))
    return lines, curves, res

def judge(c, ink):
    """ink: the pens' paths (letter units). -> the rules' numbers, and the rules it fails (but CURVE)"""
    lines, curves, Jn = junctions(c)
    # (a line that runs smoothly into a curve is part of that curve: the bowl's top and bottom)
    bowl = set()
    for j in Jn:
        if j["smooth"] and any(t == "curve" for t, k in j["parts"]):
            for t, k in j["parts"]:
                if t == "line": bowl.add(k)
    grown = True
    while grown:                                 # (and a line running smoothly on from such a line, as B's middle bar)
        grown = False
        for j in Jn:
            if j["smooth"] and any(t == "line" and k in bowl for t, k in j["parts"]):
                for t, k in j["parts"]:
                    if t == "line" and k not in bowl: bowl.add(k); grown = True
    pens = [np.asarray(p, float) for p in ink if p is not None]
    P = np.vstack(pens); who = np.concatenate([np.full(len(p), i) for i, p in enumerate(pens)])
    segs = [(np.array([a]), np.array([b])) for a, b in lines] + [(np.array(cv[:-1]), np.array(cv[1:])) for cv in curves]
    D = np.stack([FR.segd(P, A, B).min(-1) for A, B in segs], 1); own = D.argmin(1)
    out = dict(bend=0.0, place=0.0, join=0.0, curve=0.0, cover=0.0)
    for k, (a, b) in enumerate(lines):
        mine = own == k
        if k in bowl:
            if mine.any(): out["curve"] = max(out["curve"], D[mine, k].max())
            continue
        a, b = np.array(a), np.array(b); u = (b - a) / np.hypot(*(b - a)); n = np.array([-u[1], u[0]])
        Q = P[mine]; t = (Q - a) @ u; L = np.hypot(*(b - a)); Q = Q[(t > 0.1 * L) & (t < 0.9 * L)]
        if len(Q) > 2:
            cq = Q.mean(0); _, _, Vt = np.linalg.svd(Q - cq); nn = np.array([-Vt[0][1], Vt[0][0]]); r = (Q - cq) @ nn
            out["bend"] = max(out["bend"], (r.max() - r.min()) / 2); out["place"] = max(out["place"], np.abs((Q - a) @ n).max())
    for k in range(len(curves)):
        mine = own == len(lines) + k
        if mine.any(): out["curve"] = max(out["curve"], D[mine, len(lines) + k].max())
    seam_fail = 0.0
    for j in Jn:
        p = np.array(j["p"]); d = np.hypot(*(P - p).T); gap = d.min()
        # (drawn through by one pen: that pen's ink is on every part meeting here, near the junction)
        near = d < NEAR; through = False
        for i in range(len(pens)):
            sel = near & (who == i)
            if not sel.any(): continue
            hit = {own[q] for q in np.where(sel)[0]}
            ids = {k if t == "line" else len(lines) + k for t, k in j["parts"]}
            if ids and ids <= hit: through = True
        if through:
            out["curve"] = max(out["curve"], gap)             # (one pen rounding the junction: judged as curve)
        else:
            lim = SEAM_SMOOTH if j["smooth"] else SEAM_CORNER
            out["join"] = max(out["join"], gap); seam_fail = max(seam_fail, gap - lim)
    Lp = np.vstack([FR._probe([list(a), list(b)]) for a, b in lines] + [FR._probe(cv) for cv in curves])
    out["cover"] = FR.segd(Lp, P[:-1], P[1:]).min(-1).max() if len(P) > 1 else 9
    fails = [k for k, lim in (("bend", BEND), ("place", PLACE)) if out[k] > lim + 1e-9]
    if seam_fail > 1e-9: fails.append("join")
    if out["cover"] > max(PLACE, out["curve"]) + 0.01: fails.append("cover")
    out["fails"] = fails
    return out

def symmetric_S(cands):
    """the S's halves as copies: the top half's linkage, and the same turned half a turn about the S's centre"""
    import families as FM
    out = []
    for r in FR.fits("S top half"):
        f = FR.FAMS[r["family"]]; fam = FM.make(f, 120); path = fam.trace(np.array(r["x"])[None])[1][0]
        c0 = np.array([0.32, 0.5]); turned = 2 * c0 - path                     # (the half a turn: point symmetry)
        sp = dict(kind="fam", family=r["family"], x=r["x"])
        out.append(dict(name=f"two halves, one linkage turned: {r['family']}", parts=2 * FR.PARTS[f["chain"]], ink=[path, turned], sym=True,
                        specs=[sp, dict(sp, turned=c0.tolist())]))
    return out

# (all 26, 2026-12-02: each letter's curves by the shapes fitted to them, and the letter whole by one linkage where it is one stroke)
CURVESHAPES = {"B": ["B top bowl", "B bottom bowl"], "C": ["C"], "D": ["D bowl"], "G": ["G"], "O": ["ellipse"],
               "P": ["R bowl"], "Q": ["ellipse"], "R": ["R bowl"], "U": ["U"]}
WHOLE = {"C": "C", "O": "ellipse", "D": "D whole", "S": "S whole", "J": "J whole", "U": "U whole", "L": "corner",
         "V": "V whole", "N": "N whole", "Z": "Z whole", "M": "M whole", "W": "W whole"}

def _covers(shape, a, b):
    """is the line a-b an edge of the fitted shape (so drawn by its linkage)?"""
    S = np.array(FF.SHAPES[shape], float)
    ia = np.where(np.hypot(*(S - a).T) < 1e-6)[0]; ib = np.where(np.hypot(*(S - b).T) < 1e-6)[0]
    return any(abs(i - k) == 1 for i in ia for k in ib)

def snap(a, b, inks):
    """a line whose end lies near a fitted curve's ink ends on that ink (William: R's leg poked past its bowl's sagging bottom)"""
    a, b = np.array(a, float), np.array(b, float); out = [a, b]
    for k, (e, o) in enumerate(((a, b), (b, a))):
        for P in inks:
            d = FR.segd(e[None], P[:-1], P[1:]).min()
            if 1e-6 < d < 0.03:
                t = np.linspace(0.85, 1.15, 601); Q = o + t[:, None] * (e - o)
                out[k] = Q[FR.segd(Q, P[:-1], P[1:]).min(-1).argmin()]
    return tuple(out[0]), tuple(out[1])

def reuse(c):
    """William, 2026-12-02: a linkage used again, as it is, turned or mirrored: the V's (or its like) for A, M, N, W, Y, Z; the L's for F"""
    out = []
    def pack(name, ps): out.append(dict(name=name, parts=sum(p[0] for p in ps), ink=[p[2] for p in ps], sym=True, specs=[p[5] for p in ps]))
    def copy(p, **mv):
        sp = dict(p[5], **mv); return (p[0], p[1], PC.move_pts(p[2], sp), p[3], p[4], sp)
    L = lambda a, b: FR.line_piece(a, b)
    fam = lambda sh: [FR.piece_by_family(sh, r) for r in FR.fits(sh)]
    if c == "A":
        for p in fam("V whole"): pack(f"the V's {p[4]} turned, a Hoecken bar", [copy(p, turned=[0.35, 0.5]), L((0.122, 0.35), (0.578, 0.35))])
    if c == "M":
        for p in fam("M half"): pack(f"a half by {p[4]}, its mirror", [p, copy(p, mirror_x=0.4)])
        for p in fam("M V"): pack(f"two Hoecken stems, the V by {p[4]}", [L((0.0, 0.0), (0.0, 1.0)), p, L((0.8, 1.0), (0.8, 0.0))])
    if c == "N":
        for p in fam("N V"): pack(f"stem and diagonal by {p[4]}, a Hoecken stem", [p, L((0.7, 0.0), (0.7, 1.0))])
    if c == "W":
        for p in fam("W V"): pack(f"a half by {p[4]}, its mirror", [p, copy(p, mirror_x=0.45)])
    if c == "Y":
        for p in fam("Y V"): pack(f"the V by {p[4]}, a Hoecken stem", [p, L((0.35, 0.5), (0.35, 0.0))])
    if c == "Z":
        for p in fam("Z corner"): pack(f"top and diagonal by {p[4]}, a Hoecken bar", [p, L((0.0, 0.0), (0.7, 0.0))])
    if c == "F":
        d = FR.exhibit("L")[2]; P = d["pens"][0]; sp = dict(P[3], mirror_y=0.5)
        out.append(dict(name="the L's linkage turned over, a Hoecken bar", parts=d["parts"] + 3, sym=True,
                        ink=[PC.move_pts(P[1], sp), FR.line_piece((0.0, 0.5), (0.45, 0.5))[2]], specs=[sp, FR.line_piece((0.0, 0.5), (0.45, 0.5))[5]]))
    return out

def general(c):
    """Hoecken lines; curves by arms (when circular) or by each family's fits; the whole letter by one linkage"""
    lines, curves, _ = parts_of(c); out = []
    for i in range(len(lines)):                       # (overlapping collinear lines, as B's middle bars, drawn once: their union)
        for k in range(i + 1, len(lines)):
            if lines[i] is None or lines[k] is None: continue
            a, b = map(np.array, lines[i]); c2, d = map(np.array, lines[k]); u = (b - a) / np.hypot(*(b - a))
            off = lambda q: abs(u[0] * (q - a)[1] - u[1] * (q - a)[0])
            if off(c2) < 1e-6 and off(d) < 1e-6:
                t = sorted([0, (b - a) @ u, (c2 - a) @ u, (d - a) @ u]); s1, s2 = sorted([(c2 - a) @ u, (d - a) @ u])
                if s1 < (b - a) @ u - 1e-6 and s2 > 1e-6:
                    lines[i] = (tuple(a + t[0] * u), tuple(a + t[-1] * u)); lines[k] = None
    lines = [l for l in lines if l is not None]
    def pack(name, ps): out.append(dict(name=name, parts=sum(p[0] for p in ps), ink=[p[2] for p in ps], sym=True, specs=[p[5] for p in ps]))
    def circular(cv):
        P = np.array(cv); A = np.c_[2 * P, np.ones(len(P))]; x = np.linalg.lstsq(A, (P ** 2).sum(1), rcond=None)[0]
        return np.abs(np.hypot(*(P - x[:2]).T) - math.sqrt(x[2] + x[:2] @ x[:2])).max() < 1e-3
    hl = lambda ls: [FR.line_piece(a, b) for a, b in ls]
    if not curves: pack(f"{len(lines)} Hoecken lines", hl(lines))
    elif all(circular(cv) for cv in curves):
        pack(f"{len(lines)} Hoecken lines, {len(curves)} arms", hl(lines) + [FR.arc_piece([list(q) for q in cv]) for cv in curves])
    shapes = CURVESHAPES.get(c, [])
    if shapes:
        per = {sh: {r["family"]: r for r in FR.fits(sh)} for sh in shapes}
        fams = set.intersection(*[set(p) for p in per.values()]) if all(per.values()) else set()
        rest = lambda: [(a, b) for a, b in lines if not any(_covers(sh, np.array(a), np.array(b)) for sh in shapes)]
        for f in sorted(fams):
            cps = [FR.piece_by_family(sh, per[sh][f]) for sh in shapes]
            ls = [snap(a, b, [p[2] for p in cps]) for a, b in rest()]
            pack(f"{len(ls)} Hoecken lines, curves by {f}", hl(ls) + cps)
    if c in WHOLE:
        for r in FR.fits(WHOLE[c]):
            p = FR.piece_by_family(WHOLE[c], r); out.append(dict(name=f"the whole {c}, one linkage: {r['family']}", parts=p[0], ink=[p[2]], sym=True, whole=True, specs=[p[5]]))
    return out

def candidates(c):
    out = []
    for d in FR.exhibit(c): out.append(dict(name=d["name"], parts=d["parts"], ink=[p[1] for p in d["pens"]], sym=False, specs=[p[3] for p in d["pens"]]))
    out += [d for d in general(c) if not (c == "S" and not d.get("whole"))]
    for d in (FR.combos(c) if c in "BE" else []):                            # (the hand-made mixes: B's bowls by two families, E's corner)
        if d["name"].startswith(("stem, top bowl by", "the corner by")):
            out.append(dict(name=d["name"], parts=d["parts"], ink=[p[1] for p in d["pens"]], sym=True, specs=[p[3] for p in d["pens"]]))
    if c == "S": out += symmetric_S(out)
    out += reuse(c)
    for d in list(out):                        # (William, 2026-12-02: level 1's lines by Watt's linkage, for contrast: each drawing with Hoecken lines, its twin)
        if any(sp["kind"] == "line" for sp in d.get("specs", [])):
            ps = [FR.watt_piece(sp["a"], sp["b"]) if sp["kind"] == "line" else None for sp in d["specs"]]
            out.append(dict(d, name=d["name"].replace("Hoecken lines", "Watt's lines").replace("Hoecken bar", "Watt's bar").replace("Hoecken stem", "Watt's stem"),
                            ink=[p[2] if p else q for p, q in zip(ps, d["ink"])], specs=[p[5] if p else q for p, q in zip(ps, d["specs"])], watt=True))
    for d in out:                              # (what the build needs: the pen's speed even, Hoecken's pen clear of its collar)
        d["phys"] = []
        for sp in d.get("specs", []):
            if sp["kind"] in ("fam", "line", "watt"):
                ev, col = PHYS.setdefault(json.dumps(sp, sort_keys=True), PC.physical(sp))
                if ev > FF.EVEN: d["phys"].append("pen bursts")
                if col > 0.002: d["phys"].append("pen in the collar's way")      # (more than 0.16 mm into the margin)
    return out

if __name__ == "__main__":
    letters = sys.argv[1:] or list("DBEHS")
    md = ["# Drawings judged as the eye judges them", "",
          f"Lines bend <= {100 * BEND:.1f}%, placed <= {100 * PLACE:.1f}%; seams <= {100 * SEAM_SMOOTH:.0f}% in a smooth run, {100 * SEAM_CORNER:.0f}% at a corner (one pen through a junction: as curve); symmetric parts copies; "
          f"curves <= {100 * CURVE:.0f}% for the fewest linkages. (% of the letter's height; 0.6% is half a millimetre on 8 cm.)", ""]
    RES = {}
    for c in letters:
        cands = candidates(c)
        for d in cands: d.update(judge(c, d["ink"])); d["fails"] = d["fails"] + sorted(set(d["phys"]))
        ok = [d for d in cands if not d["fails"]]
        fewest = min([d for d in ok if d["curve"] <= CURVE], key=lambda d: (len(d["ink"]), d["parts"], not d.get("watt"), d["curve"]), default=None)     # (William: fewest linkages, then fewest parts: one linkage, one go)
        exact = min([d for d in ok if not d.get("watt")], key=lambda d: (max(round(d["curve"], 3), FLOOR), d["parts"]), default=None)    # (level 2: Hoecken's lines)
        # (William: the letter whole, one linkage, one stroke: the best there is, passing or not; worst rule overshoot first)
        over = lambda d: max(d["bend"] / BEND, d["place"] / PLACE, d["curve"] / CURVE, d["join"] / SEAM_CORNER, 1.0 if not d["fails"] else 1.01)
        one = min([d for d in cands if len(d["ink"]) == 1], key=lambda d: (over(d), d["parts"], d["curve"]) if d["fails"] or d["curve"] > CURVE else (0, d["parts"], d["curve"]), default=None)
        RES[c] = (cands, fewest, exact, one)
        md += [f"## {c}", "", "| drawing | parts | line bend | line place | joins | curves | passes |", "|---|---|---|---|---|---|---|"]
        for d in sorted(cands, key=lambda d: (bool(d["fails"]), d["parts"], d["curve"])):
            tag = (" **fewest**" if d is fewest else "") + (" **most exact**" if d is exact else "") + (" **one linkage**" if d is one else "")
            md.append(f"| {d['name']}{tag} | {d['parts']} | {100 * d['bend']:.2f}% | {100 * d['place']:.2f}% | {100 * d['join']:.2f}% | "
                      f"{100 * d['curve']:.2f}% | {'yes' if not d['fails'] else 'no: ' + ', '.join(d['fails'])} |")
        md.append("")
        say = lambda d: f"{d['name']} ({d['parts']} parts, curves {100 * d['curve']:.2f}%)" if d else "none passes"
        say1 = lambda d: (say(d) + ("" if not d["fails"] else " fails " + ",".join(d["fails"]))) if d else "none"
        print(f"{c}: fewest {say(fewest)} | most exact {say(exact)} | one linkage {say1(one)}", flush=True)
    open(os.path.join(HERE, "judge.md"), "w").write("\n".join(md).rstrip() + "\n")
    # (the picks' linkages, for make-built2.py: each a spec)
    import json
    pick = lambda d: d and dict(name=d["name"], parts=d["parts"], specs=d["specs"])
    old = json.load(open(os.path.join(HERE, "judge-picks.json"))) if os.path.exists(os.path.join(HERE, "judge-picks.json")) else {}
    old.update({c: dict(fewest=pick(RES[c][1]), exact=pick(RES[c][2]), one=pick(RES[c][3])) for c in letters})
    json.dump(old, open(os.path.join(HERE, "judge-picks.json"), "w"), indent=1)
    import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    def fam(n):
        for k, v in (("Hoecken", "Hoecken"), ("four-bar", "4-bar"), ("Stephenson", "6-bar"), ("Watt", "6-bar"), ("arm", "arm")):
            if k in n: return v
        return n
    def short(d):
        n = d["name"]
        if n.startswith("the exhibit"): return "exhibit, " + n.split(", ")[1]
        if "one linkage:" in n and n.startswith("the whole"): return "one " + fam(n.split(": ", 1)[1])
        if n.startswith("two halves"): return "2 x " + fam(n.split(": ", 1)[1]) + ", turned"
        if "Hoecken lines" in n:
            k = int(n.split()[0]); out = [f"{k} line" + ("s" if k > 1 else "")] if k else []
            if "arms" in n: a = int(n.split(", ")[1].split()[0]); out.append(f"{a} arm" + ("s" if a > 1 else ""))
            if "curves by" in n: out.append(fam(n.split("curves by ")[1]) + " curves")
            return "\n+ ".join(out)
        return n[:24]
    why = {"bend": "lines bend", "place": "lines off", "join": "seams", "cover": "misses", "pen bursts": "pen bursts", "pen in the collar's way": "collar"}
    cols = 4; rows = -(-len(letters) // cols)
    fig, axs = plt.subplots(rows, 3 * cols, figsize=(8.8 * cols, 5.6 * rows)); axs = np.atleast_2d(axs)
    for ax in axs.flat: ax.axis("off")
    for n, c in enumerate(letters):
        cands, fewest, exact, one = RES[c]; r, k = divmod(n, cols)
        for j, (d, lab) in enumerate(((fewest, "fewest"), (exact, "exact"), (one, "one linkage"))):
            ax = axs[r, 3 * k + j]
            for st in LT.LETTERS[c]: S = np.array(st); ax.plot(S[:, 0], S[:, 1], color="0.85", lw=6)
            if j == 0: ax.text(-0.42, 0.5, c, fontsize=40, weight="bold", va="center", transform=ax.transData)
            if d is None: ax.set_title(f"{lab}\nnone", fontsize=18, loc="left")
            else:
                for q, p in enumerate(d["ink"]):
                    if p is not None: ax.plot(p[:, 0], p[:, 1], lw=1.6, color=plt.cm.tab10(q % 10))
                bad = [why[f] for f in d["fails"]] + (["curves"] if d["curve"] > CURVE else [])
                nl = len(d["ink"]); ax.set_title(f"{lab}\n{nl} linkage{'s' if nl > 1 else ''}, {d['parts']} parts\n{short(d)}" + (f"\nNO: {', '.join(bad[:2])}" if bad else ""), fontsize=18, loc="left",
                             color="firebrick" if bad else "black")
            ax.set_aspect("equal"); ax.set_xlim(-0.1, 1.0); ax.set_ylim(-0.12, 1.12)
    plt.tight_layout(); plt.savefig(os.path.join(HERE, "fig-judge.png"), dpi=55)
