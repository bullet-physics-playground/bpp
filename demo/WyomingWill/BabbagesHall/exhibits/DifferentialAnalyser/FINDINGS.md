# The Differential Analyser: what was measured

East bay 10, in preparation. Begun (2026-12-19) with its riskiest part,
Bush's torque amplifier, and then the bare loop: two of Thomson's
integrators and two amplifiers solving y'' = -y. There is no exhibit
script yet, and nothing here has been seen by William.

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
y'' = -y first; Bush's capstan amplifier, not follower motors.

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

## What is idealised, so far

- The drums keep their place and speed whatever the bands do.
- The screws are worked out: a stiff spring between the output's turning
  and the carriage's place, its push given back to the output. The gears
  and shafts between are not there.
- The discs' speed is set each step, as by a strong motor.

## Next

The layout as one machine (the shafts, the crossed drive, the pen and its
table), then the exhibit's script, slate, parts and manual.
