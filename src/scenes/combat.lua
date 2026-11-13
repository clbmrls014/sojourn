local SceneManager = require("src.scenes.scene_manager")
local Battle       = require("src.combat.battle")
local EnemyData    = require("src.data.enemies")

local Combat = {}

local battle
local snapshot

function Combat.load(data)
  snapshot = data.snapshot
  local edef = assert(EnemyData[data.enemy_id], "Unknown enemy: " .. tostring(data.enemy_id))
  local enemy = {
    name   = edef.name,
    max_hp = edef.max_hp,
    hp     = edef.max_hp,
    atk    = edef.atk,
    def    = edef.def,
    spd    = edef.spd,
  }
  battle = Battle.new(snapshot.hero, enemy)
end

function Combat.update(dt)
  local outcome = battle:update(dt)
  if outcome then
    if outcome == "victory" then
      snapshot.hero.hp = battle.hero.hp
    else
      snapshot.hero.hp = snapshot.hero.max_hp
    end
    local Overworld = require("src.scenes.overworld")
    SceneManager.switch(Overworld, snapshot)
  end
end

function Combat.draw()
  battle:draw()
end

return Combat
