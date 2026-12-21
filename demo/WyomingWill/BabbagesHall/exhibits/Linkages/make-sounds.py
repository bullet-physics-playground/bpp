#!/usr/bin/env python3
"""
The linkages' sounds, cut from William's recordings
(../../sounds/recorded/, 2026-12-18):

  sounds/creak-01.wav ...   Wooden_Linkages_Moving: wooden linkages worked by
                            hand, their joints creaking and rubbing. Soft:
                            15 to 24 dB over the room from 1 to 8 kHz. Each
                            creak as it is (../../tools/cut-recordings.py,
                            "bursts": 0.18 to 0.6 s), the band from 500 Hz
                            to 12 kHz, the room's hiss taken out, one
                            loudness; a creak with a stray knock in it left out
  sounds/pen-01.wav ...     Quiet_Pencil (2026-12-21, William's second: a
                            pencil drawn lightly, steadily; "for planimeter
                            and inverter etc."): pieces of 0.30 s
                            ("texture"), 500 Hz to 16 kHz, where it is 10
                            to 19 dB over the room, one loudness, soft ends

and sounds/pieces.lua, the creaks' lengths and how many of each, which
linkages.lua reads: it plays the creaks one after another while the
linkage moves, and the pen's pieces about every 0.2 s while the pen draws.

Run from this folder: python3 make-sounds.py (needs numpy, scipy, ffmpeg).
"""
import glob
import os
import subprocess
import sys
import wave

here = os.path.dirname(os.path.abspath(__file__))
cut = os.path.join(here, "..", "..", "tools", "cut-recordings.py")
os.chdir(here)
for f in glob.glob("sounds/creak-*.wav") + glob.glob("sounds/pen-*.wav") + glob.glob("sounds/slide-*.wav") + glob.glob("sounds/scratch-*.wav"):
    os.remove(f)
subprocess.run([sys.executable, cut, "bursts", "Wooden_Linkages_Moving", "sounds/creak", "--after", "3.6",
                "--band", "500", "12000", "--longest", "0.6", "--most", "40"], check=True)
subprocess.run([sys.executable, cut, "texture", "Quiet_Pencil", "sounds/pen", "--after", "0.7", "--until", "9.3",
                "--band", "500", "16000", "--piece", "0.30", "--step", "0.15", "--above", "3", "--most", "12"], check=True)


def length(f):
    with wave.open(f) as w:
        return w.getnframes() / w.getframerate()


creaks = [round(length(f), 3) for f in sorted(glob.glob("sounds/creak-*.wav"))]
pens = len(glob.glob("sounds/pen-*.wav"))
with open("sounds/pieces.lua", "w") as f:
    f.write("-- made by make-sounds.py: the creaks' lengths (s), and how many pieces of the pen\n")
    f.write("return { creak = { " + ", ".join(str(c) for c in creaks) + " }, pen = %d }\n" % pens)
print("sounds/pieces.lua:", len(creaks), "creaks,", pens, "pieces of the pen")
