--[[
	SkillTreeConfig.lua
	Defines the skill tree with four branches:
		Power    - click power and click speed
		Speed    - distance bonuses and test cooldown reduction
		Luck     - better pet drops, rare egg chances
		Economy  - cheaper upgrades, more cash
	Each node costs skill points (earned from leveling up and rebirths).
]]

local SkillTreeConfig = {}

--[[
	Each skill node has:
		DisplayName    - UI label
		Description    - tooltip
		Branch         - which branch it belongs to
		MaxLevel       - max upgrade level
		CostPerLevel   - skill points per level
		Prerequisites  - list of {SkillId, RequiredLevel}
		Effects        - table of multiplier keys and per-level values
		Icon           - asset id (placeholder)
		Position       - {Row, Col} for UI layout
]]

SkillTreeConfig.Skills = {
	----------------------------------------------------------------------------
	-- POWER BRANCH
	----------------------------------------------------------------------------
	PowerClick1 = {
		DisplayName = "Iron Fist",
		Description = "+10% click power per level.",
		Branch = "Power",
		MaxLevel = 10,
		CostPerLevel = 1,
		Prerequisites = {},
		Effects = { ClickMultiplier = 0.10 },
		Icon = "rbxassetid://0",
		Position = { Row = 1, Col = 1 },
	},
	PowerClick2 = {
		DisplayName = "Steel Grip",
		Description = "+20% click power per level.",
		Branch = "Power",
		MaxLevel = 5,
		CostPerLevel = 3,
		Prerequisites = { { SkillId = "PowerClick1", RequiredLevel = 5 } },
		Effects = { ClickMultiplier = 0.20 },
		Icon = "rbxassetid://0",
		Position = { Row = 2, Col = 1 },
	},
	PowerClick3 = {
		DisplayName = "Titanium Punch",
		Description = "+50% click power per level.",
		Branch = "Power",
		MaxLevel = 3,
		CostPerLevel = 8,
		Prerequisites = { { SkillId = "PowerClick2", RequiredLevel = 3 } },
		Effects = { ClickMultiplier = 0.50 },
		Icon = "rbxassetid://0",
		Position = { Row = 3, Col = 1 },
	},
	PowerCrit = {
		DisplayName = "Critical Strike",
		Description = "+5% chance per level to deal 3x click damage.",
		Branch = "Power",
		MaxLevel = 10,
		CostPerLevel = 2,
		Prerequisites = { { SkillId = "PowerClick1", RequiredLevel = 3 } },
		Effects = { CritChance = 0.05 },
		Icon = "rbxassetid://0",
		Position = { Row = 2, Col = 2 },
	},

	----------------------------------------------------------------------------
	-- SPEED BRANCH
	----------------------------------------------------------------------------
	SpeedDist1 = {
		DisplayName = "Smooth Roads",
		Description = "+10% distance per level.",
		Branch = "Speed",
		MaxLevel = 10,
		CostPerLevel = 1,
		Prerequisites = {},
		Effects = { DistanceMultiplier = 0.10 },
		Icon = "rbxassetid://0",
		Position = { Row = 1, Col = 4 },
	},
	SpeedDist2 = {
		DisplayName = "Highway Star",
		Description = "+20% distance per level.",
		Branch = "Speed",
		MaxLevel = 5,
		CostPerLevel = 3,
		Prerequisites = { { SkillId = "SpeedDist1", RequiredLevel = 5 } },
		Effects = { DistanceMultiplier = 0.20 },
		Icon = "rbxassetid://0",
		Position = { Row = 2, Col = 4 },
	},
	SpeedCooldown = {
		DisplayName = "Quick Turnaround",
		Description = "-5% test cooldown per level.",
		Branch = "Speed",
		MaxLevel = 10,
		CostPerLevel = 2,
		Prerequisites = { { SkillId = "SpeedDist1", RequiredLevel = 3 } },
		Effects = { TestCooldownReduction = 0.05 },
		Icon = "rbxassetid://0",
		Position = { Row = 2, Col = 5 },
	},
	SpeedDist3 = {
		DisplayName = "Autobahn",
		Description = "+50% distance per level.",
		Branch = "Speed",
		MaxLevel = 3,
		CostPerLevel = 8,
		Prerequisites = { { SkillId = "SpeedDist2", RequiredLevel = 3 } },
		Effects = { DistanceMultiplier = 0.50 },
		Icon = "rbxassetid://0",
		Position = { Row = 3, Col = 4 },
	},

	----------------------------------------------------------------------------
	-- LUCK BRANCH
	----------------------------------------------------------------------------
	LuckDrop1 = {
		DisplayName = "Lucky Find",
		Description = "+5% better pet rarity per level.",
		Branch = "Luck",
		MaxLevel = 10,
		CostPerLevel = 1,
		Prerequisites = {},
		Effects = { LuckMultiplier = 0.05 },
		Icon = "rbxassetid://0",
		Position = { Row = 1, Col = 7 },
	},
	LuckDrop2 = {
		DisplayName = "Fortune Favors",
		Description = "+10% better pet rarity per level.",
		Branch = "Luck",
		MaxLevel = 5,
		CostPerLevel = 3,
		Prerequisites = { { SkillId = "LuckDrop1", RequiredLevel = 5 } },
		Effects = { LuckMultiplier = 0.10 },
		Icon = "rbxassetid://0",
		Position = { Row = 2, Col = 7 },
	},
	LuckStars = {
		DisplayName = "Star Collector",
		Description = "+10% star earnings per level.",
		Branch = "Luck",
		MaxLevel = 10,
		CostPerLevel = 2,
		Prerequisites = { { SkillId = "LuckDrop1", RequiredLevel = 3 } },
		Effects = { StarMultiplier = 0.10 },
		Icon = "rbxassetid://0",
		Position = { Row = 2, Col = 8 },
	},
	LuckDrop3 = {
		DisplayName = "Jackpot",
		Description = "+25% better pet rarity per level.",
		Branch = "Luck",
		MaxLevel = 3,
		CostPerLevel = 8,
		Prerequisites = { { SkillId = "LuckDrop2", RequiredLevel = 3 } },
		Effects = { LuckMultiplier = 0.25 },
		Icon = "rbxassetid://0",
		Position = { Row = 3, Col = 7 },
	},

	----------------------------------------------------------------------------
	-- ECONOMY BRANCH
	----------------------------------------------------------------------------
	EconCash1 = {
		DisplayName = "Penny Pincher",
		Description = "+10% cash per level.",
		Branch = "Economy",
		MaxLevel = 10,
		CostPerLevel = 1,
		Prerequisites = {},
		Effects = { CashMultiplier = 0.10 },
		Icon = "rbxassetid://0",
		Position = { Row = 1, Col = 10 },
	},
	EconCash2 = {
		DisplayName = "Investor",
		Description = "+20% cash per level.",
		Branch = "Economy",
		MaxLevel = 5,
		CostPerLevel = 3,
		Prerequisites = { { SkillId = "EconCash1", RequiredLevel = 5 } },
		Effects = { CashMultiplier = 0.20 },
		Icon = "rbxassetid://0",
		Position = { Row = 2, Col = 10 },
	},
	EconDiscount = {
		DisplayName = "Wholesale",
		Description = "-5% upgrade cost per level.",
		Branch = "Economy",
		MaxLevel = 10,
		CostPerLevel = 2,
		Prerequisites = { { SkillId = "EconCash1", RequiredLevel = 3 } },
		Effects = { CostReduction = 0.05 },
		Icon = "rbxassetid://0",
		Position = { Row = 2, Col = 11 },
	},
	EconCash3 = {
		DisplayName = "Tycoon",
		Description = "+50% cash per level.",
		Branch = "Economy",
		MaxLevel = 3,
		CostPerLevel = 8,
		Prerequisites = { { SkillId = "EconCash2", RequiredLevel = 3 } },
		Effects = { CashMultiplier = 0.50 },
		Icon = "rbxassetid://0",
		Position = { Row = 3, Col = 10 },
	},
}

SkillTreeConfig.Branches = {
	{ Id = "Power",   DisplayName = "Power",   Color = Color3.fromRGB(255, 80, 80) },
	{ Id = "Speed",   DisplayName = "Speed",   Color = Color3.fromRGB(80, 180, 255) },
	{ Id = "Luck",    DisplayName = "Luck",    Color = Color3.fromRGB(80, 255, 120) },
	{ Id = "Economy", DisplayName = "Economy", Color = Color3.fromRGB(255, 200, 50) },
}

--------------------------------------------------------------------------------
-- Helper functions
--------------------------------------------------------------------------------

function SkillTreeConfig.GetTotalCost(skillId, fromLevel, toLevel)
	local skill = SkillTreeConfig.Skills[skillId]
	if not skill then return math.huge end
	local total = 0
	for i = fromLevel + 1, toLevel do
		total = total + skill.CostPerLevel
	end
	return total
end

function SkillTreeConfig.CanUnlock(skillId, currentSkillLevels)
	local skill = SkillTreeConfig.Skills[skillId]
	if not skill then return false end

	for _, prereq in ipairs(skill.Prerequisites) do
		local currentLevel = currentSkillLevels[prereq.SkillId] or 0
		if currentLevel < prereq.RequiredLevel then
			return false
		end
	end

	return true
end

function SkillTreeConfig.GetTotalEffects(currentSkillLevels)
	local effects = {
		ClickMultiplier = 0,
		DistanceMultiplier = 0,
		CashMultiplier = 0,
		StarMultiplier = 0,
		LuckMultiplier = 0,
		CritChance = 0,
		TestCooldownReduction = 0,
		CostReduction = 0,
	}

	for skillId, level in pairs(currentSkillLevels) do
		local skill = SkillTreeConfig.Skills[skillId]
		if skill and level > 0 then
			for effectKey, valuePerLevel in pairs(skill.Effects) do
				effects[effectKey] = (effects[effectKey] or 0) + (valuePerLevel * level)
			end
		end
	end

	return effects
end

function SkillTreeConfig.GetSkillsByBranch(branchId)
	local skills = {}
	for skillId, skill in pairs(SkillTreeConfig.Skills) do
		if skill.Branch == branchId then
			table.insert(skills, { Id = skillId, Data = skill })
		end
	end
	table.sort(skills, function(a, b)
		if a.Data.Position.Row == b.Data.Position.Row then
			return a.Data.Position.Col < b.Data.Position.Col
		end
		return a.Data.Position.Row < b.Data.Position.Row
	end)
	return skills
end

return SkillTreeConfig
