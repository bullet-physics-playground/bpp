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
