"""curfit.py -- the cursive letters through the alphabet of linkages, step 2:
every piece of every letter's tree fitted with the families (William,
2026-12-03: "a similar analysis of cursive").

The pieces are the old search's tree (cursive_search.py, cur2.tar.xz): each
letter's strokes, their pieces between cusps, and halvings of those, 274 in
all. Each is fitted as fitfam.py fits a capital's stroke, with its rules: the
pen one way over its piece, its crank at least half a turn, its path at most
1.15 times the piece's, reach 2.5 letter heights (the l's height), pin speed
20 crank lengths a radian, transmission 25 degrees, the pen's speed even (no
burst over 3 times its usual), Hoecken's pen clear of its collar.

Families: the screening set, Hoecken's slider, the four-bar (pen on the
coupler) and the arm, on every piece (100 generations and a polish); then
the three six-bars that did best on the capitals' curves, only where one
could change a most exact pick (SIX=1, after curjudge.py has run once): a
piece above the floor (0.6%) and the nodes above it, and any node above two
or more picked pieces.

  tar xJf cur2.tar.xz; python3 curfit.py [a b ...]        -> curfit/<c>.jsonl, a line a piece and family
  SIX=1 python3 curfit.py                                  -> the six-bars, where curjudge-picks.json says; then curjudge.py again
  JOBS=2 (default): pieces fitted two at a time
"""
import os, sys, json, glob, time, numpy as np
from multiprocessing import Pool
import fitfam as FF, families as FM

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "curfit")
F = FM.families()
SCREEN = [0, 1, 34]                                   # (the arm; the four-bar, pen on the coupler; Hoecken's slider)
SIXES = ["Watt I: driven binary, pen on binary (1)", "Watt I: driven binary, pen on binary (2)",
         "Stephenson I: driven ternary, pen on binary (2)"]     # (the six-bars with the least median error over the capitals' eleven curves, famfit/; the last the one the capitals' exact D, O, Q use)
GENS = int(os.environ.get("GENS", "100"))
SPACING = 0.02                                        # (each piece resampled every 0.02 of the l's height for the fit: a chord strays < 0.0001 from these smooth pieces)


def load(c):
    nodes = {}
    for line in open(os.path.join(HERE, "cur2", c + ".jsonl")):
        r = json.loads(line); nodes[r["id"]] = r
    return nodes


def resample(piece):
    P = np.array(piece, float); s = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
    n = int(min(120, max(12, s[-1] / SPACING + 1))); q = np.linspace(0, s[-1], n)
    return np.c_[np.interp(q, s, P[:, 0]), np.interp(q, s, P[:, 1])].tolist()


def job(args):
    c, nid, piece, label = args
    name = f"cursive {c} {nid}"
    FF.SHAPES[name] = resample(piece)
    f = [g for g in F if g["label"] == label][0]
    r = FF.fit(FM.make(f, FF.NSTEPS), FF.Shape(name), gens=GENS)
    r.update(letter=c, id=nid); del FF.SHAPES[name]
    return r


def todo(letters, labels_for):
    os.makedirs(OUT, exist_ok=True); out = []
    for c in letters:
        fn = os.path.join(OUT, c + ".jsonl")
        done = {(r["id"], r["family"]) for r in map(json.loads, open(fn))} if os.path.exists(fn) else set()
        for nid, r in load(c).items():
            for lab in labels_for(c, nid):
                if (nid, lab) not in done: out.append((c, nid, r["piece"], lab))
    return out


if __name__ == "__main__":
    letters = sys.argv[1:] or sorted(os.path.basename(f)[:-6] for f in glob.glob(os.path.join(HERE, "cur2", "*.jsonl")))
    if os.environ.get("SIX"):
        # (only where a six-bar could change a most exact pick: a piece above the floor (0.6%) and the nodes above it,
        # and any node above two or more picked pieces, where one six-bar (5 parts) could take two linkages' (6))
        picks = json.load(open(os.path.join(HERE, "curjudge-picks.json")))
        want = {}
        anc = lambda i: [".".join(i.split(".")[:k]) for k in range(1, len(i.split(".")))]
        for c in letters:
            specs = (picks.get(c, {}).get("exact") or {}).get("specs", []); ids = [sp["id"] for sp in specs]; w = want.setdefault(c, set())
            for i in ids: w.update(a for a in anc(i) if sum(j.startswith(a + ".") for j in ids) >= 2)
            for sp in specs:
                if sp["h"] > 0.006: w.add(sp["id"]); w.update(anc(sp["id"]))
        jobs = todo(letters, lambda c, nid: SIXES if nid in want.get(c, ()) else [])
    else:
        jobs = todo(letters, lambda c, nid: [F[i]["label"] for i in SCREEN])
    print(f"{len(jobs)} fits", flush=True); t0 = time.time()
    with Pool(int(os.environ.get("JOBS", "2"))) as pool:
        for k, r in enumerate(pool.imap_unordered(job, jobs)):
            open(os.path.join(OUT, r["letter"] + ".jsonl"), "a").write(json.dumps(r) + "\n")
            print(f"[{k + 1}/{len(jobs)} {time.time() - t0:.0f} s] {r['letter']} {r['id']} | {r['family']}: {100 * r['h']:.2f}% "
                  f"(cost {r['cost']:.4f}, sweep {r['sweep']:.0f} deg, span {r['span']:.2f}) {r['seconds']} s", flush=True)
