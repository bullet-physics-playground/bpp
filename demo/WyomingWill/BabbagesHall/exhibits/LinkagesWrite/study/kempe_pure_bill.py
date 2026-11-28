import numpy as np
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation
from scipy.interpolate import CubicSpline

# Exact rigid-bar circle-circle intersection
def circle_intersections(p0, r0, p1, r1):
    d = np.abs(p1 - p0)
    if d < 1e-12 or d > r0 + r1 or d < abs(r0 - r1):
        pt = p0 + r0 * (p1 - p0) / (d + 1e-12)
        return pt, pt
    a = (r0**2 - r1**2 + d**2) / (2 * d)
    h = np.sqrt(max(0.0, r0**2 - a**2))
    p2 = p0 + a * (p1 - p0) / d
    perp = 1j * (p1 - p0) / d
    return p2 + h * perp, p2 - h * perp

# True 6-Bar Kempe Contraparallelogram Reflector (with dead-center momentum continuity)
def kempe_reflect(O, P_axis, P_a, L, s, state_cache, key):
    # Stage 1: Crossed contraparallelogram O - P_axis - B - P_a
    b1, b2 = circle_intersections(P_axis, s, P_a, L)
    if key in state_cache:
        prev_B, vel_B, prev_out, vel_out = state_cache.get(key)
        pred_B = prev_B + vel_B
        B = b1 if np.abs(b1 - pred_B) < np.abs(b2 - pred_B) else b2
        new_vel_B = B - prev_B
    else:
        uncrossed_B = P_axis + (P_a - O)
        B = b1 if np.abs(b1 - uncrossed_B) > np.abs(b2 - uncrossed_B) else b2
        new_vel_B = 0j

    # Pin joint C rigidly attached along bar P_a -> B at distance r_small = s^2 / L from P_a
    r_small = s * (s / L)
    u_Pa_B = (B - P_a) / L
    C = P_a + r_small * u_Pa_B

    # Stage 2: Similar nested contraparallelogram O - P_a - C - P_out_small
    out1, out2 = circle_intersections(O, r_small, C, s)
    if key in state_cache:
        pred_out = prev_out + vel_out
        P_out_small = out1 if np.abs(out1 - pred_out) < np.abs(out2 - pred_out) else out2
        new_vel_out = P_out_small - prev_out
    else:
        uncrossed_out = O + (C - P_a)
        P_out_small = out1 if np.abs(out1 - uncrossed_out) > np.abs(out2 - uncrossed_out) else out2
        new_vel_out = 0j

    state_cache.update({key: (B, new_vel_B, P_out_small, new_vel_out)})

    # Rigid crank extension along O -> P_out_small out to radius s and L
    u_out = (P_out_small - O) / r_small
    P_out_s = O + s * u_out
    P_out_L = O + L * u_out

    bars = (O, P_a, B, P_axis, np.nan + 0j, O, P_out_small, C, P_a)
    return P_out_s, P_out_L, bars

# 1. Cursive "Bill" target curve
x_pts = np.array((
    0.15, 0.10, 0.05, 0.10, 0.35, 0.55, 0.45, 0.20, 0.48, 0.62, 0.45, 0.18,
    0.72, 0.85, 0.82, 0.95,
    1.22, 1.38, 1.28, 1.15, 1.25, 1.45,
    1.72, 1.88, 1.78, 1.65, 1.75, 2.00,
    1.80, 1.10, 0.40, 0.15
))
y_pts = np.array((
    0.05, 0.80, 1.55, 1.60, 1.55, 1.25, 0.90, 0.85, 0.80, 0.45, 0.05, 0.05,
    0.15, 0.65, 0.10, 0.05,
    0.45, 1.45, 1.60, 1.40, 0.25, 0.05,
    0.45, 1.45, 1.60, 1.40, 0.25, 0.05,
    -0.35, -0.45, -0.35, 0.05
))

t_pts = np.linspace(0, 1, len(x_pts))
cs_x = CubicSpline(t_pts, x_pts, bc_type='periodic')
cs_y = CubicSpline(t_pts, y_pts, bc_type='periodic')

num_samples = 500
t_eval = np.linspace(0, 1, num_samples, endpoint=False)
z = cs_x(t_eval) + 1j * cs_y(t_eval)

# Extract Fourier amplitudes & phases for harmonics k in {-8 .. +8} (16 harmonics)
fft_coeffs = np.fft.fft(z) / num_samples
freqs = np.fft.fftfreq(num_samples, d=1/num_samples)

O = complex(next(fft_coeffs.flat))
active_freqs = (1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8, -8)
harmonics = dict()
freq_list = freqs.tolist()
coeff_list = fft_coeffs.tolist()
for f in active_freqs:
    idx = freq_list.index(float(f))
    harmonics.update({f: coeff_list.__getitem__(idx)})

# 2. Rigid-Bar Dimensions for Kempe Modules
L_k = 0.55
s_k = 0.24
P_zero_s = O + s_k
P_zero_L = O + L_k
theta_offset = 0.137  # Non-singular starting angle

def solve_kempe_cranks(theta, state_cache):
    all_kempe_bars = list()
    u1 = np.exp(1j * theta)
    cranks_s = {0: P_zero_s, 1: O + s_k * u1}
    cranks_L = {0: P_zero_L, 1: O + L_k * u1}

    # +2*theta = 2*(+1*theta) - 0
    s_p2, L_p2, b_p2 = kempe_reflect(O, cranks_L.get(0), cranks_s.get(1), L_k, s_k, state_cache, 'pos2')
    cranks_s.update({2: s_p2})
    cranks_L.update({2: L_p2})
    all_kempe_bars.extend(b_p2)

    # Cascade +(k+1)*theta = 2*(k*theta) - (k-1)*theta for k = 2..7
    for k in range(2, 8):
        s_next, L_next, b_next = kempe_reflect(
            O, cranks_L.get(k - 1), cranks_s.get(k), L_k, s_k, state_cache, f'pos{k+1}'
        )
        cranks_s.update({k + 1: s_next})
        cranks_L.update({k + 1: L_next})
        all_kempe_bars.extend(b_next)

    # Negative frequencies: -k*theta = 2*(0) - (+k*theta) for k = 1..8
    for k in range(1, 9):
        s_neg, _, b_neg = kempe_reflect(
            O, cranks_L.get(k), cranks_s.get(0), L_k, s_k, state_cache, f'neg{k}'
        )
        cranks_s.update({-k: s_neg})
        all_kempe_bars.extend(b_neg)

    return cranks_s, all_kempe_bars

# Full-cycle verification across all 500 frames before launching animation
verify_cache = dict()
max_err = 0.0
for frame_idx in range(num_samples):
    th = theta_offset + 2 * np.pi * (frame_idx / num_samples)
    c_test, _ = solve_kempe_cranks(th, verify_cache)
    for f in active_freqs:
        err = np.abs((c_test.get(f) - O) / s_k - np.exp(1j * f * th))
        if err > max_err:
            max_err = err
print(f"Verified 1-to-1 Kempe accuracy across all {num_samples} frames (max error): {max_err:.2e}")

# 3. Set up Matplotlib figure
fig, ax = plt.subplots(figsize=(10.5, 6.8))
ax.set_aspect('equal')
ax.set_xlim(-0.8, 2.7)
ax.set_ylim(-0.9, 2.1)
ax.set_title('100% Gearless Kempe Linkage Tracing Cursive "Bill" (Spike-Free)')
ax.grid(True, linestyle='--', alpha=0.35)

ax.plot(z.real, z.imag, ':', color='#CBD5E0', lw=1.2, label='Target Cursive Path')

kempe_gen_line = ax.plot(list(), list(), '-', color='#D69E2E', lw=0.9, alpha=0.45,
                         label='Kempe Contraparallelograms').pop()
panto_lines = list()
for _ in range(len(active_freqs) * 2):
    panto_lines.append(ax.plot(list(), list(), '-', color='#A0AEC0', lw=0.75, alpha=0.45).pop())

chain_line = ax.plot(list(), list(), 'o-', color='#2D3748', lw=2.0, markersize=3.5,
                     label='Pantograph Output Chain').pop()
trace_line = ax.plot(list(), list(), '-', color='#E53E3E', lw=2.8, label='Pen Tip Trace').pop()

ax.plot((O.real, P_zero_L.real), (O.imag, P_zero_L.imag), 's-', color='#2B6CB0', lw=3, markersize=7,
        label='Fixed Ground Frame (0° Axis)')
ax.legend(loc='upper right', fontsize=8)

traced_x = list()
traced_y = list()
run_cache = dict()

def update(frame):
    if frame == 0:
        run_cache.clear()
        traced_x.clear()
        traced_y.clear()

    # ONLY input to the entire machine: single master crank angle theta
    theta = theta_offset + 2 * np.pi * (frame / num_samples)
    cranks_s, all_kempe_bars = solve_kempe_cranks(theta, run_cache)

    kempe_pts = np.array(all_kempe_bars)
    kempe_gen_line.set_data(kempe_pts.real, kempe_pts.imag)

    # Scale & phase-offset each rigid crank via fixed gusset plates
    vectors = list()
    for f in active_freqs:
        unit_crank = (cranks_s.get(f) - O) / s_k
        vectors.append(harmonics.get(f) * unit_crank)

    # Pantograph parallelogram vector addition
    chain_pts = list()
    chain_pts.append(O)
    curr = O
    for v in vectors:
        curr = curr + v
        chain_pts.append(curr)
    chain_pts = np.array(chain_pts)
    chain_line.set_data(chain_pts.real, chain_pts.imag)

    for i, v in enumerate(vectors):
        base_tip = O + v
        if i > 0:
            p_start = chain_pts.__getitem__(i)
            p_end = chain_pts.__getitem__(i + 1)
            panto_lines.__getitem__(2 * i).set_data((base_tip.real, p_end.real), (base_tip.imag, p_end.imag))
            panto_lines.__getitem__(2 * i + 1).set_data((O.real, p_start.real), (O.imag, p_start.imag))

    traced_x.append(float(chain_pts.__getitem__(-1).real))
    traced_y.append(float(chain_pts.__getitem__(-1).imag))
    trace_line.set_data(traced_x, traced_y)

    ret = list()
    ret.append(kempe_gen_line)
    ret.append(chain_line)
    ret.append(trace_line)
    ret.extend(panto_lines)
    return ret

anim = FuncAnimation(fig, update, frames=num_samples, interval=20, blit=True)
plt.show()
