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

local Settings = {

gunAimbot = false,
gunAimbotMode = "Auto",
gunAimbotKey = "E",
gunAimbotFOV = 220,
gunAimbotSmooth = 0.25,
gunAimbotPart = "Head",
gunAimbotTeamCheck = true,
gunAimbotWallCheck = true,
gunAimbotVisibleOnly = true,
gunAimbotPrediction = 0.12,

showFOVCircle = false,
showCrosshair = false,
crosshairSize = 6,
crosshairGap = 4,
crosshairColor = Color3.fromRGB(255, 255, 255),

lungeLock = false,
lungeLockRange = 22,
lungeLockVisible = true,
    AutoParry = false,
    ParryV2 = true,
    SkillCheckDebug = false,
    showGifts = false,
    ItemCdDebug = false,
    DrawCircle = true,
    ParryRange = 18,
    ParryEarly = 4,
    ParryAnimSpeed = 1.5,
    ParrySpeed = 75,
    ParryMode = "Auto",

    AutoSkillCheck = false,
    AutoSkillCheckMode = "Great",
    AutoBearTrapEscape = false,

    espEnabled = true,
    showKiller = false,
    showSurvivors = false,
    showNames = false,
    showDistance = false,
    showHealth = false,
spearTrajectory = false,
mySpearTrajectory = false,
    showSurvivorItems = false,

    chamsEnabled = false,
    chamsOpacity = 55,

    killerInfoCard = true,
    killerSkillAlert = false,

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
    Bg = Color3.fromRGB(18, 18, 20),
    Surface = Color3.fromRGB(24, 24, 27),
    Card = Color3.fromRGB(32, 32, 36),
    Border = Color3.fromRGB(46, 46, 56),
    Divider = Color3.fromRGB(34, 34, 42),
    White = Color3.fromRGB(248, 248, 250),
    Black = Color3.fromRGB(11, 11, 13),
    TextPrimary = Color3.fromRGB(218, 218, 222),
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

local Helpers = {}
do
    local cachedMobile, cachedMobileAt = nil, 0

    local everMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

    function Helpers.isMobile()
        if everMobile then return true end
        local now = os.clock()
        if cachedMobile ~= nil and (now - cachedMobileAt) < 5 then
            return cachedMobile
        end
        cachedMobileAt = now
        local platform = LocalPlayer:GetAttribute("platform")
        cachedMobile = (platform == "Mobile")
            or (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
        if cachedMobile then everMobile = true end
        return cachedMobile
    end

    function Helpers.isKillerPlayer(plr, char)
        if not plr then return false end
        char = char or plr.Character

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
    local PANEL_WIDTH = 500
    local PANEL_HEIGHT = 310
    local SIDE_WIDTH = 58
    local HEADER_HEIGHT = 44
    local BASE_SCALE = 0.75

    local CHIP_ON = Color3.fromRGB(162, 162, 159)
    local CHIP_TEXT_ON = Color3.fromRGB(45, 45, 48)

    local BIG_TOGGLES = {
        AutoParry = true, AutoSkillCheck = true, espEnabled = true,
        gunAimbot = true, lungeLock = true, chamsEnabled = true,
    }

    local function make(class, props, parent)
        local obj = Instance.new(class)
        for k, v in pairs(props) do obj[k] = v end
        obj.Parent = parent
        return obj
    end

    local function round(obj, radius)
        make("UICorner", { CornerRadius = radius and UDim.new(0, radius) or UDim.new(1, 0) }, obj)
        return obj
    end

    local function shape(parent, x, y, w, h, radius, outline)
        local f = make("Frame", {
            Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
            BackgroundColor3 = Theme.TextMuted, BorderSizePixel = 0,
            BackgroundTransparency = outline and 1 or 0,
        }, parent)
        round(f, radius)
        if outline then addStroke(f, Theme.TextMuted, 1.6) end
        return f
    end

    local ACCENT = Color3.fromRGB(132, 134, 146)
    local ACCENT_ALT = Color3.fromRGB(86, 88, 98)

    local function tween(obj, props, duration, style)
        TweenService:Create(obj, TweenInfo.new(duration or 0.22, style or Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out), props):Play()
    end

    local function border(obj, color, transparency)
        local st = addStroke(obj, color or Theme.Border, 1)
        st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        st.Transparency = transparency or 0
        return st
    end

    local function accentGradient(obj, rotation)
        return make("UIGradient", {
            Color = ColorSequence.new(ACCENT, ACCENT_ALT), Rotation = rotation or 0,
        }, obj)
    end

    local function pulse(button)

        local overlay = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, button)
        local corner = button:FindFirstChildOfClass("UICorner")
        if corner then corner:Clone().Parent = overlay end
        local st = border(overlay, ACCENT, 1)
        st.Thickness = 1.5
        track(button.MouseButton1Down:Connect(function()
            st.Transparency = 0
            tween(st, { Transparency = 1 }, 0.5, Enum.EasingStyle.Quad)
        end))
    end

    local function runCallback(key)
        local cb = App.settingCallbacks[key]
        if cb then pcall(cb, Settings[key]) end
    end

    local main = make("Frame", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(PANEL_WIDTH, PANEL_HEIGHT), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, Active = true, ZIndex = 10,
    }, gui)
    round(main, 20)
    local mainStroke = border(main, Color3.new(1, 1, 1))
    mainStroke.Thickness = 1.6
    local glow = make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, ACCENT),
            ColorSequenceKeypoint.new(0.35, Theme.Border),
            ColorSequenceKeypoint.new(0.65, Theme.Border),
            ColorSequenceKeypoint.new(1, ACCENT_ALT),
        }),
    }, mainStroke)
    TweenService:Create(glow, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
        { Rotation = 360 }):Play()

    local mainScale = make("UIScale", { Scale = BASE_SCALE * 0.85 }, main)

    local side = make("Frame", {
        Name = "Sidebar", Size = UDim2.new(0, SIDE_WIDTH, 1, 0),
        BackgroundColor3 = Theme.Black, BorderSizePixel = 0,
    }, main)
    round(side, 20)
    make("Frame", {
        Position = UDim2.new(1, -20, 0, 0), Size = UDim2.new(0, 20, 1, 0),
        BackgroundColor3 = Theme.Black, BorderSizePixel = 0,
    }, side)

    local logo = shape(side, 20, 14, 18, 18, 4)
    logo.BackgroundColor3 = Color3.new(1, 1, 1)
    logo.Rotation = 45
    accentGradient(logo, 45)

    local indicator = round(make("Frame", {
        Position = UDim2.fromOffset(2, 61), Size = UDim2.fromOffset(3, 20),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, side))
    accentGradient(indicator, 90)

    local nav = make("Frame", {
        Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 1, -62),
        BackgroundTransparency = 1,
    }, side)
    make("UIListLayout", {
        Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, nav)

    local top = make("Frame", {
        Name = "Header", Position = UDim2.fromOffset(SIDE_WIDTH, 0),
        Size = UDim2.new(1, -SIDE_WIDTH, 0, HEADER_HEIGHT), BackgroundTransparency = 1,
    }, main)

    local title = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 0),
        Size = UDim2.new(1, -100, 1, 0), Font = Enum.Font.GothamBold, Text = "",
        TextColor3 = Theme.TextPrimary, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
    }, top)

    local function makeHeaderBtn(text, rightOffset)
        local btn = make("TextButton", {
            Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, rightOffset, 0.5, -13),
            BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Font = Enum.Font.GothamBold,
            Text = text, TextColor3 = Theme.TextMuted, TextSize = 15, AutoButtonColor = false,
        }, top)
        round(btn)
        return btn
    end

    local minBtn = makeHeaderBtn("–", -68)
    local closeBtn = makeHeaderBtn("×", -38)

    local pagesHolder = make("Frame", {
        Name = "Pages", Position = UDim2.fromOffset(SIDE_WIDTH, HEADER_HEIGHT),
        Size = UDim2.new(1, -SIDE_WIDTH, 1, -(HEADER_HEIGHT + 8)),
        BackgroundTransparency = 1, ClipsDescendants = true,
    }, main)

    local tabs = {}

    local FX = { token = 0, ready = false }

    -- kartu muncul beruntun, halus tanpa pantulan
    function FX.pop(obj, delayTime)
        local sc = obj:FindFirstChildOfClass("UIScale") or make("UIScale", {}, obj)
        sc.Scale = 0.9
        task.delay(delayTime, function()
            if sc.Parent then tween(sc, { Scale = 1 }, 0.45, Enum.EasingStyle.Quint) end
        end)
    end

    function FX.cascade(page)
        local items = {}
        for _, child in ipairs(page:GetChildren()) do
            if child:IsA("GuiObject") then table.insert(items, child) end
        end
        table.sort(items, function(p, q) return p.LayoutOrder < q.LayoutOrder end)
        for i, item in ipairs(items) do
            if i > 9 then break end
            FX.pop(item, (i - 1) * 0.03)
        end
    end

    -- buka: garis tipis -> melebar -> membentang
    function FX.assemble()
        FX.token = FX.token + 1
        local myToken = FX.token
        local function alive() return myToken == FX.token and not App.destroyed end

        main.ClipsDescendants = true
        side.Visible, top.Visible, pagesHolder.Visible = false, false, false
        main.Size = UDim2.fromOffset(0, 3)
        tween(main, { Size = UDim2.fromOffset(PANEL_WIDTH, 3) }, 0.32, Enum.EasingStyle.Quart)

        task.delay(0.26, function()
            if not alive() then return end
            tween(main, { Size = UDim2.fromOffset(PANEL_WIDTH, PANEL_HEIGHT) }, 0.5, Enum.EasingStyle.Quint)
        end)

        task.delay(0.42, function()
            if not alive() then return end
            side.Visible, top.Visible, pagesHolder.Visible = true, true, true
            for _, t in ipairs(tabs) do
                FX.pop(t.button, t.index * 0.04)
                if t.page.Visible then FX.cascade(t.page) end
            end
        end)

        task.delay(0.8, function()
            if alive() then main.ClipsDescendants = false end
        end)
    end

    local function selectTab(target)
        title.Text = target.name
        for _, t in ipairs(tabs) do
            local isSelected = (t == target)
            if isSelected and not t.page.Visible then
                if FX.ready then FX.cascade(t.page) end
                t.page.Position = UDim2.fromOffset(46, 0)
                tween(t.page, { Position = UDim2.fromOffset(0, 0) }, 0.45)
                title.TextTransparency = 1
                tween(title, { TextTransparency = 0 }, 0.3)
                tween(indicator, { Position = UDim2.fromOffset(2, 61 + (t.index - 1) * 42) }, 0.35, Enum.EasingStyle.Back)
            end
            t.page.Visible = isSelected
            tween(t.button, { BackgroundTransparency = isSelected and 0 or 1 })
            local color = isSelected and ACCENT or Theme.TextMuted
            for _, obj in ipairs(t.button:GetDescendants()) do
                if obj:IsA("UIStroke") then
                    tween(obj, { Color = color })
                elseif obj:IsA("Frame") then
                    tween(obj, { BackgroundColor3 = color })
                end
            end
        end
    end

    local function drawIcon(btn, name)
        local box = make("Frame", {
            Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1,
        }, btn)
        if name == "Combat" then
            for _, p in ipairs({ { 1, 1 }, { 10, 1 }, { 1, 10 }, { 10, 10 } }) do
                shape(box, p[1], p[2], 7, 7, 2)
            end
        elseif name == "Player ESP" then
            shape(box, 6, 1, 6, 6, nil, true)
            shape(box, 3, 11, 12, 7, 4, true)
        elseif name == "World ESP" then
            local roof = shape(box, 4, 3, 10, 10, 2, true)
            roof.Rotation = 45
            shape(box, 3, 9, 12, 8, 2, true)
        elseif name == "Aimbot" then
            shape(box, 2, 2, 14, 14, nil, true)
            shape(box, 7, 7, 4, 4)
        else
            for _, p in ipairs({ { 7, 0 }, { 7, 14 }, { 0, 7 }, { 14, 7 } }) do
                shape(box, p[1], p[2], 4, 4, 1)
            end
            shape(box, 4, 4, 10, 10, nil, true)
        end
    end

    local function createTab(name)
        local idx = #tabs + 1

        local btn = make("TextButton", {
            Name = "Tab_" .. name, LayoutOrder = idx, Size = UDim2.fromOffset(38, 34),
            BackgroundColor3 = Theme.Card, BackgroundTransparency = 1,
            BorderSizePixel = 0, Text = "", AutoButtonColor = false,
        }, nav)
        round(btn, 10)
        drawIcon(btn, name)

        local scroll = make("ScrollingFrame", {
            Name = "Page_" .. name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = 2, ScrollBarImageTransparency = 0.6,
            CanvasSize = UDim2.fromOffset(0, 0), Visible = false,
        }, pagesHolder)
        make("UIPadding", {
            PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
            PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8),
        }, scroll)
        local layout = make("UIListLayout", {
            Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
        }, scroll)

        track(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()

            local scale = math.max(mainScale.Scale, 0.1)
            scroll.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y / scale + 14)
        end))

        local tabObj = { index = idx, name = name, button = btn, page = scroll, layout = layout }
        table.insert(tabs, tabObj)
        track(btn.MouseButton1Click:Connect(function() selectTab(tabObj) end))
        return tabObj
    end

    local function addSection(tabObj, text)
        tabObj.grid = nil
        local label = make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
            Text = text, TextColor3 = Theme.TextPrimary, TextSize = 12.5,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, tabObj.page)
        make("UIPadding", { PaddingLeft = UDim.new(0, 10) }, label)
        local bar = round(make("Frame", {
            Position = UDim2.new(0, -10, 0.5, -6), Size = UDim2.fromOffset(3, 12),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
        }, label))
        accentGradient(bar, 90)
        return label
    end

    local function addRow(tabObj, labelText)
        tabObj.grid = nil
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Card, BorderSizePixel = 0,
        }, tabObj.page)
        round(row, 12)
        border(row, Theme.Border, 0.4)
        make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0),
            Size = UDim2.new(1, -120, 1, 0), Font = Enum.Font.GothamMedium, Text = labelText,
            TextColor3 = Theme.TextPrimary, TextSize = 12.5, TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        return row
    end

    local function bindToggle(button, settingKey, refresh)
        track(button.MouseButton1Click:Connect(function()
            Settings[settingKey] = not Settings[settingKey]
            refresh()
            runCallback(settingKey)
        end))
        table.insert(App.uiRefreshers, refresh)
        refresh()
    end

    local function addBigToggle(tabObj, labelText, settingKey)
        tabObj.grid = nil
        local card = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0, Text = "", AutoButtonColor = false,
        }, tabObj.page)
        round(card, 14)
        local cardStroke = border(card, Theme.Border, 0.3)
        pulse(card)
        local power = round(make("Frame", {
            Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(32, 32), BorderSizePixel = 0,
        }, card))
        local ring = shape(power, 9, 10, 14, 14, nil, true)
        local stem = shape(power, 15, 7, 2, 9)
        make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(56, 9), Size = UDim2.new(1, -70, 0, 18),
            Font = Enum.Font.GothamBold, Text = labelText, TextColor3 = Theme.TextPrimary,
            TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        local state = make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(56, 28), Size = UDim2.new(1, -70, 0, 14),
            Font = Enum.Font.Gotham, TextColor3 = Theme.TextMuted, TextSize = 11.5,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, card)

        bindToggle(card, settingKey, function()
            local on = Settings[settingKey] == true
            local icon = on and Theme.Black or Theme.TextPrimary
            state.Text = on and "On" or "Off"
            icon = Color3.new(1, 1, 1)
            tween(card, { BackgroundColor3 = on and Color3.fromRGB(36, 36, 42) or Theme.Card }, 0.3)
            tween(cardStroke, { Color = on and ACCENT or Theme.Border }, 0.3)
            tween(power, { BackgroundColor3 = on and ACCENT or Theme.TrackOff, Rotation = on and 360 or 0 }, 0.45, Enum.EasingStyle.Back)
            tween(state, { TextColor3 = on and ACCENT or Theme.TextMuted })
            tween(ring:FindFirstChildOfClass("UIStroke"), { Color = icon })
            tween(stem, { BackgroundColor3 = icon })
        end)
    end

    local function addToggle(tabObj, labelText, settingKey)
        if BIG_TOGGLES[settingKey] then
            return addBigToggle(tabObj, labelText, settingKey)
        end
        local grid = tabObj.grid
        if not grid then
            grid = make("Frame", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
            }, tabObj.page)
            make("UIGridLayout", {
                CellSize = UDim2.new(1 / 3, -6, 0, 38), CellPadding = UDim2.fromOffset(8, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, grid)
            tabObj.grid = grid
        end
        local chip = make("TextButton", { BorderSizePixel = 0, Text = "", AutoButtonColor = false }, grid)
        round(chip, 14)
        local chipStroke = border(chip, Theme.Border, 0.4)
        pulse(chip)
        local dot = shape(chip, 11, 16, 6, 6)
        local label = make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(23, 2), Size = UDim2.new(1, -29, 1, -4),
            Font = Enum.Font.GothamMedium, Text = labelText, TextSize = 11, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, chip)

        bindToggle(chip, settingKey, function()
            local on = Settings[settingKey] == true
            tween(chip, { BackgroundColor3 = on and Color3.fromRGB(58, 59, 68) or Theme.Card })
            tween(chipStroke, { Color = on and ACCENT or Theme.Border, Transparency = on and 0 or 0.4 })
            tween(label, { TextColor3 = on and Color3.new(1, 1, 1) or Theme.TextPrimary })
            tween(dot, {
                BackgroundColor3 = on and Color3.new(1, 1, 1) or Theme.TextMuted,
                Size = UDim2.fromOffset(on and 8 or 6, on and 8 or 6),
                Position = UDim2.fromOffset(on and 10 or 11, on and 15 or 16),
            }, 0.3, Enum.EasingStyle.Back)
        end)
    end

    local function addCycle(tabObj, labelText, settingKey, options)
        tabObj.grid = nil
        local holder = make("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1 }, tabObj.page)
        make("TextLabel", {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.Gotham,
            Text = labelText, TextColor3 = Theme.TextMuted, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, holder)
        local bar = make("Frame", {
            Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Theme.Surface, BorderSizePixel = 0,
        }, holder)
        round(bar, 12)
        border(bar, Theme.Border, 0.4)
        local slider = round(make("Frame", {
            Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1 / #options, -6, 1, -6),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
        }, bar), 10)
        accentGradient(slider)
        local row = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, bar)
        make("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
        }, row)

        local buttons = {}
        local function refresh()
            for value, btn in pairs(buttons) do
                local on = Settings[settingKey] == value
                tween(btn, { TextColor3 = on and Color3.new(1, 1, 1) or Theme.TextMuted })
            end
            local index = table.find(options, Settings[settingKey])
            slider.Visible = index ~= nil
            if index then
                tween(slider, { Position = UDim2.new((index - 1) / #options, 3, 0, 3) }, 0.3)
            end
        end
        for i, value in ipairs(options) do
            local btn = make("TextButton", {
                LayoutOrder = i, Size = UDim2.new(1 / #options, 0, 1, 0), BackgroundTransparency = 1,
                BorderSizePixel = 0, Font = Enum.Font.GothamMedium, Text = tostring(value),
                TextSize = 12, AutoButtonColor = false,
            }, row)
            buttons[value] = btn
            track(btn.MouseButton1Click:Connect(function()
                Settings[settingKey] = value
                refresh()
                runCallback(settingKey)
            end))
        end
        table.insert(App.uiRefreshers, refresh)
        refresh()
    end

    local function addStepper(tabObj, labelText, settingKey, minVal, maxVal, suffix, step)
        local row = addRow(tabObj, labelText)
        local inc = step or 1
        local valLbl = make("TextLabel", {
            BackgroundTransparency = 1, Size = UDim2.fromOffset(46, 28), Position = UDim2.new(1, -86, 0.5, -14),
            Font = Enum.Font.GothamBold, TextColor3 = Theme.White, TextSize = 12,
        }, row)
        local rail = round(make("Frame", {
            Position = UDim2.new(0, 14, 1, -6), Size = UDim2.new(1, -150, 0, 2),
            BackgroundColor3 = Theme.TrackOff, BorderSizePixel = 0,
        }, row))
        local fill = round(make("Frame", {
            Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
        }, rail))
        accentGradient(fill)
        local function refresh()
            local value = Settings[settingKey]
            valLbl.Text = tostring(math.floor(value * 100 + 0.5) / 100) .. (suffix or "")
            tween(fill, { Size = UDim2.fromScale(math.clamp((value - minVal) / (maxVal - minVal), 0, 1), 1) }, 0.3)
            valLbl.TextSize = 15
            tween(valLbl, { TextSize = 12 }, 0.25)
        end
        local function stepButton(text, offset, delta)
            local btn = make("TextButton", {
                Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, offset, 0.5, -14),
                BackgroundColor3 = Theme.TrackOff, BorderSizePixel = 0, Font = Enum.Font.GothamBold,
                Text = text, TextColor3 = Theme.White, TextSize = 14, AutoButtonColor = false,
            }, row)
            round(btn, 9)
            pulse(btn)
            track(btn.MouseButton1Click:Connect(function()
                Settings[settingKey] = math.clamp(Settings[settingKey] + delta, minVal, maxVal)
                refresh()
                runCallback(settingKey)
            end))
        end
        stepButton("–", -118, -inc)
        stepButton("+", -38, inc)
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
        tabObj.grid = nil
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

    local combatTab = createTab("Combat")
    local playerEspTab = createTab("Player ESP")
    local worldEspTab = createTab("World ESP")
    local aimbotTab = createTab("Aimbot")
    local configTab = createTab("Config")

    addSection(combatTab, "Auto Parry")
    addToggle(combatTab, "Auto Parry", "AutoParry")
    addToggle(combatTab, "Parry V2 (Prediksi + Ping)", "ParryV2")
    addToggle(combatTab, "Range Circle", "DrawCircle")
    addStepper(combatTab, "Parry Max Range", "ParryRange", 6, 18, " st", 1)
    addStepper(combatTab, "Parry Lebih Awal", "ParryEarly", 0, 10, " st", 1)
    addStepper(combatTab, "Kecepatan Animasi Parry", "ParryAnimSpeed", 1, 2.5, "x", 0.25)
    addStepper(combatTab, "Parry Speed", "ParrySpeed", 1, 100, "", 5)
    addCycle(combatTab, "Parry Mode", "ParryMode", { "Auto", "PC", "Mobile" })

    addSection(combatTab, "Skill Check")
    addToggle(combatTab, "Auto Skill Check", "AutoSkillCheck")
    addCycle(combatTab, "Skill Check Mode", "AutoSkillCheckMode", { "Great", "Legit", "Good" })
    addToggle(combatTab, "Auto Bear Trap Escape", "AutoBearTrapEscape")
    addToggle(combatTab, "Debug Skill Check", "SkillCheckDebug")

    addSection(playerEspTab, "Master Control")
    addToggle(playerEspTab, "ESP Master", "espEnabled")

    addSection(playerEspTab, "Players")
    addToggle(playerEspTab, "Killer Aura", "showKiller")
    addToggle(playerEspTab, "Survivor Aura", "showSurvivors")
    addToggle(playerEspTab, "Player Names", "showNames")
    addToggle(playerEspTab, "Show Distance (Players)", "showDistance")
    addToggle(playerEspTab, "Show Health", "showHealth")
    addToggle(playerEspTab, "Veil Spear Trajectory (Enemy)", "spearTrajectory")
    addToggle(playerEspTab, "Veil Spear Trajectory (Mine)", "mySpearTrajectory")
    addToggle(playerEspTab, "Survivor Items", "showSurvivorItems")
    addToggle(playerEspTab, "Debug Item Cooldown", "ItemCdDebug")

    addSection(playerEspTab, "Chams")
    addToggle(playerEspTab, "Player Chams", "chamsEnabled")
    addStepper(playerEspTab, "Chams Opacity", "chamsOpacity", 10, 90, "%", 5)

    addSection(playerEspTab, "Info & Alerts")
    addToggle(playerEspTab, "Killer Info Card", "killerInfoCard")
    addToggle(playerEspTab, "Killer Skill Alert", "killerSkillAlert")

    addSection(worldEspTab, "Objectives")
    addToggle(worldEspTab, "Generator Aura", "showGens")
    addToggle(worldEspTab, "Generator Progress", "showGenProg")
    addToggle(worldEspTab, "Exit Aura", "showExits")
    addToggle(worldEspTab, "Exit Progress", "showExitProg")
    addToggle(worldEspTab, "Hatch Aura", "showHatch")
    addToggle(worldEspTab, "Gift Aura (Christmas)", "showGifts")

    addSection(worldEspTab, "Map Objects")
    addToggle(worldEspTab, "Window Aura", "showWindows")
    addToggle(worldEspTab, "Pallet Aura", "showPallets")
    addToggle(worldEspTab, "Hook Aura", "showHooks")
    addToggle(worldEspTab, "Zombie Aura", "showZombies")
    addToggle(worldEspTab, "Trap Aura", "showTraps")

addSection(aimbotTab, "Gun Helpers")
addToggle(aimbotTab, "Gun Silent Aim (Twist of Fate)", "gunAimbot")
addCycle(aimbotTab, "Aimbot Mode", "gunAimbotMode", { "Auto", "Hold", "Toggle" })
addCycle(aimbotTab, "Aimbot Key", "gunAimbotKey", { "E", "Q", "R", "F", "G", "V", "C", "X" })
addStepper(aimbotTab, "Aimbot FOV", "gunAimbotFOV", 40, 400, " px", 10)
addStepper(aimbotTab, "Aimbot Smooth", "gunAimbotSmooth", 0.05, 1.0, "", 0.05)
addCycle(aimbotTab, "Aim Part", "gunAimbotPart", { "Head", "Torso" })
addToggle(aimbotTab, "Team Check", "gunAimbotTeamCheck")
addToggle(aimbotTab, "Visible Only", "gunAimbotWallCheck")
addStepper(aimbotTab, "Prediction", "gunAimbotPrediction", 0, 0.5, "s", 0.02)

addSection(aimbotTab, "Visuals")
addToggle(aimbotTab, "FOV Circle", "showFOVCircle")
addToggle(aimbotTab, "Crosshair", "showCrosshair")
addStepper(aimbotTab, "Crosshair Size", "crosshairSize", 2, 16, " px", 1)
addStepper(aimbotTab, "Crosshair Gap", "crosshairGap", 0, 12, " px", 1)

addSection(aimbotTab, "Killer Lunge Lock (Universal)")
addToggle(aimbotTab, "Lunge Lock", "lungeLock")
addStepper(aimbotTab, "Lock Range", "lungeLockRange", 8, 40, " st", 2)
addToggle(aimbotTab, "Visible Only (Wall Check)", "lungeLockVisible")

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
                mainScale.Scale = BASE_SCALE
                FX.assemble()
            end)
        end
    end

    mainScale.Scale = BASE_SCALE
    FX.ready = true
    FX.assemble()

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

    local function rawPressSkillCheck(isTrap)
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

    local function skillLog(...)
        if not Settings.SkillCheckDebug or not App.debugLog then return end
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
        App.debugLog(table.concat(parts, " "))
    end

    local guardUntil, savedPlatform, savedGuis = 0, nil, {}

    local function restoreMobileUI()
        if LocalPlayer:GetAttribute("platform") ~= savedPlatform then
            skillLog("platform diubah game jadi", LocalPlayer:GetAttribute("platform"))
            LocalPlayer:SetAttribute("platform", savedPlatform)
        end
        for guiObj, enabled in pairs(savedGuis) do
            if guiObj.Parent and guiObj.Enabled ~= enabled then
                skillLog("UI", guiObj.Name, "diubah game, dikembalikan")
                guiObj.Enabled = enabled
            end
        end
    end

    track(RunService.Heartbeat:Connect(function()
        if tick() < guardUntil then pcall(restoreMobileUI) end
    end))

    -- Sprint: game mengirim Remotes.Chase.Runevent (true = lari, false = jalan)
    local shared = (type(getgenv) == "function" and getgenv()) or _G
    local remoteFolder = ReplicatedStorage:FindFirstChild("Remotes")
    local chase = remoteFolder and remoteFolder:FindFirstChild("Chase")
    local runEvent = chase and chase:FindFirstChild("Runevent")
    shared.__ATDRunEvent = runEvent

    if runEvent and not shared.__ATDSprintHooked
        and type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
        pcall(function()
            local wrap = type(newcclosure) == "function" and newcclosure or function(f) return f end
            local original
            original = hookmetamethod(game, "__namecall", wrap(function(self, ...)
                if self == shared.__ATDRunEvent and getnamecallmethod() == "FireServer"
                    and not (type(checkcaller) == "function" and checkcaller()) then
                    local value = ...
                    -- "false" sesaat setelah skill check dianggap putus, bukan pilihan pemain
                    if value == true or os.clock() > (shared.__ATDSprintGuard or 0) then
                        shared.__ATDSprinting = value == true
                    end
                end
                return original(self, ...)
            end))
            shared.__ATDSprintHooked = true
        end)
    end

    local sprintCheckId = 0
    local function keepSprint()
        if not shared.__ATDSprinting or not runEvent then return end
        shared.__ATDSprintGuard = os.clock() + 1.5
        sprintCheckId = sprintCheckId + 1
        local id = sprintCheckId
        for _, delayTime in ipairs({ 0.35, 0.9 }) do
            task.delay(delayTime, function()
                if id ~= sprintCheckId or App.destroyed or not shared.__ATDSprinting then return end
                pcall(function() runEvent:FireServer(true) end)
                skillLog("sprint dikirim ulang")
            end)
        end
    end

    local function pressSkillCheckInput(isTrap)
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local onTouch = pg ~= nil and UserInputService.TouchEnabled
        if onTouch and tick() >= guardUntil then
            savedPlatform = LocalPlayer:GetAttribute("platform")
            savedGuis = {}
            for _, child in ipairs(pg:GetChildren()) do
                local n = child.Name:lower()
                if child:IsA("ScreenGui") and (n:find("^survivor") or n:find("prompts$")) then
                    savedGuis[child] = child.Enabled
                end
            end
        end
        if onTouch then guardUntil = tick() + 1.5 end

        if not isTrap then keepSprint() end
        rawPressSkillCheck(isTrap)
        skillLog("skill check ditekan")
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
                if Settings.SkillCheckDebug and App.debugLog then App.debugLog("sinyal skill check dari server diterima") end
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
                if Settings.SkillCheckDebug and App.debugLog then App.debugLog("sinyal skill check dari server diterima") end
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

    local CIRCLE_LIFT = 0.12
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

        circleOuter = makeDashRing(sg, "Outer", 24, 242, 40, 7, 0.1)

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

        if circleOuter and circleOuter.Parent then
            local t = os.clock()
            circleOuter.Rotation = (t * 28) % 360
            if circleInner then circleInner.Rotation = -((t * 18) % 360) end
        end

        local diameter = Settings.ParryRange * 2
        circlePart.Size = Vector3.new(diameter, CIRCLE_THICKNESS, diameter)

        local rootPos = root.Position
        local origin = rootPos + Vector3.new(0, CIRCLE_RAY_UP, 0)
        local hit = workspace:Raycast(origin, Vector3.new(0, -(CIRCLE_RAY_UP + CIRCLE_RAY_DOWN), 0), circleRayParams)

        local targetPos, targetUp
        if hit then
            targetUp = hit.Normal
            targetPos = Vector3.new(rootPos.X, hit.Position.Y, rootPos.Z)
                + targetUp * (CIRCLE_LIFT + CIRCLE_THICKNESS * 0.5)

            if math.abs(targetUp.Y) > 0.001 then
                local flatY = hit.Position.Y
                    - ((targetPos.X - hit.Position.X) * targetUp.X + (targetPos.Z - hit.Position.Z) * targetUp.Z) / targetUp.Y
                targetPos = Vector3.new(targetPos.X, flatY + (CIRCLE_LIFT + CIRCLE_THICKNESS * 0.5) * targetUp.Y, targetPos.Z)
            end
        else

            local hum = character:FindFirstChildOfClass("Humanoid")
            local feet = (hum and hum.HipHeight or 2) + root.Size.Y * 0.5
            targetUp = Vector3.new(0, 1, 0)
            targetPos = rootPos - Vector3.new(0, feet - CIRCLE_LIFT, 0)
        end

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

    track(RunService.Heartbeat:Connect(function()
        if App.destroyed then return end
        pcall(updateCircle)
        if (not Settings.AutoParry) and circlePart and not Settings.DrawCircle then
            removeCircle()
        end
    end))
end)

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
                if Settings.ParryDebug then
                    print(string.format("[EVA AutoParry] parryResult: cd=%s broken=%s reset=%s owner=%s",
                        tostring(cdVal), tostring(broken), tostring(reset), tostring(owner)))
                end
                if reset == true then
                    setPlayerItemState(owner, "Parrying Dagger", 0, false)
                elseif broken == true then
                    setPlayerItemState(owner, "Parrying Dagger", 0, true)
                else

                    local n = tonumber(cdVal)
                    if n and n > 0 then
                        setPlayerItemState(owner, "Parrying Dagger", n, false)
                    end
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

    ;(function()
        local watched = setmetatable({}, { __mode = "k" })
        local lastScan = 0

        local function currentItem(plr)
            local st = V.itemCooldowns[plr]
            local name = st and st.item
            if not name or name == "" then name = plr:GetAttribute("EquippedItem") end
            return name and tostring(name) or ""
        end

        local function isUseAnim(plr, itemName, id)
            local items = ReplicatedStorage:FindFirstChild("Items")
            local roots = {}
            if items and items:FindFirstChild(itemName) then table.insert(roots, items[itemName]) end
            if plr.Character and plr.Character:FindFirstChild(itemName) then
                table.insert(roots, plr.Character[itemName])
            end
            for _, root in ipairs(roots) do
                local all = root:GetDescendants()
                table.insert(all, root)
                for _, obj in ipairs(all) do
                    local value = obj:GetAttribute("useanim")
                    if not value and obj:IsA("Animation") then
                        local n = obj.Name:lower()
                        if n:find("use") or n:find("parry") or n:find("shoot") or n:find("throw") or n:find("fire") then
                            value = obj.AnimationId
                        end
                    end
                    if value and tostring(value):match("%d+") == id then return true end
                end
            end
            return false
        end

        local function watch(plr, char)
            local hum = char:FindFirstChildOfClass("Humanoid")
            local animator = hum and hum:FindFirstChildOfClass("Animator")
            if not animator or watched[animator] then return end
            watched[animator] = true
            track(animator.AnimationPlayed:Connect(function(anim)
                local id = anim.Animation and anim.Animation.AnimationId:match("%d+")
                if not id then return end
                local itemName = currentItem(plr)
                if Settings.ItemCdDebug then
                    print(("[ItemCD] %s item=%s anim=%s nama=%s"):format(plr.Name, itemName, id, anim.Animation.Name))
                end
                local cd = ITEM_COOLDOWNS[itemName]
                if not cd or cd <= 0 or not isUseAnim(plr, itemName, id) then return end
                local st = V.itemCooldowns[plr]
                if st and st.cdUntil and st.cdUntil > tick() then return end
                setPlayerItemState(plr, itemName, cd, false)
            end))
        end

        track(RunService.Heartbeat:Connect(function()
            if App.destroyed or not Settings.showSurvivorItems or tick() - lastScan < 1 then return end
            lastScan = tick()
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and not Helpers.isKillerPlayer(plr, plr.Character) then
                    watch(plr, plr.Character)
                end
            end
        end))
    end)()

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
                        if d:IsA("Model") and ln:match("^scp%d*$") then
                            if not seen[d] then
                                seen[d] = true
                                table.insert(zombies, d)
                            end
                        elseif ln:find("hatch") or ln:find("trapdoor") then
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
                local showTag = showAura and (Settings.showNames or Settings.showDistance or Settings.showHealth) and head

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
                            if Settings.showHealth and hum then
                                local maxH = math.max(hum.MaxHealth, 1)
                                table.insert(parts, string.format("[HP %d/%d]", math.floor(math.clamp(hum.Health, 0, maxH) + 0.5), math.floor(maxH + 0.5)))
                            end
                            info.Text = table.concat(parts, " ")
                            info.TextColor3 = baseCol
                        end
                    elseif V.plrTags[plr] then
                        V.plrTags[plr].Enabled = false
                    end
                end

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
                        if st then
                            if parryCd then
                                if remCd <= 0 and not st.cdArmed then
                                    st.cdArmed = true
                                    remCd = 14
                                    st.cdUntil = tickNow + 14
                                end
                            else
                                st.cdArmed = false
                            end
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

                    if Settings.showGenProg then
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
                            info.Text = "HATCH"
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

        if Settings.showExits then
            local seen = {}
            for _, ex in ipairs(V.mapCache.exits) do
                seen[ex] = true
                ensureHighlight(V.exitHls, ex, ex, Settings.exitColor, Settings.exitColor, 0.65, 0.1)
                local part = getAdorneePart(ex)
                if Settings.showExitProg and part then
                    local pct = getGenProgress(ex)
                    local info = ensureTag(V.exitTags, ex, part, 150, 22, 3.2)
                    if info then
                        local parts = {}
                        if Settings.showExitProg and pct then
                            table.insert(parts, string.format("%d%%", math.clamp(pct, 0, 100)))
                        end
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

;(function()
    local since = 0
    track(RunService.Heartbeat:Connect(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if App.destroyed or not hum or not root
            or char:GetAttribute("Knocked") ~= true
            or char:GetAttribute("IsCarried") == true or char:GetAttribute("IsHooked") == true
            or char:GetAttribute("AC_ServerAnchor") == true
            or hum.MoveDirection.Magnitude < 0.2
            or not (root.Anchored or hum.WalkSpeed < 1 or CollectionService:HasTag(root, "doing action")) then
            since = 0
            return
        end
        if since == 0 then
            since = tick()
        elseif tick() - since >= 0.8 then
            since = 0
            _G["_fAstParryActiveUntil"] = 0
            CollectionService:RemoveTag(root, "doing action")
            root.Anchored = false
            hum.AutoRotate = true
            if hum.WalkSpeed < 1 then hum.WalkSpeed = 4 end
        end
    end))
end)()

track(RunService.RenderStepped:Connect(function()
    if App.destroyed then return end
    if App.updateSkillCheck then pcall(App.updateSkillCheck) end
    if App.updateSurvivorItemPositions then pcall(App.updateSurvivorItemPositions) end
end))

;(function()
    local box = Instance.new("TextLabel")
    box.Name = "SkillDebug"
    box.AnchorPoint = Vector2.new(1, 0)
    box.Position = UDim2.new(1, -8, 0, 60)
    box.Size = UDim2.fromOffset(330, 170)
    box.BackgroundColor3 = Color3.new(0, 0, 0)
    box.BackgroundTransparency = 0.3
    box.BorderSizePixel = 0
    box.Font = Enum.Font.Code
    box.TextSize = 10
    box.TextColor3 = Color3.new(1, 1, 1)
    box.TextWrapped = true
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextYAlignment = Enum.TextYAlignment.Bottom
    box.ClipsDescendants = true
    box.Visible = false
    box.ZIndex = 50
    box.Parent = gui

    local lines = {}
    App.debugLog = function(msg)
        table.insert(lines, os.date("%S") .. "s " .. msg)
        while #lines > 12 do table.remove(lines, 1) end
        box.Text = table.concat(lines, "\n")
    end

    local wasOn, wasOpen = false, false
    track(RunService.Heartbeat:Connect(function()
        local on = not App.destroyed and Settings.SkillCheckDebug == true
        box.Visible = on
        if not on then
            wasOn = false
            return
        end
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if not pg then return end

        if not wasOn then
            wasOn = true
            App.debugLog("auto=" .. tostring(Settings.AutoSkillCheck)
                .. " touch=" .. tostring(UserInputService.TouchEnabled)
                .. " VIM=" .. tostring(VirtualInputManager ~= nil))
            App.debugLog("firesignal=" .. type(firesignal) .. " getconnections=" .. type(getconnections))
            local mob = pg:FindFirstChild("Survivor-mob")
            local controls = mob and mob:FindFirstChild("Controls")
            local names = {}
            for _, child in ipairs(controls and controls:GetChildren() or {}) do
                if child:IsA("GuiButton") then table.insert(names, child.Name) end
            end
            App.debugLog("tombol mobile: " .. (#names > 0 and table.concat(names, ",") or "tidak ada"))
        end

        local sc = pg:FindFirstChild("SkillCheckPromptGui") or pg:FindFirstChild("SkillCheckPromptGui-con")
        local frame = sc and sc:FindFirstChild("Check")
        local open = frame ~= nil and frame.Visible
        if open ~= wasOpen then
            wasOpen = open
            App.debugLog(open and ("skill check MUNCUL di " .. sc.Name) or "skill check hilang")
        end
    end))
end)()

;(function()
    local COLOR = Color3.fromRGB(255, 70, 90)
    local MAX_HIGHLIGHTS = 8
    local marks = {}
    local lastUpdate, lastSearch = 0, 0

    local function remove(gift)
        local m = marks[gift]
        if m then
            m.tag:Destroy()
            m.highlight:Destroy()
            marks[gift] = nil
        end
    end

    local found = {}

    -- cari semua model "Gift" di mana pun, dipindai ulang tiap 3 detik
    local function findGifts(now)
        if now - lastSearch >= 3 then
            lastSearch = now
            found = {}
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj.Name == "Gift" and (obj:IsA("Model") or obj:IsA("BasePart"))
                    and not obj:FindFirstAncestor("Gift") then
                    table.insert(found, obj)
                end
            end
        end
        return found
    end

    local function create(gift, part)
        local tag = Instance.new("BillboardGui")
        tag.Name = "GiftTag"
        tag.Adornee = part
        tag.AlwaysOnTop = true
        tag.Size = UDim2.fromOffset(110, 18)
        tag.StudsOffset = Vector3.new(0, 2.5, 0)
        tag.Parent = espFolder

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.TextSize = 11
        label.TextColor3 = COLOR
        label.TextStrokeTransparency = 0.2
        label.Parent = tag

        local highlight = Instance.new("Highlight")
        highlight.Adornee = gift
        highlight.FillColor = COLOR
        highlight.OutlineColor = COLOR
        highlight.FillTransparency = 0.6
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Enabled = false
        highlight.Parent = espFolder

        marks[gift] = { tag = tag, label = label, highlight = highlight }
        return marks[gift]
    end

    track(RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now - lastUpdate < 0.2 then return end
        lastUpdate = now

        local list = {}
        local gifts = not App.destroyed and Settings.showGifts and findGifts(now)
        if gifts then
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            for _, gift in ipairs(gifts) do
                local part = gift:IsDescendantOf(workspace) and (gift:IsA("BasePart") and gift
                    or (gift:IsA("Model") and (gift.PrimaryPart or gift:FindFirstChildWhichIsA("BasePart", true))))
                if part then
                    local dist = root and (part.Position - root.Position).Magnitude or 0
                    table.insert(list, { gift = gift, part = part, dist = dist })
                end
            end
        end
        table.sort(list, function(x, y) return x.dist < y.dist end)

        local seen = {}
        for i, item in ipairs(list) do
            seen[item.gift] = true
            local m = marks[item.gift] or create(item.gift, item.part)
            m.tag.Adornee = item.part
            m.label.Text = ("Gift [%d st]"):format(math.floor(item.dist))
            m.highlight.Enabled = i <= MAX_HIGHLIGHTS
        end
        for gift in pairs(marks) do
            if not seen[gift] then remove(gift) end
        end
    end))
end)()

pcall(function()
    local Camera = workspace.CurrentCamera
    local UIS = UserInputService

    local AimState = {
        toggled = false,
        lastAbilityFire = {},
        grabUntil = 0,
    }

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
        if not (tchar and part and pos) then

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

    local GENV = (type(getgenv) == "function" and getgenv()) or _G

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
                    local handler = GENV.EVA_GunAimHandler
                    if handler then
                        local ok, dir, pos = pcall(handler)
                        if ok and typeof(dir) == "Vector3" and dir.Magnitude > 0.01 and dir == dir then
                            if typeof(a) == "CFrame" and typeof(pos) == "Vector3" then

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
        print(string.format("[EVA Aimbot] Twist of Fate aim hook: %s", tofHooked and "aktif" or "tidak ditemukan"))
    end)

    track(UIS.InputBegan:Connect(function(input, gp)
        if gp then return end
        if Settings.gunAimbotMode == "Toggle" then
            if input.KeyCode == getKey(Settings.gunAimbotKey, Enum.KeyCode.E) then
                AimState.toggled = not AimState.toggled
            end
        end
    end))

    local function isAimKeyDown()
        if Settings.gunAimbotMode == "Auto" then return false end
        if Settings.gunAimbotMode == "Toggle" then return AimState.toggled end
        return UIS:IsKeyDown(getKey(Settings.gunAimbotKey, Enum.KeyCode.E))
    end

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

    local CAMERA_BIND = "EVA_AimbotCamera"
    local function cameraStep()
        if App.destroyed then return end
        local char = LocalPlayer.Character
        local cam = workspace.CurrentCamera
        if not char or not cam then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")

        local camAim = Settings.gunAimbot and gunAimActive(char) and tofHooked == false
        if camAim then
            local target = findBestTarget(
                Settings.gunAimbotFOV, Settings.gunAimbotPart, Settings.gunAimbotWallCheck, "auto")
            if target then
                aimAt(predictPosition(target.part, Settings.gunAimbotPrediction), Settings.gunAimbotSmooth)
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

    table.insert(App.cleanupCallbacks, function()
        pcall(function() RunService:UnbindFromRenderStep(CAMERA_BIND) end)
        GENV.EVA_GunAimHandler = nil
    end)

    table.insert(App.cleanupCallbacks, function()
        pcall(function() fovFrame:Destroy() end)
        pcall(function() crossFrame:Destroy() end)
    end)

    App.settingCallbacks["showFOVCircle"] = function() refreshVisuals() end
    App.settingCallbacks["showCrosshair"] = function() refreshVisuals() end
    App.settingCallbacks["gunAimbot"] = function(on)
        if not on then AimState.toggled = false end
        refreshVisuals()
    end
end)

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

    local function rayClear(ignore, origin, targetPos)
        local vec = targetPos - origin
        if vec.Magnitude <= 1.2 then return true end
        local filter = { table.unpack(ignore) }
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.IgnoreWater = true
        for _ = 1, 8 do
            rp.FilterDescendantsInstances = filter
            local hit = workspace:Raycast(origin, vec, rp)
            if not hit or not hit.Instance then return true end
            local inst = hit.Instance
            local passable = (not inst.CanCollide) or inst.Transparency >= 0.9
            if not passable then
                local model = inst:FindFirstAncestorOfClass("Model")
                if model and model:FindFirstChildOfClass("Humanoid") then passable = true end
            end
            if not passable then return false end
            filter[#filter + 1] = inst
            origin = hit.Position
            vec = targetPos - origin
            if vec.Magnitude <= 1.2 then return true end
        end
        return false
    end

    local function lineClear(myChar, targetChar, fromPos, toPos)
        if Settings.lungeLockVisible == false then return true end
        local origin = fromPos + Vector3.new(0, 1.5, 0)
        local ignore = { myChar, targetChar }
        return rayClear(ignore, origin, toPos + Vector3.new(0, 1, 0))
            or rayClear(ignore, origin, toPos + Vector3.new(0, 2.2, 0))
            or rayClear(ignore, origin, toPos + Vector3.new(0, -1.5, 0))
    end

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
                if d.Magnitude <= range + 6 and d.Magnitude > 0.2 and camFlat:Dot(d.Unit) >= -0.15
                    and lineClear(char, lockTarget.Parent, root.Position, lockTarget.Position) then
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

pcall(function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "EVA_SpearTrajectory"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 40
    gui.Parent = GuiParent

    local pool, used = {}, 0
    local function getLine()
        used = used + 1
        local f = pool[used]
        if not f then
            f = Instance.new("Frame")
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.BorderSizePixel = 0
            f.Parent = gui
            pool[used] = f
        end
        f.Visible = true
        return f
    end

    local CHARGE_IDS = { "77303734522729", "87436543050891", "79809716042968", "122765810542358",
        "101443662521580", "127622545856523", "124191224140066", "113533654376452" }
    local READY_IDS = { "84404617799721", "129669521834246" }

    local function isVeilKiller(plr, char)
        if char:GetAttribute("Veil") == true then return true end
        local keys = { char:GetAttribute("MorphedKiller"), char:GetAttribute("RankedMorphedKiller"),
            plr:GetAttribute("SelectedKiller"), plr:GetAttribute("RoundKiller"), plr:GetAttribute("RankedKiller") }
        for _, v in ipairs(keys) do
            if v == "Veil" then return true end
        end
        return char:FindFirstChild("Spear") ~= nil or char:GetAttribute("spearmode") ~= nil
    end

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater = true

    local chargeStart = {}
    local points, redFlag, aimingFlag = nil, false, false
    local lastCompute, lastFly = 0, 0
    local highlights = {}

    local function readCamLook(char, head, root)
        local v = char:GetAttribute("CamLook")
        if typeof(v) == "Vector3" and v.Magnitude > 0.01 then return v.Unit end
        if type(v) == "string" then
            local a, b, c = v:match("([^,%s]+)[,%s]+([^,%s]+)[,%s]+([^,%s]+)")
            a, b, c = tonumber(a), tonumber(b), tonumber(c)
            if a and b and c then
                local vec = Vector3.new(a, b, c)
                if vec.Magnitude > 0.01 then return vec.Unit end
            end
        end
        if head then return head.CFrame.LookVector end
        if root then return root.CFrame.LookVector end
    end

    local function compute()
        points = nil
        local me = LocalPlayer.Character
        local myRoot = me and me:FindFirstChild("HumanoidRootPart")
        if not myRoot or Helpers.isLocalKiller() then return end
        local now = tick()
        local found, isAim
        for _, plr in ipairs(Players:GetPlayers()) do
            local char = plr ~= LocalPlayer and plr.Character
            if char and Helpers.isKillerPlayer(plr, char) and isVeilKiller(plr, char) then
                local root = char:FindFirstChild("HumanoidRootPart")
                if root and (root.Position - myRoot.Position).Magnitude <= 145 then
                    local aim = char:GetAttribute("spearmode") == true or char:GetAttribute("VeilSpearCharging") == true
                        or char:GetAttribute("Aiming") == true or char:GetAttribute("Charging") == true
                        or char:GetAttribute("SpearAim") == true
                    local charging, ready = false, false
                    if not aim then
                        local hum = char:FindFirstChildOfClass("Humanoid")
                        local animator = hum and hum:FindFirstChildOfClass("Animator")
                        if animator then
                            for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                local nm = ((tr.Animation and tr.Animation.Name) or tr.Name or ""):lower()
                                local id = tr.Animation and tostring(tr.Animation.AnimationId) or ""
                                local hit = nm:find("charge") or nm:find("power") or nm:find("spearthrow")
                                if not hit then
                                    for _, k in ipairs(CHARGE_IDS) do if id:find(k) then hit = true break end end
                                end
                                if hit then charging = true break end
                                for _, k in ipairs(READY_IDS) do if id:find(k) then ready = true end end
                            end
                        end
                    end
                    if aim or charging or ready then
                        found, isAim = char, (aim or charging)
                        break
                    else
                        chargeStart[char] = nil
                    end
                end
            end
        end
        if not found then return end
        if isAim then
            chargeStart[found] = chargeStart[found] or now
        else
            chargeStart[found] = nil
        end
        local head = found:FindFirstChild("Head")
        local root = found:FindFirstChild("HumanoidRootPart")
        local startPos = head and head.Position or (root and root.Position + Vector3.new(0, 1.5, 0))
        local dir = startPos and readCamLook(found, head, root)
        if not (startPos and dir) then return end
        local held = chargeStart[found] and (now - chargeStart[found]) or 1
        local speed = isAim and math.clamp(math.max(0.4, held) * 165, 66, 165) or 165
        local g = -98.1
        local pos = startPos + dir * 3
        local pts = { pos }
        local vel = dir * speed
        local filter = { found }
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then filter[#filter + 1] = p.Character end
        end
        rayParams.FilterDescendantsInstances = filter
        local dt = 0.085
        for _ = 1, 16 do
            local nv = vel + Vector3.new(0, g * dt, 0)
            local nxt = pos + vel * dt + Vector3.new(0, 0.5 * g * dt * dt, 0)
            local hit = workspace:Raycast(pos, nxt - pos, rayParams)
            if hit then
                local inst = hit.Instance
                if inst and inst ~= workspace.Terrain and (inst.Name == "Plant" or (inst.Transparency >= 0.05 and not inst:HasTag("TrueInvis"))) then
                    filter[#filter + 1] = inst
                    rayParams.FilterDescendantsInstances = filter
                    hit = workspace:Raycast(pos, nxt - pos, rayParams)
                end
                if hit then pts[#pts + 1] = hit.Position break end
            end
            pts[#pts + 1] = nxt
            pos = nxt
            vel = nv
        end
        local danger = false
        for _, p in ipairs(pts) do
            if (p - myRoot.Position).Magnitude <= 6.5 then danger = true break end
        end
        points, redFlag, aimingFlag = pts, danger, isAim
    end

    local function scanFlying()
        for _, m in ipairs(workspace:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("VeilSpearPhase") == "flight" and not m:FindFirstChild("EVA_FlyingSpearHL") then
                local h = Instance.new("Highlight")
                h.Name = "EVA_FlyingSpearHL"
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.FillColor = Color3.fromRGB(255, 45, 75)
                h.OutlineColor = Color3.fromRGB(255, 230, 100)
                h.FillTransparency = 0.25
                h.OutlineTransparency = 0
                h.Adornee = m
                h.Parent = m
                highlights[#highlights + 1] = h
            end
        end
    end

    local function clearAll()
        points = nil
        for i = 1, #pool do pool[i].Visible = false end
        for _, h in ipairs(highlights) do pcall(function() h:Destroy() end) end
        highlights = {}
    end

    local minePoints = nil
    local aimStartedAt = 0
    local lastMineAim = 0
    local mineRay = RaycastParams.new()
    mineRay.FilterType = Enum.RaycastFilterType.Exclude
    mineRay.IgnoreWater = true

    local function computeMine()
        minePoints = nil
        local char = LocalPlayer.Character
        local cam = workspace.CurrentCamera
        if not char or not cam or not Helpers.isLocalKiller() or not isVeilKiller(LocalPlayer, char) then
            aimStartedAt = 0
            return
        end
        local UIS = game:GetService("UserInputService")
        local spearMode = char:GetAttribute("spearmode") == true
        local aiming = spearMode or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            or UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.C)
            or char:GetAttribute("Aiming") == true or char:GetAttribute("Charging") == true
            or char:GetAttribute("SpearAim") == true
        if not aiming then aimStartedAt = 0 return end
        local now = tick()
        if aimStartedAt == 0 then aimStartedAt = now end
        local origin = cam.CFrame.Position
        local dir = cam.CFrame.LookVector
        local speed = math.clamp(math.max(0.4, now - aimStartedAt) * 165, 66, 165)
        local g = -98.1
        local pos = origin + dir * 3
        local pts = { pos }
        local vel = dir * speed
        local filter = { char }
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character and p.Character ~= char then filter[#filter + 1] = p.Character end
        end
        mineRay.FilterDescendantsInstances = filter
        local dt = 0.06
        for _ = 1, 20 do
            local nv = vel + Vector3.new(0, g * dt, 0)
            local nxt = pos + vel * dt + Vector3.new(0, 0.5 * g * dt * dt, 0)
            local hit = workspace:Raycast(pos, nxt - pos, mineRay)
            if hit then pts[#pts + 1] = hit.Position break end
            pts[#pts + 1] = nxt
            pos = nxt
            vel = nv
        end
        minePoints = pts
    end

    local function drawPoly(cam, pts, col, alpha, thick)
        for i = 1, #pts - 1 do
            local a = cam:WorldToViewportPoint(pts[i])
            local b = cam:WorldToViewportPoint(pts[i + 1])
            if a.Z > 0 and b.Z > 0 then
                local pa, pb = Vector2.new(a.X, a.Y), Vector2.new(b.X, b.Y)
                local delta = pb - pa
                local len = delta.Magnitude
                if len > 1 then
                    local f = getLine()
                    f.Size = UDim2.fromOffset(len, thick)
                    f.Position = UDim2.fromOffset((pa.X + pb.X) / 2, (pa.Y + pb.Y) / 2)
                    f.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                    f.BackgroundColor3 = col
                    f.BackgroundTransparency = alpha
                end
            end
        end
    end

    track(RunService.RenderStepped:Connect(function()
        if App.destroyed then return end
        if not Settings.spearTrajectory and not Settings.mySpearTrajectory then
            if used > 0 or #highlights > 0 or points or minePoints then clearAll(); used = 0; minePoints = nil end
            return
        end
        local now = tick()
        if now - lastCompute >= 0.06 then
            lastCompute = now
            if Settings.spearTrajectory then pcall(compute) else points = nil end
            if Settings.mySpearTrajectory then pcall(computeMine) else minePoints = nil end
        end
        if Settings.spearTrajectory and now - lastFly >= 0.15 then
            lastFly = now
            pcall(scanFlying)
        end
        used = 0
        local cam = workspace.CurrentCamera
        if cam then
            if Settings.spearTrajectory and points then
                local col = redFlag and Color3.fromRGB(255, 0, 45) or (aimingFlag and Color3.fromRGB(255, 35, 35) or Color3.fromRGB(255, 95, 55))
                drawPoly(cam, points, col, redFlag and 0.15 or 0.35, redFlag and 4 or 3)
            end
            if Settings.mySpearTrajectory and minePoints then
                drawPoly(cam, minePoints, Color3.fromRGB(60, 235, 255), 0.25, 3)
            end
        end
        for i = used + 1, #pool do pool[i].Visible = false end
    end))

    App.settingCallbacks["spearTrajectory"] = function(on)
        if not on then points = nil; for _, h in ipairs(highlights) do pcall(function() h:Destroy() end) end; highlights = {} end
    end
    App.settingCallbacks["mySpearTrajectory"] = function(on)
        if not on then minePoints = nil end
    end
    table.insert(App.cleanupCallbacks, function()
        clearAll()
        pcall(function() gui:Destroy() end)
    end)
end)

pcall(function()
    local N = LocalPlayer
    local o = Players
    local J = game:GetService("ReplicatedStorage")
    local R = game:GetService("CollectionService")
    local A = RunService
    local c = App.connections
    local PF = nil

    local extraI = {}
    local I = setmetatable({}, {
        __index = function(_, k)
            if k == "AutoParry" then return Settings.AutoParry end
            if k == "ParryPlatformPreset" then return Settings.ParryMode end
            if k == "ParrySpeed" then return Settings.ParrySpeed end
            if k == "ParryMaxRange" then return Settings.ParryRange end
            if k == "ParryVFX" or k == "KillerAttackWarning" or k == "KillerFacingLine"
                or k == "ParryCircle" or k == "CustomRedStain" then return false end
            return extraI[k]
        end,
        __newindex = function(_, k, v) extraI[k] = v end,
    })

    local function t(p)
        if not p then return false end
        local ok, r = pcall(Helpers.isKillerPlayer, p, p.Character)
        return ok and r == true
    end
    local function a()
        local ok, r = pcall(Helpers.isMobile)
        return ok and r == true
    end

    local fcCache, fcAt = nil, 0
    local function Fc()
        local now = tick()
        if fcCache ~= nil and now - fcAt < 0.25 then return fcCache end
        fcAt = now
        if not workspace:FindFirstChild("Map") and not workspace:FindFirstChild("GameMap") then
            fcCache = true return true
        end
        local ch = N.Character
        if ch and ch.PrimaryPart and ch.PrimaryPart.Position.Y > 500 then fcCache = true return true end
        local team = N.Team and N.Team.Name:lower() or ""
        if team:find("lobby") then fcCache = true return true end
        fcCache = false
        return false
    end

local function bF(j, u, Y, F) if not j or not j["Parent"] then
  return
end
local d = u or .0015
local e ={j}
local S = 1
local f = os["clock"]() local y = 0
while S > 0 do
  if F and not F() then
    return
  end
  local j = e[S] e[S] = nil S = S - 1
  if j and j["Parent"] then
    if(os["clock"]() - f) >= d then
      task["wait"]() f = os["clock"]() if F and not F() then
        return
      end
    end
    local u, V = pcall(j["GetChildren"], j) if u and V then
      for j = 1,#V, 1 do
        local u = V[j]
        if u and u["Parent"] then
          y = y + 1
          local j = Y(u) if j ~= true then
            S = S + 1 e[S] = u
          end
          if y % 64 == 0 or(os["clock"]() - f) >= d then
            task["wait"]() f = os["clock"]() if F and not F() then
              return
            end
          end
        end
      end
    end
  end
end
end

local lc ={}
local rc ={}
local wc = nil
local Qc = nil
local pc, Hc, Tc, ac do
  ((function() local j = 0
  local u = 0
  local Y = false
  local F = 14.5
  local d = 8.6
  local e ={["74968262036854"] = true;["82666958311998"] = true;["106987488279654"] = true;["83333467665074"] = true,["81642897917718"] = true;["113691709436161"] = true;["109162624866997"] = true,["101636125032002"] = true;["77081789642514"] = true;["121216847022485"] = true;["75618342544502"] = true;["79310600168078"] = true,["81963230963908"] = true;["80411309607666"] = true,["133963973694098"] = true;["95934119190708"] = true;["111920872708571"] = true;["138720291317243"] = true,["130593238885843"] = true,["106871536134254"] = true}
  local S ={["127417297154354"] = true;["93902163029544"] = true,["84926129581106"] = true;["113255068724446"] = true,["117042998468241"] = true;["129918027564423"] = true;["135002183282873"] = true;["105374834496520"] = true;["115244153053858"] = true,["129626174716003"] = true;["125430111937587"] = true}
  local f ={["104540716539347"] = true,["81877269249538"] = true,["72040251463655"] = true;["132475036202731"] = true;["134450878841800"] = true;["110719912556676"] = true,["93916891177609"] = true;["121332705762895"] = true;["111799506306582"] = true;["124523170794306"] = true,["113567188990502"] = true,["139621694019802"] = true;["78196404793645"] = true,["132493859298130"] = true,["73426590603915"] = true,["136820376940910"] = true,["111092602501258"] = true;["75613723058031"] = true,["97354662952727"] = true;["104895412089202"] = true,["81198376178242"] = true,["92879219832515"] = true,["111387253672755"] = true,["127657662249554"] = true;["135181748009911"] = true,["77647134875637"] = true;["98704572602731"] = true;["72346764885778"] = true;["70835133748914"] = true;["128740017848860"] = true,["121108316060822"] = true,["79390410596403"] = true,["99210996402874"] = true;["75857500533792"] = true;["71008020992570"] = true,["88834412529932"] = true,["114434795600925"] = true,["138852510462460"] = true,["136395086944372"] = true;["140115024869914"] = true;["132260585026028"] = true,["113398768482366"] = true,["81027472539794"] = true,["103418487701964"] = true;["134871148736471"] = true;["109608977846075"] = true,["106941340933114"] = true;["120400369811459"] = true;["74430193355235"] = true,["112166042383605"] = true,["100092272524635"] = true;["129669521834246"] = true;["71001061734896"] = true;["77303734522729"] = true;["87436543050891"] = true,["79809716042968"] = true,["122765810542358"] = true,["101443662521580"] = true;["127622545856523"] = true,["84404617799721"] = true,["78832148235473"] = true,["105162876518243"] = true,["81499468767530"] = true;["128521136004279"] = true,["117070354890871"] = true;["109402730355822"] = true,["79935565590141"] = true;["117187218825161"] = true,["92362656727126"] = true;["130012819736632"] = true;["102055678391920"] = true;["133881825716964"] = true;["136365031119137"] = true;["85030641905220"] = true;["121637008812444"] = true;["137795837089724"] = true;["73923929500477"] = true;["92115952589709"] = true;["96839438835309"] = true} task["spawn"](function() pcall(function() local j = J:FindFirstChild("Modules") and J["Modules"]:FindFirstChild("Killers") local u = j and j:FindFirstChild("SwingVisuals") if u and u:IsA("ModuleScript") then
    local j = require(u) if type(j) == "table" and(type(j["attach"]) == "function" and not j["_fAstParryHooked"]) then
      j["_fAstParryHooked"] = true
      local u = j["attach"] j["attach"] = function(j, Y, ...) if type(Y) == "table" and type(Y["animations"]) == "table" then
        for j in pairs(Y["animations"]) do
          local u =(tostring(j)):match("%d+") if u and not f[u] then
            lc[u] = true
          end
        end
      end
      return u(j, Y, ...)
    end
  end
end
local Y = J:FindFirstChild("Killers") and J["Killers"]:FindFirstChild("Moves") if Y and Y:IsA("ModuleScript") then
  local j, u = pcall(require, Y) if j and type(u) == "table" then
    for j, u in pairs(u) do
      if type(u) == "table" then
        for j, u in pairs(u) do
          local Y =(tostring(u)):match("%d+") if Y then
            f[Y] = true
          end
        end
      end
    end
  end
end
end
)
end
) local y = setmetatable({},{["__mode"] = "k"}) local
function V(j) if not j then
  return
end
local u = j:FindFirstChild("Animations") if not u or not u:IsA("ModuleScript") or y[u] then
  return
end
y[u] = true pcall(function() local j, Y = pcall(require, u) if not j or type(Y) ~= "table" then
  return
end
local
function F(j) if type(j) ~= "table" then
  return
end
for j, u in pairs(j) do
  if type(u) == "string" then
    local Y = u:match("%d+") if Y then
      local u =(tostring(j)):lower() if u:find("lungehold", 1, true) or u:find("hold", 1, true) or u:find("wipe", 1, true) or u:find("stun", 1, true) or u:find("wallhit", 1, true) or u:find("vault", 1, true) or u:find("break", 1, true) or u:find("pick", 1, true) or u:find("carry", 1, true) or u:find("drop", 1, true) or u:find("hook", 1, true) or u:find("move", 1, true) or u:find("ability", 1, true) or u:find("power", 1, true) or u:find("charge", 1, true) or u:find("frenzy", 1, true) or u:find("spear", 1, true) or u:find("throw", 1, true) or u:find("aim", 1, true) or u:find("flask", 1, true) or u:find("idle", 1, true) or u:find("walk", 1, true) or u:find("run", 1, true) or u:find("done", 1, true) then
        f[Y] = true lc[Y] = nil
      elseif((u:sub(1, 6) == "attack" or u:find("swing", 1, true) or u:find("slash", 1, true) or u:find("stab", 1, true) or u:find("strike", 1, true) or u:find("melee", 1, true) or u:find("cane", 1, true))) and(not u:find("vm", 1, true) and(Y ~= "100014992013740" and not f[Y])) then
        lc[Y] = true
      end
    end
  end
end
end
F(Y["animations"])
end
)
end
local K = nil
local g = 0
local U = setmetatable({},{["__mode"] = "k"}) local n = setmetatable({},{["__mode"] = "k"}) local Z = setmetatable({},{["__mode"] = "k"}) local G = setmetatable({},{["__mode"] = "k"}) local D = nil
local x = nil
local s = 0
local
function L() s = s + 1
if D then
  pcall(function() D:Disconnect()
end
) D = nil
end
if x then
  pcall(function() x:Disconnect()
end
) x = nil
end
end
local
function h(j, u, Y, F, d, e, S, f) if not u or not u["Parent"] then
  return
end
local y = F and Vector3["new"](F["X"], 0, F["Z"]) or Vector3["zero"]
if y["Magnitude"] < .01 then
  return
end
local V = y["Unit"] L() s = s + 1
local o = s
local K = tick() local g = math["clamp"](S or .72, .35, .85) _G["_fAstParryActiveUntil"] = K + g
local U =(j and j:GetAttribute("ParryLands")) or 0
local n =((Y and Y["Parent"])) and Y["Health"] or 100
if Y and Y["Parent"] then
  Y["AutoRotate"] = false
end
if not PF then
  pcall(function() local j = J:FindFirstChild("Modules") local u = j and j:FindFirstChild("Survivors") local Y = u and u:FindFirstChild("SurvivorFacing") if Y then
    PF = require(Y)
  end
end
)
end
local
function Z() if not u or not u["Parent"] then
  return false
end
local j = V
local Y =(d and(d["Parent"] and d)) or _G["_fAstParryTargetRoot"]
if Y and Y["Parent"] then
  local F = Y["Position"] - u["Position"]
  local d = Vector3["new"](F["X"], 0, F["Z"]) if d["Magnitude"] > .1 then
    j = d["Unit"] V = j
  end
end
if PF and PF["request"] then
  pcall(PF["request"], u, j)
end
local F = u["CFrame"]["LookVector"]
local e = Vector3["new"](F["X"], 0, F["Z"]) if e["Magnitude"] < .01 or e["Unit"]:Dot(j) < .9985 then
  local Y = CFrame["lookAt"](u["Position"], u["Position"] + j) if f then
    u["CFrame"] = u["CFrame"]:Lerp(Y, .45)
  else
    u["CFrame"] = Y
  end
end
return true
end
Z() local
function G(F, d, S) if s ~= o then
  return
end
L() _G["_fAstParryActiveUntil"] = 0
if((F or d)) and(e and(u and u["Parent"])) then
  pcall(function() if e["parryTrack"] and e["parryTrack"]["IsPlaying"] then
    e["parryTrack"]:Stop(.1)
  end
  if e["slow"] and e["slow"]["Fire"] then
    e["slow"]:Fire(1, 0)
  end
  R:RemoveTag(u, "doing action")
end
)
end
if Y and(Y["Parent"] and(not S)) then
  local u = j or N["Character"]
  local F = u and u:FindFirstChild("CheckInterractable") local d = F and((F:GetAttribute("isVaulting") == true or F:GetAttribute("isSliding") == true)) if not d then
    Y["AutoRotate"] = true
  end
end
end
local
function c() if s ~= o then
  return
end
local F = tick() - K
local d = j or N["Character"]
local S = d and(((d:GetAttribute("ParryLands") or 0)) > U) local f = Y and(Y["Parent"] and(Y["Health"] < n - .5)) local y = d and((d:GetAttribute("Knocked") == true or d:GetAttribute("IsCarried") == true or d:GetAttribute("IsHooked") == true)) local V = e and(e["parryTrack"] and e["parryTrack"]["IsPlaying"]) local A = e and e["isParryResolving"] == true
local J =(not S) and((not f) and((not y) and(((F < .28) or V or A or(d and d:GetAttribute("Parrying") == true))))) if F < g and(J and(u and u["Parent"])) then
  if Y and(Y["Parent"] and Y["AutoRotate"]) then
    Y["AutoRotate"] = false
  end
  Z()
else
  G(f, S, y)
end
end
x = A["Heartbeat"]:Connect(c)
end
local W ={["onNew"] = function(j) if type(j) == "table" and rawget(j, "parryEvent") then
  K = j
end
end
;["onCanUse"] = function(j) if type(j) == "table" and rawget(j, "parryEvent") then
  K = j
end
end
;["onFaceLook"] = function(j, u, ...) local Y = _G["_fAstParryForceDir"]
if Y and((tick() -((_G["_fAstParryForceAt"] or 0))) <= .45 and(u and(u["rootPart"] and u["rootPart"]["Parent"]))) then
  local j = Vector3["new"](Y["X"], 0, Y["Z"]) if j["Magnitude"] > .01 then
    u["faceToken"] =((u["faceToken"] or 0)) + 1
    if u["faceTween"] then
      pcall(function() u["faceTween"]:Cancel()
    end
    ) u["faceTween"] = nil
  end
  h(u["character"] or N["Character"], u["rootPart"], u["humanoid"], j["Unit"], _G["_fAstParryTargetRoot"], u, math["clamp"](u["lockDuration"] or .72, .45, .85), false) return
end
end
return j(u, ...)
end
,["onParry"] = function(j, u, ...) g = tick() if type(u) == "table" and rawget(u, "parryEvent") then
  K = u
end
local Y =(type(u) == "table" and u["character"]) or N["Character"]
local F =(type(u) == "table" and u["humanoid"]) or(Y and Y:FindFirstChildOfClass("Humanoid")) local d =(type(u) == "table" and u["rootPart"]) or(Y and Y:FindFirstChild("HumanoidRootPart")) local e = _G["_fAstParryForceDir"]
local S = e and(tick() -((_G["_fAstParryForceAt"] or 0))) <= .45
if S and(d and d["Parent"]) then
  local j = Vector3["new"](e["X"], 0, e["Z"]) if j["Magnitude"] > .01 then
    local u = j["Unit"]
    if F and F["Parent"] then
      F["AutoRotate"] = false
    end
    if PF and PF["request"] then
      pcall(PF["request"], d, u)
    end
    d["CFrame"] = CFrame["lookAt"](d["Position"], d["Position"] + u)
  end
elseif F and(F["Parent"] and(Y and(not Y:GetAttribute("IsCarried") and not Y:GetAttribute("IsHooked")))) then
  F["AutoRotate"] = true
end
if I["ParryVFX"] and type(_G["_fAstSpawnParryVFX"]) == "function" then
  if Y == N["Character"] then
    task["defer"](pcall, _G["_fAstSpawnParryVFX"], Y, false)
  end
end
if type(u) == "table" then
  local j = u["cooldownToken"] task["delay"](1.6, function() if u and(u["isParryResolving"] == true and(not u["isParryOnCooldown"] and u["cooldownToken"] == j)) then
    u["isParryResolving"] = false
    if type(u["_refreshVisual"]) == "function" then
      pcall(u["_refreshVisual"], u)
    end
  end
end
)
end
local f, y = pcall(j, u, ...) L() _G["_fAstParryActiveUntil"] = 0
for _, wait in ipairs({ 0, 0.05, 0.15 }) do
  task.delay(wait, function()
    pcall(function()
      local track = type(u) == "table" and u["parryTrack"]
      if Y == N["Character"] and track and track["IsPlaying"] then
        track:AdjustSpeed(Settings.ParryAnimSpeed)
      end
    end)
  end)
end
for _, wait in ipairs({ 2.2, 3.5 }) do
  task.delay(wait, function()
    pcall(function()
      if not Y or Y ~= N["Character"] or tick() - g < wait - 0.05 then return end
      local inter = Y:FindFirstChild("CheckInterractable")
      for _, a in ipairs({ "IsCarried", "IsHooked", "Knocked", "IsStunned", "Trapped" }) do
        if Y:GetAttribute(a) == true then return end
      end
      if inter then
        for _, a in ipairs({ "isRepairing", "isHealing", "isVaulting", "isSliding", "isUnhooking", "isExiting", "isDroppingPallet" }) do
          if inter:GetAttribute(a) == true then return end
        end
      end
      local stuck = (d and R:HasTag(d, "doing action")) or (F and (F["WalkSpeed"] < 2 or not F["AutoRotate"]))
      if not stuck then return end
      if type(u) == "table" then
        if u["parryTrack"] and u["parryTrack"]["IsPlaying"] then u["parryTrack"]:Stop(.1) end
        if u["slow"] and u["slow"]["Fire"] then u["slow"]:Fire(1, 0) end
        u["isParryResolving"] = false
      end
      if d then R:RemoveTag(d, "doing action") end
      if F then F["AutoRotate"] = true end
    end)
  end)
end
pcall(function() if Y and Y == N["Character"] then
  local j = Y:FindFirstChild("CheckInterractable") local u = Y:GetAttribute("IsCarried") == true or Y:GetAttribute("IsHooked") == true or Y:GetAttribute("Knocked") == true or(j and((j:GetAttribute("isVaulting") == true or j:GetAttribute("isSliding") == true))) if not u then
    if F and F["Parent"] then
      F["AutoRotate"] = true
    end
    if d and(d["Parent"] and R:HasTag(d, "doing action")) then
      R:RemoveTag(d, "doing action")
    end
    if Y:GetAttribute("overridelookscript") == true then
      Y:SetAttribute("overridelookscript", false)
    end
  end
end
end
) if not f then
  error(y)
end
return y
end
} _G["_fAstParryHookBridge"] = W
local v = false
local
function E() if v then
  return
end
v = true pcall(function() local j = J:FindFirstChild("Modules") local u = j and j:FindFirstChild("Items") local Y = u and u:FindFirstChild("ParryingDagger") local F = Y and Y:FindFirstChild("ParryClient") if F then
  local j = require(F) if j and(type(j["new"]) == "function" and not j["_fAstParryBridgeInstalled"]) then
    j["_fAstParryBridgeInstalled"] = true j["_fAstParryNewHooked"] = true
    local u = j["new"] j["new"] = function(...) local j = u(...) local Y = _G["_fAstParryHookBridge"]
    if Y and Y["onNew"] then
      pcall(Y["onNew"], j)
    end
    return j
  end
  if type(j["CanUse"]) == "function" then
    j["_fAstParryCanUseHooked"] = true
    local u = j["CanUse"] j["CanUse"] = function(j, ...) local Y = _G["_fAstParryHookBridge"]
    if Y and Y["onCanUse"] then
      pcall(Y["onCanUse"], j)
    end
    return u(j, ...)
  end
end
if type(j["_faceLookDirection"]) == "function" then
  j["_fAstFaceHooked"] = true
  local u = j["_faceLookDirection"] j["_faceLookDirection"] = function(j, ...) local Y = _G["_fAstParryHookBridge"]
  if Y and Y["onFaceLook"] then
    return Y["onFaceLook"](u, j, ...)
  end
  return u(j, ...)
end
end
if type(j["Parry"]) == "function" then
  j["_fAstParryFnHooked"] = true
  local u = j["Parry"] j["Parry"] = function(j, ...) local Y = _G["_fAstParryHookBridge"]
  if Y and Y["onParry"] then
    return Y["onParry"](u, j, ...)
  end
  return u(j, ...)
end
end
end
end
end
)
end
_G["_fAstEnsureParryClientHook"] = E
if I["AutoParry"] then
  E()
end
local
function X(j) if j then
  if j:FindFirstChild("Parrying Dagger") then
    return true
  end
  for j, u in ipairs(j:GetChildren()) do
    if u:IsA("Tool") then
      local j = u["Name"]:lower() if j:find("parry", 1, true) or j:find("dagger", 1, true) then
        return true
      end
    end
  end
end
local u = N and N:FindFirstChild("Backpack") if u then
  if u:FindFirstChild("Parrying Dagger") then
    return true
  end
  for j, u in ipairs(u:GetChildren()) do
    if u:IsA("Tool") then
      local j = u["Name"]:lower() if j:find("parry", 1, true) or j:find("dagger", 1, true) then
        return true
      end
    end
  end
end
return false
end
local
function O() local j = N["Character"]
if K and(K["tool"] and(K["tool"]["Parent"] and((not j or K["character"] == j)))) then
  local u = K["tool"]
  if(j and u:IsDescendantOf(j)) or u:IsDescendantOf(N) then
    return K
  end
  K = nil
elseif K and(j and K["character"] ~= j) then
  K = nil
end
if not j or t(N) or not X(j) then
  return nil
end
local u = tick() if _G["_fAstPcLookupChar"] ~= j then
  _G["_fAstPcLookupChar"] = j _G["_fAstPcLookupFails"] = 0 _G["_fAstPcInputScanned"] = false _G["_fAstPcLookupAt"] = 0
end
if(u -((_G["_fAstPcLookupAt"] or 0))) < .15 then
  return nil
end
_G["_fAstPcLookupAt"] = u
if j and(type(getconnections) == "function" and(debug and type(debug["getupvalues"]) == "function")) then
  pcall(function() local u = J:FindFirstChild("Remotes") and(J["Remotes"]:FindFirstChild("Items") and(J["Remotes"]["Items"]:FindFirstChild("Parrying Dagger") and J["Remotes"]["Items"]["Parrying Dagger"]:FindFirstChild("parryResult"))) if u and u:IsA("RemoteEvent") then
    for u, Y in ipairs(getconnections(u["OnClientEvent"])) do
      local F = Y["Function"]
      if F and((type(iscclosure) ~= "function" or not iscclosure(F))) then
        local u, Y = pcall(debug["getupvalues"], F) if u and type(Y) == "table" then
          for u, Y in pairs(Y) do
            if type(Y) == "table" and(rawget(Y, "parryEvent") and(rawget(Y, "player") == N and(Y["tool"] and(Y["tool"]["Parent"] and((not j or Y["character"] == j)))))) then
              K = Y _G["_fAstPcLookupFails"] = 0
              return
            end
          end
        end
      end
    end
  end
end
) if K then
  return K
end
end
return nil
end
task["spawn"](function() task["wait"](.5) if not PF then
  pcall(function() local j = J:FindFirstChild("Modules") local u = j and j:FindFirstChild("Survivors") local Y = u and u:FindFirstChild("SurvivorFacing") if Y then
    PF = require(Y)
  end
end
)
end
pcall(O)
end
) local q = 0
local b = nil
local k = nil
local m = false
local
function z(j) if K and(K["tool"] and K["tool"]["Parent"]) then
  local u = K["tool"]
  if j and u:IsDescendantOf(j) then
    return u, true
  elseif u:IsDescendantOf(N) then
    return u, false
  end
end
local u = tick() if b == j and(u - q) < .4 then
  if k and k["Parent"] then
    local B =(j ~= nil) and k:IsDescendantOf(j) if B or k:IsDescendantOf(N) then
      m = B
      return k, B
    end
  elseif not k then
    return nil, false
  end
end
q = u b = j k = nil m = false
if j then
  local u = j:FindFirstChild("Parrying Dagger") if u then
    k, m = u, true
    return u, true
  end
  for j, u in ipairs(j:GetChildren()) do
    if u:IsA("Tool") then
      local j = u["Name"]:lower() if j:find("parry") or j:find("dagger") then
        k, m = u, true
        return u, true
      end
    end
  end
end
local Y = N:FindFirstChild("Backpack") if Y then
  local j = Y:FindFirstChild("Parrying Dagger") if j then
    k, m = j, false
    return j, false
  end
  for j, u in ipairs(Y:GetChildren()) do
    if u:IsA("Tool") then
      local j = u["Name"]:lower() if j:find("parry") or j:find("dagger") then
        k, m = u, false
        return u, false
      end
    end
  end
end
return nil, false
end
local l = .08
local r = 0
local
function w() local j = tick() if(j - r) < .5 then
  return l
end
r = j
local u = nil pcall(function() local j = game:GetService("Stats") local Y = j and j:FindFirstChild("Network") local F = Y and Y:FindFirstChild("ServerStatsItem") local d = F and F:FindFirstChild("Data Ping") if d then
  local j = d:GetValue() if type(j) == "number" and(j > 0 and j < 1000) then
    u = j / 1000
  end
end
end
) pcall(function() if type(N["GetNetworkPing"]) == "function" then
  local j = N:GetNetworkPing() if type(j) == "number" and(j > 0 and j < .6) then
    local B = j * 2
    if not u or B > u then
      u = B
    end
  end
end
end
) if u then
  l = math["clamp"](u, .02, .6)
end
return l
end
local Q = nil
local p = 0
local
function H() local
function j(j) if not j or not j["Parent"] then
  return false
end
local u = j["Parent"]
if u:IsA("GuiObject") then
  if not u["Visible"] then
    return false
  end
  if u["BackgroundTransparency"] >= .99 and((not u:IsA("ImageLabel") or u["ImageTransparency"] >= .99)) then
    return false
  end
end
if j["Enabled"] == false then
  return false
end
local Y = j["Offset"]["Y"]
return Y > .28 and Y <= .85
end
if Q and Q["Parent"] then
  return j(Q)
end
local u = tick() if(u - p) < 1.5 then
  return false
end
p = u Q = nil
local Y = N:FindFirstChild("PlayerGui") if not Y then
  return false
end
local F = Y:FindFirstChild("Survivor") or Y:FindFirstChild("Survivor-con") local d = F and F:FindFirstChild("Gen", true) local e = d and d:FindFirstChild("ItemFrame") local S = e and e:FindFirstChild("Bar", true) local f = S and S:FindFirstChild("UIGradient") if f then
  Q = f
  return j(f)
end
local y = Y:FindFirstChild("Survivor-mob") local V = y and y:FindFirstChild("Controls") local o = V and((V:FindFirstChild("Gui-mob") or V:FindFirstChild("ItemFrame"))) local A = o and o:FindFirstChild("Bar", true) local K = A and A:FindFirstChildOfClass("UIGradient") if K then
  Q = K
  return j(K)
end
return false
end
local
function T() local F = N["Character"]
if not F then
  return false
end
local d = F:FindFirstChildOfClass("Humanoid") if not d or d["Health"] <= 1 or(d["MaxHealth"] > 0 and d["Health"] < d["MaxHealth"] * .5) or F:GetAttribute("Knocked") == true or F:GetAttribute("IsCarried") == true or F:GetAttribute("IsHooked") == true or F:GetAttribute("Trapped") == true or F:GetAttribute("Dying") == true or N:GetAttribute("IsDead") == true or R:HasTag(F, "Silenced") then
  return false
end
local e = F:FindFirstChild("CheckInterractable") if e then
  if e:GetAttribute("isVaulting") or e:GetAttribute("isSliding") or e:GetAttribute("isDroppingPallet") or e:GetAttribute("isRepairing") or e:GetAttribute("isHealing") or e:GetAttribute("isUnhooking") or e:GetAttribute("isExiting") then
    return false
  end
end
local S = F:FindFirstChild("HumanoidRootPart") if S and R:HasTag(S, "doing action") then
  return false
end
if tick() - j < .45 then
  return false
end
local f, y = z(F) local V =(f ~= nil) or(N:GetAttribute("EquippedItem") == "Parrying Dagger") if not V then
  return false
end
if F:GetAttribute("ParryCooldown") == true or F:GetAttribute("Parrying") == true or F:GetAttribute("Parry") == true then
  return false
end
if F:GetAttribute("ParryCooldown") == false and(u > 0 and tick() >=(j + 1.5)) then
  u = 0
end
local o = O() if o then
  if o["isSilenced"] or o["isParryOnCooldown"] or o["isParryResolving"] then
    return false
  end
  if y and type(o["CanUse"]) == "function" then
    local j, u = pcall(o["CanUse"], o) if not j or u ~= true then
      return false
    end
  end
  u = 0 Y = false
else
  if F:GetAttribute("ParrySpent") == false and Y then
    Y = false
  end
  if Y or tick() < u then
    return false
  end
  if H() then
    return false
  end
end
return true
end
pcall(function() local j = J:FindFirstChild("Remotes") local F = j and j:FindFirstChild("Items") local d = F and F:FindFirstChild("Parrying Dagger") local e = d and d:FindFirstChild("parryResult") if e and e:IsA("RemoteEvent") then
  table["insert"](c, e["OnClientEvent"]:Connect(function(j, F, d, e, S) local f = N["Character"]
  if not f or S ~= f then
    return
  end
  if e == true then
    u = 0 Y = false
    return
  end
  if d == true then
    Y = true
    return
  end
  local y = tonumber(F) if y and y > 0 then
    u = tick() + y
  end
end
))
end
end
) local
function C() local j = J:FindFirstChild("Remotes") local u = j and j:FindFirstChild("Items") local Y = u and u:FindFirstChild("Parrying Dagger") return Y and Y:FindFirstChild("parry")
end
local
function i() local j = I["ParryPlatformPreset"] or "Auto"
local u
if j == "Mobile" then
  u = true
elseif j == "PC" then
  u = false
else
  u = a()
end
local Y = tonumber(I["ParrySpeed"]) if not Y then
  Y = u and 60 or 55
end
Y = math["clamp"](Y, 1, 100) local F
local d
local e
if Y >= 50 then
  local j =((Y - 50)) / 50 F = j * 1.15 d = 1 + j * .2 e = 0
else
  local j =((50 - Y)) / 49 F = - j * 1.15 d = 1 - j * .2 e = j * .035
end
return{["mobileMode"] = u,["speed"] = Y;["rangeOffset"] = F,["leadMult"] = d;["reactionDelay"] = e;["platformBonus"] = u and .35 or 0;["equipWait"] = u and .1 or .06;["recentWindow"] = u and .28 or .24}
end
local
function jF() local j = tonumber(I["ParryMaxRange"]) if not j then
  j = 18
end
j = math["clamp"](j, 6, 18) return{["maxRange"] =(j < 18) and j or nil,["wallCheck"] = false,["onlyEquipped"] = false,["requireLookOrCam"] = false;["facingMode"] = "Instant"}
end
local BF = 0
local MF = 0
local
function uF(F, d) local e = tick() if e - j < .45 then
  return
end
if e < MF then
  if d and d["Parent"] then
    _G["_fAstParryTargetRoot"] = d
  end
  return
end
local S = i() local f = O() if not f and((Y or e < u)) then
  return
end
local y = N["Character"]
local V = y and y:FindFirstChild("HumanoidRootPart") local A = y and y:FindFirstChildOfClass("Humanoid") if not y or not V or not A then
  return
end
local
function K() local u = tick() if u - j < .45 then
  return
end
local Y = N["Character"]
local e = Y and Y:FindFirstChild("HumanoidRootPart") local f = Y and Y:FindFirstChildOfClass("Humanoid") if not Y or not e or not f then
  return
end
if _G["_fAstMoveTech"] and _G["_fAstMoveTech"]["flushChoke"] then
  pcall(_G["_fAstMoveTech"]["flushChoke"], .85)
end
local y = jF() local V, o = z(Y) local A = o
local K = o or(V == nil and N:GetAttribute("EquippedItem") == "Parrying Dagger") if y["onlyEquipped"] and not K then
  return
end
if not y["onlyEquipped"] and(V and(not o and(V:IsA("Tool") and f["EquipTool"]))) then
  pcall(function() f:EquipTool(V)
end
)
end
_G["_fAstParryForceDir"] = nil _G["_fAstParryForceAt"] = 0 _G["_fAstParryTargetRoot"] =((d and d["Parent"])) and d or nil
local U = nil
local n =(d and(d["Parent"] and d["Position"])) or F
local R =(y["facingMode"] == "Smooth") if y["facingMode"] ~= "Off" and n then
  local j = n - e["Position"]
  local Y = Vector3["new"](j["X"], 0, j["Z"]) if Y["Magnitude"] > .1 then
    local j = Y["Unit"] U = j _G["_fAstParryForceDir"] = j _G["_fAstParryForceAt"] = u
    if not PF then
      pcall(function() local j = J:FindFirstChild("Modules") local u = j and j:FindFirstChild("Survivors") local Y = u and u:FindFirstChild("SurvivorFacing") if Y then
        PF = require(Y)
      end
    end
    )
  end
  if PF and PF["request"] then
    pcall(function() PF["request"](e, j)
  end
  )
end
pcall(function() local u = CFrame["lookAt"](e["Position"], e["Position"] + j) if R then
  e["CFrame"] = e["CFrame"]:Lerp(u, .65)
else
  e["CFrame"] = u
end
end
) if _G["_fAstMoveTech"] and _G["_fAstMoveTech"]["flushChoke"] then
  pcall(_G["_fAstMoveTech"]["flushChoke"], .85)
end
end
end
j = u
local
function G() local F = false
local S = false
local y = O() if y and type(y["Parry"]) == "function" then
  if y["isSilenced"] or y["isParryOnCooldown"] or y["isParryResolving"] then
    if j == u then
      j = 0
    end
    return
  end
  local V = true
  if type(y["CanUse"]) == "function" then
    local j, u = pcall(y["CanUse"], y) V = j and(u == true)
  end
  if V then
    if U and(e and e["Parent"]) then
      h(Y, e, f, U, d, y, math["clamp"](y["lockDuration"] or .72, .45, .85), R)
    end
    F = true task["spawn"](function() pcall(y["Parry"], y)
  end
  )
else
  S = true
end
end
if not F and(not S and(a() and type(getconnections) == "function")) then
  local j = g
  local u = false
  if U and(e and e["Parent"]) then
    h(Y, e, f, U, d, y, .72, R)
  end
  pcall(function() local Y = N:FindFirstChild("PlayerGui") local F = Y and Y:FindFirstChild("Survivor-mob") local d = F and F:FindFirstChild("Controls") local e = d and d:FindFirstChild("Gui-mob") if e and e:IsA("GuiButton") then
    local Y = e["AbsolutePosition"]["X"] + e["AbsoluteSize"]["X"] * .5
    local F = e["AbsolutePosition"]["Y"] + e["AbsoluteSize"]["Y"] * .5
    for B, P in ipairs(getconnections(e["MouseButton1Down"])) do
      pcall(function() P:Fire(Y, F) u = true
    end
    ) if g > j then
      break
    end
  end
end
end
) if u or g > j or Y:GetAttribute("Parrying") == true or Y:GetAttribute("Parry") == true then
  F = true
else
  L()
end
end
if not F and not S then
  local j =(not V) or(not V:IsA("Tool")) or V:IsDescendantOf(Y) local u = C() if j and(u and(u:IsA("RemoteEvent") and not H())) then
    if U and(e and e["Parent"]) then
      h(Y, e, f, U, d, nil, .72, R)
    end
    local j = pcall(function() u:FireServer(Y)
  end
  ) if j then
    F = true pcall(function() local j = f and f:FindFirstChildOfClass("Animator") if j then
      local u = nil
      local F = Y:FindFirstChild("Parrying Dagger") or V
      if F then
        u = F:GetAttribute("useanim") if not u then
          for j, Y in ipairs(F:GetDescendants()) do
            local F = Y:GetAttribute("useanim") if F then
              u = F
              break
            end
          end
        end
      end
      if u then
        local Y =(tostring(u)):match("%d+") if Y then
          local u = Instance["new"]("Animation") u["AnimationId"] = "rbxassetid://" .. Y
          local F = j:LoadAnimation(u) F["Priority"] = Enum["AnimationPriority"]["Action"] F:Play()
        end
      end
    end
  end
  ) if I["ParryVFX"] and type(_G["_fAstSpawnParryVFX"]) == "function" then
    task["defer"](pcall, _G["_fAstSpawnParryVFX"], Y, false)
  end
else
  L()
end
end
end
if F then
  local j = d and d["Parent"]
  if j then
    Z[j] = nil
  end
elseif j == u then
  j = 0
end
end
if A or not V or not V:IsA("Tool") then
  G()
else
  task["spawn"](function() local F = tick() while(tick() - F) < S["equipWait"] do
    if not Y or not Y["Parent"] then
      break
    end
    if V:IsDescendantOf(Y) then
      local j = O() if not j or type(j["CanUse"]) ~= "function" then
        task["wait"]() break
      end
      if j["isSilenced"] or j["isParryOnCooldown"] or j["isParryResolving"] then
        break
      end
      local u, Y = pcall(j["CanUse"], j) if u and Y == true then
        break
      end
    end
    task["wait"]()
  end
  if not Y or not Y["Parent"] then
    if j == u then
      j = 0
    end
    return
  end
  if y["facingMode"] ~= "Off" and(d and(d["Parent"] and(e and e["Parent"]))) then
    local j = d["Position"] - e["Position"]
    local u = Vector3["new"](j["X"], 0, j["Z"]) if u["Magnitude"] > .1 then
      U = u["Unit"] _G["_fAstParryForceDir"] = U _G["_fAstParryForceAt"] = tick()
    end
  end
  if U and(e and e["Parent"]) then
    pcall(function() local j = CFrame["lookAt"](e["Position"], e["Position"] + U) if R then
      e["CFrame"] = e["CFrame"]:Lerp(j, .65)
    else
      e["CFrame"] = j
    end
  end
  )
end
G()
end
)
end
end
local U =(d and(d["Parent"] and((d["Position"] - V["Position"]))["Magnitude"])) or(F and((F - V["Position"]))["Magnitude"]) or 0
local n = d and d["Parent"]
local R = false
local G = false
local c = false
local D = false
local x = false
if n and n:IsA("Model") then
  local j = o:GetPlayerFromCharacter(n) local u = n:GetAttribute("MorphedKiller") or n:GetAttribute("RankedMorphedKiller") or(j and((j:GetAttribute("SelectedKiller") or j:GetAttribute("RankedKiller")))) or ""
  local Y =(tostring(u)):lower() if Y:find("slasher", 1, true) or Y:find("jason", 1, true) or n:GetAttribute("Slasher") == true then
    R = true
  end
  if Y:find("stalker", 1, true) or Y:find("myers", 1, true) or n:GetAttribute("Stalker") == true then
    G = true
  end
  if Y:find("veil", 1, true) or n:GetAttribute("Veil") == true then
    c = true
  end
  if Y:find("hidden", 1, true) or n:GetAttribute("Hidden") == true then
    D = true
  end
  if Y:find("cure", 1, true) or Y:find("scp", 1, true) or n:GetAttribute("Cure") == true then
    x = true
  end
end
local s =((U <= 6.2 or D or G or c or x)) and 0 or S["reactionDelay"]
if s > .004 then
  BF = BF + 1
  local j = BF MF =(e + s) + .02 task["delay"](s, function() MF = 0
  if BF ~= j or not I["AutoParry"] then
    return
  end
  if T() then
    K()
  end
end
)
else
  MF = 0 K()
end
end
local YF ={"lungehold"; "charge", "windup"; "hold"; "aim"; "spear", "javelin"; "lance", "pierce"; "reverie", "throw"; "toss"; "bottle"; "vial"; "potion", "poison", "toxic", "gas"; "flask"; "acid"; "inject"; "summon"; "syringe", "plague", "zombie", "revive"; "trap", "place"; "reload"; "equip", "draw", "sheath", "drink", "cast", "channel", "prep", "ready", "ability"; "skill"; "stun"; "vault", "break", "kick", "pick"; "carry"; "drop", "hook"; "wipe"; "clean"; "cooldown"; "recover", "miss", "fatigue"; "emote"; "idle", "walk"; "run", "roar"; "scream", "laugh", "blink"; "teleport"; "uncloak", "cloak"; "stalk"; "pursuit"; "pallet"; "generator", "window", "locker", "closet"; "search"; "frenzy", "start"; "into"}
local
function FF(j, u) if not j then
  return false, false
end
local Y = j["Length"] or 0
local F = j["TimePosition"] or 0
local d = j["Animation"]
local y = d and(d["AnimationId"] and d["AnimationId"]:match("%d+")) or nil
if y == "100014992013740" or y == "75613723058031" or y == "86213737463907" or y == "100395868673407" then
  return false, false, false
end
if y == "98163597193511" then
  return false, false, false
end
if y and S[y] then
  if F <= .72 then
    return true, true, true
  end
  return false, false, false
end
if j["Looped"] then
  return false, false
end
if F > .42 or(Y > .35 and F > Y * .62) then
  return false, false
end
if y then
  if f[y] then
    return false, false, false
  end
  if e[y] or lc[y] then
    return true, true, false
  end
end
local V =((j["Name"] ..(" " ..((d and d["Name"] or ""))))):lower() if V:find("lungehold", 1, true) then
  return true, true, true
end
for j, B in ipairs(YF) do
  if V:find(B, 1, true) then
    return false, false, false
  end
end
if V:find("attack") or V:find("swing") or V:find("slash") or V:find("strike") or V:find("stab") or V:find("melee") or V:find("greatsword") or V:find("cleave") or V:find("punch") or V:find("fist") or V:find("tony") or V:find("cobra") or V:find("alex") or V:find("jab") or V:find("uppercut") then
  return true, true, false
end
return false, false, false
end
local
function dF(j, u) local Y = j["Position"] - u["Position"]
local F = nil
if math["abs"](Y["Y"]) <= 8 then
  local j = Y["Magnitude"]
  local u =(Vector3["new"](Y["X"], 0, Y["Z"]))["Magnitude"] F = math["min"](j, u + .5)
end
if _G["_fAstFakeLagChoking"] == true and typeof(_G["_fAstFakeLagFrozenPos"]) == "Vector3" then
  local j = _G["_fAstFakeLagFrozenPos"] - u["Position"]
  if math["abs"](j["Y"]) <= 8 then
    local u = j["Magnitude"]
    local Y =(Vector3["new"](j["X"], 0, j["Z"]))["Magnitude"]
    local d = math["min"](u, Y + .5) if not F or d < F then
      F = d
    end
  end
end
return F
end
local eF = RaycastParams["new"]() eF["FilterType"] = Enum["RaycastFilterType"]["Exclude"] eF["IgnoreWater"] = true
local SF = 0
local fF = nil
local yF = true
local
function VF(j, u, Y) if not j or not u or(Y and Y <= 6) then
  return true
end
local F = tick() if fF == u and(F - SF) < .06 then
  return yF
end
local d ={}
for j, u in ipairs(o:GetPlayers()) do
  if u["Character"] then
    table["insert"](d, u["Character"])
  end
end
if j["Parent"] and not table["find"](d, j["Parent"]) then
  table["insert"](d, j["Parent"])
end
if u["Parent"] and not table["find"](d, u["Parent"]) then
  table["insert"](d, u["Parent"])
end
local e =#d
local
function S(Y) local F = j["Position"] + Vector3["new"](0, Y, 0) local S = u["Position"] + Vector3["new"](0, Y, 0) local f = S - F
if f["Magnitude"] < .5 then
  return true
end
for j =#d, e + 1, - 1 do
  d[j] = nil
end
for j = 1, 4, 1 do
  eF["FilterDescendantsInstances"] = d
  local u = workspace:Raycast(F, f, eF) if not u or not u["Instance"] then
    return true
  end
  local Y = u["Instance"]
  local e = Y["Name"]:lower() local S =((Y["Parent"] and Y["Parent"]["Name"] or "")):lower() if Y["CanCollide"] == false or Y["Transparency"] >= .85 or e:find("pallet", 1, true) or S:find("pallet", 1, true) or e:find("window", 1, true) or S:find("window", 1, true) then
    table["insert"](d, Y)
  else
    return false
  end
end
return true
end
local f = S(1.2) or S(2.6) SF = F fF = u yF = f
return f
end
local
function oF(j, u, Y) if not j or not u or(Y and Y <= 5) then
  return true
end
local F = u["Position"] - j["Position"]
local d = Vector3["new"](F["X"], 0, F["Z"]) if d["Magnitude"] < .1 then
  return true
end
local e = d["Unit"]
local S = j["CFrame"]["LookVector"]
local f = Vector3["new"](S["X"], 0, S["Z"]) if f["Magnitude"] > .1 and e:Dot(f["Unit"]) >= - 0.35 then
  return true
end
local y = workspace["CurrentCamera"]
if y then
  local j = y["CFrame"]["LookVector"]
  local u = Vector3["new"](j["X"], 0, j["Z"]) if u["Magnitude"] > .1 and e:Dot(u["Unit"]) >= - 0.25 then
    return true
  end
end
return false
end
local
function AF(j, u, Y, F) local d = jF() if d["wallCheck"] and not VF(u, j, Y) then
  return false
end
if d["requireLookOrCam"] and not oF(u, j, Y) then
  return false
end
if Y <= 6.2 then
  return true
end
local e = u["Position"] - j["Position"]
local S = Vector3["new"](e["X"], 0, e["Z"]) if S["Magnitude"] < .1 then
  return true
end
local f = S["Unit"]
local y = F and .45 or .2
local V = F and .48 or .25
local o = F and .65 or .45
local A = j["CFrame"]["LookVector"]
local K = Vector3["new"](A["X"], 0, A["Z"]) if K["Magnitude"] < .1 then
  return true
end
if f:Dot(K["Unit"]) >= y then
  return true
end
local g = j["Parent"]
local J = g and g:GetAttribute("CamLook") if typeof(J) == "Vector3" then
  local j = Vector3["new"](J["X"], 0, J["Z"]) if j["Magnitude"] > .1 and f:Dot(j["Unit"]) >= V then
    return true
  end
end
local U = j["AssemblyLinearVelocity"]
if U then
  local j = Vector3["new"](U["X"], 0, U["Z"]) if j["Magnitude"] > 6 and f:Dot(j["Unit"]) >= o then
    return true
  end
end
return false
end
local
function KF(j) if not j then
  return false
end
if j:GetAttribute("Slasher") == true then
  return true
end
local u = o:GetPlayerFromCharacter(j) local Y = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or(u and((u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))) or ""
local F =(tostring(Y)):lower() return(F:find("slasher", 1, true) ~= nil) or(F:find("jason", 1, true) ~= nil)
end
local
function gF(j) if not j then
  return false
end
if j:GetAttribute("Stalker") == true then
  return true
end
local u = o:GetPlayerFromCharacter(j) local Y = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or(u and((u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))) or ""
local F =(tostring(Y)):lower() return(F:find("stalker", 1, true) ~= nil) or(F:find("myers", 1, true) ~= nil)
end
local
function JF(j) if not j then
  return false
end
if j:GetAttribute("Veil") == true then
  return true
end
local u = o:GetPlayerFromCharacter(j) local Y = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or(u and((u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))) or ""
local F =(tostring(Y)):lower() return F:find("veil", 1, true) ~= nil
end
local
function UF(j) if not j then
  return false
end
if j:GetAttribute("Abysswalker") == true then
  return true
end
local u = o:GetPlayerFromCharacter(j) local Y = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or(u and((u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))) or ""
local F =(tostring(Y)):lower() return F:find("abyss", 1, true) ~= nil
end
local
function nF(j) if not j then
  return false
end
if j:GetAttribute("Butcher") == true then
  return true
end
local u = o:GetPlayerFromCharacter(j) local Y = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or(u and((u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))) or ""
local F =(tostring(Y)):lower() return F:find("butcher", 1, true) ~= nil
end
local
function ZF(j) if not j then
  return false
end
if j:GetAttribute("Hidden") == true then
  return true
end
local u = o:GetPlayerFromCharacter(j) local Y = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or(u and((u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))) or ""
local F =(tostring(Y)):lower() return F:find("hidden", 1, true) ~= nil
end
local
function RF(j) if not j then
  return false
end
if j:GetAttribute("Cure") == true then
  return true
end
local u = o:GetPlayerFromCharacter(j) local Y = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or(u and((u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))) or ""
local F =(tostring(Y)):lower() return F:find("cure", 1, true) ~= nil or F:find("scp", 1, true) ~= nil
end
local NF = setmetatable({},{["__mode"] = "k"}) local GF = setmetatable({},{["__mode"] = "k"}) pcall(function() local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Killers") local u = j and j:FindFirstChild("Veil") local Y = u and u:FindFirstChild("SpearState") if Y and Y:IsA("RemoteEvent") then
  table["insert"](c, Y["OnClientEvent"]:Connect(function(j, u) if type(u) == "table" and typeof(u["Source"]) == "Instance" then
    if j == "spawn" or j == "charge" or j == "aim" or j == "throw" then
      NF[u["Source"]] = tick()
    end
  end
end
))
end
local F = j and j:FindFirstChild("Cure") local d = F and F:FindFirstChild("VisualizeFlask") if d and d:IsA("RemoteEvent") then
  table["insert"](c, d["OnClientEvent"]:Connect(function(j) if typeof(j) == "Instance" then
    GF[j] = tick()
  end
end
))
end
end
) local
function cF(j) if not j then
  return false
end
return j:GetAttribute("Frenzy") == true or j:GetAttribute("FrenzyActive") == true or j:GetAttribute("InFrenzy") == true
end
local
function DF(j) if not j or not JF(j) then
  return false
end
local u = NF[j]
if u and(tick() - u) <= 1 then
  return true
end
if j:GetAttribute("SpearCharging") == true or j:GetAttribute("ChargingSpear") == true or j:GetAttribute("HoldingSpear") == true or j:GetAttribute("AimingSpear") == true or j:GetAttribute("SpearAiming") == true or j:GetAttribute("UsingSpear") == true or j:GetAttribute("ThrowingSpear") == true then
  return true
end
local Y = j:GetAttribute("ActionState") if type(Y) == "string" then
  local j = Y:lower() if j:find("spear", 1, true) or j:find("throw", 1, true) or j:find("aim", 1, true) then
    return true
  end
end
return false
end
local
function xF(j, u) if not j or not ZF(j) then
  return false
end
if j:GetAttribute("Leap") == true or j:GetAttribute("Dashing") == true then
  return true
end
local Y, F = pcall(function() return workspace:GetServerTimeNow()
end
) if Y and type(F) == "number" then
  local u = j:GetAttribute("HiddenLeapReplicationUntil") if type(u) == "number" and(F < u and u <=(F + 3.25)) then
    return true
  end
  local Y = j:GetAttribute("HiddenDashReplicationUntil") if type(Y) == "number" and(F < Y and Y <=(F + 1.55)) then
    return true
  end
end
local d = u or j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
if d and d["Parent"] then
  if d:FindFirstChild("HiddenMarkVelocity") or d:FindFirstChildOfClass("LinearVelocity") or d:FindFirstChildOfClass("BodyVelocity") then
    return true
  end
end
local e = j:GetAttribute("ActionState") if type(e) == "string" and#e > 0 then
  local j = e:lower() if j:find("leap", 1, true) or j:find("dash", 1, true) or j:find("pounce", 1, true) then
    return true
  end
end
local S = j:FindFirstChildOfClass("Humanoid") if S then
  local j = S:GetState() if j == Enum["HumanoidStateType"]["Freefall"] or j == Enum["HumanoidStateType"]["Jumping"] then
    return true
  end
  local u = S:FindFirstChildOfClass("Animator") if u then
    for j, u in ipairs(u:GetPlayingAnimationTracks()) do
      local Y = u["Animation"]
      local F = Y and Y["AnimationId"] or ""
      if F:find("98163597193511", 1, true) or F:find("73426590603915", 1, true) then
        return true
      end
      local d =((((u["Name"] or "")) ..(" " ..((Y and Y["Name"] or ""))))):lower() if d:find("leap", 1, true) or d:find("pounce", 1, true) or d:find("dash", 1, true) then
        return true
      end
    end
  end
end
return false
end
local
function sF(j) if not UF(j) then
  return false
end
if j:GetAttribute("Dashing") == true or j:GetAttribute("Slashing") == true then
  return true
end
local u = j:FindFirstChildOfClass("Humanoid") local Y = u and u:FindFirstChildOfClass("Animator") if Y then
  for j, u in ipairs(Y:GetPlayingAnimationTracks()) do
    if u and u["IsPlaying"] then
      local j = u["Animation"] and(u["Animation"]["AnimationId"] and u["Animation"]["AnimationId"]:match("%d+")) if j == "100014992013740" or j == "75613723058031" or j == "86213737463907" or j == "100395868673407" then
        return true
      end
    end
  end
end
return false
end
local
function IF(j) if not j then
  return false
end
if cF(j) then
  return true
end
if DF(j) then
  return true
end
if xF(j) then
  return true
end
if sF(j) then
  return true
end
return false
end
local
function LF(j, u) if not ZF(j) then
  return false
end
local Y = j:GetAttribute("HiddenDashReplicationUntil") if type(Y) == "number" then
  local j, u = pcall(function() return workspace:GetServerTimeNow()
end
) if j and(type(u) == "number" and(u < Y and Y <=(u + 1.55))) then
  return true
end
end
if u and u["Parent"] then
  if u:FindFirstChild("HiddenMarkVelocity") then
    return true
  end
  local Y = u["AssemblyLinearVelocity"]
  if Y and(Vector3["new"](Y["X"], 0, Y["Z"]))["Magnitude"] >= 30 then
    local u = j:GetAttribute("HiddenLeapReplicationUntil") local Y, F = pcall(function() return workspace:GetServerTimeNow()
  end
  ) local d = Y and(type(u) == "number" and(F < u and u <=(F + 3.25))) if not d then
    return true
  end
end
end
return false
end
local
function hF(j, u, Y, F, d, e) local S = i() local f = not S["mobileMode"]
local y = KF(j) local V = gF(j) local o = JF(j) local A = UF(j) local K = RF(j) local g =(not e) and LF(j, u) local J =(j:GetAttribute("MorphedKiller") == "Masked" or j:GetAttribute("RankedMorphedKiller") == "Masked" or j:GetAttribute("Masked") == true) local U = J and(j:GetAttribute("Mask") == "Tony") local n = J and((j:GetAttribute("Mask") == "Alex" or j:GetAttribute("ChainsawRushActive") == true)) local Z = w() local R = math["max"](0, Z - .11) local G = math["clamp"](R *((f and 9 or 8)), 0, f and 1.4 or 1.2) local c = math["clamp"](((Z - .04)) *((f and 4.5 or 5.2)), 0, f and 1.5 or 1.7) + G
local D =(u and u["AssemblyLinearVelocity"]) or Vector3["zero"]
local x = D["Magnitude"]
local s = g or(j:GetAttribute("Frenzy") == true) or(j:GetAttribute("Pursuit") == true) or(j:GetAttribute("ChainsawRushActive") == true) or(((j:GetAttribute("Speed") or 0)) >= 21.5) or(x >= 21.5) local I = 0
local L = 0
if u and Y then
  local j = Y["Position"] - u["Position"]
  if j["Magnitude"] > .1 then
    local u = Y["AssemblyLinearVelocity"] or Vector3["zero"] L = math["max"](0,((D - u)):Dot(j["Unit"])) local F = math["clamp"](R * 8, 0, f and 1.2 or 1) local d = math["clamp"](R * .35, 0, .055) local e = g and((f and 8 or 9)) or(((f and((s and 2.1 or 1.7)) or(s and 2.5 or 2.1))) + F) local y = g and((Z * .85 +((f and .04 or .055))) + d) or((Z *((f and .75 or .88)) +((f and .018 or .028))) + d) I = math["clamp"]((L * y) * S["leadMult"], 0, e)
  end
end
if e then
  local u =((V and((tonumber(j:GetAttribute("Stage")) or 0)) >= 3)) and .35 or 0
  local Y = U and((f and 6.4 or 6.8)) or(f and((V and(6.4 + u) or(o and 7 or(A and 6.7 or(y and 6.6 or 6.3))))) or(A and 6.9 or(V and(6.6 + u) or(o and 7.2 or(y and 6.8 or 6.5))))) local F = math["clamp"](R * 8, 0, f and 1.1 or 1) local d =((U and((f and 8.2 or 8.6)) or(f and((V and(8.4 + u) or(o and 9 or(A and 8.7 or(y and 8.6 or 8.2))))) or(A and 8.9 or(V and(8.6 + u) or(o and 9.2 or(y and 8.8 or 8.5))))))) + F
  local e = math["clamp"]((((Y + S["platformBonus"]) + S["rangeOffset"] * .65) + c * .7) + I * .55, 5.8, d) local K =(jF())["maxRange"]
  if K then
    e = math["min"](e, K)
  end
  return e
end
if n then
  local j = f and 5.8 or 6.3
  local u =((f and 7.8 or 8.4)) + math["clamp"](R * 7, 0, 1) local Y = math["clamp"]((((j + S["platformBonus"]) + S["rangeOffset"] * .5) + c * .65) + I * .5, 5.4, u) local F =(jF())["maxRange"]
  if F then
    Y = math["min"](Y, F)
  end
  return Y
end
local h = g and((f and 8.2 or 8.8)) or(f and((s and 7.9 or 7.3)) or(s and 8.3 or 7.6)) if U then
  h = h + .65
elseif V then
  local u =(((tonumber(j:GetAttribute("Stage")) or 0)) >= 3) and .3 or 0 h =(h + .35) + u
elseif o then
  h = h + .6
elseif A then
  h = h + .45
elseif y then
  h = h + .4
elseif K then
  h = h + .35
end
if d and not F then
  h = h - .25
end
local W = 0
local v = N["Character"]
if v then
  local j, u = z(v) if not u then
    W = S["mobileMode"] and .45 or .25
  end
end
local E = math["clamp"](R * 9, 0, f and 1.4 or 1.2) local X = g and((f and 16.5 or 18)) or(((f and((s and 10.4 or 9.6)) or(s and 11 or 10.2))) + E) if U then
  X = X + .75
elseif V then
  local u =(((tonumber(j:GetAttribute("Stage")) or 0)) >= 3) and .35 or 0 X =(X + .4) + u
elseif o then
  X = X + .65
elseif A then
  X = X + .5
elseif y then
  X = X + .45
elseif K then
  X = X + .4
end
local O = math["clamp"](((((h + S["platformBonus"]) + S["rangeOffset"]) + c) + I) + W, 5.8, X) local q =(jF())["maxRange"]
if q then
  O = math["min"](O, q)
end
return O
end
local WF ={"blood", "foot"; "step", "smoke", "mist", "aura", "hair", "cape"; "cloak"; "scratch"; "dash"; "sprint"; "run", "pursuit", "frenzy", "spear", "flask"}
local
function vF(j) if not j or not j:IsA("Trail") then
  return false
end
local u =(j:GetFullName()):lower() if u:find("spear", 1, true) or u:find("flask", 1, true) then
  return false
end
if j:GetAttribute("SwingTrail") then
  return true
end
local Y = j["Name"]:lower() for j, B in ipairs(WF) do
  if Y:find(B, 1, true) then
    return false
  end
end
if Y:find("swing", 1, true) or Y:find("slash", 1, true) or Y:find("attack", 1, true) or Y:find("weapon", 1, true) or Y:find("blade", 1, true) or Y:find("knife", 1, true) or Y:find("axe", 1, true) or Y:find("sword", 1, true) or Y:find("scythe", 1, true) or Y:find("machete", 1, true) or Y:find("hit", 1, true) then
  return true
end
if Y == "trail" then
  local u =((j["Parent"] and j["Parent"]["Name"] or "")):lower() if u:find("weapon", 1, true) or u:find("blade", 1, true) or u:find("knife", 1, true) or u:find("axe", 1, true) or u:find("sword", 1, true) or u:find("scythe", 1, true) or u:find("machete", 1, true) or u:find("hand", 1, true) or u:find("arm", 1, true) or u:find("fist", 1, true) or u:find("punch", 1, true) or u:find("glove", 1, true) or u:find("knuckle", 1, true) or u:find("tony", 1, true) then
    return true
  end
end
return false
end
local
function EF(j, u, Y) if not j then
  return false
end
if Y and IF(j) then
  return false
end
if j:GetAttribute("IsStunned") == true or j:GetAttribute("IsCarrying") == true or j:GetAttribute("IsCarried") == true then
  return false
end
local F = j:FindFirstChild("CheckInterractable") if F then
  if F:GetAttribute("isVaulting") == true or F:GetAttribute("isBreakingPallet") == true or F:GetAttribute("isBreakingGen") == true then
    return false
  end
end
if j:GetAttribute("IsAttacking") == true or j:GetAttribute("Attacking") == true or j:GetAttribute("ChainsawRushActive") == true then
  return true, false
end
local d = U[j]
if not d then
  d ={["list"] ={};["at"] = tick();["scanning"] = true} U[j] = d task["spawn"](function() task["wait"]() if not j or not j["Parent"] then
    return
  end
  local u = d["list"] bF(j, .0008, function(j) if j and(j["Parent"] and(j:IsA("Trail") and vF(j))) then
    if not table["find"](u, j) then
      table["insert"](u, j)
    end
  end
end
) d["at"] = tick() d["scanning"] = false
end
)
end
local e = n[j]
if e and(tick() - e) <= .35 then
  for j, u in ipairs(d["list"]) do
    if u["Parent"] and u["Enabled"] then
      return true
    end
  end
end
local S = j:GetAttribute("ActionState") if type(S) == "string" and#S > 0 then
  local j = S:lower() if((j:find("attack") or j:find("swing") or j:find("slash") or j:find("stab"))) and not((j:find("throw") or j:find("bottle") or j:find("poison") or j:find("reload") or j:find("hold") or j:find("charge") or j:find("frenzy") or j:find("uncloak") or j:find("stalk") or j:find("pursuit"))) then
    return true
  end
end
if u then
  local Y = false
  local F = false
  for u, d in ipairs(u:GetPlayingAnimationTracks()) do
    local e, S, f = FF(d, j) if e then
      if f then
        local u = d["Animation"] and(d["Animation"]["AnimationId"] and d["Animation"]["AnimationId"]:match("%d+")) local Y = ZF(j) or u == "93902163029544" or u == "104540716539347" or u == "113255068724446"
        local e = 999
        local S = N and N["Character"]
        local f = S and S:FindFirstChild("HumanoidRootPart") local y = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
        if f and y then
          e =((f["Position"] - y["Position"]))["Magnitude"]
        end
        local V = w() local o = math["max"](0, V - .08) local A = math["clamp"](o * .7, 0, .11) local K = math["clamp"](((V - .03)) * .95 + A, 0, .3) local g =(i())["speed"]
        local J =((((g - 50)) / 50)) * .05
        local U
        if e <= 6.5 then
          local j =(o > 0) and .04 or .05 U = math["max"](j,(.12 - K) - J)
        else
          local u = nF(j) and .32 or(gF(j) and .28 or(RF(j) and .24 or(JF(j) and .18 or(Y and .22 or(KF(j) and .26 or .26))))) local F =(o > 0) and .06 or .09 U = math["max"](F,(u - K) - J)
        end
        if((d["TimePosition"] or 0)) >= U then
          F = true
        end
      elseif S then
        return true, false, false
      else
        Y = true
      end
    end
  end
  if F then
    return true, false, true
  end
  if Y then
    return true, true, false
  end
end
local f = Z[j]
local y = Y and(i())["recentWindow"] or .3
if not Y and ZF(j) then
  local u = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
  if LF(j, u) then
    if y < .45 then
      y = .45
    end
    local j = u and u["AssemblyLinearVelocity"]
    local Y = j and(Vector3["new"](j["X"], 0, j["Z"]))["Magnitude"] or 0
    if Y >= 28 then
      return true, false, false
    end
  end
end
if f and(tick() - f) <= y then
  return true, false
end
local V =(j:GetAttribute("MorphedKiller") == "Masked" or j:GetAttribute("RankedMorphedKiller") == "Masked" or j:GetAttribute("Masked") == true) local o = V and(j:GetAttribute("Mask") == "Tony") local A = V and((j:GetAttribute("Mask") == "Alex" or j:GetAttribute("ChainsawRushActive") == true)) if o and not((G[j] and(tick() - G[j]) < .8)) then
  local u = j:FindFirstChildOfClass("Humanoid") local Y = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
  if u and u:GetState() ~= Enum["HumanoidStateType"]["Freefall"] then
    local F = tonumber(j:GetAttribute("lungespeed")) or 27
    local d =((tonumber(j:GetAttribute("Speed")) or 19.55)) *((tonumber(j:GetAttribute("speedboost")) or 1)) local e = math["max"](d + 2.5, F - 3.2) local S = Y and(Vector3["new"](Y["AssemblyLinearVelocity"]["X"], 0, Y["AssemblyLinearVelocity"]["Z"]))["Magnitude"] or 0
    if u["WalkSpeed"] >= e or S >= e then
      return true, false, true
    end
  end
end
return false, false
end
local XF ={}
local OF ={}
local qF ={}
local kF ={}
local mF ={}
local tF = nil
local zF = nil
local lF = nil
local rF ={}
local wF = 0
local QF = 0
local pF = 0
local HF = a() and 10 or 12
local TF = a() and 12 or 16
local aF ={}
for j = 1, HF, 1 do
  local u =(((((j - 1)) / HF)) * math["pi"]) * 2
  local Y =(((j / HF)) * math["pi"]) * 2 aF[j] ={math["cos"](u); math["sin"](u), math["cos"](Y); math["sin"](Y)}
end
local CF ={}
for j = 1, TF, 1 do
  local u =(((((j - 1)) / TF)) * math["pi"]) * 2
  local Y =(((j / TF)) * math["pi"]) * 2 CF[j] ={math["cos"](u), math["sin"](u); math["cos"](Y), math["sin"](Y)}
end
local iF = math["rad"](22) local
function jc() local j = workspace["CurrentCamera"]
if not j then
  return nil
end
if not wc or not wc["Parent"] or wc["Parent"] ~= j then
  local u = j:FindFirstChild("fAst_KillerDefenseVisuals") if u then
    wc = u
  else
    wc = Instance["new"]("Folder") wc["Name"] = "fAst_KillerDefenseVisuals" wc["Parent"] = j
  end
end
return wc
end
local
function Bc() for j, u in ipairs(kF) do
  if u then
    u["Visible"] = false
  end
end
for j, u in ipairs(mF) do
  if u then
    u["Visible"] = false
  end
end
end
local
function Pc() for j, u in ipairs(XF) do
  if u then
    u["Visible"] = false
  end
end
for j, u in ipairs(OF) do
  if u then
    u["Visible"] = false
  end
end
for j, u in ipairs(qF) do
  if u then
    u["Visible"] = false
  end
end
if tF then
  tF["Visible"] = false
end
for j, u in ipairs(o:GetPlayers()) do
  local Y = u["Character"] and((u["Character"]:FindFirstChild("HumanoidRootPart") or u["Character"]["PrimaryPart"])) local F = Y and Y:FindFirstChild("fAst_KillerNeonLight") if F then
    F["Enabled"] = false
  end
end
end
pc = function() Pc() Bc()
end
local
function Mc(j, u, Y, F, d, e) local S = j[u]
if not S or not S["Parent"] or S["Parent"] ~= d then
  if S then
    pcall(function() S:Destroy()
  end
  )
end
S = Instance["new"]("BoxHandleAdornment") S["Name"] = Y .. u S["Adornee"] = e S["AlwaysOnTop"] = true S["ZIndex"] = F S["Visible"] = false S["Parent"] = d j[u] = S
elseif S["Adornee"] ~= e then
  S["Adornee"] = e
end
return S
end
local
function uc(j, u, Y, F, d, e, S) local f = Y - u
local y = f["Magnitude"]
if y < .05 then
  if j["Visible"] then
    j["Visible"] = false
  end
  return
end
local V = j["Size"]
if math["abs"](V["Z"] - y) > .05 or math["abs"](V["X"] - F) > .01 or math["abs"](V["Y"] - d) > .01 then
  j["Size"] = Vector3["new"](F, d, y)
end
local o =((u + Y)) * .5
local A = f / y
local K = j["CFrame"]
if((K["Position"] - o))["Magnitude"] > .03 or((K["LookVector"] - A))["Magnitude"] > .015 then
  j["CFrame"] = CFrame["lookAt"](o, Y)
end
if j["Color3"] ~= e then
  j["Color3"] = e
end
if math["abs"](j["Transparency"] - S) > .01 then
  j["Transparency"] = S
end
if not j["Visible"] then
  j["Visible"] = true
end
end
local
function Yc(j) if not j or not j:IsA("Model") then
  return false
end
if j["Name"] == "Map" or j["Name"] == "GameMap" or j["Name"] == "Mazes" then
  return false
end
local u = o:GetPlayerFromCharacter(j) if u then
  return t(u)
end
if not j:FindFirstChildOfClass("Humanoid") then
  return false
end
local Y = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") if(Y ~= nil and(Y ~= "" and Y ~= false)) or j:GetAttribute("IsKiller") == true then
  return true
end
if j:FindFirstChild("Lookscriptkiller") or j:FindFirstChild("KillerCollider") or j:FindFirstChild("Killerost") or j:FindFirstChild("Instinct") then
  return true
end
local F = j:FindFirstChild("HumanoidRootPart") if F and((F:FindFirstChild("RedSurfaceLight") or F:FindFirstChild("KillerRedStainAttachment") or F:FindFirstChild("KillerRedStain"))) then
  return true
end
return false
end
local dc = 0
local ec = nil
local
function Sc() for j, u in ipairs(o:GetPlayers()) do
  if u ~= N and(t(u) and u["Character"]) then
    local j = u["Character"]:FindFirstChild("HumanoidRootPart") or u["Character"]["PrimaryPart"]
    if j then
      return u["Character"], j
    end
  end
end
if ec and ec["Parent"] then
  local j = ec:FindFirstChild("HumanoidRootPart") or ec["PrimaryPart"]
  if j then
    return ec, j
  end
end
local j = tick() if(j - dc) < 2 then
  return nil, nil
end
dc = j ec = nil
for j, u in ipairs(workspace:GetChildren()) do
  if u:IsA("Model") and(u ~= N["Character"] and Yc(u)) then
    local j = u:FindFirstChild("HumanoidRootPart") or u["PrimaryPart"]
    if j then
      ec = u
      return u, j
    end
  end
end
return nil, nil
end
_G["_fAstFindActiveKillerChar"] = Sc
local fc = false
local yc = false
local
function Vc() if fc then
  return
end
fc = true yc = false task["spawn"](function() local j = workspace:FindFirstChildOfClass("Terrain") local u = jc() if not j or not u then
  fc = false
  return
end
for Y = 1, HF, 1 do
  Mc(XF, Y, "fAst_AtkRing_", 6, u, j) Mc(OF, Y, "fAst_Facing_", 5, u, j) if Y % 3 == 0 then
    task["wait"]()
  end
end
for Y = 1, 6, 1 do
  Mc(qF, Y, "fAst_LookLine_", Y % 2 == 1 and 7 or 8, u, j) if Y % 3 == 0 then
    task["wait"]()
  end
end
for Y = 1, TF, 1 do
  Mc(kF, Y, "fAst_ParryRngGlow_", 4, u, j) Mc(mF, Y, "fAst_ParryRngCore_", 5, u, j) if Y % 4 == 0 then
    task["wait"]()
  end
end
yc = true
end
)
end
task["delay"](1.5, function() if I["KillerAttackWarning"] or I["KillerFacingLine"] or I["AutoParry"] then
  Vc()
end
end
) Hc = function(j) if(not I["KillerAttackWarning"] and(not I["KillerFacingLine"] and not I["AutoParry"])) or t(N) or Fc() then
  if QF ~= 0 or j then
    QF = 0 pc()
  end
  return
end
if not fc then
  Vc()
end
if not yc then
  return
end
local u = tick() local Y = a() and .05 or .025
if not j and(u - QF) < Y then
  return
end
QF = u
local F = workspace:FindFirstChildOfClass("Terrain") local d = jc() if not F or not d then
  pc() return
end
local e = N["Character"] and N["Character"]:FindFirstChild("HumanoidRootPart") local S, f = Sc() local y = false
local V = nil
if S and f then
  if(u - pF) >= .1 then
    pF = u
    local j = S:FindFirstChildOfClass("Humanoid") local Y = j and j:FindFirstChildOfClass("Animator") if EF(S, Y) then
      wF = u
    end
  end
  y =(u - wF) <= .35
  if e and e["Parent"] then
    V =((e["Position"] - f["Position"]))["Magnitude"]
  end
end
if I["AutoParry"] and((I["ParryCircle"] ~= false) and(e and e["Parent"])) then
  local j = i() local u = w() local Y = math["max"](0, u - .09) local S = math["clamp"](Y *((j["mobileMode"] and 10 or 12)), 0, j["mobileMode"] and 1.5 or 1.8) local f = math["clamp"](((u - .03)) *((j["mobileMode"] and 6.5 or 5.5)), 0, j["mobileMode"] and 1.8 or 1.5) + S
  local o = j["mobileMode"] and 8.8 or 8.7
  local A = math["clamp"](((o + j["platformBonus"]) + j["rangeOffset"]) + f, 6.4,((j["mobileMode"] and 11.6 or 11)) + S) local K =(jF())["maxRange"]
  if K then
    A = math["min"](A, K)
  end
  local g = T() local J =(V ~= nil and V <= A) local U, n, Z, R
  if not g then
    U = Color3["fromRGB"](130, 145, 175) n = Color3["fromRGB"](190, 200, 220) Z = .72 R = .55
  elseif J and y then
    U = Color3["fromRGB"](255, 215, 50) n = Color3["fromRGB"](255, 252, 225) Z = .22 R = .02
  elseif J then
    U = Color3["fromRGB"](50, 255, 145) n = Color3["fromRGB"](220, 255, 235) Z = .32 R = .04
  else
    U = Color3["fromRGB"](0, 210, 255) n = Color3["fromRGB"](195, 245, 255) Z = .48 R = .1
  end
  local N = e["Position"] - Vector3["new"](0, 2.65, 0) for j = 1, TF, 1 do
    local u = CF[j]
    local Y = N + Vector3["new"](u[1] * A, 0, u[2] * A) local e = N + Vector3["new"](u[3] * A, 0, u[4] * A) local S = Mc(kF, j, "fAst_ParryRngGlow_", 4, d, F) local f = Mc(mF, j, "fAst_ParryRngCore_", 5, d, F) uc(S, Y, e, .28, .08, U, Z) uc(f, Y, e, .08, .06, n, R)
  end
else
  Bc()
end
if not S or not f then
  Pc() return
end
if tF then
  tF["Visible"] = false
end
local o = f["CFrame"]["LookVector"]
local A = Vector3["new"](o["X"], 0, o["Z"]) if A["Magnitude"] < .01 then
  A = Vector3["new"](0, 0, - 1)
else
  A = A["Unit"]
end
local K =(I["CustomRedStain"] == true) local g = K and Color3["fromRGB"](I["RedStainColorR"] or 180, I["RedStainColorG"] or 70, I["RedStainColorB"] or 255) or nil
if I["KillerAttackWarning"] then
  local j = f["Position"] - Vector3["new"](0, 2.65, 0) local u = 3.2
  local Y = K and g or(y and Color3["fromRGB"](255, 15, 35) or Color3["fromRGB"](255, 35, 65)) local e = K and g:Lerp(Color3["new"](1, 1, 1), y and .72 or .55) or(y and Color3["fromRGB"](255, 240, 195) or Color3["fromRGB"](255, 210, 220)) local S = HF
  for S = 1, S, 1 do
    local f = aF[S]
    local V = j + Vector3["new"](f[1] * u, 0, f[2] * u) local o = j + Vector3["new"](f[3] * u, 0, f[4] * u) local A = Mc(XF, S, "fAst_AtkRing_", 6, d, F) local K = Mc(OF, S, "fAst_Facing_", 5, d, F) uc(A, V, o, .36, .1, Y, y and .35 or .52) uc(K, V, o, .09, .07, e, y and .02 or .08)
  end
  local V = f:FindFirstChild("fAst_KillerNeonLight") if V and V["Enabled"] then
    V["Enabled"] = false
  end
else
  for j, u in ipairs(XF) do
    if u then
      u["Visible"] = false
    end
  end
  for j, u in ipairs(OF) do
    if u then
      u["Visible"] = false
    end
  end
  local j = f:FindFirstChild("fAst_KillerNeonLight") if j then
    j["Enabled"] = false
  end
end
if I["KillerFacingLine"] then
  local j = 16
  local u =(f["Position"] + Vector3["new"](0, .55, 0)) + A * 1
  local Y = u + A * j
  local S = false
  if e and(e["Parent"] and(V and V <= 70)) then
    local j = Vector3["new"](e["Position"]["X"] - f["Position"]["X"], 0, e["Position"]["Z"] - f["Position"]["Z"]) if j["Magnitude"] > .1 and j["Unit"]:Dot(A) >= .86 then
      S = true
    end
  end
  local o =(y or S) local J = K and g or(o and Color3["fromRGB"](255, 0, 20) or Color3["fromRGB"](255, 25, 40)) local U = K and g:Lerp(Color3["new"](1, 1, 1), o and .75 or .45) or(o and Color3["fromRGB"](255, 225, 225) or Color3["fromRGB"](255, 95, 105)) local n = o and .28 or .22
  local Z = o and .11 or .085
  local R = Mc(qF, 1, "fAst_LookLine_", 7, d, F) local N = Mc(qF, 2, "fAst_LookLine_", 8, d, F) uc(R, u, Y, n, .09, J, o and .22 or .3) uc(N, u, Y, Z, .06, U, .02) local G = Vector3["new"](- A["Z"], 0, A["X"]) local c = 2
  local D = 1.05
  local x = Y - A * c
  local s = x - G * D
  local I = x + G * D
  local L = Mc(qF, 3, "fAst_LookLine_", 7, d, F) local h = Mc(qF, 4, "fAst_LookLine_", 8, d, F) local W = Mc(qF, 5, "fAst_LookLine_", 7, d, F) local v = Mc(qF, 6, "fAst_LookLine_", 8, d, F) uc(L, Y, s, n * .9, .08, J, o and .22 or .3) uc(h, Y, s, Z * .9, .06, U, .02) uc(W, Y, I, n * .9, .08, J, o and .22 or .3) uc(v, Y, I, Z * .9, .06, U, .02)
else
  for j, u in ipairs(qF) do
    if u then
      u["Visible"] = false
    end
  end
end
end
local
function oc(j) if not j or rc[j] then
  return
end
task["defer"](pcall, V, j) local u ={} rc[j] = u
local
function Y(j) if j then
  table["insert"](u, j) table["insert"](c, j)
end
end
local
function F() if j:GetAttribute("IsStunned") == true or j:GetAttribute("IsCarrying") == true or j:GetAttribute("IsCarried") == true or IF(j) then
  return true
end
local u = j:FindFirstChild("CheckInterractable") if u then
  if u:GetAttribute("isVaulting") == true or u:GetAttribute("isBreakingPallet") == true or u:GetAttribute("isBreakingGen") == true then
    return true
  end
end
return false
end
local
function d(u, Y, d) if F() or IF(j) then
  return
end
if not Y and not d then
  Z[j] = tick()
end
if not I["AutoParry"] then
  return
end
if t(N) then
  return
end
if not T() then
  return
end
local e = N["Character"]
local S = e and e:FindFirstChild("HumanoidRootPart") local f = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"] or j:FindFirstChild("Head") if S and f then
  local F = dF(S, f) if F and(F <= hF(j, f, S, u, Y, d) and AF(f, S, F, d)) then
    uF(f["Position"], f)
  end
end
end
pcall(function() local u = setmetatable({},{["__mode"] = "k"}) local F = U[j]
local e = false
if not F then
  F ={["list"] ={};["at"] = tick();["scanning"] = true} U[j] = F e = true
end
local
function S(e) if not vF(e) or u[e] then
  return
end
u[e] = true
if not table["find"](F["list"], e) then
  table["insert"](F["list"], e)
end
local S = e["Enabled"]
local f =(e:GetPropertyChangedSignal("Enabled")):Connect(function() local u = e["Enabled"]
if u and not S then
  n[j] = tick() d(true)
end
S = u
end
) Y(f)
end
if e then
  task["spawn"](function() task["wait"]() if not j or not j["Parent"] then
    return
  end
  bF(j, .0008, function(j) if j and(j["Parent"] and j:IsA("Trail")) then
    S(j)
  end
end
) F["at"] = tick() F["scanning"] = false
end
)
else
  for j, u in ipairs(F["list"]) do
    if u and u["Parent"] then
      S(u)
    end
  end
end
local f = j["DescendantAdded"]:Connect(function(j) if j:IsA("Trail") then
  S(j)
end
end
) Y(f)
end
) pcall(function() for B, P in ipairs({"IsAttacking", "Attacking", "ChainsawRushActive"}) do
  local M =(j:GetAttributeChangedSignal(P)):Connect(function() if j:GetAttribute(P) == true then
    d(true)
  end
end
) Y(M)
end
local u =(j:GetAttributeChangedSignal("Mask")):Connect(function() G[j] = tick()
end
) Y(u) local F =(j:GetAttributeChangedSignal("ActionState")):Connect(function() local u = j:GetAttribute("ActionState") if type(u) == "string" and#u > 0 then
  local j = u:lower() if((j:find("attack") or j:find("swing") or j:find("slash") or j:find("stab"))) and not((j:find("throw") or j:find("bottle") or j:find("poison") or j:find("reload") or j:find("hold") or j:find("charge") or j:find("frenzy") or j:find("uncloak") or j:find("stalk") or j:find("pursuit"))) then
    d(true)
  end
end
end
) Y(F)
end
) local e = false
local
function S(u) if not u or e then
  return
end
e = true
local F = u["AnimationPlayed"]:Connect(function(u) if not I["AutoParry"] then
  return
end
if t(N) then
  return
end
local Y, F, e = FF(u, j) if Y and not e then
  if not F and(((u["WeightTarget"] or 1)) <= .01 and(((u["WeightCurrent"] or 0)) <= .01 and((u["Speed"] or 0)) == 0)) then
    return
  end
  d(false, not F, false)
elseif not e and(not u["Looped"] and((u["Length"] or 0)) == 0) then
  task["defer"](function() if I["AutoParry"] and(u["IsPlaying"] and(j and j["Parent"])) then
    local B, P, M = FF(u, j) if B and not M then
      d(false, not P, false)
    end
  end
end
)
end
end
) Y(F)
end
local f = j:FindFirstChildOfClass("Humanoid") local y = f and f:FindFirstChildOfClass("Animator") if y then
  S(y)
else
  local u = j["DescendantAdded"]:Connect(function(j) if j:IsA("Animator") and not e then
    S(j)
  end
end
) Y(u)
end
local o = j["AncestryChanged"]:Connect(function(u, Y) if not Y then
  local u = rc[j]
  if type(u) == "table" then
    for j, B in ipairs(u) do
      pcall(function() B:Disconnect()
    end
    )
  end
elseif u then
  pcall(function() u:Disconnect()
end
)
end
rc[j] = nil U[j] = nil Z[j] = nil
end
end
) Y(o)
end
pcall(function() local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("PlaySoundClient") if j and j:IsA("RemoteEvent") then
  local u ={["114893943870491"] = true,["70901451546445"] = true,["89569674194238"] = true;["109162624866997"] = true;["134448224935338"] = true,["106733623297543"] = true;["94316462593710"] = true} table["insert"](c, j["OnClientEvent"]:Connect(function(j, Y, F, d, e, y, V, A) if not I["AutoParry"] or t(N) then
    return
  end
  if typeof(Y) ~= "Instance" or not Y:IsA("BasePart") then
    return
  end
  local K =(tostring(j or "")):match("%d+") local g =((K and u[K])) == true
  if not g then
    return
  end
  local J = Y:FindFirstAncestorOfClass("Model") if not J or J == N["Character"] then
    return
  end
  local U = o:GetPlayerFromCharacter(J) local n =(U and(U ~= N and t(U))) or((not U) and Yc(J)) if not n then
    return
  end
  if J:GetAttribute("IsStunned") == true or J:GetAttribute("IsCarrying") == true or IF(J) then
    return
  end
  Z[J] = tick() pcall(function() local j = J:FindFirstChildOfClass("Humanoid") local u = j and j:FindFirstChildOfClass("Animator") if u then
    for j, u in ipairs(u:GetPlayingAnimationTracks()) do
      if not u["Looped"] and(((u["TimePosition"] or 0)) <= .25 and u["Animation"]) then
        local j = u["Animation"]["AnimationId"]:match("%d+") if j and(not f[j] and not S[j]) then
          lc[j] = true
        end
      end
    end
  end
end
) if not T() then
  return
end
local R = N["Character"]
local G = R and R:FindFirstChild("HumanoidRootPart") local c = J:FindFirstChild("HumanoidRootPart") or J["PrimaryPart"]
if G and c then
  local j = dF(G, c) if j and(j <= hF(J, c, G, true, false) and AF(c, G, j)) then
    uF(c["Position"], c)
  end
end
end
))
end
local u = J:FindFirstChild("Remotes") and(J["Remotes"]:FindFirstChild("Killers") and J["Remotes"]["Killers"]:FindFirstChild("Masked")) local Y = u and u:FindFirstChild("alexattack") if Y and Y:IsA("RemoteEvent") then
  table["insert"](c, Y["OnClientEvent"]:Connect(function() if not I["AutoParry"] or t(N) then
    return
  end
  local j, u = Sc() if not j or not u then
    return
  end
  if j:GetAttribute("IsStunned") == true or j:GetAttribute("IsCarrying") == true or IF(j) then
    return
  end
  Z[j] = tick() pcall(function() local u = j:FindFirstChildOfClass("Humanoid") local Y = u and u:FindFirstChildOfClass("Animator") if Y then
    for j, u in ipairs(Y:GetPlayingAnimationTracks()) do
      if not u["Looped"] and(((u["TimePosition"] or 0)) <= .25 and u["Animation"]) then
        local j = u["Animation"]["AnimationId"]:match("%d+") if j and(not f[j] and not S[j]) then
          lc[j] = true
        end
      end
    end
  end
end
) if not T() then
  return
end
local Y = N["Character"]
local F = Y and Y:FindFirstChild("HumanoidRootPart") if F then
  local Y = dF(F, u) if Y and(Y <= hF(j, u, F, true, false) and AF(u, F, Y)) then
    uF(u["Position"], u)
  end
end
end
))
end
end
) local Ac ={}
local Kc = 0
local gc = 0
local Jc = 0
local Uc = false Tc = function() if not I["AutoParry"] then
  return
end
local j = tick() local u = a() local Y = Uc and 0 or(u and .033 or .02) if Y > 0 and(j - gc) < Y then
  return
end
gc = j Uc = false
if t(N) then
  return
end
local F = N["Character"]
local d = F and F:FindFirstChild("HumanoidRootPart") if not d then
  return
end
local e = false
local S = T() local f = F:FindFirstChildOfClass("Humanoid") local y = F:FindFirstChild("CheckInterractable") local V = F:GetAttribute("Knocked") == true or F:GetAttribute("IsCarried") == true or F:GetAttribute("IsHooked") == true or(y and((y:GetAttribute("isVaulting") or y:GetAttribute("isSliding") or y:GetAttribute("isRepairing") or y:GetAttribute("isHealing") or y:GetAttribute("isUnhooking")))) for u, Y in ipairs(o:GetPlayers()) do
  if Y ~= N and(t(Y) and Y["Character"]) then
    e = true
    local u = Y["Character"]
    if not rc[u] then
      oc(u)
    end
    local y = u:FindFirstChild("HumanoidRootPart") or u["PrimaryPart"] or u:FindFirstChild("Head") if y then
      local Y = dF(d, y) if Y and(Y <= 45 and not K) then
        O()
      end
      local e = ZF(u) if Y and Y <=((e and 38 or 28)) then
        Uc = true
      end
      local o = jF() if not o["onlyEquipped"] and(Y and(Y <= 28 and(not V and(f and(f["EquipTool"] and(j - Jc) >=((Y <= 18 and .25 or .75))))))) then
        local u, Y = z(F) if u and(not Y and u:IsA("Tool")) then
          Jc = j pcall(function() f:EquipTool(u)
        end
        )
      end
    end
    if S and(Y and(Y <=((e and 30 or 19)) and AF(y, d, Y))) then
      local j = u:FindFirstChildOfClass("Humanoid") local F = j and j:FindFirstChildOfClass("Animator") local e, S, f = EF(u, F, true) if e and(Y <= hF(u, y, d, true, S, f) and((not f or AF(y, d, Y, true)))) then
        uF(y["Position"], y) return
      end
    end
  end
end
end
if e or not S then
  return
end
local A = tick() if(A - Kc) > 4 then
  Kc = A table["clear"](Ac) for j, u in ipairs(workspace:GetChildren()) do
    if u:IsA("Model") and(u ~= F and(u["Name"] ~= "Map" and(u["Name"] ~= "GameMap" and(u:FindFirstChildOfClass("Humanoid") and((u:FindFirstChild("Killer") or u:FindFirstChild("Lookscriptkiller") or R:HasTag(u, "Killer") or u:GetAttribute("MorphedKiller") ~= nil or u:GetAttribute("RankedMorphedKiller") ~= nil)))))) then
      table["insert"](Ac, u)
    end
  end
end
for j, u in ipairs(Ac) do
  if u and u["Parent"] then
    if not rc[u] then
      oc(u)
    end
    local j = u:FindFirstChild("HumanoidRootPart") or u["PrimaryPart"] or u:FindFirstChild("Head") if j then
      local Y = dF(d, j) if Y and(Y <= 45 and not K) then
        O()
      end
      if Y and Y <= 28 then
        Uc = true
      end
      if Y and(Y <= 18 and AF(j, d, Y)) then
        local F = u:FindFirstChildOfClass("Humanoid") or u:FindFirstChildOfClass("AnimationController") local e = F and F:FindFirstChildOfClass("Animator") local S, f = e and EF(u, e, true) if S and Y <= hF(u, j, d, false, f) then
          uF(j["Position"], j) return
        end
      end
    end
  end
end
end
local nc = game:GetService("HttpService") local Zc = nil
local Rc = nil
local Nc = nil
local Gc = false
local cc = 0
local Dc = 0
local xc = nil
local sc = 0
local
function Ic() if Zc and Zc["Parent"] then
  return Zc, Rc
end
local j = J:FindFirstChild("Remotes") local u = j and j:FindFirstChild("Pallet") if u then
  local j = u:FindFirstChild("PalletDropEvent") if j and j:IsA("RemoteEvent") then
    Zc = j
  end
  local Y = u:FindFirstChild("Dropbindable") if Y and Y:IsA("BindableEvent") then
    Rc = Y
  end
end
return Zc, Rc
end
local
function Lc() if Gc then
  return Nc
end
Gc = true pcall(function() local j = J:FindFirstChild("Modules") local u = j and j:FindFirstChild("Survivors") local Y = u and u:FindFirstChild("PalletDropTargeting") if Y and Y:IsA("ModuleScript") then
  Nc = require(Y)
end
end
) return Nc
end
task["spawn"](function() task["wait"](1.2) pcall(Lc)
end
) local
function hc(j, u, Y) local F = j["CFrame"]:PointToObjectSpace(u) local d =(j["Size"]["X"] * .5) * Y
local e =(j["Size"]["Z"] * .5) * Y
local S = j["Size"]["Y"] * .55
return math["abs"](F["X"]) <= d and(math["abs"](F["Z"]) <= e and math["abs"](F["Y"]) <= S)
end
ac = function() I["AutoPalletStun"] = false
return
end
local
function Wc() if not I["AutoPalletStun"] or t(N) then
  return
end
local j = tick() local u = a() and .05 or .033
if(j - cc) < u then
  return
end
cc = j
if(j - Dc) < .65 then
  return
end
local Y = N["Character"]
local F = Y and Y:FindFirstChild("HumanoidRootPart") local d = Y and Y:FindFirstChildOfClass("Humanoid") if not Y or not F or not d or d["Health"] <= 1 or Y:GetAttribute("Knocked") == true or Y:GetAttribute("IsCarried") == true or Y:GetAttribute("IsHooked") == true or Y:GetAttribute("Trapped") == true or Y:GetAttribute("Rooted") == true or Y:GetAttribute("Dying") == true or N:GetAttribute("IsDead") == true or R:HasTag(F, "doing action") then
  return
end
local e = Y:FindFirstChild("CheckInterractable") if e then
  if e:GetAttribute("isDroppingPallet") or e:GetAttribute("isVaulting") or e:GetAttribute("isSliding") or e:GetAttribute("isRepairing") or e:GetAttribute("isHealing") or e:GetAttribute("isUnhooking") or e:GetAttribute("isExiting") then
    return
  end
end
local S, f = Sc() if not S or not f or not f["Parent"] then
  return
end
if S:GetAttribute("IsStunned") == true or S:GetAttribute("Pursuit") == true or S:GetAttribute("LakeMist") == true then
  return
end
if((F["Position"] - f["Position"]))["Magnitude"] > 22 then
  return
end
local y, V = Ic() if not y then
  return
end
local o ={}
local A = xc
if not A or(j - sc) >= 1.5 then
  local u, Y = pcall(function() return R:GetTagged("PalletPoint")
end
) if u and type(Y) == "table" then
  A = Y xc = Y sc = j
else
  return
end
end
local K ={}
for j, u in ipairs(A) do
  if u and(u["Parent"] and u:IsA("BasePart")) then
    local j = u["Parent"]
    local Y =((j["Name"] == "Intact" and(j["Parent"] and j["Parent"]:IsA("Model")))) and j["Parent"] or j
    if Y and Y:IsA("Model") then
      local j = Y:FindFirstChild("Intact") local d = j and j:FindFirstChild("Pallet") local e =(tostring(Y:GetAttribute("State") or Y:GetAttribute("PalletState") or "")):lower() local S =((e ~= "dropped" and(e ~= "broken" and e ~= "falling"))) and((not d or not d:IsA("BasePart") or d["CanCollide"] == true)) if S then
        local j = u["Position"] - F["Position"]
        if math["abs"](j["Y"]) <= 5.5 and j["Magnitude"] <= 9.2 then
          local j = K[Y]
          if not j then
            j ={} K[Y] = j
          end
          table["insert"](j, u)
        end
      end
    end
  end
end
for j, u in pairs(K) do
  local Y = false
  for j, u in ipairs(u) do
    if((u["Position"] - F["Position"]))["Magnitude"] <= 6.2 then
      Y = true
      break
    end
  end
  if not Y and#u >= 2 then
    local j = u[1]["Position"]
    local d = u[2]["Position"] - j
    local e = d:Dot(d) if e > .01 then
      local u = j + d * math["clamp"](((F["Position"] - j)):Dot(d) / e, 0, 1) if((F["Position"] - u))["Magnitude"] < 3.8 then
        Y = true
      end
    end
  end
  if Y then
    o[j] = u
  end
end
local g = w() local J = f["AssemblyLinearVelocity"] or Vector3["zero"]
local U = Vector3["new"](J["X"], 0, J["Z"]) local n = S:FindFirstChildOfClass("Humanoid") local Z = n and n:FindFirstChildOfClass("Animator") local G = EF(S, Z, false) local c = G or(U["Magnitude"] >= 22.5) or(n and n["WalkSpeed"] >= 23) or(S:GetAttribute("IsAttacking") == true) or(S:GetAttribute("Attacking") == true) local D = math["clamp"](g + .22, .2, .38) local x = c and math["clamp"](g + .3, .28, .48) or D
local s = U
if c and U["Magnitude"] < 26 then
  local j = f["CFrame"]["LookVector"]
  local u = Vector3["new"](j["X"], 0, j["Z"]) local Y =(U["Magnitude"] > 1 and U["Unit"]) or(u["Magnitude"] > .05 and u["Unit"]) if Y then
    s = Y * 27
  end
elseif not c and U["Magnitude"] >= 8 then
  local j = tonumber(S:GetAttribute("Speed")) or 18.7
  if U["Magnitude"] < j then
    s = U["Unit"] * j
  end
end
local L = f["Position"]
local h = c and 1.12 or 1.06
local W = c and 1.12 or 1.04
local v = c and 12.5 or 7.5
for u, S in pairs(o) do
  local f = u:FindFirstChild("hitbox") or u:FindFirstChild("HitBox") if f and f:IsA("BasePart") then
    local u = math["huge"]
    for j, Y in ipairs(S) do
      local d =((Y["Position"] - F["Position"]))["Magnitude"]
      if d < u then
        u = d
      end
    end
    local o =(u < math["huge"]) and math["clamp"](u / 26, 0, .08) or 0
    local A = math["min"](x + o, c and .52 or .42) local K = Vector3["new"](f["Position"]["X"] - L["X"], 0, f["Position"]["Z"] - L["Z"]) local g = K["Magnitude"]
    local J =(s["Magnitude"] > 1.5) and((g <= v) and((g < 2.2 or K["Unit"]:Dot(s["Unit"]) > .55))) local U = hc(f, L, h) if not U and J then
      for j, B in ipairs({.25, .5; .75; 1}) do
        local P = L + s *((A * B)) if hc(f, P, W) then
          U = true
          break
        end
      end
    end
    if U then
      local u = nil
      local f = Lc() if f and type(f["choose"]) == "function" then
        local j, Y = pcall(f["choose"], S, F["Position"], d["MoveDirection"], F["AssemblyLinearVelocity"], nil) if j and typeof(Y) == "Instance" then
          u = Y
        end
      end
      if not u then
        local j = math["huge"]
        for Y, d in ipairs(S) do
          local e =((d["Position"] - F["Position"]))["Magnitude"]
          if e < j then
            j = e u = d
          end
        end
      end
      if u then
        Dc = j
        local S = nc:GenerateGUID(false) if e then
          pcall(function() e:SetAttribute("isDroppingPallet", true) e:SetAttribute("PalletDropRequestId", S)
        end
        )
      end
      pcall(function() y:FireServer(u, F["Position"], d["MoveDirection"], S, Y)
    end
    ) if V then
      pcall(function() V:Fire(u, S)
    end
    )
  end
  return
end
end
end
end
end
table["insert"](c, N["CharacterAdded"]:Connect(function(j) L() _G["_fAstParryActiveUntil"] = 0 u = 0 Y = false
if K and K["tool"] then
  local u = K["tool"]
  if not u["Parent"] or(j and(not u:IsDescendantOf(j) and not u:IsDescendantOf(N))) then
    K = nil
  end
end
task["delay"](1.5, function() if I["AutoParry"] and(N["Character"] == j and X(j)) then
  pcall(O)
end
end
) task["delay"](3.5, function() if I["AutoParry"] and(N["Character"] == j and(not K and X(j))) then
  pcall(O)
end
end
)
end
)) for j, u in ipairs(o:GetPlayers()) do
  if u ~= N then
    if t(u) and u["Character"] then
      oc(u["Character"])
    end
    local j = u["CharacterAdded"]:Connect(function(j) task["wait"](.5) if j["Parent"] and t(u) then
      oc(j) return
    end
    task["wait"](1.5) if j["Parent"] and t(u) then
      oc(j)
    end
  end
  ) table["insert"](c, j)
end
end
local vc = o["PlayerAdded"]:Connect(function(j) local u = j["CharacterAdded"]:Connect(function(u) task["wait"](.5) if t(j) then
  oc(u)
end
end
) table["insert"](c, u)
end
) table["insert"](c, vc)

;(function()
    local pending = setmetatable({}, { __mode = "k" })
    local hooked = setmetatable({}, { __mode = "k" })
    local lastScan = 0
    local step

    local function hook(model)
        local hum = model:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if not animator or hooked[animator] then return end
        hooked[animator] = true
        table.insert(c, animator.AnimationPlayed:Connect(function(track)
            if not Settings.AutoParry or not Settings.ParryV2 then return end
            local ok, isAttack, _, ignore = pcall(FF, track, model)
            if ok and isAttack and not ignore then
                pending[model] = { track = track, expire = tick() + 0.9 }
                pcall(step) -- langsung dicek di frame yang sama, tanpa menunggu Heartbeat
            end
        end))
    end

    step = function()
        if not Settings.AutoParry or not Settings.ParryV2 or t(N) or Fc() then return end
        local now = tick()
        if now - lastScan >= 0.5 then
            lastScan = now
            for _, p in ipairs(o:GetPlayers()) do
                if p ~= N and p.Character and t(p) then hook(p.Character) end
            end
        end

        local ch = N.Character
        local me = ch and ch:FindFirstChild("HumanoidRootPart")
        if not me then return end

        local ok, ping = pcall(N.GetNetworkPing, N)
        local lead = math.clamp((ok and ping or 0.05) * 2 + 0.06, 0.08, 0.3)

        for model, info in pairs(pending) do
            local kr = model:FindFirstChild("HumanoidRootPart")
            if now > info.expire or not kr or not info.track.IsPlaying
                or model:GetAttribute("IsStunned") == true or model:GetAttribute("IsCarrying") == true then
                pending[model] = nil
            else
                local offset = (kr.Position + kr.AssemblyLinearVelocity * lead)
                    - (me.Position + me.AssemblyLinearVelocity * lead)
                local predicted = Vector3.new(offset.X, 0, offset.Z).Magnitude
                local dist = dF(me, kr)
                if dist and math.abs(offset.Y) < 7 then
                    local near = math.min(dist, predicted)
                    local range = hF(model, kr, me, false, false)
                    if near <= range + Settings.ParryEarly and (near <= 6 or AF(kr, me, math.min(near, range))) and T() then
                        pending[model] = nil
                        uF(kr.Position, kr)
                    end
                end
            end
        end
    end

    table.insert(c, RunService.Heartbeat:Connect(function()
        if not App.destroyed then pcall(step) end
    end))
end)()
end
))()
end

    local lastHc = 0
    track(RunService.Heartbeat:Connect(function()
        if App.destroyed or not Settings.AutoParry then return end
        pcall(Tc)
        local now = tick()
        if now - lastHc >= (a() and 0.05 or 0.025) then
            lastHc = now
            pcall(Hc)
        end
    end))

    local function parryCleanup(stopTracks)
        local ch = N.Character
        if not ch or not ch.Parent then return end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local root = ch:FindFirstChild("HumanoidRootPart")
        if (tonumber(_G["_fAstParryActiveUntil"]) or 0) > tick() then return end
        local down = ch:GetAttribute("Knocked") == true or ch:GetAttribute("IsCarried") == true
            or ch:GetAttribute("IsHooked") == true
        if down then return end
        local inter = ch:FindFirstChild("CheckInterractable")
        local busy = inter and (inter:GetAttribute("isVaulting") == true or inter:GetAttribute("isSliding") == true
            or inter:GetAttribute("isRepairing") == true or inter:GetAttribute("isHealing") == true
            or inter:GetAttribute("isUnhooking") == true)
        if busy then return end
        pcall(function()
            if root and R:HasTag(root, "doing action") then R:RemoveTag(root, "doing action") end
            if ch:GetAttribute("overridelookscript") == true then ch:SetAttribute("overridelookscript", false) end
            if hum and not hum.AutoRotate then hum.AutoRotate = true end
            if stopTracks and hum then
                local animator = hum:FindFirstChildOfClass("Animator")
                if animator then
                    for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                        local nm = ((tr.Animation and tr.Animation.Name) or tr.Name or ""):lower()
                        if nm:find("parry") then tr:Stop(0.1) end
                    end
                end
            end
        end)
    end
    local wasActive = false
    track(RunService.Heartbeat:Connect(function()
        if App.destroyed or not Settings.AutoParry then return end
        local active = (tonumber(_G["_fAstParryActiveUntil"]) or 0) > tick()
        if wasActive and not active then
            task.delay(0.25, function() parryCleanup(false) end)
            task.delay(0.9, function() parryCleanup(true) end)
        end
        wasActive = active
    end))

    local function chain(key, fn)
        local prev = App.settingCallbacks[key]
        App.settingCallbacks[key] = function(...)
            if prev then pcall(prev, ...) end
            fn(...)
        end
    end
    chain("AutoParry", function(on)
        if on and type(_G["_fAstEnsureParryClientHook"]) == "function" then
            pcall(_G["_fAstEnsureParryClientHook"])
        end
        pcall(Hc, true)
    end)
    for _, key in ipairs({ "ParrySpeed", "ParryRange", "ParryMode" }) do
        chain(key, function()
            if Settings.AutoParry then pcall(Hc, true) end
        end)
    end
    task.delay(1.2, function()
        if Settings.AutoParry and type(_G["_fAstEnsureParryClientHook"]) == "function" then
            pcall(_G["_fAstEnsureParryClientHook"])
        end
    end)
    table.insert(App.cleanupCallbacks, function()
        _G["_fAstParryActiveUntil"] = 0
        pcall(Hc, true)
    end)
end)

task.delay(0.8, function()
    if App.Config and not App.destroyed then
        pcall(App.Config.autoLoad)
    end
end)
