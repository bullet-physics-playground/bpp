-- sounds.lua -- Babbage's Hall: an exhibit's sounds
--
-- What every exhibit with sounds shares: loading them (several takes of
-- each, so that a hundred clicks don't all sound alike), playing one at a
-- loudness from 0 to 1, a cap on how many start in one frame (a Galton
-- board's pins would otherwise drown everything), and a log of every sound
-- for the hall's "machines nearby" (tools/make-ambient.py).
--
-- Sounds come from the physics, never from the script's timetable: an
-- exhibit plays one when a body's speed jumps (a contact), a detent drops
-- into its gap, a bell is reached; its loudness follows the impact.
--
-- In the hall the hall decides what is heard: an exhibit's sounds only
-- while you're at it, at the hall's volume (F4: all sound off and on).
-- On its own, every sound plays.
--
--   local SOUNDS = dofile(DIR .. "../../lib/sounds.lua")
--   local snd = SOUNDS.new(v, { lib = DIR .. "../../", own = DIR })
--   snd:load("tick", { "sounds/tick.wav", "sounds/tock.wav" })   -- (the hall's shared sounds)
--   snd:load("bell", "own:sounds/bell.wav")                      -- (the exhibit's own)
--   ...each step:   snd.t = t                                    -- (its time, for the log)
--   ...each frame:  snd:frame()
--   snd:play("tick", 0.5)
--
-- Headless, SOUND_LOG=1 prints every sound played ("SOUND t file level"),
-- for tools/make-ambient.py; and the console counts them (snd:report()).

local S = {}

local function exists(path)
  local f = io.open(path, "rb")
  if f then f:close(); return true end
  return false
end

function S.new(v, opts)
  local snd = { v = v, lib = opts.lib or "", own = opts.own or "", sounds = {}, t = 0,
                perFrame = 0, maxPerFrame = opts.maxPerFrame or 6, counts = {}, skipped = 0,
                log = os.getenv("SOUND_LOG") == "1", seed = 1 }
  local function path(p)
    local q = p:match("^own:(.*)$")
    local full = q and (snd.own .. q) or (snd.lib .. p)
    if hallPath then full = hallPath(full) end
    return full
  end
  -- name: one file, or a list of takes (one is picked each time)
  function snd:load(name, files)
    if type(files) == "string" then files = { files } end
    local s = { takes = {} }
    for _, f in ipairs(files) do
      local full = path(f)
      local id = -1
      if v.loadSound and exists(full) then
        local ok, r = pcall(function() return v:loadSound(full) end)
        if ok and r then id = r end
      end
      s.takes[#s.takes + 1] = { id = id, file = f }
    end
    self.sounds[name] = s
    self.counts[name] = 0
  end
  -- (a small random-number generator of its own, the same every run, so
  -- that sounds never change what math.random gives the physics)
  local function pick(n)
    snd.seed = (snd.seed * 1103515245 + 12345) % 2147483648
    return 1 + math.floor(snd.seed / 2147483648 * n)
  end
  -- play name at level (0..1): quieter than 0.02 is not heard at all
  function snd:play(name, level)
    local s = self.sounds[name]
    if not s or #s.takes == 0 then return end
    level = math.max(0, math.min(1, level or 1))
    if level < 0.02 then return end
    if self.perFrame >= self.maxPerFrame then self.skipped = self.skipped + 1; return end
    self.perFrame = self.perFrame + 1
    self.counts[name] = self.counts[name] + 1
    local take = s.takes[pick(#s.takes)]
    if self.log then print(string.format("SOUND %.4f %s %.3f", self.t, take.file, level)) end
    if take.id >= 0 and v.playSound then pcall(function() v:playSound(take.id, level) end) end
  end
  function snd:frame() self.perFrame = 0 end
  function snd:report()
    local parts = {}
    for name, n in pairs(self.counts) do parts[#parts + 1] = name .. " " .. n end
    table.sort(parts)
    return table.concat(parts, ", ") .. (self.skipped > 0 and (", " .. self.skipped .. " over the cap") or "")
  end
  -- A hit, from a body's speed: call each step with the body's speed now
  -- (a number: linear or angular, as fits); it returns the jump since the
  -- last step if it is more than at least, else nil.
  function snd:jump(key, speed, at)
    self.last = self.last or {}
    local before = self.last[key]
    self.last[key] = speed
    if before and math.abs(speed - before) > at then return math.abs(speed - before) end
    return nil
  end
  return snd
end

return S
