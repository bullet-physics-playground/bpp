"""arms for Daisy: k = -n..n, fitted to the closed curve's shape (a soft
maximum of the two-way distance), starting from its Fourier series"""
import os, sys, json, numpy as np
from scipy.optimize import minimize
from scipy.spatial import cKDTree
import daisy as D
P0 = D.curve(2048, smooth=False); T = cKDTree(P0); H = D.HEIGHT
TRUE = D.closed_poly()
def dense(P, step=0.1):
    P = np.vstack([P, P[:1]]); out = [P[0]]
    for a, b in zip(P[:-1], P[1:]):
        n = max(1, int(np.ceil(np.hypot(*(b - a)) / step))); out += [a + (b - a) * t for t in np.linspace(0, 1, n + 1)[1:]]
    return np.array(out)
TD = dense(TRUE); TT = cKDTree(TD)
def herr(w):
    """two-way distance from the pen's closed path to the true curve (written + return), in heights"""
    Q = dense(np.c_[w.real, w.imag]); return max(TT.query(Q)[0].max(), cKDTree(Q).query(TD)[0].max()) / H
def fit(n, M=1024, p=12, iters=600):
    z = P0[:, 0] + 1j * P0[:, 1]; N = len(z); c = np.fft.fft(z) / N; k = np.fft.fftfreq(N, 1 / N).astype(int)
    ks = list(range(-n, n + 1)); c0 = np.array([c[list(k).index(kk)] for kk in ks])
    t = np.linspace(0, 2 * np.pi, M, endpoint=False); E = np.exp(1j * np.outer(t, ks))
    def f(x):
        cc = x[:len(ks)] + 1j * x[len(ks):]; w = E @ cc; Q = np.c_[w.real, w.imag]
        d1, i1 = T.query(Q); g1 = Q - P0[i1]
        d2, i2 = cKDTree(Q).query(P0[::2]); g2 = Q[i2] - P0[::2]
        s = np.sum(d1 ** p) + np.sum(d2 ** p); F = s ** (1 / p)
        G = (d1 ** (p - 2))[:, None] * g1; np.add.at(G, i2, (d2 ** (p - 2))[:, None] * g2)
        gz = (G[:, 0] + 1j * G[:, 1]) * s ** (1 / p - 1); gc = np.conj(E).T @ gz
        return F, np.r_[gc.real, gc.imag]
    r = minimize(f, np.r_[c0.real, c0.imag], jac=True, method="L-BFGS-B", options={"maxiter": iters})
    cc = r.x[:len(ks)] + 1j * r.x[len(ks):]
    tt = np.linspace(0, 2 * np.pi, 2048, endpoint=False)
    return dict(zip(ks, cc)), herr(np.exp(1j * np.outer(tt, ks)) @ c0), herr(np.exp(1j * np.outer(tt, ks)) @ cc)
if __name__ == "__main__":
    res = {}
    for n in [int(a) for a in sys.argv[1:]] or (8, 10, 12, 15, 18, 22, 26, 30, 36, 42):
        cc, e0, e = fit(n)
        print(f"n={n} ({2*n} arms): series {100*e0:.1f}% -> fitted {100*e:.1f}% of the height", flush=True)
        res[n] = {"err": e, "err_series": e0, "c": {str(k): [v.real, v.imag] for k, v in cc.items()}}
    json.dump(res, open("daisyfit.json", "w"))
