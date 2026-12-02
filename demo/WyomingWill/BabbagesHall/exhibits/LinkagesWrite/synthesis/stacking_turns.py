"""stacking_turns.py -- the exhibit's linkages taking turns (HANDOFF item 5):
one linkage on the board at a time, so each is stacked alone, against
nothing but itself. Every pen straight (one rod from its link down to the
paper): no feet, no arms, no bent links, and no phases (there is nothing to
keep apart in time). stacking2.Letter with one linkage and ncand=0.

  python3 stacking_turns.py      -> stacking_turns.json: for every letter
                                    and setting, each linkage's layers,
                                    posts' sides and collisions
"""
import os, json
import stacking2 as S2
HERE = os.path.dirname(os.path.abspath(__file__))
W, R = 0.04, 0.015                  # (as stacking2's and built.lua's: a bar's width, a pin's radius, in letter heights)

if __name__ == "__main__":
    out = {}; tot = [0, 0]
    for c in sorted(S2.A):
        out[c] = []
        for L in S2.LEVELS:
            row = []
            for z in S2.A[c][L]:
                S = S2.Letter([z], W, R, ncand=0); best = S.solve()
                n, bad = S.cost(best[1], detail=True)
                lay, foot, up, cand, ph = best[1]
                row.append(dict(collisions=n, bad=bad, links=len(S.bodies),
                                layers={S.bodies[k][1]: int(lay[k]) for k in range(len(S.bodies))},
                                up={S.bodies[S.verts[e][3][0]][1]: int(u) for e, u in up.items()}))
                tot[0] += 1; tot[1] += (n > 0)
            out[c].append(row)
        print(c, "  ".join(f"{L}: {[r['collisions'] for r in row]}" for L, row in zip(S2.LEVELS, out[c])), flush=True)
    print(f"{tot[0]} linkages, {tot[1]} with a collision of their own")
    json.dump(out, open(os.path.join(HERE, "stacking_turns.json"), "w"), indent=0)
