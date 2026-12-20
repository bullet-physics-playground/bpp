--
-- The Differential Analyser -- Babbage's Hall
--
-- Vannevar Bush's machine (MIT, 1931) solved differential equations by
-- being one. An integrator (Thomson's: a disc, a ball, a cylinder) turns its
-- cylinder by the area under whatever leads its ball. Join two so that each
-- one's answer leads the other's ball, one of them the other way round, and
-- the only way the machine can turn is y'' = -y: the swing of a pendulum, a
-- sine. A cylinder driven by friction alone can push almost nothing, so
-- between each cylinder and what it drives stands a torque amplifier
-- (Nieman's, 1925): bands slipping on drums that turn all the time.
--
-- The pen draws y against y'. The answer is a circle. This machine's circle
-- grows about 3 in 100 each time round, because each ball lags behind where
-- its screw should have it: see FINDINGS.md.
--
-- TWO WAYS (DA_WAY; in the hall, Tab steps through them)
--   plain      as above: the circle grows
--   frontlash  each screw has a frontlash unit (after Bush's): an arm the
--              screw drags between two stops, geared down to turn the nut the
--              other way, leads the ball ahead by what it would lag. The
--              circle closes. The "lead" slider sets it: too much, and the
--              circle shrinks.
--
-- KEYS
--   Space  the discs turn, or stop (after the tour)
--   N      a new sheet of paper, the machine as it stands
--   V      close to the pen and the slate (in the hall: Tab), and back
--
-- SOUNDS: the main shaft's mitre gears meshing, a soft brass click a tooth.
--
-- PHYSICS (lib/machine.lua, lib/capstan.lua; FINDINGS.md): the ball rolls
-- on its disc and turns its cylinder by friction; the bands are beads
-- slipping on their drums; every shaft turns the next by meshing teeth, all
-- by contact. Worked out: the screw threads, and the drums' steady turning.
-- 2400 steps a second, 100 passes: about 5 s of computing a second.
--
-- Units: centimetres, kilograms, seconds.
-- Headless: DA_WAY (plain, frontlash), DA_LEAD (cm, 0.022), DA_TOUR=0 (no tour: it runs at once), DA_WAVES (the tour's, 2),
-- DA_LOOKS=0 (plain gears), DA_LOG=1 (print every eighth of a wave),
-- DA_SNDCAL=1, DA_REST=0.
--
local common = require "common"
local function envnum(n, d) return tonumber(os.getenv(n) or "") or d end
local DIR
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/DifferentialAnalyser/" }) do
  local f = io.open(d .. "lib/capstan.lua", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "The Differential Analyser: can't find its folder")

-- ---------------------------------------------------------------------
-- sliders, timing, the pause at every start
-- ---------------------------------------------------------------------
v:addParam("speed", 1, 0.05, 2, 0.05, "simulated seconds per real second")
v:addParam("discs", 0.25, 0.05, 0.3, 0.01, "the discs' turns a second (0.25: a wave in 25 s)")
local LASH = os.getenv("DA_WAY") == "frontlash"
if LASH then v:addParam("lead", envnum("DA_LEAD", 0.022), 0, 0.05, 0.001, "the frontlash units' lead, cm (0: none; 0.022 closes the circle; more shrinks it)") end
local HZ = 2400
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
pcall(function() v:setSolverIterations(100) end)
assert(pcall(function() v:setSolverInfo("frictionDirections", 2); v:setSolverInfo("slipFriction", 0) end),
  "The Differential Analyser needs a newer bpp: rebuild it (setSolverInfo's frictionDirections)")
pcall(function() v.showConstraints = false end)     -- (bpp draws its joints as orange tubes otherwise)

local ident = btQuaternion(0, 0, 0, 1)
local function V(x, y, z) return btVector3(x, y, z) end
local function qa(ax, ay, az, deg) return btQuaternion(V(ax, ay, az), math.rad(deg)) end
local IRON, FRAME, BRASS, STEEL, WOOD = "#2f3536", "#565e60", "#b08d57", "#9a9da3", "#6b4a2b"

-- ---------------------------------------------------------------------
-- what is drawn. Gears and threads by OpenSCAD (parts/): bpp keeps each by
-- the text asked for, so a checksum of the files makes a changed file new
-- ---------------------------------------------------------------------
local LOOKS = os.getenv("DA_LOOKS") ~= "0" and OpenSCAD ~= nil
local scad
do
  local path = DIR .. "parts/differential-analyser.scad"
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
  local sum = 0
  for _, q in ipairs({ path, (path:gsub("DifferentialAnalyser/parts/differential%-analyser%.scad$", "Differential/parts/differential.scad")),
                       (path:gsub("DifferentialAnalyser/parts/differential%-analyser%.scad$", "Differential/parts/gearsv50.scad")) }) do
    local f = io.open(q, "rb")
    if f then
      local data = f:read("*a"); f:close()
      for i = 1, #data do sum = (sum * 31 + data:byte(i)) % 2147483647 end
    end
  end
  function scad(call) return OpenSCAD("// " .. sum .. "\ninclude <" .. path .. ">\nscale(0.1) " .. call .. ";\n", 0, false) end
end

-- ---------------------------------------------------------------------
-- the machine (lib/machine.lua), its discs' tops 13 cm above the table
-- ---------------------------------------------------------------------
local OY = 13
local DA = dofile(DIR .. "lib/machine.lua")(v, DIR, { y = OY, disc = v:getParam("discs"), turns = 1,
  frontlash = LASH and v:getParam("lead") or nil,
  face = LOOKS and function() return scad("disc()") end or nil })   -- (round: a Cylinder is drawn with few sides)
local L = DA.L
local XL, XR = -22, 28                               -- (the machine's left and right ends)
local XS = 44                                        -- (the slate's middle)

do -- the table, by the hall's standard
  local path, f = DIR .. "../../lib/exhibit-table.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  f().build(XS + 13 - XL, 48, { x = (XL + XS + 13) / 2, z = -14 })
end

-- ---------------------------------------------------------------------
-- what follows the machine's bodies, and the frame
-- ---------------------------------------------------------------------
local gears = {}
for i, m in ipairs(DA.mitres) do
  if LOOKS then gears[i] = DA.draw(scad("mitre()"), m.body, m.pos, m.q, BRASS)
  else gears[i] = DA.draw(Cylinder(3, 1, 0), m.body, m.pos, m.q, BRASS) end
end
-- the threads: left-handed where the nut goes the way the screw turns
local function thread(body, len, lead, hand, at)
  if LOOKS then return DA.draw(scad(string.format("thread(%.1f, %.1f, %d)", 10 * len, 10 * lead, hand)), body, at, nil, STEEL) end
  return DA.draw(Cylinder(0.4, len, 0), body, at, nil, STEEL)
end
local threads = {}
for i = 1, 2 do
  local s = DA.screw[i]
  threads[i] = thread(s.body, 13, L.LEAD, -1, V(0, 0, -(s.at.z)))                 -- (over the disc's width)
end
threads[3] = thread(DA.A.body, 15, L.PLEAD, -1, V(0, 0, L.XP - DA.A.at.x))
threads[4] = thread(DA.up.body, 16, L.PLEAD, 1, V(0, 0, OY + L.YP - DA.up.at.y))

-- each carriage: a cage round its ball, an arm out to the nut on its screw
local cages = { {}, {} }
for i, g in ipairs(DA.int) do
  local function on(w, h, d, x, y, z, col) cages[i][#cages[i] + 1] = DA.draw(Cube(w, h, d, 0), g.car, V(x, y, z), nil, col or BRASS) end
  for _, e in ipairs({ -1, 1 }) do on(0.3, 0.7, 3.4, e * 1.55, 0, 0); on(3.4, 0.7, 0.3, 0, 0, e * 1.55) end
  on(8.2, 0.6, 0.8, 5.7, 0, 0)                                                       -- (from the cage into the nut)
  on(0.9, L.YC - L.RB + 1.2, 1.6, 10, (L.YC - L.RB) / 2 + 0.25, 0)
end
-- each amplifier: its input's and its output's shafts run in through the
-- drums to the gap between them, where each has an arm, and the arm's pegs
-- reach out over both drums to the beads they are tied to
local arms = {}
for i, g in ipairs(DA.int) do
  local A = g.amp
  local function reach(s, body, at, beadZ, e, col)    -- (at: the body's place; e: which side of the gap, +1 the front)
    local za = L.ZAMP + 0.28 * e
    local o = {}
    o[1] = DA.draw(Cube(0.45, 2.5, 0.35, 0), body, V(0.3 * e, 1.25, za - at), nil, col)
    for _, z in ipairs(beadZ) do
      local far = z + (z > za and 0.15 or -0.15)
      o[#o + 1] = DA.draw(Cube(0.3, 0.3, math.abs(far - za), 0), body, V(0.42 * e, 2.4, (far + za) / 2 - at), nil, col)
      o[#o + 1] = DA.draw(Cube(0.55, 0.5, 0.3, 0), body, V(0.25 * e, 2.15, z - at), nil, col)
    end
    arms[#arms + 1] = { i = i, what = s, objs = o }
    local far = e > 0 and -7.7 or L.ZOUT                -- (its shaft, from the arm out: into the cylinder's end, or on to the gears)
    DA.draw(Cylinder(0.3, math.abs(far - za), 0), body, V(0, 0, (far + za) / 2 - at), nil, STEEL)
  end
  local zin, zout = {}, {}
  for k, b in ipairs(A.bands) do zin[k] = b.beads[b.n].pos.z; zout[k] = b.beads[1].pos.z end
  reach("in", A.inp.body, A.inp.obj.pos.z, zin, 1, "#c8503a")
  reach("out", A.out.body, A.out.at.z, zout, -1, "#3f6f9f")
end

-- ---------------------------------------------------------------------
-- the frontlash units, drawn on each carriage's nut, toward you: the arm
-- the screw drags, its two stops on a plate, and three pairs of small gears
-- (12 teeth turning 24, three times: 8 to 1, and the other way round) to the nut
-- ---------------------------------------------------------------------
local lash, lashParts = {}, {}
if LASH then
  local GREEN = "#3f9a63"
  local CY = L.YC - L.RB                                -- (the screw's axis, from the carriage's middle)
  local function gear(z, w, d) return LOOKS and scad(string.format("small(%d, 1, %.1f, %.1f)", z, 10 * w, 10 * d)) or Cylinder(z * 0.05, w, 0) end
  local R3 = 1.8 * math.sqrt(3) / 2
  for i, g in ipairs(DA.int) do
    local U = { car = g.car, u = DA.lash[i], parts = {}, pegs = {} }
    local function turn(o, x, y, z, ratio, phase, col)
      o.collides = false; o.col = col or BRASS; v:add(o)
      U.parts[#U.parts + 1] = { obj = o, x = 10 + x, y = CY + y, z = z, k = ratio, ph = phase or 0 }
      lashParts[#lashParts + 1] = o
    end
    -- (the axes: the screw's, and two above it, a triangle 1.8 cm a side; each pair's teeth set to meet)
    lashParts[#lashParts + 1] = DA.draw(Cylinder(2.15, 0.15, 0), g.car, V(10, CY, 0.9), nil, FRAME)
    local ax = { { 0, 0 }, { 0.9, R3 }, { -0.9, R3 } }
    turn(gear(12, 0.3, 0.95), 0, 0, 2.0, 1, 60); turn(gear(24, 0.3, 0.3), ax[2][1], ax[2][2], 2.0, -0.5, 240 + 7.5)
    turn(gear(12, 0.3, 0.3), ax[2][1], ax[2][2], 1.6, -0.5, 180); turn(gear(24, 0.3, 0.3), ax[3][1], ax[3][2], 1.6, 0.25, 7.5)
    turn(gear(12, 0.3, 0.3), ax[3][1], ax[3][2], 1.2, 0.25, -60); turn(gear(24, 0.3, 0.9), 0, 0, 1.2, -0.125, 120 + 7.5)
    for k = 2, 3 do DA.draw(Cylinder(0.15, 1.5, 0), g.car, V(10 + ax[k][1], CY + ax[k][2], 1.6), nil, STEEL) end
    U.arm = Cube(0.34, 1.7, 0.2, 0); U.arm.collides = false; U.arm.col = GREEN; v:add(U.arm)
    U.hub = Cylinder(0.62, 0.22, 0); U.hub.collides = false; U.hub.col = GREEN; v:add(U.hub)
    lashParts[#lashParts + 1] = U.arm; lashParts[#lashParts + 1] = U.hub
    for k = 1, 2 do local c = Cylinder(0.14, 1.5, 0); c.collides = false; c.col = "#c8503a"; v:add(c); U.pegs[k] = c; lashParts[#lashParts + 1] = c end
    lash[i] = U
  end
end
local function moveLash()
  for _, U in ipairs(lash) do
    local p = U.car:getCenterOfMassPosition()
    local a, S = U.u.a, DA.stop()
    for _, e in ipairs(U.parts) do
      e.obj.trans = btTransform(btQuaternion(V(0, 0, 1), a * e.k + math.rad(e.ph)), p + V(e.x, e.y, e.z))
    end
    local o = p + V(10, L.YC - L.RB, 2.28)
    U.arm.trans = btTransform(btQuaternion(V(0, 0, 1), a), o + V(0.95 * math.sin(a), -0.95 * math.cos(a), 0))
    U.hub.trans = btTransform(ident, o)
    for k, c in ipairs(U.pegs) do                     -- (each peg beyond the arm's side when it is stopped)
      local b = (k == 1 and -1 or 1) * (S + 0.20)
      c.trans = btTransform(ident, o + V(1.6 * math.sin(b), -1.6 * math.cos(b), -0.65))
    end
  end
end

-- the pen's bars' feet, and the pen
DA.draw(Cube(0.4, L.YP - L.YC - 6.5, 0.4, 0), DA.rail, V(0, -(L.YP - L.YC + 7.5) / 2, 0), nil, "#7f8a94")
DA.draw(Cube(1.6, 1.4, 4.8, 0), DA.rail, V(0, L.YC - L.YP, 2.2), nil, BRASS)        -- (its nut, on A)
DA.draw(Cube(1.4, 1.6, 1.4, 0), DA.bar, V(L.XV - L.XP, 0, L.ZB - L.ZP - 0.5), nil, BRASS) -- (its nut, on the upright screw)
DA.draw(Cube(0.6, 0.6, L.ZB - L.ZP - 0.5, 0), DA.bar, V(L.XV - L.XP, 0, (L.ZB - L.ZP - 0.5) / 2), nil, "#7f8a94")
DA.draw(Cube(1.6, 0.4, 0.4, 0), DA.bar, V(L.XV - L.XP - 0.5, 0, 0), nil, "#7f8a94")  -- (the bar's end, out to that arm)
-- each disc's own shaft, down to its gear
local discShafts = {}
for i, g in ipairs(DA.int) do discShafts[i] = DA.draw(Cylinder(0.5, 4.9, 0), g.disc, V(0, -2.7, 0), qa(1, 0, 0, 90), STEEL) end
local pen = Cylinder(0.35, 1.8, 0); pen.col = "#1d2430"; pen.collides = false; v:add(pen)

-- the frame (nothing touches it)
local function still(w, h, d, x, y, z, col)
  local c = Cube(w, h, d, 0); c.collides = false; c.col = col or FRAME
  v:add(c); c.trans = btTransform(ident, V(x, y, z)); return c
end
local YS = OY + L.YC                                  -- (the shafts' height)
still(XR - XL + 2, 1.2, 50, (XL + XR) / 2, 0.6, -13.5, IRON)                        -- (the bed)
local function post(x, z, top, w) still(w or 0.9, top - 1.2, 0.9, x, (top + 1.2) / 2, z); still((w or 0.9) + 0.5, 1.0, 1.3, x, top, z, BRASS) end
for i = 1, 2 do
  local x = L.XI[i]
  post(x, 8.7, YS, 1.4); post(x, -8.7, YS, 1.4)                                      -- (the cylinder's ends)
  post(L.XS[i], 8.4, YS); post(L.XS[i], -16, YS)                                    -- (its screw's)
end
post(L.XI[1], -25, YS)                                                              -- (the long output shaft)
post(-17.3, L.ZA, YS); post(27.3, L.ZA, YS)                                         -- (A)
post(-7.3, L.ZB, YS); post(17.3, L.ZB, YS)                                          -- (B)
for _, x in ipairs({ -19.4, 0, 19.4 }) do post(x, 0, OY + L.YM) end                 -- (the main shaft)
still(43, 0.8, 1.6, 0, OY - 2.4, 0)                                                 -- (the discs' bearings' beam)
for _, x in ipairs({ -21.4, 21.4 }) do still(0.9, OY - 3, 0.9, x, (OY - 3 + 1.2) / 2, 0) end
-- (a part by OpenSCAD, or a plain one)
local function part(call, plain, col)
  local o = LOOKS and scad(call) or plain
  o.collides = false; o.col = col; v:add(o); return o
end
local MOTOR = "#2f5d50"
local motors = {}
motors[1] = part(string.format("motor(44, 46, %.1f)", 10 * (OY + L.YM - 1.2)), Cube(4, 4, 4, 0), MOTOR)      -- (the discs')
motors[1].trans = btTransform(qa(0, 1, 0, -90), V(20.9, OY + L.YM, 0))
local coupling = DA.draw(LOOKS and scad("pulley(13, 9)") or Cylinder(1.3, 0.9, 0), DA.main.body, V(0, 0, 20.3), nil, BRASS)

-- ---------------------------------------------------------------------
-- what turns the drums: under each amplifier a shaft with a motor of its
-- own, and two belts up to the drums, one open, one crossed: so one shaft
-- turns them opposite ways. Drawn from the drums' turning (the physics
-- holds the drums at their speed, as the belts would)
-- ---------------------------------------------------------------------
local RP, YL, WP = 1.2, 6, 0.5                         -- (the pulleys' radius, the shaft's height, the pulleys' width)
local spins, marks, belts = {}, {}, {}
local function beltPath(crossed)                       -- (from the top pulley's axis: a list of points round it, counterclockwise over the top)
  local d = YS - YL
  local f = crossed and math.asin(2 * RP / d) or 0
  local pts, n = {}, 10
  for k = 0, n do local a = -f + (math.pi + 2 * f) * k / n; pts[#pts + 1] = { RP * math.cos(a), RP * math.sin(a), crossed and 0.12 or 0 } end
  for k = 0, n do
    local a = crossed and (f - (math.pi + 2 * f) * k / n) or (math.pi + math.pi * k / n)
    pts[#pts + 1] = { RP * math.cos(a), RP * math.sin(a) - d, crossed and -0.12 or 0 }
  end
  if crossed then                                      -- (the two runs pass side by side where they cross)
    for k = 1, n + 1 do pts[k][3] = 0.12 - 0.24 * (k - 1) / n; pts[n + 1 + k][3] = -0.12 + 0.24 * (k - 1) / n end
  end
  pts[#pts + 1] = pts[1]
  local s = { 0 }
  for k = 2, #pts do s[k] = s[k - 1] + math.sqrt((pts[k][1] - pts[k - 1][1]) ^ 2 + (pts[k][2] - pts[k - 1][2]) ^ 2) end
  return { pts = pts, s = s, len = s[#s] }
end
for i, g in ipairs(DA.int) do
  local x = L.XI[i]
  for k, d in ipairs(g.amp.drums) do
    local e = d.z > L.ZAMP and 1 or -1                  -- (the front drum, the back one)
    local z = d.z + e * 1.02
    DA.draw(LOOKS and scad("pulley(12, 5)") or Cylinder(RP, WP, 0), d.drum.obj.body, V(0, 0, e * 1.02), nil, BRASS)
    local low = part("pulley(12, 5)", Cylinder(RP, WP, 0), BRASS)
    spins[#spins + 1] = { obj = low, x = x, z = z }
    local B = beltPath(e < 0)
    local function strip(a, b, w, t, col)
      local dx, dy = b[1] - a[1], b[2] - a[2]
      local c = Cube(math.sqrt(dx * dx + dy * dy) + 0.06, t, w, 0)
      c.collides = false; c.col = col; v:add(c)
      c.trans = btTransform(btQuaternion(V(0, 0, 1), math.atan2(dy, dx)), V(x + (a[1] + b[1]) / 2, YS + (a[2] + b[2]) / 2, z + (a[3] + b[3]) / 2))
      belts[#belts + 1] = c
    end
    for j = 2, #B.pts do strip(B.pts[j - 1], B.pts[j], 0.22, 0.12, "#4a2f1c") end
    for m = 1, 8 do                                     -- (its stitches, which show it running)
      local c = Cube(0.3, 0.2, 0.26, 0)
      c.collides = false; c.col = "#d8c49a"; v:add(c)
      marks[#marks + 1] = { obj = c, B = B, at = B.len * (m - 1) / 8, v = d.dir * g.amp.w * RP, x = x, z = z, j = 2 }
    end
    still(0.35, YS - 1.2 - 0.4, 0.35, x, (YS - 0.4 + 1.2) / 2, z + e * 0.6)                                       -- (a post outside each pulley,
    still(1.0, 0.9, 0.45, x, YS, z + e * 0.6, BRASS); still(1.0, 0.9, 0.45, x, YL, z + e * 0.6, BRASS)            --  a bearing for each shaft)
  end
  local zb = L.ZAMP - 4.0
  local lay = part(string.format("thread(%.1f, 1000, 1)", 69), Cylinder(0.3, 6.9, 0), STEEL)
  lay.trans = btTransform(ident, V(x, YL, zb + 3.45)); spins[#spins + 1] = { obj = lay, x = x, z = zb + 3.45 }
  local m = part(string.format("motor(40, 42, %.1f)", 10 * (YL - 1.2)), Cube(3.6, 3.6, 4, 0), MOTOR)
  m.trans = btTransform(ident, V(x, YL, zb)); motors[#motors + 1] = m
end
local function moveBelts()
  local A = DA.int[1].amp
  local dir = 1
  for _, d in ipairs(A.drums) do if d.z > L.ZAMP then dir = d.dir end end      -- (the shaft turns as the open belt's drum)
  local q = btQuaternion(V(0, 0, 1), (dir * A.w * DA.t) % (2 * math.pi))
  for _, s in ipairs(spins) do s.obj.trans = btTransform(q, V(s.x, YL, s.z)) end
  for _, m in ipairs(marks) do
    local B, u = m.B, (m.at + m.v * DA.t) % m.B.len
    local j = 2
    while j < #B.s and B.s[j] < u do j = j + 1 end
    local a, b = B.pts[j - 1], B.pts[j]
    local f = (u - B.s[j - 1]) / math.max(1e-9, B.s[j] - B.s[j - 1])
    m.obj.trans = btTransform(btQuaternion(V(0, 0, 1), math.atan2(b[2] - a[2], b[1] - a[1])),
      V(m.x + a[1] + (b[1] - a[1]) * f, YS + a[2] + (b[2] - a[2]) * f, m.z + a[3] + (b[3] - a[3]) * f))
  end
end
-- (the board, the paper on it, the bars' guide rods)
local ZPAPER = L.ZP - 0.75
still(21, 25, 0.8, L.XP, OY + L.YP + 0.5, ZPAPER - 0.5, WOOD)
for _, x in ipairs({ L.XP - 9, L.XP + 9 }) do still(1, OY + 6, 0.8, x, (OY + 6) / 2 + 0.6, ZPAPER - 0.5, WOOD) end
for _, e in ipairs({ { 21, 0.35, 0.35, L.XP, OY + L.YP + 8.6, L.ZP - 0.35 } }) do still(e[1], e[2], e[3], e[4], e[5], e[6], STEEL) end
still(1.2, 0.8, L.ZB - ZPAPER + 1, L.XV, OY + L.YC + 24.2, (L.ZB + ZPAPER) / 2)      -- (the upright screw's top bearing)
local function pic(name)
  local p = DIR .. "slate/" .. name .. ".png"
  if hallPath then p = hallPath(p) end
  return p
end
local PAPER = 17
local sheet = Cube(PAPER, PAPER, 0.02, 0)
sheet.collides = false; sheet.tex = pic("axis-paper"); v:add(sheet)
sheet.trans = btTransform(ident, V(L.XP, OY + L.YP, ZPAPER))

-- ---------------------------------------------------------------------
-- the pen's line: short strokes on the paper, the oldest taken off after
-- about four waves
-- ---------------------------------------------------------------------
local strokes, lastP = {}, nil
local function penAt()
  return DA.rail:getCenterOfMassPosition().x, DA.bar:getCenterOfMassPosition().y
end
local function drawPen(down)
  local x, y = penAt()
  pen.trans = btTransform(ident, V(x, y, ZPAPER + 0.95))
  if not down then return end
  if lastP then
    local dx, dy = x - lastP[1], y - lastP[2]
    local d = math.sqrt(dx * dx + dy * dy)
    if d > 0.25 then
      local c = Cube(d + 0.08, 0.16, 0.02, 0)
      c.collides = false; c.col = "#16305a"; pcall(function() c.castShadow = false end)
      v:add(c)
      c.trans = btTransform(btQuaternion(V(0, 0, 1), math.atan2(dy, dx)), V((x + lastP[1]) / 2, (y + lastP[2]) / 2, ZPAPER + 0.03))
      strokes[#strokes + 1] = c
      lastP = { x, y }
      if #strokes > 640 then v:remove(table.remove(strokes, 1)) end
    end
  else lastP = { x, y } end
end
local function newSheet()
  for _, c in ipairs(strokes) do v:remove(c) end
  strokes, lastP = {}, nil
end

-- ---------------------------------------------------------------------
-- the slate, right of the machine
-- ---------------------------------------------------------------------
local SLATE
do
  local SIGN = dofile(DIR .. "../../lib/slate-sign.lua")
  local K = envnum("DA_K", 1.6)
  local W, HT = 15 * K, 13.3 * K
  local s = SIGN.new { at = V(XS, 2.0, -4), turn = -18, lean = 26, w = W, h = HT, pic = pic, lib = DIR .. "../../lib/" }
  s.say = s.tile(12.6 * K, 2.36 * K, 0, HT - 0.3 - 1.18 * K, LASH and "say-lash-set" or "say-set")
  s.hold(s.say)
  local GH = 2.3 * K
  local GW, GN, D = GH * 100 / 130, GH * 50 / 130, 2.45 * K
  s.rows = {}
  for i, key in ipairs({ "waves", "y", "dy", "radius" }) do
    local y = HT - 0.3 - 2.36 * K - 0.2 - D * (i - 0.5)
    s.tile(4.5 * K, 1.5 * K, -W / 2 + 0.4 + 2.25 * K, y, "label-" .. key)
    s.rows[key] = s.glyphs(5, W / 2 - 0.4 - 5 * (GW + 0.03), y, GW, GN, GH)
  end
  SLATE = s
end
local function waves() return DA.x / (2 * math.pi) end
local function slateNumbers()
  local yd, y = DA.pen()
  local function f(x, sign)
    local t = string.format(sign and "%+.2f" or "%.2f", x)
    if t == "-0.00" then t = "+0.00" end
    return string.format("%5s", t)
  end
  SLATE.number(SLATE.rows.waves, f(math.max(0, waves())))
  SLATE.number(SLATE.rows.y, f(y, true)); SLATE.number(SLATE.rows.dy, f(yd, true))
  SLATE.number(SLATE.rows.radius, f(math.sqrt(y * y + yd * yd)))
end
slateNumbers()

-- ---------------------------------------------------------------------
-- the tour: DA_WAVES waves, then what was drawn is judged: how long a wave
-- took (in x: 2 pi), how much the circle grew, whether that is the lag's
-- doing (8 times it a wave), and the pen against the balls
-- ---------------------------------------------------------------------
local snd
local tour = (os.getenv("DA_TOUR") or "1") ~= "0" and 1 or nil
local WAVES, LOG = math.max(1, math.floor(envnum("DA_WAVES", 2))), os.getenv("DA_LOG")
local t, off, crossed, radii = 0, 0, {}, {}
local lag = { 0, 0, 0, 0 }
local lastY, lastX, nextLog = nil, nil, 0.125
local SIGN, C = { 1, -1 }, L.LEAD / (2 * math.pi)
DA.run = true
local function measure()
  local yd, y = DA.pen()
  local p1, p2 = DA.ball(1), DA.ball(2)
  off = math.max(off, math.abs(y - p1), math.abs(yd - p2))
  for i = 1, 2 do
    local vel = SIGN[i] * C * DA.int[3 - i].cyl:getAngularVelocity().z
    if DA.t > 1 and math.abs(vel) > 0.1 then
      local at = (i == 1 and DA.P0 or 0) + SIGN[i] * C * DA.cyl[3 - i]
      lag[i] = lag[i] + (at - DA.ball(i)) * (vel > 0 and 1 or -1); lag[i + 2] = lag[i + 2] + 1
    end
  end
  if lastY and (lastY > 0) ~= (y > 0) then           -- (y through nought: half a wave between)
    crossed[#crossed + 1] = lastX + (DA.x - lastX) * lastY / (lastY - y)
  end
  lastY, lastX = y, DA.x
  local n = math.floor(waves() + 1e-9)
  if not radii[n] then
    radii[n] = math.sqrt(y * y + yd * yd)
    if n > 0 then print(string.format("  %d wave%s: the circle's radius %.3f cm", n, n > 1 and "s" or "", radii[n])) end
  end
  if LOG and waves() >= nextLog then
    print(string.format("  x %.3f waves   y %+.3f (exactly %+.3f)   y' %+.3f (%+.3f)", waves(), y, DA.P0 * math.cos(DA.x), yd, DA.P0 * math.sin(DA.x)))
    nextLog = nextLog + 0.125
  end
end
local function tourEnd()
  local half = (crossed[#crossed] - crossed[1]) / (#crossed - 1)
  local long = half / math.pi
  local grew = (radii[WAVES] - radii[0]) / WAVES
  local owed = 4 * (lag[1] / math.max(1, lag[3]) + lag[2] / math.max(1, lag[4]))
  print(string.format("  a wave took %.4f of 2 pi", long))
  print(string.format("  the circle grew %.3f cm a wave; the balls' lag (%.4f and %.4f cm) should add %.3f", grew, lag[1] / lag[3], lag[2] / lag[4], owed))
  print(string.format("  the pen kept within %.3f cm of the balls", off))
  local ok = math.abs(long - 1) < 0.01 and grew > 0.05 and grew < 0.2 and math.abs(grew - owed) < 0.03 and off < 0.02
  if LASH then                                       -- (the second time round on the first's line, and near the exact circle; the pen's own nuts have no lead)
    local more = WAVES > 1 and (radii[WAVES] - radii[1]) / (WAVES - 1) or grew
    print(string.format("  after the first, it grew %.3f cm a wave: led ahead %.3f cm", more, DA.lead))
    ok = math.abs(long - 1) < 0.01 and math.abs(more) < 0.03 and math.abs(radii[WAVES] - DA.P0) < 0.08 and off < 0.04
  end
  SLATE.show(SLATE.say, ok and (LASH and "say-lash-right" or "say-right") or "say-wrong")
  print("RESULT differential analyser" .. (LASH and " frontlash" or "") .. " tour: " .. (ok and "PASS" or "FAIL"))
  print("  its sounds: " .. snd:report())
  tour = nil
  DA.run = false
end
if tour then
  print("\nTHE DIFFERENTIAL ANALYSER -- the tour" .. (LASH and ", with frontlash units" or ""))
  print(string.format("y'' = -y, from y = %g, y' = 0: %d waves, the pen drawing y against y'", DA.P0, WAVES))
end

-- ---------------------------------------------------------------------
-- what you hear: a soft brass click for each tooth of the main shaft's
-- mitres (16 a turn), from its turns, as the tide predictor's
-- ---------------------------------------------------------------------
snd = dofile(DIR .. "../../lib/sounds.lua").new(v, { lib = DIR .. "../../", own = DIR, maxPerFrame = 1 })
snd:load("tooth", { "sounds/brass-click-1.wav", "sounds/brass-click-2.wav", "sounds/brass-click-3.wav" })
local soundT, lastTurns, toothAcc = 0, nil, 0
local function listen()
  soundT = soundT + FRAME_DT; snd.t = soundT; snd:frame()
  local tu = DA.discs[1] / (2 * math.pi)
  if lastTurns then
    local d = math.abs(tu - lastTurns)
    toothAcc = toothAcc + d * 16
    if toothAcc >= 1 then
      toothAcc = toothAcc - math.floor(toothAcc)
      if os.getenv("DA_SNDCAL") == "1" then print(string.format("CAL %.3f a tooth, %.3f turns/s", soundT, d / FRAME_DT)) end
      snd:play("tooth", 0.02 + 0.06 * math.min(1, d / FRAME_DT / 0.4))
    end
  end
  lastTurns = tu
end

-- ---------------------------------------------------------------------
-- at rest: the discs stopped for half a second, the simulation stops (the
-- drums too) until Space
-- ---------------------------------------------------------------------
local restFor, resting = 0, false
local function restPre()
  if not resting then return false end
  if DA.run then resting, restFor = false, 0; applyTiming(); return false end
  v.timeStep = 0
  return true
end
local function restPost()
  if DA.run or tour or DA.w > 1e-4 then restFor = 0; return end
  restFor = restFor + FRAME_DT
  if os.getenv("DA_REST") ~= "0" and restFor >= 0.5 then resting = true; v.timeStep = 0 end
end

-- ---------------------------------------------------------------------
-- stepping
-- ---------------------------------------------------------------------
v:preSim(function(N)
  if holdPre() then return end
  if restPre() then return end
  for k = 1, NSTEPS - 1 do DA.step(STEP); v:stepSimulation(STEP, 0, STEP) end
  DA.step(STEP)
end)
v:postSim(function(N)
  SLATE.tick()
  if resting then return end
  DA.follow(); moveBelts(); moveLash()
  if holdNow then return end
  t = t + FRAME_DT
  drawPen(DA.t > 0.3)
  if DA.t < 0.02 then return end
  listen()
  slateNumbers()
  if tour then
    measure()
    if tour == 1 and t > 3 then tour = 2; SLATE.show(SLATE.say, "say-first") end
    if tour == 2 and waves() > 1.02 then tour = 3; SLATE.show(SLATE.say, LASH and "say-lash-second" or "say-second") end
    if waves() >= WAVES + 0.01 then tourEnd() end
  end
  restPost()
end)

-- ---------------------------------------------------------------------
-- keys, help, hover
-- ---------------------------------------------------------------------
v:addShortcut("Space", function()
  if tour then return end
  DA.run = not DA.run
  SLATE.show(SLATE.say, DA.run and "say-on" or "say-stopped")
end)
v:addShortcut("N", function()
  if tour then return end
  newSheet()
  SLATE.show(SLATE.say, "say-new")
end)
v:onParamChanged(function(N, name, value)
  if name == "speed" then applyTiming() elseif name == "discs" then DA.disc = value elseif name == "lead" and DA.lead then DA.lead = value end
end)
pcall(function()
  if LASH then
    v:setHelpText(table.concat({
      "THE DIFFERENTIAL ANALYSER, WITH FRONTLASH UNITS  (Babbage's Hall)",
      "KEYS: Space the discs turn or stop, N a new sheet (both after the tour); V close to the pen and slate, and back",
      "",
      "The same machine, solving y'' = -y. Each ball lags about a fifth of a",
      "millimetre behind its screw, and that made the circle grow. After Bush,",
      "each screw now has a frontlash unit that leads the ball by as much.",
      "",
      "WHAT TO WATCH",
      "  The green arm on each screw's nut. The screw drags it round, lightly,",
      "  till it meets a red stop. Small gears, 8 to 1 down, turn the nut by it,",
      "  the other way: the ball is led ahead. When the screw turns back, so",
      "  does the arm, to the other stop, and the lead changes sides.",
      "",
      "THE lead SLIDER (after the tour; N for a new sheet)",
      "  0: the circle grows again. 0.022 cm: it closes. 0.05: too much lead,",
      "  and it shrinks, a spiral inward.",
      "",
      "It computes about 5 s for each second of the machine.",
    }, "\n"))
    return
  end
  v:setHelpText(table.concat({
    "THE DIFFERENTIAL ANALYSER  (Babbage's Hall)",
    "KEYS: Space the discs turn or stop, N a new sheet (both after the tour); V close to the pen and slate, and back",
    "",
    "It solves y'' = -y by being it. Each disc turns by x; a ball on it, led",
    "out by y (or y'), turns the cylinder above by the area under that line.",
    "Each cylinder leads the OTHER ball, one of them backwards. The only way",
    "the machine can turn is the answer: y a cosine, y' a sine.",
    "",
    "THE TOUR: two waves from y = 4. The pen draws y against y': a circle.",
    "The red dashes are the exact one. The pen's grows about 3 in 100 each",
    "time round: each ball lags a little behind its screw.",
    "",
    "WHAT TO WATCH",
    "  The balls: when one is farthest out, the other crosses the middle.",
    "  The cylinders: they stop and turn back as their ball crosses it.",
    "  The drums behind (the torque amplifiers): always turning, opposite",
    "  ways (a belt to each, one crossed). The red arm, the cylinder's, only",
    "  tightens a band; the drum drags the blue arm, the output, after it,",
    "  with about 4 times the torque.",
    "",
    "It computes about 5 s for each second of the machine.",
  }, "\n"))
end)
if v.onHover then
  local KEY = {}
  local function key(o, s) if o then KEY[objectKey(o)] = s end end
  local N = { "y'", "y" }                            -- (what integrator 1's cylinder gives, integrator 2's)
  for i, g in ipairs(DA.int) do
    local led = i == 1 and "y" or "y'"
    key(g.face, "a disc, turned by the main shaft: its turning is x"); key(g.mark, "a disc, turned by the main shaft: its turning is x")
    key(discShafts[i], "the disc's shaft, turned by the mitre gear at its foot")
    key(g.ballObj, "the ball that " .. led .. " leads: the farther out, the faster it rolls")
    key(g.cylObj, "a cylinder, turned by the ball under it: it adds up " .. led .. ", and that is " .. N[i])
    for _, o in ipairs(cages[i]) do key(o, "the carriage: the screw leads the ball by " .. led) end
    for _, d in ipairs(g.amp.drums) do key(d.drum.obj, "a drum, always turning, its band slipping on it") end
    for _, b in ipairs(g.amp.bands) do for _, s in ipairs(b.beads) do key(s, "a friction band (a chain of beads here): its slack end held by the red arm, its tight end pulls the blue") end end
    key(DA.out[i].rod, "amplifier " .. i .. "'s output shaft"); key(DA.screw[i].rod, "a lead screw, 1 cm a turn: " .. led)
    key(threads[i], "a lead screw, 1 cm a turn: " .. led)
  end
  for _, a in ipairs(arms) do
    for _, o in ipairs(a.objs) do key(o, a.what == "in" and "the amplifier's input arm, turned by the cylinder: it only tightens a band" or "the amplifier's output arm, dragged round by the band") end
  end
  key(DA.A.rod, "shaft A: amplifier 1 turns screw 2, the other way round: the minus in y'' = -y"); key(threads[3], "shaft A's thread moves the pen across: y'")
  key(DA.B.rod, "shaft B: amplifier 2 turns screw 1, and the pen's upright screw")
  key(DA.up.rod, "the upright screw lifts the pen: y"); key(threads[4], "the upright screw lifts the pen: y")
  key(DA.main.rod, "the main shaft: turns both discs alike, by x")
  for k, o in ipairs(motors) do key(o, k == 1 and "the motor that turns both discs: x" or "this amplifier's motor: it turns both its drums, all the time") end
  for _, o in ipairs(lashParts) do key(o, "a frontlash unit: the screw drags the green arm to a red stop, and the small gears turn the nut by an eighth of it, the other way: the ball is led ahead") end
  key(coupling, "the main shaft: turns both discs alike, by x")
  for _, o in ipairs(belts) do key(o, "a belt up to a drum: one open, one crossed, so the two drums turn opposite ways") end
  for _, o in ipairs(gears) do key(o, "a mitre gear, 16 teeth: turns the shaft round the corner") end
  key(DA.railObj, "the pen's upright bar, moved across by shaft A: y'"); key(DA.barObj, "the pen's level bar, lifted by the upright screw: y")
  key(pen, "the pen, where the two bars cross"); key(sheet, "the paper: y up, y' across, 1.5 times the balls' own centimetres; the red dashes the exact answer")
  v:onHover(function(N_, obj)
    local s = KEY[objectKey(obj)]
    if not s then return nil end
    local yd, y = DA.pen()
    return s .. string.format("\nx %.2f waves: y %+.2f, y' %+.2f cm", waves(), y, yd)
  end)
end

common.setCamera(V(8, 46, 62), V(15.5, 12.5, -14))
EXHIBIT_CLOSE = { pos = V(10.3, 39.2, 42), look = V(20, 17, -18), name = "close to the pen and the slate" }
v:addShortcut("V", function()
  local c = v.cam
  c:setUpVector(V(0, 1, 0), true)
  local b = EXHIBIT_CLOSE.back
  if b then c.pos = b.pos; c.look = b.look; EXHIBIT_CLOSE.back = nil
  else
    EXHIBIT_CLOSE.back = { pos = c.pos, look = c.look }
    c.pos = EXHIBIT_CLOSE.pos; c.look = EXHIBIT_CLOSE.look
  end
end)
DA.follow(); moveBelts(); moveLash()
drawPen(false)
holdStart()
