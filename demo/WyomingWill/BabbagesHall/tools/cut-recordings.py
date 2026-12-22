#!/usr/bin/env python3
"""
Cut pieces for an exhibit from William's recordings (../sounds/recorded/,
made with a phone, 2026-12-18: each starts with him saying what it is).

Two kinds of piece:

  texture   a sound that goes on while a part moves (a slide in its
            groove, a pencil on paper): the stretches where it sounds, cut
            into pieces of one length, each brought to the same loudness,
            with soft ends, so that an exhibit can play them one after
            another, overlapping, for as long as the part moves
  hits      single knocks and clicks: each from its onset to where it has
            died away, brought to the same peak
  bursts    short sounds of their own length (a creak, a rub): each
            stretch where it sounds, as it is, brought to the same
            loudness, with soft ends

Both skip the spoken name (--after, seconds), keep only a band of
frequencies (--band), and take out the room's steady hiss (spectral
subtraction: the noise is measured in the quietest stretches between the
sounds). Pieces with a sharp knock in them, where a texture should be
smooth, are left out (the intermittent noises William warned of).

  python3 tools/cut-recordings.py texture Slider_Rule_Slider exhibits/SlideRule/sounds/slide \\
          --after 2.0 --band 2500 18000 --piece 0.30
  python3 tools/cut-recordings.py hits Metal_Hitting_Metal exhibits/X/sounds/clunk --after 2.2

writes <prefix>-01.wav, -02.wav, ... (48 kHz, 16 bits, one channel) and
prints, for each, its length (bursts are of their own lengths); with --lua, a line of Lua listing them.
Needs numpy, scipy and ffmpeg (to read the .m4a or .mp3).
"""
import argparse
import os
import subprocess
import sys
import wave

import numpy as np
from scipy.signal import butter, sosfiltfilt, stft, istft

RATE = 48000
HERE = os.path.dirname(os.path.abspath(__file__))
RECORDED = os.path.join(HERE, "..", "sounds", "recorded")


def read(name):
    path = os.path.join(RECORDED, name + ".m4a")
    if not os.path.exists(path):                      # (one made as an .mp3: New_Slider, 2026-12-22)
        path = os.path.join(RECORDED, name + ".mp3")
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(RATE), "-f", "f32le", "-"],
                         check=True, capture_output=True).stdout
    return np.frombuffer(raw, "<f4").astype(float)


def band(x, lo, hi):
    hi = min(hi, RATE / 2 * 0.95)
    return sosfiltfilt(butter(4, [lo, hi], "band", fs=RATE, output="sos"), x)


def frames_db(x, hop):
    n = len(x) // hop
    return 10 * np.log10(np.mean(x[:n * hop].reshape(n, hop) ** 2, axis=1) + 1e-20)


def denoise(x, quiet_pct=15, over=1.5, floor=0.1):
    """Spectral subtraction: the noise is the quietest frames' mean spectrum."""
    f, t, Z = stft(x, RATE, nperseg=1024, noverlap=768)
    P = np.abs(Z) ** 2
    e = P.sum(0)
    N = P[:, e <= np.percentile(e, quiet_pct)].mean(1, keepdims=True)
    G = np.maximum(1 - over * N / (P + 1e-30), floor ** 2) ** 0.5
    G = np.apply_along_axis(lambda g: np.convolve(g, np.ones(3) / 3, "same"), 1, G)   # (no musical noise)
    _, y = istft(Z * G, RATE, nperseg=1024, noverlap=768)
    return y[:len(x)]


def fade(p, a, b):
    p = p.copy()
    na, nb = int(a * RATE), int(b * RATE)
    if na: p[:na] *= np.sin(np.linspace(0, np.pi / 2, na)) ** 2
    if nb: p[-nb:] *= np.cos(np.linspace(0, np.pi / 2, nb)) ** 2
    return p


def runs(mask, min_len):
    out, i = [], 0
    while i < len(mask):
        if mask[i]:
            j = i
            while j < len(mask) and mask[j]: j += 1
            if j - i >= min_len: out.append((i, j))
            i = j
        else:
            i += 1
    return out


def smooth(y, fast=0.04, slow=0.25, by=0.8):
    """Even out the quick flutter of loudness (faster than about 4 times a
    second) that makes a rolling or sliding sound raspy, and round off the
    ticks in it (over 3 times its loudness); the slow swell stays."""
    def env(w):
        n = int(w * RATE)
        return np.sqrt(np.convolve(y ** 2, np.ones(n) / n, "same")) + 1e-12
    y = y * (env(slow) / env(fast)) ** by
    lim = 3 * env(slow)                       # (and the ticks in it, a ball over a speck: rounded off)
    return lim * np.tanh(y / lim)


def texture(x, a):
    y = denoise(band(x, *a.band))
    if a.smooth: y = band(smooth(y), *a.band)
    hop = int(0.01 * RATE)
    db = frames_db(y, hop)
    quiet = np.percentile(db, 15)
    on = db > quiet + a.above
    on = np.convolve(on, np.ones(9), "same") >= 5                       # (smooth over 90 ms)
    n = int(a.piece * RATE)
    trim = int(0.08 * RATE)
    pieces = []
    for i, j in runs(on, int((a.piece + 0.16) / 0.01)):
        s, e = i * hop + trim, j * hop - trim
        stroke = []
        for k in range(s, e - n + 1, int(a.step * RATE)):
            p = y[k:k + n]
            rms = np.sqrt(np.mean(p ** 2))
            stroke.append((rms, np.abs(p).max() / (rms + 1e-12), p))
        if not stroke: continue
        med = np.median([r for r, _, _ in stroke])
        for rms, crest, p in stroke:
            if abs(20 * np.log10(rms / med)) <= 6 and crest <= a.crest:      # (no ends, no knocks)
                pieces.append(fade(p * (0.1 / rms), a.fade, a.fade))         # (all at RMS 0.1)
    if len(pieces) > a.most:                                                 # (spread over the takes)
        pieces = [pieces[int(i)] for i in np.linspace(0, len(pieces) - 1, a.most)]
    return pieces


def bursts(x, a):
    y = denoise(band(x, *a.band))
    hop = int(0.01 * RATE)
    db = frames_db(y, hop)
    quiet = np.percentile(db, 15)
    on = db > quiet + a.above
    on = np.convolve(on, np.ones(5), "same") >= 2                       # (gaps under 30 ms bridged)
    pieces = []
    for i, j in runs(on, int(a.shortest / 0.01)):
        s, e = max(0, i * hop - int(0.02 * RATE)), min(len(y), j * hop + int(0.04 * RATE))
        e = min(e, s + int(a.longest * RATE))
        p = y[s:e]
        rms = np.sqrt(np.mean(p ** 2))
        if np.abs(p).max() > a.crest * rms: continue                    # (a stray knock, louder than the rest)
        pieces.append(fade(p * min(0.1 / rms, 0.9 / np.abs(p).max()), 0.02, 0.05))   # (a knock in it: by its peak)
    if len(pieces) > a.most:
        pieces = [pieces[int(i)] for i in np.linspace(0, len(pieces) - 1, a.most)]
    return pieces


def hits(x, a):
    y = denoise(band(x, *a.band))
    hop = int(0.003 * RATE)
    db = frames_db(y, hop)
    quiet = np.percentile(db, 20)
    pieces, k = [], 0
    while k < len(db):
        if db[k] > quiet + a.above and db[k] > db[max(0, k - 10):k].max(initial=-200) + 12:
            pk = k + int(np.argmax(db[k:k + 10]))
            end = pk
            while end < len(db) and end - k < a.longest / 0.003 and db[end] > max(db[pk] - 45, quiet + 4):
                end += 1
            s = max(0, k * hop - int(0.003 * RATE))
            p = y[s:end * hop]
            if len(p) > int(0.02 * RATE) and np.abs(p).max() >= a.sharp * np.sqrt(np.mean(p ** 2)):
                p = fade(p, 0.001, min(0.3 * len(p) / RATE, 0.08))
                pieces.append(0.9 * p / np.abs(p).max())
            k = end + int(0.03 / 0.003)
        else:
            k += 1
    if len(pieces) > a.most:
        pieces = [pieces[int(i)] for i in np.linspace(0, len(pieces) - 1, a.most)]
    return pieces


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("kind", choices=["texture", "hits", "bursts"])
    ap.add_argument("recording"); ap.add_argument("prefix")
    ap.add_argument("--after", type=float, required=True, help="seconds: the spoken name ends")
    ap.add_argument("--until", type=float, default=None, help="seconds: use the recording up to here")
    ap.add_argument("--band", type=float, nargs=2, default=[150, 18000])
    ap.add_argument("--piece", type=float, default=0.30, help="texture: each piece's length, s")
    ap.add_argument("--step", type=float, default=0.15, help="texture: s between pieces' starts (they may overlap)")
    ap.add_argument("--smooth", action="store_true", help="texture: even out quick flutter (less raspy)")
    ap.add_argument("--fade", type=float, default=0.07, help="texture: soft ends, s")
    ap.add_argument("--above", type=float, default=None, help="dB over the quiet: sounding")
    ap.add_argument("--crest", type=float, default=None, help="texture, bursts: peak/RMS at most (no knocks; 5, 10)")
    ap.add_argument("--longest", type=float, default=0.5, help="hits, bursts: s")
    ap.add_argument("--sharp", type=float, default=0, help="hits: peak/RMS at least (a click, not a rustle)")
    ap.add_argument("--shortest", type=float, default=0.12, help="bursts: s")
    ap.add_argument("--most", type=int, default=12)
    ap.add_argument("--lua", action="store_true")
    a = ap.parse_args()
    if a.above is None: a.above = {"texture": 8, "hits": 20, "bursts": 10}[a.kind]
    if a.crest is None: a.crest = {"texture": 5.0, "hits": 99.0, "bursts": 10.0}[a.kind]
    x = read(a.recording)
    x = x[int(a.after * RATE):int(a.until * RATE) if a.until else None]
    pieces = {"texture": texture, "hits": hits, "bursts": bursts}[a.kind](x, a)
    if not pieces: sys.exit("no pieces found: try a lower --above or another --band")
    os.makedirs(os.path.dirname(a.prefix) or ".", exist_ok=True)
    names = []
    for i, p in enumerate(pieces, 1):
        f = f"{a.prefix}-{i:02d}.wav"
        with wave.open(f, "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
            w.writeframes((np.clip(p, -1, 1) * 32767).astype("<i2").tobytes())
        names.append(os.path.basename(f))
        print(f"{f}  {len(p) / RATE:.3f} s  peak {np.abs(p).max():.2f}  rms {np.sqrt(np.mean(p ** 2)):.3f}")
    if a.lua:
        print("{ " + ", ".join(f'"{n}"' for n in names) + " }")


if __name__ == "__main__":
    main()
