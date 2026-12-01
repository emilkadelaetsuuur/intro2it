-- Модели сундуков из простых деталей по описанию look в Config.CHESTS.
-- Это заглушки до настоящих моделей художника: у каждого сундука свой силуэт
-- и цвета, чтобы их можно было различать уже на прототипе.
--
-- ChestModels.build(chestId, variantId?, options) -> Model
--   options.anchored  — true для показа на месте; false для переноски (детали
--                       сварены с телом "Body" и ничего не весят)
--   options.scale     — размер (1 = около 2.5 стада)
--   options.effects   — свет и искры у редких сундуков
-- Точка опоры модели — середина дна, поэтому model:PivotTo(CFrame.new(x, y, z))
-- ставит сундук на поверхность в точке (x, y, z).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local ChestModels = {}

local chestById = {}
for _, chest in Config.CHESTS do
	chestById[chest.id] = chest
end
local rarityById = {}
for index, rarity in Config.RARITIES do
	rarityById[rarity.id] = { data = rarity, index = index }
end

local function rgb(list: { number }): Color3
	return Color3.fromRGB(list[1], list[2], list[3])
end

local function material(name: string): Enum.Material
	local ok, value = pcall(function()
		return (Enum.Material :: any)[name]
	end)
	return if ok and value then value else Enum.Material.SmoothPlastic
end

function ChestModels.rarityColor(rarityId: string): Color3
	local entry = rarityById[rarityId]
	return if entry then rgb(entry.data.color) else Color3.new(1, 1, 1)
end

function ChestModels.rarityIndex(rarityId: string): number
	local entry = rarityById[rarityId]
	return if entry then entry.index else 1
end

-- Сборщик модели: все размеры и смещения умножаются на scale.
local function newBuilder(model: Model, scale: number, anchored: boolean)
	local builder = { parts = {} }

	function builder.add(
		name: string,
		shape: Enum.PartType,
		size: Vector3,
		cf: CFrame,
		color: Color3,
		mat: Enum.Material
	)
		local p = Instance.new("Part")
		p.Name = name
		p.Shape = shape
		p.Size = size * scale
		p.CFrame = CFrame.new(cf.Position * scale) * cf.Rotation
		p.Color = color
		p.Material = mat
		p.Anchored = anchored
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		table.insert(builder.parts, p)
		return p
	end

	function builder.block(name, size, cf, color, mat)
		return builder.add(name, Enum.PartType.Block, size, cf, color, mat or Enum.Material.SmoothPlastic)
	end

	function builder.ball(name, diameter, cf, color, mat)
		return builder.add(
			name,
			Enum.PartType.Ball,
			Vector3.new(diameter, diameter, diameter),
			cf,
			color,
			mat or Enum.Material.SmoothPlastic
		)
	end

	-- Цилиндр, стоящий вертикально.
	function builder.cylinderUp(name, height, diameter, cf, color, mat)
		return builder.add(
			name,
			Enum.PartType.Cylinder,
			Vector3.new(height, diameter, diameter),
			cf * CFrame.Angles(0, 0, math.rad(90)),
			color,
			mat or Enum.Material.SmoothPlastic
		)
	end

	-- Эллипсоид: блок с круглой сеткой.
	function builder.ellipsoid(name, size, cf, color, mat)
		local p = builder.block(name, size, cf, color, mat)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	end

	return builder
end

---------------------------------------------------------------------------
-- Корпуса
---------------------------------------------------------------------------

local shapes = {}

-- Каждый корпус возвращает высоту верха крышки и полуширину передней стенки,
-- чтобы украшения знали, куда цепляться. Перед сундука смотрит в -Z.
function shapes.box(b, look, body, trim, mat)
	b.block("Body", Vector3.new(2.4, 1.3, 1.6), CFrame.new(0, 0.65, 0), body, mat)
	b.block("Lid", Vector3.new(2.5, 0.55, 1.7), CFrame.new(0, 1.58, 0), body, mat)
	for _, x in { -0.85, 0.85 } do
		b.block("Band", Vector3.new(0.22, 1.9, 1.74), CFrame.new(x, 0.95, 0), trim, Enum.Material.Metal)
	end
	b.block("Latch", Vector3.new(0.4, 0.5, 0.16), CFrame.new(0, 1.25, -0.86), trim, Enum.Material.Metal)
	return 1.85, 0.86
end

function shapes.barrel(b, look, body, trim, mat)
	b.cylinderUp("Body", 2.0, 1.8, CFrame.new(0, 1, 0), body, mat)
	b.cylinderUp("Lid", 0.16, 1.7, CFrame.new(0, 2.05, 0), body, mat)
	for _, y in { 0.4, 1.6 } do
		b.cylinderUp("Band", 0.18, 1.86, CFrame.new(0, y, 0), trim, Enum.Material.Metal)
	end
	return 2.1, 0.92
end

function shapes.ball(b, look, body, trim, mat)
	b.ball("Body", 2.1, CFrame.new(0, 1.05, 0), body, mat)
	b.cylinderUp("Lid", 0.2, 1.4, CFrame.new(0, 2.02, 0), trim, Enum.Material.Metal)
	return 2.1, 1.05
end

function shapes.shell(b, look, body, trim, mat)
	b.ellipsoid("Body", Vector3.new(2.5, 1.0, 2.0), CFrame.new(0, 0.5, 0), body, mat)
	b.ellipsoid(
		"Lid",
		Vector3.new(2.5, 0.9, 2.0),
		CFrame.new(0, 1.15, 0.35) * CFrame.Angles(math.rad(-28), 0, 0),
		trim,
		mat
	)
	return 1.6, 0.9
end

function shapes.bottle(b, look, body, trim, mat)
	local glass = b.cylinderUp("Body", 1.7, 1.3, CFrame.new(0, 0.85, 0), body, mat)
	glass.Transparency = 0.35
	b.cylinderUp("Neck", 0.7, 0.6, CFrame.new(0, 2.0, 0), body, mat).Transparency = 0.35
	b.cylinderUp("Lid", 0.4, 0.66, CFrame.new(0, 2.5, 0), trim, Enum.Material.Wood)
	return 2.7, 0.65
end

---------------------------------------------------------------------------
-- Украшения
---------------------------------------------------------------------------

local extras = {}

function extras.sleepy_eyes(b, look, top, front)
	for _, x in { -0.4, 0.4 } do
		b.ball("Eye", 0.42, CFrame.new(x, top - 0.75, -front - 0.05), Color3.fromRGB(250, 250, 245))
		b.block("Eyelid", Vector3.new(0.46, 0.2, 0.12), CFrame.new(x, top - 0.62, -front - 0.24), rgb(look.trim))
		b.ball("Pupil", 0.16, CFrame.new(x, top - 0.82, -front - 0.24), Color3.fromRGB(20, 20, 20))
	end
end

function extras.towers(b, look, top, _front)
	for _, x in { -0.95, 0.95 } do
		b.cylinderUp("Tower", 0.8, 0.5, CFrame.new(x, top + 0.4, 0.5), rgb(look.trim), Enum.Material.Sand)
	end
end

function extras.flag(b, look, top, _front)
	b.block("Pole", Vector3.new(0.08, 1.2, 0.08), CFrame.new(0.95, top + 1.2, 0.5), Color3.fromRGB(240, 230, 210))
	b.block("Flag", Vector3.new(0.55, 0.32, 0.05), CFrame.new(1.25, top + 1.6, 0.5), rgb(look.accent))
end

function extras.cork_nose(b, look, top, front)
	b.add(
		"Nose",
		Enum.PartType.Cylinder,
		Vector3.new(0.5, 0.5, 0.5),
		CFrame.new(0, top * 0.5, -front - 0.2) * CFrame.Angles(0, math.rad(90), 0),
		Color3.fromRGB(196, 150, 100),
		Enum.Material.Wood
	)
end

function extras.drips(b, look, top, front)
	for i, x in { -0.5, 0.1, 0.6 } do
		b.ball(
			"Drip",
			0.22 + i * 0.03,
			CFrame.new(x, top * 0.3 + i * 0.25, -front - 0.05),
			rgb(look.accent),
			Enum.Material.Glass
		)
	end
end

function extras.pearl_tongue(b, look, top, front)
	b.ball("Pearl", 0.6, CFrame.new(0, 0.95, -front * 0.55), rgb(look.accent))
end

function extras.coins_inside(b, look, _top, _front)
	for i = 0, 2 do
		b.cylinderUp(
			"Coin",
			0.12,
			0.5,
			CFrame.new(-0.2 + i * 0.2, 0.25 + i * 0.13, 0),
			rgb(look.accent),
			Enum.Material.Metal
		)
	end
end

function extras.legs(b, look, _top, _front)
	for _, side in { -1, 1 } do
		for i = -1, 1 do
			b.block(
				"Leg",
				Vector3.new(0.9, 0.2, 0.2),
				CFrame.new(side * 1.45, 0.25, i * 0.5) * CFrame.Angles(0, 0, side * math.rad(-25)),
				rgb(look.accent)
			)
		end
	end
end

function extras.claws(b, look, top, front)
	for _, side in { -1, 1 } do
		b.ball("Claw", 0.75, CFrame.new(side * 1.25, top * 0.55, -front - 0.35), rgb(look.accent))
		b.block(
			"Pincer",
			Vector3.new(0.18, 0.18, 0.6),
			CFrame.new(side * 1.12, top * 0.55 + 0.25, -front - 0.75),
			rgb(look.accent)
		)
	end
end

function extras.anchor(b, look, top, front)
	local metal = rgb(look.accent)
	local z = -front - 0.18
	b.block("AnchorShaft", Vector3.new(0.2, 1.3, 0.16), CFrame.new(0, top * 0.5, z), metal, Enum.Material.Metal)
	b.block("AnchorBar", Vector3.new(0.9, 0.16, 0.16), CFrame.new(0, top * 0.5 + 0.5, z), metal, Enum.Material.Metal)
	b.add(
		"AnchorRing",
		Enum.PartType.Cylinder,
		Vector3.new(0.14, 0.45, 0.45),
		CFrame.new(0, top * 0.5 + 0.8, z) * CFrame.Angles(0, math.rad(90), 0),
		metal,
		Enum.Material.Metal
	)
	for _, side in { -1, 1 } do
		b.block(
			"AnchorFluke",
			Vector3.new(0.55, 0.16, 0.16),
			CFrame.new(side * 0.25, top * 0.5 - 0.55, z) * CFrame.Angles(0, 0, side * math.rad(35)),
			metal,
			Enum.Material.Metal
		)
	end
end

function extras.spikes(b, look, top, _front)
	local center = Vector3.new(0, top * 0.5, 0)
	local directions = {
		Vector3.new(1, 0, 0),
		Vector3.new(-1, 0, 0),
		Vector3.new(0, 0, 1),
		Vector3.new(0.7, 0.7, 0),
		Vector3.new(-0.7, 0.7, 0),
		Vector3.new(0, 0.7, 0.7),
		Vector3.new(0.7, -0.5, 0.5),
		Vector3.new(-0.7, -0.5, 0.5),
		Vector3.new(0.6, 0.3, -0.7),
		Vector3.new(-0.6, 0.3, -0.7),
	}
	for _, direction in directions do
		local unit = direction.Unit
		local pos = center + unit * 1.25
		b.block("Spike", Vector3.new(0.14, 0.14, 0.8), CFrame.lookAt(pos, pos + unit), rgb(look.accent))
	end
end

function extras.wheel(b, look, top, front)
	local metal = rgb(look.trim)
	local z = -front - 0.05
	b.add(
		"Wheel",
		Enum.PartType.Cylinder,
		Vector3.new(0.12, 0.9, 0.9),
		CFrame.new(0, top * 0.5, z) * CFrame.Angles(0, math.rad(90), 0),
		metal,
		Enum.Material.Metal
	)
	b.block("Spoke", Vector3.new(1.1, 0.1, 0.1), CFrame.new(0, top * 0.5, z - 0.08), metal, Enum.Material.Metal)
	b.block("Spoke", Vector3.new(0.1, 1.1, 0.1), CFrame.new(0, top * 0.5, z - 0.08), metal, Enum.Material.Metal)
end

function extras.big_pearl(b, look, _top, _front)
	local pearl = b.ball("Pearl", 1.0, CFrame.new(0, 1.05, -0.1), rgb(look.accent))
	pearl.Reflectance = 0.3
end

function extras.beak(b, look, top, front)
	b.add(
		"Beak",
		Enum.PartType.Wedge,
		Vector3.new(0.5, 0.5, 0.7),
		CFrame.new(0, top - 0.55, -front - 0.35) * CFrame.Angles(0, math.rad(180), 0),
		Color3.fromRGB(250, 170, 40),
		Enum.Material.SmoothPlastic
	)
end

function extras.feathers(b, look, top, front)
	local colors = { rgb(look.accent), rgb(look.trim), Color3.fromRGB(60, 120, 230) }
	for i, color in colors do
		local angle = math.rad(-30 + (i - 1) * 30)
		b.block(
			"Feather",
			Vector3.new(0.25, 1.4, 0.08),
			CFrame.new(math.sin(angle) * 0.5, top + 0.4, front * 0.9) * CFrame.Angles(math.rad(-20), 0, -angle),
			color
		)
	end
end

function extras.teeth(b, look, top, front)
	for i = 0, 5 do
		b.block(
			"Tooth",
			Vector3.new(0.24, 0.32, 0.12),
			CFrame.new(-0.95 + i * 0.38, top - 0.55, -front - 0.05),
			rgb(look.accent),
			Enum.Material.Metal
		)
	end
end

function extras.coin_tongue(b, look, top, front)
	b.block(
		"Tongue",
		Vector3.new(0.9, 0.1, 0.7),
		CFrame.new(0, top - 0.75, -front - 0.3),
		rgb(look.trim),
		Enum.Material.Metal
	)
end

function extras.crown(b, look, top, _front)
	local gold = rgb(look.accent)
	b.cylinderUp("CrownRing", 0.3, 1.5, CFrame.new(0, top + 0.15, 0), gold, Enum.Material.Metal)
	for i = 0, 4 do
		local angle = (i / 5) * math.pi * 2
		b.block(
			"CrownPoint",
			Vector3.new(0.18, 0.45, 0.18),
			CFrame.new(math.sin(angle) * 0.62, top + 0.5, math.cos(angle) * 0.62),
			gold,
			Enum.Material.Metal
		)
	end
end

function extras.wave_base(b, look, _top, _front)
	b.cylinderUp("Wave", 0.3, 3.0, CFrame.new(0, -0.1, 0), Color3.fromRGB(40, 150, 200), Enum.Material.Glass)
	for i = 0, 5 do
		local angle = (i / 6) * math.pi * 2
		b.ball(
			"Foam",
			0.4,
			CFrame.new(math.sin(angle) * 1.4, 0.05, math.cos(angle) * 1.4),
			Color3.fromRGB(250, 250, 255)
		)
	end
end

---------------------------------------------------------------------------
-- Сборка
---------------------------------------------------------------------------

local VARIANT_LOOK = {
	Gilded = { color = Color3.fromRGB(255, 205, 70), material = Enum.Material.Metal, transparency = 0 },
	Crystal = { color = Color3.fromRGB(160, 225, 255), material = Enum.Material.Glass, transparency = 0.25 },
	Prismatic = { color = Color3.fromRGB(255, 120, 200), material = Enum.Material.SmoothPlastic, transparency = 0 },
}

function ChestModels.build(chestId: string, variantId: string?, options: { [string]: any }?): Model
	local opts = options or {}
	local anchored = opts.anchored ~= false
	local scale = opts.scale or 1
	local chest = chestById[chestId] or Config.CHESTS[1]
	local look = chest.look

	local model = Instance.new("Model")
	model.Name = "Chest_" .. chest.id
	local b = newBuilder(model, scale, anchored)

	local body, trim, mat = rgb(look.body), rgb(look.trim), material(look.material)
	local variant = if variantId then VARIANT_LOOK[variantId] else nil
	if variant then
		body = variant.color
		mat = variant.material
	end

	local shapeBuilder = shapes[look.shape] or shapes.box
	local top, front = shapeBuilder(b, look, body, trim, mat)
	for _, extraName in look.extras do
		local extraBuilder = extras[extraName]
		if extraBuilder then
			extraBuilder(b, look, top, front)
		end
	end

	if variant and variant.transparency > 0 then
		for _, p in b.parts do
			if p.Name == "Body" or p.Name == "Lid" then
				p.Transparency = variant.transparency
			end
		end
	end
	if variantId == "Prismatic" then
		-- Клиент переливает цвет у моделей с этой меткой.
		model:AddTag("Prismatic")
	end

	local primary = model:FindFirstChild("Body") :: BasePart

	if opts.effects then
		local index = ChestModels.rarityIndex(chest.rarity)
		local color = ChestModels.rarityColor(chest.rarity)
		if index >= 4 then
			local light = Instance.new("PointLight")
			light.Color = color
			light.Range = 8 + index * 2
			light.Brightness = 1 + index * 0.3
			light.Shadows = false
			light.Parent = primary
		end
		if index >= 5 or variantId == "Prismatic" then
			local sparkles = Instance.new("ParticleEmitter")
			sparkles.Name = "Sparkles"
			sparkles.Color = ColorSequence.new(color)
			sparkles.LightEmission = 1
			sparkles.Size = NumberSequence.new(0.35 * scale, 0)
			sparkles.Lifetime = NumberRange.new(0.6, 1.2)
			sparkles.Rate = 8 + index * 2
			sparkles.Speed = NumberRange.new(1, 3)
			sparkles.SpreadAngle = Vector2.new(180, 180)
			sparkles.Parent = primary
		end
	end

	-- Детали переносимой модели свариваются с корпусом.
	if not anchored then
		for _, p in b.parts do
			if p ~= primary then
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = primary
				weld.Part1 = p
				weld.Parent = p
			end
		end
	end

	-- Опора — середина дна (модель собрана вокруг начала координат).
	model.WorldPivot = CFrame.new()
	return model
end

return ChestModels
