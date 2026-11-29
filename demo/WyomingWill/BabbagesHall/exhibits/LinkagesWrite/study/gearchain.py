"""gearchain.py -- turning arms on gears: a curve sum c_k e^(ik th), its arms
in order of frequency (k = -n..-1, 1..n), each arm carrying the gear train
that turns the next.

On arm j (from joint J(j-1) to J(j)): gear A at J(j-1), fixed to the arm
behind (the ground, for the first); gear B at J(j), fixed to the arm ahead;
idlers between. Turning the arm behind by d relative to arm j turns B by
-(R_A/R_B) d per mesh pair... in all: B, relative to arm j, turns
(-1)^m (R_A/R_B) times A's relative turn, m the number of meshes. Arm j
turns (k_j - k_(j-1)) th relative to the arm behind; the arm ahead must turn
(k_(j+1) - k_j) th relative to arm j: so
    (-1)^(m+1) R_A / R_B = (k_(j+1) - k_j) / (k_j - k_(j-1)).
In frequency order that ratio is 1 (three meshes: two idlers), except on
the first arm (-1/n: one idler, B n times A) and either side of k = 0 (2
and 1/2, two idlers).

  python3 gearchain.py daisy 12     -> gears-daisy-12.lua (for gear-play.lua) and fig-gears-daisy.png
"""
import sys, json, math, numpy as np
def design(coeffs, c0, n):
    ks = [k for k in range(-n, n + 1) if k != 0]
    arms = []
    for j, k in enumerate(ks):
        c = coeffs[k]; L = abs(c)
        kprev = 0 if j == 0 else ks[j - 1]
        knext = ks[j + 1] if j + 1 < len(ks) else None
        g = {"k": k, "c": [c.real, c.imag], "L": L}
        if knext is not None:
            ratio = (knext - k) / (k - kprev)              # = (-1)^(m+1) R_A/R_B
            m = 3 if ratio > 0 else 2                      # (three meshes for a positive ratio, two for a negative)
            q = abs(ratio)                                 # R_A / R_B
            # sizes: A and B take 55% of the arm, the idlers the rest
            RB = 0.55 * L / (1 + q); RA = q * RB
            nid = m - 1; ri = (L - RA - RB) / (2 * nid)
            g.update(RA=RA, RB=RB, idlers=[ri] * nid, ratio=ratio, meshes=m)
        arms.append(g)
    return {"c0": [c0.real, c0.imag], "arms": arms, "n": n}
def angles(D, th):
    """every arm's angle, every gear's (centre, radius, angle) at crank angle th"""
    O = complex(*D["c0"]); J = O; out = []; prev_ang = 0.0
    arm_ang = [a["k"] * th + math.atan2(a["c"][1], a["c"][0]) for a in D["arms"]]
    joints = [O]
    for a, ang in zip(D["arms"], arm_ang):
        J = J + a["L"] * complex(math.cos(ang), math.sin(ang)); joints.append(J)
    gears = []
    for j, a in enumerate(D["arms"]):
        if "RA" not in a: continue
        ang = arm_ang[j]; behind = arm_ang[j - 1] if j > 0 else 0.0; ahead = arm_ang[j + 1]
        u = complex(math.cos(ang), math.sin(ang)); p0 = joints[j]
        relA = behind - ang
        gears.append((p0, a["RA"], behind, "A", j))
        pos = a["RA"]; rel = relA; rprev = a["RA"]
        for r in a["idlers"]:
            pos += r; rel = -rel * rprev / r
            gears.append((p0 + pos * u, r, rel + ang, "idler", j)); pos += r; rprev = r
        gears.append((p0 + a["L"] * u, a["RB"], ahead, "B", j))
        # (check: B's turn from the train equals the arm ahead's)
    return joints, arm_ang, gears
def to_lua(D, path, target, title, height=1.0):
    L = ["-- made by gearchain.py: do not edit", "return {", f'  title = "{title}", height = {height!r}, c0 = {{{D["c0"][0]!r}, {D["c0"][1]!r}}},', "  arms = {"]
    for a in D["arms"]:
        g = "" if "RA" not in a else ", RA = %.6f, RB = %.6f, idlers = { %s }, meshes = %d" % (a["RA"], a["RB"], ", ".join("%.6f" % r for r in a["idlers"]), a["meshes"])
        L.append("    { k = %d, L = %.6f, ph = %.8f%s }," % (a["k"], a["L"], math.atan2(a["c"][1], a["c"][0]), g))
    L.append("  },")
    L.append("  target = { %s }," % ", ".join("{%.5f, %.5f}" % (x, y) for x, y in target))
    L.append("}")
    open(path, "w").write("\n".join(L) + "\n")
def gear_poly(c, r, ang, teeth=None):
    t = teeth or max(8, int(r / 0.004)) ; t = min(t, 60)
    a = np.linspace(0, 2 * np.pi, 4 * t + 1) + ang
    rr = r * (1 + 0.08 * np.where((np.arange(4 * t + 1) // 2) % 2 == 0, 1, -1))
    return c.real + rr * np.cos(a), c.imag + rr * np.sin(a)
if __name__ == "__main__":
    import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
    from common import daisy_curve, bill_curve, hausdorff, height
    which = sys.argv[1] if len(sys.argv) > 1 else "daisy"; n = int(sys.argv[2]) if len(sys.argv) > 2 else 12
    F = json.load(open(f"{which}fit.json"))[str(n)]
    coeffs = {int(k): complex(*v) for k, v in F["c"].items() if int(k) != 0}; c0 = complex(*F["c"]["0"])
    D = design(coeffs, c0, n)
    # check the gears: B's turn from each train against the arm ahead's, at two angles
    worst = 0
    for th in (0.3, 1.7):
        jo, aa, gs = angles(D, th)
        for j, a in enumerate(D["arms"][:-1]):
            relA = (aa[j - 1] if j > 0 else 0) - aa[j]; relB = (-1) ** a["meshes"] * a["RA"] / a["RB"] * relA
            # the arm ahead's relative turn must be the same function of th: compare rates by differences
        jo2, aa2, _ = angles(D, th + 1e-3)
        for j, a in enumerate(D["arms"][:-1]):
            dA = ((aa2[j - 1] - aa2[j]) - (aa[j - 1] - aa[j])) if j > 0 else -(aa2[j] - aa[j])
            dB = (aa2[j + 1] - aa2[j]) - (aa[j + 1] - aa[j])
            worst = max(worst, abs(dB - (-1) ** a["meshes"] * a["RA"] / a["RB"] * dA))
    print(f"{which}, k = -{n}..{n}: {len(D['arms'])} arms, {sum(2 + len(a.get('idlers', [])) for a in D['arms'] if 'RA' in a)} gears; the trains' turns against the arms': {worst:.1e}")
    P = (daisy_curve if which == "daisy" else bill_curve)(2048)
    tr = np.array([angles(D, th)[0][-1] for th in np.linspace(0, 2 * np.pi, 1024, endpoint=False)])
    print("the pen's curve %.1f%% off" % (100 * hausdorff(np.c_[tr.real, tr.imag], P) / height(P)))
    json.dump(D, open(f"gears-{which}-{n}.json", "w"))
    to_lua(D, f"gears-{which}-{n}.lua", P[::8], f"{which}, {len(D['arms'])} arms on gears")
    fig = plt.figure(figsize=(16, 8.5))
    ax = fig.add_axes([0.0, 0.0, 0.62, 0.95]); bx = fig.add_axes([0.63, 0.08, 0.36, 0.8])
    th = 0.9; jo, aa, gs = angles(D, th)
    jbest = max((j for j, a in enumerate(D["arms"]) if a.get("ratio") == 1.0), key=lambda j: D["arms"][j]["L"])
    for axx in (ax, bx):
        close = axx is bx
        if not close: axx.plot(P[:, 0], P[:, 1], color="#dcdcdc", lw=5, zorder=0); axx.plot(tr.real, tr.imag, color="#c0392b", lw=1.1, zorder=1)
        for i, (p, q) in enumerate(zip(jo[:-1], jo[1:])):
            if close and abs(i - jbest) > 1: continue
            axx.plot([p.real, q.real], [p.imag, q.imag], color="#2b2b2b", lw=1.6 if not close else 3, zorder=2)
            if close: axx.text((p.real + q.real) / 2, (p.imag + q.imag) / 2, {jbest - 1: "  arm behind", jbest: "", jbest + 1: "  arm ahead"}[i], fontsize=10)
        for (c, r, ang, kind, j) in gs:
            if close and j != jbest: continue
            if close: axx.text(c.real, c.imag - 1.15 * r, {"A": "A (on the arm behind)", "B": "B (on the arm ahead)", "idler": "idler"}[kind], ha="center", va="top", fontsize=9)
            x, y = gear_poly(c, r, ang); col = {"A": "#b8860b", "B": "#cd853f", "idler": "#8fa3b8"}[kind]
            axx.fill(x, y, color=col, alpha=0.55, zorder=3); axx.plot(x, y, color="#5a4a2a", lw=0.4, zorder=4)
            axx.plot([c.real, c.real + r * 0.9 * math.cos(ang)], [c.imag, c.imag + r * 0.9 * math.sin(ang)], color="#3a2a1a", lw=0.5, zorder=5)
        for i, p in enumerate(jo[:-1]):
            if close and abs(i - jbest) > 2: continue
            axx.plot(p.real, p.imag, "o", ms=2.5 if not close else 7, mfc="white", mec="black", mew=0.5 if not close else 1, zorder=6)
        axx.plot(jo[-1].real, jo[-1].imag, "o", color="#c0392b", ms=5, zorder=7)
        axx.set_aspect("equal"); axx.axis("off")
    ax.set_title(f"Daisy on gears: {len(D['arms'])} arms (k = -{n}..{n}), each carrying the gears that turn the next", fontsize=11)
    # the close-up: the longest arm with a plain train (two idlers, ratio 1)
    p, q = jo[jbest], jo[jbest + 1]; cx, cy = (p.real + q.real) / 2, (p.imag + q.imag) / 2; span = 0.75 * abs(q - p)
    bx.set_xlim(cx - span, cx + span); bx.set_ylim(cy - span, cy + span)
    a = D["arms"][jbest]
    bx.set_title(f"one arm (k = {a['k']}), close up: dark gold, gear A, fixed to the arm behind;\nlight, gear B, fixed to the arm ahead; grey, two idlers; white rings, the pins", fontsize=10)
    fig.savefig(f"fig-gears-{which}.png", dpi=90)
