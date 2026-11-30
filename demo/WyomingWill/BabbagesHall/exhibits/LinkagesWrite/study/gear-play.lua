-- gear-play.lua: turning arms on gears, in bpp. Plays a chain made by
-- gearchain.py (gears-<curve>-<n>.lua): each arm a body, hinged to the one
-- behind; each hinge held, by its motor, to the turn its gear train gives
-- it (the gears are drawn, every one turning as its train turns it: Bullet
-- has no meshing teeth, so the trains are kept by the hinges' motors, as
-- the linkages that write keep their cranks in step). The pen, at the last
-- arm's end, is checked against the curve after a whole turn.
--   GP_FILE=gears-daisy-12.lua bpp gear-play.lua    (bpp -f ... -n 6000: without a window)
local common = require "common"
local G
if os.getenv("GP_FILE") then G = dofile(os.getenv("GP_FILE"))
else
  for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/LinkagesWrite/study/" }) do
    local f = io.open(d .. "gears-daisy-12.lua", "r")
    if f then f:close(); G = dofile(d .. "gears-daisy-12.lua"); break end
  end
  assert(G, "gear-play: can't find gears-daisy-12.lua (python3 gearchain.py daisy 12 makes it)")
end
local S = tonumber(os.getenv("GP_SCALE") or "30")         -- (cm to the curve's height)
local HZ = tonumber(os.getenv("GP_HZ") or "600")
local PERIOD = tonumber(os.getenv("GP_PERIOD") or "8")    -- (seconds a turn)
common.setTiming(1 / HZ, 0, 1 / HZ)
v.gravity = btVector3(0, 0, 0)
pcall(function() v.showConstraints = false end)
pcall(function() v:setSolverIterations(tonumber(os.getenv("GP_ITER") or "60")) end)
local AXIS = btVector3(0, 1, 0); local ident = btQuaternion(0, 0, 0, 1)
local ZTOY = btQuaternion(btVector3(1, 0, 0), -math.pi / 2)
local function W(x, y) return S * x, -S * y end            -- (the curve's x, y to the board's x, z)
local board = Cube(600, 0.2, 600, 0); board.collides = false; board.col = "#f3e3c3"; v:add(board)
board.trans = btTransform(ident, btVector3(0, -0.3, 0))
local anchor = Cube(0.01, 0.01, 0.01, 0); anchor.collides = false; v:add(anchor)

-- (a turn about +y by yaw; yaw is the angle in the curve's own plane)
local function yawOf(body)
  local q = body:getCenterOfMassTransform():getRotation(); local th = q:getAngle()
  if th < 1e-9 then return 0 end
  return q:getAxis().y >= 0 and th or -th
end
local function rot(yaw, x, z) local c, s = math.cos(yaw), math.sin(yaw); return x * c + z * s, -x * s + z * c end
local function world(body, lx, lz)
  local c = body:getCenterOfMassPosition(); local x, z = rot(yawOf(body), lx, lz); return c.x + x, c.z + z
end

-- the chain at th = 0
local th0 = 0
local N = #G.arms
local J = { { G.c0[1], G.c0[2] } }
for j, a in ipairs(G.arms) do
  local ang = a.k * th0 + a.ph
  J[j + 1] = { J[j][1] + a.L * math.cos(ang), J[j][2] + a.L * math.sin(ang) }
end
local ARMS = {}
local GEAR_COL = { A = "#b8860b", B = "#d2a064", idler = "#8fa3b8" }
local gears = {}
local function gear(j, kind, r, along, y)
  -- a disc and its teeth: drawn only
  local rb = S * r
  local disc = Cylinder(rb * 0.92, 0.06, 0); disc.collides = false; disc.col = GEAR_COL[kind]; v:add(disc)
  local nt = math.max(8, math.min(40, math.floor(2 * math.pi * rb / 0.5 + 0.5)))
  local teeth = {}
  for t = 1, nt do
    local c = Cube(math.max(0.06, 0.5 * math.pi * rb / nt), 0.06, math.max(0.05, 0.16 * rb), 0); c.collides = false; c.col = GEAR_COL[kind]; v:add(c)
    teeth[t] = c
  end
  local mark = Cube(rb * 0.85, 0.08, math.max(0.04, 0.08 * rb), 0); mark.collides = false; mark.col = "#5a4a2a"; v:add(mark)
  gears[#gears + 1] = { j = j, kind = kind, r = r, rb = rb, along = along, y = y, disc = disc, teeth = teeth, mark = mark, rel = 0 }
  return gears[#gears]
end
for j, a in ipairs(G.arms) do
  local ang = a.k * th0 + a.ph
  local y = 0.4 + 0.25 * j
  local len = S * a.L
  local px, pz = W(J[j][1], J[j][2])
  -- the arm's frame: at its pivot, x along it
  local tr = btTransform(btQuaternion(AXIS, ang), btVector3(px, y, pz))
  local m, I = 1.0, 1.0
  local b = btRigidBody(m, btDefaultMotionState(tr), btBoxShape(btVector3(0.5, 0.05, 0.5)), btVector3(I, I, I))
  local o = Cube(0.02, 0.02, 0.02, 0); o.body = b; o.collides = false; v:add(o); o.trans = tr
  b:setActivationState(4)
  local bar = Cube(math.max(len, 0.05), 0.1, 0.25, 0); bar.collides = false; bar.col = "#3a2e22"; v:add(bar)
  local pin = Cylinder(0.18, 0.4, 0); pin.collides = false; pin.col = j == 1 and "#2b2b2b" or "#4f5a66"; v:add(pin)
  ARMS[j] = { b = b, len = len, y = y, bar = bar, pin = pin, k = a.k, ph = a.ph, turned = 0, last = ang }
  -- its hinge, at its pivot, to the arm behind (or the ground)
  local c
  if j == 1 then
    c = btHingeConstraint(anchor.body, b, btVector3(px, y, pz), btVector3(0, 0, 0), AXIS, AXIS)
  else
    local B = ARMS[j - 1]
    c = btHingeConstraint(B.b, b, btVector3(B.len, y - B.y, 0), btVector3(0, 0, 0), AXIS, AXIS)
  end
  v:addConstraint(c); ARMS[j].h = c
  -- its gears: A at its pivot (fixed to the arm behind), the idlers, B at its end (fixed to the arm ahead)
  if a.RA then
    ARMS[j].gA = gear(j, "A", a.RA, 0, y + 0.08)
    local pos, list = a.RA, {}
    for _, r in ipairs(a.idlers) do pos = pos + r; list[#list + 1] = gear(j, "idler", r, pos, y + 0.08); pos = pos + r end
    ARMS[j].idl = list
    ARMS[j].gB = gear(j, "B", a.RB, a.L, y + 0.08)
  end
end
local function armAngle(j) return ARMS[j].last end   -- (unwrapped, kept below)

-- the drive: the master angle th turns at 2 pi / PERIOD; every hinge is
-- driven to the turn its train gives: arm j at k_j th + ph_j, so relative
-- to the arm behind (k_j - k_(j-1)) th + (ph_j - ph_(j-1))
local t, th, done, frame = 0, 0, false, 0
local path, worst = {}, 0
local Wm = 2 * math.pi / PERIOD
local dots = 0
local function placeAll()
  for j, A in ipairs(ARMS) do
    local yaw = A.last
    local cx, cz = world(A.b, 0, 0)
    local mx, mz = world(A.b, A.len / 2, 0)
    A.bar.trans = btTransform(btQuaternion(AXIS, yaw), btVector3(mx, A.y, mz))
    A.pin.trans = btTransform(ZTOY, btVector3(cx, A.y, cz))
  end
  for _, g in ipairs(gears) do
    local A = ARMS[g.j]
    local cx, cz = world(A.b, S * g.along, 0)
    -- the gear's angle: A turns with the arm behind, B with the arm ahead; an idler as its mesh turns it
    local ang
    if g.kind == "A" then ang = (g.j > 1 and ARMS[g.j - 1].last or 0)
    elseif g.kind == "B" then ang = ARMS[g.j + 1].last
    else
      local a = G.arms[g.j]; local relA = (g.j > 1 and ARMS[g.j - 1].last or 0) - A.last
      local rel, rprev = relA, a.RA
      for _, q in ipairs(A.idl) do rel = -rel * rprev / q.r; rprev = q.r; if q == g then break end end
      ang = A.last + rel
    end
    g.disc.trans = btTransform(ZTOY, btVector3(cx, g.y, cz))
    g.mark.trans = btTransform(btQuaternion(AXIS, ang), btVector3(cx + 0.42 * g.rb * math.cos(ang), g.y + 0.03, cz - 0.42 * g.rb * math.sin(ang)))
    local nt = #g.teeth
    for i, c in ipairs(g.teeth) do
      local a2 = ang + 2 * math.pi * (i - 1) / nt
      c.trans = btTransform(btQuaternion(AXIS, a2 + math.pi / 2), btVector3(cx + g.rb * math.cos(a2), g.y, cz - g.rb * math.sin(a2)))
    end
  end
end
local function segd(px, py, ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay; local L2 = dx * dx + dy * dy
  local u = L2 > 0 and math.max(0, math.min(1, ((px - ax) * dx + (py - ay) * dy) / L2)) or 0
  local qx, qy = ax + u * dx - px, ay + u * dy - py; return math.sqrt(qx * qx + qy * qy)
end
local function polyd(px, py, poly)
  local best, n = 1e9, #poly
  for i = 1, n do local a, b = poly[i], poly[i % n + 1]; best = math.min(best, segd(px, py, a[1], a[2], b[1], b[2])) end
  return best
end
v:preSim(function()
  if done then return end
  frame = frame + 1; t = t + 1 / HZ
  local ramp = math.min(1, t / 1)
  th = th + Wm * ramp / HZ
  -- every arm's angle, unwrapped
  for j, A in ipairs(ARMS) do
    local y = yawOf(A.b); local d = y - (A.last % (2 * math.pi))
    d = (d + math.pi) % (2 * math.pi) - math.pi
    A.last = A.last + d
  end
  for j, A in ipairs(ARMS) do
    local kb, phb, angb = 0, 0, 0
    if j > 1 then kb, phb, angb = ARMS[j - 1].k, ARMS[j - 1].ph, ARMS[j - 1].last end
    local target = (A.k - kb) * th + (A.ph - phb)
    local err = target - (A.last - angb)
    local rate = (A.k - kb) * Wm * ramp
    A.h:enableAngularMotor(true, -(rate + 40 * err), 400)
  end
  -- the pen
  local L = ARMS[N]
  local px, pz = world(L.b, L.len, 0)
  local x, y = px / S, -pz / S
  if t > 1.2 then path[#path + 1] = { x, y }; worst = math.max(worst, polyd(x, y, G.target)) end
  if frame % 6 == 0 then
    local c = Cube(0.25, 0.02, 0.25, 0); c.collides = false; c.col = "#c0392b"; v:add(c); c.trans = btTransform(ident, btVector3(px, 0.05, pz))
  end
  if th >= 2 * math.pi + Wm * 1.3 then
    -- and the other way: every point of the curve to the pen's path
    local back = 0
    for _, q in ipairs(G.target) do back = math.max(back, polyd(q[1], q[2], path)) end
    print(string.format("RESULT gear-play %s: the pen off the curve by %.3f of its height (pen to curve %.3f, curve to pen %.3f), %d arms, %d gears",
      G.title, math.max(worst, back) / G.height, worst / G.height, back / G.height, N, #gears))
    done = true
    for _, A in ipairs(ARMS) do A.h:enableAngularMotor(true, 0, 400) end
  end
end)
v:postSim(function() placeAll() end)
do
  local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
  for _, q in ipairs(G.target) do local x, z = W(q[1], q[2]); x0, x1, z0, z1 = math.min(x0, x), math.max(x1, x), math.min(z0, z), math.max(z1, z) end
  local cx, cz, r = (x0 + x1) / 2, (z0 + z1) / 2, math.max(x1 - x0, z1 - z0)
  common.setCamera(btVector3(cx, 1.0 * r + 10, cz + 0.3 * r), btVector3(cx, 0, cz))
end
