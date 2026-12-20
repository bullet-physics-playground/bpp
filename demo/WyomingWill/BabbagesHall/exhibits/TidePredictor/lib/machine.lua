-- machine.lua: Kelvin's tide predictor for the physics, everything that
-- moves (tests/machine-test.lua, and the exhibit). FINDINGS.md says why.
--
--   local MC = dofile(DIR .. "lib/machine.lua")(v, DIR, opts)
--
-- The drive (as tests/drive-test.lua): a main shaft along the machine (x),
-- turned by the hand once in 12 hours (S2's speed), and at each of twelve
-- columns a pair of mitre gears turning the column's shaft (along z, toward
-- you); S2's crank is on it, the other nine go up their column through two
-- pairs of spur gears. The columns are laid out smallest first, M2 last,
-- nearest the pen. Each crank's pin, A cm from its axis (Boston's
-- amplitude at opts.scale cm a metre, set to the constituent's phase at the
-- start), runs in a slot across a yoke on a vertical slide, which carries
-- the pulley in front (the cord's plane, z = ZF): the pulley rises and falls
-- exactly as the sine (with opts.yoke false, the pulley turns on the pin
-- itself, as Kelvin's, and swings sideways too). The cord, frictionless,
-- is fixed at its left end, passes over each yoke's pulley and under a
-- fixed pulley between the columns, so every run between them is
-- vertical, then over a fixed guide and down to the pen, a weight on a
-- vertical slider. It is calculated, a tight string that does not stretch
-- (opts.cord "beads": a chain of beads on ball joints, kept in the
-- pulleys' plane, which stretches). A pulley rising d takes up 2d of cord:
-- the pen rises 2d. The pen is twice the sum
-- of the pulleys' heights, which is the tide.
--
-- opts: scale (cm a metre, 3.1), pen (kg, 0.03), bead (radius cm, 0.3),
-- x, y, z (where the main shaft's middle is: 0, 20, -8), phases
-- (each constituent's argument at the start, degrees, by name: V0 + u - kappa;
-- default -kappa, as if V0 + u were 0), date ({ year, month, day, hour UT }:
-- the phases and node factors for then, lib/astro.lua, and the season's
-- level of the sea, MC.datum, unless season is false), only (a list of
-- constituent names), look (function(kind, col, R) -> an object to draw that
-- part as, or nil: "main", "drive", "mid", "crank", "yoke" (col), "fixed"
-- (R); the physics keeps its own shapes),
-- drop (cm: the fixed pulleys this much lower, the runs this much longer),
-- pivoted (false: each pulley part of its crank, not turning on its pin),
-- plane (false: the beads free to leave the pulleys' plane), yoke (false:
-- each pulley on its crank pin, as Kelvin's, its runs leaning as it swings;
-- by default on a vertical slide moved by its crank pin in a slot, as the
-- later machines: exactly a sine, nothing leans), order ("far": the columns
-- as listed, M2 farthest from the pen), rope (the cord's kg, 0.02), cord
-- ("beads": a chain of beads on ball joints; by default the cord is
-- calculated, a tight string, MC.step(dt) each step before the world's).
local ident = btQuaternion(0, 0, 0, 1)
local function qa(ax, ay, az, deg) return btQuaternion(btVector3(ax, ay, az), math.rad(deg)) end

return function(v, DIR, opts)
  opts = opts or {}
  local MC = {}
  local SCALE = opts.scale or 3.1
  local PEN_M = opts.pen or 0.03
  local r = opts.bead or 0.3
  local GAP = 1.1                                    -- (beads' spacing over their diameter)
  local ROPE_M = opts.rope or 0.02

  local anchor = Cube(0.01, 0.01, 0.01, 0)
  anchor.collides = false
  v:add(anchor)
  MC.anchor = anchor
  local GR = dofile(DIR .. "lib/gears.lua")(v, anchor, { mitreHulls = dofile(DIR .. "parts/mitre-hulls.lua") })
  MC.GR = GR
  local C = dofile(DIR .. "lib/constituents.lua")
  if opts.only then
    local keep = {}
    for _, k in ipairs(C) do for _, n in ipairs(opts.only) do if k.name == n then keep[#keep + 1] = k end end end
    C = keep
  end
  -- (laid out smallest first: the largest, M2, nearest the pen, so the cord
  -- it takes up slides over the fewest pulleys to reach it; with M2 at the
  -- far end its pull stretched the cord there by a fifth. opts.order "far":
  -- as the list)
  if opts.order ~= "far" then
    local rev = {}
    for i = #C, 1, -1 do rev[#rev + 1] = C[i] end
    C = rev
  end
  MC.C = C

  -- the layout (cm): columns 8 apart; the main shaft's axis at (YM, ZM); the
  -- spur gears' layers L1, L2 in front of it; the cord's plane ZF in front of them
  local SP = 8
  local YM, ZM = opts.y or 20, opts.z or -8
  local X0 = (opts.x or 0) - SP * (#C - 1) / 2
  local APEX, W = GR.APEX, GR.W
  local L1 = APEX + 1.5
  local L2 = L1 + W + 0.1
  local ZF = 9.5                                      -- (from the shafts' origins, which are at ZM: in front of the column frames and cranks)
  local RU, RL, RG = 1.5, SP / 2 - 1.5, 1.5            -- crank pulleys, fixed pulleys below, the guide
  local PIN_R, PIN_DZ, SLOT_GAP = 0.35, -1.4, 0.02    -- (a yoke's pin, behind the cord's plane, and its play in the slot)
  local PH = math.rad(11.25)                          -- (the mitres meet half a tooth apart)
  local SENSE = -1                                    -- (every crank turns clockwise, seen from the front: measured)
  MC.SP, MC.YM, MC.ZM, MC.ZF = SP, YM, ZM, ZM + ZF
  MC.dims = { SP = SP, APEX = APEX, W = W, L1 = L1, L2 = L2, ZF = ZF, RU = RU, RL = RL, RG = RG,   -- (for the printed parts: lib/export.lua)
    PIN_R = PIN_R, PIN_DZ = PIN_DZ, SLOT_GAP = SLOT_GAP, M = GR.M, BL = opts.backlash or 0.02,
    -- the frame (nothing in the physics touches it; the exhibit draws it, the
    -- parts are made to it): the back plate's face, each column's rear and
    -- front straps, the crank's disc, the frames' bottom and top, the yokes'
    -- rails either side of the column (cm, z from the shafts' origins)
    ZBACK = -5, ZR0 = 3.6, ZR1 = 4.2, ZS0 = 5.8, ZS1 = 6.4, ZD0 = 6.6, ZD1 = 7.5,
    YB = 13, YT = 35.5, RAIL_DX = 1.9 }

  -- a pulley: a flat cylinder (32-sided hull) about the shaft's z, at (cx, cy) in its frame
  local function pulleyPiece(cx, cy, R, dz)
    local zc = ZF + (dz or 0)
    return function(c)
      local pts = {}
      for k = 0, 31 do
        local a = 2 * math.pi * k / 32
        for _, zz in ipairs({ zc - 0.6, zc + 0.6 }) do pts[#pts + 1] = btVector3(R * math.cos(a), R * math.sin(a), zz) end
      end
      local h = btConvexHullShape()
      for _, p in ipairs(pts) do h:addPoint(p, false) end
      h:recalcLocalAabb(); h:setMargin(0.005)
      c:addChildShape(btTransform(ident, btVector3(cx, cy, 0)), h)
      local m = 0.8e-3 * math.pi * R * R * 1.2
      return m, m * (cx * cx + cy * cy + zc * zc), m * (R * R / 2 + cx * cx + cy * cy), math.sqrt(cx * cx + cy * cy) + R
    end
  end

  -- the main shaft
  local mainPieces = {}
  for i = 1, #C do
    local x = X0 + (i - 1) * SP
    mainPieces[#mainPieces + 1] = function(c) return GR.mitre(c, ident, btVector3(0, 0, x - (opts.x or 0) - APEX)) end
  end
  -- (opts.look: what to draw a part as. bpp draws a body by the object it
  -- was added with, so a drawn mesh can't be a body's own: the body gets a
  -- speck of an object, and the mesh follows it, MC.follow() each frame)
  -- A look is an object, or a list of pieces { obj, pos (cm), q }, each
  -- placed in the body's own frame: drawn as many small meshes, the same
  -- shape (a gear of so many teeth, a mitre) made once by OpenSCAD and kept.
  MC.dims.NC, MC.dims.X0, MC.dims.MX = #C, X0, opts.x or 0
  local function look(kind, col, R) return opts.look and opts.look(kind, col, R, MC.dims) or nil end
  MC.followers = {}
  function MC.addFollower(obj, speck, pos, q)
    v:add(obj)
    MC.followers[#MC.followers + 1] = { obj = obj, speck = speck, pos = pos, q = q }
  end
  local function looked(kind, col)
    local m = look(kind, col)
    if not m then return nil end
    local speck = Cylinder(0.001, 0.001, 0)
    if m[1] then for _, pc in ipairs(m) do MC.addFollower(pc.obj, speck, pc.pos, pc.q) end
    else MC.addFollower(m, speck) end
    return speck
  end
  function MC.follow()
    for _, f in ipairs(MC.followers) do
      local b = f.speck.body
      if f.turn then                                                -- (where its body is, turned as another: a top pulley's mark, its crank's)
        f.obj.trans = btTransform(f.turn.body:getCenterOfMassTransform():getRotation() * f.q, b:getCenterOfMassPosition())
      elseif not f.pos and not f.q then f.obj.trans = b:getCenterOfMassTransform()
      else
        local T = b:getCenterOfMassTransform()
        local B, o = T:getBasis(), b:getCenterOfMassPosition()
        local p = f.pos or btVector3(0, 0, 0)
        local X, Y, Z = B:getColumn(0), B:getColumn(1), B:getColumn(2)
        f.obj.trans = btTransform(f.q and (T:getRotation() * f.q) or T:getRotation(),
          btVector3(o.x + X.x * p.x + Y.x * p.y + Z.x * p.z, o.y + X.y * p.x + Y.y * p.y + Z.y * p.z,
                    o.z + X.z * p.x + Y.z * p.y + Z.z * p.z))
      end
    end
    if MC.turnFixed then MC.turnFixed() end
  end
  MC.main = GR.shaft(btTransform(qa(0, 1, 0, 90), btVector3(opts.x or 0, YM, ZM)), mainPieces, looked("main"))

  -- the columns: each crank's pin set to its constituent's phase at the start
  local phases = opts.phases or {}
  local factors = {}
  if opts.date then                                                 -- (set to a date: each crank to V0 + u - kappa, its length f times)
    local d = opts.date
    MC.astro = dofile(DIR .. "lib/astro.lua")
    MC.args = MC.astro.args(d[1], d[2], d[3], d[4] or 0)
    for _, k in ipairs(C) do
      phases[k.name] = MC.args[k.name].vu - k.phase
      factors[k.name] = MC.args[k.name].f
    end
    -- the sea's seasonal level (SA and SSA, once and twice a year), held
    -- for the days drawn: the cord's fixed end set by it (opts.season
    -- false: not)
    if opts.season ~= false then
      for _, k in ipairs(MC.astro.SEASONAL) do
        MC.datum = (MC.datum or 0) + k.amp * math.cos(math.rad(MC.args[k.name].vu - k.phase))
      end
    end
  end
  MC.datum = MC.datum or 0
  MC.cols = {}
  for i, k in ipairs(C) do
    local x = X0 + (i - 1) * SP
    local col = { i = i, k = k, x = x, ratio = 1, A = k.amp * (factors[k.name] or 1) * SCALE }
    local psi0 = math.rad(phases[k.name] or -k.phase)              -- (the argument at the start)
    col.phi0 = math.pi / 2 + SENSE * psi0                          -- (the pin's angle: its height A cos(psi))
    local px, py = col.A * math.cos(col.phi0), col.A * math.sin(col.phi0)
    -- (Kelvin's pulley turns on its pin, so the crank can't drag the cord
    -- round with it: on the crank only the pin; the pulley its own body)
    -- (with a slotted yoke, as the later machines, the pin sits behind the
    -- cord's plane, in the yoke's slot; the pulley rides on the yoke)
    local pin
    if opts.yoke ~= false then pin = pulleyPiece(px, py, PIN_R, PIN_DZ)
    else pin = pulleyPiece(px, py, (opts.pivoted == false) and RU or 0.35) end
    local pieces = { function(c) return GR.mitre(c, qa(1, 0, 0, 180) * qa(0, 0, 1, math.deg(PH)), btVector3(0, 0, APEX)) end }
    if k.train then
      local a, b, cc, d = k.train[1], k.train[2], k.train[3], k.train[4]
      col.ratio = a / b * cc / d
      pieces[#pieces + 1] = function(c) return GR.spur(c, a, L1, math.pi / 2) end
      col.drive = GR.shaft(btTransform(ident, btVector3(x, YM, ZM)), pieces, looked("drive", col))
      local y1 = YM + GR.centres(a, b)
      col.y1 = y1
      col.mid = GR.shaft(btTransform(ident, btVector3(x, y1, ZM)), {
        function(c) return GR.spur(c, b, L1, 3 * math.pi / 2 + math.pi / b) end,
        function(c) return GR.spur(c, cc, L2, math.pi / 2) end }, looked("mid", col))
      col.y = y1 + GR.centres(cc, d)
      col.crank = GR.shaft(btTransform(ident, btVector3(x, col.y, ZM)), {
        function(c) return GR.spur(c, d, L2, 3 * math.pi / 2 + math.pi / d) end, pin }, looked("crank", col))
    else
      pieces[#pieces + 1] = pin
      col.drive = GR.shaft(btTransform(ident, btVector3(x, YM, ZM)), pieces, looked("crank", col))
      col.crank = col.drive
      col.y = YM
    end
    -- (where the pulley's centre is now: the pin, A from the axis, carried round)
    function col.pin()
      local b = col.crank.body
      local o = b:getCenterOfMassPosition()
      local B = b:getCenterOfMassTransform():getBasis()
      local X, Y = B:getColumn(0), B:getColumn(1)
      local ca, sa = col.A * math.cos(col.phi0), col.A * math.sin(col.phi0)
      return btVector3(o.x + ca * X.x + sa * Y.x, o.y + ca * X.y + sa * Y.y, MC.ZF)
    end
    col.pin0 = col.pin()
    col.centre = col.pin
    if opts.yoke ~= false then
      -- the yoke: the pulley (not turning: the cord slides on it, frictionless)
      -- on a vertical slide, and behind it a slot across, two bars the pin
      -- runs between (by contact, as the gears' teeth)
      local c = btCompoundShape(true)
      local hp = btConvexHullShape()
      for k = 0, 31 do
        local an = 2 * math.pi * k / 32
        for _, zz in ipairs({ -0.6, 0.6 }) do hp:addPoint(btVector3(RU * math.cos(an), RU * math.sin(an), zz), false) end
      end
      hp:recalcLocalAabb(); hp:setMargin(0.005)
      c:addChildShape(btTransform(ident, btVector3(0, 0, 0)), hp)
      local half = col.A + 1
      local yb = PIN_R + SLOT_GAP / 2 + 0.25
      for _, sy in ipairs({ -1, 1 }) do
        local bar = btBoxShape(btVector3(half, 0.25, 0.5))
        bar:setMargin(0.005)
        c:addChildShape(btTransform(ident, btVector3(0, sy * yb, PIN_DZ)), bar)
      end
      local m = 0.02
      local o = btVector3(x, col.pin0.y, MC.ZF)
      local tr = btTransform(ident, o)
      local rb = btRigidBody(m, btDefaultMotionState(tr), c, btVector3(m * half * half / 3, m * half * half / 3, m * half * half / 3))
      local yk = looked("yoke", col) or Cylinder(RU, 1.2, 0)
      yk.col = "#b08d57"
      yk.body = rb
      v:add(yk)
      yk.trans = tr
      rb:setCenterOfMassTransform(tr)
      pcall(function() rb:setFriction(0); rb:setActivationState(4); rb:setRestitution(0) end)
      local QV = qa(0, 0, 1, 90)
      local sl = btSliderConstraint(anchor.body, rb, btTransform(QV, o), btTransform(QV, btVector3(0, 0, 0)), true)
      sl:setLowerLinLimit(-100); sl:setUpperLinLimit(100); sl:setLowerAngLimit(0); sl:setUpperAngLimit(0)
      v:addConstraint(sl)
      col.yoke = yk
      -- (on the pulley's face, a line that turns as its crank does, toward
      -- the pin: the crank itself is hidden behind the yoke. The pulley
      -- doesn't turn, the cord sliding on it, so the line is only paint
      -- that shows the crank's angle, its phase, where it can be seen)
      local mk = look("yokeMark", col)
      if mk then for _, pc in ipairs(mk) do
        v:add(pc.obj)
        MC.followers[#MC.followers + 1] = { obj = pc.obj, speck = yk, q = pc.q, turn = col.crank }
      end end
      function col.centre() local p = rb:getCenterOfMassPosition(); return btVector3(p.x, p.y, p.z) end   -- (a copy: bpp hands back the body's own)
      col.pin0 = col.centre()
    elseif opts.pivoted ~= false then
      local pu = Cylinder(RU, 1.2, 0.8e-3 * math.pi * RU * RU * 1.2)
      pu.pos = col.pin0
      pu.col = "#b08d57"
      v:add(pu)
      pcall(function() pu.body:setFriction(0); pu.body:setActivationState(4); pu.body:setDamping(0, 0.05) end)
      local cb = col.crank.body
      local o = cb:getCenterOfMassPosition()
      v:addConstraint(btHingeConstraint(cb, pu.body, btTransform(ident, btVector3(px, py, col.pin0.z - o.z)),
        btTransform(ident, btVector3(0, 0, 0))))
      col.pulley = pu
    end
    MC.cols[i] = col
  end

  -- the fixed pulleys, one below each gap and one after the last column, each
  -- below its neighbours' lowest reach; then the guide, up beside the last
  local function fixed(x, y, R)
    local p = look("fixed", nil, R) or Cylinder(R, 1.2, 0)
    local more = {}
    if p[1] then for k = 2, #p do more[#more + 1] = p[k].obj end; p = p[1].obj end
    p.pos = btVector3(x, y, MC.ZF)
    if not p.looked then p.col = "#8a8a8a" end
    v:add(p)
    pcall(function() p.body:setFriction(0) end)
    if p.looked then                                                -- (a drawn mesh's pos can't be read back: keep it)
      p.trans = btTransform(ident, btVector3(x, y, MC.ZF))
      local objs = { p }
      for _, o in ipairs(more) do v:add(o); o.trans = p.trans; objs[#objs + 1] = o end
      return { pos = btVector3(x, y, MC.ZF), obj = p, objs = objs }
    end
    return p
  end
  local function low(col) return col.y - col.A - RU end           -- (its pulley's lowest reach)
  MC.lower = {}
  for i = 1, #C do
    local a, b = MC.cols[i], MC.cols[i + 1]
    local y = math.min(low(a), b and low(b) or low(a)) - 0.6 - 2 * r - RL - (opts.drop or 0)
    MC.lower[i] = fixed(a.x + SP / 2, y, RL)
  end
  local last = MC.cols[#C]
  local topY = -1e9
  for _, col in ipairs(MC.cols) do topY = math.max(topY, col.y + col.A + RU) end
  MC.guide = fixed(last.x + SP / 2 + RL + RG, topY + 2, RG)

  -- the cord's path: up from its fixed end to the first crank pulley's left
  -- side, over it, down to the next fixed pulley's left side, under it ...
  local RRu, RRl, RRg = RU + r, RL + r, RG + r
  local path = {}
  local function add(p) path[#path + 1] = p end
  local function arc(c, R, a0, a1)
    local n = math.max(8, math.floor(math.abs(a1 - a0) * R / (r * 0.5)))
    for k = 0, n do local a = a0 + (a1 - a0) * k / n; add(btVector3(c.x + R * math.cos(a), c.y + R * math.sin(a), MC.ZF)) end
  end
  local first = MC.cols[1]
  local fixY = MC.lower[1].pos.y
  add(btVector3(first.pin0.x - RRu, fixY, MC.ZF))
  for i, col in ipairs(MC.cols) do
    arc(col.pin0, RRu, math.pi, 0)
    arc(MC.lower[i].pos, RRl, math.pi, 2 * math.pi)
  end
  arc(MC.guide.pos, RRg, math.pi, 0)
  local penX = MC.guide.pos.x + RRg
  add(btVector3(penX, fixY, MC.ZF))
  local STRING = opts.cord ~= "beads"
  local QV = qa(0, 0, 1, 90)                                       -- (a slider's frame: its x up)
  local pen = Cube(1, 1, 1, PEN_M)
  pen.col = "#333"
  local nb, pts = 0, {}
  if not STRING then
    local seg = 2 * r * GAP
    local acc = 0
    pts = { path[1] }
    for i = 2, #path do
      local a, b = path[i - 1], path[i]
      local d = (b - a):length()
      while acc + d >= seg do
        local t = (seg - acc) / d
        a = a + (b - a) * t; d = (b - a):length(); acc = 0
        pts[#pts + 1] = a
      end
      acc = acc + d
    end
    MC.beads = {}
    nb = #pts
    for i = 1, nb do
      local s = Sphere(r, (i == 1) and 0 or ROPE_M / nb)          -- (the first, fixed: the cord's end)
      s.pos = pts[i]
      s.col = "#e8e2d0"
      v:add(s)
      pcall(function() s.body:setFriction(0); s.body:setActivationState(4) end)
      if opts.plane ~= false then                                     -- (kept in the pulleys' plane: it can't walk off their faces)
        pcall(function() s.body:setLinearFactor(btVector3(1, 1, 0)); s.body:setAngularFactor(btVector3(0, 0, 1)) end)
      end
      MC.beads[i] = s
    end
    for i = 2, nb do
      local p, q = MC.beads[i - 1].pos, MC.beads[i].pos
      local mid = (p + q) * 0.5
      v:addConstraint(btPoint2PointConstraint(MC.beads[i - 1].body, MC.beads[i].body, mid - p, mid - q))
    end
    -- the pen: a weight on a vertical slider, hung from the cord's last bead
    pen.pos = pts[nb] + btVector3(0, -0.5 - r, 0)
  else
    pen.pos = btVector3(penX, fixY - 0.5, MC.ZF)
  end
  v:add(pen)
  pcall(function() pen.body:setActivationState(4); pen.body:setFriction(0) end)
  if not STRING then
    v:addConstraint(btPoint2PointConstraint(MC.beads[nb].body, pen.body, btVector3(0, -r, 0), btVector3(0, 0.5, 0)))
  end
  local pc = btSliderConstraint(anchor.body, pen.body, btTransform(QV, pen.pos), btTransform(QV, btVector3(0, 0, 0)), true)
  pc:setLowerLinLimit(-100); pc:setUpperLinLimit(100)
  pc:setLowerAngLimit(0); pc:setUpperAngLimit(0)
  v:addConstraint(pc)
  MC.pen = pen
  MC.nb = nb
  MC.r = r
  local L0 = 0
  for i = 2, nb do L0 = L0 + (MC.beads[i].pos - MC.beads[i - 1].pos):length() end
  MC.cordLength = L0

  -- what the pen should show: twice the sum of the pulleys' heights (as they
  -- are), and the tide (as the gears and phases should make it), both from the start
  function MC.sumPulleys()
    local s = 0
    for _, col in ipairs(MC.cols) do s = s + (col.centre().y - col.pin0.y) end
    return 2 * s
  end
  -- the cord's exact length, as a string pulled tight round the pulleys where
  -- they are now, from its fixed end to the guide's right side (so its change
  -- is the pen's rise, leaning runs and all). Each circle has a signed radius:
  -- + where the cord goes over (clockwise), - where it goes under.
  function MC.cordGeom(out, at)                                   -- (out: a table to fill with the string's points, to draw it;
                                                                  -- at: with how far along the cord it leaves each circle)
    local circ = { { x = first.pin0.x - RRu, y = fixY, r = 0 } }
    for i, col in ipairs(MC.cols) do
      local p = col.centre()
      circ[#circ + 1] = { x = p.x, y = p.y, r = RRu }
      local q = MC.lower[i].pos
      circ[#circ + 1] = { x = q.x, y = q.y, r = -RRl }
    end
    local g = MC.guide.pos
    circ[#circ + 1] = { x = g.x, y = g.y, r = RRg }
    local len, inA = 0, nil
    for i = 1, #circ - 1 do
      local A, B = circ[i], circ[i + 1]
      local before = len
      local dx, dy = B.x - A.x, B.y - A.y
      local L = math.sqrt(dx * dx + dy * dy)
      local phi = math.atan2(dy, dx) - math.asin((A.r - B.r) / L)
      len = len + math.sqrt(L * L - (A.r - B.r) ^ 2)
      local na = phi + math.pi / 2                                  -- (the left normal's angle)
      if inA and A.r ~= 0 then                                      -- (the wrap on A, from where the cord came on)
        local outA = (A.r > 0) and na or na + math.pi
        local da = (A.r > 0) and (inA - outA) or (outA - inA)
        da = da % (2 * math.pi)
        len = len + math.abs(A.r) * da
        if at then at[i] = before + math.abs(A.r) * da end
        if out then
          local sg = (A.r > 0) and -1 or 1
          local n = math.max(2, math.ceil(da / 0.2))
          for k = 0, n do
            local an = inA + sg * da * k / n
            out[#out + 1] = btVector3(A.x + math.abs(A.r) * math.cos(an), A.y + math.abs(A.r) * math.sin(an), MC.ZF)
          end
        end
      elseif out then out[#out + 1] = btVector3(A.x, A.y, MC.ZF) end
      inA = (B.r >= 0) and na or na + math.pi                       -- (where it comes on B, as an angle about B)
    end
    local outG = 0                                                  -- (it leaves the guide at its right side)
    local dg = (inA - outG) % (2 * math.pi)
    len = len + RRg * dg
    if at then at[#circ] = len end
    if out then
      local n = math.max(2, math.ceil(dg / 0.2))
      for k = 0, n do
        local an = inA - dg * k / n
        out[#out + 1] = btVector3(g.x + RRg * math.cos(an), g.y + RRg * math.sin(an), MC.ZF)
      end
    end
    return len
  end
  -- the fixed pulleys and the guide turned by the cord running over them,
  -- as a real one would be (here it slides, frictionless): each turns by
  -- the cord that has passed it, how far along the cord it leaves it now
  -- against at the start, over its radius (+ over, anticlockwise as the
  -- cord goes back; - under). Only its look, with the line on its face
  local at0
  function MC.turnFixed()
    local at = {}
    MC.cordGeom(nil, at)
    if not at0 then at0 = at end
    local function turn(f, k, r)
      if not (f and f.objs and at[k] and at0[k]) then return end
      local T = btTransform(qa(0, 0, 1, math.deg((at[k] - at0[k]) / r)), f.pos)
      for _, o in ipairs(f.objs) do o.trans = T end
    end
    for i = 1, #MC.cols do turn(MC.lower[i], 2 * i + 1, -RRl) end
    turn(MC.guide, 2 * #MC.cols + 2, RRg)
  end
  -- the calculated cord (the default): a tight, unstretching string
  -- round the pulleys where they are. Each step, before the world steps:
  -- the pen's slider drives it to where that string's end hangs (its length
  -- fixed at the start), and the string's pull, the pen's weight either side
  -- of each pulley, bears down on the pulleys. The string's points, for
  -- drawing it: MC.stringPoints(), from its fixed end to the pen.
  if STRING then
    local g0 = MC.guide.pos
    -- (to the guide, then straight down to the pen's top; less the season's
    -- rise of the pen: the fixed end screwed up or down for it)
    local total = MC.cordGeom() + (g0.y - pen.pos.y - 0.5) - 2 * SCALE * MC.datum
    MC.cordLength = total
    pc:setPoweredLinMotor(true)
    pc:setMaxLinMotorForce(1e7)
    local G = 981
    function MC.stringPoints()
      local out = {}
      MC.cordGeom(out)
      local p = pen.body:getCenterOfMassPosition()
      out[#out + 1] = btVector3(p.x, p.y + 0.5, MC.ZF)
      return out
    end
    function MC.penTarget() return g0.y - (total - MC.cordGeom()) - 0.5 end
    function MC.step(dt)
      local y = pen.body:getCenterOfMassPosition().y
      local vt = (MC.penTarget() - y) / dt * 0.5                   -- (half the way each step: stiff, not jumping)
      pc:setTargetLinMotorVelocity(vt)
      local T = PEN_M * G                                           -- (the string's pull: the pen's weight)
      for _, col in ipairs(MC.cols) do
        local b = (col.yoke and col.yoke.body) or (col.pulley and col.pulley.body)
        if b then b:applyCentralForce(btVector3(0, -2 * T, 0)) end
      end
    end
  end
  -- where the pen is at mean sea level: every pulley at its crank's height
  local pz = 0
  for _, col in ipairs(MC.cols) do pz = pz + (col.pin0.y - col.y) end
  MC.penZero = pen.body:getCenterOfMassPosition().y - 2 * pz
  if STRING then MC.penZero = MC.penTarget() - 2 * pz - 2 * SCALE * MC.datum end   -- (mean sea level, the season's level apart)
  function MC.level()                                               -- (the sea the pen shows, metres from mean sea level)
    return (pen.body:getCenterOfMassPosition().y - MC.penZero) / (2 * SCALE)
  end
  function MC.sea(h)                                                -- (the sea by the sum, metres, at hour h: as set)
    local z = MC.datum
    for _, col in ipairs(MC.cols) do
      local psi0 = math.rad(phases[col.k.name] or -col.k.phase)
      z = z + col.A / SCALE * math.cos(psi0 + math.rad(col.k.speed) * h)
    end
    return z
  end

  -- the paper (MC.paper(o) once, MC.paperFrame() each frame): a strip
  -- behind the pen, to its right, moved by the main shaft o.cmPerHour (1)
  -- cm a tide hour, rightwards; the pen marks it with a dot every 0.15 cm
  -- of line. Kelvin's ran its paper round a drum turned by the same shaft.
  function MC.paper(o)
    o = o or {}
    local P = { k = o.cmPerHour or 1, w = o.width or 60, dots = {} }
    local p0 = pen.body:getCenterOfMassPosition()
    P.x0, P.z = p0.x, MC.ZF - 1.2
    local hgt = 2 * SCALE * 2.2 * 2                                 -- (room for 2.2 m either way)
    P.h, P.y0 = hgt, MC.penZero - hgt / 2
    -- the drive (the printed parts are made to it: lib/export.lua): at the
    -- strip's right end a drum on an upright shaft draws it along, the paper
    -- round its front; the main shaft, carried on to there, turns it by a
    -- pair of crossed helical gears, 2 to 1 (the drum half a turn to the
    -- main shaft's one, 12 tide hours), so the drum is as big round as the
    -- paper 24 hours goes: its radius P.k * 24 / (2 pi). Its axis stands
    -- behind the paper by that, at x = the strip's right end
    P.kd = 0.5
    P.rd = P.k * 12 / (2 * math.pi * P.kd)
    P.xd, P.zd = P.x0 + P.w, P.z - P.rd
    local sheet = Cube(P.w + 1, hgt, 0.05, 0)
    sheet.collides = false
    sheet.col = "#f4f0e4"
    v:add(sheet)
    sheet.pos = btVector3(P.x0 + (P.w - 1) / 2, MC.penZero, P.z - 0.05)
    P.sheet = sheet
    MC.P = P
    return P
  end
  function MC.paperFrame()
    local P = MC.P
    local h = MC.hours()
    local p = pen.body:getCenterOfMassPosition()
    local last = P.dots[#P.dots]
    local dx = last and (h - last.h) * P.k or 1
    if not last or dx * dx + (p.y - last.y) ^ 2 > 0.0225 then
      local c = Cube(0.12, 0.12, 0.02, 0)
      c.collides = false
      c.col = "#1a1a1a"
      v:add(c)
      P.dots[#P.dots + 1] = { obj = c, h = h, y = p.y }
    end
    local keep = {}
    for _, d in ipairs(P.dots) do
      local x = P.x0 + (h - d.h) * P.k
      if x > P.x0 + P.w then v:remove(d.obj)
      else
        d.obj.trans = btTransform(ident, btVector3(x, d.y, P.z))
        keep[#keep + 1] = d
      end
    end
    P.dots = keep
  end
  function MC.hours() return MC.main.turns() * 12 * MC.mainSense end    -- (the main shaft's turns, in tide hours)
  MC.mainSense = 1
  function MC.tide(h)                                              -- (the cm the pen should have risen, at hour h)
    local s = 0
    for _, col in ipairs(MC.cols) do
      local psi0 = math.rad(phases[col.k.name] or -col.k.phase)
      local w = math.rad(col.k.speed)
      s = s + col.A * (math.cos(psi0 + w * h) - math.cos(psi0))
    end
    return 2 * s
  end
  return MC
end
