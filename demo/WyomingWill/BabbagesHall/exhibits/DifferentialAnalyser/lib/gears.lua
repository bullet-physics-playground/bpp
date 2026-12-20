-- copied from ../../TidePredictor/lib/gears.lua (2026-12-20), unchanged below; the Analyser uses its mitres and shafts.
-- gears.lua: the tide predictor's gears for the physics, and the shafts
-- that carry them (tests/gear-train-test.lua, tests/drive-test.lua, and
-- the exhibit). FINDINGS.md, "The gear trains", says why they are so.
--
--   local GR = dofile(DIR .. "lib/gears.lua")(v, anchor, opts)
--   GR.spur(c, z, z0, rot)  adds a spur gear of z teeth, its face from z0 to
--                           z0 + width along its own z, a tooth at angle rot
--                           about z (radians), to compound c; returns
--                           its mass (kg) and its moment about z (kg cm^2)
--   GR.mitre(c, rot, o)     adds one of the Differential's 16-tooth mitre gears,
--                           turned by rot and placed at o in c's frame; returns
--                           its mass and moments (across, with its distance)
--   GR.shaft(tr, pieces)    a body turning about its own z axis, hinged to the
--                           anchor at tr: pieces is a list of
--                           function(c) -> mass, Ixy, Iz, rmax; returns
--                           { body, hinge, turns(), track() }
--
-- Spur gears: each a compound of convex hulls, a 32-sided disc at the root
-- circle and one hull a tooth, its flanks involutes (20 degrees' pressure
-- angle), each tooth thinner by the backlash. bpp's Lua binding holds at most
-- about 50 children a compound (luabind's add_dependency asserts), and a
-- compound takes a child's bounds as it is added: so a gear's teeth go in
-- compounds of 16, each filled before it is added.
local function qz(rad) return btQuaternion(btVector3(0, 0, 1), rad) end
local ident = btQuaternion(0, 0, 0, 1)
local ALPHA = math.rad(20)
local GROUP = 16
local function inv(a) return math.tan(a) - a end

return function(v, anchor, opts)
  opts = opts or {}
  local M = opts.module or 0.1                -- cm
  local W = opts.width or 0.5                 -- cm, a spur gear's face
  local BL = opts.backlash or 0.02            -- cm, each tooth thinner by it
  local DENSITY = opts.density or 0.8e-3      -- kg/cm^3 (PLA at about 50% infill)
  local MARGIN = 0.005
  local FRICTION = opts.friction or 0.1
  local GR = { M = M, W = W }

  local function hullOf(pts)
    local h = btConvexHullShape()
    for _, p in ipairs(pts) do h:addPoint(p, false) end
    h:recalcLocalAabb(); h:setMargin(MARGIN)
    return h
  end
  local function hullFlat(t)                  -- (a flat list x, y, z, x, y, z ...)
    local h = btConvexHullShape()
    for i = 1, #t, 3 do h:addPoint(btVector3(t[i], t[i + 1], t[i + 2]), false) end
    h:recalcLocalAabb(); h:setMargin(MARGIN)
    return h
  end

  function GR.pitch(z) return M * z / 2 end
  function GR.outer(z) return M * z / 2 + M end
  function GR.centres(z1, z2) return M * (z1 + z2) / 2 end

  local function toothPoints(z, z0)
    local rp, rb = M * z / 2, M * z / 2 * math.cos(ALPHA)
    local ra, rf = rp + M, rp - 1.25 * M
    local psiP = (math.pi * M / 2 - BL) / (2 * rp)          -- (half the tooth's angle at the pitch circle)
    local pts = {}
    local function at(r)
      local psi
      if r <= rb then psi = psiP + inv(ALPHA) else psi = psiP + inv(ALPHA) - inv(math.acos(rb / r)) end
      for _, s in ipairs({ -1, 1 }) do
        for _, zz in ipairs({ z0, z0 + W }) do pts[#pts + 1] = btVector3(r * math.cos(s * psi), r * math.sin(s * psi), zz) end
      end
    end
    at(rf - 0.02)                                            -- (into the body a little: no gap at the root)
    local r0 = math.max(rb, rf)
    for k = 0, 8 do at(r0 + (ra - r0) * k / 8) end
    return pts
  end

  function GR.spur(c, z, z0, rot)            -- (rot: the teeth turned by it, a tooth at angle rot)
    local rf = M * z / 2 - 1.25 * M
    local disc = {}
    for k = 0, 31 do
      local a = 2 * math.pi * k / 32
      for _, zz in ipairs({ z0, z0 + W }) do disc[#disc + 1] = btVector3(rf * math.cos(a), rf * math.sin(a), zz) end
    end
    local g = btCompoundShape(true)
    g:addChildShape(btTransform(ident, btVector3(0, 0, 0)), hullOf(disc))
    local tooth = hullOf(toothPoints(z, z0))
    for i0 = 0, z - 1, GROUP do
      local sub = btCompoundShape(true)
      for i = i0, math.min(z - 1, i0 + GROUP - 1) do
        sub:addChildShape(btTransform(qz(2 * math.pi * i / z), btVector3(0, 0, 0)), tooth)
      end
      g:addChildShape(btTransform(ident, btVector3(0, 0, 0)), sub)
    end
    c:addChildShape(btTransform(qz(rot or 0), btVector3(0, 0, 0)), g)
    local r = M * z / 2
    local m = DENSITY * math.pi * r * r * W
    return m, m * (3 * r * r + W * W) / 12 + m * (z0 + W / 2) ^ 2, m * r * r / 2, r + M
  end

  -- the Differential's mitre gears (parts/mitre-hulls.lua): 16 teeth, pitch
  -- diameter 6 cm at the back, their own frame's z the axis, back at z = 0,
  -- the apex at z = 3. Placed by tr (in the shaft's frame); returns their
  -- mass and moments about the shaft's z (approximately: the side gear's)
  GR.MH = opts.mitreHulls
  GR.APEX = 3.0
  local MT, MB
  function GR.mitre(c, rot, o)              -- (rot, o: its turn and place in the shaft's frame)
    if not MT then MT, MB = hullFlat(GR.MH.tooth), hullFlat(GR.MH.body) end
    local g = btCompoundShape(true)
    g:addChildShape(btTransform(ident, btVector3(0, 0, 0)), MB)
    for i = 0, 15 do g:addChildShape(btTransform(qz(2 * math.pi * i / 16), btVector3(0, 0, 0)), MT) end
    c:addChildShape(btTransform(rot, o), g)
    local p = GR.MH.side                      -- (its moment across the shaft, about the shaft's middle:)
    return p.mass, p.inertia[1] + p.mass * (o.z * o.z + o.x * o.x + o.y * o.y), p.inertia[3], 3.6
  end

  -- a shaft: a body turning about its own z, through tr's origin
  GR.shafts = {}
  function GR.shaft(tr, pieces, look)
    local c = btCompoundShape(true)
    local mass, Ixy, Iz, rmax = 0, 0, 0, 0.3
    for _, f in ipairs(pieces) do
      local m, a, b, r = f(c)
      mass, Ixy, Iz, rmax = mass + m, Ixy + a, Iz + b, math.max(rmax, r)
    end
    Ixy = math.max(Ixy, Iz / 2)
    local obj = look or Cylinder(rmax, 0.2, 0)
    local rb = btRigidBody(mass, btDefaultMotionState(tr), c, btVector3(Ixy, Ixy, Iz))
    obj.body = rb
    v:add(obj)
    obj.trans = tr
    rb:setCenterOfMassTransform(tr)
    rb:setActivationState(4); rb:setDamping(0, 0.02); rb:setFriction(FRICTION); rb:setRestitution(0)
    local h = btHingeConstraint(anchor.body, rb, tr, btTransform(ident, btVector3(0, 0, 0)))
    v:addConstraint(h)
    local s = { body = rb, hinge = h, obj = obj, last = h:getHingeAngle(), n = 0 }
    function s.track()                        -- (once a frame or oftener: under half a turn between)
      local x = h:getHingeAngle()
      local d = x - s.last
      if d > math.pi then d = d - 2 * math.pi elseif d < -math.pi then d = d + 2 * math.pi end
      s.n = s.n + d / (2 * math.pi); s.last = x
    end
    function s.turns() return s.n end
    GR.shafts[#GR.shafts + 1] = s
    return s
  end
  return GR
end
