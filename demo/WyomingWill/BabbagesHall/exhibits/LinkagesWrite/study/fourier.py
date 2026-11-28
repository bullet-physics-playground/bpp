"""How many turning arms (Fourier terms) each letter and Bill need, at the
three tolerances. Terms are chosen greedily by size from |k| <= KMAX."""
import json, numpy as np
from common import *
KMAX = 60
def terms(z):
    N = len(z); c = np.fft.fft(z) / N; k = np.fft.fftfreq(N, 1 / N).astype(int)
    keep = [(abs(c[i]), int(k[i]), c[i]) for i in range(N) if k[i] != 0 and abs(k[i]) <= KMAX]
    keep.sort(key=lambda q: -q[0])
    return c[0], keep
def recon(c0, chosen, n=1024):
    t = np.linspace(0, 2 * np.pi, n, endpoint=False)
    z = np.full(n, c0, complex)
    for _, k, c in chosen: z += c * np.exp(1j * k * t)
    return np.c_[z.real, z.imag]
def need(P, T, tol):
    z = P[:, 0] + 1j * P[:, 1]; c0, keep = terms(z); H = height(T)
    for m in range(1, len(keep) + 1):
        e = hausdorff(recon(c0, keep[:m]), T) / H
        if e <= tol: return m, e, keep[:m], c0
    return None, e, keep, c0
def main():
    out = {}
    for L in list(LT.LETTERS) + ["Bill"]:
        if L == "Bill": P = bill_curve(); T = P
        else: P = letter_walk(L); T = letter_target(L)
        row = {}
        for name, tol in LEVELS:
            m, e, ch, c0 = need(P, T, tol)
            row[name] = {"m": m, "err": e, "kmax": max(abs(q[1]) for q in ch),
                         "terms": [[q[1], q[2].real, q[2].imag] for q in ch], "c0": [c0.real, c0.imag]}
        out[L] = row
        print(L, "  ".join(f"{n}: {row[n]['m']} arms (|k|<={row[n]['kmax']})" for n, _ in LEVELS), flush=True)
    json.dump(out, open("fourier.json", "w"))
if __name__ == "__main__": main()
