--[[
	Events/init.lua
	Creates all RemoteEvents and RemoteFunctions used for client-server
	communication. Accessed from both server and client via:
		local Events = require(ReplicatedStorage.Events)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Events = {}

local REMOTE_EVENTS = {
	"Click",
	"UpgradePart",
	"StartDistanceTest",
	"OpenEgg",
	"EquipPet",
	"UnequipPet",
	"DeletePet",
	"UpgradeSkill",
	"Rebirth",
	"UpdatePlayerData",
	"DistanceTestResult",
	"EggResult",
	"Notification",
}

local REMOTE_FUNCTIONS = {
	"GetPlayerData",
}

local eventsFolder = ReplicatedStorage:FindFirstChild("GameEvents")
if not eventsFolder then
	eventsFolder = Instance.new("Folder")
	eventsFolder.Name = "GameEvents"
	eventsFolder.Parent = ReplicatedStorage
end

for _, name in ipairs(REMOTE_EVENTS) do
	local existing = eventsFolder:FindFirstChild(name)
	if not existing then
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = eventsFolder
	end
	Events[name] = eventsFolder:FindFirstChild(name) or eventsFolder:WaitForChild(name)
end

for _, name in ipairs(REMOTE_FUNCTIONS) do
	local existing = eventsFolder:FindFirstChild(name)
	if not existing then
		local remote = Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = eventsFolder
	end
	Events[name] = eventsFolder:FindFirstChild(name) or eventsFolder:WaitForChild(name)
end

return Events
