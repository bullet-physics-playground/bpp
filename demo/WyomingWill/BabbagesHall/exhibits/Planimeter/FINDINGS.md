# Amsler's Planimeter: findings

*What was measured building the planimeter (2026-12-09), and why the
simulation is made the way it is.* In short: the theorem is exact, and
the arms and the hand were easy; the wheel was not. A wheel that rolls
one way while it slides the other is exactly what Bullet's friction
handles worst, and it took a small change to bpp to get it right.

## 1. The theorem, without physics

`lib/planimeter-test.lua` leads the tracer round each figure every 0.5 mm,
sets the arms by the elbow's geometry at each point, and sums the wheel's
steps across the arm. Amsler's reading, L s (plus π (R² + L² − 2aL) with
the pole inside), agrees with the shoelace sum of the outline to 1 part
in 10⁵ for all six figures, and to 0.6 parts in 10⁴ for 400 random
polygons, 200 with the pole outside and 200 inside (0.21 and 0.58; taking
ten times finer steps, 0.002 and 0.006: the difference is the steps', and
falls as their square). Round the zero circle the roll is 0.0000 cm. The
elbow's angle stays between 41 and 126 degrees on every figure: the arms
never come near straight or folded.

The sizes: R = L = 20 cm, the wheel's rim 5 cm round (r = 0.7958 cm),
15 cm from the elbow, so a turn is 100 cm² and the zero circle's radius is
√(400 + 400 − 600) = 14.14 cm, its area 200π = 628.32 cm². (The wheel
was 4 cm from the elbow, as on Amsler's own, until William asked for the
wheel and the tracer point in one close-up; with the pole outside its
place along the arm changes nothing, and sections 2 to 5 were measured
with it at 4 cm.)

## 2. Bullet's friction flings a light wheel round

The first prototype was the obvious one: the wheel a sphere of the rim's
radius on a hinge along the tracer arm, the paper a box, friction
everywhere. The axle was carried across the arm exactly the right
distance, 5.00 cm round the square (100 cm² / 20 cm), but the wheel
turned 1.85 times: its rim skidded forward 25 cm. The error grew with
the wheel's load and friction, shrank with its inertia and a finer step,
and was worst tracing slowly. Round the square, 2400 steps a second:

| Wheel's inertia (kg cm²) | 2 cm/s | 4 cm/s | 8 cm/s |
|---|---|---|---|
| 0.0005 (a printed wheel) | +41.9 cm² | −37.2 | +2.0 |
| 0.0015 (a steel one) | −5.0 | −0.5 | −0.8 |
| 0.004 | −0.9 | +0.1 | −0.3 |

Why (from Bullet 3.24's `btSequentialImpulseConstraintSolver.cpp`): a
slipping contact gets one friction row, along its slip at the start of
the step, solved to stop the slip along that line. Here the slip is
almost all along the axle, where the whole arm must move (heavy), with a
little across it, where only the wheel need spin (light). Stopping the
slip along that mixed line, the solver lets the light direction take up
the heavy one's slip: the wheel is spun hard either way. Real friction
(a cone, the force along the slip, the cross part in proportion) does
nothing of the kind: integrating Coulomb's law for this wheel along the
square (a scratch script, 20,000 steps a second) gives at most 0.07 cm²
for a steel wheel, a lag of about a millisecond that cancels round a
closed path.

## 3. Two small torques that turn a free wheel

With no friction at all, the wheel still turned, steadily faster:

- **Bullet's sphere-on-box contact** pushes a hair off the sphere's
  centre. A wheel standing on a box, on a fixed hinge, frictionless,
  spun up to 0.00008 rad/s in 6 s; on a plane (`Plane`, Bullet's static
  plane) it stayed at 0.000000. The paper the wheel meets is a plane.
- **A hinge on a moving arm leaks a little turning into a light wheel**:
  0.049 turns round the square at 2 cm/s, frictionless, on the plane
  (0.009 at 8 cm/s). Bullet's 6-degree-of-freedom joints, free about the
  axle only, leak nothing (0.00000 turns, both `btGeneric6DofConstraint`
  and `btGeneric6DofSpring2Constraint`). The axle is a
  `btGeneric6DofSpring2Constraint`.

And one cost a run: setting an object's `collides` after `v:add` does
nothing (HANDOFF's lesson); the paper box went on colliding beside the
plane until it was set before.

## 4. Anisotropic friction alone: steady, but the wheel lags

Bullet's anisotropic friction (`setAnisotropicFriction(btVector3(0, 1, 1),
1)` in the wheel's frame, its x the axle) takes the along-axle part out
of the friction direction: the paper grips the rim across the axle only,
and the rim slides along it freely. That stopped the flinging, but the
wheel now read low, 1 to 4 cm² round each figure, more for a heavier
wheel, the same for any friction above 0.05. A bare test showed it: a
wheel carried straight, 3 cm/s along its axle and 2 across, rolled 0.146%
short of the distance across, at 8 cm/s along it 0.38%; at 10, 40 and 200
solver passes 0.28, 0.146 and 0.074%; with a lighter carriage less. So
the solver does not converge in the passes it has: the friction row's
direction, still taken from the slip, is only its small cross part,
rescaled every step. Warm-starting off, an exact residual and bpp's
joint-warm-started solver did not help (nor, on the first prototype, the
MLCP solver).

## 5. The fix: two friction directions fixed on the contact

Bullet can give each contact two friction rows square to each other,
fixed on the contact rather than along the slip (`SOLVER_USE_2_FRICTION_
DIRECTIONS` with `SOLVER_DISABLE_VELOCITY_DEPENDENT_FRICTION_DIRECTION`).
bpp's `v:setSolverInfo` could not set them, so it now takes
`"frictionDirections"` (2) and `"slipFriction"` (0) (`src/viewerworlds.cpp`;
bpp must be rebuilt). With the anisotropic friction, both rows lie across
the axle: the rim is held to its roll, and slides along the axle. Round
the square, 2400 steps a second:

| Wheel's inertia (kg cm²) | 2 cm/s | 8 cm/s |
|---|---|---|
| 0.0005 | −0.034 cm² | +0.009 |
| 0.0015 | −0.035 | +0.007 |

The wheel's inertia no longer matters; the printed wheel's own
(0.00047 kg cm², 2.4 g with its steel axle) is used. bpp's test
`tests/37-friction-directions.lua` carries the straight-line case: with
the two fixed directions the wheel rolls within 0.02% of the distance
across, with one along the slip 0.17% short.

What this leaves out: real friction resists the rim's slide along the
axle too, which pulls on the arm and the hand, not on the wheel's turning
(the reading). The across grip, two rows each up to μ times the load, is a
little stronger than a cone's; at this wheel's load (8.7 g) and size it
never runs out in the sweep, so the friction coefficient makes no
difference (0.2 to 1.0, below).

On a bpp without the change the exhibit says so and runs with Bullet's
friction along the slip (`PL_FRICTION=slip` does the same, as a test): it
reads 0.4 to 2.3 cm² low round the 100 cm² figures and 1.5 to 5.5 cm² low
inside, and its tour fails. (With the wheel 4 cm from the elbow it was 2.2
to 4.1 and 12 to 14: near the tracer the wheel slides along its axle less.)

## 6. The exhibit's sweep

Each tour's readings against the area of the path the tracer went round
(cm²); outside, the square, circle, triangle and trefoil; inside, the
circle of 28 cm and the zero circle. Every run passes (within 0.5 cm²,
half a division of the drum).

| Run | Outside | Inside |
|---|---|---|
| as built (hand 4 cm/s, μ 0.5, 2400 Hz, 40 passes) | −0.03, −0.04, −0.01, −0.00 | −0.11, +0.07 |
| hand 2 cm/s | −0.03, −0.05, −0.03, −0.01 | −0.23, −0.02 |
| hand 8 cm/s | +0.01, −0.02, +0.01, +0.00 | +0.04, +0.21 |
| friction 0.2 | −0.03, −0.04, −0.01, −0.00 | −0.11, +0.07 |
| friction 1.0 | −0.03, −0.04, −0.01, −0.00 | −0.11, +0.07 |
| 1200 steps a second | −0.02, −0.01, +0.01, +0.00 | +0.03, +0.21 |
| 4800 steps a second | −0.01, −0.06, −0.02, −0.01 | −0.18, −0.02 |
| 20 passes | −0.03, −0.03, −0.01, −0.00 | −0.11, +0.07 |
| 80 passes | −0.03, −0.03, −0.01, −0.01 | −0.11, +0.07 |
| Bullet's friction along the slip | −2.26, −0.48, −1.17, −0.36 | −5.52, −1.48 |

What is left, up to 0.23 cm² (in 2463, or 0.21 in the zero circle's
628), changes with the time step and the tracing speed, either way, and
not at all with the friction coefficient: the integration's, not the
rim's grip. A printed one will do worse: its wheel, its pivots and its
paper are not ideal (section 7).

The hand follows the outline within 0.3 mm (at the start, where it sets
off) and 0.003 mm along a curve. The tour reads the figures' areas from
the path actually traced (the circle's outline, points 1 mm apart, has
99.996 cm², not 100).

## 7. What is idealised, and what a printed one will do

- The rim meets the paper at a point (a sphere of its radius), as a
  sharp knurled rim does; it slides along the axle without drag (above).
- The pole arm turns on a hinge in the pole and carries its own weight;
  in the printed one it rests on the pole's pin and on the ball, and the
  ball's weight bears a little on the tracer arm's cup, so the wheel's
  load is a little more than the simulated 8.7 g.
- The hand holds the tracer point at the arm's height: the arm rolls only
  about the line from the ball to the tracer. A person's hand tilts and
  wanders; the theorem doesn't mind where the tracer goes between start
  and end, only that it comes back to the start.
- A printed wheel is not exactly 50 mm round, nor quite round: README's
  calibration finds the factor. Its pivots (two pointed grub screws) add a
  little drag; the paper must grip the rim better than the pivots hold
  it, so a matt paper and a sharp knurl.

## 8. For other exhibits

- A wheel that rolls while it slides (an integrator's wheel on its disc,
  the Differential Analyser's, Kelvin's): use a plane or another body the
  sphere meets exactly, a 6-degree-of-freedom joint for its axle,
  anisotropic friction for the slide, and `frictionDirections` 2 with
  `slipFriction` 0 in its world.
- Measure a rolling part against the distance it was carried, not against
  the answer: here "carried across 5.00 cm, rolled 9.26" said at once that
  the theorem was fine and the wheel was not.
