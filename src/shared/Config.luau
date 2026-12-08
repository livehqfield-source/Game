--!strict
-- Game settings in one place. Change numbers here, not inside the scripts.
local Config = {
	CoinValue = 1, -- coins added per pickup
	CoinCount = 0, -- coins on the map at once (0 = coin spawning disabled until the map is ready)
	CoinRespawnSeconds = 5,
	SpawnArea = { Center = Vector3.new(0, 3, 0), Size = 120 }, -- coins appear in this square

	-- Map size (studs), used by src/server/Map.server.luau
	MapWidth = 200,
	MapDepth = 120,
	WallHeight = 20, -- outer wall height, studs

	-- Gun (step 3). All values checked/enforced on the server.
	Gun = {
		Damage = 25, -- damage per hit
		FireRate = 0.15, -- seconds between shots
		Range = 200, -- studs
		AmmoPerMag = 30, -- rounds per magazine
		ReloadSeconds = 2, -- time to reload
	},

	DataStoreName = "PlayerData_v1", -- change the version to wipe everyone's saves
}
return Config
