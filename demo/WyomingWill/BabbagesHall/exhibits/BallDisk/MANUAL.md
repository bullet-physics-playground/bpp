# Thomson's Ball-and-Disk Integrator: a manual

`MANUAL.pdf` beside this file is a typeset copy of it. In Babbage's Hall,
press `H` at the integrator to open it.

How to work James Thomson's integrator: multiplying with it, integrating
a curve, reading it, and the mistakes to avoid. Why it integrates, how to
use the exhibit, and making one.

The drawings are made by `manual/make-figures.py` from the exhibit's own
sizes and problems (`parts/ball-disk.scad`, `lib/ball-disk.lua`); the
pictures of the exhibit are screenshots.

**The whole idea in one paragraph.** A disc turns. A ball rests on it at
a distance y from its centre, and under the ball the disc's face moves
2π y for every turn. The ball passes that motion up to a cylinder lying
on it, whose surface moves the same 2π y: the cylinder, 1 cm in radius,
turns y times for every turn of the disc. Move the ball while the disc
turns, and each little turn dx of the disc adds y dx to the cylinder: it
turns by the integral of y dx.

**Contents**

1. The machine
2. Multiplying
3. Integrating a curve
4. Why it integrates
5. Moving the ball: rolling and sliding
6. Mistakes, and how to avoid them
7. Using the exhibit
8. What the exhibit shows you
9. Making one

![The exhibit: the machine, and the slate beside it](manual/fig-exhibit.png)

## 1. The machine

![The integrator, from the parts file](manual/fig-machine.png)

- **The disc**, 16 cm across, turns on an upright shaft. Its turns are
  **x**: a hundred marks round its edge, the tenths numbered, read against
  the **index** at the front. The hand turns it by its knurled rim.
- **The ball**, a 1 inch steel ball, rests on the disc. It sits loose in
  a **cage** at the end of the **carriage**'s arm: the cage keeps it in
  place across the disc and along the radius, and lets it turn any way and
  rise and fall.
- **The carriage** slides along two rails behind the disc, moving the
  ball along a radius. The ball's distance from the disc's centre is **y**,
  read on the **scale** under the carriage's pointer, in centimetres:
  positive to the right of the centre, negative to the left.
- **The cylinder**, 2 cm across, lies on the ball with its axis along the
  same radius, over the disc's centre. Its shaft's ends ride in upright
  slots in two posts, so it rests on the ball by its weight and presses
  the ball onto the disc. A red stripe along it shows it turning.
- **The dial**, on the cylinder's shaft beside the right-hand post: a
  hundred marks round its rim, the tenths numbered 9 mm high, read at the
  front against the index on its own stand.

![Side and end views: the ball at y, and what rolls what](manual/fig-principle.png)

## 2. Multiplying

Hold the ball still and turn the disc: the cylinder turns y for every turn.

1. With the disc still, set the ball at y on the scale: say 3 cm.
2. Read the dial: say 0.00.
3. Turn the disc steadily, anticlockwise seen from above, and count its
   turns on the index: 4.
4. Read the dial again: 12.00. The product, 3 × 4, is the dial's turns.

The ball past the centre, at −2.5, turns the cylinder backwards: 2 turns
of the disc, −5 on the dial. The ball at the centre turns it not at all,
however long the disc turns. Turning the disc the other way changes the
sign too.

## 3. Integrating a curve

Now move the ball while the disc turns, keeping y at the height of a
curve at x, the disc's turns so far. Each little turn dx adds y dx to the
dial: after the whole run it reads the area under the curve, ∫ y dx.

**Squares.** Lead the ball out 2 cm for every turn of the disc, y = 2x.
After 3 turns the ball is at 6 and the dial reads 9: the area under
y = 2x from 0 to 3 is 3². After 2.5 turns it reads 6.25.

**Through the centre.** Start the ball at −5 and lead it 2 cm a turn for
five turns, to +5. For the first two and a half turns the ball is left of
the centre and the cylinder turns back, to −6.25; for the rest it is
right of it and turns forward the same: the dial ends where it began.

**A wave.** Lead the ball along y = 5 sin(πx / 2): out to 5 at one turn,
back to 0 at two, to −5 at three, 0 at four. Half a wave (two turns)
reads its area, 20 / π = 6.37; a whole wave reads 0, the area below
cancelling the area above.

![The three ways: y against x above, the cylinder's turns below; the dots are what each problem reads](manual/fig-ways.png)

A machine that turns a curve's height into the area under it is the heart
of the harmonic analyser: Kelvin's (1878) led five of these balls along a
tide record at once, their discs geared to turn as different waves, and
their cylinders read how much of each wave the tide held.

## 4. Why it integrates

At a distance y from the disc's centre, a point of the disc's face goes
round a circle of 2π y every turn. The ball rests on that point and is
rolled by it, turning about a horizontal axis along the radius; its top
moves the same distance the other way. The cylinder rests on the top and
is rolled by it: its surface moves 2π y too. Its round is 2π a, so it
turns y / a: with a = 1 cm, exactly y turns.

For a small turn of the disc, dx, the cylinder turns y dx. As the ball
moves, y changes from one small turn to the next, and the cylinder adds
them all up:

> the cylinder's turns = (1 / a) ∫ y dx

Nothing slides in the direction that counts: the disc rolls the ball, and
the ball rolls the cylinder. That was Thomson's improvement on the
planimeter's wheel (earlier in the hall), which rolls one way while it
slides the other.

## 5. Moving the ball: rolling and sliding

![Moved along the radius, the ball rolls on the disc and slides along the cylinder](manual/fig-radial.png)

Along the radius neither the disc's face nor the cylinder's surface moves.
A ball pushed along between them can roll on one of them, but not on both:
rolling on the disc, its top goes twice as fast as its centre, along the
cylinder. The exhibit measured which: the ball rolls on the disc, which
carries its weight and the cylinder's, and slides along the cylinder.
That slide is along the cylinder's axis, so it doesn't turn it: the
reading is unchanged. In the tours, leading the ball along a curve, the
cylinder strayed from the integral along the ball's path by at most 0.002
turns, a fifth of a mark on the dial (`FINDINGS.md` section 5).

## 6. Mistakes, and how to avoid them

- **Moving the ball with nothing to integrate.** With the disc still, the
  cylinder doesn't turn wherever the ball goes: set the ball first, then
  turn. (So the dial needn't be zeroed: read it before and after.)
- **Counting the disc's turns wrong.** A tenth of a turn too many, with the
  ball at 5, is half a turn on the dial. Read the disc's index as you read
  the dial.
- **The sign.** The ball left of the centre counts backwards; so does the
  disc turned clockwise. Watch the dial's direction, not only its marks.
- **Slipping.** If the ball slips on the disc or the cylinder, the reading
  is short. A dirty or oily disc, or a cylinder too light, lets it slip:
  clean them, or weight the cylinder (`README.md`, calibrating).
- **The ball off the line.** The ball must run under the cylinder's axis,
  on a radius: off it, the cylinder meets it on its side and the disc
  under it moves partly along the radius, and the reading is short.

## 7. Using the exhibit

The slate beside the machine shows, under a line of what is happening:

- **DISC x**: the disc's turns since the problem began;
- **BALL y**: where the ball is, in cm from the disc's centre;
- **READS**: the cylinder's turns since the problem began;
- **SHOULD**: the integral of the problem's y from 0 to x: what it should
  read now.

In the hall, Tab steps through the three ways; each has its own label on
the lectern, and PgDn turns its pages.

| Key | |
|---|---|
| `1` to `4` | a problem: the hand sets the ball, then turns the disc, leading the ball along y(x) |
| `Return` | the last problem again |
| `M` | close up on the ball, the cylinder and its dial (again: back) |
| `T` | the tour: the four problems in turn |
| `H` (or `F1`) | this manual |

Sliders: **turn**, how fast the hand turns the disc (0.1 to 1 turn a
second), and **speed**, simulated seconds per real second.

![Close up (M): the ball between the disc and the cylinder, the stripe and the dial](manual/fig-close.png)

## 8. What the exhibit shows you

The disc, the ball and the cylinder are bodies, and turn each other by
friction alone; every reading is the cylinder's own turning. The hand
turns the disc and moves the carriage: it knows y(x), and nothing else.
The slate's SHOULD is the script's arithmetic, for comparison. The cage
is a joint, not walls: a printed cage would rub the ball a little as it
turns (`FINDINGS.md` section 8).

## 9. Making one

Every part but the ball, the rods, the bearings and the board is printed:
`README.md` lists them, what to buy, how to put them together, and how to
calibrate the cylinder.
