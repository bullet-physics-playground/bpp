# Schickard's Calculating Clock: a manual

`MANUAL.pdf` beside this file is a typeset copy of it. In Babbage's Hall,
press `F1` at the calculating clock to open it.

How to add and take away on the adding machine of Wilhelm Schickard's
calculating clock of 1623, how it carries by itself, what 999,999 + 1 asks
of the hand, and what goes wrong. Then the exhibit in the hall, and making
one.

The pictures of the machine are OpenSCAD's drawings of the printed parts
(`parts/schickard.scad`). The pictures of a carry are drawn from the same
shapes (`lib/schickard-geometry.lua`), the intermediate wheel turned as far
as the single tooth pushes it (`manual/make-figures.py`).

**The whole idea in one paragraph.** Each digit is a wheel with a dial. To
add, you turn a wheel on by the digit you are adding. When a wheel passes
from 9 to 0 it must turn the next wheel on by one: the carry. Schickard
put one extra tooth on each wheel's axle. Once a turn, as the wheel goes
from 9 to 0, this **single tooth** pushes an **intermediate wheel** round a
tenth of a turn, and the intermediate wheel turns the next digit on by
one. It works backward too: a wheel turned back from 0 to 9 makes the next
one borrow. Schickard described it in letters to Johannes Kepler in 1623
and 1624. It was the first machine that carried by itself.

## 1. The front

![The exhibit: six dials, the hundred thousands on the left and the units on the right, each read at the top under its pointer. Through the clear front plate: each digit's wheel of ten teeth, and the intermediate wheels below between them. On the left, the bell. Behind, the slate.](manual/fig-exhibit.png)

Six **dials**, the hundred thousands on the left and the units on the
right. The number is read at the top of each dial, under the brass
**pointer**: here 000000.

Behind each dial is its **wheel of ten teeth**, on the same axle. A
**detent**, a leaf spring with a ball on its end, rests in the gap between
two teeth at the top and holds the wheel at a number.

Below and between the wheels are the five **intermediate wheels**, one
after each digit but the last. Each has ten teeth, meshing with the next
digit's wheel, and a ring of ten pins. In the place of a sixth, on the far
left, is the **bell's lever**, with the bell beside it.

## 2. Adding

To add a digit to a wheel, turn that wheel on (counterclockwise, as you
look at it) by that many numbers. To add 7 to the units, turn the units'
dial on seven numbers: from 0 to 7, or from 5 round to 2.

To add a number of several figures, add each figure to its own wheel, in
any order: to add 85, turn the units on 5 and the tens on 8. The carries
look after themselves.

## 3. The carry: the single tooth

![A carry from the units into the tens, face on (the dials and plates taken away). At 9.2 the units' single tooth (red) meets a pin of the intermediate wheel. By 9.5 it has pushed the wheel round, and the tens with it. At 9.8 it lets go: the intermediate wheel has turned a tenth of a turn, and the tens have gone on by one.](manual/fig-carry.png)

![The works, from above and in front (the plates taken away): each digit's wheel, its single tooth pointing out from its hub, in front of the wheel or behind it; the intermediate wheels below, their pins on a plate; the bell's lever and the bell on the left.](manual/fig-works.png)

Listen as you turn a dial: each number clicks as the detent's ball drops
into the next gap, and a carry adds a sharper click, the single tooth
catching a pin, with the next digit's tick after it.

On each digit's axle, next to its wheel, is a hub with **one tooth**, a
long blade reaching out toward the intermediate wheel below and to its
left. For most of a turn the blade sweeps past the intermediate wheel's
pins without touching them. But as the digit goes from 9 to 0, the
blade's tip comes between two pins, catches the one ahead, and pushes the
intermediate wheel round by a tenth of a turn.

The intermediate wheel's own teeth mesh with the next digit's wheel. So
the next digit turns on by one, and the same way round as the first. Two
wheels meshing directly would turn opposite ways, which is why the
intermediate wheel is there. The next digit's detent then settles it
exactly on its number.

The single teeth alternate: the units', hundreds' and ten thousands' are
in front of their wheels, the others' behind. Each carry has its own
plane, so the blades never meet the wrong pins.

## 4. Taking away: the borrow

To take a digit away, turn that wheel **back** (clockwise) by that many
numbers. When a wheel goes back from 0 to 9, its single tooth catches the
pin on the other side and pushes the intermediate wheel back. The next
digit goes back by one: the borrow. 1,000 - 1 turns the units back from 0
to 9, and they borrow from the tens, which borrow from the hundreds, which
borrow from the thousands: 999.

Schickard's machine subtracted by turning back. Pascal's, which only went
forward, had to add complements.

## 5. 999,999 + 1, and the bell

![The hand's push, at most, in the exhibit's tours: a plain step, one carry, three borrows, six carries at once.](manual/fig-push.png)

The single tooth carries with the hand's own push. While it pushes the
intermediate wheel, the next digit turns with the digit the hand is
turning. If that digit is at 9 too, its own single tooth carries into the
digit after it, and so on. In 999,999 + 1 all six digits turn at once,
each faster than the one before it, and the hand has to push all of them
through their detents. The exhibit's slate shows the push: about 7 N cm
for a plain step, 30 to 40 for a carry, about 340 for three borrows, and
about 860 for six carries.

Past the last digit there is no intermediate wheel, only the bell's lever.
The hundred thousands' single tooth swings it, and its hammer strikes the
bell, and you hear it ring: the number has gone past 999,999, and the machine shows 000000.
(Turning back from 000000 to 999,999 swings the lever the other way,
away from the bell.)

This is the weak point Schickard knew of. He warned that a single tooth
set wrong pushes the next digit on twice. Bruno Baron von
Freytag-Löringhoff's reconstruction (Tübingen, around 1960) showed that
the machine worked. Detlev Bölter, who
rebuilt the adder, found a carry over more than three places hard to push
through with a stylus. Pascal's machine of 1642 stored each carry's energy
in a lifted weight, so a long carry cost the hand no more than a short one.

## 6. Worked: the exhibit's tours

**Adding** (the first stop):

1. Turn the units on 7: **000007**.
2. Add 8: the units go 7, 8, 9, 0 ... 5 and carry: **000015**.
3. Add 85: 5 on the units (15 + 5: a carry, 20), 8 on the tens (2 + 8:
   a carry): **000100**.
4. Add 900: the hundreds go from 1 past 9 to 0 and carry: **001000**.

**Taking away** (the second stop, from 1,000):

1. Take away 1: the units back to 9; they borrow, and so do the tens and
   hundreds: **000999**.
2. Take away 99: 9 off the units, 9 off the tens: **000900**.
3. Take away 85: 5 off the units borrows from the tens, which borrow from
   the hundreds; then 8 off the tens: **000815**.

**999,999 + 1** (the third stop): from **999999**, the units on 1: all six
carry, the bell rings, **000000**. Then back 1: all six borrow, **999999**.

## 7. Mistakes to avoid

- **Turning a dial past a number and back.** A dial turned on and then
  back to where it started has carried and borrowed again: the number is
  right. But stopping half-way, with the single tooth still between two
  pins, leaves the next digit half-way too. Always finish on a number.
- **Reading while it moves.** Read when the hand has let go and every dial
  has settled under its pointer.
- **Turning too fast.** A dial whipped round can fling the next digits on
  past their numbers: the next digit carries twice. Bölter's reconstruction
  overshot at about 4 turns a second. The exhibit's hand turns 0.3 turns a
  second (0.15 to 0.3 checked; at 0.4, 999,999 + 1 carried twice).
- **On a built one, the single tooth's length.** It decides whether a
  carry happens once, twice or not at all. Here it is 41.1 mm from the
  axle to its tip. 40.9 to 41.3 mm worked every time; shorter, the hand
  stalled in 999,999 + 1, and longer, a far digit carried twice.

## 8. The calculating clock in the hall

![Close up (`M`): the units, tens and hundreds through the clear front plate, from a little below the dials: the single teeth (the bars from each axle), the intermediate wheels below, with their pins (in front, after the units and the hundreds) or their teeth (after the tens).](manual/fig-close.png)

The calculating clock stands in the west bay 6, facing the Pascaline. Tab
steps through its three ways: adding, taking away, and 999,999 + 1.

| Key | |
|---|---|
| `,` `.` | choose the wheel to the left / right (a brass mark below it) |
| `1` to `9` | turn it on by that much (after `-`: back by that much) |
| `-` `+` | the number keys take away / add from now on |
| `R` | back to 000000 |
| `T` | the tour again |
| `Y` | the part of the tour shown last, again, on its own |
| `N` | the tour's next part, on its own (after the last, the first) |
| `Z` | slow motion (a quarter speed) on and off |
| `M` | close up, from in front and a little below, on the works of the first three digits (again: back) |
| `F1` | this manual |
| `I` | in the hall: the lectern's label close up, and `PgDn` turns its pages |

The mouse on a dial says what it reads. The slate says what is happening,
what the machine reads, what the hand is doing, and the hand's push.

The wheels, the single teeth, the intermediate wheels' pins and the
detents are bodies, and every carry is the single tooth pushing a pin,
never the script. The reading is taken from where the wheels are. Each
intermediate wheel is held to the next digit as gears hold it, its teeth
drawn but not collided (`README.md`). The sliders set the friction, the
hand's turning rate and the simulation's speed.

On its own, outside the hall: `bpp -f schickard.lua` (`SK_WAY=subtract`
or `overflow` for the other ways).

## 9. Making one

`./make-stls.sh` makes every part from `parts/schickard.scad`. The plates
and base, 439 mm long, are best cut from 4 mm acrylic (clear, so the works
show) or plywood. The axles are 4 mm steel rod.

| Part | Print | |
|---|---|---|
| `digit-a.stl`, `digit-b.stl` | 3 each | a wheel of ten teeth and its single tooth: A in front of the wheel, B behind |
| `dial.stl` | 6 | glued on each axle's front end; paint the raised numbers |
| `intermediate-a.stl`, `intermediate-b.stl` | 3, 2 | ten teeth and ten pins |
| `bell-lever.stl`, `bell.stl` | 1 each | |
| `detent.stl` | 6 | leaf springs with a ball nose |
| `hanger.stl` | 6 | hold the detents' roots |
| `front-plate`, `back-plate`, `base` | 1 each | or cut them |

The single tooth's length is the one thing to get right: see `README.md`,
which has the assembly, and `FINDINGS.md`, which has how it was found.
