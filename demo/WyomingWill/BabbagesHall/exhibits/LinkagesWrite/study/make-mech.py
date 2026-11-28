"""make-mech.py -- write the Kempe chains for mech-play.lua (bpp):
mech-b2/3/4.lua (braced, k = +-2..4, Bill's plain Fourier terms),
mech-bill-braced/unbraced.lua (k = +-8, the terms fitted to Bill's shape),
mech-s4b/s4u/s8b/s8u.lua (the same, staggered).
  python3 make-mech.py; MP_FILE=mech-b2.lua bpp -f mech-play.lua -n 7200"""
import numpy as np, json, kempe_chain as K, export
from common import bill_curve
P = bill_curve(); z = P[:, 0] + 1j * P[:, 1]; N = len(z); cf = np.fft.fft(z) / N; ks = np.fft.fftfreq(N, 1 / N).astype(int)
def plain(n): return {int(k): cf[i] for i, k in enumerate(ks) if k != 0 and abs(k) <= n}
for n in (2, 3, 4):
    B, pb, pl = K.build(plain(n), cf[0], n, braced=True)
    export.to_lua(B.M, pb, pl, plain(n), f"mech-b{n}.lua", f"braced n={n} ({len(B.M.poses)-1} bodies)", th0=B.th0)
d = json.load(open("billfit.json"))["8"]
fit8 = {int(k): complex(*v) for k, v in d["c"].items() if int(k) != 0}; c0 = complex(*d["c"]["0"])
for braced in (True, False):
    B, pb, pl = K.build(fit8, c0, 8, braced=braced)
    export.to_lua(B.M, pb, pl, fit8, "mech-bill-%s.lua" % ("braced" if braced else "unbraced"), "Kempe Bill " + ("braced" if braced else "unbraced"), th0=B.th0)
for n, cfs in ((4, plain(4)), (8, plain(8))):
    for braced in (True, False):
        B, pb, pl = K.build(cfs, cf[0], n, braced=braced, stagger=True)
        export.to_lua(B.M, pb, pl, cfs, f"mech-s{n}{'b' if braced else 'u'}.lua",
                      f"staggered n={n} {'braced' if braced else 'unbraced'} ({len(B.M.poses)-1} bodies)", th0=B.th0)
