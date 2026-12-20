-- amplifier-test.lua: Bush's torque amplifier, two drums and two bands of
-- beads (lib/capstan.lua). The input is led to and fro through a soft
-- spring, whose twist reads the torque it needs; the output turns against
-- a steady rubbing load. How far does the output lag, how much torque does
-- the input give, and how much does the output deliver?
-- AM_LOAD (N cm, 0.5), AM_AMP (the input's swing, turns, 1), AM_T (its
-- period, s, 8), AM_MU (0.25), AM_TURNS (2), AM_W (the drums' turns a
-- second, 1), AM_HZ (2400), AM_IT (100), AM_MASS (a band's, kg, 0.001),
-- AM_DIRECT=1 (no bands: the input drives the load by itself)
local common = require "common"
local function num(k, d) return tonumber(os.getenv(k) or "") or d end
local CAP
for _, d in ipairs({ "../", "demo/WyomingWill/BabbagesHall/exhibits/DifferentialAnalyser/" }) do
  local f = io.open(d .. "lib/capstan.lua"); if f then f:close(); CAP = dofile(d .. "lib/capstan.lua"); break end
end
local LOAD, AMP, T = num("AM_LOAD", 0.5) * 100, num("AM_AMP", 1) * 2 * math.pi, num("AM_T", 8)
local HZ = num("AM_HZ", 2400)
local STEP, N = 1 / HZ, math.floor(HZ / 60 + 0.5)
common.setTiming(STEP, 0, STEP)
pcall(function() v:setSolverIterations(num("AM_IT", 100)) end)
v.gravity = btVector3(0, -981, 0)
local anchor = Cube(0.1, 0.1, 0.1, 0); anchor.pos = btVector3(0, -20, 0); anchor.collides = false; v:add(anchor)
local IIN, IOUT = num("AM_IIN", 0.02), num("AM_IOUT", 0.05)
local A = CAP.amplifier { anchor = anchor, z = 0, R = 1.5, r = 0.2, turns = num("AM_TURNS", 2), pitch = 0.5, mu = num("AM_MU", 0.25),
  mass = num("AM_MASS", 0.001), w = num("AM_W", 1) * 2 * math.pi, Iin = IIN, Iout = IOUT }
local KS = num("AM_KS", 400)                                -- (the spring, kg cm^2/s^2 a radian: 4 N cm)
local CS = 2 * math.sqrt(KS * IIN)
local t, S = 0, { n = 0, lag = 0, lagMax = 0, tin = 0, tinMax = 0, tout = 0 }
local function want(tt) return AMP * 0.5 * (1 - math.cos(2 * math.pi * tt / T)) end
local function forces()
  local w = want(t)
  local wv = AMP * math.pi / T * math.sin(2 * math.pi * t / T)
  local ai, ao = A.inp.read(), A.out.read()
  local tin = KS * (w - ai) + CS * (wv - A.inp.body:getAngularVelocity().z)
  local vo = A.out.body:getAngularVelocity().z
  local rub = -LOAD * math.max(-1, math.min(1, vo / 0.05))     -- (rubbing, smoothed near rest)
  A.inp.body:applyTorque(btVector3(0, 0, tin)); A.out.body:applyTorque(btVector3(0, 0, rub))
  A.step(t)
  if t > 1 and math.abs(wv) > 0.5 * AMP * math.pi / T then   -- (while it moves)
    S.n = S.n + 1
    local l = (w - ao) * (wv > 0 and 1 or -1)
    S.lag = S.lag + l; S.lagMax = math.max(S.lagMax, math.abs(l))
    S.tin = S.tin + tin * (wv > 0 and 1 or -1); S.tinMax = math.max(S.tinMax, math.abs(tin))
    S.tout = S.tout + math.abs(rub)
  end
  S.w, S.ao = w, ao
end
local c0, fr = os.clock(), 0
v:preSim(function()
  for _ = 1, N - 1 do forces(); v:stepSimulation(STEP, 0, STEP); t = t + STEP end
  forces(); t = t + STEP
end)
v:postSim(function()
  fr = fr + 1
  if fr % 60 == 0 then
    local n = math.max(1, S.n)
    print(string.format("RESULT amplifier t %.0f: input %.3f output %.3f turns; lag %.2f deg mean, %.2f largest; torque in %.4f N cm mean, %.4f largest; out %.3f (gain %.1f); %.1f s for %.1f",
      t, S.w / 2 / math.pi, S.ao / 2 / math.pi, math.deg(S.lag / n), math.deg(S.lagMax), S.tin / n / 100, S.tinMax / 100, S.tout / n / 100, S.tout / S.tin, os.clock() - c0, t))
  end
end)
