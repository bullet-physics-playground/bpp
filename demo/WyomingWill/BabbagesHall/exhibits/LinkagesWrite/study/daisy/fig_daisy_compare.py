"""fig-daisy-compare.png: Daisy by every way, beside William's cam"""
import sys, os, json, math, numpy as np, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "synthesis"))
import daisy as D, kit_daisy as KD, onecrank as OC, pieces_daisy as PD
OUT = sys.argv[1] if len(sys.argv) > 1 else "fig-daisy-compare.png"
H = D.HEIGHT; T = D.closed_poly()
def base(ax, title):
    ax.plot(T[:, 0], T[:, 1], color="#dddddd", lw=6, solid_capstyle="round", zorder=0)
    ax.set_aspect("equal"); ax.axis("off"); ax.invert_yaxis(); ax.set_title(title, fontsize=11)
fig, axs = plt.subplots(3, 2, figsize=(16, 13.5)); axs = axs.ravel()
# 1. the cam
h = np.loadtxt(os.path.join(HERE, "camh")); v = np.loadtxt(os.path.join(HERE, "camv"))
P1 = np.c_[h - 60, -v - 60]; pen = P1 + 50 * P1 / np.hypot(*P1.T)[:, None] + [25, 175]
base(axs[0], "William's cam: one printed part, 0.4% (its own target, the old s)")
axs[0].plot(np.r_[pen[:, 0], pen[0, 0]], np.r_[pen[:, 1], pen[0, 1]], color="#c0392b", lw=1.1)
# 2. gears, 44 arms
F = json.load(open(os.path.join(HERE, "daisyfit.json")))
for ax, n, lab in ((axs[1], 22, "very good"),):
    cc = {int(k): complex(*v) for k, v in F[str(n)]["c"].items()}; tt = np.linspace(0, 2 * math.pi, 3000)
    w = sum(c * np.exp(1j * k * tt) for k, c in cc.items())
    base(ax, f"Turning arms on gears: {2*n} arms, {100*F[str(n)]['err']:.1f}% ({lab})"); ax.plot(w.real, w.imag, color="#c0392b", lw=1.1)
# 3. Kempe
kn = max(int(f.split("_")[-1][:-5]) for f in os.listdir(HERE) if f.startswith("kempe_daisy_") and f.endswith(".json"))
R = json.load(open(os.path.join(HERE, f"kempe_daisy_{kn}.json"))); path = np.load(os.path.join(HERE, f"kempe_daisy_{kn}.npy"))
base(axs[2], f"Kempe's linkage: {R['bars']} bars, {R['pins']} pins, {100*R['err']:.1f}%"); axs[2].plot(path[:, 0], path[:, 1], color="#c0392b", lw=1.1)
# 4. the kit, very good
base(axs[3], ""); cols = ["#c0392b", "#2b6cb0", "#6b8e23", "#8e44ad", "#d35400"]
pieces = KD.cut(0.02); bars = 0
for j, (i0, i1) in enumerate(pieces):
    Q = KD.P[i0:i1]; f = KD.fit(Q, 0.02 * H) or ("line", 0)
    bars += KD.bars_for(f, 0.02 * H)
    if f[0] == "line": axs[3].plot(Q[[0, -1], 0], Q[[0, -1], 1], color=cols[j % 5], lw=1.8)
    else:
        A = np.c_[2 * Q, np.ones(len(Q))]; bb = (Q ** 2).sum(1); cx, cy, k = np.linalg.lstsq(A, bb, rcond=None)[0]; Rr = math.sqrt(k + cx * cx + cy * cy)
        ang = np.unwrap(np.arctan2(Q[:, 1] - cy, Q[:, 0] - cx)); aa = np.linspace(ang[0], ang[-1], 60)
        axs[3].plot(cx + Rr * np.cos(aa), cy + Rr * np.sin(aa), color=cols[j % 5], lw=1.8)
axs[3].set_title(f"The kit: {len(pieces)} pens on exact parts, {bars} bars, within 2% (very good)", fontsize=11)
# 5. a pen per stroke (the finer split), each its fewest bars within sloppy
base(axs[4], ""); tot = 0; worst = 0
for j, i in enumerate([6, 7, 8, 9, 2, 3, 4, 10, 11]):
    rs = [json.loads(l[8:]) for l in open(os.path.join(HERE, f"piece-{i}.txt")) if l.startswith("DRESULT")]
    ok = [r for r in rs if max(r["h_daisy"]) <= 0.08] or rs
    r = min(ok, key=lambda r: (r["bars"], max(r["h_daisy"]))); tot += r["bars"]; worst = max(worst, max(r["h_daisy"]))
    st = PD.stroke(i); bodies, okk, mu = OC.kinematics(np.array(r["shape"]), r["D"]); a = complex(*r["a"]); d = complex(*r["d"])
    Tb, ph = bodies[r["choice"][0]]; w = a * Tb + np.exp(1j * ph) * complex(*r["p"][0]) + d
    axs[4].plot(np.r_[w.real, w.real[0]], np.r_[w.imag, w.imag[0]], color=cols[j % 5], lw=1.3)
axs[4].set_title(f"A pen to each stroke: 9 linkages, {tot} bars, {100*worst:.1f}% (sloppy)", fontsize=11)
# 6. one linkage
rs = [json.loads(l[8:]) for l in open(os.path.join(HERE, "oc_daisy.txt")) if l.startswith("DRESULT")]
r = min(rs, key=lambda r: max(r["h"])); bodies, okk, mu = OC.kinematics(np.array(r["shape"]), r["D"]); a = complex(*r["a"]); d = complex(*r["d"])
Tb, ph = bodies[r["choice"][0]]; w = a * Tb + np.exp(1j * ph) * complex(*r["p"][0]) + d
base(axs[5], f"One linkage, one pen: {r['bars']} bars, {100*max(r['h']):.0f}%"); axs[5].plot(np.r_[w.real, w.real[0]], np.r_[w.imag, w.imag[0]], color="#c0392b", lw=1.1)
fig.tight_layout(); fig.savefig(OUT, dpi=72)
