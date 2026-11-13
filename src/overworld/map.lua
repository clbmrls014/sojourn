local sti      = require("src.lib.sti.init")
local MapFiles = require("src.data.maps")

local Map = {}

local TILE_SIZE = 32

local current
local current_id

function Map.load(map_id)
  current    = sti(assert(MapFiles[map_id], "Unknown map: " .. tostring(map_id)))
  current_id = map_id
end

function Map.id()
  return current_id
end

function Map.cols()
  return current.width
end

function Map.rows()
  return current.height
end

function Map.is_walkable(tx, ty)
  if tx < 1 or ty < 1 or tx > current.width or ty > current.height then
    return false
  end
  local row = current.layers.collision.data[ty]
  if row and row[tx] then return false end
  return not Map.object_at(tx, ty, "npc")
end

-- Returns every object of `otype` on the current map's object layer.
function Map.objects(otype)
  local list = {}
  for _, o in ipairs(current.layers.objects.objects) do
    if o.type == otype then
      list[#list + 1] = o
    end
  end
  return list
end

-- Returns the first object of `otype` (or any type if omitted) whose
-- rectangle covers tile (tx, ty).
function Map.object_at(tx, ty, otype)
  local px = (tx - 1) * TILE_SIZE
  local py = (ty - 1) * TILE_SIZE
  for _, o in ipairs(current.layers.objects.objects) do
    if (not otype or o.type == otype)
      and px >= o.x and px < o.x + o.width
      and py >= o.y and py < o.y + o.height then
      return o
    end
  end
  return nil
end

function Map.update(dt)
  current:update(dt)
end

function Map.draw(cam_x, cam_y)
  current:draw(-cam_x, -cam_y)
end

Map.TILE_SIZE = TILE_SIZE

return Map
