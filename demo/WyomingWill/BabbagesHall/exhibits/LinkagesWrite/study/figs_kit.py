"""the kit's parts, each a real design, drawn at one pose with its pen's path
(the same formulas and branches as the searches that found them)"""
import numpy as np, math, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
INK, GREY, RED, BLUE, GOLD, GREEN = "#2b2b2b", "#bbbbbb", "#c0392b", "#2b6cb0", "#d69e2e", "#6b8e23"
u = lambda a: np.array([np.cos(a), np.sin(a)])
TH = np.linspace(0, 2 * np.pi, 721)
def crank_rocker(th, a=0.79, b=2.68, c=1.0, d=2.74):
    """as kit search: O1 origin, O2 (d, 0); returns A, B, rocker angle"""
    e = math.sqrt(a * a + d * d - 2 * a * d * math.cos(th))
    psi = math.atan2(-a * math.sin(th), d - a * math.cos(th)) + math.acos(max(-1, min(1, (c * c + e * e - b * b) / (2 * c * e))))
    # psi is measured from the O2 -> O1 line reversed? (from +x at O2 pointing back): rebuild B from A
    A = a * u(th); O2 = np.array([d, 0.0])
    # B on circle(O2, c) at distance b from A: take the one matching psi's branch (upper)
    dd = np.linalg.norm(A - O2); aa = (c * c - b * b + dd * dd) / (2 * dd); h = math.sqrt(max(0, c * c - aa * aa))
    m = O2 + aa * (A - O2) / dd; perp = np.array([-(A - O2)[1], (A - O2)[0]]) / dd
    B = m - h * perp
    return A, B, math.atan2(B[1] - O2[1], B[0] - O2[0])
def stage(piv, ang, a, b, c, d, pdir=0.0):
    """as amp.stage2, in a frame at piv with the output pivot at d along pdir"""
    A = piv + a * u(ang); O3 = piv + d * u(pdir); e = np.linalg.norm(A - O3)
    base = math.atan2(A[1] - O3[1], A[0] - O3[0]); alp = math.acos(max(-1, min(1, (c * c + e * e - b * b) / (2 * c * e))))
    C = O3 + c * u(base + alp)
    return A, C, O3, base + alp
def draw(ax, segs, path, title, pen):
    ax.plot(path[:, 0], path[:, 1], color=RED, lw=2.6, zorder=1)
    for (p, q, c) in segs: ax.plot([p[0], q[0]], [p[1], q[1]], "-", color=c, lw=2.2, zorder=2)
    for (p, q, c) in segs:
        if c != GREY: ax.plot([p[0], q[0]], [p[1], q[1]], "o", ms=6, mfc="white", mec="#222", mew=1.1, zorder=3)   # (the pins)
    ax.plot(*pen, "o", color=RED, ms=7, zorder=3)
    ax.set_title(title, fontsize=10.5); ax.set_aspect("equal"); ax.axis("off")
fig, axs = plt.subplots(1, 4, figsize=(18, 5.6))
O1, O2 = np.zeros(2), np.array([2.74, 0.0])
# 1. the rocker
R = 1.6; P = []
for th in TH: A, B, ps = crank_rocker(th); P.append(O2 + R * u(ps))
P = np.array(P); A, B, ps = crank_rocker(1.0)
sw = math.degrees(np.ptp(np.unwrap(np.arctan2(P[:, 1], P[:, 0] - 2.74))))
draw(axs[0], [(O1, O2, GREY), (O1, A, BLUE), (A, B, GOLD), (O2, O2 + R * u(ps), GREEN)], P,
     f"THE ROCKER (4 bars)\nan exact arc of up to about 100 degrees ({sw:.0f} here)", O2 + R * u(ps))
# 2. Chebyshev's line, its left rocker driven by a crank-rocker
s = 0.5
def cheb(ang):
    B = 2.5 * s * u(ang); D = np.array([2 * s, 0.0]); dd = np.linalg.norm(B - D)
    aa = (s * s - (2.5 * s) ** 2 + dd * dd) / (2 * dd); h = math.sqrt(max(0, s * s - aa * aa))
    m = B + aa * (D - B) / dd; perp = np.array([-(D - B)[1], (D - B)[0]]) / dd
    C = m - h * perp; return B, C, (B + C) / 2
# the rocker's range for a travel of 2 s: find it
angs = np.radians(np.linspace(20, 160, 2801)); X = np.array([cheb(a)[2][0] for a in angs])
ok = (X >= 0) & (X <= 2 * s); a_lo, a_hi = angs[ok].min(), angs[ok].max()
# the crank-rocker: its rocker is Chebyshev's left rocker; a point on it at r1 from A0; crank pivot G, crank cr:
r1 = 0.55 * s; mid = (a_lo + a_hi) / 2; half = (a_hi - a_lo) / 2
p_lo, p_hi = r1 * u(a_lo), r1 * u(a_hi)
# (the crank-rocker's classic design: at the swing's two ends the crank and
# the coupler lie in line: |G p_hi| = lc + cr, |G p_lo| = lc - cr. Over
# places G, the one with the best least transmission angle)
best = None
for gx in np.linspace(-1.5, 1.5, 61):
    for gy in np.linspace(-1.6, 0.2, 37):
        G_ = np.array([gx, gy]); dh, dl = np.linalg.norm(p_hi - G_), np.linalg.norm(p_lo - G_)
        cr_, lc_ = abs(dh - dl) / 2, (dh + dl) / 2
        if cr_ < 0.04 or np.linalg.norm(G_) < 0.25: continue
        mus = []
        for ang in np.linspace(a_lo, a_hi, 30):
            q_ = r1 * u(ang); v1 = q_ - G_; e = np.linalg.norm(v1)
            # transmission at the rocker: angle between coupler and rocker arm
            if e > lc_ + cr_ or e < lc_ - cr_: mus = [0]; break
            cosk = (cr_ ** 2 - lc_ ** 2 - e * e) / (-2 * lc_ * e); kk = math.acos(max(-1, min(1, cosk)))
            # coupler direction from q toward K (either side): use the min over both
            for sgn in (1, -1):
                dirc = math.atan2(-v1[1], -v1[0]) + sgn * kk
                arm = math.atan2(q_[1], q_[0]); mu = abs(math.degrees((dirc - arm + math.pi) % (2 * math.pi) - math.pi))
                mus.append(min(mu, 180 - mu))
        m_ = min(mus)
        if best is None or m_ > best[0]: best = (m_, G_, cr_, lc_)
mu_best, G, cr, lc = best
P = []; pose = None
for i, th in enumerate(TH):
    K = G + cr * u(th); dd = np.linalg.norm(K); aa = (r1 * r1 - lc * lc + dd * dd) / (2 * dd); h = math.sqrt(max(0, r1 * r1 - aa * aa))
    m = aa * K / dd; perp = np.array([-K[1], K[0]]) / dd
    c1_, c2_ = m + h * perp, m - h * perp
    q = c1_ if math.atan2(c1_[1], c1_[0]) > 0.2 and abs(math.atan2(c1_[1], c1_[0]) - mid) < abs(math.atan2(c2_[1], c2_[0]) - mid) else c2_
    ang = math.atan2(q[1], q[0]); B, C, pen = cheb(ang); P.append(pen)
    if i == 150: pose = (K, q, B, C, pen)
P = np.array(P); K, q, B, C, pen = pose
trav = np.ptp(P[:, 0]); dev = np.ptp(P[:, 1])
draw(axs[1], [(O1, np.array([2 * s, 0]), GREY), (G, K, BLUE), (K, q, GOLD), (O1, B, GREEN), (np.array([2 * s, 0]), C, GREEN), (B, C, GREEN)], P,
     f"CHEBYSHEV'S LINE (6 bars)\ntravel {trav:.2f}: off straight {dev/trav*100:.2f}% of it", pen)
# 3. the six-bar arc: stage 2 (b .76, c .58, d .51, from -105.72) on the rocker
lo = min(crank_rocker(th)[2] for th in TH);
def six(th):
    A, B, ps = crank_rocker(th); off = math.radians(-105.72) - lo
    A2, C2, O3, out = stage(O2, ps + off, 1.0, 0.76, 0.58, 0.51)
    return A, B, ps, A2, C2, O3, out
P = np.array([six(th)[4] for th in TH]); A, B, ps, A2, C2, O3, out = six(1.0)
O3 = O2 + 0.51 * u(0); sw6 = math.degrees(np.ptp(np.unwrap(np.arctan2(P[:, 1] - O3[1], P[:, 0] - O3[0]))))
draw(axs[2], [(O1, O2, GREY), (O1, A, BLUE), (A, B, GOLD), (O2, B, GREEN), (O2, A2, GREEN), (A2, C2, GOLD), (O3, C2, GREEN)], P,
     f"THE SIX-BAR ARC (6 bars)\nan exact arc of {sw6:.0f} degrees: a half circle", C2)
# 4. the eight-bar arc: stage 3 (b .86, c .74, d .53, from -148.04) on stage 2's output, scaled .58
outs = np.unwrap([six(th)[6] for th in TH]); lo2 = outs.min(); sc = 0.58
P = []; snap = None
for i, th in enumerate(TH):
    A, B, ps, A2, C2, O3, out = six(th)
    A3, C3, O4, out3 = stage(O3, outs[i] + math.radians(-148.04) - lo2, sc, 0.86 * sc, 0.74 * sc, 0.53 * sc)
    P.append(C3)
    if i == 200: snap = [(O1, O2, GREY), (O1, A, BLUE), (A, B, GOLD), (O2, B, GREEN), (O2, A2, GREEN), (A2, C2, GOLD), (O3, C2, GREEN), (O3, A3, GREEN), (A3, C3, GOLD), (O4, C3, GREEN)], C3
P = np.array(P); sw8 = math.degrees(np.ptp(np.unwrap(np.arctan2(P[:, 1] - O4[1], P[:, 0] - O4[0]))))
draw(axs[3], snap[0], P, f"THE EIGHT-BAR ARC (8 bars)\nan exact arc of {sw8:.0f} degrees: a C", snap[1])
fig.tight_layout(); fig.savefig("fig-kit-parts.png", dpi=90)
print(sw, trav, dev, sw6, sw8)
