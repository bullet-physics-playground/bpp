#!/usr/bin/env python3
"""
The slide rule's sounds: the slide running in its dovetail, and the
cursor's tongues running along the stock's edges.

Not recorded: made here, as grains of 0.18 s with soft ends; the exhibit
plays one every 0.12 s while the part moves, as loud as it goes
(slide-rule.lua, "what you hear"), so they overlap into a steady sound.

  sounds/slide-1.wav, -2.wav     the slide in its groove: a dull hiss,
                                 300 Hz to 2.5 kHz, a little uneven
  sounds/cursor-1.wav, -2.wav    the cursor, lighter and smaller: 800 Hz
                                 to 4 kHz

48 kHz, 16 bits, one channel.

Run from this folder: python3 make-sounds.py (needs numpy, scipy).
"""
import os
import wave
import numpy as np
from scipy.signal import butter, lfilter

RATE, DUR, FADE = 48000, 0.18, 0.05
rng = np.random.default_rng(1622)          # (Oughtred's two scales: the same sounds every run)
t = np.arange(int(RATE * DUR)) / RATE
env = np.ones_like(t)
n = int(FADE * RATE)
env[:n] = np.sin(np.linspace(0, np.pi / 2, n)) ** 2
env[-n:] = np.cos(np.linspace(0, np.pi / 2, n)) ** 2


def hiss(lo, hi, flutter):
    b, a = butter(2, [lo / (RATE / 2), hi / (RATE / 2)], "band")
    x = lfilter(b, a, rng.normal(size=len(t)))
    return x * (0.75 + 0.25 * np.sin(2 * np.pi * rng.uniform(*flutter) * t + rng.uniform(0, 6.3)))


os.makedirs("sounds", exist_ok=True)
for name, lo, hi, fl in [("slide", 300, 2500, (15, 25)), ("cursor", 800, 4000, (25, 40))]:
    for k in (1, 2):
        x = hiss(lo, hi, fl) * env
        x = 0.8 * x / np.max(np.abs(x))
        with wave.open(f"sounds/{name}-{k}.wav", "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
            w.writeframes((x * 32767).astype("<i2").tobytes())
print("sounds/slide-1,2.wav, sounds/cursor-1,2.wav")
