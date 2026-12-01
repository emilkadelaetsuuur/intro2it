-- Точка входа сервера.
local World = require(script:WaitForChild("World"))
local GameServer = require(script:WaitForChild("GameServer"))

World.build()
GameServer.start()
