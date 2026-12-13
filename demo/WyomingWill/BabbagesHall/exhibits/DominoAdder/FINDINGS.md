# The Domino Half Adder: what the simulation showed

`FINDINGS.pdf` beside this file is a typeset copy of it.

Every junction was tested on its own before the machine used it, with
`tests/junctions.lua` (run from `tests/`; its header lists the settings).
Dominoes are 48 x 24 x 7.5 mm, 8 g, friction 0.4, no bounce, at 2400 steps a
second, unless a line says otherwise.

## Lines

- **Spacing.** A straight line of 30 fell completely at every spacing from 1.6
  to 4.6 cm. The wave runs at 113 cm/s at 1.6 cm, 99 at 2.8 and 63 at 4.6.
  The machine uses 2.6 cm.
- **Turns** of radius 5, 8 and 12 cm through 90 degrees: all fell.
- **Pushing the first domino:** setting a spin about its centre does nothing;
  most of it is lost against the table at once. It has to be turned about its
  front foot (spin plus the matching forward speed), as a finger pushes it.

## Junctions

- **Fork:** the trunk's last domino strikes the two branches' first dominoes,
  1.0 or 1.4 cm either side of its line, at 20 or 30 degrees. All four
  settings worked.
- **Merge:** two feeders at 15 to 35 degrees, ending 0.3 to 0.7 cm either side
  of the outgoing line, each set off it alone. All worked; 0.5 cm and 30
  degrees are used.
  - At 1.4 cm a single feeder only twisted the outgoing domino, so the merge
    acted as an AND.
  - A feeder's last domino must stand exactly where it should. Spacing a
    feeder to fit its length, instead of stopping it up to a spacing short,
    fixed a wave that died at the first domino it struck.
- **Tap** (a branch leaving a line that carries on, 1.4 cm aside, at 25
  degrees):
  - **with the wave:** taken.
  - **against the wave:** not taken. Only the branch's first domino falls
    (20 and 30 degrees both).

  This is what makes the XOR.
- **Head-on:** two waves on one line, from both ends: they meet and stop.
- **Back-running:** a wave reaching the far end of the collision line also runs
  back up the other input's feeder. It is harmless: it passes the carry's tap
  the wrong way (not taken) and stops at that input's switch gap.

## The cut (inhibitor)

A line arriving square to another, its last domino 3.6 cm from that line's
centre, knocks dominoes out of it sideways. The gap stops the other line's
wave if the cut comes first.

- **Distance:** at 3.2, 3.6 and 4.0 cm the cut worked; at 2.4 cm the main
  line ran on.
- **Head start:** the inhibitor needs about 4 frames (70 ms). 1 frame was not
  enough; 4 to 12 always worked at 3.6 and 4.0 cm.
- **Aim:** aimed between two dominoes, it can slip through the gap between them
  without touching either; there is only 0.27 cm to spare. So the carry line is
  spaced wide where it is cut: three dominoes 4.25 cm apart, the inhibitor
  aimed at the middle one. One domino out leaves 8.5 cm, which no wave jumps.
  - At 3.8 cm the wave still got across at friction 0.3: a domino slid over
    the fallen one.
  - At 4.5 cm the wave didn't cross even uncut at friction 0.3.
  - 4.1 to 4.4 cm worked at both 0.3 and 0.5.

## Switches

A single missing domino is not a gap: the next one is 4.45 cm away, within
reach of a 4.8 cm domino. Two missing leave 7.8 cm, which stops a wave. The
two dominoes taken out must be laid well aside, across the line. Laid 7 cm
along it, they bridged the gap.

## The template

The template's pocket walls (1.6 mm high, 1.2 mm wide, 0.4 mm clearance) are
in the simulation as fixed boxes.

At first a wall of one pocket stood inside a neighbour's pocket at the
crowded junctions. That domino was pushed over at the start: SUM fell with
both inputs 0. The walls are now cut where they would stand in another pocket,
as on the print (frames minus pockets). That leaves 1076 wall boxes round 268
dominoes.

## The whole machine

**Before the tell-tales were added** (the half adder alone, and the full
machine started from GO through its switches):
- **Half adder:** all three non-zero sums right at friction 0.3, 0.35, 0.4,
  0.45 and 0.5. At each friction, four placings with every domino misplaced
  at random (1 mm, 2 degrees): 20 of 20 right.
- **Full machine, from GO through the switches, with the template:** all four
  sums right at friction 0.3, 0.4 and 0.5. At each friction, three placings
  with every domino misplaced within its pocket (0.3 mm, 1.5 degrees): 9 of 9
  right.

**The finished exhibit** (`domino-adder.lua`'s own tour of all four sums,
with the tell-tales and the switches laid aside), at friction 0.3, 0.4 and
0.5, three placings each with every domino misplaced within its pocket
(`DA_JIT=0.03`): 9 tours of 9, 36 sums of 36, right.

Two faults were found on the way:
- **Switches:** the removed dominoes were first laid 7 to 10 cm along the
  line instead of across it, and bridged the gap; the waves ran on with both
  inputs 0.
- **Paths:** the parts file was looked for by `$PWD`, which is wrong when bpp
  has moved into the script's folder; the real working directory is used now.

## Resting

Once the hand has nothing to do and nothing has moved for half a second,
the Domino Half Adder stops stepping until there is something to do again. Stepped at
2400 steps a second, a machine at rest costs as much as one running, and
its parts never quite stop (their sleeping is turned off, as it must be
while they work): what was left once it had settled was up to about 0.15 cm/s and 0.07 rad/s (fallen dominoes rocking against each other).
"Not moving" is set just above that: 0.3 cm/s and 0.1 rad/s. Resting can't change a
result: woken, it carries on from exactly the state it stopped in,
speeds and all. It rests only between runs, so the runs themselves are as before. Over a 50 s run, 165 s of computing became 88 s.

## Speed (December 2026)

- **Sleeping.** bpp keeps every body awake, so each of the 270 standing
  dominoes was worked out 2400 times a second while it waited for the wave:
  the machine ran at 0.4 of real time on a slow two-core machine, its
  dominoes falling slowly on screen. Letting each domino and tell-tale sleep
  once placed (Bullet wakes it when a falling domino reaches it) takes 5 s
  of the machine from 13.3 s to 8.2 s there, and changes nothing else: all
  four sums right at friction 0.3, 0.4 and 0.5 and jittered (seven seeds).
  `DA_SLEEP=0` keeps them awake, as before.
- **Steps.** 2400 a second is where the junctions settle: the xor bench
  with only A (`tests/junctions.lua`, `GATE=xor`, now with `STEPS=`) leaves
  its left tap standing (1 or 2 of 30) at 2400, 3600 and 4800, but takes it
  (30 of 30) at 1200 and 1800. Every other junction, and the machine, came
  out the same at 1200, three times as fast, but the steps stay at 2400.
- **The wave** runs at about 77 cm/s in the machine (a straight stretch of
  A's line), against roughly 90 to 100 for real dominoes this size and
  spacing; what looked slow on screen was the simulation behind real time.
- **Pacing.** A frame advanced the machine 1/60 s however long the frame
  took; on a screen getting a few frames a second, 0 + 1's wave (3.5 s)
  took 45 s. Each frame now advances it as long as the frame took on the
  clock, up to 1/12 s (at 0.25 s the wave fell in bursts, several
  dominoes a frame), in the same 1/2400 s steps. In a software-drawn
  window here, the sums took 1.6, 9.8, 11.4 and 20 s; now 1.5, 6.5, 6.9 and
  7.3 s (the physics is then the limit on this slow machine). Headless test
  runs keep 1/60 s a frame, `DA_PACE=0`, so every run is the same.
- **The pocket walls as one.** Over a thousand walls, each its own object,
  are drawn one by one; as a few bodies of compound shapes (40 boxes each)
  and one mesh, drawing took a quarter less time here. But the machine went
  wrong on 2 of 16 jittered layouts (seeds 3 and 10), and as separate boxes
  on none, nor with the boxes made in reverse order: a compound collides a
  little differently. The walls stay separate boxes.
- **Why the basic demo's dominoes are quick** (`demo/basic/11-domino.lua`):
  they are 22 units tall under gravity of 9.81, giants if metres, so a fall
  takes seconds and 20 steps a second do: 4 a frame. These are 4.8 cm under
  981 cm/s2; a fall takes a tenth of a second and needs 40 steps a frame.

## A shorter machine (December 2026)

Fewer dominoes, as the falling ones are what costs. With the same junctions,
only shorter: turns of radius 5 cm (not 7), feeders 24 cm (not 40), the
carry's delay 25 cm longer than the SUM route (not 40), its run past the cut
15 cm (not 30). 268 dominoes to 219, the template 39 tiles to 28.

- **The cut's timing**, A alone (`tests/junctions.lua`, `GATE=machine SW=A`):
  the inhibitor knocks the carry line's domino out at frame 148, and A's own
  wave is still 6 dominoes short of it at frame 178: half a second spare,
  more than before (0.35 s), as the SUM route is shorter too.
- **At 1200 steps a second**, the machine's default now: all four sums right
  at friction 0.3, 0.4 and 0.5, and with every domino jittered in its pocket
  on 18 layouts; at 2400 too (friction 0.3 and 0.5, two jittered layouts).
- **On screen** (a software-drawn window here), 0 + 1, 1 + 0 and 1 + 1 took
  3.7, 3.9 and 4.2 s, against 5.2, 6.5 and 8.0 for the longer machine at
  2400 steps: near real time, the sums 3.1 to 3.6 s of the machine's.
- **Tried and not kept:** the straight runs spaced wider in their middles
  (up to 4 cm, by 0.3 cm a domino): little saved (268 to about 245), most
  of the machine being curves and the approaches to junctions; spaced wide
  all at once (2.6 to 4 cm), the wave sometimes died at the step.

## 600 steps a second (December 2026)

On a slower screen (a Ryzen 7 3700X, its turbo off at first) the machine
ran at a third, then half, of real time at 1200 steps a second: the physics
took 150 to 400 ms of every frame, the drawing 15. So:

- **600 steps a second**, now the default. Every junction the machine uses
  (`tests/junctions.lua`: turns of radius 5, fork, merge, inhibit, tap both
  ways, head-on, the half adder and the machine with each input) fell
  domino for domino as at 1200. Only the stand-alone xor bench (C of 23)
  differs, and it is wrong at 1200 too: not the machine's. The tour: all
  four sums right at friction 0.3, 0.4, 0.5 and on 15 jittered layouts.
- **The walls not touched** (`DA_WALLS=off`): right at friction 0.3 and 0.5
  and on 8 jittered layouts, at 600 steps.
- **The tour headless here:** 11.7 s at 1200, 8.4 at 600, 4.8 at 600 with
  the walls off. In a window here, as the waves run, 1200 gave 0.57 to 0.75
  of real time, 600 0.96 to 1.00 (21 frames a second), 600 without walls
  1.00 (29 to 31).
- **Threads** (bpp with Bullet's, `setThreads`): slower, 16.3 s against 11.5
  with two. A fallen row lies domino on domino, one group to Bullet, and a
  group can't be shared out.

