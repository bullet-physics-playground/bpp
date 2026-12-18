# Kelvin's tide predictor: what was measured

West bay 10. In preparation (2026-12-18): the summing cord tested first,
the riskiest part. Nothing of the exhibit is built yet.

## The machine

William Thomson's first tide-predicting machine (1872, built by A. Légé &
Co.; in the Science Museum, London) adds ten tidal constituents. Each has
a shaft with an overhead crank carrying a pulley, the crank's radius set
to the constituent's range at the port; a wire (cord, catgut) is fixed at
one end, passes alternately over and under the pulleys, and carries a pen
at the other, which draws on paper moved by the same crank. The lower
row's pulleys are set half a turn out of phase, so the pen moves exactly
twice the sum of the pulleys' motions. Edward Roberts chose the gearing,
good rational approximations to the constituents' speeds. It drew a
port's tides for a year in about four hours. The over-and-under wire was
Beauchamp Tower's suggestion (1872).

Sources: the Science Museum Group's record (object 1876-1129); Wikipedia,
"Tide-predicting machine"; Tony Phillips, "The Mathematics of Tides III"
(AMS Feature Column); IEEE Spectrum, "Lord Kelvin and His Analog Computer"
(2024).

## The summing cord (tests/cord-test.lua)

bpp has no rope (MACHINES.md, "Rope"). The cord is beads joined by ball
joints, sliding over frictionless pulleys. In the test, N pulleys stand
2R apart across, the odd ones in an upper row and the even in a lower
(clear of each other at their nearest), so every run of cord between them
is vertical; each pulley is driven up and down on a slider by its own sine
(amplitude 2 cm; periods 3 to 8 s), its amplitude growing from 0 over the
first second. The cord is fixed below the first, passes over and under
them all, over a fixed guide pulley and down to the pen, 30 g on a
vertical slider. A pulley moving up d (a lower one down d) takes up 2d of
cord, and the pen rises 2d. Measured: the pen's height against twice the
sum of the pulleys' measured movements, after the first 2 s; the error's
steady part (a zero, which a datum mark sets) and its wobble (what a
reading suffers). Pulleys 1.5 cm in radius; 2400 steps a second.

| Pulleys | Bead radius | Passes | Beads | Cord | Wobble (RMS) | Swing | Computing |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 4 | 0.2 cm | 100 | 302 | 20 g | 0.14 cm (stretch 0.6 to 1.1%) | 16 cm | 4.1x real time |
| 4 | 0.3 | 100 | 204 | 20 g | 0.21 | 16 | 2.9x |
| 4 | 0.3 | 200 | 204 | 20 g | 0.21 | 16 | 5.3x |
| 4 | 0.3 | 100 | 204 | 60 g | 0.21 | 16 | 3.1x |
| 4 | 0.3, 60 s | 100 | 204 | 20 g | 0.22 (steady over the minute) | 16 | 3.0x |
| 8 | 0.3 | 100 | 323 | 20 g | 0.36 | 32 | 5.2x |
| 10 | 0.3 | 100 | 383 | 20 g | 0.53 | 40 | 6.4x |
| 10 | 0.4 | 60 | 291 | 20 g | 0.87 | 40 | 3.5x |

So the cord adds: the pen follows twice the sum to about 1.3% of its
swing, steadily, with ten pulleys. No bead left its pulley (none came
inside a rim by more than 0.001 cm). More solver passes and a heavier
cord didn't help; smaller beads steadied the wobble a little, at more
cost.

**Threads won't help this one.** Bullet's threads (bpp's `setThreads`,
in a build with them) solve separate islands at once, and the cord ties
every pulley into one island: as the domino adder's falling chain, where
threads made it slower (16.3 s against 11.5; HANDOFF.md, section 7).
`CT_THREADS=n` tries it, in a bpp built with threads (this workspace's
isn't).

## Choices (William, 2026-12-18)

- **Kelvin's tide predictor**, next (asked twice: the first answer was
  recorded before he had chosen).
- **All ten constituents**, as Kelvin's (William: "could we use [threads]
  for the full machine?"; threads won't help, but ten run at about 6.4x
  real time).
- **Boston** (NOAA station 8443970): plain twice-daily tides with a large
  range and a strong spring-neap cycle. Its ten largest that aren't a year
  long, from NOAA's harmonic constants (amplitude m, phase in degrees GMT,
  speed in degrees an hour):

  | | M2 | N2 | S2 | K1 | O1 | L2 | NU2 | K2 | P1 | 2N2 |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | Amplitude | 1.371 | 0.305 | 0.208 | 0.143 | 0.116 | 0.068 | 0.066 | 0.059 | 0.047 | 0.041 |
  | Phase | 109.2 | 76.7 | 146.2 | 205.6 | 187.1 | 160.4 | 84.0 | 146.1 | 204.8 | 53.7 |
  | Speed | 28.984104 | 28.43973 | 30.0 | 15.041069 | 13.943035 | 29.528479 | 28.512583 | 30.082138 | 14.958931 | 27.895355 |

  The annual and semi-annual (SA 0.049, SSA 0.022) are left out: a tour
  draws days, not a year. M2 is more than four times the next, so its
  pulley swings widest. The pen's curve will be checked against the same
  sum worked out in Lua, and against NOAA's own predictions for the days
  drawn (which add every constituent and the year's node factors).
- **Gear trains with meshing teeth**, as the Differential's (teeth as
  compounds of convex hulls, README "Gear contact"): the most honest, and
  the heaviest, with ten trains. Each train's ratio a good approximation
  to its constituent's speed against M2's, as Roberts chose them. To be
  measured first on one train: whether the teeth hold the ratio, and what
  they cost.
- **Each pulley carried on its crank**, as Kelvin's, so it swings sideways
  too: a small error, as in the original, to be measured.
