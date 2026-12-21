#!/usr/bin/env python3
"""
The slide rule's sounds, cut from William's recording of a real slide rule
(../../sounds/recorded/Quiet_Slide, 2026-12-21, his second: the slide
worked back and forth, quietly). It is a soft, low rub, mostly 0.4 to
3 kHz, some 6 to 15 dB over the room, with a faint tick now and then.
The first recordings (Slider_Rule_Slider, Slide_Rule_Indicator, a high
hiss) were too thin; William: "Quiet_slide for both sounds in the slide
rule". So the slide and the cursor both have it: the slide's pieces from
its first half, the cursor's from its second, so they aren't the same.

Only 0.3 to 4 kHz is kept, the room's hiss is taken out, and the strokes
are cut into pieces of 0.30 s, starting every 0.15 s
(../../tools/cut-recordings.py, "texture"; it slides nearly throughout,
so a stretch counts as sounding 2 dB over the quietest, and a tick or two
may stay in), all at one loudness, with soft ends:

  sounds/slide-01.wav ... -05.wav
  sounds/cursor-01.wav ... -06.wav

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
for prefix, after, until in (("sounds/slide", "0.3", "6.0"), ("sounds/cursor", "6.0", "11.9")):
    subprocess.run([sys.executable, cut, "texture", "Quiet_Slide", prefix, "--after", after, "--until", until,
                    "--band", "300", "4000", "--piece", "0.30", "--step", "0.15", "--above", "2", "--crest", "8"],
                   check=True)
