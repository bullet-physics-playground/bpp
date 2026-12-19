-- astro.lua: the astronomical arguments for setting the tide predictor to a
-- date: each constituent's V0 + u (degrees, at the given moment, Greenwich)
-- and its node factor f, as Schureman's Manual of Harmonic Analysis and
-- Prediction of Tides (1958), the way NOAA predicts. The machine's cranks
-- are set to V0 + u - kappa, and each crank's length is f times the
-- amplitude (Kelvin's operator set both by hand, from tables, each year).
--
--   local astro = dofile(DIR .. "lib/astro.lua")
--   local a = astro.args(2027, 1, 1, 0)       -- (year, month, day, hour UT)
--   a.M2.vu, a.M2.f
--   astro.tide(C, 2027, 1, 1, 0, hours)       -- (the sum, metres, hours after)
--
-- The Moon's and Sun's mean longitudes (s, h), the lunar perigee (p) and
-- node (N), as Meeus's polynomials in Julian centuries from J2000.
local rad, deg = math.rad, math.deg
local sin, cos, tan, atan, acos, sqrt = math.sin, math.cos, math.tan, math.atan, math.acos, math.sqrt
local function atan2(y, x) return math.atan2 and math.atan2(y, x) or math.atan(y, x) end

local M = {}

local function days(y, mo, d, hr)                     -- (days from J2000.0, 2000-01-01 12:00 UT)
  if mo <= 2 then y = y - 1; mo = mo + 12 end
  local A = math.floor(y / 100)
  local B = 2 - A + math.floor(A / 4)
  local jd = math.floor(365.25 * (y + 4716)) + math.floor(30.6001 * (mo + 1)) + d + B - 1524.5 + hr / 24
  return jd - 2451545.0
end

function M.args(y, mo, d, hr)
  local T = days(y, mo, d, hr) / 36525
  local s = 218.3164591 + 481267.88134236 * T - 0.0013268 * T * T
  local h = 280.46645 + 36000.7697489 * T + 0.00030322 * T * T
  local p = 83.3532430 + 4069.0137111 * T - 0.0103238 * T * T
  local N = 125.0445550 - 1934.1361849 * T + 0.0020762 * T * T
  local T0 = 180 + 15 * (hr % 24)                     -- (the mean Sun's hour angle at Greenwich)

  -- the Moon's orbit's inclination to the equator (I), and the angles
  -- nu and xi that its node's turning puts into the lunar arguments
  local w, i = rad(23.452), rad(5.145)
  local Nr = rad(N)
  local I = acos(cos(i) * cos(w) - sin(i) * sin(w) * cos(Nr))
  local e1 = atan(cos(0.5 * (w - i)) / cos(0.5 * (w + i)) * tan(0.5 * Nr)) - 0.5 * Nr
  local e2 = atan(sin(0.5 * (w - i)) / sin(0.5 * (w + i)) * tan(0.5 * Nr)) - 0.5 * Nr
  local nu, xi = e1 - e2, -(e1 + e2)
  local nup = atan2(sin(2 * I) * sin(nu), sin(2 * I) * cos(nu) + 0.3347)                -- (nu')
  local nupp2 = atan2(sin(I) ^ 2 * sin(2 * nu), sin(I) ^ 2 * cos(2 * nu) + 0.0727)       -- (2 nu'')
  local fM2 = cos(0.5 * I) ^ 4 / 0.9154
  local uM2 = deg(2 * xi - 2 * nu)
  -- L2's own: the Moon's perigee, measured from the node's xi
  local P = rad(p) - xi
  local t2 = tan(0.5 * I) ^ 2
  local Ra = 1 / sqrt(1 - 12 * t2 * cos(2 * P) + 36 * t2 * t2)
  local R = deg(atan2(sin(2 * P), 1 / (6 * t2) - cos(2 * P)))

  local A = {}
  local function c(name, V, u, f) A[name] = { vu = (V + u) % 360, f = f } end
  c("M2", 2 * T0 + 2 * h - 2 * s, uM2, fM2)
  c("S2", 2 * T0, 0, 1)
  c("N2", 2 * T0 - 3 * s + 2 * h + p, uM2, fM2)
  c("2N2", 2 * T0 - 4 * s + 2 * h + 2 * p, uM2, fM2)
  c("NU2", 2 * T0 - 3 * s + 4 * h - p, uM2, fM2)
  c("L2", 2 * T0 - s + 2 * h - p + 180, uM2 - R, fM2 / Ra)
  c("K2", 2 * T0 + 2 * h, -deg(nupp2),
    sqrt(0.8965 * sin(I) ^ 4 + 0.6001 * sin(I) ^ 2 * cos(nu * 2) + 0.1006))
  c("K1", T0 + h - 90, -deg(nup), sqrt(0.8965 * sin(2 * I) ^ 2 + 0.6001 * sin(2 * I) * cos(nu) + 0.1006))
  c("O1", T0 - 2 * s + h + 90, deg(2 * xi - nu), sin(I) * cos(0.5 * I) ^ 2 / 0.3800)
  c("P1", T0 - h + 90, 0, 1)
  -- the shallow-water tides (M2's own overtides and its mixings), and the
  -- Sun's seasonal ones
  local VM2, VS2, VN2 = 2 * T0 + 2 * h - 2 * s, 2 * T0, 2 * T0 - 3 * s + 2 * h + p
  c("M4", 2 * VM2, 2 * uM2, fM2 ^ 2)
  c("M6", 3 * VM2, 3 * uM2, fM2 ^ 3)
  c("M8", 4 * VM2, 4 * uM2, fM2 ^ 4)
  c("MS4", VM2 + VS2, uM2, fM2)
  c("MN4", VM2 + VN2, 2 * uM2, fM2 ^ 2)
  c("SA", h, 0, 1)
  c("SSA", 2 * h, 0, 1)
  return A
end

-- Boston's seasonal tides (NOAA's constants), which the machine holds as a
-- level for the days it draws
M.SEASONAL = {
  { name = "SA", amp = 0.049, phase = 136.3, speed = 0.0410686 },
  { name = "SSA", amp = 0.022, phase = 97.5, speed = 0.0821373 },
}

-- the tide by the sum, metres from mean sea level: the constituents C
-- (lib/constituents.lua), the moment (y, mo, d, hr UT) and hours after it.
-- Node factors and V0 + u are held at the moment's, as the machine's are.
function M.tide(C, y, mo, d, hr, hours, A)
  A = A or M.args(y, mo, d, hr)
  local z = 0
  for _, k in ipairs(C) do
    local a = A[k.name]
    z = z + a.f * k.amp * cos(rad(a.vu + k.speed * hours - k.phase))
  end
  return z
end

return M
