--!strict
-- Buy menu client (step 6). Shows during the buy phase: credits, shop items
-- (4 guns + light armor), and buy buttons. The server validates all purchases.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local buyItemRemote = Remotes.BuyItem
local creditUpdateRemote = Remotes.CreditUpdate
local roundStateRemote = Remotes.RoundState

local player = Players.LocalPlayer

local credits = 0

-- GUI.
local gui = Instance.new("ScreenGui")
gui.Name = "BuyMenu"
gui.ResetOnSpawn = false
gui.DisplayOrder = 30
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Name = "BuyFrame"
frame.Size = UDim2.fromScale(0.6, 0.7)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.BackgroundTransparency = 0.2
frame.BorderSizePixel = 0
frame.Visible = false
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Text = "BUY MENU"
title.Font = Enum.Font.GothamBlack
title.TextScaled = true
title.TextColor3 = Color3.new(1, 1, 1)
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, 0, 0.1, 0)
title.Position = UDim2.fromScale(0, 0)
title.Parent = frame

local creditsLabel = Instance.new("TextLabel")
creditsLabel.Name = "Credits"
creditsLabel.Text = "Credits: 0"
creditsLabel.Font = Enum.Font.GothamBold
creditsLabel.TextScaled = true
creditsLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
creditsLabel.BackgroundTransparency = 1
creditsLabel.Size = UDim2.new(1, 0, 0.08, 0)
creditsLabel.Position = UDim2.fromScale(0, 0.1)
creditsLabel.Parent = frame

-- Scrolling list of shop items.
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Items"
scroll.Size = UDim2.new(1, -20, 0.7, 0)
scroll.Position = UDim2.fromScale(0.5, 0.22)
scroll.AnchorPoint = Vector2.new(0.5, 0)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 6
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = frame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scroll

local function updateCreditsLabel()
	creditsLabel.Text = "Credits: " .. tostring(credits)
end

creditUpdateRemote.OnClientEvent:Connect(function(amount: number)
	credits = amount
	updateCreditsLabel()
end)

-- Show the menu only during buy phase.
roundStateRemote.OnClientEvent:Connect(function(state)
	frame.Visible = (state.Phase == "Buy")
end)

-- Build one row per shop item.
local function addItemRow(name: string, price: number, desc: string)
	local row = Instance.new("Frame")
	row.Name = name .. "Row"
	row.Size = UDim2.new(1, -16, 0, 50)
	row.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	row.BorderSizePixel = 0
	row.Parent = scroll

	local itemLabel = Instance.new("TextLabel")
	itemLabel.Name = "Name"
	itemLabel.Text = name .. " — " .. desc
	itemLabel.Font = Enum.Font.GothamBold
	itemLabel.TextScaled = true
	itemLabel.TextColor3 = Color3.new(1, 1, 1)
	itemLabel.BackgroundTransparency = 1
	itemLabel.Size = UDim2.new(0.55, 0, 1, 0)
	itemLabel.Position = UDim2.fromScale(0, 0)
	itemLabel.TextXAlignment = Enum.TextXAlignment.Left
	itemLabel.Parent = row

	local priceLabel = Instance.new("TextLabel")
	priceLabel.Name = "Price"
	priceLabel.Text = price == 0 and "FREE" or tostring(price) .. " cr"
	priceLabel.Font = Enum.Font.GothamBold
	priceLabel.TextScaled = true
	priceLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
	priceLabel.BackgroundTransparency = 1
	priceLabel.Size = UDim2.new(0.2, 0, 1, 0)
	priceLabel.Position = UDim2.fromScale(0.55, 0)
	priceLabel.TextXAlignment = Enum.TextXAlignment.Right
	priceLabel.Parent = row

	local buyButton = Instance.new("TextButton")
	buyButton.Name = "Buy"
	buyButton.Text = "BUY"
	buyButton.Font = Enum.Font.GothamBold
	buyButton.TextScaled = true
	buyButton.TextColor3 = Color3.new(1, 1, 1)
	buyButton.BackgroundColor3 = Color3.fromRGB(80, 160, 80)
	buyButton.Size = UDim2.new(0.2, 0, 0.7, 0)
	buyButton.Position = UDim2.fromScale(0.76, 0.15)
	buyButton.Parent = row

	buyButton.MouseButton1Click:Connect(function()
		buyItemRemote:FireServer(name)
	end)

	return row
end

-- Populate shop items (values match server Config.Shop).
local ITEMS = {
	{ name = "Rifle", price = 0, desc = "Default rifle" },
	{ name = "SMG", price = 500, desc = "Fast, short range" },
	{ name = "Shotgun", price = 700, desc = "High damage, very short range" },
	{ name = "Sniper", price = 1100, desc = "One-shot, slow fire" },
	{ name = "Armor", price = 400, desc = "Light armor (+25 HP)" },
}

for _, item in ipairs(ITEMS) do
	addItemRow(item.name, item.price, item.desc)
end

updateCreditsLabel()