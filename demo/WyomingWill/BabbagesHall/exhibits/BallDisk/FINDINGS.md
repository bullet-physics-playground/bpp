# Thomson's Integrator: findings

*What was measured building the ball-and-disk integrator (2026-12-13),
and why the simulation is made the way it is.* In short: the planimeter's
lesson carried over whole (two fixed friction directions on each
contact), and with it the cylinder turns by the integral along the ball's
path to within 0.002 turns as built, and under 0.005 in every setting tried; Bullet's hinge, not the
friction, was the first trouble.

## 1. The problems, without physics

`lib/ball-disk-test.lua` checks each of the twelve problems' exact
answers (12, −5, 8.25, 6; 9, 6.25, 2.25, 0; 20/π, 0, 10/π, −10/π) against
Simpson's sum of y(x) at 2000 steps (agreeing to 10⁻⁶), each y'(x), which
the hand leads with, against a difference, and that the ball stays within
the travel, ±6 cm. All right, under a standalone Lua 5.2 (bpp loads the
same library under its Lua 5.1 for the slate and the hand).

## 2. Bullet's hinge, under the ball, went unstable

The first prototype turned the disc on a `btHingeConstraint` (about the
upright, its motor turning it). With the ball resting on it 3 cm off the
centre, even with the disc still, the disc's turning about a level axis
grew by about 2.5 times every five steps, from 0.001 rad/s to 48 in 60
steps (1/40 of a second, at 2400 steps a second), and the disc flipped over, throwing the
ball off. With no ball on it the hinge held. A
`btGeneric6DofSpring2Constraint`, its frames turned so that the free axis
is the joint's z (on the y axis, the middle of Bullet's X-Y-Z order, a
free turn would meet its ±90° limit), held the same disc with the ball on
it, still and turning, and is what the exhibit uses. (The planimeter
found the same joint leaks no turning into a light wheel: its
`FINDINGS.md` section 3.) The disc's collision shape is a cylinder stood
up inside a compound, so the body's own frame stays level and its turns
are read about y.

## 3. A ball between a disc and a cylinder: exact

The ball is a sphere, the disc a cylinder shape, the roller a
`btCylinderShapeX`: the ball meets each at one point. With the ball held
at 3 cm and the disc turned 4 times (a scratch script), the cylinder
turned 11.9979 turns against 11.9979 for the integral along the ball's
path: to five figures. (The planimeter's wheel had to meet a `Plane`:
Bullet's sphere-on-box contact pushes a hair off the sphere's centre. A
sphere on a cylinder's flat face, or on its side, showed nothing of it.)

## 4. Friction: two fixed directions, as the planimeter's

Each contact grips in two fixed directions
(`v:setSolverInfo("frictionDirections", 2)`, `("slipFriction", 0)`;
the planimeter's `FINDINGS.md` section 5). For a contact whose normal is
upright they are the world's x and z: along the radius and across it.
So when the ball slides along the radius (section 6), the row across it,
which carries the turning, keeps its full grip.

With Bullet's own friction, one direction along the slip, the scratch
script moving the ball from −3 to +1.4 cm while the disc turned 4 times
read 0.18% off the integral along the ball's path (2.6346 turns for
2.6299), against 0.06% with the fixed directions. In the tours (section
5), Bullet's friction passes the exhibit's tests, but the machine's own
error is up to 0.019 turns on the wave, ten times the 0.002 with the fixed
directions. On a bpp without `frictionDirections` the exhibit says so and
runs with Bullet's friction (`BD_FRICTION=slip` does the same, as a test).

## 5. The exhibit's sweep

Each problem's reading against the integral along the path the ball
actually took (the machine's own error), then against the exact answer
(the hand's error too), in turns of the cylinder; the four problems of
each way in order. Every run passes (within 0.02 of the path, 0.05 of the
answer).

| Run | Multiplying | Squares | A wave |
|---|---|---|---|
| as built (0.5 turn/s, μ 0.4, 2400 Hz, 40 passes) | 0.0000 each; −0.0015, 0.0049, −0.0054, 0.0085 | −0.0012, −0.0010, −0.0006, −0.0020; −0.0092, −0.0076, −0.0046, −0.0128 | 0.0000, 0.0001, 0.0010, 0.0011; −0.0001, 0.0001, 0.0023, 0.0024 |
| hand 0.2 turn/s | 0.0000 each; −0.0015, 0.0048, −0.0053, 0.0085 | −0.0005, −0.0004, −0.0002, −0.0009; −0.0088, −0.0074, −0.0044, −0.0122 | 0.0000, 0.0000, 0.0004, 0.0004; −0.0001, 0.0000, 0.0020, 0.0021 |
| hand 1.0 turn/s | 0.0000 each; −0.0015, 0.0048, −0.0054, 0.0085 | −0.0022, −0.0018, −0.0010, −0.0039; −0.0096, −0.0080, −0.0048, −0.0138 | 0.0000, 0.0010, 0.0014, 0.0025; 0.0000, 0.0005, 0.0025, 0.0031 |
| friction 0.2 | 0.0000, 0.0000, 0.0001, 0.0000; −0.0015, 0.0030, −0.0039, 0.0038 | −0.0011, −0.0010, −0.0006, −0.0020; −0.0063, −0.0052, −0.0032, −0.0081 | 0.0000, 0.0001, 0.0010, 0.0011; 0.0000, 0.0001, 0.0014, 0.0015 |
| friction 1.0 | 0.0000 each; −0.0015, 0.0105, −0.0096, 0.0225 | −0.0012, −0.0010, −0.0006, −0.0020; −0.0176, −0.0146, −0.0088, −0.0268 | 0.0000, 0.0001, 0.0010, 0.0011; −0.0002, 0.0001, 0.0049, 0.0052 |
| 1200 steps a second | 0.0000 each; −0.0018, 0.0160, −0.0139, 0.0358 | −0.0024, −0.0020, −0.0012, −0.0041; −0.0265, −0.0221, −0.0132, −0.0418 | 0.0000, 0.0003, 0.0019, 0.0022; −0.0005, 0.0002, 0.0080, 0.0086 |
| 4800 steps a second | 0.0000 each; −0.0015, 0.0021, −0.0034, 0.0017 | −0.0006, −0.0005, −0.0003, −0.0010; −0.0046, −0.0039, −0.0023, −0.0053 | 0.0000, 0.0001, 0.0005, 0.0006; 0.0000, 0.0000, 0.0007, 0.0008 |
| 20 passes | as built, to four places | as built | as built |
| 80 passes | as built, to four places | as built | as built |
| Bullet's friction along the slip | 0.0004, −0.0003, −0.0018, −0.0001; −0.0011, 0.0009, −0.0044, −0.0007 | −0.0037, −0.0038, −0.0019, −0.0073; −0.0115, −0.0102, −0.0057, −0.0178 | −0.0002, 0.0027, 0.0161, 0.0186; −0.0002, 0.0026, 0.0174, 0.0198 |

(The sweep was run with the first dial, 44 mm across. On 2026-12-14 the dial
grew to 60 mm, so its numbers could be read, and the cylinder with it to 120
g; the tours as built then read within 0.001 of the table's first row, the
largest error against the exact answer 0.0136, on the squares' fourth.)

What the machine itself does (the first four numbers of each): with the
ball held still, nothing, to four places, whatever the setting. With the
ball moving, up to 0.002 turns as built and 0.0041 at the coarsest step, more the faster the ball moves (the hand
at 1 turn a second leads it at up to 2 cm/s on the squares), less with
finer steps, and not at all with the solver's passes or the friction
coefficient: the integration's and the radial slide's (section 6), not
the grip's.

What the hand does (the second four): the disc stops 0.0005 turns short
of the problem's turns (the hand lets go there), −0.0015 turns of the
3 × 4 problem; and the ball rides about 0.02 mm off where the cage holds
it, more with more friction and coarser steps (0.05 mm at a friction of 1,
0.07 at 1200 steps a second), the cage being a joint the solver keeps only nearly. The reading
follows the ball wherever it is, and the tour judges the machine against
the ball's path, so these change only how near the answer the hand came.

## 6. Moving the ball along the radius: it rolls on the disc

Along the radius neither the disc's face nor the cylinder's surface
moves, so a ball moved along it between them can roll on one but not on
both. Measured, on the squares (the ball led out at 1 cm/s): its spin
about the tangent was −v / r to three places (ρ = −r ω / v = 1.000), so
it rolls on the disc and its top slides along the cylinder at 2v, 2.000
cm/s; the slip at the disc was 0.000. The disc carries the ball's weight
and the cylinder's (177 g), the cylinder only its own (110 g): with the
same friction, the disc grips harder. Thomson wrote of "perfect rolling"
in every action; the slide along the cylinder is along its axis, across
the direction that turns it, and the readings in section 5 are within
0.002 turns of the path's integral as built (under 0.005 in every setting) while the ball moves.

## 7. The hand

- **The carriage held, not steered.** Steered by its speed alone (towards
  where the hand wanted it), the carriage, and so the ball, sat 0.15 mm
  short of it while the disc turned (1.215 cm for 1.2), and three of the
  four multiplications missed the exact answer by more than 0.02. The hand
  now puts the carriage where it wants it each step, moving at its speed:
  a hand holding the knob firmly.
- **The disc turned at the hand's pace.** Its speed is set each step
  (speeding up and slowing at a turn a second squared); what it actually
  turned is read from its body. The ball's drag on it is not felt by the
  hand (a person turning a 230 g disc would not notice it either).
- **The cylinder floats.** Its shaft is free to rise and fall in the
  posts' slots (a joint free up and down): measured, its axis stayed at
  7.5400 cm throughout, resting on the ball.

## 8. What is idealised, and what a printed one will do

- The cage is a joint holding the ball's centre across and along the
  radius, free to turn and to rise. A printed cage touches the ball's
  middle, and its rubbing as the ball spins (about the radius, faster as y
  grows) drags on the ball's turning a little: a smooth cage, a loose fit
  (26 mm round a 25.4 mm ball), or the rollers Ford's integrators held
  their balls with, keep it small.
- The ball meets the disc and the cylinder at a point (rigid, hard
  surfaces). Printed PLA is softer than the hardened steel of Ford's
  integrators; the contact flattens a little, and the effective radius
  where it rolls changes by a few hundredths of a millimetre.
- The cylinder's shaft rides in the slots without friction; a printed slot
  drags on the shaft as it turns, and the ball must overcome it. The
  cylinder's 110 g on the ball, at a friction of 0.4, grips with up to
  about 0.4 N cm on the cylinder's shaft against the slots' drag: keep
  them smooth (a drop of oil on the shaft's ends, not on the ball).
- A printed cylinder is not exactly 20 mm across: README.md has how to
  calibrate it.

## 9. For other exhibits

- **Kelvin's tide predictor and harmonic analyser, the Differential
  Analyser:** this integrator, as built, is ready to be one of their
  parts: a disc on a 6-degree-of-freedom joint (not a hinge, section 2),
  a sphere meeting a cylinder shape, the two fixed friction directions in
  the world. A shaft driving the disc (where here the hand does) and the
  cylinder driving something on (where here it only turns a dial) are
  what they add.
- **Measure the machine against the path, and the answer against the
  hand, separately** (section 5): they mix otherwise. Here the hand's
  0.02 mm looked at first like the machine reading 0.07 turns wrong.
