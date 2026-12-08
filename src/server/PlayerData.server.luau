--!strict
-- Leaderboard + saving: every player gets "Coins", loaded when they join and saved when they leave.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local store = DataStoreService:GetDataStore(Config.DataStoreName)
local loaded: { [Player]: boolean } = {}

local function key(player: Player): string
	return "u_" .. player.UserId
end

local function onJoin(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats" -- this exact name shows the Roblox leaderboard
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = stats
	stats.Parent = player

	local ok, data = pcall(function()
		return store:GetAsync(key(player))
	end)
	if ok then
		if type(data) == "table" and type(data.Coins) == "number" then
			coins.Value = data.Coins
		end
		loaded[player] = true
	else
		-- Don't save over real data we failed to read.
		warn("Could not load data for", player.Name, data)
	end
end

local function save(player: Player)
	if not loaded[player] then
		return
	end
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild("Coins") :: IntValue?
	if not coins then
		return
	end
	local ok, err = pcall(function()
		store:SetAsync(key(player), { Coins = coins.Value })
	end)
	if not ok then
		warn("Could not save data for", player.Name, err)
	end
end

Players.PlayerAdded:Connect(onJoin)
for _, p in Players:GetPlayers() do
	task.spawn(onJoin, p)
end
Players.PlayerRemoving:Connect(function(player)
	save(player)
	loaded[player] = nil
end)

-- Save everyone if the server shuts down.
game:BindToClose(function()
	for _, p in Players:GetPlayers() do
		task.spawn(save, p)
	end
	task.wait(2)
end)

-- Autosave every 2 minutes in case a server crashes.
task.spawn(function()
	while true do
		task.wait(120)
		for _, p in Players:GetPlayers() do
			task.spawn(save, p)
		end
	end
end)
