--
-- Schickard's calculating clock -- Babbage's Hall
--
-- The adding machine of Wilhelm Schickard's calculating clock (Tübingen,
-- 1623), six digits, with his carry: the first machine that carried by
-- itself. Each digit is a wheel of ten teeth with a dial in front; on its
-- axle, in a plane of its own, ONE more tooth. As the digit goes from 9 to
-- 0, that single tooth pushes an intermediate wheel round by a tenth of a
-- turn, and the intermediate wheel, meshing with the next digit, turns it
-- on by one -- the same way round. Going back (subtracting) it borrows the
-- same way. Past the last digit the single tooth swings a lever that rings
-- a bell: the machine has overflowed.
--
-- The single tooth does the carrying with the hand's own push, and every
-- digit it carries into must turn with it: 999,999 + 1 turns all six at
-- once, each faster than the one before it, and the hand feels them all.
-- Schickard warned of a tooth set wrong pushing the next digit on twice;
-- Bölter, who rebuilt the adder, found a carry over more than three places
-- hard to push through by hand. Here the hand is strong (see the slate's
-- PUSH), and the tooth's length is set within the narrow range that
-- carries once, every time (FINDINGS.md).
--
-- DRIVING IT: the hand turns the chosen dial on (or back) by n
--   , .   choose the wheel to the left / right (a brass mark below it)
--   1 to 9  turn it on by that much (subtracting: back)
--   -  +    the keys subtract / add from now on
--   T     the tour (it starts with it)
--   Y     the part of the tour shown last, again, on its own
--   N     the tour's next part, on its own
--   R     set it back to 000000
--   Z     slow motion (1/4) <-> real time
--   M     close up, from in front, on the works
--   F1    the manual (MANUAL.pdf) in the PDF viewer
--
-- WAYS (SK_WAY): add (the tour adds: 7, + 8, + 85, + 900), subtract (the
-- tour takes away from 1,000), overflow (999,999 + 1, the bell, and back).
--
-- PHYSICS: the digits' wheels, single teeth, the intermediates' pins and
-- the detents' noses are the printed parts' own primitives
-- (lib/schickard-geometry.lua); the single tooth pushes the pins only by
-- contact. A digit is turned by a hand (a motor steered to where the keys
-- put it, 0.3 turns a second, its grip up to 10 N m, far more than a
-- finger's); between turns its detent holds it, a PLA
-- leaf with a ball nose (a body on a hinge at the leaf's root, turned back
-- by the leaf's own stiffness). Each intermediate wheel's mesh with the
-- next digit is held as gears hold it, 1:1 and opposite (a gear constraint
-- and a stiff spring between their angles; their teeth are drawn, not
-- collided: their play made a six-digit carry unreliable -- FINDINGS.md).
-- A spring washer's friction (0.5 N cm) on every axle. 2400 steps a
-- second, 200 solver iterations.
--
-- Units: centimetres, kilograms, seconds.
-- Headless: SK_WAY, SK_TOUR=0 (no tour), SK_PART=n (part n of the tour
-- alone), SK_FRICTION, SK_RATE (the hand's speed, turns a second), SK_RT
-- (the single tooth's length, cm); the tour prints RESULT schickard <way>
-- tour: PASS or FAIL (a part alone: RESULT schickard <way> part n: ...).
--

local common = require "common"
local function envnum(n, d) return tonumber(os.getenv(n) or "") or d end
local WAY = os.getenv("SK_WAY") or "add"
if WAY ~= "subtract" and WAY ~= "overflow" then WAY = "add" end

-- ---------------------------------------------------------------------
-- this exhibit's folder; its geometry; the parts file by its full path
-- ---------------------------------------------------------------------
local DIR
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/Schickard/" }) do
  local f = io.open(d .. "lib/schickard-geometry.lua", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "Schickard's clock: can't find its folder")
local G = dofile(DIR .. "lib/schickard-geometry.lua")
if os.getenv("SK_RT") then G.RTOOTH = tonumber(os.getenv("SK_RT")) end
local ND = G.ND
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end

-- the bell: its lever where a seventh intermediate wheel would be; the arm
-- hangs down BELL_ARM; the bell where the hammer meets it, BELL_SWING on
local BELL_ARM = 3.4
local BX, BY = G.inter(ND - 1)
local BELL_AT
do
  local a = math.rad(-90 - G.BELL_SWING) - (0.4 + 0.9) / BELL_ARM
  BELL_AT = { BX + BELL_ARM * math.cos(a), BY + BELL_ARM * math.sin(a) }
end

-- geometry.scad: the primitives, for OpenSCAD (written from the geometry,
-- so the printed parts and the simulation's are the same)
local function scadPrims(P)
  local out = {}
  for _, p in ipairs(P) do
    if p[1] == "hull" then
      local pts = {}
      for _, q in ipairs(p[2]) do pts[#pts + 1] = string.format("[%.4f,%.4f,%.4f]", q[1], q[2], q[3]) end
      out[#out + 1] = string.format('["hull",[%s]]', table.concat(pts, ","))
    else
      out[#out + 1] = string.format('["sphere",%.4f,%.4f,%.4f,%.4f]', p[2], p[3], p[4], p[5])
    end
  end
  return "[" .. table.concat(out, ",\n  ") .. "]"
end
local function writeGeometry(path)
  local f = assert(io.open(path, "w"))
  f:write("// made by schickard.lua from lib/schickard-geometry.lua: do not edit (cm, but where it says mm)\n")
  f:write(string.format("ND = %d;\nSP = %s;\nSTEP = %s;\nMY = %s;\n", ND, G.S, G.STEP, G.MY))
  f:write(string.format("ZM = [%s, %s];\nZP = [[%s, %s], [%s, %s]];\n", G.ZM[1], G.ZM[2], G.ZP[1][1], G.ZP[1][2], G.ZP[2][1], G.ZP[2][2]))
  f:write("DIGIT_A = " .. scadPrims(G.digit(0)) .. ";\n")
  f:write("DIGIT_B = " .. scadPrims(G.digit(1)) .. ";\n")
  f:write("INTER_WHEEL = " .. scadPrims(G.wheel(G.interPhase(0), G.ZM[1], G.ZM[2])) .. ";\n")
  f:write("PINS_A = " .. scadPrims(G.pins(0)) .. ";\n")
  f:write("PINS_B = " .. scadPrims(G.pins(1)) .. ";\n")
  f:write("BELL_PINS = " .. scadPrims(G.pins(ND - 1, 2)) .. ";\n")
  f:write(string.format("BELL_ARM = %.4f;\nBELL_AT = [%.4f, %.4f];\nBELL_LEVER = [%.4f, %.4f];\n", BELL_ARM, BELL_AT[1], BELL_AT[2], BX, BY))
  local I, R, N, D = {}, {}, {}, {}
  for i = 0, ND - 2 do local x, y = G.inter(i); I[#I + 1] = string.format("[%.4f,%.4f]", x, y); R[#R + 1] = "0" end
  for i = 0, ND - 1 do
    local nose, root = G.detent(i)
    N[#N + 1] = string.format("[%.4f,%.4f,%.4f]", nose[2], nose[3], nose[4])
    D[#D + 1] = string.format("[%.4f,%.4f,%.4f]", root.x, root.y, root.z)
  end
  f:write("INTERS = [" .. table.concat(I, ",") .. "];\nINTER_ROT = [" .. table.concat(R, ",") .. "];\n")
  f:write("DETENT_NOSES = [" .. table.concat(N, ",") .. "];\nDETENT_ROOTS = [" .. table.concat(D, ",") .. "];\n")
  local _, root = G.detent(0)
  local nose = G.detent(0)
  f:write(string.format("NOSE_R = %s;\nLEAF_T = %s;\nLEAF_W = %s;\nLEAF_DX = %.4f;\nLEAF_DY = %.4f;\n", G.NOSE_R, G.LEAF_T, G.LEAF_W,
                        root.x - nose[2], root.y - nose[3]))
  f:write("LEAF_UP = 4.5;        // mm: the leaf's underside above the nose's centre (clear of the teeth' tips)\n")
  f:write("HANG_TOP = 44;        // mm: the hangers reach the front plate above the single teeth's reach\n")
  f:close()
end
do
  local path = DIR .. "parts/geometry.scad"
  local f = io.open(path, "r")
  if f then f:close() end
  if not f or os.getenv("SK_EXPORT") then writeGeometry(path); print("SCHICKARD: wrote " .. path) end
end

local SCAD
do
  local path = DIR .. "parts/schickard.scad"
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
-- (bpp keeps each OpenSCAD part by the text asked for, not by what the files
-- say: a checksum of them in the text makes a changed file count as new)
local function checksum(paths)
  local sum = 0
  for _, path in ipairs(paths) do
    local f = io.open(path, "rb")
    if f then
      local data = f:read("*a"); f:close()
      for i = 1, #data do sum = (sum * 31 + data:byte(i)) % 2147483647 end
      sum = (sum + #data) % 2147483647
    end
  end
  return sum
end
local SCAD_SUM = checksum({ SCAD, (SCAD:gsub("schickard%.scad$", "geometry.scad")) })
local function part(call, solid)
  local m = OpenSCAD("// " .. SCAD_SUM .. "\ninclude <" .. SCAD .. ">\nscale(0.1) " .. call .. ";\n", 0, false)
  if not solid then m.collides = false end
  return m
end

-- ---------------------------------------------------------------------
-- sliders, timing, the pause at every start
-- ---------------------------------------------------------------------
v:addParam("friction", envnum("SK_FRICTION", 0.3), 0.15, 0.45, 0.05, "tooth on pin, nose on teeth (0.15 to 0.45 checked)")
v:addParam("speed", 1, 0.05, 2, 0.05, "simulated seconds per real second (Z: 1/4 <-> 1)")
v:addParam("turn rate", envnum("SK_RATE", 0.3), 0.15, 0.3, 0.05, "how fast the hand turns a dial, turns a second (0.15 to 0.3 checked)")
local HZ = 2400
local STEP_DT, NSTEPS, FRAME_DT = 1 / HZ, HZ / 60, 1 / 60
local function applyTiming()
  local speed = v:getParam("speed")
  NSTEPS = math.max(1, math.floor(HZ * speed / 60 + 0.5))
  FRAME_DT = speed / 60
  STEP_DT = FRAME_DT / NSTEPS
  v.animationPeriod = 16
  common.setTiming(STEP_DT, 0, STEP_DT)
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
pcall(function() v:setSolverIterations(200) end)

-- ---------------------------------------------------------------------
-- the table; the machine on it (its frame: the units' axle at MO)
-- ---------------------------------------------------------------------
local ident = btQuaternion(0, 0, 0, 1)
local MO = btVector3(17, 8.3, 0)            -- (the units' axle, above the table top at y = 0: the base's foot 8.2 below it)
local function W(x, y, z) return btVector3(MO.x + x, MO.y + y, MO.z + (z or 0)) end
local function qz(deg) return btQuaternion(btVector3(0, 0, 1), math.rad(deg)) end

local TABLE
do
  local path, f = DIR .. "../../lib/exhibit-table.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  TABLE = f()
end
TABLE.build(45, 6, { x = -0.7, z = 0, floor = 300 })   -- (the frame: x -22.9 to 21.5, z -2.7 to 2.7)

local frame = part("frame()")
frame.col = "#3a2a1a"
pcall(function() frame.transparency = 0.85 end)         -- (to see the works through it)
v:add(frame)
frame.trans = btTransform(ident, MO)
local pointers = part("pointers()")
pointers.col = "#d4af37"
v:add(pointers)
pointers.trans = btTransform(ident, MO)
local bell = part("bell()")
bell.col = "#c9a227"
v:add(bell)
bell.trans = btTransform(ident, MO)

local anchor = Cube(0.01, 0.01, 0.01, 0)     -- (only for the hinges to hold to: too small to see)
anchor.collides = false
v:add(anchor)
anchor.trans = btTransform(ident, btVector3(0, 0, 0))

-- ---------------------------------------------------------------------
-- bodies from primitives, each in its own frame (its axle, or for a
-- detent its nose, at the origin)
-- ---------------------------------------------------------------------
local MARGIN = 0.005
local function shapeOf(p, dx, dy, dz)
  local s
  if p[1] == "sphere" then
    s = btSphereShape(p[5])
  else
    s = btConvexHullShape()
    for _, q in ipairs(p[2]) do s:addPoint(btVector3(q[1] - (dx or 0), q[2] - (dy or 0), q[3] - (dz or 0)), false) end
    s:recalcLocalAabb()
    s:setMargin(MARGIN)
  end
  return s
end
local function compound(P)
  local c = btCompoundShape(true)
  for _, p in ipairs(P) do c:addChildShape(btTransform(ident, btVector3(0, 0, 0)), shapeOf(p)) end
  return c
end
local function newBody(shape, m, I, pos, q, visual, col)
  local tr = btTransform(q or ident, pos)
  local body = btRigidBody(m, btDefaultMotionState(tr), shape, btVector3(I[1], I[2], I[3]))
  local o = visual
  o.body = body
  o.col = col
  v:add(o)
  o.trans = tr
  body:setCenterOfMassTransform(tr)
  body:setActivationState(4)
  pcall(function() body:setDamping(0, 0.05) end)
  return body, o
end
local function hingeAt(body, pos)
  local h = btHingeConstraint(anchor.body, body, btTransform(ident, pos), btTransform(ident, btVector3(0, 0, 0)))
  v:addConstraint(h)
  return h
end

-- the digits
local digits = {}
for i = 0, ND - 1 do
  local pos = W(G.xd(i), 0, 0)
  local body, o = newBody(compound(G.digit(i)), G.DIGIT_MASS, { G.DIGIT_I, G.DIGIT_I, G.DIGIT_I }, pos, nil,
                          part("digit(" .. (i % 2 == 1 and "true" or "false") .. ")", true), "#c8a456")
  local h = hingeAt(body, pos)
  pcall(function() h:enableForces() end)          -- (for the hand's push: see the slate)
  digits[i] = { body = body, hinge = h, obj = o, pos = pos }
end
-- each digit's dial, drawn apart so its numbers can be dark on a light face
local dials = {}
for i = 0, ND - 1 do
  for _, d in ipairs({ { "dial(false)", "#efe6cf" }, { "dialNumbers()", "#1e1812" } }) do
    local m = part(d[1])
    m.col = d[2]
    v:add(m)
    m.trans = btTransform(ident, digits[i].pos)
    dials[#dials + 1] = { obj = m, i = i }
  end
end

-- the intermediate wheels: their pins collide; their teeth are drawn (see PHYSICS)
local inters = {}
for i = 0, ND - 2 do
  local x, y = G.inter(i)
  local pos = W(x, y, 0)
  local body, o = newBody(compound(G.pins(i)), G.INTER_MASS, { 0.015, 0.015, G.INTER_I }, pos, nil,
                          part("inter(" .. (i % 2 == 1 and "true" or "false") .. ")", true), "#a8812f")
  local h = hingeAt(body, pos)
  -- held to the next digit as gears hold it: their speeds by a gear
  -- constraint (1:1, opposite), their angles by a stiff spring (in steer)
  local g = btGearConstraint(body, digits[i + 1].body, btVector3(0, 0, 1), btVector3(0, 0, 1), 1)
  v:addConstraint(g)
  inters[i] = { body = body, hinge = h, gear = g, pos = pos }
end
-- the bell's lever: two pins, the hammer on its arm; a hair spring centres it
local bellLever
do
  local pos = W(BX, BY, 0)
  local body = newBody(compound(G.pins(ND - 1, 2)), 0.006, { 0.008, 0.008, 0.012 }, pos, nil, part("bellLever()", true), "#a8812f")
  bellLever = { body = body, hinge = hingeAt(body, pos), pos = pos }
end

-- the detents: each a nose on a hinge at its leaf's root; the leaf's
-- stiffness turns it back (in steer). Drawn with its leaf and stem.
local detents = {}
local DET_K = G.detentStiffness()
for i = 0, ND - 1 do
  local nose, root = G.detent(i)
  local pos = W(nose[2], nose[3], nose[4])
  local body = newBody(btSphereShape(G.NOSE_R), G.DET_MASS, { G.DET_I, G.DET_I, G.DET_I }, pos, nil, part("detent()", true), "#ddd3b8")
  pcall(function() body:setDamping(0, 0.5) end)
  local h = btHingeConstraint(anchor.body, body, btTransform(ident, W(root.x, root.y, root.z)),
                              btTransform(ident, btVector3(root.x - nose[2], root.y - nose[3], 0)))
  v:addConstraint(h)
  detents[i] = { body = body, hinge = h, rest = btTransform(ident, pos) }
end
pcall(function() v.showConstraints = false end)

local function applyFriction()
  local f = v:getParam("friction")
  for i = 0, ND - 1 do digits[i].body:setFriction(f); detents[i].body:setFriction(f) end
  for i = 0, ND - 2 do inters[i].body:setFriction(f) end
  bellLever.body:setFriction(f)
end
applyFriction()

-- ---------------------------------------------------------------------
-- angles and readings
-- ---------------------------------------------------------------------
-- (a body's turn about z, counterclockwise as you see it, unwrapped)
local function angleOf(b)
  local q = b:getCenterOfMassTransform():getRotation()
  local a = q:getAngle(); local k = q:getAxis()
  return (k.z >= 0 and a or -a)
end
local function track(o)
  local a = angleOf(o.body)
  if not o.last then o.acc, o.last = a, a end
  local d = a - o.last; d = atan2(math.sin(d), math.cos(d))
  o.acc = o.acc + d; o.last = a
  return o.acc
end
local function value(i) return track(digits[i]) / math.rad(G.STEP) end
local function shown(i) return math.floor(value(i) + 0.5) % 10 end
local function number()
  local n = 0
  for i = ND - 1, 0, -1 do n = 10 * n + shown(i) end
  return n
end

-- ---------------------------------------------------------------------
-- the hand; the detents; the meshes; the friction; the bell's spring
-- ---------------------------------------------------------------------
local GRIP = envnum("SK_GRIP", 1000) * 100     -- (N cm -> kg cm^2 / s^2)
local TIE_K, TIE_C = 2e5, 200                  -- (the meshes' spring: per radian, per radian a second)
local FRIC = 0.5 * 100                         -- (each axle's spring washer, N cm)
local BELL_K, BELL_C = 300, 2                  -- (the bell lever's hair spring)
local hand, handTarget, handN = nil, nil, 0      -- the digit the hand is turning, and to where (in units, unwrapped)
local push, pushMax = 0, 0                     -- the hand's push now and the most in this move (kg cm^2 / s^2)
local function brake(b, I)
  local w = b:getAngularVelocity().z
  b:applyTorque(btVector3(0, 0, math.max(-FRIC, math.min(FRIC, -w * I / STEP_DT))))
end
local function steer()
  local rate = v:getParam("turn rate") * 2 * math.pi
  for i = 0, ND - 1 do
    local d = digits[i]
    if hand == i then
      local err = (handTarget - value(i)) * math.rad(G.STEP)
      -- (Bullet's hinge turns clockwise as you see it: the other way)
      d.hinge:enableAngularMotor(true, -math.max(-rate, math.min(rate, 10 * err)), GRIP * STEP_DT)
    else
      d.hinge:enableAngularMotor(false, 0, 0)          -- (free: its detent holds it)
    end
  end
  for i = 0, ND - 2 do
    local it, dn = inters[i], digits[i + 1]
    local e = track(it) + track(dn)                     -- (zero when meshed: they turn opposite ways)
    local w = it.body:getAngularVelocity().z + dn.body:getAngularVelocity().z
    local tq = -(TIE_K * e + TIE_C * w) / 2
    it.body:applyTorque(btVector3(0, 0, tq)); dn.body:applyTorque(btVector3(0, 0, tq))
  end
  for i = 0, ND - 1 do brake(digits[i].body, G.DIGIT_I) end
  for i = 0, ND - 2 do brake(inters[i].body, G.INTER_I) end
  -- each detent's leaf pushes its nose back in (about its root, to the right)
  for i = 0, ND - 1 do
    local dt = detents[i]
    dt.body:applyTorque(btVector3(0, 0, DET_K * (dt.hinge:getHingeAngle() + G.DET_PRE)))
  end
  local bl = bellLever.body
  bl:applyTorque(btVector3(0, 0, -BELL_K * track(bellLever) - BELL_C * bl:getAngularVelocity().z))
end

-- setting it to a number: every wheel put where it would be
local function setTo(n)
  local vals = {}
  for i = 0, ND - 1 do vals[i] = math.floor(n / 10 ^ i) % 10 end
  local function put(o, pos, deg)
    local b = o.body
    b:setCenterOfMassTransform(btTransform(qz(deg), pos))
    b:setLinearVelocity(btVector3(0, 0, 0)); b:setAngularVelocity(btVector3(0, 0, 0))
    o.last, o.acc = nil, nil
  end
  for i = 0, ND - 1 do put(digits[i], digits[i].pos, G.STEP * vals[i]) end
  for i = 0, ND - 2 do put(inters[i], inters[i].pos, -G.STEP * vals[i + 1]) end
  put(bellLever, bellLever.pos, 0)
  for i = 0, ND - 1 do
    local b = detents[i].body
    b:setCenterOfMassTransform(detents[i].rest)
    b:setLinearVelocity(btVector3(0, 0, 0)); b:setAngularVelocity(btVector3(0, 0, 0))
  end
  -- (the trackers from the angles just set: digits by their value, wheels by theirs)
  for i = 0, ND - 1 do digits[i].acc, digits[i].last = math.rad(G.STEP * vals[i]), angleOf(digits[i].body) end
  for i = 0, ND - 2 do inters[i].acc, inters[i].last = -math.rad(G.STEP * vals[i + 1]), angleOf(inters[i].body) end
  bellLever.acc, bellLever.last = 0, angleOf(bellLever.body)
  hand, handTarget = nil, nil
end

-- ---------------------------------------------------------------------
-- the slate behind the machine: what the console says (the exhibit's, not
-- printed). Its line of what is happening; what it reads, what the hand is
-- doing, and the hand's push, live. Sized to the hall's standard for
-- lettering (HANDOFF.md section 6, step 8; tools/text-sizes.py), square to
-- the camera's look so its rows read alike.
-- ---------------------------------------------------------------------
local SLATE
do
  local SIGN = dofile(DIR .. "../../lib/slate-sign.lua")
  local function pic(name)
    local p = DIR .. "slate/" .. name .. ".png"
    if hallPath then p = hallPath(p) end
    return p
  end
  local K = 0.6                                -- (the board's scale: the hall's lettering standard, measured)
  local Wd, H = 36 * K, 20.2 * K
  local s = SIGN.new { at = btVector3(-1, 14.5, -7), turn = 0, lean = 22, w = Wd, h = H, pic = pic, lib = DIR .. "../../lib/" }
  s.say = s.tile(24 * K, 4.5 * K, 0, H - 0.3 * K - 2.25 * K, "say-ready")
  s.hold(s.say)
  local GH = 4.8 * K
  local GW, GN, D = GH * 100 / 130, GH * 50 / 130, 5.0 * K
  local L0 = -Wd / 2 + 0.5 * K
  local top = H - (0.3 + 4.5 + 0.1) * K
  local y1, y2, y3 = top - D / 2, top - 1.5 * D, top - 2.5 * D
  local LW, LH = 12.0 * K, 2.9 * K
  local X = L0 + LW + 0.3 * K
  s.tile(LW, LH, L0 + LW / 2, y1, "label-reads")
  s.reads = s.glyphs(6, X, y1, GW, GN, GH)
  s.tile(LW, LH, L0 + LW / 2, y2, "label-hand")
  s.hand = s.glyphs(2, X, y2, GW, GN, GH)
  s.at_ = s.tile(14.5 * K, LH, X + 2 * GW + 0.6 * K + 7.25 * K, y2, "label-at-none")
  s.tile(LW, LH, L0 + LW / 2, y3, "label-push")
  s.push = s.glyphs(4, X, y3, GW, GN, GH)
  s.tile(7.0 * K, LH, X + 4 * GW + 0.6 * K + 3.5 * K, y3, "label-ncm")
  s.number(s.reads, "000000")                  -- (what it reads, from the first frame: text-sizes.py measures it)
  SLATE = s
end
local WHEEL = { [0] = "the units", "the tens", "the hundreds", "the thousands", "the ten thousands", "the hundred thousands" }
local AT = { [0] = "units", "tens", "hundreds", "thousands", "tenthousands", "hundredthousands" }
local function slateHand(i, n)                 -- (what the hand is doing, to which wheel; nil: nothing)
  SLATE.number(SLATE.hand, n and ((n < 0 and "-" or "+") .. tostring(math.abs(n))) or "")
  SLATE.show(SLATE.at_, i and ("label-at-" .. AT[i]) or "label-at-none")
end
local function say(name) SLATE.show(SLATE.say, "say-" .. name) end

-- ---------------------------------------------------------------------
-- the tours, one for each way
-- ---------------------------------------------------------------------
local TOURS = {
  add = { start = 0,
    { moves = { { 0, 7 } }, want = 7, say = "add1", text = "turn the units on by 7" },
    { moves = { { 0, 8 } }, want = 15, say = "add2", text = "add 8: the units pass 9, their single tooth carries one to the tens" },
    { moves = { { 0, 5 }, { 1, 8 } }, want = 100, say = "add3", text = "add 85: 5 on the units (a carry), 8 on the tens (a carry)" },
    { moves = { { 2, 9 } }, want = 1000, say = "add4", text = "add 900: the hundreds pass 9 and carry" } },
  subtract = { start = 1000,
    { moves = { { 0, -1 } }, want = 999, say = "sub1", text = "take away 1: the units borrow, the tens and hundreds too" },
    { moves = { { 0, -9 }, { 1, -9 } }, want = 900, say = "sub2", text = "take away 99: 9 off the units, 9 off the tens" },
    { moves = { { 0, -5 }, { 1, -8 } }, want = 815, say = "sub3", text = "take away 85: a borrow from the hundreds" } },
  overflow = { start = 999999,
    { moves = { { 0, 1 } }, want = 0, bell = true, say = "over1", text = "999,999 + 1: all six carry at once, and the bell rings" },
    { moves = { { 0, -1 } }, want = 999999, say = "over2", text = "take 1 away: all six borrow, back to 999,999" } },
}
local TOUR = TOURS[WAY]
local tour = (os.getenv("SK_TOUR") or "1") ~= "0" and 1 or nil
local queue = {}                               -- moves still to make: { digit, steps }
local fails, wait, started = 0, 0, false
local rang = false                             -- the bell rang during this step
local subtracting = (WAY == "subtract")
local only = false                            -- (Y or N: one part of the tour alone, then stop)
local lastPart = 0                             -- (the part of the tour shown last)
local function tourStep()
  local s = TOUR[tour]
  lastPart = tour
  print(s.text)
  say(s.say)
  rang = false
  for _, m in ipairs(s.moves) do queue[#queue + 1] = { m[1], m[2] } end
end
-- one part of the tour on its own, from the number it starts at: Y the part
-- shown last (or showing) again, N the next part (after the last: the first)
local function tourPart(k)
  queue = {}
  setTo(k == 1 and TOUR.start or TOUR[k - 1].want)
  tour, only, fails, started, wait, pushMax = k, true, 0, true, 0, 0
  holdStart()
  print(string.format("\nthe tour, part %d of %d", k, #TOUR))
  tourStep()
end
local PART = tonumber(os.getenv("SK_PART") or "")   -- (headless: that part of the tour alone)
if PART and not TOUR[PART] then PART = nil end
if PART then tour = nil end
if tour then print("\nSCHICKARD'S CALCULATING CLOCK -- the tour (" .. WAY .. ")") end

-- ---------------------------------------------------------------------
-- at rest: once the hand has nothing to do and nothing has moved for
-- REST_S, the simulation stops stepping (SK_REST=0: never rest)
-- ---------------------------------------------------------------------
local restBodies = {}
for i = 0, ND - 1 do restBodies[#restBodies + 1] = digits[i].body; restBodies[#restBodies + 1] = detents[i].body end
for i = 0, ND - 2 do restBodies[#restBodies + 1] = inters[i].body end
restBodies[#restBodies + 1] = bellLever.body
local REST_S, REST_W = 0.5, 0.02
local REST_ON = os.getenv("SK_REST") ~= "0"
local restFor, resting = 0, false
local function fastest()
  local mw = 0
  for _, b in ipairs(restBodies) do mw = math.max(mw, b:getAngularVelocity():length(), b:getLinearVelocity():length()) end
  return mw
end
local function restPre()
  if not resting then return false end
  if hand ~= nil or #queue > 0 then resting, restFor = false, 0; applyTiming(); return false end
  v.timeStep = 0
  return true
end
local function restPost()
  if resting then return end
  if hand ~= nil or #queue > 0 then restFor = 0; return end
  if fastest() < REST_W then restFor = restFor + FRAME_DT else restFor = 0 end
  if REST_ON and restFor >= REST_S then resting = true; v.timeStep = 0 end
end

-- the dials and the detents' leaves go round with their bodies
local function moveDials()
  for _, d in ipairs(dials) do d.obj.trans = digits[d.i].body:getCenterOfMassTransform() end
end

-- its sounds (lib/sounds.lua), from the physics: a detent's nose dropping
-- into its gap (a tick: the hall's clock tick and tock, from a recording), the single tooth catching a pin (a brass click: the pins'
-- wheel jumping from still), and the bell (make-sounds.py) when the hammer
-- reaches it; each as loud as the jump. In the hall, heard only while
-- you're at the clock.
local SOUNDS = dofile(DIR .. "../../lib/sounds.lua")
local snd = SOUNDS.new(v, { lib = DIR .. "../../", own = DIR })
snd:load("tick", { "sounds/tick.wav", "sounds/tock.wav" })
snd:load("click", { "sounds/brass-click-1.wav", "sounds/brass-click-2.wav", "sounds/brass-click-3.wav" })
snd:load("bell", "own:sounds/bell.wav")
local SND_CAL = os.getenv("SK_SNDCAL") == "1"
local DET_FULL = 12                         -- (a nose falling at this, rad/s about the leaf's root, ticks its loudest)
local PIN_AT, PIN_FULL = 7, 20               -- (the pins' wheel's speed jump, rad/s: heard from, loudest at this much more)
local simT = 0
local function listen()
  -- a detent drops: its nose, lifted over a tooth (the hinge past 0.1 rad),
  -- falls back into the gap (past 0): a tick, as loud as it falls fast
  for i = 0, ND - 1 do
    local dt = detents[i]
    local a = dt.hinge:getHingeAngle()
    if a > 0.1 then dt.lifted = true
    elseif dt.lifted and a < 0 then
      dt.lifted = false
      local w = math.abs(dt.body:getAngularVelocity().z)
      if SND_CAL then print(string.format("CAL detent %d %.2f", i, w)) end
      snd:play("tick", 0.15 + 0.85 * math.min(1, w / DET_FULL))
    end
  end
  for i = 0, ND - 2 do                       -- (a pin caught: its wheel jumps into motion)
    local w = math.abs(inters[i].body:getAngularVelocity().z)
    local j = snd:jump("i" .. i, w, SND_CAL and 0.5 or PIN_AT)
    if j then
      if SND_CAL then print(string.format("CAL pins %d %.2f", i, j)) end
      snd:play("click", (j - PIN_AT) / PIN_FULL)
    end
  end
end

v:preSim(function(N)
  if holdPre() then return end
  if restPre() then return end
  for k = 1, NSTEPS do
    steer()
    if k < NSTEPS then v:stepSimulation(STEP_DT, 0, STEP_DT) end
    simT = simT + STEP_DT
    snd.t = simT
    listen()
    if hand then
      local ok, tq = pcall(function() return digits[hand].hinge:torqueB().z end)
      if ok then push = math.abs(tq); pushMax = math.max(pushMax, push) end
    end
    -- (the bell is on the side the lever swings to going from 999,999 to 0)
    if -math.deg(track(bellLever)) > G.BELL_SWING - 1 and not rang then
      rang = true
      print("  the bell rings: the machine has overflowed")
      say("bell")
      snd:play("bell", 0.8)
    end
  end
end)

local function showPush()
  SLATE.number(SLATE.push, hand and string.format("%4d", math.floor(pushMax / 100 + 0.5)) or
                           (pushMax > 0 and string.format("%4d", math.floor(pushMax / 100 + 0.5)) or ""))
end

v:postSim(function(N)
  snd:frame()
  SLATE.tick()
  SLATE.number(SLATE.reads, string.format("%06d", number()))
  moveDials()
  showPush()
  if holdNow then return end
  restPost()
  if not started then
    started = true
    if PART then tourPart(PART)
    elseif tour then setTo(TOUR.start); tourStep() end
  end
  -- the hand: the next move when it is free
  if not hand and #queue > 0 then
    local m = table.remove(queue, 1)
    hand = m[1]; handTarget = math.floor(value(hand) + 0.5) + m[2]; handN = m[2]
    pushMax = 0
    slateHand(hand, m[2])
  end
  if hand and math.abs(value(hand) - handTarget) < 0.02 then
    wait = wait + FRAME_DT
    if wait > 0.3 then
      print(string.format("  the hand turned %s %+d: its push at most %d N cm", WHEEL[hand], handN, math.floor(pushMax / 100 + 0.5)))
      hand, wait = nil, 0
      slateHand(nil)
    end
  end
  -- the tour: when the hand is done and everything has settled, read it
  if tour and not hand and #queue == 0 then
    wait = wait + FRAME_DT
    if wait > 1.0 then
      wait = 0
      local s = TOUR[tour]
      local n = number()
      local ok = (n == s.want) and (not s.bell or rang)
      if not ok then fails = fails + 1 end
      print(string.format("  it reads %06d   (%s)%s", n, ok and "right" or ("WRONG: " .. s.want), s.bell and (rang and ", the bell rang" or ", NO BELL") or ""))
      if os.getenv("SK_DEBUG") then
        local parts = {}
        for i = ND - 1, 0, -1 do parts[#parts + 1] = string.format("%.3f", value(i)) end
        print("    digits " .. table.concat(parts, " "))
      end
      say(ok and "right" or "wrong")
      tour = tour + 1
      if only then
        print("RESULT schickard " .. WAY .. " part " .. (tour - 1) .. ": " .. (fails == 0 and "PASS" or "FAIL"))
        tour, only = nil, false
      elseif tour > #TOUR then
        tour = nil
        print("RESULT schickard " .. WAY .. " tour: " .. (fails == 0 and "PASS" or "FAIL"))
        print("  its sounds: " .. snd:report())
      else
        tourStep()
      end
    end
  end
end)

-- ---------------------------------------------------------------------
-- keys, sliders, help
-- ---------------------------------------------------------------------
local sel = 0
local selMark = part("selMarker()")
selMark.col = "#d4af37"
v:add(selMark)
local function showSel() selMark.trans = btTransform(ident, W(G.xd(sel), 0, 0)) end
showSel()
v:addShortcut(",", function() sel = math.min(ND - 1, sel + 1); showSel(); print("SCHICKARD: " .. WHEEL[sel] .. " chosen") end)
v:addShortcut(".", function() sel = math.max(0, sel - 1); showSel(); print("SCHICKARD: " .. WHEEL[sel] .. " chosen") end)
for n = 1, 9 do
  v:addShortcut(tostring(n), function() tour = nil; queue[#queue + 1] = { sel, subtracting and -n or n } end)
end
v:addShortcut("-", function() subtracting = true; say("keys-sub") end)
v:addShortcut("+", function() subtracting = false; say("keys-add") end)
v:addShortcut("R", function() tour = nil; queue = {}; setTo(0); pushMax = 0; holdStart(); say("reset") end)
v:addShortcut("T", function() queue = {}; setTo(TOUR.start); tour = 1; only = false; fails = 0; started = true; pushMax = 0; holdStart(); print("\nthe tour"); tourStep() end)
v:addShortcut("Y", function() tourPart(math.max(1, lastPart)) end)
v:addShortcut("N", function() tourPart(lastPart % #TOUR + 1) end)
if not hallPath then
  local MANUAL = dofile(DIR .. "../../lib/open-manual.lua")
  v:addShortcut("F1", function() MANUAL.open(DIR, "Schickard's clock's manual") end)
  v:addShortcut("H", function() MANUAL.open(DIR, "Schickard's clock's manual") end)
end
-- M: close up, from in front and a little below, on the works of the first
-- three digits (the single teeth and the intermediate wheels behind the
-- front plate); again: back
local close, camBack = false, nil
local FOV, CLOSE_FOV = math.pi / 4, 0.55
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
  cam.pos = btVector3(MO.x - 5.5, MO.y - 4, 27)       -- (the units, tens and hundreds, from in front and a little
  cam.look = btVector3(MO.x - 5.5, MO.y - 2.2, 0)     -- below: the single teeth, the intermediates' pins and teeth;
                                                      -- 27 cm off: in the hall nothing nearer than 21 cm is drawn)
end)
pcall(function() v:onLeave(function() closeOff(false) end) end)
v:addShortcut("Z", function()
  local sp = v:getParam("speed") < 0.5 and 1 or 0.25
  v:addParam("speed", sp, 0.05, 2, 0.05, "simulated seconds per real second (Z: 1/4 <-> 1)")
  applyTiming()
end)
v:onParamChanged(function(N, name, value_)
  if name == "speed" then applyTiming()
  elseif name == "friction" then applyFriction() end
end)
local TITLE = { add = "SCHICKARD'S CALCULATING CLOCK  (Babbage's Hall)",
                subtract = "SCHICKARD'S CALCULATING CLOCK: TAKING AWAY  (Babbage's Hall)",
                overflow = "SCHICKARD'S CALCULATING CLOCK: 999,999 + 1  (Babbage's Hall)" }
pcall(function()
  v:setHelpText(table.concat({
    TITLE[WAY],
    "KEYS: , . choose a wheel; 1-9 turn it on (or back); - + subtract / add; T the tour; Y its last part again,",
    "N its next part; R back to 000000; Z slow motion; M close up on the works",
    "",
    "The adding machine of Wilhelm Schickard's calculating clock (1623), the first",
    "machine that carried by itself. Each digit is a wheel of ten teeth with a dial;",
    "on its axle, ONE more tooth. As a digit goes from 9 to 0 its single tooth pushes",
    "the intermediate wheel below it round a tenth of a turn, and that wheel turns the",
    "next digit on by one. Going back, it borrows the same way.",
    "",
    "WHAT TO WATCH",
    "  Through the front plate: the single tooth on each axle, and the ring of pins",
    "  on the intermediate wheel below and to its left. Press M to look closer.",
    "  The slate's PUSH is the most the hand pushed in its last turn: a carry costs",
    "  more than a plain step, and 999,999 + 1, all six digits at once, far more.",
    "  Past the last digit the single tooth swings the bell's lever: overflow.",
    "",
    "DRIVING IT",
    "  , and . move the brass mark under a dial; 1 to 9 turn that dial on by n (with",
    "  - pressed first, back by n: subtracting). The mouse on a dial says what it reads.",
    "  F1: the manual.",
  }, "\n"))
end)
if v.onHover then
  local KEY = {}
  for i = 0, ND - 1 do KEY[objectKey(digits[i].obj)] = i end
  v:onHover(function(N, obj, x, y, z)
    local i = KEY[objectKey(obj)]
    if i == nil then
      for k = 0, ND - 1 do
        local c = W(G.xd(k), 0, 0)
        if (x - c.x) ^ 2 + (y - c.y) ^ 2 < 2.4 ^ 2 and z > c.z + 1.6 then i = k end
      end
    end
    if i == nil then return nil end
    return string.format("%s reads %d (the machine: %06d)\non its axle, behind the dial, its single tooth: once a turn, 9 to 0, it carries one%s",
                         WHEEL[i], shown(i), number(), i == ND - 1 and " -- to the bell" or (" to " .. WHEEL[i + 1]))
  end)
end

common.setCamera(btVector3(-1, 25, 40), btVector3(-1, 10, 0))
holdStart()
