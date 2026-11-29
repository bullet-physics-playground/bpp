"""kempe_chain.py -- a buildable Kempe linkage for a curve sum c_k e^(i k th),
k = +-1..+-n, as a chain of arms, each made at its joint by a reversor from
the two directions before it (k+1 = 2k - (k-1)), the directions carried
along arms by parallelograms. Optionally braced (Abbott 2008): a crossed
parallelogram gets four bars to a new joint X from its sides' midpoints, a
parallelogram one bar between two sides' midpoints.

The mechanism is built at th0 from the formulas, then handed to linksolve,
which knows only bodies and pins, and turned a whole turn."""
import sys, json, numpy as np
from linksolve import Mech

def u(a): return np.array([np.cos(a), np.sin(a)])
def circles(p0, r0, p1, r1):
    d = np.linalg.norm(p1 - p0); a = (r0**2 - r1**2 + d**2) / (2 * d); h = np.sqrt(max(0, r0**2 - a**2))
    m = p0 + a * (p1 - p0) / d; perp = np.array([-(p1 - p0)[1], (p1 - p0)[0]]) / d
    return m + h * perp, m - h * perp

class Builder:
    def __init__(self, O, c0, coeffs, n, th0, L, s, braced, R2f=1.6, stagger=False):
        self.phase = {}; self.stagger = stagger; self.nrev = 3 * n - 1
        self.M = Mech(); self.th0 = th0; self.L, self.s = L, s; self.braced = braced; self.R2f = R2f
        self.count = {"arms": 0, "reversors": 0, "parallelograms": 0, "brace bars": 0, "reversor bars": 0, "carry bars": 0}
        self.O = np.array(O, float); self.coeffs = coeffs
    # a direction available at a joint: (body, k)
    def ang(self, k, ph=0.0): return k * self.th0 + ph
    def brace_contra(self, V, B):
        """V: 4 vertices, sides V0V1 long (body B[0]), V1V2 short (B[1]), V2V3 long (B[2]), V3V0 short (B[3])"""
        M = self.M
        mids = [(V[i] + V[(i + 1) % 4]) / 2 for i in range(4)]      # K, L, M, N
        a = np.linalg.norm(V[1] - V[0]); b = np.linalg.norm(V[2] - V[1])
        R2 = self.R2f * a; R1 = np.sqrt(R2**2 - (a * a - b * b) / 4)
        X = circles(mids[1], R2, mids[3], R2)[0]
        for i, R in zip(range(4), (R1, R2, R1, R2)):
            assert abs(np.linalg.norm(X - mids[i]) - R) < 1e-9, ("brace", np.linalg.norm(X - mids[i]), R)
        bars = [M.bar(X, mids[i], "brace") for i in range(4)]
        for i in range(4): M.pin(bars[i], B[i], mids[i])
        for i in range(1, 4): M.pin(bars[0], bars[i], X)
        self.count["brace bars"] += 4
    def reversor(self, J, A, ka, X, kx):
        """at joint J: body A (direction ka), body X (direction kx) -> new body, direction 2ka - kx.
        With STAGGER, A's bar sits at an offset so this reversor lies flat at its own crank angle."""
        M, L, s = self.M, self.L, self.s; r = s * s / L
        pa, pb = self.phase.get(A, 0.0), self.phase.get(X, 0.0)
        delta = 0.0
        if self.stagger:
            j = self.count["reversors"]; tflat = self.th0 + 0.5 + j * np.pi / self.nrev   # (spread over half a turn)
            # relative angle (ka - kx) th + pa + delta - pb is 0 at th = tflat
            delta = -((ka - kx) * tflat + pa - pb)
        al, be = self.ang(ka, pa + delta), self.ang(kx, pb); ko = 2 * ka - kx
        pout = 2 * (pa + delta) - pb
        Pax = J + L * u(be); Pa = J + s * u(al)
        b1, b2 = circles(Pax, s, Pa, L); par = Pax + Pa - J
        Bp = b1 if np.linalg.norm(b1 - par) > np.linalg.norm(b2 - par) else b2
        C = Pa + r * (Bp - Pa) / L
        Q = J + r * u(self.ang(ko, pout))
        assert abs(np.linalg.norm(Q - C) - s) < 1e-9, ("reversor", np.linalg.norm(Q - C), s)
        b_xb = M.bar(Pax, Bp, "rev X-B"); b_pb = M.bar(Pa, Bp, "rev P-B"); b_cq = M.bar(C, Q, "rev C-Q")
        out = M.body(J[0], J[1], self.ang(ko, pout), f"arm {ko}"); self.phase[out] = pout
        M.pin(X, b_xb, Pax); M.pin(A, b_pb, Pa); M.pin(b_xb, b_pb, Bp); M.pin(b_pb, b_cq, C); M.pin(b_cq, out, Q)
        M.pin(A, out, J)
        if X != 0 or True: M.pin(A, X, J) if not self._pinned(A, X) else None
        self.count["reversors"] += 1; self.count["reversor bars"] += 3
        if self.braced:
            self.brace_contra([J, Pax, Bp, Pa], [X, b_xb, b_pb, A])            # big: L, s, L, s
            self.brace_contra([Pa, C, Q, J], [b_pb, b_cq, out, A])              # small: J-Pa s (A), Pa-C r, C-Q s, Q-J r
        return out, ko
    def _pinned(self, a, b):
        return any({p[0], p[2]} == {a, b} for p in self.M.pins)
    def carry(self, J0, D, kd, E, J1):
        """carry direction kd (body D, through J0) over arm E (J0 -> J1): a new body at J1, direction kd
        (over an arm 0 long, nothing: D itself is at J1)"""
        arm = np.linalg.norm(np.asarray(J1) - np.asarray(J0))
        if arm < 1e-12: return D
        M = self.M; l = self.s
        ph = self.phase.get(D, 0.0)
        Bw = J0 + l * u(self.ang(kd, ph)); Cw = J1 + l * u(self.ang(kd, ph))
        Dp = M.body(J1[0], J1[1], self.ang(kd, ph), f"dir {kd}"); self.phase[Dp] = ph
        link = M.bar(Bw, Cw, "carry link")
        M.pin(D, link, Bw); M.pin(Dp, link, Cw); M.pin(E, Dp, J1)
        self.count["parallelograms"] += 1; self.count["carry bars"] += 2
        if self.braced:
            m1, m2 = (J0 + Bw) / 2, (J1 + Cw) / 2
            br = M.bar(m1, m2, "brace"); M.pin(D, br, m1); M.pin(Dp, br, m2); self.count["brace bars"] += 1
        return Dp

def build(coeffs, c0, n, th0=0.6, L=0.5, s=0.25, braced=True, stagger=False, min_arm=0.0):
    """coeffs: {k: complex}; returns the builder, the pen (body, local point).
    min_arm: an arm shorter than this is left out (made 0 long): its joints
    coincide, and nothing is carried over it (a parallelogram on a very short
    arm is all but flat: it can't be solved, or built)"""
    coeffs = {k: (c if abs(c) >= min_arm else 0j) for k, c in coeffs.items()}
    Bd = Builder(0, c0, coeffs, n, th0, L, s, braced, stagger=stagger)
    Bd.nrev = 2 * n - 1; M = Bd.M
    O = np.array([c0.real, c0.imag]) * 0      # the chain starts at the origin; c0 added to the pen after
    crank = M.body(0, 0, th0, "crank"); M.pin(0, crank, O); M.drive = (crank, th0)
    def tip(J, k):
        c = coeffs.get(k, 0); return J + abs(c) * u(k * th0 + np.angle(c))
    # arm 1 = the crank
    J = O; arms = {1: crank}; joints = [O]
    J1 = tip(O, 1)
    # carry the ground's direction over arm 1
    d0 = Bd.carry(O, 0, 0, crank, J1) if np.linalg.norm(J1 - O) > 1e-12 else 0
    here = {1: crank, 0: d0}; J = J1
    for k in range(1, n):                                    # make arm k+1 at the tip of arm k
        out, ko = Bd.reversor(J, here[k], k, here[k - 1], k - 1)
        Jn = tip(J, ko)
        nxt = {ko: out}
        # carry what is needed further: k (to make k+2 at Jn), and 0, 1 (for the negatives at the end)
        for kd in sorted({k, 0, 1}):
            if kd in here and kd != ko:
                nxt[kd] = Bd.carry(J, here[kd], kd, out, Jn)
        here, J = nxt, Jn
    # the negatives: -1 = 2*0 - 1, then -(m+1) = 2(-m) - (-(m-1))
    out, ko = Bd.reversor(J, here[0], 0, here[1], 1)
    Jn = tip(J, -1); nxt = {-1: out}
    if n > 1: nxt[0] = Bd.carry(J, here[0], 0, out, Jn)
    here, J = nxt, Jn
    for m in range(1, n):
        out, ko = Bd.reversor(J, here[-m], -m, here[-m + 1], -m + 1)
        Jn = tip(J, ko); nxt = {ko: out}
        if m + 1 < n: nxt[-m] = Bd.carry(J, here[-m], -m, out, Jn)
        here, J = nxt, Jn
    pen_body = here[-n]; pen_loc = M.local(pen_body, J)
    return Bd, pen_body, pen_loc

def ideal(coeffs, th):
    return sum(c * np.exp(1j * k * th) for k, c in coeffs.items())

if __name__ == "__main__":
    from common import bill_curve
    P = bill_curve(); z = P[:, 0] + 1j * P[:, 1]; N = len(z)
    cf = np.fft.fft(z) / N; ks = np.fft.fftfreq(N, 1 / N).astype(int)
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 8
    braced = (sys.argv[2] != "0") if len(sys.argv) > 2 else True
    coeffs = {int(k): cf[i] for i, k in enumerate(ks) if k != 0 and abs(k) <= n}
    Bd, pb, pl = build(coeffs, cf[0], n, braced=braced)
    M = Bd.M
    print("n", n, "braced" if braced else "unbraced", "bodies", len(M.poses) - 1, "pins", len(M.pins), Bd.count)
    th0 = Bd.th0
    def watch(m):
        p = m.world(pb, pl); th = m.poses[m.drive[0]][2]
        return abs(complex(*p) - ideal(coeffs, th))
    steps = int(sys.argv[3]) if len(sys.argv) > 3 else 720
    phis = th0 + 2 * np.pi * np.arange(1, steps + 1) / steps
    import time; t = time.time()
    # (a fast solver: sparse jacobian)
    out, worst, jump = M.run(phis, watch)
    print("pen off the sum by %.2e at most; pins open %.2e at most; biggest step %.3f; %.0f s" % (max(out), worst, jump, time.time() - t))
