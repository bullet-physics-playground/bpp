# The Differential Analyser

`README.pdf` beside this file is a typeset copy of it.

East bay 10 of Babbage's Hall. Two of Thomson's integrators joined in a
loop, each one's answer leading the other's ball, solve y'' = -y; a pen
draws y against y'. After Vannevar Bush's machine (MIT, 1931), with his
torque amplifiers: friction bands on drums that turn all the time.

## Running it

From bpp's top folder:

```
build/release/bpp -f demo/WyomingWill/BabbagesHall/exhibits/DifferentialAnalyser/differential-analyser.lua
```

or in the hall, east bay 10. Six ways (`DA_WAY`; in the hall, Tab), the
same two integrators with the gear bed joined differently for each
(`lib/equations.lua`), as Bush's machine was set up by hand for each
problem:

| Way | Equation | Joined | The pen draws | Its tour |
|---|---|---|---|---|
| `circle` | y'' = -y | as built | y against y', a circle | two waves: frontlash off, then on |
| `runaway` | y'' = y | one cross shaft uncrossed | a hyperbola, y = cosh x | x to 2.29, the ball near its disc's edge |
| `faster` | y'' = -4y | both screws 2 cm a turn | an ellipse, y' twice y | x to 2 pi: two swings |
| `damped` | y'' = -y - y'/4 | a differential on amplifier 1's output, its ring gear turned 8 to 1 by shaft B | a spiral inward | two waves |
| `falling` | y'' = -g | the left ball clamped (g) | height against x, a parabola | thrown up at 5.5, back down |
| `decay` | y' = -y | one integrator feeds itself; the other, clamped, gives x | y = 5 e^-x | x to 3 |

Each tour prints `RESULT differential analyser <way> tour: PASS`. The
circle's passes when a wave is 2 pi long to 1%, the first wave grows by
what the balls' lag should add (to 0.04 cm), the second by under 0.03,
and the pen keeps to 0.04 cm of the balls. The others' pass when the pen
keeps near the exact answer: 0.3 cm for y'' = y, 0.4 for y'' = -4y, 0.2 for
the dying swing, 0.45 for the falling ball, 0.1 for decay (they reach
0.16, 0.17, 0.08, 0.25, 0.04).

| Key | |
|---|---|
| Space | the discs turn, or stop (after the tour). Where the machine runs out of disc (y'' = y, the falling ball, decay) it stops by itself; Space then runs it back to the start, retracing its line, and out again (y'' = y: out the other way, the other half of its curve) |
| F | the frontlash units off or on (after the tour) |
| N | a new sheet of paper, the machine as it stands (after the tour) |
| V | close to the pen and the slate (in the hall: Tab after stepping in), and back |

Sliders: `speed` (simulated seconds a real second), `discs` (the discs'
turns a second) and `lead` (the frontlash units', cm). It is slow: about
5 s of computing a second of the machine. Its sound: the main shaft's
mitre gears meshing, a soft click a tooth.

Headless: `DA_WAY`, `DA_LEAD` (cm), `DA_TOUR=0` (no tour: it runs at once),
`DA_LOG=1` (the pen against the exact answer, every eighth of a unit of x),
`DA_LOOKS=0` (plain gears).

## What it shows

- **The integrators**, in front: a disc turned by the main shaft (its
  turning is x), a ball led out along it by a screw, a cylinder the ball
  turns. The left one's ball is y, the right one's y'.
- **The torque amplifiers**, behind each cylinder: two drums turning
  opposite ways, a band round each. The red arm, the cylinder's, tightens
  a band; the drum drags the blue arm, the output, after it. A motor of
  their own turns them all the time, by one open belt and one crossed.
- **The discs' motor**, at the right, on the main shaft. Bush's machine was
  driven by motors too.
- **The loop**: two cross shafts at the back. One turns the right ball's
  screw the other way round, and that is the minus in y'' = -y.
- **The pen**, where two bars cross: the red dashes are the exact circle.
  The pen's grows about 3 in 100 each time round, because each ball lags a
  little behind its screw (`FINDINGS.md`). Nothing hides that.

## What the script does for it

The ball, the bands and every gear tooth work by contact. The screw
threads are worked out, and the drums simply turn at their speed (their
motors and belts are drawn to it). The bands are chains of beads.

## The frontlash units

On each screw's nut a green arm, dragged round by the screw to one of two
red stops, turns the nut an eighth as far the other way, and so leads the
ball ahead by what it would lag. F turns them off and on; the `lead`
slider sets how far (each way has its own: 0.022 cm, and 0.04 for
y'' = -4y, whose screws push twice as hard). Too much, and the answer
shrinks. After Bush's units, which made up the play in his gears; the
arrangement is our own. A clamped ball's screw has none.

## Still to come

The printed parts (the frame here
is only drawn); the manual.

The files: `lib/machine.lua` (everything that moves), `lib/capstan.lua`
(the bands and amplifiers), `lib/gears.lua`, `parts/` (the gears' and
threads' shapes), `make-slate.py` (the slate's and the paper's pictures),
`tests/`.
