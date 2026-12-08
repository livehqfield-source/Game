--!strict
-- Spawns spinning coins around the map. Touching one gives coins (checked on the server, so it can't be cheated).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local folder = Instance.new("Folder")
folder.Name = "Coins"
folder.Parent = workspace

local function randomSpot(): Vector3
	local a = Config.SpawnArea
	local h = math.floor(a.Size / 2)
	return a.Center + Vector3.new(math.random(-h, h), 0, math.random(-h, h))
end

local function makeCoin()
	local coin = Instance.new("Part")
	coin.Name = "Coin"
	coin.Shape = Enum.PartType.Cylinder
	coin.Size = Vector3.new(0.4, 3, 3)
	coin.Color = Color3.fromRGB(255, 200, 40)
	coin.Material = Enum.Material.Neon
	coin.Anchored = true
	coin.CanCollide = false
	coin.CFrame = CFrame.new(randomSpot()) * CFrame.Angles(0, 0, math.rad(90))
	coin.Parent = folder

	local taken = false
	coin.Touched:Connect(function(hit)
		if taken then
			return
		end
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end
		local stats = player:FindFirstChild("leaderstats")
		local coins = stats and stats:FindFirstChild("Coins") :: IntValue?
		if not coins then
			return
		end
		taken = true
		coins.Value += Config.CoinValue
		Remotes.CoinCollected:FireClient(player, Config.CoinValue)
		coin:Destroy()
		task.delay(Config.CoinRespawnSeconds, makeCoin)
	end)
end

for _ = 1, Config.CoinCount do
	makeCoin()
end

-- Spin all coins (one loop for all coins is cheaper than one per coin).
task.spawn(function()
	while true do
		local dt = task.wait()
		for _, c in folder:GetChildren() do
			if c:IsA("BasePart") then
				c.CFrame *= CFrame.Angles(math.rad(120) * dt, 0, 0)
			end
		end
	end
end)
