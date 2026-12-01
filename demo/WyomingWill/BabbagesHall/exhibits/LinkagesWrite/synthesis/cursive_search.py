"""cursive_search.py -- the cursive letters the exhibit's way: a pen to each
piece, each on its own one-pen linkage (onecrank.staged: a four-bar and up
to three dyads, the pen out and back over its piece, the cranks tied).

Every letter's pieces form a tree. Its roots are the letter's strokes (the
pen down from start to end); a stroke's children are its pieces between
cusps (cursive.pieces); a piece without cusps that is not yet within the
best tolerance is halved at its sharpest bend near its middle, down to
MAXDEPTH halvings. Each node is searched once; cursive_pick.py chooses, for
each tolerance, the cheapest cut through the tree.

Everything is measured in the letter's units (the l 1 tall), not the
piece's own height: the error, the reach (MAXSPAN 4) and so on, as
final2.py measures the capitals.

  python3 cursive_search.py a [a b c ...]   -> cur2/<c>.jsonl, one line a node
"""
import os, sys, json, math, numpy as np
import onecrank as OC, cursive as CU

GOAL = 0.02          # (halve a piece until it is within this, or MAXDEPTH)
MAXDEPTH = int(os.environ.get("MAXDEPTH", "3"))
GENS = int(os.environ.get("GENS", "300"))
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cur2")

class LetterProblem(OC.Problem):
    """onecrank's problem, measured in the letter's height (1), not the piece's"""
    def __init__(self, strokes, D):
        super().__init__(strokes, D); self.H = 1.0
OC.Problem = LetterProblem

def halve(piece):
    """two halves of a cusp-free piece, cut at its sharpest bend in the middle third"""
    P = np.array(piece, float); s = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
    i0, i1 = np.searchsorted(s, s[-1] / 3), np.searchsorted(s, 2 * s[-1] / 3)
    d = np.diff(P, axis=0); ang = np.unwrap(np.arctan2(d[:, 1], d[:, 0]))
    bend = np.abs(np.convolve(np.diff(ang), np.ones(5), "same"))       # (turn over a few steps)
    k = i0 + int(np.argmax(bend[i0 - 1:i1 - 1])) if i1 - i0 > 2 else (len(P) // 2)
    k = min(max(k, 2), len(P) - 3)
    return [piece[:k + 1], piece[k:]]

def search(piece):
    res = []
    OC.staged([piece], Dmax=3, gens=GENS, log=lambda s: res.append(json.loads(s[8:])) if s.startswith("DRESULT") else None)
    return [dict(D=r["D"], bars=r["bars"], h=r["h"][0], span=r["span"], speed=r["speed"], mu=r["mu"], x=r["x"],
                 a=r["a"], d=r["d"], p=r["p"], shape=r["shape"], choice=r["choice"]) for r in res]

def run(c):
    os.makedirs(OUT, exist_ok=True); fn = os.path.join(OUT, c + ".jsonl")
    done = {}
    if os.path.exists(fn):
        for line in open(fn): r = json.loads(line); done[r["id"]] = r
    f = open(fn, "a")
    def node(nid, piece, kids_fn):
        if nid not in done:
            r = dict(id=nid, piece=piece, sizes=search(piece)); f.write(json.dumps(r) + "\n"); f.flush(); done[nid] = r
            print(c, nid, len(piece), "points", "h by size", [round(z["h"], 4) for z in done[nid]["sizes"]], flush=True)
        best = min(z["h"] for z in done[nid]["sizes"]) if done[nid]["sizes"] else 9
        if best > GOAL: kids_fn()
    def halves(nid, piece, depth):
        if depth >= MAXDEPTH or len(piece) < 12: return
        for j, h in enumerate(halve(piece)):
            node(f"{nid}.{j}", h, lambda h=h, j=j: halves(f"{nid}.{j}", h, depth + 1))
    for si, st in enumerate(CU.LETTERS[c]):
        ps = CU.pieces(st)
        if len(ps) == 1: node(f"s{si}", st, lambda st=st, si=si: halves(f"s{si}", st, 0))
        else:
            def kids(ps=ps, si=si):
                for pi, p in enumerate(ps): node(f"s{si}.c{pi}", p, lambda p=p, pi=pi: halves(f"s{si}.c{pi}", p, 0))
            node(f"s{si}", st, kids)

if __name__ == "__main__":
    for c in sys.argv[1:]: run(c)
