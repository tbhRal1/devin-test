--[[
	RebirthConfig.lua
	Defines rebirth tiers, requirements, rewards, and milestone unlocks.
]]

local RebirthConfig = {}

local GameConfig = require(script.Parent.GameConfig)

--------------------------------------------------------------------------------
-- Core rebirth formula
--------------------------------------------------------------------------------

function RebirthConfig.GetRequiredCash(rebirthCount)
	local base = GameConfig.Rebirth.BaseCashRequirement
	local mult = GameConfig.Rebirth.RequirementMultiplier
	return math.floor(base * (mult ^ rebirthCount))
end

function RebirthConfig.GetEarningsMultiplier(rebirthCount)
	return 1 + (GameConfig.Rebirth.MultiplierPerRebirth * rebirthCount)
end

function RebirthConfig.GetSkillPointReward(rebirthCount)
	local base = GameConfig.Rebirth.SkillPointsPerRebirth
	local bonus = math.floor(rebirthCount / 5)
	return base + bonus
end

--------------------------------------------------------------------------------
-- Milestones: special unlocks at certain rebirth counts
--------------------------------------------------------------------------------

RebirthConfig.Milestones = {
	{
		Rebirths = 1,
		Reward = "AutoClicker",
		Description = "Unlock Auto-Clicker (1 click/sec)",
	},
	{
		Rebirths = 3,
		Reward = "ExoticEgg",
		Description = "Unlock Exotic Egg in the pet shop",
	},
	{
		Rebirths = 5,
		Reward = "ExtraPetSlot",
		Description = "+1 equipped pet slot (4 total)",
	},
	{
		Rebirths = 10,
		Reward = "HyperEgg",
		Description = "Unlock Hyper Egg in the pet shop",
	},
	{
		Rebirths = 15,
		Reward = "ExtraPetSlot2",
		Description = "+1 equipped pet slot (5 total)",
	},
	{
		Rebirths = 20,
		Reward = "DoubleStars",
		Description = "Permanent 2x star earnings",
	},
	{
		Rebirths = 25,
		Reward = "MythicalEgg",
		Description = "Unlock Mythical Egg in the pet shop",
	},
	{
		Rebirths = 50,
		Reward = "TripleClick",
		Description = "Permanent 3x click power",
	},
	{
		Rebirths = 75,
		Reward = "GoldenAura",
		Description = "Golden aura effect + 5x all earnings",
	},
	{
		Rebirths = 100,
		Reward = "MaxPrestige",
		Description = "Max Prestige title + 10x all earnings",
	},
}

function RebirthConfig.GetUnlockedMilestones(rebirthCount)
	local unlocked = {}
	for _, milestone in ipairs(RebirthConfig.Milestones) do
		if rebirthCount >= milestone.Rebirths then
			table.insert(unlocked, milestone)
		end
	end
	return unlocked
end

function RebirthConfig.GetNextMilestone(rebirthCount)
	for _, milestone in ipairs(RebirthConfig.Milestones) do
		if rebirthCount < milestone.Rebirths then
			return milestone
		end
	end
	return nil
end

function RebirthConfig.HasMilestone(rebirthCount, rewardKey)
	for _, milestone in ipairs(RebirthConfig.Milestones) do
		if milestone.Reward == rewardKey and rebirthCount >= milestone.Rebirths then
			return true
		end
	end
	return false
end

--------------------------------------------------------------------------------
-- What gets reset on rebirth
--------------------------------------------------------------------------------

RebirthConfig.ResetsOnRebirth = {
	"Cash",
	"CarPartLevels",
	"Level",
	"XP",
}

RebirthConfig.PersistsThroughRebirth = {
	"Stars",
	"Pets",
	"EquippedPets",
	"Rebirths",
	"TotalSkillPoints",
	"SkillLevels",
	"UnlockedMilestones",
}

return RebirthConfig
