-- cord-test.lua: can a rope of beads add the motions of pulleys, as the
-- wire of Kelvin's tide predictor does? (HANDOFF.md, section 7.)
--
-- A cord fixed at one end passes alternately over and under N pulleys,
-- the upper row's above, the lower row's below, each pulley driven up and
-- down by its own sine (period, amplitude, phase); then over a fixed guide
-- pulley and down to the pen, a weight on a vertical slider. Every run of
-- cord between pulleys is vertical (the pulleys stand 2R apart across), so
-- a pulley moving up by d (or a lower one down by d) takes up 2d of cord,
-- and the pen rises 2d: the pen is twice the sum. The cord is beads joined
-- by ball joints (tools/rope-test.lua, MACHINES.md "Rope"), sliding over
-- frictionless pulleys.
--
-- Prints, every half second: the pen's height against twice the sum of the
-- pulleys' measured movements (the error), the cord's stretch, and the
-- farthest a bead has strayed from its pulley's rim. At the end, the
-- error's RMS and largest, and how long it took.
--
-- From the top folder:
--   build/release/bpp -f demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/tests/cord-test.lua -n 1800
-- CT_N (pulleys, 4), CT_R (pulley radius, cm, 1.5), CT_BEAD (bead radius,
-- 0.3), CT_GAP (bead spacing over diameter, 1.1), CT_ROPE (the cord's mass,
-- kg, 0.02), CT_PEN (the pen's, 0.03), CT_A (amplitude, cm, 2), CT_HZ (steps
-- a second, 2400), CT_IT (solver passes, 100), CT_SPEED (times faster: the
-- periods are 3, 4.3, 5.1, 7 s ... divided by it), CT_THREADS (Bullet's
-- threads, in a bpp built with them: the cord ties every pulley into one
-- island, so they shouldn't help; measured on the dominoes, a chain too).
local common = require "common"
local function num(k, d) return tonumber(os.getenv(k) or "") or d end
local N = math.floor(num("CT_N", 4))
local R = num("CT_R", 1.5)
local r = num("CT_BEAD", 0.3)
local GAP = num("CT_GAP", 1.1)
local ROPE_M = num("CT_ROPE", 0.02)
local PEN_M = num("CT_PEN", 0.03)
local A = num("CT_A", 2)
local SUB = num("CT_HZ", 2400)
local SPEED = num("CT_SPEED", 1)
local STEP = 1 / SUB
local NSTEPS = math.floor(SUB / 60 + 0.5)
common.setTiming(STEP, 0, STEP)
pcall(function() v:setSolverIterations(num("CT_IT", 100)) end)
local THREADS = 0                         -- (CT_THREADS: Bullet's threads, in a bpp built with them)
if os.getenv("CT_THREADS") then pcall(function() THREADS = v:setThreads(num("CT_THREADS", 1)) end) end
v.gravity = btVector3(0, -981, 0)

local YL = 15                            -- the lower row's middle height (cm)
local YU = YL + 2 * R + 4 * A + 3        -- the upper row's: clear of the lower at their nearest
local X0 = -N * R                        -- the first pulley's x
local PERIODS = { 3, 4.3, 5.1, 7, 2.3, 6.1, 3.7, 8.3, 4.7, 5.7 }
local pulleys = {}
local anchor = Cube(1, 1, 1, 0)
anchor.pos = btVector3(0, -50, -20)
v:add(anchor)
local QV = btQuaternion(btVector3(0, 0, 1), math.pi / 2)        -- (a slider's frame: its x up)
for i = 1, N do
  local upper = i % 2 == 1
  local p = Cylinder(R, 1.2, 0.5)
  p.pos = btVector3(X0 + (i - 1) * 2 * R, upper and YU or YL, 0)
  p.col = upper and "#b08040" or "#4080b0"
  v:add(p)
  local b = p.body
  pcall(function() b:setFriction(0); b:setActivationState(4) end)
  local fa = btTransform(QV, p.pos - anchor.pos)
  local fb = btTransform(QV, btVector3(0, 0, 0))
  local c = btSliderConstraint(anchor.body, b, fa, fb, true)
  c:setLowerLinLimit(-3 * A); c:setUpperLinLimit(3 * A)
  c:setLowerAngLimit(0); c:setUpperAngLimit(0)
  c:setPoweredLinMotor(true); c:setMaxLinMotorForce(1e6)
  v:addConstraint(c)
  pulleys[i] = { obj = p, c = c, upper = upper, y0 = p.pos.y, T = PERIODS[(i - 1) % #PERIODS + 1] / SPEED,
                 ph = 0.7 * i }
end
-- the guide pulley, fixed, after the last; the pen hangs from it
local last = pulleys[N]
local G = Cylinder(R, 1.2, 0)
G.pos = btVector3(last.obj.pos.x + 2 * R, YU + 3 * A + 4, 0)
G.col = "#888"
v:add(G)
pcall(function() G.body:setFriction(0) end)

-- the cord's path: up from the anchor point to the first (upper) pulley's
-- left side, round it, down to the next's left side ... round the guide, down
local RR = R + r                         -- (the beads' centres, round a pulley)
local path = {}                          -- points, in order (arcs sampled finely)
local function add(p) path[#path + 1] = p end
local function arc(c, a0, a1)
  local n = math.max(8, math.floor(math.abs(a1 - a0) * RR / (r * 0.5)))
  for k = 0, n do local a = a0 + (a1 - a0) * k / n; add(btVector3(c.x + RR * math.cos(a), c.y + RR * math.sin(a), 0)) end
end
local fix = btVector3(X0 - RR, YL - 2, 0)
add(fix)
for i = 1, N do
  local c = pulleys[i].obj.pos
  if pulleys[i].upper then arc(c, math.pi, 0) else arc(c, math.pi, 2 * math.pi) end
end
arc(G.pos, math.pi, 0)
local penTop = btVector3(G.pos.x + RR, YL, 0)
add(penTop)
-- (beads spaced evenly along it)
local seg = 2 * r * GAP
local beads, pts = {}, {}
local acc, k = 0, 1
pts[1] = path[1]
for i = 2, #path do
  local a, b = path[i - 1], path[i]
  local d = (b - a):length()
  while acc + d >= seg do
    local t = (seg - acc) / d
    a = a + (b - a) * t; d = (b - a):length(); acc = 0
    pts[#pts + 1] = a
  end
  acc = acc + d
end
local nb = #pts
for i = 1, nb do
  local s = Sphere(r, (i == 1) and 0 or ROPE_M / nb)            -- (the first, fixed: the cord's end)
  s.pos = pts[i]
  s.col = "#eee"
  v:add(s)
  pcall(function() s.body:setFriction(0); s.body:setActivationState(4) end)
  beads[i] = s
end
for i = 2, nb do
  local p, q = beads[i - 1].pos, beads[i].pos
  local mid = (p + q) * 0.5
  v:addConstraint(btPoint2PointConstraint(beads[i - 1].body, beads[i].body, mid - p, mid - q))
end
-- the pen: a weight on a vertical slider, hung from the last bead
local pen = Cube(1, 1, 1, PEN_M)
pen.pos = pts[nb] + btVector3(0, -0.5 - r, 0)
pen.col = "#333"
v:add(pen)
pcall(function() pen.body:setActivationState(4); pen.body:setFriction(0) end)
v:addConstraint(btPoint2PointConstraint(beads[nb].body, pen.body, btVector3(0, -r, 0), btVector3(0, 0.5, 0)))
local pc = btSliderConstraint(anchor.body, pen.body, btTransform(QV, pen.pos - anchor.pos), btTransform(QV, btVector3(0, 0, 0)), true)
pc:setLowerLinLimit(-100); pc:setUpperLinLimit(100)
pc:setLowerAngLimit(0); pc:setUpperAngLimit(0)
v:addConstraint(pc)
local L0 = 0
for i = 2, nb do L0 = L0 + (beads[i].pos - beads[i - 1].pos):length() end
print(string.format("CORD %d pulleys, %d beads (%.2f g each), cord %.1f cm, pen %.0f g, %d Hz, %d passes, %d threads",
  N, nb, 1000 * ROPE_M / nb, L0, 1000 * PEN_M, SUB, num("CT_IT", 100), THREADS))

-- driving: each pulley's motor at the sine's speed, corrected to its place
local t = 0
local function want(p, tt) return A * math.sin(2 * math.pi * tt / p.T + p.ph) end
local function drive()
  for _, p in ipairs(pulleys) do
    local w = 2 * math.pi / p.T
    local vel = A * w * math.cos(w * t + p.ph) + 20 * (want(p, t) - p.c:getLinearPos())
    p.c:setTargetLinMotorVelocity(vel)
  end
end
-- (start at the sines' values at t = 0, before any step: the pulleys move there with the cord, slowly)
local RAMP = 1.0                         -- s: the amplitude grows from 0, so nothing jerks at the start
local function amp(tt) return math.min(1, tt / RAMP) end
want = function(p, tt) return amp(tt) * A * math.sin(2 * math.pi * tt / p.T + p.ph) end
drive = function()
  for _, p in ipairs(pulleys) do
    local w = 2 * math.pi / p.T
    local vel = amp(t) * A * w * math.cos(w * t + p.ph) + 20 * (want(p, t) - p.c:getLinearPos())
    p.c:setTargetLinMotorVelocity(vel)
  end
end
v:preSim(function()
  drive()
  for k2 = 1, NSTEPS - 1 do v:stepSimulation(STEP, 0, STEP); t = t + STEP; drive() end
  t = t + STEP
end)

local function sumMoves()
  local s = 0
  for _, p in ipairs(pulleys) do
    local d = p.obj.body:getCenterOfMassPosition().y - p.y0
    s = s + (p.upper and d or -d)
  end
  return 2 * s
end
local frames, worst, errs, clock0 = 0, 0, {}, os.clock()
local function result()
  local n, ss, m = 0, 0, 0
  for i, e in ipairs(errs) do if i > 60 then n = n + 1; ss = ss + e * e; m = m + e end end
  m = n > 0 and m / n or 0
  local sv = 0
  for i, e in ipairs(errs) do if i > 60 then sv = sv + (e - m) ^ 2 end end
  print(string.format("RESULT cord: %d pulleys, %d beads; error RMS %.3f cm, largest %.3f (after the first 2 s): a steady %.3f and a wobble of %.3f RMS, against a swing of %.1f cm; %.1f s of computing for %.1f s",
    N, nb, n > 0 and math.sqrt(ss / n) or -1, worst, m, n > 0 and math.sqrt(sv / n) or -1, 2 * N * A, os.clock() - clock0, frames / 60))
end
local pen0, strayMax = nil, 0
v:postSim(function()
  frames = frames + 1
  if frames % 300 == 0 then result() end           -- (every 5 s: the last is the run's)
  local py = pen.body:getCenterOfMassPosition().y
  if frames == 30 then pen0 = py - sumMoves() end           -- (settled: where the pen stands for a sum of 0)
  if pen0 and frames > 30 then
    local e = py - (pen0 + sumMoves())
    errs[#errs + 1] = e
    if frames > 90 then worst = math.max(worst, math.abs(e)) end
  end
  -- (a bead strayed: how far the nearest pulley's rim is, for beads near one)
  for i = 2, nb do
    local q = beads[i].body:getCenterOfMassPosition()
    for _, p in ipairs(pulleys) do
      local c = p.obj.body:getCenterOfMassPosition()
      local d = math.sqrt((q.x - c.x) ^ 2 + (q.y - c.y) ^ 2)
      if d < RR + 0.5 then strayMax = math.max(strayMax, RR - d) end
    end
  end
  if frames % 30 == 0 and pen0 and #errs > 0 then
    local L = 0
    for i = 2, nb do L = L + (beads[i].body:getCenterOfMassPosition() - beads[i - 1].body:getCenterOfMassPosition()):length() end
    print(string.format("CORD t %5.1f  pen %7.3f  2*sum %7.3f  error %6.3f cm  stretch %.3f%%  a bead inside a rim by %.3f cm",
      frames / 60, py - pen0, sumMoves(), errs[#errs], 100 * (L / L0 - 1), strayMax))
  end
end)
