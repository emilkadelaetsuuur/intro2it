-- Всё, что клиент рисует в мире: ямы в ландшафте, песок из-под лопаты, вылет
-- сундука, закапывание, метки своих тайников, тревога, ловушка, детектор,
-- подсветка четверти пляжа при отливе, звуки и тряска камеры.
-- Ничего из этого не влияет на правила: только показ того, что прислал сервер.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Loot = require(Shared:WaitForChild("Loot"))
local Tide = require(Shared:WaitForChild("Tide"))
local ChestModels = require(Shared:WaitForChild("ChestModels"))

local Fx = {}

local player = Players.LocalPlayer
local terrain = Workspace.Terrain
local GROUND = Config.GROUND_Y
local CELL = Config.CELL_SIZE
local SAND_COLOR = Color3.fromRGB(226, 204, 150)

local folder = Instance.new("Folder")
folder.Name = "ClientFx"
folder.Parent = Workspace

local chestById = {}
for _, chest in Config.CHESTS do
	chestById[chest.id] = chest
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function center(cx: number, cz: number, y: number): Vector3
	local x, z = Grid.cellCenter(cx, cz, CELL)
	return Vector3.new(x, y, z)
end

local function myRoot(): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function fxPart(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = props.Parent or folder
	return p
end

-- Плоский диск, лежащий на земле (ось цилиндра — X, поэтому поворот).
local function flatDisc(position: Vector3, diameter: number, color: Color3, props: { [string]: any }?): Part
	local p = fxPart({
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, diameter, diameter),
		CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = Enum.Material.Neon,
		Transparency = 0.4,
	})
	for key, value in props or {} do
		(p :: any)[key] = value
	end
	return p
end

---------------------------------------------------------------------------
-- Анимации: список функций, которые вызываются каждый кадр
---------------------------------------------------------------------------

local animations = {}

-- fn(elapsed, dt) возвращает true, когда анимация закончилась.
local function animate(fn: (number, number) -> boolean)
	table.insert(animations, { fn = fn, started = os.clock() })
end

local function easeOutBack(t: number): number
	local c1, c3 = 1.70158, 2.70158
	return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end

local function easeInQuad(t: number): number
	return t * t
end

---------------------------------------------------------------------------
-- Звуки и тряска
---------------------------------------------------------------------------

local soundTemplates = {}
for name, id in Config.SOUNDS do
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = id
	sound.Volume = 0.6
	sound.Parent = SoundService
	soundTemplates[name] = sound
end

-- Звук "в ушах" или в точке мира. pitch и volume необязательны.
function Fx.sound(name: string, position: Vector3?, pitch: number?, volume: number?)
	local template = soundTemplates[name]
	if not template then
		return
	end
	local sound = template:Clone()
	sound.PlaybackSpeed = pitch or 1
	sound.Volume = volume or template.Volume
	if position then
		local holder = fxPart({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(position), Transparency = 1 })
		sound.RollOffMaxDistance = 120
		sound.Parent = holder
		sound:Play()
		Debris:AddItem(holder, 4)
	else
		sound.Parent = SoundService
		sound:Play()
		Debris:AddItem(sound, 4)
	end
end

local shakeAmount, shakeUntil = 0, 0
function Fx.shake(amount: number, duration: number)
	shakeAmount = math.max(shakeAmount, amount)
	shakeUntil = math.max(shakeUntil, os.clock() + duration)
end

local function updateShake()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local left = shakeUntil - os.clock()
	if left <= 0 then
		shakeAmount = 0
		humanoid.CameraOffset = Vector3.zero
		return
	end
	local a = shakeAmount * math.min(1, left * 4)
	humanoid.CameraOffset = Vector3.new((math.random() - 0.5) * a, (math.random() - 0.5) * a, (math.random() - 0.5) * a)
end

---------------------------------------------------------------------------
-- Ямы в ландшафте
---------------------------------------------------------------------------

-- Каждый клиент роет ямы у себя: изменения ландшафта на клиенте не уходят на
-- сервер, поэтому все видят одни и те же ямы по событиям Hole.
local cells = {}

local function flatten(cx: number, cz: number)
	local x, z = Grid.cellCenter(cx, cz, CELL)
	terrain:FillBlock(CFrame.new(x, GROUND - CELL / 2, z), Vector3.new(CELL, CELL, CELL), Enum.Material.Sand)
	terrain:FillBlock(CFrame.new(x, GROUND + CELL, z), Vector3.new(CELL, CELL * 2, CELL), Enum.Material.Air)
end

local function shape(cell)
	local x, z = Grid.cellCenter(cell.cx, cell.cz, CELL)
	if cell.state == "digging" then
		local radius = 1.3 + (1 - cell.frac) * 1.6
		terrain:FillBall(Vector3.new(x, GROUND + 0.4, z), radius, Enum.Material.Air)
	elseif cell.state == "open" then
		terrain:FillBall(Vector3.new(x, GROUND + 0.3, z), 3.1, Enum.Material.Air)
	elseif cell.state == "mound" then
		terrain:FillBall(Vector3.new(x, GROUND - 0.9, z), 2.5, Enum.Material.Sand)
	end
end

local function inside(cx: number, cz: number): boolean
	local x, z = Grid.cellCenter(cx, cz, CELL)
	return Grid.inRect(x, z, Config.DIG_AREA)
end

-- Перерисовать клетку и соседей после смены состояния.
local function redraw(cx: number, cz: number)
	flatten(cx, cz)
	for dx = -1, 1 do
		for dz = -1, 1 do
			if (dx ~= 0 or dz ~= 0) and not cells[Grid.key(cx + dx, cz + dz)] and inside(cx + dx, cz + dz) then
				flatten(cx + dx, cz + dz)
			end
		end
	end
	for dx = -2, 2 do
		for dz = -2, 2 do
			local cell = cells[Grid.key(cx + dx, cz + dz)]
			if cell then
				shape(cell)
			end
		end
	end
end

function Fx.hole(cx: number, cz: number, state: string, a: number?, b: number?)
	if not inside(cx, cz) then
		return
	end
	local key = Grid.key(cx, cz)
	local previous = cells[key]
	if state == "clear" then
		cells[key] = nil
		redraw(cx, cz)
		return
	end
	local cell = { cx = cx, cz = cz, state = state, frac = 1, openUntil = 0, moundUntil = 0 }
	if state == "digging" then
		cell.frac = math.clamp(a or 1, 0, 1)
	elseif state == "open" then
		cell.openUntil = a or now()
		cell.moundUntil = b or cell.openUntil
	elseif state == "mound" then
		cell.moundUntil = a or now()
	end
	cells[key] = cell
	if state == "digging" and previous and previous.state == "digging" then
		shape(cell) -- яма только углубляется: соседей трогать не нужно
	else
		redraw(cx, cz)
	end
end

function Fx.holes(list)
	for _, entry in list do
		if entry.state == "open" then
			Fx.hole(entry.cx, entry.cz, "open", entry.openUntil, entry.moundUntil)
		elseif entry.state == "mound" then
			Fx.hole(entry.cx, entry.cz, "mound", entry.moundUntil)
		elseif entry.state == "digging" then
			Fx.hole(entry.cx, entry.cz, "digging", math.clamp(entry.hp / Config.HOLE_HP, 0, 1))
		end
	end
end

local function ageHoles(t: number)
	for key, cell in cells do
		if cell.state == "open" and t >= cell.openUntil then
			cell.state = "mound"
			redraw(cell.cx, cell.cz)
		elseif cell.state == "mound" and t >= cell.moundUntil then
			cells[key] = nil
			redraw(cell.cx, cell.cz)
		end
	end
end

---------------------------------------------------------------------------
-- Удар лопатой: песок летит
---------------------------------------------------------------------------

function Fx.hit(cx: number, cz: number, mine: boolean)
	local origin = center(cx, cz, GROUND + 0.6)
	local count = if mine then 7 else 4
	for _ = 1, count do
		local size = 0.35 + math.random() * 0.4
		local chunk = Instance.new("Part")
		chunk.Size = Vector3.new(size, size, size)
		chunk.CFrame = CFrame.new(origin + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5))
			* CFrame.Angles(math.random() * 3, math.random() * 3, 0)
		chunk.Color = SAND_COLOR:Lerp(Color3.fromRGB(190, 160, 110), math.random())
		chunk.Material = Enum.Material.Sand
		chunk.CanCollide = false
		chunk.CanQuery = false
		chunk.CanTouch = false
		chunk.CastShadow = false
		chunk.Massless = true
		chunk.AssemblyLinearVelocity =
			Vector3.new((math.random() - 0.5) * 18, 14 + math.random() * 12, (math.random() - 0.5) * 18)
		chunk.Parent = folder
		Debris:AddItem(chunk, 0.7)
	end
	if mine then
		Fx.sound("dig", nil, 1.15 + math.random() * 0.3, 0.5)
		Fx.shake(0.12, 0.12)
	else
		Fx.sound("dig", origin, 1.15 + math.random() * 0.3, 0.35)
	end
end

---------------------------------------------------------------------------
-- Сундук вылетает из ямы
---------------------------------------------------------------------------

local function beam(position: Vector3, color: Color3, height: number, life: number)
	local p = fxPart({
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height, 2.4, 2.4),
		CFrame = CFrame.new(position + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = Enum.Material.Neon,
		Transparency = 0.35,
	})
	animate(function(elapsed)
		local k = math.clamp(elapsed / life, 0, 1)
		p.Transparency = 0.35 + 0.65 * k
		if k >= 1 then
			p:Destroy()
			return true
		end
		return false
	end)
end

local function burst(position: Vector3, color: Color3, count: number)
	local holder = fxPart({ Size = Vector3.new(0.5, 0.5, 0.5), CFrame = CFrame.new(position), Transparency = 1 })
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(color)
	emitter.LightEmission = 0.8
	emitter.Size = NumberSequence.new(0.5, 0)
	emitter.Lifetime = NumberRange.new(0.5, 1)
	emitter.Speed = NumberRange.new(10, 22)
	emitter.SpreadAngle = Vector2.new(60, 60)
	emitter.Acceleration = Vector3.new(0, -30, 0)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Rate = 0
	emitter.Parent = holder
	emitter:Emit(count)
	Debris:AddItem(holder, 1.5)
end

-- mine: свой сундук (улетает к игроку) или чужой (виден и опускается обратно).
function Fx.reveal(cx: number, cz: number, chestId: string, variantId: string?, mine: boolean)
	local chest = chestById[chestId]
	if not chest then
		return
	end
	local rarityIndex = ChestModels.rarityIndex(chest.rarity)
	local color = ChestModels.rarityColor(chest.rarity)
	local rarity = Config.RARITIES[rarityIndex]
	local base = center(cx, cz, GROUND)
	local model = ChestModels.build(chestId, variantId, { anchored = true, effects = true, scale = 1.1 })
	model:PivotTo(CFrame.new(base - Vector3.new(0, 2, 0)))
	model.Parent = folder

	beam(base, color, 18 + rarityIndex * 8, if mine then rarity.reveal + 0.4 else 1.4)
	burst(base + Vector3.new(0, 1, 0), color, 10 + rarityIndex * 6)

	local holdTime = if mine then rarity.reveal else 1.2
	local riseTime = 0.45
	local flyTime = 0.35
	local spin = 0
	animate(function(elapsed, dt)
		spin += dt * (2 + rarityIndex * 0.4)
		if elapsed < riseTime then
			local k = easeOutBack(elapsed / riseTime)
			model:PivotTo(CFrame.new(base + Vector3.new(0, -2 + 5.5 * k, 0)) * CFrame.Angles(0, spin, 0))
			return false
		end
		if elapsed < riseTime + holdTime then
			local bob = math.sin(elapsed * 4) * 0.25
			model:PivotTo(CFrame.new(base + Vector3.new(0, 3.5 + bob, 0)) * CFrame.Angles(0, spin, 0))
			return false
		end
		local k = math.clamp((elapsed - riseTime - holdTime) / flyTime, 0, 1)
		if mine then
			local root = myRoot()
			local target = if root then root.Position else base
			local from = base + Vector3.new(0, 3.5, 0)
			model:PivotTo(CFrame.new(from:Lerp(target, easeInQuad(k))) * CFrame.Angles(0, spin, 0))
		else
			model:PivotTo(CFrame.new(base + Vector3.new(0, 3.5 - 6 * easeInQuad(k), 0)) * CFrame.Angles(0, spin, 0))
		end
		if k >= 1 then
			model:Destroy()
			return true
		end
		return false
	end)

	if mine then
		-- Чем реже сундук, тем длиннее перелив звуков.
		for i = 0, rarityIndex do
			task.delay(i * 0.08, function()
				Fx.sound("tick", nil, 0.9 + i * 0.18, 0.7)
			end)
		end
		if rarityIndex >= 4 then
			Fx.sound("whoosh", nil, 1.2, 0.8)
		end
		if rarityIndex >= 5 then
			Fx.shake(0.6 + (rarityIndex - 5) * 0.4, 0.8)
		end
	else
		Fx.sound("tick", base, 1.2, 0.5)
	end
end

---------------------------------------------------------------------------
-- Кучка монет
---------------------------------------------------------------------------

local function floatingText(position: Vector3, text: string, color: Color3, life: number)
	local holder = fxPart({ Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(position), Transparency = 1 })
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(160, 40)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Parent = holder
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Parent = gui
	animate(function(elapsed)
		local k = math.clamp(elapsed / life, 0, 1)
		holder.CFrame = CFrame.new(position + Vector3.new(0, 3 * k, 0))
		label.TextTransparency = math.max(0, k * 1.5 - 0.5)
		label.TextStrokeTransparency = 0.1 + 0.9 * k
		if k >= 1 then
			holder:Destroy()
			return true
		end
		return false
	end)
end
Fx.floatingText = floatingText

function Fx.pile(amount: number, cx: number, cz: number)
	floatingText(center(cx, cz, GROUND + 3), "+" .. amount, Color3.fromRGB(255, 214, 80), 1.1)
	burst(center(cx, cz, GROUND + 0.5), Color3.fromRGB(255, 205, 60), 8)
	Fx.sound("tick", nil, 1.5, 0.5)
end

---------------------------------------------------------------------------
-- Закапывание
---------------------------------------------------------------------------

local burying = {}

function Fx.buryStart(userId: number, cx: number, cz: number, chestId: string, variantId: string?, duration: number)
	Fx.buryCancel(userId)
	local base = center(cx, cz, GROUND)
	local model = ChestModels.build(chestId, variantId, { anchored = true, effects = false })
	model:PivotTo(CFrame.new(base + Vector3.new(0, 0.2, 0)))
	model.Parent = folder
	burying[userId] = model
	Fx.sound("bury", base, 0.8, 0.7)
	animate(function(elapsed)
		if model.Parent == nil then
			return true
		end
		local k = math.clamp(elapsed / duration, 0, 1)
		model:PivotTo(CFrame.new(base + Vector3.new(0, 0.2 - 3 * k, 0)) * CFrame.Angles(0, k * 2, 0))
		if k >= 1 then
			burst(base + Vector3.new(0, 0.3, 0), SAND_COLOR, 12)
			model:Destroy()
			if burying[userId] == model then
				burying[userId] = nil
			end
			return true
		end
		return false
	end)
end

function Fx.buryCancel(userId: number)
	local model = burying[userId]
	if model then
		model:Destroy()
		burying[userId] = nil
	end
end

---------------------------------------------------------------------------
-- Метки своих тайников
---------------------------------------------------------------------------

local markerFolder = Instance.new("Folder")
markerFolder.Name = "MyStashes"
markerFolder.Parent = folder
local markers = {}

local function formatTime(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

function Fx.stashMarkers(stashes, rebirthMult: number)
	markerFolder:ClearAllChildren()
	markers = {}
	for _, stash in stashes do
		local item = stash.item
		local chest = item and chestById[item.Chest]
		local color = if chest then ChestModels.rarityColor(chest.rarity) else Color3.fromRGB(200, 200, 200)
		local base = center(stash.cx, stash.cz, GROUND)
		local ring =
			flatDisc(base + Vector3.new(0, 0.15, 0), 3.6, color, { Parent = markerFolder, Transparency = 0.55 })
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(170, 46)
		gui.StudsOffset = Vector3.new(0, 4, 0)
		gui.AlwaysOnTop = true
		gui.MaxDistance = 260
		gui.LightInfluence = 0
		gui.Parent = ring
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, 0, 0.55, 0)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.FredokaOne
		title.TextScaled = true
		title.TextColor3 = color
		title.TextStrokeTransparency = 0.2
		title.Text = if item then Loot.displayName(item, Config.CHESTS, Config.VARIANTS, Config.MUTATIONS) else "Decoy"
		title.Parent = gui
		local info = Instance.new("TextLabel")
		info.Size = UDim2.new(1, 0, 0.45, 0)
		info.Position = UDim2.fromScale(0, 0.55)
		info.BackgroundTransparency = 1
		info.Font = Enum.Font.GothamBold
		info.TextScaled = true
		info.TextColor3 = Color3.fromRGB(255, 240, 200)
		info.TextStrokeTransparency = 0.3
		info.Text = ""
		info.Parent = gui
		table.insert(markers, { stash = stash, info = info, ring = ring, rebirthMult = rebirthMult, alarmUntil = 0 })
	end
end

local function updateMarkers(t: number)
	for _, marker in markers do
		local stash = marker.stash
		local parts = {}
		if marker.alarmUntil > t then
			table.insert(parts, "!! SOMEONE IS DIGGING !!")
		end
		if stash.item then
			local income = Loot.itemIncome(stash.item, Config.CHESTS, Config.VARIANTS, Config.MUTATIONS)
			local aging = Loot.agingMultiplier(t - stash.buriedAt, Config.AGING_FULL_TIME, Config.AGING_MAX_MULT)
			table.insert(parts, string.format("+%s/s", Fx.short(income * aging * marker.rebirthMult)))
		end
		if stash.protectedUntil > t then
			table.insert(parts, "safe " .. formatTime(stash.protectedUntil - t))
		end
		if stash.trap then
			table.insert(parts, "TRAP")
		end
		if stash.exposed then
			table.insert(parts, "EXPOSED")
		end
		marker.info.Text = table.concat(parts, "  ·  ")
		marker.info.TextColor3 = if marker.alarmUntil > t
			then Color3.fromRGB(255, 90, 90)
			else Color3.fromRGB(255, 240, 200)
	end
end

---------------------------------------------------------------------------
-- Тревога, ловушка, детектор
---------------------------------------------------------------------------

function Fx.alarm(cx: number, cz: number)
	local base = center(cx, cz, GROUND)
	local pillar = fxPart({
		Size = Vector3.new(0.8, 90, 0.8),
		CFrame = CFrame.new(base + Vector3.new(0, 45, 0)),
		Color = Color3.fromRGB(255, 50, 50),
		Material = Enum.Material.Neon,
		Transparency = 0.2,
	})
	animate(function(elapsed)
		pillar.Transparency = 0.2 + 0.6 * (0.5 + 0.5 * math.sin(elapsed * 14))
		if elapsed > 6 then
			pillar:Destroy()
			return true
		end
		return false
	end)
	for _, marker in markers do
		if marker.stash.cx == cx and marker.stash.cz == cz then
			marker.alarmUntil = now() + 6
		end
	end
	for i = 0, 2 do
		task.delay(i * 0.18, function()
			Fx.sound("tick", nil, 2.2, 0.9)
		end)
	end
	Fx.shake(0.25, 0.3)
end

function Fx.trap(cx: number, cz: number, victimIsMe: boolean)
	local base = center(cx, cz, GROUND + 0.5)
	local explosion = Instance.new("Explosion")
	explosion.Position = base
	explosion.BlastRadius = 6
	explosion.BlastPressure = 0
	explosion.DestroyJointRadiusPercent = 0
	explosion.Parent = folder
	burst(base, SAND_COLOR, 30)
	Fx.sound("explosion", base, 1, 1)
	if victimIsMe then
		local root = myRoot()
		if root then
			local away = root.Position - base
			local flat = Vector3.new(away.X, 0, away.Z)
			local direction = if flat.Magnitude > 0.1 then flat.Unit else Vector3.new(1, 0, 0)
			root.AssemblyLinearVelocity = direction * 45 + Vector3.new(0, 95, 0)
		end
		Fx.shake(1.2, 0.6)
		task.delay(0.4, function()
			Fx.sound("ouch", nil, 1, 0.9)
		end)
	end
end

local DETECT_COLORS = {
	cold = Color3.fromRGB(90, 170, 255),
	warm = Color3.fromRGB(255, 205, 70),
	hot = Color3.fromRGB(255, 130, 40),
	here = Color3.fromRGB(255, 50, 50),
}
local DETECT_PITCH = { cold = 0.6, warm = 1.0, hot = 1.4, here = 1.9 }

function Fx.detect(level: string)
	local root = myRoot()
	if not root then
		return
	end
	local color = DETECT_COLORS[level] or DETECT_COLORS.cold
	local base = Vector3.new(root.Position.X, GROUND + 0.2, root.Position.Z)
	local ring = flatDisc(base, 2, color, { Transparency = 0.3 })
	local maxDiameter = Config.DETECT_RANGE * 2
	animate(function(elapsed)
		local k = math.clamp(elapsed / 0.7, 0, 1)
		local d = 2 + (maxDiameter - 2) * k
		ring.Size = Vector3.new(0.2, d, d)
		ring.Transparency = 0.3 + 0.7 * k
		if k >= 1 then
			ring:Destroy()
			return true
		end
		return false
	end)
	local repeats = if level == "here" then 3 elseif level == "hot" then 2 else 1
	for i = 0, repeats - 1 do
		task.delay(i * 0.15, function()
			Fx.sound("tick", nil, DETECT_PITCH[level] or 1, 0.8)
		end)
	end
	local words = { cold = "COLD", warm = "WARM", hot = "HOT!", here = "RIGHT HERE!" }
	floatingText(root.Position + Vector3.new(0, 4, 0), words[level] or "?", color, 1.3)
end

---------------------------------------------------------------------------
-- Отлив: подсветка четверти пляжа
---------------------------------------------------------------------------

local tideOverlay = fxPart({
	Size = Vector3.new(1, 0.3, 1),
	CFrame = CFrame.new(0, -500, 0),
	Color = Color3.fromRGB(80, 220, 255),
	Material = Enum.Material.Neon,
	Transparency = 1,
})
tideOverlay.Name = "TideOverlay"

local function updateTide(t: number)
	local tide = Tide.state(t, Config)
	if tide.phase == "calm" then
		tideOverlay.Transparency = 1
		return
	end
	local area = Config.DIG_AREA
	local halfX = (area.maxX - area.minX) / 2
	local halfZ = (area.maxZ - area.minZ) / 2
	local signX = if tide.sector == 1 or tide.sector == 2 then 1 else -1
	local signZ = if tide.sector == 2 or tide.sector == 3 then 1 else -1
	local midX = (area.minX + area.maxX) / 2
	local midZ = (area.minZ + area.maxZ) / 2
	tideOverlay.Size = Vector3.new(halfX, 0.3, halfZ)
	tideOverlay.CFrame = CFrame.new(midX + signX * halfX / 2, GROUND + 0.2, midZ + signZ * halfZ / 2)
	if tide.phase == "warning" then
		tideOverlay.Color = Color3.fromRGB(255, 220, 90)
		tideOverlay.Transparency = 0.82 + 0.1 * math.sin(os.clock() * 5)
	else
		tideOverlay.Color = Color3.fromRGB(80, 220, 255)
		tideOverlay.Transparency = 0.8
	end
end

---------------------------------------------------------------------------
-- Крест "копай здесь" для новичка
---------------------------------------------------------------------------

local startMark = nil

function Fx.startMark(show: boolean)
	if show and not startMark then
		local x, z = 0, Config.DIG_AREA.minZ + 8
		local model = Instance.new("Model")
		model.Name = "DigHereMark"
		for _, angle in { 45, -45 } do
			fxPart({
				Name = "Stroke",
				Size = Vector3.new(0.3, 0.9, 5),
				CFrame = CFrame.new(x, GROUND + 0.2, z) * CFrame.Angles(0, math.rad(angle), 0),
				Color = Color3.fromRGB(230, 50, 40),
				Material = Enum.Material.Neon,
				Transparency = 0.1,
				Parent = model,
			})
		end
		model.Parent = folder
		startMark = model
		animate(function(elapsed)
			if model.Parent == nil then
				return true
			end
			local glow = 0.1 + 0.4 * (0.5 + 0.5 * math.sin(elapsed * 4))
			for _, child in model:GetChildren() do
				if child:IsA("BasePart") then
					child.Transparency = glow
				end
			end
			return false
		end)
	elseif not show and startMark then
		startMark:Destroy()
		startMark = nil
	end
end

---------------------------------------------------------------------------
-- Каждый кадр
---------------------------------------------------------------------------

local function updatePrismatic()
	local hue = (os.clock() * 0.25) % 1
	for _, model in CollectionService:GetTagged("Prismatic") do
		for _, child in model:GetChildren() do
			if child:IsA("BasePart") and (child.Name == "Body" or child.Name == "Lid") then
				child.Color = Color3.fromHSV(hue, 0.6, 1)
			end
		end
	end
end

local slowTimer = 0
function Fx.step(dt: number)
	for index = #animations, 1, -1 do
		local entry = animations[index]
		local ok, done = pcall(entry.fn, os.clock() - entry.started, dt)
		if not ok or done then
			table.remove(animations, index)
		end
	end
	updateShake()
	updatePrismatic()
	slowTimer += dt
	if slowTimer >= 0.25 then
		slowTimer = 0
		local t = now()
		ageHoles(t)
		updateMarkers(t)
		updateTide(t)
	end
end

-- Короткая запись числа: 950, 12.5K, 3.4M.
function Fx.short(n: number): string
	if n < 1000 then
		if n < 10 and n ~= math.floor(n) then
			return string.format("%.1f", n)
		end
		return tostring(math.floor(n + 0.5))
	end
	local units = { "K", "M", "B", "T", "Qa" }
	local value = n
	local unit = ""
	for _, u in units do
		if value < 1000 then
			break
		end
		value /= 1000
		unit = u
	end
	if value < 100 then
		return string.format("%.1f%s", value, unit)
	end
	return string.format("%d%s", math.floor(value), unit)
end

return Fx
