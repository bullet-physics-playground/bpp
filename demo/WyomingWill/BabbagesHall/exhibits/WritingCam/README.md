# Spears's writing cam (MACHINES.md 30)

William M. Spears's cam (2022): one printed part that writes a whole word in
one turn. Its rim pushes a yoke sideways and its top surface lifts a
follower; together they place a point on an arm that swivels and slides
through a fixed pin, and the pen at the arm's end writes "Daisy". The
printed cam is 87 x 96 x 21 mm.

How he built it, from his photos and video: `BUILD.md`. How it works,
as read from this code: HANDOFF.md, "William's writing cam
(2022; MACHINES.md 30), as read from his code". In the linkages' study, its
profiles are compared with gears, Kempe and the kit
(writing-machines, `study/STUDY.md` §5 and `study/daisy/`: https://github.com/WyomingWill/writing-machines).

## `source/`: William's code, as he sent it (`cam.zip`)

Only the sources and data are kept: the C code, headers, Makefiles and run
scripts, the cam profiles (`camh*`, `camv*`), `best_result*`, his NOTES and
MeshLab scripts, and the printed cam's STL. Left out, because they are made
again by building or are pictures: compiled programs (`a.out`, `*.o`),
animation frames, `.gif`, `.avi`, `.mkv` and the G-code (621 MB in all).

| folder | what it is |
|---|---|
| `New/` | the genetic algorithm that evolves the two profiles for a word (`myeval.c`: the evaluation; `ga.c`, `cross.c`, `mutate.c`, `select.c`, `fitness.c`) |
| `New2D/` | the profiles made into a printable cam: a point cloud from C, then MeshLab (`NOTES` gives the steps), `daisy_cam.stl` |
| `New2D/V3/` | **the version that made the printed Daisy cam**; its `camh`, `camv` are the study's (writing-machines' `study/daisy/`) |
| `2D_CAM/` | an earlier design (its `zzz.stl` doesn't fit the later formulas) |
| `Closed/`, `Closed1/`, `Daisy/`, `evolve/` to `evolve11/` | earlier stages and experiments |

**The paper can move.** `paper = (maxx - minx)/628` in `myeval.c` (`New/`,
line 92; and the `evolve*` folders) is the paper's horizontal speed a step:
over a turn's 628 steps the sheet slides the word's width, and
`pivots[0].x += paper` moves the mechanism along by it each step. The cam
then makes only the pen's motion against a steadily moving sheet, as
Jaquet-Droz's Writer does. The printed Daisy cam has it off (`New/myeval.c`
line 262: `paper = 0.0`).

(The repo's top `.gitignore` skips files named `Makefile`, which bpp's own
build makes; the 13 here were added by name.)
