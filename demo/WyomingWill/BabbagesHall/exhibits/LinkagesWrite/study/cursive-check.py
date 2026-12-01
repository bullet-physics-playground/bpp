"""cursive-check.py -- the cursive letters' picks (../synthesis/cursive.json)
played in bpp, a pen at a time, by mech-play.lua: the drawn error beside the
search's, in l heights.

  python3 cursive-check.py LEVEL [letters] [BPP]     (LEVEL: sloppy, ok, "very good")
"""
import sys, os, json, subprocess, re, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "synthesis")); sys.path.insert(0, HERE)
import onecrank as OC, export
level = sys.argv[1]; which = sys.argv[2] if len(sys.argv) > 2 else None
bpp = sys.argv[3] if len(sys.argv) > 3 else os.path.join(HERE, "../../../../../../build/release/bpp")
picks = json.load(open(os.path.join(HERE, "..", "synthesis", "cursive.json")))
worst = 0.0
for c in sorted(picks):
    if which and c not in which or not picks[c].get(level): continue
    for r in picks[c][level]:
        M, pens = OC.to_mech(r, r["D"], [r["piece"]])
        f = os.path.join(tempfile.gettempdir(), f"cur-{c}-{r['id']}.lua")
        export.to_lua(M, None, None, {}, f, f"{c} {r['id']}", th0=float(M.poses[M.drive[0]][2]), pens=pens, strokes=[r["piece"]], height=1.0)
        env = dict(os.environ, MP_FILE=f, MP_ITER="100")
        out = subprocess.run([bpp, "-f", os.path.join(HERE, "mech-play.lua"), "-n", "6800"], env=env, capture_output=True, text=True, timeout=1800).stdout
        m = re.search(r"RESULT.*worst ([0-9.]+)\)", out)
        b = float(m.group(1)) if m else None
        if b is not None: worst = max(worst, b - r["h"])
        print(f"{c} {r['id']}: {r['bars']} bars: search {r['h']:.3f}, bpp {b if b is not None else 'no result'}", flush=True)
print(f"worst excess of bpp over the search: {worst:.3f}")
