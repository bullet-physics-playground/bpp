"""make-onecrank-built.py -- onecrank-built-data.lua, for built.lua
(BU_FILE=onecrank-built-data.lua): each letter's one-crank linkage at each
tolerance it reaches, built with straight pens and with bent ones
(onecrank_stack.py's layers), in built-data.lua's form, one linkage
carrying all the pens."""
import os, sys, json, math, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "study"))
import onecrank as OC, figs_onecrank as FO, onecrank_stack as OS
import stacking2 as S2
ST = json.load(open(os.path.join(HERE, "onecrank-stack.json")))
R = FO.load(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "study", "onecrank-runs"))
CANDS = [(0.0, 0.0)] + [(r * math.cos(a), r * math.sin(a)) for r in (0.25, 0.5, 0.8) for a in np.linspace(0, 2 * math.pi, 12, endpoint=False)]
LEV = {"sloppy": 1, "ok": 2, "very good": 3}
def f(x): return "%.5f" % x
def pt(q): return "{" + f(q[0]) + ", " + f(q[1]) + "}"
out = ["-- onecrank-built-data.lua: made by make-onecrank-built.py; do not edit", "return {"]
for c in sorted(ST):
    out.append(f"  {c} = {{")
    for name, d in ST[c].items():
        tol = {"sloppy": 0.08, "ok": 0.04, "very good": 0.02}[name]
        ok = [q for q in R[c] if max(q[0]["h"]) <= tol]
        r, st, split = min(ok, key=lambda q: (q[0]["bars"], max(q[0]["h"])))
        pts, bd, vert, pens = OS.parts_of(r)
        names = list(bd)
        # (posts, in onecrank_stack's order: the verticals, then each pen's drops and tip)
        posts = {e: own[0] for e, (kind, pn, own) in enumerate(vert) if kind == "post"}
        hinges = []
        for kind, pn, own in vert:
            if kind == "shaft": hinges.append(("ground", pn, own[0], None))
            elif kind == "post": hinges.append((own[0], pn, "ground", [e for e, o in posts.items() if vert[e][1] == pn][0]))
            else: hinges.append((own[0], pn, own[1], None))
        lines = [f"   [{LEV[name]}] = {{"]
        for mode in ("straight", "bent"):
            s2 = d[mode]["state"]; lay, feet, up, cand = s2["layers"], s2["feet"], {int(k): v for k, v in s2["up"].items()}, s2["cand"]
            lines.append(f"    {mode} = {{")
            lines.append(f"      collisions = {d[mode]['collisions']}, links = {len(names)},")
            lines.append("      pens = { {")
            lines.append("        k = 1, D = %d, phase = 0," % r["D"])
            lines.append("        bodies = { " + ", ".join('{ name = "%s", layer = %d, pts = { %s } }' % (n, lay[i], ", ".join(pt(pts[q][0]) for q in bd[n])) for i, n in enumerate(names)) + " },")
            lines.append("        hinges = { " + ", ".join('{ a = "%s", p = %s, b = "%s"%s }' % (a, pt(pts[pn][0]), b, ", up = true" if e is not None and up.get(e) else "") for a, pn, b, e in hinges) + " },")
            pl = []
            for j, (pb, pp, frame) in enumerate(pens):
                P0 = pts[pp][0]; f0, f1 = pts[frame[0]][0], pts[frame[1]][0]; ux = (f1 - f0) / np.linalg.norm(f1 - f0); uy = np.array([-ux[1], ux[0]])
                dx, dy = CANDS[cand[j]] if mode == "bent" else (0, 0); q = P0 + dx * ux + dy * uy
                stroke = OC.LT.walk([st[j]]) if isinstance(st[j][0], (list, tuple)) else st[j]
                pl.append('{ body = "%s", p = %s%s, stroke = { %s } }' % (pb, pt(P0), (f", q = {pt(q)}, foot = {feet[j]}" if mode == "bent" else ""), ", ".join(pt(qq) for qq in OC.LT.walk([st[j]]))))
            lines.append("        pens = { " + ", ".join(pl) + " },")
            lines.append("      } },"); lines.append("    },")
        lines.append("   },")
        out += lines
    out.append("  },")
out.append("}")
open(os.path.join(HERE, "..", "onecrank-built-data.lua"), "w").write("\n".join(out) + "\n"); print("wrote onecrank-built-data.lua")
