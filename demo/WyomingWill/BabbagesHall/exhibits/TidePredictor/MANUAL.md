# Kelvin's Tide Predictor: a manual

`MANUAL.pdf` beside this file is a typeset copy of it. In Babbage's Hall,
press `H` at the tide predictor to open it.

How a machine of cranks and one cord predicts the tide: why the tide is a
sum of waves, how the machine adds them, how to set it for a date, how to
read its paper, how close it comes to NOAA's own predictions, the mistakes
to avoid, and how to make one. Then the exhibit in the hall.

The picture of the machine is OpenSCAD's drawing of the printed parts,
put together as in `parts/tide-predictor.scad`, the same shapes the
simulation turns; the waves are worked by `lib/astro.lua`, the same
numbers the cranks are set from; the pen's line is the simulation's own
(`manual/make-figures.py`).

**The whole idea in one paragraph.** The Moon and the Sun each pull the
sea in a rhythm of their own: the Moon's twice a day comes round every
12.42 hours, the Sun's every 12, and their tilts and distances add more,
each at its own steady speed. At any port the tide is the sum of these
waves, each with a height and a lag that were measured there once and do
not change. So a machine that turns a crank for each wave at its own speed,
each crank as long as its wave is high and set to its lag, and adds up
where the cranks are, draws the tide for any day ahead. Kelvin built it in
1872: each crank lifts a pulley, one cord runs over and under every
pulley, and the cord's end moves by twice the pulleys' heights added up.
A pen on that end draws the tide.

## 1. The tide as a sum of waves

![Four of Boston's twelve waves for two days from midnight GMT, 1 January 2027, and the sum of all twelve: the tide.](manual/fig-waves.png)

Each wave is called a **constituent**, with a name from Kelvin's day:
**M2** for the Moon's twice a day, **S2** for the Sun's, **K1** and **O1**
for the once-a-day tides that the Moon's and Sun's tilt from the equator
make. A constituent's **speed** (degrees an hour) is fixed by astronomy;
its **amplitude** (how high) and **phase** (how late after the astronomy)
are the port's own, found by fitting a long record of its tides.

At Boston M2 is by far the largest, 1.37 m either way. The others beat
against it: where S2 is in step with M2 the tides run high and low
(springs), where it is against it, small (neaps), about a fortnight
apart; K1 and O1 make the day's two high waters unequal (in the figure,
the second high of each day is lower). The machine carries Boston's twelve
largest:

| Name | What it is | Metres | Degrees an hour |
|---|---|---|---|
| M2 | the Moon, twice a day | 1.371 | 28.98 |
| N2 | the Moon nearer and farther in its month | 0.305 | 28.44 |
| S2 | the Sun, twice a day | 0.208 | 30.00 |
| K1 | the Moon's and Sun's tilt, once a day | 0.143 | 15.04 |
| O1 | the Moon's tilt, once a day | 0.116 | 13.94 |
| L2, NU2, 2N2 | more of the Moon's month | 0.068, 0.066, 0.041 | 29.53, 28.51, 27.90 |
| K2 | the Moon's and Sun's tilt, twice a day | 0.059 | 30.08 |
| P1 | the Sun's tilt, once a day | 0.047 | 14.96 |
| M4, M6 | the shallow water distorting M2 | 0.023, 0.029 | 57.97, 86.95 |

## 2. The machine

![One column: its frame, its mitre gear off the main shaft, its train of spur gears, its yoke with the pulley in front, on two rails.](manual/fig-column.png)

Along the back runs the **main shaft**, turned by the **hand** (a crank at
its left end). It turns once in 12 hours of tide, S2's speed. At each of
twelve **columns** a pair of mitre gears takes its turning forward, and two
pairs of spur gears change its speed to the column's constituent: M2's
train is 21/32 x 53/36, which turns 0.966146 times the main shaft, where
M2 should turn 28.984104/30 = 0.966137 times: a thousandth of a per cent
fast, an hour of tide gained in about twelve years. S2's column needs no train.

Each column's last shaft carries its **crank**: a disc with a pin, its
distance from the centre the constituent's amplitude at 3.1 cm a metre of
tide (M2's 4.25 cm). The pin runs in a slot across a **yoke** that slides
up and down on two rails, so the yoke rises and falls exactly as the
crank's sine, and carries the column's **pulley**. The crank is hidden
behind the yoke, so in the exhibit a red line on the pulley's face turns
as the crank does, pointing to its pin. Each column's line goes round at
its own constituent's speed, so you can watch their phases drift apart
and come back together, the springs and neaps in the making.

![The machine at work: the blue cord over the yokes' pulleys and under the fixed pulleys between them, the guide at the right, and the pen drawing on the paper.](manual/fig-exhibit.png)

The **cord** is fixed at the left end. It goes over the first column's
pulley, down and under a fixed pulley between the columns, up and over the
next column's pulley, and so on, then over a **guide** at the right and
down to the **pen**. When a column's pulley rises by d, both runs of cord
beside it are d longer, so 2d of cord is taken up and the pen rises 2d.
Every pulley does this at once: the pen stands at **twice the sum** of the
pulleys' heights, that is, at the tide, 6.2 cm a metre. The **paper**
moves past the pen, 1 cm an hour of tide, drawn by a drum at its right
end that the main shaft, carried on to it, turns through a pair of
crossed helical gears, half a turn in 12 hours.

## 3. Setting it for a date

A constituent's wave at a moment is its amplitude times the cosine of its
argument: the astronomy's angle at that moment (V0 + u) less the port's
phase. Kelvin's operator read V0 + u for the start of the year from
tables, and set each crank by hand. The exhibit works them out
(`lib/astro.lua`, Schureman's formulas) and prints them at the start of
its tour.

**Worked example: 0h GMT, 1 January 2027.** For each crank, three things:

1. **Its throw.** The amplitude times the node factor f times 3.1 cm a
   metre. The node factor is how the Moon's orbit, tilting round once in
   18.6 years, swells or shrinks the lunar tides that year. M2: 1.371 x
   0.971 x 3.1 = **4.13 cm**. K2 in 2027 is only 0.519 of its mean, L2 1.275.
   On the printed crank, turn the screw through the rim until the pin's
   block stands that far from the centre.
2. **Its angle.** V0 + u less the phase: for M2, 167.5 - 109.2 = **58.3
   degrees** (the tour prints it as "at 58.3 deg"). Turn the crank so its
   pin points there, measured from straight up, clockwise as you look at
   the front (every crank turns clockwise).
3. **Its throw's direction**: the pin out along the channel, away from
   the screw's head.

Then the **season**: the sea stands higher in autumn and lower in winter
(the constituents SA and SSA, once and twice a year). For early January
at Boston it is 4.5 cm low; screw the cord's fixed end that much (at 6.2
cm a metre: 2.8 mm) so the pen's zero is mean sea level.

The whole table for 1 January 2027:

| | M2 | N2 | S2 | K1 | O1 | L2 | NU2 | K2 | P1 | 2N2 | M4 | M6 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| throw, cm | 4.13 | 0.92 | 0.64 | 0.49 | 0.41 | 0.27 | 0.20 | 0.09 | 0.15 | 0.12 | 0.07 | 0.08 |
| angle, deg | 58.3 | 355.4 | 213.8 | 169.6 | 323.2 | 291.9 | 345.0 | 64.8 | 144.8 | 283.0 | 305.9 | 221.1 |

## 4. Turning it and reading the paper

Turn the hand forward, steadily. Before the pen's first mark, turn a
little and stop: that takes up the play in every train in the turning
direction, so each crank is where its gears say (and turn only forward
after that). Each turn of the hand is 12 hours of tide.

On the paper, the pen's line is the tide at Boston: up is high water. The
red line along the middle is mean sea level, a tick on the top edge each
hour (longer each six), and a line down the paper at each midnight GMT
(Boston's local time is 5 hours behind). Read a height from the red line,
6.2 cm on the paper a metre of tide; read a time from the ticks, 1 cm an
hour.

**Worked example.** On the morning of 1 January 2027 the line's highest
is 11.0 cm (hours) from the first midnight and 8.2 cm above the red line:
high water at about **11:00 GMT** (06:00 in Boston), **+1.32 m**. NOAA's
table says 10:52 and +1.36 m.

## 5. How close it comes

![The pen's line for three days, each tide hour, against NOAA's hourly predictions and its highs and lows.](manual/fig-noaa.png)

NOAA predicts Boston's tide by the same sum, with 37 constituents. Against
their predictions for 1 to 3 January 2027 the pen's line comes within
**3.8 cm** of sea level RMS (9.5 at most). Its eleven highs and lows come
within **5 minutes** RMS of NOAA's and **2.5 cm**. Two things make up the
difference:

- **The 25 constituents left out**, each a few centimetres or less: the
  twelve's own sum, worked exactly, is 2.9 cm from NOAA's.
- **The machine's play**: the gears' backlash, the pins' fit in their
  slots, each a fraction of a millimetre, together 2.5 cm of sea (1.5 mm
  on the paper) about the twelve's sum.

## 6. Mistakes to avoid

- **Setting the cranks for local time.** NOAA's phases, and the angles
  here, are for GMT. Starting at local midnight in Boston means starting
  5 hours later; work the angles for that hour (each crank's angle grows
  by its speed times 5).
- **Leaving out the node factors.** Setting every crank at its mean
  amplitude puts K2 twice as high as it should be in 2027, L2 a fifth
  too low.
- **Turning backwards.** The play in every train takes up the other way,
  and each crank lags a little; turn forward from before your start.
- **Reading the wrong way round.** The paper moves to the right, away
  from the pen, so time runs from right to left along it: the newest
  line is at the pen.
- **Forgetting the season.** Without it the whole line stands 4.5 cm
  high in January (and low in the autumn).

## 7. The tide predictor in the hall

West bay 10. The tour starts by itself: the machine set for 0h GMT, 1
January 2027 (the console prints its table, as in section 3), the cord
and pen settle for 2 seconds, the hand turns three days (72 hours of
tide, a day every 10 seconds of the machine), and the pen's line is
checked hour by hour against NOAA's and its highs and lows against
theirs. The console ends `RESULT tide predictor tour: PASS`.

The slate beside the paper shows the hour of tide, the sea the pen shows,
the twelve's sum (what it should show), and NOAA's for that hour.

| Key | |
|---|---|
| Space | the hand turns, or stops (after the tour): on into the year |
| V | close to the paper and the slate (in the hall: Tab), and back |
| H, F1 | this manual |

Sliders: **hand** (how fast the hand turns: 0.2 turns a second is a day in
10 seconds) and **speed** (simulated seconds a real second). The machine
is a big one to simulate, and runs slower than real time.

Hover over a column's crank for its train and speed, over a yoke for its
constituent, over the paper or the pen for what they show.

## 8. Making one

The machine is about 1.7 m long and 40 cm high, its parts printed: each
column's gears, crank, yoke and frame, the pulleys, the feet and bearings,
the paper's drum and its gears, and the Differential's mitre gears.
`README.md` has the parts, what to buy, and how they go together.
