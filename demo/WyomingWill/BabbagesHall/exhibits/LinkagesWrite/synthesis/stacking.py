"""stacking.py -- can the linkages be built? Each moving link lies in its
own layer above the board (the paper on the board). Everything vertical
must pass through the layers between its ends without meeting a link that
sweeps across it there:
  - a pen: from its link down to the paper;
  - a crank's shaft: from the motor under the board up to the crank only;
  - a fixed pivot's post: up from the board, or down from a frame above
    the top layer (whichever is better), to its link;
  - a pin between two links: through the layers between them.
Two vertical things in a common layer must not meet either. For a letter
drawn by several linkages, all their links share one stack.

For each letter and setting: the stacking order and the posts' sides with
the fewest collisions (simulated annealing; exhaustive for small stacks),
and what still collides. Sizes in letter heights: bars W wide, pins,
posts and pens of radius R. Each link is the shortest set of bars joining
its pins (a forgiving choice; a plate would collide more).

  python3 stacking.py [letters] [--level 0|1|2] [--W 0.04] [--R 0.015]
"""
import sys, math, json, itertools, numpy as np
import linkage_synthesis as ls
A = json.load(open(__import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "alphabet.json")))
LEVELS = ["sloppy", "ok", "very good"]
NT = 180
def seg_dist(P, A_, B_):
    """distance from points P (T,2) to segments A_-B_ (T,2) at the same times"""
    d = B_ - A_; L2 = (d * d).sum(1); t = np.clip(((P - A_) * d).sum(1) / np.where(L2 > 0, L2, 1), 0, 1)
    return np.hypot(*(A_ + t[:, None] * d - P).T)
def mst(idx, pts):
    """the shortest bars joining a body's pins (a spanning tree)"""
    idx = list(idx); inn = [idx[0]]; out = idx[1:]; edges = []
    while out:
        best = min(((a, b) for a in inn for b in out), key=lambda e: np.hypot(*(pts[e[0]][0] - pts[e[1]][0])))
        edges.append(best); inn.append(best[1]); out.remove(best[1])
    return edges
def linkage(z, tag):
    """one pen's linkage: its points' paths, bodies (as bars), and vertical things"""
    p, D = np.array(z["params"]), z["D"]; mech = ls.unpack(p, D)
    T = dict(R=np.array(z["tf"]["R"]), scale=z["tf"]["scale"], mu_p=np.array(z["tf"]["mu_p"]), mu_t=np.array(z["tf"]["mu_t"]))
    W = lambda q: ls.apply_transform(np.array(q, float), T)
    pts = {}
    for t in np.linspace(0, 2 * math.pi, NT, endpoint=False):
        chain, P0, dy, Pf = ls._mechanism_joint_chain(mech, t)
        O2, A_, B, O4 = chain
        cur = {"O2": O2, "A": A_, "B": B, "O4": O4, "P0": P0}
        for i, d in enumerate(dy): cur.update({f"C{i}": d["C"], f"G{i}": d["O"], f"Q{i}": d["P_out"]})
        for k, v in cur.items(): pts.setdefault(k, []).append(W(v))
    pts = {tag + k: np.array(v) for k, v in pts.items()}
    g = lambda k: tag + k
    bodies = {g("crank"): [g("O2"), g("A")], g("coupler"): [g("A"), g("B"), g("P0")], g("rocker"): [g("B"), g("O4")]}
    elems = [("shaft", g("O2"), [g("crank")]), ("pin", g("A"), [g("crank"), g("coupler")]), ("pin", g("B"), [g("coupler"), g("rocker")]),
             ("post", g("O4"), [g("rocker")])]
    prev, prevpt = g("coupler"), g("P0")
    for i in range(D):
        l5, l6 = g(f"l5_{i}"), g(f"l6_{i}")
        bodies[l5] = [prevpt, g(f"C{i}"), g(f"Q{i}")]; bodies[l6] = [g(f"C{i}"), g(f"G{i}")]
        elems += [("pin", prevpt, [prev, l5]), ("pin", g(f"C{i}"), [l5, l6]), ("post", g(f"G{i}"), [l6])]
        prev, prevpt = l5, g(f"Q{i}")
    elems.append(("pen", prevpt, [prev]))
    bars = {b: mst(ix, pts) for b, ix in bodies.items()}
    return pts, bars, elems
class Stack:
    def __init__(self, pens, W, R):
        self.pts, self.bars, self.elems = {}, {}, []
        for j, z in enumerate(pens):
            p, b, e = linkage(z, f"{j}:"); self.pts.update(p); self.bars.update(b); self.elems += e
        self.B = list(self.bars); self.bi = {b: i for i, b in enumerate(self.B)}
        nE, nB = len(self.elems), len(self.B)
        # does element e ever meet body k (not its own)?
        self.C = np.zeros((nE, nB), bool)
        for ei, (kind, pt, own) in enumerate(self.elems):
            P = self.pts[pt]
            for k, b in enumerate(self.B):
                if b in own: continue
                dmin = min(seg_dist(P, self.pts[a], self.pts[c]).min() for a, c in self.bars[b])
                self.C[ei, k] = dmin < W / 2 + R
        # do two elements ever meet?
        self.CE = np.zeros((nE, nE), bool)
        for e1, e2 in itertools.combinations(range(nE), 2):
            if self.elems[e1][1] == self.elems[e2][1]: continue
            if np.hypot(*(self.pts[self.elems[e1][1]] - self.pts[self.elems[e2][1]]).T).min() < 2 * R: self.CE[e1, e2] = self.CE[e2, e1] = True
        self.posts = [ei for ei, e in enumerate(self.elems) if e[0] == "post"]
    def spans(self, lay, up):
        """each element's layers: (lo, hi) inclusive, its own links' layers included; N = number of layers"""
        N = len(self.B); out = []
        for ei, (kind, pt, own) in enumerate(self.elems):
            ls_ = [lay[self.bi[b]] for b in own]
            if kind == "pin": out.append((min(ls_), max(ls_)))
            elif kind in ("shaft", "pen"): out.append((0, ls_[0]))
            else: out.append((ls_[0], N + 1) if up.get(ei) else (0, ls_[0]))
        return out
    def cost(self, lay, up, detail=False):
        sp = self.spans(lay, up); bad = []
        L = np.array([lay[k] for k in range(len(self.B))])
        for ei, (lo, hi) in enumerate(sp):
            inside = (L > lo) & (L < hi) & self.C[ei]
            for k in np.nonzero(inside)[0]: bad.append((self.elems[ei][0], self.elems[ei][1], self.B[k]))
        for e1, e2 in zip(*np.nonzero(np.triu(self.CE))):
            (a, b), (c, d) = sp[e1], sp[e2]
            if max(a, c) <= min(b, d): bad.append((self.elems[e1][0], self.elems[e1][1], self.elems[e2][0] + " " + self.elems[e2][1]))
        return (len(bad), bad) if detail else len(bad)
    def solve(self, iters=20000, seed=0):
        rng = np.random.default_rng(seed); N = len(self.B)
        best = None
        if N <= 7:      # (every order, every side)
            for perm in itertools.permutations(range(1, N + 1)):
                for flags in itertools.product((0, 1), repeat=len(self.posts)):
                    up = dict(zip(self.posts, flags)); c = self.cost(list(perm), up)
                    if best is None or c < best[0]: best = (c, list(perm), up)
                    if c == 0: return best
            return best
        for restart in range(4):
            lay = list(rng.permutation(np.arange(1, N + 1))); up = {p: int(rng.integers(2)) for p in self.posts}
            c = self.cost(lay, up); T0 = 2.0
            for it in range(iters):
                T = T0 * (1 - it / iters) + 0.01
                l2, u2 = lay[:], dict(up)
                if self.posts and rng.random() < 0.2: q = self.posts[rng.integers(len(self.posts))]; u2[q] ^= 1
                else: i, j = rng.integers(N, size=2); l2[i], l2[j] = l2[j], l2[i]
                c2 = self.cost(l2, u2)
                if c2 <= c or rng.random() < math.exp((c - c2) / T): lay, up, c = l2, u2, c2
                if best is None or c < best[0]: best = (c, lay[:], dict(up))
                if c == 0: return best
        return best
if __name__ == "__main__":
    args = sys.argv[1:]; W, R = 0.04, 0.015; lev = None
    if "--W" in args: W = float(args[args.index("--W") + 1])
    if "--R" in args: R = float(args[args.index("--R") + 1])
    if "--level" in args: lev = int(args[args.index("--level") + 1])
    letters = [a for a in args if len(a) == 1 and a.isalpha()] or sorted(A)
    out = {}
    for c in letters:
        row = []
        for li, L in enumerate(LEVELS):
            if lev is not None and li != lev: continue
            S = Stack(A[c][L], W, R); best = S.solve()
            n, bad = S.cost(best[1], best[2], detail=True)
            row.append((L, len(A[c][L]), len(S.B), n, bad, dict(layers={b: int(best[1][S.bi[b]]) for b in S.B},
                        up={S.elems[e][2][0]: int(v) for e, v in best[2].items()})))
        out[c] = row
        print(c, "  ".join(f"{L}: {pens} pens, {nb} links, {n} collisions" for L, pens, nb, n, bad, st in row), flush=True)
    json.dump({c: [[L, p, nb, n, [list(map(str, b)) for b in bad], st] for L, p, nb, n, bad, st in r] for c, r in out.items()}, open("stacking.json", "w"))
