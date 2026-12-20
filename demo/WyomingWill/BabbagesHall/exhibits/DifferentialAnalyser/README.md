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

or in the hall, east bay 10. The tour starts by itself: two waves from
y = 4 cm, y' = 0 (51 s of the machine). The console prints `RESULT
differential analyser tour: PASS` when a wave is 2 pi long to 1%, the pen
keeps to 0.02 cm of the balls, and the circle grows by what the balls' lag
should add, to 0.03 cm a wave.

| Key | |
|---|---|
| Space | the discs turn, or stop (after the tour) |
| N | a new sheet of paper, the machine as it stands (after the tour) |
| V | close to the pen and the slate (in the hall: Tab after stepping in), and back |

Sliders: `speed` (simulated seconds a real second) and `discs` (the discs'
turns a second). It is slow: about 5 s of computing a second of the
machine. Its sound: the main shaft's mitre gears meshing, a soft click a
tooth.

Headless: `DA_WAY`, `DA_LEAD` (cm), `DA_TOUR=0` (no tour: it runs at once), `DA_WAVES` (the tour's, 2),
`DA_LOG=1` (every eighth of a wave printed), `DA_LOOKS=0` (plain gears).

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

## The second way: frontlash units

`DA_WAY=frontlash` on its own; in the hall, Tab. On each screw's nut a
green arm, dragged round by the screw to one of two red stops, turns the
nut an eighth as far the other way, and so leads the ball ahead by what it
would lag. The circle closes. The `lead` slider sets how far: 0, and the
circle grows again; 0.022 cm closes it; 0.05 shrinks it, a spiral inward.
Set it after the tour, and press N for a new sheet. After Bush's units,
which made up the play in his gears; the arrangement is our own. Its tour
prints `RESULT differential analyser frontlash tour: PASS` when the second
wave's radius is within 0.03 cm of the first's.

## Still to come

A swing that dies away, as a third way; the printed parts (the frame here
is only drawn); the manual.

The files: `lib/machine.lua` (everything that moves), `lib/capstan.lua`
(the bands and amplifiers), `lib/gears.lua`, `parts/` (the gears' and
threads' shapes), `make-slate.py` (the slate's and the paper's pictures),
`tests/`.
