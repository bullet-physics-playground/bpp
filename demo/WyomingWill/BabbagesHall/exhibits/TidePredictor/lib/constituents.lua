-- constituents.lua: Boston's twelve tidal constituents, ten and M2's
-- overtides M4 and M6 (NOAA station 8443970, its harmonic constants: amplitude m, phase degrees GMT, speed degrees an
-- hour), and the gear train that turns each one's crank from the drive
-- (tests/gear-ratios.c: the drive turns once in 12 hours, S2's speed;
-- (a/b)(c/d) turns to one, 17 to 60 teeth). FINDINGS.md has both tables.
return {
  { name = "M2",  amp = 1.371, phase = 109.2, speed = 28.984104, train = { 21, 32, 53, 36 } },
  { name = "N2",  amp = 0.305, phase = 76.7,  speed = 28.43973,  train = { 36, 31, 40, 49 } },  -- (59/55 jams: FINDINGS)
  { name = "S2",  amp = 0.208, phase = 146.2, speed = 30.0,      train = nil },               -- (the drive itself)
  { name = "K1",  amp = 0.143, phase = 205.6, speed = 15.041069, train = { 17, 27, 43, 54 } },
  { name = "O1",  amp = 0.116, phase = 187.1, speed = 13.943035, train = { 20, 29, 31, 46 } },
  { name = "L2",  amp = 0.068, phase = 160.4, speed = 29.528479, train = { 34, 31, 35, 39 } },
  { name = "NU2", amp = 0.066, phase = 84.0,  speed = 28.512583, train = { 29, 34, 39, 35 } },
  { name = "K2",  amp = 0.059, phase = 146.1, speed = 30.082138, train = { 31, 38, 59, 48 } },
  { name = "P1",  amp = 0.047, phase = 204.8, speed = 14.958931, train = { 27, 34, 27, 43 } },
  { name = "2N2", amp = 0.041, phase = 53.7,  speed = 27.895355, train = { 23, 29, 34, 29 } },
  -- M2's overtides, from the shallow water (FINDINGS "M4"): M6 puts the
  -- highs and lows in time, M4 their heights
  { name = "M4",  amp = 0.023, phase = 29.0,  speed = 57.96821,  train = { 21, 24, 53, 24 } },
  { name = "M6",  amp = 0.029, phase = 281.3, speed = 86.95232,  train = { 35, 20, 53, 32 } },
}
