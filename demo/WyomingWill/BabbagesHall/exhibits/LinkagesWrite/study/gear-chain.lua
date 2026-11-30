-- gear-chain.lua: a curve drawn by a chain of turning arms on gears (a
-- Fourier series in brass), as made by make-gears.py. Each arm is a body
-- pinned to the arm behind it; the first is the motor's, turning n times
-- (backwards) a turn of the drawing. Each arm carries its gear pair: the
-- gear at its near joint fixed to the arm behind, the one at its far joint
-- fixed to the arm ahead, meshing at the arm's middle. (In bpp the teeth's
-- work is done by a servo at each joint, holding the arm to its ratio, as
-- the linkages that write hold their cranks in step.) After a turn the pen's
-- path is checked against the curve.
--   bpp gear-chain.lua    (to watch: Daisy, 12 arms; GC_FILE=path/to/gears-daisy-12.lua for 24;
--                          bpp -f gear-chain.lua -n 6000 runs it without a window)
local common = require "common"
local G
if os.getenv("GC_FILE") then G = dofile(os.getenv("GC_FILE"))
else
  for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/LinkagesWrite/study/" }) do
    local f = io.open(d .. "gears-daisy-6.lua", "r")
    if f then f:close(); G = dofile(d .. "gears-daisy-6.lua"); break end
  end
  assert(G, "gear-chain: can't find gears-daisy-6.lua (python3 make-gears.py makes it)")
end
local S = tonumber(os.getenv("GC_SCALE") or "0.5")        -- (cm a unit of the curve)
local HZ = tonumber(os.getenv("GC_HZ") or "1200")
local GAIN = tonumber(os.getenv("GC_GAIN") or "400")
local PERIOD = tonumber(os.getenv("GC_PERIOD") or "") or math.max(24, 4 * G.n)   -- (seconds a turn of the drawing: slower for faster arms; the servos lag the fastest arms if quicker)
common.setTiming(1 / HZ, 0, 1 / HZ)
v.gravity = btVector3(0, 0, 0)
pcall(function() v.showConstraints = false end)
pcall(function() v:setSolverIterations(100) end)
local AXIS = btVector3(0, 1, 0); local ident = btQuaternion(0, 0, 0, 1)
local function cang(c) return math.atan2(c[2], c[1]) end
local function cabs(c) return math.sqrt(c[1] ^ 2 + c[2] ^ 2) end
-- (the curve's units to the board's: x = S X, z = S Y: its y runs down the page, toward the viewer)
local function W(X, Y) return S * X, S * Y end
local function yawFor(alpha) return -alpha end             -- (a direction alpha in the curve's units, as a yaw)
local function rot(yaw, x, z) local c, s = math.cos(yaw), math.sin(yaw); return x * c + z * s, -x * s + z * c end
local function yawOf(body)
  local q = body:getCenterOfMassTransform():getRotation(); local th = q:getAngle()
  if th < 1e-9 then return 0 end
  return q:getAxis().y >= 0 and th or -th
end
local function wrap(a) while a > math.pi do a = a - 2 * math.pi end while a < -math.pi do a = a + 2 * math.pi end return a end
local anchor = Cube(0.01, 0.01, 0.01, 0); anchor.collides = false; v:add(anchor)
-- the arms at the start (th = 0)
local ARMS, J = {}, { W(G.c0[1], G.c0[2]) }
local jx, jz = J[1], J[2]
for i, a in ipairs(G.arms) do
  local len = S * cabs(a.c); local alpha = cang(a.c)
  local y = 1.0 + 0.25 * i
  local tr = btTransform(btQuaternion(AXIS, yawFor(alpha)), btVector3(jx, y, jz))
  local m = 1.0
  local b = btRigidBody(m, btDefaultMotionState(tr), btBoxShape(btVector3(0.1, 0.05, 0.1)), btVector3(0.05, 0.05, 0.05))
  local o = Cube(0.02, 0.02, 0.02, 0); o.body = b; o.collides = false; v:add(o); o.trans = tr
  b:setActivationState(4)
  local bar = Cube(math.max(len, 0.05) + 0.25, 0.12, 0.25, 0); bar.collides = false; bar.col = "#2b6cb0"; v:add(bar)
  ARMS[i] = { k = a.k, len = len, alpha = alpha, body = b, y = y, bar = bar, gears = a.gears }
  local dx, dz = rot(yawFor(alpha), len, 0); jx, jz = jx + dx, jz + dz
end
local TOP = 1.0 + 0.25 * (#ARMS + 2)        -- (the arms and the pen drawn above the gears)
-- the pins: the first arm to the board at O, each arm to the one behind at its joint
for i, A in ipairs(ARMS) do
  local h
  if i == 1 then h = btHingeConstraint(anchor.body, A.body, btVector3(J[1], A.y, J[2]), btVector3(0, 0, 0), AXIS, AXIS)
  else
    local P = ARMS[i - 1]
    h = btHingeConstraint(P.body, A.body, btVector3(P.len, A.y - P.y, 0), btVector3(0, 0, 0), AXIS, AXIS)
  end
  v:addConstraint(h); A.hinge = h
end
-- the gears: discs with teeth, each fixed to the body it turns with
local GEARS = {}
local function gear(r, y, col)
  local parts = {}
  local disc = Cylinder(r, 0.18, 0); disc.collides = false; disc.col = col; v:add(disc); parts[1] = disc
  local nt = math.max(8, math.floor(2 * math.pi * r / (0.9 * S) + 0.5))
  local tw = math.min(0.35, math.pi * r / nt)
  for t = 1, nt do local tooth = Cube(0.3, 0.18, tw, 0); tooth.collides = false; tooth.col = col; v:add(tooth); parts[#parts + 1] = tooth end
  return { parts = parts, r = r, nt = nt, y = y }
end
for i, A in ipairs(ARMS) do
  if A.gears then
    -- near gear: on this arm's near joint, fixed to the arm behind (or to the board, for the first)
    GEARS[#GEARS + 1] = { g = gear(S * A.gears.a, A.y + 0.1, "#b08a3e"), at = i, where = 0, owner = i - 1, ratio = nil }
    GEARS[#GEARS + 1] = { g = gear(S * A.gears.b, A.y + 0.1, "#d9b56a"), at = i, where = 1, owner = i + 1 }
    if A.gears.idler then
      GEARS[#GEARS + 1] = { g = gear(S * A.gears.idler, A.y + 0.1, "#e3cf9a"), at = i, where = (A.gears.a + A.gears.idler) / cabs(G.arms[i].c), owner = "idler" }
    end
  end
end
local function armYaw(i) if i == 0 then return 0 end return yawOf(ARMS[i].body) end
local function jointOf(i)    -- (the near joint of arm i, in the board's units)
  local c = ARMS[i].body:getCenterOfMassPosition(); return c.x, c.z
end
local function place()
  for i, A in ipairs(ARMS) do
    local x, z = jointOf(i); local yaw = armYaw(i)
    local mx, mz = rot(yaw, A.len / 2, 0)
    A.bar.trans = btTransform(btQuaternion(AXIS, yaw), btVector3(x + mx, TOP + 0.05 * i, z + mz))   -- (drawn above every gear)
  end
  for _, E in ipairs(GEARS) do
    local A = ARMS[E.at]; local x, z = jointOf(E.at); local yaw = armYaw(E.at)
    local ox, oz = rot(yaw, A.len * E.where, 0); local cx, cz = x + ox, z + oz
    local spin
    if E.owner == "idler" then spin = yaw * (1 + A.gears.a / A.gears.idler)
    elseif E.owner > #ARMS then spin = yaw else spin = armYaw(E.owner) end
    local g = E.g
    g.parts[1].trans = btTransform(btQuaternion(btVector3(1, 0, 0), math.pi / 2), btVector3(cx, g.y, cz))
    for t = 2, #g.parts do
      local a = spin + 2 * math.pi * (t - 1) / g.nt
      local tx, tz = rot(a, g.r + 0.12, 0)
      g.parts[t].trans = btTransform(btQuaternion(AXIS, a), btVector3(cx + tx, g.y, cz + tz))
    end
  end
end
place()
-- the curve, faint, to check against
for i = 1, #G.curve do
  local p, q = G.curve[i], G.curve[i % #G.curve + 1]
  local x1, z1 = W(p[1], p[2]); local x2, z2 = W(q[1], q[2]); local dx, dz = x2 - x1, z2 - z1
  local c = Cube(math.sqrt(dx * dx + dz * dz) + 0.3, 0.01, 0.3, 0); c.collides = false; c.col = "#e6dcc0"; v:add(c)
  c.trans = btTransform(btQuaternion(AXIS, math.atan2(-dz, dx)), btVector3((x1 + x2) / 2, 0.2, (z1 + z2) / 2))
end
-- the drive: arm i's yaw held to -(k th + arg c): each joint's servo (the gears) keeps its arm there
local t, th, frame, done, path = 0, 0, 0, false, {}
local function penAt()
  local A = ARMS[#ARMS]; local x, z = jointOf(#ARMS); local dx, dz = rot(armYaw(#ARMS), A.len, 0); return x + dx, z + dz
end
local function segd(px, py, ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay; local L2 = dx * dx + dy * dy
  local s = L2 > 0 and math.max(0, math.min(1, ((px - ax) * dx + (py - ay) * dy) / L2)) or 0
  local qx, qy = ax + s * dx - px, ay + s * dy - py; return math.sqrt(qx * qx + qy * qy)
end
local function polyd(px, py, poly)
  local best = 1e9
  for i = 1, #poly do local a, b = poly[i], poly[i % #poly + 1]; best = math.min(best, segd(px, py, a[1], a[2], b[1], b[2])) end
  return best
end
v:preSim(function()
  if done then return end
  frame = frame + 1; t = t + 1 / HZ
  local ramp = math.min(1, t / 2)
  local rate = 2 * math.pi / PERIOD * ramp
  th = th + rate / HZ
  -- (each joint as gears hold it: this arm's angle against the arm behind's)
  for i, A in ipairs(ARMS) do
    local kp, ap = 0, 0
    if i > 1 then kp, ap = ARMS[i - 1].k, ARMS[i - 1].alpha end
    local wantRel = yawFor(A.k * th + A.alpha) - yawFor(kp * th + ap)
    local err = wrap(wantRel - (armYaw(i) - armYaw(i - 1)))
    local relRate = -(A.k - kp) * rate + GAIN * err
    A.hinge:enableAngularMotor(true, -relRate, 4000)
  end
  if os.getenv("GC_DEBUG") and frame % 600 == 0 then
    local ix, iy = G.c0[1], G.c0[2]
    for _, a in ipairs(G.arms) do local c, s_ = math.cos(a.k * th), math.sin(a.k * th); ix = ix + a.c[1] * c - a.c[2] * s_; iy = iy + a.c[1] * s_ + a.c[2] * c end
    local x, z = penAt(); local werr = 0
    for i, A in ipairs(ARMS) do werr = math.max(werr, math.abs(wrap(yawFor(A.k * th + A.alpha) - armYaw(i)))) end
    print(string.format("  th %.2f: pen (%.2f, %.2f), the sum (%.2f, %.2f); the arms' worst angle off %.3f rad", th, x / S, z / S, ix, iy, werr))
  end
  if t > 2.0 and frame % 3 == 0 then
    local x, z = penAt(); path[#path + 1] = { x / S, z / S }
    if frame % 15 == 0 then local c = Cube(0.3, 0.02, 0.3, 0); c.collides = false; c.col = "#c0392b"; v:add(c); c.trans = btTransform(ident, btVector3(x, TOP + 0.5, z)) end
  end
  if th >= 2 * math.pi + 1.2 then
    -- the pen's path against the curve, both ways, in the curve's height
    local h = 0
    for _, q in ipairs(path) do h = math.max(h, polyd(q[1], q[2], G.curve)) end
    for _, p in ipairs(G.curve) do h = math.max(h, polyd(p[1], p[2], path)) end
    print(string.format("RESULT gear-chain %s: the pen's path %.2f%% of the height from the curve", G.title, 100 * h / G.height))
    done = true
    for _, A in ipairs(ARMS) do A.hinge:enableAngularMotor(true, 0, 400) end
  end
end)
v:postSim(function() place() end)
do
  local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
  for _, p in ipairs(G.curve) do local x, z = W(p[1], p[2]); x0, x1, z0, z1 = math.min(x0, x), math.max(x1, x), math.min(z0, z), math.max(z1, z) end
  local cx, cz, r = (x0 + x1) / 2, (z0 + z1) / 2, math.max(x1 - x0, z1 - z0)
  common.setCamera(btVector3(cx, 1.1 * r + 10, cz + 0.45 * r), btVector3(cx, 0, cz))
end
