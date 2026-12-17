# The Galton board

`README.pdf` beside this file is a typeset copy of it.

**`MANUAL.pdf`** is the manual: running the board, why the balls make a
bell, reading the counts, what real balls do, with pictures, and the
exhibit's keys (`H` opens it, here or in the hall). The splitter board's
is `MANUAL-splitter.pdf`. This README is the builder's reference.

Babbage's Hall, west bay 8. Francis Galton's quincunx: balls falling
through rows of pins, each pin sending a ball left or right, pile up in
the bins below in the bell of the normal curve. Galton had his made by
Tisley and Spiller in London in 1873, for lead shot, and showed it at the
Royal Institution in 1874; it is now in the Galton Collection at University
College London. He described it in 1877 and in *Natural Inheritance*
(1889), as a picture of how many small chances add up.

## What it computes

Each ball meets twelve pins on its way down, one in each row, and at each
goes left or right. The bin it ends in counts how many times it went
right, from 0 (the bin on the far left) to 12. If every pin were a fair
coin, the chance of ending in bin k would be the binomial's, C(12, k) in
4096:

| bin | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| in 4096 | 1 | 12 | 66 | 220 | 495 | 792 | 924 | 792 | 495 | 220 | 66 | 12 | 1 |
| of 150 balls | 0.0 | 0.4 | 2.4 | 8.1 | 18.1 | 29.0 | 33.8 | 29.0 | 18.1 | 8.1 | 2.4 | 0.4 | 0.0 |

The mean bin would be 6 and the spread (the standard deviation) the square
root of 12 over 2, 1.73. With more rows the binomial becomes the normal
curve. A gold line engraved in each bin marks where its share of 150 balls
would come to.

Real balls are not fair coins. Each pin here is fair (a ball goes right
about half the time), but the pins are not independent: a ball leaves a
pin still moving sideways and meets the next one off-centre on the same
side, so it goes the same way again two times in three. Now and then one
jumps a pin. The bins come out a little wider than fair coins' (a spread of
about 1.9 to 2.0, against 1.73), with the mean bin within about 0.3 of 6.
A deader ball remembers more, and taller rows let it jump more; no setting
tried does much better than this board. See `FINDINGS.md`, section 6.
A neck above every pin can cut the memory to nothing: see `SPLITTERS.md`
and `tests/splitter-test.lua`, a test bed for a second board.

## The board

- **The hopper,** at the top, holds the 150 balls on two 60-degree slopes.
- **Two metering wheels** under it, mirror images side by side, geared
  together behind the board and turned by the one **crank** in front: the
  left turns clockwise, the right anticlockwise. Each has six slots in its
  rim; a slot comes up the wheel's outer side, picks up one ball from the
  bottom of the hopper, carries it down the wheel's inner side under its
  housing, and lets it drop into the **funnel** under both wheels. The ball
  leaves by a straight **neck**, 8 mm wide and 8 mm long, just over the
  first pin. The right wheel's slots are half a slot behind the left's, so
  the balls come from each in turn. A turn of the crank lets in up to
  twelve balls; at half a turn a second (the usual) the 150 take about 28
  seconds. Faster, a ball from each side can meet over the neck and jam.
- **The pins,** 4 mm, 12 mm apart on a triangular lattice, each centred
  under the gap above it: twelve rows from the first pin down. The side walls
  run where the next pin out would be, with half pins standing out of them,
  so a ball at the edge meets a pin where it would have met one.
- **Thirteen bins,** between dividers under the last row's pins, each
  10.4 mm wide inside (two staggered columns of balls).
- **The slide** under the bins: pulled out, the balls drop into **the
  drawer**, and the operator tips the drawer into the filling slot at the
  top, back into the hopper.

Why wheels, and not the hopper emptying through a funnel as on Galton's
own (his ran on small lead shot, likely several deep behind the glass): in
two dimensions, one 6 mm ball deep, a neck narrow enough to let the balls
in one at a time jams, and one wide enough not to jam floods the pins, and
the balls, knocking each other, spread far too wide. Why two: one wheel
hands every ball on in the same way, sideways and spinning, and the board
leant whichever way the wheel turned (turned the other way, the lean
changed sides). A mirrored pair makes the machine symmetric, so whatever
one wheel's balls do, the other's do the mirror image. `FINDINGS.md` has
the tries.

## Using it

| Key | |
|---|---|
| `Space` | turn the crank: run the balls through (again: stop) |
| `E` | empty the bins into the drawer, and pour it back into the hopper |
| `T` | the tour: a run, empty and pour back, and a second run (it starts with it) |
| `H` | the manual, `MANUAL.pdf` (the splitter board: `MANUAL-splitter.pdf`), opened in your PDF viewer |

**Where to look.** The bins fill in a bell; compare them with the gold
lines. **The sign** beside the board (the exhibit's, not the machine's: it
is what an operator would write up) shows the run, how many balls are in
the bins, their mean bin and their spread, against 6.00 and 1.73 for fair
coins. Rest the mouse on the board, a wheel, a ball or the sign to see
each bin's count and the fair coins' counts beside them. The console prints
each run's counts.

**The hand** (the operator's, drawn half see-through so it hides little)
turns the crank, pulls and pushes the slide, and carries the drawer up to
the filling slot and tips it.

Sliders: `crank` (turns a second, 0.25 to 0.75; 0.5 usual), `bounce` (the restitution,
ball on board), `friction` (ball on board), `speed`.

## Running it

Open `galton.lua` in bpp, or run it in the hall (`HALL_START=galton`). It
starts with the tour, which prints each run's counts and
`RESULT galton tour: PASS` when, in each run, every ball reached a bin and
the mean bin is within 0.6 of 6 and the spread between 1.4 and 2.6.

Environment, for testing: `GB_TOUR=0` (no tour), `GB_RUNS` (runs in the
tour, 2), `GB_BALLS`, `GB_CRANK`, `GB_BOUNCE`, `GB_FRICTION`, `GB_ITER`
(solver passes, 20), `GB_LOG=1` (a line every 5 seconds; `=2` also where
the fastest ball is; `=3` also how the balls leave the funnel and go at the
first pin), `GB_REST=0` (never rest), `GB_HAND=0` (no hand), `GB_GEO`
(sizes to try, as `GB_GEO="S=13 PIN_D=3"` or `"V=11.95"` for the rows'
spacing: they are not written to the printed parts), `GB_PATHS=<file>`
(each ball's path through the pins, appended at the end of each run, for
`python3 paths.py <file>`, which measures how independent the pins are).

Once the operator is done and nothing moves, it rests: it stops stepping
until the next key, which saves the processor and changes nothing it
computes.

The manuals' figures: `python3 manual/make-figures.py` (a labelled
screenshot, the routes on the board's lattice, and the tour's two runs as
the console printed them, in `manual/runs.txt`) and
`python3 manual/make-figures-splitter.py` (a splitter drawn to its sizes,
the five walls worked exactly, a labelled screenshot).

## How it is built

- **One source.** `lib/galton-geometry.lua` holds every size. The simulation
  builds its contact shapes from it, and `galton.lua` writes the sizes to
  `parts/geometry.scad`, from which `parts/galton.scad` builds the printed
  parts. What is printed is what is simulated.
- **Bodies.** The board is one fixed body: its back plate and front sheet
  (boxes), its pins and half pins (cylinders), its walls (boxes along the
  outlines, the housings' in short straight pieces). Each wheel is one body
  on a hinge: its hub and the six pieces between its slots. The slide is a
  fixed box that, pulled out, touches nothing. The balls are 150 spheres,
  6 mm, 0.88 g.
- **The hand on the crank** is a steady speed, and **the gears** a lock:
  each wheel's hinge motor drives it toward the crank's turn (counted in its
  own sense), which holds the two together as meshing gears would. If a
  wheel stops (a ball caught), the hand turns the crank back a little and on
  again (it has not been needed in any run here).
- **Idealised:** the pouring, and the knock. The drawer is drawn going up
  and tipping, and the balls are moved from it to the top of the hopper a
  few at a time, as pouring would put them; the drawer's walls stay with the
  board's. If balls stay wedged in a bin when the slide is out (a zigzag
  stack can brace itself against the bin's walls), the operator knocks the
  board: the balls in the bins get the small jolt upward a knock would give
  them.
- **What you hear** (`../../lib/sounds.lua`), from the physics: each
  ball's velocity, frame to frame, with gravity's part (or the floor's)
  taken out; a jump over 15 cm/s is a hit. Among the pins and in the
  funnel, steel on printed plastic: the domino adder's clicks (copied to
  the hall's `sounds/plastic-click-*.wav`); in the bins, the drawer and
  the hopper, steel on steel: the hall's brass clicks. A run is about 150
  hits a second; only the five largest each frame play, at most half as
  loud as a domino's click (a ball is 0.9 g). `GB_SNDCAL=1` prints how big
  the jumps are; `GB_HIT_AT`, `GB_HIT_FULL` set the thresholds. The
  splitter board shares it. From nearby in the hall you hear a run of
  each, recorded (`sounds/ambient-galton-*`, `ambient-splitter-*`: the
  splitter's other walls borrow its recording).
- **The sign** is the exhibit's display, not the machine's. Since
  2026-12-14 its lettering is two thirds of the hall's standard and the
  camera is nearer (0.8 of the way; the splitter board's 0.88), so the
  board is larger in the view than its sign (`galton.lua`, `SIGN_SMALL`,
  `CAM_NEAR`). Since 2026-12-16 it is one of the hall's slates (HANDOFF
  section 6, step 8, the hall's colours): chalk figures, each turning over
  as it changes, and dim labels on a flat slate face; it was cream cards in
  windows on a brown board.

## Printing and building

`./make-stls.sh` (needs OpenSCAD) writes every part into `stl/`, each
turned to lie on the bed. The board is printed in three tiles, each under
200 mm.

| Part | Print | Size (mm) | Notes |
|---|---|---|---|
| `tile-top.stl` | 1 | 166 x 171 x 11 | the hopper, the wheels' recesses, the funnel and neck; on its back |
| `tile-middle.stl` | 1 | 166 x 196 x 11 | the pins and the tops of the bins; on its back |
| `tile-bottom.stl` | 1 | 166 x 199 x 11 | the bins, with their gold lines engraved 0.6 mm (paint them), the slide's slot and the drawer's bay |
| `splice.stl` | 2 | 146 x 30 x 3 | glued across the back of each joint |
| `wheel.stl` | 2 | 32 x 31 x 6 | a press fit on its axle; PLA, 100% infill. Fit the right one half a slot (30 degrees) behind the left |
| `gear.stl` | 2 | 45 x 45 x 5 | 28 teeth, module 1.5; pressed onto the axles behind the back plate, meshing |
| `crank.stl` | 1 | 34 x 10 x 18 | a press fit on the axle's front end |
| `slide.stl` | 1 | 170 x 15 x 7 | |
| `drawer.stl` | 1 | 168 x 47 x 9 | it slides into its bay through the back plate, under the front sheet |
| `stand.stl` | 1 | 196 x 91 x 68 | the board's foot stands between its lips |

The pins are printed with the board, standing up from the back plate. Print
the tiles at 0.2 mm layers with four walls, so the pins are solid.

**Also needed**

- **Steel balls,** 6 mm, 150 (and a few spare): bearing balls.
- **Clear acrylic,** 3 mm, 167 x 510 mm, the front sheet (it stops just
  above the slide, so the drawer can slide in under it):
  `stl/cut-front.svg` has its outline and the crank's axle's hole. Drill
  its 22 screw holes through the rim's holes, 3.2 mm.
- **22 M3 x 12 screws** (self-tapping into the 2.5 mm holes in the rim).
- **3 mm steel rod:** 33 mm (the left axle, with the crank) and 18 mm (the
  right).
- Glue for the splices; a little dry PTFE on the wheels and their housings.

**Assembly.** Glue the three tiles together with a splice across each joint
at the back, checking with a straight edge that the tiles' faces are flush
(the balls roll across the joints). Press each axle into its wheel and fit
it into its hole in the back plate, the long one on the left; at the back,
press the gears onto them, meshing, with the right wheel's slots half a
slot behind the left's. Lay the front sheet on, the left axle through its
hole, and screw it down all round the rim. Press the crank onto the left
axle's front. Put the slide in
its slot from the right, and the drawer into its bay under it. Stand the
board in the stand. Pour the balls in at the filling slot at the top, and
turn the crank.

See `FINDINGS.md` for how the sizes were arrived at.

## The splitter board

A second board on the same machine (`splitter-board.lua`), built so that
its pins are independent fair coins, and with walls that swallow balls or
send them back, to show the mathematics of fair coins exactly where the Galton board shows
it roughly. The hopper, the mirror-image wheels, the crank, the slide and
drawer, the hand and the sign are the Galton board's, and `galton.lua`
runs it; what is its own is in `lib/splitter-geometry.lua` and
`parts/splitter.scad` (which includes `galton.scad` and overrides the
board, the teeth and the marks).

Every pin is a splitter (`SPLITTERS.md`): a steel pin carrying a printed
tooth, a wedge whose sides slope into straight necks, each neck dropping a
ball onto the pin below, half a 30 mm pitch to the side. The neck takes
away what the ball remembered of the pin before. Teeth are all one height,
so a set with longer or shorter necks fits the same rows: the board is
tuned to its balls' bounce by choosing the set (10, 12, 14 or 20 mm necks).

The walls (`SB_WALLS`):

- `first` (the default): a wall 2 places left of the start. A ball
  reaching it drops onto an exit block, rolls down a ramp to the tube for
  the row it was caught at, one tube for each of rows 2, 4, ... 12, the
  first outermost. The tubes fill as first passage has it (for 150 balls
  about 38, 19, 12, 8, 6, 5): a long thin tail, the average wait infinite.
  The survivors pile up away from the wall as the reflection principle
  has it. The gold lines are the exact counts.
- `ruin`: walls on both sides, 4 places apart, the start `SB_START`
  places from the left one (1, 2 or 3): gambler's ruin. A quarter, a half
  or three quarters of the balls go out on the right. With the start 1 (or
  3) place from a wall, half the balls are caught at the first row: that
  tube is two staggered columns wide (10.4 mm), since single file it
  couldn't hold them (SPLITTERS.md, "A tube too short for gambler's
  ruin").
- `none`: no walls, the binomial exactly.
- `reflect`: a wall that sends balls back, the outermost place a ball can
  reach `SB_REFL` places left of the start (3 by default). Where a ball
  can stand at that place the tooth is a half tooth: its steel pin, set
  2.5 mm outward, and only the inner slope, so the ball always rolls back
  inward. In the rows between, the outer tooth is only its inner half
(the wall of the neck beside the wall). Both kinds of half tooth stand
on a solid wall, the board's. Each bin holds its binomial count
  plus its mirror image's in the wall: for 150 balls 47, 42, 31, 19, 8, 2
  from the wall out (the reflection principle the other way round from
  `first`'s, which takes the mirror image away).
- `flat`: two such walls, `SB_REFL` places either side. The pile goes
  flat: 50, 50, 50 with the walls at 3. With `SB_REFL=5`, five bins, not
  yet flat after twelve rows (26, 31.5, 35, 31.5, 26), as the mathematics
  has it: the rows it takes grow as the width squared.

In the hall all five ways stand in the bay, one at a time: Tab steps on
through them, and the lectern's label changes with them (PgDn turns its
pages). What stands in the ball space, the exit blocks, ramps, tubes,
walls and dividers, is drawn again over the board in light wood
(`wallsDrawn()` in `parts/splitter.scad`, drawn only, not printed): in the
board's brown it couldn't be seen.

The half teeth are printed with their set of teeth (they are tuned with
it); `SPLITTERS.md`, "Reflecting walls", has why the half tooth keeps its
pin (without it the walls hoarded balls).

The sign counts the balls caught (or out on the left), those in the first
tube (or out on the right), and the survivors, each against fair coins;
with reflecting walls, the bins by the wall, next and the rest (or the
left, middle and right bins).
The tour judges each run by a chi-square of the tubes and bins against
the exact counts (cells under 5 pooled), at the 1% level; gambler's ruin
at 0.1% (`BOARD.chi001`; William, 2026-12-17). Its one run of 150 is a
chaotic machine's: a change elsewhere that adds or takes away bodies has
Bullet take them in another order, and the run is a different 150 balls.
When the sign's cards went it scored 22.1 on 7 degrees of freedom, past
1% (18.5), not 0.1% (24.3); the same board nudged (the crank 0.45 and 0.55
turns a second, friction 0.28 and 0.32) passed four times out of four:
7.6, 5.0, 8.7, 13.6.

    bpp -f splitter-board.lua                       # first passage
    SB_WALLS=ruin SB_START=1 bpp -f splitter-board.lua
    SB_WALLS=flat bpp -f splitter-board.lua         # the pile goes flat
    GB_TOUR=1 GB_RUNS=3 bpp -f splitter-board.lua -n 10500

The board is 400 by 788 mm. It stands in the hall's east bay 8, facing
the Galton board; its printed parts are still to come.
