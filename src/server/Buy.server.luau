--!strict
-- Buy phase runner (step 6): wires up the shared Buy module to remotes and
-- player lifecycle events. All purchase logic lives in shared/Buy.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Buy = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Buy"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local SHOP_GUNS = Config.Shop.Guns

local buyItemRemote = Remotes.BuyItem
local creditUpdateRemote = Remotes.CreditUpdate

local function connectPlayerLifecycle(player: Player)
	player.CharacterAdded:Connect(function()
		Buy.applyArmor(player)
	end)
	Buy.resetPlayerRound(player)
end

-- Remote: client requests to buy an item (gun id or "Armor").
buyItemRemote.OnServerEvent:Connect(function(player: Player, itemId: string)
	-- Only during buy phase.
	if workspace:GetAttribute("RoundPhase") ~= "Buy" then
		return
	end
	if Buy.processBuyItem(player, itemId) then
		-- Sync gun selection so Gun.server knows which stats to use.
		if SHOP_GUNS[itemId] then
			workspace:SetAttribute("BuyGun_" .. player.UserId, itemId)
		end
		creditUpdateRemote:FireClient(player, Buy.getState(player).credits)
	end
end)

Players.PlayerAdded:Connect(connectPlayerLifecycle)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(connectPlayerLifecycle, p)
end

Players.PlayerRemoving:Connect(function(player)
	-- buyState lives in the shared module; let it be GC'd naturally.
end)