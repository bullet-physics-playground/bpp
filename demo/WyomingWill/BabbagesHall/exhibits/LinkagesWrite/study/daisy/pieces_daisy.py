"""Daisy the exhibit's way: a pen to each stroke, each on its own linkage (a
four-bar and up to three dyads, one pen, out and back), the cranks tied
together. python3 pieces_daisy.py i   (the i-th stroke)"""
import os, sys, json, numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "synthesis"))
import onecrank as OC, daisy as D
CUTS = [0, 68, 118, 137, 160, 184, 245]
NAMES = ["the D", "the baseline and the a", "the i", "the s", "the y's upstrokes", "the y's loop and exit"]
# (finer: the long strokes halved: 6 = the D's upstroke and top, 7 = its back and baseline, 8 = the baseline
# to the a, 9 = the a, 10 = the y's loop going down, 11 = coming up and away)
FINE = {6: (0, 40), 7: (40, 68), 8: (68, 92), 9: (92, 118), 10: (184, 213), 11: (213, 245)}
NAMES += ["the D's upstroke and top", "the D's back and baseline", "the baseline to the a", "the a", "the y's loop, down", "the y's loop, up and away"]
def stroke(i):
    W = D.written(); a, b = FINE[i] if i in FINE else (CUTS[i], CUTS[i + 1]); return [tuple(p) for p in W[a:b + 1]]
if __name__ == "__main__":
    i = int(sys.argv[1]); st = stroke(i)
    print("PIECE", i, NAMES[i], len(st), "points", flush=True)
    # (measured against Daisy's height, not the stroke's own)
    P = OC.Problem([st], 0); scale = D.HEIGHT / P.H
    def log(s):
        if s.startswith("DRESULT"):
            r = json.loads(s[8:]); r["h_daisy"] = [h / scale for h in r["h"]]; s = "DRESULT " + json.dumps(r)
        print(s, flush=True)
    OC.staged([st], Dmax=3, gens=300, log=log)
