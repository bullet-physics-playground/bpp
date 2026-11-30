"""onecrank.py -- one crank, one linkage, several pens.

A four-bar (crank 1, its rocker's pivot anywhere) and up to two RR dyads,
each hung between two points on bodies already there (or the ground). Every
pen sits on one of the moving bodies; each draws its own stroke of the
letter, out and back, once a turn. All pens share the linkage's motion, so
they share one placement on the letter.

For a given linkage shape, pen-to-body choice and pens' timing, the rest is
linear: pen i on body b (turned phi_b(t), its frame's origin at T_b(t))
draws, in the letter's coordinates,
    z_i(t) = a T_b(t) + e^(i phi_b(t)) p_i + d
with a (the linkage's scale and turn on the letter), d (its offset) and
p_i (pen i's point on its body, already scaled) complex unknowns: one least
squares. The search (differential evolution) runs over the shape, the
choices and the timings only.

  python3 onecrank.py H [dyads] [seed]    -> the best found, and its error
"""
import os, sys, math, json, numpy as np
import letters as LT
from final import seg_dist

N = 120                                    # samples a turn
T = np.linspace(0, 2 * np.pi, N, endpoint=False)
MAXSPAN, MAXSPEED, MINMU = 4.0, 20.0, 25.0  # (as the exhibit's: reach, pin speed; and the least transmission angle)
PENGAP = float(os.environ.get("PENGAP", "0"))     # (pens kept this far apart, in letter heights; 0: not asked)

def stroke_target(stroke, n=N):
    """the pen's timed walk over one stroke (out and back if open)"""
    return LT.timed(LT.walk([stroke]), n)

def cmul(z): return z[..., 0] + 1j * z[..., 1]

def kinematics(x, D):
    """x: shape parameters. Returns (bodies, ok, mu): bodies = list of
    (origin T(t) complex [N], angle phi(t) [N]); ok False if it can't
    assemble over the whole turn"""
    o2 = complex(x[0], x[1]); b, c = x[2], x[3]; br = 1 if x[4] > 0 else -1
    A = np.exp(1j * T)                                   # the crank's end
    def meet(P, Q, lp, lq, s):
        dvec = Q - P; d = np.abs(dvec)
        if (d < 1e-9).any(): return None, None
        a_ = (lp * lp - lq * lq + d * d) / (2 * d); h2 = lp * lp - a_ * a_
        if (h2 <= 0).any(): return None, None
        h = np.sqrt(h2); E = P + dvec / d * (a_ + 1j * s * h)
        # transmission angle at E
        u1, u2 = (E - P) / lp, (E - Q) / lq
        mu = np.degrees(np.arccos(np.clip((u1 * np.conj(u2)).real, -1, 1))); mu = np.minimum(mu, 180 - mu)
        return E, mu.min()
    B, mu = meet(A, o2 * np.ones(N), b, c, br)
    if B is None: return None, False, 0
    bodies = [(np.zeros(N, complex), T.copy()),                        # crank (frame at O1)
              (A, np.angle(B - A)),                                    # coupler (frame at A)
              (o2 * np.ones(N, complex), np.angle(B - o2))]            # rocker (frame at O2)
    mus = [mu]
    k = 5
    for j in range(D):
        bi, bj = int(x[k]) % (len(bodies) + 1), int(x[k + 1]) % (len(bodies) + 1)   # (len = the ground)
        pu, pv = complex(x[k + 2], x[k + 3]), complex(x[k + 4], x[k + 5])
        l1, l2 = x[k + 6], x[k + 7]; s = 1 if x[k + 8] > 0 else -1
        k += 9
        def point(bix, loc):
            if bix == len(bodies): return loc * np.ones(N, complex)          # (on the ground)
            Tb, ph = bodies[bix]; return Tb + np.exp(1j * ph) * loc
        P, Q = point(bi, pu), point(bj, pv)
        if bi == bj: return None, False, 0
        E, m = meet(P, Q, l1, l2, s)
        if E is None: return None, False, 0
        bodies += [(P, np.angle(E - P)), (Q, np.angle(E - Q))]
        mus.append(m)
    return bodies, True, min(mus)

def nparams(D): return 5 + 9 * D

def fit(bodies, targets, choice):
    """least squares for a, d, p_i; returns (a, d, p, rms per pen, pen paths)"""
    m = len(targets); nu = 2 + m
    rows, rhs = [], []
    for i, (z, b) in enumerate(zip(targets, choice)):
        Tb, ph = bodies[b]
        M = np.zeros((N, nu), complex); M[:, 0] = Tb; M[:, 1] = 1; M[:, 2 + i] = np.exp(1j * ph)
        rows.append(M); rhs.append(z)
    M = np.vstack(rows); r = np.concatenate(rhs)
    Mr = np.block([[M.real, -M.imag], [M.imag, M.real]]); rr = np.r_[r.real, r.imag]
    sol = np.linalg.lstsq(Mr, rr, rcond=None)[0]; u = sol[:nu] + 1j * sol[nu:]
    a, d, p = u[0], u[1], u[2:]
    paths, rms = [], []
    for i, (z, b) in enumerate(zip(targets, choice)):
        Tb, ph = bodies[b]; w = a * Tb + np.exp(1j * ph) * p[i] + d
        paths.append(w); rms.append(np.sqrt(np.mean(np.abs(w - z) ** 2)))
    return a, d, p, np.array(rms), paths

def hausdorff_stroke(w, stroke):
    S = np.array(stroke, float); W = np.c_[w.real, w.imag]; W2 = np.vstack([W, W[:1]])
    Ls = np.r_[0, np.cumsum(np.hypot(*np.diff(S, axis=0).T))]
    probe = np.c_[np.interp(np.linspace(0, Ls[-1], 200), Ls, S[:, 0]), np.interp(np.linspace(0, Ls[-1], 200), Ls, S[:, 1])]
    return max(seg_dist(W, S[:-1], S[1:]).max(), seg_dist(probe, W2[:-1], W2[1:]).max())

class Problem:
    def __init__(self, strokes, D):
        self.strokes = strokes; self.D = D; self.m = len(strokes)
        self.base = [stroke_target(s) for s in strokes]
        self.base = [b[:, 0] + 1j * b[:, 1] for b in self.base]
        self.H = max(max(p[1] for p in s) for s in strokes) - min(min(p[1] for p in s) for s in strokes)
        self.nb = 3 + 2 * D
    def decode(self, x):
        shape = x[:nparams(self.D)]; rest = x[nparams(self.D):]
        choice = [int(v) % self.nb for v in rest[:self.m]]
        targets = []
        for i in range(self.m):
            tau = rest[self.m + i]; rev = tau >= 1; sh = int((tau % 1) * N)
            z = self.base[i][::-1] if rev else self.base[i]
            targets.append(np.roll(z, sh))
        return shape, choice, targets
    def score(self, x, full=False):
        shape, choice, targets = self.decode(x)
        bodies, ok, mu = kinematics(shape, self.D)
        if not ok: return 10.0
        a, d, p, rms, paths = fit(bodies, targets, choice)
        if abs(a) < 1e-6: return 10.0
        s = rms.max() / self.H
        pen = 0.0
        if mu < MINMU: pen += (MINMU - mu) / 100
        # reach: every pin and pen, over the turn, in letter heights
        pts = [a * Tb + d for Tb, ph in bodies] + paths
        for bix in range(len(bodies)):
            pass
        allp = np.concatenate(pts)
        span = max(np.ptp(allp.real), np.ptp(allp.imag)) / self.H
        if span > MAXSPAN: pen += (span - MAXSPAN) / 10
        # speed: the fastest point (pin or pen) in cranks a radian of the crank
        crank = abs(a)
        v = max(np.abs(np.diff(np.r_[q, q[:1]])).max() for q in pts) / (2 * np.pi / N) / crank
        if v > MAXSPEED: pen += (v - MAXSPEED) / 100
        # pens apart: no two pens closer than PENGAP letter heights at any moment (so their tips,
        # drops and feet can pass; onecrank_stack.py checks the build). 0: not asked.
        gap = np.inf
        if PENGAP > 0 and len(paths) > 1:
            gap = min(np.abs(paths[i] - paths[k]).min() for i in range(len(paths)) for k in range(i)) / self.H
            if gap < PENGAP: pen += (PENGAP - gap)
        if full:
            h = [hausdorff_stroke(w, st) / self.H for w, st in zip(paths, self.strokes)]
            return dict(score=s + pen, rms=rms / self.H, h=h, span=span, speed=v, mu=mu, choice=choice, gap=float(min(gap, 99)),
                        a=[a.real, a.imag], d=[d.real, d.imag], p=[[q.real, q.imag] for q in p], shape=list(map(float, shape)))
        return s + pen
    def bounds(self):
        bd = [(-4, 4), (-4, 4), (0.3, 6), (0.3, 6), (-1, 1)]
        for j in range(self.D):
            bd += [(0, 3 + 2 * j + 1 - 1e-6), (0, 3 + 2 * j + 1 - 1e-6), (-4, 4), (-4, 4), (-4, 4), (-4, 4), (0.3, 7), (0.3, 7), (-1, 1)]
        bd += [(0, self.nb - 1e-6)] * self.m + [(0, 2 - 1e-9)] * self.m
        return bd

def search(strokes, D, seed=0, pop=40, gens=600):
    from scipy.optimize import differential_evolution
    P = Problem(strokes, D)
    r = differential_evolution(P.score, P.bounds(), seed=seed, popsize=pop, maxiter=gens, tol=1e-9, mutation=(0.5, 1.0),
                               recombination=0.9, polish=False, init="sobol")
    return P, r.x, P.score(r.x, full=True)

# ---- the polish: the true error (the worst pen's Hausdorff distance), the pens' timings continuous
def _roll(z, f):
    """z rolled by f samples, f fractional (periodic, linear between samples)"""
    i = int(np.floor(f)); w = f - i
    return (1 - w) * np.roll(z, i) + w * np.roll(z, i + 1)
def true_error(P, x, full=False):
    shape, choice, _ = P.decode(x)
    rest = x[nparams(P.D):]; targets = []
    for i in range(P.m):
        tau = rest[P.m + i]; rev = tau >= 1
        z = P.base[i][::-1] if rev else P.base[i]
        targets.append(_roll(z, (tau % 1) * N))
    bodies, ok, mu = kinematics(shape, P.D)
    if not ok: return 10.0
    a, d, p, rms, paths = fit(bodies, targets, choice)
    h = max(hausdorff_stroke(w, st) for w, st in zip(paths, P.strokes)) / P.H
    pen = P.score(x) - rms.max() / P.H      # (the reach, speed, transmission penalties)
    return h + max(0.0, pen)
def polish(P, x, iters=3000):
    from scipy.optimize import minimize
    m = P.m; idx_choice = list(range(nparams(P.D), nparams(P.D) + m))
    keep = x.copy()
    free = [i for i in range(len(x)) if i not in idx_choice]
    def f(y):
        z = keep.copy(); z[free] = y
        z[nparams(P.D) + m:] = np.clip(z[nparams(P.D) + m:], 0, 2 - 1e-9)
        return true_error(P, z)
    r = minimize(f, x[free], method="Nelder-Mead", options=dict(maxiter=iters, maxfev=iters, xatol=1e-6, fatol=1e-7, adaptive=True))
    out = keep.copy(); out[free] = r.x; out[nparams(P.D) + m:] = np.clip(out[nparams(P.D) + m:], 0, 2 - 1e-9)
    return out, r.fun

# ---- the staged search: sizes grown with a warm start, then a polish on the true error
def fine_strokes(c):
    import final2 as F2
    if c in F2.FINE: return [st for _, sts in F2.FINE[c] for st in sts]
    return None
def warm_pop(P, prev_x, prevD, n, rng):
    """a population for P (D dyads) from the best of prevD dyads: its shape, a random new dyad, its pens"""
    bd = np.array(P.bounds()); pop = []
    oldshape = prev_x[:nparams(prevD)]; rest = prev_x[nparams(prevD):]
    while len(pop) < n:
        x = bd[:, 0] + rng.random(len(bd)) * (bd[:, 1] - bd[:, 0])
        x[:nparams(prevD)] = oldshape
        x[nparams(P.D):] = rest
        if len(pop) > n // 4:   # (the rest jittered a little)
            x[:nparams(prevD)] += rng.normal(0, 0.03, nparams(prevD)); x = np.clip(x, bd[:, 0], bd[:, 1] - 1e-9)
        if P.score(x) < 9: pop.append(x)
    return np.array(pop)
def staged(strokes, Dmax=2, seeds=(0, 1), pop=15, gens=500, log=print):
    from scipy.optimize import differential_evolution
    rng = np.random.default_rng(0); best = {}
    for D in range(Dmax + 1):
        P = Problem(strokes, D); runs = []
        for sd in (seeds if D < 2 else seeds[:1]):      # (the bigger sizes start warm: one run)
            kw = dict(seed=sd, popsize=pop, maxiter=gens, tol=1e-9, mutation=(0.5, 1.0), recombination=0.9, polish=False)
            if D > 0 and sd == seeds[0]:
                init = warm_pop(P, best[D - 1][0], D - 1, pop * len(P.bounds()), rng); kw["init"] = init
            else: kw["init"] = "sobol"
            r = differential_evolution(P.score, P.bounds(), **kw); runs.append((r.fun, r.x))
        f, x = min(runs, key=lambda q: q[0])
        if D > 0 and best[D - 1][1] < f:      # (never worse than the smaller size)
            x = warm_pop(P, best[D - 1][0], D - 1, 1, rng)[0]; f = P.score(x)
        best[D] = (x, f)
        xp, hp = polish(P, x)
        res = P.score(xp, full=True)
        if max(res["h"]) > max(P.score(x, full=True)["h"]): xp = x; res = P.score(x, full=True)
        x = xp
        log("DRESULT " + json.dumps(dict(D=D, bars=4 + 2 * D, pens=len(strokes), x=list(map(float, x)), **res),
                                   default=lambda o: o.tolist() if hasattr(o, "tolist") else str(o)))
    return best
if __name__ == "__main__":
    # python3 onecrank.py LETTER [split: multi|fine] [Dmax] [gens]
    import multi as MU
    c = sys.argv[1]; split = sys.argv[2] if len(sys.argv) > 2 else "multi"
    Dmax = int(sys.argv[3]) if len(sys.argv) > 3 else 2; gens = int(sys.argv[4]) if len(sys.argv) > 4 else 500
    strokes = (fine_strokes(c) if split == "fine" else None) or (LT.LETTERS[c] if split == "letters" else None) or MU.MULTI.get(c) or LT.LETTERS[c]
    print("LETTER", c, split, len(strokes), "pens", flush=True)
    staged(strokes, Dmax, gens=gens, log=lambda s: print(s, flush=True))

# ---- as a mechanism of bodies and pins (for linksolve and mech-play.lua), in the letter's units
def to_mech(res, D, strokes):
    """res: a DRESULT. Returns (Mech, pens [(body, local)]) built at t = 0"""
    sys.path.insert(0, __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "study"))
    from linksolve import Mech
    x = np.array(res["shape"]); a = complex(*res["a"]); d = complex(*res["d"])
    bodies, ok, mu = kinematics(x, D)
    W = lambda z: np.array([(a * z + d).real, (a * z + d).imag])
    M = Mech(); ids = []
    for (Tb, ph) in bodies:
        w = W(Tb[0]); ids.append(M.body(w[0], w[1], ph[0] + np.angle(a)))
    def bpt(bix, loc, nb):
        if bix == nb: return loc          # (the ground)
        Tb, ph = bodies[bix]; return Tb[0] + np.exp(1j * ph[0]) * loc
    o2 = complex(x[0], x[1]); A0 = 1 + 0j
    B0 = bodies[1][0][0] + np.exp(1j * bodies[1][1][0]) * x[2]
    M.pin(0, ids[0], W(0)); M.pin(ids[0], ids[1], W(A0)); M.pin(ids[1], ids[2], W(B0)); M.pin(0, ids[2], W(o2))
    k = 5; nb = 3
    for j in range(D):
        bi, bj = int(x[k]) % (nb + 1), int(x[k + 1]) % (nb + 1)
        pu, pv = complex(x[k + 2], x[k + 3]), complex(x[k + 4], x[k + 5]); l1 = x[k + 6]
        k += 9
        l1b, l2b = ids[nb], ids[nb + 1]
        P0, Q0 = bpt(bi, pu, nb), bpt(bj, pv, nb)
        E0 = bodies[nb][0][0] + np.exp(1j * bodies[nb][1][0]) * l1
        M.pin(0 if bi == nb else ids[bi], l1b, W(P0)); M.pin(0 if bj == nb else ids[bj], l2b, W(Q0)); M.pin(l1b, l2b, W(E0))
        nb += 2
    M.drive = (ids[0], M.poses[ids[0]][2])
    pens = []
    for b, p in zip(res["choice"], res["p"]):
        Tb, ph = bodies[b]; w = a * Tb[0] + np.exp(1j * ph[0]) * complex(*p) + d
        pens.append((ids[b], M.local(ids[b], np.array([w.real, w.imag]))))
    return M, pens
