--!strict
-- Shoot button (mouse + touch). Asks the server to shoot; the server enforces
-- fire rate and ammo, raycasts, and applies damage. The client never sends
-- damage, aim direction, or ammo numbers.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local player: Player = Players.LocalPlayer
local shootRemote: RemoteEvent = Remotes.Shoot

local gui = Instance.new("ScreenGui")
gui.Name = "GunHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 10
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Name = "Shoot"
button.Text = "SHOOT"
button.Font = Enum.Font.GothamBold
button.TextScaled = true
button.TextColor3 = Color3.new(1, 1, 1)
button.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
button.BackgroundTransparency = 0.2
button.Size = UDim2.fromScale(0.18, 0.09)
button.Position = UDim2.fromScale(0.88, 0.88)
button.AnchorPoint = Vector2.new(1, 1)
button.Parent = gui

-- Client-side debounce so we don't spam requests faster than the server allows.
-- The server is authoritative; this only reduces noise.
local lastPress: number = 0
local CLIENT_DEBOUNCE: number = 0.1

button.MouseButton1Click:Connect(function()
	local now = os.clock()
	if now - lastPress < CLIENT_DEBOUNCE then
		return
	end
	lastPress = now
	shootRemote:FireServer()
end)