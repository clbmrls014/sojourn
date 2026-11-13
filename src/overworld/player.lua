local Map   = require("src.overworld.map")
local Input = require("src.systems.input")
local tween = require("src.systems.tween")

local Player = {}
Player.__index = Player

local MOVE_TIME = 0.1

local DIRS = {
  { name = "up",    dx =  0, dy = -1 },
  { name = "down",  dx =  0, dy =  1 },
  { name = "left",  dx = -1, dy =  0 },
  { name = "right", dx =  1, dy =  0 },
}

local DIR_BY_NAME = {}
for _, d in ipairs(DIRS) do
  DIR_BY_NAME[d.name] = d
end

function Player.new(tx, ty)
  local px, py = (tx - 1) * Map.TILE_SIZE, (ty - 1) * Map.TILE_SIZE
  return setmetatable({
    tx      = tx,
    ty      = ty,
    px      = px,
    py      = py,
    from_px = px,
    from_py = py,
    steps   = 0,
    facing  = "down",
    moving  = false,
    t       = 0,
  }, Player)
end

-- Returns true on the exact frame the player finishes moving into a new
-- tile. Returns false while idle or mid-move.
function Player:update(dt)
  if self.moving then
    self.t = self.t + dt / MOVE_TIME
    if self.t >= 1 then
      self.t      = 1
      self.px     = self.target_px
      self.py     = self.target_py
      self.moving = false
      return true
    end
    self.px = tween.lerp(self.from_px, self.target_px, self.t)
    self.py = tween.lerp(self.from_py, self.target_py, self.t)
    return false
  end

  for _, d in ipairs(DIRS) do
    if Input.pressed(d.name) then
      self.facing = d.name
      local ntx, nty = self.tx + d.dx, self.ty + d.dy
      if Map.is_walkable(ntx, nty) then
        self.from_px, self.from_py = self.px, self.py
        self.tx, self.ty = ntx, nty
        self.target_px   = (ntx - 1) * Map.TILE_SIZE
        self.target_py   = (nty - 1) * Map.TILE_SIZE
        self.t           = 0
        self.moving      = true
        self.steps       = self.steps + 1
      end
      return false
    end
  end
  return false
end

-- Tile coordinates of the tile the player is facing.
function Player:facing_tile()
  local d = DIR_BY_NAME[self.facing]
  return self.tx + d.dx, self.ty + d.dy
end

function Player:draw(cam_x, cam_y)
  local pad = 5
  love.graphics.setColor(0.95, 0.85, 0.15)
  love.graphics.rectangle("fill",
    self.px - cam_x + pad,
    self.py - cam_y + pad,
    Map.TILE_SIZE - pad * 2,
    Map.TILE_SIZE - pad * 2)
  love.graphics.setColor(1, 1, 1)
end

return Player
