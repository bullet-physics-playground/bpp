# The Suanpan

*Babbage's Hall, west bay 1: the Chinese abacus.*

**`MANUAL.pdf`** is the manual: how to work an abacus, every rule with
pictures, multiplying, and the exhibit's keys (`H` opens it, here or in
the hall). This README is the builder's reference.

The first machine on the walk, and the oldest. Seven rods; on each, two
**heaven beads** above the beam (the reckoning bar) and five **earth
beads** below it. A bead counts when it is pushed to the beam: a heaven
bead 5, an earth bead 1. So each rod holds a digit from 0 to 9, the units
on the right, and the abacus a number up to 9,999,999.

Type a number and press Return, and the operator's finger adds it, rod by
rod from the left, as it is done by hand. A slate beside the abacus shows
the number on it, the one being added, the rod the finger is at, and the
rule it is using:

| Rule | When | Example |
|---|---|---|
| direct | there is room on the rod | +3: three earth beads up; +7 = 5 + 2: the heaven bead down, two earth beads up |
| five-complement | not enough earth beads left | +3 = 5 − 2: the heaven bead down, two earth beads away |
| ten-complement | the rod would pass 9 | +8 = 10 − 2: two earth beads away, and carry 1 to the rod on the left |
| ten and five together | taking away 10 − a needs the heaven bead | +6 = 10 − 4, and −4 = −5 + 1: one earth bead up, the heaven bead up, carry 1 |

A pupil learned these by heart: nobody works out 7 + 8 on an abacus. The
rules are in `plan.lua`; `plan-test.lua` checks them against plain
arithmetic (100,000 random sums: all six cases come up and none goes wrong).

## Three ways

In the hall, Tab steps through them (each has its own label on the
lectern); on its own, `SU_WAY` chooses.

**Adding** (the default), as above.

**Taking away** (`SU_WAY=subtract`): the rules backward, rod by rod from
the left.

| Rule | When | Example |
|---|---|---|
| direct | enough on the rod | −3: three earth beads down; −7 = −5 − 2: the heaven bead up, two earth beads down |
| five-complement | not enough earth beads | −3 = −5 + 2: the heaven bead up, two earth beads up |
| ten-complement | not enough on the rod | −8 = −10 + 2: borrow 1 from the rod on the left, then two earth beads up |
| ten and five together | adding 10 − a needs the heaven bead | −7 = −10 + 3, and +3 = 5 − 2: borrow 1, the heaven bead down, two earth beads down |

The borrow is done first, as it is taught. Taking 1 from 2000 borrows
from the thousands rod, through the hundreds and the tens, then fills
them back with nines: 1999.

**Multiplying** (`SU_WAY=multiply`): the modern Japanese method, as in
Kojima's *The Japanese Abacus* (1954). Type 36, X, 4 and press Return:

1. The multiplier, 4, goes on the rods at the left, and the multiplicand,
   36, to its right, leaving two rods free after it.
2. The multiplicand's last digit times each digit of the multiplier,
   from the left: 6 × 4 = 24, said as two digits, is added on the two
   rods just right of the 6. (For the multiplier's second digit, one rod
   further right.) The products are added by the adding rules.
3. The 6 is used: its rod is cleared. Then the same with the 3:
   3 × 4 = 12 on the two rods right of the 3, and the 3 cleared.
4. The product, 144, is on the rods at the right. The multiplier is
   cleared too, so that the abacus reads the product.

The rods are named A to G from the left, and the slate says which one
the finger is at. Seven rods hold up to 99 × 99, or 9999 × 9.

    bpp -f suanpan.lua                  (or walk to it in the hall)
    SU_WAY=multiply bpp -f suanpan.lua

| Key | |
|---|---|
| `0`–`9` | a number (the slate shows it) |
| `Return` | add it (taking away: take it away; multiplying: multiply) |
| `X` | multiplying: times, between the two numbers |
| `A` | taking away: add the number instead, to have something to take away from |
| `Backspace` | its last digit off |
| `C` | clear the abacus: heaven beads up, earth beads down |
| `T` | the tour. Adding: 3, 4, 8, 6, 79 and 1234 added, a rule of its own each, to 1334. Taking away: 2000 set, then 1, 4, 3, 7, 8 and 5 taken away, to 1972. Multiplying: 36 × 4, 23 × 45, 99 × 99 |
| `H` | the manual, `MANUAL.pdf`, opened in your PDF viewer |

The sliders: the beads' friction on their rods, the finger's speed, and the
simulation's speed. Resting the mouse on a bead, the frame, the slate or
the finger says what it is and what the abacus reads.

## What is simulated, and what is the script's

Each bead is a body that slides on its rod (a slider constraint along the
rod; a motor on it at no speed and a small force is the rod's friction, so
a bead stays where it is left). The finger takes hold of one bead and moves
it; that bead pushes the others ahead of it by contact, as a finger does on
a real abacus, and they stop where they meet the beam, the frame or the
beads already there. The beads' value is read from where they are, after
every addition (subtraction, product), and checked against what the rules
say it should be.

The finger, the slate and the reading of the beads are the script's: a
person works an abacus, and the slate is there to show what the person
knows. `FINDINGS.md` has the measurements.

What you hear (`../../lib/sounds.lua`) comes from the physics: a bead
that has moved and comes to rest, against the beam, the frame or its
neighbours, clacks (recorded by William from a real abacus,
`../../sounds/recorded/abacus.m4a`, 2026-12-21: `make-sounds.py` cuts the
bright clacks, six, leaving out the deep thunks; it was the hall's plastic
click), as loud as it was going;
the beads pushed together along a rod, one clack. The finger eases each
bead in, so there is no sudden stop to hear: its coming to rest is the
sound. `SU_SNDCAL=1` prints each. From nearby in the hall you hear a
stretch of the adding tour, recorded (`sounds/ambient-suanpan-*.wav`;
subtracting and multiplying borrow it).

## The parts

Every part is printed but the rods. `./make-stls.sh` makes them, each turned
to lie on the printer's bed (OpenSCAD); all are under 200 mm.

| Part | Print | Notes |
|---|---|---|
| `bead.stl` | 49 | 20 mm across, 12 mm thick, a 3.4 mm hole; any colour darker than the frame |
| `bar-near.stl`, `bar-far.stl` | 1 each | 192 × 12 × 24 mm; blind holes for the rods |
| `bar-side.stl` | 2 | 120 × 12 × 24 mm |
| `beam.stl` | 1 | 168 × 8 × 20 mm, the rods through it |
| `slate-left.stl`, `slate-right.stl` | 1 each | the slate's board and foot, in halves; paint the face with blackboard paint |
| `slate-frame-left.stl`, `slate-frame-right.stl` | 1 each | its frame, in halves |

Buy: seven 3 mm steel rods, 136 mm long (silver steel or stainless).

**Assembly.** Thread the beads on the rods: five, then the beam, then two.
Push the rods' ends into the near and far bars' holes, glue the side bars
between the ends, and glue the beam to the side bars 74 mm from the near
bar's inner face. The beads should slide freely but not fall along a rod
held upright: if they are loose, a 3.2 mm hole holds them better.

## Files

| File | |
|---|---|
| `suanpan.lua` | the exhibit |
| `lib/plan.lua` | the rules for adding, taking away and multiplying, as moves of beads |
| `lib/plan-test.lua` | the rules checked against plain arithmetic (`cd lib; lua plan-test.lua`) |
| `parts/suanpan.scad` | every part's shape |
| `make-slate.py`, `slate/` | the slate's pictures (Pillow), and the rules' words |
| `make-stls.sh` | the STL files (not kept in the repository) |
| `FINDINGS.md` | what was measured |
| `MANUAL.md`, `manual/` | the manual and its figures (`python3 manual/make-figures.py` redraws them from `plan.lua`'s own moves, but for `fig-exhibit.png`, a screenshot) |
