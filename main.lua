local Input        = require("src.systems.input")
local SceneManager = require("src.scenes.scene_manager")
local Overworld    = require("src.scenes.overworld")

function love.load()
  math.randomseed(os.time())
  SceneManager.switch(Overworld)
end

function love.update(dt)
  SceneManager.update(dt)
  Input.clear()
end

function love.draw()
  SceneManager.draw()
end

function love.keypressed(key)
  if key == "escape" then love.event.quit() end
  Input.keypressed(key)
end
