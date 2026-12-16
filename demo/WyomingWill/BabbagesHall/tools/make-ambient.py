#!/usr/bin/env python3
"""
A machine heard from nearby: its tour, as it sounds, for the hall to play
while you're in a bay beside it (within 6 m) (lib/hall-sounds.lua).

Only the exhibit you are at runs, so the others can't make their sounds
live. Instead, each way's tour is run headless with SOUND_LOG=1, and every
sound it plays (lib/sounds.lua prints "SOUND t file level") is laid down
at its time and loudness: the tour as you'd hear it. Then heard from a few
metres off: softer above 1.5 kHz (two gentle low-passes) and with a little
of the hall's echo, and six seconds' quiet after it. Each sound is laid
down somewhere within its frame, at random: bpp starts its sounds on the
frames, 1/60 s apart, and a cascade of clicks (the domino adder's, the
Galton board's) laid down on the frames themselves is a 60 Hz buzz, heard
from far off (William, 2026-12-15: "I hear this from almost anywhere"). Cut into 3 s pieces with 0.25 s fades (the hall plays
them one after another, overlapping by the fades), into the exhibit's
sounds/ambient-<card>-NN.wav (card: the way's lectern card, the name the
hall knows it by).

  python3 tools/make-ambient.py <exhibit.lua> <card> <frames> [ENV=VALUE ...]
  e.g. python3 tools/make-ambient.py exhibits/Schickard/schickard.lua schickard-overflow 1200 SK_WAY=overflow

Run from the hall's folder (bpp on the PATH, or BPP=...). Needs numpy, scipy.
"""
import os
import re
import subprocess
import sys
import wave
import numpy as np
from scipy.signal import butter, lfilter, resample_poly

RATE = 22050      # they are low-passed at 1.5 kHz: half the CD rate holds them, at half the size
GAIN = 0.5                    # (the same for every machine, so their loudness compares)
PAUSE = 6.0                   # s of quiet after the tour
here = os.getcwd()
script, card, frames = sys.argv[1], sys.argv[2], sys.argv[3]
env = dict(os.environ, SOUND_LOG="1", HOLD_S="0")
for kv in sys.argv[4:]:
    k, v = kv.split("=", 1); env[k] = v
bpp = os.environ.get("BPP", "bpp")
# (run from bpp's folder, three up, as the checks are: the exhibits find their folders from there)
root = os.path.abspath(os.path.join(here, "../../.."))
out = subprocess.run([bpp, "-f", os.path.abspath(script), "-n", frames], capture_output=True, text=True, env=env, cwd=root).stdout
events = []
for line in out.splitlines():
    if line.startswith("SOUND "):
        _, t, f, lvl = line.split()
        events.append((float(t), f, float(lvl)))
if not events:
    sys.exit(f"{script} {card}: no sounds")


def load(f):
    # (lib/sounds.lua's names: "own:..." in the exhibit's folder, else the hall's)
    p = os.path.join(os.path.dirname(script), f[4:]) if f.startswith("own:") else f
    with wave.open(p) as w:
        x = np.frombuffer(w.readframes(w.getnframes()), "<i2").astype(float) / 32768
        if w.getnchannels() == 2: x = x.reshape(-1, 2).mean(axis=1)
        r = w.getframerate()
    return resample_poly(x, RATE, r) if r != RATE else x


cache = {}
t0 = max(0.0, events[0][0] - 0.3)
end = events[-1][0] - t0 + 1.8 + PAUSE      # (and a pause before it starts again, as a visitor would leave it)
mix = np.zeros(int(end * RATE))
within = np.random.default_rng(7)            # (where in its frame each sound falls)
for t, f, lvl in events:
    if f not in cache: cache[f] = load(f)
    x = cache[f]
    i = int((t - t0 + within.uniform(0, 1 / 60)) * RATE)
    n = min(len(x), len(mix) - i)
    if n > 0: mix[i:i + n] += lvl * x[:n]
b, a = butter(1, 1500 / (RATE / 2))
far = lfilter(b, a, lfilter(b, a, mix))
rng = np.random.default_rng(42)
tail = rng.normal(size=int(0.9 * RATE)) * np.exp(-np.arange(int(0.9 * RATE)) / (0.25 * RATE))
echo = np.convolve(far, tail)[:len(far)] / np.sqrt(np.sum(tail ** 2))
far = GAIN * (0.8 * far + 0.2 * echo)
peak = np.max(np.abs(far))
if peak > 0.95: far *= 0.95 / peak
P, F = int(3.0 * RATE), int(0.25 * RATE)
step = P - F
n = max(1, int(np.ceil((len(far) - F) / step)))
far = np.concatenate([far, np.zeros(n * step + F - len(far))])
fade = np.ones(P); fade[:F] = np.linspace(0, 1, F); fade[-F:] = np.linspace(1, 0, F)
d = os.path.join(os.path.dirname(script), "sounds")
os.makedirs(d, exist_ok=True)
for old in os.listdir(d):
    if re.fullmatch(rf"ambient-{re.escape(card)}-\d\d\.wav", old): os.remove(os.path.join(d, old))
for k in range(n):
    piece = far[k * step:k * step + P] * fade
    with wave.open(os.path.join(d, f"ambient-{card}-{k + 1:02d}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes((np.clip(piece, -1, 1) * 32767).astype("<i2").tobytes())
print(f"{card}: {len(events)} sounds over {end:.1f} s, {n} pieces in {d}/")
