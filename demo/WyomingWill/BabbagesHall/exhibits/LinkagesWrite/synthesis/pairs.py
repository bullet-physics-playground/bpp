"""pairs.py -- the two levels side by side for all 26 letters, from judge-picks.json
(the linkages judge.py picked, traced): fig-pairs.png.   python3 pairs.py"""
import json, numpy as np, pieces as PC, frontier as FR, letters as LT
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
P = json.load(open("judge-picks.json")); EX = {}
def ink(sp):
    if sp["kind"] == "exhibit":
        c, lv, i = sp["letter"], sp["level"], sp["index"]
        d = EX.setdefault(c, FR.exhibit(c))[lv]
        path = [p for p in d["pens"] if p[3]["index"] == i][0][1]
        return PC.move_pts(path, sp)
    f, x = PC.member(sp); return PC.trace(f, x, 480)[1]
def fam(n):
    for k, v in (("Hoecken", "Hoecken"), ("four-bar", "4-bar"), ("Stephenson", "6-bar"), ("Watt", "6-bar"), ("arm", "arm")):
        if k in n: return v
    return n
def kind(sp):
    if sp["kind"] == "line": return "Hoecken line"
    if sp["kind"] == "watt": return "Watt's line"
    if sp["kind"] == "arc": return "arm"
    if sp["kind"] == "exhibit": return "exhibit linkage"
    return fam(sp["family"]) + (" (turned)" if sp.get("turned") else " (mirrored)" if sp.get("mirror_x") is not None or sp.get("mirror_y") is not None else "")
def label(p):
    from collections import Counter
    k = Counter(kind(s) for s in p["specs"])
    return "\n".join(f"{n} x {w}" if n > 1 else w for w, n in k.items())
letters = sorted(P); cols = 4; rows = -(-len(letters) // cols)
fig, axs = plt.subplots(rows, 2 * cols, figsize=(6.2 * cols, 5.4 * rows))
for ax in axs.flat: ax.axis("off")
for n, c in enumerate(letters):
    r, k = divmod(n, cols)
    for j, key in enumerate(("fewest", "exact")):
        ax = axs[r, 2 * k + j]; p = P[c][key]
        for st in LT.LETTERS[c]: S = np.array(st); ax.plot(S[:, 0], S[:, 1], color="0.85", lw=6)
        for q, sp in enumerate(p["specs"]):
            Q = ink(sp); ax.plot(Q[:, 0], Q[:, 1], lw=1.8, color=plt.cm.tab10(q % 10))
        nl = len(p["specs"])
        ax.set_title(f"{c}{j + 1}: {nl} linkage{'s' if nl > 1 else ''}, {p['parts']} parts\n{label(p)}", fontsize=16, loc="left")
        ax.set_aspect("equal"); ax.set_xlim(-0.1, 1.0); ax.set_ylim(-0.15, 1.12)
plt.tight_layout(); plt.savefig("fig-pairs.png", dpi=55)
print("wrote fig-pairs.png")
