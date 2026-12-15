#!/usr/bin/env python3
"""
Babbage's Hall's shared sounds, in sounds/ (run from the hall's folder:
python3 tools/make-hall-sounds.py; needs numpy and scipy).

  murmur-01.wav .. murmur-08.wav   the visitors: a soft murmur of voices
      across a large room, in 3 s pieces with 0.25 s fades, which the hall
      plays one after another (lib/hall-sounds.lua). Babble made from
      speech's own parts: a dozen voices, each a buzz at its own pitch
      (95 to 230 Hz, wandering) through the two lowest resonances of a
      vowel that changes every syllable (150 to 300 ms), in phrases with
      pauses; summed, softened above 2 kHz, and given the hall's echo (a
      tail of noise dying away over 1.4 s). A stand-in: a recording of a
      quiet gallery's crowd can replace it, cut the same way.
  brass-click-1.wav .. -3.wav      a brass part striking another: a sharp
      knock ringing a few high modes (2.4 to 9 kHz), 60 ms; three takes.
  tick.wav, tock.wav               (copied from ../Clocks/sound/: a clock's
      escapement, from a recording; the detents' click)

48 kHz (the clicks) or 44.1 kHz (the murmur), 16 bits, one channel.
"""
import os
import wave
import numpy as np
from scipy.signal import butter, lfilter, fftconvolve

OUT = "sounds"
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(1834)        # (the Difference Engine's year: the same sounds every run)


def save(name, x, rate):
    x = np.asarray(x, float)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


def bandpass(x, f, q, rate):
    lo, hi = f / (1 + 0.5 / q), f * (1 + 0.5 / q)
    b, a = butter(2, [lo / (rate / 2), min(hi / (rate / 2), 0.99)], btype="band")
    return lfilter(b, a, x)


# ---------------------------------------------------------------------------
# the murmur
# ---------------------------------------------------------------------------
RATE = 44100
DUR = 8 * (3.0 - 0.25) + 0.25           # (eight pieces, end to end with their overlaps)
N = int(DUR * RATE)
VOWELS = [(730, 1090), (530, 1840), (270, 2290), (300, 870), (660, 1720), (490, 1350), (400, 2000), (570, 840)]


def voice():
    out = np.zeros(N)
    f0 = rng.uniform(95, 230)
    t = 0.0 if rng.random() < 0.5 else rng.uniform(0, 2)
    while t < DUR:
        # a phrase of 4 to 14 syllables, then a pause
        for _ in range(rng.integers(4, 15)):
            d = rng.uniform(0.15, 0.30)
            i0, i1 = int(t * RATE), min(N, int((t + d) * RATE))
            if i1 <= i0: break
            n = i1 - i0
            tt = np.arange(n) / RATE
            f = f0 * (1 + 0.08 * rng.normal()) * (1 + 0.03 * np.sin(2 * np.pi * rng.uniform(2, 5) * tt))
            phase = 2 * np.pi * np.cumsum(f) / RATE
            buzz = np.sign(np.sin(phase)) * 0.5 + 0.5 * np.sin(phase) + 0.15 * rng.normal(size=n)
            f1, f2 = VOWELS[rng.integers(len(VOWELS))]
            syl = bandpass(buzz, f1, 4, RATE) + 0.6 * bandpass(buzz, f2, 6, RATE)
            env = np.sin(np.pi * np.arange(n) / n) ** 1.5
            out[i0:i1] += syl * env * rng.uniform(0.5, 1.0)
            t += d
            if t >= DUR: break
        t += rng.uniform(0.3, 1.8)
    return out


mix = sum(voice() * rng.uniform(0.4, 1.0) for _ in range(12))
b, a = butter(2, 2000 / (RATE / 2))
mix = lfilter(b, a, mix)
tail = rng.normal(size=int(1.4 * RATE)) * np.exp(-np.arange(int(1.4 * RATE)) / (0.35 * RATE))
mix = 0.35 * mix + 0.65 * fftconvolve(mix, tail)[:N] / np.sqrt(np.sum(tail ** 2))
mix *= 0.5 / np.max(np.abs(mix))
P, F = int(3.0 * RATE), int(0.25 * RATE)
fade = np.ones(P); fade[:F] = np.linspace(0, 1, F); fade[-F:] = np.linspace(1, 0, F)
for k in range(8):
    i0 = int(k * (3.0 - 0.25) * RATE)
    save(f"murmur-{k + 1:02d}.wav", mix[i0:i0 + P] * fade, RATE)

# ---------------------------------------------------------------------------
# a brass click
# ---------------------------------------------------------------------------
RATE = 48000
t = np.arange(int(0.06 * RATE)) / RATE
for k in range(3):
    x = np.zeros_like(t)
    for f, tau, amp in [(2400, 0.012, 0.6), (3900, 0.009, 1.0), (5600, 0.006, 0.7), (9000, 0.003, 0.4)]:
        f *= 1 + rng.uniform(-0.04, 0.04)
        x += amp * np.exp(-t / tau) * np.sin(2 * np.pi * f * t + rng.uniform(0, 2 * np.pi))
    n = int(0.0008 * RATE)
    x[:n] += rng.normal(size=n) * np.hanning(n) * 0.8              # (the knock itself)
    x *= np.minimum(1, t / 0.0002)
    save(f"brass-click-{k + 1}.wav", 0.85 * x / np.max(np.abs(x)), RATE)
print("sounds/murmur-01..08.wav, sounds/brass-click-1..3.wav")
