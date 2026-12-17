--
-- The Domino Half Adder -- Babbage's Hall
--
-- A computer made of nothing but dominoes standing on a table: it adds two
-- one-bit numbers, A and B, and shows the answer, CARRY and SUM, as two
-- tiles that fall over to show a 1. Push the first domino (GO); about four
-- seconds later the answer is there:
--     0 + 0 = 00     0 + 1 = 01     1 + 0 = 01     1 + 1 = 10
--
-- HOW IT COMPUTES. A falling wave is a 1; no wave is a 0. Each input has a
-- SWITCH: two dominoes, standing (1) or taken out (0) -- a gap no wave can
-- jump. Then three tricks, each checked here before it was used:
--   * Waves meeting head-on stop each other. A and B strike the two ends
--     of one line; if both come, they meet in the middle and stop.
--   * A branch off a line is taken only by a wave running toward it. Near
--     each end of that line a branch leads to SUM: the right one is taken
--     by A's wave (running right), the left one by B's. So SUM falls if A
--     or B came, but not both: SUM = A XOR B.
--   * A wave can cut another line: its last domino knocks one out of that
--     line from the side, leaving a gap. A's carry branch is a long delay
--     line (the serpentine on the left); a branch of SUM cuts it before A's
--     own wave gets there. So the carry runs through only when A came and
--     SUM didn't: A AND NOT (A XOR B) = A AND B.
--
-- KEYS
--   T  the tour: 0+0, 0+1, 1+0, 1+1, one after the other (it starts with it)
--   A  input A: 1 <-> 0 (the board is set up again)
--   B  input B: 1 <-> 0
--   G  GO: push the first domino
--   R  set the board up again, the inputs as they are
--   Z  slow motion (1/4) <-> real time
--   H  the manual (MANUAL.pdf) in the PDF viewer
--   F  how fast it goes, every 3 s in the console: frames, the physics' share
--
-- EVERY PART CAN BE PRINTED: see parts/ and README.md. The dominoes are the
-- standard 48 x 24 x 7.5 mm; they stand in the pockets of a printed
-- template (tiles 1.6 mm thick), whose walls are in the simulation too.
--
-- PHYSICS: 268 dominoes, boxes of 8 g, friction 0.4 (0.3 to 0.5 checked),
-- no bounce; the template's pocket walls as fixed boxes; 2400 steps a
-- second. Checked: all four sums right at friction 0.3, 0.4 and 0.5, with
-- every domino misplaced at random within its pocket (0.3 mm, 1.5 deg).
-- The printed dominoes' edges are rounded 0.8 mm; the simulation's are
-- square.
--
-- Units: centimetres, kilograms, seconds.
-- Headless: DA_IN="AB" (the inputs that are 1), DA_TOUR=0 (no tour: one
-- run of DA_IN), DA_RUN=seconds per sum, DA_FRICTION, DA_JIT=cm and
-- DA_SEED (every domino misplaced at random within its pocket),
-- DA_DEBUG=1 (which lines fell; 2: every domino, x fallen), DA_EXPORT=parts/layout.scad (write the
-- layout for the printed parts).
--

local common = require "common"
local function envnum(n, d) return tonumber(os.getenv(n) or "") or d end

-- ---------------------------------------------------------------------
-- this exhibit's folder, and the layout
-- ---------------------------------------------------------------------
local DIR
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/DominoAdder/" }) do
  local f = io.open(d .. "lib/domino-lines.lua", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "Domino Half Adder: can't find its folder")
local L = dofile(DIR .. "lib/domino-lines.lua")
local LINES, STARTS, INFO = dofile(DIR .. "lib/domino-layout.lua")(L).machine()
local W, H, T = L.W, L.H, L.T
local MASS = 0.008
local G = 981

-- the parts file, by its full path (for OpenSCAD, which runs elsewhere)
local SCAD
do
  local path = DIR .. "parts/domino-adder.scad"
  if hallPath then path = hallPath(path) end
  if path:sub(1, 1) ~= "/" and not path:match("^%a:[/\\]") then
    -- (the folder bpp is really in: it may have moved into the script's own,
    -- which $PWD doesn't know)
    local cwd
    local p = io.popen and io.popen("cd")
    if p then cwd = p:read("*l"); p:close() end
    if not cwd or cwd == "" or not (cwd:sub(1, 1) == "/" or cwd:match("^%a:")) then
      p = io.popen and io.popen("pwd")
      if p then cwd = p:read("*l"); p:close() end
    end
    path = (cwd or os.getenv("PWD") or ".") .. "/" .. path
  end
  local f = io.open(path, "r")
  assert(f, "Domino Half Adder: can't find its parts file at " .. path)
  f:close()
  SCAD = path
end
-- (bpp keeps each OpenSCAD part by the text asked for, not by what the
-- parts file says: a checksum of the files in the text makes a changed file
-- count as new)
local function checksum(paths)
  local sum = 0
  for _, path in ipairs(paths) do
    local f = io.open(path, "rb")
    if f then
      local data = f:read("*a"); f:close()
      for i = 1, #data do sum = (sum * 31 + data:byte(i)) % 2147483647 end   -- (every byte: one in seven can miss an edit that keeps the length)
      sum = (sum + #data) % 2147483647
    end
  end
  return sum
end
local SCAD_SUM = checksum({ SCAD, (SCAD:gsub("domino%-adder%.scad$", "layout.scad")) })
local function part(call, mass)
  return OpenSCAD("// " .. SCAD_SUM .. "\ninclude <" .. SCAD .. ">\nscale(0.1) " .. call .. ";\n", mass or 0, false)
end

-- ---------------------------------------------------------------------
-- the board: the layout's x, z (z away from you) to the exhibit's world
-- (z toward you), centred on the table
-- ---------------------------------------------------------------------
local ORDER = { "GO", "Ain", "Bin", "A", "B", "C", "Tl", "Tr", "SUM", "INH", "A3" }
local TELL = INFO.tell
local xmin, xmax, zmin, zmax = 1e9, -1e9, 1e9, -1e9
for _, n in ipairs(ORDER) do
  for _, p in ipairs(LINES[n]) do
    xmin, xmax = math.min(xmin, p.x), math.max(xmax, p.x)
    zmin, zmax = math.min(zmin, p.z), math.max(zmax, p.z)
  end
end
local XC, ZC = (xmin + xmax) / 2, (zmin + zmax) / 2
local function world(p) return p.x - XC, ZC - p.z, math.pi - p.h end

-- the printed parts' layout (DA_EXPORT): every pocket, in mm, from the
-- template's corner; and how many 200 mm tiles it takes
local MARGIN = 3
if os.getenv("DA_EXPORT") then
  local f = assert(io.open(os.getenv("DA_EXPORT"), "w"))
  f:write("// made by domino-adder.lua (DA_EXPORT): every pocket of the template, in mm\n")
  f:write("// [x, y, heading in degrees, kind: 0 domino, 1 switch domino, 2 tell-tale]\n")
  f:write("DOMINOES = [\n")
  local sw = {}
  for n, idx in pairs(INFO.switch) do sw[n] = {}; for _, i in ipairs(idx) do sw[n][i] = true end end
  local function put(p, kind)
    f:write(string.format("  [%.2f, %.2f, %.3f, %d],\n", (p.x - xmin + MARGIN) * 10, (p.z - zmin + MARGIN) * 10,
                          math.deg(p.h), kind))
  end
  for _, n in ipairs(ORDER) do
    for i, p in ipairs(LINES[n]) do put(p, (sw[n] and sw[n][i]) and 1 or 0) end
  end
  put(TELL.CARRY, 2); put(TELL.SUM, 2)
  f:write("];\n")
  f:write(string.format("TILES_X = %d;\nTILES_Y = %d;\n", math.ceil((xmax - xmin + 2 * MARGIN) / 20),
                        math.ceil((zmax - zmin + 2 * MARGIN + 8) / 20)))
  f:close()
  print("DOMINO ADDER: layout written to " .. os.getenv("DA_EXPORT"))
end

-- ---------------------------------------------------------------------
-- sliders, timing, the pause at every start
-- ---------------------------------------------------------------------
v:addParam("friction", envnum("DA_FRICTION", 0.4), 0.3, 0.5, 0.05, "domino on domino, and on the table (0.3 to 0.5 checked)")
v:addParam("speed", 1, 0.05, 2, 0.05, "simulated seconds per real second (Z: 1/4 <-> 1)")
-- (600 steps a second: every junction the machine uses falls the same as at
-- 1200 and 2400, and all four sums are right at friction 0.3 to 0.5 and on
-- 15 jittered layouts. On a slower screen 1200 ran at half real time, the
-- physics all of every frame. William, 2026-12-13.)
v:addParam("steps", envnum("DA_STEPS", 600), 600, 4800, 600, "physics steps per simulated second (600; 2400: as the junctions were first tested)")

local STEP, NSTEPS, FRAME_DT = 1 / 2400, 40, 1 / 60
local function applyTiming()
  local speed = v:getParam("speed")
  NSTEPS = math.max(1, math.floor(v:getParam("steps") * speed / 60 + 0.5))
  FRAME_DT = speed / 60
  STEP = FRAME_DT / NSTEPS
  v.animationPeriod = 16
  common.setTiming(STEP, 0, STEP)
end
-- (as in Euler's Gallery: everything stands still for HOLD_S seconds when it
-- starts, so you see how it begins; the physics is stopped too)
local HOLD_FRAMES = math.floor(envnum("HOLD_S", 0.5) * 60 + 0.5)
local holdArm, holdLeft, holdNow = false, 0, false
local function holdStart() holdArm, holdLeft = true, 0 end
local function holdPre()
  if holdLeft > 0 then
    holdLeft = holdLeft - 1
    holdNow = true
    v.timeStep = 0
    return true
  end
  if holdNow then holdNow = false; applyTiming() end
  if holdArm then holdArm, holdLeft = false, HOLD_FRAMES end
  return false
end
applyTiming()
v.gravity = btVector3(0, -G, 0)

-- ---------------------------------------------------------------------
-- the table
-- ---------------------------------------------------------------------
-- the table, by the hall's standard (exhibit-table.lua: 100 cm high, the
-- machine's footprint plus 30 cm all round)
local TABLE
do
  -- (into this exhibit's own environment: Lua 5.1 sets it after loading,
  -- 5.2 and later give it to loadfile)
  local path, f = DIR .. "../../lib/exhibit-table.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  TABLE = f()
end
-- (the machine: the template, the layout and its margin)
-- (and SLATE_EXT more on the right, for the slate: domino-adder.lua's slate)
local SLATE_EXT = 62
local top, TW, TD = TABLE.build((xmax - xmin) + 2 * MARGIN + SLATE_EXT, (zmax - zmin) + 2 * MARGIN, { x = SLATE_EXT / 2, floor = 500 })
top.friction = 1.0          -- (Bullet multiplies the two: the slider is what counts)

-- ---------------------------------------------------------------------
-- the template's pocket walls (fixed), and the dominoes
-- ---------------------------------------------------------------------
local ALL = {}
for _, n in ipairs(ORDER) do for _, p in ipairs(LINES[n]) do ALL[#ALL + 1] = p end end
local TELL_W, TELL_H, TELL_T = 4, 6, 0.4
-- (each tell-tale stands on a plinth, PLINTH high, hinged along its foot's
-- front edge to the plinth's front edge; it falls toward you about the
-- hinge and comes to rest with its top on the table, leaning back
-- asin(PLINTH / TELL_H), 30 degrees: its 1 tilted toward you, not lying
-- flat, a dark sliver from where you stand. On the plinth's corner without
-- a hinge its foot slid off, and it lay flat. William, 2026-12-12)
local PLINTH = envnum("DA_PLINTH", 3.0)
local tellPoses = { { x = TELL.CARRY.x, z = TELL.CARRY.z, h = TELL.CARRY.h, w = TELL_W, t = TELL_T },
                    { x = TELL.SUM.x, z = TELL.SUM.z, h = TELL.SUM.h, w = TELL_W, t = TELL_T } }
do
  local function addWalls(poses, y0)
    for _, w in ipairs(L.pocketWalls(poses)) do
      local x, z, h = world(w)
      local c = Cube(w.sx, L.WALL_H, w.sz, 0)
      c.trans = btTransform(btQuaternion(btVector3(0, 1, 0), h), btVector3(x, y0 + L.WALL_H / 2, z))
      c.col = "#8a6d3b"
      c.friction = 1.0
      pcall(function() c.castShadow = false end)
      -- (DA_WALLS=off: drawn, but nothing touches them: a third quicker
      -- again. The template's walls hold a domino's foot when the friction
      -- is low, under 0.3; at 0.3 to 0.5 every sum was right without them.)
      if os.getenv("DA_WALLS") == "off" then c.collides = false end
      v:add(c)
    end
  end
  addWalls(ALL, 0)
  if PLINTH <= 0 then addWalls(tellPoses, 0) end
end

local ROLE = {
  GO = "#9b1c1c", SUM = "#2f5d8c", INH = "#2f5d8c", A3 = "#2e5e3e",
}
local IVORY, BRASS = "#ede3c8", "#c9a227"
local dominoes, byLine, KEY = {}, {}, {}
local switchSet = {}
for n, idx in pairs(INFO.switch) do for _, i in ipairs(idx) do switchSet[n .. i] = true end end
for _, n in ipairs(ORDER) do
  byLine[n] = {}
  for i, p in ipairs(LINES[n]) do
    local c = Cube(W, H, T, MASS)
    local x, z, h = world(p)
    c.trans = btTransform(btQuaternion(btVector3(0, 1, 0), h), btVector3(x, H / 2, z))
    c.col = switchSet[n .. i] and BRASS or (ROLE[n] or IVORY)
    v:add(c)
    c.body:setActivationState(4)
    local d = { obj = c, line = n, i = i, x = x, z = z, h = h, switch = switchSet[n .. i] }
    dominoes[#dominoes + 1] = d
    byLine[n][i] = d
    if objectKey then KEY[objectKey(c)] = d end
  end
end

-- the tell-tales: a box to the physics, the printed tile to the eye, and
-- its two digits (inlays) carried along with it
local tells = {}
for _, k in ipairs({ "CARRY", "SUM" }) do
  local p = TELL[k]
  local x, z, h = world(p)
  local m = part("tell()")
  local shape = btBoxShape(btVector3(TELL_W / 2, TELL_H / 2, TELL_T / 2))
  local mass = 0.010
  local inertia = btVector3(mass * (TELL_H ^ 2 + TELL_T ^ 2) / 12, mass * (TELL_W ^ 2 + TELL_T ^ 2) / 12,
                            mass * (TELL_W ^ 2 + TELL_H ^ 2) / 12)
  local body = btRigidBody(mass, btDefaultMotionState(btTransform(btQuaternion(btVector3(0, 1, 0), h),
                           btVector3(x, PLINTH + TELL_H / 2, z))), shape, inertia)
  m.body = body
  m.col = "#1d1712"
  v:add(m)
  body:setActivationState(4)
  local d0, d1 = part('inlay("0")'), part('inlay("1")')
  d0.col, d1.col = IVORY, "#e0b84a"
  for _, d in ipairs({ d0, d1 }) do d.collides = false; v:add(d) end
  tells[k] = { obj = m, body = body, x = x, z = z, h = h, inlays = { d0, d1 } }
  if PLINTH > 0 then
    -- its hinge: along its foot's front edge (the side it falls to, toward
    -- the line's travel), on the plinth's front edge; the axis across it
    local last = byLine[k == "CARRY" and "A3" or "SUM"]
    last = last[#last]
    local fz = btVector3(math.sin(h), 0, math.cos(h))          -- (its local z, in the world)
    local sgn = ((x - last.x) * fz.x + (z - last.z) * fz.z) > 0 and 1 or -1
    if os.getenv("DA_DEBUG") then print(string.format("  %s: its last domino %.1f cm off, %.2f along its z", k, math.sqrt((x - last.x) ^ 2 + (z - last.z) ^ 2), (x - last.x) * fz.x + (z - last.z) * fz.z)) end
    local edge = btVector3(x + sgn * fz.x * TELL_T / 2, PLINTH, z + sgn * fz.z * TELL_T / 2)
    -- the plinth: its front face flush with the hinge (a lip in front of it
    -- held the tile flat), a little behind the tile
    local PD = TELL_T + 0.3                                    -- (parts/domino-adder.scad: PLINTH_W, PLINTH_D, PLINTH_H)
    local pl = Cube(TELL_W + 0.4, PLINTH, PD, 0)
    pl.trans = btTransform(btQuaternion(btVector3(0, 1, 0), h),
                           btVector3(edge.x - sgn * fz.x * PD / 2, PLINTH / 2, edge.z - sgn * fz.z * PD / 2))
    pl.col = "#8a6d3b"
    pl.friction = 1.0
    v:add(pl)
    local anchor = Cube(0.01, 0.01, 0.01, 0)
    anchor.collides = false
    v:add(anchor)
    anchor.trans = btTransform(btQuaternion(0, 0, 0, 1), edge)
    local QX = btQuaternion(btVector3(0, 1, 0), math.pi / 2)    -- (a hinge's axis is its frame's z: here x, across the tile)
    local hinge = btHingeConstraint(anchor.body, body, btTransform(btQuaternion(btVector3(0, 1, 0), h) * QX, btVector3(0, 0, 0)),
      btTransform(QX, btVector3(0, -TELL_H / 2, sgn * TELL_T / 2)))
    v:addConstraint(hinge)
    pcall(function() v.showConstraints = false end)
  end
  if objectKey then KEY[objectKey(m)] = { tell = k } end
end
local function carryInlays()
  for _, t in ipairs({ tells.CARRY, tells.SUM }) do
    local tr = t.body:getCenterOfMassTransform()
    for _, d in ipairs(t.inlays) do d.trans = tr end
  end
end

-- the signs: each its own size, k, and leaning back toward the camera,
-- tilt degrees, so their letters are as big as the hall's standard for
-- lettering asks from where the camera stands (HANDOFF.md section 6, step
-- 8; tools/text-sizes.py): CARRY and SUM, at the back, 2.4 m off
local function sign(text, p, dx, dz, k, tilt)
  local x, z = world(p)
  local s = part(string.format('sign("%s", %.2f, %d)', text, k, tilt))
  local o = btVector3(x + (dx or 0), 0, z + (dz or 0))
  if TEXT3D then                                -- (for tools/text-sizes.py: the letters' size)
    local t = math.rad(tilt)
    local up = btVector3(0, math.cos(t), -math.sin(t))
    TEXT3D[#TEXT3D + 1] = { kind = "word", h = 1.2 * k, up = up,
      at = btVector3(o.x, o.y + up.y * 1.1 * k, o.z + up.z * 1.1 * k + 0.27) }
  end
  s.trans = btTransform(btQuaternion(0, 0, 0, 1), o)
  s.col = "#b8932e"
  s.collides = false
  v:add(s)
  local l = part(string.format('signLetters("%s", %.2f, %d)', text, k, tilt))
  l.trans = s.trans
  l.col = "#241a10"
  l.collides = false
  v:add(l)
  return s
end
do
  local k = INFO.switch.Ain[1]
  sign("A", LINES.Ain[k], -12, 8, 2.6, 43)
  sign("B", LINES.Bin[k], 12, 8, 2.6, 43)
  sign("GO", LINES.GO[1], 0, 8, 2.2, 43)
  sign("CARRY", TELL.CARRY, -10, -10, 5.0, 22)
  sign("SUM", TELL.SUM, 10, -10, 5.0, 22)
end

-- ---------------------------------------------------------------------
-- setting up, switches, GO
-- ---------------------------------------------------------------------
local inputs = { A = 1, B = 1 }
do
  local s = os.getenv("DA_IN")
  if s then inputs.A = s:find("A") and 1 or 0; inputs.B = s:find("B") and 1 or 0 end
end

-- (a domino or tell-tale may sleep: bpp keeps every body awake, and then
-- each of the 270 standing dominoes was worked out 2400 times a second
-- while it waited for the wave: the machine ran at 0.4 of real time here,
-- its dominoes falling slowly on screen (William, 2026-12-12). Asleep, a
-- domino costs nothing; the domino that falls on it wakes it, as Bullet
-- does. Its stillness so far set past Bullet's 2 s, it sleeps at once.
-- DA_SLEEP=0: kept awake, as before.)
local SLEEP = os.getenv("DA_SLEEP") ~= "0"
local function mayRest(body)
  if not SLEEP then return end
  body:forceActivationState(1)          -- (ACTIVE_TAG: not bpp's DISABLE_DEACTIVATION)
  body:setDeactivationTime(10)
end
local function place(body, tr)
  body:setCenterOfMassTransform(tr)
  body:setLinearVelocity(btVector3(0, 0, 0))
  body:setAngularVelocity(btVector3(0, 0, 0))
  body:clearForces()
  body:activate(true)
  mayRest(body)
end
for _, d in ipairs(dominoes) do mayRest(d.obj.body) end
for _, tl in pairs(tells) do mayRest(tl.body) end
local function applyFriction()
  local f = v:getParam("friction")
  for _, d in ipairs(dominoes) do d.obj.body:setFriction(f); d.obj.body:setRestitution(0) end
  for _, t in pairs(tells) do t.body:setFriction(f); t.body:setRestitution(0) end
end

local JIT = envnum("DA_JIT", 0)            -- cm (the pocket allows 0.04)
if JIT > 0 then math.randomseed(envnum("DA_SEED", 1)) end
local t, running, goPending, reported = 0, false, false, false
local fell = {}
local function setUp()
  for _, d in ipairs(dominoes) do
    local on = not d.switch or inputs[d.line:sub(1, 1)] == 1
    if on then
      -- (DA_JIT: each one misplaced at random within its pocket, as by hand)
      local jx, jz, jh = 0, 0, 0
      if JIT > 0 then
        jx, jz = (math.random() * 2 - 1) * JIT, (math.random() * 2 - 1) * JIT
        jh = (math.random() * 2 - 1) * math.rad(1.5)
      end
      place(d.obj.body, btTransform(btQuaternion(btVector3(0, 1, 0), d.h + jh), btVector3(d.x + jx, H / 2, d.z + jz)))
    else
      -- taken out: laid flat on the table beside its pocket, out of the way
      -- (across the line, on the side toward you; the two side by side)
      local ax, az = math.cos(d.h), -math.sin(d.h)
      if az < 0 then ax, az = -ax, -az end
      local off = 9 + (d.i % 2) * 6
      local q = btQuaternion(btVector3(0, 1, 0), d.h) * btQuaternion(btVector3(1, 0, 0), math.pi / 2)
      place(d.obj.body, btTransform(q, btVector3(d.x + off * ax, T / 2 + 0.01, d.z + off * az)))
    end
  end
  for _, tl in pairs(tells) do
    place(tl.body, btTransform(btQuaternion(btVector3(0, 1, 0), tl.h), btVector3(tl.x, PLINTH + TELL_H / 2, tl.z)))
  end
  carryInlays()
  applyFriction()
  fell, t, running, reported = {}, 0, false, false
  goPending = true
  holdStart()
end

local clicked = {}                      -- (the dominoes and tell-tales that have clicked this sum: the sound, below)
local function push()
  clicked = {}                          -- (a new sum: every domino clicks again)
  local d = byLine.GO[1]
  d.obj.body:activate(true)             -- (asleep, it wouldn't move)
  local h, w = d.h, 4
  d.obj.body:setAngularVelocity(btVector3(w * math.cos(h), 0, -w * math.sin(h)))
  d.obj.body:setLinearVelocity(btVector3(w * H / 2 * math.sin(h), w * T / 2, w * H / 2 * math.cos(h)))
  running, t = true, 0
end

-- ---------------------------------------------------------------------
-- the tour, and reading the answer
-- ---------------------------------------------------------------------
local RUN_S = envnum("DA_RUN", 6.5)         -- (the longest a sum runs: it's read as soon as all is still)
-- (the sum is over when no wave is left: no domino or tell-tale that
-- hasn't fallen -- leaning less than WAVE_LEAN degrees, a tell-tale less
-- than its rest -- turning faster than WAVE_W, for WAVE_S. A wave's front
-- domino turns at 5 to 20 rad/s. Waiting for all to be still kept the
-- answer back up to a second of the machine's time, several on screen: a
-- fallen domino now and then slips in its pocket. William, 2026-12-12:
-- "it should be immediate")
local WAVE_LEAN, WAVE_W, WAVE_S = 60, 1.5, 0.05
local NEXT_S = envnum("DA_NEXT", 3)         -- (on the tour: the answer shown that long, counted down, before the next sum)
local TOUR = { { 0, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 } }
local tour = (os.getenv("DA_TOUR") or "1") ~= "0" and 1 or nil
local table_ = {}

local function down(body)
  return body:getCenterOfMassTransform():getBasis():getColumn(1).y < math.cos(math.rad(45))
end
local function answer()
  return down(tells.CARRY.body) and 1 or 0, down(tells.SUM.body) and 1 or 0
end
local function report()
  local c, s = answer()
  local want = inputs.A + inputs.B
  local ok = (2 * c + s) == want
  print(string.format("  %d + %d  ->  CARRY %d  SUM %d   (%d%d in binary: %d)  %s", inputs.A, inputs.B, c, s, c, s,
                      2 * c + s, ok and "right" or "WRONG"))
  if os.getenv("DA_DEBUG") then
    local parts = {}
    for _, n in ipairs(ORDER) do
      local k, str = 0, ""
      for _, d in ipairs(byLine[n]) do
        local f = down(d.obj.body)
        if f then k = k + 1 end
        str = str .. (f and "x" or ".")
      end
      parts[#parts + 1] = string.format("%s %d/%d %s", n, k, #byLine[n], (#str <= 30 or os.getenv("DA_DEBUG") == "2") and str or "")
    end
    print("    fell: " .. table.concat(parts, " | "))
    local function lean(t)                    -- (degrees from upright: 90 lying flat; on its plinth, more)
      local u = t.body:getCenterOfMassTransform():getBasis():getColumn(1)
      return math.deg(math.acos(math.max(-1, math.min(1, u.y))))
    end
    local function at(t) local o = t.body:getCenterOfMassPosition(); return string.format("%.1f %.1f %.1f", o.x - t.x, o.y, o.z - t.z) end
    print(string.format("    the tell-tales lean: CARRY %.0f, SUM %.0f degrees  (CARRY at %s, SUM at %s from their places)", lean(tells.CARRY), lean(tells.SUM), at(tells.CARRY), at(tells.SUM)))
  end
  return ok
end

local waitFor = nil                         -- (on the tour, the answer shown: { t0 = the clock, f = frames } since)
local function startCase()
  if tour then inputs.A, inputs.B = TOUR[tour][1], TOUR[tour][2] end
  setUp()
end
if tour then print("\nDOMINO HALF ADDER -- the tour: all four sums") end

-- ---------------------------------------------------------------------
-- the slate on the table's right, beside the machine: what the console
-- says. Which sum is running, its answer, and on the tour how long till
-- the next and when it is over: the sums ran one after another with a long
-- still wait and nothing to say what was coming (William, 2026-12-12). The
-- exhibit's, not printed. Sized to the hall's standard for lettering
-- (HANDOFF.md section 6, step 8; tools/text-sizes.py).
-- ---------------------------------------------------------------------
local SLATE
do
  local SIGN = dofile(DIR .. "../../lib/slate-sign.lua")
  local function pic(name)
    local p = DIR .. "slate/" .. name .. ".png"
    if hallPath then p = hallPath(p) end
    return p
  end
  -- (read from 2.4 m: a short line and three rows, as big as the
  -- standard asks from there; turned toward the camera, leaning back)
  local K = envnum("DA_SLATE_K", 1.3)
  local W, H = 44 * K, 35.5 * K
  local s = SIGN.new { at = btVector3(TW / 2 - SLATE_EXT / 2, 1.0, envnum("DA_SLATE_Z", -15)), turn = envnum("DA_SLATE_TURN", 0),
    lean = envnum("DA_SLATE_LEAN", 25), w = W, h = H, pic = pic, lib = DIR .. "../../lib/" }
  local SH = 6.4 * K
  s.say = s.tile(40 * K, SH, 0, H - 0.5 - SH / 2, "say-ready")
  s.hold(s.say)
  local GH = 8.4 * K
  local GW, GN, D = GH * 100 / 130, GH * 50 / 130, 9.2 * K
  s.rows, s.labels = {}, {}
  for i, key in ipairs({ "sum", "answer" }) do
    local y = H - 0.5 - SH - 0.3 * K - D * (i - 0.5)
    s.labels[key] = s.tile(20 * K, 4.45 * K, -W / 2 + 0.8 + 10 * K, y, i == 2 and "label-none" or "label-" .. key)
    s.rows[key] = s.glyphs(3, W / 2 - 0.8 - 3 * (GW + 0.05), y, GW, GN, GH)
  end
  -- (the count to the next sum: a line of its own, dim, across the slate)
  s.next = s.tile(40 * K, 4.9 * K, 0, H - 0.5 - SH - 0.3 * K - D * 2.5, "label-none")
  SLATE = s
end
-- (the sum's row: "0+1"; its answer, CARRY and SUM, with its label only
-- once there is one; the count, "next sum: 3 s")
local function slateSum() SLATE.number(SLATE.rows.sum, inputs.A .. "+" .. inputs.B) end
local function slateAnswer(c, s)
  SLATE.number(SLATE.rows.answer, c and (" " .. c .. s) or "   ")
  SLATE.show(SLATE.labels.answer, c and "label-answer" or "label-none")
end
local function slateNext(n) SLATE.show(SLATE.next, n and ("say-next-" .. n) or "label-none") end

-- (the moving parts, for telling when they've stopped)
local restBodies = {}
local waveBodies = {}                   -- (each with the lean it has fallen at: a domino's WAVE_LEAN, a tell-tale's 100)
for _, d in ipairs(dominoes) do restBodies[#restBodies + 1] = d.obj.body end
for _, tl in pairs(tells) do restBodies[#restBodies + 1] = tl.body end
for _, d in ipairs(dominoes) do waveBodies[#waveBodies + 1] = { d.obj.body, WAVE_LEAN } end
for _, tl in pairs(tells) do waveBodies[#waveBodies + 1] = { tl.body, 100 } end
local COS = {}
local function waveOn()                 -- (is any domino or tell-tale that hasn't fallen turning?)
  for _, e in ipairs(waveBodies) do
    local b, fallen = e[1], e[2]
    if b:getAngularVelocity():length() > WAVE_W then
      local c = COS[fallen] or math.cos(math.rad(fallen)); COS[fallen] = c
      if b:getCenterOfMassTransform():getBasis():getColumn(1).y > c then return true end
    end
  end
  return false
end
-- ---------------------------------------------------------------------
-- at rest: once the hand has nothing to do and nothing has moved for
-- REST_S, the simulation stops stepping. Nothing would change but the
-- processor's work (a machine at rest, stepped 2400 times a second, costs
-- as much as one running). The next thing for the hand to do starts it
-- again. (DA_REST=0: never rest; DA_REST_LOG=1: print the fastest
-- part's speeds each second while the hand is idle, to set REST_V, REST_W)
-- ---------------------------------------------------------------------
local REST_S = 0.5
-- (the pacing: see preSim)
local PACE = os.getenv("DA_PACE") ~= "0"
local MAX_DT = 1 / 12                    -- (200 steps a frame at most: at 0.25 s, 600, the wave fell in bursts)
local lastClock = nil
local frameDt = FRAME_DT                 -- (the machine's time this frame)
local function clock() local ok, c = pcall(function() return v:getTime() end); return ok and c or nil end
local REST_V, REST_W = 0.3, 0.1   -- cm/s and rad/s: "not moving" (just above what is left when it has settled)
local REST_ON = os.getenv("DA_REST") ~= "0"
local REST_LOG = os.getenv("DA_REST_LOG")
local restFor, resting, restLogT = 0, false, 0
local function fastest()
  local mv, mw = 0, 0
  for _, b in ipairs(restBodies) do
    mv = math.max(mv, b:getLinearVelocity():length())
    mw = math.max(mw, b:getAngularVelocity():length())
  end
  return mv, mw
end
-- (in preSim: true while at rest, and the step is skipped)
local function restPre()
  if not resting then return false end
  if (running or goPending) then
    resting, restFor = false, 0
    applyTiming()
    if REST_LOG then print('  (stepping again)') end
    return false
  end
  v.timeStep = 0
  return true
end
-- (in postSim, after a stepped frame)
local function restPost()
  if resting then return end
  if (running or goPending) then restFor = 0; return end
  local mv, mw = fastest()
  if REST_LOG then
    restLogT = restLogT + frameDt
    if restLogT >= 1 then restLogT = 0; print(string.format("  at rest? fastest part %.4f cm/s, %.4f rad/s", mv, mw)) end
  end
  if mv < REST_V and mw < REST_W then restFor = restFor + frameDt else restFor = 0 end
  if REST_ON and restFor >= REST_S then
    resting = true
    v.timeStep = 0
    if REST_LOG then print('  (at rest: not stepping)') end
  end
end

-- (each frame, as much of the machine's time as the frame took on the
-- clock, up to MAX_DT, in steps of STEP as always: a frame advanced 1/60 s
-- however long it took, and on a screen getting a few frames a second the
-- wave of 0 + 1, 3.5 s, took 45 s (William, 2026-12-12). Slower than
-- 1/60 s a frame only; headless test runs, DA_PACE=0, keep 1/60, the same
-- in every run.)
-- (F: every 3 s the console says how fast it goes: frames a second, the
-- milliseconds of a frame and of its physics, and the machine's seconds a
-- real second. So it can be told whether the physics or the drawing is
-- what holds a slow screen back.)
local meter = nil
v:addShortcut("F", function()
  if meter then meter = nil; print("  (speed: off)")
  else meter = { t0 = clock(), frames = 0, phys = 0, sim = 0 }; print("  (speed: every 3 s; F again: off)") end
end)
local function meterFrame(now, physMs, simDt)
  if not meter or not now then return end
  meter.frames, meter.phys, meter.sim = meter.frames + 1, meter.phys + physMs, meter.sim + simDt
  local span = now - meter.t0
  if span >= 3 then
    local fr = meter.frames
    print(string.format("  speed: %.1f frames a second, %.0f ms a frame, physics %.0f ms of it; the machine %.2f s a real second",
      fr / span, 1000 * span / fr, meter.phys / fr, meter.sim / span))
    meter.t0, meter.frames, meter.phys, meter.sim = now, 0, 0, 0
  end
end
v:preSim(function(N)
  local now = clock()
  local dt = 1 / 60
  if PACE and now and lastClock then dt = math.max(1 / 60, math.min(MAX_DT, now - lastClock)) end
  lastClock = now
  local n = math.max(1, math.floor(NSTEPS * dt * 60 + 0.5))
  frameDt = n * STEP
  if holdPre() then meterFrame(now, 0, 0); return end
  if restPre() then meterFrame(now, 0, 0); return end
  local p0 = meter and clock()
  for k = 1, n - 1 do v:stepSimulation(STEP, 0, STEP) end
  -- (bpp's own step after this one counted too: n of them, timed n - 1)
  if meter then meterFrame(now, (n > 1) and (clock() - p0) * 1000 * n / (n - 1) or 0, frameDt) end
end)

-- ---------------------------------------------------------------------
-- the sound: each domino clicks as it strikes the next -- leaning past
-- STRIKE degrees, where at this spacing its top meets the next one -- and a
-- tell-tale as it lands. Two clicks cut from a recording of dominoes falling
-- (sounds/make-sounds.py says which and how), one or the other at random,
-- a little louder or softer, so a wave isn't one sample over and over. At
-- most CLICKS_FRAME dominoes a frame: a slow frame can hold several. With
-- no sound device bpp's loadSound gives -1 and playSound does nothing.
-- William, 2026-12-13. DA_SOUND=0: silent. Played through
-- ../../lib/sounds.lua (2026-12-15), which logs them for the hall's
-- recording of the tour (sounds/ambient-domino-adder-*.wav,
-- ../../tools/make-ambient.py).
-- ---------------------------------------------------------------------
local snd = dofile(DIR .. "../../lib/sounds.lua").new(v, { lib = DIR .. "../../", own = DIR, maxPerFrame = 8 })
local SOUNDING = os.getenv("DA_SOUND") ~= "0"
if SOUNDING then snd:load("click", { "own:sounds/click-1.wav", "own:sounds/click-2.wav" }) end
local STRIKE = math.deg(math.asin((L.SP - T) / H))         -- (23 degrees: 2.6 cm apart, 7.5 mm thick, 4.8 cm high)
local COS_STRIKE, COS_LANDED = math.cos(math.rad(STRIKE)), math.cos(math.rad(115))
local CLICKS_FRAME = 4
local seed = 12345                                          -- (its own random numbers: DA_JIT's stay as they were)
local function rnd() seed = (seed * 1103515245 + 12345) % 2147483648; return seed / 2147483648 end
local LOUD = 0.5                                            -- (half what it was: William, 2026-12-16, "the dominoes should be quieter")
local function click(vol) snd:play("click", LOUD * vol * (0.75 + 0.25 * rnd())) end
local function sounds()
  local n = 0
  for _, d in ipairs(dominoes) do
    if not clicked[d] and d.obj.body:getCenterOfMassTransform():getBasis():getColumn(1).y < COS_STRIKE then
      clicked[d] = true
      if n < CLICKS_FRAME then click(0.6); n = n + 1 end
    end
  end
  for _, tl in pairs(tells) do
    if not clicked[tl] and tl.body:getCenterOfMassTransform():getBasis():getColumn(1).y < COS_LANDED then
      clicked[tl] = true
      click(1.0)
    end
  end
end
local soundT = 0                                            -- (the machine's time, for the sounds' log)

local fails = 0
local stillFor = 0
v:postSim(function(N)
  soundT = soundT + frameDt; snd.t = soundT; snd:frame()
  carryInlays()
  SLATE.tick()
  -- (on the tour, the answer shown NEXT_S seconds, counted down: by the
  -- clock, or by frames at 60 a second when they come faster -- a headless
  -- run's do, and its count is then by frames, the same in every run. By
  -- frames alone, at the few a second the adder gets on screen, a second
  -- took several. William, 2026-12-12)
  if waitFor then
    waitFor.f = waitFor.f + 1
    local now = 0
    pcall(function() now = v:getTime() end)
    local gone = math.max(now - waitFor.t0, waitFor.f / 60)
    if gone >= NEXT_S then waitFor = nil; slateNext(nil); startCase()
    else slateNext(math.max(1, math.ceil(NEXT_S - gone))) end
  end
  if holdNow then return end
  restPost()
  if goPending then
    goPending = false; push()
    slateSum(); slateAnswer(nil); slateNext(nil)
    SLATE.show(SLATE.say, "say-running")
    return
  end
  if not running then return end
  if SOUNDING then sounds() end
  t = t + frameDt
  -- (read as soon as no wave is left)
  if waveOn() then stillFor = 0 else stillFor = stillFor + frameDt end
  if (t >= RUN_S or (t >= 0.5 and stillFor >= WAVE_S)) and not reported then
    reported, running, stillFor = true, false, 0
    local ok = report()
    if not ok then fails = fails + 1 end
    local c, s = answer()
    slateAnswer(c, s)
    SLATE.show(SLATE.say, ok and "say-right" or "say-wrong")
    if tour then
      tour = tour + 1
      if tour > #TOUR then
        tour = nil
        print(fails == 0 and "  all four right." or string.format("  %d WRONG.", fails))
        print("RESULT domino-adder tour: " .. (fails == 0 and "PASS" or "FAIL"))
        print("  its sounds: " .. snd:report())
        SLATE.show(SLATE.say, "say-over")
      else
        local now = 0
        pcall(function() now = v:getTime() end)
        waitFor = { t0 = now, f = 0 }
        slateNext(math.ceil(NEXT_S))
      end
    end
  end
end)

-- ---------------------------------------------------------------------
-- keys, sliders, help
-- ---------------------------------------------------------------------
local function ownWay()                      -- (off the tour: your own sum, set up and waiting for G)
  tour, waitFor = nil, nil
  slateNext(nil); slateAnswer(nil); slateSum()
  SLATE.show(SLATE.say, "say-ready")
end
v:addShortcut("T", function() tour = 1; fails = 0; waitFor = nil; print("\nthe tour: all four sums"); startCase() end)
-- (A, B: the board set up again with that input, and GO pushed, as before)
v:addShortcut("A", function() tour, waitFor = nil, nil; slateNext(nil); inputs.A = 1 - inputs.A; setUp() end)
v:addShortcut("B", function() tour, waitFor = nil, nil; slateNext(nil); inputs.B = 1 - inputs.B; setUp() end)
v:addShortcut("G", function()
  if not running then
    goPending = false; push()
    slateSum(); slateAnswer(nil); slateNext(nil)
    SLATE.show(SLATE.say, "say-running")
  end
end)
v:addShortcut("R", function() setUp(); goPending = false; ownWay() end)
-- H (or F1): this exhibit's manual (MANUAL.pdf) in the PDF viewer; in the
-- hall, the hall's own H and F1 do it
if not hallPath then
  local MANUAL = dofile(DIR .. "../../lib/open-manual.lua")
  for _, k in ipairs({ "H", "F1" }) do v:addShortcut(k, function() MANUAL.open(DIR, "the Domino Half Adder's manual") end) end
end
v:addShortcut("Z", function()
  local sp = v:getParam("speed") < 0.5 and 1 or 0.25
  v:addParam("speed", sp, 0.05, 2, 0.05, "simulated seconds per real second (Z: 1/4 <-> 1)")
  applyTiming()
end)
v:onParamChanged(function(N, name, value)
  if name == "speed" or name == "steps" then applyTiming()
  elseif name == "friction" then applyFriction() end
end)

pcall(function()
  v:setHelpText(table.concat({
    "THE DOMINO HALF ADDER  (Babbage's Hall)",
    "KEYS: G GO; A, B the inputs, 1 <-> 0; R stand them up again; T the tour; Z slow motion; F how fast it goes (console)",
    "",
    "KEYS",
    "  T  the tour: all four sums      G  GO",
    "  A  input A: 1 <-> 0             B  input B: 1 <-> 0",
    "  R  stand them all up again      Z  slow motion <-> real time",
    "  H  the manual (MANUAL.pdf, in your PDF viewer)   F  how fast it goes (console)",
    "",
    "A computer of dominoes: it adds two one-bit numbers, A and B. The",
    "answer is the two tiles at the far end, CARRY and SUM: each shows 0,",
    "and falls over to show 1.   0+0=00  0+1=01  1+0=01  1+1=10",
    "",
    "WHAT TO WATCH",
    "  The brass dominoes are the SWITCHES: standing, that input is 1;",
    "  laid aside, it is 0. The red one is GO.",
    "  A and B strike the two ends of the line across the middle. Alone,",
    "  a wave runs right along it and takes the branch up to SUM (blue).",
    "  Together, the two waves meet in the middle and stop: no SUM.",
    "  The carry (green) is A's long way round. When SUM falls, a branch of",
    "  it cuts the carry before A's wave gets there -- so the carry",
    "  finishes only when both inputs were 1: A AND B.",
    "",
    "Every part can be 3D printed: see the README in this exhibit's folder.",
  }, "\n"))
end)

if v.onHover then
  local WHAT = {
    GO = "GO: push this one and the sum begins",
    Ain = "input A: the brass pair is its switch (standing: A = 1)",
    Bin = "input B: the brass pair is its switch (standing: B = 1)",
    A = "A's feeder: it strikes the left end of the collision line",
    B = "B's feeder: it strikes the right end of the collision line",
    C = "the collision line: A's wave runs right, B's left; together they meet and stop",
    Tl = "taken only by a wave running LEFT along the collision line (B's): to SUM",
    Tr = "taken only by a wave running RIGHT along the collision line (A's): to SUM",
    SUM = "SUM = A XOR B",
    INH = "a branch of SUM: it cuts the carry line before A's wave arrives",
    A3 = "the carry: A's long way round (a delay line), cut by SUM -- so A AND B",
  }
  v:onHover(function(N, obj, x, y, z)
    local d = KEY[objectKey(obj)]
    if not d then return nil end
    if d.tell then
      local c, s = answer()
      local val = (d.tell == "CARRY") and c or s
      return string.format("the %s tell-tale: it shows %d\n(%d + %d = %d%d in binary)", d.tell, val,
                           inputs.A, inputs.B, c, s)
    end
    return WHAT[d.line] .. string.format("\n(input A = %d, B = %d)", inputs.A, inputs.B)
  end)
end

common.setCamera(btVector3(15, 95, (zmax - zmin) / 2 + MARGIN + 12 + 70), btVector3(15, 0, -5))   -- (15 cm right of what it was: the slate on the right too)
startCase()
