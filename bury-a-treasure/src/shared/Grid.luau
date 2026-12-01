--!strict
-- Логическая сетка копания. Чистые функции без Roblox API.

export type Rect = { minX: number, maxX: number, minZ: number, maxZ: number }

local Grid = {}

-- Число конечное (не NaN и не бесконечность)?
function Grid.isFinite(n: number): boolean
	return n == n and n ~= math.huge and n ~= -math.huge
end

-- Мировые координаты -> номер клетки.
function Grid.worldToCell(x: number, z: number, cellSize: number): (number, number)
	return math.floor(x / cellSize), math.floor(z / cellSize)
end

-- Центр клетки в мировых координатах.
function Grid.cellCenter(cx: number, cz: number, cellSize: number): (number, number)
	return (cx + 0.5) * cellSize, (cz + 0.5) * cellSize
end

-- Ключ клетки для таблиц.
function Grid.key(cx: number, cz: number): string
	return cx .. ":" .. cz
end

-- Точка внутри прямоугольника? Правая и дальняя границы не входят,
-- чтобы клетки на краю не вылезали за остров.
function Grid.inRect(x: number, z: number, rect: Rect): boolean
	return x >= rect.minX and x < rect.maxX and z >= rect.minZ and z < rect.maxZ
end

-- Расстояние по горизонтали между двумя точками.
function Grid.distance(x1: number, z1: number, x2: number, z2: number): number
	local dx, dz = x1 - x2, z1 - z2
	return math.sqrt(dx * dx + dz * dz)
end

return Grid
