#!/bin/bash
# make-stls.sh -- every printable part of the planimeter, into stl/, each
# turned the way it should lie on the printer's bed. Needs openscad.
cd "$(dirname "$0")/parts" || exit 1
OPENSCAD=${OPENSCAD:-openscad}
mkdir -p ../stl
part() { out=$1; shift; echo "  stl/$out"; "$OPENSCAD" -o "../stl/$out" "$@" planimeter.scad >/dev/null 2>&1; }
part pole.stl        -D 'PART="pole"'
part pole-arm.stl    -D 'PART="pole-arm"'
part tracer-arm.stl  -D 'PART="tracer-arm"'
part knob.stl        -D 'PART="knob"'
part wheel.stl       -D 'PART="wheel"'
echo "Print: pole, pole-arm, tracer-arm, knob, wheel (the wheel at 0.1 mm layers). The board is any"
echo "flat board, plywood or MDF, 45 x 65 cm (the pole inside: 66 x 66)."
echo "Print the figures at their true size (manual/sheet-outside.pdf, sheet-inside.pdf: at 100%, or"
echo "tiled) and tape the paper down."
echo "Buy: a 6 mm steel ball and a 3 mm pin 10 mm long (the elbow: glue the ball on the pin), a"
echo "3 mm pin 25 mm long (the pole's pivot), a 2 mm steel axle 30 mm long with its ends pointed,"
echo "two M3 grub screws with cone points (the centres), a sewing needle (the pole's point), a"
echo "1 mm pin 20 mm long (the tracer's point), two M8 nuts (the carriage's weight), steel shot or"
echo "lead for the pole's dish (about 100 g)."
