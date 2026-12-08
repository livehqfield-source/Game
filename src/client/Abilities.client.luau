--!strict
-- Abilities client (step 7). Handles ability activation input (E + touch buttons)
-- and shows cooldown timers. Server is authoritative; this only sends requests
-- and displays local feedback.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local ABILITIES = Config.Abilities
local ability1Remote = Remotes.Ability1
local ability2Remote = Remotes.Ability2

local player = Players.LocalPlayer

-- GUI for ability cooldowns.
local gui = Instance.new("ScreenGui")
gui.Name = "AbilitiesUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 40
gui.Parent = player:WaitForChild("PlayerGui")

local ability1Button = Instance.new("TextButton")
ability1Button.Name = "Ability1"
ability1Button.Size = UDim2.new(0.1, 0, 0.1, 0)
ability1Button.Position = UDim2.new(0.05, 0, 0.85, 0)
ability1Button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ability1Button.BackgroundTransparency = 0.3
ability1Button.Text = "Smoke"
ability1Button.Font = Enum.Font.GothamBold
ability1Button.TextScaled = true
ability1Button.TextColor3 = Color3.new(1, 1, 1)
ability1Button.Visible = false
ability1Button.Parent = gui

local ability2Button = Instance.new("TextButton")
ability2Button.Name = "Ability2"
ability2Button.Size = UDim2.new(0.1, 0, 0.1, 0)
ability2Button.Position = UDim2.new(0.18, 0, 0.85, 0)
ability2Button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ability2Button.BackgroundTransparency = 0.3
ability2Button.Text = "Dash"
ability2Button.Font = Enum.Font.GothamBold
ability2Button.TextScaled = true
ability2Button.TextColor3 = Color3.new(1, 1, 1)
ability2Button.Visible = false
ability2Button.Parent = gui

local ability1Cooldown = Instance.new("Frame")
ability1Cooldown.Name = "Cooldown"
ability1Cooldown.Size = UDim2.new(1, 0, 1, 0)
ability1Cooldown.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
ability1Cooldown.BorderSizePixel = 0
ability1Cooldown.Visible = false
ability1Cooldown.Parent = ability1Button

local ability2Cooldown = Instance.new("Frame")
ability2Cooldown.Name = "Cooldown"
ability2Cooldown.Size = UDim2.new(1, 0, 1, 0)
ability2Cooldown.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
ability2Cooldown.BorderSizePixel = 0
ability2Cooldown.Visible = false
ability2Cooldown.Parent = ability2Button

-- Per-ability state for local cooldown display.
local localState = {
	ability1CooldownEnd = 0,
	ability2CooldownEnd = 0,
}

-- Update local cooldown bars.
local function updateCooldowns()
	if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
		return
	end
	
	local now = os.clock()
	
	-- Ability 1.
	if localState.ability1CooldownEnd > now then
		ability1Button.Visible = true
		ability1Cooldown.Visible = true
		local pct = (localState.ability1CooldownEnd - now) / ABILITIES.Ability1.CooldownSeconds
		ability1Cooldown.Size = UDim2.new(math.clamp(1 - pct, 0, 1), 0, 1, 0)
	else
		ability1Button.Visible = false
		ability1Cooldown.Visible = false
	end
	
	-- Ability 2.
	if localState.ability2CooldownEnd > now then
		ability2Button.Visible = true
		ability2Cooldown.Visible = true
		local pct = (localState.ability2CooldownEnd - now) / ABILITIES.Ability2.CooldownSeconds
		ability2Cooldown.Size = UDim2.new(math.clamp(1 - pct, 0, 1), 0, 1, 0)
	else
		ability2Button.Visible = false
		ability2Cooldown.Visible = false
	end
end

-- E key (PC) and gamepad.
ContextActionService:BindAction("Ability1", function(actionName, inputState, inputObject)
	if inputState == Enum.UserInputState.Begin then
		ability1Remote:FireServer()
	end
end, false, Enum.KeyCode.E)

ContextActionService:BindAction("Ability2", function(actionName, inputState, inputObject)
	if inputState == Enum.UserInputState.Begin then
		ability2Remote:FireServer()
	end
end, false, Enum.KeyCode.LeftBumper) -- LB / L1

-- Touch buttons.
ability1Button.MouseButton1Click:Connect(function()
	ability1Remote:FireServer()
end)

ability2Button.MouseButton1Click:Connect(function()
	ability2Remote:FireServer()
end)

-- Listen to server state broadcasts.
ability1Remote.OnClientEvent:Connect(function(state)
	localState.ability1CooldownEnd = state.CooldownEnd
	updateCooldowns()
end)

ability2Remote.OnClientEvent:Connect(function(state)
	localState.ability2CooldownEnd = state.CooldownEnd
	updateCooldowns()
end)

-- Sync initial state on spawn.
player.CharacterAdded:Connect(function()
	updateCooldowns()
end)