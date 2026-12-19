// Kelvin's tide predictor -- Babbage's Hall
//
// Every printed part, in millimetres, from geometry.scad, which the
// simulation writes (TP_EXPORT=1: lib/export.lua): the gears' outlines are
// the same involutes the simulation's gears are built from, and every
// shaft, pulley and rail is where the simulation has it. make-stls.sh (one
// folder up) makes them all; by hand:
//
//   openscad -o gear-21.stl -D 'PART="print-gear"' -D Z=21 tide-predictor.scad
//
// THE LAYOUT (as the simulation: x along the machine, to the right; y up
// from the table; z toward you from the main shaft's axis). The back plate
// (cut, cut-plate.svg) stands with its face at z = ZBACK. The main shaft
// runs along it at y = MAIN_Y, z = 0, in bearing blocks. Each column has a
// frame: a rear and a front strap (ZR0..ZR1, ZS0..ZS1), joined top and
// bottom, held off the plate by two feet; its three shafts run in both
// straps: the drive shaft (its mitre gear behind, turned by the main
// shaft's), the middle shaft, the crank shaft. The crank's disc turns in
// front of the front strap (ZD0..ZD1); its pin runs in the slot of a yoke
// that slides on two rails, RAIL_DX either side, held by the frame's arms;
// the yoke carries its pulley in the cord's plane, z = ZF. The fixed
// pulleys between the columns, and the guide, turn on arms from the
// frames.
//
// PARTS
//   print-gear  Z=n          a spur gear of n teeth, with its hub
//   print-pair  ZB=b ZC=c    the middle shaft's two gears, one piece
//   print-crank I=i          column i's crank disc, its slot as long as its
//                            crank's longest throw (the Moon's node cycle)
//   print-pinblock           the crank pin's block, its pin, a nut inside
//   print-yoke I=i           column i's yoke: its slot, its rails' bosses,
//                            its pulley's post
//   print-pulley R=r         a pulley, its groove's bottom at radius r
//   print-frame I=i          column i's frame: two straps, top and bottom,
//                            the rails' arms
//   print-foot               a frame's foot, to the back plate (two a frame)
//   print-bearing            a main shaft bearing block
//   print-arm J=j            the arm a fixed pulley (or the guide) turns on
//   print-pen                the pen's carriage, on two rails
//   cut-plate                the back plate's outline and holes (2D: svg)
// The mitre gears are the Differential's (its spider: 24 of them).
//
// LOOKS (the exhibit draws its parts with these, each in its body's own
// frame): look_main(), look_drive(i), look_mid(i), look_crank(i, phi, a),
// look_yoke(i), look_pulley(r), and look_still(): every frame, foot, arm,
// bearing and rail, in place.

include <geometry.scad>
use <../../Differential/parts/differential.scad>     // (its bevel(): the mitre gears)

PART = "";
Z = 21; ZB = 32; ZC = 53; I = 0; R = 15; J = 0;

BORE = 5.3;                     // 5 mm steel rods
HUB_D = 12;
ROD_CLEAR = 5.6;                // a rod turning in a printed strap
RAIL_D = 4.3;                   // the yokes' rails, 4 mm rods
M3 = 3.4; M3_NUT = 6.4; M3_NUT_T = 2.6;
$fn = 48;

function col(i) = COLUMNS[i];
function throw(i) = col(i)[6];

// ---------------------------------------------------------------- gears
module gear2d(z) polygon(spur_outline(z));
// (glued to its rod, as the Differential's: there is no room for hubs
// between the straps)
module gear(z) {
  difference() {
    linear_extrude(W) gear2d(z);
    translate([0, 0, -1]) cylinder(d = BORE, h = W + 2);
  }
}
// the middle shaft's pair: b at L1, c at L2 (1 mm apart, the hub between)
module pair(b, c) {
  difference() {
    union() {
      linear_extrude(W) gear2d(b);
      translate([0, 0, L2 - L1]) linear_extrude(W) gear2d(c);
      cylinder(d = HUB_D, h = L2 - L1 + W);
    }
    translate([0, 0, -1]) cylinder(d = BORE, h = 2 * W + 4);
  }
}

// ---------------------------------------------------------------- crank
// a disc on the crank shaft, in front of the frame: a blind bore behind
// (a set screw), a channel across its face for the pin's block, and a
// screw along the channel through the rim that sets the block's throw
// (the operator's adjustment: the crank's length by the year)
CH_W = 8.4; CH_D = 4; BLOCK = 8;
module crank(i) {
  t = throw(i);
  rr = max(14, t + BLOCK / 2 + 6);
  th = ZD1 - ZD0;
  difference() {
    cylinder(r = rr, h = th, $fn = 96);
    translate([0, 0, -1]) cylinder(d = BORE, h = th - CH_D + 1 - 1);                  // (the blind bore)
    translate([0, 0, 2.5]) rotate([90, 0, 0]) cylinder(d = 3, h = rr + 1);            // (its set screw)
    translate([-BLOCK / 2 - 0.5, -CH_W / 2, th - CH_D]) cube([t + BLOCK + 1, CH_W, CH_D + 1]);   // (the channel)
    translate([0, 0, th - CH_D / 2]) rotate([0, 90, 0]) cylinder(d = M3, h = rr + 1);  // (the throw's screw)
  }
}
module pinblock() {
  difference() {
    union() {
      cube([BLOCK, BLOCK - 0.4, CH_D], center = false);
      translate([BLOCK / 2, (BLOCK - 0.4) / 2, 0]) cylinder(d = 2 * PIN_R, h = CH_D + (ZF + PIN_DZ + 6) - ZD1);
    }
    translate([-1, (BLOCK - 0.4) / 2, CH_D / 2]) rotate([0, 90, 0]) cylinder(d = M3, h = BLOCK + 2);
    translate([BLOCK / 2 - M3_NUT_T / 2, (BLOCK - 0.4) / 2, CH_D / 2]) rotate([0, 90, 0])
      rotate([0, 0, 30]) cylinder(d = M3_NUT / cos(30) + 0.2, h = M3_NUT_T, $fn = 6);
    translate([BLOCK / 2 - M3_NUT_T / 2, (BLOCK - 0.4) / 2 - (M3_NUT / cos(30)) / 2, CH_D / 2])
      cube([M3_NUT_T, M3_NUT / cos(30), CH_D]);                                      // (the nut drops in from above)
  }
}

// ---------------------------------------------------------------- yoke
// the slot plate (behind the cord's plane, where the pin is), the rails'
// bosses either side, and a post for the pulley's bolt
SLOT_T = 10;
module yoke(i) {
  t = throw(i);
  sl = 2 * PIN_R + SLOT_GAP;
  half = max(t + PIN_R + 2, RAIL_DX + 5);
  hgt = sl + 2 * 5;
  z0 = ZF + PIN_DZ - SLOT_T / 2;
  translate([0, 0, -z0]) difference() {
    union() {
      translate([-half, -hgt / 2, z0]) cube([2 * half, hgt, SLOT_T]);
      for (sx = [-1, 1]) translate([sx * RAIL_DX, -hgt / 2 - 4, z0 + SLOT_T / 2]) rotate([-90, 0, 0]) cylinder(d = 9, h = hgt + 8);
      translate([0, 0, z0 + SLOT_T]) cylinder(d = 9, h = (ZF - 6) - (z0 + SLOT_T));     // (the pulley's post)
    }
    translate([-t - PIN_R - 1, -sl / 2, z0 - 1]) cube([2 * (t + PIN_R + 1), sl, SLOT_T + 2]);  // (the slot)
    for (sx = [-1, 1]) translate([sx * RAIL_DX, -hgt, z0 + SLOT_T / 2]) rotate([-90, 0, 0]) cylinder(d = RAIL_D, h = 2 * hgt);
    translate([0, 0, z0]) cylinder(d = 2.8, h = ZF);                                  // (the pulley's bolt, tapped M3)
  }
}

// ---------------------------------------------------------------- pulleys
module pulley(r) {
  difference() {
    rotate_extrude($fn = 96) polygon([[1.8, 0], [r + 3, 0], [r + 3, 1.5], [r, 4.5], [r, 7.5], [r + 3, 10.5], [r + 3, 12], [1.8, 12]]);
    translate([0, 0, -1]) cylinder(d = M3, h = 14);
  }
}

// ---------------------------------------------------------------- frames
// column i's frame, drawn in place about its own x: the two straps, joined
// at the bottom and the top; holes where its shafts run; the rails' arms
STRAP_W = 16;
function shaftYs(i) = col(i)[1] == [] ? [col(i)[3]] : [col(i)[3], col(i)[4], col(i)[5]];
module frame(i) {
  difference() {
    union() {
      for (z = [[ZR0, ZR1], [ZS0, ZS1]]) translate([-STRAP_W / 2, YB, z[0]]) cube([STRAP_W, YT - YB, z[1] - z[0]]);
      for (y = [YB, YT - 10]) translate([-STRAP_W / 2, y, ZR0]) cube([STRAP_W, 10, ZS1 - ZR0]);
      // the rails' arms: from the front strap's top and bottom out to the rails
      for (y = [YB, YT - 10]) translate([-RAIL_DX - 5, y, ZS0]) cube([2 * RAIL_DX + 10, 10, ZF + PIN_DZ - ZS0 + 5]);
      for (y = shaftYs(i)) translate([0, y, L2 + W + 1]) cylinder(d = 14, h = ZS1 - (L2 + W + 1));   // (the front bearings, longer)
    }
    for (y = shaftYs(i)) translate([0, y, ZR0 - 1]) cylinder(d = ROD_CLEAR, h = ZS1 - ZR0 + 2);
    for (y = [YB, YT - 10], sx = [-1, 1]) translate([sx * RAIL_DX, y - 1, ZF + PIN_DZ]) rotate([-90, 0, 0]) cylinder(d = RAIL_D - 0.2, h = 12);
    for (y = [YB + 5, YT - 5]) translate([0, y, ZR0 - 1]) cylinder(d = M3, h = 12);   // (the feet's bolts)
  }
}
module foot() {                 // from the back plate to the rear strap: 16 x 10, bolted at each end
  L = ZR0 - ZBACK;
  difference() {
    translate([-STRAP_W / 2, -5, 0]) cube([STRAP_W, 10, L]);
    for (s = [-1, 1]) translate([s * 4, 0, -1]) cylinder(d = M3, h = 12);           // (into the plate)
    translate([0, 0, L - 11]) cylinder(d = M3, h = 12);                             // (into the strap)
  }
}
module bearing() {              // the main shaft's: a block on the plate, its bore at z = 0
  L = -ZBACK;
  difference() {
    union() { translate([-6, -10, 0]) cube([12, 20, L]); translate([0, 0, L]) rotate([0, 90, 0]) cylinder(d = 14, h = 12, center = true); }
    translate([0, 0, L]) rotate([0, 90, 0]) cylinder(d = ROD_CLEAR, h = 14, center = true);
    for (s = [-1, 1]) translate([0, s * 6, -1]) cylinder(d = M3, h = 12);
  }
}
// a fixed pulley's (or the guide's) arm: bolted to the front strap of the
// column to its left at the pulley's height, across to its stud
module arm(j) {
  s = STUDS[j];
  dx = s[0] - col(min(j, len(COLUMNS) - 1))[2];   // (each from the column to its left: the guide from the last)
  difference() {
    union() {
      translate([-STRAP_W / 2, -6, ZS1]) cube([dx + STRAP_W / 2 + 6, 12, 4]);
      translate([dx, 0, ZS1]) cylinder(d = 12, h = (ZF - 6) - ZS1);
    }
    translate([0, 0, ZS1 - 1]) cylinder(d = M3, h = 6);
    translate([dx, 0, ZS1]) cylinder(d = 2.8, h = ZF);
  }
}
module pen() {                  // the pen's carriage: a block on two 4 mm rails, a holder for a fine pen
  difference() {
    translate([-14, -8, 0]) cube([28, 16, 12]);
    for (sx = [-1, 1]) translate([sx * 9, -10, 6]) rotate([-90, 0, 0]) cylinder(d = RAIL_D, h = 20);
    translate([0, 0, -1]) cylinder(d = 6.4, h = 14);                                 // (the pen, pushed in from the front)
    translate([0, 0, 6]) rotate([90, 0, 0]) cylinder(d = 2.8, h = 10);              // (the cord's screw eye, on top: tapped M3)
  }
}
module plate2d() {
  difference() {
    square([PLATE_W, PLATE_H]);
    for (i = [0 : len(COLUMNS) - 1]) {
      x = col(i)[2];
      for (y = [YB + 5, YT - 5], s = [-1, 1]) translate([x + s * 4, y]) circle(d = M3, $fn = 16);
      if (i < len(COLUMNS) - 1) for (s = [-1, 1]) translate([x + SP / 2, MAIN_Y + s * 6]) circle(d = M3, $fn = 16);
    }
    for (s = [-9, 9], y = [20, 300]) translate([PEN_X + s, y]) circle(d = RAIL_D, $fn = 16);  // (the pen's rails' brackets)
  }
}

// ---------------------------------------------------------------- to print
if (PART == "print-gear") gear(Z);                                                        // hub up
if (PART == "print-pair") pair(ZB, ZC);
if (PART == "print-crank") translate([0, 0, ZD1 - ZD0]) rotate([180, 0, 0]) crank(I);   // face down: the channel's floor flat
if (PART == "print-pinblock") pinblock();
if (PART == "print-yoke") yoke(I);
if (PART == "print-pulley") pulley(R);
if (PART == "print-frame") translate([0, -YB, RAIL_DX + 5]) rotate([0, 90, 0]) frame(I);  // on its side: 225 mm long, across the bed's diagonal on a 220 mm bed
if (PART == "print-foot") foot();
if (PART == "print-bearing") bearing();
if (PART == "print-arm") translate([0, 0, -ZS1]) arm(J);
if (PART == "print-pen") pen();
if (PART == "cut-plate") plate2d();

// ---------------------------------------------------------------- views
// the parts in place (the manual's figures and the checks): column i
module columnView(i) {
  c = col(i);
  translate([c[2], 0, 0]) {
    frame(i);
    if (c[1] != []) {
      translate([0, c[3], L1]) gear(c[1][0]);
      translate([0, c[4], L1]) pair(c[1][1], c[1][2]);
      translate([0, c[5], L2]) gear(c[1][3]);
    }
    translate([0, c[5], ZD0]) crank(i);
    translate([0, c[5], ZF + PIN_DZ - SLOT_T / 2]) yoke(i);
    translate([0, c[5], ZF - 6]) pulley(RU);
  }
}
if (PART == "column") columnView(I);
if (PART == "assembly") for (i = [0 : len(COLUMNS) - 1]) columnView(i);

// the checks (make-stls.sh): each must come out empty. Column i's frame
// against its gears and crank (the crank as a disc swept round: any
// angle), and against its yoke and pulley at both ends of their travel
module turning(i) {
  c = col(i);
  if (c[1] != []) {
    translate([0, c[3], L1]) cylinder(r = M * c[1][0] / 2 + M, h = W);
    translate([0, c[4], L1]) cylinder(r = M * c[1][1] / 2 + M, h = W);
    translate([0, c[4], L2]) cylinder(r = M * c[1][2] / 2 + M, h = W);
    translate([0, c[5], L2]) cylinder(r = M * c[1][3] / 2 + M, h = W);
  }
  translate([0, c[5], ZD0]) cylinder(r = max(14, throw(i) + BLOCK / 2 + 6), h = ZD1 - ZD0);
}
module riding(i, dy) {
  c = col(i);
  translate([0, c[5] + dy, ZF + PIN_DZ - SLOT_T / 2]) yoke(i);
  translate([0, c[5] + dy, ZF - 6]) pulley(RU);
}
if (PART == "check-turning") intersection() { frame(I); turning(I); }
if (PART == "check-riding") intersection() { frame(I); union() { riding(I, -throw(I)); riding(I, throw(I)); } }
// column i and the next, side by side: nothing of one in the other (the
// arm column i's fixed pulley turns on, with its pulley, counted as i's)
module whole(i) translate([col(i)[2], 0, 0]) {
  frame(i); turning(i); riding(i, -throw(i)); riding(i, throw(i));
  translate([0, STUDS[i][1], 0]) arm(i);
  translate([STUDS[i][0] - col(i)[2], STUDS[i][1], ZF - 6]) pulley(STUDS[i][2]);
}
if (PART == "check-neighbours") intersection() { whole(I); whole(I + 1); }

// ---------------------------------------------------------------- looks
PH = 11.25;                     // (a column's mitre turned half a tooth to mesh)
ROD = 5;
module rod(z0, z1) translate([0, 0, z0]) cylinder(d = ROD, h = z1 - z0, $fn = 16);
function midX() = (col(0)[2] + col(len(COLUMNS) - 1)[2]) / 2;
module look_main() {
  for (i = [0 : len(COLUMNS) - 1]) translate([0, 0, col(i)[2] - midX() - APEX]) bevel();
  rod(col(0)[2] - midX() - SP / 2 - 20, col(len(COLUMNS) - 1)[2] - midX() + 10);
}
module colMitre() translate([0, 0, APEX]) rotate([180, 0, 0]) rotate([0, 0, PH]) bevel();
module look_drive(i) {
  t = col(i)[1];
  colMitre();
  translate([0, 0, L1]) rotate(90) gear(t[0]);
  rod(APEX - 8, ZS1 + 2);
}
module look_mid(i) {
  t = col(i)[1];
  translate([0, 0, L1]) rotate(270 + 180 / t[1]) gear(t[1]);
  translate([0, 0, L2]) rotate(90) gear(t[2]);
  translate([0, 0, L1 + W]) cylinder(d = HUB_D, h = L2 - L1 - W);
  rod(ZR0 - 2, ZS1 + 2);
}
module look_crank(i, phi, a) {
  t = col(i)[1];
  if (t == []) { colMitre(); rod(APEX - 8, ZD0 + 4); }
  else { translate([0, 0, L2]) rotate(270 + 180 / t[3]) gear(t[3]); rod(ZR0 - 2, ZD0 + 4); }
  translate([0, 0, ZD0]) rotate(phi) crank(i);
  rotate(phi) translate([a - BLOCK / 2, -(BLOCK - 0.4) / 2, ZD1 - CH_D]) pinblock();
}
module look_yoke(i) {           // (its body's origin: the pulley's centre, in the cord's plane)
  translate([0, 0, PIN_DZ - SLOT_T / 2]) yoke(i);
  translate([0, 0, -6]) pulley(RU);
}
module look_pulley(r) translate([0, 0, -6]) pulley(r);
module look_still() {
  for (i = [0 : len(COLUMNS) - 1]) translate([col(i)[2], 0, 0]) {
    frame(i);
    for (y = [YB + 5, YT - 5]) translate([0, y, ZBACK]) foot();
    translate([0, STUDS[i][1], 0]) arm(i);
    for (sx = [-1, 1]) translate([sx * RAIL_DX, YB, ZF + PIN_DZ]) rotate([-90, 0, 0]) cylinder(d = 4, h = YT - YB, $fn = 12);
    if (i < len(COLUMNS) - 1) translate([SP / 2, MAIN_Y, ZBACK]) bearing();
  }
  j = len(COLUMNS);
  translate([col(j - 1)[2], STUDS[j][1], 0]) arm(j);
}
