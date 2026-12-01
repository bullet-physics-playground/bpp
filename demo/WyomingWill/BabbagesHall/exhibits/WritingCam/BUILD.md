# How William built his writing cam (from his photos and video, 2026-12-01)

William sent two photos and a 17-second video of the cam running (the
video is not kept; three frames are, in `photos/`). What follows is how it
reads from them (William to confirm), and what could be changed.

![The column's hinge and its weight](photos/hinge-and-weight.jpg)

![The follower on the cam's top edge, and the column against its rim](photos/follower-and-column.jpg)

![Running: the slider rises and falls in the column as the column tips](photos/running.jpg)

## The parts

- **The cam:** the white printed crown on a motor's shaft (a geared DC
  motor under the board, an aluminium hub above it). Its outer edge, the
  rim, changes radius round the turn; its top edge changes height.
- **The column:** a black printed square channel, upright, hinged at its
  foot on a steel strap hinge screwed to the board. It can only tip left
  and right, in one plane.
- **The weight:** a threaded rod with nuts, out sideways from the hinge:
  a counterweight lever that keeps the column pressed against the cam's
  rim. **The rim's radius sets the column's tilt: x.**
- **The slider:** a black bar inside the column, sliding up and down. A
  toothpick comes out of it through a slot and rests on the cam's top
  edge. **The top edge's height sets the slider's height: y.**
- **The pen:** William would have put it at the top of the slider. It then
  moves in an upright plane, sideways as the column tips and up and down
  as the slider rides, so the paper would stand upright too.

In his code's terms (HANDOFF, "William's writing cam ... as read from his
code"; `source/`): the hinge is the fixed pivot O, and P1 is where the
column meets the cam. The rim reaches P1 by the column pressing on it; the
top edge reaches P1 through the toothpick on the slider; the slider runs
within the column, so the arm passes through O and P1. (This answers the
two questions the HANDOFF had left open.)

## The point of it

**The whole word is stored in one 3D-printed object** (William). The
usual way splits the information over two flat cams, one for x and one
for y, each with its follower (the plan's item 8 builds that, as the
contrast); his cam carries both, on its rim and on its top edge. The
improvements below keep that: one printed part.

## What could be better (William: "this design can be improved")

1. **Rolling followers, not sliding ones.** The toothpick drags over the
   top edge and the column rubs along the rim. Small ball bearings as
   rollers cut the friction and the wear (Jaquet-Droz used ruby tips).
2. **Contact held without gravity alone.** A weight can let a follower
   bounce or lift on the steep parts, more so the faster it turns. A
   spring helps; a grooved cam (the follower in a channel) holds it both
   ways.
3. **The two followers kept from disturbing each other.** Today the
   column's tilt also moves the toothpick across the top edge, so x and y
   are coupled. Followers that each read their
   own surface of the one cam, through their own lever, would keep them
   apart, still from one part.
4. **The pen on a lever over a flat table,** as Jaquet-Droz's
   Draughtsman: levers for x, y and the pen's lift, the paper lying flat.
   The lift could be a third surface of the same cam.
5. **Less magnified play.** With the pen at the top of a tall column, any
   play in the hinge or the slide is magnified at the pen. A shorter
   column, or a pantograph to scale the motion cleanly, keeps it true.
6. **A moving paper,** as his software already allows (`paper` in
   `source/New/myeval.c`), so the field can be small and the word long.
