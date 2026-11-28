"""export a linksolve mechanism (as built, at its first pose) for mech-play.lua"""
import numpy as np
def to_lua(M, pen_body, pen_loc, coeffs, path, title="", scale=10.0, th0=0.0, drive_sign=1, pens=None, strokes=None, height=1.0):
    """pens/strokes: several pens [(body, local)], each checked against its stroke (a polyline), in place of one pen and terms"""
    pins = {}
    for a, pa, b, pb in M.pins:
        w = M.world(a, pa)
        pins.setdefault(a, []).append(w); pins.setdefault(b, []).append(w)
    if pens is not None:            # (a pen's point is drawn on its body too)
        for b, loc in pens: pins.setdefault(b, []).append(M.world(b, loc))
    def uniq(ws):
        out = []
        for w in ws:
            if not any(np.hypot(*(w - o)) < 1e-9 for o in out): out.append(w)
        return out
    L = ["-- made by export.py: do not edit", "return {", f'  title = "{title}", scale = {scale}, th0 = {th0!r}, crank = {M.drive[0]},',
         "  bodies = {"]
    for i in range(1, len(M.poses)):
        ws = uniq(pins.get(i, []))
        L.append("    { name = %r, pts = { %s } }," % (M.names[i], ", ".join("{%.6f, %.6f}" % tuple(w) for w in ws)))
    L.append("  },"); L.append("  pins = {")
    for a, pa, b, pb in M.pins:
        w = M.world(a, pa); L.append("    { %d, %d, %.6f, %.6f }," % (a, b, w[0], w[1]))
    L.append("  },")
    if pens is None:
        pw = M.world(pen_body, pen_loc)
        L.append("  pen = { body = %d, p = {%.6f, %.6f} }," % (pen_body, pw[0], pw[1]))
        L.append("  terms = { %s }," % ", ".join("{%d, %.8f, %.8f}" % (k, c.real, c.imag) for k, c in coeffs.items()))
    else:
        L.append("  height = %r," % height); L.append("  pens = {")
        for (b, loc), st in zip(pens, strokes):
            pw = M.world(b, loc)
            L.append("    { body = %d, p = {%.6f, %.6f}, stroke = { %s } }," % (b, pw[0], pw[1], ", ".join("{%.5f, %.5f}" % tuple(q) for q in st)))
        L.append("  },")
    L.append("}")
    open(path, "w").write("\n".join(L) + "\n")
