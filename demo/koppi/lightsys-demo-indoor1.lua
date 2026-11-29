--
-- LightSys indoor scene 1, ported from demo_indoor1.pov
-- (LightSys IV by Jaime Vives Piqueres, Apr-2003)
--
-- Every piece of geometry is an OpenSCAD mesh; every light is one of bpp's
-- light classes with its LightSys spectrum and lumens. The glowing parts of
-- the lamps are OpenSCAD objects of their own: hollow, no_shadow, and filled
-- with LightSys media in the POV export.
--
-- Original POV-Ray scene: demo_indoor1.pov
-- Author: Jaime Vives Piqueres, Apr-2003
--
-- Usage: bpp -f demo/koppi/lightsys-demo-indoor1.lua
--

local color  = require "color"
local common = require "common"

-- The original's "control center" switches, as boolean parameters.
v:addParam("use_incandescent", true, "table lamp: incandescent light and its glowing shade/bulb")
v:addParam("use_fluorescent",  true, "ceiling panel: fluorescent light and its glowing diffuser")
v:addParam("use_halogen",      true, "corner: halogen spotlight and its glowing disc")
v:addParam("use_skylight",     false, "window: skylight patch (replaces the mirrored pane)")
v:addParam("use_area",         true, "area_light on every lamp (soft shadows in the render)")

-- CIE colour system and the white point used for the light colours.
-- The pigments always use sRGB with a 5000 K white point, as in the original.
v:addParam("color_system", 0, 0, 4, 1,
  "CIE colour system: 0=sRGB, 1=Adobe, 2=NTSC, 3=CIE, 4=Beta")
v:addParam("white_point", 5, 0, 7, 1,
  "CIE white point for lights: 0=Illuminant_A (2856 K), 1=blackbody 3200 K, "
  .. "2=blackbody 3400 K, 3=Illuminant_F11 (4000 K), 4=D50, 5=D55, 6=D65, 7=D75")

local COLORSYSTEMS = {
  "sRGB_ColSys", "Adobe_ColSys", "NTSC_ColSys", "CIE_ColSys", "Beta_ColSys",
}

local WHITEPOINTS = {
  "Illuminant_A",
  "Blackbody2Whitepoint(3200)",
  "Blackbody2Whitepoint(3400)",
  "Illuminant_F11",
  "Illuminant_D50",
  "Illuminant_D55",
  "Illuminant_D65",
  "Illuminant_D75",
}

-- ---------------------------------------------------------------------------
-- POV-Ray preamble: CIE, LightSys, spectra and all of the original's textures.
-- It is written into each frame before the lights and the geometry. bpp's
-- export mirrors Z, so the geometry below is written in POV-Ray coordinates
-- and mirrored inside each OpenSCAD source with scale([1, 1, -1]).
-- ---------------------------------------------------------------------------

local function buildPreSDL(colSys, whitePoint)
  return [==[
global_settings {
  assumed_gamma 1.0
  radiosity {}
}
#default { texture { finish { ambient 0 } } }

#include "colors.inc"
#include "textures.inc"
#include "glass.inc"
#include "math.inc"
#include "bpp_CIE.inc"
#include "bpp_CIE_tools.inc"
#include "bpp_lightsys.inc"
#include "bpp_lightsys_constants.inc"
#include "lightsys_colors.inc"
#include "bpp_espd_lightsys.inc"
#include "rspd_jvp.inc"
#include "rspd_aster.inc"

// Brightness control (global light multiplier)
#declare Lightsys_Brightness = 1/6;
#declare Lightsys_ExposureFake = 1.0;

// turning off chromatic adaption for a photographic look
CIE_ChromaticAdaption(0)

// CIE colour system and white point for the light colours
#declare My_ColSys = ]==] .. (COLORSYSTEMS[colSys + 1] or COLORSYSTEMS[1]) .. [==[;
CIE_ColorSystem(My_ColSys)
CIE_ColorSystemWhitepoint(My_ColSys, ]==] .. (WHITEPOINTS[whitePoint + 1] or WHITEPOINTS[6]) .. [==[)

// light colours from emissive spectrums
#declare Cl_Incandescent = EmissiveSpectrum(ES_Incandescent_60w);
#declare Cl_Fluorescent  = EmissiveSpectrum(ES_Cool_White_Fluor);
#declare Cl_Halogen      = EmissiveSpectrum(ES_Solux_Halog4700K);
#declare Cl_Daylight     = Daylight(7500);
#declare Cl_Sunlight     = Blackbody(5500);

// change white point for reflective spectrums
CIE_ColorSystemWhitepoint(sRGB_ColSys, Blackbody2Whitepoint(5000))

// textures with colours from reflective spectrums
#declare t_walls =
texture {
  pigment { rgb ReflectiveSpectrum(RS_White_Paint_1) }
  normal { granite .1 scale 8 }
  finish { Dull diffuse 1 }
}
#declare t_white_plastic =
texture {
  pigment { rgb ReflectiveSpectrum(RS_White_Paint_1) }
  finish { Shiny diffuse .7 reflection {.1,.3} }
}
#declare t_floor =
texture {
  pigment {
    checker
    color rgb ReflectiveSpectrum(RS_ConstrStone1)
    color rgb ReflectiveSpectrum(RS_ConstrStone3)
  }
  finish { diffuse .7 reflection {.05,.3} }
  scale 50
  translate -5*z
}
#declare t_ceil =
texture {
  pigment { rgb ReflectiveSpectrum(RS_White_Paint_1) }
  finish { Dull diffuse 1 }
}
#declare t_leather =
texture {
  pigment { rgb ReflectiveSpectrum(RS_BrownVelvet1) }
  normal { quilted scale 10 }
  finish { Phong_Shiny phong_size 30 diffuse .9 reflection{.01,.1} }
}
#declare t_wood =
texture {
  pigment { rgb ReflectiveSpectrum(RS_CherryWood1) }
  finish { diffuse 1 }
}
#declare t_wood2 =
texture {
  pigment { rgb ReflectiveSpectrum(RS_DarkWood1) }
  finish { diffuse 1 }
}
#declare t_pot =
texture {
  pigment { rgb ReflectiveSpectrum(RS_ConstrStone4) }
  finish { Dull diffuse 1 }
}
#declare t_leaf =
texture {
  pigment { rgb ReflectiveSpectrum(RS_UknownLeaf3) }
  finish { diffuse 1 }
}
#declare t_aluminum =
texture {
  pigment { rgb ReflectiveSpectrum(RS_WindowAluminum) }
  finish { metallic diffuse .4 reflection{.5,.7} }
}
#declare t_lamp_shade =
texture {
  pigment { rgb ReflectiveSpectrum(RS_OldBookPaper) transmit .3 filter .1 }
  finish { diffuse 1 }
}

// processing image maps to follow the colour system (bpp_CIE_tools.inc)
#declare im_frame1 = CIE_Imagemap(pigment { image_map { png "test" } });
#declare im_frame2 = CIE_Imagemap(pigment { image_map { png "bumpmap_" } });
]==]
end

-- ---------------------------------------------------------------------------
-- OpenSCAD building blocks. The source of every mesh is written in POV-Ray
-- coordinates; the surrounding scale([1,1,-1]) turns it into Bullet space,
-- which the POV export mirrors again.
-- ---------------------------------------------------------------------------

local SCAD_LIB = [==[
$fn = 24;

module bx(c, s) {
  translate(c) cube(s, center = true);
}

// cylinder between two points, POV-Ray's cylinder{<p1>,<p2>,r}
module rod(p1, p2, r1, r2 = r1) {
  d = [p2[0]-p1[0], p2[1]-p1[1], p2[2]-p1[2]];
  L = sqrt(d[0]*d[0] + d[1]*d[1] + d[2]*d[2]);
  a = cross([0, 0, 1], d);
  translate(p1)
    if (norm(a) < 1e-9) {
      if (d[2] >= 0) cylinder(h = L, r1 = r1, r2 = r2);
      else rotate([180, 0, 0]) cylinder(h = L, r1 = r1, r2 = r2);
    } else {
      rotate(a = acos(d[2]/L), v = a) cylinder(h = L, r1 = r1, r2 = r2);
    }
}

// a surface, not a solid: for the media-filled lamp envelopes
module shell_rod(p1, p2, r, t) {
  difference() {
    rod(p1, p2, r);
    rod(p1, p2, max(r - t, 0.01));
  }
}
module shell_sphere(p, r, t) {
  translate(p) difference() {
    sphere(r);
    sphere(max(r - t, 0.01));
  }
}

// POV-Ray's torus lies in the x-z plane, its axis along y
module torus_y(R, r) {
  rotate([90, 0, 0]) rotate_extrude($fn = 48)
    translate([R, 0, 0]) circle(r, $fn = 12);
}

// rounded box: f_rounded_box with the radius scaled per axis
module rounded_box(s, r) {
  minkowski() {
    cube([s[0]-2*r[0], s[1]-2*r[1], s[2]-2*r[2]], center = true);
    scale(r) sphere(1, $fn = 12);
  }
}

// a shell shaped like the original sphere intersection used for a leaf
module achmea_leaf(lsize, lthick, lwidth) {
  translate([0, 0, lsize + lwidth])
    intersection() {
      difference() {
        scale([lsize, lsize, lsize]) sphere(1);
        scale([lsize-lthick, lsize-lthick, lsize-lthick]) sphere(1);
      }
      translate([0, -1000, 0]) cube([2000, 1000, 2000]);
      translate([0, 0, -lsize])
        scale([lwidth, lsize*2+.1, lsize*2-.1]) sphere(1);
    }
}
]==]

local function scad(body)
  return SCAD_LIB .. "scale([1, 1, -1]) {\n" .. body .. "\n}\n"
end

-- lamp shade: cone{-15*y,22,5*y,10} minus cone{-15.1*y,21.9,5.1*y,9.9}
local SHADE_SCAD = scad([==[
difference() {
  rod([0,-15,0], [0,5,0], 22, 10);
  rod([0,-15.1,0], [0,5.1,0], 21.9, 9.9);
}
]==])

local LAMP_STEM_SCAD = scad([==[
rod([0,-5,0], [0,-10,0], 1);
rod([0,-10,0], [0,-30,0], 3);
rod([0,-30,0], [0,-40,0], 6);
]==])

local LAMP_GLOW_SCAD = scad([==[
scale([.99, .99, .99])
  difference() {
    rod([0,-15,0], [0,5,0], 22, 10);
    rod([0,-15.06,0], [0,5.06,0], 21.94, 9.94);
  }
]==])

local LAMP_BULB_SCAD = scad([==[
scale([2, 3, 2]) shell_sphere([0,0,0], 1, .02);
]==])

local CEIL_CASE_SCAD = scad([==[
bx([0,0,0], [50,4,50]);
]==])

local CEIL_GLOW_SCAD = scad([==[
difference() {
  bx([0,0,0], [45,.01,45]);
  bx([0,0,0], [44.8,.03,44.8]);
}
]==])

local HALOGEN_GLOW_SCAD = scad([==[
shell_rod([0,-.01,0], [0,.01,0], 10, .2);
]==])

local SKY_GLOW_SCAD = scad([==[
rotate([0, 0, 90]) difference() {
  bx([0,0,0], [120.1,.01,140.1]);
  bx([0,0,0], [119.9,.03,139.9]);
}
]==])

local WALL_1_SCAD = scad([==[
bx([0,0,0], [300,250,10]);
]==])
local WALL_2_SCAD = scad([==[
bx([0,0,0], [10,250,100]);
]==])
local WALL_3_SCAD = scad([==[
bx([0,0,0], [100,250,10]);
]==])
local WALL_WINDOW_SCAD = scad([==[
difference() {
  bx([0,0,0], [10,250,200]);
  bx([0,25,0], [11,120,140]);
}
]==])
local WALL_DOOR_SCAD = scad([==[
difference() {
  bx([0,0,0], [10,250,400]);
  bx([0,-25,40], [11,200,100]);
}
]==])
local TRIM_1_SCAD = scad([==[
bx([0,0,0], [300,10,12]);
]==])
local TRIM_2_SCAD = scad([==[
bx([0,0,0], [12,10,101]);
]==])
local TRIM_3_SCAD = scad([==[
bx([0,0,0], [101,10,12]);
]==])
local TRIM_4_SCAD = scad([==[
bx([0,0,0], [12,10,200]);
]==])
local TRIM_DOOR_SCAD = scad([==[
difference() {
  bx([0,0,0], [12,10,400]);
  bx([0,-25,40], [13,200,100]);
}
]==])
local FLOOR_SCAD = scad([==[
bx([0,0,0], [400,1,400]);
]==])
local CEILING_SCAD = FLOOR_SCAD

local SOFA_SCAD = scad([==[
rounded_box([70,30,70], [17.5,7.5,17.5]);
translate([0,-20,0]) rounded_box([70,30,70], [17.5,7.5,17.5]);
translate([0,10,30]) rounded_box([80,80,40], [40,40,20]);
translate([-40,-20,0]) rounded_box([20,80,60], [10,40,30]);
translate([40,-20,0]) rounded_box([20,80,60], [10,40,30]);
]==])

local TABLE_SCAD = scad([==[
rod([0,-1.5,0], [0,1.5,0], 34);
for (k = [0:3])
  rotate([0, 90*k, 0]) translate([0,0,-29]) rod([0,-40,0], [0,-1,0], 3);
bx([0,-20,0], [58,2,2]);
bx([0,-20,0], [2,2,58]);
]==])

local POT_SCAD = scad([==[
scale(1.2) translate([0,41,0])
  difference() {
    rod([0,0,0], [0,16,0], 9, 13);
    rod([0,1,0], [0,17,0], 8, 12);
  }
rod([0,0,0], [0,2,0], 14);
translate([0,3,0]) torus_y(12,2);
translate([0,5,0]) torus_y(10,2);
difference() {
  rod([0,5,0], [0,35,0], 9);
  rod([-9,5,0], [-9,35,0], 2);
  rod([9,5,0], [9,35,0], 2);
  rod([0,5,-9], [0,35,-9], 2);
  rod([0,5,9], [0,35,9], 2);
  for (a = [45,135,225,315])
    rotate([0,a,0]) rod([-9,5,0], [-9,35,0], 2);
}
translate([0,35,0]) torus_y(9,1);
translate([0,37,0]) torus_y(10,2);
rod([0,37,0], [0,40,0], 12);
]==])

-- achmea_plant1(10,.1,3,16,4,t_leaf,r_p1) scale 1.5 translate 52*y
local function makeLeavesSCAD()
  local parts = {}
  local seed = 963
  local function rnd()
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed / 2147483648
  end
  local nl, lw = 16, 3
  for child = 0, 3 do
    local s = 1 - .5 * (child / 4)
    for leaf = 0, nl - 1 do
      local ax = -10 * math.sin(math.pi * child / 4)
      local ay = 360 * (leaf / nl) - 5 + 10 * rnd()
      local sz = .25 + rnd()
      table.insert(parts, string.format(
        "translate([0,%g,0]) rotate([0,%g,0]) rotate([%g,0,0]) "
        .. "scale([%g,%g,%g]) scale([1,1,%g]) achmea_leaf(10,.1,%g);",
        lw * child, ay, ax, s, s, s, sz, lw))
    end
    nl = 16 * .5 + 16 * .5 * (child / 4)
    lw = 3 * .5 + 3 * .5 * (child / 4)
  end
  return scad("translate([0,52,0]) scale(1.5) {\n" .. table.concat(parts, "\n") .. "\n}")
end

local LEAVES_SCAD = makeLeavesSCAD()

local WINDOW_FRAME_SCAD = scad([==[
bx([0,0,-65], [10,120,10]);
bx([0,0,65], [10,120,10]);
bx([0,55,0], [10,10,140]);
bx([0,-55,0], [10,10,140]);
]==])
local WINDOW_MIRROR_SCAD = scad([==[
bx([0,0,0], [.2,120,140]);
]==])
local DOOR_FRAME_SCAD = scad([==[
bx([0,0,-45], [10,200,10]);
bx([0,0,45], [10,200,10]);
bx([0,95,0], [10,10,100]);
]==])
local DOOR_PANEL_SCAD = scad([==[
bx([0,0,0], [4,200,100]);
]==])

-- ---------------------------------------------------------------------------
-- Scene construction. Positions are bpp's: the original's z is negated.
-- ---------------------------------------------------------------------------

local added = {}

local function add(o)
  v:add(o)
  table.insert(added, o)
  return o
end

local function mesh(s, opts)
  local o = OpenSCAD(s, 0, false)
  o.col = opts.col or color.white
  o.mass = 0
  if opts.pos then o.pos = opts.pos end
  if opts.trans then o.trans = opts.trans end
  o.sdl = opts.sdl
  if opts.hollow then
    o.hollow = true
    o.castShadow = false
  elseif opts.noShadow then
    o.castShadow = false
  end
  if opts.emission then o.emission = opts.emission end
  if opts.transparency then o.transparency = opts.transparency end
  return add(o)
end

local function tex(name)
  return "texture { " .. name .. " }"
end

local function glowTex(colExpr)
  return "hollow\n"
    .. "texture { pigment { rgbf 1 } finish { ambient 0 diffuse 0 } }\n"
    .. "interior { media { emission " .. colExpr .. " } }"
end

local function pos(x, y, z)
  return btVector3(x, y, -z)
end

local function area(l, a1, a2, n1, n2, adaptive, jitter, round, orient)
  if not v:getParam("use_area") then return end
  l.axis1, l.axis2 = a1, a2
  l.n1, l.n2 = n1, n2
  l.adaptive = adaptive
  l.jitter = jitter
  l.circular = round
  l.orient = orient
end

local function lightsys(l, spectrum, lumens, hue)
  l.lightsys = spectrum
  l.lumens = lumens
  l.col = hue
  return l
end

local LAMP_POS = pos(120, 80, 155)

local function addLights()
  -- incandescent lamp on the table: 0, Light_Color(Cl_Incandescent,420)
  if v:getParam("use_incandescent") then
    local l = lightsys(PointLight(LAMP_POS), "Cl_Incandescent", 420, "#ffcf9a")
    area(l, btVector3(9,0,0), btVector3(0,0,-9), 4, 4, 1, true, true, true)
    add(l)
  end

  -- fluorescent tube on the ceiling: Light(...,15*x,15*z,5,5,1)
  if v:getParam("use_fluorescent") then
    local l = lightsys(SpotLight(pos(0,245.9,0), pos(0,244.9,0)),
                       "Cl_Fluorescent", 900*4*(math.pi/2), "#eaf2ff")
    l.radius, l.falloff, l.tightness = -89.9, 89.9, 1
    area(l, btVector3(15,0,0), btVector3(0,0,-15), 5, 5, 1, true, false, false)
    add(l)
  end

  -- halogen panel in the corner: spotlight with point_at -250*y
  if v:getParam("use_halogen") then
    local p = pos(-130, 249.9, 175)
    local l = lightsys(SpotLight(p, btVector3(p.x, p.y-250, p.z)),
                       "Cl_Halogen", 1000, "#fff2d0")
    l.radius, l.falloff, l.tightness = 15, 45, 0
    area(l, btVector3(9,0,0), btVector3(0,0,-9), 4, 4, 1, true, true, false)
    add(l)
  end

  -- skylight patch: rotate 90*z turns -y into +x and 48*x into 48*y
  if v:getParam("use_skylight") then
    local p = pos(-265, 150, 0)
    local l = lightsys(SpotLight(p, btVector3(p.x+1, p.y, p.z)),
                       "Cl_Daylight", 1200, "#f0f4ff")
    l.radius, l.falloff, l.tightness = 90, 90, 0
    area(l, btVector3(0,48,0), btVector3(0,0,-56), 6, 7, 1, true, false, false)
    add(l)
  end
end

local function addLightFixtures()
  -- table lamp: shade, stem and the two media-filled envelopes
  mesh(SHADE_SCAD, { pos = LAMP_POS, sdl = tex("t_lamp_shade"), col = "#d8c9a3" })
  mesh(LAMP_STEM_SCAD, { pos = LAMP_POS, sdl = tex("t_aluminum"), col = "#9aa0a6" })
  if v:getParam("use_incandescent") then
    mesh(LAMP_GLOW_SCAD, {
      pos = LAMP_POS, hollow = true, transparency = .75,
      col = "#ffcf9a", emission = "#ffb066",
      sdl = glowTex("Light_Color(Cl_Incandescent,2)"),
    })
    mesh(LAMP_BULB_SCAD, {
      pos = LAMP_POS, hollow = true, transparency = .75,
      col = "#ffcf9a", emission = "#ffb066",
      sdl = glowTex("Light_Color(Cl_Incandescent,220)"),
    })
  end

  -- ceiling panel: case, diffuser, and (with the light off) a plastic cover
  mesh(CEIL_CASE_SCAD, { pos = pos(0,248,0), sdl = tex("t_aluminum"), col = "#9aa0a6" })
  if v:getParam("use_fluorescent") then
    mesh(CEIL_GLOW_SCAD, {
      pos = pos(0,245.99,0), hollow = true, transparency = .8,
      col = "#eaf2ff", emission = "#dcecff",
      sdl = glowTex("Light_Color(Cl_Fluorescent,900)"),
    })
  else
    mesh(CEIL_GLOW_SCAD, {
      pos = pos(0,245.99,0), sdl = tex("t_white_plastic"), col = "#eeeeee",
    })
  end

  -- halogen disc
  if v:getParam("use_halogen") then
    mesh(HALOGEN_GLOW_SCAD, {
      pos = pos(-130,249.9,175), hollow = true, transparency = .8,
      col = "#fff2d0", emission = "#ffe6b0",
      sdl = glowTex("Light_Color(Cl_Halogen,500)"),
    })
  end

  -- skylight patch
  if v:getParam("use_skylight") then
    mesh(SKY_GLOW_SCAD, {
      pos = pos(-265,150,0), hollow = true, transparency = .8,
      col = "#f0f4ff", emission = "#e6f0ff",
      sdl = glowTex("Light_Color(Cl_Daylight,400)"),
    })
  end
end

local function addRoom()
  -- walls (the group's translate <0,125,0> is included in these positions)
  mesh(WALL_1_SCAD, { pos = pos(0,125,200), sdl = tex("t_walls"), col = "#e6e4dd" })
  mesh(WALL_2_SCAD, { pos = pos(-155,125,145), sdl = tex("t_walls"), col = "#e6e4dd" })
  mesh(WALL_3_SCAD, { pos = pos(-200,125,95), sdl = tex("t_walls"), col = "#e6e4dd" })
  mesh(WALL_WINDOW_SCAD, { pos = pos(-255,125,0), sdl = tex("t_walls"), col = "#e6e4dd" })
  mesh(WALL_DOOR_SCAD, { pos = pos(155,125,0), sdl = tex("t_walls"), col = "#e6e4dd" })

  -- wooden trims (group translated <0,5,0>)
  mesh(TRIM_1_SCAD, { pos = pos(0,5,200), sdl = tex("t_wood"), col = "#8b5a2b" })
  mesh(TRIM_2_SCAD, { pos = pos(-155,5,145), sdl = tex("t_wood"), col = "#8b5a2b" })
  mesh(TRIM_3_SCAD, { pos = pos(-200,5,95), sdl = tex("t_wood"), col = "#8b5a2b" })
  mesh(TRIM_4_SCAD, { pos = pos(-255,5,0), sdl = tex("t_wood"), col = "#8b5a2b" })
  mesh(TRIM_DOOR_SCAD, { pos = pos(155,5,0), sdl = tex("t_wood"), col = "#8b5a2b" })

  mesh(FLOOR_SCAD, { pos = pos(-50,0,0), sdl = tex("t_floor"), col = "#8d8b83" })
  mesh(CEILING_SCAD, { pos = pos(-50,250.5,0), sdl = tex("t_ceil"), col = "#efeee9" })
end

local function addPictures()
  -- Frames and canvases are baked at the original's scale and position;
  -- the image map's pattern is scaled to span the baked mesh. Each scale
  -- needs its own OpenSCAD source because meshes are rigid.
  local function frameSCAD(s)
    return scad(string.format([==[
scale(%g) {
  bx([0,23,0], [64,3,1]);
  bx([0,-23,0], [64,3,1]);
  bx([32,0,0], [3,48,1]);
  bx([-32,0,0], [3,48,1]);
}
]==], s))
  end
  local function canvasSCAD(s)
    return scad(string.format("scale(%g) bx([0,0,0], [61,43,1]);\n", s))
  end
  local function pictureAt(s, x, y, z, im)
    mesh(frameSCAD(s), { pos = pos(x,y,z), sdl = tex("t_wood2"), col = "#4a2f1b" })
    mesh(canvasSCAD(s), {
      pos = pos(x,y,z), col = "#cccccc",
      sdl = string.format([=[
texture {
  pigment { %s translate <-.5,-.5,0> scale <%g,%g,1> }
  finish { reflection {.1,.3} diffuse .7 }
}
]=], im, 1/(s*61), 1/(s*43)),
    })
  end
  pictureAt(1.6, 0, 150, 194, "im_frame1")
  pictureAt(1.1, -197, 151, 89, "im_frame2")
end

local function addFurniture()
  -- sofas: POV rotate -90*y => +90*y in Bullet space
  mesh(SOFA_SCAD, { pos = pos(-4,42,140), sdl = tex("t_leather"), col = "#7b4b32" })
  for _, z in ipairs({0, -130}) do
    mesh(SOFA_SCAD, {
      trans = btTransform(common.quat(math.rad(90), 0, 0), pos(-190,42,z)),
      sdl = tex("t_leather"), col = "#7b4b32",
    })
  end

  -- table: POV rotate 33*y => -33*y in Bullet space
  mesh(TABLE_SCAD, {
    trans = btTransform(common.quat(math.rad(-33), 0, 0), pos(112,40,150)),
    sdl = tex("t_wood"), col = "#8b5a2b",
  })

  -- plant: pot + pedestal and the achmea leaves
  mesh(POT_SCAD, { pos = pos(-110,.5,155), sdl = tex("t_pot"), col = "#a09a8e" })
  mesh(LEAVES_SCAD, { pos = pos(-110,.5,155), sdl = tex("t_leaf"), col = "#4d7c3a" })
end

local function addWindowAndDoor()
  mesh(WINDOW_FRAME_SCAD, {
    pos = pos(-265,150,0), sdl = tex("t_aluminum"), col = "#9aa0a6",
  })
  if not v:getParam("use_skylight") then
    mesh(WINDOW_MIRROR_SCAD, {
      pos = pos(-267,150,0),
      sdl = [[texture { Mirror normal { quilted scale 3 } }]],
      col = "#bac6cc",
    })
  end

  mesh(DOOR_FRAME_SCAD, { pos = pos(154,100,40), sdl = tex("t_wood2"), col = "#4a2f1b" })
  mesh(DOOR_PANEL_SCAD, { pos = pos(156,100,40), sdl = tex("t_wood"), col = "#8b5a2b" })
end

-- ---------------------------------------------------------------------------
-- Build / rebuild on a parameter change.
-- ---------------------------------------------------------------------------

local function applyParams()
  v.pre_sdl = buildPreSDL(
    tonumber(v:getParam("color_system")) or 0,
    tonumber(v:getParam("white_point")) or 5)

  for _, o in ipairs(added) do v:remove(o) end
  added = {}

  addLights()
  addLightFixtures()
  addRoom()
  addPictures()
  addFurniture()
  addWindowAndDoor()
end

applyParams()

-- The view has no radiosity; keep some ambient so the lit areas still read.
v.glAmbient = 0.08
v.glModelAmbient = 0.08

-- Camera: location <-75,126,-450>, look_at <-65,124,200>. The original's
-- right 3.2*x and direction 3.5*z give a horizontal field of view of
-- 2*atan(1.6/3.5), about 49.2 degrees. z is negated for Bullet space.
common.setCamera(pos(-75,126,-450), pos(-65,124,200),
                 2 * math.atan(1.6/3.5), { horizontal = true })

common.setTiming(1/25)

v:onParamChanged(function(N, name, value)
  if name == "use_incandescent" or name == "use_fluorescent"
     or name == "use_halogen" or name == "use_skylight" or name == "use_area"
     or name == "color_system" or name == "white_point" then
    applyParams()
  end
end)

-- EOF
