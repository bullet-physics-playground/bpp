# Schickard's Calculating Clock: findings

`FINDINGS.pdf` beside this file is a typeset copy of it.

How the single-tooth carry was made to work in the simulation, in the
order the problems turned up, and how far it can be trusted. All the
numbers live in `lib/schickard-geometry.lua`. The prototype was a scratch
script of three digits, then six.

## The tuning history

1. **The first wheels locked in their mesh.** Ten straight-sided teeth,
   their pitch radius 1.6 cm, meshing at twice that: the digit and the
   intermediate wheel would not turn at all. Swept through a turn in 2D
   (shapely), teeth 3.0 mm across at the root and 1.6 at the tip overlapped
   their partner's (0.017 cm² at worst). At 2.2 and 1.0 mm (`W0`, `W1`
   0.22 to 0.23 and 0.10 to 0.11 cm here) they never touch.
2. **The single tooth pushed the next digit on twice, or jammed.** First
   the single tooth drove a second set of ten teeth on the intermediate
   wheel. It pushed the wheel 70 degrees, two teeth, or met a tooth tip to
   tip and stopped. Schickard's own note warns of exactly this: the tooth
   "should not be placed in the middle between two others", or "it will
   push the number forward twice".
3. **Carrying and borrowing as mirror images.** At rest, a gap in the
   intermediate wheel's carry teeth now faces the carrying digit's axle:
   half a tooth round from its teeth for the next digit. Bölter's
   reconstruction sets the two gears on the intermediate axle 18 degrees
   apart for the same reason. The single tooth points at the intermediate
   wheel at 9.5, halfway through the carry. A carry going on and a borrow
   coming back then meet the same geometry, mirrored.
4. **Pins instead of shortened teeth.** Ten round pins on a plate (Bölter's
   suggestion: a lantern wheel) give a smooth contact where a tooth's
   corner caught.
5. **The window had to clear the whole numbers.** With a pin circle of
   2.4 cm, the single tooth touched the pins from 9.06 to 9.91, and a
   digit resting at 0 lay within 0.05 of its window. When one carry
   over-pushed the next digit a little, that digit's own single tooth
   caught, and a borrow ran on through four digits that should not have
   moved. A smaller pin circle (2.0 cm) and thinner pins and tooth (2 mm
   across, 2 mm wide blade) narrow the window to 9.2 to 9.8. That leaves
   0.2 clear of each whole number, and the over-push is 3.5 degrees (39.5
   pushed, 36 wanted), which the next digit's detent takes back.
6. **The meshes' play.** With the intermediate wheels' teeth colliding
   with the next digits' teeth, each intermediate rested anywhere within
   about 7 degrees of play. Gravity and the detents decided where. A
   six-digit carry (999,999 + 1) passed or failed with the friction, the
   detent's place round the wheel and the hand's speed, a few degrees
   either way. Each intermediate wheel is now held to its next digit as
   gears hold it, 1:1 and opposite: `btGearConstraint` for their speeds,
   and a stiff spring between their angles (2 × 10^5 per radian) for the
   drift the gear constraint lets through. Their teeth are drawn, not
   collided. The single tooth and the pins, which are the carry, still
   push only by contact.
7. **Tried and dropped.**
   - A locking ring on the single tooth's hub (a Geneva lock), to hold
     the intermediate wheel except during a carry. At the whole numbers on
     either side of a carry the pins stand inside its notch, so it could
     not hold them where it mattered.
   - A single tooth shaped as a cam, the pins following a cycloidal law.
     The carry's law and the borrow's, mirror images, leave no room for a
     tooth between them.
   - Detents on the intermediate wheels instead of the digits. They
     fought the digits' play.
   - Weaker detents. These passed slow chains and failed fast ones.
8. **The hand's speed.** Turned at 0.5 turns a second, the far digits of a
   six-digit carry, each turning faster than the one before, flew on past
   their detents and carried twice. Bölter's reconstruction overshot too,
   at about 4 turns a second. At 0.4 turns a second the exhibit's
   999,999 + 1 still carried twice. Turned at 0.1, the long chain's force,
   held for longer, let the thin tooth creep through a pin in the
   prototype: Bullet's contacts give a little under such force. 0.15 to
   0.3 turns a second works; the hand turns 0.3.
9. **The bell.** Past the last digit, the single tooth swings a lever like
   an intermediate wheel with two pins, centred by a hair spring. The bell
   rings when the lever has swung 30 degrees toward it, where the hammer
   meets it. The bell is drawn, not collided, so that it can never stop
   the tooth.

## The hand's push

The slate's PUSH is the torque the digit's hinge reports while the hand
turns it, at most during the turn. In the tours (friction 0.3):

| Move | Push at most (N cm) |
|---|---|
| a plain step (7 on the units, no carry) | 7 |
| one carry (7 + 8, 15 + 5, 20 + 80, 100 + 900) | 30 to 40 |
| two borrows at once (900 - 5) | 182 |
| three borrows at once (1,000 - 1) | 338 |
| six carries at once (999,999 + 1) | 857 |
| six borrows at once (000,000 - 1) | 801 |

Every digit that a carry reaches turns with the hand's push, and its
detent must be pushed over. The digits nearer the end turn faster, so
their detents cost more. The hand's grip is up to 1000 N cm (10 N m), far
more than a finger's. Bölter, in his rebuilt adder, held a carry over more
than three places by stylus to be impossible.

## The checks

**The sweep**: every way's tour, with one setting changed at a time from
the exhibit's (friction 0.3, 0.3 turns a second):

| setting | adding | taking away | 999,999 + 1 |
|---|---|---|---|
| friction 0.15 | PASS | PASS | PASS |
| friction 0.25 | PASS | PASS | PASS |
| friction 0.35 | PASS | PASS | PASS |
| friction 0.45 | PASS | PASS | PASS |
| turn rate (turns/s) 0.15 | PASS | PASS | PASS |
| turn rate (turns/s) 0.2 | PASS | PASS | PASS |
| turn rate (turns/s) 0.4 | PASS | PASS | FAIL |
| single tooth (cm) 4.07 | PASS | PASS | FAIL |
| single tooth (cm) 4.09 | PASS | PASS | PASS |
| single tooth (cm) 4.10 | — | — | PASS |
| single tooth (cm) 4.11 | — | — | PASS |
| single tooth (cm) 4.13 | — | — | PASS |
| single tooth (cm) 4.15 | PASS | PASS | FAIL |
| single tooth (cm) 4.17 | PASS | PASS | FAIL |

(The sweep ran with the tooth at 4.12 cm; the 4.10, 4.11 and 4.13 runs
of 999,999 + 1 were added to find the middle of the band. With the
exhibit's 4.11 the three tours pass again, and 999,999 + 1 passes at
friction 0.15 and 0.45 and at 0.15 turns a second.) The failures: at 0.4
turns a second and with the tooth at 4.15 or 4.17, 999,999 + 1 read 100000
or 110000: the far digits, flung on, carried twice. With the tooth at 4.07
the hand stalled at its grip, 1000 N cm, before the units had carried.
Adding and taking away, which carry through three digits at most, pass
everywhere in the sweep.

**Inside the hall** the three tours pass too (`HALL_START=schickard`,
`taking away`, `999,999`), in the exhibit's own world.

**The parts**: every STL is a single watertight solid (trimesh). Placed as
assembled at rest, no two parts overlap (manifold3d), the intermediates'
teeth in the next digits' included.

## What a real build should watch

- **The single tooth's length**, above all: 41.1 mm from the axle to the
  tip, within 0.2 mm. Shorter, it meets the pins nearer their edge, at a
  worse angle, and in a long carry the hand stalls. Longer, it pushes the next digit too far, and in a long carry
  a digit further on carries twice.
- **The meshes' play.** The simulation holds each intermediate wheel to
  its next digit exactly. A printed mesh has play, and that play is where
  the intermediate wheel rests. Cut the teeth well, and if a long carry
  misbehaves, give the intermediates a light friction washer.
- **The detents** must hold a digit and centre it, and give way to a
  carry: a 1 mm PLA leaf, 25 mm long, 5 mm wide, with a ball of 6.4 mm.
- **Turn the dials steadily.** Whipped round, the far digits of a long
  carry fly past their numbers.

## Resting

Once the hand has nothing to do and nothing has moved (0.02 rad/s, cm/s)
for half a second, the machine stops stepping until there is something to
do again. At 2400 steps a second and 200 solver iterations, a machine at
rest costs as much as one running.
