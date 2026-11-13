local Input    = require("src.systems.input")
local Window   = require("src.ui.window")
local MenuList = require("src.ui.menu_list")
local Actor    = require("src.combat.actor")

local Battle = {}
Battle.__index = Battle

local SW, SH = 640, 480

local function damage(attacker, defender)
  return math.max(1, attacker.atk * 2 - defender.def + math.random(-2, 2))
end

function Battle.new(hero_data, enemy_data)
  local self = setmetatable({}, Battle)
  self.hero  = Actor.new(hero_data)
  self.enemy = Actor.new(enemy_data)
  self.phase   = "player_input"
  self.log     = "A wild " .. enemy_data.name .. " appears!"
  self.timer   = 0
  self.outcome = nil
  self.menu    = MenuList.new({"Fight"}, 400, 380, 200)
  return self
end

-- Returns "victory" or "defeat" when the battle ends, nil while ongoing.
function Battle:update(dt)
  if self.phase == "player_input" then
    local choice = self.menu:update()
    if choice == "Fight" then
      local dmg = damage(self.hero, self.enemy)
      self.enemy:take_damage(dmg)
      self.log   = "Hero strikes for " .. dmg .. " damage!"
      self.phase = "hero_act"
      self.timer = 1.2
    end

  elseif self.phase == "hero_act" then
    self.timer = self.timer - dt
    if self.timer <= 0 then
      if not self.enemy:is_alive() then
        self.log     = "Victory!"
        self.outcome = "victory"
        self.phase   = "result"
        self.timer   = 1.5
      else
        local dmg = damage(self.enemy, self.hero)
        self.hero:take_damage(dmg)
        self.log   = self.enemy.name .. " strikes for " .. dmg .. " damage!"
        self.phase = "enemy_act"
        self.timer = 1.2
      end
    end

  elseif self.phase == "enemy_act" then
    self.timer = self.timer - dt
    if self.timer <= 0 then
      if not self.hero:is_alive() then
        self.log     = "Defeated..."
        self.outcome = "defeat"
        self.phase   = "result"
        self.timer   = 1.5
      else
        self.log   = ""
        self.phase = "player_input"
      end
    end

  elseif self.phase == "result" then
    self.timer = self.timer - dt
    if self.timer <= 0 then
      return self.outcome
    end
  end

  return nil
end

function Battle:draw()
  -- background
  love.graphics.setColor(0.04, 0.04, 0.14)
  love.graphics.rectangle("fill", 0, 0, SW, SH)

  -- enemy sprite placeholder (upper-center)
  if self.enemy:is_alive() then
    love.graphics.setColor(0.2, 0.7, 0.25)
    love.graphics.rectangle("fill", 255, 80, 90, 90)
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", 255, 80, 90, 90)
    love.graphics.setLineWidth(1)
  end

  -- hero sprite placeholder (lower-right, back-view style)
  love.graphics.setColor(0.9, 0.8, 0.15)
  love.graphics.rectangle("fill", 460, 190, 70, 90)
  love.graphics.setColor(0, 0, 0, 0.6)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", 460, 190, 70, 90)
  love.graphics.setLineWidth(1)

  -- enemy info (top-left)
  Window.draw(20, 20, 210, 64, self.enemy.name)
  love.graphics.setColor(0.7, 1, 0.7)
  love.graphics.print("HP  " .. self.enemy.hp .. " / " .. self.enemy.max_hp, 28, 46)

  -- hero info (top-right)
  Window.draw(410, 20, 210, 64, self.hero.name)
  love.graphics.setColor(0.7, 1, 0.7)
  love.graphics.print("HP  " .. self.hero.hp .. " / " .. self.hero.max_hp, 418, 46)

  -- battle log
  Window.draw(20, 300, SW - 40, 60)
  love.graphics.setColor(1, 1, 1)
  love.graphics.print(self.log, 28, 316)

  -- command menu shown only while waiting for player input
  if self.phase == "player_input" then
    self.menu:draw()
  end

  love.graphics.setColor(1, 1, 1)
end

return Battle
