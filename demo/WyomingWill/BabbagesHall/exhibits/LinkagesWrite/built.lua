-- built.lua: the linkages that write, built as real parts. Every link is a
-- bar in its own layer (straight, or bent where it must dodge something);
-- a crank's shaft rises from under the table (its motor and belt there) to
-- the crank and no higher; each fixed pivot stands on a post, from the board
-- or down from a frame above; each pin runs between its two links; and each
-- pen is a bracket on its link: straight down to the paper, or bent (a drop,
-- a foot under all the links, a tip). The cranks are tied as by belts, each
-- linkage at its phase. Every few steps, everything vertical is checked
-- against every link, foot and vertical thing in the layers it passes: a
-- meeting is a collision, marked red where it happens, and named.
-- TURNS (the default): the linkages take turns, one on the board at a time,
-- each stacked alone and every pen straight. The first linkage is built,
-- its crank turns once and its pen draws its stroke; it is taken away (its
-- ink stays on the paper) and the next is built, until the letter is done.
-- Each crank turns only as far as its pen needs: from where its stroke
-- starts to where it ends (less what earlier linkages drew), not out and
-- back. Posts stand on the floor where they can.
-- THE ALPHABET OF LINKAGES (the default, alphabet-built-data.lua, 2026-12-02): two levels, 1 the
-- fewest linkages and 2 the most exact (writing-machines' synthesis/judge.py, make-built2.py); lines by Hoecken's
-- slider (a crank, a rod on its pin sliding through a collar that swivels on a post), arcs by an
-- arm, bowls by the families, and a few of the exhibit's old linkages. Each family its colour, its
-- name on the legend behind the board as each linkage takes its turn (step 5, 2026-12-03).
--   bpp built.lua           to watch (BU_SET="H 2", BU_MODE=turns|straight|bent|shaped, BU_SPEED=10,
--                            BU_FILE=built-data.lua: the exhibit's three levels; onecrank-built-data.lua: the
--                            one-crank linkages, several pens on one linkage; cursive-built-data.lua: the
--                            cursive letters, lowercase, at the alphabet's two levels: A-Z keys type them);
--   bpp -f built.lua -n N   the check without a window (BU_ALL=1: every letter; BU_LOG=file)
local common = require "common"
local DIR
local DATA = os.getenv("BU_FILE") or BU_FILE or "alphabet-built-data.lua"     -- (or built-data.lua, onecrank-built-data.lua, cursive-built-data.lua;
                                     -- BU_FILE as a global: the launchers built-*.lua set it, so bpp's menus can open each)
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/LinkagesWrite/" }) do
  local f = io.open(d .. DATA, "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "built.lua: can't find " .. DATA .. " (writing-machines' synthesis/make-built.py, make-onecrank-built.py make them)")
local BUILT = dofile(DIR .. DATA)
local LEVELS = BUILT.LEVELS or { "sloppy", "ok", "very good" }     -- (the alphabet: fewest linkages, most exact)
local TOL = BUILT.TOL                                 -- (the alphabet: each pen against its planned path)
BUILT.LEVELS, BUILT.TOL = nil, nil
local CMH = 8.0                                       -- (the letter's height, cm)
local W, R = 0.04 * CMH, 0.015 * CMH                 -- (a bar's width; a pin's, post's, pen's radius)
local DY = 0.5                                        -- (a layer apart)
local BOARD_T = 1.0
local RHO = 0.00124 * 0.8 * 0.3                     -- (as the exhibit's: a PLA bar, 8 x 3 mm: kg a cm)
local HZ = tonumber(os.getenv("BU_HZ") or "600")
local MI = tonumber(os.getenv("BU_MI") or "50")          -- (the motor's push, as the exhibit's)
local PERIOD = tonumber(os.getenv("BU_PERIOD") or "6")       -- (a turn's seconds at speed 1)
local SPEED = tonumber(os.getenv("BU_SPEED") or "10")        -- (how fast it runs: physics steps a frame, a slider, 1 to 40)
-- (each frame SPEED steps of 1/HZ: the same physics, SPEED times as fast to watch)
local function setSpeed(n) SPEED = math.max(1, math.floor(n + 0.5)); common.setTiming(SPEED / HZ, SPEED, 1 / HZ) end
setSpeed(SPEED)
v.gravity = btVector3(0, tonumber(os.getenv("BU_G") or "-981"), 0)
pcall(function() v.showConstraints = false end)
pcall(function() v:setSolverIterations(80) end)
local ident = btQuaternion(0, 0, 0, 1); local AXIS = btVector3(0, 1, 0)
local ZTOY = btQuaternion(btVector3(1, 0, 0), -math.pi / 2)
local LINK_COL = { "#2b6cb0", "#6b8e23", "#d35400", "#8e44ad", "#16a085", "#7f6a3a", "#b03060" }
local PEN_COL = "#e0218a"
local CRANK_COL = "#f1c40f"          -- (every crank gold, so it stands out from its linkage's links)
local GUIDE_COL = "#8a8a8a"          -- (the letter's planned strokes, under the ink: grey, which no family uses, wider than the ink so it shows round it)
local GUIDE_W = 0.7
local TRACE_COL = "#1a1a1a"          -- (each pen's path over the turn, ink on the paper over its stroke)
-- THE FAMILIES (step 5, William, 2026-12-03): in the alphabet each linkage is drawn in its family's colour
-- (legend/families.lua, made by make-legend.py with the legend's pictures), its name on the legend behind
-- the board and in the status line as it takes its turn, so that a visitor learns the alphabet of linkages
-- by sight. Data without families (built-data.lua, onecrank-built-data.lua) keeps a colour a linkage.
local FAM = {}
do
  local ok, F = pcall(dofile, DIR .. "legend/families.lua")
  if ok and type(F) == "table" then
    for i, f in ipairs(F) do f.i = i; FAM[f.key] = f end
    FAM.OLD = F.OLD
  end
end
local function famOf(P)                  -- (a linkage's family: its key (with -old), name, colour), or nil
  local f = P.family and FAM[P.family]
  if not f then return nil end
  local extra = {}
  if P.variant then extra[#extra + 1] = P.variant end
  if P.old then extra[#extra + 1] = FAM.OLD or "the old exhibit's" end
  return { key = P.family .. (P.old and "-old" or ""), i = f.i, col = f.col,
           name = f.name .. (#extra > 0 and " (" .. table.concat(extra, ", ") .. ")" or "") }
end
local board = Cube(44, 1, 44, 0); board.collides = false; board.col = "#f3ead2"; v:add(board)
board.trans = btTransform(ident, btVector3(0, BOARD_T - 0.5, 0))
local anchor = Cube(0.01, 0.01, 0.01, 0); anchor.collides = false; v:add(anchor)
local function yawOf(body)
  local q = body:getCenterOfMassTransform():getRotation(); local th = q:getAngle()
  if th < 1e-9 then return 0 end
  return q:getAxis().y >= 0 and th or -th
end
local function rot(yaw, x, z) local c, s = math.cos(yaw), math.sin(yaw); return x * c + z * s, -x * s + z * c end
local function worldXZ(body, lx, lz)
  local c = body:getCenterOfMassPosition(); local x, z = rot(yawOf(body), lx, lz); return c.x + x, c.z + z
end
local function segd(px, pz, ax, az, bx, bz)
  local dx, dz = bx - ax, bz - az; local L2 = dx * dx + dz * dz
  local t = L2 > 0 and math.max(0, math.min(1, ((px - ax) * dx + (pz - az) * dz) / L2)) or 0
  local qx, qz = ax + t * dx - px, az + t * dz - pz; return math.sqrt(qx * qx + qz * qz)
end
local S = { letter = "H", level = 3, mode = "turns" }
-- (a letter as this data has it: the capitals' upper case, cursive's lower; a key or BU_SET gives either)
local function pick(c) if BUILT[c] then return c end; if BUILT[c:lower()] then return c:lower() end; if BUILT[c:upper()] then return c:upper() end; return c end
do
  local s = os.getenv("BU_SET"); if s then local c, lv = s:match("^%s*(%a)%s*(%d?)"); if c then S.letter = c; S.level = tonumber(lv) or 3 end end
  S.letter = pick(S.letter)
  if os.getenv("BU_MODE") then S.mode = os.getenv("BU_MODE") end
  -- (data without turns, the one-crank linkages': bent pens)
  do local L1 = next(BUILT); if L1 and BUILT[L1] then local any = BUILT[L1][1] or BUILT[L1][2] or BUILT[L1][3]
    if any and not any.turns and not os.getenv("BU_MODE") then S.mode = "bent" end end end
  -- (a start this data doesn't have: its first letter that has one, at its best level)
  if not (BUILT[S.letter] and BUILT[S.letter][S.level]) then
    local done = false
    for lv = 3, 1, -1 do if not done and BUILT[S.letter] and BUILT[S.letter][lv] then S.level, done = lv, true end end   -- (the letter, at its best level here)
    for i = 0, 25 do local c = pick(string.char(65 + i))
      for lv = 3, 1, -1 do if not done and BUILT[c] and BUILT[c][lv] then S.letter, S.level, done = c, lv, true end end
    end
  end
end
-- THE LEGEND: a card on a stand behind the board, leaning back to face the visitor. On the left the
-- level, the name of the linkage drawing now and "linkage j of n"; on the right a row for each family
-- the alphabet uses, in its colour: lit (a pointer) while one of its linkages takes its turn, plain
-- where the letter has one, dim where it has none. Its pictures: make-legend.py.
local LEG = nil
do
  local rows, seen = {}, {}
  for _, c in pairs(BUILT) do for _, lv in pairs(c) do for _, E in pairs(lv) do
    if type(E) == "table" and E.pens then for _, P in ipairs(E.pens) do
      local F = famOf(P); if F and not seen[F.key] then seen[F.key] = true; rows[#rows + 1] = F end
    end end
  end end end
  table.sort(rows, function(a, b) if a.i ~= b.i then return a.i < b.i end return a.key < b.key end)
  if #rows > 0 then
    LEG = { rows = rows, shown = {} }
    local T, Z0, Y0 = math.rad(15), -23.2, BOARD_T + 0.05            -- (its lean back; where it stands, at the board's back edge)
    local Q = btQuaternion(btVector3(1, 0, 0), -T)
    local ct, st = math.cos(T), math.sin(T)
    local function at(x, s, n) return btVector3(x, Y0 + s * ct + n * st, Z0 - s * st + n * ct) end   -- (s up the card, n out of it)
    local function tile(w, h, x, s)
      local c = Cube(w, h, 0.02, 0); c.collides = false; v:add(c); c.trans = btTransform(Q, at(x, s, 0.04)); return c
    end
    local RW, RH = 27, 27 * 150 / 2000                                   -- (a row: 27 cm by 2.0)
    local LW = 16                                                        -- (the left column)
    local HP = math.max(#rows * RH, LW * (130 * 3 + 300) / 1000) + 0.8  -- (the card's height)
    local XL, XR = -(LW + 0.8 + RW) / 2 + LW / 2, (LW + 0.8 + RW) / 2 - RW / 2
    local back = Cube(LW + RW + 2.0, HP + 0.6, 0.3, 0); back.collides = false; back.col = "#6b4423"; v:add(back)
    back.trans = btTransform(Q, at(0, HP / 2, -0.15))
    local card = Cube(LW + RW + 1.2, HP - 0.2, 0.02, 0); card.collides = false; card.col = "#e2d6ba"; v:add(card)
    card.trans = btTransform(Q, at(0, HP / 2, 0.02))
    local top = HP - 0.4
    LEG.title = tile(LW, LW * 0.13, XL, top - LW * 0.065)
    LEG.level = tile(LW, LW * 0.13, XL, top - LW * 0.195)
    LEG.now = tile(LW, LW * 0.30, XL, top - LW * 0.41)
    LEG.turn = tile(LW, LW * 0.13, XL, top - LW * 0.625)
    for r, F in ipairs(rows) do F.tile = tile(RW, RH, XR, top - (r - 0.5) * RH) end
  end
end
local function legPic(t, name)
  if LEG and t and LEG.shown[t] ~= name then LEG.shown[t] = name; t.tex = DIR .. "legend/" .. name .. ".png" end
end
-- what the legend shows: the letter and level, the linkage taking its turn (j of n, its family F); nil j: idle, "done": drawn
local function showLegend(letter, level, j, n, F)
  if not LEG then return end
  local here = {}
  local L = letter and BUILT[letter] and BUILT[letter][level]
  if L then for _, E in pairs(L) do if type(E) == "table" and E.pens then
    for _, P in ipairs(E.pens) do local G = famOf(P); if G then here[G.key] = true end end
  end end end
  legPic(LEG.title, "title")
  legPic(LEG.level, "level-" .. math.min(level or 1, 2))
  legPic(LEG.now, j == "done" and "now-done" or (F and "now-" .. F.key) or "now-none")
  legPic(LEG.turn, (type(j) == "number" and n) and string.format("turn-%d-%d", j, n) or "turn-none")
  for _, R in ipairs(LEG.rows) do
    legPic(R.tile, "row-" .. R.key .. "-" .. ((type(j) == "number" and F and F.key == R.key) and "now" or (here[R.key] and "in" or "off")))
  end
end
showLegend(nil, 1, nil, nil, nil)
local B = nil                                        -- (the letter built: in turns, the linkage on the board)
local KEEP = {}                                      -- (in turns: what stays on the paper from turn to turn, the guides and the ink)
local function clearKeep() for _, o in ipairs(KEEP) do v:remove(o) end; KEEP = {} end
local LOG = os.getenv("BU_LOG") and io.open(os.getenv("BU_LOG"), "w")
local function say(line) print(line); if LOG then LOG:write(line, "\n"); LOG:flush() end end
local function takeDown()
  if not B then return end
  for _, c in ipairs(B.cons) do v:removeConstraint(c) end
  for _, o in ipairs(B.objs) do v:remove(o) end
  B = nil
end
local function build(letter, level, mode, turn)
  takeDown()
  local E = BUILT[letter] and BUILT[letter][level] and BUILT[letter][level][mode]
  if not E then say(string.format("  (no %s, %s here: %s)", letter, LEVELS[level], DATA)); return false end
  local bent = (mode ~= "straight" and mode ~= "turns")
  turn = E.turns and (turn or 1) or nil
  while turn and E.pens[turn] and E.pens[turn].skip do turn = turn + 1 end       -- (a linkage that would draw nothing new: not built)
  if turn and not E.pens[turn] then return false end
  B = { letter = letter, level = level, mode = mode, E = E, objs = {}, cons = {}, links = {}, verts = {}, feet = {}, drawn = {},
        hits = {}, nhits = 0, marks = 0, cranks = {}, t = 0, turn = turn,
        sweep = turn and E.pens[turn].sweep and math.rad(E.pens[turn].sweep) or 2 * math.pi }
  local function add(o) v:add(o); B.objs[#B.objs + 1] = o; return o end
  B.add = add
  local function keep(o) v:add(o); if turn then KEEP[#KEEP + 1] = o else B.objs[#B.objs + 1] = o end; return o end
  B.keep = keep
  -- (the pens, every linkage's; their strokes: in each pen, or in the bent build's linkages)
  local SB = BUILT[letter][level].bent
  local STROKES, base = {}, {}
  for li, P in ipairs(E.pens) do
    base[li] = #STROKES
    for pi, PEN in ipairs(P.pens or { P.pen }) do STROKES[#STROKES + 1] = PEN.stroke or SB.pens[li].stroke end
  end
  local GUIDE = E.guide or STROKES                    -- (the alphabet: the letter itself, under the pens' paths)
  local x0, x1, y0, y1 = 1e9, -1e9, 1e9, -1e9
  for _, st in ipairs(GUIDE) do for _, q in ipairs(st) do x0, x1, y0, y1 = math.min(x0, q[1]), math.max(x1, q[1]), math.min(y0, q[2]), math.max(y1, q[2]) end end
  local bx, by = (x0 + x1) / 2, (y0 + y1) / 2
  B.bx, B.by = bx, by
  local function Wp(p) return CMH * (p[1] - bx), -CMH * (p[2] - by) end
  for _, s in ipairs((turn or 1) == 1 and GUIDE or {}) do          -- (in turns, drawn once, at the first)
    for i = 1, #s - 1 do
      local xa, za = Wp(s[i]); local xb, zb = Wp(s[i + 1]); local dx, dz = xb - xa, zb - za; local len = math.sqrt(dx * dx + dz * dz)
      if len > 1e-4 then local c = keep(Cube(len + GUIDE_W, 0.01, GUIDE_W, 0)); c.collides = false; c.col = GUIDE_COL
        c.trans = btTransform(btQuaternion(AXIS, math.atan2(-dz, dx)), btVector3((xa + xb) / 2, BOARD_T + 0.005, (za + zb) / 2)) end
    end
  end
  local J = bent and #STROKES or 0
  local K = turn and E.pens[turn].links or E.links
  local function yL(n) return BOARD_T + DY * (J + n) end
  local function yF(f) return BOARD_T + DY * f end
  local TOP = BOARD_T + DY * (J + K + 1)
  B.TOP = TOP
  local nb = 0
  -- Hoecken's slider: the crank; the rod, hinged to its pin, sliding through the collar; the collar on
  -- its post, free to turn (a btSliderConstraint along the rod, as William's Walkers/Hoecken_slider_parts.lua)
  local function hoecken(P, j, col)
    local yc, yr = yL(P.crank_layer), yL(P.rod_layer)
    local Ox, Oz = Wp(P.O); local Ax, Az = Wp(P.A); local Cx, Cz = Wp(P.C); local Px, Pz = Wp(P.pen.p)
    local ux, uz = Cx - Ax, Cz - Az; local LC = math.sqrt(ux * ux + uz * uz); ux, uz = ux / LC, uz / LC
    local back, reach = CMH * P.back, CMH * P.reach
    local m = RHO * math.max(back + reach, 0.5)          -- (every part as heavy as the rod: Bullet's joints go soft between very unequal bodies)
    local function bar(name, x1, z1, x2, z2, y, colr)
      local dx, dz = x2 - x1, z2 - z1; local len = math.sqrt(dx * dx + dz * dz); local cx, cz = (x1 + x2) / 2, (z1 + z2) / 2
      local yaw = math.atan2(-dz, dx); local tr = btTransform(btQuaternion(AXIS, yaw), btVector3(cx, y, cz))
      local I = m * math.max(len, 0.5) ^ 2 / 12
      local b = btRigidBody(m, btDefaultMotionState(tr), btBoxShape(btVector3(len / 2, 0.15, W)), btVector3(I, I, I))
      local o = Cube(0.02, 0.02, 0.02, 0); o.body = b; o.collides = false; add(o); o.trans = tr
      b:setActivationState(4)
      if os.getenv("BU_LOCK") ~= "0" then
        pcall(function() b:setAngularFactor(btVector3(0, 1, 0)) end)
        pcall(function() b:setLinearFactor(btVector3(1, 0, 1)) end)
      end
      local L = { body = b, y = y, c = { cx, cz }, yaw = yaw, name = j .. ":" .. name, pen = j, segs = {} }
      function L.loc(x, z) return rot(-yaw, x - cx, z - cz) end
      function L.seg(xa, za, xb, zb)                    -- (a bar of this body, from one world point to another, as built)
        local lx1, lz1 = L.loc(xa, za); local lx2, lz2 = L.loc(xb, zb)
        L.segs[#L.segs + 1] = { lx1, lz1, lx2, lz2 }
        local ln = math.sqrt((lx2 - lx1) ^ 2 + (lz2 - lz1) ^ 2)
        local e = add(Cube(ln + W, 0.2, W, 0)); e.collides = false; e.col = colr
        B.drawn[#B.drawn + 1] = { obj = e, body = b, mx = (lx1 + lx2) / 2, mz = (lz1 + lz2) / 2, a = math.atan2(-(lz2 - lz1), lx2 - lx1), y = y }
      end
      L.seg(x1, z1, x2, z2)
      B.links[#B.links + 1] = L
      return L
    end
    local crank = bar("crank", Ox, Oz, Ax, Az, yc, CRANK_COL)
    local rod = bar("rod", Ax - back * ux, Az - back * uz, Ax + reach * ux, Az + reach * uz, yr, col)
    if P.pen.foot then local fx, fz = Wp(P.pen.foot)                 -- (the pen's bracket: from the rod, clear of the collar's travel, out to the pen)
      if (fx - Px) ^ 2 + (fz - Pz) ^ 2 > 1e-4 then rod.seg(fx, fz, Px, Pz) end end
    local collar = bar("collar", Cx - 0.15 * ux, Cz - 0.15 * uz, Cx + 0.15 * ux, Cz + 0.15 * uz, yr, "#555555")       -- (short: the pin may pass within 3 mm of it)
    local function hinge(a, b, x, z)
      local pa
      if a == nil then pa = btVector3(x, b.y, z) else local lx, lz = a.loc(x, z); pa = btVector3(lx, b.y - a.y, lz) end
      local lx, lz = b.loc(x, z); local c = btHingeConstraint(a and a.body or anchor.body, b.body, pa, btVector3(lx, 0, lz), AXIS, AXIS)
      v:addConstraint(c); B.cons[#B.cons + 1] = c
      B.joints = B.joints or {}
      local la = a and { a.loc(x, z) } or nil
      B.joints[#B.joints + 1] = { a = a or { ground = true }, b = b, la = la, lb = { b.loc(x, z) }, fixed = { x, z },
                                  name = (a and a.name or "post") .. "-" .. b.name .. " of linkage " .. j, worst = 0 }
      return c
    end
    local crankH = hinge(nil, crank, Ox, Oz)
    hinge(crank, rod, Ax, Az)
    hinge(nil, collar, Cx, Cz)
    do local bx, bz = collar.loc(Cx, Cz); local rx, rz = rod.loc(Cx, Cz)
      local c = btSliderConstraint(collar.body, rod.body, btTransform(ident, btVector3(bx, 0, bz)), btTransform(ident, btVector3(rx, 0, rz)), true)
      v:addConstraint(c); B.cons[#B.cons + 1] = c end
    local slo, shi = BOARD_T - 3, yc; if P.shaft_up then slo, shi = yc, TOP end       -- (from under the table; or, the crank on top, down from its motor on the frame)
    local sh = add(Cylinder(R, shi - slo, 0)); sh.collides = false; sh.col = "#111111"
    sh.trans = btTransform(ZTOY, btVector3(Ox, (slo + shi) / 2, Oz))
    B.verts[#B.verts + 1] = { kind = "shaft", fixed = { Ox, Oz }, lo = math.max(slo, BOARD_T), hi = shi, own = { [crank] = true }, li = j,
                              name = "the shaft of linkage " .. j .. (P.shaft_up and " (from the frame)" or "") }
    local lo, hi = BOARD_T, yr; if P.up then lo, hi = yr, TOP end
    local po = add(Cylinder(R, hi - lo, 0)); po.collides = false; po.col = "#555555"
    po.trans = btTransform(ZTOY, btVector3(Cx, (lo + hi) / 2, Cz))
    B.verts[#B.verts + 1] = { kind = "post", fixed = { Cx, Cz }, lo = lo, hi = hi, own = { [collar] = true }, li = j,
                              name = "the collar's post of linkage " .. j .. (P.up and " (from the frame)" or " (from the board)") }
    local plo, phi = math.min(yc, yr), math.max(yc, yr)
    local pin = add(Cylinder(R, phi - plo + 0.2, 0)); pin.collides = false; pin.col = "#9aa3ad"
    B.verts[#B.verts + 1] = { kind = "pin", body = crank.body, l = { crank.loc(Ax, Az) }, lo = plo, hi = phi, own = { [crank] = true, [rod] = true }, li = j,
                              name = "the crank pin of linkage " .. j, obj = pin, ymid = (plo + phi) / 2 }
    local pj = base[j] + 1
    local drop = add(Cylinder(R, yr - BOARD_T, 0)); drop.collides = false; drop.col = PEN_COL
    local pl = { rod.loc(Px, Pz) }
    B.verts[#B.verts + 1] = { kind = "pen", body = rod.body, l = pl, lo = BOARD_T, hi = yr, own = { [rod] = true }, li = j, pen = pj, name = "pen " .. pj, obj = drop, ymid = (yr + BOARD_T) / 2 }
    local st = {}
    for i, q in ipairs(STROKES[pj]) do local x, z = Wp(q); st[i] = { x, z } end
    B.pens = B.pens or {}; B.pens[#B.pens + 1] = { body = rod.body, l = pl, path = {}, stroke = st }
    B.cranks[#B.cranks + 1] = { h = crankH, k = P.k, body = crank.body }
  end
  for j, P in ipairs(E.pens) do
   local col = famOf(P) and famOf(P).col or LINK_COL[(j - 1) % #LINK_COL + 1]      -- (its family's colour; else one a linkage)
   if (not turn or j == turn) and P.kind == "hoecken" then hoecken(P, j, col)
   elseif not turn or j == turn then
    local bodies = { ground = { ground = true, body = anchor.body } }
    for _, bd in ipairs(P.bodies) do
      nb = nb + 1
      if os.getenv("BU_EXLAYER") then bd = { name = bd.name, pts = bd.pts, paths = bd.paths, layer = nb } end
      local pts = {}
      for i, p in ipairs(bd.pts) do local x, z = Wp(p); pts[i] = { x, z } end
      local cx, cz = 0, 0
      for _, p in ipairs(pts) do cx = cx + p[1]; cz = cz + p[2] end
      cx, cz = cx / #pts, cz / #pts
      local y = yL(bd.layer)
      local tr = btTransform(ident, btVector3(cx, y, cz))
      -- (its mass and inertia as the exhibit's: by its length and its reach from its middle)
      local ext, len, n = 0.3, 0, #pts
      for i, p in ipairs(pts) do
        ext = math.max(ext, math.abs(p[1] - cx), math.abs(p[2] - cz))
        local q = pts[i % n + 1]; len = len + math.sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2)
      end
      if n == 2 then len = len / 2 end
      local m = RHO * math.max(len, 0.5)
      local I = m * (2 * ext) ^ 2 / 12
      local b = btRigidBody(m, btDefaultMotionState(tr), btBoxShape(btVector3(ext, 0.15, ext)), btVector3(I, I, I))
      local o = Cube(0.02, 0.02, 0.02, 0); o.body = b; o.collides = false; add(o); o.trans = tr   -- (its body set before it is added, as the exhibit does)
      b:setActivationState(4)
      -- (a link moves only in its own layer: it slides in its plane and turns about the vertical; the
      -- layers are far apart, and a pin's ends at two heights would otherwise tip it)
      if os.getenv("BU_LOCK") ~= "0" then
        pcall(function() b:setAngularFactor(btVector3(0, 1, 0)) end)
        pcall(function() b:setLinearFactor(btVector3(1, 0, 1)) end)
      end
      local L = { body = b, y = y, c = { cx, cz }, name = j .. ":" .. bd.name, pen = j, segs = {} }
      -- (its shape: bent along its paths where it must dodge, else the shortest bars joining its pins)
      local function addseg(p, q)
        local lx1, lz1, lx2, lz2 = p[1] - cx, p[2] - cz, q[1] - cx, q[2] - cz
        L.segs[#L.segs + 1] = { lx1, lz1, lx2, lz2 }
        local dx, dz = q[1] - p[1], q[2] - p[2]; local ln = math.sqrt(dx * dx + dz * dz)
        if ln > 1e-3 then
          local e = add(Cube(ln + W, 0.2, W, 0)); e.collides = false; e.col = (bd.name == "crank") and CRANK_COL or col
          B.drawn[#B.drawn + 1] = { obj = e, body = b, mx = (lx1 + lx2) / 2, mz = (lz1 + lz2) / 2, a = math.atan2(-dz, dx), y = y }
        end
      end
      if bd.paths then
        for _, path in ipairs(bd.paths) do
          local prev
          for _, p in ipairs(path) do local x, z = Wp(p); if prev then addseg(prev, { x, z }) end; prev = { x, z } end
        end
      else
        local inn, out = { 1 }, {}
        for i = 2, #pts do out[#out + 1] = i end
        while #out > 0 do
          local best, bi, bo
          for _, a in ipairs(inn) do for oi, o2 in ipairs(out) do
            local d = (pts[a][1] - pts[o2][1]) ^ 2 + (pts[a][2] - pts[o2][2]) ^ 2
            if not best or d < best then best, bi, bo = d, a, oi end
          end end
          addseg(pts[bi], pts[out[bo]]); inn[#inn + 1] = out[bo]; table.remove(out, bo)
        end
      end
      L.addseg = addseg; L.shaped = bd.paths ~= nil
      bodies[bd.name] = L; B.links[#B.links + 1] = L
    end
    local function loc(bd, x, z) if bd.ground then return btVector3(x, 0, z) end return btVector3(x - bd.c[1], 0, z - bd.c[2]) end
    local crankH
    for _, h in ipairs(P.hinges) do
      local a, b = bodies[h.a], bodies[h.b]; local x, z = Wp(h.p)
      local pa, pb = loc(a, x, z), loc(b, x, z)
      if a.ground then pa = btVector3(pa.x, b.y, pa.z) elseif b.ground then pb = btVector3(pb.x, a.y, pb.z) else pa = btVector3(pa.x, b.y - a.y, pa.z) end
      local c = btHingeConstraint(a.body, b.body, pa, pb, AXIS, AXIS); v:addConstraint(c); B.cons[#B.cons + 1] = c
      -- (to measure how well it holds: the joint as each of its two bodies has it)
      B.joints = B.joints or {}
      B.joints[#B.joints + 1] = { a = a, b = b, la = { x - (a.c and a.c[1] or 0), z - (a.c and a.c[2] or 0) }, lb = { x - (b.c and b.c[1] or 0), z - (b.c and b.c[2] or 0) },
                                  fixed = { x, z }, name = (a.ground and "post" or a.name) .. "-" .. (b.ground and "post" or b.name) .. " of linkage " .. j, worst = 0 }
      if a.ground and h.b == "crank" then
        crankH = c
        local y1 = b.y
        local sh = add(Cylinder(R, y1 - (BOARD_T - 3), 0)); sh.collides = false; sh.col = "#111111"
        sh.trans = btTransform(ZTOY, btVector3(x, (y1 + BOARD_T - 3) / 2, z))
        B.verts[#B.verts + 1] = { kind = "shaft", fixed = { x, z }, lo = BOARD_T, hi = y1, own = { [b] = true }, li = j, name = "the shaft of linkage " .. j }
      elseif b.ground or a.ground then
        local L = a.ground and b or a
        local lo, hi
        if h.up then lo, hi = L.y, TOP else lo, hi = BOARD_T, L.y end
        local po = add(Cylinder(R, hi - lo, 0)); po.collides = false; po.col = "#555555"
        po.trans = btTransform(ZTOY, btVector3(x, (lo + hi) / 2, z))
        B.verts[#B.verts + 1] = { kind = "post", fixed = { x, z }, lo = lo, hi = hi, own = { [L] = true }, li = j,
                                  name = "the post of " .. L.name .. (h.up and " (from the frame)" or " (from the board)") }
      else
        local lo, hi = math.min(a.y, b.y), math.max(a.y, b.y)
        local pin = add(Cylinder(R, hi - lo + 0.2, 0)); pin.collides = false; pin.col = "#9aa3ad"
        local V = { kind = "pin", body = a.body, l = { x - a.c[1], z - a.c[2] }, lo = lo, hi = hi, own = { [a] = true, [b] = true }, li = j,
                    name = "the pin " .. a.name .. "-" .. b.name, obj = pin, ymid = (lo + hi) / 2 }
        B.verts[#B.verts + 1] = V
      end
    end
    for pi, PEN in ipairs(P.pens or { P.pen }) do
    local pj = base[j] + pi                   -- (the pen's number over the whole letter)
    local pb = bodies[PEN.body]; local px, pz = Wp(PEN.p)
    local pen = { j = pj, body = pb.body, p = { px - pb.c[1], pz - pb.c[2] } }
    local qx0, qz0
    if bent then qx0, qz0 = Wp(PEN.q) end
    local straightpen = (not bent) or ((qx0 - px) ^ 2 + (qz0 - pz) ^ 2 < 1e-8)   -- (a bent build's pen that needn't bend: one rod)
    if not straightpen then
      local qx, qz = Wp(PEN.q); pen.q = { qx - pb.c[1], qz - pb.c[2] }; pen.yf = yF(PEN.foot)
      -- (the arm: the link reaches from the pen's point out to the drop, in the link's own layer; a
      -- bent link's paths already reach the drop)
      if not pb.shaped then pb.addseg({ px, pz }, { qx, qz }) end
      local drop = add(Cylinder(R, pb.y - pen.yf, 0)); drop.collides = false; drop.col = PEN_COL
      local flen = math.sqrt((pen.q[1] - pen.p[1]) ^ 2 + (pen.q[2] - pen.p[2]) ^ 2)     -- (rigid: its length never changes)
      local foot = add(Cube(math.max(flen, 0.05) + 2 * R, 0.15, 2 * R, 0)); foot.collides = false; foot.col = PEN_COL
      local tip = add(Cylinder(R, pen.yf - BOARD_T, 0)); tip.collides = false; tip.col = PEN_COL
      B.verts[#B.verts + 1] = { kind = "drop", body = pb.body, l = pen.q, lo = pen.yf, hi = pb.y, own = { [pb] = true }, li = j, pen = pj, name = "pen " .. pj .. "'s drop", obj = drop, ymid = (pen.yf + pb.y) / 2 }
      B.verts[#B.verts + 1] = { kind = "tip", body = pb.body, l = pen.p, lo = BOARD_T, hi = pen.yf, own = { [pb] = true }, li = j, pen = pj, name = "pen " .. pj .. "'s tip", obj = tip, ymid = (pen.yf + BOARD_T) / 2 }
      B.feet[#B.feet + 1] = { body = pb.body, a = pen.q, b = pen.p, y = pen.yf, pen = pj, obj = foot, name = "pen " .. pj .. "'s foot" }
    else
      local drop = add(Cylinder(R, pb.y - BOARD_T, 0)); drop.collides = false; drop.col = PEN_COL
      B.verts[#B.verts + 1] = { kind = "pen", body = pb.body, l = pen.p, lo = BOARD_T, hi = pb.y, own = { [pb] = true }, li = j, pen = pj, name = "pen " .. pj .. (bent and " (straight)" or ""), obj = drop, ymid = (pb.y + BOARD_T) / 2 }
    end
    local st = {}
    for i, q in ipairs(STROKES[pj]) do local x, z = Wp(q); st[i] = { x, z } end
    local need = nil                          -- (taking turns: the part of its stroke it must draw, the rest drawn already)
    if turn and P.need then need = {}; for i, q in ipairs(P.need) do local x, z = Wp(q); need[i] = { x, z } end end
    B.pens = B.pens or {}; B.pens[#B.pens + 1] = { body = pb.body, l = pen.p, path = {}, stroke = st, need = need }
    end
    B.cranks[#B.cranks + 1] = { h = crankH, k = P.k, body = bodies.crank.body }
   end
  end
  -- (pins on one link always closer than a pin's width: one eccentric stud, not a collision)
  -- (the frame overhead, that the posts "from the frame" hang from: a beam from each such post's top,
  -- back to a crossbeam on two legs at the board's back corners; all above every moving part)
  local ups = {}
  for _, e in ipairs(B.verts) do if (e.kind == "post" or e.kind == "shaft") and e.hi >= B.TOP - 1e-6 then ups[#ups + 1] = e.fixed end end
  if #ups > 0 then
    local FR, ZB, XE = "#555555", -21.5, 21.5
    local function beam(x1, z1, x2, z2)
      local dx, dz = x2 - x1, z2 - z1; local len = math.sqrt(dx * dx + dz * dz)
      local o = add(Cube(len + 0.3, 0.3, 0.3, 0)); o.collides = false; o.col = FR
      o.trans = btTransform(btQuaternion(AXIS, math.atan2(-dz, dx)), btVector3((x1 + x2) / 2, B.TOP + 0.15, (z1 + z2) / 2))
    end
    for _, q in ipairs(ups) do beam(q[1], q[2], q[1], ZB) end
    beam(-XE, ZB, XE, ZB)
    for _, x in ipairs({ -XE, XE }) do
      local leg = add(Cylinder(0.2, B.TOP + 0.3 - BOARD_T, 0)); leg.collides = false; leg.col = FR
      leg.trans = btTransform(ZTOY, btVector3(x, (B.TOP + 0.3 + BOARD_T) / 2, ZB))
    end
  end
  B.exempt = {}
  for i, e in ipairs(B.verts) do for k2, f in ipairs(B.verts) do
    if k2 > i and (e.kind == "pin" or e.kind == "pen") and (f.kind == "pin" or f.kind == "pen") and e.body and f.body then      -- (a pen at a pin of its link: one stud)
      local share = false; for L in pairs(e.own) do if f.own[L] then share = true end end
      if share then
        local ex, ez = worldXZ(e.body, e.l[1], e.l[2]); local fx, fz = worldXZ(f.body, f.l[1], f.l[2])
        if math.sqrt((ex - fx) ^ 2 + (ez - fz) ^ 2) < 2 * R then B.exempt[i .. "," .. k2] = true end
      end
    end
  end end
  for j, C in ipairs(B.cranks) do C.s = B.cranks[1].k * C.k; C.last = yawOf(C.body); C.turned = 0 end
  B.dir = (B.cranks[1].k >= 0 and 1 or -1)
  B.W = -2 * math.pi / PERIOD * B.dir
  if turn then
    if turn == 1 and BUILT[letter][level].name then say(string.format("  %s, %s: %s", letter, LEVELS[level], BUILT[letter][level].name)) end
    local F = famOf(E.pens[turn])
    local fname = F and F.name or (E.pens[turn].kind == "hoecken" and "Hoecken's slider" or "pin-jointed")
    print(string.format("  built %s, %s, turns: linkage %d of %d, %s: %d links in %d layers, its pen straight", letter, LEVELS[level], turn, #E.pens,
      fname, K, K))
    B.fname = fname
    showLegend(letter, level, turn, #E.pens, F)
    pcall(function() v.statusText = string.format("%s, %s: linkage %d of %d, %s", letter, LEVELS[level], turn, #E.pens, fname) end)
  else
  print(string.format("  built %s, %s, %s pens: %d linkages, %d links in %d layers%s", letter, LEVELS[level], mode, #E.pens, K, K,
    bent and string.format(", %d foot layers", J) or ""))
  end
  return true
end
local function place()
  if not B then return end
  for _, d in ipairs(B.drawn) do
    local x, z = worldXZ(d.body, d.mx, d.mz)
    d.obj.trans = btTransform(btQuaternion(AXIS, yawOf(d.body) + d.a), btVector3(x, d.y, z))
  end
  for _, V in ipairs(B.verts) do
    if V.obj and V.body then local x, z = worldXZ(V.body, V.l[1], V.l[2]); V.obj.trans = btTransform(ZTOY, btVector3(x, V.ymid, z)) end
  end
  for _, F in ipairs(B.feet) do
    local ax, az = worldXZ(F.body, F.a[1], F.a[2]); local bx2, bz2 = worldXZ(F.body, F.b[1], F.b[2])
    local dx, dz = bx2 - ax, bz2 - az; local ln = math.sqrt(dx * dx + dz * dz)
    F.obj.trans = btTransform(btQuaternion(AXIS, math.atan2(-dz, dx)), btVector3((ax + bx2) / 2, F.y, (az + bz2) / 2))
  end
end
-- the check: everything vertical against the links, the feet, and one another, in the layers it passes
local function xzOf(V) if V.fixed then return V.fixed[1], V.fixed[2] end return worldXZ(V.body, V.l[1], V.l[2]) end
local function hit(key, what, x, y, z, d, lim)
  if not B.hits[key] then
    B.hits[key] = { first = math.deg(math.abs(B.cranks[1].turned)), n = 0, d = d }; B.nhits = B.nhits + 1
    say(string.format("  COLLISION at %3.0f deg: %s (%.2f mm apart, %.2f mm needed)", B.hits[key].first, what, 10 * d, 10 * lim))
  end
  local H = B.hits[key]; H.n = H.n + 1
  if H.n % 6 == 1 and B.marks < 400 then
    local m = Cube(0.7, 0.7, 0.7, 0); m.collides = false; m.col = "#ff1a1a"; v:add(m); B.objs[#B.objs + 1] = m; B.marks = B.marks + 1
    m.trans = btTransform(ident, btVector3(x, y, z))
  end
end
local function check()
  local P = {}
  for i, V in ipairs(B.verts) do local x, z = xzOf(V); P[i] = { x, z } end
  for i, V in ipairs(B.verts) do
    local x, z = P[i][1], P[i][2]
    for _, L in ipairs(B.links) do
      if not V.own[L] and L.y > V.lo + 1e-6 and L.y < V.hi - 1e-6 then
        local c = L.body:getCenterOfMassPosition(); local yw = yawOf(L.body)
        for _, s in ipairs(L.segs) do
          local ax, az = rot(yw, s[1], s[2]); local bx2, bz2 = rot(yw, s[3], s[4])
          local d = segd(x, z, c.x + ax, c.z + az, c.x + bx2, c.z + bz2)
          if d < W / 2 + R then
            hit(i .. ">" .. L.name, V.name .. " meets link " .. L.name, x, L.y, z, d, W / 2 + R); break
          end
        end
      end
    end
    for _, F in ipairs(B.feet) do
      if F.pen ~= V.pen and F.y > V.lo + 1e-6 and F.y < V.hi - 1e-6 then
        local ax, az = worldXZ(F.body, F.a[1], F.a[2]); local bx2, bz2 = worldXZ(F.body, F.b[1], F.b[2])
        local d = segd(x, z, ax, az, bx2, bz2)
        if d < W / 2 + R then hit(i .. ">" .. F.name, V.name .. " meets " .. F.name, x, F.y, z, d, W / 2 + R) end
      end
    end
    for k2 = i + 1, #B.verts do
      local U = B.verts[k2]
      if not (V.pen and V.pen == U.pen) and not B.exempt[i .. "," .. k2] and math.max(V.lo, U.lo) <= math.min(V.hi, U.hi) then
        local d = math.sqrt((x - P[k2][1]) ^ 2 + (z - P[k2][2]) ^ 2)
        if d > 1e-6 and d < 2 * R then hit(i .. "=" .. k2, V.name .. " meets " .. U.name, x, math.max(V.lo, U.lo), z, d, 2 * R) end
      end
    end
  end
end
-- the drive
local frame, phase, done = 0, "settle", false
local LET = nil                                      -- (in turns: the letter's tally over its linkages' turns)
local function start()
  clearKeep(); LET = { nhits = 0, worst = 0, stuck = false }
  local ok = build(S.letter, S.level, S.mode); frame = 0; phase = "settle"; done = not ok
end
v:addParam("speed", SPEED, 1, 40, 1, "how fast it runs: physics steps a frame (the physics the same)")
v:onParamChanged(function(N, name, value) if name == "speed" then setSpeed(tonumber(value)) end end)
local ALL, ai = nil, 0
if os.getenv("BU_ALL") == "1" then
  ALL = {}
  for i = 0, 25 do for lv = 1, 3 do local c = pick(string.char(65 + i)); if BUILT[c] and BUILT[c][lv] then ALL[#ALL + 1] = { c, lv } end end end
end
local function nextAll()
  if not ALL then return false end
  ai = ai + 1; if ai > #ALL then return false end
  S.letter, S.level = ALL[ai][1], ALL[ai][2]; start(); return true
end
v:preSim(function()
  if done or not B then return end
  frame = frame + 1; B.t = B.t + SPEED / HZ
  local master = B.cranks[1]
  if phase == "settle" then
    for _, C in ipairs(B.cranks) do C.h:enableAngularMotor(true, 0, 200) end
    if B.t > 0.2 then phase = "turn"; B.t = 0; for _, C in ipairs(B.cranks) do C.last = yawOf(C.body); C.turned = 0 end end
    return
  end
  local ramp = math.min(1, B.t / 0.5)
  local w = B.W * ramp
  if B.turn then                          -- (taking turns: the last frame covers only what is left, so it stops where its range ends)
    local rem, dtf = B.sweep - math.abs(master.turned), SPEED / HZ
    if rem < math.abs(w) * dtf then w = (w >= 0 and 1 or -1) * math.max(rem, 0) / dtf end
  end
  master.h:enableAngularMotor(true, w, MI)
  for _, C in ipairs(B.cranks) do
    local y = yawOf(C.body); local d = y - C.last
    if d > math.pi then d = d - 2 * math.pi elseif d < -math.pi then d = d + 2 * math.pi end
    C.turned = C.turned + d; C.last = y
  end
  for j = 2, #B.cranks do
    local C = B.cranks[j]; local err = C.s * master.turned - C.turned
    C.h:enableAngularMotor(true, C.s * B.W * ramp - 30 * err, 4 * MI)
  end
  if frame % math.max(1, math.floor(4 / SPEED)) == 0 then        -- (every 4 steps; at speed 4 and up, every frame)
    check()
    for _, J in ipairs(B.joints or {}) do
      local ax, az, bx, bz
      if J.a.ground then ax, az = J.fixed[1], J.fixed[2] else ax, az = worldXZ(J.a.body, J.la[1], J.la[2]) end
      if J.b.ground then bx, bz = J.fixed[1], J.fixed[2] else bx, bz = worldXZ(J.b.body, J.lb[1], J.lb[2]) end
      J.worst = math.max(J.worst, math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2))
    end
    for _, Pn in ipairs(B.pens) do
      local x, z = worldXZ(Pn.body, Pn.l[1], Pn.l[2]); Pn.path[#Pn.path + 1] = { x, z }
      -- (its path, drawn on the paper as it goes: a dash every 3rd sample, over the turn)
      local n = #Pn.path
      if n % 3 == 1 and n > 1 then
        local q = Pn.lastdash or Pn.path[1]; local dx, dz = x - q[1], z - q[2]; local len = math.sqrt(dx * dx + dz * dz)
        if len > 1e-3 then
          local c = B.keep(Cube(len + 0.2, 0.01, 0.2, 0)); c.collides = false; c.col = TRACE_COL
          c.trans = btTransform(btQuaternion(AXIS, math.atan2(-dz, dx)), btVector3((x + q[1]) / 2, BOARD_T + 0.012, (z + q[2]) / 2))
        end
        Pn.lastdash = { x, z }
      end
    end
    if os.getenv("BU_TRACE") and frame % 40 == 0 then
      local Pn = B.pens[1]; local x, z = worldXZ(Pn.body, Pn.l[1], Pn.l[2])
      say(string.format("TRACE %.4f %.5f %.5f", master.turned, x / CMH + B.bx, -z / CMH + B.by))
    end
  end
  if os.getenv("BU_DEBUG") and frame % 600 == 0 then print(string.format("  t %.1f: the crank at %.0f deg", B.t, math.deg(master.turned))) end
  local stuck = B.t > 3 * PERIOD
  if math.abs(master.turned) >= B.sweep + (B.turn and -0.003 or 0.02) or stuck then
    for _, C in ipairs(B.cranks) do C.h:enableAngularMotor(true, 0, 200) end
    -- (and do the pens draw what they should? each pen's path against its stroke, both ways, in letter heights)
    local worst = 0
    for _, Pn in ipairs(B.pens) do
      local h = 0
      for _, q in ipairs(Pn.path) do
        local best = 1e9
        for i = 1, #Pn.stroke - 1 do local a, b = Pn.stroke[i], Pn.stroke[i + 1]; best = math.min(best, segd(q[1], q[2], a[1], a[2], b[1], b[2])) end
        h = math.max(h, best)
      end
      for _, a in ipairs(Pn.need or Pn.stroke) do
        local best = 1e9
        for i = 1, #Pn.path - 1 do local p1, p2 = Pn.path[i], Pn.path[i + 1]; best = math.min(best, segd(a[1], a[2], p1[1], p1[2], p2[1], p2[2])) end
        h = math.max(h, best)
      end
      worst = math.max(worst, h / CMH)
    end
    if stuck then say(string.format("  STUCK: %s %s (%s): the crank stopped at %.0f deg", B.letter, LEVELS[B.level], B.mode, math.deg(math.abs(master.turned)))) end
    local wj
    for _, J in ipairs(B.joints or {}) do if not wj or J.worst > wj.worst then wj = J end end
    local tol = TOL or (({ 0.08, 0.04, 0.02 })[B.level] + 0.01)
    if B.turn then
      -- (one linkage's turn done: its tally into the letter's, then the next linkage, or the letter's result)
      local P = B.E.pens[B.turn]
      say(string.format("  linkage %d of %d%s: its crank turns %.0f deg; its pen draws within %.1f%% of its stroke; %d collisions (the search counted %d); joints within %.2f mm",
        B.turn, #B.E.pens, B.fname and ", " .. B.fname or "", math.deg(math.abs(master.turned)), 100 * worst, B.nhits, P.collisions or 0, wj and 10 * wj.worst or 0))
      LET.nhits = LET.nhits + B.nhits; LET.worst = math.max(LET.worst, worst); LET.stuck = LET.stuck or stuck
      if not LET.wj or (wj and wj.worst > LET.wj.worst) then LET.wj = wj end
      local nt = B.turn + 1
      while B.E.pens[nt] and B.E.pens[nt].skip do say(string.format("  linkage %d of %d: draws nothing the others have not; not built", nt, #B.E.pens)); nt = nt + 1 end
      if nt <= #B.E.pens then
        build(B.letter, B.level, B.mode, nt); frame = 0; phase = "settle"
        return
      end
      local okDraw = not LET.stuck and LET.worst <= tol
      B.okDraw = okDraw
      showLegend(B.letter, B.level, "done")
      pcall(function() v.statusText = string.format("%s, %s: drawn by %d linkages, one at a time", B.letter, LEVELS[B.level], #B.E.pens) end)
      say(string.format("  (the pens draw within %.1f%% of their strokes)", 100 * LET.worst))
      if LET.wj then say(string.format("  JOINTS: hold within %.2f mm (the worst: %s)", 10 * LET.wj.worst, LET.wj.name)) end
      say(string.format("RESULT built %s %s (turns: %d linkages, one at a time): %d collisions over their turns (the search counted %d); the pens %s",
        B.letter, LEVELS[B.level], #B.E.pens, LET.nhits, B.E.collisions,
        okDraw and "draw their strokes: PASS" or "do not draw their strokes: FAIL"))
      if not nextAll() then done = true end
      return
    end
    say(string.format("  (the pens draw within %.1f%% of their strokes)", 100 * worst))
    local okDraw = not stuck and worst <= tol
    B.okDraw = okDraw
    -- (and did every joint hold? the worst gap between a joint's two halves, in mm: a post's link off its post, a pin pulled apart)
    if wj then say(string.format("  JOINTS: %d hold within %.2f mm (the worst: %s)", #B.joints, 10 * wj.worst, wj.name)) end
    say(string.format("RESULT built %s %s (%s pens): %d collisions over a turn (the search counted %s); the pens %s",
      B.letter, LEVELS[B.level], B.mode, B.nhits, B.E.collisions >= 0 and tostring(B.E.collisions) or "-",
      okDraw and "draw their strokes: PASS" or "do not draw their strokes: FAIL"))
    if not nextAll() then done = true end
  end
end)
v:postSim(function() place() end)
-- keys
for i = 0, 25 do local c = string.char(65 + i); v:addShortcut(c, function() S.letter = pick(c); start() end) end
for lv = 1, 3 do v:addShortcut(tostring(lv), function() S.level = lv; start() end) end
local MODES = { "turns", "straight", "bent", "shaped" }
pcall(function() v:addShortcut("Tab", function()              -- (the next mode this data has for the letter)
  local i = 1; for k, m in ipairs(MODES) do if m == S.mode then i = k end end
  for n = 1, #MODES do
    local m = MODES[(i + n - 1) % #MODES + 1]
    local L = BUILT[S.letter] and BUILT[S.letter][S.level]
    if L and L[m] then S.mode = m; break end
  end
  start() end) end)
pcall(function() v:addShortcut("Space", function() start() end) end)
pcall(function() v:setHelpText(table.concat({
  "THE LINKAGES THAT WRITE, BUILT",
  "Turns (the start): the linkages take turns, one on the board at a time, every pen straight;",
  "each draws its stroke, is taken away, and the next is built. Its ink stays on the paper.",
  "Each crank turns only as far as its pen needs, start to end of its stroke, not out and back;",
  "a part an earlier linkage drew is left out. Posts stand on the floor where they can.",
  "Every link a bar in its own layer; crank shafts from under the table; posts; pins; pens as",
  "brackets on their links (bent: an arm of the link, a drop, a foot under the links, a tip;",
  "straight where nothing is in the way). Grey overhead: the frame some posts hang from. Gold: the cranks. Black: what each pen draws, over",
  "its stroke (grey). Red: a collision, where it happened; the console names each.",
  "THE TWO LEVELS: the same letter, two sets of design decisions.",
  "1, FEWEST LINKAGES: as few linkages as can be, and the variety of classic linkages, each in its natural",
  "motion: Watt's linkage draws the straight lines (its motor turns less than half a turn), curves may be loose.",
  "2, MOST EXACT: the least error. Hoecken's slider draws the straight lines; every crank turns at least half a turn.",
  "Both: lines straight, joins seamless, symmetric parts copies of one linkage, each pen moving evenly.",
  "THE FAMILIES, by colour (the legend behind the board names the one drawing now): blue Hoecken's slider, green Watt's",
  "linkage, gold the arm (all crank), purple the four-bar, orange the six-bar, brown the ten-bar (the old exhibit's).",
  "Every crank gold; grey its post and collar.",
  "KEYS: A-Z a letter; 1 2 the level (BU_FILE=built-data.lua: 1 2 3 sloppy, ok, very good; Tab: turns, then all at once: straight pens, bent pens,",
  "bent pens and bent links); Space again. The speed slider (Parameters): physics steps a frame." }, "\n")) end)
if not nextAll() then start() end
common.setCamera(LEG and btVector3(0, 27, 35) or btVector3(0, 20, 27), LEG and btVector3(0, 5, -4) or btVector3(0, 3.5, 0))   -- (back a little, for the legend)
