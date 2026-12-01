-- Все сетевые события игры в одном списке.
-- Сервер вызывает Net.setup() один раз при старте, клиент — Net.get().

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = {}

local FOLDER_NAME = "Remotes"

-- Клиент -> сервер
local CLIENT_TO_SERVER = {
	"Ready", -- клиент загрузился и просит своё состояние и текущие ямы
	"Dig", -- "копаю там, где стою" (без аргументов: позицию берёт сервер)
	"Bury", -- (itemId) закопать сундук там, где стою
	"Sell", -- (itemId) продать сундук скупщику (только на причале)
	"BuyShovel", -- купить следующую лопату (только на причале)
}

-- Сервер -> клиент
local SERVER_TO_CLIENT = {
	"State", -- полный снимок состояния игрока
	"Coins", -- только число монет (раз в секунду)
	"HoleUpdate", -- (cx, cz, state, a, b) яма/холмик в клетке
	"Hit", -- (cx, cz) удар лопатой: всплеск песка
	"ChestFound", -- (chestId, stolen) игрок получил сундук
	"RarityFlash", -- (cx, cz, rarityId) вспышка цвета редкости, видят все
	"BuryStart", -- (userId, cx, cz, rarityId, duration) кто-то закапывает сундук
	"Toast", -- (text) короткое сообщение
	"Alarm", -- (cx, cz, chestId) рядом с вашим тайником копают
}

local function allNames(): { string }
	local names = {}
	for _, name in CLIENT_TO_SERVER do
		table.insert(names, name)
	end
	for _, name in SERVER_TO_CLIENT do
		table.insert(names, name)
	end
	return names
end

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
