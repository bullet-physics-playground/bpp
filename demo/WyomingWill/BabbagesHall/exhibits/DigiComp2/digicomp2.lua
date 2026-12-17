--
-- The Digi-Comp II -- Babbage's Hall (step 2c: counting, adding, multiplying, subtracting, dividing)
--
-- E.S.R.'s Digi-Comp II (John Godfrey, 1965; made in the late 1960s) was a
-- computer of marbles: a sloping two-level board of flip-flops and switches
-- that balls roll down one at a time, and that counts, adds, subtracts,
-- multiplies and divides in binary. Built so far: the ACCUMULATOR (seven
-- flip-flops, 0 to 127), the MEMORY (four switches), the MQ (three
-- flip-flops), the DISTRIBUTOR (three), the START feeder, the switches
-- MULTIPLY, CLEAR and COUNT, and COMPLEMENT. It counts, clears, adds,
-- multiplies, complements, subtracts and divides. (AUTO comes next.)
--
-- THE FLIP-FLOP is a rocker on a pin, its centre of mass a little up the
-- slope from the pin, so it falls over to one side or the other and stays
-- there, its tail on a stop peg. Apex to the right reads 1, to the left 0.
-- A ball rolling straight down meets the roof on its raised side, rolls into
-- that cup, and its weight takes the rocker over; at the end of the swing
-- the cup tips it out. Found at 0, the rocker is set to 1 and the ball
-- leaves to the right; found at 1, it is set to 0 and the ball leaves to
-- the left. All thirteen are alike; where each side leads makes the register:
--   A: right, through a done hole to the lower level; left, the carry, on
--      to the next (out of A7, the overflow). So each ball adds one at the
--      place it comes in.
--   D: a tree. D1 sends the balls to D2 and D3 by turns, each of them by
--      turns to its two sides: four balls, four ways.
--   MQ: a staircase like A's, read the other way (1 with the apex left), so
--      each ball takes one away; a borrow out of MQ3 drops through STOP.
--
-- CLEAR: under each of A's rockers, on the lower level, is its foot, a wedge
-- that leans into the clear lane when the rocker reads 1. A ball sent down
-- the clear lane pushes every wedge it meets out of its way, which turns
-- that rocker to 0, and passes the rockers already at 0.
--
-- MULTIPLY on sends the balls to the distributor: the first of every four
-- through the MQ and on to M4, the others to M1, M3, M2. A memory switch at
-- 1 sends its ball into A at its place; at 0 it drops. So every four balls
-- add the memory to A, once for each count of the MQ; then a ball drops
-- through STOP and the hand stops. ADD is the same with the MQ at 1.
--
-- COMPLEMENT: A1 .. A6's done holes have shutters, all on one bar. Closed,
-- a ball that sets a flip-flop to 1 rolls over its hole and down a lane into
-- the next, so it turns over every flip-flop from where it came in to A7.
-- One ball with COUNT on makes A 127 - A; COMPLEMENT off, one more adds 1:
-- 128 - A, the two's complement. Adding it subtracts (the carry out of A7
-- is lost). Dividing: the divisor added to the dividend's complement, cycle
-- by cycle, the MQ counting, until A overflows (the hand watches OVERFLOW,
-- and stops at the end of that cycle).
--
-- THE SWITCHES are flaps, set by hand: each closes one of its two outlets,
-- and a ball only presses it harder against that wall.
--
-- START AND AUTO: a weight turns the feeder wheel and an anchor holds it
-- (the weight a cup of balls on a cord from a drum on the wheel's axle,
-- under the board; the fly a rotary damper on the axle's end);
-- each push on the anchor's arm (the START lever) lets one ball out. At the
-- bottom every ball lifts the trip lever; in AUTO a thread from it, up
-- beside the board and across, pulls the START lever, and the next ball
-- goes, until one drops through STOP (into a pocket: it reaches no lever).
-- MANUAL: the thread unhooked from the START lever.
--
-- KEYS
--   Space  START: a push on the START lever, one ball (AUTO: and on, to STOP)
--   U      AUTO <-> MANUAL (the thread hooked into the START lever, or off)
--   O      OVERFLOW: RUN <-> HALT (its shutter closed or open)
--   M, C, N  MULTIPLY, CLEAR, COUNT on <-> off (by hand)
--   1..7   set a flip-flop of A over by hand (1 is the 1s, 7 the 64s)
--   H J K L  the memory's 1s, 2s, 4s, 8s    8 9 0  the MQ's 1s, 2s, 4s
--   D      set the distributor to start a cycle
--   X      COMPLEMENT on <-> off
--   G      run the program chosen with the "program" slider (G again: stop;
--          see PROGRAMS, below)
--   B      the camera to the program board, close enough to read; again: back
--   W      the camera beside and under the board's top end: the weight, its
--          drum, pulley and cup, and the damper; again: back
--   T      the tour: every program in the library, in turn (it starts with it)
--   R      set it back: the balls to the top, all to 0, COUNT on, the rest off,
--          MANUAL (the weight stays where it is: the hand winds it when low)
--   Z      slow motion (1/4) <-> real time
--
-- EVERY PART CAN BE PRINTED: see parts/ and README.md. What is printed is
-- what is simulated: every wall, peg, hole, rocker, foot, flap, the wheel,
-- the anchor, the trip lever and the drive are the shapes in digicomp2-geometry.lua, from which parts/geometry.scad
-- is written.
--
-- PHYSICS: 1/2 inch steel balls (8.35 g); PLA rockers with a 1/4 inch steel
-- ball pressed into each and a PLA foot (5.45 g in all), friction 0.3, no
-- bounce, the board at 15 degrees, 2400 steps a second. The rockers and
-- flaps turn on their pins against a friction torque (DC_PF, 0.4 kg
-- cm^2/s^2: see FINDINGS.md). The weight's cup is a body, its balls in it
-- as one; its cord, as the thread, pulls and never pushes, and does not
-- stretch; the damper is a drag in step with the wheel's speed. The hand pushes the START lever, sets the switches
-- and flip-flops, puts balls from the store back into the input when it
-- runs low, and in MANUAL stops at STOP.
--
-- Units: centimetres, kilograms, seconds.
-- Headless: DC_TOUR=0 (no tour), DC_FRICTION, DC_PF (pivot friction,
-- kg cm^2/s^2), DC_TH (the slope, degrees), DC_HZ (steps a second),
-- DC_ROLL (degrees: the table not level across, down to the right),
-- DC_CUP (balls in the weight's cup, 8), DC_DAMP (the damper's drag, times
-- its rating: 0.65 to 1.35 its tolerance), DC_PUSH (the hand's push on the START lever, 300),
-- DC_EXPORT=1 (write parts/geometry.scad),
-- DC_LOG=1 (each ball's reading and the rockers' leans, each turn of the
-- wheel: how long, how fast, the cup's drop; each winding), DC_LOG=2 (also
-- every moving ball four times a second), DC_LOG=3 (where every ball is at
-- each reading), DC_CONTACTS=frame (every contact
-- of the balls, flaps and wheel at that frame: what jams), DC_PAUSE (s
-- between a reading and the next ball in the tour, 1), DC_SHOW (s the next
-- ball's path is shown before it is let go, 1.5), DC_STEP (begin the tour
-- at that program of the library), DC_PROGRAM (one program, or "all"),
-- DC_REST=0.
--

local common = require "common"
local function envnum(n, d) return tonumber(os.getenv(n) or "") or d end

-- ---------------------------------------------------------------------
-- this exhibit's folder, its geometry and its parts file
-- ---------------------------------------------------------------------
local DIR
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/DigiComp2/" }) do
  local f = io.open(d .. "lib/digicomp2-geometry.lua", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "Digi-Comp II: can't find its folder")
local G = dofile(DIR .. "lib/digicomp2-geometry.lua")
if os.getenv("DC_TH") then G.TH = envnum("DC_TH", G.TH) end
local F, WH = G.FLIP, G.WHEEL
do
  local path = DIR .. "parts/geometry.scad"
  local f = io.open(path, "r")
  if f then f:close() end
  if not f or os.getenv("DC_EXPORT") then G.writeScad(path); print("DIGI-COMP II: wrote " .. path) end
end

local SCAD
do
  local path = DIR .. "parts/digicomp2.scad"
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
  assert(f, "Digi-Comp II: can't find its parts file at " .. path)
  f:close()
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
      for i = 1, #data do sum = (sum * 31 + data:byte(i)) % 2147483647 end   -- (every byte: one in seven can miss an edit that keeps the length)
      sum = (sum + #data) % 2147483647
    end
  end
  return sum
end
local SCAD_SUM = checksum({ SCAD, (SCAD:gsub("digicomp2%.scad$", "geometry.scad")) })
local function part(call)
  local m = OpenSCAD("// " .. SCAD_SUM .. "\ninclude <" .. SCAD .. ">\nscale(0.1) " .. call .. ";\n", 0, false)
  m.collides = false
  return m
end
-- (the sign's letters from sign.scad alone: changing the machine leaves them
-- in bpp's cache)
local SIGN = (SCAD:gsub("digicomp2%.scad$", "sign.scad"))
local SIGN_SUM = checksum({ SIGN })
local function signPart(call)
  local m = OpenSCAD("// " .. SIGN_SUM .. "\ninclude <" .. SIGN .. ">\nscale(0.1) " .. call .. ";\n", 0, false)
  m.collides = false
  return m
end

-- ---------------------------------------------------------------------
-- sliders, timing, the pause at every start
-- ---------------------------------------------------------------------
local G_ = 981
v:addParam("friction", envnum("DC_FRICTION", 0.3), 0.1, 0.6, 0.05, "ball on wall, rocker and board (0.2 to 0.6 checked)")
v:addParam("speed", 1, 0.05, 2, 0.05, "simulated seconds per real second (Z: 1/4 <-> 1)")
v:addParam("steps", envnum("DC_HZ", 2400), 1200, 4800, 600, "physics steps per simulated second")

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
-- (DC_ROLL: the table not level across, by that many degrees: down to the right)
do
  local r = math.rad(envnum("DC_ROLL", 0))
  v.gravity = btVector3(G_ * math.sin(r), -G_ * math.cos(r), 0)
end

-- ---------------------------------------------------------------------
-- the board's frame in the exhibit's world, and the table
-- ---------------------------------------------------------------------
local ident = btQuaternion(0, 0, 0, 1)
local TH = math.rad(G.TH)
local cT, sT = math.cos(TH), math.sin(TH)
local BQ = btQuaternion(btVector3(1, 0, 0), TH)
local B, LB = G.board, G.lower
local YL, PT = G.YL, G.PT
local OX = -(LB.x0 + LB.x1) / 2
local OY = G.FOOT + (-YL + G.BACK) * cT + LB.z1 * sT
local OZ = -(LB.z0 + LB.z1) / 2 * cT
-- board (x, y, z) -> the exhibit's world, and back
local function W3(x, y, z) return btVector3(OX + x, OY + y * cT - z * sT, OZ + y * sT + z * cT) end
local function L3(p)
  local x, y, z = p.x - OX, p.y - OY, p.z - OZ
  return x, y * cT + z * sT, -y * sT + z * cT
end
local function yq(psi) return BQ * btQuaternion(btVector3(0, 1, 0), psi) end
local zToY = btQuaternion(btVector3(1, 0, 0), -math.pi / 2)

local TABLE
do
  -- (into this exhibit's own environment: Lua 5.1 sets it after loading,
  -- 5.2 and later give it to loadfile)
  local path, f = DIR .. "../../lib/exhibit-table.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  TABLE = f()
end
local BW, BD = LB.x1 - LB.x0, (LB.z1 - LB.z0) * cT
-- (the table wide enough for the sign on the board's left too: its width
-- and how large it's drawn, here because the table is built first)
-- (not a local: the main chunk is at Lua's 200 locals)
SIGN_SIZE = { W = 22, K = 2.5 }
SIGN_SIZE.SPAN = 1.2 + SIGN_SIZE.W * SIGN_SIZE.K                      -- (from the board's left edge to the sign's)
local top = TABLE.build(BW + SIGN_SIZE.SPAN, BD, { x = -SIGN_SIZE.SPAN / 2, floor = 400 })

-- ---------------------------------------------------------------------
-- the fixed parts: the two levels, their walls, the pegs, the posts
-- ---------------------------------------------------------------------
local KEY = {}
local fixed = {}
local function key(obj, what) if objectKey then KEY[objectKey(obj)] = what end end
local function box(x0, x1, y0, y1, z0, z1, col, tr)
  local c = Cube(x1 - x0, y1 - y0, z1 - z0, 0)
  c.trans = btTransform(BQ, W3((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
  c.col = col
  if tr then pcall(function() c.transparency = tr end) end
  v:add(c)
  fixed[#fixed + 1] = c
  return c
end
-- the upper plate: boxes round its holes (it is drawn a little see-through,
-- so the lower level shows)
-- (the boxes are for the physics and not drawn; the plate is drawn as printed)
do
  local PLATE_COL, PLATE_TR = "#1f3b4d", 1.0
  local holes = G.holes
  local zs = { B.z0, B.z1 }
  for _, h in ipairs(holes) do zs[#zs + 1] = h[3]; zs[#zs + 1] = h[4] end
  table.sort(zs)
  for i = 1, #zs - 1 do
    local a, b = zs[i], zs[i + 1]
    if b - a > 1e-6 then
      local cuts = {}
      for _, h in ipairs(holes) do if h[3] <= a + 1e-6 and h[4] >= b - 1e-6 then cuts[#cuts + 1] = h end end
      table.sort(cuts, function(p, q) return p[1] < q[1] end)
      local x = B.x0
      for _, h in ipairs(cuts) do
        if h[1] > x + 1e-6 then key(box(x, h[1], -PT, 0, a, b, PLATE_COL, PLATE_TR), "the upper plate: the balls compute on it") end
        x = math.max(x, h[2])
      end
      if B.x1 > x + 1e-6 then key(box(x, B.x1, -PT, 0, a, b, PLATE_COL, PLATE_TR), "the upper plate: the balls compute on it") end
    end
  end
end
local plateView = part("plateView()")
plateView.col = "#1f3b4d"
pcall(function() plateView.transparency = 0.35 end)
v:add(plateView)
plateView.trans = btTransform(BQ, W3(0, 0, 0))
key(plateView, "the upper plate: the balls compute on it (drawn see-through, so the lower level shows)")
local lowerBoard = box(LB.x0, LB.x1, YL - G.BACK, YL, LB.z0, LB.z1, "#e9e2cf")
key(lowerBoard, "the lower board: balls that are done roll down it to the collector")
-- (the stand: four feet under the lower board, drawn only)
local stand = part("stand()")
stand.col = "#7a5a3a"
v:add(stand)
stand.trans = btTransform(BQ, W3(0, 0, 0))

-- ---------------------------------------------------------------------
-- PARTS: a program says which parts of the machine it needs (its PARTS
-- line: the names of MANUAL section 7), and the others are taken off the
-- board while it runs, as someone building only that much would leave them
-- off. Every wall, peg, flip-flop, switch, shutter and lever knows its part
-- (G's walls and pegs say; the script says for the rest). BOARD and FEEDER
-- are always there. A fixed part away is moved far below the floor; a
-- moving one is frozen (not simulated), made untouchable, and moved there
-- too, keeping its setting. No PARTS line: the whole machine.
-- ---------------------------------------------------------------------
local parts = { NAMES = { "A", "CLEAR", "COUNT", "MULTIPLY", "MEMORY", "COMPLEMENT", "OVERFLOW", "AUTO" },
                on = {}, list = {}, AWAY = btVector3(0, -500, 0) }
for _, n in ipairs(parts.NAMES) do parts.on[n] = true end
function parts.has(tag)
  if tag == nil or tag == "BOARD" or tag == "FEEDER" then return true end
  if type(tag) == "string" then return parts.on[tag] == true end
  for _, t in ipairs(tag) do if parts.on[t] then return true end end
  return false
end
-- a fixed thing (a wall, a peg, a shutter, a drawn pin) at tr
function parts.fixed(obj, tag, tr)
  if parts.has(tag) and (tag == nil or tag == "BOARD" or tag == "FEEDER") then return nil end
  local it = { obj = obj, tag = tag, home = tr, here = true }
  parts.list[#parts.list + 1] = it
  return it
end
-- (a fixed thing that moves by hand, a shutter: where it is now)
function parts.move(it, tr)
  if not it then return end
  it.home = tr
  if it.here then it.obj.trans = tr end
end
-- a moving thing (a flip-flop, a flap, the trip lever), with what is drawn on it
parts.byBody = {}
function parts.body(body, tag)
  local it = { body = body, tag = tag, here = true, flags = body:getCollisionFlags() }
  parts.list[#parts.list + 1] = it
  parts.byBody[body] = it
  return it
end
-- (setting one that is off the board: kept for when it comes back, not put
-- on the board; true if so)
function parts.keep(body, tr)
  local it = parts.byBody[body]
  if not it or it.here then return false end
  it.home = tr
  return true
end
-- the board as the parts now on say
function parts.apply()
  for _, it in ipairs(parts.list) do
    local want = parts.has(it.tag)
    if want ~= it.here then
      it.here = want
      if it.obj then it.obj.trans = want and it.home or btTransform(ident, parts.AWAY)
      else
        local b = it.body
        local zero = btVector3(0, 0, 0)
        if want then
          b:setCollisionFlags(it.flags)
          b:forceActivationState(4)
          b:setCenterOfMassTransform(it.home)
        else
          -- (a copy: getCenterOfMassTransform gives the body's own, which
          -- would follow it away; put back there, its pin dragged it up
          -- from under the floor and flung it round: FINDINGS)
          local p = b:getCenterOfMassPosition()
          it.home = btTransform(b:getCenterOfMassTransform():getRotation(), btVector3(p.x, p.y, p.z))
          b:setCollisionFlags(it.flags + 4)              -- (CF_NO_CONTACT_RESPONSE: nothing touches it)
          b:forceActivationState(5)                      -- (DISABLE_SIMULATION: frozen, its pin too)
          b:setCenterOfMassTransform(btTransform(it.home:getRotation(), parts.AWAY))
        end
        b:setLinearVelocity(zero); b:setAngularVelocity(zero); b:clearForces()
        if want then b:activate(true) end
      end
    end
  end
end
-- these parts (a list of names), or all of them (nil)
function parts.set(names)
  for _, n in ipairs(parts.NAMES) do parts.on[n] = (names == nil) end
  for _, n in ipairs(names or {}) do parts.on[n] = true end
  parts.apply()
end
function parts.text()
  local t = {}
  for _, n in ipairs(parts.NAMES) do if parts.on[n] then t[#t + 1] = n end end
  return #t == #parts.NAMES and "every part" or ("only " .. table.concat(t, ", "))
end

local WALL_COL = { housing = "#9b1c1c", queue = "#9b1c1c", rim = "#7a5a3a", switch = "#c9a14a",
                   done = "#d9d4c5", overflow = "#9b1c1c", clear = "#2f8c5a", drop = "#c9a14a", collector = "#7a5a3a",
                   lane = "#d9d4c5", doneLane = "#b9b2d6", guide = "#d9d4c5", router = "#9fb7cc", stop = "#9b1c1c", ["return"] = "#8a8f96" }
local ROLE_TEXT = {
  housing = "the feeder's housing: it holds the balls in the wheel's notches",
  queue = "the INPUT channel: the balls waiting at the feeder",
  rim = "the board's rim",
  switch = "a switch's channels: its flap sends a ball out of one outlet or the other",
  done = "a done hole: a ball that set its flip-flop to 1 drops through it to the lower level",
  overflow = "OVERFLOW: a carry out of the 64s (the 128th ball) drops through here",
  clear = "the clear lane (lower level): a ball here pushes every flip-flop at 1 back to 0",
  drop = "a drop hole: the ball goes down to the lower level and counts nothing",
  lane = "a lane: it carries the ball on to the next part",
  guide = "a guide: it keeps a carry, falling to the next flip-flop, from drifting out past its funnel",
  doneLane = "a done lane: with COMPLEMENT on (the done hole covered) it carries the ball on into the next flip-flop",
  router = "the distributor's and the MQ's channels and funnels",
  stop = "STOP: a borrow out of the MQ (it was 0) drops through here, into a pocket: the hand stops (in AUTO, the machine does: it reaches no trip lever)",
  ["return"] = "the return lane (lower level): what the memory drops rolls down it to the collector",
  collector = "the COLLECTOR: every ball turns down the trip channel at its right (under the trip lever) to the store below, where it waits for the hand",
}
local function addWall(w, y0, y1)
  local dx, dz = w[3] - w[1], w[4] - w[2]
  local len = math.sqrt(dx * dx + dz * dz) + G.WALL_T
  local c = Cube(len, y1 - y0, G.WALL_T, 0)
  c.trans = btTransform(yq(math.atan2(-dz, dx)), W3((w[1] + w[3]) / 2, (y0 + y1) / 2, (w[2] + w[4]) / 2))
  c.col = WALL_COL[w.role] or "#d9d4c5"
  v:add(c)
  fixed[#fixed + 1] = c
  key(c, ROLE_TEXT[w.role] or "a channel: it brings the ball straight down onto the flip-flop's apex")
  parts.fixed(c, w.part, c.trans)
end
for _, w in ipairs(G.walls) do addWall(w, 0, G.WALL_H) end
for _, w in ipairs(G.lwalls) do addWall(w, YL, YL + w[5]) end
local function post(x, z, r, y0, y1, col, what, tag)
  local c = Cylinder(r, y1 - y0, 0)               -- (bpp's Cylinder: along z; stood up)
  local tr = btTransform(BQ * zToY, W3(x, (y0 + y1) / 2, z))
  c.trans = tr
  c.col = col
  v:add(c)
  fixed[#fixed + 1] = c
  key(c, what)
  parts.fixed(c, tag, tr)
end
for _, p in ipairs(G.pegs) do post(p[1], p[2], p[3], 0, G.WALL_H, "#9a9da3", "a stop peg: the flip-flop's tail rests on it", p.part) end
for _, p in ipairs(G.posts) do post(p[1], p[2], 0.5, YL, -PT, "#7a5a3a", "a post: it holds the upper plate over the lower level") end
for _, p in ipairs(G.ANCHOR.posts) do
  post(p[1], p[2], p[3], 0, p[4], "#9a9da3", "a stop for the anchor's arm: at rest it lies against one, pushed (START) against the other")
end
-- the lettering on the board
local marks = part("boardMarks()")
marks.col = "#efe6cf"
v:add(marks)
marks.trans = btTransform(BQ, W3(0, 0, 0))

local anchor = Cube(0.01, 0.01, 0.01, 0)          -- (only for the hinges to hold to: too small to see)
anchor.collides = false
v:add(anchor)
anchor.trans = btTransform(ident, btVector3(0, 0, 0))
local ground = anchor                              -- (the escapement's anchor takes the name below)

-- a body's shape: convex pieces { outline { {x, z}, ... }, y0, h } about (cx, cy, cz)
local function piecesShape(pieces, cx, cy, cz)
  local s = btCompoundShape(true)
  for _, pc in ipairs(pieces) do
    local hs = btConvexHullShape()
    for _, p in ipairs(pc[1]) do
      hs:addPoint(btVector3(p[1] - cx, pc[2] - cy, p[2] - cz), false)
      hs:addPoint(btVector3(p[1] - cx, pc[2] + pc[3] - cy, p[2] - cz), false)
    end
    hs:recalcLocalAabb()
    hs:setMargin(0.005)
    s:addChildShape(btTransform(ident, btVector3(0, 0, 0)), hs)
  end
  return s
end
-- a body on a pin at (x, z), turned phi right-handed about the board's normal
local function poseAt(x, z, cx, cy, cz, phi)
  local c, s = math.cos(phi), math.sin(phi)
  return btTransform(yq(phi), W3(x + c * cx + s * cz, cy, z - s * cx + c * cz))
end
local function pinned(body, x, y, z, cx, cz)
  local h = btHingeConstraint(anchor.body, body, btTransform(BQ * zToY, W3(x, y, z)),
                              btTransform(zToY, btVector3(-cx, 0, -cz)))
  v:addConstraint(h)
  return h
end

-- ---------------------------------------------------------------------
-- the flip-flops: rocker, steel ball, stem and foot, one body on its pin;
-- thirteen alike: A1 .. A7, D1 .. D3, MQ1 .. MQ3
-- ---------------------------------------------------------------------
local PF = envnum("DC_PF", 0.4)        -- the pins' friction (kg cm^2/s^2): see FINDINGS
local flips, flip = {}, {}
local yc = F.Y0 + F.H / 2
local flipPieces = {}
for _, pc in ipairs(F.pieces) do flipPieces[#flipPieces + 1] = { pc, F.Y0, F.H } end
for _, l in ipairs(F.lower) do flipPieces[#flipPieces + 1] = l end
local LEAN = math.rad(F.ALPHA - 0.3)              -- (set by hand: just short of its stop, then it settles)
local function flipPose(t, b) return poseAt(t.x, t.z, F.cx, yc, F.cz, b == 1 and -LEAN or LEAN) end
for i, t in ipairs(G.rockers) do
  local tr = flipPose(t, 0)
  local body = btRigidBody(F.mass, btDefaultMotionState(tr), piecesShape(flipPieces, F.cx, yc, F.cz), btVector3(F.I, F.I, F.I))
  local frame = string.format("translate([%.4f, %.4f, %.4f])", -F.cx * 10, -yc * 10, -F.cz * 10)
  local o = part(frame .. " rocker()")
  o.body = body
  o.col = t.kind == "A" and "#f4ecd6" or (t.kind == "D" and "#d7e4ef" or "#efd9d2")
  o.collides = true
  v:add(o)
  body:setCenterOfMassTransform(tr)
  body:setActivationState(4)
  local h = pinned(body, t.x, yc, t.z, F.cx, F.cz)
  if PF > 0 then h:enableAngularMotor(true, 0, PF * STEP) end
  local wt = part(frame .. " rockerWeight()")
  wt.col = "#9a9da3"
  v:add(wt)
  local foot = part(frame .. " foot()")
  foot.col = t.kind == "A" and "#2f8c5a" or "#8a8f96"
  v:add(foot)
  -- its pin (drawn only: the hinge is the pin), from the lower board up
  local pin = Cylinder(F.PIN_R, F.Y0 + F.H + 0.1 - YL, 0)
  pin.collides = false
  pin.col = "#b8bcc2"
  v:add(pin)
  pin.trans = btTransform(BQ * zToY, W3(t.x, (YL + F.Y0 + F.H + 0.1) / 2, t.z))
  local tag = t.kind == "A" and "A" or "MULTIPLY"
  parts.fixed(pin, tag, pin.trans)
  parts.body(body, tag)
  flips[i] = { t = t, name = t.name, body = body, hinge = h, obj = o, riders = { wt, foot } }
  flip[t.name] = flips[i]
  key(o, { flip = t.name }); key(foot, { foot = t.name })
end
-- a flip-flop's lean: 1 with its apex to the right (a clockwise lean as you
-- look), and the lean in degrees
local function lean(name)
  local a = flip[name].body:getCenterOfMassTransform():getBasis():getColumn(0)
  local bz = -a.y * sT + a.z * cT
  return bz > 0 and 1 or 0, math.deg(math.atan2(bz, a.x))
end
local function bitOf(n, k) return math.floor(n / 2 ^ (k - 1)) % 2 end
local function bit(k) return (lean("A" .. k)) end
-- the accumulator; the MQ (read the other way: 1 with the apex left)
local function count()
  local n = 0
  for k = 1, G.NBITS do n = n + bit(k) * 2 ^ (k - 1) end
  return n
end
local function mq()
  local n = 0
  for k = 1, 3 do n = n + (1 - lean("MQ" .. k)) * 2 ^ (k - 1) end
  return n
end
local function binary(n, w)
  local s = ""
  for k = (w or G.NBITS) - 1, 0, -1 do s = s .. math.floor(n / 2 ^ k) % 2 end
  return s
end
local function bits() return binary(count()) end

-- ---------------------------------------------------------------------
-- the switches: flaps on pins, set by hand
-- ---------------------------------------------------------------------
-- (a flap against its RIGHT wall sends the ball left. Each switch's "on"
-- sends the ball one way: MULTIPLY left, to the distributor; CLEAR right,
-- into the clear lane; COUNT left, into A1; the memory's right, into A)
local SW = G.SWITCH
local switches = {}
local swAng = math.rad(SW.ANG - 0.5)
local scz = -SW.FL / 2
local syc = SW.Y0 + SW.H / 2
local flapPieces = { { { { -SW.FT / 2, -SW.FL }, { SW.FT / 2, -SW.FL }, { SW.FT / 2, 0 }, { -SW.FT / 2, 0 } }, SW.Y0, SW.H } }
local function swPose(s, on)
  local left = (on and s.on == -1) or (not on and s.on == 1)      -- (the ball goes left)
  return poseAt(s.x, s.z, 0, syc, scz, left and -swAng or swAng)
end
for _, s in ipairs(G.switchList) do
  local tr = swPose(s, false)
  local body = btRigidBody(SW.mass, btDefaultMotionState(tr), piecesShape(flapPieces, 0, syc, scz), btVector3(SW.I, SW.I, SW.I))
  local o = part(string.format("translate([0, %.4f, %.4f]) flap()", -syc * 10, -scz * 10))
  o.body = body
  o.col = s.name:sub(1, 1) == "M" and s.name ~= "MULTIPLY" and "#b5543c" or "#c9a14a"
  o.collides = true
  v:add(o)
  body:setCenterOfMassTransform(tr)
  body:setActivationState(4)
  local h = pinned(body, s.x, syc, s.z, 0, scz)
  if PF > 0 then h:enableAngularMotor(true, 0, PF * STEP) end
  switches[s.name] = { s = s, body = body, hinge = h, obj = o, name = s.name }
  if G.switchPart[s.name] ~= "FEEDER" then parts.body(body, G.switchPart[s.name]) end
  key(o, { switch = s.name })
end
-- is a switch on (its flap sending the ball its "on" way)?
local function isOn(name)
  local sw = switches[name]
  local a = sw.body:getCenterOfMassTransform():getBasis():getColumn(2)   -- (its z axis: from its end to its pin)
  local left = a.x < 0
  return (left and sw.s.on == -1) or (not left and sw.s.on == 1)
end
-- the memory, as its switches are set
local function mem()
  local n = 0
  for k = 1, 4 do if isOn("M" .. k) then n = n + 2 ^ (k - 1) end end
  return n
end

-- ---------------------------------------------------------------------
-- COMPLEMENT: the six shutters over A1 .. A6's done holes, their pins and
-- the bar joining them: one rigid thing, slid across by hand (X). To the
-- left (on), every done hole is covered, and a ball turns over every
-- flip-flop below where it came in; to the right (off), they are open
-- ---------------------------------------------------------------------
local SHT = G.SHUTTER
local comp = { on = false }
do
  local pcs = {}
  local function circ(x, z, r, n)
    local c = {}
    for j = 0, n - 1 do local a = 2 * math.pi * j / n; c[#c + 1] = { x + r * math.cos(a), z + r * math.sin(a) } end
    return c
  end
  for _, sh in ipairs(G.shutters) do
    pcs[#pcs + 1] = { sh.pieces[1], -SHT.T, SHT.T }
    pcs[#pcs + 1] = { circ(sh.pin[1], sh.pin[2], SHT.PIN[2], 8), 0, SHT.BAR_Y0 }
  end
  pcs[#pcs + 1] = { SHT.bar, SHT.BAR_Y0, SHT.BAR_H }
  pcs[#pcs + 1] = { circ(SHT.knob[1], SHT.knob[2], SHT.KNOB_R, 12), SHT.BAR_Y0 + SHT.BAR_H, SHT.KNOB_H }
  local tr = btTransform(BQ, W3(SHT.TRAVEL, 0, 0))
  local body = btRigidBody(0, btDefaultMotionState(tr), piecesShape(pcs, 0, 0, 0), btVector3(0, 0, 0))
  local o = part("union() { for (i = [0 : len(SHUTTERS) - 1]) shutter(i); complementBar(); compKnob(); }")
  o.body = body
  o.col = "#6c7a89"
  o.collides = true
  v:add(o)
  o.trans = tr
  fixed[#fixed + 1] = o
  comp.obj, comp.body = o, body
  comp.part = parts.fixed(o, "COMPLEMENT", tr)
  key(o, { comp = true })
end
local function setComplement(on)
  comp.on = on
  parts.move(comp.part, btTransform(BQ, W3(on and 0 or SHT.TRAVEL, 0, 0)))
end
local function isComplement() return comp.on end

-- OVERFLOW: a shutter over the overflow hole, slid by its knob (G.OVF).
-- RUN, closed: the carry out of A7 rolls over it and on to the collector;
-- HALT, open (slid up the slope): it drops into a pocket, and in AUTO the
-- machine stops, as at STOP
comp.ovf = { halt = false }        -- (in COMPLEMENT's table: the main chunk is at Lua's 200 locals)
do
  local O = G.OVF
  local pcs = {}
  for _, pc in ipairs(O.pieces) do pcs[#pcs + 1] = { pc, -O.T, O.T } end
  local knob = {}
  for j = 0, 11 do local a = 2 * math.pi * j / 12; knob[#knob + 1] = { O.knob[1] + O.KNOB_R * math.cos(a), O.knob[2] + O.KNOB_R * math.sin(a) } end
  pcs[#pcs + 1] = { knob, 0, O.KNOB_H }
  local tr = btTransform(BQ, W3(0, 0, 0))
  local body = btRigidBody(0, btDefaultMotionState(tr), piecesShape(pcs, 0, 0, 0), btVector3(0, 0, 0))
  local o = part("ovfShutter()")
  o.body = body
  o.col = "#6c7a89"
  o.collides = true
  v:add(o)
  o.trans = tr
  fixed[#fixed + 1] = o
  comp.ovf.obj = o
  comp.ovf.part = parts.fixed(o, "OVERFLOW", tr)
  key(o, "OVERFLOW: a shutter over the overflow hole. RUN (closed, knob down the slope): the carry out of A7 rolls over it and on; HALT (open, O): it drops into a pocket, and in AUTO the machine stops")
end
function comp.ovf.set(halt)
  comp.ovf.halt = halt
  parts.move(comp.ovf.part, btTransform(BQ, W3(0, 0, halt and -G.OVF.TRAVEL or 0)))
end
function comp.ovf.isHalt() return comp.ovf.halt end

-- ---------------------------------------------------------------------
-- the feeder: a wheel of four notches on a pin (START)
-- ---------------------------------------------------------------------
-- START: the feeder wheel, now turned by a weight (wound up by hand) and
-- held by an ANCHOR, as a clock's wheel is by its escapement (see
-- G.ANCHOR in digicomp2-geometry.lua): each push on the anchor's arm (the
-- START lever) lets the wheel round a quarter turn, one ball. The hand
-- pushes it (Space); in AUTO, a ball arriving at the bottom does.
-- (The weight and the fly are parts: a cup of balls on a cord from a drum on
-- the wheel's axle, and a rotary damper on the axle's end: the drive,
-- below, and G.DRIVE.)
local DR = G.DRIVE
local drive = { u = 0, psi = 0, winding = false, winds = 0,
  -- the damper's drag: rated 0.2 N cm (2 mN m) at 20 rpm, taken as rising
  -- in step with the speed, so c = torque / speed (kg cm^2/s: 1 mN m = 10
  -- kg cm^2/s^2); DC_DAMP scales it (its tolerance, +-35%: 0.65 to 1.35)
  c = envnum("DC_DAMP", 1) * (0.2e-2 * 1e4) / (20 * 2 * math.pi / 60),
  balls = math.floor(envnum("DC_CUP", DR.CUP.BALLS)),   -- (balls in the cup: the weight)
  windV = 5,                                            -- (cm of cord a second: the hand winding)
}
local PUSH_T = envnum("DC_PUSH", 300)     -- the hand's push on the START lever (torque at the anchor's pin)
local PUSH_S = 0.3                        -- (s: how long the hand pushes it)
local wheel, anchor
do
  local wy = WH.Y0 + WH.H / 2
  local wp = {}
  for _, pc in ipairs(WH.pieces) do wp[#wp + 1] = { pc, WH.Y0, WH.H } end
  for _, pc in ipairs(WH.starPieces) do wp[#wp + 1] = pc end
  -- (with what turns with it under the board: the axle, the ratchet, the
  -- drum, the coupler and the damper's rotor)
  local wm, wI = WH.mass + WH.starMass, WH.I + WH.starI + DR.I_TURN + DR.I_DRUM
  local tr = btTransform(BQ, W3(WH.x, wy, WH.z))
  local body = btRigidBody(wm, btDefaultMotionState(tr), piecesShape(wp, 0, wy, 0), btVector3(wI, wI, wI))
  local o = part(string.format("translate([0, %.4f, 0]) wheel()", -wy * 10))
  o.body = body
  o.col = "#c9a14a"
  o.collides = true
  v:add(o)
  body:setCenterOfMassTransform(tr)
  body:setActivationState(4)
  local h = pinned(body, WH.x, wy, WH.z, 0, 0)
  local star = part(string.format("translate([0, %.4f, 0]) star()", -wy * 10))
  star.col = "#8a6d2a"
  v:add(star)
  wheel = { body = body, hinge = h, obj = o, star = star, y = wy, I = wI }
  key(o, "START: the feeder wheel. A weight turns it, the anchor beside it holds it; each push on the START lever lets one ball out")
  key(star, "the escape star: its four pins are what the anchor's fingers stop")
  -- the anchor, at rest, its counterweight a 1/2 inch steel ball on its arm
  local A = G.ANCHOR
  local ay = (A.Y0 + A.ARM_Y1) / 2
  local atr = poseAt(A.x, A.z, A.cx, ay, A.cz, A.REST)
  local ab = btRigidBody(A.mass, btDefaultMotionState(atr), piecesShape(A.pieces, A.cx, ay, A.cz), btVector3(A.I, A.I, A.I))
  local ao = part(string.format("translate([%.4f, %.4f, %.4f]) anchor()", -A.cx * 10, -ay * 10, -A.cz * 10))
  ao.body = ab
  ao.col = "#b8bcc2"
  ao.collides = true
  v:add(ao)
  ab:setCenterOfMassTransform(atr)
  ab:setActivationState(4)
  local ah = pinned(ab, A.x, ay, A.z, A.cx, A.cz)
  local cw = part(string.format("translate([%.4f, %.4f, %.4f]) anchorWeight()", -A.cx * 10, -ay * 10, -A.cz * 10))
  cw.col = "#9aa0a8"
  v:add(cw)
  anchor = { body = ab, hinge = ah, obj = ao, rider = cw, y = ay, push = 0 }
  key(ao, "the ANCHOR, the escapement: its fingers hold the wheel; push its arm's end (the START lever, Space) and it lets the wheel round a quarter turn, one ball")
end
-- AUTO: the trip lever at the bottom (G.TRIP), on an axle across the trip
-- channel; an arm hanging from the axle's end, beside the board; and the
-- thread from that arm's end, up beside the board to the eye at the top
-- and across to the START lever. AUTO: the thread hooked into the START
-- lever; MANUAL: unhooked (the lever still lifts for every ball, and
-- nothing follows). The thread is simulated as what it is: it can't
-- stretch, and it can pull but never push (each step, if it is taut and
-- the lever and the anchor would lengthen it, an equal pull on both ends,
-- along its two straight runs, just enough to stop that; slack, nothing).
-- It passes through the eye without friction.
local trip = { auto = false, events = 0 }
do
  local T, A = G.TRIP, G.ANCHOR
  local yE = T.yEnd - T.yA
  local function hull(pts, c)
    local hs = btConvexHullShape()
    for _, q in ipairs(pts) do hs:addPoint(btVector3(q[1] - c[1], q[2] - c[2], q[3] - c[3]), false) end
    hs:recalcLocalAabb(); hs:setMargin(0.005)
    return hs
  end
  -- (its centre of mass: in the arm, so it rests down; with the hanging
  -- arm's, a light one, 0.2 g; and its inertia)
  local DA = T.DA
  local dm = 0.0002
  local M = T.mass + dm
  local c = { dm * DA.x / M, (T.mass * yE / 2 - dm * DA.L / 2) / M, T.mass * 0.6 * T.A / M }
  local cs = btCompoundShape(true)
  for _, pts in ipairs(T.hulls) do cs:addChildShape(btTransform(ident, btVector3(0, 0, 0)), hull(pts, c)) end
  cs:addChildShape(btTransform(ident, btVector3(0, 0, 0)), hull(T.downArm, c))
  local I = T.mass * T.A * T.A / 3 + dm * DA.L * DA.L / 3
  local tr = btTransform(BQ, W3(T.xc + c[1], T.yA + c[2], T.zp + c[3]))
  local body = btRigidBody(M, btDefaultMotionState(tr), cs, btVector3(I, I, I))
  local o = part(string.format("translate([%.4f, %.4f, %.4f]) { tripLever(); tripDownArm(); }", -c[1] * 10, -c[2] * 10, -c[3] * 10))
  o.body = body
  o.col = "#c9a14a"
  o.collides = true
  v:add(o)
  body:setCenterOfMassTransform(tr)
  body:setActivationState(4)
  -- (its axle: across the channel, the board's x)
  local h = btHingeConstraint(ground.body, body, btTransform(yq(math.pi / 2), W3(T.xc, T.yA, T.zp)),
                              btTransform(btQuaternion(btVector3(0, 1, 0), math.pi / 2), btVector3(-c[1], -c[2], -c[3])))
  v:addConstraint(h)
  h:setLimit(0, 0.45, 0.9, 0.3, 1.0)                -- (0: at rest, the arm's end down; lifted, its angle grows)
  h:enableAngularMotor(true, 0, 0.05 * STEP)
  trip.body, trip.hinge, trip.obj, trip.c, trip.tr0 = body, h, o, c, tr
  parts.body(body, "AUTO")
  local axle = part("tripAxle()")              -- (its axle, a wire: drawn only; the hinge is the axle)
  axle.col = "#9aa0a8"
  pcall(function() axle.collides = false end)
  v:add(axle)
  axle.trans = btTransform(BQ, W3(0, 0, 0))
  parts.fixed(axle, "AUTO", axle.trans)
  key(o, "the TRIP LEVER (AUTO): a ball rolling under its arm lifts it; the arm hanging from its axle, beside the board, pulls the thread, and the anchor lets the next ball go")
  -- the eye, on its post at the board's edge (drawn only: the thread
  -- passes through it)
  local E = T.EYE
  local eye = part("tripEye()")
  eye.col = "#9aa0a8"
  pcall(function() eye.collides = false end)
  v:add(eye)
  eye.trans = btTransform(BQ, W3(0, 0, 0))
  parts.fixed(eye, "AUTO", eye.trans)
  key(eye, "the thread's EYE (AUTO): the thread from the trip lever comes up beside the board to here, and turns across to the START lever")
  -- the thread: where it is tied (in each body's own frame), the eye (in
  -- the world), and its two runs, drawn
  local H = T.hook
  trip.pArm = btVector3(DA.x - c[1], -DA.L - c[2], -c[3])
  trip.pHook = btVector3(0 - A.cx, H.y - anchor.y, -A.HOOK - A.cz)
  trip.eye = W3(E.x, E.y, E.z)
  local aRest = W3(T.xc + DA.x, T.yA - DA.L, T.zp)
  local kRest = W3(H.x, H.y, H.z)
  local function run(p, q)
    local r = Cube((q - p):length(), 0.03, 0.03, 0)
    r.col = "#f2ead8"
    pcall(function() r.collides = false end)
    v:add(r)
    return r
  end
  trip.run1, trip.run2 = run(aRest, trip.eye), run(trip.eye, kRest)
  trip.loose = W3(H.x + 0.6, H.y, H.z + 0.3)      -- (MANUAL: its end on a peg beside the START lever)
  key(trip.run1, "the THREAD (AUTO): from the trip lever's hanging arm, up beside the board to the eye")
  key(trip.run2, "the THREAD (AUTO): from the eye across to the START lever (hooked in: AUTO; out, on its peg: MANUAL)")
  -- (for the thread: each body's pin, its axis, its inertia about it)
  local function about(b, m, Ic, pivot, axis)
    local d = b:getCenterOfMassPosition() - pivot
    local dp = d - axis * d:dot(axis)
    return { body = b, pivot = pivot, axis = axis, I = Ic + m * dp:dot(dp) }
  end
  local ax = W3(0, 1, 0) - W3(0, 0, 0)
  trip.jL = about(body, M, I, W3(T.xc, T.yA, T.zp), btVector3(1, 0, 0))
  trip.jA = about(anchor.body, A.mass, A.I, W3(A.x, anchor.y, A.z), ax * (1 / ax:length()))
end
-- (a point of a body, in the world)
function trip.worldOf(body, p)
  local b, o = body:getCenterOfMassTransform():getBasis(), body:getCenterOfMassPosition()
  return o + b:getColumn(0) * p.x + b:getColumn(1) * p.y + b:getColumn(2) * p.z
end
function trip.length()
  local a, k = trip.worldOf(trip.body, trip.pArm), trip.worldOf(anchor.body, trip.pHook)
  return (trip.eye - a):length() + (trip.eye - k):length()
end
-- the thread, each step (see above)
function trip.pull()
  if not trip.auto then return end
  local a, k = trip.worldOf(trip.body, trip.pArm), trip.worldOf(anchor.body, trip.pHook)
  local d1, d2 = trip.eye - a, trip.eye - k
  local l1, l2 = d1:length(), d2:length()
  local L = l1 + l2
  if L < trip.L0 then return end
  local u1, u2 = d1 * (1 / l1), d2 * (1 / l2)
  local ca, ck = trip.body:getCenterOfMassPosition(), anchor.body:getCenterOfMassPosition()
  local va, vk = trip.body:getVelocityInLocalPoint(a - ca), anchor.body:getVelocityInLocalPoint(k - ck)
  local Ldot = -va:dot(u1) - vk:dot(u2)
  local function w(j, p, u) local t = (p - j.pivot):cross(u):dot(j.axis); return t * t / j.I end
  local P = (Ldot + 0.2 * (L - trip.L0) / STEP) / (w(trip.jL, a, u1) + w(trip.jA, k, u2))
  if P <= 0 then return end
  trip.body:applyImpulse(u1 * P, a - ca)
  anchor.body:applyImpulse(u2 * P, k - ck)
end
-- (a run drawn from p to q: its length as made, which hardly changes)
function trip.draw(r, p, q)
  local dx, dy, dz = L3(q); local px, py, pz = L3(p)
  dx, dy, dz = dx - px, dy - py, dz - pz
  local yaw = math.atan2(-dz, dx)
  local pitch = math.atan2(dy, math.sqrt(dx * dx + dz * dz))
  r.trans = btTransform(yq(yaw) * btQuaternion(btVector3(0, 0, 1), pitch), (p + q) * 0.5)
end

-- ---------------------------------------------------------------------
-- the drive (step 2f; G.DRIVE): the weight and the fly as parts. Under
-- the board, on the wheel's axle: the ratchet, the drum (its pawls in the
-- ratchet), the coupler and the damper (bought: Fuji Latex FRT-G2-200) in
-- its bracket. The cord from the drum runs up the slope under the board,
-- over the pulley at the top edge, and down to the CUP of balls.
-- In the simulation the cup is a body (the cup and its balls as one, the
-- balls not loose); the cord, as the thread, can't stretch and only pulls
-- (each step, if it is taut and the cup and the drum would lengthen it,
-- a pull on the cup and a turn of the wheel, just enough to stop that). It
-- runs over the pulley without friction, and its run under the board is
-- straight and fixed. The damper is a drag on the wheel, c times its speed
-- (drive.c). The ratchet is engaged except while the hand winds: then the
-- drum turns back on its own, and the cord pulls on the hand, not the wheel.
-- ---------------------------------------------------------------------
do
  local r = math.rad(envnum("DC_ROLL", 0))
  drive.grav = btVector3(G_ * math.sin(r), -G_ * math.cos(r), 0)
  drive.log = os.getenv("DC_LOG")
  -- (forward, the way the weight turns the wheel: clockwise as seen from
  -- above the board, so along the board's normal into it)
  local n = W3(0, 1, 0) - W3(0, 0, 0)
  drive.n = n * (1 / n:length())
  drive.f = drive.n * -1
  local L = DR.PUL.leave
  drive.P = W3(L[1], L[2], L[3])                 -- where the cord leaves the pulley, down
  -- the cup: a body, its origin its centre of mass (the cup and its balls)
  local C = DR.CUP
  local M = C.cupMass + drive.balls * G.BALL_MASS
  local mb = 0
  for k = 1, drive.balls do mb = mb + G.BALL_MASS * (C.BASE + G.R + 2 * G.R * math.floor((k - 1) / 4)) end
  local comY = (C.cupMass * C.comCupY + mb) / M
  local I = M * (3 * C.RO ^ 2 + C.H ^ 2) / 12
  local cs = btCompoundShape(true)
  local cyl = btCylinderShapeZ(btVector3(C.RO, C.RO, C.H / 2))
  cs:addChildShape(btTransform(zToY, btVector3(0, C.H / 2 - comY, 0)), cyl)
  drive.bail = C.H + C.BAIL - 0.2 - comY        -- (the cord's knot, up from the centre of mass)
  drive.top = drive.P - btVector3(0, DR.TOP_GAP + drive.bail, 0)  -- (wound up: the centre of mass)
  local tr = btTransform(ident, drive.top)
  local body = btRigidBody(M, btDefaultMotionState(tr), cs, btVector3(I, M * C.RO ^ 2 / 2, I))
  local o = part(string.format("translate([0, %.4f, 0]) cup()", -comY * 10))
  o.body = body
  o.col = "#c9a14a"
  o.collides = true
  v:add(o)
  body:setCenterOfMassTransform(tr)
  body:setActivationState(4)
  local bl = part(string.format("translate([0, %.4f, 0]) cupBalls(%d)", -comY * 10, drive.balls))
  bl.col = "#9aa0a8"
  v:add(bl)
  drive.cup, drive.cupObj, drive.ballsObj, drive.M = body, o, bl, M
  drive.pBail = btVector3(0, drive.bail, 0)
  drive.L0 = DR.TOP_GAP                          -- (the hanging run's length wound up)
  key(o, string.format("the WEIGHT: a printed cup of %d steel balls (%.0f g), on the cord. It turns the wheel: each\n" ..
                       "ball let out lowers it %.1f mm; the hand winds it up when it is nearly down", drive.balls, M * 1000, DR.QUARTER * 10))
  key(bl, "the weight's balls: 1/2 inch steel, as the machine's; one more or less speeds or slows it by about an eighth")
  -- what turns with the wheel under the board, drawn on it
  local wy = wheel.y
  local function rider(call, col, what)
    local r = part(string.format("translate([0, %.4f, 0]) %s", -wy * 10, call))
    r.col = col
    v:add(r)
    key(r, what)
    return r
  end
  drive.turning = {
    rider("axle()", "#9aa0a8", "the wheel's AXLE: a 3 mm steel rod, glued in the wheel; it turns in the plate and the board"),
    rider("ratchet()", "#c9a14a", "the RATCHET, glued on the axle: the drum's pawls drive it forward; winding, they click over it"),
    rider("coupler()", "#e9e2cf", "the COUPLER: it joins the axle to the damper's shaft"),
    rider("damperShaft()", "#f2ead8", "the damper's shaft"),
  }
  drive.drum = rider("drum()", "#b8562f", "the DRUM: the cord is wound on it. Its pawls drive the ratchet; the hand winds it backward\n" ..
                                         "by its knurled flange, and the pawls click over the teeth: the wheel doesn't turn")
  -- fixed: the damper's body and the brackets (drawn only)
  local function still(call, col, what)
    local s = part(call)
    s.col = col
    v:add(s)
    s.trans = btTransform(BQ, W3(0, 0, 0))
    key(s, what)
    return s
  end
  still("damperBody()", "#2b2b2b", "the FLY: a rotary damper, bought (Fuji Latex FRT-G2-200, 0.2 N cm at 20 rpm),\n" ..
                                   "silicone oil inside; on the axle's end it holds the wheel to about 3 radians a second")
  still("drumBracket()", "#7a5a3a", "the drum's bracket, screwed under the board: the damper is screwed to its plate")
  still("pulleyBracket()", "#7a5a3a", "the pulley's bracket, at the board's top edge")
  still("pulleyPin()", "#9aa0a8", "the pulley's pin")
  drive.pulley = part("pulley()")
  drive.pulley.col = "#c9a14a"
  v:add(drive.pulley)
  key(drive.pulley, "the PULLEY at the top edge: the cord comes up under the board and turns down to the cup")
  -- the cord: its run under the board (fixed), and the hanging run (in
  -- pieces a centimetre long, as many as its length needs)
  local function piece(len)
    local r = Cube(len, 0.05, 0.05, 0)
    r.col = "#f2ead8"
    pcall(function() r.collides = false end)
    v:add(r)
    key(r, "the CORD (0.5 mm braided line): from the drum, under the board, over the pulley, to the cup")
    return r
  end
  local z0, z1 = DR.PUL.z, DR.z
  local under = piece(z1 - z0)
  under.trans = btTransform(yq(math.pi / 2), W3(DR.cordX, DR.yCord, (z0 + z1) / 2))
  drive.pieces = {}
  for k = 1, math.ceil(DR.DROP + DR.TOP_GAP + 2) do drive.pieces[k] = piece(1.0) end
end
-- (the drum's angle and the cord paid out, each step; the damper's drag)
function drive.damp()
  local wf = wheel.body:getAngularVelocity():dot(drive.f)
  local J = -drive.c * wf * STEP / (1 + drive.c * STEP / wheel.I)
  wheel.body:applyTorqueImpulse(drive.f * J)
end
function drive.pull()
  local wf = wheel.body:getAngularVelocity():dot(drive.f)
  local udot
  if drive.winding then
    udot = -drive.windV
    drive.psi = drive.psi + drive.windV / DR.R * STEP
  else
    udot = DR.R * wf
    drive.psi = drive.psi - wf * STEP
  end
  drive.u = drive.u + udot * STEP
  -- (DC_LOG: each turn of the wheel, how long, how fast, how far the cup is down)
  if drive.log then
    if wf > 0.3 then drive.t, drive.wmax = (drive.t or 0) + STEP, math.max(drive.wmax or 0, wf)
    elseif drive.t and wf < 0.05 and drive.t < 0.05 then drive.t, drive.wmax = nil, nil    -- (rocking against the anchor)
    elseif drive.t and wf < 0.05 then
      print(string.format("  the wheel: turned %.2f s, at most %.2f rad/s; the cup %.1f cm down (%.0f quarter turns left)",
                          drive.t, drive.wmax, drive.u, drive.left()))
      drive.t, drive.wmax = nil, nil
    end
  end
  if drive.winding and drive.u <= 0 then drive.u = 0; drive.winding = false; drive.winds = drive.winds + 1 end
  local b = drive.cup
  local c = b:getCenterOfMassPosition()
  local a = trip.worldOf(b, drive.pBail)
  local d = drive.P - a
  local s = d:length()
  local e = s - (drive.L0 + drive.u)
  if e < 0 then return end                       -- (slack)
  local u = d * (1 / s)
  local va = b:getVelocityInLocalPoint(a - c) + drive.grav * STEP
  local Ldot = -va:dot(u) - udot
  local inv = 1 / drive.M + (drive.winding and 0 or DR.R * DR.R / wheel.I)
  local P = (Ldot + 0.2 * e / STEP) / inv
  if P <= 0 then return end
  b:applyImpulse(u * P, a - c)
  if not drive.winding then wheel.body:applyTorqueImpulse(drive.f * (DR.R * P)) end
end
-- (drawn: the drum, the pulley, the hanging cord)
function drive.draw()
  local wt = wheel.body:getCenterOfMassTransform()
  for _, r in ipairs(drive.turning) do r.trans = wt end
  drive.drum.trans = btTransform(yq(drive.psi), W3(DR.x, wheel.y, DR.z))
  drive.pulley.trans = btTransform(BQ * btQuaternion(btVector3(1, 0, 0), -drive.u / DR.PUL.R), W3(DR.cordX, DR.PUL.y, DR.PUL.z))
  local tr = drive.cup:getCenterOfMassTransform()
  drive.cupObj.trans = tr
  drive.ballsObj.trans = tr
  local a = trip.worldOf(drive.cup, drive.pBail)
  local d = a - drive.P
  local s = d:length()
  local u = d * (1 / math.max(s, 1e-6))
  local yaw = math.atan2(-u.z, u.x)
  local pitch = math.atan2(u.y, math.sqrt(u.x * u.x + u.z * u.z))
  local q = btQuaternion(btVector3(0, 1, 0), yaw) * btQuaternion(btVector3(0, 0, 1), pitch)
  local n = math.max(1, math.ceil(s))
  for k, r in ipairs(drive.pieces) do
    if k < n then r.trans = btTransform(q, drive.P + u * (k - 0.5))
    elseif k == n then r.trans = btTransform(q, a - u * 0.5)
    else r.trans = btTransform(ident, btVector3(0, -500, 0)) end
  end
end
-- (quarter turns of the wheel left before the cup is down)
function drive.left() return (DR.DROP - drive.u) / DR.QUARTER end
-- (set up: wound up, the cup at the top, still)
function drive.reset()
  drive.u, drive.psi, drive.winding = 0, 0, false
  local b = drive.cup
  b:setCenterOfMassTransform(btTransform(ident, drive.top))
  b:setLinearVelocity(btVector3(0, 0, 0))
  b:setAngularVelocity(btVector3(0, 0, 0))
  b:clearForces()
  b:activate(true)
end

-- (each step: the weight turns the wheel, as fast as the damper lets it,
-- or the hand winds it up; the anchor turns on its pin against its
-- friction, or is pushed by the hand)
local function handPre()
  trip.pull()
  -- (the wheel's speed before this step's pulls: held, the weight's pull
  -- spins it for an instant, which the anchor takes back in the step)
  local w = wheel.body:getAngularVelocity():length()
  drive.damp()
  drive.pull()
  wheel.hinge:enableAngularMotor(true, 0, PF * STEP)
  if anchor.push > 0 then
    anchor.push = anchor.push - STEP
    anchor.hinge:enableAngularMotor(true, 3.0, PUSH_T * STEP)
  else
    anchor.hinge:enableAngularMotor(true, 0, PF * STEP)
  end
  -- (busy: the hand pushing, the wheel turning, or the anchor not yet back
  -- at rest: it comes home slowly, its second finger sliding off a pin as
  -- the wheel creeps on against the damper: up to 1.8 s at the damper's
  -- rating, longer if it is stiffer (FINDINGS, step 2f); at most 8 s)
  local a = anchor.body:getCenterOfMassTransform():getBasis():getColumn(0)
  local lean = math.atan2(-a.y * sT + a.z * cT, a.x)
  anchor.since = (anchor.push > 0) and 0 or ((anchor.since or 99) + STEP)
  local home = math.abs(lean + G.ANCHOR.REST) < math.rad(1.5)
  if drive.log and anchor.push <= 0 and anchor.out and home then
    print(string.format("  the anchor: home %.2f s after the push", anchor.since))
  end
  anchor.out = (anchor.push > 0) or (anchor.out and not home)
  return anchor.push > 0 or w > 0.3 or (not home and anchor.since < 8) or drive.winding
end
local function carryRiders()
  wheel.star.trans = wheel.body:getCenterOfMassTransform()
  drive.draw()
  anchor.rider.trans = anchor.body:getCenterOfMassTransform()
  if parts.on.AUTO then
    local a = trip.worldOf(trip.body, trip.pArm)
    trip.draw(trip.run1, a, trip.eye)
    if trip.auto then trip.draw(trip.run2, trip.eye, trip.worldOf(anchor.body, trip.pHook))
    else trip.draw(trip.run2, trip.eye, trip.loose) end
  else
    -- (the thread too is AUTO's)
    trip.run1.trans = btTransform(ident, parts.AWAY); trip.run2.trans = btTransform(ident, parts.AWAY)
  end
  for _, fl in ipairs(flips) do
    local tr = fl.body:getCenterOfMassTransform()
    for _, r in ipairs(fl.riders) do r.trans = tr end
  end
end

-- ---------------------------------------------------------------------
-- the balls
-- ---------------------------------------------------------------------
local NBALLS = 12
local balls = {}
for i = 1, NBALLS do
  local b = Sphere(G.R, G.BALL_MASS)
  b.col = "#9aa0a8"
  v:add(b)
  b.body:setActivationState(4)
  balls[i] = { obj = b, body = b.body, n = i }
  key(b, { ball = i })
end
-- where the hand puts them: one in the notch about to come to the bottom,
-- one in the top notch, the rest in the channel above
local function ballHome(i)
  local wr = WH.ballR
  if i == 1 then return W3(WH.x + wr, G.R + 0.002, WH.z)
  elseif i == 2 then return W3(WH.x, G.R + 0.002, WH.z - wr) end
  return W3(WH.x, G.R + 0.002, WH.z - wr - (i - 2) * (2 * G.R + 0.005))
end
local function place(body, tr)
  body:setCenterOfMassTransform(tr)
  body:setLinearVelocity(btVector3(0, 0, 0))
  body:setAngularVelocity(btVector3(0, 0, 0))
  body:clearForces()
  body:activate(true)
end
local function setAuto(on)
  if on == trip.auto then return end
  trip.auto = on
  -- (hooked on with the lever and the anchor at rest: that is its length)
  if on then trip.L0 = trip.length(); trip.lastL = trip.L0 end
  if on and os.getenv("DC_LOG") then
    local ax = anchor.body:getCenterOfMassTransform():getBasis():getColumn(0)
    print(string.format("  AUTO: hooked with the lever at %.3f rad, the anchor at %.2f degrees, the thread %.3f cm",
                        trip.hinge:getHingeAngle(), math.deg(math.atan2(-ax.y * sT + ax.z * cT, ax.x)), trip.L0))
  end
end
local function isAuto() return trip.auto end
local function applyFriction()
  local f = v:getParam("friction")
  for _, b in ipairs(balls) do b.body:setFriction(f); b.body:setRestitution(0) end
  for _, fl in ipairs(flips) do fl.body:setFriction(f); fl.body:setRestitution(0) end
  for _, s in pairs(switches) do s.body:setFriction(f); s.body:setRestitution(0) end
  wheel.body:setFriction(f); wheel.body:setRestitution(0)
  anchor.body:setFriction(0); anchor.body:setRestitution(0)     -- (its fingers roll: FINDINGS, AUTO)
  -- (the trip lever's underside is faced with PTFE tape: 0.1 on the steel
  -- ball, whatever the slider says; Bullet multiplies the two)
  trip.body:setFriction(0.1 / math.max(f, 0.01)); trip.body:setRestitution(0)
  for _, c in ipairs(fixed) do c.body:setFriction(1.0); c.body:setRestitution(0) end   -- (Bullet multiplies the two: the slider is what counts)
end
local function ballAt(b) return L3(b.body:getCenterOfMassPosition()) end   -- (the body's: the drawing's lags a step)
-- (done: below the plate, past the collector's wall, or in STOP's pocket;
-- at rest where the hand takes it from: the store, or the pocket)
local function inPocket(x, y, z)
  return y < -PT and ((math.abs(x - G.stopPocket[1]) < 1.2 and math.abs(z - G.stopPocket[2]) < 1.6) or
                      (math.abs(x - G.overflowPocket[1]) < 1.2 and math.abs(z - G.overflowPocket[2]) < 1.6))
end
-- (a ball in the hand (b.held) is none of these: not in the collector, at
-- rest, waiting, or at STOP or OVERFLOW, whatever it passes over)
local function collected(b)
  if b.held then return false end
  local x, y, z = ballAt(b)
  return (y < -PT and z > G.ZCOL - 3) or inPocket(x, y, z)
end
local function atRest(b)
  if b.held then return false end
  local x, y, z = ballAt(b)
  return (y < -PT and z > G.TRIP.ZB - 2.5) or inPocket(x, y, z)
end
-- (how many balls are down on the lower level, in the collector or a pocket;
-- and of those, how many are still on their way to it)
function balls.below()
  local n = 0
  for _, b in ipairs(balls) do if not b.held then local _, y = ballAt(b); if y < -PT then n = n + 1 end end end
  return n
end
function balls.rolling()
  local n = 0
  for _, b in ipairs(balls) do
    if not b.held then
      local x, y, z = ballAt(b)
      if y < -PT and not collected(b) and not inPocket(x, y, z) then n = n + 1 end
    end
  end
  return n
end
local function nCollected()
  local n = 0
  for _, b in ipairs(balls) do if collected(b) then n = n + 1 end end
  return n
end
-- waiting at the feeder: in the INPUT channel or the wheel
local function waiting(b)
  if b.held then return false end
  local x, y, z = ballAt(b)
  return y > -PT and math.abs(x - WH.x) < 1.6 and z < WH.z + 0.5
end

-- ---------------------------------------------------------------------
-- THE HAND: the operator's, seen (drawn only: it touches nothing). It sets
-- the flip-flops and the switches, pushes START, hooks the thread in and
-- out, carries the balls back from the store (and the pockets) to the top,
-- and winds the weight. Each thing it does waits for it to get there: it
-- lifts clear of the walls, goes over, comes down onto the part, does it,
-- and goes on to the next; with nothing to do it waits beside the board.
-- Under the board (the drum) it goes round the right edge. Parts that
-- aren't on the board (PARTS) it doesn't visit: their settings are kept
-- for when they come back. The machine counts as busy while the hand has
-- something to do, so a program waits for it.
-- ---------------------------------------------------------------------
local hand = { q = {}, cur = nil, SPEED = 60, LIFT = 9, carried = {}, flags = {},
               on = os.getenv("DC_HAND") ~= "0" }   -- (Q: off, and what it does is done at once)
do
  local path = (SCAD:gsub("digicomp2%.scad$", "hand.scad"))
  local m = OpenSCAD("// " .. checksum({ path }) .. "\ninclude <" .. path .. ">\nscale(0.1) hand();\n", 0, false)
  m.collides = false
  m.col = "#d6a483"
  v:add(m)
  hand.obj = m
  key(m, "the HAND: the operator's (drawn: it touches nothing). It sets the switches and flip-flops, pushes START,\n" ..
         "hooks the thread in, carries the balls back to the top and winds the weight")
  -- (waiting: beside the board at the right, by the START lever)
  hand.REST = { G.board.x1 + 10, 8, G.ANCHOR.z }
  hand.pos, hand.under = { hand.REST[1], hand.REST[2], hand.REST[3] }, false
end
-- (where the fingertip is, in the board's frame; under the board, the hand
-- turned over, pointing up)
function hand.draw()
  local p = hand.pos
  -- (turned so its palm rises beyond the finger, up the slope and a little
  -- to the right: seen from the front, as the exhibit is, nothing of it
  -- comes between the eye and the fingertip)
  local q = BQ * btQuaternion(btVector3(0, 1, 0), math.rad(160))
  if hand.under then q = q * btQuaternion(btVector3(0, 0, 1), math.pi) end
  hand.obj.trans = hand.on and btTransform(q, W3(p[1], p[2], p[3])) or btTransform(ident, parts.AWAY)
  -- (the balls it carries, held in a little heap under the fingertip)
  for k, b in ipairs(hand.carried) do
    local i = k - 1
    local d = { ((i % 3) - 1) * 1.35, -1.0 - math.floor(i / 6) * 1.2, 0.9 + math.floor(i / 3) % 2 * 1.35 }
    b.body:setCenterOfMassTransform(btTransform(ident, W3(p[1] + d[1], p[2] + d[2], p[3] + d[3])))
  end
end
-- the way from where it is to a part: up clear of the walls, over, down;
-- to or from under the board, round its right edge
function hand.route(to, under)
  local f, up = hand.pos, hand.LIFT
  local side, below = G.board.x1 + 8, DR.yb - 10
  local pts = { { f[1], f[2], f[3], hand.under } }
  local function add(x, y, z, u) pts[#pts + 1] = { x, y, z, u } end
  if not hand.under and not under then
    add(f[1], math.max(f[2], up), f[3], false); add(to[1], math.max(to[2], up), to[3], false)
  elseif not hand.under and under then
    add(f[1], math.max(f[2], up), f[3], false); add(side, up, to[3], false)
    add(side, below, to[3], true); add(to[1], below, to[3], true)
  elseif hand.under and not under then
    add(f[1], below, f[3], true); add(side, below, f[3], true)
    add(side, up, f[3], false); add(to[1], math.max(to[2], up), to[3], false)
  else
    add(f[1], below, f[3], true); add(to[1], below, to[3], true)
  end
  add(to[1], to[2], to[3], under)
  local L, len = 0, { 0 }
  for i = 2, #pts do
    local a, b = pts[i - 1], pts[i]
    L = L + math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2 + (b[3] - a[3]) ^ 2)
    len[i] = L
  end
  return { pts = pts, len = len, L = L, T = hand.on and math.max(0.35, 1.25 * L / hand.SPEED) or 0 }
end
-- (along the way, s of its length)
function hand.at(r, s)
  for i = 2, #r.pts do
    if s <= r.len[i] or i == #r.pts then
      local a, b = r.pts[i - 1], r.pts[i]
      local f = (r.len[i] > r.len[i - 1]) and math.min(1, math.max(0, (s - r.len[i - 1]) / (r.len[i] - r.len[i - 1]))) or 1
      return { a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f }, (f < 0.5) and a[4] or b[4]
    end
  end
end
-- something for it to do: go to the part at p (the board's frame) and do
-- act there, then stay hold seconds (or until untilFn says so)
function hand.job(p, act, hold, under, untilFn)
  -- (off: no pause after, but for START's push)
  if not hand.on and act ~= nil and hold ~= PUSH_S then hold = 0 end
  hand.q[#hand.q + 1] = { p = p, act = act, hold = hold or 0.25, under = under or false, untilFn = untilFn }
end
function hand.busy() return #hand.q > 0 or (hand.cur ~= nil and not hand.cur.home) end
-- each frame
hand.ESCORT_Y, hand.ESCORT_EASE = 6, 0.15     -- (cm over the ball; of the way to it, each frame)
-- the ball to escort: moving on the top level, the furthest down the
-- board; none held, and none that has been down to the lower level since
-- the hand last put it in (at the board's foot a ball rolling home comes
-- up level with the plate again, by the trip lever and the store)
function hand.escortBall()
  local best, bestZ = nil, -1e9
  for _, b in ipairs(balls) do
    if b.held then b.down = nil
    else
      local _, y, z = ballAt(b)
      if y < -PT then b.down = true end
      if not b.down and y >= -PT and z > bestZ and b.body:getLinearVelocity():length() > 2.0 then best, bestZ = b, z end
    end
  end
  return best
end
function hand.update(dt)
  local c = hand.cur
  if c and c.home and #hand.q > 0 then c = nil end      -- (going back to wait: something to do instead)
  if not c then
    local j = table.remove(hand.q, 1)
    -- (nothing to do: it escorts the ball rolling on the top level, a
    -- little above it, until the ball goes down through a hole. William,
    -- 2026-12-17: "the hand would follow the ball, and the camera follow
    -- the hand")
    if not j and hand.on then
      local b = hand.escortBall()
      hand.escorting = b ~= nil
      if b then
        local x, y, z = ballAt(b)
        local p, k = hand.pos, hand.ESCORT_EASE
        hand.pos = { p[1] + (x - p[1]) * k, p[2] + (y + hand.ESCORT_Y - p[2]) * k, p[3] + (z - p[3]) * k }
        hand.under, hand.idle = false, 0
        hand.draw()
        return
      end
    else hand.escorting = false end
    if not j then
      hand.idle = (hand.idle or 0) + dt
      local R = hand.REST
      -- (home to wait, unless a program is running: then it waits where it
      -- is, for its next step, not down at the board's foot and back)
      if hand.idle > (hand.on and 1.0 or 0) and not (hand.stay and hand.stay()) and (hand.pos[1] ~= R[1] or hand.pos[2] ~= R[2] or hand.pos[3] ~= R[3]) then
        j = { p = R, home = true, hold = 0 }
      else hand.draw(); return end
    end
    hand.idle = 0
    j.r, j.t, j.phase = hand.route(j.p, j.under), 0, "go"
    hand.cur, c = j, j
  end
  c.t = c.t + dt
  if c.phase == "go" then
    local x = math.min(1, c.t / c.r.T)
    local s = x * x * (3 - 2 * x)                       -- (it eases off and on)
    hand.pos, hand.under = hand.at(c.r, s * c.r.L)
    if x >= 1 then
      c.phase, c.t = "hold", 0
      if c.act then c.act() end
    end
  elseif c.phase == "hold" then
    if (c.untilFn and c.untilFn()) or (not c.untilFn and c.t >= c.hold) then hand.cur = nil end
  end
  hand.draw()
end
-- what it does there (the same as before: the things themselves)
function hand.setFlipNow(name, b)
  local tr = flipPose(flip[name].t, b)
  if not parts.keep(flip[name].body, tr) then place(flip[name].body, tr) end
end
function hand.setSwitchNow(name, on)
  local s = switches[name]
  local tr = swPose(s.s, on)
  if not parts.keep(s.body, tr) then place(s.body, tr) end
end
-- the hand sets a flip-flop or a switch: it goes to it only if it isn't
-- set so already, and only if it is on the board
local function setFlip(name, b)
  if lean(name) == b then return end
  local t = flip[name].t
  if not parts.has(t.kind == "A" and "A" or "MULTIPLY") then hand.setFlipNow(name, b); return end
  hand.job({ t.x, F.Y0 + F.H + 0.3, t.z - 0.4 }, function() hand.setFlipNow(name, b); hand.moved() end)
end
local function setSwitch(name, on)
  if isOn(name) == on then return end
  local s = switches[name].s
  if not parts.has(G.switchPart[name]) then hand.setSwitchNow(name, on); return end
  hand.job({ s.x, SW.Y0 + SW.H + 0.3, s.z - SW.FL / 2 }, function() hand.setSwitchNow(name, on); hand.moved() end)
end
local function setBit(k, b) setFlip("A" .. k, b) end
local function setA(n) for k = 1, G.NBITS do setBit(k, bitOf(n, k)) end end
local function setMQ(n) for k = 1, 3 do setFlip("MQ" .. k, 1 - bitOf(n, k)) end end
-- the distributor set to begin a cycle: the first ball of every four goes to the MQ
local D_START = { 1, 1, 0 }
local function setD() for k = 1, 3 do setFlip("D" .. k, D_START[k]) end end
local function setM(n) for k = 1, 4 do setSwitch("M" .. k, bitOf(n, k) == 1) end end
-- the balls it carries back: it picks each one up where it lies (from a
-- pocket under the plate, through the hole over it, as with a magnet on a
-- stick), carries them all to the top and lets them into the INPUT channel:
-- on top of the balls waiting there, or, if none are, into the wheel's two
-- notches and the channel, as they are at the start
local refilled = 0
function hand.hold(b)
  local i = b.n
  if not hand.flags[i] then hand.flags[i] = b.body:getCollisionFlags() end
  b.body:setLinearVelocity(btVector3(0, 0, 0)); b.body:setAngularVelocity(btVector3(0, 0, 0))
  b.body:setCollisionFlags(hand.flags[i] + 4)
  b.body:forceActivationState(5)
  b.held = true
  hand.carried[#hand.carried + 1] = b
end
function hand.carry(list, count)
  if #list == 0 then return false end
  -- (where to pick each up: a ball in a pocket through its hole; others
  -- where they lie; near ones together)
  local stops = {}
  for _, b in ipairs(list) do
    local x, y, z = ballAt(b)
    local p
    if inPocket(x, y, z) then
      local h = (math.abs(x - G.stopPocket[1]) < 1.5 and math.abs(z - G.stopPocket[2]) < 2) and G.stop or G.overflow
      p = { h[1], 0.4, h[2] }
    else p = { x, y + G.R + 0.3, z } end
    local s
    for _, st in ipairs(stops) do
      if math.abs(st.p[1] - p[1]) < 4 and math.abs(st.p[3] - p[3]) < 4 and math.abs(st.p[2] - p[2]) < 1 then s = st; break end
    end
    if not s then s = { p = p, balls = {} }; stops[#stops + 1] = s end
    s.balls[#s.balls + 1] = b
  end
  for _, st in ipairs(stops) do
    -- (counted as taken from the collector when picked up: in AUTO a ball
    -- may be checked while the hand is on its way to the top)
    hand.job(st.p, function()
      for _, b in ipairs(st.balls) do hand.hold(b) end
      if count then refilled = refilled + #st.balls end
    end, 0.2)
  end
  -- (and lets them go at the top)
  hand.job({ WH.x, 2 * G.R + 1.6, WH.queueTop + 1.2 }, function()
    -- (the column waiting, not counting the balls in the hand, which are
    -- over the top of it: counted, the new ones went on above the hand and
    -- off the board's top)
    local w, top = 0, WH.z - WH.ballR
    for _, b in ipairs(balls) do
      if waiting(b) then local _, _, z = ballAt(b); w = w + 1; top = math.min(top, z) end
    end
    for k, b in ipairs(hand.carried) do
      b.held = nil
      b.body:setCollisionFlags(hand.flags[b.n])
      b.body:forceActivationState(4)
      local p = (w == 0) and ballHome(k) or W3(WH.x, G.R + 0.002, top - k * (2 * G.R + 0.005))
      place(b.body, btTransform(ident, p))
      b.sx = nil                                          -- (put down: no hit heard)
    end
    hand.carried = {}
    hand.moved()
  end, 0.3)
  return true
end
-- R: the balls back to the top. (With none waiting, the wheel and the
-- anchor are first set square, so the balls go into its notches: a quarter
-- turn looks the same. With some waiting, the wheel is left as it is: set
-- square under them, its notches shoved them up and off the board's top)
local function reload()
  local w = 0
  for _, b in ipairs(balls) do if waiting(b) then w = w + 1 end end
  if w == 0 or not drive.started then
    place(wheel.body, btTransform(BQ, W3(WH.x, wheel.y, WH.z)))
    local A = G.ANCHOR
    place(anchor.body, poseAt(A.x, A.z, A.cx, anchor.y, A.cz, A.REST))
  end
  anchor.push = 0
  -- (the weight: wound up once, at the start; after that, setting the
  -- machine back leaves it where it is, and the hand winds it when it is
  -- nearly down)
  if not drive.started then
    drive.started = true; drive.reset()
    for i, b in ipairs(balls) do place(b.body, btTransform(ident, ballHome(i))); b.sx = nil; b.down = nil end
    return
  end
  local list = {}
  for _, b in ipairs(balls) do if not waiting(b) then list[#list + 1] = b end end
  hand.carry(list, false)
end
-- when the INPUT runs low, the hand takes balls from the store and puts
-- them in at its top (as you would: there are twelve balls, and a multiply
-- can take more)
local REFILL_AT = 4
local function refill()
  local w = 0
  for _, b in ipairs(balls) do if waiting(b) then w = w + 1 end end
  if w >= REFILL_AT then return false end
  local list = {}
  for _, b in ipairs(balls) do if atRest(b) and w + #list < 10 then list[#list + 1] = b end end
  return hand.carry(list, true)
end
-- COMPLEMENT's knob, OVERFLOW's knob, the thread's hook in the START lever
function hand.complement(on)
  if comp.on == on then return end
  if not parts.on.COMPLEMENT then setComplement(on); return end
  local k = SHT.knob
  hand.job({ k[1] + (comp.on and 0 or SHT.TRAVEL), SHT.BAR_Y0 + SHT.BAR_H + SHT.KNOB_H + 0.3, k[2] },
           function() setComplement(on); hand.moved() end, 0.3)
end
function hand.overflow(halt)
  if comp.ovf.halt == halt then return end
  if not parts.on.OVERFLOW then comp.ovf.set(halt); return end
  local O = G.OVF
  hand.job({ O.knob[1], O.KNOB_H + 0.3, O.knob[2] - (comp.ovf.halt and O.TRAVEL or 0) },
           function() comp.ovf.set(halt); hand.moved() end, 0.3)
end
function hand.auto(on)
  if trip.auto == on then return end
  if not parts.on.AUTO then setAuto(on); return end
  local H = G.TRIP.hook
  hand.job({ H.x, H.y + 0.3, H.z }, function() setAuto(on); hand.moved() end, 0.3)
end
-- START: the hand pushes the START lever's end, and holds it while it pushes
function hand.start(fn)
  local A = G.ANCHOR
  hand.job({ A.x - math.sin(A.REST) * A.ARM, A.ARM_Y1 + 0.3, A.z - math.cos(A.REST) * A.ARM }, fn, PUSH_S)
end
-- winding: under the board, its finger on the drum's knurled flange, until
-- the weight is wound up
function hand.wind()
  hand.job({ DR.x - DR.RING.RO * 0.7, DR.yDrum - 0.2, DR.z }, function() drive.winding = true; hand.moved() end,
           0, true, function() return not drive.winding end)
end

-- ---------------------------------------------------------------------
-- the sign beside it, the exhibit's (not the machine's): what the
-- registers read. The machine shows them by its rockers' lean and its
-- switches (and the 0 and 1 printed beside them); the script reads them
-- for the sign. Under them, THIS BALL: what the next ball will do, and
-- what the accumulator was and will be (worked out from the readings, as
-- you would: see "where the next ball goes", below).
-- ---------------------------------------------------------------------
local sign, say
local SAYINGS = {
  count = "COUNT: into A1, it adds 1",
  clear = "CLEAR: down the clear lane, A to 0",
  none = "both off: it drops out, adds nothing",
  M4 = "D1, D2, the MQ less one, M4: adds 8",
  M4z = "D1, D2, the MQ less one, M4 is 0",
  M1 = "D1, D3, M1: adds 1",
  M1z = "D1, D3, M1 is 0: adds nothing",
  M3 = "D1, D2, M3: adds 4",
  M3z = "D1, D2, M3 is 0: adds nothing",
  M2 = "D1, D3, M2: adds 2",
  M2z = "D1, D3, M2 is 0: adds nothing",
  stop = "D1, D2, the MQ is 0: STOP",
  countC = "COMPLEMENT: into A1, it turns every bit over",
  M4C = "D1, D2, the MQ less one, M4: turns over the 8s and up",
  M1C = "D1, D3, M1: turns over every bit",
  M3C = "D1, D2, M3: turns over the 4s and up",
  M2C = "D1, D3, M2: turns over the 2s and up",
}
do
  -- (laid out at a size, then everything drawn K times as large: K sized
  -- to the hall's standard for lettering from its close view, V or the
  -- hall's second Tab, HANDOFF.md section 6, step 8: its numbers all one
  -- size, NUM, its words another, WRD, two thirds of it)
  local K = SIGN_SIZE.K
  local NUM, WRD = 10, 6.5
  local SW_, SH_ = SIGN_SIZE.W, 12
  local SX, SZ, TILT = -(BW / 2 + 1.2 + SW_ * K / 2), BD / 2 - 30, math.rad(-25)   -- (on the table, left of the board)
  local q = btQuaternion(btVector3(1, 0, 0), TILT)
  local back = Cube(SW_ * K, SH_ * K, 0.8, 0)
  back.col = "#1d1712"
  v:add(back)
  local up = btVector3(0, math.cos(TILT), math.sin(TILT))      -- (the sign's own up, leaning back)
  local function at(u, w, d)                                    -- (across, up, out of its face)
    return btVector3(SX + u * K, SH_ * K / 2 + 2 + up.y * w * K, SZ + up.z * w * K + d * math.cos(TILT))
  end
  back.trans = btTransform(q, at(0, 0, 0))
  local stem = Cube(2, 4, 2, 0)
  stem.col = "#2b2b2b"; stem.collides = false
  v:add(stem)
  stem.trans = btTransform(ident, btVector3(SX, 2, SZ))
  key(back, "the exhibit's sign, not the machine's: the script reads the rockers and switches for it")
  local L0 = -SW_ / 2 + 1.0
  local function measured(kind, size, u, w)      -- (for tools/text-sizes.py: the lettering's size)
    if TEXT3D then TEXT3D[#TEXT3D + 1] = { kind = kind, h = math.floor(size * K + 0.5) / 10, at = at(u, w, 0.45), up = up } end
  end
  local function line(t, size, u, w, kind)
    local m = signPart(string.format('signText("%s", %d)', t, math.floor(size * K + 0.5)))
    m.col = "#efe6cf"
    v:add(m)
    m.trans = btTransform(q, at(u, w, 0.45))
    if t ~= "=" then measured(kind or "word", size, u + #t * 0.3 * size / 10, w) end
    return m
  end
  line("THE DIGI-COMP II", WRD + 0.5, L0, 5.0)
  local AWAY = btTransform(ident, btVector3(0, -500, 0))
  -- a cell that shows one of several characters
  local function cell(chars, size, u, w, kind)
    measured(kind or "number", size, u, w)
    local c = { parts = {}, shown = nil, tr = btTransform(q, at(u, w, 0.45)) }
    for i = 1, #chars do
      local ch = chars:sub(i, i)
      local m = signPart(string.format('signText("%s", %d)', ch, math.floor(size * K + 0.5)))
      m.col = "#efe6cf"
      v:add(m)
      m.trans = AWAY
      c.parts[ch] = m
    end
    function c.show(ch)
      if c.shown == ch then return end
      if c.shown then c.parts[c.shown].trans = AWAY end
      if ch then c.parts[ch].trans = c.tr end
      c.shown = ch
    end
    return c
  end
  -- a register: its name, its bits, "=", the number
  local function register(name, nb, nd, size, w)
    line(name, WRD + 0.5, L0, w)                  -- (its name a label: the words' size)
    local p = size / 9
    local bc, dc = {}, {}
    local u = L0 + 3.2 * p
    for i = 1, nb do bc[i] = cell("01", size, u + (i - 1) * 1.15 * p, w) end
    u = u + nb * 1.15 * p + 0.3
    line("=", size, u, w)
    for i = 1, nd do dc[i] = cell("0123456789", size, u + 1.6 * p + (i - 1) * 1.15 * p, w) end
    return function(n)
      local b = binary(n, nb)
      for i = 1, nb do bc[i].show(b:sub(i, i)) end
      local d = string.format("%" .. nd .. "d", n)
      for i = 1, nd do local ch = d:sub(i, i); dc[i].show(ch ~= " " and ch or nil) end
    end
  end
  local showA = register("A", G.NBITS, 3, NUM, 3.5)
  local showM = register("M", 4, 2, NUM, 1.9)
  local showQ = register("MQ", 3, 1, NUM, 0.3)
  local bal = { cell("0123456789", NUM, L0 + 4.9, -1.3), cell("0123456789", NUM, L0 + 5.7, -1.3) }
  line("balls in:", WRD + 0.5, L0, -1.3)
  local rule = Cube((SW_ - 2) * K, 0.12, 0.1, 0)
  rule.col = "#c9a14a"; rule.collides = false
  v:add(rule)
  rule.trans = btTransform(q, at(0, -2.2, 0.45))
  line("THIS BALL", WRD + 0.5, L0, -3.0)
  -- (each saying a part of its own, shown in its place when it is the one)
  local says, shown = {}, nil
  local sayTr = btTransform(q, at(L0, -4.0, 0.45))
  measured("word", WRD, L0 + 8, -4.0)
  for k, t in pairs(SAYINGS) do
    local m = signPart(string.format('signText("%s", %d)', t, math.floor(WRD * K + 0.5)))
    m.col = "#f2c94c"
    v:add(m)
    m.trans = AWAY
    says[k] = m
  end
  line("A was", WRD, L0, -5.0)
  line("and will be", WRD, L0 + 5.0, -5.0)
  local was, will = {}, {}
  for i = 1, 3 do                                 -- (its numbers part of the line of words: sized as words)
    was[i] = cell("0123456789", WRD, L0 + 2.8 + (i - 1) * 0.5, -5.0, "word")
    will[i] = cell("0123456789", WRD, L0 + 9.9 + (i - 1) * 0.5, -5.0, "word")
  end
  local function digits(cs, n)
    local d = n and string.format("%3d", n) or "   "
    for i = 1, 3 do local ch = d:sub(i, i); cs[i].show(ch ~= " " and ch or nil) end
  end
  sign = function(n, m, q_, nb)
    showA(n); showM(m); showQ(q_)
    local e = string.format("%2d", math.min(nb, 99))
    bal[1].show(e:sub(1, 1) ~= " " and e:sub(1, 1) or nil); bal[2].show(e:sub(2, 2))
  end
  -- what the next ball will do (key: one of SAYINGS; nil clears it)
  -- (the saying and its A was / will be, as one line of words: it stays up
  -- at least lib/sign-words.lua's HOLD seconds, the hall's standard)
  local held = dofile(DIR .. "../../lib/sign-words.lua").new(function(_, line)
    local k, a0, a1 = line:match("^([^|]*)|([^|]*)|([^|]*)$")
    k = k ~= "" and k or nil
    if shown ~= k then
      if shown then says[shown].trans = AWAY end
      if k then says[k].trans = sayTr end
      shown = k
    end
    digits(was, k and tonumber(a0)); digits(will, k and tonumber(a1))
  end)
  held.hold("this ball")
  SAYINGS._held = held
  say = function(k, a0, a1)
    held.show("this ball", string.format("%s|%s|%s", k or "", k and a0 or "", k and a1 or ""))
  end
end

-- ---------------------------------------------------------------------
-- at rest: once the hand has nothing to do and nothing has moved for
-- REST_S, the simulation stops stepping (nothing would change but the
-- processor's work). The next thing for the hand to do starts it again.
-- ---------------------------------------------------------------------
local restBodies = { wheel.body, anchor.body, drive.cup }
for _, fl in ipairs(flips) do restBodies[#restBodies + 1] = fl.body end
for _, s in pairs(switches) do restBodies[#restBodies + 1] = s.body end
for _, b in ipairs(balls) do restBodies[#restBodies + 1] = b.body end
local REST_S = 0.5
local REST_V = 0.2
local REST_ON = os.getenv("DC_REST") ~= "0"
local restFor, resting = 0, false
local function fastest()
  local mv = 0
  for _, b in ipairs(restBodies) do mv = math.max(mv, b:getLinearVelocity():length()) end
  return mv
end
local handBusy = false
local queue = 0                       -- quarter turns asked for and not yet begun
local wake = 0                        -- (s: the hand has just moved something)
local function busy() return handBusy or queue > 0 or wake > 0 or hand.busy() end
local function restPre()
  if not resting then return false end
  if busy() then resting, restFor = false, 0; applyTiming(); return false end
  v.timeStep = 0
  return true
end
local still = 0                       -- how long nothing has moved (s)
local function restPost()
  local mv = fastest()
  if mv < REST_V then still = still + FRAME_DT else still = 0 end
  -- (and the top level alone: its rockers and switches, and the balls on it,
  -- not those already through to the lower level and rolling home. Kept on
  -- the balls table: the main chunk is near Lua's 200 locals)
  local up = 0
  for _, fl in ipairs(flips) do up = math.max(up, fl.body:getLinearVelocity():length()) end
  for _, sw in pairs(switches) do up = math.max(up, sw.body:getLinearVelocity():length()) end
  for _, b in ipairs(balls) do
    if not b.held then
      local _, y = ballAt(b)
      if y >= -PT then up = math.max(up, b.body:getLinearVelocity():length()) end
    end
  end
  balls.upStill = (up < REST_V) and (balls.upStill or 0) + FRAME_DT or 0
  if resting then return end
  if busy() then restFor = 0; return end
  if mv < REST_V then restFor = restFor + FRAME_DT else restFor = 0 end
  if REST_ON and restFor >= REST_S then resting = true; v.timeStep = 0 end
end
local function handMoved() wake, still = 0.3, 0 end
hand.moved = handMoved

-- STOP: the hand watches for a ball dropping through it
local stopSeen = false
local function watchStop()
  for _, b in ipairs(balls) do
    local x, y, z = ballAt(b)
    if not b.held and y < 0 and math.abs(x - G.stop[1]) < 1.2 and math.abs(z - G.stop[2]) < 1.2 then stopSeen = true end
  end
end

-- OVERFLOW: the hand watches for a ball dropping through it too (dividing,
-- it stops at the end of that cycle; see the tour)
local overSeen = false
local function watchOverflow()
  for _, b in ipairs(balls) do
    local x, y, z = ballAt(b)
    -- (through the hole, HALT, or over its shutter, RUN)
    if not b.held and math.abs(x - G.overflow[1]) < 1.2 and math.abs(z - G.overflow[2]) < 1.2 then overSeen = true end
  end
end

local dropped = 0
local function feed() queue = queue + 1 end
local function setUp()
  setA(0); setMQ(0); setD(); setM(0)
  setSwitch("MULTIPLY", false); setSwitch("CLEAR", false); setSwitch("COUNT", true)
  hand.complement(false)
  hand.overflow(false)
  reload()
  applyFriction()
  dropped, refilled, stopSeen, overSeen = 0, 0, false, false
  hand.auto(false)
  handMoved()
  holdStart()
end

-- ---------------------------------------------------------------------
-- the tour: the program library (programs/; see PROGRAMS, below), one
-- after another, every ball checked against what the machine should do
-- ---------------------------------------------------------------------
local LOG = os.getenv("DC_LOG")
local TOUR_AT_START = (os.getenv("DC_TOUR") or "1") ~= "0"
local TOUR_PAUSE = envnum("DC_PAUSE", 1.0)
local SHOW_S = envnum("DC_SHOW", 1.5)          -- (s: the next ball's path shown before it is let go)
local CONTACTS = tonumber(os.getenv("DC_CONTACTS") or "")
local frameNow = 0
-- what the machine reads now, and what one more ball should make of it
local function reading()
  return { A = count(), MQ = mq(), d = { (lean("D1")), (lean("D2")), (lean("D3")) }, M = mem(),
           mult = isOn("MULTIPLY"), clear = isOn("CLEAR"), count = isOn("COUNT"), comp = isComplement() }
end
-- (a ball into A at place k: counting on, or with COMPLEMENT on, turning
-- over every flip-flop from k up; over, if it goes out of A7 to the left)
local function intoA(a, k, c)
  if c then
    local over = bitOf(a, G.NBITS) == 1
    for j = k, G.NBITS do a = a + (1 - 2 * bitOf(a, j)) * 2 ^ (j - 1) end
    return a, over
  end
  local n = a + 2 ^ (k - 1)
  return n % 128, n >= 128
end
local function predict(s)
  local p = { A = s.A, MQ = s.MQ, d = { s.d[1], s.d[2], s.d[3] }, stop = false, over = false }
  if s.mult then
    -- (a flip-flop at 1 sends the ball left and goes to 0; at 0, right and to 1)
    local out
    if p.d[1] == 1 then
      p.d[1] = 0
      if p.d[2] == 1 then p.d[2] = 0; out = "MQ" else p.d[2] = 1; out = 3 end
    else
      p.d[1] = 1
      if p.d[3] == 1 then p.d[3] = 0; out = 2 else p.d[3] = 1; out = 1 end
    end
    if out == "MQ" then
      if p.MQ == 0 then p.MQ, p.stop, out = 7, true, nil else p.MQ, out = p.MQ - 1, 4 end
    end
    if out and bitOf(s.M, out) == 1 then p.A, p.over = intoA(p.A, out, s.comp) end
  elseif s.clear then p.A = 0
  elseif s.count then p.A, p.over = intoA(p.A, 1, s.comp) end
  return p
end
-- ---------------------------------------------------------------------
-- where the next ball goes: worked out from what the machine reads now (as
-- you would, from the rockers and the switches), drawn on the board as a
-- path, and said on the sign. The exhibit's, not the machine's: the ball
-- goes where the rockers send it, and the tour checks that it went there.
-- ---------------------------------------------------------------------
local RT = F.A + 1.4 + G.R + F.RUN                -- a flip-flop's run: its top, up from the pin
local function swTop(s) return { s.x, s.z - SW.FL - SW.DROP } end
local function swPin(s) return { s.x, s.z - 0.4 } end
local function swOut(s, side) return { s.x + side * SW.OX, s.z + SW.OUT } end
local function route(s)
  local up, low = {}, {}                          -- (points on the upper level; then on the lower)
  local key
  local function add(p) up[#up + 1] = p end
  local function into(t) add({ t.x, t.z - RT }); add({ t.x, t.z - F.A - G.R * 0.5 }) end
  local function out(t, side) add({ t.x + side * 2.3, t.z + 0.2 }) end
  local function lane(name, from)
    for i, p in ipairs(G.lanes[name]) do if i >= (from or 1) then add(p) end end
  end
  local function drop(p) add(p); low = { p, { p[1], p[2] + 1.5 } } end
  -- into A at place k: on through every 1 (the carry), out at the first 0;
  -- with COMPLEMENT on, through every flip-flop to the end (a 0's done lane
  -- leads on to the next)
  local function intoA(k)
    while true do
      local t = G.rocker["A" .. k]
      into(t)
      if bitOf(s.A, k) == 0 then
        out(t, 1)
        if not s.comp or k == G.NBITS then drop(t.done); return end
        add(t.done); lane("done " .. k, 2)
      else
        out(t, -1)
        if k == G.NBITS then drop(G.overflow); return end
      end
      k = k + 1
    end
  end
  -- a memory switch: at 1, into A; at 0, it drops
  local function memory(k)
    local m = G.switches["M" .. k]
    add(swPin(m))
    if bitOf(s.M, k) == 1 then add(swOut(m, 1)); intoA(k); key = "M" .. k .. (s.comp and "C" or "")
    else drop(m.dropHole); key = "M" .. k .. "z" end
  end
  local Wd = WH.ballR
  add({ WH.x, WH.z - Wd }); add({ WH.x + Wd, WH.z }); add({ WH.x, WH.z + Wd })
  local mu = G.switches.MULTIPLY
  add(swTop(mu)); add(swPin(mu))
  if s.mult then
    add(swOut(mu, -1))
    local R_ = G.rocker
    into(R_.D1)
    if s.d[1] == 1 then
      out(R_.D1, -1); into(R_.D2)
      if s.d[2] == 1 then
        out(R_.D2, -1)
        -- the MQ: a borrow on to the left while it finds its apex right
        local k = 1
        while true do
          local t = R_["MQ" .. k]
          into(t)
          if bitOf(s.MQ, k) == 0 then
            out(t, -1)
            if k == 3 then drop(G.stop); key = "stop"; return up, low, key end
            k = k + 1
          else
            out(t, 1)
            for j = k, 2 do lane("MQ" .. j .. " on"); add({ R_["MQ" .. (j + 1)].x + G.DX, R_["MQ" .. (j + 1)].z + G.DZ - RT }) end
            lane("MQ to M4", k == 3 and 1 or 2)
            break
          end
        end
        memory(4)
      else
        out(R_.D2, 1); lane("D2 to M3"); memory(3)
      end
    else
      out(R_.D1, 1); lane("D1 to D3"); into(R_.D3)
      if s.d[3] == 1 then out(R_.D3, -1); lane("D3 to M2"); memory(2)
      else out(R_.D3, 1); lane("D3 to M1"); memory(1) end
    end
  else
    add(swOut(mu, 1)); lane("MULTIPLY off", 2)
    local c = G.switches.CLEAR
    add(swPin(c))
    if s.clear then
      add(swOut(c, 1)); add(G.clearDrop)
      low = {}
      for _, p in ipairs(G.clearLane) do low[#low + 1] = p end
      key = "clear"
    else
      add(swOut(c, -1))
      local n = G.switches.COUNT
      add(swPin(n))
      if s.count then add(swOut(n, -1)); intoA(1); key = s.comp and "countC" or "count"
      else add(swOut(n, 1)); drop(G.countOffDrop); key = "none" end
    end
  end
  return up, low, key
end
-- the path, drawn: a dashed line a little over the plate (and over the
-- lower level), not part of the machine (nothing touches it). The dashes
-- are all alike, so the same few hundred serve every path.
local DASH, GAPD, DASH_N = 0.55, 0.35, 360
local dashes = {}
local DASH_AWAY = btTransform(ident, btVector3(0, -500, 0))
local function showPath(up, low)
  local n = 0
  local function line(P, y)
    local carry = 0                                 -- (how far along the next dash starts)
    for i = 1, #(P or {}) - 1 do
      local a, b = P[i], P[i + 1]
      local dx, dz = b[1] - a[1], b[2] - a[2]
      local len = math.sqrt(dx * dx + dz * dz)
      if len > 1e-6 then
        local q = yq(math.atan2(-dz, dx))
        local t = carry
        while t + DASH / 2 <= len do
          n = n + 1
          if n > DASH_N then return end
          local c = dashes[n]
          if not c then
            c = Cube(DASH, 0.04, 0.4, 0)
            c.collides = false
            c.col = "#ffd23f"
            v:add(c)
            dashes[n] = c
          end
          local f = (t + DASH / 2) / len
          c.trans = btTransform(q, W3(a[1] + dx * f, y, a[2] + dz * f))
          t = t + DASH + GAPD
        end
        carry = t - len
      end
    end
  end
  line(up, 0.04)
  line(low, YL + 0.04)
  for i = n + 1, #dashes do dashes[i].trans = DASH_AWAY end
end
local function hidePath() showPath(nil, nil); say(nil) end
-- before a ball: where it will go, on the board and the sign
local function preview()
  local s = reading()
  local up, low, k = route(s)
  local p = predict(s)
  showPath(up, low)
  say(k, s.A, p.A)
  local text = SAYINGS[k] .. string.format(" (A %d -> %d)", s.A, p.A)
  return text
end

local function checkBall(t)
  local now = reading()
  local p = predict(t.before)
  local c = nCollected()
  local ok = now.A == p.A and now.MQ == p.MQ and now.d[1] == p.d[1] and now.d[2] == p.d[2] and now.d[3] == p.d[3]
             and stopSeen == p.stop and t.overNow == p.over and c + refilled == dropped - (t.inFlight or 0)
  local why = ok and "right" or string.format("WRONG: should be A %d, MQ %d, D %d%d%d%s%s", p.A, p.MQ, p.d[1], p.d[2], p.d[3],
                                              p.stop and ", STOP" or "", p.over and ", OVERFLOW" or "")
  if LOG == "3" then
    for _, b in ipairs(balls) do local x, y, z = ballAt(b); print(string.format("      ball %d at %.1f %.1f %.1f%s", b.n, x, y, z, collected(b) and " (collected)" or "")) end
  end
  local an = {}
  if LOG then for _, fl in ipairs(flips) do local _, a = lean(fl.name); an[#an + 1] = string.format("%s %.0f", fl.name, a) end end
  print(string.format("    ball %d:  A %s = %d, MQ %d, D %d%d%d%s%s  (%d in the collector)  %s%s", dropped - (t.inFlight or 0), bits(), now.A, now.MQ,
                      now.d[1], now.d[2], now.d[3], stopSeen and ", STOP" or "", t.overNow and ", OVERFLOW" or "", c, why,
                      LOG and ("\n      leans " .. table.concat(an, ", ")) or ""))
  return ok
end

-- ---------------------------------------------------------------------
-- PROGRAMS: what the operator does, written down and run by the hand, line
-- by line. A program is a text file in programs/ (the library: the files
-- listed in programs/LIBRARY, in order). Each line holds steps, the same
-- keys as on the keyboard, and ';' begins a comment. The first comment
-- line is its title. Steps:
--   R                  reset: A, M and MQ 0, D set to start, COUNT on, the
--                      other switches off, COMPLEMENT off, OVERFLOW RUN, MANUAL
--   1 .. 7             turn A1 .. A7 over by hand
--   H J K L            M1 .. M4 over         8 9 0   MQ1 .. MQ3 over
--   D                  set the distributor to start a cycle
--   M C N X            MULTIPLY, CLEAR, COUNT, COMPLEMENT on <-> off
--   Space              START: one ball (MANUAL)
--   OVERFLOW HALT, OVERFLOW RUN   its shutter open (a carry out of A7
--                      drops into a pocket: in AUTO the machine stops), or closed
--   AUTO, MANUAL       the thread hooked into the START lever (the machine
--                      runs itself), or off
--   RUN                (AUTO) START once: balls go by themselves, each
--                      checked at the trip lever, until one drops through STOP
--                      (or OVERFLOW, set to HALT)
--   SET A n, SET M n, SET MQ n     set a register to n by hand
--   UNTIL STOP         balls until one drops through STOP
--   UNTIL OVERFLOW     balls until one drops through OVERFLOW
--   UNTIL CYCLE        balls until the next would begin a cycle (D1 and D2
--                      read 1); none if it would already
--   CHECK A n, CHECK M n, CHECK MQ n   say whether the register reads n
--   PARTS name ...     the parts it needs (MANUAL section 7): A, CLEAR,
--                      COUNT, MULTIPLY (with D, MQ and STOP), MEMORY,
--                      COMPLEMENT, OVERFLOW (the shutter: HALT), AUTO. The
--                      others are taken off the board while it runs; a
--                      step that needs one it didn't name is an error.
--                      Without it: the whole machine
-- While it runs, the listing is on the program board behind the machine
-- (B) with the line being done lit, the line itself in the status bar, the
-- program's name and line number in the help (Shortcuts) pane, and every
-- ball is shown before it goes (the dashed line, the sign) and checked
-- after, as in the tour. G runs the program chosen with the "program"
-- slider (G again stops it); DC_PROGRAM=name (or "all") runs one headless.
-- ---------------------------------------------------------------------
local refillWait = 0                  -- (s: the hand has just put balls back; see stepping)
-- (the programs' state and functions, in one table: PR.prog the program
-- running, PR.run the ones DC_PROGRAM runs, PR.fails how they went; PR.top
-- the help pane's title and keys, PR.help the rest of it, PR.pane the two
-- with the program's line between: below)
local PR = { prog = nil, run = nil, fails = 0, help = "" }
hand.stay = function() return PR.prog ~= nil end   -- (a program running: the hand waits where it is)
do
local PROG_DIR = DIR .. "programs/"
local function readLines(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local t = {}
  for l in f:lines() do t[#t + 1] = (l:gsub("\r$", "")) end
  f:close()
  return t
end
local KEY_STEP = { R = true, ["1"] = true, ["2"] = true, ["3"] = true, ["4"] = true, ["5"] = true, ["6"] = true,
                   ["7"] = true, H = true, J = true, K = true, L = true, ["8"] = true, ["9"] = true, ["0"] = true,
                   D = true, M = true, C = true, N = true, X = true }
local REGISTER = { A = true, M = true, MQ = true }
-- (the part each step needs)
local NEED_KEY = { ["1"] = "A", ["2"] = "A", ["3"] = "A", ["4"] = "A", ["5"] = "A", ["6"] = "A", ["7"] = "A",
                   H = "MEMORY", J = "MEMORY", K = "MEMORY", L = "MEMORY", ["8"] = "MULTIPLY", ["9"] = "MULTIPLY",
                   ["0"] = "MULTIPLY", D = "MULTIPLY", M = "MULTIPLY", C = "CLEAR", N = "COUNT", X = "COMPLEMENT",
                   U = "AUTO", O = "OVERFLOW" }
local NEED_REG = { A = "A", M = "MEMORY", MQ = "MULTIPLY" }
local NEED_UNTIL = { STOP = "MULTIPLY", CYCLE = "MULTIPLY", OVERFLOW = "A" }
PR.NEED_KEY = NEED_KEY
local UNTIL = { STOP = true, OVERFLOW = true, CYCLE = true }
local function parseProgram(file)
  local lines = readLines(PROG_DIR .. file)
  if not lines then return nil, "can't read programs/" .. file end
  local p = { file = file, lines = lines, ops = {}, title = file }
  local titled = false
  for i, line in ipairs(lines) do
    local code, comment = line, nil
    local c = line:find(";", 1, true)
    if c then code, comment = line:sub(1, c - 1), line:sub(c + 1) end
    if not titled and comment and code:match("^%s*$") then
      p.title = comment:match("^%s*(.-)%s*$"); titled = true
    end
    local toks = {}
    for w in code:gmatch("%S+") do toks[#toks + 1] = w end
    local j = 1
    local function bad(what) return nil, string.format("programs/%s, line %d: %s", file, i, what) end
    while j <= #toks do
      local W = toks[j]:upper()
      if W == "SPACE" then p.ops[#p.ops + 1] = { line = i, op = "ball" }
      elseif W == "SET" or W == "CHECK" then
        local reg, n = (toks[j + 1] or ""):upper(), tonumber(toks[j + 2] or "")
        if not REGISTER[reg] or not n then return bad(W .. " wants a register (A, M or MQ) and a number") end
        p.ops[#p.ops + 1] = { line = i, op = W:lower(), reg = reg, n = n }
        j = j + 2
      elseif W == "UNTIL" then
        local what = (toks[j + 1] or ""):upper()
        if not UNTIL[what] then return bad("UNTIL wants STOP, OVERFLOW or CYCLE") end
        p.ops[#p.ops + 1] = { line = i, op = "until", what = what }
        j = j + 1
      elseif W == "OVERFLOW" then
        local how = (toks[j + 1] or ""):upper()
        if how ~= "HALT" and how ~= "RUN" then return bad("OVERFLOW wants HALT or RUN") end
        p.ops[#p.ops + 1] = { line = i, op = "overflow", halt = how == "HALT" }
        j = j + 1
      elseif W == "PARTS" then
        p.parts = p.parts or {}
        for k = j + 1, #toks do
          local n = toks[k]:upper()
          if not parts.on[n] then return bad("PARTS: no part called \"" .. toks[k] .. "\" (" .. table.concat(parts.NAMES, " ") .. ")") end
          p.parts[#p.parts + 1] = n
        end
        j = #toks
      elseif W == "AUTO" or W == "MANUAL" then p.ops[#p.ops + 1] = { line = i, op = "auto", on = W == "AUTO" }
      elseif W == "RUN" then p.ops[#p.ops + 1] = { line = i, op = "run" }
      elseif KEY_STEP[W] then p.ops[#p.ops + 1] = { line = i, op = "key", key = W }
      else return bad("what is \"" .. toks[j] .. "\"?") end
      j = j + 1
    end
  end
  -- (with a PARTS line, every step must use parts it names)
  if p.parts then
    local has = {}
    for _, n in ipairs(p.parts) do has[n] = true end
    for _, o in ipairs(p.ops) do
      local need = (o.op == "key" and NEED_KEY[o.key]) or ((o.op == "set" or o.op == "check") and NEED_REG[o.reg])
                   or (o.op == "until" and NEED_UNTIL[o.what]) or (o.op == "overflow" and "OVERFLOW")
                   or ((o.op == "auto" or o.op == "run") and "AUTO") or nil
      if need and not has[need] then
        return nil, string.format("programs/%s, line %d: it needs %s, which its PARTS line leaves off", file, o.line, need)
      end
    end
  end
  return p
end
-- the library
local library = {}
do
  for _, l in ipairs(readLines(PROG_DIR .. "LIBRARY") or {}) do
    local f = l:gsub(";.*", ""):match("^%s*(.-)%s*$")
    if f ~= "" then
      local p, err = parseProgram(f)
      if p then library[#library + 1] = p else print("DIGI-COMP II: " .. err) end
    end
  end
end
-- (the pane says only which program: its listing is on the board behind
-- the machine, B, and the line being done in the status bar)
local function libraryText(sel)
  local p = library[sel]
  if not p then return "" end
  return string.format("PROGRAM %d of %d: %s   (the \"program\" slider chooses, G runs it; B: on the board behind)",
                       sel, #library, p.title)
end
local function setStatus(t) pcall(function() v.statusText = t end) end
local function showProgram(p, cur)
  if PR.board then PR.board(p, cur) end
  if PR.pane then v:setHelpText(PR.pane(cur and string.format("RUNNING: %s, line %d of %d (B: on the board behind)", p.title, cur, #p.lines)
                           or string.format("PROGRAM: %s (B: on the board behind)", p.title))) end
  local l = cur and p.lines[cur]
  setStatus(l and string.format("%s, line %d:  %s", p.title, cur, l:match("^%s*(.-)%s*$")) or "")
end
-- the hand does one key's step
local function handKey(k)
  if k == "R" then setUp(); hidePath()
  elseif k:match("^[1-7]$") then local b = tonumber(k); setBit(b, 1 - bit(b))
  elseif k == "H" or k == "J" or k == "K" or k == "L" then
    local m = "M" .. ({ H = 1, J = 2, K = 3, L = 4 })[k]
    setSwitch(m, not isOn(m))
  elseif k == "8" or k == "9" or k == "0" then
    local q = "MQ" .. ({ ["8"] = 1, ["9"] = 2, ["0"] = 3 })[k]
    setFlip(q, 1 - lean(q))
  elseif k == "D" then setD()
  elseif k == "M" then setSwitch("MULTIPLY", not isOn("MULTIPLY"))
  elseif k == "C" then setSwitch("CLEAR", not isOn("CLEAR"))
  elseif k == "N" then setSwitch("COUNT", not isOn("COUNT"))
  elseif k == "X" then hand.complement(not isComplement()) end
  handMoved()
end
local function regValue(r) if r == "A" then return count() elseif r == "M" then return mem() else return mq() end end
local function startProgram(p)
  queue = 0
  PR.prog = { p = p, i = 1, phase = "next", wait = 0 }
  print(string.format("\nDIGI-COMP II -- program: %s (programs/%s)", p.title, p.file))
  -- (its parts on the board, the rest off; the balls back to the top)
  parts.set(p.parts)
  setUp()
  print("    parts: " .. parts.text())
  showProgram(p, nil)
end
local function stopProgram(why)
  local p = PR.prog.p
  if why then print("    " .. why) end
  print(string.format("  program %s: %s", p.file, PR.prog.fails == nil and "done" or (PR.prog.fails == 0 and "all right" or (PR.prog.fails .. " WRONG"))))
  PR.fails = PR.fails + (PR.prog.fails or 0)
  PR.prog = nil
  showProgram(p, nil)
  setStatus(p.title .. ": done" .. (p.parts and "  (only its parts are on the board: R puts every part back)" or ""))
  hidePath()
  -- (headless, DC_PROGRAM=all: the next one)
  if PR.run then
    PR.run.i = PR.run.i + 1
    if PR.run.list[PR.run.i] then startProgram(PR.run.list[PR.run.i])
    else
      print(string.format("  %s (frame %d)", PR.fails == 0 and "all right" or (PR.fails .. " WRONG"), frameNow))
      print("RESULT digicomp2 " .. (PR.run.tour and "tour" or "programs") .. ": " .. (PR.fails == 0 and "PASS" or "FAIL"))
      print("  its sounds: " .. PR.snd:report())
      PR.run = nil
    end
  end
end
-- each frame, while a program runs
local function progStep()
  local P = PR.prog
  P.wait = P.wait + FRAME_DT
  P.fails = P.fails or 0
  local op = P.p.ops[P.i]
  local function nextOp() P.i, P.phase, P.wait = P.i + 1, "next", 0 end
  local function ball()
    P.phase, P.wait = "show", 0
    print("      next: " .. preview())
  end
  if P.phase == "next" then
    if P.wait < 0.15 or busy() then return end
    if not op then stopProgram(); return end
    showProgram(P.p, op.line)
    if op.op == "key" then
      print(string.format("    line %d: %s", op.line, op.key))
      handKey(op.key); P.phase, P.wait = "after", 0
    elseif op.op == "set" then
      print(string.format("    line %d: SET %s %d", op.line, op.reg, op.n))
      if op.reg == "A" then setA(op.n) elseif op.reg == "M" then setM(op.n) else setMQ(op.n) end
      handMoved(); P.phase, P.wait = "after", 0
    elseif op.op == "check" then
      local got = regValue(op.reg)
      local ok = got == op.n
      if not ok then P.fails = P.fails + 1 end
      print(string.format("    line %d: CHECK %s %d: it reads %d  %s", op.line, op.reg, op.n, got, ok and "right" or "WRONG"))
      P.phase, P.wait = "after", 0
    elseif op.op == "ball" then
      print(string.format("    line %d: Space", op.line))
      if isAuto() then
        P.fails = P.fails + 1
        stopProgram(string.format("WRONG: Space in AUTO, line %d (RUN, or MANUAL first)", op.line))
        return
      end
      P.balls = nil; P.inFlight = nil; ball()
    elseif op.op == "overflow" then
      print(string.format("    line %d: OVERFLOW %s", op.line, op.halt and "HALT" or "RUN"))
      hand.overflow(op.halt); handMoved(); P.phase, P.wait = "after", 0
    elseif op.op == "auto" then
      print(string.format("    line %d: %s", op.line, op.on and "AUTO" or "MANUAL"))
      hand.auto(op.on); handMoved(); P.phase, P.wait = "after", 0
    elseif op.op == "run" then
      print(string.format("    line %d: RUN", op.line))
      if not isAuto() then
        P.fails = P.fails + 1
        stopProgram(string.format("WRONG: RUN in MANUAL, line %d (AUTO first)", op.line))
        return
      end
      P.balls = 0; P.inFlight = nil; ball()
    elseif op.op == "until" then
      print(string.format("    line %d: UNTIL %s", op.line, op.what))
      P.balls = 0; P.inFlight = nil
      if op.what == "CYCLE" then
        local r = reading()
        if r.d[1] == 1 and r.d[2] == 1 then print("      (the next ball would begin a cycle: none)"); nextOp(); return end
      end
      ball()
    end
  elseif P.phase == "after" then
    if P.wait > 0.6 and not busy() then nextOp() end
  elseif P.phase == "show" then
    if P.wait > SHOW_S then
      P.phase, P.wait = "ball", 0; P.before = reading(); stopSeen = false
      P.below0 = balls.below()
      P.overBefore = overSeen; feed()
      P.trips = trip.events
    end
  elseif P.phase == "ball" and op.op == "run" then
    -- (AUTO: the machine lets each ball go as the one before trips the
    -- lever: each is checked there, the next already on its way; the one
    -- that drops through STOP trips nothing, and is checked once all is
    -- still)
    if trip.events > P.trips then
      P.trips = trip.events
      P.overNow = overSeen and not P.overBefore
      P.inFlight = 1
      if not checkBall(P) then P.fails = P.fails + 1 end
      P.balls = P.balls + 1
      P.before = reading(); P.overBefore = overSeen; stopSeen = false
      print("      next: " .. preview())
      P.wait = 0
      if P.balls >= 64 then
        setAuto(false)
        P.fails = P.fails + 1
        stopProgram(string.format("WRONG: RUN, line %d: 64 balls and no STOP", op.line))
      end
    elseif not busy() and refillWait <= 0 and P.wait > 0.5 and (still > 0.4 or P.wait > 15) then
      P.overNow = overSeen and not P.overBefore
      P.inFlight = 0
      if not checkBall(P) then P.fails = P.fails + 1 end
      P.balls = P.balls + 1
      if not stopSeen and not (P.overNow and comp.ovf.isHalt()) then
        P.fails = P.fails + 1
        stopProgram(string.format("WRONG: RUN, line %d: it stopped, and not at STOP or OVERFLOW (HALT)", op.line))
        return
      end
      print(string.format("      RUN: %d ball%s, the last through %s", P.balls, P.balls == 1 and "" or "s", stopSeen and "STOP" or "OVERFLOW (HALT)"))
      P.phase, P.wait = "pause", 0
    end
  elseif P.phase == "ball" then
    -- (done when all is still; or sooner, as soon as the ball has gone down
    -- through a hole to the lower level and the top is still: its work is
    -- done, and the rest is its roll home. William, 2026-12-17: "why not
    -- initiate the next move as soon as the ball goes down into a hole".
    -- The ball still rolling isn't in the collector yet: in flight)
    -- (but not with CLEAR on: then the ball works on the lower level, down
    -- the clear lane under A's rockers, pushing them back to 0)
    local down = not isOn("CLEAR") and balls.upStill > 0.4 and balls.below() > (P.below0 or 0)
    if not busy() and refillWait <= 0 and P.wait > 0.5 and (still > 0.4 or P.wait > 15 or down) then
      P.inFlight = (still > 0.4) and 0 or balls.rolling()
      P.overNow = overSeen and not P.overBefore
      if not checkBall(P) then P.fails = P.fails + 1 end
      if op.op == "ball" then P.phase, P.wait = "pause", 0; return end
      P.balls = P.balls + 1
      local done
      if op.what == "STOP" then done = stopSeen
      elseif op.what == "OVERFLOW" then done = P.overNow
      else local r = reading(); done = r.d[1] == 1 and r.d[2] == 1 end
      if stopSeen and op.what ~= "STOP" then
        P.fails = P.fails + 1
        stopProgram(string.format("WRONG: a ball dropped through STOP (UNTIL %s, line %d)", op.what, op.line))
        return
      end
      if done then
        print(string.format("      UNTIL %s: %d ball%s", op.what, P.balls, P.balls == 1 and "" or "s"))
        P.phase, P.wait = "pause", 0
      elseif P.balls >= 64 then
        P.fails = P.fails + 1
        stopProgram(string.format("WRONG: UNTIL %s, line %d: 64 balls and not yet", op.what, op.line))
      else
        P.phase, P.wait = "again", 0
      end
    end
  elseif P.phase == "again" then
    if P.wait > TOUR_PAUSE then ball() end
  elseif P.phase == "pause" then
    if P.wait > TOUR_PAUSE then nextOp() end
  end
end

PR.step, PR.start, PR.stopIt, PR.library, PR.libraryText, PR.setStatus =
  progStep, startProgram, stopProgram, library, libraryText, setStatus
end

-- ---------------------------------------------------------------------
-- the program board: the exhibit's, not the machine's. A board on a stand
-- behind the machine's top end, showing the program being run, its line
-- being done lit (a bar behind it, an arrow before it), the listing moved
-- along to keep that line in view. Each line's letters are made (OpenSCAD,
-- from parts/sign.scad) the first time its program runs, and cached.
-- ---------------------------------------------------------------------
do
  local NL, LH, SIZE = 15, 2.8, 15               -- lines shown, their spacing (cm), the letters' size (0.1 mm)
  local MAXC = 72                                -- (a longer line is cut)
  local PW, PH = 104, NL * LH + 8                -- the panel (cm)
  local TILT = math.rad(-12)                     -- (leaning back)
  local q = btQuaternion(btVector3(1, 0, 0), TILT)
  local up = btVector3(0, math.cos(TILT), math.sin(TILT))
  local Y0 = 50                                  -- its bottom edge, over the machine's top end
  local ZB = -BD / 2 - 12                        -- where it stands: behind the board, on the table
  local function at(u, w, d)                     -- (across, up its face, out of it)
    return btVector3(u, Y0 + PH / 2 + up.y * w, ZB + up.z * w + d * math.cos(TILT))
  end
  local AWAY = btTransform(ident, btVector3(0, -500, 0))
  local function obj(o, col) o.col = col; pcall(function() o.collides = false end); v:add(o); return o end
  local back = obj(Cube(PW, PH, 0.8, 0), "#1d1712")
  back.trans = btTransform(q, at(0, 0, 0))
  local frame = obj(Cube(PW + 2, PH + 2, 0.6, 0), "#c9a14a")
  frame.trans = btTransform(q, at(0, 0, -0.3))
  for _, sx in ipairs({ -1, 1 }) do
    local leg = obj(Cube(2.5, Y0 + 4, 2.5, 0), "#2b2b2b")
    leg.trans = btTransform(ident, btVector3(sx * (PW / 2 - 6), (Y0 + 4) / 2, ZB))
  end
  key(back, "the program board (the exhibit's, not the machine's): the program the hand is running, its line being done lit")
  local L0 = -PW / 2 + 5                         -- (the lines' left edge)
  local function lineW(k) return PH / 2 - 7 - (k - 1) * LH end   -- (line k of the window, up from the middle)
  local function esc(t) return (t:gsub("\t", "  "):gsub("\\", "\\\\"):gsub('"', '\\"')) end
  local function textPart(t, size, col)
    local m = signPart(string.format('listText("%s", %d)', esc(t), size))
    m.col = col
    v:add(m)
    m.trans = AWAY
    return m
  end
  local title = { }                              -- (the title line, a part each program)
  local made = {}                                -- file -> { [line] = part }
  local bar = obj(Cube(PW - 6, LH * 0.95, 0.2, 0), "#6e2a17")
  bar.trans = AWAY
  local arrow = textPart("->", SIZE, "#f2c94c")
  local shown, top = nil, 1
  -- (B: the camera to the board, close enough to read it, and back)
  PR.boardView = { pos = btVector3(0, Y0 + PH / 2 + 10, ZB + 125), look = btVector3(0, Y0 + PH / 2, ZB) }
  PR.board = function(p, cur)
    local parts = made[p.file]
    if not parts then
      parts = {}
      for i, l in ipairs(p.lines) do
        local t = l:gsub("%s+$", "")
        if #t > MAXC then t = t:sub(1, MAXC - 3) .. "..." end
        if t:match("%S") then parts[i] = textPart(t, SIZE, "#efe6cf") end
      end
      title[p.file] = textPart(string.format("PROGRAM  %s   (programs/%s)", p.title, p.file), SIZE + 4, "#f2c94c")
      made[p.file] = parts
    end
    -- (another program shown before: its lines put away)
    if shown and shown ~= p then
      for _, m in pairs(made[shown.file]) do m.trans = AWAY end
      title[shown.file].trans = AWAY
    end
    shown = p
    -- the window: the line being done kept in view, a few lines below it
    local n = #p.lines
    if cur then
      if cur < top + 2 then top = math.max(1, cur - 2) end
      if cur > top + NL - 4 then top = math.min(math.max(1, n - NL + 1), cur - NL + 4) end
    else top = 1 end
    title[p.file].trans = btTransform(q, at(L0, PH / 2 - 3, 0.45))
    for i, m in pairs(parts) do
      local k = i - top + 1
      if k >= 1 and k <= NL - 1 then m.trans = btTransform(q, at(L0 + 4, lineW(k + 1), 0.45))
      else m.trans = AWAY end
    end
    local k = cur and (cur - top + 1)
    if k and k >= 1 and k <= NL - 1 then
      bar.trans = btTransform(q, at(0, lineW(k + 1), 0.35))
      arrow.trans = btTransform(q, at(L0, lineW(k + 1), 0.45))
    else
      bar.trans, arrow.trans = AWAY, AWAY
    end
  end
end

-- the tour: every program in the library, in turn
local function startTour()
  print("\nDIGI-COMP II -- the tour: the program library, one after another")
  PR.fails = 0
  local list = {}
  -- (DC_STEP: begin at that program, for testing)
  for i = math.max(1, math.floor(envnum("DC_STEP", 1))), #PR.library do list[#list + 1] = PR.library[i] end
  setUp()
  if #list > 0 then PR.run = { list = list, i = 1, tour = true }; PR.start(list[1]) end
end

-- ---------------------------------------------------------------------
-- what you hear (../../lib/sounds.lua), from the physics, frame to frame:
-- a ball's velocity jumping (a hit), a rocker's or the anchor's turn
-- jumping (landing on its stop)
-- ---------------------------------------------------------------------
-- (the main chunk is at Lua's 200 locals where the program board is made,
-- above: so made here, and its report printed through PR.snd)
local snd = dofile(DIR .. "../../lib/sounds.lua").new(v, { lib = DIR .. "../../", own = DIR, maxPerFrame = 6 })
snd:load("ball", { "sounds/plastic-click-1.wav", "sounds/plastic-click-2.wav" })     -- (steel on printed plastic)
snd:load("rocker", { "sounds/brass-click-1.wav", "sounds/brass-click-2.wav", "sounds/brass-click-3.wav" })   -- (its steel ball's knock)
snd:load("anchor", { "sounds/tick.wav", "sounds/tock.wav" })   -- (an escapement: a clock's)
PR.snd = snd
local listen, soundT = nil, 0           -- (in a block: the main chunk can hold only 200 locals)
do
  local SND_CAL = os.getenv("DC_SNDCAL") == "1"     -- (prints each sound's cause)
  -- (measured over the tour's start, DC_SNDCAL: a ball rolling changes its
  -- velocity a few cm/s a frame, a hit 15 to 50; a rocker pressed by a ball
  -- turns faster by under 1.5 rad/s a frame, landing on its stop peg stops
  -- 3.5 to 5; the anchor, letting a ball go, jumps 3 and 5)
  local BALL_AT, BALL_FULL = 12, 50                 -- cm/s
  local TURN_AT, TURN_FULL = 2.5, 5                 -- rad/s
  local AGAIN = 0.05                                -- s: one body's hit heard once in this
  -- (a ball: the change less a frame of gravity's, or plus it, whichever is
  -- least -- one falling free, or at rest on the floor, jittering between
  -- still and a frame's fall, makes no sound)
  local function jumpOf(rec, vec, ball)
    local x, y, z = vec.x, vec.y, vec.z
    local j = 0
    if rec.sx then
      local dx, dy, dz = x - rec.sx, y - rec.sy, z - rec.sz
      j = math.sqrt(dx * dx + dy * dy + dz * dz)
      if ball then
        local g = v.gravity
        local gx, gy, gz = g.x * FRAME_DT, g.y * FRAME_DT, g.z * FRAME_DT
        j = math.min(j, math.sqrt((dx - gx) ^ 2 + (dy - gy) ^ 2 + (dz - gz) ^ 2),
                        math.sqrt((dx + gx) ^ 2 + (dy + gy) ^ 2 + (dz + gz) ^ 2))
      end
    end
    rec.sx, rec.sy, rec.sz = x, y, z
    return j
  end
  local function hit(rec, kind, j, at, full, top, what)
    if j <= at or soundT - (rec.heard or -1) < AGAIN then return end
    rec.heard = soundT
    if SND_CAL then print(string.format("CAL %.2f %s %s %.2f", soundT, kind, what, j)) end
    snd:play(kind, top * (0.15 + 0.85 * math.min(1, (j - at) / full)))
  end
  listen = function()
    for i, b in ipairs(balls) do
      if b.held then b.sx = nil                           -- (in the hand: no hits)
      else
        local j = jumpOf(b, b.body:getLinearVelocity(), true)
        hit(b, "ball", j, BALL_AT, BALL_FULL, 0.8, "ball" .. i)
      end
    end
    for _, fl in ipairs(flips) do hit(fl, "rocker", jumpOf(fl, fl.body:getAngularVelocity()), TURN_AT, TURN_FULL, 0.7, fl.name) end
    hit(anchor, "anchor", jumpOf(anchor, anchor.body:getAngularVelocity()), TURN_AT, TURN_FULL, 0.6, "anchor")
  end
end

-- ---------------------------------------------------------------------
-- stepping
-- ---------------------------------------------------------------------
v:preSim(function(N)
  if holdPre() then return end
  if restPre() then return end
  for k = 1, NSTEPS - 1 do
    handBusy = handPre()
    v:stepSimulation(STEP, 0, STEP)
  end
  handBusy = handPre()
  soundT = soundT + FRAME_DT; snd.t = soundT; snd:frame()
  listen()
end)

local function startTurn()
  queue = queue - 1
  anchor.push = PUSH_S                -- (the hand pushes the START lever)
  dropped = dropped + 1
  still = 0
  if PR.prog then PR.prog.wait = 0 end
end

v:postSim(function(N)
  SAYINGS._held.tick()
  frameNow = N
  carryRiders()
  sign(count(), mem(), mq(), dropped)
  if CONTACTS and N == CONTACTS then
    local names = {}
    for _, fl in ipairs(flips) do names[fl.obj] = fl.name end
    for n, s in pairs(switches) do names[s.obj] = n end
    names[wheel.obj] = "wheel"
    for i, b in ipairs(balls) do names[b.obj] = "ball" .. i end
    v:eachContact(function(a, b, x, y, z, nx, ny, nz, d, imp)
      local na, nb = names[a] or "?", names[b] or "?"
      if na ~= "?" or nb ~= "?" then
        local lx, ly, lz = L3(btVector3(x, y, z))
        print(string.format("contact %s - %s at %.2f %.2f %.2f  d %.3f  imp %.2g", na, nb, lx, ly, lz, d, imp))
      end
    end)
  end
  hand.update(FRAME_DT)
  if PR.follow then PR.follow() end
  if holdNow then return end
  if wake > 0 then wake = wake - FRAME_DT end
  restPost()
  watchStop()
  watchOverflow()
  -- (a START asked for: the hand fills the INPUT first if it is low, then
  -- goes and pushes the START lever)
  if queue > 0 and not handBusy and not hand.busy() then
    if not refill() then hand.start(startTurn) end
  end
  -- (AUTO: a ball lifting the trip lever lets the next go; the hand keeps
  -- the INPUT filled from the store as it runs)
  local la = trip.hinge:getHingeAngle()
  if not trip.up and la > 0.2 then
    trip.up = true
    if trip.auto and anchor.push <= 0 then trip.events = trip.events + 1; dropped = dropped + 1; still = 0 end
  elseif trip.up and la < 0.08 then trip.up = false end
  if trip.auto and queue == 0 and not hand.busy() then refill() end
  -- (the weight nearly down: the hand winds it up, all the way, once nothing
  -- moves, so never in the middle of an AUTO run)
  if not drive.winding and queue == 0 and not busy() and still > 0.3 and drive.left() < DR.WIND_AT then
    hand.wind()
    if LOG then print(string.format("  frame %d: the hand winds the weight up (%.1f quarter turns were left)", N, drive.left())) end
  end
  if LOG == "2" and N % 15 == 0 then
    local t = {}
    for _, b in ipairs(balls) do
      if b.body:getLinearVelocity():length() > REST_V then local x, y, z = ballAt(b); t[#t + 1] = string.format("%d (%.1f %.1f %.1f)", b.n, x, y, z) end
    end
    if #t > 0 then print(string.format("  frame %d: A %s; moving: %s", N, bits(), table.concat(t, ", "))) end
  end
  if PR.prog then PR.step() end
end)

-- ---------------------------------------------------------------------
-- keys, sliders, help, hover
-- ---------------------------------------------------------------------
-- (a key by hand: not while a program runs, and only for a part on the board)
local function byHand(fn, key_)
  return function()
    if PR.prog then return end
    local need = key_ and PR.NEED_KEY[key_]
    if need and not parts.on[need] then
      PR.setStatus(string.format("%s: %s isn't on the board (the last program had only its parts): R puts every part back", key_, need))
      return
    end
    fn(); hidePath(); handMoved()
  end
end
v:addShortcut("Space", function() if not PR.prog then stopSeen = false; preview(); feed() end end)
v:addShortcut("M", byHand(function() setSwitch("MULTIPLY", not isOn("MULTIPLY")) end, "M"))
v:addShortcut("C", byHand(function() setSwitch("CLEAR", not isOn("CLEAR")) end, "C"))
v:addShortcut("N", byHand(function() setSwitch("COUNT", not isOn("COUNT")) end, "N"))
for k = 1, G.NBITS do v:addShortcut(tostring(k), byHand(function() setBit(k, 1 - bit(k)) end, tostring(k))) end
for k, key_ in ipairs({ "H", "J", "K", "L" }) do
  v:addShortcut(key_, byHand(function() setSwitch("M" .. k, not isOn("M" .. k)) end, key_))
end
for k, key_ in ipairs({ "8", "9", "0" }) do
  v:addShortcut(key_, byHand(function() setFlip("MQ" .. k, 1 - lean("MQ" .. k)) end, key_))
end
v:addShortcut("D", byHand(setD, "D"))
-- F1: this exhibit's manual (MANUAL.pdf) in the PDF viewer (H is the
-- memory's 1s here); in the hall, the hall's own F1 does it
if not hallPath then
  local MANUAL = dofile(DIR .. "../../lib/open-manual.lua")
  v:addShortcut("F1", function() MANUAL.open(DIR, "the Digi-Comp II's manual") end)
end
v:addShortcut("U", byHand(function() local on = not isAuto(); hand.auto(on); PR.setStatus(on and "AUTO: the thread hooked into the START lever; Space starts it, and it runs until a ball drops through STOP" or "MANUAL: the thread off; Space, one ball") end, "U"))
v:addShortcut("X", byHand(function() hand.complement(not isComplement()) end, "X"))
v:addShortcut("O", byHand(function() local h = not comp.ovf.isHalt(); hand.overflow(h); PR.setStatus(h and "OVERFLOW: HALT (a carry out of the 64s drops into its pocket: in AUTO the machine stops)" or "OVERFLOW: RUN") end, "O"))
-- Q: the hand shown, or off (what it does then done at once, unseen)
v:addShortcut("Q", function()
  hand.on = not hand.on; hand.draw()
  PR.setStatus(hand.on and "the HAND shown: it goes to each part it sets" or "the HAND off: what it does is done at once")
end)
-- B: the camera to the program board and back (the camera as it was before)
local camBack = nil
v:addShortcut("B", function()
  local c = v.cam
  local function put(pos, look)        -- (upright, the place, then the look: in that order)
    c:setUpVector(btVector3(0, 1, 0), true)
    c.pos = pos
    c.look = look
  end
  if camBack then put(camBack.pos, camBack.look); camBack = nil
  else
    camBack = { pos = c.pos, look = c.look }
    put(PR.boardView.pos, PR.boardView.look)
  end
end)
-- V: close to the machine's lower end and the sign on its left, where the
-- sign's lettering is as big as the hall's standard asks; and back. In the
-- hall, Tab after stepping in brings you here too (EXHIBIT_CLOSE)
EXHIBIT_CLOSE = { pos = btVector3(-28, 47, 116), look = btVector3(-28, 17, 51.7), name = "close to the machine and its sign" }
v:addShortcut("V", function()
  local c = v.cam
  c:setUpVector(btVector3(0, 1, 0), true)
  local b = EXHIBIT_CLOSE.back                    -- (where V came from: back there)
  if b then c.pos = b.pos; c.look = b.look; EXHIBIT_CLOSE.back = nil
  else
    EXHIBIT_CLOSE.back = { pos = c.pos, look = c.look }
    c.pos = EXHIBIT_CLOSE.pos; c.look = EXHIBIT_CLOSE.look
  end
end)
-- W: the camera beside and under the board's top end, where the weight and
-- the damper are (they can't be seen from in front), and back
local camBackW = nil
v:addShortcut("W", function()
  local c = v.cam
  local function put(pos, look)
    c:setUpVector(btVector3(0, 1, 0), true)
    c.pos = pos
    c.look = look
  end
  if camBackW then put(camBackW.pos, camBackW.look); camBackW = nil
  else
    camBackW = { pos = c.pos, look = c.look }
    local look = W3(DR.cordX, DR.yb - 6, (DR.z + DR.PUL.z) / 2)
    put(look + btVector3(38, -8, 17), look)
  end
end)
-- F: the camera follows the hand (William, 2026-12-16: "I wonder if a
-- 'follow hand' camera angle would be useful"): while the hand works, it
-- looks at the hand from a third of the whole board's distance, along the
-- same line, so the board never turns; it eases there a little each frame.
-- With nothing to do the hand escorts the ball across the top level, so
-- the camera follows the ball too, until it goes down a hole. When the
-- hand has rested a moment, and no program is running, the camera eases
-- back out to the whole board.
-- Again: back where it was. Leaving the exhibit in the hall ends it.
-- (In a block: the main chunk is near Lua's 200 locals.)
do
  local F = { on = false }
  local WIDE_POS, WIDE_LOOK = btVector3(-6, 228, 208), btVector3(-6, 22, -32)   -- (the exhibit's own camera: setCamera, at the end)
  local NEAR = 0.33                     -- (of the whole board's distance)
  local EASE = 0.06                     -- (of the way there, each frame)
  local REST = 1.5                      -- s: the hand idle this long, and the camera goes back out
  local idle = 0
  v:addShortcut("F", function()
    local c = v.cam
    c:setUpVector(btVector3(0, 1, 0), true)
    if F.on then
      F.on = false
      if F.back then c.pos = F.back.pos; c.look = F.back.look; F.back = nil end
      PR.setStatus("F: the camera back")
    else
      F.on, idle = true, 0
      F.back = { pos = c.pos, look = c.look }
      PR.setStatus("F: the camera follows the hand (F again: back)")
    end
  end)
  PR.follow = function()
    if not F.on then return end
    local at = nil
    if hand.on and (hand.busy() or hand.escorting) then local p = hand.pos; at = W3(p[1], p[2], p[3]) end
    idle = at and 0 or idle + FRAME_DT
    if at then F.at = at end
    local look, pos
    if F.at and (idle < REST or (hand.on and hand.stay())) then   -- (in a program, it stays on the hand between steps)
      look = F.at
      pos = look + (WIDE_POS - WIDE_LOOK) * NEAR
    else
      look, pos = WIDE_LOOK, WIDE_POS
    end
    local c = v.cam
    local cp, cl = c.pos, c.look
    c.pos = cp + (pos - cp) * EASE          -- (the place, then the look)
    c.look = cl + (look - cl) * EASE
  end
  pcall(function() v:onLeave(function() F.on = false; F.back = nil end) end)
  if os.getenv("DC_FOLLOW") == "1" then F.on = true end   -- (to start with it on: for pictures)
end
v:addShortcut("T", function() PR.prog = nil; PR.run = nil; startTour() end)
v:addShortcut("R", function() PR.prog = nil; PR.run = nil; queue = 0; parts.set(nil); setUp(); hidePath(); PR.setStatus("") end)
-- programs: the slider chooses, G runs it (G again: stop)
local progSel = 1
if #PR.library > 0 then
  v:addParam("program", 1, 1, #PR.library, 1, "a program from the library (programs/): G runs it")
end
v:addShortcut("G", function()
  if PR.prog then PR.run = nil; PR.stopIt("stopped by hand"); return end
  local p = PR.library[progSel]
  if p then PR.start(p) end
end)
v:addShortcut("Z", function()
  local sp = v:getParam("speed") < 0.5 and 1 or 0.25
  v:addParam("speed", sp, 0.05, 2, 0.05, "simulated seconds per real second (Z: 1/4 <-> 1)")
  applyTiming()
end)
v:onParamChanged(function(N, name, value)
  if name == "program" then
    progSel = math.max(1, math.min(#PR.library, math.floor(value + 0.5)))
    if not PR.prog and PR.library[progSel] then
      v:setHelpText(PR.pane(PR.libraryText(progSel)))
      if PR.board then PR.board(PR.library[progSel], nil) end         -- (and on the board behind)
    end
    return
  end
  if name == "speed" or name == "steps" then applyTiming()
  elseif name == "friction" then applyFriction() end
end)

pcall(function()
  PR.top = table.concat({
    "THE DIGI-COMP II  (Babbage's Hall) -- counting, adding, multiplying, subtracting, dividing",
    "KEYS: Space a ball; M MULTIPLY, C CLEAR, N COUNT, X COMPLEMENT, U AUTO/MANUAL, O OVERFLOW; G run the program; B the board, W the weight, V close to the sign (again: back);",
    "1-7 A's rockers; H J K L the memory, 8 9 0 the MQ; D the distributor; T the tour; R set it back; Z slow motion; Q the hand on/off; F follow the hand",
    "",
    "KEYS",
    "  Space  START: one ball     M  MULTIPLY    C  CLEAR    N  COUNT  (on/off)",
    "  X      COMPLEMENT on/off (the shutters over the done holes)",
    "  U      AUTO <-> MANUAL (the thread hooked on or off)",
    "  O      OVERFLOW: RUN <-> HALT (HALT: a carry out of the 64s stops it in AUTO)",
    "  G      run the program the \"program\" slider chooses (G again: stop)",
    "  B      look at the program board (behind the machine), close up; again: back",
    "  W      look at the weight and the damper (under the board's top end); again: back",
    "  1..7   set a rocker of A over by hand (1 = the 1s ... 7 = the 64s)",
    "  H J K L  the memory's 1s, 2s, 4s, 8s    8 9 0  the MQ's 1s, 2s, 4s",
    "  D      set the distributor to start a cycle",
    "  T      the tour: the library, in turn   R  set it back   Z  slow motion",
    "  Q      the hand shown <-> off (off: what it does is done at once)",
    "  F      the camera follows the hand, which escorts each ball across the top (resting: the whole board); again: back",
    "  F1     the manual (MANUAL.pdf, in your PDF viewer)",
  }, "\n")
  PR.help = table.concat({
    "A computer of rolling balls, after E.S.R.'s Digi-Comp II (1965). The rockers",
    "are flip-flops: each leans one way or the other and stays. Apex right is 1,",
    "left 0 (the MQ's the other way round). The seven down the right, read bottom",
    "(64s) to top (1s), are the accumulator, A: 0 to 127.",
    "",
    "WHAT TO WATCH",
    "  COUNT on: a ball meets the 1s rocker on its raised side and tips it over.",
    "  Found at 0, it is set to 1 and the ball drops through the hole on its",
    "  right: done. Found at 1, it is set to 0 and the ball goes on to the next:",
    "  the carry. So every ball adds one.",
    "  CLEAR on: the ball runs down the green lane on the lower level, pushing",
    "  every foot of a rocker at 1 out of its way: all go to 0.",
    "  MULTIPLY on: the balls go to the distributor (D1, D2, D3), which sends",
    "  them four ways by turns: the first of every four through the MQ, which",
    "  takes one away, and on to the memory's 8s; the others to its 1s, 2s, 4s.",
    "  A memory switch at 1 sends its ball into the accumulator at that place.",
    "  So every four balls add the memory to A, once for each count of the MQ;",
    "  when the MQ is used up the next ball drops through STOP. ADD is the same",
    "  with the MQ at 1.",
    "  COMPLEMENT on (X): the done holes of the 1s to the 32s are covered, and a",
    "  ball rolls on over its hole and down a lane into the next rocker: so it",
    "  turns over every rocker below where it came in. With COUNT on, one ball",
    "  turns over all seven: 127 - A. COMPLEMENT off, one more ball adds 1:",
    "  128 - A, the complement, which subtracts when it is added. Dividing is",
    "  adding the divisor to the dividend's complement until A overflows.",
    "  AUTO (U): the thread from the trip lever at the bottom hooked into the",
    "  START lever at the top. Space starts it; each ball reaching the bottom lifts",
    "  the lever and lets the next go, until one drops through STOP: a whole",
    "  multiply by itself. MANUAL (U again): every ball is a Space.",
    "  The WEIGHT (W to look at it), a cup of eight balls hanging at the board's top end, turns the",
    "  wheel: its cord runs down under the board to a drum on the wheel's axle,",
    "  where a rotary damper (the fly) keeps it slow. Each ball lowers it 6 mm;",
    "  when it is nearly down, the hand winds it up again (the drum turns back",
    "  through a ratchet, and the wheel doesn't move).",
    "  Before each ball, a yellow dashed line on the board shows where it will",
    "  go, and the sign beside it (THIS BALL) says what it will do and what the",
    "  accumulator was and will be. Then watch it do that (Z: slow motion).",
    "",
    "Every part can be 3D printed: see the README in this exhibit's folder.",
  }, "\n")
  -- (the pane: the keys first, then the program, then how it works)
  PR.pane = function(line) return PR.top .. "\n\n" .. (line ~= "" and (line .. "\n\n") or "") .. PR.help end
  v:setHelpText(PR.pane(PR.libraryText(progSel)))
end)

local MEM_KEY = { "H", "J", "K", "L" }
local MQ_KEY = { "8", "9", "0" }
if v.onHover then
  v:onHover(function(N, obj, x, y, z)
    local d = KEY[objectKey(obj)]
    if not d then return nil end
    if type(d) == "string" then return d end
    if d.flip then
      local name = d.flip
      local b = lean(name)
      local k = tonumber(name:match("%d+$"))
      local goes = b == 1 and "left, and sets it to 0" or "right, and sets it to 1"
      if name:sub(1, 1) == "A" then
        return string.format("%s, the accumulator's %ds: it reads %d (apex %s)\nthe next ball here goes %s\nthe accumulator: %s = %d",
                             name, 2 ^ (k - 1), b, b == 1 and "right" or "left",
                             b == 1 and "left, to the next flip-flop (a carry), and sets it to 0" or
                                        "right, through its done hole, and sets it to 1", bits(), count())
      elseif name:sub(1, 2) == "MQ" then
        return string.format("%s, the MQ's %ds (key %s): it reads %d (apex %s: the MQ reads the other way)\n" ..
                             "the next ball here goes %s%s\nthe MQ: %s = %d", name, 2 ^ (k - 1), MQ_KEY[k], 1 - b,
                             b == 1 and "right" or "left", goes,
                             b == 1 and (k < 3 and " (a borrow, to the next)" or " (a borrow out of the MQ: STOP)") or " (done: on to the memory's 8s)",
                             binary(mq(), 3), mq())
      else
        local outs = { D1 = { "D2", "D3" }, D2 = { "the MQ", "the memory's 4s" }, D3 = { "the memory's 2s", "the memory's 1s" } }
        local o = outs[name]
        return string.format("%s, the distributor (D sets it to start): it reads %d (apex %s)\nthe next ball here goes %s",
                             name, b, b == 1 and "right" or "left", b == 1 and ("left, to " .. o[1]) or ("right, to " .. o[2]))
      end
    end
    if d.foot then
      if d.foot:sub(1, 1) == "A" then
        return string.format("%s's foot, on the lower level: when the rocker reads 1 its wedge leans\n" ..
                             "into the clear lane, and a clear ball pushes it back to 0 (now: %d)", d.foot, lean(d.foot))
      end
      return string.format("%s's foot: every flip-flop is the same part; only the accumulator's\nhave a clear lane beside them", d.foot)
    end
    if d.switch then
      local n = d.switch
      local on = isOn(n)
      local what = {
        MULTIPLY = { "M", "the ball goes to the distributor, and from it to the MQ and the memory",
                     "the ball goes down to CLEAR and COUNT" },
        CLEAR = { "C", "the ball drops into the clear lane, which sets every flip-flop of A to 0", "the ball goes on to COUNT" },
        COUNT = { "N", "the ball goes into A1 and adds one", "the ball drops to the lower level and counts nothing" },
      }
      local w = what[n]
      if not w then
        local k = tonumber(n:sub(2))
        return string.format("the memory's %ds (%s, key %s): it reads %d\n%s", 2 ^ (k - 1), n, MEM_KEY[k], on and 1 or 0,
                             on and string.format("a ball from the distributor goes into A%d: it adds %d", k, 2 ^ (k - 1))
                                or "a ball from the distributor drops through its hole and adds nothing")
      end
      return string.format("the %s switch (%s: %s to change it by hand)\n%s", n, on and "ON" or "OFF", w[1], on and w[2] or w[3])
    end
    if d.comp then
      return string.format("COMPLEMENT (X): six shutters on one bar, now %s\n%s", isComplement() and "ON" or "OFF",
                           isComplement() and "the done holes of A1 to A6 are covered: a ball rolls on down each one's lane\n" ..
                                              "into the next flip-flop, and turns over every one below where it came in"
                                          or "the done holes are open: a ball that sets a flip-flop to 1 drops through, done")
    end
    if d.ball then return string.format("a ball: 1/2 inch steel, 8.35 g\n%d let in; the accumulator reads %d", dropped, count()) end
    return nil
  end)
end

common.setCamera(btVector3(-6, 228, 208), btVector3(-6, 22, -32))
-- (DC_PROGRAM=name: that program from the library, headless; "all": each in turn)
local DC_PROGRAM = os.getenv("DC_PROGRAM")
if DC_PROGRAM then
  local list = {}
  for _, p in ipairs(PR.library) do
    if DC_PROGRAM == "all" or p.file == DC_PROGRAM or p.file == DC_PROGRAM .. ".dc2" then list[#list + 1] = p end
  end
  setUp()
  if #list > 0 then PR.run = { list = list, i = 1 }; PR.start(list[1])
  else print("DIGI-COMP II: no program " .. DC_PROGRAM .. " in programs/LIBRARY") end
elseif TOUR_AT_START then startTour() else setUp() end
