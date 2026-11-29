"""make-gears.py -- Daisy's chain of arms on gears, for gear-chain.lua:
gears-daisy-N.lua for the arms fitted to Daisy (k = -N..N, in order of
frequency), with each arm's gear pair, and the closed Daisy to check
against. python3 make-gears.py 6 15 22"""
import sys, os, json, numpy as np
DAISY = os.environ.get("DAISY_DIR", os.path.join(os.path.dirname(os.path.abspath(__file__)), "daisy"))
sys.path.insert(0, DAISY); import daisy as D
F = json.load(open(os.path.join(DAISY, "daisyfit.json")))
for n in [int(a) for a in sys.argv[1:]] or [15]:
    d = F[str(n)]; cc = {int(k): complex(*v) for k, v in d["c"].items()}
    order = [k for k in sorted(cc) if k < 0] + [k for k in sorted(cc) if k > 0]
    L = ["-- made by make-gears.py: do not edit", "return {", f'  title = "Daisy on gears, {2*n} arms", n = {n}, height = {D.HEIGHT},',
         "  c0 = {%.6f, %.6f}," % (cc[0].real, cc[0].imag), "  arms = {"]
    for j, k in enumerate(order):
        c = cc[k]; Lj = abs(c)
        prev = order[j - 1] if j > 0 else 0; nxt = order[j + 1] if j + 1 < len(order) else None
        if nxt is None: gears = "nil"
        elif j == 0:       # the frame's gear at O, an idler, the arm ahead's gear: ratio 1 : n
            rb = Lj / (2 + 2 / n); ra = rb / n; ri = (Lj - ra - rb) / 2
            gears = "{ a = %.5f, b = %.5f, idler = %.5f }" % (ra, rb, ri)
        else:
            ratio = (nxt - k) / (prev - k); ra = Lj * abs(ratio) / (1 + abs(ratio)); rb = Lj - ra
            gears = "{ a = %.5f, b = %.5f }" % (ra, rb)
        L.append("    { k = %d, c = {%.6f, %.6f}, gears = %s }," % (k, c.real, c.imag, gears))
    L.append("  },")
    P = D.closed_poly()
    L.append("  curve = { %s }," % ", ".join("{%.3f, %.3f}" % tuple(p) for p in P))
    L.append("}")
    open(f"gears-daisy-{n}.lua", "w").write("\n".join(L) + "\n"); print("wrote", f"gears-daisy-{n}.lua")
