-- loop-test.lua: the Differential Analyser's loop, bare: two of Thomson's
-- integrators (exhibits/BallDisk: a disc, a ball, a cylinder), each
-- cylinder turning a torque amplifier's input (lib/capstan.lua), each
-- amplifier's output leading the OTHER integrator's ball along its disc
-- by a screw. One crossed: y'' = -y. Both discs are turned together, by x.
--
-- The balls should go as a cosine and a sine of x, for ever the same size.
-- Printed: where they are against the exact answer, the circle's radius
-- (its growth is the loop's error), and each amplifier's lag.
--
-- The screws are worked out (a stiff spring between the output's turning
-- and the carriage's place, its push given back to the output, and a
-- steady rubbing): the gears and shafts between are not here yet.
-- LP_HZ (2400), LP_IT (100), LP_DISC (the discs' turns a second, 0.25),
-- LP_LEAD (the screws', cm a turn, 1), LP_P0 (the first ball's start, cm,
-- 4), LP_DRUM (the drums' turns a second, 2), LP_RUB (a carriage's rubbing,
-- N, 0.2), LP_MU (the bands', 0.25), LP_TURNS (2), LP_DIRECT=1 (no
-- amplifiers: each cylinder turns the screw itself), LP_KC (the screw's
-- stiffness, kg/s^2, 30000), LP_LOG=file (x, y, y' each frame)
local common = require "common"
local function num(k, d) return tonumber(os.getenv(k) or "") or d end
local CAP
for _, d in ipairs({ "../", "demo/WyomingWill/BabbagesHall/exhibits/DifferentialAnalyser/" }) do
  local f = io.open(d .. "lib/capstan.lua"); if f then f:close(); CAP = dofile(d .. "lib/capstan.lua"); break end
end
local HZ, DIRECT = num("LP_HZ", 2400), os.getenv("LP_DIRECT")
local STEP, N = 1 / HZ, math.floor(HZ / 60 + 0.5)
common.setTiming(STEP, 0, STEP)
pcall(function() v:setSolverIterations(num("LP_IT", 100)) end)
assert(pcall(function() v:setSolverInfo("frictionDirections", 2); v:setSolverInfo("slipFriction", 0) end), "loop-test: rebuild bpp (frictionDirections)")
v.gravity = btVector3(0, -981, 0)
local LEAD = num("LP_LEAD", 1) / (2 * math.pi)                 -- (cm a radian)
local DISC, P0, RUB = num("LP_DISC", 0.25) * 2 * math.pi, num("LP_P0", 4), num("LP_RUB", 0.2) * 100
local ident, QUP = btQuaternion(0, 0, 0, 1), btQuaternion(btVector3(1, 0, 0), math.pi / 2)
local anchor = Cube(0.1, 0.1, 0.1, 0); anchor.pos = btVector3(0, -20, 0); anchor.collides = false; v:add(anchor)
local function V(x, y, z) return btVector3(x, y, z) end
-- (a joint to the world at p; lin and ang: 1 where it is free; q turns its frame)
local function hold(b, p, lin, ang, q, a, pa)
  q = q or ident
  local j = btGeneric6DofSpring2Constraint((a or anchor).body, b, btTransform(q, pa or (p - anchor.pos)), btTransform(q, V(0, 0, 0)))
  j:setLinearLowerLimit(lin); j:setLinearUpperLimit(lin * -1)
  j:setAngularLowerLimit(ang); j:setAngularUpperLimit(ang * -1)
  v:addConstraint(j)
end
local function add(shape, m, I, p, mu, col, draw)
  local b = btRigidBody(m, btDefaultMotionState(btTransform(ident, p)), shape, I)
  local o = draw; o.col = col; o.body = b; o.collides = mu ~= nil
  v:add(o)
  b:setCenterOfMassTransform(btTransform(ident, p)); b:setActivationState(4); b:setFriction(mu or 0)
  return b
end
-- Thomson's integrator (the sizes and weights of exhibits/BallDisk), its radius along z
local RB, AC = 1.27, 1.0
local function integrator(x0, p0)
  local g = { x0 = x0 }
  local s = btCompoundShape(true)
  s:addChildShape(btTransform(QUP, V(0, 0, 0)), btCylinderShapeZ(V(8, 8, 0.5)))
  g.disc = add(s, 0.23, V(3.7, 7.36, 3.7), V(x0, -0.5, 0), 1, "#d9cfb4", Cylinder(0.001, 0.001, 0))
  -- (drawn by its own object, laid flat: bpp draws a Cylinder along its z)
  g.face, g.mark = Cylinder(8, 1, 0), Cube(7.6, 0.04, 0.5, 0)
  g.face.col, g.mark.col = "#d9cfb4", "#7a3b2a"
  for _, o in ipairs({ g.face, g.mark }) do o.collides = false; v:add(o) end
  function g.follow()
    local T = g.disc:getCenterOfMassTransform()
    local p, q = g.disc:getCenterOfMassPosition(), T:getRotation()
    g.face.trans = btTransform(q * QUP, p)
    g.mark.trans = btTransform(q, p + T:getBasis():getColumn(0) * 4 + V(0, 0.5, 0))
  end
  hold(g.disc, V(x0, -0.5, 0), V(0, 0, 0), V(0, 0, 1), QUP)
  g.car = add(btBoxShape(V(0.5, 0.5, 0.5)), 0.04, V(0.05, 0.05, 0.05), V(x0, RB, p0), nil, "#b5a07a", Cube(0.5, 0.5, 0.5, 0.04))
  g.car:setGravity(V(0, 0, 0))
  hold(g.car, V(x0, RB, 0), V(0, 0, 1), V(0, 0, 0))
  local ib = 0.4 * 0.0666 * RB * RB
  g.ball = add(btSphereShape(RB), 0.0666, V(ib, ib, ib), V(x0, RB, p0), 0.4, "#c8ccd0", Sphere(RB, 0.0666))
  hold(g.ball, nil, V(0, 1, 0), V(1, 1, 1), nil, { body = g.car }, V(0, 0, 0))
  local cy = 2 * RB + AC
  g.cyl = add(btCylinderShapeZ(V(AC, AC, 8)), 0.12, V(2.56, 2.56, 0.12), V(x0, cy, 0), 1, "#a0692f", Cylinder(AC, 16, 0.12))
  hold(g.cyl, V(x0, cy, 0), V(0, 1, 0), V(0, 0, 1))
  return g
end
local function tracker(b, axis)                 -- (a body's turning about one axis, followed)
  local s = { acc = 0, last = 0 }
  return function()
    local q = b:getCenterOfMassTransform():getRotation()
    local a = 2 * math.atan2(q[axis](q), q:w()); local d = a - s.last
    s.acc = s.acc + math.atan2(math.sin(d), math.cos(d)); s.last = a
    return s.acc
  end
end
local START = { P0, 0 }
local U = {}
for i = 1, 2 do
  local g = integrator((i - 1.5) * 24, START[i])
  g.cylA, g.discA = tracker(g.cyl, "z"), tracker(g.disc, "y")
  if not DIRECT then
    g.amp = CAP.amplifier { anchor = anchor, z = 0, R = 1.5, r = 0.2, turns = num("LP_TURNS", 2), pitch = 0.5, mu = num("LP_MU", 0.25),
      mass = 0.001, w = num("LP_DRUM", 2) * 2 * math.pi, Iin = 0.02, Iout = 0.05, x = (i - 1.5) * 24, y = 25 }
  end
  U[i] = g
end
local KS, CS = 400, 2 * math.sqrt(400 * 0.02)                  -- (the coupling, cylinder to input)
local KC = num("LP_KC", 30000); local CC = 2 * math.sqrt(KC * 0.04) * 0.5   -- (the screw's stiffness, kg/s^2, and damping)
local SIGN = { 1, -1 }                                         -- (one of the two crossed)
local t, X, path = 0, 0, { 0, 0 }
local R = { lag = { 0, 0 }, tin = { 0, 0 }, slip = { 0, 0 }, out = { 0, 0 }, d = { 0, 0 }, n = { 0, 0 } }
local lastX = 0
local function step()
  local w = t < 0.3 and 0 or math.min(1, (t - 0.3) / 0.5) * DISC
  local out, outW, cyl = {}, {}, {}
  for i, g in ipairs(U) do
    g.disc:setAngularVelocity(V(0, w, 0))
    cyl[i] = g.cylA()
    if g.amp then
      local a = g.amp.inp.read(); out[i] = g.amp.out.read(); outW[i] = g.amp.out.body:getAngularVelocity().z
      local tq = KS * (cyl[i] - a) + CS * (g.cyl:getAngularVelocity().z - g.amp.inp.body:getAngularVelocity().z)
      g.amp.inp.body:applyTorque(V(0, 0, tq)); g.cyl:applyTorque(V(0, 0, -tq))
      R.tin[i] = math.max(R.tin[i], math.abs(tq))
      R.lag[i] = math.max(R.lag[i], math.abs(cyl[i] - out[i]))
      g.amp.step(t)
    else out[i] = cyl[i]; outW[i] = g.cyl:getAngularVelocity().z end
  end
  X = U[1].discA(); U[2].discA()
  for i, g in ipairs(U) do
    local o = 3 - i                                            -- (led by the other's output)
    local p, pv = g.car:getCenterOfMassPosition().z, g.car:getLinearVelocity().z
    local f = KC * (START[i] + SIGN[i] * LEAD * out[o] - p) + CC * (SIGN[i] * LEAD * outW[o] - pv)
    g.car:applyCentralForce(V(0, 0, f - RUB * math.max(-1, math.min(1, pv / 0.02))))
    local tq = -SIGN[i] * LEAD * f
    R.out[o] = math.max(R.out[o], math.abs(tq))
    -- (how far the ball is behind where the other cylinder puts it, the way it is going, as it moves)
    local cv = SIGN[i] * LEAD * U[o].cyl:getAngularVelocity().z
    if t > 1 and math.abs(cv) > 0.1 then
      local at = START[i] + SIGN[i] * LEAD * cyl[o]
      R.d[i] = R.d[i] + (at - g.ball:getCenterOfMassPosition().z) * (cv > 0 and 1 or -1); R.n[i] = R.n[i] + 1
    end
    local b = U[o].amp and U[o].amp.out.body or U[o].cyl
    b:applyTorque(V(0, 0, tq))
    path[i] = path[i] - g.ball:getCenterOfMassPosition().z * (X - lastX) / AC
    R.slip[i] = math.max(R.slip[i], math.abs(path[i] - cyl[i]))
  end
  lastX = X
end
local log = os.getenv("LP_LOG") and io.open(os.getenv("LP_LOG"), "w")
local c0, fr, worst = os.clock(), 0, 0
v:preSim(function()
  for _ = 1, N - 1 do step(); v:stepSimulation(STEP, 0, STEP); t = t + STEP end
  step(); t = t + STEP
end)
v:postSim(function()
  for _, g in ipairs(U) do g.follow() end
  fr = fr + 1
  local p1, p2 = U[1].ball:getCenterOfMassPosition().z, U[2].ball:getCenterOfMassPosition().z
  local a = X * LEAD / AC                                      -- (the equation's own x: a whole wave is 2 pi)
  local e1, e2 = P0 * math.cos(a), P0 * math.sin(a)
  worst = math.max(worst, math.abs(p1 - e1), math.abs(p2 - e2))
  if log then log:write(string.format("%.5f %.5f %.5f\n", a, p1, p2)); log:flush() end
  if fr % 60 == 0 then
    print(string.format("RESULT loop t %.0f: x %.3f waves; y %.3f (%.3f) y' %.3f (%.3f); radius %.4f of %.1f; largest error %.4f cm; lag %.1f %.1f deg; torque in %.3f %.3f, out %.3f %.3f N cm; slip %.4f %.4f rad; behind %.4f %.4f cm, so a wave should add %.3f; %.0f s",
      t, a / 2 / math.pi, p1, e1, p2, e2, math.sqrt(p1 * p1 + p2 * p2), P0, worst, math.deg(R.lag[1]), math.deg(R.lag[2]),
      R.tin[1] / 100, R.tin[2] / 100, R.out[1] / 100, R.out[2] / 100, R.slip[1], R.slip[2], R.d[1] / math.max(1, R.n[1]), R.d[2] / math.max(1, R.n[2]),
      4 * (R.d[1] / math.max(1, R.n[1]) + R.d[2] / math.max(1, R.n[2])), os.clock() - c0))
  end
end)
