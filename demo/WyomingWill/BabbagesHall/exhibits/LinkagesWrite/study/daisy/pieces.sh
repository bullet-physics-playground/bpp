#!/bin/bash
cd "$(dirname "$0")"
for i in ${PIECES:-0 1 2 3 4 5}; do
  while [ $(jobs -rp | wc -l) -ge 2 ]; do sleep 5; done
  python3 pieces_daisy.py $i > piece-$i.txt 2>&1 &
  sleep 1
done
wait
