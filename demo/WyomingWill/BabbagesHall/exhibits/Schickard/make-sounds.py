#!/usr/bin/env python3
"""
The bell of Schickard's calculating clock: sounds/bell.wav, played when the
hammer on the bell's lever reaches the bell (the machine has overflowed).

Not worked out from the physics: a small brass hand bell, struck once, as
the sum of its modes, each a decaying sine (modal synthesis). A bell's
partials stand roughly at 0.5 (the hum), 1 (the prime), 1.2 (the minor
third that makes it sound like a bell), 1.5, 2 (the nominal), 2.5 and 3
times its prime; the higher ones die away faster. The prime here is
1760 Hz (a bell some 5 cm across). The hammer's knock is a millisecond of
noise at the start. 48 kHz, 16 bits, one channel, 1.6 s.

Run from this folder: python3 make-sounds.py (needs numpy).
"""
import os
import wave
import numpy as np

RATE, DUR, PRIME = 48000, 1.6, 1760.0
rng = np.random.default_rng(1623)        # (the same bell every run)
t = np.arange(int(RATE * DUR)) / RATE
# (ratio to the prime, decay time s, amplitude)
MODES = [(0.5, 0.9, 0.25), (1.0, 0.8, 1.0), (1.19, 0.55, 0.55), (1.5, 0.4, 0.35),
         (2.0, 0.35, 0.45), (2.52, 0.22, 0.25), (3.01, 0.16, 0.18), (4.1, 0.08, 0.10)]
s = np.zeros_like(t)
for r, tau, a in MODES:
    f = PRIME * r * (1 + rng.uniform(-0.003, 0.003))       # (a real bell's partials are never quite in tune)
    s += a * np.exp(-t / tau) * np.sin(2 * np.pi * f * t + rng.uniform(0, 2 * np.pi))
knock = np.zeros_like(t)
n = int(0.001 * RATE)
knock[:n] = rng.normal(0, 1, n) * np.hanning(n)
s += 0.6 * knock
s *= np.minimum(1, t / 0.0005)                              # (no click at the very start)
s *= 0.85 / np.max(np.abs(s))
os.makedirs("sounds", exist_ok=True)
with wave.open("sounds/bell.wav", "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
    w.writeframes((s * 32767).astype("<i2").tobytes())
print("sounds/bell.wav")
