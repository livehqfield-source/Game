--!strict
-- Creates (on the server) or finds (on the client) the RemoteEvents the game uses.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NAMES = { "CoinCollected", "Shoot", "RoundState", "PlantCore", "DefuseCore", "CoreState" }

local folder: Folder
if RunService:IsServer() then
	folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for _, name in NAMES do
		local r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = folder
	end
	folder.Parent = ReplicatedStorage
else
	folder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

return {
	CoinCollected = folder:WaitForChild("CoinCollected") :: RemoteEvent,
	Shoot = folder:WaitForChild("Shoot") :: RemoteEvent,
	RoundState = folder:WaitForChild("RoundState") :: RemoteEvent,
	PlantCore = folder:WaitForChild("PlantCore") :: RemoteEvent,
	DefuseCore = folder:WaitForChild("DefuseCore") :: RemoteEvent,
	CoreState = folder:WaitForChild("CoreState") :: RemoteEvent,
}
