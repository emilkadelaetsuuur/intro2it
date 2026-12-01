-- Клиент серой коробки: кнопки, список сундуков и всё, что рисуется в мире
-- (ямы, холмики, вспышки, метки своих тайников). Клиент ничего не решает:
-- он отправляет просьбы серверу и показывает то, что сервер прислал.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Net = require(Shared:WaitForChild("Net")).get()

local player = Players.LocalPlayer

local chestById = {}
for _, chest in Config.CHESTS do
	chestById[chest.id] = chest
end

local rarityById = {}
for _, rarity in Config.RARITIES do
	rarityById[rarity.id] = rarity
end

local function rarityColor(rarityId: string): Color3
	local rarity = rarityById[rarityId]
	if not rarity then
		return Color3.new(1, 1, 1)
	end
	return Color3.fromRGB(rarity.color[1], rarity.color[2], rarity.color[3])
end

-- Цвет текста редкости: у "секретной" цвет почти чёрный, на тёмной панели его
-- не видно, поэтому для текста он заменяется бирюзовым.
local function rarityTextColor(rarityId: string): Color3
	if rarityId == "Secret" then
		return Color3.fromRGB(80, 230, 210)
	end
	return rarityColor(rarityId)
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function cellPosition(cx: number, cz: number, height: number): Vector3
	local x, z = Grid.cellCenter(cx, cz, Config.CELL_SIZE)
	return Vector3.new(x, Config.GROUND_Y + height, z)
end

---------------------------------------------------------------------------
-- Интерфейс
---------------------------------------------------------------------------

local function make(className: string, props: { [string]: any }, parent: Instance?): any
	local instance = Instance.new(className)
	for key, value in props do
		(instance :: any)[key] = value
	end
	instance.Parent = parent
	return instance
end

local function round(instance: Instance, radius: number)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, instance)
end

local DARK = Color3.fromRGB(28, 32, 40)
local LIGHT = Color3.fromRGB(245, 240, 225)

local gui = make("ScreenGui", {
	Name = "HUD",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, player:WaitForChild("PlayerGui"))

local coinsLabel = make("TextLabel", {
	Name = "Coins",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(260, 40),
	BackgroundColor3 = DARK,
	BackgroundTransparency = 0.2,
	TextColor3 = Color3.fromRGB(255, 214, 90),
	Font = Enum.Font.GothamBold,
	TextSize = 22,
	Text = "0 coins",
}, gui)
round(coinsLabel, 10)

local toastLabel = make("TextLabel", {
	Name = "Toast",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 56),
	Size = UDim2.new(0.9, 0, 0, 34),
	BackgroundTransparency = 1,
	TextColor3 = LIGHT,
	TextStrokeTransparency = 0.2,
	Font = Enum.Font.GothamBold,
	TextSize = 20,
	TextWrapped = true,
	Text = "",
}, gui)

local digButton = make("TextButton", {
	Name = "Dig",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -18, 0.5, 0),
	Size = UDim2.fromOffset(104, 104),
	BackgroundColor3 = Color3.fromRGB(240, 170, 60),
	TextColor3 = DARK,
	Font = Enum.Font.GothamBlack,
	TextSize = 26,
	Text = "DIG",
	AutoButtonColor = true,
}, gui)
round(digButton, 52)

local shopButton = make("TextButton", {
	Name = "Shop",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -18, 0.5, -86),
	Size = UDim2.fromOffset(170, 44),
	BackgroundColor3 = Color3.fromRGB(70, 150, 230),
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextWrapped = true,
	Text = "",
}, gui)
round(shopButton, 10)

local panel = make("Frame", {
	Name = "Panel",
	-- Слева сверху, чтобы не закрывать джойстик на телефоне.
	Position = UDim2.fromOffset(10, 56),
	Size = UDim2.new(0, 226, 0.45, 0),
	BackgroundColor3 = DARK,
	BackgroundTransparency = 0.2,
}, gui)
round(panel, 10)

local list = make("ScrollingFrame", {
	Name = "List",
	Position = UDim2.fromOffset(6, 6),
	Size = UDim2.new(1, -12, 1, -12),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, panel)

make("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 4),
}, list)

local toastToken = 0
local function showToast(text: string, color: Color3?)
	toastToken += 1
	local token = toastToken
	toastLabel.Text = text
	toastLabel.TextColor3 = color or LIGHT
	toastLabel.TextTransparency = 0
	toastLabel.TextStrokeTransparency = 0.2
	task.delay(3, function()
		if toastToken == token then
			toastLabel.Text = ""
		end
	end)
end

local function header(text: string, order: number)
	make("TextLabel", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		TextColor3 = LIGHT,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, list)
end

local function smallButton(text: string, color: Color3, parent: Instance, xOffset: number): TextButton
	local button = make("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, xOffset, 0.5, 0),
		Size = UDim2.fromOffset(46, 24),
		BackgroundColor3 = color,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Text = text,
	}, parent)
	round(button, 6)
	return button
end

local function chestRow(chestId: string, order: number): Frame
	local chest = chestById[chestId]
	local row = make("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Color3.fromRGB(45, 50, 62),
	}, list)
	round(row, 6)
	make("TextLabel", {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
		TextColor3 = rarityTextColor(chest.rarity),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = chest.name .. "  +" .. chest.income .. "/s",
	}, row)
	return row
end

---------------------------------------------------------------------------
-- Всё, что рисуется в мире (только на этом клиенте)
---------------------------------------------------------------------------

local fx = make("Folder", { Name = "ClientFx" }, Workspace)

local SAND_DARK = Color3.fromRGB(196, 170, 118)
local HOLE_COLOR = Color3.fromRGB(70, 52, 34)

local function fxPart(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = fx
	return p
end

-- Плоский диск на песке. У цилиндра ось идёт вдоль X, поэтому он повёрнут.
local function disc(cx: number, cz: number, diameter: number, color: Color3, height: number): Part
	return fxPart({
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, diameter, diameter),
		CFrame = CFrame.new(cellPosition(cx, cz, height)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = Enum.Material.Sand,
	})
end

type HoleVisual = { part: Part, token: number }
local holes: { [string]: HoleVisual } = {}
local holeToken = 0

local function clearHole(key: string)
	local hole = holes[key]
	if hole then
		hole.part:Destroy()
		holes[key] = nil
	end
end

local function setHole(cx: number, cz: number, state: string, a: number?, b: number?)
	local key = Grid.key(cx, cz)
	clearHole(key)
	if state == "clear" then
		return
	end

	holeToken += 1
	local token = holeToken
	local function stillCurrent(): boolean
		local hole = holes[key]
		return hole ~= nil and hole.token == token
	end

	if state == "digging" then
		-- a = доля оставшейся прочности (1 = только начали, 0 = готово)
		local left = math.clamp(a or 1, 0, 1)
		local part = disc(cx, cz, 1.4 + 2 * (1 - left), SAND_DARK, 0.06)
		holes[key] = { part = part, token = token }
		task.delay(Config.DIGGING_RESET_TIME, function()
			if stillCurrent() then
				clearHole(key)
			end
		end)
	elseif state == "open" then
		-- a = когда яма станет холмиком, b = когда холмик исчезнет (серверное время)
		local part = disc(cx, cz, 3.6, HOLE_COLOR, 0.08)
		holes[key] = { part = part, token = token }
		local openUntil = a or now()
		local moundUntil = b or openUntil
		task.delay(math.max(0, openUntil - now()), function()
			if stillCurrent() then
				setHole(cx, cz, "mound", moundUntil)
			end
		end)
	elseif state == "mound" then
		-- a = когда холмик исчезнет
		local part = fxPart({
			Size = Vector3.new(3.4, 1.4, 3.4),
			Position = cellPosition(cx, cz, 0.15),
			Color = SAND_DARK,
			Material = Enum.Material.Sand,
		})
		make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, part)
		holes[key] = { part = part, token = token }
		task.delay(math.max(0, (a or now()) - now()), function()
			if stillCurrent() then
				clearHole(key)
			end
		end)
	end
end

local function sandBurst(cx: number, cz: number)
	local anchor = fxPart({
		Size = Vector3.new(1, 1, 1),
		Position = cellPosition(cx, cz, 0.5),
		Transparency = 1,
	})
	local emitter = make("ParticleEmitter", {
		Rate = 0,
		Color = ColorSequence.new(Color3.fromRGB(237, 214, 160)),
		Size = NumberSequence.new(0.5, 0.1),
		Lifetime = NumberRange.new(0.3, 0.6),
		Speed = NumberRange.new(8, 14),
		SpreadAngle = Vector2.new(40, 40),
		Acceleration = Vector3.new(0, -40, 0),
		EmissionDirection = Enum.NormalId.Top,
	}, anchor)
	emitter:Emit(12)
	Debris:AddItem(anchor, 1.5)
end

local function rarityFlash(cx: number, cz: number, rarityId: string)
	local ring = fxPart({
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.3, 6, 6),
		CFrame = CFrame.new(cellPosition(cx, cz, 0.2)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = rarityColor(rarityId),
		Material = Enum.Material.Neon,
		Transparency = 0.2,
	})
	TweenService:Create(ring, TweenInfo.new(1.2), { Transparency = 1, Size = Vector3.new(0.3, 10, 10) }):Play()
	Debris:AddItem(ring, 1.4)
end

local function buryAnimation(cx: number, cz: number, rarityId: string, duration: number)
	local box = fxPart({
		Size = Vector3.new(2, 2, 2),
		Position = cellPosition(cx, cz, 1.2),
		Color = rarityColor(rarityId),
		Material = Enum.Material.SmoothPlastic,
	})
	TweenService:Create(box, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Position = cellPosition(cx, cz, -1.4),
	}):Play()
	Debris:AddItem(box, duration + 0.1)
end

-- Метки своих тайников: их видит только владелец.
local markers = make("Folder", { Name = "MyStashes" }, fx)

local function drawStashMarkers(stashes)
	markers:ClearAllChildren()
	for _, stash in stashes do
		local chest = chestById[stash.chestId]
		local pole = fxPart({
			Size = Vector3.new(0.3, 5, 0.3),
			Position = cellPosition(stash.cx, stash.cz, 2.5),
			Color = rarityColor(chest.rarity),
			Material = Enum.Material.Neon,
			Transparency = 0.3,
		})
		pole.Parent = markers
		local billboard = make("BillboardGui", {
			Size = UDim2.fromOffset(160, 30),
			StudsOffset = Vector3.new(0, 3.4, 0),
			AlwaysOnTop = true,
			MaxDistance = 120,
		}, pole)
		make("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			TextColor3 = rarityTextColor(chest.rarity),
			TextStrokeTransparency = 0.2,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			Text = chest.name,
		}, billboard)
	end
end

local function alarmBeam(cx: number, cz: number)
	local beam = fxPart({
		Size = Vector3.new(1, 60, 1),
		Position = cellPosition(cx, cz, 30),
		Color = Color3.fromRGB(255, 60, 60),
		Material = Enum.Material.Neon,
		Transparency = 0.3,
	})
	Debris:AddItem(beam, 6)
end

---------------------------------------------------------------------------
-- Состояние и перерисовка
---------------------------------------------------------------------------

local function formatNumber(n: number): string
	local text = tostring(math.floor(n))
	local formatted = text
	while true do
		local replaced, count = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1 %2")
		formatted = replaced
		if count == 0 then
			break
		end
	end
	return formatted
end

local function render(state)
	coinsLabel.Text = formatNumber(state.coins) .. " coins"

	local nextShovel = Config.SHOVELS[state.shovel + 1]
	if nextShovel then
		shopButton.Text = "Buy " .. nextShovel.name .. "\n" .. formatNumber(nextShovel.price) .. " coins (at the dock)"
	else
		shopButton.Text = "Best shovel owned"
	end

	for _, child in list:GetChildren() do
		if not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end

	header("Shovel: " .. Config.SHOVELS[state.shovel].name, 1)
	header("Hold " .. #state.hold .. "/" .. Config.HOLD_SIZE, 2)
	for index, item in state.hold do
		local row = chestRow(item.chestId, 10 + index)
		local bury = smallButton("Bury", Color3.fromRGB(60, 170, 90), row, -54)
		local sell = smallButton("Sell", Color3.fromRGB(200, 120, 50), row, -4)
		bury.Activated:Connect(function()
			Net.Bury:FireServer(item.id)
		end)
		sell.Activated:Connect(function()
			Net.Sell:FireServer(item.id)
		end)
	end

	header("Stashes " .. #state.stashes .. "/" .. Config.STASH_SLOTS, 100)
	for index, stash in state.stashes do
		chestRow(stash.chestId, 110 + index)
	end

	drawStashMarkers(state.stashes)
end

---------------------------------------------------------------------------
-- Ввод: копать можно кнопкой на экране, клавишей E или кнопкой X геймпада
---------------------------------------------------------------------------

local holding = false
-- Палец, которым зажали кнопку. На телефоне второй палец лежит на джойстике,
-- и его отпускание не должно прерывать копание.
local holdTouch: InputObject? = nil

local function isDigKey(input: InputObject): boolean
	return input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonX
end

digButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		holdTouch = input
		holding = true
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		holdTouch = nil
		holding = true
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if isDigKey(input) then
		holdTouch = nil
		holding = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		if input == holdTouch then
			holdTouch = nil
			holding = false
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 or isDigKey(input) then
		if holdTouch == nil then
			holding = false
		end
	end
end)

task.spawn(function()
	while true do
		if holding then
			Net.Dig:FireServer()
		end
		task.wait(Config.SWING_COOLDOWN + 0.03)
	end
end)

shopButton.Activated:Connect(function()
	Net.BuyShovel:FireServer()
end)

---------------------------------------------------------------------------
-- События от сервера
---------------------------------------------------------------------------

Net.State.OnClientEvent:Connect(render)

Net.Coins.OnClientEvent:Connect(function(coins: number)
	coinsLabel.Text = formatNumber(coins) .. " coins"
end)

Net.HoleUpdate.OnClientEvent:Connect(setHole)
Net.Hit.OnClientEvent:Connect(sandBurst)
Net.RarityFlash.OnClientEvent:Connect(rarityFlash)

Net.BuryStart.OnClientEvent:Connect(
	function(_userId: number, cx: number, cz: number, rarityId: string, duration: number)
		buryAnimation(cx, cz, rarityId, duration)
	end
)

Net.ChestFound.OnClientEvent:Connect(function(chestId: string, stolen: boolean)
	local chest = chestById[chestId]
	if not chest then
		return
	end
	local rarity = rarityById[chest.rarity]
	local prefix = if stolen then "Stolen: " else "Found: "
	showToast(
		prefix .. chest.name .. " (" .. rarity.name .. ")  +" .. chest.income .. "/s",
		rarityTextColor(chest.rarity)
	)
end)

Net.Toast.OnClientEvent:Connect(function(text: string)
	showToast(text)
end)

Net.Alarm.OnClientEvent:Connect(function(cx: number, cz: number, chestId: string)
	local chest = chestById[chestId]
	local name = if chest then chest.name else "stash"
	showToast("ALARM! Someone is digging near your " .. name .. "!", Color3.fromRGB(255, 90, 90))
	alarmBeam(cx, cz)
end)

Net.Ready:FireServer()
