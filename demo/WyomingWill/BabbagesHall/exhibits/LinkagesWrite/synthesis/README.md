# The alphabet's search

How the linkages that write got their linkages. `alphabet.json` is the
result; `../make-alphabet.py` turns it into `../alphabet.lua`.

## The synthesizer

`linkage_synthesis.py`, `linkage_native.c` and `linkage_core.h` are
William Spears's planar linkage synthesizer: a four-bar (ground pivots O2
and O4, crank, coupler, rocker, a point on the coupler) with RR dyads hung
on it, each a pair of bars from the last point to a new ground pivot,
carrying a new point; the last point is the pen. Differential evolution
searches the lengths, pivots and offsets for each size (4, 6, 8, ... bars)
for the curve nearest the target in shape (a best-fit rotation, scale and
shift), the crank's turns snapped to a whole number, with a Grashof gate
(the crank goes all the way round) and assembly margins (no loop near
toggle).

Three additions in `linkage_native.c`, marked "added for the hall's
alphabet":

- a warm start: each size starts from the best smaller linkage, its new
  dyad hung where it draws nothing new, so more bars never do worse;
- a `DRESULT` line for every size, with its parameters;
- `LK_BOUND`, how many cranks long an arm or offset may be (8 by default;
  3 keeps a linkage compact).

Every search here used `--min_margin_frac 0.6`: at the default 0.05 the
linkages ran their loops within a twentieth of a crank of toggle, and in
bpp a dyad snapped to its other assembly halfway round (`../FINDINGS.md`).

## The letters

- `letters.py`: the 26 capitals as strokes, height 1; each made one closed
  pen walk (the strokes a graph, its odd points paired by their shortest
  connections, an Euler circuit: the Chinese postman's tour), timed so the
  pen slows at corners, and sampled at 100 steps.
- `multi.py`: the letters split at their junctions, a pen to each stroke.
- `final2.py`: every split of every letter (one pen; split at the
  junctions; single lines and arcs, the lines and half circles all drawn
  by one canonical linkage each, carried onto each stroke), every pen's
  best linkage at every size, measured as drawn (the farthest the pen gets
  from its stroke, or a point of the stroke from the pen, in the letter's
  heights), and for each slider position the cheapest split (fewest bars,
  then fewest pens) whose every pen is within it: 8%, 4%, 2%; a linkage
  may reach no more than four letter heights over a turn (`MAXSPAN`), and
  no pin may move faster than 20 cranks a radian of the crank (`MAXSPEED`,
  `speed.py`).
- `final.py`: the measure (and an older table).
- `stacking.py`, `stacking2.py` (2026-11-29): can the exhibit's linkages be
  built? Each link in its own layer; pens, crank shafts (from under the
  table), posts and pins must miss what sweeps across them. `stacking.py`
  with straight pens; `stacking2.py` with bent pens (a drop, a foot under
  the links, a tip), phases between the belted cranks, and the best
  layers. Results in `stacking.json`, `stacking2-*-LEVEL.json`; the
  findings in `../FINDINGS.md` §8; `fig_stack.py H 2` draws one built.
- `straighten_saved.py` (2026-11-30): `stacking2.straighten` on the saved
  layouts: each pen its shortest drop that adds no collision (straight if
  it can). The searches now straighten what they find too.
- `reshape.py`: links bent around what passes their layer (`reshape.json`).
  `make-built.py`: `../built-data.lua`, every letter built three ways, for
  `../built.lua`.
- `onecrank.py` (2026-11-28, a study, not in the exhibit): **one crank, one
  linkage, several pens**. A four-bar and up to three RR dyads, each pen on
  any moving body, each drawing its own stroke out and back. Given the
  shape, the pens' bodies and their timing, the placement on the letter
  and every pen's point are one linear least squares
  (z_i(t) = a T_b(t) + e^(i phi_b(t)) p_i + d); differential evolution
  searches the rest, sizes grown with a warm start (a dyad never changes
  the bodies it hangs from), then a polish on the true error.
  `python3 onecrank.py T fine 3 300`. Results and the story: `../study/`.
  `PENGAP=0.06` keeps the pens that far apart (letter heights) at every
  moment, so they can be built (2026-11-30).
- `onecrank_stack.py` (2026-11-29): can the one-crank linkages be built?
  `stacking2.py`'s model on one linkage carrying several pens (its `Letter`
  takes any linkages as `parts`; `ncand=0` gives true straight pens, one
  rod each). `--reshape` tries bent links. Results in `onecrank-stack.json`.
  `make-onecrank-built.py`: `../onecrank-built-data.lua`, for
  `BU_FILE=onecrank-built-data.lua bpp ../built.lua`. Both take the
  unpacked `../study/onecrank-runs.tar.xz` (its folder, `r3`, `r4`, joined
  by commas).
- `cursive.py`, `cursive_search.py`, `cursive_pick.py` (2026-12-01): **cursive
  the exhibit's way** (HANDOFF item 2). A cursive a to z (the Hershey
  "scripts" font, smoothed, the l 1 tall); each letter's pieces a tree
  (its strokes, their pieces between cusps, halvings), every node searched
  by `onecrank.staged` with one pen, and for each tolerance the cheapest
  cut. The runs in `cur2.tar.xz` (a line a node), the picks in
  `cursive.json`; the findings in `../study/STUDY.md` §6.
- `families.py`, `fitfam.py`, `famtable.py` (2026-12-02): **an alphabet of
  linkages** (HANDOFF §7, "Now"). The families (`families.py`: the arm,
  the four-bar, Watt I and II, Stephenson I, II and III, Hoecken's slider;
  one crank, no guides; `fig-families.png`), every stroke shape fitted
  with each (`fitfam.py SHAPE`, into `famfit/`), and the table
  (`famtable.py` -> `famtable.md`, `fig-famfit.png`). In bpp:
  `../study/families-check.py`.
- `curfit.py`, `curjudge.py` (2026-12-03): **cursive the alphabet of
  linkages' way** (HANDOFF §7). The cursive tree's 274 pieces fitted
  with the families, one way, under `fitfam.py`'s rules (`curfit.py`:
  Hoecken's slider, the four-bar and the arm on every piece; `SIX=1`, three
  six-bars where they could change a most exact pick; into `curfit/`),
  and the two levels chosen by the capitals' judge over every cut of the
  tree (`curjudge.py` -> `curjudge.md`, `fig-curjudge.png`,
  `curjudge-picks.json`). The findings in `../study/STUDY.md` §6.
  `make-curbuilt.py`: the picks laid out for built.lua, as
  `make-built2.py` lays out the capitals (`../cursive-built-data.lua`;
  `BU_FILE=cursive-built-data.lua`).

## Again

    tar xJf runs.tar.xz                       # the runs as made (runs4/, cur/, b3/)
    MAXSPAN=4 python3 final2.py               # -> alphabet.json, and the picks
    cd .. && python3 make-alphabet.py         # -> alphabet.lua

and for the cursive letters

    tar xJf cur2.tar.xz && python3 cursive_pick.py     # -> cursive.json, and the table
    GENS=120 MAXDEPTH=3 python3 cursive_search.py a b  # (to search again: about 10 nodes a letter, a minute each)
    python3 curjudge.py                                # -> the alphabet of linkages' way: curjudge.md (14 minutes; with cur2/ out)
    python3 make-curbuilt.py; cd .. && python3 make-legend.py   # -> cursive-built-data.lua, and the legend for it (a minute)
    python3 curfit.py; python3 curjudge.py; SIX=1 python3 curfit.py; python3 curjudge.py   # (to fit again: about 5 hours on 2 cores)

or, to search the capitals again from nothing, `THREADS=16 ./search.sh` (hours on 2
cores), then the last two lines.
