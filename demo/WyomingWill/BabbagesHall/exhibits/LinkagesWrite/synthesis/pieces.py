"""pieces.py -- a drawing's linkages ("specs", judge.py) as members of their
families: laid on the letter, turned or mirrored, traced, and checked for what
the eye and the build need (William, 2026-12-02): the pen's speed even (no
burst over fitfam.EVEN times its usual), and Hoecken's pen on the rod clear of
the collar's travel along it.

A spec: {"kind": "line", a, b} | {"kind": "fam", family, x} | {"kind": "arc", pts}
| {"kind": "exhibit", letter, level, index}; any of them may add
turned: [x, y]  (half a turn about the point), mirror_x: x0, mirror_y: y0."""
import json, math, os, numpy as np
import families as FM, fitfam as FF
HERE = os.path.dirname(os.path.abspath(__file__))
FAMS = {f["label"]: f for f in FM.families()}
LINE = [json.loads(l) for l in open(os.path.join(HERE, "famfit", "line.jsonl")) if "Hoecken" in l][0]
LINE_S = np.array(FF.SHAPES["line"], float)

def moves(spec):
    """the spec's turn or mirror as (m, b, mirrored): z -> m z + b, or m conj(z) + b"""
    if spec.get("turned"): return -1, 2 * complex(*spec["turned"]), False
    if spec.get("mirror_x") is not None: return -1, 2 * spec["mirror_x"], True
    if spec.get("mirror_y") is not None: return 1, 2j * spec["mirror_y"], True
    return 1, 0, False

def move_pts(P, spec):
    m, b, mir = moves(spec); z = np.asarray(P, float); z = z[..., 0] + 1j * z[..., 1]
    z = m * (np.conj(z) if mir else z) + b
    return np.stack([z.real, z.imag], -1)

def similarity(x, m, b, nj, mirrored=False):
    x = np.array(x, float); P = x[:2 * nj + 2].reshape(-1, 2); z = P[:, 0] + 1j * P[:, 1]
    z = m * (np.conj(z) if mirrored else z) + b
    return np.r_[np.c_[z.real, z.imag].ravel(), -x[-1] if mirrored else x[-1]]     # (mirrored, its crank turns the other way)

def member(spec):
    """(family record, x) of a line, fam or arc spec, turned or mirrored as it says"""
    if spec["kind"] == "line":
        f = FAMS[LINE["family"]]; a, b = complex(*spec["a"]), complex(*spec["b"])
        s0, s1 = complex(*LINE_S[0]), complex(*LINE_S[-1]); m = (b - a) / (s1 - s0)
        return f, similarity(LINE["x"], m, a - m * s0, 3)
    if spec["kind"] == "arc":
        P = np.array(spec["pts"], float); A = np.c_[2 * P, np.ones(len(P))]; s = np.linalg.lstsq(A, (P ** 2).sum(1), rcond=None)[0]
        c = s[:2]; ang = np.unwrap(np.arctan2(P[:, 1] - c[1], P[:, 0] - c[0]))
        return FAMS["arm"], np.r_[c, P[0], P[0], ang[-1] - ang[0]]
    f = FAMS[spec["family"]]; nj = 3 if f["chain"] == "Hoecken" else f["nj"]
    m, b, mir = moves(spec)
    return f, similarity(spec["x"], m, b, nj, mir)

def trace(f, x, n=720):
    Js, Ps, ok = FM.make(f, n).trace(np.array(x)[None])
    return Js[0], Ps[0], bool(ok[0])

def physical(spec):
    """(speed burst, how far Hoecken's pen is inside the collar's travel) of a line, fam or arc spec"""
    f, x = member(spec); Js, Ps, ok = trace(f, x)
    v = np.hypot(*np.diff(Ps, axis=0).T); even = float(v.max() / max(np.median(v), 1e-12))
    collar = 0.0
    if f["chain"] == "Hoecken":
        A, C = Js[:, 1], Js[:, 2]; d = np.hypot(*(C - A).T); u = (C[0] - A[0]) / d[0]; s = float((Ps[0] - A[0]) @ u)
        collar = max(0.0, min(s - (d.min() - FF.COLLAR), d.max() + FF.COLLAR - s))
    return even, collar
