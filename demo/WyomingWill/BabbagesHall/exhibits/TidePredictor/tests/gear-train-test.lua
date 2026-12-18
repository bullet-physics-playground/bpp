-- gear-train-test.lua: do meshing spur teeth hold a two-stage train's
-- ratio, and what do they cost? (exhibits/TidePredictor/FINDINGS.md)
--
-- One constituent's train of the tide predictor: the drive shaft's gear a
-- turns gear b on an intermediate shaft; gear c, on the same shaft, turns
-- gear d on the constituent's shaft: (a/b)(c/d) turns of d to one of the
-- drive. Default M2's, 21/32 x 53/36 (0.9661458, to 0.966137: FINDINGS;
-- no gear under 17 teeth, which with these teeth would need undercutting).
-- Each gear is a compound of convex hulls, as the Differential's (README,
-- "Gear contact"): a body inside its root circle and one hull a tooth,
-- involute flanks, 20 degrees' pressure angle, a little backlash. The drive
-- is turned by its hinge's motor; the output carries a load like a crank
-- pulled by the cord (TT_LOAD, its mean, swinging by half with the crank).
--
-- Prints every second: the drive's turns, the output's against (a/b)(c/d)
-- times them (the error, degrees of the output), and at the end the error's
-- steady part (the backlash, taken up by the load), its wobble, the
-- largest, and the computing time.
--
-- From the top folder:
--   build/release/bpp -f demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/tests/gear-train-test.lua -n 1200
-- TT_TEETH ("21,32,53,36"), TT_MODULE (cm, 0.1), TT_WIDTH (cm, 0.5),
-- TT_BACKLASH (cm, each tooth thinner by it, 0.02), TT_STAGES (1: the first
-- pair only), TT_MOTOR=0 (the drive free), TT_TURNS (the drive's
-- turns a second, 0.2: a day in 10 s), TT_LOAD (kg cm^2/s^2 at the output,
-- 60: a 30 g pen's pull on a 2 cm crank), TT_HZ (steps a second, 2400),
-- TT_IT (solver passes, 20), TT_FRICTION (0.1).
local common = require "common"
local function num(k, d) return tonumber(os.getenv(k) or "") or d end
local TEETH = {}
for t in (os.getenv("TT_TEETH") or "21,32,53,36"):gmatch("%d+") do TEETH[#TEETH + 1] = tonumber(t) end
local M = num("TT_MODULE", 0.1)
local W = num("TT_WIDTH", 0.5)
local BL = num("TT_BACKLASH", 0.02)
local TURNS = num("TT_TURNS", 0.2)
local LOAD = num("TT_LOAD", 60)
local SUB = num("TT_HZ", 2400)
local FR = num("TT_FRICTION", 0.1)
local STEP = 1 / SUB
local NSTEPS = math.floor(SUB / 60 + 0.5)
common.setTiming(STEP, 0, STEP)
pcall(function() v:setSolverIterations(num("TT_IT", 20)) end)
v.gravity = btVector3(0, -981, 0)
local ident = btQuaternion(0, 0, 0, 1)
local function qz(rad) return btQuaternion(btVector3(0, 0, 1), rad) end
local DENSITY = 0.8e-3                       -- kg/cm^3 (PLA at about 50% infill)
local ALPHA = math.rad(20)
local function inv(a) return math.tan(a) - a end

-- a gear's convex pieces, in its own frame (axis z, from z0 to z0 + W)
local function toothPoints(z, z0)
  local rp, rb = M * z / 2, M * z / 2 * math.cos(ALPHA)
  local ra, rf = rp + M, rp - 1.25 * M
  local psiP = (math.pi * M / 2 - BL) / (2 * rp)          -- (half the tooth's angle at the pitch circle)
  local pts = {}
  local function at(r)
    local psi
    if r <= rb then psi = psiP + inv(ALPHA) else psi = psiP + inv(ALPHA) - inv(math.acos(rb / r)) end
    for _, s in ipairs({ -1, 1 }) do
      for _, zz in ipairs({ z0, z0 + W }) do pts[#pts + 1] = btVector3(r * math.cos(s * psi), r * math.sin(s * psi), zz) end
    end
  end
  at(rf - 0.02)                                            -- (into the body a little: no gap at the root)
  local r0 = math.max(rb, rf)
  for k = 0, 8 do at(r0 + (ra - r0) * k / 8) end
  return pts
end
local function hullOf(pts)
  local h = btConvexHullShape()
  for _, p in ipairs(pts) do h:addPoint(p, false) end
  h:recalcLocalAabb(); h:setMargin(0.005)
  return h
end
-- (bpp's Lua binding holds at most about 50 children a compound, so a gear's
-- teeth go in compounds of 16, which go in the gear's)
local GROUP = 16
local function addGear(c, z, z0)                         -- (into compound c)
  local rf = M * z / 2 - 1.25 * M
  local disc = {}
  for k = 0, 31 do
    local a = 2 * math.pi * k / 32
    for _, zz in ipairs({ z0, z0 + W }) do disc[#disc + 1] = btVector3(rf * math.cos(a), rf * math.sin(a), zz) end
  end
  local g = btCompoundShape(true)
  g:addChildShape(btTransform(ident, btVector3(0, 0, 0)), hullOf(disc))
  local tooth = hullOf(toothPoints(z, z0))
  for i0 = 0, z - 1, GROUP do                              -- (a group filled before it is added: a
    local sub = btCompoundShape(true)                      --  compound takes its child's bounds as it is then)
    for i = i0, math.min(z - 1, i0 + GROUP - 1) do
      sub:addChildShape(btTransform(qz(2 * math.pi * i / z), btVector3(0, 0, 0)), tooth)
    end
    g:addChildShape(btTransform(ident, btVector3(0, 0, 0)), sub)
  end
  c:addChildShape(btTransform(ident, btVector3(0, 0, 0)), g)
  local m = DENSITY * math.pi * (M * z / 2) ^ 2 * W
  return m, m * (M * z / 2) ^ 2 / 2
end

-- shafts: drive (a), intermediate (b behind, c in front), output (d in front)
local a, b, c, d = TEETH[1], TEETH[2], TEETH[3], TEETH[4]
local RATIO = a / b * c / d
local Y0 = 30
local D1 = M * (a + b) / 2                               -- drive to intermediate
local D2 = M * (c + d) / 2                               -- intermediate to output
local P = { btVector3(0, Y0, 0), btVector3(D1, Y0, 0) }
P[3] = P[2] + btVector3(D2 * math.cos(math.rad(60)), D2 * math.sin(math.rad(60)), 0)     -- (up and over)
local anchor = Cube(0.01, 0.01, 0.01, 0)
anchor.collides = false
v:add(anchor)
local shafts = {}
local function shaft(i, gears, phase, col)
  local cpd = btCompoundShape(true)
  local mass, Iz, rmax = 0, 0, 0
  for _, g in ipairs(gears) do
    local m, I = addGear(cpd, g.z, g.z0)
    mass, Iz, rmax = mass + m, Iz + I, math.max(rmax, M * g.z / 2 + M)
  end
  local Ixy = mass * (3 * rmax ^ 2 + (2 * W) ^ 2) / 12
  local look = Cylinder(rmax, 2 * W, 0)
  look.col = col
  local tr = btTransform(qz(phase), P[i])
  local rb = btRigidBody(mass, btDefaultMotionState(tr), cpd, btVector3(Ixy, Ixy, Iz))
  look.body = rb
  v:add(look)
  look.trans = tr
  rb:setCenterOfMassTransform(tr)
  rb:setActivationState(4); rb:setDamping(0, 0.02); rb:setFriction(FR); rb:setRestitution(0)
  local h = btHingeConstraint(anchor.body, rb, btTransform(ident, P[i] - anchor.pos), btTransform(ident, btVector3(0, 0, 0)))
  v:addConstraint(h)
  shafts[i] = { body = rb, h = h, last = h:getHingeAngle(), turns = 0, phase = phase }    -- (turns from where it starts)
  return shafts[i]
end
-- (phases: along each line of centres, a tooth of the driver meets a gap of the driven)
local ang12 = 0                                          -- drive -> intermediate: along +x
local ang23 = math.rad(60)                               -- intermediate -> output
local phD = ang12                                        -- the drive: a tooth along +x
local phI = ang12 + math.pi + math.pi / b                -- b: a gap facing back along -x
-- c shares the intermediate's turn; its tooth at angle t (relative to the body) needs to face +60:
-- c's teeth sit at phI + k 2pi/c, so the output d's gap must face back at ang23 + pi
local cTooth = phI + math.floor((ang23 - phI) / (2 * math.pi / c) + 0.5) * 2 * math.pi / c
local phO = (ang23 + math.pi) + math.pi / d + (cTooth - ang23) * c / d * -1    -- (c's nearest tooth's offset, carried round d)
shaft(1, { { z = a, z0 = 0 } }, phD, "#c9a06a")
local Z2 = W + num("TT_GAP", 0.1)                                       -- (the second layer: clear of the first, whose
                                                         --  faces it would touch, and lock to by friction)
shaft(2, { { z = b, z0 = 0 }, { z = c, z0 = Z2 } }, phI, "#b8862b")
local STAGES = num("TT_STAGES", 2)                       -- (1: the first pair only, the intermediate its output)
if STAGES >= 2 then shaft(3, { { z = d, z0 = Z2 } }, phO, "#7a4a24") else RATIO = a / b; shafts[3] = shafts[2] end
pcall(function() anchor.pos = btVector3(0, 0, 0) end)

local W_DRIVE = 2 * math.pi * TURNS
local t = 0
local MOTOR = os.getenv("TT_MOTOR") ~= "0"
local function drive()
  if MOTOR then shafts[1].h:enableAngularMotor(true, W_DRIVE * math.min(1, t / 0.5), 50) end
  -- (the load: a crank pulled by the cord, against the output's turning)
  local th = shafts[3].turns * 2 * math.pi
  shafts[3].body:applyTorque(btVector3(0, 0, LOAD * (1 + 0.5 * math.sin(th))))
end
local function track(s)
  local x = s.h:getHingeAngle()
  local dx = x - s.last
  if dx > math.pi then dx = dx - 2 * math.pi elseif dx < -math.pi then dx = dx + 2 * math.pi end
  s.turns = s.turns + dx / (2 * math.pi); s.last = x
end
v:preSim(function()
  for k = 1, NSTEPS - 1 do drive(); v:stepSimulation(STEP, 0, STEP); t = t + STEP end
  drive(); t = t + STEP
end)
local frames, errs, clock0 = 0, {}, os.clock()
local sense = nil                                        -- (the output turns the drive's way: two meshes)
v:postSim(function()
  frames = frames + 1
  for i, s in ipairs(shafts) do if i < 3 or shafts[3] ~= shafts[2] then track(s) end end
  local dr, out = shafts[1].turns, shafts[3].turns
  if not sense and math.abs(dr) > 0.05 then sense = (out * dr >= 0) and 1 or -1 end     -- (one mesh turns it back, two forward)
  local e = sense and (sense * out - RATIO * dr) * 360 or 0
  if frames > 60 then errs[#errs + 1] = e end
  if frames % 60 == 0 then
    print(string.format("TRAIN t %4.1f  drive %7.4f turns  output %7.4f  ratio x drive %7.4f  error %6.2f deg", frames / 60, dr, out, RATIO * dr, e))
  end
  if frames % 600 == 0 then
    local n, m, worst = #errs, 0, 0
    for _, x in ipairs(errs) do m = m + x; worst = math.max(worst, math.abs(x)) end
    m = n > 0 and m / n or 0
    local sv = 0
    for _, x in ipairs(errs) do sv = sv + (x - m) ^ 2 end
    print(string.format("RESULT train %d/%d x %d/%d: error a steady %.2f deg, a wobble of %.3f RMS, largest %.2f (output degrees, after the first second); %.1f s of computing for %.1f s",
      a, b, c, d, m, n > 0 and math.sqrt(sv / n) or 0, worst, os.clock() - clock0, frames / 60))
  end
end)
