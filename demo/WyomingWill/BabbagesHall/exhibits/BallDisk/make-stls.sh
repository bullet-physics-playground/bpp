#!/bin/bash
# make-stls.sh -- every printable part of Thomson's integrator, into stl/,
# each turned the way it should lie on the printer's bed. Needs openscad.
cd "$(dirname "$0")/parts" || exit 1
OPENSCAD=${OPENSCAD:-openscad}
mkdir -p ../stl
part() { out=$1; shift; echo "  stl/$out"; "$OPENSCAD" -o "../stl/$out" "$@" ball-disk.scad >/dev/null 2>&1; }
part pillar.stl      -D 'PART="pillar"'
part disc.stl        -D 'PART="disc"'
part disc-index.stl  -D 'PART="disc-index"'
part cylinder.stl    -D 'PART="cylinder"'
part dial.stl        -D 'PART="dial"'
part dial-index.stl  -D 'PART="dial-index"'
part cyl-post.stl    -D 'PART="cyl-post"'
part rail-post.stl   -D 'PART="rail-post"'
part carriage.stl    -D 'PART="carriage"'
part knob.stl        -D 'PART="knob"'
part pointer.stl     -D 'PART="pointer"'
part scale.stl       -D 'PART="scale"'
echo "paint the marks), disc-index, cylinder (on end), dial, dial-index, cyl-post (two), rail-post (two),"
echo "carriage, knob, scale. Mark the dial and the scale with a fine pen, or print them in two colours."
echo "Buy: a 1 inch (25.4 mm) steel ball; two 8 mm steel rods 270 mm long (the rails); an 8 mm"
echo "steel shaft 60 mm long and two 608 bearings (the disc); a 6 mm steel rod 225 mm long (the"
echo "cylinder's shaft); M3 screws. README.md says how they go together."
