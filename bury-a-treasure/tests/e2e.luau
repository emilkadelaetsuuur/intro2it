-- Сквозной тест без Roblox Studio.
-- Запуск из папки bury-a-treasure:  lune run tests/e2e
--
-- Настоящий серверный код (src/server) и настоящий клиентский код (src/client)
-- работают в отдельных моделях данных Roblox из библиотеки Lune: одна для сервера
-- и по одной на каждого игрока. Сетевые события между ними пересылает тест,
-- проверяя, что данные пережили бы передачу по сети Roblox.
--
-- Lune знает все классы, свойства и перечисления Roblox, поэтому опечатка в
-- свойстве или неверный тип значения дают ошибку. Методы и события движка здесь
-- заменены заглушками, и каждая заглушка сверяется с официальным дампом API
-- (tests/.cache/API-Dump.json, см. README): несуществующий метод не пройдёт.
--
-- Чего тест НЕ проверяет: физику, отрисовку, настоящие анимации, ландшафт (вызовы
-- только считаются), поведение на телефоне. Это видно только в Studio.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Config = require("../src/shared/Config")
local Grid = require("../src/shared/Grid")
local Tide = require("../src/shared/Tide")
local Logic = require("../src/server/Logic")

local Instance = roblox.Instance
local Enum = roblox.Enum
local Vector3 = roblox.Vector3
local CFrame = roblox.CFrame

local passed, failed = 0, 0
local function check(name: string, condition: boolean)
	if condition then
		passed += 1
	else
		failed += 1
		print("FAIL: " .. name)
	end
end

local errors = {} -- ошибки внутри обработчиков, задач и проверки сети
local warnings = {}

---------------------------------------------------------------------------
-- Дамп API Roblox для сверки заглушек
---------------------------------------------------------------------------

local API_PATH = "tests/.cache/API-Dump.json"
local api = nil
if fs.isFile(API_PATH) then
	local dump = serde.decode("json", fs.readFile(API_PATH))
	api = {}
	for _, class in dump.Classes do
		local members = {}
		for _, member in class.Members do
			members[member.Name] = member.MemberType
		end
		api[class.Name] = { super = class.Superclass, members = members }
	end
else
	print("NOTE: нет " .. API_PATH .. " — заглушки не сверяются с API Roblox")
end

local function apiHas(className: string, member: string, kind: string): boolean
	if not api then
		return true
	end
	local current = className
	while current and api[current] do
		local found = api[current].members[member]
		if found then
			return found == kind
		end
		current = api[current].super
	end
	return false
end

---------------------------------------------------------------------------
-- Сигналы (события движка)
---------------------------------------------------------------------------

local signals = {}

local function newSignal(label: string)
	local signal = { handlers = {}, label = label }
	function signal:Connect(fn)
		table.insert(self.handlers, fn)
		local connection = { Connected = true }
		function connection.Disconnect()
			connection.Connected = false
			local index = table.find(self.handlers, fn)
			if index then
				table.remove(self.handlers, index)
			end
		end
		return connection
	end
	function signal:Fire(...)
		for _, fn in table.clone(self.handlers) do
			local ok, err = pcall(fn, ...)
			if not ok then
				table.insert(errors, self.label .. ": " .. tostring(err))
			end
		end
	end
	return signal
end

local function signalOf(instance, name: string)
	signals[instance] = signals[instance] or {}
	local signal = signals[instance][name]
	if not signal then
		signal = newSignal(instance:GetFullName() .. "." .. name)
		signals[instance][name] = signal
	end
	return signal
end

local function stubMethod(className: string, name: string, fn)
	assert(apiHas(className, name, "Function"), "в API Roblox нет метода " .. className .. ":" .. name)
	roblox.implementMethod(className, name, fn)
end

local function stubEvent(className: string, name: string)
	assert(apiHas(className, name, "Event"), "в API Roblox нет события " .. className .. "." .. name)
	roblox.implementProperty(className, name, function(self)
		return signalOf(self, name)
	end)
end

---------------------------------------------------------------------------
-- Часы и планировщик задач
---------------------------------------------------------------------------

-- Начало спокойной фазы отлива.
local clock = Config.TIDE_CYCLE * 2000 + 5
local queue = {}

local function schedule(at: number, fn, co)
	table.insert(queue, { at = at, fn = fn, co = co })
end

local function runDue()
	while true do
		local bestIndex, bestAt = nil, math.huge
		for index, entry in queue do
			if entry.at <= clock and entry.at < bestAt then
				bestIndex, bestAt = index, entry.at
			end
		end
		if not bestIndex then
			return
		end
		local entry = table.remove(queue, bestIndex)
		local ok, err
		if entry.fn then
			ok, err = pcall(entry.fn)
		else
			ok, err = coroutine.resume(entry.co)
		end
		if not ok then
			table.insert(errors, "task: " .. tostring(err))
		end
	end
end

local fakeTask = {
	delay = function(seconds: number?, fn, ...)
		local args = table.pack(...)
		schedule(clock + (seconds or 0), function()
			fn(table.unpack(args, 1, args.n))
		end)
	end,
	spawn = function(fn, ...)
		local co = coroutine.create(fn)
		local ok, err = coroutine.resume(co, ...)
		if not ok then
			table.insert(errors, "task.spawn: " .. tostring(err))
		end
		return co
	end,
	wait = function(seconds: number?)
		schedule(clock + (seconds or 0), nil, coroutine.running())
		return coroutine.yield()
	end,
}
fakeTask.defer = fakeTask.spawn

local fakeOs = setmetatable({
	clock = function()
		return clock
	end,
	time = function()
		return math.floor(clock)
	end,
}, { __index = os })

-- Детерминированный Random. Очередь serverRandom задаёт значения для сервера.
local serverRandom = {}
local lcg = 12345
local fakeRandom = {
	new = function()
		local r = {}
		function r:NextNumber(min: number?, max: number?)
			local value
			if #serverRandom > 0 then
				value = table.remove(serverRandom, 1)
			else
				lcg = (lcg * 1103515245 + 12345) % 2147483648
				value = lcg / 2147483648
			end
			if min and max then
				return min + (max - min) * value
			end
			return value
		end
		function r:NextInteger(min: number, max: number)
			return min + math.floor(r:NextNumber() * (max - min + 1))
		end
		return r
	end,
}

---------------------------------------------------------------------------
-- Миры: сервер и клиенты
---------------------------------------------------------------------------

local worlds = {}
local server
local clients = {} -- [userId] = world

local function worldOf(instance)
	local current = instance
	while current and current.ClassName ~= "DataModel" do
		current = current.Parent
	end
	for _, world in worlds do
		if world.dm == current then
			return world
		end
	end
	return nil
end

local function tostrings(...)
	local parts = {}
	for i = 1, select("#", ...) do
		table.insert(parts, tostring(select(i, ...)))
	end
	return table.concat(parts, " ")
end

local runFile

local function requireIn(world, target)
	local fake = world.fakes[target.Name]
	if fake then
		return fake
	end
	if world.cache[target] ~= nil then
		return world.cache[target]
	end
	local path = target:GetAttribute("SourcePath")
	assert(path, "у модуля " .. target:GetFullName() .. " нет исходника")
	local result = runFile(world, path, target)
	world.cache[target] = result
	return result
end

function runFile(world, path: string, scriptInstance)
	local env = {
		game = world.game,
		workspace = world.dm:GetService("Workspace"),
		script = scriptInstance,
		require = function(target)
			return requireIn(world, target)
		end,
		task = fakeTask,
		os = fakeOs,
		Random = fakeRandom,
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
		Region3 = roblox.Region3,
		warn = function(...)
			table.insert(warnings, world.kind .. ": " .. tostrings(...))
		end,
	}
	local fn = luau.load(fs.readFile(path), { debugName = path, environment = env })
	return fn()
end

local function module(parent, name: string, path: string, className: string?)
	local instance = Instance.new(className or "ModuleScript")
	instance.Name = name
	instance:SetAttribute("SourcePath", path)
	instance.Parent = parent
	return instance
end

local function makeWorld(kind: string)
	local dm = Instance.new("DataModel")
	local world = { kind = kind, dm = dm, game = dm, cache = {}, fakes = {}, terrainCalls = 0, sounds = 0 }
	local workspace = dm:GetService("Workspace")
	local terrain = Instance.new("Terrain")
	terrain.Name = "Terrain"
	terrain.Parent = workspace

	local shared = Instance.new("Folder")
	shared.Name = "Shared"
	shared.Parent = dm:GetService("ReplicatedStorage")
	for _, name in { "Config", "Grid", "Loot", "Tide", "Net", "ChestModels" } do
		module(shared, name, "src/shared/" .. name .. ".luau")
	end
	table.insert(worlds, world)
	return world
end

local function makeCharacter(world, name: string)
	local model = Instance.new("Model")
	model.Name = name
	local humanoid = Instance.new("Humanoid")
	humanoid.Health = 100
	humanoid.WalkSpeed = 16
	humanoid.Parent = model
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Parent = model
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.2, 1, 1)
	head.Parent = model
	model.Parent = world.dm:GetService("Workspace")
	return model
end

local function placeCharacter(character, x: number, z: number)
	local root = character:FindFirstChild("HumanoidRootPart")
	root.CFrame = CFrame.new(x, 3, z)
	root.Position = Vector3.new(x, 3, z)
	local head = character:FindFirstChild("Head")
	head.CFrame = CFrame.new(x, 4.5, z)
	head.Position = Vector3.new(x, 4.5, z)
end

---------------------------------------------------------------------------
-- Сеть: пересылка с проверкой, что данные переживут передачу Roblox
---------------------------------------------------------------------------

local network = {}

-- Roblox теряет данные в смешанных таблицах (число и строка в ключах) и в
-- массивах с дырами, а функции передать нельзя вовсе.
local function validate(value, where: string, depth: number?)
	depth = depth or 0
	local kind = type(value)
	if kind == "function" or kind == "thread" then
		table.insert(errors, where .. ": в сетевом событии функция")
		return
	end
	if kind == "number" and value ~= value then
		table.insert(errors, where .. ": NaN в сетевом событии")
		return
	end
	if kind ~= "table" then
		return
	end
	if depth > 10 then
		table.insert(errors, where .. ": слишком глубокая таблица")
		return
	end
	local hasNumber, hasString, count, maxIndex = false, false, 0, 0
	for key, child in value do
		count += 1
		if type(key) == "number" then
			hasNumber = true
			maxIndex = math.max(maxIndex, key)
		elseif type(key) == "string" then
			hasString = true
		else
			table.insert(errors, where .. ": ключ типа " .. type(key))
		end
		validate(child, where .. "." .. tostring(key), depth + 1)
	end
	if hasNumber and hasString then
		table.insert(
			errors,
			where .. ": смешанная таблица (Roblox потеряет часть данных)"
		)
	elseif hasNumber and maxIndex ~= count then
		table.insert(errors, where .. ": массив с дырами")
	end
end

local function copy(value)
	if type(value) ~= "table" then
		return value
	end
	local result = {}
	for key, child in value do
		result[key] = copy(child)
	end
	return result
end

local function packCopy(name: string, ...)
	local args = table.pack(...)
	for i = 1, args.n do
		validate(args[i], name .. "#" .. i)
		args[i] = copy(args[i])
	end
	return args
end

local function deliverToClient(client, name: string, args)
	table.insert(network, function()
		local remote = client.dm:GetService("ReplicatedStorage"):FindFirstChild("Remotes"):FindFirstChild(name)
		signalOf(remote, "OnClientEvent"):Fire(table.unpack(args, 1, args.n))
	end)
	client.received[name] = (client.received[name] or 0) + 1
	client.last[name] = args
end

local function pump()
	local guard = 0
	while #network > 0 and guard < 10000 do
		guard += 1
		local fn = table.remove(network, 1)
		fn()
	end
end

---------------------------------------------------------------------------
-- Заглушки движка (каждая сверена с дампом API)
---------------------------------------------------------------------------

stubMethod("Instance", "WaitForChild", function(self, name)
	local child = self:FindFirstChild(name)
	if not child then
		error("WaitForChild: нет " .. tostring(name) .. " в " .. self:GetFullName())
	end
	return child
end)
stubMethod("Instance", "GetPropertyChangedSignal", function(self, property)
	return signalOf(self, "Changed:" .. property)
end)
stubEvent("Instance", "ChildAdded")
stubMethod("Workspace", "GetServerTimeNow", function()
	return clock
end)
stubMethod("Players", "GetPlayers", function(self)
	local list = {}
	for _, child in self:GetChildren() do
		if child.ClassName == "Player" then
			table.insert(list, child)
		end
	end
	return list
end)
stubMethod("Players", "GetPlayerByUserId", function(self, userId)
	for _, child in self:GetChildren() do
		if child.ClassName == "Player" and child.UserId == userId then
			return child
		end
	end
	return nil
end)
stubEvent("Players", "PlayerAdded")
stubEvent("Players", "PlayerRemoving")
stubEvent("Player", "CharacterAdded")
local kicks = {}
stubMethod("Player", "Kick", function(self, message)
	table.insert(kicks, tostring(message))
end)
stubEvent("Humanoid", "Died")
local guidCounter = 0
stubMethod("HttpService", "GenerateGUID", function()
	guidCounter += 1
	return string.format("guid-%04d", guidCounter)
end)
stubEvent("RunService", "Heartbeat")
stubEvent("RunService", "RenderStepped")
stubEvent("GuiButton", "Activated")
stubEvent("GuiObject", "InputBegan")
stubEvent("GuiObject", "InputEnded")
stubEvent("UserInputService", "InputBegan")
stubEvent("UserInputService", "InputEnded")
stubEvent("ProximityPromptService", "PromptTriggered")
stubEvent("Tool", "Activated")
stubEvent("Tool", "Deactivated")
stubEvent("RemoteEvent", "OnServerEvent")
stubEvent("RemoteEvent", "OnClientEvent")

stubMethod("RemoteEvent", "FireServer", function(remote, ...)
	local client = worldOf(remote)
	local args = packCopy(remote.Name, ...)
	client.sent[remote.Name] = (client.sent[remote.Name] or 0) + 1
	table.insert(network, function()
		local serverRemote =
			server.dm:GetService("ReplicatedStorage"):FindFirstChild("Remotes"):FindFirstChild(remote.Name)
		signalOf(serverRemote, "OnServerEvent"):Fire(client.serverPlayer, table.unpack(args, 1, args.n))
	end)
end)
stubMethod("RemoteEvent", "FireClient", function(remote, player, ...)
	local args = packCopy(remote.Name, ...)
	local client = clients[player.UserId]
	if client then
		deliverToClient(client, remote.Name, args)
	end
end)
stubMethod("RemoteEvent", "FireAllClients", function(remote, ...)
	local args = packCopy(remote.Name, ...)
	for _, client in clients do
		deliverToClient(client, remote.Name, args)
	end
end)

stubMethod("Humanoid", "EquipTool", function(humanoid, tool)
	local character = humanoid.Parent
	tool.Parent = character
	signalOf(character, "ChildAdded"):Fire(tool)
	-- Лопата "реплицируется" клиенту владельца.
	for _, client in clients do
		if client.serverPlayer.Character == character then
			local old = client.character:FindFirstChild("Shovel")
			if old then
				old:Destroy()
			end
			local mirror = Instance.new("Tool")
			mirror.Name = "Shovel"
			mirror.Parent = client.character
			signalOf(client.character, "ChildAdded"):Fire(mirror)
		end
	end
end)

local terrainStats = { server = { fills = 0 }, client = { fills = 0 } }
for _, name in { "FillBlock", "FillCylinder", "FillBall" } do
	stubMethod("Terrain", name, function(terrain, ...)
		local world = worldOf(terrain)
		world.terrainCalls += 1
		local args = table.pack(...)
		local material = args[args.n]
		assert(
			typeof(material) == "EnumItem",
			name .. ": последний аргумент должен быть Enum.Material"
		)
	end)
end
stubMethod("Terrain", "ReadVoxels", function()
	return { { { Enum.Material.Air } } }, { { { 0 } } }
end)

stubMethod("PVInstance", "PivotTo", function(model, target)
	local old = model.WorldPivot
	local delta = target * old:Inverse()
	for _, child in model:GetDescendants() do
		if child:IsA("BasePart") then
			child.CFrame = delta * child.CFrame
		end
	end
	model.WorldPivot = target
end)
stubMethod("PVInstance", "GetPivot", function(model)
	return model.WorldPivot
end)
local emitted = 0
stubMethod("ParticleEmitter", "Emit", function(_, count)
	emitted += count
end)
local played = {}
stubMethod("Sound", "Play", function(sound)
	played[sound.SoundId] = (played[sound.SoundId] or 0) + 1
end)
stubMethod("Debris", "AddItem", function(_, instance, lifetime)
	schedule(clock + (lifetime or 10), function()
		instance:Destroy()
	end)
end)
stubMethod("CollectionService", "GetTagged", function(service, tag)
	local list = {}
	for _, child in service.Parent:GetDescendants() do
		if child:HasTag(tag) then
			table.insert(list, child)
		end
	end
	return list
end)
stubMethod("StarterGui", "SetCoreGuiEnabled", function() end)

---------------------------------------------------------------------------
-- Запуск сервера
---------------------------------------------------------------------------

server = makeWorld("server")
local savedData = {}
server.fakes.DataService = {
	load = function(player)
		savedData[player.UserId] = savedData[player.UserId] or Logic.newData()
		return savedData[player.UserId]
	end,
	release = function(player)
		server.released = (server.released or 0) + 1
	end,
}
local serverScript =
	module(server.dm:GetService("ServerScriptService"), "Server", "src/server/init.server.luau", "Script")
for _, name in { "Logic", "World", "GameServer", "Shovel", "DataService" } do
	module(serverScript, name, "src/server/" .. name .. ".luau")
end

local ok, err = pcall(runFile, server, "src/server/init.server.luau", serverScript)
check("сервер запустился: " .. tostring(err), ok)

local sws = server.dm:GetService("Workspace")
local island = sws:FindFirstChild("Island")
check("остров построен", island ~= nil)
check(
	"черновой песок убран при запуске",
	island and island:FindFirstChild("EditorPreviewSand") == nil
)
check("ландшафт насыпан", server.terrainCalls >= 5)
check(
	"лавка с подсказкой",
	island and island:FindFirstChild("Shop") and island.Shop.Counter:FindFirstChild("ShopPrompt") ~= nil
)
local remotesFolder = server.dm:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
check("сетевые события созданы", remotesFolder ~= nil and #remotesFolder:GetChildren() >= 25)
local gameServer = requireIn(server, serverScript:FindFirstChild("GameServer"))
local logic = gameServer.logic

---------------------------------------------------------------------------
-- Игроки
---------------------------------------------------------------------------

local function step(dt: number)
	clock += dt
	runDue()
	signalOf(server.dm:GetService("RunService"), "Heartbeat"):Fire(dt)
	for _, client in clients do
		signalOf(client.dm:GetService("RunService"), "RenderStepped"):Fire(dt)
	end
	pump()
end

local function run(seconds: number, dt: number?)
	local stepSize = dt or 0.05
	for _ = 1, math.ceil(seconds / stepSize) do
		step(stepSize)
	end
end

local function addPlayer(userId: number, name: string, touch: boolean)
	local players = server.dm:GetService("Players")
	local serverPlayer = Instance.new("Player")
	serverPlayer.Name = name
	serverPlayer.UserId = userId
	serverPlayer.DisplayName = name
	serverPlayer.Parent = players
	local backpack = Instance.new("Backpack")
	backpack.Parent = serverPlayer
	serverPlayer.Character = makeCharacter(server, name)

	local client = makeWorld("client")
	client.received, client.last, client.sent = {}, {}, {}
	client.serverPlayer = serverPlayer
	local localPlayer = Instance.new("Player")
	localPlayer.Name = name
	localPlayer.UserId = userId
	localPlayer.Parent = client.dm:GetService("Players")
	local playerGui = Instance.new("PlayerGui")
	playerGui.Parent = localPlayer
	client.character = makeCharacter(client, name)
	localPlayer.Character = client.character
	client.localPlayer = localPlayer
	client.playerGui = playerGui
	local playersProxy = { LocalPlayer = localPlayer }
	local proxy = {}
	function proxy:GetService(serviceName: string)
		if serviceName == "Players" then
			return playersProxy
		end
		return client.dm:GetService(serviceName)
	end
	client.game = proxy
	local uis = client.dm:GetService("UserInputService")
	uis.TouchEnabled = touch
	client.dm:GetService("Workspace").CurrentCamera.ViewportSize = roblox.Vector2.new(1280, 720)

	-- Сетевые события, как их видит клиент.
	local remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	for _, remote in remotesFolder:GetChildren() do
		local mirror = Instance.new("RemoteEvent")
		mirror.Name = remote.Name
		mirror.Parent = remotes
	end
	remotes.Parent = client.dm:GetService("ReplicatedStorage")

	local scripts = Instance.new("Folder")
	scripts.Name = "PlayerScripts"
	scripts.Parent = localPlayer
	local clientScript = module(scripts, "Client", "src/client/init.client.luau", "LocalScript")
	module(clientScript, "Fx", "src/client/Fx.luau")
	module(clientScript, "Ui", "src/client/Ui.luau")

	clients[userId] = client
	placeCharacter(serverPlayer.Character, 0, -128)
	placeCharacter(client.character, 0, -128)

	signalOf(players, "PlayerAdded"):Fire(serverPlayer)
	local okClient, errClient = pcall(runFile, client, "src/client/init.client.luau", clientScript)
	check(name .. ": клиент запустился " .. tostring(errClient), okClient)
	pump()
	run(0.5)
	return client
end

local function moveTo(client, x: number, z: number)
	placeCharacter(client.serverPlayer.Character, x, z)
	placeCharacter(client.character, x, z)
end

local function hud(client)
	return client.playerGui:FindFirstChild("HUD"):FindFirstChild("Root")
end

local function findText(root, pattern: string)
	for _, child in root:GetDescendants() do
		if (child:IsA("TextLabel") or child:IsA("TextButton")) and string.find(child.Text, pattern) then
			return child
		end
	end
	return nil
end

local function buttonsWithText(root, text: string)
	local list = {}
	for _, child in root:GetDescendants() do
		if child:IsA("TextButton") and child.Text == text then
			table.insert(list, child)
		end
	end
	return list
end

local function click(button)
	signalOf(button, "Activated"):Fire()
	pump()
end

local function holdDig(client, seconds: number)
	local dig = hud(client):FindFirstChild("Dig")
	local input = { UserInputType = Enum.UserInputType.Touch, KeyCode = Enum.KeyCode.Space }
	signalOf(dig, "InputBegan"):Fire(input)
	run(seconds)
	signalOf(client.dm:GetService("UserInputService"), "InputEnded"):Fire(input)
	run(0.1)
end

local function pressKey(client, keyCode)
	local input = { UserInputType = Enum.UserInputType.Keyboard, KeyCode = keyCode }
	local uis = client.dm:GetService("UserInputService")
	signalOf(uis, "InputBegan"):Fire(input, false)
	run(0.05)
	signalOf(uis, "InputEnded"):Fire(input)
	run(0.1)
end

---------------------------------------------------------------------------
-- 1. Вход
---------------------------------------------------------------------------

local alice = addPlayer(1, "Alice", true)
check("Алиса в правилах", logic.players[1] ~= nil)
check("Алисе пришло состояние", (alice.received.State or 0) >= 1)
check("Алисе пришли ямы", (alice.received.Holes or 0) == 1)
check("интерфейс построен", hud(alice) ~= nil)
check("монет 0", hud(alice).Coins.Amount.Text == "0")
check("лопата в руке на сервере", alice.serverPlayer.Character:FindFirstChild("Shovel") ~= nil)
check("лопата у клиента", alice.character:FindFirstChild("Shovel") ~= nil)
check("таблица лидеров", alice.serverPlayer:FindFirstChild("leaderstats") ~= nil)
check(
	"подсказка новичку",
	hud(alice).Hint.Visible == true and string.find(hud(alice).Hint.Text, "dig") ~= nil
)
check(
	"крест «копай здесь»",
	alice.dm:GetService("Workspace").ClientFx:FindFirstChild("DigHereMark") ~= nil
)
check("отлив показан", string.find(hud(alice).Tide:FindFirstChildOfClass("TextLabel").Text, "tide") ~= nil)

---------------------------------------------------------------------------
-- 2. Копание кнопкой и клавишей
---------------------------------------------------------------------------

moveTo(alice, 10, 10)
local sentBefore = alice.sent.Dig or 0
holdDig(alice, 1.3)
check("удержание кнопки шлёт удары", (alice.sent.Dig or 0) - sentBefore >= 3)
check("сундук найден", (alice.received.Found or 0) == 1)
check("в трюме один сундук", #logic.players[1].data.Items == 1)
check("карточка находки показана", hud(alice).Found.Visible == true)
check("взмах лопатой", alice.character.Shovel:FindFirstChild("toolanim") ~= nil)
check("ямы роются в ландшафте клиента", alice.terrainCalls > 0)
run(6)
check("карточка исчезла", hud(alice).Found.Visible == false)
check(
	"крест убран после первой находки",
	alice.dm:GetService("Workspace").ClientFx:FindFirstChild("DigHereMark") == nil
)
check("подсказка: закопать", string.find(hud(alice).Hint.Text, "BURY") ~= nil)
local firstItem = logic.players[1].data.Items[1]
local firstName = requireIn(alice, alice.dm:GetService("ReplicatedStorage").Shared.Loot).displayName(
	firstItem,
	Config.CHESTS,
	Config.VARIANTS,
	Config.MUTATIONS
)
local nameFound = false
for _, child in hud(alice).Hold:GetDescendants() do
	if child:IsA("TextLabel") and child.Text == firstName then
		nameFound = true
	end
end
check("сундук в списке трюма: " .. firstName, nameFound)
check("эффекты почищены", #alice.dm:GetService("Workspace").ClientFx:GetChildren() <= 3)

-- Палец отпущен, но событие отпускания потерялось: копание всё равно останавливается.
moveTo(alice, -60, 10)
local lostTouch = { UserInputType = Enum.UserInputType.Touch, KeyCode = Enum.KeyCode.Space }
signalOf(hud(alice).Dig, "InputBegan"):Fire(lostTouch)
run(0.5)
lostTouch.UserInputState = Enum.UserInputState.End
run(0.2)
sentBefore = alice.sent.Dig or 0
run(1)
check(
	"потерянное отпускание не оставляет лопату махать",
	(alice.sent.Dig or 0) == sentBefore
)

-- Клавиша E.
moveTo(alice, 20, 20)
sentBefore = alice.sent.Dig or 0
local input = { UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode.E }
signalOf(alice.dm:GetService("UserInputService"), "InputBegan"):Fire(input, false)
run(0.8)
signalOf(alice.dm:GetService("UserInputService"), "InputEnded"):Fire(input)
run(0.5)
check("клавиша E копает", (alice.sent.Dig or 0) - sentBefore >= 2)
sentBefore = alice.sent.Dig or 0
signalOf(alice.dm:GetService("UserInputService"), "InputBegan"):Fire(input, true)
run(0.5)
check("E в чате не копает", (alice.sent.Dig or 0) == sentBefore)

---------------------------------------------------------------------------
-- 3. Закапывание из интерфейса
---------------------------------------------------------------------------

moveTo(alice, 30, 30)
local buryButtons = buttonsWithText(hud(alice).Hold, "BURY")
check("кнопка BURY есть", #buryButtons >= 1)
click(buryButtons[1])
run(2.2)
check("тайник на сервере", select(1, logic:countStashes(logic.players[1])) == 1)
check("подсказки закончились", hud(alice).Hint.Visible == false)
check(
	"метка своего тайника у клиента",
	#alice.dm:GetService("Workspace").ClientFx.MyStashes:GetChildren() == 1
)
local coins0 = logic.players[1].data.Coins
run(5)
check("доход идёт", logic.players[1].data.Coins > coins0)
check("монеты в интерфейсе", hud(alice).Coins.Amount.Text ~= "0")
check("доход в секунду показан", string.find(hud(alice).Coins.Rate.Text, "/ sec") ~= nil)

---------------------------------------------------------------------------
-- 4. Второй игрок, тревога, кража, погоня, захват
---------------------------------------------------------------------------

local bob = addPlayer(2, "Bob", false)
check("Боб вошёл", logic.players[2] ~= nil)
logic.players[1].data.Stats.Buried = 10
-- Снимаем защиту новичка с первого тайника Алисы.
for _, stash in logic.stashes do
	stash.protectedUntil = 0
end

moveTo(bob, 36, 30)
holdDig(bob, 0.5)
check("Алиса получила тревогу", (alice.received.Alarm or 0) >= 1)
check("тревога в интерфейсе", string.find(hud(alice).Toast.Text, "ALARM") ~= nil)

moveTo(bob, 30, 30)
holdDig(bob, 2.6)
check("Боб несёт сундук", logic.players[2].carrying ~= nil)
local carried = bob.serverPlayer.Character:FindFirstChild("CarriedChest")
check("сундук над головой вора", carried ~= nil)
check("вор подсвечен", bob.serverPlayer.Character:FindFirstChild("ThiefHighlight") ~= nil)
check(
	"вор замедлен",
	math.abs(bob.serverPlayer.Character.Humanoid.WalkSpeed - 16 * Config.THIEF_SPEED_MULT) < 1e-6
)
check("баннер погони у владельца", hud(alice).Chase.Visible == true)
check("баннер погони у вора", hud(bob).Chase.Visible == true)

moveTo(alice, 33, 30)
holdDig(alice, 0.5)
check("Алиса поймала вора", logic.players[2].carrying == nil)
check("сундук над головой убран", bob.serverPlayer.Character:FindFirstChild("CarriedChest") == nil)
check("скорость вора восстановлена", bob.serverPlayer.Character.Humanoid.WalkSpeed == 16)
run(0.3)
check("баннер погони скрыт", hud(alice).Chase.Visible == false)

---------------------------------------------------------------------------
-- 5. Детектор и ловушка
---------------------------------------------------------------------------

local aliceItem = nil
for _, item in logic.players[1].data.Items do
	aliceItem = item
end
logic.players[1].data.Traps = 1
logic:sync(logic.players[1], clock)
run(0.3)
moveTo(alice, -40, 40)
click(buttonsWithText(hud(alice).Hold, "Trap: OFF (1)")[1])
check("ловушка взведена", findText(hud(alice).Hold, "Trap: ON") ~= nil)
click(buttonsWithText(hud(alice).Hold, "BURY")[1])
run(2.2)
check("тайник с ловушкой", logic.players[1].data.Traps == 0)

moveTo(bob, -38, 40)
run(3)
pressKey(bob, Enum.KeyCode.Q)
check("детектор ответил", (bob.received.Detect or 0) >= 1)
check(
	"детектор: горячо или прямо тут",
	bob.last.Detect and (bob.last.Detect[1] == "here" or bob.last.Detect[1] == "hot")
)

moveTo(bob, -40, 40)
holdDig(bob, 0.4)
check("ловушка сработала у Боба", (bob.received.Trap or 0) >= 1)
local bobRoot = bob.character:FindFirstChild("HumanoidRootPart")
check("Боба подбросило", bobRoot.AssemblyLinearVelocity.Y > 50)

---------------------------------------------------------------------------
-- 6. Лавка
---------------------------------------------------------------------------

moveTo(alice, 0, -138)
signalOf(alice.dm:GetService("ProximityPromptService"), "PromptTriggered"):Fire(island.Shop.Counter.ShopPrompt)
check("лавка открылась", hud(alice).Shop.Visible == true)
logic.players[1].data.Coins = 5000
local shovelButton = nil
for _, candidate in buttonsWithText(hud(alice).Shop, "BUY") do
	if findText(candidate.Parent, Config.SHOVELS[2].name) then
		shovelButton = candidate
	end
end
check("в лавке есть строка следующей лопаты", shovelButton ~= nil)
click(shovelButton)
run(0.5)
check("лопата куплена", logic.players[1].data.Shovel == 2)
local tool = alice.serverPlayer.Character:FindFirstChild("Shovel")
check("в руке новая лопата", tool ~= nil and tool:GetAttribute("Level") == 2)
click(buttonsWithText(hud(alice).Shop, "X")[1])
check("лавка закрылась", hud(alice).Shop.Visible == false)

---------------------------------------------------------------------------
-- 7. Отлив: сундуки на виду
---------------------------------------------------------------------------

-- Алиса закапывает сундук и ждёт, когда отлив обнажит его четверть.
moveTo(alice, 60, -60)
local remaining = buttonsWithText(hud(alice).Hold, "BURY")
if #remaining == 0 then
	table.insert(logic.players[1].data.Items, { Id = "extra", Chest = "PearlCase" })
	logic:sync(logic.players[1], clock)
	run(0.3)
	remaining = buttonsWithText(hud(alice).Hold, "BURY")
end
click(remaining[1])
run(2.2)
local cx, cz = Grid.worldToCell(60, -60, Config.CELL_SIZE)
local sx, sz = Grid.cellCenter(cx, cz, Config.CELL_SIZE)
local sector = Tide.sectorOf(sx, sz)
local guard = 0
while not (Tide.state(clock, Config).phase == "low" and Tide.state(clock, Config).sector == sector) and guard < 3000 do
	run(1, 0.5)
	guard += 1
end
run(1, 0.25)
check("наступил отлив нужной четверти", Tide.state(clock, Config).phase == "low")
local exposed = sws:FindFirstChild("ExposedChests")
check("обнажённый сундук виден всем", exposed ~= nil and #exposed:GetChildren() >= 1)
check("подпись EXPOSED", exposed and findText(exposed, "EXPOSED") ~= nil)
check(
	"в интерфейсе отлив",
	string.find(hud(alice).Tide:FindFirstChildOfClass("TextLabel").Text, "LOW TIDE") ~= nil
)
while Tide.state(clock, Config).phase == "low" do
	run(1, 0.5)
end
run(1, 0.25)
check("после отлива сундуки снова скрыты", #exposed:GetChildren() == 0)

---------------------------------------------------------------------------
-- 8. Выход
---------------------------------------------------------------------------

signalOf(server.dm:GetService("Players"), "PlayerRemoving"):Fire(bob.serverPlayer)
bob.serverPlayer.Parent = nil
clients[2] = nil
run(1)
check("Боб вышел из правил", logic.players[2] == nil)
check("данные Боба отпущены", (server.released or 0) >= 1)

---------------------------------------------------------------------------
-- Итог
---------------------------------------------------------------------------

for _, message in errors do
	print("ERROR: " .. message)
end
for _, message in warnings do
	print("WARN: " .. message)
end
check("нет ошибок в обработчиках и сети", #errors == 0)
check("нет предупреждений сервера", #warnings == 0)
check("никого не выкинуло", #kicks == 0)
check("звуки играли", next(played) ~= nil)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("e2e failed")
end
