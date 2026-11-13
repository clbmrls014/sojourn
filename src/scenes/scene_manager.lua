local SceneManager = {}

local stack = {}

-- Replaces the entire stack with a single scene (used for full view changes,
-- e.g. overworld <-> combat).
function SceneManager.switch(scene, data)
  stack = { scene }
  if scene.load then scene.load(data) end
end

-- Pushes a scene on top of the stack without unloading what's beneath it
-- (used for overlays, e.g. a dialogue box over the overworld).
function SceneManager.push(scene, data)
  stack[#stack + 1] = scene
  if scene.load then scene.load(data) end
end

-- Pops the top scene off the stack and optionally hands data back to
-- whatever is now on top.
function SceneManager.pop(data)
  table.remove(stack)
  local top = stack[#stack]
  if top and top.resume then top.resume(data) end
end

function SceneManager.update(dt)
  local top = stack[#stack]
  if top and top.update then top.update(dt) end
end

function SceneManager.draw()
  for _, scene in ipairs(stack) do
    if scene.draw then scene.draw() end
  end
end

return SceneManager
