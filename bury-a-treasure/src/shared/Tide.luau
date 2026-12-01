--!strict
-- Отлив по общим часам: фаза и четверть пляжа зависят только от времени,
-- поэтому сервер и клиенты (и все серверы игры) видят одно и то же расписание.
-- Чистые функции без Roblox API.

local Tide = {}

export type State = {
	phase: string, -- "calm" | "warning" | "low"
	sector: number, -- 1..4: какая четверть обнажится (или обнажена) в этом цикле
	phaseEndsAt: number,
	cycle: number,
}

export type TideConfig = {
	TIDE_CYCLE: number,
	TIDE_WARNING: number,
	TIDE_LOW: number,
}

function Tide.state(t: number, config: TideConfig): State
	local cycleLength = config.TIDE_CYCLE
	local cycle = math.floor(t / cycleLength)
	local inCycle = t - cycle * cycleLength
	local lowStart = cycleLength - config.TIDE_LOW
	local warningStart = lowStart - config.TIDE_WARNING
	local cycleStart = cycle * cycleLength

	local phase, endsAt
	if inCycle < warningStart then
		phase, endsAt = "calm", cycleStart + warningStart
	elseif inCycle < lowStart then
		phase, endsAt = "warning", cycleStart + lowStart
	else
		phase, endsAt = "low", cycleStart + cycleLength
	end

	return {
		phase = phase,
		sector = (cycle % 4) + 1,
		phaseEndsAt = endsAt,
		cycle = cycle,
	}
end

-- Четверть пляжа по координатам: 1 = x>=0,z<0; 2 = x>=0,z>=0; 3 = x<0,z>=0; 4 = x<0,z<0.
function Tide.sectorOf(x: number, z: number): number
	if x >= 0 then
		return if z < 0 then 1 else 2
	end
	return if z >= 0 then 3 else 4
end

return Tide
