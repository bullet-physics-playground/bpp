-- export.lua: the tide predictor's numbers for its printed parts. Writes
-- parts/geometry.scad (millimetres) from the machine as the simulation
-- builds it, so the parts and the simulation are one geometry:
--
--   TP_EXPORT=1 bpp -f tide-predictor.lua -n 1      (make-stls.sh does it)
--
-- What it writes: the spur gears' module, face, backlash and their outlines
-- (each tooth count's, the same involutes lib/gears.lua makes the hulls
-- from); the layers; the pulleys' and the pin's sizes; and for each
-- column its name, its train, where its three shafts go through the plate,
-- and its crank's longest throw over the Moon's 18.6-year node cycle (the
-- crank's slot is that long: the operator sets the pin by the year).
local ALPHA = math.rad(20)
local function inv(a) return math.tan(a) - a end

return function(DIR, MC, astro)
  local D = MC.dims
  local MM = 10
  local out = {}
  local function w(s) out[#out + 1] = s end
  local function num(x) return string.format("%.4f", x) end

  w("// made by tide-predictor.lua (TP_EXPORT=1) from lib/machine.lua and lib/gears.lua: do not edit (mm)")
  for _, k in ipairs({ "M", "W", "BL", "APEX", "L1", "L2", "ZF", "RU", "RL", "RG", "PIN_R", "PIN_DZ", "SLOT_GAP", "SP",
                       "ZBACK", "ZR0", "ZR1", "ZS0", "ZS1", "ZD0", "ZD1", "YB", "YT", "RAIL_DX" }) do
    w(string.format("%s = %s;", k, num(D[k] * MM)))
  end

  -- the spur gears' outlines, by tooth count
  local function outline(z, Mt)
    local M, BL = Mt or D.M, D.BL
    local rp, rb = M * z / 2, M * z / 2 * math.cos(ALPHA)
    local ra, rf = rp + M, rp - 1.25 * M
    local psiP = (math.pi * M / 2 - BL) / (2 * rp)
    local function psi(r)
      if r <= rb then return psiP + inv(ALPHA) end
      return psiP + inv(ALPHA) - inv(math.acos(rb / r))
    end
    local pts = {}
    local r0 = math.max(rb, rf)
    for i = 0, z - 1 do
      local th = 2 * math.pi * i / z
      local flank = {}
      for kk = 0, 8 do flank[#flank + 1] = r0 + (ra - r0) * kk / 8 end
      -- (the root before this tooth, up one flank, over, down the other)
      local a = th - math.pi / z
      pts[#pts + 1] = { rf * math.cos(a), rf * math.sin(a) }
      pts[#pts + 1] = { rf * math.cos(th - psi(r0)), rf * math.sin(th - psi(r0)) }
      for _, r in ipairs(flank) do pts[#pts + 1] = { r * math.cos(th - psi(r)), r * math.sin(th - psi(r)) } end
      for kk = #flank, 1, -1 do local r = flank[kk]; pts[#pts + 1] = { r * math.cos(th + psi(r)), r * math.sin(th + psi(r)) } end
      pts[#pts + 1] = { rf * math.cos(th + psi(r0)), rf * math.sin(th + psi(r0)) }
    end
    local s = {}
    for _, p in ipairs(pts) do s[#s + 1] = string.format("[%s,%s]", num(p[1] * MM), num(p[2] * MM)) end
    return "[" .. table.concat(s, ",") .. "]"
  end
  local counts, seen = {}, {}
  for _, col in ipairs(MC.cols) do
    for _, z in ipairs(col.k.train or {}) do if not seen[z] then seen[z] = true; counts[#counts + 1] = z end end
  end
  table.sort(counts)
  w("SPUR_COUNTS = [" .. table.concat(counts, ", ") .. "];")
  for _, z in ipairs(counts) do w(string.format("SPUR_%d = %s;", z, outline(z))) end
  w("function spur_outline(z) = " .. (function()
    local s = ""
    for _, z in ipairs(counts) do s = s .. string.format("z == %d ? SPUR_%d : ", z, z) end
    return s .. "undef"
  end)() .. ";")

  -- each crank's longest throw: its amplitude at the machine's scale, times
  -- its node factor's largest over a node cycle (monthly, 2020 to 2039)
  local fmax = {}
  for y = 2020, 2039 do
    for m = 1, 12 do
      local A = astro.args(y, m, 1, 0)
      for name, a in pairs(A) do fmax[name] = math.max(fmax[name] or 0, a.f) end
    end
  end

  -- the plate: its origin at the main shaft's left end's height on the
  -- table, x along it; each column's shafts and the fixed pulleys' studs
  local X0 = MC.cols[1].x - D.SP
  local rows = {}
  for _, col in ipairs(MC.cols) do
    local tr = col.k.train
    local throw = col.A / ((MC.args and MC.args[col.k.name].f) or 1) * (fmax[col.k.name] or 1)
    rows[#rows + 1] = string.format('  ["%s", %s, %s, %s, %s, %s, %s, %s]', col.k.name,
      tr and string.format("[%d, %d, %d, %d]", tr[1], tr[2], tr[3], tr[4]) or "[]",
      num((col.x - X0) * MM), num(MC.YM * MM), num((col.y1 or MC.YM) * MM), num(col.y * MM), num(throw * MM),
      num(col.k.speed))
  end
  w("// [name, train, x, drive y, middle y, crank y, longest throw, speed (degrees an hour)]")
  w("COLUMNS = [\n" .. table.concat(rows, ",\n") .. "];")
  local studs = {}
  for _, p in ipairs(MC.lower) do studs[#studs + 1] = string.format("[%s, %s, %s]", num((p.pos.x - X0) * MM), num(p.pos.y * MM), num(D.RL * MM)) end
  local g = MC.guide.pos
  studs[#studs + 1] = string.format("[%s, %s, %s]", num((g.x - X0) * MM), num(g.y * MM), num(D.RG * MM))
  w("// the fixed pulleys' and the guide's studs: [x, y, radius]")
  w("STUDS = [" .. table.concat(studs, ", ") .. "];")
  w(string.format("MAIN_Y = %s;", num(MC.YM * MM)))
  -- the paper's drive (MC.paper): the drum's axis, its radius, its ratio;
  -- the platen behind the paper; the main shaft carried on to the drum
  local P = MC.P
  -- (the drum's crossed helical gears, 45 degrees, the same hand: 14 teeth
  -- on the main shaft, 28 on the drum's; their pitch radii add to the
  -- distance between the shafts, the drum's axis from the main shaft's)
  local C = (P.zd - MC.ZM) * MM
  local Z1, Z2 = 14, 14 / P.kd
  local MT = 2 * C / (Z1 + Z2)                                      -- (the transverse module, mm)
  w(string.format("HELIX_Z1 = %d; HELIX_Z2 = %d; HELIX_MT = %s;", Z1, Z2, num(MT)))
  w(string.format("HELIX_%d = %s;", Z1, outline(Z1, MT / MM)))
  w(string.format("HELIX_%d = %s;", Z2, outline(Z2, MT / MM)))
  w(string.format("PAPER_X0 = %s; PAPER_XD = %s; PAPER_Y0 = %s; PAPER_H = %s; PAPER_Z = %s;",
    num((P.x0 - X0) * MM), num((P.xd - X0) * MM), num(P.y0 * MM), num(P.h * MM), num((P.z - MC.ZM) * MM)))
  w(string.format("DRUM_R = %s; DRUM_Z = %s; DRUM_K = %s;", num(P.rd * MM), num((P.zd - MC.ZM) * MM), num(P.kd)))
  w(string.format("PLATE_W = %s;", num(math.max((g.x + D.RG + 4), P.xd + P.rd + 4) - X0) * MM))
  w(string.format("PLATE_H = %s;", num(40 * MM)))
  w(string.format("PEN_X = %s;", num((g.x + D.RG - X0) * MM)))

  local path = DIR .. "parts/geometry.scad"
  local f = assert(io.open(path, "w"))
  f:write(table.concat(out, "\n") .. "\n")
  f:close()
  print("EXPORT " .. path .. ": " .. #counts .. " gear sizes, " .. #MC.cols .. " columns")
end
