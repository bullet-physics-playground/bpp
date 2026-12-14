# Machines for Babbage's Hall

`MACHINES.pdf` beside this file is a typeset copy of it.

Every non-electronic computing machine worth considering for the hall, from
the list we began with and its additions (the conversation as exported, in
*Mechanical computation machines*), the three papers (*Early Computing
Machines*, *Computing after Babbage*, *Ball-and-disk integrator*) and the
rest of the field. Clocks are left out (they are a collection of their own), and so are
machines that compute with relays, valves or flowing water (see the end).

Each is scored from 1 to 5 for **interest** (how much there is to see and
understand: surprise, motion, history) and for **complexity** (how hard to
simulate in bpp and to print and build).

**The order** (since 2026-11-14) is by what a machine asks of a visitor,
so that each bay builds on the ones before it, and it is the order the
hall's bays are walked in, from the entrance (1) to the far end. It weighs
three things: the idea the machine computes (one bit, then arithmetic with
a carry, chance, number theory, programs, calculus, whole systems), how
much mechanism it takes to do it, and how much the machine shows (how many
things it does, how much you can try). A machine richer in its idea, or in
its mechanism for the same idea, comes later. The machines fall in five
tiers:

1. **One idea, little mechanism:** the abacus to the petrol-pump computer,
   the Domino Half Adder among them (it does one thing once: a one-bit sum),
   and the linkages that write, which follow the linkages they grow from.
2. **Arithmetic with a carry, or one analogue element:** the Differential,
   the calculators from Schickard's to Odhner's, the planimeter and its
   kin, the simple logic toys.
3. **Chance, number theory, programs:** the Galton and splitter boards,
   Jacquard's reader, Jaquet-Droz's Draughtsman and Writer, Spears's
   writing cam, the Totalisator, Lehmer's sieve, the Digi-Comp II.
4. **Analysis, dense calculators, ciphers:** Kelvin's machines, the
   analysers and solvers, the Millionaire, the Curta, the Hagelin, the
   Enigma.
5. **Whole systems:** the Differential Analyser, the fire-control
   computers, the Antikythera mechanism, the Z1, the difference engines,
   Babbage's at the very end.

Within a tier the order is judgement, and a few calls are open: the
integraph sits by the planimeter, its near kin; the Digi-Comp I, the
marble adders and Dr. Nim close tier 2, leading to the Digi-Comp II; the
Antikythera mechanism could stand earlier, but it is the most striking
machine on the list. The four at the very start (the abacus, the slide
rule, Napier's bones, the lock) have little or nothing to simulate.

Until 2026-11-14 the list was ranked by interest alone, the most
interesting first, and the hall walked it backwards. That put the Domino
Half Adder sixth, with the Pascaline and the Galton board (all scored 4),
and Lehmer's sieve second, for its modest mechanism, though factoring by
modular wheels asks far more of a visitor than adding does.

**Changes (2026-12-14):** Schickard's calculating clock (number 13)
built, its adder: six digits, the single-tooth carry through intermediate
wheels, and the bell; three ways, adding, taking away and 999,999 + 1. It
stands in west 6, facing the Pascaline across the nave (now east 6), the
two first carries side by side. The planimeter and Thomson's integrator
face each other at 7 (back in the list's order), the Galton and splitter
boards at 8, Lehmer's sieve and the Digi-Comp II at 9, the tide predictor
and the Differential Analyser (covered) at 10, and the Difference Engine
(covered) at west 11: the hall grows a row, its last bay spare. Napier's
cylinders, the clock's multiplying part, are still to come.

**Changes (2026-12-13):** Thomson's ball-and-disk integrator (number 21)
built, in west 8: three ways, multiplying, squares and a wave. It stands
after the splitter board, as the planimeter once did, so that the Galton
board and the splitter board still face each other; the bays after it
move on one (Lehmer's sieve to east 8, the Digi-Comp II to west 9, the
covered bays to east 9, west 10 and east 10), and it fills the spare bay
at the end: twenty bays, none empty.

**Changes (2026-12-09):** Amsler's planimeter (number 19) built, in its
bay at east 6: the pole outside four figures of 100 cm² each, and (Tab)
the pole inside, with the zero circle. Its year is 1854, when Amsler
devised it and set up his workshop (the list had 1856). Its wheel, rolling
across its arm while it slides along it, needed a change to bpp:
`v:setSolverInfo("frictionDirections", 2)` and `("slipFriction", 0)`.

**Changes (2026-11-28):** the linkages that write (number 9) built, in
west 5: an alphabet of linkages from William's synthesizer, a pen to each
stroke where one linkage can't draw the letter. The bays after it move on
one, and the planimeter's covered bay moves before the Galton board, so the
Galton board and the splitter board still face each other. The linkages (8) gain a
fourth way: Kempe's reversor and adder.

**Changes (2026-11-27):** three machines added, so the list has 51: the
linkages that write (9: a linkage computed for each letter, by William's
synthesizer), after the linkages; and Jaquet-Droz's Draughtsman and Writer
(29), beside Jacquard's reader; and William's own writing cam (30), after
them: one cam that writes a word. The rows after each move on one.
(2026-11-30: Maillardet's automaton, c. 1800, joins 29 as its kin, at
William's word: the same cams for across, down and the pen's lift, a
bigger store.)

**Changes (2026-11-26):** the linkages (number 8) built, in east 4,
facing the slide adder: Peaucellier's inverter, his straight line, and a
multiplier.

**Changes (2026-11-25):** the slide adder (number 7) built, in west 4,
and a covered bay for the linkages (8) facing it.

**Changes (2026-11-24):** the bead sort's second way, the spaghetti sort
(Dewdney's, 1984), with printed rods; the bead sort itself was built
2026-11-22, and number 5 is now built whole.

**Changes (2026-11-20):** the combination lock's second way, the
safecracker's (manipulation: reading the combination by feel).

**Changes (2026-11-19):** the combination lock is built (dated by Linus
Yale Jr.'s Monitor Bank Lock, 1862, the banks' first dial lock).

**Changes (2026-11-16):** the slide rule is built, then Napier's bones.

**Changes (2026-11-14):** the list is in walking order (below); the
splitter board is added (built); the Domino Half Adder is scored 3 for
interest, not 4 (it does one thing once).
Later the same day the splitter board got walls that send balls back.

**Changes since the first list:** the Galton board, built, is scored 2 for
complexity, not 1: feeding the balls in without a jam, and without a lean,
took a pair of metering wheels (see its FINDINGS).

**Earlier changes:** Lehmer's sieve was scored 5 there (with a
ball that drops when the holes line up), then 3; it is 4 here. The Curta and
the Enigma were left out there (too dense; electromechanical) and are in
here: the Curta as a cutaway, the Enigma for its mechanical stepping.

**Status:** *built*: in the hall, with its STL files (*built (accumulator)*:
its first part); *bay*: has a covered bay "in preparation"; blank: not yet planned.

## The list, in walking order

| # | Tier | Machine | Year | What it does | In bpp, and printed | Int. | Cx. | Status |
|---|---|---|---|---|---|---|---|---|
| 1 | 1 | Abacus, suanpan | ancient | beads | built: seven rods, 49 printed beads sliding on steel rods, held by friction; a finger adds, takes away and multiplies by the old rules (Tab: the three ways), a slate shows each | 1 | 1 | built |
| 2 | 1 | Slide rule | 1620s | multiplies by adding logarithms | built: a 25 cm Mannheim rule (A, B, CI, C, D, K, L), the slide and cursor bodies on sliders held by friction, set by a finger against each other; printed in halves, the scales printed on paper; a slate shows each step and the estimate that places the point (Tab: multiplying and dividing; squares, roots, cubes, reciprocals, logarithms) | 2 | 1 | built |
| 3 | 1 | Napier's bones, Genaille–Lucas rulers | 1617 / 1891 | rods laid side by side give a product to read off | built: Napier's set of ten four-sided rods (Glaisher), bodies laid by a hand on a tilted board, pressed together and read from where they lie (face up, cell level with the index); a slate shows the row, the diagonals and the rows added (Tab: Genaille's rods, the path along the triangles marked) | 2 | 1 | built |
| 4 | 1 | Mechanical combination lock | 1862 | the wheels' notches must line up: a lock that tests a number | built: Sargent & Greenleaf's arrangement, open: a dial and drive cam, three printed wheels on a post picked up by steel pins (lost motion), a lever on the bolt laying a steel fence across the rims; every push a contact, the hand dialling by the rules (left four, right three, left two), a slate showing each gate's place; the model tries every combination (the forbidden zone, numbers too close, 27 opening each lock); a second way, the safecracker's: the wheels 0.1 mm apart in size, a gentle hand feels the contact points and graphs their gap, and reads the combination | 2 | 2 | built |
| 5 | 1 | Bead sort and spaghetti sort | modern | physical sorting: beads fall on rods, or rods are stood on end | the bead sort built: nine steel rods on a printed frame, 72 printed beads on sliders held by friction; a hand threads each number's row, turns the frame upright on its hinge, and the rows are read from where the beads land; a slate shows the numbers laid and the rows. Its second way (`Tab`), the spaghetti sort: printed rods cut to 30 + 12 n mm stand upright in a rack (a base, a notch for each foot, a comb), a palm on a slide is lowered onto them and the rod it touches first, read from the contacts, is drawn out and laid down | 3 | 1 | built |
| 6 | 1 | Domino Half Adder | modern | dominoes falling add two bits | built: 268 dominoes on printed tiles | 3 | 2 | built |
| 7 | 1 | Slide adder (troncet, Addiator) | 1889 / 1920 | slides moved with a stylus add and carry by a hook | flat slides; the carry hook is the trick. Built upright, six printed bands of pegs on sliders behind a cover whose slots are joined by channels along the top (carry) and the bottom (borrow); the stylus a body moved by a hand's limited force; Tab: subtracting | 3 | 2 | built |
| 8 | 1 | Linkage function generators (the Peaucellier–Lipkin inverter and others) | 1864 / 1900s | bar linkages that compute a product, a square, a log; Peaucellier's computes 1/x | a few hinged bars each; a set of them would make one bay. Built flat on a board, every bar a body and every pin a hinge (the Walker Room's rules): Peaucellier's inverter (100 / x); Tab: his straight line, a slotted-lever multiplier, Kempe's reversor (twice an angle) and adder | 3 | 2 | built |
| 9 | 1 | Linkages that write | 2026 | type a letter: one-crank linkages draw it, each pen its own linkage, found by William Spears's synthesizer (a four-bar and RR dyads, by differential evolution); a letter with junctions split among pens, one to each stroke | every link a body, every pin a hinge; the cranks kept in step, as on a belt; an alphabet found in advance at three accuracies (sloppy, ok, very good: within 8%, 4%, 2% of the letter's height), so a better letter visibly takes more bars and more pens | 5 | 3 | built |
| 10 | 1 | Three-dimensional cams | 1930s | a cam shaped by two inputs gives a function of both (fire control's tables) | one shaped cam and a follower; prints well | 3 | 2 |  |
| 11 | 1 | Petrol-pump price computer | 1930s | multiplies the litres pumped by the price per litre, continuously, with variable-ratio gearing | a variator and counters; small | 3 | 2 |  |
| 12 | 2 | The Differential | 1827 | gears that add and subtract (Pecqueur's patent; older in clocks) | built: printed bevel gears | 3 | 2 | built |
| 13 | 2 | Schickard's calculating clock | 1623 | the first known calculator: adding wheels and Napier's bones | the adder built: six digits, each a wheel of ten teeth and a single tooth on its axle that pushes the pins of an intermediate wheel round a tenth of a turn as the digit goes from 9 to 0 (or back: the borrow); ball-nosed PLA leaf detents; the bell's lever past the last digit. The tooth's length works only in a narrow band (40.9 to 41.3 mm), as Schickard warned; 999,999 + 1 takes 860 N cm of the hand against 7 for a step. Facing the Pascaline. Napier's cylinders still to come | 3 | 3 | built |
| 14 | 2 | Pascaline | 1642 | adds, with Pascal's falling-weight carry | built: three digits, sautoirs, detents, stylus and stop | 4 | 3 | built |
| 15 | 2 | Comptometer | 1887 | key-driven adder: press a key and the column moves at once | keys, sectors and carry; no crank | 4 | 3 |  |
| 16 | 2 | Leibniz's stepped reckoner | 1694 | the first four-function calculator: the stepped drum | the stepped drum is the heart of the next three machines | 4 | 3 |  |
| 17 | 2 | Thomas Arithmometer | 1820 | the first mass-produced calculator: stepped drums, a sliding carriage | a stepped drum per digit and a carry; a fine follow-on to the Pascaline | 4 | 3 |  |
| 18 | 2 | Odhner pinwheel calculator (Brunsviga, Facit) | 1873 | pinwheels with retractable pins set the figures; turn the crank | flat pinwheels print well; the carry is the work | 4 | 3 |  |
| 19 | 2 | Planimeter (Amsler's polar) | 1854 | trace a shape's outline and a rolling wheel reads its area | built: a pole arm and a tracer arm (20 cm each), printed, on a pole and a steel ball; a printed wheel and drum on an axle along the tracer arm, its rim on the paper (one turn, 100 cm²); the hand leads the tracer round four figures of 100 cm² (Tab: the pole inside, and the zero circle); the wheel's roll-and-slide needed two fixed friction directions, a bpp change (its FINDINGS) | 4 | 2 | built |
| 20 | 2 | Integraph | 1880s | follows a curve and draws its integral | a wheel steering by its knife edge; a small step on from the planimeter | 4 | 3 |  |
| 21 | 2 | Ball-and-disk integrator | 1876 | James Thomson's: a ball between a turning disc and a cylinder; the cylinder turns as the integral | built: a printed disc on its shaft, a 1 inch steel ball in a cage on a carriage along a radius, a printed cylinder resting on the ball in slotted posts; the hand turns the disc and leads the ball along y(x): multiplying, squares (y = 2x reads x²), a wave; the contacts grip in two fixed friction directions, as the planimeter's wheel, and the disc turns on a 6-DoF joint (a hinge went unstable: its FINDINGS) | 4 | 2 | built |
| 22 | 2 | "Basic Mechanisms" kit | 1953 | the US Navy fire-control course's set: differential, cam function generator, slide multiplier, component solver | each a small exhibit; together, one bay that explains the aiming machines | 4 | 2 |  |
| 23 | 2 | Digi-Comp I | 1963 | plastic sliders and pegs: three flip-flops and programmable logic | slides, pegs and a lever: simple parts, many of them | 4 | 2 |  |
| 24 | 2 | Marble adders (Turing Tumble, Wandel's) | modern | marbles flip levers to add binary numbers | contact and gravity; very like the Digi-Comp II | 4 | 2 |  |
| 25 | 2 | Dr. Nim | 1965 | a marble machine that plays Nim, and wins | a few flip-flops and marbles: a little cousin of the Digi-Comp II | 4 | 2 |  |
| 26 | 3 | Galton board | 1873 | balls falling through pins pile up into the normal curve | built: 150 steel balls, twelve rows of printed pins, thirteen bins; the balls metered in one at a time by two mirror-image slotted wheels (a neck jams in two dimensions, or floods the pins; one wheel made the board lean its way); first scored 1 for complexity, it took more than balls and pins | 4 | 2 | built |
| 27 | 3 | Splitter board | 2026 | a Galton board whose pins are made independent coins (a neck over every pin), with walls that swallow balls (first passage, the reflection principle, gambler's ruin) or send them back (the pile folds, or goes flat), exactly | built: the Galton board's machine, twelve rows of splitters (a steel pin carrying a printed tooth), exit blocks, ramps and a tube for each row a ball can be caught at, or half teeth for walls that send balls back; the teeth come in sets matched to the balls' bounce (SPLITTERS.md) | 4 | 3 | built |
| 28 | 3 | Jacquard's card reader | 1804 | punched cards choose which hooks lift: the first stored program | needles, cards and hooks; a reader for a programmable exhibit | 3 | 3 |  |
| 29 | 3 | Jaquet-Droz's Draughtsman and Writer | 1774 | automata whose arms draw and write: cams code the hand's movement across and down, a third lifts the pen; the Draughtsman draws four pictures, the Writer any text of 40 letters, set on a programme wheel | a cam stack, three followers, the arm and a pen lift (the Draughtsman: 36 cams, 12 groups of three; the Writer: 120 cams, a group of three a letter, chosen by a 40-wedge programme disk); the Draughtsman first (one picture, one set of cams), the Writer's stack and wheel after; a few letters' cams, not its 6,000 parts. Beside them, their sister the Musician (her arms, hands and fingers play five tunes on a real organ, her chest "breathing", her eyes on her fingers; 2,500 parts; her fingers a pinned two-part cylinder, her arms and body cams) and their kin Maillardet's automaton (c. 1800), whose stack of cams draws four pictures and writes three poems | 5 | 4 |  |
| 30 | 3 | Spears's writing cam | 2022 | one cam writes a whole word: its rim pushes a yoke sideways and its top surface lifts a follower, together placing a point on an arm that swivels and slides through a fixed pin, and the pen at the arm's end writes; one turn writes "Daisy" | a cam on a hinge, a yoke and a follower on sliders against it, the arm on a sliding swivel; its two profiles come from the word in closed form (the pen, the point and the pin are in line) or by William's genetic algorithm, which keeps them smooth enough to follow; printed in one piece (2022); his code in `exhibits/WritingCam/source/` | 5 | 3 |  |
| 31 | 3 | Automatic Totalisator | 1913 | racetrack betting: a great shaft adder of differentials counts tickets and sets the odds | differentials (built) chained; the first real-time computer, the Science Museum says | 4 | 3 |  |
| 32 | 3 | Lehmer's number sieve | 1926 / 1932 | factors numbers: loops of different lengths (bicycle chains, later toothed wheels) turn until gaps line up, and a ball or pin drops through to stop it | built: four Geneva-driven wheels of 9, 8, 7 and 5 places with pegged holes, and a cam-lifted probe; factors by Fermat's way | 4 | 3 | built |
| 33 | 3 | Digi-Comp II | 1965 | marbles rolling down a board of flip-flops count, add and multiply in binary | built: a two-level board, thirteen printed rockers tipped over by the balls alone (a steel ball in each for weight, a foot below for CLEAR) make the accumulator, MQ and distributor; hand-set switches (MULTIPLY, CLEAR, COUNT, the memory), COMPLEMENT's shutters, OVERFLOW's; a feeder held by an escapement; AUTO, a thread from a trip lever at the bottom to the START lever; programs run line by line | 5 | 3 | built (count, add, multiply, subtract, divide; AUTO) |
| 34 | 4 | Kelvin's tide predictor | 1872 | adds ten or more sine waves (the Sun's and Moon's tides) and draws a year of tides | cranks and slotted yokes are easy; the cord over the pulleys that adds them: bpp has no rope, but a rope of linked beads works if it isn't much lighter than its weights (tested: see below) | 5 | 3 | bay |
| 35 | 4 | Kelvin's harmonic analyser | 1878 | integrators find the Fourier coefficients of a measured curve (the tide predictor in reverse) | ball-and-disk integrators in a row | 4 | 3 |  |
| 36 | 4 | Michelson and Stratton's harmonic analyser | 1898 | 80 springs sum and analyse waves; it showed the Gibbs overshoot | springs and levers: Bullet springs, many of them | 4 | 3 |  |
| 37 | 4 | Kelvin's equation solver (and Wilbur's) | 1878 / 1936 | tilting plates on pulleys and cords solve simultaneous linear equations | plates, pulleys, cords: the cords are the hard part | 4 | 3 |  |
| 38 | 4 | Torres Quevedo's algebraic machines | 1890s | find the roots of polynomials with his "endless spindle" logarithmic gearing | special gearing; little known and striking | 4 | 4 |  |
| 39 | 4 | Millionaire | 1893 | the first direct multiplier: a "multiplication body" of tongues gives each product at once | complex, dense | 3 | 5 |  |
| 40 | 4 | Curta | 1948 | a pocket four-function calculator: one stepped drum, nines' complements for subtraction | small and dense: the stepped drum and carry are doable, the whole machine very hard; best as an oversized cutaway (first left out as too dense) | 5 | 4 |  |
| 41 | 4 | Hagelin M-209 | 1940 | a fully mechanical cipher machine: six pin wheels and a drum of 27 lugged bars | all mechanical, but many small parts: pins, lugs, a print wheel | 4 | 5 |  |
| 42 | 4 | Enigma (its rotors' stepping) | 1923 | a keypress steps the rotors by pawls and notches; the current's path through them lights the cipher letter | the stepping is mechanical (the middle rotor's double step comes of itself); the wiring is a lookup in Lua; prints, with wire, contacts and LEDs (first left out as electromechanical) | 5 | 3 |  |
| 43 | 5 | Differential Analyser | 1931 | wheel-and-disc integrators, wired in a loop, solve differential equations and draw the answer | rolling contact that must not slip; Bush's torque amplifiers can be motors; Hartree built one in Meccano | 5 | 4 | bay |
| 44 | 5 | Argo clock and Dreyer table | 1912 / 1911 | WWI battleship fire control: plotting the target's course and range by integrators and a plotting table | integrators (as the ball-and-disk) and a plotting pen | 4 | 4 |  |
| 45 | 5 | Torpedo Data Computer | 1940s | a submarine's analogue fire control | like the rangekeeper, smaller; partly electrical | 4 | 5 |  |
| 46 | 5 | Ford Rangekeeper Mk I | 1917 | a battleship's fire-control computer: integrators, differentials and cams solve where the target will be | its parts each are doable (the Differential, integrators, cams); together, a big job | 5 | 5 |  |
| 47 | 5 | Norden bombsight | 1930s | a gyro-steadied sight whose analogue computer (rate discs, cams) solves the bombing problem | the computing (disc integrators and cams) is doable; the gyro too, as in Euler's Gallery; whole, very complex | 5 | 5 |  |
| 48 | 5 | Antikythera mechanism | c. 100 BCE | a gear train for the Sun, Moon and planets, the lunar phase, eclipse dials; a pin-and-slot gear for the Moon's varying speed | gears, as in the Differential (convex-hull teeth), and many of them; printed replicas exist | 5 | 4 |  |
| 49 | 5 | Zuse Z1 | 1938 | the first freely programmable computer, binary floating point, all mechanical: sliding steel plates and pins | its plate logic is lovely to simulate gate by gate; the whole machine is far beyond us | 5 | 5 |  |
| 50 | 5 | Scheutz difference engine | 1853 | the first working difference engine, with a printer | as Babbage's; one of them is enough | 3 | 5 |  |
| 51 | 5 | Babbage's Difference Engine | 1822 / 1849 | tabulates a polynomial by adding its differences, with no multiplying | two orders of difference, three digits, is a good model: figure wheels and Babbage's carry, after the Pascaline | 5 | 5 | bay |

## By kind

- **Adding and counting** (digital): Schickard, the Pascaline, Leibniz, the
  Arithmometer, the pinwheels, the Comptometer, the Millionaire, the Curta,
  the slide adder, the Totalisator, the petrol-pump computer.
- **Tabulating and programmed:** the Difference Engines (Babbage's, Scheutz's),
  Jacquard's reader, Jaquet-Droz's Writer, the Zuse Z1.
- **Drawing and writing:** the linkages that write, Jaquet-Droz's Draughtsman
  and Writer, Spears's writing cam.
- **Logic and play:** the Digi-Comps, Dr. Nim, marble adders, the domino adder,
  the Galton board, the bead and spaghetti sorts.
- **Number theory, ciphers and locks:** Lehmer's sieve, the Enigma, the
  Hagelin M-209, the combination lock.
- **Calculus and waves** (analogue): the planimeter, the integraph, the
  ball-and-disk integrator, Kelvin's tide predictor and harmonic analyser,
  Michelson and Stratton's analyser, the Differential Analyser.
- **Algebra:** Kelvin's and Wilbur's equation solvers, Torres Quevedo's root
  finders, linkage function generators, three-dimensional cams, the
  "Basic Mechanisms" kit.
- **Aiming:** the Argo clock and Dreyer table, the rangekeeper, the Norden
  bombsight, the Torpedo Data Computer.
- **Astronomy:** the Antikythera mechanism.

## Left out, and why

- **Electromechanical and electronic:** Stibitz's Model K (relays), the bombes,
  the Harvard Mark I, Colossus, ENIAC and after, and the Mallock machine
  (electrical). The Enigma is kept because its stepping is mechanical and its
  wiring is a fixed lookup; the bombe is not, being relays and motors.
- **Water:** Lukyanov's water integrator and Phillips's MONIAC compute with
  flowing water, which Bullet does not do (rigid and soft bodies only).
- **Clocks and orreries:** a collection of their own.
- **Program stores that don't compute:** music boxes and Jacquard's looms
  (Jacquard's card reader is kept, as an input for another machine).
  (Jaquet-Droz's Musician was here; 2026-11-30, at William's word, she
  joins her brothers at 29: her arms, hands and fingers find the keys of
  a real organ, as their arms find the paper.)
- **Hollerith's machines** (electrical counting) and **MEMS and nanomachines**
  (too small to print).

## How the hall uses this list

The hall's bays are walked in the list's order, so a new exhibit goes in
its place in it and the bays after it move along one (the hall grows by a
pair of facing bays when it needs one). With twenty bays (since
2026-11-28) the hall holds the sixteen built and the four covered "in
preparation" (since 2026-12-13, none empty), in this order: the suanpan and the
slide rule (west 1, east 1), Napier's bones and the combination lock (west
2, east 2), the bead sort and the Domino Half Adder (west 3, east 3), the
slide adder and the linkages (west 4, east 4), the linkages that write
and the Differential (west 5, east 5), the Pascaline and the planimeter
(west 6, east 6), the Galton board and the splitter board facing each
other (west 7, east 7), Thomson's integrator and Lehmer's sieve (west 8,
east 8), the Digi-Comp II and the tide predictor (west 9, east 9), and the
Differential Analyser and the Difference Engine (west 10, east 10). Three
exceptions to the list's order: Thomson's integrator (21) stands after the
splitter board, for the same reason as the planimeter once did; the
planimeter (19 in the list) stands before the Galton board, so that the
Galton board and the splitter board still face each other (it waited after
the splitter board until the linkages that write came in, 2026-11-28); and
the linkages (8) have a covered bay facing the slide adder (7), the next
machine on the list, so that the slide adder moved
everything after it one row on, each on its own side. The machines are being built from the start
of the list on: the first four as simple hand-worked pieces at the start
of the walk (William, 2026-11-15).

**Rope.** bpp has no rope (its soft bodies are cloth). A rope of small
spheres joined by ball joints works, tested as an Atwood machine over a
5 cm pulley: with 60 beads making a 50 g rope between 200 g and 250 g
weights, it stretched under 0.3% and the weights accelerated at 95 to
103 cm/s^2 against the textbook 98, at 2400 steps a second and 100 solver
passes, about a second of computing per simulated second. A rope 2500 times
lighter per bead than its weights broke at any step size: the rope must not
be too much lighter than what hangs on it. That suits the tide predictor
(its pen weight can be light) and the equation solvers. The other way is to
add Bullet's own rope (`btSoftBodyHelpers::CreateRope`) to bpp, a C++
change. The best candidates for new bays, for interest against effort,
were the Galton board and the planimeter (quick and clear), and the Enigma
and the Antikythera mechanism (striking, and within reach). The Galton
board is built (2026-11-12), and the planimeter (2026-12-09); then
Thomson's integrator (2026-12-13), which the harmonic analyser and the
Differential Analyser will need.
