-- Собирает декорации острова (причал, лавку, пальмы, черновые песок и воду) в файл
-- assets/Island.rbxmx, чтобы остров был виден в редакторе Studio ещё до запуска.
-- Настоящий песок из ландшафта насыпается при запуске игры (World.buildTerrain).
-- Запуск из папки bury-a-treasure:  lune run scripts/build_island
--
-- Остров строится тем же кодом src/server/World.luau, что и в игре, поэтому
-- после изменения границ в Config.luau достаточно перезапустить этот скрипт.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Config = require("../src/shared/Config")

roblox.implementMethod("Instance", "WaitForChild", function(self, name)
	local child = self:FindFirstChild(name)
	if not child then
		error("WaitForChild: нет " .. tostring(name))
	end
	return child
end)

local game = roblox.Instance.new("DataModel")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local shared = roblox.Instance.new("Folder")
shared.Name = "Shared"
shared.Parent = ReplicatedStorage
local configModule = roblox.Instance.new("ModuleScript")
configModule.Name = "Config"
configModule.Parent = shared

local World = luau.load(fs.readFile("src/server/World.luau"), {
	debugName = "World",
	environment = {
		game = game,
		Instance = roblox.Instance,
		Enum = roblox.Enum,
		Vector3 = roblox.Vector3,
		CFrame = roblox.CFrame,
		Color3 = roblox.Color3,
		UDim2 = roblox.UDim2,
		Region3 = roblox.Region3,
		require = function(target)
			if target.Name == "Config" then
				return Config
			end
			error("неизвестный модуль " .. target.Name)
		end,
	},
})()

World.buildDecor()

local island = Workspace:FindFirstChild("Island")
if not island then
	error("остров не построен")
end

fs.writeDir("assets")
fs.writeFile("assets/Island.rbxmx", roblox.serializeModel({ island }, true))
print("assets/Island.rbxmx: " .. #island:GetDescendants() .. " объектов")
