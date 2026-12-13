--
-- ball-disk.lua (lib) -- Thomson's ball-and-disk integrator: what the hand
-- does in each way, and what the cylinder should read (Babbage's Hall).
-- Loaded by ../ball-disk.lua and by ball-disk-test.lua (plain Lua).
--
-- x is the disc's turns from the start, y the ball's distance from the
-- disc's centre in cm (negative: past the centre, on the other side). The
-- cylinder, 1 cm in radius, turns the integral of y dx: in turns, with x in
-- turns and y in cm (one turn of the disc, the ball 1 cm out, turns it
-- once: the disc's surface under the ball goes 2 pi y, the cylinder's
-- round is 2 pi).
--
-- A problem: y(x) for x from 0 to n, its derivative dy(x) (the carriage's
-- speed, for the hand to lead with), and the integral it should read.
--
local M = {}
M.A = 1.0                 -- the cylinder's radius, cm
M.Y_MAX = 6.0             -- the ball's travel either side of the centre, cm

local pi = math.pi
local function const(c) return function() return c end end

M.WAYS = {
  -- the ball held still at y while the disc turns n times: it reads y x n
  multiply = {
    title = "multiplying",
    problems = {
      { label = "3 x 4", y = const(3), dy = const(0), n = 4, exact = 12 },
      { label = "-2.5 x 2", y = const(-2.5), dy = const(0), n = 2, exact = -5 },
      { label = "5.5 x 1.5", y = const(5.5), dy = const(0), n = 1.5, exact = 8.25 },
      { label = "1.2 x 5", y = const(1.2), dy = const(0), n = 5, exact = 6 },
    } },
  -- the ball led out 2 cm a turn, y = 2x: it reads x squared
  square = {
    title = "squares",
    problems = {
      { label = "3 squared", y = function(x) return 2 * x end, dy = const(2), n = 3, exact = 9 },
      { label = "2.5 squared", y = function(x) return 2 * x end, dy = const(2), n = 2.5, exact = 6.25 },
      { label = "1.5 squared", y = function(x) return 2 * x end, dy = const(2), n = 1.5, exact = 2.25 },
      -- (y = 2x - 5 for five turns: through the centre and out the other side; x^2 - 5x = 0)
      { label = "through the centre", y = function(x) return 2 * x - 5 end, dy = const(2), n = 5, exact = 0 },
    } },
  -- the ball led along a wave, y = 5 sin(pi x / 2): it reads the area under it
  wave = {
    title = "a wave",
    problems = {
      { label = "half a wave", y = function(x) return 5 * math.sin(pi * x / 2) end,
        dy = function(x) return 5 * pi / 2 * math.cos(pi * x / 2) end, n = 2, exact = 20 / pi },
      { label = "a whole wave", y = function(x) return 5 * math.sin(pi * x / 2) end,
        dy = function(x) return 5 * pi / 2 * math.cos(pi * x / 2) end, n = 4, exact = 0 },
      { label = "a quarter, cosine", y = function(x) return 5 * math.cos(pi * x / 2) end,
        dy = function(x) return -5 * pi / 2 * math.sin(pi * x / 2) end, n = 1, exact = 10 / pi },
      { label = "three quarters, cosine", y = function(x) return 5 * math.cos(pi * x / 2) end,
        dy = function(x) return -5 * pi / 2 * math.sin(pi * x / 2) end, n = 3, exact = -10 / pi },
    } },
}
M.ORDER = { "multiply", "square", "wave" }

-- the integral of a problem's y from 0 to x, by Simpson's rule (for the
-- slate's "should read" as the disc turns, and to check the exact values)
function M.integral(p, x, steps)
  steps = steps or 200
  if x == 0 then return 0 end
  local h, s = x / steps, p.y(0) + p.y(x)
  for k = 1, steps - 1 do s = s + (k % 2 == 1 and 4 or 2) * p.y(k * h) end
  return s * h / 3
end

return M
