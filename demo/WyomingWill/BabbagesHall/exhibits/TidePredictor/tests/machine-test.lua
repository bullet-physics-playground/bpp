-- machine-test.lua: the tide predictor's whole moving machine (lib/machine.lua):
-- the drive, the cranks with their pulleys, the cord and the pen. Does the
-- pen draw the tide? (FINDINGS.md)
--
-- The cord and pen settle first, the hand holding still (MT_SETTLE s); then
-- the hand turns the main shaft (MT_TURNS turns a second: 0.2 is a day in
-- 10 s). Prints every second the pen's rise since the hand has turned half
-- a second against (1) twice the rise of the pulleys' heights, as they are
-- (the cord's error), (2) the change in a tight string's length round the
-- pulleys where they are (the string error: the cord's own stretch and
-- sway, without the runs' lean) and (3) the tide as the gears and phases
-- should make it (the whole machine's error), in cm on the pen; and after
-- 10 s each error's RMS and largest, the cord's stretch, and the computing
-- time. MT_DEBUG=1 adds each second where the pulleys are, and the cord's
-- stretch by 50 beads from its fixed end.
--
-- From the top folder (-n counts the settling too: 600 + 60 x MT_SETTLE):
--   build/release/bpp -f demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/tests/machine-test.lua -n 720
-- MT_TURNS (0.2), MT_PEN (kg, 0.03), MT_ROPE (the cord, kg, 0.02), MT_SCALE
-- (cm a metre, 3.1), MT_BEAD (0.3), MT_HZ (1200), MT_IT (50), MT_ONLY
-- ("M2,S2": only those columns), MT_YOKE (0: the pulleys on the cranks, not slotted yokes), MT_ORDER
-- ("far": M2 farthest from the pen), MT_DROP (cm the fixed pulleys hang
-- lower, 0), MT_PLANE (0: the beads free to leave the pulleys' plane),
-- MT_PIVOT (0: each pulley part of its crank), MT_CORD ("beads": a chain of beads,
-- not the cord calculated), MT_SETTLE (2).
local common = require "common"
local function num(k, d) return tonumber(os.getenv(k) or "") or d end
local DIR
for _, d in ipairs({ "", "../", "demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/" }) do
  local f = io.open(d .. "lib/machine.lua", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "machine test: can't find lib/machine.lua")
local SUB = num("MT_HZ", 1200)
local STEP = 1 / SUB
local NSTEPS = math.floor(SUB / 60 + 0.5)
common.setTiming(STEP, 0, STEP)
pcall(function() v:setSolverIterations(num("MT_IT", 50)) end)
v.gravity = btVector3(0, -981, 0)
local only
if os.getenv("MT_ONLY") then only = {}; for n in os.getenv("MT_ONLY"):gmatch("[^,]+") do only[#only + 1] = n end end
local MC = dofile(DIR .. "lib/machine.lua")(v, DIR, { scale = num("MT_SCALE", 3.1), pen = num("MT_PEN", 0.03),
  bead = num("MT_BEAD", 0.3), only = only, drop = num("MT_DROP", 0), rope = num("MT_ROPE", 0.02), plane = os.getenv("MT_PLANE") ~= "0", pivoted = os.getenv("MT_PIVOT") ~= "0", yoke = os.getenv("MT_YOKE") ~= "0", order = os.getenv("MT_ORDER"), cord = os.getenv("MT_CORD") })
print(string.format("MACHINE %d columns, cord %.0f cm of %s (tight string to the guide %.1f cm), pen %.0f g", #MC.cols, MC.cordLength, MC.nb > 0 and (MC.nb .. " beads") or "string, calculated", MC.cordGeom(), 1000 * num("MT_PEN", 0.03)))
for _, col in ipairs(MC.cols) do
  print(string.format("  %-4s crank %.2f cm at height %.1f, its pin at %+.0f degrees", col.k.name, col.A, col.y, math.deg(col.phi0)))
end

local W_MAIN = 2 * math.pi * num("MT_TURNS", 0.2)
local t = 0
local SETTLE = num("MT_SETTLE", 2)                                   -- (s the hand holds still while the cord and pen settle)
local function drive()
  MC.main.hinge:enableAngularMotor(true, W_MAIN * math.max(0, math.min(1, (t - SETTLE) / 0.5)), 200)
  if MC.step then MC.step(STEP) end                                 -- (the calculated cord)
end
v:preSim(function()
  for k = 1, NSTEPS - 1 do drive(); v:stepSimulation(STEP, 0, STEP); t = t + STEP end
  drive(); t = t + STEP
end)

local frames, clock0 = 0, os.clock()
local base, eCord, eTide, eGeom = nil, {}, {}, {}
local function stats(es)
  local n, ss, worst = 0, 0, 0
  for _, e in ipairs(es) do n = n + 1; ss = ss + e * e; worst = math.max(worst, math.abs(e)) end
  return n > 0 and math.sqrt(ss / n) or 0, worst
end
v:postSim(function()
  frames = frames + 1
  for _, s in ipairs(MC.GR.shafts) do s.track() end
  local F0 = math.floor(SETTLE * 60 + 0.5)
  if frames == F0 + 20 then MC.mainSense = MC.main.turns() >= 0 and 1 or -1 end
  local pen = MC.pen.body:getCenterOfMassPosition().y
  if frames == F0 + 30 then base = { pen = pen, sum = MC.sumPulleys(), tide = MC.tide(MC.hours()), geom = MC.cordGeom() } end
  if base then
    local dp = pen - base.pen
    local ec = dp - (MC.sumPulleys() - base.sum)
    local et = dp - (MC.tide(MC.hours()) - base.tide)
    local eg = dp - (MC.cordGeom() - base.geom)                   -- (against the tight string: stretch and sway)
    if frames > F0 + 60 then eCord[#eCord + 1] = ec; eTide[#eTide + 1] = et; eGeom[#eGeom + 1] = eg end
    if (frames - F0) % 60 == 0 and os.getenv("MT_DEBUG") and MC.nb > 0 then        -- (the beads' length against the tight string's, and where it's slack)
      local L = 0
      for i = 2, MC.nb do L = L + (MC.beads[i].body:getCenterOfMassPosition() - MC.beads[i - 1].body:getCenterOfMassPosition()):length() end
      local run = MC.guide.pos.y - MC.beads[MC.nb].body:getCenterOfMassPosition().y
      for _, col in ipairs(MC.cols) do
        local a, b = col.pin(), col.centre()
        print(string.format("DEBUG %-3s pin (%.2f, %.2f)  pulley (%.2f, %.2f, %.2f)", col.k.name, a.x, a.y, b.x, b.y, b.z))
      end
      local seg, l0 = {}, 2 * (MC.r or 0.3) * 1.1
      for j = 0, math.floor((MC.nb - 2) / 50) do
        local a, b, ls = 2 + 50 * j, math.min(MC.nb, 51 + 50 * j), 0
        for i = a, b do ls = ls + (MC.beads[i].body:getCenterOfMassPosition() - MC.beads[i - 1].body:getCenterOfMassPosition()):length() end
        seg[#seg + 1] = string.format("%+.1f", 100 * (ls / ((b - a + 1) * l0) - 1))
      end
      print("DEBUG stretch % by 50 beads from the fixed end: " .. table.concat(seg, " "))
      print(string.format("DEBUG beads %.3f  string %.3f + run %.3f = %.3f  slack %+.3f", L, MC.cordGeom(), run, MC.cordGeom() + run, L - MC.cordGeom() - run))
    end
    if (frames - F0) % 60 == 0 then
      print(string.format("MACHINE t %4.1f  hour %5.2f  pen %+7.3f cm  cord error %+6.3f  string error %+6.3f  tide error %+6.3f", (frames - F0) / 60, MC.hours(), dp, ec, eg, et))
    end
  end
  if frames > F0 and (frames - F0) % 600 == 0 then
    local L = MC.cordLength
    for i = 2, MC.nb do L = L + (MC.beads[i].body:getCenterOfMassPosition() - MC.beads[i - 1].body:getCenterOfMassPosition()):length() end
    if MC.nb > 0 then L = L - MC.cordLength end
    local cr, cw = stats(eCord)
    local tr, tw = stats(eTide)
    local gr, gw = stats(eGeom)
    print(string.format("RESULT machine, %d columns, %.1f s (%.1f tide hours): cord error RMS %.3f cm, largest %.3f; string error RMS %.3f, largest %.3f; tide error RMS %.3f, largest %.3f; stretch %.2f%%; %.1f s of computing",
      #MC.cols, (frames - F0) / 60, MC.hours(), cr, cw, gr, gw, tr, tw, 100 * (L / MC.cordLength - 1), os.clock() - clock0))
  end
end)
