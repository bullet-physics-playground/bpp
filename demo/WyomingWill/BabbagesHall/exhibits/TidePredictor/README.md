# Kelvin's tide predictor

`README.pdf` beside this file is a typeset copy of it.

West bay 10 of Babbage's Hall. A crank for each of Boston's twelve largest
tides, turned by gears at its own speed; one cord over their pulleys adds
them up, and a pen on its end draws the tide on moving paper. Set for 0h
GMT on 1 January 2027, it turns three days and checks its line against
NOAA's own predictions.

Its parts are printed, one OpenSCAD file the source of their shapes
(`parts/tide-predictor.scad`), its numbers written by the simulation
(`parts/geometry.scad`: the gears' outlines, where every shaft, rail and
pulley goes): what you see in the exhibit is drawn from the same file.

## Running it

From bpp's top folder:

```
build/release/bpp -f demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/tide-predictor.lua
```

or in the hall, west bay 10. The tour starts by itself: the cranks set for
the date, the cord and pen settled (2 s), three days turned (72 tide hours,
30 s of the machine at the hand's 0.2 turns a second), then the pen's line
checked against NOAA's hour by hour and its highs and lows against
theirs. The console prints `RESULT tide predictor tour: PASS` when the
pen meets NOAA's tide to 6 cm RMS and its highs and lows to 8 minutes and
6 cm RMS (measured: 3.4 cm; 6 minutes and 2.9 cm).

| Key | |
|---|---|
| Space | the hand turns, or stops (after the tour); on into the year |
| V | close to the paper and the slate (in the hall: Tab after stepping in), and back |
| H, F1 | the manual (`MANUAL.md`, `MANUAL.pdf`) |

Its sound: the main shaft's mitre gears meshing, a soft brass click a
tooth (the hall's `sounds/brass-click-*.wav`), quiet; the hall plays the
tour's recording (`sounds/ambient-tide-predictor-*.wav`) when you are
nearby.

Sliders: `speed` (simulated seconds a real second) and `hand` (the hand's
turns a second; 0.2 is a day in 10 s). It is slow: about 5 s of computing
a second of the machine, so on a screen the hand seems to crawl.

Headless: `TP_TOUR=0` (no tour: the hand turns at once), `TP_DATE`
(`2027-01-01`; another date has no NOAA lines to check against, only the
sum), `TP_HOURS` (the tour's tide hours, 72), `TP_TURNS`, `TP_LOG=1`
(every tide hour printed).

## What it shows

- **The machine** stands against an iron plate: the main shaft along it,
  turned by the hand; at each of twelve columns a pair of mitre gears and
  two pairs of spur gears turn that column's crank at its tide's speed
  (S2's crank, 30 degrees an hour, is the drive's own speed). The cranks
  are laid out smallest first, M2 last, next to the pen.
- **Each crank's pin** runs in a slot across a yoke on a vertical slide;
  the yoke carries the pulley in front, which rises and falls exactly as
  the crank's sine. The crank is hidden behind the yoke, so a red line on
  the pulley's face turns with it, pointing to the pin: each tide's phase,
  and how the columns drift apart. (Only in the exhibit: the pulley itself
  doesn't turn; the cord slides on it.)
- **The cord**, fixed at its left end, goes over each yoke's pulley and
  under a fixed pulley after it, then over the guide and down to the pen.
  A pulley rising d takes up 2d of cord, so the pen rises twice the
  pulleys' heights added up: the tide, at 6.2 cm a metre on the paper.
  The fixed pulleys and the guide turn as the cord runs over them, a red
  line on each.
- **The paper** moves right from under the pen, 1 cm a tide hour, driven
  by the main shaft; ticks each hour along its top (longer each six), a
  line at each midnight (GMT), the red line mean sea level.
- **The slate**: the tide hour, the sea the pen shows, the twelve's sum as
  set (worked out in Lua: what the pen should show), and NOAA's for that
  hour (for the date that has their numbers).

## How it computes, and what the script does

The machine does the adding: nothing in the script tells the pen where to
be except the cord. The gears and cranks are bodies turned by their teeth
and pins alone; the yokes by the pins in their slots, by contact. The cord
is the one thing worked out rather than built: each step a tight string's
length round the pulleys where they are, the pen's slider driving the pen
to where its end hangs, its pull bearing down on the yokes (William's
choice, 2026-12-18: a cord of beads, tried first, stretched by a few per
cent). What the operator did by hand from tables, the script does at the
start (`lib/astro.lua`): each crank's phase for the date (V0 + u minus its
phase at Boston), its length (its node factor that year), and the cord's
fixed end for the season's level of the sea (SA and SSA).

## The constituents

Boston, NOAA station 8443970: amplitude (m), phase (degrees GMT), speed
(degrees an hour), and the gear train from the drive, (a/b)(c/d) turns to
the drive's one (`lib/constituents.lua`; FINDINGS.md has why each).

| | m | degrees | degrees an hour | train |
|---|---|---|---|---|
| M2 | 1.371 | 109.2 | 28.984104 | 21/32 x 53/36 |
| N2 | 0.305 | 76.7 | 28.43973 | 36/31 x 40/49 |
| S2 | 0.208 | 146.2 | 30.0 | the drive |
| K1 | 0.143 | 205.6 | 15.041069 | 17/27 x 43/54 |
| O1 | 0.116 | 187.1 | 13.943035 | 20/29 x 31/46 |
| L2 | 0.068 | 160.4 | 29.528479 | 34/31 x 35/39 |
| NU2 | 0.066 | 84.0 | 28.512583 | 29/34 x 39/35 |
| K2 | 0.059 | 146.1 | 30.082138 | 31/38 x 59/48 |
| P1 | 0.047 | 204.8 | 14.958931 | 27/34 x 27/43 |
| 2N2 | 0.041 | 53.7 | 27.895355 | 23/29 x 34/29 |
| M4 | 0.023 | 29.0 | 57.96821 | 21/24 x 53/24 |
| M6 | 0.029 | 281.3 | 86.95232 | 35/20 x 53/32 |

## Making one

`./make-stls.sh` (needs OpenSCAD; bpp, to write `parts/geometry.scad`
fresh) makes every part into `stl/`, each lying as it prints, the back
plate's outline and holes as `stl/cut-plate.svg`, and runs the checks
that nothing runs into anything: each column's gears and crank against
its frame, its yoke and pulley at both ends of their travel, and each
column against the next. About 15 minutes.

| Part | How many | |
|---|---|---|
| `gear-<name>-a-<n>.stl`, `gear-<name>-bc-<b>-<c>.stl`, `gear-<name>-d-<n>.stl` | one each | each column's train (S2 has none): 1 mm teeth, 5 mm face, glued to their rods |
| `crank-<name>.stl` | one each | the crank's disc: its channel as long as the crank's longest throw over the Moon's 18.6 years |
| `pinblock.stl` | 12 | the crank pin's block, an M3 nut inside, set along the channel by an M3 screw through the rim |
| `yoke-<name>.stl` | one each | the slot the pin runs in, the rails' bosses, the pulley's post |
| `frame-<name>.stl` | one each | the column's frame: two straps, its shafts running in both, the rails' arms (225 mm long: across a 220 mm bed's diagonal) |
| `arm-after-<name>.stl`, `arm-guide.stl` | one each | the fixed pulleys' and the guide's arms, bolted to the frames |
| `pulley-yoke.stl`, `pulley-fixed.stl`, `pulley-guide.stl` | 12, 12, 1 | grooved, on M3 bolts |
| `foot.stl` | 24 | a frame's feet, to the back plate |
| `bearing.stl` | 11 | the main shaft's bearings |
| `pen.stl` | 1 | the pen's carriage, on two rails |
| the Differential's spider gear | 24 | the mitre gears (its `make-stls.sh`) |
| `cut-plate.svg` | 1 | the back plate, 1736 x 400 mm, 6 mm plywood or acrylic |
| `helix-14.stl`, `helix-28.stl` | 1, 1 | the paper's drive: crossed helical gears, 45 degrees, the 14 on the main shaft at the drum, the 28 the drum's (its spigots carry the drum's two parts) |
| `drum-low.stl`, `drum-high.stl` | 1, 1 | the drum, 76 mm across: half a turn in 12 tide hours, 1 cm of paper an hour |
| `bracket-drum.stl`, `bracket-roll.stl` | 2, 2 | the drum's and the paper roll's upright rods, top and bottom, from the plate |
| `standoff.stl` | 4 | the paper's board, off the plate |
| `cut-platen.svg` | 1 | the board the paper runs on, 6 mm plywood |

**To buy:** 5 mm steel rod (the main shaft, 1.7 m, in two lengths joined
at a bearing by a sleeve; each column's three shafts, 40 to 60 mm; the
drum's and the roll's, 300 mm each), 4 mm steel rod (the yokes' rails, 24 at 225 mm; the
pen's two), M3 bolts and nuts (about 120), fine braided line for the cord
(0.3 mm, 4 m), a fine-line pen, a roll of paper 273 mm wide (cut from a
wider roll) on a 20 mm core, and a 30 g clip.

**Setting it for a date:** run the exhibit with `TP_DATE` (or read the
tour's table on the console): each crank's throw (its pin block's distance
from the centre) and its angle at 0h GMT that day, and the season's level
for the cord's fixed end.

**The paper's drive.** The main shaft, carried on past the columns to the
paper's right end, turns an upright drum through a pair of crossed
helical gears (14 and 28 teeth, 45 degrees, the same hand): the drum goes
half a turn in 12 tide hours, and is as far round as the paper goes in a
day, so the paper moves 1 cm a tide hour. The paper comes off a roll on an
upright rod behind its board, round the board's left edge, under the pen,
a quarter of the way round the drum's front, and back past the drum's
right side; a 30 g clip on its end keeps it tight on the drum. Tear the
drawn tide off as it comes.

## Files

| File | |
|---|---|
| `tide-predictor.lua` | the exhibit |
| `lib/machine.lua` | everything that moves: drive, cranks, yokes, pulleys, the cord, the pen, the paper |
| `lib/gears.lua` | spur and mitre gears of convex hulls; shafts |
| `lib/constituents.lua` | Boston's twelve, and their trains |
| `lib/astro.lua` | V0 + u and node factors for a date (Schureman) |
| `parts/mitre-hulls.lua` | the mitre gears' hulls (the Differential's) |
| `parts/tide-predictor.scad` | every printed part, the looks the exhibit draws, the checks |
| `parts/geometry.scad` | its numbers, written by the exhibit (`TP_EXPORT=1`, `lib/export.lua`): do not edit |
| `make-stls.sh` | every part into `stl/`, the plate's outline, the checks |
| `make-slate.py`, `slate/` | the slate's pictures |
| `sounds/` | the tour's sound, recorded for the hall (`tools/make-ambient.py`) |
| `tests/` | the tests that built it (FINDINGS.md), and NOAA's predictions for 1 to 3 January 2027 |
| `FINDINGS.md` | what was measured, step by step |
| `MANUAL.md`, `manual/` | how to work it; its figures (`manual/make-figures.py`, from the parts, `lib/astro.lua` and a tour's log, `manual/tour-log.txt`) |
