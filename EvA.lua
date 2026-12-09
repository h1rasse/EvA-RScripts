local EvA = {}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local ProtectGui = function(gui)
    local protector = (syn and syn.protect_gui) or protectgui
    if type(protector) == "function" then pcall(protector, gui) end
end
local function resolveParent()
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    local coreGui = game:GetService("CoreGui")
    if type(cloneref) == "function" then
        local ok, result = pcall(cloneref, coreGui)
        if ok and result then coreGui = result end
    end
    local ok = pcall(function() return coreGui.Name end)
    if ok then return coreGui end
    return LocalPlayer:WaitForChild("PlayerGui")
end
local Parent = resolveParent()

local function attachGui(gui)
    local ok = pcall(function() gui.Parent = Parent end)
    if ok and gui.Parent then return true end
    local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        local fallbackOk = pcall(function() gui.Parent = playerGui end)
        return fallbackOk and gui.Parent ~= nil
    end
    return false
end

local Themes = {
    Glass = {
        Bg = Color3.fromRGB(18, 23, 31), Surface = Color3.fromRGB(224, 235, 248), Surface2 = Color3.fromRGB(236, 244, 252), Border = Color3.fromRGB(255, 255, 255), Text = Color3.fromRGB(22, 31, 42), TextDim = Color3.fromRGB(81, 99, 118), Accent = Color3.fromRGB(61, 224, 208), BgTransparency = 0.38, SurfaceTransparency = 0.42, Corner = 22
    },
    GlassDark = {
        Bg = Color3.fromRGB(10, 14, 20), Surface = Color3.fromRGB(42, 51, 63), Surface2 = Color3.fromRGB(57, 68, 82), Border = Color3.fromRGB(255, 255, 255), Text = Color3.fromRGB(245, 249, 255), TextDim = Color3.fromRGB(177, 190, 207), Accent = Color3.fromRGB(61, 224, 208), BgTransparency = 0.28, SurfaceTransparency = 0.38, Corner = 22
    },
    Dark = {
        Bg = Color3.fromRGB(13, 15, 14),
        Surface = Color3.fromRGB(19, 22, 20),
        Surface2 = Color3.fromRGB(27, 31, 28),
        Border = Color3.fromRGB(53, 61, 55),
        Text = Color3.fromRGB(236, 242, 236),
        TextDim = Color3.fromRGB(145, 157, 147),
        Accent = Color3.fromRGB(184, 243, 74)
    },
    Light = {
        Bg = Color3.fromRGB(242, 244, 240),
        Surface = Color3.fromRGB(250, 251, 248),
        Surface2 = Color3.fromRGB(231, 235, 229),
        Border = Color3.fromRGB(196, 204, 194),
        Text = Color3.fromRGB(26, 31, 27),
        TextDim = Color3.fromRGB(100, 112, 101),
        Accent = Color3.fromRGB(113, 157, 35)
    }
}

local Icons = {
    -- Isi Image dengan asset ID Lucide milikmu sendiri; placeholder sengaja kosong agar tidak memakai ID tebakan.
    home = {Image = "", Placeholder = true}, settings = {Image = "", Placeholder = true}, eye = {Image = "", Placeholder = true}, user = {Image = "", Placeholder = true}, crosshair = {Image = "", Placeholder = true}, zap = {Image = "", Placeholder = true}, shield = {Image = "", Placeholder = true}, ["sliders-horizontal"] = {Image = "", Placeholder = true}, x = {Image = "", Placeholder = true}, minus = {Image = "", Placeholder = true}, ["chevron-down"] = {Image = "", Placeholder = true}, check = {Image = "", Placeholder = true}, bell = {Image = "", Placeholder = true}, search = {Image = "", Placeholder = true}, folder = {Image = "", Placeholder = true}, save = {Image = "", Placeholder = true}, ["trash-2"] = {Image = "", Placeholder = true}, lock = {Image = "", Placeholder = true}, play = {Image = "", Placeholder = true}, ["map-pin"] = {Image = "", Placeholder = true}, info = {Image = "", Placeholder = true}, warning = {Image = "", Placeholder = true}, error = {Image = "", Placeholder = true}, plus = {Image = "", Placeholder = true}, menu = {Image = "", Placeholder = true}, close = {Image = "", Placeholder = true}, refresh = {Image = "", Placeholder = true}, upload = {Image = "", Placeholder = true}, download = {Image = "", Placeholder = true}, star = {Image = "", Placeholder = true}
}

function Icons.Get(name)
    if type(name) ~= "string" or name == "" then return nil end
    if name:sub(1, 7) == "lucide:" then return Icons[name:sub(8)] or {Image = "", Placeholder = true} end
    if name:sub(1, 13) == "rbxassetid://" then return {Image = name} end
    return Icons[name] or {Image = "", Placeholder = true}
end

function Icons.Load(url)
    if type(url) ~= "string" or type(game.HttpGet) ~= "function" then return false end
    local ok, raw = pcall(function() return game:HttpGet(url) end)
    if not ok then return false end
    local decodedOk, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
    if not decodedOk or type(decoded) ~= "table" then return false end
    for name, data in pairs(decoded) do if type(data) == "table" and type(data.Image) == "string" then Icons[name] = data end end
    return true
end

local function merge(base, extra)
    local result = {}
    for key, value in pairs(base) do result[key] = value end
    for key, value in pairs(extra or {}) do result[key] = value end
    return result
end

local function mergeTheme(base, extra)
    local result = merge(base, extra)
    local aliases = {Background = "Bg", Muted = "TextDim", Accent2 = "Accent", Positive = "Accent", Warning = "Accent", Negative = "Accent"}
    for oldName, newName in pairs(aliases) do
        if extra and extra[oldName] ~= nil then result[newName] = extra[oldName] end
        result[oldName] = nil
    end
    return result
end

local function tween(instance, properties, duration)
    local animation = TweenService:Create(instance, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), properties)
    animation:Play()
    return animation
end

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do pcall(function() object[key] = value end) end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function stroke(parent, color, transparency)
    return create("UIStroke", {Color = color, Transparency = transparency or 0, Thickness = 1}, parent)
end

local function padding(parent, left, top, right, bottom)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0), PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or left or 0), PaddingBottom = UDim.new(0, bottom or top or 0)
    }, parent)
end

local function createIcon(parent, icon, theme, size, zIndex)
    local data = Icons.Get(icon)
    if not data then return nil end
    local holder = create("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(size or 18, size or 18), ZIndex = zIndex or 1}, parent)
    if data.Image and data.Image ~= "" then
        local image = create("ImageLabel", {BackgroundTransparency = 1, Image = data.Image, ImageColor3 = theme.Text, Size = UDim2.fromScale(1, 1), ZIndex = zIndex or 1}, holder)
        if data.RectOffset then image.ImageRectOffset = data.RectOffset end
        if data.RectSize then image.ImageRectSize = data.RectSize end
    else
        local fallback = create("Frame", {BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(math.max(8, (size or 18) / 2), math.max(8, (size or 18) / 2)), ZIndex = zIndex or 1}, holder)
        corner(fallback, 2)
        stroke(fallback, theme.Accent, 0.15)
    end
    return holder
end

local function bindHover(button, normal, hovered)
    local outline = button:FindFirstChildOfClass("UIStroke")
    local scale = button:FindFirstChildOfClass("UIScale")
    if not scale then scale = Instance.new("UIScale"); scale.Scale = 1; scale.Parent = button end
    button.MouseEnter:Connect(function() if outline then tween(outline, {Color = hovered}, 0.12) end end)
    button.MouseLeave:Connect(function() if outline then tween(outline, {Color = normal}, 0.16) end end)
    button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then tween(scale, {Scale = 0.97}, 0.08) end end)
    button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then tween(scale, {Scale = 1}, 0.12) end end)
end

local function safeConfigName(name)
    return tostring(name or "EvAConfig"):gsub("[^%w_%-]", "_")
end

function EvA:CreateWindow(options)
    options = options or {}
    local window = {
        Title = options.Title or options.Name or "EvA",
        Size = options.Size or UDim2.fromOffset(590, 460),
        Theme = mergeTheme(Themes.Glass, options.Theme),
        ThemeName = options.ThemeName or "Glass",
        ConfigName = safeConfigName(options.ConfigName or "EvAConfig"),
        Tabs = {},
        ActiveTab = nil,
        Minimized = false,
        Visible = true,
        Elements = {}
    }

    if type(options.Theme) == "string" and Themes[options.Theme] then
        window.ThemeName = options.Theme
        window.Theme = mergeTheme(Themes[options.Theme])
    elseif type(options.ThemeName) == "string" and Themes[options.ThemeName] then
        window.ThemeName = options.ThemeName
        window.Theme = mergeTheme(Themes[options.ThemeName], type(options.Theme) == "table" and options.Theme or nil)
    end

    local gui = create("ScreenGui", {
        Name = "EvA_" .. HttpService:GenerateGUID(false),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Enabled = true,
        DisplayOrder = 999
    })
    ProtectGui(gui)
    if not attachGui(gui) then pcall(function() gui.Parent = LocalPlayer:WaitForChild("PlayerGui", 5) end) end
    window.Gui = gui
    local blurEffect
    -- BlurEffect mengaburkan seluruh layar game, bukan hanya area di belakang Window.
    local function setBlur(enabled)
        if not options.Blur then return end
        if enabled and not blurEffect then
            blurEffect = Instance.new("BlurEffect")
            blurEffect.Name = "EvA_BackgroundBlur"
            blurEffect.Size = math.clamp(options.BlurSize or 10, 8, 12)
            blurEffect.Parent = Lighting
        elseif not enabled and blurEffect then
            blurEffect:Destroy()
            blurEffect = nil
        end
    end
    setBlur(true)

    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
    local mobile = options.Mobile == true or (UserInputService.TouchEnabled and (not UserInputService.KeyboardEnabled or viewport.X < 900))
    local inset = Vector2.new(0, 0)
    pcall(function() inset = GuiService:GetGuiInset() end)
    local safeTop = inset.Y + 8
    local safeBottom = math.max(safeTop + 240, viewport.Y - 8)
    local availableHeight = math.max(240, safeBottom - safeTop - 8)
    local requestedHeight = mobile and math.max(240, viewport.Y - 34) or math.clamp(window.Size.Y.Offset, 280, 680)
    local height = math.min(requestedHeight, math.min(mobile and 500 or 680, availableHeight))
    local availableWidth = math.max(280, viewport.X - 8)
    local requestedWidth = mobile and math.max(280, viewport.X - 28) or math.clamp(window.Size.X.Offset, 420, 760)
    local width = math.min(requestedWidth, math.min(mobile and 360 or 760, availableWidth))
    local centerY = (safeTop + safeBottom) / 2

    local shadow = create("Frame", {Name = "Shadow", BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.86, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(viewport.X / 2, centerY + 5), Size = UDim2.fromOffset(width + 12, height + 12), ZIndex = 1}, gui)
    corner(shadow, window.Theme.Corner or 8)

    local root = create("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(viewport.X / 2, centerY),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = window.Theme.Bg,
        BackgroundTransparency = window.Theme.BgTransparency or 0,
        BorderSizePixel = 0,
        ZIndex = 2,
        ClipsDescendants = true
    }, gui)
    corner(root, window.Theme.Corner or 8)
    stroke(root, window.Theme.Border, 0.7)
    local glassShine = create("Frame", {BackgroundTransparency = 1, BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 0}, root)
    corner(glassShine, window.Theme.Corner or 8)
    window.Root = root

    local top = create("Frame", {Name = "Topbar", Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = window.Theme.Surface, BackgroundTransparency = window.Theme.SurfaceTransparency or 0, BorderSizePixel = 0, ZIndex = 3}, root)
    corner(top, window.Theme.Corner or 8)
    local topMask = create("Frame", {Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -16), BackgroundColor3 = window.Theme.Surface, BackgroundTransparency = window.Theme.SurfaceTransparency or 0, BorderSizePixel = 0}, top)
    local title = create("TextLabel", {Text = string.upper(window.Title), Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = window.Theme.Text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -110, 1, 0)}, top)
    local titleRule = create("Frame", {BackgroundColor3 = window.Theme.Accent, BorderSizePixel = 0, Position = UDim2.fromOffset(18, 41), Size = UDim2.fromOffset(24, 2)}, top)
    local minimize = create("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.new(1, -72, 0, 0), Size = UDim2.fromOffset(34, 54)}, top)
    local close = create("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.new(1, -38, 0, 0), Size = UDim2.fromOffset(34, 54)}, top)
    create("Frame", {BackgroundColor3 = window.Theme.TextDim, BorderSizePixel = 0, Position = UDim2.fromOffset(9, 26), Size = UDim2.fromOffset(16, 2), ZIndex = 4}, minimize)
    create("Frame", {BackgroundColor3 = window.Theme.TextDim, BorderSizePixel = 0, Position = UDim2.fromOffset(9, 26), Size = UDim2.fromOffset(16, 2), Rotation = 45, ZIndex = 4}, close)
    create("Frame", {BackgroundColor3 = window.Theme.TextDim, BorderSizePixel = 0, Position = UDim2.fromOffset(9, 26), Size = UDim2.fromOffset(16, 2), Rotation = -45, ZIndex = 4}, close)
    stroke(minimize, window.Theme.Border, 1)
    stroke(close, window.Theme.Border, 1)
    window.Topbar = top
    window.TitleLabel = title
    window.MinimizeButton = minimize
    window.CloseButton = close

    local tabsPanel = create("Frame", {Name = "Tabs", Size = UDim2.new(0, mobile and 104 or 132, 1, -54), Position = UDim2.fromOffset(0, 54), BackgroundColor3 = window.Theme.Surface, BackgroundTransparency = window.Theme.SurfaceTransparency or 0, BorderSizePixel = 0}, root)
    local tabsScroll = create("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -16), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = window.Theme.Border}, tabsPanel)
    padding(tabsScroll, 9, 12, 9, 12)
    local tabsLayout = create("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, tabsScroll)

    local content = create("Frame", {Name = "Content", Size = UDim2.new(1, -(mobile and 104 or 132), 1, -54), Position = UDim2.new(0, mobile and 104 or 132, 0, 54), BackgroundColor3 = window.Theme.Bg, BackgroundTransparency = window.Theme.BgTransparency or 0, BorderSizePixel = 0}, root)
    local contentScroll = create("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = window.Theme.Border}, content)
    padding(contentScroll, 15, 15, 15, 30)
    local contentLayout = create("UIListLayout", {Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder}, contentScroll)
    window.Content = contentScroll

    local notifications = create("Frame", {Name = "Notifications", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18), Size = UDim2.fromOffset(mobile and math.min(width - 36, 360) or 340, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, gui)
    local notificationLayout = create("UIListLayout", {Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder}, notifications)
    window.Notifications = notifications

    local dragging, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, root.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local x = math.clamp(startPos.X.Offset + delta.X, width / 2 + 4, viewport.X - width / 2 - 4)
            local y = math.clamp(startPos.Y.Offset + delta.Y, safeTop + height / 2, safeBottom - height / 2)
            root.Position = UDim2.fromOffset(x, y)
            shadow.Position = UDim2.fromOffset(x, y + 5)
        end
    end)

    local function setVisible(value)
        window.Visible = value
        setBlur(value)
        if value then
            root.Visible = true
            root.Size = UDim2.fromOffset(width - 18, height - 18)
            tween(root, {Size = UDim2.fromOffset(width, height)}, 0.22)
        else
            tween(root, {Size = UDim2.fromOffset(width - 18, height - 18)}, 0.18).Completed:Connect(function() root.Visible = false end)
        end
    end
    function window:Toggle() setVisible(not window.Visible) end
    function window:SetVisible(value) setVisible(value) end
    function window:Destroy() gui:Destroy() end
    function window:SetTheme(theme, custom)
        if type(theme) == "table" then window.Theme = mergeTheme(window.Theme, theme) elseif Themes[theme] then window.Theme = mergeTheme(Themes[theme]) elseif custom then window.Theme = mergeTheme(window.Theme, custom) end
        window:RefreshTheme()
    end
    function window:RefreshTheme()
        root.BackgroundColor3 = window.Theme.Bg
        root.BackgroundTransparency = window.Theme.BgTransparency or 0
        top.BackgroundColor3 = window.Theme.Surface
        top.BackgroundTransparency = window.Theme.SurfaceTransparency or 0
        topMask.BackgroundColor3 = window.Theme.Surface
        topMask.BackgroundTransparency = window.Theme.SurfaceTransparency or 0
        tabsPanel.BackgroundColor3 = window.Theme.Surface
        tabsPanel.BackgroundTransparency = window.Theme.SurfaceTransparency or 0
        content.BackgroundColor3 = window.Theme.Bg
        content.BackgroundTransparency = window.Theme.BgTransparency or 0
        title.TextColor3 = window.Theme.Text
        titleRule.BackgroundColor3 = window.Theme.Accent
        for _, object in ipairs(window.Elements) do
            if object.ThemeRefresh then object:ThemeRefresh(window.Theme) end
        end
    end
    function window:Notify(data, duration)
        if type(data) == "string" then data = {Title = "EvA", Content = data} end
        data = data or {}
        local kind = string.lower(data.Type or "info")
        local color = window.Theme.Accent
        if kind == "warn" or kind == "warning" then color = window.Theme.Accent elseif kind == "error" then color = window.Theme.Accent elseif kind == "success" then color = window.Theme.Accent end
        local lifespan = data.Duration or duration or 4
        local card = create("Frame", {Size = UDim2.new(1, 0, 0, 72), Position = UDim2.new(1, 20, 0, 0), BackgroundColor3 = window.Theme.Surface, BorderSizePixel = 0, BackgroundTransparency = 1}, notifications)
        corner(card, 9)
        local bar = create("Frame", {Size = UDim2.fromOffset(3, 72), BackgroundColor3 = color, BorderSizePixel = 0}, card)
        local heading = create("TextLabel", {Text = data.Title or "Notification", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = window.Theme.Text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -24, 0, 18)}, card)
        if data.Icon then local notificationIcon = createIcon(card, data.Icon, window.Theme, 16, 2); if notificationIcon then notificationIcon.Position = UDim2.fromOffset(16, 10); heading.Position = UDim2.fromOffset(38, 10); heading.Size = UDim2.new(1, -46, 0, 18) end end
        local body = create("TextLabel", {Text = tostring(data.Content or data.Message or ""), Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = window.Theme.TextDim, BackgroundTransparency = 1, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(16, 31), Size = UDim2.new(1, -24, 0, 32)}, card)
        local progress = create("Frame", {BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2)}, card)
        tween(card, {BackgroundTransparency = 0, Position = UDim2.new(0, 0, 0, 0)}, 0.2)
        tween(progress, {Size = UDim2.new(0, 0, 0, 2)}, lifespan)
        task.delay(lifespan, function()
            if card.Parent then
                local out = tween(card, {BackgroundTransparency = 1, Position = UDim2.new(1, 20, 0, 0)}, 0.2)
                out.Completed:Connect(function() card:Destroy() end)
            end
        end)
        return card
    end
    function window:SaveConfig(name)
        if not writefile then return false, "writefile unavailable" end
        local config = {}
        for _, element in ipairs(window.Elements) do if element.GetValue and element.ConfigKey then config[element.ConfigKey] = element:GetValue() end end
        local okSave, encoded = pcall(function() return HttpService:JSONEncode(config) end)
        if not okSave then return false, encoded end
        local okWrite, result = pcall(writefile, safeConfigName(name or window.ConfigName) .. ".json", encoded)
        return okWrite, result
    end
    function window:LoadConfig(name)
        if not readfile or not isfile then return false, "readfile/isfile unavailable" end
        local path = safeConfigName(name or window.ConfigName) .. ".json"
        if not isfile(path) then return false, "config not found" end
        local okRead, raw = pcall(readfile, path)
        if not okRead then return false, raw end
        local okDecode, config = pcall(function() return HttpService:JSONDecode(raw) end)
        if not okDecode then return false, config end
        for _, element in ipairs(window.Elements) do if element.ConfigKey and config[element.ConfigKey] ~= nil and element.SetValue then element:SetValue(config[element.ConfigKey], true) end end
        return true
    end

    minimize.MouseButton1Click:Connect(function()
        window.Minimized = not window.Minimized
        tabsPanel.Visible = not window.Minimized
        content.Visible = not window.Minimized
        local target = window.Minimized and 54 or height
        tween(root, {Size = UDim2.fromOffset(width, target)}, 0.2)
    end)
    close.MouseButton1Click:Connect(function() window:SetVisible(false) end)
    bindHover(minimize, window.Theme.Surface, window.Theme.Surface2)
    bindHover(close, window.Theme.Surface, window.Theme.Surface2)

    local keybind = options.Keybind or options.ToggleKey or Enum.KeyCode.RightShift
    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == keybind then window:Toggle() end
    end)

    if mobile then
        local floating = create("TextButton", {Name = "MobileToggle", Text = "E", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = window.Theme.Text, AutoButtonColor = false, BackgroundColor3 = window.Theme.Accent, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromOffset(viewport.X - 14, viewport.Y - 14), Size = UDim2.fromOffset(44, 44), ZIndex = 90}, gui)
        corner(floating, 22)
        stroke(floating, window.Theme.Border, 0.1)
        floating.MouseButton1Click:Connect(function() window:Toggle() end)
        local floatingDragging, floatingStart, floatingPosition
        floating.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                floatingDragging, floatingStart, floatingPosition = true, input.Position, floating.Position
                input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then floatingDragging = false end end)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if floatingDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - floatingStart
                local x = math.clamp(floatingPosition.X.Offset + delta.X, 28, viewport.X - 28)
                local y = math.clamp(floatingPosition.Y.Offset + delta.Y, safeTop + 28, safeBottom - 28)
                floating.Position = UDim2.fromOffset(x, y)
            end
        end)
        window.MobileToggle = floating
    end

    function window:CreateTab(name, icon)
        if type(name) == "table" then icon = name.Icon; name = name.Name or name.Title or "Tab" end
        local tab = {Name = name, Elements = {}}
        local tabButton = create("TextButton", {Text = string.upper(tostring(name)), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = window.Theme.TextDim, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, BackgroundColor3 = window.Theme.Surface, Size = UDim2.new(1, 0, 0, 40)}, tabsScroll)
        corner(tabButton, 4)
        stroke(tabButton, window.Theme.Border, 1)
        padding(tabButton, icon and 36 or 14, 0, 6, 0)
        if icon then local tabIcon = createIcon(tabButton, icon, window.Theme, 16, 4); if tabIcon then tabIcon.Position = UDim2.fromOffset(10, 12) end end
        local tabIndicator = create("Frame", {BackgroundColor3 = window.Theme.Accent, BorderSizePixel = 0, Position = UDim2.fromOffset(5, 12), Size = UDim2.fromOffset(3, 16), Visible = false}, tabButton)
        corner(tabIndicator, 2)
        local page = create("Frame", {Name = tostring(name), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false}, contentScroll)
        local pageLayout = create("UIListLayout", {Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder}, page)
        tab.Button, tab.Page, tab.Indicator = tabButton, page, tabIndicator
        function tab:Select()
            for _, other in ipairs(window.Tabs) do
                other.Page.Visible = false
                tween(other.Button, {BackgroundColor3 = window.Theme.Surface, TextColor3 = window.Theme.TextDim}, 0.14)
                if other.Indicator then other.Indicator.Visible = false end
            end
            tab.Page.Visible = true
            tween(tab.Button, {BackgroundColor3 = window.Theme.Surface, TextColor3 = window.Theme.Accent}, 0.16)
            tabIndicator.Visible = true
            window.ActiveTab = tab
        end
        tabButton.MouseButton1Click:Connect(function() tab:Select() end)
        bindHover(tabButton, window.Theme.Surface, window.Theme.Surface2)
        function tab:CreateSection(sectionName)
            local sectionIcon
            if type(sectionName) == "table" then sectionIcon = sectionName.Icon; sectionName = sectionName.Name or "Section" end
            local section = {Name = sectionName, Page = page}
            local header = create("TextLabel", {Text = string.upper(tostring(sectionName)), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = window.Theme.TextDim, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 20)}, page)
            if sectionIcon then local sectionIconObject = createIcon(header, sectionIcon, window.Theme, 16, 1); if sectionIconObject then sectionIconObject.Position = UDim2.fromOffset(0, 2); header.TextXAlignment = Enum.TextXAlignment.Left; padding(header, 24, 0, 0, 0) end end
            function section:CreateButton(config) return tab:CreateButton(config) end
            function section:CreateToggle(config) return tab:CreateToggle(config) end
            function section:CreateSlider(config) return tab:CreateSlider(config) end
            function section:CreateDropdown(config) return tab:CreateDropdown(config) end
            function section:CreateTextBox(config) return tab:CreateTextBox(config) end
            function section:CreateKeybind(config) return tab:CreateKeybind(config) end
            function section:CreateColorPicker(config) return tab:CreateColorPicker(config) end
            function section:CreateLabel(text) return tab:CreateLabel(text) end
            return section
        end
        function tab:CreateLabel(text)
            local label = create("TextLabel", {Text = tostring(text or ""), Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = window.Theme.TextDim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, page)
            return label
        end
        local function addRow(config, rowHeight)
            config = config or {}
            local row = create("Frame", {Size = UDim2.new(1, 0, 0, rowHeight or 52), BackgroundTransparency = 1, BorderSizePixel = 0}, page)
            local separator = create("Frame", {BackgroundColor3 = window.Theme.Border, BackgroundTransparency = 0.72, BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1)}, row)
            local nameLabel = create("TextLabel", {Text = tostring(config.Name or "Element"), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = window.Theme.Text, BackgroundTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(config.Icon and 38 or 14, 0), Size = UDim2.new(0.42, config.Icon and -42 or -18, 1, 0)}, row)
            if config.Icon then local rowIcon = createIcon(row, config.Icon, window.Theme, 18, 1); if rowIcon then rowIcon.Position = UDim2.fromOffset(14, 17) end end
            local element = {Row = row, NameLabel = nameLabel, Separator = separator, ConfigKey = config.Flag or config.Name}
            table.insert(window.Elements, element)
            table.insert(tab.Elements, element)
            return row, element
        end
        function tab:CreateButton(config)
            local row, element = addRow(config)
            local button = create("TextButton", {Text = config.Text or "Click", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = window.Theme.Text, AutoButtonColor = false, BackgroundColor3 = window.Theme.Surface2, BackgroundTransparency = window.Theme.SurfaceTransparency or 0, Position = UDim2.new(1, -116, 0.5, -20), Size = UDim2.fromOffset(104, 40)}, row)
            corner(button, 6)
            stroke(button, window.Theme.Border, 0.55)
            bindHover(button, window.Theme.Border, window.Theme.Accent)
            button.MouseButton1Click:Connect(function() if config.Callback then task.spawn(config.Callback) end end)
            function element:ThemeRefresh(theme) row.BackgroundColor3 = theme.Surface; nameLabel.TextColor3 = theme.Text; button.BackgroundColor3 = theme.Accent end
            return element
        end
        function tab:CreateToggle(config)
            config = config or {}
            local row, element = addRow(config)
            local value = config.Default == true
            local track = create("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = value and window.Theme.Accent or window.Theme.Surface2, Position = UDim2.new(1, -62, 0.5, -14), Size = UDim2.fromOffset(48, 28)}, row)
            corner(track, 12)
            stroke(track, window.Theme.Border, 0.55)
            local knob = create("Frame", {BackgroundColor3 = window.Theme.Text, Position = value and UDim2.new(1, -21, 0.5, -8) or UDim2.fromOffset(5, 4), Size = UDim2.fromOffset(16, 16)}, track)
            corner(knob, 8)
            function element:SetValue(newValue, silent) value = newValue == true; tween(track, {BackgroundColor3 = value and window.Theme.Accent or window.Theme.Surface2}, 0.15); tween(knob, {Position = value and UDim2.new(1, -21, 0.5, -8) or UDim2.fromOffset(5, 4)}, 0.15); if not silent and config.Callback then task.spawn(config.Callback, value) end end
            function element:GetValue() return value end
            track.MouseButton1Click:Connect(function() element:SetValue(not value) end)
            function element:ThemeRefresh(theme) row.BackgroundColor3 = theme.Surface; nameLabel.TextColor3 = theme.Text; track.BackgroundColor3 = value and theme.Accent or theme.Surface2; knob.BackgroundColor3 = theme.Text end
            if config.Callback then task.spawn(config.Callback, value) end
            return element
        end
        function tab:CreateSlider(config)
            config = config or {}; local min, max = config.Min or 0, config.Max or 100; local value = math.clamp(config.Default or min, min, max)
            local row, element = addRow(config, 64)
            local valueLabel = create("TextLabel", {Text = tostring(value), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = window.Theme.Accent, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -54, 0, 9), Size = UDim2.fromOffset(40, 18)}, row)
            local bar = create("Frame", {BackgroundColor3 = window.Theme.Surface2, Position = UDim2.new(0, 14, 1, -19), Size = UDim2.new(1, -28, 0, 6)}, row); corner(bar, 3)
            local fill = create("Frame", {BackgroundColor3 = window.Theme.Accent, Size = UDim2.new((value - min) / (max - min), 0, 1, 0)}, bar); corner(fill, 3)
            local hit = create("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0.5, 0)}, row)
            local function setFromX(x, silent) local ratio = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1); value = min + (max - min) * ratio; if config.Rounding then value = math.floor(value / config.Rounding + 0.5) * config.Rounding else value = math.floor(value + 0.5) end; valueLabel.Text = tostring(value); fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0); if not silent and config.Callback then task.spawn(config.Callback, value) end end
            function element:SetValue(v, silent) setFromX(bar.AbsolutePosition.X + bar.AbsoluteSize.X * ((math.clamp(v, min, max) - min) / (max - min)), silent) end
            function element:GetValue() return value end
            hit.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then setFromX(input.Position.X); local connection; connection = UserInputService.InputChanged:Connect(function(changed) if changed.UserInputType == Enum.UserInputType.MouseMovement or changed.UserInputType == Enum.UserInputType.Touch then setFromX(changed.Position.X) end end); input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End and connection then connection:Disconnect() end end) end end)
            function element:ThemeRefresh(theme) row.BackgroundColor3 = theme.Surface; nameLabel.TextColor3 = theme.Text; valueLabel.TextColor3 = theme.Accent; bar.BackgroundColor3 = theme.Surface2; fill.BackgroundColor3 = theme.Accent end
            return element
        end
        function tab:CreateDropdown(config)
            config = config or {}; local values = config.Values or {}; local multi = config.Multi == true; local selected = multi and {} or config.Default
            local row, element = addRow(config, 52)
            local selector = create("TextButton", {Text = multi and "Select..." or tostring(selected or "Select..."), Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = window.Theme.TextDim, AutoButtonColor = false, BackgroundColor3 = window.Theme.Surface2, BackgroundTransparency = window.Theme.SurfaceTransparency or 0, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0.44, 0, 0.5, -20), Size = UDim2.new(0.56, -14, 0, 40)}, row); corner(selector, 6); stroke(selector, window.Theme.Border, 0.55); padding(selector, 10, 0, 8, 0)
            local menuHeight = math.min(#values * 30 + 18, 170)
            local menu = create("Frame", {Visible = false, ZIndex = 100, BackgroundColor3 = window.Theme.Surface, BorderSizePixel = 0, Size = UDim2.fromOffset(180, menuHeight)}, gui); corner(menu, 6); stroke(menu, window.Theme.Border, 0.1)
            local list = create("UIListLayout", {Padding = UDim.new(0, 2)}, menu); padding(menu, 5, 5, 5, 5)
            local function closeMenu() menu.Visible = false end
            local function openMenu()
                local position = selector.AbsolutePosition
                local size = selector.AbsoluteSize
                local menuWidth = math.max(size.X, 150)
                local below = position.Y + size.Y + 5
                local above = position.Y - menuHeight - 5
                local y = below + menuHeight <= safeBottom and below or math.max(safeTop, above)
                menu.Size = UDim2.fromOffset(menuWidth, menuHeight)
                menu.Position = UDim2.fromOffset(math.clamp(position.X, 6, viewport.X - menuWidth - 6), y)
                menu.Visible = true
            end
            local function display() if multi then local names = {}; for item, on in pairs(selected) do if on then table.insert(names, tostring(item)) end end; selector.Text = #names > 0 and table.concat(names, ", ") or "Select..." else selector.Text = tostring(selected or "Select...") end end
            for _, item in ipairs(values) do local option = create("TextButton", {Text = tostring(item), Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = window.Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), ZIndex = 101}, menu); padding(option, 6, 0, 4, 0); option.MouseButton1Click:Connect(function() if multi then selected[item] = not selected[item] else selected = item; closeMenu() end; display(); if config.Callback then task.spawn(config.Callback, selected) end end) end
            selector.MouseButton1Click:Connect(function() if menu.Visible then closeMenu() else openMenu() end end)
            UserInputService.InputBegan:Connect(function(input)
                if menu.Visible and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                    local point = input.Position
                    local insideSelector = point.X >= selector.AbsolutePosition.X and point.X <= selector.AbsolutePosition.X + selector.AbsoluteSize.X and point.Y >= selector.AbsolutePosition.Y and point.Y <= selector.AbsolutePosition.Y + selector.AbsoluteSize.Y
                    local insideMenu = point.X >= menu.AbsolutePosition.X and point.X <= menu.AbsolutePosition.X + menu.AbsoluteSize.X and point.Y >= menu.AbsolutePosition.Y and point.Y <= menu.AbsolutePosition.Y + menu.AbsoluteSize.Y
                    if not insideSelector and not insideMenu then closeMenu() end
                end
            end)
            contentScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(closeMenu)
            function element:SetValue(v, silent) selected = v; display(); if not silent and config.Callback then task.spawn(config.Callback, selected) end end
            function element:GetValue() return selected end
            function element:ThemeRefresh(theme) row.BackgroundColor3 = theme.Surface; nameLabel.TextColor3 = theme.Text; selector.BackgroundColor3 = theme.Surface2; selector.TextColor3 = theme.TextDim; menu.BackgroundColor3 = theme.Surface end
            return element
        end
        function tab:CreateTextBox(config)
            config = config or {}; local row, element = addRow(config)
            local box = create("TextBox", {Text = config.Default or "", PlaceholderText = config.Placeholder or "Enter text...", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = window.Theme.Text, PlaceholderColor3 = window.Theme.TextDim, ClearTextOnFocus = false, BackgroundColor3 = window.Theme.Surface2, BackgroundTransparency = window.Theme.SurfaceTransparency or 0, Position = UDim2.new(0.44, 0, 0.5, -20), Size = UDim2.new(0.56, -14, 0, 40)}, row); corner(box, 6); stroke(box, window.Theme.Border, 0.55); padding(box, 9, 0, 9, 0)
            box.FocusLost:Connect(function() if config.Callback then task.spawn(config.Callback, box.Text) end end)
            function element:SetValue(value, silent) box.Text = tostring(value); if not silent and config.Callback then task.spawn(config.Callback, box.Text) end end
            function element:GetValue() return box.Text end
            function element:ThemeRefresh(theme) row.BackgroundColor3 = theme.Surface; nameLabel.TextColor3 = theme.Text; box.BackgroundColor3 = theme.Surface2; box.TextColor3 = theme.Text; box.PlaceholderColor3 = theme.TextDim end
            return element
        end
        function tab:CreateKeybind(config)
            config = config or {}; local row, element = addRow(config); local key = config.Default or Enum.KeyCode.RightShift
            local button = create("TextButton", {Text = key.Name, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = window.Theme.Text, AutoButtonColor = false, BackgroundColor3 = window.Theme.Surface2, BackgroundTransparency = window.Theme.SurfaceTransparency or 0, Position = UDim2.new(1, -116, 0.5, -20), Size = UDim2.fromOffset(104, 40)}, row); corner(button, 6); stroke(button, window.Theme.Border, 0.55)
            button.MouseButton1Click:Connect(function() button.Text = "..."; local connection; connection = UserInputService.InputBegan:Connect(function(input) if input.KeyCode ~= Enum.KeyCode.Unknown then key = input.KeyCode; button.Text = key.Name; connection:Disconnect(); if config.Callback then task.spawn(config.Callback, key) end end end) end)
            function element:SetValue(value, silent) key = value; button.Text = value.Name or tostring(value); if not silent and config.Callback then task.spawn(config.Callback, key) end end
            function element:GetValue() return key end
            function element:ThemeRefresh(theme) row.BackgroundColor3 = theme.Surface; nameLabel.TextColor3 = theme.Text; button.BackgroundColor3 = theme.Surface2; button.TextColor3 = theme.Text end
            return element
        end
        function tab:CreateColorPicker(config)
            config = config or {}; local row, element = addRow(config); local color = config.Default or window.Theme.Accent
            local swatch = create("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = color, Position = UDim2.new(1, -62, 0.5, -12), Size = UDim2.fromOffset(48, 24)}, row); corner(swatch, 6)
            swatch.MouseButton1Click:Connect(function() local hue = math.random(); color = Color3.fromHSV(hue, 0.75, 1); swatch.BackgroundColor3 = color; if config.Callback then task.spawn(config.Callback, color) end end)
            function element:SetValue(value, silent) color = value; swatch.BackgroundColor3 = value; if not silent and config.Callback then task.spawn(config.Callback, color) end end
            function element:GetValue() return color end
            function element:ThemeRefresh(theme) row.BackgroundColor3 = theme.Surface; nameLabel.TextColor3 = theme.Text end
            return element
        end
        table.insert(window.Tabs, tab)
        if not window.ActiveTab then tab:Select() end
        return tab
    end

    return window
end

EvA.Themes = Themes
EvA.Icons = Icons
EvA.IconExamples = {
    Tab = {Name = "Home", Icon = "lucide:home"},
    Button = {Name = "Save", Icon = "lucide:save"},
    Notification = {Title = "Saved", Icon = "lucide:check"}
}
return EvA
