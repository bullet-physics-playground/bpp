-- drive-test.lua: the tide predictor's whole drive, meshing teeth and all:
-- does every crank turn at its constituent's speed? (FINDINGS.md)
--
-- The hand's crank turns the main shaft, which runs along the machine (x)
-- once in 12 hours (S2's speed). At each of the ten columns, 8 cm apart, a
-- pair of the Differential's mitre gears turns the column's shaft (along z,
-- toward you); S2's column carries its crank on that shaft, the other nine
-- turn theirs through two pairs of spur gears, (a/b)(c/d), up the column:
-- the column's shaft, an intermediate above it, the crank's shaft above
-- that (lib/constituents.lua has the trains). No cord yet: each crank
-- shaft carries the load of its pulley pulled down by the cord's two runs,
-- 2T on the crank pin (T, the pen's weight): a torque 2T A cos(angle),
-- turning one way then the other each half turn.
--
-- Prints every 2 s each crank's turns against (its ratio) times the main
-- shaft's, in degrees of its crank (the error), and at the end each one's
-- steady lag and wobble, and the computing time.
--
-- From the top folder:
--   build/release/bpp -f demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/tests/drive-test.lua -n 1200
-- DT_TURNS (the main shaft's turns a second, 0.2: a day in 10 s),
-- DT_PEN (the pen's weight, kg, 0.03), DT_SCALE (cm of crank to a metre of
-- tide, 3.1), DT_HZ (2400), DT_IT (20), DT_PHASE (the column mitres' turn
-- against the main shaft's, degrees, 11.25: half a tooth), DT_ONLY (one
-- constituent's column, by name, alone).
local common = require "common"
local function num(k, d) return tonumber(os.getenv(k) or "") or d end
local DIR
for _, d in ipairs({ "", "../", "demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/" }) do
  local f = io.open(d .. "lib/gears.lua", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "drive test: can't find lib/gears.lua")
local SUB = num("DT_HZ", 2400)
local STEP = 1 / SUB
local NSTEPS = math.floor(SUB / 60 + 0.5)
common.setTiming(STEP, 0, STEP)
pcall(function() v:setSolverIterations(num("DT_IT", 20)) end)
v.gravity = btVector3(0, -981, 0)
local TURNS = num("DT_TURNS", 0.2)
local T = num("DT_PEN", 0.03) * 981
local SCALE = num("DT_SCALE", 3.1)
local ONLY = os.getenv("DT_ONLY")

local ident = btQuaternion(0, 0, 0, 1)
local function qa(ax, ay, az, deg) return btQuaternion(btVector3(ax, ay, az), math.rad(deg)) end
local anchor = Cube(0.01, 0.01, 0.01, 0)
anchor.collides = false
v:add(anchor)
local GR = dofile(DIR .. "lib/gears.lua")(v, anchor, { mitreHulls = dofile(DIR .. "parts/mitre-hulls.lua") })
local C = dofile(DIR .. "lib/constituents.lua")
if ONLY then for _, k in ipairs(C) do if k.name == ONLY then C = { k }; break end end end
if os.getenv("DT_TRAIN") then                   -- (another train for the first column, to try)
  local t = {}
  for n in os.getenv("DT_TRAIN"):gmatch("%d+") do t[#t + 1] = tonumber(n) end
  C[1] = { name = C[1].name, amp = C[1].amp, phase = C[1].phase, speed = C[1].speed, train = t }
end

local SP = 8                                    -- cm between the columns
local YM, ZM = 20, -20                          -- the main shaft's axis: height, depth
local X0 = -SP * (#C - 1) / 2
local APEX = GR.APEX
local W = GR.W
local L1 = APEX + 1.5                           -- the first layer of spur gears, from the main shaft's axis (z)
local L2 = L1 + W + num("DT_GAP", 0.1)          -- the second
local PH = math.rad(num("DT_PHASE", 11.25))

-- the main shaft: its own z along the world's x, through every column's mitre
local mainPieces = {}
for i = 1, #C do
  local x = X0 + (i - 1) * SP
  mainPieces[#mainPieces + 1] = function(c)
    return GR.mitre(c, ident, btVector3(0, 0, x - APEX))                  -- (back at x - APEX, apex at x)
  end
end
local main = GR.shaft(btTransform(qa(0, 1, 0, 90), btVector3(0, YM, ZM)), mainPieces)

-- the columns
local cols = {}
for i, k in ipairs(C) do
  local x = X0 + (i - 1) * SP
  local col = { k = k, ratio = 1 }
  -- the column's shaft: along z through the main shaft's axis; its mitre's
  -- back 3 cm in front of it, the apex on the main shaft's axis
  local pieces = { function(c) return GR.mitre(c, qa(1, 0, 0, 180) * qa(0, 0, 1, math.deg(PH)), btVector3(0, 0, APEX)) end }
  if k.train then
    local a, b, cc, d = k.train[1], k.train[2], k.train[3], k.train[4]
    col.ratio = a / b * cc / d
    pieces[#pieces + 1] = function(c) return GR.spur(c, a, L1, math.pi / 2) end        -- (a tooth facing up)
    col.drive = GR.shaft(btTransform(ident, btVector3(x, YM, ZM)), pieces)
    local y1 = YM + GR.centres(a, b)
    col.mid = GR.shaft(btTransform(ident, btVector3(x, y1, ZM)), {
      function(c) return GR.spur(c, b, L1, 3 * math.pi / 2 + math.pi / b) end,         -- (a gap facing down)
      function(c) return GR.spur(c, cc, L2, math.pi / 2) end })
    local y2 = y1 + GR.centres(cc, d)
    col.crank = GR.shaft(btTransform(ident, btVector3(x, y2, ZM)), {
      function(c) return GR.spur(c, d, L2, 3 * math.pi / 2 + math.pi / d) end })
  else
    col.drive = GR.shaft(btTransform(ident, btVector3(x, YM, ZM)), pieces)
    col.crank = col.drive
  end
  col.A = k.amp * SCALE                         -- the crank's radius, cm
  cols[i] = col
end

local W_MAIN = 2 * math.pi * TURNS
local t = 0
local function drive()
  main.hinge:enableAngularMotor(true, W_MAIN * math.min(1, t / 0.5), 200)
  for _, col in ipairs(cols) do
    local th = col.crank.turns() * 2 * math.pi
    col.crank.body:applyTorque(btVector3(0, 0, -2 * T * col.A * math.cos(th)))     -- (2T down on the crank pin)
  end
end
v:preSim(function()
  for k = 1, NSTEPS - 1 do drive(); v:stepSimulation(STEP, 0, STEP); t = t + STEP end
  drive(); t = t + STEP
end)

local frames, clock0 = 0, os.clock()
v:postSim(function()
  frames = frames + 1
  for _, s in ipairs(GR.shafts) do s.track() end
  local m = main.turns()
  for _, col in ipairs(cols) do
    local out = col.crank.turns()
    if not col.sense and math.abs(m) > 0.05 then col.sense = (out * m >= 0) and 1 or -1 end
    if col.sense and frames > 60 then
      local e = (col.sense * out - col.ratio * m) * 360
      col.errs = col.errs or {}
      col.errs[#col.errs + 1] = e
    end
  end
  if os.getenv("DT_SHAFTS") and frames % 15 == 0 then
    local l = {}
    for _, sh in ipairs(GR.shafts) do l[#l + 1] = string.format("%+.4f", sh.turns()) end
    print(string.format("SHAFTS t %4.2f  %s", frames / 60, table.concat(l, " ")))
  end
  if os.getenv("DT_SENSE") and frames == 60 then
    for _, col in ipairs(cols) do
      print(string.format("SENSE %s crank shaft turns %s about the world's z (main about x: %s)", col.k.name,
        col.crank.body:getAngularVelocity().z > 0 and "+" or "-", main.body:getAngularVelocity().x > 0 and "+" or "-"))
    end
  end
  if frames % 120 == 0 then
    local line = {}
    for _, col in ipairs(cols) do
      line[#line + 1] = string.format("%s %+.2f", col.k.name, col.errs and col.errs[#col.errs] or 0)
    end
    print(string.format("DRIVE t %4.1f  main %6.3f turns  errors (deg): %s", frames / 60, m, table.concat(line, "  ")))
  end
  if frames % 600 == 0 then
    print(string.format("RESULT drive, %d columns, %.1f s: %.1f s of computing", #cols, frames / 60, os.clock() - clock0))
    for _, col in ipairs(cols) do
      local es, n, mean, worst = col.errs or {}, 0, 0, 0
      for _, e in ipairs(es) do n = n + 1; mean = mean + e; worst = math.max(worst, math.abs(e)) end
      mean = n > 0 and mean / n or 0
      local sv = 0
      for _, e in ipairs(es) do sv = sv + (e - mean) ^ 2 end
      print(string.format("  %-4s ratio %.6f  crank %.2f cm  turned %s%.3f  lag %+.2f deg  wobble %.3f RMS  largest %.2f",
        col.k.name, col.ratio, col.A, (col.sense or 1) > 0 and "+" or "-", math.abs(col.crank.turns()), mean,
        n > 0 and math.sqrt(sv / n) or 0, worst))
    end
  end
end)
