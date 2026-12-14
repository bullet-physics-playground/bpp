#!/bin/sh
# make-stls.sh -- every printable part of Schickard's calculating clock, into
# stl/, each turned to lie on the printer's bed; and the two plates'
# outlines, for cutting from 4 mm acrylic instead.
#
#   ./make-stls.sh            (needs openscad; bpp to refresh geometry.scad)
#   BPP=/path/to/bpp ./make-stls.sh
set -e
cd "$(dirname "$0")"
BPP=${BPP:-bpp}
OPENSCAD=${OPENSCAD:-openscad}
mkdir -p stl
if command -v "$BPP" >/dev/null 2>&1; then
  SK_EXPORT=1 SK_TOUR=0 HOLD_S=0 "$BPP" -f schickard.lua -n 1 >/dev/null 2>&1 \
    && echo "geometry: parts/geometry.scad, from lib/schickard-geometry.lua" \
    || echo "geometry: bpp didn't run; using the parts/geometry.scad that is there"
else
  echo "geometry: no bpp; using the parts/geometry.scad that is there"
fi
cd parts
part() { out=$1; shift; echo "  stl/$out"; "$OPENSCAD" -o "../stl/$out" "$@" schickard.scad >/dev/null 2>&1; }
part digit-a.stl        -D 'PART="print-digitA"'
part digit-b.stl        -D 'PART="print-digitB"'
part dial.stl           -D 'PART="print-dial"'
part intermediate-a.stl -D 'PART="print-interA"'
part intermediate-b.stl -D 'PART="print-interB"'
part bell-lever.stl     -D 'PART="print-bellLever"'
part bell.stl           -D 'PART="print-bell"'
part detent.stl         -D 'PART="print-detent"'
part hanger.stl         -D 'PART="print-hanger"'
part front-plate.stl    -D 'PART="print-front"'
part back-plate.stl     -D 'PART="print-back"'
part base.stl           -D 'PART="print-base"'
part cut-front-plate.svg -D 'PART="cut-front"'
part cut-back-plate.svg  -D 'PART="cut-back"'
echo "Print: digit-a x3, digit-b x3, dial x6, intermediate-a x3, intermediate-b x2, bell-lever, bell, detent x6, hanger x6, front-plate, back-plate, base."
