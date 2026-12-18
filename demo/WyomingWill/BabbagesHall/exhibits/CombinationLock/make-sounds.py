#!/usr/bin/env python3
"""
The lock's sounds.

Recorded by William (../../sounds/recorded/, 2026-12-18), and cut here by
../../tools/cut-recordings.py:

  sounds/tick-01.wav ...   Combination_Lock_Turning: a real combination
                           lock's dial turned slowly. Its sharp ticks ("hits",
                           peak at least 8 times the RMS), one when a pin
                           picks up a wheel
  sounds/turn-01.wav ...   the same: the rustle of the dial turning between
                           them ("bursts", each as it is, 0.18 to 0.6 s),
                           soft, while the dial turns
  sounds/fence-01.wav ...  Metal_Hitting_Metal2: a dull metal knock, as the
                           fence drops into the gates
  sounds/pieces.lua        the turning bursts' lengths, which the lock reads

Made here: the safecracker's clicks, sounds/click-steep.wav and
sounds/click-slope.wav, what a contact microphone on the lock's case picks
up when the fence meets one of the cam's notch walls (the steep wall,
turning right; the sloping one, turning left).

Not worked out from the physics, as the Newton's cradle's clack is: a
4 mm steel rod nudging a printed wall at 3 numbers a second makes almost no
sound in the air. A contact microphone hears the case ring instead, so
each click is a short knock (a millisecond of filtered noise) exciting a
few of the case's modes, each a decaying sine. The steep wall's is brighter
(it stops the rod squarely), the sloping wall's duller and softer (the rod
slides up it a little). 48 kHz, 16 bits, one channel, 0.15 s.

Run from this folder: python3 make-sounds.py (needs numpy, scipy, ffmpeg).
"""
import glob
import os
import subprocess
import sys
import wave
import numpy as np

RATE = 48000
DUR = 0.15
rng = np.random.default_rng(1862)        # (Yale's Monitor Bank Lock: the same clicks every run)


def click(modes, knock_hz, level):
    """modes: (frequency Hz, decay time s, amplitude); knock_hz: the knock's
    low-pass corner (brighter knock, higher)."""
    n = int(RATE * DUR)
    t = np.arange(n) / RATE
    # the knock: a millisecond of noise, smoothed to knock_hz by a one-pole filter
    k = np.zeros(n)
    m = int(0.001 * RATE)
    k[:m] = rng.standard_normal(m) * np.hanning(m)
    a = np.exp(-2 * np.pi * knock_hz / RATE)
    for i in range(1, n):
        k[i] += a * k[i - 1]
    out = 0.35 * k / np.max(np.abs(k))
    # the case's modes, struck together
    for f, tau, amp in modes:
        out += amp * np.sin(2 * np.pi * f * t + rng.uniform(0, 2 * np.pi)) * np.exp(-t / tau)
    # a 0.5 ms rise, so it doesn't pop
    out[: int(0.0005 * RATE)] *= np.linspace(0, 1, int(0.0005 * RATE))
    return level * out / np.max(np.abs(out))


def write(path, x):
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())
    print("  " + path)


os.makedirs("sounds", exist_ok=True)
write("sounds/click-steep.wav", click([(2350, 0.012, 1.0), (4100, 0.007, 0.6), (6900, 0.004, 0.35), (880, 0.020, 0.3)], 6000, 0.9))
click([(3400, 0.006, 1.0), (5900, 0.004, 0.6), (8300, 0.003, 0.3)], 9000, 0.55)   # (the old pick-up tick, now recorded: drawn still, so the next is as it was)
write("sounds/click-slope.wav", click([(1650, 0.014, 1.0), (2900, 0.008, 0.5), (620, 0.024, 0.35)], 2500, 0.7))

# the recorded ones
here = os.path.dirname(os.path.abspath(__file__))
cut = os.path.join(here, "..", "..", "tools", "cut-recordings.py")
for pat in ("tick-*.wav", "turn-*.wav", "fence-*.wav", "click-pickup.wav"):
    for f in glob.glob("sounds/" + pat):
        os.remove(f)
for args in (["hits", "Combination_Lock_Turning", "sounds/tick", "--after", "2.4", "--band", "300", "14000",
              "--above", "16", "--longest", "0.12", "--sharp", "8"],
             ["bursts", "Combination_Lock_Turning", "sounds/turn", "--after", "2.4", "--band", "300", "14000",
              "--longest", "0.6"],
             ["hits", "Metal_Hitting_Metal2", "sounds/fence", "--after", "2.0", "--band", "100", "14000",
              "--longest", "0.5"]):
    subprocess.run([sys.executable, cut, *args, "--most", "40"], check=True)


def count(pat):
    return len(glob.glob("sounds/" + pat))


turns = []
for f in sorted(glob.glob("sounds/turn-*.wav")):
    with wave.open(f) as w:
        turns.append(round(w.getnframes() / w.getframerate(), 3))
with open("sounds/pieces.lua", "w") as f:
    f.write("-- made by make-sounds.py: how many ticks and fence knocks; the turning bursts' lengths (s)\n")
    f.write("return { tick = %d, fence = %d, turn = { %s } }\n" % (count("tick-*.wav"), count("fence-*.wav"),
                                                               ", ".join(str(t) for t in turns)))
print("sounds/pieces.lua")
