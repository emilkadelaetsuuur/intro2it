--!strict
-- Все числа баланса в одном месте. Это стартовые значения из плана
-- (reports/Закопай клад план разработки Roblox.md), их нужно настраивать по плейтестам.
-- В файле только данные: никаких обращений к Roblox API, чтобы его можно было
-- читать из тестов вне Studio.

export type Rect = { minX: number, maxX: number, minZ: number, maxZ: number }
export type Rarity = { id: string, name: string, color: { number }, chance: number }
export type Chest = { id: string, name: string, rarity: string, income: number }
export type Shovel = { id: string, name: string, price: number, mult: number }

local Config = {}

-- Сетка копания: клетка 4x4 стада.
Config.CELL_SIZE = 4
Config.GROUND_Y = 0

-- Где можно копать и закапывать (пляж) и где причал (лавка, продажа, спавн).
Config.DIG_AREA = { minX = -100, maxX = 100, minZ = -100, maxZ = 100 } :: Rect
Config.DOCK_AREA = { minX = -24, maxX = 24, minZ = -140, maxZ = -104 } :: Rect

-- Копание.
Config.SWING_COOLDOWN = 0.3 -- секунд между ударами лопатой
Config.HOLE_HP = 3 -- прочность ямы в зоне 1
Config.STASH_HP_MULT = 2 -- тайник в два раза прочнее обычной ямы
Config.DIGGING_RESET_TIME = 20 -- недокопанная яма "зарастает"
Config.HOLE_OPEN_TIME = 90 -- сколько яма стоит открытой
Config.MOUND_TIME = 240 -- сколько потом держится холмик

-- Добыча.
Config.CHEST_CHANCE = 0.35 -- шанс сундука в готовой яме
Config.PITY_HOLES = 5 -- не реже каждой пятой ямы сундук гарантирован
Config.COIN_PILE_MIN = 10
Config.COIN_PILE_MAX = 30

-- Инвентарь и тайники.
Config.HOLD_SIZE = 10 -- мест в трюме
Config.STASH_SLOTS = 3 -- стартовых мест под тайники
Config.BURY_TIME = 2 -- секунд на закапывание (его видят все рядом)
Config.SELL_SECONDS = 30 -- цена продажи = доход сундука за столько секунд

-- Выдержка: множитель дохода растёт от 1 до AGING_MAX_MULT за AGING_FULL_TIME секунд.
Config.AGING_FULL_TIME = 600
Config.AGING_MAX_MULT = 2

-- Тревога владельцу, когда рядом с тайником копают.
Config.ALARM_RADIUS = 12
Config.ALARM_COOLDOWN = 25

-- Редкости. Шансы условные ("если в яме сундук") и в сумме дают 100.
Config.RARITIES = {
	{ id = "Common", name = "Common", color = { 184, 190, 199 }, chance = 62 },
	{ id = "Uncommon", name = "Uncommon", color = { 76, 194, 90 }, chance = 26 },
	{ id = "Rare", name = "Rare", color = { 61, 139, 255 }, chance = 9 },
	{ id = "Epic", name = "Epic", color = { 164, 92, 255 }, chance = 2.5 },
	{ id = "Legendary", name = "Legendary", color = { 255, 179, 33 }, chance = 0.45 },
	{ id = "Mythic", name = "Mythic", color = { 255, 61, 110 }, chance = 0.045 },
	{ id = "Secret", name = "Secret", color = { 20, 20, 24 }, chance = 0.005 },
} :: { Rarity }

-- Сундуки зоны 1 "Ракушечный пляж". Секретного в зоне 1 пока нет:
-- при выпадении секретной редкости выдаётся лучший из доступных (см. Loot.pickChest).
Config.CHESTS = {
	{ id = "RustyTin", name = "Rusty Tin", rarity = "Common", income = 1 },
	{ id = "SandcastleBox", name = "Sandcastle Box", rarity = "Common", income = 2 },
	{ id = "BloopBarrel", name = "Bloop Barrel", rarity = "Common", income = 3 },
	{ id = "ClamBank", name = "Clam Bank", rarity = "Uncommon", income = 6 },
	{ id = "BottlePost", name = "Bottle Post", rarity = "Uncommon", income = 8 },
	{ id = "CrabbyCrate", name = "Crabby Crate", rarity = "Uncommon", income = 10 },
	{ id = "AnchorLockbox", name = "Anchor Lockbox", rarity = "Rare", income = 25 },
	{ id = "UrchinVault", name = "Urchin Vault", rarity = "Rare", income = 35 },
	{ id = "PearlCase", name = "Pearl Case", rarity = "Epic", income = 100 },
	{ id = "ParrotCoffer", name = "Parrot Coffer", rarity = "Epic", income = 140 },
	{ id = "GoldfangChest", name = "Goldfang Chest", rarity = "Legendary", income = 500 },
	{ id = "SurfKingHoard", name = "Surf King Hoard", rarity = "Mythic", income = 3000 },
} :: { Chest }

-- Лопаты влияют только на скорость копания, не на удачу.
Config.SHOVELS = {
	{ id = "DriftwoodScoop", name = "Driftwood Scoop", price = 0, mult = 1 },
	{ id = "IronSpade", name = "Iron Spade", price = 100, mult = 2 },
	{ id = "AnchorShovel", name = "Anchor Shovel", price = 500, mult = 4 },
	{ id = "OarBlade", name = "Oar Blade", price = 2500, mult = 8 },
	{ id = "CrabClawDigger", name = "Crab Claw Digger", price = 12000, mult = 16 },
	{ id = "BoardingSpade", name = "Boarding Spade", price = 120000, mult = 40 },
} :: { Shovel }

return Config
