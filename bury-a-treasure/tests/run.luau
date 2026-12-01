-- Тесты правил игры. Запуск из папки bury-a-treasure:  lune run tests/run
-- Проверяются только чистые модули (сетка, добыча, баланс), которым не нужен Roblox.

local Config = require("../src/shared/Config")
local Grid = require("../src/shared/Grid")
local Loot = require("../src/shared/Loot")
local Tide = require("../src/shared/Tide")

local passed, failed = 0, 0

local function check(name: string, condition: boolean)
	if condition then
		passed += 1
	else
		failed += 1
		print("FAIL: " .. name)
	end
end

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-9
end

-- Сетка -------------------------------------------------------------------

do
	local cx, cz = Grid.worldToCell(0, 0, 4)
	check("клетка в нуле", cx == 0 and cz == 0)

	cx, cz = Grid.worldToCell(3.99, 4, 4)
	check("граница клетки", cx == 0 and cz == 1)

	cx, cz = Grid.worldToCell(-0.01, -4, 4)
	check("отрицательные координаты", cx == -1 and cz == -1)

	local x, z = Grid.cellCenter(-1, 2, 4)
	check("центр клетки", x == -2 and z == 10)

	-- Центр клетки всегда попадает обратно в ту же клетку.
	local ok = true
	for i = -30, 30 do
		for j = -30, 30 do
			local centerX, centerZ = Grid.cellCenter(i, j, Config.CELL_SIZE)
			local backX, backZ = Grid.worldToCell(centerX, centerZ, Config.CELL_SIZE)
			if backX ~= i or backZ ~= j then
				ok = false
			end
		end
	end
	check("центр -> клетка -> та же клетка", ok)

	check("ключи разных клеток различаются", Grid.key(1, 12) ~= Grid.key(11, 2))
	check("ключ с минусом", Grid.key(-1, 2) == "-1:2")

	local rect = { minX = -100, maxX = 100, minZ = -100, maxZ = 100 }
	check("внутри зоны", Grid.inRect(0, 0, rect))
	check("левая граница входит", Grid.inRect(-100, -100, rect))
	check("правая граница не входит", not Grid.inRect(100, 0, rect))
	check("снаружи", not Grid.inRect(0, -100.1, rect))

	check("конечное число", Grid.isFinite(12.5))
	check("NaN не конечное", not Grid.isFinite(0 / 0))
	check(
		"бесконечность не конечная",
		not Grid.isFinite(math.huge) and not Grid.isFinite(-math.huge)
	)

	check("расстояние 3-4-5", near(Grid.distance(0, 0, 3, 4), 5))
end

-- Зоны острова ------------------------------------------------------------

do
	local dig, dock = Config.DIG_AREA, Config.DOCK_AREA
	local overlapX = dig.minX < dock.maxX and dock.minX < dig.maxX
	local overlapZ = dig.minZ < dock.maxZ and dock.minZ < dig.maxZ
	check("причал и пляж не пересекаются", not (overlapX and overlapZ))
	check(
		"зона копания кратна клетке",
		dig.minX % Config.CELL_SIZE == 0
			and dig.maxX % Config.CELL_SIZE == 0
			and dig.minZ % Config.CELL_SIZE == 0
			and dig.maxZ % Config.CELL_SIZE == 0
	)
end

-- Таблицы баланса ---------------------------------------------------------

do
	local total = 0
	local rarityIds = {}
	for _, rarity in Config.RARITIES do
		total += rarity.chance
		rarityIds[rarity.id] = true
		check("цвет редкости " .. rarity.id, #rarity.color == 3)
	end
	check("шансы редкостей дают 100", math.abs(total - 100) < 1e-6)

	local chestIds = {}
	local uniqueChests = true
	for _, chest in Config.CHESTS do
		if chestIds[chest.id] then
			uniqueChests = false
		end
		chestIds[chest.id] = true
		check(
			"редкость сундука " .. chest.id .. " существует",
			rarityIds[chest.rarity] == true
		)
		check("доход сундука " .. chest.id .. " положительный", chest.income > 0)
	end
	check("id сундуков уникальны", uniqueChests)

	check("первая лопата бесплатная", Config.SHOVELS[1].price == 0)
	local shovelsGrow = true
	for i = 2, #Config.SHOVELS do
		if
			Config.SHOVELS[i].price <= Config.SHOVELS[i - 1].price
			or Config.SHOVELS[i].mult <= Config.SHOVELS[i - 1].mult
		then
			shovelsGrow = false
		end
	end
	check("лопаты дорожают и усиливаются", shovelsGrow)
end

-- Добыча ------------------------------------------------------------------

do
	check("сундук при удачном броске", Loot.shouldGiveChest(0, 0.34, 0.35, 5))
	check("нет сундука при неудачном броске", not Loot.shouldGiveChest(0, 0.35, 0.35, 5))
	check("гарантия на пятой яме", Loot.shouldGiveChest(4, 0.99, 0.35, 5))
	check("на четвёртой яме гарантии ещё нет", not Loot.shouldGiveChest(3, 0.99, 0.35, 5))

	check("r = 0 -> обычный", Loot.rollRarity(Config.RARITIES, 0).id == "Common")
	check("r = 0.6199 -> обычный", Loot.rollRarity(Config.RARITIES, 0.6199).id == "Common")
	check("r = 0.62 -> необычный", Loot.rollRarity(Config.RARITIES, 0.62).id == "Uncommon")
	check("r = 0.88 -> редкий", Loot.rollRarity(Config.RARITIES, 0.88).id == "Rare")
	check("r = 0.97 -> эпический", Loot.rollRarity(Config.RARITIES, 0.97).id == "Epic")
	check("r = 0.999 -> легендарный", Loot.rollRarity(Config.RARITIES, 0.999).id == "Legendary")
	check("r = 0.9999 -> мифический", Loot.rollRarity(Config.RARITIES, 0.9999).id == "Mythic")
	check("r = 0.99999 -> секретный", Loot.rollRarity(Config.RARITIES, 0.99999).id == "Secret")

	-- Частоты на большом числе бросков близки к таблице.
	local counts = {}
	local n = 200000
	local seed = 12345
	for _ = 1, n do
		seed = (seed * 1103515245 + 12345) % 2147483648
		local id = Loot.rollRarity(Config.RARITIES, seed / 2147483648).id
		counts[id] = (counts[id] or 0) + 1
	end
	check("доля обычных около 62%", math.abs((counts.Common or 0) / n - 0.62) < 0.01)
	check("доля необычных около 26%", math.abs((counts.Uncommon or 0) / n - 0.26) < 0.01)
	check("доля редких около 9%", math.abs((counts.Rare or 0) / n - 0.09) < 0.01)

	check(
		"сундук нужной редкости",
		Loot.pickChest(Config.CHESTS, Config.RARITIES, "Rare", 0).rarity == "Rare"
	)
	check(
		"первый из трёх обычных",
		Loot.pickChest(Config.CHESTS, Config.RARITIES, "Common", 0).id == "RustyTin"
	)
	check(
		"последний из трёх обычных",
		Loot.pickChest(Config.CHESTS, Config.RARITIES, "Common", 0.999).id == "BloopBarrel"
	)
	check(
		"r = 1 не выходит за список",
		Loot.pickChest(Config.CHESTS, Config.RARITIES, "Common", 1).id == "BloopBarrel"
	)
	-- Секретных сундуков в зоне 1 нет: выдаётся ближайшая более низкая редкость.
	check(
		"секретный заменяется мифическим",
		Loot.pickChest(Config.CHESTS, Config.RARITIES, "Secret", 0.5).rarity == "Mythic"
	)

	-- Любая редкость из таблицы даёт какой-то сундук.
	local allResolve = true
	for _, rarity in Config.RARITIES do
		local ok = pcall(Loot.pickChest, Config.CHESTS, Config.RARITIES, rarity.id, 0.5)
		if not ok then
			allResolve = false
		end
	end
	check("каждая редкость даёт сундук", allResolve)
end

-- Доход -------------------------------------------------------------------

do
	check("выдержка в начале x1", near(Loot.agingMultiplier(0, 600, 2), 1))
	check("выдержка в середине x1.5", near(Loot.agingMultiplier(300, 600, 2), 1.5))
	check("выдержка в конце x2", near(Loot.agingMultiplier(600, 600, 2), 2))
	check("выдержка не растёт дальше", near(Loot.agingMultiplier(99999, 600, 2), 2))
	check("отрицательное время не ломает", near(Loot.agingMultiplier(-5, 600, 2), 1))

	local C = Config
	check(
		"доход простого сундука",
		Loot.itemIncome({ Id = "a", Chest = "PearlCase" }, C.CHESTS, C.VARIANTS, C.MUTATIONS) == 100
	)
	check(
		"вариант умножает доход",
		Loot.itemIncome({ Id = "a", Chest = "PearlCase", Var = "Crystal" }, C.CHESTS, C.VARIANTS, C.MUTATIONS) == 150
	)
	check(
		"вариант и мутация перемножаются",
		Loot.itemIncome(
			{ Id = "a", Chest = "PearlCase", Var = "Prismatic", Mut = "Soaked" },
			C.CHESTS,
			C.VARIANTS,
			C.MUTATIONS
		) == 600
	)
	check(
		"неизвестный сундук не приносит дохода",
		Loot.itemIncome({ Id = "a", Chest = "Nope" }, C.CHESTS, C.VARIANTS, C.MUTATIONS) == 0
	)
	check(
		"название с вариантом и мутацией",
		Loot.displayName(
			{ Id = "a", Chest = "RustyTin", Var = "Gilded", Mut = "Soaked" },
			C.CHESTS,
			C.VARIANTS,
			C.MUTATIONS
		) == "Tide-Soaked Gilded Rusty Tin"
	)
	check(
		"перерождения: x1, x1.5, x2",
		Loot.rebirthMultiplier(0, 0.5) == 1
			and Loot.rebirthMultiplier(1, 0.5) == 1.5
			and Loot.rebirthMultiplier(2, 0.5) == 2
	)

	check("цена продажи", Loot.sellPrice(10, Config.SELL_SECONDS) == 300)
	check("урон удара", Loot.digDamage(4, 3) == 12)

	-- Темп из плана: стартовой лопате нужно 3 удара на яму, железной — 2.
	local function hits(shovelIndex: number): number
		return math.ceil(Config.HOLE_HP / Loot.digDamage(Config.SHOVELS[shovelIndex].mult, 1))
	end
	check("стартовая лопата: 3 удара на яму", hits(1) == 3)
	check("железная лопата: 2 удара на яму", hits(2) == 2)
	check("якорная лопата: 1 удар на яму", hits(3) == 1)
end

-- Варианты ---------------------------------------------------------------

do
	check("r = 0: самый редкий вариант", Loot.rollVariant(Config.VARIANTS, 0).id == "Prismatic")
	check("r = 0.003: хрустальный", Loot.rollVariant(Config.VARIANTS, 0.003).id == "Crystal")
	check("r = 0.02: позолоченный", Loot.rollVariant(Config.VARIANTS, 0.02).id == "Gilded")
	check("r = 0.5: без варианта", Loot.rollVariant(Config.VARIANTS, 0.5) == nil)
	local total = 0
	for _, variant in Config.VARIANTS do
		total += variant.chance
	end
	check("варианты выпадают реже чем в 10% находок", total < 0.1)
end

-- Отлив -------------------------------------------------------------------

do
	local C = Config
	local base = C.TIDE_CYCLE * 500
	local calm = Tide.state(base + 1, C)
	check("начало цикла: спокойно", calm.phase == "calm")
	check(
		"спокойная фаза кончается к предупреждению",
		calm.phaseEndsAt == base + C.TIDE_CYCLE - C.TIDE_LOW - C.TIDE_WARNING
	)
	local warning = Tide.state(base + C.TIDE_CYCLE - C.TIDE_LOW - 1, C)
	check("перед отливом предупреждение", warning.phase == "warning")
	local low = Tide.state(base + C.TIDE_CYCLE - 1, C)
	check("в конце цикла отлив", low.phase == "low" and low.phaseEndsAt == base + C.TIDE_CYCLE)
	check("сектор один на весь цикл", calm.sector == low.sector)
	check(
		"следующий цикл — следующий сектор",
		Tide.state(base + C.TIDE_CYCLE + 1, C).sector == (calm.sector % 4) + 1
	)
	check(
		"сектора по четвертям",
		Tide.sectorOf(10, -10) == 1
			and Tide.sectorOf(10, 10) == 2
			and Tide.sectorOf(-10, 10) == 3
			and Tide.sectorOf(-10, -10) == 4
	)
	check("названий секторов четыре", #C.TIDE_SECTOR_NAMES == 4)
	check(
		"цикл длиннее отлива и предупреждения",
		C.TIDE_CYCLE > C.TIDE_LOW + C.TIDE_WARNING
	)
end

-- Прочие таблицы ------------------------------------------------------------

do
	local C = Config
	local ok = true
	for i = 2, #C.REBIRTHS do
		if C.REBIRTHS[i].cost <= C.REBIRTHS[i - 1].cost then
			ok = false
		end
	end
	check("перерождения дорожают", ok)
	local known = {}
	for _, chest in C.CHESTS do
		known[chest.look.shape] = true
	end
	for shape in known do
		check(
			"форма сундука известна: " .. shape,
			shape == "box" or shape == "barrel" or shape == "ball" or shape == "shell" or shape == "bottle"
		)
	end
	check("причал вне пляжа и на острове", C.DOCK_AREA.maxZ < C.DIG_AREA.minZ)
	check(
		"углы пляжа на острове",
		math.sqrt(C.DIG_AREA.maxX ^ 2 + C.DIG_AREA.maxZ ^ 2) < C.ISLAND_RADIUS
	)
	check(
		"точка появления на причале",
		Grid.inRect(C.SPAWN_POSITION.x, C.SPAWN_POSITION.z, C.DOCK_AREA)
	)
	check("лавка на причале", Grid.inRect(C.SHOP_POSITION.x, C.SHOP_POSITION.z, C.DOCK_AREA))
	for name, id in C.SOUNDS do
		check("звук " .. name .. " задан", type(id) == "string" and #id > 0)
	end
end

print(string.format("%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
