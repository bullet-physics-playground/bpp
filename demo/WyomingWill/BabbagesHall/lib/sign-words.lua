--
-- sign-words.lua -- the hall's standard for how long a line of words stays
-- on a sign (Babbage's Hall; HANDOFF.md section 6, step 8). Numbers change
-- as the machine does, and seeing them change matters; a line of words (what
-- is happening, a rule, which rod) has to stay long enough to be read. So a
-- line, once up, stays at least HOLD seconds; a newer one waits for it, and
-- if more come meanwhile, only the latest is shown when the time is up.
--
-- In an exhibit, around its slate's show(tile, picture):
--   shown.w = dofile(DIR .. "../../lib/sign-words.lua").new(function(t, p) t.tex = pic(p) end)
--   local function show(t, p) if shown.w.held[t] then shown.w.show(t, p) elseif ... end end
--   shown.w.hold(slate.say)                  (each tile of words)
--   shown.w.tick()                           (first thing in v:postSim)
-- The time is the clock's, as you watch (v:getTime(), seconds since bpp
-- started): neither the speed slider nor a heavy simulation's slow frames
-- change it. (Without it, frames, 60 a second.)
--
local M = { HOLD = 3.0, FPS = 60 }

local function clock(s)
  local ok, t = pcall(function() return v:getTime() end)
  if ok and type(t) == "number" then return t end
  return s.frame / M.FPS
end

function M.new(apply)
  local s = { held = {}, cur = {}, since = {}, pending = {}, frame = 0 }
  function s.hold(t) s.held[t] = true end
  function s.show(t, p)
    if s.cur[t] == p then s.pending[t] = nil; return end
    local now = clock(s)
    if s.since[t] == nil or now - s.since[t] >= M.HOLD then
      s.cur[t], s.since[t], s.pending[t] = p, now, nil
      apply(t, p)
    else
      s.pending[t] = p
    end
  end
  function s.tick()
    s.frame = s.frame + 1
    local now = clock(s)
    for t, p in pairs(s.pending) do
      if now - s.since[t] >= M.HOLD then
        s.pending[t] = nil
        s.cur[t], s.since[t] = p, now
        apply(t, p)
      end
    end
  end
  return s
end

return M
