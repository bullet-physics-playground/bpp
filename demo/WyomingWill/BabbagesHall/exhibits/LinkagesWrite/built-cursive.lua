-- built-cursive.lua: opens built.lua on cursive-built-data.lua, from bpp's File > Open or Demos
-- menu, with no settings (William, 2026-12-04). The cursive letters as the alphabet of linkages, taking turns, built in layers; keys A-Z a letter (lowercase), 1 fewest linkages, 2 most exact.
BU_FILE = "cursive-built-data.lua"
local here
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/LinkagesWrite/" }) do
  local f = io.open(d .. "built.lua", "r")
  if f then f:close(); here = d; break end
end
assert(here, "built-cursive.lua: can't find built.lua")
dofile(here .. "built.lua")
