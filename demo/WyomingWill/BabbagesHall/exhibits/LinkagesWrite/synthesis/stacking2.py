"""stacking2.py -- building the exhibit's linkages, cleverer: the same
linkages, with three more freedoms than stacking.py:

  - bent pens: a pen is a rigid bracket on its link: it drops at a point q
    of the link (any point near the pen, in the link's own frame), runs
    level in a foot layer of its own (under every link, above the paper)
    to the pen's point, and a short tip there touches the paper;
  - phases: a letter's cranks are tied by belts, so each linkage may run
    a fixed phase ahead of the first (every 15 degrees);
  - layers: the links' order, the feet's order, each post's side.

The stack, bottom up: the paper on the board; the feet, one layer a pen;
the links, one layer each; a frame on top. Vertical things: a crank's
shaft (from under the board up to the crank only), a post (from the board
or from the frame), a pin (between its two links), a pen's drop (from its
link down to its foot) and its tip (from its foot to the paper). Each must
miss every link and every foot in the layers it passes, and every other
vertical thing in a layer they share.

  python3 stacking2.py [letters] [--level 0|1|2] [--W 0.04] [--R 0.015]
"""
import sys, os, math, json, itertools, numpy as np
import linkage_synthesis as ls
HERE = os.path.dirname(os.path.abspath(__file__))
A = json.load(open(os.path.join(HERE, "alphabet.json")))
LEVELS = ["sloppy", "ok", "very good"]
NT, NS = 120, 24                     # (samples a turn; phases tried: every NT/NS samples, 15 degrees)
STEP = NT // NS
def mst(idx, P):
    idx = list(idx); inn = [idx[0]]; out = idx[1:]; edges = []
    while out:
        e = min(((a, b) for a in inn for b in out), key=lambda e: np.hypot(*(P[e[0]][0] - P[e[1]][0])))
        edges.append(e); inn.append(e[1]); out.remove(e[1])
    return edges
def linkage(z):
    p, D = np.array(z["params"]), z["D"]; mech = ls.unpack(p, D)
    T = dict(R=np.array(z["tf"]["R"]), scale=z["tf"]["scale"], mu_p=np.array(z["tf"]["mu_p"]), mu_t=np.array(z["tf"]["mu_t"]))
    W = lambda q: ls.apply_transform(np.array(q, float), T)
    pts = {}
    for t in np.linspace(0, 2 * math.pi, NT, endpoint=False):
        chain, P0, dy, Pf = ls._mechanism_joint_chain(mech, t); O2, A_, B, O4 = chain
        cur = {"O2": O2, "A": A_, "B": B, "O4": O4, "P0": P0}
        for i, d in enumerate(dy): cur.update({f"C{i}": d["C"], f"G{i}": d["O"], f"Q{i}": d["P_out"]})
        for k, v in cur.items(): pts.setdefault(k, []).append(W(v))
    pts = {k: np.array(v) for k, v in pts.items()}
    bodies = {"crank": ["O2", "A"], "coupler": ["A", "B", "P0"], "rocker": ["B", "O4"]}
    vert = [("shaft", "O2", ["crank"]), ("pin", "A", ["crank", "coupler"]), ("pin", "B", ["coupler", "rocker"]), ("post", "O4", ["rocker"])]
    prev, prevpt, frame = "coupler", "P0", ("A", "B")
    for i in range(D):
        l5, l6 = f"l5_{i}", f"l6_{i}"
        bodies[l5] = [prevpt, f"C{i}", f"Q{i}"]; bodies[l6] = [f"C{i}", f"G{i}"]
        vert += [("pin", prevpt, [prev, l5]), ("pin", f"C{i}", [l5, l6]), ("post", f"G{i}", [l6])]
        prev, prevpt, frame = l5, f"Q{i}", (prevpt, f"C{i}")
    return pts, bodies, vert, prev, prevpt, frame
def seg_d(P, A_, B_):
    """P (n,2) against segments A_-B_ (m,2): distances (n, m)"""
    d = B_ - A_; L2 = (d * d).sum(-1); L2 = np.where(L2 > 0, L2, 1)
    t = np.clip(((P[:, None, :] - A_[None]) * d[None]).sum(-1) / L2[None], 0, 1)
    return np.hypot(*(A_[None] + t[..., None] * d[None] - P[:, None, :]).transpose(2, 0, 1))
def shifted_min(Dm):
    """Dm[t1, t2] (NT x NT): for each phase s, the least of Dm[t, t + s STEP]"""
    idx = np.arange(NT)
    return np.array([Dm[idx, (idx + s * STEP) % NT].min() for s in range(NS)])
class Letter:
    def __init__(self, pens, W, R, ncand=37, parts=None):
        """pens: the exhibit's linkages for a letter (each one pen); or parts: any linkages, each
        (pts, bodies, verticals, [(pen's body, pen's point, its frame's two points), ...]): one
        linkage may carry several pens (onecrank_stack.py). ncand=0: straight pens, each one rod
        from its link down to the board (no feet, no foot layers)"""
        self.W, self.R = W, R; self.straight = (ncand == 0)
        self.bodies = []      # (linkage, name, bars as point-name pairs)
        self.verts = []       # (linkage, kind, traj, own body indices, pen j or None, cand or None)
        self.feet = []        # (pen j, cand, trajA, trajB)
        self.arms = []        # (pen j, cand, trajP, trajQ): the arm, in the pen's link's layer, from the pen's point out to its drop
        self.pens = []
        if parts is None:
            parts = []
            for z in pens:
                pts, bodies, vert, pb, pp, frame = linkage(z); parts.append((pts, bodies, vert, [(pb, pp, frame)]))
        self.nl = len(parts)
        for li, (pts, bodies, vert, penlist) in enumerate(parts):
            names = {}
            for name, ix in bodies.items():
                names[name] = len(self.bodies); self.bodies.append((li, name, [(pts[a], pts[b]) for a, b in mst(ix, pts)]))
            for kind, pt, own in vert: self.verts.append((li, kind, pts[pt], [names[o] for o in own], None, None))
            for pb, pp, frame in penlist:
                # the pen's candidate drops: points fixed in its link's frame (from two of the link's pins), around the pen
                j = len(self.pens); self.pens.append((li, names[pb]))
                if self.straight: self.verts.append((li, "pen", pts[pp], [names[pb]], j, None)); continue
                f0, f1 = pts[frame[0]], pts[frame[1]]; ux = f1 - f0; ux /= np.linalg.norm(ux, axis=1)[:, None]; uy = np.c_[-ux[:, 1], ux[:, 0]]
                P = pts[pp]; cands = [(0.0, 0.0)] + [(r * math.cos(a), r * math.sin(a)) for r in (0.25, 0.5, 0.8) for a in np.linspace(0, 2 * math.pi, 12, endpoint=False)]
                for ci, (dx, dy) in enumerate(cands[:ncand]):
                    Q = P + dx * ux + dy * uy
                    self.verts.append((li, "drop", Q, [names[pb]], j, ci)); self.feet.append((j, ci, Q, P)); self.arms.append((j, ci, P, Q))
                self.verts.append((li, "tip", P, [names[pb]], j, None))
        self.ncand = max(1, min(ncand, 37))
        E, K, J = len(self.verts), len(self.bodies), len(self.pens)
        # collisions as a function of the phase between the two things' linkages
        self.Cvb = np.zeros((E, K, NS), bool)
        for e, (le, kind, Pt, own, j, ci) in enumerate(self.verts):
            for k, (lk, name, bars) in enumerate(self.bodies):
                if k in own: continue
                Dm = np.full((NT, NT), np.inf)
                for a, b in bars:
                    for t2 in range(0, NT):
                        pass
                # (distances from the point at every time to the bars at every time)
                Dm = np.min([np.hypot(*(self._segall(Pt, a, b))) for a, b in bars], axis=0)
                self.Cvb[e, k] = (shifted_min(Dm) if le != lk else np.full(NS, Dm[np.arange(NT), np.arange(NT)].min())) < W / 2 + R
        self.Cvf = np.zeros((E, len(self.feet), NS), bool)
        for e, (le, kind, Pt, own, j, ci) in enumerate(self.verts):
            for fi, (jf, cf, QA, QB) in enumerate(self.feet):
                if j == jf: continue
                lf = self.pens[jf][0]
                Dm = np.hypot(*self._segall(Pt, QA, QB))
                self.Cvf[e, fi] = (shifted_min(Dm) if le != lf else np.full(NS, Dm[np.arange(NT), np.arange(NT)].min())) < W / 2 + R
        # (the arms: part of the pen's link, so in its layer; what passes that layer must miss them)
        self.Cva = np.zeros((E, len(self.arms), NS), bool)
        for e, (le, kind, Pt, own, j, ci) in enumerate(self.verts):
            for ai, (ja, ca, PA, QA) in enumerate(self.arms):
                if j == ja or self.pens[ja][1] in own or ca == 0: continue
                la = self.pens[ja][0]
                Dm = np.hypot(*self._segall(Pt, PA, QA))
                self.Cva[e, ai] = (shifted_min(Dm) if le != la else np.full(NS, Dm[np.arange(NT), np.arange(NT)].min())) < W / 2 + R
        self.Cvv = np.zeros((E, E, NS), bool); self.shared = []
        for e1, e2 in itertools.combinations(range(E), 2):
            l1, k1, P1, o1, j1, c1 = self.verts[e1]; l2, k2, P2, o2, j2, c2 = self.verts[e2]
            if j1 is not None and j1 == j2: continue
            if set(o1) & set(o2) and k1 != "post" and k2 != "post" and False: continue
            Dm = np.hypot(*(P1[:, None, :] - P2[None, :, :]).transpose(2, 0, 1))
            if l1 == l2:
                m = Dm[np.arange(NT), np.arange(NT)].min()
                if m < 1e-9: continue            # (the same point: one pin)
                # (two pins on one link, always closer than a pin's width: they become one shared pin, a
                # compound joint, moving one of them by so little; see SHARED)
                if set(o1) & set(o2) and k1 == k2 == "pin" and Dm[np.arange(NT), np.arange(NT)].max() < 2 * R:
                    self.shared.append((m, e1, e2)); continue
                v = np.full(NS, m) < 2 * R
            else: v = shifted_min(Dm) < 2 * R
            self.Cvv[e1, e2] = v
            # (e2's linkage ahead of e1's by s is e1's behind e2's by s)
            self.Cvv[e2, e1] = v if l1 == l2 else np.roll(v[::-1], 1)
        self.vl = np.array([v[0] for v in self.verts]); self.bl = np.array([b[0] for b in self.bodies])
        self.fl = np.array([self.pens[f[0]][0] for f in self.feet], int)
        self.kind = [v[1] for v in self.verts]
        self.posts = [e for e, v in enumerate(self.verts) if v[1] == "post"]
    @staticmethod
    def _segall(P, A_, B_):
        """P (NT,2) at every time t1 against the segment A_-B_ at every time t2: (dx, dy) arrays (NT, NT)"""
        d = B_ - A_; L2 = (d * d).sum(1); L2 = np.where(L2 > 0, L2, 1)
        w = P[:, None, :] - A_[None, :, :]
        t = np.clip((w * d[None]).sum(-1) / L2[None], 0, 1)
        q = A_[None] + t[..., None] * d[None] - P[:, None, :]
        return q[..., 0], q[..., 1]
    def cost(self, st, detail=False):
        lay, foot, up, cand, ph = st          # lay: body -> layer (1..K), foot: pen -> foot layer (1..J), up: post -> 0/1, cand: pen -> 0..ncand-1, ph: linkage -> 0..NS-1
        K, J = len(self.bodies), (0 if self.straight else len(self.pens)); E = len(self.verts)
        active = np.ones(E, bool)
        for e, v in enumerate(self.verts):
            if v[1] == "drop" and v[5] != cand[v[4]]: active[e] = False
        # spans: in the links' layers (lo, hi exclusive) and the feet's (lo, hi exclusive); and an overall z interval for vertical meets
        Llo = np.zeros(E); Lhi = np.zeros(E); Flo = np.zeros(E); Fhi = np.zeros(E); zlo = np.zeros(E); zhi = np.zeros(E)
        TOP = K + 1
        for e, (le, kind, P, own, j, ci) in enumerate(self.verts):
            ol = [lay[o] for o in own]
            if kind == "pin": Llo[e], Lhi[e] = min(ol), max(ol); Flo[e] = Fhi[e] = -1; zlo[e], zhi[e] = J + min(ol), J + max(ol)
            elif kind == "shaft" or (kind == "post" and not up.get(e)):
                Llo[e], Lhi[e] = 0, ol[0]; Flo[e], Fhi[e] = 0, J + 1; zlo[e], zhi[e] = 0, J + ol[0]
            elif kind == "post": Llo[e], Lhi[e] = ol[0], TOP; Flo[e] = Fhi[e] = -1; zlo[e], zhi[e] = J + ol[0], J + TOP
            elif kind == "drop": Llo[e], Lhi[e] = 0, ol[0]; Flo[e], Fhi[e] = foot[j], J + 1; zlo[e], zhi[e] = foot[j], J + ol[0]
            elif kind == "tip": Llo[e] = Lhi[e] = -1; Flo[e], Fhi[e] = 0, foot[j]; zlo[e], zhi[e] = 0, foot[j]
            elif kind == "pen": Llo[e], Lhi[e] = 0, ol[0]; Flo[e] = Fhi[e] = -1; zlo[e], zhi[e] = 0, ol[0]
        Lk = np.array([lay[k] for k in range(K)])
        sh = (np.array(ph)[self.bl][None, :] - np.array(ph)[self.vl][:, None]) % NS          # (E, K)
        hitB = self.Cvb[np.arange(E)[:, None], np.arange(K)[None, :], sh] & (Lk[None] > Llo[:, None]) & (Lk[None] < Lhi[:, None]) & active[:, None]
        # feet: only each pen's chosen one
        fsel = np.array([fi for fi, (jf, cf, a, b) in enumerate(self.feet) if cf == cand[jf]], int)
        Fj = np.array([foot[self.feet[fi][0]] for fi in fsel])
        shf = (np.array(ph)[self.fl[fsel]][None, :] - np.array(ph)[self.vl][:, None]) % NS
        hitF = self.Cvf[np.arange(E)[:, None], fsel[None, :], shf] & (Fj[None] > Flo[:, None]) & (Fj[None] < Fhi[:, None]) & active[:, None]
        if len(self.arms):
            asel = np.array([ai for ai, (ja, ca, a, b) in enumerate(self.arms) if ca == cand[ja]], int)
            Al = np.array([lay[self.pens[self.arms[ai][0]][1]] for ai in asel])
            sha = (np.array(ph)[np.array([self.pens[self.arms[ai][0]][0] for ai in asel], int)][None, :] - np.array(ph)[self.vl][:, None]) % NS
            hitA = self.Cva[np.arange(E)[:, None], asel[None, :], sha] & (Al[None] > Llo[:, None]) & (Al[None] < Lhi[:, None]) & active[:, None]
        else: asel = np.zeros(0, int); hitA = np.zeros((E, 0), bool)
        shv = (np.array(ph)[self.vl][None, :] - np.array(ph)[self.vl][:, None]) % NS
        over = (np.maximum(zlo[:, None], zlo[None]) <= np.minimum(zhi[:, None], zhi[None]))
        hitV = np.triu(self.Cvv[np.arange(E)[:, None], np.arange(E)[None, :], shv] & over & active[:, None] & active[None], 1)
        n = int(hitB.sum() + hitF.sum() + hitV.sum() + hitA.sum())
        if not detail: return n
        bad = [(self.kind[e], f"link {self.bodies[k][0]}:{self.bodies[k][1]}") for e, k in zip(*np.nonzero(hitB))]
        bad += [(self.kind[e], f"foot of pen {self.feet[fsel[f]][0]}") for e, f in zip(*np.nonzero(hitF))]
        bad += [(self.kind[e1], self.kind[e2]) for e1, e2 in zip(*np.nonzero(hitV))]
        bad += [(self.kind[e], f"arm of pen {self.arms[asel[a]][0]}") for e, a in zip(*np.nonzero(hitA))]
        return n, bad
    def solve(self, iters=30000, restarts=4, seed=0):
        rng = np.random.default_rng(seed); K, J = len(self.bodies), len(self.pens); best = None
        for r in range(restarts):
            lay = list(rng.permutation(np.arange(1, K + 1))); foot = list(rng.permutation(np.arange(1, J + 1)))
            up = {p: int(rng.integers(2)) for p in self.posts}; cand = [int(rng.integers(self.ncand)) for _ in range(J)]
            ph = [0] + [int(rng.integers(NS)) for _ in range(self.nl - 1)]
            st = (lay, foot, up, cand, ph); c = self.cost(st)
            for it in range(iters):
                T = 1.5 * (1 - it / iters) + 0.02
                lay2, foot2, up2, cand2, ph2 = lay[:], foot[:], dict(up), cand[:], ph[:]
                m = rng.random()
                if m < 0.35: i, j = rng.integers(K, size=2); lay2[i], lay2[j] = lay2[j], lay2[i]
                elif m < 0.45 and J > 1: i, j = rng.integers(J, size=2); foot2[i], foot2[j] = foot2[j], foot2[i]
                elif m < 0.55 and self.posts: q = self.posts[rng.integers(len(self.posts))]; up2[q] ^= 1
                elif m < 0.8: cand2[rng.integers(J)] = int(rng.integers(self.ncand))
                elif self.nl > 1: ph2[1 + rng.integers(self.nl - 1)] = int(rng.integers(NS))
                st2 = (lay2, foot2, up2, cand2, ph2); c2 = self.cost(st2)
                if c2 <= c or rng.random() < math.exp((c - c2) / T): lay, foot, up, cand, ph, c = lay2, foot2, up2, cand2, ph2, c2
                if best is None or c < best[0]: best = (c, (lay[:], foot[:], dict(up), cand[:], ph[:]))
                if c == 0: return best
        return best
def _cand_order(n):
    """the candidate drops, the shortest foot first: 0 (at the pen: a straight pen), then the rings 0.25, 0.5, 0.8"""
    return list(range(n))
def straighten(S, st):
    """after the search: each pen as straight as it can be (its shortest foot, none if it can) without a
    single collision more. Returns the new state and how many pens are left bent."""
    lay, foot, up, cand, ph = st; cand = list(cand); n = S.cost((lay, foot, up, cand, ph))
    changed = True
    while changed:
        changed = False
        for j in range(len(cand)):
            ring = lambda c: 0 if c == 0 else 1 + (c - 1) // 12
            for c in _cand_order(S.ncand):
                if ring(c) >= ring(cand[j]): break
                trial = cand[:]; trial[j] = c
                if S.cost((lay, foot, up, trial, ph)) <= n: cand = trial; changed = True; break
    return (lay, foot, up, cand, ph), sum(1 for c in cand if c != 0)
if __name__ == "__main__":
    import time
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
            t = time.time(); S = Letter(A[c][L], W, R); best = S.solve()
            best = (best[0], straighten(S, best[1])[0])
            n, bad = S.cost(best[1], detail=True)
            row.append(dict(level=L, pens=len(S.pens), links=len(S.bodies), collisions=n, bad=bad, shared=len(S.shared),
                            state=dict(layers=list(map(int, best[1][0])), feet=list(map(int, best[1][1])), up={str(k): v for k, v in best[1][2].items()},
                                       cand=best[1][3], phase=best[1][4])))
        out[c] = row
        print(c, "  ".join(f"{r['level']}: {r['collisions']} collisions" for r in row), flush=True)
    fn = f"stacking2-{''.join(letters)}" + (f"-{lev}" if lev is not None else "") + ".json"
    json.dump(out, open(fn, "w"), default=lambda o: o.tolist() if hasattr(o, "tolist") else int(o))
