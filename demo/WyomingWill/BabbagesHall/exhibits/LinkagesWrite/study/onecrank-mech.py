"""onecrank-mech.py -- a one-crank result (a DRESULT line of onecrank.py) as a
mechanism for mech-play.lua: python3 onecrank-mech.py RESULTS.txt D OUT.lua"""
import sys, os, json, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "synthesis")); sys.path.insert(0, HERE)
import onecrank as OC, export, multi as MU
f, D, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
head = open(f).readline().split()            # LETTER c split n pens
c, split = head[1], head[2]
st = (OC.fine_strokes(c) if split == "fine" else None) or (OC.LT.LETTERS[c] if split == "letters" else None) or MU.MULTI.get(c) or OC.LT.LETTERS[c]
r = next(json.loads(l[8:]) for l in open(f) if l.startswith("DRESULT") and json.loads(l[8:])["D"] == D)
M, pens = OC.to_mech(r, D, st)
H = OC.Problem(st, D).H
export.to_lua(M, None, None, {}, out, f"{c}, one crank, {len(pens)} pens, {4 + 2 * D} bars", th0=float(M.poses[M.drive[0]][2]),
              pens=pens, strokes=st, height=H)
print("wrote", out, "worst pen by the search %.3f" % max(r["h"]))
