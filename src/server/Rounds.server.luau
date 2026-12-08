--!strict
-- Manages rounds: buy phase (20s), round (100s), win conditions, score,
-- match end (first to 7 rounds) and side swap after round 6.
-- Step 4 win conditions are elimination-based (Core plant/defuse added in step 5):
--   Attackers win the round by defeating all Defenders.
--   Defenders win the round by defeating all Attackers or by the timer running out.
local Players = game:GetService("Players")
local TeamsService = game:GetService("Teams")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local ROUNDS = Config.Rounds
local BUY_PHASE_SECONDS: number = ROUNDS.BuyPhaseSeconds
local ROUND_SECONDS: number = ROUNDS.RoundSeconds
local ROUNDS_TO_WIN: number = ROUNDS.RoundsToWin
local SWAP_AFTER_ROUND: number = ROUNDS.SwapAfterRound

local roundStateRemote: RemoteEvent = Remotes.RoundState

local roundNumber: number = 0
local attackerScore: number = 0
local defenderScore: number = 0
local sidesSwapped: boolean = false
local phase: string = "Intermission" -- "Buy" | "Round" | "RoundEnd" | "MatchEnd"
local roundActive: boolean = false

-- Workspace attribute so Gun.server (and later the HUD) can read the phase.
workspace:SetAttribute("RoundPhase", phase)

local defeated: { [Player]: boolean } = {}
local deathConnections: { [Player]: RBXScriptConnection } = {}

local function getTeam(name: string): Team?
	return TeamsService:FindFirstChild(name) :: Team?
end

local function setPhase(newPhase: string, newTimeLeft: number)
	phase = newPhase
	roundActive = (newPhase == "Round")
	workspace:SetAttribute("RoundPhase", phase)
	roundStateRemote:FireAllClients({
		Phase = phase,
		Round = roundNumber,
		TimeLeft = math.floor(newTimeLeft + 0.5),
		AttackerScore = attackerScore,
		DefenderScore = defenderScore,
	})
end

local function getAlive(teamName: string): { Player }
	local team = getTeam(teamName)
	local alive: { Player } = {}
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

-- Returns the team that won the round, or nil if the round is still undecided.
local function roundWinner(): string?
	-- Core win conditions (step 5): defuse or fuse expiry take priority.
	local forced = workspace:GetAttribute("CoreForcedWinner")
	if forced == "Attackers" or forced == "Defenders" then
		return forced
	end
	if workspace:GetAttribute("CorePlanted") == true then
		local fuseEnd = workspace:GetAttribute("CoreFuseEnd") or 0
		if fuseEnd > 0 and os.clock() >= fuseEnd then
			return "Attackers"
		end
	end
	-- Elimination-based wins.
	local attackerAlive = #getAlive("Attackers")
	local defenderAlive = #getAlive("Defenders")
	if attackerAlive == 0 and defenderAlive == 0 then
		return "Defenders" -- simultaneous wipe: defenders hold the site
	end
	if defenderAlive == 0 then
		return "Attackers"
	end
	if attackerAlive == 0 then
		return "Defenders"
	end
	return nil
end

local function disconnectDeath(player: Player)
	local c = deathConnections[player]
	if c then
		c:Disconnect()
		deathConnections[player] = nil
	end
	defeated[player] = nil
end

local function connectDeath(player: Player)
	disconnectDeath(player)
	local char = player.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	deathConnections[player] = hum.Died:Connect(function()
		defeated[player] = true
		if phase == "Round" then
			task.spawn(function()
				local winner = roundWinner()
				if winner then
					endRound(winner)
				end
			end)
		end
	end)
end
local function spawnAllPlayers()
	for _, p in ipairs(Players:GetPlayers()) do
		disconnectDeath(p)
		local ok, err = pcall(function()
			p:LoadCharacter()
		end)
		if not ok then
			warn("Could not respawn", p.Name, err)
		end
	end
	-- Reconnect death handlers once the new characters exist.
	task.delay(0.5, function()
		for _, p in ipairs(Players:GetPlayers()) do
			connectDeath(p)
		end
	end)
end

local function swapSides()
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Team == getTeam("Attackers") then
			p.Team = getTeam("Defenders")
		elseif p.Team == getTeam("Defenders") then
			p.Team = getTeam("Attackers")
		end
	end
end

local function endRound(winnerTeam: string)
	roundActive = false
	workspace:SetAttribute("CoreForcedWinner", "")
	if winnerTeam == "Attackers" then
		attackerScore += 1
	else
		defenderScore += 1
	end
	setPhase("RoundEnd", 5)
	task.wait(5)

	if attackerScore >= ROUNDS_TO_WIN or defenderScore >= ROUNDS_TO_WIN then
		setPhase("MatchEnd", 0)
		return
	end

	-- Side swap after round 6 (before round 7).
	if roundNumber >= SWAP_AFTER_ROUND and not sidesSwapped then
		swapSides()
		sidesSwapped = true
	end
end

-- Runs one full round: buy phase, then the round itself. Returns when the
-- round ends so the top-level loop can start the next round.
local function runRound()
	roundNumber += 1

	-- Side swap after round 6 (before round 7).
	if roundNumber == SWAP_AFTER_ROUND + 1 and not sidesSwapped then
		swapSides()
		sidesSwapped = true
	end

	-- Buy phase: players wait in spawn. Everyone respawns at the start.
	setPhase("Buy", BUY_PHASE_SECONDS)
	spawnAllPlayers()
	local buyEnd = os.clock() + BUY_PHASE_SECONDS
	while os.clock() < buyEnd and phase == "Buy" do
		setPhase("Buy", math.max(0, buyEnd - os.clock()))
		task.wait(0.5)
	end

	-- Round: shooting enabled; last team standing or timer wins.
	setPhase("Round", ROUND_SECONDS)
	local roundEnd = os.clock() + ROUND_SECONDS
	while os.clock() < roundEnd and phase == "Round" do
		setPhase("Round", math.max(0, roundEnd - os.clock()))
		local winner = roundWinner()
		if winner then
			endRound(winner)
			return
		end
		task.wait(0.5)
	end

	-- Timer expired before a plant: defenders win.
	if phase == "Round" then
		endRound("Defenders")
	end
end
-- Top-level round loop.
task.spawn(function()
	-- Wait for teams to exist (created by Teams.server).
	while not getTeam("Attackers") or not getTeam("Defenders") do
		task.wait(0.5)
	end
	while true do
		runRound()
		if phase == "MatchEnd" then
			break
		end
	end
end)

-- Make sure new players get a team (Teams.server normally handles this) and
-- reconnect death handlers when they respawn.
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		connectDeath(player)
	end)
end)

-- Stop auto-respawn so defeated players stay out until the next round.
Players.RespawnTime = 999

-- Handle players already in-game when this script starts.
for _, p in ipairs(Players:GetPlayers()) do
	player.CharacterAdded:Connect(function()
		connectDeath(p)
	end)
end