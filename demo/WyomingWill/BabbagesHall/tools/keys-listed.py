"""Does every exhibit's help text name its keys near the top? (Babbage's
Hall). In the hall an exhibit's pane is the hall's line, then the exhibit's
help text, so its keys should be named in the help's first lines, where a
small pane shows them (William, 2026-12-14).

Runs tools/keys-listed.lua on every exhibit and way in hall.lua's list,
headless, and prints the keys each registers that its help's first 3 lines
(KL_LINES) don't name. From the bpp checkout's top folder:

    python3 demo/WyomingWill/BabbagesHall/tools/keys-listed.py [names...]

names: only the exhibits whose label or folder contains one. --show prints
each help's first lines too. BPP (build/release/bpp) is the binary."""
import importlib.util, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("ts", os.path.join(HERE, "text-sizes.py"))
ts = importlib.util.module_from_spec(spec); spec.loader.exec_module(ts)
BPP = os.environ.get("BPP", "build/release/bpp")
TOOL = os.path.relpath(os.path.join(HERE, "keys-listed.lua"))
show = "--show" in sys.argv
want = [a.lower() for a in sys.argv[1:] if not a.startswith("--")]
bad = 0
for label, path, ways in ts.exhibits():
    if want and not any(w in label.lower() or w in path.lower() for w in want): continue
    for key, env in ways:
        e = dict(os.environ, KL_SCRIPT=os.path.relpath(path), KL_WAY=key, **env)
        if show: e["KL_SHOW"] = "1"
        out = subprocess.run([BPP, "-f", TOOL, "-n", "1"], env=e, capture_output=True, text=True, timeout=900).stdout
        lines = [l for l in out.splitlines() if l.startswith("KEYS ")]
        line = lines[-1] if lines else "KEYS (no answer)"
        if "none" not in line.split(":")[-1]: bad += 1
        print(f"{label + (', ' + key if key else ''):34s} {line.split(': ', 1)[-1]}")
        if show:
            i = out.find("  the first lines:")
            if i >= 0: print(out[i:].rstrip())
print(f"({bad} with keys not named at the top)")
