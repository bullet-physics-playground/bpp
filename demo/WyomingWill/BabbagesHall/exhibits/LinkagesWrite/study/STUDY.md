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
one before it. So every joint carries the same gear train: four equal
gears along each arm, one fixed to the arm behind, two idlers, and one
fixed to the arm ahead. Only two places differ: the base, which turns
the first arm n times, and the step across k = 0, which turns twice.
The letters' own frequency sets span up to 24, so for them the trains
differ joint to joint.

**In bpp** each joint's gears can be a hinge servo that holds the arm's
angle to its ratio of the crank, as the exhibit already holds its
cranks in step. Gear wheels are drawn on each arm, and the lectern says
the gears are kept by servos. (Bullet's own gear constraint ties only
speeds and slipped 114° in the linkages that write.) It is a serial
chain with no loops, so it should be as robust as the exhibit.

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

![The T in bpp: one crank, one six-bar, two pens.](fig-onecrank-T-bpp.png)

## 5. The story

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

Kempe and the gears draw "Bill" from the same terms, so they make the
contrast William wanted: 265 bars against 16 arms.

## 6. Files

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
| `onecrank-runs.tar.xz` | its runs (`s-LETTER-SPLIT.txt`: one `DRESULT` line a size) |
| `figs_onecrank.py`, `onecrank-mech.py`, `onecrank-check.py` | its figure and table; one result for mech-play; every letter in bpp |
| `kempe_pure_bill.py`, `kempe_pure_bill1.py`, `kempe_eval.py` | William's two Kempe scripts, and the evaluation of the first |
| `figs_fourier.py`, `figs_kempe.py` | the figures |
