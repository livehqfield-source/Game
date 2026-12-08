--!strict
-- Builds the HQ Strike arena from parts when the server starts.
-- Two team spawns (attacker orange, defender teal), two core sites (A and B)
-- on the defender half, a middle area, outer walls and cover.
-- Teams, guns and rounds are added in later steps.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local CORE_SITE_TAG = "CoreSite"
local SITE_SIZE = 26
local PAD_THICKNESS = 0.2

local FLOOR_COLOR = Color3.fromRGB(170, 170, 170)
local WALL_COLOR = Color3.fromRGB(115, 115, 115)
local ATTACKER_COLOR = Color3.fromRGB(235, 145, 60) -- orange
local DEFENDER_COLOR = Color3.fromRGB(60, 170, 160) -- teal
local SITE_A_COLOR = Color3.fromRGB(225, 205, 100)
local SITE_B_COLOR = Color3.fromRGB(100, 165, 220)
local WOOD_COLOR = Color3.fromRGB(160, 110, 70)
local METAL_COLOR = Color3.fromRGB(140, 140, 150)

local mapWidth = Config.MapWidth
local mapDepth = Config.MapDepth
local wallHeight = Config.WallHeight
local halfX = mapWidth / 2
local halfZ = mapDepth / 2
local floorTop = 0.5 -- main floor is 1 stud thick, top surface at 0.5

-- Remove the default baseplate/spawn so our map is the only ground.
local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then
	baseplate:Destroy()
end
for _, child in ipairs(workspace:GetChildren()) do
	if child:IsA("SpawnLocation") then
		child:Destroy()
	end
end

local Map = Instance.new("Folder")
Map.Name = "Map"
Map.Parent = workspace

local function part(name: string, cframe: CFrame, size: Vector3, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CFrame = cframe
	p.Size = size
	p.Color = color
	p.Material = material
	p.Parent = Map
	return p
end

-- Cover: crates and low walls spread around both sites and the middle.
-- 4-stud-high crates can be jumped over; 6-stud-high walls/crates cannot.
local coverIndex = 0

local function addCover(name: string, position: Vector3, size: Vector3, color: Color3, material: Enum.Material)
	coverIndex += 1
	part(name .. coverIndex, CFrame.new(position), size, color, material)
end

local function crate(position: Vector3)
	addCover("JumpCrate", position, Vector3.new(4, 4, 4), WOOD_COLOR, Enum.Material.Wood)
end

local function tallCover(name: string, position: Vector3, size: Vector3, material: Enum.Material)
	addCover(name, position, size, METAL_COLOR, material)
end

-- Jumpable cover (4 studs high).
crate(Vector3.new(-30, 2.5, 0))
crate(Vector3.new(30, 2.5, 0))
crate(Vector3.new(0, 2.5, -12))
crate(Vector3.new(0, 2.5, 12))
crate(Vector3.new(-58, 2.5, -20))
crate(Vector3.new(58, 2.5, -20))
crate(Vector3.new(-30, 2.5, -32))
crate(Vector3.new(30, 2.5, -32))
crate(Vector3.new(-42, 2.5, 18))
crate(Vector3.new(42, 2.5, 18))

-- Unjumpable cover (6 studs high).
tallCover("SiteAWall", Vector3.new(-45, 3.5, -10), Vector3.new(10, 6, 2), Enum.Material.Metal)
tallCover("SiteBWall", Vector3.new(45, 3.5, -10), Vector3.new(10, 6, 2), Enum.Material.Metal)
tallCover("SiteATall", Vector3.new(-62, 3.5, -34), Vector3.new(6, 6, 6), Enum.Material.Wood)
tallCover("SiteBTall", Vector3.new(62, 3.5, -34), Vector3.new(6, 6, 6), Enum.Material.Wood)
tallCover("MidWall1", Vector3.new(-20, 3.5, 8), Vector3.new(8, 6, 2), Enum.Material.Metal)
tallCover("MidWall2", Vector3.new(20, 3.5, -10), Vector3.new(8, 6, 2), Enum.Material.Metal)
tallCover("MidTall", Vector3.new(0, 3.5, -6), Vector3.new(6, 6, 6), Enum.Material.Metal)

-- Main floor.
part("Floor", CFrame.new(0, -0.5, 0), Vector3.new(mapWidth, 1, mapDepth), FLOOR_COLOR, Enum.Material.Concrete)

-- Outer walls around the edge, wallHeight studs high, so players can't fall off.
local wallY = floorTop + wallHeight / 2
part("WallNorth", CFrame.new(0, wallY, -(halfZ + 2)), Vector3.new(mapWidth + 8, wallHeight, 4), WALL_COLOR, Enum.Material.Concrete)
part("WallSouth", CFrame.new(0, wallY, halfZ + 2), Vector3.new(mapWidth + 8, wallHeight, 4), WALL_COLOR, Enum.Material.Concrete)
part("WallWest", CFrame.new(-(halfX + 2), wallY, 0), Vector3.new(4, wallHeight, mapDepth + 8), WALL_COLOR, Enum.Material.Concrete)
part("WallEast", CFrame.new(halfX + 2, wallY, 0), Vector3.new(4, wallHeight, mapDepth + 8), WALL_COLOR, Enum.Material.Concrete)

-- Team spawn pads with 5 spawn locations each.
part("AttackerSpawnFloor", CFrame.new(0, floorTop, 45), Vector3.new(120, PAD_THICKNESS, 30), ATTACKER_COLOR, Enum.Material.Concrete)
part("DefenderSpawnFloor", CFrame.new(0, floorTop, -45), Vector3.new(120, PAD_THICKNESS, 30), DEFENDER_COLOR, Enum.Material.Concrete)

local spawnX = {-40, -20, 0, 20, 40}
local padY = floorTop + PAD_THICKNESS + 0.3
for _, x in ipairs(spawnX) do
	local s = Instance.new("SpawnLocation")
	s.Name = "AttackerSpawn" .. x
	s.Anchored = true
	s.CFrame = CFrame.new(x, padY, 45)
	s.Size = Vector3.new(6, 0.6, 6)
	s.BrickColor = BrickColor.new("Bright orange")
	s.Parent = Map
end
for _, x in ipairs(spawnX) do
	local s = Instance.new("SpawnLocation")
	s.Name = "DefenderSpawn" .. x
	s.Anchored = true
	s.CFrame = CFrame.new(x, padY, -45)
	s.Size = Vector3.new(6, 0.6, 6)
	s.BrickColor = BrickColor.new("Teal")
	s.Parent = Map
end

-- Core sites A and B on the defender half: coloured square floors with a
-- floating letter above. Tagged so later steps (plant/defuse) can find them.
local function makeSite(centerX: number, centerZ: number, letter: string, color: Color3)
	local floor = part("Site" .. letter .. "Floor", CFrame.new(centerX, floorTop, centerZ), Vector3.new(SITE_SIZE, PAD_THICKNESS, SITE_SIZE), color, Enum.Material.Concrete)
	CollectionService:AddTag(floor, CORE_SITE_TAG)
	floor:SetAttribute("SiteName", letter)

	local sign = Instance.new("Part")
	sign.Name = "Site" .. letter .. "Sign"
	sign.Anchored = true
	sign.CanCollide = false
	sign.Size = Vector3.new(1, 1, 1)
	sign.Transparency = 1
	sign.CFrame = CFrame.new(centerX, floorTop + 11, centerZ)
	sign.Parent = Map

	local billboard = Instance.new("BillboardGui")
	billboard.Name = letter
	billboard.Adornee = sign
	billboard.Size = UDim2.new(0, 16, 0, 16)
	billboard.StudsOffset = Vector3.new(0, 0, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = sign

	local label = Instance.new("TextLabel")
	label.Name = "Letter"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = letter
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = billboard
end

makeSite(-45, -20, "A", SITE_A_COLOR)
makeSite(45, -20, "B", SITE_B_COLOR)