-- ball-disk-test.lua -- every problem's exact reading against Simpson's
-- sum, and its ball kept within the travel (run from this folder: lua
-- ball-disk-test.lua)
local M = dofile("ball-disk.lua")
local bad = 0
for _, w in ipairs(M.ORDER) do
  for _, p in ipairs(M.WAYS[w].problems) do
    local s = M.integral(p, p.n, 2000)
    local lo, hi, dmax = 1e9, -1e9, 0
    for k = 0, 1000 do
      local x = p.n * k / 1000
      lo, hi = math.min(lo, p.y(x)), math.max(hi, p.y(x))
      -- (the derivative against a difference)
      local e = 1e-5
      local d = (p.y(math.min(p.n, x + e)) - p.y(math.max(0, x - e))) / (math.min(p.n, x + e) - math.max(0, x - e))
      dmax = math.max(dmax, math.abs(d - p.dy(x)))
    end
    local ok = math.abs(s - p.exact) < 1e-6 and lo >= -M.Y_MAX and hi <= M.Y_MAX and dmax < 1e-4
    if not ok then bad = bad + 1 end
    print(string.format("%-9s %-24s exact %8.4f  Simpson %8.4f  y from %5.2f to %5.2f  %s", w, p.label, p.exact, s, lo, hi, ok and "ok" or "WRONG"))
  end
end
print(bad == 0 and "all right" or (bad .. " wrong"))
os.exit(bad == 0 and 0 or 1)
