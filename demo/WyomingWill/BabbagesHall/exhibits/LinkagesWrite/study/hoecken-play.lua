-- hoecken-play.lua: plays a member of the Hoecken's-slider family
-- (../synthesis/families.py) in bpp, and checks its pen against the
-- solver's path. A crank, driven by a hinge motor; a rod hinged to the
-- crank's pin; a small collar block hinged to the ground, free to turn,
-- with the rod sliding through it (a btSliderConstraint along the rod, as
-- in William's Walkers/Hoecken_slider_parts.lua). No guides: the only
-- fixed points are the crank's pivot and the collar's.
--   HP_FILE=member.lua bpp -f hoecken-play.lua -n 8000
-- member.lua returns { title=, O={x,y}, A=, C=, pen=, sweep= (radians), path={{x,y},...} }
if not os.getenv("HP_FILE") then                 -- (opened with no member, as from the Demos menu or the CI's smoke run: say how, and stop)
  print("hoecken-play.lua: HP_FILE=member.lua names the member to play (study/families-check.py writes them)")
  return
end
local M = dofile(os.getenv("HP_FILE"))
local S, HZ, PERIOD = 10, 600, 6
v.gravity = btVector3(0, 0, 0)
v:setSolverIterations(tonumber(os.getenv("HP_IT") or "50"))
v.timeStep = 1 / HZ; v.maxSubSteps = 0; v.fixedTimeStep = 1 / HZ
local AXIS, ident = btVector3(0, 1, 0), btQuaternion(0, 0, 0, 1)
local function W(p) return S * p[1], -S * p[2] end
local function rot(yaw, x, z) local c, s = math.cos(yaw), math.sin(yaw); return x * c + z * s, -x * s + z * c end
local function yawOf(body)
  local q = body:getCenterOfMassTransform():getRotation(); local th = q:getAngle()
  if th < 1e-9 then return 0 end
  return q:getAxis().y >= 0 and th or -th
end
local anchor = Cube(0.01, 0.01, 0.01, 0); anchor.collides = false; v:add(anchor)
local function bar(p, q, len, y, col)          -- (a body along p->q, len long, centred between p and the far end)
  local dx, dz = q[1] - p[1], q[2] - p[2]; local L = math.sqrt(dx * dx + dz * dz); local ux, uz = dx / L, dz / L
  local cx, cz = p[1] + ux * len / 2, p[2] + uz * len / 2
  local yaw = math.atan2(-uz, ux)
  local tr = btTransform(btQuaternion(AXIS, yaw), btVector3(cx, y, cz))
  local m = 0.3; local I = m * len * len / 12                  -- (every part as light as the crank: Bullet's joints go soft between very unequal bodies)
  local b = btRigidBody(m, btDefaultMotionState(tr), btBoxShape(btVector3(len / 2, 0.05, 0.15)), btVector3(I, I, I))
  b:setActivationState(4)
  local o = Cube(len, 0.1, 0.3, 0); o.body = b; o.collides = false; o.col = col; v:add(o); o.trans = tr
  return { body = b, c = { cx, cz }, yaw = yaw, y = y }
end
local function local_(bd, x, z) return rot(-bd.yaw, x - bd.c[1], z - bd.c[2]) end
local Ox, Oz = W(M.O); local Ax, Az = W(M.A); local Cx, Cz = W(M.C); local Px, Pz = W(M.pen)
local crank = bar({ Ox, Oz }, { Ax, Az }, math.sqrt((Ax - Ox) ^ 2 + (Az - Oz) ^ 2), 1.0, "#2b6cb0")
-- (the rod: from just behind A, through C, past the pen)
local ux, uz = Cx - Ax, Cz - Az; local LC = math.sqrt(ux * ux + uz * uz); ux, uz = ux / LC, uz / LC
local sp = (Px - Ax) * ux + (Pz - Az) * uz
local reach = math.max(LC, sp) + 0.5
local rod = bar({ Ax - 0.3 * ux, Az - 0.3 * uz }, { Cx, Cz }, reach + 0.3, 1.2, "#a0522d")
local block = bar({ Cx - 0.2 * ux, Cz - 0.2 * uz }, { Cx, Cz }, 0.4, 1.2, "#555555")
local function hinge(a, b, x, z)
  local pa, pb
  if a == nil then pa = btVector3(x, b.y, z) else local lx, lz = local_(a, x, z); pa = btVector3(lx, b.y - a.y, lz) end     -- (b's height, as mech-play: no fight between the layers)
  local lx, lz = local_(b, x, z); pb = btVector3(lx, 0, lz)
  local c = btHingeConstraint(a and a.body or anchor.body, b.body, pa, pb, AXIS, AXIS); v:addConstraint(c); return c
end
local crankH = hinge(nil, crank, Ox, Oz)
hinge(crank, rod, Ax, Az)
hinge(nil, block, Cx, Cz)
do -- (the slide: the block's frame and the rod's at C, their x along the rod)
  local lx, lz = local_(rod, Cx, Cz)
  local fb = btTransform(ident, btVector3(0, 0, 0))
  local bx, bz = local_(block, Cx, Cz); fb = btTransform(ident, btVector3(bx, 0, bz))
  local fr = btTransform(ident, btVector3(lx, 0, lz))
  v:addConstraint(btSliderConstraint(block.body, rod.body, fb, fr, true))
end
local penL = { local_(rod, Px, Pz) }
local function penWorld()
  local c = rod.body:getCenterOfMassPosition(); local x, z = rot(yawOf(rod.body), penL[1], penL[2]); return c.x + x, c.z + z
end
local function segd(px, py, ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay; local L2 = dx * dx + dy * dy
  local t = L2 > 0 and math.max(0, math.min(1, ((px - ax) * dx + (py - ay) * dy) / L2)) or 0
  local qx, qy = ax + t * dx - px, ay + t * dy - py; return math.sqrt(qx * qx + qy * qy)
end
local function oneway(P, Q)                    -- (the farthest point of P from the polyline Q)
  local h = 0
  for _, p in ipairs(P) do local b = 1e9; for i = 1, #Q - 1 do b = math.min(b, segd(p[1], p[2], Q[i][1], Q[i][2], Q[i + 1][1], Q[i + 1][2])) end; h = math.max(h, b) end
  return h
end
local path, turned, last, t, dir, done = {}, 0, yawOf(crank.body), 0, (M.sweep >= 0 and -1 or 1), false      -- (a hinge motor's positive sense turns the crank clockwise here, as in mech-play)
local sgn = M.sweep >= 0 and 1 or -1
local Wc = 2 * math.pi / PERIOD
v:preSim(function()
  if done then return end
  t = t + 1 / HZ
  local ramp = math.min(1, t / 0.5); local rem = math.abs(M.sweep) - sgn * turned
  local w = Wc * ramp; if rem < w / HZ then w = math.max(rem, 0) * HZ end
  crankH:enableAngularMotor(true, dir * w, 1000)
  local y = yawOf(crank.body); local d = y - last
  if d > math.pi then d = d - 2 * math.pi elseif d < -math.pi then d = d + 2 * math.pi end
  turned = turned + d; last = y
  local x, z = penWorld()
  if sgn * turned >= 0 then path[#path + 1] = { x / S, -z / S } end                 -- (only from the start, the right way)
  if os.getenv("HP_DEBUG") and #path % 300 == 1 then
    local ex = M.path[math.min(#M.path, 1 + math.floor((#M.path - 1) * math.abs(turned) / math.abs(M.sweep)))]
    print(string.format("  t %.2f: crank %.1f deg (dir %d), pen (%.3f, %.3f), the solver's there (%.3f, %.3f)", t, math.deg(turned), dir, x / S, -z / S, ex[1], ex[2]))
  end
  if sgn * turned >= math.abs(M.sweep) - 1e-3 or t > 4 * PERIOD then
    crankH:enableAngularMotor(true, 0, 1000); done = true
    local h = math.max(oneway(path, M.path), oneway(M.path, path))
    print(string.format("RESULT hoecken-play %s: the pen within %.4f of the solver's path, over %.0f deg", M.title, h, math.deg(math.abs(turned))))
  end
end)
