"""The Domino Half Adder's sounds: one domino striking the next, cut from a
recording of dominoes falling (Babbage's Hall).

    python3 make-sounds.py dominos-falling.mp3

The recording: "Dominos Falling" by freesound_community on Pixabay
(freesound_community-dominos-falling-47488.mp3, 3.3 s), under the Pixabay
Content License. It isn't kept here; only the two clicks cut from it.

It is a dense clatter, the clicks running into each other, so no click is
alone. click-1.wav is the first in it, at 0.152 s: the first domino
striking the second, silence before it (its peak 42 times the level before),
the next click 11 ms later. click-2.wav is one that stands above the dying
tail, at 3.138 s. Each is cut 0.8 ms before its peak, faded in over 0.4 ms
(no click from the cut), held 2.5 ms, then made to die away with a 3.5 ms
time constant, faster than the clatter behind it: at 10 ms they are 26 and
37 dB down, at 20 ms gone. 30 ms long, 44.1 kHz mono, peak 0.7.
Needs ffmpeg and numpy."""
import subprocess, sys, wave
import numpy as np

SR = 44100
src = sys.argv[1] if len(sys.argv) > 1 else "dominos-falling.mp3"
raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", src, "-ac", "1", "-ar", str(SR), "-f", "s16le", "-"],
                     capture_output=True, check=True).stdout
x = np.frombuffer(raw, dtype=np.int16).astype(float) / 32768


def cut(t0, name, pre=0.0008, hold=0.0025, tau=0.0035, total=0.030):
    a, n = int((t0 - pre) * SR), int(total * SR)
    s = x[a:a + n].copy()
    t = np.arange(n) / SR
    env = np.ones(n)
    fi = int(0.0004 * SR)
    env[:fi] = np.linspace(0, 1, fi)
    h = pre + hold
    env[t > h] = np.exp(-(t[t > h] - h) / tau)
    s = s * env
    s -= s.mean()
    s = s / np.abs(s).max() * 0.7
    w = wave.open(name, "w")
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((s * 32767).astype(np.int16).tobytes())
    w.close()
    print("wrote", name)


cut(0.1516, "click-1.wav")
cut(3.1380, "click-2.wav")
