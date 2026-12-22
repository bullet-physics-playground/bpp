#!/usr/bin/env python3
"""
The slide rule's sounds, cut from William's recording of a real slide rule
(../../sounds/recorded/New_Slider.mp3, 2026-12-22, his third): the slide
worked back and forth, very softly. Its strokes are 14 to 22 dB over the
room from 0.5 to 2 kHz, nothing above or below. The first two (a high
hiss, then Quiet_Slide) were too thin, then too rough; William: "Try this
new sound for the slide rule". The slide and the cursor both have it: the
slide's pieces from the first 9 s, the cursor's from the rest, so they
aren't the same.

Only 0.4 to 2.5 kHz is kept, the room's hiss is taken out, the quick
flutter evened out ("smooth"), and the strokes are cut into pieces of
0.30 s, starting every 0.15 s (../../tools/cut-recordings.py, "texture"),
all at one loudness, with soft ends:

  sounds/slide-01.wav ... -12.wav
  sounds/cursor-01.wav ... -12.wav

slide-rule.lua plays one about every 0.2 s while the part moves (any of
them, never the same twice running), so they overlap into a steady sound,
a whisper.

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
for prefix, after, until in (("sounds/slide", "0.3", "9.0"), ("sounds/cursor", "9.0", "15.0")):
    subprocess.run([sys.executable, cut, "texture", "New_Slider", prefix, "--after", after, "--until", until,
                    "--band", "400", "2500", "--piece", "0.30", "--step", "0.15", "--smooth", "--most", "12"],
                   check=True)
