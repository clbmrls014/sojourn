local Map = require("src.overworld.map")

local Npc = {}

-- Builds the list of NPC entities ({tx, ty, name, dialogue}) from the
-- current map's object layer.
function Npc.load_all()
  local list = {}
  for _, o in ipairs(Map.objects("npc")) do
    list[#list + 1] = {
      tx       = o.x / Map.TILE_SIZE + 1,
      ty       = o.y / Map.TILE_SIZE + 1,
      name     = o.name,
      dialogue = o.properties.dialogue,
    }
  end
  return list
end

function Npc.at(list, tx, ty)
  for _, npc in ipairs(list) do
    if npc.tx == tx and npc.ty == ty then
      return npc
    end
  end
  return nil
end

function Npc.draw(list, cam_x, cam_y)
  local pad = 6
  love.graphics.setColor(0.55, 0.75, 0.95)
  for _, npc in ipairs(list) do
    local px = (npc.tx - 1) * Map.TILE_SIZE
    local py = (npc.ty - 1) * Map.TILE_SIZE
    love.graphics.rectangle("fill",
      px - cam_x + pad, py - cam_y + pad,
      Map.TILE_SIZE - pad * 2, Map.TILE_SIZE - pad * 2)
  end
  love.graphics.setColor(1, 1, 1)
end

return Npc
