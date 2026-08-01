function love.conf(t)
  t.identity = "cinderweave"
  t.version = "11.5"
  t.console = true
  t.window.title = "Cinderweave — Shape Prototype"
  t.window.width = 1280
  t.window.height = 720
  t.window.minwidth = 960
  t.window.minheight = 540
  t.window.resizable = true
  t.window.vsync = 1
  t.window.msaa = 2
  t.modules.joystick = true
  t.modules.physics = false
  t.modules.video = false
end

