-- Violence District | Minimal Standalone
-- Features: Auto Parry + Auto Skill Check, range circle, distance and platform mode.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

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
local Connections = {}
local function track(connection)
    table.insert(Connections, connection)
    return connection
end

local gui = Instance.new("ScreenGui")
gui.Name = "VD_MiniPanel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(300, 390)
main.Position = UDim2.new(0.5, -150, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(20, 19, 29)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 13)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(133, 92, 255)
stroke.Transparency = 0.22
stroke.Thickness = 1.2
stroke.Parent = main

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 43)
top.BackgroundColor3 = Color3.fromRGB(35, 29, 51)
top.BorderSizePixel = 0
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 13)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(14, 0)
title.Size = UDim2.new(1, -55, 1, 0)
title.Font = Enum.Font.GothamBold
title.Text = "VD  /  MINI HUB"
title.TextColor3 = Color3.fromRGB(238, 231, 255)
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -37, 0, 6)
close.BackgroundColor3 = Color3.fromRGB(75, 53, 103)
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 20
close.Font = Enum.Font.GothamBold
close.Parent = top
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)

local body = Instance.new("ScrollingFrame")
body.Name = "Settings"
body.Position = UDim2.fromOffset(0, 47)
body.Size = UDim2.new(1, 0, 1, -52)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.ScrollBarThickness = 3
body.ScrollBarImageColor3 = Color3.fromRGB(133, 92, 255)
body.CanvasSize = UDim2.fromOffset(0, 0)
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.Parent = main

local bodyLayout = Instance.new("UIListLayout")
bodyLayout.Padding = UDim.new(0, 7)
bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyLayout.Parent = body

local function makeSection(text)
    local label = Instance.new("TextLabel")
    label.Name = "Section_" .. text
    label.Size = UDim2.new(1, -24, 0, 22)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = Color3.fromRGB(180, 154, 255)
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = body
    return label
end

local function makeRow(label, y)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -24, 0, 43)
    row.Position = UDim2.fromOffset(0, 0)
    row.BackgroundColor3 = Color3.fromRGB(31, 29, 42)
    row.BorderSizePixel = 0
    row.Parent = body
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)

    local name = Instance.new("TextLabel")
    name.BackgroundTransparency = 1
    name.Position = UDim2.fromOffset(11, 0)
    name.Size = UDim2.new(1, -105, 1, 0)
    name.Font = Enum.Font.GothamSemibold
    name.Text = label
    name.TextColor3 = Color3.fromRGB(235, 231, 245)
    name.TextSize = 11
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = row
    return row
end

local function makeToggle(label, y, settingKey)
    local row = makeRow(label, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(58, 25)
    button.Position = UDim2.new(1, -69, 0.5, -12)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.TextSize = 10
    button.Parent = row
    Instance.new("UICorner", button).CornerRadius = UDim.new(1, 0)

    local function refresh()
        local enabled = Settings[settingKey]
        button.Text = enabled and "ON" or "OFF"
        button.BackgroundColor3 = enabled and Color3.fromRGB(119, 82, 224) or Color3.fromRGB(63, 60, 72)
        button.TextColor3 = Color3.new(1, 1, 1)
    end
    track(button.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        refresh()
    end))
    refresh()
end

makeToggle("Auto Parry", 53, "AutoParry")
makeToggle("Auto Skill Check", 103, "AutoSkillCheck")
makeToggle("Draw Range Circle", 153, "DrawCircle")

local rangeRow = makeRow("Parry Distance", 203)
local rangeValue = Instance.new("TextLabel")
rangeValue.BackgroundTransparency = 1
rangeValue.Size = UDim2.fromOffset(44, 24)
rangeValue.Position = UDim2.new(1, -53, 0, 9)
rangeValue.Font = Enum.Font.GothamBold
rangeValue.TextColor3 = Color3.fromRGB(210, 190, 255)
rangeValue.TextSize = 11
rangeValue.Parent = rangeRow

local minus = Instance.new("TextButton")
minus.Size = UDim2.fromOffset(25, 25)
minus.Position = UDim2.new(1, -105, 0.5, -12)
minus.Text = "−"
minus.Font = Enum.Font.GothamBold
minus.TextSize = 16
minus.TextColor3 = Color3.new(1,1,1)
minus.BackgroundColor3 = Color3.fromRGB(63, 60, 72)
minus.Parent = rangeRow
Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 7)

local plus = Instance.new("TextButton")
plus.Size = UDim2.fromOffset(25, 25)
plus.Position = UDim2.new(1, -77, 0.5, -12)
plus.Text = "+"
plus.Font = Enum.Font.GothamBold
plus.TextSize = 16
plus.TextColor3 = Color3.new(1,1,1)
plus.BackgroundColor3 = Color3.fromRGB(63, 60, 72)
plus.Parent = rangeRow
Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 7)

local function refreshRange()
    rangeValue.Text = tostring(Settings.ParryRange) .. " st"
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

local modeRow = makeRow("Parry Mode", 253)
local modeButton = Instance.new("TextButton")
modeButton.Size = UDim2.fromOffset(92, 25)
modeButton.Position = UDim2.new(1, -103, 0.5, -12)
modeButton.BackgroundColor3 = Color3.fromRGB(119, 82, 224)
modeButton.TextColor3 = Color3.new(1, 1, 1)
modeButton.Font = Enum.Font.GothamBold
modeButton.TextSize = 10
modeButton.BorderSizePixel = 0
modeButton.Parent = modeRow
Instance.new("UICorner", modeButton).CornerRadius = UDim.new(0, 7)

local modes = {"Auto", "PC", "Mobile"}
local function refreshMode()
    modeButton.Text = Settings.ParryMode
end
track(modeButton.MouseButton1Click:Connect(function()
    local index = table.find(modes, Settings.ParryMode) or 1
    Settings.ParryMode = modes[index % #modes + 1]
    refreshMode()
end))
refreshMode()

makeSection("ESP  /  PLAYERS")
makeToggle("Killer ESP", 0, "KillerESP")
makeToggle("Survivor ESP", 0, "SurvivorESP")
makeToggle("Distance ESP", 0, "DistanceESP")
makeToggle("Name ESP", 0, "NameESP")
makeToggle("Health ESP", 0, "HealthESP")

makeSection("ESP  /  OBJECTIVES")
makeToggle("Objective ESP", 0, "ObjectiveESP")
makeToggle("Generator ESP", 0, "GeneratorESP")

-- Drag window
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
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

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
            local args = {...}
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

    -- Face the attacking killer before triggering the game's parry controller.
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

    -- Fallback to the game's Parrying Dagger remote if the module API is unavailable.
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local items = remotes and remotes:FindFirstChild("Items")
    local daggerRemote = items and items:FindFirstChild("Parrying Dagger")
    local parryRemote = daggerRemote and daggerRemote:FindFirstChild("parry")
    if parryRemote and parryRemote:IsA("RemoteEvent") then
        pcall(function() parryRemote:FireServer(character) end)
    end
end

track(game:GetService("RunService").Heartbeat:Connect(function()
    updateCircle()
    if Settings.AutoParry then
        tryParry()
    elseif circlePart and not Settings.DrawCircle then
        removeCircle()
    end
end))


-- ESP: local-only visual overlays. Player role checks use team/attributes;
-- objective matching is name-based because the exact map object schema may vary.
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
        -- Avoid tagging every nested part when its parent model is already the target.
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

                objectEsp[instance] = {highlight = highlight, billboard = billboard}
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
track(game:GetService("RunService").Heartbeat:Connect(function()
    if tick() - lastEspUpdate < 0.35 then return end
    lastEspUpdate = tick()
    updateEsp()
    refreshObjectEsp()
end))

track(close.MouseButton1Click:Connect(function()
    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
    removeCircle()
    for player in pairs(playerEsp) do clearPlayerEsp(player) end
    for instance in pairs(objectEsp) do clearObjectEsp(instance) end
    gui:Destroy()
end))
