local Actor = {}
Actor.__index = Actor

function Actor.new(data)
  return setmetatable({
    name   = data.name,
    max_hp = data.max_hp,
    hp     = data.hp or data.max_hp,
    atk    = data.atk,
    def    = data.def,
    spd    = data.spd,
  }, Actor)
end

function Actor:is_alive()
  return self.hp > 0
end

function Actor:take_damage(amount)
  self.hp = math.max(0, self.hp - amount)
end

return Actor
