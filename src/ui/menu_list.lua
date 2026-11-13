local Input = require("src.systems.input")

local MenuList = {}
MenuList.__index = MenuList

local ITEM_H  = 24
local PADDING = 8

function MenuList.new(items, x, y, w)
  return setmetatable({
    items  = items,
    cursor = 1,
    x = x, y = y, w = w,
  }, MenuList)
end

function MenuList:update()
  if Input.pressed("up") then
    self.cursor = ((self.cursor - 2) % #self.items) + 1
  elseif Input.pressed("down") then
    self.cursor = (self.cursor % #self.items) + 1
  end

  if Input.pressed("confirm") then
    return self.items[self.cursor]
  end
  return nil
end

function MenuList:draw()
  local h = #self.items * ITEM_H + PADDING * 2

  love.graphics.setColor(0.08, 0.08, 0.18, 0.95)
  love.graphics.rectangle("fill", self.x, self.y, self.w, h)
  love.graphics.setColor(0.75, 0.65, 0.25)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", self.x, self.y, self.w, h)
  love.graphics.setLineWidth(1)

  for i, item in ipairs(self.items) do
    local iy = self.y + PADDING + (i - 1) * ITEM_H
    if i == self.cursor then
      love.graphics.setColor(1, 0.9, 0.3)
      love.graphics.print("> " .. item, self.x + PADDING, iy)
    else
      love.graphics.setColor(0.8, 0.8, 0.8)
      love.graphics.print("  " .. item, self.x + PADDING, iy)
    end
  end

  love.graphics.setColor(1, 1, 1)
end

return MenuList
