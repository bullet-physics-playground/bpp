"""families-check.py -- each linkage family (../synthesis/families.py) played
in bpp: a member of each that turns a whole revolution, built as bodies and
pins (linksolve.Mech), turned by mech-play.lua, its pen's path in bpp
against the solver's, in letter heights.

  python3 families-check.py [BPP]
"""
import sys, os, re, subprocess, tempfile, math, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "synthesis")); sys.path.insert(0, HERE)
import families as FM, export
from linksolve import Mech
bpp = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "../../../../../../build/release/bpp")

def to_mech(fam, X):
    """a member as bodies and pins: each moving link a body, the ground body 0, a pin at every shared joint"""
    f = fam.f; L = f["links"]; J0, pen0, sw = fam.unpack(X[None]); J0 = J0[0]
    M = Mech(); ids = {}
    for k, l in enumerate(L):
        if k == f["ground"]: ids[k] = 0; continue
        ids[k] = M.body(J0[l[0]][0], J0[l[0]][1], 0.0)
    for j in range(fam.nj):
        on = sorted((k for k, l in enumerate(L) if j in l), key=lambda k: k != f["ground"])     # (the ground first: mech-play finds the crank's hinge so)
        for a, b in zip(on[:-1], on[1:]): M.pin(ids[a], ids[b], J0[j])
    M.drive = (ids[f["input"]], M.poses[ids[f["input"]]][2])
    pb = ids[f["pen"]]
    return M, [(pb, M.local(pb, pen0[0]))]

if __name__ == "__main__":
    rng = np.random.default_rng(2); worst = 0.0
    for f in [f for f in FM.families() if f["chain"] != "Hoecken"]:          # (Hoecken's slider: below)
        fam = FM.Family(f, nsteps=240)
        for tries in range(20000):
            X = rng.uniform(-1, 1, fam.nparam); X[-1] = 2 * math.pi
            Js, Ps, ok = fam.trace(X[None])
            if ok[0]:
                # (and not near a dead point anywhere: bpp's bodies would snap there)
                fine = FM.Family(f, nsteps=720).trace(X[None])[2][0]
                if fine: break
        else:
            print(f"{f['label']}: no member turns a whole revolution"); continue
        M, pens = to_mech(fam, X)
        path = [tuple(map(float, q)) for q in Ps[0]]
        lua = os.path.join(tempfile.gettempdir(), "fam-check.lua")
        export.to_lua(M, None, None, {}, lua, f["label"], th0=float(M.poses[M.drive[0]][2]), pens=pens, strokes=[path], height=1.0)
        out = subprocess.run([bpp, "-f", os.path.join(HERE, "mech-play.lua"), "-n", "8000"], env=dict(os.environ, MP_FILE=lua, MP_ITER="100"),
                             capture_output=True, text=True, timeout=1800).stdout
        m = re.search(r"RESULT.*worst ([0-9.]+)\)", out)
        b = float(m.group(1)) if m else None
        span = np.ptp(Ps[0], axis=0).max()
        print(f"{f['label']}: bpp draws within {b} of the solver's path (the path {span:.2f} across)" if b is not None else f"{f['label']}: no result", flush=True)
        if b is not None: worst = max(worst, b / span)
    print(f"worst, as a fraction of the path's size: {worst:.4f}")

    # Hoecken's slider: its own player (a slide through a swivelling collar), members of a half turn and less
    f = [f for f in FM.families() if f["chain"] == "Hoecken"][0]; fam = FM.make(f, nsteps=240)
    for g, s, a0, deg in [(1.868, 8.208, 128.0, 104), (1.605, 6.6, 90.0, 180), (2.5, 4.0, 60.0, 150)]:
        O = np.zeros(2); C = np.array([g, 0.]) * 0.2; A = 0.2 * np.array([math.cos(math.radians(a0)), math.sin(math.radians(a0))])
        u = (C - A) / np.hypot(*(C - A)); P = A + 0.2 * s * u
        X = np.r_[O, A, C, P, math.radians(deg)]
        Js, Ps, ok = fam.trace(X[None])
        lua = os.path.join(tempfile.gettempdir(), "hoecken-check.lua")
        pt = lambda q: "{%.6f, %.6f}" % (q[0], q[1])
        open(lua, "w").write("return { title = %r, O = %s, A = %s, C = %s, pen = %s, sweep = %.6f, path = { %s } }\n" % (
            f"collar {g}, pen {s}, {deg} deg", pt(O), pt(A), pt(C), pt(P), math.radians(deg), ", ".join(pt(q) for q in Ps[0])))
        out = subprocess.run([bpp, "-f", os.path.join(HERE, "hoecken-play.lua"), "-n", "8000"], env=dict(os.environ, HP_FILE=lua),
                             capture_output=True, text=True, timeout=1800).stdout
        m = re.search(r"RESULT.*within ([0-9.]+) .*over ([0-9]+) deg", out)
        span = np.ptp(Ps[0], axis=0).max()
        print(f"Hoecken's slider, collar {g}, pen {s}, {deg} deg: " + (f"bpp draws within {m.group(1)} of the solver's path over {m.group(2)} deg (the path {span:.2f} across)" if m else "no result"))
