# Linkages That Write

*Babbage's Hall, west bay 5 (covered for now): type a letter, and
linkages of hinged bars draw it.*

William Spears's idea. A pen on a linkage driven by one crank traces a
curve; a letter is split into strokes and each stroke gets a linkage of
its own. This folder holds the letters **built as real parts**, every
link in its own layer, shafts from under the table, posts, pins and
pens, with collisions marked red and named in the console.

**In the hall, west bay 5 is covered (2026-12-04).** The first exhibit,
`linkages-write.lua`, drew the old search's linkages flat, every crank
turning together; they passed through one another, since collisions were
never part of its design. It is out of bpp, with its manual, slate and
`alphabet.lua`, and the one-crank linkages (`built-onecrank.lua`) with
it; all of them, and everything that made them, are in the repository
**writing-machines** (https://github.com/WyomingWill/writing-machines:
`exhibit/` keeps them, `synthesis/` and `study/` the searches and
studies). The bay waits for a buildable version.

## To watch

Open one of these from bpp's **File > Open** or the **Demos** menu
(Demos > WyomingWill > BabbagesHall > exhibits > LinkagesWrite); each
runs `built.lua` on one set of linkages, with no settings:

| Open | Which linkages | Modes |
|---|---|---|
| `built-capitals.lua` | the alphabet of linkages, the capitals: the families (Hoecken's slider, Watt's linkage, the arm, four- and six-bars) in their colours, the legend naming each | one at a time only; `1` fewest linkages, `2` most exact |
| `built-cursive.lua` | the alphabet of linkages, the cursive letters (lowercase) | one at a time only; `1`, `2` as above |
| `built-old.lua` | the old exhibit's linkages, built | `1 2 3` sloppy, ok, very good; **Tab** (click in the scene first): taking turns, then all at once with straight pens, **bent pens**, **bent links** |

Keys in each: `A`–`Z` a letter, `Space` again; the speed slider is in
the Parameters pane. `built.lua` opened by itself shows the capitals.

**How many letters build clean** (no collision over the drawing, every
pen drawing its stroke; measured 2026-12-04, all 26 letters at every
level): the capitals and cursive, one at a time, 52 of 52 pass, with a
few collisions the layout planned (cursive's i and j dots 0.1 mm short).
The old linkages: taking turns 23, 23, 26 of 26 (sloppy, ok, very good);
all at once with straight pens 10, 9, 8; bent pens 18, 16, 18; bent
links 19, 17, 18. A, B, P, S and X have no clean all-at-once version yet
(S misses by 0.02 mm, B by hairs; X, A, P need a part moved).

## Files

| File | |
|---|---|
| `built.lua` | the letters built as real parts (FINDINGS §8); `bpp -f built.lua -n N` checks without a window (`BU_ALL=1` every letter; `BU_FILE`, `BU_SET="M 1"`, `BU_MODE`, `BU_LOG`) |
| `built-capitals.lua`, `built-cursive.lua`, `built-old.lua` | the launchers above |
| `data/alphabet-built-data.lua`, `data/cursive-built-data.lua`, `data/built-data.lua` | the linkages laid out, made by writing-machines' `synthesis/make-built2.py`, `make-curbuilt.py`, `make-built.py` (`BPP_DIR=/path/to/bpp`) |
| `make-legend.py`, `legend/` | the families' names and colours and the legend's pictures |
| `fig-built-M.png`, `fig-stack-H.png` | FINDINGS's figures |
| `FINDINGS.md` | what was measured, the first exhibit's included |
