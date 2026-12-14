-- schickard-geometry.lua -- Babbage's Hall, Schickard's calculating clock
--
-- Every moving part's shape, as primitives with masses, in one place: the
-- simulation builds its bodies from these, and the exhibit writes them out
-- for OpenSCAD (parts/geometry.scad), which builds the printed parts from
-- the same primitives. So what is printed is what was simulated.
--
-- The machine as you face it (cm): x to the right, y up, z toward you. The
-- digits' axles run along z at height 0; the units on the right (x = 0),
-- the others to the left, S apart. A digit turns COUNTERCLOCKWISE (as you
-- see it) to count up.
--
-- Each digit has three things on its axle, in three planes:
--   its wheel of ten teeth (the main plane, ZM), which its detent holds and
--     the intermediate wheel on its right drives;
--   behind or in front of it (a carry plane, ZP, alternating so that
--     neighbours' carries don't meet), the SINGLE TOOTH: once a turn, as
--     the digit goes from 9 to 0, it pushes the intermediate wheel below
--     and to its left round by a tenth of a turn.
-- The intermediate wheel turns the next digit on by one, the same way round
-- (it is there for that: two wheels meshing turn opposite ways). It has a
-- wheel of ten teeth like a digit's, meshing with the next digit's, and in
-- the single tooth's plane ten pins (Bölter's alternative to Schickard's
-- shortened teeth), set half a tooth round from its teeth.
--
-- Primitives: { "hull", { {x,y,z}, ... }, mass, cx, cy, cz }  (cx..: where its mass is)
--             { "sphere", cx, cy, cz, r, mass }
--
-- Every number here was tuned in the simulation (see FINDINGS.md).

local G = {}
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end   -- (Lua 5.1 and 5.2 have math.atan2; 5.3 and later, math.atan(y, x))

G.ND = 6                      -- digits: units to hundred thousands
G.S = 5.5                     -- the axles' spacing (Bölter's reconstruction: 55.8 mm)
G.STEP = 36                   -- degrees a digit turns per unit

-- the wheels of ten teeth (digits and intermediates alike)
G.R, G.ADD, G.DED = 1.6, 0.35, 0.4       -- pitch radius, addendum, dedendum
G.RT, G.RR = G.R + G.ADD, G.R - G.DED     -- tip, root
G.W0, G.W1 = 0.23, 0.11                   -- a tooth's half-width at its root and its tip
G.ZM = { 0, 0.5 }                         -- the main plane
G.ZP = { { 0.6, 1.1 }, { -1.1, -0.6 } }   -- the carry planes: A in front (even digits), B behind (odd)
G.BETA = 88                               -- at a whole reading a digit's wheel has a gap here (degrees,
                                          -- counterclockwise from the right): its detent's place
-- the intermediate wheel: from the carrying digit's axle, 6.0 away, and 3.2
-- (twice the pitch radius) from the next digit's
G.MX, G.MY = 5.09, -3.17
-- the single tooth, a round-ended blade from the hub out to RTOOTH
G.HUB1 = 1.6                              -- its hub
G.RTOOTH = 4.11                           -- its tip's radius: 4.09 to 4.13 works (FINDINGS.md)
G.TW = 0.10                               -- its half-width
G.TZ = 0.14                               -- (it stands this far off its plane's inner face: the pins' plate)
-- the intermediate wheel's pins
G.PR, G.PIN_R = 2.0, 0.10                 -- their circle, their radius
G.PLATE_T = 0.12                          -- the plate they stand on

-- masses (kg) and moments of inertia (kg cm^2) of the moving parts
G.DIGIT_MASS, G.DIGIT_I = 0.02, 0.03
G.INTER_MASS, G.INTER_I = 0.012, 0.025

-- the detents: a nose (a ball, NOSE_R) on a PLA leaf LEAF_L long, its root
-- to the right of the nose, pressing the nose into the gap at BETA
G.NOSE_R, G.LEAF_L = 0.32, 2.5
G.NOSE_AT = 1.78                          -- the nose's centre from the axle, in a gap
G.NOSE_Z = 0.25
G.LEAF_T = 0.10                           -- the leaf's thickness (cm)
G.LEAF_W = 0.5                            -- its width
G.DET_PRE = 0.05                          -- its preload, as a turn about its root (radians)
G.DET_MASS, G.DET_I = 0.002, 0.0003
G.PLA_E = 3.5e9                           -- PLA's Young's modulus (Pa)

-- the bell: in the place of a seventh intermediate wheel, a lever with two
-- pins that the last digit's single tooth swings as it goes from 9 to 0
G.BELL_SWING = 30                         -- degrees of swing at which the hammer reaches the bell

function G.xd(i) return -i * G.S end
function G.plane(i) return G.ZP[i % 2 + 1] end
-- the intermediate wheel after digit i (the bell's lever after the last), and
-- the direction from it to digit i's axle (degrees)
function G.inter(i) return G.xd(i) - G.MX, G.MY end
function G.toward(i)
  local x, y = G.inter(i)
  return math.deg(atan2(-y, G.xd(i) - x))
end
-- the single tooth's direction in its digit's frame at reading 0: it points
-- at the intermediate wheel at reading 9.5
function G.toothAngle()
  return math.deg(atan2(G.MY, -G.MX)) - G.STEP * 9.5
end
-- the leaf's stiffness against turning about its root (a cantilever bent by a
-- load at its end: torque = 3EI/L per radian), in kg cm^2 / s^2 per radian
function G.detentStiffness()
  local b, t, L = G.LEAF_W / 100, G.LEAF_T / 100, G.LEAF_L / 100
  return 3 * G.PLA_E * (b * t ^ 3 / 12) / L * 1e4
end

-- ---------------------------------------------------------------------------
-- shapes
-- ---------------------------------------------------------------------------
local function hull(pts, m, cx, cy, cz) return { "hull", pts, m, cx or 0, cy or 0, cz or 0 } end
local function prism(xy, z0, z1, m)
  local pts, cx, cy = {}, 0, 0
  for _, p in ipairs(xy) do
    pts[#pts + 1] = { p[1], p[2], z0 }; pts[#pts + 1] = { p[1], p[2], z1 }
    cx, cy = cx + p[1] / #xy, cy + p[2] / #xy
  end
  return hull(pts, m, cx, cy, (z0 + z1) / 2)
end
local function disc(r, z0, z1, m, n)
  local xy = {}
  n = n or 24
  for k = 0, n - 1 do local a = 2 * math.pi * k / n; xy[#xy + 1] = { r * math.cos(a), r * math.sin(a) } end
  local p = prism(xy, z0, z1, m); p[4], p[5] = 0, 0
  return p
end
local function rot(a, x, y) local c, s = math.cos(math.rad(a)), math.sin(math.rad(a)); return x * c - y * s, x * s + y * c end
-- a tooth centred on angle a (degrees), from r0 to r1, half-widths w0, w1
local function tooth(a, r0, r1, w0, w1, z0, z1, m)
  local xy = {}
  for _, q in ipairs({ { r0, -w0 }, { r1, -w1 }, { r1, w1 }, { r0, w0 } }) do xy[#xy + 1] = { rot(a, q[1], q[2]) } end
  return prism(xy, z0, z1, m)
end
-- a round-ended blade on angle a, from r0 out to r1, half-width w
local function blade(a, r0, r1, w, z0, z1, m)
  local xy = { { rot(a, r0, -w) }, { rot(a, r0, w) } }
  for k = -8, 8 do
    local b = math.rad(90 * k / 8)
    xy[#xy + 1] = { rot(a, r1 - w + w * math.cos(b), w * math.sin(b)) }
  end
  return prism(xy, z0, z1, m)
end
-- a wheel of ten teeth, its first tooth at phase (degrees), in z0..z1
local function wheel(P, phase, z0, z1, m)
  P[#P + 1] = disc(G.RR, z0, z1, m * 0.6, 32)
  for k = 0, 9 do P[#P + 1] = tooth(phase + G.STEP * k, G.RR - 0.05, G.RT, G.W0, G.W1, z0, z1, m * 0.04) end
end
G.wheel = function(phase, z0, z1, m) local P = {}; wheel(P, phase, z0, z1, m or 0.01); return P end

-- a digit, in its own frame (its axle along z through the origin, at reading 0)
function G.digit(i)
  local P = {}
  wheel(P, G.BETA + G.STEP / 2, G.ZM[1], G.ZM[2], 0.008)
  P[#P + 1] = disc(0.4, -1.2, 1.2, 0.002, 12)                    -- (its axle)
  local Z = G.plane(i)
  P[#P + 1] = disc(G.HUB1, Z[1], Z[2], 0.003)                     -- the single tooth's hub
  P[#P + 1] = blade(G.toothAngle(), G.HUB1 - 0.1, G.RTOOTH, G.TW, Z[1] + G.TZ, Z[2], 0.001)
  return P
end

-- an intermediate wheel (after digit i), in its own frame: its pins only (its
-- wheel of teeth turns with the next digit: see the exhibit) and their plate.
-- The pins: a gap (between two) faces the carrying digit's axle at rest, so
-- that carrying and borrowing are mirror images.
function G.pins(i, n)
  local P, Z = {}, G.plane(i)
  local ph = G.toward(i) + G.STEP / 2
  P[#P + 1] = disc(G.PR + 0.15, Z[1], Z[1] + G.PLATE_T, 0.004, 32) -- the plate (under the single tooth: it stands TZ off it)
  P[#P + 1] = disc(0.4, math.min(Z[1], G.ZM[1]), math.max(Z[2], G.ZM[2]), 0.002, 12)   -- the hub
  local list = n == 2 and { 0, 9 } or { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }
  for _, k in ipairs(list) do
    local x, y = rot(ph + G.STEP * k, G.PR, 0)
    P[#P + 1] = disc(G.PIN_R, Z[1], Z[2], 0.0002, 12)
    for _, q in ipairs(P[#P][2]) do q[1] = q[1] + x; q[2] = q[2] + y end
    P[#P][4], P[#P][5] = x, y
  end
  return P
end
-- the intermediate's wheel of teeth: it meshes with the next digit's, whose
-- tooth nearest it is at gamma - delta (gamma: from the next digit's axle to it)
function G.interPhase(i)
  local x, y = G.inter(i)
  local gamma = math.deg(atan2(y, x - G.xd(i + 1)))
  local delta = (gamma - (G.BETA + G.STEP / 2)) % G.STEP
  return gamma + 180 + G.STEP / 2 + delta
end

-- digit i's detent, in the machine's frame: its nose (a ball, the only part
-- that touches anything) and the leaf's root
function G.detent(i)
  local b = math.rad(G.BETA)
  local nx, ny = G.xd(i) + G.NOSE_AT * math.cos(b), G.NOSE_AT * math.sin(b)
  local lx, ly = G.LEAF_L * math.sin(b), -G.LEAF_L * math.cos(b)
  return { "sphere", nx, ny, G.NOSE_Z, G.NOSE_R, G.DET_MASS }, { x = nx + lx, y = ny + ly, z = G.NOSE_Z }
end

-- where a primitive's mass is
function G.centre(p)
  if p[1] == "hull" then return p[4], p[5], p[6], p[3] end
  return p[2], p[3], p[4], p[6]                                   -- sphere
end

return G
