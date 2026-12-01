-- Интерфейс: монеты и доход, отлив, лента событий, сообщения, карточка находки,
-- трюм, кнопки копания и детектора, баннер погони, лавка.
-- Ui только показывает и вызывает обработчики; решения принимает сервер.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Loot = require(Shared:WaitForChild("Loot"))
local Tide = require(Shared:WaitForChild("Tide"))
local ChestModels = require(Shared:WaitForChild("ChestModels"))

local Ui = {}

local player = Players.LocalPlayer

local DARK = Color3.fromRGB(24, 28, 38)
local PANEL = Color3.fromRGB(34, 40, 54)
local LIGHT = Color3.fromRGB(250, 244, 228)
local GOLD = Color3.fromRGB(255, 205, 70)
local GREEN = Color3.fromRGB(70, 190, 100)
local ORANGE = Color3.fromRGB(235, 140, 50)
local RED = Color3.fromRGB(230, 70, 70)
local BLUE = Color3.fromRGB(70, 150, 235)
local TITLE_FONT = Enum.Font.FredokaOne
local TEXT_FONT = Enum.Font.GothamBold

local KIND_COLORS = {
	info = LIGHT,
	good = Color3.fromRGB(130, 235, 140),
	bad = Color3.fromRGB(255, 120, 110),
	warn = Color3.fromRGB(255, 200, 90),
}

local chestById = {}
for _, chest in Config.CHESTS do
	chestById[chest.id] = chest
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function new(className: string, props: { [string]: any }, children: { Instance }?): any
	local instance = Instance.new(className)
	for key, value in props do
		if key ~= "Parent" then
			(instance :: any)[key] = value
		end
	end
	for _, child in children or {} do
		child.Parent = instance
	end
	if props.Parent then
		instance.Parent = props.Parent
	end
	return instance
end

local function corner(radius: number): UICorner
	return new("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function stroke(color: Color3, thickness: number): UIStroke
	return new("UIStroke", {
		Color = color,
		Thickness = thickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function label(props: { [string]: any }): TextLabel
	local defaults = {
		BackgroundTransparency = 1,
		TextColor3 = LIGHT,
		Font = TEXT_FONT,
		TextScaled = true,
		Text = "",
	}
	for key, value in props do
		defaults[key] = value
	end
	return new("TextLabel", defaults)
end

local function button(text: string, color: Color3, props: { [string]: any }): TextButton
	local defaults = {
		BackgroundColor3 = color,
		TextColor3 = Color3.new(1, 1, 1),
		Font = TITLE_FONT,
		TextScaled = true,
		Text = text,
		AutoButtonColor = true,
	}
	for key, value in props do
		defaults[key] = value
	end
	local b = new("TextButton", defaults, { corner(8), new("UITextSizeConstraint", { MaxTextSize = 22 }) })
	return b
end

local function short(n: number): string
	if n < 1000 then
		if n < 10 and n ~= math.floor(n) then
			return string.format("%.1f", n)
		end
		return tostring(math.floor(n + 0.5))
	end
	local units = { "K", "M", "B", "T", "Qa" }
	local value, unit = n, ""
	for _, u in units do
		if value < 1000 then
			break
		end
		value /= 1000
		unit = u
	end
	if value < 100 then
		return string.format("%.1f%s", value, unit)
	end
	return string.format("%d%s", math.floor(value), unit)
end
Ui.short = short

local function formatTime(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

local function itemName(item): string
	return Loot.displayName(item, Config.CHESTS, Config.VARIANTS, Config.MUTATIONS)
end

local function itemIncome(item): number
	return Loot.itemIncome(item, Config.CHESTS, Config.VARIANTS, Config.MUTATIONS)
end

---------------------------------------------------------------------------
-- Построение
---------------------------------------------------------------------------

local handlers = {}
local state = nil
local trapArmed = false
local holdOpen = true
local shopOpen = false

local gui, root, scaleObject
local coinsLabel, rateLabel
local tideTitle, tideSub, tideBar, tideFill
local chips = {}
local feedFrame
local toastLabel
local chaseFrame, chaseLabel, chaseFill
local chaseInfo = nil
local foundCard, foundRarity, foundName, foundIncome, foundNew
local holdFrame, holdList, holdTitle, holdToggle, trapButton, decoyButton
local digButton, detectButton, detectDots
local shopFrame
local shopRows = {}
local hintLabel

local function buildTop()
	-- Монеты
	local coinsBox = new("Frame", {
		Name = "Coins",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.fromOffset(250, 62),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.15,
		Parent = root,
	}, { corner(14), stroke(GOLD, 2) })
	new("Frame", {
		Name = "Coin",
		Position = UDim2.fromOffset(10, 11),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = GOLD,
		Parent = coinsBox,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		stroke(Color3.fromRGB(200, 150, 30), 3),
		label({
			Size = UDim2.fromScale(1, 1),
			Text = "$",
			Font = TITLE_FONT,
			TextColor3 = Color3.fromRGB(150, 100, 10),
		}),
	})
	coinsLabel = label({
		Name = "Amount",
		Position = UDim2.fromOffset(58, 4),
		Size = UDim2.new(1, -66, 0, 34),
		Font = TITLE_FONT,
		TextColor3 = GOLD,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "0",
		Parent = coinsBox,
	})
	rateLabel = label({
		Name = "Rate",
		Position = UDim2.fromOffset(58, 38),
		Size = UDim2.new(1, -66, 0, 18),
		TextColor3 = Color3.fromRGB(200, 230, 200),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "bury chests to earn",
		Parent = coinsBox,
	})

	-- Отлив
	local tide = new("Frame", {
		Name = "Tide",
		Position = UDim2.fromOffset(10, 6),
		Size = UDim2.fromOffset(220, 62),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.15,
		Parent = root,
	}, { corner(12) })
	tideTitle = label({
		Position = UDim2.fromOffset(10, 4),
		Size = UDim2.new(1, -20, 0, 24),
		Font = TITLE_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = tide,
	})
	tideSub = label({
		Position = UDim2.fromOffset(10, 28),
		Size = UDim2.new(1, -20, 0, 16),
		TextColor3 = Color3.fromRGB(190, 210, 230),
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = tide,
	})
	tideBar = new("Frame", {
		Position = UDim2.fromOffset(10, 48),
		Size = UDim2.new(1, -20, 0, 6),
		BackgroundColor3 = Color3.fromRGB(60, 70, 90),
		Parent = tide,
	}, { corner(3) })
	tideFill = new("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = BLUE,
		Parent = tideBar,
	}, { corner(3) })

	-- Счётчики справа
	local chipsFrame = new("Frame", {
		Name = "Chips",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 6),
		Size = UDim2.fromOffset(200, 140),
		BackgroundTransparency = 1,
		Parent = root,
	}, {
		new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 4),
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		}),
	})
	for index, name in { "stashes", "tools", "index", "rebirth" } do
		local chip = new("Frame", {
			Name = name,
			LayoutOrder = index,
			Size = UDim2.fromOffset(200, 26),
			BackgroundColor3 = DARK,
			BackgroundTransparency = 0.25,
			Parent = chipsFrame,
		}, { corner(8) })
		chips[name] = label({
			Position = UDim2.fromOffset(8, 3),
			Size = UDim2.new(1, -16, 1, -6),
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = chip,
		})
	end
	local shopButton = button("SHOP", BLUE, {
		Name = "ShopButton",
		LayoutOrder = 5,
		Size = UDim2.fromOffset(100, 30),
		Parent = chipsFrame,
	})
	shopButton.Activated:Connect(function()
		Ui.openShop()
	end)

	-- Лента событий
	feedFrame = new("Frame", {
		Name = "Feed",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 74),
		Size = UDim2.fromOffset(520, 96),
		BackgroundTransparency = 1,
		Parent = root,
	}, {
		new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 2),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
	})

	hintLabel = label({
		Name = "Hint",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.fromOffset(560, 40),
		BackgroundTransparency = 0.25,
		BackgroundColor3 = DARK,
		Font = TITLE_FONT,
		TextColor3 = GOLD,
		Visible = false,
		Parent = root,
	})
	corner(10).Parent = hintLabel

	toastLabel = label({
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.34),
		Size = UDim2.fromOffset(640, 34),
		Font = TITLE_FONT,
		TextStrokeTransparency = 0.2,
		Parent = root,
	})

	-- Погоня
	chaseFrame = new("Frame", {
		Name = "Chase",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 176),
		Size = UDim2.fromOffset(380, 58),
		BackgroundColor3 = Color3.fromRGB(120, 20, 20),
		BackgroundTransparency = 0.1,
		Visible = false,
		Parent = root,
	}, { corner(12), stroke(RED, 2) })
	chaseLabel = label({
		Position = UDim2.fromOffset(10, 4),
		Size = UDim2.new(1, -20, 0, 32),
		Font = TITLE_FONT,
		Parent = chaseFrame,
	})
	local chaseBar = new("Frame", {
		Position = UDim2.fromOffset(12, 40),
		Size = UDim2.new(1, -24, 0, 8),
		BackgroundColor3 = Color3.fromRGB(70, 20, 20),
		Parent = chaseFrame,
	}, { corner(4) })
	chaseFill = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(255, 120, 100),
		Parent = chaseBar,
	}, { corner(4) })
end

local function buildFoundCard()
	foundCard = new("Frame", {
		Name = "Found",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(330, 130),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.08,
		Visible = false,
		Parent = root,
	}, { corner(16), stroke(GOLD, 3), new("UIScale", { Name = "Pop", Scale = 1 }) })
	foundRarity = label({
		Name = "Rarity",
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.new(1, -24, 0, 24),
		Font = TITLE_FONT,
		Parent = foundCard,
	})
	foundName = label({
		Name = "ChestName",
		Position = UDim2.fromOffset(12, 36),
		Size = UDim2.new(1, -24, 0, 40),
		Font = TITLE_FONT,
		Parent = foundCard,
	})
	foundIncome = label({
		Name = "Income",
		Position = UDim2.fromOffset(12, 80),
		Size = UDim2.new(1, -24, 0, 22),
		TextColor3 = GOLD,
		Parent = foundCard,
	})
	foundNew = label({
		Name = "New",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 8, 0, -12),
		Size = UDim2.fromOffset(70, 26),
		BackgroundTransparency = 0,
		BackgroundColor3 = RED,
		Font = TITLE_FONT,
		Text = "NEW!",
		Visible = false,
		Parent = foundCard,
	})
	corner(8).Parent = foundNew
end

local function buildHold()
	holdFrame = new("Frame", {
		Name = "Hold",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.47, 0),
		Size = UDim2.new(0, 300, 0.5, 0),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.15,
		Parent = root,
	}, { corner(12) })
	holdTitle = label({
		Position = UDim2.fromOffset(10, 6),
		Size = UDim2.new(1, -60, 0, 22),
		Font = TITLE_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "HOLD",
		Parent = holdFrame,
	})
	holdToggle = button("–", PANEL, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 4),
		Size = UDim2.fromOffset(40, 26),
		Parent = holdFrame,
	})
	trapButton = button("Trap: OFF", PANEL, {
		Position = UDim2.fromOffset(8, 32),
		Size = UDim2.new(0.5, -12, 0, 28),
		Parent = holdFrame,
	})
	decoyButton = button("Bury decoy", PANEL, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 32),
		Size = UDim2.new(0.5, -12, 0, 28),
		Parent = holdFrame,
	})
	holdList = new("ScrollingFrame", {
		Position = UDim2.fromOffset(6, 66),
		Size = UDim2.new(1, -12, 1, -72),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = holdFrame,
	}, {
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }),
	})

	holdToggle.Activated:Connect(function()
		Ui.setHoldOpen(not holdOpen)
	end)
	trapButton.Activated:Connect(function()
		trapArmed = not trapArmed
		Ui.render(state)
	end)
	decoyButton.Activated:Connect(function()
		if handlers.onDecoy then
			handlers.onDecoy()
		end
	end)
end

local function buildButtons()
	local touch = UserInputService.TouchEnabled
	digButton = button(if touch then "DIG" else "DIG  [E]", Color3.fromRGB(240, 165, 50), {
		Name = "Dig",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -170, 1, -30),
		Size = UDim2.fromOffset(120, 120),
		TextColor3 = DARK,
		Parent = root,
	})
	digButton:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	stroke(Color3.fromRGB(255, 235, 170), 4).Parent = digButton

	detectButton = button(if touch then "DETECT" else "DETECT [Q]", BLUE, {
		Name = "Detect",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -195, 1, -160),
		Size = UDim2.fromOffset(84, 84),
		Parent = root,
	})
	detectButton:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	detectDots = label({
		Name = "Charges",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 2),
		Size = UDim2.fromOffset(100, 18),
		TextColor3 = Color3.fromRGB(180, 220, 255),
		TextStrokeTransparency = 0.3,
		Parent = detectButton,
	})

	digButton.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			if handlers.onDigStart then
				handlers.onDigStart(input)
			end
		end
	end)
	digButton.InputEnded:Connect(function(input)
		if handlers.onDigEnd then
			handlers.onDigEnd(input)
		end
	end)
	detectButton.Activated:Connect(function()
		if handlers.onDetect then
			handlers.onDetect()
		end
	end)
end

local function shopRow(order: number, title: string, buttonText: string, color: Color3, onClick: () -> ())
	local row = new("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 54),
		BackgroundColor3 = PANEL,
		Parent = shopFrame:FindFirstChild("List"),
	}, { corner(10) })
	local text = label({
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -150, 0, 24),
		Font = TITLE_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = title,
		Parent = row,
	})
	local sub = label({
		Position = UDim2.fromOffset(12, 28),
		Size = UDim2.new(1, -150, 0, 18),
		TextColor3 = Color3.fromRGB(190, 200, 215),
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local b = button(buttonText, color, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(128, 38),
		Parent = row,
	})
	b.Activated:Connect(onClick)
	return { title = text, sub = sub, button = b }
end

local function buildShop()
	shopFrame = new("Frame", {
		Name = "Shop",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromOffset(460, 400),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.04,
		Visible = false,
		Parent = root,
	}, { corner(16), stroke(GOLD, 2) })
	label({
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.new(1, -80, 0, 32),
		Font = TITLE_FONT,
		TextColor3 = GOLD,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "MR. PINCH'S SHOP",
		Parent = shopFrame,
	})
	label({
		Name = "Note",
		Position = UDim2.fromOffset(16, 40),
		Size = UDim2.new(1, -32, 0, 18),
		TextColor3 = Color3.fromRGB(190, 200, 215),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "Buying and selling works on the dock, next to Mr. Pinch.",
		Parent = shopFrame,
	})
	local close = button("X", RED, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.fromOffset(36, 32),
		Parent = shopFrame,
	})
	close.Activated:Connect(function()
		Ui.closeShop()
	end)
	new("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromOffset(12, 66),
		Size = UDim2.new(1, -24, 1, -78),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = shopFrame,
	}, { new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }) })

	local function call(name: string, ...)
		local fn = handlers[name]
		if fn then
			fn(...)
		end
	end
	shopRows.shovel = shopRow(1, "Shovel", "BUY", GREEN, function()
		call("onBuy", "shovel")
	end)
	shopRows.trap = shopRow(2, "Spring Trap", "BUY", GREEN, function()
		call("onBuy", "trap")
	end)
	shopRows.decoy = shopRow(3, "Decoy Chest", "BUY", GREEN, function()
		call("onBuy", "decoy")
	end)
	shopRows.junk = shopRow(4, "Sell plain chests", "SELL ALL", ORANGE, function()
		call("onSellJunk")
	end)
	shopRows.rebirth = shopRow(5, "Rebirth", "REBIRTH", Color3.fromRGB(160, 90, 230), function()
		call("onRebirth")
	end)
end

local function applyScale()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local size = camera.ViewportSize
	local s = math.clamp(math.min(size.X / 1000, size.Y / 560), 0.6, 1.15)
	scaleObject.Scale = s
	root.Size = UDim2.fromScale(1 / s, 1 / s)
end

function Ui.init(callbacks)
	handlers = callbacks
	gui = new("ScreenGui", {
		Name = "HUD",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player:WaitForChild("PlayerGui"),
	})
	root = new("Frame", {
		Name = "Root",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	scaleObject = new("UIScale", { Parent = root })
	buildTop()
	buildFoundCard()
	buildHold()
	buildButtons()
	buildShop()
	applyScale()
	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)
	end
	-- На телефоне трюм по умолчанию свёрнут, чтобы не мешать.
	Ui.setHoldOpen(not UserInputService.TouchEnabled)
	return {
		digButton = digButton,
	}
end

function Ui.trapArmed(): boolean
	return trapArmed
end

function Ui.setHoldOpen(open: boolean)
	holdOpen = open
	holdFrame.Size = if open then UDim2.new(0, 300, 0.5, 0) else UDim2.fromOffset(300, 34)
	holdList.Visible = open
	trapButton.Visible = open
	decoyButton.Visible = open
	holdToggle.Text = if open then "–" else "+"
	if state then
		Ui.render(state)
	end
end

---------------------------------------------------------------------------
-- Обновление
---------------------------------------------------------------------------

local function holdRow(item, order: number)
	local chest = chestById[item.Chest]
	local color = if chest then ChestModels.rarityColor(chest.rarity) else LIGHT
	local row = new("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(1, -6, 0, 52),
		BackgroundColor3 = PANEL,
		Parent = holdList,
	}, { corner(8) })
	new("Frame", {
		Size = UDim2.new(0, 6, 1, 0),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Parent = row,
	})
	label({
		Position = UDim2.fromOffset(12, 4),
		Size = UDim2.new(1, -128, 0, 24),
		Font = TITLE_FONT,
		TextColor3 = color,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = itemName(item),
		Parent = row,
	})
	label({
		Position = UDim2.fromOffset(12, 28),
		Size = UDim2.new(1, -128, 0, 18),
		TextColor3 = GOLD,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "+" .. short(itemIncome(item) * (state and state.rebirthMult or 1)) .. "/s when buried",
		Parent = row,
	})
	local bury = button("BURY", GREEN, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -62, 0.5, 0),
		Size = UDim2.fromOffset(56, 38),
		Parent = row,
	})
	local sell = button("SELL", ORANGE, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.fromOffset(54, 38),
		Parent = row,
	})
	bury.Activated:Connect(function()
		if handlers.onBury then
			handlers.onBury(item.Id, trapArmed)
		end
	end)
	sell.Activated:Connect(function()
		if handlers.onSell then
			handlers.onSell(item.Id)
		end
	end)
end

local function renderShop()
	if not state then
		return
	end
	local nextShovel = Config.SHOVELS[state.shovel + 1]
	local current = Config.SHOVELS[state.shovel]
	if nextShovel then
		shopRows.shovel.title.Text = nextShovel.name
		shopRows.shovel.sub.Text = string.format(
			"Digs x%d faster (now: %s)  ·  %s coins",
			nextShovel.mult,
			current.name,
			short(nextShovel.price)
		)
		shopRows.shovel.button.Text = "BUY"
		shopRows.shovel.button.Active = true
	else
		shopRows.shovel.title.Text = current.name
		shopRows.shovel.sub.Text = "Best shovel owned"
		shopRows.shovel.button.Text = "MAX"
	end
	shopRows.trap.sub.Text = string.format(
		"Launches the next thief  ·  %s coins  ·  have %d/%d",
		short(Config.TRAP_PRICE),
		state.traps,
		Config.TRAP_MAX
	)
	shopRows.decoy.sub.Text = string.format(
		"A fake stash that wastes thieves' time  ·  %s coins  ·  have %d/%d",
		short(Config.DECOY_PRICE),
		state.decoys,
		Config.DECOY_MAX
	)
	shopRows.junk.sub.Text = "Common and Uncommon without variants"
	if state.nextRebirthCost then
		shopRows.rebirth.title.Text = "Rebirth " .. (state.rebirths + 1)
		shopRows.rebirth.sub.Text = string.format(
			"Costs %s coins. Resets coins and shovel, keeps chests. Income x%s",
			short(state.nextRebirthCost),
			tostring(Loot.rebirthMultiplier(state.rebirths + 1, Config.REBIRTH_BONUS))
		)
	else
		shopRows.rebirth.title.Text = "Rebirth"
		shopRows.rebirth.sub.Text = "All rebirths done!"
	end
end

function Ui.render(newState)
	if not newState then
		return
	end
	state = newState
	coinsLabel.Text = short(state.coins)

	chips.stashes.Text = string.format("Stashes %d/%d", #state.stashes - Ui.countDecoys(state), state.slots)
	chips.tools.Text = string.format("Traps %d  ·  Decoys %d", state.traps, state.decoys)
	chips.index.Text = string.format("Index %d/%d", state.indexCount, state.indexTotal)
	chips.rebirth.Text = if state.rebirths > 0
		then string.format("Rebirth %d  ·  x%s", state.rebirths, tostring(state.rebirthMult))
		else "No rebirths yet"

	holdTitle.Text = string.format("HOLD %d/%d", #state.hold, Config.HOLD_SIZE)
	if trapArmed and state.traps <= 0 then
		trapArmed = false
	end
	trapButton.Text = if trapArmed
		then string.format("Trap: ON (%d)", state.traps)
		else string.format("Trap: OFF (%d)", state.traps)
	trapButton.BackgroundColor3 = if trapArmed then RED else PANEL
	decoyButton.Text = string.format("Bury decoy (%d)", state.decoys)

	for _, child in holdList:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	-- Ценные сундуки сверху.
	local items = table.clone(state.hold)
	table.sort(items, function(a, b)
		return itemIncome(a) > itemIncome(b)
	end)
	for index, item in items do
		holdRow(item, index)
	end
	if #items == 0 then
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, -6, 0, 40),
			TextColor3 = Color3.fromRGB(180, 190, 205),
			TextWrapped = true,
			Text = "Empty. Dig on the beach to find chests!",
			Parent = holdList,
		})
	end

	-- Подсказки первых минут.
	local stats = state.stats or {}
	local hint = nil
	if (stats.Found or 0) == 0 then
		hint = "Walk to the beach and dig! (hold DIG)"
	elseif (stats.Buried or 0) == 0 and #state.hold > 0 then
		hint = if holdOpen then "Press BURY to hide your chest in the sand" else "Open HOLD (+) and press BURY"
	end
	hintLabel.Text = hint or ""
	hintLabel.Visible = hint ~= nil

	if state.carrying then
		chaseInfo = { role = "thief", untilT = state.carrying.untilT, name = itemName(state.carrying.item) }
	elseif chaseInfo and chaseInfo.role == "thief" then
		chaseInfo = nil
	end
	renderShop()
end

function Ui.countDecoys(s): number
	local n = 0
	for _, stash in s.stashes do
		if stash.decoy then
			n += 1
		end
	end
	return n
end

local coinPopToken = 0
function Ui.coins(coins: number, rate: number)
	coinsLabel.Text = short(coins)
	rateLabel.Text = "+" .. short(rate) .. " / sec"
	coinPopToken += 1
	local token = coinPopToken
	coinsLabel.TextColor3 = Color3.fromRGB(255, 240, 160)
	task.delay(0.15, function()
		if token == coinPopToken then
			coinsLabel.TextColor3 = GOLD
		end
	end)
end

local toastToken = 0
function Ui.toast(text: string, kind: string?)
	toastToken += 1
	local token = toastToken
	toastLabel.Text = text
	toastLabel.TextColor3 = KIND_COLORS[kind or "info"] or LIGHT
	toastLabel.TextTransparency = 0
	toastLabel.TextStrokeTransparency = 0.2
	task.delay(3, function()
		if token == toastToken then
			toastLabel.Text = ""
		end
	end)
end

local feedOrder = 0
function Ui.feed(text: string, rarityId: string?)
	feedOrder += 1
	local line = label({
		LayoutOrder = feedOrder,
		Size = UDim2.fromOffset(520, 22),
		BackgroundTransparency = 0.35,
		BackgroundColor3 = DARK,
		TextColor3 = if rarityId then ChestModels.rarityColor(rarityId) else LIGHT,
		Text = text,
		Parent = feedFrame,
	})
	corner(6).Parent = line
	local lines = {}
	for _, child in feedFrame:GetChildren() do
		if child:IsA("TextLabel") then
			table.insert(lines, child)
		end
	end
	table.sort(lines, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	while #lines > 4 do
		table.remove(lines, 1):Destroy()
	end
	task.delay(7, function()
		if line.Parent then
			line:Destroy()
		end
	end)
end

local foundToken = 0
function Ui.found(item, isNew: boolean)
	local chest = chestById[item.Chest]
	if not chest then
		return
	end
	local rarityIndex = ChestModels.rarityIndex(chest.rarity)
	local rarity = Config.RARITIES[rarityIndex]
	local color = ChestModels.rarityColor(chest.rarity)
	foundToken += 1
	local token = foundToken
	foundRarity.Text = string.upper(rarity.name)
	foundRarity.TextColor3 = color
	foundName.Text = itemName(item)
	foundName.TextColor3 = LIGHT
	foundIncome.Text = "+" .. short(itemIncome(item) * (state and state.rebirthMult or 1)) .. " coins/sec when buried"
	foundNew.Visible = isNew
	foundCard:FindFirstChildOfClass("UIStroke").Color = color
	foundCard.Visible = true
	local pop = foundCard:FindFirstChild("Pop") :: UIScale
	pop.Scale = 0.6
	task.spawn(function()
		for i = 1, 8 do
			if token ~= foundToken then
				return
			end
			pop.Scale = 0.6 + 0.4 * (1 - (1 - i / 8) ^ 3) + (if i == 6 then 0.05 else 0)
			task.wait(0.016)
		end
		pop.Scale = 1
	end)
	task.delay(rarity.reveal + 0.8, function()
		if token == foundToken then
			foundCard.Visible = false
		end
	end)
end

function Ui.chase(role: string, untilT: number, name: string)
	chaseInfo = { role = role, untilT = untilT, name = name }
end

function Ui.chaseEnd()
	chaseInfo = nil
end

local detectInfo = { charges = Config.DETECT_MAX_CHARGES, nextRefill = 0 }
function Ui.detect(charges: number, nextRefill: number)
	detectInfo.charges = charges
	detectInfo.nextRefill = nextRefill
end

function Ui.openShop()
	shopOpen = true
	shopFrame.Visible = true
	renderShop()
end

function Ui.closeShop()
	shopOpen = false
	shopFrame.Visible = false
end

function Ui.isShopOpen(): boolean
	return shopOpen
end

-- Таймеры: отлив, погоня, заряды детектора.
function Ui.step()
	local t = now()

	local tide = Tide.state(t, Config)
	local sectorName = Config.TIDE_SECTOR_NAMES[tide.sector]
	local left = tide.phaseEndsAt - t
	if tide.phase == "calm" then
		tideTitle.Text = "Low tide in " .. formatTime(left + Config.TIDE_WARNING)
		tideTitle.TextColor3 = LIGHT
		tideSub.Text = "Next: " .. sectorName .. " beach"
		local length = Config.TIDE_CYCLE - Config.TIDE_LOW - Config.TIDE_WARNING
		tideFill.Size = UDim2.fromScale(1 - left / length, 1)
		tideFill.BackgroundColor3 = BLUE
	elseif tide.phase == "warning" then
		tideTitle.Text = "LOW TIDE IN " .. formatTime(left)
		tideTitle.TextColor3 = GOLD
		tideSub.Text = sectorName .. " beach will be exposed!"
		tideFill.Size = UDim2.fromScale(1 - left / Config.TIDE_WARNING, 1)
		tideFill.BackgroundColor3 = GOLD
	else
		tideTitle.Text = "LOW TIDE! " .. formatTime(left)
		tideTitle.TextColor3 = Color3.fromRGB(120, 230, 255)
		tideSub.Text = sectorName .. ": chests exposed, one hit digs"
		tideFill.Size = UDim2.fromScale(left / Config.TIDE_LOW, 1)
		tideFill.BackgroundColor3 = Color3.fromRGB(120, 230, 255)
	end

	if chaseInfo and chaseInfo.untilT > t then
		local secondsLeft = chaseInfo.untilT - t
		chaseFrame.Visible = true
		if chaseInfo.role == "thief" then
			chaseLabel.Text = string.format("RUN! Keep %s for %d s", chaseInfo.name, math.ceil(secondsLeft))
			chaseFrame.BackgroundColor3 = Color3.fromRGB(30, 100, 40)
		else
			chaseLabel.Text = string.format("CATCH THE THIEF! %d s", math.ceil(secondsLeft))
			chaseFrame.BackgroundColor3 = Color3.fromRGB(120, 20, 20)
		end
		chaseFill.Size = UDim2.fromScale(secondsLeft / Config.CHASE_TIME, 1)
	else
		chaseFrame.Visible = false
	end

	local charges = detectInfo.charges
	local refillAt = detectInfo.nextRefill
	while charges < Config.DETECT_MAX_CHARGES and t >= refillAt do
		charges += 1
		refillAt += Config.DETECT_REFILL
	end
	local dots = string.rep("●", charges) .. string.rep("○", Config.DETECT_MAX_CHARGES - charges)
	if charges < Config.DETECT_MAX_CHARGES then
		dots ..= " " .. formatTime(refillAt - t)
	end
	detectDots.Text = dots
	detectButton.BackgroundColor3 = if charges > 0 then BLUE else Color3.fromRGB(80, 90, 110)
end

return Ui
