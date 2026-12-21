#!/usr/bin/env python3
"""
The Differential's sound, cut from William's recording of gears turned
quietly (../../sounds/recorded/Quiet_Gears.m4a, 2026-12-21; better than
his first, Rotating_Plastic_Gears, his word): their teeth ticking, 0.8 to
12 kHz. It was the hall's plastic click.

  sounds/tick-01.wav ... -10.wav   ten ticks, each from its onset until it
                                   has died away (at most 0.15 s)
                                   (../../tools/cut-recordings.py, "hits"),
                                   600 Hz to 14 kHz, 20 dB over the room,
                                   the room's hiss taken out, one peak

differential.lua plays one of them (any, at random) as each tooth meshes;
they are about as loud as the plastic clicks were.

Run from this folder: python3 make-sounds.py (needs numpy, scipy, ffmpeg).
"""
import glob
import os
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
cut = os.path.join(here, "..", "..", "tools", "cut-recordings.py")
os.chdir(here)
for f in glob.glob("sounds/tick-*.wav"):
    os.remove(f)
subprocess.run([sys.executable, cut, "hits", "Quiet_Gears", "sounds/tick", "--after", "0.2",
                "--band", "600", "14000", "--above", "20", "--longest", "0.15", "--most", "10"], check=True)
