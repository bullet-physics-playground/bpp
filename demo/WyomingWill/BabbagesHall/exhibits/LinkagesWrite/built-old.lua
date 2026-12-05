-- built-old.lua: opens built.lua on built-data.lua, from bpp's File > Open or Demos
-- menu, with no settings (William, 2026-12-04). The old exhibit's linkages (linkages-write.lua's), built in layers; keys A-Z a letter, 1 2 3 sloppy, ok, very good; Tab: taking turns, then all at once with straight pens, bent pens, and bent links (shaped).
BU_FILE = "built-data.lua"
local here
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/LinkagesWrite/" }) do
  local f = io.open(d .. "built.lua", "r")
  if f then f:close(); here = d; break end
end
assert(here, "built-old.lua: can't find built.lua")
dofile(here .. "built.lua")
