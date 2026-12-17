#!/usr/bin/env python3
"""
The bell of Lehmer's number sieve: sounds/bell.wav, played when the probe
falls right through every wheel and lands on the bell at the bottom (x has
passed all four tests: x*x - N may be a square).

Not worked out from the physics: a small brass desk bell, struck once by
the probe's tip, as the sum of its modes, each a decaying sine (modal
synthesis, as Schickard's clock's bell, a little lower and longer: a bell
some 6 cm across). Its partials stand at about 0.5 (the hum), 1 (the
prime), 1.2 (the minor third), 1.5, 2, 2.5 and 3 times the prime, 1320 Hz;
the higher ones die away faster. The tip's knock is a millisecond of noise
at the start. 48 kHz, 16 bits, one channel, 2 s.

Run from this folder: python3 make-sounds.py (needs numpy).
"""
import os
import wave
import numpy as np

RATE, DUR, PRIME = 48000, 2.0, 1320.0
rng = np.random.default_rng(1932)        # (Lehmer's photo-electric sieve: the same bell every run)
t = np.arange(int(RATE * DUR)) / RATE
# (ratio to the prime, decay time s, amplitude)
MODES = [(0.5, 1.1, 0.3), (1.0, 1.0, 1.0), (1.2, 0.7, 0.55), (1.5, 0.5, 0.3),
         (2.0, 0.4, 0.4), (2.5, 0.25, 0.2), (3.0, 0.18, 0.15), (4.2, 0.09, 0.08)]
s = np.zeros_like(t)
for r, tau, a in MODES:
    f = PRIME * r * (1 + rng.uniform(-0.003, 0.003))       # (a real bell's partials are never quite in tune)
    s += a * np.exp(-t / tau) * np.sin(2 * np.pi * f * t + rng.uniform(0, 2 * np.pi))
n = int(0.001 * RATE)
s[:n] += 0.5 * rng.normal(0, 1, n) * np.hanning(n)
s *= np.minimum(1, t / 0.0005)                              # (no click at the very start)
s *= 0.85 / np.max(np.abs(s))
os.makedirs("sounds", exist_ok=True)
with wave.open("sounds/bell.wav", "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
    w.writeframes((s * 32767).astype("<i2").tobytes())
print("sounds/bell.wav")
