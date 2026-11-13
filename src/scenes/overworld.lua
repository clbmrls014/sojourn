local SceneManager = require("src.scenes.scene_manager")
local Map          = require("src.overworld.map")
local Player       = require("src.overworld.player")
local Npc          = require("src.overworld.npc")
local Encounter    = require("src.overworld.encounter")
local Camera       = require("src.systems.camera")
local Input        = require("src.systems.input")
local MessageBox   = require("src.ui.message_box")
local HeroData     = require("src.data.heroes")

local Overworld = {}

local player
local hero
local npcs
local cam_x, cam_y
local steps_since_encounter

local function update_camera()
  cam_x, cam_y = Camera.follow(
    player.px + Map.TILE_SIZE / 2,
    player.py + Map.TILE_SIZE / 2,
    Map.cols() * Map.TILE_SIZE,
    Map.rows() * Map.TILE_SIZE)
end

function Overworld.load(snapshot)
  snapshot = snapshot or {
    map_id = "town",
    tx     = 4,
    ty     = 5,
    steps  = 0,
  }

  Map.load(snapshot.map_id)
  player = Player.new(snapshot.tx, snapshot.ty)
  player.steps = snapshot.steps or 0
  npcs = Npc.load_all()
  steps_since_encounter = snapshot.steps_since_encounter or 0

  hero = snapshot.hero or {
    name   = HeroData.hero.name,
    max_hp = HeroData.hero.max_hp,
    hp     = HeroData.hero.max_hp,
    atk    = HeroData.hero.atk,
    def    = HeroData.hero.def,
    spd    = HeroData.hero.spd,
  }

  update_camera()
end

local function try_warp()
  local w = Map.object_at(player.tx, player.ty, "warp")
  if not w then return false end
  Overworld.load({
    map_id                = w.properties.target_map,
    tx                    = w.properties.target_x,
    ty                    = w.properties.target_y,
    steps                 = player.steps,
    steps_since_encounter = steps_since_encounter,
    hero                  = hero,
  })
  return true
end

local function try_encounter()
  local zone = Map.object_at(player.tx, player.ty, "encounter_zone")
  if Encounter.check(zone, steps_since_encounter) then
    steps_since_encounter = 0
    local snapshot = {
      map_id = Map.id(),
      tx     = player.tx,
      ty     = player.ty,
      steps  = player.steps,
      hero   = hero,
    }
    local Combat = require("src.scenes.combat")
    SceneManager.switch(Combat, { snapshot = snapshot, enemy_id = Encounter.enemy_id(zone) })
    return true
  end
  return false
end

local function try_interact()
  if not Input.pressed("confirm") then return end
  local ftx, fty = player:facing_tile()
  local npc = Npc.at(npcs, ftx, fty)
  if npc then
    SceneManager.push(MessageBox, { text = npc.dialogue, title = npc.name })
  end
end

function Overworld.update(dt)
  local arrived = player:update(dt)
  update_camera()

  if arrived then
    steps_since_encounter = steps_since_encounter + 1
    if not try_warp() then
      try_encounter()
    end
  else
    try_interact()
  end
end

function Overworld.draw()
  Map.draw(cam_x, cam_y)
  Npc.draw(npcs, cam_x, cam_y)
  player:draw(cam_x, cam_y)

  -- HUD strip at top-left
  love.graphics.setColor(0, 0, 0, 0.72)
  love.graphics.rectangle("fill", 0, 0, 176, 38)
  love.graphics.setColor(1, 1, 0.8)
  love.graphics.print(hero.name .. "   HP " .. hero.hp .. "/" .. hero.max_hp, 8, 6)
  love.graphics.setColor(0.55, 0.55, 0.55)
  love.graphics.print("Steps: " .. player.steps, 8, 22)
  love.graphics.setColor(1, 1, 1)
end

return Overworld
