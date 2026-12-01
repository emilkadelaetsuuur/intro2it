-- Проверка серверной логики без Roblox Studio.
-- Запуск из папки bury-a-treasure:  lune run tests/server_sim
--
-- Настоящий файл src/server/GameServer.luau загружается в поддельное окружение:
-- вместо Roblox подставлены простые заглушки (игроки, часы, сетевые события,
-- генератор случайных чисел). Это проверяет правила игры, но не заменяет
-- плейтест в Studio: движок, физика и интерфейс здесь не участвуют.

local fs = require("@lune/fs")
local luau = require("@lune/luau")

local Config = require("../src/shared/Config")
local Grid = require("../src/shared/Grid")
local Loot = require("../src/shared/Loot")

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
-- Поддельные часы и планировщик
---------------------------------------------------------------------------

local clock = 1000
local queue = {} -- { time, fn } или { time, co }

local function runDue(target: number)
	while true do
		local bestIndex, bestTime = nil, math.huge
		for index, entry in queue do
			if entry.time <= target and entry.time < bestTime then
				bestIndex, bestTime = index, entry.time
			end
		end
		if not bestIndex then
			break
		end
		local entry = table.remove(queue, bestIndex)
		clock = math.max(clock, entry.time)
		if entry.fn then
			entry.fn()
		else
			local ok, err = coroutine.resume(entry.co)
			if not ok then
				error("ошибка в фоновой задаче: " .. tostring(err))
			end
		end
	end
	clock = target
end

local function advance(seconds: number)
	runDue(clock + seconds)
end

local fakeTask = {
	delay = function(seconds: number, fn: () -> ())
		table.insert(queue, { time = clock + seconds, fn = fn })
	end,
	spawn = function(fn: () -> ())
		local co = coroutine.create(fn)
		local ok, err = coroutine.resume(co)
		if not ok then
			error("ошибка в task.spawn: " .. tostring(err))
		end
	end,
	wait = function(seconds: number)
		table.insert(queue, { time = clock + seconds, co = coroutine.running() })
		coroutine.yield()
	end,
}

---------------------------------------------------------------------------
-- Поддельные сетевые события
---------------------------------------------------------------------------

local log = {} -- всё, что сервер отправил клиентам

local remoteNames = {
	"Ready",
	"Dig",
	"Bury",
	"Sell",
	"BuyShovel",
	"State",
	"Coins",
	"HoleUpdate",
	"Hit",
	"ChestFound",
	"RarityFlash",
	"BuryStart",
	"Toast",
	"Alarm",
}

local remotes = {}
for _, name in remoteNames do
	local remote = { handler = nil }
	remote.OnServerEvent = {
		Connect = function(_, fn)
			remote.handler = fn
		end,
	}
	function remote:FireClient(player, ...)
		table.insert(log, { name = name, to = player, args = { ... } })
	end
	function remote:FireAllClients(...)
		table.insert(log, { name = name, to = "all", args = { ... } })
	end
	remotes[name] = remote
end

local function send(name: string, player, ...)
	remotes[name].handler(player, ...)
end

-- События с данным именем, отправленные после отметки `from`.
local function sent(name: string, to, from: number?)
	local found = {}
	for index = (from or 0) + 1, #log do
		local entry = log[index]
		if entry.name == name and (to == nil or entry.to == to) then
			table.insert(found, entry)
		end
	end
	return found
end

local function lastState(player)
	local states = sent("State", player)
	return states[#states].args[1]
end

---------------------------------------------------------------------------
-- Поддельные сервисы Roblox
---------------------------------------------------------------------------

local randomQueue = {} -- заранее заданные "случайные" числа
local fakeRandom = {
	new = function()
		return {
			NextNumber = function()
				if #randomQueue > 0 then
					return table.remove(randomQueue, 1)
				end
				return 0.5
			end,
			NextInteger = function(_, low: number, _high: number)
				return low
			end,
		}
	end,
}

local playerList = {}
local playerAdded, playerRemoving = nil, nil
local fakePlayers = {
	PlayerAdded = {
		Connect = function(_, fn)
			playerAdded = fn
		end,
	},
	PlayerRemoving = {
		Connect = function(_, fn)
			playerRemoving = fn
		end,
	},
}
function fakePlayers:GetPlayers()
	return table.clone(playerList)
end
function fakePlayers:GetPlayerByUserId(userId: number)
	for _, player in playerList do
		if player.UserId == userId then
			return player
		end
	end
	return nil
end

local guidCounter = 0
local fakeHttp = {}
function fakeHttp:GenerateGUID()
	guidCounter += 1
	return "item-" .. guidCounter
end

local fakeWorkspace = {}
function fakeWorkspace:GetServerTimeNow()
	return clock
end

local modules = {
	Config = Config,
	Grid = Grid,
	Loot = Loot,
	Net = {
		setup = function()
			return remotes
		end,
	},
}

local sharedFolder = {}
function sharedFolder:WaitForChild(name: string)
	return { moduleName = name }
end

local fakeReplicatedStorage = {}
function fakeReplicatedStorage:WaitForChild(_name: string)
	return sharedFolder
end

local services = {
	Players = fakePlayers,
	ReplicatedStorage = fakeReplicatedStorage,
	HttpService = fakeHttp,
	Workspace = fakeWorkspace,
}

local fakeGame = {}
function fakeGame:GetService(name: string)
	local service = services[name]
	if not service then
		error("в тесте нет заглушки для сервиса " .. name)
	end
	return service
end

local function makePlayer(userId: number, name: string)
	local root = { Position = { X = 0, Y = 3, Z = -128 } } -- на причале
	function root:IsA(_className: string)
		return true
	end
	local humanoid = { Health = 100 }
	local character = {}
	function character:FindFirstChildOfClass(_className: string)
		return humanoid
	end
	function character:FindFirstChild(_name: string)
		return root
	end
	local player = { UserId = userId, DisplayName = name, Character = character, root = root, humanoid = humanoid }
	table.insert(playerList, player)
	if playerAdded then
		playerAdded(player)
	end
	return player
end

local function removePlayer(player)
	if playerRemoving then
		playerRemoving(player)
	end
	local index = table.find(playerList, player)
	if index then
		table.remove(playerList, index)
	end
end

local function moveTo(player, x: number, z: number)
	player.root.Position = { X = x, Y = 3, Z = z }
end

---------------------------------------------------------------------------
-- Загрузка настоящего серверного модуля в поддельное окружение
---------------------------------------------------------------------------

local source = fs.readFile("src/server/GameServer.luau")
local chunk = luau.load(source, {
	debugName = "GameServer",
	environment = {
		game = fakeGame,
		task = fakeTask,
		Random = fakeRandom,
		require = function(target)
			return modules[target.moduleName]
		end,
	},
})
local GameServer = chunk()
GameServer.start()

-- Удар лопатой с паузой, чтобы сервер не счёл его слишком частым.
local function swing(player)
	advance(Config.SWING_COOLDOWN)
	send("Dig", player)
end

local function swings(player, count: number)
	for _ = 1, count do
		swing(player)
	end
end

---------------------------------------------------------------------------
-- Сценарии
---------------------------------------------------------------------------

-- 1. Вход игрока.
local alice = makePlayer(1, "Alice")
send("Ready", alice)
check("после входа пришло состояние", #sent("State", alice) == 1)
check(
	"старт: 0 монет, лопата 1, пустой трюм",
	lastState(alice).coins == 0 and lastState(alice).shovel == 1 and #lastState(alice).hold == 0
)
send("Ready", alice)
check("повторный Ready игнорируется", #sent("State", alice) == 1)

-- 2. Копать можно только на пляже.
local mark = #log
send("Dig", alice)
check(
	"на причале копать нельзя",
	#sent("HoleUpdate", nil, mark) == 0 and #sent("Toast", alice, mark) == 1
)

-- 3. Первая яма: три удара, сундук гарантирован.
moveTo(alice, 10, 10)
mark = #log
randomQueue = { 0.99, 0, 0 } -- бросок на сундук неудачный, но первая яма гарантирована; редкость обычная; первый сундук
swings(alice, 2)
check(
	"после двух ударов яма ещё копается",
	#sent("ChestFound", alice, mark) == 0 and #sent("HoleUpdate", nil, mark) == 2
)
swing(alice)
local found = sent("ChestFound", alice, mark)
check("третий удар даёт сундук", #found == 1 and found[1].args[1] == "RustyTin")
check("сундук в трюме", #lastState(alice).hold == 1 and lastState(alice).hold[1].chestId == "RustyTin")
check("вспышку редкости видят все", #sent("RarityFlash", "all", mark) == 1)
local holeEvents = sent("HoleUpdate", "all", mark)
check("яма стала открытой", holeEvents[#holeEvents].args[3] == "open")

-- 4. Открытую яму копать повторно нельзя.
mark = #log
swings(alice, 3)
check(
	"открытая яма ничего не даёт",
	#sent("ChestFound", alice, mark) == 0 and #sent("Hit", nil, mark) == 0
)

-- 5. Слишком частые удары отбрасываются.
moveTo(alice, 50, 50)
mark = #log
advance(1)
send("Dig", alice)
send("Dig", alice)
send("Dig", alice)
check("три запроса подряд = один удар", #sent("Hit", nil, mark) == 1)

-- 6. Вторая яма без гарантии и с неудачным броском: только монеты.
randomQueue = { 0.99 }
swings(alice, 2)
check(
	"пустая яма даёт монеты",
	lastState(alice).coins == Config.COIN_PILE_MIN and #lastState(alice).hold == 1
)

-- 7. Некорректные аргументы не ломают сервер.
local okBad = pcall(function()
	send("Bury", alice, 12345)
	send("Bury", alice, nil)
	send("Bury", alice, string.rep("x", 5000))
	send("Bury", alice, {})
	send("Sell", alice, 0 / 0)
	send("Bury", alice, "no-such-item")
end)
check(
	"мусор в запросах игнорируется без ошибок",
	okBad and #lastState(alice).hold == 1
)

-- 8. Закапывание: 2 секунды, потом тайник и доход.
moveTo(alice, 30, 30)
local itemId = lastState(alice).hold[1].id
mark = #log
send("Bury", alice, itemId)
check("закапывание видят все", #sent("BuryStart", "all", mark) == 1)
check("до конца закапывания тайника нет", #lastState(alice).stashes == 0)
send("Dig", alice)
check("во время закапывания копать нельзя", #sent("Hit", nil, mark) == 0)
advance(Config.BURY_TIME)
check("тайник создан", #lastState(alice).stashes == 1 and #lastState(alice).hold == 0)
local stashCx, stashCz = Grid.worldToCell(30, 30, Config.CELL_SIZE)
check(
	"координаты тайника верные",
	lastState(alice).stashes[1].cx == stashCx and lastState(alice).stashes[1].cz == stashCz
)
local mounds = sent("HoleUpdate", "all", mark)
check("над тайником холмик", mounds[#mounds].args[3] == "mound")

local coinsBefore = lastState(alice).coins
mark = #log
advance(5)
local coinEvents = sent("Coins", alice, mark)
check("доход идёт каждую секунду", #coinEvents == 5)
check("за 5 секунд не меньше 5 монет", coinEvents[#coinEvents].args[1] >= coinsBefore + 5)

-- 9. Уход с места во время закапывания отменяет его.
moveTo(alice, 60, 60)
randomQueue = { 0, 0, 0 } -- сундук, обычный, RustyTin
swings(alice, 3)
local secondItem = lastState(alice).hold[1].id
send("Bury", alice, secondItem)
moveTo(alice, 90, 90)
advance(Config.BURY_TIME)
check(
	"ушёл — сундук остался в трюме",
	#lastState(alice).stashes == 1 and #lastState(alice).hold == 1
)

-- 10. Тайные сведения не утекают: в рассылках всем нет ничего про владельца тайника.
local leaked = false
for _, entry in log do
	if entry.to == "all" and entry.name == "HoleUpdate" then
		for _, arg in entry.args do
			if typeof(arg) == "table" then
				leaked = true
			end
		end
	end
end
check("в HoleUpdate только координаты, состояние и времена", not leaked)

-- 11. Второй игрок копает рядом: владельцу тревога, но не чаще лимита.
local bob = makePlayer(2, "Bob")
send("Ready", bob)
moveTo(bob, 36, 30) -- в 6 стадах от тайника Alice
mark = #log
randomQueue = { 0.99 }
swing(bob)
check("тревога владельцу", #sent("Alarm", alice, mark) == 1)
check("тревогу получает только владелец", #sent("Alarm", bob, mark) == 0)
swing(bob)
check("повторной тревоги сразу нет", #sent("Alarm", alice, mark) == 1)

-- 12. Кража: тайник вдвое прочнее ямы.
moveTo(bob, 30, 30)
mark = #log
local hitsNeeded = Config.HOLE_HP * Config.STASH_HP_MULT
swings(bob, hitsNeeded - 1)
check("до последнего удара сундук у владельца", #lastState(alice).stashes == 1)
swing(bob)
check("сундук у вора", #lastState(bob).hold == 1 and lastState(bob).hold[1].id == itemId)
check("у владельца тайника больше нет", #lastState(alice).stashes == 0)
local stolen = sent("ChestFound", bob, mark)
check("вору сообщили о краже", #stolen == 1 and stolen[1].args[2] == true)
check("о краже объявлено всем", #sent("Toast", "all", mark) == 1)

mark = #log
advance(3)
check("после кражи доход владельцу не идёт", #sent("Coins", alice, mark) == 0)

-- 13. Предмет не раздвоился: один и тот же id есть только у одного игрока.
local copies = 0
for _, player in { alice, bob } do
	for _, item in lastState(player).hold do
		if item.id == itemId then
			copies += 1
		end
	end
end
check("нет дубликата украденного сундука", copies == 1)

-- 14. Продажа: только на причале.
mark = #log
send("Sell", bob, itemId)
check("вне причала продать нельзя", #lastState(bob).hold == 1)
moveTo(bob, 0, -128)
local bobCoins = lastState(bob).coins
send("Sell", bob, itemId)
check(
	"продажа даёт доход за 30 секунд",
	lastState(bob).coins == bobCoins + Loot.sellPrice(1, Config.SELL_SECONDS)
)
check("проданный сундук исчез из трюма", #lastState(bob).hold == 0)
send("Sell", bob, itemId)
check(
	"второй раз тот же сундук не продать",
	lastState(bob).coins == bobCoins + Loot.sellPrice(1, Config.SELL_SECONDS)
)

-- 15. Лавка: не хватает монет — отказ; хватает — покупка.
send("BuyShovel", bob)
check("без монет лопату не купить", lastState(bob).shovel == 1)
moveTo(bob, -40, -40)
randomQueue = { 0, 0.999, 0 } -- сундук, легендарный, Goldfang Chest
swings(bob, 3)
check("выпал легендарный сундук", lastState(bob).hold[1].chestId == "GoldfangChest")
moveTo(bob, 0, -128)
send("Sell", bob, lastState(bob).hold[1].id)
local rich = lastState(bob).coins
send("BuyShovel", bob)
check(
	"лопата куплена, монеты списаны",
	lastState(bob).shovel == 2 and lastState(bob).coins == rich - Config.SHOVELS[2].price
)

-- 16. Железная лопата копает вдвое быстрее: 2 удара на яму.
moveTo(bob, -60, -60)
mark = #log
randomQueue = { 0.99 }
swing(bob)
local afterOne = sent("HoleUpdate", "all", mark)
check("после одного удара яма не готова", afterOne[#afterOne].args[3] == "digging")
randomQueue = { 0.99 }
swing(bob)
local afterTwo = sent("HoleUpdate", "all", mark)
check("после двух ударов яма готова", afterTwo[#afterTwo].args[3] == "open")

-- 17. Полный трюм: сундук не выдаётся, предметы не теряются.
moveTo(alice, -80, 80)
for i = 1, Config.HOLD_SIZE + 2 do
	moveTo(alice, -80 + i * Config.CELL_SIZE, 80)
	randomQueue = { 0, 0, 0 }
	swings(alice, 3)
end
check("в трюме не больше лимита", #lastState(alice).hold == Config.HOLD_SIZE)

-- 18. Лимит тайников.
for i = 1, Config.STASH_SLOTS + 1 do
	moveTo(alice, 80, -80 + i * Config.CELL_SIZE * 2)
	send("Bury", alice, lastState(alice).hold[1].id)
	advance(Config.BURY_TIME + 0.1)
end
check("тайников не больше лимита", #lastState(alice).stashes == Config.STASH_SLOTS)

-- 19. Закопать поверх чужого тайника нельзя.
local aliceStash = lastState(alice).stashes[1]
local stashX, stashZ = Grid.cellCenter(aliceStash.cx, aliceStash.cz, Config.CELL_SIZE)
moveTo(bob, -20, -20)
randomQueue = { 0, 0, 0 }
swings(bob, 2)
local bobItem = lastState(bob).hold[1].id
moveTo(bob, stashX, stashZ)
advance(Config.ALARM_COOLDOWN + 1)
mark = #log
send("Bury", bob, bobItem)
advance(Config.BURY_TIME + 0.1)
check(
	"поверх чужого тайника не закопать",
	#lastState(bob).stashes == 0 and #lastState(bob).hold == 1
)
check("владелец получил тревогу", #sent("Alarm", alice, mark) == 1)

-- 20. Владелец выкапывает свой тайник сам.
moveTo(alice, stashX, stashZ)
local holdBefore = #lastState(alice).hold
swings(alice, Config.HOLE_HP * Config.STASH_HP_MULT)
check(
	"свой тайник возвращается в трюм",
	#lastState(alice).stashes == Config.STASH_SLOTS - 1 and #lastState(alice).hold == holdBefore + 1
)

-- 21. Выход владельца убирает его тайники с острова.
local remaining = lastState(alice).stashes[1]
local remX, remZ = Grid.cellCenter(remaining.cx, remaining.cz, Config.CELL_SIZE)
removePlayer(alice)
mark = #log
advance(3)
check("после выхода доход не начисляется", #sent("Coins", nil, mark) == 0)
moveTo(bob, remX, remZ)
mark = #log
randomQueue = {}
swings(bob, 6)
check(
	"на месте бывшего тайника чужого сундука нет",
	#sent("ChestFound", bob, mark) == 0
)

-- 22. Старение ямы: открытая -> холмик -> чистый песок.
moveTo(bob, 0, 96)
randomQueue = { 0.99 }
swings(bob, 2)
advance(Config.HOLE_OPEN_TIME + 2)
mark = #log
swings(bob, 2)
check(
	"холмик без клада: удары есть, добычи нет",
	#sent("Hit", "all", mark) == 2 and #sent("ChestFound", bob, mark) == 0
)
advance(Config.HOLE_OPEN_TIME + Config.MOUND_TIME + 5)
mark = #log
randomQueue = { 0, 0, 0 }
swings(bob, 2)
check(
	"после исчезновения холмика снова можно найти сундук",
	#sent("ChestFound", bob, mark) == 1
)

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("server simulation failed")
end
