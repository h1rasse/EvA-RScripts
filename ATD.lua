-- Violence District | Minimal Standalone
-- Features: Auto Parry + Auto Skill Check + Full EvA ESP System

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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

    -- ESP Settings (from EvA)
    espEnabled = true,
    showKiller = false,
    showSurvivors = false,
    showNames = false,
    showGens = false,
    showGenProg = false,
    showWindows = false,
    showPallets = false,
    showExits = false,
    showExitProg = false,
    showHooks = false,
    showZombies = false,
    showTraps = false,

    -- ESP Colors
    killerColor = Color3.fromRGB(255, 50, 60),
    survivorColor = Color3.fromRGB(45, 235, 115),
    genColor = Color3.fromRGB(255, 200, 50),
    genDoneColor = Color3.fromRGB(50, 235, 115),
    windowColor = Color3.fromRGB(0, 200, 255),
    palletColor = Color3.fromRGB(255, 140, 40),
    exitColor = Color3.fromRGB(220, 70, 255),
    hookColor = Color3.fromRGB(255, 85, 170),
    zombieColor = Color3.fromRGB(160, 255, 90),
    trapColor = Color3.fromRGB(255, 70, 70),
}

local destroyed = false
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
main.Size = UDim2.fromOffset(300, 420)
main.Position = UDim2.new(0.5, -150, 0.5, -210)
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

local bodyPadding = Instance.new("UIPadding")
bodyPadding.PaddingLeft = UDim.new(0, 12)
bodyPadding.PaddingRight = UDim.new(0, 12)
bodyPadding.PaddingTop = UDim.new(0, 4)
bodyPadding.PaddingBottom = UDim.new(0, 10)
bodyPadding.Parent = body

local bodyLayout = Instance.new("UIListLayout")
bodyLayout.Padding = UDim.new(0, 7)
bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyLayout.Parent = body

local function makeSection(text)
    local label = Instance.new("TextLabel")
    label.Name = "Section_" .. text
    label.Size = UDim2.new(1, 0, 0, 22)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = Color3.fromRGB(180, 154, 255)
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = body
    return label
end

local function makeRow(label)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 43)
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

local function makeToggle(label, settingKey)
    local row = makeRow(label)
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

-- Core Controls
makeSection("COMBAT  /  HELPERS")
makeToggle("Auto Parry", "AutoParry")
makeToggle("Auto Skill Check", "AutoSkillCheck")
makeToggle("Draw Range Circle", "DrawCircle")

local rangeRow = makeRow("Parry Distance")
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
minus.TextColor3 = Color3.new(1, 1, 1)
minus.BackgroundColor3 = Color3.fromRGB(63, 60, 72)
minus.Parent = rangeRow
Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 7)

local plus = Instance.new("TextButton")
plus.Size = UDim2.fromOffset(25, 25)
plus.Position = UDim2.new(1, -77, 0.5, -12)
plus.Text = "+"
plus.Font = Enum.Font.GothamBold
plus.TextSize = 16
plus.TextColor3 = Color3.new(1, 1, 1)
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

local modeRow = makeRow("Parry Mode")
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

-- Player ESP Controls
makeSection("PLAYER ESP")
makeToggle("ESP Master", "espEnabled")
makeToggle("Killer Aura", "showKiller")
makeToggle("Survivor Aura", "showSurvivors")
makeToggle("Player Names", "showNames")

-- World ESP Controls
makeSection("WORLD ESP")
makeToggle("Generator Aura", "showGens")
makeToggle("Generator Progress", "showGenProg")
makeToggle("Window Aura", "showWindows")
makeToggle("Pallet Aura", "showPallets")
makeToggle("Exit Aura", "showExits")
makeToggle("Exit Progress", "showExitProg")
makeToggle("Hook Aura", "showHooks")
makeToggle("Zombie Aura", "showZombies")
makeToggle("Trap Aura", "showTraps")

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
            if destroyed or not Settings.AutoSkillCheck or isKiller() then return end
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
                if destroyed or not Settings.AutoSkillCheck or LocalPlayer.Character ~= character then return end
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
    if destroyed then return end
    updateCircle()
    if Settings.AutoParry then
        tryParry()
    elseif circlePart and not Settings.DrawCircle then
        removeCircle()
    end
end))

-- =====================================================================
-- FULL ESP SYSTEM (Ported from EvA)
-- =====================================================================
local espFolder = Instance.new("Folder")
espFolder.Name = "OverlayVisuals"
espFolder.Parent = gui

local plrHls = {}
local plrTags = {}
local genHls = {}
local genTags = {}
local winHls = {}
local hookHls = {}
local zombieHls = {}
local trapHls = {}
local palHls = {}
local exitHls = {}
local exitTags = {}

local function clearPlayerVisuals(plr)
    if plrHls[plr] then pcall(function() plrHls[plr]:Destroy() end) plrHls[plr] = nil end
    if plrTags[plr] then pcall(function() plrTags[plr]:Destroy() end) plrTags[plr] = nil end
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

local function clearAllEspVisuals()
    for plr in pairs(plrHls) do clearPlayerVisuals(plr) end
    for plr in pairs(plrTags) do clearPlayerVisuals(plr) end
    for gen in pairs(genHls) do clearGenVisuals(gen) end
    for gen in pairs(genTags) do clearGenVisuals(gen) end
    for win in pairs(winHls) do clearWindowVisuals(win) end
    for pal in pairs(palHls) do clearPalletVisuals(pal) end
    for ex in pairs(exitHls) do clearExitVisuals(ex) end
    for ex in pairs(exitTags) do clearExitVisuals(ex) end
    for hk in pairs(hookHls) do clearHookVisuals(hk) end
    for z in pairs(zombieHls) do clearZombieVisuals(z) end
    for tr in pairs(trapHls) do clearTrapVisuals(tr) end
end

local function isKillerPlayer(plr, char)
    if plr.Team then
        local tn = plr.Team.Name:lower()
        if tn:find("killer") or tn:find("assas") then return true end
        if tn:find("survivor") or tn:find("sobrev") then return false end
    end
    if plr:GetAttribute("IsKiller") == true or (char and char:GetAttribute("IsKiller") == true) then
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
        if type(v) == "string" and v ~= "" then
            return v
        end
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

local function getGenAdornee(gen)
    if gen:IsA("Model") then
        return gen.PrimaryPart or gen:FindFirstChildWhichIsA("BasePart")
    elseif gen:IsA("BasePart") then
        return gen
    end
    return nil
end

local lastGenPct = {}
local genRegressing = {}
local mapCache = { gens = {}, windows = {}, pallets = {}, exits = {}, hooks = {}, zombies = {}, traps = {} }
local lastMapScan = 0

track(workspace.ChildAdded:Connect(function(c)
    if destroyed then return end
    local ln = c.Name:lower()
    if c.Name == "Map" or c.Name == "Interractables" or ln:find("trap") or ln:find("armadilha") then
        lastMapScan = 0
    end
end))

track(workspace.ChildRemoved:Connect(function(c)
    if destroyed then return end
    local ln = c.Name:lower()
    if c.Name == "Map" or c.Name == "Interractables" or ln:find("trap") or ln:find("armadilha") then
        lastMapScan = 0
    end
end))

local function hasInvisAncestor(inst, stopAt)
    local p = inst.Parent
    while p and p ~= stopAt and p ~= workspace do
        if p.Name:lower():find("invis") then
            return true
        end
        p = p.Parent
    end
    return false
end

local function refreshMapCache()
    local gens, wins, pals, exits, hooks, zombies, traps = {}, {}, {}, {}, {}, {}, {}
    local seen = {}
    local roots = { workspace:FindFirstChild("Map"), workspace:FindFirstChild("Interractables") }
    for _, r in ipairs(roots) do
        if r then
            for _, d in ipairs(r:GetDescendants()) do
                if d:IsA("Model") or d:IsA("BasePart") or d:IsA("Folder") then
                    local ln = d.Name:lower()
                    if ln:find("gen") then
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
            if (ln:find("trap") or ln:find("beartrap") or ln:find("armadilha")) and not ln:find("invis") then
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
    mapCache.hooks = hooks
    mapCache.zombies = zombies
    mapCache.traps = traps
end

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

    -- Players ESP
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")
            local isK = char and isKillerPlayer(plr, char)
            local show = char and hum and hum.Health > 0 and root
                and ((isK and Settings.showKiller) or (not isK and Settings.showSurvivors))

            if not show then
                clearPlayerVisuals(plr)
            else
                local col = isK and Settings.killerColor or Settings.survivorColor
                local hl = plrHls[plr]
                if not hl or hl.Parent ~= espFolder then
                    if hl then pcall(function() hl:Destroy() end) end
                    hl = Instance.new("Highlight")
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillTransparency = 0.55
                    hl.OutlineTransparency = 0.05
                    hl.Parent = espFolder
                    plrHls[plr] = hl
                end
                hl.Adornee = char
                hl.FillColor = col
                hl.OutlineColor = col
                hl.Enabled = true

                if Settings.showNames and head then
                    local bg = plrTags[plr]
                    if not bg or bg.Parent ~= espFolder then
                        if bg then pcall(function() bg:Destroy() end) end
                        bg = Instance.new("BillboardGui")
                        bg.Size = UDim2.fromOffset(180, 26)
                        bg.StudsOffset = Vector3.new(0, 2.5, 0)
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
                        local tag = ""
                        if isK then
                            local kName = getKillerName(plr, char)
                            tag = kName and string.format("[KILLER: %s] ", kName) or "[KILLER] "
                        end
                        info.Text = tag .. plr.DisplayName
                        info.TextColor3 = col
                    end
                    bg.Enabled = true
                elseif plrTags[plr] then
                    plrTags[plr].Enabled = false
                end
            end
        end
    end

    -- Generators ESP
    if Settings.showGens then
        local seen = {}
        local amKiller = isKillerPlayer(LocalPlayer, LocalPlayer.Character)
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

                if Settings.showGenProg then
                    local bg = genTags[gen]
                    if not bg or bg.Parent ~= espFolder then
                        if bg then pcall(function() bg:Destroy() end) end
                        bg = Instance.new("BillboardGui")
                        bg.Size = UDim2.fromOffset(140, 22)
                        bg.StudsOffset = Vector3.new(0, 1.5, 0)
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
                            info.Text = isReg and string.format("%d%% Regresing", math.clamp(pct, 0, 100)) or string.format("%d%%", math.clamp(pct, 0, 100))
                        else
                            info.Text = ""
                        end
                        info.TextColor3 = col
                    end
                    bg.Enabled = true
                elseif genTags[gen] then
                    genTags[gen].Enabled = false
                end
            end
        end
        for gen in pairs(genHls) do
            if not seen[gen] then clearGenVisuals(gen) end
        end
        for gen in pairs(genTags) do
            if not seen[gen] then clearGenVisuals(gen) end
        end
    else
        for gen in pairs(genHls) do clearGenVisuals(gen) end
        for gen in pairs(genTags) do clearGenVisuals(gen) end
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
        for win in pairs(winHls) do
            if not seenW[win] then clearWindowVisuals(win) end
        end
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
        for pal in pairs(palHls) do
            if not seenP[pal] then clearPalletVisuals(pal) end
        end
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
        for hk in pairs(hookHls) do
            if not seenH[hk] then clearHookVisuals(hk) end
        end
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
        for z in pairs(zombieHls) do
            if not seenZ[z] then clearZombieVisuals(z) end
        end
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
        for tr in pairs(trapHls) do
            if not seenT[tr] then clearTrapVisuals(tr) end
        end
    else
        for tr in pairs(trapHls) do clearTrapVisuals(tr) end
    end

    -- Exits ESP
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
            if Settings.showExitProg and part then
                local pct = getGenProgress(ex)
                local bg = exitTags[ex]
                if not bg or bg.Parent ~= espFolder then
                    if bg then pcall(function() bg:Destroy() end) end
                    bg = Instance.new("BillboardGui")
                    bg.Size = UDim2.fromOffset(120, 22)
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
                    info.Text = pct and string.format("%d%%", math.clamp(pct, 0, 100)) or ""
                    info.TextColor3 = Settings.exitColor
                end
                bg.Enabled = true
            elseif exitTags[ex] then
                exitTags[ex].Enabled = false
            end
        end
        for ex in pairs(exitHls) do
            if not seenE[ex] then clearExitVisuals(ex) end
        end
        for ex in pairs(exitTags) do
            if not seenE[ex] then clearExitVisuals(ex) end
        end
    else
        for ex in pairs(exitHls) do clearExitVisuals(ex) end
        for ex in pairs(exitTags) do clearExitVisuals(ex) end
    end
end))

track(Players.PlayerRemoving:Connect(clearPlayerVisuals))

track(close.MouseButton1Click:Connect(function()
    destroyed = true
    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
    removeCircle()
    clearAllEspVisuals()
    gui:Destroy()
end))
