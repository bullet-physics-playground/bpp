--
-- keys-listed.lua -- does an exhibit's help text name its keys near the top?
-- (Babbage's Hall). In the hall an exhibit's pane is the hall's line, then
-- the exhibit's help text: only its first lines show in a small pane, so
-- every key the exhibit takes should be named there (William, 2026-12-14).
--
-- Run (tools/keys-listed.sh runs every exhibit and way):
--   KL_SCRIPT=demo/.../exhibit.lua [its env] bpp -f tools/keys-listed.lua -n 1
-- It wraps v, loads the exhibit, and prints each key it registers, and
-- whether the help text's first KL_LINES lines (3) name it: a key is named
-- if it stands as a word there ("T", "Return", "F1"), or a digit falls in a
-- range written there ("1 to 4", "1-9", "1 - 4").
--
local realV = v
local keys, help, seen = {}, nil, {}
local fns = {}
v = setmetatable({}, {
  __index = function(_, k)
    if k == "addShortcut" then
      return function(_, key, fn)
        if not seen[key] then seen[key] = true; keys[#keys + 1] = key end
        return realV:addShortcut(key, fn)
      end
    end
    if k == "setHelpText" then return function(_, t) help = t; return realV:setHelpText(t) end end
    local val = realV[k]
    if type(val) == "function" then
      if not fns[k] then fns[k] = function(self, ...) if self == v then return val(realV, ...) end return val(self, ...) end end
      return fns[k]
    end
    return val
  end,
  __newindex = function(_, k, val) realV[k] = val end,
})
local script = assert(os.getenv("KL_SCRIPT"), "KL_SCRIPT: the exhibit's script")
-- (as in the hall: an exhibit leaves H and F1, its manual, to the hall's line when hallPath is set)
if os.getenv("KL_ALONE") ~= "1" then hallPath = function(p) return p end end
local ok, err = pcall(dofile, script)
if not ok then print("KEYS " .. script .. ": didn't load: " .. tostring(err)); return end
local N = tonumber(os.getenv("KL_LINES") or "") or 3
local top = {}
for line in ((help or "") .. "\n"):gmatch("([^\n]*)\n") do
  if #top >= N then break end
  top[#top + 1] = line
end
local text = table.concat(top, "\n")
local function named(key)
  local function word(w)
    local esc = w:gsub("%W", "%%%0")
    return (" " .. text .. " "):find("[^%w]" .. esc .. "[^%w]") ~= nil
  end
  if word(key) then return true end
  -- (one action under two names: either named will do)
  local ALIAS = { Enter = { "Return" }, Return = { "Enter" }, Period = { "." }, ["."] = { "Period" },
                  Minus = { "-", "\226\136\146" }, ["-"] = { "Minus", "\226\136\146" }, Plus = { "+", "=" }, ["+"] = { "Plus", "=" },
                  ["="] = { "+", "Plus" }, ["*"] = { "\195\151" } }
  for _, a in ipairs(ALIAS[key] or {}) do if text:find(a, 1, true) and (#a == 1 or word(a)) then return true end end
  local d = tonumber(key)
  if d then
    for a, b in text:gmatch("(%d+)%s*%-%s*(%d+)") do if d >= tonumber(a) and d <= tonumber(b) then return true end end
    for a, b in text:gmatch("(%d+) to (%d+)") do if d >= tonumber(a) and d <= tonumber(b) then return true end end
  end
  return false
end
local missing = {}
for _, k in ipairs(keys) do if not named(k) then missing[#missing + 1] = k end end
print(string.format("KEYS %s %s: %d keys; not in the first %d lines: %s", script, os.getenv("KL_WAY") or "",
  #keys, N, #missing == 0 and "none" or table.concat(missing, " ")))
if os.getenv("KL_SHOW") then print("  the first lines:\n" .. text) end
