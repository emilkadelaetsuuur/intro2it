-- Все сетевые события игры в одном списке.
-- Сервер вызывает Net.setup() один раз при старте, клиент — Net.get().

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = {}

local FOLDER_NAME = "Remotes"

-- Клиент -> сервер. Позицию игрока клиент не передаёт: её берёт сервер.
Net.CLIENT_TO_SERVER = {
	"Ready", -- клиент загрузился
	"Dig", -- удар лопатой там, где стою
	"Bury", -- (itemId, withTrap) закопать сундук там, где стою
	"Decoy", -- закопать приманку
	"Sell", -- (itemId) продать сундук (только на причале)
	"SellJunk", -- продать все простые обычные и необычные
	"Buy", -- ("shovel" | "trap" | "decoy")
	"Rebirth",
	"UseDetector",
}

-- Сервер -> клиент.
Net.SERVER_TO_CLIENT = {
	"State", -- полный снимок состояния игрока
	"Coins", -- (coins, incomePerSecond)
	"Hole", -- (cx, cz, state, a, b) яма или холмик в клетке
	"Holes", -- (list) все ямы для только что вошедшего
	"Hit", -- (cx, cz, userId) удар лопатой
	"Found", -- (item, isNew, cx, cz) игрок нашёл сундук
	"Reveal", -- (cx, cz, chestId, variantId, userId) кто-то рядом нашёл сундук
	"Pile", -- (amount, cx, cz) кучка монет
	"BuryStart", -- (userId, cx, cz, chestId, variantId, duration)
	"BuryCancel", -- (userId, cx, cz)
	"Toast", -- (text, kind) личное сообщение
	"Feed", -- (text, rarityId) объявление для всех
	"Alarm", -- (cx, cz, label, diggerName) рядом с вашим тайником копают
	"Trap", -- (cx, cz, victimUserId) сработала ловушка
	"ChaseStart", -- (thiefId, ownerId, item, untilT)
	"ChaseEnd", -- (thiefId, ownerId, result, item)
	"Detect", -- (level, charges, nextRefill)
	"Sold", -- (coins, count)
	"Bought", -- (what, label)
	"Reborn", -- (rebirths, multiplier)
	"Offline", -- (coins, seconds)
}

local function allNames(): { string }
	local names = {}
	for _, name in Net.CLIENT_TO_SERVER do
		table.insert(names, name)
	end
	for _, name in Net.SERVER_TO_CLIENT do
		table.insert(names, name)
	end
	return names
end
Net.allNames = allNames

-- Только на сервере: создаёт RemoteEvent-ы.
function Net.setup()
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	for _, name in allNames() do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	folder.Parent = ReplicatedStorage
	return Net.get()
end

-- Возвращает таблицу имя -> RemoteEvent.
function Net.get()
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
	local remotes = {}
	for _, name in allNames() do
		remotes[name] = folder:WaitForChild(name)
	end
	return remotes
end

return Net
