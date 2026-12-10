--
-- text-sizes.lua -- the backboards' lettering as an exhibit is first seen
-- (Babbage's Hall). tools/text-sizes.py runs it; on its own, from bpp's top
-- folder:
--   TS_EXHIBIT=demo/WyomingWill/BabbagesHall/exhibits/Planimeter/planimeter.lua \
--     build/release/bpp -f demo/WyomingWill/BabbagesHall/tools/text-sizes.lua -n 1
--
-- It loads the exhibit (its own way, from the environment), keeping every
-- Cube made as it loads, and prints one line for each that carries a
-- picture from a slate/ folder: the picture, the tile's size and where it
-- is (its middle, and its up and right in the world), then the camera the
-- exhibit set. text-sizes.py finds how tall the letters are in each
-- picture and how tall that is on the screen, from that camera.
--
local path = assert(os.getenv("TS_EXHIBIT"), "text-sizes: set TS_EXHIBIT to an exhibit's .lua")
local tiles = {}
local realCube = Cube
Cube = function(w, h, d, m)
  local o = realCube(w, h, d, m)
  tiles[#tiles + 1] = { o = o, w = w, h = h, d = d }
  return o
end
dofile(path)
Cube = realCube

local function rot(q, x, y, z)
  -- (q applied to the vector x, y, z)
  local th = q:getAngle()
  if th < 1e-9 then return x, y, z end
  local k = q:getAxis()
  local c, s = math.cos(th), math.sin(th)
  local kx, ky, kz = k.y * z - k.z * y, k.z * x - k.x * z, k.x * y - k.y * x
  local kd = k.x * x + k.y * y + k.z * z
  return x * c + kx * s + k.x * kd * (1 - c), y * c + ky * s + k.y * kd * (1 - c), z * c + kz * s + k.z * kd * (1 - c)
end
for _, t in ipairs(tiles) do
  local ok, tex = pcall(function() return t.o.tex end)
  if ok and type(tex) == "string" and tex:find("slate/", 1, true) then
    local b = t.o.body   -- (btTransform has no getOrigin in bpp's Lua: the tile's body has its place)
    local c, q = b:getCenterOfMassPosition(), b:getCenterOfMassTransform():getRotation()
    local ux, uy, uz = rot(q, 0, 1, 0)
    local rx, ry, rz = rot(q, 1, 0, 0)
    print(string.format("TILE %s %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f", tex, t.w, t.h,
      c.x, c.y, c.z, ux, uy, uz, rx, ry, rz))
  end
end
local cam = v.cam
local p, l = cam.pos, cam.look
local fov = math.pi / 4
pcall(function() fov = cam:getFieldOfView() end)
print(string.format("CAMERA %.4f %.4f %.4f %.4f %.4f %.4f %.5f", p.x, p.y, p.z, l.x, l.y, l.z, fov))
