--!strict
-- Все числа баланса и описания контента в одном месте. Это стартовые значения из
-- плана (reports/Закопай клад план разработки Roblox.md); их нужно настраивать
-- по плейтестам. В файле только данные, без обращений к Roblox API, чтобы его
-- можно было читать из тестов вне Studio.

export type Rect = { minX: number, maxX: number, minZ: number, maxZ: number }
export type RGB = { number }
export type Rarity = { id: string, name: string, color: RGB, chance: number, reveal: number }
export type ChestLook = {
	shape: string, -- box | barrel | ball | shell | bottle
	body: RGB,
	trim: RGB,
	accent: RGB,
	material: string, -- имя Enum.Material
	extras: { string },
}
export type Chest = { id: string, name: string, rarity: string, income: number, look: ChestLook }
export type Variant = { id: string, name: string, mult: number, chance: number }
export type Mutation = { id: string, name: string, mult: number }
export type Shovel = { id: string, name: string, price: number, mult: number, blade: RGB, material: string }
export type Rebirth = { cost: number }

local Config = {}

---------------------------------------------------------------------------
-- Остров
---------------------------------------------------------------------------

Config.CELL_SIZE = 4 -- клетка сетки копания совпадает с вокселем ландшафта
Config.GROUND_Y = 0 -- высота поверхности песка
Config.ISLAND_RADIUS = 150

-- Где можно копать и закапывать.
Config.DIG_AREA = { minX = -100, maxX = 100, minZ = -100, maxZ = 100 } :: Rect
-- Причал: появление, лавка, продажа. Здесь не копают.
Config.DOCK_AREA = { minX = -16, maxX = 16, minZ = -184, maxZ = -116 } :: Rect
Config.SPAWN_POSITION = { x = 0, z = -128 }
Config.SHOP_POSITION = { x = -9, z = -140 }

---------------------------------------------------------------------------
-- Копание
---------------------------------------------------------------------------

Config.SWING_COOLDOWN = 0.35 -- секунд между ударами
Config.HOLE_HP = 3 -- прочность ямы: стартовой лопатой 3 удара
Config.STASH_HP_MULT = 2 -- чужой тайник вдвое прочнее
Config.DIGGING_RESET_TIME = 20 -- брошенная недокопанная яма зарастает
Config.HOLE_OPEN_TIME = 90 -- сколько яма стоит открытой
Config.MOUND_TIME = 240 -- сколько потом держится холмик

Config.CHEST_CHANCE = 0.35 -- шанс сундука в готовой яме
Config.PITY_HOLES = 5 -- не реже каждой пятой ямы сундук гарантирован
Config.COIN_PILE_MIN = 8
Config.COIN_PILE_MAX = 25

---------------------------------------------------------------------------
-- Трюм, тайники, доход
---------------------------------------------------------------------------

Config.HOLD_SIZE = 10
Config.STASH_SLOTS = 3
Config.BURY_TIME = 1.5 -- закапывание видят все рядом
Config.BURY_MAX_DRIFT = 8 -- насколько можно сдвинуться во время закапывания
Config.SELL_SECONDS = 30 -- цена продажи = доход сундука за столько секунд

-- Выдержка: доход растёт от x1 до x2 за 10 минут в земле.
Config.AGING_FULL_TIME = 600
Config.AGING_MAX_MULT = 2

-- Офлайн: 20% дохода закопанных сундуков, не больше 2 часов.
Config.OFFLINE_SHARE = 0.2
Config.OFFLINE_MAX_SECONDS = 7200

---------------------------------------------------------------------------
-- Кража и защита
---------------------------------------------------------------------------

Config.ALARM_RADIUS = 14
Config.ALARM_COOLDOWN = 20
Config.CHASE_TIME = 15 -- после выкапывания вор 15 секунд несёт сундук
Config.THIEF_SPEED_MULT = 0.7
Config.TACKLE_RANGE = 10 -- владелец бьёт вора лопатой с такого расстояния
Config.STUN_TIME = 2
Config.LEAVE_GRACE = 25 -- вышел, пока по тайнику били, — сундук достаётся копавшему
Config.NEWBIE_STASHES = 3 -- первые три тайника нового игрока защищены
Config.NEWBIE_PROTECT_TIME = 180
Config.THEFT_LIMIT = 2 -- не больше двух краж у одного игрока
Config.THEFT_WINDOW = 600 -- за 10 минут

---------------------------------------------------------------------------
-- Детектор, ловушки, приманки
---------------------------------------------------------------------------

Config.DETECT_RANGE = 16
Config.DETECT_HOT = 8
Config.DETECT_HERE = 4.5
Config.DETECT_MAX_CHARGES = 3
Config.DETECT_REFILL = 45 -- секунд на один заряд
Config.DETECT_COOLDOWN = 1

Config.TRAP_PRICE = 750
Config.TRAP_MAX = 5
Config.DECOY_PRICE = 250
Config.DECOY_MAX = 5
Config.DECOYS_PLACED_MAX = 2

---------------------------------------------------------------------------
-- Отлив: каждые 6 минут обнажается одна четверть пляжа
---------------------------------------------------------------------------

Config.TIDE_CYCLE = 360
Config.TIDE_WARNING = 30
Config.TIDE_LOW = 90
Config.TIDE_SECTOR_NAMES = { "North-East", "South-East", "South-West", "North-West" }

---------------------------------------------------------------------------
-- Перерождения
---------------------------------------------------------------------------

Config.REBIRTHS = {
	{ cost = 25000 },
	{ cost = 100000 },
	{ cost = 500000 },
	{ cost = 2500000 },
	{ cost = 25000000 },
} :: { Rebirth }
Config.REBIRTH_BONUS = 0.5 -- +50% к доходу за каждое перерождение
Config.REBIRTH_SLOT_AT = { 2, 4 } -- на этих перерождениях +1 место под тайник

---------------------------------------------------------------------------
-- Редкости, варианты, мутации
---------------------------------------------------------------------------

-- Шансы условные ("если в яме сундук") и в сумме дают 100.
-- reveal — длительность показа находки в секундах.
Config.RARITIES = {
	{ id = "Common", name = "Common", color = { 184, 190, 199 }, chance = 62, reveal = 1.2 },
	{ id = "Uncommon", name = "Uncommon", color = { 76, 194, 90 }, chance = 26, reveal = 1.4 },
	{ id = "Rare", name = "Rare", color = { 61, 139, 255 }, chance = 9, reveal = 1.8 },
	{ id = "Epic", name = "Epic", color = { 164, 92, 255 }, chance = 2.5, reveal = 2.4 },
	{ id = "Legendary", name = "Legendary", color = { 255, 179, 33 }, chance = 0.45, reveal = 3.2 },
	{ id = "Mythic", name = "Mythic", color = { 255, 61, 110 }, chance = 0.045, reveal = 4 },
	{ id = "Secret", name = "Secret", color = { 80, 230, 210 }, chance = 0.005, reveal = 5 },
} :: { Rarity }

-- Вариант выпадает при находке независимо от редкости: смена материала
-- на той же модели и отдельная ячейка в коллекции.
Config.VARIANTS = {
	{ id = "Gilded", name = "Gilded", mult = 1.25, chance = 0.04 },
	{ id = "Crystal", name = "Crystal", mult = 1.5, chance = 0.015 },
	{ id = "Prismatic", name = "Prismatic", mult = 4, chance = 0.0025 },
} :: { Variant }

-- Мутация "Просоленный" достаётся сундуку, который пережил отлив в открытой четверти.
Config.MUTATIONS = {
	{ id = "Soaked", name = "Tide-Soaked", mult = 1.5 },
} :: { Mutation }

---------------------------------------------------------------------------
-- Сундуки зоны 1 "Ракушечный пляж"
---------------------------------------------------------------------------

-- Секретного сундука в зоне 1 пока нет: при выпадении секретной редкости
-- выдаётся лучший из доступных (см. Loot.pickChest).
Config.CHESTS = {
	{
		id = "RustyTin",
		name = "Rusty Tin",
		rarity = "Common",
		income = 1,
		look = {
			shape = "box",
			body = { 150, 92, 62 },
			trim = { 98, 64, 46 },
			accent = { 230, 230, 220 },
			material = "CorrodedMetal",
			extras = { "sleepy_eyes" },
		},
	},
	{
		id = "SandcastleBox",
		name = "Sandcastle Box",
		rarity = "Common",
		income = 2,
		look = {
			shape = "box",
			body = { 228, 204, 146 },
			trim = { 200, 172, 112 },
			accent = { 230, 70, 60 },
			material = "Sand",
			extras = { "towers", "flag" },
		},
	},
	{
		id = "BloopBarrel",
		name = "Bloop Barrel",
		rarity = "Common",
		income = 3,
		look = {
			shape = "barrel",
			body = { 140, 96, 56 },
			trim = { 86, 88, 96 },
			accent = { 120, 190, 230 },
			material = "Wood",
			extras = { "cork_nose", "drips" },
		},
	},
	{
		id = "ClamBank",
		name = "Clam Bank",
		rarity = "Uncommon",
		income = 6,
		look = {
			shape = "shell",
			body = { 244, 214, 224 },
			trim = { 214, 160, 180 },
			accent = { 250, 248, 240 },
			material = "SmoothPlastic",
			extras = { "pearl_tongue" },
		},
	},
	{
		id = "BottlePost",
		name = "Bottle Post",
		rarity = "Uncommon",
		income = 8,
		look = {
			shape = "bottle",
			body = { 110, 196, 150 },
			trim = { 150, 110, 70 },
			accent = { 255, 205, 70 },
			material = "Glass",
			extras = { "coins_inside" },
		},
	},
	{
		id = "CrabbyCrate",
		name = "Crabby Crate",
		rarity = "Uncommon",
		income = 10,
		look = {
			shape = "box",
			body = { 176, 124, 72 },
			trim = { 120, 80, 44 },
			accent = { 226, 70, 50 },
			material = "WoodPlanks",
			extras = { "legs", "claws" },
		},
	},
	{
		id = "AnchorLockbox",
		name = "Anchor Lockbox",
		rarity = "Rare",
		income = 25,
		look = {
			shape = "box",
			body = { 58, 82, 118 },
			trim = { 160, 166, 176 },
			accent = { 120, 126, 136 },
			material = "Metal",
			extras = { "anchor" },
		},
	},
	{
		id = "UrchinVault",
		name = "Urchin Vault",
		rarity = "Rare",
		income = 35,
		look = {
			shape = "ball",
			body = { 92, 44, 116 },
			trim = { 200, 170, 90 },
			accent = { 150, 90, 180 },
			material = "SmoothPlastic",
			extras = { "spikes", "wheel" },
		},
	},
	{
		id = "PearlCase",
		name = "Pearl Case",
		rarity = "Epic",
		income = 100,
		look = {
			shape = "shell",
			body = { 236, 230, 250 },
			trim = { 190, 180, 230 },
			accent = { 255, 255, 255 },
			material = "SmoothPlastic",
			extras = { "big_pearl" },
		},
	},
	{
		id = "ParrotCoffer",
		name = "Parrot Coffer",
		rarity = "Epic",
		income = 140,
		look = {
			shape = "box",
			body = { 40, 172, 92 },
			trim = { 250, 200, 40 },
			accent = { 230, 60, 50 },
			material = "SmoothPlastic",
			extras = { "beak", "feathers" },
		},
	},
	{
		id = "GoldfangChest",
		name = "Goldfang Chest",
		rarity = "Legendary",
		income = 500,
		look = {
			shape = "box",
			body = { 120, 40, 30 },
			trim = { 255, 196, 50 },
			accent = { 255, 230, 120 },
			material = "Wood",
			extras = { "teeth", "coin_tongue" },
		},
	},
	{
		id = "SurfKingHoard",
		name = "Surf King Hoard",
		rarity = "Mythic",
		income = 3000,
		look = {
			shape = "box",
			body = { 30, 160, 190 },
			trim = { 255, 120, 150 },
			accent = { 255, 210, 80 },
			material = "SmoothPlastic",
			extras = { "crown", "wave_base" },
		},
	},
} :: { Chest }

---------------------------------------------------------------------------
-- Лопаты: влияют только на скорость копания, не на удачу
---------------------------------------------------------------------------

Config.SHOVELS = {
	{
		id = "DriftwoodScoop",
		name = "Driftwood Scoop",
		price = 0,
		mult = 1,
		blade = { 196, 178, 150 },
		material = "Wood",
	},
	{ id = "IronSpade", name = "Iron Spade", price = 100, mult = 2, blade = { 150, 150, 158 }, material = "Metal" },
	{
		id = "AnchorShovel",
		name = "Anchor Shovel",
		price = 500,
		mult = 4,
		blade = { 70, 86, 110 },
		material = "Metal",
	},
	{ id = "OarBlade", name = "Oar Blade", price = 2500, mult = 8, blade = { 170, 120, 70 }, material = "Wood" },
	{
		id = "CrabClawDigger",
		name = "Crab Claw Digger",
		price = 12000,
		mult = 16,
		blade = { 220, 70, 50 },
		material = "SmoothPlastic",
	},
	{
		id = "BoardingSpade",
		name = "Boarding Spade",
		price = 120000,
		mult = 40,
		blade = { 90, 90, 96 },
		material = "DiamondPlate",
	},
	{
		id = "CoralCarver",
		name = "Coral Carver",
		price = 500000,
		mult = 90,
		blade = { 255, 120, 150 },
		material = "Neon",
	},
	{
		id = "SawfishShovel",
		name = "Sawfish Shovel",
		price = 2000000,
		mult = 200,
		blade = { 120, 200, 220 },
		material = "Glass",
	},
} :: { Shovel }

---------------------------------------------------------------------------
-- Звуки
---------------------------------------------------------------------------

-- Временно взяты звуки, встроенные в клиент Roblox (их всего 11). Замените на
-- нормальные из бесплатной библиотеки Creator Store: вставьте вместо строки
-- "rbxassetid://<номер>".
Config.SOUNDS = {
	dig = "rbxasset://sounds/action_jump_land.mp3",
	tick = "rbxasset://sounds/volume_slider.ogg",
	bury = "rbxasset://sounds/action_footsteps_plastic.mp3",
	whoosh = "rbxasset://sounds/action_get_up.mp3",
	explosion = "rbxasset://sounds/impact_explosion_03.mp3",
	splash = "rbxasset://sounds/impact_water.mp3",
	oof = "rbxasset://sounds/oof.ogg",
	ouch = "rbxasset://sounds/ouch.ogg",
}

return Config
