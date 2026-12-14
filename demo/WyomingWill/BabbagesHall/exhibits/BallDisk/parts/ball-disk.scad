// ball-disk.scad -- Babbage's Hall, James Thomson's ball-and-disk integrator (1876)
//
// A disc turns on an upright shaft: its turns are x. A steel ball rests on
// it, held in a cage on a carriage that slides along a radius: the ball's
// distance from the disc's centre is y. A cylinder lies on the ball, its
// axis along the same radius, free to rise in slotted posts, so its weight
// presses the ball onto the disc. The disc rolls the ball round its own
// horizontal axis, and the ball rolls the cylinder: the disc's surface
// under the ball moves 2 pi y for each turn, and so does the cylinder's.
// The cylinder turns sum y dx over its own round, 2 pi a: with a = 10 mm,
// a turn of the disc with the ball 1 cm out turns the cylinder once, and
// its dial reads the integral of y dx in cm (x in turns). Moving the ball
// along the radius, the ball rolls on one of disc and cylinder and slides
// on the other, across the direction that counts (ball-disk.lua,
// FINDINGS.md).
//
// Millimetres. x along the cylinder (the radius the ball moves on), y up
// from the table, z towards you. The disc's centre is at x = z = 0.
// ball-disk.lua places the moving parts.
//
// Printed: the base's pieces, the disc and its hub, the cylinder's sleeve,
// its two posts and dial, the carriage (block, arm, cage), the rail posts,
// the scale strip and the pointers. Bought: a 1 inch (25.4 mm) steel ball,
// two 8 mm steel rods 250 mm long (the rails), an 8 mm steel shaft 60 mm
// long and two 608 bearings (the disc), a 6 mm steel rod 220 mm long (the
// cylinder's shaft), screws.

BASE_T = 8;                      // the base, on the table
BX0 = -140; BX1 = 140; BZ0 = -150; BZ1 = 100;
DISC_R = 80; DISC_T = 10;
Y0 = 40;                         // the disc's top
BALL_D = 25.4;
BALL_Y = Y0 + BALL_D / 2;        // the ball's centre
CYL_A = 10;                      // the cylinder's radius: one turn of it is 2 pi a = 62.83 mm
CYL_L = 160;
CYL_Y = Y0 + BALL_D + CYL_A;     // its axis, resting on the ball
SHAFT_D = 6;
POST_X = 92;                     // the cylinder's posts, either side of the disc
DIAL_X = 108; DIAL_R = 30; DIAL_T = 14;
RAIL_Z = [-132, -116];           // the carriage's two rails, behind the disc
RAIL_Y = BALL_Y; RAIL_X = 128;   // their height, and their posts' places (+-)
CAR_W = 36;                      // the carriage's block, along the rails
CAGE_R = 18;                     // the cage round the ball (its hole 26 mm)
Y_MAX = 60;                      // the ball's travel, either side of the centre

// ---------------------------------------------------------------------
// the base, the disc's pillar
// ---------------------------------------------------------------------
module base() translate([BX0, 0, BZ0]) cube([BX1 - BX0, BASE_T, BZ1 - BZ0]);
module pillar() {
  // (an 8 mm shaft in two 608 bearings; the disc's hub sits on its top)
  translate([0, BASE_T, 0]) rotate([-90, 0, 0]) cylinder(d1 = 46, d2 = 30, h = Y0 - DISC_T - BASE_T - 2, $fn = 64);
}

// ---------------------------------------------------------------------
// the disc: its top face the ball runs on, a knurled rim the hand turns it
// by, and a ring of 100 marks (tenths numbered) read against the index
// ---------------------------------------------------------------------
module disc() difference() {
  union() {
    translate([0, Y0 - DISC_T, 0]) rotate([-90, 0, 0]) cylinder(r = DISC_R, h = DISC_T, $fn = 180);
    translate([0, Y0 - DISC_T - 2, 0]) rotate([-90, 0, 0]) cylinder(d = 26, h = 2.01, $fn = 48);     // the hub
  }
  for (k = [0 : 59]) rotate([0, k * 6, 0]) translate([DISC_R, Y0 - DISC_T - 1, 0]) rotate([-90, 0, 0]) cylinder(d = 2.2, h = DISC_T + 2, $fn = 8);   // (the knurl)
  translate([0, Y0 - DISC_T - 5, 0]) rotate([-90, 0, 0]) cylinder(d = 8.1, h = 9, $fn = 24);          // (the shaft)
  translate([0, -0.4, 0]) discMarks(1);                                                                 // (the marks, 0.4 mm deep: filled with paint)
}
// the marks and numbers, engraved 0.4 mm in the top face and painted, outside the ball's track
// (it runs within 60 mm of the centre; the marks start at 66). Drawn on it, as the paint.
module discMarks(h = 0.4) translate([0, Y0, 0]) {
  for (k = [0 : 99]) rotate([0, -k * 3.6, 0])
    translate([DISC_R - 9 - (k % 10 == 0 ? 5 : (k % 5 == 0 ? 2.5 : 0)), 0, -0.4]) cube([(k % 10 == 0 ? 7 : (k % 5 == 0 ? 4.5 : 2.5)) + 0, h, 0.8]);
  for (k = [0 : 9]) rotate([0, -k * 36, 0]) translate([DISC_R - 23, 0, 0]) rotate([-90, 0, 0]) rotate([0, 0, -90])
    linear_extrude(h) text(str(k), size = 9, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}
// the disc's index: a pointer on a post at the front, over the marks
module discIndex() {
  translate([0, BASE_T, DISC_R + 8]) translate([-3, 0, -3]) cube([6, Y0 + 4 - BASE_T, 6]);
  translate([0, Y0 + 2, DISC_R + 8]) hull() { translate([-3, 0, -2]) cube([6, 2, 4]); translate([-0.5, 0, -14]) cube([1, 2, 1]); }
}

// ---------------------------------------------------------------------
// the ball (bought), the cylinder and its posts, its dial
// ---------------------------------------------------------------------
module ball() sphere(d = BALL_D, $fn = 64);
// the cylinder about its own axis (the origin), along x: a printed sleeve on the shaft
module cylinder_() rotate([0, 90, 0]) difference() {
  cylinder(r = CYL_A, h = CYL_L, center = true, $fn = 96);
  cylinder(d = SHAFT_D + 0.2, h = CYL_L + 2, center = true, $fn = 24);
}
module cylShaft() rotate([0, 90, 0]) cylinder(d = SHAFT_D, h = 2 * DIAL_X + 8, center = true, $fn = 24);
// a red stripe along the cylinder, to see it turn
module cylStripe() rotate([0, 90, 0]) translate([CYL_A - 0.3, 0, 0]) cube([1, 3, CYL_L - 2], center = true);
// the dial: a drum on the shaft's end, 100 marks round its rim, tenths numbered
module dial() rotate([0, 90, 0]) difference() {
  translate([0, 0, -DIAL_T / 2]) cylinder(r = DIAL_R, h = DIAL_T, $fn = 120);
  translate([0, 0, -DIAL_T]) cylinder(d = SHAFT_D + 0.2, h = 2 * DIAL_T, $fn = 24);
}
// (in the world's turn, the axis along x: a mark at angle a about +x, from +y towards +z, comes to
// the front, where the index is, when the cylinder has turned (a - 90) / 360 the way it counts up:
// the numbers read upright there, from the front, 9 mm high)
module dialMarks(h = 0.5) {
  for (j = [0 : 99]) rotate([90 + j * 3.6, 0, 0]) translate([-DIAL_T / 2 + (j % 10 == 0 ? 0 : (j % 5 == 0 ? 0 : 0)), DIAL_R - 0.2, -0.45])
    cube([j % 10 == 0 ? DIAL_T : (j % 5 == 0 ? 4 : 2.5), h + 0.2, 0.9]);
  for (k = [0 : 9]) rotate([90 + k * 36 + 18, 0, 0]) translate([1.5, DIAL_R - 0.2, 0]) rotate([-90, 0, 0])
    linear_extrude(h + 0.2) text(str(k), size = 9, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}
// a post with a slot the shaft rides up and down in (the cylinder rests on the ball by its weight)
module cylPost(e) translate([e * POST_X, 0, 0]) difference() {
  translate([-6, BASE_T, -10]) cube([12, CYL_Y + 14 - BASE_T, 20]);
  translate([-7, CYL_Y - 6, -(SHAFT_D + 0.8) / 2]) cube([14, 18, SHAFT_D + 0.8]);
}
// the dial's index, on the right-hand post
module dialIndex() {
  IX = DIAL_X + DIAL_T / 2 + 6;
  translate([IX - 3, BASE_T, DIAL_R - 4]) cube([6, CYL_Y + 3 - BASE_T, 6]);
  hull() { translate([IX - 3, CYL_Y - 1.5, DIAL_R - 4]) cube([6, 3, 6]); translate([DIAL_X + DIAL_T / 2 + 0.8, CYL_Y - 0.5, DIAL_R - 1.5]) cube([1, 1, 1]); }
}

// ---------------------------------------------------------------------
// the carriage: a block on the two rails, an arm over the disc, a cage
// round the ball's middle (the ball rises and falls in it, and turns any
// way). Its origin: the ball's centre.
// ---------------------------------------------------------------------
module carriage() {
  zc = (RAIL_Z[0] + RAIL_Z[1]) / 2;
  difference() {
    union() {
      translate([-CAR_W / 2, -9, zc - 16]) cube([CAR_W, 18, 32]);                     // the block
      // (the arm and the cage run up to the block's top, so it prints top down with nothing overhanging;
      // the cage's top is 3.7 mm under the cylinder)
      translate([-5, -3, zc + 10]) cube([10, 12, -zc - 10 - CAGE_R + 2]);             // the arm
      translate([0, -3, 0]) rotate([-90, 0, 0]) cylinder(r = CAGE_R, h = 12, $fn = 72); // the cage
    }
    for (z = RAIL_Z) translate([-CAR_W, 0, z]) rotate([0, 90, 0]) cylinder(d = 8.3, h = 2 * CAR_W, $fn = 32);
    translate([0, -4, 0]) rotate([-90, 0, 0]) cylinder(d = 26, h = 14, $fn = 72);                    // the ball's hole
  }
  carriageKnob(); carriagePointer();
}
// (printed apart and glued on: the knob, on the block's top; the pointer, under its front, over the scale)
module carriageKnob() { zc = (RAIL_Z[0] + RAIL_Z[1]) / 2;
  translate([0, 9, zc]) rotate([-90, 0, 0]) cylinder(d = 10, h = 12, $fn = 32); translate([0, 21, zc]) sphere(d = 16, $fn = 40); }
module carriagePointer() { zc = (RAIL_Z[0] + RAIL_Z[1]) / 2;
  translate([-3, -10.6, zc + 6]) hull() { cube([6, 1.6, 10]); translate([2.6, 0, 24]) cube([0.8, 1.6, 1]); } }
module rails() for (z = RAIL_Z) translate([0, RAIL_Y, z]) rotate([0, 90, 0]) cylinder(d = 8, h = 2 * RAIL_X + 16, center = true, $fn = 24);
module railPost(e) translate([e * RAIL_X, 0, 0]) difference() {
  translate([-6, BASE_T, RAIL_Z[0] - 10]) cube([12, RAIL_Y + 9 - BASE_T, RAIL_Z[1] - RAIL_Z[0] + 20]);
  for (z = RAIL_Z) translate([-8, RAIL_Y, z]) rotate([0, 90, 0]) cylinder(d = 8.1, h = 16, $fn = 24);
}
// the y scale: a bar between the rails and the disc, under the carriage's
// pointer: 2 mm marks, cm long, the even cm numbered, -6 to 6
SCALE_Y = BALL_Y - 12;           // its underside
SCALE_Z0 = -106; SCALE_Z1 = -84; SCALE_X = Y_MAX + 10;
module scaleBar() {
  translate([-SCALE_X, SCALE_Y, SCALE_Z0]) cube([2 * SCALE_X, 1.2, SCALE_Z1 - SCALE_Z0]);
  for (e = [-1, 1]) translate([e * (SCALE_X - 4) - 4, BASE_T, SCALE_Z0]) cube([8, SCALE_Y - BASE_T + 0.01, 8]);
}
module scaleMarks(h = 0.4) translate([0, SCALE_Y + 1.2, 0]) {
  for (k = [-Y_MAX : 2 : Y_MAX]) translate([k - 0.45, 0, -100]) cube([0.9, h, k % 10 == 0 ? 7 : (k % 5 == 0 ? 5 : 3)]);
  for (k = [-6 : 2 : 6]) translate([k * 10, 0, -88]) rotate([-90, 0, 0])   // (the even cm: all thirteen crowded)
    linear_extrude(h) text(str(k), size = 7, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
}

// the operator's finger, its tip at the origin, along +z (as the planimeter's)
module finger() {
  hull() { sphere(d = 14, $fn = 24); translate([0, 0, 60]) sphere(d = 17, $fn = 24); }
  translate([0, -5.2, 6]) rotate([-12, 0, 0]) scale([1, 0.35, 1]) cylinder(d = 10, h = 12, $fn = 20);
}

// ---------------------------------------------------------------------
// the printed parts, each lying on the bed (make-stls.sh). The base is any
// flat board (README.md has where its holes go).
// ---------------------------------------------------------------------
PART = "";
if (PART == "pillar") translate([0, 0, -BASE_T]) rotate([90, 0, 0]) mirror([0, 0, 1]) difference() {
  pillar();
  translate([0, BASE_T - 1, 0]) rotate([-90, 0, 0]) cylinder(d = 22.2, h = 8.01, $fn = 64);                // (the lower 608 bearing)
  translate([0, Y0 - DISC_T - 2 - 7, 0]) rotate([-90, 0, 0]) cylinder(d = 22.2, h = 7.01, $fn = 64);       // (the upper)
  translate([0, 0, 0]) rotate([-90, 0, 0]) cylinder(d = 9, h = 100, $fn = 24);
}
if (PART == "disc") translate([0, 0, Y0]) rotate([-90, 0, 0]) disc();                                     // (top face down: flat)
if (PART == "disc-index") translate([0, 0, 3]) rotate([0, 90, 0]) discIndex();                             // (on its side)
if (PART == "cylinder") translate([0, 0, CYL_L / 2]) rotate([0, -90, 0]) cylinder_();                     // (on end)
if (PART == "dial") translate([0, 0, DIAL_T / 2]) rotate([0, -90, 0]) union() { dial(); dialMarks(); }   // (on its face)
if (PART == "cyl-post") translate([0, 0, -BASE_T]) rotate([90, 0, 0]) cylPost(0);                         // (both alike: print two)
if (PART == "dial-index") translate([0, 0, -BASE_T]) rotate([90, 0, 0]) translate([-(DIAL_X + DIAL_T / 2 + 6), 0, -(DIAL_R - 1)]) dialIndex();   // (upright)
if (PART == "rail-post") translate([0, 0, -BASE_T]) rotate([90, 0, 0]) railPost(0);                       // (print two)
if (PART == "carriage") translate([0, 0, 9]) rotate([-90, 0, 0]) difference() {                            // (top down)
  carriage(); carriageKnob(); carriagePointer(); }
if (PART == "knob") translate([0, 0, -9 - 0]) rotate([90, 0, 0]) translate([0, 0, -(RAIL_Z[0] + RAIL_Z[1]) / 2]) mirror([0, 0, 0]) carriageKnobUp();
module carriageKnobUp() translate([0, 0, 0]) carriageKnob();
if (PART == "pointer") rotate([90, 0, 0]) translate([0, 10.6, 0]) carriagePointer();
if (PART == "scale") translate([0, 0, SCALE_Y + 1.2]) rotate([-90, 0, 0]) difference() {                  // (top down)
  scaleBar(); translate([0, -0.4, 0]) scaleMarks(1); }

// the whole machine at rest, the ball at y (mm), for pictures
module assembly(y = 30) {
  color("#8a6a44") base(); color("#3b3f44") pillar();
  color("#d9cfb4") disc(); color("#1e1a14") discMarks(); color("#3b3f44") discIndex();
  color("#c8ccd0") translate([y, BALL_Y, 0]) ball();
  color("#b5a07a") translate([y, BALL_Y, 0]) carriage();
  color("#9a9da2") rails(); color("#3b3f44") { railPost(-1); railPost(1); }
  color("#e8e2cc") scaleBar(); color("#1e1a14") scaleMarks();
  translate([0, CYL_Y, 0]) { color("#a0692f") cylinder_(); color("#9a9da2") cylShaft(); color("#b02a1e") cylStripe();
    translate([DIAL_X, 0, 0]) { color("#e8e2cc") dial(); color("#1e1a14") dialMarks(); } }
  color("#3b3f44") { cylPost(-1); cylPost(1); dialIndex(); }
}
if (PART == "assembly") assembly();
if (PART == "view") rotate([90, 0, 0]) assembly(VIEW_Y);
VIEW_Y = 30;
