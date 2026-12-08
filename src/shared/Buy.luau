--!strict
-- Buy phase (step 6): credits per round, shop (4 guns + light armor).
-- Pure logic module. Required by Buy.server (event wiring) and Gun.server
-- (gun stats + kill reporting). No circular requires.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local BUY = Config.Buy
local SHOP = Config.Shop

-- Per-player buy state.
local buyState: { [Player]: { credits: number, kills: number, selectedGun: string, hasArmor: boolean } } = {}

local function getState(player: Player)
	local s = buyState[player]
	if not s then
		s = { credits = 0, kills = 0, selectedGun = "Rifle", hasArmor = false }
		buyState[player] = s
	end
	return s
end

-- Returns the shop gun stats table for the player's selected gun (falls back to Rifle).
local function getGunStats(player: Player)
	local s = getState(player)
	local gunName = s.selectedGun or "Rifle"
	local stats = SHOP.Guns[gunName]
	if not stats then
		stats = SHOP.Guns.Rifle
	end
	return stats
end

-- Returns true if the player has light armor this round.
local function hasArmor(player: Player): boolean
	return getState(player).hasArmor
end

-- Apply armor health bonus when a character spawns.
local function applyArmor(player: Player)
	local char = player.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	if getState(player).hasArmor then
		hum.MaxHealth = 100 + SHOP.Armor.HealthBonus
		hum.Health = hum.MaxHealth
	else
		hum.MaxHealth = 100
		hum.Health = 100
	end
end

-- Called by Gun.server when attacker kills victim.
local function onKill(attacker: Player, victim: Player)
	if not attacker or attacker == victim then
		return
	end
	local s = getState(attacker)
	s.kills += 1
end

-- Process a purchase request. Returns true if the purchase succeeded.
local function processBuyItem(player: Player, itemId: string): boolean
	local s = getState(player)
	local shopGun = SHOP.Guns[itemId]
	if shopGun then
		if s.credits < shopGun.Price then
			return false
		end
		s.credits -= shopGun.Price
		s.selectedGun = itemId
		return true
	end
	if itemId == "Armor" then
		if s.hasArmor then
			return false
		end
		if s.credits < SHOP.Armor.Price then
			return false
		end
		s.credits -= SHOP.Armor.Price
		s.hasArmor = true
		applyArmor(player)
		return true
	end
	return false
end

-- Award credits at the start of a buy phase based on the previous round outcome.
local function awardRoundCredits(winnerTeam: string?)
	for _, p in ipairs(Players:GetPlayers()) do
		local s = getState(p)
		local kills = s.kills
		s.kills = 0
		s.hasArmor = false
		local base = BUY.BaseCredits
		local team = p.Team and p.Team.Name or ""
		local bonus = 0
		if winnerTeam and team == winnerTeam then
			bonus = BUY.WinBonus
		elseif winnerTeam then
			bonus = BUY.LossBonus
		end
		s.credits = base + bonus + (kills * BUY.KillBonus)
	end
end

-- Reset per-round state for a player (called on character spawn/reset).
local function resetPlayerRound(player: Player)
	local s = getState(player)
	s.kills = 0
	s.hasArmor = false
	applyArmor(player)
end

return {
	getState = getState,
	getGunStats = getGunStats,
	hasArmor = hasArmor,
	applyArmor = applyArmor,
	onKill = onKill,
	processBuyItem = processBuyItem,
	awardRoundCredits = awardRoundCredits,
	resetPlayerRound = resetPlayerRound,
}