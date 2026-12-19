-- paper-test.lua: the whole tide predictor set to a date and drawing on its
-- paper (lib/machine.lua, lib/astro.lua). Does it draw NOAA's tide?
--
-- Set to 0h UT on 1 January 2027 (twelve cranks and the season's level),
-- the hand turns three days of tides (72
-- tide hours: 30 s at 0.2 turns a second), the pen marking the moving
-- paper. At each whole tide hour the sea the pen shows (metres, from where
-- it would be with every pulley at its crank's height) against (1) the sum
-- of the twelve and the season's level as set (lib/astro.lua's, the machine's own sum) and (2) NOAA's
-- prediction (tests/noaa-boston-2027-01-01.csv: theirs sums 37). Then each
-- RMS and largest, in cm of the sea and of the pen; and the highs and lows
-- the pen drew against NOAA's, in minutes and cm.
--
-- From the top folder (-n counts 2 s of settling and the hand's start):
--   build/release/bpp -f demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/tests/paper-test.lua -n 2040
-- PT_TURNS (0.2), PT_HZ (1200), PT_IT (50), PT_HOURS (72), PT_CM (the
-- paper's cm a tide hour, 1).
local common = require "common"
local function num(k, d) return tonumber(os.getenv(k) or "") or d end
local DIR
for _, d in ipairs({ "", "../", "demo/WyomingWill/BabbagesHall/exhibits/TidePredictor/" }) do
  local f = io.open(d .. "lib/machine.lua", "r")
  if f then f:close(); DIR = d; break end
end
assert(DIR, "paper test: can't find lib/machine.lua")
local SUB = num("PT_HZ", 1200)
local STEP = 1 / SUB
local NSTEPS = math.floor(SUB / 60 + 0.5)
common.setTiming(STEP, 0, STEP)
pcall(function() v:setSolverIterations(num("PT_IT", 50)) end)
v.gravity = btVector3(0, -981, 0)
local SCALE = 3.1
local MC = dofile(DIR .. "lib/machine.lua")(v, DIR, { scale = SCALE, date = { 2027, 1, 1, 0 } })
MC.paper({ cmPerHour = num("PT_CM", 1) })

-- NOAA's hours
local noaa = {}
for line in io.lines(DIR .. "tests/noaa-boston-2027-01-01.csv") do
  local d, hh, z = line:match("^2027%-01%-(%d%d) (%d%d):00,%s*([-%d.]+)")
  if d then noaa[(tonumber(d) - 1) * 24 + tonumber(hh)] = tonumber(z) end
end
print("PAPER set to 2027-01-01 0h UT:")
for _, col in ipairs(MC.cols) do
  local a = MC.args[col.k.name]
  print(string.format("  %-4s V0+u %6.1f  f %.3f  crank %.2f cm", col.k.name, a.vu, a.f, col.A))
end

local W_MAIN = 2 * math.pi * num("PT_TURNS", 0.2)
local HOURS = num("PT_HOURS", 72)
local SETTLE = 2
local t = 0
local function drive()
  MC.main.hinge:enableAngularMotor(true, W_MAIN * math.max(0, math.min(1, (t - SETTLE) / 0.5)), 200)
  if MC.step then MC.step(STEP) end
end
v:preSim(function()
  for k = 1, NSTEPS - 1 do drive(); v:stepSimulation(STEP, 0, STEP); t = t + STEP end
  drive(); t = t + STEP
end)

local frames, clock0 = 0, os.clock()
local F0 = math.floor(SETTLE * 60 + 0.5)
local nextH, eSum, eNoaa, done, trace = 1, {}, {}, false, {}
local function stats(es)
  local n, ss, worst = 0, 0, 0
  for _, e in ipairs(es) do n = n + 1; ss = ss + e * e; worst = math.max(worst, math.abs(e)) end
  return n > 0 and math.sqrt(ss / n) or 0, worst
end
v:postSim(function()
  frames = frames + 1
  for _, s in ipairs(MC.GR.shafts) do s.track() end
  if frames == F0 + 20 then MC.mainSense = MC.main.turns() >= 0 and 1 or -1 end
  if frames < F0 + 20 then return end
  MC.paperFrame()
  local h = MC.hours()
  trace[#trace + 1] = { h, MC.level() }
  if done or h < nextH then return end
  local lv, sum = MC.level(), MC.sea(h)                            -- (at h, just past the whole hour)
  local es = 100 * (lv - sum)
  eSum[#eSum + 1] = es
  local line = string.format("PAPER hour %5.2f  pen %+6.3f m  sum %+6.3f (%+5.1f cm)", h, lv, sum, es)
  if noaa[nextH] then
    local z = noaa[nextH] + (MC.sea(h) - MC.sea(nextH))            -- (NOAA's, carried on from the whole hour as the sum moves)
    local en = 100 * (lv - z)
    eNoaa[#eNoaa + 1] = en
    line = line .. string.format("  NOAA %+6.3f (%+5.1f cm)", noaa[nextH], en)
  end
  print(line)
  nextH = nextH + 1
  if nextH > HOURS then
    done = true
    local sr, sw = stats(eSum)
    local nr, nw = stats(eNoaa)
    -- the highs and lows the pen drew: a parabola through its line within
    -- 40 minutes of its highest (lowest) near each of NOAA's
    local dts, dzs = {}, {}
    for line in io.lines(DIR .. "tests/noaa-hilo-2027-01-01.csv") do
      local d, hh, mm, z, ty = line:match("^2027%-01%-(%d%d) (%d%d):(%d%d),%s*([-%d.]+),%s*(%a)")
      if d then
        local h0 = (tonumber(d) - 1) * 24 + tonumber(hh) + tonumber(mm) / 60
        local sg = (ty == "H") and 1 or -1
        local bi
        for i, p in ipairs(trace) do
          if math.abs(p[1] - h0) < 1.5 and (not bi or sg * p[2] > sg * trace[bi][2]) then bi = i end
        end
        if bi and trace[bi][1] > 0.5 and trace[bi][1] < HOURS - 0.5 then
          local hb = trace[bi][1]
          local S = { 0, 0, 0, 0, 0, 0, 0 }                          -- (sums for a least-squares parabola in x = h - hb)
          for _, p in ipairs(trace) do
            local x = p[1] - hb
            if math.abs(x) < 0.67 then
              S[1] = S[1] + 1; S[2] = S[2] + x; S[3] = S[3] + x * x; S[4] = S[4] + x ^ 3; S[5] = S[5] + x ^ 4
              S[6] = S[6] + p[2]; S[7] = S[7] + x * p[2]; S.x2y = (S.x2y or 0) + x * x * p[2]
            end
          end
          local function det3(a, b, c, d, e, f, g, h, i) return a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g) end
          local D = det3(S[5], S[4], S[3], S[4], S[3], S[2], S[3], S[2], S[1])
          local A = det3(S.x2y, S[4], S[3], S[7], S[3], S[2], S[6], S[2], S[1]) / D
          local B = det3(S[5], S.x2y, S[3], S[4], S[7], S[2], S[3], S[6], S[1]) / D
          local Cc = det3(S[5], S[4], S.x2y, S[4], S[3], S[7], S[3], S[2], S[6]) / D
          local xm = -B / (2 * A)
          local zm = Cc - B * B / (4 * A)
          local dt, dz = (hb + xm - h0) * 60, 100 * (zm - tonumber(z))
          dts[#dts + 1] = dt; dzs[#dzs + 1] = dz
          print(string.format("HILO %s %s:%s %s  NOAA %+.3f m  pen %+.3f m  %+4.0f min  %+5.1f cm", d, hh, mm, ty, tonumber(z), zm, dt, dz))
        end
      end
    end
    print(string.format("RESULT highs and lows the pen drew: %d, times RMS %.0f min against NOAA's, heights RMS %.1f cm", #dts, stats(dts), stats(dzs)))
    print(string.format("RESULT paper, %d hours, %d dots on the paper: the pen against the sum RMS %.1f cm of sea (%.2f on the pen), largest %.1f; against NOAA RMS %.1f cm (%.2f on the pen), largest %.1f; %.1f s of computing",
      #eSum, #MC.P.dots, sr, sr * 2 * SCALE / 100, sw, nr, nr * 2 * SCALE / 100, nw, os.clock() - clock0))
  end
end)
