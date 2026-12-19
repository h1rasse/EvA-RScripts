-- EVA | VIOLANCE DISTRICT (Monochrome Compact Edition)
-- Features: Auto Parry + Complete Auto Skill Check + Full EvA & VD ESP/Info

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local CoreGui = nil
pcall(function() CoreGui = game:GetService("CoreGui") end)
local VirtualInputManager = nil
pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait(0.1)  
    LocalPlayer = Players.LocalPlayer
end

-- Resolve safest GUI parent (gethui -> CoreGui -> PlayerGui)
local function getGuiParent()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and typeof(res) == "Instance" then
            return res
        end
    end
    if CoreGui then
        local ok = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = CoreGui
            probe:Destroy()
        end)
        if ok then
            return CoreGui
        end
    end
    return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
end

local function cleanupOldGui(name)
    local containers = {}
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and typeof(h) == "Instance" then table.insert(containers, h) end
    end
    if CoreGui then table.insert(containers, CoreGui) end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then table.insert(containers, pg) end
    for _, parentObj in ipairs(containers) do
        pcall(function()
            local existing = parentObj:FindFirstChild(name)
            if existing then existing:Destroy() end
        end)
    end
end

local GUI_NAME = "VD_MiniPanel"
cleanupOldGui(GUI_NAME)

local GuiParent = getGuiParent()
if not GuiParent then return end

-- Shared Settings & Theme
local Settings = {

    -- ===== [AIMBOT] SETTINGS =====
-- Gun Helpers
gunAimbot = false,
gunAimbotMode = "Auto",        -- Auto (tanpa tombol, cocok HP) / Hold / Toggle
gunAimbotKey = "E",            -- KeyCode name
gunAimbotFOV = 220,
gunAimbotSmooth = 0.25,
gunAimbotPart = "Head",        -- Head / Torso
gunAimbotTeamCheck = true,
gunAimbotWallCheck = true,
gunAimbotVisibleOnly = true,
gunAimbotDebug = false,
gunAimbotPrediction = 0.12,

noRecoil = false,
instantCharge = false,
showTracer = false,
tracerColor = Color3.fromRGB(255, 70, 90),
tracerLifetime = 0.45,
showHitmarker = false,
hitmarkerColor = Color3.fromRGB(255, 255, 255),

showFOVCircle = false,
showCrosshair = false,
crosshairSize = 6,
crosshairGap = 4,
crosshairColor = Color3.fromRGB(255, 255, 255),

-- Ability Aimbot
veilSpearAimbot = false,
veilSpearSilent = false,
veilSpearKey = "R",
veilSpearFOV = 140,
veilSpearSmooth = 0.2,
veilSpearPrediction = 0.18,

cureFlaskAimbot = false,
cureFlaskKey = "T",
cureFlaskFOV = 130,
cureFlaskSmooth = 0.2,
cureFlaskArc = 0.55,

stalkerGrabAimbot = false,
stalkerAutoStalk = false,
stalkerGrabKey = "F",
stalkerGrabFOV = 110,
stalkerGrabSmooth = 0.22,

butcherChainAimbot = false,
butcherChainKey = "G",
butcherChainFOV = 160,
butcherChainSmooth = 0.25,
butcherChainPrediction = 0.22,
lungeLock = false,
lungeLockRange = 22,
    AutoParry = false,
    DrawCircle = true,
    ParryRange = 18,
    ParryDebug = false,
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

    -- Chams (reuses existing player highlight, zero duplicate)
    chamsEnabled = false,
    chamsOpacity = 55,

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

local App = {
    destroyed = false,
    connections = {},
    settingCallbacks = {},
    uiRefreshers = {},
    cleanupCallbacks = {},
    updateSkillCheck = nil,
    updateSurvivorItemPositions = nil,
}

local function track(conn)
    if conn then
        table.insert(App.connections, conn)
    end
    return conn
end

local function addStroke(parent, color, thickness, transparency)
    local st = Instance.new("UIStroke")
    st.Color = color or Theme.Border
    st.Thickness = thickness or 1
    if transparency then st.Transparency = transparency end
    pcall(function() st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
    st.Parent = parent
    return st
end

-- =====================================================================
-- SHARED HELPERS
-- =====================================================================
local Helpers = {}
do
    local cachedMobile, cachedMobileAt = nil, 0

    function Helpers.isMobile()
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

    function Helpers.isKillerPlayer(plr, char)
        if not plr then return false end
        char = char or plr.Character

        -- explicit round/role flags on the Player (same order as the original hub)
        if plr:GetAttribute("RoundSurvivor") == true or plr:GetAttribute("Survivor") == true
            or plr:GetAttribute("RankedRole") == "Survivor" then
            return false
        end
        if plr:GetAttribute("RoundKiller") == true or plr:GetAttribute("IsKiller") == true
            or plr:GetAttribute("RankedRole") == "Killer" then
            return true
        end

        if plr.Team then
            local tn = plr.Team.Name:lower()
            if tn:find("killer") or tn:find("assas") then return true end
            if tn:find("survivor") or tn:find("sobrev") then return false end
        end

        if char then
            if char:FindFirstChild("Skillcheck-gen") or char:FindFirstChild("Skillcheck-player") then
                return false
            end
            if char:GetAttribute("MorphedKiller") ~= nil
                or char:GetAttribute("RankedMorphedKiller") ~= nil
                or char:GetAttribute("IsKiller") == true
                or char:GetAttribute("RoundKiller") == true then
                return true
            end
            if char:FindFirstChild("Lookscriptkiller") or char:FindFirstChild("KillerCollider")
                or char:FindFirstChild("Killerost") or char:FindFirstChild("Instinct") then
                return true
            end
            local root = char:FindFirstChild("HumanoidRootPart")
                or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
            if root and (root:FindFirstChild("RedSurfaceLight")
                or root:FindFirstChild("KillerRedStainAttachment")
                or root:FindFirstChild("KillerRedStain")) then
                return true
            end
        end

        local role = plr:GetAttribute("Role") or (char and char:GetAttribute("Role"))
        if type(role) == "string" and role:lower():find("killer") then
            return true
        end
        return false
    end

    function Helpers.isLocalKiller()
        return Helpers.isKillerPlayer(LocalPlayer, LocalPlayer.Character)
    end

    function Helpers.isInActiveRound()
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

    function Helpers.getLocalRootPos()
        local char = LocalPlayer.Character
        local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
        if root then return root.Position end
        local cam = workspace.CurrentCamera
        return cam and cam.CFrame.Position or nil
    end

    function Helpers.formatDistance(targetPos)
        if not Settings.showDistance or not targetPos then return "" end
        local myPos = Helpers.getLocalRootPos()
        if not myPos then return "" end
        return string.format("[%dm]", math.floor((targetPos - myPos).Magnitude + 0.5))
    end
end

-- =====================================================================
-- 1. UI CONSTRUCTION (CREATED FIRST SO IT ALWAYS APPEARS)
-- =====================================================================
local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = GuiParent

local itemOverlayLayer = Instance.new("Frame")
itemOverlayLayer.Name = "ItemESPLayer"
itemOverlayLayer.Size = UDim2.fromScale(1, 1)
itemOverlayLayer.BackgroundTransparency = 1
itemOverlayLayer.ZIndex = 1
itemOverlayLayer.Parent = gui

local espFolder = Instance.new("Folder")
espFolder.Name = "OverlayVisuals"
espFolder.Parent = gui

do
    local PANEL_WIDTH = 340
    local PANEL_HEIGHT = 360
    local HEADER_HEIGHT = 42
    local BASE_SCALE = 1 / 1.5 -- 1.5x smaller on screen (~227x240)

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
    addStroke(main, Theme.Border, 1.4)

    local mainScale = Instance.new("UIScale")
    mainScale.Scale = BASE_SCALE * 0.85
    mainScale.Parent = main

    -- Transparent Header (no square corners poking outside rounded border)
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
        addStroke(btn, Theme.Border, 1)
        return btn
    end

    local minBtn = makeHeaderBtn("–", -66)
    local closeBtn = makeHeaderBtn("×", -36)

    -- Tab Bar (Horizontal Scrollable)
    local TAB_WIDTH = 94
    local TAB_GAP = 4
    local TAB_PAD = 3
    local TAB_VIEW_WIDTH = PANEL_WIDTH - 24

    local tabBar = Instance.new("Frame")
    tabBar.Name = "TabBar"
    tabBar.Position = UDim2.fromOffset(12, HEADER_HEIGHT + 8)
    tabBar.Size = UDim2.new(1, -24, 0, 32)
    tabBar.BackgroundColor3 = Theme.Surface
    tabBar.BorderSizePixel = 0
    tabBar.ClipsDescendants = true
    tabBar.Parent = main
    Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)
    addStroke(tabBar, Theme.Border, 1)

    local tabScroll = Instance.new("ScrollingFrame")
    tabScroll.Name = "TabScroll"
    tabScroll.Size = UDim2.fromScale(1, 1)
    tabScroll.BackgroundTransparency = 1
    tabScroll.BorderSizePixel = 0
    tabScroll.ClipsDescendants = true
    tabScroll.ScrollingDirection = Enum.ScrollingDirection.X
    tabScroll.ScrollBarThickness = 0
    tabScroll.CanvasSize = UDim2.fromOffset(0, 0)
    pcall(function() tabScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable end)
    tabScroll.Parent = tabBar

    local tabPadding = Instance.new("UIPadding")
    tabPadding.PaddingLeft = UDim.new(0, TAB_PAD)
    tabPadding.PaddingRight = UDim.new(0, TAB_PAD)
    tabPadding.PaddingTop = UDim.new(0, TAB_PAD)
    tabPadding.PaddingBottom = UDim.new(0, TAB_PAD)
    tabPadding.Parent = tabScroll

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    tabLayout.Padding = UDim.new(0, TAB_GAP)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Parent = tabScroll

    -- PC Mouse Drag & Wheel support for horizontal TabBar scrolling (Mobile uses native touch scroll)
    local tabDragging = false
    local tabDragMoved = false
    local tabDragStartX = 0
    local tabStartCanvasX = 0
    local tabBarHover = false

    local function beginTabDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            tabDragging = true
            tabDragMoved = false
            tabDragStartX = input.Position.X
            tabStartCanvasX = tabScroll.CanvasPosition.X
        end
    end

    track(tabScroll.InputBegan:Connect(beginTabDrag))
    track(tabBar.MouseEnter:Connect(function() tabBarHover = true end))
    track(tabBar.MouseLeave:Connect(function() tabBarHover = false end))

    track(UserInputService.InputChanged:Connect(function(input)
        if tabDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local scale = math.max(mainScale.Scale, 0.1)
            local dx = (input.Position.X - tabDragStartX) / scale
            if math.abs(dx) > 5 then
                tabDragMoved = true
            end
            if tabDragMoved then
                local maxX = math.max(0, tabScroll.CanvasSize.X.Offset - TAB_VIEW_WIDTH)
                tabScroll.CanvasPosition = Vector2.new(math.clamp(tabStartCanvasX - dx, 0, maxX), 0)
            end
        elseif tabBarHover and input.UserInputType == Enum.UserInputType.MouseWheel then
            local maxX = math.max(0, tabScroll.CanvasSize.X.Offset - TAB_VIEW_WIDTH)
            local targetX = math.clamp(tabScroll.CanvasPosition.X - (input.Position.Z * 42), 0, maxX)
            TweenService:Create(
                tabScroll,
                TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { CanvasPosition = Vector2.new(targetX, 0) }
            ):Play()
        end
    end))

    track(UserInputService.InputEnded:Connect(function(input)
        if tabDragging and input.UserInputType == Enum.UserInputType.MouseButton1 then
            tabDragging = false
            task.defer(function()
                tabDragMoved = false
            end)
        end
    end))

    -- Pages Container
    local pagesHolder = Instance.new("Frame")
    pagesHolder.Name = "Pages"
    pagesHolder.Position = UDim2.fromOffset(0, HEADER_HEIGHT + 46)
    pagesHolder.Size = UDim2.new(1, 0, 1, -(HEADER_HEIGHT + 58))
    pagesHolder.BackgroundTransparency = 1
    pagesHolder.ClipsDescendants = true
    pagesHolder.Parent = main

    local tabs = {}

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

        -- Auto-scroll selected tab into view horizontally
        local tabLeft = TAB_PAD + (target.index - 1) * (TAB_WIDTH + TAB_GAP)
        local tabRight = tabLeft + TAB_WIDTH
        local curX = tabScroll.CanvasPosition.X
        local maxX = math.max(0, tabScroll.CanvasSize.X.Offset - TAB_VIEW_WIDTH)
        local newX = curX

        if (tabLeft - TAB_PAD) < curX then
            newX = math.max(0, tabLeft - TAB_PAD)
        elseif (tabRight + TAB_PAD) > (curX + TAB_VIEW_WIDTH) then
            newX = math.min(maxX, tabRight + TAB_PAD - TAB_VIEW_WIDTH)
        end

        if newX ~= curX then
            TweenService:Create(
                tabScroll,
                TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { CanvasPosition = Vector2.new(newX, 0) }
            ):Play()
        end
    end

    local function createTab(name)
        local idx = #tabs + 1

        local btn = Instance.new("TextButton")
        btn.Name = "Tab_" .. name
        btn.LayoutOrder = idx
        btn.Size = UDim2.new(0, TAB_WIDTH, 1, 0)
        btn.BackgroundColor3 = Theme.Surface
        btn.BackgroundTransparency = 1
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.GothamBold
        btn.Text = name
        btn.TextColor3 = Theme.TextMuted
        btn.TextSize = 11.5
        btn.AutoButtonColor = false
        btn.Parent = tabScroll
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        local totalW = (TAB_PAD * 2) + (idx * TAB_WIDTH) + (math.max(0, idx - 1) * TAB_GAP)
        tabScroll.CanvasSize = UDim2.fromOffset(totalW, 0)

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
        scroll.CanvasSize = UDim2.fromOffset(0, 0)
        pcall(function() scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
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

        track(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            scroll.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 14)
        end))

        local tabObj = { index = idx, name = name, button = btn, page = scroll, layout = layout }
        table.insert(tabs, tabObj)

        track(btn.InputBegan:Connect(beginTabDrag))
        track(btn.MouseButton1Click:Connect(function()
            if tabDragMoved then return end
            selectTab(tabObj)
        end))

        return tabObj
    end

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
        addStroke(row, Theme.Border, 1)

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
            local cb = App.settingCallbacks[settingKey]
            if cb then pcall(cb, Settings[settingKey]) end
        end))
        table.insert(App.uiRefreshers, function() refresh(true) end)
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
        addStroke(btn, Theme.Border, 1)

        local function refresh()
            btn.Text = tostring(Settings[settingKey])
        end

        track(btn.MouseButton1Click:Connect(function()
            local idx = table.find(options, Settings[settingKey]) or 1
            Settings[settingKey] = options[(idx % #options) + 1]
            refresh()
            local cb = App.settingCallbacks[settingKey]
            if cb then pcall(cb, Settings[settingKey]) end
        end))
        table.insert(App.uiRefreshers, refresh)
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
        addStroke(minus, Theme.Border, 1)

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
        addStroke(plus, Theme.Border, 1)

        local function refresh()
            valLbl.Text = tostring(Settings[settingKey]) .. (suffix or "")
        end

        track(minus.MouseButton1Click:Connect(function()
            Settings[settingKey] = math.max(minVal, Settings[settingKey] - inc)
            refresh()
            local cb = App.settingCallbacks[settingKey]
            if cb then pcall(cb, Settings[settingKey]) end
        end))
        track(plus.MouseButton1Click:Connect(function()
            Settings[settingKey] = math.min(maxVal, Settings[settingKey] + inc)
            refresh()
            local cb = App.settingCallbacks[settingKey]
            if cb then pcall(cb, Settings[settingKey]) end
        end))
        table.insert(App.uiRefreshers, refresh)
        refresh()
    end

    local function addButton(tabObj, labelText, buttonText, onClick)
        local row = addRow(tabObj, labelText)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.fromOffset(100, 24)
        btn.Position = UDim2.new(1, -112, 0.5, -12)
        btn.BackgroundColor3 = Theme.Surface
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.GothamBold
        btn.Text = buttonText
        btn.TextColor3 = Theme.White
        btn.TextSize = 11
        btn.AutoButtonColor = false
        btn.Parent = row
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        addStroke(btn, Theme.Border, 1)
        track(btn.MouseButton1Click:Connect(function()
            if onClick then pcall(onClick) end
        end))
        return btn
    end

    local function addTextBox(tabObj, labelText, placeholder, defaultText, onSubmit)
        local row = addRow(tabObj, labelText)
        local box = Instance.new("TextBox")
        box.Size = UDim2.fromOffset(150, 24)
        box.Position = UDim2.new(1, -162, 0.5, -12)
        box.BackgroundColor3 = Theme.Surface
        box.BorderSizePixel = 0
        box.Font = Enum.Font.GothamMedium
        box.PlaceholderText = placeholder or ""
        box.PlaceholderColor3 = Theme.TextMuted
        box.Text = defaultText or ""
        box.TextColor3 = Theme.White
        box.TextSize = 11
        box.ClearTextOnFocus = false
        box.TextTruncate = Enum.TextTruncate.AtEnd
        box.Parent = row
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
        addStroke(box, Theme.Border, 1)
        track(box.FocusLost:Connect(function()
            if onSubmit then pcall(onSubmit, box.Text) end
        end))
        return box
    end

    local function addInfo(tabObj, text)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 38)
        row.BackgroundColor3 = Theme.Surface
        row.BorderSizePixel = 0
        row.Parent = tabObj.page
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Position = UDim2.fromOffset(12, 0)
        label.Size = UDim2.new(1, -24, 1, 0)
        label.Font = Enum.Font.GothamMedium
        label.Text = text
        label.TextColor3 = Theme.TextMuted
        label.TextSize = 11
        label.TextWrapped = true
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = row
        return label
    end

    -- Build 4 Clean Tabs (Horizontal Scrollable)
    local combatTab = createTab("Combat")
    local playerEspTab = createTab("Player ESP")
    local worldEspTab = createTab("World ESP")
    local aimbotTab = createTab("Aimbot")
    local configTab = createTab("Config")

    -- Tab 1: Combat
    addSection(combatTab, "Auto Parry")
    addToggle(combatTab, "Auto Parry", "AutoParry")
    addToggle(combatTab, "Range Circle", "DrawCircle")
    addStepper(combatTab, "Parry Distance", "ParryRange", 6, 30, " st", 1)
    addCycle(combatTab, "Parry Mode", "ParryMode", { "Auto", "PC", "Mobile" })
addToggle(combatTab, "Parry Debug (Console)", "ParryDebug")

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

    -- Tab 4: Aimbot [AIMBOT]
addSection(aimbotTab, "Gun Helpers")
addToggle(aimbotTab, "Gun Silent Aim (Twist of Fate)", "gunAimbot")
addToggle(aimbotTab, "Silent Aim Debug (Console)", "gunAimbotDebug")
addCycle(aimbotTab, "Aimbot Mode", "gunAimbotMode", { "Auto", "Hold", "Toggle" })
addCycle(aimbotTab, "Aimbot Key", "gunAimbotKey", { "E", "Q", "R", "F", "G", "V", "C", "X" })
addStepper(aimbotTab, "Aimbot FOV", "gunAimbotFOV", 40, 400, " px", 10)
addStepper(aimbotTab, "Aimbot Smooth", "gunAimbotSmooth", 0.05, 1.0, "", 0.05)
addCycle(aimbotTab, "Aim Part", "gunAimbotPart", { "Head", "Torso" })
addToggle(aimbotTab, "Team Check", "gunAimbotTeamCheck")
addToggle(aimbotTab, "Visible Only", "gunAimbotWallCheck")
addStepper(aimbotTab, "Prediction", "gunAimbotPrediction", 0, 0.5, "s", 0.02)

addSection(aimbotTab, "Gun Mods")
addToggle(aimbotTab, "No Recoil", "noRecoil")
addToggle(aimbotTab, "Instant Charge", "instantCharge")
addToggle(aimbotTab, "Tracer", "showTracer")
addToggle(aimbotTab, "Hitmarker", "showHitmarker")

addSection(aimbotTab, "Visuals")
addToggle(aimbotTab, "FOV Circle", "showFOVCircle")
addToggle(aimbotTab, "Crosshair", "showCrosshair")
addStepper(aimbotTab, "Crosshair Size", "crosshairSize", 2, 16, " px", 1)
addStepper(aimbotTab, "Crosshair Gap", "crosshairGap", 0, 12, " px", 1)

addSection(aimbotTab, "Veil Spear")
addToggle(aimbotTab, "Spear Aimbot", "veilSpearAimbot")
addToggle(aimbotTab, "Silent Aim", "veilSpearSilent")
addCycle(aimbotTab, "Spear Key", "veilSpearKey", { "R", "E", "Q", "T", "G" })
addStepper(aimbotTab, "Spear FOV", "veilSpearFOV", 60, 400, " px", 10)
addStepper(aimbotTab, "Spear Smooth", "veilSpearSmooth", 0.05, 1.0, "", 0.05)
addStepper(aimbotTab, "Spear Predict", "veilSpearPrediction", 0, 0.5, "s", 0.02)

addSection(aimbotTab, "Cure Flask")
addToggle(aimbotTab, "Flask Aimbot", "cureFlaskAimbot")
addCycle(aimbotTab, "Flask Key", "cureFlaskKey", { "T", "E", "Q", "R", "G" })
addStepper(aimbotTab, "Flask FOV", "cureFlaskFOV", 60, 400, " px", 10)
addStepper(aimbotTab, "Flask Smooth", "cureFlaskSmooth", 0.05, 1.0, "", 0.05)
addStepper(aimbotTab, "Flask Arc", "cureFlaskArc", 0.2, 1.0, "", 0.05)

addSection(aimbotTab, "Stalker Grab")
addToggle(aimbotTab, "Grab Aimbot", "stalkerGrabAimbot")
addToggle(aimbotTab, "Auto Stalk", "stalkerAutoStalk")
addCycle(aimbotTab, "Grab Key", "stalkerGrabKey", { "F", "E", "Q", "R", "T" })
addStepper(aimbotTab, "Grab FOV", "stalkerGrabFOV", 60, 400, " px", 10)
addStepper(aimbotTab, "Grab Smooth", "stalkerGrabSmooth", 0.05, 1.0, "", 0.05)

addSection(aimbotTab, "Butcher Chain")
addToggle(aimbotTab, "Chain Aimbot", "butcherChainAimbot")
addCycle(aimbotTab, "Chain Key", "butcherChainKey", { "G", "E", "Q", "R", "F" })
addStepper(aimbotTab, "Chain FOV", "butcherChainFOV", 60, 400, " px", 10)
addStepper(aimbotTab, "Chain Smooth", "butcherChainSmooth", 0.05, 1.0, "", 0.05)
addStepper(aimbotTab, "Chain Predict", "butcherChainPrediction", 0, 0.5, "s", 0.02)

addSection(aimbotTab, "Killer Lunge Lock (Hidden)")
addToggle(aimbotTab, "Lunge Lock", "lungeLock")
addStepper(aimbotTab, "Lock Range", "lungeLockRange", 8, 40, " st", 2)

-- =====================================================================
-- CONFIG TAB: simpan, muat, auto load, auto save, reset, export, import
-- =====================================================================
do
    local HttpService = game:GetService("HttpService")
    local CFG_DIR = "EVA_Config"
    local META_FILE = CFG_DIR .. "/_meta.json"
    local hasFS = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    local canFolder = type(isfolder) == "function" and type(makefolder) == "function"
    local canList = type(listfiles) == "function"
    local canDelete = type(delfile) == "function"

    Settings.cfgAutoLoad = false
    Settings.cfgAutoSave = false

    -- salinan nilai bawaan (sebelum config apa pun dimuat)
    local defaults = {}
    for key, value in pairs(Settings) do
        local t = typeof(value)
        if t == "boolean" or t == "number" or t == "string" or t == "Color3" then
            defaults[key] = value
        end
    end

    local Cfg = { selected = "default", known = {}, status = "Siap." }
    App.Config = Cfg
    local statusLabel, nameBox

    local function setStatus(message)
        Cfg.status = message
        if statusLabel then statusLabel.Text = message end
    end
    local function cleanName(name)
        local n = tostring(name or ""):gsub("[^%w_%-]", "_")
        n = n:sub(1, 32)
        if n == "" then n = "default" end
        return n
    end
    local function isMetaKey(key) return key:sub(1, 3) == "cfg" end
    local function ensureDir()
        if canFolder and not isfolder(CFG_DIR) then pcall(makefolder, CFG_DIR) end
    end
    local function pathOf(name) return CFG_DIR .. "/" .. name .. ".json" end

    local function encodeValue(value)
        if typeof(value) == "Color3" then
            return { _t = "c3", r = math.floor(value.R * 255 + 0.5), g = math.floor(value.G * 255 + 0.5),
                b = math.floor(value.B * 255 + 0.5) }
        end
        return value
    end
    local function decodeValue(value, default)
        if typeof(default) == "Color3" then
            if type(value) == "table" and value._t == "c3" and type(value.r) == "number"
                and type(value.g) == "number" and type(value.b) == "number" then
                return Color3.fromRGB(math.clamp(value.r, 0, 255), math.clamp(value.g, 0, 255), math.clamp(value.b, 0, 255))
            end
            return nil
        end
        if type(value) == type(default) then return value end
        return nil
    end

    local function snapshot()
        local t = {}
        for key in pairs(defaults) do
            if not isMetaKey(key) then t[key] = encodeValue(Settings[key]) end
        end
        return t
    end
    local function signature()
        local keys = {}
        for key in pairs(defaults) do
            if not isMetaKey(key) then keys[#keys + 1] = key end
        end
        table.sort(keys)
        local parts = {}
        for _, key in ipairs(keys) do
            local v = Settings[key]
            if typeof(v) == "Color3" then v = v:ToHex() end
            parts[#parts + 1] = key .. "=" .. tostring(v)
        end
        return table.concat(parts, ";")
    end

    local function refreshUI()
        for _, fn in ipairs(App.uiRefreshers) do pcall(fn) end
    end

    local function applyTable(data)
        local count = 0
        for key, raw in pairs(data) do
            local default = defaults[key]
            if default ~= nil and not isMetaKey(key) then
                local value = decodeValue(raw, default)
                if value ~= nil then
                    Settings[key] = value
                    count = count + 1
                    local callback = App.settingCallbacks[key]
                    if callback then pcall(callback, value) end
                end
            end
        end
        refreshUI()
        return count
    end

    local function saveMeta()
        if not hasFS then return end
        ensureDir()
        pcall(writefile, META_FILE, HttpService:JSONEncode({
            autoLoad = Settings.cfgAutoLoad == true,
            autoSave = Settings.cfgAutoSave == true,
            selected = Cfg.selected,
        }))
    end
    local function loadMeta()
        if not hasFS then return end
        local okExists, exists = pcall(isfile, META_FILE)
        if not okExists or not exists then return end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(META_FILE)) end)
        if ok and type(data) == "table" then
            Settings.cfgAutoLoad = data.autoLoad == true
            Settings.cfgAutoSave = data.autoSave == true
            if type(data.selected) == "string" then Cfg.selected = cleanName(data.selected) end
        end
    end
    loadMeta()

    function Cfg.list()
        local names, seen = {}, {}
        if hasFS and canList then
            local okDir, dirExists = true, true
            if canFolder then okDir, dirExists = pcall(isfolder, CFG_DIR) end
            if okDir and dirExists then
                local ok, files = pcall(listfiles, CFG_DIR)
                if ok and type(files) == "table" then
                    for _, file in ipairs(files) do
                        local name = tostring(file):match("([^/\\]+)%.json$")
                        if name and name:sub(1, 1) ~= "_" and not seen[name] then
                            seen[name] = true
                            names[#names + 1] = name
                        end
                    end
                end
            end
        end
        for name in pairs(Cfg.known) do
            if not seen[name] then seen[name] = true; names[#names + 1] = name end
        end
        table.sort(names)
        return names
    end

    local function showName()
        if nameBox then nameBox.Text = Cfg.selected end
    end

    function Cfg.save(name, quiet)
        name = cleanName(name or Cfg.selected)
        if not hasFS then
            setStatus("Executor tidak mendukung file. Pakai Export ke Clipboard.")
            return false
        end
        ensureDir()
        local ok, err = pcall(writefile, pathOf(name), HttpService:JSONEncode(snapshot()))
        if ok then
            Cfg.selected = name
            Cfg.known[name] = true
            saveMeta()
            showName()
            if not quiet then setStatus("Tersimpan: " .. name) end
        else
            setStatus("Gagal menyimpan: " .. tostring(err))
        end
        return ok
    end

    function Cfg.load(name, silent)
        name = cleanName(name or Cfg.selected)
        if not hasFS then
            if not silent then setStatus("Executor tidak mendukung file.") end
            return false
        end
        local okExists, exists = pcall(isfile, pathOf(name))
        if not okExists or not exists then
            if not silent then setStatus("Config tidak ditemukan: " .. name) end
            return false
        end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(pathOf(name))) end)
        if not ok or type(data) ~= "table" then
            setStatus("File config rusak: " .. name)
            return false
        end
        local count = applyTable(data)
        Cfg.selected = name
        Cfg.known[name] = true
        saveMeta()
        showName()
        setStatus("Dimuat: " .. name .. " (" .. count .. " pengaturan)")
        return true
    end

    function Cfg.delete(name)
        name = cleanName(name or Cfg.selected)
        if not (hasFS and canDelete) then
            setStatus("Executor tidak mendukung hapus file.")
            return false
        end
        local okExists, exists = pcall(isfile, pathOf(name))
        if not okExists or not exists then
            setStatus("Config tidak ditemukan: " .. name)
            return false
        end
        local ok = pcall(delfile, pathOf(name))
        if ok then
            Cfg.known[name] = nil
            setStatus("Dihapus: " .. name)
        else
            setStatus("Gagal menghapus: " .. name)
        end
        return ok
    end

    function Cfg.reset()
        local count = applyTable(defaults)
        setStatus("Dikembalikan ke bawaan (" .. count .. " pengaturan)")
    end

    function Cfg.export()
        local json = HttpService:JSONEncode(snapshot())
        local copy = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard)
        if copy and pcall(copy, json) then
            setStatus("Config disalin ke clipboard.")
        else
            print("[EVA Config] " .. json)
            setStatus("Clipboard tidak didukung. JSON dicetak ke console.")
        end
    end

    function Cfg.import(text)
        text = tostring(text or "")
        if text:gsub("%s", "") == "" and type(getclipboard) == "function" then
            local ok, clip = pcall(getclipboard)
            if ok and type(clip) == "string" then text = clip end
        end
        if text:gsub("%s", "") == "" then
            setStatus("Tempel JSON di kolom Import dulu.")
            return false
        end
        local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
        if not ok or type(data) ~= "table" then
            setStatus("JSON tidak valid.")
            return false
        end
        setStatus("Diimpor (" .. applyTable(data) .. " pengaturan). Tekan Save untuk menyimpan.")
        return true
    end

    function Cfg.autoLoad()
        if Settings.cfgAutoLoad == true then Cfg.load(Cfg.selected, true) end
    end

    -- ----- UI -----
    addSection(configTab, "Profil Config")
    statusLabel = addInfo(configTab, hasFS and "Siap. Folder: " .. CFG_DIR
        or "Executor tidak mendukung file. Gunakan Export dan Import.")
    nameBox = addTextBox(configTab, "Nama Config", "default", Cfg.selected, function(text)
        Cfg.selected = cleanName(text)
        showName()
        saveMeta()
    end)
    addButton(configTab, "Pilih dari Daftar", "Berikutnya", function()
        local names = Cfg.list()
        if #names == 0 then
            setStatus("Belum ada config tersimpan.")
            return
        end
        local idx = table.find(names, Cfg.selected) or 0
        Cfg.selected = names[(idx % #names) + 1]
        showName()
        saveMeta()
        setStatus("Dipilih: " .. Cfg.selected .. " (" .. (((idx % #names) + 1)) .. "/" .. #names .. ")")
    end)
    addButton(configTab, "Simpan Config", "Save", function() Cfg.save(Cfg.selected) end)
    addButton(configTab, "Muat Config", "Load", function() Cfg.load(Cfg.selected) end)
    addButton(configTab, "Hapus Config", "Delete", function() Cfg.delete(Cfg.selected) end)
    addButton(configTab, "Kembali ke Bawaan", "Reset", function() Cfg.reset() end)

    addSection(configTab, "Otomatis")
    addToggle(configTab, "Auto Load saat Mulai", "cfgAutoLoad")
    addToggle(configTab, "Auto Save (tiap 10 detik)", "cfgAutoSave")
    App.settingCallbacks["cfgAutoLoad"] = function() saveMeta() end
    App.settingCallbacks["cfgAutoSave"] = function(on)
        saveMeta()
        if on then Cfg.save(Cfg.selected, true) end
    end

    addSection(configTab, "Bagikan")
    addButton(configTab, "Export ke Clipboard", "Export", function() Cfg.export() end)
    local importBox = addTextBox(configTab, "Tempel JSON", "tempel di sini", "", nil)
    addButton(configTab, "Import dari JSON", "Import", function()
        if Cfg.import(importBox.Text) then importBox.Text = "" end
    end)

    -- Auto save berkala dan saat skrip ditutup
    task.spawn(function()
        local last = signature()
        while not App.destroyed do
            task.wait(10)
            if App.destroyed then break end
            if Settings.cfgAutoSave then
                local now = signature()
                if now ~= last then
                    last = now
                    Cfg.save(Cfg.selected, true)
                end
            end
        end
    end)
    table.insert(App.cleanupCallbacks, function()
        if Settings.cfgAutoSave then pcall(Cfg.save, Cfg.selected, true) end
    end)
end

    selectTab(combatTab)

    -- Floating Minimize Icon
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
    addStroke(miniIcon, Theme.White, 1.3, 0.25)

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
        animToken = animToken + 1
        local myToken = animToken

        if state then
            local hideMain = TweenService:Create(
                mainScale,
                TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Scale = 0.05 }
            )
            hideMain:Play()
            hideMain.Completed:Connect(function()
                if App.destroyed or myToken ~= animToken then return end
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
                if App.destroyed or myToken ~= animToken then return end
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

    -- Smooth Entrance
    TweenService:Create(
        mainScale,
        TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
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
    local dragMain, dragStartMain, startPosMain = false, nil, nil
    track(top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragMain = true
            dragStartMain = input.Position
            startPosMain = main.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if dragMain and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStartMain
            main.Position = UDim2.new(
                startPosMain.X.Scale, startPosMain.X.Offset + delta.X,
                startPosMain.Y.Scale, startPosMain.Y.Offset + delta.Y
            )
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragMain = false
        end
    end))

    -- Drag & Tap Floating Icon
    local dragIcon, dragStartIcon, startPosIcon, movedIcon = false, nil, nil, false
    track(miniIcon.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragIcon = true
            movedIcon = false
            dragStartIcon = input.Position
            startPosIcon = miniIcon.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if dragIcon and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStartIcon
            if delta.Magnitude > 6 then
                movedIcon = true
            end
            if movedIcon then
                miniIcon.Position = UDim2.new(
                    startPosIcon.X.Scale, startPosIcon.X.Offset + delta.X,
                    startPosIcon.Y.Scale, startPosIcon.Y.Offset + delta.Y
                )
            end
        end
    end))
    track(miniIcon.InputEnded:Connect(function(input)
        if dragIcon and (input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch) then
            dragIcon = false
            if not movedIcon then
                setMinimized(false)
            end
        end
    end))

    -- Clean Unload Button
    track(closeBtn.MouseButton1Click:Connect(function()
        App.destroyed = true
        animToken = animToken + 1
        for _, connection in ipairs(App.connections) do
            pcall(function() connection:Disconnect() end)
        end
        for _, fn in ipairs(App.cleanupCallbacks) do
            pcall(fn)
        end
        pcall(function() gui:Destroy() end)
    end))
end

-- =====================================================================
-- 2. KILLER INFO CARD (MONOCHROME COMPACT - TOP LEFT, DRAGGABLE)
-- =====================================================================
pcall(function()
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
    addStroke(card, Theme.Border, 1.2)

    local cardScale = Instance.new("UIScale")
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize
    cardScale.Scale = (Helpers.isMobile() or (vp and (vp.Y < 560 or vp.X < 900))) and 0.66 or 0.78
    cardScale.Parent = card

    local av = Instance.new("ImageLabel")
    av.Size = UDim2.fromOffset(56, 56)
    av.Position = UDim2.new(0, 12, 0.5, -28)
    av.BackgroundColor3 = Theme.Card
    av.BorderSizePixel = 0
    av.Parent = card
    Instance.new("UICorner", av).CornerRadius = UDim.new(0, 9)
    addStroke(av, Color3.fromRGB(220, 65, 75), 1.3)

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
    pcall(function() kNameLbl.TextTruncate = Enum.TextTruncate.AtEnd end)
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
    pcall(function() pNameLbl.TextTruncate = Enum.TextTruncate.AtEnd end)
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
    pcall(function() statLbl.TextTruncate = Enum.TextTruncate.AtEnd end)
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

    local dragging, dragStart, startPos = false, nil, nil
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

    App.settingCallbacks["killerInfoCard"] = function(on)
        if on then
            cardDismissed = false
        else
            card.Visible = false
        end
    end

    task.spawn(function()
        while not App.destroyed do
            task.wait(0.8)
            if App.destroyed then break end
            pcall(function()
                local inRound = Helpers.isInActiveRound()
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
                    if Helpers.isKillerPlayer(plr, plr.Character) or plr:GetAttribute("RankedRole") == "Killer" then
                        targetPlr = plr
                        isActive = Helpers.isKillerPlayer(plr, plr.Character)
                        break
                    end
                end

                if not targetPlr then
                    local maxChance, totalChance, ties = -1, 0, 0
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr:GetAttribute("InitDone") == true and plr:GetAttribute("AllowKiller") == true then
                            local ch = tonumber(plr:GetAttribute("KillerChance")) or 0
                            totalChance = totalChance + ch
                            if ch > maxChance then
                                maxChance = ch
                                targetPlr = plr
                                ties = 1
                            elseif ch == maxChance then
                                ties = ties + 1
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
                        tagLbl.Text = (tieCount > 1) and ("NEXT KILLER (YOU • TIE x" .. tostring(tieCount) .. ")") or "NEXT KILLER (YOU)"
                    else
                        tagLbl.Text = (tieCount > 1) and ("NEXT KILLER (TIE x" .. tostring(tieCount) .. ")") or "NEXT KILLER"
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
end)

-- =====================================================================
-- 3. KILLER SKILL ALERT (PORTED FROM vd.lua MaskAlert - TOP CENTER)
-- =====================================================================
pcall(function()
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
    local alertStroke = addStroke(alertPill, Color3.fromRGB(255, 75, 95), 1.3)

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
    pcall(function() alertText.TextTruncate = Enum.TextTruncate.AtEnd end)
    alertText.Text = ""
    alertText.Parent = alertPill

    local lastAlertAt = {}
    local alertToken = 0

    local function showSkillAlert(key, msg, color)
        if App.destroyed or not Settings.killerSkillAlert or Helpers.isLocalKiller() then return end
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

        alertToken = alertToken + 1
        local myTok = alertToken
        task.delay(2.6, function()
            if not App.destroyed and myTok == alertToken then
                alertPill.Visible = false
            end
        end)
    end

    App.settingCallbacks["killerSkillAlert"] = function(on)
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
            if App.destroyed or not Settings.killerSkillAlert or Helpers.isLocalKiller() then return end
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
        if App.destroyed or not Settings.killerSkillAlert or Helpers.isLocalKiller() then return end
        if child.Name == "FlaskZone" then
            showSkillAlert("Cure_Flask", "CURE Skill: Flask Zone!", Color3.fromRGB(70, 255, 145))
        elseif child.Name == "Wave" then
            showSkillAlert("Abyss_Wave", "ABYSSWALKER Skill: Dark Wave!", Color3.fromRGB(185, 90, 255))
        end
    end))
    pcall(function()
        track(CollectionService:GetInstanceAddedSignal("049-2"):Connect(function()
            showSkillAlert("Cure_Zombie", "CURE Skill: Summon Zombie!", Color3.fromRGB(70, 255, 145))
        end))
        track(CollectionService:GetInstanceAddedSignal("BearTrap"):Connect(function()
            showSkillAlert("Butcher_Trap", "BUTCHER Skill: Bear Trap!", Color3.fromRGB(255, 130, 55))
        end))
    end)

    task.spawn(function()
        while not App.destroyed do
            task.wait(0.8)
            if App.destroyed then break end
            if Settings.killerSkillAlert and not Helpers.isLocalKiller() then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character and (Helpers.isKillerPlayer(plr, plr.Character) or plr.Character:GetAttribute("MorphedKiller") ~= nil) then
                        watchKillerChar(plr.Character)
                    end
                end
            end
        end
    end)
end)

-- =====================================================================
-- 4. COMPLETE AUTO SKILL CHECK SYSTEM (PORTED FROM vd.lua)
-- =====================================================================
pcall(function()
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
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local firedMobile = false

        if pg and Helpers.isMobile() then
            local survMob = pg:FindFirstChild("Survivor-mob")
            local controls = survMob and survMob:FindFirstChild("Controls")
            local actionBtn = controls and controls:FindFirstChild("action")
            if actionBtn and actionBtn.Visible then
                if type(getconnections) == "function" then
                    pcall(function()
                        local conns = getconnections(actionBtn.MouseButton1Down)
                        if type(conns) == "table" and #conns > 0 then
                            if type(firesignal) == "function" then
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
                elseif type(firesignal) == "function" then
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
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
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
            if App.destroyed then return end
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
                if App.destroyed or not Settings.AutoSkillCheck or Helpers.isLocalKiller() then return end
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
                    if App.destroyed or skillState.lastRemoteToken ~= token then return end
                    if not Settings.AutoSkillCheck or Helpers.isLocalKiller() then return end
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
                if App.destroyed or not Settings.AutoSkillCheck or Helpers.isLocalKiller() then return end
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
                    if App.destroyed or skillState.lastRemoteToken ~= token then return end
                    if not Settings.AutoSkillCheck or Helpers.isLocalKiller() then return end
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

    App.updateSkillCheck = function()
        if App.destroyed or (not Settings.AutoSkillCheck and not Settings.AutoBearTrapEscape) or Helpers.isLocalKiller() then
            return
        end
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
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
                local holdingLMB = (not Helpers.isMobile()) and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)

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
                    if mobAction and mobAction.Visible and type(firesignal) == "function" then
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
end)

-- =====================================================================
-- 5. AUTO PARRY & MONOCHROME RANGE CIRCLE
-- =====================================================================
pcall(function()
    local circlePart = nil
    local previousCircle = workspace:FindFirstChild("VD_ParryRangeCircle")
    if previousCircle then pcall(function() previousCircle:Destroy() end) end

    local function removeCircle()
        if circlePart then
            pcall(function() circlePart:Destroy() end)
            circlePart = nil
        end
    end
    table.insert(App.cleanupCallbacks, removeCircle)

    -- Ring renderer: flat part + SurfaceGui outline, snapped to the ground via raycast
    local CIRCLE_LIFT = 0.12          -- studs above the ground so it never clips into it
    local CIRCLE_THICKNESS = 0.05
    local CIRCLE_RAY_UP = 4
    local CIRCLE_RAY_DOWN = 40
    local circleSmoothPos = nil
    local circleSmoothUp = Vector3.new(0, 1, 0)
    local circleIgnore = {}
    local circleIgnoreAt = 0
    local circleRayParams = RaycastParams.new()
    circleRayParams.FilterType = Enum.RaycastFilterType.Exclude
    circleRayParams.IgnoreWater = true

    local function refreshCircleIgnore()
        local now = os.clock()
        if now - circleIgnoreAt < 0.5 then return end
        circleIgnoreAt = now
        table.clear(circleIgnore)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then table.insert(circleIgnore, plr.Character) end
        end
        if workspace.CurrentCamera then table.insert(circleIgnore, workspace.CurrentCamera) end
        if circlePart then table.insert(circleIgnore, circlePart) end
        circleRayParams.FilterDescendantsInstances = circleIgnore
    end

    local circleOuter, circleInner = nil, nil

    -- Ring made of short rotating dashes (drawn on a 512x512 SurfaceGui canvas)
    local function makeDashRing(parent, name, count, radius, dashLen, thickness, transparency)
        local holder = Instance.new("Frame")
        holder.Name = name
        holder.AnchorPoint = Vector2.new(0.5, 0.5)
        holder.Position = UDim2.fromScale(0.5, 0.5)
        holder.Size = UDim2.fromOffset(512, 512)
        holder.BackgroundTransparency = 1
        holder.BorderSizePixel = 0
        holder.Parent = parent
        for i = 0, count - 1 do
            local a = (i / count) * math.pi * 2
            local dash = Instance.new("Frame")
            dash.AnchorPoint = Vector2.new(0.5, 0.5)
            dash.Position = UDim2.fromOffset(256 + math.cos(a) * radius, 256 + math.sin(a) * radius)
            dash.Size = UDim2.fromOffset(dashLen, thickness)
            dash.Rotation = math.deg(a) + 90
            dash.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
            dash.BackgroundTransparency = transparency
            dash.BorderSizePixel = 0
            dash.Parent = holder
            Instance.new("UICorner", dash).CornerRadius = UDim.new(1, 0)
        end
        return holder
    end

    local function buildCirclePart()
        local part = Instance.new("Part")
        part.Name = "VD_ParryRangeCircle"
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.CastShadow = false
        part.Massless = true
        part.Material = Enum.Material.SmoothPlastic
        part.Transparency = 1
        part.Size = Vector3.new(Settings.ParryRange * 2, CIRCLE_THICKNESS, Settings.ParryRange * 2)

        local sg = Instance.new("SurfaceGui")
        sg.Name = "RingGui"
        sg.Face = Enum.NormalId.Top
        sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
        sg.CanvasSize = Vector2.new(512, 512)
        sg.AlwaysOnTop = false
        sg.LightInfluence = 0
        sg.Brightness = 1.3
        sg.ResetOnSpawn = false
        sg.Parent = part

        -- faint guide line so the exact range edge stays readable
        local guide = Instance.new("Frame")
        guide.Name = "Guide"
        guide.AnchorPoint = Vector2.new(0.5, 0.5)
        guide.Position = UDim2.fromScale(0.5, 0.5)
        guide.Size = UDim2.fromOffset(484, 484)
        guide.BackgroundTransparency = 1
        guide.BorderSizePixel = 0
        guide.Parent = sg
        Instance.new("UICorner", guide).CornerRadius = UDim.new(0.5, 0)
        local gs = Instance.new("UIStroke")
        gs.Color = Color3.fromRGB(245, 245, 250)
        gs.Thickness = 1.5
        gs.Transparency = 0.82
        gs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        gs.Parent = guide

        -- outer: 24 long dashes (rotates clockwise)
        circleOuter = makeDashRing(sg, "Outer", 24, 242, 40, 7, 0.1)
        -- inner: 36 short ticks (rotates the other way, softer)
        circleInner = makeDashRing(sg, "Inner", 36, 214, 12, 4, 0.55)

        part.Parent = workspace
        return part
    end

    local function updateCircle()
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not Settings.DrawCircle or not root then
            removeCircle()
            circleSmoothPos = nil
            return
        end
        if not circlePart or not circlePart.Parent then
            circlePart = buildCirclePart()
            circleIgnoreAt = 0
            circleSmoothPos = nil
        end
        refreshCircleIgnore()

        -- slow spin: outer clockwise, inner counter-clockwise
        if circleOuter and circleOuter.Parent then
            local t = os.clock()
            circleOuter.Rotation = (t * 28) % 360
            if circleInner then circleInner.Rotation = -((t * 18) % 360) end
        end

        local diameter = Settings.ParryRange * 2
        circlePart.Size = Vector3.new(diameter, CIRCLE_THICKNESS, diameter)

        -- Find the ground under the character
        local rootPos = root.Position
        local origin = rootPos + Vector3.new(0, CIRCLE_RAY_UP, 0)
        local hit = workspace:Raycast(origin, Vector3.new(0, -(CIRCLE_RAY_UP + CIRCLE_RAY_DOWN), 0), circleRayParams)

        local targetPos, targetUp
        if hit then
            targetUp = hit.Normal
            targetPos = Vector3.new(rootPos.X, hit.Position.Y, rootPos.Z)
                + targetUp * (CIRCLE_LIFT + CIRCLE_THICKNESS * 0.5)
            -- keep the ring level with the real ground on slopes
            if math.abs(targetUp.Y) > 0.001 then
                local flatY = hit.Position.Y
                    - ((targetPos.X - hit.Position.X) * targetUp.X + (targetPos.Z - hit.Position.Z) * targetUp.Z) / targetUp.Y
                targetPos = Vector3.new(targetPos.X, flatY + (CIRCLE_LIFT + CIRCLE_THICKNESS * 0.5) * targetUp.Y, targetPos.Z)
            end
        else
            -- no ground found (jumping / void): fall back to character feet
            local hum = character:FindFirstChildOfClass("Humanoid")
            local feet = (hum and hum.HipHeight or 2) + root.Size.Y * 0.5
            targetUp = Vector3.new(0, 1, 0)
            targetPos = rootPos - Vector3.new(0, feet - CIRCLE_LIFT, 0)
        end

        -- Smooth so the ring doesn't jitter on bumpy ground
        if not circleSmoothPos then
            circleSmoothPos = targetPos
            circleSmoothUp = targetUp
        else
            circleSmoothPos = Vector3.new(
                targetPos.X,
                circleSmoothPos.Y + (targetPos.Y - circleSmoothPos.Y) * 0.4,
                targetPos.Z
            )
            circleSmoothUp = circleSmoothUp:Lerp(targetUp, 0.3)
            if circleSmoothUp.Magnitude < 0.001 then circleSmoothUp = targetUp end
        end

        local up = circleSmoothUp.Unit
        local ref = math.abs(up.Z) < 0.99 and Vector3.new(0, 0, 1) or Vector3.new(1, 0, 0)
        local right = ref:Cross(up).Unit
        circlePart.CFrame = CFrame.fromMatrix(circleSmoothPos, right, up)
    end

    local function getParryMode()
        if Settings.ParryMode ~= "Auto" then return Settings.ParryMode end
        return Helpers.isMobile() and "Mobile" or "PC"
    end

    -- =================================================================
    -- AUTO PARRY (port dari vd.lua)
    -- Alur: deteksi serangan lewat ID animasi, cek jarak dinamis (ping + kecepatan),
    -- lalu panggil Parry() pada instance ParryClient milik pemain.
    -- Cadangan: tombol parry mobile, lalu remote "parry".
    -- =================================================================
    local PGENV = (type(getgenv) == "function" and getgenv()) or _G

    local ATTACK_IDS = {
        ["74968262036854"] = true, ["82666958311998"] = true, ["106987488279654"] = true, ["83333467665074"] = true,
        ["81642897917718"] = true, ["113691709436161"] = true, ["109162624866997"] = true, ["101636125032002"] = true,
        ["77081789642514"] = true, ["121216847022485"] = true, ["75618342544502"] = true, ["79310600168078"] = true,
        ["81963230963908"] = true, ["80411309607666"] = true, ["133963973694098"] = true, ["95934119190708"] = true,
        ["111920872708571"] = true, ["138720291317243"] = true, ["130593238885843"] = true, ["106871536134254"] = true,
    }
    local LUNGE_IDS = {
        ["127417297154354"] = true, ["93902163029544"] = true, ["84926129581106"] = true, ["113255068724446"] = true,
        ["117042998468241"] = true, ["129918027564423"] = true, ["135002183282873"] = true, ["105374834496520"] = true,
        ["115244153053858"] = true, ["129626174716003"] = true, ["125430111937587"] = true,
    }
    local NON_ATTACK_IDS = {
        ["100014992013740"] = true, ["75613723058031"] = true,
        ["86213737463907"] = true, ["100395868673407"] = true, ["98163597193511"] = true,
    }
    local learnedAttack = {}
    local learnedMoves = {}
    local SKIP_WORDS = {
        "lungehold", "charge", "windup", "hold", "aim", "spear", "javelin", "lance", "pierce",
        "reverie", "throw", "toss", "bottle", "vial", "potion", "poison", "toxic", "gas", "flask",
        "acid", "inject", "summon", "syringe", "plague", "zombie", "revive", "trap", "place",
        "reload", "equip", "draw", "sheath", "drink", "cast", "channel", "prep", "ready",
        "ability", "skill", "stun", "vault", "break", "kick", "pick", "carry", "drop", "hook",
        "wipe", "clean", "cooldown", "recover", "miss", "fatigue", "emote", "idle", "walk", "run",
        "roar", "scream", "laugh", "blink", "teleport", "uncloak", "cloak", "stalk", "pursuit",
        "pallet", "generator", "window", "locker", "closet", "search", "frenzy", "start", "into",
    }

    -- Pelajari ID animasi serangan dan gerakan non-serangan dari modul game
    task.spawn(function()
        pcall(function()
            local mods = ReplicatedStorage:WaitForChild("Modules", 15)
            local killers = mods and mods:FindFirstChild("Killers")
            if not killers then return end
            local moves = killers:FindFirstChild("Moves")
            if moves and moves:IsA("ModuleScript") then
                local ok, data = pcall(require, moves)
                if ok and type(data) == "table" then
                    for _, group in pairs(data) do
                        if type(group) == "table" then
                            for _, v in pairs(group) do
                                local id = tostring(v):match("%d+")
                                if id then learnedMoves[id] = true end
                            end
                        end
                    end
                end
            end
            local swing = killers:FindFirstChild("SwingVisuals")
            if swing and swing:IsA("ModuleScript") then
                local m = require(swing)
                if type(m) == "table" and type(m.attach) == "function" then
                    m._evaOrigAttach = m._evaOrigAttach or m.attach
                    local orig = m._evaOrigAttach
                    m.attach = function(self, cfg, ...)
                        if type(cfg) == "table" and type(cfg.animations) == "table" then
                            for key in pairs(cfg.animations) do
                                local id = tostring(key):match("%d+")
                                if id and not learnedMoves[id] then learnedAttack[id] = true end
                            end
                        end
                        return orig(self, cfg, ...)
                    end
                end
            end
        end)
    end)

    -- Klasifikasi satu animasi: (serangan, lunge)
    local function classifyTrack(trackObj)
        if not trackObj or not trackObj.IsPlaying then return false, false end
        local length = trackObj.Length or 0
        local pos = trackObj.TimePosition or 0
        local anim = trackObj.Animation
        local id = anim and anim.AnimationId and anim.AnimationId:match("%d+") or nil
        if id and NON_ATTACK_IDS[id] then return false, false end
        if id and LUNGE_IDS[id] then
            return pos <= 0.72, pos <= 0.72
        end
        if trackObj.Looped then return false, false end
        if pos > 0.42 or (length > 0.35 and pos > length * 0.62) then return false, false end
        if id then
            if learnedMoves[id] then return false, false end
            if ATTACK_IDS[id] or learnedAttack[id] then return true, false end
        end
        local name = ((trackObj.Name or "") .. " " .. (anim and anim.Name or "")):lower()
        if name:find("lungehold", 1, true) then return true, true end
        for _, word in ipairs(SKIP_WORDS) do
            if name:find(word, 1, true) then return false, false end
        end
        if name:find("attack") or name:find("swing") or name:find("slash") or name:find("strike")
            or name:find("stab") or name:find("melee") or name:find("greatsword") or name:find("cleave")
            or name:find("punch") or name:find("fist") or name:find("tony") or name:find("cobra")
            or name:find("alex") or name:find("jab") or name:find("uppercut") then
            return true, false
        end
        return false, false
    end

    -- Ping (detik), di-cache 0.5 detik
    local pingValue, pingAt = 0.08, 0
    local function getPing()
        local now = tick()
        if now - pingAt < 0.5 then return pingValue end
        pingAt = now
        local value
        pcall(function()
            local item = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]
            local v = item:GetValue()
            if type(v) == "number" and v > 0 and v < 1000 then value = v / 1000 end
        end)
        pcall(function()
            if type(LocalPlayer.GetNetworkPing) == "function" then
                local v = LocalPlayer:GetNetworkPing()
                if type(v) == "number" and v > 0 and v < 0.6 then
                    local doubled = v * 2
                    if not value or doubled > value then value = doubled end
                end
            end
        end)
        if value then pingValue = math.clamp(value, 0.02, 0.6) end
        return pingValue
    end

    -- Instance ParryClient milik pemain (tabel dengan parryEvent)
    local parryObj = nil
    local parryHooked = false
    local function validParryObj(obj, char)
        return type(obj) == "table" and rawget(obj, "parryEvent") ~= nil
            and obj.tool ~= nil and obj.tool.Parent ~= nil
            and (not char or obj.character == char)
    end
    PGENV.EVA_ParrySeen = function(obj)
        if type(obj) == "table" and rawget(obj, "parryEvent") then parryObj = obj end
    end

    local function ensureParryHook()
        if parryHooked then return true end
        pcall(function()
            local mods = ReplicatedStorage:FindFirstChild("Modules")
            local items = mods and mods:FindFirstChild("Items")
            local dagger = items and items:FindFirstChild("ParryingDagger")
            local client = dagger and dagger:FindFirstChild("ParryClient")
            if not client then return end
            local mod = require(client)
            if type(mod) ~= "table" then return end
            local function seen(obj)
                local cb = PGENV.EVA_ParrySeen
                if cb then pcall(cb, obj) end
            end
            if type(mod.new) == "function" then
                mod._evaOrigNew = mod._evaOrigNew or mod.new
                local orig = mod._evaOrigNew
                mod.new = function(...)
                    local obj = orig(...)
                    seen(obj)
                    return obj
                end
            end
            if type(mod.CanUse) == "function" then
                mod._evaOrigCanUse = mod._evaOrigCanUse or mod.CanUse
                local orig = mod._evaOrigCanUse
                mod.CanUse = function(self, ...)
                    seen(self)
                    return orig(self, ...)
                end
            end
            if type(mod.Parry) == "function" then
                mod._evaOrigParry = mod._evaOrigParry or mod.Parry
                local orig = mod._evaOrigParry
                mod.Parry = function(self, ...)
                    seen(self)
                    local c = LocalPlayer.Character
                    task.delay(1.6, function()
                        pcall(function()
                            if type(self) == "table" and self.isParryResolving then
                                self.isParryResolving = false
                                if type(self._refreshVisual) == "function" then self:_refreshVisual() end
                            end
                        end)
                    end)
                    local r1, r2 = pcall(orig, self, ...)
                    pcall(function()
                        local cleanup = PGENV.EVA_ParryCleanup
                        if cleanup and c == LocalPlayer.Character then cleanup(c, false) end
                    end)
                    if not r1 then error(r2, 0) end
                    return r2
                end
            end
            parryHooked = true
        end)
        return parryHooked
    end

    local lastParryObjScan = 0
    local function getParryObj()
        local char = LocalPlayer.Character
        if parryObj and not validParryObj(parryObj, char) then parryObj = nil end
        if parryObj then return parryObj end
        local now = tick()
        if now - lastParryObjScan < 0.5 then return nil end
        lastParryObjScan = now
        if type(getconnections) == "function" and debug and type(debug.getupvalues) == "function" then
            pcall(function()
                local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                local items = remotes and remotes:FindFirstChild("Items")
                local dagger = items and items:FindFirstChild("Parrying Dagger")
                local result = dagger and dagger:FindFirstChild("parryResult")
                if not (result and result:IsA("RemoteEvent")) then return end
                for _, conn in ipairs(getconnections(result.OnClientEvent)) do
                    local fn = conn.Function
                    if fn and (type(iscclosure) ~= "function" or not iscclosure(fn)) then
                        local ok, ups = pcall(debug.getupvalues, fn)
                        if ok and type(ups) == "table" then
                            for _, up in pairs(ups) do
                                if type(up) == "table" and rawget(up, "parryEvent") ~= nil
                                    and rawget(up, "player") == LocalPlayer and validParryObj(up, char) then
                                    parryObj = up
                                    return
                                end
                            end
                        end
                    end
                end
            end)
        end
        return parryObj
    end

    task.spawn(function()
        local tries = 0
        while not App.destroyed and not ensureParryHook() do
            tries = tries + 1
            task.wait(tries < 15 and 1 or 5)
        end
        print("[EVA AutoParry] hook ParryClient: " .. (parryHooked and "aktif" or "tidak ditemukan (pakai cadangan)"))
    end)

    -- Status cooldown dari server (parryResult)
    local parryCooldownUntil = 0
    local parryBroken = false
    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local items = remotes and remotes:FindFirstChild("Items")
        local dagger = items and items:FindFirstChild("Parrying Dagger")
        local result = dagger and dagger:FindFirstChild("parryResult")
        if result and result:IsA("RemoteEvent") then
            track(result.OnClientEvent:Connect(function(_, cd, broken, reset, owner)
                if owner ~= LocalPlayer.Character then return end
                if reset == true then parryCooldownUntil = 0; parryBroken = false; return end
                if broken == true then parryBroken = true; return end
                local n = tonumber(cd)
                if n and n > 0 then parryCooldownUntil = tick() + n end
            end))
        end
    end)

    local function getParryTool(character)
        if character then
            local tool = character:FindFirstChild("Parrying Dagger")
            if tool then return tool, true end
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("Tool") then
                    local n = child.Name:lower()
                    if n:find("parry", 1, true) or n:find("dagger", 1, true) then return child, true end
                end
            end
        end
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if backpack then
            local tool = backpack:FindFirstChild("Parrying Dagger")
            if tool then return tool, false end
            for _, child in ipairs(backpack:GetChildren()) do
                if child:IsA("Tool") then
                    local n = child.Name:lower()
                    if n:find("parry", 1, true) or n:find("dagger", 1, true) then return child, false end
                end
            end
        end
        return nil, false
    end

    local lastParryAt = 0
    local parryLockToken = 0

    -- Siap parry? (port T() dari vd.lua)
    local function parryReady()
        local char = LocalPlayer.Character
        if not char then return false, "tidak ada karakter" end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 1 then return false, "humanoid mati atau darah 1" end
        if char:GetAttribute("Knocked") == true or char:GetAttribute("IsCarried") == true
            or char:GetAttribute("IsHooked") == true or char:GetAttribute("Trapped") == true
            or char:GetAttribute("Dying") == true then return false, "status knocked, carried, hooked, trapped atau dying" end
        local interact = char:FindFirstChild("CheckInterractable")
        if interact and (interact:GetAttribute("isVaulting") or interact:GetAttribute("isSliding")
            or interact:GetAttribute("isDroppingPallet") or interact:GetAttribute("isRepairing")
            or interact:GetAttribute("isHealing") or interact:GetAttribute("isUnhooking")
            or interact:GetAttribute("isExiting")) then return false, "sedang aksi (vault, repair, heal dll)" end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root and CollectionService:HasTag(root, "doing action") then return false, "tag doing action" end
        if tick() - lastParryAt < 0.45 then return false, "jeda setelah parry terakhir" end
        local tool = getParryTool(char)
        if not tool and LocalPlayer:GetAttribute("EquippedItem") ~= "Parrying Dagger" then
            return false, "Parrying Dagger tidak ditemukan di karakter atau backpack"
        end
        if char:GetAttribute("ParryCooldown") == true or char:GetAttribute("Parrying") == true
            or char:GetAttribute("Parry") == true then return false, "atribut ParryCooldown atau Parrying aktif" end
        local obj = getParryObj()
        if obj then
            if obj.isSilenced then return false, "instance parry: isSilenced" end
            if obj.isParryOnCooldown then return false, "instance parry: cooldown" end
            if obj.isParryResolving then return false, "instance parry: sedang resolving" end
        else
            if parryBroken then return false, "parry rusak (broken)" end
            if tick() < parryCooldownUntil then return false, "cooldown dari server" end
        end
        return true, "siap"
    end

    -- Laporan debug ke console (aktifkan lewat toggle Parry Debug)
    local parryDistance, parryRange
    local lastParryReport = 0
    local function parryDebugReport(ready, reason, mobile, root)
        local now = tick()
        if now - lastParryReport < 1.5 then return end
        lastParryReport = now
        local obj = parryObj
        print(string.format("[EVA AutoParry] siap=%s (%s) | instance parry=%s | hook=%s | mode=%s | ping=%.0fms",
            tostring(ready), tostring(reason), tostring(obj ~= nil), tostring(parryHooked),
            mobile and "Mobile" or "PC", getPing() * 1000))
        local found = 0
        for _, player in ipairs(Players:GetPlayers()) do
            local enemy = player ~= LocalPlayer and player.Character
            if enemy and Helpers.isKillerPlayer(player, enemy) then
                found = found + 1
                local enemyRoot = enemy:FindFirstChild("HumanoidRootPart") or enemy.PrimaryPart
                local enemyHum = enemy:FindFirstChildOfClass("Humanoid")
                if enemyRoot and root then
                    local dist = parryDistance(enemyRoot, root)
                    local _, equipped = getParryTool(LocalPlayer.Character)
                    local range = parryRange(enemy, enemyRoot, root, equipped, mobile)
                    print(string.format("[EVA AutoParry] killer %s jarak=%s jangkauan=%.1f batas=%s",
                        player.Name, dist and string.format("%.1f", dist) or "beda tinggi", range, tostring(Settings.ParryRange)))
                    if dist and dist <= 30 then
                        local animator = enemyHum and enemyHum:FindFirstChildOfClass("Animator")
                        local n = 0
                        if animator then
                            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                n = n + 1
                                if n > 8 then break end
                                local anim = tr.Animation
                                local id = anim and tostring(anim.AnimationId):match("%d+") or "?"
                                local atk, lunge = classifyTrack(tr)
                                print(string.format("[EVA AutoParry]   anim id=%s nama=%s/%s t=%.2f loop=%s -> serangan=%s lunge=%s",
                                    id, tostring(tr.Name), tostring(anim and anim.Name), tr.TimePosition or 0,
                                    tostring(tr.Looped), tostring(atk), tostring(lunge)))
                            end
                        end
                        print("[EVA AutoParry]   atribut IsAttacking=" .. tostring(enemy:GetAttribute("IsAttacking"))
                            .. " Attacking=" .. tostring(enemy:GetAttribute("Attacking"))
                            .. " ActionState=" .. tostring(enemy:GetAttribute("ActionState")))
                    end
                end
            end
        end
        if found == 0 then print("[EVA AutoParry] tidak ada killer terdeteksi oleh Helpers.isKillerPlayer") end
    end

    -- Kunci arah menghadap killer selama parry berjalan (port h() dari vd.lua)
    local SurvivorFacing = nil
    pcall(function()
        local mods = ReplicatedStorage:FindFirstChild("Modules")
        local surv = mods and mods:FindFirstChild("Survivors")
        local facing = surv and surv:FindFirstChild("SurvivorFacing")
        if facing then SurvivorFacing = require(facing) end
    end)

    -- Bersihkan sisa state parry (port G() dari vd.lua) supaya animasi jalan tidak macet
    local function parryCleanup(char, obj, full)
        if not char or not char.Parent then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        pcall(function()
            if full and obj then
                if obj.parryTrack then pcall(function() obj.parryTrack:Stop(0.1) end) end
                if obj.slow and obj.slow.Fire then pcall(function() obj.slow:Fire(1, 0) end) end
            end
            if root and CollectionService:HasTag(root, "doing action") then
                CollectionService:RemoveTag(root, "doing action")
            end
            if char:GetAttribute("overridelookscript") == true then
                char:SetAttribute("overridelookscript", false)
            end
            local down = char:GetAttribute("Knocked") == true or char:GetAttribute("IsCarried") == true
                or char:GetAttribute("IsHooked") == true
            local interact = char:FindFirstChild("CheckInterractable")
            local busy = interact and (interact:GetAttribute("isVaulting") == true or interact:GetAttribute("isSliding") == true)
            if hum and hum.Parent and not down and not busy then hum.AutoRotate = true end
        end)
    end
    PGENV.EVA_ParryCleanup = function(char, full) parryCleanup(char, parryObj, full) end

    local function lockFacing(char, root, hum, targetRoot, obj, duration)
        parryLockToken = parryLockToken + 1
        local token = parryLockToken
        local startedAt = tick()
        local lands = char:GetAttribute("ParryLands") or 0
        local startHealth = hum and hum.Health or 100
        if hum then hum.AutoRotate = false end
        local conn
        local function release(skipAutoRotate, full)
            if conn then conn:Disconnect(); conn = nil end
            if not skipAutoRotate then
                parryCleanup(char, obj, full == true)
                -- cek ulang sebentar lagi: pastikan tidak ada state macet
                task.delay(0.35, function()
                    if token == parryLockToken then
                        local o = obj
                        if o and o.isParryResolving and not (o.parryTrack and o.parryTrack.IsPlaying) then
                            o.isParryResolving = false
                        end
                        parryCleanup(char, o, false)
                    end
                end)
            end
        end
        conn = RunService.Heartbeat:Connect(function()
            if token ~= parryLockToken or not root.Parent or not targetRoot.Parent then release(token ~= parryLockToken, false) return end
            local elapsed = tick() - startedAt
            local landed = (char:GetAttribute("ParryLands") or 0) > lands
            local damaged = hum and hum.Parent and hum.Health < startHealth - 0.5
            local down = char:GetAttribute("Knocked") == true or char:GetAttribute("IsCarried") == true
                or char:GetAttribute("IsHooked") == true
            local active = elapsed < 0.28
                or (obj and (obj.isParryResolving == true or (obj.parryTrack and obj.parryTrack.IsPlaying)))
                or char:GetAttribute("Parrying") == true
            if elapsed < duration and active and not landed and not damaged and not down then
                local d = targetRoot.Position - root.Position
                local flat = Vector3.new(d.X, 0, d.Z)
                if flat.Magnitude > 0.1 then
                    if SurvivorFacing and SurvivorFacing.request then
                        pcall(SurvivorFacing.request, root, flat.Unit)
                    end
                    root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
                end
            else
                release(false, landed or damaged or down)
            end
        end)
    end

    -- Eksekusi parry (port K()/G() dari vd.lua)
    local function doParry(targetRoot)
        local now = tick()
        if now - lastParryAt < 0.45 then return end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not root or not hum then return end
        lastParryAt = now

        local tool, equipped = getParryTool(char)
        if tool and not equipped and tool:IsA("Tool") then
            pcall(function() hum:EquipTool(tool) end)
        end

        -- hadapkan ke killer
        local dir
        if targetRoot and targetRoot.Parent then
            local d = targetRoot.Position - root.Position
            local flat = Vector3.new(d.X, 0, d.Z)
            if flat.Magnitude > 0.1 then
                dir = flat.Unit
                if SurvivorFacing and SurvivorFacing.request then pcall(SurvivorFacing.request, root, dir) end
                pcall(function() root.CFrame = CFrame.lookAt(root.Position, root.Position + dir) end)
            end
        end

        local mobile = (getParryMode() == "Mobile")
        local function fire()
            local obj = getParryObj()
            if obj and type(obj.Parry) == "function" then
                if obj.isSilenced or obj.isParryOnCooldown or obj.isParryResolving then
                    lastParryAt = 0
                    return true
                end
                local ok, usable = true, true
                if type(obj.CanUse) == "function" then
                    ok, usable = pcall(obj.CanUse, obj)
                    usable = ok and usable == true
                end
                if usable then
                    if dir and targetRoot then
                        lockFacing(char, root, hum, targetRoot, obj,
                            math.clamp(tonumber(obj.lockDuration) or 0.72, 0.45, 0.85))
                    end
                    task.spawn(pcall, obj.Parry, obj)
                    return true
                end
                return true -- instance ada tapi belum bisa dipakai, jangan spam remote
            end

            if mobile and type(getconnections) == "function" then
                local pressed = false
                pcall(function()
                    local gui = LocalPlayer:FindFirstChild("PlayerGui")
                    local mob = gui and gui:FindFirstChild("Survivor-mob")
                    local controls = mob and mob:FindFirstChild("Controls")
                    local button = controls and controls:FindFirstChild("Gui-mob")
                    if button and button:IsA("GuiButton") then
                        local x = button.AbsolutePosition.X + button.AbsoluteSize.X * 0.5
                        local y = button.AbsolutePosition.Y + button.AbsoluteSize.Y * 0.5
                        for _, conn in ipairs(getconnections(button.MouseButton1Down)) do
                            pcall(function() conn:Fire(x, y); pressed = true end)
                        end
                    end
                end)
                if pressed then
                    if dir and targetRoot then lockFacing(char, root, hum, targetRoot, nil, 0.72) end
                    return true
                end
            end

            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local items = remotes and remotes:FindFirstChild("Items")
            local daggerFolder = items and items:FindFirstChild("Parrying Dagger")
            local remote = daggerFolder and daggerFolder:FindFirstChild("parry")
            if remote and remote:IsA("RemoteEvent") and (not tool or tool:IsDescendantOf(char)) then
                if dir and targetRoot then lockFacing(char, root, hum, targetRoot, nil, 0.72) end
                return pcall(function() remote:FireServer(char) end)
            end
            return false
        end

        if tool and tool:IsA("Tool") and not equipped then
            -- tunggu dagger ter-equip sebentar (0.06 PC / 0.1 mobile)
            task.spawn(function()
                local started = tick()
                local wait = mobile and 0.1 or 0.06
                while tick() - started < wait do
                    if not char.Parent then return end
                    if tool:IsDescendantOf(char) then
                        local obj = getParryObj()
                        if not obj or type(obj.CanUse) ~= "function" then task.wait() break end
                        if obj.isSilenced or obj.isParryOnCooldown or obj.isParryResolving then break end
                        local ok, usable = pcall(obj.CanUse, obj)
                        if ok and usable == true then break end
                    end
                    task.wait()
                end
                if char.Parent then fire() end
            end)
        else
            fire()
        end
    end

    -- Jarak horizontal (port dF), nil kalau beda tinggi > 8
    parryDistance = function(a, b)
        local d = a.Position - b.Position
        if math.abs(d.Y) > 8 then return nil end
        local flat = Vector3.new(d.X, 0, d.Z).Magnitude
        return math.min(d.Magnitude, flat + 0.5)
    end

    -- Jangkauan dinamis (port hF dari vd.lua, bagian umum)
    parryRange = function(killerChar, killerRoot, myRoot, equipped, mobile)
        local pc = not mobile
        local ping = getPing()
        local over = math.max(0, ping - 0.11)
        local extra = math.clamp(over * (pc and 9 or 8), 0, pc and 1.4 or 1.2)
        local pingTerm = math.clamp((ping - 0.04) * (pc and 4.5 or 5.2), 0, pc and 1.5 or 1.7) + extra
        local kVel = killerRoot.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
        local fast = killerChar:GetAttribute("Frenzy") == true or killerChar:GetAttribute("Pursuit") == true
            or killerChar:GetAttribute("ChainsawRushActive") == true
            or (tonumber(killerChar:GetAttribute("Speed")) or 0) >= 21.5 or kVel.Magnitude >= 21.5
        local lead = 0
        local toMe = myRoot.Position - killerRoot.Position
        if toMe.Magnitude > 0.1 then
            local myVel = myRoot.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
            local closing = math.max(0, (kVel - myVel):Dot(toMe.Unit))
            local capExtra = math.clamp(over * 8, 0, pc and 1.2 or 1)
            local cap = (pc and (fast and 2.1 or 1.7) or (fast and 2.5 or 2.1)) + capExtra
            local k = (ping * (pc and 0.75 or 0.88) + (pc and 0.018 or 0.028)) + math.clamp(over * 0.35, 0, 0.055)
            lead = math.clamp(closing * k, 0, cap)
        end
        local base = pc and (fast and 7.9 or 7.3) or (fast and 8.3 or 7.6)
        local speedPreset = mobile and 60 or 55
        local rangeOffset = ((speedPreset - 50) / 50) * 1.15
        local platformBonus = mobile and 0.35 or 0
        local noToolBonus = (not equipped) and (mobile and 0.45 or 0.25) or 0
        local maxRange = (pc and (fast and 10.4 or 9.6) or (fast and 11 or 10.2))
            + math.clamp(over * 9, 0, pc and 1.4 or 1.2)
        return math.clamp(base + platformBonus + rangeOffset + pingTerm + lead + noToolBonus, 5.8, maxRange)
    end

    -- Apakah killer sedang menyerang? (port EF dari vd.lua)
    local function killerAttacking(killerChar, animator, dist)
        if killerChar:GetAttribute("IsStunned") == true or killerChar:GetAttribute("IsCarrying") == true
            or killerChar:GetAttribute("IsCarried") == true then return false end
        local interact = killerChar:FindFirstChild("CheckInterractable")
        if interact and (interact:GetAttribute("isVaulting") == true
            or interact:GetAttribute("isBreakingPallet") == true
            or interact:GetAttribute("isBreakingGen") == true) then return false end
        if killerChar:GetAttribute("IsAttacking") == true or killerChar:GetAttribute("Attacking") == true
            or killerChar:GetAttribute("ChainsawRushActive") == true then return true end
        local state = killerChar:GetAttribute("ActionState")
        if type(state) == "string" and #state > 0 then
            local s = state:lower()
            if (s:find("attack") or s:find("swing") or s:find("slash") or s:find("stab"))
                and not (s:find("throw") or s:find("bottle") or s:find("poison") or s:find("reload")
                    or s:find("hold") or s:find("charge") or s:find("frenzy") or s:find("uncloak")
                    or s:find("stalk") or s:find("pursuit")) then
                return true
            end
        end
        if animator then
            local ping = getPing()
            local over = math.max(0, ping - 0.08)
            local shift = math.clamp(over * 0.7, 0, 0.11)
            local lag = math.clamp((ping - 0.03) * 0.95 + shift, 0, 0.3)
            for _, trackObj in ipairs(animator:GetPlayingAnimationTracks()) do
                local isAttack, isLunge = classifyTrack(trackObj)
                if isAttack then
                    if isLunge then
                        local need
                        if dist <= 6.5 then
                            need = math.max(over > 0 and 0.04 or 0.05, 0.12 - lag)
                        else
                            need = math.max(over > 0 and 0.06 or 0.09, 0.26 - lag)
                        end
                        if (trackObj.TimePosition or 0) >= need then return true end
                    else
                        return true
                    end
                end
            end
        end
        return false
    end

    local lastParryScan = 0
    local function tryParry()
        if not Settings.AutoParry or Helpers.isLocalKiller() then return end
        local mobile = (getParryMode() == "Mobile")
        local now = tick()
        if now - lastParryScan < (mobile and 0.05 or 0.025) then return end
        lastParryScan = now

        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local ready, reason = parryReady()
        if Settings.ParryDebug then pcall(parryDebugReport, ready, reason, mobile, root) end
        if not ready then return end

        local _, equipped = getParryTool(character)
        local bestTarget, bestDist = nil, math.huge
        for _, player in ipairs(Players:GetPlayers()) do
            local enemy = player ~= LocalPlayer and player.Character
            if enemy and Helpers.isKillerPlayer(player, enemy) then
                local enemyRoot = enemy:FindFirstChild("HumanoidRootPart") or enemy.PrimaryPart
                local enemyHum = enemy:FindFirstChildOfClass("Humanoid")
                if enemyRoot and enemyHum and enemyHum.Health > 0 then
                    local dist = parryDistance(enemyRoot, root)
                    if dist and dist < bestDist then
                        local range = math.min(parryRange(enemy, enemyRoot, root, equipped, mobile), Settings.ParryRange)
                        if dist <= range then
                            local animator = enemyHum:FindFirstChildOfClass("Animator")
                            if killerAttacking(enemy, animator, dist) then
                                bestTarget, bestDist = enemyRoot, dist
                            end
                        end
                    end
                end
            end
        end

        if bestTarget then doParry(bestTarget) end
    end

    track(RunService.Heartbeat:Connect(function()
        if App.destroyed then return end
        pcall(updateCircle)
        if Settings.AutoParry then
            pcall(tryParry)
        elseif circlePart and not Settings.DrawCircle then
            removeCircle()
        end
    end))
end)

-- =====================================================================
-- 6. FULL ESP + CHAMS + HATCH + INLINE DISTANCE + SURVIVOR ITEMS
-- =====================================================================
pcall(function()
    local V = {
        plrHls = {}, plrTags = {},
        genHls = {}, genTags = {},
        winHls = {}, palHls = {},
        hookHls = {}, zombieHls = {}, trapHls = {},
        exitHls = {}, exitTags = {},
        hatchHls = {}, hatchTags = {},
        itemBoxes = {}, itemCooldowns = {}, itemIconCache = {},
        lastGenPct = {}, genRegressing = {},
        mapCache = { gens = {}, windows = {}, pallets = {}, exits = {}, hatches = {}, hooks = {}, zombies = {}, traps = {} },
        lastMapScan = 0,
        lastEspTick = 0,
    }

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
        if V.itemIconCache[itemName] ~= nil then return V.itemIconCache[itemName] end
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
        V.itemIconCache[itemName] = tex
        return tex
    end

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
        local st = V.itemCooldowns[plr]
        if not st then
            st = {}
            V.itemCooldowns[plr] = st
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

    local function destroyMapEntry(tbl, key)
        if tbl[key] then
            pcall(function() tbl[key]:Destroy() end)
            tbl[key] = nil
        end
    end

    local function clearItemBox(plr)
        local b = V.itemBoxes[plr]
        if b then
            if b.box then pcall(function() b.box:Destroy() end) end
            V.itemBoxes[plr] = nil
        end
    end

    local function clearAllEspVisuals()
        for k in pairs(V.plrHls) do destroyMapEntry(V.plrHls, k) end
        for k in pairs(V.plrTags) do destroyMapEntry(V.plrTags, k) end
        for k in pairs(V.itemBoxes) do clearItemBox(k) end
        for k in pairs(V.genHls) do destroyMapEntry(V.genHls, k) end
        for k in pairs(V.genTags) do destroyMapEntry(V.genTags, k) end
        for k in pairs(V.winHls) do destroyMapEntry(V.winHls, k) end
        for k in pairs(V.palHls) do destroyMapEntry(V.palHls, k) end
        for k in pairs(V.exitHls) do destroyMapEntry(V.exitHls, k) end
        for k in pairs(V.exitTags) do destroyMapEntry(V.exitTags, k) end
        for k in pairs(V.hatchHls) do destroyMapEntry(V.hatchHls, k) end
        for k in pairs(V.hatchTags) do destroyMapEntry(V.hatchTags, k) end
        for k in pairs(V.hookHls) do destroyMapEntry(V.hookHls, k) end
        for k in pairs(V.zombieHls) do destroyMapEntry(V.zombieHls, k) end
        for k in pairs(V.trapHls) do destroyMapEntry(V.trapHls, k) end
    end
    table.insert(App.cleanupCallbacks, clearAllEspVisuals)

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

    local function getAdorneePart(obj)
        if obj:IsA("Model") then
            return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
        elseif obj:IsA("BasePart") then
            return obj
        end
        return nil
    end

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

        V.mapCache.gens = gens
        V.mapCache.windows = wins
        V.mapCache.pallets = pals
        V.mapCache.exits = exits
        V.mapCache.hatches = hatches
        V.mapCache.hooks = hooks
        V.mapCache.zombies = zombies
        V.mapCache.traps = traps
    end

    track(workspace.ChildAdded:Connect(function(c)
        if App.destroyed then return end
        local ln = c.Name:lower()
        if c.Name == "Map" or c.Name == "Interractables" or ln:find("trap") or ln:find("armadilha") or ln:find("hatch") then
            V.lastMapScan = 0
        end
    end))
    track(workspace.ChildRemoved:Connect(function(c)
        if App.destroyed then return end
        local ln = c.Name:lower()
        if c.Name == "Map" or c.Name == "Interractables" or ln:find("trap") or ln:find("armadilha") or ln:find("hatch") then
            V.lastMapScan = 0
        end
    end))
    pcall(function()
        track(CollectionService:GetInstanceAddedSignal("Hatch"):Connect(function()
            V.lastMapScan = 0
        end))
    end)

    -- 2D Survivor Item ESP Positioning (lifted above Name/Distance tag so zero overlap)
    App.updateSurvivorItemPositions = function()
        if App.destroyed or not Settings.espEnabled or not Settings.showSurvivorItems then
            for _, entry in pairs(V.itemBoxes) do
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

        for plr, entry in pairs(V.itemBoxes) do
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
                            local hasNameTag = (V.plrTags[plr] ~= nil and V.plrTags[plr].Enabled == true)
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

    local function ensureHighlight(tbl, key, adornee, fillCol, outCol, fillTr, outTr)
        local hl = tbl[key]
        if not hl or hl.Parent ~= espFolder then
            if hl then pcall(function() hl:Destroy() end) end
            hl = Instance.new("Highlight")
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = espFolder
            tbl[key] = hl
        end
        hl.Adornee = adornee
        hl.FillColor = fillCol
        hl.OutlineColor = outCol
        hl.FillTransparency = fillTr
        hl.OutlineTransparency = outTr
        hl.Enabled = true
        return hl
    end

    local function ensureTag(tbl, key, adornee, w, h, offsetY, font)
        local bg = tbl[key]
        if not bg or bg.Parent ~= espFolder then
            if bg then pcall(function() bg:Destroy() end) end
            bg = Instance.new("BillboardGui")
            bg.Size = UDim2.fromOffset(w, h)
            bg.StudsOffset = Vector3.new(0, offsetY, 0)
            bg.AlwaysOnTop = true
            bg.Parent = espFolder
            local lbl = Instance.new("TextLabel")
            lbl.Name = "Info"
            lbl.Size = UDim2.fromScale(1, 1)
            lbl.BackgroundTransparency = 1
            lbl.Font = font or Enum.Font.GothamBold
            lbl.TextSize = 11
            lbl.TextStrokeTransparency = 0.2
            lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            lbl.Parent = bg
            tbl[key] = bg
        end
        bg.Adornee = adornee
        bg.Enabled = true
        return bg:FindFirstChild("Info")
    end

    track(RunService.Heartbeat:Connect(function()
        if App.destroyed then return end
        local now = os.clock()
        if now - V.lastEspTick < 0.35 then return end
        V.lastEspTick = now

        if now - V.lastMapScan >= 10.0 then
            V.lastMapScan = now
            pcall(refreshMapCache)
        end

        if not Settings.espEnabled then
            clearAllEspVisuals()
            return
        end

        local tickNow = tick()
        local inRound = Helpers.isInActiveRound()
        local activeItemsSeen = {}

        -- Players ESP (+ Chams, Inline Distance, Survivor Items)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local char = plr.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local head = char and char:FindFirstChild("Head")
                local isDead = (plr:GetAttribute("IsDead") == true) or (plr:GetAttribute("Dead") == true) or (hum and hum.Health <= 0)
                local isK = char and Helpers.isKillerPlayer(plr, char)

                local showAura = char and hum and (not isDead) and root
                    and ((isK and Settings.showKiller) or (not isK and Settings.showSurvivors))
                local showTag = showAura and (Settings.showNames or Settings.showDistance) and head

                if not showAura then
                    destroyMapEntry(V.plrHls, plr)
                    destroyMapEntry(V.plrTags, plr)
                else
                    local baseCol = isK and Settings.killerColor or Settings.survivorColor
                    if Settings.chamsEnabled then
                        local fillTr = 1 - (math.clamp(Settings.chamsOpacity, 10, 90) / 100)
                        ensureHighlight(
                            V.plrHls, plr, char,
                            isK and Color3.fromRGB(220, 20, 35) or Settings.chamsSurvColor,
                            isK and Settings.killerColor or Theme.White,
                            fillTr, 0.05
                        )
                    else
                        ensureHighlight(V.plrHls, plr, char, baseCol, baseCol, 0.55, 0.05)
                    end

                    if showTag then
                        local info = ensureTag(V.plrTags, plr, head, 220, 24, 2.35)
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
                            local distStr = Helpers.formatDistance(root.Position)
                            if distStr ~= "" then table.insert(parts, distStr) end
                            info.Text = table.concat(parts, " ")
                            info.TextColor3 = baseCol
                        end
                    elseif V.plrTags[plr] then
                        V.plrTags[plr].Enabled = false
                    end
                end

                -- Survivor Item ESP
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

                    local st = V.itemCooldowns[plr]
                    if itemName ~= "" then
                        if not st then
                            st = {}
                            V.itemCooldowns[plr] = st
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
                        local entry = V.itemBoxes[plr]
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

                            local stStroke = addStroke(box, Color3.fromRGB(45, 240, 165), 1.2)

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
                            V.itemBoxes[plr] = entry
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

        if Settings.showSurvivorItems then
            for plr in pairs(V.itemBoxes) do
                if not activeItemsSeen[plr] then clearItemBox(plr) end
            end
        else
            for plr in pairs(V.itemBoxes) do clearItemBox(plr) end
        end

        -- Generators ESP
        if Settings.showGens then
            local seen = {}
            local amKiller = Helpers.isLocalKiller()
            for _, gen in ipairs(V.mapCache.gens) do
                local part = getAdorneePart(gen)
                if part then
                    seen[gen] = true
                    local pct = getGenProgress(gen)
                    local done = (pct ~= nil and pct >= 100)
                    local col = done and Settings.genDoneColor or Settings.genColor

                    if amKiller then
                        destroyMapEntry(V.genHls, gen)
                    else
                        ensureHighlight(V.genHls, gen, gen, col, col, 0.65, 0.1)
                    end

                    if Settings.showGenProg or Settings.showDistance then
                        local info = ensureTag(V.genTags, gen, gen:IsA("Model") and gen or part, 170, 22, 1.8)
                        if info then
                            local parts = {}
                            if Settings.showGenProg then
                                local isReg = (gen:GetAttribute("Regressing") == true) or (gen:GetAttribute("IsRegressing") == true)
                                if pct then
                                    local prev = V.lastGenPct[gen]
                                    if prev ~= nil then
                                        if pct < prev - 0.001 then
                                            V.genRegressing[gen] = true
                                        elseif pct > prev + 0.001 or pct <= 0 or pct >= 100 or (gen:GetAttribute("PlayersRepairingCount") or 0) > 0 then
                                            V.genRegressing[gen] = false
                                        end
                                    end
                                    V.lastGenPct[gen] = pct
                                end
                                if V.genRegressing[gen] then isReg = true end
                                if pct then
                                    table.insert(parts, isReg and string.format("%d%% Regressing", math.clamp(pct, 0, 100)) or string.format("%d%%", math.clamp(pct, 0, 100)))
                                end
                            end
                            local distStr = Helpers.formatDistance(part.Position)
                            if distStr ~= "" then table.insert(parts, distStr) end
                            info.Text = table.concat(parts, " ")
                            info.TextColor3 = col
                        end
                    elseif V.genTags[gen] then
                        V.genTags[gen].Enabled = false
                    end
                end
            end
            for g in pairs(V.genHls) do if not seen[g] then destroyMapEntry(V.genHls, g) end end
            for g in pairs(V.genTags) do if not seen[g] then destroyMapEntry(V.genTags, g) end end
        else
            for g in pairs(V.genHls) do destroyMapEntry(V.genHls, g) end
            for g in pairs(V.genTags) do destroyMapEntry(V.genTags, g) end
        end

        -- Hatch ESP
        if Settings.showHatch then
            local seen = {}
            for _, hatch in ipairs(V.mapCache.hatches) do
                if hatch and hatch.Parent then
                    local part = getAdorneePart(hatch)
                    if part then
                        seen[hatch] = true
                        ensureHighlight(V.hatchHls, hatch, hatch, Settings.hatchColor, Theme.White, 0.35, 0.05)
                        local info = ensureTag(V.hatchTags, hatch, part, 140, 22, 2.8, Enum.Font.GothamBlack)
                        if info then
                            local distStr = Helpers.formatDistance(part.Position)
                            info.Text = distStr ~= "" and ("HATCH " .. distStr) or "HATCH"
                            info.TextColor3 = Settings.hatchColor
                        end
                    end
                end
            end
            for h in pairs(V.hatchHls) do if not seen[h] then destroyMapEntry(V.hatchHls, h) end end
            for h in pairs(V.hatchTags) do if not seen[h] then destroyMapEntry(V.hatchTags, h) end end
        else
            for h in pairs(V.hatchHls) do destroyMapEntry(V.hatchHls, h) end
            for h in pairs(V.hatchTags) do destroyMapEntry(V.hatchTags, h) end
        end

        -- Windows ESP
        if Settings.showWindows then
            local seen = {}
            for _, win in ipairs(V.mapCache.windows) do
                seen[win] = true
                if win:IsA("BasePart") then
                    local hl = V.winHls[win]
                    if not hl or not hl:IsA("BoxHandleAdornment") or hl.Parent ~= espFolder then
                        if hl then pcall(function() hl:Destroy() end) end
                        hl = Instance.new("BoxHandleAdornment")
                        hl.AlwaysOnTop = true
                        hl.ZIndex = 1
                        hl.Transparency = 0.55
                        hl.Parent = espFolder
                        V.winHls[win] = hl
                    end
                    hl.Adornee = win
                    hl.Size = win.Size
                    hl.Color3 = Settings.windowColor
                    hl.Visible = true
                else
                    ensureHighlight(V.winHls, win, win, Settings.windowColor, Settings.windowColor, 0.7, 0.15)
                end
            end
            for w in pairs(V.winHls) do if not seen[w] then destroyMapEntry(V.winHls, w) end end
        else
            for w in pairs(V.winHls) do destroyMapEntry(V.winHls, w) end
        end

        -- Simple Highlight World Objects (Pallets, Hooks, Zombies, Traps)
        local simpleSets = {
            { Settings.showPallets, V.mapCache.pallets, V.palHls, Settings.palletColor, 0.7, 0.15 },
            { Settings.showHooks, V.mapCache.hooks, V.hookHls, Settings.hookColor, 0.65, 0.1 },
            { Settings.showZombies, V.mapCache.zombies, V.zombieHls, Settings.zombieColor, 0.6, 0.1 },
            { Settings.showTraps, V.mapCache.traps, V.trapHls, Settings.trapColor, 0.55, 0.05 },
        }
        for _, cfg in ipairs(simpleSets) do
            local enabled, list, tbl, col, fillTr, outTr = cfg[1], cfg[2], cfg[3], cfg[4], cfg[5], cfg[6]
            if enabled then
                local seen = {}
                for _, obj in ipairs(list) do
                    if obj and obj.Parent then
                        seen[obj] = true
                        ensureHighlight(tbl, obj, obj, col, col, fillTr, outTr)
                    end
                end
                for obj in pairs(tbl) do if not seen[obj] then destroyMapEntry(tbl, obj) end end
            else
                for obj in pairs(tbl) do destroyMapEntry(tbl, obj) end
            end
        end

        -- Exits ESP
        if Settings.showExits then
            local seen = {}
            for _, ex in ipairs(V.mapCache.exits) do
                seen[ex] = true
                ensureHighlight(V.exitHls, ex, ex, Settings.exitColor, Settings.exitColor, 0.65, 0.1)
                local part = getAdorneePart(ex)
                if (Settings.showExitProg or Settings.showDistance) and part then
                    local pct = getGenProgress(ex)
                    local info = ensureTag(V.exitTags, ex, part, 150, 22, 3.2)
                    if info then
                        local parts = {}
                        if Settings.showExitProg and pct then
                            table.insert(parts, string.format("%d%%", math.clamp(pct, 0, 100)))
                        end
                        local distStr = Helpers.formatDistance(part.Position)
                        if distStr ~= "" then table.insert(parts, distStr) end
                        info.Text = table.concat(parts, " ")
                        info.TextColor3 = Settings.exitColor
                    end
                elseif V.exitTags[ex] then
                    V.exitTags[ex].Enabled = false
                end
            end
            for ex in pairs(V.exitHls) do if not seen[ex] then destroyMapEntry(V.exitHls, ex) end end
            for ex in pairs(V.exitTags) do if not seen[ex] then destroyMapEntry(V.exitTags, ex) end end
        else
            for ex in pairs(V.exitHls) do destroyMapEntry(V.exitHls, ex) end
            for ex in pairs(V.exitTags) do destroyMapEntry(V.exitTags, ex) end
        end
    end))

    track(Players.PlayerRemoving:Connect(function(plr)
        destroyMapEntry(V.plrHls, plr)
        destroyMapEntry(V.plrTags, plr)
        clearItemBox(plr)
        V.itemCooldowns[plr] = nil
    end))
end)

-- Single RenderStepped loop for Skill Check + 2D Item ESP positioning
track(RunService.RenderStepped:Connect(function()
    if App.destroyed then return end
    if App.updateSkillCheck then pcall(App.updateSkillCheck) end
    if App.updateSurvivorItemPositions then pcall(App.updateSurvivorItemPositions) end
end))

-- =====================================================================
-- 7. [AIMBOT] SYSTEM — Gun Helpers + Ability Aimbot + Visuals
-- =====================================================================
pcall(function()
    local Camera = workspace.CurrentCamera
    local UIS = UserInputService

    local AimState = {
        toggled = false,
        lastAbilityFire = {},
        grabUntil = 0,
    }

    -- FOV Circle
    local fovFrame = Instance.new("Frame")
    fovFrame.Name = "EVA_FOVCircle"
    fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    fovFrame.Position = UDim2.fromScale(0.5, 0.5)
    fovFrame.Size = UDim2.fromOffset(240, 240)
    fovFrame.BackgroundTransparency = 1
    fovFrame.BorderSizePixel = 0
    fovFrame.ZIndex = 2
    fovFrame.Visible = false
    fovFrame.Parent = gui
    Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)

    local fovStroke = Instance.new("UIStroke")
    fovStroke.Color = Theme.White
    fovStroke.Thickness = 1.3
    fovStroke.Transparency = 0.25
    fovStroke.Parent = fovFrame

    -- Crosshair
    local crossFrame = Instance.new("Frame")
    crossFrame.Name = "EVA_Crosshair"
    crossFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    crossFrame.Position = UDim2.fromScale(0.5, 0.5)
    crossFrame.Size = UDim2.fromOffset(1, 1)
    crossFrame.BackgroundTransparency = 1
    crossFrame.ZIndex = 3
    crossFrame.Visible = false
    crossFrame.Parent = gui

    local crossParts = {}
    for i = 1, 4 do
        local part = Instance.new("Frame")
        part.BackgroundColor3 = Theme.White
        part.BorderSizePixel = 0
        part.AnchorPoint = Vector2.new(0.5, 0.5)
        part.Parent = crossFrame
        crossParts[i] = part
    end

    -- Tracer Layer
    local tracerLayer = Instance.new("Frame")
    tracerLayer.Name = "EVA_TracerLayer"
    tracerLayer.Size = UDim2.fromScale(1, 1)
    tracerLayer.BackgroundTransparency = 1
    tracerLayer.ZIndex = 2
    tracerLayer.Parent = gui

    -- Hitmarker
    local hitmarker = Instance.new("Frame")
    hitmarker.Name = "EVA_Hitmarker"
    hitmarker.AnchorPoint = Vector2.new(0.5, 0.5)
    hitmarker.Position = UDim2.fromScale(0.5, 0.5)
    hitmarker.Size = UDim2.fromOffset(22, 22)
    hitmarker.BackgroundTransparency = 1
    hitmarker.ZIndex = 4
    hitmarker.Visible = false
    hitmarker.Parent = gui

    local hitLines = {}
    for i = 1, 4 do
        local line = Instance.new("Frame")
        line.Size = UDim2.fromOffset(9, 2)
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Position = UDim2.fromScale(0.5, 0.5)
        line.BackgroundColor3 = Theme.White
        line.BackgroundTransparency = 1
        line.BorderSizePixel = 0
        line.Rotation = (i - 1) * 45 + 45
        line.Parent = hitmarker
        hitLines[i] = line
    end

    local function refreshVisuals()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize

        if Settings.showFOVCircle and Settings.gunAimbot then
            fovFrame.Visible = true
            local d = math.clamp(Settings.gunAimbotFOV * 2, 40, math.min(vp.X, vp.Y))
            fovFrame.Size = UDim2.fromOffset(d, d)
        else
            fovFrame.Visible = false
        end

        if Settings.showCrosshair then
            crossFrame.Visible = true
            local c = Settings.crosshairColor or Color3.new(1,1,1)
            local sz = Settings.crosshairSize or 6
            local gap = Settings.crosshairGap or 4
            local thick = 2
            crossParts[1].Size = UDim2.fromOffset(thick, sz)
            crossParts[1].Position = UDim2.new(0.5, 0, 0.5, -gap)
            crossParts[1].AnchorPoint = Vector2.new(0.5, 1)
            crossParts[1].BackgroundColor3 = c
            crossParts[2].Size = UDim2.fromOffset(thick, sz)
            crossParts[2].Position = UDim2.new(0.5, 0, 0.5, gap)
            crossParts[2].AnchorPoint = Vector2.new(0.5, 0)
            crossParts[2].BackgroundColor3 = c
            crossParts[3].Size = UDim2.fromOffset(sz, thick)
            crossParts[3].Position = UDim2.new(0.5, -gap, 0.5, 0)
            crossParts[3].AnchorPoint = Vector2.new(1, 0.5)
            crossParts[3].BackgroundColor3 = c
            crossParts[4].Size = UDim2.fromOffset(sz, thick)
            crossParts[4].Position = UDim2.new(0.5, gap, 0.5, 0)
            crossParts[4].AnchorPoint = Vector2.new(0, 0.5)
            crossParts[4].BackgroundColor3 = c
        else
            crossFrame.Visible = false
        end
    end

    -- =================================================================
    -- Target selection (killer detection follows the original hub)
    -- =================================================================
    local losParams = RaycastParams.new()
    losParams.FilterType = Enum.RaycastFilterType.Exclude
    losParams.IgnoreWater = true
    pcall(function() losParams.RespectCanCollide = true end)

    local function getKey(name, default)
        local ok, kc = pcall(function() return Enum.KeyCode[name] end)
        if ok and kc then return kc end
        return default
    end

    local blockParams = RaycastParams.new()
    blockParams.FilterType = Enum.RaycastFilterType.Exclude
    blockParams.IgnoreWater = true

    -- true kalau ada penghalang nyata antara fromPos dan toPos.
    -- Part transparan, aksesori, dan karakter pemain lain dilewati (sama seperti vd.lua).
    local function isBlocked(fromPos, toPos, targetChar)
        local delta = toPos - fromPos
        local remain = delta.Magnitude
        if remain < 0.35 then return false end
        local dir = delta.Unit
        local ignore = {}
        local cam = workspace.CurrentCamera
        if cam then ignore[#ignore + 1] = cam end
        if LocalPlayer.Character then ignore[#ignore + 1] = LocalPlayer.Character end
        blockParams.FilterDescendantsInstances = ignore
        local origin = fromPos
        for _ = 1, 10 do
            if remain <= 0.05 then return false end
            local ok, hit = pcall(workspace.Blockcast, workspace,
                CFrame.new(origin, origin + dir), Vector3.new(0.5, 0.5, 0.5), dir * remain, blockParams)
            if not ok then
                hit = workspace:Raycast(origin, dir * remain, blockParams)
            end
            if not hit or not hit.Instance then return false end
            local inst = hit.Instance
            if targetChar and inst:IsDescendantOf(targetChar) then return false end
            local model = inst:FindFirstAncestorOfClass("Model")
            local isPlayerChar = model ~= nil and Players:GetPlayerFromCharacter(model) ~= nil
            local accessory = inst:FindFirstAncestorWhichIsA("Accessory")
            local ghost = (not inst:IsA("Terrain")) and inst:IsA("BasePart")
                and inst.Transparency > 0.01 and inst.Name ~= "HumanoidRootPart"
            if isPlayerChar or accessory or ghost then
                ignore[#ignore + 1] = (isPlayerChar and model) or accessory or inst
                blockParams.FilterDescendantsInstances = ignore
                remain = remain - hit.Distance
                origin = hit.Position + dir * 0.015
            else
                return true
            end
        end
        return false
    end

    local function hasLineOfSight(fromPos, targetPart)
        if not targetPart or not targetPart.Parent then return false end
        return not isBlocked(fromPos, targetPart.Position, targetPart:FindFirstAncestorOfClass("Model"))
    end

    -- want: "killer" | "survivor" | "auto" (gun: opposite role of the local player)
    local function isTargetable(plr, char, want)
        if not plr or plr == LocalPlayer then return false end
        if not char or not char:IsA("Model") then return false end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return false end
        local isK = Helpers.isKillerPlayer(plr, char)
        if want == "killer" then return isK end
        if want == "survivor" then return not isK end
        if Settings.gunAimbotTeamCheck then
            return isK ~= Helpers.isLocalKiller()
        end
        return true
    end

    local function getAimPart(char, mode)
        if mode == "Torso" then
            return char:FindFirstChild("UpperTorso")
                or char:FindFirstChild("Torso")
                or char:FindFirstChild("HumanoidRootPart")
        end
        return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    end

    local function findBestTarget(fovPx, partMode, requireLOS, want)
        local cam = workspace.CurrentCamera
        if not cam then return nil end
        local vp = cam.ViewportSize
        local center = Vector2.new(vp.X / 2, vp.Y / 2)
        local best, bestDist = nil, fovPx

        for _, plr in ipairs(Players:GetPlayers()) do
            local char = plr.Character
            if isTargetable(plr, char, want) then
                local part = getAimPart(char, partMode or "Head")
                if part and part.Parent then
                    local screen, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen and screen.Z > 0.5 then
                        local d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                        if d <= bestDist then
                            if (not requireLOS) or hasLineOfSight(cam.CFrame.Position, part) then
                                bestDist = d
                                best = { plr = plr, char = char, part = part }
                            end
                        end
                    end
                end
            end
        end
        return best
    end

    local function getVelocity(char, part)
        local vel = part.AssemblyLinearVelocity
        if vel and vel.Magnitude > 0.8 and vel.Magnitude < 90 then return vel end
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.MoveDirection.Magnitude > 0.05 then
            return hum.MoveDirection * math.max(hum.WalkSpeed, 14)
        end
        return Vector3.new(0, 0, 0)
    end

    local function predictPosition(part, seconds)
        if not part or not part.Parent then return nil end
        local char = part:FindFirstAncestorOfClass("Model")
        local vel = getVelocity(char, part)
        vel = Vector3.new(vel.X, vel.Y * 0.2, vel.Z)
        return part.Position + vel * (seconds or 0.12)
    end

    local function aimAt(worldPos, smooth)
        local cam = workspace.CurrentCamera
        if not cam or not worldPos then return end
        local camPos = cam.CFrame.Position
        local dir = worldPos - camPos
        if dir.Magnitude < 0.05 then return end
        local targetCF = CFrame.lookAt(camPos, camPos + dir)
        cam.CFrame = cam.CFrame:Lerp(targetCF, math.clamp(smooth or 0.25, 0.01, 1))
    end

    -- Projectile solver (same model as the original: speed + gravity drop)
    local function solveProjectile(origin, targetPos, targetVel, speed, gravity)
        local lo, hi = 0.005, 2.8
        for _ = 1, 14 do
            local t = (lo + hi) * 0.5
            local p = targetPos + targetVel * t
            local d = (p - origin) + Vector3.new(0, 0.5 * gravity * t * t, 0)
            if d.Magnitude > (3 + speed * t) then lo = t else hi = t end
        end
        local t = (lo + hi) * 0.5
        local lead = targetPos + targetVel * t
        local aim = lead + Vector3.new(0, 0.5 * gravity * t * t, 0)
        -- target out of ballistic reach: fall back to a straight shot with lead only
        -- (avoids lobbing the projectile almost vertically)
        if ((aim - origin).Magnitude - (3 + speed * t)) > 6 then
            local flight = math.clamp((targetPos - origin).Magnitude / math.max(speed, 1), 0, 2.8)
            aim = targetPos + targetVel * flight
        end
        local dir = aim - origin
        if dir.Magnitude < 0.1 then return nil end
        return dir.Unit
    end

    local function computeAbilityDir(fov, origin, speed, gravity, want)
        local tgt = findBestTarget(fov, "Torso", false, want or "survivor")
        if not tgt then return nil end
        local vel = getVelocity(tgt.char, tgt.part)
        local hum = tgt.char:FindFirstChildOfClass("Humanoid")
        if hum and hum.FloorMaterial ~= Enum.Material.Air then
            vel = Vector3.new(vel.X, 0, vel.Z)
        end
        local dir = solveProjectile(origin, tgt.part.Position, vel, speed, gravity)
        if not dir then return nil end
        local cam = workspace.CurrentCamera
        -- sama seperti vd.lua: abaikan target yang jauh di belakang kamera
        if cam and dir:Dot(cam.CFrame.LookVector) <= -0.25 then return nil end
        return dir, tgt
    end

    -- =================================================================
    -- Gun aimbot (Twist of Fate): menulis ulang arah tembakan, bukan kamera.
    -- Port dari vd.lua (aimDirection hook), aktif otomatis tanpa tombol.
    -- =================================================================
    local function getPingSeconds()
        local ok, v = pcall(function()
            return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and type(v) == "number" and v == v then
            return math.clamp(v / 1000, 0.02, 0.35)
        end
        return 0.06
    end

    local function gunOrigins(char, root)
        local eye = root.Position + Vector3.new(0, 1.373, 0)
        local muzzle = (root.CFrame * CFrame.new(0.7, 1.373, -2.5)).Position
        local d = muzzle - eye
        if d.Magnitude > 0 then
            local p = RaycastParams.new()
            p.FilterType = Enum.RaycastFilterType.Exclude
            p.FilterDescendantsInstances = { char }
            p.IgnoreWater = true
            local ok, hit = pcall(workspace.Blockcast, workspace,
                CFrame.new(eye, muzzle), Vector3.new(0.5, 0.5, 0.5), d, p)
            if ok and hit then
                muzzle = hit.Position - d.Unit * 0.5
            end
        end
        return eye, muzzle
    end

    local gunStats = nil
    local lastGunDebug = 0
    local function pickGunTarget(eye, muzzle)
        local cam = workspace.CurrentCamera
        if not cam then return nil end
        local look = cam.CFrame.LookVector
        local vp = cam.ViewportSize
        local center = Vector2.new(vp.X / 2, vp.Y / 2)
        local fovPx = Settings.gunAimbotFOV or 220
        local needVisible = Settings.gunAimbotWallCheck
        local preferHead = Settings.gunAimbotPart ~= "Torso"
        local bestScore = math.huge
        local bestChar, bestPart, bestPos, bestCenter
        local st = { players = 0, targetable = 0, inFov = 0, blocked = 0 }
        gunStats = st

        for _, plr in ipairs(Players:GetPlayers()) do
            local tc = plr.Character
            if plr ~= LocalPlayer then st.players = st.players + 1 end
            if plr ~= LocalPlayer and tc and isTargetable(plr, tc, "auto")
                and tc:GetAttribute("Knocked") ~= true then
                st.targetable = st.targetable + 1
                local torso = tc:FindFirstChild("UpperTorso") or tc:FindFirstChild("Torso")
                local head = tc:FindFirstChild("Head")
                local hrp = tc:FindFirstChild("HumanoidRootPart")
                local cands = {}
                if preferHead then
                    if head then cands[#cands + 1] = { head, head.Position, 0, true } end
                    if torso then cands[#cands + 1] = { torso, torso.Position + Vector3.new(0, 0.15, 0), 1, true } end
                    if hrp then cands[#cands + 1] = { hrp, hrp.Position + Vector3.new(0, 0.1, 0), 2, true } end
                else
                    if torso then cands[#cands + 1] = { torso, torso.Position + Vector3.new(0, 0.15, 0), 0, true } end
                    if hrp then cands[#cands + 1] = { hrp, hrp.Position + Vector3.new(0, 0.1, 0), 1, true } end
                    if head then cands[#cands + 1] = { head, head.Position, 2, true } end
                end
                if torso then
                    cands[#cands + 1] = { torso, (torso.CFrame * CFrame.new(0.45, 0.2, 0)).Position, 5, false }
                    cands[#cands + 1] = { torso, (torso.CFrame * CFrame.new(-0.45, 0.2, 0)).Position, 5, false }
                end
                for _, n in ipairs({ "Right Arm", "RightUpperArm", "Left Arm", "LeftUpperArm" }) do
                    local p = tc:FindFirstChild(n)
                    if p then cands[#cands + 1] = { p, p.Position, 9, false } end
                end
                for _, n in ipairs({ "Right Leg", "RightUpperLeg", "Left Leg", "LeftUpperLeg" }) do
                    local p = tc:FindFirstChild(n)
                    if p then cands[#cands + 1] = { p, p.Position, 11, false } end
                end

                local stunned = (tc:GetAttribute("IsStunned") == true) and 40 or 0
                for _, c in ipairs(cands) do
                    local part, pos, bonus, isCenter = c[1], c[2], c[3], c[4]
                    local dist = (pos - muzzle).Magnitude
                    if dist <= 280 and dist > 0.1 then
                        local screen, on = cam:WorldToViewportPoint(pos)
                        local inFov = on and screen.Z > 0
                            and (Vector2.new(screen.X, screen.Y) - center).Magnitude <= fovPx
                        if inFov then
                            st.inFov = st.inFov + 1
                            local from = (dist < 0.85) and eye or muzzle
                            local blockedNow = needVisible and isBlocked(from, pos, tc)
                            if blockedNow then st.blocked = st.blocked + 1 end
                            if not blockedNow then
                                local score = (dist - look:Dot((pos - from).Unit) * 28) + bonus + stunned
                                if score < bestScore then
                                    bestScore = score
                                    bestChar, bestPart, bestPos, bestCenter = tc, part, pos, isCenter
                                end
                                if isCenter then break end
                            end
                        end
                    end
                end
            end
        end
        return bestChar, bestPart, bestPos, bestCenter
    end

    local function computeGunAim()
        if not Settings.gunAimbot then return nil end
        local char = LocalPlayer.Character
        local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
        if not root then return nil end
        local eye, muzzle = gunOrigins(char, root)
        local tchar, part, pos, isCenter = pickGunTarget(eye, muzzle)
        if Settings.gunAimbotDebug and tick() - lastGunDebug > 0.3 then
            lastGunDebug = tick()
            local st = gunStats or {}
            print(string.format("[EVA SilentAim] pemain=%s target sah=%s dalam FOV=%s terhalang=%s | hasil=%s | local killer=%s",
                tostring(st.players), tostring(st.targetable), tostring(st.inFov), tostring(st.blocked),
                tchar and tchar.Name or "tidak ada target", tostring(Helpers.isLocalKiller())))
        end
        if not (tchar and part and pos) then
            -- cadangan gaya Noxen: killer hidup terdekat, torso + prediksi
            local bestC, bestD = nil, math.huge
            for _, plr in ipairs(Players:GetPlayers()) do
                local c = plr ~= LocalPlayer and plr.Character
                if c and Helpers.isKillerPlayer(plr, c) and not Helpers.isLocalKiller() then
                    local h = c:FindFirstChildOfClass("Humanoid")
                    local r = c:FindFirstChild("HumanoidRootPart")
                    if h and r and h.Health > 0 then
                        local d = (r.Position - root.Position).Magnitude
                        if d < bestD then bestD = d; bestC = c end
                    end
                end
            end
            if not bestC then return nil end
            local r = bestC:FindFirstChild("HumanoidRootPart")
            local t = bestC:FindFirstChild("UpperTorso") or bestC:FindFirstChild("Torso") or r
            local v = r.AssemblyLinearVelocity
            local fv = Vector3.new(v.X, 0, v.Z)
            local aim = t.Position
            if (Settings.gunAimbotPrediction or 0) > 0 and fv.Magnitude > 1.5 then
                local lk = r.CFrame.LookVector
                local fl = Vector3.new(lk.X, 0, lk.Z)
                local dd = fv.Unit + ((fl.Magnitude > 0) and fl.Unit or Vector3.zero)
                if dd.Magnitude > 0.01 then aim = aim + dd.Unit * 2.5 end
            end
            local dv = aim - muzzle
            if dv.Magnitude < 0.2 then return nil end
            return dv.Unit, aim
        end

        local from = ((pos - muzzle).Magnitude < 0.85) and eye or muzzle
        local hum = tchar:FindFirstChildOfClass("Humanoid")
        local vel = part.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
        if vel.Magnitude < 0.8 and hum and hum.MoveDirection.Magnitude > 0.05 then
            vel = hum.MoveDirection * (hum.WalkSpeed or 18)
        end
        local flat = Vector3.new(vel.X, vel.Y * 0.2, vel.Z)
        local dist = (pos - from).Magnitude
        if (Settings.gunAimbotPrediction or 0) > 0 and isCenter and flat.Magnitude > 1 and flat.Magnitude < 48 and dist > 3 then
            local lead = math.clamp(getPingSeconds() * 0.5 + (Settings.gunAimbotPrediction or 0) * 0.5, 0, 0.2)
            local off = flat * lead
            if off.Magnitude > 2.6 then off = off.Unit * 2.6 end
            local predicted = pos + off
            if (not Settings.gunAimbotWallCheck) or (not isBlocked(from, predicted, tchar)) then
                pos = predicted
            end
        end
        local dir = pos - from
        if dir.Magnitude < 0.2 then dir = pos - eye end
        if dir.Magnitude > 0.05 then return dir.Unit, pos end
        return nil
    end

    -- Tracer
    local function spawnTracer(fromWorld, toWorld)
        local cam = workspace.CurrentCamera
        if not cam then return end
        local fromScreen, fromOn = cam:WorldToViewportPoint(fromWorld)
        local toScreen, toOn = cam:WorldToViewportPoint(toWorld)
        if not (fromOn and toOn) then return end
        local delta = Vector2.new(toScreen.X - fromScreen.X, toScreen.Y - fromScreen.Y)
        local length = delta.Magnitude
        if length < 2 then return end
        local angle = math.deg(math.atan2(delta.Y, delta.X))

        local line = Instance.new("Frame")
        line.Size = UDim2.fromOffset(length, 1.5)
        line.Position = UDim2.fromOffset(fromScreen.X, fromScreen.Y)
        line.AnchorPoint = Vector2.new(0, 0.5)
        line.Rotation = angle
        line.BackgroundColor3 = Settings.tracerColor
        line.BorderSizePixel = 0
        line.ZIndex = 2
        line.Parent = tracerLayer

        local life = Settings.tracerLifetime or 0.45
        local startT = tick()
        local conn
        conn = RunService.RenderStepped:Connect(function()
            local elapsed = tick() - startT
            if elapsed >= life or App.destroyed then
                if conn then conn:Disconnect() end
                if line then line:Destroy() end
                return
            end
            local alpha = 1 - (elapsed / life)
            line.BackgroundTransparency = alpha * 0.85
            line.Size = UDim2.fromOffset(length * math.clamp(alpha, 0, 1), 1.5)
        end)
        table.insert(App.connections, conn)
    end

    -- Hitmarker
    local function flashHitmarker()
        if App.destroyed then return end
        hitmarker.Visible = true
        local c = Settings.hitmarkerColor or Color3.new(1,1,1)
        for _, line in ipairs(hitLines) do
            line.BackgroundColor3 = c
            line.BackgroundTransparency = 0
        end
        task.delay(0.18, function()
            if App.destroyed then return end
            for _, line in ipairs(hitLines) do line.BackgroundTransparency = 1 end
            task.delay(0.05, function()
                if App.destroyed then return end
                hitmarker.Visible = false
            end)
        end)
    end

    -- =================================================================
    -- Real game mechanics (taken from the original hub)
    --   * abilities are fired by the game itself; we rewrite the aim
    --     direction inside FireServer (silent aim) via __namecall hook
    --   * camera aim runs after the game camera (RenderPriority.Camera + 1)
    -- =================================================================
    local GRAVITY_PROJ = 98.1
    local SPEED_FLASK = 59.5
    local SPEED_CHAIN = 140
    local GENV = (type(getgenv) == "function" and getgenv()) or _G

    local function isStalker(char)
        if not char then return false end
        local m = tostring(char:GetAttribute("MorphedKiller") or char:GetAttribute("RankedMorphedKiller") or "")
        return m == "Stalker" or char:GetAttribute("Stalker") == true
    end

    -- Recoil suppression (unbind the game's recoil step + silence CameraShaker)
    local lastShotAt = 0
    local function suppressRecoil()
        lastShotAt = tick()
        pcall(function() RunService:UnbindFromRenderStep("TofRecoil") end)
        task.defer(function()
            pcall(function() RunService:UnbindFromRenderStep("TofRecoil") end)
        end)
    end

    pcall(function() RunService:UnbindFromRenderStep("EVA_NoRecoilGuard") end)
    pcall(function()
        RunService:BindToRenderStep("EVA_NoRecoilGuard", Enum.RenderPriority.Character.Value, function()
            if Settings.noRecoil and (tick() - lastShotAt) <= 0.75 then
                pcall(function() RunService:UnbindFromRenderStep("TofRecoil") end)
            end
        end)
    end)

    task.spawn(function()
        pcall(function()
            local modules = ReplicatedStorage:FindFirstChild("Modules")
            local shaker = modules and modules:FindFirstChild("CameraShaker")
            if not shaker then return end
            local m = require(shaker)
            if type(m) ~= "table" then return end
            if type(m.ShakeOnce) == "function" then
                m._evaOrigShakeOnce = m._evaOrigShakeOnce or m.ShakeOnce
                local orig = m._evaOrigShakeOnce
                m.ShakeOnce = function(self, ...)
                    if Settings.noRecoil then return nil end
                    return orig(self, ...)
                end
            end
            if type(m.StartShake) == "function" then
                m._evaOrigStartShake = m._evaOrigStartShake or m.StartShake
                local orig = m._evaOrigStartShake
                m.StartShake = function(self, ...)
                    if Settings.noRecoil then
                        return { StartFadeOut = function() end }
                    end
                    return orig(self, ...)
                end
            end
        end)
    end)

    -- Called when our own Twist of Fate shot is sent
    local function onGunFired()
        local cam = workspace.CurrentCamera
        local char = LocalPlayer.Character
        if not cam or not char then return end
        local origin = cam.CFrame.Position
        local look = cam.CFrame.LookVector * 400
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
        params.FilterDescendantsInstances = { char }
        local res = workspace:Raycast(origin, look, params)
        local hitPos = res and res.Position or (origin + look)

        if Settings.showTracer then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then spawnTracer(hrp.Position + Vector3.new(0, 1.5, 0), hitPos) end
        end
        if Settings.showHitmarker and res and res.Instance then
            local model = res.Instance:FindFirstAncestorOfClass("Model")
            local plr = model and Players:GetPlayerFromCharacter(model)
            if plr and plr ~= LocalPlayer and Helpers.isKillerPlayer(plr, model) then
                flashHitmarker()
            end
        end
    end

    -- Silent aim: rewrite what the game sends to the server
    local spearChargeStart = 0
    local function serverNow()
        local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
        return (ok and type(t) == "number") and t or tick()
    end

    local function handleRemote(remote, args)
        local name = remote.Name
        local cam = workspace.CurrentCamera
        local camPos = cam and cam.CFrame.Position
        if not camPos then return end

        if name == "SpearState" then
            local a = args[1]
            if a == "start" or a == "charge" or a == "begin" then
                if type(args[3]) == "number" and args[3] > 0 then
                    spearChargeStart = args[3]
                else
                    spearChargeStart = serverNow()
                end
            elseif a == "cancel" then
                spearChargeStart = 0
            end
            return
        end

        if name == "Spearthrow" then
            if not Settings.veilSpearSilent then return end
            local fov = math.max(Settings.veilSpearFOV or 140, 320)
            local a = args[1]
            if type(a) == "table" and typeof(a.Direction) == "Vector3" then
                local origin = typeof(a.Origin) == "Vector3" and a.Origin or camPos
                local charge = 1
                if type(a.ReleasedAt) == "number" and spearChargeStart > 0 then
                    charge = math.clamp(a.ReleasedAt - spearChargeStart, 0.7, 7)
                end
                local speed = math.clamp(charge * 165, 1, 165)
                local dir = computeAbilityDir(fov, origin, speed, GRAVITY_PROJ, "survivor")
                if dir then a.Direction = dir end
            elseif typeof(a) == "Vector3" then
                local dir = computeAbilityDir(fov, camPos, 165, GRAVITY_PROJ, "survivor")
                if dir then args[1] = dir end
            end
            return
        end

        if name == "ThrowFlask" then
            if not Settings.cureFlaskAimbot then return end
            local char = LocalPlayer.Character
            if char and char:GetAttribute("IsCarrying") == true then return end
            if typeof(args[1]) ~= "Vector3" then return end
            local origin = typeof(args[2]) == "Vector3" and args[2] or camPos
            local arc = math.max(Settings.cureFlaskArc or 0.55, 0.05)
            local grav = GRAVITY_PROJ * (arc / 0.55)
            local dir = computeAbilityDir(math.max(Settings.cureFlaskFOV or 130, 320), origin, SPEED_FLASK, grav, "survivor")
            if dir then args[1] = dir end
            return
        end

        if name == "ChainThrow" then
            if not Settings.butcherChainAimbot then return end
            local char = LocalPlayer.Character
            if char and (char:GetAttribute("IsCarrying") == true or char:GetAttribute("IsStunned") == true) then return end
            if typeof(args[1]) ~= "Vector3" then return end
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local origin = hrp and (hrp.Position + Vector3.new(0, 1.5, 0)) or camPos
            local dir = computeAbilityDir(math.max(Settings.butcherChainFOV or 160, 320), origin, SPEED_CHAIN, 0, "survivor")
            if dir then args[1] = dir end
            return
        end

        if (name == "Fire" or name == "AimHold") and remote.Parent and remote.Parent.Name == "Twist of Fate" then
            if name == "Fire" then
                if Settings.instantCharge then
                    args[3] = math.max(tonumber(args[3]) or 1, 3)
                    args.n = 3
                end
                if Settings.noRecoil then suppressRecoil() end
                task.defer(onGunFired)
            end
        end
    end

    -- Install the __namecall hook once (re-executing the script only swaps the handler)
    local hookInstalled = false
    local hookMethod = "none"
    do
        GENV.EVA_HandleRemote = handleRemote
        local WATCH = {
            Spearthrow = true, SpearState = true, ThrowFlask = true,
            ChainThrow = true, Fire = true, AimHold = true,
        }
        local wrap = (type(newcclosure) == "function") and newcclosure or function(f) return f end

        local function buildNamecall(ref)
            return function(self, ...)
                if getnamecallmethod() == "FireServer"
                    and not (type(checkcaller) == "function" and checkcaller())
                    and typeof(self) == "Instance"
                    and self.ClassName == "RemoteEvent"
                    and WATCH[self.Name] then
                    local handler = GENV.EVA_HandleRemote
                    if handler then
                        local cnt = select("#", ...)
                        local args = { ... }
                        pcall(handler, self, args)
                        cnt = math.max(cnt, args.n or 0)
                        return ref.fn(self, table.unpack(args, 1, cnt))
                    end
                end
                return ref.fn(self, ...)
            end
        end

        if GENV.EVA_NcHooked then
            hookInstalled = true
            hookMethod = "sudah terpasang"
        else
            if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
                local ref = {}
                local ok = pcall(function()
                    ref.fn = hookmetamethod(game, "__namecall", wrap(buildNamecall(ref)))
                end)
                if ok and ref.fn then
                    hookInstalled = true
                    hookMethod = "hookmetamethod"
                end
            end
            if (not hookInstalled) and type(getrawmetatable) == "function"
                and type(setreadonly) == "function" and type(getnamecallmethod) == "function" then
                local ref = {}
                local ok = pcall(function()
                    local mt = getrawmetatable(game)
                    ref.fn = mt.__namecall
                    setreadonly(mt, false)
                    mt.__namecall = wrap(buildNamecall(ref))
                    setreadonly(mt, true)
                end)
                if ok and ref.fn then
                    hookInstalled = true
                    hookMethod = "getrawmetatable"
                end
            end
            if hookInstalled then GENV.EVA_NcHooked = true end
        end
    end

    -- Hook modul Twist of Fate: tulis ulang arah tembakan (seperti vd.lua)
    local tofHooked = false
    local function ensureTofHook()
        if tofHooked then return true end
        pcall(function()
            local modules = ReplicatedStorage:FindFirstChild("Modules")
            local items = modules and modules:FindFirstChild("Items")
            local tof = items and items:FindFirstChild("TwistOfFate")
            local fx = tof and tof:FindFirstChild("TwistoffateEffects")
            if not fx then return end
            local m = require(fx)
            if type(m) ~= "table" or type(m.aimDirection) ~= "function" then return end
            m._evaOrigAimDir = m._evaOrigAimDir or m.aimDirection
            local orig = m._evaOrigAimDir
            m.aimDirection = function(char, a, ...)
                if char == LocalPlayer.Character then
                    if Settings.gunAimbotDebug then
                        print("[EVA SilentAim] aimDirection dipanggil | arg2=" .. typeof(a))
                    end
                    local handler = GENV.EVA_GunAimHandler
                    if handler then
                        local ok, dir, pos = pcall(handler)
                        if ok and typeof(dir) == "Vector3" and dir.Magnitude > 0.01 and dir == dir then
                            if typeof(a) == "CFrame" and typeof(pos) == "Vector3" then
                                -- sama seperti Noxen: arahkan CFrame kamera ke target, biarkan game menghitung sisanya
                                local ok2, res = pcall(orig, char, CFrame.lookAt(a.Position, pos), ...)
                                if ok2 then return res end
                            end
                            local result = orig(char, a, ...)
                            if typeof(result) == "Vector3" then return dir end
                            return result
                        end
                    end
                end
                return orig(char, a, ...)
            end
            if type(m.own) == "function" then
                m._evaOrigOwn = m._evaOrigOwn or m.own
                local origOwn = m._evaOrigOwn
                m.own = function(char, a, dir, ...)
                    if char == LocalPlayer.Character and Settings.gunAimbotDebug then
                        print("[EVA SilentAim] own dipanggil, arah asli=" .. tostring(dir))
                    end
                    return origOwn(char, a, dir, ...)
                end
            end
            tofHooked = true
        end)
        return tofHooked
    end

    task.spawn(function()
        local tries = 0
        while not App.destroyed and not ensureTofHook() do
            tries = tries + 1
            task.wait(tries < 15 and 1 or 5)
        end
        print(string.format("[EVA Aimbot] namecall hook: %s | Twist of Fate aim hook: %s",
            hookMethod, tofHooked and "aktif" or "tidak ditemukan"))
    end)

    -- Input: toggle key + grab window
    track(UIS.InputBegan:Connect(function(input, gp)
        if gp then return end
        if Settings.gunAimbotMode == "Toggle" then
            if input.KeyCode == getKey(Settings.gunAimbotKey, Enum.KeyCode.E) then
                AimState.toggled = not AimState.toggled
            end
        end
        if Settings.stalkerGrabAimbot then
            local c = LocalPlayer.Character
            if c and isStalker(c) then
                local kc = input.KeyCode
                if kc == getKey(Settings.stalkerGrabKey, Enum.KeyCode.F)
                    or kc == Enum.KeyCode.Q or kc == Enum.KeyCode.E
                    or kc == Enum.KeyCode.R or kc == Enum.KeyCode.F
                    or input.UserInputType == Enum.UserInputType.MouseButton2 then
                    AimState.grabUntil = tick() + 1.1
                end
            end
        end
    end))

    local function isAimKeyDown()
        if Settings.gunAimbotMode == "Auto" then return false end
        if Settings.gunAimbotMode == "Toggle" then return AimState.toggled end
        return UIS:IsKeyDown(getKey(Settings.gunAimbotKey, Enum.KeyCode.E))
    end

    -- Arah tembakan: Auto = selalu, Hold/Toggle = hanya saat tombol aktif
    GENV.EVA_GunAimHandler = function()
        if Settings.gunAimbotMode ~= "Auto" and not isAimKeyDown() then return nil end
        return computeGunAim()
    end

    local function gunAimActive(char)
        if isAimKeyDown() then return true end
        local tool = char:FindFirstChild("Twist of Fate")
        if not tool then return false end
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return true end
        return char:GetAttribute("Aiming") == true
            or LocalPlayer:GetAttribute("TofAimZoom") == true
            or tool:GetAttribute("tofState") == "aiming"
            or char:GetAttribute("tofState") == "aiming"
    end

    local function assistProjectile(fov, smooth, speed, gravity)
        local cam = workspace.CurrentCamera
        if not cam then return end
        local origin = cam.CFrame.Position
        local dir = computeAbilityDir(fov, origin, speed, gravity, "survivor")
        if dir then aimAt(origin + dir * 100, smooth) end
    end

    -- Camera aim (runs after the game's own camera script)
    local CAMERA_BIND = "EVA_AimbotCamera"
    local function cameraStep()
        if App.destroyed then return end
        local char = LocalPlayer.Character
        local cam = workspace.CurrentCamera
        if not char or not cam then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")

        -- Gun (Twist of Fate)
        -- Kamera hanya dipakai kalau hook arah tembakan tidak ada (cadangan) atau mode Hold/Toggle
        local camAim = Settings.gunAimbot and gunAimActive(char) and tofHooked == false
        if camAim then
            local target = findBestTarget(
                Settings.gunAimbotFOV, Settings.gunAimbotPart, Settings.gunAimbotWallCheck, "auto")
            if target then
                aimAt(predictPosition(target.part, Settings.gunAimbotPrediction), Settings.gunAimbotSmooth)
            end
        end

        -- Camera assist for throwables (silent mode uses the remote rewrite instead)
        if Settings.veilSpearAimbot and not (Settings.veilSpearSilent and hookInstalled)
            and UIS:IsKeyDown(getKey(Settings.veilSpearKey, Enum.KeyCode.R)) then
            assistProjectile(Settings.veilSpearFOV, Settings.veilSpearSmooth, 165, GRAVITY_PROJ)
        end
        if Settings.cureFlaskAimbot and UIS:IsKeyDown(getKey(Settings.cureFlaskKey, Enum.KeyCode.T)) then
            local arc = math.max(Settings.cureFlaskArc or 0.55, 0.05)
            assistProjectile(Settings.cureFlaskFOV, Settings.cureFlaskSmooth, SPEED_FLASK, GRAVITY_PROJ * (arc / 0.55))
        end
        if Settings.butcherChainAimbot and UIS:IsKeyDown(getKey(Settings.butcherChainKey, Enum.KeyCode.G)) then
            assistProjectile(Settings.butcherChainFOV, Settings.butcherChainSmooth, SPEED_CHAIN, 0)
        end

        -- Stalker grab: lock camera + body on the nearest survivor while grabbing
        if Settings.stalkerGrabAimbot and hrp then
            local active = UIS:IsKeyDown(getKey(Settings.stalkerGrabKey, Enum.KeyCode.F))
                or tick() < AimState.grabUntil
                or char:GetAttribute("Grabbing") == true
                or char:GetAttribute("Dashing") == true
            if active and char:GetAttribute("IsCarrying") ~= true and char:GetAttribute("IsStunned") ~= true then
                local target = findBestTarget(math.max(Settings.stalkerGrabFOV, 120), "Torso", false, "survivor")
                if target and (target.part.Position - hrp.Position).Magnitude <= 40 then
                    local vel = getVelocity(target.char, target.part)
                    local p = target.part.Position + Vector3.new(vel.X, 0, vel.Z) * 0.07
                    aimAt(p, Settings.stalkerGrabSmooth)
                    local flat = Vector3.new(p.X, hrp.Position.Y, p.Z)
                    if (flat - hrp.Position).Magnitude > 0.5 then
                        hrp.CFrame = hrp.CFrame:Lerp(CFrame.lookAt(hrp.Position, flat), 0.65)
                    end
                end
            end
        end
    end

    pcall(function() RunService:UnbindFromRenderStep(CAMERA_BIND) end)
    local boundOk = pcall(function()
        RunService:BindToRenderStep(CAMERA_BIND, Enum.RenderPriority.Camera.Value + 1, function()
            pcall(cameraStep)
        end)
    end)
    if not boundOk then
        track(RunService.RenderStepped:Connect(function() pcall(cameraStep) end))
    end

    track(RunService.RenderStepped:Connect(function()
        if App.destroyed then return end
        refreshVisuals()
    end))

    -- Auto Stalk (hold the stalk button while a survivor is in range)
    local stalkState = { active = false, lastHold = 0 }
    local function stopStalk()
        if not stalkState.active then return end
        stalkState.active = false
        local rem = ReplicatedStorage:FindFirstChild("Remotes")
        local k = rem and rem:FindFirstChild("Killers")
        local st = k and k:FindFirstChild("Stalker")
        if not st then return end
        local stop = st:FindFirstChild("StopStalking")
        local hold = st:FindFirstChild("StalkHold")
        if stop then pcall(function() stop:FireServer() end) end
        if hold then pcall(function() hold:FireServer(false) end) end
    end

    track(RunService.Heartbeat:Connect(function()
        if App.destroyed then return end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not Settings.stalkerAutoStalk or not hrp or not isStalker(char) then
            stopStalk()
            return
        end
        if char:GetAttribute("IsCarrying") == true or char:GetAttribute("IsStunned") == true
            or char:GetAttribute("Immobile") == true then
            stopStalk()
            return
        end
        local near = false
        for _, plr in ipairs(Players:GetPlayers()) do
            local c = plr.Character
            if isTargetable(plr, c, "survivor") then
                local r = c:FindFirstChild("HumanoidRootPart")
                if r and (r.Position - hrp.Position).Magnitude <= 70
                    and c:GetAttribute("Knocked") ~= true and c:GetAttribute("IsHooked") ~= true then
                    near = true
                    break
                end
            end
        end
        if not near then
            stopStalk()
            return
        end
        local now = tick()
        if now - stalkState.lastHold < 0.25 then return end
        stalkState.lastHold = now
        local rem = ReplicatedStorage:FindFirstChild("Remotes")
        local k = rem and rem:FindFirstChild("Killers")
        local st = k and k:FindFirstChild("Stalker")
        local hold = st and st:FindFirstChild("StalkHold")
        if hold and hold:IsA("RemoteEvent") then
            stalkState.active = true
            pcall(function() hold:FireServer(true) end)
        end
    end))

    table.insert(App.cleanupCallbacks, function()
        pcall(function() RunService:UnbindFromRenderStep(CAMERA_BIND) end)
        pcall(function() RunService:UnbindFromRenderStep("EVA_NoRecoilGuard") end)
        pcall(stopStalk)
        if GENV.EVA_HandleRemote == handleRemote then GENV.EVA_HandleRemote = nil end
        GENV.EVA_GunAimHandler = nil
    end)

    -- Cleanup
    table.insert(App.cleanupCallbacks, function()
        pcall(function() fovFrame:Destroy() end)
        pcall(function() crossFrame:Destroy() end)
        pcall(function() tracerLayer:Destroy() end)
        pcall(function() hitmarker:Destroy() end)
    end)

    App.settingCallbacks["showFOVCircle"] = function() refreshVisuals() end
    App.settingCallbacks["showCrosshair"] = function() refreshVisuals() end
    App.settingCallbacks["gunAimbot"] = function(on)
        if not on then AimState.toggled = false end
        refreshVisuals()
    end
end)

-- =====================================================================
-- 8. KILLER LUNGE LOCK (Hidden / Stalker / Masked / Abysswalker)
-- Port dari vd.lua (LungeTargetLock): saat dash atau lunge, kamera dan karakter
-- dikunci ke survivor di depan, dan arah dash Hidden dibelokkan ke target.
-- =====================================================================
pcall(function()
    local UIS = game:GetService("UserInputService")
    local PGENV = (type(getgenv) == "function" and getgenv()) or _G
    local LOCK_BIND = "EVA_LungeLock"

    local lockUntil = 0
    local lockTarget = nil
    local dashObj = nil
    local dashDir = nil
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater = true

    local LUNGE_ANIMS = { ["127417297154354"] = true, ["93902163029544"] = true, ["104540716539347"] = true, ["84926129581106"] = true, ["113255068724446"] = true, ["117042998468241"] = true, ["129918027564423"] = true, ["135002183282873"] = true, ["105374834496520"] = true, ["115244153053858"] = true, ["129626174716003"] = true }
    local HIDDEN_LEAP_ANIMS = { ["98163597193511"] = true, ["114699370608778"] = true }

    local function flat(v, fallback)
        if typeof(v) == "Vector3" then
            local f = Vector3.new(v.X, 0, v.Z)
            if f.Magnitude > 0.001 then return f.Unit end
        end
        if typeof(fallback) == "Vector3" then
            local f = Vector3.new(fallback.X, 0, fallback.Z)
            if f.Magnitude > 0.001 then return f.Unit end
        end
        return Vector3.new(0, 0, -1)
    end

    local function isLungeKiller(char)
        if not char then return false end
        local name = tostring(char:GetAttribute("MorphedKiller") or char:GetAttribute("RankedMorphedKiller") or ""):lower()
        return name == "hidden" or name == "stalker" or name == "masked" or name == "abysswalker"
            or char:GetAttribute("Hidden") == true
    end

    local function extend(duration)
        if not Settings.lungeLock or not Helpers.isLocalKiller() then return end
        local char = LocalPlayer.Character
        if char and (char:GetAttribute("IsCarrying") == true or char:GetAttribute("IsStunned") == true) then return end
        lockUntil = math.max(lockUntil, tick() + (duration or 0.85))
    end

    local function validTarget(plr)
        if not plr or plr == LocalPlayer then return false end
        local char = plr.Character
        if not char then return false end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 1 then return false end
        if Helpers.isKillerPlayer(plr, char) then return false end
        if char:GetAttribute("Knocked") == true or char:GetAttribute("IsCarried") == true
            or char:GetAttribute("IsHooked") == true or char:GetAttribute("Dying") == true
            or plr:GetAttribute("IsDead") == true then return false end
        return (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart) ~= nil
    end

    local function lineClear(myChar, targetChar, fromPos, toPos)
        local origin = fromPos + Vector3.new(0, 1.5, 0)
        local vec = (toPos + Vector3.new(0, 1, 0)) - origin
        if vec.Magnitude <= 1.2 then return true end
        rayParams.FilterDescendantsInstances = { myChar, targetChar }
        local hit = workspace:Raycast(origin, vec, rayParams)
        if not hit or not hit.Instance then return true end
        local inst = hit.Instance
        if not inst.CanCollide or inst.Transparency >= 0.9 then return true end
        return false
    end

    -- arah kamera datar dan arah gabungan kamera + gerakan
    local function aimDirections(char, root, camLook, override)
        local camFlat = flat(camLook, root.CFrame.LookVector)
        local move
        if override then
            move = flat(override, nil)
        else
            local vel = root.AssemblyLinearVelocity
            local flatVel = Vector3.new(vel.X, 0, vel.Z)
            if flatVel.Magnitude > 10 then
                move = flatVel.Unit
            else
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and hum.MoveDirection.Magnitude > 0.15 then move = flat(hum.MoveDirection, nil) end
            end
        end
        if move and camFlat:Dot(move) > 0.15 then
            return camFlat, flat(camFlat * 0.55 + move * 0.45, camFlat)
        end
        return camFlat, camFlat
    end

    local function pickTarget(char, root, camLook, range, override, minBlend, minCam)
        local myPos = root.Position
        local camFlat, blend = aimDirections(char, root, camLook, override)
        local best, bestScore = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if validTarget(plr) then
                local tchar = plr.Character
                local troot = tchar:FindFirstChild("HumanoidRootPart") or tchar.PrimaryPart
                local tpos = troot.Position
                if math.abs(tpos.Y - myPos.Y) <= 14 then
                    local planar = Vector3.new(tpos.X - myPos.X, 0, tpos.Z - myPos.Z)
                    local dist = planar.Magnitude
                    if dist <= range and dist > 0.25 then
                        local unit = planar.Unit
                        local dBlend = blend:Dot(unit)
                        local dCam = camFlat:Dot(unit)
                        if dBlend >= minBlend and dCam >= minCam and lineClear(char, tchar, myPos, tpos) then
                            local ang = math.acos(math.clamp(dBlend, -1, 1))
                            local score = (dist * math.sin(ang)) * 2.5 + math.deg(ang) * 0.45 + dist * 0.25
                            if score < bestScore then bestScore, best = score, troot end
                        end
                    end
                end
            end
        end
        return best
    end

    -- Hook dash Hidden: belokkan arah awal dash ke target
    local dashHooked = false
    local function hookDash()
        if dashHooked then return true end
        pcall(function()
            local mods = ReplicatedStorage:FindFirstChild("Modules")
            local killers = mods and mods:FindFirstChild("Killers")
            local mod = killers and killers:FindFirstChild("HiddenMarkDash")
            if not mod then return end
            local m = require(mod)
            if type(m) ~= "table" or type(m.start) ~= "function" then return end
            m._evaOrigStart = m._evaOrigStart or m.start
            local orig = m._evaOrigStart
            m.start = function(a, b)
                local handler = PGENV.EVA_HiddenDashStart
                if type(handler) == "function" then
                    local ok, result = pcall(handler, a, b, orig)
                    if ok then return result end
                end
                return orig(a, b)
            end
            dashHooked = true
        end)
        return dashHooked
    end

    PGENV.EVA_HiddenDashStart = function(char, dir, orig)
        if char == LocalPlayer.Character and Settings.lungeLock and Helpers.isLocalKiller()
            and typeof(dir) == "Vector3" then
            local root = char:FindFirstChild("HumanoidRootPart")
            local cam = workspace.CurrentCamera
            if root and cam then
                local range = math.max(math.clamp(tonumber(Settings.lungeLockRange) or 22, 8, 40), 44)
                local target = pickTarget(char, root, cam.CFrame.LookVector, range, dir, 0.5, 0.3)
                if target then
                    lockTarget = target
                    extend(0.65)
                    local vel = target.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
                    local aimPos = target.Position + Vector3.new(vel.X, 0, vel.Z) * 0.1
                    local want = flat(aimPos - root.Position, dir)
                    local cur = flat(dir, root.CFrame.LookVector)
                    if cur:Dot(want) >= 0.55 then dir = want end
                end
            end
        end
        local obj = orig(char, dir)
        if obj and char == LocalPlayer.Character then
            dashObj = obj
            dashDir = flat(obj.direction or dir, nil)
            if Settings.lungeLock then extend(0.55) end
        end
        return obj
    end

    task.spawn(function()
        local tries = 0
        while not App.destroyed and not hookDash() do
            tries = tries + 1
            task.wait(tries < 15 and 1 or 5)
        end
        print("[EVA LungeLock] hook HiddenMarkDash: " .. (dashHooked and "aktif" or "tidak ditemukan (kunci kamera tetap jalan)"))
    end)

    -- Langkah per frame: kunci kamera dan badan ke target
    local function step()
        if not Settings.lungeLock or not Helpers.isLocalKiller() then
            lockTarget = nil
            return
        end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local cam = workspace.CurrentCamera
        if not char or not root or not cam or cam.CameraType ~= Enum.CameraType.Custom then
            lockTarget = nil
            return
        end
        if char:GetAttribute("IsCarrying") == true or char:GetAttribute("IsStunned") == true then
            lockTarget = nil
            return
        end
        local now = tick()
        local dashing = (dashObj ~= nil and not dashObj.stopped) or root:FindFirstChild("HiddenMarkVelocity") ~= nil
        if dashObj and dashObj.stopped then dashObj, dashDir = nil, nil end
        local active = char:GetAttribute("LungeActive") == true or char:GetAttribute("Dashing") == true
        if dashing or active then lockUntil = math.max(lockUntil, now + 0.18) end
        if now > lockUntil then
            lockTarget = nil
            return
        end

        local base = math.clamp(tonumber(Settings.lungeLockRange) or 22, 8, 40)
        local range = (dashing or isLungeKiller(char)) and math.max(base, 42) or math.max(base, 24)
        local camFlat = flat(cam.CFrame.LookVector, root.CFrame.LookVector)

        local target = nil
        if lockTarget and lockTarget.Parent then
            local plr = Players:GetPlayerFromCharacter(lockTarget.Parent)
            if plr and validTarget(plr) then
                local d = Vector3.new(lockTarget.Position.X - root.Position.X, 0, lockTarget.Position.Z - root.Position.Z)
                if d.Magnitude <= range + 6 and d.Magnitude > 0.2 and camFlat:Dot(d.Unit) >= -0.15 then
                    target = lockTarget
                end
            end
        end
        if not target then
            local override = (dashObj and not dashObj.stopped) and dashObj.direction or nil
            target = pickTarget(char, root, cam.CFrame.LookVector, range, override, 0.55, 0.35)
            lockTarget = target
        end
        if not target then return end

        local vel = target.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
        local lead = dashing and 0.1 or 0.08
        local aim = target.Position + Vector3.new(vel.X, 0, vel.Z) * lead + Vector3.new(0, 0.5, 0)
        local camPos = cam.CFrame.Position
        if (aim - camPos).Magnitude > 0.5 then
            cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(camPos, aim), dashing and 0.5 or 0.42)
        end
        local toAim = Vector3.new(aim.X - root.Position.X, 0, aim.Z - root.Position.Z)
        if toAim.Magnitude > 0.25 then
            local u = toAim.Unit
            root.CFrame = root.CFrame:Lerp(CFrame.lookAt(root.Position, root.Position + u), dashing and 0.65 or 0.55)
            if dashObj and not dashObj.stopped and dashDir and dashDir:Dot(u) >= 0.55 then
                local current = flat(dashObj.direction or u, u)
                dashObj.direction = flat(current:Lerp(u, 0.45), u)
            end
        end
    end

    pcall(function() RunService:UnbindFromRenderStep(LOCK_BIND) end)
    RunService:BindToRenderStep(LOCK_BIND, Enum.RenderPriority.Camera.Value + 2, function()
        if App.destroyed then return end
        pcall(step)
    end)

    -- Pemicu: perubahan atribut dan animasi lunge/dash
    local function watchChar(char)
        if not char then return end
        track(char:GetAttributeChangedSignal("ActionState"):Connect(function()
            if not Settings.lungeLock then return end
            local state = char:GetAttribute("ActionState")
            if type(state) == "string" and #state > 0 then
                local s = state:lower()
                if s:find("lunge") or s:find("dash") or s:find("stab") or s:find("frenzy") or s:find("rush") then
                    extend(0.9)
                end
            end
        end))
        track(char:GetAttributeChangedSignal("HiddenDashReplicationUntil"):Connect(function()
            if Settings.lungeLock then extend(0.85) end
        end))
        task.spawn(function()
            local hum = char:WaitForChild("Humanoid", 5)
            local animator = hum and hum:WaitForChild("Animator", 5)
            if not animator then return end
            track(animator.AnimationPlayed:Connect(function(trackObj)
                if not Settings.lungeLock or not trackObj then return end
                local anim = trackObj.Animation
                local id = anim and type(anim.AnimationId) == "string" and anim.AnimationId:match("(%d+)") or nil
                local name = ((trackObj.Name or "") .. " " .. (anim and anim.Name or "")):lower()
                if id and HIDDEN_LEAP_ANIMS[id] then
                    extend(1.35)
                elseif (id and LUNGE_ANIMS[id]) or name:find("lunge") or name:find("stab") or name:find("dash")
                    or name:find("frenzy") or name:find("rush") then
                    extend(0.85)
                end
            end))
        end)
    end
    watchChar(LocalPlayer.Character)
    track(LocalPlayer.CharacterAdded:Connect(function(char)
        lockTarget, dashObj, dashDir, lockUntil = nil, nil, nil, 0
        watchChar(char)
    end))

    -- Tombol kanan mouse (PC) untuk killer bertipe lunge
    track(UIS.InputBegan:Connect(function(input, processed)
        if processed or not Settings.lungeLock or not Helpers.isLocalKiller() then return end
        if input.UserInputType == Enum.UserInputType.MouseButton2 and isLungeKiller(LocalPlayer.Character) then
            extend(1.25)
        end
    end))

    table.insert(App.cleanupCallbacks, function()
        pcall(function() RunService:UnbindFromRenderStep(LOCK_BIND) end)
        PGENV.EVA_HiddenDashStart = nil
    end)
end)

-- Auto load config setelah semua fitur terpasang
task.delay(0.8, function()
    if App.Config and not App.destroyed then
        pcall(App.Config.autoLoad)
    end
end)
