-- equations.lua: what the Differential Analyser is set up to solve, one per
-- way of the exhibit: how its gear bed is joined (lib/machine.lua's bed),
-- where the balls and pen start, and the exact answer to judge it by.
--
-- x is the equation's own variable: the discs' turning times the screw's
-- 1 cm a turn over the cylinder's 1 cm radius, so 2 pi of it is a little over
-- six turns of the discs. ball(x) gives the balls' exact places, cm; pen(x)
-- the pen's, across and up, in the carriages' cm; done(x, b1, b2) says when
-- the run ends (nil: it goes on). tour: how far the tour runs, in x; ends:
-- the machine has nowhere to go past it (Space then runs it back); both:
-- from the start it may run out either way, in turn. lead: the
-- frontlash units' (cm). slate(DA, px, py): x, y and y' to show; exact(x):
-- y. led, gives: what leads each ball, what each cylinder gives (for the
-- hover). tol: how far (cm) the pen may stray from the exact answer on the tour.
local E = {}
local exp, cos, sin = math.exp, math.cos, math.sin
local function cosh(x) return (exp(x) + exp(-x)) / 2 end
local function sinh(x) return (exp(x) - exp(-x)) / 2 end

E.circle = {
  title = "y'' = -y", bed = { across = -1 }, lead = 0.022,
  ball = function(x) return 4 * cos(x), 4 * sin(x) end,
  pen = function(x) return -4 * sin(x), 4 * cos(x) end,
  slate = function(DA, px, py) return DA.x, py, px end, exact = function(x) return 4 * cos(x) end,
  plot = "phase", tour = 4 * math.pi,
  led = { "y", "y'" }, gives = { "y', backwards", "y" },
}
E.runaway = {
  title = "y'' = y",
  bed = { screw = { { "B", 1 }, { "A", 1 } }, start = { 1, 0 } }, lead = 0.022,
  ball = function(x) return cosh(x), -sinh(x) end,
  pen = function(x) return sinh(x), cosh(x) end,
  slate = function(DA, px, py) return DA.x, py, px end, exact = function(x) return cosh(x) end,
  plot = "phase", tour = 2.29, ends = true, both = true, tol = 0.3,
  led = { "y", "y'" }, gives = { "y'", "y" },
}
E.faster = {                    -- (both screws 2 cm a turn: twice as fast; the pen's across thread
  title = "y'' = -4y",          --  3 cm, so it draws y' at its true size against y: an ellipse)
  bed = { lead = { 2, 2 }, plead = { 3, 1.5 }, pen = { 0, 2 }, across = -1 }, lead = 0.04,
  ball = function(x) return 4 * cos(2 * x), 4 * sin(2 * x) end,
  pen = function(x) return -4 * sin(2 * x), 2 * cos(2 * x) end,
  slate = function(DA, px, py) return DA.x, 2 * py, 2 * px end, exact = function(x) return 4 * cos(2 * x) end,
  plot = "phase", tour = 2 * math.pi, tol = 0.4,
  led = { "y", "y'" }, gives = { "y', backwards", "y" },
}
local K = 0.25                  -- (the ring gear 8 times the pinion: k = 2 / 8)
local W = math.sqrt(1 - K * K / 4)
E.damped = {
  title = "y'' = -y - k y'",
  bed = { across = 1, damp = 2 / K, screw = { { "B", 1 }, { "A", 1 } } }, lead = 0.022,
  ball = function(x) local e = 4 * exp(-K * x / 2); return e * (cos(W * x) + K / (2 * W) * sin(W * x)), e / W * sin(W * x) end,
  pen = function(x) local e = 4 * exp(-K * x / 2); return -e / W * sin(W * x), e * (cos(W * x) + K / (2 * W) * sin(W * x)) end,
  slate = function(DA, px, py) return DA.x, py, px end,
  exact = function(x) return 4 * exp(-K * x / 2) * (cos(W * x) + K / (2 * W) * sin(W * x)) end,
  plot = "phase", tour = 4 * math.pi, tol = 0.2,
  led = { "y", "y'" }, gives = { "y', backwards", "y" },
}
local G, V0 = 1.7, 5.5
E.falling = {
  title = "y'' = -g",
  bed = { screw = { nil, { "A", 1 } }, start = { G, V0 }, pen = { -V0, -4.5 }, up = -1 }, lead = 0.022,
  ball = function(x) return G, V0 - G * x end,
  pen = function(x) return -V0 + G * x, -4.5 + V0 * x - G * x * x / 2 end,
  slate = function(DA, px, py) return DA.x, py + 4.5, DA.ball(2) end, exact = function(x) return V0 * x - G * x * x / 2 end,
  plot = "time", tour = 2 * V0 / G, ends = true, tol = 0.45, x0 = -V0, y0 = -4.5, xs = G,
  led = { "g (clamped)", "the velocity, y'" }, gives = { "x times g", "the height, y" },
}
local Y0, R = 5, 3
E.decay = {
  title = "y' = -y",
  bed = { out = { "B", "A" }, screw = { { "B", 1 }, nil }, start = { Y0, R }, pen = { -4.5, Y0 - 2.5 } }, lead = 0.022,
  ball = function(x) return Y0 * exp(-x), R end,
  pen = function(x) return -4.5 + R * x, Y0 * exp(-x) - 2.5 end,
  slate = function(DA, px, py) return DA.x, py + 2.5, -(py + 2.5) end, exact = function(x) return Y0 * exp(-x) end,
  plot = "time", tour = 3, ends = true, tol = 0.1, x0 = -4.5, y0 = -2.5, xs = R,
  led = { "y", "nothing (clamped)" }, gives = { "y's fall", "x" },
}
return E
