-- Остров серой коробки.
--
-- buildDecor() собирает модель "Island" из деталей: причал, лавка с крабом-
-- продавцом, пальмы, указатели, точка появления, а также плоские "черновые"
-- песок и вода для редактора. Эта модель сохранена в assets/Island.rbxmx, поэтому
-- видна в Studio ещё до запуска (её пересобирает scripts/build_island.luau).
--
-- buildTerrain() при запуске игры насыпает настоящий остров из ландшафта
-- (Terrain) и убирает черновые песок и воду. Копать ямы клиенты будут прямо в нём.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local World = {}

local SAND = Color3.fromRGB(232, 212, 160)
local WOOD = Color3.fromRGB(150, 104, 62)
local WOOD_DARK = Color3.fromRGB(110, 76, 44)

local function part(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = parent
	return p
end

local function label(adornee: BasePart, text: string, offsetY: number, size: UDim2)
	local gui = Instance.new("BillboardGui")
	gui.Size = size
	gui.StudsOffset = Vector3.new(0, offsetY, 0)
	gui.MaxDistance = 140
	gui.LightInfluence = 0
	gui.Parent = adornee

	local text_ = Instance.new("TextLabel")
	text_.Size = UDim2.fromScale(1, 1)
	text_.BackgroundTransparency = 1
	text_.Text = text
	text_.TextScaled = true
	text_.Font = Enum.Font.FredokaOne
	text_.TextColor3 = Color3.fromRGB(255, 244, 214)
	text_.TextStrokeTransparency = 0.2
	text_.Parent = gui
end

local function sign(text: string, x: number, z: number, parent: Instance)
	local post = part({
		Name = "SignPost",
		Size = Vector3.new(0.5, 5, 0.5),
		CFrame = CFrame.new(x, Config.GROUND_Y + 2.5, z),
		Color = WOOD_DARK,
		Material = Enum.Material.Wood,
	}, parent)
	local board = part({
		Name = "SignBoard",
		Size = Vector3.new(7, 2.4, 0.4),
		CFrame = CFrame.new(x, Config.GROUND_Y + 4.6, z),
		Color = WOOD,
		Material = Enum.Material.WoodPlanks,
	}, parent)
	label(board, text, 0, UDim2.fromOffset(220, 70))
	return post
end

-- Пальма: изогнутый ствол из сегментов, листья веером, кокосы.
local function palm(x: number, z: number, height: number, lean: number, parent: Instance)
	local model = Instance.new("Model")
	model.Name = "Palm"
	local segments = 6
	local segmentLength = height / segments
	local cf = CFrame.new(x, Config.GROUND_Y - 0.5, z) * CFrame.Angles(0, lean, 0)
	for i = 1, segments do
		local bend = math.rad(4 + i * 1.5)
		cf = cf * CFrame.Angles(bend, 0, 0)
		local center = cf * CFrame.new(0, segmentLength / 2, 0)
		part({
			Name = "Trunk",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(segmentLength + 0.2, 1.3 - i * 0.08, 1.3 - i * 0.08),
			CFrame = center * CFrame.Angles(0, 0, math.rad(90)),
			Color = if i % 2 == 0 then Color3.fromRGB(140, 100, 62) else Color3.fromRGB(122, 86, 52),
			Material = Enum.Material.Wood,
		}, model)
		cf = cf * CFrame.new(0, segmentLength, 0)
	end
	local top = cf
	for i = 1, 7 do
		local angle = (i / 7) * math.pi * 2
		local leafCf = top * CFrame.Angles(0, angle, 0) * CFrame.Angles(math.rad(-20), 0, 0) * CFrame.new(0, 0, -3)
		part({
			Name = "Leaf",
			Size = Vector3.new(1.6, 0.2, 6.5),
			CFrame = leafCf * CFrame.Angles(math.rad(12), 0, 0),
			Color = if i % 2 == 0 then Color3.fromRGB(70, 160, 70) else Color3.fromRGB(56, 140, 62),
			Material = Enum.Material.Grass,
			CanCollide = false,
		}, model)
	end
	for i = 1, 3 do
		local angle = (i / 3) * math.pi * 2
		part({
			Name = "Coconut",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(0.9, 0.9, 0.9),
			CFrame = top * CFrame.Angles(0, angle, 0) * CFrame.new(0, -0.6, -0.6),
			Color = Color3.fromRGB(96, 64, 40),
			Material = Enum.Material.SmoothPlastic,
		}, model)
	end
	model.Parent = parent
end

-- Краб-продавец за прилавком.
local function crabKeeper(position: Vector3, parent: Instance): BasePart
	local model = Instance.new("Model")
	model.Name = "CrabKeeper"
	local red = Color3.fromRGB(226, 76, 54)
	local body = part({
		Name = "Body",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(2.6, 2.6, 2.6),
		CFrame = CFrame.new(position),
		Color = red,
		Material = Enum.Material.SmoothPlastic,
	}, model)
	for _, side in { -1, 1 } do
		part({
			Name = "EyeStalk",
			Size = Vector3.new(0.2, 0.9, 0.2),
			CFrame = CFrame.new(position + Vector3.new(side * 0.5, 1.5, 0.6)),
			Color = red,
			Material = Enum.Material.SmoothPlastic,
		}, model)
		part({
			Name = "Eye",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(0.55, 0.55, 0.55),
			CFrame = CFrame.new(position + Vector3.new(side * 0.5, 2.05, 0.6)),
			Color = Color3.fromRGB(250, 250, 250),
			Material = Enum.Material.SmoothPlastic,
		}, model)
		part({
			Name = "Pupil",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(0.25, 0.25, 0.25),
			CFrame = CFrame.new(position + Vector3.new(side * 0.5, 2.05, 0.85)),
			Color = Color3.fromRGB(20, 20, 20),
			Material = Enum.Material.SmoothPlastic,
		}, model)
		part({
			Name = "Claw",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(1.1, 1.1, 1.1),
			CFrame = CFrame.new(position + Vector3.new(side * 1.7, 0.4, 0.9)),
			Color = red,
			Material = Enum.Material.SmoothPlastic,
		}, model)
	end
	model.Parent = parent
	return body
end

-- Лавка: прилавок, навес в полоску, вывеска, краб и подсказка "Открыть лавку".
local function shop(parent: Instance)
	local model = Instance.new("Model")
	model.Name = "Shop"
	local x, z = Config.SHOP_POSITION.x, Config.SHOP_POSITION.z
	local y = Config.GROUND_Y + 0.7

	local counter = part({
		Name = "Counter",
		Size = Vector3.new(3, 3, 9),
		CFrame = CFrame.new(x, y + 1.5, z),
		Color = WOOD,
		Material = Enum.Material.WoodPlanks,
	}, model)
	part({
		Name = "CounterTop",
		Size = Vector3.new(3.6, 0.4, 9.6),
		CFrame = CFrame.new(x, y + 3.2, z),
		Color = WOOD_DARK,
		Material = Enum.Material.Wood,
	}, model)
	for _, dz in { -4.5, 4.5 } do
		part({
			Name = "Post",
			Size = Vector3.new(0.6, 8, 0.6),
			CFrame = CFrame.new(x - 2.5, y + 4, z + dz),
			Color = WOOD_DARK,
			Material = Enum.Material.Wood,
		}, model)
	end
	for i = 0, 5 do
		part({
			Name = "Awning",
			Size = Vector3.new(6, 0.3, 1.6),
			CFrame = CFrame.new(x - 0.5, y + 8, z - 4 + i * 1.6) * CFrame.Angles(0, 0, math.rad(-12)),
			Color = if i % 2 == 0 then Color3.fromRGB(230, 70, 60) else Color3.fromRGB(250, 244, 230),
			Material = Enum.Material.Fabric,
		}, model)
	end
	local board = part({
		Name = "ShopSign",
		Size = Vector3.new(0.4, 2, 7),
		CFrame = CFrame.new(x + 1.2, y + 9.4, z),
		Color = WOOD,
		Material = Enum.Material.WoodPlanks,
	}, model)
	label(board, "MR. PINCH'S SHOP", 0, UDim2.fromOffset(260, 60))

	crabKeeper(Vector3.new(x - 2.6, y + 4.6, z), model)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ShopPrompt"
	prompt.ActionText = "Open shop"
	prompt.ObjectText = "Mr. Pinch"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.F -- E занята копанием
	prompt.Parent = counter

	model.Parent = parent
end

local function dock(parent: Instance)
	local area = Config.DOCK_AREA
	local width = area.maxX - area.minX
	local length = area.maxZ - area.minZ
	local cx = (area.minX + area.maxX) / 2
	local cz = (area.minZ + area.maxZ) / 2
	local top = Config.GROUND_Y + 0.7

	-- Доски поперёк причала, чтобы было видно дерево.
	local planks = math.floor(length / 2)
	for i = 0, planks - 1 do
		part({
			Name = "Plank",
			Size = Vector3.new(width, 0.4, 1.9),
			CFrame = CFrame.new(cx, top - 0.2, area.minZ + 1 + i * 2),
			Color = if i % 3 == 0 then WOOD_DARK else WOOD,
			Material = Enum.Material.WoodPlanks,
		}, parent)
	end
	for _, x in { area.minX + 0.6, area.maxX - 0.6 } do
		for z = area.minZ + 2, area.maxZ - 2, 8 do
			part({
				Name = "Pile",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(12, 1.2, 1.2),
				CFrame = CFrame.new(x, top - 6, z) * CFrame.Angles(0, 0, math.rad(90)),
				Color = WOOD_DARK,
				Material = Enum.Material.Wood,
			}, parent)
			part({
				Name = "Railing",
				Size = Vector3.new(0.3, 2.4, 0.3),
				CFrame = CFrame.new(x, top + 1.2, z),
				Color = WOOD_DARK,
				Material = Enum.Material.Wood,
			}, parent)
		end
	end

	local spawnPad = Instance.new("SpawnLocation")
	spawnPad.Name = "Spawn"
	spawnPad.Anchored = true
	spawnPad.Neutral = true
	spawnPad.Duration = 0
	spawnPad.Size = Vector3.new(8, 0.2, 8)
	spawnPad.CFrame = CFrame.new(Config.SPAWN_POSITION.x, top + 0.1, Config.SPAWN_POSITION.z)
	spawnPad.Color = Color3.fromRGB(196, 150, 96)
	spawnPad.Material = Enum.Material.WoodPlanks
	spawnPad.TopSurface = Enum.SurfaceType.Smooth
	spawnPad.Parent = parent
end

-- Позиции пальм по кольцу вокруг пляжа, кроме прохода к причалу.
function World.palmSpots(): { { x: number, z: number } }
	local spots = {}
	local count = 18
	for i = 0, count - 1 do
		local angle = (i / count) * math.pi * 2 + 0.17
		local radius = 122 + (i % 3) * 7
		local x, z = math.sin(angle) * radius, math.cos(angle) * radius
		local nearDock = z < -100 and math.abs(x) < 34
		if not nearDock then
			table.insert(spots, { x = x, z = z })
		end
	end
	return spots
end

function World.buildDecor()
	if Workspace:FindFirstChild("Island") then
		return
	end
	local island = Instance.new("Model")
	island.Name = "Island"

	-- Черновые песок и вода для редактора; при запуске их заменяет ландшафт.
	part({
		Name = "EditorPreviewSand",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(2, Config.ISLAND_RADIUS * 2, Config.ISLAND_RADIUS * 2),
		CFrame = CFrame.new(0, Config.GROUND_Y - 1, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color = SAND,
		Material = Enum.Material.Sand,
	}, island)
	part({
		Name = "EditorPreviewWater",
		Size = Vector3.new(700, 1, 700),
		CFrame = CFrame.new(0, Config.GROUND_Y - 2.5, 0),
		Color = Color3.fromRGB(40, 150, 200),
		Material = Enum.Material.SmoothPlastic,
		Transparency = 0.3,
		CanCollide = false,
	}, island)

	dock(island)
	shop(island)
	for index, spot in World.palmSpots() do
		palm(spot.x, spot.z, 13 + (index % 4) * 2, index * 1.3, island)
	end
	sign("DIG ANYWHERE ON THE BEACH", 12, -106, island)
	sign("SELL CHESTS AT THE SHOP", -14, -112, island)

	island.Parent = Workspace
end

-- Ландшафт уже насыпан (например, художник собрал остров в Studio)?
local function terrainExists(terrain: Terrain): boolean
	local region = Region3.new(Vector3.new(-4, Config.GROUND_Y - 8, -4), Vector3.new(4, Config.GROUND_Y, 4))
	local _materials, occupancies = terrain:ReadVoxels(region:ExpandToGrid(4), 4)
	return occupancies[1][1][1] > 0
end

function World.buildTerrain()
	local terrain = Workspace.Terrain
	local island = Workspace:FindFirstChild("Island")
	if island then
		for _, name in { "EditorPreviewSand", "EditorPreviewWater" } do
			local preview = island:FindFirstChild(name)
			if preview then
				preview:Destroy()
			end
		end
	end
	if terrainExists(terrain) then
		return
	end

	local y = Config.GROUND_Y
	local radius = Config.ISLAND_RADIUS

	-- Дно и море.
	terrain:FillBlock(CFrame.new(0, y - 34, 0), Vector3.new(800, 8, 800), Enum.Material.Sand)
	terrain:FillBlock(CFrame.new(0, y - 16, 0), Vector3.new(800, 28, 800), Enum.Material.Water)

	-- Отмель и пологий берег ступеньками: ландшафт сам сгладит их в склон.
	terrain:FillCylinder(CFrame.new(0, y - 9, 0), 10, radius + 26, Enum.Material.Sand)
	terrain:FillCylinder(CFrame.new(0, y - 7, 0), 10, radius + 12, Enum.Material.Sand)
	-- Сам остров: верх ровно на высоте GROUND_Y.
	terrain:FillCylinder(CFrame.new(0, y - 8, 0), 16, radius, Enum.Material.Sand)

	-- Травяные пятна и камни вокруг пляжа, не на копаемой площади.
	for index, spot in World.palmSpots() do
		terrain:FillBall(Vector3.new(spot.x, y - 3, spot.z), 7, Enum.Material.Grass)
		if index % 3 == 0 then
			local angle = math.atan2(spot.x, spot.z) + 0.12
			local r = 138
			terrain:FillBall(Vector3.new(math.sin(angle) * r, y - 1, math.cos(angle) * r), 5, Enum.Material.Rock)
		end
	end
	-- Трава поднялась выше песка — срезаем всё, что выше уровня пляжа.
	terrain:FillBlock(CFrame.new(0, y + 6, 0), Vector3.new(radius * 2 + 60, 12, radius * 2 + 60), Enum.Material.Air)
	-- Камни ставим поверх, чтобы торчали.
	for index, spot in World.palmSpots() do
		if index % 3 == 0 then
			local angle = math.atan2(spot.x, spot.z) + 0.12
			local r = 138
			terrain:FillBall(Vector3.new(math.sin(angle) * r, y + 1, math.cos(angle) * r), 4, Enum.Material.Rock)
		end
	end

	terrain.WaterColor = Color3.fromRGB(32, 150, 190)
	terrain.WaterTransparency = 0.6
	terrain.WaterWaveSize = 0.12
	terrain.WaterWaveSpeed = 8
	terrain.WaterReflectance = 0.6
end

function World.build()
	World.buildDecor()
	World.buildTerrain()
end

return World
