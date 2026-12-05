--
-- checks/ch02.lua -- Ch. 2's results (book/ch02.md) on ch02/lib/models.lua
--
-- spring1D (2.1), spring2D (2.2) and solar_system (2.3), with the book's
-- slider values. Each line says what the book reports and what we get.
-- Then our own 3D models: spring3D, the tetrahedron, planets and lattice.
--
-- DEFINITIONS (printed values): separation = distance between the two
-- bodies; |P| total linear momentum; L angular momentum about the centre of
-- mass; E total energy. "drift" = (mean E over the last tenth of the run -
-- mean E over the first tenth) / |E at the start|: whether energy is
-- conserved. "swing" = (max E - min E) / |E at the start|: how much it
-- moves within each cycle, which the book's integrator always does (about
-- dt x omega). "farthest" = largest distance from the sun; "advances N deg
-- per orbit" = turn of the farthest point between successive orbits.
--
-- Run from the ArtificialPhysics folder (about half a minute):
--   lua5.1 checks/ch02.lua
--

local here = (arg and arg[0] and arg[0]:match("^(.*)[/\\]checks[/\\][^/\\]*$"))
if here then package.path = here .. "/?.lua;" .. package.path
else package.path = "./?.lua;../?.lua;" .. package.path end
local ch = require "ch02.lib.models"

local fails, count = 0, 0
local function check(name, ok, detail)
  count = count + 1
  if not ok then fails = fails + 1 end
  print(string.format("%s %-58s %s", ok and "ok  " or "FAIL", name, detail or ""))
end
local abs, max, min = math.abs, math.max, math.min
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end -- Lua 5.3+ dropped atan2

-- Run a model for `time` units; returns first and last measurements and
-- the extremes of a few monitors.
local function run(m, time, every)
  local n = math.floor(time / m.dt + 0.5)
  local first = ch.measure(m)
  local w = math.max(1, math.floor(n / 10))   -- first and last tenth, for drift
  local ext = { sepMin = math.huge, sepMax = 0, eMin = math.huge, eMax = -math.huge,
                pMax = 0, lMin = math.huge, lMax = -math.huge, speedMax = 0, sepSum = 0, n = 0,
                eHead = 0, nHead = 0, eTail = 0, nTail = 0 }
  for i = 1, n do
    ch.step(m)
    if not every or i % every == 0 or i == n then
      local r = ch.measure(m)
      ext.sepMin, ext.sepMax = min(ext.sepMin, r.sep), max(ext.sepMax, r.sep)
      ext.eMin, ext.eMax = min(ext.eMin, r.e), max(ext.eMax, r.e)
      ext.pMax = max(ext.pMax, r.p)
      ext.lMin, ext.lMax = min(ext.lMin, r.lz), max(ext.lMax, r.lz)
      ext.speedMax = max(ext.speedMax, r.speed2)
      ext.sepSum, ext.n = ext.sepSum + r.sep, ext.n + 1
      if i <= w then ext.eHead, ext.nHead = ext.eHead + r.e, ext.nHead + 1 end
      if i > n - w then ext.eTail, ext.nTail = ext.eTail + r.e, ext.nTail + 1 end
    end
  end
  ext.sepMean = ext.sepSum / ext.n
  -- drift: mean energy over the last tenth against the first, relative to E
  ext.drift = (ext.eTail / ext.nTail - ext.eHead / ext.nHead) / abs(first.e)
  ext.swing = (ext.eMax - ext.eMin) / abs(first.e)
  return first, ch.measure(m), ext
end
local function rel(a, b) return abs(a - b) / max(abs(b), 1e-300) end

print("Ch. 2 checks (" .. _VERSION .. ")")

-------------------------------------------------------------------- 2.1
print("-- 2.1 spring1D (k 10, D 50, dt 0.001)")
do
  local m = ch.spring1D({ seed = 1 })
  local f, l, e = run(m, 20)
  check("momentum stays exactly 0", e.pMax == 0, string.format("max |P| %g", e.pMax))
  check("oscillates symmetrically about D", rel(e.sepMax - 50, 50 - e.sepMin) < 0.01,
        string.format("separation %.3f to %.3f", e.sepMin, e.sepMax))
  check("total energy constant (friction 0, dt 0.001): no drift", abs(e.drift) < 1e-4 and e.swing < 0.01,
        string.format("E %.1f, drift %.1g, swing within a cycle %.2g", f.e, e.drift, e.swing))

  local function period(k)
    local mm = ch.spring1D({ seed = 1, k = k })
    local ups, prev = {}, ch.measure(mm).sep - 50
    for i = 1, 40000 do
      ch.step(mm)
      local cur = ch.measure(mm).sep - 50
      if prev < 0 and cur >= 0 then ups[#ups + 1] = i * mm.dt end
      prev = cur
    end
    return (ups[#ups] - ups[1]) / (#ups - 1)
  end
  local t10, t1 = period(10), period(1)
  check("lower k: slower oscillation (period x sqrt 10)", rel(t1 / t10, math.sqrt(10)) < 0.01,
        string.format("period %.3f at k 10, %.3f at k 1", t10, t1))

  local h = ch.spring1D({ seed = 1, massRatio = 10 })
  local x2a = h.ps[2].x
  local _, l2, e2 = run(h, 10)
  check("mass ratio 10: COM near the heavy mass", abs(l2.cx - h.ps[2].x) < 0.1 * l2.sep,
        string.format("COM %.2f, heavy mass %.2f (moved %.2f), light %.2f", l2.cx, h.ps[2].x, x2a - h.ps[2].x, h.ps[1].x))

  local fm = ch.spring1D({ seed = 1 })
  run(fm, 5)
  fm.law.friction = 0.001
  local f3, l3, e3 = run(fm, 10)
  local _, l4, e4 = run(fm, 2)
  check("friction 0.001 drains energy to 0, separation to D", l4.e < 1e-3 * f3.e and abs(e4.sepMax - 50) < 0.25,
        string.format("E %.3f -> %.2g; separation within %.3f of D", f3.e, l4.e, max(e4.sepMax - 50, 50 - e4.sepMin)))

  local function spread(dt)
    local mm = ch.spring1D({ seed = 1, dt = dt })
    local ff, _, ee = run(mm, 20)
    return (ee.eMax - ee.eMin) / ff.e, ee
  end
  local s1, s2 = spread(0.001), spread(0.01)
  check("larger dt: bigger but small energy fluctuations", s2 > 5 * s1 and s2 < 0.05,
        string.format("swing %.2g at dt 0.001, %.2g at dt 0.01", s1, s2))

  local cm = ch.spring1D({ seed = 1 })
  local fa, la = run(cm, 5)
  ch.setSpring(cm, nil, 60)                  -- D changed mid-run: the system is opened
  local fb, lb, eb = run(cm, 5)
  check("changing D mid-run steps E to a new constant level", rel(fb.e, la.e) > 0.1 and abs(eb.drift) < 1e-4,
        string.format("E %.1f before, %.1f after (drift %.1g)", la.e, fb.e, eb.drift))
end

-------------------------------------------------------------------- 2.2
print("-- 2.2 spring2D (AM 200, mass ratio 10, k 10, D 50, dt 0.001)")
do
  local exceed, detail = 0, {}
  for seed = 1, 5 do
    local m = ch.spring2D({ seed = seed })
    local f, l, e = run(m, 20, 10)
    if seed == 1 then
      check("linear momentum stays 0", e.pMax < 1e-9, string.format("max |P| %.1g", e.pMax))
      check("angular momentum constant", (e.lMax - e.lMin) / abs(f.lz) < 1e-10,
            string.format("L %.1f, spread %.1g", f.lz, (e.lMax - e.lMin) / abs(f.lz)))
      check("mean separation greater than D (centrifugal)", e.sepMean > 50,
            string.format("mean %.1f", e.sepMean))
    end
    if e.sepMax > 100 then exceed = exceed + 1 end
    detail[#detail + 1] = string.format("%.0f", e.sepMax)
  end
  check("separation can exceed 2D = 100", exceed > 0,
        string.format("max separation by seed: %s", table.concat(detail, ", ")))
end

-- spring3D (ours): spring2D with a third axis. Two bodies on a spring move
-- in the fixed plane perpendicular to L, so L must keep its direction too.
-- DEFINITIONS: tilt = largest angle between L and its starting direction;
-- offPlane = largest distance of the light mass from the plane through the
-- centre of mass perpendicular to the starting L.
print("-- spring3D (ours: AM 200, AMz 0 and 120, mass ratio 10, k 10, D 50, dt 0.001)")
do
  local worst = { p = 0, l = 0, tilt = 0, off = 0, drift = 0 }
  local means = {}
  for seed = 1, 5 do
    for _, amz in ipairs({ 0, 120 }) do
      local m = ch.spring3D({ seed = seed, angularMotionZ = amz })
      local f = ch.measure(m)
      local n = math.floor(20 / m.dt + 0.5)
      local sepSum, ns, eHead, eTail = 0, 0, 0, 0
      for i = 1, n do
        ch.step(m)
        if i % 10 == 0 then
          local r = ch.measure(m)
          worst.p = max(worst.p, r.p)
          worst.l = max(worst.l, rel(r.l, f.l))
          local cx = r.ly * f.lz - r.lz * f.ly                -- L x L0 and L . L0
          local cy = r.lz * f.lx - r.lx * f.lz
          local cz = r.lx * f.ly - r.ly * f.lx
          local dot = r.lx * f.lx + r.ly * f.ly + r.lz * f.lz
          worst.tilt = max(worst.tilt, math.deg(atan2(math.sqrt(cx * cx + cy * cy + cz * cz), dot)))
          local q = m.ps[1]
          local off = abs(((q.x - r.cx) * f.lx + (q.y - r.cy) * f.ly + ((q.z or 0) - r.cz) * f.lz) / f.l)
          worst.off = max(worst.off, off)
          sepSum, ns = sepSum + r.sep, ns + 1
          if i <= n / 10 then eHead = eHead + r.e end
          if i > n - n / 10 then eTail = eTail + r.e end
        end
      end
      worst.drift = max(worst.drift, abs(eTail - eHead) / (n / 100) / abs(f.e))
      means[#means + 1] = string.format("%.0f", sepSum / ns)
    end
  end
  check("spring3D: linear momentum stays 0", worst.p < 1e-9, string.format("max |P| %.1g", worst.p))
  check("spring3D: |L| constant and L keeps its direction", worst.l < 1e-10 and worst.tilt < 1e-6,
        string.format("|L| spread %.1g, tilt %.1g degrees", worst.l, worst.tilt))
  check("spring3D: the motion stays in one plane", worst.off < 1e-8,
        string.format("light mass at most %.1g from the plane", worst.off))
  check("spring3D: energy does not drift", worst.drift < 1e-3,
        string.format("largest drift %.1g of E", worst.drift))
  check("spring3D: mean separation greater than D", (function()
    for _, x in ipairs(means) do if tonumber(x) <= 50 then return false end end
    return true end)(), "means by run: " .. table.concat(means, ", "))
end

-------------------------------------------------------------------- 2.3
print("-- 2.3 solar_system (sun 100 at the origin, planet at 15, G 20)")
do
  -- a. Delta-t 0.1: AM 15 / 10 x sun 100 / 95
  local reach = {}
  for _, am in ipairs({ 15, 10 }) do
    for _, ms in ipairs({ 100, 95 }) do
      local m = ch.solar({ angularMotion = am, sunMass = ms, dt = 0.1 })
      local f, l, e = run(m, 400)
      reach[am .. "/" .. ms] = { e.sepMax, e.swing, e.pMax, (e.lMax - e.lMin) / abs(f.lz), e.drift }
    end
  end
  local r = reach
  check("a: AM 15 gives a larger orbit than AM 10", r["15/100"][1] > r["10/100"][1],
        string.format("farthest %.1f vs %.1f", r["15/100"][1], r["10/100"][1]))
  check("a: a lighter sun gives a larger orbit, more so for AM 15",
        r["15/95"][1] > r["15/100"][1] and r["10/95"][1] > r["10/100"][1]
        and r["15/95"][1] - r["15/100"][1] > r["10/95"][1] - r["10/100"][1],
        string.format("AM 15: %.1f -> %.1f; AM 10: %.1f -> %.1f", r["15/100"][1], r["15/95"][1], r["10/100"][1], r["10/95"][1]))
  check("a: momentum 0; L and E steady (no drift)", r["15/100"][3] < 1e-9 and r["15/100"][4] < 1e-10 and abs(r["15/100"][5]) < 0.01,
        string.format("E drift %.1g (swings %.0f%% at closest approach), L spread %.1g",
                      r["15/100"][5], 100 * r["15/100"][2], r["15/100"][4]))

  -- b. Delta-t 0.1: AM 5 escapes; AM 0 is nonsense
  local m5 = ch.solar({ angularMotion = 5, dt = 0.1 })
  local f5, l5 = run(m5, 400)
  check("b: dt 0.1, AM 5: the planet escapes (discretisation error)", l5.sep > 200 and l5.e > 0,
        string.format("E %.1f -> %.1f, distance %.0f", f5.e, l5.e, l5.sep))
  local m0 = ch.solar({ angularMotion = 0, dt = 0.1 })
  local f0, l0 = run(m0, 400)
  check("b: dt 0.1, AM 0: total energy changes radically", rel(l0.e, f0.e) > 1,
        string.format("E %.1f -> %.1f", f0.e, l0.e))

  -- c. Delta-t 0.001: AM 5 fine; AM 0 still wrong (keeps moving left)
  local c5 = ch.solar({ angularMotion = 5, dt = 0.001 })
  local fc5, lc5, ec5 = run(c5, 100, 10)
  check("c: dt 0.001, AM 5: a reasonable orbit, E and L conserved",
        ec5.sepMax < 16 and abs(ec5.drift) < 0.01 and (ec5.lMax - ec5.lMin) / abs(fc5.lz) < 1e-9,
        string.format("distance %.2f to %.2f, E drift %.1g (swings %.0f%% at closest approach)",
                      ec5.sepMin, ec5.sepMax, ec5.drift, 100 * ec5.swing))
  local c0 = ch.solar({ angularMotion = 0, dt = 0.001 })
  local fc0, lc0 = run(c0, 100, 10)
  check("c: dt 0.001, AM 0: still wrong, the planet keeps moving left", c0.ps[2].x < -100,
        string.format("planet at x = %.0f (should stay within 15 of the sun)", c0.ps[2].x))

  -- d. Velocity cap at Delta-t 0.1 (uncapped peak speed about 15)
  local function vcap(am, vmax, perAxis)
    local m = ch.solar({ angularMotion = am, speedMax = vmax, dt = 0.1, speedCapPerAxis = perAxis })
    local f, l, e = run(m, 400)
    return f, l, e
  end
  local fd, ld, ed = run(ch.solar({ dt = 0.1 }), 60)
  local f12, l12, e12 = vcap(15, 12)
  check("d: Vmax 12, AM 15: runs well, slight momentum change", e12.pMax > 1e-6 and e12.pMax < 10 and l12.sep < 3 * ed.sepMax and e12.sepMin > 5,
        string.format("uncapped peak speed %.1f; capped: max |P| %.1f, distance %.0f to %.0f",
                      ed.speedMax, e12.pMax, e12.sepMin, e12.sepMax))
  -- F15: the orbit shrinks to nearly circular, whichever way the cap clips
  local _, _, ea = vcap(15, 12, true)
  local _, l9a, e9a = vcap(15, 9, true)
  check("d: Vmax 12 shrinks the orbit, clipping speed or each component",
        e12.sepMax < 25 and ea.sepMax < 25 and ed.sepMax > 80,
        string.format("uncapped %.0f to %.0f; speed %.1f to %.1f; components %.1f to %.1f (|P| %.1f); Vmax 9 by components ends %.2f away",
                      ed.sepMin, ed.sepMax, e12.sepMin, e12.sepMax, ea.sepMin, ea.sepMax, ea.pMax, l9a.sep))
  local f9, l9, e9 = vcap(15, 9)
  check("d: Vmax 9, AM 15: plunges into the sun and stays", l9.sep < 3 and e9.pMax > 1,
        string.format("ends %.2f from the sun; max |P| %.1f; E %.1f -> %.1f", l9.sep, e9.pMax, f9.e, l9.e))
  local worst = 0
  for _, vm in ipairs({ 12, 9, 1 }) do
    local f, l, e = vcap(0, vm)
    worst = max(worst, e.pMax)
  end
  check("d: AM 0 with any velocity cap: large momentum changes", worst > 1,
        string.format("max |P| %.1f", worst))

  -- e. Force cap Fmax = 1: bound, precessing orbits; AM 0 oscillates 0..15
  local peaks = {}
  for _, am in ipairs({ 9, 4, 1, 0 }) do
    local m = ch.solar({ angularMotion = am, forceMax = 1, dt = 0.1 })
    local f, l, e = run(m, 400)
    peaks[am] = { e.speedMax, e.sepMin, e.sepMax, e.swing, e.pMax, e.drift }
  end
  local allBound, cons = true, true
  for _, am in ipairs({ 9, 4, 1, 0 }) do
    if peaks[am][3] > 120 then allBound = false end
    if abs(peaks[am][6]) > 0.01 or peaks[am][5] > 1e-9 then cons = false end
  end
  check("e: Fmax 1: every orbit stays bound", allBound,
        string.format("farthest: %.0f, %.0f, %.0f, %.0f (AM 9, 4, 1, 0)", peaks[9][3], peaks[4][3], peaks[1][3], peaks[0][3]))
  check("e: energy and momentum conserved well", cons,
        string.format("E spread up to %.2g", max(peaks[9][4], peaks[4][4], peaks[1][4], peaks[0][4])))
  check("e: AM 0: separation oscillates 0 to 15", peaks[0][2] < 0.5 and abs(peaks[0][3] - 15) < 1,
        string.format("%.2f to %.2f", peaks[0][2], peaks[0][3]))
  -- precession: the angle of successive farthest points moves
  local m = ch.solar({ angularMotion = 4, forceMax = 1, dt = 0.1 })
  local angles, prevR, rising = {}, 0, true
  for i = 1, 4000 do
    ch.step(m)
    local p, s = m.ps[2], m.ps[1]
    local rr = math.sqrt((p.x - s.x) ^ 2 + (p.y - s.y) ^ 2)
    if rising and rr < prevR then angles[#angles + 1] = math.deg(atan2(p.y - s.y, p.x - s.x)) end
    rising = rr > prevR
    prevR = rr
  end
  local adv = #angles >= 2 and ((angles[2] - angles[1]) % 360) or 0
  check("e: Fmax 1, AM 4: the orbit precesses (rosette)", #angles >= 2 and adv > 5 and adv < 355,
        string.format("farthest point advances %.0f deg per orbit", adv))
  local bookPeaks = { [0] = 5.6, [1] = 5, [4] = 4, [9] = 9 }
  local okPeaks = true
  for am, bp in pairs(bookPeaks) do if abs(peaks[am][1] - bp) > 0.15 then okPeaks = false end end
  check("e: peak planet speeds as printed (5.6, 5, 4, 9 for AM 0, 1, 4, 9)", okPeaks,
        string.format("%.2f, %.2f, %.2f, %.2f", peaks[0][1], peaks[1][1], peaks[4][1], peaks[9][1]))
end

-- Three truly 3D models (ours; ch02/README.md, FINDINGS F57, F58). "axis
-- angle" = angle between the tetrahedron's chosen principal axis, carried
-- with the body, and L; a "flip" = that angle crossing 90 degrees. "tilt" of
-- a planet's orbit = angle between its angular momentum about the sun and
-- the total L. "strain" = mean |r - rest| / rest over the lattice's springs.
local mon = require "lib.monitors"
local function track(m, time, every, fn)
  local tr = mon.tracker(m.ps, m.law)
  local n = math.floor(time / m.dt + 0.5)
  for i = 1, n do
    ch.step(m)
    if fn and i % every == 0 then fn(m) end
  end
  return tr:drift(), tr
end

print("-- tetrahedron (ours: masses 1-4, k 10, D 50, spin 0.5, tilt 2 deg, dt 0.002)")
do
  local res = {}
  for _, ax in ipairs({ 1, 2, 3 }) do
    local m = ch.tetra({ axis = ax, tilt = 2, spin = 0.5, dt = 0.002 })
    local amax, flips, side = 0, 0, nil
    local d = track(m, 300, 50, function(mm)
      local me = mon.measure(mm.ps, mm.law)
      local x, y, z = ch.bodyAxis(mm)
      local ang = math.deg(math.acos(math.max(-1, math.min(1, (x * me.lx + y * me.ly + z * me.lz) / me.l))))
      amax = max(amax, ang)
      local sd = ang > 90
      if side ~= nil and sd ~= side then flips = flips + 1 end
      side = sd
    end)
    res[ax] = { amax = amax, flips = flips, d = d }
  end
  check("tetrahedron: three different principal moments",
    (function() local m = ch.tetra({}); return m.moments[2] - m.moments[1] > 100 and m.moments[3] - m.moments[2] > 100 end)())
  check("tetrahedron: spin about the smallest and largest axes is steady",
    res[1].amax < 10 and res[3].amax < 10 and res[1].flips == 0 and res[3].flips == 0,
    string.format("axis angle at most %.1f and %.1f deg", res[1].amax, res[3].amax))
  check("tetrahedron: spin about the middle axis flips over (tennis racket)",
    res[2].amax > 170 and res[2].flips >= 2, string.format("%d flips in 300 time units, up to %.0f deg", res[2].flips, res[2].amax))
  local worst = { p = 0, l = 0, e = 0 }
  for ax = 1, 3 do
    local d = res[ax].d
    worst.p, worst.l, worst.e = max(worst.p, d.dp), max(worst.l, d.dl / d.now.l), max(worst.e, abs(d.relE))
  end
  check("tetrahedron: P stays 0, L fixed, E does not drift",
    worst.p < 1e-9 and worst.l < 1e-10 and worst.e < 1e-3,
    string.format("|dP| %.0e, |dL|/|L| %.0e, |dE|/E %.0e", worst.p, worst.l, worst.e))
end

print("-- planets (ours: sun 100, G 20, 4 planets at 15 x 1.8^i, tilts up to 10 deg, dt 0.01)")
do
  local outer = 2 * math.pi * math.sqrt((15 * 1.8 ^ 3) ^ 3 / (20 * 100))
  local worst, okR, iSpan = { l = 0, e = 0 }, true, 0
  for seed = 1, 2 do
    local m = ch.planets({ seed = seed })
    local r0, imin, imax = {}, {}, {}
    for i = 1, 4 do r0[i] = 15 * 1.8 ^ (i - 1); imin[i], imax[i] = 180, 0 end
    local d = track(m, 10 * outer, 200, function(mm)
      local me = mon.measure(mm.ps, mm.law)
      for i = 1, 4 do
        local r, inc = ch.planetOrbit(mm, i, { me.lx, me.ly, me.lz })
        if abs(r / r0[i] - 1) > 0.05 then okR = false end
        imin[i], imax[i] = min(imin[i], inc), max(imax[i], inc)
      end
    end)
    worst.l, worst.e = max(worst.l, d.dl / d.now.l), max(worst.e, abs(d.relE))
    for i = 1, 4 do iSpan = max(iSpan, imax[i] - imin[i]) end
  end
  check("planets (light, 1/1000 of the sun): every orbit within 5% of its radius",
    okR, "10 outer orbits, 2 seeds")
  check("planets: L fixed, E does not drift", worst.l < 1e-10 and worst.e < 1e-3,
    string.format("|dL|/|L| %.0e, |dE|/E %.0e", worst.l, worst.e))
  check("planets: the orbital planes' tilts change (they tug on each other)", iSpan > 0.5,
    string.format("largest change %.1f deg", iSpan))
  local h = ch.planets({ seed = 1, planetMass = 10 })
  local far = 0
  track(h, 10 * outer, 200, function(mm)
    for i = 2, #mm.ps do far = max(far, mon.dist(mm.ps[1], mm.ps[i])) end
  end)
  check("planets: heavy ones (1/10 of the sun) throw one out", far > 5 * 15 * 1.8 ^ 3,
    string.format("farthest %.0f against an outer orbit of %.0f", far, 15 * 1.8 ^ 3))
end

print("-- elliptical planets (ours: the gap and time-step rules, FINDINGS F58)")
do
  -- each planet's farthest / nearest distance from the sun against its
  -- orbit's a (1 + e) and a (1 - e); "held" = within [0.5, 2] of them
  local function excursion(o, outerOrbits)
    o.dt = o.dt or ch.planetsTimeStep(o)
    local m = ch.planets(o)
    local ratio = (o.gap or 1.8) * (1 + o.ecc) / (1 - o.ecc)
    local a = {}
    for i = 1, o.n do a[i] = 15 * ratio ^ (i - 1) end
    local T = 2 * math.pi * math.sqrt(a[o.n] ^ 3 / (20 * 100))
    local n = math.floor(outerOrbits * T / m.dt)
    local outF, inF = 1, 1
    for k = 1, n do
      ch.step(m)
      if k % 100 == 0 then
        for i = 1, o.n do
          local r = mon.dist(m.ps[1], m.ps[i + 1])
          outF = max(outF, r / (a[i] * (1 + o.ecc)))
          inF = min(inF, r / (a[i] * (1 - o.ecc)))
        end
        if outF > 2 or inF < 0.5 then break end
      end
    end
    return outF, inF
  end
  local o1, i1 = excursion({ n = 2, ecc = 0.5, seed = 1 }, 10)
  check("e 0.5, gap 1.8, rule time step: orbits keep their shape",
    o1 < 1.1 and i1 > 0.9, string.format("farthest x%.3f, nearest x%.3f of the orbit's", o1, i1))
  local broke = 0
  for seed = 1, 2 do
    local of, inf = excursion({ n = 3, ecc = 0.5, gap = 1.0, planetMass = 1, seed = seed }, 20)
    if of > 2 or inf < 0.5 then broke = broke + 1 end
  end
  check("e 0.5, orbits touching (gap 1), planets 1/100: they break up", broke == 2,
    string.format("%d of 2 seeds thrown out or dropped in", broke))
  -- one planet at e 0.9: the largest energy swing |E/E0 - 1| over 10 orbits
  local function swing(dt)
    local m = ch.planets({ n = 1, ecc = 0.9, seed = 1, dt = dt })
    local E0, w = mon.measure(m.ps, m.law).e, 0
    local n = math.floor(10 * 2 * math.pi * math.sqrt(15 ^ 3 / 2000) / dt)
    for k = 1, n do
      ch.step(m)
      if k % 10 == 0 then w = max(w, abs(mon.measure(m.ps, m.law).e / E0 - 1)) end
    end
    return w
  end
  local good, bad = swing(ch.planetsTimeStep({ ecc = 0.9 })), swing(0.01)
  check("e 0.9: 50 steps per nearest-point pass keep E within 10%; dt 0.01 does not",
    good < 0.1 and bad > 0.5, string.format("swing %.0f%% at dt %.5f, %.0f%% at dt 0.01", 100 * good,
    ch.planetsTimeStep({ ecc = 0.9 }), 100 * bad))
end

print("-- spring lattice (ours: 3 x 3 x 3 unit masses, spacing 50, k 10, jitter 0.1, spin 0.3, dt 0.002)")
do
  local m = ch.lattice({ seed = 1, dt = 0.002 })
  check("lattice: 126 springs, edges and face diagonals", #m.bonds == 126, string.format("%d springs", #m.bonds))
  local s0 = ch.strain(m)
  local d = track(m, 30)
  check("lattice: rings without friction; P stays 0, L fixed, E does not drift",
    ch.strain(m) > 0.3 * s0 and d.dp < 1e-9 and d.dl / d.now.l < 1e-10 and abs(d.relE) < 1e-3,
    string.format("strain %.3f -> %.3f, |dL|/|L| %.0e, |dE|/E %.0e", s0, ch.strain(m), d.dl / d.now.l, abs(d.relE)))
  local f = ch.lattice({ seed = 1, dt = 0.002, friction = 0.002 })
  track(f, 30)
  check("lattice: with friction it settles into the perfect cube", ch.strain(f) < 1e-6,
    string.format("strain %.3f -> %.1e", s0, ch.strain(f)))
end

if fails == 0 then print(string.format("PASS ch02: %d tests", count))
else print(string.format("FAIL ch02: %d of %d tests failed", fails, count)) end
if not rawget(_G, "v") then os.exit(fails == 0 and 0 or 1) end
