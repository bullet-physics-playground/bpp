"""fitfam.py -- step 2 of the alphabet of linkages: every stroke shape fitted
with every family (families.py), its lengths free.

The shapes: the capitals' strokes, up to size and place, each at its size in
the alphabet (alphabet.json): the line, the corner (E, L), the half circle,
the C, the G, the ellipse (O), and the joined shapes of sloppy and ok: B's
top and bottom bowls, R's bowl, the U, the S's two halves.

A member draws its shape one way, over part of a turn of its crank (the
linkages take turns), or the whole turn for the ellipse. Its error, as the
exhibit's: the farthest the pen is from the stroke, or the stroke from the
pen, in letter heights. Limits: its path at most LONGER times the stroke's
(no doubling back); its crank turning at least MINSWEEP (half a turn:
circular motion, not a lever); reach MAXSPAN; no point faster than MAXSPEED crank
lengths a radian; every joint between two moving links at least TRANS
degrees from a straight line or a fold (the transmission angle).

  python3 fitfam.py SHAPE [FAMILY-NUMBER ...]     -> famfit/<shape>.jsonl, a line a family
  python3 fitfam.py list                           -> the shapes and families
"""
import os, sys, json, math, time, numpy as np
from scipy.optimize import differential_evolution, minimize
import families as FM
HERE = os.path.dirname(os.path.abspath(__file__))
MAXSPAN, MAXSPEED, TRANS, LONGER = 2.5, 20.0, 25.0, 1.15        # (William: 2.5 letter heights, the linkages near their strokes' size)
EVEN, COLLAR = 3.0, 0.04                                          # (William, 2026-12-02: see evaluate)
MINSWEEP = math.pi                                                # (William: every crank turns at least half a turn while it draws)
NSTEPS = 48
OUT = os.path.join(HERE, "famfit")

A = json.load(open(os.path.join(HERE, "alphabet.json")))
def stroke(c, lev, i): return A[c][lev][i]["strokes"][0]
SHAPES = {
    "line":        stroke("H", "very good", 0),
    "corner":      stroke("L", "very good", 0),
    "half circle": stroke("P", "very good", 2) if len(A["P"]["very good"]) > 2 else None,
    "C":           stroke("C", "very good", 0),
    "G":           stroke("G", "very good", 0),
    "ellipse":     stroke("O", "very good", 0),
    "B top bowl":  stroke("B", "sloppy", 1),
    "B bottom bowl": stroke("B", "sloppy", 2),
    "R bowl":      stroke("R", "sloppy", 1),
    "U":           stroke("U", "sloppy", 0),
    "S top half":  stroke("S", "sloppy", 0),
    "S bottom half": stroke("S", "sloppy", 1),
}
# (for the frontiers, 2026-12-02: D's bowl, the whole D as one closed curve, the whole S as one stroke)
import letters as _LT
_D = _LT.LETTERS["D"]; _S = _LT.LETTERS["S"]
SHAPES["D bowl"] = [list(map(float, q)) for q in _D[1]]
SHAPES["D whole"] = [list(map(float, q)) for q in _D[1]] + [list(map(float, q)) for q in _D[0][1:]]     # (the bowl, then up the stem: closed)
SHAPES["S whole"] = [list(map(float, q)) for q in _S[0]]
# (William, 2026-12-02: a letter drawn whole by one linkage in one stroke; the corners' letters too, to see how near)
for _c in "JUVNZMW":
    SHAPES[_c + " whole"] = [list(map(float, q)) for q in _LT.LETTERS[_c][0]]
# (William, 2026-12-02: the V's linkage, or its like, for part of M, N, W, Y, Z: each corner one pen rounds)
SHAPES["M half"] = [[0.0, 0.0], [0.0, 1.0], [0.4, 0.3]]          # (the stem and the first diagonal; the other half its mirror)
SHAPES["M V"] = [[0.0, 1.0], [0.4, 0.3], [0.8, 1.0]]
SHAPES["N V"] = [[0.0, 0.0], [0.0, 1.0], [0.7, 0.0]]             # (the stem and the diagonal)
SHAPES["W V"] = [[0.0, 1.0], [0.2, 0.0], [0.45, 0.7]]            # (the left half; the right its mirror)
SHAPES["Y V"] = [[0.0, 1.0], [0.35, 0.5], [0.7, 1.0]]
SHAPES["Z corner"] = [[0.0, 1.0], [0.7, 1.0], [0.0, 0.0]]        # (the top bar and the diagonal)

def segdist(P, A_, B_):
    """distances from points P (..., n, 2) to segments A_-B_ (..., m, 2): (..., n, m)"""
    d = B_ - A_; L2 = (d * d).sum(-1); L2 = np.where(L2 > 0, L2, 1)
    w = P[..., :, None, :] - A_[..., None, :, :]
    t = np.clip((w * d[..., None, :, :]).sum(-1) / L2[..., None, :], 0, 1)
    q = A_[..., None, :, :] + t[..., None] * d[..., None, :, :] - P[..., :, None, :]
    return np.hypot(q[..., 0], q[..., 1])

class Shape:
    def __init__(self, name):
        S = np.array(SHAPES[name], float); self.name = name; self.S = S
        self.closed = bool(np.hypot(*(S[-1] - S[0])) < 1e-6)
        s = np.r_[0, np.cumsum(np.hypot(*np.diff(S, axis=0).T))]; self.length = s[-1]
        q = np.linspace(0, s[-1], 120); self.probe = np.c_[np.interp(q, s, S[:, 0]), np.interp(q, s, S[:, 1])]
        self.lo, self.hi = S.min(0), S.max(0); self.c = (self.lo + self.hi) / 2
        q = np.linspace(0, s[-1], 48, endpoint=False); self.ring = np.interp(q, s, S[:, 0]) + 1j * np.interp(q, s, S[:, 1])

def sweep_of(r):
    """the search's last parameter, -1..1, as the sweep: MINSWEEP to a whole turn, either way"""
    return np.sign(r) * (MINSWEEP + np.abs(r) * (2 * math.pi - MINSWEEP))

def place(shape, Ps, closed):
    """for each member the similarity (z -> m z + b, or m conj(z) + b mirrored) that lays its pen's path on the
    shape: an open stroke, its ends on the stroke's ends, either way round; a closed one, least squares over every start"""
    n = len(Ps); z = Ps[..., 0] + 1j * Ps[..., 1]; best = None
    S0, S1 = complex(*shape.S[0]), complex(*shape.S[-1])
    for mirror in (False, True):
        zz = np.conj(z) if mirror else z
        if not closed:
            for a, b in ((S0, S1), (S1, S0)):
                d = zz[:, -1] - zz[:, 0]; m = (b - a) / np.where(np.abs(d) > 1e-9, d, 1e-9); bb = a - m * zz[:, 0]
                yield mirror, m, bb, np.abs(d) > 1e-6
        else:
            # (the path and the stroke, both 48 points by arc length; every cyclic start, both ways round)
            W = shape.ring
            s = np.c_[np.zeros(n), np.cumsum(np.abs(np.diff(zz, axis=1)), 1)]
            q = np.linspace(0, 1, 48, endpoint=False)[None] * s[:, -1:]
            R = np.stack([np.interp(q[i], s[i], zz[i].real) + 1j * np.interp(q[i], s[i], zz[i].imag) for i in range(n)])
            Rc = R - R.mean(1, keepdims=True); best_r = np.full(n, np.inf); mb = np.zeros(n, complex); bbb = np.zeros(n, complex)
            for sgn in (1, -1):              # (the start and the way round with the least squares; the error measured only for it)
                Wr = W if sgn == 1 else W[::-1]
                for k in range(48):
                    Wk = np.roll(Wr, k); Wc = Wk - Wk.mean()
                    m = (np.conj(Rc) * Wc[None]).sum(1) / np.maximum((np.abs(Rc) ** 2).sum(1), 1e-12)
                    res = (np.abs(m[:, None] * Rc - Wc[None]) ** 2).sum(1)
                    bt = res < best_r; best_r[bt] = res[bt]; mb[bt] = m[bt]; bbb[bt] = (Wk.mean() - m * R.mean(1))[bt]
            yield mirror, mb, bbb, np.ones(n, bool)

def evaluate(fam, shape, X, detail=False):
    """errors (n,) with the limits as penalties; detail: the parts. X: members in their own frame;
    each is laid on the shape by place(), and judged there"""
    n = len(X); X = X.copy(); X[:, -1] = sweep_of(X[:, -1])
    if shape.closed: X[:, -1] = np.where(X[:, -1] < 0, -2 * math.pi, 2 * math.pi)        # (a closed shape: the whole turn)
    Js0, Ps0, ok = fam.trace(X, sweep=(2 * math.pi if shape.closed else None))
    # (the best placing of each: the one with the least error)
    hb = np.full(n, np.inf); Js = Js0.copy(); Ps = Ps0.copy(); Xb = X.copy()
    for mirror, m, bb, good in place(shape, Ps0, shape.closed):
        f = (lambda P: np.conj(P[..., 0] + 1j * P[..., 1])) if mirror else (lambda P: P[..., 0] + 1j * P[..., 1])
        sh = (-1,) + (1,) * (Ps0.ndim - 2)
        P = m.reshape(sh) * f(Ps0) + bb.reshape(sh); Pc = np.stack([P.real, P.imag], -1)
        e1 = segdist(Pc, shape.S[None, :-1].repeat(n, 0), shape.S[None, 1:].repeat(n, 0)).min(-1).max(-1)
        e2 = segdist(np.broadcast_to(shape.probe, (n,) + shape.probe.shape), Pc[:, :-1], Pc[:, 1:]).min(-1).max(-1)
        h = np.where(good, np.maximum(e1, e2), np.inf)
        better = h < hb
        if better.any():
            hb[better] = h[better]; Ps[better] = Pc[better]
            sj = (-1, 1, 1)
            J = m.reshape(sj) * f(Js0) + bb.reshape(sj); Js[better] = np.stack([J.real, J.imag], -1)[better]
            # (the member itself, laid down: its joints and pen at the start; mirrored, its sweep turns the other way)
            Xj = m[:, None] * f(X[:, :2 * fam.nj].reshape(n, fam.nj, 2)) + bb[:, None]
            Xp = m * f(X[:, None, 2 * fam.nj:2 * fam.nj + 2])[:, 0] + bb
            Xn = np.c_[np.stack([Xj.real, Xj.imag], -1).reshape(n, -1), Xp.real, Xp.imag, (-1 if mirror else 1) * X[:, -1]]
            Xb[better] = Xn[better]
    ok &= np.isfinite(hb)
    sw = X[:, -1] if not shape.closed else np.full(n, 2 * math.pi)
    h = np.where(np.isfinite(hb), hb, 9.0)
    # (one way: its path not much longer than the stroke)
    L = np.hypot(*np.diff(Ps, axis=1).transpose(2, 0, 1)).sum(1)
    long_ = np.maximum(0, L / shape.length - (LONGER if not shape.closed else 1.3))
    # (reach: everything over the sweep, joints and pen)
    allp = np.concatenate([Js.reshape(n, -1, 2), Ps], 1); span = np.ptp(allp, axis=1).max(1)
    # (speed: the fastest point, in crank lengths a radian)
    if fam.f["chain"] == "Hoecken": r = np.hypot(*(Js[:, 0, 1] - Js[:, 0, 0]).T)
    else:
        I = fam.f["links"][fam.f["input"]]; r = np.max([np.hypot(*(Js[:, 0, j] - Js[:, 0, fam.piv]).T) for j in I if j != fam.piv] or [np.ones(n)], 0)
    dth = np.abs(sw) / NSTEPS
    v = np.hypot(*np.diff(allp.reshape(n, NSTEPS + 1, -1, 2) if False else np.concatenate([Js, Ps[:, :, None]], 2), axis=1).transpose(3, 0, 1, 2)).max((1, 2))
    speed = v / np.maximum(dth, 1e-9) / np.maximum(r, 1e-9)
    # (transmission: at every joint between two moving links)
    tr = np.full(n, 90.0)
    if fam.f["chain"] == "Hoecken":
        pass        # (an inverted slider-crank has no dead point while the pin stays clear of the collar: families.Hoecken.GAP)
    elif fam.f["chain"] != "arm":
        Lk = fam.f["links"]; g = fam.f["ground"]
        for j in range(fam.nj):
            on = [k for k, l in enumerate(Lk) if j in l and k != g]
            if len(on) < 2: continue
            k1, k2 = on[:2]
            o1 = [q for q in Lk[k1] if q != j][0]; o2 = [q for q in Lk[k2] if q != j][0]
            u, w = Js[:, :, o1] - Js[:, :, j], Js[:, :, o2] - Js[:, :, j]
            sn = np.abs(u[..., 0] * w[..., 1] - u[..., 1] * w[..., 0]) / np.maximum(np.hypot(u[..., 0], u[..., 1]) * np.hypot(w[..., 0], w[..., 1]), 1e-12)
            tr = np.minimum(tr, np.degrees(np.arcsin(np.clip(sn.min(1), 0, 1))))
    small = np.zeros(n, bool)
    # (William, 2026-12-02: the pen's speed even, no burst over EVEN times its usual (the whole S whipped through its hook);
    # Hoecken's pen on the rod clear of the collar's travel along it, else the collar runs into the pen's bracket)
    vp = np.hypot(*np.diff(Ps, axis=1).transpose(2, 0, 1)); even = vp.max(1) / np.maximum(np.median(vp, 1), 1e-9)
    collar = np.zeros(n)
    if fam.f["chain"] == "Hoecken":
        A_, C_ = Js[:, :, 1], Js[:, :, 2]; dd = np.hypot(*(C_ - A_).transpose(2, 0, 1)); u_ = (C_[:, 0] - A_[:, 0]) / np.maximum(dd[:, :1], 1e-9)
        s_ = ((Ps[:, 0] - A_[:, 0]) * u_).sum(1)
        collar = np.maximum(0, np.minimum(s_ - (dd.min(1) - COLLAR), dd.max(1) + COLLAR - s_))
    pen = (np.maximum(0, span - MAXSPAN) + np.maximum(0, speed - MAXSPEED) / 10 + np.maximum(0, TRANS - tr) / 30 + long_
           + np.maximum(0, even - EVEN) / 5 + 20 * collar + 0.05 * (collar > 0))
    cost = h + pen + 10 * (~ok) + 10 * small
    cost = np.where(np.isfinite(cost), cost, 99.0)
    if detail: return cost, dict(h=h, span=span, speed=speed, trans=tr, long=L / shape.length, ok=ok, sweep=np.degrees(Xb[:, -1]), even=even, collar=collar), Xb
    return cost

def bounds(fam, shape):
    """the member in its own frame (place() lays it on the shape): joints and pen in a box; the sweep -1..1 (sweep_of)"""
    return [(-1, 1)] * (2 * fam.nj + 2) + [(-1, 1)]

def fit(fam, shape, gens=200, seed=0, pop=12):
    t0 = time.time()
    f = lambda x: evaluate(fam, shape, x.T)                              # (scipy's vectorized: x (D, S))
    r = differential_evolution(f, bounds(fam, shape), maxiter=gens, popsize=pop, seed=seed, vectorized=True, updating="deferred",
                               polish=False, tol=1e-8, mutation=(0.5, 1.0), recombination=0.9)
    x = r.x
    p = minimize(lambda v: evaluate(fam, shape, v[None])[0], x, method="Nelder-Mead", options=dict(maxiter=int(os.environ.get("POLISH", "1500")), xatol=1e-7, fatol=1e-9))
    if p.fun < r.fun: x = p.x
    cost, d, Xs = evaluate(fam, shape, x[None], detail=True)
    return dict(family=fam.f["label"], shape=shape.name, cost=float(cost[0]), **{k: float(v[0]) for k, v in d.items()},
                x=Xs[0].tolist(), seconds=round(time.time() - t0, 1), gens=gens)        # (x: the member, its sweep in radians)

if __name__ == "__main__":
    F = FM.families()
    if sys.argv[1] == "list":
        for k, s in SHAPES.items(): print("shape:", k, len(s), "points")
        for i, f in enumerate(F): print(i, f["label"])
        sys.exit()
    shape = Shape(sys.argv[1]); which = [int(a) for a in sys.argv[2:]] or range(len(F))
    os.makedirs(OUT, exist_ok=True); fn = os.path.join(OUT, shape.name.replace(" ", "_") + ".jsonl")
    done = set()
    if os.path.exists(fn): done = {json.loads(l)["family"] for l in open(fn)}
    for i in which:
        f = F[i]
        if f["label"] in done: continue
        fam = FM.make(f, NSTEPS)
        r = fit(fam, shape, gens=int(os.environ.get("GENS", "200")))
        open(fn, "a").write(json.dumps(r) + "\n")
        print(f"{shape.name} | {f['label']}: {100 * r['h']:.2f}% (cost {r['cost']:.4f}; span {r['span']:.2f}, speed {r['speed']:.1f}, "
              f"transmission {r['trans']:.0f} deg, sweep {r['sweep']:.0f} deg, path {r['long']:.2f}x) {r['seconds']} s", flush=True)
