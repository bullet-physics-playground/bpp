-- capstan-test.lua: does a band of beads on a turning drum obey the
-- capstan's law? A constant pull on its tail; its load end tied to an arm
-- held back by a spring, whose angle reads the pull.
-- CP_MU (0.25), CP_TURNS (2), CP_PULL (the tail's, in newtons, 0.05),
-- CP_W (the drum's turns a second, 1), CP_HZ (2400), CP_IT (100),
-- CP_LOOSE=1 (the beads free to stray sideways),
-- CP_R (1.5), CP_BEAD (0.2), CP_MASS (the band's, kg, 0.001)
local common = require "common"
local function num(k, d) return tonumber(os.getenv(k) or "") or d end
local CAP
for _, d in ipairs({ "../", "demo/WyomingWill/BabbagesHall/exhibits/DifferentialAnalyser/" }) do
  local f = io.open(d .. "lib/capstan.lua"); if f then f:close(); CAP = dofile(d .. "lib/capstan.lua"); break end
end
local MU, TURNS, PULL, W = num("CP_MU", 0.25), num("CP_TURNS", 2), num("CP_PULL", 0.05) * 100, num("CP_W", 1) * 2 * math.pi
local HZ, R, r = num("CP_HZ", 2400), num("CP_R", 1.5), num("CP_BEAD", 0.2)
local STEP, N = 1 / HZ, math.floor(HZ / 60 + 0.5)
common.setTiming(STEP, 0, STEP)
pcall(function() v:setSolverIterations(num("CP_IT", 100)) end)
v.gravity = btVector3(0, -981, 0)
local drum = CAP.drum(0, 4, R)
local band = CAP.band { z = -0.5 * TURNS * 0.5, dir = 1, R = R, r = r, turns = TURNS, pitch = 0.5, mu = MU, mass = num("CP_MASS", 0.001), a0 = math.pi / 2, loose = os.getenv("CP_LOOSE") }
-- the arm: a body turning about the drum's axis, beyond its end, the first bead pinned to it
local anchor = Cube(0.1, 0.1, 0.1, 0); anchor.pos = btVector3(0, -20, 0); anchor.collides = false; v:add(anchor)
local arm = Cube(0.5, 0.5, 0.5, 0.05); arm.pos = btVector3(0, 0, -4); arm.collides = false; v:add(arm)
arm.body:setActivationState(4); arm.body:setGravity(btVector3(0, 0, 0))
local I = 0.05                                             -- (kg cm^2)
arm.body:setMassProps(0.05, btVector3(I, I, I))
v:addConstraint((function()
  local j = btGeneric6DofSpring2Constraint(anchor.body, arm.body, btTransform(btQuaternion(0, 0, 0, 1), btVector3(0, 20, -4)), btTransform(btQuaternion(0, 0, 0, 1), btVector3(0, 0, 0)))
  j:setLinearLowerLimit(btVector3(0, 0, 0)); j:setLinearUpperLimit(btVector3(0, 0, 0))
  j:setAngularLowerLimit(btVector3(0, 0, 1)); j:setAngularUpperLimit(btVector3(0, 0, -1))
  return j
end)())
local b1 = band.beads[1]
v:addConstraint(btPoint2PointConstraint(arm.body, b1.body, b1.pos - arm.pos, btVector3(0, 0, 0)))
local WANT = PULL * math.exp(MU * band.wrap)
local K = WANT * band.RR / 0.15                            -- (the spring: 0.15 rad at the law's pull)
local C = 2 * math.sqrt(K * I)
local last, ang, t = 0, 0, 0
local function forces()
  local a = arm.body:getCenterOfMassTransform():getRotation()
  ang = 2 * math.atan2(a:z(), a:w()); ang = math.atan2(math.sin(ang), math.cos(ang))
  arm.body:applyTorque(btVector3(0, 0, -K * ang - C * arm.body:getAngularVelocity().z))
  local e = band.beads[band.n].body
  local p = e:getCenterOfMassPosition(); local d = math.sqrt(p.x * p.x + p.y * p.y)
  e:applyCentralForce(btVector3(-p.y / d * PULL, p.x / d * PULL, 0) * math.min(1, t / 0.2))
  CAP.turn(drum, 0, W, t)
end
local c0, fr, sum, ns, off = os.clock(), 0, 0, 0, 0
v:preSim(function()
  for _ = 1, N - 1 do forces(); v:stepSimulation(STEP, 0, STEP); t = t + STEP end
  forces(); t = t + STEP
end)
v:postSim(function()
  fr = fr + 1
  if fr > 90 then sum = sum + K * ang / band.RR; ns = ns + 1 end
  for _, b in ipairs(band.beads) do local p = b.body:getCenterOfMassPosition(); off = math.max(off, math.sqrt(p.x * p.x + p.y * p.y) - band.RR) end
  if fr % 60 == 0 then
    print(string.format("RESULT capstan mu %.2f turns %.2f beads %d: pull in %.3f N, out %.3f N now, %.3f mean; the law %.3f (gain %.1f, law %.1f); farthest off the drum %.3f cm; %.1f s for %.1f",
      MU, TURNS, band.n, PULL / 100, K * ang / band.RR / 100, ns > 0 and sum / ns / 100 or 0, WANT / 100, ns > 0 and sum / ns / PULL or 0, math.exp(MU * band.wrap), off, os.clock() - c0, t))
  end
end)
