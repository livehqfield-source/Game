--!strict
-- Shows a "+1" pop-up on screen when you pick up a coin.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local gui = Instance.new("ScreenGui")
gui.Name = "CoinPopup"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

Remotes.CoinCollected.OnClientEvent:Connect(function(amount: number)
	local label = Instance.new("TextLabel")
	label.Text = "+" .. amount
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 210, 60)
	label.TextStrokeTransparency = 0.4
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Size = UDim2.fromScale(0.12, 0.08)
	label.Position = UDim2.fromScale(0.5, 0.55)
	label.Parent = gui
	local tween = TweenService:Create(label, TweenInfo.new(0.8), { Position = UDim2.fromScale(0.5, 0.42), TextTransparency = 1, TextStrokeTransparency = 1 })
	tween:Play()
	tween.Completed:Wait()
	label:Destroy()
end)
