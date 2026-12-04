# More ways to write

*A study for Babbage's Hall, 2026-11-28: a kit of parts, Kempe's "Bill",
turning arms on gears, and one crank with several pens.*

The linkages that write (west bay 5) found each letter's linkages by
search. This study looks at three other ways to make a pen write. Each
is measured against the same letters and the same three tolerances:
**sloppy**, **ok** and **very good** (every point within 8%, 4% and 2%
of the letter's height, both ways, as in the exhibit).

| | how it is made | the alphabet, very good | "Bill" | what it shows |
|---|---|---|---|---|
| **Search** (built) | a computer tries linkages | 426 bars, 75 pens | (not tried) | any small linkage that works |
| **A kit of parts** | five textbook parts, sized by formula | 404 bars, 79 pens | — | the parts are exact; one design serves every letter |
| **Kempe's way** | bars only: reversors, adders, braces | — | 265 bars (117 unbraced) | any curve, by bars alone, but fragile |
| **Turning arms on gears** | a Fourier series, one arm per term | 192 arms | 16 arms (ok) | any curve, robust, few parts |
| **One crank, several pens** | one linkage, a pen on each of several links | 15 letters within sloppy, from 4–10 bars each | — | a whole letter from one small linkage |
| **Search, cursive** (§6) | the exhibit's way on a cursive a–z | 756 bars, 161 pens | — | every cursive letter, split fine enough |
| **William's cam** (for "Daisy", §5) | one printed part | — | — | Daisy within 0.4%, closer than all the rest |

## 1. A kit of parts

**Yes: five standard parts draw every capital.** Each stroke splits at
its corners into straight pieces and circular arcs. The alphabet has 64
straight pieces and 11 arcs, plus the O's and Q's ellipse. Each piece
gets a pen on its own small linkage, all cranks on one shaft, as in the
exhibit.

![The parts, each a real design with its pen's path.](fig-kit-parts.png)

| part | bars | draws | limits |
|---|---|---|---|
| **rocker** (a crank-rocker, the pen on the rocker) | 4 | an exact arc | up to 105° (transmission ≥ 35°) |
| **rocker as a flat arc** | 4 | a line, as an arc of radius R | sagitta l²/8R within the tolerance, R ≤ 4 heights |
| **Chebyshev's line**, driven by a crank-rocker | 6 | a straight line | within 0.25% of its travel; its rocker swings 53° |
| **six-bar arc** (a rocker drives a second four-bar) | 6 | an exact arc | up to 191° (≥ 35°): the half circles |
| **eight-bar arc** (a third stage) | 8 | an exact arc | up to 280° (≥ 25°): the C, the S halves |
| **oval** (a four-bar coupler curve) | 4 | the O's ellipse | within 2% (the search's own) |

**The findings:**

- **The kit nearly matches the search.** At very good it uses 404 bars
  against the search's 426, and every part is exact or within 0.25%. At
  sloppy the search wins (314 against 346), because it spends the
  tolerance and the kit does not. In effect, the search rediscovered
  textbook parts.
- **Exact straight lines cost more than one would think.** The fewest
  bars that draw an exact line are six: Hart's inversor. It needs its
  rocker to swing about ±130°, so driving it from one crank takes a
  six-bar in front, ten bars in all. Chebyshev's near-line, at 0.25%,
  is far cheaper and well inside "very good".
- **Arcs need amplifiers.** A crank-rocker swings at most about 105°
  with a decent transmission angle, but the letters' arcs are 180°
  (B, D, J, P, R, U), 254° (S), 270° (C) and 315° (G). Each extra
  four-bar stage roughly doubles the swing. G's arc is one eight-bar
  plus one rocker.
- **A U can't be one exact part.** A line running smoothly into a half
  circle is not a single algebraic curve, and a linkage's path always
  is one (Kempe's theorem works both ways). So a "U part" would be an
  approximation found by search, one for each proportion: B's bowl
  (1.4 : 1), D's (0.5 : 1), U's (2.3 : 1). It would save pens (B drops
  from 7 to 3) but not bars.
- **The cost is pens.** B needs 7 pens and R needs 5. Across the
  alphabet the kit uses 79 pens at every tolerance, against the
  search's 66, 69 and 75.

## 2. Kempe's "Bill"

### William's second script

`kempe_pure_bill1.py` fixes the adder of the first version. Its
120-parallelogram lattice is genuine: every bar keeps its length (to
10⁻¹⁰), and the pen is the exact sum. Three things remain:

1. **The branches are chosen by foresight.** Each reversor picks its
   joint B by predicting from the last two frames, and each parallelogram
   picks the vertex nearest the true parallelogram. A real linkage can't
   do either. Every crossed parallelogram lies flat twice a turn, and
   each lattice parallelogram does too when its two arms line up. At
   those moments the bars allow two ways on.
2. **The lattice is large.** Carrying 16 directions to every joint of
   the chain takes n(n−1)/2 = 120 parallelograms, 240 bars. With the 15
   reversors that is about 300 bars, and about 540 once braced.
3. **The terms are the plain Fourier truncation.** With k = −8..8 the
   pen is 8.8% off the cursive: just outside "sloppy".

### Improvements, each verified

Every claim below was checked by `linksolve.py`, a solver that knows
only bodies and pins. It turns the crank in steps and is never told
which branch is wanted.

- **Fit the arms to the shape, not the series.** The same 16 arms,
  fitted directly to the curve's shape (a soft maximum of the two-way
  distance), come within **2.7%**: "ok". Twelve arms (k = ±6) are 6.9%
  off, inside sloppy; twenty (k = ±10) are 1.5% off, very good.
- **A chain, not a lattice.** Each arm is made at its own joint, from
  the two before it (k+1 = 2k − (k−1)), by one reversor. The direction
  it needs is carried over one arm by one parallelogram. For k = −8..8
  that is 15 reversors and 28 parallelograms: **117 bars** unbraced,
  against about 300.
- **Brace it.** Abbott (MIT, 2008) gave the fix Kempe's 1876 proof
  lacked. A crossed parallelogram gets a new joint X tied by four bars
  to its sides' midpoints (R₂² − R₁² = (a² − b²)/4), and an ordinary
  parallelogram gets one bar between two sides' midpoints. Neither can
  then fold into the other shape at its flat moment. Braced: **265
  bars**.
- **Stagger the flat moments.** In the chain every reversor lies flat at
  the same crank angles, 0° and 180°, making a dead point for the whole
  machine. Each reversor's input bar can be set at its own fixed angle
  on its arm, so they lie flat one at a time.

![Left: the braced chain at one moment, its pen within 2×10⁻⁵ of the
sum. Right: the same chain unbraced, turned slowly with no momentum.](fig-kempe-bill.png)

**What the solver showed:**

- Braced, the pen stays within 2×10⁻⁵ of the arms' sum over a whole turn.
- Unbraced and turned slowly, the chain folds the wrong way at a flat
  moment, and the pen is 2.15 off: Kempe's flaw.
- Unbraced, but stepped with momentum (a predictor), it gets through.
  That is how William's script survives: by luck and inertia, not by its
  bars.

**In bpp** (`mech-play.lua` plays any exported mechanism with real
bodies and hinges):

| mechanism | bodies | result |
|---|---|---|
| braced, k = ±2 | 49 | draws, within 1% over a whole turn |
| braced, k = ±3 | 85 | draws, but drifts 4.6% off over a turn |
| braced, k = ±4 | 97 | sticks at 180° (staggered: at 114°) |
| braced, k = ±8 | 265 | sticks at 32°–65° |
| unbraced, k = ±8 | 117 | flips at 183°, its first flat moment, then wanders |

So Bullet's iterative solver can't hold the larger braced linkages:
hundreds of redundant pins in closed loops. The unbraced one shows
Kempe's flaw in real physics. For an exhibit, three options:

- **(a) A small one in physics.** k = ±2, 49 bodies: it draws, but only
  a rough Bill (four arms).
- **(b) The full linkage played back.** The 265-bar linkage is solved by
  `linksolve` (bars and pins only) and its motion played in bpp, said so
  on the lectern.
- **(c) Both, side by side.** The unbraced one in physics, flipping at
  its first flat moment as Kempe's did, beside (b).

## 3. Turning arms on gears

A closed curve is a sum of turning arms: c_k e^(ikθ), each arm turning
k times for every turn of the crank (Fourier). Chain the arms end to
end, each driven by gears from the one before, and the last arm's end
draws the curve. The gears replace all of Kempe's bars, and they have
no flat moments.

![Every letter, very good, as a chain of arms.](fig-fourier-letters.png)

![Bill at the three tolerances.](fig-fourier-bill.png)

**Arms needed** (terms fitted to each letter's shape):

| | sloppy | ok | very good |
|---|---|---|---|
| fewest (O) | 1 | 2 | 2 |
| most | 7 (G) | 11 (E) | 14 (M) |
| the alphabet | 116 | 152 | 192 |
| Bill | 12 | 16 | 20 |

**The gears.** If the arms are put in order of frequency (k = −n, …,
−1, 1, …, n), each arm turns exactly once a crank-turn relative to the
one before it. So every arm carries the same pair of gears: two equal
gears meshing at its middle. The one at its near joint is fixed to the
arm behind; the one at its far joint is fixed to the arm ahead. One
mesh reverses, so as the arm behind turns −1 against this arm, the arm
ahead turns +1. Only three arms differ:

- **The first arm** is the motor's, turning n times a turn of the
  drawing. It carries a gear fixed to the frame at O, an idler, and a
  gear n times as big.
- **The two arms either side of k = 0** have unequal pairs (2 : 1 and
  1 : 2), because the step there is two.

The letters' own frequency sets span up to 24, so for them the pairs
differ arm to arm. §5 draws the gears for Daisy (`fig-gears-daisy.png`).

**In bpp** (`gear-chain.lua`, built for Daisy in §5) each arm is a body
pinned to the one behind it. Each joint's servo holds the arm's angle to
the arm behind's at the gears' ratio, standing in for the teeth, as the
exhibit already holds its cranks in step. (Bullet's own gear constraint
ties only speeds, and slipped 114° in the linkages that write.) The
gear wheels are drawn as discs with teeth, each turning with the arm
it is fixed to.

## 4. One crank, pens on several links

The exhibit's letters with junctions use a pen to each stroke, each pen on
its own linkage, all the cranks held in step. The other way, the one
William meant: **one crank, one linkage, and pens on more than one of its
links.** All the pens then share a single motion. A body that only
translates makes every pen on it draw the same curve, shifted, while a
body that turns makes each of its points draw a different curve.

**The method** (`../synthesis/onecrank.py`). The linkage is a four-bar
and up to three RR dyads, each dyad hung between two points on bodies
already there (or the ground): 4, 6, 8 or 10 bars. Each pen sits on any
moving body and draws its own stroke, out and back, once a turn.

- **The placement is linear.** Pen i on body b, which turns by φ_b(t)
  with its frame at T_b(t), draws, in the letter's own units,
  z_i(t) = a·T_b(t) + e^(iφ_b(t))·p_i + d. For a given shape, choice
  of bodies and timing of each pen, the linkage's scale and turn on the
  letter (a), its offset (d) and every pen's point on its body (p_i)
  come from one least-squares solve.
- **The search** (differential evolution) covers only the shape, the
  bodies and the timings.
- **Sizes grow with a warm start.** A dyad never changes the bodies it
  hangs from, so each size starts from the best of the size below.
- **A polish** finishes on the true error: the worst pen's two-way
  distance from its stroke.
- **The same limits as the exhibit:** reach at most 4 letter heights,
  no pin faster than 20 cranks a radian, transmission angles at least 25°.

Every result was checked again by `linksolve` (bodies and pins only;
`onecrank.to_mech`), and the two agree to the last digit. The first T found
(6 bars) was drawn in bpp too: 3.9% from the search, 3.9% from bpp.

![Each letter's best one-crank linkage at one moment, with every pen's
path.](fig-onecrank.png)

**Results** (the fewest bars within each tolerance; "—": none found with
up to 10 bars). Each letter was tried with its finer split and its
coarser one; the table takes whichever did better:

| letter | pens | sloppy | ok | very good | best found | the search's bars (s / ok / vg) |
|---|---|---|---|---|---|---|
| A | 2 | — | — | — | 9.0% (8 bars) | 12 / 12 / 16 |
| B | 7 | — | — | — | 14.6% (4 bars) | 22 / 26 / 34 |
| C | 1 | 6 bars | — | — | 4.5% (6 bars) | 8 / 8 / 8 |
| D | 2 | 6 bars | — | — | 6.1% (6 bars) | 4 / 18 / 22 |
| E | 4 | — | — | — | 9.0% (4 bars) | 16 / 16 / 18 |
| F | 3 | 6 bars | 6 bars | — | 3.4% (6 bars) | 14 / 14 / 14 |
| G | 2 | — | — | — | 12.7% (8 bars) | 12 / 12 / 14 |
| H | 3 | — | — | — | 8.2% (8 bars) | 16 / 16 / 18 |
| I | 3 | 4 bars | — | — | 4.8% (6 bars) | 14 / 14 / 14 |
| J | 1 | 6 bars | — | — | 6.2% (8 bars) | 10 / 10 / 12 |
| K | 3 | 6 bars | — | — | 4.4% (8 bars) | 14 / 14 / 20 |
| L | 2 | 4 bars | 6 bars | — | 2.7% (6 bars) | 8 / 8 / 10 |
| M | 4 | — | — | — | 16.1% (4 bars) | 16 / 16 / 24 |
| N | 3 | — | — | — | 13.8% (6 bars) | 12 / 12 / 18 |
| O | 1 | 4 bars | 4 bars | 4 bars | 1.5% (6 bars) | 4 / 4 / 4 |
| P | 2 | 8 bars | — | — | 6.2% (8 bars) | 18 / 18 / 20 |
| Q | 2 | 4 bars | — | — | 4.7% (4 bars) | 8 / 8 / 8 |
| R | 5 | — | — | — | 13.6% (6 bars) | 16 / 20 / 26 |
| S | 2 | — | — | — | 21.8% (6 bars) | 12 / 12 / 18 |
| T | 2 | 6 bars | 6 bars | — | 3.0% (8 bars) | 8 / 8 / 12 |
| U | 3 | 8 bars | — | — | 7.7% (10 bars) | 14 / 14 / 18 |
| V | 2 | 6 bars | — | — | 4.2% (6 bars) | 8 / 8 / 12 |
| W | 2 | — | — | — | 12.9% (10 bars) | 16 / 16 / 24 |
| X | 2 | 6 bars | — | — | 4.5% (6 bars) | 8 / 8 / 12 |
| Y | 3 | 6 bars | 8 bars | — | 3.8% (10 bars) | 12 / 12 / 12 |
| Z | 3 | — | — | — | 8.5% (10 bars) | 12 / 12 / 18 |

Every best result was played in bpp too (`onecrank-check.py`, the crank
turning once in 4 s), and every one drew within 0.2% of the height of what
the search computed.

**The findings:**

- **One small linkage can carry a whole letter.** Fifteen letters come
  within sloppy from one crank and at most 10 bars. Some beat the
  exhibit's linkages in bars:
  - F: one 6-bar, three pens, 3.4% (ok). The exhibit uses 14 bars on
    three linkages.
  - L: one 6-bar, 2.7%. T: one 6-bar, 3.5%. Y: one 8-bar, within ok.
  - V and X: 6 bars each at sloppy (the exhibit uses 8).
  - O: very good with 4 bars, as before.
- **Very good is out of reach.** No letter but O gets within 2% this way.
  The pens share one motion, so a fix for one pen moves the others.
- **Many strokes, or long curves, defeat it.** B (seven pens), M, N, R,
  W, S and G stay 13–22% off. One linkage of 10 bars has too few shapes
  to share among so many strokes; an S needs one pen tracing a long
  reversing curve, which the single-pen search already found hard.
- **Fewer, longer strokes suit it better.** D does better with its stem
  and bowl as two strokes than with four pieces: 6.1% against 13.6%.
  So does P: 6.2% against 11.3%.
- **The pens find their own bodies.** In F, the stem's pen rides the
  rocker and both bars' pens ride one link of the dyad. In T, one pen
  rides the rocker and one a dyad's link. In E's plain four-bar, the
  stem's pen rides the rocker and the three bars' pens all ride the
  coupler, each at its own point: a whole E from one four-bar, 9% off.

This could become a fourth position of the exhibit's slider ("one
crank"). It would need an alphabet.lua with one linkage per letter, and
the exhibit's build would carry several pens on one linkage. Letters
with no good one-crank linkage would show their best and say so.

![The T in bpp: one crank, one six-bar, two pens; its pins capped.](fig-onecrank-T-bpp.png)

### Can they be built? (2026-11-29)

The same check as the exhibit's (FINDINGS §8), on every one-crank linkage
in the table above (the fewest bars within each tolerance: 22 of them, 15
letters). Each link sits in its own layer. The crank's shaft rises from
under the table to the crank and no higher, a ground pivot is a post from
the board or from a frame above, and pins join the layers. A pen is either
straight (one rod from its link down to the paper) or bent (an arm of the
link out to a drop, a foot in a layer of its own under the links, then a
tip). One linkage carries
all the pens, so there are no phases to choose, only layers, post sides,
feet and where each drop leaves its link.

`../synthesis/onecrank_stack.py` searches for the stacking, and
`../synthesis/make-onecrank-built.py` writes `../onecrank-built-data.lua`
for the exhibit's build view. In bpp:

    BU_FILE=onecrank-built-data.lua BU_SET="X 1" bpp built.lua

Use BU_SET="X 1" and BU_MODE=straight|bent; `bpp -f built.lua -n N`
with BU_ALL=1 checks them all without a window. bpp counted exactly what
the search counted in every build, and every pen drew its stroke.

**Pens kept apart (2026-11-30).** The first count found pens on one
linkage meeting: in X both pens reached the crossing at once, 2.2 mm
apart. William: that's their timing. With one crank there is no phase to
set, but each pen's timing in the turn is one of the search's choices,
and nothing in its score looked at how close the pens come. Now
`PENGAP=0.06 python3 onecrank.py X fine 1` adds a penalty whenever two
pens come within PENGAP letter heights of each other. Re-searched with it
(the runs in `onecrank-runs.tar.xz`, folder `gap/`), and preferred where
they exist:

| letter | before | pens kept apart |
|---|---|---|
| L ok, 6 bars | 2.7%, pens 0.024 apart | 3.5%, 0.31 apart |
| V, 6 bars | 4.2% | 4.3%, 0.36 apart (PENGAP 0.15) |
| X, 6 bars | 4.5%, 0.028 apart | **3.9%, 0.15 apart: now ok** (PENGAP 0.15) |
| Y, 6 bars | 4.4% (ok took 8 bars, 3.8%) | **3.8%, 0.13 apart: ok with 6 bars** |

Keeping them apart cost little and twice helped: the search, pushed
away from the crowded timings, found better ones.

**Straight where it can be** (2026-11-30; William: not every pen needs
to bend). After the stacking search, each pen is given its shortest drop
that adds no collision, none if it can (`stacking2.straighten`). Of the
46 one-crank pens, 10 still bend; the search had bent 43. In bpp a pen
that needn't bend is one rod, the cranks are gold, and each pen's path
is drawn in black over its stroke.

| collisions | sloppy (15) | ok (6) | very good (1) |
|---|---|---|---|
| none, straight pens | 10: C I J K L Q T U V Y | 3: L T Y | 0 |
| none, bent pens | **11: C D I J K L Q T U V Y** | **3: L T Y** | 0 |
| not yet, bent pens | F O P X | F O X | O |

| letter | straight pens | bent pens | what still meets (bent) |
|---|---|---|---|
| D sloppy | 2 | 0 | |
| F sloppy, ok | 1, 1 | 1, 1 | a pin and a dyad link |
| O sloppy, ok, very good | 1 each | 1 each | the shaft and the coupler |
| P sloppy | 4 | 3 | the shaft and the coupler, a foot, a tip |
| X sloppy, ok | 1 | 1 | one pen's tip and the other's foot (2.4 mm apart, 2.8 needed) |

(The others: 0 either way.)

**What this shows:**

- **One crank stacks as well as many.** Eleven of the fifteen sloppy
  one-crank letters can be built clean with bent pens, and L, T and Y
  at ok. With a linkage per stroke, 19 of 26 can at sloppy (FINDINGS §8).
  V, X and Y take fewer bars this way (6, against the exhibit's 8, 8
  and 12), and V and Y build clean.
- **The shaft is the trouble again.** It must rise through every layer
  below the crank. In O and F the pen's drop forbids putting the crank
  lowest. O's pen rides the coupler: with the coupler above the crank,
  the drop comes down through the crank's layer, and with the coupler
  below it, the shaft comes up through the coupler's. (The exhibit's O
  puts its pen elsewhere and stacks clean.)
- **Bent links can't help here.** Seen from the coupler, the shaft makes
  a full circle around the crank pin, since the crank turns all the way
  round. So no shape of coupler between its pins can get past it. The
  same holds for F and P on their dyads (`onecrank_stack.py --reshape`
  finds no link that a shape would clear).
- **Pens on one linkage must be timed apart.** A linkage per stroke gets
  that from the phase between cranks. One crank gets it from the search,
  if asked. X's pens now pass the crossing at different times; what is
  left is one pen's tip passing under the other's foot, 0.4 mm short.
  A slimmer foot or tip (2.4 mm in place of 2.8) would clear it.

![X in bpp before the pens were kept apart: one crank, two bent pens
(magenta), each hung from an arm of its link; their tips meet (red)
where the strokes cross.](../fig-onecrank-built-X.png)

### How many letters can one linkage draw? (2026-11-30, the summary)

One crank, one linkage of at most 10 bars, pens on any of its links;
"buildable": no collisions, with bent pens where they help (above).

| | within the tolerance | and buildable |
|---|---|---|
| **sloppy (8%)** | **15**: C D F I J K L O P Q T U V X Y | **11**: C D I J K L Q T U V Y |
| **ok (4%)** | **6**: F L O T X Y | **3**: L T Y |
| **very good (2%)** | **1**: O | 0 |

- **Several pens on one linkage, truly:** C, J and O are one stroke each,
  so one pen. That leaves **12 letters at sloppy** that put several pens
  on one linkage (D F I K L P Q T U V X Y), **9 of them buildable** (D I K
  L Q T U V Y). At ok: F L T X Y, and L T Y buildable.
- **The other 11** (A B E G H M N R S W Z) come no closer than 8.2% (H)
  to 21.8% (S). They have many strokes (B needs seven pens; M, N, R, W
  four or five) or a long reversing curve (S, G): one linkage of 10 bars
  has too few shapes to share among them. E comes close: a whole E from
  one four-bar with four pens, 9% off.
- **The four not yet buildable at sloppy:** O, F and P have the crank's
  shaft rising through a link that circles it, which no shaping fixes;
  their linkages must be searched again with the build in mind. X is
  0.4 mm short: one pen's tip against the other's foot; slimmer pen parts
  (2.4 mm in place of 2.8) would clear it.
- **In all:** about half the alphabet, 15 letters, from one linkage at
  sloppy; 11 can be built as they stand.

## 5. Daisy, against William's cam

William's writing cam draws his "Daisy" (MACHINES.md 30). Every way above
was redone for Daisy, so each can be set against the cam (`daisy/`).

**The target.** The cam's target is `New/targets` from William's cam code:
628 points, of which points 0–245 write the word and the rest hold the
pen at the end of the y. Two changes were made for this comparison:

- **The s redrawn.** The old s rose to a rounded top, came down the
  right side, and cut back down-left to the baseline: a closed lens much
  like the a. The new s rises on a slightly bowed upstroke to a sharp
  point, swells out to the right as it comes down, curls back to the
  foot of the upstroke, and leaves under its bowl. It uses the same 23
  points, so the target keeps its 628 (`daisy/targets_s_fixed`).
- **A return stroke.** A linkage or a gear chain cannot jump back from
  the y's end to the D's start, and the cam does not either: its pen
  sweeps back along a shallow arc near the baseline. So every way draws
  the closed curve, the written word plus a return arc like the cam's
  (`daisy/daisy.py`). Only the pens on separate linkages skip it: they
  have no need of it.

The tolerances are as for the letters, but in Daisy's full height (39
units, the y's descender included): sloppy 8% (3.1 units), ok 4%, very
good 2%. The lowercase letters are only about 6 units tall, so at sloppy
they are barely there; ok shows them.

**The cam itself.** Its pen comes within 0.17 units of every target
point: **0.4%**, from one printed part and its follower, computed from
`New/camh` and `New/camv` by the cam's own formula. (That is against its
own target, the old s.)

| way | parts | sloppy | ok | very good |
|---|---|---|---|---|
| **William's cam** | one printed cam, its follower and arm | | | 0.4% |
| **Turning arms on gears** | arms (each with two gears) | 12 arms, 7.0% | 30 arms, 3.7% | 44 arms, 1.7% |
| **Kempe's linkage** | bars (pins) | 193 (322), 7.0% | 517 (862), 3.7% | 751 (1252): not turned through |
| **The kit** | pens on exact parts | 12 pens, 56 bars | 15 pens, 82 bars | 25 pens, 128 bars |
| **A pen to each stroke** | separate small linkages, cranks tied | 9 linkages, 42 bars, 6.5% | — | — |
| **One linkage, one pen** | a four-bar and up to three dyads | — (31% at 10 bars) | — | — |

![Daisy by each way, beside the cam.](fig-daisy-compare.png)

**The findings:**

- **The cam is far ahead.** One printed part comes within 0.4%, closer
  than any other way here at any size. Its two coordinates are cut
  separately, one in the rim and one in the top surface's height. So
  it is not a sum of turning arms, and it is not bound to the curve's
  smoothness: it follows even the target's pixel steps.
- **The gears are the next best and the simplest.** 44 arms reach very
  good, with every arm's gear pair alike but for three. In bpp
  (`gear-chain.lua`, each joint held by a servo in place of the teeth)
  the chains draw Daisy within 7.00%, 3.67% and 1.71%, the same as
  computed. The fastest arm turns 22 times a turn, so the turn has to
  be slow enough (88 s for 44 arms) for the servos to keep up.
- **The kit draws Daisy exactly, piece by piece.** Daisy, freehand,
  cuts into 25 pieces that a line or a circular arc fits within 2%,
  each drawn exactly by a rocker, a six-bar, an eight-bar or
  Chebyshev's line: 128 bars, every crank tied to one.
- **Kempe's linkage draws it, in hundreds of bars.** Braced and
  staggered, turned by `linksolve` (bodies and pins only), it draws
  what its gears' twin draws: 193 bars for sloppy, 517 for ok.
- **Kempe's very good Daisy is not proven.** For very good (44 arms) the
  linkage would be 751 bars and 1252 pins, but the solver could not turn
  it a whole turn. Its short arms (eight under 0.2 units, half a
  percent of the height) make the parallelograms that carry a direction
  over them thin slivers. Near their flat moments the solver loses
  them, at 8° or at 66°, even with every step halved where it falters
  (`linksolve.run_adaptive`). Leaving the short arms out would cure it,
  but leaving out those eight costs 0.8% and the drawing is no longer
  very good. A built linkage would meet the same trouble: those slivers
  are what a real one would jam on.
- **The exhibit's way needs many strokes.** One linkage per stroke
  reaches sloppy only when the long strokes (the D, the a, the y's
  loop) are halved: nine linkages and 42 bars. It reaches no better
  with up to 10 bars each.
- **One small linkage can't hold a word.** A single linkage of up to 10
  bars stays 31% off.

**Pins, gears and cranks, shown:**

- **Pins.** Every linkage figure now draws its pins as rings, and the
  pins fixed to the board as black squares. `fig-kempe-daisy.png`
  draws all of Kempe's Daisy, with a close-up of its crank and first
  reversors. In bpp, `mech-play.lua` puts a cap on every pin.
- **Gears.** `fig-gears-daisy.png` draws Daisy's chains with every
  gear: the frame's gear, the idler and the big gear on the first arm,
  then each arm's pair. `gear-chain.lua` draws them in bpp as discs
  with teeth, each turning with the arm it is fixed to.
- **Cranks.** Where several linkages write one letter (`fig-cranks.png`
  for E, H and K), each has its own crank on the board. Behind the
  board, each crank's shaft carries a pulley, and belts tie it to the
  first crank's: an open belt where the two turn the same way, a
  crossed belt (a figure eight) where they turn opposite ways (k = −1).
  Toothed belts keep their phase. A gear train, or one serpentine belt
  driving the k = +1 pulleys on its inside and the k = −1 on its back,
  would do as well. In bpp, angle servos hold every crank to the first
  crank's angle.

![The gear chains for Daisy, every gear drawn.](fig-gears-daisy.png)

![The 12-arm chain in bpp (`gear-chain.lua`): the gears turning, the pen's path in red.](fig-gears-daisy-bpp.png)

![Kempe's Daisy: every bar, every pin.](fig-kempe-daisy.png)

![How a letter's linkages share one crank.](fig-cranks.png)

## 6. Cursive, the exhibit's way (2026-12-01)

The capitals' method on a cursive alphabet: each piece of a letter its own
one-pen linkage, the cranks tied, split as finely as each tolerance needs
(HANDOFF §7, item 2). Daisy that way reached only sloppy (§5); split finer,
every cursive letter reaches every setting.

**The letters** (`../synthesis/cursive.py`). The repository had no cursive
alphabet, only Daisy and five closed-curve letters from an early test. So
the letters are the Hershey "scripts" font (A. V. Hershey, 1967, public
domain; `pip install Hershey-Fonts`), a to z, each as Hershey drew it
with its lead-in and its exit, so letters set side by side join into a
word. The font's points lie on a coarse grid, so each stroke is cut at its
cusps (turns sharper than 120°), smoothed between them by a spline that
strays about a third of a grid step, and the cusps kept sharp. End hooks
shorter than 0.05, left by the grid, are trimmed off. The unit is the l's
height (the x-height is 0.43, a descender reaches −0.57), so a cursive l
is as tall as a capital and the tolerances mean the same: 8%, 4% and 2%
of it. Where Hershey lifts the pen (the i's dot, the t's cross, the second
stroke of h, k, m, n, x and others), the letter has strokes of its own.

**The search** (`../synthesis/cursive_search.py`). Each letter's pieces
form a tree. The roots are its strokes; a stroke's children are its pieces
between cusps; a piece not yet within 2% is halved at its sharpest bend in
its middle third, down to three halvings (four for b, f and j, five for
one piece of the f). Every node gets `onecrank.staged` with one pen
going out and back over its piece: a four-bar and up to three dyads (4 to
10 bars), 120 generations, with the alphabet's reach (4 heights), pin
speed (20 cranks a radian) and transmission (25°) limits, all measured in
the l's height rather than the piece's own. That made 274 nodes, about four
hours on two cores. `../synthesis/cursive_pick.py` then takes, for each
tolerance, the cheapest cut through each tree: fewest bars, then fewest
pens.

**As one pen, a whole stroke is far off:** from 0.2% (the t's cross) to
50% (the f), the median 7.9%. A loop drawn out and back must turn round
at both ends, and a coupler curve does that badly: it draws a fat loop
where the stroke is a thin hook. Halving cures it. The pieces two or three
halvings down are within 1–2%, mostly with four-bars.

| letter | sloppy | ok | very good | best reached |
|---|---|---|---|---|
| a | 3 pens, 16 bars | 5 pens, 22 bars | 5 pens, 28 bars | 2.0% |
| b | 4 pens, 16 bars | 4 pens, 16 bars | 8 pens, 34 bars | 1.2% |
| c | 1 pen, 6 bars | 1 pen, 8 bars | 4 pens, 16 bars | 0.8% |
| d | 3 pens, 14 bars | 6 pens, 28 bars | 6 pens, 32 bars | 1.1% |
| e | 2 pens, 10 bars | 2 pens, 10 bars | 3 pens, 18 bars | 1.7% |
| f | 4 pens, 16 bars | 6 pens, 24 bars | 9 pens, 40 bars | 1.4% |
| g | 3 pens, 14 bars | 3 pens, 18 bars | 8 pens, 40 bars | 1.1% |
| h | 3 pens, 16 bars | 5 pens, 22 bars | 8 pens, 36 bars | 1.5% |
| i | 3 pens, 14 bars | 4 pens, 18 bars | 4 pens, 18 bars | 1.6% |
| j | 4 pens, 16 bars | 5 pens, 24 bars | 8 pens, 36 bars | 1.2% |
| k | 3 pens, 18 bars | 6 pens, 28 bars | 9 pens, 44 bars | 1.9% |
| l | 3 pens, 12 bars | 3 pens, 14 bars | 4 pens, 22 bars | 1.4% |
| m | 4 pens, 24 bars | 7 pens, 28 bars | 8 pens, 36 bars | 1.4% |
| n | 3 pens, 20 bars | 5 pens, 20 bars | 5 pens, 20 bars | 1.4% |
| o | 2 pens, 10 bars | 2 pens, 14 bars | 6 pens, 26 bars | 1.7% |
| p | 3 pens, 14 bars | 5 pens, 22 bars | 5 pens, 30 bars | 1.5% |
| q | 3 pens, 14 bars | 4 pens, 20 bars | 10 pens, 40 bars | 0.8% |
| r | 3 pens, 12 bars | 4 pens, 16 bars | 4 pens, 16 bars | 0.9% |
| s | 2 pens, 10 bars | 4 pens, 16 bars | 4 pens, 18 bars | 0.6% |
| t | 4 pens, 16 bars | 4 pens, 20 bars | 5 pens, 28 bars | 1.6% |
| u | 2 pens, 14 bars | 5 pens, 20 bars | 6 pens, 26 bars | 1.7% |
| v | 4 pens, 16 bars | 4 pens, 16 bars | 5 pens, 22 bars | 1.9% |
| w | 3 pens, 16 bars | 4 pens, 18 bars | 5 pens, 30 bars | 1.8% |
| x | 4 pens, 18 bars | 5 pens, 22 bars | 7 pens, 30 bars | 1.2% |
| y | 4 pens, 20 bars | 8 pens, 32 bars | 10 pens, 42 bars | 1.9% |
| z | 3 pens, 14 bars | 3 pens, 20 bars | 5 pens, 28 bars | 1.3% |
| **cursive** | **80 pens, 386 bars** | **114 pens, 516 bars** | **161 pens, 756 bars** | |
| capitals (the exhibit) | 66 pens, 314 bars | 69 pens, 336 bars | 75 pens, 426 bars | |

("Best reached" is the closest the tree gets: its finest cut.)

![The cursive letters, and each setting's pens, each pen's path in its own colour.](fig-cursive.png)

**The findings:**

- **Every cursive letter reaches every setting** when its pieces are
  split finely enough. Daisy's nine linkages stopped at sloppy because her
  long strokes were halved only once.
- **Cursive costs more than the capitals, and more the closer it must
  be:** 1.2 times the bars at sloppy, 1.5 at ok, 1.8 at very good, and
  twice the pens there. The capitals are mostly straight lines and half
  circles, each drawn by one canonical linkage carried onto every stroke
  like it; cursive has neither, and every loop has to be cut.
- **Small linkages, many pens.** At very good, 120 of the 161 pens are
  four-bars and only 3 have 10 bars: halving a piece pays better than
  adding dyads, as with the capitals.
- **In bpp** (`cursive-check.py`, every pen at every setting, 355 in all,
  by `mech-play.lua`) each pen draws within 0.007 of what the search
  computed. Three sloppy pens were picked right at the edge and drift just
  past 8%: the m's last piece (8.4%), the u's and the y's first strokes
  (8.1%). Nothing at ok or very good leaves its tolerance.

Not yet done: Daisy herself through the same tree (her strokes split as
finely as these); the picks through the build check (`stacking2.py`) and
into `built.lua`; and a pen lift between strokes, which writing a whole
word needs (item 5).

### The alphabet of linkages' way (2026-12-03)

William asked for the capitals' newer analysis (HANDOFF §7, the alphabet
of linkages) on the same cursive letters: the families instead of the old
exhibit's one chain, the pen one way over its piece instead of out and
back, the judge's two levels instead of three tolerances.

**The pieces and the fits** (`../synthesis/curfit.py`). The same tree of
274 pieces. Each is fitted as `fitfam.py` fits a capital's stroke, with
its rules: one crank turning at least half a turn, the pen one way, its
path at most 1.15 times the piece's, reach 2.5 l heights, the pen's
speed even, Hoecken's pen clear of its collar. Fitting all 24 families
to every piece would have taken about 100 hours here, so it ran in two
stages (William's choice). First the screening families, Hoecken's
slider, the four-bar (pen on the coupler) and the arm, on every piece:
822 fits, 2.3 hours on two cores. Then the three six-bars with the least
median error over the capitals' curves (Watt I, driven binary, pen on
binary (1) and (2); Stephenson I, driven ternary, pen on binary (2)),
only where one could change a most exact pick: a piece still above 0.6%
and the nodes above it, and any node above two or more picked pieces
(76 nodes, 228 fits, 2.5 hours). Watt's linkage is offered on any piece
within 2% of its chord; the old exhibit's pens (the old search's, cur2)
stay as level-1 candidates, as for the capitals.

**The judge** (`../synthesis/curjudge.py`). A drawing is a cut through
the letter's tree, each piece by one linkage taking its turn. The
capitals' rules and numbers: curves within 7% at level 1; the font's own
straight strokes (the lead-ins of i, u, v, y, the t's cross) bend at
most 1.2% and sit within 2%; seams at most 1% where a halving joins two
pens (a smooth run), 2% at a cusp. Level 1, fewest linkages: the fewest
pens, then the fewest moving parts, Watt's lines at a tie. Level 2, most
exact: the families only, the least error (below 0.6% all counts as
exact), then the fewest parts. And the whole letter by one linkage, where
the letter is one stroke.

| letter | 1: fewest linkages | 2: most exact | whole, one linkage |
|---|---|---|---|
| a | 2 (8' a), 8 parts, 6.3% | 3 (H H H), 9 parts, 0.5% | 9.8% (fails) |
| b | 3 (H H a), 7 parts, 4.1% | 5 (6 H H H H), 17 parts, 0.6% | 16.3% (fails) |
| c | 1 (4), 3 parts, 1.9% | 3 (4 H H), 9 parts, 0.3% | 1.6% |
| d | 2 (4 a), 4 parts, 5.7% | 5 (H H H H H), 15 parts, 0.5% | two or more strokes |
| e | 1 (4), 3 parts, 1.6% | 3 (H H H), 9 parts, 0.3% | 1.1% |
| f | 3 (4 H H), 9 parts, 5.9% | 5 (4 H H H H), 15 parts, 0.6% | 29.9% (fails) |
| g | 3 (H H a), 7 parts, 3.6% | 4 (H H H H), 12 parts, 0.5% | two or more strokes |
| h | 4 (4 H H H), 12 parts, 3.1% | 6 (4 6 H H H H), 20 parts, 0.6% | two or more strokes |
| i | 2 (4 a), 4 parts, 5.5% | 3 (H H a), 7 parts, 0.6% | two or more strokes |
| j | 3 (H H a), 7 parts, 3.4% | 6 (4 H H H H a), 16 parts, 0.6% | two or more strokes |
| k | 4 (4 4 H a), 10 parts, 6.1% | 6 (4 4 6 H H H), 20 parts, 0.8% | two or more strokes |
| l | 2 (4 H), 6 parts, 1.5% | 4 (H H H H), 12 parts, 0.9% | 17.0% (fails) |
| m | 4 (H H H a), 10 parts, 5.1% | 5 (4 4 H H H), 15 parts, 0.6% | two or more strokes |
| n | 3 (H H H), 9 parts, 1.1% | 4 (4 4 H H), 12 parts, 0.6% | two or more strokes |
| o | 1 (6), 5 parts, 5.8% | 3 (4 H H), 9 parts, 0.5% | 5.8% |
| p | 3 (4 H a), 7 parts, 2.8% | 5 (4 H H H H), 15 parts, 0.7% | two or more strokes |
| q | 3 (4 H a), 7 parts, 3.0% | 6 (4 H H H H H), 18 parts, 0.6% | two or more strokes |
| r | 2 (H W), 6 parts, 4.1% | 4 (4 H H H), 12 parts, 0.4% | 10.1% (fails) |
| s | 2 (4 H), 6 parts, 3.2% | 4 (4 4 H H), 12 parts, 0.3% | two or more strokes |
| t | 3 (H W W), 9 parts, 2.7% | 4 (H H H H), 12 parts, 0.5% | two or more strokes |
| u | 2 (4 a), 4 parts, 4.9% | 3 (H H H), 9 parts, 0.4% | two or more strokes |
| v | 2 (4 a), 4 parts, 5.1% | 3 (H H H), 9 parts, 0.5% | two or more strokes |
| w | 3 (H a a), 5 parts, 4.0% | 3 (H H H), 9 parts, 0.4% | two or more strokes |
| x | 2 (4 6), 8 parts, 6.2% | 4 (H H H H), 12 parts, 0.6% | two or more strokes |
| y | 3 (4 H H), 9 parts, 4.9% | 6 (4 H H H H H), 18 parts, 0.6% | two or more strokes |
| z | 2 (4 a), 4 parts, 5.4% | 3 (6 H H), 11 parts, 0.7% | 20.8% (fails) |

(H Hoecken's slider, 4 four-bar, 6 six-bar, a arm, W Watt's linkage, 8' the
old exhibit's eight-bar. Errors in % of the l's height.)

![The cursive letters judged: level 1, level 2, and the whole letter by one linkage; each linkage in its family's colour, the old exhibit's dashed; red where it fails.](../synthesis/fig-curjudge.png)

**The findings:**

- **Far fewer parts than the old exhibit's way, and closer.** Level 1:
  65 linkages, 173 moving parts, every letter within 6.3% (median 4.1%);
  the old way at sloppy (8%) used 80 pens and 306 moving parts. Level 2:
  110 linkages, 334 moving parts, every letter within 0.94% (median
  0.55%; only k, l, p, z above 0.6%); the old way at very good (2%) used 161
  pens and 595 moving parts. The one-way pen is what does it: a coupler
  curve drawn out and back makes a fat loop of a thin hook, so the old
  search had to halve pieces down to their bends.
- **Hoecken's slider again.** 87 of the 110 linkages at level 2 are
  Hoecken's (17 four-bars, 4 six-bars, 2 arms); at level 1 the mix is
  wider (27 Hoecken's, 17 four-bars, 15 arms, 3 Watt's lines, 2 six-bars,
  one old eight-bar), as the capitals' level 1 means it to be.
- **Three letters whole by one linkage:** the c (one four-bar,
  1.9%, or one six-bar, 1.6%), the e (one four-bar, 1.6%; one six-bar,
  1.1%) and the o (one Watt I six-bar, 5.8%: level 1). Every other
  one-stroke letter is 9.8% (a) to 30% (f) off as one linkage: a loop
  that crosses itself (b, f, l) is beyond one crank's coupler curve, as
  the capitals' corners were.
- **Six-bars helped six letters a little:** b, h, k, z at level 2 (a
  linkage fewer, or under the floor), and o, x at level 1 (one or two
  linkages fewer). They are on a short list of pieces only (William's
  choice for time); the other 21 six-bars were not tried on cursive.

**Lost between samples (found laying them out, 2026-12-03).** fitfam.py
keeps Hoecken's crank pin 0.05 clear of its collar at its 48 samples over
the sweep; traced at 720, five picked pins passed as close as 0.014
between them (c's whole letter, pieces of h, k, m, n). curjudge.py now
traces every linkage at 480 steps and drops one lost there; the judge
again changed eight letters' picks, mostly a four-bar for a Hoecken's
slider at level 2, and no totals (above, as now). The capitals' 80
family linkages, traced at 720: none lost.

**Built (step 4, 2026-12-03).** `../synthesis/make-curbuilt.py` lays the
picks out as make-built2.py lays out the capitals (layers and posts by
built.lua's test; the a's old eight-bar from the old search's mechanism,
`onecrank_stack.parts_of`), into `cursive-built-data.lua`;
`BU_FILE=cursive-built-data.lua` plays them in built.lua, the letters
lowercase (A-Z keys type them), each family its colour, the legend
naming it. `BU_ALL=1`: all 52 pass, the pens within 1.3% of their paths,
joints within 0.32 mm. Collisions: the d's level 1 (2), the o's six-bar
(2) and the z's (1), all three planned by the layout; and the i's and
j's dots (1 each), where the arm circles its pen 2.30 mm from its own
shaft (2.40 needed). At level 2 the linkages are small beside the board,
framed for the capitals' reach: the mouse wheel brings them closer.

Not yet done: the dots and crosses joined in (pen lifts: here each is
its own linkage), and words.

## 7. The story

For the hall, the ways make one arc:

1. **Search** (built): a computer finds a small linkage for each stroke.
   **One crank** goes further: one small linkage carries every pen, and
   for fifteen letters it is enough, F with only 6 bars. It suits the
   same exhibit, as another position of its slider.
2. **The kit:** the same letters from five textbook parts, designed by
   formula, every one exact. It nearly matches the search.
3. **Kempe (1876):** any curve by bars alone, in one linkage. It is
   gloriously large, and fragile at its flat moments: braced in 2008, or
   it folds.
4. **Gears:** the same curve as Kempe's, the same terms, from 16 arms and
   gears that cannot fold. It is the Fourier series made of brass, the
   way Kelvin's tide machine (east bay 9) adds its tides.

William's cam outdoes them all at its own word: one printed part draws
Daisy within 0.4%, where the gears need 44 arms for 1.7% and Kempe's
linkage hundreds of bars (§5).

Kempe and the gears draw "Bill" from the same terms, so they make the
contrast William wanted: 265 bars against 16 arms.

## 8. Files

In this folder (`exhibits/LinkagesWrite/study/`):

| file | what it does |
|---|---|
| `common.py` | letters, Bill's curve, the Hausdorff error |
| `fourier.py`, `fitletters.py`, `fitbill.py` | arms per letter and for Bill, plain and fitted |
| `linksolve.py` | the bodies-and-pins solver (sparse Gauss-Newton, predictor) |
| `kempe_chain.py` | the Kempe chain: reversors, carries, braces, stagger |
| `kit.py`, `amp.py`, `figs_kit.py` | the kit: pieces, parts, amplifier search, figure |
| `export.py`, `mech-play.lua`, `make-mech.py` | export any mechanism (one pen against Fourier terms, or several against strokes); play and check it in bpp; the Kempe chains as tried |
| `../synthesis/onecrank.py` | one crank, several pens: the search |
| `../synthesis/onecrank_stack.py`, `../synthesis/make-onecrank-built.py` | can they be built: the layers and pens, bent links; the data for `../built.lua` (`../onecrank-built-data.lua`) |
| `daisy/` | Daisy: the target with its s redrawn (`targets_s_fixed`), the closed curve (`daisy.py`), the arms fitted (`fitdaisy.py`), Kempe's linkage (`kempe_daisy.py`), the kit (`kit_daisy.py`), a pen to each stroke (`pieces_daisy.py`), one linkage (`oc_daisy.py`), the comparison (`fig_daisy_compare.py`), the cam's own `camh`, `camv`; and the runs |
| `make-gears.py`, `gear-chain.lua`, `gears-daisy-*.lua` | Daisy's gear chains; played in bpp with their gears |
| `figs_gears.py`, `figs_kempe_daisy.py`, `figs_cranks.py` | the gears, Kempe's Daisy with every pin, how a letter's cranks are tied |
| `onecrank-runs.tar.xz` | its runs (`s-LETTER-SPLIT.txt`: one `DRESULT` line a size) |
| `figs_onecrank.py`, `onecrank-mech.py`, `onecrank-check.py` | its figure and table; one result for mech-play; every letter in bpp |
| `kempe_pure_bill.py`, `kempe_pure_bill1.py`, `kempe_eval.py` | William's two Kempe scripts, and the evaluation of the first |
| `figs_fourier.py`, `figs_kempe.py` | the figures |
| `../synthesis/cursive.py`, `cursive_search.py`, `cursive_pick.py` | cursive the exhibit's way (§6): the letters (Hershey scripts), the tree of pieces and its search (`cur2.tar.xz`, a line a node), the picks (`cursive.json`) |
| `figs_cursive.py`, `cursive-check.py` | its figure; every pick played in bpp |
| `../synthesis/make-curbuilt.py`, `../cursive-built-data.lua` | the cursive picks laid out for built.lua (`BU_FILE=cursive-built-data.lua`) |
| `findbpp.py` | where bpp is, for the scripts here that play in it (`$BPP`, the repository's builds, the PATH) |
| `../synthesis/curfit.py`, `curjudge.py` | cursive the alphabet of linkages' way (§6): every piece fitted with the families (`curfit/`, a line a piece and family), and the two levels judged (`curjudge.md`, `fig-curjudge.png`, `curjudge-picks.json`) |
