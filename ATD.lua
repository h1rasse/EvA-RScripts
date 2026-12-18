-- Violence District | Minimal Standalone (Upgraded UI)
-- Features: Auto Parry + Auto Skill Check, range circle, distance, platform mode, & ESP.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Clean up previous copy
local old = PlayerGui:FindFirstChild("VD_MiniPanel")
if old then old:Destroy() end

local Settings = {
    AutoParry = false,
    AutoSkillCheck = false,
    DrawCircle = true,
    ParryRange = 18,
    ParryMode = "Auto", -- Auto / PC / Mobile
    KillerESP = false,
    SurvivorESP = false,
    DistanceESP = true,
    NameESP = true,
    HealthESP = true,
    ObjectiveESP = false,
    GeneratorESP = false,
}

local Theme = {
    Bg = Color3.fromRGB(16, 15, 24),
    Header = Color3.fromRGB(24, 21, 36),
    Surface = Color3.fromRGB(26, 24, 38),
    SurfaceHover = Color3.fromRGB(34, 31, 49),
    Stroke = Color3.fromRGB(133, 92, 255),
    Border = Color3.fromRGB(54, 48, 78),
    Accent = Color3.fromRGB(133, 92, 255),
    AccentDark = Color3.fromRGB(98, 65, 200),
    TextPrimary = Color3.fromRGB(240, 237, 250),
    TextMuted = Color3.fromRGB(154, 146, 182),
    ToggleOff = Color3.fromRGB(58, 54, 76),
    Danger = Color3.fromRGB(215, 72, 92),
    Success = Color3.fromRGB(78, 224, 145),
}

local Connections = {}
local function track(connection)
    table.insert(Connections, connection)
    return connection
end

local function tween(obj, duration, props, style, dir)
    local info = TweenInfo.new(
        duration or 0.18,
        style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

-- ==========================================
-- UI CONSTRUCTION
-- ==========================================
local gui = Instance.new("ScreenGui")
gui.Name = "VD_MiniPanel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PlayerGui

-- Main Panel
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(316, 405)
main.Position = UDim2.new(0.5, -158, 0.5, -202)
main.BackgroundColor3 = Theme.Bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local mainScale = Instance.new("UIScale")
mainScale.Scale = 1
mainScale.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Theme.Stroke
mainStroke.Transparency = 0.35
mainStroke.Thickness = 1.2
mainStroke.Parent = main

-- Header
local top = Instance.new("Frame")
top.Name = "Header"
top.Size = UDim2.new(1, 0, 0, 48)
top.BackgroundColor3 = Theme.Header
top.BorderSizePixel = 0
top.Parent = main

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 14)
topCorner.Parent = top

-- Square off bottom corners of header
local topCover = Instance.new("Frame")
topCover.Size = UDim2.new(1, 0, 0, 12)
topCover.Position = UDim2.new(0, 0, 1, -12)
topCover.BackgroundColor3 = Theme.Header
topCover.BorderSizePixel = 0
topCover.Parent = top

local topDivider = Instance.new("Frame")
topDivider.Size = UDim2.new(1, 0, 0, 1)
topDivider.Position = UDim2.new(0, 0, 1, -1)
topDivider.BackgroundColor3 = Theme.Border
topDivider.BackgroundTransparency = 0.35
topDivider.BorderSizePixel = 0
topDivider.Parent = top

-- Brand Badge in Header
local badge = Instance.new("Frame")
badge.Size = UDim2.fromOffset(28, 28)
badge.Position = UDim2.new(0, 12, 0.5, -14)
badge.BackgroundColor3 = Theme.Accent
badge.BorderSizePixel = 0
badge.Parent = top
Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 8)

local badgeGrad = Instance.new("UIGradient")
badgeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 125, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 62, 224)),
})
badgeGrad.Rotation = 45
badgeGrad.Parent = badge

local badgeText = Instance.new("TextLabel")
badgeText.Size = UDim2.fromScale(1, 1)
badgeText.BackgroundTransparency = 1
badgeText.Font = Enum.Font.GothamBold
badgeText.Text = "VD"
badgeText.TextColor3 = Color3.new(1, 1, 1)
badgeText.TextSize = 11
badgeText.Parent = badge

-- Title & Subtitle
local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(48, 8)
title.Size = UDim2.new(1, -128, 0, 17)
title.Font = Enum.Font.GothamBold
title.Text = "VD MINI HUB"
title.TextColor3 = Theme.TextPrimary
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(48, 25)
subtitle.Size = UDim2.new(1, -128, 0, 14)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "Violence District"
subtitle.TextColor3 = Theme.TextMuted
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = top

-- Header Buttons (Minimize & Close)
local function makeHeaderBtn(text, xOffset, hoverColor)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(28, 28)
    btn.Position = UDim2.new(1, xOffset, 0.5, -14)
    btn.BackgroundColor3 = Theme.Surface
    btn.AutoButtonColor = false
    btn.Text = text
    btn.TextColor3 = Theme.TextPrimary
    btn.TextSize = 16
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.Parent = top
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local btnStroke = Instance.new("UIStroke")
    btnStroke.Color = Theme.Border
    btnStroke.Transparency = 0.5
    btnStroke.Thickness = 1
    btnStroke.Parent = btn

    track(btn.MouseEnter:Connect(function()
        tween(btn, 0.14, { BackgroundColor3 = hoverColor })
    end))
    track(btn.MouseLeave:Connect(function()
        tween(btn, 0.14, { BackgroundColor3 = Theme.Surface })
    end))
    return btn
end

local minimizeBtn = makeHeaderBtn("–", -72, Theme.SurfaceHover)
local closeBtn = makeHeaderBtn("×", -38, Theme.Danger)

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(1, -24, 0, 34)
tabBar.Position = UDim2.fromOffset(12, 56)
tabBar.BackgroundColor3 = Theme.Header
tabBar.BorderSizePixel = 0
tabBar.Parent = main
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 10)

local tabBarStroke = Instance.new("UIStroke")
tabBarStroke.Color = Theme.Border
tabBarStroke.Transparency = 0.5
tabBarStroke.Thickness = 1
tabBarStroke.Parent = tabBar

local tabPadding = Instance.new("UIPadding")
tabPadding.PaddingTop = UDim.new(0, 3)
tabPadding.PaddingBottom = UDim.new(0, 3)
tabPadding.PaddingLeft = UDim.new(0, 3)
tabPadding.PaddingRight = UDim.new(0, 3)
tabPadding.Parent = tabBar

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

-- Content Area
local contentHolder = Instance.new("Frame")
contentHolder.Name = "ContentHolder"
contentHolder.Position = UDim2.fromOffset(0, 96)
contentHolder.Size = UDim2.new(1, 0, 1, -126)
contentHolder.BackgroundTransparency = 1
contentHolder.Parent = main

-- Footer Bar
local footer = Instance.new("Frame")
footer.Name = "Footer"
footer.Size = UDim2.new(1, 0, 0, 28)
footer.Position = UDim2.new(0, 0, 1, -28)
footer.BackgroundColor3 = Theme.Header
footer.BorderSizePixel = 0
footer.Parent = main

local footerDivider = Instance.new("Frame")
footerDivider.Size = UDim2.new(1, 0, 0, 1)
footerDivider.BackgroundColor3 = Theme.Border
footerDivider.BackgroundTransparency = 0.45
footerDivider.BorderSizePixel = 0
footerDivider.Parent = footer

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.fromOffset(7, 7)
statusDot.Position = UDim2.new(0, 14, 0.5, -3.5)
statusDot.BackgroundColor3 = Theme.TextMuted
statusDot.BorderSizePixel = 0
statusDot.Parent = footer
Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)

local footerLabel = Instance.new("TextLabel")
footerLabel.BackgroundTransparency = 1
footerLabel.Position = UDim2.fromOffset(27, 0)
footerLabel.Size = UDim2.new(1, -40, 1, 0)
footerLabel.Font = Enum.Font.GothamMedium
footerLabel.Text = "Ready  •  [–] Minimize"
footerLabel.TextColor3 = Theme.TextMuted
footerLabel.TextSize = 10
footerLabel.TextXAlignment = Enum.TextXAlignment.Left
footerLabel.Parent = footer

-- Minimized Floating Icon
local miniIcon = Instance.new("TextButton")
miniIcon.Name = "MiniIcon"
miniIcon.Size = UDim2.fromOffset(50, 50)
miniIcon.Position = UDim2.new(0, 20, 0.5, -25)
miniIcon.BackgroundColor3 = Theme.Header
miniIcon.AutoButtonColor = false
miniIcon.Text = ""
miniIcon.Visible = false
miniIcon.BorderSizePixel = 0
miniIcon.Parent = gui
Instance.new("UICorner", miniIcon).CornerRadius = UDim.new(0, 15)

local miniScale = Instance.new("UIScale")
miniScale.Scale = 1
miniScale.Parent = miniIcon

local miniStroke = Instance.new("UIStroke")
miniStroke.Color = Theme.Stroke
miniStroke.Transparency = 0.15
miniStroke.Thickness = 1.6
miniStroke.Parent = miniIcon

local miniGrad = Instance.new("UIGradient")
miniGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 34, 74)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 16, 28)),
})
miniGrad.Rotation = 135
miniGrad.Parent = miniIcon

local miniLabel = Instance.new("TextLabel")
miniLabel.Size = UDim2.fromScale(1, 1)
miniLabel.BackgroundTransparency = 1
miniLabel.Font = Enum.Font.GothamBold
miniLabel.Text = "VD"
miniLabel.TextColor3 = Theme.TextPrimary
miniLabel.TextSize = 15
miniLabel.Parent = miniIcon

local miniStatusDot = Instance.new("Frame")
miniStatusDot.Size = UDim2.fromOffset(10, 10)
miniStatusDot.Position = UDim2.new(1, -12, 0, 4)
miniStatusDot.BackgroundColor3 = Theme.ToggleOff
miniStatusDot.BorderSizePixel = 0
miniStatusDot.Parent = miniIcon
Instance.new("UICorner", miniStatusDot).CornerRadius = UDim.new(1, 0)

local miniDotStroke = Instance.new("UIStroke")
miniDotStroke.Color = Theme.Bg
miniDotStroke.Thickness = 1.5
miniDotStroke.Parent = miniStatusDot

track(miniIcon.MouseEnter:Connect(function()
    tween(miniScale, 0.15, { Scale = 1.07 })
end))
track(miniIcon.MouseLeave:Connect(function()
    tween(miniScale, 0.15, { Scale = 1 })
end))

-- Status updater (footer + mini icon dot)
local function updateStatus()
    local activeCount = 0
    local keys = { "AutoParry", "AutoSkillCheck", "KillerESP", "SurvivorESP", "ObjectiveESP", "GeneratorESP" }
    for _, k in ipairs(keys) do
        if Settings[k] then activeCount += 1 end
    end
    local hasActive = activeCount > 0
    local dotColor = hasActive and Theme.Success or Theme.TextMuted
    tween(statusDot, 0.18, { BackgroundColor3 = dotColor })
    tween(miniStatusDot, 0.18, { BackgroundColor3 = hasActive and Theme.Success or Theme.ToggleOff })
    footerLabel.Text = string.format("%d Active  •  Mode: %s  •  Range: %d st", activeCount, Settings.ParryMode, Settings.ParryRange)
end

-- Tabs System
local tabs = {}
local function createTab(name, order)
    local btn = Instance.new("TextButton")
    btn.Name = name .. "Tab"
    btn.Size = UDim2.new(0.5, -2, 1, 0)
    btn.BackgroundColor3 = Theme.Accent
    btn.BackgroundTransparency = 1
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamBold
    btn.Text = name
    btn.TextColor3 = Theme.TextMuted
    btn.TextSize = 11
    btn.BorderSizePixel = 0
    btn.LayoutOrder = order
    btn.Parent = tabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.Accent
    page.ScrollBarImageTransparency = 0.25
    page.CanvasSize = UDim2.fromOffset(0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = contentHolder

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent = page

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    local tabObj = { name = name, button = btn, page = page }
    table.insert(tabs, tabObj)

    track(btn.MouseButton1Click:Connect(function()
        for _, t in ipairs(tabs) do
            local selected = (t == tabObj)
            t.page.Visible = selected
            tween(t.button, 0.16, {
                BackgroundTransparency = selected and 0 or 1,
                TextColor3 = selected and Color3.new(1, 1, 1) or Theme.TextMuted,
            })
        end
    end))

    return page, tabObj
end

local combatPage, combatTab = createTab("COMBAT", 1)
local espPage = createTab("ESP", 2)

-- Activate default tab
combatTab.page.Visible = true
combatTab.button.BackgroundTransparency = 0
combatTab.button.TextColor3 = Color3.new(1, 1, 1)

-- UI Component Builders
local function makeSection(parent, text)
    local holder = Instance.new("Frame")
    holder.Name = "Section_" .. text
    holder.Size = UDim2.new(1, 0, 0, 22)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.Position = UDim2.fromOffset(2, 2)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = Color3.fromRGB(178, 152, 255)
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    return holder
end

local function makeRow(parent, labelText)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 42)
    row.BackgroundColor3 = Theme.Surface
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

    local rowStroke = Instance.new("UIStroke")
    rowStroke.Color = Theme.Border
    rowStroke.Transparency = 0.6
    rowStroke.Thickness = 1
    rowStroke.Parent = row

    local name = Instance.new("TextLabel")
    name.BackgroundTransparency = 1
    name.Position = UDim2.fromOffset(12, 0)
    name.Size = UDim2.new(1, -120, 1, 0)
    name.Font = Enum.Font.GothamMedium
    name.Text = labelText
    name.TextColor3 = Theme.TextPrimary
    name.TextSize = 12
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = row

    track(row.MouseEnter:Connect(function()
        tween(row, 0.14, { BackgroundColor3 = Theme.SurfaceHover })
    end))
    track(row.MouseLeave:Connect(function()
        tween(row, 0.14, { BackgroundColor3 = Theme.Surface })
    end))

    return row
end

local function makeToggle(parent, labelText, settingKey)
    local row = makeRow(parent, labelText)

    local switchBtn = Instance.new("TextButton")
    switchBtn.Size = UDim2.fromOffset(44, 22)
    switchBtn.Position = UDim2.new(1, -56, 0.5, -11)
    switchBtn.AutoButtonColor = false
    switchBtn.Text = ""
    switchBtn.BorderSizePixel = 0
    switchBtn.Parent = row
    Instance.new("UICorner", switchBtn).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.Position = UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = switchBtn
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function refresh(instant)
        local enabled = Settings[settingKey]
        local targetBg = enabled and Theme.Accent or Theme.ToggleOff
        local targetPos = enabled and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        if instant then
            switchBtn.BackgroundColor3 = targetBg
            knob.Position = targetPos
        else
            tween(switchBtn, 0.18, { BackgroundColor3 = targetBg })
            tween(knob, 0.18, { Position = targetPos }, Enum.EasingStyle.Quint)
        end
        updateStatus()
    end

    -- Make entire row clickable via overlay button or switch click
    track(switchBtn.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        refresh(false)
    end))

    refresh(true)
end

-- ==========================================
-- POPULATE COMBAT TAB
-- ==========================================
makeSection(combatPage, "AUTOMATION")
makeToggle(combatPage, "Auto Parry", "AutoParry")
makeToggle(combatPage, "Auto Skill Check", "AutoSkillCheck")

makeSection(combatPage, "PARRY SETTINGS")
makeToggle(combatPage, "Draw Range Circle", "DrawCircle")

-- Parry Distance Stepper
local rangeRow = makeRow(combatPage, "Parry Distance")

local stepperBox = Instance.new("Frame")
stepperBox.Size = UDim2.fromOffset(108, 26)
stepperBox.Position = UDim2.new(1, -120, 0.5, -13)
stepperBox.BackgroundColor3 = Theme.Header
stepperBox.BorderSizePixel = 0
stepperBox.Parent = rangeRow
Instance.new("UICorner", stepperBox).CornerRadius = UDim.new(0, 8)

local stepperStroke = Instance.new("UIStroke")
stepperStroke.Color = Theme.Border
stepperStroke.Transparency = 0.5
stepperStroke.Thickness = 1
stepperStroke.Parent = stepperBox

local minus = Instance.new("TextButton")
minus.Size = UDim2.fromOffset(26, 26)
minus.Position = UDim2.fromOffset(0, 0)
minus.BackgroundTransparency = 1
minus.Text = "−"
minus.Font = Enum.Font.GothamBold
minus.TextSize = 15
minus.TextColor3 = Theme.TextPrimary
minus.Parent = stepperBox

local rangeValue = Instance.new("TextLabel")
rangeValue.BackgroundTransparency = 1
rangeValue.Size = UDim2.new(1, -52, 1, 0)
rangeValue.Position = UDim2.fromOffset(26, 0)
rangeValue.Font = Enum.Font.GothamBold
rangeValue.TextColor3 = Color3.fromRGB(200, 178, 255)
rangeValue.TextSize = 11
rangeValue.Parent = stepperBox

local plus = Instance.new("TextButton")
plus.Size = UDim2.fromOffset(26, 26)
plus.Position = UDim2.new(1, -26, 0, 0)
plus.BackgroundTransparency = 1
plus.Text = "+"
plus.Font = Enum.Font.GothamBold
plus.TextSize = 15
plus.TextColor3 = Theme.TextPrimary
plus.Parent = stepperBox

local function refreshRange()
    rangeValue.Text = tostring(Settings.ParryRange) .. " st"
    updateStatus()
end
track(minus.MouseButton1Click:Connect(function()
    Settings.ParryRange = math.max(6, Settings.ParryRange - 1)
    refreshRange()
end))
track(plus.MouseButton1Click:Connect(function()
    Settings.ParryRange = math.min(30, Settings.ParryRange + 1)
    refreshRange()
end))
refreshRange()

-- Parry Mode Selector
local modeRow = makeRow(combatPage, "Parry Mode")
local modeButton = Instance.new("TextButton")
modeButton.Size = UDim2.fromOffset(86, 26)
modeButton.Position = UDim2.new(1, -98, 0.5, -13)
modeButton.BackgroundColor3 = Theme.Accent
modeButton.AutoButtonColor = false
modeButton.TextColor3 = Color3.new(1, 1, 1)
modeButton.Font = Enum.Font.GothamBold
modeButton.TextSize = 11
modeButton.BorderSizePixel = 0
modeButton.Parent = modeRow
Instance.new("UICorner", modeButton).CornerRadius = UDim.new(0, 8)

track(modeButton.MouseEnter:Connect(function()
    tween(modeButton, 0.14, { BackgroundColor3 = Theme.AccentDark })
end))
track(modeButton.MouseLeave:Connect(function()
    tween(modeButton, 0.14, { BackgroundColor3 = Theme.Accent })
end))

local modes = { "Auto", "PC", "Mobile" }
local function refreshMode()
    modeButton.Text = Settings.ParryMode
    updateStatus()
end
track(modeButton.MouseButton1Click:Connect(function()
    local index = table.find(modes, Settings.ParryMode) or 1
    Settings.ParryMode = modes[index % #modes + 1]
    refreshMode()
end))
refreshMode()

-- ==========================================
-- POPULATE ESP TAB
-- ==========================================
makeSection(espPage, "PLAYERS")
makeToggle(espPage, "Killer ESP", "KillerESP")
makeToggle(espPage, "Survivor ESP", "SurvivorESP")

makeSection(espPage, "PLAYER DETAILS")
makeToggle(espPage, "Name ESP", "NameESP")
makeToggle(espPage, "Distance ESP", "DistanceESP")
makeToggle(espPage, "Health ESP", "HealthESP")

makeSection(espPage, "OBJECTIVES")
makeToggle(espPage, "Objective ESP", "ObjectiveESP")
makeToggle(espPage, "Generator ESP", "GeneratorESP")

-- ==========================================
-- MINIMIZE / RESTORE & DRAGGING
-- ==========================================
local isMinimized = false
local isAnimating = false

local function setMinimized(state)
    if isAnimating or isMinimized == state then return end
    isAnimating = true
    isMinimized = state

    if state then
        local t = tween(mainScale, 0.16, { Scale = 0.85 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        t.Completed:Connect(function()
            main.Visible = false
            miniIcon.Visible = true
            miniScale.Scale = 0.65
            local pop = tween(miniScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            pop.Completed:Connect(function()
                isAnimating = false
            end)
        end)
    else
        local t = tween(miniScale, 0.14, { Scale = 0.65 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        t.Completed:Connect(function()
            miniIcon.Visible = false
            main.Visible = true
            mainScale.Scale = 0.88
            local pop = tween(mainScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            pop.Completed:Connect(function()
                isAnimating = false
            end)
        end)
    end
end

track(minimizeBtn.MouseButton1Click:Connect(function()
    setMinimized(true)
end))

-- Keybind RightShift (PC shortcut to toggle minimize)
track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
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

-- Drag & Tap Minimized Icon (membedakan klik biasa vs geser)
do
    local dragging, moved, dragStart, startPos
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
            miniIcon.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if not moved then
                setMinimized(false)
            end
        end
    end))
end

-- ==========================================
-- GAMEPLAY LOGIC (ORIGINAL FEATURES)
-- ==========================================

-- Auto Skill Check: uses the game's own Generator/Healing skill-check remotes.
local function isKiller()
    local char = LocalPlayer.Character
    local team = LocalPlayer.Team
    if team and string.find(string.lower(team.Name), "killer", 1, true) then
        return true
    end
    if char and (char:GetAttribute("IsKiller") == true
        or char:GetAttribute("RoundKiller") == true) then
        return true
    end
    return false
end

local function setupSkillCheck()
    local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
    if not remotes then return end

    local function hook(folderName, isGenerator)
        local folder = remotes:FindFirstChild(folderName)
        if not folder then return end
        local startEvent = folder:FindFirstChild("SkillCheckEvent")
        local resultEvent = folder:FindFirstChild("SkillCheckResultEvent")
        if not (startEvent and startEvent:IsA("RemoteEvent")
            and resultEvent and resultEvent:IsA("RemoteEvent")) then
            return
        end

        track(startEvent.OnClientEvent:Connect(function(...)
            if not Settings.AutoSkillCheck or isKiller() then return end
            local args = { ... }
            local character = LocalPlayer.Character
            if not character then return end

            local requestId
            local targetCharacter
            if isGenerator then
                targetCharacter = args[3]
                requestId = args[5]
            else
                targetCharacter = args[3]
                requestId = args[4]
            end
            if targetCharacter ~= character then return end

            local interactable = character:FindFirstChild("CheckInterractable")
            if not interactable then return end
            local activeAttribute = isGenerator and "isRepairing" or "isHealing"
            local requestAttribute = isGenerator and "RepairRequestId" or "HealRequestId"
            if interactable:GetAttribute(activeAttribute) ~= true then return end
            if requestId and interactable:GetAttribute(requestAttribute) ~= requestId then return end

            local token = args[isGenerator and 3 or 2]
            local target = args[1]
            local point = args[2]

            task.delay(0.15, function()
                if not Settings.AutoSkillCheck or LocalPlayer.Character ~= character then return end
                if not character.Parent or not interactable.Parent then return end
                if interactable:GetAttribute(activeAttribute) ~= true then return end
                if requestId and interactable:GetAttribute(requestAttribute) ~= requestId then return end

                if isGenerator then
                    resultEvent:FireServer("success", 1, target, point, token, character)
                else
                    resultEvent:FireServer("success", 1, target, token, character)
                end
            end)
        end))
    end

    hook("Generator", true)
    hook("Healing", false)
end

task.spawn(setupSkillCheck)

-- Range circle: a thin translucent cylinder that follows the local character.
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
        circlePart.Color = Color3.fromRGB(153, 105, 255)
        circlePart.Transparency = 0.78
        circlePart.Size = Vector3.new(0.06, Settings.ParryRange * 2, Settings.ParryRange * 2)
        circlePart.Parent = workspace
    end
    circlePart.Size = Vector3.new(0.06, Settings.ParryRange * 2, Settings.ParryRange * 2)
    circlePart.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.85, 0))
        * CFrame.Angles(0, 0, math.rad(90))
end

local function isLocalKiller()
    local team = LocalPlayer.Team
    local character = LocalPlayer.Character
    if team and string.find(string.lower(team.Name), "killer", 1, true) then return true end
    return character and (character:GetAttribute("IsKiller") == true
        or character:GetAttribute("RoundKiller") == true) or false
end

local function isEnemyKiller(player)
    if player == LocalPlayer or not player.Character then return false end
    local team = player.Team
    local character = player.Character
    if team and string.find(string.lower(team.Name), "killer", 1, true) then return true end
    if character:GetAttribute("IsKiller") == true
        or character:GetAttribute("RoundKiller") == true
        or character:GetAttribute("MorphedKiller") ~= nil
        or character:GetAttribute("RankedMorphedKiller") ~= nil then
        return true
    end
    return false
end

local function getParryMode()
    if Settings.ParryMode ~= "Auto" then return Settings.ParryMode end
    local platform = LocalPlayer:GetAttribute("platform")
    if platform == "Mobile" or (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) then
        return "Mobile"
    end
    return "PC"
end

local function getParryTool(character)
    local tool = character and (character:FindFirstChild("Parrying Dagger"))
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
        if ok and type(result) == "table" then
            parryClient = result
        end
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
        if isEnemyKiller(player) then
            local enemy = player.Character
            local enemyRoot = enemy and enemy:FindFirstChild("HumanoidRootPart")
            local enemyHumanoid = enemy and enemy:FindFirstChildOfClass("Humanoid")
            if enemyRoot and enemyHumanoid and enemyHumanoid.Health > 0 then
                local distance = (enemyRoot.Position - root.Position).Magnitude
                if distance <= bestDistance then
                    local animator = enemyHumanoid:FindFirstChildOfClass("Animator")
                    if animator then
                        for _, animationTrack in ipairs(animator:GetPlayingAnimationTracks()) do
                            local animation = animationTrack.Animation
                            local trackName = string.lower((animationTrack.Name or "") .. " "
                                .. (animation and animation.Name or ""))
                            local attackLike = trackName:find("attack", 1, true)
                                or trackName:find("swing", 1, true)
                                or trackName:find("slash", 1, true)
                                or trackName:find("strike", 1, true)
                                or trackName:find("stab", 1, true)
                                or trackName:find("melee", 1, true)
                            local mode = getParryMode()
                            local startWindow = (mode == "Mobile") and 0.62 or 0.48
                            if attackLike and animationTrack.IsPlaying
                                and animationTrack.TimePosition <= startWindow then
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
    updateCircle()
    if Settings.AutoParry then
        tryParry()
    elseif circlePart and not Settings.DrawCircle then
        removeCircle()
    end
end))

-- ESP: local-only visual overlays.
local espFolder = Instance.new("Folder")
espFolder.Name = "VD_ESP_Visuals"
espFolder.Parent = gui

local playerEsp = {}
local objectEsp = {}
local lastEspUpdate = 0

local function playerRole(player)
    local character = player.Character
    local teamName = player.Team and string.lower(player.Team.Name) or ""
    if teamName:find("killer", 1, true)
        or (character and (character:GetAttribute("IsKiller") == true
            or character:GetAttribute("RoundKiller") == true
            or character:GetAttribute("MorphedKiller") ~= nil
            or character:GetAttribute("RankedMorphedKiller") ~= nil)) then
        return "Killer"
    end
    if teamName:find("survivor", 1, true)
        or teamName:find("runner", 1, true)
        or (character and (character:GetAttribute("IsSurvivor") == true
            or character:GetAttribute("RoundSurvivor") == true)) then
        return "Survivor"
    end
    return nil
end

local function clearPlayerEsp(player)
    local data = playerEsp[player]
    if not data then return end
    if data.billboard then data.billboard:Destroy() end
    if data.highlight then data.highlight:Destroy() end
    playerEsp[player] = nil
end

local function createPlayerEsp(player)
    if player == LocalPlayer or playerEsp[player] then return end
    local character = player.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "VD_PlayerHighlight"
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.78
    highlight.OutlineTransparency = 0.08
    highlight.Adornee = character
    highlight.Parent = espFolder

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "VD_PlayerInfo"
    billboard.Adornee = root
    billboard.Size = UDim2.fromOffset(170, 58)
    billboard.StudsOffset = Vector3.new(0, 3.2, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = espFolder

    local text = Instance.new("TextLabel")
    text.Name = "Info"
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Font = Enum.Font.GothamBold
    text.TextSize = 11
    text.TextStrokeTransparency = 0.35
    text.TextWrapped = true
    text.Parent = billboard

    playerEsp[player] = {
        character = character,
        highlight = highlight,
        billboard = billboard,
        text = text,
    }
end

local function isMatchingObject(instance, mode)
    local name = string.lower(instance.Name)
    if mode == "Generator" then
        return name:find("generator", 1, true) ~= nil
            or name:find("gen_", 1, true) ~= nil
    end
    return name:find("objective", 1, true) ~= nil
        or name:find("exitgate", 1, true) ~= nil
        or name:find("exit_gate", 1, true) ~= nil
        or name:find("switch", 1, true) ~= nil
end

local function getObjectAdornee(instance)
    if instance:IsA("Model") then
        return instance, instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
    elseif instance:IsA("BasePart") then
        if instance.Parent and instance.Parent:IsA("Model")
            and isMatchingObject(instance.Parent, "Objective") then
            return nil, nil
        end
        return instance, instance
    end
    return nil, nil
end

local function clearObjectEsp(instance)
    local data = objectEsp[instance]
    if not data then return end
    if data.billboard then data.billboard:Destroy() end
    if data.highlight then data.highlight:Destroy() end
    objectEsp[instance] = nil
end

local function refreshObjectEsp()
    local wanted = {}
    if Settings.ObjectiveESP or Settings.GeneratorESP then
        for _, instance in ipairs(workspace:GetDescendants()) do
            if instance:IsA("Model") or instance:IsA("BasePart") then
                local generator = Settings.GeneratorESP and isMatchingObject(instance, "Generator")
                local objective = Settings.ObjectiveESP and isMatchingObject(instance, "Objective")
                if generator or objective then
                    local target, part = getObjectAdornee(instance)
                    if target and part then
                        wanted[target] = generator and "Generator" or "Objective"
                    end
                end
            end
        end
    end

    for instance in pairs(objectEsp) do
        if not wanted[instance] or not instance.Parent then
            clearObjectEsp(instance)
        end
    end

    for instance, kind in pairs(wanted) do
        if not objectEsp[instance] then
            local target, part = getObjectAdornee(instance)
            if target and part then
                local highlight = Instance.new("Highlight")
                highlight.Name = "VD_ObjectHighlight"
                highlight.Adornee = target
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.FillTransparency = 0.82
                highlight.OutlineTransparency = 0.05
                highlight.FillColor = kind == "Generator"
                    and Color3.fromRGB(255, 190, 75)
                    or Color3.fromRGB(90, 220, 255)
                highlight.OutlineColor = highlight.FillColor
                highlight.Parent = espFolder

                local billboard = Instance.new("BillboardGui")
                billboard.Name = "VD_ObjectLabel"
                billboard.Adornee = part
                billboard.Size = UDim2.fromOffset(130, 25)
                billboard.StudsOffset = Vector3.new(0, 2.5, 0)
                billboard.AlwaysOnTop = true
                billboard.Parent = espFolder

                local label = Instance.new("TextLabel")
                label.Size = UDim2.fromScale(1, 1)
                label.BackgroundTransparency = 1
                label.Font = Enum.Font.GothamBold
                label.TextSize = 11
                label.TextStrokeTransparency = 0.3
                label.TextColor3 = highlight.FillColor
                label.Text = kind
                label.Parent = billboard

                objectEsp[instance] = { highlight = highlight, billboard = billboard }
            end
        end
    end
end

local function updateEsp()
    local anyPlayerEsp = Settings.KillerESP or Settings.SurvivorESP
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local role = playerRole(player)
            local shouldShow = anyPlayerEsp and role
                and ((role == "Killer" and Settings.KillerESP)
                    or (role == "Survivor" and Settings.SurvivorESP))
            if not shouldShow then
                clearPlayerEsp(player)
            else
                local data = playerEsp[player]
                if data and data.character ~= player.Character then
                    clearPlayerEsp(player)
                    data = nil
                end
                if not data then
                    createPlayerEsp(player)
                    data = playerEsp[player]
                end
                if data then
                    local character = player.Character
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    local localRoot = LocalPlayer.Character
                        and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    local color = role == "Killer"
                        and Color3.fromRGB(255, 82, 105)
                        or Color3.fromRGB(90, 220, 145)
                    data.highlight.Enabled = true
                    data.highlight.FillColor = color
                    data.highlight.OutlineColor = color
                    data.billboard.Enabled = true

                    local lines = {}
                    if Settings.NameESP then table.insert(lines, player.DisplayName) end
                    if Settings.DistanceESP and root and localRoot then
                        table.insert(lines, tostring(math.floor((root.Position - localRoot.Position).Magnitude + 0.5)) .. " studs")
                    end
                    if Settings.HealthESP and humanoid then
                        table.insert(lines, "HP " .. tostring(math.ceil(humanoid.Health))
                            .. "/" .. tostring(math.ceil(humanoid.MaxHealth)))
                    end
                    if #lines == 0 then table.insert(lines, role) end
                    data.text.Text = table.concat(lines, "  |  ")
                    data.text.TextColor3 = color
                    data.billboard.Enabled = root ~= nil
                    data.highlight.Enabled = character ~= nil
                end
            end
        end
    end
end

track(Players.PlayerRemoving:Connect(clearPlayerEsp))
track(RunService.Heartbeat:Connect(function()
    if tick() - lastEspUpdate < 0.35 then return end
    lastEspUpdate = tick()
    updateEsp()
    refreshObjectEsp()
end))

-- Close & Full Cleanup
track(closeBtn.MouseButton1Click:Connect(function()
    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
    removeCircle()
    for player in pairs(playerEsp) do clearPlayerEsp(player) end
    for instance in pairs(objectEsp) do clearObjectEsp(instance) end
    gui:Destroy()
end))
