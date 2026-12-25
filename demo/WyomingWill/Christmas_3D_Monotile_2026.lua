-- A 3D aperiodic monotile, built up one tile at a time, for ever (Christmas 2026).
--
-- The tile is the "corner pyramid chair": seven 20 mm cubes in a 2x2x2 block with one corner left out, its faces
-- carrying 45-degree pyramids and half pyramids, as many dug in as standing out. It comes in two parts, A (green) and
-- B (red), which together are one tile. Each tile arrives as its two parts, one after the other: A, then B, then the
-- next tile's A, then its B ... The tiles go where the chair's substitution rule puts them: eight tiles make a chair
-- twice the size, eight of those one four times the size, and so on without end, which is why the pattern never
-- repeats. The seed sits in the middle piece of the first big chair, that one in the corner piece of the next, and
-- so on by turns, so the cluster grows on every side and in the end covers any point you name.
--
-- Where each tile goes was worked out from the STL files, not assumed: A and B fit into the whole tile in one way
-- only; the rule below is the one way (of three tried) that eight tiles then fit together and still fit at the next
-- size up; and it was checked with exact arithmetic that the 4096 tiles of the chair 16 times the size overlap
-- nowhere and leave no gap inside.
--
-- What is only for show: how a part flies in. It comes straight in from outside the cluster, and the second part of
-- a tile comes from a side its first part leaves open, but nothing here checks the path against the tiles already
-- there, so a part may pass through a neighbour's pyramid on its way to its seat. Nothing collides: the parts are
-- placed, not simulated, so they stay exactly where the tiling has them.
--
-- What the same arithmetic says about putting it together by hand, with rigid parts and no play between them:
-- no whole tile could be slid straight in beside the first one, which fits its being in two parts. Among the eight
-- tiles of the first big chair, B then A goes in whatever order the tiles come in, but A then B gets no further than
-- five of the eight: with A seated, the neighbours hold B out. And the 64 tiles of the second chair cannot be
-- finished one part at a time in any order: take away every part that can be drawn straight out and 84 of the 128
-- remain, each held on all sides by the others, so none of them could have gone in last. FIRST below says which
-- part of a tile goes first here.
--
-- Sliders: PartsPerSecond (how fast the parts arrive), Orbit (the camera circles and backs away as the cluster
-- grows; turn it off to look around yourself). The status bar counts the tiles.
--
-- MONOTILE_TILES=n in the environment stops after n tiles (for tests); otherwise it never stops, though past a few
-- thousand tiles the picture slows down.

local FIRST = "A"                    -- the part of each tile that goes in first ("A", as asked, or "B")
local COL = { A = "#0b8a2a", B = "#c8141e" }   -- A green, B red
local UNIT = 2.5                     -- the tiling's grid, mm (a cube is 8 of these)
local FRAME = 1 / 60                 -- a frame, s
local FLY = 160                      -- how far out a part starts, mm
local MAX_TILES = tonumber(os.getenv("MONOTILE_TILES") or "")

local DIR = "Christmas_3D_Monotile_2026-meshes/"
for _, dir in ipairs({ DIR, "demo/WyomingWill/" .. DIR }) do
  local f = io.open(dir .. "corner_pyramid_chair_part_A.stl", "r")
  if f then f:close(); DIR = dir; break end
end

v.timeStep = FRAME
v.animationPeriod = math.floor(FRAME * 1000)
v.gravity = btVector3(0, 0, 0)

v:addParam("PartsPerSecond", 2, 0.25, 30, 0.25, "parts added a second (two parts make a tile)")
v:addParam("Orbit", true, "the camera circles the cluster and backs away as it grows")

-- ---------------------------------------------------------------------
-- rotations: 3x3 matrices of 0 and +-1, as rows { a,b,c, d,e,f, g,h,i }
-- ---------------------------------------------------------------------
local known = {}                     -- every matrix made, by its numbers: only a few dozen, so they are shared
local function mul(a, b)
  local c = {}
  for i = 0, 2 do
    for j = 0, 2 do
      c[3 * i + j + 1] = a[3 * i + 1] * b[j + 1] + a[3 * i + 2] * b[j + 4] + a[3 * i + 3] * b[j + 7] + 0   -- (+ 0: no -0)
    end
  end
  local key = table.concat(c, ",")
  known[key] = known[key] or c
  return known[key]
end
local function apply(m, x, y, z)
  return m[1] * x + m[2] * y + m[3] * z, m[4] * x + m[5] * y + m[6] * z, m[7] * x + m[8] * y + m[9] * z
end
local function transpose(m) return { m[1], m[4], m[7], m[2], m[5], m[8], m[3], m[6], m[9] } end
local function quat(m)               -- a rotation matrix as a btQuaternion
  local tr = m[1] + m[5] + m[9]
  local x, y, z, w
  if tr > 0 then
    local s = math.sqrt(tr + 1) * 2
    w, x, y, z = s / 4, (m[8] - m[6]) / s, (m[3] - m[7]) / s, (m[4] - m[2]) / s
  elseif m[1] > m[5] and m[1] > m[9] then
    local s = math.sqrt(1 + m[1] - m[5] - m[9]) * 2
    w, x, y, z = (m[8] - m[6]) / s, s / 4, (m[2] + m[4]) / s, (m[3] + m[7]) / s
  elseif m[5] > m[9] then
    local s = math.sqrt(1 + m[5] - m[1] - m[9]) * 2
    w, x, y, z = (m[3] - m[7]) / s, (m[2] + m[4]) / s, s / 4, (m[6] + m[8]) / s
  else
    local s = math.sqrt(1 + m[9] - m[1] - m[5]) * 2
    w, x, y, z = (m[4] - m[2]) / s, (m[3] + m[7]) / s, (m[6] + m[8]) / s, s / 4
  end
  return btQuaternion(x, y, z, w)
end

-- ---------------------------------------------------------------------
-- the tile
--
-- Its own frame: the 2x2x2 block of cubes is 0..40 mm on each axis, and the cube left out is the one at x 0..20,
-- y 20..40, z 20..40. Each STL lies in the file as it would on a printer's bed; PART says how it turns (rot) and
-- shifts (at, mm) into the tile's frame. open lists the grid directions along which the part slides clear of the
-- tile's other part.
-- ---------------------------------------------------------------------
local S = math.sqrt(0.5)
local PART = {
  A = { file = "corner_pyramid_chair_part_A.stl",
        rot = { -1, 0, 0, 0, 1, 0, 0, 0, -1 }, at = { 10, 20, 20 },
        open = { { 1, 1, 1 }, { 1, 1, 0 }, { 1, 0, 1 }, { 1, 0, 0 }, { 0, 1, 1 }, { 0, 1, 0 }, { 0, 0, 1 } } },
  B = { file = "corner_pyramid_chair_part_B.stl",
        rot = { 0.5, 0.5, S, 0.5, 0.5, -S, -S, S, 0 }, at = { 17.5 - 5 * S, 37.5 - 5 * S, 25 + 5 * S },
        open = { { -1, -1, -1 }, { -1, -1, 0 }, { -1, 0, -1 }, { -1, 0, 0 }, { 0, -1, -1 }, { 0, -1, 0 }, { 0, 0, -1 } } },
}
-- (corner_pyramid_chair_whole.stl, the tile in one piece, is what A and B were fitted into; it is not drawn. It
-- goes into the same frame turned by { S,0,-S, 0,1,0, S,0,S } and shifted by { 35, 20, -5 }.)
local CENTRE = { 150 / 7, 130 / 7, 130 / 7 }   -- the tile's centre of volume in its frame, mm

-- ---------------------------------------------------------------------
-- the substitution rule: the eight tiles of a chair twice the size, each as a rotation and a shift (in grid units)
-- of the tile's frame. The same eight, their shifts doubled each time, put eight big chairs into the next.
-- 1 is the piece in the middle, 2 the piece in the corner opposite the notch.
-- ---------------------------------------------------------------------
local RULE = {
  { { 1, 0, 0, 0, 1, 0, 0, 0, 1 },    { 8, 8, 8 } },
  { { 1, 0, 0, 0, 1, 0, 0, 0, 1 },    { 16, 0, 0 } },
  { { -1, 0, 0, 0, 1, 0, 0, 0, -1 },  { 16, 0, 32 } },
  { { 1, 0, 0, 0, 0, 1, 0, -1, 0 },   { 16, 0, 32 } },
  { { 0, 1, 0, -1, 0, 0, 0, 0, 1 },   { 0, 16, 0 } },
  { { 0, -1, 0, 0, 0, -1, 1, 0, 0 },  { 32, 32, 16 } },
  { { 0, 0, 1, 1, 0, 0, 0, 1, 0 },    { 0, 16, 0 } },
  { { 0, 0, -1, 0, -1, 0, -1, 0, 0 }, { 32, 32, 16 } },
}

-- a placement is { rotation, x, y, z }: turn the tile, then shift it
local function compose(g, p)         -- p, then g
  local x, y, z = apply(g[1], p[2], p[3], p[4])
  return { mul(g[1], p[1]), x + g[2], y + g[3], z + g[4] }
end
local function inverse(g)
  local t = transpose(g[1])
  local x, y, z = apply(t, g[2], g[3], g[4])
  return { t, -x, -y, -z }
end

-- The tiles, level by level. chair holds the 8^level tiles of the chair built so far, in that chair's own frame;
-- frame takes that frame to the world's, in which the seed tile never moves. more() builds the next chair round
-- the old one and returns the new tiles (7 * 8^level of them), nearest the seed first.
local IDENTITY = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local chair = { { IDENTITY, 0, 0, 0 } }
local frame = { IDENTITY, 0, 0, 0 }
local level = 0
local function distance2(p)          -- from the seed's centre to this tile's, squared, in mm
  local x, y, z = apply(p[1], CENTRE[1], CENTRE[2], CENTRE[3])
  x, y, z = x + UNIT * p[2] - CENTRE[1], y + UNIT * p[3] - CENTRE[2], z + UNIT * p[4] - CENTRE[3]
  return x * x + y * y + z * z
end
local function more()
  local scale = 2 ^ level
  local pieces = {}
  for i, r in ipairs(RULE) do pieces[i] = { r[1], scale * r[2][1], scale * r[2][2], scale * r[2][3] } end
  local old = (level % 2 == 0) and 1 or 2      -- the old chair is the middle piece, then the corner piece, by turns
  frame = compose(frame, inverse(pieces[old]))
  local new, bigger = {}, {}
  for i, g in ipairs(pieces) do
    local world = compose(frame, g)
    for _, p in ipairs(chair) do
      bigger[#bigger + 1] = compose(g, p)
      if i ~= old then
        local q = compose(world, p)
        q.d2 = distance2(q)
        new[#new + 1] = q
      end
    end
  end
  chair = bigger
  level = level + 1
  table.sort(new, function(a, b) return a.d2 < b.d2 end)
  return new
end

-- ---------------------------------------------------------------------
-- adding the parts
-- ---------------------------------------------------------------------
local ORDER = FIRST == "B" and { "B", "A" } or { "A", "B" }
local queue = { { IDENTITY, 0, 0, 0, d2 = 0 } }   -- tiles waiting, nearest first; the seed to begin with
local nextTile = 1
local tiles, parts = 0, 0            -- how many are in place or on their way
local radius = 60                    -- the cluster's, mm
local flying = {}                    -- parts on their way: { obj, seat x,y,z, direction x,y,z, t (0 to 1), dt }
local due = 0                        -- parts owed (a fraction builds up each frame)
local pending = nil                  -- the tile now being added, and which of its parts is next

local function addPart(p, name, second)
  local part = PART[name]
  local m = Mesh(DIR .. part.file, 0, false)
  m.col = COL[name]
  m.collides = false                 -- (placed, not simulated: see the top)
  local ax, ay, az = apply(p[1], part.at[1], part.at[2], part.at[3])
  local sx, sy, sz = ax + UNIT * p[2], ay + UNIT * p[3], az + UNIT * p[4]
  -- the way in: from straight outside the cluster; for a tile's second part, the nearest to that of the
  -- directions its first part leaves open
  local cx, cy, cz = apply(p[1], CENTRE[1], CENTRE[2], CENTRE[3])
  local ox, oy, oz = cx + UNIT * p[2] - CENTRE[1], cy + UNIT * p[3] - CENTRE[2], cz + UNIT * p[4] - CENTRE[3]
  local len = math.sqrt(ox * ox + oy * oy + oz * oz)
  if len < 1 then ox, oy, oz, len = 0, 1, 0, 1 end
  local dx, dy, dz = ox / len, oy / len, oz / len
  if second then
    local best = -2
    for _, o in ipairs(part.open) do
      local x, y, z = apply(p[1], o[1], o[2], o[3])
      local n = math.sqrt(x * x + y * y + z * z)
      local dot = (x * ox + y * oy + z * oz) / (n * len)
      if dot > best then best, dx, dy, dz = dot, x / n, y / n, z / n end
    end
  end
  m.trans = btTransform(quat(mul(p[1], part.rot)), btVector3(sx + FLY * dx, sy + FLY * dy, sz + FLY * dz))
  v:add(m)
  local rate = v:getParam("PartsPerSecond")
  flying[#flying + 1] = { obj = m, sx, sy, sz, dx, dy, dz, t = 0, dt = rate * FRAME / 0.9 }
  parts = parts + 1
end

local function addNext()             -- the next part: false when MONOTILE_TILES has been reached
  if not pending then
    if MAX_TILES and tiles >= MAX_TILES then return false end
    if nextTile > #queue then queue, nextTile = more(), 1 end
    pending = { tile = queue[nextTile], n = 1 }
    queue[nextTile] = false          -- (let go of it: the object keeps what it needs)
    nextTile = nextTile + 1
    tiles = tiles + 1
    radius = math.max(radius, math.sqrt(pending.tile.d2) + 60)
  end
  addPart(pending.tile, ORDER[pending.n], pending.n == 2)
  pending.n = pending.n + 1
  if pending.n > 2 then pending = nil end
  return true
end

-- ---------------------------------------------------------------------
-- the camera: looks at the seed, circles, and backs away as the cluster grows
-- ---------------------------------------------------------------------
local angle, camR = 0.6, 400
local function camera()
  angle = angle + 0.12 * FRAME
  camR = camR + (3.2 * radius + 160 - camR) * 0.02
  local c = CENTRE
  v.cam:setUpVector(btVector3(0, 1, 0), true)
  v.cam.pos = btVector3(c[1] + camR * math.cos(angle), c[2] + 0.45 * camR, c[3] + camR * math.sin(angle))
  v.cam.look = btVector3(c[1], c[2], c[3])
end
camera()

v:preSim(function(N)
  -- parts on their way: ease in to the seat
  local n = 0
  for _, f in ipairs(flying) do
    f.t = math.min(1, f.t + f.dt)
    local out = FLY * (1 - f.t) ^ 3
    f.obj.pos = btVector3(f[1] + out * f[4], f[2] + out * f[5], f[3] + out * f[6])
    if f.t < 1 then n = n + 1; flying[n] = f end
  end
  for i = #flying, n + 1, -1 do flying[i] = nil end

  due = math.min(due + v:getParam("PartsPerSecond") * FRAME, 4)
  while due >= 1 do
    due = due - 1
    if not addNext() then due = 0 end
  end

  if v:getParam("Orbit") then camera() end
  v.statusText = string.format("%d tiles (%d parts), on the way to a chair of %d", tiles, parts, 8 ^ level)
end)

due = 1                              -- the seed's first part at once
