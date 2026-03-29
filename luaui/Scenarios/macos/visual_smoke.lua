local friendlyTeamID = 0
local enemyTeamID = 1

local baseX = Game.mapSizeX * 0.50 - 220
local baseZ = Game.mapSizeZ * 0.50 + 80
local enemyX = Game.mapSizeX * 0.50 + 220
local enemyZ = Game.mapSizeZ * 0.50 - 80
local focusX = (baseX + enemyX) * 0.5
local focusZ = (baseZ + enemyZ) * 0.5

local function ground_y(x, z)
	return Spring.GetGroundHeight(x, z)
end

local function create_unit(unitName, x, z, facing, teamID)
	local unitID = Spring.CreateUnit(unitName, x, ground_y(x, z), z, facing, teamID)
	assert(unitID, "failed to create unit " .. unitName)
	return unitID
end

local function focus_camera()
	local camState

	Spring.SendCommands("viewspring")
	Spring.SendCommands("trackoff")

	camState = Spring.GetCameraState()
	if camState then
		camState.px = focusX
		camState.py = ground_y(focusX, focusZ)
		camState.pz = focusZ
		camState.dx = 0
		camState.dy = -0.35
		camState.dz = -1
		camState.rx = 2.85
		camState.ry = 0
		camState.height = 900
		camState.dist = 900
		camState.name = "spring"

		Spring.SetCameraState(camState, 0)
		return
	end

	Spring.SetCameraTarget(focusX, ground_y(focusX, focusZ) + 120, focusZ, 0.5)
end

function skip()
	return Spring.GetGameFrame() <= 0
end

function setup()
	Test.clearMap()
	Spring.SendCommands("hideinterface 0")
	Spring.SendCommands("setspeed 1")
	focus_camera()
end

local function synced_setup()
	local spawned = {
		friendlyUnits = {},
		enemyUnits = {},
	}

	local friendlyFactoryID = create_unit("armlab", baseX - 80, baseZ + 80, "south", friendlyTeamID)
	local friendlyCommanderID = create_unit("armcom", baseX - 210, baseZ + 10, "south", friendlyTeamID)

	create_unit("armmex", baseX - 320, baseZ - 120, "south", friendlyTeamID)
	create_unit("armmex", baseX - 60, baseZ - 200, "south", friendlyTeamID)
	create_unit("armsolar", baseX - 300, baseZ + 170, "south", friendlyTeamID)
	create_unit("armsolar", baseX + 30, baseZ + 185, "south", friendlyTeamID)
	create_unit("armllt", baseX + 120, baseZ - 20, "south", friendlyTeamID)

	spawned.selectionID = friendlyFactoryID
	spawned.commanderID = friendlyCommanderID

	for index = 1, 4 do
		spawned.friendlyUnits[#spawned.friendlyUnits + 1] = create_unit("armpw", baseX - 40 + index * 30, baseZ - 20 - index * 18, "east", friendlyTeamID)
	end
	for index = 1, 2 do
		spawned.friendlyUnits[#spawned.friendlyUnits + 1] = create_unit("armrock", baseX - 140 + index * 40, baseZ + 10 + index * 20, "east", friendlyTeamID)
	end

	create_unit("corllt", enemyX + 110, enemyZ + 35, "west", enemyTeamID)
	for index = 1, 6 do
		spawned.enemyUnits[#spawned.enemyUnits + 1] = create_unit("corak", enemyX - index * 34, enemyZ + index * 20, "west", enemyTeamID)
	end
	for index = 1, 2 do
		spawned.enemyUnits[#spawned.enemyUnits + 1] = create_unit("corthud", enemyX - 120 - index * 28, enemyZ - 30 - index * 24, "west", enemyTeamID)
	end

	for _, unitID in ipairs(spawned.friendlyUnits) do
		Spring.GiveOrderToUnit(unitID, CMD.FIGHT, { enemyX + 100, 0, enemyZ }, 0)
		Spring.GiveOrderToUnit(unitID, CMD.FIGHT, { enemyX - 120, 0, enemyZ - 80 }, { "shift" })
	end

	for _, unitID in ipairs(spawned.enemyUnits) do
		Spring.GiveOrderToUnit(unitID, CMD.FIGHT, { baseX - 40, 0, baseZ }, 0)
		Spring.GiveOrderToUnit(unitID, CMD.FIGHT, { baseX + 100, 0, baseZ - 120 }, { "shift" })
	end

	Spring.GiveOrderToUnit(friendlyCommanderID, CMD.MOVE, { baseX - 120, 0, baseZ + 30 }, 0)

	return spawned.selectionID
end

function test()
	local selectionID = SyncedRun(synced_setup)

	Test.waitFrames(1)

	Spring.SelectUnitArray({ selectionID })
	focus_camera()

	-- Keep the scene alive long enough for repeated screenshot capture.
	Test.waitFrames(1700)
end
