-- Точка входа клиента: ввод и связь событий сервера с эффектами (Fx) и
-- интерфейсом (Ui). Клиент ничего не решает: отправляет просьбы и показывает
-- то, что прислал сервер.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Loot = require(Shared:WaitForChild("Loot"))
local Net = require(Shared:WaitForChild("Net")).get()

local Fx = require(script:WaitForChild("Fx"))
local Ui = require(script:WaitForChild("Ui"))

local player = Players.LocalPlayer
local me = player.UserId

-- Лопата всегда в руке, панель инструментов не нужна.
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local function itemName(item): string
	return Loot.displayName(item, Config.CHESTS, Config.VARIANTS, Config.MUTATIONS)
end

---------------------------------------------------------------------------
-- Копание
---------------------------------------------------------------------------

local holding = false
local holdTouch: InputObject? = nil
local lastSwing = 0

local function shovelTool(): Tool?
	local character = player.Character
	local tool = character and character:FindFirstChild("Shovel")
	return if tool and tool:IsA("Tool") then tool else nil
end

local function swing()
	Net.Dig:FireServer()
	-- Стандартный скрипт анимации персонажа проигрывает взмах, когда в Tool
	-- появляется StringValue "toolanim" со значением "Slash".
	local tool = shovelTool()
	if tool then
		local anim = Instance.new("StringValue")
		anim.Name = "toolanim"
		anim.Value = "Slash"
		anim.Parent = tool
	end
end

local function startDigging(touch: InputObject?)
	holding = true
	holdTouch = touch
end

local function stopDigging()
	holding = false
	holdTouch = nil
end

local function detect()
	Net.UseDetector:FireServer()
end

local function isDigKey(input: InputObject): boolean
	return input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonX
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if isDigKey(input) then
		startDigging(nil)
	elseif input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonY then
		detect()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		-- Второй палец (джойстик) не прерывает копание.
		if input == holdTouch then
			stopDigging()
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 or isDigKey(input) then
		if holdTouch == nil then
			stopDigging()
		end
	end
end)

-- Клик мышью или касание мира с лопатой в руке тоже копает.
local function watchTool(tool: Instance)
	if not tool:IsA("Tool") or tool.Name ~= "Shovel" then
		return
	end
	tool.Activated:Connect(function()
		startDigging(nil)
	end)
	tool.Deactivated:Connect(function()
		if holdTouch == nil then
			stopDigging()
		end
	end)
end

local function onCharacter(character: Model)
	stopDigging()
	for _, child in character:GetChildren() do
		watchTool(child)
	end
	character.ChildAdded:Connect(watchTool)
end
if player.Character then
	onCharacter(player.Character)
end
player.CharacterAdded:Connect(onCharacter)

---------------------------------------------------------------------------
-- Интерфейс
---------------------------------------------------------------------------

Ui.init({
	onDigStart = function(input: InputObject)
		startDigging(if input.UserInputType == Enum.UserInputType.Touch then input else nil)
	end,
	onDigEnd = function(input: InputObject)
		if holdTouch == nil or input == holdTouch then
			stopDigging()
		end
	end,
	onDetect = detect,
	onBury = function(itemId: string, withTrap: boolean)
		Net.Bury:FireServer(itemId, withTrap)
	end,
	onDecoy = function()
		Net.Decoy:FireServer()
	end,
	onSell = function(itemId: string)
		Net.Sell:FireServer(itemId)
	end,
	onSellJunk = function()
		Net.SellJunk:FireServer()
	end,
	onBuy = function(what: string)
		Net.Buy:FireServer(what)
	end,
	onRebirth = function()
		Net.Rebirth:FireServer()
	end,
})

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "ShopPrompt" then
		Ui.openShop()
	end
end)

---------------------------------------------------------------------------
-- События сервера
---------------------------------------------------------------------------

Net.State.OnClientEvent:Connect(function(state)
	Ui.render(state)
	Ui.detect(state.charges, state.nextRefill)
	Fx.stashMarkers(state.stashes, state.rebirthMult)
	Fx.startMark(state.stats ~= nil and state.stats.Found == 0)
end)

Net.Coins.OnClientEvent:Connect(function(coins: number, rate: number)
	Ui.coins(coins, rate)
end)

Net.Hole.OnClientEvent:Connect(Fx.hole)
Net.Holes.OnClientEvent:Connect(Fx.holes)

Net.Hit.OnClientEvent:Connect(function(cx: number, cz: number, userId: number)
	Fx.hit(cx, cz, userId == me)
end)

Net.Found.OnClientEvent:Connect(function(item, isNew: boolean, cx: number, cz: number)
	Fx.reveal(cx, cz, item.Chest, item.Var, true)
	Ui.found(item, isNew)
end)

Net.Reveal.OnClientEvent:Connect(function(cx: number, cz: number, chestId: string, variantId: string?, userId: number)
	if userId ~= me then
		Fx.reveal(cx, cz, chestId, variantId, false)
	end
end)

Net.Pile.OnClientEvent:Connect(Fx.pile)

Net.BuryStart.OnClientEvent:Connect(Fx.buryStart)
Net.BuryCancel.OnClientEvent:Connect(function(userId: number)
	Fx.buryCancel(userId)
end)

Net.Toast.OnClientEvent:Connect(function(text: string, kind: string?)
	Ui.toast(text, kind)
end)

Net.Feed.OnClientEvent:Connect(function(text: string, rarityId: string?)
	Ui.feed(text, rarityId)
end)

Net.Alarm.OnClientEvent:Connect(function(cx: number, cz: number, label: string, digger: string)
	Fx.alarm(cx, cz)
	Ui.toast("ALARM! " .. digger .. " is digging near your " .. label .. "!", "bad")
end)

Net.Trap.OnClientEvent:Connect(function(cx: number, cz: number, victimId: number)
	Fx.trap(cx, cz, victimId == me)
	if victimId == me then
		stopDigging()
	end
end)

Net.ChaseStart.OnClientEvent:Connect(function(thiefId: number, ownerId: number, item, untilT: number)
	if thiefId == me then
		stopDigging()
		Ui.chase("thief", untilT, itemName(item))
		Fx.sound("whoosh", nil, 1.3, 0.8)
	elseif ownerId == me then
		Ui.chase("owner", untilT, itemName(item))
		Fx.sound("whoosh", nil, 0.8, 0.8)
		Fx.shake(0.4, 0.4)
	end
end)

Net.ChaseEnd.OnClientEvent:Connect(function(thiefId: number, ownerId: number, result: string)
	if thiefId ~= me and ownerId ~= me then
		return
	end
	Ui.chaseEnd()
	if result == "tackled" then
		Fx.sound(if thiefId == me then "oof" else "tick", nil, 1, 0.9)
		if thiefId == me then
			Fx.shake(0.8, 0.4)
		end
	elseif result == "stolen" and thiefId == me then
		for i = 0, 4 do
			task.delay(i * 0.07, function()
				Fx.sound("tick", nil, 1 + i * 0.2, 0.7)
			end)
		end
	end
end)

Net.Detect.OnClientEvent:Connect(function(level: string, charges: number, nextRefill: number)
	Fx.detect(level)
	Ui.detect(charges, nextRefill)
end)

Net.Sold.OnClientEvent:Connect(function(coins: number, count: number)
	Ui.toast(
		string.format("Sold %d chest%s for %s coins", count, if count == 1 then "" else "s", Ui.short(coins)),
		"good"
	)
	Fx.sound("tick", nil, 1.6, 0.7)
end)

Net.Bought.OnClientEvent:Connect(function(_what: string, label: string)
	Ui.toast("Bought " .. label .. "!", "good")
	Fx.sound("tick", nil, 1.8, 0.7)
end)

Net.Reborn.OnClientEvent:Connect(function(_rebirths: number, mult: number)
	Ui.toast("REBORN! All income x" .. tostring(mult), "good")
	Fx.sound("whoosh", nil, 0.9, 1)
	Fx.shake(0.8, 0.8)
end)

Net.Offline.OnClientEvent:Connect(function(coins: number, seconds: number)
	Ui.toast(
		string.format("Welcome back! Your chests earned %s coins in %d min.", Ui.short(coins), math.floor(seconds / 60)),
		"good"
	)
end)

---------------------------------------------------------------------------
-- Каждый кадр
---------------------------------------------------------------------------

local uiTimer = 0
RunService.RenderStepped:Connect(function(dt)
	-- Подстраховка: палец отпущен, а событие отпускания не пришло.
	if holdTouch and holdTouch.UserInputState == Enum.UserInputState.End then
		stopDigging()
	end
	if holding and os.clock() - lastSwing >= Config.SWING_COOLDOWN + 0.02 then
		lastSwing = os.clock()
		swing()
	end
	Fx.step(dt)
	uiTimer += dt
	if uiTimer >= 0.1 then
		uiTimer = 0
		Ui.step()
	end
end)

Net.Ready:FireServer()
