--!strict
-- The Core (step 5). One random Attacker carries the Core each round.
-- Hold E (or touch button) for Core.PlantSeconds inside a CoreSite to plant.
-- Defenders hold E for Core.DefuseSeconds to defuse. After planting, a
-- Core.FuseSeconds fuse runs; if it expires, Attackers win the round.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local CORE = Config.Core
local PLANT_SECONDS = CORE.PlantSeconds
local DEFUSE_SECONDS = CORE.DefuseSeconds
local FUSE_SECONDS = CORE.FuseSeconds

local plantCoreRemote = Remotes.PlantCore
local defuseCoreRemote = Remotes.DefuseCore
local coreStateRemote = Remotes.CoreState

local CORE_SITE_TAG = "CoreSite"

local coreCarrier = nil
local corePlanted = false
local coreSite = nil
local coreFuseEnd = 0
local coreForcedWinner = nil

local planting = {}
local defusing = {}

local corePart = nil
local coreWeld = nil

local function getTeam(name)
	local ts = game:GetService("Teams")
	return ts:FindFirstChild(name)
end

local function getSiteParts()
	local parts = {}
	for _, p in ipairs(CollectionService:GetTagged(CORE_SITE_TAG)) do
		if p:IsA("BasePart") then
			table.insert(parts, p)
		end
	end
	return parts
end

local function getSiteCenter(siteName)
	for _, p in ipairs(getSiteParts()) do
		if p:GetAttribute("SiteName") == siteName then
			return p.Position
		end
	end
	return nil
end

local function isPlayerInSite(player, siteName)
	local center = getSiteCenter(siteName)
	if not center then
		return false
	end
	local char = player.Character
	if not char then
		return false
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end
	return (root.Position - center).Magnitude <= 16
end

local function getAliveAttackers()
	local team = getTeam("Attackers")
	local alive = {}
	if not team then
		return alive
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Team == team then
			local char = p.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				table.insert(alive, p)
			end
		end
	end
	return alive
end

local function broadcastState()
	coreStateRemote:FireAllClients({
		Carrier = coreCarrier and coreCarrier.UserId or 0,
		Planted = corePlanted,
		Site = coreSite or "",
		FuseEnd = coreFuseEnd,
		PlantSeconds = PLANT_SECONDS,
		DefuseSeconds = DEFUSE_SECONDS,
	})
end

local function createCorePart()
	local p = Instance.new("Part")
	p.Name = "Core"
	p.Anchored = true
	p.CanCollide = false
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(2, 2, 2)
	p.Color = Color3.fromRGB(255, 200, 0)
	p.Material = Enum.Material.Neon
	p.Parent = workspace
	return p
end

local function updateCoreVisual()
	if not corePart then
		corePart = createCorePart()
	end

	if coreCarrier then
		local char = coreCarrier.Character
		if char then
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				if coreWeld then
					coreWeld:Destroy()
					coreWeld = nil
				end
				corePart.Anchored = false
				coreWeld = Instance.new("Weld")
				coreWeld.Part0 = corePart
				coreWeld.Part1 = root
				coreWeld.C0 = CFrame.new(0, 2, 0)
				coreWeld.Parent = corePart
				corePart.CFrame = root.CFrame * CFrame.new(0, 2, 0)
			end
		end
	elseif corePlanted and coreSite then
		if coreWeld then
			coreWeld:Destroy()
			coreWeld = nil
		end
		corePart.Anchored = true
		local center = getSiteCenter(coreSite)
		if center then
			corePart.CFrame = CFrame.new(center.X, center.Y + 3, center.Z)
		end
	else
		if coreWeld then
			coreWeld:Destroy()
			coreWeld = nil
		end
		corePart.Anchored = true
		corePart.CFrame = CFrame.new(0, -100, 0)
	end
end

local function clearCore()
	coreCarrier = nil
	corePlanted = false
	coreSite = nil
	coreFuseEnd = 0
	coreForcedWinner = nil
	workspace:SetAttribute("CoreCarrier", 0)
	workspace:SetAttribute("CorePlanted", false)
	workspace:SetAttribute("CoreSite", "")
	workspace:SetAttribute("CoreFuseEnd", 0)
	workspace:SetAttribute("CoreForcedWinner", "")
	updateCoreVisual()
	broadcastState()
end

local function pickCarrier()
	local attackers = getAliveAttackers()
	if #attackers == 0 then
		coreCarrier = nil
	else
		coreCarrier = attackers[math.random(1, #attackers)]
	end
	workspace:SetAttribute("CoreCarrier", coreCarrier and coreCarrier.UserId or 0)
	updateCoreVisual()
	broadcastState()
end

local function cancelPlant(player)
	local data = planting[player]
	if not data then
		return
	end
	if data.thread then
		task.cancel(data.thread)
	end
	planting[player] = nil
end

local function cancelDefuse(player)
	local data = defusing[player]
	if not data then
		return
	end
	if data.thread then
		task.cancel(data.thread)
	end
	defusing[player] = nil
end

local function completePlant(player, siteName)
	cancelPlant(player)
	corePlanted = true
	coreSite = siteName
	coreFuseEnd = os.clock() + FUSE_SECONDS
	coreCarrier = nil
	workspace:SetAttribute("CorePlanted", true)
	workspace:SetAttribute("CoreSite", siteName)
	workspace:SetAttribute("CoreFuseEnd", coreFuseEnd)
	workspace:SetAttribute("CoreCarrier", 0)
	updateCoreVisual()
	broadcastState()
end

local function completeDefuse(player)
	cancelDefuse(player)
	corePlanted = false
	coreSite = nil
	coreFuseEnd = 0
	coreForcedWinner = "Defenders"
	coreCarrier = nil
	workspace:SetAttribute("CorePlanted", false)
	workspace:SetAttribute("CoreSite", "")
	workspace:SetAttribute("CoreFuseEnd", 0)
	workspace:SetAttribute("CoreCarrier", 0)
	workspace:SetAttribute("CoreForcedWinner", "Defenders")
	updateCoreVisual()
	broadcastState()
end

local function plantLoop(player, siteName)
	local data = planting[player]
	if not data then
		return
	end
	local start = data.startTime
	while true do
		task.wait(0.1)
		local current = planting[player]
		if not current then
			return
		end
		if workspace:GetAttribute("RoundPhase") ~= "Round" then
			cancelPlant(player)
			return
		end
		if not isPlayerInSite(player, siteName) then
			cancelPlant(player)
			return
		end
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			cancelPlant(player)
			if coreCarrier == player then
				task.delay(0.5, pickCarrier)
			end
			return
		end
		if os.clock() - start >= PLANT_SECONDS then
			completePlant(player, siteName)
			return
		end
	end
end

local function defuseLoop(player)
	local data = defusing[player]
	if not data then
		return
	end
	local start = data.startTime
	while true do
		task.wait(0.1)
		local current = defusing[player]
		if not current then
			return
		end
		if workspace:GetAttribute("RoundPhase") ~= "Round" then
			cancelDefuse(player)
			return
		end
		if not corePlanted or not coreSite then
			cancelDefuse(player)
			return
		end
		if not isPlayerInSite(player, coreSite) then
			cancelDefuse(player)
			return
		end
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			cancelDefuse(player)
			return
		end
		if os.clock() - start >= DEFUSE_SECONDS then
			completeDefuse(player)
			return
		end
	end
end

plantCoreRemote.OnServerEvent:Connect(function(player, action, siteName)
	if action == "start" then
		if corePlanted then
			return
		end
		if coreCarrier ~= player then
			return
		end
		if workspace:GetAttribute("RoundPhase") ~= "Round" then
			return
		end
		if siteName ~= "A" and siteName ~= "B" then
			return
		end
		if not isPlayerInSite(player, siteName) then
			return
		end
		cancelPlant(player)
		planting[player] = {
			startTime = os.clock(),
			holdSeconds = PLANT_SECONDS,
			siteName = siteName,
			thread = nil,
		}
		planting[player].thread = task.spawn(function()
			plantLoop(player, siteName)
		end)
	elseif action == "stop" then
		local data = planting[player]
		if data and os.clock() - data.startTime >= PLANT_SECONDS then
			completePlant(player, data.siteName)
		else
			cancelPlant(player)
		end
	end
end)

defuseCoreRemote.OnServerEvent:Connect(function(player, action)
	if action == "start" then
		if not corePlanted or not coreSite then
			return
		end
		local team = getTeam("Defenders")
		if not team or player.Team ~= team then
			return
		end
		if workspace:GetAttribute("RoundPhase") ~= "Round" then
			return
		end
		if not isPlayerInSite(player, coreSite) then
			return
		end
		cancelDefuse(player)
		defusing[player] = {
			startTime = os.clock(),
			holdSeconds = DEFUSE_SECONDS,
			thread = nil,
		}
		defusing[player].thread = task.spawn(function()
			defuseLoop(player)
		end)
	elseif action == "stop" then
		local data = defusing[player]
		if data and os.clock() - data.startTime >= DEFUSE_SECONDS then
			completeDefuse(player)
		else
			cancelDefuse(player)
		end
	end
end)

local function connectPlayerLifecycle(player)
	player.CharacterAdded:Connect(function()
		local char = player.Character
		local hum = char:WaitForChild("Humanoid")
		hum.Died:Connect(function()
			cancelPlant(player)
			cancelDefuse(player)
			if coreCarrier == player then
				task.delay(0.5, pickCarrier)
			end
		end)
	end)
end

Players.PlayerAdded:Connect(connectPlayerLifecycle)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(connectPlayerLifecycle, p)
end

Players.PlayerRemoving:Connect(function(player)
	cancelPlant(player)
	cancelDefuse(player)
	if coreCarrier == player then
		coreCarrier = nil
		workspace:SetAttribute("CoreCarrier", 0)
		updateCoreVisual()
		broadcastState()
		task.delay(0.5, pickCarrier)
	end
end)

local lastPhase = ""
task.spawn(function()
	while true do
		task.wait(0.3)
		local phase = workspace:GetAttribute("RoundPhase")
		if phase ~= lastPhase then
			if phase == "Buy" then
				clearCore()
				task.delay(0.5, pickCarrier)
			elseif phase == "Round" then
				if not coreCarrier then
					pickCarrier()
				end
			elseif phase == "RoundEnd" then
				for p in pairs(planting) do
					cancelPlant(p)
				end
				for p in pairs(defusing) do
					cancelDefuse(p)
				end
			elseif phase == "MatchEnd" then
				clearCore()
			end
			lastPhase = phase
		end
	end
end)