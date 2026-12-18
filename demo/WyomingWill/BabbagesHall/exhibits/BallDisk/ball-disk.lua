--
-- Thomson's Ball-and-Disk Integrator -- Babbage's Hall
--
-- A disc turns: its turns are x. A steel ball rests on it, held in a cage
-- on a carriage that moves it along a radius: its distance from the
-- centre is y. A cylinder lies on the ball, along the same radius, and the
-- ball, rolled round by the disc, rolls the cylinder: it turns by the
-- integral of y dx (James Thomson, 1876; his brother William, Lord Kelvin,
-- built it into his harmonic analyser and his tide-predicting work, and
-- Vannevar Bush's Differential Analyser used its cousin, the wheel and
-- disc).
--
-- THREE WAYS (BD_WAY; in the hall, Tab steps through them)
--   multiply  (the default) the ball held still at y, the disc turned n
--             times: the cylinder reads y x n.
--   square    the ball led out 2 cm a turn, y = 2x: it reads x squared.
--   wave      the ball led along y = 5 sin(pi x / 2): it reads the area
--             under the wave, which comes back to 0 after a whole one.
--
-- KEYS
--   1 - 4     a problem (the slate says which)     Return  the last again
--   M         close up on the ball, the cylinder and its dial (again: back)
--   T         the tour (the four in turn)           H  the manual
--
-- PHYSICS: the disc, the ball and the cylinder are bodies, and only they
-- touch. The disc turns on its shaft (a joint free about it only), the
-- operator's hand turning it by its rim at the pace it chooses. The ball
-- is held in its cage across and along the radius (a joint free in every
-- turn and up and down), the carriage moved along its rails by the hand.
-- The cylinder turns on its shaft, whose ends ride up and down in slotted
-- posts, so its weight presses the ball onto the disc. The ball meets the
-- disc's face and the cylinder's side at a point; each contact grips in
-- two fixed directions (v:setSolverInfo("frictionDirections", 2), as the
-- planimeter's wheel: FINDINGS.md). Every reading is the cylinder's own
-- turning. The slate is the script's. 2400 steps a second, 40 solver
-- passes.
--
-- EVERY PART CAN BE PRINTED: parts/ball-disk.scad, README.md.
--
-- Units: centimetres, kilograms, seconds.
-- Headless: BD_WAY (multiply, square, wave), BD_TOUR=0, BD_PROB=n (a problem at the start),
-- BD_TURN (the disc's turns a second), BD_HZ, BD_ITER, BD_MU (the ball's friction), BD_LOG=1,
-- BD_FRICTION=slip (Bullet's friction along the slip, as on an older bpp: a test).
--
local common = require "common"
local function envnum(n, d) return tonumber(os.getenv(n) or "") or d end
local WAY = os.getenv("BD_WAY") or "multiply"
if WAY ~= "square" and WAY ~= "wave" then WAY = "multiply" end

-- ---------------------------------------------------------------------
-- this exhibit's folder; the parts file by its full path (OpenSCAD)
-- ---------------------------------------------------------------------
local DIR
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/BallDisk/" }) do
  local f = io.open(d .. "parts/ball-disk.scad", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "Thomson's integrator: can't find its folder")
local SCAD
do
  local path = DIR .. "parts/ball-disk.scad"
  if hallPath then path = hallPath(path) end
  if path:sub(1, 1) ~= "/" and not path:match("^%a:[/\\]") then
    local cwd
    local p = io.popen and io.popen("cd")
    if p then cwd = p:read("*l"); p:close() end
    if not cwd or cwd == "" or not (cwd:sub(1, 1) == "/" or cwd:match("^%a:")) then
      p = io.popen and io.popen("pwd")
      if p then cwd = p:read("*l"); p:close() end
    end
    path = (cwd or os.getenv("PWD") or ".") .. "/" .. path
  end
  SCAD = path
end
local SUM
do
  local f, sum = io.open(SCAD, "rb"), 0
  if f then
    local data = f:read("*a"); f:close()
    for i = 1, #data do sum = (sum * 31 + data:byte(i)) % 2147483647 end   -- (every byte)
    sum = (sum + #data) % 2147483647
  end
  SUM = sum
end
local function part(call)
  local m = OpenSCAD("// " .. SUM .. "\ninclude <" .. SCAD .. ">\nscale(0.1) " .. call .. ";\n", 0, false)
  m.collides = false
  return m
end
local function pic(name)
  local p = DIR .. "slate/" .. name .. ".png"
  if hallPath then p = hallPath(p) end
  return p
end
local B
do
  local path, f = DIR .. "lib/ball-disk.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  B = f()
end
local W = B.WAYS[WAY]

-- the sizes (cm), as in ball-disk.scad
local BASE_T, DISC_R, DISC_T, Y0 = 0.8, 8.0, 1.0, 4.0
local RB = 1.27                         -- the ball's radius (1 inch across)
local BALL_Y = Y0 + RB
local A = B.A                           -- the cylinder's radius
local CYL_L, CYL_Y = 16.0, Y0 + 2 * RB + A
local RAIL_ZC = -12.4                   -- the carriage's block, between its rails
local BX0, BX1, BZ0, BZ1 = -14, 14, -15, 10

-- ---------------------------------------------------------------------
-- sliders, timing, the pause at every start
-- ---------------------------------------------------------------------
v:addParam("turn", envnum("BD_TURN", 0.5), 0.1, 1.0, 0.05, "how fast the hand turns the disc, turns a second")
v:addParam("speed", 1, 0.05, 4, 0.05, "simulated seconds per real second")
local HZ = envnum("BD_HZ", 2400)
local STEP, NSTEPS, FRAME_DT = 1 / HZ, 40, 1 / 60
local function applyTiming()
  local speed = v:getParam("speed")
  NSTEPS = math.max(1, math.floor(HZ * speed / 60 + 0.5))
  FRAME_DT = speed / 60
  STEP = FRAME_DT / NSTEPS
  v.animationPeriod = 16
  common.setTiming(STEP, 0, STEP)
end
local HOLD_FRAMES = math.floor(envnum("HOLD_S", 0.5) * 60 + 0.5)
local holdArm, holdLeft, holdNow = false, 0, false
local function holdStart() holdArm, holdLeft = true, 0 end
local function holdPre()
  if holdLeft > 0 then holdLeft = holdLeft - 1; holdNow = true; v.timeStep = 0; return true end
  if holdNow then holdNow = false; applyTiming() end
  if holdArm then holdArm, holdLeft = false, HOLD_FRAMES end
  return false
end
applyTiming()
v.gravity = btVector3(0, -981, 0)
pcall(function() v:setSolverIterations(envnum("BD_ITER", 40)) end)
-- (two fixed friction directions on each contact, not one along its slip: FINDINGS.md)
local FIXED_FRICTION = os.getenv("BD_FRICTION") ~= "slip"
  and pcall(function() v:setSolverInfo("frictionDirections", 2); v:setSolverInfo("slipFriction", 0) end)
if not FIXED_FRICTION and os.getenv("BD_FRICTION") ~= "slip" then
  print("Thomson's integrator: this bpp can't give a contact fixed friction directions (v:setSolverInfo(\"frictionDirections\", 2));\n" ..
        "  the cylinder will read a little off. Rebuild bpp from this checkout.")
end

local ident = btQuaternion(0, 0, 0, 1)
-- the camera, and the slate square to its line of sight (the hall's standard for lettering:
-- HANDOFF.md section 6, step 8; tools/text-sizes.py measures)
-- (the slate stands beside the machine, on its right, and the camera comes in close, so the
-- machine is large in the view: William, 2026-12-14)
local CAM = { pos = { x = 10, y = 27, z = 35 }, look = { x = 9, y = 4, z = -3 } }
local SLK = 1.5                                      -- (the slate's lettering, all of it)
local SLW, SLH = 15 * SLK, 13.3 * SLK
local SLX, SLZ, SLY = 17 + SLW / 2, -3, 0.5
local SLTURN, SLLEAN
do
  local dx, dy, dz = CAM.pos.x - CAM.look.x, CAM.pos.y - CAM.look.y, CAM.pos.z - CAM.look.z
  SLTURN = math.deg(math.atan2(dx, dz))
  SLLEAN = math.deg(math.atan2(dy, math.sqrt(dx * dx + dz * dz)))
end

local TABLE
do
  local path, f = DIR .. "../../lib/exhibit-table.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  TABLE = f()
end
do
  local x0, x1, z0 = math.min(BX0, SLX - SLW / 2), math.max(BX1, SLX + SLW / 2), math.min(BZ0, SLZ - 3)
  TABLE.build(x1 - x0, BZ1 - z0, { x = (x0 + x1) / 2, z = (z0 + BZ1) / 2, floor = 300 })
end

-- ---------------------------------------------------------------------
-- the fixed parts
-- ---------------------------------------------------------------------
local O_ = {}                           -- the drawn parts, by name (for hover)
local function still(call, col, tr)
  local m = part(call)
  m.col = col
  v:add(m)
  m.trans = tr or btTransform(ident, btVector3(0, 0, 0))
  return m
end
O_.base = still("base()", "#8a6a44")
O_.pillar = still("pillar()", "#3b3f44")
O_.discIndex = still("discIndex()", "#3b3f44")
O_.rails = still("rails()", "#9a9da2")
O_.railPosts = still("union() { railPost(-1); railPost(1); }", "#3b3f44")
O_.scale = still("scaleBar()", "#e8e2cc")
O_.scaleMarks = still("scaleMarks()", "#1e1a14")
O_.posts = still("union() { cylPost(-1); cylPost(1); }", "#3b3f44")
O_.dialIndex = still("dialIndex()", "#3b3f44")
local anchor = Cube(0.01, 0.01, 0.01, 0); anchor.collides = false; v:add(anchor)
anchor.trans = btTransform(ident, btVector3(0, 0, 0))

-- ---------------------------------------------------------------------
-- the moving parts
-- ---------------------------------------------------------------------
local parts = {}
local qZtoY = btQuaternion(btVector3(1, 0, 0), math.pi / 2)    -- (a frame whose z is up: a joint free about its z)
local function body(o, b, name, collides)
  o.body = b
  o.collides = collides or false
  v:add(o)
  b:setActivationState(4)
  parts[#parts + 1] = { obj = o, body = b, name = name }
  return b
end
-- (a body's local point in the world, its full rotation)
local function world(b, px, py, pz)
  local q, c = b:getCenterOfMassTransform():getRotation(), b:getCenterOfMassPosition()
  local th = q:getAngle()
  if th < 1e-12 then return c.x + px, c.y + py, c.z + pz end
  local k = q:getAxis()
  local ct, st = math.cos(th), math.sin(th)
  local kx, ky, kz = k.y * pz - k.z * py, k.z * px - k.x * pz, k.x * py - k.y * px
  local kd = k.x * px + k.y * py + k.z * pz
  return c.x + px * ct + kx * st + k.x * kd * (1 - ct), c.y + py * ct + ky * st + k.y * kd * (1 - ct),
         c.z + pz * ct + kz * st + k.z * kd * (1 - ct)
end

-- the disc: PLA, 16 cm across and 1 cm thick, about 230 g with its hub and shaft; a cylinder
-- standing on its shaft (a Z one turned up, in a compound so the body's own frame stays level)
local M_DISC = 0.23
local disc
do
  local c = { x = 0, y = Y0 - DISC_T / 2, z = 0 }
  local shape = btCompoundShape(true)
  shape:addChildShape(btTransform(qZtoY, btVector3(0, 0, 0)), btCylinderShapeZ(btVector3(DISC_R, DISC_R, DISC_T / 2)))
  local I, Ix = M_DISC * DISC_R * DISC_R / 2, M_DISC * (DISC_R * DISC_R / 4 + DISC_T * DISC_T / 12)
  local tr = btTransform(ident, btVector3(c.x, c.y, c.z))
  local b = btRigidBody(M_DISC, btDefaultMotionState(tr), shape, btVector3(Ix, I, Ix))
  local o = part(string.format("translate([0, %g, 0]) disc()", -c.y * 10)); o.col = "#d9cfb4"
  body(o, b, "the disc: its turns are x; the hand turns it by its knurled rim, the index at the front reads it", true)
  b:setCenterOfMassTransform(tr); o.trans = tr
  b:setFriction(1.0)
  local marks = part(string.format("translate([0, %g, 0]) discMarks()", -c.y * 10)); marks.col = "#1e1a14"
  v:add(marks)
  -- (its shaft in its bearings: a joint free about the shaft only. Bullet's hinge, under the
  -- ball's weight off the centre, went unstable; this one doesn't: FINDINGS.md)
  local j = btGeneric6DofSpring2Constraint(anchor.body, b, btTransform(qZtoY, btVector3(c.x, c.y, c.z)), btTransform(qZtoY, btVector3(0, 0, 0)))
  j:setLinearLowerLimit(btVector3(0, 0, 0)); j:setLinearUpperLimit(btVector3(0, 0, 0))
  j:setAngularLowerLimit(btVector3(0, 0, 1)); j:setAngularUpperLimit(btVector3(0, 0, -1))
  v:addConstraint(j)
  pcall(function() v.showConstraints = false end)
  disc = { obj = o, body = b, marks = marks }
end

-- the carriage: block, arm and cage, 40 g of PLA, on its rails (moved by the hand: it has no
-- weight in the simulation, the rails carry it); its origin the ball's centre
local car
do
  local y0 = B.WAYS[WAY].problems[1].y(0)
  local tr = btTransform(ident, btVector3(y0, BALL_Y, 0))
  local b = btRigidBody(0.04, btDefaultMotionState(tr), btBoxShape(btVector3(1.8, 0.9, 1.6)), btVector3(0.05, 0.05, 0.05))
  local o = part("carriage()"); o.col = "#b5a07a"
  body(o, b, "the carriage: it slides on two rails and holds the ball in its cage at y from the disc's centre; the pointer reads y on the scale")
  b:setCenterOfMassTransform(tr); o.trans = tr
  b:setGravity(btVector3(0, 0, 0))
  car = { obj = o, body = b }
end

-- the ball: a 1 inch steel ball, 66.6 g; free in its cage to rise and fall and turn any way
local M_BALL = 0.0666
local ball
do
  local p = car.body:getCenterOfMassPosition()
  local tr = btTransform(ident, btVector3(p.x, BALL_Y, 0))
  local I = 0.4 * M_BALL * RB * RB
  local b = btRigidBody(M_BALL, btDefaultMotionState(tr), btSphereShape(RB), btVector3(I, I, I))
  local o = part("ball()"); o.col = "#c8ccd0"
  body(o, b, "the ball: a 1 inch steel ball. The disc rolls it round; it rolls the cylinder", true)
  b:setCenterOfMassTransform(tr); o.trans = tr
  b:setFriction(envnum("BD_MU", 0.4))                 -- (steel on PLA; the disc and cylinder 1: Bullet multiplies them)
  local j = btGeneric6DofSpring2Constraint(car.body, b, btTransform(ident, btVector3(0, 0, 0)), btTransform(ident, btVector3(0, 0, 0)))
  j:setLinearLowerLimit(btVector3(0, 1, 0)); j:setLinearUpperLimit(btVector3(0, -1, 0))   -- (up and down free)
  j:setAngularLowerLimit(btVector3(1, 1, 1)); j:setAngularUpperLimit(btVector3(-1, -1, -1)) -- (every turn free)
  v:addConstraint(j)
  ball = { obj = o, body = b }
end

-- the cylinder: a PLA sleeve 2 cm across on a 6 mm steel shaft, with its dial, 110 g; its
-- shaft's ends ride in the posts' slots, so it rests on the ball by its weight
local M_CYL = 0.12
local cyl
do
  local tr = btTransform(ident, btVector3(0, CYL_Y, 0))
  local b = btRigidBody(M_CYL, btDefaultMotionState(tr), btCylinderShapeX(btVector3(CYL_L / 2, A, A)),
    btVector3(M_CYL * A * A / 2 + 0.06, M_CYL * CYL_L * CYL_L / 12, M_CYL * CYL_L * CYL_L / 12))   -- (+ the dial's)
  local o = part("cylinder_()"); o.col = "#a0692f"
  body(o, b, "the cylinder, 1 cm in radius: it turns by the integral of y dx, one turn for each turn of the disc with the ball 1 cm out", true)
  b:setCenterOfMassTransform(tr); o.trans = tr
  b:setFriction(1.0)
  local j = btGeneric6DofSpring2Constraint(anchor.body, b, btTransform(ident, btVector3(0, CYL_Y, 0)), btTransform(ident, btVector3(0, 0, 0)))
  j:setLinearLowerLimit(btVector3(0, 1, 0)); j:setLinearUpperLimit(btVector3(0, -1, 0))     -- (up and down in the slots)
  j:setAngularLowerLimit(btVector3(1, 0, 0)); j:setAngularUpperLimit(btVector3(-1, 0, 0))   -- (about its shaft)
  v:addConstraint(j)
  local extras = {}
  for _, e in ipairs({ { "cylShaft()", "#9a9da2" }, { "cylStripe()", "#b02a1e" },
                       { "translate([108, 0, 0]) dial()", "#e8e2cc" }, { "translate([108, 0, 0]) dialMarks()", "#1e1a14" } }) do
    local m = part(e[1]); m.col = e[2]; v:add(m); extras[#extras + 1] = m
  end
  cyl = { obj = o, body = b, extras = extras }
  O_.dial = extras[3]
end

-- the hands: one turns the disc by its rim at the front, the other holds the carriage's knob
local fingerDisc = part("finger()"); fingerDisc.col = "#e0b896"; v:add(fingerDisc)
do   -- (at the rim's front right, 30 degrees round from the front, a little from above)
  local a = math.rad(30)
  local q = btQuaternion(btVector3(0, 1, 0), a) * btQuaternion(btVector3(1, 0, 0), math.rad(-20))
  local r = DISC_R + 0.75
  fingerDisc.trans = btTransform(q, btVector3(r * math.sin(a), Y0 - DISC_T / 2 + 0.3, r * math.cos(a)))
end
local fingerCar = part("finger()"); fingerCar.col = "#e0b896"; v:add(fingerCar)
local QFING = btQuaternion(btVector3(1, 0, 0), math.rad(-35))   -- (from the front, down onto the knob)
local FD = { y = math.sin(math.rad(35)), z = math.cos(math.rad(35)) }
local function placeDrawn()
  local c = car.body:getCenterOfMassPosition()
  fingerCar.trans = btTransform(QFING, btVector3(c.x, BALL_Y + 2.1 + 1.5 * FD.y, RAIL_ZC + 1.5 * FD.z))
  local ct = cyl.body:getCenterOfMassTransform()
  for _, m in ipairs(cyl.extras) do m.trans = ct end
  disc.marks.trans = disc.body:getCenterOfMassTransform()
end
placeDrawn()

-- ---------------------------------------------------------------------
-- the readings: the disc's turns, the cylinder's, every step
-- ---------------------------------------------------------------------
local function tracker(f)
  local t = { last = f(), acc = 0 }
  function t.step() local r = f(); local d = r - t.last; t.acc = t.acc + math.atan2(math.sin(d), math.cos(d)); t.last = r end
  return t
end
-- (the disc turned by th about +y takes its x to (cos th, 0, -sin th): counterclockwise from above
-- is positive; the cylinder turned by ph about +x takes its y to (0, cos ph, sin ph))
local discT = tracker(function() local x, _, z = world(disc.body, 1, 0, 0); local c = disc.body:getCenterOfMassPosition(); return math.atan2(-(z - c.z), x - c.x) end)
local cylT = tracker(function() local _, y, z = world(cyl.body, 0, 1, 0); local c = cyl.body:getCenterOfMassPosition(); return math.atan2(z - c.z, y - c.y) end)
-- (with the disc turning counterclockwise and the ball at +x, the disc's face under it goes -z, the
-- ball's top +z, and the cylinder's underside with it: the cylinder turns negatively about +x)
local function discTurns() return discT.acc / (2 * math.pi) end
local function cylTurns() return -cylT.acc / (2 * math.pi) end
local function ballY() return ball.body:getCenterOfMassPosition().x end
-- the integral along the path the ball actually took, step by step
local path = { sum = 0, lastX = 0 }
local function track()
  discT.step(); cylT.step()
  local x = discTurns()
  path.sum = path.sum + ballY() * (x - path.lastX)
  path.lastX = x
end

-- ---------------------------------------------------------------------
-- the slate: what is happening, then x, y, what the cylinder reads, and
-- what it should (lib/slate-sign.lua; make-slate.py)
-- ---------------------------------------------------------------------
local SLATE
do
  local SIGN = dofile(DIR .. "../../lib/slate-sign.lua")
  local K = SLK
  local s = SIGN.new { at = btVector3(SLX, SLY, SLZ), turn = SLTURN, lean = SLLEAN,
    w = SLW, h = SLH, pic = pic, lib = DIR .. "../../lib/" }
  s.say = s.tile(9.9 * K, 1.86 * K, 0, SLH - 0.3 - 1.2 * K, "say-" .. WAY .. "-ready")
  s.hold(s.say)
  local GH = 2.0 * K
  local GW, GN, D = GH * 100 / 130, GH * 50 / 130, 2.35 * K
  s.rows = {}
  for i, key in ipairs({ "x", "y", "reads", "should" }) do
    local y = SLH - 0.3 - 2.4 * K - 0.3 * K - D * (i - 0.5)
    s.tile(5.6 * K, 1.4 * K, -SLW / 2 + 0.4 + 2.8 * K, y, "label-" .. key)
    s.rows[key] = s.glyphs(6, SLW / 2 - 0.4 - 6 * (GW + 0.03) + (GW - GN), y, GW, GN, GH)
  end
  SLATE = s
end
local S = { prob = nil, startX = 0, startC = 0, result = nil, last = 1 }
local function fmt(x)
  local t = string.format("%.2f", x)
  if t == "-0.00" then t = "0.00" end
  return string.format("%6s", t)
end
local function slateNumbers()
  local x = discTurns() - S.startX
  SLATE.number(SLATE.rows.y, fmt(ballY()))
  if S.prob then
    SLATE.number(SLATE.rows.x, fmt(x))
    SLATE.number(SLATE.rows.reads, fmt(cylTurns() - S.startC))
    SLATE.number(SLATE.rows.should, fmt(B.integral(S.prob, math.max(0, math.min(S.prob.n, x)), 60)))
  else
    SLATE.number(SLATE.rows.x, ""); SLATE.number(SLATE.rows.reads, ""); SLATE.number(SLATE.rows.should, "")
  end
end
local function sayIt(s) SLATE.show(SLATE.say, "say-" .. s) end

-- ---------------------------------------------------------------------
-- the hand's jobs: set the ball, read, turn the disc leading the ball, read
-- ---------------------------------------------------------------------
local LOG = os.getenv("BD_LOG")
local ACC_CAR = 8                       -- (cm/s^2: the carriage speeds up and slows down)
local ACC_DISC = 1.0                    -- (turns/s^2: the disc)
local queue, job = {}, nil
local carTarget, carVel = car.body:getCenterOfMassPosition().x, 0
local discW = 0                         -- (the disc's speed, rad/s, as the hand turns it)
local function idle() return job == nil and #queue == 0 end
-- (the hand holds the carriage firmly: it is put where the hand has it each step, moving at the
-- hand's speed; steered by its speed alone, the ball's pull left it 0.15 mm behind)
local function steer()
  car.body:setCenterOfMassTransform(btTransform(ident, btVector3(carTarget, BALL_Y, 0)))
  car.body:setLinearVelocity(btVector3(carVel, 0, 0))
  car.body:setAngularVelocity(btVector3(0, 0, 0))
  disc.body:setAngularVelocity(btVector3(0, discW, 0))
end
local function stepJob(dt)
  if not job then
    if #queue == 0 then carVel = 0; discW = 0; return end
    job = { q = table.remove(queue, 1), t = 0 }
    if job.q.say then sayIt(job.q.say) end
  end
  local q = job.q
  job.t = job.t + dt
  if q.wait then
    carVel, discW = 0, 0
    if job.t >= q.wait then job = nil end
  elseif q.set then
    -- the ball to y, the disc still, slowing to a stop there
    if not job.from then job.from = carTarget; job.len = 0; job.spd = 0 end
    local d = q.set - job.from
    local total, left = math.abs(d), math.abs(d) - job.len
    local vmax = math.min(3, math.sqrt(2 * ACC_CAR * math.max(0, left)) + 0.02)
    job.spd = math.min(vmax, job.spd + ACC_CAR * dt)
    job.len = math.min(total, job.len + job.spd * dt)
    local sg = d >= 0 and 1 or -1
    carTarget = job.from + sg * job.len
    if job.len < total then carVel = sg * job.spd else carVel = 0; job = nil end
  elseif q.start then
    S.prob, S.startX, S.startC = q.start, discTurns(), cylTurns()
    path.sum, path.lastX = 0, discTurns()
    job = nil
  elseif q.turn then
    -- the disc n turns, speeding up and slowing to a stop; the ball led along y(x) as it goes
    local p = q.turn
    local x = discTurns() - S.startX
    local left = p.n - x
    local wmax = v:getParam("turn")
    local w = math.min(wmax, math.sqrt(2 * ACC_DISC * math.max(0, left)) + 0.005)
    local now = discW / (2 * math.pi)
    now = math.min(w, now + ACC_DISC * dt)
    if left <= 0.0005 then now = 0 end
    discW = now * 2 * math.pi
    local xs = math.max(0, math.min(p.n, x))
    carTarget = math.max(-B.Y_MAX, math.min(B.Y_MAX, p.y(xs)))
    carVel = p.dy(xs) * now
    if left <= 0.0005 then carVel = 0; job = nil end
  elseif q.finish then
    local p = q.finish
    local reads = cylTurns() - S.startC
    local x = discTurns() - S.startX
    local should = B.integral(p, x, 400)
    local off, offPath = reads - p.exact, reads - path.sum
    -- (right: within two of the dial's hundred marks of the integral along the path the ball
    -- actually took, the machine's own error; and within five of the exact answer, the hand's too)
    local ok = math.abs(offPath) < 0.02 and math.abs(off) < 0.05
    print(string.format("  %s: the disc turned %.4f; the cylinder reads %.4f, should %.4f (exactly %.4f at %g turns); " ..
      "the ball's path %.4f; off the path %.4f, off the answer %.4f (%s)", p.label, x, reads, should, p.exact, p.n, path.sum, offPath, off, ok and "right" or "WRONG"))
    S.result = ok
    sayIt(ok and "right" or "wrong")
    job = nil
  elseif q.call then
    q.call(); job = nil
  else
    job = nil
  end
end
local function queueProblem(i)
  local p = W.problems[i]
  if not p then return end
  S.last = i
  queue[#queue + 1] = { say = "moving", set = p.y(0) }
  queue[#queue + 1] = { wait = 0.4 }
  queue[#queue + 1] = { start = p }
  queue[#queue + 1] = { say = WAY .. "-" .. i, turn = p }
  queue[#queue + 1] = { wait = 0.5 }
  queue[#queue + 1] = { finish = p }
end

-- ---------------------------------------------------------------------
-- what you hear (../../lib/sounds.lua), from the physics: the steel ball
-- rolling, softly: recorded by William, a marble rolling on metal (the
-- real ones were brass and steel), smoothed (make-sounds.py). It need only
-- say that something is moving smoothly. Its speed is the ball's own
-- turning (its angular speed times its radius, as the disc and the
-- cylinder roll it); while it rolls, a piece of 0.5 s about every 0.32 s,
-- unevenly (no beat), never the same twice running, as loud as it goes.
-- Still, it is silent. BD_SNDCAL=1 prints each.
-- ---------------------------------------------------------------------
local snd = dofile(DIR .. "../../lib/sounds.lua").new(v, { lib = DIR .. "../../", own = DIR, maxPerFrame = 2 })
local ROLLS = 16                        -- (as make-sounds.py cuts them)
for i = 1, ROLLS do snd:load("roll" .. i, string.format("own:sounds/roll-%02d.wav", i)) end
local SND_CAL = os.getenv("BD_SNDCAL") == "1"
local ROLL_MIN, ROLL_LOUD = 0.5, 18     -- cm/s: rolling, heard; rolling this fast, its loudest
local EVERY = { 0.32, 0.27, 0.37, 0.30, 0.35, 0.28, 0.34, 0.31, 0.36, 0.29 }   -- s between pieces (uneven)
local soundT, nextGrain, rollK, rollPrev = 0, 0, 0, 0
local function listen()
  local sp = ball.body:getAngularVelocity():length() * RB
  if sp < ROLL_MIN or soundT < nextGrain then return end
  rollK = rollK + 1
  nextGrain = soundT + EVERY[rollK % #EVERY + 1]
  local i = (rollK * 7) % ROLLS + 1     -- (round in a mixed order)
  if i == rollPrev then i = i % ROLLS + 1 end
  rollPrev = i
  if SND_CAL then print(string.format("CAL %.3f the ball rolls at %.2f cm/s: piece %d", soundT, sp, i)) end
  snd:play("roll" .. i, 0.04 + 0.11 * math.min(1, sp / ROLL_LOUD))      -- (soft: as the linkages')
end

-- ---------------------------------------------------------------------
-- the tour: every problem in turn
-- ---------------------------------------------------------------------
local touring, fails = nil, 0
local function tourStart()
  touring, fails = 1, 0
  print(string.format("\nTHOMSON'S INTEGRATOR (%s) -- the tour: %d problems%s", W.title, #W.problems,
    FIXED_FRICTION and "" or " (this bpp: friction along the slip)"))
end
local function tourNext()
  if not touring or not idle() then return end
  if touring > 1 and S.result ~= true then fails = fails + 1 end
  if touring > #W.problems then
    touring = nil
    print("RESULT ball-disk " .. WAY .. " tour: " .. (fails == 0 and "PASS" or "FAIL")
          .. string.format("  (%d problems, %d wrong; frame %d)", #W.problems, fails, S.frame or 0))
    print("  its sounds: " .. snd:report())
    return
  end
  local i = touring
  touring = touring + 1
  S.result = nil
  queue[#queue + 1] = { wait = i == 1 and 0.3 or 1.5 }
  queueProblem(i)
end

-- ---------------------------------------------------------------------
-- stepping; resting when idle
-- ---------------------------------------------------------------------
local REST_ON = os.getenv("BD_REST") ~= "0"
local restFor, resting = 0, false
local function moving()
  for _, p in ipairs(parts) do
    if p.body:getLinearVelocity():length() > 0.02 or p.body:getAngularVelocity():length() > 0.02 then return true end
  end
  return false
end
local function restPre()
  if not resting then return false end
  if not idle() or touring then resting, restFor = false, 0; applyTiming(); return false end
  v.timeStep = 0
  return true
end
local function restPost()
  if resting then return end
  if not idle() or touring or moving() then restFor = 0; return end
  restFor = restFor + FRAME_DT
  if REST_ON and restFor >= 0.5 then resting = true; v.timeStep = 0 end
end
local started = false
v:preSim(function(N)
  if holdPre() then return end
  if restPre() then return end
  for k = 1, NSTEPS do
    if started then stepJob(STEP) end
    steer()
    if k < NSTEPS then v:stepSimulation(STEP, 0, STEP); track() end
  end
  soundT = soundT + FRAME_DT; snd.t = soundT; snd:frame()
  listen()
end)
v:postSim(function(N)
  SLATE.tick()
  S.frame = N
  if not holdNow and not resting then track() end   -- (after bpp's own step, the frame's last)
  placeDrawn()
  slateNumbers()
  if holdNow then return end
  if not started then
    started = true
    local p = tonumber(os.getenv("BD_PROB") or "")
    if p then queueProblem(p) end
    if (os.getenv("BD_TOUR") or "1") ~= "0" then tourStart() end
  end
  if LOG and job and job.q.turn and N % 30 == 0 then
    local c = cyl.body:getCenterOfMassPosition()
    print(string.format("  (x %.3f, y %.3f; reads %.4f, the path %.4f; the cylinder's axis at %.4f)",
      discTurns() - S.startX, ballY(), cylTurns() - S.startC, path.sum, c.y))
  end
  tourNext()
  restPost()
end)

-- ---------------------------------------------------------------------
-- keys, help, hover
-- ---------------------------------------------------------------------
for i = 1, #W.problems do
  v:addShortcut(tostring(i), function() touring = nil; if idle() then queueProblem(i) end end)
end
local function again() touring = nil; if idle() then queueProblem(S.last) end end
v:addShortcut("Return", again)
v:addShortcut("Enter", again)
v:addShortcut("T", function() if idle() then tourStart() end end)
if not hallPath then
  local MANUAL = dofile(DIR .. "../../lib/open-manual.lua")
  for _, k in ipairs({ "H", "F1" }) do v:addShortcut(k, function() MANUAL.open(DIR, "the integrator's manual") end) end
end
-- M: close up on the ball, the cylinder and its dial, from the front and to the right (more than
-- 21 cm off, with a narrow view: nearer, in the hall, the near clipping plane cuts into the table)
local close, camBack = false, nil
local FOV, CLOSE_FOV = math.pi / 4, 0.42
local function closeOff(putBack)
  if not close then return end
  close = false
  local cam = v.cam
  pcall(function() cam:setFieldOfView(FOV) end)
  cam:setUpVector(btVector3(0, 1, 0), true)
  if putBack and camBack then cam.pos = camBack.pos; cam.look = camBack.look end
  camBack = nil
end
v:addShortcut("M", function()
  local cam = v.cam
  if close then closeOff(true); return end
  camBack = { pos = cam.pos, look = cam.look }
  close = true
  pcall(function() cam:setFieldOfView(CLOSE_FOV) end)
  cam:setUpVector(btVector3(0, 1, 0), true)
  cam.pos = btVector3(22, BALL_Y + 20, 36)
  cam.look = btVector3(3.5, BALL_Y + 1.2, 0)
end)
pcall(function() v:onLeave(function() closeOff(false) end) end)
v:onParamChanged(function(N, name, value) if name == "speed" then applyTiming() end end)
pcall(function()
  local lines = {
    "THOMSON'S BALL-AND-DISK INTEGRATOR (1876): " .. W.title,
    "KEYS: 1-" .. #W.problems .. " a problem; Return the last again; M close up on the ball and the cylinder's dial;",
    "T the tour; H the manual. In the hall, Tab: multiplying, squares, a wave.",
    "",
    "The disc's turns are x; the ball's distance from its centre is y. The disc rolls the",
    "ball, and the ball rolls the cylinder: the disc's face under the ball goes 2 pi y a",
    "turn, and the cylinder, 1 cm in radius, turns y times. Over many turns, with y moving,",
    "it adds them all up: it turns by the integral of y dx.",
    "",
  }
  for i, p in ipairs(W.problems) do lines[#lines + 1] = string.format("  %d  %s: should read %.2f", i, p.label, p.exact) end
  for _, l in ipairs({ "",
    "The disc, the ball and the cylinder are bodies, and turn each other by friction alone;",
    "the hand turns the disc and moves the carriage. Every reading is the cylinder's own",
    "turning. The slate is the script's." }) do lines[#lines + 1] = l end
  v:setHelpText(table.concat(lines, "\n"))
end)
if v.onHover then
  local KEY = {}
  if objectKey then
    KEY[objectKey(O_.base)] = "the base"
    KEY[objectKey(O_.pillar)] = "the disc's pillar: its shaft turns in two ball bearings"
    KEY[objectKey(O_.discIndex)] = "the disc's index: the disc's marks are hundredths of a turn"
    KEY[objectKey(O_.rails)] = "the carriage's rails: two 8 mm steel rods"
    KEY[objectKey(O_.scale)] = "the scale: the ball's distance from the disc's centre, y, in cm"
    KEY[objectKey(O_.posts)] = "the cylinder's posts: its shaft rides up and down in their slots, so its weight rests on the ball"
    KEY[objectKey(O_.dial)] = "the cylinder's dial: a hundred marks a turn"
    KEY[objectKey(fingerDisc)] = "the operator's hand (the script's): it turns the disc by its rim"
    KEY[objectKey(fingerCar)] = "the operator's other hand (the script's): it moves the carriage, and so the ball"
    for _, p in ipairs(parts) do KEY[objectKey(p.obj)] = p.name end
    KEY[objectKey(SLATE.board)] = "the slate (the script's): the disc's turns x, the ball's y, what the cylinder reads, and what it should"
  end
  v:onHover(function(N, obj) local k = objectKey and objectKey(obj); return k and KEY[k] end)
end

common.setCamera(btVector3(CAM.pos.x, CAM.pos.y, CAM.pos.z), btVector3(CAM.look.x, CAM.look.y, CAM.look.z))
holdStart()
