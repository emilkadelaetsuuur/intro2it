-- Серая коробка острова: песок, вода, причал, точка появления, вывеска лавки.
-- Строится кодом только если в Workspace ещё нет модели "Island". Когда художник
-- соберёт настоящий остров в Studio и назовёт его "Island", этот код перестанет
-- что-либо создавать. Границы зон при этом берутся из Shared/Config.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local World = {}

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

local function sign(text: string, position: Vector3, parent: Instance)
	local board = part({
		Name = "Sign",
		Size = Vector3.new(10, 5, 0.6),
		Position = position,
		Color = Color3.fromRGB(120, 82, 48),
		Material = Enum.Material.Wood,
	}, parent)

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(260, 90)
	gui.StudsOffset = Vector3.new(0, 4.5, 0)
	gui.AlwaysOnTop = false
	gui.MaxDistance = 160
	gui.Parent = board

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.fromRGB(255, 240, 200)
	label.TextStrokeTransparency = 0.3
	label.Parent = gui
end

function World.build()
	if Workspace:FindFirstChild("Island") then
		return
	end

	local island = Instance.new("Model")
	island.Name = "Island"

	local dig = Config.DIG_AREA
	local dock = Config.DOCK_AREA
	local margin = 20 -- полоса песка вокруг копаемой зоны

	-- Песок: верхняя грань на высоте GROUND_Y.
	local sandSizeX = (dig.maxX - dig.minX) + margin * 2
	local sandSizeZ = (dig.maxZ - dig.minZ) + margin * 2
	part({
		Name = "Sand",
		Size = Vector3.new(sandSizeX, 10, sandSizeZ),
		Position = Vector3.new((dig.minX + dig.maxX) / 2, Config.GROUND_Y - 5, (dig.minZ + dig.maxZ) / 2),
		Color = Color3.fromRGB(237, 214, 160),
		Material = Enum.Material.Sand,
	}, island)

	-- Вода вокруг.
	part({
		Name = "Water",
		Size = Vector3.new(2048, 2, 2048),
		Position = Vector3.new(0, Config.GROUND_Y - 4, 0),
		Color = Color3.fromRGB(52, 152, 219),
		Material = Enum.Material.SmoothPlastic,
		Transparency = 0.15,
	}, island)

	-- Причал: здесь не копают, здесь лавка и продажа.
	local dockCenterX = (dock.minX + dock.maxX) / 2
	local dockCenterZ = (dock.minZ + dock.maxZ) / 2
	part({
		Name = "Dock",
		Size = Vector3.new(dock.maxX - dock.minX, 0.4, dock.maxZ - dock.minZ),
		Position = Vector3.new(dockCenterX, Config.GROUND_Y + 0.2, dockCenterZ),
		Color = Color3.fromRGB(150, 104, 62),
		Material = Enum.Material.WoodPlanks,
	}, island)

	-- Сваи под причалом, чтобы он не висел в воздухе над водой.
	for _, x in { dock.minX + 2, dock.maxX - 2 } do
		part({
			Name = "Pile",
			Size = Vector3.new(2, 8, 2),
			Position = Vector3.new(x, Config.GROUND_Y - 4, dock.minZ + 2),
			Color = Color3.fromRGB(110, 76, 44),
			Material = Enum.Material.Wood,
		}, island)
	end

	local spawnPad = Instance.new("SpawnLocation")
	spawnPad.Name = "Spawn"
	spawnPad.Anchored = true
	spawnPad.Neutral = true
	spawnPad.Size = Vector3.new(10, 0.4, 10)
	spawnPad.Position = Vector3.new(dockCenterX, Config.GROUND_Y + 0.6, dock.minZ + 12)
	spawnPad.Color = Color3.fromRGB(190, 140, 90)
	spawnPad.Material = Enum.Material.WoodPlanks
	spawnPad.TopSurface = Enum.SurfaceType.Smooth
	spawnPad.Parent = island

	sign(
		"SHOP\nBuy shovels and sell chests here",
		Vector3.new(dock.minX + 8, Config.GROUND_Y + 2.9, dock.minZ + 3),
		island
	)
	sign("DIG ON THE BEACH  >>>", Vector3.new(dock.maxX - 8, Config.GROUND_Y + 2.9, dock.maxZ - 3), island)

	island.Parent = Workspace
end

return World
