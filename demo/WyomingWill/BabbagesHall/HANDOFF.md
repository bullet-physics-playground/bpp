# Handoff: Babbage's Hall

`HANDOFF.pdf` beside this file is a typeset copy of it.

Read this first in a new chat. It says how William likes to work, where
everything is, how to build and test, what has been learned, and what to do
next. The list of machines is `MACHINES.md`; the hall itself is described in
`README.md`. This file is updated whenever a chat ends.

## 1. What this is

- **Babbage's Hall** (`demo/WyomingWill/BabbagesHall/`), a Victorian
  engineering hall in the Bullet Physics Playground (bpp,
  **github.com/bullet-physics-playground/bpp**; William pushes to the branch
  **`test-harness`** (since 2026-11-11), which Jakob merges into `master`): cast iron,
  brass, a glass roof, holding **machines that compute**. A separate museum
  from William's Euler's Gallery (`../EulersGallery/`), built on its
  machinery (separate worlds, sandboxes, walking with Tab).
- **Every machine can be 3D printed and built.** Each exhibit's parts are
  OpenSCAD sources (the single source for the simulation and the prints), a
  `make-stls.sh` makes the STL files, and its README lists what to buy and
  how to assemble it. What is printed is what is simulated: no shortcuts in
  the parts that compute, and anything idealised is said on the placard and
  in FINDINGS.
- **The walk asks more of you as you go:** from what asks least (one idea,
  little mechanism) to what asks most, Babbage's Difference Engine at the
  far end. `MACHINES.md` has the order and why (re-ordered 2026-11-14:
  it was by interest alone).
- Built so far, in walking order: **the suanpan** (west 1, since
  2026-11-15), **the slide rule** (east 1, since 2026-11-16), **Napier's bones** (west 2, since 2026-11-16), **the combination lock** (east 2, since 2026-11-19), **the bead sort** (west 3, since 2026-11-22; its second way, the spaghetti sort, since 2026-11-24),
  **the Domino Half Adder** (east 3), **the slide adder** (west 4, since
  2026-11-25), **the linkages** (east 4, facing it, since 2026-11-26:
  Peaucellier's inverter; Tab: his straight line, a multiplier),
  **the linkages that write** (west 5, since 2026-11-28: an alphabet of
  one-crank linkages, a pen to each stroke; covered again since 2026-12-04,
  below), **the Differential** (east 5),
  **Schickard's calculating clock** (west 6, since 2026-12-14: six digits,
  the single-tooth carry through intermediate wheels, and the bell; Tab:
  taking away, 999,999 + 1), **the Pascaline** (east 6, facing it),
  **Amsler's planimeter** (west 7, since 2026-12-09: the pole outside four
  figures of 100 cm²; Tab: the pole inside, and the zero circle),
  **Thomson's integrator** (east 7, facing it, since 2026-12-13: a ball
  between a disc and a cylinder; multiplying, squares, a wave), **the
  Galton board** (west 8, since 2026-11-12), **the splitter board** (east
  8, facing it, since 2026-11-14), **Lehmer's number sieve** (west 9), and
  the **Digi-Comp II** (east 9: it counts, adds, multiplies,
  subtracts and divides, runs programs, and in AUTO runs a multiply by
  itself, or a division to OVERFLOW's halt; its weight and fly are parts:
  a cup of balls and a bought rotary damper; each program has only its
  parts on the board, and the operator's hand is shown).
  Covered bays wait for a buildable linkages that write (west 5), Kelvin's
  tide predictor (west 10), the Differential Analyser (east 10) and the
  Difference Engine (west 11); east 11 is spare (since 2026-12-14).
  (Since 2026-12-14 every exhibit stands in MACHINES.md's order again:
  the clock's bay put the planimeter and Thomson's integrator, which had
  stood out of order, facing each other before the Galton board.)
- William M. Spears (`williammspears@gmail.com`) owns the WyomingWill demos;
  Jakob (koppi) wrote bpp. Clocks are William's own separate collection.

## 2. How William likes to work

- **Deliver every change as a patch plus the git commands.** He applies
  patches in a checkout called `bpp-push`, pushes, then pulls in his
  installation checkout (which has `pull.ff only`; never apply patches
  there). Give the commands as below, and say if bpp must be rebuilt (only
  when C++ changed).

```
git pull
git am ~/Downloads/<name>.patch
git push
```

- **Every patch includes all its documents, PDFs too.** Every `.md` has a
  typeset `.pdf` beside it (`./make-pdfs.sh`, or `tools/md2pdf.py` for
  one); rebuild the PDF whenever its `.md` changes. Euler's Gallery and the
  Rec Room have README.pdfs made with `../ArtificialPhysics/tools/md2pdf.py`.
- **Build patches on `origin/test-harness`**, where he pushes (a clone
  fetches only `master`: `git fetch origin
  test-harness:refs/remotes/origin/test-harness`). To check something
  landed, look there, not on `master`.
- **Before sending a patch:** check it applies to the current
  `origin/test-harness` (fetch first; a patch built on one he hasn't
  applied fails, as the first `MACHINES.md` patch did); no trailing spaces (`git diff --check`);
  `tools/check-all.sh` passes (it runs only the lines the changes since
  `origin/test-harness` can reach, and says which and why: a change to bpp
  (`src/`), `demo/module/`, `lib/exhibit-table.lua`, `lib/open-manual.lua` or
  check-all itself runs every line; `hall.lua` or its meshes every line in
  the hall; a file in `exhibits/<Name>/` that exhibit's lines, alone and in
  the hall; documents and an exhibit's `study/`, `synthesis/`, `manual/`
  nothing. `DRY=1` lists the lines, `ALL=1` runs them all: William,
  2026-12-03); the visuals looked at (`tools/shots.sh`). A
  re-sent patch gets a new file name, so a stale download can't be applied.
- Commits are authored `William M. Spears <williammspears@gmail.com>`, with
  the trailers `Co-Authored-By: Claude <model> <noreply@anthropic.com>` and
  `Claude-Session: <the chat's session link>` (William, 2026-12-13), made
  with `git format-patch`. Stage only the files you changed.
- He looks at the exhibits in the GUI and reports what he sees with
  screenshots: take his reports seriously and reproduce them before
  answering, and measure when the pictures don't settle it.
- Plain explanations; measure before claiming; say what was and wasn't
  tested.
- **His bpp is built with Lua 5.2;** a cloud workspace's is usually 5.1.
  Write Lua that runs on both: no bare `setfenv`/`getfenv` (give
  `loadfile` its environment with `"t", _ENV` on 5.2, as the exhibits'
  table loaders do), no `goto`. `tools/check-lua52.sh` checks the one place
  this has bitten (the table loader) under a standalone `lua5.2`.

## 3. Where everything is

**Tidied (2026-12-04, William): each folder shows only what opens in bpp.** Every helper an exhibit loads went into a `lib/` with a `.nomenu`, data into `data/`, tests into `tests/`; `slate/`, `parts/` (Differential), `hall-meshes/` and `tools/` got a `.nomenu`. The hall's `exhibit-table.lua` and `open-manual.lua` are now `lib/`; so are the Suanpan's `plan.lua`, the slide rule's `rule.lua`, Napier's `bones.lua`, the lock's `lock.lua` (each with its `-test.lua`, run with `lua` from `lib/`), and the geometry of the Pascaline, the sieve, the Galton and splitter boards, the domino adder and the Digi-Comp. LinkagesWrite's three data files are in `data/` (`BU_FILE` still names just the file); the Galton board's `splitter-test.lua` is in `tests/`. Generated `.scad` files came out byte-identical, their headers unchanged, so nothing printed needs making again. The Demos menu now lists the hall, its exhibits, the splitter board, the spaghetti sort and LinkagesWrite's `built.lua` and launchers. Older entries below name files where they were then. README, "Notes for exhibit authors", has the rule.

**Moved (2026-12-04): the linkages that write's `synthesis/` and `study/` (and `make-alphabet.py`) are now their own repository, writing-machines (https://github.com/WyomingWill/writing-machines), with their history; below, `synthesis/...` and `study/...` mean its folders.** The exhibit stays here (`linkages-write.lua`, `built.lua`, the data files, `legend/`, `make-legend.py`, `make-slate.py`, FINDINGS, MANUAL); writing-machines' scripts write the data files into this checkout (`BPP_DIR=/path/to/bpp`). Its README.md sums up every experiment.

**Out of bpp (2026-12-04, William):** `linkages-write.lua`, the hall's west bay 5 (its linkages drawn flat, passing through one another: collisions were never part of it), with its `alphabet.lua`, `slate/`, `make-slate.py` and manual, and the one-crank linkages (`built-onecrank.lua`, `onecrank-built-data.lua`); all kept in writing-machines' `exhibit/`. Bay 5 is a covered bay (its EXHIBITS entry stays, so the bays after it keep their places); check-all lost its three lines. What remains: `built.lua` and its launchers `built-capitals.lua`, `built-cursive.lua`, `built-old.lua` (Tab: all at once, bent pens). Measured: the old linkages all at once, A, B, P, S, X have no clean version yet; every other letter has one.

| Path | What |
|---|---|
| `hall.lua` | The hall: architecture, the EXHIBITS list (walking order, placards, `floorY`), sandboxes, walking and camera flights, resting, the cost meter |
| `lib/exhibit-table.lua`, `lib/open-manual.lua` | The standard exhibit table (README "Exhibit standard"); opening an exhibit's manual |
| `MACHINES.md` | All 51 machines considered, in walking order (five tiers), scored for interest and complexity, with how each would go in bpp and be printed; the rope test |
| `README.md` | The hall: bays, keys, how it works, the cost meter, the exhibit standard, notes for exhibit authors |
| `HANDOFF.md` | This file |
| `make-pdfs.sh`, `tools/md2pdf.py` | The PDFs |
| `make-labels.py`, `make-lecterns.py`, `hall-meshes/` | The placards' lettering (Pillow, NumPy, DejaVu fonts); the lecterns' cards (PNG) |
| `tools/check-all.sh` | Every exhibit's tour, on its own and in the hall: the lines a change can reach (`DRY=1` lists them; `ALL=1` every line) |
| `tools/shots.sh`, `tools/keys.sh` | Screenshots on a virtual screen; with keys, hover, camera flights |
| `tools/check-lua52.sh` | The Lua 5.2 sandbox check |
| `tools/rope-test.lua` | The rope experiment (for the tide predictor) |
| `exhibits/NapiersBones/lib/bones-test.lua` | Napier's set (every four-digit number laid), and both ways (Napier's, Genaille's) against plain arithmetic (`lua bones-test.lua`, from its `lib/`) |
| `exhibits/SlideRule/lib/rule-test.lua` | The slide rule's plans against arithmetic, with the parts placed exactly and off by up to 0.2 mm (`lua rule-test.lua`, from its `lib/`) |
| `exhibits/CombinationLock/lib/lock-test.lua` | The lock's model against all 1,000,000 combinations: which the dialling rules set, the forbidden zone, the tolerance, the 27 that open a lock; the safecracker's method on 40 random locks (`lua lock-test.lua`, from its folder, 3.5 minutes) |
| `exhibits/DigiComp2/tests/toggle.lua`, `tests/switch.lua`, `tests/junction.lua` | One Digi-Comp flip-flop alone (with its foot, done hole and clear lane); one switch; the piece of board where the memory meets the accumulator |
| `exhibits/DigiComp2/MANUAL.md`, `manual/` | The Digi-Comp's illustrated manual; `manual/make-figures.sh` redraws its figures from the geometry (lua, python3, matplotlib). `tools/md2pdf.py` puts a `.md` file's images into its PDF |
| `exhibits/SlideAdder/manual/make-figures.py` | The slide adder's manual figures, from its sizes |
| writing-machines' `synthesis/make-alphabet.py` | The linkages that write's `alphabet.lua`, from `synthesis/alphabet.json` (`synthesis/final2.py`'s picks; `synthesis/README.md`) |
| `exhibits/LinkagesWrite/manual/make-figures.py` | Its manual's figures: a linkage's anatomy, the alphabet at each setting |
| writing-machines' `study/linksolve.py`, `mech-play.lua` | A planar solver that knows only bodies and pins (any mechanism, braced or not); and a bpp script that plays any mechanism exported by `export.py`, checking its pen(s) against Fourier terms or strokes (`study/STUDY.md`) |
| `exhibits/LinkagesWrite/built.lua` (its data by writing-machines' `synthesis/make-built*.py`) | The letters built as real parts, collisions marked and named; it starts with the linkages taking turns, one at a time, straight pens (`synthesis/stacking_turns.py`); Tab for the older all-at-once builds (`synthesis/stacking.py`, `stacking2.py`, `reshape.py`) |
| writing-machines' `synthesis/make-curbuilt.py`, `data/cursive-built-data.lua` | The cursive picks laid out for `built.lua` (`BU_FILE=cursive-built-data.lua`) |
| writing-machines' `synthesis/curfit.py`, `curjudge.py` | Cursive the alphabet of linkages' way: every piece of the cursive tree fitted with the families (`curfit/`), the two levels judged (`curjudge.md`, `fig-curjudge.png`, `curjudge-picks.json`) |
| `exhibits/LinkagesWrite/make-legend.py`, `legend/` | The alphabet's families: each one's name, colour and line (`legend/families.lua`, read by `built.lua`) and the legend's pictures |
| `exhibits/WritingCam/source/` | William's writing-cam code as he sent it (sources and data only; `New2D/V3` made the printed Daisy cam; `paper` moves the sheet) |
| writing-machines' `synthesis/onecrank_stack.py`, `make-onecrank-built.py` | The study's one-crank linkages built the same way; `BU_FILE=onecrank-built-data.lua BU_SET="X 1" bpp built.lua` to watch |
| writing-machines' `synthesis/cursive.py`, `cursive_search.py`, `cursive_pick.py` | Cursive the exhibit's way: the Hershey-script a-z, the tree of pieces and its search (`cur2.tar.xz`), the picks (`cursive.json`); `study/cursive-check.py` plays them in bpp, `study/figs_cursive.py` draws them |
| writing-machines' `synthesis/onecrank.py` | One crank, one linkage, several pens: the search (`study/onecrank-check.py` plays every letter's best in bpp) |
| `exhibits/Linkages/manual/make-figures.py` | The linkages' manual figures (the cell, the line, the multiplier's triangles), from their sizes |
| `exhibits/Planimeter/lib/planimeter-test.lua` | Amsler's theorem against the shoelace sum: the six figures and 400 random polygons, pole outside and inside (`lua planimeter-test.lua`, from its `lib/`) |
| `exhibits/Planimeter/manual/make-figures.py` | The planimeter's manual figures and its true-size sheets of figures (`sheet-*.pdf`), from `lib/planimeter.lua` (lua, matplotlib) |
| `exhibits/BallDisk/lib/ball-disk-test.lua` | Thomson's integrator's twelve problems: each exact answer against Simpson's sum, each y'(x) against a difference, the ball within its travel (`lua ball-disk-test.lua`, from its `lib/`) |
| `exhibits/BallDisk/manual/make-figures.py` | The integrator's manual figures, from its parts file and `lib/ball-disk.lua` (lua, matplotlib, openscad under xvfb-run) |
| `tools/keys-listed.py` (with `keys-listed.lua`) | Every exhibit's keys named in its help's first 3 lines (section 6, step 8), every exhibit and way, as in the hall; names: only those (from bpp's top folder) |
| `tools/text-sizes.py` (with `text-sizes.lua`) | The backboards' lettering against the hall's standard (section 6, step 8), every exhibit and way, from where Tab brings you; names: only those (from bpp's top folder) |
| `tests/37-friction-directions.lua` (bpp's) | `v:setSolverInfo("frictionDirections", 2)`, `("slipFriction", 0)`: a wheel that rolls while it slides, against Bullet's default |
| `exhibits/BeadSort/spaghetti-sort.lua` | The bead sort's second way (`BS_WAY=spaghetti`: `bead-sort.lua` hands over to it); `BS_TILT` tilts its palm, a test |
| `exhibits/<Name>/` | One folder per exhibit: its script, `parts/` (OpenSCAD), `make-stls.sh`, `README.md`/`.pdf`, `FINDINGS.md`/`.pdf` |

Related: `../EulersGallery/` (the gallery the hall's machinery came from;
its tables still follow its own sizes, see §7), `../RecRoom/` (games room:
the cost meter and suspending came from there), `demo/claude/digicomp.lua`
(an incomplete Digi-Comp II, a starting point), `module/scad/gearsv50.lua`
and the Differential's `parts/gearsv50.scad` (bevel gears).

## 4. Building, running, testing

```
git clone https://github.com/bullet-physics-playground/bpp ~/bpp && cd ~/bpp
apt-get update
apt-get install -y libbullet-dev libluabind-dev liblua5.1-0-dev liblua5.2-dev \
  libqglviewer-dev-qt5 libsdl2-mixer-dev libassimp-dev qtbase5-dev libglew-dev \
  xvfb xdotool imagemagick openscad lua5.2 povray
pip install --break-system-packages trimesh manifold3d markdown playwright Hershey-Fonts
mkdir -p build && cd build && qmake ../bpp.pro CONFIG+=release && make -j2 release
```

That gives `build/release/bpp` (a few minutes to ten). The tools find it
there, in `release/`, or on the path; or set `BPP`.

- **Headless:** from the top folder,
  `build/release/bpp -f demo/WyomingWill/BabbagesHall/hall.lua -n 600`.
  `HALL_START=pascaline` starts at an exhibit. The exhibits run on their own
  the same way, each with a tour that prints `RESULT <name> tour: PASS`.
- **GUI on a virtual screen:** `tools/shots.sh` (see its header);
  `LIBGL_ALWAYS_SOFTWARE=1`, so drawing is slow and the simulation runs
  slower than real time there. In the GUI, `print` goes to bpp's console
  pane, not the terminal: write to a file (the meter's `HALL_METER_FILE`,
  the flights' `HALL_FLY_LOG=file`) to read it.
- **Printed parts:** each exhibit's `make-stls.sh` (OpenSCAD 2021.01 here;
  William's is newer: avoid `assign()` and `polyhedron(triangles=)`). Check
  every STL is one watertight solid (trimesh), and that parts don't overlap
  at rest (manifold3d); OpenSCAD renders pictures under `xvfb-run`.
- **POV-Ray:** `build/release/bpp -f ... -n 2 -e` writes `export/<script>/`
  (untracked; delete it after); render with
  `povray +I<script>.pov +K2 +W800 +H450 +L<bpp folder>`.

## 5. What has been learned (bpp and Bullet)

- **OpenSCAD parts** are cached by the text asked for, not by the files'
  contents: put a checksum of every file the part includes into the text
  (each exhibit's `checksum()`). Set `collides` before `v:add`, the
  transform after. A body's origin must be its centre of mass.
- **`polyhedron()` faces go clockwise seen from outside.** OpenSCAD 2021's
  CGAL forgave the other way when it joined pieces; William's newer
  OpenSCAD (Manifold) doesn't, and such a part comes out inside out: drawn
  with dark slivers when bpp's shadows are off (the shader hides it), and
  a bad STL. Check a new polyhedron's signed volume (trimesh, or
  manifold3d on its points). Fixed 2026-11-04 in the Differential's
  gears and the sieve's cam ring.
- **Two bpp processes building the same new part at once** can collide in
  the mesh cache: run tests one at a time after a part changes.
- **Gears:** mesh-on-mesh (GImpact) bevel teeth jam; a compound of convex
  hulls (one per tooth plus the body, from the same SCAD source) meshes
  well (`exhibits/Differential/FINDINGS.md`).
- **Hinge angles** (`getHingeAngle`) are clockwise-positive as seen down the
  hinge's axis, the opposite of a right-handed turn. A hinge's motor speed
  counts the same way as its angle (measured on the Digi-Comp's wheel).
- **A pin's friction** can be had from a hinge's motor held at no speed with
  a small impulse a step (`enableAngularMotor(true, 0, torque * step)`); the
  Digi-Comp's rockers use it, from PLA on PLA at the boss.
- **Over-centre parts** (a rocker whose centre of mass is above its pin) rest
  in a very shallow dip: with no friction they bounced back out of it, with
  pin friction they stop wherever they're left. Give them weight high up (the
  Digi-Comp's rockers have a steel ball pressed in) and test both extremes.
- **Walls as boxes** run past their ends by half their thickness if made
  `length + thickness` long, so the joints are solid: check where such an
  end meets a moving part (the Digi-Comp's feeder wheel rubbed two), or
  narrows a channel (two jammed the Digi-Comp's clear lane). Mitre a lane's
  walls at its bends (`laneWalls` in the Digi-Comp's geometry).
- **A ball pushing a part out of its way** pushes it only until it can
  squeeze past, which may be nowhere near where the part should end up: to
  push it all the way, guide the ball (the Digi-Comp's clear lane narrows
  beside each foot).
- **Two ways into one place:** trace the ball that comes in first (its
  position every frame) before giving the other one a way in; a ball
  rolling down a wall must pass under the ends of the walls above it with
  room for the ball (the Digi-Comp's joining funnels, `FINDINGS.md`).
  Lanes on one level can't cross: their order is fixed by where they start
  and end, so plan a board in a drawing of every wall first.
- **A part with holes** (the Digi-Comp's upper plate) is a static body of
  boxes round the holes, drawn not by them (`transparency = 1`) but by the
  OpenSCAD part. `transparency` near 0.35 draws a see-through plate well.
- **Luabind objects** from `v:eachContact` can't be compared with `==`; look
  them up as table keys (`names[obj]`).
- **Small steps:** the exhibits take 2400 steps a simulated second, stepped
  by hand in `preSim` (`common.setTiming(STEP, 0, STEP)`); the teeth need
  it. Sleeping is off for moving parts (state 4), so each
  exhibit **rests** (stops stepping) once nothing moves; it changes nothing
  computed. **The domino adder is the exception (2026-12-13)**: 600 steps
  a second do for its dominoes (every gate as at 2400), standing dominoes
  sleep until struck (`forceActivationState(1)` and
  `setDeactivationTime`), and each frame steps the time the frame took (at
  most 1/12 s), so it runs near real time; see section 7. Measured there
  too: Bullet's threads don't help a falling chain (one island), and
  compound shapes change contacts enough to change results.
- **Springs** that matter are simulated as the printed part: the Pascaline's
  detent is a body on a hinge turned back by the leaf's stiffness from PLA
  (3EI/L), and its working range of thickness was found by sweeping it.
- **A part driven by a weight through a damper** moves slowly wherever only
  a small force drives it: the Digi-Comp's escapement, whose pin must creep
  off the anchor's second finger, took up to 1.8 s to let go with the damper
  where the torque-and-cap had taken half a second. Measure such waits
  with the real drag, at both ends of its tolerance.
- **An object's `pos` (and `trans`) is its drawing's**, which follows its
  body only after a step: read a body that has just been placed from the
  body (`getCenterOfMassPosition()`).
- **`getCenterOfMassTransform()` is the body's own transform**, not a copy
  (and `getCenterOfMassPosition()` its own vector): keep a pose by copying
  it (`btTransform(tr:getRotation(), btVector3(p.x, p.y, p.z))`). Kept as
  is, it moves with the body (the Digi-Comp's parts were "put back" where
  they had been sent). An object's `.trans` is a copy.
- **Taking parts away finds hidden jobs.** A wall drawn as one part's may
  do another's work (the Digi-Comp's clear lane steered done balls; a
  done lane's wall was its hole's backstop). Test each reduced machine,
  in AUTO too: in MANUAL a ball stopped in the wrong place often still
  counts as done.
- **Impulses applied in `preSim` before a step** (a cord's pull, a drag)
  change a held body's velocity for an instant, until the step's contacts
  take it back: read speeds for "is it moving?" before applying them (the
  Digi-Comp's hand thought the held wheel was turning, and never began).
- **Rope:** none built in; a rope of beads on ball joints works if the rope
  isn't far lighter than what hangs on it (`MACHINES.md`, "Rope").
- **Mouse:** scripts get `onHover` (after half a second still, no button
  down) but no clicks; keys override bpp's own one-letter keys.
- `btTransform` has no `getOrigin` in bpp's Lua; `.trans`, `:mult` and
  `getCenterOfMassTransform` are what there is.
- **Compounds:** a `btCompoundShape` in bpp's Lua takes only a few dozen
  children (each costs one of luabind's few dependency slots; past them bpp
  stops with an assertion in `object_rep.cpp`). Build big bodies as trees
  of small compounds, neighbours together (Lehmer's sieve's `tree()`), and
  don't add and remove children over and over: move them
  (`updateChildTransform`), as the sieve's pegs do.
- **Cylinders:** bpp's Lua has `btCylinderShapeX` and `btCylinderShapeZ`
  but no constructor for the upright `btCylinderShape`: stand a Z one up.
- **Convex pieces** from a 2D outline: `exhibits/LehmerSieve/parts/make-geometry.py`
  (shapely's constrained triangulation, merged while convex); check that the
  pieces' areas add up to the outline's. Corners inside an outline cost
  pieces; draw holes and inner arcs coarser for the contacts than for the
  print.
- **An OpenSCAD part made a body** must be set to collide before `v:add`
  (the exhibits' `part()` turns collisions off).
- `v:eachContact(fn)` calls `fn(a, b, x, y, z, nx, ny, nz, distance,
  impulse)` for every contact: the quickest way to find what jams.
- **Geneva drives** index well but their locking disc only bounds a star's
  turn (about a degree either way): a sprung detent per star puts it on its
  place, and the disc's relief must clear the star's lead and lag
  (`exhibits/LehmerSieve/FINDINGS.md`).
- `.gitignore` at the top ignores `*.scad`: the hall's own `.gitignore` has
  `!*.scad`, and STL files are not kept (each `make-stls.sh` makes them).

- **Balls in two dimensions jam** (the Galton board, `FINDINGS.md`): a
  hopper of balls between two plates, emptying through a neck, clogged at
  three balls wide and at five; a ball perched on a pin under the neck held
  up an arch or a zigzag column; taps (rocking the board) did not clear it.
  A neck wide enough flooded the pins, and the crowded balls spread far too
  wide. A slotted wheel metering one ball at a time is what worked.
- **A mechanism hands every ball on the same way,** and the result leans
  its way: the Galton board's one metering wheel made the first pin a switch
  (moving a chute 1.5 mm flipped the lean); a funnel and neck hid it, until
  the bounce was changed and the lean changed sides. William asked whether
  the setup was asymmetric: turning the wheel the other way swapped every
  lean. Two mirror-image wheels, geared, fixed it (the mean within about 0.3
  of 6 from a bounce of 0.3 to 0.55). If a result depends on a parameter
  that should only change its spread, look for an asymmetry; test by
  mirroring (`GB_LOG=3` shows how the balls leave the neck).
- **An invisible change is a different run.** Rewriting the Galton
  board's OpenSCAD sizes file (three empty lists added, nothing drawn
  differently) changed its tour's numbers (5.88/2.12 to 5.73/2.18); so
  does running it with an empty parts cache. The parts don't collide, but
  something about building them changes the order the solver meets the
  balls, and the board is chaotic. Neither run is wrong. Compare a change
  against the same cache, and keep a file's text unchanged when its
  meaning is. (bpp's commit 02f18d43, "Objects and constraints in the order
  added, not a QSet's", came in the same night and is probably the cause:
  a QSet's order follows memory addresses, which any new part moves. Not
  yet checked: rebuild and see whether the Galton tour's numbers change,
  and whether a cold cache still makes a difference.)
- **Check a document's length after a scripted edit.** A replace anchored
  on the wrong text cut this file from 616 lines to 330 in the
  mirror-wheels patch (2026-11-13): most of section 5's later lessons,
  all of section 6 and most of section 7 went, and nobody noticed for a
  day. Restored 2026-11-14 from the version before, the later edits merged
  back in (a three-way merge with the cut file as the base). `wc -l` and
  the list of headings before and after.
- **Fair is not independent** (the Galton board, `FINDINGS.md` section 6):
  each pin split the balls 50/50, yet the bins came out wider than the
  binomial. William guessed why: a ball leaving a pin carries a bias to the
  next. Recording each ball's path (`GB_PATHS`, `paths.py`) measured it: the
  same way again two times in three, the first pair 98%. A deader ball
  remembered more (damping would have been the wrong fix), and taller rows
  forgot but let balls jump pins; no setting tried beat the equilateral
  lattice. When a count is wrong but every single step looks fair, measure
  the correlations between steps.
- **A full container looks like a jam:** balls left at the slide's level
  were sitting on a heaped, full drawer, and knocking did nothing. Size a
  container for a heap, not for flat packing.
- **A smooth 60-degree wall is a ramp:** a ball at the edge of a pin
  lattice slid down it, squeezing past pins through gaps 0.5 mm too small
  (Bullet's soft contacts let it). Half pins standing out of the wall stop
  it. And a pin a little more than a ball's radius from a wall cradles a
  ball against it: leave it out and put a half pin on the wall.
- **Tall stacks of balls jitter** at 20 solver passes (5 to 6 cm/s at the
  bottom of 36 balls, the solver's, not a movement; 60 passes bring it to
  1): call such balls still below 8 cm/s rather than pay for more passes.
- **OpenSCAD outlines** that only touch a circle that is cut too (an outline
  run along a circle 1 mm inside it) leave slivers, and the extrusion "is not
  closed" (the walls of a whole tile went missing, silently, in an STL that
  was still watertight). Run such an outline well inside the circle, and
  check each tile's thickness, not only that it is watertight. Check the
  outlines for self-intersection when a size changes (a wider funnel's
  mouth went outside the walls it should meet).
- **`HALL_START`** lands on an exhibit's own view, not its first stop (the
  lectern); Shift+Tab from there goes to the previous exhibit. To see a first
  stop, start at the exhibit before and Tab (seen 2026-11-12 with the
  Pascaline and the Galton board alike).
- **A part that stands in for another must meet the ball as it does**
  (the splitter board's reflecting walls, `SPLITTERS.md`). A half tooth
  that was only a slope sent balls back to the wall three times in four:
  a ball dropping onto a 60-degree slope keeps its fall as speed, where
  one landing on a pin's round top loses it. Kept on its pin, with the
  neck's wall carried down so the ball lands on the pin's inner shoulder,
  it is fair. When a special part sits among ordinary ones, measure what
  balls do at the ordinary part *after* it.
- **A wall's piece can be a neck's wall too.** Leaving out the tooth at a
  reflecting wall's place in the rows no ball can reach yet took away the
  outer wall of the neck beside it, and every ball there went on to the
  wall. Build the special part only where it is needed; elsewhere keep
  the ordinary one.
- **A sizes file written from a table takes every number in it:** new
  options added as numbers to the splitter board's `G` went into
  `parts/splitter-geometry.scad`, which would have changed the default
  board's checksum, its parts and so its (chaotic) runs. Keep options that
  the default doesn't use in a sub-table (`G.refl`), and check with `git
  status` that a generated file is unchanged when its meaning is.
- **A board's other modes were drawn as the default** (found 2026-11-14):
  only the splitter board's default writes its sizes file, so `ruin` and
  `none` collided with their own walls but were drawn with the default's.
  `galton.lua` now hands such a board's sizes to OpenSCAD in the part's
  text, after the include (OpenSCAD's last assignment wins).
- **Don't edit files a background check is running.** check-all's
  splitter run, started before the reflecting walls, read the geometry
  half-edited (it passed, and rewrote the sizes file). Run check-all again
  on the finished code before sending.

- **A value C++ keeps remembers the Lua thread it was made on** (luabind):
  made in a coroutine, it was let go through a thread gone by then, and
  bpp crashed closing the script (`Object::preDestructor`). `luaHome()`
  (`src/luahome.h`) gives the value held from the main thread; every place
  that keeps a script's value uses it (an object's body and render
  function, sliders' callbacks, hover, keys).
- **Lua 5.1 can't yield across a C call**, `pcall` included (bpp runs 5.1,
  not LuaJIT). The hall's loads are coroutines, so while an exhibit loads
  its sandbox's `pcall` and `xpcall` run the call as a coroutine of their
  own and pass any wait on up; the sandbox's `dofile` and `require` were
  already plain Lua.
- **`bpp -n` never returns to Qt's event loop** (`main.cpp` calls
  `animate()` in a loop), so nothing there hears that a process has
  finished; and its frames cost nothing, so a fixed number of them would
  run out while parts built. There `openscadBuild` builds at once.
- **Waiting for a background command: look for what is on its command
  line.** A wait for `pgrep -f cold3`, a word that was only in the
  environment, returned at once, and a trace read mid-run looked like a
  crash; a second bpp then started on the same cache raced the first to
  rename the same parts (now harmless: a part another bpp finished counts).
- **bpp sizes its view to everything in the scene** (`computeBoundingBox`,
  every object, wherever it is drawn). The hall's first try at an
  exhibit's ways put the ways not shown a kilometre under the floor: the
  near limit of the view moved out past the exhibits and lecterns, which
  then weren't drawn at all (and the shadows went). Now they go 4 m down,
  and their objects onto a layer that isn't drawn (`Layer`,
  `setVisible(false)`, `o.layer`; nil puts one back), casting no shadows.
  Out of sight is not out of the scene.
- **OpenSCAD from a snap can't read `~/.cache`** (a snap may not open
  hidden folders in your home): "Can't open input file". Since
  74830071 bpp uses the OpenSCAD path set in its preferences, which it had
  been ignoring, so a snap set there weeks before failed the first time a
  new part was needed (2026-11-14, William's machine). Point the preference
  at a packaged OpenSCAD.
- **Set each part against the other as it stands** (the slide rule,
  2026-11-16). Its first plans put the cursor at the place a mark on the
  slide *would* be, from the plan's numbers: a slide left 10 mm short still
  read right. A person sets C's 1 under the hairline wherever it is, and the
  cursor to the mark wherever the slide is; done that way (`R.target`), an
  error in one part is carried into the reading. Wherever the script places
  a part relative to another, take the other's place from its body, not
  from the plan. A sweep that slows the operator down finds such things.
- **bpp's textures have no mipmaps** (linear filtering only): a texture far
  finer than the screen shimmers and drops lines. The slide rule's scales
  are 10 px a mm with no line under 1.5 px, and a close-up key (`M`) for
  reading.
- **Close up, in the hall, is 21 cm or more** (the slide rule's `M`,
  2026-11-16). bpp's near clipping plane follows the whole scene's size
  (QGLViewer: 0.005 × √3 × its radius): a camera 11 cm from a part, fine on
  its own, showed the table's underside in the 42 m hall. Stand farther
  off and narrow the view (`cam:setFieldOfView`; bpp leaves it at π/4, so
  put it back, on the key and in `v:onLeave`, which the hall calls as you
  walk on). And the hall's camera proxy turns `pos` and `look` into the
  bay but passes `setUpVector` through as it is: keep it (0, 1, 0).
- **bpp adds every body unable to sleep**, and Bullet's
  `setActivationState` won't undo that; `forceActivationState(1)` does
  (Napier's bones, 2026-11-16). Resting bodies there crept: Bullet's
  contact tolerances assume metres, and in centimetres a rod let go crept
  0.4 mm, the last one laid 2 mm in 15 s. A rod still for 2 s now sleeps
  (`setSleepingThresholds`), and the hand keeps the one it holds awake
  (`forceActivationState(4)`). Anything in the hall that should stay where
  it was put, at rest, can do the same.
- **A job that queues jobs must put them first**, not at the end of the
  queue (Napier's bones' `soon`): appended, they ran after the clearing
  the problem had already queued.
- **Scripts get hover, not clicks** (bpp gives `v:onHover`, no click
  hook; the Shortcuts pane is plain text, so no links). The manual opens on
  a key, `H` (and `F1`, which no exhibit uses: the Pascaline's `H` is its
  hundreds, the Digi-Comp II's its memory), through the system's opener (`open-manual.lua`: `xdg-open`,
  `open`, `start`; `MANUAL_OPENER` replaces it for testing). A click hook
  on objects would let the lectern itself be clicked: that is bpp's C++,
  for Jakob.
- **Size a container for its count's spread, not its expected count**: a
  tube holding 82 for an expected 75 overflows in about one run in six.
  And a test for "everything is still" must leave out what can't move on
  anyway (a tall stack in a tube jitters without moving).
- **A Lua tool under `demo/` needs a `.nomenu` beside it.** GitHub's CI
  runs every `.lua` under `demo/` in bpp ("smoke run of every demo"), and
  a plain-Lua helper (a manual's `manual/states.lua`, say) fails there. A
  folder holding an empty `.nomenu` is left out of the run and the Demos
  menu. check-all doesn't do this run; before pushing, run
  `python3 tests/harness.py --bpp build/release/bpp -k BabbagesHall smoke`
  from the top of the repository.
- **Don't edit `tools/check-all.sh` while it runs:** bash reads a script
  as it goes, so lines added above the one running shift what it reads
  next (it would re-run or garble a line). Stop it, or edit a copy.
- **Two touching cylinders give false normals** (the combination lock,
  2026-11-19). The wheels' pins rest touching after a push; Bullet's
  contacts between two parallel `btCylinderShapeZ` came out with normals
  such as (0.99, 0.15) where the pins' centre line was (−0.6, 0.8), and
  their friction dragged a resting wheel 9 numbers when the next one
  moved off. Where two such parts only meet in one plane, give each a
  sphere of its radius there: sphere on sphere is exact.
- **A flat face sliding over a compound of convex pieces** (the same lock)
  sometimes takes a piece's inner face for the contact's normal: a square
  fence over the cam's pieces was shoved sideways (normal −0.98, −0.19,
  far from any edge of the outline) at every pass, and the bolt crept back.
  Bullet's internal-edge problem; its fix (`btAdjustInternalEdgeContacts`)
  is for triangle meshes. A round part over the pieces didn't meet it.
- **A round part pressed on an edge turns what it rests on.** The lock's
  round fence, resting on the corner of a gate nearly under it, pushes
  along the line to its centre, and the sideways part of its spring's force
  turned the wheel the last bit, even at four times the wheel's drag: it
  opened 1.5 numbers below and 1.8 above, where the geometry says 1.14.
  When a follower must not move what it touches, measure the band, and
  say what the test expects in it.
- **Rest a follower on what drives it, not on what it reads** (the lock's
  first fence rested on the wheels: a passing gate let it drop into the
  set wheels' gates, and the moving gate's wall dragged them along). And a
  part that drops onto an edge strikes it: chamfer what lets it down, so it
  comes down at the driver's pace.
- **To check sound headless,** run with `SDL_AUDIODRIVER=dummy` (else
  there's no audio device, `loadSound` returns -1 and nothing plays) and
  `-e`: what plays, and bpp's synth tones, go into the export's `.wav`, on
  its timeline of 25 frames a second (frame 847 at 33.88 s). Export writes
  about 100 KB a frame, so keep the run short; for a longer listen, log
  the sounds and mix them.
- **Gentle forces find seams.** A seam between two convex pieces of a
  compound that a part slides over can catch it, even a round part: the
  lock's dial way (the hand's 30 N cm) never noticed, but the
  safecracker's feeling touch (then 0.8 N cm) stopped at every seam between the
  cam's pieces. Keep seams away from where a part slides with small forces:
  the cam's notch piece now takes in 25 degrees of rim.
- **"Starting on it" needs a grace, not an edge.** The dialling rules'
  "starting on the number doesn't count" was "less than 1 away": a hand
  stopping 0.02 short of 31 then counted 30 as 0.98 away and turned a whole
  extra turn, carrying a wheel off. Half a number either way is "on it".
- **A procedure of many steps is clearest as a coroutine** (the
  safecracker): it yields each thing for the hand to do and is resumed with
  what was found, so its code reads in the order a person does it. Keep
  its locals in a `do` block: Lua 5.1 allows 200 locals to a function, and
  a long exhibit's top level reaches that.
- **To edit `tools/check-all.sh` while it runs,** write the new version to
  another file and `mv` it over: bash goes on reading the old file (its
  inode), and the next run reads the new.
- **`v:eachContact` gives wrong handles in the hall for objects added
  while the exhibit loads** (the spaghetti sort, 2026-11-24).
  `Viewer::addObject` keeps a reference to index 2 of the Lua stack, but
  reads bpp's main Lua state, not the coroutine the hall loads an exhibit
  in, so it keeps whatever sits there (a slider's name, here) for every
  object added during the load; objects added later are right. On its
  own an exhibit never sees it. **Fixed the same day** in `src/viewer.cpp`
  (`addObjectLua` keeps the handle it was given; bpp must be rebuilt).
  The spaghetti sort still knows the palm by where it meets a rod (above
  the comb, where nothing else is), so it works on an older bpp too. Test
  anything that reads contacts in the hall too, not only on its own.
- **A rod on a flat foot rights itself** unless it leans past
  atan(radius / half its length): a "leaning rack" left short rods
  upright and off the comb, and a tall rod, free at the foot, leant 7
  degrees sideways. Hold a standing part at both ends, with clearances
  too small to let it pass that angle (the spaghetti sort's notches and
  comb), and it comes to rest upright.
- **A force that drives a part into a stop must be stopped by it** (the
  slide adder, 2026-11-25). The operator feels a 9 that won't take a carry
  because the stylus, pushed down on a band at its bottom, stops. At 300
  steps a second it squeezed past the peg instead (Bullet's contacts are
  soft, and a coarse step lets a ball sink further in), the operator felt
  nothing, and carries through nines went wrong. At 600 it held at five
  times the hand's force. Where a reading depends on something *not*
  moving, push harder than the machine ever will and check it holds.
- **Upright, a slider must hold its own weight**: the adder's bands are held
  by friction (a slider motor at no speed), and below a band's weight
  (11.8 kg cm/s^2) every band slid to the bottom. And a part that moves
  several at once needs their sum: the zeroing bar's 4 N couldn't lift six
  bands at friction 60, and the next sum began from leftovers.
- **Count the solids in every STL, and sweep every moving part's travel
  against the fixed ones.** The slide adder's channels along the top and
  the bottom cut the cover between two slots off on every side: one cover
  half came out as six solids (now five islands, each on studs from the
  rib behind it). And its ribs, run the full height, crossed the zeroing
  bar's path; an overlap check of the parts at rest missed it, one at each
  end of the bar's travel found it.
- **A hinge pins its two points together in all three directions**
  (`btHingeConstraint`), not just across its axis. Between bars in
  different planes, give the pin's point on one bar at the other bar's
  height (`pa.y + planeY(B) - planeY(A)`), or the pin pulls the bars
  toward one plane and they lean: Peaucellier's inverter read 16% off,
  then 0.04% (the linkages' `FINDINGS.md`).
- **A linkage wants stiff hinges and solver iterations** (the Walker
  Room's rule): one closed loop of six bars held at 10; the multiplier's
  long chain of sliders and hinges went wrong at 10 and was right at 20.
  The linkages run at 80. And a hand that reverses at once jerks a
  linkage: ramp a driving motor's speed (a third of a second took the
  straight line's pen from 0.07 mm off to 0.004).
- **Bullet's gear constraint ties speeds, not angles.** Cranks coupled
  1:1 by `btGearConstraint` kept within a degree while their loads were
  light, but one that pulled hard slipped 114 degrees in a turn. To keep
  shafts in step, as a belt or gears would, drive each by its hinge motor
  to the master's angle (its speed plus a gain on the angle it lags).
- **A synthesized linkage needs margin from toggle.** At the synthesizer's
  default (a twentieth of a crank) the search used near-dead-centre
  positions, and in bpp a dyad snapped to its other assembly; at 0.6 of a
  crank the pens held their computed curves to a tenth of a millimetre.
- **A linkage's constant is a difference of squares** (OA² − PA² = 100):
  0.02 mm on a 150 mm bar moved Peaucellier's answer 0.06%. Work out the
  lengths to the answer's precision, not the bar's.
- **Rebuilding in a build folder that has a `release/bpp`** can go wrong:
  the precompiled header has the program's name (`PRECOMPILED_HEADER` in
  `bpp.pro`), and when it must be remade gcc can take the binary for the
  header. Remove `release/bpp` and `release/bpp.gch` before `make` after
  header changes.
- **A Lua file under `demo/` that needs an argument must stop quietly
  without it** (2026-12-03): the CI's smoke run opens every `.lua` there
  with no environment, and `study/hoecken-play.lua` (no `HP_FILE`) failed
  it; it now prints how to use it and returns. Run the smoke run (above)
  before pushing; check-all doesn't do it.
- **A wheel that rolls one way while it slides the other** (the
  planimeter, 2026-12-09; its FINDINGS): Bullet gives a slipping contact
  one friction row, along its slip, and stopping the slip along that
  mixed line it lets a light wheel take up the heavy slide: the wheel is
  flung round (a printed wheel read 42 cm² wrong in 100). Anisotropic
  friction (`setAnisotropicFriction(btVector3(0, 1, 1), 1)`, the axle the
  body's x) takes the slide out of the friction, but the wheel then lags
  (1 to 4%). What works: that, and two friction rows fixed on the contact,
  `v:setSolverInfo("frictionDirections", 2)` and `("slipFriction", 0)`
  (new in bpp, 2026-12-09: rebuild), for the world it is in. Then within
  0.04 cm² in 100, whatever the wheel's inertia or friction. The
  integrators to come (Kelvin's, the Differential Analyser) will need it.
- **Bullet's sphere-on-box contact pushes a hair off the sphere's centre**
  and turns a free sphere (a frictionless wheel on a box spun up by
  itself); sphere on a `Plane` is exact. And **a hinge on a moving arm
  leaks turning into a light wheel** on it (0.05 turns round the square,
  frictionless); a `btGeneric6DofSpring2Constraint` free about the axle
  only leaks none.
- **A local declared below a callback is a global inside it.** The
  planimeter's `M` set the camera once and never followed (2026-12-09):
  `postSim`, written above `local close`, read a global `close`, always
  nil. Declare a callback's state above it (`local close, closeView =
  false, nil`, then `function closeView() ... end` below assigns the
  local), and test a following view by its picture over several seconds:
  an arm swinging under a still camera looks like following.
- **Measure a rolling part against how far it was carried**, not only
  against the answer: "carried across 5.00 cm, rolled 9.26" told at once
  that the planimeter's theorem was right and its wheel was not.
- **A hinge under an off-centre load can go unstable** (Thomson's
  integrator, 2026-12-13): a 230 g disc on `btHingeConstraint`, a 67 g
  ball resting 3 cm off its axis, spun up about a level axis 2.5 times
  every five steps and flipped over, still or turning. A
  `btGeneric6DofSpring2Constraint` free about one axis held it. Make the
  free axis the joint's z (or x): Spring2 works in X-Y-Z angles, and a
  free turn about its y meets the ±90° limit. For an upright shaft, turn
  both frames by 90° about x (`btQuaternion(btVector3(1, 0, 0), pi / 2)`).
- **`btCompoundShape` needs its argument** in bpp's Lua
  (`btCompoundShape(true)`): with none, "No matching overload". A
  compound of one child keeps a body's own frame level when its shape must
  stand turned (an upright cylinder from a Z one).
- **A body steered by its speed alone sits behind under load** (the
  integrator's carriage: 0.15 mm, three answers out of four wrong). Where
  the hand holds a part, put it where the hand has it each step
  (`setCenterOfMassTransform`) and give it the hand's speed.
- **Measure the machine against the path and the answer against the hand,
  separately** (the integrator's FINDINGS section 5): the reading against
  the integral along the ball's actual path is the machine; against the
  exact answer it is the hand too. Mixed, 0.02 mm of the hand looked like
  the machine reading 0.07 turns wrong.
- **bpp's `Sphere(r, mass)` takes a radius.**
- **Bodies must be let sleep.** bpp's D key (and the toolbar's button by
  the restart arrow; a yellow dot at the top right while it's on) lets
  resting bodies sleep, or not. bpp keeps the choice from one run to the
  next, in the window only: a headless run (`-f`) always lets them sleep.
  Off, every body is added with DISABLE_DEACTIVATION, and every resting
  contact is worked out again on every step: the Digi-Comp II, resting on
  hundreds of contacts, 40 steps a frame, took 2.5 s a frame on William's
  computer (2026-12-15), against 16 to 28 ms with it on; Lehmer's sieve
  crawled too, and with them the whole window, menus included. Found from
  `BPP_FRAME_TIMING=500` (bpp's own: the time all in "animation step") and
  gdb's stacks (all in Bullet's GJK and EPA, inside compound shapes), and
  from its being fast headless on the same computer. Probably switched
  off by a D at one of the hall's views, where the hall didn't hold it
  back. Now it does, and the hall tries a body as it starts and says in
  the console if bodies can't sleep (a script can't switch it). Ruled out
  on the way: the sounds (the Digi-Comp from before them was as slow);
  Bullet built with threads (`CONFIG+=bundled_bullet`,
  `scripts/bullet-threads.sh`: as fast as the system's, 29 s against 35 s
  for 1500 frames of the Digi-Comp, here, threads not asked for); Lua's
  memory (steady, 14 to 18 MB).
- **bpp starts every sound on a frame, 1/60 s apart.** A cascade of
  clicks, several a frame (dominoes falling, balls on pins), is then a
  60 Hz buzz, not a patter: William heard the recordings of the domino
  adder's cascades as a tone, "from almost anywhere". The recordings now
  lay each sound down somewhere within its frame (`tools/make-ambient.py`);
  live, at the exhibit, they are still on the frames.
- **bpp can't stop a sound once it plays**, and `playSound` returns no
  channel to change its volume: anything continuous (a machine's
  recording) comes in pieces of a few seconds, overlapping by
  their fades, so F4 or walking away is heard within a piece.
- **In the window, `print` goes to bpp's console pane, not standard
  output** (`tools/shots.sh` logs only standard error): a log meant for a
  screenshot run writes `io.stderr`. And headless there is no drawing, so
  `postDraw` never runs (the hall's sounds are driven from it: test them
  through `tools/shots.sh`, with `SDL_AUDIODRIVER=dummy` and
  `HALL_SOUND_LOG=1`).
- **A part made with `collides = false` takes its body out of the
  collisions** (Schickard's clock, 2026-12-14: the single tooth swept
  through the pins and the tour read no carries). Give a body's visual
  part `collides` true (the Pascaline's `part(call, solid)`).
- **A long chain of contacts multiplies everything** (Schickard's
  999,999 + 1): each stage's play, over-push and speed. Six meshes of
  colliding teeth, each free in 7 degrees of play, passed or failed on a
  few degrees. For a 1:1 mesh, `btGearConstraint` (it ties speeds: ratio
  1 turns them opposite ways about parallel axes) plus a stiff spring
  between the two angles (2e5 per radian, a damper of 200, at 2400 steps)
  holds them exactly. Under the chain's force a thin contact (2 mm pins)
  creeps through if pushed slowly; pushed fast, the far stages fly on.
- **`tools/shots.sh` with a wrapper script:** put the wrapper in the
  exhibit's folder and `dofile` the exhibit by its file name: bpp runs a
  script from its own folder, and an exhibit's DIR loop looks there.
## 6. How to make an exhibit

1. Pick it from `MACHINES.md`; it goes in its place in the list's walking
   order, which moves the bays after it along one (`hall.lua` EXHIBITS;
   README table; the READMEs' bay numbers and the PDF subtitles in
   `make-pdfs.sh`).
2. Prototype the mechanism in a scratch script first and measure it.
3. `exhibits/<Name>/`: the script runs on its own and in the hall
   (find its folder with the `DIR` loop the others use; `hallPath` for
   OpenSCAD's full path), uses `exhibit-table.lua` (the machine's footprint),
   the start hold, resting, a tour that prints `RESULT ... PASS/FAIL`,
   sliders, keys, help text and hover text.
4. `parts/*.scad` as the single source of geometry (or, as the Pascaline,
   a Lua geometry file that writes the SCAD); `make-stls.sh` with each part
   turned to print; check the STLs and overlaps.
5. Sweep friction and speed, record it in `FINDINGS.md`; `README.md` with
   the parts table, what to buy, assembly; both PDFs; a `make-pdfs.sh` line.
   **A manual**, `MANUAL.md` and its PDF (William, 2026-11-17: one per
   machine): how to work the machine, step by step, with worked examples
   and pictures drawn from the same code as the simulation and the printed
   parts (`manual/make-figures.py`), common mistakes, the exhibit's keys, a
   short "making one" pointing to the README. The slide rule's is the
   model for a simple machine, the Digi-Comp II's for a big one. Register
   `H` and `F1` to open it when the exhibit runs on its own (`if not
   hallPath`, `open-manual.lua`; only `F1` where the exhibit uses `H`
   itself, as the Pascaline and the Digi-Comp II do); in the hall the
   hall's `H` and `F1` do it.
6. In the hall: its EXHIBITS entry (`floorY = -100`), placard lettering
   (`make-labels.py`; a new key needs its line in `labels.lua` first), the
   lectern card (`make-lecterns.py`; more than a card's worth of text goes
   on pages, a list of cards, turned by PgDn), `tools/check-all.sh` (add it
   there: its folder's name first, `alone` or `hall`, so a change in the
   folder runs its lines; a file it loads from outside its folder joins
   check-all's shared list), screenshots. An exhibit that can be built more than one way
   (by environment variables, as the splitter board's `SB_WALLS`) can show
   them all: its EXHIBITS entry's `modes`, each a stop Tab steps through
   (`]` and `[` pass them by), each with a label of its own.
7. **Make it show its working in the 3D view from the start**, not only in
   the console and tooltips: William watches in the GUI. Lehmer's sieve
   first showed nothing of N, x or the answer, and its probe's depth was
   hidden; it got a board of number drums (the exhibit's, said so) and a
   printed depth scale. When a machine runs on by itself, pause between
   steps so each reading can be seen (the sieve's "through" drum was
   cleared in the frame it was set). Say what the machine computes and
   what the script does for the operator (the sieve only says "maybe";
   the square test is Lua's).
8. **The backboard's lettering: the hall's standard** (William,
   2026-12-09: "the size looks about the same across all of the exhibits,
   when one tabs to the closest view"). From where Tab brings you (the
   exhibit's own camera), a backboard's **numbers stand 4.0 to 5.0% of
   the view's height** (40 to 50 px in a 1000-px view) and its **labels
   and its line of what is happening 2.5 to 3.2%** (25 to 32 px): a band,
   not a minimum, so the exhibits look alike. `tools/text-sizes.py`
   measures it (the height of the ink in each picture, through the
   exhibit's camera; from bpp's top folder, an exhibit's name to measure
   only it); lettering on the machines themselves is listed, not judged.
   How the planimeter met it: few words (short labels; the line of what
   is happening in two short lines), digit pictures as narrow as the
   digits (80 x 140 px), the board **square to the camera's line of
   sight** (its normal back along the look direction: every row then at
   the same depth, the same size; facing the camera's position instead,
   the rows differed by a third), and where it is nearest the camera
   without hiding the machine (beside the drawing board, on an easel), the
   camera centred on both. Then one scale for the whole board, measured.
   **But the machine comes first** (William, 2026-12-14: the Galton
   board's sign "dominates the actual machine, which should be larger"):
   bring the camera in so the machine fills the view, and stand the sign
   beside it, nearer, rather than behind it (Thomson's integrator), or
   shrink it: the Galton and splitter boards' signs are two thirds of the
   standard, by William's choice (`tools/text-sizes.py` SHARE measures
   them against two thirds).
   **The hall's colours: every sign a slate** (William, 2026-12-16:
   "the cards should be consistent", "I don't like the outline of the
   cards", "we should have a rule for the colors of the digits that is
   used throughout the hall"). A sign's face is slate, `#22282a`
   (34, 40, 42), flat: no cards, no windows, nothing outlined behind a
   figure; a frame or stand of wood, `#6b4a2b`. On it:

   | colour | | for |
   |---|---|---|
   | chalk | (236, 232, 214) `#ece8d6` | every number; the line of what is happening |
   | dim chalk | (208, 204, 186) `#d0ccba` | labels: what a number is |
   | green | (150, 214, 150) `#96d696`; lit, `#3ccf4e` | yes: open, passes, unlocked, correct |
   | red | (236, 140, 120) `#ec8c78`; lit, `#ff5544` | no: shut, pegged, fails, blocked |
   | gold | (240, 200, 90) `#f0c85a` | the answer: the one number to look at |
   | blue | (126, 200, 240) `#7ec8f0` | a reading taken off the machine, kept apart (the lock's dial); seldom |

   A colour says something, or it isn't used: a number is chalk unless it
   is a yes, a no or the answer. The slates' pictures (`make-slate.py`)
   take the first values; a sign modelled in OpenSCAD and lit as an
   object (Lehmer's sieve's, the Galton and splitter boards') takes the
   "lit" green and red, deeper, or the light washes them out. Figures
   that change turn over as they change, the figure alone (a flap's
   quarter turn), with nothing behind it. Lettering on paper (the
   planimeter's and the linkages' drawings) is ink, not chalk, and keeps
   its own dark red; so does lettering on a machine itself, which is the
   machine's (the slide adder's subtraction figures, red on its cover, as
   on the real ones).
   **An exhibit's keys at the top of its help** (William, 2026-12-14):
   the pane shows the hall's line, then the exhibit's help; its first
   lines are all a small pane shows, so every key the exhibit takes is
   named there, in a `KEYS:` line (two at most) under its title, the
   fuller list further down if wanted. `tools/keys-listed.py` checks
   every exhibit and way (the help's first 3 lines; H and F1 are the
   hall's).
   **Its sounds** (William, 2026-12-15: clicks and clacks; "we can
   pretend other people are there", and the machines nearby heard
   softly): from the physics, never the script's timetable, through
   `lib/sounds.lua` (takes of each sound, a loudness from the impact, a
   cap per frame, `SOUND_LOG=1` logs them). Then record each way's tour
   for the hall's "machines nearby": `python3 tools/make-ambient.py
   <exhibit.lua> <card> <frames> ENV=...` (from the hall's folder) writes
   `sounds/ambient-<card>-NN.wav`, which the hall finds by itself.
   Shared sounds are in the hall's `sounds/` (`tools/make-hall-sounds.py`).
   **Words stay up long enough to read** (William, 2026-12-11: "an
   established number of seconds between changes to the static text";
   numbers are another matter, "seeing them change is important"): a line
   of words, once up, stays at least 3 seconds (`lib/sign-words.lua`,
   HOLD; by the clock as you watch, v:getTime(), not simulated time or
   frames, which a heavy simulation shows few of); a newer
   one waits, and of several only the latest is shown. Numbers change at
   once. The second, dimmer line is (208, 204, 186) on the slate, not the
   (150, 150, 140) it was, which was hard to read.
   **A close view, when the exhibit's own view is too far for its sign**
   (William, 2026-12-11, the Digi-Comp II: "yet another tab to zoom in
   more ... and show the board on the left"). The exhibit sets
   `EXHIBIT_CLOSE = { pos, look, name }` (its own coordinates); in the hall
   one more Tab after stepping in goes there (`g.closeView`, `atClose` in
   `hall.lua`; the pane says "Tab: <name>"), Shift+Tab comes back to the
   exhibit's view; on its own a key does it (the Digi-Comp's `V`).
   `text-sizes.py` then measures from the close view. The Digi-Comp's sign
   was laid out again for it: its numbers one size (10), its words another
   (6.5 to 7), rows packed (12 units high, drawn 2.5 times: `SIGN_SIZE`,
   a global as the main chunk is at Lua's 200 locals), the camera looking
   along the sign's normal from in front of it and to its right, so the
   rows are level and the machine runs away to the right. Its table is
   wider, to hold the sign (`TABLE.build(BW + SIGN_SIZE.SPAN, ...)`).
   Measured: numbers 43, words 27 to 31.
   **A narrower view, when coming nearer won't do** (William, 2026-12-12,
   the slide adder: "the top and bottom words on the machine are too
   small"). In the hall bpp draws nothing nearer the camera than 0.0035 of
   the scene's radius, about 21 cm; a camera 22 cm from the slide adder's
   cover lost its hand and the top of the cover. So an exhibit can set
   `EXHIBIT_FOV` (radians; bpp's is pi/4): the hall eases to it on the
   flight to the exhibit's own view and back to pi/4 on the way to any
   other (`setFov`, `moveCam`'s fov), and `text-sizes.lua` measures with it.
   On its own the exhibit sets it itself, not in the hall (`hallPath`).
   Anything that should look as it did moves ZOOM times as far from the
   camera along the view, as wide and high: the slide adder's slate. Its
   cover's words are larger too, in the room the cover has: 26 px, the
   column names 20, the band's digits 25.

## 7. Where things stand and what's next

**Tidied (2026-12-04, William): each folder shows only what opens in bpp.** Every helper an exhibit loads went into a `lib/` with a `.nomenu`, data into `data/`, tests into `tests/`; `slate/`, `parts/` (Differential), `hall-meshes/` and `tools/` got a `.nomenu`. The hall's `exhibit-table.lua` and `open-manual.lua` are now `lib/`; so are the Suanpan's `plan.lua`, the slide rule's `rule.lua`, Napier's `bones.lua`, the lock's `lock.lua` (each with its `-test.lua`, run with `lua` from `lib/`), and the geometry of the Pascaline, the sieve, the Galton and splitter boards, the domino adder and the Digi-Comp. LinkagesWrite's three data files are in `data/` (`BU_FILE` still names just the file); the Galton board's `splitter-test.lua` is in `tests/`. Generated `.scad` files came out byte-identical, their headers unchanged, so nothing printed needs making again. The Demos menu now lists the hall, its exhibits, the splitter board, the spaghetti sort and LinkagesWrite's `built.lua` and launchers. Older entries below name files where they were then. README, "Notes for exhibit authors", has the rule.

**Moved (2026-12-04): the linkages that write's `synthesis/` and `study/` (and `make-alphabet.py`) are now their own repository, writing-machines (https://github.com/WyomingWill/writing-machines), with their history; below, `synthesis/...` and `study/...` mean its folders.** The exhibit stays here (`linkages-write.lua`, `built.lua`, the data files, `legend/`, `make-legend.py`, `make-slate.py`, FINDINGS, MANUAL); writing-machines' scripts write the data files into this checkout (`BPP_DIR=/path/to/bpp`). Its README.md sums up every experiment.

**Out of bpp (2026-12-04, William):** `linkages-write.lua`, the hall's west bay 5 (its linkages drawn flat, passing through one another: collisions were never part of it), with its `alphabet.lua`, `slate/`, `make-slate.py` and manual, and the one-crank linkages (`built-onecrank.lua`, `onecrank-built-data.lua`); all kept in writing-machines' `exhibit/`. Bay 5 is a covered bay (its EXHIBITS entry stays, so the bays after it keep their places); check-all lost its three lines. What remains: `built.lua` and its launchers `built-capitals.lua`, `built-cursive.lua`, `built-old.lua` (Tab: all at once, bent pens). Measured: the old linkages all at once, A, B, P, S, X have no clean version yet; every other letter has one.

**Done (2026-12-16/17), and what is open.** Done: the dominoes at half
their loudness (heard from the lock, the next bay along); every sign a
slate, and the hall's colours for figures (section 6, step 8): Lehmer's
sieve's board (no cards; two columns, values right-aligned; the
remainders a table under the wheels' numbers; "of 4" and the times sign
as large as the digits and shown with them; the verdict "a square" or
"not a square"), and the Galton and splitter boards' sign; gambler's
ruin judged at 0.1% (galton.lua, CHI01); the Digi-Comp II's F, a camera
that follows the hand, and the hand that escorts each ball across the
top level until it goes down a hole; its program runner taking the next
step as soon as the ball is through (with CLEAR on, once all is still).
Fixed (2026-12-17): two dark triangles on the Digi-Comp II's
see-through upper plate, with shadows off. Without the scene shader the
fixed-function pipeline lit the plate's underside from the wrong side,
dark, and the two sides were blended in the order of the triangles, so
on some graphics cards whole triangles of the underside showed over the
top (on Mesa's the underside won everywhere: the plate was just darker
than with shadows on). bpp now lights the back of a see-through mesh as
its front when the shader is off (`Mesh::renderInLocalFrame()`,
`glSceneShaderBound()` in shadowmap.h), as the shader does: the plate
is the same colour with shadows on and off.
**Open:** (1) Done (2026-12-17): every exhibit on show has its sounds,
and every way a recording for the hall, its own or its exhibit's
(LinkagesWrite, as asked, has none). Heard by William (2026-12-17):
the linkages' and the slide rule's are bad: the sounds made from noise
(`make-sounds.py` grains) don't sound like the thing. So he recorded a
library with his phone (`sounds/recorded/`, 2026-12-18: 18 recordings,
each starting with him saying what it is; a glass marble for a steel
ball; some very soft, some with stray noises), and
`tools/cut-recordings.py` cuts pieces from them: "texture" (a sound that
goes on while a part moves, cut into pieces of one length and loudness
to play overlapping) and "hits" (each knock from its onset till it dies
away). It keeps a band, takes out the room's hiss, skips the spoken
name (`--after`) and leaves out pieces with a knock in them. Use them in
place of the made sounds: the linkages and the slide rule first (his
word; both done, 2026-12-18), then the integrator (done 2026-12-18: Glass_Ball_Rolling_on_Metal),
the planimeter (done 2026-12-18: the linkages' creaks), the Differential
(Rotating_Plastic_Gears), the lock (done 2026-12-18: Combination_Lock_Turning,
Metal_Hitting_Metal2) and the clicks borrowed from the hall
(Wood_Hitting_Wood, Wood_Hitting_Metal, Glass_Hitting_Glass; and
New_Tick_Tock, done 2026-12-18: the hall's tick and tock). Then
(2026-12-21) five more recordings, quieter, no name spoken, each in
place of what it names: Quiet_Slide for both the slide rule's sounds
(then New_Slider, 2026-12-22; then none: William removed the slide
rule's sounds, not happy with any),
Quiet_Pencil for the planimeter (in place of the creaks) and the
linkages' pen, Turning_thing for the integrator, Quiet_Gears for the
Differential's ticks (better than Rotating_Plastic_Gears, his word) and
abacus for the suanpan's clacks (both in place of the hall's plastic
click). A recording that sounds throughout has no quiet stretch to
measure the room by: cut it with a low `--above` (2, 3). (2) At
an exhibit, sounds still start on the frames: a cascade (the dominoes,
the Galton board's balls) may buzz up close (the recordings don't);
copies of each click with short silences before them would fix it.
(3) The Galton and splitter boards' loudness, by ear. (4) Napier's
cylinders for Schickard's clock. (5) Lehmer's sieve is heavy: about
60 ms a frame alone, sleeping on.

**Done (2026-12-15): sound in the hall** (William: clicks and clacks in
every exhibit, a murmur of visitors, the machines nearby heard softly).
`lib/hall-sounds.lua`: the exhibit you're at plays its own sounds live
(the sandbox's `playSound` passes only the active exhibit's, at the
hall's volume); the machines within 6 m (the bays beside you along the
nave; it was 9 m and louder, and one was heard almost anywhere) play
their tours' recordings,
softer with distance (to the 1.5 power), duller (`tools/make-ambient.py`
runs a way's tour headless with SOUND_LOG=1 and lays its sounds down,
low-passed, with a little echo and six seconds' quiet after, in 3 s
pieces), and wait while bpp is paused (no step for half a second). The
Galton board and the splitter board aren't heard from nearby (`UNHEARD`;
William, 2026-12-19: at the Digi-Comp the splitter's rain of balls was
only static that came and went), only when you're at them. A
murmur of visitors everywhere, synthesized, was tried and taken out
(William, 2026-12-15: "far too loud", and it went on while bpp was
paused); a quiet gallery's recording may come back, softer, and paused
with the rest. F4 all sound off and on;
the "Hall: sound" slider (`HALL_SOUND`). `lib/sounds.lua` for the
exhibits. Shared sounds in `sounds/`: brass clicks, and a clock's
tick and tock (from the Clocks' recording; since 2026-12-18 from
William's, `sounds/recorded/New_Tick_Tock`, cut by
`tools/make-hall-sounds.py`: its clearest tick and tock, at the old ones'
loudness. Schickard's, the Pascaline's, the sieve's and the Digi-Comp's
recordings for the hall were made again with them). The first exhibit with sounds:
Schickard's clock (a tick as each detent drops, as loud as it falls; a
brass click as a single tooth catches a pin; the bell). The plan, in
order: the Pascaline (done: a tick as each detent drops in, a clack as
a sautoir lands; 2026-12-15), the domino adder (done: it already clicked;
now through `lib/sounds.lua`, and its tour recorded), the Galton
and splitter boards (done: every ball's jump in velocity, five a frame;
a way with no recording of its own borrows its exhibit's, its card less
the last "-part"), the Digi-Comp II (done: its balls' hits, the
rockers landing, the anchor's tick and tock; its main chunk is at Lua's
200 locals at the program board, so its sound setup comes after that),
the suanpan (done: a bead coming to rest clacks; the finger eases beads
in, no sudden stop to hear), Thomson's integrator (done 2026-12-17:
nothing in it clicks, so the ball rolling on the disc, a soft whirr made
by `make-sounds.py`, grains of 0.18 s every 0.12 s while the ball turns,
at the speed and loudness of its turning; kept quiet, its recording's
RMS 0.003, as the clicking machines'; 2026-12-18, William: it had a
beat, and should be quieter: these sounds only say that something moves
smoothly. In its place, his marble rolling on metal, the real ones being
brass and steel, smoothed, pieces of 0.5 s about every 0.32 s, unevenly,
as soft as the linkages'), the bead and spaghetti sorts
(done 2026-12-17: a bead that slid down its rod clacks as it stops, one
clack a column, measured along the rod, since the frame's turning
carries the beads; a rod dropped in clacks as it lands, the palm taps
the tallest as it meets it), the combination lock (done 2026-12-17: its
clicks through `lib/sounds.lua`, so they are recorded; both ways now
tick as a pin picks up a wheel and clunk as the fence drops into the
gates, its half-millimetre dips over one gate not heard; 2026-12-18,
from William's recordings: the dial's rustle while it turns, a real
lock's tick at each pickup, a dull metal knock for the fence), the
Differential (done 2026-12-17: a soft tick each time a spider turns a
tooth on its pin, from its spin against the carrier), Lehmer's sieve
(done 2026-12-17: the detents' noses snapping into their gaps tick,
the probe landing on a wheel clacks, right through onto the bell rings
it, a bell of its own; its sound in one table, SND, to keep the main
chunk's locals few), the linkages (done 2026-12-17: the carriages'
hiss on their rods and the pen's scratch, grains made by
`make-sounds.py`; 2026-12-18, from William's recordings in their place:
the joints creaking, 11 creaks of their own lengths played one after
another while the linkage moves, and a pencil on paper for the pen;
then turned to a quarter as loud, his word: these sounds only say that
something moves smoothly),
Napier's bones (done 2026-12-17: a rod let go of clacks as it comes to
rest against its neighbour and the ledge, or in the tray), the
planimeter (done 2026-12-17: the tracer's scratch and the wheel's roll,
grains made by `make-sounds.py`; 2026-12-18, "seems synthetic": in their
place the linkages' soft creaks, from the tracer's speed, as soft as the
linkages'), the slide
adder (done 2026-12-17: the stylus stopping ticks, a band or the
zeroing bar stopping clacks), and the slide rule (done 2026-12-17: the
slide's and the cursor's hiss in their grooves; 2026-12-18, cut from
William's recordings of a real slide rule, in place of the made ones:
a smooth high hiss, pieces of 0.30 s played about every 0.2 s while a
part moves); the
covered bays with their machines.

**Done (2026-12-14): a way starts again when you Tab back to it.**
William: switching to another way of an exhibit and back should start it
again, "you have to watch all the way through", so a tour's part can be
seen again by Shift+Tab, Tab. `restartWay` in hall.lua: arriving by Tab
or Shift+Tab from another way of the same exhibit, at a way that had
started, takes out everything it put in its world (objects, and now its
constraints, which the sandbox keeps as it keeps objects), and runs its
script again in a new sandbox (`makeEnv`: fresh globals and modules), its
sliders, keys, help, view and random numbers as at first. Its parts are
in bpp's cache, so it loads at once (if not, it finishes loading with the
others). Walking to another exhibit and back still carries on where it
was. Checked headless with HALL_KEYS (Tab away and back: the tour runs
again and passes) at Schickard's clock, the suanpan, the combination lock,
the splitter board and the planimeter. Schickard's clock also has Y (the
tour's last part again, on its own) and N (its next part).

**Done (2026-12-14): Schickard's calculating clock** (MACHINES.md 13,
west 6, facing the Pascaline; William's choice: "the adder first").
`exhibits/Schickard/`. Six digits, each a wheel of ten teeth with a dial;
on its axle, in a carry plane of its own (in front of the wheel for even
digits, behind for odd), the single tooth, a blade 41.1 mm long. As a
digit goes from 9 to 0 it pushes the ten pins of the intermediate wheel
below and to its left a tenth of a turn; the intermediate's teeth turn the
next digit on by one (or back: the borrow). Ball-nosed PLA leaf detents;
past the last digit, the bell's lever (the bell rings at 30 degrees). The
slate shows IT READS, THE HAND (+n on which wheel) and PUSH, the hand's
torque at most (7 N cm a step, 30 to 40 a carry, 857 for 999,999 + 1).
Three ways (`SK_WAY`; Tab): adding, taking away (from 1,000), 999,999 + 1
and back. Keys `,` `.` (choose a dial), 1 to 9, `-` `+`, T, R, Z, M
(close up from in front and below on the works). The carry took most of
a day: the mesh's teeth locked, the tooth carried twice or jammed (as
Schickard warned), the window had to clear the whole numbers by 0.2, and
the meshes' play made a six-digit carry pass or fail on a few degrees;
each intermediate wheel is now held to its next digit by a gear
constraint and a stiff spring (its teeth drawn, not collided), the carry
itself by contact (FINDINGS has the history, and what was tried and
dropped: a Geneva lock, a cam-shaped tooth, detents on the
intermediates). The tooth works from 4.09 to 4.13 cm (4.11), the hand from
0.15 to 0.3 turns a second. The hall grew a row: Schickard west 6, the
Pascaline east 6, the planimeter and integrator at 7, Galton and splitter
at 8, Lehmer and the Digi-Comp at 9, the covered tide predictor and
Analyser at 10, the Difference Engine west 11, east 11 spare (README,
MACHINES.md, the moved exhibits' bay numbers and PDF subtitles). Napier's
cylinders, the clock's multiplying part, are the next patch.

**Done (2026-12-14): William's walk, the second part.** Five patches:
(1) **Thomson's integrator larger**: the camera in close and the slate
beside the machine (it stood behind it, and the machine was small); the
dial 60 mm across with its tenths 9 mm high on its rim, upright where they
pass a new index at the front (they were 5 mm, edge-on); the disc's
numbers 9 mm, the scale's 7 mm (the even ones). The dial's stand is a new
part (`dial-index.stl`); the cylinder 120 g. Tours within 0.001 of
before. (2) **The Galton and splitter boards' signs two thirds** of the
standard, the camera nearer (`galton.lua` SIGN_SMALL, CAM_NEAR; the
splitter's 0.88, its hopper in view): the boards fill the view's height.
(3) **The linkages: pins and pens drawn** (a steel shank and brass head at
every joint; a pen standing in the straight line's Q and Kempe's S), and
**larger scales** (the inverter's 30 mm deep, 8 mm numbers; the
multiplier's 9 to 11 mm, the crowded ones every other unit); the board 20
mm wider on the right for the product's scale. (4) **The Pascaline**: its
frame three quarters clear (a third before), and `M`, close up from above
into the works. (5) **Every exhibit's keys under its title**
(`tools/keys-listed.py`: all 30 ways named none of their keys in their
first lines; the planimeter's were at the end). Not yet seen by William.

**Done (2026-12-13): Thomson's ball-and-disk integrator** (MACHINES.md 21,
west 8, William's choice of the two next). `exhibits/BallDisk/`. A printed
disc, 16 cm, on an upright shaft (its turns are x, a hundred marks a turn
against an index); a 1 inch steel ball resting on it in a cage on a
carriage along a radius (y, on a scale, −6 to 6 cm); a printed cylinder,
2 cm across, lying on the ball along the same radius, its shaft in slotted
posts so its weight holds the ball down; the cylinder turns y / a times a
turn (a = 1 cm), so its dial reads the integral of y dx. Three ways (Tab;
`BD_WAY`): multiplying (the ball held still: 3 × 4, −2.5 × 2, 5.5 × 1.5,
1.2 × 5), squares (y = 2x reads x²; the fourth through the centre, 0), a
wave (y = 5 sin(πx/2): half a wave 6.37, a whole one 0, the cosine's
quarter and three quarters, ±3.18). Keys 1 to 4, Return, M (close up on
the ball, the cylinder and its dial), T, H. The slate stands beside the
machine, on its right (until 2026-12-14 behind it, on posts, which made
the machine small in the view): DISC x, BALL y, READS, SHOULD, under a
line of what is happening (48 / 31 / 31, measured).
The physics took little: the planimeter's two fixed friction directions
carried over whole, and the ball meets the disc and the cylinder (cylinder
shapes) exactly. The trouble was the disc's hinge (section 5): a
Spring2 joint. The tours judge the reading against the integral along the
ball's actual path (the machine: within 0.002 turns as built, under 0.005
in every setting of the sweep) and against the exact answer (the hand
too: within 0.014); moved along the radius, the ball rolls on the disc and
slides along the cylinder at 2v (measured; FINDINGS section 6). It stands
after the splitter board, so the Galton and splitter boards still face
each other; Lehmer's sieve moved to east 8, the Digi-Comp II to west 9,
the covered bays to east 9, west 10 and east 10 (README, MACHINES.md,
make-pdfs.sh, the moved exhibits' READMEs). Printed: disc (marks engraved,
outside the ball's track), pillar, index, cylinder, dial, two cylinder
posts, two rail posts, carriage (top down), knob, pointer, scale; STLs one
watertight solid each, no overlaps at rest with the carriage at either
end or the middle. Not yet seen by William. Fixed on the way (a patch of its own):
`lib/slate-sign.lua` parked its unused glyphs at y = −60, which in the hall
is above the floor (−100): one showed on the floor under the integrator's
table, seen from its lectern. Now −200, under the floor, as the older
slates' `HIDE`; the Differential's, the Pascaline's and the domino adder's
slates use the same library.

**Done (2026-12-09): Amsler's planimeter** (MACHINES.md 19, east 6, in its
covered bay, facing the Pascaline). `exhibits/Planimeter/`. A pole arm and
a tracer arm, 20 cm each, on a pole (a weight with a needle) and a steel
ball; a wheel and its drum on an axle along the tracer arm, 15 cm from the
elbow (5 cm short of the tracer point), its rim 5 cm round: one turn,
100 cm². The hand (a body moved at
the tracing speed, slowing at corners) leads the tracer round four figures
of 100 cm² each (square, circle, triangle, trefoil: keys 1 to 4, each one
turn); Tab: the pole inside, a circle of 28 cm and the zero circle
(628.3 cm² added; round the zero circle the wheel only slides). `M`: close
up on the wheel and the tracer point, following them. The slate: the wheel at the start, now,
100 cm² times the turns between, the figure's area. The tours read within
0.04 cm² (outside) and 0.12 (inside) of the path actually traced; every
sweep passes (hand 2 to 8 cm/s, friction 0.2 to 1, 1200 to 4800 steps, 20
to 80 passes). The wheel took most of the work (FINDINGS §2-5; lessons in
section 5): it rolls by friction on a plane, on a 6-DoF axle, with
anisotropic friction and two fixed friction directions, which **needed a
change to bpp** (`src/viewerworlds.cpp`: `setSolverInfo`'s
`frictionDirections` and `slipFriction`; `tests/37-friction-directions.lua`):
**bpp must be rebuilt**, or the exhibit says so and its tour fails (0.4 to
5.5 cm² low). Printed: the pole, the arms, the knob, the wheel (STLs
checked, one watertight solid each); the figures as true-size PDFs
(`manual/sheet-*.pdf`); README has calibrating a printed wheel. Not yet
seen by William. (Fixed the same evening: `M` didn't follow the wheel, in
the hall or on its own; William saw it. Section 5 has why. Then, at his
asking, the wheel moved from 4 cm to 15 cm from the elbow, so that `M`
shows the wheel and the tracer point together: with the pole outside its
place along the arm changes nothing; the zero circle is now 14.14 cm,
628.3 cm². `M` looks from the carriage's side, from nearly overhead when
that side faces the slate. Then, at his asking: the slate on an easel
beside the drawing board, to the hall's new standard for lettering
(section 6, step 8), and a red pin standing out of the wheel, to see it
turn: what looked like turning while the wheel only slid was the knurl's
facets catching the light as the camera followed.)

**The backboards' lettering, measured against the standard (2026-12-09,
`tools/text-sizes.py`; px in a 1000-px view, numbers / labels / the line
of what is happening).** The planimeter meets it (43 / 29 / 29; inside
42 / 28 / 29), and the slide adder (42-44 / 30-31 / 30; its slate taller,
165 mm, its labels and lines of what is happening shorter, 2026-12-09),
and the suanpan (41-46 / 29-32 / rule 30, place 28; its labels ABACUS,
ADDING, TAKING AWAY, MULTIPLYING beside their digits, 2026-12-09),
and the slide rule (42 / 26-32 / 30; its slate 14.5 cm high, was 12, the
estimate on a row of its own, 2026-12-09), and Napier's bones (41 /
27 / 26; its slate 50 x 20 cm, was 34 x 15, leaning back 25 degrees so
that its rows read alike from the camera, which looks a little higher;
a row too long for it closes up, 2026-12-09). The glyph rows (Napier's,
the slide rule's) are empty when the probe looks, and their glyphs wait
behind the slate, so the tool measures them there: to measure a row, show
some glyphs in it for the run (a line after the slate is made), then take
it out.
The combination lock meets it too (42 / 26 / 28; its state 27, its word drawn a little larger after; was 12-21
/ 9-15 / 19-24; 2026-12-10): its slate 51 x 22 cm, was 34 x 15, leaning
back 35 degrees and turned 14 toward the camera, which stands 1.2 times
further back and aims a little higher (the slate and the lock, both, at
that size, didn't fit the view); the dial's reading beside the
combination, the lock's state above it, the gates on a row of their own
under a line saying what they are; the long steps shortened. The probe
(tools/text-sizes.py) now skips glyphs waiting out of sight (more than
three tiles at one place) and decimal points (a dot, not a letter's
height). **A trap found on the way:** the exhibits name their cached
parts with a checksum of the parts file that reads one byte in seven, so
an edit that keeps the file's length can be missed and the old part
reused (the lock's slate, 470 to 510 mm wide). Every exhibit's now reads
every byte (the lock's first, then the other thirteen, 2026-12-10).
The bead sort and the spaghetti sort meet it (40-43 / 26-28 / 30, both;
were 12-24 / 11 / 16 and 7-25 / 11-12 / 17; 2026-12-10): their slate 31 x
19.5 cm from 18.5 cm up, was 30 x 17 from 16; the labels and steps
shortened; the spaghetti's camera a little further and higher. The small
digits on the machines (beside the bead frame's rows, under the spaghetti's
slots, at its rods' ends) are mark-* pictures now, judged as the machines'
lettering (the probe's "mark" family), not the slate's.
The linkages meet it, all four ways (41-44 / 25-29 / 28-29; were 15-23 /
8-13 / 17-23; 2026-12-10): their slate 42 x 18.5 cm, was 22 x 12, its foot
3 cm up, was 7, leaning back 30 degrees; the labels shortened, the steps
rewritten short; each way's lettering scaled for its camera (K in
linkages.lua), and the cameras aimed 3 cm higher, the inverter's, the
line's and Kempe's 1.3 times further back, the multiplier's 1.08. The
straight line's label on the board is paper-the-line.png (the machine's,
not the slate's). Every backboard in the hall now meets the standard.
Boards lettered in their parts (OpenSCAD text, not pictures), which the
probe measures as "3d-number" and "3d-word" from what the exhibit lists in
TEXT3D (tools/text-sizes.lua says how): the Galton board's sign and the
splitter board's (42-45 / 27-29; were about 8 / 7; 2026-12-10): sized from
two numbers (digits 36 mm, labels 24, the splitter's 1.14 times, its
camera further), the sign about 47 x 29 cm, was 20 x 15; number cards in
its windows, turned over like flaps, in place of drums (drums for digits
that size would be 17 cm across, and a row's would run into the next's);
the cards 2.5 mm proud of the face (level with it, they speckled). Lehmer's sieve's board (46-48 / 30-31; was about 13; 2026-12-10):
cards as the Galton sign's; 35.5 x 24 cm, was 25 x 18, on two props,
leaning back 22 degrees and turned 5 away from the machine (from the
camera, its rows then read within 2% of each other), 5 cm further from
the machine; five rows, the labels laid out from their widths as
OpenSCAD draws them. The domino adder's five signs (29-30; were 6-13;
2026-12-10): each its own size, 2.2 to 5 times (CARRY and SUM, at the back,
2.4 m off, the biggest), each leaning back to face the camera, their
letters a part of their own, dark on the brass (the same colour, they
didn't show); printed at those sizes (make-stls.sh).
The Differential has a slate (2026-12-11, William: "signs for the
differential and the pascaline, showing essentially what is shown in the
console"): left of the machine, A, B, what the ring reads and A + B, live,
under a line of what is happening (48 / 28 / 30); square to the camera's
look (leaning back 26 degrees, not turned: turned to face the camera's
place, its rows sloped), the camera 7 cm left and a fifth further back.
lib/slate-sign.lua (new) makes such a slate: board, frame, posts, picture
tiles, glyph rows, held words. The Pascaline has one too, behind the machine:
what it reads, and what the hand is adding to which wheel, live, under a
line of what is happening (42 / 28 / 29); its camera aimed 3 cm higher. Their own wheels' numbers are machine lettering, not judged. The Digi-Comp II's sign is read
from a close view of its own (`V`, or the hall's next Tab: section 6,
2026-12-11); the program board keeps its reading view (`B`).

**William's walk through the hall (2026-12-11 to 12-13).** He is going
through the exhibits one by one; seen and settled so far: the suanpan
("looks great"), the slide rule (its slate's words: "rough estimate", not
"an estimate the point"; step 4's line mended), the safecracker (what its
single digit is, answered; its 0-100 axis now the size of the slate's
words), the bead sort and spaghetti sort (a black view when moving the
camera stepped in, once; gone on reloading the hall, not reproduced), the
Differential and the Pascaline (their slates, above), the Digi-Comp II
(its close view), the slide adder (seen half as close again through
`EXHIBIT_FOV`, its cover's words larger: "looks great") and the domino
adder (below). Fixed on the way: **the slide rule's side of the hall was
dimmer**: bpp's fill light (`light1`) stayed where the first bay put it;
`bayLight` in `hall.lua` now moves every light with w not 0 with the bay,
so every exhibit is lit alike. **An unused glyph** waited behind its slate
and could show at its edges; slates now park them under the floor (the
lock, the slide rule, Napier's bones: `HIDE`). Ask him which exhibit is
next on his walk.

**The domino adder, reworked (2026-12-12 and 13, William watching each
step).** `exhibits/DominoAdder/`; FINDINGS has the numbers.
- **Tell-tales** (the two 0/1 tiles at the back) were hard to read lying
  down: each now falls from a hinged plinth (`PLINTH` 3 cm,
  `btHingeConstraint`, the plinth's front flush with the hinge, or its lip
  held the tile at 87 degrees) and ends leaning, its 1 toward you; a
  printed plinth (`parts/domino-adder.scad`, `plinth.stl`).
- **A slate** at the table's right (`lib/slate-sign.lua`, the table 62 cm
  wider): what is running ("GO: the waves run"), the sum, the answer and
  "in binary" (that label only once there is an answer), then "next sum:
  3 s", counting down in a colour of its own by the clock (NEXT_S 3; the
  larger of wall time and frames/60, so a headless run counts too). No
  pause after a sum.
- **The answer the moment the last tell-tale falls**: done when no
  standing domino (lean under 60 degrees) or tell (under 100) turns faster
  than 1.5 rad/s for 0.05 s (`waveOn`); RUN_S 6.5 at most. Resting by
  speeds (0.3 cm/s) waited seconds after the waves had ended.
- **Speed.** William: the waves were far slower than real dominoes (the
  second about 45 s). Now about real time on his Ryzen 7 3700X with turbo
  on and his other jobs paused (0.85 to 1.01 of real time while waves
  run; about half that with turbo off and the jobs running). How:
  standing dominoes **sleep** (`forceActivationState(1)`,
  `setDeactivationTime`; `DA_SLEEP=0` turns it off; GO's domino is woken);
  **each frame steps as much simulated time as the frame took** (at least
  1/60 s, at most **1/12 s**: at 1/4 it ran in bursts, William saw them;
  `DA_PACE=0` for headless tests, which step 1/60 a frame); **219
  dominoes, not 268** (`lib/domino-layout.lua`: tighter turns and
  margins, shorter carry lines; `DA_LAYOUT=old` the old one; the board
  about 0.95 x 1.5 m, 28 tiles with pockets, not 39); **600 steps a
  second, not 2400** (the `steps` parameter, `DA_STEPS`); `DA_WALLS=off`
  drops the walls' collisions, quicker still. `F` prints the speed:
  frames a second, ms a frame, the physics' share, and simulated seconds
  per real second.
- **Sound**: each domino clicks as it strikes the next, and a tell as it
  lands (`sounds/click-1.wav`, `click-2.wav`, cut from a freesound
  recording William gave, by `sounds/make-sounds.py`; at most 4 a frame;
  `DA_SOUND=0` silences).
- Tried and dropped (FINDINGS): compound shapes for the walls (the physics
  changed: 2 of 16 jittered layouts failed; luabind allows 40 children at
  most); spacing that widens along a line (waves died at the step from 2.6
  to 4 cm; graded, it saved little); bigger dominoes (physics is the same
  at any scale for the same steps per fall: `demo/basic`'s dominoes are
  quick because they step coarsely and run as a time-lapse); Bullet's
  threads (`bundled_bullet` with `setThreads`: slower, 16.3 s against 11.5,
  as a falling chain is one island).
- Checks: `tests/junctions.lua` (`STEPS=600`) gives every gate the same as
  at 1200 and 2400; 18 jittered tours pass at 600, 10 with the walls off.
  Headless tour: 11.7 s at 1200 steps, 8.4 at 600, 4.8 with the walls off.
  check-all runs it alone (2400 frames) and in the hall (3100), both with
  `DA_PACE=0`. `manual/make-figures.py` now reads the answers from the
  tells. Keys: T, A, B, G, R, Z, H, F.
- Open: whether 600 steps and the speed hold on William's machine with
  his jobs running; `DA_WALLS=off` as the default if he wants it quicker.
A note for the lines of what is happening: the tool measures a line
from the top of its tallest letter to the foot of its lowest (y, p, g), so
mixed-case lines read a little smaller than capitals measured the same. And make each picture tile a sheet,
`Cube(w, h, 0.0005, 0)`: at 0.01 thick its top edge, lit from above, showed
from the hall's camera as faint dashes along the top of each row (William
saw them on the suanpan; the planimeter, slide adder and suanpan are thin
now, 2026-12-09, the slide rule, Napier's bones, the lock, the bead sorts and the linkages: all of them). Next, by
MACHINES.md's order or the covered bays: the
tide predictor (east 9, its rope of beads), the integraph (20), or Kelvin's
harmonic analyser (35), which is Thomson's integrators (built 2026-12-13)
led along a curve together, William to choose. **He chose the tide
predictor (2026-12-18), west 10, all ten constituents, as Kelvin's.**
Begun with its riskiest part, the summing cord
(`exhibits/TidePredictor/tests/cord-test.lua`, `FINDINGS.md`): beads on
ball joints over and under pulleys driven by sines; the pen follows twice
their sum to about 1.3% of its swing with ten pulleys, at about 6.4 times
real time (beads 0.3 cm, 100 passes, 2400 steps a second). Bullet's
threads won't help: the cord makes it one island. His choices (asked
again: the first form recorded the machine before he had chosen):
Boston's constants (NOAA 8443970: M2 N2 S2 K1 O1 L2 NU2 K2 P1 2N2), gear
trains with meshing teeth (as the Differential's: one train measured
first, whether its teeth hold the ratio and what they cost), each pulley
on its crank as Kelvin's. Then one gear train
(`tests/gear-train-test.lua`, `tests/gear-ratios.c`): the drive turns
once in 12 hours (S2), each constituent two pairs of gears from it, 17 to
60 teeth, the worst a week 0.05 degrees off; spur teeth as compounds of
convex hulls, involutes worked out in Lua. M2's train under the cord's
load holds its ratio, lagging a steady 0.76 degree (1.6 minutes of its
tide) and wobbling 0.12, with 0.2 mm of backlash; with 0.1 mm, or a
14-tooth pinion (it would need undercutting), it jams. A compound holds
at most about 50 children in bpp's Lua (luabind asserts), and takes a
child's bounds as it is added: teeth in groups of 16, each filled first.
Then the whole drive (`tests/drive-test.lua`, `lib/gears.lua`,
`lib/constituents.lua`): a main shaft along the machine, turned once in
12 hours, and at each of ten columns 8 cm apart a pair of the
Differential's mitre gears (copied, `parts/mitre-hulls.lua`) turning the
column's shaft; S2's crank on it, the others up their column through two
pairs of spur gears. Every crank keeps its constituent's speed under the
cord's reversing pull (lag at most 0.19 degree, wobble 0.03 to 1.2 RMS,
none slips a tooth), at 6.5 s of computing a second: with the cord,
about 13 times slower than real time here. Two things it needed: the
main shaft's true inertia across its length (with only its mitres' own,
it wobbled on its hinge and the end columns slipped teeth), and another
train for N2 (its 59/55 pair jams as a second stage, not found why).
Then the cranks, pulleys and cord (`tests/machine-test.lua`,
`lib/machine.lua`, FINDINGS "The cranks, pulleys and cord"): with all
ten, the pen follows the pulleys to 1.5 cm RMS (3.8 at worst) on its
11 cm either way with Kelvin's pulleys on the cranks (their runs lean,
short here), 0.8 (1.9) with slotted yokes, as the later machines; at 16 s
of computing a second. Two things it needed: M2 laid out nearest the pen
(at the far end, its pull stretched the cord there by a fifth: errors of
5 to 7 cm), and the beads held in the pulleys' plane. William
(2026-12-18) chose the slotted yokes and the cord calculated, a tight
string from the pulleys (FINDINGS "The calculated cord"): now the
defaults; the pen follows the pulleys to 0.04 cm, the tide to 0.16 cm RMS
(the drive's play), at 1200 steps a second, about 5 s of computing a
second. Then set to a date and drawing on paper (`lib/astro.lua`,
`tests/noaa-test.lua`, `tests/paper-test.lua`, FINDINGS "Set to a date"):
for 1 to 3 January 2027 the pen draws the ten's sum to 1.9 cm of sea RMS
and NOAA's tide to 5.4 (the ten alone: 5.7; highs and lows about 10
minutes late, the lows shallow: M4 left out). Next: the exhibit script
(the cord drawn from `MC.stringPoints()`, the frame, the paper's hours and
days, the tour), README, slate, the hall entry (west bay 10), sounds,
check-all lines.

M4 and M6 added (William, 2026-12-18: M6, not M4, is what put the highs
and lows 10 minutes late at Boston), and the season's level (SA, SSA)
set by the cord's fixed end: the pen draws NOAA's tide to 3.8 cm RMS,
its highs and lows to 4 minutes and 2.9 cm (FINDINGS "Twelve cranks").

**2026-12-18: the exhibit runs** (`tide-predictor.lua`, alone and in the
hall, west bay 10, `floorY` -100 now): the machine against an iron plate
on the standard table, the cord drawn from `MC.stringPoints()` in 1 cm
links, the paper's hour ticks, midnight lines and mean sea level, a slate
right of the paper (the tide hour, the pen's sea, the sum, NOAA's) and a
close view on it (`V`; `EXHIBIT_CLOSE`, the hall's second Tab), where its
lettering meets the standard (numbers 4.4 to 4.6%, words 2.6 to 2.8%).
The tour: set, three days, checked against NOAA (`RESULT tide predictor
tour: PASS`: 3.4 cm RMS, highs and lows 6 minutes and 2.9 cm); then Space
turns the hand on. check-all lines, the lectern card (two pages), its
README, its sound (a soft brass click for each tooth of the main shaft's
mitres, quiet, from its turns) and the hall's recording of it. Still to
do then: its printed parts, a manual, hover text on the gears.

**2026-12-19:** the hand's crank (shown; the motor drives), a blue cord,
hover text on the shafts (patch 0029). Then its printed parts, on an open
frame (William's choice of three): `parts/tide-predictor.scad` from the
numbers the exhibit writes (`TP_EXPORT=1`, `lib/export.lua`,
`parts/geometry.scad`), `make-stls.sh` (90 files and the checks: all
empty), and the exhibit drawn with the same parts (FINDINGS "The printed
parts"). The cord's plane moved 1.5 cm forward for the frames. Then:
no joint markers (0031); it comes to rest when the hand stops (0032: a
brake on the stopped shaft; rest by distance, FINDINGS "Resting"); its
manual (`MANUAL.md`, figures from the parts, `lib/astro.lua` and a
tour's log). Then the paper's drive (0034): a drum at the paper's right
end on an upright rod, turned by crossed helical gears off the main
shaft carried on to it (FINDINGS "The paper's drive"). Still to do:
William's sounds (he is recording them); everything else in the
standard is done.

**Begun (2026-12-19): the Differential Analyser** (MACHINES.md 43, east
10). William's choices: the Analyser before the Difference
Engine; y'' = -y first; Bush's capstan torque amplifier, not follower
motors. (For the Engine, when its turn comes, he picked 3 orders of
difference and 4 digits.) `exhibits/DifferentialAnalyser/`: `lib/capstan.lua`: a
friction band as beads on a turning drum, and the amplifier, two drums
turning opposite ways. One band meets the capstan's law at 4800 steps a
second (22.9 for 23.1) and nearly at 2400 under light loads, once each
bead keeps its lane (`setLinearFactor`, `setAngularFactor`: loose, they
thrash sideways and the gain is lost). The amplifier's gain is about 16.
`tests/loop-test.lua`: two of Thomson's integrators and two amplifiers
draw the sine and cosine; the radius, 4 cm, grows 0.14 a wave, which is
eight times the distance the balls lag (Bush's frontlash units cured the
same fault). About 5 s of computing a second, 2.8 with one turn of band.
1200 steps fails. **2026-12-20:** William chose one turn of band, and the
growth shown first with a frontlash unit as a second way (Tab). The whole
machine (`lib/machine.lua`, `tests/machine-test.lua`): two cross shafts
and seven pairs of meshing mitres (the tide predictor's, copied), lead
screws both at the right so that the drives nest, a pen at two crossed
bars drawing y against y'. The circle grows 0.136 cm a wave, again eight
times the lag; 4.6 s of computing a second. The mitres jam under a light
torque at their exact places: back each off 0.2 mm. **The exhibit is on
show** (2026-12-20, `differential-analyser.lua`): gears and screw threads
drawn by OpenSCAD, the frame by cubes; the pen on paper with the exact
circle in red; the slate; a tour of two waves (PASS alone and in the
hall); a lectern card of two pages; its recording for the next bays. Draw
a body's pictures with `DA.draw` (a Cylinder added as the body itself is
drawn along its z: the discs first stood upright). **Motors** (William
asked how it is driven; Bush's was by motors): one for the discs, one
under each amplifier, its drums turned by an open and a crossed belt.
**The frontlash unit**, the second way (Tab; `DA_WAY=frontlash`): an arm
dragged between stops, geared 8 to 1 to the nut; a lead of 0.022 cm closes
the circle (3.986, 3.987 cm after one wave and two), 0.05 shrinks it (the
"lead" slider). William is getting a new gear sound, in place of the
brass click a tooth. Next, agreed: a swing that dies away, y'' = -y - k y',
with a differential, a third way; then the printed parts and the manual
(there is none yet, so H finds nothing of its own).
**2026-12-22, William's choices:** the frontlash units folded into the
first way, with a key (F, on every way; y'' = -y's tour runs a wave
without, then with); and the machine joined for other equations, each a
way (Tab): y'' = y (one cross shaft uncrossed), y'' = -4y (both screws 2
cm a turn), y'' = -g (a ball clamped), y' = -y (an integrator feeding
itself). `lib/machine.lua` builds its gear bed from a plan,
`lib/equations.lua` holds each way's plan and exact answer. Where a way
runs out of disc it stops by itself, and Space runs it back (it retraces
its line). All five tours pass alone. **Then the sixth way, the dying
swing** (`damped`, y'' = -y - y'/4): a differential on amplifier 1's
output, its ring gear turned 8 to 1 by a pinion on shaft B; the adding
worked out, as the threads are. On screw 2 instead, the pen (on A) drew
a sheared spiral. Its two half-shafts need their gears' weight, or the
stiff spring rings them apart. All six ways pass alone and in the hall
(HALL_START matches the way's name: "dying away", "analyser: runaway").
Not tried by hand: Space's turn about on y'' = y (from the start, out
the other way). Next: the printed parts and the manual.

**Loose ends from the tide predictor's chat** (passed on 2026-12-22):
- Its sounds: a recording of its own was to be made; for now it has the
  brass click as each gear turns.
- Its slow start: the 2-second settling wait was needed while the cord
  was a chain of beads. It may be shorter now, which would cut most of the
  10 seconds before the tour.
- Its manual's pictures were taken before the red pulley lines.
- Undecided: Quiet_Pencil for its pen, and Turning_thing for the
  Differential Analyser's integrators (Quiet_Gears is a candidate for the
  Analyser's gears, in place of the brass click a tooth).
- The PDFs: this workspace can't fetch md2pdf's Google fonts, so every
  PDF rebuilt here has fallback fonts. Look over a few; `make-pdfs.sh` on
  William's machine rebuilds them all with the right ones.

- **Done (2026-10-21): Lehmer's number sieve** (then east 1, now west 6): four Geneva stars
  of 9, 8, 7 and 5 places on one axle, driven from one shaft, detents to
  centre them, pegged holes, a cam-lifted probe; it factors 1241 (and 1679,
  1157, 2813: `N`) by Fermat's way. **2026-10-25:** William found it hard
  to see what it computed: now a board beside it (the exhibit's) shows N,
  x, each wheel's hole under the probe (green open, red pegged), the depth,
  and at a stop x*x - N, the verdict and the factors; a printed depth
  scale on the probe's guide reads how far the probe went; `T` runs the
  tour for the number `N` chose. The wheels' colours and the see-through
  cam are still first guesses. **2026-10-26:** the depth now stays on the
  board between turns, and the camera is further back; William's window
  is narrower than the virtual screen (about 1450 px of 3D view, not
  1658), so frame views with room to spare. He asked whether the cam is
  one print: it is (one watertight solid); only the simulation's contact
  shape is 72 convex wedges. Offered, not done: finer cam steps (5 degree
  flats now). It is the dearest exhibit to step (a 25 s tour took about
  three minutes here, headless): if it is slow on his computer,
  `LS_HZ=1200` halves that and still passes.
- **Done (2026-10-26): the Digi-Comp II, step 1, the counter** (then west 3, later west 4 and east 4, now east 6):
  three printed rockers, tipped over by the balls alone, and a feeder
  wheel. **The same day, step 2a, the accumulator,** which replaces it.
  William asked for the rest of the real machine; its manual (Evil Mad
  Scientist's copy, cdn.evilmadscientist.com/KitInstrux/DCII-manual.pdf)
  gives the registers: accumulator 7 flip-flops, memory 4 bits, MQ 3,
  distributor 3 (a ring counter), mode flip-flops T1 to T6 and complement
  CF1, CF2; switches MULTIPLY, CLEAR, COUNT, COMPLEMENT, OVERFLOW
  (run/halt) and AUTO/MANUAL; the ball's path INPUT, MULTIPLY, CLEAR, COUNT,
  then down the accumulator. Built now: a **two-level** board (balls that
  are done drop through holes to the lower level and roll to the
  collector), the 7-bit accumulator (each rocker has a foot on the lower
  level for CLEAR: a wedge a clear ball pushes back to 0), hand-set
  **switches** (flaps) for CLEAR and COUNT, and START (the feeder wheel,
  turned by hand). Keys: Space START, C and N the switches, 1 to 7 set a
  bit by hand. Board 322 x 878 mm, 10 upper and 10 lower tiles; table
  100 x 150.
- **Done (2026-10-26, while William slept): step 2b, add and multiply.**
  The memory (four hand-set switches beside A1 to A4: 1 sends the ball
  into that flip-flop's funnel, by a long left wall the carry doesn't
  cross; 0 drops it), the MQ (three flip-flops read the other way, so a
  ball takes one away; a borrow out of it drops through STOP and the hand
  stops), the distributor (a tree of three flip-flops: the MQ and M4, M1,
  M3, M2 by turns; the manual's is a ring) and MULTIPLY, all thirteen
  flip-flops the same part. CLEAR's "on" outlet is on its right now (the
  memory's lane needs A1's left). Tour: count, clear, 37 + 11 = 48,
  13 x 3 = 39, every ball checked; the hand puts balls back from the
  collector. Keys: M, C, N; 1 to 7; H J K L the memory; 8 9 0 the MQ; D the
  distributor. Board 424 x 1216 mm, 14 + 14 tiles; table 110 x 180. Not
  yet seen by William.
- **2026-10-27:** William asked for an illustrated manual of every
  operation, now and to come, and which parts each needs (for building
  part of the machine): `exhibits/DigiComp2/MANUAL.md`. Its figures are
  drawn from the geometry. Keep it up to date as steps are added; its
  section 6 (complement, subtract, divide, AUTO) gives E.S.R.'s ways and
  this board's.
- **Done the same night: the narrated tour.** Before each ball a yellow
  dashed line on the board shows the way it will go, and the sign's THIS
  BALL says what it will do and what A was and will be (`route()`,
  `preview()` in `digicomp2.lua`; also on `Space`). `DC_STEP` starts the
  tour at a later step, for testing.
- **Done (2026-10-27): step 2c, the complement: subtract and divide.**
  William chose the longer board (more visible) over a lower-level
  inverting lane. Not E.S.R.'s T1 to T6, CF1, CF2: under each of A1 to
  A6's done holes a **done lane** runs on into the next flip-flop's funnel,
  and six **shutters** (one bar, high over the walls: the COMPLEMENT
  switch, `X`) cover the holes, so a ball goes on through every flip-flop
  to A7 and turns each over. Complement = two balls, the hand moving
  COMPLEMENT between them (CF1 and CF2's job). Dividing: MQ 7, the hand
  watches OVERFLOW and stops at the end of that cycle; quotient and
  remainder from the cycles and A (MANUAL section 6; FINDINGS says why the
  end of the cycle). A's steps are 14.75 cm apart now (`G.ADZ`), all its
  funnels have both walls long. Tour adds the complement of 25, 12 - 4 and
  13 / 5 (about 27 600 frames; check-all allows 29 000). Board 424 x 1573
  mm, 18 + 18 tiles; table 110 x 220. `tests/complement.lua`. The camera
  stands farther back for the longer board.
- **Done (2026-10-28): the hall loads a bit at a time.** William found the
  hall slow to start. It is shown at once now, a sheet over each exhibit's
  bay, and the exhibits load one a frame (the one you're at first); the
  status bar says which. The time is OpenSCAD making parts on a cold cache
  (94 s for all five here; 1.8 s cached). The Digi-Comp's sign letters are
  in `parts/sign.scad` now, so changing its geometry no longer remakes them.
- **Done the same night: programs.** William saw that the procedures are
  the operator's part (the machine has no stored program: its switches are
  control lines, each ball a clock tick, the operator its control unit)
  and asked for them as scripts the exhibit reads and runs line by line,
  with a library. `programs/*.dc2` (listed in `programs/LIBRARY`): the
  keys, plus `SET`, `UNTIL STOP|OVERFLOW|CYCLE`, `CHECK`; the "program"
  slider and `G` run one, the listing on the program board behind (`B`),
  the line in the status bar; `DC_PROGRAM=all` runs the library (53 000 frames, 12
  minutes here).
  MANUAL section 9. (The hall's and the exhibits' status lines were never
  shown: bpp's `statusText` is a property, not a `setStatusText` method;
  the hall passes it on now.)
- **Then: the program board.** A board on a stand behind the machine
  shows the program, its line lit, scrolling with it; `B` flies the camera
  to it and back (set the camera's up vector, then its place, then its
  look, as separate statements: Lua's multiple assignment has no order).
- **Then: the tour is the library, the meter is off.** William asked for
  the tour to run the programs (so what starts by itself is a program, line
  by line), and for the hall's cost meter to be off unless asked for (the
  "Hall: meter" slider at the views, or `HALL_METER=1`; the freeze log goes
  with it). The Digi-Comp's tour is now ~53 000 frames; check-all allows
  56 000 (and no longer runs the library separately).
- **Then: AUTO (step 2d).** The escapement is on the board (the knob is
  gone: the weight, a torque, turns the wheel, the fly caps its speed, the
  anchor holds it; Space pushes the START lever). Every ball goes down a
  trip channel at the bottom right, under a trip lever (an arm trailing
  down the slope from an axle: a ball can only lift it; its underside
  stays high near the axle, so a ball meets it far out), to the store.
  The axle comes out through the rim; an arm hangs from it beside the
  board, and a thread from its foot runs up beside the board to an eye and
  across to the START lever, which it pulls as the hand does. AUTO (`U`):
  the thread hooked in; MANUAL: off. STOP's ball drops into a pocket and
  trips nothing. Programs have `AUTO`, `MANUAL` and `RUN` (each ball
  checked at the lever, the next in flight); `multiply-auto.dc2` does 13 x
  5 in 21 balls from one START. The library (the tour) is ~81 000 frames;
  check-all allows 86 000. FINDINGS, step 2d, has the tries: a lever
  reaching up the slope jammed; a push rod up the board worked but was too
  heavy to push unless balanced, and William pointed out a thin rod 1.5 m
  long can pull but hardly push, hence the thread. In the simulation the
  thread is inextensible and pull-only (impulses each step, `trip.pull`).
  The weight and fly as parts are not done.
- **Then: OVERFLOW's halt (step 2e).** OVERFLOW is a shutter over the
  overflow hole (key `O`, program step `OVERFLOW HALT|RUN`): RUN, the
  carry out of A7 rolls over it to the collector; HALT, it drops into a
  pocket and trips nothing, so AUTO stops. `count-out-auto.dc2` and
  `divide-auto.dc2` run E.S.R.'s way. A halt mid-cycle can leave A = 0
  when a division isn't exact (11 / 5): the manual says to finish the
  cycle by hand. **Checked whole (2026-10-31):** check-all's eight
  runs of the other exhibits and `check-lua52.sh` passed, but both
  Digi-Comp runs gave no RESULT: the tour had not ended. Run with its log,
  every program was right and the tour ended at frame 98 292, past the
  96 000 check-all allowed (it had been put at ~88 000). check-all now
  allows 110 000 (110 600 in the hall), still two hours a run; each took
  about an hour here, two at a time on two cores.
- **Done (2026-10-31): the weight and the fly as parts (step 2f).** The
  wheel is glued on a 3 mm steel axle down through the plate and the board.
  Under the board (not in the lower level as planned: there it could not be
  wound, and the damper and ratchet had no room): a ratchet on the axle,
  the drum on the axle with two pawls in it, a coupler, and the **FRT-G2-200**
  damper screwed to a bracket. The cord runs up under the board to a pulley
  just out past the top edge and down to a printed cup of **eight** balls (74 g
  with the cup: torque 2.9 mN m, the old 30 kg cm^2/s^2); 57 balls from wound
  up to the table. `G.DRIVE` in the geometry; `drive` in the script (the cup
  a body, the cord pull-only as the thread, the damper a drag c w,
  `DC_DAMP` scaling it, `DC_CUP` the balls). The hand winds the weight when
  fewer than 25 balls are left and nothing moves; `R` leaves it as it is.
  The library passed at the damper's rating (on its own and in the hall)
  and at 0.65 and 1.35 of it (its tolerance), the hand winding three times
  a tour. Found: the anchor's second finger comes off its pin slowly
  against the damper (up to 1.8 s at its rating, 3.6 s at 1.35, where the hand's
  3 s wait for the anchor was too short and readings came a ball early: it
  waits 8 s now); at 0.65 the wheel runs past the damper's 50 rpm. The
  damper's mount is drawn from our reading of an unlabelled datasheet
  drawing: measure its shaft before printing the coupler. FINDINGS, step
  2f. **Not seen by William yet.**
- A possible tighter rule for dividing in AUTO (A = 0 at a halt is exact
  only if M's bits still to come in that cycle are all 0) was offered to
  William, not yet taken.
- **Done (2026-10-31, evening): each program with only its parts.**
  William asked for it on the full board, the parts "really absent" (out
  of the simulation, not only hidden). Every wall and peg has a `part` in
  the geometry (A, CLEAR, COUNT, MULTIPLY with D, MQ and STOP, MEMORY,
  COMPLEMENT, OVERFLOW, AUTO; BOARD and FEEDER always), the script tags
  the moving parts, and each program has a `PARTS` line; a step needing a
  part it doesn't name is an error when it is read. A program's start
  takes the rest off (`parts` in the script: fixed things moved far below
  the floor, moving ones frozen, untouchable and moved there too); they
  stay off after it, keys for them refuse, `R` by hand puts all back.
  `manual/fig-parts.png` is drawn from the same tags. Found by it: the
  clear lane's walls also steer A's done balls into the trip channel
  (without them AUTO stopped), and the done lanes' first stretch is the
  done holes' backstop (without it a fast carry skipped A2's hole and
  rolled off the plate): both are A's now. Watching OVERFLOW needs only
  A's hole and pocket; its shutter is for halting AUTO. **Not seen by
  William yet.** He pointed to a replica:
  www.instructables.com/Digi-Comp-II-Replica/ (only its summary could be
  fetched here).
- **Done (2026-11-01): the hand, shown.** William asked to see it: a
  drawn pointing hand (`parts/hand.scad`, its own file so the machine's parts
  aren't remade) that goes to everything the operator does (switches,
  flip-flops, knobs, START, the thread's hook, carrying balls from the
  store and pockets to the top, winding under the board) and does it on
  arrival; `hand` in the script, a queue of jobs, the machine busy while
  it has any. The tour takes 23% longer (it ends near frame 121 000);
  check-all allows 135 000. FINDINGS, "The hand, shown". Seen by William
  (2026-11-03): he asked to lose the forearm and keep the palm off the
  fingertip (done), and for `Q`, the hand off (done: at once and unseen,
  as before; `DC_HAND=0`).
- **Slow? Check POV-Ray export first (2026-11-03).** The machine crawled
  in William's hall, 2 s a frame of "physics" on the hall's meter: bpp's
  POV-Ray export was on (toolbar button or `P`; a cyan dot top right).
  It runs every frame before the steps, so the meter counts it as
  physics. A fix to bpp's export (format a mesh only when its `.inc` is
  missing) went to Jakob separately. FINDINGS, "How fast it runs".
- **The Shortcuts pane (2026-11-04):** William found he had to scroll to
  the keys. Every exhibit's pane now has its KEYS first, under one line of
  the hall's (Tab, Shift+Tab; where its sliders are moved to the end); the
  Digi-Comp's no longer lists its library or the program (one line names
  it; the listing is on the program board, which the "program" slider now
  shows too). Resting the mouse on a table says what its placard says
  (`EXHIBIT_TABLE.parts`): the placards are low down and seldom in view.
  A new bpp pane was considered and set aside (screen room; bpp's C++).
- **Lecterns (2026-11-05):** a museum label on a brass post just right of
  an exhibit's table and beyond it, its card tilted up: the name, a line, a
  few sentences (`make-lecterns.py` writes the card as a PNG; the hall
  puts it on a thin box as a texture and builds the lectern when the card
  is there). `I` looks at it close up and back; the mouse on it says what
  the placard says. The Differential has one, which William chose (A) over
  a smaller card on the table beside the machine (B: in the exhibit's own
  view, but the view is tight round the machine, so it was cut off and
  crowded it). Where it stands went round three times: in front of the
  table (out of the exhibit's view); beyond the table's back right corner
  (turned 35 degrees to the aisle: away from the viewer; then turned to
  the camera, but far back, and it would be farther still at the
  Digi-Comp). William's idea settled it, **two stops at an exhibit with a
  lectern**: the first Tab walks up to it, a view the hall works out from
  the table and the lectern (eyes 162 cm up, square to the table, back far
  enough for both: `g.approach`), the lectern at the table's right front
  corner (`LECTERN`: 12 cm past its right edge, 14 cm before its front)
  turned to face that view; the next Tab steps in, to the exhibit's own
  view; then on. Shift+Tab the same, back (`steppedIn` in `hall.lua`).
  Stepping in or back flies straight (at first it went by the aisle, the
  way between bays, and William saw it back out and come in again).
  The exhibit is awake from the first stop (its tour, keys, pane). Only
  exhibits with a card have the two stops. Two camera faults found on
  the way, both old: the hall stood the camera upright before every
  flight, which turned it level, so a flight began by looking up (William
  saw stepping in pan up and back down); and an exhibit loading in the
  background still reached the real camera (standing it upright as it
  loaded), which now and then left you looking level where you were.
  Flights now start from the way the camera looks, and a loading exhibit
  touches the camera only to set its own view (the camera's pitch logged
  every frame: steady). All five exhibits then on show have a card
  (2026-11-06; wording William read first; the Domino Half Adder's names
  Matt Parker's 10,000-domino computer, Manchester Science Festival,
  October 2012, which adds two four-bit numbers: Think Maths' own page).
  `make-lecterns.py` shrinks a title or line too wide for the card and
  says if the text runs off its foot. Each exhibit's first stop seen in
  the window: the table, the lectern and the placard in view; the
  Domino Half Adder's big table puts its card farther off (zoom, or `I`).
  An exhibit added later gets the two stops by getting a card.
  **2026-11-11:** walked to with Tab, the sieve had no lectern: an exhibit
  loading while you're at another has that one's world in use, and its
  lectern went there (the Differential's showed only because it loads
  first; starting at the sieve hid it). The lecterns are the hall's now,
  in world 0 like the placards.
- **Checked against bpp's new Params and ScriptKeys (2026-11-11):**
  `tools/check-all.sh` all passed on Jakob's rewrite, and in the window
  Tab, the panes and the sliders work.
- **Done (2026-11-12, revised 2026-11-13): the Galton board** (now west 5),
  in a new row of bays: the hall has ten now, the planimeter's covered bay
  (west 2) before it (by rank, 14 and 13), and everything after it one row
  on, on the same side (Pascaline west 3, Domino Half Adder east 3,
  Digi-Comp II west 4, tide predictor east 4, Differential Analyser west 5,
  Difference Engine east 5; the READMEs' bay numbers and the PDF subtitles
  with them). 150 steel balls (6 mm), 4 mm pins 12 mm apart, twelve rows
  from the first pin, thirteen bins with the binomial's heights for 150
  engraved in gold; a hopper, **two mirror-image metering wheels** geared
  together behind the board and turned by one crank (the hand, a motor; the
  gears, a lock holding both to the crank's turn), a funnel under both and a
  straight neck onto the first pin; a slide under the bins, a drawer, the
  hand tipping the drawer back into the hopper (the pouring moves the
  balls, as the Digi-Comp's hand does), and knocking the board if balls
  stay wedged (idealised; not needed since the drawer was made deeper). A
  sign (the exhibit's) shows the run, the balls in the bins, the mean bin
  and the spread against 6.00 and 1.73. The tour: a run, empty and pour, a
  run (about 4 min headless; check-all allows 6000 frames, 6600 in the
  hall). The first patch (2026-11-12) had one wheel, and the board leant
  whichever way the bounce tipped it: William spotted the asymmetry; the
  second patch replaces the wheel with the pair. Over six runs at the usual
  settings the mean bin was 5.97 and the spread 1.94 (fair coins: 6.00,
  1.73); fair from a bounce of 0.3 to 0.55 and at friction 0.15 and 0.45. At
  a bounce of 0.7 the spread passes the tour's 2.6. The bounce (0.4, ball on
  board) is a guess (no figure for steel on printed PLA was found); FINDINGS
  says how to measure it. Keep the crank to 0.75 turns a second: faster, two
  balls meet over the neck and jam. Why wider than fair coins (2026-11-13,
  a third patch): each pin is fair but remembers the last (the same way again
  two times in three; FINDINGS section 6, with the bounce, friction and
  row-spacing sweeps); the board was left as it is, the instrument kept
  (`GB_PATHS`, `paths.py`, and `GB_GEO="V=..."` for the rows). Left to
  try: feeding the first pin a little off-centre, since the first pair
  goes together 98% of the time. Splitters (2026-11-13, a fourth patch):
  a neck above every pin, tested on its own (`splitter-test.lua`,
  `SPLITTERS.md`), for a second board that would show independent coins
  exactly and, with other walls, gambler's ruin and first passage. At a
  30 mm pitch with 10 mm necks the decisions cannot be told from fair
  coins; but the bounce moves it (0.3: 69% the same way). A fifth patch
  tried to take the bounce out (mixing chambers, leaning necks): neither
  did, and the memory turned out to hang on how a ball meets the neck's
  mouth (a seam there moved it by 0.13), so no simulation can promise a
  printed splitter's memory. The plan (a sixth patch): the whole printed
  tooth is what swaps, in variants of one height so the rows stay put;
  four sets (necks 10, 12, 14, 20 mm) cover bounces 0.3 to 0.6 within
  0.07, tuned on the built board by the pile's spread. A swallowing wall
  in the test bed (walls.py) gives first passage and the reflection
  principle as the formulas do with tuned teeth (chi-square 11.6 on 11 df,
  3,000 balls), and fails plainly mistuned; two walls give gambler's ruin
  (three starts, all passing). A gambler's-ruin board wants its walls 4
  places apart (2% survive 12 rows; a quarter, a half, three quarters go
  right). The exhibit (an eighth patch): splitter-board.lua, run by
  galton.lua through a small BOARD interface (its geometry, its OpenSCAD
  files, its sign and verdict); every wall mode passes its tour by
  chi-square. Still to come: its bay in the hall, its placard and lectern
  card, check-all, its printed parts. Next was: the splitter
  board in bpp, with swappable wall panels (plain; swallowing, for first
  passage and the reflection principle; both, for gambler's ruin). Both
  boards are to be kept. Printed in three tiles under 200 mm,
  two gears, a stand, an acrylic front sheet; every STL checked watertight,
  and no two parts overlap at rest. `tools/check-all.sh` (twelve runs, the
  Galton board's two included) all passed on the revised board.
  **Not seen by William in the GUI yet.**
- **Done (2026-11-14): the hall re-ordered, the splitter board in it.**
  William found the old order (by interest alone) off: the Domino Half
  Adder, which does one thing once, stood sixth; Lehmer's sieve second.
  MACHINES.md now orders all 48 by what each asks of a visitor (the idea
  it computes, the mechanism, how much it shows), in five tiers, and the
  hall walks it: dominoes first, the Galton and splitter boards facing
  each other in the third pair. The splitter board has its placard,
  lectern card and check-all lines (fourteen runs).
- **The splitter board's other distributions (not yet done).** With fair
  splitters the board has shown the binomial, first passage, the
  reflection principle and gambler's ruin (SPLITTERS.md). Still to do, in
  the order suggested (each in `splitter-test.lua` first, against the
  exact counts, then as a wall mode or a board of its own):
  1. **Reflecting walls: done (2026-11-14), below.**
  2. **Galton's two-stage board: conditional distributions** (moderate,
     about a session). His own 1877 design: one tall board, a row of
     compartments halfway down with a slide under them. Open all and the
     bell is the whole one; open one and a narrower bell stands under it
     (the root of regression). The parts exist; new are the compartments
     and their gate.
  3. **First return: the Catalan numbers** (moderate to hard, one or two
     sessions). Balls caught at the starting column, mid-board, must leave
     without crossing live splitters: through a hole into a second layer
     behind (the Digi-Comp II's two-level board is the precedent), ramps
     to the tubes there. For 150 balls about 75, 19, 9, 6, 4, 3.
  4. **Splitters in two directions: the Rayleigh ring** (hard; an exhibit
     of its own). A 3D forest of splitters, ring bins; simulable, hard to
     print and build.
  The biased-pin distributions (Poisson, geometric, two humps, the
  Ehrenfest urn) were set aside at William's word (fair splitters only,
  so that the mathematics shows, not a construct). The arcsine law has no
  mechanism yet. **The splitter board is not seen by William in the GUI
  yet.**
- **Done (2026-11-14, later): reflecting walls on the splitter board.**
  Tested first in `splitter-test.lua` (`SP_REFL_L`, `SP_REFL_R`; `walls.py`
  takes a wall as `3r`), then two wall modes on the board: `SB_WALLS=reflect`
  (one wall, `SB_REFL` places left, 3 by default: each bin holds its
  binomial count plus its mirror image's, 47, 42, 31, 19, 8, 2 for 150)
  and `SB_WALLS=flat` (two: 50, 50, 50 at ±3; `SB_REFL=5` gives five bins,
  not flat yet in twelve rows, as the mathematics has it: the rows needed
  grow as the width squared, so the board stays at twelve rows and the
  walls narrow). The wall zigzags: a half tooth where a ball can stand at
  the wall's place, the ordinary outer tooth (the neck's wall) between.
  The half tooth keeps its steel pin, 2.5 mm outward, with the neck's wall
  carried down to it (without the pin: 0.28 of the balls went on inward
  after the wall, the walls hoarded balls; with it 0.47 to 0.50 at a
  bounce of 0.4, within 0.06 of fair at 0.3 to 0.6). Every board run
  passed by chi-square (SPLITTERS.md, "Reflecting walls" and "The
  exhibit"); the sign counts bins (by the wall, next, the rest; or left,
  middle, right). Found on the way: the 20 mm teeth (for a bounce of 0.3)
  fail over twelve rows with no walls at all (memory growing to +0.13 by
  rows 9 to 11; the earlier table had 8 rows): to be tuned again, not
  done. And the other wall modes are now drawn as they are (section 5).
  Not done: the half teeth's STLs (the splitter board's printed parts are
  all still to come), the hall's tour of the splitter board is still the
  default (first passage); the reflecting modes are run with `SB_WALLS`.
  **Then, at William's word: the wall made solid.** The outer teeth
  between the half teeth (whole at first, their outer halves doing
  nothing, so the wall looked like part of the path) are now only their
  inner halves, printed with the set, and the board's wall fills the rest
  out to their outer edge. Nothing a ball meets changed: the test bed
  (`SP_REFL_FILL`) gave one wall's run identical to the ball, and two
  walls the same counts; every board tour passed again. **Not seen by
  William in the GUI.**
- **Done (2026-11-15): an exhibit's ways, lectern pages, and the splitter
  board's walls in light wood.** At William's word: the hall's splitter
  board shows all five ways (EXHIBITS `modes`: first passage, gambler's
  ruin, a wall that sends balls back, the pile goes flat, no walls), Tab
  stepping on through them; each way its own world, the others put away
  (section 5: not far away). Lectern labels can have pages (PgDn, PgUp; a
  list of cards in `make-lecterns.py`); the splitter board has a label of
  two to four pages for each way, what you see, the mathematics, and
  further reading (Feller, Grinstead and Snell, van der Hofstad and
  Keane). Its exit blocks, ramps, tubes and walls are drawn again over the
  board in light wood (`wallsDrawn()`, drawn only): in the board's brown
  they couldn't be seen. Its help no longer says "half the balls caught
  in the first two rows" (a quarter in the first, 37 in 100 by the
  second). William's idea, for other exhibits too: an exhibit with ways,
  a label with pages.
- **Done (2026-11-15): the suanpan** (west 1), the first of the four
  hand-worked pieces at the start of the walk (William chose bays for all
  four: the abacus, the slide rule, Napier's bones, the combination lock).
  All four bays were added at once, the other three covered, so every
  exhibit moved along two bays on its side and the facing pairs (the
  Galton and splitter boards) still face. Seven rods, 49 printed beads on
  steel rods: each bead a body on a slider along its rod, a motor at no
  speed and little force its friction; a finger (the script's) moves one
  bead and it pushes the others by contact. Adding by the suanpan's rules
  (`plan.lua`: direct, the five- and ten-complements, both together, the
  carry), from the left; a slate (pictures swapped as textures,
  `make-slate.py`) shows the number, the number added, the rod and the
  rule. Its tour (3, 4, 8, 6, 79, 1234 to 1334) passes at every friction,
  finger speed and step rate tried, and 40 random additions pass
  (`FINDINGS.md`); the rules alone, 120,000 random additions. Its lectern
  has three pages, one of history (the 1946 Tokyo contest, checked). No
  dots on its beam: a dot every third rod is the soroban's. Not done:
  subtraction, multiplication, division.
- **Done (2026-11-15, evening): parts built in the background, the hall
  going on.** William found getting into the hall slow; the exhibits never
  ran until visited, but OpenSCAD held the window still while it built
  parts (`waitForFinished`). bpp gains `openscadBuild(sdl)` ("ready",
  "building" or "failed: ..."; several OpenSCADs at once, one per spare
  core; each writes `<hash>.part.stl`, renamed once done) and
  `openscadBuilds()`. The hall loads each exhibit as a coroutine (up to
  three at once): its `OpenSCAD` asks for the part and yields until it is
  built, then takes it from the cache. From an empty cache, in a window:
  all 297 parts in 7 minutes, the hall drawing every second (3 to 9
  frames a second in software, no gap over 1.6 s); before, it stood still
  for each part. Headless runs unchanged (built at once). Two more of
  William's three ideas wait: an exhibit's other ways loaded only once you
  get there, and exhibits loaded only as you walk up.
- **Done (2026-11-16): the suanpan takes away and multiplies.** William
  has an abacus and wanted to learn on it. The suanpan has three ways
  (`SU_WAY`; Tab in the hall, each with its own lectern pages):
  adding; taking away, the rules backward (the borrow first, as the
  soroban handbooks teach it: the slate says the rule, the borrow is done,
  then the rod's own beads; 2000 − 1 borrows through three rods); and
  multiplying, the modern Japanese method as in Kojima (1954): the
  multiplier on the left rods, the multiplicand to its right, each
  two-digit product from the times table added k rods right of the
  multiplicand's digit, that digit then cleared. Seven rods hold 99 × 99
  or 9999 × 9; the rods are named A to G for it. `plan-test.lua` checks
  all three against arithmetic (100,000 sums, 100,000 differences,
  29,801 products: none wrong, all 26 rules each way). Both new tours
  pass at every friction, finger speed and step rate tried, and on 40
  random differences and 20 random products read from the beads.
  check-all has four more lines (each way alone and in the hall). The 145
  new slate pictures are saved with an 8-colour palette (a third the
  size; the old ones untouched). Not done: division.
- **Done (2026-11-16): the slide rule** (east 1), facing the suanpan. A
  25 cm Mannheim rule: A; B, CI, C on the slide; D, K, L; a cursor. The
  slide and the cursor are bodies on sliders (the grooves; the parts don't
  touch), held by friction as the suanpan's beads are; a finger (the
  script's) sets one at a time, each **against the other as it stands**
  (section 5: the first version didn't, and a slide left 10 mm short still
  read right). Two ways (`SR_WAY`; Tab in the hall, each with three lectern
  pages): multiplying and dividing (C's 10 when C's 1 would run off; a
  table at one setting: 1.609 x 2, 3, 5), and squares, roots (which half
  of A), cubes, reciprocals and logarithms. A wide, low slate (34 x 12 cm)
  shows the problem, each step, what the rule reads, the estimate that
  places the point, and the answer; `M` takes the camera to the hairline
  and follows it (the figures are too small to read from the exhibit's
  view; in the hall it must stand 30 cm off with a narrow view, section 5). Readings are rounded to what a person reads (three figures, four
  from 1 to 2 on C and D) and checked against the true answer within one
  in the last figure. Both tours pass at every friction, finger speed and
  step rate tried, and 40 random problems each way; they fail once the
  finger leaves parts 0.05 mm off (3 x 4, read to four figures at D's left
  end, goes first). `rule-test.lua`: 20,000 problems of each kind, none
  wrong with the parts exactly placed. Printed: the stock and slide each in
  halves joined by splice bars, the cursor (and a 2 mm acrylic window),
  two feet tilting it 25 degrees, the slate; the scales on paper,
  `scales.pdf` (A4, measured true to 0.01 mm at 600 dpi), drawn by
  `make-scales.py`, which also makes the textures. All STLs watertight,
  none overlapping. check-all has four more lines. The hall's summary line
  counted each of an exhibit's ways as a bay (it said "-1 in
  preparation"): it counts covered bays now. **Not seen by William in the
  GUI yet.** Not done: S and T (trigonometry) scales, a printed rule.
- **Done (2026-11-16): Napier's bones** (west 2). Napier's own set,
  as Glaisher describes it: ten four-sided rods, four tables each (every
  four-digit number can be laid; bones-test.lua tries all 10,000). The
  rods are bodies; a hand (the script's) steers one at a time out of the
  tray, turns it to the face it needs, sets it on the tilted board's
  ledge beside the last and presses it home with 0.3 N. Every reading is
  taken from where the rods lie: the face up from each rod's orientation,
  the cell level with the index's row from its place (on Genaille's rods
  the triangles are followed by height). Two ways (`NB_WAY`; Tab, three
  lectern pages each): Napier's (the row, the diagonals, a row for each
  of the multiplier's digits, added) and Genaille's rods (rows 2 to 9, the
  carries drawn as triangles, the path dotted in red). Resting rods crept
  (section 5); they sleep now. Both tours pass at every friction up to
  0.85, hand speed, press, step rate and tilt tried, and 20 random
  problems each way; at friction 1.0 a rod rolled over its edge and the
  reading caught it (FINDINGS.md). Printed: eleven rods, the board, two
  feet, the tray, the slate on its stand; the faces on paper,
  `napier-faces.pdf` and `genaille-faces.pdf` (strips to wrap round the
  rods, measured true to 0.1 mm). All STLs watertight and under 200 mm,
  none overlapping. check-all has four more lines. **Not seen by William
  in the GUI yet.** Not done: division and square roots on the bones
  (Napier did both).
- **Done (2026-11-17): manuals, and `H` to open them.** William asked for
  a manual per machine, as a PDF, and a way to open it from the hall. `H`
  opens the exhibit's `MANUAL.pdf` (else its README) in the PDF viewer, at
  any exhibit in the hall, and at the entrance or title wall the hall's
  guide (`open-manual.lua`, through `xdg-open` on William's Ubuntu; quoting
  tested with a folder named with a space and an apostrophe). The slide
  rule has the first: `MANUAL.md`, 8 pages, its rule pictures drawn by
  `manual/make-figures.py` from `make-scales.py`'s own marks, the parts set
  as the text says. **Waiting on William's verdict on the format.**
- **Done (2026-11-17): every machine has its manual.** William liked the
  slide rule's ("This is super. Keep going."), so the others followed in
  its format, one commit each: the suanpan (each rule's moves drawn from
  `plan.lua`'s own steps), Napier's bones and Genaille's rods (the
  simulation's own faces; sums and paths from `bones.lua`), the Domino
  Half Adder (the layout from `domino-layout.lua`; which dominoes fell in
  each sum as the simulation reported, `DA_DEBUG=2`), the Differential,
  the Pascaline and Lehmer's sieve (OpenSCAD's drawings of the printed
  parts, set to the states the simulation reported, through each
  exhibit's `manual/views.scad`), the Galton board and the splitter board
  (`MANUAL-splitter.md`: the two share a folder, so an EXHIBITS entry can
  now name its manual file, `manual = ...`). `F1` opens a manual too,
  everywhere: the Pascaline's `H` is its hundreds and the Digi-Comp II's
  its memory, so theirs open on `F1`. Found and fixed on the way: the
  suanpan's slate tiles were thick enough that their top edges showed each
  picture squashed into a strip.
- **Fixed (2026-11-18): the splitter board's gambler's ruin.** Starting 1
  place from a wall, it stopped its run with four balls on the ramp to the
  first tube: that tube takes half the balls (75 of 150, give or take 6)
  and, single file, held 82. A tube is now two staggered columns wide
  (10.4 mm) wherever, for fair coins, the chance of more balls than single
  file holds is over one in a thousand; only that tube is (starts 1 and
  3), and the width is kept out of the default board's sizes file. A tall two-column stack
  jitters without moving, so a run's end no longer waits on balls already
  in a tube (`maxvFree`). All three starts and the default pass their
  tours; the default board's geometry is unchanged. check-all has a line
  for gambler's ruin now (SPLITTERS.md, "A tube too short").
- **Done (2026-11-19): the combination lock** (east 2), the last of the
  four simple hand-worked pieces. Sargent & Greenleaf's arrangement, made
  big and open: a dial and drive cam, three printed wheels loose on a post,
  a steel pin through each (lost motion: each picks up the next after 96.2
  numbers), a lever on the bolt laying a steel fence across the rims, the
  cam 0.4 mm bigger so the fence rests on it, clear of the wheels. Every
  push is a contact (pin on pin, the fence on the rims, in the gates and the
  cam's notch); the wheels and the dial on hinges, the bolt on a slider,
  each held by friction; the lever's torsion spring a steady torque. The
  hand dials by the rules (left four, right three, left two, right until it
  stops) and the slate shows each gate's distance from the fence, live. Set
  to 31-72-46; the tour opens it, fails with the last number five off, and
  opens with every number one off. `lock.lua` is the single source: the
  geometry, the convex pieces (the bodies and OpenSCAD's outlines alike),
  a model of the wheels, the gates for a combination. `lock-test.lua`: of
  the million combinations, the rules can't set those with the second
  number 0 to 11 above the first or the third 0 to 7 below the second; a
  last number 90 to 99 is the forbidden zone; none opens early; 27 open a
  given lock (about 37,000 really different, in Matt Blaze's range for
  real safe locks). The physics sets every gate to 0.03 numbers of the
  model. FINDINGS has the way there: the fence on the wheels dragged set
  wheels; the notch's steep wall shoved a fence that had only dropped onto
  the rims (chamfered now, both walls); the pins as cylinders (now spheres
  where they meet, section 5); a round fence turns a wheel nearly there
  (the lock opens 1.5 below to 1.8 above; the exhibit expects "either" in
  that band); a square fence hit Bullet's internal edges; closing fast
  lifted the fence before the bolt was thrown (the hand closes the first
  20 numbers at 40 a second). The relock needs the bolt's friction and the
  wheels' drag under about four times the spring's press. Four lectern
  pages (one of history and reading: Yale's Monitor Bank Lock, Sargent's
  time lock, Blaze, Feynman). Printed: three wheels (cut for the
  combination: `COMBO=12-34-56 ./make-stls.sh`), cam, dial and its marks
  (a second colour), back plate with the post, base, standard, guides,
  keeper, bolt, lever, the slate; steel pins, fence, spindle, a spring and
  a wave washer bought. All STLs watertight, under 200 mm, none
  overlapping but the press fits. check-all has two more lines; the smoke
  run (`-k BabbagesHall`) passes, 43 demos (`lock-test.lua`, a tool,
  returns at once when bpp opens it). **Not seen by William in the GUI
  yet.** Offered, not done: wheels with a change key instead of
  reprinting.
- **Done (2026-11-20): the lock's second way, the safecracker's**
  (`LK_WAY=safe`; `Tab` in the hall; its own lectern card, three pages).
  The wheels now differ on purpose (40.0, 39.9, 39.8 mm), and with the
  cam's notch under it the fence rests on the largest wheel whose gate
  isn't under it. A "feel" job turns the dial at 3 numbers a second with
  only 0.6 N cm (the dial's own friction is 0.3), so it stops at the
  contact points; a gate under the wheel
  holding the fence up drops it 0.1 mm, and the gap between the contact
  points narrows 0.16 numbers. The safecracker, a coroutine told nothing,
  graphs the gap with all three wheels parked together (narrow at wheel
  1's number), then with wheel 1 left there and wheels 2 and 3 parked
  together (wheel 2's), each every 2.5 numbers and then every half number
  round the narrowing, and tries every second number for wheel 3. The tour
  (43,000 frames, about 12 simulated minutes; check-all allows 52,000)
  finds 31 and 72 and opens on 46; the gaps felt differ from the model's
  (`L.contacts`) by 0.013 numbers (the median), repeating to 0.006. Swept:
  hand speed, wheel drag, surface friction, step rate, three other locks,
  all pass. `lock-test.lua` runs the method in the model on 40
  random locks: all found and opened. The slate hides the combination and draws the
  graphs in chalk. FINDINGS has the way there: seams between the cam's
  pieces stopped the gentle hand (section 5); 0.15 mm steps let the fence
  onto the smallest wheel only 0.1 mm above the chamfer's foot, where it
  half-caught; two "starting on it" roundings went a whole turn too far
  (`goTo`, `toOpen`: now half a number of grace); the last wheel's tries
  went through the second number and carried wheel 2 off (now from just
  above it, on round). The wheels' drag is now 0.8 N cm (was 0.4; the
  dial way passes at both): at 0.4 or less the fence turns a wheel whose
  gate nears it into line, and with surface friction 0.6 that put wheel 2
  at 78. The feel is 0.6 N cm (0.8 rode up the chamfer at friction 0.3).
- **Done (2026-11-20): the safecracker's way, heard.** A click as each
  notch wall stops the gentle dial (`sounds/`, made by `make-sounds.py`:
  a contact microphone's click, steep wall bright, sloping wall dull) and,
  after each pair, a tone from bpp's synth (`v:setTone`, voice 20) pitched
  by the gap: E, then a fourth up (A, D) for each wheel the fence drops
  onto. The tone is the exhibit's, and the lectern says so (a fourth page,
  LISTEN); `F` plays the clicks alone; in the hall, heard only while
  you're at the lock. Checked through bpp's own export (FINDINGS: the
  safecracker's way, heard).
- **Done (2026-11-21): pick-up clicks, and cream cards.** The
  safecracker's way also clicks, more lightly, each time a pin picks up a
  wheel on the turns (a wheel going from still to faster than 3 numbers a
  second; one click when several start together), so the parking turns
  sound like a real dial being worked. The lecterns' cards are printed
  darker, paper (181, 173, 154) for (239, 230, 207): in the hall's light at
  full strength they show cream again, (244, 233, 207) at the lock, and a
  deeper cream in the aisle. (A tint on the card did nothing: bpp ignores
  an object's colour once it has a texture.)
- **Done (2026-11-21): colour on the slate for what matters** (the
  safecracker's way). Blue: a reading narrower than the graph's level
  (its LOW, HIGH and GAP numbers, its dot, and the dial's arc); gold: a
  number found (the FOUND row); green: the lock opened (the whole
  combination). The graph's dots are all chalk but for blue (they had
  been white, green, orange by graph, which William found confusing next
  to the arc's white and blue). Coloured glyph sets `gb-`, `gy-`, `gg-` from
  `make-slate.py`; `showGlyphs(row, text, col)` takes a colour code for the
  row or one a character; `markNarrow` judges and colours. William's
  report: the clicks don't change at a narrowing, and nothing said why it
  mattered.
- **Done (2026-11-21): chalk on the dial instead of the tone.** The tone
  is gone (a real lock makes none, it repeated the graph, and it hid that
  a click says *when* and the dial says *where*); the clicks stay. At each
  click the dial is chalked at that reading (a tick), settled where the
  feel stops, with the arc between the two, the gap, riding round with the
  dial until the next reading's first click; blue when the gap reads
  narrower than the graph's level (`CHALK` in the exhibit, `chalkTick` and
  `chalkArc` in the scad). The lectern's second page is now LISTEN, AND
  READ THE DIAL.
- **Done (2026-11-20): walking the hall, and a quicker safecracker.**
  Tab still walks every stop (up to an exhibit, a step in, each of its
  ways); `]` and `[` go exhibit to exhibit, and `F3` finds one by typing
  part of its name or its number, which keeps working as the hall grows
  past 40 exhibits. `HALL_KEYS` presses keys at given frames, so the hall's
  keys can be tried headless (README). The safecracker now stops each graph
  at the first point back up after the narrowing and then finds its two
  edges a half number at a time, on the way the dial turns (an edge it
  can't feel: the other and the first graph's width): 43 readings and
  25,400 frames for 31-72-46, against 86 and 42,950. The lectern and the
  manual say a real safecracker graphs the whole dial, and why.
- **Done (2026-11-21): ticks on the lock's wheels.** Dark ticks across
  each wheel's rim every 30 degrees, a pale one opposite the gate
  (`rimTicks` in `parts/combination-lock.scad`, riders like the pin and the
  gate's red mark; drawn, not printed), so the safecracker's 2.5-number
  steps show before a gate comes round. William's report: you couldn't tell
  the wheels were turning until the notch showed.
- **Done (2026-11-21): exhibits brighten as you step up to them,** as in
  Euler's Gallery (98c41481). The hall's light, high above the middle of
  the nave (`HALL_LIGHT0`), stays on at an exhibit unless the exhibit sets
  its own `glLight0` (none here does); in the aisle and at the views its
  colours are dimmed to 60% (`AISLE_DIM`, in `applyLight`). Before, an
  exhibit switched to a light from the front, which lit upright faces and
  darkened table tops: four of ten measured dimmed on arrival (the slide
  rule -8%, the Differential -9%, the Digi-Comp and the lock -5%). Now all
  ten brighten, by 8-11% for the four seen mostly from above and 42-59%
  for the rest (mean brightness of the 3D view, the same camera in the
  aisle's light and in the exhibit's: `HALL_LIGHT_AS=aisle`). The buff
  floor tiles went near white at full strength (as Galileo's ramp did in
  the gallery): now #ae9d7b, buff at an exhibit (245, 221, 173 on screen),
  a deeper buff in the aisle. They had been near white in the old aisle
  too. The lectern cards (since printed darker) and Napier's bones were
  near white at full strength, but their text and figures stay sharp, and
  they were close to white before.
- **Done (2026-11-22): the bead sort** (MACHINES.md 5), west 3, the
  first exhibit whose answer comes from physics: nine rods, eight rows,
  72 beads, each bead a hull body on a `btSliderConstraint` along its rod
  (the motor at zero speed is its friction, the `friction` slider); the
  frame a body on a `btHingeConstraint` turned by its motor, the hand's
  speed the motor's limit. Type up to eight digits and Return: the hand
  threads each row with the frame flat, turns it upright, waits for the
  beads to stop and reads the rows from where they lie (the slate: the
  numbers laid, the rows, what it is doing; green when sorted). The tour
  (3 7 1 9 4 2 6 5; 5 0 5 2 8 2; 1 to 8) passes; a sweep of 23 lists each
  (friction 0 to 4, the hand at 10 and 90°/s, 300 and 1200 steps a second,
  two seeds) had none wrong, and friction 4.6, above a bead's weight,
  fails as it should (FINDINGS.md). The first bead starts where
  sin θ = F/mg says, logged about 5° later at 30°/s (the time it takes to
  move 3 mm). Printed parts in `parts/bead-sort.scad`, ten STLs; the
  manual has why it sorts, with figures. The bays after it moved along:
  Domino E3, Differential W4, Pascaline E4, Galton W5, splitter E5. The
  planimeter, which comes before the Galton board in MACHINES.md, now
  waits at W6, after the splitter board, so the Galton board and the
  splitter board still face each other (easily undone in `hall.lua`).
  Learned: bpp's `setTiming(STEP,0,STEP)` gives one step a frame, so a
  fast world steps itself the rest in `v:preSim`
  (`v:stepSimulation(STEP,0,STEP)`); `btHingeConstraint:setLimit` needs
  all five arguments; `btCylinderShape` isn't bound (use a hull);
  `v.showConstraints=false` or sliders draw as orange tubes; judge
  "settled" by each bead's movement along its rod, since the frame
  chatters at its stop; and count a rod once in a row, since two falling
  beads can share a row's band for a moment.
- **Done (2026-11-24): an exhibit starts when you step in**, here and in
  Euler's Gallery. Walking up, you see it standing still with its
  lectern: its world isn't stepped and its scripts aren't called. It
  starts the first time you step in, or press one of its keys at the
  approach (which steps you in), and from then on carries on whenever
  you're at it, the approach included. A way after the first has no
  approach and starts on arrival. `HALL_START` (`GALLERY_START`) now
  lands stepped in, so the in-hall checks and the gallery's `cmp2.sh` run
  as before; the gallery gained `GALLERY_KEYS`, as `HALL_KEYS`. Also: `I`
  flies straight to the lectern and back (it had gone out to the aisle
  and in again), as the gallery's always did.
- **Done (2026-11-24): the spaghetti sort,** the bead sort's second way
  (`Tab`, `BS_WAY=spaghetti`; `bead-sort.lua` hands over to
  `spaghetti-sort.lua`, which runs on its own too). A. K. Dewdney's
  (*Scientific American*, June 1984): a number n is a printed rod 8 mm
  across and 30 + 12 n mm long (so 0 has one); the hand drops each into a
  rack (a base that levels the feet, a notch for each foot, a comb with
  slots open toward you) where it stands upright; a palm, a board on a
  slider up a post, is lowered by the slider's motor, and the rod it
  touches first, read from the contacts after every step, is drawn out
  toward you and laid in a row in front (drawn: it leaves the simulation),
  and the palm goes on down. The rods keep their colours, so the row comes
  out sorted colours and all (the lectern's second page sets this against
  the bead sort's mixed beads). Slate: the numbers as cut, as taken, what
  the hands do; digits under the slots and at the laid rods' ends. The
  tour (the bead sort's three lists) passes at frame 4322; sweeps of 23
  lists (palm 0.5 to 10 cm/s, friction 0 to 1.2, 300 and 1200 steps a
  second, two seeds) none wrong; the palm stops 0.08 to 0.18 mm above each
  top. `BS_TILT` (the palm out of level) fails from 3 degrees, as the
  geometry says (2.8: its low end grounds on the comb before a short rod
  at the far end). Found on the way (FINDINGS section 7): rods meant to
  lean on the comb stood up on their own or leant sideways (now held
  upright at both ends); in the hall `eachContact` named the palm wrongly
  (section 5: a bpp fault, fixed in a second patch, C++: rebuild bpp). The placard is now THE BEAD AND
  SPAGHETTI SORTS (100 cm, the widest); a lectern card of three pages;
  MANUAL section 8 with figures (`manual/make-figures-spaghetti.py`) and
  a screenshot; ten printed parts and ten rods (`make-stls.sh`), all
  watertight, under 200 mm, none overlapping but glued faces. check-all
  has two more lines. **Not seen by William in the GUI yet.**
- **Done (2026-11-25): the slide adder** (MACHINES.md 7, west 4), with its
  second way, subtracting (`Tab`, `SA_WAY=subtract`). Troncet's
  arithmographe and the Addiator, upright and at 8 mm a step: six printed
  bands of 21 pegs on sliders behind a cover whose slots are joined by a
  channel along the top (the carry hook) and one along the bottom (the
  borrow); a zeroing bar under the bands' feet. The stylus is a body (a
  ball among the pegs, a ball in the slot) moved by a hand's limited force
  toward its target; the operator, a coroutine, reads the windows (red or
  not), makes a person's moves, and feels a band that won't move (a 9 that
  won't take a carry, a 0 that won't lend, the channel's end). Tours: 47295
  + 85358, 99999 + 1, 1889 + 2026 (frame 5527); 132653 − 85358, 100000 −
  1, 853 − 4729, which shows the complement, 996124 (frame 5033). Sweeps of
  23 sums each way (hand 2 to 15 cm/s, friction 13 to 60, the hand's force
  1.2 N, 600 and 1200 steps a second) none wrong; 300 steps a second, a
  band's friction under its weight, and a hand too weak to lift a band
  fail, each for a reason found (FINDINGS). Placard THE SLIDE ADDER; two
  lectern cards of three pages; MANUAL with figures
  (`manual/make-figures.py`) and a screenshot; nine kinds of printed part,
  all one watertight solid, under 200 mm, none overlapping at either end of
  their travel. A covered bay for the linkages (MACHINES.md 8, east 4)
  faces it, so that everything after moved one row on, each on its own
  side (bay numbers changed in the READMEs, manuals and PDF subtitles).
  **Not seen by William in the GUI yet.**
- **Done (2026-11-26): the linkages** (MACHINES.md 8, east 4, facing the
  slide adder), three ways (`Tab`, `LN_WAY`): Peaucellier's inverter
  (arms 15.052, rhombus 11.25: OP × OQ = 100; P set at x from 5 to 9, Q
  read at 100 / x), his straight line (P on a crank whose circle passes
  through O; Q's pen dots x = 100 / 7), and a slotted-lever multiplier (the
  b carriage at 6 tilts the lever, the bridge at 4a carries the cross
  carriage: a b / 2, its scale marked double). Every bar, carriage, block,
  the lever and the bridge a body, every pin a hinge, every slot a slider;
  the board lies flat. Built on the Walker Room's rules (William's
  suggestion: planes 7 mm apart, hubs, stiff hinges and solver iterations)
  and one found here: a hinge's two points must be at their own planes
  (16% off became 0.04%). Tours: x = 5, 6.25, 8, 9 (frame 826); the crank
  ±80° and back, the pen 0.003 mm off at most (frame 658); 3 × 4, 2.5 ×
  2.5, 4.5 × −2, 5 × 5 (frame 1147). Sweeps of 24 settings (21 for the
  line) at 20, 40 and 80 iterations, 300 and 1200 steps a second, and a
  fast hand: none wrong; 10 iterations fail the multiplier and the line.
  The line first failed at its turns, the hand reversing at once: the
  crank's motor now ramps. Placard LINKAGES THAT COMPUTE; three lectern
  cards of three pages; MANUAL with figures (`manual/make-figures.py`)
  and a screenshot; twelve kinds of printed part (the lever and bridge in
  halves), each one watertight solid under 200 mm. check-all has six more
  lines. **Not seen by William in the GUI yet.**
- **Added (2026-11-27):** three machines to MACHINES.md, at William's
  word: the linkages that write (9), Jaquet-Droz's Draughtsman and Writer
  (29), and William's writing cam (30); rows after each moved on one (the
  list has 51).
- **William's writing cam (2022; MACHINES.md 30), as read from his code**
  (his code is kept in `exhibits/WritingCam/source/`, its README says
  which folder is which; `cam.zip`: the `New` folder's `myeval.c` and genetic algorithm, and
  `New2D/V3`, which made the printed cam, 87 x 96 x 21 mm). One turn, 628
  steps of 0.01 radian. The cam's rim is `camh` (radius camh/2 mm), its top
  a ramp out to height camv/2 - 10 mm at the rim. A yoke through the cam's
  axis, riding the rim on both sides, sets x = camh - 60; the top sets
  y = camv + 60; together a point P1 = (camh - 60, -(camv + 60)) in his
  units (y down), the cam's axis at (-60, -60) from a fixed pin O. An arm
  through O and P1 carries the pen 50 beyond P1: pen = P1 + 50 P1/|P1|.
  So P1 = pen (1 - 50/|pen|): any word gives its cam in closed form (his
  GA cams follow the word's path, not its timing, and are smooth enough to
  follow). How the height reaches P1 and how the arm meets it (2026-12-01,
  from William's photos and video; `exhibits/WritingCam/BUILD.md`): the
  arm is a black slider in an upright square column hinged at its foot
  (the hinge is O); a counterweight on the hinge keeps the column on the
  cam's rim (x, by tilt), and a toothpick from the slider rides the cam's
  top edge (y, by slide); the pen would sit at the slider's top, drawing
  on upright paper. Its point: the whole word stored in one 3D-printed
  object (the two flat cams of item 8 are the usual way, built as the
  contrast). William: the design can be improved, still as one part
  (BUILD.md: rollers, a spring or grooved cam, followers that don't
  disturb each other, the pen on a lever over a flat table, a lift from
  a third surface, less magnified play, a moving paper). The `zzz.stl` he sent first
  is `2D_CAM`'s, an earlier design these formulas don't fit.
- **Done (2026-11-28): the linkages that write** (MACHINES.md 9, west 5),
  William's idea and his synthesizer (writing-machines' `synthesis/`:
  his `linkage_native.c`, with a warm start, a result for every size and
  `LK_BOUND` added). Type a letter: each pen's linkage goes on the board,
  one crank turns once, the others kept in step (each crank's hinge drives
  it to the first's angle: Bullet's gear constraint slipped 114 degrees),
  and every pen draws its stroke; each turn is checked against the search.
  One linkage can't draw a letter with junctions (E, H, K, M, W: 5 to 13%
  off); split at them, a pen to each stroke (an L, a line, an arc), every
  letter reaches every setting: sloppy, ok, very good (every pen within
  8%, 4%, 2% of the letter's height), the cheapest split for each. The
  search's margin is 0.6 cranks (at 0.05 a dyad snapped in bpp halfway
  round), a linkage reaches at most four letter heights and moves no pin
  faster than 20 cranks a radian. Every letter at every setting drawn in
  bpp, each pen as computed (`LW_ALL=1`). The bays after it moved on one;
  the planimeter's covered bay moved before the Galton board. Three lectern
  pages, a placard, a manual with figures. **Not seen by William in the
  GUI yet.**
- **Done (2026-11-28): Kempe's reversor and adder**, the linkages' fourth
  way (Tab, `LN_WAY=kempe`): two crossed parallelograms of one shape (8
  and 4; 4 and 2) turn the arm to twice the crank's angle, and a
  parallelogram on the crank's end (6) and the arm's (3) carries a pen
  that draws 6 e^(i th) + 3 e^(2 i th). Seven bars, ten pins; the crank
  swept 20 to 160 degrees, clear of the flat shapes where a crossed
  parallelogram can unfold. The arm within 0.06 degrees of 2 th, the pen
  within 0.03 mm, at the hand's usual 40 degrees a second (the arm lags
  in step with the hand: 0.22 at 120; the check allows 0.3). The third
  lectern page tells William's cursive "Bill" by Kempe's method (about
  340 bars and braces, built). FINDINGS 8, MANUAL 5, a figure.
- **Done (2026-11-28): a study of more ways to write**, in
  writing-machines' `study/` (`STUDY.md`, its scripts and figures):
  - **One crank, pens on several links**, as William meant multi-pen:
    `synthesis/onecrank.py`. For a given linkage shape, a pen's placement
    on the letter is one linear least squares; differential evolution
    covers the rest, with a warm start and a polish. Fifteen letters come
    within sloppy from one linkage of 4–10 bars (F within ok on one
    6-bar). All 26 best linkages drew in bpp within 0.2% of the search
    (`study/onecrank-check.py`).
  - **A kit of textbook parts**: 404 bars for the alphabet at very good,
    against the search's 426.
  - **Kempe's "Bill"**: braced (Abbott 2008) and staggered, verified by
    `study/linksolve.py`, a solver that knows only bodies and pins. In bpp
    (`study/mech-play.lua`, which plays any exported mechanism) it holds
    to k = ±2 (49 bodies, within 1%; at 85 bodies it drifts 4.6%); past
    that Bullet jams, and the unbraced chain flips at
    its first flat moment.
  - **Turning arms on gears**: Bill in 16 arms (ok); the alphabet in 192
    arms (very good).
  - William's Kempe scripts are kept there too.
- **Done (2026-11-29): Daisy, against William's cam** (`study/STUDY.md`
  §5, `study/daisy/`). His cam's target, its s redrawn at his request
  (a bowed upstroke to a sharp point, the swell to the right), plus a
  return arc like the cam's own, drawn every way:
  - the cam itself 0.4% (one printed part);
  - gears 12, 30, 44 arms (7.0, 3.7, 1.7%; in bpp, `study/gear-chain.lua`,
    the same, with the turn slow enough for the fastest arm);
  - Kempe 193 and 517 bars (7.0, 3.7%); very good (751 bars) not turned
    through: its short arms' carrying parallelograms are thin slivers;
  - the kit 12, 15, 25 pens (56, 82, 128 bars);
  - a pen to each stroke, sloppy at nine linkages (42 bars);
  - one linkage, 31%.
  Pins are drawn in every linkage figure and in `mech-play.lua`; gears in
  `fig-gears-daisy.png` and `gear-chain.lua`. How a letter's separate
  cranks are tied (pulleys and belts behind the board, crossed for
  k = −1; servos in bpp) is shown in `fig-cranks.png`.
  `linksolve.run_adaptive` halves a step that doesn't converge (Kempe's
  44-arm Daisy needs it), and `kempe_chain.build(min_arm=)` leaves out
  arms too short to carry a direction over.
- **Done (2026-11-29): can the linkages be built?** (FINDINGS §8). With
  real pens, shafts from under the table (belts there), posts and pins,
  each link in its layer: straight pens leave 10/9/6 letters buildable
  (sloppy/ok/very good, the search). Bent pens (a drop, a foot under the
  links, a tip), phases between the belted cranks, the best layers:
  19/18/19. Then bent links (any shape between their pins:
  `synthesis/reshape.py`). `built.lua` builds them all in bpp, every part
  real, collisions marked red and named: 19/17/21 clean with bent links
  (19/17/18 once the bent pens' arms were added, 2026-11-30);
  every pen draws its stroke. The rest need their linkages moved.
  Lessons: set a body before adding its object (`o.body = b` then
  `v:add(o)`), or the body never joins the world; and name a dyad's
  pivot apart from the crank's (O2 was both, for the third dyad).
  Next: a search that keeps crank pivots off other strokes and checks
  each candidate's build; a smoothed cam for Daisy.
- **Done (2026-11-29): can the one-crank linkages be built?** (study
  STUDY §4.) The same check on the study's one linkage with several pens
  (`synthesis/onecrank_stack.py`, `make-onecrank-built.py`;
  `BU_FILE=onecrank-built-data.lua bpp built.lua`). Clean, bent pens:
  9 of 15 sloppy (C D I J K L Q T U), T at ok, none at very good.
  bpp counted what the search counted in all 42 builds. Bent links don't
  help: the shaft circles the crank pin in the link's own frame. Two pens
  on one linkage can meet (X), with no phase to part them.
  `stacking2.Letter` now takes any linkages (`parts`), and `ncand=0`
  gives true straight pens (one rod each; with feet, one meeting counts
  up to four times). Tab in `built.lua` now steps through all three
  modes.
- **Done (2026-11-30): the bent pen's arm.** William saw the drops
  floating in bpp. A bent pen leaves its link up to 0.8 letter heights
  from the pen's point, so the link needs an arm out to the drop, in its
  own layer. Neither the search nor bpp had it. Now the arm is part of
  the link in `stacking2.py` (checked against every vertical part),
  `reshape.py` (a bent link must reach the drop too), `built.lua` (drawn,
  and checked by bpp) and `fig_stack.py`. Everything re-run. Exhibit,
  clean with bent links in bpp: 19/17/18 (was 19/17/21). One crank: 9 of
  15 sloppy (V lost its clean build). Also: `bpp built.lua` (no `-f`)
  opens the window to watch; `-f` runs without one. The one-crank view
  starts on a letter its data has.
- **Done (2026-11-30): one crank, pens kept apart.** William, on X's two
  pens meeting at the crossing: a timing problem. Each pen's timing is the
  search's choice, but its score never looked at the pens' distance.
  `onecrank.py` now takes PENGAP (letter heights; a penalty below it).
  X, L, V, Y re-searched with it (runs in `study/onecrank-runs.tar.xz`,
  `gap/`; `onecrank_stack.choose` prefers them). Clean, bent pens: 11 of
  15 sloppy, L T Y at ok. X now within ok (3.9%) with 6 bars, and Y ok
  with 6. X's last collision: a tip 2.4 mm from the other pen's foot.
- **Done (2026-11-30): pens straight where they can be; cranks gold; the
  pens' paths drawn.** William: not every pen needs to bend (the C's
  long foot doubled back under its arm for nothing). The stacking search
  stopped at zero collisions with its random drops; now
  `stacking2.straighten` gives each pen its shortest drop that adds no
  collision (`synthesis/straighten_saved.py` on the saved layouts).
  Bent pens: exhibit 200 → 95 of 210, one crank 43 → 10 of 46, the
  collisions unchanged. `built.lua`: such a pen is one rod; cranks gold;
  each pen's path inked in black over its stroke. William saw the
  one-crank C fail in his window (41%, the shaft meeting the tip); here
  it passes, headless and in a window: not yet understood.
- **Done (2026-11-30): the overhead frame drawn; the joints measured.**
  William: the C's top bar "isn't anchored", only a little post pointing
  up. It was a post from the frame above (the search lets a post stand
  on the board or hang from a frame over all the layers), but bpp drew
  no frame. Now it does: a beam from each such post back to a crossbeam
  on two legs at the board's back corners. And bpp measures every joint
  (each of its two bodies' idea of where it is): in all 100 bent builds
  every link stays within 0.7 mm of its post or pin, so nothing comes
  loose and the collision counts stand. (The FAIL in William's window
  for that C is still open: it passes here, headless and in a window.)
- **Where one crank stands (2026-11-30; STUDY §4, "How many letters can
  one linkage draw?").** Within sloppy: 15 letters (C D F I J K L O P Q T
  U V X Y), 11 buildable (C D I J K L Q T U V Y). Several pens truly (not
  C, J, O): 12, 9 buildable. Within ok: F L O T X Y, buildable L T Y.
  Very good: O only, not buildable. The other 11 letters, 8.2–21.8% off.
  Next, if wanted: search O, F, P again with the build checked inside the
  search (the shaft must not rise through a link that circles it), and
  try X with slimmer pen parts.
- **Now: an alphabet of linkages (William, 2026-12-02).** A new
  conversation should start here. The letters are drawn by a small
  alphabet of linkages, so that a visitor says "oh, right, it's that
  linkage again; I recognize it; this is what it does". A **family** is
  one topology with one choice of ground, one link driven and one
  carrying the pen; its members differ only in their lengths. Fewest
  families first, then fewest bars, at each quality level.
  - **The rules (William):** every linkage has **one crank, driven by a
    motor**: circular motion mapped to the stroke; **no guides**: nothing
    slides along a fixed straight edge (a slide only through a collar
    swivelling on a pivot, as in Hoecken's slider). So the plain
    slider-crank and the Scotch yoke are out, and with them the yokes of
    the ladder's rungs 3 and 5. **Each crank turns at least half a turn**
    while its pen draws (else a big lever swinging a little does it), and
    **a linkage reaches at most 2.5 letter heights**. Sliders other than
    Hoecken's: held back for now.
  - **Step 1, the families (done; `synthesis/families.py`, its figure
    `fig-families.png`):** 35 that keep the rules: the arm (the pen on
    the crank: an exact arc); the four-bar (pen on the coupler, or on the
    rocker); the five six-bars, Watt I and II, Stephenson I, II and III
    (Plecnik and McCarthy's naming: Watt I binary ground, II ternary;
    Stephenson I binary ground joining both ternaries, II joining a
    ternary and a binary, III ternary), 31 families once the driven link
    and the pen's link are chosen (the exhibit's search only ever used
    one, a Stephenson III); and Hoecken's slider (the 1867 inverted
    slider-crank of William's walkers). One solver for all: every joint's
    place at the start, followed through the sweep by Newton's method,
    batched over a population; it reproduces the exhibit's four-bars and
    six-bars to 1e-8 letter heights. A member of every family played in
    bpp (`study/families-check.py`: `mech-play.lua` for the pin-jointed,
    `study/hoecken-play.lua` for the slider) draws its path within 0.8%
    of the path's size (Hoecken's within 0.07%; it needs equal light
    parts and 50 solver iterations, or its joint goes soft). Hoecken's
    line: within 0.0017% over 104 degrees, 0.043% over a half turn.
  - **Step 2, every stroke shape fitted with every family (done;
    `synthesis/fitfam.py`, results in `synthesis/famfit/`, the table
    `synthesis/famtable.md` by `famtable.py`, the best member of each
    shape in `synthesis/fig-famfit.png`):** twelve
    shapes (the line, the corner, the half circle, the C, the G, the
    ellipse; B's two bowls, R's bowl, the U, the S's halves). A member is
    searched in its own frame and laid on the shape by a similarity (an
    open stroke, its ends on the stroke's ends; a closed one, least
    squares), its pen one way over its sweep, judged as the exhibit
    judges, with the limits above, its path at most 1.15 times the
    stroke's (no doubling back), pin speed 20 crank lengths a radian,
    transmission 25 degrees (Hoecken's: its crank pin 0.05 clear of the
    collar instead; an inverted slider-crank has no dead point). 24
    families fitted (11 dropped: their pen on a link pinned to the
    ground draws only arcs, as the arm does); 100 generations and a
    short polish, a screening. **Hoecken's slider is first or near first
    on nearly every shape:** within very good the line (0.04%), the half
    circle, the C, the G (0.05-0.09%), the ellipse (0.70%) and the S's
    halves (0.42%); within ok the bowls (2.3-2.6%: its whole turn is a D,
    and a bowl is most of a D); within sloppy the U (4.9%) and the corner
    (7.0%). The four-bar: lines 0.14%, arcs, the S's halves 0.71%, the
    ellipse 1.75%, the bowls only within sloppy. The best six-bars beat
    Hoecken's only on the ellipse (0.32%), the U (3.5%), the corner
    (5.3%) and the S (0.29%). No smooth path turns the corner within ok:
    beyond sloppy it is two lines (the alphabet splits it so already at
    very good, and the bowls and U into lines and half circles). So one
    family, Hoecken's slider, might draw every stroke at every level
    (the U split at ok, the corner at ok and very good). To weigh: its
    arc members are near-degenerate (the pen near the crank pin is just
    the arm), so they may not look like its line members; the results
    are a screening; and only lines and arcs of it have been played in
    bpp.
  - **Step 3, two levels and a judge (William, 2026-12-02; started).**
    Hoecken's slider draws every straight line at every level (0.04%), so
    levels differ only on curves, and **three levels became two:
    fewest linkages and most exact.** The old max-distance measure mixed
    a line's bend with where it sat (A3 looked worse and scored better),
    so it gave way to **the judge** (`synthesis/judge.py`, `judge.md`,
    `fig-judge.png`), built from what William says the eye picks up and
    calibrated on his picks among three candidates each of D, B, E, H, S
    (`frontier.py`, `frontier.md`, `fig-frontier.png`). All in letter
    heights:
    1. **Straight lines look straight:** a stem, crossbar or free line
       bends at most **1.2%** (off its own best line, middle 80%) and
       sits within **2%** of its place, so crossbars stay centred (H, E,
       A, F).
    2. **Curves may be loose** (a person draws them many ways): at most
       **7%**. Short lines running smoothly into a bowl (D's, B's tops
       and bottoms) count as curve.
    3. **Joins look seamless:** where separate pens meet, at most **1%**
       in a smooth run, **2%** at a corner or T; a corner one pen draws
       through counts as curve.
    4. **Symmetry is enforced by construction:** symmetric parts are one
       linkage, copied (the S's bottom half is its top turned 180°); a
       symmetric stroke drawn by one linkage is fitted symmetric
       (`synthesis/symfit.py`: Hoecken's pivots on the letter's axis, the
       pen on the rod, the sweep even; William caught the U lopsided by
       7.8%; symmetric it is 6.1% off, was 4.9%).

    **Fewest:** the fewest linkages that pass, then the fewest moving
    parts (four-bar or Hoecken 3, six-bar 5, arm 1); William,
    2026-12-02: one linkage is one go, so the one-stroke L (the old
    exhibit's ten-bar) and the whole S by one Hoecken win, and the E
    takes the L's ten-bar for its stem and bottom bar, plus two
    four-bars. **The old exhibit's linkages are kept as candidates
    though they break the turn and reach rules** (William accepts it):
    the L's and E's ten-bar turns 153° and reaches 2.9 letter heights,
    the E's four-bars turn 123° and 126°, the D's four-bar reaches 3.5,
    the Q's 4.0 (one of them turning 132°). The families' own fits keep
    the limits. (Reach: the longer side of the upright box holding every
    joint and the pen over the sweep, in letter heights; 2.5 is 20 cm on
    an 8 cm letter.) **Most exact:** least curve error, then, below
    0.6% (unseen on an 8 cm letter), fewest parts.
    **William's notes for the 26 (2026-12-02):** a letter drawn whole by
    **one linkage in one stroke has an elegance**, because of time:
    show it wherever there is one; he may just pick it. And parts that
    can draw **at the same time** (the S's two arms, each its own motor)
    are nice too (not yet scored).
    **All 26 judged (2026-12-02; William likes them):** `python3
    judge.py A B ... Z` (about 5 minutes) -> `judge.md` and
    `fig-judge.png`, three pictures a letter: fewest, most exact, and the
    best one-linkage drawing, passing or not (red where it fails).
    Whole-letter fits for J U V N Z M W were added to `fitfam.py`. One
    linkage passes for C (one arm: C and G's curve are true arcs), D (the
    exhibit's four-bar), J, S, U, V (one Hoecken each), O (one arm, a
    circle 5.2% off the oval) and L (the exhibit's ten-bar); M, N, W, Z
    cannot (corners: every try loops). Only Hoecken's slider, the arm, a
    four-bar and one six-bar (Stephenson I, for the exact D, O, Q) are
    used, besides the exhibit's old linkages; 14 letters are Hoecken
    lines at both levels. Long lines running into a curve (U's, J's
    stems) stay counted as curve: William keeps the one-Hoecken J (fine)
    and U ("somewhat off, but looks reasonably like a U").
  - **Step 4, built (2026-12-02):** `built.lua` now opens the alphabet
    (`alphabet-built-data.lua`, keys 1 fewest linkages, 2 most exact;
    `BU_FILE=built-data.lua` the exhibit's three levels as before). The
    judge writes each pick's linkages to `synthesis/judge-picks.json`;
    `synthesis/make-built2.py` lays them out: a line is
    `famfit/line.jsonl`'s Hoecken member laid on it; layers and posts
    for each new pin-jointed linkage from every order tried against
    built.lua's own collision test; Hoecken's crank below or above its
    rod, its collar's post from the floor or the frame, and, the crank on
    top, its shaft down from a motor on the frame (the S's halves: the
    rod passes over the shaft, the pen over the crank). Hoecken's slider
    in bpp: crank, rod on its pin, a short collar on a post, the rod
    through it (btSliderConstraint), every part as heavy as the rod. Each
    pen is checked against its planned path, within 3% (the exhibit
    allowed its level plus 1%). `BU_ALL=1`: **51 of 52 pass, no
    collisions anywhere**; Hoecken lines and arms within 0.1-0.8%, the
    old exhibit four-bars to 2.0%. **The failure: the whole S by one
    Hoecken** (fewest): kinematically right, but 23% of the S (its bottom
    hook) falls in 10 degrees of crank, its pen 16 times its usual speed
    where the crank pin passes 3 mm from the collar; bpp lags (18.5%;
    2.4% turning four times slower with steps four times finer). Refit
    with the speed held: 6.0% at 5 crank lengths a radian (still 8.8
    times its usual speed; bpp 10.8%), 17.9% at 3. Asked William (two
    arms for the S's fewest instead, or keep it and slow its crank).
    **William's review of the build (2026-12-02), and what changed:**
    D1 now turns its whole circle (an exhibit linkage drawing a closed
    loop alone: the whole turn). O1's arm is one bar (a joint no other
    link holds gets no point on its bar). Q's tail, kinked 2 degrees in
    letters.py, is one line (lines within 3 degrees merge). R1's leg
    poked past its Hoecken bowl's bottom (which sags 1.7%): a line
    ending near a fitted curve's ink now ends on it. **Hoecken pens:**
    the fitted curve members carry the pen off the rod (B's bottom bowl
    1.1 letter heights off), so built.lua now draws the pen's bracket
    from the rod; and two rules, in fitfam.py (EVEN, COLLAR) and checked
    by the judge on every piece (`pieces.py`): **the pen's speed even**,
    no burst over 3 times its usual, and **Hoecken's pen clear of the
    collar's travel along the rod** (else the collar runs into the
    bracket). The whole S by one Hoecken fails both (refit, even: 32%
    off), so S1 is the two arms again; V refit 1.9%. **Linkages used
    again** (judge.py `reuse`): A1 is the V's linkage turned over and a
    bar; F1 the L's ten-bar turned over (stem and top bar) and a bar;
    W1 a half by one Hoecken and its mirror (2 linkages, was 4). Tried
    and failed (lines visibly wobble): M as a half and its mirror (bend
    1.1%, off 2.3%), M as two stems and a V, N as stem-and-diagonal and
    a stem, Y as a V and a stem, Z as top-and-diagonal and a bar. T
    can't use the L's linkage (its corner is 1.0 by 0.35, the L's 1.0 by
    0.6; a linkage scales only as a whole) and is two lines already.
    William: level 1 may show less accurate, not optimal design; level 2
    the optimal. BU_ALL=1: 52 of 52 pass, no collisions.
    **The two levels' rules, side by side (William, 2026-12-03):** the
    same letter, two sets of design decisions; what each buys shows.

    | | **1: fewest linkages** | **2: most exact** |
    |---|---|---|
    | aim | the fewest linkages, then fewest parts; the variety of classic linkages on view | the least error, then fewest parts |
    | linkages | any classic, each in its natural motion: Watt's linkage (its motor less than half a turn, once), Hoecken's slider, the arm, four- and six-bars, the old exhibit's linkages (their turn and reach as they are) | Hoecken's slider, the arm, the families; every crank at least half a turn, reach at most 2.5 letter heights |
    | straight lines | Watt's linkage (chosen for contrast where it ties) | Hoecken's slider |
    | curves | loose, within 7% | as exact as the families allow (below 0.6% counts as exact) |
    | for both | lines straight (bend 1.2%, place 2%); seams 1% smooth, 2% at a corner; symmetric parts copies; the pen's speed even (no burst over 3 times); Hoecken's pen clear of its collar | |

    So the exceptions are level 1's own rules, not loopholes. The help
    screen of `built.lua` says it in short.
    **Level 1's lines by Watt's linkage (William, 2026-12-02), for
    contrast:** two equal rockers and a coupler, the pen at its middle
    (`pieces.py`: the four-bar family, pen on the coupler). Neither rocker
    turns round, so **its motor turns less than a half turn, once**
    (William: "that's ok"; Watt's only). Each line's Watt's is the
    straightest within 2.5 letter heights: 0.002% (serifs) to 0.65% (the
    1.22 diagonals), its motor 20 to 60 degrees. The judge gives every
    drawing with Hoecken lines a Watt's twin; level 1 takes the twin at a
    tie, level 2 keeps Hoecken's. `synthesis/pairs.py` draws the two
    levels side by side (`fig-pairs.png`). BU_ALL=1: 52 of 52, no
    collisions; Watt's draw within 0.9% of their plans in bpp, joints
    0.2 mm. (Watt's own rule-keeping cousins, for later: a crank and a
    rod driving a rocker, the Watt II six-bar; Chebyshev's lambda four-bar.)
    Euler's count of odd points gives each letter's fewest strokes
    without retracing: 1 for C D J L M N O S U V W Z, 2 for A B G P Q R
    T X, 3 for E F H I K Y; H1, I1, K1, Y1 and the 2s are at it.
  - **Step 5, names, colours and a legend (done, 2026-12-03; not yet
    seen by William).** `make-built2.py` writes each linkage's `family`
    (with `variant` for a six-bar and `old` for the exhibit's own) into
    `alphabet-built-data.lua`; nothing else in it changed. Families by
    topology, as in step 1: **blue Hoecken's slider** (73 of the 130
    linkages over both levels), **green Watt's linkage** (34), **gold the
    arm** (14: it is a crank and nothing else, so it keeps the cranks'
    gold), **purple the four-bar** (3, all the old exhibit's: D's and E's),
    **orange the six-bar** (3, all Stephenson I), **brown the ten-bar** (3,
    the old exhibit's: L's, and E's and F's stem). The old exhibit's
    linkages are coloured by what they are, a four-bar or a ten-bar, and
    named "(the old exhibit's)". Every crank stays gold, posts and collars
    grey. `make-legend.py` holds each family's name, colour and line and
    writes `legend/families.lua` (with a `.nomenu`) and the legend's
    pictures, only for the families the data uses. **The legend** is a
    card on a stand at the board's back edge, leaning back 15 degrees to
    the visitor: on the left the title, the level, the name of the linkage
    drawing now (big, over a bar of its colour) and "linkage j of n"; on
    the right a row a family, lit with a pointer while one of its
    linkages takes its turn, plain where the letter has one, dim where it
    has none; when the letter is done, "The letter is drawn". The status
    line says the same ("B, most exact: linkage 2 of 6, Hoecken's
    slider"), and the console and log name each linkage's family. The
    camera stands back a little to take in the legend (only with family
    data; `built-data.lua` and `onecrank-built-data.lua` keep their colour
    a linkage, no legend, the old camera). The help text lists the
    colours. `BU_ALL=1`: 52 of 52 pass, no collisions, pens within 1.0%,
    joints within 0.47 mm (colours only: the physics is as it was).
    In software drawing here, bpp's light brightens a card's picture: the
    first dim ink (a light grey-brown) vanished, so the legend's inks are
    dark; William's screen may show the card darker than ours.
    **William, 2026-12-03:** the planned strokes under the ink, tan, hard
    to see: now grey (no family uses it; sky blue and orange were tried
    and looked like Hoecken's rod and the six-bar) and 0.7 cm wide, so it
    shows round the black ink. Asked why "the arm": step 1's name for the
    family whose pen is on the crank itself; renaming it "the crank" is
    open, his call.
  - **Cursive the same way, steps 2 and 3 (done, 2026-12-03; William
    chose it before the hall exhibit; STUDY §6, "The alphabet of
    linkages' way").** The same Hershey letters and tree of 274 pieces
    (`cur2.tar.xz`), each piece fitted one way under fitfam.py's rules
    (`synthesis/curfit.py`, into `curfit/`). All 24 families on every
    piece was about 100 hours, so (William's choice) Hoecken's slider,
    the four-bar and the arm on every piece (822 fits, 2.3 hours), then
    three six-bars (the best on the capitals' curves) only where one
    could change a most exact pick (228 fits, 2.5 hours). Watt's linkage
    on pieces within 2% of their chord; the old exhibit's pens kept as
    level-1 candidates (William: yes, as for the capitals).
    `synthesis/curjudge.py` judges every cut of each tree by the
    capitals' rules (curves 7%; the font's straight strokes bend 1.2%,
    placed 2%; seams 1% at a halving, 2% at a cusp; floor 0.6%):
    `curjudge.md`, `fig-curjudge.png`, `curjudge-picks.json`. **Level 1:
    65 linkages, 173 moving parts, all within 6.3%; level 2: 110
    linkages, 334 moving parts, all within 0.94% (median 0.55%).** The
    old exhibit's way: 80 pens, 306 moving parts at 8%; 161 pens, 595 at
    2%. The one-way pen does it (out and back, a coupler curve draws a
    fat loop). Hoecken's slider is 87 of level 2's 110; level 1 mixes
    Hoecken's, four-bars, arms, Watt's (the t's cross and lead-in, the r's lead-in),
    two six-bars and one old eight-bar (the a's bowl). **Whole by one
    linkage: c (1.6%), e (1.1%), o (one Watt I six-bar, 5.8%)**; the other
    one-stroke letters 9.8-30% (a loop crossing itself is beyond one
    coupler curve). Six-bars changed b, h, k, z (level 2) and o, x (level
    1). Not done: the other 21 six-bars on cursive; dots and crosses
    joined (pen lifts); words. Seen by William in the figure.
  - **Cursive in built.lua, step 4 (done, 2026-12-03; William: "the
    command line way never works", so in bpp's window).**
    `synthesis/make-curbuilt.py` lays the picks out as make-built2.py
    does the capitals (the a's old eight-bar from the old search's
    mechanism by `onecrank_stack.parts_of`) into
    `cursive-built-data.lua`. **To watch: `BU_FILE=cursive-built-data.lua
    bpp demo/WyomingWill/BabbagesHall/exhibits/LinkagesWrite/built.lua`**,
    then A-Z for a letter (built.lua finds the lowercase ones), 1 and 2
    the level, Space again. The legend reads both data files
    (`make-legend.py`): cursive adds Watt I six-bars and the old
    exhibit's eight-bar. `BU_ALL=1`: 52 of 52 pass, pens within 1.3%,
    joints within 0.32 mm; collisions in the d's level 1 (2), the o's
    six-bar (2) and the z's (1), all planned, and the i's and j's dots
    (1 each: the arm's pen circles 2.30 mm from its own shaft, 2.40
    needed). check-all has a line ("Cursive, built"). **Found laying
    them out:** fitfam.py checks Hoecken's pin clear of its collar at 48
    samples, and five picked pins passed within 0.014 between them;
    curjudge.py now traces at 480 steps and drops a linkage lost there,
    and the judge changed eight letters' picks (mostly a four-bar for a
    Hoecken's at level 2; totals unchanged; STUDY §6). The capitals'
    80 family linkages traced at 720 steps: none lost. Also:
    `study/findbpp.py` finds bpp for `cursive-check.py`,
    `families-check.py` and `onecrank-check.py` as check-all does
    (William's `release/bpp` wasn't found). At level 2 the linkages are
    small beside the board (the camera framed for the capitals' reach):
    the mouse wheel brings them closer. Not yet seen by William.
    **After that, in no set order:** a buildable exhibit for west bay
    5 (covered since 2026-12-04, below); William's list below. Also open: a level-1 S by one linkage needs a
    linkage whose pen moves evenly (one Hoecken can't: 32% off).
  - **How to rerun (each a few minutes):** `python3 judge.py A B ... Z`
    (about 15 minutes with the Watt's twins) writes judge.md,
    fig-judge.png and judge-picks.json; `python3 make-built2.py` writes
    alphabet-built-data.lua; then, from the folder above, `python3
    make-legend.py` the legend; `python3 pairs.py` fig-pairs.png; `BU_ALL=1
    BU_LOG=log bpp -f built.lua -n 600000` checks all 52 (52 pass).
  - **William's list (for later):** (1) sometimes several linkages may
    draw a letter at once, each driven on its own, collisions not a
    concern; (2) show how a linkage is built up, top down or bottom up;
    (3) when a letter's next linkage is of the same family, drag it into
    place and change its lengths (M, W, N, I would be good at that).
  - (B's bowls at sloppy, a case of it: the top's 6-bar, changed by at
    most 1.6% of its size, draws the bottom within 6.3%, where the search
    gave it a 10-bar.)
- **Next: the plan for the linkages that write (William, 2026-11-30).**
  (Before the alphabet of linkages, above; still the list of what else
  to do.)
  **The theme that ties it together (William, 2026-11-30): the same
  writing, done again and again, each time with one more kind of part,
  and how much simpler it becomes.** Each step a possible exhibit, all
  measured alike in bpp (parts, accuracy, what it needs: pen lifts, slow
  turning, sliding friction; and buildability):

  | step | parts allowed | what it shows | Daisy so far |
  |---|---|---|---|
  | 1. Kempe | bars and pins only | any curve can be drawn, at enormous cost | 193 to 517 bars (solver) |
  | 2. a kit of bars | a few standard bar designs, sized | standard parts beat a universal recipe | 128 bars, 25 pens (on paper) |
  | 3. bars + sliders | adds straight guides | lines become trivial (a slider-crank, exact, three parts); sums become stacks of yokes | to do |
  | 4. gears | adds gear trains | a Fourier series in brass, an arm to each frequency | 44 arms, 1.7% (bpp) |
  | 5. gears + sliders | Scotch yokes on a gear train | Kelvin's tide predictor (MACHINES.md 34), drawing in two channels | to do |
  | 6. cams | one shaped part | the whole word in one shape: William's cam, its two-flat-cam form | 0.4% |

  And beside it, the history: Jaquet-Droz's and Maillardet's cam stacks
  (item 9). One thread runs through all of it, **where the drawing is
  stored**: in hundreds of bar lengths, in gear ratios and arm lengths,
  in one shape. Each step stores the same picture more compactly. The
  items below are steps on this ladder or the means to them (the exact-
  lines kit and Hoecken's slider in 2 and 3, the yokes in 3 and 5,
  taking turns and pen lifts, buildability everywhere). The study so far
  (writing-machines' `study/STUDY.md`, its Daisy comparison) is a
  first draft of it.

  The items, in William's order, with what came up beside them:
  1. **One linkage with several pens: set aside.** Written up in
     `study/STUDY.md` §4 (15 letters within sloppy, 11 buildable).
  2. **Cursive done the exhibit's way: done (2026-12-01; STUDY §6).** A
     cursive a to z from the Hershey "scripts" font (public domain), each
     letter with its lead-in and exit so letters join, smoothed, the l 1
     tall (`synthesis/cursive.py`). Each letter's pieces a tree (strokes,
     pieces between cusps, halvings at the sharpest bend), every node
     searched with one pen (`cursive_search.py`, 274 nodes, about four
     hours on two cores), the cheapest cut for each tolerance
     (`cursive_pick.py`). **Every letter reaches every setting:** 80 pens,
     386 bars at sloppy; 114, 516 at ok; 161, 756 at very good (the
     capitals: 66, 314; 69, 336; 75, 426). Mostly four-bars (120 of 161 at
     very good). As one pen a whole stroke is 0.2-50% off (median 7.9%):
     out and back over a loop, a coupler curve draws a fat loop. All 355
     pens played in bpp (`study/cursive-check.py`): within 0.007 of the
     search; three sloppy pens drift to 8.1-8.4%. Not done: Daisy through
     the same tree, the build check and `built.lua`, pen lifts.
  3. **Kits, made real.** Every capital has a kit solution on paper (STUDY
     §1: 404 bars at very good, 79 pens; each part type a real design,
     exact or within 0.25%). Daisy needed only the same part types (25
     pens, 128 bars, within 2%; STUDY §5), so William asks: **is there one
     universal kit for capitals and cursive?** Then make the kits real:
     design every piece's part, run it in `study/linksolve.py` and in bpp,
     put the letters (and Daisy) in `built.lua`'s form and through the
     build check. Today the kit is a fit and a bar count; nothing of it
     has been assembled or played (`kit_daisy.py`, `kit.py`).
     **And in the kits (William, 2026-11-30):**
     - **An exact-lines version.** Peaucellier-Lipkin (8 bars: 7 moving
       and the frame) and Hart's inversor (6, the fewest for an exact
       line), each with its driver: their input swings far (Hart's about
       +-130 degrees), so one crank needs a six-bar in front, about 10
       bars a line (STUDY §1). An A by three of them, about 30 bars,
       against the kit's 16 (Chebyshev 6 + 6, a flat arc 4); exact but
       invisible on paper (0.25% of 8 cm is 0.2 mm). A showpiece, and
       Kempe's 1877 lecture "How to Draw a Straight Line" is built on
       Peaucellier.
     - **Hoecken's linkage, slider form, in place of Chebyshev's.** A
       crank pinned to a rod that slides through a swivelling collar, the
       pen further along the rod; a crank-rocker rocks the crank over the
       straight part only, as the kit does with Chebyshev's. Worked out
       (2026-11-30): with the collar 1.88 a from the crank's pivot and the
       pen 8.25 a along the rod, a 104 degree swing draws 3.40 a within
       0.004% (Chebyshev's: 0.25%); 4 moving bars and a collar against 5
       moving bars. Turning fully, the straight part lasts about 180
       degrees within 0.22%, then a curved return: the D (Hoecken's is a
       cognate of Chebyshev's lambda), usable with a pen lift (item 5).
       The rod is long (about 2.5 letter heights for a line of one).
     - **Sliders in the kit at all** (William: they may cut the parts a
       lot). The plainest: a pen on a block in a straight guide, pushed
       by a crank and a connecting rod (a slider-crank), draws an exact
       line with three parts; a Scotch yoke gives an exact sine. A slider
       on a turning arm, or two crossed guides, may make arcs and curves
       cheaply too. Find what a kit with sliders needs for the capitals,
       Daisy and the universal kit, against the bars-only kit (404 bars,
       79 pens at very good). Bullet has slider constraints, so bpp can
       play them; print: friction and play to check.
  4. **More on buildability.** The check inside the search, not after it:
     the remaining collisions are mostly where crank pivots sit (a shaft
     rising through a link that circles it; a stroke over another
     linkage's pivot), which no stacking fixes. Also the physical rest:
     motors and belts under the table, footprint, joint slack (bpp shows
     up to 0.7 mm) against printed parts, part sizes (X misses by 0.4 mm).
  5. **Separate linkages taking turns:** done for the capitals in
     `built.lua` as a plain swap (2026-12-01; FINDINGS §8): one linkage
     on the board at a time, each stacked alone, every pen straight
     (`synthesis/stacking_turns.py`). After William looked: each crank
     turns only as far as its pen needs, start to end, not out and back
     (46% of a turn on average); what an earlier linkage drew is left
     out (B's middle bar; B very good's fifth linkage not built); posts on
     the floor where they can (53 of 327 hang, were 241); a speed slider
     (physics steps a frame, 10 to start). 23/23/23 letters clean (were
     19/17/18); in bpp all 78 draw, joints within 0.62 mm, the counts
     match the search. Left: B S U at sloppy and ok (a pen over its own
     crank's shaft), D G S at very good (a pen past its own pin). Not
     yet: the hall exhibit (`linkages-write.lua`, all at once), the
     cursive letters (William: if he likes the capitals'), the swing-up
     hinge. Asked, not done: B's bottom bowl at sloppy is a 10-bar where
     the top is a 6-bar; the top's 6-bar, changed by at most 1.6% of its
     size (a warm start), draws the bottom within 6.3% (sloppy: 8%).
     The plan as it was:
     **Separate linkages taking turns,** in place of all drawing at once,
     held in step. Ways: a pen lift for each pen (a cam on the shaft); or
     (William) **the linkage that is done swings up sideways on a hinge,
     and the next swings down and draws.** Either lets linkages share the
     space they never use at once, and a pen could draw on the way out
     only (today each pen goes out and back, inking its stroke twice).
     The cost: a turn as long as the letter's strokes.
  6. **A smoothed cam for Daisy** (William, asked 2026-11-29).
  7. **Kept, not parked:** the gear chains (Daisy within 7.0, 3.7 and
     1.7% in bpp with 12, 24, 44 arms; second only to the cam; Bill in
     12, 16, 20 arms) and Kempe's linkages (Bill braced, 265 bars, exact
     in the solver, in bpp to 49 bodies; Daisy 193 and 517 bars in the
     solver, very good not proven, not yet in bpp).
     **Kempe with sliders?** (William, 2026-11-30.) Kempe's construction
     spends most of its bars on reversors, translators and additors:
     parallelograms that carry angles and add vectors. Sliders may do
     these with far fewer parts: a Scotch yoke turns a gear's rotation
     into an exact cos term, and yokes stacked one on another add their
     strokes exactly, so x(t) and y(t) as sums of cosines (the gear
     chain's Fourier terms) become two stacks of yokes on one gear train:
     a two-channel Kelvin tide predictor (MACHINES.md 34, which sums with
     a cord over pulleys). Look up what is known of Kempe's universality
     with prismatic joints before building; then count parts for Bill
     and Daisy against Kempe's 265 and 517 bars and the gears' 44 arms.
  8. **The two-flat-cam version of William's cam** (William,
     2026-11-30): the hobbyists' way to write a word, built as **the
     contrast** to his: his point is that one 3D-printed object can hold
     it all. Flat cams have a real advantage: **they stack**, as the
     Jaquet-Droz automata show (the Draughtsman's 12 groups of three, the
     Writer's 120 cams, a group of three a letter, the stack shifted to
     bring one group under the levers). William (2026-12-01): his cam was
     meant to be novel, not to beat that; **perhaps his 3D cams can be
     stacked too.** Ways to try: crowns stacked on one shaft, spaced by at
     least the top edge's relief, the stack lifted (as the Writer's
     wedges lift his) to bring one crown under the followers; or crowns
     nested one inside another, of different radii, the followers moved
     between them. Each crown a letter or a word: a programmable
     one-part-a-letter writer.
     **Or flip it: a grooved cylinder** (William, 2026-12-01, after
     Edison's phonograph cylinder). One smooth groove cut round a
     cylinder, moving sideways along the axis and in and out in depth:
     the sideways path one coordinate, the depth the other. A stereo
     record's groove does just this for two sound channels (Edison's
     cylinder: depth; Berliner's disc: sideways; stereo: both). More
     grooves above and below, each a word or a set of letters. Thoughts
     from the discussion:
     - the groove holds the stylus both ways sideways (no weight or
       spring for that coordinate); the depth still needs light pressure,
       unless the groove is undercut like a T-slot;
     - the cylinder's surface passes the stylus faster than a crown's
       edge, so the same letter has gentler slopes: smoother following,
       less wear (the diameter is the control);
     - **as one helix**, like the phonograph's, the stylus drifts along
       the axis steadily: that drift can be the writing's progress along
       the line, his software's moving paper built into the geometry, and
       a text can run for many turns; (William liked this best.) To work out for
       the helix: **line breaks** (one helix is one long line: either the
       groove jumps back sideways once a line, a carriage return in the
       groove, or each line is a ring of its own); **spacing** (the pitch
       wider than the letters' sideways swing, or neighbouring turns cut
       into each other); **lifting the pen between words** (depth is
       already one coordinate, so a third feature: depths beyond any
       letter's range that trip a lift, or a second track beside the
       groove, or a change in the groove's width);
     - rings stack naturally (the Writer's way: shift to the track),
       spaced wider than the sideways swing; a cylinder prints well;
     - to work out: the stylus tip's radius limits the tightest curve;
       the groove's slope against the surface speed (its pressure angle)
       limits how fast a coordinate can change; two levers or a
       pantograph from the stylus to the pen. In bpp, first drive the
       follower from the groove's mathematics, as the cams are modelled,
       before any contact physics.
     It is step 6 of the ladder taken further (one part holding a whole
     text), and brings the phonograph into the hall's story of where the
     drawing is stored. The same
     information as his one cam (30, below: its rim `camh` sets x, its
     top `camv` sets y; the profiles are in `study/daisy/`), put on two
     flat disk cams on one shaft, one for x and one for y, each with its
     follower and lever (or a pantograph) moving the pen. Build it for
     Daisy in bpp, and compare it with his one cam and the gear chains.
     His software can also move the paper (see item 9's notes), so the
     pen's field can be small and the word long.
  9. **Later, an exhibit of its own: the writing automata** (MACHINES.md
     29): Jaquet-Droz's Draughtsman (first: one picture, one set of
     cams) and Writer (his programme wheel), and with them Maillardet's
     automaton (added 2026-11-30). Cams code the hand across and down,
     a third lifts the pen. Items 6 and 8 lead into it. And their sister
     the Musician (added 2026-11-30, William): her arms, hands and fingers
     press the keys of a real organ in five tunes, her chest moves and her
     eyes follow her fingers. What drives her fingers: a pinned drum,
     with cams for her arms and body (the second video, below).
     **Notes from William's video** (2026-11-30: Talia Films' documentary
     by Philippe Sayous, part 1 of 4, "La naissance des androïdes",
     youtube.com/watch?v=1VanT5HZOpI, with an English transcript; parts
     2-4 should open the mechanisms):
     - The Writer, about 70 cm: up to 40 letters or signs, "under
       dictation or through a program", lines aligned and spaced. **His
       paper moves while he writes**: the hand forms each letter in a
       small field and a carriage spaces the letters and lines. (A design
       for us too: a letter's movement, and a separate paper advance.
       **William's cam software already moves the paper** (William,
       2026-11-30), in `cam.zip`: `paper = (maxx - minx)/628`, the
       paper's horizontal speed a step (`evolve*/myeval.c`, `New/myeval.c`
       line 92), so over a turn's 628 steps the sheet slides the word's
       width, and `pivots[0].x += paper` moves the mechanism along by it
       each step: the cam makes only the pen's motion against a steadily
       moving sheet, a far smaller field for a long word. The printed
       Daisy cam has it off (`New/myeval.c` line 262, `paper = 0.0`). Use
       it for his cam, item 8's two flat cams, and these.)
     - The Draughtsman: **his paper stays still**, the hand covers the
       whole picture, in three passes (main features; finer lines and
       shading; corrections); he blows the dust off. Louis XV, Louis XVI
       with Marie-Antoinette, his dog ("Mon toutou"), and Cupid driving a
       butterfly.
     - The Musician (1773, by Henri-Louis, who composed her five airs):
       a separate organ, its keys pressed by her fingers; in a close-up
       (15:06-15:15) her open hand shows small levers and wires inside,
       **each finger moved by its own linkage through the hand**. What
       stores the music is not shown in part 1.
     - Seen briefly (8:28-8:36): the Writer wound by a crank in his back,
       and the back opened on a tall metal column of levers.
     **Notes from William's second video** (2026-11-30: "Restauration des
     automates de Pierre et Henri-Louis Jaquet-Droz", youtube.com/watch?v=
     IeTOqDb-86s, 18 min; the restorers open all three; German and English
     subtitles in the picture, read by OCR; noted here in our words):
     - **The Draughtsman** (Henri-Louis with Leschot, begun 1772, two
       years): **36 cams in 12 groups of three**; three levers ride them,
       one each for up-down, left-right and the pencil's pressure. A group
       (8 cm across) gives 20-40 strokes; after each full turn the stack
       steps up one group, 12 times. Ruby tips on the followers. A fusee
       gives 5 minutes. Two clock movements, top and bottom, hand control
       back and forth (one stops as it starts the other). The eyes are
       linked to the cams; bellows in the head blow the dust off.
     - **The Musician** (Henri-Louis, 1772-1774; just under 1.5 m): her
       **fingers are a pinned cylinder**: two parts, one a hand, five hooks
       above each (a finger each), 25 rows of spikes; the spikes lift the
       hooks, rods up through the elbow end under the palm on levers that
       raise the fingers (hinged at the first knuckle). **Ten cams** move
       the cylinder sideways and so the forearms; one more rocks the body.
       **Three motors**: one for her waiting life (breathing, head, eyes,
       body; over an hour), a strong one with two fusees for arms and
       fingers, and a barrel without a fusee turning a set of cams for
       her curtsy after each tune.
     - **The Writer** (Pierre with Leschot, 1768-1772, the oldest):
       **120 cams; each of three levers works 40 of them** (height, width,
       depth), so **each letter is a group of three cams**, a cam 0.7 mm
       thick. A **programme disk of 40 thin wedges** spells the text (40
       signs, 4 lines; a wedge may also be an action, as dipping the pen);
       a wedge's height (the tallest only 6.28 mm, says the German) lifts
       the stack so that letter's three cams meet the levers. The card
       holder moves the paper along the line and to the next. Fusee, 5
       minutes; it stops and starts between letters. The eyes follow the
       pen through levers.
     - **For the plan:** the Writer is a kit of letters stored as cams and
       chosen by a programme: the top of the ladder, and a design for a
       programmable William's cam (a three-cam set a letter, a selector, a
       moving paper). The Musician's pinned drum is a second store, for
       on-off actions (a finger up or down) rather than paths.
  Then William's writing cam (30), when he has looked at his model.
- **Settled (2026-10-21):** William has tried the Pascaline (the mouse and
  the keys) and it works well; the stylus collision he thought he saw
  wasn't one. Euler's Gallery keeps its own tables as they are; the exhibit
  standard is the hall's. The Rec Room's camera flights look good, the
  top-down table view included.
- **Open, for later:** POV-Ray finds textures only with `+L` the bpp folder
  (their paths are relative to it): Jakob has it. A printed detent
  (`detent.stl`, 1.2 mm leaf) would test the stiffness worked out from PLA;
  William will print one some other time.

## 8. Opening message for the next chat

> Clone github.com/bullet-physics-playground/bpp, check out the branch
> test-harness, and read demo/WyomingWill/BabbagesHall/HANDOFF.md, then
> MACHINES.md and README.md there. Build bpp as described, and run
> tools/check-all.sh before each patch (it runs the lines the patch's
> changes reach). For the linkages that write's searches and studies,
> also clone github.com/WyomingWill/writing-machines beside bpp (its
> README.md sums up every experiment; BPP_DIR=/path/to/bpp lets its
> scripts write the exhibit's data into bpp). Continue with HANDOFF.md
> section 7: the exhibits (William is walking through the hall one
> exhibit at a time, 2026-12-11 on: ask which is next; Schickard's
> calculating clock was built last, 2026-12-14, its Napier's cylinders
> still to come), and the
> alphabet of linkages, after cursive in built.lua (step 4 for cursive,
> BU_FILE=cursive-built-data.lua), if that thread is yours (if not, don't
> touch LinkagesWrite). Deliver each step as a git format-patch on
> test-harness (bpp) or on main (writing-machines), whichever it changes,
> authored William M. Spears <williammspears@gmail.com>, with the trailers
> Co-Authored-By (Claude) and Claude-Session (the chat's link), with its
> documents and PDFs, and the git commands.
