--!strict
-- Правила добычи и дохода. Чистые функции: случайное число всегда передаётся
-- снаружи (r от 0 до 1), поэтому всё это проверяется тестами вне Studio.

export type Rarity = { id: string, name: string, color: { number }, chance: number }
export type Chest = { id: string, name: string, rarity: string, income: number }
export type Variant = { id: string, name: string, mult: number, chance: number }
export type Mutation = { id: string, name: string, mult: number }
export type Item = { Id: string, Chest: string, Var: string?, Mut: string? }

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

	local order = {}
	for i = index, 1, -1 do
		table.insert(order, i)
	end
	for i = index + 1, #rarities do
		table.insert(order, i)
	end

	for _, i in order do
		local list = {}
		for _, chest in chests do
			if chest.rarity == rarities[i].id then
				table.insert(list, chest)
			end
		end
		if #list > 0 then
			local pick = math.min(math.floor(r * #list) + 1, #list)
			return list[pick]
		end
	end
	error("Loot.pickChest: список сундуков пуст")
end

-- Вариант (или nil). Шансы вариантов независимы от редкости и складываются
-- от самого редкого к самому частому, чтобы при r = 0 выпал самый редкий.
function Loot.rollVariant(variants: { Variant }, r: number): Variant?
	local sorted = table.clone(variants)
	table.sort(sorted, function(a, b)
		return a.chance < b.chance
	end)
	local acc = 0
	for _, variant in sorted do
		acc += variant.chance
		if r < acc then
			return variant
		end
	end
	return nil
end

local function findById<T>(list: { T }, id: string?): T?
	if id == nil then
		return nil
	end
	for _, entry in list do
		if (entry :: any).id == id then
			return entry
		end
	end
	return nil
end
Loot.findById = findById

-- Базовый доход предмета в секунду с учётом варианта и мутации (без выдержки).
function Loot.itemIncome(item: Item, chests: { Chest }, variants: { Variant }, mutations: { Mutation }): number
	local chest = findById(chests, item.Chest)
	if not chest then
		return 0
	end
	local income = chest.income
	local variant = findById(variants, item.Var)
	if variant then
		income *= variant.mult
	end
	local mutation = findById(mutations, item.Mut)
	if mutation then
		income *= mutation.mult
	end
	return income
end

-- "Gilded Rusty Tin", "Tide-Soaked Pearl Case" и т. п.
function Loot.displayName(item: Item, chests: { Chest }, variants: { Variant }, mutations: { Mutation }): string
	local chest = findById(chests, item.Chest)
	local name = if chest then chest.name else "Chest"
	local variant = findById(variants, item.Var)
	if variant then
		name = variant.name .. " " .. name
	end
	local mutation = findById(mutations, item.Mut)
	if mutation then
		name = mutation.name .. " " .. name
	end
	return name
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

-- Множитель перерождений.
function Loot.rebirthMultiplier(rebirths: number, bonus: number): number
	return 1 + rebirths * bonus
end

-- Цена продажи сундука скупщику.
function Loot.sellPrice(income: number, seconds: number): number
	return math.floor(income * seconds + 0.5)
end

-- Урон одного удара лопатой.
function Loot.digDamage(shovelMult: number, digPower: number): number
	return shovelMult * digPower
end

return Loot
