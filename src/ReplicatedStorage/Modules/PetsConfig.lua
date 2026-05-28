--[[
	PetsConfig.lua
	Defines all pet rarities, individual pets, eggs, and drop tables.
	Stars (earned from distance testing) are the currency for opening eggs.
]]

local PetsConfig = {}

--------------------------------------------------------------------------------
-- Rarities
--------------------------------------------------------------------------------
PetsConfig.Rarities = {
	Common    = { DisplayName = "Common",    Color = Color3.fromRGB(180, 180, 180), Weight = 60 },
	Uncommon  = { DisplayName = "Uncommon",  Color = Color3.fromRGB(100, 200, 100), Weight = 25 },
	Rare      = { DisplayName = "Rare",      Color = Color3.fromRGB(80, 130, 255),  Weight = 10 },
	Epic      = { DisplayName = "Epic",      Color = Color3.fromRGB(180, 80, 255),  Weight = 4 },
	Legendary = { DisplayName = "Legendary", Color = Color3.fromRGB(255, 200, 50),  Weight = 0.9 },
	Mythical  = { DisplayName = "Mythical",  Color = Color3.fromRGB(255, 80, 80),   Weight = 0.1 },
}

--------------------------------------------------------------------------------
-- Pets
--------------------------------------------------------------------------------
--[[
	Each pet has:
		DisplayName    - UI label
		Rarity         - key into Rarities table
		Icon           - asset id (placeholder)
		ClickMultiplier  - multiplier added to clicks when equipped
		CashMultiplier   - multiplier added to cash earnings
		StarMultiplier   - multiplier added to star earnings
		DistanceMultiplier - multiplier added to distance
]]
PetsConfig.Pets = {
	-- Common
	Sedan       = { DisplayName = "Sedan",        Rarity = "Common",    Icon = "rbxassetid://0", ClickMultiplier = 0.05, CashMultiplier = 0.05, StarMultiplier = 0,    DistanceMultiplier = 0 },
	Hatchback   = { DisplayName = "Hatchback",    Rarity = "Common",    Icon = "rbxassetid://0", ClickMultiplier = 0,    CashMultiplier = 0.05, StarMultiplier = 0.05, DistanceMultiplier = 0 },
	Pickup      = { DisplayName = "Pickup Truck", Rarity = "Common",    Icon = "rbxassetid://0", ClickMultiplier = 0.05, CashMultiplier = 0,    StarMultiplier = 0,    DistanceMultiplier = 0.05 },

	-- Uncommon
	Coupe       = { DisplayName = "Sport Coupe",  Rarity = "Uncommon",  Icon = "rbxassetid://0", ClickMultiplier = 0.10, CashMultiplier = 0.10, StarMultiplier = 0,    DistanceMultiplier = 0 },
	SUV         = { DisplayName = "Luxury SUV",   Rarity = "Uncommon",  Icon = "rbxassetid://0", ClickMultiplier = 0,    CashMultiplier = 0.10, StarMultiplier = 0.10, DistanceMultiplier = 0 },
	Minivan     = { DisplayName = "Turbo Minivan",Rarity = "Uncommon",  Icon = "rbxassetid://0", ClickMultiplier = 0.05, CashMultiplier = 0.05, StarMultiplier = 0.05, DistanceMultiplier = 0.05 },

	-- Rare
	Mustang     = { DisplayName = "Mustang",      Rarity = "Rare",      Icon = "rbxassetid://0", ClickMultiplier = 0.15, CashMultiplier = 0.15, StarMultiplier = 0.05, DistanceMultiplier = 0.05 },
	Corvette    = { DisplayName = "Corvette",     Rarity = "Rare",      Icon = "rbxassetid://0", ClickMultiplier = 0.10, CashMultiplier = 0.10, StarMultiplier = 0.10, DistanceMultiplier = 0.10 },
	GTR         = { DisplayName = "GT-R",         Rarity = "Rare",      Icon = "rbxassetid://0", ClickMultiplier = 0.05, CashMultiplier = 0.05, StarMultiplier = 0.15, DistanceMultiplier = 0.15 },

	-- Epic
	Ferrari     = { DisplayName = "Ferrari",      Rarity = "Epic",      Icon = "rbxassetid://0", ClickMultiplier = 0.25, CashMultiplier = 0.25, StarMultiplier = 0.10, DistanceMultiplier = 0.10 },
	Lamborghini = { DisplayName = "Lamborghini",  Rarity = "Epic",      Icon = "rbxassetid://0", ClickMultiplier = 0.15, CashMultiplier = 0.15, StarMultiplier = 0.20, DistanceMultiplier = 0.20 },

	-- Legendary
	Bugatti     = { DisplayName = "Bugatti",      Rarity = "Legendary", Icon = "rbxassetid://0", ClickMultiplier = 0.40, CashMultiplier = 0.40, StarMultiplier = 0.25, DistanceMultiplier = 0.25 },
	McLaren     = { DisplayName = "McLaren P1",   Rarity = "Legendary", Icon = "rbxassetid://0", ClickMultiplier = 0.30, CashMultiplier = 0.30, StarMultiplier = 0.35, DistanceMultiplier = 0.35 },

	-- Mythical
	F1Car       = { DisplayName = "F1 Racer",     Rarity = "Mythical",  Icon = "rbxassetid://0", ClickMultiplier = 1.00, CashMultiplier = 1.00, StarMultiplier = 0.50, DistanceMultiplier = 0.50 },
	Hypercar    = { DisplayName = "Hypercar X",   Rarity = "Mythical",  Icon = "rbxassetid://0", ClickMultiplier = 0.75, CashMultiplier = 0.75, StarMultiplier = 0.75, DistanceMultiplier = 0.75 },
}

--------------------------------------------------------------------------------
-- Eggs
--------------------------------------------------------------------------------
--[[
	Each egg has:
		DisplayName   - UI label
		Cost          - stars required to open
		Icon          - asset id
		RebirthReq    - minimum rebirths to unlock (0 = always available)
		Drops         - list of {PetId, Weight} determining drop odds
]]
PetsConfig.Eggs = {
	BasicEgg = {
		DisplayName = "Basic Egg",
		Cost = 10,
		Icon = "rbxassetid://0",
		RebirthReq = 0,
		Drops = {
			{ PetId = "Sedan",     Weight = 40 },
			{ PetId = "Hatchback", Weight = 40 },
			{ PetId = "Pickup",    Weight = 15 },
			{ PetId = "Coupe",     Weight = 4 },
			{ PetId = "Mustang",   Weight = 1 },
		},
	},

	SportEgg = {
		DisplayName = "Sport Egg",
		Cost = 50,
		Icon = "rbxassetid://0",
		RebirthReq = 0,
		Drops = {
			{ PetId = "Coupe",      Weight = 30 },
			{ PetId = "SUV",        Weight = 25 },
			{ PetId = "Minivan",    Weight = 20 },
			{ PetId = "Mustang",    Weight = 12 },
			{ PetId = "Corvette",   Weight = 8 },
			{ PetId = "GTR",        Weight = 4 },
			{ PetId = "Ferrari",    Weight = 1 },
		},
	},

	ExoticEgg = {
		DisplayName = "Exotic Egg",
		Cost = 200,
		Icon = "rbxassetid://0",
		RebirthReq = 3,
		Drops = {
			{ PetId = "Mustang",      Weight = 20 },
			{ PetId = "Corvette",     Weight = 20 },
			{ PetId = "GTR",          Weight = 20 },
			{ PetId = "Ferrari",      Weight = 15 },
			{ PetId = "Lamborghini",  Weight = 12 },
			{ PetId = "Bugatti",      Weight = 2.5 },
			{ PetId = "McLaren",      Weight = 0.4 },
			{ PetId = "F1Car",        Weight = 0.1 },
		},
	},

	HyperEgg = {
		DisplayName = "Hyper Egg",
		Cost = 1000,
		Icon = "rbxassetid://0",
		RebirthReq = 10,
		Drops = {
			{ PetId = "Ferrari",      Weight = 25 },
			{ PetId = "Lamborghini",  Weight = 25 },
			{ PetId = "Bugatti",      Weight = 20 },
			{ PetId = "McLaren",      Weight = 15 },
			{ PetId = "F1Car",        Weight = 8 },
			{ PetId = "Hypercar",     Weight = 7 },
		},
	},

	MythicalEgg = {
		DisplayName = "Mythical Egg",
		Cost = 5000,
		Icon = "rbxassetid://0",
		RebirthReq = 25,
		Drops = {
			{ PetId = "Bugatti",   Weight = 30 },
			{ PetId = "McLaren",   Weight = 30 },
			{ PetId = "F1Car",     Weight = 20 },
			{ PetId = "Hypercar",  Weight = 20 },
		},
	},
}

--------------------------------------------------------------------------------
-- Helper functions
--------------------------------------------------------------------------------

function PetsConfig.RollEgg(eggId)
	local egg = PetsConfig.Eggs[eggId]
	if not egg then return nil end

	local totalWeight = 0
	for _, drop in ipairs(egg.Drops) do
		totalWeight = totalWeight + drop.Weight
	end

	local roll = math.random() * totalWeight
	local cumulative = 0
	for _, drop in ipairs(egg.Drops) do
		cumulative = cumulative + drop.Weight
		if roll <= cumulative then
			return drop.PetId
		end
	end

	return egg.Drops[#egg.Drops].PetId
end

function PetsConfig.GetPetMultipliers(equippedPets)
	local multipliers = {
		ClickMultiplier = 0,
		CashMultiplier = 0,
		StarMultiplier = 0,
		DistanceMultiplier = 0,
	}

	for _, petId in ipairs(equippedPets) do
		local pet = PetsConfig.Pets[petId]
		if pet then
			multipliers.ClickMultiplier = multipliers.ClickMultiplier + pet.ClickMultiplier
			multipliers.CashMultiplier = multipliers.CashMultiplier + pet.CashMultiplier
			multipliers.StarMultiplier = multipliers.StarMultiplier + pet.StarMultiplier
			multipliers.DistanceMultiplier = multipliers.DistanceMultiplier + pet.DistanceMultiplier
		end
	end

	return multipliers
end

function PetsConfig.GetDropChance(eggId, petId)
	local egg = PetsConfig.Eggs[eggId]
	if not egg then return 0 end

	local totalWeight = 0
	local petWeight = 0
	for _, drop in ipairs(egg.Drops) do
		totalWeight = totalWeight + drop.Weight
		if drop.PetId == petId then
			petWeight = drop.Weight
		end
	end

	if totalWeight == 0 then return 0 end
	return (petWeight / totalWeight) * 100
end

function PetsConfig.GetSortedEggs()
	local sorted = {}
	for eggId, egg in pairs(PetsConfig.Eggs) do
		table.insert(sorted, {Id = eggId, Data = egg})
	end
	table.sort(sorted, function(a, b)
		return a.Data.Cost < b.Data.Cost
	end)
	return sorted
end

return PetsConfig
