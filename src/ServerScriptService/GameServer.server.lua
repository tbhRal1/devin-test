--[[
	GameServer.server.lua
	Main server script that processes all player actions:
	clicking, upgrading car parts, distance testing, opening eggs,
	pet management, skill tree upgrades, and rebirths.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Events = require(ReplicatedStorage.Events)
local GameConfig = require(ReplicatedStorage.Modules.GameConfig)
local CarPartsConfig = require(ReplicatedStorage.Modules.CarPartsConfig)
local PetsConfig = require(ReplicatedStorage.Modules.PetsConfig)
local SkillTreeConfig = require(ReplicatedStorage.Modules.SkillTreeConfig)
local RebirthConfig = require(ReplicatedStorage.Modules.RebirthConfig)

--------------------------------------------------------------------------------
-- Wait for DataManager to be available
--------------------------------------------------------------------------------
local DataManager
repeat
	task.wait(0.1)
	DataManager = require(ServerStorage:FindFirstChild("DataManager") or ServerStorage:WaitForChild("DataManager", 5))
until DataManager and DataManager.PlayerData

-- If DataManager is via BindableFunction, load it directly from shared state
-- Since both are server scripts, we use a shared module approach
-- We'll reference the DataManager module table directly through _G as a fallback
if not DataManager then
	repeat task.wait(0.1) until _G.DataManager
	DataManager = _G.DataManager
end

--------------------------------------------------------------------------------
-- Helper: get all multipliers for a player
--------------------------------------------------------------------------------

local function getPlayerMultipliers(data)
	local skillEffects = SkillTreeConfig.GetTotalEffects(data.SkillLevels or {})
	local petMultipliers = PetsConfig.GetPetMultipliers(
		(function()
			local equipped = {}
			for _, uid in ipairs(data.EquippedPets or {}) do
				for _, pet in ipairs(data.Pets or {}) do
					if pet.UniqueId == uid then
						table.insert(equipped, pet.PetId)
						break
					end
				end
			end
			return equipped
		end)()
	)

	local rebirthMult = RebirthConfig.GetEarningsMultiplier(data.Rebirths or 0)

	-- Milestone bonuses
	local milestoneMult = 1
	if RebirthConfig.HasMilestone(data.Rebirths or 0, "DoubleStars") then
		milestoneMult = milestoneMult * 2
	end
	if RebirthConfig.HasMilestone(data.Rebirths or 0, "TripleClick") then
		milestoneMult = milestoneMult * 3
	end
	if RebirthConfig.HasMilestone(data.Rebirths or 0, "GoldenAura") then
		milestoneMult = milestoneMult * 5
	end
	if RebirthConfig.HasMilestone(data.Rebirths or 0, "MaxPrestige") then
		milestoneMult = milestoneMult * 10
	end

	return {
		ClickMultiplier = (1 + skillEffects.ClickMultiplier + petMultipliers.ClickMultiplier) * rebirthMult * milestoneMult,
		CashMultiplier = (1 + skillEffects.CashMultiplier + petMultipliers.CashMultiplier) * rebirthMult * milestoneMult,
		StarMultiplier = (1 + skillEffects.StarMultiplier + petMultipliers.StarMultiplier) * rebirthMult,
		DistanceMultiplier = (1 + skillEffects.DistanceMultiplier + petMultipliers.DistanceMultiplier),
		LuckMultiplier = 1 + skillEffects.LuckMultiplier,
		CritChance = skillEffects.CritChance or 0,
		TestCooldownReduction = skillEffects.TestCooldownReduction or 0,
		CostReduction = skillEffects.CostReduction or 0,
	}
end

--------------------------------------------------------------------------------
-- Helper: send updated data to client
--------------------------------------------------------------------------------

local function sendUpdate(player, data)
	local multipliers = getPlayerMultipliers(data)
	Events.UpdatePlayerData:FireClient(player, data, multipliers)
end

--------------------------------------------------------------------------------
-- Helper: add XP and check for level up
--------------------------------------------------------------------------------

local function addXP(player, data, amount)
	data.XP = data.XP + amount
	local xpNeeded = GameConfig.Leveling.XPPerLevel(data.Level)

	while data.XP >= xpNeeded do
		data.XP = data.XP - xpNeeded
		data.Level = data.Level + 1
		data.TotalSkillPoints = data.TotalSkillPoints + GameConfig.Leveling.SkillPointsPerLevel
		Events.Notification:FireClient(player, {
			Type = "LevelUp",
			Message = "Level Up! You are now level " .. data.Level .. "!",
			SkillPoints = GameConfig.Leveling.SkillPointsPerLevel,
		})
		xpNeeded = GameConfig.Leveling.XPPerLevel(data.Level)
	end
end

--------------------------------------------------------------------------------
-- Click handler
--------------------------------------------------------------------------------

local lastClickTime = {}

Events.Click.OnServerEvent:Connect(function(player)
	local data = DataManager.GetData(player)
	if not data then return end

	local now = tick()
	if lastClickTime[player.UserId] and (now - lastClickTime[player.UserId]) < GameConfig.Click.ClickCooldown then
		return
	end
	lastClickTime[player.UserId] = now

	local multipliers = getPlayerMultipliers(data)
	local baseClick = GameConfig.Click.BaseCashPerClick + CarPartsConfig.GetClickValue(data.CarPartLevels)
	local cashEarned = baseClick * multipliers.ClickMultiplier * multipliers.CashMultiplier

	-- Crit check
	if multipliers.CritChance > 0 and math.random() < multipliers.CritChance then
		cashEarned = cashEarned * 3
		Events.Notification:FireClient(player, {
			Type = "Crit",
			Message = "CRITICAL HIT! 3x Cash!",
		})
	end

	cashEarned = math.floor(cashEarned)
	data.Cash = data.Cash + cashEarned
	data.TotalCashEarned = data.TotalCashEarned + cashEarned
	data.TotalClicks = data.TotalClicks + 1

	addXP(player, data, GameConfig.Leveling.BaseXPPerClick)
	sendUpdate(player, data)
end)

--------------------------------------------------------------------------------
-- Upgrade car part
--------------------------------------------------------------------------------

Events.UpgradePart.OnServerEvent:Connect(function(player, partId)
	local data = DataManager.GetData(player)
	if not data then return end

	if not CarPartsConfig.Parts[partId] then return end

	local currentLevel = data.CarPartLevels[partId] or 0
	if not CarPartsConfig.CanUpgrade(partId, currentLevel) then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "This part is already at max level!",
		})
		return
	end

	local multipliers = getPlayerMultipliers(data)
	local cost = CarPartsConfig.GetUpgradeCost(partId, currentLevel)
	cost = math.floor(cost * (1 - multipliers.CostReduction))
	cost = math.max(1, cost)

	if data.Cash < cost then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "Not enough cash! Need " .. GameConfig.Format.Number(cost),
		})
		return
	end

	data.Cash = data.Cash - cost
	data.CarPartLevels[partId] = currentLevel + 1

	Events.Notification:FireClient(player, {
		Type = "Upgrade",
		Message = CarPartsConfig.Parts[partId].DisplayName .. " upgraded to level " .. (currentLevel + 1) .. "!",
	})

	sendUpdate(player, data)
end)

--------------------------------------------------------------------------------
-- Distance testing
--------------------------------------------------------------------------------

local testingPlayers = {}

Events.StartDistanceTest.OnServerEvent:Connect(function(player)
	local data = DataManager.GetData(player)
	if not data then return end

	if testingPlayers[player.UserId] then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "You are already testing!",
		})
		return
	end

	local multipliers = getPlayerMultipliers(data)
	local cooldown = GameConfig.DistanceTesting.TestCooldown * (1 - multipliers.TestCooldownReduction)
	local now = tick()
	if data.LastDistanceTest and (now - data.LastDistanceTest) < cooldown then
		local remaining = cooldown - (now - data.LastDistanceTest)
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "Test on cooldown! " .. GameConfig.Format.Time(remaining) .. " remaining.",
		})
		return
	end

	testingPlayers[player.UserId] = true
	data.LastDistanceTest = now

	-- Calculate distance
	local baseDistance = GameConfig.DistanceTesting.BaseDistance
	local partDistance = CarPartsConfig.GetDistance(data.CarPartLevels)
	local totalDistance = (baseDistance + partDistance) * multipliers.DistanceMultiplier

	-- Stars earned
	local starsEarned = math.floor(totalDistance * GameConfig.DistanceTesting.StarsPerDistance * multipliers.StarMultiplier)
	starsEarned = math.max(GameConfig.DistanceTesting.MinStarsPerTest, starsEarned)

	-- Simulate test duration
	Events.DistanceTestResult:FireClient(player, {
		Phase = "Start",
		Distance = totalDistance,
		Duration = GameConfig.DistanceTesting.TestDuration,
	})

	task.delay(GameConfig.DistanceTesting.TestDuration, function()
		data.Stars = data.Stars + starsEarned
		data.TotalStarsEarned = data.TotalStarsEarned + starsEarned
		data.TotalDistanceTraveled = data.TotalDistanceTraveled + totalDistance
		testingPlayers[player.UserId] = nil

		addXP(player, data, math.floor(totalDistance / 10))

		Events.DistanceTestResult:FireClient(player, {
			Phase = "Complete",
			Distance = totalDistance,
			StarsEarned = starsEarned,
		})

		Events.Notification:FireClient(player, {
			Type = "Stars",
			Message = string.format(
				"Distance Test Complete! Traveled %.0f studs, earned %s stars!",
				totalDistance,
				GameConfig.Format.Number(starsEarned)
			),
		})

		sendUpdate(player, data)
	end)
end)

--------------------------------------------------------------------------------
-- Open egg (costs stars)
--------------------------------------------------------------------------------

Events.OpenEgg.OnServerEvent:Connect(function(player, eggId)
	local data = DataManager.GetData(player)
	if not data then return end

	local egg = PetsConfig.Eggs[eggId]
	if not egg then return end

	-- Check rebirth requirement
	if egg.RebirthReq > 0 and (data.Rebirths or 0) < egg.RebirthReq then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "You need " .. egg.RebirthReq .. " rebirths to open this egg!",
		})
		return
	end

	-- Check inventory space
	if #data.Pets >= GameConfig.Pets.MaxInventory then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "Pet inventory full! Delete some pets first.",
		})
		return
	end

	-- Check stars
	if data.Stars < egg.Cost then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "Not enough stars! Need " .. GameConfig.Format.Number(egg.Cost),
		})
		return
	end

	data.Stars = data.Stars - egg.Cost
	data.TotalEggsOpened = data.TotalEggsOpened + 1

	-- Roll for pet with luck modifier
	local multipliers = getPlayerMultipliers(data)
	local petId

	if multipliers.LuckMultiplier > 1 then
		-- Roll multiple times and take the rarest
		local bestPet = nil
		local bestRarityWeight = math.huge
		local rolls = math.floor(multipliers.LuckMultiplier)

		for _ = 1, math.max(1, rolls) do
			local rolled = PetsConfig.RollEgg(eggId)
			local rolledPet = PetsConfig.Pets[rolled]
			if rolledPet then
				local rarityWeight = PetsConfig.Rarities[rolledPet.Rarity].Weight
				if rarityWeight < bestRarityWeight then
					bestRarityWeight = rarityWeight
					bestPet = rolled
				end
			end
		end
		petId = bestPet or PetsConfig.RollEgg(eggId)
	else
		petId = PetsConfig.RollEgg(eggId)
	end

	if not petId then return end

	local uniqueId = DataManager.GeneratePetId()
	table.insert(data.Pets, {
		PetId = petId,
		UniqueId = uniqueId,
	})

	local petData = PetsConfig.Pets[petId]
	local rarityData = PetsConfig.Rarities[petData.Rarity]

	Events.EggResult:FireClient(player, {
		PetId = petId,
		UniqueId = uniqueId,
		DisplayName = petData.DisplayName,
		Rarity = petData.Rarity,
		RarityColor = rarityData.Color,
	})

	Events.Notification:FireClient(player, {
		Type = "Pet",
		Message = "You hatched a " .. rarityData.DisplayName .. " " .. petData.DisplayName .. "!",
	})

	sendUpdate(player, data)
end)

--------------------------------------------------------------------------------
-- Equip / Unequip / Delete pet
--------------------------------------------------------------------------------

Events.EquipPet.OnServerEvent:Connect(function(player, uniqueId)
	local data = DataManager.GetData(player)
	if not data then return end

	-- Check if pet exists
	local found = false
	for _, pet in ipairs(data.Pets) do
		if pet.UniqueId == uniqueId then
			found = true
			break
		end
	end
	if not found then return end

	-- Check if already equipped
	for _, uid in ipairs(data.EquippedPets) do
		if uid == uniqueId then return end
	end

	-- Check slot limit
	local maxSlots = GameConfig.Pets.StartingSlots
	if RebirthConfig.HasMilestone(data.Rebirths or 0, "ExtraPetSlot") then
		maxSlots = maxSlots + 1
	end
	if RebirthConfig.HasMilestone(data.Rebirths or 0, "ExtraPetSlot2") then
		maxSlots = maxSlots + 1
	end

	if #data.EquippedPets >= maxSlots then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "All pet slots are full! Unequip a pet first.",
		})
		return
	end

	table.insert(data.EquippedPets, uniqueId)
	sendUpdate(player, data)
end)

Events.UnequipPet.OnServerEvent:Connect(function(player, uniqueId)
	local data = DataManager.GetData(player)
	if not data then return end

	for i, uid in ipairs(data.EquippedPets) do
		if uid == uniqueId then
			table.remove(data.EquippedPets, i)
			break
		end
	end

	sendUpdate(player, data)
end)

Events.DeletePet.OnServerEvent:Connect(function(player, uniqueId)
	local data = DataManager.GetData(player)
	if not data then return end

	-- Unequip first
	for i, uid in ipairs(data.EquippedPets) do
		if uid == uniqueId then
			table.remove(data.EquippedPets, i)
			break
		end
	end

	-- Remove from inventory
	for i, pet in ipairs(data.Pets) do
		if pet.UniqueId == uniqueId then
			table.remove(data.Pets, i)
			break
		end
	end

	sendUpdate(player, data)
end)

--------------------------------------------------------------------------------
-- Skill tree upgrade
--------------------------------------------------------------------------------

Events.UpgradeSkill.OnServerEvent:Connect(function(player, skillId)
	local data = DataManager.GetData(player)
	if not data then return end

	local skill = SkillTreeConfig.Skills[skillId]
	if not skill then return end

	local currentLevel = data.SkillLevels[skillId] or 0
	if currentLevel >= skill.MaxLevel then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "This skill is already at max level!",
		})
		return
	end

	-- Check prerequisites
	if not SkillTreeConfig.CanUnlock(skillId, data.SkillLevels) then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "Prerequisites not met!",
		})
		return
	end

	-- Check skill points
	local available = data.TotalSkillPoints - data.SpentSkillPoints
	if available < skill.CostPerLevel then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "Not enough skill points! Need " .. skill.CostPerLevel,
		})
		return
	end

	data.SpentSkillPoints = data.SpentSkillPoints + skill.CostPerLevel
	data.SkillLevels[skillId] = currentLevel + 1

	Events.Notification:FireClient(player, {
		Type = "Skill",
		Message = skill.DisplayName .. " upgraded to level " .. (currentLevel + 1) .. "!",
	})

	sendUpdate(player, data)
end)

--------------------------------------------------------------------------------
-- Rebirth
--------------------------------------------------------------------------------

Events.Rebirth.OnServerEvent:Connect(function(player)
	local data = DataManager.GetData(player)
	if not data then return end

	local requiredCash = RebirthConfig.GetRequiredCash(data.Rebirths)
	if data.Cash < requiredCash then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "Not enough cash to rebirth! Need " .. GameConfig.Format.Number(requiredCash),
		})
		return
	end

	if data.Rebirths >= GameConfig.Rebirth.MaxRebirths then
		Events.Notification:FireClient(player, {
			Type = "Error",
			Message = "You have reached the maximum rebirth level!",
		})
		return
	end

	-- Award skill points
	local spReward = RebirthConfig.GetSkillPointReward(data.Rebirths)
	data.TotalSkillPoints = data.TotalSkillPoints + spReward

	-- Increment rebirth
	data.Rebirths = data.Rebirths + 1

	-- Reset values
	data.Cash = 0
	data.Level = 1
	data.XP = 0
	for partId, _ in pairs(data.CarPartLevels) do
		data.CarPartLevels[partId] = 0
	end

	local newMultiplier = RebirthConfig.GetEarningsMultiplier(data.Rebirths)
	local nextMilestone = RebirthConfig.GetNextMilestone(data.Rebirths)

	local milestoneMsg = ""
	-- Check if we just hit a milestone
	local milestones = RebirthConfig.GetUnlockedMilestones(data.Rebirths)
	for _, m in ipairs(milestones) do
		if m.Rebirths == data.Rebirths then
			milestoneMsg = "\nMILESTONE: " .. m.Description
		end
	end

	Events.Notification:FireClient(player, {
		Type = "Rebirth",
		Message = string.format(
			"REBIRTH %d! Earnings multiplier: %.1fx | +%d Skill Points%s",
			data.Rebirths, newMultiplier, spReward, milestoneMsg
		),
	})

	sendUpdate(player, data)
end)

--------------------------------------------------------------------------------
-- GetPlayerData (RemoteFunction)
--------------------------------------------------------------------------------

Events.GetPlayerData.OnServerInvoke = function(player)
	local data = DataManager.GetData(player)
	if not data then
		task.wait(1)
		data = DataManager.GetData(player)
	end
	if not data then return nil end

	local multipliers = getPlayerMultipliers(data)
	return data, multipliers
end

--------------------------------------------------------------------------------
-- Auto-clicker for players with the milestone
--------------------------------------------------------------------------------

task.spawn(function()
	while true do
		task.wait(1)
		for _, player in ipairs(Players:GetPlayers()) do
			local data = DataManager.GetData(player)
			if data and RebirthConfig.HasMilestone(data.Rebirths or 0, "AutoClicker") then
				local multipliers = getPlayerMultipliers(data)
				local baseClick = GameConfig.Click.BaseCashPerClick + CarPartsConfig.GetClickValue(data.CarPartLevels)
				local cashEarned = math.floor(baseClick * multipliers.ClickMultiplier * multipliers.CashMultiplier)
				data.Cash = data.Cash + cashEarned
				data.TotalCashEarned = data.TotalCashEarned + cashEarned

				sendUpdate(player, data)
			end
		end
	end
end)

--------------------------------------------------------------------------------
-- Clean up on player leave
--------------------------------------------------------------------------------

Players.PlayerRemoving:Connect(function(player)
	lastClickTime[player.UserId] = nil
	testingPlayers[player.UserId] = nil
end)

print("[GameServer] Car Clicker Tycoon server initialized!")
