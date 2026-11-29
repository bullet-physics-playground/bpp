import sys, json, numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import kempe_chain as K, linksolve as LS
n = int(sys.argv[1]); steps = int(sys.argv[2])
d = json.load(open("daisyfit.json"))[str(n)]
cc = {int(k): complex(*v) for k, v in d["c"].items() if int(k) != 0}; c0 = complex(*d["c"]["0"])
print("smallest arms:", sorted((round(abs(v), 3), k) for k, v in cc.items())[:4])
B, pb, pl = K.build(cc, c0, n, L=10.0, s=5.0, braced=True, stagger=True, min_arm=float(sys.argv[3]) if len(sys.argv) > 3 else 0.0); M = B.M
LS._prep(M)
prev = None
for i, ph in enumerate(B.th0 + 2 * np.pi * np.arange(1, steps + 1) / steps):
    cur = [p.copy() for p in M.poses]
    if prev is not None: M.poses = [2 * c - p for c, p in zip(cur, prev)]
    r, j = LS.fast_solve(M, ph, 40); prev = cur
    if r > 1e-6:
        X = np.concatenate(M.poses[1:]); res, _ = LS._resjac(M, X, ph); npin = len(M.pins)
        e = np.hypot(res[:npin], res[npin:2 * npin]); worst = np.argsort(-e)[:5]
        print(f"step {i}, crank {np.degrees(ph - B.th0):.2f} deg: residual {r:.2e}")
        for w in worst:
            a, pa, b, pbl = M.pins[w]; print("   pin", w, M.names[a], "-", M.names[b], "%.3e" % e[w])
        break
