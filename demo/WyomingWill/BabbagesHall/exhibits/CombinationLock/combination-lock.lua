--
-- The Combination Lock -- Babbage's Hall
--
-- A lock that tests a number. The dial turns the drive cam; behind it three
-- wheels turn loose on a post, each with a gate (a notch) in its rim. A pin
-- in the cam's back, and one through each wheel, give the lost motion:
-- turning the dial, the cam comes round to wheel 3 and carries it, wheel 3
-- carries wheel 2, wheel 2 wheel 1. So the dialling rules set one wheel at
-- a time: left four times to the first number (all three picked up; wheel
-- 1, at the back, left there), right three times to the second (wheel 1
-- left behind; wheel 2 set), left twice to the third (wheel 3 set). A
-- lever pivoted on the bolt lays a steel rod, the fence, across all three
-- rims and the cam. Only when every gate is under it does it fall, into the
-- cam's notch; turning right, the notch's wall then pulls the fence, the
-- lever and the bolt. This is Sargent & Greenleaf's arrangement, as in a
-- safe's door, made big and open.
--
-- TWO WAYS (LK_WAY; in the hall, Tab steps through them)
--   dial   dialling it by the rules (above)
--   safe   the safecracker's: the combination read off the lock, never told.
--          The wheels aren't quite alike (here 0.15 mm apart, on purpose),
--          and the fence, when the cam's notch is under it, rests on the
--          largest wheel whose gate isn't under it. Rocking the dial gently,
--          it stops where the fence meets the notch's walls: the contact
--          points. A gate coming under the wheel that holds the fence up
--          drops it a hair onto the next, and the contact points come
--          together. So: park all three wheels together on each number and
--          graph the gap (it narrows at wheel 1's number); leave wheel 1
--          there and graph wheels 2 and 3 together (it narrows at wheel
--          2's); then try every second number for wheel 3, from just
--          above wheel 2's on round. Heard: a click as each wall stops
--          the dial. Seen: chalk on the dial at the two contact points,
--          and the arc between them, blue when the gap reads narrower.
--
-- KEYS
--   0 - 9      a combination: six figures (31 72 46), then Return dials it
--              and tries to open           Backspace  a figure off
--   L, R       the dial one number left, right
--   Space      right until the dial stops (open, if the fence can fall)
--   C          close: left two turns (the bolt thrown, the wheels scrambled)
--   M          the camera close to the dial; G close to the gates; again: back
--   T          the tour (the way's own)
--   F          (the safecracker's way) feel the contact points, the wheels
--              where they are
--   H          the manual (MANUAL.pdf) in the PDF viewer
--
-- PHYSICS: the dial's body (dial, spindle, cam and its pin), the three
-- wheels (each with its pin), the bolt and the lever (its rod) are bodies;
-- the wheels and the dial on hinges, the bolt on a slider. Each wheel is
-- the outline of the printed one cut into convex pieces (lock.lua), and
-- every push is a contact: pin on pin, the fence on the rims and in the
-- gates, the fence in the cam's notch. The wheels and the bolt are held
-- where they are left by friction (a hinge's or a slider's motor at no
-- speed: the wheels' wave washer, the bolt's guides); the lever is pressed
-- down by a torsion spring on its pivot pin (a steady torque). The operator's hand is the
-- script's: it turns the dial as a person does, slowing to stop on a
-- number. The slate (the dial's reading, where each gate stands from the
-- fence) is the script's too. 1200 steps a second.
--
-- EVERY PART CAN BE PRINTED but the pins, the fence and the spindle (steel
-- rod) and the wave washer: README.md.
--
-- Units: centimetres, kilograms, seconds.
-- Headless: LK_WAY (dial, safe), LK_COMBO (the lock's combination, 31-72-46), LK_TOUR=0,
-- LK_LOG=1 (each move and the gates after it), LK_HAND (the hand's speed,
-- numbers a second), LK_WHEEL_DRAG (each wheel's friction, kg cm^2/s^2),
-- LK_BOLT_DRAG (the bolt's, kg cm/s^2), LK_PRESS (the lever's spring at
-- the fence, kg cm/s^2), LK_FRICTION (the parts' surfaces), LK_FEEL (the safecracker's gentle torque, 60), LK_HZ,
-- LK_TRY=31-72-51 (one combination tried instead of the tour, as the model
-- expects; for testing, fractions: 31-72-47.5), LK_RANDOM=n (n random
-- combinations near the lock's), LK_SEED, LK_TRACE=1 (each frame near the
-- notch: the dial, the fence, the bolt, the gates).
--

local common = require "common"
local function envnum(n, d) return tonumber(os.getenv(n) or "") or d end

-- ---------------------------------------------------------------------
-- this exhibit's folder; the parts files by their full paths (for OpenSCAD)
-- ---------------------------------------------------------------------
local DIR
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/CombinationLock/" }) do
  local f = io.open(d .. "parts/combination-lock.scad", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "The Combination Lock: can't find its folder")
local L = dofile(DIR .. "lib/lock.lua")
local SAYS = dofile(DIR .. "slate/says.lua")
local G = L.G
local function fullPath(path)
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
  return path
end
local SCAD = fullPath(DIR .. "parts/combination-lock.scad")
local function checksum(paths)
  local sum = 0
  for _, path in ipairs(paths) do
    local f = io.open(path, "rb")
    if f then
      local data = f:read("*a"); f:close()
      for i = 1, #data do sum = (sum * 31 + data:byte(i)) % 2147483647 end   -- (every byte: one in seven missed an edit that kept the length, 470 to 510)
      sum = (sum + #data) % 2147483647
    end
  end
  return sum
end
local SCAD_SUM = checksum({ SCAD, fullPath(DIR .. "parts/lock-geometry.scad") })
local function part(call, solid)
  local m = OpenSCAD("// " .. SCAD_SUM .. "\ninclude <" .. SCAD .. ">\nscale(0.1) " .. call .. ";\n", 0, false)
  if not solid then m.collides = false end
  return m
end
local function pic(name)
  local p = DIR .. name .. ".png"
  if hallPath then p = hallPath(p) end
  return p
end

-- the lock's combination, and its wheels' gates
local function parseCombo(s)                  -- ("31-72-46"; for testing, "31-72-47.2")
  local a, b, c = (s or ""):match("^%s*([%d%.]+)[^%d%.]+([%d%.]+)[^%d%.]+([%d%.]+)%s*$")
  a, b, c = tonumber(a), tonumber(b), tonumber(c)
  if a and b and c and a < L.N and b < L.N and c < L.N then return { a, b, c } end
end
local COMBO = parseCombo(os.getenv("LK_COMBO")) or { 31, 72, 46 }
local GATES = L.gates(COMBO[1], COMBO[2], COMBO[3])       -- (numbers, each wheel's own frame)
local WAY = os.getenv("LK_WAY") or "dial"
local SAFE = (WAY == "safe")

-- ---------------------------------------------------------------------
-- sliders, timing, the pause at every start
-- ---------------------------------------------------------------------
v:addParam("hand", envnum("LK_HAND", 70), 10, 150, 5, "how fast the hand turns the dial, numbers a second (100: a turn a second)")
v:addParam("wheel drag", envnum("LK_WHEEL_DRAG", 80), 5, 200, 5, "each wheel's friction on the post: the torque it takes to turn it, kg cm^2/s^2 (100 is 1 N cm)")
v:addParam("speed", 1, 0.05, 2, 0.05, "simulated seconds per real second")
local BOLT_DRAG = envnum("LK_BOLT_DRAG", G.BOLT_DRAG * 100)       -- kg cm/s^2
local PRESS = envnum("LK_PRESS", G.LEVER_PRESS * 100)           -- kg cm/s^2, at the fence
local FRICTION = envnum("LK_FRICTION", 0.45)                    -- (PLA; the steel parts 0.45 too: pairs multiply, 0.2)
local HZ = envnum("LK_HZ", 1200)
local STEP, NSTEPS, FRAME_DT = 1 / HZ, 20, 1 / 60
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
pcall(function() v:setSolverIterations(30) end)

-- ---------------------------------------------------------------------
-- where things are: the lock's frame (mm, x right, y up, z toward you, its
-- origin on the spindle's axis at the back plate) in the exhibit's (cm)
-- ---------------------------------------------------------------------
local MM = 0.1
local OX, OZ = 4.5, -1.0                      -- (the lock and its slate centred on the table)
local AXIS = G.AXIS_H * MM
local ident = btQuaternion(0, 0, 0, 1)
local function P(x, y, z) return btVector3(OX + x * MM, AXIS + y * MM, OZ + z * MM) end
local LOCK_TR = btTransform(ident, P(0, 0, 0))

local TABLE
do
  local path, f = DIR .. "../../lib/exhibit-table.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  TABLE = f()
end
TABLE.build(34, 16, { z = 0.5 })               -- (the lock, 21 x 9 cm, and its slate, 34 cm wide, behind it)

local function still(call, col, tr)
  local m = part(call)
  m.col = col
  v:add(m)
  m.trans = tr or LOCK_TR
  return m
end
local FRAME_COL, BRASS, STEEL = "#2f3a34", "#c9a24a", "#b0b4b8"
local frameObj = still("union() { base(); backPlate(); guides(); }", FRAME_COL)
local standObj = still("standard()", FRAME_COL)
local keeperObj = still("keeper()", "#4a3a2a")
local washerObj = still("washers()", "#9a9da3")
local slateObj = still("slate()", "#22282a")
local slateFrameObj = still("union() { slateFrame(); slateStand(); }", "#6b4423")

-- ---------------------------------------------------------------------
-- the bodies
-- ---------------------------------------------------------------------
local MARGIN = 0.002                          -- cm: Bullet's collision margin (0.02 mm)
local function anchorAt(p)
  local a = Cube(0.01, 0.01, 0.01, 0)         -- (only for a constraint to hold to: too small to see)
  a.collides = false
  v:add(a)
  a.trans = btTransform(ident, p)
  return a
end
-- a compound of the pieces (lock.lua's 2D outlines, mm) as prisms of thickness t (mm)
local function prisms(c, pieces, t)
  for _, p in ipairs(pieces) do
    local h = btConvexHullShape()
    for _, q in ipairs(p) do
      for _, z in ipairs({ -t / 2, t / 2 }) do h:addPoint(btVector3(q[1] * MM, q[2] * MM, z * MM), false) end
    end
    h:recalcLocalAabb()
    h:setMargin(MARGIN)
    c:addChildShape(btTransform(ident, btVector3(0, 0, 0)), h)
  end
end
-- a pin, where it meets the next part's pin: a sphere of its radius in the
-- gap's middle plane (z, mm, from the body's origin). Two pins touch only
-- there, so their contact is as the cylinders' in that plane; Bullet's
-- cylinder-on-cylinder contacts came out with false normals whose friction
-- dragged a resting wheel along (FINDINGS.md).
local function pinSphere(c, z)
  local s = btSphereShape(G.PIN_D / 2 * MM)
  local a = math.rad(G.PIN_AT)
  c:addChildShape(btTransform(ident, btVector3(G.PIN_R * math.cos(a) * MM, G.PIN_R * math.sin(a) * MM, z * MM)), s)
end
-- the gaps' middle planes, where the pins meet: wheel 1 / wheel 2, wheel 2 / wheel 3, wheel 3 / the cam (mm)
local GAP_Z = { (G.Z_W[1] + G.T_W + G.Z_W[2]) / 2, (G.Z_W[2] + G.T_W + G.Z_W[3]) / 2, (G.Z_W[3] + G.T_W + G.Z_C) / 2 }
local hingeFriction = {}                      -- (hinge -> its friction torque, kg cm^2/s^2, when not driven)
local function onAxis(obj, shape, mass, Iz, z, turnNum)
  local tr = btTransform(btQuaternion(btVector3(0, 0, 1), math.rad(turnNum * L.DEG)), P(0, 0, z))
  local b = btRigidBody(mass, btDefaultMotionState(tr), shape, btVector3(Iz * 0.6, Iz * 0.6, Iz))
  obj.body = b
  obj.collides = true                          -- (before it is added: a body's collisions are fixed then)
  v:add(obj)
  obj.trans = tr
  b:setCenterOfMassTransform(tr)
  b:setActivationState(4)
  b:setFriction(FRICTION)
  b:setRestitution(0)
  local h = btHingeConstraint(anchorAt(P(0, 0, z)).body, b, btTransform(ident, btVector3(0, 0, 0)), btTransform(ident, btVector3(0, 0, 0)))
  v:addConstraint(h)
  return b, h
end

-- where the dial and the wheels start (the wheels scrambled; their pins kept
-- apart as the model has them)
local START = L.new(envnum("LK_DIAL0", 0), { 13, 58, 91 })

-- the dial's body: the cam and its pin (what touches), with the spindle, the
-- dial and its knob; its origin at the cam's middle
local CAM_MID = G.Z_C + G.T_C / 2
local dialShape = btCompoundShape(true)
prisms(dialShape, L.camPieces(), G.T_C)
pinSphere(dialShape, GAP_Z[3] - CAM_MID)
-- (PLA cam 7.6 cm^3, dial and knob 34 cm^3, steel spindle 6.5 cm^3: 103 g)
local camObj = part("cam()")
camObj.col = "#9a7434"
local dial = {}
dial.body, dial.hinge = onAxis(camObj, dialShape, 0.103, 0.103 * 3.4 ^ 2 / 2, CAM_MID, START.D)
dial.obj = camObj
local dialRiders = {}
for _, r in ipairs({ { "dialFace()", "#1d1d1f" }, { "dialMarks()", "#e8d48a" }, { "union() { camPin(); spindle(); }", STEEL } }) do
  local m = part(r[1]); m.col = r[2]; v:add(m); dialRiders[#dialRiders + 1] = m
end
-- (the safecracker's way: chalk on the dial at the contact points it
-- feels, a tick at each, laid as its click is heard, and the arc between
-- them: the gap, riding round with the dial. The arc turns blue when the
-- gap reads narrower than the graph's level, by the safecracker's own test)
local CHALK
if SAFE then
  CHALK = { ticks = {}, arc = {}, WHITE = "#ece8d6", NARROW = "#7ec8f0" }
  for i = 1, 2 do local m = part("chalkTick()"); m.col = "#f4f1e6"; v:add(m); CHALK.ticks[i] = { obj = m } end
  for k = 1, 16 do local m = part("chalkArc()"); m.col = CHALK.WHITE; v:add(m); CHALK.arc[k] = { obj = m } end
  function CHALK.all() local t = {}; for _, x in ipairs(CHALK.ticks) do t[#t + 1] = x end; for _, x in ipairs(CHALK.arc) do t[#t + 1] = x end; return t end
  function CHALK.colour(col) for _, x in ipairs(CHALK.arc) do x.obj.col = col end end
  function CHALK.clear() for _, x in ipairs(CHALK.all()) do x.at = nil end; CHALK.colour(CHALK.WHITE) end
  function CHALK.tick(i, at)                  -- (1: the low contact point, turning right; 2: the high)
    CHALK.ticks[i].at = at
    local lo, hi = CHALK.ticks[1].at, CHALK.ticks[2].at
    for _, x in ipairs(CHALK.arc) do x.at = nil end
    if lo and hi then
      local span = L.wrap(hi - lo)
      for k, x in ipairs(CHALK.arc) do
        local a = (k - 1) * 0.25
        if a < span - 0.01 then x.at = lo + math.min(a, span - 0.25) end
      end
    end
  end
  function CHALK.mark(narrow)
    CHALK.colour(narrow and CHALK.NARROW or CHALK.WHITE)
    if narrow and os.getenv("LK_LOG") then print("    chalk: the arc blue, narrower than the graph's level") end
  end
  -- (a reading's chalk stays until the next reading's first click)
  function CHALK.click(i, at)
    if CHALK.done then CHALK.clear(); CHALK.done = false end
    CHALK.tick(i, at)
  end
end
local fingersObj = part("fingers()")
fingersObj.col = "#e0b896"
v:add(fingersObj)

-- the wheels: wheel 1 at the back holds the first number
local wheels = {}
for i = 1, 3 do
  local gateDeg = GATES[i] * L.DEG
  local c = btCompoundShape(true)
  prisms(c, L.wheelPieces(gateDeg, i), G.T_W)
  local zmid = G.Z_W[i] + G.T_W / 2
  if i > 1 then pinSphere(c, GAP_Z[i - 1] - zmid) end             -- (meeting the pin of the wheel behind)
  pinSphere(c, GAP_Z[i] - zmid)                                    -- (and the next's: wheel 3's, the cam's)
  local m = part(string.format("wheel(%.4f, %d)", gateDeg, i))
  m.col = BRASS
  -- (PLA 22.4 cm^3 and its pin: 28.5 g)
  local z = G.Z_W[i] + G.T_W / 2
  local b, h = onAxis(m, c, 0.0285, 0.0285 * (4.0 ^ 2 + 0.62 ^ 2) / 2 * 0.85, z, L.wheel(START, i))
  local pinObj = part("rotate([0, 0, PIN_AT]) translate([PIN_R, 0, 0]) pin()"); pinObj.col = STEEL; v:add(pinObj)
  local markObj = part(string.format("gateMark(%.4f)", gateDeg)); markObj.col = "#c0161a"; v:add(markObj)
  -- (ticks across the rim, to see it turn before the gate comes round)
  local ticksObj = part(string.format("rimTicks(%.4f, %d)", gateDeg, i)); ticksObj.col = "#3a2a14"; v:add(ticksObj)
  local paleObj = part(string.format("rimTicks(%.4f, %d, true)", gateDeg, i)); paleObj.col = "#f2ead6"; v:add(paleObj)
  wheels[i] = { obj = m, body = b, hinge = h, riders = { pinObj, markObj, ticksObj, paleObj }, gate = GATES[i] }
  hingeFriction[h] = function() return v:getParam("wheel drag") end
end

-- the bolt: on a slider along x (0 thrown, BOLT_TRAVEL drawn back); its
-- origin at the lever's pivot. It touches nothing: the guides and the keeper
-- are its slider and its limits.
local boltObj = part("bolt()")
boltObj.col = "#b8bcc0"
local PIVOT = P(G.PIVOT_X, G.ROD_Y, 0)
local boltTr = btTransform(ident, PIVOT)
local boltShape = btCompoundShape(true)
do
  local bx = btBoxShape(btVector3((G.PIVOT_X - G.BOLT_END) / 2 * MM, G.BOLT_W / 2 * MM, (G.BOLT_Z1 - G.BOLT_Z0) / 2 * MM))
  boltShape:addChildShape(btTransform(ident, btVector3((G.BOLT_END - G.PIVOT_X) / 2 * MM, 0, (G.BOLT_Z0 + G.BOLT_Z1) / 2 * MM)), bx)
end
local bolt = {}
do
  local mass = 0.025                          -- (PLA, 20 cm^3)
  local b = btRigidBody(mass, btDefaultMotionState(boltTr), boltShape, btVector3(0.5, 3, 3))
  boltObj.body = b
  boltObj.collides = false
  v:add(boltObj)
  boltObj.trans = boltTr
  b:setCenterOfMassTransform(boltTr)
  b:setActivationState(4)
  local c = btSliderConstraint(anchorAt(PIVOT).body, b, btTransform(ident, btVector3(0, 0, 0)), btTransform(ident, btVector3(0, 0, 0)), true)
  c:setLowerLinLimit(0); c:setUpperLinLimit(G.BOLT_TRAVEL * MM)
  c:setLowerAngLimit(0); c:setUpperAngLimit(0)
  c:setPoweredLinMotor(true); c:setTargetLinMotorVelocity(0); c:setMaxLinMotorForce(BOLT_DRAG)
  v:addConstraint(c)
  bolt.obj, bolt.body, bolt.slider = boltObj, b, c
end
local function boltAt() return bolt.slider:getLinearPos() / MM end     -- mm drawn back

-- the lever: pinned to the bolt, the fence (a 4 mm steel rod) at its right
-- end. Only the fence touches anything. Its origin at its centre of mass.
local LEV = {}
do
  -- (the plate: PLA, 2.9 g, its middle 30 mm from the pivot; the fence: steel, 4.7 g, 60 mm out)
  local mp, mr = 0.0029, 0.0047
  local zp, zr = (G.LEVER_Z0 + G.LEVER_Z1) / 2, (G.ROD_Z0 + G.ROD_Z1) / 2
  local cx = (mp * 30 + mr * -G.PIVOT_X) / (mp + mr)
  local cz = (mp * zp + mr * zr) / (mp + mr)
  LEV.com = { cx, 0, cz }
  LEV.mass = mp + mr
end
local leverObj = part(string.format("translate([%g, 0, %g]) lever()", -LEV.com[1], -LEV.com[3]))
leverObj.col = "#3d4a42"
local rodObj = part(string.format("translate([%g, 0, %g]) { rod(); pivotPin(); torsionSpring(); }", -LEV.com[1], -LEV.com[3]))
rodObj.col = "#d0d4d8"
local lever = {}
do
  local c = btCompoundShape(true)
  local s = btCylinderShapeZ(btVector3(G.ROD_D / 2 * MM, G.ROD_D / 2 * MM, (G.ROD_Z1 - G.ROD_Z0) / 2 * MM))
  s:setMargin(MARGIN)
  c:addChildShape(btTransform(ident, btVector3((-G.PIVOT_X - LEV.com[1]) * MM, 0, ((G.ROD_Z0 + G.ROD_Z1) / 2 - LEV.com[3]) * MM)), s)
  local tr = btTransform(ident, P(G.PIVOT_X + LEV.com[1], G.ROD_Y, LEV.com[3]))
  local b = btRigidBody(LEV.mass, btDefaultMotionState(tr), c, btVector3(0.012, 0.012, 0.02))
  leverObj.body = b
  leverObj.collides = true
  v:add(leverObj)
  leverObj.trans = tr
  b:setCenterOfMassTransform(tr)
  b:setActivationState(4)
  b:setFriction(FRICTION)
  b:setRestitution(0)
  local zpiv = (G.LEVER_Z0 + G.LEVER_Z1) / 2
  local h = btHingeConstraint(bolt.body, b, btTransform(ident, btVector3(0, 0, zpiv * MM)),
    btTransform(ident, btVector3(-LEV.com[1] * MM, 0, (zpiv - LEV.com[3]) * MM)))
  v:addConstraint(h)
  lever.obj, lever.body, lever.hinge = leverObj, b, h
end
v:add(rodObj)
pcall(function() v.showConstraints = false end)
-- how far the fence has fallen from resting on the cam (mm): its centre,
-- from the lever's place and angle (it turns only about z)
local fenceFall
do
  local LR = (-G.PIVOT_X - LEV.com[1]) * MM
  fenceFall = function()
    local c = lever.body:getCenterOfMassTransform():getBasis():getColumn(0)
    local p = lever.body:getCenterOfMassPosition()
    local y = p.y + LR * c.y - AXIS
    return G.ROD_Y - y / MM
  end
end

-- each frame: the riders follow their bodies
local function follow()
  local tr = dial.body:getCenterOfMassTransform()
  for _, m in ipairs(dialRiders) do m.trans = btTransform(tr:getRotation(), dial.body:getCenterOfMassPosition()) end
  if CHALK then
    local q, c = tr:getRotation(), dial.body:getCenterOfMassPosition()
    for _, x in ipairs(CHALK.all()) do
      x.obj.trans = x.at and btTransform(q * btQuaternion(btVector3(0, 0, 1), math.rad(-L.DEG * x.at)), c)
                      or btTransform(ident, btVector3(c.x, -50, c.z))        -- (put away, under the floor)
    end
  end
  for _, w in ipairs(wheels) do
    local wt = btTransform(w.body:getCenterOfMassTransform():getRotation(), w.body:getCenterOfMassPosition())
    for _, m in ipairs(w.riders) do m.trans = wt end
  end
  rodObj.trans = btTransform(lever.body:getCenterOfMassTransform():getRotation(), lever.body:getCenterOfMassPosition())
end

-- turns, unwrapped, in numbers (anticlockwise as you face the dial: left)
local function turnReader(body, start)
  local last, turn = nil, start
  return function()
    local c = body:getCenterOfMassTransform():getBasis():getColumn(0)
    local a = math.deg(math.atan2(c.y, c.x)) / L.DEG
    if last then
      local d = a - last
      if d > L.N / 2 then d = d - L.N elseif d < -L.N / 2 then d = d + L.N end
      turn = turn + d
    else turn = start + L.centred(a - start) end
    last = a
    return turn
  end
end
dial.read = turnReader(dial.body, START.D)
for i, w in ipairs(wheels) do w.read = turnReader(w.body, L.wheel(START, i)) end
local Dnow, Wnow = START.D, { 0, 0, 0 }
local function readAll()
  Dnow = dial.read()
  for i, w in ipairs(wheels) do Wnow[i] = w.read() end
end
readAll()
local function gateOffsets()
  local e = {}
  for i = 1, 3 do e[i] = L.centred(Wnow[i] + GATES[i] - L.TOP) end
  return e
end
local function dialSpeed()                    -- numbers a second, left +
  return dial.body:getAngularVelocity().z * 180 / math.pi / L.DEG
end

-- ---------------------------------------------------------------------
-- the slate: pictures swapped in (make-slate.py made them)
-- ---------------------------------------------------------------------
local SZ = OZ + (-60 + 6) * MM + 0.004        -- (its face: slate() in the parts file)
local SX, SY = OX - 4.5, 14                   -- (its middle across; its board's foot above the table)
local HIDE = btVector3(SX, -60, SZ)           -- (a glyph not in use: under the floor. Behind the slate, as it was, the
                                              -- slate leaning back and turned, one showed from the dial's close view, M)
-- (the slate leans back SD.tilt degrees about its face's foot and is
-- turned SD.yaw toward where you stand: slateAt() in the parts file. A
-- tile's x, y are across and up its face from the foot's middle)
-- (SD: the slate's sizes, in one table: the main chunk is near Lua's 200 locals)
local SD = { tilt = 35, yaw = 14,             -- (degrees: as the parts file's SLATE_TILT, SLATE_YAW)
  hw = 25.5, h = 22.2,                        -- (half its width, its height: as SLATE_W, SLATE_H)
  graphX = -6.0, graphW = 30.6,               -- (the safecracker's graph: its left end, its width)
  k = 1.2 }                                   -- (the lettering, as the camera's distance: 1.2 times what it was)
local SQ = btQuaternion(btVector3(0, 1, 0), math.rad(-SD.yaw)) * btQuaternion(btVector3(1, 0, 0), math.rad(-SD.tilt))
local SL                                      -- (a point on the face, x across and y up from its foot's middle, dz out)
do
  local function turn(x, y, z)
    local t, w = math.rad(SD.tilt), math.rad(SD.yaw)
    -- (tilt about x by -t, then turn about y by -w: as SQ)
    local y1, z1 = y * math.cos(-t) - z * math.sin(-t), y * math.sin(-t) + z * math.cos(-t)
    local x2, z2 = x * math.cos(-w) + z1 * math.sin(-w), -x * math.sin(-w) + z1 * math.cos(-w)
    return btVector3(x2, y1, z2)
  end
  local ex, ey, ez = turn(1, 0, 0), turn(0, 1, 0), turn(0, 0, 1)
  local o = btVector3(SX, SY, SZ - 0.004)
  SL = function(x, y, dz) return o + ex * x + ey * y + ez * (dz or 0.004) end
end
local function tile(w, h, x, y, name)
  local c = Cube(w, h, 0.0005, 0)   -- (a sheet: a thicker tile's top edge, lit, showed as dashes along each row)
  c.collides = false
  c.tex = pic("slate/" .. name)
  v:add(c)
  c.trans = btTransform(SQ, SL(x, y))
  return c
end
local shown = {}
-- (a line of words stays up at least lib/sign-words.lua's HOLD seconds: the
-- hall's standard; numbers change at once)
shown.w = dofile(DIR .. "../../lib/sign-words.lua").new(function(t, name) t.tex = pic("slate/" .. name) end)
local function show(t, name) if shown.w.held[t] then shown.w.show(t, name) elseif shown[t] ~= name then shown[t] = name; t.tex = pic("slate/" .. name) end end
local GLYPH = { ["-"] = "dash", ["+"] = "plus", ["m"] = "minus", ["."] = "point", [" "] = "blank", ["_"] = "under", ["?"] = "q" }
local NARROW = { ["."] = true }
local GW, GN, GH = 2.15 * SD.k, 1.13 * SD.k, 2.78 * SD.k   -- (the glyphs' pictures are 85 x 110 px; the point 45)
local function glyphRow(n, x0, y)
  local row = { x0 = x0, y = y, wide = {}, narrow = {} }
  for k = 1, n do
    row.wide[k] = tile(GW, GH, 0, 0, "g-blank")
    row.narrow[k] = tile(GN, GH, 0, 0, "g-blank")
    row.wide[k].trans = btTransform(ident, HIDE)
    row.narrow[k].trans = btTransform(ident, HIDE)
  end
  return row
end
-- (col: in colour, one code for the whole row or one a character: "c"
-- chalk, "b" blue, "y" gold, "g" green; the blank, the underline and the
-- question mark are always chalk)
local function showGlyphs(row, text, col)
  text = text or ""
  col = col or "c"
  if row.text == text and row.col == col then return end
  row.text, row.col = text, col
  local x = row.x0
  for k = 1, #row.wide do
    local ch = text:sub(k, k)
    local w, n = row.wide[k], row.narrow[k]
    if ch == "" then
      w.trans = btTransform(ident, HIDE); n.trans = btTransform(ident, HIDE)
    else
      local use, other, width = w, n, GW
      if NARROW[ch] then use, other, width = n, w, GN end
      local cc = #col == 1 and col or col:sub(k, k)
      local name = GLYPH[ch] or ch
      if cc == "" or cc == "c" or name == "blank" or name == "under" or name == "q" then cc = "" end
      show(use, "g" .. cc .. "-" .. name)
      use.trans = btTransform(SQ, SL(x + width / 2, row.y))
      other.trans = btTransform(ident, HIDE)
      x = x + width + 0.04
    end
  end
end
-- (the board: 51 cm across, 22.2 cm up its face; sized to the hall's standard
-- for lettering: HANDOFF.md section 6, step 8; tools/text-sizes.py)
local slate = {}
do
  local k = SD.k
  local LW, LH, SW = 8.3 * k, 1.85 * k, 4.6 * k   -- (a label's size; the short ones' width)
  local L0 = -SD.hw + 0.4                     -- (the slate's left, less a margin)
  local LX, GX = L0 + LW / 2, L0 + LW + 0.5   -- (the labels' middles, where the glyphs start)
  local RX = 7.0                              -- (the right-hand column's left)
  local D, H = 2.75 * k, SD.h                 -- (a row's height; the board's)
  local Y1, Y2 = H - 0.3 - D / 2, H - 0.3 - 1.5 * D
  local YS = Y2 - D / 2 - 0.2 - 1.875 * k     -- (the step: two lines)
  local YA = YS - 1.875 * k - 0.2 - D / 2     -- (the rows under it)
  local YB, YC = YA - D, YA - 2 * D
  slate.setL = tile(LW, LH, LX, Y1, "label-set")
  slate.set = glyphRow(8, GX, Y1)
  slate.state = tile(13.1 * k, 3.1 * k, SD.hw - 0.4 - 6.55 * k, Y1, "state-locked")
  slate.tryL = tile(LW, LH, LX, Y2, SAFE and "label-found" or "label-try")
  slate.try = glyphRow(8, GX, Y2)
  slate.dialL = tile(SW, LH, RX + SW / 2, Y2, "label-sdial")
  slate.dial = glyphRow(5, RX + SW + 0.5, Y2)
  slate.say = tile(40 * k, 3.75 * k, 0, YS, SAFE and "say-ready-safe" or "say-ready")
  shown.w.hold(slate.say)                  -- (its words held up: lib/sign-words.lua)
  if not SAFE then
    -- (each wheel's gate, from under the fence, in numbers: wheel 1, 2, 3;
    -- and which way the numbers go)
    tile(20 * LH, LH, L0 + 10 * LH, YA, "label-gates")
    slate.gate = {}
    for i = 1, 3 do
      local x = L0 + (i - 1) * 16.6
      tile(LH, LH, x + LH / 2, YB, "label-w" .. i)
      slate.gate[i] = glyphRow(5, x + LH + 0.3, YB)
    end
    tile(20 * LH, LH, L0 + 10 * LH, YC, "foot")
  else
    -- (the safecracker's: the contact points down the left, a graph of the
    -- gap on the right; the gates' places aren't shown: that would give it away)
    for n, key in ipairs({ "low", "high", "gap" }) do
      local y = YA - (n - 1) * D
      tile(SW, LH, L0 + SW / 2, y, "label-s" .. key)
      slate[key] = glyphRow(5, L0 + SW + 0.5, y)
    end
    tile(SD.graphW, LH, SD.graphX + SD.graphW / 2, YA, "label-graph")
    -- (its axis, 0 to 100: numbers the size of the slate's words)
    tile(SD.graphW, 2.1 * k, SD.graphX + SD.graphW / 2, 0.3 + 1.05 * k, "axis")
    SD.graphY0, SD.graphH = 0.3 + 2.15 * k, YA - LH / 2 - 0.3 - (0.3 + 2.15 * k)
  end
end
local function comboText(c)
  local function f(x) return (x == math.floor(x)) and string.format("%02d", x) or string.format("%04.1f", x) end
  return f(c[1]) .. "-" .. f(c[2]) .. "-" .. f(c[3])
end
showGlyphs(slate.set, SAFE and "??-??-??" or comboText(COMBO))
local function signed(x)
  local s = string.format("%.1f", math.abs(x))
  if s == "0.0" then return " 0.0" end
  return (x < 0 and "m" or "+") .. s
end
local slateEvery = 0
local function slateLive(force)
  slateEvery = slateEvery - 1
  if not force and slateEvery > 0 then return end
  slateEvery = 6
  local r = L.wrap(Dnow)
  local t = string.format("%.1f", r)
  if t == "100.0" then t = "0.0" end
  showGlyphs(slate.dial, t)
  if slate.gate then
    local e = gateOffsets()
    for i = 1, 3 do showGlyphs(slate.gate[i], signed(e[i])) end
  end
  show(slate.state, boltAt() > G.BOLT_TRAVEL - 1 and "state-open" or (boltAt() > 1 and "state-moving" or "state-locked"))
end

-- ---------------------------------------------------------------------
-- the hand: turns the dial to a place (numbers, unwrapped), slowing to stop
-- on it; or right until the dial stops. Between, it lets go: the dial's own
-- friction holds it.
-- ---------------------------------------------------------------------
local LOG = os.getenv("LK_LOG")
local DIAL_DRAG = 30                          -- kg cm^2/s^2: the dial's spindle in its bearing
local HAND_TORQUE = 3000                      -- kg cm^2/s^2 (30 N cm): the most the hand turns it with
local TOL = 0.04                              -- numbers: how near the hand stops on a number
local GAIN = 6                                -- 1/s: it slows over the last (speed / GAIN) numbers
local MOTOR_SIGN = 1                          -- (a hinge motor's speed against our left +: measured at the start)
local held = false
local function setFrictions()
  for h, f in pairs(hingeFriction) do h:enableAngularMotor(true, 0, f() * STEP) end
  if not held then dial.hinge:enableAngularMotor(true, 0, DIAL_DRAG * STEP) end
end
local cmdSpeed = 0                            -- numbers a second, left +
local function drive(speed, torque)
  held = true
  cmdSpeed = speed
  dial.hinge:enableAngularMotor(true, MOTOR_SIGN * speed * L.DEG * math.pi / 180, (torque or HAND_TORQUE) * STEP)
end
local function letGo()
  held = false
  cmdSpeed = 0
  dial.hinge:enableAngularMotor(true, 0, DIAL_DRAG * STEP)
end
local FINGERS_AWAY = btVector3(OX + 30, AXIS + 20, OZ + 20)
local function showFingers()
  if held then fingersObj.trans = btTransform(dial.body:getCenterOfMassTransform():getRotation(), dial.body:getCenterOfMassPosition())
  else fingersObj.trans = btTransform(ident, FINGERS_AWAY) end
end

local queue = {}           -- { say = key } { to = D, say } { open = true } { wait = s } { call = fn }
local job
local function push(q) queue[#queue + 1] = q end
local function startJob()
  local q = table.remove(queue, 1)
  if not q then job = nil; return end
  if q.say then
    show(slate.say, "say-" .. q.say)
    local w = SAYS[q.say]
    if w then print(string.format("  %s   (%s)", w[1], w[2])) end
    job = { wait = q.waitS or 1.2 }
    return
  end
  if q.wait then job = { wait = q.wait }; return end
  if q.call then job = nil; q.call(); if not job then job = { wait = 0 } end; return end
  if q.to then
    local vmax = math.min(v:getParam("hand"), q.vmax or 1e9)
    job = { to = q.to, t = 0, near = 0, vmax = q.vmax, tmax = math.abs(q.to - Dnow) / vmax * 1.6 + 4, done = q.done }
    return
  end
  if q.feel then
    -- gently, one way, until the dial stops (the fence meeting the notch's wall)
    job = { feel = q.feel, t = 0, still = 0, from = Dnow, done = q.done }
    return
  end
  if q.open then
    -- right until the dial stops, or until it is well past where the bolt
    -- would have been drawn back
    job = { open = true, t = 0, still = 0, from = Dnow, limit = L.toOpen(Dnow) - L.PULL - 4, done = q.done }
    return
  end
end
local frame = 0                                   -- (frames simulated: for the log)
-- ---------------------------------------------------------------------
-- what you hear (../../lib/sounds.lua), from the physics. Both ways,
-- recorded by William (make-sounds.py cuts them): the soft rustle of a
-- real combination lock's dial turning, while the dial turns, as loud as
-- it goes; that lock's tick as a pin picks up a wheel (the wheel, still,
-- starts turning); and a dull metal knock as the fence drops into the
-- gates, all three under it, as loud as it falls. The safecracker's
-- way: a click as the fence meets a notch wall, what a contact microphone
-- on the case would pick up (make-sounds.py: the steep wall's brighter,
-- the sloping wall's duller), played the moment the wall stops the dial
-- (and the chalk laid there). The click says when the fence meets a wall;
-- the reading is where the dial is then. In the hall the hall decides
-- what is heard (only the exhibit you're at, live). LK_SNDCAL=1 prints
-- each sound's cause.
-- ---------------------------------------------------------------------
local EAR = {}
EAR.snd = dofile(DIR .. "../../lib/sounds.lua").new(v, { lib = DIR .. "../../", own = DIR })
for _, k in ipairs({ "steep", "slope" }) do EAR.snd:load(k, "own:sounds/click-" .. k .. ".wav") end
EAR.pieces = dofile(DIR .. "sounds/pieces.lua")    -- (how many ticks and knocks; the turning bursts' lengths)
local function takes(name, n) local t = {} for i = 1, n do t[i] = string.format("own:sounds/%s-%02d.wav", name, i) end return t end
EAR.snd:load("pickup", takes("tick", EAR.pieces.tick))
EAR.snd:load("clunk", takes("fence", EAR.pieces.fence))
for i = 1, #EAR.pieces.turn do EAR.snd:load("turn" .. i, string.format("own:sounds/turn-%02d.wav", i)) end
EAR.turnNext, EAR.turnK, EAR.turnPrev = 0, 0, 0
EAR.ON = { 0.85, 0.7, 1.0, 0.8, 0.95, 0.75 }       -- (the next burst, this far through the last)
local SND_CAL = os.getenv("LK_SNDCAL") == "1"
function EAR.click(dir)                          -- (dir -1: turning right, onto the steep wall)
  local k = dir < 0 and "steep" or "slope"
  if LOG or SND_CAL then print(string.format("    sound: click, the %s wall (f%d)", dir < 0 and "steep" or "sloping", frame)) end
  EAR.snd:play(k, 0.8)
end
-- (a pin picking up a wheel: the wheel, still, starts moving -- faster than
-- 3 numbers a second, having been slower than 0.5 for a tenth of a second,
-- so the fence's nudges don't count)
EAR.wheels = { {}, {}, {} }
-- (the fence dips 0.4 to 0.6 mm, at 20 to 36 mm/s, over a gate or into the cam's notch
-- while the other wheels hold it up: too little to hear. Into every gate, 4 mm at 175: a clunk)
local FALLING, FALLEN, FALL_LOUD = 60, 2, 200     -- mm/s: the fence dropping; come to rest; dropping this fast, its loudest
function EAR.listen(dt)
  EAR.snd.t = EAR.snd.t + dt
  EAR.snd:frame()
  -- (the dial turning: its rustle, one burst after another, softly)
  local ds = math.abs(dialSpeed())
  if ds > 0.5 and EAR.snd.t >= EAR.turnNext then
    EAR.turnK = EAR.turnK + 1
    local n = #EAR.pieces.turn
    local i = (EAR.turnK * 7) % n + 1
    if i == EAR.turnPrev then i = i % n + 1 end
    EAR.turnPrev = i
    EAR.turnNext = EAR.snd.t + EAR.pieces.turn[i] * EAR.ON[EAR.turnK % #EAR.ON + 1]
    if SND_CAL then print(string.format("    sound: the dial turns at %.1f numbers a second, rustle %d (f%d)", ds, i, frame)) end
    EAR.snd:play("turn" .. i, 0.04 + 0.11 * math.min(1, ds / 6))
  end
  local picked = {}                 -- (wheels pressed together start at once: one click)
  for i, w in ipairs(wheels) do
    local st = EAR.wheels[i]
    local sp = math.abs(w.body:getAngularVelocity().z) * 180 / math.pi / L.DEG
    if sp < 0.5 then st.still = (st.still or 0) + dt else
      if sp > 3 and (st.still or 0) > 0.1 then picked[#picked + 1] = i end
      st.still = 0
    end
  end
  if #picked > 0 then
    if LOG or SND_CAL then print(string.format("    sound: a pin picks up wheel%s %s (f%d)", #picked > 1 and "s" or "",
                                               table.concat(picked, ", "), frame)) end
    EAR.snd:play("pickup", 0.6)
  end
  -- (the fence: how fast it falls, from how far it has fallen, frame to frame)
  local f = fenceFall()
  local sp = EAR.lastFall and (f - EAR.lastFall) / dt or 0
  EAR.lastFall = f
  if sp > FALLING then EAR.fallPeak = math.max(EAR.fallPeak or 0, sp)
  elseif EAR.fallPeak and math.abs(sp) < FALLEN then
    if LOG or SND_CAL then print(string.format("    sound: the fence drops in, from %.0f mm/s, %.2f mm fallen (f%d)", EAR.fallPeak, f, frame)) end
    EAR.snd:play("clunk", 0.2 + 0.6 * math.min(1, EAR.fallPeak / FALL_LOUD))
    EAR.fallPeak = nil
  end
end
-- each simulation step: the dial's motor
-- feeling for the contact points: slowly, and with only enough torque to
-- turn the dial against its own friction (the hand's lightest touch): it
-- stops where the fence meets the notch's chamfered wall
local FEEL_V, FEEL_TORQUE = 3, envnum("LK_FEEL", 60)   -- numbers a second; kg cm^2/s^2 (the dial's friction 30; with slippy parts, friction 0.3, 80 rides up the chamfer)
local function steer()
  local j = job
  if not j then return end
  if j.to then
    local err = j.to - Dnow
    local vmax = math.min(v:getParam("hand"), j.vmax or 1e9)
    drive(math.max(-vmax, math.min(vmax, GAIN * err)))
  elseif j.open then
    drive(-0.6 * v:getParam("hand"))
  elseif j.feel then
    drive(j.feel * FEEL_V, FEEL_TORQUE)
  end
end
local function stepJob(dt)
  local j = job
  if not j then startJob(); return end
  if j.wait then
    j.wait = j.wait - dt
    if j.wait <= 0 then job = nil; startJob() end
    return
  end
  j.t = j.t + dt
  if j.to then
    if math.abs(j.to - Dnow) < TOL and math.abs(dialSpeed()) < 0.5 then j.near = j.near + dt else j.near = 0 end
    if j.near > 0.08 or j.t > j.tmax then
      if j.t > j.tmax then print(string.format("  (the dial stopped %.2f numbers short)", j.to - Dnow)) end
      letGo()
      local d = j.done
      job = nil
      if d then d() end
      startJob()
    end
  elseif j.feel then
    local moved = math.abs(Dnow - j.from)
    if moved > 0.03 and math.abs(dialSpeed()) < 0.25 then
      if j.still == 0 and not j.clicked then                       -- (the wall has stopped it)
        j.clicked = true
        EAR.click(j.feel)
        if CHALK then CHALK.click(j.feel < 0 and 1 or 2, Dnow) end
      end
      j.still = j.still + dt
    else j.still = 0 end
    if j.still > 0.2 or moved > 12 or j.t > 15 then
      letGo()
      local d, r = j.done, (j.still > 0.2) and Dnow or nil
      job = nil
      if d then d(r) end
      startJob()
    end
  elseif j.open then
    local moved = j.from - Dnow
    if moved > 1 and math.abs(dialSpeed()) < 1.5 then j.still = j.still + dt else j.still = 0 end
    local stopped = j.still > 0.25
    if stopped or Dnow <= j.limit or j.t > 20 then
      letGo()
      local d = j.done
      job = nil
      if d then d(stopped) end
      startJob()
    end
  end
end
local function idle() return job == nil and #queue == 0 end

-- ---------------------------------------------------------------------
-- trying a combination: the four moves, the gates checked after each
-- against the model's, and the verdict from the bolt
-- ---------------------------------------------------------------------
local fails, tried = 0, 0
local model                                   -- (the model, turned as the dial is planned)
local function logGates(what)
  if not LOG then return end
  local e = gateOffsets()
  local m = L.gateOffsets(model, GATES)
  print(string.format("    %s: dial %.2f; the gates from the fence %+.2f %+.2f %+.2f (the model %+.2f %+.2f %+.2f); fence fallen %.2f mm, bolt %.2f mm",
    what, L.wrap(Dnow), e[1], e[2], e[3], m[1], m[2], m[3], fenceFall(), boltAt()))
end
-- what the model says: "open" if the fence falls in by itself (every gate
-- near enough under it, and nothing carried off), "locked" if a gate is 2
-- or more numbers off (the fence can't reach it), "either" between: there
-- the round fence, pressed on a gate's edge, may turn that wheel the last
-- bit itself (FINDINGS.md: it does from 1.5 below to 1.8 above)
local wheelPieces = {}
for i = 1, 3 do wheelPieces[i] = L.wheelPieces(GATES[i] * L.DEG, i) end
local camPieces = L.camPieces()
local BAND = 2.0
local function modelSays(s)
  local t = L.copy(s)
  L.turn(t, L.toOpen(t.D) - t.D)
  local fall = L.rodFall(t, GATES, wheelPieces, camPieces)
  local e = L.gateOffsets(t, GATES)
  local moved = L.turn(t, -L.PULL)
  if moved[3] ~= 0 then return "locked" end
  if fall >= L.HOOK_DROP then return "open" end
  for i = 1, 3 do if math.abs(e[i]) >= BAND then return "locked" end end
  return "either"
end
local function warnings(c)
  local w = {}
  if L.wrap(c[2] - c[1]) <= 11 then w[#w + 1] = "warn-12" end
  if L.wrap(c[2] - c[3]) <= 7 then w[#w + 1] = "warn-23" end
  if L.wrap(c[3] - L.OPEN_AT) >= L.N - 10 then w[#w + 1] = "warn-zone" end
  return w
end
local function try(c, intro, expect)
  push({ call = function()
    showGlyphs(slate.try, comboText(c))
    print(string.format("\nTRYING %s on the lock set to %s", L.text(c[1], c[2], c[3]), L.text(COMBO[1], COMBO[2], COMBO[3])))
    model = L.new(Dnow, Wnow)
  end })
  if intro then push({ say = intro, waitS = 2.2 }) end
  for _, w in ipairs(warnings(c)) do push({ say = w, waitS = 2.6 }) end
  local plan
  push({ call = function()
    plan = L.plan(Dnow, c[1], c[2], c[3])
    for k, m in ipairs(plan) do
      push({ say = m.say, waitS = 0.9 })
      push({ to = m.to, done = function() L.turn(model, m.to - model.D); logGates("after move " .. k) end })
    end
    push({ call = function()
      local says = modelSays(model)
      if expect == nil then
        if says == "open" then expect = true elseif says == "locked" then expect = false end
      end
      push({ say = "open", waitS = 0.9 })
      push({ open = true, done = function(stopped)
        readAll()
        local open = boltAt() > G.BOLT_TRAVEL - 1
        tried = tried + 1
        local ok = (expect == nil) or (open == expect)
        if not ok then fails = fails + 1 end
        logGates("turning right")
        print(string.format("  %s: the dial %s at %.1f; the bolt drawn back %.1f mm of %d, the fence fallen %.1f mm  (%s, the model says %s)%s",
          open and "OPEN" or "LOCKED", stopped and "stopped" or "turned on", L.wrap(Dnow), boltAt(), G.BOLT_TRAVEL, fenceFall(),
          expect == nil and "either expected" or (expect and "expected open" or "expected locked"), says, ok and "" or "  -- WRONG"))
        show(slate.say, open and "say-opened" or "say-locked")
        slateLive(true)
      end })
      push({ wait = 2.0 })
    end })
  end })
end
-- close: left two turns. The first 20 numbers steadily (at most 40 a
-- second): the cam's notch throwing the bolt back out by the fence. Faster,
-- the knock on the notch's wall lifted the fence out before the bolt was
-- fully thrown (FINDINGS.md).
local CLOSE_SLOW, CLOSE_V = 20, 40
local function close()
  push({ say = "close", waitS = 0.9 })
  push({ call = function()
    local D0 = Dnow
    push({ to = D0 + CLOSE_SLOW, vmax = CLOSE_V })
    push({ to = D0 + 2 * L.N, done = function()
      print(string.format("  closed: the bolt %.1f mm drawn back, the fence fallen %.1f mm", boltAt(), fenceFall()))
    end })
  end })
end

-- ---------------------------------------------------------------------
-- the safecracker's way: a coroutine, the safecracker's own steps in
-- order. It yields each thing for the hand to do ({ to }, { feel }, { open
-- }, { say }) and is resumed, when the hand has done it, with what was
-- found (the dial's reading where it stopped; whether it stopped). It is
-- never told the combination: it reads the dial and nothing else. The
-- model, turned as the dial is, gives the gaps it expects, for the log.
-- ---------------------------------------------------------------------
local cracker, crackFails, graphLog = nil, 0, {}    -- (the safecracker's coroutine, its failures, what it felt)
local SC = {}                                     -- (what the rest of the script calls of it)
do
local crackerResult
local found = {}
local msafe                                   -- (the model, kept turned as the dial is)
local DIP = 0.08                              -- numbers: narrower than the median by this much is a dip (the leak is 0.16)
local DOTS = {}                               -- (the graph's chalk dots)
local GX0, GW, GY0, GH, GAP0, GAP1 = SD.graphX, SD.graphW, SD.graphY0 or 0, SD.graphH or 1, 2.7, 3.7
-- (every dot chalk; blue, as the dial's arc, if its reading is narrower:
-- colour means one thing. The closer looks' dots are smaller, and the
-- second graph lies lower on the slate, the fence resting on wheel 2)
local CHALKDOT = "#ece8d6"
local function dot(graph, x, gap)
  if not SAFE or not gap then return end
  local c = Cube(graph % 2 == 1 and 0.5 or 0.4, graph % 2 == 1 and 0.5 or 0.4, 0.0005, 0)
  c.collides = false
  c.col = CHALKDOT
  v:add(c)
  local f = math.max(0, math.min(1, (gap - GAP0) / (GAP1 - GAP0)))
  c.trans = btTransform(SQ, SL(GX0 + L.wrap(x) / L.N * GW, GY0 + f * GH, 0.006 + 0.001 * graph))
  DOTS[#DOTS + 1] = c
end
local function clearDots()
  for _, c in ipairs(DOTS) do c.trans = btTransform(ident, HIDE) end
end
local function act(q) return coroutine.yield(q) end
local function say(k, w) act({ say = k, waitS = w or 1.6 }) end
local function turnTo(D, vmax)
  act({ to = D, vmax = vmax })
  L.turn(msafe, Dnow - msafe.D)               -- (the model follows every move: lost motion doesn't add up)
end
local function feel(dir) local r = act({ feel = dir }); L.turn(msafe, Dnow - msafe.D); return r end
local function foundText(c)
  local t = {}
  for i = 1, 3 do t[i] = c[i] and string.format("%02d", c[i]) or "__" end
  return table.concat(t, "-")
end
-- (the numbers found in gold; upTo: how many are found, not just being tried)
local function foundCols(c, upTo)
  local t = {}
  for i = 1, 3 do t[i] = (c[i] and i <= (upTo or 3)) and "yy" or "cc" end
  return table.concat(t, "c")
end
-- (a reading judged narrower than the graph's level, or not: blue on the
-- slate's numbers, on its dot and on the dial's chalk)
local BLUE = "#7ec8f0"
local function markNarrow(narrow)
  CHALK.mark(narrow)
  for _, r in ipairs({ slate.low, slate.high, slate.gap }) do showGlyphs(r, r.text, narrow and "b" or "c") end
  if narrow and DOTS[#DOTS] then DOTS[#DOTS].col = BLUE end
end
-- the contact points: from above (turning right to the notch, then feeling
-- right, then left), or from below (left, then left, then right)
local function contacts(fromAbove)
  local lo, hi
  if fromAbove then
    turnTo(Dnow - L.wrap(Dnow - (L.OPEN_AT + L.FEEL_FROM)))
    lo = feel(-1); hi = feel(1)
  else
    turnTo(Dnow + L.wrap(L.OPEN_AT - L.FEEL_FROM - Dnow))
    hi = feel(1); lo = feel(-1)
  end
  local mlo, mhi, mgap = L.contacts(msafe, wheelPieces, camPieces)
  if lo then showGlyphs(slate.low, string.format("%.2f", L.wrap(lo))) end
  if hi then showGlyphs(slate.high, string.format("%.2f", L.wrap(hi))) end
  local gap = (lo and hi) and (hi - lo) or nil
  showGlyphs(slate.gap, gap and string.format("%.2f", gap) or "")
  if lo then CHALK.tick(1, lo) end                -- (where it settled)
  if hi then CHALK.tick(2, hi) end
  CHALK.done = true
  return gap, mgap, lo, hi
end
local function measure(graph, x, fromAbove)
  local gap, mgap, lo, hi = contacts(fromAbove)
  dot(graph, x, gap)
  graphLog[#graphLog + 1] = { graph = graph, x = x, gap = gap, model = mgap }
  if LOG then
    local e, m = gateOffsets(), L.gateOffsets(msafe, GATES)   -- (for the log only: the safecracker isn't shown them)
    print(string.format("    graph %d at %5.1f: the gap %s (the model %.3f); contacts %s %s; gates %+.1f %+.1f %+.1f (the model %+.1f %+.1f %+.1f); f%d",
      graph, L.wrap(x), gap and string.format("%.3f", gap) or "not felt", mgap, lo and string.format("%.2f", L.wrap(lo)) or "-",
      hi and string.format("%.2f", L.wrap(hi)) or "-", e[1], e[2], e[3], m[1], m[2], m[3], frame))
  end
  return gap
end
-- where the narrowing is: the points more than DIP under the median gap;
-- their middle (round the dial, from the first of them)
-- (a real safecracker graphs the whole dial: his readings scatter more,
-- false gates give false narrowings, and a worn lock can show more than
-- one. Here the gaps scatter 0.01 against a narrowing of 0.16, and with
-- the wheels parked together only one wheel can narrow it, so each graph
-- stops at the first point back up after the narrowing, once four points
-- have given it a baseline: the median, so far.)
local function median(gaps, n)
  local g = {}
  for k = 1, n do if gaps[k] then g[#g + 1] = gaps[k] end end
  if #g == 0 then return nil end
  table.sort(g)
  return g[math.floor((#g + 1) / 2)]
end
local function graphToDip(graph, xs, park, fromAbove)
  local gaps = {}
  for k, x in ipairs(xs) do
    park(k, x)
    gaps[k] = measure(graph, x, fromAbove)
    local m = k >= 4 and median(gaps, k)
    if m and gaps[k] then markNarrow(gaps[k] < m - DIP) end
    if m and gaps[k] and gaps[k] >= m - DIP then
      for j = 1, k - 1 do
        if gaps[j] and gaps[j] < m - DIP then return gaps, k, m end
      end
    end
  end
  return gaps, #xs, median(gaps, #xs)
end
-- (and then a closer look at the narrowing's two edges, half a number at
-- a time, always on the way the dial is turning: from the last point
-- outside it until inside (the near edge), then from the last point inside
-- until out again (the far edge). Its middle is halfway between. ok(x):
-- whether the hand can feel there)
local function closerLook(graph, xs, gaps, n, m, park, fromAbove, dir, ok, width)
  local first, last
  for k = 1, n do
    if gaps[k] and gaps[k] < m - DIP then first = first or k; last = k end
  end
  if not first then return nil end
  local k = 0
  local function narrow(x)
    k = k + 1
    park(k, x)
    local g = measure(graph, x, fromAbove)
    markNarrow(g ~= nil and g < m - DIP)
    return g ~= nil and g < m - DIP
  end
  local out, inside = first > 1 and xs[first - 1] or xs[first] - dir * 2.5, xs[first]
  local felt = first > 1                       -- (out: a point felt, not supposed)
  local from = out
  for i = 1, 4 do
    local x = from + dir * 0.5 * i
    if (x - inside) * dir > -0.01 then break end
    if ok(x) then
      if narrow(x) then inside = x; break end
      out, felt = x, true
    end
  end
  local near = (felt and math.abs(out - inside) < 0.51) and (out + inside) / 2   -- (an edge found to half a number)
  local nearB = (out + inside) / 2
  inside, out = xs[last], last < n and xs[last + 1] or xs[last] + dir * 2.5
  felt = last < n
  from = inside
  for i = 1, 4 do
    local x = from + dir * 0.5 * i
    if (x - out) * dir > -0.01 then break end
    if ok(x) then
      if not narrow(x) then out, felt = x, true; break end
      inside = x
    end
  end
  local far = (felt and math.abs(out - inside) < 0.51) and (inside + out) / 2
  -- (an edge the hand couldn't feel, at the blind part of the dial: the
  -- other one and the narrowing's width, which every wheel's gate shares:
  -- the first graph's; failing that, the middle of what is known)
  if near and far then return L.wrap((near + far) / 2), k, math.abs(far - near) end
  if near and width then return L.wrap(near + dir * width / 2), k end
  if far and width then return L.wrap(far - dir * width / 2), k end
  return L.wrap((nearB + (inside + out) / 2) / 2), k
end
local function safeTour()
  msafe = L.new(Dnow, Wnow)
  found = {}
  clearDots()
  showGlyphs(slate.set, "??-??-??")
  showGlyphs(slate.try, foundText(found))
  say("s-intro", 2.6)
  -- 1. all three wheels parked together, turning left: the narrowing is wheel 1's number
  say("s-graph1", 2.4)
  local xs = {}
  for x = 7.5, 90.01, 2.5 do xs[#xs + 1] = x end
  local parkAll = function(k, x) turnTo(L.goTo(Dnow, 1, x, k == 1 and 4 or 1)) end
  local g1, n1, m1 = graphToDip(1, xs, parkAll, true)
  say("s-fine1", 2.4)
  local c1, k1, w1 = closerLook(2, xs, g1, n1, m1, parkAll, true, 1, function(x) return x >= 7.5 and x <= 90 end)
  if not c1 then say("s-nodip", 3); crackFails = crackFails + 1; return end
  found[1] = math.floor(c1 + 0.5) % L.N
  showGlyphs(slate.try, foundText(found), foundCols(found))
  print(string.format("  wheel 1: graphed to %.1f (%d points), the narrowing's middle %.2f (%d points closer): %d",
                      xs[n1], n1, c1, k1, found[1]))
  -- 2. wheel 1 left there; wheels 2 and 3 parked together, turning right,
  -- from just below its number round to just above (wheel 2 can't go
  -- further without carrying wheel 1 off), leaving out those the hand
  -- can't feel from below without coming round to wheel 3 again
  say("s-graph2", 2.4)
  local a = found[1]
  local ys = {}
  local y = a - 1.5
  while L.wrap(y - a) >= 12 or L.wrap(y - a) < 0.5 do
    local r = L.wrap(y)
    if r >= 7.5 and r <= L.N - L.FEEL_FROM - 0.1 then ys[#ys + 1] = y end
    y = y - 2.5
  end
  local prev
  local parkTwo = function(k, y)
    if k == 1 then
      turnTo(L.goTo(Dnow, 1, a, 4))
      turnTo(L.goTo(Dnow, -1, y, 3))
    else                                      -- (right to where the wheels were left, and on)
      turnTo(Dnow - (L.wrap(Dnow - prev) + L.wrap(prev - y)))
    end
    prev = y
  end
  local g2, n2, m2 = graphToDip(3, ys, parkTwo, false)
  say("s-fine2", 2.4)
  local c2, k2 = closerLook(4, ys, g2, n2, m2, parkTwo, false, -1, function(y)
    local r = L.wrap(y)
    return r >= 7.5 and r <= L.N - L.FEEL_FROM - 0.1 and (L.wrap(y - a) >= 12 or L.wrap(y - a) < 0.5)
  end, w1)
  if not c2 then say("s-nodip", 3); crackFails = crackFails + 1; return end
  found[2] = math.floor(c2 + 0.5) % L.N
  showGlyphs(slate.try, foundText(found), foundCols(found))
  print(string.format("  wheel 2: graphed to %.1f (%d points), the narrowing's middle %.2f (%d points closer): %d",
                      L.wrap(ys[n2]), n2, c2, k2, found[2]))
  -- 3. the last wheel: every second number, turning right to open each time
  say("s-last", 2.4)
  turnTo(L.goTo(Dnow, 1, found[1], 4))
  turnTo(L.goTo(Dnow, -1, found[2], 3))
  -- (from just above the second number round to just below it: wheel 3
  -- can't be turned past the second number without carrying wheel 2 off,
  -- nor to 0 to 7 below it. Each try carries wheel 3 on from where the last
  -- left it, 2 more; the forbidden zone, 90 to 99, isn't tried.)
  local lastD, lastZ
  for k = 1, L.N / 2 - 1 do
    local z = (found[2] + 2 * k) % L.N
    if L.wrap(found[2] - z) <= 7 then break end
    if z < L.N - 10 then
      found[3] = z
      showGlyphs(slate.try, foundText(found), foundCols(found, 2))   -- (the third only being tried)
      turnTo(lastD and lastD + L.wrap(z - lastZ) or L.goTo(Dnow, 1, z, 2))
      lastD, lastZ = Dnow, z
      local stopped = act({ open = true })
      if LOG then
        local e = gateOffsets()
        print(string.format("    the last wheel on %d: the dial %s at %.1f, the bolt %.1f mm; gates %+.1f %+.1f %+.1f",
          z, stopped and "stopped" or "turned on", L.wrap(Dnow), boltAt(), e[1], e[2], e[3]))
      end
      if boltAt() > G.BOLT_TRAVEL - 1 then break end
      found[3] = nil
    end
  end
  local ok = found[3] ~= nil
  for i = 1, 3 do ok = ok and found[i] and math.abs(L.centred(found[i] - COMBO[i])) <= 2 end
  showGlyphs(slate.set, comboText(COMBO))
  print(string.format("  %s: found %s; the lock is set to %s", found[3] and "OPEN" or "NOT OPENED", foundText(found), L.text(COMBO[1], COMBO[2], COMBO[3])))
  -- the physics' gaps against the model's
  local worst, n = 0, 0
  for _, g in ipairs(graphLog) do
    if g.gap then n = n + 1; worst = math.max(worst, math.abs(g.gap - g.model)) end
  end
  print(string.format("  the gaps felt against the model's: %d points, the worst %.3f numbers apart", n, worst))
  if not ok then crackFails = crackFails + 1 end
  if found[3] then
    showGlyphs(slate.try, foundText(found), "g")    -- (opened: the combination in green)
    say("s-opened", 3)
    say("close", 0.9)
    local D0 = Dnow
    turnTo(D0 + CLOSE_SLOW, CLOSE_V)
    turnTo(D0 + 2 * L.N)
  end
end
-- (each frame, when the hand is idle: the coroutine's next step)
local function crackerNext()
  if not cracker or not idle() then return end
  local ok, q = coroutine.resume(cracker, crackerResult)
  crackerResult = nil
  if not ok then print("the safecracker: " .. tostring(q)); crackFails = crackFails + 1; cracker = nil; return end
  if coroutine.status(cracker) == "dead" then cracker = nil; return end
  local d = q.done
  q.done = function(r) crackerResult = r; if d then d(r) end end
  push(q)
end
SC.next, SC.tour, SC.contacts = crackerNext, safeTour, contacts
SC.fresh = function() msafe = L.new(Dnow, Wnow) end
end

-- the tour: the lock's own combination; one number off by five; every number off by one
local TOUR = {
  { COMBO, "t-own", true },
  "close",
  { { COMBO[1], COMBO[2], (COMBO[3] + 5) % L.N }, "t-wrong", false },
  { { (COMBO[1] + 1) % L.N, (COMBO[2] - 1) % L.N, (COMBO[3] + 1) % L.N }, "t-near", true },
  "close",
}
if SAFE then TOUR = { "safe" } end
local tryOne = parseCombo(os.getenv("LK_TRY"))
if tryOne then TOUR = { { tryOne } } end
local RANDOM_N = envnum("LK_RANDOM", 0)
if RANDOM_N > 0 then
  math.randomseed(envnum("LK_SEED", 1))
  TOUR = {}
  for k = 1, RANDOM_N do
    local c
    repeat
      c = { (COMBO[1] + math.random(-2, 2)) % L.N, (COMBO[2] + math.random(-2, 2)) % L.N, (COMBO[3] + math.random(-2, 2)) % L.N }
    until #warnings(c) == 0
    TOUR[#TOUR + 1] = { c }
    if k < RANDOM_N then TOUR[#TOUR + 1] = "close" end
  end
end
local touring = nil
local function tourStart()
  touring, fails, tried = 1, 0, 0
  queue, job, cracker, crackFails, graphLog = {}, nil, nil, 0, {}
  letGo()
  if SAFE and TOUR[1] == "safe" then
    print("\nTHE COMBINATION LOCK -- the safecracker's tour: the lock is set to " .. L.text(COMBO[1], COMBO[2], COMBO[3]) .. ", and the safecracker isn't told")
    return
  end
  print("\nTHE COMBINATION LOCK -- the tour: the lock is set to " .. L.text(COMBO[1], COMBO[2], COMBO[3]) ..
    (tryOne and "; trying " .. L.text(tryOne[1], tryOne[2], tryOne[3]) or
     (RANDOM_N > 0 and ("; " .. RANDOM_N .. " combinations near it") or "; its own combination, one number five off, every number one off")))
end
local function tourNext()
  if not touring or not idle() or cracker then return end
  if touring > #TOUR then
    touring = nil
    if TOUR[1] == "safe" then
      print(string.format("RESULT combination lock safecracker tour: %s  (frame %d)", crackFails == 0 and "PASS" or "FAIL", frame))
      show(slate.say, "say-ready-safe")
    else
      print(string.format("RESULT combination lock tour: %s  (%d tried, %d not as expected; frame %d)",
        (fails == 0 and tried > 0) and "PASS" or "FAIL", tried, fails, frame))
      show(slate.say, "say-ready")
    end
    print("  its sounds: " .. EAR.snd:report())
    return
  end
  local t = TOUR[touring]
  touring = touring + 1
  push({ wait = touring == 2 and 0.3 or 0.6 })
  if t == "safe" then cracker = coroutine.create(SC.tour)
  elseif t == "close" then close() else try(t[1], t[2], t[3]) end
end

-- ---------------------------------------------------------------------
-- stepping: the lever's spring and the hand each step; resting when nothing
-- moves
-- ---------------------------------------------------------------------
local LEVER_TORQUE = function() return PRESS * (-G.PIVOT_X * MM) end    -- kg cm^2/s^2 about the pivot
local function springs()
  local t = LEVER_TORQUE()
  lever.body:applyTorque(btVector3(0, 0, -t))
  bolt.body:applyTorque(btVector3(0, 0, t))
end
local function stepOnce()
  springs()
  readAll()
  steer()
end
local REST_S = 0.5
local REST_ON = os.getenv("LK_REST") ~= "0"
local restFor, resting = 0, false
local function moving()
  if math.abs(dialSpeed()) > 0.05 then return true end
  for _, w in ipairs(wheels) do if math.abs(w.body:getAngularVelocity().z) > 0.002 then return true end end
  return lever.body:getAngularVelocity():length() > 0.002 or bolt.body:getLinearVelocity():length() > 0.002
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
  if REST_ON and restFor >= REST_S then resting = true; v.timeStep = 0 end
end

-- the close views: the dial (M) and the gates under the fence (G). They
-- stand 30 cm off with a narrow view (in the hall, a 42 m scene, bpp clips
-- nearer than about 21 cm); bpp leaves the view at pi/4: put back.
local FOV = math.pi / 4
local closeView, camBack = nil, nil
local VIEWS = {
  dial = { pos = P(0, 105, 360), look = P(0, 22, 71), fov = 0.36 },
  gates = { pos = P(-90, 270, 130), look = P(0, 38, 22), fov = 0.42 },
}
local function viewOff(putBack)
  if not closeView then return end
  closeView = nil
  local cam = v.cam
  pcall(function() cam:setFieldOfView(FOV) end)
  cam:setUpVector(btVector3(0, 1, 0), true)
  if putBack and camBack then cam.pos = camBack.pos; cam.look = camBack.look end
  camBack = nil
end
local function viewOn(name)
  if closeView == name then viewOff(true); return end
  local cam = v.cam
  if not closeView then camBack = { pos = cam.pos, look = cam.look } end
  closeView = name
  local w = VIEWS[name]
  pcall(function() cam:setFieldOfView(w.fov) end)
  cam:setUpVector(btVector3(0, 1, 0), true)
  cam.pos = w.pos
  cam.look = w.look
end

-- (which way a hinge's motor turns, against our left +: tried for one step
-- at the start, the dial put back after)
local measured = false
local function measureMotor()
  local tr = dial.body:getCenterOfMassTransform()
  local keep = btTransform(tr:getRotation(), dial.body:getCenterOfMassPosition())
  dial.hinge:enableAngularMotor(true, 1, 1000 * STEP)
  v:stepSimulation(STEP, 0, STEP)
  local w = dial.body:getAngularVelocity().z
  MOTOR_SIGN = (w >= 0) and 1 or -1
  dial.body:setCenterOfMassTransform(keep)
  dial.body:setAngularVelocity(btVector3(0, 0, 0))
  dial.body:setLinearVelocity(btVector3(0, 0, 0))
  letGo()
  measured = true
end

v:preSim(function(N)
  if holdPre() then return end
  if not measured then measureMotor() end
  if restPre() then return end
  setFrictions()
  stepOnce()
  for k = 1, NSTEPS - 1 do v:stepSimulation(STEP, 0, STEP); stepOnce() end
end)
local started = false
local TRACE = os.getenv("LK_TRACE")
v:postSim(function(N)
  shown.w.tick()
  frame = frame + 1
  readAll()
  if TRACE and job and (job.to or job.open) and math.abs(L.centred(Dnow - L.OPEN_AT)) < 8 then
    local e = gateOffsets()       -- (each frame near the notch: where everything is)
    print(string.format("T f%d dial %.2f fence fallen %.3f mm, bolt %.3f mm, gates %+.2f %+.2f %+.2f",
      frame, L.wrap(Dnow), fenceFall(), boltAt(), e[1], e[2], e[3]))
  end
  follow()
  showFingers()
  slateLive()
  if holdNow then return end
  if not started then
    started = true
    if (os.getenv("LK_TOUR") or "1") ~= "0" then tourStart() end
  end
  stepJob(FRAME_DT)
  if not resting then EAR.listen(FRAME_DT) end
  SC.next()
  tourNext()
  restPost()
end)

-- ---------------------------------------------------------------------
-- keys, help, hover
-- ---------------------------------------------------------------------
local entry = ""
local function showEntry()
  local t = entry .. string.rep("_", 6 - #entry)
  showGlyphs(slate.try, t:sub(1, 2) .. "-" .. t:sub(3, 4) .. "-" .. t:sub(5, 6))
end
local function stopTour() touring = nil; cracker = nil end
local function busy() return not idle() end
for d = 0, 9 do
  v:addShortcut(tostring(d), function()
    stopTour()
    if #entry < 6 then entry = entry .. d end
    showEntry()
    show(slate.say, SAFE and "say-ready-safe" or "say-ready")
  end)
end
v:addShortcut("Backspace", function() entry = entry:sub(1, -2); showEntry() end)
local function enter()
  if busy() then return end
  stopTour()
  if #entry ~= 6 then print("  (six figures: 31 72 46, then Return)"); return end
  local c = { tonumber(entry:sub(1, 2)), tonumber(entry:sub(3, 4)), tonumber(entry:sub(5, 6)) }
  entry = ""
  try(c)
end
v:addShortcut("Return", enter)
v:addShortcut("Enter", enter)
v:addShortcut("L", function() if not busy() then stopTour(); push({ to = Dnow + 1 }) end end)
v:addShortcut("R", function() if not busy() then stopTour(); push({ to = Dnow - 1 }) end end)
v:addShortcut("Space", function()
  if busy() then return end
  stopTour()
  push({ say = "open", waitS = 0.6 })
  push({ open = true, done = function(stopped)
    local open = boltAt() > G.BOLT_TRAVEL - 1
    show(slate.say, open and "say-opened" or "say-locked")
    print(string.format("  %s (the dial %s at %.1f)", open and "OPEN" or "LOCKED", stopped and "stopped" or "turned on", L.wrap(Dnow)))
  end })
end)
v:addShortcut("C", function() if not busy() then stopTour(); close() end end)
if SAFE then
  v:addShortcut("F", function()
    if busy() then return end
    stopTour()
    SC.fresh()
    cracker = coroutine.create(function()
      local gap, mgap = SC.contacts(true)
      print(string.format("  the contact points felt: the gap %s (the model %.3f)", gap and string.format("%.3f", gap) or "not felt", mgap))
    end)
  end)
end
v:addShortcut("T", function() tourStart() end)
v:addShortcut("M", function() viewOn("dial") end)
v:addShortcut("G", function() viewOn("gates") end)
if not hallPath then
  local MANUAL = dofile(DIR .. "../../lib/open-manual.lua")
  for _, k in ipairs({ "H", "F1" }) do v:addShortcut(k, function() MANUAL.open(DIR, "the combination lock's manual") end) end
end
pcall(function() v:onLeave(function() viewOff(false) end) end)
v:onParamChanged(function(N, name, value)
  if name == "speed" then applyTiming() end
end)
pcall(function()
  local h = {
    SAFE and "THE COMBINATION LOCK: THE SAFECRACKER'S WAY  (Babbage's Hall)" or "THE COMBINATION LOCK  (Babbage's Hall)",
    "KEYS: 0-9 a combination, Return dial it; Backspace a figure off; L, R the dial a number left, right; Space right until it stops;",
    "C close; T " .. (SAFE and "the safecracker's tour; F feel the contact points" or "the tour") .. "; M close to the dial, G to the gates (again: back)",
    "",
    SAFE and "  T  the safecracker's tour: graph the contact points, find the numbers, open it" or "",
    SAFE and "  F  feel the contact points, the wheels where they are (listen: a click each way)" or "",
    "KEYS",
    "  0 - 9  a combination, six figures (31 72 46); Return dials it and tries to open",
    "  Backspace  a figure off      L, R  the dial one number left, right",
    "  Space  right until the dial stops      C  close (left two turns)      T  the tour",
    "  M  the camera close to the dial      G  close to the gates; again: back",
    "  H  the manual (MANUAL.pdf, in your PDF viewer)",
    "",
    "Three wheels turn loose behind the cam; a pin in each makes it carry the",
    "next after nearly a turn. Left four times to the first number picks all",
    "three up and leaves wheel 1 there; right three times to the second leaves",
    "wheel 2; left twice to the third, wheel 3. If every gate is then under the",
    "fence, it falls into the cam's notch, and turning right draws the bolt.",
    "The lock is set to " .. L.text(COMBO[1], COMBO[2], COMBO[3]) .. "; a number one off still opens it.",
    "",
    "The wheels, the cam, the fence and the bolt are bodies, and every push is a",
    "contact. The hand turning the dial and the slate are the script's.",
  }
  v:setHelpText(table.concat(h, "\n"))
end)
if v.onHover then
  local KEY = {}
  if objectKey then
    KEY[objectKey(camObj)] = "the drive cam, on the spindle: its pin carries wheel 3; its notch takes the fence"
    for _, m in ipairs(dialRiders) do KEY[objectKey(m)] = "the dial: 100 numbers; turning it left brings higher numbers to the index" end
    for i, w in ipairs(wheels) do
      local s = string.format("wheel %d: it holds the %s number; its gate is the notch with the red line", i, ({ "first", "second", "third" })[i])
      KEY[objectKey(w.obj)] = s
      for _, m in ipairs(w.riders) do KEY[objectKey(m)] = s end
    end
    KEY[objectKey(leverObj)] = "the lever, pivoted on the bolt; a spring on its pin presses the fence down onto the cam"
    KEY[objectKey(rodObj)] = "the fence: a steel rod across the three wheels' rims and the cam"
    KEY[objectKey(boltObj)] = "the bolt: thrown into the keeper, the door is locked"
    KEY[objectKey(keeperObj)] = "the keeper, on the door's frame: the bolt goes into it"
    KEY[objectKey(standObj)] = "the front standard (the door): the dial's bearing, and the index at its top"
    KEY[objectKey(slateObj)] = SAFE and "the slate (the script's): what the safecracker has found, the contact points felt, and a graph of the gap between them"
      or "the slate (the script's): the combination tried, the dial, and where each gate stands from the fence"
    KEY[objectKey(fingersObj)] = "the operator's fingers (the script's)"
  end
  v:onHover(function(N, obj, x, y, z)
    local k = objectKey and objectKey(obj)
    local s = k and KEY[k]
    if not s then return nil end
    local e = gateOffsets()
    return s .. string.format("\nThe dial reads %.1f. The gates from the fence: %+.1f, %+.1f, %+.1f numbers. The bolt is %s.",
      L.wrap(Dnow), e[1], e[2], e[3], boltAt() > G.BOLT_TRAVEL - 1 and "drawn back: open" or "out: locked")
  end)
end

common.setCamera(P(-137, 391, 411), P(-35, 100, -15))   -- (1.2 times further back than it was, a little higher: the slate, to the hall's standard for lettering, needs the room)
holdStart()
