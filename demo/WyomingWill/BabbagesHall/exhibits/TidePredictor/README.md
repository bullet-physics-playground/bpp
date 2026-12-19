# Kelvin's tide predictor

`README.pdf` beside this file is a typeset copy of it.

West bay 10 of Babbage's Hall. A crank for each of Boston's twelve largest
tides, turned by gears at its own speed; one cord over their pulleys adds
them up, and a pen on its end draws the tide on moving paper. Set for 0h
GMT on 1 January 2027, it turns three days and checks its line against
NOAA's own predictions.

**Not printable yet.** The other exhibits are made of printed parts, one
OpenSCAD file the single source of their shapes. This one's shapes are
still the simulation's (`lib/gears.lua`, `lib/machine.lua`: gears of convex
hulls, plain cubes and cylinders for the frame); its parts, their files and
how to build it are to come.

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
| H, F1 | the manual, when there is one |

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
  the crank's sine.
- **The cord**, fixed at its left end, goes over each yoke's pulley and
  under a fixed pulley after it, then over the guide and down to the pen.
  A pulley rising d takes up 2d of cord, so the pen rises twice the
  pulleys' heights added up: the tide, at 6.2 cm a metre on the paper.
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

## Files

| File | |
|---|---|
| `tide-predictor.lua` | the exhibit |
| `lib/machine.lua` | everything that moves: drive, cranks, yokes, pulleys, the cord, the pen, the paper |
| `lib/gears.lua` | spur and mitre gears of convex hulls; shafts |
| `lib/constituents.lua` | Boston's twelve, and their trains |
| `lib/astro.lua` | V0 + u and node factors for a date (Schureman) |
| `parts/mitre-hulls.lua` | the mitre gears' hulls (the Differential's) |
| `make-slate.py`, `slate/` | the slate's pictures |
| `sounds/` | the tour's sound, recorded for the hall (`tools/make-ambient.py`) |
| `tests/` | the tests that built it (FINDINGS.md), and NOAA's predictions for 1 to 3 January 2027 |
| `FINDINGS.md` | what was measured, step by step |
