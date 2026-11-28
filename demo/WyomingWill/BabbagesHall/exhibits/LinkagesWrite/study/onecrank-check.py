"""onecrank-check.py -- every letter's best one-crank linkage (from the run
folders), played in bpp by mech-play.lua; the drawn error beside the
search's. python3 onecrank-check.py RUNS[,RUNS2] [BPP]"""
import sys, os, json, subprocess, re, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "synthesis")); sys.path.insert(0, HERE)
import figs_onecrank as FO, onecrank as OC, export
runs = sys.argv[1]; bpp = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, "../../../../../../build/release/bpp")
R = FO.load(runs)
for c in sorted(R):
    r, st, split = min(R[c], key=lambda q: max(q[0]["h"]))
    M, pens = OC.to_mech(r, r["D"], st)
    f = os.path.join(tempfile.gettempdir(), f"oc-{c}.lua")
    export.to_lua(M, None, None, {}, f, f"{c}, one crank", th0=float(M.poses[M.drive[0]][2]), pens=pens, strokes=st, height=OC.Problem(st, r["D"]).H)
    env = dict(os.environ, MP_FILE=f, MP_ITER="100")
    out = subprocess.run([bpp, "-f", os.path.join(HERE, "mech-play.lua"), "-n", "6800"], env=env, capture_output=True, text=True, timeout=1800).stdout
    m = re.search(r"RESULT.*worst ([0-9.]+)\)", out)
    print(f"{c}: {r['bars']} bars, {r['pens']} pens: search {max(r['h']):.3f}, bpp {m.group(1) if m else 'no result'}", flush=True)
