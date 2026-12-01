-- Проверка собранного файла места: остров для редактора, освещение, скрипты.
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
check("стриминг выключен (маленькая карта)", Workspace.StreamingEnabled == false)

local island = Workspace:FindFirstChild("Island")
check("остров в Workspace", island ~= nil)
if island then
	local sand = island:FindFirstChild("EditorPreviewSand")
	check("черновой песок для редактора", sand ~= nil)
	if sand then
		local top = sand.CFrame.Position.Y + sand.Size.X / 2
		check(
			"верх чернового песка на уровне пляжа",
			math.abs(top - Config.GROUND_Y) < 1e-3
		)
	end
	local spawnPad = island:FindFirstChild("Spawn")
	check("точка появления", spawnPad ~= nil and spawnPad.ClassName == "SpawnLocation")
	if spawnPad then
		local p = spawnPad.CFrame.Position
		check("точка появления на причале", Grid.inRect(p.X, p.Z, Config.DOCK_AREA))
		check("точка появления над водой", p.Y > Config.GROUND_Y)
	end
	local shop = island:FindFirstChild("Shop")
	local counter = shop and shop:FindFirstChild("Counter")
	check("лавка с подсказкой", counter ~= nil and counter:FindFirstChild("ShopPrompt") ~= nil)
	local planks = 0
	local palms = 0
	local unanchored = 0
	for _, child in island:GetDescendants() do
		if child.Name == "Plank" then
			planks += 1
		elseif child.Name == "Palm" then
			palms += 1
		end
		if child:IsA("BasePart") and not child.Anchored then
			unanchored += 1
		end
	end
	check("доски причала", planks >= 20)
	check("пальмы", palms >= 10)
	check("все детали острова закреплены", unanchored == 0)
end

local lighting = game:GetService("Lighting")
check("время суток — день", math.abs(lighting.ClockTime - 14.5) < 1e-3)
check("освещение Future", lighting.Technology == roblox.Enum.Technology.Future)
check("атмосфера", lighting:FindFirstChild("Atmosphere") ~= nil)

local server = game:GetService("ServerScriptService"):FindFirstChild("Server")
check("серверный скрипт", server ~= nil and server.ClassName == "Script")
if server then
	for _, name in { "Logic", "World", "GameServer", "Shovel", "DataService" } do
		local child = server:FindFirstChild(name)
		check("серверный модуль " .. name, child ~= nil and child.ClassName == "ModuleScript")
	end
	local packages = server:FindFirstChild("Packages")
	check("ProfileStore на месте", packages ~= nil and packages:FindFirstChild("ProfileStore") ~= nil)
end

local playerScripts = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
local client = playerScripts and playerScripts:FindFirstChild("Client")
check("клиентский скрипт", client ~= nil and client.ClassName == "LocalScript")
if client then
	check("модули клиента", client:FindFirstChild("Fx") ~= nil and client:FindFirstChild("Ui") ~= nil)
end

local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
check("общие модули", shared ~= nil and #shared:GetChildren() == 6)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("place check failed")
end
