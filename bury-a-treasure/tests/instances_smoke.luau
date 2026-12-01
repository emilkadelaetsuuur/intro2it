-- Дымовой тест острова и клиента без Roblox Studio.
-- Запуск из папки bury-a-treasure:  lune run tests/instances_smoke
--
-- Настоящие файлы src/server/World.luau и src/client/init.client.luau выполняются
-- на библиотеке Lune, которая знает все классы, свойства и перечисления Roblox.
-- Опечатка в имени свойства, неверный тип значения или несуществующий Enum здесь
-- дают ошибку. Тест НЕ проверяет, как это выглядит и удобно ли играть: движка,
-- отрисовки и настоящего ввода тут нет, методы и события движка — заглушки.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Config = require("../src/shared/Config")
local Grid = require("../src/shared/Grid")

local passed, failed = 0, 0
local function check(name: string, condition: boolean)
	if condition then
		passed += 1
	else
		failed += 1
		print("FAIL: " .. name)
	end
end

---------------------------------------------------------------------------
-- Поддельные часы и планировщик
---------------------------------------------------------------------------

local clock = 5000
local queue = {}

local function advance(seconds: number)
	local target = clock + seconds
	while true do
		local bestIndex, bestTime = nil, math.huge
		for index, entry in queue do
			if entry.time <= target and entry.time < bestTime then
				bestIndex, bestTime = index, entry.time
			end
		end
		if not bestIndex then
			break
		end
		local entry = table.remove(queue, bestIndex)
		clock = math.max(clock, entry.time)
		if entry.fn then
			entry.fn()
		else
			local ok, err = coroutine.resume(entry.co)
			if not ok then
				error("ошибка в фоновой задаче: " .. tostring(err))
			end
		end
	end
	clock = target
end

local fakeTask = {
	delay = function(seconds: number, fn: () -> ())
		table.insert(queue, { time = clock + seconds, fn = fn })
	end,
	spawn = function(fn: () -> ())
		local co = coroutine.create(fn)
		local ok, err = coroutine.resume(co)
		if not ok then
			error("ошибка в task.spawn: " .. tostring(err))
		end
	end,
	wait = function(seconds: number)
		table.insert(queue, { time = clock + seconds, co = coroutine.running() })
		coroutine.yield()
	end,
}

---------------------------------------------------------------------------
-- Заглушки методов и событий движка
---------------------------------------------------------------------------

local function signal()
	local handlers = {}
	return {
		handlers = handlers,
		Connect = function(_, fn)
			table.insert(handlers, fn)
		end,
	}
end

local activated = signal() -- все подписки на нажатия кнопок
local buttonInputBegan = signal()
local inputBegan = signal()
local inputEnded = signal()
local tweens = 0
local emitted = 0

roblox.implementMethod("Instance", "WaitForChild", function(self, name)
	local child = self:FindFirstChild(name)
	if not child then
		error("WaitForChild: нет " .. tostring(name) .. " в " .. self:GetFullName())
	end
	return child
end)
roblox.implementMethod("Workspace", "GetServerTimeNow", function()
	return clock
end)
roblox.implementMethod("TweenService", "Create", function(_, instance, _info, goals)
	tweens += 1
	-- Присваиваем конечные значения: так проверяются имена и типы свойств.
	for property, value in goals do
		instance[property] = value
	end
	return {
		Play = function() end,
	}
end)
roblox.implementMethod("Debris", "AddItem", function(_, instance, lifetime)
	table.insert(queue, {
		time = clock + lifetime,
		fn = function()
			instance:Destroy()
		end,
	})
end)
roblox.implementMethod("ParticleEmitter", "Emit", function(_, count)
	emitted += count
end)
roblox.implementProperty("GuiButton", "Activated", function()
	return activated
end)
roblox.implementProperty("GuiObject", "InputBegan", function()
	return buttonInputBegan
end)
roblox.implementProperty("UserInputService", "InputBegan", function()
	return inputBegan
end)
roblox.implementProperty("UserInputService", "InputEnded", function()
	return inputEnded
end)

local game = roblox.Instance.new("DataModel")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local localPlayer = roblox.Instance.new("Player")
localPlayer.Name = "Tester"
localPlayer.Parent = Players
local playerGui = roblox.Instance.new("PlayerGui")
playerGui.Parent = localPlayer
-- Свойство LocalPlayer в библиотеке заглушить нельзя, поэтому скриптам отдаётся
-- обёртка над game, которая подменяет только сервис Players.
local gameProxy = {}
function gameProxy:GetService(name: string)
	if name == "Players" then
		return { LocalPlayer = localPlayer }
	end
	return game:GetService(name)
end

-- Папка Shared с модулями-пустышками: require подменён и ищет модуль по имени.
local sharedFolder = roblox.Instance.new("Folder")
sharedFolder.Name = "Shared"
sharedFolder.Parent = ReplicatedStorage
for _, name in { "Config", "Grid", "Loot", "Net" } do
	local module = roblox.Instance.new("ModuleScript")
	module.Name = name
	module.Parent = sharedFolder
end

local fired = {} -- что клиент отправил серверу
local clientHandlers = {} -- обработчики событий от сервера
local fakeNet = {}
for _, name in
	{
		"Ready",
		"Dig",
		"Bury",
		"Sell",
		"BuyShovel",
		"State",
		"Coins",
		"HoleUpdate",
		"Hit",
		"ChestFound",
		"RarityFlash",
		"BuryStart",
		"Toast",
		"Alarm",
	}
do
	local remote = {
		OnClientEvent = {
			Connect = function(_, fn)
				clientHandlers[name] = fn
			end,
		},
	}
	function remote:FireServer(...)
		table.insert(fired, { name = name, args = { ... } })
	end
	fakeNet[name] = remote
end

local modules = {
	Config = Config,
	Grid = Grid,
	Net = {
		get = function()
			return fakeNet
		end,
	},
}

local function environment()
	return {
		game = gameProxy,
		workspace = Workspace,
		task = fakeTask,
		Instance = roblox.Instance,
		Enum = roblox.Enum,
		Vector2 = roblox.Vector2,
		Vector3 = roblox.Vector3,
		CFrame = roblox.CFrame,
		Color3 = roblox.Color3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		NumberRange = roblox.NumberRange,
		NumberSequence = roblox.NumberSequence,
		ColorSequence = roblox.ColorSequence,
		TweenInfo = {
			new = function(...)
				return { ... }
			end,
		},
		require = function(target)
			local module = modules[target.Name]
			if not module then
				error("в тесте нет модуля " .. target.Name)
			end
			return module
		end,
	}
end

local function load(path: string)
	return luau.load(fs.readFile(path), { debugName = path, environment = environment() })
end

local function countFired(name: string): number
	local n = 0
	for _, entry in fired do
		if entry.name == name then
			n += 1
		end
	end
	return n
end

---------------------------------------------------------------------------
-- Остров
---------------------------------------------------------------------------

local World = load("src/server/World.luau")()
World.build()

local island = Workspace:FindFirstChild("Island")
check("остров создан", island ~= nil)
if island then
	local sand = island:FindFirstChild("Sand")
	local dock = island:FindFirstChild("Dock")
	local spawnPad = island:FindFirstChild("Spawn")
	check(
		"есть песок, причал и точка появления",
		sand ~= nil and dock ~= nil and spawnPad ~= nil
	)

	if sand and dock and spawnPad then
		local sandTop = sand.CFrame.Position.Y + sand.Size.Y / 2
		check("верх песка на высоте GROUND_Y", math.abs(sandTop - Config.GROUND_Y) < 1e-6)

		local dig = Config.DIG_AREA
		local sandMinX, sandMaxX = sand.CFrame.Position.X - sand.Size.X / 2, sand.CFrame.Position.X + sand.Size.X / 2
		local sandMinZ, sandMaxZ = sand.CFrame.Position.Z - sand.Size.Z / 2, sand.CFrame.Position.Z + sand.Size.Z / 2
		check(
			"вся зона копания лежит на песке",
			sandMinX <= dig.minX and sandMaxX >= dig.maxX and sandMinZ <= dig.minZ and sandMaxZ >= dig.maxZ
		)

		check(
			"точка появления внутри зоны причала",
			Grid.inRect(spawnPad.CFrame.Position.X, spawnPad.CFrame.Position.Z, Config.DOCK_AREA)
		)
		check(
			"точка появления не в зоне копания",
			not Grid.inRect(spawnPad.CFrame.Position.X, spawnPad.CFrame.Position.Z, Config.DIG_AREA)
		)

		local area = Config.DOCK_AREA
		check(
			"причал совпадает с зоной причала из Config",
			math.abs(dock.Size.X - (area.maxX - area.minX)) < 1e-6
				and math.abs(dock.Size.Z - (area.maxZ - area.minZ)) < 1e-6
				and math.abs(dock.CFrame.Position.X - (area.minX + area.maxX) / 2) < 1e-6
				and math.abs(dock.CFrame.Position.Z - (area.minZ + area.maxZ) / 2) < 1e-6
		)

		local anchored = true
		for _, child in island:GetChildren() do
			if child:IsA("BasePart") and not child.Anchored then
				anchored = false
			end
		end
		check("все части острова закреплены", anchored)
	end

	local before = #Workspace:GetChildren()
	World.build()
	check(
		"повторный вызов не строит второй остров",
		#Workspace:GetChildren() == before
	)
end

---------------------------------------------------------------------------
-- Клиент
---------------------------------------------------------------------------

load("src/client/init.client.luau")()

check("клиент сообщил серверу о готовности", countFired("Ready") == 1)

local hud = playerGui:FindFirstChild("HUD")
check("интерфейс создан", hud ~= nil)
local coins = hud:FindFirstChild("Coins")
local listFrame = hud:FindFirstChild("Panel"):FindFirstChild("List")
local shop = hud:FindFirstChild("Shop")
local fx = Workspace:FindFirstChild("ClientFx")
local markers = fx:FindFirstChild("MyStashes")

local function rows(): number
	local n = 0
	for _, child in listFrame:GetChildren() do
		if child:IsA("Frame") then
			n += 1
		end
	end
	return n
end

local function fxParts(): number
	local n = 0
	for _, child in fx:GetChildren() do
		if child:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

-- Состояние с сундуками всех редкостей: каждая строка и метка должны построиться.
local hold = {}
for index, chest in Config.CHESTS do
	if index <= Config.HOLD_SIZE then
		table.insert(hold, { id = "item-" .. index, chestId = chest.id })
	end
end
clientHandlers.State({
	coins = 1234567,
	shovel = 1,
	digPower = 1,
	hold = hold,
	stashes = {
		{ cx = 1, cz = 2, chestId = "GoldfangChest", buriedAt = clock },
		{ cx = -3, cz = 7, chestId = "SurfKingHoard", buriedAt = clock },
	},
})
check("монеты с разделителями тысяч", coins.Text == "1 234 567 coins")
check("строки: трюм и тайники", rows() == #hold + 2)
check("метки своих тайников", #markers:GetChildren() == 2)
check(
	"кнопка лавки показывает следующую лопату",
	string.find(shop.Text, Config.SHOVELS[2].name, 1, true) ~= nil
)

-- Нажимаем все кнопки: в трюме по две на сундук, плюс лавка.
for _, handler in activated.handlers do
	handler()
end
check("кнопки Bury отправляют запрос", countFired("Bury") == #hold)
check("кнопки Sell отправляют запрос", countFired("Sell") == #hold)
check("кнопка лавки отправляет запрос", countFired("BuyShovel") == 1)
local buryArgsOk = true
for _, entry in fired do
	if entry.name == "Bury" and typeof(entry.args[1]) ~= "string" then
		buryArgsOk = false
	end
end
check("в запросе Bury передаётся id предмета", buryArgsOk)

-- Повторная отрисовка не копит старые строки и метки.
clientHandlers.State({ coins = 5, shovel = #Config.SHOVELS, digPower = 1, hold = {}, stashes = {} })
check("пустое состояние: строк нет", rows() == 0)
check("пустое состояние: меток нет", #markers:GetChildren() == 0)
check("последняя лопата: покупать нечего", shop.Text == "Best shovel owned")

clientHandlers.Coins(999)
check("обновление монет", coins.Text == "999 coins")

-- Ямы: копается -> открытая -> холмик -> исчезла.
local baseline = fxParts()
clientHandlers.HoleUpdate(3, 4, "digging", 0.66)
check("начатая яма нарисована", fxParts() == baseline + 1)
clientHandlers.HoleUpdate(3, 4, "digging", 0.33)
check(
	"следующий удар заменяет рисунок, а не добавляет",
	fxParts() == baseline + 1
)
clientHandlers.HoleUpdate(
	3,
	4,
	"open",
	clock + Config.HOLE_OPEN_TIME,
	clock + Config.HOLE_OPEN_TIME + Config.MOUND_TIME
)
check("открытая яма нарисована", fxParts() == baseline + 1)
advance(Config.HOLE_OPEN_TIME + 1)
check("яма стала холмиком", fxParts() == baseline + 1)
advance(Config.MOUND_TIME + 1)
check("холмик исчез", fxParts() == baseline)

clientHandlers.HoleUpdate(5, 5, "digging", 0.5)
clientHandlers.HoleUpdate(5, 5, "clear")
check("сброс недокопанной ямы", fxParts() == baseline)

clientHandlers.HoleUpdate(6, 6, "digging", 0.5)
advance(Config.DIGGING_RESET_TIME + 1)
check("недокопанная яма зарастает сама", fxParts() == baseline)

clientHandlers.HoleUpdate(7, 7, "mound", clock + 10)
check("холмик от закапывания нарисован", fxParts() == baseline + 1)
advance(11)
check("холмик от закапывания исчез", fxParts() == baseline)

-- Эффекты для каждой редкости.
for _, rarity in Config.RARITIES do
	clientHandlers.RarityFlash(1, 1, rarity.id)
	clientHandlers.BuryStart(42, 2, 2, rarity.id, Config.BURY_TIME)
end
check("вспышки и закапывание анимируются", tweens == #Config.RARITIES * 2)
clientHandlers.Hit(0, 0)
check("всплеск песка", emitted > 0)
advance(10)
check("временные эффекты убираются", fxParts() == baseline)

-- Сообщения.
local toast = hud:FindFirstChild("Toast")
for _, chest in Config.CHESTS do
	clientHandlers.ChestFound(chest.id, false)
end
clientHandlers.ChestFound("SurfKingHoard", true)
check("сообщение о краже", string.find(toast.Text, "Stolen: Surf King Hoard", 1, true) ~= nil)
clientHandlers.ChestFound("NoSuchChest", false)
check(
	"неизвестный сундук не ломает клиент",
	string.find(toast.Text, "Stolen", 1, true) ~= nil
)
clientHandlers.Toast("hello")
check("обычное сообщение", toast.Text == "hello")
advance(4)
check("сообщение гаснет", toast.Text == "")
clientHandlers.Alarm(1, 2, "GoldfangChest")
check("тревога показана", string.find(toast.Text, "ALARM", 1, true) ~= nil and fxParts() == baseline + 1)
advance(7)
check("луч тревоги убран", fxParts() == baseline)

-- Удержание кнопки копания пальцем; второй палец (джойстик) не прерывает.
local Enum = roblox.Enum
local digFinger = { UserInputType = Enum.UserInputType.Touch, KeyCode = Enum.KeyCode.Space }
local moveFinger = { UserInputType = Enum.UserInputType.Touch, KeyCode = Enum.KeyCode.Space }
local function fire(sig, ...)
	for _, handler in sig.handlers do
		handler(...)
	end
end

local digsBefore = countFired("Dig")
advance(2)
check("без нажатия копание не идёт", countFired("Dig") == digsBefore)
fire(buttonInputBegan, digFinger)
advance(2)
local digsHeld = countFired("Dig")
check("при удержании идут удары", digsHeld >= digsBefore + 4)
fire(inputEnded, moveFinger)
advance(1)
check("отпускание другого пальца не прерывает", countFired("Dig") > digsHeld)
fire(inputEnded, digFinger)
local digsReleased = countFired("Dig")
advance(2)
check("после отпускания удары прекращаются", countFired("Dig") == digsReleased)

-- Клавиша E.
local keyE = { UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode.E }
fire(inputBegan, keyE, true)
advance(1)
check("E в чате (gameProcessed) не копает", countFired("Dig") == digsReleased)
fire(inputBegan, keyE, false)
advance(1)
check("E копает", countFired("Dig") > digsReleased)
fire(inputEnded, keyE)
local digsKey = countFired("Dig")
advance(1)
check("отпустил E — стоп", countFired("Dig") == digsKey)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("instances smoke test failed")
end
