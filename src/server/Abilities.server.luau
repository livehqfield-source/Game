--!strict
-- Abilities (step 7). 2 original abilities per player with cooldowns.
-- Server authoritative: validates activation, enforces cooldowns, tracks
-- duration timers. Client fires remotes; server decides what actually happens.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local ABILITIES = Config.Abilities

local ability1Remote = Remotes.Ability1
local ability2Remote = Remotes.Ability2

-- Per-player ability state.
local abilityState: { [Player]: { 
	ability1CooldownEnd: number, 
	ability2CooldownEnd: number, 
	ability1Active: boolean, 
	ability2Active: boolean,
	ability1Start: number,
	ability2Start: number 
} } = {}

local function getState(player: Player)
	local s = abilityState[player]
	if not s then
		s = {
			ability1CooldownEnd = 0,
			ability2CooldownEnd = 0,
			ability1Active = false,
			ability2Active = false,
			ability1Start = 0,
			ability2Start = 0,
		}
		abilityState[player] = s
	end
	return s
end

-- Called by client when ability 1 is activated.
ability1Remote.OnServerEvent:Connect(function(player: Player)
	local s = getState(player)
	local now = os.clock()
	
	-- Must be on cooldown (not active, and cooldown expired).
	if s.ability1Active then
		return
	end
	if now < s.ability1CooldownEnd then
		return
	end
	
	-- Activate ability 1: smoke grenade.
	s.ability1Active = true
	s.ability1Start = now
	
	-- Server handles the duration and cooldown.
	task.delay(ABILITIES.Ability1.DurationSeconds, function()
		if getState(player).ability1Active then
			s.ability1Active = false
		end
	end)
	
	-- Set cooldown end time.
	s.ability1CooldownEnd = now + ABILITIES.Ability1.CooldownSeconds
	
	-- Auto-clear active state after cooldown ends.
	task.delay(ABILITIES.Ability1.CooldownSeconds, function()
		local ss = getState(player)
		if ss then
			ss.ability1Active = false
		end
	end)
	
	-- Broadcast state to client.
	ability1Remote:FireClient(player, {
		Active = true,
		CooldownEnd = s.ability1CooldownEnd,
	})
end)

-- Called by client when ability 2 is activated.
ability2Remote.OnServerEvent:Connect(function(player: Player)
	local s = getState(player)
	local now = os.clock()
	
	-- Must be on cooldown (not active, and cooldown expired).
	if s.ability2Active then
		return
	end
	if now < s.ability2CooldownEnd then
		return
	end
	
	-- Activate ability 2: dash.
	s.ability2Active = true
	s.ability2Start = now
	
	-- Server handles the duration and invulnerability.
	-- We just mark it active; Gun.server can check ability2Active to grant invulnerability.
	task.delay(ABILITIES.Ability2.DurationSeconds, function()
		if getState(player).ability2Active then
			s.ability2Active = false
		end
	end)
	
	-- Set cooldown end time.
	s.ability2CooldownEnd = now + ABILITIES.Ability2.CooldownSeconds
	
	-- Auto-clear active state after cooldown ends.
	task.delay(ABILITIES.Ability2.CooldownSeconds, function()
		local ss = getState(player)
		if ss then
			ss.ability2Active = false
		end
	end)
	
	-- Broadcast state to client.
	ability2Remote:FireClient(player, {
		Active = true,
		CooldownEnd = s.ability2CooldownEnd,
	})
end)

-- Reset abilities when a player respawns (called from Buy.server via applyArmor etc.).
local function resetAbilities(player: Player)
	local s = getState(player)
	s.ability1Active = false
	s.ability2Active = false
end

Players.PlayerAdded:Connect(function(player)
	getState(player)
	player.CharacterAdded:Connect(function()
		resetAbilities(player)
	end)
end)

for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(getState, p)
end