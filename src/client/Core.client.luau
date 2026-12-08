--!strict
-- Client side of the Core (step 5).
-- - PC: hold the E key to plant (attacker carrier) or defuse (defender).
-- - Mobile: hold the on-screen button.
-- The server is authoritative; this only handles input + a local progress bar.
local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local CORE = Config.Core
local PLANT_SECONDS = CORE.PlantSeconds
local DEFUSE_SECONDS = CORE.DefuseSeconds

local plantCoreRemote = Remotes.PlantCore
local defuseCoreRemote = Remotes.DefuseCore
local coreStateRemote = Remotes.CoreState

local player = Players.LocalPlayer
local CORE_SITE_TAG = "CoreSite"

local coreCarrierId = 0
local corePlanted = false
local coreSite = ""
local coreFuseEnd = 0

local holdAction = ""
local holdStart = 0
local holdSite = ""

local gui = Instance.new("ScreenGui")
gui.Name = "CoreUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Name = "CoreAction"
button.Text = ""
button.Font = Enum.Font.GothamBold
button.TextScaled = true
button.TextColor3 = Color3.new(1, 1, 1)
button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
button.BackgroundTransparency = 0.3
button.Size = UDim2.fromScale(0.14, 0.075)
button.Position = UDim2.fromScale(0.5, 0.88)
button.AnchorPoint = Vector2.new(0.5, 1)
button.Visible = false
button.Parent = gui

local progress = Instance.new("Frame")
progress.Name = "Progress"
progress.Size = UDim2.new(0, 0, 1, 0)
progress.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
progress.BorderSizePixel = 0
progress.Parent = button

local label = Instance.new("TextLabel")
label.Name = "Timer"
label.Text = ""
label.Font = Enum.Font.GothamBold
label.TextScaled = true
label.TextColor3 = Color3.new(1, 1, 1)
label.BackgroundTransparency = 1
label.Size = UDim2.fromScale(1, 1)
label.Position = UDim2.fromScale(0, -0.35)
label.Parent = button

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

local function distanceToNearestSite()
	local char = player.Character
	if not char then
		return math.huge
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then
		return math.huge
	end
	local best = math.huge
	for _, p in ipairs(getSiteParts()) do
		local d = (root.Position - p.Position).Magnitude
		if d < best then
			best = d
		end
	end
	return best
end

local function isCarrier()
	return coreCarrierId == player.UserId
end

local function isDefender()
	local team = player.Team
	return team and team.Name == "Defenders"
end

local function isAttacker()
	local team = player.Team
	return team and team.Name == "Attackers"
end

local function roundActive()
	return workspace:GetAttribute("RoundPhase") == "Round"
end

local function updateButton()
	local char = player.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then
		button.Visible = false
		return
	end

	if not roundActive() then
		button.Visible = false
		return
	end

	local dist = distanceToNearestSite()
	local nearSite = dist <= 18

	if corePlanted and coreSite ~= "" then
		if isDefender() and nearSite then
			button.Text = "DEFUSE"
			button.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
			progress.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
			button.Visible = true
			return
		end
	elseif isCarrier() and not corePlanted then
		if nearSite then
			button.Text = "PLANT"
			button.BackgroundColor3 = Color3.fromRGB(60, 170, 60)
			progress.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
			button.Visible = true
			return
		end
	end

	button.Visible = false
end

local function startHold(action, site)
	if holdAction ~= "" then
		return
	end
	holdAction = action
	holdStart = os.clock()
	holdSite = site
	if action == "plant" then
		plantCoreRemote:FireServer("start", site)
	else
		defuseCoreRemote:FireServer("start")
	end
	updateButton()
end

local function stopHold()
	if holdAction == "" then
		return
	end
	if holdAction == "plant" then
		plantCoreRemote:FireServer("stop", holdSite)
	else
		defuseCoreRemote:FireServer("stop")
	end
	holdAction = ""
	holdStart = 0
	holdSite = ""
	updateButton()
end

ContextActionService:BindAction("CoreAction", function(actionName, inputState, inputObject)
	if inputState == Enum.UserInputState.Begin then
		local site = holdSite ~= "" and holdSite or "A"
		startHold(holdAction == "defuse" and "defuse" or "plant", site)
	elseif inputState == Enum.UserInputState.End then
		stopHold()
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.E)

button.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		local site = holdSite ~= "" and holdSite or "A"
		local action = (corePlanted and coreSite ~= "") and "defuse" or "plant"
		startHold(action, site)
	end
end)

button.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		stopHold()
	end
end)

coreStateRemote.OnClientEvent:Connect(function(state)
	coreCarrierId = state.Carrier
	corePlanted = state.Planted
	coreSite = state.Site
	coreFuseEnd = state.FuseEnd
	updateButton()
end)

RunService.RenderStepped:Connect(function()
	if holdAction ~= "" and holdStart > 0 then
		local elapsed = os.clock() - holdStart
		local required = holdAction == "plant" and PLANT_SECONDS or DEFUSE_SECONDS
		local pct = math.clamp(elapsed / required, 0, 1)
		progress.Size = UDim2.new(pct, 0, 1, 0)
		button.Text = (holdAction == "plant" and "PLANTING..." or "DEFUSING...") .. " " .. math.floor((1 - pct) * 10) / 10
	else
		progress.Size = UDim2.new(0, 0, 1, 0)
		updateButton()
	end

	if corePlanted and coreFuseEnd > 0 then
		local remaining = math.floor(coreFuseEnd - os.clock() + 0.5)
		if remaining > 0 then
			label.Text = "FUSE: " .. remaining .. "s"
		else
			label.Text = "FUSE: 0s"
		end
	else
		label.Text = ""
	end
end)

player.CharacterAdded:Connect(function()
	updateButton()
end)