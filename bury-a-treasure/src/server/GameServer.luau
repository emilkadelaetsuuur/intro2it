-- Серверная логика серой коробки: копание, сундуки, закапывание, доход, кража,
-- лавка. Сервер решает всё; клиент только просит и рисует.
--
-- Главное правило: тайники существуют ТОЛЬКО в таблице `stashes` в памяти сервера.
-- Для них не создаётся ни одного объекта в Workspace или ReplicatedStorage, иначе
-- читер увидит их у себя на клиенте. Владелец получает координаты своих тайников
-- личным сообщением (событие State).
--
-- Данные пока живут в памяти и пропадают при выходе. Сохранение через ProfileStore —
-- следующий шаг плана (шаг 5).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Loot = require(Shared:WaitForChild("Loot"))
local NetModule = require(Shared:WaitForChild("Net"))

local GameServer = {}

type Item = { id: string, chestId: string }

type Stash = {
	key: string,
	cx: number,
	cz: number,
	ownerId: number,
	item: Item,
	buriedAt: number,
	hp: number,
	lastAlarm: number,
}

type Cell = {
	cx: number,
	cz: number,
	state: string, -- "digging" | "open" | "mound"
	hp: number,
	resetAt: number, -- для "digging": когда недокопанная яма зарастёт
	openUntil: number, -- для "open": когда яма станет холмиком
	moundUntil: number, -- для "open" и "mound": когда холмик исчезнет
}

type PlayerState = {
	coins: number,
	shovel: number, -- номер лопаты в Config.SHOVELS
	digPower: number,
	hold: { Item },
	stashKeys: { [string]: boolean },
	missStreak: number,
	lastSwing: number,
	busyUntil: number,
	tokens: number,
	tokenTime: number,
	ready: boolean,
}

local Net
local rng = Random.new()

local states: { [Player]: PlayerState } = {}
local stashes: { [string]: Stash } = {}
local cells: { [string]: Cell } = {}

local chestById = {}
for _, chest in Config.CHESTS do
	chestById[chest.id] = chest
end

local TOKEN_MAX = 12
local TOKEN_REFILL_PER_SECOND = 8
local SWING_TOLERANCE = 0.08 -- запас на сетевую задержку между ударами
local MAX_ITEM_ID_LENGTH = 64

local function now(): number
	return Workspace:GetServerTimeNow()
end

-- Ограничитель частоты запросов ("ведро токенов").
local function takeToken(st: PlayerState): boolean
	local t = now()
	st.tokens = math.min(TOKEN_MAX, st.tokens + (t - st.tokenTime) * TOKEN_REFILL_PER_SECOND)
	st.tokenTime = t
	if st.tokens < 1 then
		return false
	end
	st.tokens -= 1
	return true
end

-- Позиция живого персонажа по горизонтали. Берётся на сервере, клиенту не доверяем.
local function getCharacterXZ(player: Player): (number?, number?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return nil, nil
	end
	local position = root.Position
	if not Grid.isFinite(position.X) or not Grid.isFinite(position.Z) then
		return nil, nil
	end
	return position.X, position.Z
end

local function toast(player: Player, text: string)
	Net.Toast:FireClient(player, text)
end

local function countStashes(st: PlayerState): number
	local n = 0
	for _ in st.stashKeys do
		n += 1
	end
	return n
end

local function snapshot(st: PlayerState)
	local stashList = {}
	for key in st.stashKeys do
		local stash = stashes[key]
		if stash then
			table.insert(stashList, {
				cx = stash.cx,
				cz = stash.cz,
				chestId = stash.item.chestId,
				buriedAt = stash.buriedAt,
			})
		end
	end
	return {
		coins = st.coins,
		shovel = st.shovel,
		digPower = st.digPower,
		hold = st.hold,
		stashes = stashList,
	}
end

local function syncState(player: Player)
	local st = states[player]
	if st then
		Net.State:FireClient(player, snapshot(st))
	end
end

local function findInHold(st: PlayerState, itemId: string): (number?, Item?)
	for index, item in st.hold do
		if item.id == itemId then
			return index, item
		end
	end
	return nil, nil
end

local function playerByUserId(userId: number): Player?
	return Players:GetPlayerByUserId(userId)
end

-- Яма раскрыта: постоит открытой, потом станет холмиком, потом исчезнет.
local function openHole(cx: number, cz: number)
	local t = now()
	local cell: Cell = {
		cx = cx,
		cz = cz,
		state = "open",
		hp = 0,
		resetAt = 0,
		openUntil = t + Config.HOLE_OPEN_TIME,
		moundUntil = t + Config.HOLE_OPEN_TIME + Config.MOUND_TIME,
	}
	cells[Grid.key(cx, cz)] = cell
	Net.HoleUpdate:FireAllClients(cx, cz, "open", cell.openUntil, cell.moundUntil)
end

-- Холмик: так выглядит и старая яма, и свежий тайник — отличить нельзя.
local function makeMound(cx: number, cz: number)
	local t = now()
	local cell: Cell = {
		cx = cx,
		cz = cz,
		state = "mound",
		hp = Config.HOLE_HP,
		resetAt = 0,
		openUntil = 0,
		moundUntil = t + Config.MOUND_TIME,
	}
	cells[Grid.key(cx, cz)] = cell
	Net.HoleUpdate:FireAllClients(cx, cz, "mound", cell.moundUntil)
end

-- Тревога владельцу, если чужой копает прямо по тайнику или рядом с ним.
local function maybeAlarm(stash: Stash, digger: Player)
	if stash.ownerId == digger.UserId then
		return
	end
	local t = now()
	if t - stash.lastAlarm < Config.ALARM_COOLDOWN then
		return
	end
	local owner = playerByUserId(stash.ownerId)
	if not owner then
		return
	end
	stash.lastAlarm = t
	Net.Alarm:FireClient(owner, stash.cx, stash.cz, stash.item.chestId)
end

-- Тайников на сервере немного (игроки x места), поэтому простой перебор.
-- При росте онлайна заменить на пространственный хэш.
local function alarmNearby(digger: Player, x: number, z: number)
	for _, stash in stashes do
		if stash.ownerId ~= digger.UserId then
			local sx, sz = Grid.cellCenter(stash.cx, stash.cz, Config.CELL_SIZE)
			if Grid.distance(x, z, sx, sz) <= Config.ALARM_RADIUS then
				maybeAlarm(stash, digger)
			end
		end
	end
end

local function removeStash(stash: Stash)
	stashes[stash.key] = nil
	local owner = playerByUserId(stash.ownerId)
	local ownerState = owner and states[owner]
	if ownerState then
		ownerState.stashKeys[stash.key] = nil
	end
end

-- Тайник докопан: владелец забирает своё, чужой — крадёт.
-- Весь перенос предмета идёт одним блоком без ожиданий, чтобы не было дублей.
local function resolveStash(player: Player, st: PlayerState, stash: Stash)
	local chest = chestById[stash.item.chestId]

	if #st.hold >= Config.HOLD_SIZE then
		stash.hp = 1 -- оставляем тайник на месте, нужен ещё один удар
		toast(player, "Your hold is full. Sell or bury a chest first.")
		return
	end

	local isOwner = stash.ownerId == player.UserId
	local owner = playerByUserId(stash.ownerId)

	removeStash(stash)
	table.insert(st.hold, stash.item)
	openHole(stash.cx, stash.cz)

	if isOwner then
		toast(player, "You dug up your " .. chest.name .. ".")
		Net.ChestFound:FireClient(player, chest.id, false)
	else
		Net.ChestFound:FireClient(player, chest.id, true)
		Net.RarityFlash:FireAllClients(stash.cx, stash.cz, chest.rarity)
		local ownerName = if owner then owner.DisplayName else "someone"
		Net.Toast:FireAllClients(player.DisplayName .. " stole " .. chest.name .. " from " .. ownerName .. "!")
		if owner then
			syncState(owner)
		end
	end
	syncState(player)
end

-- Обычная яма докопана: сундук или кучка монет.
local function giveLoot(player: Player, st: PlayerState, cx: number, cz: number)
	local wantsChest = Loot.shouldGiveChest(st.missStreak, rng:NextNumber(), Config.CHEST_CHANCE, Config.PITY_HOLES)

	if wantsChest and #st.hold < Config.HOLD_SIZE then
		st.missStreak = 0
		local rarity = Loot.rollRarity(Config.RARITIES, rng:NextNumber())
		local chest = Loot.pickChest(Config.CHESTS, Config.RARITIES, rarity.id, rng:NextNumber())
		table.insert(st.hold, { id = HttpService:GenerateGUID(false), chestId = chest.id })
		Net.ChestFound:FireClient(player, chest.id, false)
		Net.RarityFlash:FireAllClients(cx, cz, chest.rarity)
	else
		if wantsChest then
			toast(player, "Your hold is full. Sell or bury a chest first.")
		else
			st.missStreak += 1
		end
		local coins = rng:NextInteger(Config.COIN_PILE_MIN, Config.COIN_PILE_MAX)
		st.coins += coins
		toast(player, "+" .. coins .. " coins")
	end
	syncState(player)
end

local function onDig(player: Player)
	local st = states[player]
	if not st or not takeToken(st) then
		return
	end
	local t = now()
	if t < st.busyUntil or t - st.lastSwing < Config.SWING_COOLDOWN - SWING_TOLERANCE then
		return
	end
	local x, z = getCharacterXZ(player)
	if not x or not z then
		return
	end
	if not Grid.inRect(x, z, Config.DIG_AREA) then
		toast(player, "You can only dig on the beach.")
		return
	end
	st.lastSwing = t

	local cx, cz = Grid.worldToCell(x, z, Config.CELL_SIZE)
	local key = Grid.key(cx, cz)
	local damage = Loot.digDamage(Config.SHOVELS[st.shovel].mult, st.digPower)

	-- 1. В клетке чей-то тайник.
	local stash = stashes[key]
	if stash then
		Net.Hit:FireAllClients(cx, cz)
		maybeAlarm(stash, player)
		stash.hp -= damage
		if stash.hp <= 0 then
			resolveStash(player, st, stash)
		end
		return
	end

	alarmNearby(player, x, z)

	local cell = cells[key]

	-- 2. Открытая яма: копать нечего.
	if cell and cell.state == "open" then
		return
	end

	Net.Hit:FireAllClients(cx, cz)

	-- 3. Пустой холмик: тратит удары и ничего не даёт.
	if cell and cell.state == "mound" then
		cell.hp -= damage
		if cell.hp <= 0 then
			openHole(cx, cz)
			toast(player, "Nothing here...")
		end
		return
	end

	-- 4. Свежий песок.
	if not cell then
		cell = {
			cx = cx,
			cz = cz,
			state = "digging",
			hp = Config.HOLE_HP,
			resetAt = 0,
			openUntil = 0,
			moundUntil = 0,
		}
		cells[key] = cell
	end
	cell.hp -= damage
	cell.resetAt = t + Config.DIGGING_RESET_TIME
	if cell.hp > 0 then
		Net.HoleUpdate:FireAllClients(cx, cz, "digging", cell.hp / Config.HOLE_HP)
		return
	end

	openHole(cx, cz)
	giveLoot(player, st, cx, cz)
end

local function onBury(player: Player, itemId: any)
	local st = states[player]
	if not st or not takeToken(st) then
		return
	end
	if typeof(itemId) ~= "string" or #itemId > MAX_ITEM_ID_LENGTH then
		return
	end
	local t = now()
	if t < st.busyUntil then
		return
	end
	local _, item = findInHold(st, itemId)
	if not item then
		return
	end
	if countStashes(st) >= Config.STASH_SLOTS then
		toast(player, "All your stash slots are in use (" .. Config.STASH_SLOTS .. ").")
		return
	end
	local x, z = getCharacterXZ(player)
	if not x or not z then
		return
	end
	if not Grid.inRect(x, z, Config.DIG_AREA) then
		toast(player, "You can only bury chests on the beach.")
		return
	end

	local cx, cz = Grid.worldToCell(x, z, Config.CELL_SIZE)
	local key = Grid.key(cx, cz)
	local chest = chestById[item.chestId]

	-- Попытка закопать поверх чужого тайника выдаёт его существование.
	-- Это сознательно оставлено как способ "нащупать" клад ценой 2 секунд
	-- и тревоги владельцу; пересмотреть на плейтестах.
	local existing = stashes[key]
	if existing then
		maybeAlarm(existing, player)
		toast(player, "Something is already buried here!")
		return
	end

	st.busyUntil = t + Config.BURY_TIME
	Net.BuryStart:FireAllClients(player.UserId, cx, cz, chest.rarity, Config.BURY_TIME)

	task.delay(Config.BURY_TIME, function()
		-- За 2 секунды всё могло измениться: проверяем заново.
		local current = states[player]
		if current ~= st then
			return
		end
		local index, stillThere = findInHold(st, itemId)
		if not index or not stillThere then
			return
		end
		local nx, nz = getCharacterXZ(player)
		if not nx or not nz then
			return
		end
		local centerX, centerZ = Grid.cellCenter(cx, cz, Config.CELL_SIZE)
		if Grid.distance(nx, nz, centerX, centerZ) > Config.CELL_SIZE * 1.5 then
			toast(player, "You moved away. Stand still while burying.")
			return
		end
		if stashes[key] or countStashes(st) >= Config.STASH_SLOTS then
			return
		end

		table.remove(st.hold, index)
		stashes[key] = {
			key = key,
			cx = cx,
			cz = cz,
			ownerId = player.UserId,
			item = stillThere,
			buriedAt = now(),
			hp = Config.HOLE_HP * Config.STASH_HP_MULT,
			lastAlarm = 0,
		}
		st.stashKeys[key] = true
		makeMound(cx, cz)
		toast(player, chest.name .. " buried. It earns " .. chest.income .. " coins per second.")
		syncState(player)
	end)
end

local function onSell(player: Player, itemId: any)
	local st = states[player]
	if not st or not takeToken(st) then
		return
	end
	if typeof(itemId) ~= "string" or #itemId > MAX_ITEM_ID_LENGTH then
		return
	end
	if now() < st.busyUntil then
		return
	end
	local x, z = getCharacterXZ(player)
	if not x or not z then
		return
	end
	if not Grid.inRect(x, z, Config.DOCK_AREA) then
		toast(player, "Go to the dock to sell chests.")
		return
	end
	local index, item = findInHold(st, itemId)
	if not index or not item then
		return
	end
	local chest = chestById[item.chestId]
	local price = Loot.sellPrice(chest.income, Config.SELL_SECONDS)
	table.remove(st.hold, index)
	st.coins += price
	toast(player, "Sold " .. chest.name .. " for " .. price .. " coins.")
	syncState(player)
end

local function onBuyShovel(player: Player)
	local st = states[player]
	if not st or not takeToken(st) then
		return
	end
	local x, z = getCharacterXZ(player)
	if not x or not z then
		return
	end
	if not Grid.inRect(x, z, Config.DOCK_AREA) then
		toast(player, "Go to the dock to buy a shovel.")
		return
	end
	local nextShovel = Config.SHOVELS[st.shovel + 1]
	if not nextShovel then
		toast(player, "You already have the best shovel.")
		return
	end
	if st.coins < nextShovel.price then
		toast(player, "Not enough coins: " .. nextShovel.name .. " costs " .. nextShovel.price .. ".")
		return
	end
	st.coins -= nextShovel.price
	st.shovel += 1
	toast(player, "Bought " .. nextShovel.name .. "! Digging is x" .. nextShovel.mult .. " faster.")
	syncState(player)
end

-- Клиент загрузился: отдаём его состояние и уже существующие ямы.
local function onReady(player: Player)
	local st = states[player]
	if not st or st.ready then
		return
	end
	st.ready = true
	syncState(player)
	for _, cell in cells do
		if cell.state == "digging" then
			Net.HoleUpdate:FireClient(player, cell.cx, cell.cz, "digging", cell.hp / Config.HOLE_HP)
		elseif cell.state == "open" then
			Net.HoleUpdate:FireClient(player, cell.cx, cell.cz, "open", cell.openUntil, cell.moundUntil)
		else
			Net.HoleUpdate:FireClient(player, cell.cx, cell.cz, "mound", cell.moundUntil)
		end
	end
end

local function onPlayerAdded(player: Player)
	local t = now()
	states[player] = {
		coins = 0,
		shovel = 1,
		digPower = 1,
		hold = {},
		stashKeys = {},
		-- Первая яма нового игрока всегда даёт сундук.
		missStreak = Config.PITY_HOLES - 1,
		lastSwing = 0,
		busyUntil = 0,
		tokens = TOKEN_MAX,
		tokenTime = t,
		ready = false,
	}
end

-- Игрок вышел: его тайники исчезают с острова (в полной версии сундуки
-- возвращаются в сохранённый трюм, см. раздел плана об уходе владельца).
local function onPlayerRemoving(player: Player)
	local st = states[player]
	if st then
		for key in st.stashKeys do
			stashes[key] = nil
		end
	end
	states[player] = nil
end

-- Раз в секунду: доход тайников и старение ям.
local function everySecond()
	local t = now()

	local earned: { [Player]: boolean } = {}
	for _, stash in stashes do
		local owner = playerByUserId(stash.ownerId)
		local st = owner and states[owner]
		if owner and st then
			local chest = chestById[stash.item.chestId]
			local aging = Loot.agingMultiplier(t - stash.buriedAt, Config.AGING_FULL_TIME, Config.AGING_MAX_MULT)
			st.coins += Loot.incomePerSecond(chest.income, aging)
			earned[owner] = true
		end
	end
	for owner in earned do
		Net.Coins:FireClient(owner, states[owner].coins)
	end

	for key, cell in cells do
		if cell.state == "digging" and t >= cell.resetAt then
			cells[key] = nil
			Net.HoleUpdate:FireAllClients(cell.cx, cell.cz, "clear")
		elseif cell.state == "open" and t >= cell.openUntil then
			cell.state = "mound"
			cell.hp = Config.HOLE_HP
		elseif cell.state == "mound" and t >= cell.moundUntil then
			cells[key] = nil
		end
	end
end

function GameServer.start()
	Net = NetModule.setup()

	Net.Ready.OnServerEvent:Connect(onReady)
	Net.Dig.OnServerEvent:Connect(onDig)
	Net.Bury.OnServerEvent:Connect(onBury)
	Net.Sell.OnServerEvent:Connect(onSell)
	Net.BuyShovel.OnServerEvent:Connect(onBuyShovel)

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end

	task.spawn(function()
		while true do
			task.wait(1)
			everySecond()
		end
	end)
end

return GameServer
