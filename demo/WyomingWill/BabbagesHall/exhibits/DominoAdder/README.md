# The Domino Half Adder

`README.pdf` beside this file is a typeset copy of it.

**`MANUAL.pdf`** is the manual: how the dominoes add, the three tricks,
the four sums with pictures, setting one up on a table, and the exhibit's
keys (`H` opens it, here or in the hall). This README is the builder's
reference.

A computer made of nothing but dominoes standing on a table. It adds two
one-bit numbers, A and B, and shows the answer as two tiles, CARRY and SUM,
which fall over to show a 1:

| A | B | CARRY | SUM | |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 + 0 = 0 |
| 0 | 1 | 0 | 1 | 0 + 1 = 1 |
| 1 | 0 | 0 | 1 | 1 + 0 = 1 |
| 1 | 1 | 1 | 0 | 1 + 1 = 10 (two) |

219 dominoes, laid out over about 0.95 x 1.5 m of table. Open `domino-adder.lua` in bpp,
or walk to it in Babbage's Hall. It starts with the tour: all four sums, one
after the other. A slate on the table's right says which sum is running,
its answer in binary, how many seconds till the next, and when the tour is
over (the exhibit's, not printed: `make-slate.py` draws its pictures).

## Keys

| Key | |
|---|---|
| `T` | the tour: 0+0, 0+1, 1+0, 1+1 (each answer read as soon as the dominoes have stopped, and shown 3 seconds, counted down on the slate) |
| `A`, `B` | an input: 1 <-> 0 (the board is set up again) |
| `G` | GO: push the first domino |
| `R` | stand them all up again |
| `Z` | slow motion <-> real time |
| `H` | the manual, `MANUAL.pdf`, opened in your PDF viewer |
| `F` | how fast it goes, every 3 seconds in the console: frames a second, the milliseconds of a frame and of its physics, and the machine's seconds a real second (again: off) |

## How it computes

A falling wave is a 1, no wave a 0. Each input has a **switch**: two brass
dominoes, standing (1) or laid aside (0), which leaves a gap no wave can jump.
Then three tricks, each tested in the simulation before it was used (see
`FINDINGS.md`):

1. **Waves meeting head-on stop each other.** A and B strike the two ends of
   one line, the collision line; if both come, they meet in the middle and stop.
2. **A branch is taken only by a wave running toward it.** Near each end of the
   collision line a branch leads up to SUM (blue): the right one is taken only
   by A's wave (running right), the left one only by B's. So SUM falls when
   A or B came but not both: **SUM = A XOR B**.
3. **A wave can cut another line.** Its last domino knocks one domino out of
   that line from the side, leaving a gap. The carry (green) is A's long way
   round, a delay line; when SUM falls, a branch of it cuts the carry line
   before A's own wave arrives. So the carry finishes only when A came and SUM
   didn't: A AND NOT (A XOR B) = **A AND B**.

Each output ends by turning back toward you and knocking over a tell-tale
tile: 0 on its front, 1 on its back. The tile stands on a 3 cm plinth,
hinged along its foot's front edge, so it falls toward you about the hinge
and comes to rest with its top on the table, leaning 30 degrees past flat:
its 1 tilted toward you, not lying flat, which from where you stand showed
only as a dark sliver. CARRY is on the left, SUM on the right, so together they read as
the binary answer.

The layout is in `lib/domino-layout.lua`, built from the junctions in
`lib/domino-lines.lua`. Both are plain Lua, so the same layout drives the
simulation and the printed template.

The manual's figures (`manual/`, `python3 manual/make-figures.py`) are
drawn from the same layout, and from what the simulation reported fallen
in each sum (`DA_DEBUG=2`, kept in `manual/fell.txt`; `--run` makes it
again); `fig-exhibit.png` is a screenshot.

## Building it

Run `./make-stls.sh` (it needs OpenSCAD, and bpp to refresh the layout).
Everything goes into `stl/`.

| Part | How many | |
|---|---|---|
| `domino.stl` | 219, plus spares | 48 x 24 x 7.5 mm. Or use a box of ordinary dominoes of that size. |
| `tell.stl` | 2 | the tell-tales: 40 x 60 x 4 mm, digits engraved 0.6 mm deep |
| `plinth.stl` | 2 | a tell-tale's plinth: 44 x 7 mm, 30 mm high; it stands in the tell-tale's pocket |
| `inlay0.stl`, `inlay1.stl` | 2 each | the digits, in a contrasting colour, pressed into the engravings |
| `tile-X-Y.stl` | 1 each (28) | the placement template, 200 mm tiles, 1.6 mm thick |
| `pin.stl` | about 60 | 3 mm pins joining the tiles at their corners |
| `sign-*.stl` | 1 each | A, B, GO, SUM, CARRY (each as big as it needs to read from where you stand, 2.2 to 5 times its first size, CARRY and SUM at the back the biggest, all leaning back toward you; CARRY, 35 cm wide, may need cutting in two to print) |
| `template.svg` | | the same template 1:1 on paper, if you'd rather not print the tiles |

Lay the tiles on a flat, hard table: tile `X-Y` goes X tiles to the right and
Y tiles away from you, counting from the corner nearest you on the left. Pin
them at their corners. Stand a domino in every pocket. The two pockets of each
switch are outlined twice. Leave them empty for an input of 0, and lay those
dominoes well aside. Stand the plinths in the tell-tales' pockets and each
tell-tale on its plinth, the 0 facing you and its front face flush with
the plinth's; hinge it there with a strip of cloth tape along the two front
edges (the tile has to swing freely toward you). Then push the domino at GO, gently, away from you.

Print settings: PLA, 0.2 mm layers. Dominoes at 30% infill or more; they
should weigh much the same as one another. Tiles flat, solid.

**What matters, from the simulation:**
- **Friction** (domino on domino, and on the table) between 0.3 and 0.5 works.
  Below that, dominoes slide, and the template's walls are what stop their
  feet sliding.
- **Placing:** the template holds each domino to 0.4 mm and about 2 degrees.
  All four sums were still right with every domino placed at random within
  that.
- **The cut** in the carry line, where it is spaced wider (4.25 cm apart), is
  the most sensitive part: the simulation needed between 4.1 and 4.4 cm.

## The simulation

Units are centimetres, kilograms and seconds.

- **Dominoes:** boxes of 8 g, with friction 0.4 (a slider, 0.3 to 0.5) and no
  bounce.
- **Template:** its pocket walls are fixed boxes. Where pockets crowd together
  (at the junctions), walls that would stand in another pocket are left out,
  as on the print. The lattice bars between pockets are not simulated; they
  are no higher than the walls.
- **Steps:** 600 physics steps a second (the "steps" slider; 2400 is as the
  junctions were first tested, and every sum is right at 600, 1200 and 2400).
  `DA_WALLS=off`: the template's walls drawn but not touched, a third
  quicker again; every sum right at friction 0.3 to 0.5 without them.
- **Its sizes** (lib/domino-layout.lua): turns of radius 5 cm, feeders 24 cm,
  the carry's delay 25 cm longer than the SUM route, its run past the cut
  15 cm: 219 dominoes, where they were 7, 40, 40 and 30 cm and 268 until
  December 2026 (`DA_LAYOUT=old`). Fewer dominoes fall, and the falling ones
  are what the simulation spends its time on.
- **Sound:** each domino clicks as it strikes the next (leaning past 23
  degrees, where its top meets the next one at this spacing), and each
  tell-tale as it lands: one of two clicks cut from a recording of dominoes
  falling, at random, a little louder or softer; at most four a frame.
  `sounds/make-sounds.py` cuts them from the recording ("Dominos Falling" by
  freesound_community on Pixabay, under the Pixabay Content License; the
  recording isn't kept here) and says which clicks and how. `DA_SOUND=0`:
  silent. They play through `../../lib/sounds.lua`, which logs them; from
  that log `../../tools/make-ambient.py` recorded the tour (all four sums,
  some 480 clicks) for the hall, which plays it softly to visitors in the
  bays nearby (`sounds/ambient-domino-adder-*.wav`). At half the loudness
  they first had (`LOUD`; William, 2026-12-16: heard from the combination
  lock, the next bay along, "the dominoes should be quieter").
- **Edges:** the printed dominoes' edges are rounded 0.8 mm; the simulation's
  are square.

Headless testing: `DA_PACE=0 bpp -f domino-adder.lua -n 2400` runs the tour and prints
`RESULT domino-adder tour: PASS` or `FAIL`. `DA_IN=AB DA_TOUR=0` runs one sum,
and `DA_DEBUG=1` prints which lines fell.
Between runs, once nothing is moving, it rests (stops stepping) until the
next push; `DA_REST=0` never rests, `DA_REST_LOG=1` shows when it does.
