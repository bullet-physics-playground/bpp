"""make-curbuilt.py -- cursive-built-data.lua for built.lua (BU_FILE=cursive-built-data.lua):
the cursive letters at the alphabet of linkages' two levels, fewest linkages and
most exact, as curjudge.py picked them (curjudge-picks.json). Step 4 for cursive
(William, 2026-12-03): the linkages take turns, one on the board at a time, each
pen straight, as make-built2.py lays out the capitals, with its own layouts:
  fam    a fitted member of a family (Hoecken's slider, the arm, a four- or six-bar)
  watt   a line by Watt's linkage
  old    the old exhibit's pen (the old cursive search's, out and back over a turn):
         its bodies from onecrank_stack.parts_of, layers and posts by the same test
Letters lowercase, the l 1 tall (cursive.py). Each linkage's family for the colours
and the legend.
  tar xJf cur2.tar.xz; python3 make-curbuilt.py      (after curjudge.py)"""
import os, sys, json, math, itertools, importlib.util, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
spec_ = importlib.util.spec_from_file_location("make_built2", os.path.join(HERE, "make-built2.py"))
MB = importlib.util.module_from_spec(spec_); spec_.loader.exec_module(MB)
import cursive as CU, curfit as CF, onecrank as OC, onecrank_stack as OS, families as FM
PICKS = json.load(open(os.path.join(HERE, "curjudge-picks.json")))
FAMKEY = {"hoecken", "watt", "arm", "fourbar", "sixbar", "eightbar", "tenbar"}


def old_layout(c, sp):
    """the old exhibit's pen on its piece: a whole turn, out and back"""
    nd = CF.load(c)[sp["id"]]; D = sp["D"]
    P = OC.Problem([nd["piece"]], D); sh, ch, tg = P.decode(np.array(sp["x"]))
    bodies, ok, mu = OC.kinematics(sh, D); assert ok, f"{c} {sp['id']}: the old pen won't assemble"
    a, d, p, rms, paths = OC.fit(bodies, tg, ch)
    r = dict(shape=list(sh), D=D, a=[a.real, a.imag], d=[d.real, d.imag], choice=list(ch), p=[[q.real, q.imag] for q in p])
    pts, bd, vert, pens = OS.parts_of(r)
    N = len(next(iter(pts.values()))); idx = np.linspace(0, N - 1, MB.NS).astype(int)
    T = {k: np.asarray(v)[idx] for k, v in pts.items()}
    names = list(bd); pen_body, pen_pt, _ = pens[0]
    segs = {nm: [(T[bd[nm][i]], T[bd[nm][j]]) for i, j in MB.mst(np.array([T[q][0] for q in bd[nm]]))] for nm in names}
    hinges = []
    for kind, pn, own in vert:
        if kind == "shaft": hinges.append(("ground", pn, own[0]))
        elif kind == "post": hinges.append((own[0], pn, "ground"))
        else: hinges.append((own[0], pn, own[1]))
    K = len(names); posts = [h for h in hinges if "ground" in (h[0], h[2]) and h[0] != "ground"]
    best = None
    for order in itertools.permutations(range(1, K + 1)):
        lay = dict(zip(names, order))
        if best and best[0][0] == 0 and order[names.index("crank")] != 1: continue   # (enough: none collide)
        for ups in itertools.product((False, True), repeat=len(posts)):
            up = {h: u for h, u in zip(posts, ups)}
            links = {nm: (lay[nm], segs[nm]) for nm in names}; verts = []
            for h in hinges:
                x0, pn, x1 = h; xz = T[pn]
                if x0 == "ground": verts.append(("shaft", xz, 0, lay[x1], {x1}))
                elif x1 == "ground": verts.append(("post", xz, lay[x0], K + 1, {x0}) if up[h] else ("post", xz, 0, lay[x0], {x0}))
                else: verts.append(("pin", xz, min(lay[x0], lay[x1]), max(lay[x0], lay[x1]), {x0, x1}))
            verts.append(("pen", T[pen_pt], 0, lay[pen_body], {pen_body}))
            sc = (MB.count(links, verts, K), sum(ups), order)
            if best is None or sc < best[0]: best = (sc, lay, up)
    (ncol, _, _), lay, up = best
    full = np.asarray(pts[pen_pt])
    return dict(kind="pin", links=K, collisions=ncol, k=1,
                bodies=[dict(name=nm, layer=lay[nm], pts=np.array([np.asarray(pts[q])[0] for q in bd[nm]])) for nm in names],
                hinges=[dict(a=x0, p=np.asarray(pts[pn])[0], b=x1, up=bool(up.get((x0, pn, x1)))) for x0, pn, x1 in hinges],
                pen=dict(body=pen_body, p=full[0]), path=np.r_[full, full[:1]], sweep=None, sweep_deg=360.0)


def layout(c, sp):
    if sp["kind"] == "old": L = old_layout(c, sp)
    else:
        f, x = MB.member(sp)
        L = MB.hoecken_layout(f, x) if f["chain"] == "Hoecken" else MB.pin_layout(f, x)
    fk = sp["family_key"]; assert fk in FAMKEY
    L["family"], L["old"] = fk, bool(sp.get("old"))
    L["variant"] = sp["family"].split(":")[0] if fk == "sixbar" and sp["kind"] == "fam" else None
    return L


if __name__ == "__main__":
    out = ["-- cursive-built-data.lua: made by synthesis/make-curbuilt.py from curjudge.py's picks; do not edit",
           "-- (the cursive letters, lowercase; units: the l 1 tall, y up; the two levels: fewest linkages, most exact)", "return {",
           '  LEVELS = { "fewest linkages", "most exact" }, TOL = 0.03,      -- (each pen within 3% of its planned path, as the capitals)']
    for c in sorted(PICKS):
        out.append(f"  {c} = {{")
        for lv, key in enumerate(("fewest", "exact")):
            p = PICKS[c][key]
            Ls = [layout(c, sp) for sp in p["specs"]]
            ncol = sum(L["collisions"] for L in Ls)
            name = ", ".join(f"{L['family']}{'-old' if L['old'] else ''}" for L in Ls)
            print(f"{c} {key}: {len(Ls)} linkages, " + ", ".join(f"{L['family']} {L['links']} layers {L['collisions']} coll" for L in Ls), flush=True)
            out.append(f"   [{lv + 1}] = {{ turns = {{")
            out.append(f"      collisions = {ncol}, links = {max(L['links'] for L in Ls)}, turns = true,")
            out.append("      guide = { " + ", ".join("{ " + ", ".join(MB.pt(q) for q in st[:: max(1, len(st) // 80)] + ([st[-1]] if (len(st) - 1) % max(1, len(st) // 80) else [])) + " }" for st in CU.LETTERS[c]) + " },")
            out.append("      pens = {")
            for L in Ls: out += MB.lua_linkage(L)
            out.append("      },")
            out.append("   } },")
        out.append("  },")
    out.append("}")
    open(os.path.join(HERE, "..", "cursive-built-data.lua"), "w").write("\n".join(out) + "\n")
    print("wrote cursive-built-data.lua")
