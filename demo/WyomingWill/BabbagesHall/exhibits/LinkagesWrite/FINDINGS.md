# Linkages That Write: findings

> **2026-12-04:** the first exhibit, `linkages-write.lua` (with its
> manual, slate and `alphabet.lua`), and the one-crank linkages are out of
> bpp, kept in writing-machines' `exhibit/` (https://github.com/WyomingWill/writing-machines). These
> findings stay as their record; `built.lua` and its launchers remain.

What was found while building the linkages that write (2026-11-28). The
searches ran William Spears's synthesizer (`synthesis/`, now in the repository writing-machines: https://github.com/WyomingWill/writing-machines), 2 cores, a
population of 40 a parameter, 1500 generations; the simulations at 600
steps a second, the solver at 80 iterations.

## 1. The margin: a linkage near toggle snaps in Bullet

The first linkage tried in bpp, an 8-bar C at the synthesizer's default
margin (`--min_margin_frac 0.05`), followed its computed curve for half a
turn, then went wrong for good: a dyad had snapped to its other assembly.
All three of its loops ran within 0.05 cranks of toggle, about 0.3 mm on
an 8 cm letter: the search had used near-dead-centre positions for its
sharp moves. At a margin of 0.6 cranks the C still fitted to 1.1%, and in
bpp its pen kept within 0.03 mm of the computed curve on average, 0.1 mm at
worst, over a whole turn. Every search since used 0.6.

## 2. One pen can't draw a letter with junctions

The 26 capitals as one closed pen walk each (the strokes that meet are
gone over twice, by the shortest way: the Chinese postman's tour), up to
14 bars, two seeds:

- well (within about 1.5%): C, D, J, L, O, P, S, T, U, V;
- roughly: A (its bar an arch), B, F, G, I, N, Y, Z;
- not at all (5 to 13%): E, H, K, M, Q, R, W, X.

The pen of one linkage never lifts and can't turn back on itself sharply;
where strokes meet, it must. More bars barely helped. Cursive, each
letter one smooth closed curve (as William's writing cam does "Daisy"),
did no better: a, b, e, h and l at 2.3 to 5.8% with 12 bars.

## 3. A pen to each stroke

Split at its junctions, every stroke is like an L, a V or an S, which one
linkage draws well. With 2 or 3 pens, G, H, Q and X came within 1%, B, R,
I, A and N close, W, Y and M good. Split further, into single lines and
arcs, each kind found once and carried onto every stroke like it (one
linkage draws every straight stroke: a four-bar within 3% of the line's
length, six bars within 1.5%), every letter reaches every setting.

The slider's three settings: every pen within 8%, 4% or 2% of the
letter's height (the farthest the pen gets from its stroke, or a point of
the stroke from the pen). For each, the cheapest split and linkages (fewest
bars, then fewest pens). Very good takes 1 pen (O, C, L) to 7 (B), 4 bars
(O) to 34 (B).

## 4. Their reach

The synthesizer lets an arm be eight cranks long; a small crank under a
large letter then reaches far: B's one-pen linkage spanned 177 letter
heights. The picks allow no more than four letter heights over a turn, and
the straight lines and half circles were found again with arms at most
three cranks long (`LK_BOUND=3`, an addition): the line's four-bar then
reaches 1.6 line lengths instead of 4.2, as close.

A linkage can also whip a bar round: G's ten-bar arc moved a pin 19
cranks for every radian of its crank, and with the crank turning once in
4 s its pen lagged to 1.1% off (computed 0.3%; at 6 s, 0.4%). The picks
allow no pin faster than 20 cranks a radian (the S's halves were found
again compact for it), and the slider turns the crank in no less than 6 s.

## 5. The warm start

Searched from nothing, a bigger linkage often came out worse than a
smaller one (A: 4.9% with 8 bars, 3.7% with 6). Started from the best
smaller linkage, with the new dyad hung where it draws nothing new (its
pen at its first point, u = v = 0, on equal arms from a pivot clear of the
curve), a bigger linkage never does worse.

## 6. Keeping the cranks in step

Every pen's crank turns once, 1:1 with the first, as a timing belt would
keep them. Bullet's gear constraint ties two bodies' speeds, not their
angles: in H and B (3 and 7 linkages) the cranks kept within 0.9°, but
in S, whose lower stroke's linkage pulls hard part of the way round, a
crank fell 114° behind in one turn and the stroke came out 14.6% off. Each
other crank's hinge now drives it to the first crank's angle (its speed,
plus 30 per second of the angle it is behind): every crank within 0.6° of
the first, the S's stroke as computed.

## 7. Bpp against the search

Each pen's drawn dots against its stroke, beside what the search computed
(the letter 8 cm tall):

| letter, setting | pens, bars | worst pen, drawn | computed |
|---|---|---|---|
| B, very good | 7, 34 | 1.56% | 1.46% |
| G, very good | 2, 14 | 0.76% | 0.75% |
| H, very good | 3, 18 | 1.79% | 1.79% |
| S, sloppy | 2, 12 | 3.71% | 3.79% |

Against its own computed curve, at its own crank's angle: H's pens within
0.08 mm, B's within 0.14 mm (a 10 cm letter).

Every letter at every setting, 78 drawings (`LW_ALL=1`, the crank turning
once in 6 s): every pen within 0.5% of the letter's height of what the
search computed for it, the cranks in step within 2.2°.
`tools/check-all.sh` runs the tour.

## 8. Can they be built? (2026-11-29)

In bpp the bars pass through each other, and the pens are points. Real
ones are not. William's point: a pen hangs down from its link to the
paper through every layer below. A crank's shaft comes up from the motor
under the table (its pulley and belt there too) to the crank and no
higher. A post holds each fixed pivot, and a pin between two links
passes the layers between them. Each moving link lies in its own layer,
and everything vertical must miss every link that sweeps across it in
the layers it passes. Sizes: bars 4% of the letter's height wide, pins,
posts and pens 1.5% in radius (a 3 mm bar and a 1.2 mm pin on an 8 cm
letter).

- **Straight pens** (`synthesis/stacking.py`, with the best stacking
  order and each post's side): few letters are buildable. 40% of the
  collisions are pens crossing links and 11% shafts; three quarters are
  between a letter's separate linkages, which overlap.
- **Built cleverer** (`synthesis/stacking2.py`), the same linkages:
  - **bent pens**: each a rigid bracket on its link. An arm of the link
    reaches out, in the link's own layer, from the pen's point to the top
    of the drop (37 places tried, up to 0.8 letter heights away). The pen
    drops from there, runs level in a foot layer of its own under all the
    links, and has a short tip to the paper. The arm is part of the link,
    so what passes the link's layer must miss it too. (Until 2026-11-30
    the arm was left out of the check and of bpp's drawing; William saw
    the drops floating. With it, the counts below fell by 1–3). Only
    where it helps: after the search, each pen takes its shortest drop
    that adds no collision, none if it can (`stacking2.straighten`;
    William: not every pen needs to bend). Of the 210 pens, 95 still
    bend; the search had bent 200;
  - **phases**: each linkage a fixed phase ahead of the first (the belts
    allow any), so links pass one another, and pens reach a junction, at
    different times;
  - the links' and feet's order, and each post's side (board or frame).
- **Bent links** (`synthesis/reshape.py`; William: a link may have any
  shape, so long as its pins stay put). In a link's own frame its pins
  stand still, and every vertical thing passing its layer traces a
  closed curve. If a path joins the pins clear of every such curve, the
  link bends along it. A crank can't dodge a shaft inside its circle,
  but a coupler or a dyad's link often can.
- **Eccentric studs.** In 32 of the very good linkages (one canonical
  design, repeated) the coupler's pin to the rocker and its pin to the
  first dyad are 0.5–0.8 mm apart: closer than a pin. One shared pin
  would move the pen up to 2.65% of the height, so they are kept apart on
  an eccentric stud, one stud in the coupler with two offset journals.

**In bpp** (`built.lua`, from `synthesis/make-built.py`): every letter
built three ways, every part real. Bars in their layers (bent where
they must dodge); shafts from under the table; posts; pins; pens as
built, each bent pen's arm drawn as part of its link. Each vertical
thing is checked against the links (arms too), the feet and one another
every 4 steps (900 times a turn); a collision is marked red where it
happens and named. Every pen draws its stroke as designed in all 234
runs, and none sticks. Every joint holds: a link never comes more than
0.7 mm off its post or pin (bpp measures each joint's two halves; the
`JOINTS` line). A post "from the frame" hangs from a frame overhead,
drawn as grey beams above every moving part.

| letters buildable | sloppy | ok | very good |
|---|---|---|---|
| straight pens: the search | 10 | 9 | 6 |
| straight pens: bpp | 10 | 9 | 8 |
| bent pens, phases: the search | 19 | 17 | 18 |
| bent pens, phases: bpp | 18 | 16 | 18 |
| and bent links: bpp | 19 | 17 | 18 |
| not yet (bpp, bent links) | A B M P S T X | A B D M P R S T X | A B P R S U W X |
| **taking turns, straight pens: the search and bpp** | **23** | **23** | **23** |
| not yet (taking turns) | B S U | B S U | D G S |

Where bpp and the search differ: with straight pens only at very good,
where the old search counted the eccentric studs' pins as colliding. With
bent pens, in three runs bpp finds one more: near misses the search's
120 samples a turn passed over (X at sloppy and ok: a pen's tip 2.0 mm
from another's foot, 2.8 needed; B at very good).

What remains is mostly a crank's shaft rising through another linkage's
link, and in A, S and W a pen's own stroke running over another
linkage's crank pivot. No stacking or shaping can fix those; their
linkages must move.

**Taking turns** (2026-12-01; William). Most of those collisions are
between a letter's separate linkages, so the linkages take turns: one on
the board at a time. It draws its stroke, is taken away, and the next is
built; the ink stays. Each linkage is stacked alone
(`synthesis/stacking_turns.py`: `stacking2.Letter` with one linkage), and
every pen is straight, one rod from its link to the paper: no feet, arms,
bent links or phases. And, William again:

- **Each crank turns only as far as its pen needs**, from where its
  stroke starts to where it ends, not a whole turn out and back over it:
  the shortest run of the turn whose path covers the stroke as closely as
  the whole turn does (within 0.2% more). On average 46% of a turn; the
  closed strokes (O, Q's bowl, the one-pen D) still nearly a whole one.
- **What an earlier linkage drew is left out.** B's two bowls both draw
  the middle bar; the bottom one now starts past it. At very good B's
  fifth linkage draws nothing new and is not built (209 of 210).
- **Posts stand on the floor where they can**; 53 of the 327 hang from
  the frame (taking turns, before this: 241).
- Collisions are counted over each range only, with 0.001 letter heights
  to spare (bpp's joints give a few tenths of a millimetre: without it,
  four near misses of 0.06 mm touched there).

Of the 209 linkages, 200 have no collision of their own, and 23 letters
are clean at every setting. In bpp (`built.lua`, now starting this way)
all 78 letter-settings draw their strokes, every joint holds within
0.62 mm, and bpp counts exactly the collisions the search counted, at
speed 1 and at 10 alike. The nine left are within one linkage: in B, S
and U at sloppy and ok, the pen sweeps over its own crank's shaft (or
through its coupler in U), which no bracket fixes (a bent pen alone still
meets it); in D, G and S at very good, the pen passes one of its
linkage's pins, which a bent pen would clear.

**Speed.** bpp takes one physics step a frame, so at 600 steps a second
of physics a turn took about a minute on screen. A slider (Parameters,
"speed"; `BU_SPEED`, 10 to start) takes that many steps a frame: the same
physics, ten times as fast to watch, up to forty. Turning the cranks
faster instead does not work: at ten times the crank's speed the joints
stretch up to 5 mm and G's first linkage strays 22%; it needs about 0.12°
of crank a step (4,800 steps a second at that speed), and more solver
iterations do not help.

![H, very good, built: three linkages, fifteen layers, bent pens.](fig-stack-H.png)

![M, sloppy, built in bpp: its two collisions marked red, where linkage 3's shaft meets linkage 1's crank and coupler.](fig-built-M.png)

## 9. Beyond the exhibit: one crank, and other ways (2026-11-28)

`study/STUDY.md` (in writing-machines) takes the letters further, each claim checked by a
solver that knows only bodies and pins (`study/linksolve.py`), and the
linkages in bpp too:

- **One crank, pens on several links** (`synthesis/onecrank.py`): one
  linkage of a four-bar and up to three dyads, its pens' placement solved
  by least squares. Fifteen letters come within sloppy; F within ok on
  one 6-bar (the exhibit: 14 bars on three linkages); L, T, Y within ok.
  None but O within very good. All 26 drew in bpp within 0.2% of the
  search. Of the 15, C, J and O are one stroke; the other 12 truly put
  several pens on one linkage. Built as §8 builds them (STUDY §4, "How
  many letters can one linkage draw?"), with the search told to
  keep the pens apart, 11 of the 15 sloppy ones are clean with bent pens
  (9 of the 12 with several pens),
  and L, T and Y at ok. In the rest, the shaft rises through a link that
  circles it (O, F, P), or one pen's tip passes under the other's foot
  (X, 0.4 mm short).
- **A kit of textbook parts** (rocker, Chebyshev's line, six- and
  eight-bar arcs, the oval): 404 bars for the alphabet at very good,
  against the search's 426, every part exact or within 0.25%.
- **Kempe's "Bill"**: a chain of reversors in place of the lattice (117
  bars), braced as Abbott (2008) showed (265 bars). It draws, braced,
  within 2×10⁻⁵ in the solver. Unbraced, it folds the wrong way at a flat
  moment. Bpp holds the braced chain only to k = ±2 (49 bodies, within
  1%); at k = ±3 (85 bodies) it drifts 4.6%; bigger, it jams.
- **Turning arms on gears** (Fourier): Bill in 12, 16, 20 arms; the
  alphabet in 116, 152, 192.
- **Daisy**, William's cam's word, every way (STUDY §5): the cam 0.4%
  from one printed part; gears 44 arms for very good (in bpp too);
  Kempe 193 and 517 bars (very good, 751 bars, not proven); the kit 25
  pens and 128 bars; a pen to each stroke 42 bars, sloppy only; one
  linkage 31%.
