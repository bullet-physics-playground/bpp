-- machine.lua: the Differential Analyser for the physics, everything that
-- moves (tests/machine-test.lua). FINDINGS.md says why it is so.
--
--   local DA = dofile(DIR .. "lib/machine.lua")(v, DIR, opts)
--   each step, before the world's: DA.step(dt); each frame: DA.follow()
--
-- It solves y'' = -y. Two of Thomson's integrators (exhibits/BallDisk), side
-- by side, the same way round: a disc, a ball on it at y (or y') from its
-- centre toward you, a cylinder on the ball, lying front to back. Behind
-- each cylinder, on its axis, its torque amplifier (lib/capstan.lua), whose
-- output shaft runs on to the back. Each integrator's lead screw lies at its
-- RIGHT, front to back, and moves its ball's carriage. Two cross shafts
-- join them through mitre gears, meshing teeth:
--
--     A (the back one)     amplifier 1 -> screw 2     crossed: the other way round
--     B (in front of it)   amplifier 2 -> screw 1
--
-- With both screws at the right, B's ends lie between A's, so nothing
-- crosses (with the two mirror images, the shafts would run through each
-- other). A main shaft under the discs turns both: its turning is x.
--
-- The pen is where two bars cross, on a board at the back: the upright bar
-- is moved along by a screw thread on A (y'), the level one up and down by an
-- upright screw turned by B (y). It draws y against y': a circle, if the
-- machine is right.
--
-- opts: p0 (the first ball's start, cm, 4),
-- disc (the discs' turns a second, 0.25), drum (the drums', 2), turns (of
-- band, 1), mu (the bands', 0.25), rub (a carriage's rubbing, N, 0.2),
-- bed (the gear bed: below), penrub (a pen bar's, N, 0.05), play (cm, 0.02), frontlash (cm: each ball led
-- ahead by it; nil: no such units), face (a function
-- giving an object to draw a disc by, flat side along its z), x, y, z (where the discs' tops' middle is)
local ident = btQuaternion(0, 0, 0, 1)
local function V(x, y, z) return btVector3(x, y, z) end
local function qa(ax, ay, az, deg) return btQuaternion(V(ax, ay, az), math.rad(deg)) end

return function(v, DIR, opts)
  opts = opts or {}
  local DA = {}
  local OX, OY, OZ = opts.x or 0, opts.y or 0, opts.z or 0
  local function P(x, y, z) return V(OX + x, OY + y, OZ + z) end
  local CAP = dofile(DIR .. "lib/capstan.lua")
  local anchor = Cube(0.01, 0.01, 0.01, 0); anchor.collides = false; v:add(anchor)
  local GR = dofile(DIR .. "lib/gears.lua")(v, anchor, { mitreHulls = dofile(DIR .. "parts/mitre-hulls.lua") })
  local APEX = GR.APEX

  -- the layout (cm, from the middle of the discs' tops)
  local L = {
    XI = { -13, 13 }, XS = { -3, 23 },             -- the integrators' axes, their screws
    RB = 1.27, AC = 1.0, RD = 8.0, TD = 1.0,       -- the ball, the cylinder, the disc (as BallDisk's)
    ZAMP = -14, ZOUT = -18,                        -- the amplifiers' middles, their output shafts' origins
    ZB = -23, ZA = -31,                            -- the cross shafts
    YM = -8,                                       -- the main shaft, under the discs
    XV = 6.5, XP = -2, YP = 17.5, ZP = -35,          -- the upright screw; the paper's middle, the board
    LEAD = 1.0, PLEAD = 1.5,                       -- the screws', cm a turn: carriages, pen
  }
  L.YC = 2 * L.RB + L.AC                           -- the cylinders' axes, and every shaft's behind them
  L.RCROWN, L.ZDIFF = 2.4, -21.3                   -- (the differential, if any: its ring gear's radius, its middle)
  DA.L, DA.GR = L, GR
  local C, CP = L.LEAD / (2 * math.pi), L.PLEAD / (2 * math.pi)
  -- the gear bed: how the shafts are joined, so which equation is solved
  -- (Bush's machine was set up by hand like this for each problem). Each
  -- integrator's amplifier drives cross shaft A or B; each lead screw is
  -- turned by A or B, or held (its ball then stays put: a constant); sign -1
  -- turns it the other way round. The pen moves across with A, up with B.
  --   out    { "A", "B" }: where each amplifier's output goes
  --   screw  { { "B", 1 }, { "A", -1 } }: what turns each screw, and which way
  --   start  { 4, 0 }: the balls' places at the start, cm from the discs' middles
  --   lead   { 1, 1 }: the screws', cm a turn
  --   pen    { 0, 4 }: where the pen starts, across and up, in the carriages' cm
  --   across, up: 1 or -1, which way the pen's threads run
  --   plead  { 1.5, 1.5 }: the pen's threads, across and up, cm a turn
  --   damp   R: amplifier 1's output in two halves, a differential between
  --          them on its line. The back half (DA.aout) meshes A; shaft B runs
  --          on to a pinion that turns the differential's ring gear, R times
  --          its size. The back half turns as the front the other way, less
  --          2 / R of B: so A carries y' + k y, not y'... and the pen, on A,
  --          still draws y'. y'' = -y - k y', k = 2 / R
  -- The default solves y'' = -y.
  local BED = opts.bed or {}
  BED.out = BED.out or { "A", "B" }
  BED.screw = BED.screw or { { "B", 1 }, { "A", -1 } }
  BED.lead = BED.lead or { L.LEAD, L.LEAD }
  local START = BED.start or { opts.p0 or 4, 0 }
  DA.P0, DA.START, DA.BED = START[1], START, BED
  local PEN0 = BED.pen or { 0, START[1] }
  local CS2 = { BED.lead[1] / (2 * math.pi), BED.lead[2] / (2 * math.pi) }

  -- ---- what is drawn: an object following a body, at pos and turned by q in
  -- the body's own frame (bpp draws a body by the object it was added with,
  -- along that object's own axes; so each body here has only a speck, and
  -- its pictures follow it: DA.follow() each frame)
  DA.drawn = {}
  function DA.draw(obj, body, pos, q, col)
    obj.collides = false; if col then obj.col = col end
    v:add(obj)
    DA.drawn[#DA.drawn + 1] = { obj = obj, b = body, pos = pos or V(0, 0, 0), q = q }
    return obj
  end
  function DA.follow()
    for _, f in ipairs(DA.drawn) do
      local T = f.b:getCenterOfMassTransform()
      local B, q, p = T:getBasis(), T:getRotation(), f.pos
      local X, Y, Z = B:getColumn(0), B:getColumn(1), B:getColumn(2)
      f.obj.trans = btTransform(f.q and q * f.q or q, f.b:getCenterOfMassPosition() + X * p.x + Y * p.y + Z * p.z)
    end
  end
  local function speck() return Cylinder(0.001, 0.001, 0) end

  -- ---- shafts and mitres: a shaft's own z its axis; side +1 or -1, which
  -- way its gear faces along it; half: turned half a tooth, to mesh
  local PH = 11.25
  -- (each gear backed off its exact place by PLAY: at 0 the teeth meet with no play
  -- and the train jams under a light torque, 0.2 N cm; FINDINGS)
  local PLAY = opts.play or 0.02
  local function rod(len, zc) return function() local m = 2.2e-3 * len; return m, m * (len * len / 12 + zc * zc), m * 0.045, 0.3 end end
  DA.mitres = {}                                      -- (every gear: its body, its place and turn in it: to draw it)
  local function mitre(at, side, half)
    local q, o = (side > 0 and ident or qa(1, 0, 0, 180)) * qa(0, 0, 1, half and PH or 0), V(0, 0, at - side * (APEX + PLAY))
    return { q = q, pos = o, add = function(c) return GR.mitre(c, q, o) end }
  end
  local function shaft(q, at, axis, len, zc, pieces)
    local fs = { }
    for i, m in ipairs(pieces) do fs[i] = m.add end
    fs[#fs + 1] = rod(len, zc)
    local s = GR.shaft(btTransform(q, at), fs, speck())
    s.at, s.axis = at, axis
    for _, m in ipairs(pieces) do if m.q then DA.mitres[#DA.mitres + 1] = { body = s.body, pos = m.pos, q = m.q } end end
    s.rod = DA.draw(Cylinder(0.3, len, 0), s.body, V(0, 0, zc), nil, "#9a9da3")
    function s.read() s.track(); return -2 * math.pi * s.turns() end     -- (a hinge's angle is clockwise-positive)
    function s.speed() local w = s.body:getAngularVelocity(); return w.x * axis.x + w.y * axis.y + w.z * axis.z end
    function s.torque(tq) s.body:applyTorque(axis * tq) end
    return s
  end
  local X, Y, Z = V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)
  local QX, QY = qa(0, 1, 0, 90), qa(1, 0, 0, -90)     -- (a shaft along x; an upright one)
  -- A mitre at side s on a cross shaft turns a shaft coming from the front s
  -- times as fast (FINDINGS, "The whole machine"). So each cross shaft's gear
  -- for an amplifier faces -x, and a screw's faces -x to turn as it does
  -- (sign 1), +x to turn the other way (-1). Each cross shaft is as long as its
  -- gears (and A's pen thread) need, so that the other drives clear it.
  local CZ = { A = L.ZA, B = L.ZB }
  local gearsOn, xs = { A = {}, B = {} }, { A = { L.XP - 8, L.XP + 8 }, B = { L.XV } }
  for i = 1, 2 do
    local c = BED.out[i]; gearsOn[c][#gearsOn[c] + 1] = { L.XI[i], -1 }; xs[c][#xs[c] + 1] = L.XI[i]
    local w = BED.screw[i]
    if w then gearsOn[w[1]][#gearsOn[w[1]] + 1] = { L.XS[i], w[2] > 0 and -1 or 1 }; xs[w[1]][#xs[w[1]] + 1] = L.XS[i] end
  end
  gearsOn.B[#gearsOn.B + 1] = { L.XV, 1 }
  for _, c in ipairs({ "A", "B" }) do
    local lo, hi = math.huge, -math.huge
    for _, x in ipairs(xs[c]) do lo = math.min(lo, x - 4.3); hi = math.max(hi, x + 4.3) end
    local mid, pieces = (lo + hi) / 2, {}
    for _, g in ipairs(gearsOn[c]) do pieces[#pieces + 1] = mitre(g[1] - mid, g[2]) end
    if c == "B" and BED.damp then                    -- (on to the pinion, which is only drawn)
      lo = L.XI[1] + L.RCROWN - 0.4; mid = (lo + hi) / 2; pieces = {}
      for _, g in ipairs(gearsOn[c]) do pieces[#pieces + 1] = mitre(g[1] - mid, g[2]) end
    end
    DA[c] = shaft(QX, P(mid, L.YC, CZ[c]), X, hi - lo, 0, pieces)
    DA[c].lo, DA[c].hi = lo, hi
  end
  DA.out, DA.screw = {}, {}
  for i = 1, 2 do
    local zc = CZ[BED.out[i]]
    local l = L.ZOUT - zc
    if not (i == 1 and BED.damp) then DA.out[i] = shaft(ident, P(L.XI[i], L.YC, L.ZOUT), Z, l - 2, -l / 2 + 1, { mitre(zc - L.ZOUT, -1, true) }) end
    if i == 1 and BED.damp then                      -- (in two halves, the differential at L.ZDIFF between)
      local f1 = L.ZDIFF + 0.9
      DA.out[i] = shaft(ident, P(L.XI[i], L.YC, L.ZOUT), Z, L.ZOUT - f1, (f1 - L.ZOUT) / 2,
        { { add = function() return 0.03, 0.05, 0.25, 0.3 end } })      -- (its side gear, and half the cage)
      local z1, z0 = L.ZDIFF - 0.9, zc - 2
      DA.aout = shaft(ident, P(L.XI[i], L.YC, (z1 + z0) / 2), Z, z1 - z0, 0, { mitre(zc - (z1 + z0) / 2, -1, true),
        { add = function() return 0.03, 0.05, 0.25, 0.3 end } })   -- (its side gear and half the cage: without them the
                                                                    -- stiff differential rings it apart when the teeth part)
    end
    local w = BED.screw[i]
    if w then
      local zs = CZ[w[1]]
      local mid = (zs + 8) / 2
      DA.screw[i] = shaft(ident, P(L.XS[i], L.YC, mid), Z, 8 - zs - 2, 1, { mitre(zs - mid, -1, true) })
    else                                               -- (a held screw: short, and locked)
      DA.screw[i] = shaft(ident, P(L.XS[i], L.YC, -4), Z, 22, 0, {})
      DA.screw[i].hinge:setLimit(0, 0, 0.9, 0.3, 1)
      DA.screw[i].held = true
    end
  end
  DA.up = shaft(QY, P(L.XV, L.YC + 12, L.ZB), Y, 22, 1, { mitre(-12, -1, true) })
  DA.main = shaft(QX, P(0, L.YM, 0), X, 40, 0, { mitre(L.XI[1], 1), mitre(L.XI[2], 1) })

  -- ---- the integrators (as exhibits/BallDisk's, the radius front to back)
  local function hold(b, p, lin, ang, q, a, pa)        -- (a joint: lin and ang 1 where free)
    q = q or ident
    local j = btGeneric6DofSpring2Constraint((a or anchor).body, b, btTransform(q, pa or p), btTransform(q, V(0, 0, 0)))
    j:setLinearLowerLimit(lin); j:setLinearUpperLimit(lin * -1)
    j:setAngularLowerLimit(ang); j:setAngularUpperLimit(ang * -1)
    v:addConstraint(j)
  end
  local function add(shape, m, I, p, mu, col, obj)
    local b = btRigidBody(m, btDefaultMotionState(btTransform(ident, p)), shape, I)
    obj.col = col; obj.body = b; obj.collides = mu ~= nil
    v:add(obj)
    b:setCenterOfMassTransform(btTransform(ident, p)); b:setActivationState(4); b:setFriction(mu or 0)
    return b
  end
  local function turning(b, axis)                      -- (a body's turning about y or z, followed)
    local acc, last = 0, 0
    return function()
      local q = b:getCenterOfMassTransform():getRotation()
      local a = 2 * math.atan2(q[axis](q), q:w()); local d = a - last
      acc = acc + math.atan2(math.sin(d), math.cos(d)); last = a
      return acc
    end
  end
  local QUP = qa(1, 0, 0, 90)
  DA.int = {}
  for i = 1, 2 do
    local g, x = {}, L.XI[i]
    local s = btCompoundShape(true)
    s:addChildShape(btTransform(QUP, V(0, 0, 0)), btCylinderShapeZ(V(L.RD, L.RD, L.TD / 2)))
    local mq, mo = qa(1, 0, 0, 90) * qa(0, 0, 1, PH), V(0, L.YM + APEX + PLAY + L.TD / 2, 0)
    GR.mitre(s, mq, mo)
    g.disc = add(s, 0.28, V(5, 7.5, 5), P(x, -L.TD / 2, 0), 1, "#d9cfb4", Cylinder(0.001, 0.001, 0))
    hold(g.disc, P(x, -L.TD / 2, 0), V(0, 0, 0), V(0, 0, 1), QUP)
    DA.mitres[#DA.mitres + 1] = { body = g.disc, pos = mo, q = mq }
    g.face = DA.draw(opts.face and opts.face() or Cylinder(L.RD, L.TD, 0), g.disc, nil, QUP, "#d9cfb4")        -- (laid flat: a Cylinder is drawn along its z)
    g.mark = DA.draw(Cube(L.RD - 0.4, 0.04, 0.5, 0), g.disc, V(L.RD / 2, L.TD / 2, 0), nil, "#7a3b2a")   -- (shows its turning)
    g.car = add(btBoxShape(V(0.5, 0.5, 0.5)), 0.04, V(0.05, 0.05, 0.05), P(x, L.RB, START[i]), nil, "#b5a07a", speck())
    g.car:setGravity(V(0, 0, 0))
    hold(g.car, P(x, L.RB, 0), V(0, 0, 1), V(0, 0, 0))
    local ib = 0.4 * 0.0666 * L.RB * L.RB
    g.ball = add(btSphereShape(L.RB), 0.0666, V(ib, ib, ib), P(x, L.RB, START[i]), 0.4, "#c8ccd0", (function() g.ballObj = Sphere(L.RB, 0); return g.ballObj end)())
    hold(g.ball, nil, V(0, 1, 0), V(1, 1, 1), nil, { body = g.car }, V(0, 0, 0))
    g.cyl = add(btCylinderShapeZ(V(L.AC, L.AC, 8)), 0.12, V(2.56, 2.56, 0.12), P(x, L.YC, 0), 1, "#a0692f", (function() g.cylObj = Cylinder(L.AC, 16, 0); return g.cylObj end)())
    hold(g.cyl, P(x, L.YC, 0), V(0, 1, 0), V(0, 0, 1))
    g.discA, g.cylA = turning(g.disc, "y"), turning(g.cyl, "z")
    g.amp = CAP.amplifier { anchor = anchor, x = OX + x, y = OY + L.YC, z = OZ + L.ZAMP, R = 1.5, r = 0.2, turns = opts.turns or 1, pitch = 0.5,
      mu = opts.mu or 0.25, mass = 0.0005 * (opts.turns or 1), w = (opts.drum or 2) * 2 * math.pi, Iin = 0.02, out = DA.out[i] }
    DA.int[i] = g
  end

  -- ---- the pen's bars: each a body on a slide, 30 g
  local rail = add(btBoxShape(V(0.3, 8, 0.3)), 0.03, V(1, 1, 1), P(L.XP + PEN0[1] * L.PLEAD / L.LEAD, L.YP, L.ZP), nil, "#7f8a94", speck())
  local bar = add(btBoxShape(V(8, 0.3, 0.3)), 0.03, V(1, 1, 1), P(L.XP, L.YP + PEN0[2] * L.PLEAD / L.LEAD, L.ZP + 0.5), nil, "#7f8a94", speck())
  for _, e in ipairs({ { rail, V(1, 0, 0), L.ZP }, { bar, V(0, 1, 0), L.ZP + 0.5 } }) do
    e[1]:setGravity(V(0, 0, 0)); hold(e[1], P(L.XP, L.YP, e[3]), e[2], V(0, 0, 0))
  end
  DA.rail, DA.bar = rail, bar
  DA.railObj = DA.draw(Cube(0.4, 16, 0.4, 0), rail, nil, nil, "#7f8a94")
  DA.barObj = DA.draw(Cube(16, 0.4, 0.4, 0), bar, nil, nil, "#7f8a94")
  -- (where the pen is, as y' and y in the carriages' centimetres)
  function DA.pen()
    local k = L.LEAD / L.PLEAD
    return (rail:getCenterOfMassPosition().x - OX - L.XP) * k, (bar:getCenterOfMassPosition().y - OY - L.YP) * k
  end
  function DA.ball(i) return DA.int[i].ball:getCenterOfMassPosition().z - OZ end

  -- ---- the frontlash units (opts.frontlash, cm: after Bush's, which made up
  -- the play in his gears). On each carriage, round its screw, an arm that
  -- the screw drags with it by light friction, between two stops on the
  -- carriage; three pairs of small gears, 8 to 1 down, turn the NUT by it, the
  -- other way. A nut turned against its screw is carried on: so whichever
  -- way the screw turns, the arm lies against that way's stop, and the ball
  -- is led ahead by the same small distance, DA.lead. The arm is a body,
  -- dragged and stopped; its gears to the nut are worked out, as the threads
  -- are. Geared down, it needs only an eighth of the nut's torque to hold it.
  local NF = 8                                        -- (the arm's turning to the nut's)
  local DRAG = opts.fdrag or 6                         -- (its friction on the screw: kg cm^2/s^2, 0.06 N cm)
  if opts.frontlash then
    DA.lead, DA.lash = opts.frontlash, {}
    for i = 1, 2 do
      local id = btCompoundShape(true); id:addChildShape(btTransform(ident, V(0, 0, 0)), btSphereShape(0.3))
      local at = P(L.XS[i], L.YC, 0)
      local b = btRigidBody(0.005, btDefaultMotionState(btTransform(ident, at)), id, V(0.003, 0.003, 0.003))
      local o = speck(); o.body = b; o.collides = false; v:add(o)
      b:setCenterOfMassTransform(btTransform(ident, at)); b:setActivationState(4); b:setGravity(V(0, 0, 0))
      hold(b, at, V(0, 0, 0), V(0, 0, 1))
      DA.lash[i] = { body = b, read = turning(b, "z"), a = 0 }
    end
  end
  function DA.stop() return DA.lead * NF / C end        -- (how far each stop is from the middle, radians of arm)
  -- its stops, each step: stiff springs, and its friction on the screw
  local function lashStep(u, s)
    u.a = u.read()
    local w = u.body:getAngularVelocity().z
    local f = DRAG * math.max(-1, math.min(1, (s.speed() - w) / 0.2))
    s.torque(-f)
    local S, over = DA.stop(), 0
    if u.a > S then over = u.a - S elseif u.a < -S then over = u.a + S end
    u.body:applyTorque(V(0, 0, f - (over ~= 0 and (3000 * over + 2 * w) or 0)))
  end

  -- ---- a step. The screw threads are worked out: a stiff spring between
  -- where the thread has the nut and where it is, its push given back to the
  -- shaft as a torque, and the slide's steady rubbing
  local KS, CS = 400, 2 * math.sqrt(400 * 0.02)        -- (the coupling, cylinder to amplifier)
  local KN, CN = opts.kn or 30000, math.sqrt(30000 * 0.04)
  local RUB, PRUB = (opts.rub or 0.2) * 100, (opts.penrub or 0.05) * 100
  local function rubbing(vel, f) return -f * math.max(-1, math.min(1, vel / 0.02)) end
  local function thread(s, c, at, pos, vel, body, dirv, rub)
    local f = KN * (at - pos) + CN * (c * s.speed() - vel)
    body:applyCentralForce(dirv * (f + rubbing(vel, rub)))
    s.torque(-c * f)
    return math.abs(c * f), f
  end
  -- (the motor: DA.run, on or off; DA.disc, turns a second; DA.dir, 1 forward
  -- or -1 back; easing over half a second. DA.target: an x to stop at, braking
  -- in time; reached, DA.run goes false)
  DA.run, DA.disc, DA.w, DA.dir = true, opts.disc or 0.25, 0, 1
  DA.t, DA.x, DA.max = 0, 0, { tin = { 0, 0 }, tout = { 0, 0, 0, 0 } }
  DA.path, DA.cyl, DA.discs = { 0, 0 }, { 0, 0 }, { 0, 0 }
  function DA.step(dt)
    local t = DA.t
    local want = (DA.run and t >= 0.3) and DA.dir * DA.disc * 2 * math.pi or 0
    local decel = DA.disc * 4 * math.pi
    if DA.target and DA.run then
      local left = (DA.target - DA.x) * DA.dir * L.AC / C          -- (the discs' turning still to go, radians)
      if left <= DA.w * DA.w / (2 * decel) + 0.002 then
        want = 0
        if math.abs(DA.w) < 1e-3 then DA.run = false end
      end
    end
    local ease = decel * dt
    DA.w = DA.w + math.max(-ease, math.min(ease, want - DA.w))
    DA.main.hinge:enableAngularMotor(true, -DA.w, 2000)
    for i, g in ipairs(DA.int) do
      local cyl, inp = g.cylA(), g.amp.inp
      local tq = KS * (cyl - inp.read()) + CS * (g.cyl:getAngularVelocity().z - inp.body:getAngularVelocity().z)
      inp.body:applyTorque(V(0, 0, tq)); g.cyl:applyTorque(V(0, 0, -tq))
      DA.max.tin[i] = math.max(DA.max.tin[i], math.abs(tq))
      g.amp.step(t)
      local d = g.discA()
      DA.path[i] = DA.path[i] - DA.ball(i) * (d - DA.discs[i]) / L.AC   -- (the integral along the ball's own path)
      DA.cyl[i], DA.discs[i] = cyl, d
    end
    DA.x = DA.discs[1] * C / L.AC                       -- (the equation's x: 2 pi a wave)
    DA.turn = { out = { DA.out[1].read(), DA.out[2].read() }, screw = { DA.screw[1].read(), DA.screw[2].read() },
                A = DA.A.read(), B = DA.B.read(), up = DA.up.read() }
    for i, g in ipairs(DA.int) do
      local u = DA.lash and DA.lash[i] and not DA.screw[i].held and DA.lash[i]
      local k, f = 0, 0
      if u then lashStep(u, DA.screw[i]) end
      k, f = thread(DA.screw[i], CS2[i], START[i] + CS2[i] * (DA.turn.screw[i] + (u and u.a / NF or 0)), g.car:getCenterOfMassPosition().z - OZ, g.car:getLinearVelocity().z, g.car, Z, RUB)
      DA.max.tout[i] = math.max(DA.max.tout[i], k)
      if u then u.body:applyTorque(V(0, 0, -C * f / NF)) end    -- (the nut's push on the arm, through its gears)
    end
    -- (the differential, worked out as the threads are: a stiff spring
    -- between where the back half should be and where it is; its torque
    -- given back to the back half and to B, as the gears would share it)
    if DA.aout then
      local R, fa = BED.damp, DA.turn.out[1]
      local want = -fa + (BED.dsign or -1) * 2 / R * DA.turn.B
      local wv = -DA.out[1].speed() + (BED.dsign or -1) * 2 / R * DA.B.speed()
      local tq = 5000 * (want - DA.aout.read()) + 2 * (wv - DA.aout.speed())   -- (more damping than this, and the light back half rings: FINDINGS)
      DA.aout.torque(tq); DA.out[1].torque(tq); DA.B.torque(-(BED.dsign or -1) * 2 / R * tq)
      DA.turn.aout = DA.aout.read()
    end
    -- (A turns with screw 2, the upright screw with screw 1: FINDINGS)
    local pl = BED.plead or { L.PLEAD, L.PLEAD }
    local ca, cu = pl[1] / (2 * math.pi) * (BED.across or 1), -pl[2] / (2 * math.pi) * (BED.up or 1)
    thread(DA.A, ca, L.XP + PEN0[1] * L.PLEAD / L.LEAD + ca * DA.turn.A, rail:getCenterOfMassPosition().x - OX, rail:getLinearVelocity().x, rail, X, PRUB)
    thread(DA.up, cu, L.YP + PEN0[2] * L.PLEAD / L.LEAD + cu * DA.turn.up, bar:getCenterOfMassPosition().y - OY, bar:getLinearVelocity().y, bar, Y, PRUB)
    DA.t = t + dt
  end
  DA.follow()
  return DA
end
