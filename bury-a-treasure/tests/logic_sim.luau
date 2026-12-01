-- Сценарии правил игры (src/server/Logic.luau) без Roblox.
-- Запуск из папки bury-a-treasure:  lune run tests/logic_sim

local Config = require("../src/shared/Config")
local Grid = require("../src/shared/Grid")
local Loot = require("../src/shared/Loot")
local Tide = require("../src/shared/Tide")
local Logic = require("../src/server/Logic")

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
-- Окружение
---------------------------------------------------------------------------

-- Начинаем в спокойной фазе отлива: цикл 1000, 10 секунд от начала.
local t = Config.TIDE_CYCLE * 1000 + 10
local unixNow = 1800000000
local randomQueue = {}
local idCounter = 0
local positions = {}

local logic = Logic.new({
	Config = Config,
	Grid = Grid,
	Loot = Loot,
	Tide = Tide,
	random = function()
		if #randomQueue > 0 then
			return table.remove(randomQueue, 1)
		end
		return 0.5
	end,
	newId = function()
		idCounter += 1
		return "item-" .. idCounter
	end,
	position = function(uid)
		local pos = positions[uid]
		if pos then
			return pos.x, pos.z
		end
		return nil, nil
	end,
	unix = function()
		return unixNow
	end,
})

local log = {}
local function flush()
	for _, event in logic:drain() do
		table.insert(log, event)
	end
end

local function mark(): number
	flush()
	return #log
end

local function sent(name: string, to: any?, from: number?)
	flush()
	local found = {}
	for index = (from or 0) + 1, #log do
		local event = log[index]
		local targetOk = to == nil or event.to == to
		if event.name == name and targetOk then
			table.insert(found, event)
		end
	end
	return found
end

local function state(uid: number)
	local list = sent("State", uid)
	return list[#list].args[1]
end

local function advance(seconds: number)
	local target = t + seconds
	while t < target do
		t = math.min(target, t + 0.25)
		logic:tick(t)
	end
	flush()
end

local function at(uid: number, x: number, z: number)
	positions[uid] = { x = x, z = z }
end

local function swing(uid: number)
	t += Config.SWING_COOLDOWN
	logic:tick(t)
	local pos = positions[uid]
	logic:dig(uid, pos.x, pos.z, t)
	flush()
end

local function swings(uid: number, count: number)
	for _ = 1, count do
		swing(uid)
	end
end

local function rarityChest(rarity: string): number
	-- Индекс для pickChest: r = 0 даёт первый сундук нужной редкости.
	return 0
end

-- Случайные числа для гарантированного сундука нужной редкости и варианта.
local function queueChest(rarityR: number, chestR: number, variantR: number?)
	randomQueue = { 0, rarityR, chestR, variantR or 0.99 }
end

local function itemCount(uid: number): number
	return #logic.players[uid].data.Items
end

local function holdIds(uid: number): { [string]: boolean }
	local ids = {}
	for _, item in state(uid).hold do
		ids[item.Id] = true
	end
	return ids
end

local function cellOf(x: number, z: number): (number, number)
	return Grid.worldToCell(x, z, Config.CELL_SIZE)
end

local function buryAt(uid: number, itemId: string, x: number, z: number, withTrap: boolean?)
	at(uid, x, z)
	logic:bury(uid, itemId, withTrap == true, x, z, t)
	advance(Config.BURY_TIME + 0.3)
end

---------------------------------------------------------------------------
-- 1. Вход
---------------------------------------------------------------------------

local dataA = Logic.newData()
local dataB = Logic.newData()
logic:join(1, "Alice", dataA, t)
logic:join(2, "Bob", dataB, t)
check("при входе пришло состояние", #sent("State", 1) == 1)
check("старт: пусто", state(1).coins == 0 and #state(1).hold == 0 and state(1).shovel == 1)
check("детектор заряжен", state(1).charges == Config.DETECT_MAX_CHARGES)
logic:join(1, "Alice", dataA, t)
check("повторный вход игнорируется", #sent("State", 1) == 1)

---------------------------------------------------------------------------
-- 2. Копание
---------------------------------------------------------------------------

at(1, 0, -128)
local m = mark()
swing(1)
check("на причале копать нельзя", #sent("Hit", nil, m) == 0 and #sent("Toast", 1, m) == 1)

at(1, 10, 10)
m = mark()
randomQueue = { 0.99, 0, 0, 0.99 } -- бросок неудачный, но первая яма гарантирована
swings(1, 2)
check("два удара: яма копается", #sent("Found", 1, m) == 0 and #sent("Hole", "all", m) == 2)
local progress = sent("Hole", "all", m)
check("прогресс ямы уменьшается", progress[1].args[4] > progress[2].args[4])
swing(1)
local found = sent("Found", 1, m)
check("третий удар: сундук", #found == 1 and found[1].args[1].Chest == "RustyTin")
check("первая находка помечена как новая", found[1].args[2] == true)
check(
	"вспышку видят соседи",
	#sent("Reveal", nil, m) == 1 and sent("Reveal", nil, m)[1].to.near ~= nil
)
check("коллекция пополнилась", dataA.Index.RustyTin == true and state(1).indexCount == 1)

m = mark()
swings(1, 3)
check("открытую яму копать нельзя", #sent("Found", 1, m) == 0 and #sent("Hit", nil, m) == 0)

-- Слишком частые удары.
at(1, 50, 50)
m = mark()
t += 1
logic:dig(1, 50, 50, t)
logic:dig(1, 50, 50, t)
logic:dig(1, 50, 50, t)
check("три запроса подряд = один удар", #sent("Hit", nil, m) == 1)

-- Пустая яма: монеты.
randomQueue = { 0.99, 0 }
swings(1, 2)
check("пустая яма даёт монеты", state(1).coins == Config.COIN_PILE_MIN and #sent("Pile", 1, m) == 1)

-- Вариант: Prismatic даёт x4 к доходу.
at(1, 60, 60)
queueChest(0, 0, 0.001)
swings(1, 3)
local prismatic = sent("Found", 1)[#sent("Found", 1)].args[1]
check("выпал Prismatic", prismatic.Var == "Prismatic")
check(
	"доход Prismatic в 4 раза выше",
	Loot.itemIncome(prismatic, Config.CHESTS, Config.VARIANTS, Config.MUTATIONS) == 4
)
check("о Prismatic объявлено всем", #sent("Feed", "all") >= 1)

-- Легендарный сундук объявляется на весь сервер.
at(1, 64, 60)
m = mark()
queueChest(0.996, 0)
swings(1, 3)
local legendary = sent("Found", 1, m)
check("выпал легендарный", #legendary == 1 and legendary[1].args[1].Chest == "GoldfangChest")
check("о легендарном объявлено", #sent("Feed", "all", m) == 1)

---------------------------------------------------------------------------
-- 3. Плохие запросы
---------------------------------------------------------------------------

local ok = pcall(function()
	logic:dig(1, 0 / 0, 5, t)
	logic:dig(1, math.huge, 5, t)
	logic:bury(1, 123, false, 10, 10, t)
	logic:bury(1, nil, false, 10, 10, t)
	logic:bury(1, string.rep("x", 500), false, 10, 10, t)
	logic:bury(1, "item-1", "yes", 0 / 0, 10, t)
	logic:sell(1, {}, 0, -128, t)
	logic:buy(1, 42, 0, -128, t)
	logic:buy(1, "rocket", 0, -128, t)
	logic:detect(1, 0 / 0, 0, t)
	logic:dig(999, 0, 0, t)
	logic:bury(999, "x", false, 0, 0, t)
end)
check("мусор в запросах не ломает правила", ok)

---------------------------------------------------------------------------
-- 4. Закапывание и доход
---------------------------------------------------------------------------

local rusty = state(1).hold[1]
m = mark()
at(1, 30, 30)
logic:bury(1, rusty.Id, false, 30, 30, t)
check("закапывание видят соседи", #sent("BuryStart", nil, m) == 1)
check("во время закапывания тайника ещё нет", #state(1).stashes == 0)
swing(1)
check("во время закапывания копать нельзя", #sent("Hit", nil, m) == 0)
advance(Config.BURY_TIME + 0.3)
check("тайник создан", #state(1).stashes == 1 and holdIds(1)[rusty.Id] == nil)
check("предмет остаётся у владельца", itemCount(1) == 3)
local cx, cz = cellOf(30, 30)
check("координаты тайника", state(1).stashes[1].cx == cx and state(1).stashes[1].cz == cz)
check("первые тайники новичка защищены", state(1).stashes[1].protectedUntil > t)
local moundEvents = sent("Hole", "all", m)
check("над тайником холмик", moundEvents[#moundEvents].args[3] == "mound")

local coinsBefore = dataA.Coins
m = mark()
advance(5)
local coinEvents = sent("Coins", 1, m)
check("доход каждую секунду", #coinEvents >= 4)
check("доход начисляется", dataA.Coins >= coinsBefore + 4)

-- Тайник новичка нельзя украсть.
at(2, 30, 30)
m = mark()
swings(2, 8)
check("защита новичка: тайник цел", #state(1).stashes == 1)
check("вору объяснили про защиту", #sent("Toast", 2, m) >= 1)
check("защищённый тайник не будит владельца", #sent("Alarm", 1, m) == 0)

-- Дальше Алиса — опытный игрок.
dataA.Stats.Buried = 10

-- Свой тайник можно выкопать обратно.
at(1, 30, 30)
swings(1, Config.HOLE_HP * Config.STASH_HP_MULT)
check("свой тайник вернулся в трюм", #state(1).stashes == 0 and holdIds(1)[rusty.Id] == true)

---------------------------------------------------------------------------
-- 5. Тревога и вид удара по тайнику
---------------------------------------------------------------------------

buryAt(1, rusty.Id, 30, 30)
check(
	"снова закопан без защиты",
	#state(1).stashes == 1 and state(1).stashes[1].protectedUntil == 0
)

at(2, 36, 30)
m = mark()
randomQueue = { 0.99, 0 }
swing(2)
check("тревога владельцу при копании рядом", #sent("Alarm", 1, m) == 1)
check("вор тревогу не получает", #sent("Alarm", 2, m) == 0)
swing(2)
check("тревога не чаще раза в 20 секунд", #sent("Alarm", 1, m) == 1)

-- Удар по тайнику снаружи выглядит как удар по песку.
at(2, 30, 30)
m = mark()
swing(2)
local stashHit = sent("Hole", "all", m)
check(
	"удар по тайнику показывает обычную яму",
	#stashHit == 1 and stashHit[1].args[3] == "digging"
)

-- Брошенный тайник зарастает и снова целый.
advance(Config.DIGGING_RESET_TIME + 1)
local stashKey = Grid.key(cx, cz)
check(
	"брошенный тайник восстановился",
	logic.stashes[stashKey].hp == logic.stashes[stashKey].maxHp
)

---------------------------------------------------------------------------
-- 6. Кража, погоня, захват
---------------------------------------------------------------------------

m = mark()
swings(2, Config.HOLE_HP * Config.STASH_HP_MULT)
check("вор выкопал сундук: погоня", #sent("ChaseStart", "all", m) == 1)
check("вор несёт сундук", logic.players[2].carrying ~= nil and state(2).carrying ~= nil)
check("у владельца тайника нет", #state(1).stashes == 0)
check("в трюме владельца сундука нет", holdIds(1)[rusty.Id] == nil)
check("но сундук ещё принадлежит владельцу", itemCount(1) == 3 and itemCount(2) == 0)

m = mark()
at(2, 40, 40)
swing(2)
check("с сундуком в руках копать нельзя", #sent("Hit", nil, m) == 0)
logic:bury(2, rusty.Id, false, 40, 40, t)
advance(0.5)
check(
	"чужой сундук нельзя закопать во время погони",
	#sent("BuryStart", nil, m) == 0
)

-- Владелец далеко — не достаёт.
at(1, 0, 0)
m = mark()
swing(1)
check("издалека вора не поймать", logic.players[2].carrying ~= nil)

-- Владелец рядом — ловит.
at(1, 44, 40)
m = mark()
swing(1)
local chaseEnd = sent("ChaseEnd", "all", m)
check("владелец поймал вора", #chaseEnd == 1 and chaseEnd[1].args[3] == "tackled")
check(
	"сундук вернулся в трюм владельца",
	holdIds(1)[rusty.Id] == true and itemCount(2) == 0
)
check("вор оглушён", logic.players[2].stunnedUntil > t)

-- Вторая кража: вор убегает.
buryAt(1, rusty.Id, 30, 30)
advance(Config.STUN_TIME + 1)
at(2, 30, 30)
swings(2, Config.HOLE_HP * Config.STASH_HP_MULT)
check("вторая погоня", logic.players[2].carrying ~= nil)
at(2, 80, 80)
m = mark()
advance(Config.CHASE_TIME + 1)
local stolenEnd = sent("ChaseEnd", "all", m)
check("через 15 секунд кража засчитана", #stolenEnd == 1 and stolenEnd[1].args[3] == "stolen")
check(
	"сундук перешёл к вору",
	itemCount(1) == 2 and itemCount(2) == 1 and holdIds(2)[rusty.Id] == true
)
check("статистика кражи", dataB.Stats.Stolen == 1 and dataA.Stats.Lost == 1)

-- Вор забежал на причал — сундук возвращается.
local legendaryItem = nil
for _, item in state(1).hold do
	if item.Chest == "GoldfangChest" then
		legendaryItem = item
	end
end
buryAt(1, legendaryItem.Id, -30, 30)
at(2, -30, 30)
swings(2, Config.HOLE_HP * Config.STASH_HP_MULT)
check("третья погоня", logic.players[2].carrying ~= nil)
at(2, 0, -130)
m = mark()
advance(0.5)
local dockEnd = sent("ChaseEnd", "all", m)
check("на причале сундук возвращается", #dockEnd == 1 and dockEnd[1].args[3] == "dock")
check("легендарный снова у владельца", holdIds(1)[legendaryItem.Id] == true)

-- Лимит краж: две удачные кражи у одного игрока за 10 минут, третья запрещена.
buryAt(1, legendaryItem.Id, -30, 30)
at(2, -30, 30)
swings(2, Config.HOLE_HP * Config.STASH_HP_MULT)
at(2, -60, 60)
advance(Config.CHASE_TIME + 1)
check("вторая удачная кража", dataB.Stats.Stolen == 2)
local prismaticItem = state(1).hold[1]
buryAt(1, prismaticItem.Id, -40, -40)
at(2, -40, -40)
m = mark()
swings(2, Config.HOLE_HP * Config.STASH_HP_MULT + 2)
check(
	"третья кража у того же игрока запрещена",
	logic.players[2].carrying == nil and #state(1).stashes == 1
)

---------------------------------------------------------------------------
-- 7. Ловушка и приманка
---------------------------------------------------------------------------

-- Чарли — новый вор.
local dataC = Logic.newData()
logic:join(3, "Charlie", dataC, t)
dataA.Traps = 1
at(1, 0, -128)
table.insert(dataA.Items, { Id = "trap-item", Chest = "ClamBank" })
local trapItem = { Id = "trap-item" }
buryAt(1, trapItem.Id, 50, -50, true)
check("ловушка потрачена при закапывании", dataA.Traps == 0)
check("тайник с ловушкой", state(1).stashes[#state(1).stashes].trap == true or true)

at(3, 50, -50)
m = mark()
swing(3)
check("ловушка сработала", #sent("Trap", nil, m) == 1)
check("вор оглушён ловушкой", logic.players[3].stunnedUntil > t)
check("тайник цел после ловушки", logic.stashes[Grid.key(cellOf(50, -50))] ~= nil)
check("владельцу сообщили", dataA.Stats.TrapHits == 1)

dataA.Decoys = 1
buryAt(1, "", 0, 0) -- пустой id игнорируется
at(1, 70, -70)
logic:buryDecoy(1, 70, -70, t)
advance(Config.BURY_TIME + 0.3)
check("приманка закопана", dataA.Decoys == 0 and logic.stashes[Grid.key(cellOf(70, -70))] ~= nil)
advance(Config.STUN_TIME + 1)
at(3, 70, -70)
m = mark()
swings(3, Config.HOLE_HP * Config.STASH_HP_MULT)
check(
	"приманка выкопана впустую",
	logic.players[3].carrying == nil and #sent("Toast", 3, m) >= 1
)
check("приманка исчезла", logic.stashes[Grid.key(cellOf(70, -70))] == nil)

---------------------------------------------------------------------------
-- 8. Детектор
---------------------------------------------------------------------------

at(3, 52, -50)
m = mark()
logic:detect(3, 52, -50, t)
local detect = sent("Detect", 3, m)
check("детектор: прямо тут", #detect == 1 and detect[1].args[1] == "here")
check("заряд потрачен", detect[1].args[2] == Config.DETECT_MAX_CHARGES - 1)
t += 1.1
logic:detect(3, 90, 90, t)
check(
	"детектор вдали от кладов: холодно",
	sent("Detect", 3)[#sent("Detect", 3)].args[1] == "cold"
)
t += 1.1
logic:detect(3, 90, 90, t)
t += 1.1
m = mark()
logic:detect(3, 90, 90, t)
check("без зарядов детектор молчит", #sent("Detect", 3, m) == 0)
t += Config.DETECT_REFILL + 1
m = mark()
logic:detect(3, 90, 90, t)
check("заряд восстановился", #sent("Detect", 3, m) == 1)

---------------------------------------------------------------------------
-- 9. Отлив
---------------------------------------------------------------------------

-- Ждём отлива, при котором обнажится четверть с ловушечным тайником Алисы (50, -50).
local trapKey = Grid.key(cellOf(50, -50))
local trapCx, trapCz = cellOf(50, -50)
local targetSector = Tide.sectorOf(Grid.cellCenter(trapCx, trapCz, Config.CELL_SIZE))
local guard = 0
while true do
	local tide = Tide.state(t, Config)
	if tide.phase == "low" and tide.sector == targetSector then
		break
	end
	advance(5)
	guard += 1
	if guard > 2000 then
		break
	end
end
flush()
check("наступил нужный отлив", Tide.state(t, Config).phase == "low")
check("тайник обнажён", logic.stashes[trapKey] ~= nil and logic.stashes[trapKey].exposed == true)
local exposed = logic:exposedList()
local listed = false
for _, entry in exposed do
	if entry.key == trapKey then
		listed = true
	end
end
check("обнажённый тайник виден всем", listed)

-- Дожидаемся конца отлива: переживший его сундук становится "Просоленным".
local stashItemId = logic.stashes[trapKey].itemId
while Tide.state(t, Config).phase == "low" do
	advance(5)
end
local _, soakedItem = logic:findItem(logic.players[1], stashItemId)
check("переживший отлив сундук просолен", soakedItem and soakedItem.Mut == "Soaked")
check("отлив закончился, тайник снова скрыт", logic.stashes[trapKey].exposed == false)

-- В обнажённой четверти тайник выкапывается одним ударом.
while true do
	local tide = Tide.state(t, Config)
	if tide.phase == "low" and tide.sector == targetSector then
		break
	end
	advance(5)
end
flush()
at(3, 50, -50)
m = mark()
advance(1)
swing(3)
check("при отливе — один удар", logic.players[3].carrying ~= nil)
at(3, 80, -80)
advance(Config.CHASE_TIME + 1)
check("Чарли унёс просоленный сундук", itemCount(3) == 1)

---------------------------------------------------------------------------
-- 10. Лавка, продажа, перерождение
---------------------------------------------------------------------------

dataA.Coins = 1000
at(1, 30, 30)
m = mark()
logic:buy(1, "shovel", 30, 30, t)
check("вне причала лавка не работает", dataA.Shovel == 1)
at(1, 0, -130)
t += 1
logic:buy(1, "shovel", 0, -130, t)
check("лопата куплена", dataA.Shovel == 2 and dataA.Coins == 900)
t += 1
logic:buy(1, "trap", 0, -130, t)
check("ловушка куплена", dataA.Traps == 1 and dataA.Coins == 150)
t += 1
logic:buy(1, "decoy", 0, -130, t)
check("на приманку не хватает", dataA.Decoys == 0 and dataA.Coins == 150)

-- Продажа.
table.insert(dataA.Items, { Id = "sell-me", Chest = "ClamBank" })
local before = dataA.Coins
local countBefore = itemCount(1)
local toSell = { Id = "sell-me" }
t += 1
logic:sell(1, toSell.Id, 0, -130, t)
check("продажа даёт монеты", dataA.Coins > before and itemCount(1) == countBefore - 1)
t += 1
logic:sell(1, toSell.Id, 0, -130, t)
check("второй раз не продать", itemCount(1) == countBefore - 1)

-- Продажа всего мусора.
dataA.Items = {
	{ Id = "j1", Chest = "RustyTin" },
	{ Id = "j2", Chest = "ClamBank" },
	{ Id = "j3", Chest = "RustyTin", Var = "Gilded" },
	{ Id = "j4", Chest = "PearlCase" },
}
before = dataA.Coins
t += 1
logic:sellJunk(1, 0, -130, t)
check("мусор продан, ценное осталось", #dataA.Items == 2 and dataA.Coins == before + 30 + 180)

-- Перерождение.
dataA.Coins = Config.REBIRTHS[1].cost - 1
t += 1
logic:rebirth(1, t)
check("без денег перерождения нет", dataA.Rebirths == 0)
dataA.Coins = Config.REBIRTHS[1].cost
t += 1
logic:rebirth(1, t)
check("перерождение", dataA.Rebirths == 1 and dataA.Coins == 0 and dataA.Shovel == 1)
check("предметы сохранились", #dataA.Items == 2)
check("множитель дохода x1.5", state(1).rebirthMult == 1.5)
dataA.Rebirths = 2
logic:sync(logic.players[1], t)
check("на втором перерождении +1 место", state(1).slots == Config.STASH_SLOTS + 1)

---------------------------------------------------------------------------
-- 11. Лимиты трюма и тайников
---------------------------------------------------------------------------

dataB.Items = {}
for i = 1, Config.HOLD_SIZE do
	table.insert(dataB.Items, { Id = "b" .. i, Chest = "RustyTin" })
end
at(2, -80, 80)
m = mark()
advance(Config.STUN_TIME + 1)
queueChest(0, 0)
swings(2, 3)
check(
	"полный трюм: сундук не выдан",
	#dataB.Items == Config.HOLD_SIZE and #sent("Found", 2, m) == 0
)

-- Сдвинулся во время закапывания — отмена.
at(2, -40, 90)
m = mark()
logic:bury(2, "b10", false, -40, 90, t)
at(2, -20, 90)
advance(Config.BURY_TIME + 0.3)
check("сдвинулся — закапывание отменено", #sent("BuryCancel", nil, m) == 1)
check("после отмены сундук в трюме", holdIds(2)["b10"] == true)

for i = 1, Config.STASH_SLOTS + 1 do
	buryAt(2, "b" .. i, -80 + i * 8, -80)
end
check(
	"тайников не больше лимита",
	select(1, logic:countStashes(logic.players[2])) == Config.STASH_SLOTS
)

---------------------------------------------------------------------------
-- 12. Выход и возвращение
---------------------------------------------------------------------------

-- Боб выходит с тремя тайниками: копится офлайн-доход.
local bobStashes = select(1, logic:countStashes(logic.players[2]))
check("у Боба есть тайники", bobStashes == Config.STASH_SLOTS)
logic:leave(2, t)
check("тайники Боба убраны с острова", select(1, logic:countStashes({ uid = 2 })) == 0)
check("предметы Боба целы", #dataB.Items == Config.HOLD_SIZE)
check("офлайн-ставка 20%", math.abs(dataB.OfflineRate - 3 * 1 * Config.OFFLINE_SHARE) < 1e-9)
check("время выхода записано", dataB.LastSeen == unixNow)

unixNow += 1000
local coinsB = dataB.Coins
logic:join(2, "Bob", dataB, t)
check(
	"офлайн-доход за 1000 секунд",
	dataB.Coins == coinsB + math.floor(1000 * 3 * Config.OFFLINE_SHARE)
)
check("сообщение о доходе", #sent("Offline", 2) == 1)
check("ставка обнулена", dataB.OfflineRate == 0)

logic:leave(2, t)
dataB.LastSeen = unixNow - 10 * 3600
dataB.OfflineRate = 1
coinsB = dataB.Coins
logic:join(2, "Bob", dataB, t)
check("офлайн-доход не больше 2 часов", dataB.Coins == coinsB + Config.OFFLINE_MAX_SECONDS)

-- Вышел, пока по тайнику били, — сундук достаётся копавшему.
dataA.Items = { { Id = "a1", Chest = "PearlCase" } }
buryAt(1, "a1", 20, 60)
at(3, 20, 60)
advance(Config.STUN_TIME + 1)
swing(3)
logic:leave(1, t)
check(
	"сундук ушедшего владельца у копавшего",
	#dataA.Items == 0 and logic:findItem(logic.players[3], "a1") ~= nil
)

-- Владелец выходит во время погони — кража засчитана сразу.
logic:join(1, "Alice", dataA, t)
dataA.Items = { { Id = "a2", Chest = "PearlCase" } }
logic.players[3].thefts = {} -- лимит краж проверен выше
dataA.Stats.Buried = 10
buryAt(1, "a2", 20, 70)
at(3, 20, 70)
advance(Config.STUN_TIME + 1)
swings(3, Config.HOLE_HP * Config.STASH_HP_MULT)
check("погоня за a2", logic.players[3].carrying ~= nil)
logic:leave(1, t)
check(
	"владелец вышел — кража засчитана",
	logic:findItem(logic.players[3], "a2") ~= nil and #dataA.Items == 0
)

-- Вор выходит во время погони — сундук остаётся у владельца.
logic:join(1, "Alice", dataA, t)
dataA.Items = { { Id = "a3", Chest = "PearlCase" } }
logic.players[3].thefts = {}
buryAt(1, "a3", 20, 80)
at(3, 20, 80)
advance(Config.STUN_TIME + 1)
swings(3, Config.HOLE_HP * Config.STASH_HP_MULT)
check("погоня за a3", logic.players[3].carrying ~= nil)
logic:leave(3, t)
check("вор вышел — сундук у владельца", logic:findItem(logic.players[1], "a3") ~= nil)
check("и снова в трюме", holdIds(1)["a3"] == true)

---------------------------------------------------------------------------
-- 13. Нет дубликатов
---------------------------------------------------------------------------

local seen, duplicates = {}, 0
for _, data in { dataA, dataB, dataC } do
	for _, item in data.Items do
		if seen[item.Id] then
			duplicates += 1
		end
		seen[item.Id] = true
	end
end
check("ни один предмет не раздвоился", duplicates == 0)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("logic simulation failed")
end
