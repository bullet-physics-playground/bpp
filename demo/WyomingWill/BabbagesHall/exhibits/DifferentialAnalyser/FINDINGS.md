# The Differential Analyser: what was measured

East bay 10. Begun (2026-12-19) with its riskiest part,
Bush's torque amplifier, then the bare loop, two of Thomson's integrators
and two amplifiers solving y'' = -y; then (2026-12-20) the whole machine,
its shafts, meshing gears and pen; and the exhibit
(`differential-analyser.lua`), on show the same day.

**In short:** bands of beads on turning drums amplify a torque about 16
times, with nothing in the script told the capstan's law; the loop draws
its sine and cosine; and the circle they make grows a little each wave,
by eight times the distance the balls lag, which is nearly all of the loop's error.

## The machine

Vannevar Bush's Differential Analyser (MIT, 1931; *The Differential
Analyzer*, Journal of the Franklin Institute 212) joined integrators by
shafts in a loop, so that each one's answer led another. An integrator's
wheel turns by friction alone and can push almost nothing, so each drove a
torque amplifier, Henry Nieman's of Bethlehem Steel (1925). Two drums turn
all the time, opposite ways, a friction band round each; the input shaft
holds the bands' slack ends, the output shaft their tight ends. The input
a little ahead tightens one band, and that drum drags the output after it.

William's choices (2026-12-19): the Analyser before the Difference Engine;
y'' = -y first; Bush's capstan amplifier, not follower motors. Then
(2026-12-20): one turn of band, not two; the circle's growth shown first,
and a frontlash unit that closes it as a second way (Tab).

## One band on a drum (`tests/capstan-test.lua`)

A band of beads (radius 2 mm, joined by ball joints) wound on a drum 3 cm
across that turns once a second under it. A steady pull on its tail; the
pull at its other end read from a spring. The capstan's law says the gain
is e^(mu x the angle wound). Bands' friction 0.25, 100 solver passes.

| Turns | Tail's pull | Band | Steps a second | Gain | The law |
|---|---|---|---|---|---|
| 2 | 0.05 N | 1 g | 2400 | 19.4 | 23.1 |
| 2 | 0.05 N | 1 g | 4800 | 23.7 | 23.1 |
| 2 | 0.2 N | 2 g | 2400 | 9.3 | 23.1 |
| 2 | 0.2 N | 2 g | 4800 | 22.9 | 23.1 |
| 1 | 0.05 N | 1 g | 2400 | 5.5 | 4.8 |
| 3 | 0.05 N | 1 g | 2400 | 9.1 | 111.3 |
| 2, beads loose | 0.05 N | 1 g | 2400 | 3.3 | 23.1 |

- **The beads must keep their lanes.** Free to stray sideways they thrashed
  at 20 to 75 cm/s across the drum, spinning at hundreds of radians a
  second, and the friction went into that: a gain of 3.3 (1.8 at 0.2 N).
  A real band is flat, and stiff across its width, so each bead is held to
  its own place along the drum and turns about the drum's axis only.
- **The finer the steps, the nearer the law**; at 2400 the band carries
  about 1 N and no more. Three turns failed at 2400: use one or two.
- One turn gives a little more than the law (5.5 for 4.8). The band's own
  weight on the drum is a likely cause; not looked into.

## The amplifier (`tests/amplifier-test.lua`)

Two drums, two bands (two turns each, 1 g). The input led to and fro a
whole turn in 8 s, the output rubbing against a steady load.

| Run | Load, N cm | Input gives, N cm | Gain | Output lags |
|---|---|---|---|---|
| as built | 0.5 | 0.032 | 15.8 | 13.8 degrees |
| | 0.1 | 0.0065 | 15.4 | 3.3 |
| | 2 | 0.120 | 16.5 | 45.9 |
| 4800 steps | 0.5 | 0.032 | 15.5 | 3.9 |
| one turn of band | 0.5 | 0.127 | 3.9 | 7.2 |
| 1200 steps | 0.1 | 0.0066 | 15.1 | 12.8 |
| 40 passes | 0.1 | 0.0062 | 16.2 | 7.7 |

The gain hardly changes with the load; the lag grows with it. The lag is
the band's stretch, and in the simulation that is the solver's, not a real
band's (it falls with finer steps).

## The loop (`tests/loop-test.lua`)

Two integrators, the sizes and weights of `exhibits/BallDisk`, both discs
turned together (0.25 turns a second: x). Each cylinder turns an
amplifier's input through a springy coupling; each output leads the other
integrator's ball by a screw of 1 cm a turn, one of the two crossed. The
first ball starts at 4 cm (y = 4, y' = 0). One whole wave takes 2 pi turns
of the discs, 26 s.

The balls follow 4 cos x and 4 sin x. After a whole wave the circle's
radius has grown:

| Run | Balls behind, cm | 8 x that | Radius grew, cm | Integrators slipped, radians | Computing, s a second |
|---|---|---|---|---|---|
| as built | 0.0187, 0.0186 | 0.149 | 0.142 | 0.025, 0.053 | 5.0 |
| screw five times softer | 0.0336, 0.0332 | 0.267 | 0.247 | 0.025, 0.053 | 5.0 |
| and carriages rubbing 1 N, not 0.2 | 0.0552, 0.0546 | 0.439 | 0.415 | 0.043, 0.088 | 5.3 |
| one turn of band | 0.0115, 0.0115 | 0.092 | 0.084 | 0.109, 0.220 | 2.8 |
| 4800 steps | 0.0081, 0.0081 | 0.065 | 0.069 | 0.013, 0.028 | 10.5 |
| 40 passes | 0.0385, 0.0380 | 0.306 | 0.282 | 0.029, 0.060 | 2.9 |
| 1200 steps | it fails: the bands let go | | | | |
| no amplifiers | 0.0190, 0.0190 | 0.152 | 0.114 | 0.431, 0.854 | 0.2 |

- **The growth is the lag.** A ball always d behind where it should be,
  whichever way it goes, adds energy to the wave: the radius grows by 8d a
  wave (d the mean of the two). Seven runs out of seven are near it. Bush's
  machine had the same fault from the play in its gears, and he fitted
  "frontlash" units, small gear trains that led a shaft by as much as the
  play had held it back. One of those, or less lag, is what would close
  the circle.
- **What the amplifiers do here.** Without them the loop still runs: in
  the simulation a ball grips perfectly up to its limit. But the
  cylinders then give 0.19 N cm, of at most about 0.47, and slip 16 times
  as much (0.43 and 0.85 radians a wave, against 0.025 and 0.053). With
  them they give 0.018.
- **One turn of band looks best so far:** half the cost and less growth,
  for four times the slip, still small.

## The whole machine (`lib/machine.lua`, `tests/machine-test.lua`)

![The pen's circle over two waves](tests/fig-circle.png)

The two integrators stand side by side, the same way round, their radii
front to back. Behind each cylinder, on its axis, is its amplifier, whose
output shaft runs on to the back. Each integrator's lead screw lies at its
right. Two cross shafts join them through mitre gears (the Differential's,
as the tide predictor uses them): A, at the back, from amplifier 1 to
screw 2, crossed; B, in front of it, from amplifier 2 to screw 1. A main
shaft under the discs turns both by two more pairs. The pen is where two
bars cross on a board at the back, the upright one moved along by a screw
thread on A (y'), the level one by an upright screw turned by B (y), both
1.5 cm a turn, so the drawing is 12 cm across.

- **Both screws at the right.** Made as mirror images, the two cross
  shafts would run through the other drive. The same way round, B's ends
  lie between A's and nothing crosses.
- **Which way a mitre turns.** A gear on a cross shaft facing +x turns a
  shaft from the front the same way round its own axis; facing -x, the
  other way. B's two face the same way, so screw 1 turns as amplifier 2.
  A's face opposite ways, and that is the minus sign in y'' = -y.
- **The gears need a little play.** At their exact places the mitres' teeth
  meet with none, and a train of them held fast against 0.2 and 1 N cm
  (5 turned it). The tide predictor's motor hides this. Each gear backed
  off 0.2 mm, 0.02 N cm turns the train.

After about one wave (26 s), one turn of band, against 4 cm:

| Run | Balls behind, cm | 8 x that | Radius grew, cm | Computing, s a second |
|---|---|---|---|---|
| as built | 0.0175, 0.0174 | 0.139 | 0.136 | 4.6 |
| gears backed off 1 mm, not 0.2 | 0.0237, 0.0236 | 0.189 | 0.168 | 4.4 |
| two turns of band | 0.0195, 0.0189 | 0.154 | 0.151 | 7.1 |
| 4800 steps a second | 0.0101, 0.0101 | 0.081 | 0.086 | 9.4 |

- **The law of the bare loop holds**: the growth is 8 times the lag. It
  grows more than the bare loop did with one turn of band (0.136 cm a wave
  against 0.084): the gears and shafts are new, and the band is lighter
  (0.5 g, not 1). How much is due to each was not measured.
- **It goes on at the same rate**: over two waves the pen's radius went
  from 4.000 to 4.133 to 4.276 cm (the figure; `tests/fig-circle.py`).
- **The pen follows the balls** to 0.006 cm.
- The cylinders give 0.11 N cm at most; the screws take 0.19.

## What is idealised, so far

- The drums keep their place and speed whatever the bands do; the exhibit
  draws a motor and two belts, one open, one crossed, turning as they do.
- The screw threads (the carriages', the pen bars') are worked out: a
  stiff spring between where the thread has the nut and where it is, its
  push given back to the shaft as a torque, and a steady rubbing (0.2 N a
  carriage, 0.05 N a bar; both guesses).
- The main shaft's motor is strong.

## The exhibit (`differential-analyser.lua`)

The same machine, the upright screw 1.5 cm farther right (out of the
drawing's way), on a frame that is only drawn. Its tour, two waves: a wave
took 1.004 of 2 pi; the radius 4.133 cm after one, 4.274 after two, 0.137
a wave, the lag (0.0174 cm, both balls) asking for 0.139; the pen within
0.006 cm of the balls. It passes on its own and in the hall.

**Drawing.** bpp draws a body by the object it was added with, along that
object's own axes. The first pictures had the discs upright, sweeping
through their cylinders, while the physics had them flat (William saw it).
So each body is a speck and its pictures follow it (`DA.draw`,
`DA.follow`), the gears from the places the physics' own list gives
(`DA.mitres`).

## The frontlash unit (first a way of its own; since 2026-12-22 on every screw, F)

On each carriage, round its screw, an arm that the screw drags with it by
a light friction (0.06 N cm), between two stops. Three pairs of gears, 12
teeth turning 24, take its turning 8 to 1 down and the other way round to
the nut. A nut turned against its screw is carried on: whichever way the
screw turns, the arm lies against that way's stop and the ball is led
ahead by the same distance. This is an arrangement of our own after Bush's
units, not a copy of one. Geared down, the arm needs only an eighth of the
nut's torque to hold it.

One wave (`tests/machine-test.lua`, `MT_LEAD`), the balls' radius from 4 cm:

| Lead, cm | Balls still behind, cm | Radius grew, cm |
|---|---|---|
| 0 | 0.0210, 0.0209 | +0.159 |
| 0.0175 | 0.0049, 0.0055 | +0.040 |
| 0.025 | -0.0014, -0.0001 | -0.007 |
| 0.035 | -0.0094, -0.0071 | -0.065 |

The exhibit's tour, two waves, the pen's radius:

| Lead, cm | After one wave | After two |
|---|---|---|
| no units | 4.133 | 4.274 |
| 0.022 | 3.986 | 3.987 |
| 0.05 | 3.797 | 3.613 |

- **0.022 cm closes it**, to 0.001 cm a wave. The first wave's 0.014 is
  mostly the pen's: its own two nuts have no units, so it stands up to
  0.027 cm from the balls as the lead changes sides.
- The units cost a little: their drag adds to the screws' load, and with
  no lead the circle grows 0.159, not 0.136.
- Too much lead shrinks the circle: the "lead" slider, up to 0.05.
- Worked out: the arm's friction, its gears to the nut. The arm is a body,
  dragged, stopped and pushed back by the nut.

## Other equations (2026-12-22)

William's choice: the frontlash units go into the first way, with a key
(F), and the machine is joined for other equations, each a way of its own.
`lib/machine.lua` now builds its cross shafts from a plan (`bed`): which
cross shaft each amplifier turns, which turns each screw and which way
round, or a screw held still; the leads of the screws and of the pen's
threads. `lib/equations.lua` holds each way's plan and its exact answer.
Each cross shaft is only as long as its gears need, so that the other
drives clear it. The circle's plan is the old layout: one wave grew the
radius 4.1356 cm, as before.

One wave or one run, the pen against the exact answer, frontlash on
(`tests/machine-test.lua`, `MT_EQ`, `MT_LEAD`; the exhibit's tours):

| Way | Joined | Pen's largest error, cm | What makes it |
|---|---|---|---|
| y'' = y | A's screw gear faces the other way | 0.16 | the lag: a growing answer falls behind (5% at x = 2 without frontlash) |
| y'' = -4y | screws 2 cm a turn, pen across 3 | 0.17 | with frontlash at 0.022 the radius still grew 4 to 4.35 in two swings; 0.04 holds it |
| y'' = -g | ball 1 held at 1.7 cm | 0.25 | ball 2 falls 1.4% short of its rate: the slip of cylinder 1, which drives an amplifier alone |
| y' = -y | amplifier 1 turns its own screw, by B | 0.04 | |

- **y'' = -4y, first tried with one screw 4 cm a turn**: that screw's
  thread pushed four times as hard, the lag grew to match, and the radius
  reached 4.8 after two swings; and the pen's upright screw, on B, moved
  only a quarter as far. Both screws at 2 cm, with the pen's across
  thread at 3 so that it draws y' at its true size, is better.
- **The pen read -y' across** in the first layout. The circle doesn't
  show it; the other curves would. Its across thread now runs the other way.
- **Run backwards**, the machine retraces its line: y'' = y run back from
  x = 2.29 stopped at x = 0 with y = 1.01, y' = 0.01.
- Signs were found by running: two of the first plans had a screw turning
  the wrong way (the ball thrown up rose ever faster; the decay grew).

## The dying swing (`damped`, 2026-12-22)

y'' = -y - k y', k = 1/4. A differential between amplifier 1's output and
shaft A: the output shaft in two halves, a side gear on each, and a ring
gear on the cage turned 8 to 1 by a pinion on shaft B's end. The cage
turns as the mean of the two sides, so the back half turns as the front
the other way, less 2/8 of B. The adding is worked out, as the threads
are (a stiff spring between where the back half should be and where it
is, its torque shared back as the gears would); what is drawn turns as it
says. The ring and pinion stand in for the gear ratio Bush chose for k.

- **First the differential went on screw 2**, between A and the screw.
  The balls were right, but the pen's across thread is on A, and A then
  carried y' + k (y - 4): the pen drew a spiral sheared sideways, round
  y' = -1. On amplifier 1's output, A carries y' itself.
- **Its sign was found by running**: the first way round, the swing grew.
- **The two halves need weight.** A half-shaft with no gear is a thin rod,
  almost nothing to turn about its own axis, and the stiff spring rang it
  apart when the teeth parted as a shaft reversed (at x = 2.95 and 3.3).
  Each half carries its side gear and half the cage now (0.25 kg cm^2).
  Damping in the spring above 2 kg cm^2/s rang it too.
- Two waves, frontlash on: the pen within 0.084 cm of the exact spiral;
  4 cm at the start, 1.8 after one wave (exactly 1.81).

## Next

The printed parts and the manual.
