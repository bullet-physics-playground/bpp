#!/usr/bin/env python3
"""
The planimeter's sound, cut from William's recording of a pencil drawn
lightly across paper (../../sounds/recorded/Quiet_Pencil.m4a, 2026-12-21;
William: "Quiet_Pencil for planimeter and inverter etc."): the tracer
running round the figure. It was the linkages' creaks (Wooden_Linkages_
Moving), since 2026-12-18, and before that a made scratch and roll.

  sounds/pen-01.wav ...   pieces of 0.30 s (../../tools/cut-recordings.py,
                          "texture"), 500 Hz to 16 kHz, where it is 10 to
                          19 dB over the room, the room's hiss taken out,
                          one loudness, soft ends; as the linkages' pen
  sounds/pieces.lua       how many, which planimeter.lua reads

planimeter.lua plays one about every 0.2 s while the tracer moves (any of
them, never the same twice running), so they overlap into a steady sound.

Run from this folder: python3 make-sounds.py (needs numpy, scipy, ffmpeg).
"""
import glob
import os
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
cut = os.path.join(here, "..", "..", "tools", "cut-recordings.py")
os.chdir(here)
for pat in ("pen-*.wav", "creak-*.wav", "scratch-*.wav", "roll-*.wav"):
    for f in glob.glob("sounds/" + pat):
        os.remove(f)
subprocess.run([sys.executable, cut, "texture", "Quiet_Pencil", "sounds/pen", "--after", "0.7", "--until", "9.3",
                "--band", "500", "16000", "--piece", "0.30", "--step", "0.15", "--above", "3", "--most", "12"], check=True)
pens = len(glob.glob("sounds/pen-*.wav"))
with open("sounds/pieces.lua", "w") as f:
    f.write("-- made by make-sounds.py: how many pieces of the pencil\n")
    f.write("return { pen = %d }\n" % pens)
print("sounds/pieces.lua:", pens, "pieces of the pencil")
