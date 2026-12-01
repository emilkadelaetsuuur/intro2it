-- Лопата в руке игрока: Tool из простых деталей. Вид лезвия зависит от уровня
-- лопаты (Config.SHOVELS). Копание само по себе идёт через событие Dig; Tool нужен,
-- чтобы персонаж держал лопату и проигрывал стандартный взмах.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Shovel = {}

local function piece(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, parent: Instance)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

function Shovel.build(level: number): Tool
	local def = Config.SHOVELS[level] or Config.SHOVELS[1]
	local tool = Instance.new("Tool")
	tool.Name = "Shovel"
	tool.ToolTip = def.name
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	-- Хват как у классического меча: рукоять вдоль Z, ладонь у нижнего конца.
	tool.Grip = CFrame.fromMatrix(Vector3.new(0, 0, -1.3), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1))
	tool:SetAttribute("Level", level)

	local wood = Color3.fromRGB(140, 98, 58)
	local handle = piece("Handle", Vector3.new(0.28, 0.28, 4.2), CFrame.new(), wood, Enum.Material.Wood, tool)
	local bladeColor = Color3.fromRGB(def.blade[1], def.blade[2], def.blade[3])
	local ok, bladeMaterial = pcall(function()
		return (Enum.Material :: any)[def.material]
	end)
	local blade = piece(
		"Blade",
		Vector3.new(1.25, 0.14, 1.5),
		CFrame.new(0, 0, 2.75),
		bladeColor,
		if ok and bladeMaterial then bladeMaterial else Enum.Material.Metal,
		tool
	)
	local grip = piece("GripBar", Vector3.new(0.9, 0.24, 0.24), CFrame.new(0, 0, -2.1), wood, Enum.Material.Wood, tool)

	for _, p in { blade, grip } do
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = handle
		weld.Part1 = p
		weld.Parent = p
	end
	return tool
end

return Shovel
