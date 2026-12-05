-- built-onecrank.lua: opens built.lua on onecrank-built-data.lua, from bpp's File > Open or Demos
-- menu, with no settings (William, 2026-12-04). One crank, several pens on one linkage (15 letters within sloppy), built in layers with bent pens; keys A-Z a letter (those it has), 1 2 3 the level.
BU_FILE = "onecrank-built-data.lua"
local here
for _, d in ipairs({ "", "demo/WyomingWill/BabbagesHall/exhibits/LinkagesWrite/" }) do
  local f = io.open(d .. "built.lua", "r")
  if f then f:close(); here = d; break end
end
assert(here, "built-onecrank.lua: can't find built.lua")
dofile(here .. "built.lua")
