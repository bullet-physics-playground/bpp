-- hall-sounds.lua -- Babbage's Hall: what you hear
--
--   The exhibit you're at: its own sounds, live, from its physics
--     (lib/sounds.lua), at the hall's volume.
--   The machines nearby: each one's own tour, as it sounded, recorded
--     from its sounds' log (tools/make-ambient.py) and cut into short
--     pieces, played one after another while you're within AMB_R of its
--     bay, softer and duller the farther you are. (Only the exhibit you're
--     at runs; the others can't make their sounds live.)
--
-- bpp can't stop a sound once it plays, so a recording comes in pieces of
-- a few seconds that overlap a little: F4 (all sound off), walking away
-- or pausing bpp is heard within a piece. The "Hall: sound" slider sets
-- the volume. (A murmur of visitors, everywhere, was tried and taken out:
-- too loud, and it went on while bpp was paused.)

local H = {}

local PIECE = 3.0            -- s: a piece of a machine's recording (with 0.25 s fades)
local OVERLAP = 0.25         -- s: each piece starts this long before the last ends
local AMB = 0.4              -- a machine's recording, right beside it
local AMB_R = 600            -- cm: heard within this of its bay's middle: the bays beside you along
                             -- the nave (4.4 m), softly; not across the aisle (7.8 m). (It was 9 m,
                             -- at 0.55: with seven machines recorded, one was heard almost
                             -- anywhere. William, 2026-12-15)
local UNHEARD = { galton = true, splitter = true }   -- not heard from the next bay: a rain of balls on
                             -- pins, low-passed and soft, is only a hiss that comes and goes (William
                             -- at the Digi-Comp, 2026-12-19: "it just sounds like static when you
                             -- can't watch the splitter"). Heard live when you're at them.
local PAUSED = 0.5           -- s: no step for this long, real time, and bpp is paused: the recordings wait

local function exists(path)
  local f = io.open(path, "rb")
  if f then f:close(); return true end
  return false
end

-- here: the hall's folder; v: bpp's viewer
function H.new(v, here, volume)
  local h = { v = v, on = true, volume = volume or 0.8, sources = {}, stepAt = nil,
              log = os.getenv("HALL_SOUND_LOG") == "1" }         -- (what plays, on bpp's standard error: the console is the window's)
  local function load(path)
    if not (v.loadSound and exists(path)) then return nil end
    local ok, id = pcall(function() return v:loadSound(path) end)
    if ok and id and id >= 0 then return id end
    return nil
  end
  -- a machine's recording: <dir>sounds/ambient-<name>-NN.wav (dir: the
  -- exhibit's folder, as the hall has it), name its way's lectern card.
  -- A way with none of its own borrows its exhibit's: its name less the
  -- last "-part" (the splitter board's five walls sound alike: splitter-ruin
  -- plays splitter's)
  local loaded = {}
  function h:source(g, dir, name)
    local s = { g = g, pieces = {}, i = 1, next = 0 }
    local n = name
    while n do
      if UNHEARD[n] then
        if self.log then io.stderr:write(string.format("HALL SOUND %s: not heard from nearby (%s)\n", name, n)) end
        return
      end
      n = n:match("^(.+)%-[^%-]+$")
    end
    n = name
    while n do
      if loaded[dir .. n] then s.pieces = loaded[dir .. n]; break end
      for k = 1, 999 do
        local id = load(string.format("%ssounds/ambient-%s-%02d.wav", dir, n, k))
        if not id then break end
        s.pieces[#s.pieces + 1] = id
      end
      if #s.pieces > 0 then loaded[dir .. n] = s.pieces; break end
      n = n:match("^(.+)%-[^%-]+$")
    end
    if #s.pieces > 0 then
      self.sources[#self.sources + 1] = s
      if self.log then io.stderr:write(string.format("HALL SOUND %s: its tour's recording (%s), %d pieces\n", name, n, #s.pieces)) end
    end
  end
  -- the exhibit's own sounds: only the one you're at, at the hall's volume
  function h:live(g, active, id, level)
    if not self.on or g ~= active then return end
    if self.log then io.stderr:write(string.format("HALL SOUND live %s %.2f\n", g.name, (level or 1) * self.volume)) end
    pcall(function() v:playSound(id, math.min(1, (level or 1) * self.volume)) end)
  end
  -- each step of the simulation: t, real seconds (bpp draws while paused,
  -- but doesn't step)
  function h:stepped(t) self.stepAt = t end
  -- each frame: t, real seconds; cam, the camera's position; active, the
  -- exhibit you're at (its own recording isn't played: you hear it live)
  function h:frame(t, cam, active)
    if not self.on or self.volume <= 0 then return end
    if not self.stepAt or t - self.stepAt > PAUSED then return end
    for _, s in ipairs(self.sources) do
      local g = s.g
      if t >= s.next then
        local shown = g.group == nil or g.group.shown == g or (g.group.shown == nil and g.modeIndex == 1)
        local here = active ~= nil and (active == g or (active.group ~= nil and active.group == g.group))
        local dx, dz = cam.x - g.bay.x, cam.z - g.bay.z
        local d = math.sqrt(dx * dx + dz * dz)
        if shown and not here and d < AMB_R then
          local level = AMB * (1 - d / AMB_R) ^ 1.5 * self.volume
          if level >= 0.01 then pcall(function() v:playSound(s.pieces[s.i], level) end) end   -- (fainter isn't heard)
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
