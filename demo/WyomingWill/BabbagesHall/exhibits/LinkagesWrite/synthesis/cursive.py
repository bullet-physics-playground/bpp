"""cursive.py -- a cursive alphabet, a to z, for the exhibit's way (item 2).

The letters are the Hershey "scripts" font (A. V. Hershey, 1967, public
domain; the HersheyFonts package), each letter as Hershey drew it, with its
lead-in and its exit, so letters set side by side join into a word. The
font's points lie on a coarse grid, so each stroke is smoothed: it is cut at
its cusps (where the pen turns back, more than CUSP degrees), each piece
between cusps gets a smoothing spline, and the cusps stay sharp.

The units are the l's height (baseline 0, the l's top 1), so a cursive l is
as tall as a capital in letters.py and the tolerances mean the same: the
x-height is 0.43, a descender reaches -0.57.

  LETTERS[c]  the letter's strokes (each a polyline the pen draws without
              lifting: the body, and the i's and j's dots, the t's and x's
              second strokes)
  pieces(st)  a stroke cut at its cusps
  python3 cursive.py [fig.png]   -> the alphabet drawn
"""
import math, numpy as np
from scipy.interpolate import splprep, splev

UNIT, BASE = 21.0, 9.0          # (Hershey scripts: the baseline at y = 9, the l's top at -12, y down)
CUSP = 120.0                    # degrees: a turn sharper than this is a cusp
STEP = 0.01                     # the smoothed strokes' spacing, in l heights
STUB = 0.05                     # an end piece shorter than this (a hook of the font's grid) is trimmed off

def _raw(c):
    from HersheyFonts import HersheyFonts
    f = HersheyFonts(); f.load_default_font("scripts")
    strokes = [[(x / UNIT, (BASE - y) / UNIT) for x, y in st] for st in f.strokes_for_text(c)]
    x0 = min(p[0] for st in strokes for p in st)
    return [[(x - x0, y) for x, y in st] for st in strokes]

def _cusps(P):
    """indices of P's interior points where it turns more than CUSP degrees"""
    out = []
    for i in range(1, len(P) - 1):
        u, w = P[i] - P[i - 1], P[i + 1] - P[i]
        nu, nw = np.hypot(*u), np.hypot(*w)
        if nu < 1e-9 or nw < 1e-9: continue
        if math.degrees(math.acos(max(-1, min(1, np.dot(u, w) / nu / nw)))) > CUSP: out.append(i)
    return out

def _smooth(P):
    """a cusp-free piece of a Hershey stroke, smoothed and resampled every STEP"""
    P = P[np.r_[True, np.hypot(*np.diff(P, axis=0).T) > 1e-9]]
    if len(P) < 3:
        L = np.hypot(*(P[-1] - P[0])); n = max(2, int(L / STEP) + 1)
        return np.c_[np.linspace(P[0, 0], P[-1, 0], n), np.linspace(P[0, 1], P[-1, 1], n)]
    k = min(3, len(P) - 1)
    # (the grid is 1/21; let the spline stray about a third of a grid step from each point)
    tck, u = splprep([P[:, 0], P[:, 1]], k=k, s=len(P) * (0.35 / UNIT) ** 2)
    fine = np.array(splev(np.linspace(0, 1, 2000), tck)).T
    fine[0], fine[-1] = P[0], P[-1]                       # (the ends stay put: they are cusps or stroke ends)
    s = np.r_[0, np.cumsum(np.hypot(*np.diff(fine, axis=0).T))]
    n = max(2, int(s[-1] / STEP) + 1); q = np.linspace(0, s[-1], n)
    return np.c_[np.interp(q, s, fine[:, 0]), np.interp(q, s, fine[:, 1])]

def letter(c):
    out = []
    for st in _raw(c):
        P = np.array(st, float)
        cut = [0] + _cusps(P) + [len(P) - 1]
        parts = [_smooth(P[a:b + 1]) for a, b in zip(cut[:-1], cut[1:])]
        S = np.vstack([parts[0]] + [p[1:] for p in parts[1:]])
        # (trim the end pieces shorter than STUB, the smoothed stroke's cusps
        # taken again: they are hooks of the font's grid, a third of a step)
        length = lambda q: np.hypot(*np.diff(np.array(q), axis=0).T).sum()
        while True:
            ps = pieces(S)
            if len(ps) > 1 and length(ps[0]) < STUB: S = np.array(ps[0][-1:] + [q for p in ps[1:] for q in p[1:]])
            elif len(ps) > 1 and length(ps[-1]) < STUB: S = np.array([q for p in ps[:-1] for q in p[:-1]] + ps[-1][:1])
            else: break
        out.append([tuple(map(float, q)) for q in S])
    return out

def pieces(stroke):
    """a smoothed stroke cut at its cusps: a list of polylines, end to end"""
    P = np.array(stroke, float); cut = [0] + _cusps(P) + [len(P) - 1]
    return [[tuple(q) for q in P[a:b + 1]] for a, b in zip(cut[:-1], cut[1:])]

LETTERS = {c: letter(c) for c in "abcdefghijklmnopqrstuvwxyz"}

if __name__ == "__main__":
    import sys, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    fig, ax = plt.subplots(figsize=(15, 3)); x = 0.0
    for c, sts in LETTERS.items():
        for st in sts:
            S = np.array(st); ax.plot(S[:, 0] + x, S[:, 1], "k", lw=1.2)
            for p in pieces(st)[1:]: ax.plot(p[0][0] + x, p[0][1], "o", ms=3, color="tab:red")
        ax.text(x + 0.2, -0.85, c, fontsize=9, color="0.4")
        x += max(p[0] for st in sts for p in st) + 0.15
    for y in (0, 9 / 21, 1): ax.axhline(y, color="0.85", lw=0.6, zorder=0)
    ax.set_aspect("equal"); ax.axis("off"); plt.tight_layout()
    plt.savefig(sys.argv[1] if len(sys.argv) > 1 else "fig-cursive.png", dpi=110)
