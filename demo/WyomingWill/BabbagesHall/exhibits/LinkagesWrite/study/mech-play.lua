-- mech-play.lua: plays a mechanism exported by export.py (bodies and pins
-- only), its crank turned by a hinge motor; checks the pen against the
-- terms' sum c_k e^(i k th) at the crank's angle th.
--   MP_FILE=mech.lua bpp mech-play.lua    (bpp -f ... -n N: without a window)
local common = require "common"
local MECH
if os.getenv("MP_FILE") then MECH = dofile(os.getenv("MP_FILE"))
else
  -- (no file named: Kempe's Bill, braced, k = +-2, from this folder)
  for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/LinkagesWrite/study/" }) do
    local f = io.open(d .. "mech-b2.lua", "r")
    if f then f:close(); MECH = dofile(d .. "mech-b2.lua"); break end
  end
  assert(MECH, "mech-play: can't find mech-b2.lua (python3 make-mech.py makes it)")
end
local S = MECH.scale
local AXIS = btVector3(0, 1, 0); local ident = btQuaternion(0, 0, 0, 1)
local HZ = tonumber(os.getenv("MP_HZ") or "1200")
common.setTiming(1 / HZ, 0, 1 / HZ)
v.gravity = btVector3(0, 0, 0)
pcall(function() v.showConstraints = false end)
pcall(function() v:setSolverIterations(tonumber(os.getenv("MP_ITER") or "300")) end)
local PERIOD = tonumber(os.getenv("MP_PERIOD") or "4")
local NSTEP = math.floor(HZ / 60 + 0.5)
local function W(p) return S * p[1], -S * p[2] end
local anchor = Cube(0.01, 0.01, 0.01, 0); anchor.collides = false; v:add(anchor)
-- (a board under it all, for seeing)
local board = Cube(400, 0.2, 400, 0); board.collides = false; board.col = "#f3e3c3"; v:add(board)
board.trans = btTransform(btQuaternion(0, 0, 0, 1), btVector3(0, -0.3, 0))
local B = { [0] = { body = anchor.body, ground = true, y = 0 } }
local edges = {}
for i, bd in ipairs(MECH.bodies) do
  local pts = {}
  for j, p in ipairs(bd.pts) do local x, z = W(p); pts[j] = { x, z } end
  local cx, cz = 0, 0
  for _, p in ipairs(pts) do cx = cx + p[1]; cz = cz + p[2] end
  cx, cz = cx / #pts, cz / #pts
  local ext, len = 0.2, 0
  for _, p in ipairs(pts) do ext = math.max(ext, math.abs(p[1] - cx), math.abs(p[2] - cz)); len = len + math.sqrt((p[1] - cx) ^ 2 + (p[2] - cz) ^ 2) end
  local m = 0.5 + 0.2 * len
  local I = m * (2 * ext) ^ 2 / 12
  local y = 1 + 0.02 * i
  local tr = btTransform(ident, btVector3(cx, y, cz))
  local b = btRigidBody(m, btDefaultMotionState(tr), btBoxShape(btVector3(ext, 0.05, ext)), btVector3(I, I, I))
  local o = Cube(0.02, 0.02, 0.02, 0); o.body = b; o.collides = false; v:add(o); o.trans = tr
  b:setActivationState(4)
  B[i] = { body = b, c = { cx, cz }, y = y, name = bd.name }
  local WOOD = { "#a0522d", "#c68642", "#8b5a2b", "#d2a064", "#7a4a26" }
  local col = bd.name:find("brace") and "#9ab0c8" or bd.name:find("rev") and "#d69e2e" or bd.name:find("arm") and "#2b6cb0"
              or bd.name:find("crank") and "#2b6cb0" or bd.name:find("dir") and "#6b8e23" or bd.name:find("carry") and "#6b8e23"
              or WOOD[(i - 1) % #WOOD + 1]
  for j = 2, #pts do
    local p, q = pts[1], pts[j]
    local dx, dz = q[1] - p[1], q[2] - p[2]; local ln = math.sqrt(dx * dx + dz * dz)
    if ln > 1e-3 then
      local e = Cube(ln + 0.3, 0.1, 0.3, 0); e.collides = false; e.col = col; v:add(e)
      edges[#edges + 1] = { obj = e, body = b, m = btVector3((p[1] + q[1]) / 2 - cx, 0, (p[2] + q[2]) / 2 - cz), a = math.atan2(-dz, dx), y = y }
    end
  end
end
local crankH
local CAPS = {}        -- (a cap on every pin, carried by one of its bodies: the pins shown)
local PINS = {}
local ZTOY = btQuaternion(btVector3(1, 0, 0), -math.pi / 2)   -- (bpp's Cylinder lies along z: stood up)
for _, pn in ipairs(MECH.pins) do
  local a, b = B[pn[1]], B[pn[2]]
  local x, z = W({ pn[3], pn[4] })
  local function loc(bd) if bd.ground then return btVector3(x, 0, z) end return btVector3(x - bd.c[1], 0, z - bd.c[2]) end
  local pa, pb = loc(a), loc(b)
  if a.ground then pa = btVector3(pa.x, b.y, pa.z) elseif b.ground then pb = btVector3(pb.x, a.y, pb.z) else pa = btVector3(pa.x, b.y - a.y, pa.z) end
  local c = btHingeConstraint(a.body, b.body, pa, pb, AXIS, AXIS)
  v:addConstraint(c)
  -- (the pin, drawn: steel through both bodies; on the ground, a dark post)
  do
    local ya, yb = a.ground and 0.3 or a.y, b.ground and 0.3 or b.y
    local y0, y1 = math.min(ya, yb) - 0.05, math.max(ya, yb) + 0.25
    local pin = Cylinder((a.ground or b.ground) and 0.3 or 0.22, y1 - y0, 0); pin.collides = false
    pin.col = (a.ground or b.ground) and "#2b2b2b" or "#4f5a66"; v:add(pin)
    if a.ground or b.ground then pin.trans = btTransform(ZTOY, btVector3(x, (y0 + y1) / 2, z))
    else PINS[#PINS + 1] = { obj = pin, b = a.body, l = btVector3(pa.x, 0, pa.z), y = (y0 + y1) / 2 } end
  end
  if a.ground and pn[2] == MECH.crank then crankH = c end
  local owner, loc = b, pb
  if b.ground then owner, loc = a, pa end
  if not owner.ground then
    local cap = Cube(0.5, 0.16, 0.5, 0); cap.collides = false; cap.col = "#222222"; v:add(cap)
    CAPS[#CAPS + 1] = { obj = cap, body = owner.body, l = btVector3(loc.x, 0, loc.z), y = math.max(a.y or 0, b.y or 0) + 0.12 }
  else
    local cap = Cube(0.7, 0.2, 0.7, 0); cap.collides = false; cap.col = "#000000"; v:add(cap)   -- (a pin in the board)
    cap.trans = btTransform(ident, btVector3(x, 0.4, z))
  end
end
-- the pens: one checked against the terms' sum, or several, each against its stroke
local PENS = {}
for _, pd in ipairs(MECH.pens or { MECH.pen }) do
  local bd = B[pd.body]; local x, z = W(pd.p)
  PENS[#PENS + 1] = { b = bd, l = btVector3(x - bd.c[1], 0, z - bd.c[2]), stroke = pd.stroke, path = {} }
end
local pb, penL = PENS[1].b, PENS[1].l
local PEN_COL = { "#c0392b", "#2b6cb0", "#6b8e23", "#8e44ad", "#d35400" }
-- (the strokes, faint, as guides)
for _, P in ipairs(PENS) do
  if P.stroke then
    for i = 1, #P.stroke - 1 do
      local x1, z1 = W(P.stroke[i]); local x2, z2 = W(P.stroke[i + 1]); local dx, dz = x2 - x1, z2 - z1
      local c = Cube(math.sqrt(dx * dx + dz * dz) + 0.3, 0.01, 0.3, 0); c.collides = false; c.col = "#efe4c8"; v:add(c)
      c.trans = btTransform(btQuaternion(AXIS, math.atan2(-dz, dx)), btVector3((x1 + x2) / 2, 0.2, (z1 + z2) / 2))
    end
  end
end
local function segd(px, py, ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay; local L2 = dx * dx + dy * dy
  local t = L2 > 0 and math.max(0, math.min(1, ((px - ax) * dx + (py - ay) * dy) / L2)) or 0
  local qx, qy = ax + t * dx - px, ay + t * dy - py; return math.sqrt(qx * qx + qy * qy)
end
local function polyd(px, py, poly, closed)
  local best = 1e9; local n = #poly
  for i = 1, (closed and n or n - 1) do local a, b = poly[i], poly[i % n + 1]; best = math.min(best, segd(px, py, a[1], a[2], b[1], b[2])) end
  return best
end
local function hausdorff(path, stroke)
  local h = 0
  for _, q in ipairs(path) do h = math.max(h, polyd(q[1], q[2], stroke, false)) end
  -- (and every point of the stroke, 100 along it, to the pen's closed path)
  local L, segs = 0, {}
  for i = 1, #stroke - 1 do local a, b = stroke[i], stroke[i + 1]; local l = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2); segs[i] = l; L = L + l end
  for k = 0, 100 do
    local s, i = L * k / 100, 1
    while i < #segs and s > segs[i] do s = s - segs[i]; i = i + 1 end
    local a, b = stroke[i], stroke[i + 1]; local f = segs[i] > 0 and math.min(1, s / segs[i]) or 0
    h = math.max(h, polyd(a[1] + f * (b[1] - a[1]), a[2] + f * (b[2] - a[2]), path, true))
  end
  return h
end
local function yawOf(body)
  local q = body:getCenterOfMassTransform():getRotation(); local th = q:getAngle()
  if th < 1e-9 then return 0 end
  return q:getAxis().y >= 0 and th or -th
end
local function rot(yaw, l)       -- (a turn about +y by yaw)
  local c, s = math.cos(yaw), math.sin(yaw)
  return l.x * c + l.z * s, -l.x * s + l.z * c
end
local function world(body, l)
  local c = body:getCenterOfMassPosition(); local x, z = rot(yawOf(body), l)
  return btVector3(c.x + x, c.y, c.z + z)
end
local cr = B[MECH.crank]; local th0body = yawOf(cr.body)
local function ideal(th)
  local x, y = 0, 0
  for _, t in ipairs(MECH.terms) do local k, a, b = t[1], t[2], t[3]; local c, s = math.cos(k * th), math.sin(k * th); x = x + a * c - b * s; y = y + a * s + b * c end
  return x, y
end
local done = false
local turned, last, worst, t, frame, dots = 0, yawOf(cr.body), 0, 0, 0, 0
local W_ = 2 * math.pi / PERIOD
v:postSim(function(N)
  for _, e in ipairs(edges) do
    local yaw = yawOf(e.body); local m = world(e.body, e.m)
    e.obj.trans = btTransform(btQuaternion(AXIS, yaw + e.a), btVector3(m.x, e.y, m.z))
  end
  for _, c in ipairs(CAPS) do
    local m = world(c.body, c.l); c.obj.trans = btTransform(ident, btVector3(m.x, c.y, m.z))
  end
  for _, q in ipairs(PINS) do local m = world(q.b, q.l); q.obj.trans = btTransform(ZTOY, btVector3(m.x, q.y, m.z)) end
end)
v:preSim(function()
  if done then return end
  frame = frame + 1; t = t + 1 / HZ
  local ramp = math.min(1, t / 1)
  crankH:enableAngularMotor(true, -W_ * ramp, 1000)
  local y = yawOf(cr.body); local d = y - last
  if d > math.pi then d = d - 2 * math.pi elseif d < -math.pi then d = d + 2 * math.pi end
  turned = turned + d; last = y
  local th = MECH.th0 + turned
  local p = world(pb.body, penL)
  local off = 0
  if MECH.terms then
    local ix, iy = ideal(th)
    off = math.sqrt((p.x / S - ix) ^ 2 + (-p.z / S - iy) ^ 2)
    if t > 1.2 then worst = math.max(worst, off) end
  end
  for j, P in ipairs(PENS) do
    local q = world(P.b.body, P.l)
    if t > 1.0 and frame % 4 == 0 then P.path[#P.path + 1] = { q.x / S, -q.z / S } end
    if frame % 20 == 0 then
      local c = Cube(0.2, 0.02, 0.2, 0); c.collides = false; c.col = PEN_COL[(j - 1) % #PEN_COL + 1]; v:add(c); c.trans = btTransform(ident, btVector3(q.x, 0.5, q.z))
    end
  end
  if frame % 1200 == 0 then print(string.format("  t %.1f s: the crank at %.0f deg, the pen %.4f off the sum (worst %.4f)", t, math.deg(turned), off, worst)) end
  if MECH.pens and math.abs(turned) >= 2 * math.pi + 1.0 then
    local hs, w = {}, 0
    for j, P in ipairs(PENS) do local h = hausdorff(P.path, P.stroke) / MECH.height; hs[j] = string.format("%.3f", h); w = math.max(w, h) end
    print(string.format("RESULT mech-play %s: %d pens off their strokes by %s of the height (worst %.3f)", MECH.title, #PENS, table.concat(hs, ", "), w))
    done = true; crankH:enableAngularMotor(true, 0, 1000)
  elseif MECH.terms and math.abs(turned) >= 2 * math.pi then
    print(string.format("RESULT mech-play %s: pen off the sum by %.4f at most (%.2f%% of 2 units) over a turn", MECH.title, worst, 50 * worst))
    done = true; crankH:enableAngularMotor(true, 0, 1000)
  end
end)
-- (the camera over everything: the bodies' pins at the start)
do
  local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
  for _, bd in ipairs(MECH.bodies) do for _, p in ipairs(bd.pts) do local x, z = W(p); x0, x1, z0, z1 = math.min(x0, x), math.max(x1, x), math.min(z0, z), math.max(z1, z) end end
  local cx, cz, r = (x0 + x1) / 2, (z0 + z1) / 2, math.max(x1 - x0, z1 - z0)
  common.setCamera(btVector3(cx, 1.3 * r + 10, cz + 0.35 * r), btVector3(cx, 0, cz))
end
