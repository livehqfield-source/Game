--!strict
-- Game settings in one place. Change numbers here, not inside the scripts.
local Config = {
	CoinValue = 1, -- coins added per pickup
	CoinCount = 20, -- coins on the map at once
	CoinRespawnSeconds = 5,
	SpawnArea = { Center = Vector3.new(0, 3, 0), Size = 120 }, -- coins appear in this square
	DataStoreName = "PlayerData_v1", -- change the version to wipe everyone's saves
}
return Config
