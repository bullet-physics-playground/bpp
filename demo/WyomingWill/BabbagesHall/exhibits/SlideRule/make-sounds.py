#!/usr/bin/env python3
"""
The slide rule's sounds, cut from William's recordings of a real slide rule
(../../sounds/recorded/, 2026-12-18): its slide pushed along its groove
(Slider_Rule_Slider) and its cursor slid along the stock (Slide_Rule_Indicator).

Both are quiet: a smooth, high hiss, mostly above 4 kHz, some 12 to 20 dB
over the room. So only that band is kept (the slide's from 2.5 kHz, the
cursor's from 4), the room's hiss is taken out, and the strokes are cut
into pieces of 0.30 s, starting every 0.15 s (../../tools/cut-recordings.py,
"texture"), all at one loudness, with soft ends:

  sounds/slide-01.wav ... -09.wav
  sounds/cursor-01.wav ... -12.wav

slide-rule.lua plays one about every 0.2 s while the part moves (any of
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
for f in glob.glob("sounds/slide-*.wav") + glob.glob("sounds/cursor-*.wav"):
    os.remove(f)
for args in (["Slider_Rule_Slider", "sounds/slide", "--after", "2.0", "--band", "2500", "18000"],
             ["Slide_Rule_Indicator", "sounds/cursor", "--after", "1.8", "--band", "4000", "18000"]):
    subprocess.run([sys.executable, cut, "texture", *args, "--piece", "0.30", "--step", "0.15"], check=True)
