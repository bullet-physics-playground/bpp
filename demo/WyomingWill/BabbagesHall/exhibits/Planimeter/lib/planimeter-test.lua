--
-- planimeter-test.lua -- Amsler's theorem against the shoelace sum, with no
-- physics (Babbage's Hall). From this folder (lib/): lua planimeter-test.lua
--
-- For every figure on the exhibit's paper, and for random polygons with
-- the pole outside and inside, the tracer is led round the outline, the
-- arms set by the elbow's geometry at every point, and the wheel's roll
-- summed (its rim's step across the arm). The reading, L s (plus the zero
-- circle's area with the pole inside), is checked against the area worked
-- out from the outline. Also: the roll round the zero circle is nothing.
--
local P = dofile("planimeter.lua")
local fails = 0
local function check(what, got, want, tol)
  local ok = math.abs(got - want) <= tol
  if not ok then fails = fails + 1 end
  print(string.format("  %-46s %10.4f  want %10.4f  %s", what, got, want, ok and "right" or "WRONG"))
end

print(string.format("sizes: R %.3f, L %.3f, wheel %.6f (5 cm round), a %.2f: one turn %.4f cm^2;",
  P.R, P.L, P.r, P.a, P.TURN))
print(string.format("       the zero circle %.4f cm, its area %.4f cm^2", P.ZERO, P.C))
check("one turn", P.TURN, 100, 1e-9)

print("the exhibit's figures (worked out, every 0.05 cm):")
for way, W in pairs(P.WAYS) do
  for _, name in ipairs(W.names) do
    local f = P.figure(way, name, 0.05)
    local s = P.roll(f.pole, f.pts, f.side, true)
    local shoelace = P.area(f.pts)
    -- (the roll is summed step by step, the area exactly: 1e-5 of it allows for the steps)
    check(way .. ", " .. name .. ": the reading against the outline", P.reading(s, f.inside), shoelace, 1e-5 * math.abs(shoelace))
    check(way .. ", " .. name .. ": the outline against its sizes", shoelace, f.area, 0.002 * f.area)
    -- (and the arms never straight or folded: the elbow's angle stays in 30..150 degrees)
    local lo, hi = 180, 0
    for _, T in ipairs(f.pts) do
      local E = P.elbow(f.pole, T, f.side)
      local ax, az = f.pole.x - E.x, f.pole.z - E.z
      local bx, bz = T.x - E.x, T.z - E.z
      local ang = math.deg(math.acos((ax * bx + az * bz) / (P.R * P.L)))
      lo, hi = math.min(lo, ang), math.max(hi, ang)
    end
    print(string.format("    (the elbow's angle from %.1f to %.1f degrees)", lo, hi))
    if lo < 30 or hi > 150 then fails = fails + 1; print("    WRONG: the arms come too near straight or folded") end
  end
end
local z = P.figure("inside", "zero", 0.05)
check("the roll round the zero circle (cm)", P.roll(z.pole, z.pts, z.side, true), 0, 1e-6)

print("random polygons (200 with the pole outside, 200 inside):")
math.randomseed(1)
local worst = { outside = 0, inside = 0 }
for k = 1, 400 do
  local inside = k > 200
  local O = { x = 0, z = 0 }
  local cx, cz = inside and 0 or 26, 0
  local rad0 = inside and 24 or 6
  local n = math.random(inside and 5 or 3, 9)   -- (inside, at least five corners: no gap of half a turn, so the pole stays inside)
  -- (corners in order round the middle, the gaps random but adding up to one
  -- turn: a simple polygon, round the pole once when it is inside)
  local gaps, sum = {}, 0
  for i = 1, n do gaps[i] = 0.5 + math.random(); sum = sum + gaps[i] end
  local verts, th = {}, math.random() * 2 * math.pi
  for i = 1, n do
    th = th + 2 * math.pi * gaps[i] / sum
    local rr = rad0 * (0.6 + 0.4 * math.random())
    verts[i] = { x = cx + rr * math.cos(th), z = cz + rr * math.sin(th) }
  end
  -- (dense, along the edges)
  local pts = {}
  for i = 1, n do
    local p, q = verts[i], verts[i % n + 1]
    for t = 0, 0.999, 0.01 do pts[#pts + 1] = { x = p.x + (q.x - p.x) * t, z = p.z + (q.z - p.z) * t } end
  end
  local s = P.roll(O, pts, 1, true)
  local want = P.area(pts)
  local key = inside and "inside" or "outside"   -- (steps of 1% of an edge, summed: within a part in 10^4)
  worst[key] = math.max(worst[key], math.abs(P.reading(s, inside) - want) / math.abs(want))
end
check("the worst reading, pole outside (parts in 10^4)", worst.outside * 1e4, 0, 1)
check("the worst reading, pole inside (parts in 10^4)", worst.inside * 1e4, 0, 1)

print(fails == 0 and "planimeter-test: PASS" or ("planimeter-test: FAIL (" .. fails .. ")"))
