-- cam-play.lua: William's writing cam, writing "Daisy", in bpp (IDEAS 34;
-- STUDY.md section 5; bpp's exhibits/WritingCam). His cam turns once; two
-- followers read it, one the rim (x) and one the top surface's height (y),
-- and together they carry the point P1; an arm, pinned at P1, slides
-- through a collar pinned at O, and carries the pen 50 beyond P1. All of it
-- by his cam's own formula (his New/myeval.c): P1 = (camh - 60, -(camv + 60)),
-- his units (mm), y down, O at the origin, the cam's axis at (-60, -60).
--
-- What is physical and what is not: the cam turns on a hinge, driven by its
-- motor; the arm, its pin at P1 and its collar at O are Bullet's bodies and
-- joints (a hinge and a slider, as hoecken-play's collar). The followers are
-- sliders (the yoke along x, the follower along y, riding on the yoke), each
-- driven by its motor to what the cam's profile gives at the cam's own
-- measured angle: the cam's contact with them is not simulated (Bullet's
-- contact on a 3D-printed surface would shake), as gear-play keeps its gear
-- trains with motors. The pen's path is checked against his Daisy (target
-- to pen, as STUDY.md section 5's 0.4%) and against the computed cam.
--   File > Open cam-play.lua in bpp    (bpp -f cam-play.lua -n 5000: without a window)
-- (Made in writing-machines' study/, 2026-12-12; here it reads source/New/camh, camv and targets.)
--   CP_PERIOD=20 seconds a turn; CP_STEPS=6 physics steps a frame (at 2 the window was slow; 6 draws as well: 0.46%)
local common = require "common"
local DIR                                                  -- (his camh, camv and targets: in writing-machines' study/daisy/, or bpp's WritingCam/source/New/)
local HERE = debug.getinfo(1, "S").source:match("^@(.*[/\\])") or ""
for _, d in ipairs({ HERE .. "daisy/", HERE .. "source/New/", "daisy/", "study/daisy/", "writing-machines/study/daisy/", "source/New/" }) do
  local f = io.open(d .. "camh", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "cam-play: can't find camh (in daisy/ or source/New/ beside this file)")
local function load(name)
  local t = {}
  for line in io.lines(DIR .. name) do
    local a, b = line:match("^%s*(%S+)%s*(%S*)")
    if a then if b ~= "" then t[#t + 1] = { tonumber(a), tonumber(b) } else t[#t + 1] = tonumber(a) end end
  end
  return t
end
local CAMH, CAMV, TG = load("camh"), load("camv"), load("targets")
local N = #CAMH                                            -- (628 steps of 0.01 radian)
for i, p in ipairs(TG) do TG[i] = { p[1] - 25, p[2] - 175 } end    -- (his targets, in the pen's frame: as fig_daisy_compare.py)
local HEIGHT = 39                                          -- (Daisy's full height, the y's descender included: STUDY.md section 5)

local S = tonumber(os.getenv("CP_SCALE") or "0.2")         -- (bpp units to his mm)
local HZ = tonumber(os.getenv("CP_HZ") or "600")
local STEPS = tonumber(os.getenv("CP_STEPS") or "6")
local PERIOD = tonumber(os.getenv("CP_PERIOD") or "20")
common.setTiming(STEPS / HZ, STEPS, 1 / HZ)
v.gravity = btVector3(0, 0, 0)
pcall(function() v.showConstraints = false end)
pcall(function() v:setSolverIterations(tonumber(os.getenv("CP_ITER") or "60")) end)
local AXIS, ident = btVector3(0, 1, 0), btQuaternion(0, 0, 0, 1)
local function W(x, y) return S * x, S * y end             -- (his x, y (y down) to the board's x, z: z toward the viewer, so the word reads upright)
local function rot(yaw, x, z) local c, s = math.cos(yaw), math.sin(yaw); return x * c + z * s, -x * s + z * c end
local function yawOf(body)
  local q = body:getCenterOfMassTransform():getRotation(); local th = q:getAngle()
  if th < 1e-9 then return 0 end
  return q:getAxis().y >= 0 and th or -th
end
local function prof(T, th)                                 -- (a profile at the cam's angle th, between its steps; it wraps)
  local u = (th / 0.01) % N; local i = math.floor(u); local f = u - i
  return T[i + 1] * (1 - f) + T[(i + 1) % N + 1] * f
end
local function P1at(th) return prof(CAMH, th) - 60, -(prof(CAMV, th) + 60) end

local board = Cube(400, 0.2, 400, 0); board.collides = false; board.col = "#f3ead6"; v:add(board)
board.trans = btTransform(ident, btVector3(0, -0.3, 0))
local anchor = Cube(0.01, 0.01, 0.01, 0); anchor.collides = false; v:add(anchor)

local function body(cx, cz, yaw, y, lx, lz, col, m)          -- (a box, lx by lz, centred at (cx, cz), turned by yaw)
  local tr = btTransform(btQuaternion(AXIS, yaw), btVector3(cx, y, cz))
  m = m or 0.3; local I = m * (lx * lx + lz * lz) / 12
  local b = btRigidBody(m, btDefaultMotionState(tr), btBoxShape(btVector3(lx / 2, 0.05, lz / 2)), btVector3(I, I, I))
  b:setActivationState(4)
  local o = Cube(lx, 0.1, lz, 0); o.body = b; o.collides = false; o.col = col; v:add(o); o.trans = tr
  return { body = b, c = { cx, cz }, yaw = yaw, y = y }
end
local function local_(bd, x, z) return rot(-bd.yaw, x - bd.c[1], z - bd.c[2]) end
local function world(bd, lx, lz) local c = bd.body:getCenterOfMassPosition(); local x, z = rot(yawOf(bd.body), lx, lz); return c.x + x, c.z + z end
local function hinge(a, b, x, z)
  local pa
  if a == nil then pa = btVector3(x, b.y, z) else local lx, lz = local_(a, x, z); pa = btVector3(lx, b.y - a.y, lz) end
  local lx, lz = local_(b, x, z)
  local c = btHingeConstraint(a and a.body or anchor.body, b.body, pa, btVector3(lx, 0, lz), AXIS, AXIS); v:addConstraint(c); return c
end
local function slider(a, b, x, z, yaw)                     -- (b slides on a (or the ground) along yaw's direction, through (x, z))
  local q = btQuaternion(AXIS, yaw)
  local fa
  if a == nil then fa = btTransform(q, btVector3(x, b.y, z))
  else local lx, lz = local_(a, x, z); fa = btTransform(btQuaternion(AXIS, yaw - a.yaw), btVector3(lx, b.y - a.y, lz)) end
  local lx, lz = local_(b, x, z)
  local c = btSliderConstraint(a and a.body or anchor.body, b.body, fa, btTransform(btQuaternion(AXIS, yaw - b.yaw), btVector3(lx, 0, lz)), true)
  v:addConstraint(c); return c
end

-- the cam: a light disc on a hinge at (-60, -60); drawn as its rim
local Cx, Cz = W(-60, -60)
local cam = body(Cx, Cz, 0, 0.2, 0.4, 0.4, "#7a5a1a", 1.0)
local camH = hinge(nil, cam, Cx, Cz)
local RIM, RSTEP = {}, 4
for j = 0, N - 1, RSTEP do
  local c = Cube(1, 0.12, 0.22, 0); c.collides = false; c.col = "#b8862b"; v:add(c); RIM[#RIM + 1] = { j = j, o = c }
end
local SPOKES = {}
for k = 0, 11 do
  local j = math.floor(k * N / 12); local L = S * CAMH[j + 1] / 2 * 0.95
  local c = Cube(L, 0.08, 0.12, 0); c.collides = false; c.col = k == 0 and "#c0392b" or "#d8b878"; v:add(c); SPOKES[#SPOKES + 1] = { j = j, L = L, o = c }
end
local hub = Cylinder(0.5, 0.5, 0); hub.collides = false; hub.col = "#333333"; v:add(hub)
local function rimAt(j, yaw)                               -- (the rim's point for step j, the cam turned by yaw: step j sits at angle 0.01 j - yaw)
  local r = S * CAMH[j + 1] / 2; local a = 0.01 * j - yaw
  return Cx + r * math.cos(a), Cz + r * math.sin(a)
end
local feel = Cube(0.5, 0.3, 0.5, 0); feel.collides = false; feel.col = "#2b6cb0"; v:add(feel)        -- (where the followers read the cam: angle 0)

-- the followers: the yoke slides along x on the ground; the follower slides along y on the yoke, and carries P1
local x0, y0 = P1at(0)
local yoke = body(S * x0, S * -100, 0, 0.6, 0.6, S * 70, "#2b6cb0")
local ykS = slider(nil, yoke, S * x0, S * -100, 0)
local fol = body(S * x0, S * y0, 0, 0.9, 1.8, 1.8, "#5b8fd0")
local flS = slider(yoke, fol, S * x0, S * y0, math.pi / 2)
for _, s in ipairs({ ykS, flS }) do s:setPoweredLinMotor(true); s:setMaxLinMotorForce(2000) end
local rail = Cube(S * 60, 0.05, 0.12, 0); rail.collides = false; rail.col = "#8899aa"; v:add(rail)    -- (the yoke's rail)
rail.trans = btTransform(ident, btVector3(S * 23, 0.5, S * -100 + S * 35 + 0.3))

-- the arm: pinned at P1, through the collar at O, the pen 50 beyond P1
local L1 = math.sqrt(x0 * x0 + y0 * y0); local ux, uy = x0 / L1, y0 / L1
local PEN0 = { x0 + 50 * ux, y0 + 50 * uy }
local AL = 50 + 135 + 15                                    -- (from the pen back past O, at P1's farthest (|P1| <= 131))
local ayaw = math.atan2(-uy, ux)                            -- (its x from O toward the pen: as hoecken-play's bar, yaw = atan2(-dz, dx))
local acx, acy = PEN0[1] - ux * AL / 2, PEN0[2] - uy * AL / 2
local arm = body(S * acx, S * acy, ayaw, 1.2, S * AL, 0.5, "#444444")
local collar = body(0, 0, ayaw, 1.2, 1.0, 0.6, "#111111")
hinge(fol, arm, S * x0, S * y0)
hinge(nil, collar, 0, 0)
do
  local bx, bz = local_(collar, 0, 0); local lx, lz = local_(arm, 0, 0)
  v:addConstraint(btSliderConstraint(collar.body, arm.body, btTransform(ident, btVector3(bx, 0, bz)), btTransform(ident, btVector3(lx, 0, lz)), true))
end
local penL = { local_(arm, S * PEN0[1], S * PEN0[2]) }
local PENMARK = Cube(0.6, 0.5, 0.6, 0); PENMARK.collides = false; PENMARK.col = "#e02020"; v:add(PENMARK)
local pinO = Cylinder(0.45, 0.6, 0); pinO.collides = false; pinO.col = "#111111"; v:add(pinO)
local ZTOY = btQuaternion(btVector3(1, 0, 0), -math.pi / 2)
pinO.trans = btTransform(ZTOY, btVector3(0, 1.4, 0))

-- Daisy, his target, in grey
for i = 1, #TG - 1 do
  local a, b = TG[i], TG[i + 1]
  local ax, az = W(a[1], a[2]); local bx, bz = W(b[1], b[2])
  local dx, dz = bx - ax, bz - az; local L = math.sqrt(dx * dx + dz * dz)
  if L > 1e-6 then
    local c = Cube(L + 0.5, 0.02, 0.5, 0); c.collides = false; c.col = "#9a9a9a"; v:add(c)
    c.trans = btTransform(btQuaternion(AXIS, math.atan2(-dz, dx)), btVector3((ax + bx) / 2, 0.0, (az + bz) / 2))
  end
end

-- the measures
local function segd(px, py, ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay; local L2 = dx * dx + dy * dy
  local u = L2 > 0 and math.max(0, math.min(1, ((px - ax) * dx + (py - ay) * dy) / L2)) or 0
  local qx, qy = ax + u * dx - px, ay + u * dy - py; return math.sqrt(qx * qx + qy * qy)
end
local function polyd(px, py, poly, closed)
  local best, n = 1e9, #poly
  for i = 1, closed and n or n - 1 do local a, b = poly[i], poly[i % n + 1]; best = math.min(best, segd(px, py, a[1], a[2], b[1], b[2])) end
  return best
end
local CPEN = {}                                            -- (the computed cam's pen, step by step)
for j = 0, N - 1 do
  local x, y = CAMH[j + 1] - 60, -(CAMV[j + 1] + 60); local L = math.sqrt(x * x + y * y)
  CPEN[j + 1] = { x + 50 * x / L, y + 50 * y / L }
end

-- the drive: the cam's angle th turns at 2 pi / PERIOD, eased in over 1 s; each follower is driven to the profile at the cam's measured angle
local t, th, done, frame, turned, last = 0, 0, false, 0, 0, yawOf(cam.body)
local Wc = 2 * math.pi / PERIOD
local DT = STEPS / HZ
local path, worstFol = {}, 0
local SGN_Y = tonumber(os.getenv("CP_SY") or "1")
local SGN_F = tonumber(os.getenv("CP_SF") or "1")
v:preSim(function()
  if done then return end
  frame = frame + 1; t = t + DT
  local ramp = math.min(1, t / 1)
  th = math.min(th + Wc * ramp * DT, 2 * math.pi)
  local y = yawOf(cam.body); local d = y - last
  if d > math.pi then d = d - 2 * math.pi elseif d < -math.pi then d = d + 2 * math.pi end
  turned = turned + d; last = y
  local err = th - turned
  camH:enableAngularMotor(true, -(Wc * ramp * (th < 2 * math.pi and 1 or 0) + 40 * err), 400)
  -- the followers: where the cam's profile puts them a frame on, at the cam's own angle and rate
  local ang = turned + Wc * ramp * DT
  local xt, yt = P1at(math.max(0, ang))
  local yc = yoke.body:getCenterOfMassPosition(); local fc = fol.body:getCenterOfMassPosition()
  ykS:setTargetLinMotorVelocity(SGN_Y * (S * xt - yc.x) / DT)
  flS:setTargetLinMotorVelocity(SGN_F * -(S * yt - fc.z) / DT)
  -- the pen
  local px, pz = world(arm, penL[1], penL[2])
  if turned >= 0 then path[#path + 1] = { px / S, pz / S } end
  local ax, ay = P1at(math.max(0, turned)); worstFol = math.max(worstFol, math.sqrt((fc.x / S - ax) ^ 2 + (fc.z / S - ay) ^ 2))
  if frame % 2 == 0 and turned >= 0 then
    local c = Cube(0.3, 0.02, 0.3, 0); c.collides = false; c.col = "#c0392b"; v:add(c); c.trans = btTransform(ident, btVector3(px, 0.08, pz))
  end
  if os.getenv("CP_DEBUG") and frame % 300 == 0 then
    print(string.format("  t %.1f s: cam %.1f deg (wanted %.1f), P1 off by %.3f mm, pen (%.2f, %.2f)", t, math.deg(turned), math.deg(th), worstFol, px / S, pz / S))
  end
  if turned >= 2 * math.pi - 1e-3 or t > 3 * PERIOD then
    done = true; camH:enableAngularMotor(true, 0, 400); ykS:setTargetLinMotorVelocity(0); flS:setTargetLinMotorVelocity(0)
    local tp, pc, cp = 0, 0, 0
    for _, q in ipairs(TG) do tp = math.max(tp, polyd(q[1], q[2], path, false)) end
    for _, p in ipairs(path) do pc = math.max(pc, polyd(p[1], p[2], CPEN, true)) end
    for _, q in ipairs(CPEN) do cp = math.max(cp, polyd(q[1], q[2], path, false)) end
    print(string.format("RESULT cam-play Daisy: every target point within %.3f mm of the pen's path (%.2f%% of Daisy's 39), the computed cam 0.4%%; the pen off the computed cam's path by %.3f mm and back %.3f (%.2f%%); P1 off the profile by at most %.3f mm; the cam turned %.1f deg in %.1f s",
      tp, 100 * tp / HEIGHT, pc, cp, 100 * math.max(pc, cp) / HEIGHT, worstFol, math.deg(turned), t))
  end
end)
v:postSim(function()
  local yaw = yawOf(cam.body)
  for _, r in ipairs(RIM) do
    local ax, az = rimAt(r.j, yaw); local bx, bz = rimAt((r.j + RSTEP) % N, yaw)
    local dx, dz = bx - ax, bz - az; local L = math.sqrt(dx * dx + dz * dz)
    r.o.trans = btTransform(btQuaternion(AXIS, math.atan2(-dz, dx)), btVector3((ax + bx) / 2, 0.2, (az + bz) / 2))
  end
  for _, s in ipairs(SPOKES) do
    local a = 0.01 * s.j - yaw
    s.o.trans = btTransform(btQuaternion(AXIS, -a), btVector3(Cx + s.L / 2 * math.cos(a), 0.15, Cz + s.L / 2 * math.sin(a)))
  end
  hub.trans = btTransform(ZTOY, btVector3(Cx, 0.3, Cz))
  feel.trans = btTransform(ident, btVector3(Cx + S * prof(CAMH, math.max(0, turned)) / 2, 0.4, Cz))
  local px, pz = world(arm, penL[1], penL[2]); PENMARK.trans = btTransform(ident, btVector3(px, 1.5, pz))
end)
print("cam-play: William's writing cam writing \"Daisy\" in one turn (his camh, camv; his New/myeval.c's formula).")
print("  Left, the cam turning; blue, the followers (yoke along x, follower along y) carrying P1; black, the arm through")
print("  the collar at O; red, the pen and its path; grey, his Daisy. The followers are driven by their motors to the cam's")
print("  profile at the cam's measured angle: its contact with them is not simulated.")
common.setCamera(btVector3(S * -25, S * 230, S * -85 + S * 60), btVector3(S * -25, 0, S * -85))
