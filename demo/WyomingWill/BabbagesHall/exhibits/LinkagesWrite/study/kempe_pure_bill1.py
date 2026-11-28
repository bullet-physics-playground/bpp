import numpy as np
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation
from scipy.interpolate import CubicSpline

# Exact rigid-bar circle-circle intersection (bounded & smooth through tangency)
def circle_intersections(p0, r0, p1, r1):
    d = np.abs(p1 - p0)
    if d < 1e-12:
        pt = p0 + r0
        return pt, pt
    a = (r0**2 - r1**2 + d**2) / (2.0 * d)
    a = float(np.clip(a, -r0, r0))
    h = np.sqrt(max(0.0, r0**2 - a**2))
    u = (p1 - p0) / d
    p2 = p0 + a * u
    perp = 1j * u
    return p2 + h * perp, p2 - h * perp

# Solve rigid parallelogram 4th vertex from the two adjacent bars meeting at p_anchor
def solve_parallelogram_vertex(p0, p1, p_anchor):
    target = p0 + (p1 - p_anchor)
    d = np.abs(p1 - p0)
    if d < 1e-9:
        return target
    r_i = np.abs(p0 - p_anchor)
    r_j = np.abs(p1 - p_anchor)
    c1, c2 = circle_intersections(p0, r_j, p1, r_i)
    return c1 if np.abs(c1 - target) < np.abs(c2 - target) else c2

# True 6-Bar Kempe Contraparallelogram Reflector:
# Given crank P_a (angle alpha) and crank P_axis (angle beta),
# forces output crank P_out to exact angle (2*alpha - beta) using only rigid bars.
def kempe_reflect(O, P_axis, P_a, L, s, state_cache, key):
    b1, b2 = circle_intersections(P_axis, s, P_a, L)
    if key in state_cache:
        prev_B, prev_prev_B, prev_out, prev_prev_out = state_cache.get(key)
        pred_B = 2 * prev_B - prev_prev_B
        B = b1 if np.abs(b1 - pred_B) < np.abs(b2 - pred_B) else b2
    else:
        uncrossed_B = P_axis + (P_a - O)
        B = b1 if np.abs(b1 - uncrossed_B) > np.abs(b2 - uncrossed_B) else b2
        prev_B = B

    r_small = s * (s / L)
    u_Pa_B = (B - P_a) / L
    C = P_a + r_small * u_Pa_B

    out1, out2 = circle_intersections(O, r_small, C, s)
    if key in state_cache:
        pred_out = 2 * prev_out - prev_prev_out
        P_out_small = out1 if np.abs(out1 - pred_out) < np.abs(out2 - pred_out) else out2
    else:
        uncrossed_out = O + (C - P_a)
        P_out_small = out1 if np.abs(out1 - uncrossed_out) > np.abs(out2 - uncrossed_out) else out2
        prev_out = P_out_small

    state_cache.update({key: (B, prev_B, P_out_small, prev_out)})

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
theta_offset = 0.137

def solve_kempe_cranks(theta, state_cache):
    all_kempe_bars = list()
    u1 = np.exp(1j * theta)
    cranks_s = {0: P_zero_s, 1: O + s_k * u1}
    cranks_L = {0: P_zero_L, 1: O + L_k * u1}

    s_p2, L_p2, b_p2 = kempe_reflect(O, cranks_L.get(0), cranks_s.get(1), L_k, s_k, state_cache, 'pos2')
    cranks_s.update({2: s_p2})
    cranks_L.update({2: L_p2})
    all_kempe_bars.extend(b_p2)

    for k in range(2, 8):
        s_next, L_next, b_next = kempe_reflect(
            O, cranks_L.get(k - 1), cranks_s.get(k), L_k, s_k, state_cache, f'pos{k+1}'
        )
        cranks_s.update({k + 1: s_next})
        cranks_L.update({k + 1: L_next})
        all_kempe_bars.extend(b_next)

    for k in range(1, 9):
        s_neg, _, b_neg = kempe_reflect(
            O, cranks_L.get(k), cranks_s.get(0), L_k, s_k, state_cache, f'neg{k}'
        )
        cranks_s.update({-k: s_neg})
        all_kempe_bars.extend(b_neg)

    return cranks_s, all_kempe_bars

# Build the exact 120-parallelogram (240-bar) rigid relay lattice
def build_rigid_parallelogram_lattice(O, vectors):
    n = len(vectors)
    prev_row = list()
    for j in range(n):
        prev_row.append(O + vectors.__getitem__(j))

    lattice_bars = list()
    output_chain = list()
    output_chain.append(O)
    output_chain.append(prev_row.__getitem__(0))

    for i in range(1, n):
        curr_row = list()
        anchor_prev = output_chain.__getitem__(i - 1)
        anchor_curr = output_chain.__getitem__(i)

        for j in range(i, n):
            prev_base = prev_row.__getitem__(j - (i - 1))
            new_node = solve_parallelogram_vertex(anchor_curr, prev_base, anchor_prev)
            curr_row.append(new_node)
            lattice_bars.extend((anchor_curr, new_node, np.nan + 0j, prev_base, new_node, np.nan + 0j))

        output_chain.append(curr_row.__getitem__(0))
        prev_row = curr_row

    return output_chain, lattice_bars

# Hard verification across all 500 frames before opening plot
verify_cache = dict()
ref_lengths = None
max_len_drift = 0.0
max_sum_err = 0.0
for frame_idx in range(num_samples):
    th = theta_offset + 2 * np.pi * (frame_idx / num_samples)
    c_test, _ = solve_kempe_cranks(th, verify_cache)
    vecs = [harmonics.get(f) * ((c_test.get(f) - O) / s_k) for f in active_freqs]
    chain_out, l_bars = build_rigid_parallelogram_lattice(O, vecs)

    pts = np.array(l_bars)
    starts = pts.__getitem__(slice(0, None, 3))
    ends = pts.__getitem__(slice(1, None, 3))
    lengths = np.abs(ends - starts)
    if ref_lengths is None:
        ref_lengths = lengths
    else:
        drift = float(np.max(np.abs(lengths - ref_lengths)))
        if drift > max_len_drift:
            max_len_drift = drift

    expected_tip = O + sum(vecs)
    sum_err = float(np.abs(chain_out.__getitem__(-1) - expected_tip))
    if sum_err > max_sum_err:
        max_sum_err = sum_err

print(f"Verified 120-parallelogram lattice ({len(ref_lengths)} rigid bars):")
print(f"  Max bar-length drift: {max_len_drift:.2e}")
print(f"  Max pen-tip sum error: {max_sum_err:.2e}")
assert max_len_drift < 1e-10, f"Bar length drift too high: {max_len_drift}"
assert max_sum_err < 1e-10, f"Pen-tip sum error too high: {max_sum_err}"

# 3. Set up Matplotlib figure
fig, ax = plt.subplots(figsize=(10.5, 6.8))
ax.set_aspect('equal')
ax.set_xlim(-0.8, 2.7)
ax.set_ylim(-0.9, 2.1)
ax.set_title('True Kempe Linkage: Contraparallelograms + 120-Parallelogram Rigid Grid')
ax.grid(True, linestyle='--', alpha=0.35)

ax.plot(z.real, z.imag, ':', color='#CBD5E0', lw=1.2, label='Target Cursive Path')

kempe_gen_line = ax.plot(list(), list(), '-', color='#D69E2E', lw=0.9, alpha=0.45,
                         label='Kempe Contraparallelograms').pop()
lattice_line = ax.plot(list(), list(), '-', color='#A0AEC0', lw=0.65, alpha=0.35,
                       label='120-Parallelogram Grid (240 Rigid Bars)').pop()
chain_line = ax.plot(list(), list(), 'o-', color='#2D3748', lw=2.0, markersize=3.5,
                     label='Output Vector Sum Chain').pop()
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

    theta = theta_offset + 2 * np.pi * (frame / num_samples)
    cranks_s, all_kempe_bars = solve_kempe_cranks(theta, run_cache)

    kempe_pts = np.array(all_kempe_bars)
    kempe_gen_line.set_data(kempe_pts.real, kempe_pts.imag)

    vectors = list()
    for f in active_freqs:
        unit_crank = (cranks_s.get(f) - O) / s_k
        vectors.append(harmonics.get(f) * unit_crank)

    chain_list, lattice_bars = build_rigid_parallelogram_lattice(O, vectors)

    lat_pts = np.array(lattice_bars)
    lattice_line.set_data(lat_pts.real, lat_pts.imag)

    chain_pts = np.array(chain_list)
    chain_line.set_data(chain_pts.real, chain_pts.imag)

    traced_x.append(float(chain_pts.__getitem__(-1).real))
    traced_y.append(float(chain_pts.__getitem__(-1).imag))
    trace_line.set_data(traced_x, traced_y)

    return (kempe_gen_line, lattice_line, chain_line, trace_line)

anim = FuncAnimation(fig, update, frames=num_samples, interval=20, blit=True)
plt.show()
