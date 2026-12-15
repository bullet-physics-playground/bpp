-- hall-sounds.lua -- Babbage's Hall: what you hear
--
--   The exhibit you're at: its own sounds, live, from its physics
--     (lib/sounds.lua), at the hall's volume.
--   The machines nearby: each one's own tour, as it sounded, recorded
--     from its sounds' log (tools/make-ambient.py) and cut into short
--     pieces, played one after another while you're within AMB_R of its
--     bay, softer and duller the farther you are. (Only the exhibit you're
--     at runs; the others can't make their sounds live.)
--   The visitors: a soft murmur, everywhere (sounds/murmur-NN.wav).
--
-- bpp can't stop a sound once it plays, so everything continuous comes in
-- pieces of a few seconds that overlap a little: F4 (all sound off) is
-- heard within a piece. The "Hall: sound" slider sets the volume.

local H = {}

local PIECE = 3.0            -- s: a piece of the murmur or of a machine's recording (with 0.25 s fades)
local OVERLAP = 0.25         -- s: each piece starts this long before the last ends
local MURMUR = 0.22          -- the murmur's loudness (of the hall's volume)
local AMB = 0.55             -- a machine's recording, right beside it
local AMB_R = 900            -- cm: heard within this of its bay's middle (two bays along the nave)

local function exists(path)
  local f = io.open(path, "rb")
  if f then f:close(); return true end
  return false
end

-- here: the hall's folder; v: bpp's viewer
function H.new(v, here, volume)
  local h = { v = v, on = true, volume = volume or 0.8, murmur = {}, nextMurmur = 0, sources = {}, seed = 7,
              log = os.getenv("HALL_SOUND_LOG") == "1" }         -- (what plays, on bpp's standard error: the console is the window's)
  local function load(path)
    if not (v.loadSound and exists(path)) then return nil end
    local ok, id = pcall(function() return v:loadSound(path) end)
    if ok and id and id >= 0 then return id end
    return nil
  end
  local function pick(n)
    h.seed = (h.seed * 1103515245 + 12345) % 2147483648
    return 1 + math.floor(h.seed / 2147483648 * n)
  end
  for k = 1, 99 do
    local id = load(string.format("%ssounds/murmur-%02d.wav", here, k))
    if not id then break end
    h.murmur[#h.murmur + 1] = id
  end
  -- a machine's recording: <dir>sounds/ambient-<name>-NN.wav (dir: the
  -- exhibit's folder, as the hall has it), name its way's lectern card
  function h:source(g, dir, name)
    local s = { g = g, pieces = {}, i = 1, next = 0 }
    for k = 1, 999 do
      local id = load(string.format("%ssounds/ambient-%s-%02d.wav", dir, name, k))
      if not id then break end
      s.pieces[#s.pieces + 1] = id
    end
    if #s.pieces > 0 then
      self.sources[#self.sources + 1] = s
      if self.log then io.stderr:write(string.format("HALL SOUND %s: its tour's recording, %d pieces\n", name, #s.pieces)) end
    end
  end
  -- the exhibit's own sounds: only the one you're at, at the hall's volume
  function h:live(g, active, id, level)
    if not self.on or g ~= active then return end
    if self.log then io.stderr:write(string.format("HALL SOUND live %s %.2f\n", g.name, (level or 1) * self.volume)) end
    pcall(function() v:playSound(id, math.min(1, (level or 1) * self.volume)) end)
  end
  -- each frame: t, real seconds; cam, the camera's position; active, the
  -- exhibit you're at (its own recording isn't played: you hear it live)
  function h:frame(t, cam, active)
    if not self.on or self.volume <= 0 then return end
    if #self.murmur > 0 and t >= self.nextMurmur then
      pcall(function() v:playSound(self.murmur[pick(#self.murmur)], MURMUR * self.volume) end)
      if self.log then io.stderr:write(string.format("HALL SOUND %.1f the murmur\n", t)) end
      self.nextMurmur = t + PIECE - OVERLAP
    end
    for _, s in ipairs(self.sources) do
      local g = s.g
      if t >= s.next then
        local shown = g.group == nil or g.group.shown == g or (g.group.shown == nil and g.modeIndex == 1)
        local here = active ~= nil and (active == g or (active.group ~= nil and active.group == g.group))
        local dx, dz = cam.x - g.bay.x, cam.z - g.bay.z
        local d = math.sqrt(dx * dx + dz * dz)
        if shown and not here and d < AMB_R then
          local level = AMB * (1 - d / AMB_R) ^ 1.5 * self.volume
          pcall(function() v:playSound(s.pieces[s.i], level) end)
          if self.log then io.stderr:write(string.format("HALL SOUND %.1f %s, %.0f cm off: piece %d at %.2f\n", t, g.name, d, s.i, level)) end
          s.i = s.i % #s.pieces + 1
          s.next = t + PIECE - OVERLAP
        else
          s.next = t + 0.25                    -- (look again soon; its recording waits where it was)
        end
      end
    end
  end
  return h
end

return H
