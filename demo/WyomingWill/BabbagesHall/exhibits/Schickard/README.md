# Schickard's Calculating Clock

`README.pdf` beside this file is a typeset copy of it.

**`MANUAL.pdf`** is the manual: turning the dials, the single tooth's
carry, borrowing, 999,999 + 1 and the bell, with pictures, and the
exhibit's keys (`F1` opens it, here or in the hall). This README is the
builder's reference.

Babbage's Hall, west bay 6, facing the Pascaline across the nave. The
adding machine of Wilhelm Schickard's calculating clock (Tübingen, 1623),
six digits, with his carry: the first machine that carried by itself,
nineteen years before Pascal's.

Each digit is a wheel of ten teeth with a dial in front. On the same axle,
in a plane of its own, is **one more tooth**, the single tooth. Once a turn,
as the digit goes from 9 to 0, the single tooth pushes an **intermediate
wheel** round by a tenth of a turn, and the intermediate wheel, meshing
with the next digit's wheel, turns it on by one. The intermediate wheel is
there so the next digit turns the same way round: two wheels meshing turn
opposite ways. Turned back, a digit going from 0 to 9 pushes the
intermediate wheel back, and the next digit borrows one. Past the last
digit the single tooth swings a lever that rings a bell: the machine has
overflowed.

The single tooth carries with the hand's own push. A carry turns the next
digit with it, and that digit's single tooth may carry again, each digit
turning faster than the one before. So 999,999 + 1 turns all six digits at
once, and the hand feels all of them. Pascal's sautoir avoided this by
storing the energy of each carry in a lifted weight. Schickard himself
warned that a single tooth set wrong pushes the next digit on twice.
Bölter, who rebuilt the adder, found a carry over more than three places
hard to push through with a stylus. Here the hand is strong, and the
single tooth's length lies within the narrow range that carries exactly
once every time (`FINDINGS.md`).

## Three ways

Each is a stop in the hall (Tab steps through them); on its own, set
`SK_WAY`.

| Way | `SK_WAY` | The tour |
|---|---|---|
| Adding | `add` | 7; + 8 = 15 (a carry); + 85 = 100 (two carries); + 900 = 1,000 |
| Taking away | `subtract` | 1,000 - 1 = 999 (three borrows); - 99 = 900; - 85 = 815 |
| 999,999 + 1 | `overflow` | 999,999 + 1 = 000,000, six carries at once, and the bell; - 1 = 999,999 |

## Using it

The hand turns one dial on (or back) by n, as a finger would turn the dial
from one number to the next.

| Key | |
|---|---|
| `,` `.` | choose the wheel to the left / right (a brass mark below it) |
| `1` to `9` | turn it on by that much (after `-`: back by that much) |
| `-` `+` | the number keys subtract / add from now on |
| `T` | the tour again |
| `Y` | the part of the tour shown last, again, on its own (from the number it starts at) |
| `N` | the tour's next part, on its own (after the last, the first) |
| `R` | back to 000000 |
| `Z` | slow motion (1/4 speed) on and off |
| `M` | close up, from in front and a little below, on the works of the first three digits (again: back) |
| `F1` | the manual, `MANUAL.pdf`, opened in your PDF viewer (on its own, `H` too) |

The slate behind the machine shows what it reads, what the hand is doing,
and **PUSH**: the most the hand pushed (N cm) while turning the dial. A
plain step is about 7 N cm. One carry is 30 to 40. Three borrows are about
340, and six carries about 860.

The front plate is drawn clear (85%), so the single teeth and the
intermediate wheels show through.

Sliders: `friction` (0.15 to 0.45 checked), `turn rate` (how fast the hand
turns a dial: 0.15 to 0.3 turns a second checked), `speed`.

Environment, for testing: `SK_WAY`, `SK_TOUR=0` (no tour), `SK_PART=n`
(part n of the tour on its own), `SK_FRICTION`,
`SK_RATE`, `SK_RT` (the single tooth's length, cm), `SK_GRIP` (the hand's
greatest push, N cm: 1000), `SK_DEBUG=1` (prints the digits' values after
each step), `SK_EXPORT=1` (rewrites `parts/geometry.scad`), `SK_REST=0`
(never rest). Once the hand is done and nothing moves, the machine stops
stepping until the next key or tour step.

## What is simulated, and what is the script's

- **By contact:** the single tooth on each digit's axle pushes the pins of
  the intermediate wheel. Each detent's ball nose rides on its digit's
  teeth. These are the printed parts' own shapes
  (`lib/schickard-geometry.lua`), in Bullet.
- **The detents:** each digit is held at a number by a PLA leaf spring
  whose ball nose rests in a gap between two teeth. It is simulated as a
  body on a hinge at the leaf's root, turned back by the leaf's own
  stiffness, 3EI/L, worked out from PLA (1 mm thick, 5 mm wide, 25 mm
  long), with its preload.
- **The meshes of the intermediate wheels with the next digits** are held
  as gears hold them, 1:1 and opposite: a gear constraint for their
  speeds, and a stiff spring between their angles for any drift. Their
  teeth are drawn but not collided. With the teeth colliding, their play
  let the wheels wander, and the six-digit carry jammed or carried twice
  (`FINDINGS.md`).
- **Friction:** 0.3 at the contacts (the slider), and a spring washer's
  0.5 N cm on every axle.
- **The hand** is a motor on the chosen digit's axle, steered to where the
  keys put it, at 0.3 turns a second. Its greatest push is 1000 N cm,
  far more than a finger's. The slate's PUSH is the torque the hinge
  reports.
- **The bell** rings when its lever has swung 30 degrees, where the hammer
  meets the bell: the bell is drawn, not collided.
- **What you hear** (`../../lib/sounds.lua`), all from the physics: a
  tick each time a detent's nose falls back into its gap (the hall's
  clock tick and tock, as loud as the nose falls fast: a carry's snap
  ticks louder than a step); a brass click when a single tooth catches a
  pin (the pins' wheel jumping from still); the bell (`sounds/bell.wav`,
  from `make-sounds.py`: a small brass bell made from its modes). From
  nearby in the hall you hear its tours, recorded
  (`sounds/ambient-*.wav`, `../../tools/make-ambient.py`).
- **The script's:** the readings (each digit's angle, to the nearest tenth
  of a turn), the tours, and the slate's words.

2400 steps a second, 200 solver iterations.

## The parts

`./make-stls.sh` (needs OpenSCAD, and bpp to refresh `geometry.scad`)
writes every part into `stl/`, each turned to lie on the bed. Every part
is a single watertight solid. At rest no two parts overlap, the
intermediates' teeth in the next digits' included (checked with
manifold3d).

| Part | Print | Notes |
|---|---|---|
| `digit-a.stl` | 3 | the units, hundreds and ten thousands: the wheel of ten teeth (on the bed), the single tooth's hub and tooth in front of it |
| `digit-b.stl` | 3 | the tens, thousands and hundred thousands: the single tooth behind the wheel (its plane on the bed) |
| `dial.stl` | 6 | glued on the axle's front end, in front of the front plate. Print it light and paint the raised numbers dark |
| `intermediate-a.stl` | 3 | after the units, hundreds and ten thousands: ten teeth, and on a plate in front of them, ten 2 mm pins |
| `intermediate-b.stl` | 2 | after the tens and thousands: the plate and pins behind |
| `bell-lever.stl` | 1 | two pins and the hammer's arm |
| `bell.stl` | 1 | or a small brass bell on a post |
| `detent.stl` | 6 | the leaf springs: PLA, 100% infill, lying on its side; the leaf is 1 mm thick (two 0.5 mm lines), the ball on its end |
| `hanger.stl` | 6 | holds a leaf's root, from the front plate, above the single teeth's reach |
| `front-plate.stl`, `back-plate.stl`, `base.stl` | 1 each | 439 mm long: cut them from 4 mm acrylic or plywood instead (`stl/cut-front-plate.svg`, `cut-back-plate.svg`) |

To buy: 4 mm steel rod (six axles 60 mm, which turn in the plates, and six
short ones for the intermediates and the bell's lever, pressed into one
plate), M3 screws for the hangers, glue.

**Assembly.** Glue each digit on its axle with its wheel 13 to 18 mm in
front of the back plate's front face (the main plane), and the dial on the
axle's front end, its 0 under the pointer when the detent's ball is in the
gap at the top. The intermediates' rods go in the front plate (after the
units, hundreds and ten thousands) or the back plate (after the tens and
thousands, and the bell's lever): each is held from the side of its pins,
because the other side is swept by the next digit's single tooth. Mesh
each intermediate with the next digit so that, with both at 0, a gap
between its pins faces the carrying digit's axle.

**The single tooth's length is the thing to get right**: 41.1 mm from the
axle to its tip. 40.9 to 41.3 mm carried once every time in the
simulation; shorter, the hand stalls in 999,999 + 1; longer, a far digit
carries twice
(Schickard's own warning, `FINDINGS.md`).

## Files

| File | |
|---|---|
| `schickard.lua` | the exhibit |
| `lib/schickard-geometry.lua` | every moving part's shape, the simulation's and the printer's |
| `parts/schickard.scad`, `parts/geometry.scad` | the printed parts (`geometry.scad` is written from the Lua) |
| `make-stls.sh` | the STLs and the plates' outlines |
| `make-slate.py`, `slate/` | the slate's pictures |
| `make-sounds.py`, `sounds/` | the bell's sound; `sounds/ambient-*`: its tours as heard from nearby (`../../tools/make-ambient.py`) |
| `manual/make-figures.py` | the manual's figures (`fig-exhibit.png`, `fig-close.png`: screenshots) |
| `README.md`, `FINDINGS.md`, `MANUAL.md` | and their PDFs (`../../make-pdfs.sh`) |
