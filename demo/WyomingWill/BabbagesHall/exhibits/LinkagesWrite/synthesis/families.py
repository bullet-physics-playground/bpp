"""families.py -- linkage families for an alphabet of linkages (William,
2026-12-02): every family is one topology, one choice of ground, one link
driven and one carrying the pen; its members differ only in their lengths.

The chains, by their joints (a link is the joints it carries):
  the arm       a single link on a pivot (the pen on it: an exact arc)
  the four-bar  one loop of four links
  Watt's        two three-pin links joined directly; two four-bar loops
  Stephenson's  two three-pin links apart; a four-bar and a five-bar loop
  Hoecken's     a crank pinned to a rod that slides through a collar
                swivelling on a fixed pivot, the pen on the rod (the 1867
                slider: an inverted slider-crank; William's walkers)

The rules (William): every linkage has one crank, driven by a motor, and
no guides: nothing slides along a fixed straight edge; a slide only through
a collar that swivels on a pivot.
A chain with a ground chosen is an inversion: the four-bar; Watt I (binary
ground), Watt II (ternary ground); Stephenson I (binary ground joining both
ternaries), II (binary ground joining a ternary and a binary), III
(ternary ground). (Plecnik and McCarthy, "Design of Stephenson linkages
that guide a point along a specified trajectory", Mech. Mach. Theory 2016;
the exhibit's search used Stephenson III and longer chains like it.)

A member: every joint's place at the start (so it starts assembled, on
its branch), the pen's point on its link, and how far the input turns. It
is followed through that sweep by Newton's method on its links' lengths,
many members at once (numpy, batched over the optimizer's population).

  python3 families.py      -> the families, each drawn once (fig-families.png)
"""
import itertools, math, numpy as np

CHAINS = {
    "arm":        [(0,), (0, 1)],                           # (the ground is just the pivot)
    "four-bar":   [(0, 1), (0, 2), (2, 3), (1, 3)],
    "Watt":       [(0, 1, 2), (2, 3, 4), (0, 5), (5, 3), (1, 6), (6, 4)],
    "Stephenson": [(0, 1, 2), (3, 4, 5), (0, 3), (1, 4), (2, 6), (6, 5)],
}

def automorphisms(links, nj):
    """the joint permutations that map the chain onto itself"""
    S = {frozenset(l) for l in links}; out = []
    for p in itertools.permutations(range(nj)):
        if {frozenset(p[j] for j in l) for l in links} == S: out.append(p)
    return out

def inversion_name(chain, links, g):
    if chain in ("arm", "four-bar"): return chain
    G = links[g]; tern = [l for l in links if len(l) == 3]
    if chain == "Watt": return "Watt II" if len(G) == 3 else "Watt I"
    if len(G) == 3: return "Stephenson III"
    return "Stephenson I" if all(set(G) & set(t) for t in tern) else "Stephenson II"

def families():
    """[(name, chain, links, ground, input, pen)], one per family, symmetric duplicates removed"""
    out = []
    for chain, links in CHAINS.items():
        nj = 1 + max(max(l) for l in links)
        A = automorphisms(links, nj); seen = set()
        idx = {frozenset(l): k for k, l in enumerate(links)}
        for g, i, p in itertools.product(range(len(links)), repeat=3):
            G, I, P = links[g], links[i], links[p]
            if chain == "arm" and g != 0: continue
            if i == g or p == g or not (set(G) & set(I)): continue
            if p == i and chain != "arm": continue           # (a pen on the input draws a circle: that is the arm)
            key = min((idx[frozenset(a[j] for j in G)], idx[frozenset(a[j] for j in I)], idx[frozenset(a[j] for j in P)]) for a in A)
            if key in seen: continue
            seen.add(key)
            name = inversion_name(chain, links, g)
            out.append(dict(name=name, chain=chain, links=links, ground=g, input=i, pen=p, nj=nj))
    # (a readable label: the inversion, then which links drive and carry the pen)
    for f in out:
        L = f["links"]; kind = lambda k: ("ternary" if len(L[k]) == 3 else "binary")
        if f["chain"] != "Hoecken":
            f["label"] = f["name"] if f["chain"] == "arm" else f"{f['name']}: driven {kind(f['input'])}, pen on {kind(f['pen'])}"
    out.append(dict(name="Hoecken's slider", chain="Hoecken", links=[], ground=None, input=None, pen=None, nj=3,
                    label="Hoecken's slider: driven crank, pen on the rod"))
    # (number the duplicates of a label)
    from collections import Counter
    c = Counter(f["label"] for f in out); k = Counter()
    for f in out:
        if c[f["label"]] > 1: k[f["label"]] += 1; f["label"] += f" ({k[f['label']]})"
    return out

class Family:
    """a family, ready to trace: params -> the pen's path (and every joint's) over the sweep"""
    def __init__(self, f, nsteps=60):
        self.f = f; L = f["links"]; G = set(L[f["ground"]]); I = L[f["input"]]
        self.nj = f["nj"]; self.nsteps = nsteps
        self.piv = [j for j in I if j in G][0]                       # (the input's pivot on the ground)
        self.known = sorted(G | set(I))
        self.unk = [j for j in range(self.nj) if j not in self.known]
        self.cons = []                                               # (pairs of joints at fixed distance)
        for k, l in enumerate(L):
            if k in (f["ground"], f["input"]): continue
            self.cons += list(itertools.combinations(l, 2))
        assert len(self.cons) == 2 * len(self.unk), (f["label"], len(self.cons), len(self.unk))
        P = L[f["pen"]]; self.pref = (P[0], P[1] if len(P) > 1 else self.piv)
        self.nparam = 2 * self.nj + 2 + 1                            # (joints, the pen's point, the sweep)
    def unpack(self, X):
        """X (n, nparam) -> joints (n, nj, 2), pen (n, 2), sweep (n,) radians"""
        n = X.shape[0]
        return X[:, :2 * self.nj].reshape(n, self.nj, 2), X[:, 2 * self.nj:2 * self.nj + 2], X[:, -1]
    def trace(self, X, sweep=None):
        """the members X over their sweeps: (joints (n, nsteps+1, nj, 2), pen (n, nsteps+1, 2), ok (n,))"""
        J0, pen0, sw = self.unpack(X)
        if sweep is not None: sw = np.full(len(X), sweep)
        n = len(X); J = J0.copy(); ok = np.ones(n, bool)
        D2 = np.stack([((J0[:, a] - J0[:, b]) ** 2).sum(-1) for a, b in self.cons], 1) if self.cons else np.zeros((n, 0))
        piv = J0[:, self.piv]
        rotj = [j for j in self.known if j not in set(self.f["links"][self.f["ground"]])]   # (the input's own joints, turning)
        rel = {j: J0[:, j] - piv for j in rotj}
        # the pen in its link's frame: from joint a, along a->b, and across it
        a, b = self.pref; u0 = J0[:, b] - J0[:, a]; L0 = np.hypot(*u0.T)[:, None]
        if np.any(L0 < 1e-9): pass
        e1 = u0 / np.maximum(L0, 1e-9); e2 = np.c_[-e1[:, 1], e1[:, 0]]
        d = pen0 - J0[:, a]; pl = np.c_[(d * e1).sum(1), (d * e2).sum(1)]
        Js = np.zeros((n, self.nsteps + 1, self.nj, 2)); Ps = np.zeros((n, self.nsteps + 1, 2))
        ui = np.array(self.unk); ci = np.array(self.cons) if self.cons else np.zeros((0, 2), int)
        col = {j: k for k, j in enumerate(self.unk)}
        for s in range(self.nsteps + 1):
            th = sw * s / self.nsteps; c, si = np.cos(th)[:, None], np.sin(th)[:, None]
            for j in rotj:
                r = rel[j]; J[:, j] = piv + np.c_[c[:, 0] * r[:, 0] - si[:, 0] * r[:, 1], si[:, 0] * r[:, 0] + c[:, 0] * r[:, 1]]
            if len(ui):
                for it in range(12):
                    dv = J[:, ci[:, 0]] - J[:, ci[:, 1]]                      # (n, ncons, 2)
                    R = (dv ** 2).sum(-1) - D2
                    if it > 0 and np.all(np.abs(R[ok]) < 1e-10): break
                    Jm = np.zeros((n, len(self.cons), 2 * len(ui)))
                    for k, (p, q) in enumerate(self.cons):
                        if p in col: Jm[:, k, 2 * col[p]:2 * col[p] + 2] = 2 * dv[:, k]
                        if q in col: Jm[:, k, 2 * col[q]:2 * col[q] + 2] = -2 * dv[:, k]
                    det_ok = np.abs(np.linalg.det(Jm)) > 1e-14
                    ok &= det_ok
                    Jm[~det_ok] = np.eye(2 * len(ui))
                    step = np.linalg.solve(Jm, R[..., None])[..., 0]
                    big = np.abs(step).max(1) > 0.5                           # (a jump: lost its branch, or locked)
                    ok &= ~big
                    step[big] = 0
                    J[:, ui] -= step.reshape(n, len(ui), 2)
                R = (((J[:, ci[:, 0]] - J[:, ci[:, 1]]) ** 2).sum(-1) - D2)
                ok &= np.abs(R).max(1) < 1e-8
            u = J[:, b] - J[:, a]; e1 = u / np.maximum(np.hypot(*u.T)[:, None], 1e-9); e2 = np.c_[-e1[:, 1], e1[:, 0]]
            Ps[:, s] = J[:, a] + pl[:, :1] * e1 + pl[:, 1:] * e2
            Js[:, s] = J
        return Js, Ps, ok

class Hoecken:
    """Hoecken's slider: joints O (the crank's pivot), A (the crank pin), C (the collar's pivot); the rod
    through A and C; the pen a point on the rod. Exact: no solving. Lost if A comes within GAP of C."""
    GAP = 0.05                                                       # (letter heights: the crank pin clear of the collar)
    def __init__(self, f, nsteps=60):
        self.f = f; self.nj = 3; self.nsteps = nsteps; self.nparam = 2 * 3 + 2 + 1
    def unpack(self, X):
        n = X.shape[0]
        return X[:, :6].reshape(n, 3, 2), X[:, 6:8], X[:, -1]
    def trace(self, X, sweep=None):
        J0, pen0, sw = self.unpack(X)
        if sweep is not None: sw = np.full(len(X), sweep)
        O, A0, C = J0[:, 0], J0[:, 1], J0[:, 2]
        r = A0 - O; u0 = C - A0; L0 = np.maximum(np.hypot(*u0.T), 1e-9)[:, None]; e1 = u0 / L0; e2 = np.c_[-e1[:, 1], e1[:, 0]]
        d = pen0 - A0; s_, t_ = (d * e1).sum(1)[:, None], (d * e2).sum(1)[:, None]
        th = sw[:, None] * np.arange(self.nsteps + 1)[None] / self.nsteps          # (n, steps+1)
        c, si = np.cos(th), np.sin(th)
        A = O[:, None] + np.stack([c * r[:, None, 0] - si * r[:, None, 1], si * r[:, None, 0] + c * r[:, None, 1]], -1)
        u = C[:, None] - A; L = np.hypot(u[..., 0], u[..., 1]); ok = (L > self.GAP).all(1)
        e1 = u / np.maximum(L, 1e-9)[..., None]; e2 = np.stack([-e1[..., 1], e1[..., 0]], -1)
        P = A + s_[:, None] * e1 + t_[:, None] * e2
        Js = np.stack([np.broadcast_to(O[:, None], A.shape), A, np.broadcast_to(C[:, None], A.shape)], 2)
        return Js, P, ok

def make(f, nsteps=60):
    """the family's tracer"""
    return Hoecken(f, nsteps) if f["chain"] == "Hoecken" else Family(f, nsteps)

if __name__ == "__main__":
    import sys, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    F = families()
    print(len(F), "families"); [print("  ", f["label"]) for f in F]
    rng = np.random.default_rng(1)
    cols = int(math.ceil(len(F) / 4)); fig, axs = plt.subplots(4, cols, figsize=(3 * cols, 12))
    for ax, f in zip(axs.flat, F):
        fam = make(f)
        for tries in range(4000):              # (a member that turns its whole sweep, for the picture)
            X = rng.uniform(-1, 1, (1, fam.nparam)); X[0, -1] = math.radians(150)
            if f["chain"] == "Hoecken":        # (Hoecken's: its line, a half turn: collar 1.605, pen 6.6 crank lengths)
                A = np.array([0.0, 1.0]); C = np.array([1.605, 0.0]); u = (C - A) / np.hypot(*(C - A))
                X = np.r_[0, 0, A, C, A + 6.6 * u, math.pi][None]
            Js, Ps, ok = fam.trace(X)
            if ok[0]: break
        J = Js[0, 0]; L = f["links"]
        if f["chain"] == "Hoecken":
            O, A, C = J; P0 = Ps[0, 0]
            ax.plot(*np.c_[O, A], "-o", color="tab:orange", lw=1.5, ms=3)
            far = A + (C - A) / np.hypot(*(C - A)) * max(np.hypot(*(C - A)), np.hypot(*(P0 - A))) * 1.05
            ax.plot(*np.c_[A, far], "-", color="tab:blue", lw=1.5); ax.plot(*P0, "o", color="tab:blue", ms=3)
            ax.plot(*C, "s", color="0.5", ms=7, mfc="none", mew=2); ax.plot(*O, "o", color="0.5", ms=5)
        for k, l in enumerate(L):
            pts = np.array([J[j] for j in l] + ([J[l[0]]] if len(l) == 3 else []))
            c = "0.5" if k == f["ground"] else ("tab:orange" if k == f["input"] else ("tab:blue" if k == f["pen"] else "k"))
            if len(l) == 1: continue
            ax.plot(pts[:, 0], pts[:, 1], "-o", color=c, lw=2.5 if k == f["ground"] else 1.5, ms=3)
        ax.plot(Ps[0, :, 0], Ps[0, :, 1], color="tab:red", lw=1); ax.plot(*Ps[0, 0], "o", color="tab:red", ms=4)
        ax.set_title(f["label"], fontsize=7); ax.set_aspect("equal"); ax.axis("off")
        if not ok[0]: ax.set_title(f["label"] + " (no member found)", fontsize=7)
    for ax in axs.flat[len(F):]: ax.axis("off")
    plt.tight_layout(); plt.savefig(sys.argv[1] if len(sys.argv) > 1 else "fig-families.png", dpi=90)
