#!/usr/bin/env python3
"""
The planimeter's sounds: the tracer point on the paper, and the wheel's
rim rolling (and sliding) on it.

Not recorded: made here, as grains of 0.18 s with soft ends; the exhibit
plays one every 0.12 s while the part moves, as loud as it goes
(planimeter.lua, "what you hear"), so they overlap into a steady sound.

  sounds/scratch-1.wav, -2.wav   the tracer's point on the paper: a bright
                                 hiss, 2 to 8 kHz, gritty with its fibres
  sounds/roll-1.wav, -2.wav      the wheel's rim on the paper: softer and
                                 lower, 600 Hz to 3 kHz, a slow flutter

48 kHz, 16 bits, one channel.

Run from this folder: python3 make-sounds.py (needs numpy, scipy).
"""
import os
import wave
import numpy as np
from scipy.signal import butter, lfilter

RATE, DUR, FADE = 48000, 0.18, 0.05
rng = np.random.default_rng(1854)          # (Amsler's year: the same sounds every run)
t = np.arange(int(RATE * DUR)) / RATE
env = np.ones_like(t)
n = int(FADE * RATE)
env[:n] = np.sin(np.linspace(0, np.pi / 2, n)) ** 2
env[-n:] = np.cos(np.linspace(0, np.pi / 2, n)) ** 2


def band(lo, hi, x):
    b, a = butter(2, [lo / (RATE / 2), hi / (RATE / 2)], "band")
    return lfilter(b, a, x)


def scratch():
    x = band(2000, 8000, rng.normal(size=len(t)))
    grit = np.zeros_like(t)                 # (the fibres: little catches, a few hundred a second)
    for i in rng.integers(0, len(t), 60):
        grit[i] = rng.uniform(1, 3)
    return x / np.std(x) + band(2500, 9000, grit) * 6


def roll():
    x = band(600, 3000, rng.normal(size=len(t)))
    return x * (0.7 + 0.3 * np.sin(2 * np.pi * rng.uniform(8, 14) * t + rng.uniform(0, 6.3)))


os.makedirs("sounds", exist_ok=True)
for name, f in [("scratch", scratch), ("roll", roll)]:
    for k in (1, 2):
        x = f() * env
        x = 0.8 * x / np.max(np.abs(x))
        with wave.open(f"sounds/{name}-{k}.wav", "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
            w.writeframes((x * 32767).astype("<i2").tobytes())
print("sounds/scratch-1,2.wav, sounds/roll-1,2.wav")
