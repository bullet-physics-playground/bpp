"""linksolve.py -- a planar mechanism solver that knows only bodies and pins.

Each body has a pose (x, y, phi); a pin joins a point fixed in one body to a
point fixed in another (2 equations). Body 0 is the ground. One body, the
crank, is driven: its angle is set. The solver follows the mechanism as the
crank turns, from a given assembly, by Gauss-Newton steps from the last
pose (so it stays on whatever branch the bars allow: it is never told which
one is wanted). Over-constrained (braced) mechanisms are fine: the
equations are solved in the least-squares sense and the residual reported."""
import numpy as np
from scipy.optimize import least_squares

class Mech:
    def __init__(self):
        self.poses = [np.zeros(3)]       # ground
        self.names = ["ground"]
        self.pins = []                   # (a, pa_local, b, pb_local)
        self.drive = None                # (body, phi0)
    def body(self, x, y, phi, name=""):
        self.poses.append(np.array([x, y, phi], float)); self.names.append(name); return len(self.poses) - 1
    def local(self, b, world):
        x, y, ph = self.poses[b]; c, s = np.cos(ph), np.sin(ph)
        dx, dy = world[0] - x, world[1] - y
        return np.array([c * dx + s * dy, -s * dx + c * dy])
    def pin(self, a, b, world):
        """pin bodies a and b together at the world point (in the current poses)"""
        self.pins.append((a, self.local(a, world), b, self.local(b, world)))
    def bar(self, p, q, name=""):
        """a body along p -> q (its frame at p, x along the bar)"""
        return self.body(p[0], p[1], np.arctan2(q[1] - p[1], q[0] - p[0]), name)
    @staticmethod
    def wpt(pose, loc):
        x, y, ph = pose; c, s = np.cos(ph), np.sin(ph)
        return np.array([x + c * loc[0] - s * loc[1], y + s * loc[0] + c * loc[1]])
    def world(self, b, loc, poses=None):
        P = self.poses if poses is None else poses
        return self.wpt(P[b], loc)
    def residual(self, flat, phi):
        P = [np.zeros(3)] + list(flat.reshape(-1, 3))
        r = []
        for a, pa, b, pb in self.pins:
            r.extend(self.wpt(P[a], pa) - self.wpt(P[b], pb))
        cb, ph0 = self.drive
        r.append(10 * (P[cb][2] - phi))
        return np.array(r)
    def solve(self, phi):
        x0 = np.concatenate(self.poses[1:])
        sol = least_squares(self.residual, x0, args=(phi,), method="lm", xtol=1e-14, ftol=1e-14, gtol=1e-14)
        new = [np.zeros(3)] + list(sol.x.reshape(-1, 3))
        jump = max(np.hypot(*(n[:2] - o[:2])) for n, o in zip(new[1:], self.poses[1:]))
        self.poses = new
        return np.abs(sol.fun).max(), jump
    def run(self, phis, watch):
        """turn the crank through the angles; watch(mech) -> a value per step"""
        out, worst, wjump = [], 0, 0
        for ph in phis:
            r, j = self.solve(ph); worst = max(worst, r); wjump = max(wjump, j)
            out.append(watch(self))
        return out, worst, wjump

# ---- a fast vectorized Newton solve (sparse analytic Jacobian), for big mechanisms
import scipy.sparse as sp
import scipy.sparse.linalg as spl
def _prep(m):
    A = np.array([p[0] for p in m.pins]); B = np.array([p[2] for p in m.pins])
    PA = np.array([p[1] for p in m.pins]); PB = np.array([p[3] for p in m.pins])
    m._prep = (A, B, PA, PB)
def _resjac(m, X, phi):
    A, B, PA, PB = m._prep
    P = np.vstack([np.zeros(3), X.reshape(-1, 3)])
    def w(I, L):
        c, s = np.cos(P[I, 2]), np.sin(P[I, 2])
        wx = P[I, 0] + c * L[:, 0] - s * L[:, 1]; wy = P[I, 1] + s * L[:, 0] + c * L[:, 1]
        dx = -s * L[:, 0] - c * L[:, 1]; dy = c * L[:, 0] - s * L[:, 1]
        return wx, wy, dx, dy
    ax, ay, adx, ady = w(A, PA); bx, by, bdx, bdy = w(B, PB)
    npin = len(A); cb = m.drive[0]
    r = np.concatenate([ax - bx, ay - by, [10 * (P[cb, 2] - phi)]])
    rows, cols, vals = [], [], []
    def add(rowoff, I, sign, d):
        ok = I > 0; ii = np.nonzero(ok)[0]; base = 3 * (I[ok] - 1)
        # x
        if rowoff == 0: rows.append(ii); cols.append(base); vals.append(sign * np.ones(len(ii)))
        else: rows.append(ii + npin); cols.append(base + 1); vals.append(sign * np.ones(len(ii)))
        rows.append(ii + rowoff); cols.append(base + 2); vals.append(sign * d[ok])
    add(0, A, 1, adx); add(npin, A, 1, ady); add(0, B, -1, bdx); add(npin, B, -1, bdy)
    rows.append(np.array([2 * npin])); cols.append(np.array([3 * (cb - 1) + 2])); vals.append(np.array([10.0]))
    J = sp.csr_matrix((np.concatenate(vals), (np.concatenate(rows), np.concatenate(cols))), shape=(2 * npin + 1, X.size))
    return r, J
def fast_solve(m, phi, iters=30, lam=1e-9):
    if not hasattr(m, "_prep"): _prep(m)
    X = np.concatenate(m.poses[1:]); X0 = X.copy()
    for it in range(iters):
        r, J = _resjac(m, X, phi)
        if np.abs(r).max() < 1e-12: break
        H = (J.T @ J).tocsc() + lam * sp.identity(X.size, format="csc")
        dx = spl.spsolve(H, J.T @ r)
        X = X - dx
    r, _ = _resjac(m, X, phi)
    new = [np.zeros(3)] + list(X.reshape(-1, 3))
    jump = np.abs((X - X0).reshape(-1, 3)[:, :2]).max()
    m.poses = new
    return np.abs(r).max(), jump
Mech.solve = fast_solve

def run_pred(m, phis, watch, iters=40):
    """as run, with a secant predictor (the next pose guessed from the last two)"""
    out, worst, wjump, prev, bad = [], 0, 0, None, []
    for i, ph in enumerate(phis):
        cur = [p.copy() for p in m.poses]
        if prev is not None: m.poses = [2 * c - p for c, p in zip(cur, prev)]
        r, j = fast_solve(m, ph, iters)
        jj = max(np.hypot(*(n[:2] - o[:2])) for n, o in zip(m.poses[1:], cur[1:]))
        prev = cur; worst = max(worst, r); wjump = max(wjump, jj)
        if r > 1e-6: bad.append((i, ph, r))
        out.append(watch(m))
    return out, worst, wjump, bad

def run_adaptive(m, phis, watch, tol=1e-7, depth=8, iters=40):
    """as run_pred, but a step that doesn't converge to tol is cut in half and
    tried again (to depth halvings): for linkages with near-flat moments"""
    out, worst, nsub = [], 0.0, [0]
    hist = [[p.copy() for p in m.poses]]
    def step(ph, prev2):
        cur = [p.copy() for p in m.poses]
        if prev2 is not None: m.poses = [2 * c - p for c, p in zip(cur, prev2)]
        r, j = fast_solve(m, ph, iters)
        return r, cur
    last_phi = [None]
    def go(ph0, ph1, d, prev2):
        save = [p.copy() for p in m.poses]
        r, cur = step(ph1, prev2 if d == 0 else None)
        if r <= tol or d >= depth: return r, cur
        m.poses = save; nsub[0] += 1
        mid = (ph0 + ph1) / 2
        r1, c1 = go(ph0, mid, d + 1, None)
        r2, c2 = go(mid, ph1, d + 1, None)
        return max(r1, r2), save
    prev2, ph_prev = None, phis[0] - (phis[1] - phis[0])
    for ph in phis:
        r, cur = go(ph_prev, ph, 0, prev2)
        prev2 = cur; ph_prev = ph; worst = max(worst, r)
        out.append(watch(m))
    return out, worst, nsub[0]
