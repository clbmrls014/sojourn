local Input        = require("src.systems.input")
local Window       = require("src.ui.window")
local SceneManager = require("src.scenes.scene_manager")

local MessageBox = {}

local CHARS_PER_SEC = 32
local SW = 640

local text, title, shown, timer

function MessageBox.load(data)
  text  = data.text
  title = data.title
  shown = 0
  timer = 0
end

function MessageBox.update(dt)
  if shown < #text then
    timer = timer + dt
    shown = math.min(#text, math.floor(timer * CHARS_PER_SEC))
  end

  if Input.pressed("confirm") or Input.pressed("cancel") then
    if shown < #text then
      shown = #text
    else
      SceneManager.pop()
    end
  end
end

function MessageBox.draw()
  local x, y, w, h = 40, 340, SW - 80, 110
  Window.draw(x, y, w, h, title)
  love.graphics.setColor(1, 1, 1)
  love.graphics.printf(text:sub(1, shown), x + 12, y + 32, w - 24)

  if shown >= #text then
    love.graphics.setColor(0.8, 0.8, 0.5)
    love.graphics.print("v", x + w - 24, y + h - 24)
    love.graphics.setColor(1, 1, 1)
  end
end

return MessageBox
