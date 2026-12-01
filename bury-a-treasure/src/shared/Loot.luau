--!strict
-- Правила добычи и дохода. Чистые функции: случайное число всегда передаётся
-- снаружи (r от 0 до 1), поэтому всё это проверяется тестами вне Studio.

export type Rarity = { id: string, name: string, color: { number }, chance: number }
export type Chest = { id: string, name: string, rarity: string, income: number }

local Loot = {}

-- Будет ли в готовой яме сундук. missStreak — сколько пустых ям подряд уже было.
function Loot.shouldGiveChest(missStreak: number, r: number, chance: number, pityHoles: number): boolean
	if missStreak >= pityHoles - 1 then
		return true
	end
	return r < chance
end

-- Выбор редкости по весам. Веса не обязаны давать ровно 100.
function Loot.rollRarity(rarities: { Rarity }, r: number): Rarity
	local total = 0
	for _, rarity in rarities do
		total += rarity.chance
	end
	local target = r * total
	local acc = 0
	for _, rarity in rarities do
		acc += rarity.chance
		if target < acc then
			return rarity
		end
	end
	return rarities[#rarities]
end

-- Случайный сундук нужной редкости. Если сундуков такой редкости нет,
-- берётся ближайшая более низкая редкость, а если и там пусто — более высокая.
function Loot.pickChest(chests: { Chest }, rarities: { Rarity }, rarityId: string, r: number): Chest
	local index = 1
	for i, rarity in rarities do
		if rarity.id == rarityId then
			index = i
			break
		end
	end

	local function ofRarity(id: string): { Chest }
		local list = {}
		for _, chest in chests do
			if chest.rarity == id then
				table.insert(list, chest)
			end
		end
		return list
	end

	local order = {}
	for i = index, 1, -1 do
		table.insert(order, i)
	end
	for i = index + 1, #rarities do
		table.insert(order, i)
	end

	for _, i in order do
		local list = ofRarity(rarities[i].id)
		if #list > 0 then
			local pick = math.floor(r * #list) + 1
			if pick > #list then
				pick = #list
			end
			return list[pick]
		end
	end
	error("Loot.pickChest: список сундуков пуст")
end

-- Множитель выдержки: от 1 до maxMult за fullTime секунд в земле.
function Loot.agingMultiplier(elapsed: number, fullTime: number, maxMult: number): number
	if elapsed <= 0 then
		return 1
	end
	if elapsed >= fullTime then
		return maxMult
	end
	return 1 + (maxMult - 1) * (elapsed / fullTime)
end

-- Доход тайника за одну секунду, целое число монет.
function Loot.incomePerSecond(income: number, agingMult: number): number
	return math.floor(income * agingMult + 0.5)
end

-- Цена продажи сундука скупщику.
function Loot.sellPrice(income: number, seconds: number): number
	return income * seconds
end

-- Урон одного удара лопатой.
function Loot.digDamage(shovelMult: number, digPower: number): number
	return shovelMult * digPower
end

return Loot
