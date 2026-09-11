local defaultErrorHandler = love.errorhandler

function love.errorhandler(message)
  local trace = debug.traceback("LOVE ERROR: " .. tostring(message), 2)
  print(trace)
  if os.getenv("CINDERWEAVE_TEST") == "1" then
    return function() return 1 end
  end
  return defaultErrorHandler(message)
end

local Game = require("src.game")
local game

function love.load(args)
  love.graphics.setDefaultFilter("linear", "linear", 8)
  love.graphics.setLineStyle("smooth")
  love.math.setRandomSeed(os.time())
  game = Game.new(args or {})
end

function love.update(dt)
  game:update(math.min(dt, 1 / 20))
end

function love.draw()
  game:draw()
end

function love.keypressed(key, scancode, isrepeat)
  game:keypressed(key, scancode, isrepeat)
end

function love.keyreleased(key, scancode)
  game:keyreleased(key, scancode)
end

function love.mousepressed(x, y, button)
  game:mousepressed(x, y, button)
end

function love.mousereleased(x, y, button)
  game:mousereleased(x, y, button)
end

function love.wheelmoved(x, y)
  game:wheelmoved(x, y)
end

function love.resize(w, h)
  game:resize(w, h)
end

function love.gamepadpressed(joystick, button)
  game:gamepadpressed(joystick, button)
end

function love.quit()
  if game then return game:shutdown() end
end
