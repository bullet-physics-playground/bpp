"""the kit for Daisy: the written part cut greedily into the longest pieces
that a straight line or a circular arc fits within the tolerance, each piece
a pen on one kit part (rocker 4 bars to 100 deg, six-bar to 190, eight-bar
to 280; a line: a rocker as a flat arc where its radius allows, else
Chebyshev's six)"""
import numpy as np, math, daisy as D
W = D.written(); H = D.HEIGHT
def dense(P, step=0.25):
    out = [P[0]]
    for a, b in zip(P[:-1], P[1:]):
        n = max(1, int(np.ceil(np.hypot(*(b - a)) / step))); out += [a + (b - a) * t for t in np.linspace(0, 1, n + 1)[1:]]
    return np.array(out)
P = dense(W)
def fit(Q, tol):
    """('line', length) or ('arc', sweep) if one fits within tol, else None"""
    a, b = Q[0], Q[-1]; d = b - a; L = np.hypot(*d)
    if L > 1e-9:
        n = np.array([-d[1], d[0]]) / L; tpar = (Q - a) @ (d / L)
        # (within tol of the segment itself: a piece that goes out and comes back is not one line)
        if np.abs((Q - a) @ n).max() <= tol and tpar.min() >= -tol and tpar.max() <= L + tol: return ("line", L)
    A = np.c_[2 * Q, np.ones(len(Q))]; bb = (Q ** 2).sum(1)
    try: cx, cy, k = np.linalg.lstsq(A, bb, rcond=None)[0]
    except Exception: return None
    R = math.sqrt(max(1e-12, k + cx * cx + cy * cy))
    if np.abs(np.hypot(Q[:, 0] - cx, Q[:, 1] - cy) - R).max() > tol: return None
    ang = np.unwrap(np.arctan2(Q[:, 1] - cy, Q[:, 0] - cx)); sw = math.degrees(abs(ang[-1] - ang[0]))
    lo, hi = min(ang[0], ang[-1]), max(ang[0], ang[-1]); slack = tol / R
    if sw > 280 or ang.min() < lo - slack or ang.max() > hi + slack: return None   # (and within its own sweep)
    return ("arc", sw, R)
def bars_for(f, tol):
    if f[0] == "line":
        return 4 if f[1] ** 2 / (8 * tol) <= 4 * H else 6
    sw = f[1]; return 4 if sw <= 100 else 6 if sw <= 190 else 8
def cut(frac):
    """the pieces: [(kind, (i, j), fit)]"""
    tol = frac * H; i = 0; out = []
    while i < len(P) - 1:
        j = i + 2
        while j <= len(P) and fit(P[i:j], tol): j += 1
        j = max(i + 2, j - 1); out.append((i, j)); i = j - 1
    return out
if __name__ == "__main__":
  for name, frac in (("sloppy", 0.08), ("ok", 0.04), ("very good", 0.02)):
    tol = frac * H; i = 0; parts = []
    for (i, j) in cut(frac): parts.append(fit(P[i:j], tol) or ("line", np.hypot(*(P[j - 1] - P[i]))))
    b = sum(bars_for(f, tol) for f in parts)
    print(f"{name}: {len(parts)} pens ({sum(f[0]=='line' for f in parts)} lines, {sum(f[0]=='arc' for f in parts)} arcs), {b} bars")
