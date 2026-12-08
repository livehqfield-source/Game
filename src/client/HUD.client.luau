--!strict
-- HUD client (step 8). Displays health, ammo, round timer, score, kill feed,
-- and "Core planted" alert. All UI uses Scale sizes for phone compatibility.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local hudStateRemote = Remotes.HUDState
local creditUpdateRemote = Remotes.CreditUpdate
local roundStateRemote = Remotes.RoundState

local player = Players.LocalPlayer

local health = 100
local maxHealth = 100
local ammo = 30
local reserveAmmo = 999
local roundPhase = "Intermission"
local roundTimeLeft = 0
local attackerScore = 0
local defenderScore = 0
local killFeed = {}

local gui = Instance.new("ScreenGui")
gui.Name = "HUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local healthBarBg = Instance.new("Frame")
healthBarBg.Name = "HealthBarBg"
healthBarBg.Size = UDim2.new(Config.HUD.HealthBarWidth, 0, Config.HUD.HealthBarHeight, 0)
healthBarBg.Position = UDim2.fromScale(0.02, 0.02)
healthBarBg.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
healthBarBg.BackgroundTransparency = 0.3
healthBarBg.Parent = gui

local healthBar = Instance.new("Frame")
healthBar.Name = "HealthBar"
healthBar.Size = UDim2.new(1, 0, 1, 0)
healthBar.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
healthBar.BorderSizePixel = 0
healthBar.Parent = healthBarBg

local ammoBarBg = Instance.new("Frame")
ammoBarBg.Name = "AmmoBarBg"
ammoBarBg.Size = UDim2.new(Config.HUD.AmmoBarWidth, 0, Config.HUD.AmmoBarHeight, 0)
ammoBarBg.Position = UDim2.fromScale(0.98 - Config.HUD.AmmoBarWidth, 0.02)
ammoBarBg.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ammoBarBg.BackgroundTransparency = 0.3
ammoBarBg.Parent = gui

local ammoBar = Instance.new("Frame")
ammoBar.Name = "AmmoBar"
ammoBar.Size = UDim2.new(1, 0, 1, 0)
ammoBar.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
ammoBar.BorderSizePixel = 0
ammoBar.Parent = ammoBarBg

local scoreLabel = Instance.new("TextLabel")
scoreLabel.Name = "ScoreLabel"
scoreLabel.Size = UDim2.new(0.6, 0, 0.05, 0)
scoreLabel.Position = UDim2.fromScale(0.2, 0.02)
scoreLabel.BackgroundTransparency = 1
scoreLabel.Font = Enum.Font.GothamBold
scoreLabel.TextScaled = true
scoreLabel.TextColor3 = Color3.new(1, 1, 1)
scoreLabel.Text = "Attackers: 0  |  Defenders: 0"
scoreLabel.Parent = gui

local roundTimerLabel = Instance.new("TextLabel")
roundTimerLabel.Name = "RoundTimer"
roundTimerLabel.Size = UDim2.new(0.4, 0, 0.06, 0)
roundTimerLabel.Position = UDim2.fromScale(0.3, 0.03)
roundTimerLabel.BackgroundTransparency = 1
roundTimerLabel.Font = Enum.Font.GothamBold
roundTimerLabel.TextScaled = true
roundTimerLabel.TextColor3 = Color3.new(1, 1, 1)
roundTimerLabel.Text = "Round: 100"
roundTimerLabel.Parent = gui

local killFeedFrame = Instance.new("Frame")
killFeedFrame.Name = "KillFeed"
killFeedFrame.Size = UDim2.new(0.8, 0, 0.15, 0)
killFeedFrame.Position = UDim2.fromScale(0.1, 0.85)
killFeedFrame.BackgroundTransparency = 1
killFeedFrame.Parent = gui

local function updateHealthBar()
	local healthPct = math.clamp(health / maxHealth, 0, 1)
	healthBar.Size = UDim2.new(healthPct, 0, 1, 0)
	healthBar.BackgroundColor3 = healthPct > 0.25
		and Color3.fromRGB(100, 255, 100)
		or Color3.fromRGB(255, 50, 50)
end

local function updateAmmoBar()
	local total = math.max(1, ammo + reserveAmmo)
	local ammoPct = math.clamp(ammo / total, 0, 1)
	ammoBar.Size = UDim2.new(ammoPct, 0, 1, 0)
	ammoBar.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
end

local function updateScoreDisplay()

local function addKillFeed(killer: string, victim: string, weapon: string?)
	local entry = Instance.new("TextLabel")
	entry.Size = UDim2.new(1, 0, 0, 20)
	entry.BackgroundTransparency = 1
	entry.Font = Enum.Font.GothamBold
	entry.TextScaled = true
	entry.TextColor3 = Color3.new(1, 1, 1)
	
	local weaponText = weapon and " (" .. weapon .. ")" or ""
	entry.Text = killer .. " killed " .. victim .. weaponText
	entry.Parent = killFeedFrame
	
	table.insert(killFeed, {entry, os.clock() + Config.HUD.KillFeedDuration})
end

hudStateRemote.OnClientEvent:Connect(function(state)
	health = state.Health or 100
	maxHealth = state.MaxHealth or 100
	ammo = state.Ammo or 30
	reserveAmmo = state.ReserveAmmo or 999
	roundPhase = state.Phase or "Intermission"
	roundTimeLeft = state.TimeLeft or 0
	attackerScore = state.AttackerScore or 0
	defenderScore = state.DefenderScore or 0
	
	updateHealthBar()
	updateAmmoBar()
	updateScoreDisplay()
end)

creditUpdateRemote.OnClientEvent:Connect(function(amount) end)

roundTimerLabel.Text = string.format("%02i:%02i", 
    math.floor(roundTimeLeft / 60), 
    roundTimeLeft % 60)
	scoreLabel.Text = "Attackers: " .. tostring(attackerScore) .. "  |  Defenders: " .. tostring(defenderScore)
end

RunService.RenderStepped:Connect(function()
	if roundPhase == "Round" or roundPhase == "Buy" then
		local displayTime = math.max(0, math.floor(roundTimeLeft + 0.5))
		local minutes = math.floor(displayTime / 60)
		local seconds = displayTime % 60
		roundTimerLabel.Text = string.format("%02i:%02i", minutes, seconds)
		
		if displayTime <= 10 then
			roundTimerLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
		else
			roundTimerLabel.TextColor3 = Color3.new(1, 1, 1)
		end
	end
	
	-- Process kill feed cleanup.
	local now = os.clock()
	local recent = {}
	for _, data in ipairs(killFeed) do
		if data[2] > now and data[1]:IsA("TextLabel") and data[1].Parent then
			table.insert(recent, data)
		end
	end
	killFeed = recent
	
	-- Rebuild kill feed with only recent entries.
	for i, child in ipairs(killFeedFrame:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	for _, data in ipairs(killFeed) do
		local entry = Instance.new("TextLabel")
		entry.Size = UDim2.new(1, 0, 0, 20)
		entry.BackgroundTransparency = 1
		entry.Font = Enum.Font.GothamBold
		entry.TextScaled = true
		entry.TextColor3 = Color3.new(1, 1, 1)
		entry.Text = data[1].Text
		entry.Parent = killFeedFrame
	end
end)

player.CharacterAdded:Connect(function()
	updateHealthBar()
	updateAmmoBar()
	updateScoreDisplay()
end)