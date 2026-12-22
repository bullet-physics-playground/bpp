-- machine-test.lua: the whole Differential Analyser (lib/machine.lua), its
-- drive meshing gears: does its pen draw y'' = -y, and how does the circle grow?
-- MT_TURNS (of band, 1), MT_DISC (the discs' turns a second, 0.25), MT_P0
-- (4), MT_HZ (2400), MT_IT (100), MT_RUB (0.2), MT_PLAY (the gears', cm, 0.02), MT_EQ (an equation of lib/equations.lua
-- other than the circle: prints the balls and pen against it), MT_LEAD (frontlash units
-- that lead each ball by so many cm; none without it), MT_LOG=file (x, the pen's
-- y', y, each frame), MT_SHAFTS=1 (every shaft's turns)
local common = require "common"
local function num(k, d) return tonumber(os.getenv(k) or "") or d end
local DIR
for _, d in ipairs({ "../", "demo/WyomingWill/BabbagesHall/exhibits/DifferentialAnalyser/" }) do
  local f = io.open(d .. "lib/machine.lua"); if f then f:close(); DIR = d; break end
end
assert(DIR, "machine test: can't find lib/machine.lua")
local HZ = num("MT_HZ", 2400)
local STEP, N = 1 / HZ, math.floor(HZ / 60 + 0.5)
common.setTiming(STEP, 0, STEP)
pcall(function() v:setSolverIterations(num("MT_IT", 100)) end)
assert(pcall(function() v:setSolverInfo("frictionDirections", 2); v:setSolverInfo("slipFriction", 0) end), "machine test: rebuild bpp (frictionDirections)")
v.gravity = btVector3(0, -981, 0)
v.cam:setUpVector(btVector3(0, 1, 0), true)
v.cam.pos = btVector3(6, 48, 62); v.cam.look = btVector3(4, 5, -12)
local DA = dofile(DIR .. "lib/machine.lua")(v, DIR, { p0 = num("MT_P0", 4), disc = num("MT_DISC", 0.25), turns = num("MT_TURNS", 1), rub = num("MT_RUB", 0.2), play = num("MT_PLAY", 0.02),
  frontlash = tonumber(os.getenv("MT_LEAD") or ""),
  bed = os.getenv("MT_EQ") and dofile(DIR .. "lib/equations.lua")[os.getenv("MT_EQ")].bed })
if os.getenv("MT_EQ") then              -- (another equation: the balls and the pen against the exact answer, every half second)
  local EQ = dofile(DIR .. "lib/equations.lua")[os.getenv("MT_EQ")]
  local fr, worst = 0, { 0, 0, 0, 0 }
  v:preSim(function() for _ = 1, N - 1 do DA.step(STEP); v:stepSimulation(STEP, 0, STEP) end; DA.step(STEP) end)
  v:postSim(function()
    fr = fr + 1
    local x, b1, b2, px, py = DA.x, DA.ball(1), DA.ball(2), DA.pen()
    local e1, e2 = EQ.ball(x); local f1, f2 = EQ.pen(x)
    if DA.t > 0.9 then for k, d in ipairs({ b1 - e1, b2 - e2, px - f1, py - f2 }) do worst[k] = math.max(worst[k], math.abs(d)) end end
    if fr % 30 == 0 then
      print(string.format("EQ %s t %.1f x %.3f: balls %.3f %.3f (%.3f %.3f) pen %.3f %.3f (%.3f %.3f); worst %.3f %.3f %.3f %.3f",
        os.getenv("MT_EQ"), DA.t, x, b1, b2, e1, e2, px, py, f1, f2, worst[1], worst[2], worst[3], worst[4]))
    end
  end)
  return
end
local log = os.getenv("MT_LOG") and io.open(os.getenv("MT_LOG"), "w")
local c0, fr, d, n, worst, pw = os.clock(), 0, { 0, 0 }, { 0, 0 }, 0, 0
local SIGN, C = { 1, -1 }, DA.L.LEAD / (2 * math.pi)
v:preSim(function()
  for _ = 1, N - 1 do DA.step(STEP); v:stepSimulation(STEP, 0, STEP) end
  DA.step(STEP)
end)
v:postSim(function()
  DA.follow()
  fr = fr + 1
  local P0, p1, p2 = DA.P0, DA.ball(1), DA.ball(2)
  local e1, e2 = P0 * math.cos(DA.x), P0 * math.sin(DA.x)
  worst = math.max(worst, math.abs(p1 - e1), math.abs(p2 - e2))
  local px, py = DA.pen()
  pw = math.max(pw, math.abs(px - p2), math.abs(py - p1))
  for i = 1, 2 do                            -- (how far each ball is behind where the other cylinder puts it)
    local vel = SIGN[i] * C * DA.int[3 - i].cyl:getAngularVelocity().z
    if DA.t > 1 and math.abs(vel) > 0.1 then
      d[i] = d[i] + ((i == 1 and P0 or 0) + SIGN[i] * C * DA.cyl[3 - i] - DA.ball(i)) * (vel > 0 and 1 or -1); n[i] = n[i] + 1
    end
  end
  if log then log:write(string.format("%.5f %.5f %.5f\n", DA.x, px, py)); log:flush() end
  if fr % 60 == 0 then
    local b1, b2 = d[1] / math.max(1, n[1]), d[2] / math.max(1, n[2])
    print(string.format("RESULT machine t %.0f: x %.3f waves; y %.3f (%.3f) y' %.3f (%.3f); radius %.4f of %.1f; largest error %.3f; pen %.3f %.3f, off the balls by %.3f at most; behind %.4f %.4f cm, so a wave should add %.3f; torque in %.3f %.3f, screws %.3f %.3f N cm; slip %.3f %.3f rad; %.0f s",
      DA.t, DA.x / 2 / math.pi, p1, e1, p2, e2, math.sqrt(p1 * p1 + p2 * p2), P0, worst, py, px, pw, b1, b2, 4 * (b1 + b2),
      DA.max.tin[1] / 100, DA.max.tin[2] / 100, DA.max.tout[1] / 100, DA.max.tout[2] / 100, math.abs(DA.path[1] - DA.cyl[1]), math.abs(DA.path[2] - DA.cyl[2]), os.clock() - c0))
    if os.getenv("MT_SHAFTS") then
      local u = DA.turn
      print(string.format("SHAFTS turns: discs %.4f %.4f  cyl %.4f %.4f  out %.4f %.4f  A %.4f B %.4f  screws %.4f %.4f  up %.4f", DA.discs[1] / 6.28319, DA.discs[2] / 6.28319,
        DA.cyl[1] / 6.28319, DA.cyl[2] / 6.28319, u.out[1] / 6.28319, u.out[2] / 6.28319, u.A / 6.28319, u.B / 6.28319, u.screw[1] / 6.28319, u.screw[2] / 6.28319, u.up / 6.28319))
    end
  end
end)
