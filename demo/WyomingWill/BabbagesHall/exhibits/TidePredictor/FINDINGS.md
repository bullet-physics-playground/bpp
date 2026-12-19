# Kelvin's tide predictor: what was measured

West bay 10. Built up from its riskiest part (2026-12-18): the summing
cord first, then one gear train with meshing teeth, the whole drive, the
cranks and cord, the date and the paper; then the exhibit
(`tide-predictor.lua`, `README.md`) and its printed parts.

## The machine

William Thomson's first tide-predicting machine (1872, built by A. Légé &
Co.; in the Science Museum, London) adds ten tidal constituents. Each has
a shaft with an overhead crank carrying a pulley, the crank's radius set
to the constituent's range at the port; a wire (cord, catgut) is fixed at
one end, passes alternately over and under the pulleys, and carries a pen
at the other, which draws on paper moved by the same crank. The lower
row's pulleys are set half a turn out of phase, so the pen moves exactly
twice the sum of the pulleys' motions. Edward Roberts chose the gearing,
good rational approximations to the constituents' speeds. It drew a
port's tides for a year in about four hours. The over-and-under wire was
Beauchamp Tower's suggestion (1872).

Sources: the Science Museum Group's record (object 1876-1129); Wikipedia,
"Tide-predicting machine"; Tony Phillips, "The Mathematics of Tides III"
(AMS Feature Column); IEEE Spectrum, "Lord Kelvin and His Analog Computer"
(2024).

## The summing cord (tests/cord-test.lua)

bpp has no rope (MACHINES.md, "Rope"). The cord is beads joined by ball
joints, sliding over frictionless pulleys. In the test, N pulleys stand
2R apart across, the odd ones in an upper row and the even in a lower
(clear of each other at their nearest), so every run of cord between them
is vertical; each pulley is driven up and down on a slider by its own sine
(amplitude 2 cm; periods 3 to 8 s), its amplitude growing from 0 over the
first second. The cord is fixed below the first, passes over and under
them all, over a fixed guide pulley and down to the pen, 30 g on a
vertical slider. A pulley moving up d (a lower one down d) takes up 2d of
cord, and the pen rises 2d. Measured: the pen's height against twice the
sum of the pulleys' measured movements, after the first 2 s; the error's
steady part (a zero, which a datum mark sets) and its wobble (what a
reading suffers). Pulleys 1.5 cm in radius; 2400 steps a second.

| Pulleys | Bead radius | Passes | Beads | Cord | Wobble (RMS) | Swing | Computing |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 4 | 0.2 cm | 100 | 302 | 20 g | 0.14 cm (stretch 0.6 to 1.1%) | 16 cm | 4.1x real time |
| 4 | 0.3 | 100 | 204 | 20 g | 0.21 | 16 | 2.9x |
| 4 | 0.3 | 200 | 204 | 20 g | 0.21 | 16 | 5.3x |
| 4 | 0.3 | 100 | 204 | 60 g | 0.21 | 16 | 3.1x |
| 4 | 0.3, 60 s | 100 | 204 | 20 g | 0.22 (steady over the minute) | 16 | 3.0x |
| 8 | 0.3 | 100 | 323 | 20 g | 0.36 | 32 | 5.2x |
| 10 | 0.3 | 100 | 383 | 20 g | 0.53 | 40 | 6.4x |
| 10 | 0.4 | 60 | 291 | 20 g | 0.87 | 40 | 3.5x |

So the cord adds: the pen follows twice the sum to about 1.3% of its
swing, steadily, with ten pulleys. No bead left its pulley (none came
inside a rim by more than 0.001 cm). More solver passes and a heavier
cord didn't help; smaller beads steadied the wobble a little, at more
cost.

**Threads won't help this one.** Bullet's threads (bpp's `setThreads`,
in a build with them) solve separate islands at once, and the cord ties
every pulley into one island: as the domino adder's falling chain, where
threads made it slower (16.3 s against 11.5; HANDOFF.md, section 7).
`CT_THREADS=n` tries it, in a bpp built with threads (this workspace's
isn't).

## The gear trains (tests/gear-ratios.c, tests/gear-train-test.lua)

**The ratios.** The drive turns once in 12 hours (S2's speed, 30 degrees
an hour), and each constituent's shaft is driven from it by two pairs of
gears, (a/b)(c/d) turns to one, chosen by searching every train of 17 to
60 teeth (`gear-ratios.c`). Over a week of tides, the worst (M2's) drifts
0.05 degrees from its constituent's phase:

| | M2 | N2 | S2 | K1 | O1 | L2 | NU2 | K2 | P1 | 2N2 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Train | 21/32 x 53/36 | 36/31 x 40/49 | the drive | 17/27 x 43/54 | 20/29 x 31/46 | 34/31 x 35/39 | 29/34 x 39/35 | 31/38 x 59/48 | 27/34 x 27/43 | 23/29 x 34/29 |
| Ratio error | 9.4e-6 | 1.2e-6 | 0 | 5.5e-6 | 4.7e-7 | 1.9e-6 | 7.7e-7 | 3.3e-6 | 2.0e-6 | 2.8e-7 |
| A week, degrees | 0.046 | 0.006 | 0 | 0.014 | 0.001 | 0.010 | 0.004 | 0.017 | 0.005 | 0.001 |

With up to 120 teeth every train is within 1e-6, and with up to 40 within
5e-5 (0.24 degrees a week): 60 is plenty.

**The teeth.** One train with meshing spur teeth (`gear-train-test.lua`):
each gear a compound of convex hulls, as the Differential's, its body a
32-sided disc at the root circle and one hull a tooth, involute flanks
worked out in Lua (module 1 mm, 20 degrees' pressure angle, 5 mm wide,
each tooth thinner by a backlash). The drive turned by its hinge's motor
at 0.2 turns a second (a day in 10 s); the output loaded like a crank
pulled by the cord (60 kg cm^2/s^2, 30 g on 2 cm, swinging by half as it
turns). 2400 steps a second, 20 solver passes, friction 0.1. Measured,
the output's turns against (a/b)(c/d) times the drive's:

| Train | Backlash | Load | Over 20 s |
| --- | --- | --- | --- |
| 14/24 alone | 0.1 mm | none | meshes (0.1 degree) |
| 53/32 alone | 0.1 mm | none | meshes (0.02 degree) |
| 24/24 x 24/24 | 0.1 mm | none | meshes (0.4 degree) |
| 14/24 x 53/32 | 0.1 mm | none | jams at 0.17 turns |
| 14/24 x 53/32 | 0.2 mm | none | meshes (0.5 degree) |
| 14/24 x 53/32 | 0.2 or 0.3 mm | 60 | jams at once |
| 21/32 x 53/36 (M2) | 0.1 mm | 60 | jams at once |
| **21/32 x 53/36 (M2)** | **0.2 mm** | **60** | **meshes: lags a steady 0.76 degree (the backlash, taken up by the load), wobbles 0.12 RMS; 0.37 s of computing a second** |
| **17/27 x 43/54 (K1)** | **0.2 mm** | **60** | **meshes: lags 0.50, wobbles 0.07** |

So the teeth hold a train's ratio, with 0.2 mm of backlash (about what a
printed gear has) and no gear under 17 teeth. With these teeth a 14-tooth
pinion would need undercutting, as a real one is cut, and its mate's tips
jam on it under load. A lag of 0.76 degrees on M2's shaft is 1.6 minutes
of its tide: the pen draws M2's wave 1.6 minutes late, steadily, which a
reading cannot see.

On the way: a gear on the second layer whose face touched a gear of the
first (c over a, both ending at z = W) locked the two by friction; the
layers now stand 1 mm apart. And two things of bpp's Lua binding: a
compound holds at most about 50 children (luabind's `add_dependency`
asserts past it), so a gear's teeth go in compounds of 16; and a
compound takes its child's bounds when the child is added, so each group
is filled first.

**What ten trains will cost.** One train, 0.37 s a second; ten, about
3.7 s; the cord, about 6.4 s; so the whole machine about 10 times slower
than real time, here. A tour of a few days of tides, at a day in 10 s,
would take some minutes.

N2's train was 38/43 x 59/55 at first (5.7e-7): it jams. Its 59/55 pair
jammed as a second stage in every test (behind 21/32 too, loaded or not,
with the layers 1 cm apart), though 59/55 alone meshes, and so do 53/36,
59/48, 55/55, 50/50, 45/45, 59/30 and 30/59 behind 21/32. Not found why;
N2 now has 36/31 x 40/49 (1.2e-6, 0.006 degrees a week), which runs.

## The whole drive (tests/drive-test.lua, lib/gears.lua)

How one crank reaches ten trains along the machine: a **main shaft**
runs along it (x), turned by the hand once in 12 hours, and at each of
the ten columns (8 cm apart) a pair of the Differential's 16-tooth mitre
gears (`parts/mitre-hulls.lua`, copied from it) turns the column's shaft
(along z). S2's crank is on that shaft; the other nine go up their column
through their two pairs of spur gears to the crank's shaft. A row of
equal spur gears passing the drive along would add up their backlash, the
last column lagging some ten meshes'; one shaft doesn't. No cord yet:
each crank shaft carries the load of its pulley pulled down by the cord's
two runs, 2T on the crank pin (T a 30 g pen's weight): a torque turning
one way, then the other, each half turn. The cranks' radii: Boston's
amplitudes at 3.1 cm a metre (M2's 4.25 cm, 2N2's 1.3 mm), so the pen
swings about 15 cm either way at most. The mitres must meet half a tooth
apart (11.25 degrees): at 0, the column's shaft jumps half a tooth as it
starts. Over 20 s (four turns of the main shaft), each crank's turns
against its ratio times the main shaft's:

| | M2 | N2 | S2 | K1 | O1 | L2 | NU2 | K2 | P1 | 2N2 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Lag, degrees | +0.19 | +0.05 | 0.00 | +0.10 | +0.05 | -0.01 | 0.00 | -0.06 | +0.06 | +0.02 |
| Wobble, RMS | 1.19 | 0.51 | 0.03 | 0.68 | 0.50 | 0.57 | 0.66 | 0.74 | 0.41 | 0.88 |
| Largest | 4.1 | 2.2 | 0.07 | 2.4 | 1.6 | 2.0 | 1.9 | 3.3 | 1.3 | 2.7 |

So every crank keeps its constituent's speed, none slips a tooth (a
tooth of M2's 36-tooth gear is 10 degrees). The wobble is the backlash
taken up one way, then the other, as the cord's pull on the crank turns
over each half turn (S2's, through the mitres alone, hardly moves). On
the pen, M2's 1.2 degrees on its 4.25 cm crank is about 0.2 cm in 30.
The drive costs **6.5 s of computing a second** here (2400 steps a
second, 20 passes). Before the main shaft had its true inertia (below),
1200 steps with 40 passes was cheaper (3.9 s) and worse (M2's wobble 7.4,
largest 33: slipping), and 40 passes at 2400 no better: not tried since. With the cord (6.4 s), the machine would run about 13 times
slower than real time, here: three days of tides at a day in 10 s, about
6.5 minutes.

**The main shaft needs its true inertia across its length.** At first it
had only its mitres' own (each 0.06 kg cm^2): 72 cm long, it wobbled on
its hinge under the ten columns' pushes, worst at its ends: there the
columns slipped teeth (M2 lagging 21 degrees and wobbling 7, N2 67 and
36), and a lighter pen made it worse, not better. Counting each mitre's
mass at its distance from the middle (`GR.mitre`), every column runs.

## The cranks, pulleys and cord (tests/machine-test.lua, lib/machine.lua)

The whole moving machine: the drive above, each crank carrying its pulley
on its pin (turning on it, as Kelvin's), a fixed pulley below between the
columns, the cord of beads (0.3 cm, 20 g) fixed at its left end, over and
under them all, over a guide and down to the pen (30 g on a vertical
slider). Measured over 10 s (22 tide hours, the hand at 0.2 turns a
second), after 2 s with the hand held still while the cord and pen settle:
the pen's rise against twice the rise of the pulleys' centres as they are
(the **cord's error**), against the change in a tight string's length
round the pulleys where they are (the **string error**: the cord's own
stretch and sway, leaving out the lean of its runs), and against the tide
the gears should make (the **whole error**). 2400 steps a second, 50
passes unless said. The pen swings about 11 cm either way with all ten.

| Columns | Pulleys | Order | Cord's error, RMS (largest) | String error | Whole | Computing for 10 s |
| --- | --- | --- | --- | --- | --- | --- |
| M2, S2 (100 passes) | on the cranks | | 2.15 cm (4.7) | 1.03 | 2.32 | 45 s |
| M2, S2 (100 passes), fixed pulleys 20 cm lower | on the cranks | | 0.87 (1.9) | 0.55 | 0.99 | 74 s |
| M2, S2 (100 passes) | slotted yokes | | 0.52 (1.3) | 0.53 | 0.63 | 44 s |
| all ten | on the cranks | M2 farthest from the pen | 5.2 (10.2) | 5.1 | 5.2 | 153 s |
| all ten | slotted yokes | M2 farthest | 6.8 (13.6) | 6.8 | 6.8 | 159 s |
| all ten | on the cranks | **M2 nearest the pen** | 1.49 (3.8) | 1.73 | 1.52 | 154 s |
| all ten | slotted yokes | M2 nearest | **0.82 (1.9)** | 0.80 | 0.84 | 161 s |
| all ten, 100 passes | slotted yokes | M2 nearest | 1.06 (3.1) | 1.04 | 0.99 | 231 s |
| all ten, cord 200 g, pen 100 g | slotted yokes | M2 nearest | 1.22 (4.0) | 1.20 | 1.26 | 164 s |

What these say:

- **Kelvin's pulley on its crank leans its runs.** Swinging sideways
  A sin(psi) as it rises, the pulley tilts the two runs from it, and their
  lengths change by about the square of that over the run's height. With
  M2's 4.25 cm crank and runs about 10 cm long, about 1 to 2 cm on the
  pen (the cord's error less the string error, M2 and S2). Kelvin's own
  machines had long runs (his shafts in an upper and a lower row, the
  cord between); here the runs are short, and making them longer (the
  fixed pulleys 20 cm lower) halves the error but doubles the cord. The
  later machines (the US Coast Survey's No. 2, Doodson-Légé's) moved each
  pulley on a vertical rod, its crank pin running in a slot across it (a
  slotted yoke, or Scotch yoke): exactly a sine, nothing leans.
  `MT_YOKE=1` (`opts.yoke`) builds them: the pulley on a vertical slide,
  behind it a slot of two bars, 0.2 mm of play, the pin running between
  them by contact as the gears' teeth.
- **The cord stretches where it must drag furthest.** All cord a pulley
  takes up comes from the pen's end, over every pulley between; with M2
  at the far end, rising, it stretched the first 50 beads by a fifth
  (22%) instead of drawing cord through nine pulleys. Laid out smallest
  first, M2 nearest the pen, the stretch is even along it (1.3 to 2.8%)
  and the error a sixth to an eighth as big. It still varies with the
  pull, by about half a percent of 320 cm: the 0.8 cm left, on a swing of
  11. More passes, or a heavier cord and pen, didn't help.
- **The beads must be kept in the pulleys' plane.** Free, they walked off
  the pulleys' faces in some runs (errors of 35 to 88 cm); held there
  (`setLinearFactor` 1,1,0, turning only about z), never.
- **Let it settle before turning.** The pen, dropped onto a cord laid
  tight, sinks and bounces for over a second; taken from there, its
  datum was 1.7 cm out.
- **A pulley turning on its pin, or fixed to the crank** (the crank's
  friction dragging the cord): no difference measured. It turns, as
  Kelvin's ("a pulley pivoted on a parallel axis").
- **bpp hands back a body's own position**: `getCenterOfMassPosition()`
  kept and compared later has moved with the body. Copy it.
- **A pin in a slot as one 6-DoF constraint** (free along the slot and
  about z) didn't hold here, at 60 or 2400 steps a second: the yoke flew
  off. Two bars and contact do.

So, with the yokes, the pen follows the pulleys to about 0.8 cm RMS (2
at worst) on its 11 cm either way, about 7%; the whole machine draws the
tide to the same. And it is slow: 16 s of computing a second of the
machine here, a day of tides in 10 s costing 2.7 minutes.

## The calculated cord, on slotted yokes (William, 2026-12-18)

William chose the yokes, and the cord calculated rather than beads; both
are now the defaults (`MT_YOKE=0` and `MT_CORD=beads` bring back the
others). The cord is a tight string round the pulleys where they are
(`MC.cordGeom`), its length fixed at the start: each step the pen's
slider drives the pen to where that string's end hangs, and the string's
pull (the pen's weight, on both sides of each pulley) bears down on the
yokes. Nothing stretches; the gears, cranks, slots and yokes are as before,
all by contact. `MC.stringPoints()` gives the string's points to draw it
(its polyline 320.7 cm against its 321.0).

All ten, 10 s (22 tide hours), 50 passes:

| Steps a second | Pen against the pulleys, RMS (largest) | Whole error (the tide) | Computing for 12 s (2 settling) |
| --- | --- | --- | --- |
| 2400 | 0.03 cm (0.36) | 0.18 (0.58) | about 120 s |
| **1200** | 0.04 (0.15) | **0.16 (0.47)** | 61 s |
| 600 | 0.06 (0.18) | 0.38 (0.81) | 31 s |
| 2400, 20 passes | 0.05 (0.22) | 0.51 (0.99) | 104 s (two runs sharing) |

The pen now follows the pulleys to a few hundredths of a centimetre; what
is left, 0.16 cm RMS on a swing of 11 cm either way (1.5%), is the drive:
gears' backlash and lag, and the pins' play in their slots. 1200 steps
a second is as good as 2400 and half the cost, so it is the test's
default now. Still about 5 s of computing a second of machine here (two
cores); at 600 steps, about 2.6, at twice the error.

## Set to a date, drawing on paper (tests/noaa-test.lua, tests/paper-test.lua)

**The date.** `lib/astro.lua` works out, for any moment, each
constituent's V0 + u (its argument at Greenwich) and node factor f, by
Schureman's formulas (the Moon's and Sun's longitudes, the lunar perigee
and node, Meeus's polynomials); `opts.date` sets each crank to V0 + u -
kappa and its length to f times the amplitude, as Kelvin's operator did by
hand from tables. For 0h UT, 1 January 2027: M2 167.5 degrees, f 0.971;
K2's f only 0.519, L2's 1.275 (the Moon's node near its extreme).

**NOAA.** Their predictions for Boston for 1 to 3 January 2027 (hourly,
and highs and lows, metres from mean sea level, GMT; theirs sum 37
constituents) are kept in `tests/noaa-boston-2027-01-01.csv` and
`tests/noaa-hilo-2027-01-01.csv`. The sum of our ten against them
(`lua tests/noaa-test.lua`, plain Lua): hourly 5.7 cm RMS, 11.8 at worst;
highs and lows about 10 minutes late (6 to 14) and 6.8 cm RMS in height,
the lows too shallow by 5 to 9 cm. Every high and low late and the lows
shallow is the shape of the shallow-water tides we leave out, M4 above
all (Boston's is several cm; Kelvin's own machines carried it). The
astronomy is right: a wrong V0 + u would put them hours out, not minutes.

**The paper.** `MC.paper()` and `MC.paperFrame()`: a strip to the right
of the pen moved by the main shaft, 1 cm a tide hour (Kelvin's ran round
a drum on the same shaft), the pen dotting it every 0.15 cm of line.
`tests/paper-test.lua`: the whole machine set to the date, the hand
turning three days (72 tide hours in 30 s), at each whole hour the sea the
pen shows (from where it stands with every pulley at its crank's height)
against the ten's sum and against NOAA:

| | RMS, cm of sea (on the pen) | Largest |
| --- | --- | --- |
| The pen against the ten's sum | 1.9 (0.12) | 5.5 |
| The pen against NOAA | 5.4 (0.33) | 11.8 |
| The ten's sum against NOAA (no machine) | 5.7 | 11.8 |

177 s of computing for the 32 s. So the machine draws its own sum to
under 2 cm of sea, and NOAA's tide to what ten constituents allow.

## M4, and what else the ten leave out (tests/noaa-test.lua NT_ADD)

M4 is M2's first overtide: in shallow water the crest of M2's wave runs
faster than its trough and the bottom drags the fast water harder, so the
rise grows quicker than the fall; the distortion repeats with M2, so it
is sines at whole multiples of M2's speed: M4 at twice it, M6 at three
times, MS4 and MN4 mixing M2 with S2 and N2. Their V0 + u is the sum of
their parents', their node factor the product (f(M2)^2 for M4).
`lib/astro.lua` now gives M4, M6, M8, MS4, MN4, and the Sun's seasonal SA
and SSA (once and twice a year); `NT_ADD` adds any of them to the ten's
sum, with NOAA's harmonic constants for Boston (M4 0.023 m at 29.0
degrees, M6 0.029 at 281.3, SA 0.049 at 136.3, SSA 0.022 at 97.5, MS4
0.009, MN4 0.011, M8 0.006). Against NOAA, 1 to 3 January 2027:

| Added to the ten | Hourly RMS (largest) | Highs and lows: time RMS | Height RMS |
| --- | --- | --- | --- |
| nothing | 5.7 cm (11.8) | 10 min | 6.8 cm |
| M4 | 5.6 (9.9) | 10 | 5.6 |
| M6 | 5.3 (10.4) | 4 | 6.8 |
| M4, M6 | 5.3 (9.3) | 3 | 5.4 |
| M4, M6, M8, MS4, MN4 | 5.2 (9.2) | 3 | 5.3 |
| SA, SSA | 3.6 (7.4) | 10 | 3.3 |
| M4, M6, SA, SSA | 2.9 (7.4) | 3 | 2.6 |
| all seven | 2.7 (6.5) | 3 | 2.6 |

At Boston M4 is small; it is **M6** that puts the highs and lows 10
minutes late (it moves them by minutes, M4 by height). **SA and SSA**,
the sea's seasonal level, lower it 4.5 cm in early January: over a few
days, a constant (SA turns a degree a day), so a datum set by the date
rather than a crank. Two more cranks would be M4 at 1.9323 times the
drive and M6 at 2.8984 (`tests/gear-ratios.c`): 21/24 x 53/24 and 35/20 x
53/32, both meshing in `tests/gear-train-test.lua` (steady lag 1.5 and
1.1 degrees, wobble 0.2). At 3.1 cm a metre their cranks would be 0.07 and
0.09 cm, against a pen that follows its own sum to 0.12 cm RMS.

## Twelve cranks and the season (William, 2026-12-18)

M4 and M6 are now cranks eleven and twelve (`lib/constituents.lua`,
trains 21/24 x 53/24 and 35/20 x 53/32), laid out at the far end with the
smallest; the season's level (SA and SSA at the date, -4.5 cm in early
January) sets the cord's fixed end (`MC.datum`), as an operator would
screw it up or down. The drive with twelve (`tests/drive-test.lua`): M4
and M6 turn true (lag 0.3 and 0.4 degrees) but wobble 2 degrees RMS,
light and fast; on cranks of 0.07 and 0.09 cm that is nothing.

`tests/noaa-test.lua` now sums what the machine does (the twelve and the
season): 2.9 cm RMS against NOAA, highs and lows 3 minutes and 2.6 cm.
`tests/paper-test.lua` now finds the highs and lows the pen drew (a
parabola through its line near each of NOAA's):

| Three days, 1 to 3 January 2027 | Ten cranks | Twelve and the season |
| --- | --- | --- |
| The pen against its own sum, RMS (largest), cm of sea | 1.9 (5.5) | 2.3 (6.8) |
| The pen against NOAA | 5.4 (11.8) | **3.8 (9.1)** |
| Highs and lows the pen drew: time against NOAA's | (the sum: 10 min) | **4 min** (0 to 8) |
| Highs and lows: height | (the sum: 6.8 cm) | **2.9 cm** |
| Computing for 32 s | 177 s | 210 s |

What is left is mostly the machine's own play (2.3 cm of sea, 0.14 cm
on the pen) and the 25 small constituents NOAA has besides.

## The printed parts, and an open frame (William, 2026-12-19)

In the simulation the shafts turn on hinges in the air; a machine needs
them held. William chose an open frame (option 2 of three: a second plate
would hide the gears; shafts held only from the back plate, too weak):
each column a frame of two straps, rear and front of its gears, its three
shafts running in both, standing off the back plate on two feet; the
yokes' rails held by the frame's arms; the fixed pulleys on arms from the
frames. Room for it moved the cord's plane 1.5 cm forward (ZF 8 to 9.5 cm
from the shafts' axes): nothing else in the physics changed, and the tour
still passes (the pen against NOAA's tide 3.8 cm RMS, its highs and lows
5 minutes and 2.5 cm).

Things the parts had to answer:

- **The middle and crank shafts can't reach the back plate**: the main
  shaft's mitre and the column's own fill the way. Hence the rear strap,
  just in front of the column's mitre (3 mm clear of the main shaft's).
- **The fixed pulleys can't stand on studs from the back plate** either:
  most sit within 15 mm of the main shaft's line. They hang on arms from
  the frames.
- **No room for hubs** between the straps: the gears are glued to their
  rods, as the Differential's are.
- **A crank's length changes with the year** (its node factor: L2's from
  0.6 to 1.4 of its mean, K2's to 1.3), as Kelvin's operator's did. Each
  crank is a disc with a channel across its face, its pin on a block that
  an M3 screw through the rim sets along it; the channel is as long as
  the crank's longest throw from 2020 to 2039 (M2's 44 mm; M4's and M6's
  under a millimetre).
- **Checked**: `make-stls.sh` intersects each column's frame with its gears
  and crank (each as a disc, so any angle), and with its yoke and pulley
  at both ends of their travel, and each column with the next: all
  empty. A test with the crank disc moved into the strap does come out
  full: the check sees an overlap.

The exhibit draws itself with the same parts (`look_*` in the SCAD file):
bpp draws a body by the object it was added with, so each drawn mesh
follows its body (`MC.follow()`), the body holding a speck of an object.
OpenSCAD makes them the first time; bpp keeps them after (under a
second). At first each body's look was one mesh, its parts joined, and
OpenSCAD joining them took most of 9 minutes (the still parts alone 143 s,
the main shaft's twelve mitres 90): the repository's smoke test gives a
demo 5 minutes, and failed it (GitHub's "Build and test", 2026-12-19).
Now each part is a mesh of its own, placed and followed in the body's
frame (`MC.addFollower`: a gear of so many teeth, a mitre, a pulley made
once and placed many times, never joined): 2 minutes from nothing. `TP_LOOKS=0`: plain shapes. A drawn
mesh's position can't be read back in bpp (`obj.pos` gives nothing), so
the fixed pulleys keep theirs.

## Resting (William, 2026-12-19: the mouse stayed slow after the tour)

The exhibit never came to rest after its tour, so the window stayed as
busy as while it ran. Stopped, the hand's motor at no speed let the
cord's pull walk the main shaft back about a degree a second (the
solver's give, step on step), and the pen's slide dithered a millimetre
a second: never still by the test of speed. Now a stopped hand holds the
shaft where it is (the hinge's limits shut on its angle: a hand on the
crank), let go again when it turns (not during the tour, which starts as
it always has); rest is judged by how far the shaft and pen go in half a
second (under 0.0005 turns and 0.5 mm), not how fast; and at rest it
draws nothing again. It rests half a second after the tour, and after
Space stops the hand.

## The paper's drive (2026-12-19)

The simulation moved its paper 1 cm a tide hour by the main shaft's turns;
a machine needs something to do it. The ways that didn't fit:

- **A drum turned by mitre gears** off the main shaft: a mitre pair needs
  the two axes to meet, so the upright drum's axis would cross the main
  shaft's line, inside the paper's height (the main shaft runs at 20 cm,
  the paper from 1.5 to 29), and a 60 mm mitre gear on the drum's axis
  sticks out through the paper's plane.
- **A worm**: too slow a ratio, for a drum that must go half a turn to
  the main shaft's one.

What does: **crossed helical gears**, 45 degrees, the same hand, whose
axes pass each other 44.8 mm apart without meeting: 14 teeth on the main
shaft, 28 on the drum's upright rod, which stands that far in front of
the main shaft. The drum (76 mm across, its front in the paper's plane)
is made in two parts either side of its gear, with a 40 mm gap round the
main shaft's line; the paper runs over the gap. Half a turn of the drum
to the main shaft's one makes its round 24 cm: the paper goes 12 cm for
the main shaft's 12 hours. The paper comes off a roll behind its board,
round the board's left edge; the board is 1 mm behind the paper (the
first try put it in front, and the board hid the paper). The main shaft
is carried on 4 more bearings to the drum; the back plate grows to 1736 mm.

Checked (`make-stls.sh`, each empty): the drum, turning, against its
brackets, the board, its posts, the bearings and the roll; the main
shaft's helical gear against the same; the roll against the main shaft.
The simulation's physics doesn't change: the drum is drawn turning with
the main shaft (half its turns), as the paper is moved.

## Choices (William, 2026-12-18)

- **Kelvin's tide predictor**, next (asked twice: the first answer was
  recorded before he had chosen).
- **All ten constituents**, as Kelvin's (William: "could we use [threads]
  for the full machine?"; threads won't help, but ten run at about 6.4x
  real time).
- **Boston** (NOAA station 8443970): plain twice-daily tides with a large
  range and a strong spring-neap cycle. Its ten largest that aren't a year
  long, from NOAA's harmonic constants (amplitude m, phase in degrees GMT,
  speed in degrees an hour):

  | | M2 | N2 | S2 | K1 | O1 | L2 | NU2 | K2 | P1 | 2N2 |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Amplitude | 1.371 | 0.305 | 0.208 | 0.143 | 0.116 | 0.068 | 0.066 | 0.059 | 0.047 | 0.041 |
  | Phase | 109.2 | 76.7 | 146.2 | 205.6 | 187.1 | 160.4 | 84.0 | 146.1 | 204.8 | 53.7 |
  | Speed | 28.984104 | 28.43973 | 30.0 | 15.041069 | 13.943035 | 29.528479 | 28.512583 | 30.082138 | 14.958931 | 27.895355 |

  The annual and semi-annual (SA 0.049, SSA 0.022) are left out: a tour
  draws days, not a year. M2 is more than four times the next, so its
  pulley swings widest. The pen's curve will be checked against the same
  sum worked out in Lua, and against NOAA's own predictions for the days
  drawn (which add every constituent and the year's node factors).
- **Gear trains with meshing teeth**, as the Differential's (teeth as
  compounds of convex hulls, README "Gear contact"): the most honest, and
  the heaviest, with ten trains. Each train's ratio a good approximation
  to its constituent's speed against M2's, as Roberts chose them. To be
  measured first on one train: whether the teeth hold the ratio, and what
  they cost.
- **Each pulley carried on its crank**, as Kelvin's, so it swings sideways
  too: a small error, as in the original, to be measured.
