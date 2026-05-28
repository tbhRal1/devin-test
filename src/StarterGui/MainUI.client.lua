--[[
	MainUI.client.lua
	Creates the entire game UI programmatically:
	- Top bar (currencies, level)
	- Main click button
	- Bottom nav (tabs for Car Parts, Distance Test, Pets, Skill Tree, Rebirth)
	- Panel views for each tab
	- Notification toasts
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Events = require(ReplicatedStorage.Events)
local GameConfig = require(ReplicatedStorage.Modules.GameConfig)
local CarPartsConfig = require(ReplicatedStorage.Modules.CarPartsConfig)
local PetsConfig = require(ReplicatedStorage.Modules.PetsConfig)
local SkillTreeConfig = require(ReplicatedStorage.Modules.SkillTreeConfig)
local RebirthConfig = require(ReplicatedStorage.Modules.RebirthConfig)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait for client API
repeat task.wait(0.1) until _G.ClientAPI
local API = _G.ClientAPI

--------------------------------------------------------------------------------
-- Color palette
--------------------------------------------------------------------------------

local Colors = {
	Background = Color3.fromRGB(20, 20, 30),
	Panel = Color3.fromRGB(30, 30, 45),
	PanelLight = Color3.fromRGB(40, 40, 60),
	Accent = Color3.fromRGB(0, 170, 255),
	AccentGold = Color3.fromRGB(255, 200, 50),
	AccentGreen = Color3.fromRGB(80, 220, 100),
	AccentRed = Color3.fromRGB(255, 80, 80),
	AccentPurple = Color3.fromRGB(180, 80, 255),
	TextPrimary = Color3.fromRGB(255, 255, 255),
	TextSecondary = Color3.fromRGB(180, 180, 200),
	TextMuted = Color3.fromRGB(120, 120, 140),
	Button = Color3.fromRGB(50, 50, 75),
	ButtonHover = Color3.fromRGB(60, 60, 90),
	ClickButton = Color3.fromRGB(0, 140, 255),
	ClickButtonPress = Color3.fromRGB(0, 100, 200),
}

--------------------------------------------------------------------------------
-- UI Helper functions
--------------------------------------------------------------------------------

local function create(className, props, children)
	local instance = Instance.new(className)
	for k, v in pairs(props or {}) do
		instance[k] = v
	end
	for _, child in ipairs(children or {}) do
		child.Parent = instance
	end
	return instance
end

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 8)
	corner.Parent = parent
	return corner
end

local function addPadding(parent, padding)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, padding)
	p.PaddingBottom = UDim.new(0, padding)
	p.PaddingLeft = UDim.new(0, padding)
	p.PaddingRight = UDim.new(0, padding)
	p.Parent = parent
	return p
end

local function addStroke(parent, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Colors.Accent
	stroke.Thickness = thickness or 1
	stroke.Parent = parent
	return stroke
end

--------------------------------------------------------------------------------
-- Create ScreenGui
--------------------------------------------------------------------------------

local screenGui = create("ScreenGui", {
	Name = "CarClickerUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = playerGui,
})

--------------------------------------------------------------------------------
-- Top Bar: Cash, Stars, Level
--------------------------------------------------------------------------------

local topBar = create("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, 50),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundColor3 = Colors.Panel,
	BorderSizePixel = 0,
	Parent = screenGui,
})
addCorner(topBar, 0)

local cashLabel = create("TextLabel", {
	Name = "CashLabel",
	Size = UDim2.new(0.3, 0, 1, 0),
	Position = UDim2.new(0, 10, 0, 0),
	BackgroundTransparency = 1,
	Text = "Cash: $0",
	TextColor3 = Colors.AccentGold,
	TextSize = 20,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = topBar,
})

local starsLabel = create("TextLabel", {
	Name = "StarsLabel",
	Size = UDim2.new(0.3, 0, 1, 0),
	Position = UDim2.new(0.3, 0, 0, 0),
	BackgroundTransparency = 1,
	Text = "Stars: 0",
	TextColor3 = Colors.Accent,
	TextSize = 20,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = topBar,
})

local levelLabel = create("TextLabel", {
	Name = "LevelLabel",
	Size = UDim2.new(0.2, 0, 1, 0),
	Position = UDim2.new(0.6, 0, 0, 0),
	BackgroundTransparency = 1,
	Text = "Lv. 1",
	TextColor3 = Colors.TextPrimary,
	TextSize = 18,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = topBar,
})

local rebirthLabel = create("TextLabel", {
	Name = "RebirthLabel",
	Size = UDim2.new(0.2, -10, 1, 0),
	Position = UDim2.new(0.8, 0, 0, 0),
	BackgroundTransparency = 1,
	Text = "Rebirth: 0",
	TextColor3 = Colors.AccentPurple,
	TextSize = 18,
	Font = Enum.Font.GothamBold,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = topBar,
})

-- XP Bar
local xpBarBg = create("Frame", {
	Name = "XPBarBg",
	Size = UDim2.new(1, 0, 0, 4),
	Position = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = Colors.Background,
	BorderSizePixel = 0,
	Parent = topBar,
})

local xpBarFill = create("Frame", {
	Name = "XPBarFill",
	Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = Colors.AccentGreen,
	BorderSizePixel = 0,
	Parent = xpBarBg,
})
addCorner(xpBarFill, 0)

--------------------------------------------------------------------------------
-- Main Click Area
--------------------------------------------------------------------------------

local clickArea = create("Frame", {
	Name = "ClickArea",
	Size = UDim2.new(1, 0, 0.5, -30),
	Position = UDim2.new(0, 0, 0, 54),
	BackgroundTransparency = 1,
	Parent = screenGui,
})

local clickButton = create("TextButton", {
	Name = "ClickButton",
	Size = UDim2.new(0, 200, 0, 200),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundColor3 = Colors.ClickButton,
	Text = "",
	AutoButtonColor = false,
	Parent = clickArea,
})
addCorner(clickButton, 100)
addStroke(clickButton, Colors.Accent, 3)

local clickIcon = create("TextLabel", {
	Name = "ClickIcon",
	Size = UDim2.new(1, 0, 0.5, 0),
	Position = UDim2.new(0, 0, 0.1, 0),
	BackgroundTransparency = 1,
	Text = "🏎️",
	TextSize = 60,
	Parent = clickButton,
})

local clickLabel = create("TextLabel", {
	Name = "ClickLabel",
	Size = UDim2.new(1, 0, 0.3, 0),
	Position = UDim2.new(0, 0, 0.6, 0),
	BackgroundTransparency = 1,
	Text = "CLICK!",
	TextColor3 = Colors.TextPrimary,
	TextSize = 28,
	Font = Enum.Font.GothamBold,
	Parent = clickButton,
})

local clickValueLabel = create("TextLabel", {
	Name = "ClickValueLabel",
	Size = UDim2.new(1, 0, 0, 30),
	Position = UDim2.new(0, 0, 0, -35),
	AnchorPoint = Vector2.new(0, 0),
	BackgroundTransparency = 1,
	Text = "+$1 per click",
	TextColor3 = Colors.TextSecondary,
	TextSize = 16,
	Font = Enum.Font.Gotham,
	Parent = clickButton,
})

-- Click animation
local isClickAnimating = false
clickButton.MouseButton1Down:Connect(function()
	API.Click()
	if not isClickAnimating then
		isClickAnimating = true
		local tween = TweenService:Create(clickButton, TweenInfo.new(0.05), {Size = UDim2.new(0, 185, 0, 185)})
		tween:Play()
		tween.Completed:Wait()
		local tween2 = TweenService:Create(clickButton, TweenInfo.new(0.1, Enum.EasingStyle.Back), {Size = UDim2.new(0, 200, 0, 200)})
		tween2:Play()
		tween2.Completed:Wait()
		isClickAnimating = false
	end
end)

--------------------------------------------------------------------------------
-- Floating click text effect
--------------------------------------------------------------------------------

local function showFloatingText(amount)
	local floater = create("TextLabel", {
		Size = UDim2.new(0, 100, 0, 30),
		Position = UDim2.new(0.5, math.random(-50, 50), 0.4, math.random(-20, 20)),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Text = "+$" .. GameConfig.Format.Number(amount),
		TextColor3 = Colors.AccentGold,
		TextSize = 22,
		Font = Enum.Font.GothamBold,
		TextStrokeTransparency = 0.5,
		Parent = clickArea,
	})

	local tween = TweenService:Create(floater, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = floater.Position + UDim2.new(0, 0, 0, -60),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	tween:Play()
	tween.Completed:Connect(function()
		floater:Destroy()
	end)
end

--------------------------------------------------------------------------------
-- Bottom Navigation
--------------------------------------------------------------------------------

local bottomNav = create("Frame", {
	Name = "BottomNav",
	Size = UDim2.new(1, 0, 0, 60),
	Position = UDim2.new(0, 0, 1, -60),
	BackgroundColor3 = Colors.Panel,
	BorderSizePixel = 0,
	Parent = screenGui,
})
addCorner(bottomNav, 0)

local navLayout = create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	Padding = UDim.new(0, 5),
	Parent = bottomNav,
})

local tabs = {
	{ Id = "CarParts", Label = "Car Parts", Icon = "🔧", Color = Colors.Accent },
	{ Id = "DistanceTest", Label = "Test", Icon = "🏁", Color = Colors.AccentGreen },
	{ Id = "Pets", Label = "Pets", Icon = "🥚", Color = Colors.AccentPurple },
	{ Id = "SkillTree", Label = "Skills", Icon = "🌟", Color = Colors.AccentGold },
	{ Id = "Rebirth", Label = "Rebirth", Icon = "🔄", Color = Colors.AccentRed },
}

local currentTab = nil
local tabButtons = {}
local panels = {}

--------------------------------------------------------------------------------
-- Content area (between click area and nav)
--------------------------------------------------------------------------------

local contentArea = create("Frame", {
	Name = "ContentArea",
	Size = UDim2.new(1, -20, 0.5, -90),
	Position = UDim2.new(0, 10, 0.5, 20),
	BackgroundColor3 = Colors.Panel,
	BorderSizePixel = 0,
	Visible = false,
	Parent = screenGui,
})
addCorner(contentArea, 12)
addStroke(contentArea, Colors.PanelLight, 1)

local contentTitle = create("TextLabel", {
	Name = "ContentTitle",
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundColor3 = Colors.PanelLight,
	BorderSizePixel = 0,
	Text = "Panel",
	TextColor3 = Colors.TextPrimary,
	TextSize = 20,
	Font = Enum.Font.GothamBold,
	Parent = contentArea,
})
addCorner(contentTitle, 12)

local closeButton = create("TextButton", {
	Name = "CloseButton",
	Size = UDim2.new(0, 30, 0, 30),
	Position = UDim2.new(1, -35, 0, 5),
	BackgroundColor3 = Colors.AccentRed,
	Text = "X",
	TextColor3 = Colors.TextPrimary,
	TextSize = 16,
	Font = Enum.Font.GothamBold,
	Parent = contentArea,
})
addCorner(closeButton, 15)

closeButton.MouseButton1Click:Connect(function()
	contentArea.Visible = false
	currentTab = nil
	for _, btn in pairs(tabButtons) do
		btn.BackgroundColor3 = Colors.Button
	end
end)

local scrollContent = create("ScrollingFrame", {
	Name = "ScrollContent",
	Size = UDim2.new(1, -20, 1, -50),
	Position = UDim2.new(0, 10, 0, 45),
	BackgroundTransparency = 1,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Colors.Accent,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Parent = contentArea,
})

local scrollLayout = create("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = scrollContent,
})

--------------------------------------------------------------------------------
-- Tab switching
--------------------------------------------------------------------------------

local function clearContent()
	for _, child in ipairs(scrollContent:GetChildren()) do
		if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

local function switchTab(tabId)
	if currentTab == tabId then
		contentArea.Visible = false
		currentTab = nil
		for _, btn in pairs(tabButtons) do
			btn.BackgroundColor3 = Colors.Button
		end
		return
	end

	currentTab = tabId
	contentArea.Visible = true
	clearContent()

	for id, btn in pairs(tabButtons) do
		btn.BackgroundColor3 = (id == tabId) and Colors.Accent or Colors.Button
	end

	for _, tab in ipairs(tabs) do
		if tab.Id == tabId then
			contentTitle.Text = tab.Label
			contentTitle.TextColor3 = tab.Color
			break
		end
	end

	if tabId == "CarParts" then
		buildCarPartsPanel()
	elseif tabId == "DistanceTest" then
		buildDistanceTestPanel()
	elseif tabId == "Pets" then
		buildPetsPanel()
	elseif tabId == "SkillTree" then
		buildSkillTreePanel()
	elseif tabId == "Rebirth" then
		buildRebirthPanel()
	end
end

-- Create nav buttons
for _, tab in ipairs(tabs) do
	local btn = create("TextButton", {
		Name = tab.Id .. "Tab",
		Size = UDim2.new(0, 70, 0, 50),
		BackgroundColor3 = Colors.Button,
		Text = tab.Icon .. "\n" .. tab.Label,
		TextColor3 = Colors.TextPrimary,
		TextSize = 11,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Parent = bottomNav,
	})
	addCorner(btn, 8)

	btn.MouseButton1Click:Connect(function()
		switchTab(tab.Id)
	end)

	tabButtons[tab.Id] = btn
end

--------------------------------------------------------------------------------
-- CAR PARTS PANEL
--------------------------------------------------------------------------------

function buildCarPartsPanel()
	local data = API.GetData()
	if not data then return end

	local sortedParts = CarPartsConfig.GetSortedParts()
	local multipliers = API.GetMultipliers() or {}

	for i, partEntry in ipairs(sortedParts) do
		local partId = partEntry.Id
		local partData = partEntry.Data
		local level = data.CarPartLevels[partId] or 0
		local cost = CarPartsConfig.GetUpgradeCost(partId, level)
		local costReduction = multipliers.CostReduction or 0
		cost = math.floor(cost * (1 - costReduction))
		cost = math.max(1, cost)
		local canUpgrade = CarPartsConfig.CanUpgrade(partId, level)

		local row = create("Frame", {
			Name = partId .. "Row",
			Size = UDim2.new(1, 0, 0, 70),
			BackgroundColor3 = Colors.PanelLight,
			BorderSizePixel = 0,
			LayoutOrder = i,
			Parent = scrollContent,
		})
		addCorner(row, 8)

		create("TextLabel", {
			Size = UDim2.new(0.5, -10, 0, 22),
			Position = UDim2.new(0, 10, 0, 8),
			BackgroundTransparency = 1,
			Text = partData.DisplayName .. " (Lv. " .. level .. ")",
			TextColor3 = Colors.TextPrimary,
			TextSize = 16,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})

		create("TextLabel", {
			Size = UDim2.new(0.6, -10, 0, 16),
			Position = UDim2.new(0, 10, 0, 32),
			BackgroundTransparency = 1,
			Text = partData.Description,
			TextColor3 = Colors.TextMuted,
			TextSize = 12,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})

		-- Stats
		local statsText = ""
		if partData.ClickBonus > 0 then statsText = statsText .. "+Click:" .. partData.ClickBonus .. "/lv " end
		if partData.ClickMultiplier > 0 then statsText = statsText .. "+Click%:" .. (partData.ClickMultiplier*100) .. "%/lv " end
		if partData.DistanceBonus > 0 then statsText = statsText .. "+Dist:" .. partData.DistanceBonus .. "/lv " end
		if partData.DistanceMultiplier > 0 then statsText = statsText .. "+Dist%:" .. (partData.DistanceMultiplier*100) .. "%/lv " end

		create("TextLabel", {
			Size = UDim2.new(0.6, -10, 0, 14),
			Position = UDim2.new(0, 10, 0, 50),
			BackgroundTransparency = 1,
			Text = statsText,
			TextColor3 = Colors.AccentGreen,
			TextSize = 11,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})

		-- Upgrade button
		if canUpgrade then
			local upgradeBtn = create("TextButton", {
				Size = UDim2.new(0, 100, 0, 40),
				Position = UDim2.new(1, -110, 0.5, -20),
				BackgroundColor3 = (data.Cash >= cost) and Colors.AccentGreen or Colors.Button,
				Text = "Upgrade\n$" .. GameConfig.Format.Number(cost),
				TextColor3 = Colors.TextPrimary,
				TextSize = 13,
				Font = Enum.Font.GothamBold,
				AutoButtonColor = true,
				Parent = row,
			})
			addCorner(upgradeBtn, 8)

			upgradeBtn.MouseButton1Click:Connect(function()
				API.UpgradePart(partId)
				task.wait(0.2)
				clearContent()
				buildCarPartsPanel()
			end)
		else
			create("TextLabel", {
				Size = UDim2.new(0, 100, 0, 40),
				Position = UDim2.new(1, -110, 0.5, -20),
				BackgroundTransparency = 1,
				Text = "MAX",
				TextColor3 = Colors.AccentGold,
				TextSize = 18,
				Font = Enum.Font.GothamBold,
				Parent = row,
			})
		end
	end
end

--------------------------------------------------------------------------------
-- DISTANCE TEST PANEL
--------------------------------------------------------------------------------

function buildDistanceTestPanel()
	local data = API.GetData()
	if not data then return end
	local multipliers = API.GetMultipliers() or {}

	local baseDistance = GameConfig.DistanceTesting.BaseDistance
	local partDistance = CarPartsConfig.GetDistance(data.CarPartLevels)
	local totalDistance = (baseDistance + partDistance) * (multipliers.DistanceMultiplier or 1)
	local starsPerTest = math.floor(totalDistance * GameConfig.DistanceTesting.StarsPerDistance * (multipliers.StarMultiplier or 1))
	starsPerTest = math.max(GameConfig.DistanceTesting.MinStarsPerTest, starsPerTest)

	-- Info card
	local infoCard = create("Frame", {
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundColor3 = Colors.PanelLight,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Parent = scrollContent,
	})
	addCorner(infoCard, 8)

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 25),
		Position = UDim2.new(0, 10, 0, 10),
		BackgroundTransparency = 1,
		Text = "🏁 Distance Test",
		TextColor3 = Colors.AccentGreen,
		TextSize = 20,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = infoCard,
	})

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 10, 0, 40),
		BackgroundTransparency = 1,
		Text = "Estimated Distance: " .. GameConfig.Format.Number(totalDistance) .. " studs",
		TextColor3 = Colors.TextPrimary,
		TextSize = 16,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = infoCard,
	})

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 10, 0, 62),
		BackgroundTransparency = 1,
		Text = "Stars Earned: ⭐ " .. GameConfig.Format.Number(starsPerTest),
		TextColor3 = Colors.Accent,
		TextSize = 16,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = infoCard,
	})

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 10, 0, 84),
		BackgroundTransparency = 1,
		Text = "Cooldown: " .. GameConfig.Format.Time(GameConfig.DistanceTesting.TestCooldown * (1 - (multipliers.TestCooldownReduction or 0))),
		TextColor3 = Colors.TextMuted,
		TextSize = 14,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = infoCard,
	})

	-- Test button
	local testBtn = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundColor3 = Colors.AccentGreen,
		Text = "🏎️ START DISTANCE TEST",
		TextColor3 = Colors.TextPrimary,
		TextSize = 22,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = true,
		LayoutOrder = 2,
		Parent = scrollContent,
	})
	addCorner(testBtn, 12)

	testBtn.MouseButton1Click:Connect(function()
		API.StartDistanceTest()
		testBtn.Text = "⏳ TESTING..."
		testBtn.BackgroundColor3 = Colors.TextMuted
		task.wait(GameConfig.DistanceTesting.TestDuration + 0.5)
		if currentTab == "DistanceTest" then
			clearContent()
			buildDistanceTestPanel()
		end
	end)

	-- Stats
	local statsCard = create("Frame", {
		Size = UDim2.new(1, 0, 0, 100),
		BackgroundColor3 = Colors.PanelLight,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Parent = scrollContent,
	})
	addCorner(statsCard, 8)

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 25),
		Position = UDim2.new(0, 10, 0, 10),
		BackgroundTransparency = 1,
		Text = "📊 Distance Stats",
		TextColor3 = Colors.AccentGold,
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = statsCard,
	})

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 10, 0, 40),
		BackgroundTransparency = 1,
		Text = "Total Distance: " .. GameConfig.Format.Number(data.TotalDistanceTraveled or 0) .. " studs",
		TextColor3 = Colors.TextSecondary,
		TextSize = 14,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = statsCard,
	})

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 10, 0, 62),
		BackgroundTransparency = 1,
		Text = "Total Stars Earned: " .. GameConfig.Format.Number(data.TotalStarsEarned or 0),
		TextColor3 = Colors.TextSecondary,
		TextSize = 14,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = statsCard,
	})
end

--------------------------------------------------------------------------------
-- PETS PANEL
--------------------------------------------------------------------------------

function buildPetsPanel()
	local data = API.GetData()
	if not data then return end
	local multipliers = API.GetMultipliers() or {}

	-- Egg section header
	create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = "🥚 EGGS (Open with Stars)",
		TextColor3 = Colors.AccentPurple,
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		Parent = scrollContent,
	})

	-- Egg cards
	local sortedEggs = PetsConfig.GetSortedEggs()
	for i, eggEntry in ipairs(sortedEggs) do
		local eggId = eggEntry.Id
		local eggData = eggEntry.Data
		local locked = eggData.RebirthReq > 0 and (data.Rebirths or 0) < eggData.RebirthReq

		local eggRow = create("Frame", {
			Size = UDim2.new(1, 0, 0, 65),
			BackgroundColor3 = locked and Colors.Background or Colors.PanelLight,
			BorderSizePixel = 0,
			LayoutOrder = 10 + i,
			Parent = scrollContent,
		})
		addCorner(eggRow, 8)

		local eggName = eggData.DisplayName
		if locked then
			eggName = "🔒 " .. eggName .. " (Need " .. eggData.RebirthReq .. " Rebirths)"
		end

		create("TextLabel", {
			Size = UDim2.new(0.55, -10, 0, 20),
			Position = UDim2.new(0, 10, 0, 10),
			BackgroundTransparency = 1,
			Text = eggName,
			TextColor3 = locked and Colors.TextMuted or Colors.TextPrimary,
			TextSize = 15,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = eggRow,
		})

		create("TextLabel", {
			Size = UDim2.new(0.55, -10, 0, 18),
			Position = UDim2.new(0, 10, 0, 34),
			BackgroundTransparency = 1,
			Text = "Cost: ⭐ " .. GameConfig.Format.Number(eggData.Cost),
			TextColor3 = Colors.Accent,
			TextSize = 13,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = eggRow,
		})

		if not locked then
			local openBtn = create("TextButton", {
				Size = UDim2.new(0, 90, 0, 35),
				Position = UDim2.new(1, -100, 0.5, -17),
				BackgroundColor3 = (data.Stars >= eggData.Cost) and Colors.AccentPurple or Colors.Button,
				Text = "Open 🥚",
				TextColor3 = Colors.TextPrimary,
				TextSize = 14,
				Font = Enum.Font.GothamBold,
				AutoButtonColor = true,
				Parent = eggRow,
			})
			addCorner(openBtn, 8)

			openBtn.MouseButton1Click:Connect(function()
				API.OpenEgg(eggId)
				task.wait(0.3)
				if currentTab == "Pets" then
					clearContent()
					buildPetsPanel()
				end
			end)
		end
	end

	-- Equipped pets section
	create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = "🐾 EQUIPPED PETS (" .. #(data.EquippedPets or {}) .. "/" .. GameConfig.Pets.MaxEquipped .. ")",
		TextColor3 = Colors.AccentGold,
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 100,
		Parent = scrollContent,
	})

	for _, uid in ipairs(data.EquippedPets or {}) do
		for _, pet in ipairs(data.Pets or {}) do
			if pet.UniqueId == uid then
				local petData = PetsConfig.Pets[pet.PetId]
				if petData then
					local rarityData = PetsConfig.Rarities[petData.Rarity]
					local petRow = create("Frame", {
						Size = UDim2.new(1, 0, 0, 50),
						BackgroundColor3 = Colors.PanelLight,
						BorderSizePixel = 0,
						LayoutOrder = 110,
						Parent = scrollContent,
					})
					addCorner(petRow, 8)
					addStroke(petRow, rarityData.Color, 2)

					create("TextLabel", {
						Size = UDim2.new(0.6, -10, 1, 0),
						Position = UDim2.new(0, 10, 0, 0),
						BackgroundTransparency = 1,
						Text = petData.DisplayName .. " [" .. petData.Rarity .. "]",
						TextColor3 = rarityData.Color,
						TextSize = 14,
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Left,
						Parent = petRow,
					})

					local unequipBtn = create("TextButton", {
						Size = UDim2.new(0, 70, 0, 30),
						Position = UDim2.new(1, -80, 0.5, -15),
						BackgroundColor3 = Colors.AccentRed,
						Text = "Unequip",
						TextColor3 = Colors.TextPrimary,
						TextSize = 12,
						Font = Enum.Font.GothamBold,
						Parent = petRow,
					})
					addCorner(unequipBtn, 6)

					unequipBtn.MouseButton1Click:Connect(function()
						API.UnequipPet(uid)
						task.wait(0.2)
						if currentTab == "Pets" then
							clearContent()
							buildPetsPanel()
						end
					end)
				end
				break
			end
		end
	end

	-- Inventory section
	create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = "📦 INVENTORY (" .. #(data.Pets or {}) .. "/" .. GameConfig.Pets.MaxInventory .. ")",
		TextColor3 = Colors.TextSecondary,
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 200,
		Parent = scrollContent,
	})

	for _, pet in ipairs(data.Pets or {}) do
		local petData = PetsConfig.Pets[pet.PetId]
		if petData then
			local rarityData = PetsConfig.Rarities[petData.Rarity]
			local isEquipped = false
			for _, uid in ipairs(data.EquippedPets or {}) do
				if uid == pet.UniqueId then
					isEquipped = true
					break
				end
			end

			local petRow = create("Frame", {
				Size = UDim2.new(1, 0, 0, 45),
				BackgroundColor3 = Colors.PanelLight,
				BorderSizePixel = 0,
				LayoutOrder = 210,
				Parent = scrollContent,
			})
			addCorner(petRow, 6)

			create("TextLabel", {
				Size = UDim2.new(0.5, -10, 1, 0),
				Position = UDim2.new(0, 10, 0, 0),
				BackgroundTransparency = 1,
				Text = petData.DisplayName,
				TextColor3 = rarityData.Color,
				TextSize = 13,
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = petRow,
			})

			if not isEquipped then
				local equipBtn = create("TextButton", {
					Size = UDim2.new(0, 55, 0, 25),
					Position = UDim2.new(1, -130, 0.5, -12),
					BackgroundColor3 = Colors.AccentGreen,
					Text = "Equip",
					TextColor3 = Colors.TextPrimary,
					TextSize = 11,
					Font = Enum.Font.GothamBold,
					Parent = petRow,
				})
				addCorner(equipBtn, 6)

				equipBtn.MouseButton1Click:Connect(function()
					API.EquipPet(pet.UniqueId)
					task.wait(0.2)
					if currentTab == "Pets" then
						clearContent()
						buildPetsPanel()
					end
				end)
			end

			local deleteBtn = create("TextButton", {
				Size = UDim2.new(0, 55, 0, 25),
				Position = UDim2.new(1, -65, 0.5, -12),
				BackgroundColor3 = Colors.AccentRed,
				Text = "Delete",
				TextColor3 = Colors.TextPrimary,
				TextSize = 11,
				Font = Enum.Font.GothamBold,
				Parent = petRow,
			})
			addCorner(deleteBtn, 6)

			deleteBtn.MouseButton1Click:Connect(function()
				API.DeletePet(pet.UniqueId)
				task.wait(0.2)
				if currentTab == "Pets" then
					clearContent()
					buildPetsPanel()
				end
			end)
		end
	end
end

--------------------------------------------------------------------------------
-- SKILL TREE PANEL
--------------------------------------------------------------------------------

function buildSkillTreePanel()
	local data = API.GetData()
	if not data then return end

	local availableSP = (data.TotalSkillPoints or 0) - (data.SpentSkillPoints or 0)

	create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = "⭐ Skill Points Available: " .. availableSP,
		TextColor3 = Colors.AccentGold,
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		Parent = scrollContent,
	})

	for branchIdx, branch in ipairs(SkillTreeConfig.Branches) do
		-- Branch header
		create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			Text = "━━ " .. branch.DisplayName .. " ━━",
			TextColor3 = branch.Color,
			TextSize = 16,
			Font = Enum.Font.GothamBold,
			LayoutOrder = branchIdx * 100,
			Parent = scrollContent,
		})

		-- Skills in this branch
		local branchSkills = SkillTreeConfig.GetSkillsByBranch(branch.Id)

		for skillIdx, skillEntry in ipairs(branchSkills) do
			local skillId = skillEntry.Id
			local skillData = skillEntry.Data
			local currentLevel = data.SkillLevels[skillId] or 0
			local isMaxed = currentLevel >= skillData.MaxLevel
			local canUnlock = SkillTreeConfig.CanUnlock(skillId, data.SkillLevels or {})
			local canAfford = availableSP >= skillData.CostPerLevel

			local skillRow = create("Frame", {
				Size = UDim2.new(1, 0, 0, 65),
				BackgroundColor3 = canUnlock and Colors.PanelLight or Colors.Background,
				BorderSizePixel = 0,
				LayoutOrder = branchIdx * 100 + skillIdx,
				Parent = scrollContent,
			})
			addCorner(skillRow, 8)

			if isMaxed then
				addStroke(skillRow, Colors.AccentGold, 2)
			elseif canUnlock then
				addStroke(skillRow, branch.Color, 1)
			end

			create("TextLabel", {
				Size = UDim2.new(0.55, -10, 0, 20),
				Position = UDim2.new(0, 10, 0, 8),
				BackgroundTransparency = 1,
				Text = skillData.DisplayName .. " (" .. currentLevel .. "/" .. skillData.MaxLevel .. ")",
				TextColor3 = canUnlock and Colors.TextPrimary or Colors.TextMuted,
				TextSize = 14,
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = skillRow,
			})

			create("TextLabel", {
				Size = UDim2.new(0.55, -10, 0, 16),
				Position = UDim2.new(0, 10, 0, 30),
				BackgroundTransparency = 1,
				Text = skillData.Description,
				TextColor3 = Colors.TextMuted,
				TextSize = 11,
				Font = Enum.Font.Gotham,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = skillRow,
			})

			if not canUnlock then
				create("TextLabel", {
					Size = UDim2.new(0.55, -10, 0, 14),
					Position = UDim2.new(0, 10, 0, 48),
					BackgroundTransparency = 1,
					Text = "🔒 Prerequisites not met",
					TextColor3 = Colors.AccentRed,
					TextSize = 10,
					Font = Enum.Font.Gotham,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = skillRow,
				})
			end

			if canUnlock and not isMaxed then
				local upgradeBtn = create("TextButton", {
					Size = UDim2.new(0, 90, 0, 35),
					Position = UDim2.new(1, -100, 0.5, -17),
					BackgroundColor3 = canAfford and branch.Color or Colors.Button,
					Text = "Upgrade\n" .. skillData.CostPerLevel .. " SP",
					TextColor3 = Colors.TextPrimary,
					TextSize = 12,
					Font = Enum.Font.GothamBold,
					AutoButtonColor = true,
					Parent = skillRow,
				})
				addCorner(upgradeBtn, 8)

				upgradeBtn.MouseButton1Click:Connect(function()
					API.UpgradeSkill(skillId)
					task.wait(0.2)
					if currentTab == "SkillTree" then
						clearContent()
						buildSkillTreePanel()
					end
				end)
			elseif isMaxed then
				create("TextLabel", {
					Size = UDim2.new(0, 90, 0, 35),
					Position = UDim2.new(1, -100, 0.5, -17),
					BackgroundTransparency = 1,
					Text = "✨ MAX",
					TextColor3 = Colors.AccentGold,
					TextSize = 16,
					Font = Enum.Font.GothamBold,
					Parent = skillRow,
				})
			end
		end
	end
end

--------------------------------------------------------------------------------
-- REBIRTH PANEL
--------------------------------------------------------------------------------

function buildRebirthPanel()
	local data = API.GetData()
	if not data then return end

	local rebirths = data.Rebirths or 0
	local requiredCash = RebirthConfig.GetRequiredCash(rebirths)
	local currentMultiplier = RebirthConfig.GetEarningsMultiplier(rebirths)
	local nextMultiplier = RebirthConfig.GetEarningsMultiplier(rebirths + 1)
	local spReward = RebirthConfig.GetSkillPointReward(rebirths)

	-- Current status
	local statusCard = create("Frame", {
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundColor3 = Colors.PanelLight,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Parent = scrollContent,
	})
	addCorner(statusCard, 8)

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 25),
		Position = UDim2.new(0, 10, 0, 10),
		BackgroundTransparency = 1,
		Text = "🔄 Rebirth Level: " .. rebirths,
		TextColor3 = Colors.AccentPurple,
		TextSize = 20,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = statusCard,
	})

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 10, 0, 40),
		BackgroundTransparency = 1,
		Text = "Current Multiplier: " .. string.format("%.1fx", currentMultiplier),
		TextColor3 = Colors.AccentGold,
		TextSize = 16,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = statusCard,
	})

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 10, 0, 62),
		BackgroundTransparency = 1,
		Text = "Cash: $" .. GameConfig.Format.Number(data.Cash) .. " / $" .. GameConfig.Format.Number(requiredCash),
		TextColor3 = (data.Cash >= requiredCash) and Colors.AccentGreen or Colors.TextSecondary,
		TextSize = 16,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = statusCard,
	})

	-- Progress bar
	local progress = math.min(1, data.Cash / requiredCash)
	local progressBg = create("Frame", {
		Size = UDim2.new(0.9, 0, 0, 12),
		Position = UDim2.new(0.05, 0, 0, 95),
		BackgroundColor3 = Colors.Background,
		BorderSizePixel = 0,
		Parent = statusCard,
	})
	addCorner(progressBg, 6)

	local progressFill = create("Frame", {
		Size = UDim2.new(progress, 0, 1, 0),
		BackgroundColor3 = Colors.AccentPurple,
		BorderSizePixel = 0,
		Parent = progressBg,
	})
	addCorner(progressFill, 6)

	-- Rebirth rewards info
	local rewardsCard = create("Frame", {
		Size = UDim2.new(1, 0, 0, 80),
		BackgroundColor3 = Colors.PanelLight,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Parent = scrollContent,
	})
	addCorner(rewardsCard, 8)

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 22),
		Position = UDim2.new(0, 10, 0, 8),
		BackgroundTransparency = 1,
		Text = "Next Rebirth Rewards:",
		TextColor3 = Colors.TextPrimary,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = rewardsCard,
	})

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 18),
		Position = UDim2.new(0, 10, 0, 32),
		BackgroundTransparency = 1,
		Text = "• Earnings Multiplier: " .. string.format("%.1fx → %.1fx", currentMultiplier, nextMultiplier),
		TextColor3 = Colors.AccentGreen,
		TextSize = 13,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = rewardsCard,
	})

	create("TextLabel", {
		Size = UDim2.new(1, -20, 0, 18),
		Position = UDim2.new(0, 10, 0, 52),
		BackgroundTransparency = 1,
		Text = "• +" .. spReward .. " Skill Points",
		TextColor3 = Colors.AccentGold,
		TextSize = 13,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = rewardsCard,
	})

	-- Rebirth button
	local canRebirth = data.Cash >= requiredCash and rebirths < GameConfig.Rebirth.MaxRebirths
	local rebirthBtn = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundColor3 = canRebirth and Colors.AccentRed or Colors.Button,
		Text = canRebirth and "🔄 REBIRTH NOW" or "🔒 Not Enough Cash",
		TextColor3 = Colors.TextPrimary,
		TextSize = 22,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = canRebirth,
		LayoutOrder = 3,
		Parent = scrollContent,
	})
	addCorner(rebirthBtn, 12)

	if canRebirth then
		rebirthBtn.MouseButton1Click:Connect(function()
			API.Rebirth()
			task.wait(0.5)
			if currentTab == "Rebirth" then
				clearContent()
				buildRebirthPanel()
			end
		end)
	end

	-- Warning
	create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Text = "⚠️ Rebirth resets: Cash, Car Parts, Level, XP\nKeeps: Stars, Pets, Skills, Rebirth Milestones",
		TextColor3 = Colors.AccentRed,
		TextSize = 12,
		Font = Enum.Font.Gotham,
		LayoutOrder = 4,
		Parent = scrollContent,
	})

	-- Milestones section
	create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = "🏆 MILESTONES",
		TextColor3 = Colors.AccentGold,
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 100,
		Parent = scrollContent,
	})

	for i, milestone in ipairs(RebirthConfig.Milestones) do
		local unlocked = rebirths >= milestone.Rebirths
		local milestoneRow = create("Frame", {
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundColor3 = unlocked and Colors.PanelLight or Colors.Background,
			BorderSizePixel = 0,
			LayoutOrder = 100 + i,
			Parent = scrollContent,
		})
		addCorner(milestoneRow, 6)

		if unlocked then
			addStroke(milestoneRow, Colors.AccentGold, 1)
		end

		create("TextLabel", {
			Size = UDim2.new(1, -20, 1, 0),
			Position = UDim2.new(0, 10, 0, 0),
			BackgroundTransparency = 1,
			Text = (unlocked and "✅ " or "🔒 ") .. "Rebirth " .. milestone.Rebirths .. ": " .. milestone.Description,
			TextColor3 = unlocked and Colors.AccentGreen or Colors.TextMuted,
			TextSize = 12,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = milestoneRow,
		})
	end
end

--------------------------------------------------------------------------------
-- Update loop: refresh top bar and click value
--------------------------------------------------------------------------------

local lastCash = 0

RunService.Heartbeat:Connect(function()
	local data = API.GetData()
	if not data then return end
	local multipliers = API.GetMultipliers() or {}

	-- Top bar
	cashLabel.Text = "💰 $" .. GameConfig.Format.Number(data.Cash or 0)
	starsLabel.Text = "⭐ " .. GameConfig.Format.Number(data.Stars or 0)
	levelLabel.Text = "Lv. " .. (data.Level or 1)
	rebirthLabel.Text = "🔄 " .. (data.Rebirths or 0)

	-- XP bar
	local xpNeeded = GameConfig.Leveling.XPPerLevel(data.Level or 1)
	local xpProgress = math.min(1, (data.XP or 0) / xpNeeded)
	xpBarFill.Size = UDim2.new(xpProgress, 0, 1, 0)

	-- Click value display
	local baseClick = GameConfig.Click.BaseCashPerClick + CarPartsConfig.GetClickValue(data.CarPartLevels or {})
	local clickValue = math.floor(baseClick * (multipliers.ClickMultiplier or 1) * (multipliers.CashMultiplier or 1))
	clickValueLabel.Text = "+$" .. GameConfig.Format.Number(clickValue) .. " per click"

	-- Floating text on cash change
	if data.Cash > lastCash and lastCash > 0 then
		local diff = data.Cash - lastCash
		if diff > 0 and diff < 1e10 then
			showFloatingText(diff)
		end
	end
	lastCash = data.Cash
end)

--------------------------------------------------------------------------------
-- Notification toast system
--------------------------------------------------------------------------------

local toastContainer = create("Frame", {
	Name = "ToastContainer",
	Size = UDim2.new(0, 350, 1, 0),
	Position = UDim2.new(1, -360, 0, 60),
	BackgroundTransparency = 1,
	Parent = screenGui,
})

local toastLayout = create("UIListLayout", {
	Padding = UDim.new(0, 5),
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Top,
	Parent = toastContainer,
})

local toastOrder = 0

Events.Notification.OnClientEvent:Connect(function(info)
	toastOrder = toastOrder + 1

	local typeColors = {
		LevelUp = Colors.AccentGreen,
		Crit = Colors.AccentRed,
		Error = Colors.AccentRed,
		Upgrade = Colors.Accent,
		Stars = Colors.Accent,
		Pet = Colors.AccentPurple,
		Skill = Colors.AccentGold,
		Rebirth = Colors.AccentPurple,
	}

	local color = typeColors[info.Type] or Colors.TextSecondary

	local toast = create("Frame", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = Colors.Panel,
		BorderSizePixel = 0,
		LayoutOrder = toastOrder,
		Parent = toastContainer,
	})
	addCorner(toast, 8)
	addStroke(toast, color, 2)

	create("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1,
		Text = info.Message or "",
		TextColor3 = color,
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = toast,
	})

	-- Auto-dismiss
	task.delay(3, function()
		local fadeOut = TweenService:Create(toast, TweenInfo.new(0.3), {BackgroundTransparency = 1})
		fadeOut:Play()
		fadeOut.Completed:Connect(function()
			toast:Destroy()
		end)
	end)
end)

print("[MainUI] Car Clicker Tycoon UI initialized!")
