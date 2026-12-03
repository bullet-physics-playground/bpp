"""symfit.py -- Hoecken's slider fitted to a mirror-symmetric stroke, symmetric by
construction (William, 2026-12-02: the U by one Hoecken was lopsided).

Hoecken's path is mirror-symmetric about the line through its crank's pivot and
its collar's pivot, when the pen is on the rod. So: both pivots on one axis, the
pen on the rod, and the sweep even about the axis. fitfam's place() lays the
path's ends on the stroke's ends, which keeps the axis: the ends are a mirror pair.

  python3 symfit.py "U whole"     -> replaces the Hoecken line of famfit/<shape>.jsonl
"""
import sys, os, json, math, time, numpy as np
from scipy.optimize import differential_evolution, minimize
import fitfam as FF, families as FM

def members(V):
    """V (n, 5): crank pivot height, crank length, collar height, pen along the rod, half sweep -> fitfam's own-frame X"""
    oy, r, cy, s, phi = V.T
    O = np.c_[np.zeros_like(oy), oy]; C = np.c_[np.zeros_like(cy), cy]
    a = -math.pi / 2 - phi                                         # (the sweep even about straight down)
    A0 = O + r[:, None] * np.c_[np.cos(a), np.sin(a)]
    e = C - A0; e /= np.maximum(np.hypot(*e.T), 1e-9)[:, None]
    P0 = A0 + s[:, None] * e
    raw = (2 * phi - FF.MINSWEEP) / (2 * math.pi - FF.MINSWEEP)    # (fitfam.sweep_of's inverse, counter-clockwise)
    return np.c_[O, A0, C, P0, raw]

def fit(shape_name, gens=300):
    t0 = time.time()
    F = [f for f in FM.families() if f["chain"] == "Hoecken"][0]; fam = FM.make(F, FF.NSTEPS); shape = FF.Shape(shape_name)
    B = [(-1.5, 1.5), (0.05, 1.0), (-1.5, 1.5), (-3, 3), (math.pi / 2, math.pi - 0.01)]
    f = lambda V: FF.evaluate(fam, shape, members(V.T))
    r = differential_evolution(f, B, maxiter=gens, popsize=20, seed=0, vectorized=True, updating="deferred", polish=False, tol=1e-9)
    p = minimize(lambda v: FF.evaluate(fam, shape, members(v[None]))[0], r.x, method="Nelder-Mead", options=dict(maxiter=3000, xatol=1e-8, fatol=1e-10))
    v = p.x if p.fun < r.fun else r.x
    cost, d, Xs = FF.evaluate(fam, shape, members(v[None]), detail=True)
    return dict(family=F["label"], shape=shape.name, cost=float(cost[0]), **{k: float(x[0]) for k, x in d.items()},
                x=Xs[0].tolist(), seconds=round(time.time() - t0, 1), gens=gens, symmetric=True)

if __name__ == "__main__":
    for name in sys.argv[1:]:
        res = fit(name)
        fn = os.path.join(FF.OUT, name.replace(" ", "_") + ".jsonl")
        rows = [json.loads(l) for l in open(fn)] if os.path.exists(fn) else []
        rows = [q for q in rows if q["family"] != res["family"]] + [res]
        open(fn, "w").write("".join(json.dumps(q) + "\n" for q in rows))
        print(f"{name} | symmetric Hoecken: {100 * res['h']:.2f}% (span {res['span']:.2f}, speed {res['speed']:.1f}, sweep {res['sweep']:.0f} deg, path {res['long']:.2f}x) {res['seconds']} s")
