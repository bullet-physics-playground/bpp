// planimeter.scad -- Babbage's Hall, Amsler's polar planimeter (1856)
//
// Two arms on a drawing board. The pole arm turns about the pole, a weight
// with a needle in the paper; the tracer arm is pivoted at its other end,
// the elbow, on a steel ball. The tracer arm's point is led round a
// figure; on the tracer arm, near the elbow, a wheel runs on the paper on
// an axle parallel to the arm: it rolls as far as its rim is carried
// across the arm, and slides along its axle without turning. Once round,
// its turns times the tracer arm's length times the wheel's circumference
// are the figure's area (planimeter.lua, lib/planimeter.lua).
//
// Here: the pole arm 200 mm and the tracer arm 200 mm between centres, the
// wheel's rim 50 mm round (15.915 mm across), 150 mm from the elbow (50
// short of the tracer: where it is along the arm changes only the zero
// circle): one turn of the wheel is 200 x 50 = 10000 mm^2, 100 cm^2.
//
// Millimetres. x along a part, y up from the table, z across (towards
// you, for the board). planimeter.lua puts the pieces on the board.
//
// Printed: the pole's weight, the pole arm, the tracer arm with its
// carriage, the wheel with its drum, the tracer's knob. The board is any
// flat board (the simulation's is drawn by board() and paper()). Bought: a 6 mm steel ball, a 2 mm steel axle with two
// pointed centres (or M3 grub screws), a needle, two M8 nuts, a pin.

BOARD_T = 6;                      // the board, on the table, the paper on top of it
PAPER_T = 0.2;
Y0 = BOARD_T;                     // the paper's top
H = Y0 + 15;                      // the tracer arm's line: the elbow's ball, the tracer's pivot
HP = H + 8;                       // the pole arm, above it
R_ARM = 200; L_ARM = 200;         // pole arm, tracer arm, between centres
WHEEL_R = 50 / (2 * PI);          // 7.958: 50 mm round
WHEEL_A = 150;                    // the wheel's rim, from the elbow along the tracer arm
WHEEL_W = 20;                     // and beside it
AXLE_Y = Y0 + WHEEL_R;            // the wheel's axle, above the table
BAR_W = 8; BAR_T = 5;
BALL_D = 6;
DRUM_R = 7.0;                     // the wheel's drum, beside its rim

// ---------------------------------------------------------------------
// the board and its paper (the figures are drawn on the paper by outline())
// ---------------------------------------------------------------------
BX0 = -260; BX1 = 180; BZ0 = -320; BZ1 = 320;           // (the board for the pole outside; inside: +-330)
module board(x0 = BX0, x1 = BX1, z0 = BZ0, z1 = BZ1) translate([x0, 0, z0]) cube([x1 - x0, BOARD_T - PAPER_T, z1 - z0]);
module paper(x0 = BX0, x1 = BX1, z0 = BZ0, z1 = BZ1) translate([x0 + 5, BOARD_T - PAPER_T, z0 + 5]) cube([x1 - x0 - 10, PAPER_T, z1 - z0 - 10]);
// a figure's outline, a line 1.2 mm wide printed on the paper, from its
// points [[x, z], ...] (mm, clockwise seen from above)
module outline(pts, w = 1.2) translate([0, Y0 + 0.02, 0]) rotate([90, 0, 0]) mirror([0, 0, 1])
  linear_extrude(0.15) difference() { offset(delta = w / 2) polygon(pts); offset(delta = -w / 2) polygon(pts); }
// the start, an arrow on the line pointing the way to go round (along +x)
module arrow() translate([0, Y0 + 0.03, 0]) rotate([90, 0, 0]) mirror([0, 0, 1])
  linear_extrude(0.15) polygon([[6, 0], [-3, 3.5], [-1, 0], [-3, -3.5]]);
// a dot where the pole stands
module poleMark() translate([0, Y0 + 0.02, 0]) rotate([-90, 0, 0]) cylinder(d = 3, h = 0.15, $fn = 24);

// ---------------------------------------------------------------------
// the pole: a weight on the paper, a needle under it into the paper, and
// a pin up its middle that the pole arm turns on
// ---------------------------------------------------------------------
POLE_D = 32; POLE_H = 12;
module pole() {
  difference() {
    translate([0, Y0, 0]) rotate([-90, 0, 0]) cylinder(d = POLE_D, h = POLE_H, $fn = 64);
    translate([0, Y0 + POLE_H - 2, 0]) rotate([-90, 0, 0]) cylinder(d = POLE_D - 6, h = 3, $fn = 64);   // (a dish for the steel shot)
  }
  translate([0, Y0 - 1.5, 0]) rotate([-90, 0, 0]) cylinder(d1 = 0.1, d2 = 1, h = 1.6, $fn = 12);        // the needle's point, in the paper
  translate([0, Y0 + POLE_H - 2, 0]) rotate([-90, 0, 0]) cylinder(d = 3, h = HP - Y0 - POLE_H + 6, $fn = 16);   // the pin
}
module poleShot() translate([0, Y0 + POLE_H - 2, 0]) rotate([-90, 0, 0]) cylinder(d = POLE_D - 6.4, h = 2.2, $fn = 64);

// ---------------------------------------------------------------------
// the pole arm, its origin its middle: x from the pole's pin (-100) to the
// elbow (+100), at HP; a stem down to the ball at the elbow, at H
// ---------------------------------------------------------------------
module poleArm() {
  difference() {
    hull() {
      translate([-R_ARM / 2, 0, 0]) rotate([90, 0, 0]) cylinder(d = 10, h = BAR_T - 1, center = true, $fn = 32);
      translate([R_ARM / 2, 0, 0]) rotate([90, 0, 0]) cylinder(d = 10, h = BAR_T - 1, center = true, $fn = 32);
    }
    translate([-R_ARM / 2, 0, 0]) rotate([90, 0, 0]) cylinder(d = 3.3, h = BAR_T + 2, center = true, $fn = 16);
  }
  translate([R_ARM / 2, -(HP - H), 0]) rotate([-90, 0, 0]) cylinder(d = 3, h = HP - H, $fn = 16);         // the stem
}
module poleBall() translate([R_ARM / 2, -(HP - H), 0]) sphere(d = BALL_D, $fn = 32);

// ---------------------------------------------------------------------
// the tracer arm, its origin the elbow's ball centre, at H; x towards the
// tracer point (at L_ARM), z across, to the carriage's side
// ---------------------------------------------------------------------
CAR_X0 = WHEEL_A - 16; CAR_X1 = WHEEL_A + 16;    // the carriage, round the wheel
module tracerArm() {
  // the bar, and the cup the ball sits in
  translate([0, -BAR_T / 2, -BAR_W / 2]) cube([L_ARM, BAR_T, BAR_W]);
  difference() {
    rotate([90, 0, 0]) cylinder(d = 12, h = BAR_T, center = true, $fn = 32);
    translate([0, BAR_T / 2 - 0.8, 0]) sphere(d = BALL_D + 0.4, $fn = 32);
  }
  // the carriage: a bridge beside the arm, two arms out over the wheel's
  // ends (open between them: the rim and drum show from above), and two
  // cheeks down to the axle, holding its pointed centres
  translate([CAR_X0, -BAR_T / 2, BAR_W / 2 - 0.01]) cube([CAR_X1 - CAR_X0, BAR_T, 8]);
  difference() {
    union() {
      for (x = [CAR_X0, CAR_X1 - 6]) translate([x, -BAR_T / 2, BAR_W / 2 + 7]) cube([6, BAR_T, WHEEL_W + 9 - BAR_W / 2 - 7]);
      for (x = [CAR_X0, CAR_X1 - 3]) translate([x, -(H - AXLE_Y) - 4, WHEEL_W - 5]) cube([3, H - AXLE_Y + 4 - BAR_T / 2 + 0.01, 10]);
    }
    for (x = [CAR_X0 - 1, CAR_X1 - 4]) translate([x, -(H - AXLE_Y), WHEEL_W]) rotate([0, 90, 0]) cylinder(d = 1.6, h = 5, $fn = 12);   // (the centres' holes)
  }
  // the index: a pointer from the far arm over the drum's top, at its zero
  translate([WHEEL_A + 4, -(H - AXLE_Y) + DRUM_R + 0.4, WHEEL_W - 0.6]) cube([CAR_X1 - 6 - WHEEL_A - 4 + 0.01, 1, 1.2]);
  translate([CAR_X1 - 6, -(H - AXLE_Y) + DRUM_R + 0.4, WHEEL_W - 0.6]) cube([1.2, H - AXLE_Y - DRUM_R - 0.4 + BAR_T / 2, 1.2]);
  // the tracer: a pin down to just above the paper, a knob up for the hand
  translate([L_ARM, 0, 0]) {
    translate([0, -(H - Y0) + 0.5, 0]) rotate([-90, 0, 0]) cylinder(d1 = 0.4, d2 = 2.4, h = H - Y0 - 0.5, $fn = 16);
    rotate([-90, 0, 0]) cylinder(d = 5, h = 16, $fn = 20);
    translate([0, 21, 0]) sphere(d = 12, $fn = 32);
  }
}
// the carriage's weight, two M8 nuts on its bridge
module carriageWeight() translate([WHEEL_A, BAR_T / 2, 8]) rotate([-90, 0, 0]) cylinder(d = 14.4, h = 13, $fn = 6);

// ---------------------------------------------------------------------
// the wheel, its origin its axle's middle in the rim's plane; x along the
// axle (towards the tracer). The rim, knurled; the drum beside it, 100
// divisions; a steel axle between pointed centres
// ---------------------------------------------------------------------
module wheelRim() rotate([0, 90, 0]) difference() {
  cylinder(r = WHEEL_R, h = 2.4, center = true, $fn = 96);
  for (i = [0 : 59]) rotate([0, 0, i * 6]) translate([WHEEL_R, 0, 0]) rotate([0, 0, 45]) cube([0.35, 0.35, 3], center = true);
  cylinder(d = 2, h = 4, center = true, $fn = 16);
  translate([WHEEL_R - 2.2, 0, 0]) cylinder(d = 1.1, h = 4, center = true, $fn = 12);    // (the red pin's hole)
}
module wheelDrum() rotate([0, 90, 0]) difference() {
  translate([0, 0, 1.2]) cylinder(r = DRUM_R, h = 6, $fn = 100);
  for (i = [0 : 99]) rotate([0, 0, i * 3.6]) translate([DRUM_R, 0, i % 10 == 0 ? 1.2 + 6 - 3.6 : i % 5 == 0 ? 1.2 + 6 - 2.4 : 1.2 + 6 - 1.6])
    cube([0.5, 0.3, 4], center = false);
  cylinder(d = 2, h = 20, center = true, $fn = 16);
}
// the wheel's zero: a red pin through the rim near its edge, standing out 6 mm from the rim's
// face on the elbow's side, to see the wheel turn (bought: a 1 mm pin, painted red)
module wheelMark() rotate([0, 90, 0]) translate([WHEEL_R - 2.2, 0, -7.2]) cylinder(d = 1.2, h = 8.4, $fn = 12);
module wheelAxle() rotate([0, 90, 0]) cylinder(d = 2, h = CAR_X1 - CAR_X0 - 2, center = true, $fn = 12);

// the operator's finger, its tip at the origin, along +z
module finger() {
  hull() { sphere(d = 14, $fn = 24); translate([0, 0, 60]) sphere(d = 17, $fn = 24); }
  translate([0, -5.2, 6]) rotate([-12, 0, 0]) scale([1, 0.35, 1]) cylinder(d = 10, h = 12, $fn = 20);
}

// the slate: a board in a frame on an easel, beside the drawing board,
// leaning back by "lean" degrees to face you. Its origin: on the table under
// the middle of the board's bottom edge, which is "base" above the table;
// the board's face is its local z = 0, x across it, y up it (before the
// lean). w, h: the board's slate inside its frame. planimeter.lua turns it
// to face the camera, and lays the chalk on it in the same frame.
SLATE_T = 6;
module slateBoard(w, h, lean, base) translate([0, base, 0]) rotate([-lean, 0, 0]) translate([-w / 2, 0, -SLATE_T]) cube([w, h, SLATE_T]);
module slateFrame(w, h, lean, base) {
  translate([0, base, 0]) rotate([-lean, 0, 0]) difference() {
    translate([-w / 2 - 12, -12, -SLATE_T - 3]) cube([w + 24, h + 24, SLATE_T + 4]);
    translate([-w / 2, 0, -SLATE_T - 4]) cube([w, h, SLATE_T + 6]);
  }
  // two feet under the bottom edge, and two struts from the table behind up to the top edge
  top = [0, base + (h + 12) * cos(lean), -(h + 12) * sin(lean)];
  for (e = [-1, 1]) {
    translate([e * (w / 2 - 20) - 8, 0, -SLATE_T - 14]) cube([16, base - 10, 20]);
    hull() {
      translate([e * (w / 2 - 20), 0, top[2] - 60]) cylinder(d = 14, h = 2, $fn = 16);
      translate([e * (w / 2 - 20), top[1] - 14 * sin(lean), top[2] - 14 * cos(lean) - SLATE_T]) sphere(d = 14, $fn = 16);
    }
  }
}

// ---------------------------------------------------------------------
// the printed parts, each lying on the bed (make-stls.sh)
// ---------------------------------------------------------------------
PART = "";
if (PART == "pole") translate([0, 0, -Y0]) rotate([90, 0, 0]) mirror([0, 0, 1]) difference() {
  pole();
  translate([0, Y0 + POLE_H - 2.01, 0]) rotate([-90, 0, 0]) cylinder(d = 3.2, h = 40, $fn = 16);     // (the pin is bought: a hole for it)
  translate([0, Y0 - 5, 0]) rotate([-90, 0, 0]) cylinder(d = 1, h = 5.01, $fn = 12);                  // (the needle too)
}
if (PART == "pole-arm") translate([0, 0, (BAR_T - 1) / 2]) rotate([90, 0, 0]) difference() {
  poleArm();
  translate([R_ARM / 2, -(HP - H) - 1, 0]) rotate([-90, 0, 0]) cylinder(d = 3.2, h = HP - H + 2, $fn = 16);   // (a hole for the ball's stem, bought: a pin with the ball glued on)
}
// (the tracer arm lies on its top; its knob is printed apart and glued in its hole, its point
// is a bought pin through the arm's end)
if (PART == "tracer-arm") translate([0, 0, BAR_T / 2]) rotate([-90, 0, 0]) difference() {
  tracerArm();
  translate([L_ARM - 10, BAR_T / 2, -10]) cube([20, 40, 20]);                         // (the knob)
  translate([L_ARM - 10, -40, -10]) cube([20, 40 - BAR_T / 2, 20]);                   // (the printed point)
  translate([L_ARM, -10, 0]) rotate([-90, 0, 0]) cylinder(d = 1.1, h = 20, $fn = 12);  // (the point's hole)
  translate([L_ARM, BAR_T / 2 - 3, 0]) rotate([-90, 0, 0]) cylinder(d = 3.2, h = 4, $fn = 16);   // (the knob's hole)
}
if (PART == "knob") translate([0, 0, 3]) { cylinder(d = 5, h = 16, $fn = 20); translate([0, 0, 21]) sphere(d = 12, $fn = 32); translate([0, 0, -3]) cylinder(d = 3, h = 3.01, $fn = 16); }
if (PART == "wheel") translate([0, 0, 1.2]) rotate([0, -90, 0]) { wheelRim(); wheelDrum(); }
