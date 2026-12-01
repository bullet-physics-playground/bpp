"""cursive_pick.py -- for each cursive letter and each tolerance, the cheapest
cut through its tree of pieces (cursive_search.py): a node is drawn by its
own smallest linkage within the tolerance, or by its children. Cost: fewest
bars, then fewest pens. Every pen within MAXSPAN letter heights' reach and
MAXSPEED, as final2.py.

  tar xJf cur2.tar.xz; python3 cursive_pick.py    -> the table, and cursive.json
"""
import os, json, glob
from final2 import LEVELS, MAXSPAN, MAXSPEED
HERE = os.path.dirname(os.path.abspath(__file__))

def load(c):
    nodes = {}
    for line in open(os.path.join(HERE, "cur2", c + ".jsonl")):
        r = json.loads(line); nodes[r["id"]] = r
    return nodes

def kids(nodes, nid):
    pre = nid + "."; return sorted(k for k in nodes if k.startswith(pre) and "." not in k[len(pre):])

def best(nodes, nid, tol):
    """(bars, pens, [chosen]) or None"""
    own = [z for z in nodes[nid]["sizes"] if z["h"] <= tol and z["span"] <= MAXSPAN and z["speed"] <= MAXSPEED]
    out = None
    if own:
        z = min(own, key=lambda z: z["bars"]); out = (z["bars"], 1, [dict(id=nid, piece=nodes[nid]["piece"], **z)])
    ks = kids(nodes, nid)
    if ks:
        sub = [best(nodes, k, tol) for k in ks]
        if all(sub):
            s = (sum(q[0] for q in sub), sum(q[1] for q in sub), [p for q in sub for p in q[2]])
            if out is None or s[:2] < out[:2]: out = s
    return out

def pick(c, tol):
    nodes = load(c); roots = sorted(k for k in nodes if "." not in k)
    sub = [best(nodes, r, tol) for r in roots]
    if not all(sub): return None
    return (sum(q[0] for q in sub), sum(q[1] for q in sub), [p for q in sub for p in q[2]])

def worst(c):
    """the best the tree reaches: its smallest tolerance with a cut (as a fraction)"""
    nodes = load(c)
    def w(nid):
        own = min([z["h"] for z in nodes[nid]["sizes"] if z["span"] <= MAXSPAN and z["speed"] <= MAXSPEED] or [9])
        ks = kids(nodes, nid)
        return min(own, max(w(k) for k in ks)) if ks else own
    return max(w(r) for r in nodes if "." not in r)

if __name__ == "__main__":
    out = {}; tot = {n: [0, 0, 0] for n, _ in LEVELS}
    letters = sorted(os.path.basename(f)[:-6] for f in glob.glob(os.path.join(HERE, "cur2", "*.jsonl")))
    print("| letter | " + " | ".join(n for n, _ in LEVELS) + " | best reached |")
    print("|---|" + "---|" * (len(LEVELS) + 1))
    for c in letters:
        out[c] = {}; row = []
        for name, tol in LEVELS:
            b = pick(c, tol)
            out[c][name] = b[2] if b else None
            row.append(f"{b[1]} pens, {b[0]} bars" if b else "--")
            if b: tot[name][0] += b[1]; tot[name][1] += b[0]; tot[name][2] += 1
        print(f"| {c} | " + " | ".join(row) + f" | {100 * worst(c):.1f}% |")
    print("| all | " + " | ".join(f"{t[2]} letters: {t[0]} pens, {t[1]} bars" for t in tot.values()) + " | |")
    json.dump(out, open(os.path.join(HERE, "cursive.json"), "w"))
