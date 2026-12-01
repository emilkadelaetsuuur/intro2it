-- Проверка собранного файла места: остров лежит в Workspace и детали стоят
-- на своих местах после записи в файл и обратного чтения.
-- Запуск из папки bury-a-treasure после сборки:
--   rojo build -o BuryATreasure.rbxlx
--   lune run tests/place_check BuryATreasure.rbxlx

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Config = require("../src/shared/Config")
local Grid = require("../src/shared/Grid")

local path = process.args[1] or "BuryATreasure.rbxlx"
local game = roblox.deserializePlace(fs.readFile(path))

local passed, failed = 0, 0
local function check(name: string, condition: boolean)
	if condition then
		passed += 1
	else
		failed += 1
		print("FAIL: " .. name)
	end
end

local Workspace = game:GetService("Workspace")
local island = Workspace:FindFirstChild("Island")
check("остров в Workspace", island ~= nil)

if island then
	local sand = island:FindFirstChild("Sand")
	local dock = island:FindFirstChild("Dock")
	local spawnPad = island:FindFirstChild("Spawn")
	check(
		"песок, причал и точка появления на месте",
		sand ~= nil and dock ~= nil and spawnPad ~= nil
	)

	if sand and dock and spawnPad then
		local sandTop = sand.CFrame.Position.Y + sand.Size.Y / 2
		check("верх песка на высоте GROUND_Y", math.abs(sandTop - Config.GROUND_Y) < 1e-4)

		local dig = Config.DIG_AREA
		check(
			"песок по центру зоны копания",
			math.abs(sand.CFrame.Position.X - (dig.minX + dig.maxX) / 2) < 1e-4
				and math.abs(sand.CFrame.Position.Z - (dig.minZ + dig.maxZ) / 2) < 1e-4
		)
		check(
			"песок не в начале координат по высоте",
			math.abs(sand.CFrame.Position.Y) > 1
		)
		check(
			"точка появления на причале",
			Grid.inRect(spawnPad.CFrame.Position.X, spawnPad.CFrame.Position.Z, Config.DOCK_AREA)
		)
		check("точка появления — SpawnLocation", spawnPad.ClassName == "SpawnLocation")
		check("детали закреплены", sand.Anchored and dock.Anchored and spawnPad.Anchored)
	end
end

local server = game:GetService("ServerScriptService"):FindFirstChild("Server")
check("серверный скрипт на месте", server ~= nil and server.ClassName == "Script")
local client = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
check("клиентский скрипт на месте", client ~= nil and client:FindFirstChild("Client") ~= nil)
local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
check("общие модули на месте", shared ~= nil and #shared:GetChildren() == 4)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("place check failed")
end
