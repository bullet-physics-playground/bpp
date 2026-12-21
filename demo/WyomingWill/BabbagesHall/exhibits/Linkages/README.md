# Linkages That Compute

*Babbage's Hall, east bay 4: hinged bars that work out 1/x, draw a
straight line, multiply, and double an angle.*

**`MANUAL.pdf`** is the manual: how each linkage works, why it gives the
answer it does, with pictures, and the exhibit's keys (`H` opens it, here
or in the hall). This README is the builder's reference.

The eighth machine on the walk, facing the slide adder. Nothing turns and
nothing counts: a few bars pinned together lie flat on a board, and where
one pin is put decides where another must go. Charles-Nicolas Peaucellier
described the first of these in 1864; Lipman Lipkin found it again in
1871; Sylvester's lecture at the Royal Institution in 1874 started a
craze for linkages in England, and Alfred Kempe showed in 1876 that
linkages can draw any curve given by a polynomial. Bar-linkage computers
did fire control in the Second World War.

The bars are 3 mm thick and lie in planes 7 mm apart above the board. The
operator's hand moves an input carriage along a slot, or turns a crank;
the output is a pin whose place on a paper scale is the answer. A slate
behind the board shows the input, the reading and the answer worked out.

## Four ways

In the hall, Tab steps through them (each has its own label on the
lectern); on its own, `LN_WAY` chooses.

**The inverter** (the default). Two long arms, 15.05 cm, from a fixed pin
O hold the corners A and B of a rhombus of side 11.25. Its other corners,
P and Q, stay on the line through O, and OP × OQ = 15.05² − 11.25² = 100,
whatever the shape. P rides a carriage in a slot along the board; type x
(5 to 9) and press Return, and the hand slides it to x: Q stops at
100 / x, on the scale.

**The straight line** (`LN_WAY=line`). The same cell, with P on a crank
3.5 long pivoted at O + 3.5, so its circle passes through O. Inversion
turns a circle through O into a straight line: Q goes along x = 100 / 7 =
14.29, and a pen at Q dots it on the board. Return turns the crank from
−80° to 80° and back (type an angle first for less); the slate shows how
far the pen is off the line, now and at most.

**The multiplier** (`LN_WAY=multiply`). A lever with a slot along it turns
about a fixed pin O. Across the board at 6 from O, the b carriage's pin
rides the slot: set to b, it is 0.75 b across, so the lever's slope is
0.75 b / 6. A bridge across the board, set at 4 a along it, carries the
cross carriage, whose pin rides the slot too: it stands 4a × 0.75b / 6 =
a b / 2 across. It grips an index rod that runs across the board to a
scale at its right edge, clear of the lever and the bridge; the scale is
marked double, so it reads a × b. Type a (2 to
5), Space, b (−5 to 5), and Return. a = b squares.

**Kempe's reversor and adder** (`LN_WAY=kempe`). Alfred Kempe's proof
of 1876 that a linkage can draw any polynomial curve needs three pieces:
a scale, a reversor that doubles an angle, and an adder. Here are the
last two. The reversor is two crossed parallelograms of one shape that
share the angle at O: the big one O-X-B-P has sides 8 (the bar O-X
between two fixed pins, and B-P) and 4 (the crank O-P, and X-B); the
small one O-P-C-Q, a quarter its size, has 4 (O-P, C-Q) and 2 (P-C, with
C on B-P; and the arm O-Q). As the crank turns to θ from O-X, the arm
turns to 2θ. The adder is a parallelogram O-A-S-E on the crank's end A
(6 out) and the arm's end E (3 out): S sits at A + E, and a pen there
draws 6 e^iθ + 3 e^2iθ, a limaçon. Return turns the crank from 20° to
160° and back (type a smaller end first): the slate shows the crank, the
arm, and twice the crank worked out. The crank stays clear of 0° and
180°, where the crossed parallelograms lie flat and could fold into
plain ones. Seven bars in seven planes; ten pins.

    bpp -f linkages.lua                     (or walk to it in the hall)
    LN_WAY=line bpp -f linkages.lua
    LN_WAY=multiply bpp -f linkages.lua
    LN_WAY=kempe bpp -f linkages.lua

| Key | |
|---|---|
| `0`–`9`, `.`, `-` | a number (the slate shows it) |
| `Space` | between a and b (multiplying) |
| `Return` | set it; the line and Kempe's: turn the crank across and back |
| `Backspace` | a figure off |
| `R` | a setting at random |
| `T` | the tour. Inverter: x = 5, 6.25, 8, 9. The line: −80° to 80° and back. Multiplying: 3 × 4, 2.5 × 2.5, 4.5 × −2, 5 × 5. Kempe's: 20° to 160° and back |
| `H` | the manual, `MANUAL.pdf`, opened in your PDF viewer |

The sliders: the hand's speed (cm a second; degrees a second for the
crank) and the simulation's speed.

## What is simulated, and what is the script's

Every **bar**, the **crank**, each **carriage**, the **lever**, the
**bridge** and the two **blocks** is a body. Every **pin** is a hinge
(Bullet's `btHingeConstraint`), and every **slot** a slider; each pin is
drawn at its joint, a steel shank through the bars and a brass head on
top, and where a point draws (the straight line's Q, Kempe's S) a pen
stands in its joint, its tip on the board (since 2026-12-14). The board
lies flat, so the bars' weight acts across their plane of motion and none
of it loads the linkage: only the hand's push does.

The Walker Room's rules for linkages (`demo/WyomingWill/WalkerRoom`):
bars hinged together lie in different planes, so they never touch; where
more than two parts meet, one is the hub and the others hinge to it; the
hinges are stiff (no softening), and the solver works every joint 80
times a step. One rule more, found here: a hinge pins its two points
together in all three directions, so between bars in different planes
each pin's point on one bar is raised to the other's plane (otherwise the
pin pulls the bars toward one plane and they lean: the inverter read 16%
off; `FINDINGS.md`).

In the multiplier the pins in the slot are **blocks**, each on a slider
along the lever and hinged to its carriage; the b carriage's block lies
under the lever and the cross carriage's over it, so they can pass.

The **operator** is the script: it moves the input carriages with a motor
on their sliders (at the hand's speed, no more than 5 N) or turns the
crank with a motor on its hinge (speeding up and slowing down over a
third of a second), and reads the output from where the output pin is.
The slate, the scales, the pins, the pen and its dots and the multiplier's index rod are
drawn (the rod goes wherever the cross carriage is across the board).

**What you hear** (`../../lib/sounds.lua`), from the physics, recorded by
William (`../../sounds/recorded/`): the linkage's joints creaking and
rubbing as it moves (`Wooden_Linkages_Moving`, wooden linkages worked by
hand), and for the straight line and Kempe's, the pen on the paper
(`Quiet_Pencil`, 2026-12-21, a pencil drawn lightly; the inverter has a
pointer, not a pen). `make-sounds.py` cuts them
(`../../tools/cut-recordings.py`): 11 creaks as they are, 0.18 to 0.6 s,
and 9 pieces of the pencil of 0.30 s (0.5 to 16 kHz), the room's hiss taken out
(`sounds/pieces.lua` holds the creaks' lengths). Each from its own speed,
frame to frame: the creaks from the fastest of the parts the hand moves
(or the pen), one after another while the linkage moves; the pencil about
every 0.2 s while it draws, kept under the creaks; each as loud as it
goes (loudest at 8 cm/s), and soft: these sounds only say that
something is moving smoothly (William turned them to a quarter of their
first loudness, 2026-12-18); still, silent. `LN_SNDCAL=1` prints each. From
nearby in the hall you hear each way's tour, recorded
(`sounds/ambient-linkages-*.wav`, `../../tools/make-ambient.py`).

## The parts

All printed but the pins. `./make-stls.sh` makes the STLs, each turned to
lie on the printer's bed (OpenSCAD); all are under 200 mm.

| Part | Print | Notes |
|---|---|---|
| `board-inverter-0`–`3.stl` | 1 each | the board for the inverter and the straight line, 310 × 280 × 10 mm in quarters (310 since 2026-12-14: the product's scale, larger, needs the 20 mm): the input's slot (50 mm, x from 4.5 to 9.5) and the holes for O and the crank's pivot |
| `board-multiply-0`–`3.stl` | 1 each | the multiplier's board: the b carriage's slot across, the bridge's two slots along, O's hole |
| `arm.stl` | 2 | 150.52 mm between pins, 8 mm wide, 3 mm thick |
| `side.stl` | 4 | the rhombus's sides, 112.5 mm between pins |
| `crank.stl` | 1 | 35 mm between pins |
| `lever-0.stl`, `lever-1.stl` | 1 each | the lever, 264 mm with its 5 mm slot, in two halves that overlap 30 mm at half thickness, glued |
| `carriage.stl` | 3 | a block with a pin up, and a round peg under it that runs in its slot (6 mm wide, 3 mm deep) |
| `block.stl` | 2 | the multiplier's pins in the slot |
| `bridge-0.stl`, `bridge-1.stl` | 1 each | the bridge, 270 mm, in halves; pegs under its feet run in the bridge's slots |
| `knob.stl` | 4 | for the hand: on the inverter's carriage (or the crank), the b carriage and the bridge; and the red one on Q |

Buy: 3 mm steel pins, 30 mm long, about 12; for the multiplier's index, a
3 mm rod 200 mm long, held at its left in a hole in the cross carriage's
pin and resting at its right on the scale's edge, bent down at its tip.

**The scales.** `slate/scale-inverter.png`, `scale-a.png`, `scale-b.png`
and `scale-product.png`, and `rule.png` (the straight line's), are 10
pixels a millimetre (larger since 2026-12-14: the inverter's 30 mm deep with 8 mm
numbers, the multiplier's with numbers 9 to 11 mm), print them at that size and glue them beside their
slots (`linkages.lua` places each; the product's at the board's right
edge, 106 mm from the board's middle).

**Assembly.** Glue the quarters of a board on a flat surface. Pin O and
the crank's pivot into their holes. Pin the bars together in order of
their planes (`linkages.lua`: the arms in planes 1 and 2, the rhombus's
sides in 3 and 4), with a 4 mm spacer under each where it stands above a
bar it isn't pinned to. Each bar should swing freely on its pin without
rocking: rock lets Q wander off the answer.

## Files

| File | |
|---|---|
| `MANUAL.md`, `manual/` | the manual and its figures (`python3 manual/make-figures.py` redraws them, but for `fig-exhibit.png`, a screenshot) |
| `linkages.lua` | the exhibit, all four ways |
| `parts/linkages.scad` | every part's shape, and the sizes the exhibit uses |
| `make-slate.py`, `slate/` | the slate's pictures and the scales |
| `make-sounds.py`, `sounds/` | the creaks and the pencil, cut from William's recordings (numpy, scipy, ffmpeg); `sounds/ambient-*`, each way's tour recorded for the hall |
| `make-stls.sh` | the STL files (not kept in the repository) |
| `FINDINGS.md` | what was measured |
