--[[
	CarPartsConfig.lua
	Defines every upgradeable car part, its scaling, and its contribution
	to click power and distance testing.
]]

local CarPartsConfig = {}

--[[
	Each part has:
		DisplayName   - shown in the UI
		Description   - tooltip text
		Icon          - Roblox asset id for the icon (placeholder)
		BaseCost      - cost of level 1
		CostExponent  - cost = BaseCost * (CostExponent ^ (level - 1))
		MaxLevel      - hard cap (0 = unlimited)
		ClickBonus    - additive bonus to click value per level
		ClickMultiplier - multiplicative bonus to click value per level (stacks)
		DistanceBonus - additive bonus to distance per level
		DistanceMultiplier - multiplicative bonus to distance per level
		Special       - optional special mechanic string
]]

CarPartsConfig.Parts = {
	Engine = {
		DisplayName = "Engine",
		Description = "Raw power. Increases click value and base distance.",
		Icon = "rbxassetid://0",
		Order = 1,
		BaseCost = 10,
		CostExponent = 1.12,
		MaxLevel = 0,
		ClickBonus = 1,
		ClickMultiplier = 0,
		DistanceBonus = 5,
		DistanceMultiplier = 0,
	},

	Tires = {
		DisplayName = "Tires",
		Description = "Better grip means more distance and a small click speed bonus.",
		Icon = "rbxassetid://0",
		Order = 2,
		BaseCost = 25,
		CostExponent = 1.14,
		MaxLevel = 0,
		ClickBonus = 0,
		ClickMultiplier = 0.01,
		DistanceBonus = 8,
		DistanceMultiplier = 0,
	},

	Transmission = {
		DisplayName = "Transmission",
		Description = "Smooth shifting multiplies every click.",
		Icon = "rbxassetid://0",
		Order = 3,
		BaseCost = 75,
		CostExponent = 1.16,
		MaxLevel = 0,
		ClickBonus = 0,
		ClickMultiplier = 0.02,
		DistanceBonus = 0,
		DistanceMultiplier = 0.01,
	},

	Suspension = {
		DisplayName = "Suspension",
		Description = "Absorb bumps for massive distance gains.",
		Icon = "rbxassetid://0",
		Order = 4,
		BaseCost = 150,
		CostExponent = 1.18,
		MaxLevel = 0,
		ClickBonus = 0,
		ClickMultiplier = 0,
		DistanceBonus = 15,
		DistanceMultiplier = 0.02,
	},

	Nitro = {
		DisplayName = "Nitro",
		Description = "Boost! Multiplies total distance during tests.",
		Icon = "rbxassetid://0",
		Order = 5,
		BaseCost = 500,
		CostExponent = 1.22,
		MaxLevel = 50,
		ClickBonus = 0,
		ClickMultiplier = 0,
		DistanceBonus = 0,
		DistanceMultiplier = 0.05,
		Special = "NitroBoost",
	},

	Body = {
		DisplayName = "Body Kit",
		Description = "Aerodynamics boost everything: clicks and distance.",
		Icon = "rbxassetid://0",
		Order = 6,
		BaseCost = 1000,
		CostExponent = 1.25,
		MaxLevel = 0,
		ClickBonus = 2,
		ClickMultiplier = 0.01,
		DistanceBonus = 10,
		DistanceMultiplier = 0.01,
	},

	Exhaust = {
		DisplayName = "Exhaust",
		Description = "Better exhaust flow increases engine efficiency.",
		Icon = "rbxassetid://0",
		Order = 7,
		BaseCost = 300,
		CostExponent = 1.2,
		MaxLevel = 0,
		ClickBonus = 1,
		ClickMultiplier = 0.005,
		DistanceBonus = 3,
		DistanceMultiplier = 0.005,
	},

	Turbo = {
		DisplayName = "Turbocharger",
		Description = "Forced induction for exponential power gains.",
		Icon = "rbxassetid://0",
		Order = 8,
		BaseCost = 2000,
		CostExponent = 1.3,
		MaxLevel = 30,
		ClickBonus = 5,
		ClickMultiplier = 0.03,
		DistanceBonus = 20,
		DistanceMultiplier = 0.03,
	},
}

function CarPartsConfig.GetUpgradeCost(partId, currentLevel)
	local part = CarPartsConfig.Parts[partId]
	if not part then return math.huge end
	return math.floor(part.BaseCost * (part.CostExponent ^ currentLevel))
end

function CarPartsConfig.CanUpgrade(partId, currentLevel)
	local part = CarPartsConfig.Parts[partId]
	if not part then return false end
	if part.MaxLevel > 0 and currentLevel >= part.MaxLevel then
		return false
	end
	return true
end

function CarPartsConfig.GetClickValue(partLevels)
	local additive = 0
	local multiplicative = 1

	for partId, level in pairs(partLevels) do
		local part = CarPartsConfig.Parts[partId]
		if part then
			additive = additive + (part.ClickBonus * level)
			multiplicative = multiplicative + (part.ClickMultiplier * level)
		end
	end

	return additive * multiplicative
end

function CarPartsConfig.GetDistance(partLevels)
	local additive = 0
	local multiplicative = 1

	for partId, level in pairs(partLevels) do
		local part = CarPartsConfig.Parts[partId]
		if part then
			additive = additive + (part.DistanceBonus * level)
			multiplicative = multiplicative + (part.DistanceMultiplier * level)
		end
	end

	return additive * multiplicative
end

function CarPartsConfig.GetSortedParts()
	local sorted = {}
	for partId, part in pairs(CarPartsConfig.Parts) do
		table.insert(sorted, {Id = partId, Data = part})
	end
	table.sort(sorted, function(a, b)
		return a.Data.Order < b.Data.Order
	end)
	return sorted
end

return CarPartsConfig
