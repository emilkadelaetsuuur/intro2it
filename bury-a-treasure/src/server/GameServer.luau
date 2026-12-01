-- Связка правил игры (Logic) с Roblox: игроки, персонажи, сетевые события,
-- сохранение, лопата в руке, сундук над головой вора, сундуки на виду при отливе.
-- Правила здесь не принимаются — только передаются в Logic и обратно.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Loot = require(Shared:WaitForChild("Loot"))
local Tide = require(Shared:WaitForChild("Tide"))
local NetModule = require(Shared:WaitForChild("Net"))
local ChestModels = require(Shared:WaitForChild("ChestModels"))

local Logic = require(script.Parent:WaitForChild("Logic"))
local Shovel = require(script.Parent:WaitForChild("Shovel"))
local DataService = require(script.Parent:WaitForChild("DataService"))

local GameServer = {}

local DEFAULT_WALK_SPEED = 16
local TICK_INTERVAL = 0.2
local DIG_REACH = 3 -- лопата копает землю перед персонажем, а не под ним

local Net
local logic
local rng = Random.new()

local joined: { [Player]: boolean } = {}
local ready: { [Player]: boolean } = {}
local initialized: { [Player]: boolean } = {}
local pending: { [Player]: { any } } = {} -- личные события до загрузки клиента
local carryModels: { [number]: Model } = {}
local exposedModels: { [string]: Model } = {}
local exposedFolder: Folder

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

-- Позиция берётся на сервере: клиенту в этом не доверяем.
local function positionOf(userId: number): (number?, number?)
	local player = Players:GetPlayerByUserId(userId)
	local root = player and rootOf(player)
	if not root then
		return nil, nil
	end
	local p = root.Position
	return p.X, p.Z
end

-- Точка перед персонажем: туда бьёт лопата и туда же закапывается сундук.
local function digPointOf(player: Player): (number?, number?)
	local root = rootOf(player)
	if not root then
		return nil, nil
	end
	local look = root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	local point = root.Position
	if flat.Magnitude > 0.01 then
		point += flat.Unit * DIG_REACH
	end
	return point.X, point.Z
end

local function humanoidOf(userId: number): Humanoid?
	local player = Players:GetPlayerByUserId(userId)
	local character = player and player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

---------------------------------------------------------------------------
-- Лопата
---------------------------------------------------------------------------

local function giveShovel(player: Player)
	local data = logic.players[player.UserId] and logic.players[player.UserId].data
	if not data then
		return
	end
	local character = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	-- Убираем старую лопату, где бы она ни была.
	for _, container in { character, backpack } do
		if container then
			for _, child in container:GetChildren() do
				if child:IsA("Tool") and child.Name == "Shovel" then
					child:Destroy()
				end
			end
		end
	end
	if not backpack then
		return
	end
	local tool = Shovel.build(data.Shovel)
	tool.Parent = backpack
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		humanoid:EquipTool(tool)
	end
end

---------------------------------------------------------------------------
-- Сундук над головой вора
---------------------------------------------------------------------------

local function dropCarry(thiefId: number)
	local model = carryModels[thiefId]
	if model then
		model:Destroy()
		carryModels[thiefId] = nil
	end
	local humanoid = humanoidOf(thiefId)
	if humanoid then
		humanoid.WalkSpeed = DEFAULT_WALK_SPEED
	end
	local player = Players:GetPlayerByUserId(thiefId)
	local character = player and player.Character
	local highlight = character and character:FindFirstChild("ThiefHighlight")
	if highlight then
		highlight:Destroy()
	end
end

local function attachCarry(thiefId: number, item)
	dropCarry(thiefId)
	local player = Players:GetPlayerByUserId(thiefId)
	local character = player and player.Character
	local head = character and character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return
	end
	local model = ChestModels.build(item.Chest, item.Var, { anchored = false, scale = 0.8, effects = true })
	model.Name = "CarriedChest"
	model:PivotTo(head.CFrame * CFrame.new(0, head.Size.Y / 2 + 0.3, 0))
	local body = model:FindFirstChild("Body") :: BasePart
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = body
	weld.Parent = body
	model.Parent = character
	carryModels[thiefId] = model

	local highlight = Instance.new("Highlight")
	highlight.Name = "ThiefHighlight"
	highlight.FillColor = Color3.fromRGB(255, 60, 60)
	highlight.FillTransparency = 0.7
	highlight.OutlineColor = Color3.fromRGB(255, 90, 90)
	highlight.Parent = character

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = DEFAULT_WALK_SPEED * Config.THIEF_SPEED_MULT
	end
end

---------------------------------------------------------------------------
-- Сундуки на виду при отливе
---------------------------------------------------------------------------

local function syncExposed()
	local wanted = {}
	for _, entry in logic:exposedList() do
		wanted[entry.key] = entry
	end
	for key, model in exposedModels do
		if not wanted[key] then
			model:Destroy()
			exposedModels[key] = nil
		end
	end
	for key, entry in wanted do
		if not exposedModels[key] then
			local model = ChestModels.build(entry.chest, entry.var, { anchored = true, effects = true })
			local x, z = Grid.cellCenter(entry.cx, entry.cz, Config.CELL_SIZE)
			model:PivotTo(
				CFrame.new(x, Config.GROUND_Y - 0.8, z) * CFrame.Angles(math.rad(-12), rng:NextNumber() * 6, 0)
			)
			local body = model:FindFirstChild("Body") :: BasePart
			local gui = Instance.new("BillboardGui")
			gui.Size = UDim2.fromOffset(120, 28)
			gui.StudsOffset = Vector3.new(0, 3, 0)
			gui.AlwaysOnTop = true
			gui.MaxDistance = 90
			local text = Instance.new("TextLabel")
			text.Size = UDim2.fromScale(1, 1)
			text.BackgroundTransparency = 1
			text.Text = "EXPOSED!"
			text.Font = Enum.Font.FredokaOne
			text.TextScaled = true
			text.TextColor3 = Color3.fromRGB(120, 230, 255)
			text.TextStrokeTransparency = 0.2
			text.Parent = gui
			gui.Parent = body
			model.Parent = exposedFolder
			exposedModels[key] = model
		end
	end
end

---------------------------------------------------------------------------
-- Доставка событий
---------------------------------------------------------------------------

local function updateLeaderstats(player: Player)
	local p = logic.players[player.UserId]
	local stats = player:FindFirstChild("leaderstats")
	if not p or not stats then
		return
	end
	local coins = stats:FindFirstChild("Coins") :: IntValue
	local stolen = stats:FindFirstChild("Stolen") :: IntValue
	coins.Value = p.data.Coins
	stolen.Value = p.data.Stats.Stolen
end

-- Серверная реакция на некоторые события правил.
local function react(event)
	local args = event.args
	if event.name == "ChaseStart" then
		attachCarry(args[1], args[3])
	elseif event.name == "ChaseEnd" then
		dropCarry(args[1])
	elseif event.name == "Bought" and args[1] == "shovel" or event.name == "Reborn" then
		local player = Players:GetPlayerByUserId(event.to)
		if player then
			giveShovel(player)
		end
	end
end

local function deliver(event)
	react(event)
	local remote = Net[event.name]
	if not remote then
		warn("Нет сетевого события " .. tostring(event.name))
		return
	end
	local to = event.to
	if to == "all" then
		remote:FireAllClients(table.unpack(event.args, 1, event.args.n))
	elseif type(to) == "number" then
		local player = Players:GetPlayerByUserId(to)
		if player and initialized[player] then
			remote:FireClient(player, table.unpack(event.args, 1, event.args.n))
		elseif player then
			pending[player] = pending[player] or {}
			table.insert(pending[player], event)
		end
		if player and (event.name == "State" or event.name == "Coins") then
			updateLeaderstats(player)
		end
	elseif type(to) == "table" and to.near then
		local center = Vector3.new(to.near.x, Config.GROUND_Y, to.near.z)
		for _, player in Players:GetPlayers() do
			local root = rootOf(player)
			if root and (root.Position - center).Magnitude <= to.near.r then
				remote:FireClient(player, table.unpack(event.args, 1, event.args.n))
			end
		end
	end
end

local function flush()
	for _, event in logic:drain() do
		local ok, err = pcall(deliver, event)
		if not ok then
			warn("Ошибка при отправке " .. tostring(event.name) .. ": " .. tostring(err))
		end
	end
end

---------------------------------------------------------------------------
-- Игроки
---------------------------------------------------------------------------

-- Клиент готов и данные загружены: отправляем всё, что ему нужно.
local function tryInit(player: Player)
	if initialized[player] or not ready[player] or not joined[player] then
		return
	end
	initialized[player] = true
	Net.Holes:FireClient(player, logic:holesList())
	for _, event in pending[player] or {} do
		Net[event.name]:FireClient(player, table.unpack(event.args, 1, event.args.n))
	end
	pending[player] = nil
	local p = logic.players[player.UserId]
	if p then
		logic:sync(p, now())
	end
	-- Идущие погони, чтобы новичок видел, кто вор.
	for _, q in logic.players do
		if q.carrying then
			Net.ChaseStart:FireClient(player, q.uid, q.carrying.ownerId, q.carrying.item, q.carrying.untilT)
		end
	end
	flush()
end

local function onCharacterAdded(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	if not humanoid then
		return
	end
	humanoid.WalkSpeed = DEFAULT_WALK_SPEED
	player:WaitForChild("Backpack", 10)
	if joined[player] then
		giveShovel(player)
	end
	-- Вор погиб или переродился — сундук возвращается владельцу.
	humanoid.Died:Connect(function()
		local p = logic.players[player.UserId]
		if p and p.carrying then
			logic:endChase(p, "left", now())
			flush()
		end
	end)
end

local function onPlayerAdded(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = stats
	local stolen = Instance.new("IntValue")
	stolen.Name = "Stolen"
	stolen.Parent = stats
	stats.Parent = player

	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)

	local data = DataService.load(player)
	if not data or player.Parent ~= Players then
		return
	end
	logic:join(player.UserId, player.DisplayName, data, now())
	joined[player] = true
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
	updateLeaderstats(player)
	tryInit(player)
	flush()
end

local function onPlayerRemoving(player: Player)
	if joined[player] then
		logic:leave(player.UserId, now())
		flush()
	end
	dropCarry(player.UserId)
	joined[player] = nil
	ready[player] = nil
	initialized[player] = nil
	pending[player] = nil
	DataService.release(player)
end

---------------------------------------------------------------------------
-- Запросы клиентов
---------------------------------------------------------------------------

local function withPosition(player: Player, fn: (number, number) -> ())
	local x, z = positionOf(player.UserId)
	if x and z then
		fn(x, z)
	end
	flush()
end

local function withDigPoint(player: Player, fn: (number, number) -> ())
	local x, z = digPointOf(player)
	if x and z then
		fn(x, z)
	end
	flush()
end

local function connectRequests()
	Net.Ready.OnServerEvent:Connect(function(player)
		ready[player] = true
		tryInit(player)
	end)
	Net.Dig.OnServerEvent:Connect(function(player)
		withDigPoint(player, function(x, z)
			logic:dig(player.UserId, x, z, now())
		end)
	end)
	Net.Bury.OnServerEvent:Connect(function(player, itemId, withTrap)
		withDigPoint(player, function(x, z)
			logic:bury(player.UserId, itemId, withTrap, x, z, now())
		end)
	end)
	Net.Decoy.OnServerEvent:Connect(function(player)
		withDigPoint(player, function(x, z)
			logic:buryDecoy(player.UserId, x, z, now())
		end)
	end)
	Net.Sell.OnServerEvent:Connect(function(player, itemId)
		withPosition(player, function(x, z)
			logic:sell(player.UserId, itemId, x, z, now())
		end)
	end)
	Net.SellJunk.OnServerEvent:Connect(function(player)
		withPosition(player, function(x, z)
			logic:sellJunk(player.UserId, x, z, now())
		end)
	end)
	Net.Buy.OnServerEvent:Connect(function(player, what)
		withPosition(player, function(x, z)
			logic:buy(player.UserId, what, x, z, now())
		end)
	end)
	Net.Rebirth.OnServerEvent:Connect(function(player)
		logic:rebirth(player.UserId, now())
		flush()
	end)
	Net.UseDetector.OnServerEvent:Connect(function(player)
		withPosition(player, function(x, z)
			logic:detect(player.UserId, x, z, now())
		end)
	end)
end

---------------------------------------------------------------------------
-- Запуск
---------------------------------------------------------------------------

function GameServer.start()
	Net = NetModule.setup()

	logic = Logic.new({
		Config = Config,
		Grid = Grid,
		Loot = Loot,
		Tide = Tide,
		random = function()
			return rng:NextNumber()
		end,
		newId = function()
			return HttpService:GenerateGUID(false)
		end,
		position = positionOf,
		unix = os.time,
	})
	GameServer.logic = logic

	exposedFolder = Instance.new("Folder")
	exposedFolder.Name = "ExposedChests"
	exposedFolder.Parent = Workspace

	connectRequests()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < TICK_INTERVAL then
			return
		end
		acc = 0
		local ok, err = pcall(function()
			logic:tick(now())
			flush()
			syncExposed()
		end)
		if not ok then
			warn("Ошибка в такте игры: " .. tostring(err))
		end
	end)
end

return GameServer
