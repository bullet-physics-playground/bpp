-- capstan.lua: a friction band on a turning drum, as beads (Bush's torque
-- amplifier, the Differential Analyser's: FINDINGS.md).
--
-- The drum lies along z and turns all the time, slipping under the band.
-- Wound round it, the band has two ends: the LOAD end, upstream, which the
-- drum's rubbing pulls the way the drum turns, and the TAIL, downstream,
-- which the input holds. The pull at the load end is the tail's times
-- e^(mu x angle wound): the capstan's law, which nothing here is told.
--
-- M.band{ x, y, z, dir, R, r, turns, pitch, mu, mass, a0 } -> { beads, RR, wrap, n }
--   dir  1: the drum turns counterclockwise seen from +z; -1: the other way
--   a0   the load end's angle
--   loose  the beads free to stray sideways (a test: the band then thrashes)
local M = {}
function M.drum(z, len, R, x, y)
  local d = Cylinder(R, len, 1)
  d.pos = btVector3(x or 0, y or 0, z); d.col = "#b08040"
  v:add(d)
  d.body:setActivationState(4); d.body:setFriction(1)
  d.body:setGravity(btVector3(0, 0, 0))
  return { obj = d, x = x or 0, y = y or 0 }
end
-- (the drum held where it is and turned at its speed: its motor is taken to be strong enough)
function M.turn(d, z, w, t)
  d.obj.body:setCenterOfMassTransform(btTransform(btQuaternion(btVector3(0, 0, 1), (w * t) % (2 * math.pi)), btVector3(d.x, d.y, z)))
  d.obj.body:setLinearVelocity(btVector3(0, 0, 0)); d.obj.body:setAngularVelocity(btVector3(0, 0, w))
end
function M.band(o)
  local RR = o.R + o.r
  local n = math.floor(o.turns * 2 * math.pi * RR / (2 * o.r * 1.1) + 0.5) + 1
  local da = o.turns * 2 * math.pi / (n - 1)
  local beads = {}
  for i = 1, n do
    local a = o.a0 + o.dir * da * (i - 1)
    local s = Sphere(o.r, o.mass / n)
    s.pos = btVector3((o.x or 0) + RR * math.cos(a), (o.y or 0) + RR * math.sin(a), o.z + o.pitch * (da * (i - 1)) / (2 * math.pi))
    s.col = o.col or "#e8e0c8"
    v:add(s)
    s.body:setActivationState(4); s.body:setFriction(o.mu)
    if not o.loose then                 -- (a flat band is stiff across: each bead keeps its lane, and turns about z only)
      s.body:setLinearFactor(btVector3(1, 1, 0)); s.body:setAngularFactor(btVector3(0, 0, 1))
    end
    beads[i] = s
  end
  for i = 2, n do
    local p, q = beads[i - 1].pos, beads[i].pos
    local mid = (p + q) * 0.5
    v:addConstraint(btPoint2PointConstraint(beads[i - 1].body, beads[i].body, mid - p, mid - q))
  end
  return { beads = beads, RR = RR, wrap = o.turns * 2 * math.pi, n = n, dir = o.dir }
end
-- a shaft along z: free to turn about it only. I: its inertia about it (kg cm^2)
function M.shaft(anchor, p, I, mass)
  local o = Cube(0.4, 0.4, 0.4, mass or 0.05)
  o.collides = false; o.pos = p; v:add(o)
  local b = o.body
  b:setActivationState(4); b:setGravity(btVector3(0, 0, 0)); b:setMassProps(mass or 0.05, btVector3(I, I, I))
  local id = btQuaternion(0, 0, 0, 1)
  local j = btGeneric6DofSpring2Constraint(anchor.body, b, btTransform(id, p - anchor.pos), btTransform(id, btVector3(0, 0, 0)))
  j:setLinearLowerLimit(btVector3(0, 0, 0)); j:setLinearUpperLimit(btVector3(0, 0, 0))
  j:setAngularLowerLimit(btVector3(0, 0, 1)); j:setAngularUpperLimit(btVector3(0, 0, -1))
  v:addConstraint(j)
  local s = { obj = o, body = b, acc = 0, last = 0 }
  function s.read()                      -- (its angle, followed through whole turns: call every step)
    local q = b:getCenterOfMassTransform():getRotation()
    local a = 2 * math.atan2(q:z(), q:w())
    local d = a - s.last
    s.acc = s.acc + math.atan2(math.sin(d), math.cos(d)); s.last = a
    return s.acc
  end
  return s
end
-- The amplifier: two drums turning opposite ways, a band round each. The
-- load ends are tied to the output shaft's arm, the tails to the input's.
-- The input a little ahead tightens the band whose drum turns its way (and
-- slackens the other's), and that drum drags the output after it.
-- M.amplifier{ anchor, x, y, z, R, r, turns, pitch, mu, mass, w, Iin, Iout, out }: turns a whole number
function M.amplifier(o)
  local A = { drums = {}, bands = {}, w = o.w }
  A.inp = M.shaft(o.anchor, btVector3(o.x or 0, o.y or 0, o.z + 4), o.Iin)
  -- (o.out: a shaft of the machine's own, { body, at = its place, unturned }, in place of a plain one)
  A.out = o.out or M.shaft(o.anchor, btVector3(o.x or 0, o.y or 0, o.z - 4), o.Iout)
  for k, dir in ipairs({ 1, -1 }) do
    local zc = o.z - dir * 1.5
    local z0 = zc - o.pitch * o.turns / 2
    A.drums[k] = { drum = M.drum(zc, o.pitch * o.turns + 1, o.R, o.x, o.y), z = zc, dir = dir }
    local b = M.band { x = o.x, y = o.y, z = z0, dir = dir, R = o.R, r = o.r, turns = o.turns, pitch = o.pitch, mu = o.mu, mass = o.mass, a0 = math.pi / 2 }
    A.bands[k] = b
    for _, e in ipairs({ { A.out, b.beads[1] }, { A.inp, b.beads[b.n] } }) do
      v:addConstraint(btPoint2PointConstraint(e[1].body, e[2].body, e[2].pos - (e[1].at or e[1].obj.pos), btVector3(0, 0, 0)))
    end
  end
  function A.step(t) for _, d in ipairs(A.drums) do M.turn(d.drum, d.z, d.dir * A.w, t) end end
  return A
end
return M
