// The manual's views (manual/make-figures.py): the printed parts, put
// together as in parts/tide-predictor.scad, coloured.
include <../parts/tide-predictor.scad>
VIEW = "";
BRASSC = [0.78, 0.62, 0.35];
IRONC = [0.40, 0.44, 0.45];
STEELC = [0.70, 0.72, 0.75];
// a column (M2's, the last): its frame, its gears, its crank, its yoke and pulley
module colourColumn(i, phi, a) {
  c = col(i);
  color(IRONC) frame(i);
  color(STEELC) for (sx = [-1, 1]) translate([sx * RAIL_DX, YB, ZF + PIN_DZ]) rotate([-90, 0, 0]) cylinder(d = 4, h = YT - YB, $fn = 12);
  color(BRASSC) {
    translate([0, c[3], 0]) look_drive(i);
    translate([0, c[4], 0]) look_mid(i);
    translate([0, c[5], 0]) look_crank(i, phi, a);
    translate([0, c[5] + a * sin(phi), ZF]) look_yoke(i);
  }
}
// (turned so the machine's up, y, is OpenSCAD's up, z)
if (VIEW == "column") rotate([90, 0, 0]) colourColumn(8, 60, 4.5);       // (K1: its crank small, its gears in view)
if (VIEW == "crank") rotate([90, 0, 0]) color(BRASSC) look_crank(len(COLUMNS) - 1, 0, 30);
