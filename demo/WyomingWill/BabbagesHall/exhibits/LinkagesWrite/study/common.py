"""shared: the letters' walks, Bill's curve, Hausdorff error."""
import sys, math, numpy as np
import os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "synthesis"))
import letters as LT
from scipy.interpolate import CubicSpline
from scipy.spatial import cKDTree

LEVELS = [("sloppy", 0.08), ("ok", 0.04), ("very good", 0.02)]

def dense(poly, step=0.003):
    P = np.array(poly, float); out = [P[0]]
    for a, b in zip(P[:-1], P[1:]):
        n = max(1, int(np.ceil(np.hypot(*(b - a)) / step)))
        out += [a + (b - a) * t for t in np.linspace(0, 1, n + 1)[1:]]
    return np.array(out)

def letter_target(L):
    return np.vstack([dense(s) for s in LT.LETTERS[L]])

def letter_walk(L, n=1024):
    return LT.timed(LT.walk(LT.LETTERS[L]), n)

def bill_curve(n=1024):
    x = [0.15,0.10,0.05,0.10,0.35,0.55,0.45,0.20,0.48,0.62,0.45,0.18,0.72,0.85,0.82,0.95,
         1.22,1.38,1.28,1.15,1.25,1.45,1.72,1.88,1.78,1.65,1.75,2.00,1.80,1.10,0.40,0.15]
    y = [0.05,0.80,1.55,1.60,1.55,1.25,0.90,0.85,0.80,0.45,0.05,0.05,0.15,0.65,0.10,0.05,
         0.45,1.45,1.60,1.40,0.25,0.05,0.45,1.45,1.60,1.40,0.25,0.05,-0.35,-0.45,-0.35,0.05]
    t = np.linspace(0, 1, len(x))
    cx, cy = CubicSpline(t, x, bc_type="periodic"), CubicSpline(t, y, bc_type="periodic")
    te = np.linspace(0, 1, n, endpoint=False)
    return np.c_[cx(te), cy(te)]

def daisy_curve(n=1024):
    """the cursive "Daisy" William's cam was evolved to draw (its targets.daisy:
    628 pixel points), y up, its pixel steps smoothed (1 px), height 1 (daisy.npy)"""
    import os
    R = np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), "daisy.npy"))
    if n == len(R): return R
    Q = np.vstack([R, R[:1]]); s = np.r_[0, np.cumsum(np.hypot(*np.diff(Q, axis=0).T))]
    ss = np.linspace(0, s[-1], n, endpoint=False)
    return np.c_[np.interp(ss, s, Q[:, 0]), np.interp(ss, s, Q[:, 1])]

def hausdorff(A, B):
    """two-sided, A and B as point arrays (A drawn closed: densified)"""
    A = dense(np.vstack([A, A[:1]]), 0.003)
    return max(cKDTree(B).query(A)[0].max(), cKDTree(A).query(B)[0].max())

def height(T): return T[:, 1].max() - T[:, 1].min()
