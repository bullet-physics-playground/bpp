#!/usr/bin/env python3
"""fig-circle.py: FINDINGS' figure of the pen's circle, from machine-test.lua's log.
MT_LOG=/tmp/two.txt build/release/bpp -f .../tests/machine-test.lua -n 3120, then
python3 fig-circle.py /tmp/two.txt fig-circle.png"""
import math, sys
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
D = [tuple(map(float, l.split())) for l in open(sys.argv[1]) if len(l.split()) == 3]
for w in range(0, 9):
    x, a, b = min(D, key=lambda d: abs(d[0] - w * math.pi / 2))
    if abs(x - w * math.pi / 2) < 0.02: print("%.2f waves: radius %.4f" % (w / 4, math.hypot(a, b)))
fig, ax = plt.subplots(figsize=(4.2, 4.2))
t = [2 * math.pi * k / 360 for k in range(361)]
ax.plot([4 * math.cos(k) for k in t], [4 * math.sin(k) for k in t], color="#9a9488", lw=1, ls="--", label="exact: y'' = -y")
ax.plot([d[1] for d in D], [d[2] for d in D], color="#1f4e79", lw=1.3, label="the pen, two waves")
ax.set_aspect("equal"); ax.set_xlabel("y' (cm)"); ax.set_ylabel("y (cm)")
for s in ("top", "right"): ax.spines[s].set_visible(False)
ax.legend(frameon=False, loc="center", fontsize=8)
fig.tight_layout(); fig.savefig(sys.argv[2], dpi=170)
