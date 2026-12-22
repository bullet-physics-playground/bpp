# Babbage's Hall

`README.pdf` beside this file is a typeset copy of it.

A Victorian engineering hall of machines that compute: cast-iron columns
painted Brunswick green, with gilded capitals, gas lamps, a glass barrel
vault, red brick, brass rails and encaustic tiles. **Every machine in it can
be 3D printed and built**: each exhibit's folder holds its OpenSCAD sources,
a script that makes its STL files, and a README saying what else to buy and
how to put it together. What is printed is what is simulated.

The machines **ask more of you as you walk on**, from the suanpan at
the entrance to Babbage's own Difference Engine at the far end: a bay on the
west side, then the one facing it on the east, and on (`MACHINES.md` says
how they are ordered). The bays still waiting for their machines stand covered,
"in preparation". When an exhibit's script turns up in its folder, its bay
comes to life.

| Bay | Exhibit | |
|---|---|---|
| west 1 | **The suanpan**: the Chinese abacus, worked by a finger by the old rules, a slate showing each; Tab: adding, taking away, multiplying | `exhibits/Suanpan/` |
| east 1 | **The slide rule**: a Mannheim rule, worked by a finger, a slate showing each step and the estimate that places the point; Tab: multiplying and dividing, then squares, roots, cubes, reciprocals and logarithms | `exhibits/SlideRule/` |
| west 2 | **Napier's bones**: ten four-sided rods (Napier's own set of tables), laid by a hand on a tilted board and read from where they lie; a slate shows the row and the adding; Tab: Genaille's rods, whose triangles carry | `exhibits/NapiersBones/` |
| east 2 | **The combination lock**: three wheels behind a dial, set one at a time by the dialling rules; when every gate is under the fence it falls in, and the bolt can be drawn. A hand dials, a slate shows where each gate stands. Two ways (`Tab`): dialling, and the safecracker's, which reads the combination off the lock by feeling the contact points and graphing them, with a click for each contact and a tone for each reading | `exhibits/CombinationLock/` |
| west 3 | **The bead and spaghetti sorts**: numbers as rows of beads on nine rods; turned upright, gravity sorts them. Two ways (`Tab`): the bead sort, and the spaghetti sort, rods cut to the numbers' lengths and stood on end, a flat palm lowered onto them taking the tallest first | `exhibits/BeadSort/` |
| east 3 | **The Domino Half Adder**: dominoes that add two bits | `exhibits/DominoAdder/` |
| west 4 | **The slide adder**: Troncet's arithmographe and the Addiator: a stylus moves banded columns, and carries round a hook at the top; Tab: adding, subtracting (borrowing round the bottom) | `exhibits/SlideAdder/` |
| east 4 | **Linkages that compute**: hinged bars flat on a board. Peaucellier's inverter puts Q at 100 / x; Tab: his straight line, drawn by a pen; a slotted-lever multiplier (a × b, and squares); Kempe's reversor, which doubles an angle, and an adder whose pen draws a limaçon | `exhibits/Linkages/` |
| west 5 | **Linkages that write**, covered (2026-12-04): the first exhibit's linkages collided, and the bay waits for a buildable one. Meanwhile `exhibits/LinkagesWrite/built-capitals.lua`, `built-cursive.lua` and `built-old.lua` show the letters built as real parts | `exhibits/LinkagesWrite/` |
| east 5 | **The Differential**: bevel gears that add and subtract | `exhibits/Differential/` |
| west 6 | **Schickard's calculating clock**: the first machine that carried by itself (1623): on each digit's axle one more tooth, which pushes an intermediate wheel round as the digit goes from 9 to 0, and the next digit turns on; Tab: adding, taking away, 999,999 + 1 and the bell | `exhibits/Schickard/` |
| east 6 | **The Pascaline**: Pascal's adding machine, with his falling-weight carry | `exhibits/Pascaline/` |
| west 7 | **Amsler's planimeter**: lead a point round a figure, and a wheel rolling and sliding on the paper reads its area; Tab: the pole inside, and the zero circle | `exhibits/Planimeter/` |
| east 7 | **Thomson's integrator**: a disc turns, a ball on it at y from its centre rolls a cylinder, and the cylinder turns by the integral of y dx; Tab: multiplying, squares, a wave | `exhibits/BallDisk/` |
| west 8 | **The Galton board**: balls falling through pins pile up in the bell of the normal curve | `exhibits/GaltonBoard/` |
| east 8 | **The splitter board**: a Galton board whose pins are independent coins, with a wall that swallows balls (first passage, exactly), or walls that send them back | `exhibits/GaltonBoard/` |
| west 9 | **Lehmer's number sieve**: wheels with holes that sieve for factors | `exhibits/LehmerSieve/` |
| east 9 | **The Digi-Comp II**: balls that compute in binary on a two-level board of flip-flops (counting, adding, multiplying, subtracting and dividing) | `exhibits/DigiComp2/` |
| west 10 | **Kelvin's tide predictor**: twelve cranks and one cord draw Boston's tide | `exhibits/TidePredictor/` |
| east 10 | **The Differential Analyser**: two integrators in a loop draw the answer to y'' = -y (F: frontlash units close its circle); Tab: four more equations | `exhibits/DifferentialAnalyser/` |
| west 11 | The Difference Engine | in preparation |
| east 11 | (spare) | |

`HANDOFF.md` is where a new chat starts: how to work, build and test, and
what's next. `MACHINES.md` lists every machine considered for the hall (51 of them),
in the order the hall walks them, with how each would be simulated and printed.

## Running it

Open `hall.lua` in bpp, or from the repository's top folder run
`release/bpp -f demo/WyomingWill/BabbagesHall/hall.lua`. Each exhibit also
runs on its own from its folder.

| Key | |
|---|---|
| `Tab` | walk on: the view from the entrance, the exhibits, the view from the title wall. An exhibit with a lectern is two stops: walking up to it (the table and its lectern), then stepping in (`Shift+Tab` the same, back). Walking up, you see it standing still; it starts the first time you step in (or press one of its keys), and from then on carries on whenever you're at it. Tab or Shift+Tab to another of an exhibit's ways and back, though, and that way starts again from the beginning, as if just set up: its tour plays again (to see part of a tour again, Tab away and back) |
| `Shift+Tab` | walk back |
| | (an exhibit with a close view, the Digi-Comp II: one more `Tab` after stepping in goes close to the machine and its sign; `Shift+Tab` back) |
| `]`, `[` | on to the next exhibit, back to the one before: past the stepping in and an exhibit's other ways, to where Tab first arrives (the views at either end count as exhibits) |
| `D` | held back, here as at the exhibits: in bpp it lets bodies sleep, or not, for the whole hall, and bpp keeps the choice for the next run. Off, the Digi-Comp II and Lehmer's sieve crawl, and everything with them; the hall says so in the console as it starts. Turn it back on with the toolbar's button by the restart arrow (its yellow dot at the top right) |
| `F4` | all sound off, and on again. What you hear: the exhibit you're at, live, from its physics; the machines in the bays beside you along the nave, within 6 m, softly (each one's own tour, recorded, but not the Galton and splitter boards, whose rain of balls is only a hiss from there: `tools/make-ambient.py`; they wait while bpp is paused). The "Hall: sound" slider sets how loud (`HALL_SOUND=0.5` to start at that) |
| `F3` | find an exhibit: type part of its name (any of its ways', a view's) or its number, the "Hall: stop" slider's. The status line shows the match and the pane the list; `Tab` and `Shift+Tab` pick among the matches, `Backspace` takes a letter off, `Return` goes there, `Esc` (or `F3`) leaves it. Every key is the finder's while it's open |
| `I` | at an exhibit with a lectern: its label, close up; again, back |
| `PgDn`, `PgUp` | at an exhibit whose label has pages: the next page, the one before (the card says which, and "PgDn: more") |
| `H` (or `F1`) | at an exhibit: its manual, opened in your PDF viewer (its `MANUAL.pdf`; its `README.pdf` where it has no manual yet); at the entrance or the title wall: this guide. At the Pascaline and the Digi-Comp II, where `H` is the machine's own, `F1` |

An exhibit can have **ways of its own**: the suanpan has three (adding,
taking away, multiplying), the slide rule, Napier's bones, the combination
lock, the bead sort (the spaghetti sort), the slide adder and the planimeter two each, Thomson's integrator three (multiplying, squares, a wave), and the splitter board five (a
wall that catches balls, gambler's ruin, a wall that sends balls back, the
pile going flat, no walls). Each is a stop of its own, after the first's
approach: Tab steps on through them, and the lectern's card changes to
that way's label. Each way is the exhibit's script, unchanged, loaded in a
world of its own with its own environment variables (`SB_WALLS=...`); the
one you're at stands in the bay, the others are put away under the floor,
on a layer that isn't drawn. Its sliders carry the way's name
(`Splitter, ruin: ...`). An EXHIBITS entry lists them as `modes`.

Click the 3D view first so it has the keyboard. Everything else goes to the
exhibit you're at, with the same keys as when it runs on its own; the
Shortcuts pane lists them, at its top (one line of the hall's first: where
Tab and Shift+Tab go). Resting the mouse on an exhibit's table, or its
placard, says what it is. `HALL_START=differential` (any part of a name)
starts at that exhibit, stepped in, so that it starts at once (the
in-hall checks rely on this), and `HALL_START=end` at the title wall.
`HALL_KEYS="300:F3,l,o,c,k,Return;900:]"` presses keys at given frames and
prints where each leaves you, for trying the hall's keys headless.
`HALL_LIGHT_AS=aisle` keeps the aisle's light at an exhibit too, for
comparing it with the exhibit's on arrival (screenshots, `tools/shots.sh`).

On Tab and Shift+Tab the camera flies to the next stop, out of the bay, along
the aisle and into the next bay, in 1.2 to 3.5 seconds. The exhibit you're
going to starts at once; its own camera moves wait until you've arrived.
`HALL_FLY=0` jumps instead, as before. The way stays inside the hall's walls
(`HALL_FLY_LOG=1` prints each flight's extent, or `=file` writes it there).

## How it works

The machinery is Euler's Gallery's, unchanged; the building around it is new.

- **Separate worlds.** Each exhibit runs in a Bullet world of its own, at its
  own coordinates, drawn in its bay. Only the exhibit you are standing at is
  stepped.
- **Sandboxes.** Each exhibit is loaded with its own globals, its own random
  numbers, and its own sliders, keys and help.
- **Files.** An exhibit finds its files from its own folder.
  `hallPath(name)` gives a file's path from bpp's folder; the exhibits use it
  to hand OpenSCAD the full path to their parts files.
- **Loading, a bit at a time, and parts built in the background.** The
  hall itself is shown first, with a sheet over each exhibit's bay; the
  exhibits are then loaded, the one you're at (or walking to) first, up to
  three at once, and each sheet comes off as its exhibit arrives. The status
  bar says which are loading and how many parts OpenSCAD is building. Walk
  to a bay that is still being set up and you see it from the aisle; it
  comes to life when it has loaded. Loading is slow only while OpenSCAD
  makes an exhibit's parts, the first time and after its files change; with
  a bpp that has `openscadBuild` the hall goes on meanwhile (you can walk,
  and the exhibit you're at runs): each load is a coroutine, and when its
  script asks for a part not built yet the hall has bpp build it in the
  background (several at once, one per spare core) and the load waits
  there. From an empty cache, here, all 297 parts took 7 minutes and the
  hall drew every second of it; cached, the whole hall loads in 5 seconds.
  A run with no window (`bpp -n`) builds each part at once, as before, so
  its frames don't run on meanwhile. `HALL_TRACE=file` writes a line a
  second: the frames drawn and the status.
- **Requirement:** a bpp with separate worlds (`v:newWorld`).
- **POV-Ray.** The hall renders in POV-Ray (File, or `bpp -e`) as on the
  screen, with a bpp that exports each object moved to where its world is
  drawn (`v:placeWorld`); an older one exports every exhibit at its own
  coordinates, piled up in the middle of the nave. The exhibits' ground
  planes, invisible on the screen, are left out: in POV-Ray a plane has no
  edges and would cover the tiled floor.

## What it costs the computer

Only the exhibit you're standing at is stepped; the others wait where they
are, and at the two views nothing is. And each exhibit **rests** when it has
nothing to do: once its hand is idle and nothing has moved for half a
second, it stops stepping until there's something to do again (a key, or
the tour's next step). The physics is the expensive part. The exhibits take
2400 steps a simulated second, which the gear teeth and the dominoes need,
and a machine standing still costs as much to step as one running. Resting
changes nothing it computes: woken, it carries on from exactly where it was.
Measured over a 70 s run on its own, the Differential took 79 s of
computing without resting and 16 s with it (its tour ends after about 20 s);
over 50 s, the Domino Half Adder took 165 s and 88 s.

The **cost meter** (after the Rec Room's) shows in the console every 10
seconds what each frame spends its time on, in milliseconds. It is off
unless you turn it on: the **Hall: meter** slider (1 on, 0 off), in the
Params pane at the two views down the hall (the entrance and the title
wall), or `HALL_METER=1`. Here, at the
Differential during its tour, and then resting after it, on a computer
drawing in software (no graphics card), so its drawing is slow:

```
HALL METER -- ms per frame, averaged over the last 10 s (the "Hall: meter" slider: off)
  7 frames a second; at the Differential: resting (not stepping) in 0% of the frames
  physics 22.27   scripts 0.82   garbage (Lua's own)   drawing 25.28
  busy    48.4 ms of each 153.5 ms frame (32%); longest frame 219 ms
  outside the hall's code 105.2 ms a frame (bpp itself, the graphics driver, waiting for the screen)

HALL METER -- ms per frame, averaged over the last 10 s (the "Hall: meter" slider: off)
  9 frames a second; at the Differential: resting (not stepping) in 100% of the frames
  physics 0.01   scripts 0.10   garbage (Lua's own)   drawing 22.66
  busy    23.9 ms of each 113.1 ms frame (21%); longest frame 148 ms
  outside the hall's code 89.2 ms a frame (bpp itself, the graphics driver, waiting for the screen)
```

- **physics:** the exhibit's steps, and bpp's own.
- **scripts:** the exhibit's own Lua, every frame.
- **garbage:** Lua's own collector by default, which works a little at a
  time. `HALL_GC_MS=2` collects up to 2 ms every frame instead, as the Rec
  Room does, so garbage never piles up into one long collection; here it
  cost 0.4 ms every frame, so it's off unless the freeze log shows pauses.
- **drawing:** the processor's side of drawing the frame. The graphics
  card's own work isn't in it; bpp's `v.drawTiming = true` shows that.
- **busy:** all of it, against the time a frame has. bpp runs on one
  processor core, so a busy core shows as 100% in `top`.
- **outside the hall's code:** the rest of the frame: bpp's own work, the
  graphics driver finishing the picture, and waiting for the screen.

`HALL_METER_S` sets how often it prints; `HALL_METER_FILE=path` also
appends each report to that file.

While the meter is on, a frame that takes longer than a quarter of a
second is noted in the console with the time of day (`HALL_FREEZE_MS`,
250; 0: never).

The placards' lettering is made by `python3 make-labels.py` (needs Pillow,
NumPy and the DejaVu fonts) into `hall-meshes/`. An exhibit's **lectern**, a
museum label on a brass post at its table's right front corner, turned to
face the visitor walking up (the exhibit's first stop), is built when
its card is there: `python3 make-lecterns.py` (Pillow, DejaVu) writes each
card, the name, a line and a few sentences, as
`hall-meshes/lectern-<placard>.png` (36 x 24 cm). Every exhibit on
show has one. A label can have **pages**, a list of cards: the first
`lectern-<key>.png`, then `lectern-<key>-2.png` and on, each numbered;
`PgDn` turns them. An exhibit with ways has a label for each way (its
mode's `card`): the splitter board's has two to four pages each, ending
with a page of further reading.

**Every machine gets a manual**, `MANUAL.pdf` in its folder: how to work
it, step by step, with pictures, and the exhibit's keys; its README is the
builder's reference and its FINDINGS the measurements. `H`, at the exhibit
or running it on its own, opens the manual in your PDF viewer
(`lib/open-manual.lua`; where there is no manual yet, the README); `F1` does
too, everywhere, and is the key at the Pascaline and the Digi-Comp II,
whose `H` is their own. Every machine on show has one (the splitter
board's is `MANUAL-splitter.pdf`, beside the Galton board's in their
shared folder).

Every `.md` file has a typeset `.pdf` beside it; `./make-pdfs.sh` rebuilds
them all (needs `pip install markdown playwright`). The STL files are not
kept in the repository: each exhibit's `make-stls.sh` makes them from its
OpenSCAD sources.

## Exhibit standard

Every exhibit stands on the same kind of table, drawn by `lib/exhibit-table.lua`:

- **Height:** the table top is 100 cm above the floor, just above the
  placard's board (95 cm), so the machine stands above its label. The top
  is the exhibit's y = 0, its floor plane at y = -100, and its `floorY` in
  `hall.lua` is -100.
- **Size:** the machine's footprint plus 30 cm on every side, rounded up to
  the next 10 cm, and never smaller than 80 x 60 cm. The machine keeps its
  real, printable size: the suanpan's table is 100 x 90, the slide rule's
  100 x 80, Napier's bones' 110 x 90 and the combination lock's 100 x 80 (each with its slate), the Differential's 80 x 80, Lehmer's
  sieve's 120 x 80 (with its board), the Galton board's 110 x 70 and the
  splitter board's 130 x 70 (each with its sign), the Pascaline's 110 x 80,
  the Domino Half Adder's 180 x 230, the Digi-Comp II's 110 x 220, the
  planimeter's 170 x 130 (190 x 130 with the pole inside), Thomson's
  integrator's 120 x 90 (with its slate beside it).
- **Place:** the hall moves each exhibit forward in its bay until the
  table's front edge is 60 cm behind the rail (`TABLE_GAP`), so the machine
  is seen close from the aisle. A table too deep for that stays in the
  middle of its bay.
- **Look:** an oak top, 4 cm, with a brass edge; an apron; cast-iron legs
  with stretchers.

An exhibit builds its table with

```lua
local path, f = DIR .. "../../lib/exhibit-table.lua"
if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))   -- (Lua 5.1)
else f = assert(loadfile(path, "t", _ENV)) end                        -- (Lua 5.2 on)
local TABLE = f()
local top = TABLE.build(machineWidth, machineDepth, { x = cx, z = cz })
```

(loaded into its own environment, so in the hall it builds in its own
world, with the exhibit's own `Plane` and globals; Lua 5.1 and 5.2 do that
differently, as above), and it runs on its own just the same.

## Notes for exhibit authors

Things about bpp that cost time, and how the exhibits handle them:

- **OpenSCAD caching.** bpp caches each OpenSCAD part by the text asked for,
  not by what the included files say, so an edited `.scad` file is not seen.
  The exhibits put a checksum of their parts files into that text. Parts
  that don't depend on the machine (the Digi-Comp's sign letters) come from
  a `.scad` of their own, so changing the machine doesn't make them again.
- **Timing of settings.** An OpenSCAD mesh's place has to be set after it is
  added to the world. Its `collides` has to be set before: collision groups
  are fixed when a body is added.
- **Gear contact.** Bevel teeth as meshes (GImpact) jammed and slipped. As
  compounds of convex hulls (one per tooth, plus the body) they mesh well.
  See `exhibits/Differential/FINDINGS.md`; `parts/make-hulls.py` there makes
  them from the same OpenSCAD source.
- **`.scad` files and git.** bpp's top-level `.gitignore` ignores `*.scad`,
  so a new exhibit's parts files are silently left out of a commit. The
  hall's own `.gitignore` has `!*.scad` to keep them; check with
  `git status` that they are there.
- **One source of geometry.** The Pascaline keeps every moving part's shape
  as primitives in a Lua file; the simulation builds its bodies from them and
  writes `geometry.scad`, from which OpenSCAD builds the printed parts.
- **Centre of mass.** A Bullet body's origin is where gravity acts, so a
  lever built from an off-centre mesh must have its origin moved to its
  centre of mass (the Pascaline's `bodyOf` does this).
- **Lettering the same size everywhere.** From where Tab brings you, a
  backboard's numbers stand 4.0 to 5.0% of the view's height and its words
  2.5 to 3.2%; `tools/text-sizes.py` measures every exhibit against it.
  A board square to the camera's line of sight reads evenly
  (HANDOFF.md, section 6, step 8).
- **Wheels that roll while they slide** (the planimeter's, an integrator's)
  need `v:setSolverInfo("frictionDirections", 2)` and `("slipFriction", 0)`
  in their world, and anisotropic friction on the wheel; Bullet's own
  friction flings a light one round (`exhibits/Planimeter/FINDINGS.md`).
- **Only what opens shows in the menu.** bpp's Demos menu lists every `.lua`
  file it finds, except in a folder holding an empty `.nomenu` (and below
  it); the CI's smoke run skips the same folders. So an exhibit's folder
  keeps at its top only the scripts that open in bpp (the exhibit, and its
  launchers or second board); what they load goes in `lib/` (geometry, rules,
  plain-Lua tests run with `lua` from there), data in `data/`, bpp tests in
  `tests/`, generated lettering in `slate/` or `parts/`, each with a
  `.nomenu`. The hall's shared `exhibit-table.lua` and `open-manual.lua` are
  in the hall's own `lib/`.
- **Hinge angles.** `getHingeAngle` is clockwise-positive about the hinge's
  axis, the opposite of a right-handed turn.
