#!/usr/bin/env python3
"""
The suanpan's sound, cut from William's recording of a real abacus
(../../sounds/recorded/abacus.m4a, 2026-12-21): its beads clacking, 0.3
to 16 kHz. It was the hall's plastic click.

  sounds/clack-01.wav ...   clacks, each from its onset until it has died
                            away (at most 0.3 s) (../../tools/cut-recordings.py,
                            "hits"), 250 Hz to 16 kHz, 20 dB over the room,
                            the room's hiss taken out, one peak; only the
                            bright ones: less than 15% of a clack's sound
                            below 800 Hz (William, 2026-12-21: "Remove the
                            deepest thunk sounds from the abacus")
  sounds/pieces.lua         how many, which suanpan.lua reads

suanpan.lua plays one of them (any, at random) as a bead comes to rest.

Run from this folder: python3 make-sounds.py (needs numpy, scipy, ffmpeg).
"""
import glob
import wave

import numpy as np
import os
import subprocess
import sys

here = os.path.dirname(os.path.abspath(__file__))
cut = os.path.join(here, "..", "..", "tools", "cut-recordings.py")
os.chdir(here)
for f in glob.glob("sounds/clack-*.wav"):
    os.remove(f)
subprocess.run([sys.executable, cut, "hits", "abacus", "sounds/try", "--after", "0.2",
                "--band", "250", "16000", "--above", "20", "--longest", "0.3", "--most", "20"], check=True)


def low(f):                                    # (how much of its sound is below 800 Hz)
    w = wave.open(f)
    x = np.frombuffer(w.readframes(w.getnframes()), np.int16) / 32768.0
    S = np.abs(np.fft.rfft(x, 8192)) ** 2
    return S[np.fft.rfftfreq(8192, 1 / w.getframerate()) < 800].sum() / S.sum()


n = 0
for f in sorted(glob.glob("sounds/try-*.wav")):
    if low(f) < 0.15 and n < 10:
        n += 1
        os.replace(f, "sounds/clack-%02d.wav" % n)
    else:
        print("left out:", f, "(%.0f%% below 800 Hz)" % (100 * low(f)) if low(f) >= 0.15 else "(ten already)")
        os.remove(f)
with open("sounds/pieces.lua", "w") as f:
    f.write("-- made by make-sounds.py: how many clacks\n")
    f.write("return { clack = %d }\n" % n)
print("sounds/pieces.lua:", n, "clacks")
