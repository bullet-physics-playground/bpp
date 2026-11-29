"""daisy.py -- William's "Daisy" as one closed curve: his cam's target (the
written part, points 0-245 of New/targets, its s redrawn) and a return
stroke like his cam's (a shallow arc along the baseline, from the y's end
back to the D's start). Units: the target file's, y down; Daisy is 39 tall.
  curve(n): n points, closed, evenly spaced along it (the pen at one speed)
  written(): the written part, as a polyline (for errors)"""
import os, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
def raw():
    return np.loadtxt(os.path.join(HERE, "targets_s_fixed"))
def written():
    return raw()[:246]
def return_arc(n=60):
    a, b = written()[-1], written()[0]                 # (91, 26) -> (29, 25)
    t = np.linspace(0, 1, n)[1:-1, None]
    m = (a + b) / 2 + np.array([0, -1.2])                # (the cam's arc bows up a little)
    return (1 - t) ** 2 * a + 2 * (1 - t) * t * m + t * t * b
def closed_poly():
    return np.vstack([written(), return_arc()])
def light_smooth(P, k=2):
    """a running mean over 2k+1 points, around the loop (the target's pixel steps)"""
    Q = np.zeros_like(P)
    for j in range(-k, k + 1): Q += np.roll(P, j, axis=0)
    return Q / (2 * k + 1)
def even(P, n):
    Pc = np.vstack([P, P[:1]]); L = np.r_[0, np.cumsum(np.hypot(*np.diff(Pc, axis=0).T))]
    s = np.linspace(0, L[-1], n, endpoint=False)
    return np.c_[np.interp(s, L, Pc[:, 0]), np.interp(s, L, Pc[:, 1])]
def curve(n=1024, smooth=True):
    P = closed_poly()
    if smooth: P = light_smooth(P)
    return even(P, n)
HEIGHT = 39.0
