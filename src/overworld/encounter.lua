local Encounter = {}

local MIN_STEPS = 3

-- Rolls an encounter for the given "encounter_zone" object (nil if the
-- player isn't standing in one). steps_since is steps taken since the last
-- encounter, used to prevent back-to-back ambushes.
function Encounter.check(zone, steps_since)
  if not zone then return false end
  if steps_since < MIN_STEPS then return false end
  local rate = zone.properties.rate or 0.08
  return math.random() < rate
end

function Encounter.enemy_id(zone)
  return zone.properties.enemy or "slime"
end

return Encounter
