#!/bin/bash
# check-all.sh -- every exhibit's tour, on its own and inside the hall, or
# only the ones a change can reach. Each prints "RESULT <exhibit> tour: PASS"
# when every reading is right. Run before sending any patch that touches an
# exhibit, the hall or bpp.
#
#   demo/WyomingWill/BabbagesHall/tools/check-all.sh          (from anywhere)
#   BPP=/path/to/bpp tools/check-all.sh
#   ALL=1 tools/check-all.sh                     every line, whatever changed
#   BASE=<ref> tools/check-all.sh                changes since <ref> (default origin/test-harness)
#   DRY=1 tools/check-all.sh                     say which lines would run, and run none
#
# WHAT RUNS (William, 2026-12-03: "if you know the shared files you should
# be able to discern when you need to test everything"). The files changed
# since BASE, committed or not, and new files git doesn't ignore:
#   - bpp itself (src/, bpp.pro, *.pri), the module every exhibit requires
#     (demo/module/), or this script            -> every line
#   - lib/exhibit-table.lua or lib/open-manual.lua (every exhibit loads them)
#                                                -> every line
#   - hall.lua, hall-meshes/, make-labels.py, make-lecterns.py
#                                                -> every line in the hall
#   - a file in exhibits/<Name>/, other than its .md and .pdf documents and
#     its study/, synthesis/, manual/ and photos/ folders (searches, figures
#     (LinkagesWrite's study/ and synthesis/ moved to writing-machines, 2026-12-04)
#     and pictures: no exhibit script loads them; what a search makes for
#     the exhibit, as data/alphabet-built-data.lua, lies in the folder itself)
#                                                -> that exhibit's lines, alone and in the hall
#   - anything else (documents, other demos, tests/)  -> nothing to run
# No exhibit loads another's files (each finds its own with its DIR loop),
# so a change inside one folder reaches only that exhibit. No BASE to
# compare with (not a git checkout, or the ref unknown): every line.
#
# The runs go one at a time: two bpp processes building the same new
# OpenSCAD part at once can collide in bpp's mesh cache (one then fails to
# load it). Every line takes a few hours (the Digi-Comp II about two of
# them, twice).
cd "$(dirname "$0")/../../../.." || exit 1          # the repository's top folder
BPP=${BPP:-}
if [ -z "$BPP" ]; then
  for b in build/release/bpp release/bpp debug/bpp build/debug/bpp "$(command -v bpp)"; do
    [ -x "$b" ] && { BPP=$b; break; }
  done
fi
[ -x "$BPP" ] || [ -n "$DRY" ] || { echo "no bpp found: set BPP=/path/to/bpp"; exit 1; }
H=demo/WyomingWill/BabbagesHall

# -- what changed, and so what runs ------------------------------------------
BASE=${BASE:-origin/test-harness}
EVERY=0; HALLALL=0; TOUCHED=" "                       # (every line; every hall line; the exhibits' folders touched)
why=()
if [ -n "$ALL" ]; then
  EVERY=1; why+=("ALL=1")
elif ! git rev-parse -q --verify "$BASE^{commit}" >/dev/null 2>&1; then
  EVERY=1; why+=("no $BASE to compare with")
else
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    case "$f" in
      src/*|bpp.pro|*.pri|demo/module/*|$H/tools/check-all.sh)
        EVERY=1; why+=("$f (bpp, a shared module or this script)") ;;
      $H/lib/*)
        EVERY=1; why+=("$f (every exhibit loads it)") ;;
      $H/hall.lua|$H/hall-meshes/*|$H/make-labels.py|$H/make-lecterns.py)
        HALLALL=1; why+=("$f (the hall)") ;;
      $H/exhibits/*/*.md|$H/exhibits/*/*/*.md|$H/exhibits/*/*.pdf|$H/exhibits/*/*/*.pdf) ;;
      $H/exhibits/*/study/*|$H/exhibits/*/synthesis/*|$H/exhibits/*/manual/*|$H/exhibits/*/photos/*) ;;
      $H/exhibits/*)
        e=${f#$H/exhibits/}; e=${e%%/*}
        case "$TOUCHED" in *" $e "*) ;; *) TOUCHED="$TOUCHED$e "; why+=("$f (exhibit $e)") ;; esac ;;
    esac
  done < <( { git diff --name-only "$BASE" --; git ls-files --others --exclude-standard; } | sort -u)
fi
if [ $EVERY -eq 1 ]; then echo "every line: ${why[0]}"
elif [ $HALLALL -eq 0 ] && [ "$TOUCHED" = " " ]; then echo "nothing to run: no change since $BASE reaches an exhibit, the hall or bpp (ALL=1 runs every line)"; exit 0
else
  echo "changes since $BASE:"; printf '  %s\n' "${why[@]}" | head -20
  if [ $HALLALL -eq 1 ]; then echo "every line in the hall$([ "$TOUCHED" != " " ] && echo ", and alone:${TOUCHED% }")"
  else echo "these exhibits, alone and in the hall:${TOUCHED% }"; fi
fi

fails=0; ran=0; skipped=0
check() { # exhibit folder, where (alone|hall), name, frames, script, env...
  local ex=$1 where=$2 name=$3 frames=$4 script=$5; shift 5
  if [ $EVERY -eq 0 ]; then
    case "$TOUCHED" in *" $ex "*) ;; *) [ "$where" = hall ] && [ $HALLALL -eq 1 ] || { skipped=$((skipped + 1)); return; } ;; esac
  fi
  if [ -n "$DRY" ]; then printf 'would run: %s\n' "$name"; ran=$((ran + 1)); return; fi
  local out
  out=$(env "$@" timeout 7200 "$BPP" -f "$script" -n "$frames" 2>&1 | grep -E "RESULT|rror" | grep -v ALSA)
  printf '%-34s %s\n' "$name" "$(echo "$out" | tr '\n' ' ')"
  ran=$((ran + 1))
  echo "$out" | grep -q "PASS" || fails=$((fails + 1))
}
check Suanpan alone "Suanpan, on its own"       4000 $H/exhibits/Suanpan/suanpan.lua
check Suanpan alone "Suanpan subtracting, alone" 3600 $H/exhibits/Suanpan/suanpan.lua SU_WAY=subtract
check Suanpan alone "Suanpan multiplying, alone" 12000 $H/exhibits/Suanpan/suanpan.lua SU_WAY=multiply
check SlideRule alone "Slide rule, on its own"    9500 $H/exhibits/SlideRule/slide-rule.lua
check SlideRule alone "Slide rule powers, alone"   3600 $H/exhibits/SlideRule/slide-rule.lua SR_WAY=powers
check NapiersBones alone "Napier's bones, on its own" 12500 $H/exhibits/NapiersBones/napiers-bones.lua
check NapiersBones alone "Genaille's rods, alone"      9000 $H/exhibits/NapiersBones/napiers-bones.lua NB_WAY=genaille
check CombinationLock alone "Combination lock, on its own" 6000 $H/exhibits/CombinationLock/combination-lock.lua
check CombinationLock alone "Combination lock, the safecracker's" 32000 $H/exhibits/CombinationLock/combination-lock.lua LK_WAY=safe
check BeadSort alone "Bead sort, on its own"    4000 $H/exhibits/BeadSort/bead-sort.lua
check BeadSort alone "Spaghetti sort, on its own" 5000 $H/exhibits/BeadSort/bead-sort.lua BS_WAY=spaghetti
check Differential alone "Differential, on its own"  2400 $H/exhibits/Differential/differential.lua
check Schickard alone "Schickard's clock, on its own" 1600 $H/exhibits/Schickard/schickard.lua
check Schickard alone "Schickard's clock, taking away" 1400 $H/exhibits/Schickard/schickard.lua SK_WAY=subtract
check Schickard alone "Schickard's clock, 999,999 + 1"  1200 $H/exhibits/Schickard/schickard.lua SK_WAY=overflow
check Pascaline alone "Pascaline, on its own"     4200 $H/exhibits/Pascaline/pascaline.lua
check Planimeter alone "Planimeter, on its own"   4400 $H/exhibits/Planimeter/planimeter.lua
check Planimeter alone "Planimeter, the pole inside" 6200 $H/exhibits/Planimeter/planimeter.lua PL_WAY=inside
check BallDisk alone "Integrator, on its own"     3200 $H/exhibits/BallDisk/ball-disk.lua
check BallDisk alone "Integrator, squares, alone"  3200 $H/exhibits/BallDisk/ball-disk.lua BD_WAY=square
check BallDisk alone "Integrator, a wave, alone"   2700 $H/exhibits/BallDisk/ball-disk.lua BD_WAY=wave
check DominoAdder alone "Domino Half Adder, on its own" 2400 $H/exhibits/DominoAdder/domino-adder.lua DA_PACE=0
check SlideAdder alone "Slide adder, on its own"   6500 $H/exhibits/SlideAdder/slide-adder.lua
check SlideAdder alone "Slide adder, subtracting"  6500 $H/exhibits/SlideAdder/slide-adder.lua SA_WAY=subtract
check Linkages alone "Linkages, the inverter, alone" 1400 $H/exhibits/Linkages/linkages.lua
check Linkages alone "Linkages, the straight line"  1200 $H/exhibits/Linkages/linkages.lua LN_WAY=line
check Linkages alone "Linkages, multiplying, alone" 1800 $H/exhibits/Linkages/linkages.lua LN_WAY=multiply
check Linkages alone "Linkages, Kempe's, alone"     1300 $H/exhibits/Linkages/linkages.lua LN_WAY=kempe
check LinkagesWrite alone "Linkages that write, built"  12000 $H/exhibits/LinkagesWrite/built.lua
check LinkagesWrite alone "Cursive, built"              2400 $H/exhibits/LinkagesWrite/built.lua BU_FILE=cursive-built-data.lua
check LehmerSieve alone "Lehmer's sieve, on its own"  2600 $H/exhibits/LehmerSieve/lehmer-sieve.lua
check GaltonBoard alone "Galton board, on its own"   6000 $H/exhibits/GaltonBoard/galton.lua
check GaltonBoard alone "Splitter board, on its own" 7000 $H/exhibits/GaltonBoard/splitter-board.lua
check GaltonBoard alone "Splitter board, gambler's ruin" 10000 $H/exhibits/GaltonBoard/splitter-board.lua SB_WALLS=ruin SB_START=1 GB_RUNS=1
check DigiComp2 alone "Digi-Comp II, on its own"  135000 $H/exhibits/DigiComp2/digicomp2.lua
check DifferentialAnalyser alone "Analyser, y'' = y, alone" 900 $H/exhibits/DifferentialAnalyser/differential-analyser.lua DA_WAY=runaway
check DifferentialAnalyser alone "Analyser, y'' = -4y, alone" 1800 $H/exhibits/DifferentialAnalyser/differential-analyser.lua DA_WAY=faster
check DifferentialAnalyser alone "Analyser, dying swing, alone" 3900 $H/exhibits/DifferentialAnalyser/differential-analyser.lua DA_WAY=damped
check DifferentialAnalyser alone "Analyser, falling, alone" 2000 $H/exhibits/DifferentialAnalyser/differential-analyser.lua DA_WAY=falling
check DifferentialAnalyser alone "Analyser, decay, alone" 1100 $H/exhibits/DifferentialAnalyser/differential-analyser.lua DA_WAY=decay
check TidePredictor alone "Tide predictor, on its own" 2200 $H/exhibits/TidePredictor/tide-predictor.lua
check DifferentialAnalyser alone "Differential Analyser, on its own" 3400 $H/exhibits/DifferentialAnalyser/differential-analyser.lua
check Suanpan hall "Suanpan, in the hall"      4600 $H/hall.lua HALL_START=suanpan
check Suanpan hall "Suanpan subtracting, in the hall" 4200 $H/hall.lua HALL_START=subtraction
check Suanpan hall "Suanpan multiplying, in the hall" 12600 $H/hall.lua HALL_START=multiplication
check SlideRule hall "Slide rule, in the hall"   10100 $H/hall.lua HALL_START=slide
check SlideRule hall "Slide rule powers, in the hall" 4200 $H/hall.lua HALL_START=squares
check NapiersBones hall "Napier's bones, in the hall" 13100 $H/hall.lua HALL_START=napier
check NapiersBones hall "Genaille's rods, in the hall" 9600 $H/hall.lua HALL_START=genaille
check CombinationLock hall "Combination lock, in the hall" 6600 $H/hall.lua HALL_START=lock
check CombinationLock hall "Combination lock, safecracker, hall" 32600 $H/hall.lua HALL_START=safecracker
check BeadSort hall "Bead sort, in the hall"   4600 $H/hall.lua HALL_START=bead
check BeadSort hall "Spaghetti sort, in the hall" 5600 $H/hall.lua HALL_START=spaghetti
check Differential hall "Differential, in the hall" 3000 $H/hall.lua HALL_START=differential
check Schickard hall "Schickard's clock, in the hall" 2200 $H/hall.lua HALL_START=schickard
check Schickard hall "Schickard's clock, taking away, hall" 2000 $H/hall.lua "HALL_START=taking away"
check Schickard hall "Schickard's clock, 999,999 + 1, hall" 1800 $H/hall.lua HALL_START=999,999
check Pascaline hall "Pascaline, in the hall"    4000 $H/hall.lua HALL_START=pascaline
check Planimeter hall "Planimeter, in the hall"   5000 $H/hall.lua HALL_START=planimeter
check Planimeter hall "Planimeter, pole inside, hall" 6800 $H/hall.lua "HALL_START=pole inside"
check DominoAdder hall "Domino Half Adder, in the hall" 3100 $H/hall.lua HALL_START=domino DA_PACE=0
check SlideAdder hall "Slide adder, in the hall"  7200 $H/hall.lua "HALL_START=slide adder"
check SlideAdder hall "Slide adder subtracting, hall" 7200 $H/hall.lua "HALL_START=adder: sub"
check Linkages hall "Linkages, in the hall"       2000 $H/hall.lua HALL_START=linkages
check Linkages hall "Linkages straight line, hall" 1800 $H/hall.lua "HALL_START=straight line"
check Linkages hall "Linkages multiplying, hall"  2400 $H/hall.lua "HALL_START=linkages: mult"
check Linkages hall "Linkages Kempe's, hall"       1900 $H/hall.lua "HALL_START=kempe's reversor"
check LehmerSieve hall "Lehmer's sieve, in the hall" 3000 $H/hall.lua HALL_START=lehmer
check GaltonBoard hall "Galton board, in the hall"  6600 $H/hall.lua HALL_START=galton
check GaltonBoard hall "Splitter board, in the hall" 7600 $H/hall.lua HALL_START=splitter
check BallDisk hall "Integrator, in the hall"      3800 $H/hall.lua HALL_START=integrator
check BallDisk hall "Integrator, squares, hall"    3800 $H/hall.lua "HALL_START=integrator: squares"
check BallDisk hall "Integrator, a wave, hall"     3300 $H/hall.lua "HALL_START=integrator: a wave"
check DigiComp2 hall "Digi-Comp II, in the hall" 135600 $H/hall.lua HALL_START=digi
check DifferentialAnalyser hall "Analyser, y'' = y, hall" 2000 $H/hall.lua "HALL_START=analyser: runaway"
check TidePredictor hall "Tide predictor, in the hall" 2800 $H/hall.lua HALL_START=tide
check DifferentialAnalyser hall "Differential Analyser, in the hall" 4000 $H/hall.lua HALL_START=analyser
[ $skipped -gt 0 ] && echo "($skipped lines not run: no change reaches them; ALL=1 runs them)"
if [ -n "$DRY" ]; then echo "($ran would run)"; exit 0; fi
if [ $fails -eq 0 ]; then echo "all passed ($ran run)"; else echo "$fails FAILED"; exit 1; fi
