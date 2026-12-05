-- built-capitals.lua: opens built.lua on alphabet-built-data.lua, from bpp's File > Open or Demos
-- menu, with no settings (William, 2026-12-04). The capitals as the alphabet of linkages: the families (Hoecken's slider, Watt's linkage, the arm, four- and six-bars), taking turns, built in layers; keys A-Z a letter, 1 fewest linkages, 2 most exact.
BU_FILE = "alphabet-built-data.lua"
local here
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/LinkagesWrite/" }) do
  local f = io.open(d .. "built.lua", "r")
  if f then f:close(); here = d; break end
end
assert(here, "built-capitals.lua: can't find built.lua")
dofile(here .. "built.lua")
