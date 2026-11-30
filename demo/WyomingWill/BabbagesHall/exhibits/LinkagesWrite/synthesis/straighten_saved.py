"""straighten_saved.py -- stacking2.straighten on the saved layouts (the exhibit's
stacking2-*-LEVEL.json, and onecrank-stack.json's bent builds), so no pen bends that
needn't: python3 straighten_saved.py LEVEL|onecrank RUNS"""
import os, sys, json
import stacking2 as S2
arg = sys.argv[1]
if arg == "onecrank":
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "study"))
    import onecrank_stack as OS, figs_onecrank as FO
    R = FO.load(sys.argv[2]); fn = "onecrank-stack.json"; out = json.load(open(fn))
    for c in sorted(out):
        for name, d in out[c].items():
            r = OS.choose(R, c, {"sloppy": 0.08, "ok": 0.04, "very good": 0.02}[name])[0]
            S = S2.Letter(None, 0.04, 0.015, ncand=37, parts=[OS.parts_of(r)]); g = d["bent"]["state"]
            st = (g["layers"], g["feet"], {int(k): v for k, v in g["up"].items()}, g["cand"], g["phase"])
            n0 = S.cost(st); st2, nb = S2.straighten(S, st); n, bad = S.cost(st2, detail=True); assert n <= n0
            g["cand"] = st2[3]; d["bent"]["collisions"] = n; d["bent"]["bad"] = bad
            print(c, name, f"{n} collisions; bent pens {sum(x != 0 for x in st[3])} -> {nb} of {len(st[3])}", flush=True)
else:
    lev = int(arg); fn = f"stacking2-ABCDEFGHIJKLMNOPQRSTUVWXYZ-{lev}.json"; out = json.load(open(fn))
    for c in sorted(out):
        row = out[c][0]; g = row["state"]; S = S2.Letter(S2.A[c][S2.LEVELS[lev]], 0.04, 0.015)
        st = (g["layers"], g["feet"], {int(k): v for k, v in g["up"].items()}, g["cand"], g["phase"])
        n0 = S.cost(st); st2, nb = S2.straighten(S, st); n, bad = S.cost(st2, detail=True); assert n <= n0
        g["cand"] = st2[3]; row["collisions"] = n; row["bad"] = bad
        print(c, S2.LEVELS[lev], f"{n} collisions; bent pens {sum(x != 0 for x in st[3])} -> {nb} of {len(st[3])}", flush=True)
json.dump(out, open(fn, "w"), default=lambda o: o.tolist() if hasattr(o, "tolist") else int(o))
