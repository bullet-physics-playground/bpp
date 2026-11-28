"""fewest arms per letter at each tolerance: greedy frequency sets from the
Fourier series of the timed walk, each refitted to the letter's shape"""
import numpy as np, json
from common import *
from scipy.optimize import minimize
from scipy.spatial import cKDTree
def fit_set(Pwalk, Tgt, ks, c_init, M=512, p=12, iters=300):
    T = cKDTree(Tgt); Ts = Tgt[::max(1, len(Tgt) // 1500)]
    t = np.linspace(0, 2 * np.pi, M, endpoint=False); E = np.exp(1j * np.outer(t, ks))
    def f(x):
        cc = x[:len(ks)] + 1j * x[len(ks):]; w = E @ cc; Q = np.c_[w.real, w.imag]
        d1, i1 = T.query(Q); g1 = Q - Tgt[i1]
        d2, i2 = cKDTree(Q).query(Ts); g2 = Q[i2] - Ts
        s = np.sum(d1 ** p) + np.sum(d2 ** p); F = s ** (1 / p)
        G = (d1 ** (p - 2))[:, None] * g1; np.add.at(G, i2, (d2 ** (p - 2))[:, None] * g2)
        gz = (G[:, 0] + 1j * G[:, 1]) * s ** (1 / p - 1); gc = np.conj(E).T @ gz
        return F, np.r_[gc.real, gc.imag]
    r = minimize(f, np.r_[c_init.real, c_init.imag], jac=True, method="L-BFGS-B", options={"maxiter": iters})
    cc = r.x[:len(ks)] + 1j * r.x[len(ks):]
    w = np.exp(1j * np.outer(np.linspace(0, 2 * np.pi, 1024, endpoint=False), ks)) @ cc
    return cc, hausdorff(np.c_[w.real, w.imag], Tgt) / height(Tgt)
def best(P, Tgt, tol, KMAX=40):
    z = P[:, 0] + 1j * P[:, 1]; N = len(z); c = np.fft.fft(z) / N; k = np.fft.fftfreq(N, 1 / N).astype(int)
    order = [i for i in np.argsort(-np.abs(c)) if k[i] != 0 and abs(k[i]) <= KMAX]
    for m in range(1, 40):
        sel = order[:m]; ks = [0] + [int(k[i]) for i in sel]; ci = np.array([c[0]] + [c[i] for i in sel])
        cc, e = fit_set(P, Tgt, ks, ci)
        if e <= tol: return m, e, ks, cc
    return None, e, ks, cc
if __name__ == "__main__":
    out = {}
    for L in LT.LETTERS:
        P = letter_walk(L, 1024); Tg = letter_target(L); row = {}
        for name, tol in LEVELS:
            m, e, ks, cc = best(P, Tg, tol)
            row[name] = {"m": m, "err": e, "ks": ks, "c": [[v.real, v.imag] for v in cc]}
        out[L] = row
        print(L, "  ".join(f"{n}: {row[n]['m']}" for n, _ in LEVELS), flush=True)
    json.dump(out, open("fitletters.json", "w"))
