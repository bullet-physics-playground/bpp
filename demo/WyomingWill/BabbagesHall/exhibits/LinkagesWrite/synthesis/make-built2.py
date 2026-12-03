"""make-built2.py -- alphabet-built-data.lua for built.lua: the alphabet of
linkages at its two levels (William, 2026-12-02), fewest linkages and most
exact, as judge.py picked them (judge-picks.json). The linkages take turns,
one on the board at a time, each pen straight.

Each pick's linkages are specs (judge.py):
  line     a line by Hoecken's slider: famfit/line.jsonl's member laid on it
  fam      a fitted member of a family (Hoecken's slider, the arm, a four- or six-bar);
           turned: the same turned half a turn about a point (the S's halves)
  arc      an exact arc by the arm
  exhibit  one of the exhibit's old linkages, with its layers from stacking_turns.json
Each linkage's layers and posts (floor or frame): every order tried, the one with
the fewest collisions over its sweep, then the fewest posts from the frame, by
built.lua's own test. Each pen's planned path goes with it, for built.lua's check.
  python3 make-built2.py      (after judge.py)"""
import os, json, math, itertools, numpy as np
import families as FM, stacking2 as S2, linkage_synthesis as ls, letters as LT
HERE = os.path.dirname(os.path.abspath(__file__))
FAMS = {f["label"]: f for f in FM.families()}
PICKS = json.load(open(os.path.join(HERE, "judge-picks.json")))
TU = json.load(open(os.path.join(HERE, "stacking_turns.json")))
LINE = [json.loads(l) for l in open(os.path.join(HERE, "famfit", "line.jsonl")) if "Hoecken" in l][0]
import fitfam as FF
LINE_S = np.array(FF.SHAPES["line"], float)
W, R = 0.04, 0.015                           # (built.lua's bar width, pin and post radius, in letter heights)
NS = 90                                      # (samples over a sweep, for the collision test)

def f5(x): return "%.5f" % x
def pt(q): return "{" + f5(q[0]) + ", " + f5(q[1]) + "}"

# ---------------------------------------------------------------- members
def similarity(x, m, b, nj):
    """a member's joints and pen moved by z -> m z + b (letter units as complex)"""
    x = np.array(x, float); P = x[:2 * nj + 2].reshape(-1, 2); z = m * (P[:, 0] + 1j * P[:, 1]) + b
    return np.r_[np.c_[z.real, z.imag].ravel(), x[-1]]

def member(spec):
    """(family record, x) of a line, fam or arc spec"""
    if spec["kind"] == "line":
        f = FAMS[LINE["family"]]; a, b = complex(*spec["a"]), complex(*spec["b"])
        s0, s1 = complex(*LINE_S[0]), complex(*LINE_S[-1]); m = (b - a) / (s1 - s0)
        return f, similarity(LINE["x"], m, a - m * s0, 3)
    if spec["kind"] == "fam":
        f = FAMS[spec["family"]]; x = np.array(spec["x"], float)
        if spec.get("turned"):
            c0 = complex(*spec["turned"]); nj = 3 if f["chain"] == "Hoecken" else f["nj"]
            x = similarity(x, -1, 2 * c0, nj)                       # (half a turn about c0: z -> 2 c0 - z)
        return f, x
    if spec["kind"] == "arc":
        P = np.array(spec["pts"], float); A = np.c_[2 * P, np.ones(len(P))]; s = np.linalg.lstsq(A, (P ** 2).sum(1), rcond=None)[0]
        c = s[:2]; ang = np.unwrap(np.arctan2(P[:, 1] - c[1], P[:, 0] - c[0])); sw = ang[-1] - ang[0]
        return FAMS["arm"], np.r_[c, P[0], P[0], sw]
    raise ValueError(spec)

def trace(f, x, n=NS):
    fam = FM.make(f, n); Js, Ps, ok = fam.trace(np.array(x)[None])
    if not ok[0]:                                  # (Hoecken's: its pin nearer its collar than families.Hoecken.GAP, laid on the letter smaller than it was fitted)
        d = np.hypot(*(Js[0][:, 2] - Js[0][:, 1]).T).min() if f["chain"] == "Hoecken" else 0
        assert f["chain"] == "Hoecken" and d > 0.02, f"{f['label']}: lost over its sweep"
        print(f"   (note: {f['label']}: its crank pin comes within {d:.3f} letter heights of the collar's pivot)")
    return Js[0], Ps[0]

# ---------------------------------------------------------------- collisions (built.lua's test, over the sweep)
def segd(P, A, B):
    d = B - A; L2 = (d ** 2).sum(-1); t = np.clip(((P - A) * d).sum(-1) / np.where(L2 > 0, L2, 1), 0, 1)
    return np.hypot(*(A + t[..., None] * d - P).transpose(-1, *range(P.ndim - 1)))

def count(links, verts, K):
    """links: {name: (layer, [(A(t), B(t)) segments])}; verts: [(name, xz(t), lo, hi, owners)] -> collisions"""
    n = 0
    for vn, xz, lo, hi, own in verts:
        for ln, (y, segs) in links.items():
            if ln in own or not (lo < y < hi): continue
            if min(segd(xz, A, B).min() for A, B in segs) < W / 2 + R: n += 1
    for i in range(len(verts)):
        for k in range(i + 1, len(verts)):
            a, b = verts[i], verts[k]
            if max(a[2], b[2]) > min(a[3], b[3]): continue
            if a[4] & b[4] and np.hypot(*(a[1][0] - b[1][0])) < 2 * R: continue      # (an eccentric stud on one link)
            d = np.hypot(*(a[1] - b[1]).T)
            if ((d > 1e-6) & (d < 2 * R)).any(): n += 1
    return n

def mst(pts):
    inn, out, E = [0], list(range(1, len(pts))), []
    while out:
        d, a, o = min((np.hypot(*(pts[a] - pts[o])), a, o) for a in inn for o in out)
        E.append((a, o)); inn.append(o); out.remove(o)
    return E

def pin_layout(f, x):
    """a pin-jointed member: bodies, hinges, pen, layers and posts with the fewest collisions"""
    L = f["links"]; g = f["ground"]; nj = f["nj"]
    Js, Ps = trace(f, x); J0 = Js[0]; P0 = Ps[0]
    names = {k: ("crank" if k == f["input"] else f"l{k}") for k in range(len(L)) if k != g}
    bodies = {}
    for k, nm in names.items():
        idx = list(L[k]); pts_t = [Js[:, j] for j in idx]
        if k == f["pen"]: pts_t.append(Ps)
        P0s = np.array([p[0] for p in pts_t]); E = mst(P0s)
        bodies[nm] = dict(pts=P0s, segs=[(pts_t[a], pts_t[b]) for a, b in E])
    hinges = []
    for j in range(nj):
        on = sorted((k for k, l in enumerate(L) if j in l), key=lambda k: k != g)
        for a, b in zip(on[:-1], on[1:]):
            hinges.append(("ground" if a == g else names[a], j, "ground" if b == g else names[b]))
    pen_body = names[f["pen"]]
    movers = list(names.values()); K = len(movers)
    posts = [h for h in hinges if "ground" in (h[0], h[2]) and not (h[0] == "ground" and h[2] == "crank")]
    best = None
    for order in itertools.permutations(range(1, K + 1)):
        lay = dict(zip(movers, order))
        for ups in itertools.product((False, True), repeat=len(posts)):
            up = {(h[0], h[1], h[2]): u for h, u in zip(posts, ups)}
            links = {nm: (lay[nm], bodies[nm]["segs"]) for nm in movers}
            verts = []
            for h in hinges:
                a, j, b = h; xz = Js[:, j]
                if a == "ground" and b == "crank": verts.append(("shaft", xz, 0, lay["crank"], {"crank"}))
                elif "ground" in (a, b):
                    o = b if a == "ground" else a
                    verts.append(("post", xz, lay[o], K + 1, {o}) if up[h] else ("post", xz, 0, lay[o], {o}))
                else: verts.append(("pin", xz, min(lay[a], lay[b]), max(lay[a], lay[b]), {a, b}))
            verts.append(("pen", Ps, 0, lay[pen_body], {pen_body}))
            sc = (count(links, verts, K), sum(ups), order)
            if best is None or sc < best[0]: best = (sc, lay, up)
    (ncol, nup, _), lay, up = best
    out = dict(kind="pin", links=K, collisions=ncol,
               bodies=[dict(name=nm, layer=lay[nm], pts=bodies[nm]["pts"]) for nm in movers],
               hinges=[dict(a=a, p=J0[j], b=b, up=up.get((a, j, b), False)) for a, j, b in hinges],
               pen=dict(body=pen_body, p=P0), path=Ps, sweep=float(x[-1]))
    return out

def hoecken_layout(f, x):
    """Hoecken's slider: the crank, the rod (through the collar, past the pen), the collar on its post;
    the crank below the rod or above it, the collar's post from the floor or the frame: the fewest collisions"""
    Js, Ps = trace(f, x); O, A, C = Js[:, 0], Js[:, 1], Js[:, 2]
    u = (C - A) / np.hypot(*(C - A).T)[:, None]
    s = ((Ps - A) * u).sum(1); back = 0.03; reach = max(np.hypot(*(C - A).T).max(), s.max()) + 0.04
    back = max(back, -s.min() + 0.03)
    rod = [(A - back * u, A + reach * u)]; crank = [(O, A)]; col = [(C - 0.03 * u, C + 0.03 * u)]
    best = None
    for cl, rl in ((1, 2), (2, 1)):
        for upc in (False, True):
            for ups in ((False, True) if cl == 2 else (False,)):      # (the crank on top may be driven from above, its motor on the frame)
                links = {"crank": (cl, crank), "rod": (rl, rod), "collar": (rl, col)}
                verts = [("shaft", O, cl, 3, {"crank"}) if ups else ("shaft", O, 0, cl, {"crank"}), ("pin", A, min(cl, rl), max(cl, rl), {"crank", "rod"}),
                         ("post", C, rl, 3, {"collar"}) if upc else ("post", C, 0, rl, {"collar"}), ("pen", Ps, 0, rl, {"rod"})]
                sc = (count(links, verts, 2), upc + ups, cl)
                if best is None or sc[:2] < best[0][:2]: best = (sc, cl, rl, upc, ups)
    (ncol, _, _), cl, rl, upc, ups = best
    return dict(kind="hoecken", links=2, collisions=ncol, O=O[0], A=A[0], C=C[0], pen=dict(p=Ps[0]), path=Ps,
                sweep=float(x[-1]), crank_layer=cl, rod_layer=rl, up=upc, shaft_up=ups, back=back, reach=reach)

def exhibit_layout(spec):
    """one of the exhibit's linkages at its turns' start, as make-built.py writes it, and its planned path"""
    c, lev, li = spec["letter"], spec["level"], spec["index"]; z = S2.A[c][S2.LEVELS[lev]][li]; r = TU[c][lev][li]
    pts, bd, vert, pb, pp, frame = S2.linkage(z); i = r["start"]; D = z["D"]
    P = {k: v[i] for k, v in pts.items()}
    bl = [("crank", ["O2", "A"]), ("coupler", ["A", "B", "P0"]), ("rocker", ["B", "O4"])]
    hl = [("ground", "O2", "crank"), ("crank", "A", "coupler"), ("coupler", "B", "rocker"), ("rocker", "O4", "ground")]
    prev, prevpt = "coupler", "P0"
    for d in range(D):
        bl += [(f"l5_{d}", [prevpt, f"C{d}", f"Q{d}"]), (f"l6_{d}", [f"C{d}", f"G{d}"])]
        hl += [(prev, prevpt, f"l5_{d}"), (f"l5_{d}", f"C{d}", f"l6_{d}"), (f"l6_{d}", f"G{d}", "ground")]
        prev, prevpt = f"l5_{d}", f"Q{d}"
    layers = r.get("layers", {}); up = r.get("up", {})
    Pp = np.asarray(pts[pp]); idx = [(i + k) % S2.NT for k in range(r["sweep"] + 1)]
    mech = ls.unpack(np.array(z["params"]), D)
    return dict(kind="pin", links=r["links"], collisions=r["collisions"], k=int(mech.k),
                bodies=[dict(name=n, layer=layers.get(n, 0), pts=np.array([P[q] for q in qs])) for n, qs in bl],
                hinges=[dict(a=a, p=P[q], b=b, up=(b == "ground" and bool(up.get(a)))) for a, q, b in hl],
                pen=dict(body=prev, p=P[pp]), path=Pp[idx], sweep=None, sweep_deg=360 * r["sweep"] / S2.NT)

def layout(spec):
    if spec["kind"] == "exhibit": return exhibit_layout(spec)
    f, x = member(spec)
    return hoecken_layout(f, x) if f["chain"] == "Hoecken" else pin_layout(f, x)

# ---------------------------------------------------------------- the lua
def lua_linkage(Lk):
    sw = Lk["sweep_deg"] if Lk.get("sweep") is None else math.degrees(abs(Lk["sweep"]))
    # (k: the crank's way round; built.lua turns its motor the other way for k >= 0, which is counter-clockwise on the letter)
    k = Lk.get("k", 1 if (Lk.get("sweep") or 0) >= 0 else -1)
    path = Lk["path"][:: max(1, len(Lk["path"]) // 60)]
    s = [f"       {{ kind = \"{Lk['kind']}\", k = {k}, D = 0, phase = 0, links = {Lk['links']}, collisions = {Lk['collisions']}, sweep = {sw:.2f},"]
    if Lk["kind"] == "pin":
        s.append("        bodies = { " + ", ".join('{ name = "%s", layer = %d, pts = { %s } }' % (b["name"], b["layer"], ", ".join(pt(q) for q in b["pts"])) for b in Lk["bodies"]) + " },")
        s.append("        hinges = { " + ", ".join('{ a = "%s", p = %s, b = "%s"%s }' % (h["a"], pt(h["p"]), h["b"], ", up = true" if h["up"] else "") for h in Lk["hinges"]) + " },")
        s.append(f'        pen = {{ body = "{Lk["pen"]["body"]}", p = {pt(Lk["pen"]["p"])},')
    else:
        s.append(f"        O = {pt(Lk['O'])}, A = {pt(Lk['A'])}, C = {pt(Lk['C'])}, crank_layer = {Lk['crank_layer']}, rod_layer = {Lk['rod_layer']},"
                 f" up = {'true' if Lk['up'] else 'false'}, shaft_up = {'true' if Lk['shaft_up'] else 'false'}, back = {f5(Lk['back'])}, reach = {f5(Lk['reach'])},")
        s.append(f"        pen = {{ body = \"rod\", p = {pt(Lk['pen']['p'])},")
    s.append("          stroke = { " + ", ".join(pt(q) for q in path) + " } },")
    s.append("       },")
    return s

if __name__ == "__main__":
    out = ["-- alphabet-built-data.lua: made by synthesis/make-built2.py from judge.py's picks; do not edit",
           "-- (letters' units: the letter 1 tall, y up; the two levels: fewest linkages, most exact)", "return {",
           '  LEVELS = { "fewest linkages", "most exact" }, TOL = 0.03,      -- (each pen within 3% of its planned path: the exhibit allowed its level plus 1%)']
    for c in sorted(PICKS):
        out.append(f"  {c} = {{")
        for lv, key in enumerate(("fewest", "exact")):
            p = PICKS[c][key]
            Ls = [layout(sp) for sp in p["specs"]]
            ncol = sum(L["collisions"] for L in Ls)
            print(f"{c} {key}: {p['name']}: {len(Ls)} linkages, " + ", ".join(f"{L['kind']} {L['links']} layers {L['collisions']} coll" for L in Ls), flush=True)
            out.append(f"   [{lv + 1}] = {{ name = \"{p['name']}\", turns = {{")
            out.append(f"      collisions = {ncol}, links = {max(L['links'] for L in Ls)}, turns = true,")
            out.append("      guide = { " + ", ".join("{ " + ", ".join(pt(q) for q in st) + " }" for st in LT.LETTERS[c]) + " },")
            out.append("      pens = {")
            for L in Ls: out += lua_linkage(L)
            out.append("      },")
            out.append("   } },")
        out.append("  },")
    out.append("}")
    open(os.path.join(HERE, "..", "alphabet-built-data.lua"), "w").write("\n".join(out) + "\n")
    print("wrote alphabet-built-data.lua")
