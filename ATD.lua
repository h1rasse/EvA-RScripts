-- EVA | VIOLANCE DISTRICT (Monochrome Compact Edition)
-- Features: Auto Parry + Complete Auto Skill Check + Full EvA & VD ESP/Info

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local okVIM, VirtualInputManager = pcall(function()
    return game:GetService("VirtualInputManager")
end)
if not okVIM then VirtualInputManager = nil end

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Clean up previous copy
local old = PlayerGui:FindFirstChild("VD_MiniPanel")
if old then old:Destroy() end

local Settings = {
    AutoParry = false,
    DrawCircle = true,
    ParryRange = 18,
    ParryMode = "Auto", -- Auto / PC / Mobile

    -- Complete Auto Skill Check (from vd.lua)
    AutoSkillCheck = false,
    AutoSkillCheckMode = "Great", -- Great / Legit / Good
    AutoBearTrapEscape = false,

    -- ESP Master & Player ESP
    espEnabled = true,
    showKiller = false,
    showSurvivors = false,
    showNames = false,
    showDistance = false,
    showSurvivorItems = false,

    -- Chams (uses existing player highlights, zero duplicate)
    chamsEnabled = false,
    chamsOpacity = 55, -- 10..90 %

    -- Info & Alerts (from vd.lua)
    killerInfoCard = true,
    killerSkillAlert = false,

    -- World ESP
    showGens = false,
    showGenProg = false,
    showWindows = false,
    showPallets = false,
    showExits = false,
    showExitProg = false,
    showHatch = false,
    showHooks = false,
    showZombies = false,
    showTraps = false,

    -- ESP Colors
    killerColor = Color3.fromRGB(255, 50, 60),
    survivorColor = Color3.fromRGB(45, 235, 115),
    chamsSurvColor = Color3.fromRGB(140, 95, 255),
    genColor = Color3.fromRGB(255, 200, 50),
    genDoneColor = Color3.fromRGB(50, 235, 115),
    windowColor = Color3.fromRGB(0, 200, 255),
    palletColor = Color3.fromRGB(255, 140, 40),
    exitColor = Color3.fromRGB(220, 70, 255),
    hatchColor = Color3.fromRGB(0, 255, 225),
    hookColor = Color3.fromRGB(255, 85, 170),
    zombieColor = Color3.fromRGB(160, 255, 90),
    trapColor = Color3.fromRGB(255, 70, 70),
}

local destroyed = false
local Connections = {}
local function track(connection)
    if connection then
        table.insert(Connections, connection)
    end
    return connection
end

-- =====================================================================
-- MONOCHROME THEME PALETTE & COMPACT SCALE (1.5x SMALLER)
-- =====================================================================
local Theme = {
    Bg = Color3.fromRGB(11, 11, 13),
    Surface = Color3.fromRGB(18, 18, 22),
    Card = Color3.fromRGB(22, 22, 27),
    Border = Color3.fromRGB(46, 46, 56),
    Divider = Color3.fromRGB(34, 34, 42),
    White = Color3.fromRGB(248, 248, 250),
    Black = Color3.fromRGB(11, 11, 13),
    TextPrimary = Color3.fromRGB(242, 242, 246),
    TextMuted = Color3.fromRGB(142, 142, 154),
    TrackOff = Color3.fromRGB(42, 42, 50),
    KnobOff = Color3.fromRGB(156, 156, 168),
}

local PANEL_WIDTH = 340
local PANEL_HEIGHT = 360
local HEADER_HEIGHT = 42
local BASE_SCALE = 1 / 1.5 -- 1.5x smaller on screen (~227x240)

-- =====================================================================
-- UI CONSTRUCTION (CLEAN ROUNDED CORNERS + FLOATING ICON MINIMIZE)
-- =====================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "VD_MiniPanel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PlayerGui

-- Overlay container for 2D Survivor Item ESP (sits behind Main Panel)
local itemOverlayLayer = Instance.new("Frame")
itemOverlayLayer.Name = "ItemESPLayer"
itemOverlayLayer.Size = UDim2.fromScale(1, 1)
itemOverlayLayer.BackgroundTransparency = 1
itemOverlayLayer.ZIndex = 1
itemOverlayLayer.Parent = gui

local main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Size = UDim2.fromOffset(PANEL_WIDTH, PANEL_HEIGHT)
main.Position = UDim2.fromScale(0.5, 0.5)
main.BackgroundColor3 = Theme.Bg
main.BorderSizePixel = 0
main.Active = true
main.ZIndex = 10
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Theme.Border
mainStroke.Thickness = 1.4
mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
mainStroke.Parent = main

local mainScale = Instance.new("UIScale")
mainScale.Scale = 0.05
mainScale.Parent = main

-- Transparent Header (prevents square corners poking outside rounded panel)
local top = Instance.new("Frame")
top.Name = "Header"
top.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
top.BackgroundTransparency = 1
top.BorderSizePixel = 0
top.Parent = main

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(7, 7)
dot.Position = UDim2.new(0, 14, 0.5, -3)
dot.BackgroundColor3 = Theme.White
dot.BorderSizePixel = 0
dot.Parent = top
Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(27, 0)
title.Size = UDim2.new(1, -104, 1, 0)
title.Font = Enum.Font.GothamBold
title.Text = "EVA | VIOLANCE DISTRICT"
title.TextColor3 = Theme.TextPrimary
title.TextSize = 12.5
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local headerDivider = Instance.new("Frame")
headerDivider.Size = UDim2.new(1, -24, 0, 1)
headerDivider.Position = UDim2.fromOffset(12, HEADER_HEIGHT - 1)
headerDivider.BackgroundColor3 = Theme.Divider
headerDivider.BorderSizePixel = 0
headerDivider.Parent = top

local function makeHeaderBtn(text, rightOffset)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(26, 26)
    btn.Position = UDim2.new(1, rightOffset, 0.5, -13)
    btn.BackgroundColor3 = Theme.Card
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.Text = text
    btn.TextColor3 = Theme.TextPrimary
    btn.TextSize = 14
    btn.AutoButtonColor = false
    btn.Parent = top
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
    local st = Instance.new("UIStroke")
    st.Color = Theme.Border
    st.Thickness = 1
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    st.Parent = btn
    return btn
end

local minBtn = makeHeaderBtn("–", -66)
local closeBtn = makeHeaderBtn("×", -36)

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Position = UDim2.fromOffset(12, HEADER_HEIGHT + 8)
tabBar.Size = UDim2.new(1, -24, 0, 32)
tabBar.BackgroundColor3 = Theme.Surface
tabBar.BorderSizePixel = 0
tabBar.Parent = main
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)

local tabBarStroke = Instance.new("UIStroke")
tabBarStroke.Color = Theme.Border
tabBarStroke.Thickness = 1
tabBarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
tabBarStroke.Parent = tabBar

local tabPadding = Instance.new("UIPadding")
tabPadding.PaddingLeft = UDim.new(0, 3)
tabPadding.PaddingRight = UDim.new(0, 3)
tabPadding.PaddingTop = UDim.new(0, 3)
tabPadding.PaddingBottom = UDim.new(0, 3)
tabPadding.Parent = tabBar

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabLayout.Padding = UDim.new(0, 4)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

-- Pages Container
local pagesHolder = Instance.new("Frame")
pagesHolder.Name = "Pages"
pagesHolder.Position = UDim2.fromOffset(0, HEADER_HEIGHT + 46)
pagesHolder.Size = UDim2.new(1, 0, 1, -(HEADER_HEIGHT + 58))
pagesHolder.BackgroundTransparency = 1
pagesHolder.ClipsDescendants = true
pagesHolder.Parent = main

local tabs = {}
local onSettingChangedCallbacks = {}

local function selectTab(target)
    for _, t in ipairs(tabs) do
        local isSelected = (t == target)
        t.page.Visible = isSelected
        TweenService:Create(t.button, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = isSelected and Theme.White or Theme.Surface,
            BackgroundTransparency = isSelected and 0 or 1,
            TextColor3 = isSelected and Theme.Black or Theme.TextMuted,
        }):Play()
    end
end

local function createTab(name, count)
    local btn = Instance.new("TextButton")
    btn.Name = "Tab_" .. name
    btn.Size = UDim2.new(1 / count, -3, 1, 0)
    btn.BackgroundColor3 = Theme.Surface
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.Text = name
    btn.TextColor3 = Theme.TextMuted
    btn.TextSize = 11.5
    btn.AutoButtonColor = false
    btn.Parent = tabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "Page_" .. name
    scroll.Size = UDim2.fromScale(1, 1)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ClipsDescendants = true
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = Theme.White
    scroll.ScrollBarImageTransparency = 0.55
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.fromOffset(0, 0)
    scroll.Visible = false
    scroll.Parent = pagesHolder

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.Parent = scroll

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll

    local tabObj = { name = name, button = btn, page = scroll, layout = layout }
    table.insert(tabs, tabObj)

    track(btn.MouseButton1Click:Connect(function()
        selectTab(tabObj)
    end))

    return tabObj
end

-- Component Builders
local function addSection(tabObj, text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 18)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.Text = string.upper(text)
    label.TextColor3 = Theme.TextMuted
    label.TextSize = 10.5
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = tabObj.page
    return label
end

local function addRow(tabObj, labelText)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Theme.Card
    row.BorderSizePixel = 0
    row.Parent = tabObj.page
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local st = Instance.new("UIStroke")
    st.Color = Theme.Border
    st.Thickness = 1
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    st.Parent = row

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(12, 0)
    label.Size = UDim2.new(1, -110, 1, 0)
    label.Font = Enum.Font.GothamMedium
    label.Text = labelText
    label.TextColor3 = Theme.TextPrimary
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    return row
end

local function addToggle(tabObj, labelText, settingKey)
    local row = addRow(tabObj, labelText)

    local switch = Instance.new("TextButton")
    switch.Size = UDim2.fromOffset(38, 20)
    switch.Position = UDim2.new(1, -50, 0.5, -10)
    switch.BackgroundColor3 = Theme.TrackOff
    switch.BorderSizePixel = 0
    switch.Text = ""
    switch.AutoButtonColor = false
    switch.Parent = row
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.Position = UDim2.fromOffset(3, 3)
    knob.BackgroundColor3 = Theme.KnobOff
    knob.BorderSizePixel = 0
    knob.Parent = switch
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function refresh(instant)
        local on = Settings[settingKey] == true
        local goalSwitch = { BackgroundColor3 = on and Theme.White or Theme.TrackOff }
        local goalKnob = {
            Position = on and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = on and Theme.Black or Theme.KnobOff,
        }
        if instant then
            switch.BackgroundColor3 = goalSwitch.BackgroundColor3
            knob.Position = goalKnob.Position
            knob.BackgroundColor3 = goalKnob.BackgroundColor3
        else
            local ti = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            TweenService:Create(switch, ti, goalSwitch):Play()
            TweenService:Create(knob, ti, goalKnob):Play()
        end
    end

    track(switch.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        refresh(false)
        local cb = onSettingChangedCallbacks[settingKey]
        if cb then pcall(cb, Settings[settingKey]) end
    end))
    refresh(true)
end

local function addCycle(tabObj, labelText, settingKey, options)
    local row = addRow(tabObj, labelText)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(82, 24)
    btn.Position = UDim2.new(1, -94, 0.5, -12)
    btn.BackgroundColor3 = Theme.Surface
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextColor3 = Theme.White
    btn.TextSize = 11
    btn.AutoButtonColor = false
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local st = Instance.new("UIStroke")
    st.Color = Theme.Border
    st.Thickness = 1
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    st.Parent = btn

    local function refresh()
        btn.Text = tostring(Settings[settingKey])
    end

    track(btn.MouseButton1Click:Connect(function()
        local idx = table.find(options, Settings[settingKey]) or 1
        Settings[settingKey] = options[(idx % #options) + 1]
        refresh()
        local cb = onSettingChangedCallbacks[settingKey]
        if cb then pcall(cb, Settings[settingKey]) end
    end))
    refresh()
end

local function addStepper(tabObj, labelText, settingKey, minVal, maxVal, suffix, step)
    local row = addRow(tabObj, labelText)
    local inc = step or 1

    local minus = Instance.new("TextButton")
    minus.Size = UDim2.fromOffset(24, 24)
    minus.Position = UDim2.new(1, -108, 0.5, -12)
    minus.BackgroundColor3 = Theme.Surface
    minus.BorderSizePixel = 0
    minus.Font = Enum.Font.GothamBold
    minus.Text = "–"
    minus.TextColor3 = Theme.White
    minus.TextSize = 13
    minus.AutoButtonColor = false
    minus.Parent = row
    Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 6)
    local ms = Instance.new("UIStroke")
    ms.Color = Theme.Border
    ms.Thickness = 1
    ms.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ms.Parent = minus

    local valLbl = Instance.new("TextLabel")
    valLbl.BackgroundTransparency = 1
    valLbl.Size = UDim2.fromOffset(42, 24)
    valLbl.Position = UDim2.new(1, -80, 0.5, -12)
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextColor3 = Theme.White
    valLbl.TextSize = 11.5
    valLbl.Parent = row

    local plus = Instance.new("TextButton")
    plus.Size = UDim2.fromOffset(24, 24)
    plus.Position = UDim2.new(1, -36, 0.5, -12)
    plus.BackgroundColor3 = Theme.Surface
    plus.BorderSizePixel = 0
    plus.Font = Enum.Font.GothamBold
    plus.Text = "+"
    plus.TextColor3 = Theme.White
    plus.TextSize = 13
    plus.AutoButtonColor = false
    plus.Parent = row
    Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 6)
    local ps = Instance.new("UIStroke")
    ps.Color = Theme.Border
    ps.Thickness = 1
    ps.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ps.Parent = plus

    local function refresh()
        valLbl.Text = tostring(Settings[settingKey]) .. (suffix or "")
    end

    track(minus.MouseButton1Click:Connect(function()
        Settings[settingKey] = math.max(minVal, Settings[settingKey] - inc)
        refresh()
        local cb = onSettingChangedCallbacks[settingKey]
        if cb then pcall(cb, Settings[settingKey]) end
    end))
    track(plus.MouseButton1Click:Connect(function()
        Settings[settingKey] = math.min(maxVal, Settings[settingKey] + inc)
        refresh()
        local cb = onSettingChangedCallbacks[settingKey]
        if cb then pcall(cb, Settings[settingKey]) end
    end))
    refresh()
end

-- Build 3 Clean Tabs
local combatTab = createTab("Combat", 3)
local playerEspTab = createTab("Player ESP", 3)
local worldEspTab = createTab("World ESP", 3)

-- Tab 1: Combat & Helpers
addSection(combatTab, "Auto Parry")
addToggle(combatTab, "Auto Parry", "AutoParry")
addToggle(combatTab, "Range Circle", "DrawCircle")
addStepper(combatTab, "Parry Distance", "ParryRange", 6, 30, " st", 1)
addCycle(combatTab, "Parry Mode", "ParryMode", { "Auto", "PC", "Mobile" })

addSection(combatTab, "Skill Check")
addToggle(combatTab, "Auto Skill Check", "AutoSkillCheck")
addCycle(combatTab, "Skill Check Mode", "AutoSkillCheckMode", { "Great", "Legit", "Good" })
addToggle(combatTab, "Auto Bear Trap Escape", "AutoBearTrapEscape")

-- Tab 2: Player ESP & Info
addSection(playerEspTab, "Master Control")
addToggle(playerEspTab, "ESP Master", "espEnabled")

addSection(playerEspTab, "Players")
addToggle(playerEspTab, "Killer Aura", "showKiller")
addToggle(playerEspTab, "Survivor Aura", "showSurvivors")
addToggle(playerEspTab, "Player Names", "showNames")
addToggle(playerEspTab, "Show Distance", "showDistance")
addToggle(playerEspTab, "Survivor Items", "showSurvivorItems")

addSection(playerEspTab, "Chams")
addToggle(playerEspTab, "Player Chams", "chamsEnabled")
addStepper(playerEspTab, "Chams Opacity", "chamsOpacity", 10, 90, "%", 5)

addSection(playerEspTab, "Info & Alerts")
addToggle(playerEspTab, "Killer Info Card", "killerInfoCard")
addToggle(playerEspTab, "Killer Skill Alert", "killerSkillAlert")

-- Tab 3: World ESP
addSection(worldEspTab, "Objectives")
addToggle(worldEspTab, "Generator Aura", "showGens")
addToggle(worldEspTab, "Generator Progress", "showGenProg")
addToggle(worldEspTab, "Exit Aura", "showExits")
addToggle(worldEspTab, "Exit Progress", "showExitProg")
addToggle(worldEspTab, "Hatch Aura", "showHatch")

addSection(worldEspTab, "Map Objects")
addToggle(worldEspTab, "Window Aura", "showWindows")
addToggle(worldEspTab, "Pallet Aura", "showPallets")
addToggle(worldEspTab, "Hook Aura", "showHooks")
addToggle(worldEspTab, "Zombie Aura", "showZombies")
addToggle(worldEspTab, "Trap Aura", "showTraps")

selectTab(combatTab)

-- =====================================================================
-- FLOATING MINIMIZE ICON & SMOOTH ANIMATIONS
-- =====================================================================
local miniIcon = Instance.new("TextButton")
miniIcon.Name = "EVA_FloatingIcon"
miniIcon.AnchorPoint = Vector2.new(0.5, 0.5)
miniIcon.Size = UDim2.fromOffset(38, 38)
miniIcon.Position = UDim2.new(0, 34, 0.5, 0)
miniIcon.BackgroundColor3 = Theme.Bg
miniIcon.BorderSizePixel = 0
miniIcon.Text = ""
miniIcon.AutoButtonColor = false
miniIcon.Visible = false
miniIcon.Active = true
miniIcon.ZIndex = 12
miniIcon.Parent = gui
Instance.new("UICorner", miniIcon).CornerRadius = UDim.new(0, 12)

local iconStroke = Instance.new("UIStroke")
iconStroke.Color = Theme.White
iconStroke.Transparency = 0.25
iconStroke.Thickness = 1.3
iconStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
iconStroke.Parent = miniIcon

local iconScale = Instance.new("UIScale")
iconScale.Scale = 0.05
iconScale.Parent = miniIcon

local iconLabel = Instance.new("TextLabel")
iconLabel.BackgroundTransparency = 1
iconLabel.Size = UDim2.fromScale(1, 1)
iconLabel.Font = Enum.Font.GothamBlack
iconLabel.Text = "EVA"
iconLabel.TextColor3 = Theme.White
iconLabel.TextSize = 11
iconLabel.Parent = miniIcon

local iconDot = Instance.new("Frame")
iconDot.Size = UDim2.fromOffset(5, 5)
iconDot.Position = UDim2.new(1, -9, 0, 5)
iconDot.BackgroundColor3 = Theme.White
iconDot.BorderSizePixel = 0
iconDot.Parent = miniIcon
Instance.new("UICorner", iconDot).CornerRadius = UDim.new(1, 0)

local isMinimized = false
local animToken = 0

local function setMinimized(state)
    if isMinimized == state then return end
    isMinimized = state
    animToken += 1
    local myToken = animToken

    if state then
        local hideMain = TweenService:Create(
            mainScale,
            TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { Scale = 0.05 }
        )
        hideMain:Play()
        hideMain.Completed:Connect(function()
            if destroyed or myToken ~= animToken then return end
            main.Visible = false
            miniIcon.Visible = true
            iconScale.Scale = 0.05
            TweenService:Create(
                iconScale,
                TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { Scale = 1 }
            ):Play()
        end)
    else
        local hideIcon = TweenService:Create(
            iconScale,
            TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { Scale = 0.05 }
        )
        hideIcon:Play()
        hideIcon.Completed:Connect(function()
            if destroyed or myToken ~= animToken then return end
            miniIcon.Visible = false
            main.Visible = true
            mainScale.Scale = 0.05
            TweenService:Create(
                mainScale,
                TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { Scale = BASE_SCALE }
            ):Play()
        end)
    end
end

TweenService:Create(
    mainScale,
    TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    { Scale = BASE_SCALE }
):Play()

track(minBtn.MouseButton1Click:Connect(function()
    setMinimized(true)
end))

track(miniIcon.MouseEnter:Connect(function()
    if isMinimized then
        TweenService:Create(iconScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.08 }):Play()
    end
end))
track(miniIcon.MouseLeave:Connect(function()
    if isMinimized then
        TweenService:Create(iconScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
    end
end))

track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        setMinimized(not isMinimized)
    end
end))

-- Drag Main Window
do
    local dragging, dragStart, startPos
    track(top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- Drag & Tap Floating Icon
do
    local dragging, dragStart, startPos, moved
    track(miniIcon.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = miniIcon.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then
                moved = true
            end
            if moved then
                miniIcon.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            if not moved then
                setMinimized(false)
            end
        end
    end))
end

-- =====================================================================
-- SHARED HELPERS
-- =====================================================================
local cachedMobile, cachedMobileAt = nil, 0
local function isMobilePlatform()
    local now = os.clock()
    if cachedMobile ~= nil and (now - cachedMobileAt) < 5 then
        return cachedMobile
    end
    cachedMobileAt = now
    local platform = LocalPlayer:GetAttribute("platform")
    cachedMobile = (platform == "Mobile")
        or (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
    return cachedMobile
end

local function isKillerPlayer(plr, char)
    if plr.Team then
        local tn = plr.Team.Name:lower()
        if tn:find("killer") or tn:find("assas") then return true end
        if tn:find("survivor") or tn:find("sobrev") then return false end
    end
    if plr:GetAttribute("IsKiller") == true
        or (char and (char:GetAttribute("IsKiller") == true
            or char:GetAttribute("RoundKiller") == true
            or char:GetAttribute("MorphedKiller") ~= nil
            or char:GetAttribute("RankedMorphedKiller") ~= nil)) then
        return true
    end
    local role = plr:GetAttribute("Role") or (char and char:GetAttribute("Role"))
    if type(role) == "string" and role:lower():find("killer") then
        return true
    end
    if char and (char:FindFirstChild("Weapon") or char:FindFirstChild("Knife")) then
        return true
    end
    return false
end

local function isLocalKiller()
    return isKillerPlayer(LocalPlayer, LocalPlayer.Character)
end

local function isInActiveRound()
    local teamName = (LocalPlayer.Team and LocalPlayer.Team.Name or ""):lower()
    if teamName == "killer" or teamName == "survivors" or teamName == "survivor" then
        return true
    end
    local char = LocalPlayer.Character
    if char and (CollectionService:HasTag(char, "PlayingRound") or CollectionService:HasTag(char, "Killer")) then
        return true
    end
    return false
end

local function getLocalRootPos()
    local char = LocalPlayer.Character
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
    if root then return root.Position end
    local cam = workspace.CurrentCamera
    return cam and cam.CFrame.Position or nil
end

local function formatDistance(targetPos)
    if not Settings.showDistance or not targetPos then return "" end
    local myPos = getLocalRootPos()
    if not myPos then return "" end
    return string.format("[%dm]", math.floor((targetPos - myPos).Magnitude + 0.5))
end

-- =====================================================================
-- KILLER INFO CARD (MONOCHROME COMPACT - TOP LEFT, DRAGGABLE)
-- =====================================================================
do
    local cardDismissed = false
    local wasInRound = false

    local card = Instance.new("Frame")
    card.Name = "EVA_KillerInfoCard"
    card.Size = UDim2.fromOffset(300, 80)
    card.Position = UDim2.fromOffset(14, 14)
    card.BackgroundColor3 = Theme.Bg
    card.BackgroundTransparency = 0.06
    card.BorderSizePixel = 0
    card.Active = true
    card.Visible = false
    card.ZIndex = 8
    card.Parent = gui
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Theme.Border
    cardStroke.Thickness = 1.2
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Parent = card

    local cardScale = Instance.new("UIScale")
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize
    cardScale.Scale = (isMobilePlatform() or (vp and (vp.Y < 560 or vp.X < 900))) and 0.66 or 0.78
    cardScale.Parent = card

    local av = Instance.new("ImageLabel")
    av.Size = UDim2.fromOffset(56, 56)
    av.Position = UDim2.new(0, 12, 0.5, -28)
    av.BackgroundColor3 = Theme.Card
    av.BorderSizePixel = 0
    av.Parent = card
    Instance.new("UICorner", av).CornerRadius = UDim.new(0, 9)
    local avStroke = Instance.new("UIStroke")
    avStroke.Color = Color3.fromRGB(220, 65, 75)
    avStroke.Thickness = 1.3
    avStroke.Parent = av

    local tagLbl = Instance.new("TextLabel")
    tagLbl.BackgroundTransparency = 1
    tagLbl.Position = UDim2.fromOffset(78, 9)
    tagLbl.Size = UDim2.new(1, -150, 0, 14)
    tagLbl.Font = Enum.Font.GothamBold
    tagLbl.TextSize = 10
    tagLbl.TextColor3 = Color3.fromRGB(240, 155, 85)
    tagLbl.TextXAlignment = Enum.TextXAlignment.Left
    tagLbl.Text = "NEXT KILLER"
    tagLbl.Parent = card

    local kNameLbl = Instance.new("TextLabel")
    kNameLbl.AutoLocalize = false
    kNameLbl.BackgroundTransparency = 1
    kNameLbl.Position = UDim2.fromOffset(78, 24)
    kNameLbl.Size = UDim2.new(1, -155, 0, 20)
    kNameLbl.Font = Enum.Font.GothamBlack
    kNameLbl.TextSize = 14.5
    kNameLbl.TextColor3 = Theme.White
    kNameLbl.TextXAlignment = Enum.TextXAlignment.Left
    kNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    kNameLbl.Text = "UNKNOWN"
    kNameLbl.Parent = card

    local pNameLbl = Instance.new("TextLabel")
    pNameLbl.BackgroundTransparency = 1
    pNameLbl.Position = UDim2.fromOffset(78, 44)
    pNameLbl.Size = UDim2.new(1, -90, 0, 14)
    pNameLbl.Font = Enum.Font.Gotham
    pNameLbl.TextSize = 11
    pNameLbl.TextColor3 = Theme.TextPrimary
    pNameLbl.TextXAlignment = Enum.TextXAlignment.Left
    pNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    pNameLbl.Text = ""
    pNameLbl.Parent = card

    local statLbl = Instance.new("TextLabel")
    statLbl.BackgroundTransparency = 1
    statLbl.Position = UDim2.fromOffset(78, 59)
    statLbl.Size = UDim2.new(1, -90, 0, 13)
    statLbl.Font = Enum.Font.Gotham
    statLbl.TextSize = 10
    statLbl.TextColor3 = Theme.TextMuted
    statLbl.TextXAlignment = Enum.TextXAlignment.Left
    statLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statLbl.Text = ""
    statLbl.Parent = card

    local platLbl = Instance.new("TextLabel")
    platLbl.BackgroundTransparency = 1
    platLbl.Position = UDim2.new(1, -98, 0, 9)
    platLbl.Size = UDim2.fromOffset(70, 14)
    platLbl.Font = Enum.Font.GothamBold
    platLbl.TextSize = 10
    platLbl.TextColor3 = Theme.TextMuted
    platLbl.TextXAlignment = Enum.TextXAlignment.Right
    platLbl.Text = "PC"
    platLbl.Parent = card

    local chanceLbl = Instance.new("TextLabel")
    chanceLbl.BackgroundTransparency = 1
    chanceLbl.Position = UDim2.new(1, -104, 0, 25)
    chanceLbl.Size = UDim2.fromOffset(92, 16)
    chanceLbl.Font = Enum.Font.GothamBold
    chanceLbl.TextSize = 11
    chanceLbl.TextColor3 = Theme.White
    chanceLbl.TextXAlignment = Enum.TextXAlignment.Right
    chanceLbl.Text = ""
    chanceLbl.Parent = card

    local dismissBtn = Instance.new("TextButton")
    dismissBtn.Size = UDim2.fromOffset(20, 20)
    dismissBtn.Position = UDim2.new(1, -24, 0, 5)
    dismissBtn.BackgroundTransparency = 1
    dismissBtn.Font = Enum.Font.GothamBold
    dismissBtn.TextSize = 13
    dismissBtn.TextColor3 = Theme.TextMuted
    dismissBtn.Text = "×"
    dismissBtn.Parent = card
    track(dismissBtn.MouseButton1Click:Connect(function()
        cardDismissed = true
        card.Visible = false
    end))

    -- Drag Killer Info Card
    local dragging, dragStart, startPos
    track(card.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = card.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            card.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    onSettingChangedCallbacks["killerInfoCard"] = function(on)
        if on then
            cardDismissed = false
        else
            card.Visible = false
        end
    end

    task.spawn(function()
        while not destroyed do
            task.wait(0.8)
            if destroyed then break end
            pcall(function()
                local inRound = isInActiveRound()
                if inRound ~= wasInRound then
                    wasInRound = inRound
                    if not inRound then
                        cardDismissed = false
                    end
                end

                if inRound or not Settings.killerInfoCard or cardDismissed then
                    card.Visible = false
                    return
                end

                local targetPlr, isActive = nil, false
                local chancePct, tieCount = nil, 1

                for _, plr in ipairs(Players:GetPlayers()) do
                    if isKillerPlayer(plr, plr.Character) or plr:GetAttribute("RankedRole") == "Killer" then
                        targetPlr = plr
                        isActive = isKillerPlayer(plr, plr.Character)
                        break
                    end
                end

                if not targetPlr then
                    local maxChance, totalChance, ties = -1, 0, 0
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr:GetAttribute("InitDone") == true and plr:GetAttribute("AllowKiller") == true then
                            local ch = tonumber(plr:GetAttribute("KillerChance")) or 0
                            totalChance += ch
                            if ch > maxChance then
                                maxChance = ch
                                targetPlr = plr
                                ties = 1
                            elseif ch == maxChance then
                                ties += 1
                                if plr == LocalPlayer then
                                    targetPlr = plr
                                end
                            end
                        end
                    end
                    tieCount = ties
                    if totalChance > 0 and maxChance > 0 then
                        chancePct = math.floor((maxChance / totalChance) * 100 + 0.5)
                    end
                end

                if targetPlr and targetPlr.Parent then
                    card.Visible = true
                    local char = targetPlr.Character
                    local kChar = tostring(
                        (char and char:GetAttribute("MorphedKiller"))
                        or targetPlr:GetAttribute("RankedKiller")
                        or targetPlr:GetAttribute("SelectedKiller")
                        or "Killer"
                    )
                    local plat = tostring(targetPlr:GetAttribute("platform") or "PC")
                    local chance = tonumber(targetPlr:GetAttribute("KillerChance"))
                    local mmr = tonumber(targetPlr:GetAttribute("MMR")) or tonumber(targetPlr:GetAttribute("Rating"))
                    local ls = targetPlr:FindFirstChild("leaderstats")
                    local lv = tonumber(targetPlr:GetAttribute("Level")) or (ls and ls:FindFirstChild("Level") and ls.Level.Value)
                    local screws = tonumber(targetPlr:GetAttribute("Screws")) or (ls and ls:FindFirstChild("Screws") and ls.Screws.Value)

                    av.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(targetPlr.UserId) .. "&w=100&h=100"
                    if isActive then
                        tagLbl.Text = "ACTIVE KILLER"
                    elseif targetPlr == LocalPlayer then
                        tagLbl.Text = (tieCount > 1) and ("NEXT KILLER (YOU • TIE x" .. tieCount .. ")") or "NEXT KILLER (YOU)"
                    else
                        tagLbl.Text = (tieCount > 1) and ("NEXT KILLER (TIE x" .. tieCount .. ")") or "NEXT KILLER"
                    end

                    kNameLbl.Text = "THE " .. string.upper(kChar)
                    pNameLbl.Text = targetPlr.DisplayName .. " (@" .. targetPlr.Name .. ")"
                    platLbl.Text = plat

                    if mmr then
                        chanceLbl.Text = tostring(mmr) .. " MMR"
                    elseif chance then
                        if (not isActive) and chancePct then
                            chanceLbl.Text = string.format("Chance %d (%d%%)", chance, chancePct)
                        else
                            chanceLbl.Text = "Chance " .. tostring(chance)
                        end
                    else
                        chanceLbl.Text = ""
                    end

                    local stats = {}
                    if lv then table.insert(stats, "Lv. " .. tostring(lv)) end
                    if screws then table.insert(stats, tostring(screws) .. " Screws") end
                    statLbl.Text = (#stats > 0) and table.concat(stats, " • ") or ("ID: " .. tostring(targetPlr.UserId))
                else
                    card.Visible = false
                end
            end)
        end
    end)
end

-- =====================================================================
-- KILLER SKILL ALERT (PORTED FROM vd.lua MaskAlert - TOP CENTER PILL)
-- =====================================================================
do
    local alertPill = Instance.new("Frame")
    alertPill.Name = "EVA_KillerSkillAlert"
    alertPill.AnchorPoint = Vector2.new(0.5, 0)
    alertPill.Size = UDim2.fromOffset(290, 34)
    alertPill.Position = UDim2.new(0.5, 0, 0, 14)
    alertPill.BackgroundColor3 = Theme.Bg
    alertPill.BackgroundTransparency = 0.08
    alertPill.BorderSizePixel = 0
    alertPill.Visible = false
    alertPill.ZIndex = 9
    alertPill.Parent = gui
    Instance.new("UICorner", alertPill).CornerRadius = UDim.new(0, 10)

    local alertStroke = Instance.new("UIStroke")
    alertStroke.Color = Color3.fromRGB(255, 75, 95)
    alertStroke.Thickness = 1.3
    alertStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    alertStroke.Parent = alertPill

    local alertAccent = Instance.new("Frame")
    alertAccent.Size = UDim2.new(0, 3, 1, -10)
    alertAccent.Position = UDim2.fromOffset(7, 5)
    alertAccent.BackgroundColor3 = Color3.fromRGB(255, 75, 95)
    alertAccent.BorderSizePixel = 0
    alertAccent.Parent = alertPill
    Instance.new("UICorner", alertAccent).CornerRadius = UDim.new(1, 0)

    local alertText = Instance.new("TextLabel")
    alertText.Size = UDim2.new(1, -22, 1, 0)
    alertText.Position = UDim2.fromOffset(16, 0)
    alertText.BackgroundTransparency = 1
    alertText.Font = Enum.Font.GothamBold
    alertText.TextSize = 12
    alertText.TextColor3 = Theme.White
    alertText.TextXAlignment = Enum.TextXAlignment.Left
    alertText.TextTruncate = Enum.TextTruncate.AtEnd
    alertText.Text = ""
    alertText.Parent = alertPill

    local lastAlertAt = {}
    local alertToken = 0

    local function showSkillAlert(key, msg, color)
        if destroyed or not Settings.killerSkillAlert or isLocalKiller() then return end
        local teamName = (LocalPlayer.Team and LocalPlayer.Team.Name or ""):lower()
        if teamName == "spectator" or teamName == "lobby" or teamName == "" then return end

        local now = tick()
        if lastAlertAt[key] and (now - lastAlertAt[key]) < 1.6 then return end
        lastAlertAt[key] = now

        local col = color or Color3.fromRGB(255, 75, 95)
        alertText.Text = msg
        alertAccent.BackgroundColor3 = col
        alertStroke.Color = col
        alertPill.Visible = true

        alertToken += 1
        local myTok = alertToken
        task.delay(2.6, function()
            if not destroyed and myTok == alertToken then
                alertPill.Visible = false
            end
        end)
    end

    onSettingChangedCallbacks["killerSkillAlert"] = function(on)
        if not on then alertPill.Visible = false end
    end

    local killerRemoteAlerts = {
        Jason = {
            LakeMist = { "SLASHER Skill: Lake Mist", Color3.fromRGB(115, 225, 255) },
            Pursuit = { "SLASHER Skill: Pursuit!", Color3.fromRGB(255, 80, 95) },
        },
        Abysswalker = {
            corrupt = { "ABYSSWALKER Skill: Corrupt Wave!", Color3.fromRGB(185, 90, 255) },
            visualize = { "ABYSSWALKER Skill: Dark Wave!", Color3.fromRGB(185, 90, 255) },
        },
        Veil = {
            Spearthrow = { "VEIL Skill: Spear Throw!", Color3.fromRGB(90, 210, 255) },
            visualize = { "VEIL Skill: Spear Throw!", Color3.fromRGB(90, 210, 255) },
            EchoVoid_Trigger = { "VEIL Skill: Echo Void!", Color3.fromRGB(165, 110, 255) },
        },
        Butcher = {
            PlaceTrap = { "BUTCHER Skill: Bear Trap!", Color3.fromRGB(255, 130, 55) },
            ChainThrow = { "BUTCHER Skill: Chain Throw!", Color3.fromRGB(255, 85, 75) },
        },
        Stalker = {
            EvolveStage = { "STALKER Skill: Stage Up!", Color3.fromRGB(255, 65, 85) },
            grab = { "STALKER Skill: Grab Lunge!", Color3.fromRGB(255, 55, 75) },
            StartGrabHitbox = { "STALKER Skill: Grab Lunge!", Color3.fromRGB(255, 55, 75) },
        },
        Masked = {
            Activatepower = { "MASKED Skill: Power Active!", Color3.fromRGB(255, 110, 60) },
            alexattack = { "MASKED Skill: Dash Slash!", Color3.fromRGB(255, 70, 85) },
        },
        Killer = {
            ActivatePower = { "KILLER Skill: Frenzy!", Color3.fromRGB(255, 65, 95) },
        },
        Hidden = {
            M2 = { "HIDDEN Skill: M2 Dash!", Color3.fromRGB(160, 120, 255) },
            Leap = { "HIDDEN Skill: Leap!", Color3.fromRGB(160, 120, 255) },
        },
        Cure = {
            ThrowFlask = { "CURE Skill: Throw Flask!", Color3.fromRGB(70, 255, 145) },
            VisualizeFlask = { "CURE Skill: Throw Flask!", Color3.fromRGB(70, 255, 145) },
            PrepareFlask = { "CURE Skill: Preparing Flask!", Color3.fromRGB(70, 255, 145) },
            inject = { "CURE Skill: Summon Zombie!", Color3.fromRGB(70, 255, 145) },
        },
    }

    pcall(function()
        local rem = ReplicatedStorage:FindFirstChild("Remotes")
        local killersRem = rem and rem:FindFirstChild("Killers")
        if not killersRem then return end
        for folderName, events in pairs(killerRemoteAlerts) do
            local folder = killersRem:FindFirstChild(folderName)
            if folder then
                for evName, info in pairs(events) do
                    local ev = folder:FindFirstChild(evName)
                    if ev and ev:IsA("RemoteEvent") then
                        track(ev.OnClientEvent:Connect(function()
                            showSkillAlert(folderName .. "_" .. evName, info[1], info[2])
                        end))
                    end
                end
            end
        end
    end)

    local watchedKillers = setmetatable({}, { __mode = "k" })
    local function watchKillerChar(char)
        if not char or not char:IsA("Model") or watchedKillers[char] then return end
        watchedKillers[char] = true
        local prev = {
            Beartraps = tonumber(char:GetAttribute("Beartraps")),
            ChainThrows = tonumber(char:GetAttribute("ChainThrows")),
            Stage = tonumber(char:GetAttribute("Stage")) or 0,
        }
        local kLabel = string.upper(tostring(char:GetAttribute("MorphedKiller") or "KILLER"))
        track(char.AttributeChanged:Connect(function(attr)
            if destroyed or not Settings.killerSkillAlert or isLocalKiller() then return end
            local val = char:GetAttribute(attr)
            local low = attr:lower()
            kLabel = string.upper(tostring(char:GetAttribute("MorphedKiller") or kLabel))

            if attr == "ChainWindupAt" or (attr == "ChainInUse" and val == true) then
                showSkillAlert("Butcher_Chain", "BUTCHER Skill: Chain Throw!", Color3.fromRGB(255, 85, 75))
            elseif attr == "Beartraps" then
                local n = tonumber(val)
                if n and prev.Beartraps and n < prev.Beartraps then
                    showSkillAlert("Butcher_Trap", "BUTCHER Skill: Bear Trap!", Color3.fromRGB(255, 130, 55))
                end
                prev.Beartraps = n
            elseif attr == "ChainThrows" then
                local n = tonumber(val)
                if n and prev.ChainThrows and n < prev.ChainThrows then
                    showSkillAlert("Butcher_Chain", "BUTCHER Skill: Chain Throw!", Color3.fromRGB(255, 85, 75))
                end
                prev.ChainThrows = n
            elseif attr == "CorruptWindupAt" or attr == "CorruptWaveAt" then
                showSkillAlert("Abyss_Wave", "ABYSSWALKER Skill: Corrupt Wave!", Color3.fromRGB(185, 90, 255))
            elseif attr == "Stage" then
                local n = tonumber(val) or 0
                if n > prev.Stage and prev.Stage > 0 then
                    showSkillAlert("Stalker_Stage", "STALKER Skill: Stage " .. tostring(n) .. "!", Color3.fromRGB(255, 65, 85))
                end
                prev.Stage = n
            elseif attr == "Stalking" and val == true then
                showSkillAlert("Stalker_Stalk", "STALKER Skill: Stalking!", Color3.fromRGB(255, 145, 75))
            elseif attr == "Grabbing" and val == true then
                showSkillAlert("Stalker_Grab", "STALKER Skill: Grab Lunge!", Color3.fromRGB(255, 55, 75))
            elseif (low:find("mist") or low:find("cloak") or low:find("invis")) and (val == true or (type(val) == "number" and val > 1000)) then
                showSkillAlert(kLabel .. "_Mist", kLabel .. " Skill: Stealth/Mist!", Color3.fromRGB(115, 225, 255))
            elseif (low:find("pursuit") or low:find("frenzy") or low:find("rage") or low:find("chainsaw") or low:find("poweractive")) and (val == true or (type(val) == "number" and val > 1000)) then
                showSkillAlert(kLabel .. "_Power", kLabel .. " Skill: Power Active!", Color3.fromRGB(255, 75, 95))
            elseif (low:find("leap") or low:find("dashing")) and val == true then
                showSkillAlert(kLabel .. "_Dash", kLabel .. " Skill: Dash/Leap!", Color3.fromRGB(165, 115, 255))
            elseif (low:find("spear") or low:find("echovoid")) and (val == true or (type(val) == "number" and val > 1000)) then
                showSkillAlert("Veil_Skill", "VEIL Skill: Spear/Void!", Color3.fromRGB(90, 210, 255))
            elseif low:find("flask") and (val == true or (type(val) == "number" and val > 1000)) then
                showSkillAlert("Cure_Flask", "CURE Skill: Throw Flask!", Color3.fromRGB(70, 255, 145))
            elseif (low:find("windupat") or low:find("waveat") or low:find("castat") or low:find("throwat") or low:find("skillat") or low:find("abilityat")) and (type(val) == "number" and val > 1000) then
                showSkillAlert(kLabel .. "_" .. attr, kLabel .. " Used Skill!", Color3.fromRGB(255, 95, 120))
            end
        end))
    end

    track(workspace.ChildAdded:Connect(function(child)
        if destroyed or not Settings.killerSkillAlert or isLocalKiller() then return end
        if child.Name == "FlaskZone" then
            showSkillAlert("Cure_Flask", "CURE Skill: Flask Zone!", Color3.fromRGB(70, 255, 145))
        elseif child.Name == "Wave" then
            showSkillAlert("Abyss_Wave", "ABYSSWALKER Skill: Dark Wave!", Color3.fromRGB(185, 90, 255))
        end
    end))
    track(CollectionService:GetInstanceAddedSignal("049-2"):Connect(function()
        showSkillAlert("Cure_Zombie", "CURE Skill: Summon Zombie!", Color3.fromRGB(70, 255, 145))
    end))
    track(CollectionService:GetInstanceAddedSignal("BearTrap"):Connect(function()
        showSkillAlert("Butcher_Trap", "BUTCHER Skill: Bear Trap!", Color3.fromRGB(255, 130, 55))
    end))

    task.spawn(function()
        while not destroyed do
            task.wait(0.8)
            if destroyed then break end
            if Settings.killerSkillAlert and not isLocalKiller() then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character and (isKillerPlayer(plr, plr.Character) or plr.Character:GetAttribute("MorphedKiller") ~= nil) then
                        watchKillerChar(plr.Character)
                    end
                end
            end
        end
    end)
end

-- =====================================================================
-- COMPLETE AUTO SKILL CHECK SYSTEM (PORTED DIRECTLY FROM vd.lua)
-- =====================================================================
local updateSkillCheck
do
    local skillState = {
        hitting = false,
        lastGoal = nil,
        legitTargetDiff = nil,
        lastTrapTry = 0,
        cachedNestedGui = nil,
        lastNestedScan = 0,
        remoteActiveUntil = 0,
        lastRemoteToken = nil,
        kingScourgeActive = false,
        kingScourgeEvent = nil,
        kingScourgeUntil = 0,
        lastGenModel = nil,
        lastGenPoint = nil,
        lastRepairAt = 0,
        stuckAnchorSince = 0,
        trapSavedClickHold = nil,
    }

    local function isGenFinished(gen)
        if not gen or not gen.Parent then return true end
        if gen:GetAttribute("Finished") == true
            or gen:GetAttribute("Completed") == true
            or gen:GetAttribute("Repaired") == true then
            return true
        end
        local prog = tonumber(gen:GetAttribute("RepairProgress")) or tonumber(gen:GetAttribute("Progress"))
        if prog and prog >= 100 then return true end
        if gen.Parent then
            local pProg = tonumber(gen.Parent:GetAttribute("RepairProgress")) or tonumber(gen.Parent:GetAttribute("Progress"))
            if pProg and pProg >= 100 then return true end
        end
        for _, child in ipairs(gen:GetChildren()) do
            local cProg = tonumber(child:GetAttribute("RepairProgress")) or tonumber(child:GetAttribute("Progress"))
            if cProg and cProg >= 100 then return true end
        end
        return false
    end

    local function cancelSkillTweens(remoteEvent)
        if not remoteEvent then return end
        if type(getconnections) == "function" and debug and type(debug.getupvalues) == "function" then
            pcall(function()
                local function scanFunc(fn, depth)
                    if not fn or (type(iscclosure) == "function" and iscclosure(fn)) then return end
                    local ok, upvals = pcall(debug.getupvalues, fn)
                    if not ok or type(upvals) ~= "table" then return end
                    for _, val in pairs(upvals) do
                        if typeof(val) == "Instance" and val:IsA("Tween") then
                            pcall(function() val:Cancel() end)
                        elseif depth > 0 and type(val) == "function" then
                            scanFunc(val, depth - 1)
                        end
                    end
                end
                for _, conn in ipairs(getconnections(remoteEvent.OnClientEvent)) do
                    scanFunc(conn.Function, 2)
                end
            end)
        end
    end

    local function pressSkillCheckInput(isTrap)
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local firedMobile = false

        if pg and isMobilePlatform() then
            local survMob = pg:FindFirstChild("Survivor-mob")
            local controls = survMob and survMob:FindFirstChild("Controls")
            local actionBtn = controls and controls:FindFirstChild("action")
            if actionBtn and actionBtn.Visible then
                if typeof(getconnections) == "function" then
                    pcall(function()
                        local conns = getconnections(actionBtn.MouseButton1Down)
                        if type(conns) == "table" and #conns > 0 then
                            if typeof(firesignal) == "function" then
                                firesignal(actionBtn.MouseButton1Down, 0, 0)
                                firedMobile = true
                                task.delay(0.03, function() pcall(firesignal, actionBtn.MouseButton1Up, 0, 0) end)
                            else
                                for _, conn in ipairs(conns) do
                                    conn:Fire(0, 0)
                                    firedMobile = true
                                end
                                task.delay(0.03, function()
                                    pcall(function()
                                        for _, conn in ipairs(getconnections(actionBtn.MouseButton1Up)) do
                                            conn:Fire(0, 0)
                                        end
                                    end)
                                end)
                            end
                        end
                    end)
                elseif typeof(firesignal) == "function" then
                    pcall(function()
                        firesignal(actionBtn.MouseButton1Down, 0, 0)
                        firedMobile = true
                        task.delay(0.03, function() pcall(firesignal, actionBtn.MouseButton1Up, 0, 0) end)
                    end)
                end
            end
        end

        if firedMobile and not isTrap then return end

        local kb = LocalPlayer:GetAttribute("kb_skillcheck")
        if kb == "MouseButton1" and VirtualInputManager then
            pcall(function()
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                task.delay(0.04, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1) end) end)
            end)
        else
            local keyCode = Enum.KeyCode.Space
            if kb and Enum.KeyCode[kb] then keyCode = Enum.KeyCode[kb] end
            if VirtualInputManager then
                pcall(function()
                    VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
                    task.delay(0.02, function() pcall(function() VirtualInputManager:SendKeyEvent(false, keyCode, false, game) end) end)
                end)
            elseif keypress and keyrelease then
                pcall(function()
                    keypress(keyCode.Value)
                    task.delay(0.02, function() pcall(keyrelease, keyCode.Value) end)
                end)
            end
        end
    end

    local function completeGreatSkillCheck(remoteEvent, isGen, callback)
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local checkFrame = nil
        if pg then
            local scGui = pg:FindFirstChild("SkillCheckPromptGui") or pg:FindFirstChild("SkillCheckPromptGui-con")
            checkFrame = scGui and scGui:FindFirstChild("Check")
        end

        cancelSkillTweens(remoteEvent)

        if checkFrame then
            local line = checkFrame:FindFirstChild("Line")
            local goal = checkFrame:FindFirstChild("Goal")
            if line and goal then
                line.Rotation = 109 + goal.Rotation
            end
        end

        pressSkillCheckInput(false)

        task.delay(0.14, function()
            if destroyed then return end
            if checkFrame and checkFrame.Parent and checkFrame.Visible then
                cancelSkillTweens(remoteEvent)
                checkFrame.Visible = false
                local line = checkFrame:FindFirstChild("Line")
                local goal = checkFrame:FindFirstChild("Goal")
                if line then line.Rotation = 0 end
                if goal then goal.Rotation = 0 end

                pcall(function()
                    local mobCheck = pg
                        and pg:FindFirstChild("Survivor-mob")
                        and pg["Survivor-mob"]:FindFirstChild("Controls")
                        and pg["Survivor-mob"].Controls:FindFirstChild("action")
                        and pg["Survivor-mob"].Controls.action:FindFirstChild("check")
                    if mobCheck then mobCheck.Visible = false end
                    local char = LocalPlayer.Character
                    local soundFolder = char and char:FindFirstChild(isGen and "Skillcheck-gen" or "Skillcheck-player")
                    local greatSound = soundFolder and soundFolder:FindFirstChild("Great")
                    if greatSound and greatSound:IsA("Sound") then
                        greatSound.TimePosition = 0
                        greatSound:Play()
                    end
                end)

                if callback then pcall(callback) end
            end
        end)
    end

    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        if not remotes then return end

        local generator = remotes:FindFirstChild("Generator")
        local genEvent = generator and generator:FindFirstChild("SkillCheckEvent")
        local genResult = generator and generator:FindFirstChild("SkillCheckResultEvent")
        if genEvent and genEvent:IsA("RemoteEvent") and genResult and genResult:IsA("RemoteEvent") then
            track(genEvent.OnClientEvent:Connect(function(genModel, genPoint, token, targetChar, requestId)
                if destroyed or not Settings.AutoSkillCheck or isLocalKiller() then return end
                local mode = Settings.AutoSkillCheckMode or "Great"
                if mode == "Legit" or mode == "Good" then return end
                local char = LocalPlayer.Character
                if not char or targetChar ~= char then return end
                local interactable = char:FindFirstChild("CheckInterractable")
                if not interactable or not interactable:GetAttribute("isRepairing") then return end
                if requestId and interactable:GetAttribute("RepairRequestId") ~= requestId then return end

                skillState.lastRemoteToken = token
                skillState.lastGenModel = genModel
                skillState.lastGenPoint = genPoint

                local speed = tonumber(char:GetAttribute("skillcheckspeed")) or 1
                local window = math.max(1.3 * speed, 0.4)
                local delaySec = 0.54 + math.clamp(window * (0.26 + math.random() * 0.14), 0.12, 0.5)
                skillState.remoteActiveUntil = tick() + delaySec + 0.35

                task.delay(delaySec, function()
                    if destroyed or skillState.lastRemoteToken ~= token then return end
                    if not Settings.AutoSkillCheck or isLocalKiller() then return end
                    if LocalPlayer.Character ~= char or not char.Parent then return end
                    local curInter = char:FindFirstChild("CheckInterractable")
                    if not curInter or not curInter:GetAttribute("isRepairing") then return end
                    if requestId and curInter:GetAttribute("RepairRequestId") ~= requestId then return end
                    if isGenFinished(genModel) then
                        skillState.remoteActiveUntil = 0
                        return
                    end
                    completeGreatSkillCheck(genEvent, true, function()
                        if not isGenFinished(genModel) then
                            genResult:FireServer("success", 1, genModel, genPoint, token, char)
                        end
                    end)
                    skillState.remoteActiveUntil = 0
                end)
            end))
        end

        local killerPerks = remotes:FindFirstChild("KillerPerks")
        local kingScourge = killerPerks and killerPerks:FindFirstChild("kingscourge")
        local ksStart = kingScourge and kingScourge:FindFirstChild("KingScourgeStart")
        local ksEnd = kingScourge and kingScourge:FindFirstChild("KingScourgeEnd")
        if ksStart and ksStart:IsA("RemoteEvent") then
            skillState.kingScourgeEvent = ksStart
            track(ksStart.OnClientEvent:Connect(function(_, _, _, _, targetChar)
                if targetChar == LocalPlayer.Character then
                    skillState.kingScourgeActive = true
                    skillState.kingScourgeUntil = tick() + 25
                    skillState.hitting = false
                    skillState.lastGoal = nil
                end
            end))
        end
        if ksEnd and ksEnd:IsA("RemoteEvent") then
            track(ksEnd.OnClientEvent:Connect(function()
                skillState.kingScourgeActive = false
                skillState.hitting = false
                skillState.lastGoal = nil
            end))
        end

        local healing = remotes:FindFirstChild("Healing")
        local healEvent = healing and healing:FindFirstChild("SkillCheckEvent")
        local healResult = healing and healing:FindFirstChild("SkillCheckResultEvent")
        if healEvent and healEvent:IsA("RemoteEvent") and healResult and healResult:IsA("RemoteEvent") then
            track(healEvent.OnClientEvent:Connect(function(skillData, token, targetChar, requestId)
                if destroyed or not Settings.AutoSkillCheck or isLocalKiller() then return end
                local mode = Settings.AutoSkillCheckMode or "Great"
                if mode == "Legit" or mode == "Good" then return end
                local char = LocalPlayer.Character
                if not char or targetChar ~= char then return end
                local interactable = char:FindFirstChild("CheckInterractable")
                if not interactable or not interactable:GetAttribute("isHealing") then return end
                if requestId and interactable:GetAttribute("HealRequestId") ~= requestId then return end

                skillState.lastRemoteToken = token
                local speed = tonumber(char:GetAttribute("skillcheckspeed")) or 1
                local window = math.max(1.3 * speed, 0.4)
                local delaySec = 0.54 + math.clamp(window * (0.26 + math.random() * 0.14), 0.12, 0.5)
                skillState.remoteActiveUntil = tick() + delaySec + 0.35

                task.delay(delaySec, function()
                    if destroyed or skillState.lastRemoteToken ~= token then return end
                    if not Settings.AutoSkillCheck or isLocalKiller() then return end
                    if LocalPlayer.Character ~= char or not char.Parent then return end
                    local curInter = char:FindFirstChild("CheckInterractable")
                    if not curInter or not curInter:GetAttribute("isHealing") then return end
                    if requestId and curInter:GetAttribute("HealRequestId") ~= requestId then return end
                    completeGreatSkillCheck(healEvent, false, function()
                        healResult:FireServer("success", 1, skillData, token, char)
                    end)
                    skillState.remoteActiveUntil = 0
                end)
            end))
        end
    end)

    updateSkillCheck = function()
        if destroyed or (not Settings.AutoSkillCheck and not Settings.AutoBearTrapEscape) or isLocalKiller() then
            return
        end
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if not pg then return end
        local char = LocalPlayer.Character

        -- Anti-Stuck Repair Anchor Recovery
        if Settings.AutoSkillCheck and char and char.Parent then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local interactable = char:FindFirstChild("CheckInterractable")
            local isRepairing = interactable and interactable:GetAttribute("isRepairing") == true
            local now = tick()
            if isRepairing then skillState.lastRepairAt = now end
            local hum = char:FindFirstChildOfClass("Humanoid")
            local doingAction = hrp ~= nil and CollectionService:HasTag(hrp, "doing action")
            local looksStuck = (hrp ~= nil and hrp.Anchored) or (hum ~= nil and hum.WalkSpeed < 2) or doingAction

            if hrp and looksStuck then
                local genDone = skillState.lastGenModel ~= nil and isGenFinished(skillState.lastGenModel)
                local recentRepair = (now - (skillState.lastRepairAt or 0)) < 8
                local tryingToMove = (hum ~= nil and hum.MoveDirection.Magnitude > 0.1)
                    or UserInputService:IsKeyDown(Enum.KeyCode.W)
                    or UserInputService:IsKeyDown(Enum.KeyCode.A)
                    or UserInputService:IsKeyDown(Enum.KeyCode.S)
                    or UserInputService:IsKeyDown(Enum.KeyCode.D)
                local holdingLMB = (not isMobilePlatform()) and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)

                local shouldRecover = (skillState.lastGenModel ~= nil and (genDone or not isRepairing))
                    or (recentRepair and not isRepairing)
                    or (recentRepair and tryingToMove and (genDone or not holdingLMB))

                if shouldRecover then
                    local legitLocked = char:GetAttribute("IsHooked") == true
                        or char:GetAttribute("IsCarried") == true
                        or char:GetAttribute("Trapped") == true
                        or char:GetAttribute("Knocked") == true
                        or char:GetAttribute("Rooted") == true
                        or char:GetAttribute("Immobile") == true
                        or char:GetAttribute("IsStunned") == true
                        or char:GetAttribute("AC_ServerAnchor") == true
                        or (interactable and (
                            interactable:GetAttribute("isHealing") == true
                            or interactable:GetAttribute("isExiting") == true
                            or interactable:GetAttribute("isVaulting") == true
                            or interactable:GetAttribute("isDroppingPallet") == true
                            or interactable:GetAttribute("isSliding") == true
                            or interactable:GetAttribute("isUnhooking") == true
                        ))
                    if not legitLocked then
                        local threshold = (genDone or not isRepairing) and 0.3 or 0.55
                        if skillState.stuckAnchorSince == 0 then
                            skillState.stuckAnchorSince = now
                        elseif (now - skillState.stuckAnchorSince) >= threshold then
                            skillState.stuckAnchorSince = 0
                            pcall(function()
                                if isRepairing and interactable then
                                    local rem = ReplicatedStorage:FindFirstChild("Remotes")
                                    local genRem = rem and rem:FindFirstChild("Generator")
                                    local repairEv = genRem and genRem:FindFirstChild("RepairEvent")
                                    if repairEv and skillState.lastGenPoint then
                                        repairEv:FireServer(skillState.lastGenPoint, false, nil, interactable:GetAttribute("RepairRequestId"), char)
                                    end
                                    interactable:SetAttribute("isRepairing", false)
                                end
                                hrp.Anchored = false
                                if CollectionService:HasTag(hrp, "doing action") then
                                    CollectionService:RemoveTag(hrp, "doing action")
                                end
                                if hum then
                                    hum.AutoRotate = true
                                    if hum.WalkSpeed < 2 then hum.WalkSpeed = 10 end
                                end
                            end)
                            skillState.lastGenModel = nil
                            skillState.lastGenPoint = nil
                            skillState.lastRepairAt = 0
                        end
                    end
                else
                    skillState.stuckAnchorSince = 0
                end
            else
                skillState.stuckAnchorSince = 0
                if not isRepairing and skillState.lastGenModel ~= nil and (now - (skillState.lastRepairAt or 0)) >= 2 then
                    skillState.lastGenModel = nil
                    skillState.lastGenPoint = nil
                end
            end
        end

        local isTrapped = (char ~= nil and char:GetAttribute("Trapped") == true)
        local scGui = pg:FindFirstChild("SkillCheckPromptGui") or pg:FindFirstChild("SkillCheckPromptGui-con")
        if not scGui then
            if skillState.cachedNestedGui and skillState.cachedNestedGui.Parent then
                scGui = skillState.cachedNestedGui
            else
                local now = tick()
                if (now - skillState.lastNestedScan) >= 1.8 then
                    skillState.lastNestedScan = now
                    local gMob = pg:FindFirstChild("Survivor-mob")
                    local gPC = pg:FindFirstChild("Survivor")
                    local gCon = pg:FindFirstChild("Survivor-con")
                    scGui = (gMob and gMob:FindFirstChild("SkillCheck", true))
                        or (gPC and gPC:FindFirstChild("SkillCheck", true))
                        or (gCon and gCon:FindFirstChild("SkillCheck", true))
                    skillState.cachedNestedGui = scGui
                end
            end
        end

        local checkFrame = scGui and (scGui:FindFirstChild("Check") or scGui:FindFirstChild("MainFrame") or scGui)
        local checkVisible = (checkFrame ~= nil and checkFrame.Visible == true)

        if not isTrapped and skillState.trapSavedClickHold ~= nil then
            local saved = skillState.trapSavedClickHold
            skillState.trapSavedClickHold = nil
            pcall(function() LocalPlayer:SetAttribute("clickhold", saved) end)
        end

        if Settings.AutoBearTrapEscape and isTrapped and not checkVisible then
            local now = tick()
            if now - skillState.lastTrapTry >= 0.45 then
                local alreadyFreeing = false
                for _, barName in ipairs({ "ProgressBar", "TrapProgressBar" }) do
                    local bar = pg:FindFirstChild(barName)
                    if bar then
                        local frame = bar:FindFirstChild("Frame", true)
                        local lbl = frame and frame:FindFirstChildOfClass("TextLabel")
                        if frame and frame.Visible and lbl and tostring(lbl.Text):upper():find("FREE") then
                            alreadyFreeing = true
                            break
                        end
                    end
                end

                local mobAction = pg:FindFirstChild("Survivor-mob")
                    and pg["Survivor-mob"]:FindFirstChild("Controls")
                    and pg["Survivor-mob"].Controls:FindFirstChild("action")
                local pcPrompts = pg:FindFirstChild("pcprompts")
                local pcTrapPrompt = pcPrompts and pcPrompts:FindFirstChild("beartrapfreeyourself", true)
                local conPrompts = pg:FindFirstChild("consoleprompts")
                local conTrapPrompt = conPrompts and conPrompts:FindFirstChild("beartrapfreeyourself", true)
                local hasPrompt = (pcTrapPrompt ~= nil and pcTrapPrompt.Visible == true)
                    or (conTrapPrompt ~= nil and conTrapPrompt.Visible == true)

                if not alreadyFreeing then
                    if mobAction and mobAction.Visible and typeof(firesignal) == "function" then
                        skillState.lastTrapTry = now
                        pcall(function() firesignal(mobAction.MouseButton1Down, 0, 0) end)
                    elseif hasPrompt then
                        skillState.lastTrapTry = now
                        if LocalPlayer:GetAttribute("clickhold") ~= true then
                            if skillState.trapSavedClickHold == nil then
                                skillState.trapSavedClickHold = LocalPlayer:GetAttribute("clickhold") == true
                            end
                            pcall(function() LocalPlayer:SetAttribute("clickhold", true) end)
                        end
                        local kbInteract = LocalPlayer:GetAttribute("kb_interact") or "MouseButton1"
                        if kbInteract == "MouseButton1" and VirtualInputManager then
                            pcall(function()
                                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                                task.delay(0.04, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1) end) end)
                            end)
                        elseif kbInteract == "MouseButton2" and VirtualInputManager then
                            pcall(function()
                                VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 1)
                                task.delay(0.04, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 1) end) end)
                            end)
                        elseif Enum.KeyCode[kbInteract] and VirtualInputManager then
                            local kc = Enum.KeyCode[kbInteract]
                            pcall(function()
                                VirtualInputManager:SendKeyEvent(true, kc, false, game)
                                task.delay(0.04, function() pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end)
                            end)
                        end
                    end
                end
            end
        end

        if not checkVisible then
            skillState.hitting = false
            skillState.lastGoal = nil
            skillState.legitTargetDiff = nil
            if skillState.kingScourgeActive then
                local inter = char and char:FindFirstChild("CheckInterractable")
                local rep = inter and inter:GetAttribute("isRepairing") == true
                if (not rep) or (tick() > (skillState.kingScourgeUntil or 0)) then
                    skillState.kingScourgeActive = false
                end
            end
            return
        end

        local trapGoal = checkFrame:FindFirstChild("TrapGoal")
        local trapPerfect = checkFrame:FindFirstChild("TrapPerfect")
        local isTrapCheck = isTrapped
            or (trapGoal ~= nil and trapGoal.Visible == true)
            or (trapPerfect ~= nil and trapPerfect.Visible == true)

        if not isTrapCheck and not Settings.AutoSkillCheck then return end
        if not isTrapCheck and tick() < skillState.remoteActiveUntil then return end

        local line = checkFrame:FindFirstChild("Line", true)
        local target = (trapPerfect and trapPerfect.Visible and trapPerfect)
            or (trapGoal and trapGoal.Visible and trapGoal)
            or checkFrame:FindFirstChild("Goal", true)
        if not line or not target then return end

        local lineRot = line.Rotation
        local targetRot = target.Rotation
        if skillState.lastGoal and math.abs(targetRot - skillState.lastGoal) > 1 then
            skillState.hitting = false
            skillState.legitTargetDiff = nil
        end

        local diff = lineRot - targetRot
        local mode = Settings.AutoSkillCheckMode or "Great"

        if not isTrapCheck and (mode == "Legit" or mode == "Good") then
            if not skillState.legitTargetDiff then
                if mode == "Good" then
                    skillState.legitTargetDiff = 121 + math.random() * 26
                elseif math.random() < 0.25 then
                    skillState.legitTargetDiff = 104.5 + math.random() * 8.5
                else
                    skillState.legitTargetDiff = 121 + math.random() * 26
                end
            end
            if not skillState.hitting and diff >= skillState.legitTargetDiff and diff <= 156 then
                skillState.hitting = true
                skillState.lastGoal = targetRot
                skillState.legitTargetDiff = nil
                pressSkillCheckInput(false)
            end
            return
        end

        local inWindow = isTrapCheck
            and (diff >= 99 and diff <= 115.5)
            or (not isTrapCheck and diff >= 103.5 and diff <= 155)

        if not skillState.hitting and inWindow then
            skillState.hitting = true
            skillState.lastGoal = targetRot
            if skillState.kingScourgeActive and skillState.kingScourgeEvent then
                cancelSkillTweens(skillState.kingScourgeEvent)
            end
            pcall(function() line.Rotation = 109 + targetRot end)
            pressSkillCheckInput(isTrapCheck)
        end
    end
end

-- =====================================================================
-- AUTO PARRY & MONOCHROME RANGE CIRCLE
-- =====================================================================
local circlePart
local previousCircle = workspace:FindFirstChild("VD_ParryRangeCircle")
if previousCircle then previousCircle:Destroy() end

local function removeCircle()
    if circlePart then
        circlePart:Destroy()
        circlePart = nil
    end
end

local function updateCircle()
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not Settings.DrawCircle or not root then
        removeCircle()
        return
    end
    if not circlePart then
        circlePart = Instance.new("Part")
        circlePart.Name = "VD_ParryRangeCircle"
        circlePart.Shape = Enum.PartType.Cylinder
        circlePart.Anchored = true
        circlePart.CanCollide = false
        circlePart.CanTouch = false
        circlePart.CanQuery = false
        circlePart.Material = Enum.Material.Neon
        circlePart.Color = Color3.fromRGB(240, 240, 245)
        circlePart.Transparency = 0.84
        circlePart.Size = Vector3.new(0.05, Settings.ParryRange * 2, Settings.ParryRange * 2)
        circlePart.Parent = workspace
    end
    circlePart.Size = Vector3.new(0.05, Settings.ParryRange * 2, Settings.ParryRange * 2)
    circlePart.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.85, 0))
        * CFrame.Angles(0, 0, math.rad(90))
end

local function getParryMode()
    if Settings.ParryMode ~= "Auto" then return Settings.ParryMode end
    return isMobilePlatform() and "Mobile" or "PC"
end

local function getParryTool(character)
    local tool = character and character:FindFirstChild("Parrying Dagger")
    if tool then return tool end
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    return backpack and backpack:FindFirstChild("Parrying Dagger")
end

local parryClient
local function getParryClient()
    if parryClient then return parryClient end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local items = modules and modules:FindFirstChild("Items")
    local dagger = items and items:FindFirstChild("ParryingDagger")
    local module = dagger and dagger:FindFirstChild("ParryClient")
    if module and module:IsA("ModuleScript") then
        local ok, result = pcall(require, module)
        if ok and type(result) == "table" then parryClient = result end
    end
    return parryClient
end

local lastParryAt = 0
local function tryParry()
    if not Settings.AutoParry or isLocalKiller() then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or humanoid.Health <= 0 or not root then return end
    if character:GetAttribute("ParryCooldown") == true
        or character:GetAttribute("Parrying") == true
        or character:GetAttribute("Parry") == true then return end
    if character:GetAttribute("Knocked") == true
        or character:GetAttribute("IsCarried") == true
        or character:GetAttribute("IsHooked") == true then return end
    if tick() - lastParryAt < 0.65 then return end

    local tool = getParryTool(character)
    if not tool then return end

    local bestDistance = Settings.ParryRange
    local bestTarget
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and isKillerPlayer(player, player.Character) then
            local enemy = player.Character
            local enemyRoot = enemy:FindFirstChild("HumanoidRootPart")
            local enemyHumanoid = enemy:FindFirstChildOfClass("Humanoid")
            if enemyRoot and enemyHumanoid and enemyHumanoid.Health > 0 then
                local distance = (enemyRoot.Position - root.Position).Magnitude
                if distance <= bestDistance then
                    local animator = enemyHumanoid:FindFirstChildOfClass("Animator")
                    if animator then
                        for _, animationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
                            local animation = animationTrack.Animation
                            local trackName = string.lower((animationTrack.Name or "") .. " " .. (animation and animation.Name or ""))
                            local attackLike = trackName:find("attack", 1, true)
                                or trackName:find("swing", 1, true)
                                or trackName:find("slash", 1, true)
                                or trackName:find("strike", 1, true)
                                or trackName:find("stab", 1, true)
                                or trackName:find("melee", 1, true)
                            local mode = getParryMode()
                            local startWindow = (mode == "Mobile") and 0.62 or 0.48
                            if attackLike and animationTrack.IsPlaying and animationTrack.TimePosition <= startWindow then
                                bestDistance = distance
                                bestTarget = enemyRoot
                                break
                            end
                        end
                    end
                end
            end
        end
    end

    if not bestTarget then return end
    lastParryAt = tick()

    local direction = bestTarget.Position - root.Position
    direction = Vector3.new(direction.X, 0, direction.Z)
    if direction.Magnitude > 0.05 then
        root.CFrame = CFrame.lookAt(root.Position, root.Position + direction.Unit)
    end

    local controller = getParryClient()
    if controller and type(controller.Parry) == "function" then
        pcall(function() controller:Parry() end)
        return
    end

    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local items = remotes and remotes:FindFirstChild("Items")
    local daggerRemote = items and items:FindFirstChild("Parrying Dagger")
    local parryRemote = daggerRemote and daggerRemote:FindFirstChild("parry")
    if parryRemote and parryRemote:IsA("RemoteEvent") then
        pcall(function() parryRemote:FireServer(character) end)
    end
end

track(RunService.Heartbeat:Connect(function()
    if destroyed then return end
    updateCircle()
    if Settings.AutoParry then
        tryParry()
    elseif circlePart and not Settings.DrawCircle then
        removeCircle()
    end
end))

-- =====================================================================
-- FULL ESP SYSTEM + CHAMS + HATCH + INLINE DISTANCE + SURVIVOR ITEMS
-- =====================================================================
local espFolder = Instance.new("Folder")
espFolder.Name = "OverlayVisuals"
espFolder.Parent = gui

local plrHls, plrTags = {}, {}
local genHls, genTags = {}, {}
local winHls, palHls = {}, {}
local hookHls, zombieHls, trapHls = {}, {}, {}
local exitHls, exitTags = {}, {}
local hatchHls, hatchTags = {}, {}

-- Survivor Item ESP state (ported from vd.lua, auto-stacked above name tag)
local itemBoxes = {}
local itemCooldowns = {}
local itemIconCache = {}

local ITEM_ICONS = {
    ["Monkey Paw"] = "rbxassetid://126833563081304",
    ["Bandage"] = "rbxassetid://82212412764648",
    ["Motion Tracker"] = "rbxassetid://132463384683157",
    ["WaxBound Candle"] = "rbxassetid://106285555718658",
    ["Flashlight"] = "rbxassetid://74098471049890",
    ["Shadow Clone"] = "rbxassetid://134088840518889",
    ["Holy Water"] = "rbxassetid://87891828424217",
    ["Gate"] = "rbxassetid://125030248803938",
    ["Twist of Fate"] = "rbxassetid://132056840388397",
    ["Adrenaline Shot"] = "rbxassetid://137929638334333",
    ["Riot Shield"] = "rbxassetid://74132675904402",
    ["Parrying Dagger"] = "rbxassetid://73125857028072",
}

local ITEM_COOLDOWNS = {
    ["Parrying Dagger"] = 14.5,
    ["Twist of Fate"] = 20,
    ["Flashlight"] = 12,
    ["Riot Shield"] = 28,
    ["Gate"] = 40,
    ["Holy Water"] = 35,
    ["Shadow Clone"] = 35,
    ["Motion Tracker"] = 20,
    ["WaxBound Candle"] = 30,
    ["Bandage"] = 0,
    ["Adrenaline Shot"] = 0,
    ["Monkey Paw"] = 0,
}

local function resolveItemIcon(itemName)
    if not itemName or itemName == "" then return "" end
    if itemIconCache[itemName] ~= nil then return itemIconCache[itemName] end
    local tex = ""
    local itemsFolder = ReplicatedStorage:FindFirstChild("Items")
    local itemObj = itemsFolder and itemsFolder:FindFirstChild(itemName)
    local skins = itemObj and itemObj:FindFirstChild("Skins")
    if skins then
        local dec = skins:FindFirstChild("Default") or skins:FindFirstChildWhichIsA("Decal")
        if dec and dec:IsA("Decal") and dec.Texture ~= "" then
            tex = dec.Texture
        end
    end
    if tex == "" and ITEM_ICONS[itemName] then
        tex = ITEM_ICONS[itemName]
    end
    itemIconCache[itemName] = tex
    return tex
end

-- Hook item cooldown remotes
do
    local function setPlayerItemState(target, itemName, cdSec, permUsed)
        local plr = nil
        if typeof(target) == "Instance" then
            if target:IsA("Player") then
                plr = target
            else
                local mdl = target:IsA("Model") and target or target:FindFirstAncestorOfClass("Model")
                if mdl then plr = Players:GetPlayerFromCharacter(mdl) end
            end
        end
        if not plr then return end
        local st = itemCooldowns[plr]
        if not st then
            st = {}
            itemCooldowns[plr] = st
        end
        st.item = itemName or st.item or tostring(plr:GetAttribute("EquippedItem") or "")
        if permUsed then
            st.permUsed = true
            st.cdUntil = 0
        elseif cdSec and cdSec > 0 then
            st.permUsed = false
            st.cdUntil = tick() + cdSec
        else
            st.permUsed = false
            st.cdUntil = 0
        end
    end

    pcall(function()
        local rem = ReplicatedStorage:FindFirstChild("Remotes")
        local itemsRem = rem and rem:FindFirstChild("Items")
        if not itemsRem then return end

        local dagger = itemsRem:FindFirstChild("Parrying Dagger")
        local parryRes = dagger and dagger:FindFirstChild("parryResult")
        if parryRes and parryRes:IsA("RemoteEvent") then
            track(parryRes.OnClientEvent:Connect(function(_, cdVal, broken, reset, owner)
                if reset == true then
                    setPlayerItemState(owner, "Parrying Dagger", 0, false)
                elseif broken == true then
                    setPlayerItemState(owner, "Parrying Dagger", 0, true)
                else
                    setPlayerItemState(owner, "Parrying Dagger", tonumber(cdVal) or ITEM_COOLDOWNS["Parrying Dagger"], false)
                end
            end))
        end

        local gun = itemsRem:FindFirstChild("Twist of Fate")
        local gunVis = gun and gun:FindFirstChild("VisualizeBullet")
        if gunVis and gunVis:IsA("RemoteEvent") then
            track(gunVis.OnClientEvent:Connect(function(a, b)
                setPlayerItemState(a, "Twist of Fate", ITEM_COOLDOWNS["Twist of Fate"], false)
                if typeof(b) == "Instance" then
                    setPlayerItemState(b, "Twist of Fate", ITEM_COOLDOWNS["Twist of Fate"], false)
                end
            end))
        end

        local list = {
            { "Riot Shield", "RushResult", 28, false },
            { "Riot Shield", "Rush", 28, false },
            { "Holy Water", "VisualizeGrenade", 35, false },
            { "Gate", "gate", 40, false },
            { "Shadow Clone", "clonespawn", 35, false },
            { "Shadow Clone", "SmokeBurst", 35, false },
            { "Bandage", "Fire", 0, true },
            { "Adrenaline Shot", "remove", 0, true },
            { "Monkey Paw", "Use", 0, true },
            { "WaxBound Candle", "Fire", 30, false },
        }
        for _, entry in ipairs(list) do
            local folder = itemsRem:FindFirstChild(entry[1])
            local ev = folder and folder:FindFirstChild(entry[2])
            if ev and ev:IsA("RemoteEvent") then
                track(ev.OnClientEvent:Connect(function(a, b)
                    setPlayerItemState(a, entry[1], entry[3], entry[4])
                    if typeof(b) == "Instance" then
                        setPlayerItemState(b, entry[1], entry[3], entry[4])
                    end
                end))
            end
        end
    end)
end

local function clearItemBox(plr)
    local b = itemBoxes[plr]
    if b then
        if b.box then pcall(function() b.box:Destroy() end) end
        itemBoxes[plr] = nil
    end
end

local function clearAllItemBoxes()
    for plr in pairs(itemBoxes) do clearItemBox(plr) end
end

local function clearPlayerVisuals(plr)
    if plrHls[plr] then pcall(function() plrHls[plr]:Destroy() end) plrHls[plr] = nil end
    if plrTags[plr] then pcall(function() plrTags[plr]:Destroy() end) plrTags[plr] = nil end
    clearItemBox(plr)
end
local function clearGenVisuals(gen)
    if genHls[gen] then pcall(function() genHls[gen]:Destroy() end) genHls[gen] = nil end
    if genTags[gen] then pcall(function() genTags[gen]:Destroy() end) genTags[gen] = nil end
end
local function clearWindowVisuals(win)
    if winHls[win] then pcall(function() winHls[win]:Destroy() end) winHls[win] = nil end
end
local function clearHookVisuals(hk)
    if hookHls[hk] then pcall(function() hookHls[hk]:Destroy() end) hookHls[hk] = nil end
end
local function clearZombieVisuals(z)
    if zombieHls[z] then pcall(function() zombieHls[z]:Destroy() end) zombieHls[z] = nil end
end
local function clearTrapVisuals(tr)
    if trapHls[tr] then pcall(function() trapHls[tr]:Destroy() end) trapHls[tr] = nil end
end
local function clearPalletVisuals(pal)
    if palHls[pal] then pcall(function() palHls[pal]:Destroy() end) palHls[pal] = nil end
end
local function clearExitVisuals(ex)
    if exitHls[ex] then pcall(function() exitHls[ex]:Destroy() end) exitHls[ex] = nil end
    if exitTags[ex] then pcall(function() exitTags[ex]:Destroy() end) exitTags[ex] = nil end
end
local function clearHatchVisuals(h)
    if hatchHls[h] then pcall(function() hatchHls[h]:Destroy() end) hatchHls[h] = nil end
    if hatchTags[h] then pcall(function() hatchTags[h]:Destroy() end) hatchTags[h] = nil end
end

local function clearAllEspVisuals()
    for plr in pairs(plrHls) do clearPlayerVisuals(plr) end
    for plr in pairs(plrTags) do clearPlayerVisuals(plr) end
    clearAllItemBoxes()
    for gen in pairs(genHls) do clearGenVisuals(gen) end
    for gen in pairs(genTags) do clearGenVisuals(gen) end
    for win in pairs(winHls) do clearWindowVisuals(win) end
    for pal in pairs(palHls) do clearPalletVisuals(pal) end
    for ex in pairs(exitHls) do clearExitVisuals(ex) end
    for ex in pairs(exitTags) do clearExitVisuals(ex) end
    for h in pairs(hatchHls) do clearHatchVisuals(h) end
    for h in pairs(hatchTags) do clearHatchVisuals(h) end
    for hk in pairs(hookHls) do clearHookVisuals(hk) end
    for z in pairs(zombieHls) do clearZombieVisuals(z) end
    for tr in pairs(trapHls) do clearTrapVisuals(tr) end
end

local validKillersMap = {}
pcall(function()
    local rsKillers = ReplicatedStorage:FindFirstChild("Killers")
    if rsKillers then
        for _, v in ipairs(rsKillers:GetChildren()) do
            if v:IsA("Folder") and not string.match(v.Name, "!") and v.Name ~= "Killer" then
                validKillersMap[v.Name] = true
            end
        end
    end
end)

local function getKillerName(plr, char)
    local attrNames = { "Killer", "KillerName", "EquippedKiller", "SelectedKiller", "KillerType", "Character", "Monster" }
    for _, n in ipairs(attrNames) do
        local v = (char and char:GetAttribute(n)) or (plr and plr:GetAttribute(n))
        if type(v) == "string" and v ~= "" then return v end
    end
    if plr then
        for _, v in pairs(plr:GetAttributes()) do
            if type(v) == "string" and validKillersMap[v] then return v end
        end
        for _, ch in ipairs(plr:GetChildren()) do
            if ch:IsA("StringValue") and validKillersMap[ch.Value] then return ch.Value end
            if ch:IsA("ObjectValue") and ch.Value and validKillersMap[ch.Value.Name] then return ch.Value.Name end
        end
    end
    if char then
        for _, v in pairs(char:GetAttributes()) do
            if type(v) == "string" and validKillersMap[v] then return v end
        end
        for _, ch in ipairs(char:GetChildren()) do
            if ch:IsA("StringValue") and validKillersMap[ch.Value] then return ch.Value end
            if ch:IsA("ObjectValue") and ch.Value and validKillersMap[ch.Value.Name] then return ch.Value.Name end
        end
    end
    return nil
end

local function getGenProgress(gen)
    local attrNames = { "RepairProgress", "Progress", "Percentage", "Percent", "Repair" }
    for _, n in ipairs(attrNames) do
        local v = gen:GetAttribute(n)
        if type(v) == "number" then
            return v <= 1 and math.floor(v * 100 + 0.5) or math.floor(v + 0.5)
        end
    end
    for _, d in ipairs(gen:GetDescendants()) do
        if d:IsA("NumberValue") or d:IsA("IntValue") then
            local ln = d.Name:lower()
            if ln:find("progress") or ln:find("repair") or ln:find("percent") then
                local v = d.Value
                return v <= 1 and math.floor(v * 100 + 0.5) or math.floor(v + 0.5)
            end
        end
    end
    return nil
end

local function getGenAdornee(obj)
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
    elseif obj:IsA("BasePart") then
        return obj
    end
    return nil
end

local lastGenPct, genRegressing = {}, {}
local mapCache = { gens = {}, windows = {}, pallets = {}, exits = {}, hatches = {}, hooks = {}, zombies = {}, traps = {} }
local lastMapScan = 0

track(workspace.ChildAdded:Connect(function(c)
    if destroyed then return end
    local ln = c.Name:lower()
    if c.Name == "Map" or c.Name == "Interractables" or ln:find("trap") or ln:find("armadilha") or ln:find("hatch") then
        lastMapScan = 0
    end
end))
track(workspace.ChildRemoved:Connect(function(c)
    if destroyed then return end
    local ln = c.Name:lower()
    if c.Name == "Map" or c.Name == "Interractables" or ln:find("trap") or ln:find("armadilha") or ln:find("hatch") then
        lastMapScan = 0
    end
end))
track(CollectionService:GetInstanceAddedSignal("Hatch"):Connect(function()
    lastMapScan = 0
end))

local function hasInvisAncestor(inst, stopAt)
    local p = inst.Parent
    while p and p ~= stopAt and p ~= workspace do
        if p.Name:lower():find("invis") then return true end
        p = p.Parent
    end
    return false
end

local function refreshMapCache()
    local gens, wins, pals, exits, hatches, hooks, zombies, traps = {}, {}, {}, {}, {}, {}, {}, {}
    local seen = {}

    -- Tagged Hatches first
    pcall(function()
        for _, inst in ipairs(CollectionService:GetTagged("Hatch")) do
            if inst and inst.Parent and (inst:IsA("Model") or inst:IsA("BasePart")) and not seen[inst] then
                seen[inst] = true
                table.insert(hatches, inst)
            end
        end
    end)

    local roots = { workspace:FindFirstChild("Map"), workspace:FindFirstChild("Interractables") }
    for _, r in ipairs(roots) do
        if r then
            for _, d in ipairs(r:GetDescendants()) do
                if d:IsA("Model") or d:IsA("BasePart") or d:IsA("Folder") then
                    local ln = d.Name:lower()
                    if ln:find("hatch") or ln:find("trapdoor") then
                        if (d:IsA("Model") or d:IsA("BasePart")) and not seen[d] and not ln:find("invis") and not hasInvisAncestor(d, r) then
                            seen[d] = true
                            table.insert(hatches, d)
                        end
                    elseif ln:find("gen") then
                        if d:IsA("Model") and not seen[d] then
                            seen[d] = true
                            table.insert(gens, d)
                        end
                    elseif ln:find("newpallet") then
                        if not seen[d] and not ln:find("invis") and not hasInvisAncestor(d, r) then
                            seen[d] = true
                            table.insert(pals, d)
                        end
                    elseif ln:find("trap") or ln:find("beartrap") or ln:find("armadilha") then
                        if (d:IsA("Model") or d:IsA("BasePart")) and not seen[d] and not ln:find("invis") and not hasInvisAncestor(d, r) then
                            seen[d] = true
                            table.insert(traps, d)
                        elseif d:IsA("Folder") then
                            for _, ch in ipairs(d:GetChildren()) do
                                if (ch:IsA("Model") or ch:IsA("BasePart")) and not seen[ch] and not ch.Name:lower():find("invis") and not hasInvisAncestor(ch, d) then
                                    seen[ch] = true
                                    table.insert(traps, ch)
                                end
                            end
                        end
                    elseif ln:find("window") then
                        if (d:IsA("Model") or d:IsA("Folder")) and not seen[d] then
                            local bottom = d:FindFirstChild("Bottom", true)
                            if bottom then
                                if not seen[bottom] then
                                    seen[bottom] = true
                                    table.insert(wins, bottom)
                                end
                            else
                                for _, desc in ipairs(d:GetDescendants()) do
                                    if desc:IsA("ProximityPrompt") and desc.Name:lower():find("vaulttrigger") then
                                        seen[d] = true
                                        table.insert(wins, d)
                                        break
                                    end
                                end
                            end
                        end
                    elseif ln:find("exit") or ln:find("gate") then
                        if not seen[d] then
                            seen[d] = true
                            table.insert(exits, d)
                        end
                    elseif ln:find("hook") and not ln:find("meat") then
                        if d:IsA("Model") and not seen[d] then
                            seen[d] = true
                            table.insert(hooks, d)
                        end
                    elseif ln:find("zombie") or ln:find("undead") or ln:find("infected") then
                        if d:IsA("Model") and d:FindFirstChildOfClass("Humanoid") and not seen[d] then
                            seen[d] = true
                            table.insert(zombies, d)
                        end
                    end
                end
            end
        end
    end

    for _, d in ipairs(workspace:GetChildren()) do
        local ln = d.Name:lower()
        if (d:IsA("Model") or d:IsA("BasePart")) and not seen[d] and not Players:GetPlayerFromCharacter(d) then
            if (ln:find("hatch") or ln:find("trapdoor")) and not ln:find("invis") then
                seen[d] = true
                table.insert(hatches, d)
            elseif (ln:find("trap") or ln:find("beartrap") or ln:find("armadilha")) and not ln:find("invis") then
                seen[d] = true
                table.insert(traps, d)
            elseif d:IsA("Model") and (ln:find("zombie") or ln:find("undead") or ln:find("infected") or ln:find("walker")) and d:FindFirstChildOfClass("Humanoid") then
                seen[d] = true
                table.insert(zombies, d)
            end
        elseif d:IsA("Folder") and ln:find("trap") then
            for _, t in ipairs(d:GetChildren()) do
                if (t:IsA("Model") or t:IsA("BasePart")) and not seen[t] and not t.Name:lower():find("invis") then
                    seen[t] = true
                    table.insert(traps, t)
                end
            end
        elseif d:IsA("Folder") and (ln:find("zombie") or ln == "npcs") then
            for _, z in ipairs(d:GetChildren()) do
                if z:IsA("Model") and not seen[z] and z:FindFirstChildOfClass("Humanoid") then
                    seen[z] = true
                    table.insert(zombies, z)
                end
            end
        end
    end

    mapCache.gens = gens
    mapCache.windows = wins
    mapCache.pallets = pals
    mapCache.exits = exits
    mapCache.hatches = hatches
    mapCache.hooks = hooks
    mapCache.zombies = zombies
    mapCache.traps = traps
end

-- Update 2D Survivor Item ESP positions smoothly (stacked cleanly above Name tag)
local function updateSurvivorItemPositions()
    if destroyed or not Settings.espEnabled or not Settings.showSurvivorItems then
        for _, entry in pairs(itemBoxes) do
            if entry.box and entry.box.Visible then
                entry.box.Visible = false
            end
        end
        return
    end

    local cam = workspace.CurrentCamera
    if not cam then return end
    local camPos = cam.CFrame.Position
    local camLook = cam.CFrame.LookVector

    for plr, entry in pairs(itemBoxes) do
        local box = entry.box
        if box and box.Parent then
            local char = plr.Character
            local head = char and char:FindFirstChild("Head")
            local anchorPart = head or (char and char:FindFirstChild("HumanoidRootPart"))
            if entry.wantShow and anchorPart and anchorPart.Parent then
                local worldPos = head
                    and (head.Position + Vector3.new(0, 2.35, 0))
                    or (anchorPart.Position + Vector3.new(0, 4.1, 0))
                if (worldPos - camPos):Dot(camLook) > 0.1 then
                    local screenPos, onScreen = cam:WorldToViewportPoint(worldPos)
                    if onScreen and screenPos.Z > 0.1 then
                        -- Lift above Name/Distance BillboardGui so they NEVER overlap
                        local hasNameTag = (plrTags[plr] ~= nil and plrTags[plr].Enabled == true)
                        local yLift = hasNameTag and 26 or 6
                        local sx = math.floor(screenPos.X + 0.5)
                        local sy = math.floor(screenPos.Y - yLift + 0.5)
                        if entry._lx ~= sx or entry._ly ~= sy then
                            entry._lx = sx
                            entry._ly = sy
                            box.Position = UDim2.fromOffset(sx, sy)
                        end
                        if not box.Visible then box.Visible = true end
                    elseif box.Visible then
                        box.Visible = false
                    end
                elseif box.Visible then
                    box.Visible = false
                end
            elseif box.Visible then
                box.Visible = false
            end
        end
    end
end

track(RunService.RenderStepped:Connect(function()
    if destroyed then return end
    pcall(updateSkillCheck)
    pcall(updateSurvivorItemPositions)
end))

-- Main ESP Refresh Loop
local lastEspTick = 0
track(RunService.Heartbeat:Connect(function()
    if destroyed then return end
    local now = os.clock()
    if now - lastEspTick < 0.35 then return end
    lastEspTick = now

    if now - lastMapScan >= 10.0 then
        lastMapScan = now
        refreshMapCache()
    end

    if not Settings.espEnabled then
        clearAllEspVisuals()
        return
    end

    local tickNow = tick()
    local inRound = isInActiveRound()
    local activeItemsSeen = {}

    -- Players ESP (+ Integrated Chams, Inline Distance, Survivor Item State)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")
            local isDead = (plr:GetAttribute("IsDead") == true) or (plr:GetAttribute("Dead") == true) or (hum and hum.Health <= 0)
            local isK = char and isKillerPlayer(plr, char)

            local showAura = char and hum and (not isDead) and root
                and ((isK and Settings.showKiller) or (not isK and Settings.showSurvivors))
            local showTag = showAura and (Settings.showNames or Settings.showDistance) and head

            if not showAura then
                if plrHls[plr] then pcall(function() plrHls[plr]:Destroy() end) plrHls[plr] = nil end
                if plrTags[plr] then pcall(function() plrTags[plr]:Destroy() end) plrTags[plr] = nil end
            else
                local baseCol = isK and Settings.killerColor or Settings.survivorColor
                local hl = plrHls[plr]
                if not hl or hl.Parent ~= espFolder then
                    if hl then pcall(function() hl:Destroy() end) end
                    hl = Instance.new("Highlight")
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = espFolder
                    plrHls[plr] = hl
                end
                hl.Adornee = char
                if Settings.chamsEnabled then
                    local fillTransp = 1 - (math.clamp(Settings.chamsOpacity, 10, 90) / 100)
                    hl.FillColor = isK and Color3.fromRGB(220, 20, 35) or Settings.chamsSurvColor
                    hl.OutlineColor = isK and Settings.killerColor or Theme.White
                    hl.FillTransparency = fillTransp
                    hl.OutlineTransparency = 0.05
                else
                    hl.FillColor = baseCol
                    hl.OutlineColor = baseCol
                    hl.FillTransparency = 0.55
                    hl.OutlineTransparency = 0.05
                end
                hl.Enabled = true

                if showTag then
                    local bg = plrTags[plr]
                    if not bg or bg.Parent ~= espFolder then
                        if bg then pcall(function() bg:Destroy() end) end
                        bg = Instance.new("BillboardGui")
                        bg.Size = UDim2.fromOffset(220, 24)
                        bg.StudsOffset = Vector3.new(0, 2.35, 0)
                        bg.AlwaysOnTop = true
                        bg.Parent = espFolder
                        local lbl = Instance.new("TextLabel")
                        lbl.Name = "Info"
                        lbl.Size = UDim2.fromScale(1, 1)
                        lbl.BackgroundTransparency = 1
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 11
                        lbl.TextStrokeTransparency = 0.2
                        lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                        lbl.Parent = bg
                        plrTags[plr] = bg
                    end
                    bg.Adornee = head
                    local info = bg:FindFirstChild("Info")
                    if info then
                        local parts = {}
                        if Settings.showNames then
                            local tag = ""
                            if isK then
                                local kName = getKillerName(plr, char)
                                tag = kName and string.format("[KILLER: %s] ", kName) or "[KILLER] "
                            end
                            table.insert(parts, tag .. plr.DisplayName)
                        end
                        local distStr = formatDistance(root.Position)
                        if distStr ~= "" then
                            table.insert(parts, distStr)
                        end
                        info.Text = table.concat(parts, " ")
                        info.TextColor3 = baseCol
                    end
                    bg.Enabled = true
                elseif plrTags[plr] then
                    plrTags[plr].Enabled = false
                end
            end

            -- Survivor Item ESP tracking (independent of Aura toggle, skips Killer & dead)
            if Settings.showSurvivorItems and char and root and (not isDead) and (not isK) and (inRound or root.Position.Y <= 500) then
                local itemName = tostring(plr:GetAttribute("EquippedItem") or "")
                if itemName == "" then
                    for _, ch in ipairs(char:GetChildren()) do
                        if ITEM_ICONS[ch.Name] then
                            itemName = ch.Name
                            break
                        end
                    end
                end

                local st = itemCooldowns[plr]
                if itemName ~= "" then
                    if not st then
                        st = {}
                        itemCooldowns[plr] = st
                    end
                    if st.item ~= itemName then
                        st.item = itemName
                        st.cdUntil = 0
                        st.permUsed = false
                    end
                elseif st and st.item and st.item ~= "" then
                    itemName = st.item
                    st.permUsed = true
                end

                if itemName ~= "" then
                    activeItemsSeen[plr] = true
                    local entry = itemBoxes[plr]
                    if not entry or not entry.box or not entry.box.Parent then
                        local box = Instance.new("Frame")
                        box.Name = "ItemESP_" .. tostring(plr.UserId)
                        box.Size = UDim2.fromOffset(26, 26)
                        box.AnchorPoint = Vector2.new(0.5, 1)
                        box.BackgroundColor3 = Theme.Bg
                        box.BackgroundTransparency = 0.18
                        box.BorderSizePixel = 0
                        box.Visible = false
                        box.Parent = itemOverlayLayer
                        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

                        local stStroke = Instance.new("UIStroke")
                        stStroke.Color = Color3.fromRGB(45, 240, 165)
                        stStroke.Thickness = 1.2
                        stStroke.Parent = box

                        local img = Instance.new("ImageLabel")
                        img.Name = "Icon"
                        img.Size = UDim2.new(1, -4, 1, -4)
                        img.Position = UDim2.fromOffset(2, 2)
                        img.BackgroundTransparency = 1
                        img.ScaleType = Enum.ScaleType.Fit
                        img.Parent = box

                        local cdLbl = Instance.new("TextLabel")
                        cdLbl.Name = "CD"
                        cdLbl.Size = UDim2.new(1, 6, 0, 11)
                        cdLbl.Position = UDim2.new(0.5, 0, 1, 2)
                        cdLbl.AnchorPoint = Vector2.new(0.5, 0)
                        cdLbl.BackgroundColor3 = Theme.Bg
                        cdLbl.BackgroundTransparency = 0.2
                        cdLbl.Font = Enum.Font.GothamBlack
                        cdLbl.TextSize = 8.5
                        cdLbl.TextColor3 = Color3.fromRGB(85, 255, 165)
                        cdLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
                        cdLbl.TextStrokeTransparency = 0.25
                        cdLbl.Text = "RDY"
                        cdLbl.Parent = box
                        Instance.new("UICorner", cdLbl).CornerRadius = UDim.new(0, 3)

                        entry = { box = box, stroke = stStroke, img = img, cdLbl = cdLbl }
                        itemBoxes[plr] = entry
                    end

                    entry.wantShow = true
                    local iconTex = resolveItemIcon(itemName)
                    if entry.lastIcon ~= iconTex then
                        entry.lastIcon = iconTex
                        entry.img.Image = iconTex
                    end

                    local parryCd = (char:GetAttribute("ParryCooldown") == true)
                    local permUsed = (st and st.permUsed == true)
                    local remCd = (st and st.cdUntil and st.cdUntil > tickNow) and (st.cdUntil - tickNow) or 0
                    if parryCd and remCd <= 0 then
                        remCd = 14
                        if st then st.cdUntil = tickNow + 14 end
                    end

                    if permUsed then
                        entry.img.ImageTransparency = 0.62
                        entry.stroke.Color = Color3.fromRGB(120, 130, 150)
                        entry.cdLbl.Text = "USED"
                        entry.cdLbl.TextColor3 = Color3.fromRGB(165, 175, 195)
                    elseif remCd > 0.1 then
                        entry.img.ImageTransparency = 0.45
                        entry.stroke.Color = Color3.fromRGB(255, 165, 45)
                        entry.cdLbl.Text = string.format("%ds", math.ceil(remCd))
                        entry.cdLbl.TextColor3 = Color3.fromRGB(255, 195, 70)
                    else
                        entry.img.ImageTransparency = 0
                        entry.stroke.Color = Color3.fromRGB(45, 240, 165)
                        entry.cdLbl.Text = "RDY"
                        entry.cdLbl.TextColor3 = Color3.fromRGB(85, 255, 165)
                    end
                end
            end
        end
    end

    -- Cleanup unused item boxes
    if Settings.showSurvivorItems then
        for plr in pairs(itemBoxes) do
            if not activeItemsSeen[plr] then clearItemBox(plr) end
        end
    else
        clearAllItemBoxes()
    end

    -- Generators ESP (+ Inline Distance)
    if Settings.showGens then
        local seen = {}
        local amKiller = isLocalKiller()
        for _, gen in ipairs(mapCache.gens) do
            local part = getGenAdornee(gen)
            if part then
                seen[gen] = true
                local pct = getGenProgress(gen)
                local done = (pct ~= nil and pct >= 100)
                local col = done and Settings.genDoneColor or Settings.genColor

                if amKiller then
                    if genHls[gen] then
                        pcall(function() genHls[gen]:Destroy() end)
                        genHls[gen] = nil
                    end
                else
                    local hl = genHls[gen]
                    if not hl or hl.Parent ~= espFolder then
                        if hl then pcall(function() hl:Destroy() end) end
                        hl = Instance.new("Highlight")
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.FillTransparency = 0.65
                        hl.OutlineTransparency = 0.1
                        hl.Parent = espFolder
                        genHls[gen] = hl
                    end
                    hl.Adornee = gen
                    hl.FillColor = col
                    hl.OutlineColor = col
                    hl.Enabled = true
                end

                if Settings.showGenProg or Settings.showDistance then
                    local bg = genTags[gen]
                    if not bg or bg.Parent ~= espFolder then
                        if bg then pcall(function() bg:Destroy() end) end
                        bg = Instance.new("BillboardGui")
                        bg.Size = UDim2.fromOffset(170, 22)
                        bg.StudsOffset = Vector3.new(0, 1.8, 0)
                        bg.AlwaysOnTop = true
                        bg.Parent = espFolder
                        local lbl = Instance.new("TextLabel")
                        lbl.Name = "Info"
                        lbl.Size = UDim2.fromScale(1, 1)
                        lbl.BackgroundTransparency = 1
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 11
                        lbl.TextStrokeTransparency = 0.2
                        lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                        lbl.Parent = bg
                        genTags[gen] = bg
                    end
                    bg.Adornee = gen:IsA("Model") and gen or part
                    local info = bg:FindFirstChild("Info")
                    if info then
                        local parts = {}
                        if Settings.showGenProg then
                            local isReg = (gen:GetAttribute("Regressing") == true) or (gen:GetAttribute("IsRegressing") == true)
                            if pct then
                                local prev = lastGenPct[gen]
                                if prev ~= nil then
                                    if pct < prev - 0.001 then
                                        genRegressing[gen] = true
                                    elseif pct > prev + 0.001 or pct <= 0 or pct >= 100 or (gen:GetAttribute("PlayersRepairingCount") or 0) > 0 then
                                        genRegressing[gen] = false
                                    end
                                end
                                lastGenPct[gen] = pct
                            end
                            if genRegressing[gen] then isReg = true end
                            if pct then
                                table.insert(parts, isReg and string.format("%d%% Regressing", math.clamp(pct, 0, 100)) or string.format("%d%%", math.clamp(pct, 0, 100)))
                            end
                        end
                        local distStr = formatDistance(part.Position)
                        if distStr ~= "" then table.insert(parts, distStr) end
                        info.Text = table.concat(parts, " ")
                        info.TextColor3 = col
                    end
                    bg.Enabled = true
                elseif genTags[gen] then
                    genTags[gen].Enabled = false
                end
            end
        end
        for gen in pairs(genHls) do if not seen[gen] then clearGenVisuals(gen) end end
        for gen in pairs(genTags) do if not seen[gen] then clearGenVisuals(gen) end end
    else
        for gen in pairs(genHls) do clearGenVisuals(gen) end
        for gen in pairs(genTags) do clearGenVisuals(gen) end
    end

    -- Hatch ESP (+ Inline Distance)
    if Settings.showHatch then
        local seenH = {}
        for _, hatch in ipairs(mapCache.hatches) do
            if hatch and hatch.Parent then
                local part = getGenAdornee(hatch)
                if part then
                    seenH[hatch] = true
                    local hl = hatchHls[hatch]
                    if not hl or hl.Parent ~= espFolder then
                        if hl then pcall(function() hl:Destroy() end) end
                        hl = Instance.new("Highlight")
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.FillTransparency = 0.35
                        hl.OutlineTransparency = 0.05
                        hl.Parent = espFolder
                        hatchHls[hatch] = hl
                    end
                    hl.Adornee = hatch
                    hl.FillColor = Settings.hatchColor
                    hl.OutlineColor = Theme.White
                    hl.Enabled = true

                    local bg = hatchTags[hatch]
                    if not bg or bg.Parent ~= espFolder then
                        if bg then pcall(function() bg:Destroy() end) end
                        bg = Instance.new("BillboardGui")
                        bg.Size = UDim2.fromOffset(140, 22)
                        bg.StudsOffset = Vector3.new(0, 2.8, 0)
                        bg.AlwaysOnTop = true
                        bg.Parent = espFolder
                        local lbl = Instance.new("TextLabel")
                        lbl.Name = "Info"
                        lbl.Size = UDim2.fromScale(1, 1)
                        lbl.BackgroundTransparency = 1
                        lbl.Font = Enum.Font.GothamBlack
                        lbl.TextSize = 11
                        lbl.TextStrokeTransparency = 0.2
                        lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                        lbl.Parent = bg
                        hatchTags[hatch] = bg
                    end
                    bg.Adornee = part
                    local info = bg:FindFirstChild("Info")
                    if info then
                        local distStr = formatDistance(part.Position)
                        info.Text = distStr ~= "" and ("HATCH " .. distStr) or "HATCH"
                        info.TextColor3 = Settings.hatchColor
                    end
                    bg.Enabled = true
                end
            end
        end
        for h in pairs(hatchHls) do if not seenH[h] then clearHatchVisuals(h) end end
        for h in pairs(hatchTags) do if not seenH[h] then clearHatchVisuals(h) end end
    else
        for h in pairs(hatchHls) do clearHatchVisuals(h) end
        for h in pairs(hatchTags) do clearHatchVisuals(h) end
    end

    -- Windows ESP
    if Settings.showWindows then
        local seenW = {}
        for _, win in ipairs(mapCache.windows) do
            seenW[win] = true
            local hl = winHls[win]
            if win:IsA("BasePart") then
                if not hl or not hl:IsA("BoxHandleAdornment") or hl.Parent ~= espFolder then
                    if hl then pcall(function() hl:Destroy() end) end
                    hl = Instance.new("BoxHandleAdornment")
                    hl.AlwaysOnTop = true
                    hl.ZIndex = 1
                    hl.Transparency = 0.55
                    hl.Parent = espFolder
                    winHls[win] = hl
                end
                hl.Adornee = win
                hl.Size = win.Size
                hl.Color3 = Settings.windowColor
                hl.Visible = true
            else
                if not hl or not hl:IsA("Highlight") or hl.Parent ~= espFolder then
                    if hl then pcall(function() hl:Destroy() end) end
                    hl = Instance.new("Highlight")
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillTransparency = 0.7
                    hl.OutlineTransparency = 0.15
                    hl.Parent = espFolder
                    winHls[win] = hl
                end
                hl.Adornee = win
                hl.FillColor = Settings.windowColor
                hl.OutlineColor = Settings.windowColor
                hl.Enabled = true
            end
        end
        for win in pairs(winHls) do if not seenW[win] then clearWindowVisuals(win) end end
    else
        for win in pairs(winHls) do clearWindowVisuals(win) end
    end

    -- Pallets ESP
    if Settings.showPallets then
        local seenP = {}
        for _, pal in ipairs(mapCache.pallets) do
            seenP[pal] = true
            local hl = palHls[pal]
            if not hl or hl.Parent ~= espFolder then
                if hl then pcall(function() hl:Destroy() end) end
                hl = Instance.new("Highlight")
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.FillTransparency = 0.7
                hl.OutlineTransparency = 0.15
                hl.Parent = espFolder
                palHls[pal] = hl
            end
            hl.Adornee = pal
            hl.FillColor = Settings.palletColor
            hl.OutlineColor = Settings.palletColor
            hl.Enabled = true
        end
        for pal in pairs(palHls) do if not seenP[pal] then clearPalletVisuals(pal) end end
    else
        for pal in pairs(palHls) do clearPalletVisuals(pal) end
    end

    -- Hooks ESP
    if Settings.showHooks then
        local seenH = {}
        for _, hk in ipairs(mapCache.hooks or {}) do
            seenH[hk] = true
            local hl = hookHls[hk]
            if not hl or hl.Parent ~= espFolder then
                if hl then pcall(function() hl:Destroy() end) end
                hl = Instance.new("Highlight")
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.FillTransparency = 0.65
                hl.OutlineTransparency = 0.1
                hl.Parent = espFolder
                hookHls[hk] = hl
            end
            hl.Adornee = hk
            hl.FillColor = Settings.hookColor
            hl.OutlineColor = Settings.hookColor
            hl.Enabled = true
        end
        for hk in pairs(hookHls) do if not seenH[hk] then clearHookVisuals(hk) end end
    else
        for hk in pairs(hookHls) do clearHookVisuals(hk) end
    end

    -- Zombies ESP
    if Settings.showZombies then
        local seenZ = {}
        for _, z in ipairs(mapCache.zombies or {}) do
            seenZ[z] = true
            local hl = zombieHls[z]
            if not hl or hl.Parent ~= espFolder then
                if hl then pcall(function() hl:Destroy() end) end
                hl = Instance.new("Highlight")
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.FillTransparency = 0.6
                hl.OutlineTransparency = 0.1
                hl.Parent = espFolder
                zombieHls[z] = hl
            end
            hl.Adornee = z
            hl.FillColor = Settings.zombieColor
            hl.OutlineColor = Settings.zombieColor
            hl.Enabled = true
        end
        for z in pairs(zombieHls) do if not seenZ[z] then clearZombieVisuals(z) end end
    else
        for z in pairs(zombieHls) do clearZombieVisuals(z) end
    end

    -- Traps ESP
    if Settings.showTraps then
        local seenT = {}
        for _, tr in ipairs(mapCache.traps or {}) do
            if tr and tr.Parent then
                seenT[tr] = true
                local hl = trapHls[tr]
                if not hl or hl.Parent ~= espFolder then
                    if hl then pcall(function() hl:Destroy() end) end
                    hl = Instance.new("Highlight")
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillTransparency = 0.55
                    hl.OutlineTransparency = 0.05
                    hl.Parent = espFolder
                    trapHls[tr] = hl
                end
                hl.Adornee = tr
                hl.FillColor = Settings.trapColor
                hl.OutlineColor = Settings.trapColor
                hl.Enabled = true
            end
        end
        for tr in pairs(trapHls) do if not seenT[tr] then clearTrapVisuals(tr) end end
    else
        for tr in pairs(trapHls) do clearTrapVisuals(tr) end
    end

    -- Exits ESP (+ Inline Distance)
    if Settings.showExits then
        local seenE = {}
        for _, ex in ipairs(mapCache.exits) do
            seenE[ex] = true
            local hl = exitHls[ex]
            if not hl or hl.Parent ~= espFolder then
                if hl then pcall(function() hl:Destroy() end) end
                hl = Instance.new("Highlight")
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.FillTransparency = 0.65
                hl.OutlineTransparency = 0.1
                hl.Parent = espFolder
                exitHls[ex] = hl
            end
            hl.Adornee = ex
            hl.FillColor = Settings.exitColor
            hl.OutlineColor = Settings.exitColor
            hl.Enabled = true

            local part = getGenAdornee(ex)
            if (Settings.showExitProg or Settings.showDistance) and part then
                local pct = getGenProgress(ex)
                local bg = exitTags[ex]
                if not bg or bg.Parent ~= espFolder then
                    if bg then pcall(function() bg:Destroy() end) end
                    bg = Instance.new("BillboardGui")
                    bg.Size = UDim2.fromOffset(150, 22)
                    bg.StudsOffset = Vector3.new(0, 3.2, 0)
                    bg.AlwaysOnTop = true
                    bg.Parent = espFolder
                    local lbl = Instance.new("TextLabel")
                    lbl.Name = "Info"
                    lbl.Size = UDim2.fromScale(1, 1)
                    lbl.BackgroundTransparency = 1
                    lbl.Font = Enum.Font.GothamBold
                    lbl.TextSize = 11
                    lbl.TextStrokeTransparency = 0.2
                    lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                    lbl.Parent = bg
                    exitTags[ex] = bg
                end
                bg.Adornee = part
                local info = bg:FindFirstChild("Info")
                if info then
                    local parts = {}
                    if Settings.showExitProg and pct then
                        table.insert(parts, string.format("%d%%", math.clamp(pct, 0, 100)))
                    end
                    local distStr = formatDistance(part.Position)
                    if distStr ~= "" then table.insert(parts, distStr) end
                    info.Text = table.concat(parts, " ")
                    info.TextColor3 = Settings.exitColor
                end
                bg.Enabled = true
            elseif exitTags[ex] then
                exitTags[ex].Enabled = false
            end
        end
        for ex in pairs(exitHls) do if not seenE[ex] then clearExitVisuals(ex) end end
        for ex in pairs(exitTags) do if not seenE[ex] then clearExitVisuals(ex) end end
    else
        for ex in pairs(exitHls) do clearExitVisuals(ex) end
        for ex in pairs(exitTags) do clearExitVisuals(ex) end
    end
end))

track(Players.PlayerRemoving:Connect(function(plr)
    clearPlayerVisuals(plr)
    itemCooldowns[plr] = nil
end))

-- Clean Unload
track(closeBtn.MouseButton1Click:Connect(function()
    destroyed = true
    animToken += 1
    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
    removeCircle()
    clearAllEspVisuals()
    gui:Destroy()
end))
