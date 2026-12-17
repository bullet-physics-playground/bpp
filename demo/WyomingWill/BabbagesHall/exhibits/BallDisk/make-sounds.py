#!/usr/bin/env python3
"""
Thomson's integrator's sound: the steel ball rolling on the printed disc.

Not recorded: made here. A steel ball rolling on a printed face runs over
the top layer's lines, 0.45 mm apart, so what it makes is a soft hiss
ticked at the rate it crosses them (its speed / 0.45 mm), and a little
rumble from the disc. The rate depends on the speed, so there are three:

  sounds/roll-slow-1.wav, -2.wav   4 cm/s   (the lines crossed 89 times a second)
  sounds/roll-mid-1.wav,  -2.wav  10 cm/s   (222)
  sounds/roll-fast-1.wav, -2.wav  18 cm/s   (400)

Each is a grain of 0.18 s with soft ends; the exhibit plays one every
0.12 s while the ball rolls, the one nearest its speed, as loud as it goes
(ball-disk.lua, "what you hear"), so they overlap into a steady whirr.
48 kHz, 16 bits, one channel.

Run from this folder: python3 make-sounds.py (needs numpy, scipy).
"""
import os
import wave
import numpy as np
from scipy.signal import butter, lfilter

RATE, DUR, FADE = 48000, 0.18, 0.05
LINES = 0.045                              # cm between the top layer's lines
rng = np.random.default_rng(1876)          # (Thomson's year: the same sounds every run)
t = np.arange(int(RATE * DUR)) / RATE
env = np.ones_like(t)
n = int(FADE * RATE)
env[:n] = np.sin(np.linspace(0, np.pi / 2, n)) ** 2
env[-n:] = np.cos(np.linspace(0, np.pi / 2, n)) ** 2
hb, ha = butter(2, [1500 / (RATE / 2), 6000 / (RATE / 2)], "band")
lb, la = butter(2, 300 / (RATE / 2))


def grain(speed):
    rate = speed / LINES
    hiss = lfilter(hb, ha, rng.normal(size=len(t)))
    # (each line crossed: a little lift of the hiss, its place a little uneven, as printed lines are)
    phase = 2 * np.pi * rate * t + np.cumsum(rng.normal(0, 0.02, len(t)))
    ticks = 0.55 + 0.45 * np.maximum(0, np.cos(phase)) ** 4
    rumble = lfilter(lb, la, rng.normal(size=len(t)))
    x = hiss * ticks / np.std(hiss) + 0.5 * rumble / np.std(rumble)
    x *= env
    return 0.8 * x / np.max(np.abs(x))


os.makedirs("sounds", exist_ok=True)
for name, speed in [("slow", 4.0), ("mid", 10.0), ("fast", 18.0)]:
    for k in (1, 2):
        x = grain(speed)
        with wave.open(f"sounds/roll-{name}-{k}.wav", "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
            w.writeframes((x * 32767).astype("<i2").tobytes())
print("sounds/roll-{slow,mid,fast}-{1,2}.wav")
