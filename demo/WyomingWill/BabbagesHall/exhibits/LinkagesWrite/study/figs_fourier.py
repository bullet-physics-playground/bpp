import numpy as np, json, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from common import *
INK, GREY, RED, BLUE = "#2b2b2b", "#b8b8b8", "#c0392b", "#2b6cb0"
F = json.load(open("fitletters.json")); BF = json.load(open("billfit.json"))
def chain(ks, cc, th):
    order = np.argsort([-abs(c) if k != 0 else -1e9 for k, c in zip(ks, cc)])
    p = 0j; pts = [p]
    for i in order:
        p += cc[i] * np.exp(1j * ks[i] * th); pts.append(p)
    return np.array(pts)
def curve(ks, cc, n=800):
    t = np.linspace(0, 2 * np.pi, n + 1); return sum(c * np.exp(1j * k * t) for k, c in zip(ks, cc))
fig, axs = plt.subplots(4, 7, figsize=(14, 9))
for ax, L in zip(axs.flat, LT.LETTERS):
    d = F[L]["very good"]; ks = d["ks"]; cc = [complex(*c) for c in d["c"]]
    T = letter_target(L); ax.plot(T[:, 0], T[:, 1], ".", ms=0.6, color=GREY)
    z = curve(ks, cc); ax.plot(z.real, z.imag, color=RED, lw=1.3)
    ch = chain(ks, cc, 0.9); ax.plot(ch.real, ch.imag, "-o", color=BLUE, lw=0.9, ms=1.8)
    ax.set_title(f"{L}: {d['m']} arms", fontsize=10); ax.set_aspect("equal"); ax.axis("off")
for ax in axs.flat[26:]: ax.axis("off")
axs.flat[26].text(0, 0.5, "Each letter drawn by a chain of\nturning arms (blue), each turning\na whole number of times per turn\nof the crank; red, the pen's path;\ngrey, the letter. Very good: every\npoint within 2% of the height.", fontsize=9, va="center")
fig.tight_layout(); fig.savefig("fig-fourier-letters.png", dpi=90)
fig, axs = plt.subplots(1, 3, figsize=(15, 4.6))
P = bill_curve();
for ax, (n, lab) in zip(axs, ((6, "sloppy"), (8, "ok"), (10, "very good"))):
    d = BF[str(n)]; ks = [int(k) for k in d["c"]]; cc = [complex(*v) for v in d["c"].values()]
    ax.plot(P[:, 0], P[:, 1], color=GREY, lw=3)
    z = curve(ks, cc); ax.plot(z.real, z.imag, color=RED, lw=1.4)
    ch = chain(ks, cc, 2.2); ax.plot(ch.real, ch.imag, "-o", color=BLUE, lw=1, ms=2.5)
    ax.set_title(f"Bill, {lab}: {2*n} arms (k = -{n}..{n}), {d['err']*100:.1f}% off", fontsize=11)
    ax.set_aspect("equal"); ax.axis("off")
fig.tight_layout(); fig.savefig("fig-fourier-bill.png", dpi=90)
