#!/usr/bin/env python3
"""
Babbage's Hall's shared sounds, in sounds/ (run from the hall's folder:
python3 tools/make-hall-sounds.py; needs numpy, and for the tick and the
tock scipy and ffmpeg).

  brass-click-1.wav .. -3.wav      a brass part striking another: a sharp
      knock ringing a few high modes (2.4 to 9 kHz), 60 ms; three takes.
  plastic-click-1.wav, -2.wav      (copied from exhibits/DominoAdder/sounds/:
      a domino striking the next, from a recording; a steel ball on a
      printed pin)
  tick.wav, tock.wav               a clock's escapement, the tick and the
      tock (they differ a little: the tock is brighter), cut here from
      William's recording (sounds/recorded/New_Tick_Tock, 2026-12-18; in
      place of the ones copied from ../Clocks/sound/): its clearest tick
      and tock, 1 to 16 kHz (the hum under them left out), at the old
      ones' loudness. Schickard's and the Pascaline's detents, Lehmer's
      sieve's and the Digi-Comp's anchor play them.

48 kHz, 16 bits, one channel.

(A murmur of visitors was made here too, synthesized babble, and taken out
on 2026-12-15: too loud, and it went on while bpp was paused. A quiet
gallery's recording may come back in its place.)
"""
import os
import wave
import numpy as np


OUT = "sounds"
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(1834)        # (the Difference Engine's year: the same sounds every run)


def save(name, x, rate):
    x = np.asarray(x, float)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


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
print("sounds/brass-click-1..3.wav")


# ---------------------------------------------------------------------------
# the tick and the tock, from William's recording of a clock
# ---------------------------------------------------------------------------
import glob, subprocess, sys, tempfile
with tempfile.TemporaryDirectory() as tmp:
    subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), "cut-recordings.py"),
                    "hits", "New_Tick_Tock", os.path.join(tmp, "tt"), "--after", "0.05", "--band", "1000", "16000",
                    "--above", "10", "--longest", "0.2", "--most", "40"], check=True, capture_output=True)
    takes = []
    for f in sorted(glob.glob(os.path.join(tmp, "tt-*.wav"))):
        with wave.open(f) as w:
            takes.append(np.frombuffer(w.readframes(w.getnframes()), "<i2") / 32767)
# (they alternate, the tick then the tock: 0.36 s from a tick to its tock, 0.52 to the next tick.
# Of each, the clearest: its first 30 ms loudest over its last 40)
def clear(x): return np.sqrt(np.mean(x[:1440] ** 2)) / (np.sqrt(np.mean(x[-1920:] ** 2)) + 1e-12)
for name, group in [("tick", takes[0::2]), ("tock", takes[1::2])]:
    x = max(group, key=clear)
    loudest = max(np.sqrt(np.mean(x[i:i + 1440] ** 2)) for i in range(0, len(x) - 1440, 48))
    save(name + ".wav", x * 0.17 / loudest, RATE)        # (as loud as the old ones: 0.17 RMS, their loudest 30 ms)
print("sounds/tick.wav, sounds/tock.wav")
