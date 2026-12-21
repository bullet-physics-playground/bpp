#!/usr/bin/env python3
"""
The suanpan's sound, cut from William's recording of a real abacus
(../../sounds/recorded/abacus.m4a, 2026-12-21): its beads clacking, 0.3
to 16 kHz. It was the hall's plastic click.

  sounds/clack-01.wav ... -10.wav   ten clacks, each from its onset until
                                    it has died away (at most 0.3 s)
                                    (../../tools/cut-recordings.py, "hits"),
                                    250 Hz to 16 kHz, 20 dB over the room,
                                    the room's hiss taken out, one peak

suanpan.lua plays one of them (any, at random) as a bead comes to rest.

Run from this folder: python3 make-sounds.py (needs numpy, scipy, ffmpeg).
"""
import glob
import os
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
cut = os.path.join(here, "..", "..", "tools", "cut-recordings.py")
os.chdir(here)
for f in glob.glob("sounds/clack-*.wav"):
    os.remove(f)
subprocess.run([sys.executable, cut, "hits", "abacus", "sounds/clack", "--after", "0.2",
                "--band", "250", "16000", "--above", "20", "--longest", "0.3", "--most", "10"], check=True)
