"""stacking_turns.py -- the exhibit's linkages taking turns (HANDOFF item 5):
one linkage on the board at a time, so each is stacked alone, against
nothing but itself. Every pen straight (one rod from its link down to the
paper): no feet, no arms, no bent links, and no phases (there is nothing to
keep apart in time). stacking2.Letter with one linkage and ncand=0.

Each crank turns only as far as its pen needs (William): from where the
pen starts its stroke to where it ends, not a whole turn out and back.
The part a pen must draw is its strokes less what the letter's earlier
linkages have drawn already (B's two bowls both draw the middle bar; the
second leaves it out). Its range: the shortest run of the turn's samples
whose path covers that part as closely as the whole turn does (within
SLACK more). Collisions are counted over that range only. And a post
stands on the floor where it can; it hangs from the frame overhead only if
the floor would collide.

  python3 stacking_turns.py      -> stacking_turns.json: for every letter
                                    and setting, each linkage's range,
                                    layers, posts' sides and collisions
"""
import os, json, numpy as np
import stacking2 as S2
HERE = os.path.dirname(os.path.abspath(__file__))
W, R = 0.04, 0.015                  # (as stacking2's and built.lua's: a bar's width, a pin's radius, in letter heights)
MARGIN = 0.001                      # (and room to spare: bpp's joints give a few tenths of a mm, so a near miss in the search can touch there)
OVER = 0.01                         # (a stroke's point this close to an earlier linkage's stroke is drawn already)
SLACK = 0.002                       # (the range may cover its part this much less closely than the whole turn)
STEP = 0.005                        # (the strokes' probe points, this far apart)
NT = S2.NT

def segdist(P, A, B):
    """distances from points P (n,2) to segments A-B (m,2): (n, m)"""
    d = B - A; L2 = (d * d).sum(1); L2 = np.where(L2 > 0, L2, 1)
    t = np.clip(((P[:, None, :] - A[None]) * d[None]).sum(-1) / L2[None], 0, 1)
    q = A[None] + t[..., None] * d[None]
    return np.hypot(*(P[:, None, :] - q).transpose(2, 0, 1))

def probe(strokes):
    out = []
    for s in strokes:
        s = np.array(s, float)
        for a, b in zip(s[:-1], s[1:]):
            n = max(1, int(np.hypot(*(b - a)) / STEP)); out += [a + (b - a) * k / n for k in range(n)]
        out.append(s[-1])
    return np.array(out)

def segs(strokes):
    A, B = [], []
    for s in strokes:
        s = np.array(s, float); A += list(s[:-1]); B += list(s[1:])
    return np.array(A), np.array(B)

def turn_range(z, earlier):
    """(start sample, samples turned, the part to draw, its cover by the whole turn, by the range)"""
    pts, bd, vert, pb, pp, frame = S2.linkage(z)
    P = np.array(pts[pp])
    need = probe(z["strokes"])
    if earlier:
        A, B = segs(earlier); need = need[segdist(need, A, B).min(1) > OVER]
    if len(need) == 0: return 0, 0, need, 0.0, 0.0
    Dm = segdist(need, P, np.roll(P, -1, axis=0))           # (need, NT): to the path's segment from sample s to s+1
    full = Dm.min(1).max()
    for L in range(1, NT + 1):
        best = None
        for a in range(NT):
            cov = Dm[:, [(a + k) % NT for k in range(L)]].min(1).max()
            if cov <= full + SLACK and (best is None or cov < best[1]): best = (a, cov)
        if best: return best[0], L, need, float(full), float(best[1])
    return 0, NT, need, float(full), float(full)

WIN = None
_linkage = S2.linkage
def windowed(z):
    """S2.linkage with its samples only those of the range (repeated to NT, so stacking2's tables keep their size)"""
    pts, bd, vert, pb, pp, frame = _linkage(z)
    if WIN is None: return pts, bd, vert, pb, pp, frame
    a, L = WIN; idx = [(a + k % (L + 1)) % NT for k in range(NT)]
    return {k: np.asarray(v)[idx] for k, v in pts.items()}, bd, vert, pb, pp, frame
S2.linkage = windowed

def floor_first(S, st):
    """each post that hangs from the frame stands on the floor instead, if that adds no collision"""
    lay, foot, up, cand, ph = st; n = S.cost(st)
    for e in sorted(up):
        if up[e]:
            up[e] = 0
            if S.cost((lay, foot, up, cand, ph)) > n: up[e] = 1
    return (lay, foot, up, cand, ph)

if __name__ == "__main__":
    global_ = globals()
    out = {}; tot = [0, 0, 0, 0, 0.0]
    for c in sorted(S2.A):
        out[c] = []
        for L_ in S2.LEVELS:
            row = []; earlier = []
            for z in S2.A[c][L_]:
                a, L, need, full, cov = turn_range(z, earlier)
                earlier += z["strokes"]
                if L == 0:
                    row.append(dict(skip=True, collisions=0, start=0, sweep=0, need=[])); continue
                global_["WIN"] = (a, L)
                S = S2.Letter([z], W, R + MARGIN, ncand=0); best = S.solve()
                st = floor_first(S, best[1])
                n, bad = S.cost(st, detail=True)
                global_["WIN"] = None
                lay, foot, up, cand, ph = st
                row.append(dict(collisions=n, bad=bad, links=len(S.bodies), start=a, sweep=L, full=full, cover=cov,
                                need=[[round(float(q[0]), 4), round(float(q[1]), 4)] for q in need[::2]],
                                layers={S.bodies[k][1]: int(lay[k]) for k in range(len(S.bodies))},
                                up={S.bodies[S.verts[e][3][0]][1]: int(u) for e, u in up.items()}))
                tot[0] += 1; tot[1] += (n > 0); tot[2] += sum(up.values()); tot[3] += len(up); tot[4] += L / NT
            out[c].append(row)
        print(c, "  ".join(f"{L_}: " + " ".join(f"{r['collisions']}c/{360 * r['sweep'] // NT}deg" for r in row) for L_, row in zip(S2.LEVELS, out[c])), flush=True)
    print(f"{tot[0]} linkages, {tot[1]} with a collision of their own; {tot[2]} of {tot[3]} posts hang from the frame; "
          f"the cranks turn {100 * tot[4] / tot[0]:.0f}% of a turn on average")
    json.dump(out, open(os.path.join(HERE, "stacking_turns.json"), "w"), indent=0)
