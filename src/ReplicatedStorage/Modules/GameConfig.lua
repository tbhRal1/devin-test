--[[
	GameConfig.lua
	Central configuration for Car Clicker Tycoon.
	All tuning values, currency names, and global settings live here.
]]

local GameConfig = {}

--------------------------------------------------------------------------------
-- Currencies
--------------------------------------------------------------------------------
GameConfig.Currencies = {
	Cash = "Cash",
	Stars = "Stars",
	SkillPoints = "SkillPoints",
}

--------------------------------------------------------------------------------
-- Leveling
--------------------------------------------------------------------------------
GameConfig.Leveling = {
	BaseXPPerClick = 1,
	XPPerLevel = function(level)
		return math.floor(100 * (level ^ 1.35))
	end,
	SkillPointsPerLevel = 1,
}

--------------------------------------------------------------------------------
-- Click
--------------------------------------------------------------------------------
GameConfig.Click = {
	BaseCashPerClick = 1,
	ClickCooldown = 0.1, -- seconds between valid clicks
}

--------------------------------------------------------------------------------
-- Distance Testing
--------------------------------------------------------------------------------
GameConfig.DistanceTesting = {
	BaseDistance = 10,            -- studs
	StarsPerDistance = 0.5,       -- stars earned per stud traveled
	TestCooldown = 15,           -- seconds between tests
	TestDuration = 5,            -- seconds the test animation runs
	MinStarsPerTest = 1,         -- minimum stars awarded
}

--------------------------------------------------------------------------------
-- Rebirth
--------------------------------------------------------------------------------
GameConfig.Rebirth = {
	BaseCashRequirement = 10000,
	RequirementMultiplier = 2.5,    -- each rebirth costs more
	MultiplierPerRebirth = 0.25,    -- +25% earnings per rebirth
	SkillPointsPerRebirth = 5,
	MaxRebirths = 100,
}

--------------------------------------------------------------------------------
-- Pets
--------------------------------------------------------------------------------
GameConfig.Pets = {
	MaxEquipped = 5,
	StartingSlots = 3,
	MaxInventory = 50,
}

--------------------------------------------------------------------------------
-- UI Formatting
--------------------------------------------------------------------------------
GameConfig.Format = {}

function GameConfig.Format.Number(n)
	if n >= 1e15 then
		return string.format("%.2fQa", n / 1e15)
	elseif n >= 1e12 then
		return string.format("%.2fT", n / 1e12)
	elseif n >= 1e9 then
		return string.format("%.2fB", n / 1e9)
	elseif n >= 1e6 then
		return string.format("%.2fM", n / 1e6)
	elseif n >= 1e3 then
		return string.format("%.2fK", n / 1e3)
	else
		return tostring(math.floor(n))
	end
end

function GameConfig.Format.Time(seconds)
	local m = math.floor(seconds / 60)
	local s = math.floor(seconds % 60)
	if m > 0 then
		return string.format("%dm %ds", m, s)
	else
		return string.format("%ds", s)
	end
end

return GameConfig
