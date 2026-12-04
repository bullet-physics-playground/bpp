"""findbpp.py -- where bpp is, for the study's scripts that play in it (as
tools/check-all.sh looks): $BPP, else the repository's build/release/bpp,
release/bpp, debug/bpp, build/debug/bpp, else bpp on the PATH."""
import os, shutil, sys

TOP = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), *[".."] * 6))


def bpp(given=None):
    for b in [given, os.environ.get("BPP")] + [os.path.join(TOP, p) for p in ("build/release/bpp", "release/bpp", "debug/bpp", "build/debug/bpp")] + [shutil.which("bpp")]:
        if b and os.path.isfile(b) and os.access(b, os.X_OK): return b
    sys.exit("no bpp found: set BPP=/path/to/bpp (looked in build/release, release, debug, build/debug and the PATH)")
