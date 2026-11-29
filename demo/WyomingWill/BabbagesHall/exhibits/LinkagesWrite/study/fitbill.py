"""fit +-n arms to a curve's shape directly (minimize a soft max of the
two-way distances), starting from the Fourier truncation.
  python3 fitbill.py            Bill  -> billfit.json
  python3 fitbill.py daisy      Daisy -> daisyfit.json"""
import numpy as np, json, sys
from common import *
from scipy.optimize import minimize
from scipy.spatial import cKDTree
WHICH = sys.argv[1] if len(sys.argv) > 1 else "bill"
P0 = (daisy_curve(2048) if WHICH == "daisy" else bill_curve(2048)); H = height(P0); T = cKDTree(P0)
def fit(n, M=1024, p=12, iters=400):
    z = P0[:, 0] + 1j * P0[:, 1]; N = len(z); c = np.fft.fft(z) / N; k = np.fft.fftfreq(N, 1 / N).astype(int)
    ks = [kk for kk in range(-n, n + 1)]
    c0 = np.array([c[list(k).index(kk)] for kk in ks])
    t = np.linspace(0, 2 * np.pi, M, endpoint=False); E = np.exp(1j * np.outer(t, ks))
    def f(x):
        cc = x[:len(ks)] + 1j * x[len(ks):]
        w = E @ cc; Q = np.c_[w.real, w.imag]
        d1, i1 = T.query(Q)                 # curve -> target
        g1 = (Q - P0[i1])                    # gradient direction
        tq = cKDTree(Q); d2, i2 = tq.query(P0[::2])   # target -> curve
        g2 = (Q[i2] - P0[::2])
        s1 = np.sum(d1 ** p); s2 = np.sum(d2 ** p)
        F = (s1 + s2) ** (1 / p)
        # gradient
        w1 = (d1 ** (p - 2))[:, None] * g1; w2 = np.zeros_like(Q); np.add.at(w2, i2, (d2 ** (p - 2))[:, None] * g2)
        G = (w1 + w2); coef = (s1 + s2) ** (1 / p - 1)
        gz = (G[:, 0] + 1j * G[:, 1]) * coef
        gc = np.conj(E).T @ gz             # d/dc* ...
        return F, np.r_[gc.real, gc.imag]
    x0 = np.r_[c0.real, c0.imag]
    r = minimize(f, x0, jac=True, method="L-BFGS-B", options={"maxiter": iters})
    cc = r.x[:len(ks)] + 1j * r.x[len(ks):]
    w = np.exp(1j * np.outer(np.linspace(0, 2 * np.pi, 1024, endpoint=False), ks)) @ cc
    e = hausdorff(np.c_[w.real, w.imag], P0) / H
    e0 = hausdorff(np.c_[(np.exp(1j * np.outer(np.linspace(0, 2*np.pi, 1024, endpoint=False), ks)) @ c0).real,
                         (np.exp(1j * np.outer(np.linspace(0, 2*np.pi, 1024, endpoint=False), ks)) @ c0).imag], P0) / H
    return dict(zip(ks, cc)), e0, e
if __name__ == "__main__":
    res = {}
    for n in ((8, 10, 12, 14, 16, 20, 24, 28) if WHICH == "daisy" else (6, 7, 8, 10, 12)):
        cc, e0, e = fit(n)
        print(f"n={n} ({2*n} arms): truncation {e0:.3f} -> fitted {e:.3f}", flush=True)
        res[n] = {"err": e, "c": {str(k): [v.real, v.imag] for k, v in cc.items()}}
    json.dump(res, open(WHICH + "fit.json", "w"))
