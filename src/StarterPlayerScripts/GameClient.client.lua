--[[
	GameClient.client.lua
	Main client script. Fetches initial data, sets up UI controllers,
	and handles server events.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Events = require(ReplicatedStorage.Events)
local GameConfig = require(ReplicatedStorage.Modules.GameConfig)
local CarPartsConfig = require(ReplicatedStorage.Modules.CarPartsConfig)
local PetsConfig = require(ReplicatedStorage.Modules.PetsConfig)
local SkillTreeConfig = require(ReplicatedStorage.Modules.SkillTreeConfig)
local RebirthConfig = require(ReplicatedStorage.Modules.RebirthConfig)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

local playerData = nil
local playerMultipliers = nil

--------------------------------------------------------------------------------
-- Fetch initial data
--------------------------------------------------------------------------------

local function fetchData()
	local data, multipliers = Events.GetPlayerData:InvokeServer()
	if data then
		playerData = data
		playerMultipliers = multipliers
	end
	return data ~= nil
end

-- Retry until data loaded
repeat
	task.wait(0.5)
until fetchData()

--------------------------------------------------------------------------------
-- Listen for updates
--------------------------------------------------------------------------------

Events.UpdatePlayerData.OnClientEvent:Connect(function(data, multipliers)
	playerData = data
	playerMultipliers = multipliers
end)

--------------------------------------------------------------------------------
-- Notification system
--------------------------------------------------------------------------------

Events.Notification.OnClientEvent:Connect(function(info)
	-- In a full game, this would show toast notifications in the UI
	-- For now, print to output
	print("[Notification] " .. (info.Message or ""))
end)

Events.DistanceTestResult.OnClientEvent:Connect(function(info)
	if info.Phase == "Start" then
		print(string.format("[Distance Test] Starting! Target distance: %.0f studs", info.Distance))
	elseif info.Phase == "Complete" then
		print(string.format("[Distance Test] Complete! Traveled %.0f studs, earned %d stars!", info.Distance, info.StarsEarned))
	end
end)

Events.EggResult.OnClientEvent:Connect(function(info)
	print(string.format("[Egg Hatched] %s %s!", info.Rarity, info.DisplayName))
end)

--------------------------------------------------------------------------------
-- Client API (used by UI scripts)
--------------------------------------------------------------------------------

local ClientAPI = {}

function ClientAPI.GetData()
	return playerData
end

function ClientAPI.GetMultipliers()
	return playerMultipliers
end

function ClientAPI.Click()
	Events.Click:FireServer()
end

function ClientAPI.UpgradePart(partId)
	Events.UpgradePart:FireServer(partId)
end

function ClientAPI.StartDistanceTest()
	Events.StartDistanceTest:FireServer()
end

function ClientAPI.OpenEgg(eggId)
	Events.OpenEgg:FireServer(eggId)
end

function ClientAPI.EquipPet(uniqueId)
	Events.EquipPet:FireServer(uniqueId)
end

function ClientAPI.UnequipPet(uniqueId)
	Events.UnequipPet:FireServer(uniqueId)
end

function ClientAPI.DeletePet(uniqueId)
	Events.DeletePet:FireServer(uniqueId)
end

function ClientAPI.UpgradeSkill(skillId)
	Events.UpgradeSkill:FireServer(skillId)
end

function ClientAPI.Rebirth()
	Events.Rebirth:FireServer()
end

-- Store in shared table for UI scripts
local sharedModule = Instance.new("ModuleScript")
sharedModule.Name = "ClientAPI"
sharedModule.Source = "" -- Will be accessed via _G
sharedModule.Parent = ReplicatedStorage

_G.ClientAPI = ClientAPI

print("[GameClient] Client initialized! Player data loaded.")
