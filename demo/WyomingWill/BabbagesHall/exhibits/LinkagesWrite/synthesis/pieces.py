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
    if spec["kind"] == "watt": return watt_member(spec["a"], spec["b"])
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

# ---------------------------------------------------------------- Watt's linkage (William, 2026-12-02: the level-1 lines)
# Two equal rockers, their pivots O1 = (-1, -h) and O2 = (1, h), joined by a coupler 2h long; the pen at its middle
# draws a near-straight line as the rockers swing. Neither rocker turns round, so its motor turns only as far as the
# line needs, about 50 degrees, once (William: less than a half turn for Watt's is ok). Sized for each line: the
# straightest whose linkage stays within fitfam.MAXSPAN letter heights.
WATT = FAMS["four-bar: driven binary, pen on binary (1)"]           # (links: ground 0-1, rocker 0-2, coupler 2-3, rocker 1-3; the pen on the coupler)

def _watt_canon(h, swing):
    """the canonical member (rockers 1 long), its rocker from -swing to +swing: x for families' tracer"""
    O1, O2 = np.array([-1.0, -h]), np.array([1.0, h]); c = 2 * h
    A = O1 + np.array([math.cos(-swing), math.sin(-swing)]); d = np.hypot(*(O2 - A))
    a = (c * c - 1 + d * d) / (2 * d); hh = math.sqrt(max(c * c - a * a, 0)); u = (O2 - A) / d; n = np.array([-u[1], u[0]])
    ref = O2 + np.array([-1.0, 0.0]); B = min((A + a * u + hh * n, A + a * u - hh * n), key=lambda q: np.hypot(*(q - ref)))
    return np.r_[O1, O2, A, B, (A + B) / 2, 2 * swing]

_WG = {}
def watt_geom(L):
    """(h, swing, bend) of the straightest Watt's for a line L letter heights long within the reach"""
    key = round(L, 3)
    if key in _WG: return _WG[key]
    best = None
    for sw in np.radians(np.arange(10, 70, 2)):
        for h in np.linspace(0.2, 3.0, 57):
            x = _watt_canon(h, sw); Js, Ps, ok = FM.make(WATT, 120).trace(x[None])
            if not ok[0]: continue
            P = Ps[0]; ln = np.hypot(*(P[-1] - P[0])); s = L / ln
            span = s * np.ptp(np.vstack([Js[0].reshape(-1, 2), P]), 0).max()
            if span > FF.MAXSPAN: continue
            c = P.mean(0); _, _, Vt = np.linalg.svd(P - c); nn = np.array([-Vt[0][1], Vt[0][0]]); r = (P - c) @ nn
            bend = (r.max() - r.min()) / 2 / ln
            if best is None or bend < best[2]: best = (h, sw, bend)
    _WG[key] = best
    return best

def watt_member(a, b):
    """Watt's linkage laid on the line a-b: its pen's path from end to end"""
    L = math.hypot(b[0] - a[0], b[1] - a[1]); h, sw, _ = watt_geom(L); x = _watt_canon(h, sw)
    Js, Ps, ok = FM.make(WATT, 120).trace(x[None]); P = Ps[0]
    p0, p1 = complex(*P[0]), complex(*P[-1]); A, B = complex(*a), complex(*b); m = (B - A) / (p1 - p0)
    return WATT, similarity(x, m, A - m * p0, WATT["nj"])
