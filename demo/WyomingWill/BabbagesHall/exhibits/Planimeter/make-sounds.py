#!/usr/bin/env python3
"""
The planimeter's sound, cut from William's recording of wooden linkages
worked by hand (../../sounds/recorded/Wooden_Linkages_Moving.m4a,
2026-12-18): their joints creaking and rubbing, soft. As the linkages'
(../Linkages/make-sounds.py), William's word: the made scratch and roll
sounded synthetic, and the sound need only say that something is moving
smoothly.

  sounds/creak-01.wav ...   each creak as it is (../../tools/cut-recordings.py,
                            "bursts": 0.18 to 0.6 s), 500 Hz to 12 kHz, the
                            room's hiss taken out, one loudness
  sounds/pieces.lua         their lengths, which planimeter.lua reads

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
for pat in ("creak-*.wav", "scratch-*.wav", "roll-*.wav"):
    for f in glob.glob("sounds/" + pat):
        os.remove(f)
subprocess.run([sys.executable, cut, "bursts", "Wooden_Linkages_Moving", "sounds/creak", "--after", "3.6",
                "--band", "500", "12000", "--longest", "0.6", "--most", "40"], check=True)
lengths = []
for f in sorted(glob.glob("sounds/creak-*.wav")):
    with wave.open(f) as w:
        lengths.append(round(w.getnframes() / w.getframerate(), 3))
with open("sounds/pieces.lua", "w") as f:
    f.write("-- made by make-sounds.py: the creaks' lengths (s)\n")
    f.write("return { creak = { " + ", ".join(str(c) for c in lengths) + " } }\n")
print("sounds/pieces.lua:", len(lengths), "creaks")
