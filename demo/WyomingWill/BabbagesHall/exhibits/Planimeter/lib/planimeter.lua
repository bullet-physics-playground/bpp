--
-- planimeter.lua -- Amsler's polar planimeter: its sizes, the figures on
-- its paper, and the arithmetic of its theorem, with no physics (Babbage's
-- Hall). planimeter.lua (the exhibit) and planimeter-test.lua load it.
--
-- THE INSTRUMENT. A pole arm of length R turns about the pole O, fixed on
-- the paper; at its other end, the elbow E, the tracer arm is pivoted, and
-- its tracer point T, a length L from E, is led round the outline. On the
-- tracer arm, a from E towards T, a wheel turns on an axle parallel to the
-- arm, its rim on the paper: it rolls as far as its rim is carried across
-- the arm, and slips along the arm (its rim slides) without turning.
--
-- THE THEOREM (Amsler, 1854; this is Green's theorem). With u the arm's
-- direction, n across it, s the wheel's roll and theta, phi the arms'
-- angles, the area the tracer goes round is
--
--     A = L s + R^2 / 2 * dtheta + (L^2 / 2 - a L) * dphi
--
-- (planimeter-test.lua works it out from T = E + L u). Led once round a
-- figure with the pole outside it, both arms come back to where they
-- started, dtheta = dphi = 0, and A = L s: the wheel's roll times the
-- tracer arm. With the pole inside, both turn once, and
-- A = L s + pi (R^2 + L^2 - 2 a L): the "zero circle's" area is added.
-- Traced round the zero circle itself, the wheel only slips.
--
-- Units: centimetres. x to the right, z towards you, y up; seen from
-- above, clockwise is the positive way round (the shoelace sum of x dz -
-- z dx is positive), which is the way Amsler's instructions trace.
--
local P = {}

P.R = 20.0                         -- the pole arm, pole to elbow
P.L = 20.0                         -- the tracer arm, elbow to tracer point: 1 cm of roll is 20 cm^2
P.r = 5 / (2 * math.pi)            -- the wheel's rim: 5 cm round, 0.795775 cm
P.a = 15.0                         -- the wheel's rim, from the elbow towards the tracer, along the arm (5 cm short of the tracer)
P.w = 2.0                          -- and beside the arm (on the side away from the pole: it changes nothing read)
P.TURN = P.L * 2 * math.pi * P.r   -- one turn of the wheel: 100 cm^2
P.ZERO2 = P.R ^ 2 + P.L ^ 2 - 2 * P.a * P.L
P.ZERO = math.sqrt(P.ZERO2)        -- the zero circle's radius, sqrt(200) = 14.14 cm
P.C = math.pi * P.ZERO2            -- its area, added when the pole is inside: 200 pi = 628.32 cm^2

-- ---------------------------------------------------------------------
-- the arms, for a tracer at T: the elbow E on the side "side" (+1: the
-- elbow to the left of O->T, seen from above; -1: to the right)
-- ---------------------------------------------------------------------
function P.elbow(O, T, side)
  local dx, dz = T.x - O.x, T.z - O.z
  local d = math.sqrt(dx * dx + dz * dz)
  local c = (P.R * P.R + d * d - P.L * P.L) / (2 * P.R * d)
  c = math.max(-1, math.min(1, c))
  local b = math.acos(c) * (side or 1)
  local ang = math.atan2(dz, dx) - b     -- (seen from above, z towards you: a smaller angle is to the left)
  return { x = O.x + P.R * math.cos(ang), z = O.z + P.R * math.sin(ang) }
end

-- the area round a closed list of points {x, z} (the last may repeat the first)
function P.area(pts)
  local s, n = 0, #pts
  for i = 1, n do
    local p, q = pts[i], pts[i % n + 1]
    s = s + p.x * q.z - q.x * p.z
  end
  return s / 2
end

-- ---------------------------------------------------------------------
-- the figures. Each: a name, its area worked out from its sizes, and its
-- outline as dense points, clockwise from the start (a mark on the paper),
-- with its corners (where the hand slows to a stop and turns).
-- ---------------------------------------------------------------------
local function polygon(cx, cz, verts, step)
  -- verts: corners, clockwise; the start is the first corner
  local pts, corners = {}, {}
  for i = 1, #verts do
    local p, q = verts[i], verts[i % #verts + 1]
    local len = math.sqrt((q.x - p.x) ^ 2 + (q.z - p.z) ^ 2)
    local n = math.max(1, math.ceil(len / step))
    corners[#pts + 1] = true
    for k = 0, n - 1 do
      local t = k / n
      pts[#pts + 1] = { x = cx + p.x + (q.x - p.x) * t, z = cz + p.z + (q.z - p.z) * t }
    end
  end
  return pts, corners
end
local function curve(cx, cz, rho, n, start)
  -- rho(theta): a closed curve about (cx, cz), clockwise seen from above
  local pts = {}
  for k = 0, n - 1 do
    local th = start + 2 * math.pi * k / n
    local r = rho(th)
    pts[#pts + 1] = { x = cx + r * math.cos(th), z = cz + r * math.sin(th) }
  end
  return pts, {}
end
-- the figures' own sizes (cm): each has an area of 100 cm^2, one turn
local SQUARE = 10
local CIRCLE = math.sqrt(100 / math.pi)                       -- 5.6419
local TRI = math.sqrt(400 / math.sqrt(3))                     -- 15.197, equilateral
local TREFOIL_K, TREFOIL_E = math.sqrt(100 / (math.pi * (1 + 0.3 ^ 2 / 2))), 0.3   -- r = k (1 + 0.3 cos 3 th)
P.SIZES = { square = SQUARE, circle = CIRCLE, triangle = TRI, trefoil = TREFOIL_K }

-- where the pole stands, and the figures, for each way
P.WAYS = {
  -- the pole outside: four figures of 100 cm^2 on an arc 27 cm from the pole
  outside = { pole = { x = -20, z = 0 }, side = 1, arc = 27, angles = { -51, -17, 17, 51 },
              names = { "square", "circle", "triangle", "trefoil" } },
  -- the pole inside: a circle of 28 cm about it, and the zero circle
  inside = { pole = { x = 0, z = 0 }, side = 1, names = { "big", "zero" } },
}

function P.figure(way, name, step)
  step = step or 0.25
  local W = P.WAYS[way]
  local O = W.pole
  local f = { name = name }
  if way == "outside" then
    local i
    for k, n in ipairs(W.names) do if n == name then i = k end end
    assert(i, "no figure " .. tostring(name))
    local a = math.rad(W.angles[i])
    local cx, cz = O.x + W.arc * math.cos(a), O.z + W.arc * math.sin(a)
    f.cx, f.cz = cx, cz
    if name == "square" then
      local h = SQUARE / 2   -- (clockwise seen from above: right, towards you, left, away)
      f.pts, f.corners = polygon(cx, cz, { { x = -h, z = -h }, { x = h, z = -h }, { x = h, z = h }, { x = -h, z = h } }, step)
      f.area = SQUARE * SQUARE
      f.label = "a square, 10 cm"
    elseif name == "circle" then
      f.pts, f.corners = curve(cx, cz, function() return CIRCLE end, math.ceil(2 * math.pi * CIRCLE / step), math.rad(-90))
      f.area = math.pi * CIRCLE * CIRCLE
      f.label = "a circle, radius 5.64 cm"
    elseif name == "triangle" then
      local R0 = TRI / math.sqrt(3)   -- its corners' distance from its middle; one corner away from you
      local v = {}
      for k = 0, 2 do local th = math.rad(-90 + 120 * k); v[#v + 1] = { x = R0 * math.cos(th), z = R0 * math.sin(th) } end
      f.pts, f.corners = polygon(cx, cz, v, step)
      f.area = math.sqrt(3) / 4 * TRI * TRI
      f.label = "a triangle, sides 15.2 cm"
    elseif name == "trefoil" then
      f.pts, f.corners = curve(cx, cz, function(th) return TREFOIL_K * (1 + TREFOIL_E * math.cos(3 * th)) end,
        math.ceil(2 * math.pi * TREFOIL_K * 1.3 / step), math.rad(-90))
      f.area = math.pi * TREFOIL_K ^ 2 * (1 + TREFOIL_E ^ 2 / 2)
      f.label = "a trefoil, r = k (1 + 0.3 cos 3t)"
    end
  else
    local rad = name == "zero" and P.ZERO or 28
    f.cx, f.cz = O.x, O.z
    f.pts, f.corners = curve(O.x, O.z, function() return rad end, math.ceil(2 * math.pi * rad / step), math.rad(90))
    f.area = math.pi * rad * rad
    f.radius = rad
    f.label = name == "zero" and string.format("the zero circle, radius %.2f cm", rad) or "a circle, radius 28 cm"
  end
  f.pole = O
  f.side = W.side
  f.inside = way == "inside"
  return f
end

-- ---------------------------------------------------------------------
-- the wheel's roll, worked out (no physics): the tracer led along pts,
-- the arms set by P.elbow at every point; the roll is the sum of each
-- step of the wheel's rim across the arm
-- ---------------------------------------------------------------------
function P.roll(O, pts, side, close)
  local s, prevW, prevE = 0, nil, nil
  local dth, dph, prevTh, prevPh = 0, 0, nil, nil
  local n = #pts + (close and 1 or 0)
  for i = 1, n do
    local T = pts[(i - 1) % #pts + 1]
    local E = P.elbow(O, T, side)
    local ux, uz = (T.x - E.x) / P.L, (T.z - E.z) / P.L
    local W = { x = E.x + P.a * ux, z = E.z + P.a * uz }
    local th, ph = math.atan2(E.z - O.z, E.x - O.x), math.atan2(uz, ux)
    if prevW then
      -- (n = (-uz, ux) across the arm, at the middle of the step)
      local mx, mz = (ux + prevE.ux) / 2, (uz + prevE.uz) / 2
      local ml = math.sqrt(mx * mx + mz * mz)
      s = s + ((W.x - prevW.x) * -mz + (W.z - prevW.z) * mx) / ml
      local function wrap(x) return math.atan2(math.sin(x), math.cos(x)) end
      dth, dph = dth + wrap(th - prevTh), dph + wrap(ph - prevPh)
    end
    prevW, prevE, prevTh, prevPh = W, { ux = ux, uz = uz }, th, ph
  end
  return s, dth, dph
end

-- what a reading of the wheel (s, cm of roll) says the area is
function P.reading(s, inside) return P.L * s + (inside and P.C or 0) end

-- ---------------------------------------------------------------------
-- the hand's way along a figure: the tracer's place after a length along
-- it (closed), and how fast it may go there (slowing to a stop at corners)
-- ---------------------------------------------------------------------
function P.way(f)
  local pts = f.pts
  local cum = { 0 }
  for i = 1, #pts do
    local p, q = pts[i], pts[i % #pts + 1]
    cum[i + 1] = cum[i] + math.sqrt((q.x - p.x) ^ 2 + (q.z - p.z) ^ 2)
  end
  local total = cum[#pts + 1]
  local stops = {}                 -- the lengths at which the hand stops: the corners, and the end
  for i = 1, #pts do if f.corners[i] then stops[#stops + 1] = cum[i] end end
  stops[#stops + 1] = total
  local W = { pts = pts, cum = cum, total = total, stops = stops }
  function W.at(len)
    len = math.max(0, math.min(total, len))
    local lo, hi = 1, #pts + 1
    while hi - lo > 1 do local mid = math.floor((lo + hi) / 2); if cum[mid] <= len then lo = mid else hi = mid end end
    local p, q = pts[lo], pts[lo % #pts + 1]
    local seg = cum[lo + 1] - cum[lo]
    local t = seg > 0 and (len - cum[lo]) / seg or 0
    return { x = p.x + (q.x - p.x) * t, z = p.z + (q.z - p.z) * t }, { x = (q.x - p.x) / seg, z = (q.z - p.z) / seg }
  end
  -- the distance to the next stop after len (and from the last)
  function W.toStop(len)
    local last = 0
    for _, s in ipairs(stops) do
      if s > len + 1e-9 then return s - len, len - last end
      last = s
    end
    return 0, len - last
  end
  return W
end

return P
