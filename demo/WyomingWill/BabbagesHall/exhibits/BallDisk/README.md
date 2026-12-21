# Thomson's Ball-and-Disk Integrator

*Babbage's Hall, east bay 7: a disc turns, a ball rests on it, a cylinder
lies on the ball, and the cylinder turns by the integral of y dx.*

**`MANUAL.pdf`** is the manual: how to work the integrator, why it
integrates, with pictures, and the exhibit's keys (`H` opens it, here or
in the hall). This README is the builder's reference; `FINDINGS.md` has
the measurements.

The integrator stands after the planimeter, facing it across the nave
(since 2026-12-14, when Schickard's calculating clock came in before the
Pascaline): it comes after the planimeter in `MACHINES.md` (21), and
before the Galton board and the splitter board, which still face each
other, a bay on. It is the planimeter's wheel made
exact. James Thomson, William Thomson's (Lord Kelvin's) elder brother,
described it to the Royal Society in February 1876: the planimeter's
wheel slides sideways as it rolls, and he wanted a machine in which
everything rolled. His brother built five of them into his harmonic
analyser, which found the tides' waves in a tide gauge's record; Hannibal
Ford's rangekeepers aimed battleships' guns with them; and Bush's
Differential Analyser, at the far end of the hall, joined integrators of
its cousin's kind (a wheel on a disc) in a loop to solve differential
equations.

A **disc**, 16 cm across, turns on an upright shaft: its turns are **x**,
read on its marks (a hundred a turn) against an index at the front. A
**1 inch steel ball** rests on it, in a **cage** on a **carriage** that
slides along two rails, so the ball moves along a radius: its distance from
the disc's centre is **y**, read on a scale in centimetres under the
carriage's pointer (negative past the centre). A **cylinder**, 2 cm
across, lies on the ball with its axis along the same radius; its shaft's
ends ride up and down in slotted posts, so its weight holds the ball on
the disc. Turning, the disc rolls the ball round a horizontal axis, and
the ball rolls the cylinder. The disc's face under the ball goes 2π y a
turn, and so does the cylinder's surface: the cylinder turns y / a times,
a = 1 cm its radius. So one turn of the disc with the ball 1 cm out turns
the cylinder once, and over many turns, with y changing, the cylinder
adds up y dx: its **dial** (a hundred marks a turn) reads the integral of
y dx, in cm (x in turns).

## Three ways

In the hall, Tab steps through them (each has its own label on the
lectern); on its own, `BD_WAY` chooses. Each has four problems, `1` to `4`:
the hand sets the ball at the problem's start with the disc still, the
slate notes the cylinder, then the hand turns the disc, leading the ball
along y(x) as it goes, and the slate shows what the cylinder has turned
and what it should.

**Multiplying** (the default). The ball held still at y, the disc turned n
times: the cylinder reads y × n. 3 × 4 = 12; −2.5 × 2 = −5 (the ball past
the centre: the cylinder turns back); 5.5 × 1.5 = 8.25; 1.2 × 5 = 6.

**Squares.** The hand leads the ball out 2 cm a turn, y = 2x: the cylinder
reads x². 3 turns, 9; 2.5, 6.25; 1.5, 2.25; and y = 2x − 5 for five
turns, from 5 cm one side of the centre to 5 cm the other: x² − 5x, 0.

**A wave.** The hand leads the ball along y = 5 sin(π x / 2): half a wave
reads its area, 20 / π = 6.37; a whole wave comes back to 0; a quarter of
the cosine, 10 / π = 3.18; three quarters, −3.18.

Keys: `1` to `4` a problem; `Return` the last again; `M` close up on the
ball, the cylinder and its dial (again: back); `T` the tour; `H` the
manual. Sliders: **turn**, how fast the hand turns the disc (turns a
second, 0.1 to 1, 0.5 to start), and **speed**, simulated seconds per real
second.

## What is simulated, and what is the script's

- **Bodies:** the disc, the ball and the cylinder, and only they touch.
  The disc turns on its shaft (a joint free about the shaft only: Bullet's
  hinge, under the ball's weight off the centre, went unstable,
  `FINDINGS.md` section 2). The ball is held in its cage across and along
  the radius, free to turn any way and to rise and fall (a joint to the
  carriage). The cylinder turns on its shaft and rises and falls in the
  posts' slots; its weight, 110 g, rests on the ball.
- **The contacts** are friction alone: the ball meets the disc's face and
  the cylinder's side at a point (a sphere on a cylinder shape, each), and
  each contact grips in two fixed directions
  (`v:setSolverInfo("frictionDirections", 2)`, `("slipFriction", 0)`, as
  the planimeter's wheel: **a bpp from 2026-12-09 on**; on an older one the
  exhibit says so and reads a little worse, `FINDINGS.md` section 4).
- **The hand** turns the disc by its rim at the speed it chooses (the
  disc's speed is set each step; its turning is read from the body), and
  holds the carriage, putting it each step where the hand has it. Every
  reading is the cylinder's own turning, summed every step.
- **The script's:** the slate (beside the machine, on its right, square to the camera's
  line of sight, its lettering to the hall's standard: HANDOFF.md section
  6, step 8), the hand's path (y as a function of x), the cage's contact
  (the ball is held by a joint, not by the cage's walls).
- **What you hear** (`../../lib/sounds.lua`), from the physics: the steel
  ball rolling, softly, as fast as it turns (its angular speed times its
  radius); still, it is silent. It is recorded: William's recording of
  something turning, a low, smooth rumble
  (`../../sounds/recorded/Turning_thing.m4a`, 2026-12-21; it was a marble
  rolling on metal), which `make-sounds.py` cuts into pieces of 0.5 s,
  below 6 kHz, the room's hiss taken out and smoothed
  (`../../tools/cut-recordings.py`). While the ball rolls, a
  piece about every 0.32 s, unevenly, so there is no beat. It need only
  say that something is moving smoothly, so it is soft, as the linkages'.
  From nearby in the hall you hear the multiplying tour's first two
  problems, recorded (`sounds/ambient-ball-disk-*.wav`,
  `../../tools/make-ambient.py`; squares and the wave borrow it).
  `BD_SNDCAL=1` prints each piece and the ball's speed.
- 2400 steps a second, 40 solver passes.

The tour checks each reading two ways: against the integral along the
path the ball actually took (the machine's own error), within two of the
dial's hundred marks, 0.02 turns; and against the exact answer (the
hand's error too), within 0.05. Measured: the machine within 0.002, the
answer within 0.014 (`FINDINGS.md` section 5).

## The parts

`make-stls.sh` makes the printed parts from `parts/ball-disk.scad`
(OpenSCAD), each turned to lie on the bed. Every STL is one watertight
solid, and no two parts overlap at rest, with the carriage at either end
of its travel or in the middle (checked with trimesh and manifold3d).

| Part | Printed | Notes |
|---|---|---|
| `disc.stl` | 1 | 160 mm across, 10 thick, 200 cm³ (print at 15 to 20% infill: about 230 g with the shaft); a knurled rim, 100 marks and the tenths engraved 0.4 mm deep in its face, outside the ball's track (fill them with paint); print it face down, at 0.1 mm layers, so the ball runs on the bed's flat |
| `pillar.stl` | 1 | the disc's pillar: two 608 bearings, an 8 mm shaft |
| `disc-index.stl` | 1 | a post at the front, its pointer over the disc's marks |
| `cylinder.stl` | 1 | a sleeve 20 mm across, 160 long, on a 6 mm shaft; print on end; paint a stripe along it to see it turn |
| `dial.stl` | 1 | 60 mm across, 14 wide: 100 marks round its rim, the tenths 9 mm high, upright where they pass the index at the front; on the shaft's end, beside the right-hand post; print on its face |
| `dial-index.stl` | 1 | the dial's index: a post on the base, its pointer beside the dial's right face, at the front |
| `cyl-post.stl` | 2 | each with an upright slot the shaft rides in (it must rise and fall freely: the cylinder's weight is what presses the ball on the disc) |
| `rail-post.stl` | 2 | each holds the two rails' ends |
| `carriage.stl` | 1 | the block (on the rails), the arm and the cage (a 26 mm hole round the ball's middle: the ball turns freely in it and rises and falls); print top down |
| `knob.stl`, `pointer.stl` | 1, 1 | glued on the block's top, and under its front (over the scale) |
| `scale.stl` | 1 | −6 to 6 cm, mm marks, engraved; print top down |

**Buy:** a 1 inch (25.4 mm) steel ball; two 8 mm steel rods 270 mm long
(the rails); an 8 mm steel shaft 60 mm long and two 608 bearings (the
disc); a 6 mm steel rod 225 mm long (the cylinder's shaft); a flat board
280 × 250 mm (the base, 8 mm or more thick); M3 screws.

**The base.** Mark its middle: the disc's shaft. The cylinder's posts stand
either side at 92 mm along the line through it (their slots on that
line), the rail posts at 128 mm either side, 124 mm behind it, the scale's
legs at 66 mm either side, 102 mm behind, the disc's index 88 mm in
front, and the dial's index 121 mm to the right, 29 mm in front. (`parts/ball-disk.scad` has every size.)

**Assembly.** Press the bearings into the pillar and screw it to the
base; glue the shaft into the disc's hub and drop it into the bearings.
Screw the posts down. Slide the carriage onto the rails and set the rails
in their posts, so the cage is centred over the disc's middle line. Put
the ball in the cage, on the disc. Push the shaft through the cylinder
(glue) and the dial, and lay its ends in the posts' slots: the cylinder
rests on the ball. Check, with the ball at the centre, that the cylinder
doesn't turn when the disc does, and that it turns once for a turn of the
disc with the ball at 1 cm.

**Calibrating.** A printed cylinder is not exactly 20 mm across. Set the
ball at 5 cm and turn the disc 10 times: the dial should read 50 turns.
The cylinder's true radius is 50 / the turns × 10 mm, and every reading
divided by the turns over 50 corrects it. The ball must not slip on the
disc or the cylinder: keep both clean and dry, and if it slips, add weight
to the cylinder (a ring on its shaft, outside the posts).

## Files

| File | What |
|---|---|
| `ball-disk.lua` | The exhibit: the three ways (`BD_WAY`), the tour, the keys |
| `lib/ball-disk.lua` | The problems of each way, y(x), and what each should read (no physics) |
| `lib/ball-disk-test.lua` | Every problem's exact reading against Simpson's sum, its ball within the travel (`lua ball-disk-test.lua`, from `lib/`) |
| `parts/ball-disk.scad` | Every part, for the simulation's drawing and the prints |
| `make-stls.sh` | The STL files, into `stl/` (not kept in git) |
| `make-slate.py`, `slate/` | The slate's lettering (Pillow) |
| `make-sounds.py`, `sounds/` | The ball's rolling, cut from William's recording (numpy, scipy, ffmpeg); `sounds/ambient-*`, its tour recorded for the hall |
| `manual/make-figures.py` | The manual's figures, from the parts file and `lib/ball-disk.lua` (lua, matplotlib, openscad) |
| `MANUAL.md`, `FINDINGS.md` | The manual; the measurements |

Headless: `BD_WAY` (multiply, square, wave), `BD_TOUR=0`, `BD_PROB=n` (a
problem at the start), `BD_TURN` (turns a second), `BD_HZ`, `BD_ITER`,
`BD_MU` (the ball's friction), `BD_LOG=1` (progress), `BD_SNDCAL=1` (each
sound), `BD_FRICTION=slip` (Bullet's friction along the slip, as on an
older bpp: a test).
