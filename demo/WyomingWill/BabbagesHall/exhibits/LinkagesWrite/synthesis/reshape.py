"""reshape.py -- links needn't be straight (William): a link may take any
shape, so long as its pins stay where they are. In the link's own frame
its pins stand still, and every vertical thing passing its layer (a shaft,
a post, a pen's drop, a pin) traces a closed curve over a turn. If a path
joins the link's pins clear of every such curve (by half a bar and a pin's
radius), the link can take that path's shape and miss them all.

For each letter and setting, built as stacking2.py found best (bent pens,
phases, layers): which links collide as straight bars, and whether each
can be reshaped. Writes reshape.json (each reshaped link's path, in its
frame: its first pin at 0, its second along +x).
  python3 reshape.py [letters] [--level 0|1|2]"""
import os, sys, json, math, numpy as np
from collections import deque
from scipy import ndimage
import stacking2 as S2
HERE = os.path.dirname(os.path.abspath(__file__))
W, R = 0.04, 0.015; CLR = W / 2 + R; CELL = 0.006
CANDS = [(0.0, 0.0)] + [(r * math.cos(a), r * math.sin(a)) for r in (0.25, 0.5, 0.8) for a in np.linspace(0, 2 * math.pi, 12, endpoint=False)]
def letter_parts(pens, st):
    """the built letter: links (traj of pins, layer), verticals (traj, span, own links), feet"""
    lay, feet, cand, ph = st["layers"], st["feet"], st["cand"], st["phase"]; up = {int(k): v for k, v in st["up"].items()}
    links, verts = [], []; e = 0; K = len(lay); J = len(feet)
    for li, z in enumerate(pens):
        pts, bodies, vert, pb, pp, frame = S2.linkage(z)
        sh = ph[li] * S2.STEP
        T = {k: np.roll(v, -sh, axis=0) for k, v in pts.items()}        # (at global time g: its sample g + phase)
        idx = {}
        for name, ix in bodies.items():
            idx[name] = len(links); links.append(dict(li=li, name=name, pins=[T[i] for i in ix], layer=J + lay[len(links)]))
        for kind, p_, own in vert:
            o = [idx[x] for x in own]; ol = [links[x]["layer"] for x in o]
            if kind == "pin": span = (min(ol), max(ol))
            elif kind == "shaft" or not up.get(e): span = (0, ol[0])
            else: span = (ol[0], J + K + 1)
            verts.append(dict(kind=kind, traj=T[p_], span=span, own=o, li=li)); e += 1
        j = li
        f0, f1 = T[frame[0]], T[frame[1]]; ux = (f1 - f0) / np.linalg.norm(f1 - f0, axis=1)[:, None]; uy = np.c_[-ux[:, 1], ux[:, 0]]
        dx, dy = CANDS[cand[j]]; Q = T[pp] + dx * ux + dy * uy
        verts.append(dict(kind="drop", traj=Q, span=(feet[j], links[idx[pb]]["layer"]), own=[idx[pb]], li=li))
        add_arm(links[idx[pb]], bodies[pb].index(pp), Q, cand[j])
        e += len(CANDS) + 1
    return links, verts
def add_arm(L, iP, Q, cand):
    """the pen's arm: its link reaches out from the pen's point (pin iP) to the drop at Q, in its own layer"""
    if cand == 0: return
    L["pins"].append(Q); L.setdefault("arms", []).append((iP, len(L["pins"]) - 1))
def frame_of(link):
    a, b = link["pins"][0], link["pins"][1]; ux = (b - a) / np.linalg.norm(b - a, axis=1)[:, None]; uy = np.c_[-ux[:, 1], ux[:, 0]]
    return a, ux, uy
def to_local(P, fr):
    a, ux, uy = fr; d = P - a; return np.c_[(d * ux).sum(1), (d * uy).sum(1)]
def seg_hits(P, A_, B_):
    d = B_ - A_; L2 = max((d * d).sum(), 1e-12); t = np.clip(((P - A_) @ d) / L2, 0, 1)
    return np.hypot(*(A_ + t[:, None] * d - P).T)
def mst(local_pins):
    n = len(local_pins); inn = [0]; out = list(range(1, n)); E = []
    while out:
        a, b = min(((a, b) for a in inn for b in out), key=lambda e: np.hypot(*(local_pins[e[0]] - local_pins[e[1]])))
        E.append((a, b)); inn.append(b); out.remove(b)
    return E
def check_link(k, links, verts):
    """('straight', None) if its straight bars miss everything; ('shaped', paths) if a shape does; ('no', None)"""
    L = links[k]; fr = frame_of(L); pins = [to_local(p, fr)[0] for p in L["pins"]]
    obs = [to_local(v["traj"], fr) for v in verts if k not in v["own"] and v["span"][0] < L["layer"] < v["span"][1]]
    if not obs: return "straight", None, 0
    arms = L.get("arms", []); ends = {q for p_, q in arms}
    keep = [i for i in range(len(pins)) if i not in ends]
    E = [(keep[a], keep[b]) for a, b in mst([pins[i] for i in keep])] + arms     # (straight: its bars, and each arm from the pen's point)
    def dense(tr):
        trc = np.vstack([tr, tr[:1]]); out = [trc[0]]
        for a, b in zip(trc[:-1], trc[1:]):
            n = max(1, int(np.ceil(np.hypot(*(b - a)) / (CELL / 2)))); out += [a + (b - a) * t for t in np.linspace(0, 1, n + 1)[1:]]
        return np.array(out)
    D = np.vstack([dense(o) for o in obs])
    if all(min(seg_hits(D, pins[a], pins[b]).min() for _ in [0]) >= CLR for a, b in E): return "straight", None, len(obs)
    # a grid around the pins; blocked: within CLR of a trace
    P = np.array(pins); lo = P.min(0) - 0.8; hi = P.max(0) + 0.8
    nx, ny = int((hi[0] - lo[0]) / CELL) + 1, int((hi[1] - lo[1]) / CELL) + 1
    occ = np.ones((nx, ny), bool)
    ij = ((D - lo) / CELL).astype(int); ok = (ij[:, 0] >= 0) & (ij[:, 0] < nx) & (ij[:, 1] >= 0) & (ij[:, 1] < ny)
    occ[ij[ok, 0], ij[ok, 1]] = False
    free = ndimage.distance_transform_edt(occ) * CELL >= CLR
    cells = [tuple(((p - lo) / CELL).astype(int)) for p in pins]
    if not all(free[c] for c in cells): return "no", None, len(obs)
    lab, _ = ndimage.label(free)
    if len({lab[c] for c in cells}) > 1: return "no", None, len(obs)
    # shortest paths from the first pin (BFS, 8-neighbours), to each other pin
    prev = -np.ones((nx, ny, 2), int); q = deque([cells[0]]); seen = np.zeros((nx, ny), bool); seen[cells[0]] = True
    while q:
        x, y = q.popleft()
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                u, v = x + dx, y + dy
                if 0 <= u < nx and 0 <= v < ny and free[u, v] and not seen[u, v]:
                    seen[u, v] = True; prev[u, v] = (x, y); q.append((u, v))
    paths = []
    for c in cells[1:]:
        path = [c]
        while path[-1] != cells[0]: path.append(tuple(prev[path[-1]]))
        poly = np.array(path[::-1]) * CELL + lo
        poly[0], poly[-1] = pins[0], pins[cells.index(c)]
        paths.append(rdp(poly, CELL).tolist())
    return "shaped", paths, len(obs)
def rdp(P, eps):
    if len(P) < 3: return P
    a, b = P[0], P[-1]; d = seg_hits(P, a, b); i = int(np.argmax(d))
    if d[i] > eps: return np.vstack([rdp(P[:i + 1], eps)[:-1], rdp(P[i:], eps)])
    return np.array([a, b])
if __name__ == "__main__":
    args = sys.argv[1:]; lev = int(args[args.index("--level") + 1]) if "--level" in args else None
    letters = [a for a in args if len(a) == 1 and a.isalpha()] or sorted(S2.A)
    out = {}
    for c in letters:
        out[c] = {}
        for li, Lv in enumerate(S2.LEVELS):
            if lev is not None and li != lev: continue
            st = json.load(open(os.path.join(HERE, f"stacking2-ABCDEFGHIJKLMNOPQRSTUVWXYZ-{li}.json")))[c][0]["state"]
            links, verts = letter_parts(S2.A[c][Lv], st)
            res = {}
            for k in range(len(links)):
                kind, paths, nob = check_link(k, links, verts)
                if kind != "straight": res[f"{links[k]['li']}:{links[k]['name']}"] = dict(kind=kind, paths=paths)
            out[c][Lv] = res
            print(c, Lv, ", ".join(f"{n} {r['kind']}" for n, r in res.items()) or "all straight", flush=True)
    fn = "reshape.json" if lev is None and len(letters) == 26 else f"reshape-{''.join(letters)}.json"
    json.dump(out, open(os.path.join(HERE, fn), "w"))
