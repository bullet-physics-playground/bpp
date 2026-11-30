"""onecrank_stack.py -- can the one-crank linkages be built? (onecrank.py:
one linkage, several pens on its links.) The same model as stacking2.py:
each link in its layer, shafts from under the table, posts, pins, pens
straight or bent; one crank, so no phases. For each letter, its fewest-bar
one-crank linkage within each tolerance (the runs in ../study/onecrank-runs),
checked with straight pens and with bent ones.
  python3 onecrank_stack.py RUNS[,RUNS...] [straight|bent] [LETTERS]   (one mode, or some letters: keeps the rest)
  python3 onecrank_stack.py --reshape RUNS[,RUNS...]          (bent links, for the bent builds)"""
import os, sys, json, math, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "study"))
import stacking2 as S2, onecrank as OC
import figs_onecrank as FO
def choose(R, c, tol):
    """the linkage built for letter c at a tolerance: the fewest bars within it, then the least error;
    from the runs that kept the pens apart (PENGAP, their results carry "gap") where there are any"""
    ok = [q for q in R.get(c, []) if max(q[0]["h"]) <= tol]
    pool = [q for q in ok if "gap" in q[0]] or ok
    return min(pool, key=lambda q: (q[0]["bars"], max(q[0]["h"]))) if pool else None
def parts_of(r):
    """a one-crank result as one linkage: (pts, bodies, verticals, pens)"""
    x = np.array(r["shape"]); D = r["D"]; a = complex(*r["a"]); d = complex(*r["d"])
    bodies, ok, mu = OC.kinematics(x, D); N = len(bodies[0][0])
    Wd = lambda z: np.c_[(a * z + d).real, (a * z + d).imag]
    names = ["crank", "coupler", "rocker"] + sum([[f"link1_{j}", f"link2_{j}"] for j in range(D)], [])
    A_ = bodies[1][0]; B_ = A_ + np.exp(1j * bodies[1][1]) * x[2]; o2 = complex(x[0], x[1])
    pts = {"O1": Wd(np.zeros(N, complex)), "A": Wd(A_), "B": Wd(B_), "o2": Wd(o2 * np.ones(N))}
    bd = {"crank": ["O1", "A"], "coupler": ["A", "B"], "rocker": ["B", "o2"]}
    vert = [("shaft", "O1", ["crank"]), ("pin", "A", ["crank", "coupler"]), ("pin", "B", ["coupler", "rocker"]), ("post", "o2", ["rocker"])]
    k = 5; nb = 3
    for j in range(D):
        bi, bj = int(x[k]) % (nb + 1), int(x[k + 1]) % (nb + 1)
        pu, pv = complex(x[k + 2], x[k + 3]), complex(x[k + 4], x[k + 5]); l1 = x[k + 6]
        def point(bix, loc):
            if bix == nb: return loc * np.ones(N, complex)
            Tb, ph = bodies[bix]; return Tb + np.exp(1j * ph) * loc
        P, Q = point(bi, pu), point(bj, pv); E = bodies[nb][0] + np.exp(1j * bodies[nb][1]) * l1
        l1n, l2n = names[nb], names[nb + 1]
        pts[f"P{j}"], pts[f"Q{j}"], pts[f"E{j}"] = Wd(P), Wd(Q), Wd(E)
        bd[l1n] = [f"P{j}", f"E{j}"]; bd[l2n] = [f"Q{j}", f"E{j}"]
        for pn, bix, ln in ((f"P{j}", bi, l1n), (f"Q{j}", bj, l2n)):
            if bix == nb: vert.append(("post", pn, [ln]))
            else: bd[names[bix]].append(pn); vert.append(("pin", pn, [names[bix], ln]))
        vert.append(("pin", f"E{j}", [l1n, l2n]))
        k += 9; nb += 2
    pens = []
    for i, (b, p) in enumerate(zip(r["choice"], r["p"])):
        Tb, ph = bodies[b]; w = a * Tb + np.exp(1j * ph) * complex(*p) + d
        pts[f"pen{i}"] = np.c_[w.real, w.imag]; bd[names[b]].append(f"pen{i}")
        pens.append((names[b], f"pen{i}", (bd[names[b]][0], bd[names[b]][1])))
    return pts, bd, vert, pens
def shape_links(r, st):
    """reshape.py's bent links, for a one-crank linkage in its bent build: {link: {kind, paths}} for links that must bend"""
    import reshape as RS
    pts, bd, vert, pens = parts_of(r)
    lay, feet, cand = st["layers"], st["feet"], st["cand"]; up = {int(k): v for k, v in st["up"].items()}
    J = len(pens); K = len(lay); names = list(bd)
    links = [dict(li=0, name=n, pins=[pts[q] for q in bd[n]], layer=J + lay[i]) for i, n in enumerate(names)]
    idx = {n: i for i, n in enumerate(names)}; verts = []
    for e, (kind, p_, own) in enumerate(vert):
        o = [idx[x] for x in own]; ol = [links[x]["layer"] for x in o]
        if kind == "pin": span = (min(ol), max(ol))
        elif kind == "shaft" or not up.get(e): span = (0, ol[0])
        else: span = (ol[0], J + K + 1)
        verts.append(dict(kind=kind, traj=pts[p_], span=span, own=o, li=0))
    for j, (pb, pp, frame) in enumerate(pens):
        f0, f1 = pts[frame[0]], pts[frame[1]]; ux = (f1 - f0) / np.linalg.norm(f1 - f0, axis=1)[:, None]; uy = np.c_[-ux[:, 1], ux[:, 0]]
        dx, dy = RS.CANDS[cand[j]]; Q = pts[pp] + dx * ux + dy * uy
        verts.append(dict(kind="drop", traj=Q, span=(feet[j], links[idx[pb]]["layer"]), own=[idx[pb]], li=0))
        RS.add_arm(links[idx[pb]], bd[pb].index(pp), Q, cand[j])
    res = {}
    for k in range(len(links)):
        kind, paths, nob = RS.check_link(k, links, verts)
        if kind != "straight": res[names[k]] = dict(kind=kind, paths=paths)
    return res
if __name__ == "__main__" and "--reshape" in sys.argv:
    runs = [a for a in sys.argv[1:] if a != "--reshape"]
    R = FO.load(runs[0] if runs else os.path.join(HERE, "..", "study", "onecrank-runs"))
    fn = os.path.join(HERE, "onecrank-stack.json"); out = json.load(open(fn))
    for c in sorted(out):
        for name, d in out[c].items():
            tol = {"sloppy": 0.08, "ok": 0.04, "very good": 0.02}[name]
            q = choose(R, c, tol)
            if q is None: continue
            r = q[0]
            d["shaped"] = shape_links(r, d["bent"]["state"])
            print(c, name, ", ".join(f"{n} {v['kind']}" for n, v in d["shaped"].items()) or "all straight", flush=True)
    json.dump(out, open(fn, "w")); sys.exit()
if __name__ == "__main__":
    runs = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "study", "onecrank-runs")
    only = [a for a in sys.argv[2:] if a in ("straight", "bent")]
    letters = [a for a in sys.argv[2:] if len(a) == 1 and a.isupper()]
    modes = [m for m in (("straight", 0), ("bent", 37)) if not only or m[0] in only]
    fn = os.path.join(HERE, "onecrank-stack.json")
    R = FO.load(runs); out = json.load(open(fn)) if (only or letters) and os.path.exists(fn) else {}
    for c in (letters or sorted(R)):
        if letters: out[c] = {}
        for name, tol in (("sloppy", 0.08), ("ok", 0.04), ("very good", 0.02)):
            q = choose(R, c, tol)
            if q is None: continue
            r, st, split = q
            res = out.get(c, {}).get(name, {})
            for mode, nc in modes:
                S = S2.Letter(None, 0.04, 0.015, ncand=nc, parts=[parts_of(r)])
                best = S.solve(iters=20000)
                if nc: best = (best[0], S2.straighten(S, best[1])[0])
                n, bad = S.cost(best[1], detail=True)
                res[mode] = dict(collisions=n, bad=bad, state=dict(layers=list(map(int, best[1][0])), feet=list(map(int, best[1][1])),
                                 up={str(k): v for k, v in best[1][2].items()}, cand=best[1][3], phase=best[1][4]))
            out.setdefault(c, {})[name] = dict(bars=r["bars"], pens=r["pens"], err=max(r["h"]), split=split, links=len(S.bodies),
                                               **{m: res[m] for m in ("straight", "bent", "shaped") if m in res})
            print(f"{c} {name}: {r['bars']} bars, {r['pens']} pens; straight pens {res['straight']['collisions']}, bent {res['bent']['collisions']} collisions", flush=True)
    json.dump(out, open(fn, "w"), default=lambda o: o.tolist() if hasattr(o, "tolist") else int(o))
