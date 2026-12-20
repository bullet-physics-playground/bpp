--
-- Kelvin's Tide Predictor -- Babbage's Hall
--
-- The tide at a port is a sum of waves, each with the speed of one
-- motion of the Moon or the Sun, its height and its phase measured there
-- once and for all. Kelvin (1872) built the sum in brass: a crank for each
-- wave, turned by gears at that wave's speed, its length the wave's height,
-- set to its phase; each crank lifts a pulley, and one cord passes over and
-- under them all, so its end moves twice the pulleys' heights added up. A
-- pen on the cord's end draws the tide on paper that the same shaft moves
-- along. Turned by hand (or by a small engine), a year of tides came out in
-- a few hours.
--
-- This one is set for Boston (NOAA station 8443970): its twelve largest
-- waves (M2, the Moon's twice a day, then N2, S2, K1, O1, L2, NU2, K2, P1,
-- 2N2, and M4 and M6 from the shallow water), at 3.1 cm of crank a metre of
-- tide. It is set, as Kelvin's operator set it from tables, for 0h GMT on
-- 1 January 2027 (TP_DATE): each crank to its phase, its length by the
-- Moon's node that year, and the cord's fixed end by the season's level
-- (lib/astro.lua). Then the hand turns it through three days, and the pen's
-- line is checked against NOAA's own predictions (tests/).
--
-- KEYS
--   Space  the hand turns, or stops
--   V      close to the paper and the slate (in the hall: Tab), and back
--   (the tour starts by itself: set, three days turned, checked; then the
--   hand stops, and Space turns it on into the year)
--   H, F1  the manual (MANUAL.pdf; in the hall, the hall's H)
--
-- SOUNDS: the main shaft's mitre gears meshing, a soft brass click a tooth.
--
-- PHYSICS (FINDINGS.md): the gears, the cranks, the yokes are bodies
-- turned by their teeth and pins alone, by contact; the hand is a motor on
-- the main shaft. Each crank's pin runs in a slot across a yoke on a
-- vertical slide, which carries its pulley (the slotted yoke of the later
-- machines: Kelvin's own pulleys rode on the pins, and leaned). The cord
-- is worked out each step as a tight string round the pulleys where they
-- are (William's choice: beads stretched): the pen's slider takes the pen
-- to where its end hangs, and its pull bears on the yokes. 1200 steps a
-- second, 50 passes: about 5 s of computing a second of machine.
--
-- Units: centimetres, kilograms, seconds.
-- Headless: TP_TOUR=0 (no tour: the hand turns at once), TP_DATE
-- (2027-01-01), TP_EXPORT=1 (write parts/geometry.scad), TP_HOURS (the tour's tide hours, 72), TP_TURNS (the hand's
-- turns a second, 0.2: a day in 10 s), TP_LOG=1 (print every tide hour).
--

local common = require "common"
local function envnum(n, d) return tonumber(os.getenv(n) or "") or d end

local DIR
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/" }) do
  local f = io.open(d .. "lib/machine.lua", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "Kelvin's tide predictor: can't find its folder")

-- ---------------------------------------------------------------------
-- sliders, timing, the pause at every start
-- ---------------------------------------------------------------------
v:addParam("speed", 1, 0.05, 2, 0.05, "simulated seconds per real second")
v:addParam("hand", envnum("TP_TURNS", 0.2), 0.02, 0.4, 0.02, "the hand's turns a second (0.2: a day in 10 s)")
local HZ = 1200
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
pcall(function() v:setSolverIterations(50) end)
pcall(function() v.showConstraints = false end)   -- (bpp draws its joints as orange tubes otherwise: the shafts' hinges, the yokes' and pen's slides)

local ident = btQuaternion(0, 0, 0, 1)
local function qa(ax, ay, az, deg) return btQuaternion(btVector3(ax, ay, az), math.rad(deg)) end

-- ---------------------------------------------------------------------
-- the date, and the machine (lib/machine.lua): the main shaft's middle at
-- x = -33, so the machine and its paper stand in the middle of the table
-- ---------------------------------------------------------------------
local DATE = { 2027, 1, 1, 0 }
do
  local y, m, d = (os.getenv("TP_DATE") or ""):match("^(%d+)%-(%d+)%-(%d+)")
  if y then DATE = { tonumber(y), tonumber(m), tonumber(d), 0 } end
end
-- the printed parts (parts/tide-predictor.scad, its numbers written from
-- this machine: parts/geometry.scad) draw it: each moving part in its
-- body's own frame, the frames and rails as one still piece. OpenSCAD makes
-- them the first time (bpp keeps them after); TP_LOOKS=0: plain shapes
local SCAD
do
  local path = DIR .. "parts/tide-predictor.scad"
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
-- (bpp keeps each OpenSCAD part by the text asked for: a checksum of the
-- files the text uses makes a changed file count as new)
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
local SCAD_SUM = checksum({ SCAD, (SCAD:gsub("tide%-predictor%.scad$", "geometry.scad")),
  (SCAD:gsub("TidePredictor/parts/tide%-predictor%.scad$", "Differential/parts/differential.scad")),
  (SCAD:gsub("TidePredictor/parts/tide%-predictor%.scad$", "Differential/parts/gearsv50.scad")) })
local LOOKS = os.getenv("TP_LOOKS") ~= "0" and OpenSCAD ~= nil
local function scad(call, col)
  local m = OpenSCAD("// " .. SCAD_SUM .. "\ninclude <" .. SCAD .. ">\nscale(0.1) " .. call .. ";\n", 0, false)
  m.collides = false
  m.looked = true
  m.col = col
  return m
end
local IRON, BRASS, STEEL = "#2f3536", "#b08d57", "#9a9da3"
local MARK = "#b3261e"                           -- (the line on each pulley's face: on a crank's, toward its pin;
                                                 -- on a fixed one, turning as the cord runs over it)
local function piece(call, col, pos, q) return { obj = scad(call, col), pos = pos, q = q } end
local function qzd(d) return btQuaternion(btVector3(0, 0, 1), math.rad(d)) end
local function look(kind, col, R, D)
  if not LOOKS then return nil end
  local V = btVector3
  if kind == "main" then                         -- (a mitre gear at each column; the rest added after the paper)
    local t = {}
    for i = 1, D.NC do
      local x = D.X0 + (i - 1) * D.SP
      t[#t + 1] = piece("bevel()", BRASS, V(0, 0, x - D.MX - D.APEX))
    end
    return t
  end
  if kind == "fixed" then return { piece(string.format("look_pulley(%.3f)", 10 * R), BRASS), piece(string.format("look_pulleyMark(%.3f)", 10 * R), MARK) } end
  if kind == "yokeMark" then return { piece(string.format("look_pulleyMark(%.3f)", 10 * D.RU), MARK, nil, qzd(math.deg(col.phi0))) } end
  local tr = col.k.train
  local rod = { piece(string.format("rod(%.1f, %.1f)", 10 * (D.APEX - 0.8), 10 * (D.ZS1 + 0.2)), STEEL) }
  if kind == "drive" then
    return { piece("colMitre()", BRASS), piece(string.format("look_gear(%d)", tr[1]), BRASS, V(0, 0, D.L1), qzd(90)), rod[1] }
  end
  if kind == "mid" then
    return { piece(string.format("look_gear(%d)", tr[2]), BRASS, V(0, 0, D.L1), qzd(270 + 180 / tr[2])),
             piece(string.format("look_gear(%d)", tr[3]), BRASS, V(0, 0, D.L2), qzd(90)),
             piece("look_hub()", BRASS),
             piece(string.format("rod(%.1f, %.1f)", 10 * (D.ZR0 - 0.2), 10 * (D.ZS1 + 0.2)), STEEL) }
  end
  if kind == "crank" then
    local t = { piece(string.format("look_crankDisc(%d, %.3f)", col.i - 1, 10 * col.A), BRASS, nil, qzd(math.deg(col.phi0))) }
    if tr then
      t[#t + 1] = piece(string.format("look_gear(%d)", tr[4]), BRASS, V(0, 0, D.L2), qzd(270 + 180 / tr[4]))
      t[#t + 1] = piece(string.format("rod(%.1f, %.1f)", 10 * (D.ZR0 - 0.2), 10 * (D.ZD0 + 0.4)), STEEL)
    else
      t[#t + 1] = piece("colMitre()", BRASS)
      t[#t + 1] = piece(string.format("rod(%.1f, %.1f)", 10 * (D.APEX - 0.8), 10 * (D.ZD0 + 0.4)), STEEL)
    end
    return t
  end
  if kind == "yoke" then
    return { piece(string.format("look_yokeOnly(%d)", col.i - 1), BRASS), piece(string.format("look_pulley(%.3f)", 10 * D.RU), BRASS) }
  end
end
local MX = -33
local MC = dofile(DIR .. "lib/machine.lua")(v, DIR, { x = MX, date = DATE, look = look })
local P = MC.paper({ cmPerHour = 1, width = 60 })
if os.getenv("TP_EXPORT") == "1" then                -- (the printed parts' numbers: parts/geometry.scad)
  dofile(DIR .. "lib/export.lua")(DIR, MC, MC.astro)
end
local XL, XR = MX - 52, P.xd + P.rd + 2          -- (the machine's left end, the paper's drum's right)
local XS = XR + 22                                -- (the slate's middle, right of the paper)

-- the table, by the hall's standard
do
  local path, f = DIR .. "../../lib/exhibit-table.lua"
  if setfenv then f = assert(loadfile(path)); setfenv(f, getfenv(1))
  else f = assert(loadfile(path, "t", _ENV)) end
  local TABLE = f()
  TABLE.build(XS + 20 - XL, 20, { x = (XL + XS + 20) / 2, z = -4 })
end

-- ---------------------------------------------------------------------
-- the frame (the exhibit's; nothing touches it): the back plate standing
-- on the table, and the printed parts that stand off it: each column's
-- frame and its feet, the yokes' rails, the fixed pulleys' arms, the main
-- shaft's bearings (look_still(), one piece)
-- ---------------------------------------------------------------------
local function still(w, h, d, x, y, z, col, q)
  local c = Cube(w, h, d, 0)
  c.collides = false
  c.col = col
  v:add(c)
  c.trans = btTransform(q or ident, btVector3(x, y, z))
  return c
end
local ZB = MC.ZM + MC.dims.ZBACK                   -- (the plate's front face, behind the main shaft's mitres)
still(XR - XL - 2, 40, 1.2, (XL + XR) / 2, 20, ZB - 0.6, IRON)
still(XR - XL - 2, 2, 8, (XL + XR) / 2, 1, ZB + 3, IRON)    -- (its foot)
local drum = {}
if LOOKS then
  -- the still parts, each its own mesh, placed in the plate's frame (x
  -- from the plate's left end, mm): each column's frame, feet, rails and
  -- its fixed pulley's arm, the guide's arm, the main shaft's bearings,
  -- and the paper's board, posts and brackets
  local D = MC.dims
  local X0w = MC.cols[1].x - MC.SP
  local function put(call, col, x, y, z)
    local m = scad(call, col)
    v:add(m)
    m.trans = btTransform(ident, btVector3(x, y, z))
  end
  local FR = "#565e60"
  for i, col in ipairs(MC.cols) do
    put(string.format("frame(%d)", i - 1), FR, col.x, 0, MC.ZM)
    for _, y in ipairs({ D.YB + 0.5, D.YT - 0.5 }) do put("foot()", FR, col.x, y, MC.ZM + D.ZBACK) end
    for _, sx in ipairs({ -1, 1 }) do put("look_rail()", STEEL, col.x + sx * D.RAIL_DX, D.YB, MC.ZM + D.ZF + D.PIN_DZ) end
    put(string.format("arm(%d)", i - 1), FR, col.x, MC.lower[i].pos.y, MC.ZM)
    if i < #MC.cols then put("bearing()", FR, col.x + MC.SP / 2, MC.YM, MC.ZM + D.ZBACK) end
  end
  put(string.format("arm(%d)", #MC.cols), FR, MC.cols[#MC.cols].x, MC.guide.pos.y, MC.ZM)
  local xb = MC.cols[#MC.cols].x + MC.SP / 2 + 16                  -- (as extraBearings() in the SCAD file)
  while xb <= P.xd - 4 do put("bearing()", FR, xb, MC.YM, MC.ZM + D.ZBACK); xb = xb + 16 end
  put("bearing()", FR, P.xd + 2, MC.YM, MC.ZM + D.ZBACK)
  put("look_paperParts()", FR, X0w, 0, MC.ZM)
  put("look_roll()", "#f4f0e4", X0w, 0, MC.ZM)
  -- on the main shaft (its own frame: z along the machine): the rod, out
  -- to the drum, and the helical gear that turns it
  local function onMain(call, col, z)
    MC.addFollower(scad(call, col), MC.main.obj, btVector3(0, 0, z))
  end
  onMain(string.format("rod(%.1f, %.1f)", 10 * (X0w - MC.dims.MX + MC.SP / 2 - 2), 10 * (P.xd - MC.dims.MX + 3)), STEEL, 0)
  onMain("helixMain()", BRASS, P.xd - MC.dims.MX)
  -- the drum, turning with the main shaft (half its turns)
  for _, c in ipairs({ "look_drumGear()", "look_drumLow()", "look_drumHigh()" }) do
    local m = scad(c, BRASS); v:add(m); drum[#drum + 1] = m
  end
end
local function moveDrum()
  local a = 360 * P.kd * MC.main.turns() * (MC.mainSense or 1)
  for _, m in ipairs(drum) do m.trans = btTransform(qa(0, 1, 0, a), btVector3(P.xd, MC.YM, P.zd)) end
end
-- the hand's crank, on the main shaft's left end, past the plate: turned
-- with the shaft (the motor on the shaft is what drives it; this shows it)
local HX = XL - 1.5
still(MC.cols[1].x - HX, 0.6, 0.6, (MC.cols[1].x + HX) / 2, MC.YM, MC.ZM, STEEL)   -- (the shaft, out to it)
local handle = {}
do
  local arm = Cube(0.8, 7.0, 0.8, 0)
  local grip = Cube(3.2, 1.0, 1.0, 0)
  for _, o in ipairs({ arm, grip }) do o.collides = false; o.col = (o == grip) and "#6b4226" or STEEL; v:add(o) end
  handle = { { obj = arm, off = btVector3(0, 3.0, 0) }, { obj = grip, off = btVector3(-2.0, 6.0, 0) } }
end
local function moveHandle()
  local a = 360 * MC.main.turns()
  local q = qa(1, 0, 0, a)
  local o = btVector3(HX, MC.YM, MC.ZM)
  for _, h in ipairs(handle) do
    local f = h.off
    -- (f turned about x by a)
    local c, sn = math.cos(math.rad(a)), math.sin(math.rad(a))
    local r = btVector3(f.x, f.y * c - f.z * sn, f.y * sn + f.z * c)
    h.obj.trans = btTransform(q, o + r)
  end
end

local function moveRiders() moveHandle(); MC.follow(); moveDrum() end

-- ---------------------------------------------------------------------
-- the cord, drawn: the tight string (MC.stringPoints) laid out in links
-- of LINK cm each frame, the rest put away under the table
-- ---------------------------------------------------------------------
local LINK = 1.0
local CORD = "#2a62c9"                          -- (blue: it stands out from the paper, the iron and the brass)
local links = {}
local function drawCord()
  local pts = MC.stringPoints()
  local n, carry = 0, 0
  for i = 2, #pts do
    local a, b = pts[i - 1], pts[i]
    local d = b - a
    local L = d:length()
    if L > 1e-6 then
      local u = d * (1 / L)
      local s = carry
      while s < L do
        local e = math.min(L, s + LINK)
        n = n + 1
        local lk = links[n]
        if not lk then
          lk = Cube(0.25, 0.25, LINK + 0.05, 0)
          lk.collides = false
          lk.col = CORD
          v:add(lk)
          links[n] = lk
        end
        -- (along u: a turn of z onto u about the axis z x u)
        local ang = math.acos(math.max(-1, math.min(1, u.z)))
        local ax = btVector3(-u.y, u.x, 0)
        local q = (ax:length() > 1e-6) and btQuaternion(ax * (1 / ax:length()), ang) or ident
        lk.trans = btTransform(q, a + u * ((s + e) / 2))
        s = e
      end
      carry = s - L
    end
  end
  for i = n + 1, #links do links[i].trans = btTransform(ident, btVector3(0, -50, 0)) end
end

-- ---------------------------------------------------------------------
-- the paper's lines, moved with it: mean sea level along it (still), a
-- tick at each hour on its top edge, longer each six, and a line down it
-- at each midnight
-- ---------------------------------------------------------------------
local PT = P.z + 0.03
local TOPY = MC.penZero + 2 * 3.1 * 2.0
still(P.w, 0.06, 0.02, P.x0 + P.w / 2, MC.penZero, PT, "#8c2a1e")
local ticks = {}
local function tickAt(k)
  local t = ticks[k]
  if not t then
    local long = (k % 24 == 0) and 2 * TOPY - 2 * MC.penZero + 2 or ((k % 6 == 0) and 1.6 or 0.8)
    local c = Cube(k % 24 == 0 and 0.08 or 0.06, long, 0.02, 0)
    c.collides = false
    c.col = "#8c2a1e"
    v:add(c)
    t = { obj = c, long = long }
    ticks[k] = t
  end
  return t
end
local function moveTicks()
  local h = MC.hours()
  local k0, k1 = math.ceil(h - P.w / P.k), math.floor(h)
  for k, t in pairs(ticks) do
    if k < k0 or k > k1 then v:remove(t.obj); ticks[k] = nil end
  end
  for k = math.max(0, k0), k1 do
    local t = tickAt(k)
    local x = P.x0 + (h - k) * P.k
    local y = (k % 24 == 0) and MC.penZero or (TOPY - t.long / 2)
    t.obj.trans = btTransform(ident, btVector3(x, y, PT))
  end
end

-- ---------------------------------------------------------------------
-- NOAA's predictions for Boston (tests/), when the date is theirs
-- ---------------------------------------------------------------------
local NOAA = {}
if DATE[1] == 2027 and DATE[2] == 1 and DATE[3] == 1 then
  local f = io.open(DIR .. "tests/noaa-boston-2027-01-01.csv", "r")
  if f then
    for line in f:lines() do
      local d, hh, z = line:match("^2027%-01%-(%d%d) (%d%d):00,%s*([-%d.]+)")
      if d then NOAA[(tonumber(d) - 1) * 24 + tonumber(hh)] = tonumber(z) end
    end
    f:close()
  end
end
local function noaaAt(h)                        -- (between NOAA's hours: carried on as the sum moves)
  local k = math.floor(h + 0.5)
  if NOAA[k] == nil then return nil end
  return NOAA[k] + MC.sea(h) - MC.sea(k)
end

-- ---------------------------------------------------------------------
-- the slate, on the table right of the paper: what is happening, and
-- the tide hour, the sea the pen shows, the sum's, NOAA's
-- ---------------------------------------------------------------------
local SLATE
do
  local SIGN = dofile(DIR .. "../../lib/slate-sign.lua")
  local function pic(name)
    local p = DIR .. "slate/" .. name .. ".png"
    if hallPath then p = hallPath(p) end
    return p
  end
  local K = 2.4
  local W, H = 15 * K, 13.3 * K
  local s = SIGN.new { at = btVector3(XS, 1.0, 2), turn = 0, lean = 20,   -- (square to the close view's line of sight)
    w = W, h = H, pic = pic, lib = DIR .. "../../lib/" }
  s.say = s.tile(12.0 * K, 2.25 * K, 0, H - 0.3 - 1.125 * K, "say-set")
  s.hold(s.say)
  local GH = 2.3 * K
  local GW, GN, D = GH * 100 / 130, GH * 50 / 130, 2.45 * K
  s.rows = {}
  for i, key in ipairs({ "hour", "pen", "sum", "noaa" }) do
    local y = H - 0.3 - 2.25 * K - 0.2 - D * (i - 0.5)
    s.tile(4.35 * K, 1.45 * K, -W / 2 + 0.4 + 2.175 * K, y, "label-" .. key)
    s.rows[key] = s.glyphs(6, W / 2 - 0.4 - 6 * (GW + 0.03), y, GW, GN, GH)
  end
  SLATE = s
end
local function slateNumbers()
  local h = MC.hours()
  local function f(x, n)
    if x == nil then return "     -" end
    local t = string.format("%+." .. n .. "f", x)
    if t == "-0.00" then t = "+0.00" end
    return string.format("%6s", t)
  end
  SLATE.number(SLATE.rows.hour, string.format("%6.1f", math.max(0, h)))
  SLATE.number(SLATE.rows.pen, f(MC.level(), 2))
  SLATE.number(SLATE.rows.sum, f(MC.sea(h), 2))
  SLATE.number(SLATE.rows.noaa, f(noaaAt(h), 2))
end
slateNumbers()

-- ---------------------------------------------------------------------
-- the hand: a motor on the main shaft, at the "hand" slider's speed,
-- easing on and off over half a second
-- ---------------------------------------------------------------------
local handOn = (os.getenv("TP_TOUR") == "0")
local handW = 0
-- Let go, the hand's motor at no speed still lets the cord's pull walk the
-- shaft back, a degree a second (the solver's give, step on step); so a
-- stopped hand holds the shaft where it is, a brake (the hinge's limits
-- shut on its angle), as an operator's hand on the crank would
local braked = false
local tour                                        -- (the tour, below: while it runs, no brake; it starts as it always has)
local function drive(dt)
  local want = handOn and 2 * math.pi * v:getParam("hand") or 0
  local ramp = 2 * math.pi * 0.4 * dt
  handW = handW + math.max(-ramp, math.min(ramp, want - handW))
  local h = MC.main.hinge
  if handW == 0 and not handOn and not tour then
    if not braked then
      local a = h:getHingeAngle()
      h:enableAngularMotor(false, 0, 0)
      h:setLimit(a, a, 0.9, 0.3, 1.0)
      braked = true
    end
  else
    if braked then h:setLimit(1, -1, 0.9, 0.3, 1.0); braked = false end
    h:enableAngularMotor(true, handW, 200)
  end
  MC.step(dt)
end

-- ---------------------------------------------------------------------
-- the tour: set (the cord and pen settle, 2 s), then three days turned,
-- each whole tide hour the pen against the sum and NOAA's, then the highs
-- and lows the pen drew against NOAA's
-- ---------------------------------------------------------------------
local snd                                         -- (the sounds: below; the tour's end reports them)
tour = (os.getenv("TP_TOUR") or "1") ~= "0" and 1 or nil
local TOUR_HOURS = envnum("TP_HOURS", 72)
local LOG = os.getenv("TP_LOG")
local t, tourT = 0, 0
local trace, eSum, eNoaa, nextH = {}, {}, {}, 1
local senseSet, turnFrames = false, 0
local function rms(es)
  local n, ss, w = 0, 0, 0
  for _, e in ipairs(es) do n = n + 1; ss = ss + e * e; w = math.max(w, math.abs(e)) end
  return n > 0 and math.sqrt(ss / n) or 0, w
end
local function highsAndLows()
  -- (NOAA's highs and lows: a parabola through the pen's line within 40
  -- minutes of its highest or lowest near each)
  local dts, dzs = {}, {}
  local f = io.open(DIR .. "tests/noaa-hilo-2027-01-01.csv", "r")
  if not f or next(NOAA) == nil then if f then f:close() end; return nil end
  for line in f:lines() do
    local d, hh, mm, z, ty = line:match("^2027%-01%-(%d%d) (%d%d):(%d%d),%s*([-%d.]+),%s*(%a)")
    if d then
      local h0 = (tonumber(d) - 1) * 24 + tonumber(hh) + tonumber(mm) / 60
      local sg = (ty == "H") and 1 or -1
      local bi
      for i, p in ipairs(trace) do
        if math.abs(p[1] - h0) < 1.5 and (not bi or sg * p[2] > sg * trace[bi][2]) then bi = i end
      end
      if bi and trace[bi][1] > 0.5 and trace[bi][1] < TOUR_HOURS - 0.5 then
        local hb = trace[bi][1]
        local n, sx, sx2, sx3, sx4, sy, sxy, sx2y = 0, 0, 0, 0, 0, 0, 0, 0
        for _, p in ipairs(trace) do
          local x = p[1] - hb
          if math.abs(x) < 0.67 then
            n = n + 1; sx = sx + x; sx2 = sx2 + x * x; sx3 = sx3 + x ^ 3; sx4 = sx4 + x ^ 4
            sy = sy + p[2]; sxy = sxy + x * p[2]; sx2y = sx2y + x * x * p[2]
          end
        end
        local function det3(a, b, c, d2, e, f2, g, h, i) return a * (e * i - f2 * h) - b * (d2 * i - f2 * g) + c * (d2 * h - e * g) end
        local D = det3(sx4, sx3, sx2, sx3, sx2, sx, sx2, sx, n)
        local A = det3(sx2y, sx3, sx2, sxy, sx2, sx, sy, sx, n) / D
        local B = det3(sx4, sx2y, sx2, sx3, sxy, sx, sx2, sy, n) / D
        local C = det3(sx4, sx3, sx2y, sx3, sx2, sxy, sx2, sx, sy) / D
        local xm = -B / (2 * A)
        local dt, dz = (hb + xm - h0) * 60, 100 * (C - B * B / (4 * A) - tonumber(z))
        dts[#dts + 1] = dt; dzs[#dzs + 1] = dz
        print(string.format("  %s %s:%s %s  NOAA %+.2f m, the pen %+.2f m: %+3.0f min, %+4.1f cm", d, hh, mm,
          ty == "H" and "high" or "low ", tonumber(z), C - B * B / (4 * A), dt, dz))
      end
    end
  end
  f:close()
  return dts, dzs
end
local function tourEnd()
  local sr, sw = rms(eSum)
  local nr, nw = rms(eNoaa)
  print(string.format("  the pen against the sum: %.1f cm of sea RMS, %.1f at most", sr, sw))
  local ok = sr < 5
  if #eNoaa > 0 then
    print(string.format("  the pen against NOAA's: %.1f cm RMS, %.1f at most", nr, nw))
    local dts, dzs = highsAndLows()
    if dts and #dts > 0 then
      local tr, zr = rms(dts), rms(dzs)
      print(string.format("  the highs and lows the pen drew (%d): %.0f minutes RMS from NOAA's, %.1f cm", #dts, tr, zr))
      ok = ok and nr < 6 and tr < 8 and zr < 6
    end
  end
  SLATE.show(SLATE.say, ok and "say-right" or "say-wrong")
  print("RESULT tide predictor tour: " .. (ok and "PASS" or "FAIL"))
  print("  its sounds: " .. snd:report())
  tour = nil
  handOn = false
end

local function say()
  local h = MC.hours()
  local z = noaaAt(h)
  print(string.format("  hour %5.1f   the pen %+5.2f m   the sum %+5.2f m%s", h, MC.level(), MC.sea(h),
    z and string.format("   NOAA %+5.2f m", z) or ""))
end

if tour then
  print("\nKELVIN'S TIDE PREDICTOR -- the tour")
  print(string.format("set for %d-%02d-%02d 0h GMT (Boston):", DATE[1], DATE[2], DATE[3]))
  for i = #MC.cols, 1, -1 do
    local col = MC.cols[i]
    local a = MC.args[col.k.name]
    print(string.format("  %-4s %6.2f deg an hour: crank %.2f cm (f %.3f), at %5.1f deg", col.k.name, col.k.speed, col.A, a.f, (a.vu - col.k.phase) % 360))
  end
  print(string.format("  the season's level %+.3f m: the cord's fixed end set for it", MC.datum))
end

-- ---------------------------------------------------------------------
-- what you hear (../../lib/sounds.lua), from the physics: the main shaft's
-- mitre gears meshing. Each sixteenth of a turn of the main shaft (a tooth
-- of its 16-tooth mitres, measured from its turns) a soft brass click, as
-- loud as the shaft turns fast, and quiet: it only says the brass is
-- moving (William, 2026-12-17). TP_SNDCAL=1 prints each.
-- ---------------------------------------------------------------------
snd = dofile(DIR .. "../../lib/sounds.lua").new(v, { lib = DIR .. "../../", own = DIR, maxPerFrame = 1 })
snd:load("tooth", { "sounds/brass-click-1.wav", "sounds/brass-click-2.wav", "sounds/brass-click-3.wav" })
local SND_CAL = os.getenv("TP_SNDCAL") == "1"
local soundT, lastTurns, toothAcc = 0, nil, 0
local function listen()
  soundT = soundT + FRAME_DT; snd.t = soundT; snd:frame()
  local tu = MC.main.turns()
  if lastTurns then
    local d = math.abs(tu - lastTurns)
    toothAcc = toothAcc + d * 16
    if toothAcc >= 1 then
      toothAcc = toothAcc - math.floor(toothAcc)
      local rate = d / FRAME_DT                                     -- (turns a second)
      local loud = math.min(1, rate / 0.4)
      if SND_CAL then print(string.format("CAL %.3f a tooth meshes, the main shaft at %.3f turns/s", soundT, rate)) end
      snd:play("tooth", 0.02 + 0.06 * loud)
    end
  end
  lastTurns = tu
end

-- ---------------------------------------------------------------------
-- at rest: the hand stopped and nothing moving for REST_S, the simulation
-- stops stepping until Space
-- ---------------------------------------------------------------------
local REST_S = 0.5
local restFor, resting = 0, false
local function restPre()
  if not resting then return false end
  if handOn then resting, restFor = false, 0; applyTiming(); return false end
  v.timeStep = 0
  return true
end
-- (judged by how far things go, not how fast: with the hand stopped, the
-- gears' play under the cord's pull and the pen's slide dither for ever,
-- a hundredth of a radian a second, a millimetre a second, going nowhere)
local restAt
local function restPost()
  if resting or handOn or tour or handW > 1e-4 then restFor, restAt = 0, nil; return end
  local tu, py = MC.main.turns(), MC.pen.body:getCenterOfMassPosition().y
  if restAt and math.abs(tu - restAt[1]) < 0.0005 and math.abs(py - restAt[2]) < 0.05 then
    restFor = restFor + FRAME_DT
  else restFor, restAt = 0, { tu, py } end
  if os.getenv("TP_REST") ~= "0" and restFor >= REST_S then resting = true; v.timeStep = 0 end
end

-- ---------------------------------------------------------------------
-- stepping
-- ---------------------------------------------------------------------
v:preSim(function(N)
  if holdPre() then return end
  if restPre() then return end
  for k = 1, NSTEPS - 1 do drive(STEP); v:stepSimulation(STEP, 0, STEP) end
  drive(STEP)
end)
v:postSim(function(N)
  SLATE.tick()
  if resting then return end                       -- (nothing moves: nothing to draw again)
  for _, s in ipairs(MC.GR.shafts) do s.track() end
  moveRiders()
  drawCord()
  if holdNow then return end
  restPost()
  if not resting then listen() end
  t = t + FRAME_DT
  if handW > 0.5 and not senseSet then
    turnFrames = turnFrames + 1
    if turnFrames >= 20 then senseSet = true; MC.mainSense = MC.main.turns() >= 0 and 1 or -1 end
  end
  if senseSet then MC.paperFrame() end
  moveTicks()
  slateNumbers()
  if tour then
    tourT = tourT + FRAME_DT
    if tour == 1 and tourT > 2 then
      tour = 2; handOn = true
      print("the hand turns: " .. TOUR_HOURS .. " tide hours")
      SLATE.show(SLATE.say, "say-turning")
    elseif tour == 2 and senseSet then
      local h = MC.hours()
      trace[#trace + 1] = { h, MC.level() }
      if h >= nextH then
        eSum[#eSum + 1] = 100 * (MC.level() - MC.sea(h))
        local z = noaaAt(h)
        if z then eNoaa[#eNoaa + 1] = 100 * (MC.level() - z) end
        if LOG then say() end
        nextH = nextH + 1
        if nextH > TOUR_HOURS then tourEnd() end
      end
    end
  elseif LOG and senseSet and MC.hours() >= nextH then
    say(); nextH = math.floor(MC.hours()) + 1
  end
end)

-- ---------------------------------------------------------------------
-- keys, help, hover
-- ---------------------------------------------------------------------
v:addShortcut("Space", function()
  if tour then return end
  handOn = not handOn
  SLATE.show(SLATE.say, handOn and "say-turning" or "say-stopped")
end)
if not hallPath then
  local f = io.open(DIR .. "MANUAL.pdf", "r")
  if f then
    f:close()
    local MANUAL = dofile(DIR .. "../../lib/open-manual.lua")
    for _, k in ipairs({ "H", "F1" }) do v:addShortcut(k, function() MANUAL.open(DIR, "the tide predictor's manual") end) end
  end
end
v:onParamChanged(function(N, name, value)
  if name == "speed" then applyTiming() end
end)
pcall(function()
  v:setHelpText(table.concat({
    "KELVIN'S TIDE PREDICTOR  (Babbage's Hall)",
    "KEYS: Space the hand turns or stops (after the tour); V close to the paper and slate, and back",
    "",
    "Boston's tide as a sum of twelve waves, each a crank turned by gears at",
    "its own speed (the Moon's, the Sun's, their mixtures), as long as its",
    "height, set to its phase for 1 January 2027. Each crank lifts a pulley",
    "on a slotted yoke; one cord over and under them all moves twice their",
    "heights added up, and its pen draws the tide on the moving paper:",
    "1 cm a tide hour, a line at each midnight, the red line mean sea level.",
    "",
    "THE TOUR: set; three days turned; the pen's line against NOAA's own",
    "predictions for those days, hour by hour, and its highs and lows.",
    "",
    "WHAT TO WATCH",
    "  M2, the Moon's twice-a-day tide, the longest crank, nearest the pen.",
    "  The others beat against it: the spring and neap tides, the day's two",
    "  highs unequal (K1 and O1, the Moon off the equator).",
  }, "\n"))
end)
if v.onHover then
  local KEY = {}
  -- (a part drawn by its printed shape is the mesh that follows its body:
  -- hover finds the mesh)
  local MESH = {}
  for _, f in ipairs(MC.followers) do if not f.turn then MESH[f.speck] = f.obj end end   -- (not a pulley's mark: the yoke's own look)
  local function objectKey_(o) return objectKey(MESH[o] or o) end
  for _, col in ipairs(MC.cols) do
    if col.yoke then
      KEY[objectKey_(col.yoke)] = string.format("%s: %.2f degrees an hour, %.3f m at Boston: its crank %.2f cm",
        col.k.name, col.k.speed, col.k.amp, col.A)
    end
  end
  for _, col in ipairs(MC.cols) do
    local tr = col.k.train
    local how = tr and string.format("turned %d/%d x %d/%d of the main shaft's speed", tr[1], tr[2], tr[3], tr[4]) or "turned at the main shaft's own speed"
    KEY[objectKey_(col.crank.obj)] = string.format("%s's crank: %s, %.2f degrees an hour; its pin %.2f cm out", col.k.name, how, col.k.speed, col.A)
    if col.mid then KEY[objectKey_(col.mid.obj)] = string.format("%s's middle shaft: %d/%d of the drive's speed", col.k.name, tr[1], tr[2]) end
    if col.drive ~= col.crank then KEY[objectKey_(col.drive.obj)] = string.format("%s's column: turned by its mitre gears off the main shaft", col.k.name) end
  end
  KEY[objectKey_(MC.main.obj)] = "the main shaft: the hand turns it once in 12 tide hours (S2's speed); every column takes its turns off it"
  for _, h in ipairs(handle) do KEY[objectKey(h.obj)] = "the hand's crank: once in 12 tide hours (the 'hand' slider: how fast)" end
  KEY[objectKey(MC.pen)] = "the pen, on the cord's end: twice the pulleys' heights added up"
  KEY[objectKey(P.sheet)] = "the paper: 1 cm a tide hour, moved by the main shaft; the red line mean sea level"
  v:onHover(function(N, obj, x, y, z)
    local s = KEY[objectKey(obj)]
    if not s then return nil end
    return s .. string.format("\nhour %.1f: the pen %+.2f m, the sum %+.2f m", MC.hours(), MC.level(), MC.sea(MC.hours()))
  end)
end

common.setCamera(btVector3((XL + XS + 20) / 2, 48, 175), btVector3((XL + XS + 20) / 2, 17, 0))
-- V: close to the paper and the slate, where the slate's lettering is as
-- big as the hall's standard asks (the whole machine is too wide for it);
-- and back. In the hall, Tab after stepping in brings you here too
EXHIBIT_CLOSE = { pos = btVector3((P.x0 + XS + 18) / 2, 34, 84), look = btVector3((P.x0 + XS + 18) / 2, 14, 0),
  name = "close to the paper and the slate" }
v:addShortcut("V", function()
  local c = v.cam
  c:setUpVector(btVector3(0, 1, 0), true)
  local b = EXHIBIT_CLOSE.back
  if b then c.pos = b.pos; c.look = b.look; EXHIBIT_CLOSE.back = nil
  else
    EXHIBIT_CLOSE.back = { pos = c.pos, look = c.look }
    c.pos = EXHIBIT_CLOSE.pos; c.look = EXHIBIT_CLOSE.look
  end
end)
moveRiders()
drawCord()
holdStart()
