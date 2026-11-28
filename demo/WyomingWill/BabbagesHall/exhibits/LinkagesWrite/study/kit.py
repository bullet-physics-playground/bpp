"""the parts kit: every stroke split at its corners into straight pieces and
circular arcs (the O's ellipse apart), and what each part needs."""
import numpy as np, math, json
from common import *
def pieces(L):
    out = []
    for s in LT.LETTERS[L]:
        P = np.array(s, float)
        if L in "OQ" and len(P) > 30 and np.allclose(P[0], P[-1]):   # the ellipse
            out.append(("oval", P)); continue
        # split at corners > 25 degrees
        cut = [0]
        for i in range(1, len(P) - 1):
            u, w = P[i] - P[i - 1], P[i + 1] - P[i]
            a = math.degrees(math.acos(np.clip(np.dot(u, w) / np.linalg.norm(u) / np.linalg.norm(w), -1, 1)))
            if a > 25: cut.append(i)
        cut.append(len(P) - 1)
        for a, b in zip(cut, cut[1:]):
            Q = P[a:b + 1]
            # runs: a segment longer than 0.08 is straight; runs of short ones are arcs
            seglen = np.linalg.norm(np.diff(Q, axis=0), axis=1)
            runs = []
            for i, l in enumerate(seglen):
                kind = "line" if l > 0.08 else "arc"
                if runs and runs[-1][0] == kind: runs[-1][2] = i + 1
                else: runs.append([kind, i, i + 1])
            # (an arc run splits where it turns the other way: the S)
            sp = []
            for kind, i0, i1 in runs:
                if kind == "arc":
                    D = np.diff(Q[i0:i1 + 1], axis=0); cr = D[:-1, 0] * D[1:, 1] - D[:-1, 1] * D[1:, 0]
                    flips = [j + 1 for j in range(len(cr) - 1) if np.sign(cr[j]) != np.sign(cr[j + 1])]
                    edges = [i0] + [i0 + f for f in flips] + [i1]
                    sp += [["arc", e0, e1] for e0, e1 in zip(edges, edges[1:])]
                else: sp.append([kind, i0, i1])
            runs = sp
            for kind, i0, i1 in runs:
                R_ = Q[i0:i1 + 1]
                if kind == "line": out.append(("line", R_[[0, -1]]))
                else:
                    A = np.c_[2 * R_, np.ones(len(R_))]; bb = (R_ ** 2).sum(1)
                    cx, cy, k = np.linalg.lstsq(A, bb, rcond=None)[0]; R = math.sqrt(k + cx * cx + cy * cy)
                    ang = np.unwrap(np.arctan2(R_[:, 1] - cy, R_[:, 0] - cx))
                    out.append(("arc", (cx, cy, R, math.degrees(abs(ang[-1] - ang[0])), R_)))
    return out
if __name__ == "__main__":
    inv = {}
    for L in LT.LETTERS:
        ps = pieces(L); inv[L] = ps
        print(L, ", ".join("line %.2f" % np.linalg.norm(p[1][1] - p[1][0]) if p[0] == "line" else
                           ("arc r%.2f %3.0f deg" % (p[1][2], p[1][3]) if p[0] == "arc" else "oval") for p in ps))

RMAX = 4.0     # (letter heights: a rocker's pen no farther from its pivot)
def part_for(p, tol):
    """(part name, bars, error as a fraction of the letter's height)"""
    if p[0] == "oval": return ("oval (four-bar coupler curve)", 4, None)
    if p[0] == "line":
        l = float(np.linalg.norm(p[1][1] - p[1][0]))
        if l * l / (8 * tol) <= RMAX: return ("rocker, as a flat arc", 4, tol)
        return ("Chebyshev line", 6, 0.0025 * l)
    sw = p[1][3]
    if sw <= 100: return ("rocker", 4, 0)
    if sw <= 190: return ("six-bar arc", 6, 0)
    if sw <= 265: return ("eight-bar arc", 8, 0)
    return ("eight-bar arc + rocker", 12, 0)
def kit_table():
    rows = {}
    for L in LT.LETTERS:
        ps = pieces(L); row = []
        for name, tol in LEVELS:
            parts = [part_for(p, tol) for p in ps]
            pens = sum(2 if "+" in q[0] else 1 for q in parts)
            row.append((pens, sum(q[1] for q in parts), parts))
        rows[L] = row
    return rows
if __name__ == "__main__":
    import json
    S = json.load(open("searchbars.json")); F = json.load(open("fitletters.json"))
    R = kit_table()
    print("letter  search bars (s/ok/vg)   kit pens,bars (s/ok/vg)   gear arms (s/ok/vg)")
    tot = np.zeros(9)
    for L in LT.LETTERS:
        k = R[L]; f = [F[L][n]["m"] for n, _ in LEVELS]
        print(f"  {L}      {S[L][0]:3d} {S[L][1]:3d} {S[L][2]:3d}        " + "  ".join(f"{p},{b:2d}" for p, b, _ in k) + f"        {f[0]:2d} {f[1]:2d} {f[2]:2d}")
        tot += np.r_[S[L], [b for _, b, _ in k], f]
    print("  total  ", tot.astype(int))
