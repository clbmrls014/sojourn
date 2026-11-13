local Window = {}

function Window.draw(x, y, w, h, title)
  love.graphics.setColor(0.08, 0.08, 0.18, 0.95)
  love.graphics.rectangle("fill", x, y, w, h)
  love.graphics.setColor(0.75, 0.65, 0.25)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", x, y, w, h)
  love.graphics.setLineWidth(1)
  if title then
    love.graphics.setColor(1, 1, 0.8)
    love.graphics.print(title, x + 8, y + 6)
  end
  love.graphics.setColor(1, 1, 1)
end

return Window
