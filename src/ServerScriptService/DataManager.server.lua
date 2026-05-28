--[[
	DataManager.server.lua
	Handles player data persistence using DataStoreService.
	Provides APIs for the game server to read/write player data.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local PlayerStore = DataStoreService:GetDataStore("CarClickerV1")

local DataManager = {}
DataManager.PlayerData = {}

local AUTO_SAVE_INTERVAL = 120 -- seconds

--------------------------------------------------------------------------------
-- Default player data template
--------------------------------------------------------------------------------

local function getDefaultData()
	return {
		-- Currencies
		Cash = 0,
		Stars = 0,

		-- Leveling
		Level = 1,
		XP = 0,

		-- Car parts: { PartId = level }
		CarPartLevels = {
			Engine = 0,
			Tires = 0,
			Transmission = 0,
			Suspension = 0,
			Nitro = 0,
			Body = 0,
			Exhaust = 0,
			Turbo = 0,
		},

		-- Pets: list of { PetId = string, UniqueId = string }
		Pets = {},
		EquippedPets = {},  -- list of UniqueIds

		-- Skill tree: { SkillId = level }
		SkillLevels = {},
		TotalSkillPoints = 0,
		SpentSkillPoints = 0,

		-- Rebirths
		Rebirths = 0,

		-- Timestamps
		LastDistanceTest = 0,
		LastSave = 0,

		-- Stats
		TotalClicks = 0,
		TotalCashEarned = 0,
		TotalStarsEarned = 0,
		TotalDistanceTraveled = 0,
		TotalEggsOpened = 0,
	}
end

--------------------------------------------------------------------------------
-- Data loading / saving
--------------------------------------------------------------------------------

function DataManager.LoadData(player)
	local key = "Player_" .. player.UserId
	local success, data = pcall(function()
		return PlayerStore:GetAsync(key)
	end)

	if success and data then
		local default = getDefaultData()
		for k, v in pairs(default) do
			if data[k] == nil then
				data[k] = v
			end
		end
		-- Ensure all car parts exist
		for partId, _ in pairs(default.CarPartLevels) do
			if data.CarPartLevels[partId] == nil then
				data.CarPartLevels[partId] = 0
			end
		end
		DataManager.PlayerData[player.UserId] = data
	else
		DataManager.PlayerData[player.UserId] = getDefaultData()
	end

	return DataManager.PlayerData[player.UserId]
end

function DataManager.SaveData(player)
	local data = DataManager.PlayerData[player.UserId]
	if not data then return false end

	data.LastSave = os.time()
	local key = "Player_" .. player.UserId
	local success, err = pcall(function()
		PlayerStore:SetAsync(key, data)
	end)

	if not success then
		warn("[DataManager] Failed to save data for " .. player.Name .. ": " .. tostring(err))
	end

	return success
end

function DataManager.GetData(player)
	return DataManager.PlayerData[player.UserId]
end

function DataManager.RemoveData(player)
	DataManager.SaveData(player)
	DataManager.PlayerData[player.UserId] = nil
end

--------------------------------------------------------------------------------
-- Available skill points helper
--------------------------------------------------------------------------------

function DataManager.GetAvailableSkillPoints(player)
	local data = DataManager.GetData(player)
	if not data then return 0 end
	return data.TotalSkillPoints - data.SpentSkillPoints
end

--------------------------------------------------------------------------------
-- Generate unique pet ID
--------------------------------------------------------------------------------

local petCounter = 0
function DataManager.GeneratePetId()
	petCounter = petCounter + 1
	return "pet_" .. os.time() .. "_" .. petCounter
end

--------------------------------------------------------------------------------
-- Player connections
--------------------------------------------------------------------------------

Players.PlayerAdded:Connect(function(player)
	DataManager.LoadData(player)
end)

Players.PlayerRemoving:Connect(function(player)
	DataManager.RemoveData(player)
end)

-- Auto-save loop
task.spawn(function()
	while true do
		task.wait(AUTO_SAVE_INTERVAL)
		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(function()
				DataManager.SaveData(player)
			end)
		end
	end
end)

-- Save all on shutdown
game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		DataManager.SaveData(player)
	end
end)

-- Make DataManager accessible via a BindableFunction in ServerStorage
local ServerStorage = game:GetService("ServerStorage")
local dmAccess = Instance.new("BindableFunction")
dmAccess.Name = "GetDataManager"
dmAccess.Parent = ServerStorage
dmAccess.OnInvoke = function()
	return DataManager
end

return DataManager
