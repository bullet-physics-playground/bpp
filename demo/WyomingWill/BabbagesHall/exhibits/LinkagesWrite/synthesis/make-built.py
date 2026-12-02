"""make-built.py -- built-data.lua for built.lua: every letter and setting,
built several ways: "turns" (the linkages taking turns, one on the board at
a time, each stacked alone with a straight pen: stacking_turns.py),
"straight" (straight pens, stacking.py's layers) and "bent" (bent pens,
phases, stacking2.py's layers). For each: every linkage at its
start (the bent ones at their phase), its bodies and hinges and pen, each
link's layer, each pen's foot layer and drop point, each post's side; and
the collisions the search counted.
  python3 make-built.py      (after stacking.py, stacking2.py, stacking_turns.py)"""
import os, json, math, numpy as np
import stacking2 as S2
import linkage_synthesis as ls
import letters as LT
HERE = os.path.dirname(os.path.abspath(__file__))
A = S2.A; LEVELS = S2.LEVELS
V1 = json.load(open(os.path.join(HERE, "stacking.json")))
RS = json.load(open(os.path.join(HERE, "reshape.json")))
TU = json.load(open(os.path.join(HERE, "stacking_turns.json")))
V2 = {lev: json.load(open(os.path.join(HERE, f"stacking2-ABCDEFGHIJKLMNOPQRSTUVWXYZ-{lev}.json"))) for lev in range(3)}
CANDS = [(0.0, 0.0)] + [(r * math.cos(a), r * math.sin(a)) for r in (0.25, 0.5, 0.8) for a in np.linspace(0, 2 * math.pi, 12, endpoint=False)]
def f(x): return "%.5f" % x
def pt(q): return "{" + f(q[0]) + ", " + f(q[1]) + "}"
def pen_geometry(z, i):
    """the linkage at sample i of the turn: bodies, hinges, pen (as make-alphabet.py)"""
    pts, bodies, vert, pb, pp, frame = S2.linkage(z)
    P = {k: v[i] for k, v in pts.items()}; D = z["D"]
    bl = [("crank", ["O2", "A"]), ("coupler", ["A", "B", "P0"]), ("rocker", ["B", "O4"])]
    hl = [("ground", "O2", "crank"), ("crank", "A", "coupler"), ("coupler", "B", "rocker"), ("rocker", "O4", "ground")]
    prev, prevpt = "coupler", "P0"
    for d in range(D):
        bl += [(f"l5_{d}", [prevpt, f"C{d}", f"Q{d}"]), (f"l6_{d}", [f"C{d}", f"G{d}"])]
        hl += [(prev, prevpt, f"l5_{d}"), (f"l5_{d}", f"C{d}", f"l6_{d}"), (f"l6_{d}", f"G{d}", "ground")]
        prev, prevpt = f"l5_{d}", f"Q{d}"
    return pts, P, bl, hl, prev, prevpt, frame
def turns_fields(r):
    """taking turns: the linkage's links and collisions, how far its crank turns (degrees), the part it draws; or that it draws nothing new"""
    if r.get("skip"): return " skip = true, links = 0, collisions = 0, sweep = 0,"
    return (f" links = {r['links']}, collisions = {r['collisions']}, sweep = {360 * r['sweep'] / S2.NT:.1f},"
            + " need = {" + ", ".join(pt(q) for q in r["need"]) + "},")
out = ["-- built-data.lua: made by make-built.py; do not edit", "-- (letters' units: the letter 1 tall, y up)", "return {"]
for c in sorted(A):
    out.append(f"  {c} = {{")
    for lev, L in enumerate(LEVELS):
        pens = A[c][L]
        v1 = V1[c][lev][5]; r2 = V2[lev][c][0]; s2 = r2["state"]
        # (stacking2's indices: its bodies and verticals, in its order)
        bodies2, posts2 = [], {}
        for li, z in enumerate(pens):
            pts, bd, vert, pb, pp, frame = S2.linkage(z)
            for name in bd: bodies2.append(f"{li}:{name}")
        e = 0
        for li, z in enumerate(pens):
            pts, bd, vert, pb, pp, frame = S2.linkage(z)
            for kind, p_, own in vert:
                if kind == "post": posts2[e] = f"{li}:{own[0]}"
                e += 1
            e += len(CANDS) + 1          # (the pen's drops, its tip)
        stroke_all = []
        lines = [f"   [{lev + 1}] = {{"]
        for mode in ("turns", "straight", "bent", "shaped"):
            lines.append(f"    {mode} = {{")
            shapes = RS[c][L] if mode == "shaped" else {}
            if mode == "turns":
                tu = TU[c][lev]
                layers = {f"{li}:{n}": k for li, r in enumerate(tu) for n, k in r.get("layers", {}).items()}
                up = {f"{li}:{n}": u for li, r in enumerate(tu) for n, u in r.get("up", {}).items()}
                phases = [0] * len(pens); feet = None; cands = None; coll = sum(r["collisions"] for r in tu)
            elif mode == "straight":
                layers = v1["layers"]; up = v1["up"]; phases = [0] * len(pens); feet = None; cands = None; coll = V1[c][lev][3]
            else:
                layers = {b: s2["layers"][k] for k, b in enumerate(bodies2)}
                up = {posts2[int(k)]: v for k, v in s2["up"].items()}; phases = s2["phase"]; feet = s2["feet"]; cands = s2["cand"]; coll = r2["collisions"]
            if mode == "shaped": coll = -1          # (not counted by the search: see built.lua)
            lines.append(f"      collisions = {coll}, links = {len(layers)}," + (" turns = true," if mode == "turns" else ""))
            lines.append("      pens = {")
            for li, z in enumerate(pens):
                i = (phases[li] * S2.STEP) % S2.NT if mode != "turns" else TU[c][lev][li]["start"]      # (taking turns: built where its range starts)
                pts, P, bl, hl, pb, pp, frame = pen_geometry(z, i)
                mech = ls.unpack(np.array(z["params"]), z["D"])
                g = lambda n: P[n]
                s = ["       {"]
                s.append(f"        k = {int(mech.k)}, D = {z['D']}, phase = {phases[li] * 360 // S2.NS},"
                         + (turns_fields(TU[c][lev][li]) if mode == "turns" else ""))
                def paths_of(n, qs):
                    r = shapes.get(f"{li}:{n}")
                    if not r or r["kind"] != "shaped": return ""
                    a0, a1 = g(qs[0]), g(qs[1]); ux = (a1 - a0) / np.linalg.norm(a1 - a0); uy = np.array([-ux[1], ux[0]])
                    return ", paths = { " + ", ".join("{ " + ", ".join(pt(a0 + x * ux + y * uy) for x, y in path) + " }" for path in r["paths"]) + " }"
                s.append("        bodies = { " + ", ".join('{ name = "%s", layer = %d, pts = { %s }%s }' % (n, layers.get(f"{li}:{n}", 0), ", ".join(pt(g(q)) for q in qs), paths_of(n, qs)) for n, qs in bl) + " },")
                s.append("        hinges = { " + ", ".join('{ a = "%s", p = %s, b = "%s"%s }' % (a, pt(g(q)), b, (", up = true" if b == "ground" and up.get(f"{li}:{a}") else "")) for a, q, b in hl) + " },")
                pen = g(pp)
                if mode in ("bent", "shaped"):
                    f0, f1 = g(frame[0]), g(frame[1]); ux = (f1 - f0) / np.linalg.norm(f1 - f0); uy = np.array([-ux[1], ux[0]])
                    dx, dy = CANDS[cands[li]]; q = pen + dx * ux + dy * uy
                    s.append(f'        pen = {{ body = "{pb}", p = {pt(pen)}, q = {pt(q)}, foot = {feet[li]} }},')
                else:
                    s.append(f'        pen = {{ body = "{pb}", p = {pt(pen)} }},')
                if mode == "bent": s.append("        stroke = { " + ", ".join(pt(q) for q in LT.walk(z["strokes"])) + " },")
                s.append("       },")
                lines += s
            lines.append("      },"); lines.append("    },")
        lines.append("   },")
        out += lines
    out.append("  },")
out.append("}")
open(os.path.join(HERE, "..", "built-data.lua"), "w").write("\n".join(out) + "\n")
print("wrote built-data.lua")
