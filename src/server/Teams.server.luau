--!strict
-- Splits players evenly into Attackers (orange) and Defenders (teal) teams and
-- makes them spawn at their team's spawn pad. Teams, guns and rounds are added
-- in later steps; this file only handles team assignment and initial spawn.
local Players = game:GetService("Players")
local TeamsService = game:GetService("Teams")

local TEAM_COLORS = {
	Attackers = BrickColor.new("Bright orange"),
	Defenders = BrickColor.new("Teal"),
}

local teams: { [string]: Team } = {}

local function createTeams()
	for name, color in pairs(TEAM_COLORS) do
		local team = Instance.new("Team")
		team.Name = name
		team.TeamColor = color
		team.Parent = TeamsService
		teams[name] = team
	end
end

-- Returns the name of the team with fewer players, defaulting to Attackers.
local function smallerTeamName(): string
	local attackerCount = #teams.Attackers:GetPlayers()
	local defenderCount = #teams.Defenders:GetPlayers()
	if defenderCount < attackerCount then
		return "Defenders"
	end
	return "Attackers"
end

local function assignTeam(player: Player)
	local name = smallerTeamName()
	player.Team = teams[name]
end

-- Link each SpawnLocation to its team so Roblox auto-spawns players on the
-- correct pad (attackers at the orange end, defenders at the teal end).
local function bindSpawnLocations()
	local map = workspace:FindFirstChild("Map")
	if not map then
		return
	end
	for _, child in ipairs(map:GetChildren()) do
		if child:IsA("SpawnLocation") then
			if child.Name:find("Attacker") then
				child.Team = teams.Attackers
			elseif child.Name:find("Defender") then
				child.Team = teams.Defenders
			end
		end
	end
end

createTeams()
bindSpawnLocations()

Players.PlayerAdded:Connect(assignTeam)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(assignTeam, player)
end