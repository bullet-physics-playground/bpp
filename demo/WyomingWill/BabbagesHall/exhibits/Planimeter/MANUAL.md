# Amsler's Planimeter: a manual

`MANUAL.pdf` beside this file is a typeset copy of it. In Babbage's Hall,
press `H` at the planimeter to open it.

How to measure an area with Amsler's polar planimeter: setting it up,
tracing, reading the wheel, the pole inside the figure, and the mistakes
to avoid. Why it gives the area, how to use the exhibit, and making one.

The drawings are made by `manual/make-figures.py` from the exhibit's own
sizes and outlines (`lib/planimeter.lua`).

**The whole idea in one paragraph.** A wheel on the tracer arm, its axle
along the arm, rolls only as far as the arm carries it sideways; slid
along its axle, it doesn't turn. So as you lead the tracer round a figure,
the wheel adds up how far the arm has swept across the paper. Sweeping out
along the figure's far side and back along its near side, the arm covers
the paper between them once more going out than coming back, and what the
wheel is left with, times the arm's length, is the figure's area. On this
one a turn of the wheel is 100 cm².

**Contents**

1. The instrument
2. Measuring an area
3. The pole inside: the zero circle
4. Why it gives the area
5. Mistakes, and how to avoid them
6. Using the exhibit
7. What the exhibit shows you
8. Making one

![The exhibit: the pole, the two arms, the hand at the tracer, the four figures, and the slate on its easel](manual/fig-exhibit.png)

## 1. The instrument

![The planimeter from above, the pole outside the four figures](manual/fig-instrument.png)

- **The pole**, O: a weight with a needle under it, pressed into the
  paper. It stays where you put it.
- **The pole arm**, R = 20 cm, turns about the pole. At its other end, the
  **elbow**, E, a steel ball.
- **The tracer arm**, L = 20 cm, sits on the ball by a cup at one end and
  swings freely about it. At its other end, the **tracer point**, T, with a
  knob to hold it by.
- **The wheel**, on a carriage beside the tracer arm, a = 15 cm from the
  elbow, 5 cm short of the tracer point (Amsler's own sat near the elbow;
  where it sits along the arm changes only the zero circle, section 3). Its axle is parallel to the arm, its rim on the paper. The rim is
  5 cm round. Beside the rim, on the same axle, the **drum**: 100
  divisions, read against a **pointer**; a red pin standing out of the
  wheel shows each whole turn.

One turn of the wheel is L times the rim's 5 cm: 100 cm². One division of
the drum is 1 cm².

![What the wheel counts: carried across the arm the rim rolls, along it the rim slides](manual/fig-wheel.png)

## 2. Measuring an area

1. Lay the drawing flat, and stand the pole outside the figure, where
   the tracer can reach every part of it with the arms neither straight
   nor folded tight: here 27 cm from the figure's middle.
2. Put the tracer point on a mark on the outline (here a red arrow, which
   also points the way round).
3. Read the wheel: whole turns from the red pin (or a counting dial, on
   a real one), and hundredths on the drum. Write it down: say 0.982.
4. Lead the tracer round the outline **clockwise**, steadily, back to the
   mark. Don't lift it.
5. Read the wheel again: say 1.982. The area is 100 cm² times the
   difference: 100 × (1.982 − 0.982) = 100 cm².

**A worked example.** The square, 10 cm a side. The wheel reads 0.000 at
the start mark, and 1.000 after one clockwise trip round: 100 cm². The
circle of radius 5.64 cm, the triangle of side 15.20 cm and the trefoil
are all 100 cm² too, and each takes one turn; there is no need to know
their shapes' formulas.

Going round anticlockwise the wheel turns back the same amount: the
difference comes out negative, the same size.

## 3. The pole inside: the zero circle

A figure too big to reach round from outside can be measured with the
pole inside it. Then both arms go once round the pole as well, and the
wheel reads the area *less* a fixed amount: the area of the **zero
circle**, the one circle round the pole the tracer can go round without
the wheel turning at all. On it, the tracer arm meets the line from the
pole always at the same angle, so the wheel's motion is all along its
axle: it only slides.

![The pole inside: the circle of 28 cm, the zero circle, and the wheel on it](manual/fig-zero.png)

Its area is π (R² + L² − 2aL): here π (400 + 400 − 600) = 200π =
628.3 cm², its radius √200 = 14.14 cm. (On a real planimeter the maker states it for each
setting of the tracer arm.)

**A worked example.** The circle of radius 28 cm round the pole: the
wheel goes from 0.000 to 18.347 turns. The area is 100 × 18.347 + 628.3 =
2463.0 cm², and π × 28² = 2463.0. Round the zero circle itself the wheel
stays where it was, and 0 + 628.3 is its area.

Inside the zero circle the wheel turns backwards: a circle of 10 cm round
the pole (314.2 cm²) would read −3.142 turns, and −314.2 + 628.3 =
314.2.

## 4. Why it gives the area

Follow the square round. Going right along its far edge, the tracer arm
sweeps the strip of paper between the edge and the elbow's path, and the
wheel rolls the strip's area over L. Coming back along the near edge, the
arm sweeps back over the same strip less the square, and the wheel rolls
back that much. The two sides going up and down add little, and what
they add they take away again. What is left on the wheel is the square's
area over L.

![Out along the far edge, back along the near edge: the square is left](manual/fig-strips.png)

Exactly: if the tracer arm's direction is u, the wheel's step across it
is ds, and the arms' angles change by dθ and dφ, the area the tracer goes
round is

A = L s + ½ R² Δθ + (½ L² − aL) Δφ

(it is Green's theorem: the area is a sum round the edge). With the pole
outside, both arms come back to where they started, Δθ = Δφ = 0, and
A = L s. With the pole inside, each has gone once round, Δθ = Δφ = 2π,
and A = L s + π (R² + L² − 2aL). The exhibit's `lib/planimeter-test.lua`
checks this for its six figures and 400 random ones.

The wheel may sit anywhere beside the arm: its sideways place makes no
difference, only its place along the arm, and that only to the zero
circle.

## 5. Mistakes, and how to avoid them

- **Not coming back to the start.** The wheel measures the region the
  tracer has gone round; stopping short leaves a strip out.
- **Lifting the tracer, or letting the pole move.** Every step must be
  carried by the arms: keep the needle in the paper.
- **Forgetting the zero circle** with the pole inside, or adding it with
  the pole outside. If the arms have gone round the pole, add it.
- **The arms nearly straight or folded.** The wheel then has little
  to go on; set the pole so that the elbow's angle stays between about 30
  and 150 degrees (here 41 to 126).
- **A wheel that slips.** On glossy paper, or with a blunt rim, the wheel
  slides when it should roll and reads short. Use a matt paper, and keep
  the paper flat: a ridge lifts the wheel off.
- **Tracing in jerks.** Lead the tracer steadily. The exhibit's hand
  slows to a stop at each corner and sets off again.
- **Not calibrating.** A home-made wheel is never exactly the size drawn:
  measure a known figure first (section 8).

## 6. Using the exhibit

In the hall, walk to east bay 6 and step in; Tab steps on to the pole
inside, each with its own lectern card.

**The pole outside.** Press 1 (the square), 2 (the circle), 3 (the
triangle) or 4 (the trefoil). The hand brings the tracer to the
figure's start, the slate on the easel writes down the wheel, the hand
leads the tracer once round, and the slate shows the wheel again, 100 cm² times
the turns between, and the figure's area worked out.

**The pole inside.** Press 1 (the circle of 28 cm) or 2 (the zero
circle). The slate's third line adds 628.3 cm².

![Close up (`M`): the wheel with its red pin, the drum and its pointer, and the tracer point with the hand on it](manual/fig-close.png)

| Key | |
|---|---|
| `1`–`4` | trace that figure (inside: `1`, `2`) |
| `Return` | the last figure again |
| `M` | close up on the wheel and the tracer point, following them; again, back |
| `T` | the tour: every figure in turn |
| `H` | this manual |

The **hand** slider sets the tracing speed (1 to 8 cm a second), and
**speed** how fast the simulation runs.

## 7. What the exhibit shows you

The pole arm, the tracer arm with its carriage, and the wheel are bodies
in the simulation; the wheel turns on its axle only by the paper's grip
on its rim, and the reading is its own turning. The hand leads the
tracer point along the outline and does nothing else. Each reading is
checked against the area of the path the tracer actually went round:
within 0.04 cm² for the figures of 100 cm², and 0.12 cm² for the circle
of 28 cm, against the drum's 1 cm² divisions.

Getting the wheel to roll as it should took a change to bpp itself:
`FINDINGS.md` tells how.

## 8. Making one

Every moving part prints (`README.md` lists them; `make-stls.sh` makes
the files): the pole, the pole arm, the tracer arm with its carriage, the
knob and the wheel. Buy a 6 mm steel ball, a 2 mm axle and two pointed
grub screws, a needle, two M8 nuts and some pins; any flat board will do.
Print the figures at their true size from `manual/sheet-outside.pdf`
(each sheet has a 10 cm rule to check the print).

Then calibrate: trace the square, or a circle you draw with compasses,
several times with the pole outside, and take the mean. If 100 cm² reads
1.012 turns, your wheel's rim is 5 / 1.012 = 4.94 cm round: divide every
reading by 1.012, or move the tracer point to make the arm 20 × 1.012 =
20.24 cm long, and a turn is 100 cm² again.
