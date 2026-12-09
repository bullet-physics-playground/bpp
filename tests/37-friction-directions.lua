-- v:setSolverInfo("frictionDirections", 2) and ("slipFriction", 0): each
-- contact's friction in two directions fixed on the contact, not one along
-- its slip (Bullet's default). A wheel on a carriage that moves diagonally,
-- sliding along its axle while it rolls across it, its rim gripped across
-- the axle only (anisotropic friction): with the two fixed directions it
-- rolls the distance it is carried across, to 0.02% here; with one along
-- the slip the light wheel lags, 0.17% (Babbage's Hall's planimeter,
-- FINDINGS.md).

local pass = 0
local fail = 0

local function check(name, ok, got)
  if ok then
    print("PASS " .. name)
    pass = pass + 1
  else
    print("FAIL " .. name .. ": got " .. tostring(got))
    fail = fail + 1
  end
end

check("frictionDirections is a setting", pcall(function() v:setSolverInfo("frictionDirections", 1) end), nil)
check("slipFriction is a setting", pcall(function() v:setSolverInfo("slipFriction", 1) end), nil)
check("an unknown setting still fails", not pcall(function() v:setSolverInfo("noSuchSetting", 1) end), nil)

v.gravity = btVector3(0, -981, 0)
v:setSolverIterations(40)
local ident = btQuaternion(0, 0, 0, 1)
local STEP, R = 1 / 2400, 0.795775
local floor = Plane(0, 1, 0, 0, 40)
v:add(floor)
floor.body:setFriction(1)

-- the carriage carried 3 cm/s along the axle (x) and 2 across (z) for 3 s;
-- returns how far the wheel rolled, and how far it went across
local function run()
  local car = Cube(2, 0.5, 2, 1.0); car.collides = false; v:add(car)
  car.body:setCenterOfMassTransform(btTransform(ident, btVector3(0, 2, 0)))
  car.body:setGravity(btVector3(0, 0, 0)); car.body:setActivationState(4)
  local wh = Sphere(R, 0.02); v:add(wh)
  wh.body:setCenterOfMassTransform(btTransform(ident, btVector3(0, R, 0)))
  wh.body:setActivationState(4); wh.body:setFriction(0.6)
  wh.body:setMassProps(0.02, btVector3(0.0015, 0.0015, 0.0015)); wh.body:updateInertiaTensor()
  wh.body:setAnisotropicFriction(btVector3(0, 1, 1), 1)
  local j = btGeneric6DofSpring2Constraint(car.body, wh.body, btTransform(ident, btVector3(0, R - 2, 0)), btTransform(ident, btVector3(0, 0, 0)))
  j:setLinearLowerLimit(btVector3(0, -1, 0)); j:setLinearUpperLimit(btVector3(0, 1, 0))
  j:setAngularLowerLimit(btVector3(1, 0, 0)); j:setAngularUpperLimit(btVector3(-1, 0, 0))
  v:addConstraint(j)
  for k = 1, 240 do v:stepSimulation(STEP, 0, STEP) end   -- (settle)
  local z0, roll = wh.body:getCenterOfMassPosition().z, 0
  for k = 1, 7200 do
    local p = car.body:getCenterOfMassPosition()
    car.body:setLinearVelocity(btVector3(3, (2 - p.y) * 40, 2))
    car.body:setAngularVelocity(btVector3(0, 0, 0))
    roll = roll + wh.body:getAngularVelocity().x * R * STEP
    v:stepSimulation(STEP, 0, STEP)
  end
  local across = wh.body:getCenterOfMassPosition().z - z0
  v:remove(wh); v:remove(car)
  return roll, across
end

v:setSolverInfo("frictionDirections", 2); v:setSolverInfo("slipFriction", 0)
local roll, across = run()
local off = (roll - across) / across
check("fixed directions: the wheel rolls what it is carried across (within 0.05%)", math.abs(off) < 5e-4, string.format("%.4f%%", 100 * off))
v:setSolverInfo("frictionDirections", 1); v:setSolverInfo("slipFriction", 1)
roll, across = run()
local off1 = (roll - across) / across
print(string.format("  (fixed: %.4f%%, along the slip: %.4f%%)", 100 * off, 100 * off1))
check("along the slip: it lags over 0.1% (Bullet's default, for comparison)", off1 < -1e-3, string.format("%.4f%%", 100 * off1))

print(string.format("\n%d passed, %d failed", pass, fail))
