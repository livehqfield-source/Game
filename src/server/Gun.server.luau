--!strict
-- One rifle. The client asks to shoot via RemoteEvent; the server checks fire
-- rate and ammo, raycasts, and applies damage. Server authoritative: the
-- client never sends damage, aim direction, or ammo numbers.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local GUN = Config.Gun
local DAMAGE: number = GUN.Damage
local FIRE_RATE: number = GUN.FireRate
local RANGE: number = GUN.Range
local AMMO_PER_MAG: number = GUN.AmmoPerMag
local RELOAD_SECONDS: number = GUN.ReloadSeconds

local shootRemote: RemoteEvent = Remotes.Shoot

-- Per-player gun state (server only).
local state: { [Player]: { lastShot: number, ammo: number, reloading: boolean } } = {}

local function getState(player: Player)
	local s = state[player]
	if not s then
		s = { lastShot = 0, ammo = AMMO_PER_MAG, reloading = false }
		state[player] = s
	end
	return s
end

local function startReload(player: Player)
	local s = getState(player)
	if s.reloading or s.ammo >= AMMO_PER_MAG then
		return
	end
	s.reloading = true
	task.delay(RELOAD_SECONDS, function()
		local current = state[player]
		if current then
			current.ammo = AMMO_PER_MAG
			current.reloading = false
		end
	end)
end

local function damageHumanoid(hitPart: BasePart, amount: number)
	local character = hitPart:FindFirstAncestorOfClass("Model")
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	humanoid:TakeDamage(amount)
end

shootRemote.OnServerEvent:Connect(function(player: Player)
	-- No shooting during buy phase or between rounds.
	if workspace:GetAttribute("RoundPhase") ~= "Round" then
		return
	end

	local s = getState(player)
	local now = os.clock()

	if s.reloading then
		return
	end
	if now - s.lastShot < FIRE_RATE then
		return
	end
	if s.ammo <= 0 then
		startReload(player)
		return
	end

	s.lastShot = now
	s.ammo -= 1

	local character = player.Character
	if not character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end

	-- Server-authoritative aim: shoot in the direction the character faces.
	local origin = root.Position
	local direction = root.CFrame.LookVector

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = { character }
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local result = workspace:Raycast(origin, direction * RANGE, raycastParams)
	if result and result.Instance:IsA("BasePart") then
		damageHumanoid(result.Instance, DAMAGE)
	end

	-- Auto-reload when the magazine empties.
	if getState(player).ammo <= 0 then
		startReload(player)
	end
end)

Players.PlayerAdded:Connect(function(player)
	getState(player)
	player.CharacterAdded:Connect(function()
		local s = state[player]
		if s then
			s.ammo = AMMO_PER_MAG
			s.reloading = false
		end
	end)
end)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(getState, p)
end

Players.PlayerRemoving:Connect(function(player)
	state[player] = nil
end)