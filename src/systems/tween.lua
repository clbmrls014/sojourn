local tween = {}

function tween.lerp(a, b, t)
  return a + (b - a) * t
end

return tween
