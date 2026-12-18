# Amsler's Planimeter

*Babbage's Hall, west bay 7: lead a point round a figure, and a wheel
rolling and sliding on the paper reads its area.*

**`MANUAL.pdf`** is the manual: how to use the planimeter, why it gives
the area, with pictures, and the exhibit's keys (`H` opens it, here or in
the hall). This README is the builder's reference; `FINDINGS.md` has the
measurements.

The planimeter faces the Pascaline, before the Galton board (so that the
Galton board and the splitter board still face each other). It is the
hall's first analogue machine: it doesn't count; a wheel rolls, and it
adds up as it goes. Jakob Amsler, a mathematics teacher at Schaffhausen,
devised it in 1854 and made it in his own workshop; over 50,000 had been
sold when he died in 1912. Engineers measured steam engines' indicator
diagrams with it (their area is the work of a stroke), surveyors and
naval architects their plans. Its wheel is the ancestor of the
integrators in Kelvin's machines and the Differential Analyser further on.

Two arms on a drawing board. The **pole arm**, 20 cm, turns about the
**pole**, a weight with a needle in the paper. The **tracer arm**, 20 cm,
is pivoted on a steel ball at the pole arm's other end, the **elbow**;
its **tracer point** is led round the figure. On the tracer arm, 15 cm
from the elbow, a **wheel** runs on the paper on an axle parallel to the
arm (5 cm short of the tracer point, so that the close-up shows both;
Amsler's sat near the elbow, and where it sits along the arm changes
only the zero circle). Carried across the arm, its rim rolls; carried along it, the rim
slides without turning. Its rim is 5 cm round, so a turn is 5 cm of roll,
and the area is the roll times the tracer arm: one turn is 100 cm². A
drum on the wheel has 100 divisions, each 1 cm².

## Two ways

In the hall, Tab steps through them (each has its own label on the
lectern); on its own, `PL_WAY` chooses.

**The pole outside** (the default). Four figures of 100 cm² each on the
paper, a square of 10 cm, a circle of radius 5.64 cm, an equilateral
triangle of side 15.20 cm and a trefoil r = 5.52 (1 + 0.3 cos 3t) cm, on
an arc 27 cm from the pole. Press 1 to 4: the hand brings the tracer to
the figure's start (a red arrow, pointing the way round), the slate
records the wheel, the hand leads the tracer once round clockwise, and
the slate shows the wheel again, and 100 cm² times the turns between.
Each figure takes one turn.

**The pole inside.** The pole at the middle of the paper, a circle of
28 cm round it and the zero circle (red, 14.14 cm). With the pole inside
the figure, both arms go once round the pole too, and the wheel reads
the area less the zero circle's: π (R² + L² − 2aL) = 628.3 cm² is
added (`MANUAL.md` section 3). Round the zero circle itself the wheel
only slides. 1: the circle of 28 cm (18.35 turns, + 628.3 = 2463.0 cm²);
2: the zero circle (no turns).

Keys: `1` to `4` (inside: `1`, `2`) trace that figure; `Return` the last
again; `M` close up on the wheel and the tracer point, following them
(again: back); `T` the
tour; `H` the manual. Sliders: **hand**, how fast the hand leads the
tracer (cm a second, 1 to 8, 4 to start), and **speed**, simulated
seconds per real second.

## What is simulated, and what is the script's

- **Bodies:** the pole arm, the tracer arm with its carriage (one body),
  the wheel. The pole arm turns on a hinge in the pole; the tracer arm
  hangs on a ball joint at the elbow and on the hand at the tracer point,
  so it may roll about the line between them, and the carriage's weight
  presses the wheel on the paper (8.7 g, measured from the contact). The
  wheel turns on an axle along the arm (a joint free about the axle only).
- **The rim on the paper** is a contact with friction: the rim is a
  sphere of its radius (one point under the axle, as a sharp rim meets
  the paper), the paper a plane. The paper grips the rim across its axle
  and lets it slide along it, and each contact's friction keeps two fixed
  directions (`v:setSolverInfo("frictionDirections", 2)`,
  `("slipFriction", 0)`, new in bpp for this exhibit: **bpp must be
  rebuilt**). Bullet's own friction, one direction along the slip, flings
  a light wheel round or lets it lag: `FINDINGS.md` sections 2 to 5. The
  rim's drag along the axle (it slides there) is left out: it pulls on the
  hand, not on the reading.
- **The hand** is a body moved at the tracing speed, slowing to a stop at
  corners, holding the tracer point by a ball joint; it follows the
  outline within 0.3 mm. Every reading is the wheel's own turning against
  its arm, summed every step.
- **The script's:** the slate (on an easel beside the board, square to the
  camera's line of sight, its lettering to the hall's standard: HANDOFF.md
  section 6, step 8), the hand's path (the figures' outlines),
  the paper's labels.
- **What you hear** (`../../lib/sounds.lua`), from the physics: a soft
  creak and rub, recorded by William from wooden linkages worked by hand
  (`../../sounds/recorded/Wooden_Linkages_Moving.m4a`, as the linkages'):
  the sound need only say that something is moving smoothly (the made
  scratch and roll sounded synthetic). `make-sounds.py` cuts 11 creaks as
  they are, 0.18 to 0.6 s (`../../tools/cut-recordings.py`;
  `sounds/pieces.lua` holds their lengths). From the tracer's speed, frame
  to frame: the creaks one after another while it moves, as loud as it
  goes (loudest at 8 cm/s), softly, as the linkages'; still, silent.
  `PL_SNDCAL=1` prints each. From nearby in the hall you hear each way's
  tour, recorded (`sounds/ambient-planimeter-*.wav`,
  `ambient-planimeter-inside-*.wav`, `../../tools/make-ambient.py`).
- 2400 steps a second, 40 solver passes.

The tour checks each reading against the area of the path the tracer
actually went round (not only the figure's): within half a division of
the drum, 0.5 cm². Measured: within 0.04 cm² outside, 0.12 cm² inside
(`FINDINGS.md` section 6).

## The parts

`make-stls.sh` makes the printed parts from `parts/planimeter.scad`
(OpenSCAD), each turned to lie on the bed:

| Part | Printed | Notes |
|---|---|---|
| `pole.stl` | 1 | 32 mm across, 12 high; a dish on top for 100 g of steel shot; holes for a needle (its point) and a 3 mm pin (the pole arm turns on it) |
| `pole-arm.stl` | 1 | 200 mm between centres, 10 g; a 3.3 mm hole at the pole end; at the elbow end a hole for the ball's pin |
| `tracer-arm.stl` | 1 | 200 mm from the cup to the tracer, 14 g with its carriage; the carriage beside it, 150 mm from the elbow: a bridge (the nuts sit on it), two arms over the wheel's ends, two cheeks with holes for the centres, and the drum's pointer |
| `knob.stl` | 1 | glued in the hole over the tracer point |
| `wheel.stl` | 1 | the rim (15.92 mm across, 50 mm round, knurled) and the drum (100 divisions) in one, 1.7 g; print at 0.1 mm layers |

**Buy:** a 6 mm steel ball and a 3 mm pin 10 mm long (glue the ball on
the pin: the elbow), a 3 mm pin 25 mm long (the pole's pivot), a 2 mm
steel axle 30 mm long with pointed ends, two M3 grub screws with cone
points (the centres), a sewing needle (the pole's point), a 1 mm pin
20 mm long (the tracer's point), a 1 mm pin 10 mm long painted red (the
wheel's zero, through the hole near the rim's edge, standing out 6 mm on
the elbow's side), two M8 nuts (the carriage's weight, 10 g),
steel shot for the pole (about 100 g), a flat board, 45 × 65 cm (the pole
inside: 66 × 66), and paper.

**The figures:** `manual/sheet-outside.pdf` and `sheet-inside.pdf`, at
their true size (print at 100%, or tiled with the viewer's poster mode;
each has a 10 cm rule to check the scale). Tape the sheet down.

**Assembly.** Press the needle into the pole's underside, the pin into
its top, and fill its dish with shot. Glue the ball's pin into the pole
arm's elbow end, ball down. Push the axle through the wheel (a drop of
glue), and hold it between the two grub screws in the cheeks: turned in
until the wheel turns freely with no play. Glue the knob in, and push the
1 mm pin through the arm's end so its point stands 0.5 mm above the paper
when the arm lies level. Put the nuts on the bridge (glue). Stand the
pole on the paper, the pole arm on its pin, and set the tracer arm's cup
on the ball: the arm rests on the ball and the wheel, and on your hand at
the knob (let go, and its point comes down on the paper).

**Calibrating.** A printed wheel is not exactly 50 mm round. Trace the
square (or better a circle drawn with compasses, radius 10 cm: 314.16 cm²)
five times, pole outside, and take the mean turns: the rim's true
circumference is 100 cm² / (20 cm × the turns for 100 cm²). Either divide
every reading by those turns, or lengthen the tracer arm by the same
factor (move the tracer pin's hole: 1.012 turns, 20.24 cm) until a turn is
100 cm² again. The wheel's rim must be sharp enough not to slip
across: on glossy paper it will; use a matt drawing paper.

## Files

| File | What |
|---|---|
| `planimeter.lua` | The exhibit: both ways (`PL_WAY`), the tour, the keys |
| `lib/planimeter.lua` | The sizes, the figures, the theorem (no physics) |
| `lib/planimeter-test.lua` | The theorem against the shoelace sum, for every figure and 400 random polygons (`lua planimeter-test.lua`, from `lib/`) |
| `parts/planimeter.scad` | Every part, for the simulation's drawing and the prints |
| `make-stls.sh` | The STL files, into `stl/` (not kept in git) |
| `make-slate.py`, `slate/` | The slate's lettering and the paper's labels (Pillow) |
| `make-sounds.py`, `sounds/` | The creaks, cut from William's recording (numpy, scipy, ffmpeg); `sounds/ambient-*`, both tours recorded for the hall |
| `manual/make-figures.py` | The manual's figures and the sheets of figures, from `lib/planimeter.lua` (lua, matplotlib) |
| `MANUAL.md`, `FINDINGS.md` | The manual; the measurements |

Headless: `PL_WAY` (outside, inside), `PL_TOUR=0`, `PL_FIG` (a figure to
trace at the start: square, circle, triangle, trefoil; big, zero),
`PL_HAND` (cm/s), `PL_HZ`, `PL_ITER`, `PL_MU` (the rim's friction),
`PL_LOG=1` (the wheel's load, progress), `PL_SNDCAL=1` (each sound),
`PL_FRICTION=slip` (Bullet's friction along the slip, as on an older bpp:
a test).
