// Schickard's calculating clock -- Babbage's Hall
//
// The adding machine of Wilhelm Schickard's calculating clock (1623), six
// digits, with his single-tooth carry: once a turn, as a digit goes from 9
// to 0, one tooth on its axle pushes an intermediate wheel round by a
// tenth of a turn, and that wheel turns the next digit on by one.
//
// Every printed part, in millimetres. The moving parts are built from the
// very primitives the simulation uses (geometry.scad, written from
// lib/schickard-geometry.lua by the exhibit), with what nothing touches
// added round them: dials, hubs, axle holes, the frame. make-stls.sh (one
// folder up) makes them all.
//
// PARTS
//   digitA, digitB   a digit: its wheel of ten teeth, the single tooth's hub
//                    and the single tooth (A: in front of the wheel, for the
//                    units, hundreds and ten thousands; B: behind it, for
//                    the others): 3 of each
//   dial             a digit's dial, its numbers raised: 6
//   interA, interB   an intermediate wheel: ten teeth, and ten pins on a
//                    plate in the single tooth's plane: 3 A (after the
//                    units, hundreds, ten thousands), 2 B
//   bellLever        the bell's lever: two pins and the hammer
//   detent           a leaf spring with a ball nose: 6
//   front, back      the plates (or cut them from 4 mm acrylic: cut-front,
//                    cut-back); base; hanger (the detents' roots): 6

include <geometry.scad>

PART = "";
FONT = "DejaVu Sans:style=Bold";
S = 10;                                   // cm (the simulation's) -> mm

module prim(p) {
  if (p[0] == "hull") hull() for (q = p[1]) translate(S * q) cube(0.02, center = true);
  if (p[0] == "sphere") translate(S * [p[1], p[2], p[3]]) sphere(r = S * p[4], $fn = 32);
}
module prims(P) for (p = P) prim(p);

// the plates and the dials, front to back
FP_Z0 = 13; FP_Z1 = 17;                   // the front plate (in front of carry plane A, 6 to 11)
BP_Z0 = -17; BP_Z1 = -13;                 // the back plate (behind carry plane B, -11 to -6)
DIAL_Z0 = 20; DIAL_Z1 = 23; DIAL_R = 23;  // a dial, in front of the front plate
AXLE = 4;                                 // the axles: 4 mm steel rod (digits and dials glued on theirs, which turn in
                                          // 4.4 mm holes in both plates; the intermediates turn on theirs, 4.2 mm, pressed into one plate)

// ---- a digit, in its own frame (its axle along z, at reading 0) ----
// (a digit turns with its axle: glued on the rod, which turns in both plates
// and carries the dial in front)
module digit(b) difference() {
  union() {
    prims(b ? DIGIT_B : DIGIT_A);
    // the hub, from the back of the wheels to just behind the front plate
    translate([0, 0, b ? S * ZP[1][0] : 0]) cylinder(r = 5, h = FP_Z0 - 1 - (b ? S * ZP[1][0] : 0), $fn = 32);
  }
  cylinder(d = AXLE, h = 200, center = true, $fn = 24);
}
// its dial: number k at the top when the digit has turned k tenths counterclockwise
module dialNumbers()
  for (k = [0 : 9]) rotate(-k * STEP) translate([0, DIAL_R - 7, DIAL_Z1])
    linear_extrude(1.0) text(str(k), size = 7, halign = "center", valign = "center", font = FONT);
module dial(numbers = true) difference() {
  union() {
    translate([0, 0, DIAL_Z0]) cylinder(r = DIAL_R, h = DIAL_Z1 - DIAL_Z0, $fn = 96);
    if (numbers) dialNumbers();
  }
  cylinder(d = AXLE, h = 200, center = true, $fn = 24);               // (glued on the axle's front end)
}

// ---- an intermediate wheel, in its own frame: its teeth (on the next
// digit's) and its pins (for the single tooth). It turns on a rod pressed
// into one plate (see frontPlate, backPlate) ----
module inter(b) difference() {
  union() {
    prims(INTER_WHEEL);
    prims(b ? PINS_B : PINS_A);
  }
  cylinder(d = AXLE + 0.2, h = 200, center = true, $fn = 24);
}
// the bell's lever: its two pins, and an arm down to the hammer
module bellLever() difference() {
  union() {
    prims(BELL_PINS);
    z0 = S * ZP[1][0];
    translate([-2, -S * BELL_ARM, z0]) cube([4, S * BELL_ARM, 4]);
    translate([0, -S * BELL_ARM, z0 + 2]) sphere(r = 4, $fn = 24);
  }
  cylinder(d = AXLE + 0.2, h = 200, center = true, $fn = 24);
}
// the bell, where the hammer meets it (on the back plate)
module bell() translate(S * [BELL_AT[0], BELL_AT[1], 0]) {
  translate([0, 0, S * ZP[1][0] + 2]) rotate([0, 0, 0]) {
    cylinder(r1 = 9, r2 = 6, h = 6, center = true, $fn = 48);
    translate([0, 0, 3]) sphere(r = 6, $fn = 32);
  }
  translate([0, 0, BP_Z1]) cylinder(r = 2, h = S * ZP[1][0] - BP_Z1, $fn = 16);
}

// ---- the detents: a leaf of PLA, a ball nose under its end ----
// In the frame of the nose's centre (where the simulation's body is): the
// leaf runs from above the nose (clear of the wheel's teeth) to its root.
module detent() {
  sphere(r = S * NOSE_R, $fn = 32);
  translate([-2, 0, -2.5]) cube([4, LEAF_UP + 1, 5]);                                        // (the stem up to the leaf)
  hull() {
    translate([0, LEAF_UP, -S * LEAF_W / 2]) cube([0.1, S * LEAF_T, S * LEAF_W]);
    translate([S * LEAF_DX, LEAF_UP + S * LEAF_DY, -S * LEAF_W / 2]) cube([0.1, S * LEAF_T, S * LEAF_W]);
  }
}
// its root, held by a hanger from the front plate (in the main plane, above
// the single teeth's reach, then forward to the plate)
module hanger(i) translate(S * [DETENT_ROOTS[i][0], DETENT_ROOTS[i][1], 0]) {
  translate([-3, LEAF_UP - 3, 0]) cube([6, HANG_TOP - LEAF_UP + 3, 5]);
  translate([-3, HANG_TOP - 6, 0]) cube([6, 6, FP_Z0]);
}

// ---- the frame ----
X0 = S * (BELL_AT[0] - 4.5); X1 = S * 4.5;
Y0 = S * (MY - 4.2); Y1 = HANG_TOP + 4;
module plate(z0, z1) difference() {
  translate([X0, Y0, z0]) cube([X1 - X0, Y1 - Y0, z1 - z0]);
  for (i = [0 : ND - 1]) translate([S * -i * SP, 0, 0]) cylinder(d = AXLE + 0.4, h = 200, center = true, $fn = 24);
}
// an intermediate's axle is held from the side of its pins (the other carry
// plane is swept by the next digit's single tooth): A's by the front
// plate, B's (and the bell's) by the back plate
module frontPlate() difference() {
  plate(FP_Z0, FP_Z1);
  for (i = [0 : 2 : ND - 2]) translate(S * [INTERS[i][0], INTERS[i][1], 0]) cylinder(d = AXLE - 0.2, h = 200, center = true, $fn = 24);
  for (i = [0 : ND - 1]) translate(S * [DETENT_ROOTS[i][0], 0, 0]) translate([0, HANG_TOP - 3, 0]) cylinder(d = 3.4, h = 200, center = true, $fn = 16);
}
module backPlate() difference() {
  plate(BP_Z0, BP_Z1);
  for (i = [1 : 2 : ND - 2]) translate(S * [INTERS[i][0], INTERS[i][1], 0]) cylinder(d = AXLE - 0.2, h = 200, center = true, $fn = 24);
  translate(S * [BELL_LEVER[0], BELL_LEVER[1], 0]) cylinder(d = AXLE - 0.2, h = 200, center = true, $fn = 24);
}
module base() translate([X0, Y0 - 8, BP_Z0 - 10]) cube([X1 - X0, 8, FP_Z1 - BP_Z0 + 20]);
module frame() { frontPlate(); backPlate(); base(); for (i = [0 : ND - 1]) hanger(i); }
// the pointers over the dials' tops (on the front plate; the simulation draws them in brass)
module pointers()
  for (i = [0 : ND - 1]) translate([S * -i * SP, DIAL_R + 2, FP_Z1])
    linear_extrude(DIAL_Z1 - FP_Z1 + 2) polygon([[-3.5, 7], [3.5, 7], [0, 0]]);
// the marker under the wheel the keys will turn (the simulation's only)
module selMarker() translate([0, -DIAL_R - 3, DIAL_Z0]) linear_extrude(1.5) polygon([[-4, -5], [4, -5], [0, 2]]);

// AS PRINTED: each on its flattest face
if (PART == "print-digitA") translate([0, 0, -S * ZM[0]]) digit(false);
if (PART == "print-digitB") translate([0, 0, -S * ZP[1][0]]) digit(true);
if (PART == "print-dial") translate([0, 0, -DIAL_Z0]) dial();
if (PART == "print-interA") translate([0, 0, -S * ZM[0]]) inter(false);
if (PART == "print-interB") translate([0, 0, -S * ZP[1][0]]) inter(true);
if (PART == "print-bellLever") translate([0, 0, -S * ZP[1][0]]) bellLever();
if (PART == "print-detent") rotate([90, 0, 0]) translate([0, 0, S * LEAF_W / 2]) detent();
if (PART == "print-front") translate([0, 0, -FP_Z0]) frontPlate();
if (PART == "print-back") translate([0, 0, -BP_Z0]) backPlate();
if (PART == "print-base") rotate([90, 0, 0]) base();
if (PART == "print-hanger") translate([0, 0, 0]) translate(-S * [DETENT_ROOTS[0][0], DETENT_ROOTS[0][1], 0]) hanger(0);
if (PART == "print-bell") translate([0, 0, -BP_Z1]) translate(-S * [BELL_AT[0], BELL_AT[1], 0]) bell();
if (PART == "cut-front") projection(cut = true) translate([0, 0, -(FP_Z0 + FP_Z1) / 2]) frontPlate();
if (PART == "cut-back") projection(cut = true) translate([0, 0, -(BP_Z0 + BP_Z1) / 2]) backPlate();

// the whole machine, put together at rest (to look at)
module assembly(withFrame = true) {
  for (i = [0 : ND - 1]) translate([S * -i * SP, 0, 0]) { color("Goldenrod") digit(i % 2 == 1); color("Ivory") dial(); }
  for (i = [0 : ND - 2]) translate(S * [INTERS[i][0], INTERS[i][1], 0]) rotate(INTER_ROT[i]) color("DarkGoldenrod") inter(i % 2 == 1);
  translate(S * [BELL_LEVER[0], BELL_LEVER[1], 0]) color("DarkGoldenrod") bellLever();
  color("Gold") bell();
  for (i = [0 : ND - 1]) translate(S * [DETENT_NOSES[i][0], DETENT_NOSES[i][1], DETENT_NOSES[i][2]]) color("Wheat") detent();
  if (withFrame) color("SaddleBrown", 0.3) frame();
}
if (PART == "assembly") assembly();
if (PART == "works") assembly(false);
