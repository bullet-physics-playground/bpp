#!/bin/sh
# make-stls.sh -- every printable part of the Digi-Comp II (as built so far,
# step 2f), into stl/, each turned to lie on the printer's bed (millimetres).
#
#   ./make-stls.sh            (needs openscad; bpp to refresh geometry.scad)
#   BPP=/path/to/bpp ./make-stls.sh
#
# parts/geometry.scad is written by the exhibit from digicomp2-geometry.lua
# (DC_EXPORT=1); without bpp, the one that is there is used.
set -e
cd "$(dirname "$0")"
BPP=${BPP:-bpp}
OPENSCAD=${OPENSCAD:-openscad}
mkdir -p stl
if command -v "$BPP" >/dev/null 2>&1; then
  DC_EXPORT=1 DC_TOUR=0 HOLD_S=0 "$BPP" -f digicomp2.lua -n 1 >/dev/null 2>&1 \
    && echo "geometry: parts/geometry.scad, from lib/digicomp2-geometry.lua" \
    || echo "geometry: bpp didn't run; using the parts/geometry.scad that is there"
else
  echo "geometry: no bpp; using the parts/geometry.scad that is there"
fi
cd parts
part() { out=$1; shift; echo "  stl/$out"; "$OPENSCAD" -o "../stl/$out" "$@" digicomp2.scad >/dev/null 2>&1; }
part rocker.stl     -D 'PART="print-rocker"'
part foot.stl       -D 'PART="print-foot"'
part flap.stl       -D 'PART="print-flap"'
part wheel.stl      -D 'PART="print-wheel"'
part star.stl       -D 'PART="print-star"'
part anchor.stl     -D 'PART="print-anchor"'
part trip-down-arm.stl -D 'PART="print-trip-down-arm"'
part trip-eye.stl   -D 'PART="print-trip-eye"'
part trip-lever.stl -D 'PART="print-trip-lever"'
part shutter.stl    -D 'PART="print-shutter"'
part comp-knob.stl  -D 'PART="print-comp-knob"'
part ratchet.stl    -D 'PART="print-ratchet"'
part drum-top.stl   -D 'PART="print-drum-top"'
part spool.stl      -D 'PART="print-spool"'
part coupler.stl    -D 'PART="print-coupler"'
part drum-bracket.stl -D 'PART="print-drum-bracket"'
part pulley.stl     -D 'PART="print-pulley"'
part pulley-bracket.stl -D 'PART="print-pulley-bracket"'
part cup.stl        -D 'PART="print-cup"'
part ovf-shutter.stl -D 'PART="print-ovf-shutter"'
for i in 0 1; do
  for j in 0 1 2 3 4 5 6 7 8; do
    part "upper-$i-$j.stl" -D "PART=\"print-upper-$i-$j\""
    part "lower-$i-$j.stl" -D "PART=\"print-lower-$i-$j\""
  done
done
part foot-back-1.stl -D 'PART="print-foot-back-1"'
part foot-back-2.stl -D 'PART="print-foot-back-2"'
part foot-front.stl -D 'PART="print-foot-front"'
echo "Print: rocker x13, foot x13, flap x7, shutter x6, foot-back-1 x2, foot-back-2 x2, foot-front x2; wheel, star,"
echo "anchor, trip-lever, trip-down-arm, trip-eye, ovf-shutter, comp-knob, ratchet, drum-top,"
echo "spool, coupler, drum-bracket, pulley, pulley-bracket, cup and every upper-i-j and"
echo "lower-i-j tile once. Cut the lower board from 6 mm plywood; buy the damper (README.md)."
