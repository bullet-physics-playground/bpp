"""Kempe's linkage for Daisy: the braced, staggered chain (study/kempe_chain.py)
for the arms fitted to Daisy (k = -n..n), turned a whole turn by linksolve
(bodies and pins only). python3 kempe_daisy.py n [steps]"""
import sys, json, time, numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import kempe_chain as K, linksolve as LS
import daisy as D
from fitdaisy import herr
n = int(sys.argv[1]); steps = int(sys.argv[2]) if len(sys.argv) > 2 else 4096
d = json.load(open("daisyfit.json"))[str(n)]
coeffs = {int(k): complex(*v) for k, v in d["c"].items() if int(k) != 0}; c0 = complex(*d["c"]["0"])
MIN = 0.05                         # (arms under 0.05 units, a tenth of a percent of Daisy's height, left out)
B, pb, pl = K.build(coeffs, c0, n, L=10.0, s=5.0, braced=True, stagger=True, min_arm=MIN)
coeffs = {k: (c if abs(c) >= MIN else 0j) for k, c in coeffs.items()}
M = B.M; nb = len(M.poses) - 1
print(f"n={n}: {2*n} arms, {nb} bars, {len(M.pins)} pins", B.count, flush=True)
phis = B.th0 + 2 * np.pi * np.arange(1, steps + 1) / steps
t = time.time()
cnt = [0]
def watch(m):
    cnt[0] += 1; p = m.world(pb, pl); off = abs(complex(*p) - K.ideal(coeffs, m.poses[m.drive[0]][2]))
    if cnt[0] % 64 == 0: print(f"  step {cnt[0]}/{steps}: pen off the sum {off:.2e} ({time.time()-t:.0f} s)", flush=True)
    return (p, off)
out, worst, nsub = LS.run_adaptive(M, phis, watch)
print(f'  ({nsub} steps cut in half)', flush=True)
path = np.array([o[0] for o in out]) + [c0.real, c0.imag]
off = max(o[1] for o in out)
e = herr(path[:, 0] + 1j * path[:, 1])
print(f"n={n}: pen off the arms' sum by {off:.2e} at most, pins open {worst:.1e}; the drawn curve {100*e:.2f}% of the height from Daisy; {time.time()-t:.0f} s", flush=True)
np.save(f"kempe_daisy_{n}.npy", path)
json.dump(dict(n=n, bars=nb, pins=len(M.pins), count=B.count, off=off, pins_open=worst, err=e), open(f"kempe_daisy_{n}.json", "w"))
