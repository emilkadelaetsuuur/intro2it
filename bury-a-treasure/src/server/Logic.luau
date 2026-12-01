-- Правила игры. Модуль не обращается к Roblox API: время, случайные числа,
-- позиции игроков и модули настроек приходят снаружи (deps), а всё, что нужно
-- показать игрокам, складывается в очередь событий (outbox). Поэтому правила
-- целиком проверяются тестами вне Studio (tests/logic_sim.luau).
--
-- Главное правило безопасности: тайники существуют только здесь, в памяти
-- сервера. Клиенты узнают о чужом тайнике, только когда его раскрыли.
--
-- Цели событий: число (UserId игрока), "all" (все) или { near = { x, z, r } }
-- (игроки в радиусе r от точки).

local Logic = {}
Logic.__index = Logic

local MAX_ID_LENGTH = 64
local TOKEN_MAX = 14
local TOKEN_REFILL = 8 -- запросов в секунду
local SWING_TOLERANCE = 0.08 -- запас на сетевую задержку
local NEAR_RADIUS = 140 -- кто видит удары, вспышки и закапывание
local WARN_COOLDOWN = 2 -- как часто повторять одно и то же предупреждение

---------------------------------------------------------------------------
-- Создание
---------------------------------------------------------------------------

function Logic.newData()
	return {
		Coins = 0,
		Shovel = 1,
		DigPower = 1,
		Rebirths = 0,
		Items = {},
		Traps = 0,
		Decoys = 0,
		Index = {},
		Stats = { Found = 0, Stolen = 0, Lost = 0, Buried = 0, TrapHits = 0 },
		LastSeen = 0,
		OfflineRate = 0,
	}
end

function Logic.new(deps)
	local self = setmetatable({}, Logic)
	self.Config = deps.Config
	self.Grid = deps.Grid
	self.Loot = deps.Loot
	self.Tide = deps.Tide
	self.random = deps.random
	self.newId = deps.newId
	self.position = deps.position
	self.unix = deps.unix

	self.players = {}
	self.stashes = {}
	self.cells = {}
	self.reserved = {}
	self.outbox = {}
	self.lastIncome = nil
	self.lowCycle = nil -- номер цикла текущего отлива, если он идёт
	self.warnedCycle = nil

	self.chestById = {}
	for _, chest in self.Config.CHESTS do
		self.chestById[chest.id] = chest
	end
	self.rarityIndex = {}
	for index, rarity in self.Config.RARITIES do
		self.rarityIndex[rarity.id] = index
	end
	self.commonChests = {}
	for _, chest in self.Config.CHESTS do
		if chest.rarity == "Common" then
			table.insert(self.commonChests, chest.id)
		end
	end
	return self
end

---------------------------------------------------------------------------
-- События
---------------------------------------------------------------------------

function Logic:emit(to, name, ...)
	table.insert(self.outbox, { to = to, name = name, args = table.pack(...) })
end

function Logic:drain()
	local events = self.outbox
	self.outbox = {}
	return events
end

function Logic:near(cx, cz)
	local x, z = self.Grid.cellCenter(cx, cz, self.Config.CELL_SIZE)
	return { near = { x = x, z = z, r = NEAR_RADIUS } }
end

function Logic:toast(p, text, kind)
	self:emit(p.uid, "Toast", text, kind or "info")
end

-- Предупреждение, которое не повторяется чаще раза в пару секунд
-- (чтобы при зажатой кнопке не сыпались одинаковые сообщения).
function Logic:warn(p, key, text, t)
	if p.lastWarnKey == key and t - p.lastWarnAt < WARN_COOLDOWN then
		return
	end
	p.lastWarnKey = key
	p.lastWarnAt = t
	self:toast(p, text, "warn")
end

---------------------------------------------------------------------------
-- Вспомогательное
---------------------------------------------------------------------------

local function validId(value)
	return type(value) == "string" and #value > 0 and #value <= MAX_ID_LENGTH
end

local function finite(n)
	return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge
end

function Logic:takeToken(p, t)
	p.tokens = math.min(TOKEN_MAX, p.tokens + (t - p.tokenTime) * TOKEN_REFILL)
	p.tokenTime = t
	if p.tokens < 1 then
		return false
	end
	p.tokens -= 1
	return true
end

function Logic:findItem(p, itemId)
	for index, item in p.data.Items do
		if item.Id == itemId then
			return index, item
		end
	end
	return nil, nil
end

function Logic:inHold(p, item)
	return p.buried[item.Id] == nil and not p.pending[item.Id]
end

function Logic:holdCount(p)
	local n = 0
	for _, item in p.data.Items do
		if self:inHold(p, item) then
			n += 1
		end
	end
	return n
end

function Logic:holdFull(p)
	return self:holdCount(p) >= self.Config.HOLD_SIZE
end

function Logic:slotsFor(p)
	local slots = self.Config.STASH_SLOTS
	for _, at in self.Config.REBIRTH_SLOT_AT do
		if p.data.Rebirths >= at then
			slots += 1
		end
	end
	return slots
end

function Logic:countStashes(p)
	local real, decoys = 0, 0
	for _, stash in self.stashes do
		if stash.ownerId == p.uid then
			if stash.decoy then
				decoys += 1
			else
				real += 1
			end
		end
	end
	return real, decoys
end

function Logic:rebirthMult(p)
	return self.Loot.rebirthMultiplier(p.data.Rebirths, self.Config.REBIRTH_BONUS)
end

function Logic:itemIncome(item)
	local C = self.Config
	return self.Loot.itemIncome(item, C.CHESTS, C.VARIANTS, C.MUTATIONS)
end

function Logic:itemName(item)
	local C = self.Config
	return self.Loot.displayName(item, C.CHESTS, C.VARIANTS, C.MUTATIONS)
end

function Logic:rarityOf(chestId)
	local chest = self.chestById[chestId]
	return if chest then chest.rarity else "Common"
end

function Logic:stashCenter(stash)
	return self.Grid.cellCenter(stash.cx, stash.cz, self.Config.CELL_SIZE)
end

function Logic:copyItem(item)
	return { Id = item.Id, Chest = item.Chest, Var = item.Var, Mut = item.Mut }
end

function Logic:refillDetector(p, t)
	local C = self.Config
	while p.charges < C.DETECT_MAX_CHARGES and t >= p.nextRefill do
		p.charges += 1
		p.nextRefill += C.DETECT_REFILL
	end
end

---------------------------------------------------------------------------
-- Снимок состояния для клиента
---------------------------------------------------------------------------

function Logic:snapshot(p, t)
	self:refillDetector(p, t)
	local hold = {}
	for _, item in p.data.Items do
		if self:inHold(p, item) then
			table.insert(hold, self:copyItem(item))
		end
	end
	local stashes = {}
	for _, stash in self.stashes do
		if stash.ownerId == p.uid then
			local entry = {
				cx = stash.cx,
				cz = stash.cz,
				decoy = stash.decoy,
				trap = stash.trap,
				buriedAt = stash.buriedAt,
				protectedUntil = stash.protectedUntil,
				exposed = stash.exposed,
			}
			if not stash.decoy then
				local _, item = self:findItem(p, stash.itemId)
				if item then
					entry.item = self:copyItem(item)
				end
			end
			table.insert(stashes, entry)
		end
	end
	local indexCount = 0
	for _ in p.data.Index do
		indexCount += 1
	end
	local nextRebirth = self.Config.REBIRTHS[p.data.Rebirths + 1]
	return {
		coins = p.data.Coins,
		shovel = p.data.Shovel,
		rebirths = p.data.Rebirths,
		rebirthMult = self:rebirthMult(p),
		nextRebirthCost = if nextRebirth then nextRebirth.cost else nil,
		traps = p.data.Traps,
		decoys = p.data.Decoys,
		hold = hold,
		stashes = stashes,
		slots = self:slotsFor(p),
		charges = p.charges,
		nextRefill = p.nextRefill,
		indexCount = indexCount,
		indexTotal = #self.Config.CHESTS,
		stats = p.data.Stats,
		carrying = if p.carrying then { item = p.carrying.item, untilT = p.carrying.untilT } else nil,
	}
end

function Logic:sync(p, t)
	self:emit(p.uid, "State", self:snapshot(p, t))
end

---------------------------------------------------------------------------
-- Вход и выход
---------------------------------------------------------------------------

function Logic:join(uid, name, data, t)
	if self.players[uid] then
		return
	end
	local C = self.Config
	local p = {
		uid = uid,
		name = name,
		data = data,
		buried = {},
		pending = {},
		carrying = nil,
		burying = nil,
		missStreak = C.PITY_HOLES - 1, -- первая яма за сессию всегда с сундуком
		lastSwing = -math.huge,
		busyUntil = 0,
		stunnedUntil = 0,
		charges = C.DETECT_MAX_CHARGES,
		nextRefill = t,
		lastDetect = -math.huge,
		thefts = {},
		tokens = TOKEN_MAX,
		tokenTime = t,
		frac = 0,
		lastWarnKey = nil,
		lastWarnAt = 0,
	}
	self.players[uid] = p

	-- Офлайн-доход за время отсутствия.
	local now = self.unix()
	if data.LastSeen > 0 and data.OfflineRate > 0 then
		local elapsed = math.clamp(now - data.LastSeen, 0, C.OFFLINE_MAX_SECONDS)
		local amount = math.floor(elapsed * data.OfflineRate)
		if amount > 0 then
			data.Coins += amount
			self:emit(uid, "Offline", amount, elapsed)
		end
	end
	data.OfflineRate = 0

	self:sync(p, t)
end

function Logic:leave(uid, t)
	local p = self.players[uid]
	if not p then
		return
	end
	local C = self.Config

	-- Сам нёс чужой сундук — сундук возвращается владельцу.
	if p.carrying then
		self:endChase(p, "left", t)
	end
	-- Кто-то нёс сундук этого игрока — кража засчитывается сразу.
	for _, q in self.players do
		if q.carrying and q.carrying.ownerId == uid then
			self:endChase(q, "stolen", t)
		end
	end

	if p.burying then
		self.reserved[p.burying.key] = nil
		p.burying = nil
	end

	-- Вышел, пока по тайнику били: сундук достаётся тому, кто копал.
	for key, stash in self.stashes do
		if stash.ownerId == uid and not stash.decoy and stash.lastHitBy then
			local hitter = self.players[stash.lastHitBy]
			if
				hitter
				and hitter ~= p
				and t - stash.lastHitAt <= C.LEAVE_GRACE
				and not hitter.carrying
				and not self:holdFull(hitter)
			then
				local _, item = self:findItem(p, stash.itemId)
				self.stashes[key] = nil
				p.buried[stash.itemId] = nil
				self:transferItem(p, hitter, stash.itemId, t)
				if item then
					self:emit(
						"all",
						"Feed",
						p.name .. " left mid-raid. " .. hitter.name .. " keeps " .. self:itemName(item) .. "!",
						self:rarityOf(item.Chest)
					)
				end
				self:sync(hitter, t)
			end
		end
	end

	-- Офлайн-доход считается по тем сундукам, что остались закопаны.
	local rate = 0
	for key, stash in self.stashes do
		if stash.ownerId == uid then
			if stash.decoy then
				p.data.Decoys += 1 -- неиспользованная приманка возвращается
			else
				local _, item = self:findItem(p, stash.itemId)
				if item then
					rate += self:itemIncome(item) * self:rebirthMult(p)
				end
			end
			if stash.trap then
				p.data.Traps += 1 -- несработавшая ловушка возвращается
			end
			self.stashes[key] = nil
		end
	end
	p.data.OfflineRate = rate * C.OFFLINE_SHARE
	p.data.LastSeen = self.unix()
	self.players[uid] = nil
end

---------------------------------------------------------------------------
-- Ямы
---------------------------------------------------------------------------

function Logic:openHole(cx, cz, t)
	local C = self.Config
	local cell = {
		cx = cx,
		cz = cz,
		state = "open",
		hp = 0,
		resetAt = 0,
		openUntil = t + C.HOLE_OPEN_TIME,
		moundUntil = t + C.HOLE_OPEN_TIME + C.MOUND_TIME,
	}
	self.cells[self.Grid.key(cx, cz)] = cell
	self:emit("all", "Hole", cx, cz, "open", cell.openUntil, cell.moundUntil)
end

function Logic:makeMound(cx, cz, t)
	local C = self.Config
	local cell = {
		cx = cx,
		cz = cz,
		state = "mound",
		hp = C.HOLE_HP,
		resetAt = 0,
		openUntil = 0,
		moundUntil = t + C.MOUND_TIME,
	}
	self.cells[self.Grid.key(cx, cz)] = cell
	self:emit("all", "Hole", cx, cz, "mound", cell.moundUntil)
end

-- Все ямы и холмики для только что вошедшего игрока.
function Logic:holesList()
	local list = {}
	for _, cell in self.cells do
		table.insert(list, {
			cx = cell.cx,
			cz = cell.cz,
			state = cell.state,
			hp = cell.hp,
			openUntil = cell.openUntil,
			moundUntil = cell.moundUntil,
		})
	end
	return list
end

---------------------------------------------------------------------------
-- Копание
---------------------------------------------------------------------------

function Logic:dig(uid, x, z, t)
	local p = self.players[uid]
	if not p or not self:takeToken(p, t) or not finite(x) or not finite(z) then
		return
	end
	local C = self.Config
	if t < p.stunnedUntil or t < p.busyUntil then
		return
	end
	if t - p.lastSwing < C.SWING_COOLDOWN - SWING_TOLERANCE then
		return
	end

	-- Владелец бьёт вора, который несёт его сундук.
	if self:tryTackle(p, x, z, t) then
		p.lastSwing = t
		return
	end
	if p.carrying then
		self:warn(p, "carry", "Run! You can't dig while carrying a chest.", t)
		return
	end
	if not self.Grid.inRect(x, z, C.DIG_AREA) then
		self:warn(p, "area", "Dig on the beach, not on the dock.", t)
		return
	end
	p.lastSwing = t

	local cx, cz = self.Grid.worldToCell(x, z, C.CELL_SIZE)
	local key = self.Grid.key(cx, cz)
	local damage = self.Loot.digDamage(C.SHOVELS[p.data.Shovel].mult, p.data.DigPower)

	local stash = self.stashes[key]
	if stash then
		self:emit(self:near(cx, cz), "Hit", cx, cz, uid)
		self:hitStash(p, stash, damage, t)
		return
	end

	self:alarmNearby(p, x, z, t)

	local cell = self.cells[key]
	if cell and cell.state == "open" then
		self:warn(p, "open", "This hole is already dug. Step onto fresh sand!", t)
		return
	end
	self:emit(self:near(cx, cz), "Hit", cx, cz, uid)

	if cell and cell.state == "mound" then
		cell.hp -= damage
		if cell.hp <= 0 then
			self:openHole(cx, cz, t)
			self:warn(p, "empty", "Nothing here... just an old mound.", t)
		end
		return
	end

	if not cell then
		cell = {
			cx = cx,
			cz = cz,
			state = "digging",
			hp = C.HOLE_HP,
			resetAt = 0,
			openUntil = 0,
			moundUntil = 0,
		}
		self.cells[key] = cell
	end
	cell.hp -= damage
	cell.resetAt = t + C.DIGGING_RESET_TIME
	if cell.hp > 0 then
		self:emit("all", "Hole", cx, cz, "digging", cell.hp / C.HOLE_HP)
		return
	end

	self:openHole(cx, cz, t)
	self:giveLoot(p, cx, cz, t)
end

function Logic:giveLoot(p, cx, cz, t)
	local C = self.Config
	local Loot = self.Loot
	local wantsChest = Loot.shouldGiveChest(p.missStreak, self.random(), C.CHEST_CHANCE, C.PITY_HOLES)

	if wantsChest and not self:holdFull(p) then
		p.missStreak = 0
		local rarity = Loot.rollRarity(C.RARITIES, self.random())
		local chest = Loot.pickChest(C.CHESTS, C.RARITIES, rarity.id, self.random())
		local variant = Loot.rollVariant(C.VARIANTS, self.random())
		local item = { Id = self.newId(), Chest = chest.id, Var = if variant then variant.id else nil }
		table.insert(p.data.Items, item)
		local isNew = not p.data.Index[chest.id]
		p.data.Index[chest.id] = true
		p.data.Stats.Found += 1

		self:emit(p.uid, "Found", self:copyItem(item), isNew, cx, cz)
		self:emit(self:near(cx, cz), "Reveal", cx, cz, chest.id, item.Var, p.uid)
		if self.rarityIndex[chest.rarity] >= 5 or (variant and variant.id == "Prismatic") then
			self:emit("all", "Feed", p.name .. " dug up " .. self:itemName(item) .. "!", chest.rarity)
		end
		self:sync(p, t)
		return
	end

	if wantsChest then
		self:warn(p, "full", "Your hold is full! Sell or bury chests to make room.", t)
	else
		p.missStreak += 1
	end
	local span = C.COIN_PILE_MAX - C.COIN_PILE_MIN + 1
	local amount = C.COIN_PILE_MIN + math.min(math.floor(self.random() * span), span - 1)
	amount = math.floor(amount * self:rebirthMult(p))
	p.data.Coins += amount
	self:emit(p.uid, "Pile", amount, cx, cz)
	self:sync(p, t)
end

function Logic:alarm(stash, digger, t)
	if stash.ownerId == digger.uid or t - stash.lastAlarm < self.Config.ALARM_COOLDOWN then
		return
	end
	if t < stash.protectedUntil then
		return
	end
	local owner = self.players[stash.ownerId]
	if not owner then
		return
	end
	stash.lastAlarm = t
	local label = "decoy"
	if not stash.decoy then
		local _, item = self:findItem(owner, stash.itemId)
		label = if item then self:itemName(item) else "stash"
	end
	self:emit(owner.uid, "Alarm", stash.cx, stash.cz, label, digger.name)
end

function Logic:alarmNearby(p, x, z, t)
	for _, stash in self.stashes do
		if stash.ownerId ~= p.uid then
			local sx, sz = self:stashCenter(stash)
			if self.Grid.distance(x, z, sx, sz) <= self.Config.ALARM_RADIUS then
				self:alarm(stash, p, t)
			end
		end
	end
end

-- Удар по тайнику снаружи выглядит так же, как по обычному песку: яма растёт
-- и зарастает, если бросить. Иначе по разнице было бы видно, где клад.
function Logic:showStashProgress(stash, t)
	local C = self.Config
	self.cells[stash.key] = {
		cx = stash.cx,
		cz = stash.cz,
		state = "digging",
		hp = stash.hp,
		resetAt = t + C.DIGGING_RESET_TIME,
		openUntil = 0,
		moundUntil = 0,
	}
	self:emit("all", "Hole", stash.cx, stash.cz, "digging", math.clamp(stash.hp / stash.maxHp, 0, 1))
end

function Logic:removeStash(stash)
	self.stashes[self.Grid.key(stash.cx, stash.cz)] = nil
	local owner = self.players[stash.ownerId]
	if owner and stash.itemId then
		owner.buried[stash.itemId] = nil
	end
end

function Logic:hitStash(p, stash, damage, t)
	local C = self.Config
	local owner = self.players[stash.ownerId]

	-- Свой тайник: выкапываешь обратно в трюм.
	if stash.ownerId == p.uid then
		stash.hp -= damage
		if stash.hp > 0 then
			self:showStashProgress(stash, t)
			return
		end
		if not stash.decoy and self:holdFull(p) then
			stash.hp = 1
			self:warn(p, "full", "Your hold is full! Sell or bury chests to make room.", t)
			return
		end
		self:removeStash(stash)
		if stash.decoy then
			p.data.Decoys += 1
		end
		if stash.trap then
			p.data.Traps += 1
		end
		self:openHole(stash.cx, stash.cz, t)
		if stash.decoy then
			self:toast(p, "You dug up your decoy.")
		else
			local _, item = self:findItem(p, stash.itemId)
			self:toast(p, "You dug up your " .. (if item then self:itemName(item) else "chest") .. ".")
		end
		self:sync(p, t)
		return
	end

	-- Чужой тайник.
	if t < stash.protectedUntil then
		local left = math.ceil(stash.protectedUntil - t)
		self:warn(p, "protected", "This stash is protected by a beginner's charm for " .. left .. " s.", t)
		return
	end
	self:alarm(stash, p, t)
	stash.lastHitBy = p.uid
	stash.lastHitAt = t

	if stash.trap then
		stash.trap = false
		stash.hp = stash.maxHp
		p.stunnedUntil = t + C.STUN_TIME
		self:emit(self:near(stash.cx, stash.cz), "Trap", stash.cx, stash.cz, p.uid)
		self:toast(p, "BOOM! This stash was trapped.", "bad")
		if owner then
			owner.data.Stats.TrapHits += 1
			self:toast(owner, "Your trap launched " .. p.name .. " into the air!", "good")
			self:sync(owner, t)
		end
		return
	end

	stash.hp -= if stash.exposed then stash.hp else damage
	if stash.hp > 0 then
		self:showStashProgress(stash, t)
		return
	end

	if stash.decoy then
		self:removeStash(stash)
		self:openHole(stash.cx, stash.cz, t)
		self:toast(p, "It was a decoy! Nothing inside.", "bad")
		if owner then
			self:toast(owner, "Your decoy fooled " .. p.name .. "!", "good")
			self:sync(owner, t)
		end
		return
	end

	if self:holdFull(p) then
		stash.hp = 1
		self:warn(p, "full", "Your hold is full! Sell or bury chests first.", t)
		return
	end
	if owner and self:theftLimitReached(p, owner.uid, t) then
		stash.hp = 1
		self:warn(p, "limit", owner.name .. " was robbed too often. Try someone else's stash.", t)
		return
	end
	if not owner then
		-- Не должно случаться: тайники убираются при выходе владельца.
		self:removeStash(stash)
		return
	end

	-- Начинается погоня: вор несёт сундук, владелец может его догнать.
	local _, item = self:findItem(owner, stash.itemId)
	self:removeStash(stash)
	self:openHole(stash.cx, stash.cz, t)
	if not item then
		return
	end
	owner.pending[item.Id] = true
	p.carrying = {
		itemId = item.Id,
		ownerId = owner.uid,
		untilT = t + C.CHASE_TIME,
		item = self:copyItem(item),
	}
	self:emit("all", "ChaseStart", p.uid, owner.uid, self:copyItem(item), p.carrying.untilT)
	self:emit(
		"all",
		"Feed",
		p.name .. " dug up " .. owner.name .. "'s " .. self:itemName(item) .. "!",
		self:rarityOf(item.Chest)
	)
	self:toast(p, "Run! " .. owner.name .. " has " .. C.CHASE_TIME .. " s to catch you.", "good")
	self:toast(owner, "THIEF! " .. p.name .. " took your " .. self:itemName(item) .. ". Catch them!", "bad")
	self:sync(p, t)
	self:sync(owner, t)
end

function Logic:theftLimitReached(p, ownerId, t)
	local list = p.thefts[ownerId]
	if not list then
		return false
	end
	local recent = 0
	for _, at in list do
		if t - at < self.Config.THEFT_WINDOW then
			recent += 1
		end
	end
	return recent >= self.Config.THEFT_LIMIT
end

function Logic:transferItem(from, to, itemId, t)
	local index, item = self:findItem(from, itemId)
	if not index then
		return
	end
	table.remove(from.data.Items, index)
	from.pending[itemId] = nil
	from.buried[itemId] = nil
	table.insert(to.data.Items, item)
	to.data.Index[item.Chest] = true
	from.data.Stats.Lost += 1
	to.data.Stats.Stolen += 1
	to.thefts[from.uid] = to.thefts[from.uid] or {}
	table.insert(to.thefts[from.uid], t)
end

function Logic:tryTackle(p, x, z, t)
	for _, q in self.players do
		if q.carrying and q.carrying.ownerId == p.uid then
			local qx, qz = self.position(q.uid)
			if qx and qz and self.Grid.distance(x, z, qx, qz) <= self.Config.TACKLE_RANGE then
				q.stunnedUntil = t + self.Config.STUN_TIME
				self:endChase(q, "tackled", t)
				return true
			end
		end
	end
	return false
end

-- result: "stolen" — вор унёс; "tackled" — владелец догнал; "dock" — вор забежал
-- на причал; "left" — вор вышел из игры.
function Logic:endChase(q, result, t)
	local carry = q.carrying
	if not carry then
		return
	end
	q.carrying = nil
	local owner = self.players[carry.ownerId]
	local name = self:itemName(carry.item)
	local rarity = self:rarityOf(carry.item.Chest)

	if result == "stolen" and owner then
		self:transferItem(owner, q, carry.itemId, t)
		self:emit("all", "Feed", q.name .. " stole " .. name .. " from " .. owner.name .. "!", rarity)
		self:toast(q, "You got away with " .. name .. "!", "good")
		self:toast(owner, q.name .. " got away with your " .. name .. ".", "bad")
	elseif owner then
		owner.pending[carry.itemId] = nil
		if result == "tackled" then
			self:emit("all", "Feed", owner.name .. " caught " .. q.name .. " and took back " .. name .. "!", rarity)
			self:toast(owner, "Caught! " .. name .. " is back in your hold.", "good")
			self:toast(q, owner.name .. " caught you!", "bad")
		elseif result == "dock" then
			self:toast(owner, name .. " is back: the thief ran onto the dock.", "good")
			self:toast(q, "No hiding on the dock! The chest went back to its owner.", "bad")
		end
	end

	self:emit("all", "ChaseEnd", q.uid, carry.ownerId, result, carry.item)
	self:sync(q, t)
	if owner then
		self:sync(owner, t)
	end
end

---------------------------------------------------------------------------
-- Закапывание
---------------------------------------------------------------------------

function Logic:startBury(p, x, z, t, plan)
	local C = self.Config
	if not finite(x) or not finite(z) then
		return false
	end
	if p.carrying then
		self:warn(p, "carry", "Run! You can't bury while carrying a stolen chest.", t)
		return false
	end
	if t < p.stunnedUntil or t < p.busyUntil then
		return false
	end
	if not self.Grid.inRect(x, z, C.DIG_AREA) then
		self:warn(p, "area", "Bury chests on the beach.", t)
		return false
	end
	local cx, cz = self.Grid.worldToCell(x, z, C.CELL_SIZE)
	local key = self.Grid.key(cx, cz)
	local existing = self.stashes[key]
	if existing or self.reserved[key] then
		-- Попытка закопать поверх чужого клада выдаёт, что он там есть.
		if existing and existing.ownerId ~= p.uid then
			self:alarm(existing, p, t)
		end
		self:warn(p, "occupied", "Something is already buried here!", t)
		return false
	end

	self.reserved[key] = p.uid
	plan.key = key
	plan.cx = cx
	plan.cz = cz
	plan.doneAt = t + C.BURY_TIME
	p.burying = plan
	p.busyUntil = plan.doneAt
	self:emit(self:near(cx, cz), "BuryStart", p.uid, cx, cz, plan.showChest, plan.showVar, C.BURY_TIME)
	return true
end

function Logic:bury(uid, itemId, withTrap, x, z, t)
	local p = self.players[uid]
	if not p or not self:takeToken(p, t) or not validId(itemId) then
		return
	end
	withTrap = withTrap == true
	local _, item = self:findItem(p, itemId)
	if not item or not self:inHold(p, item) then
		return
	end
	local real = self:countStashes(p)
	if real >= self:slotsFor(p) then
		self:warn(p, "slots", "All " .. self:slotsFor(p) .. " stash slots are in use. Dig one up first.", t)
		return
	end
	if withTrap and p.data.Traps <= 0 then
		self:warn(p, "notrap", "You have no traps. Buy them at the dock shop.", t)
		return
	end
	self:startBury(p, x, z, t, {
		itemId = itemId,
		decoy = false,
		trap = withTrap,
		showChest = item.Chest,
		showVar = item.Var,
	})
end

function Logic:buryDecoy(uid, x, z, t)
	local p = self.players[uid]
	if not p or not self:takeToken(p, t) then
		return
	end
	local _, placed = self:countStashes(p)
	if p.data.Decoys <= 0 then
		self:warn(p, "nodecoy", "You have no decoys. Buy them at the dock shop.", t)
		return
	end
	if placed >= self.Config.DECOYS_PLACED_MAX then
		self:warn(p, "decoys", "You can have at most " .. self.Config.DECOYS_PLACED_MAX .. " decoys buried.", t)
		return
	end
	-- Приманка выглядит как настоящий обычный сундук.
	local fake = self.commonChests[math.min(math.floor(self.random() * #self.commonChests) + 1, #self.commonChests)]
	self:startBury(p, x, z, t, {
		itemId = nil,
		decoy = true,
		trap = false,
		showChest = fake,
		showVar = nil,
	})
end

function Logic:finishBury(p, t)
	local C = self.Config
	local plan = p.burying
	p.burying = nil
	self.reserved[plan.key] = nil

	local x, z = self.position(p.uid)
	local centerX, centerZ = self.Grid.cellCenter(plan.cx, plan.cz, C.CELL_SIZE)
	if not x or not z or self.Grid.distance(x, z, centerX, centerZ) > C.BURY_MAX_DRIFT then
		self:emit(self:near(plan.cx, plan.cz), "BuryCancel", p.uid, plan.cx, plan.cz)
		self:warn(p, "moved", "Bury cancelled: stand still while burying.", t)
		return
	end
	if self.stashes[plan.key] then
		return
	end

	if plan.decoy then
		local _, placed = self:countStashes(p)
		if p.data.Decoys <= 0 or placed >= C.DECOYS_PLACED_MAX then
			return
		end
		p.data.Decoys -= 1
	else
		local _, item = self:findItem(p, plan.itemId)
		local real = self:countStashes(p)
		if not item or not self:inHold(p, item) or real >= self:slotsFor(p) then
			return
		end
	end

	local trap = plan.trap and p.data.Traps > 0
	if trap then
		p.data.Traps -= 1
	end

	local protectedUntil = 0
	if not plan.decoy and p.data.Stats.Buried < C.NEWBIE_STASHES then
		protectedUntil = t + C.NEWBIE_PROTECT_TIME
	end

	local hp = C.HOLE_HP * C.STASH_HP_MULT
	local stash = {
		key = plan.key,
		cx = plan.cx,
		cz = plan.cz,
		ownerId = p.uid,
		itemId = plan.itemId,
		decoy = plan.decoy,
		trap = trap,
		buriedAt = t,
		hp = hp,
		maxHp = hp,
		lastAlarm = -math.huge,
		lastHitBy = nil,
		lastHitAt = -math.huge,
		protectedUntil = protectedUntil,
		exposed = false,
	}
	-- Закопал в открытую отливом четверть — тайник сразу на виду.
	local tide = self.Tide.state(t, C)
	if self.lowCycle == tide.cycle and self.Tide.sectorOf(centerX, centerZ) == tide.sector then
		stash.exposed = true
	end
	self.stashes[plan.key] = stash
	if not plan.decoy then
		p.buried[plan.itemId] = plan.key
		p.data.Stats.Buried += 1
	end
	self:makeMound(plan.cx, plan.cz, t)

	if plan.decoy then
		self:toast(p, "Decoy buried. Let them dig!", "good")
	elseif protectedUntil > 0 then
		self:toast(p, "Buried! Beginner's charm protects it for 3 minutes.", "good")
	else
		self:toast(p, "Buried! It earns coins every second.", "good")
	end
	self:sync(p, t)
end

---------------------------------------------------------------------------
-- Лавка, продажа, перерождение
---------------------------------------------------------------------------

function Logic:atDock(x, z)
	return finite(x) and finite(z) and self.Grid.inRect(x, z, self.Config.DOCK_AREA)
end

function Logic:sell(uid, itemId, x, z, t)
	local p = self.players[uid]
	if not p or not self:takeToken(p, t) or not validId(itemId) then
		return
	end
	if not self:atDock(x, z) then
		self:warn(p, "dock", "Sell chests at the dock.", t)
		return
	end
	local index, item = self:findItem(p, itemId)
	if not index or not self:inHold(p, item) then
		return
	end
	local price = self.Loot.sellPrice(self:itemIncome(item) * self:rebirthMult(p), self.Config.SELL_SECONDS)
	table.remove(p.data.Items, index)
	p.data.Coins += price
	self:emit(p.uid, "Sold", price, 1)
	self:sync(p, t)
end

-- Продать все обычные и необычные сундуки без варианта и мутации.
function Logic:sellJunk(uid, x, z, t)
	local p = self.players[uid]
	if not p or not self:takeToken(p, t) then
		return
	end
	if not self:atDock(x, z) then
		self:warn(p, "dock", "Sell chests at the dock.", t)
		return
	end
	local total, count = 0, 0
	for index = #p.data.Items, 1, -1 do
		local item = p.data.Items[index]
		local rarity = self:rarityOf(item.Chest)
		if
			self:inHold(p, item)
			and item.Var == nil
			and item.Mut == nil
			and (rarity == "Common" or rarity == "Uncommon")
		then
			total += self.Loot.sellPrice(self:itemIncome(item) * self:rebirthMult(p), self.Config.SELL_SECONDS)
			count += 1
			table.remove(p.data.Items, index)
		end
	end
	if count == 0 then
		self:warn(p, "nojunk", "No common chests to sell.", t)
		return
	end
	p.data.Coins += total
	self:emit(p.uid, "Sold", total, count)
	self:sync(p, t)
end

function Logic:buy(uid, what, x, z, t)
	local p = self.players[uid]
	if not p or not self:takeToken(p, t) or type(what) ~= "string" then
		return
	end
	local C = self.Config
	if not self:atDock(x, z) then
		self:warn(p, "dock", "The shop is on the dock.", t)
		return
	end
	local data = p.data

	local price, apply, label
	if what == "shovel" then
		local nextShovel = C.SHOVELS[data.Shovel + 1]
		if not nextShovel then
			self:warn(p, "best", "You already have the best shovel.", t)
			return
		end
		price, label = nextShovel.price, nextShovel.name
		apply = function()
			data.Shovel += 1
		end
	elseif what == "trap" then
		if data.Traps >= C.TRAP_MAX then
			self:warn(p, "trapmax", "You can carry at most " .. C.TRAP_MAX .. " traps.", t)
			return
		end
		price, label = C.TRAP_PRICE, "Spring Trap"
		apply = function()
			data.Traps += 1
		end
	elseif what == "decoy" then
		if data.Decoys >= C.DECOY_MAX then
			self:warn(p, "decoymax", "You can carry at most " .. C.DECOY_MAX .. " decoys.", t)
			return
		end
		price, label = C.DECOY_PRICE, "Decoy Chest"
		apply = function()
			data.Decoys += 1
		end
	else
		return
	end

	if data.Coins < price then
		self:warn(p, "coins", "Not enough coins for " .. label .. ".", t)
		return
	end
	data.Coins -= price
	apply()
	self:emit(p.uid, "Bought", what, label)
	self:sync(p, t)
end

function Logic:rebirth(uid, t)
	local p = self.players[uid]
	if not p or not self:takeToken(p, t) then
		return
	end
	local data = p.data
	local nextRebirth = self.Config.REBIRTHS[data.Rebirths + 1]
	if not nextRebirth then
		self:warn(p, "maxrebirth", "You reached the last rebirth.", t)
		return
	end
	if data.Coins < nextRebirth.cost then
		self:warn(p, "coins", "Not enough coins to rebirth.", t)
		return
	end
	data.Coins = 0
	data.Shovel = 1
	data.Rebirths += 1
	self:emit(p.uid, "Reborn", data.Rebirths, self:rebirthMult(p))
	self:emit("all", "Feed", p.name .. " was reborn! (x" .. self:rebirthMult(p) .. " income)", "Epic")
	self:sync(p, t)
end

---------------------------------------------------------------------------
-- Детектор
---------------------------------------------------------------------------

function Logic:detect(uid, x, z, t)
	local p = self.players[uid]
	if not p or not self:takeToken(p, t) or not finite(x) or not finite(z) then
		return
	end
	local C = self.Config
	if t - p.lastDetect < C.DETECT_COOLDOWN then
		return
	end
	self:refillDetector(p, t)
	if p.charges < 1 then
		self:warn(p, "charges", "Detector is recharging.", t)
		return
	end
	if p.charges == C.DETECT_MAX_CHARGES then
		p.nextRefill = t + C.DETECT_REFILL
	end
	p.charges -= 1
	p.lastDetect = t

	-- Ближайший чужой тайник или приманка; точное расстояние не сообщается.
	local best = math.huge
	for _, stash in self.stashes do
		if stash.ownerId ~= uid then
			local sx, sz = self:stashCenter(stash)
			best = math.min(best, self.Grid.distance(x, z, sx, sz))
		end
	end
	local level = "cold"
	if best <= C.DETECT_HERE then
		level = "here"
	elseif best <= C.DETECT_HOT then
		level = "hot"
	elseif best <= C.DETECT_RANGE then
		level = "warm"
	end
	self:emit(uid, "Detect", level, p.charges, p.nextRefill)
end

---------------------------------------------------------------------------
-- Отлив
---------------------------------------------------------------------------

function Logic:exposedList()
	local list = {}
	for key, stash in self.stashes do
		if stash.exposed then
			local chestId, var = "RustyTin", nil
			if not stash.decoy then
				local owner = self.players[stash.ownerId]
				local item = nil
				if owner then
					local _, found = self:findItem(owner, stash.itemId)
					item = found
				end
				if item then
					chestId, var = item.Chest, item.Var
				end
			end
			table.insert(list, { key = key, cx = stash.cx, cz = stash.cz, chest = chestId, var = var })
		end
	end
	return list
end

function Logic:updateTide(t)
	local C = self.Config
	local tide = self.Tide.state(t, C)
	local sectorName = C.TIDE_SECTOR_NAMES[tide.sector]

	if tide.phase == "warning" and self.warnedCycle ~= tide.cycle then
		self.warnedCycle = tide.cycle
		self:emit("all", "Feed", "Low tide soon! The " .. sectorName .. " beach will be exposed.", "Rare")
	end

	if tide.phase == "low" and self.lowCycle ~= tide.cycle then
		self.lowCycle = tide.cycle
		for _, stash in self.stashes do
			local sx, sz = self:stashCenter(stash)
			if self.Tide.sectorOf(sx, sz) == tide.sector then
				stash.exposed = true
			end
		end
		self:emit("all", "Feed", "LOW TIDE! Buried chests on the " .. sectorName .. " beach are exposed!", "Legendary")
		for _, p in self.players do
			self:sync(p, t)
		end
	elseif tide.phase ~= "low" and self.lowCycle ~= nil then
		self.lowCycle = nil
		-- Пережившие отлив сундуки становятся "Просоленными".
		local touched = {}
		for _, stash in self.stashes do
			if stash.exposed then
				stash.exposed = false
				stash.hp = stash.maxHp
				local owner = self.players[stash.ownerId]
				if owner and not stash.decoy then
					local _, item = self:findItem(owner, stash.itemId)
					if item and item.Mut == nil then
						item.Mut = "Soaked"
						self:toast(owner, self:itemName(item) .. " survived the low tide! Income x1.5.", "good")
					end
					touched[owner] = true
				end
			end
		end
		for owner in touched do
			self:sync(owner, t)
		end
	end
end

---------------------------------------------------------------------------
-- Ход времени
---------------------------------------------------------------------------

function Logic:payIncome(t)
	if self.lastIncome == nil then
		self.lastIncome = t
		return
	end
	local C = self.Config
	local seconds = 0
	while t - self.lastIncome >= 1 and seconds < 60 do
		self.lastIncome += 1
		seconds += 1
	end
	if t - self.lastIncome >= 1 then
		self.lastIncome = t -- после долгой паузы не платим больше минуты разом
	end
	if seconds == 0 then
		return
	end

	local rates = {}
	for _, stash in self.stashes do
		if not stash.decoy then
			local owner = self.players[stash.ownerId]
			if owner then
				local _, item = self:findItem(owner, stash.itemId)
				if item then
					local aging = self.Loot.agingMultiplier(t - stash.buriedAt, C.AGING_FULL_TIME, C.AGING_MAX_MULT)
					rates[owner] = (rates[owner] or 0) + self:itemIncome(item) * aging * self:rebirthMult(owner)
				end
			end
		end
	end
	for owner, rate in rates do
		owner.frac += rate * seconds
		local whole = math.floor(owner.frac)
		owner.frac -= whole
		owner.data.Coins += whole
		self:emit(owner.uid, "Coins", owner.data.Coins, rate)
	end
end

function Logic:tick(t)
	local C = self.Config

	for _, p in self.players do
		if p.burying and t >= p.burying.doneAt then
			self:finishBury(p, t)
		end
	end

	for _, p in self.players do
		if p.carrying then
			if t >= p.carrying.untilT then
				self:endChase(p, "stolen", t)
			else
				local x, z = self.position(p.uid)
				if x and z and self.Grid.inRect(x, z, C.DOCK_AREA) then
					self:endChase(p, "dock", t)
				end
			end
		end
	end

	self:payIncome(t)

	for key, cell in self.cells do
		if cell.state == "digging" and t >= cell.resetAt then
			self.cells[key] = nil
			self:emit("all", "Hole", cell.cx, cell.cz, "clear")
			-- Брошенный недокопанный тайник снова целый.
			local stash = self.stashes[key]
			if stash then
				stash.hp = stash.maxHp
			end
		elseif cell.state == "open" and t >= cell.openUntil then
			cell.state = "mound"
			cell.hp = C.HOLE_HP
		elseif cell.state == "mound" and t >= cell.moundUntil then
			self.cells[key] = nil
		end
	end

	self:updateTide(t)
end

return Logic
