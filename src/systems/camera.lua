local Camera = {}

local SW, SH = 640, 480

local function clamp(v, lo, hi)
  return math.max(lo, math.min(hi, v))
end

-- Centers the camera on (focus_x, focus_y) in pixel space, clamped to the
-- map bounds, floored to whole pixels so tile edges never shimmer.
function Camera.follow(focus_x, focus_y, map_w_px, map_h_px)
  local x = clamp(focus_x - SW / 2, 0, math.max(0, map_w_px - SW))
  local y = clamp(focus_y - SH / 2, 0, math.max(0, map_h_px - SH))
  return math.floor(x), math.floor(y)
end

return Camera
