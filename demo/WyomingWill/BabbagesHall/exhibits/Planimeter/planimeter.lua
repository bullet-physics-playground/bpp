--
-- Amsler's Polar Planimeter -- Babbage's Hall
--
-- Trace round a figure, and a wheel rolling and slipping on the paper reads
-- its area (Jakob Amsler, 1854; made in his Schaffhausen workshop, over
-- 50,000 of them by 1912).
--
-- TWO WAYS (PL_WAY; in the hall, Tab steps through them)
--   outside   (the default) the pole outside the figures: four figures of
--             100 cm^2 each, a square, a circle, a triangle and a trefoil;
--             led once round any of them, the wheel turns once.
--   inside    the pole inside: a circle of 28 cm round it, and the zero
--             circle. Both arms go once round the pole too, and the zero
--             circle's area, 628.3 cm^2, is added to what the wheel reads;
--             led round the zero circle itself, the wheel only slides.
--
-- KEYS
--   1 - 4     the hand leads the tracer round that figure (inside: 1, 2)
--   Return    round the last figure again          T  the tour
--   M         close up on the wheel and the tracer point (again: back)
--   H         the manual (MANUAL.pdf)
--
-- PHYSICS: the pole arm, the tracer arm with its carriage, and the wheel
-- are bodies. The pole arm turns on a hinge in the pole; the tracer arm
-- hangs on a ball joint at the elbow and on the operator's hand at the
-- tracer, so it may roll about the line between them, and its carriage's
-- weight presses the wheel onto the paper. The wheel turns on an axle
-- parallel to the tracer arm (a joint free about that axle only). Its rim
-- meets the paper (a plane) at one point, a sphere of the rim's radius;
-- the paper grips it across the axle, with friction from the load on it
-- (PLA on paper), and lets it slide along the axle (FINDINGS.md: Bullet's
-- friction, which shares one direction between the slide and the roll,
-- flings a light wheel round; v:setSolverInfo("frictionDirections", 2)
-- and ("slipFriction", 0) give each contact two fixed directions). The
-- hand, a body moved at the tracing speed, leads the tracer point round
-- the outline, slowing to a stop at corners. Every reading is the wheel's
-- own turning against its arm. The slate is the script's. 2400 steps a
-- second, 40 solver passes.
--
-- EVERY PART CAN BE PRINTED: parts/planimeter.scad, README.md.
--
-- Units: centimetres, kilograms, seconds.
-- Headless: PL_WAY (outside, inside), PL_TOUR=0, PL_FIG=square (a figure to trace at the start),
-- PL_HAND (the hand's speed, cm/s), PL_HZ, PL_ITER, PL_MU (the rim's friction), PL_LOG=1,
-- PL_FRICTION=slip (Bullet's friction along the slip, as on an older bpp: a test).
--
local common = require "common"
local function envnum(n, d) return tonumber(os.getenv(n) or "") or d end
local WAY = os.getenv("PL_WAY") or "outside"
if WAY ~= "inside" then WAY = "outside" end

-- ---------------------------------------------------------------------
-- this exhibit's folder; the parts file by its full path (OpenSCAD)
-- ---------------------------------------------------------------------
local DIR
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/Planimeter/" }) do
  local f = io.open(d .. "parts/planimeter.scad", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "Amsler's planimeter: can't find its folder")
local SCAD
do
  local path = DIR .. "parts/planimeter.scad"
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
    for i = 1, #data do sum = (sum * 31 + data:byte(i)) % 2147483647 end   -- (every byte: one in seven can miss an edit that keeps the length)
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
local P
do
  local path, f = DIR .. "lib/planimeter.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  P = f()
end

-- the sizes (cm), as in planimeter.scad
local Y0 = 0.6                          -- the paper's top
local H = Y0 + 1.5                      -- the tracer arm's line: the elbow's ball and the tracer's pivot
local HP = H + 0.8                      -- the pole arm
local W = P.WAYS[WAY]
local O = W.pole
local BOARD = WAY == "inside" and { x0 = -33, x1 = 33, z0 = -33, z1 = 33 } or { x0 = -26, x1 = 24, z0 = -32, z1 = 32 }
local CS = -1                           -- (the carriage and wheel beside the arm on its near side, -n: either side reads the same)

-- ---------------------------------------------------------------------
-- sliders, timing, the pause at every start
-- ---------------------------------------------------------------------
v:addParam("hand", envnum("PL_HAND", 4), 1, 8, 0.5, "how fast the hand leads the tracer, cm a second")
v:addParam("speed", 1, 0.05, 4, 0.05, "simulated seconds per real second")
local HZ = envnum("PL_HZ", 2400)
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
pcall(function() v:setSolverIterations(envnum("PL_ITER", 40)) end)
-- (two fixed friction directions on each contact, not one along its slip: FINDINGS.md, section 3)
-- (PL_FRICTION=slip, a test: Bullet's own way, as on a bpp without these settings)
local FIXED_FRICTION = os.getenv("PL_FRICTION") ~= "slip"
  and pcall(function() v:setSolverInfo("frictionDirections", 2); v:setSolverInfo("slipFriction", 0) end)
if not FIXED_FRICTION and os.getenv("PL_FRICTION") ~= "slip" then
  print("Amsler's planimeter: this bpp can't give a contact fixed friction directions (v:setSolverInfo(\"frictionDirections\", 2));\n" ..
        "  the wheel will read a percent or two low. Rebuild bpp from this checkout.")
end

local ident = btQuaternion(0, 0, 0, 1)
local function yaw(dx, dz) return btQuaternion(btVector3(0, 1, 0), math.atan2(-dz, dx)) end
-- the slate: on an easel beside the drawing board, on the right, leaning back to face the camera,
-- sized to the hall's standard for lettering (HANDOFF.md, section 6: tools/text-sizes.py measures)
local SLK = WAY == "inside" and 1.14 or 1.06         -- (the slate's size, all of it: the camera stands further back inside)
local SLW, SLH = 46 * SLK, 35 * SLK                 -- its chalk board, inside the frame
-- (the camera: centred between the drawing board and the slate beside it)
local CAMX = (BOARD.x0 + BOARD.x1 + 6 + SLW) / 2
local CAM = WAY == "inside" and { pos = { x = CAMX, y = 88, z = 74 }, look = { x = CAMX, y = 0, z = 0 } }
  or { pos = { x = CAMX, y = 80, z = 70 }, look = { x = CAMX, y = 0, z = 0 } }
local SLB = 6                                       -- its bottom edge, above the table
local SLX, SLZ0 = BOARD.x1 + 6 + SLW / 2, BOARD.z1 - 8      -- under its bottom edge's middle (near the front: in view)
local SLYAW, SLLEAN
do
  -- (square to the camera's line of sight, its face's normal back along it: then every row of it
  -- stands at the same depth in the view, and comes out the same size)
  local dx, dy, dz = CAM.pos.x - CAM.look.x, CAM.pos.y - CAM.look.y, CAM.pos.z - CAM.look.z
  SLYAW = math.atan2(dx, dz)
  SLLEAN = math.atan2(dy, math.sqrt(dx * dx + dz * dz))
end

local TABLE
do
  local path, f = DIR .. "../../lib/exhibit-table.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  TABLE = f()
end
do
  local x1 = SLX + SLW / 2 + 4
  TABLE.build(x1 - BOARD.x0, BOARD.z1 - BOARD.z0, { x = (BOARD.x0 + x1) / 2, z = (BOARD.z0 + BOARD.z1) / 2, floor = 300 })
end

-- ---------------------------------------------------------------------
-- the board, its paper, the figures, the pole
-- ---------------------------------------------------------------------
local O_ = {}                           -- the drawn parts, by name (for hover)
local function still(call, col, tr)
  local m = part(call)
  m.col = col
  v:add(m)
  m.trans = tr or btTransform(ident, btVector3(0, 0, 0))
  return m
end
local bargs = string.format("%g, %g, %g, %g", BOARD.x0 * 10, BOARD.x1 * 10, BOARD.z0 * 10, BOARD.z1 * 10)
O_.board = still("board(" .. bargs .. ")", "#8a6a44")
O_.paper = still("paper(" .. bargs .. ")", "#f6f3e8")
local QSLATE = btQuaternion(btVector3(0, 1, 0), SLYAW)
local sargs = string.format("%g, %g, %g, %g", SLW * 10, SLH * 10, math.deg(SLLEAN), SLB * 10)
O_.slate = still("slateBoard(" .. sargs .. ")", "#22282a", btTransform(QSLATE, btVector3(SLX, 0, SLZ0)))
O_.slateFrame = still("slateFrame(" .. sargs .. ")", "#6b4423", btTransform(QSLATE, btVector3(SLX, 0, SLZ0)))
-- (what the wheel meets: a plane at the paper's top, drawn by the paper, not by itself; a box
-- would do, but Bullet's sphere-on-box contact pushes a hair off the sphere's centre, and turns
-- a free wheel by itself: FINDINGS.md)
local floorPlane = Plane(0, 1, 0, Y0, 10)
floorPlane.collides = true
pcall(function() floorPlane.transparency = 1 end)
v:add(floorPlane)
floorPlane.body:setFriction(1.0)
local anchor = Cube(0.01, 0.01, 0.01, 0); anchor.collides = false; v:add(anchor)
anchor.trans = btTransform(ident, btVector3(0, 0, 0))

local FIGS = {}
for _, name in ipairs(W.names) do FIGS[#FIGS + 1] = P.figure(WAY, name, 0.1) end
local QUP = btQuaternion(btVector3(1, 0, 0), math.rad(-90))     -- (a tile lying face up, its top away from you)
local function tile(w, h, x, y, z, picture, q)
  local c = Cube(w, h, 0.0005, 0)   -- (a sheet: a thicker tile's top edge, lit, showed as dashes along each row)
  c.collides = false
  c.tex = pic(picture)
  v:add(c)
  c.trans = btTransform(q or ident, btVector3(x, y, z))
  return c
end
for _, f in ipairs(FIGS) do
  -- (its outline, every 1 mm, from the same points the hand follows)
  local pts, pf = {}, P.figure(WAY, f.name, 0.1).pts
  for i, p in ipairs(pf) do pts[#pts + 1] = string.format("[%.2f,%.2f]", p.x * 10, p.z * 10) end
  f.obj = still("outline([" .. table.concat(pts, ",") .. "])", f.name == "zero" and "#aa281e" or "#1e1a14")
  -- the start, an arrow pointing the way round
  local w0 = P.way(f)
  local s, d = w0.at(0)
  local q = btQuaternion(btVector3(0, 1, 0), math.atan2(-d.z, d.x))
  f.arrow = still("arrow()", "#aa281e", btTransform(q, btVector3(s.x, 0, s.z)))
  -- its label, outside it, away from the pole
  -- its label, on the paper to its right (inside: the circles' labels in front of the pole)
  if WAY == "outside" then
    local right = ({ square = 5, circle = 5.64, triangle = 7.6, trefoil = 7.2 })[f.name]
    f.tagTile = tile(6.0, 1.5, f.cx + right + 0.6 + 3.0, Y0 + 0.004, f.cz, "paper-area", QUP)
  else
    local rr = f.radius + 1.6
    f.tagTile = tile(f.name == "zero" and 14 or 7, 1.5, O.x, Y0 + 0.004, O.z + rr, "paper-" .. f.name, QUP)
  end
end
O_.poleMark = still("poleMark()", "#1e1a14", btTransform(ident, btVector3(O.x, 0, O.z)))
tile(4.0, 1.0, O.x, Y0 + 0.004, O.z + 3.0, "paper-pole", QUP)
O_.pole = still("pole()", "#3b3f44", btTransform(ident, btVector3(O.x, 0, O.z)))
O_.shot = still("poleShot()", "#6e6a62", btTransform(ident, btVector3(O.x, 0, O.z)))

-- ---------------------------------------------------------------------
-- the moving parts: the pole arm, the tracer arm and carriage, the wheel
-- ---------------------------------------------------------------------
local parts = {}
local function dyn(obj, body, name)
  obj.body = body
  obj.collides = false
  v:add(obj)
  body:setActivationState(4)
  parts[#parts + 1] = { obj = obj, body = body, name = name }
  return obj
end
-- (a point local to a body turned by yaw a about y, from the world)
local function toLocal(c, ang, p)
  local dx, dz = p.x - c.x, p.z - c.z
  local cs, sn = math.cos(ang), math.sin(ang)
  return btVector3(dx * cs - dz * sn, p.y - c.y, dx * sn + dz * cs)
end
-- (a body's point in the world, its full rotation)
local function world(body, p)
  local q, c = body:getCenterOfMassTransform():getRotation(), body:getCenterOfMassPosition()
  local th = q:getAngle()
  if th < 1e-9 then return { x = c.x + p.x, y = c.y + p.y, z = c.z + p.z } end
  local k = q:getAxis()
  local ct, st = math.cos(th), math.sin(th)
  local kx, ky, kz = k.y * p.z - k.z * p.y, k.z * p.x - k.x * p.z, k.x * p.y - k.y * p.x
  local kd = k.x * p.x + k.y * p.y + k.z * p.z
  return { x = c.x + p.x * ct + kx * st + k.x * kd * (1 - ct), y = c.y + p.y * ct + ky * st + k.y * kd * (1 - ct),
           z = c.z + p.z * ct + kz * st + k.z * kd * (1 - ct) }
end

local T0 = P.way(FIGS[1]).at(0)
local E0 = P.elbow(O, T0, W.side)
-- the pole arm: 10 g of PLA and its steel ball, on a hinge in the pole
local M_POLE = 0.011
local poleArm
do
  local mid = { x = (O.x + E0.x) / 2, y = HP, z = (O.z + E0.z) / 2 }
  local tr = btTransform(yaw(E0.x - O.x, E0.z - O.z), btVector3(mid.x, mid.y, mid.z))
  local I = M_POLE * P.R * P.R / 12
  local b = btRigidBody(M_POLE, btDefaultMotionState(tr), btBoxShape(btVector3(P.R / 2, 0.2, 0.4)), btVector3(0.001, I, I))
  local o = part("poleArm()"); o.col = "#8e5a2b"
  dyn(o, b, "the pole arm: it turns about the pole, 20 cm from its pin to the elbow's ball")
  b:setCenterOfMassTransform(tr); o.trans = tr
  poleArm = { obj = o, body = b }
  local ball = part("poleBall()"); ball.col = "#c8ccd0"
  O_.ball = ball
  local h = btHingeConstraint(anchor.body, b, btVector3(O.x, HP, O.z), btVector3(-P.R / 2, 0, 0), btVector3(0, 1, 0), btVector3(0, 1, 0))
  v:addConstraint(h)
  pcall(function() v.showConstraints = false end)
end

-- the tracer arm with its carriage: one body, its origin its centre of mass.
-- (mm, in the arm's own frame from the elbow: the bar and its cup, 10.7 g
-- of PLA, about x = 100; the carriage, 3.1 g, about x = 150, y = -3,
-- z = 15, and its two M8 nuts, 10 g, on its bridge at x = 150, y = 9, z = 8:
-- together 13.1 g at x = 150, y = 6.2, z = 9.6. The printed volumes: README.md)
local M_BAR, M_CAR = 0.0107, 0.0131
local M_ARM = M_BAR + M_CAR
local CAR_Y, CAR_Z = 0.62, 0.96 * CS
local COM = { x = (M_BAR * 10 + M_CAR * P.a) / M_ARM, y = (M_CAR * CAR_Y) / M_ARM, z = (M_CAR * CAR_Z) / M_ARM }
local tracerArm, pT, pE
do
  local ux, uz = (T0.x - E0.x) / P.L, (T0.z - E0.z) / P.L
  local nx, nz = -uz, ux
  local c = { x = E0.x + COM.x * ux + COM.z * nx, y = H + COM.y, z = E0.z + COM.x * uz + COM.z * nz }
  local ang = math.atan2(-uz, ux)
  local tr = btTransform(yaw(ux, uz), btVector3(c.x, c.y, c.z))
  -- (its inertia about its centre: the bar along it, the carriage beside it)
  local Iyy = M_BAR * (P.L ^ 2 / 12 + (10 - COM.x) ^ 2) + M_CAR * ((P.a - COM.x) ^ 2 + (CAR_Z - COM.z) ^ 2)
  local Ixx = M_BAR * (0.8 ^ 2 / 12 + COM.z ^ 2 + COM.y ^ 2) + M_CAR * ((CAR_Z - COM.z) ^ 2 + (CAR_Y - COM.y) ^ 2) + 0.0005
  local b = btRigidBody(M_ARM, btDefaultMotionState(tr), btBoxShape(btVector3(P.L / 2, 0.25, 0.4)), btVector3(Ixx, Iyy, Iyy))
  local mir = CS < 0 and "mirror([0, 0, 1]) " or ""
  local o = part(string.format("translate([%g, %g, %g]) %stracerArm()", -COM.x * 10, -COM.y * 10, -COM.z * 10, mir)); o.col = "#a0692f"
  dyn(o, b, "the tracer arm: 20 cm from the elbow to the tracer point, so 1 cm of the wheel's roll is 20 cm^2")
  b:setCenterOfMassTransform(tr); o.trans = tr
  local w = part(string.format("translate([%g, %g, %g]) %scarriageWeight()", -COM.x * 10, -COM.y * 10, -COM.z * 10, mir)); w.col = "#6c6f73"
  O_.weight = w
  pE = toLocal(c, ang, { x = E0.x, y = H, z = E0.z })
  pT = toLocal(c, ang, { x = T0.x, y = H, z = T0.z })
  tracerArm = { obj = o, body = b, c = c, ang = ang, ux = ux, uz = uz }
  -- the elbow: a ball joint, the pole arm's ball in the tracer arm's cup
  v:addConstraint(btPoint2PointConstraint(poleArm.body, b, btVector3(P.R / 2, H - HP, 0), pE))
end

-- the wheel: 1.7 g of PLA and its steel axle, 0.7 g; a sphere of the rim's radius
-- meets the paper; it turns on its axle, parallel to the arm
local M_WHEEL = 0.0024
local wheel, axleJoint
do
  local ux, uz = tracerArm.ux, tracerArm.uz
  local nx, nz = -uz, ux
  local ax = { x = E0.x + P.a * ux + CS * P.w * nx, y = Y0 + P.r, z = E0.z + P.a * uz + CS * P.w * nz }
  local tr = btTransform(yaw(ux, uz), btVector3(ax.x, ax.y, ax.z))
  local b = btRigidBody(M_WHEEL, btDefaultMotionState(tr), btSphereShape(P.r), btVector3(0.00047, 0.0003, 0.0003))
  local o = part("union() { wheelRim(); wheelDrum(); }"); o.col = "#d8c9a0"
  o.body = b
  o.collides = true
  v:add(o)
  b:setActivationState(4)
  parts[#parts + 1] = { obj = o, body = b, name = "the wheel: its rim, 5 cm round, rolls as far as it is carried across the arm, and slides along it" }
  b:setCenterOfMassTransform(tr); o.trans = tr
  b:setFriction(envnum("PL_MU", 0.5))
  b:setAnisotropicFriction(btVector3(0, 1, 1), 1)    -- (the paper grips the rim across its axle; along it, the rim slides)
  local mark = part("wheelMark()"); mark.col = "#b02a1e"; O_.mark = mark
  local axle = part("wheelAxle()"); axle.col = "#9a9da2"; O_.axle = axle
  local fa = btTransform(ident, toLocal(tracerArm.c, tracerArm.ang, ax))
  axleJoint = btGeneric6DofSpring2Constraint(tracerArm.body, b, fa, btTransform(ident, btVector3(0, 0, 0)))
  axleJoint:setLinearLowerLimit(btVector3(0, 0, 0)); axleJoint:setLinearUpperLimit(btVector3(0, 0, 0))
  axleJoint:setAngularLowerLimit(btVector3(1, 0, 0)); axleJoint:setAngularUpperLimit(btVector3(-1, 0, 0))   -- (free about the axle)
  v:addConstraint(axleJoint)
  wheel = { obj = o, body = b, mark = mark, axle = axle }
end

-- the hand: a body with no weight, moved at the tracing speed, holding the
-- tracer's knob (a ball joint at the tracer point)
local hand
do
  local o = Sphere(0.3, 0.05)
  o.collides = false
  pcall(function() o.transparency = 1 end)
  v:add(o)
  o.body:setCenterOfMassTransform(btTransform(ident, btVector3(T0.x, H, T0.z)))
  o.body:setGravity(btVector3(0, 0, 0))
  o.body:setActivationState(4)
  v:addConstraint(btPoint2PointConstraint(tracerArm.body, o.body, pT, btVector3(0, 0, 0)))
  hand = o
end
local finger = part("finger()"); finger.col = "#e0b896"; v:add(finger)
local QFING = btQuaternion(btVector3(1, 0, 0), math.rad(-55))
local function placeDrawn()
  local h = hand.body:getCenterOfMassPosition()
  finger.trans = btTransform(QFING, btVector3(h.x, H + 2.2 + 0.9, h.z + 0.6))
  -- (the things drawn with a body but not its own: the ball with the pole arm, the weight with
  -- the tracer arm, the mark and the axle with the wheel)
  O_.ball.trans = poleArm.body:getCenterOfMassTransform()
  O_.weight.trans = tracerArm.body:getCenterOfMassTransform()
  local wt = wheel.body:getCenterOfMassTransform()
  wheel.mark.trans = wt
  local p = wheel.body:getCenterOfMassPosition()
  wheel.axle.trans = btTransform(tracerArm.body:getCenterOfMassTransform():getRotation(), btVector3(p.x, p.y, p.z))
end
v:add(O_.ball); v:add(O_.weight); v:add(wheel.mark); v:add(wheel.axle)
placeDrawn()

-- ---------------------------------------------------------------------
-- the wheel's reading: its turning against the arm, every step
-- ---------------------------------------------------------------------
local function relAngle()
  local o1, z1 = world(wheel.body, btVector3(0, 0, 0)), world(wheel.body, btVector3(0, 0, 1))
  local o2, y2, z2 = world(tracerArm.body, btVector3(0, 0, 0)), world(tracerArm.body, btVector3(0, 1, 0)), world(tracerArm.body, btVector3(0, 0, 1))
  local wz = { z1.x - o1.x, z1.y - o1.y, z1.z - o1.z }
  local dy = wz[1] * (y2.x - o2.x) + wz[2] * (y2.y - o2.y) + wz[3] * (y2.z - o2.z)
  local dz = wz[1] * (z2.x - o2.x) + wz[2] * (z2.y - o2.y) + wz[3] * (z2.z - o2.z)
  return math.atan2(dy, dz)
end
local wheelAng, lastRaw = 0, relAngle()
local function trackWheel()
  local raw = relAngle()
  local d = raw - lastRaw
  wheelAng = wheelAng + math.atan2(math.sin(d), math.cos(d))
  lastRaw = raw
end
-- (the turns: right-handed about the axle is the positive way, a figure traced clockwise)
local function turns() return -wheelAng / (2 * math.pi) end
local function tracerAt() return world(tracerArm.body, pT) end

-- ---------------------------------------------------------------------
-- the slate (make-slate.py): four labelled numbers and a line of what the
-- hand is doing
-- ---------------------------------------------------------------------
local slate = { rows = {} }
-- (a tile on the slate: x across it and y up it from its bottom edge's middle, in cm)
local QTILE = QSLATE * btQuaternion(btVector3(1, 0, 0), -SLLEAN)
local function chalk(w, h, x, y, picture)
  local cy, sy = math.cos(SLLEAN), math.sin(SLLEAN)
  local ly, lz = y * cy - 0.03 * -sy, -y * sy + 0.03 * cy      -- (leaning back; 0.3 mm proud of the slate)
  local c, s = math.cos(SLYAW), math.sin(SLYAW)
  return tile(w, h, SLX + x * c + lz * s, SLB + ly, SLZ0 - x * s + lz * c, picture, QTILE)
end
local K = SLK
slate.say = chalk(25.0 * K, 4.7 * K, 0, 31.4 * K, "say-" .. WAY .. "-ready")
local ROWY = { 24.4, 17.8, 11.2, 4.6 }
for r = 1, 4 do
  slate.rows[r] = { label = chalk(19.8 * K, 3.3 * K, -12.1 * K, ROWY[r] * K, "label-blank"), d = {} }
  for k = 1, 8 do slate.rows[r].d[k] = chalk(2.72 * K, 4.76 * K, (0.7 + (k - 1) * 2.9) * K, ROWY[r] * K, "ch-blank") end
end
local shown = {}
-- (a line of words stays up at least lib/sign-words.lua's HOLD seconds: the
-- hall's standard; numbers change at once)
shown.w = dofile(DIR .. "../../lib/sign-words.lua").new(function(t, picture) t.tex = pic(picture) end)
local function show(t, picture) if shown.w.held[t] then shown.w.show(t, picture) elseif shown[t] ~= picture then shown[t] = picture; t.tex = pic(picture) end end
shown.w.hold(slate.say)
local CH = { ["."] = "dot", ["-"] = "minus", [" "] = "blank" }
local function showNumber(r, s, green)
  s = s or ""
  local row = slate.rows[r]
  local pad = 8 - #s
  for k = 1, 8 do
    local c = k > pad and s:sub(k - pad, k - pad) or " "
    local n = CH[c] or c
    show(row.d[k], "ch-" .. n .. ((green and n ~= "blank") and "-green" or ""))
  end
end
local LABELS = { "label-start", "label-now", WAY == "inside" and "label-read-inside" or "label-read", "label-figure" }
for r = 1, 4 do show(slate.rows[r].label, LABELS[r]) end
local function sayIt(s) show(slate.say, "say-" .. WAY .. "-" .. s) end

-- ---------------------------------------------------------------------
-- the hand's jobs: go to a figure's start, read, trace it, read
-- ---------------------------------------------------------------------
local LOG = os.getenv("PL_LOG")
local ACC = 8                           -- (cm/s^2: the hand speeds up and slows down)
local queue, job = {}, nil
local S = { result = nil, last = 1 }
local handTarget = { x = T0.x, z = T0.z }
local handVel = { x = 0, z = 0 }
local function idle() return job == nil and #queue == 0 end
local function fmt(x, n)
  local s = string.format("%." .. (n or 3) .. "f", x)
  if s:match("^%-[0.]+$") then s = s:sub(2) end     -- (no "-0.000": a hair below zero reads 0.000)
  return s
end
-- the hand's velocity for this step, towards where it should be
local function steerHand()
  local h = hand.body:getCenterOfMassPosition()
  hand.body:setLinearVelocity(btVector3(handVel.x + (handTarget.x - h.x) * 40, (H - h.y) * 40, handVel.z + (handTarget.z - h.z) * 40))
  hand.body:setAngularVelocity(btVector3(0, 0, 0))
end
-- the job's work for one step of the physics
local function stepJob(dt)
  if not job then
    if #queue == 0 then handVel.x, handVel.z = 0, 0; return end
    job = { q = table.remove(queue, 1), t = 0 }
    if job.q.say then sayIt(job.q.say) end
  end
  local q = job.q
  job.t = job.t + dt
  if q.wait then
    handVel.x, handVel.z = 0, 0
    if job.t >= q.wait then job = nil end
  elseif q.go then
    -- straight to the point, slowing to a stop there
    if not job.from then job.from = { x = handTarget.x, z = handTarget.z }; job.len = 0; job.spd = 0 end
    local dx, dz = q.go.x - job.from.x, q.go.z - job.from.z
    local total = math.sqrt(dx * dx + dz * dz)
    local left = total - job.len
    local vmax = math.min(v:getParam("hand") * 1.5, math.sqrt(2 * ACC * math.max(0, left)) + 0.02)
    job.spd = math.min(vmax, job.spd + ACC * dt)
    job.len = math.min(total, job.len + job.spd * dt)
    local t = total > 0 and job.len / total or 1
    handTarget.x, handTarget.z = job.from.x + dx * t, job.from.z + dz * t
    if total > 0 and job.len < total then handVel.x, handVel.z = dx / total * job.spd, dz / total * job.spd
    else handVel.x, handVel.z = 0, 0; job = nil end
  elseif q.trace then
    -- round the figure: along its outline at the hand's speed, slowing to a stop at each corner
    if not job.way then job.way = P.way(q.trace); job.len = 0; job.spd = 0; job.path = {}; job.worst = 0 end
    local w0 = job.way
    local toStop = w0.toStop(job.len)
    local vmax = math.min(v:getParam("hand"), math.sqrt(2 * ACC * toStop) + 0.02)
    job.spd = (job.spd < vmax) and math.min(vmax, job.spd + ACC * dt) or vmax
    job.len = math.min(w0.total, job.len + job.spd * dt)
    local p, d = w0.at(job.len)
    handTarget.x, handTarget.z = p.x, p.z
    if job.len < w0.total then handVel.x, handVel.z = d.x * job.spd, d.z * job.spd else handVel.x, handVel.z = 0, 0 end
    local tp = tracerAt()
    job.path[#job.path + 1] = { x = tp.x, z = tp.z }
    job.worst = math.max(job.worst, math.sqrt((tp.x - p.x) ^ 2 + (tp.z - p.z) ^ 2))
    if job.len >= w0.total then S.traced, S.handOff = P.area(job.path), job.worst; job = nil end
  elseif q.readStart then
    S.start = turns(); S.fig = q.fig
    if LOG then   -- (the wheel's load, from its contact with the paper)
      local imp = 0
      v:eachContact(function(a, b, x, y, z, nx, ny, nz, dist, impulse) imp = imp + impulse end)
      print(string.format("  (the wheel presses on the paper with %.2f g)", imp / STEP / 981 * 1000))
    end
    showNumber(1, fmt(S.start)); showNumber(2, ""); showNumber(3, ""); showNumber(4, fmt(q.fig.area, 1))
    job = nil
  elseif q.readEnd then
    local now = turns()
    local got = P.TURN * (now - S.start) + (q.fig.inside and P.C or 0)
    local traced = S.traced or q.fig.area
    local off = got - traced
    local ok = math.abs(off) < 0.5             -- (half a division of the drum)
    if q.fig.name == "zero" then ok = ok and math.abs(now - S.start) < 0.005 end
    showNumber(2, fmt(now)); showNumber(3, fmt(got, 1), ok)
    print(string.format("  %s: the wheel from %.4f to %.4f turns, reads %.3f cm^2; the tracer went round %.3f (the figure %.3f); off %.3f cm^2 (%s); the hand %.3f mm off the outline at most",
      q.fig.label, S.start, now, got, traced, q.fig.area, off, ok and "right" or "WRONG", (S.handOff or 0) * 10))
    S.result = ok
    sayIt(ok and "done" or "wrong")
    job = nil
  elseif q.call then
    q.call(); job = nil
  else
    job = nil
  end
end
local function queueFigure(i)
  local f = FIGS[i]
  if not f then return end
  S.last = i
  local s = P.way(f).at(0)
  queue[#queue + 1] = { say = "moving", go = { x = s.x, z = s.z } }
  queue[#queue + 1] = { wait = 0.4 }
  queue[#queue + 1] = { readStart = true, fig = f }
  queue[#queue + 1] = { say = "tracing", trace = f }
  queue[#queue + 1] = { wait = 0.4 }
  queue[#queue + 1] = { readEnd = true, fig = f }
end

-- ---------------------------------------------------------------------
-- the tour: every figure in turn
-- ---------------------------------------------------------------------
-- ---------------------------------------------------------------------
-- what you hear (../../lib/sounds.lua), from the physics: the tracer
-- running round the figure, a pencil drawn lightly across paper, recorded
-- by William (Quiet_Pencil; make-sounds.py cuts it into pieces of 0.30 s,
-- as the linkages' pen). From the tracer's speed, frame to frame: a piece
-- about every 0.2 s while it moves (one of them, not the same twice
-- running), so they overlap into a steady sound, as loud as it goes
-- (loudest at 8 cm/s), softly; still, silent. PL_SNDCAL=1 prints each.
-- ---------------------------------------------------------------------
local snd = dofile(DIR .. "../../lib/sounds.lua").new(v, { lib = DIR .. "../../", own = DIR, maxPerFrame = 2 })
local SND = { cal = os.getenv("PL_SNDCAL") == "1", t = 0, k = 0, next = 0,
              pieces = dofile(DIR .. "sounds/pieces.lua"),     -- (how many pieces of the pencil)
              MIN = 0.2, LOUD = 8,                            -- cm/s: moving, heard; this fast, its loudest
              EVERY = { 0.20, 0.17, 0.23, 0.18, 0.22, 0.20, 0.19, 0.21 } }   -- s between pieces (a little uneven)
for i = 1, SND.pieces.pen do snd:load("pen" .. i, string.format("own:sounds/pen-%02d.wav", i)) end
local function listen()
  SND.t = SND.t + FRAME_DT; snd.t = SND.t; snd:frame()
  local p = tracerAt()
  local sp = SND.p and math.sqrt((p.x - SND.p.x) ^ 2 + (p.z - SND.p.z) ^ 2) / FRAME_DT or 0
  SND.p = { x = p.x, z = p.z }
  if sp < SND.MIN or SND.t < SND.next then return end
  SND.k = SND.k + 1
  local n = SND.pieces.pen
  local i = (SND.k * 7) % n + 1                               -- (round in a mixed order)
  if i == SND.prev then i = i % n + 1 end
  SND.prev = i
  SND.next = SND.t + SND.EVERY[SND.k % #SND.EVERY + 1]
  if SND.cal then print(string.format("CAL %.3f the tracer moves at %.2f cm/s: piece %d", SND.t, sp, i)) end
  snd:play("pen" .. i, 0.03 + 0.10 * math.min(1, sp / SND.LOUD))      -- (soft: about as the creaks were)
end

local touring, fails = nil, 0
local function tourStart()
  touring, fails = 1, 0
  print(string.format("\nAMSLER'S PLANIMETER (the pole %s) -- the tour: %d figures%s", WAY, #FIGS,
    FIXED_FRICTION and "" or " (this bpp: friction along the slip; expect readings a little low)"))
end
local function tourNext()
  if not touring or not idle() then return end
  if touring > 1 and S.result ~= true then fails = fails + 1 end
  if touring > #FIGS then
    touring = nil
    print("RESULT planimeter " .. WAY .. " tour: " .. (fails == 0 and "PASS" or "FAIL")
          .. string.format("  (%d figures, %d wrong; frame %d)", #FIGS, fails, S.frame or 0))
    print("  its sounds: " .. snd:report())
    return
  end
  local i = touring
  touring = touring + 1
  S.result = nil
  queue[#queue + 1] = { wait = i == 1 and 0.3 or 1.0 }
  queueFigure(i)
end

-- ---------------------------------------------------------------------
-- stepping; resting when idle
-- ---------------------------------------------------------------------
local close, closeView = false, nil     -- (M, the close-up, below: declared here, where postSim sees them)
local REST_ON = os.getenv("PL_REST") ~= "0"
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
    steerHand()
    if k < NSTEPS then v:stepSimulation(STEP, 0, STEP); trackWheel() end
  end
end)
v:postSim(function(N)
  shown.w.tick()
  S.frame = N
  if not holdNow and not resting then trackWheel() end   -- (after bpp's own step, the frame's last)
  placeDrawn()
  if holdNow then return end
  if not started then
    started = true
    local f = os.getenv("PL_FIG")
    if f then for i, fg in ipairs(FIGS) do if fg.name == f then queueFigure(i) end end end
    if (os.getenv("PL_TOUR") or "1") ~= "0" then tourStart() end
  end
  if job and job.q.trace and LOG and N % 30 == 0 then
    print(string.format("  (%.1f of %.1f cm round, the wheel %.4f turns)", job.len or 0, job.way and job.way.total or 0, turns()))
  end
  if job and (job.q.trace or job.q.go) then showNumber(2, fmt(turns())) end
  if close then closeView() end
  if not resting then listen() end
  tourNext()
  restPost()
end)

-- ---------------------------------------------------------------------
-- keys, help, hover
-- ---------------------------------------------------------------------
for i = 1, #FIGS do
  v:addShortcut(tostring(i), function() touring = nil; if idle() then queueFigure(i) end end)
end
local function again() touring = nil; if idle() then queueFigure(S.last) end end
v:addShortcut("Return", again)
v:addShortcut("Enter", again)
v:addShortcut("T", function() if idle() then tourStart() end end)
if not hallPath then
  local MANUAL = dofile(DIR .. "../../lib/open-manual.lua")
  for _, k in ipairs({ "H", "F1" }) do v:addShortcut(k, function() MANUAL.open(DIR, "the planimeter's manual") end) end
end
-- M: close up on the wheel and its drum and the tracer point, following them (21 cm or more away, and a narrow view:
-- nearer, in the hall, the near clipping plane cuts into the table)
local camBack = nil
local FOV, CLOSE_FOV = math.pi / 4, 0.42
function closeView()
  -- (from above and outside the wheel, across its arm: the rim, the drum and the pointer, and
  -- the tracer point 5 cm on, with the hand at its knob; aimed between the wheel and the tracer)
  local w, t = wheel.body:getCenterOfMassPosition(), tracerAt()
  local p = btVector3((w.x + t.x) / 2, w.y, (w.z + t.z) / 2)
  local o2, z2 = world(tracerArm.body, btVector3(0, 0, 0)), world(tracerArm.body, btVector3(0, 0, CS))
  local nx, nz = z2.x - o2.x, z2.z - o2.z
  -- (from the carriage's side, the wheel open to view between the carriage's arms; when that
  -- side is the back of the table, from nearly overhead, short of the slate. From the other
  -- side the arm, the nuts and the hand hide the wheel and the tracer point)
  local out, up = 15, 17
  if nz < 0 then out, up = 5, 23 end
  local cam = v.cam
  cam:setUpVector(btVector3(0, 1, 0), true)
  cam.pos = btVector3(p.x + nx * out, p.y + up, p.z + nz * out)
  cam.look = btVector3(p.x, p.y + 0.2, p.z)
end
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
  if close then closeOff(true)
  else
    local cam = v.cam
    camBack = { pos = cam.pos, look = cam.look }
    close = true
    pcall(function() cam:setFieldOfView(CLOSE_FOV) end)
    closeView()
  end
end)
pcall(function() v:onLeave(function() closeOff(false) end) end)
v:onParamChanged(function(N, name, value) if name == "speed" then applyTiming() end end)
pcall(function()
  local lines = WAY == "outside" and {
    "AMSLER'S POLAR PLANIMETER (1854): the pole outside",
    "KEYS: 1-" .. #FIGS .. " trace that figure; Return the last again; M close up on the wheel and the tracer point;",
    "T the tour; H the manual. In the hall, Tab: the pole outside, the pole inside.",
    "",
    "The pole arm turns about the pole; the tracer arm is pivoted at its end, the elbow.",
    "Lead the tracer point once round a figure and the wheel on the tracer arm, rolling",
    "as far as it is carried across the arm and sliding along it, turns by the area over",
    "the arm's length: one turn is 100 cm^2 (20 cm times the rim's 5 cm). Every figure",
    "on the paper is 100 cm^2, so each takes one turn. 1 to 4: trace that figure.",
  } or {
    "AMSLER'S POLAR PLANIMETER (1854): the pole inside",
    "KEYS: 1-" .. #FIGS .. " trace that figure; Return the last again; M close up on the wheel and the tracer point;",
    "T the tour; H the manual. In the hall, Tab: the pole outside, the pole inside.",
    "",
    "With the pole inside the figure, both arms go once round it as well, and the wheel",
    "reads the area less the zero circle's, pi (R^2 + L^2 - 2 a L) = 628.3 cm^2. Round the",
    "zero circle itself (red) the wheel only slides. 1: a circle of 28 cm; 2: the zero circle.",
  }
  for _, l in ipairs({ "",
    "The arms and the wheel are bodies; the wheel turns on an axle along its arm, its rim on",
    "the paper by friction; the hand leads the tracer. Every reading is the wheel's own",
    "turning. The slate is the script's." }) do lines[#lines + 1] = l end
  v:setHelpText(table.concat(lines, "\n"))
end)
if v.onHover then
  local KEY = {}
  if objectKey then
    KEY[objectKey(O_.board)] = "the drawing board"
    KEY[objectKey(O_.paper)] = "the paper, and the figures on it; the arrows mark where the tracer starts, and the way round"
    KEY[objectKey(O_.slate)] = "the slate, on its easel: the wheel at the start and now, what it reads, and what the hand is doing (the script's)"
    KEY[objectKey(O_.pole)] = "the pole: a weight with a needle in the paper; the pole arm turns on its pin"
    KEY[objectKey(O_.weight)] = "the carriage's weight, two M8 nuts: with the carriage, it presses the wheel onto the paper with about 9 g"
    KEY[objectKey(finger)] = "the operator's hand (the script's): it leads the tracer point round the outline"
    for _, p in ipairs(parts) do KEY[objectKey(p.obj)] = p.name end
    KEY[objectKey(wheel.mark)] = "the wheel's red pin, its zero: one turn of the wheel is 100 cm^2"
    for _, f in ipairs(FIGS) do KEY[objectKey(f.obj)] = f.label .. string.format(": %.1f cm^2", f.area) end
  end
  v:onHover(function(N, obj) local k = objectKey and objectKey(obj); return k and KEY[k] end)
end

common.setCamera(btVector3(CAM.pos.x, CAM.pos.y, CAM.pos.z), btVector3(CAM.look.x, CAM.look.y, CAM.look.z))
holdStart()
