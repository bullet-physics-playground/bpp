// differential-analyser.scad: what the Differential Analyser's exhibit draws
// with OpenSCAD (Babbage's Hall, east bay 10): its gears and screw threads, in
// millimetres. The mitre gears are the Differential's, whose teeth the
// physics' hulls (mitre-hulls.lua) were made from: so what you see mesh is
// what meshes. Not yet a set of parts to print.
use <../../Differential/parts/differential.scad>     // (its bevel())
module mitre() bevel();                              // (its back at z = 0, the apex at z = 30)
// a disc, 16 cm across, 1 cm thick, flat side up, its middle at 0
module disc() cylinder(d = 160, h = 10, center = true, $fn = 120);
// a screw thread about z, its middle at 0: len long, lead mm a turn; hand 1 right, -1 left
module thread(len, lead, hand) translate([0, 0, -len / 2])
  linear_extrude(height = len, twist = -360 * hand * len / lead, slices = ceil(16 * len / lead), convexity = 4)
    translate([1.1, 0]) circle(r = 3.1, $fn = 20);
// a belt pulley about z, its middle at 0: radius r, w wide, five holes so that its turning shows
module pulley(r, w) difference() {
  cylinder(r = r, h = w, center = true, $fn = 60);
  for (a = [0 : 72 : 359]) rotate(a) translate([r * 0.62, 0]) cylinder(r = r * 0.17, h = w + 2, center = true, $fn = 20);
}
// an electric motor: its shaft's end at z = 0 pointing +z, the body behind it
// (d across, l long), ribbed, on feet h below the shaft
module motor(d, l, h) {
  translate([0, 0, -4]) cylinder(d = 6, h = 4, $fn = 20);
  translate([0, 0, -10]) cylinder(d1 = d * 0.92, d2 = d * 0.5, h = 6, $fn = 60);
  translate([0, 0, -l + 5]) cylinder(d = d * 0.88, h = l - 15, $fn = 60);
  for (a = [0 : 15 : 359]) rotate(a) translate([d * 0.43, -0.9, -l + 9]) cube([d * 0.07, 1.8, l - 22]);
  translate([0, 0, -l]) cylinder(d1 = d * 0.6, d2 = d * 0.92, h = 6, $fn = 60);
  translate([-d * 0.17, d * 0.40, -l * 0.72]) cube([d * 0.34, d * 0.2, l * 0.38]);      // (its terminal box)
  for (z = [-l + 8, -18]) translate([-d * 0.42, -h, z]) cube([d * 0.84, h - d * 0.25, 5]);
  translate([-d * 0.55, -h, -l + 4]) cube([d * 1.1, 3, l - 13]);
}
// a small spur gear about z, its middle at 0: z teeth of module m, w thick, a tooth along +x, a hole d across
module small(z, m, w, d) {
  rp = m * z / 2; ra = rp + 0.9 * m; rf = rp - 1.15 * m; a = 360 / z;
  difference() {
    linear_extrude(height = w, center = true, convexity = 6) union() {
      circle(r = rf, $fn = 60);
      for (i = [0 : z - 1]) rotate(i * a) polygon([[rf - 0.2, -rf * sin(a * 0.36)], [rp, -rp * sin(a * 0.235)], [ra, -ra * sin(a * 0.11)],
                                                    [ra, ra * sin(a * 0.11)], [rp, rp * sin(a * 0.235)], [rf - 0.2, rf * sin(a * 0.36)]]);
    }
    cylinder(d = d, h = w + 2, center = true, $fn = 24);
  }
}
// a ring gear with its teeth on its face (a crown wheel), about z: n teeth at
// radius r, its back at z = 0, the teeth standing toward -z; w thick
module crown(n, r, w) {
  difference() { cylinder(r = r + 2, h = w, $fn = 90); translate([0, 0, -1]) cylinder(r = 4, h = w + 2, $fn = 30); }
  for (i = [0 : n - 1]) rotate(i * 360 / n) translate([r - 1.6, -0.75, -2]) cube([3.2, 1.5, 2]);
}
// the differential's cage, about z: from z = 0 (the ring gear's back) forward len, radius r
module cage(r, len) {
  for (a = [0, 180]) rotate(a) translate([r - 1.2, -2, 0]) cube([2.4, 4, len]);
  translate([0, 0, len - 1.5]) difference() { cylinder(r = r + 1.2, h = 1.5, $fn = 60); translate([0, 0, -1]) cylinder(r = 3.5, h = 4, $fn = 30); }
}
