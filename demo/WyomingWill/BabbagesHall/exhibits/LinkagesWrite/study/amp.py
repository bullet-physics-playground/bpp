"""stage 2 of a six-bar: rocker 1 (pivot O2, arm a, swinging up to SW1 degrees)
drives an output link (pivot O3, length c) by a coupler b. The output's
swing, with the transmission angle at least MU at both its ends of every
link: search."""
import numpy as np
rng = np.random.default_rng(2)
def stage2(a, b, c, d, gam, sw1, n=200):
    # O2 at origin, O3 at (d, 0); input angle from gam to gam+sw1
    ph = np.radians(gam + np.linspace(0, sw1, n)); A = a * np.c_[np.cos(ph), np.sin(ph)]
    O3 = np.array([d, 0.0]); e = np.linalg.norm(A - O3, axis=1)
    if (e > b + c).any() or (e < abs(b - c)).any(): return None
    # output point: one branch, continuous
    base = np.arctan2(A[:, 1], A[:, 0] - d)
    alp = np.arccos(np.clip((c * c + e * e - b * b) / (2 * c * e), -1, 1))
    psi = np.unwrap(base + alp); Cp = O3 + c * np.c_[np.cos(psi), np.sin(psi)]
    # transmission: angle between coupler and output link
    cb = A - Cp; co = Cp - O3
    mu = np.degrees(np.arccos(np.clip((cb * co).sum(1) / b / c, -1, 1))); mu = np.minimum(mu, 180 - mu)
    # and between coupler and input link (the drive)
    ci = A; mi = np.degrees(np.arccos(np.clip((-cb * ci).sum(1) / b / a, -1, 1))); mi = np.minimum(mi, 180 - mi)
    return np.degrees(abs(psi[-1] - psi[0])), min(mu.min(), mi.min())
for MU in (30, 35):
    for sw1 in (95, 105):
        best = (0, None)
        for _ in range(200000):
            a, b, c, d = 1.0, *rng.uniform(0.2, 3, 3); gam = rng.uniform(-180, 180)
            r = stage2(a, b, c, d, gam, sw1)
            if r and r[1] >= MU and r[0] > best[0]: best = (r[0], (b, c, d, gam))
        print(f"rocker 1 swings {sw1}, transmission >= {MU}: output swings up to {best[0]:.0f} deg", np.round(best[1], 2))
