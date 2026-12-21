#!/usr/bin/env python3
"""
Thomson's integrator's sound, cut from William's recording of something
turning (../../sounds/recorded/Turning_thing.m4a, 2026-12-21; William:
"Turning_thing for Integrator"): a low, smooth rumble, 0.4 to 3 kHz, 10
to 28 dB over the room. It was a glass marble rolling on metal
(Glass_Ball_Rolling_on_Metal, 2026-12-18). The sound need only say that
something is moving smoothly (William's word):

  sounds/roll-01.wav ... -16.wav   pieces of 0.50 s, starting every 0.2 s
                                   (../../tools/cut-recordings.py, "texture"),
                                   150 Hz to 6 kHz, the room's hiss taken
                                   out, smoothed (the quick flutter evened
                                   out), one loudness, soft ends of 0.15 s;
                                   up to 11 s (a knock at its end). It turns
                                   throughout, so a stretch counts as
                                   sounding 3 dB over the quietest

ball-disk.lua plays one about every 0.32 s, unevenly, while the ball rolls,
so they overlap into a steady sound with no beat.

Run from this folder: python3 make-sounds.py (needs numpy, scipy, ffmpeg).
"""
import glob
import os
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
cut = os.path.join(here, "..", "..", "tools", "cut-recordings.py")
os.chdir(here)
for f in glob.glob("sounds/roll-*.wav"):
    os.remove(f)
subprocess.run([sys.executable, cut, "texture", "Turning_thing", "sounds/roll", "--after", "0.2", "--until", "11.0",
                "--band", "150", "6000", "--piece", "0.5", "--step", "0.2", "--fade", "0.15", "--smooth",
                "--crest", "12", "--above", "3", "--most", "16"], check=True)
