import numpy as np, matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
plt.show = lambda *a, **k: None
src = open("kempe_pure_bill.py").read()
# count the fallback (no real intersection: the code then returns a non-rigid point)
src = src.replace("def circle_intersections(p0, r0, p1, r1):\n    d = np.abs(p1 - p0)",
  "FALLBACK=[0]\ndef circle_intersections(p0, r0, p1, r1):\n    d = np.abs(p1 - p0)\n    if d < 1e-12 or d > r0 + r1 or d < abs(r0 - r1): FALLBACK[0] += 1")
g = {}; exec(src, g)
print("fallbacks during the verification pass:", g["FALLBACK"][0])
solve, O, s_k, L_k = g["solve_kempe_cranks"], g["O"], g["s_k"], g["L_k"]
H, freqs, z = g["harmonics"], g["active_freqs"], g["z"]
cache = {}; n = 500
pen = []; sums = []
bars_len = []
for i in range(n):
    th = g["theta_offset"] + 2*np.pi*i/n
    cr, kb = solve(th, cache)
    # each reflector's bars: O-P_a (s), P_axis-B (s), B-P_a (L), O-P_out_small (r_small), P_out_small-C (s), C-P_a
    pts = np.array(kb).reshape(-1, 9)
    L = []
    for row in pts:
        Oo, Pa, Bb, Pax, _, O2, Pos, C, Pa2 = row
        L += [abs(Pa-Oo), abs(Bb-Pa), abs(Pax-Bb), abs(Pos-O2), abs(C-Pos), abs(Pa2-C)]
    bars_len.append(L)
    vecs = [H[f]*(cr[f]-O)/s_k for f in freqs]
    S = np.cumsum([O] + vecs); pen.append(S[-1]); sums.append(np.abs(S[1:-1] - O))
bars_len = np.array(bars_len); sums = np.array(sums)
print("reflector bars:", bars_len.shape[1], " worst change in any bar's length over the turn:", f"{np.ptp(bars_len, 0).max():.2e}")
print("the 'pantograph' lines O -> partial sum: length ranges", f"{np.ptp(sums, 0).min():.3f} to {np.ptp(sums, 0).max():.3f}", "(a rigid bar would be 0)")
pen = np.array(pen)
# the pen against the target (the spline at the same times; theta_offset shifts the phase)
th0 = g["theta_offset"]
idx = (np.arange(n) + int(round(th0/(2*np.pi)*n))) % n
k = np.fft.fftfreq(n, 1/n); c = np.fft.fft(z)/n
zt = np.array([c[0] + sum(c[np.where(k==f)[0][0]]*np.exp(2j*np.pi*f*(j/n + th0/(2*np.pi))) for f in freqs) for j in range(n)])
print("pen vs its 16-harmonic target: max", f"{np.abs(pen-zt).max():.2e}")
print("16-harmonic curve vs the spline 'Bill': max", f"{np.abs(zt - z[idx]).max():.3f}", " letter height", f"{np.ptp(z.imag):.2f}")
fig, ax = plt.subplots(figsize=(8, 4)); ax.plot(z.real, z.imag, color='0.8', lw=5); ax.plot(pen.real, pen.imag, 'r-', lw=1.2); ax.set_aspect('equal'); ax.axis('off')
fig.savefig("/home/claude/out/kempe-bill.png", dpi=80)
cache = {}; worst = {}
for i in range(n):
    th = g["theta_offset"] + 2*np.pi*i/n
    cr, _ = solve(th, cache)
    for f in freqs:
        e = abs((cr[f]-O)/s_k - np.exp(1j*f*th))
        if e > worst.get(f, (0,))[0]: worst[f] = (e, i)
print({f: (round(e, 4), i) for f, (e, i) in worst.items()})
