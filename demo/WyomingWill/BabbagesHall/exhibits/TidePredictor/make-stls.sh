#!/bin/sh
# make-stls.sh -- every printable part of Kelvin's tide predictor, into
# stl/, each turned to lie on the printer's bed; the back plate's outline
# and holes, for cutting from 6 mm plywood or acrylic (stl/cut-plate.svg);
# and the checks that nothing runs into anything (each must come out empty).
#
#   ./make-stls.sh            (needs openscad; bpp to refresh geometry.scad)
#   BPP=/path/to/bpp ./make-stls.sh
#   CHECKS=0 ./make-stls.sh   (without the checks: they take a few minutes)
#
# The parts' numbers come from the simulation (lib/export.lua writes
# parts/geometry.scad): the gears' trains and outlines, where every shaft,
# rail and pulley goes, and each crank's longest throw.
set -e
cd "$(dirname "$0")"
BPP=${BPP:-bpp}
OPENSCAD=${OPENSCAD:-openscad}
mkdir -p stl
if command -v "$BPP" >/dev/null 2>&1; then
  TP_EXPORT=1 TP_LOOKS=0 TP_TOUR=0 HOLD_S=0 "$BPP" -f tide-predictor.lua -n 1 >/dev/null 2>&1 \
    && echo "geometry: parts/geometry.scad, from lib/machine.lua" \
    || echo "geometry: bpp didn't run; using the parts/geometry.scad that is there"
else
  echo "geometry: no bpp; using the parts/geometry.scad that is there"
fi
cd parts
part() { out=$1; shift; echo "  stl/$out"; "$OPENSCAD" -o "../stl/$out" "$@" tide-predictor.scad >/dev/null 2>&1; }

# the columns, from geometry.scad: index name a b c d
cols=$(sed -n 's/^  \["\([A-Z0-9]*\)", \[\([0-9, ]*\)\].*/\1 \2/p' geometry.scad | tr -d ',' | awk '{print NR-1, $0}')
echo "$cols" | while read i name a b c d; do
  if [ -n "$a" ]; then
    part "gear-$name-a-$a.stl" -D 'PART="print-gear"' -D "Z=$a"
    part "gear-$name-bc-$b-$c.stl" -D 'PART="print-pair"' -D "ZB=$b" -D "ZC=$c"
    part "gear-$name-d-$d.stl" -D 'PART="print-gear"' -D "Z=$d"
  fi
  part "crank-$name.stl" -D 'PART="print-crank"' -D "I=$i"
  part "yoke-$name.stl"  -D 'PART="print-yoke"'  -D "I=$i"
  part "frame-$name.stl" -D 'PART="print-frame"' -D "I=$i"
  part "arm-after-$name.stl" -D 'PART="print-arm"' -D "J=$i"
done
n=$(echo "$cols" | wc -l)
part arm-guide.stl       -D 'PART="print-arm"' -D "J=$n"
part pinblock.stl        -D 'PART="print-pinblock"'
part pulley-yoke.stl     -D 'PART="print-pulley"' -D "R=$(sed -n 's/^RU = \(.*\);/\1/p' geometry.scad)"
part pulley-fixed.stl    -D 'PART="print-pulley"' -D "R=$(sed -n 's/^RL = \(.*\);/\1/p' geometry.scad)"
part pulley-guide.stl    -D 'PART="print-pulley"' -D "R=$(sed -n 's/^RG = \(.*\);/\1/p' geometry.scad)"
part foot.stl            -D 'PART="print-foot"'
part bearing.stl         -D 'PART="print-bearing"'
part pen.stl             -D 'PART="print-pen"'
part cut-plate.svg       -D 'PART="cut-plate"'
# the paper's drive
part helix-14.stl        -D 'PART="print-helix"' -D Z=14
part helix-28.stl        -D 'PART="print-helix"' -D Z=28
part drum-low.stl        -D 'PART="print-drum-low"'
part drum-high.stl       -D 'PART="print-drum-high"'
part bracket-drum.stl    -D 'PART="print-spindle-bracket"' -D "Z=$(sed -n 's/.*DRUM_Z = \([0-9.]*\);.*/\1/p' geometry.scad)"
part bracket-roll.stl    -D 'PART="print-spindle-bracket"' -D 'Z=SUPPLY_Z'
part standoff.stl        -D 'PART="print-standoff"'
part cut-platen.svg      -D 'PART="cut-platen"'
echo "Print: each column's own parts once (gears, crank, yoke, frame, arm), the guide's arm once;"
echo "  pinblock x$n, pulley-yoke x$n, pulley-fixed x$n, pulley-guide x1, foot x$((2 * n)), bearing x$((n - 1)), pen x1;"
echo "  and the Differential's spider gear x$((2 * n)) (its make-stls.sh: the mitre gears);"
echo "  the paper's drive: helix-14, helix-28, drum-low, drum-high, standoff x4, bracket-drum x2, bracket-roll x2,"
printf 'include <tide-predictor.scad>\necho(NB = len(extraBearings()));\n' > tp-count.scad
nb=$("$OPENSCAD" -o /tmp/tp-count.echo tp-count.scad >/dev/null 2>&1; sed -n 's/.*NB = \([0-9]*\).*/\1/p' /tmp/tp-count.echo); rm -f tp-count.scad
echo "  and bearing x$nb more (the main shaft, out to the drum)."

if [ "${CHECKS:-1}" != "0" ]; then
  echo "checks (each must be empty):"
  bad=0
  i=0
  while [ $i -lt $n ]; do
    for c in turning riding; do
      if ! "$OPENSCAD" -o /tmp/tp-check.stl -D "PART=\"check-$c\"" -D "I=$i" tide-predictor.scad 2>&1 | grep -q "empty"; then
        echo "  column $i: $c runs into its frame"; bad=1
      fi
    done
    if [ $i -lt $((n - 1)) ] && ! "$OPENSCAD" -o /tmp/tp-check.stl -D 'PART="check-neighbours"' -D "I=$i" tide-predictor.scad 2>&1 | grep -q "empty"; then
      echo "  columns $i and $((i + 1)) run into each other"; bad=1
    fi
    i=$((i + 1))
  done
  for c in drum roll maingear; do
    if ! "$OPENSCAD" -o /tmp/tp-check.stl -D "PART=\"check-$c\"" tide-predictor.scad 2>&1 | grep -q "empty"; then
      echo "  the paper's drive: $c runs into something"; bad=1
    fi
  done
  [ $bad = 0 ] && echo "  all empty: nothing runs into anything" || exit 1
fi
