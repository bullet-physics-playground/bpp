--
-- slate-sign.lua -- a slate on a stand beside an exhibit: tiles of chalk
-- pictures (labels, a line of what is happening) and rows of glyphs (the
-- numbers), placed on its face wherever and however it stands (Babbage's
-- Hall). The Differential's and the Pascaline's use it; the older slates
-- each have their own copy of the same few things.
--
--   local SIGN = dofile(DIR .. "../../lib/slate-sign.lua")
--   local s = SIGN.new{ at = btVector3(...), turn = 20, lean = 25,
--                       w = 14, h = 9, pic = function(name) return ... end }
--   s.tile(w, h, x, y, name)        a picture, its middle x across and y up the face
--   local r = s.glyphs(n, x, y, gw, gn, gh)   a row of n glyphs from x, y its middle
--   s.number(r, "12.00")            a row shows a text (digits, ".", "-", "+", " ")
--   s.show(t, name)                 a tile's picture (held: s.hold(t), lib/sign-words.lua)
--   s.tick()                        every frame (v:postSim): the held words
--
-- at: the face's bottom middle, on its stand; turn: degrees about the
-- vertical, toward +x (its face starts facing +z); lean: degrees back. Its
-- board and frame are cubes, the stand two posts (the exhibit's, not
-- printed). Glyph pictures: g-0 .. g-9, g-point, g-minus, g-plus, g-blank.
-- The tiles are sheets (0.0005 thick: a thicker tile's lit top edge shows
-- as dashes) and cast no shadows; each tile it makes is in s.tiles.
--
local M = {}

local function rot(q, v)
  local th = q:getAngle()
  if th < 1e-9 then return btVector3(v.x, v.y, v.z) end
  local k = q:getAxis()
  local c, s = math.cos(th), math.sin(th)
  local kx, ky, kz = k.y * v.z - k.z * v.y, k.z * v.x - k.x * v.z, k.x * v.y - k.y * v.x
  local kd = k.x * v.x + k.y * v.y + k.z * v.z
  return btVector3(v.x * c + kx * s + k.x * kd * (1 - c), v.y * c + ky * s + k.y * kd * (1 - c), v.z * c + kz * s + k.z * kd * (1 - c))
end

function M.new(o)
  local s = { tiles = {} }
  local q = btQuaternion(btVector3(0, 1, 0), math.rad(o.turn or 0)) * btQuaternion(btVector3(1, 0, 0), math.rad(-(o.lean or 0)))
  s.q = q
  local function at(x, y, z) return o.at + rot(q, btVector3(x, y, z or 0)) end
  s.at = at
  local HIDE = btTransform(btQuaternion(0, 0, 0, 1), btVector3(0, -200, 0))   -- (under the floor: in the hall it is 100 below the table; at -60 a glyph showed under the table)
  local function noShadow(c) pcall(function() c.castShadow = false end) end

  -- the board, its frame, and the stand (two posts from the floor to its foot)
  local board = Cube(o.w, o.h, 0.6, 0)
  board.col = o.board or "#22282a"; board.collides = false
  v:add(board); noShadow(board)
  board.trans = btTransform(q, at(0, o.h / 2, -0.3))
  local frame = Cube(o.w + 1.2, o.h + 1.2, 0.5, 0)
  frame.col = o.frame or "#6b4a2b"; frame.collides = false
  v:add(frame); noShadow(frame)
  frame.trans = btTransform(q, at(0, o.h / 2, -0.62))
  s.board, s.frame = board, frame
  for _, e in ipairs({ -1, 1 }) do
    local p = at(e * (o.w / 2 - 1.5), 0, -0.9)
    if p.y > 0.05 then
      local post = Cube(0.8, p.y, 0.8, 0)
      post.col = o.frame or "#6b4a2b"; post.collides = false
      v:add(post)
      post.trans = btTransform(btQuaternion(0, 0, 0, 1), btVector3(p.x, p.y / 2, p.z))
    end
  end

  function s.tile(w, h, x, y, name)
    local c = Cube(w, h, 0.0005, 0)
    c.collides = false
    c.tex = o.pic(name)
    v:add(c); noShadow(c)
    c.trans = btTransform(q, at(x, y, 0.01))
    s.tiles[#s.tiles + 1] = c
    return c
  end

  -- words held up (the hall's standard: lib/sign-words.lua); numbers at once
  local shown = {}
  local W = dofile(o.lib .. "sign-words.lua").new(function(t, name) t.tex = o.pic(name) end)
  function s.hold(t) W.hold(t) end
  function s.show(t, name)
    if W.held[t] then W.show(t, name)
    elseif shown[t] ~= name then shown[t] = name; t.tex = o.pic(name) end
  end
  s.tick = W.tick

  -- a row of glyphs: each place has one tile of each glyph, shown or hidden
  local NAMES = { ["."] = "point", ["-"] = "minus", ["+"] = "plus", [" "] = "blank" }
  function s.glyphs(n, x0, y, gw, gn, gh)
    local r = { x0 = x0, y = y, gw = gw, gn = gn, gh = gh, cells = {} }
    for k = 1, n do
      local cell = {}
      for _, ch in ipairs({ "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "-", "+" }) do
        local nm = "g-" .. (NAMES[ch] or ch)
        local c = Cube(ch == "." and gn or gw, gh, 0.0005, 0)
        c.collides = false
        c.tex = o.pic(nm)
        v:add(c); noShadow(c)
        c.trans = HIDE
        cell[ch] = c
      end
      r.cells[k] = cell
    end
    return r
  end
  function s.number(r, text)
    text = text or ""
    local x = r.x0
    for k, cell in ipairs(r.cells) do
      local ch = text:sub(k, k)
      for g, c in pairs(cell) do
        if g == ch then c.trans = btTransform(q, at(x + (g == "." and r.gn or r.gw) / 2, r.y, 0.01)) else c.trans = HIDE end
      end
      x = x + ((ch == ".") and r.gn or r.gw) + 0.03
    end
  end
  return s
end

return M
