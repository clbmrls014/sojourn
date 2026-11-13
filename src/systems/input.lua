local Input = {}

local bindings = {
  up      = "up",
  down    = "down",
  left    = "left",
  right   = "right",
  confirm = "z",
  cancel  = "x",
}

local _pressed = {}

function Input.keypressed(key)
  for action, bound in pairs(bindings) do
    if key == bound then _pressed[action] = true end
  end
end

function Input.pressed(action)
  return _pressed[action] == true
end

function Input.clear()
  _pressed = {}
end

return Input
