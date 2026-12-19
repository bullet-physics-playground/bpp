-- noaa-test.lua: does the sum of Boston's ten constituents (lib/constituents.lua),
-- set to the date by lib/astro.lua, give NOAA's predictions? NOAA's own
-- (station 8443970, metres from mean sea level, GMT; theirs sum 37
-- constituents) for 1 to 3 January 2027 are in noaa-boston-2027-01-01.csv
-- (hourly) and noaa-hilo-2027-01-01.csv (highs and lows), from
-- api.tidesandcurrents.noaa.gov.
--
-- Plain Lua, from this folder:   lua tests/noaa-test.lua
-- NT_ADD ("M4,M6": those added to the ten: M4 M6 M8 MS4 MN4 SA SSA).
-- Prints the hourly heights' RMS difference and largest, and each high and
-- low against NOAA's, in minutes and cm (of the sea).
local DIR = (arg and arg[0] or ""):match("^(.-)tests/[^/]*$") or ""
local C = dofile(DIR .. "lib/constituents.lua")
-- NT_ADD="M4,M6": more of Boston's constituents, beyond the machine's ten
-- (NOAA's harmonic constants for 8443970: amplitude m, phase GMT, speed)
local MORE = {
  M4 = { amp = 0.023, phase = 29.0, speed = 57.96821 },
  M6 = { amp = 0.029, phase = 281.3, speed = 86.95232 },
  M8 = { amp = 0.006, phase = 241.3, speed = 115.93642 },
  MS4 = { amp = 0.009, phase = 74.0, speed = 58.984104 },
  MN4 = { amp = 0.011, phase = 13.7, speed = 57.423832 },
  SA = { amp = 0.049, phase = 136.3, speed = 0.0410686 },
  SSA = { amp = 0.022, phase = 97.5, speed = 0.0821373 },
}
for n in (os.getenv("NT_ADD") or ""):gmatch("[^,]+") do
  local k = assert(MORE[n], "noaa test: no constituent " .. n)
  C[#C + 1] = { name = n, amp = k.amp, phase = k.phase, speed = k.speed }
end
local astro = dofile(DIR .. "lib/astro.lua")
local A = astro.args(2027, 1, 1, 0)
for _, k in ipairs(C) do print(string.format("ARGS %-4s V0+u %6.1f  f %.3f", k.name, A[k.name].vu, A[k.name].f)) end
local function hoursOf(s)
  local d, hh, mm = s:match("^2027%-01%-(%d%d) (%d%d):(%d%d)")
  return (tonumber(d) - 1) * 24 + tonumber(hh) + tonumber(mm) / 60
end
local n, ss, worst = 0, 0, 0
for line in io.lines(DIR .. "tests/noaa-boston-2027-01-01.csv") do
  local t, z = line:match("^(2027[^,]+),%s*([-%d.]+)")
  if t then
    local e = astro.tide(C, 2027, 1, 1, 0, hoursOf(t), A) - tonumber(z)
    n = n + 1; ss = ss + e * e; worst = math.max(worst, math.abs(e))
  end
end
print(string.format("RESULT hourly, %d hours: the sum against NOAA's, RMS %.1f cm, largest %.1f", n, 100 * math.sqrt(ss / n), 100 * worst))
local dts, dzs = {}, {}
for line in io.lines(DIR .. "tests/noaa-hilo-2027-01-01.csv") do
  local t, z, ty = line:match("^(2027[^,]+),%s*([-%d.]+),%s*(%a)")
  if t then
    local h0 = hoursOf(t)
    local best, bz = h0, nil                         -- (the sum's own high or low, within an hour and a half)
    for m = -90, 90 do
      local h = h0 + m / 60
      local zz = astro.tide(C, 2027, 1, 1, 0, h, A)
      if bz == nil or (ty == "H" and zz > bz) or (ty == "L" and zz < bz) then best, bz = h, zz end
    end
    dts[#dts + 1] = (best - h0) * 60; dzs[#dzs + 1] = 100 * (bz - tonumber(z))
    print(string.format("HILO %s %s  NOAA %+.3f m  sum %+.3f m  %+4.0f min  %+5.1f cm", t, ty, tonumber(z), bz, (best - h0) * 60, 100 * (bz - tonumber(z))))
  end
end
local function rms(t) local s = 0 for _, x in ipairs(t) do s = s + x * x end return math.sqrt(s / #t) end
print(string.format("RESULT highs and lows: times RMS %.0f min, heights RMS %.1f cm", rms(dts), rms(dzs)))
