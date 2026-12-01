-- Сохранение данных игрока через ProfileStore (src/server/Packages/ProfileStore.luau,
-- лицензия Apache 2.0, см. licenses/). ProfileStore держит блокировку сессии:
-- данные одного игрока открыты только на одном сервере, поэтому предметы нельзя
-- раздвоить переходом между серверами.
--
-- В Studio без включённого доступа к API (Game Settings → Security → Enable Studio
-- Access to API Services) ProfileStore сам работает "вхолостую": игра идёт,
-- но ничего не сохраняется — в окне Output будет об этом строка.

local Players = game:GetService("Players")

local ProfileStore = require(script.Parent:WaitForChild("Packages"):WaitForChild("ProfileStore"))
local Logic = require(script.Parent:WaitForChild("Logic"))

local DataService = {}

-- Смена имени хранилища обнуляет все сохранения: меняйте только осознанно.
local STORE_NAME = "PlayerData_v1"

local store = ProfileStore.New(STORE_NAME, Logic.newData())
local profiles: { [Player]: any } = {}
local releasing: { [Player]: boolean } = {}

-- Ждёт загрузки и возвращает таблицу данных (её можно менять — она сохранится)
-- или nil, если загрузить не удалось (игрок уже выкинут с сообщением).
function DataService.load(player: Player)
	local profile = store:StartSessionAsync("Player_" .. player.UserId, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if profile == nil then
		if player.Parent == Players then
			player:Kick("Could not load your data. Please rejoin in a minute.")
		end
		return nil
	end

	profile:AddUserId(player.UserId) -- для запросов на удаление данных
	profile:Reconcile() -- добавить поля, появившиеся в новых версиях игры

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		if not releasing[player] and player.Parent == Players then
			player:Kick("Your data was opened on another server. Please rejoin.")
		end
		releasing[player] = nil
	end)

	if player.Parent ~= Players then
		releasing[player] = true
		profile:EndSession()
		return nil
	end
	profiles[player] = profile
	return profile.Data
end

-- Сохранить и освободить данные (при выходе игрока).
function DataService.release(player: Player)
	local profile = profiles[player]
	if profile then
		releasing[player] = true
		profiles[player] = nil
		profile:EndSession()
	end
end

return DataService
