-- Génère une carte de démo (village, prairie, forêt aux torii) si Workspace ne contient pas déjà
-- un dossier "Map". Pour une vraie carte faite à la main dans Studio : créez Workspace.Map,
-- taguez les herbes "TallGrass" (attribut Zone = "Prairie"/"Foret") et le soin "HealStation".
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")

local WorldBuilder = {}

local function part(props): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		if k ~= "Parent" then
			(p :: any)[k] = v
		end
	end
	p.Parent = props.Parent
	return p
end

local function grass(parent, zone: string, pos: Vector3, size: Vector3, color: Color3)
	local g = part({
		Name = "TallGrass_" .. zone,
		Size = size,
		Position = pos + Vector3.new(0, size.Y / 2, 0),
		Color = color,
		Material = Enum.Material.Grass,
		CanCollide = false,
		Transparency = 0.15,
		Parent = parent,
	})
	g:SetAttribute("Zone", zone)
	CollectionService:AddTag(g, "TallGrass")
	return g
end

local function tree(parent, pos: Vector3, leafColor: Color3)
	part({ Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, 2.5, 2.5), CFrame = CFrame.new(pos + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(110, 75, 50), Material = Enum.Material.Wood, Parent = parent })
	part({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.new(9, 9, 9), Position = pos + Vector3.new(0, 10, 0), Color = leafColor, Material = Enum.Material.Grass, Parent = parent })
end

local function torii(parent, pos: Vector3)
	local red = Color3.fromRGB(200, 40, 40)
	part({ Name = "ToriiL", Size = Vector3.new(1.5, 14, 1.5), Position = pos + Vector3.new(-6, 7, 0), Color = red, Parent = parent })
	part({ Name = "ToriiR", Size = Vector3.new(1.5, 14, 1.5), Position = pos + Vector3.new(6, 7, 0), Color = red, Parent = parent })
	part({ Name = "ToriiTop", Size = Vector3.new(17, 1.5, 2), Position = pos + Vector3.new(0, 14.5, 0), Color = Color3.fromRGB(30, 30, 30), Parent = parent })
	part({ Name = "ToriiBeam", Size = Vector3.new(14, 1, 1.2), Position = pos + Vector3.new(0, 11.5, 0), Color = red, Parent = parent })
end

function WorldBuilder.build()
	if workspace:FindFirstChild("Map") then
		return
	end
	Lighting.ClockTime = 14
	local map = Instance.new("Folder")
	map.Name = "Map"
	map.Parent = workspace

	if workspace:FindFirstChild("Baseplate") then
		workspace.Baseplate:Destroy()
	end

	part({ Name = "Ground", Size = Vector3.new(420, 2, 420), Position = Vector3.new(0, -1, 0), Color = Color3.fromRGB(120, 180, 95), Material = Enum.Material.Grass, Parent = map })
	-- chemins
	part({ Name = "PathEast", Size = Vector3.new(200, 0.2, 12), Position = Vector3.new(100, 0.1, 0), Color = Color3.fromRGB(220, 200, 150), Material = Enum.Material.Sand, Parent = map })
	part({ Name = "PathNorth", Size = Vector3.new(12, 0.2, 200), Position = Vector3.new(0, 0.1, -100), Color = Color3.fromRGB(220, 200, 150), Material = Enum.Material.Sand, Parent = map })

	-- village
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.Position = Vector3.new(0, 0.5, 15)
	spawn.Color = Color3.fromRGB(250, 230, 180)
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = map

	local center = part({ Name = "HealCenter", Size = Vector3.new(24, 12, 18), Position = Vector3.new(-30, 6, 20), Color = Color3.fromRGB(245, 160, 190), Material = Enum.Material.SmoothPlastic, Parent = map })
	part({ Name = "HealRoof", Size = Vector3.new(28, 2, 22), Position = Vector3.new(-30, 13, 20), Color = Color3.fromRGB(190, 60, 90), Parent = map })
	local desk = part({ Name = "HealStation", Size = Vector3.new(6, 3, 3), Position = Vector3.new(-30, 1.5, 8.5), Color = Color3.fromRGB(255, 255, 255), Material = Enum.Material.Neon, Parent = map })
	CollectionService:AddTag(desk, "HealStation")
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Soigner l'équipe"
	prompt.ObjectText = "Centre de soin"
	prompt.MaxActivationDistance = 10
	prompt.Parent = desk
	local _ = center

	-- Prairie (est)
	local prairie = Color3.fromRGB(70, 160, 60)
	for i = 0, 3 do
		for j = -1, 1, 2 do
			grass(map, "Prairie", Vector3.new(70 + i * 32, 0, j * 26), Vector3.new(26, 3, 22), prairie)
		end
	end

	-- Forêt (nord)
	local forest = Color3.fromRGB(40, 110, 55)
	torii(map, Vector3.new(0, 0, -40))
	torii(map, Vector3.new(0, 0, -110))
	for i = 0, 2 do
		for j = -1, 1, 2 do
			grass(map, "Foret", Vector3.new(j * 28, 0, -70 - i * 45), Vector3.new(26, 3, 30), forest)
		end
	end
	local rng = Random.new(42)
	for _ = 1, 45 do
		local x = rng:NextInteger(-150, 150)
		local z = rng:NextInteger(-200, -50)
		if math.abs(x) > 50 then
			tree(map, Vector3.new(x, 0, z), Color3.fromRGB(35, rng:NextInteger(95, 130), 50))
		end
	end
	-- cerisiers dans le village
	for _, p in { Vector3.new(25, 0, 30), Vector3.new(-55, 0, 45), Vector3.new(30, 0, -20), Vector3.new(-20, 0, -25) } do
		tree(map, p, Color3.fromRGB(250, 180, 205))
	end

	-- bordures invisibles
	for _, b in { { Vector3.new(0, 10, 210), Vector3.new(420, 20, 2) }, { Vector3.new(0, 10, -210), Vector3.new(420, 20, 2) }, { Vector3.new(210, 10, 0), Vector3.new(2, 20, 420) }, { Vector3.new(-210, 10, 0), Vector3.new(2, 20, 420) } } do
		part({ Name = "Border", Position = b[1], Size = b[2], Transparency = 1, Parent = map })
	end
end

return WorldBuilder
