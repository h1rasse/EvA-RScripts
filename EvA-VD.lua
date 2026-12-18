local DIST_API, DIST_UNLOAD
do
if not game:IsLoaded() then
    game.Loaded:Wait()
end
if getgenv and getgenv()._EvADistUnload then
    pcall(getgenv()._EvADistUnload)
end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local function getGuiParent()
    if typeof(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and res then return res end
    end
    return CoreGui
end
local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild("DistritoOverlayHUD")
if oldGui then pcall(function() oldGui:Destroy() end) end
local gui = Instance.new("ScreenGui")
gui.Name = "DistritoOverlayHUD"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 2147483647
gui.IgnoreGuiInset = true
gui.Parent = guiParent
local espFolder = Instance.new("Folder")
espFolder.Name = "OverlayVisuals"
espFolder.Parent = gui
local state = {
    espEnabled = true,
    showKiller = false,
    showSurvivors = false,
    showNames = false,
    showGens = false,
    showGenProg = false,
    showWindows = false,
    showPallets = false,
    showExits = false,
    showHooks = false,
    showZombies = false,
    showTraps = false,
    showItems = false,
    showHatches = false,
    showPumpkins = false,
    wallXray = false,
    noBlur = false,
    noScreenFx = false,
    removeGrass = false,
    showExitProg = false,
    autoSkillCheck = false,
    autoSkillCheckMode = "Great",
    autoTrapSkillCheck = false,
    autoBearTrapEscape = false,
    autoContinuousRepair = false,
    autoSprint = false,
    fastVault = false,
    fastVaultSpeed = 125,
    fastPalletDrop = false,
    fastPalletDropSpeed = 125,
    fastPalletSlide = false,
    fastPalletSlideSpeed = 125,
    fastUnhook = false,
    instaVault = false,
    pistolAimbot = false,
    gunTracer = false,
    gunHitmarker = false,
    gunNoRecoil = false,
    drawFov = false,
    fovRadius = 120,
    crosshair = false,
    attackTargetLock = false,
    fullbright = false,
    noFog = false,
    fovChanged = false,
    fovValue = math.floor((workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70),
    autoParry = false,
    parryDist = 13,
    parryCircle = false,
    parryFaceCheck = false,
    parryFaceAngle = 80,
    showFaceCone = false,
    aimHead = false,
    aimKiller = false,
    aimSurvivor = false,
    tofSilentAim = false,
    tofPrediction = 25,
    noWindowBlocked = false,
    fastGesture = false,
    invisDive = false,
    invisFlow = false,
    antiKnock = false,
    autoMoonwalk = false,
    noPickupSlow = false,
    isEn = false,
    destroyed = false,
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
if getgenv then
    getgenv()._EvADistState = state
end
local isKillerPlayer
local extraConns = {}
local defaultFov = state.fovValue
local origLighting = nil
local origAtmDensity = {}
local wasFullbright = false
local function restoreLighting(forceAll)
    local Lighting = game:GetService("Lighting")
    if origLighting and (forceAll or not state.fullbright) then
        Lighting.Brightness = origLighting.Brightness
        Lighting.ClockTime = origLighting.ClockTime
        Lighting.GlobalShadows = origLighting.GlobalShadows
        Lighting.Ambient = origLighting.Ambient
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
    end
    if origLighting and (forceAll or not state.noFog) then
        Lighting.FogEnd = origLighting.FogEnd
        for atm, dens in pairs(origAtmDensity) do
            if atm and atm.Parent then
                atm.Density = dens
            end
        end
    end
    if forceAll or (not state.fullbright and not state.noFog) then
        origLighting = nil
        origAtmDensity = {}
        wasFullbright = false
    end
end
local activeParryClient = nil
task.spawn(function()
    local ok, pc = pcall(function()
        return require(game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("Items"):WaitForChild("ParryingDagger"):WaitForChild("ParryClient"))
    end)
    if ok and pc and type(pc.new) == "function" then
        local origNew = pc.new
        pc.new = function(...)
            local inst = origNew(...)
            activeParryClient = inst
            return inst
        end
    end
end)
task.spawn(function()
    local ok, sv = pcall(function()
        return require(game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("Survivors"):WaitForChild("SurvivorVault"))
    end)
    if ok and sv and type(sv.evaluate) == "function" then
        local origEvaluate = sv.evaluate
        sv.evaluate = function(a1, a2)
            if not state.destroyed and state.instaVault then
                return true, "ready", 4
            end
            return origEvaluate(a1, a2)
        end
    end
end)
task.spawn(function()
    local Lighting = game:GetService("Lighting")
    while not state.destroyed do
        task.wait(0.5)
        if state.fullbright or state.noFog then
            if not origLighting then
                origLighting = {
                    Brightness = Lighting.Brightness,
                    ClockTime = Lighting.ClockTime,
                    FogEnd = Lighting.FogEnd,
                    GlobalShadows = Lighting.GlobalShadows,
                    Ambient = Lighting.Ambient,
                    OutdoorAmbient = Lighting.OutdoorAmbient,
                }
                origAtmDensity = {}
                for _, c in ipairs(Lighting:GetChildren()) do
                    if c:IsA("Atmosphere") then
                        origAtmDensity[c] = c.Density
                    end
                end
            end
            wasFullbright = true
            if state.fullbright then
                Lighting.Brightness = 2
                Lighting.ClockTime = 14
                Lighting.GlobalShadows = false
                Lighting.Ambient = Color3.fromRGB(180, 180, 180)
                Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
            end
            if state.noFog then
                Lighting.FogEnd = 100000
                for _, c in ipairs(Lighting:GetChildren()) do
                    if c:IsA("Atmosphere") then
                        c.Density = 0
                    end
                end
            end
        elseif wasFullbright then
            restoreLighting(true)
        end
    end
end)
local savedSprintSpeed = setmetatable({}, { __mode = "k" })
local savedClickHold = nil
local repairApplied = false
local lastTrapEscape = 0
local function setContinuousRepair(enabled, character)
    character = character or LocalPlayer.Character
    if not character then return end
    if savedClickHold == nil then savedClickHold = LocalPlayer:GetAttribute("clickhold") end
    if enabled and not repairApplied then
        repairApplied = true
        pcall(function() LocalPlayer:SetAttribute("clickhold", true) end)
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local options = remotes and remotes:FindFirstChild("Options")
        local change = options and options:FindFirstChild("changeoption")
        if change and change:IsA("RemoteEvent") then pcall(function() change:FireServer("clickhold", true) end) end
    elseif savedClickHold ~= nil then
        local old = savedClickHold
        pcall(function() LocalPlayer:SetAttribute("clickhold", old) end)
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local options = remotes and remotes:FindFirstChild("Options")
        local change = options and options:FindFirstChild("changeoption")
        if change and change:IsA("RemoteEvent") then pcall(function() change:FireServer("clickhold", old) end) end
        savedClickHold = nil
        repairApplied = false
    end
end
local function tryEscapeBearTrap(character)
    if not state.autoBearTrapEscape or not character or character:GetAttribute("Trapped") ~= true then return end
    if tick() - lastTrapEscape < 0.45 then return end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not pg then return end
    local prompt = pg:FindFirstChild("beartrapfreeyourself", true)
    if prompt and prompt:IsA("GuiButton") and prompt.Visible then
        lastTrapEscape = tick()
        pcall(function() prompt:Activate() end)
        if typeof(firesignal) == "function" then pcall(function() firesignal(prompt.MouseButton1Click) end) end
        return
    end
    local keyName = tostring(LocalPlayer:GetAttribute("kb_interact") or "MouseButton1")
    lastTrapEscape = tick()
    pcall(function()
        if keyName == "MouseButton2" then
            VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 1)
            task.delay(0.05, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 1) end) end)
        elseif keyName == "MouseButton1" then
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
            task.delay(0.05, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1) end) end)
        elseif Enum.KeyCode[keyName] then
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[keyName], false, game)
            task.delay(0.05, function() pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode[keyName], false, game) end) end)
        end
    end)
end
local function adjustActionTracks(character)
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        local name = string.lower(tostring(track.Name or "") .. " " .. tostring(track.Animation and track.Animation.Name or ""))
        if state.fastVault and (name:find("vault") or name:find("window")) then
            pcall(function() track:AdjustSpeed(math.clamp((tonumber(state.fastVaultSpeed) or 125) / 100, 1, 2.15)) end)
        elseif state.fastPalletDrop and name:find("pallet") and (name:find("drop") or name:find("slam")) then
            pcall(function() track:AdjustSpeed(math.clamp((tonumber(state.fastPalletDropSpeed) or 125) / 100, 1, 2.5)) end)
        elseif state.fastPalletSlide and (name:find("slide") or name:find("running")) then
            pcall(function() track:AdjustSpeed(math.clamp((tonumber(state.fastPalletSlideSpeed) or 125) / 100, 1, 2.15)) end)
        elseif state.fastUnhook and (name:find("unhook") or name:find("rescue") or name:find("save")) then
            pcall(function() track:AdjustSpeed(2.0) end)
        end
    end
end

table.insert(extraConns, RunService.RenderStepped:Connect(function()
    if state.destroyed then return end
    local char = LocalPlayer.Character
    if char then
        if state.autoContinuousRepair then setContinuousRepair(true, char) elseif savedClickHold ~= nil then setContinuousRepair(false, char) end
        tryEscapeBearTrap(char)
        adjustActionTracks(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if state.autoSprint and hum and hum.Health > 0 and hum.MoveDirection.Magnitude > 0.05 and char:GetAttribute("Crouching") ~= true and char:GetAttribute("Aiming") ~= true then
            if savedSprintSpeed[hum] == nil then savedSprintSpeed[hum] = hum.WalkSpeed end
            hum.WalkSpeed = math.max(savedSprintSpeed[hum], tonumber(char:GetAttribute("SprintSpeed")) or 16) * 1.18
        elseif hum and savedSprintSpeed[hum] ~= nil then
            hum.WalkSpeed = savedSprintSpeed[hum]
            savedSprintSpeed[hum] = nil
        end
        if state.antiKnock then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health < 100 then
                hum.Health = 100
            end
        end
        if state.autoMoonwalk then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local lhrp = char:FindFirstChild("HumanoidRootPart")
            if hum and lhrp then
                local md = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z)
                if md.Magnitude > 0.05 then
                    hum.AutoRotate = false
                    lhrp.CFrame = CFrame.lookAt(lhrp.Position, lhrp.Position - md.Unit)
                end
            end
        elseif state.fastGesture and not state.invisDive and not state.invisFlow then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local lhrp = char:FindFirstChild("HumanoidRootPart")
            if hum and lhrp and hum.Health > 0 and not hum.PlatformStand then
                local md = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z)
                if md.Magnitude > 0.05 then
                    hum.AutoRotate = true
                    lhrp.CFrame = lhrp.CFrame:Lerp(CFrame.lookAt(lhrp.Position, lhrp.Position + md.Unit), 0.85)
                end
            end
        end
        if state.noPickupSlow and isKillerPlayer(LocalPlayer, char) then
            local lhrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if lhrp and hum and hum.WalkSpeed < 12 then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local phrp = plr.Character:FindFirstChild("HumanoidRootPart")
                        if phrp and (phrp.Position - lhrp.Position).Magnitude <= 10 then
                            if plr.Character:GetAttribute("IsCarried") == true or plr.Character:GetAttribute("Knocked") == true then
                                hum.WalkSpeed = tonumber(char:GetAttribute("Speed")) or 17
                                break
                            end
                        end
                    end
                end
            end
        end
        if state.pistolAimbot and char:GetAttribute("RoundScriptsActive") == true and not isKillerPlayer(LocalPlayer, char) then
            local isAiming = (char:GetAttribute("Aiming") == true) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            if isAiming then
                local tool = char:FindFirstChildOfClass("Tool")
                local eqItem = tostring(LocalPlayer:GetAttribute("EquippedItem") or ""):lower()
                local isPistolTool = tool and (tool.Name:lower():find("twist") or tool.Name:lower():find("fate") or tool.Name:lower():find("gun") or tool.Name:lower():find("pistol"))
                local isPistolAttr = eqItem:find("twist") or eqItem:find("fate")
                if isPistolTool or isPistolAttr then
                    local cam = workspace.CurrentCamera
                    if cam then
                        local bestPart, bestDist = nil, math.huge
                        for _, plr in ipairs(Players:GetPlayers()) do
                            if plr ~= LocalPlayer and plr.Character and isKillerPlayer(plr, plr.Character) then
                                local part = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character:FindFirstChild("UpperTorso") or plr.Character:FindFirstChild("Torso") or plr.Character:FindFirstChild("Head")
                                if part then
                                    local d = (part.Position - cam.CFrame.Position).Magnitude
                                    if d < bestDist then
                                        bestDist = d
                                        bestPart = part
                                    end
                                end
                            end
                        end
                        if bestPart then
                            cam.CFrame = CFrame.new(cam.CFrame.Position, bestPart.Position)
                        end
                    end
                end
            end
        end
        if state.aimHead or state.aimKiller or state.aimSurvivor then
            local cam = workspace.CurrentCamera
            if cam then
                local rmbHeld = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or (_G._EvAMobAimKiller == true)
                local lmbHeld = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or (_G._EvAMobAimSurv == true)
                local targetPos = nil
                if state.aimHead and rmbHeld then
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer and plr.Character and isKillerPlayer(plr, plr.Character) then
                            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                            local head = plr.Character:FindFirstChild("Head")
                            if hum and hum.Health > 0 and head then
                                targetPos = head.Position + Vector3.new(0, 1, 0)
                                break
                            end
                        end
                    end
                elseif state.aimKiller and rmbHeld then
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer and plr.Character and isKillerPlayer(plr, plr.Character) then
                            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                            local part = plr.Character:FindFirstChild("Torso") or plr.Character:FindFirstChild("UpperTorso") or plr.Character:FindFirstChild("HumanoidRootPart")
                            if hum and hum.Health > 0 and part then
                                targetPos = part.Position
                                break
                            end
                        end
                    end
                elseif (state.aimSurvivor or state.attackTargetLock) and lmbHeld then
                    local lhrp = char:FindFirstChild("HumanoidRootPart")
                    if lhrp then
                        local bestDist = math.huge
                        for _, plr in ipairs(Players:GetPlayers()) do
                            if plr ~= LocalPlayer and plr.Character and not isKillerPlayer(plr, plr.Character) then
                                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                                local root = plr.Character:FindFirstChild("HumanoidRootPart")
                                local part = plr.Character:FindFirstChild("Torso") or plr.Character:FindFirstChild("UpperTorso") or root
                                if hum and hum.Health > 0 and root and part then
                                    local d = (root.Position - lhrp.Position).Magnitude
                                    if d < bestDist then
                                        bestDist = d
                                        targetPos = part.Position
                                    end
                                end
                            end
                        end
                    end
                end
                if targetPos then
                    cam.CFrame = CFrame.lookAt(cam.CFrame.Position, targetPos)
                end
            end
        end
    end
    if workspace.CurrentCamera and state.fovValue and state.fovValue ~= defaultFov then
        if state.fovChanged and workspace.CurrentCamera then
        workspace.CurrentCamera.FieldOfView = state.fovValue
    end
    end
end))
local combatFxFolder = Instance.new("Folder")
combatFxFolder.Name = "EvACombatFX"
combatFxFolder.Parent = gui
local hitmarkerLabel = Instance.new("TextLabel")
hitmarkerLabel.Name = "Hitmarker"
hitmarkerLabel.AnchorPoint = Vector2.new(0.5, 0.5)
hitmarkerLabel.Position = UDim2.fromScale(0.5, 0.5)
hitmarkerLabel.Size = UDim2.fromOffset(120, 60)
hitmarkerLabel.BackgroundTransparency = 1
hitmarkerLabel.Text = "✕"
hitmarkerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
hitmarkerLabel.TextStrokeTransparency = 0.1
hitmarkerLabel.TextSize = 42
hitmarkerLabel.Visible = false
hitmarkerLabel.Parent = combatFxFolder
local crosshairLabel = Instance.new("TextLabel")
crosshairLabel.Name = "Crosshair"
crosshairLabel.AnchorPoint = Vector2.new(0.5, 0.5)
crosshairLabel.Position = UDim2.fromScale(0.5, 0.5)
crosshairLabel.Size = UDim2.fromOffset(40, 40)
crosshairLabel.BackgroundTransparency = 1
crosshairLabel.Text = "+"
crosshairLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
crosshairLabel.TextStrokeTransparency = 0.25
crosshairLabel.TextSize = 24
crosshairLabel.Visible = false
crosshairLabel.Parent = combatFxFolder
local fovCircle = Instance.new("Frame")
fovCircle.Name = "FOV"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.Visible = false
fovCircle.Parent = combatFxFolder
local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovCircle
local fovStroke = Instance.new("UIStroke")
fovStroke.Thickness = 1
fovStroke.Color = Color3.fromRGB(255, 255, 255)
fovStroke.Transparency = 0.2
fovStroke.Parent = fovCircle
local function showGunHitmarker()
    if not state.gunHitmarker then return end
    hitmarkerLabel.Visible = true
    task.delay(0.16, function() if not state.destroyed then hitmarkerLabel.Visible = false end end)
end
local function getCombatTarget(origin, maxDistance)
    local best, bestDist = nil, maxDistance or 280
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and isKillerPlayer(plr, plr.Character) then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local part = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and part then
                local d = (part.Position - origin).Magnitude
                if d < bestDist then best, bestDist = part, d end
            end
        end
    end
    return best
end
local function drawGunTracer(targetPart)
    if not state.gunTracer or not targetPart then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local startPos = camera.CFrame.Position
    local endPos = targetPart.Position
    local a0 = Instance.new("Attachment")
    local a1 = Instance.new("Attachment")
    local p0 = Instance.new("Part")
    local p1 = Instance.new("Part")
    for _, part in ipairs({p0, p1}) do
        part.Anchored = true; part.CanCollide = false; part.CanQuery = false; part.CanTouch = false
        part.Transparency = 1; part.Size = Vector3.new(0.1, 0.1, 0.1); part.Parent = combatFxFolder
    end
    p0.CFrame = CFrame.new(startPos); p1.CFrame = CFrame.new(endPos)
    a0.Parent = p0; a1.Parent = p1
    local beam = Instance.new("Beam")
    beam.Attachment0 = a0; beam.Attachment1 = a1
    beam.FaceCamera = true; beam.Width0 = 0.045; beam.Width1 = 0.015
    beam.LightEmission = 1; beam.Color = ColorSequence.new(Color3.fromRGB(255, 220, 80))
    beam.Parent = p0
    task.delay(0.2, function() pcall(function() p0:Destroy(); p1:Destroy() end) end)
end
local combatInputConn = UserInputService.InputBegan:Connect(function(input, processed)
    if processed or state.destroyed or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if not state.pistolAimbot and not state.gunTracer and not state.gunHitmarker then return end
    local camera = workspace.CurrentCamera
    local target = camera and getCombatTarget(camera.CFrame.Position, 280)
    if target then
        drawGunTracer(target)
        showGunHitmarker()
    end
end)
table.insert(extraConns, combatInputConn)
table.insert(extraConns, RunService.RenderStepped:Connect(function()
    if state.destroyed then return end
    crosshairLabel.Visible = state.crosshair
    fovCircle.Visible = state.drawFov
    local radius = math.clamp(tonumber(state.fovRadius) or 120, 40, 500)
    fovCircle.Size = UDim2.fromOffset(radius * 2, radius * 2)
end))

local function isKillerFacingPlayer(killerRoot, myRoot)
    if not state.parryFaceCheck then return true end
    if not killerRoot or not myRoot then return false end
    local look = killerRoot.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z)
    local toPlayer = Vector3.new(myRoot.Position.X - killerRoot.Position.X, 0, myRoot.Position.Z - killerRoot.Position.Z)
    if flatLook.Magnitude < 0.001 or toPlayer.Magnitude < 0.001 then return true end
    local dot = math.clamp(flatLook.Unit:Dot(toPlayer.Unit), -1, 1)
    local angleDeg = math.deg(math.acos(dot))
    return angleDeg <= ((tonumber(state.parryFaceAngle) or 80) * 0.5)
end
local function executeParryAction()
    local char = LocalPlayer.Character
    if not char then return false end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local dagger = char:FindFirstChild("Parrying Dagger") or (bp and bp:FindFirstChild("Parrying Dagger"))
    if not dagger then return false end
    if bp and dagger.Parent == bp then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function() hum:EquipTool(dagger) end)
            task.wait(0.05)
        end
    end
    local itemKey = (KeybindsConfig and typeof(KeybindsConfig.getRaw) == "function" and KeybindsConfig.getRaw("item")) or tostring(LocalPlayer:GetAttribute("kb_item") or "MouseButton2")
    pcall(function()
        if itemKey == "MouseButton1" then
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
            task.delay(0.05, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1) end) end)
        elseif itemKey == "MouseButton2" then
            VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 1)
            task.delay(0.05, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 1) end) end)
        else
            local kc = Enum.KeyCode[itemKey] or Enum.KeyCode.Q
            VirtualInputManager:SendKeyEvent(true, kc, false, game)
            task.delay(0.05, function() pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end)
        end
    end)
    return true
end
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
isKillerPlayer = function(plr, char)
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
local hookedTofEffects = nil
local hookedCameraShaker = nil
local originalTofAimDirection = nil
local originalTofOwn = nil
local originalShakeOnce = nil
local originalStartShake = nil
local function silentAimTarget()
    if not state.tofSilentAim or state.destroyed or isKillerPlayer(LocalPlayer, LocalPlayer.Character) then return nil end
    local camera = workspace.CurrentCamera
    local localChar = LocalPlayer.Character
    if not camera or not localChar then return nil end
    local origin = camera.CFrame.Position
    local best, bestDist = nil, 280
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = { localChar }
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and isKillerPlayer(plr, plr.Character) then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local part = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and part then
                local delta = part.Position - origin
                local dist = delta.Magnitude
                if dist < bestDist then
                    local hit = workspace:Raycast(origin, delta, rayParams)
                    if not hit or hit.Instance:IsDescendantOf(plr.Character) then
                        best, bestDist = part, dist
                    end
                end
            end
        end
    end
    if not best then return nil end
    local velocity = best.AssemblyLinearVelocity or Vector3.zero
    local lead = math.clamp(tonumber(state.tofPrediction) or 25, 0, 50) / 100
    return best.Position + Vector3.new(velocity.X, velocity.Y * 0.15, velocity.Z) * lead
end
local function ensureNoRecoilHook()
    if hookedCameraShaker then return end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local module = modules and modules:FindFirstChild("CameraShaker")
    if not module then return end
    local ok, shaker = pcall(require, module)
    if not ok or type(shaker) ~= "table" then return end
    hookedCameraShaker = shaker
    if type(shaker.ShakeOnce) == "function" then
        originalShakeOnce = shaker.ShakeOnce
        shaker.ShakeOnce = function(self, ...)
            if state.gunNoRecoil then return nil end
            return originalShakeOnce(self, ...)
        end
    end
    if type(shaker.StartShake) == "function" then
        originalStartShake = shaker.StartShake
        shaker.StartShake = function(self, ...)
            if state.gunNoRecoil then
                return { StartFadeOut = function() end }
            end
            return originalStartShake(self, ...)
        end
    end
end
local function ensureTofSilentAimHook()
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local items = modules and modules:FindFirstChild("Items")
    local tof = items and items:FindFirstChild("TwistOfFate")
    local effects = tof and tof:FindFirstChild("TwistoffateEffects")
    if not effects then return end
    local ok, api = pcall(require, effects)
    if not ok or type(api) ~= "table" or hookedTofEffects == api then return end
    hookedTofEffects = api
    if type(api.aimDirection) == "function" then
        originalTofAimDirection = api.aimDirection
        api.aimDirection = function(character, ...)
            local result = originalTofAimDirection(character, ...)
            if state.tofSilentAim and character == LocalPlayer.Character then
                local target = silentAimTarget()
                if target then return target end
            end
            return result
        end
    end
    if type(api.own) == "function" then
        originalTofOwn = api.own
        api.own = function(character, ...)
            if character == LocalPlayer.Character and state.gunNoRecoil then ensureNoRecoilHook() end
            return originalTofOwn(character, ...)
        end
    end
end
local function restoreCombatHooks()
    if hookedTofEffects then
        if originalTofAimDirection then hookedTofEffects.aimDirection = originalTofAimDirection end
        if originalTofOwn then hookedTofEffects.own = originalTofOwn end
    end
    if hookedCameraShaker then
        if originalShakeOnce then hookedCameraShaker.ShakeOnce = originalShakeOnce end
        if originalStartShake then hookedCameraShaker.StartShake = originalStartShake end
    end
    hookedTofEffects, hookedCameraShaker = nil, nil
    originalTofAimDirection, originalTofOwn = nil, nil
    originalShakeOnce, originalStartShake = nil, nil
end
pcall(ensureTofSilentAimHook)
pcall(ensureNoRecoilHook)
table.insert(extraConns, RunService.Heartbeat:Connect(function()
    if state.destroyed then return end
    if state.tofSilentAim then pcall(ensureTofSilentAimHook) end
    if state.gunNoRecoil then pcall(ensureNoRecoilHook) end
end))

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
table.insert(extraConns, workspace.ChildAdded:Connect(function(c)
    if state.destroyed then return end
    local ln = c.Name:lower()
    if c.Name == "Map" or c.Name == "Interractables" or ln:find("trap") or ln:find("armadilha") then
        lastMapScan = 0
    end
end))
table.insert(extraConns, workspace.ChildRemoved:Connect(function(c)
    if state.destroyed then return end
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
local lastTick = 0
local connLoop = RunService.Heartbeat:Connect(function()
    if state.destroyed then return end
    local now = os.clock()
    if now - lastTick < 0.35 then return end
    lastTick = now
    if now - lastMapScan >= 10.0 then
        lastMapScan = now
        refreshMapCache()
    end
    if not state.espEnabled then
        for plr, _ in pairs(plrHls) do clearPlayerVisuals(plr) end
        for gen, _ in pairs(genHls) do clearGenVisuals(gen) end
        for win, _ in pairs(winHls) do clearWindowVisuals(win) end
        for pal, _ in pairs(palHls) do clearPalletVisuals(pal) end
        for ex, _ in pairs(exitHls) do clearExitVisuals(ex) end
        for hk, _ in pairs(hookHls) do clearHookVisuals(hk) end
        for z, _ in pairs(zombieHls) do clearZombieVisuals(z) end
        for tr, _ in pairs(trapHls) do clearTrapVisuals(tr) end
        return
    end
    local lpChar = LocalPlayer.Character
    local lpRoot = lpChar and lpChar:FindFirstChild("HumanoidRootPart")
    local lpPos = lpRoot and lpRoot.Position
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")
            local isK = char and isKillerPlayer(plr, char)
            local show = char and hum and hum.Health > 0 and root and ((isK and state.showKiller) or (not isK and state.showSurvivors))
            if not show then
                clearPlayerVisuals(plr)
            else
                local col = isK and state.killerColor or state.survivorColor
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
                if state.showNames and head then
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
    if state.showGens then
        local seen = {}
        local amKiller = isKillerPlayer(LocalPlayer, LocalPlayer.Character)
        for _, gen in ipairs(mapCache.gens) do
            local part = getGenAdornee(gen)
            if part then
                seen[gen] = true
                local pct = getGenProgress(gen)
                local done = (pct ~= nil and pct >= 100)
                local col = done and state.genDoneColor or state.genColor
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
                if state.showGenProg then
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
        for gen, _ in pairs(genHls) do
            if not seen[gen] then clearGenVisuals(gen) end
        end
    else
        for gen, _ in pairs(genHls) do clearGenVisuals(gen) end
    end
    if state.showWindows then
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
                hl.Color3 = state.windowColor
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
                hl.FillColor = state.windowColor
                hl.OutlineColor = state.windowColor
                hl.Enabled = true
            end
        end
        for win, _ in pairs(winHls) do
            if not seenW[win] then clearWindowVisuals(win) end
        end
    else
        for win, _ in pairs(winHls) do clearWindowVisuals(win) end
    end
    if state.showPallets then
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
            hl.FillColor = state.palletColor
            hl.OutlineColor = state.palletColor
            hl.Enabled = true
        end
        for pal, _ in pairs(palHls) do
            if not seenP[pal] then clearPalletVisuals(pal) end
        end
    else
        for pal, _ in pairs(palHls) do clearPalletVisuals(pal) end
    end
    if state.showHooks then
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
            hl.FillColor = state.hookColor
            hl.OutlineColor = state.hookColor
            hl.Enabled = true
        end
        for hk, _ in pairs(hookHls) do
            if not seenH[hk] then clearHookVisuals(hk) end
        end
    else
        for hk, _ in pairs(hookHls) do clearHookVisuals(hk) end
    end
    if state.showZombies then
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
            hl.FillColor = state.zombieColor
            hl.OutlineColor = state.zombieColor
            hl.Enabled = true
        end
        for z, _ in pairs(zombieHls) do
            if not seenZ[z] then clearZombieVisuals(z) end
        end
    else
        for z, _ in pairs(zombieHls) do clearZombieVisuals(z) end
    end
    if state.showTraps then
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
                hl.FillColor = state.trapColor
                hl.OutlineColor = state.trapColor
                hl.Enabled = true
            end
        end
        for tr, _ in pairs(trapHls) do
            if not seenT[tr] then clearTrapVisuals(tr) end
        end
    else
        for tr, _ in pairs(trapHls) do clearTrapVisuals(tr) end
    end
    if state.showExits then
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
            hl.FillColor = state.exitColor
            hl.OutlineColor = state.exitColor
            hl.Enabled = true
            local part = getGenAdornee(ex)
            if state.showExitProg and part then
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
                    info.TextColor3 = state.exitColor
                end
                bg.Enabled = true
            elseif exitTags[ex] then
                exitTags[ex].Enabled = false
            end
        end
        for ex, _ in pairs(exitHls) do
            if not seenE[ex] then clearExitVisuals(ex) end
        end
    else
        for ex, _ in pairs(exitHls) do clearExitVisuals(ex) end
    end
end)
local extraVisualHls = {}
local itemBillboards = {}
local savedXrayTransparency = setmetatable({}, { __mode = "k" })
local savedEffectEnabled = setmetatable({}, { __mode = "k" })
local savedTerrainDecoration = nil
local lastExtraVisualScan = 0
local function getOrCreateExtraHighlight(obj, color, name)
    if not obj or not obj.Parent then return nil end
    local h = extraVisualHls[obj]
    if not h or h.Parent ~= espFolder then
        if h then pcall(function() h:Destroy() end) end
        h = Instance.new("Highlight")
        h.Name = name or "EvAExtraESP"
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.FillTransparency = 0.55
        h.OutlineTransparency = 0.05
        h.Parent = espFolder
        extraVisualHls[obj] = h
    end
    h.Adornee = obj:IsA("Model") or obj:IsA("BasePart") and obj or obj:FindFirstAncestorOfClass("Model")
    h.FillColor = color
    h.OutlineColor = color
    h.Enabled = true
    return h
end
local function isWorldObject(obj)
    return obj and obj.Parent and not obj:IsDescendantOf(gui) and not obj:IsDescendantOf(espFolder)
end
local function refreshExtraVisuals()
    local seen = {}
    local function addTagged(tags, enabled, color, name)
        if not enabled then return end
        for _, tag in ipairs(tags) do
            for _, obj in ipairs(CollectionService:GetTagged(tag)) do
                if isWorldObject(obj) then
                    seen[obj] = true
                    getOrCreateExtraHighlight(obj, color, name)
                end
            end
        end
    end
    addTagged({"049-2", "Zombie", "zombie"}, state.showZombies, state.zombieColor, "EvAZombieESP")
    addTagged({"pumpkin", "Pumpkin"}, state.showPumpkins, Color3.fromRGB(255, 150, 30), "EvAPumpkinESP")
    addTagged({"Hatch", "hatch"}, state.showHatches, Color3.fromRGB(185, 105, 255), "EvAHatchESP")
    addTagged({"HookPoint", "Spike"}, state.showHatches, state.hookColor, "EvAHookESP")
    for obj, h in pairs(extraVisualHls) do
        if not seen[obj] then h.Enabled = false end
    end
    if state.showItems then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and not isKillerPlayer(plr, plr.Character) then
                local head = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
                local item = tostring(plr:GetAttribute("EquippedItem") or "")
                local guiItem = itemBillboards[plr]
                if item ~= "" and head then
                    if not guiItem or guiItem.Parent ~= espFolder then
                        guiItem = Instance.new("BillboardGui")
                        guiItem.Name = "EvAItemESP_" .. plr.Name
                        guiItem.Size = UDim2.fromOffset(130, 22)
                        guiItem.StudsOffset = Vector3.new(0, 3.2, 0)
                        guiItem.AlwaysOnTop = true
                        guiItem.Parent = espFolder
                        local label = Instance.new("TextLabel")
                        label.Name = "Item"
                        label.Size = UDim2.fromScale(1, 1)
                        label.BackgroundTransparency = 1
                        label.Font = Enum.Font.GothamBold
                        label.TextSize = 11
                        label.TextStrokeTransparency = 0.25
                        label.TextColor3 = Color3.fromRGB(255, 235, 120)
                        label.Parent = guiItem
                        itemBillboards[plr] = guiItem
                    end
                    guiItem.Adornee = head
                    guiItem.Item.Text = plr.DisplayName .. " | " .. item
                    guiItem.Enabled = true
                elseif guiItem then guiItem.Enabled = false end
            end
        end
    else
        for _, b in pairs(itemBillboards) do b.Enabled = false end
    end
end
local function applyExtraWorldVisuals()
    local lighting = game:GetService("Lighting")
    if state.noBlur or state.noScreenFx then
        for _, obj in ipairs(lighting:GetDescendants()) do
            if obj:IsA("BlurEffect") or obj:IsA("DepthOfFieldEffect") or (state.noScreenFx and (obj:IsA("BloomEffect") or obj:IsA("SunRaysEffect") or obj:IsA("ColorCorrectionEffect"))) then
                if savedEffectEnabled[obj] == nil then savedEffectEnabled[obj] = obj.Enabled end
                obj.Enabled = false
            end
        end
    else
        for obj, enabled in pairs(savedEffectEnabled) do if obj and obj.Parent then obj.Enabled = enabled end end
        table.clear(savedEffectEnabled)
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        if savedTerrainDecoration == nil then savedTerrainDecoration = terrain.Decoration end
        if state.removeGrass then terrain.Decoration = false elseif savedTerrainDecoration ~= nil then terrain.Decoration = savedTerrainDecoration end
    end
    if state.wallXray then
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            local params = OverlapParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {char, gui, espFolder}
            for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, 12, params)) do
                if part:IsA("BasePart") and part.Transparency < 0.95 and not part:IsDescendantOf(char) then
                    if savedXrayTransparency[part] == nil then savedXrayTransparency[part] = part.LocalTransparencyModifier end
                    part.LocalTransparencyModifier = math.max(part.LocalTransparencyModifier, 0.72)
                end
            end
        end
    else
        for part, transparency in pairs(savedXrayTransparency) do if part and part.Parent then part.LocalTransparencyModifier = transparency end end
        table.clear(savedXrayTransparency)
    end
end
local extraVisualConn = RunService.Heartbeat:Connect(function()
    if state.destroyed then return end
    if tick() - lastExtraVisualScan >= 0.35 then
        lastExtraVisualScan = tick()
        pcall(refreshExtraVisuals)
    end
    pcall(applyExtraWorldVisuals)
end)
table.insert(extraConns, extraVisualConn)

local connLeave = Players.PlayerRemoving:Connect(clearPlayerVisuals)
local okKB, KeybindsConfig = pcall(function()
    return require(game:GetService("ReplicatedStorage"):WaitForChild("Modules"):WaitForChild("Survivors"):WaitForChild("KeybindsConfig"))
end)
if not okKB then KeybindsConfig = nil end
local triggeredThisCheck = false
local lastGoalRot = nil
local lastLineRot = nil
local lastDiff = nil
local lastSkillGui = nil

-- Trap results are still normalized server-side when the executor supports hooks.
if not (getgenv and getgenv()._EvATrapSkillHooked) and hookmetamethod and getnamecallmethod then
    if getgenv then getgenv()._EvATrapSkillHooked = true end
    local oldTrapNc
    oldTrapNc = hookmetamethod(game, "__namecall", function(self, ...)
        local st = getgenv and getgenv()._EvADistState
        local method = getnamecallmethod()
        if st and not st.destroyed and st.autoTrapSkillCheck and method == "FireServer" and self.Name == "TrapSkillResult" then
            local args = { ... }
            for i, v in ipairs(args) do
                if type(v) == "boolean" then
                    args[i] = true
                elseif type(v) == "string" then
                    local low = string.lower(v)
                    if low == "fail" or low == "miss" or low == "bad" then args[i] = "Perfect" end
                end
            end
            return oldTrapNc(self, table.unpack(args))
        end
        return oldTrapNc(self, ...)
    end)
end

local function findSkillObject(root, ...)
    if not root then return nil end
    local names = { ... }
    for _, name in ipairs(names) do
        local obj = root:FindFirstChild(name, true)
        if obj then return obj end
    end
    return nil
end

local function skillObjectVisible(obj, root)
    if not obj or not obj:IsA("GuiObject") then return false end
    local cur = obj
    while cur and cur ~= root do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        cur = cur.Parent
    end
    return true
end

local function normalizeSkillKey(raw)
    if raw == nil then return "Space", Enum.KeyCode.Space end
    local text = tostring(raw)
    local name = text:match("Enum%.[^%.]+%.(.+)$") or text
    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    if name == "MouseButton1" or name == "MouseButton2" then
        return name, Enum.UserInputType[name]
    end
    local key = Enum.KeyCode[name]
    if key then return name, key end
    return "Space", Enum.KeyCode.Space
end

local function fireSkillCheckInput(actionBtn)
    local rawKey = "Space"
    if KeybindsConfig and typeof(KeybindsConfig.getRaw) == "function" then
        local ok, value = pcall(KeybindsConfig.getRaw, "skillcheck")
        if ok and value ~= nil then rawKey = value end
    end
    local keyName, inputCode = normalizeSkillKey(rawKey)

    -- First use the game's own button callback when available. This is more
    -- reliable than synthetic InputBegan events and works on touch/mobile UI.
    if actionBtn and actionBtn.Parent and actionBtn:IsA("GuiButton") then
        pcall(function() actionBtn:Activate() end)
        if typeof(firesignal) == "function" then
            pcall(function() firesignal(actionBtn.MouseButton1Click) end)
            pcall(function() firesignal(actionBtn.MouseButton1Down) end)
        end
    end

    pcall(function()
        if keyName == "MouseButton1" then
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
            task.delay(0.025, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1) end) end)
        elseif keyName == "MouseButton2" then
            VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 1)
            task.delay(0.025, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 1) end) end)
        else
            VirtualInputManager:SendKeyEvent(true, inputCode, false, game)
            task.delay(0.025, function() pcall(function() VirtualInputManager:SendKeyEvent(false, inputCode, false, game) end) end)
        end
    end)
end

local function resetSkillState()
    triggeredThisCheck = false
    lastGoalRot = nil
    lastLineRot = nil
    lastDiff = nil
    lastSkillGui = nil
end

local function angleDistance(a, b)
    local d = math.abs((a - b) % 360)
    return math.min(d, 360 - d)
end

-- Remote skill checks are the authoritative path used by Violance District.
-- Keep this separate from the visual fallback so missing/renamed UI never breaks
-- the script and so every RemoteEvent connection can be disconnected on unload.
local skillRemoteConns = {}
local skillRemoteGeneration = 0
local remoteActiveUntil = 0
local function isLocalKiller()
    local char = LocalPlayer and LocalPlayer.Character
    return char and isKillerPlayer and isKillerPlayer(LocalPlayer, char) or false
end
local function connectSkillRemote(remote, callback)
    if not remote or not remote:IsA("RemoteEvent") then return end
    local ok, conn = pcall(function() return remote.OnClientEvent:Connect(callback) end)
    if ok and conn then table.insert(skillRemoteConns, conn) end
end
local function remoteDelay(character)
    local speed = tonumber(character and character:GetAttribute("skillcheckspeed")) or 1
    local window = math.max(1.3 * speed, 0.4)
    return 0.54 + math.clamp(window * (0.26 + math.random() * 0.14), 0.12, 0.5)
end
local function remoteStillValid(character, attrName, requestId)
    if state.destroyed or not state.autoSkillCheck or isLocalKiller() then return false end
    if not character or character ~= LocalPlayer.Character or not character.Parent then return false end
    local interactable = character:FindFirstChild("CheckInterractable")
    if not interactable or interactable:GetAttribute(attrName) ~= true then return false end
    return requestId == nil or interactable:GetAttribute(attrName == "isRepairing" and "RepairRequestId" or "HealRequestId") == requestId
end
local function setupRemoteSkillChecks()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local generator = remotes and remotes:FindFirstChild("Generator")
    local healing = remotes and remotes:FindFirstChild("Healing")
    local genEvent = generator and generator:FindFirstChild("SkillCheckEvent")
    local genResult = generator and generator:FindFirstChild("SkillCheckResultEvent")
    local healEvent = healing and healing:FindFirstChild("SkillCheckEvent")
    local healResult = healing and healing:FindFirstChild("SkillCheckResultEvent")

    connectSkillRemote(genEvent, function(genModel, genPoint, token, character, requestId)
        if not state.autoSkillCheck or state.autoSkillCheckMode ~= "Great" then return end
        if not remoteStillValid(character, "isRepairing", requestId) then return end
        skillRemoteGeneration += 1
        local generation = skillRemoteGeneration
        local delayWindow = remoteDelay(character)
        remoteActiveUntil = tick() + delayWindow + 0.35
        task.delay(delayWindow, function()
            if generation ~= skillRemoteGeneration or not remoteStillValid(character, "isRepairing", requestId) then return end
            if genResult and genResult:IsA("RemoteEvent") then
                pcall(function() genResult:FireServer("success", 1, genModel, genPoint, token, character) end)
            end
            if generation == skillRemoteGeneration then remoteActiveUntil = 0 end
        end)
    end)
    connectSkillRemote(healEvent, function(skillData, token, character, requestId)
        if not state.autoSkillCheck or state.autoSkillCheckMode ~= "Great" then return end
        if not remoteStillValid(character, "isHealing", requestId) then return end
        skillRemoteGeneration += 1
        local generation = skillRemoteGeneration
        local delayWindow = remoteDelay(character)
        remoteActiveUntil = tick() + delayWindow + 0.35
        task.delay(delayWindow, function()
            if generation ~= skillRemoteGeneration or not remoteStillValid(character, "isHealing", requestId) then return end
            if healResult and healResult:IsA("RemoteEvent") then
                pcall(function() healResult:FireServer("success", 1, skillData, token, character) end)
            end
            if generation == skillRemoteGeneration then remoteActiveUntil = 0 end
        end)
    end)
end
pcall(setupRemoteSkillChecks)

local connSkill = RunService.RenderStepped:Connect(function()
    if state.destroyed or (not state.autoSkillCheck and not state.autoTrapSkillCheck) then
        resetSkillState()
        return
    end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local scGui = pg and (pg:FindFirstChild("SkillCheckPromptGui", true) or pg:FindFirstChild("SkillCheck", true))
    if not scGui or (scGui:IsA("LayerCollector") and not scGui.Enabled) then
        resetSkillState()
        return
    end

    -- Do not assume that Check is a Frame or a direct child. The game has used
    -- Frame, ImageLabel and nested containers across updates.
    local line = findSkillObject(scGui, "Line", "Needle", "Indicator")
    local goal = findSkillObject(scGui, "Goal", "Success", "SuccessZone")
    local trapGoal = findSkillObject(scGui, "TrapGoal")
    local trapPerfect = findSkillObject(scGui, "TrapPerfect", "Perfect")
    local actionBtn = findSkillObject(scGui, "Action", "Confirm", "Input")
    if not line or not skillObjectVisible(line, scGui) then
        resetSkillState()
        return
    end

    if lastSkillGui ~= scGui then
        resetSkillState()
        lastSkillGui = scGui
    end

    local isTrapSkill = (trapPerfect and skillObjectVisible(trapPerfect, scGui)) or (trapGoal and skillObjectVisible(trapGoal, scGui))
    local targetObj = isTrapSkill and ((trapPerfect and skillObjectVisible(trapPerfect, scGui) and trapPerfect) or trapGoal) or goal
    if not targetObj or not skillObjectVisible(targetObj, scGui) then
        resetSkillState()
        lastSkillGui = scGui
        return
    end
    if isTrapSkill and not state.autoTrapSkillCheck then return end
    if not isTrapSkill and not state.autoSkillCheck then return end
    if not isTrapSkill and state.autoSkillCheckMode == "Great" and tick() < remoteActiveUntil then
        return
    end

    local lineRot = (tonumber(line.Rotation) or 0) % 360
    local targetRot = (tonumber(targetObj.Rotation) or 0) % 360
    local diff = (lineRot - targetRot) % 360

    -- The original game art places the needle about 109 degrees from the
    -- zone's Rotation. Use a wider detection band and crossing detection so a
    -- fast needle cannot skip the narrow 103..115 degree interval.
    local skillMode = tostring(state.autoSkillCheckMode or "Great")
    local hit
    if isTrapSkill then
        hit = angleDistance(diff, 109) <= 16
    elseif skillMode == "Good" then
        hit = diff >= 121 and diff <= 147
    elseif skillMode == "Legit" then
        hit = diff >= 104.5 and diff <= 113
    else
        hit = angleDistance(diff, 109) <= 20
    end
    if lastDiff ~= nil then
        local moved = angleDistance(diff, lastDiff)
        if moved < 180 and not hit and angleDistance(lastDiff, 109) > (isTrapSkill and 16 or 20) and moved >= 1 then
            -- A render frame can jump across the exact sweet spot; fire once
            -- when the needle crosses the target direction.
            local crossed = (lastDiff < 109 and diff > 109) or (lastDiff > 109 and diff < 109)
            if crossed then hit = true end
        end
    end
    if lastGoalRot ~= nil and angleDistance(targetRot, lastGoalRot) > 2 then
        triggeredThisCheck = false
    end
    if lastLineRot ~= nil and angleDistance(lineRot, lastLineRot) > 300 then
        triggeredThisCheck = false
    end
    if hit and not triggeredThisCheck then
        triggeredThisCheck = true
        fireSkillCheckInput(actionBtn)
        task.delay(isTrapSkill and 0.16 or 0.22, function()
            if not state.destroyed then triggeredThisCheck = false end
        end)
    end
    lastGoalRot = targetRot
    lastLineRot = lineRot
    lastDiff = diff
end)

-- Section 1: Animation-Driven Auto Parry, Parry Circle, Face Cone
local KILLER_ATTACK_ANIMS = {
    SLASHER = { ["129626174716003"] = true, ["113691709436161"] = true },
    ABYS = { ["125430111937587"] = true, ["101636125032002"] = true },
    MYERS = { ["117042998468241"] = true, ["133963973694098"] = true },
    VEIL = { ["84926129581106"] = true, ["81963230963908"] = true },
    JEFF = { ["93902163029544"] = true, ["75618342544502"] = true, ["104540716539347"] = true, ["79310600168078"] = true },
    BUTCHER = { ["127417297154354"] = true, ["83333467665074"] = true },
    MASKED = { ["105374834496520"] = true, ["111920872708571"] = true, ["106871536134254"] = true, ["138720291317243"] = true, ["115244153053858"] = true, ["130593238885843"] = true },
    CURE = { ["135002183282873"] = true, ["121216847022485"] = true },
    HIDDEN = { ["113255068724446"] = true, ["74968262036854"] = true, ["98163597193511"] = true },
}
local ALL_ATTACK_ANIMS = {}
for _, pool in pairs(KILLER_ATTACK_ANIMS) do
    for id in pairs(pool) do ALL_ATTACK_ANIMS[id] = true end
end
local LUNGE_ANIM_IDS = {
    SLASHER = "rbxassetid://129626174716003",
    ABYS = "rbxassetid://125430111937587",
    MYERS = "rbxassetid://117042998468241",
    VEIL = "rbxassetid://84926129581106",
    JEFF = "rbxassetid://93902163029544",
    BUTCHER = "rbxassetid://127417297154354",
    MASKED = "rbxassetid://105374834496520",
    CURE = "rbxassetid://135002183282873",
    HIDDEN = "rbxassetid://113255068724446",
}
local animIdCache = setmetatable({}, { __mode = "k" })
local function getNumericAnimId(animObj)
    if not animObj then return nil end
    local cached = animIdCache[animObj]
    if cached ~= nil then return cached or nil end
    local num = string.match(tostring(animObj.AnimationId or ""), "%d+")
    animIdCache[animObj] = num or false
    return num
end
local function getAttackPoolForKiller(kType)
    local lower = string.lower(tostring(kType or ""))
    if string.find(lower, "slasher") then return KILLER_ATTACK_ANIMS.SLASHER
    elseif string.find(lower, "abys") then return KILLER_ATTACK_ANIMS.ABYS
    elseif string.find(lower, "myers") then return KILLER_ATTACK_ANIMS.MYERS
    elseif string.find(lower, "veil") then return KILLER_ATTACK_ANIMS.VEIL
    elseif string.find(lower, "butcher") or string.find(lower, "bucther") then return KILLER_ATTACK_ANIMS.BUTCHER
    elseif string.find(lower, "masked") then return KILLER_ATTACK_ANIMS.MASKED
    elseif string.find(lower, "cure") then return KILLER_ATTACK_ANIMS.CURE
    elseif string.find(lower, "hidden") then return KILLER_ATTACK_ANIMS.HIDDEN
    elseif string.find(lower, "jeff") then return KILLER_ATTACK_ANIMS.JEFF end
    return ALL_ATTACK_ANIMS
end
local function isKillerAttackTrack(track, kName)
    if not track or not track.Animation then return false end
    local nid = getNumericAnimId(track.Animation)
    if nid then
        local pool = getAttackPoolForKiller(kName)
        if pool[nid] or ALL_ATTACK_ANIMS[nid] then
            return true
        end
    end
    local comb = (tostring(track.Name or "") .. " " .. tostring(track.Animation.Name or "")):lower()
    if comb:find("attack") or comb:find("slash") or comb:find("swing") or comb:find("lunge") or comb:find("hit") or comb:find("m1") or comb:find("strike") or comb:find("stab") then
        return true
    end
    return false
end

local lastParryAttempt = 0
local function triggerParryWithThrottle()
    if not state.autoParry or not LocalPlayer.Character then return end
    local char = LocalPlayer.Character
    local eq = tostring(LocalPlayer:GetAttribute("EquippedItem") or ""):lower()
    local tool = char:FindFirstChildOfClass("Tool")
    local tn = tool and tool.Name:lower() or ""
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local hasDagger = eq:find("parry") or eq:find("dagger") or tn:find("parry") or tn:find("dagger")
        or (bp and (bp:FindFirstChild("Parrying Dagger") ~= nil))
    if not hasDagger then return end
    local now = os.clock()
    if (now - lastParryAttempt) < 1.2 then return end
    lastParryAttempt = now
    task.spawn(executeParryAction)
end

-- Watch killer animations for Auto Parry
local trackedKillerAnimators = setmetatable({}, { __mode = "k" })
local function evaluateKillerTrack(track, char, plr)
    if state.destroyed or not LocalPlayer.Character or not track or not track.Animation then return end
    local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local killerRoot = char:FindFirstChild("HumanoidRootPart")
    local distance = (myRoot and killerRoot) and (myRoot.Position - killerRoot.Position).Magnitude or math.huge
    if state.autoParry then
        local kName = getKillerName(plr, char)
        if isKillerAttackTrack(track, kName) and distance <= (tonumber(state.parryDist) or 13) and isKillerFacingPlayer(killerRoot, myRoot) then
            triggerParryWithThrottle()
        end
    end
end
local function watchKillerChar(char, plr)
    local hum = char:WaitForChild("Humanoid", 5)
    local anim = hum and hum:WaitForChild("Animator", 5)
    if not anim or state.destroyed then return end
    trackedKillerAnimators[plr] = { animator = anim, char = char }
    table.insert(extraConns, anim.AnimationPlayed:Connect(function(track)
        if state.destroyed or not isKillerPlayer(plr, char) then return end
        evaluateKillerTrack(track, char, plr)
    end))
end
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then
        if p.Character then task.spawn(watchKillerChar, p.Character, p) end
        table.insert(extraConns, p.CharacterAdded:Connect(function(c) task.spawn(watchKillerChar, c, p) end))
    end
end
table.insert(extraConns, Players.PlayerAdded:Connect(function(p)
    if p ~= LocalPlayer then
        table.insert(extraConns, p.CharacterAdded:Connect(function(c) task.spawn(watchKillerChar, c, p) end))
    end
end))
do
    local tapAccum = 0
    table.insert(extraConns, RunService.Heartbeat:Connect(function(dt)
        if state.destroyed or not state.autoParry then return end
        tapAccum = tapAccum + dt
        if tapAccum < 0.03 then return end
        tapAccum = 0
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot or isKillerPlayer(LocalPlayer, myChar) then return end
        local maxRange = tonumber(state.parryDist) or 13
        local maxRangeSq = maxRange * maxRange
        for plr, info in pairs(trackedKillerAnimators) do
            if plr and plr.Parent and info.char and info.char.Parent and isKillerPlayer(plr, info.char) then
                local anim = info.animator
                local kRoot = info.char:FindFirstChild("HumanoidRootPart")
                if anim and anim.Parent and kRoot then
                    local delta = myRoot.Position - kRoot.Position
                    if ((delta.X * delta.X) + (delta.Y * delta.Y) + (delta.Z * delta.Z)) <= maxRangeSq then
                        if isKillerFacingPlayer(kRoot, myRoot) then
                            for _, track in ipairs(anim:GetPlayingAnimationTracks()) do
                                if track.IsPlaying and isKillerAttackTrack(track, getKillerName(plr, info.char)) then
                                    triggerParryWithThrottle()
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end
    end))
end

-- Parry Circle & Killer Face Cone visuals
local parryRingFolder = Instance.new("Folder")
parryRingFolder.Name = "EvAParryCircle"
parryRingFolder.Parent = workspace
local RING_SEGMENTS = 28
local ringParts = table.create(RING_SEGMENTS)
for i = 1, RING_SEGMENTS do
    local seg = Instance.new("Part")
    seg.Name = "RingSeg_" .. i
    seg.Anchored = true
    seg.CanCollide = false
    seg.CanQuery = false
    seg.CanTouch = false
    seg.CastShadow = false
    seg.Material = Enum.Material.Neon
    seg.Transparency = 1
    seg.Color = Color3.fromRGB(255, 0, 0)
    seg.Size = Vector3.new(0.16, 0.06, 1.4)
    seg.Parent = parryRingFolder
    ringParts[i] = seg
end

local coneFolder = Instance.new("Folder")
coneFolder.Name = "EvAKillerFaceCone"
coneFolder.Parent = workspace
local ARC_SEGMENTS = 8
local TOTAL_CONE_PARTS = 3 + ARC_SEGMENTS
local coneParts = table.create(TOTAL_CONE_PARTS)
local coneCFrames = table.create(TOTAL_CONE_PARTS)
local function makeConeBar(name, idx)
    local p = Instance.new("Part")
    p.Name = name
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.Neon
    p.Transparency = 1
    p.Color = Color3.fromRGB(255, 255, 255)
    p.Size = Vector3.new(0.14, 0.06, 1)
    p.Parent = coneFolder
    coneParts[idx] = p
    coneCFrames[idx] = CFrame.identity
    return p
end
local coneLeft = makeConeBar("ConeLeftEdge", 1)
local coneRight = makeConeBar("ConeRightEdge", 2)
local coneCenter = makeConeBar("ConeCenterLine", 3)
local coneArcs = table.create(ARC_SEGMENTS)
for i = 1, ARC_SEGMENTS do
    coneArcs[i] = makeConeBar("ConeArc_" .. i, 3 + i)
end
local isConeVisible = false
local lastConeRadius = -1
local lastConeAngle = -1
local lastInRangeState = nil
local cachedKRoot, cachedKHum = nil, nil
task.spawn(function()
    while not state.destroyed do
        if state.showFaceCone then
            local foundR, foundH = nil, nil
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and isKillerPlayer(plr, plr.Character) then
                    local kr = plr.Character:FindFirstChild("HumanoidRootPart")
                    local kh = plr.Character:FindFirstChildOfClass("Humanoid")
                    if kr and kh and kh.Health > 0 then
                        foundR, foundH = kr, kh
                        break
                    end
                end
            end
            cachedKRoot, cachedKHum = foundR, foundH
        end
        task.wait(0.35)
    end
end)
table.insert(extraConns, RunService.RenderStepped:Connect(function()
    if state.destroyed then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not state.parryCircle or not root or not hum or hum.Health <= 0 then
        for i = 1, RING_SEGMENTS do ringParts[i].Transparency = 1 end
    else
        local radius = tonumber(state.parryDist) or 13
        local col = state.autoParry and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
        local hipOffset = (hum.HipHeight > 0 and (hum.HipHeight + (root.Size.Y * 0.5))) or 2.8
        local centerPos = root.Position - Vector3.new(0, hipOffset - 0.08, 0)
        local stepAngle = (math.pi * 2) / RING_SEGMENTS
        local segLen = (2 * radius * math.sin(stepAngle * 0.5)) + 0.06
        for i = 1, RING_SEGMENTS do
            local a1 = (i - 1) * stepAngle
            local a2 = i * stepAngle
            local p1 = centerPos + Vector3.new(math.cos(a1) * radius, 0, math.sin(a1) * radius)
            local p2 = centerPos + Vector3.new(math.cos(a2) * radius, 0, math.sin(a2) * radius)
            local mid = (p1 + p2) * 0.5
            local seg = ringParts[i]
            seg.Color = col
            seg.Transparency = 0.22
            seg.Size = Vector3.new(0.16, 0.06, segLen)
            seg.CFrame = CFrame.lookAt(mid, p2)
        end
    end
    if not state.showFaceCone or not cachedKRoot or not cachedKRoot.Parent or not cachedKHum or not cachedKHum.Parent or cachedKHum.Health <= 0 then
        if isConeVisible then
            isConeVisible = false
            for i = 1, TOTAL_CONE_PARTS do coneParts[i].Transparency = 1 end
        end
    else
        local radius = tonumber(state.parryDist) or 13
        local angleDeg = tonumber(state.parryFaceAngle) or 80
        local halfRad = math.rad(angleDeg * 0.5)
        if radius ~= lastConeRadius or angleDeg ~= lastConeAngle then
            lastConeRadius = radius
            lastConeAngle = angleDeg
            local dashLen = math.max(0.25, (radius * ((halfRad * 2) / ARC_SEGMENTS)) * 0.65)
            coneLeft.Size = Vector3.new(0.14, 0.06, radius)
            coneRight.Size = Vector3.new(0.14, 0.06, radius)
            coneCenter.Size = Vector3.new(0.16, 0.07, radius)
            for i = 1, ARC_SEGMENTS do coneArcs[i].Size = Vector3.new(0.14, 0.06, dashLen) end
        end
        local look = cachedKRoot.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        flatLook = (flatLook.Magnitude < 0.001) and Vector3.new(0, 0, -1) or flatLook.Unit
        local hipOffset = (cachedKHum.HipHeight > 0 and (cachedKHum.HipHeight + (cachedKRoot.Size.Y * 0.5))) or 2.8
        local origin = cachedKRoot.Position - Vector3.new(0, hipOffset - 0.08, 0)
        local inRangeAndFacing = false
        if root then
            local dx = root.Position.X - cachedKRoot.Position.X
            local dz = root.Position.Z - cachedKRoot.Position.Z
            if ((dx * dx) + (dz * dz)) <= (radius * radius) then
                inRangeAndFacing = isKillerFacingPlayer(cachedKRoot, root)
            end
        end
        if inRangeAndFacing ~= lastInRangeState then
            lastInRangeState = inRangeAndFacing
            local edgeCol = inRangeAndFacing and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 255, 255)
            local midCol = inRangeAndFacing and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(0, 255, 255)
            coneLeft.Color = edgeCol
            coneRight.Color = edgeCol
            coneCenter.Color = midCol
            for i = 1, ARC_SEGMENTS do coneArcs[i].Color = edgeCol end
        end
        if not isConeVisible then
            isConeVisible = true
            coneLeft.Transparency = 0.2
            coneRight.Transparency = 0.2
            coneCenter.Transparency = 0.12
            for i = 1, ARC_SEGMENTS do coneArcs[i].Transparency = 0.2 end
        end
        local cosH, sinH = math.cos(halfRad), math.sin(halfRad)
        local fx, fz = flatLook.X, flatLook.Z
        local leftTip = origin + (Vector3.new((fx * cosH) + (fz * sinH), 0, (-fx * sinH) + (fz * cosH)) * radius)
        local rightTip = origin + (Vector3.new((fx * cosH) - (fz * sinH), 0, (fx * sinH) + (fz * cosH)) * radius)
        local centerTip = origin + (flatLook * radius)
        coneCFrames[1] = CFrame.lookAt((origin + leftTip) * 0.5, leftTip)
        coneCFrames[2] = CFrame.lookAt((origin + rightTip) * 0.5, rightTip)
        coneCFrames[3] = CFrame.lookAt((origin + centerTip) * 0.5, centerTip)
        local stepArc = (halfRad * 2) / ARC_SEGMENTS
        for i = 1, ARC_SEGMENTS do
            local aMid = -halfRad + ((i - 0.5) * stepArc)
            local cA, sA = math.cos(aMid), math.sin(aMid)
            local segDir = Vector3.new((fx * cA) + (fz * sA), 0, (-fx * sA) + (fz * cA))
            local segPos = origin + (segDir * radius)
            coneCFrames[3 + i] = CFrame.lookAt(segPos, segPos + Vector3.new(-segDir.Z, 0, segDir.X))
        end
        workspace:BulkMoveTo(coneParts, coneCFrames, Enum.BulkMoveMode.FireCFrameChanged)
    end
end))

-- Section 2: Mobile Aim Lock Buttons & Twist of Fate V4
task.spawn(function()
    local hookedMob = setmetatable({}, { __mode = "k" })
    while not state.destroyed do
        pcall(function()
            local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            if not pg then return end
            local survBtn = pg:FindFirstChild("Survivor-mob") and pg["Survivor-mob"]:FindFirstChild("Controls") and pg["Survivor-mob"].Controls:FindFirstChild("Gui-mob")
            if survBtn and not hookedMob[survBtn] then
                hookedMob[survBtn] = true
                table.insert(extraConns, survBtn.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then _G._EvAMobAimKiller = true end
                end))
                table.insert(extraConns, survBtn.InputEnded:Connect(function() _G._EvAMobAimKiller = false end))
            end
            local atkBtn = pg:FindFirstChild("Slasher-mob") and pg["Slasher-mob"]:FindFirstChild("Controls") and pg["Slasher-mob"].Controls:FindFirstChild("attack")
            if atkBtn and not hookedMob[atkBtn] then
                hookedMob[atkBtn] = true
                table.insert(extraConns, atkBtn.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then _G._EvAMobAimSurv = true end
                end))
                table.insert(extraConns, atkBtn.InputEnded:Connect(function() _G._EvAMobAimSurv = false end))
            end
        end)
        task.wait(1)
    end
end)

-- Twist of Fate V4
local function findToFKillerInfo()
    local curState = (getgenv and getgenv()._EvADistState) or state
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    local bestChar, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and isKillerPlayer(plr, plr.Character) then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 then
                local d = (hrp.Position - myRoot.Position).Magnitude
                if d < bestDist then bestDist = d; bestChar = plr.Character end
            end
        end
    end
    if not bestChar then return nil end
    local targetHrp = bestChar:FindFirstChild("HumanoidRootPart")
    local targetTorso = bestChar:FindFirstChild("UpperTorso") or bestChar:FindFirstChild("Torso") or targetHrp
    if not targetHrp then return nil end
    local vel = targetHrp.AssemblyLinearVelocity
    local flatVel = Vector3.new(vel.X, 0, vel.Z)
    local predStuds = (tonumber(curState.tofPrediction) or 25) / 10
    local aimPos = targetTorso.Position
    if flatVel.Magnitude > 1.5 and predStuds > 0 then
        local look = targetHrp.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        local dir = (flatVel.Unit + ((flatLook.Magnitude > 0) and flatLook.Unit or Vector3.zero)).Unit
        aimPos = targetTorso.Position + (dir * predStuds)
    end
    return { aimPos = aimPos }
end
task.spawn(function()
    local mods = ReplicatedStorage:WaitForChild("Modules", 15)
    local items = mods and mods:WaitForChild("Items", 10)
    local tofFolder = items and items:WaitForChild("TwistOfFate", 10)
    if not tofFolder or state.destroyed then return end
    local ok3, modFx = pcall(require, tofFolder:WaitForChild("TwistoffateEffects", 5))
    if not (getgenv and getgenv()._EvAToFHooked) then
        if getgenv then getgenv()._EvAToFHooked = true end
        if ok3 and type(modFx) == "table" and type(modFx.aimDirection) == "function" then
            local oldAim = modFx.aimDirection
            modFx.aimDirection = function(char, camCFrame, ...)
                local st = (getgenv and getgenv()._EvADistState) or state
                if st and not st.destroyed and st.tofSilentAim and typeof(camCFrame) == "CFrame" then
                    local okI, info = pcall(findToFKillerInfo)
                    if okI and info and info.aimPos then
                        return oldAim(char, CFrame.lookAt(camCFrame.Position, info.aimPos), ...)
                    end
                end
                return oldAim(char, camCFrame, ...)
            end
        end
    end
end)

-- Section 3: No Window Blocked, Invis Dive, Invis Flow & Silent Anim Trigger
local function unmarkBlockedWindow(inst)
    if state.destroyed or not state.noWindowBlocked then return end
    if inst and inst.Parent and CollectionService:HasTag(inst, "Blocked") then
        pcall(function() CollectionService:RemoveTag(inst, "Blocked") end)
    end
end
local function setNoWindowBlocked(enabled)
    state.noWindowBlocked = enabled == true
    if state.noWindowBlocked then
        for _, obj in ipairs(CollectionService:GetTagged("Blocked")) do
            unmarkBlockedWindow(obj)
        end
    end
end
table.insert(extraConns, CollectionService:GetInstanceAddedSignal("Blocked"):Connect(function(inst)
    if state.noWindowBlocked then task.defer(unmarkBlockedWindow, inst) end
end))

-- Shared collision restore + Invis Dive + Invis Flow
local savedCollideStates, savedNoClipChar = {}, nil
local function restoreCharCollisions(char)
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            local prev = savedCollideStates[part]
            if prev ~= nil then part.CanCollide = prev end
        end
    end
    savedCollideStates = {}
    savedNoClipChar = nil
end

local diveNoclipConn, diveFlyConn, diveBV, diveBG, diveSavedC0 = nil, nil, nil, nil, nil
local function getDiveRootJoint(char)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:FindFirstChild("RootJoint") then return hrp.RootJoint end
    local lt = char:FindFirstChild("LowerTorso")
    if lt and lt:FindFirstChild("Root") then return lt.Root end
    return nil
end
local function setInvisDive(enabled)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if diveFlyConn then pcall(function() diveFlyConn:Disconnect() end) diveFlyConn = nil end
    if diveNoclipConn then pcall(function() diveNoclipConn:Disconnect() end) diveNoclipConn = nil end
    if diveBV then pcall(function() diveBV:Destroy() end) diveBV = nil end
    if diveBG then pcall(function() diveBG:Destroy() end) diveBG = nil end
    if not enabled or not char or not hrp or not hum then
        local wasOn = state.invisDive
        state.invisDive = false
        if wasOn and char and diveSavedC0 then
            local rj = getDiveRootJoint(char)
            if rj then rj.C0 = diveSavedC0 end
            diveSavedC0 = nil
        end
        if wasOn and hrp and hum then
            hrp.CFrame = hrp.CFrame * CFrame.new(0, 3.2, 0)
            hrp.AssemblyLinearVelocity = Vector3.zero
            hum.PlatformStand = false
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
        if not state.invisFlow then restoreCharCollisions(char) end
        if DIST_API and DIST_API.onInvisDiveStopped then pcall(DIST_API.onInvisDiveStopped) end
        return
    end
    state.invisDive = true
    if savedNoClipChar ~= char then savedCollideStates = {}; savedNoClipChar = char end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            if savedCollideStates[part] == nil then savedCollideStates[part] = part.CanCollide end
            part.CanCollide = false
        end
    end
    diveNoclipConn = RunService.Stepped:Connect(function()
        if not state.invisDive or not LocalPlayer.Character then return end
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
        end
    end)
    hrp.CFrame = hrp.CFrame * CFrame.new(0, -2.6, 0)
    local rj = getDiveRootJoint(char)
    if rj then
        if not diveSavedC0 then diveSavedC0 = rj.C0 end
        rj.C0 = diveSavedC0 * CFrame.Angles(math.rad(-22), 0, 0)
    end
    hum.PlatformStand = true
    diveBV = Instance.new("BodyVelocity")
    diveBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    diveBV.Velocity = Vector3.zero
    diveBV.P = 1250
    diveBV.Parent = hrp
    diveBG = Instance.new("BodyGyro")
    diveBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    diveBG.P = 3000
    diveBG.D = 500
    diveBG.CFrame = hrp.CFrame
    diveBG.Parent = hrp
    diveFlyConn = RunService.Heartbeat:Connect(function()
        local c = LocalPlayer.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if not state.invisDive or not c or not r or not h or h.Health <= 0 then return end
        local cam = workspace.CurrentCamera
        if cam and diveBG then
            local fl = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            if fl.Magnitude > 0.01 then diveBG.CFrame = CFrame.lookAt(r.Position, r.Position + fl) end
        end
        local vert = 0
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vert = vert + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vert = vert - 1 end
        local dir = Vector3.new(h.MoveDirection.X, vert, h.MoveDirection.Z)
        if dir.Magnitude > 1 then dir = dir.Unit end
        if diveBV then diveBV.Velocity = dir * 16 end
    end)
end
table.insert(extraConns, LocalPlayer.CharacterAdded:Connect(function()
    if state.invisDive then setInvisDive(false) end
end))

-- Invis Flow
local FLOW_ANIM_ID, FLOW_CLONE_ANIM_ID, FLOW_SINK = "rbxassetid://126526181422628", "rbxassetid://75586690784894", 2.2
local flowAnimTrack, flowCloneTrack, flowCloneModel, flowNoclipConn, flowLockConn = nil, nil, nil, nil, nil
local flowSavedHip, flowSavedMove, flowLockedCF, flowToken = nil, nil, nil, 0
local function unbindFlowCam()
    pcall(function() RunService:UnbindFromRenderStep("EvAKnockClonePre") end)
    pcall(function() RunService:UnbindFromRenderStep("EvAKnockClonePost") end)
end
local function clearFlowClone()
    if flowCloneTrack then pcall(function() flowCloneTrack:Stop(); flowCloneTrack:Destroy() end) flowCloneTrack = nil end
    if flowCloneModel then pcall(function() flowCloneModel:Destroy() end) flowCloneModel = nil end
end
local function setFlowMoveLock(char, enabled, targetCF)
    if flowLockConn then pcall(function() flowLockConn:Disconnect() end) flowLockConn = nil end
    pcall(function() ContextActionService:UnbindAction("EvABlockMove") end)
    if not char or not char.Parent then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if enabled then
        ContextActionService:BindActionAtPriority("EvABlockMove", function() return Enum.ContextActionResult.Sink end, false, 3000,
            Enum.PlayerActions.CharacterForward, Enum.PlayerActions.CharacterBackward, Enum.PlayerActions.CharacterLeft,
            Enum.PlayerActions.CharacterRight, Enum.PlayerActions.CharacterJump, Enum.KeyCode.Thumbstick1)
        if hum and not flowSavedMove then
            flowSavedMove = { WalkSpeed = hum.WalkSpeed, JumpPower = hum.JumpPower, JumpHeight = hum.JumpHeight, AutoRotate = hum.AutoRotate }
        end
        if hum then hum.WalkSpeed = 0; hum.JumpPower = 0; hum.JumpHeight = 0; hum.AutoRotate = false end
        if root then
            flowLockedCF = targetCF or root.CFrame
            root.CFrame = flowLockedCF
            root.Anchored = true
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        flowLockConn = RunService.Heartbeat:Connect(function()
            if not state.invisFlow or not char.Parent then return end
            if hum and hum.Parent then hum.WalkSpeed = 0; hum.JumpPower = 0; hum.JumpHeight = 0; hum.AutoRotate = false end
            if root and root.Parent and flowLockedCF then
                root.Anchored = true; root.CFrame = flowLockedCF; root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
            end
        end)
    else
        if root then root.Anchored = false; root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero end
        if hum and flowSavedMove then
            hum.WalkSpeed = flowSavedMove.WalkSpeed; hum.JumpPower = flowSavedMove.JumpPower
            hum.JumpHeight = flowSavedMove.JumpHeight; hum.AutoRotate = flowSavedMove.AutoRotate
        end
        flowSavedMove = nil
    end
end
local function setInvisFlow(enabled)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if flowNoclipConn then pcall(function() flowNoclipConn:Disconnect() end) flowNoclipConn = nil end
    if not enabled then
        if not state.invisFlow then return end
        flowToken = flowToken + 1
        state.invisFlow = false
        if flowAnimTrack then pcall(function() flowAnimTrack:Stop(0.15) end) end
        unbindFlowCam()
        clearFlowClone()
        if workspace.CurrentCamera and hum then
            workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
            workspace.CurrentCamera.CameraSubject = hum
        end
        local baseCF = flowLockedCF
        setFlowMoveLock(char, false)
        flowLockedCF = nil
        if hum and flowSavedHip ~= nil then hum.HipHeight = flowSavedHip; flowSavedHip = nil end
        if root then
            root.CFrame = (baseCF or root.CFrame) * CFrame.new(0, FLOW_SINK + 0.3, 0)
            root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
        end
        if not state.invisDive and char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and (p.Name == "HumanoidRootPart" or p.Name == "Torso" or p.Name == "UpperTorso" or p.Name == "LowerTorso" or p.Name == "Head") then
                    p.CanCollide = true
                end
            end
        end
        if DIST_API and DIST_API.onInvisFlowStopped then pcall(DIST_API.onInvisFlowStopped) end
        return
    end
    if state.invisFlow or not char or not hum or not root then
        state.invisFlow = false
        if DIST_API and DIST_API.onInvisFlowStopped then pcall(DIST_API.onInvisFlowStopped) end
        return
    end
    local animator = hum:FindFirstChildOfClass("Animator")
    if animator and not flowAnimTrack then
        local a = Instance.new("Animation"); a.AnimationId = FLOW_ANIM_ID
        flowAnimTrack = animator:LoadAnimation(a); flowAnimTrack.Priority = Enum.AnimationPriority.Action4; flowAnimTrack.Looped = true
    end
    if not flowAnimTrack then state.invisFlow = false; return end
    state.invisFlow = true
    flowToken = flowToken + 1
    local myTok = flowToken
    clearFlowClone()
    local prevArch = char.Archivable
    char.Archivable = true
    local clone = char:Clone()
    char.Archivable = prevArch
    if clone then
        clone.Name = LocalPlayer.Name .. "_EvAClone"
        local cRoot = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart or clone:FindFirstChild("Torso") or clone:FindFirstChild("UpperTorso")
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("Highlight") then
                d:Destroy()
            elseif d:IsA("BasePart") then
                d.Anchored = (d == cRoot); d.CanCollide = false; d.CanTouch = false; d.CanQuery = false
                if d ~= cRoot then d.Massless = true end
                d.Transparency = (d.Name == "HumanoidRootPart" or d.Transparency >= 1) and 1 or math.max(d.Transparency, 0.65)
            elseif d:IsA("Decal") or d:IsA("Texture") then
                d.Transparency = math.max(d.Transparency, 0.65)
            end
        end
        local cHum = clone:FindFirstChildOfClass("Humanoid")
        if cHum then
            cHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            cHum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
            cHum.PlatformStand = true
        end
        clone.Parent = workspace
        flowCloneModel = clone
        if cHum then
            for _, ch in ipairs(cHum:GetChildren()) do if ch:IsA("Animator") then ch:Destroy() end end
            local ca = Instance.new("Animator", cHum)
            local canim = Instance.new("Animation"); canim.AnimationId = FLOW_CLONE_ANIM_ID
            flowCloneTrack = ca:LoadAnimation(canim); flowCloneTrack.Priority = Enum.AnimationPriority.Action4; flowCloneTrack.Looped = true
            flowCloneTrack:Play(0.15)
        end
        local clonePart = clone:FindFirstChild("Head") or clone:FindFirstChild("HumanoidRootPart")
        if clonePart then
            unbindFlowCam()
            if workspace.CurrentCamera then workspace.CurrentCamera.CameraType = Enum.CameraType.Custom; workspace.CurrentCamera.CameraSubject = clonePart end
            RunService:BindToRenderStep("EvAKnockClonePre", Enum.RenderPriority.Camera.Value - 1, function()
                if not state.invisFlow or not clonePart or not clonePart.Parent then return end
                local cam = workspace.CurrentCamera
                if cam and cam.CameraSubject ~= clonePart then cam.CameraType = Enum.CameraType.Custom; cam.CameraSubject = clonePart end
            end)
            RunService:BindToRenderStep("EvAKnockClonePost", Enum.RenderPriority.Camera.Value + 50, function()
                if not state.invisFlow or not clonePart or not clonePart.Parent then return end
                local cam = workspace.CurrentCamera
                if cam and root and root.Parent then
                    local realHead = char:FindFirstChild("Head")
                    local realFocus = (realHead and realHead.Parent and realHead.Position) or (root.Position + Vector3.new(0, 1.5, 0))
                    if (cam.Focus.Position - realFocus).Magnitude < (cam.Focus.Position - clonePart.Position).Magnitude then
                        local off = clonePart.Position - realFocus
                        cam.CFrame = cam.CFrame + off; cam.Focus = CFrame.new(cam.Focus.Position + off)
                    end
                end
            end)
        end
    end
    flowSavedHip = hum.HipHeight
    hum.HipHeight = flowSavedHip - FLOW_SINK
    root.CFrame = root.CFrame * CFrame.new(0, -FLOW_SINK, 0)
    flowNoclipConn = RunService.Stepped:Connect(function()
        if not state.invisFlow or not char.Parent then return end
        for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end end
    end)
    task.spawn(function()
        task.wait(0.1)
        if state.invisFlow and flowToken == myTok and flowAnimTrack and char.Parent and root.Parent then
            flowAnimTrack:Play(0.15)
            setFlowMoveLock(char, true, root.CFrame)
        end
    end)
end
table.insert(extraConns, LocalPlayer.CharacterAdded:Connect(function()
    flowAnimTrack = nil
    if state.invisFlow then setInvisFlow(false) end
end))

-- Silent Anim Trigger
local isSilentAnimRunning = false
local function triggerSilentAnim()
    if isSilentAnimRunning or state.destroyed then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
    isSilentAnimRunning = true
    local kName = getKillerName(LocalPlayer, char) or "jeff"
    local lower = string.lower(tostring(kName))
    local animId = LUNGE_ANIM_IDS.JEFF
    if string.find(lower, "slasher") then animId = LUNGE_ANIM_IDS.SLASHER
    elseif string.find(lower, "abys") then animId = LUNGE_ANIM_IDS.ABYS
    elseif string.find(lower, "myers") then animId = LUNGE_ANIM_IDS.MYERS
    elseif string.find(lower, "veil") then animId = LUNGE_ANIM_IDS.VEIL
    elseif string.find(lower, "butcher") or string.find(lower, "bucther") then animId = LUNGE_ANIM_IDS.BUTCHER
    elseif string.find(lower, "masked") then animId = LUNGE_ANIM_IDS.MASKED
    elseif string.find(lower, "cure") then animId = LUNGE_ANIM_IDS.CURE
    elseif string.find(lower, "hidden") then animId = LUNGE_ANIM_IDS.HIDDEN end
    local anim = Instance.new("Animation")
    anim.AnimationId = animId
    local okLoad, track = pcall(function() return animator:LoadAnimation(anim) end)
    if okLoad and track then
        track:Play(0, 0.001, 1)
        RunService.Heartbeat:Wait()
        pcall(function() track:Stop(0); track:Destroy() end)
    end
    anim:Destroy()
    task.delay(0.2, function() isSilentAnimRunning = false end)
end

local function unload()
    state.destroyed = true
    pcall(setInvisDive, false)
    pcall(setInvisFlow, false)
    pcall(function() setContinuousRepair(false, LocalPlayer.Character) end)
    for hum, speed in pairs(savedSprintSpeed) do pcall(function() hum.WalkSpeed = speed end) end
    table.clear(savedSprintSpeed)
    pcall(setNoWindowBlocked, false)
    pcall(restoreLighting, true)
    pcall(function() if workspace.CurrentCamera and defaultFov then workspace.CurrentCamera.FieldOfView = defaultFov end end)
    pcall(function() connLoop:Disconnect() end)
    pcall(function() connSkill:Disconnect() end)
    pcall(function() connLeave:Disconnect() end)
    skillRemoteGeneration += 1
    remoteActiveUntil = 0
    for _, c in ipairs(skillRemoteConns) do pcall(function() c:Disconnect() end) end
    table.clear(skillRemoteConns)
    for _, c in ipairs(extraConns) do pcall(function() c:Disconnect() end) end
    table.clear(extraConns)
    pcall(function() parryRingFolder:Destroy() end)
    pcall(function() coneFolder:Destroy() end)
    for plr, _ in pairs(plrHls) do clearPlayerVisuals(plr) end
    for gen, _ in pairs(genHls) do clearGenVisuals(gen) end
    for win, _ in pairs(winHls) do clearWindowVisuals(win) end
    for pal, _ in pairs(palHls) do clearPalletVisuals(pal) end
    for ex, _ in pairs(exitHls) do clearExitVisuals(ex) end
    for hk, _ in pairs(hookHls) do clearHookVisuals(hk) end
    for z, _ in pairs(zombieHls) do clearZombieVisuals(z) end
    for tr, _ in pairs(trapHls) do clearTrapVisuals(tr) end
    for obj, h in pairs(extraVisualHls) do pcall(function() h:Destroy() end) end
    for _, b in pairs(itemBillboards) do pcall(function() b:Destroy() end) end
    for part, transparency in pairs(savedXrayTransparency) do if part and part.Parent then part.LocalTransparencyModifier = transparency end end
    for obj, enabled in pairs(savedEffectEnabled) do if obj and obj.Parent then obj.Enabled = enabled end end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain and savedTerrainDecoration ~= nil then terrain.Decoration = savedTerrainDecoration end
    pcall(restoreCombatHooks)
    pcall(function() combatFxFolder:Destroy() end)
    pcall(function() gui:Destroy() end)
end
if getgenv then
    getgenv()._EvADistUnload = unload
end
DIST_API = {
    state = state,
    restoreLighting = restoreLighting,
    setNoWindowBlocked = setNoWindowBlocked,
    setInvisDive = setInvisDive,
    setInvisFlow = setInvisFlow,
    triggerSilentAnim = triggerSilentAnim,
}
DIST_UNLOAD = unload
end


local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")

local EvA = loadstring(game:HttpGet("https://raw.githubusercontent.com/h1rasse/EvA-RScripts/main/EvA.lua"))()
local Window = EvA:CreateWindow({
    Title = "EvA",
    Subtitle = "Violance District",
    Icon = "eva-logo",
    Folder = "Violance_District_EvA",
    GuiName = "ViolanceDistrictEvA",
    ToggleKey = Enum.KeyCode.RightShift,
    Theme = "Midnight",
    Search = true,
    Settings = true,
})

local EvAHub = { Language = "EN" }
function EvAHub:Notify(title, msg, duration)
    Window:Notify({ Title = tostring(title), Content = tostring(msg or ""), Duration = duration or 3 })
end

local function makeFlag(prefix, label)
    return prefix .. string.gsub(string.gsub(tostring(label), "[^%w]", "_"), "_+", "_")
end

local function makeTab(title, icon)
    local tab = Window:Tab({ Title = title, Icon = icon or "sparkles" })
    local current = tab:Module({ Title = title, Toggle = false, Opened = true })
    local obj = { Tab = tab, Module = current }
    function obj:AddSection(name)
        self.Module:Label({ Text = string.upper(name), Color = "TextMuted" })
    end
    function obj:AddToggle(label, default, callback)
        return self.Module:Toggle({ Title = label, Default = default == true, Flag = makeFlag("EvA_", label), Callback = callback })
    end
    function obj:AddCheckbox(label, default, callback)
        return self.Module:Toggle({ Title = label, Default = default == true, Style = "Checkbox", Flag = makeFlag("EvA_Check_", label), Callback = callback })
    end
    function obj:AddButton(label, callback)
        return self.Module:Button({ Title = label, Callback = callback })
    end
    function obj:AddSlider(label, minVal, maxVal, defaultVal, callback)
        return self.Module:Slider({ Title = label, Min = minVal, Max = maxVal, Default = defaultVal, Flag = makeFlag("EvA_Slider_", label), Callback = callback })
    end
    function obj:AddDropdown(label, options, defaultOpt, callback)
        return self.Module:Dropdown({ Title = label, Values = options, Default = defaultOpt, Flag = makeFlag("EvA_Dropdown_", label), Callback = callback })
    end
    function obj:AddKeybind(label, defaultKey, callback)
        return self.Module:Keybind({ Title = label, Default = defaultKey, Mode = "Always", ChangedCallback = callback })
    end
    function obj:AddColorPicker(label, defaultColor, callback)
        return self.Module:ColorPicker({ Title = label, Default = defaultColor, Flag = makeFlag("EvA_Color_", label), Callback = callback })
    end
    function obj:AddColorSwatches(label, presets, callback)
        local names, colors = {}, {}
        for _, item in ipairs(presets or {}) do table.insert(names, item.name); colors[item.name] = item.color end
        return self.Module:Dropdown({ Title = label, Values = names, Default = names[1], Flag = makeFlag("EvA_Palette_", label), Callback = function(name) if colors[name] then callback(colors[name], name) end end })
    end
    function obj:AddToggleWithColor(label, defaultState, defaultColor, onToggle, onColor)
        return self.Module:Toggle({ Title = label, Default = defaultState == true, Flag = makeFlag("EvA_ColorToggle_", label), Color = { Default = defaultColor, Callback = onColor }, Callback = onToggle })
    end
    function obj:AddToggleWithKeybind(label, defaultState, defaultKey, onToggle, onKeyChange)
        local toggle = self.Module:Toggle({ Title = label, Default = defaultState == true, Flag = makeFlag("EvA_KeyToggle_", label), Callback = onToggle })
        self.Module:Keybind({ Title = label .. " key", Default = defaultKey, Mode = "Toggle", ChangedCallback = onKeyChange, Callback = function() if toggle and toggle.Set then toggle:Set(not toggle.Value) end end })
        return toggle
    end
    function obj:AddDropdownWithAction(label, options, defaultOpt, actionLabel, callback)
        local selected = defaultOpt
        self.Module:Dropdown({ Title = label, Values = options, Default = defaultOpt, Callback = function(v) selected = v end })
        self.Module:Button({ Title = actionLabel, Callback = function() callback(selected) end })
    end
    function obj:AddInputWithAction(placeholder, actionLabel, callback)
        local value = ""
        self.Module:Input({ Title = placeholder, Placeholder = placeholder, Callback = function(v) value = v end })
        self.Module:Button({ Title = actionLabel, Callback = function() callback(value) end })
    end
    function obj:AddMultiDropdown(label, options, defaultSelected, callback)
        return self.Module:Dropdown({ Title = label, Values = options, Default = defaultSelected and defaultSelected[1] or options[1], Callback = function(v) callback({v}) end })
    end
    return obj
end

local HttpService = game:GetService("HttpService")
local StatsService = game:GetService("Stats")
local SAVE_FILE = "violance_district_eva.json"
local SavedState = {}
pcall(function()
    local rf = readfile or (syn and syn.readfile)
    local isf = isfile or (syn and syn.isfile)
    if rf and (not isf or isf(SAVE_FILE)) then
        local raw = rf(SAVE_FILE)
        if raw and #raw > 1 then
            local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok and type(decoded) == "table" then SavedState = decoded end
        end
    end
end)
local function SaveConfig()
    pcall(function()
        local wf = writefile or (syn and syn.writefile)
        if wf then wf(SAVE_FILE, HttpService:JSONEncode(SavedState)) end
    end)
end
local function SaveVal(key, value)
    SavedState[key] = value
    SaveConfig()
end
local function LoadVal(key, fallback)
    if SavedState[key] ~= nil then return SavedState[key] end
    return fallback
end
local function Track(conn)
    if conn then table.insert(extraConns, conn) end
    return conn
end

local function SyncSavedToggle(label, field, defaultVal)
    local v = LoadVal("toggle:" .. label, defaultVal) == true
    DIST_API.state[field] = v
    return v
end
local function SyncSavedCheck(label, field, defaultVal)
    local v = LoadVal("checkbox:" .. label, defaultVal) == true
    DIST_API.state[field] = v
    return v
end
local function SyncSavedColor(label, field, defaultCol)
    local sc = LoadVal("color:" .. label, nil)
    if type(sc) == "table" and sc.r and sc.g and sc.b then
        local c = Color3.new(sc.r, sc.g, sc.b)
        DIST_API.state[field] = c
        return c
    end
    return defaultCol
end
local function SyncSavedSlider(label, field, defaultVal)
    local v = tonumber(LoadVal("slider:" .. label, defaultVal)) or defaultVal
    DIST_API.state[field] = v
    return v
end

DIST_API.state.espEnabled = true
local VisualsTab = makeTab("Visuals", "eye")
VisualsTab:AddSection("Player ESP")
VisualsTab:AddToggleWithColor("Killer Aura", SyncSavedToggle("Killer Aura", "showKiller", false), SyncSavedColor("Killer Aura", "killerColor", DIST_API.state.killerColor), function(v) DIST_API.state.showKiller = v end, function(c) DIST_API.state.killerColor = c end)
VisualsTab:AddToggleWithColor("Survivor Aura", SyncSavedToggle("Survivor Aura", "showSurvivors", false), SyncSavedColor("Survivor Aura", "survivorColor", DIST_API.state.survivorColor), function(v) DIST_API.state.showSurvivors = v end, function(c) DIST_API.state.survivorColor = c end)
VisualsTab:AddCheckbox("Player Names", SyncSavedCheck("Player Names", "showNames", false), function(v) DIST_API.state.showNames = v end)
VisualsTab:AddSection("World ESP")
VisualsTab:AddToggleWithColor("Generator Aura", SyncSavedToggle("Generator Aura", "showGens", false), SyncSavedColor("Generator Aura", "genColor", DIST_API.state.genColor), function(v) DIST_API.state.showGens = v end, function(c) DIST_API.state.genColor = c end)
VisualsTab:AddCheckbox("Generator Progress", SyncSavedCheck("Generator Progress", "showGenProg", false), function(v) DIST_API.state.showGenProg = v end)
VisualsTab:AddToggleWithColor("Window Aura", SyncSavedToggle("Window Aura", "showWindows", false), SyncSavedColor("Window Aura", "windowColor", DIST_API.state.windowColor), function(v) DIST_API.state.showWindows = v end, function(c) DIST_API.state.windowColor = c end)
VisualsTab:AddToggleWithColor("Pallet Aura", SyncSavedToggle("Pallet Aura", "showPallets", false), SyncSavedColor("Pallet Aura", "palletColor", DIST_API.state.palletColor), function(v) DIST_API.state.showPallets = v end, function(c) DIST_API.state.palletColor = c end)
VisualsTab:AddToggleWithColor("Exit Aura", SyncSavedToggle("Exit Aura", "showExits", false), SyncSavedColor("Exit Aura", "exitColor", DIST_API.state.exitColor), function(v) DIST_API.state.showExits = v end, function(c) DIST_API.state.exitColor = c end)
VisualsTab:AddToggleWithColor("Hook Aura", SyncSavedToggle("Hook Aura", "showHooks", false), SyncSavedColor("Hook Aura", "hookColor", DIST_API.state.hookColor), function(v) DIST_API.state.showHooks = v end, function(c) DIST_API.state.hookColor = c end)
VisualsTab:AddToggleWithColor("Trap Aura", SyncSavedToggle("Trap Aura", "showTraps", false), SyncSavedColor("Trap Aura", "trapColor", DIST_API.state.trapColor), function(v) DIST_API.state.showTraps = v end, function(c) DIST_API.state.trapColor = c end)
VisualsTab:AddToggle("Survivor Item ESP", SyncSavedToggle("Survivor Item ESP", "showItems", false), function(v) DIST_API.state.showItems = v end)
VisualsTab:AddToggle("Hook/Hatch ESP", SyncSavedToggle("Hook/Hatch ESP", "showHatches", false), function(v) DIST_API.state.showHatches = v end)
VisualsTab:AddToggle("Halloween/Pumpkin ESP", SyncSavedToggle("Halloween/Pumpkin ESP", "showPumpkins", false), function(v) DIST_API.state.showPumpkins = v end)
VisualsTab:AddToggle("Wall Xray", SyncSavedToggle("Wall Xray", "wallXray", false), function(v) DIST_API.state.wallXray = v end)
VisualsTab:AddToggle("No Blur", SyncSavedToggle("No Blur", "noBlur", false), function(v) DIST_API.state.noBlur = v end)
VisualsTab:AddToggle("No Screen FX", SyncSavedToggle("No Screen FX", "noScreenFx", false), function(v) DIST_API.state.noScreenFx = v end)
VisualsTab:AddToggle("Remove Grass", SyncSavedToggle("Remove Grass", "removeGrass", false), function(v) DIST_API.state.removeGrass = v end)
VisualsTab:AddSection("Map")
VisualsTab:AddToggle("Fullbright", SyncSavedToggle("Fullbright", "fullbright", false), function(v) DIST_API.state.fullbright = v; if not v and not DIST_API.state.noFog and DIST_API.restoreLighting then pcall(DIST_API.restoreLighting) end end)
VisualsTab:AddToggle("No Fog", SyncSavedToggle("No Fog", "noFog", false), function(v) DIST_API.state.noFog = v; if not v and not DIST_API.state.fullbright and DIST_API.restoreLighting then pcall(DIST_API.restoreLighting) end end)
local initFov = SyncSavedSlider("Camera FOV", "fovValue", DIST_API.state.fovValue or 70)
VisualsTab:AddSlider("Camera FOV", 70, 120, initFov, function(v) DIST_API.state.fovChanged = true; DIST_API.state.fovValue = v; if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = v end end)

local HelpersTab = makeTab("Helpers", "user")
HelpersTab:AddSection("Player Helpers")
HelpersTab:AddToggle("Auto Skill Check", SyncSavedToggle("Auto Skill Check", "autoSkillCheck", false), function(v) DIST_API.state.autoSkillCheck = v end)
local savedSkillMode = tostring(LoadVal("dropdown:Auto Skill Check Mode", "Great"))
if savedSkillMode ~= "Great" and savedSkillMode ~= "Good" and savedSkillMode ~= "Legit" then savedSkillMode = "Great" end
DIST_API.state.autoSkillCheckMode = savedSkillMode
HelpersTab:AddDropdown("Auto Skill Check Mode", {"Great", "Good", "Legit"}, savedSkillMode, function(v)
    local mode = (v == "Good" or v == "Legit") and v or "Great"
    DIST_API.state.autoSkillCheckMode = mode
    SaveVal("dropdown:Auto Skill Check Mode", mode)
end)
HelpersTab:AddToggle("Auto Trap Skill Check", SyncSavedToggle("Auto Trap Skill Check", "autoTrapSkillCheck", false), function(v) DIST_API.state.autoTrapSkillCheck = v end)
HelpersTab:AddToggle("Auto Bear Trap Escape", SyncSavedToggle("Auto Bear Trap Escape", "autoBearTrapEscape", false), function(v) DIST_API.state.autoBearTrapEscape = v end)
HelpersTab:AddToggle("Auto Continuous Repair", SyncSavedToggle("Auto Continuous Repair", "autoContinuousRepair", false), function(v) DIST_API.state.autoContinuousRepair = v end)
HelpersTab:AddToggle("Auto Sprint", SyncSavedToggle("Auto Sprint", "autoSprint", false), function(v) DIST_API.state.autoSprint = v end)
HelpersTab:AddToggle("Fast Vault", SyncSavedToggle("Fast Vault", "fastVault", false), function(v) DIST_API.state.fastVault = v end)
HelpersTab:AddSlider("Fast Vault Speed", 100, 215, SyncSavedSlider("Fast Vault Speed", "fastVaultSpeed", DIST_API.state.fastVaultSpeed), function(v) DIST_API.state.fastVaultSpeed = v end)
HelpersTab:AddToggle("Fast Pallet Drop", SyncSavedToggle("Fast Pallet Drop", "fastPalletDrop", false), function(v) DIST_API.state.fastPalletDrop = v end)
HelpersTab:AddSlider("Fast Pallet Drop Speed", 100, 250, SyncSavedSlider("Fast Pallet Drop Speed", "fastPalletDropSpeed", DIST_API.state.fastPalletDropSpeed), function(v) DIST_API.state.fastPalletDropSpeed = v end)
HelpersTab:AddToggle("Fast Pallet Slide", SyncSavedToggle("Fast Pallet Slide", "fastPalletSlide", false), function(v) DIST_API.state.fastPalletSlide = v end)
HelpersTab:AddSlider("Fast Pallet Slide Speed", 100, 215, SyncSavedSlider("Fast Pallet Slide Speed", "fastPalletSlideSpeed", DIST_API.state.fastPalletSlideSpeed), function(v) DIST_API.state.fastPalletSlideSpeed = v end)
HelpersTab:AddToggle("Fast Unhook", SyncSavedToggle("Fast Unhook", "fastUnhook", false), function(v) DIST_API.state.fastUnhook = v end)
HelpersTab:AddToggle("Insta Vault", SyncSavedToggle("Insta Vault", "instaVault", false), function(v) DIST_API.state.instaVault = v end)
HelpersTab:AddToggle("Anti Knock", SyncSavedToggle("Anti Knock", "antiKnock", false), function(v) DIST_API.state.antiKnock = v end)
HelpersTab:AddToggleWithKeybind("Auto Moonwalk", SyncSavedToggle("Auto Moonwalk", "autoMoonwalk", false), Enum.KeyCode.M, function(v) DIST_API.state.autoMoonwalk = v end)
HelpersTab:AddToggle("No Pickup Slow (Killer)", SyncSavedToggle("No Pickup Slow (Killer)", "noPickupSlow", false), function(v) DIST_API.state.noPickupSlow = v end)
HelpersTab:AddSection("Movement & Survival")
HelpersTab:AddToggle("No Window Blocked", SyncSavedToggle("No Window Blocked", "noWindowBlocked", false), function(v) if DIST_API.setNoWindowBlocked then DIST_API.setNoWindowBlocked(v) else DIST_API.state.noWindowBlocked = v end end)
if DIST_API.state.noWindowBlocked and DIST_API.setNoWindowBlocked then DIST_API.setNoWindowBlocked(true) end
HelpersTab:AddToggle("Fast Gesture", SyncSavedToggle("Fast Gesture", "fastGesture", false), function(v) DIST_API.state.fastGesture = v end)
HelpersTab:AddToggleWithKeybind("Invis Dive", false, Enum.KeyCode.B, function(v) if DIST_API.setInvisDive then DIST_API.setInvisDive(v) end end)
HelpersTab:AddToggleWithKeybind("Invis Flow", false, Enum.KeyCode.T, function(v) if DIST_API.setInvisFlow then DIST_API.setInvisFlow(v) end end)
HelpersTab:AddButton("Silent Anim Trigger", function() if DIST_API.triggerSilentAnim then DIST_API.triggerSilentAnim() end end)

local CombatTab = makeTab("Combat", "crosshair")
CombatTab:AddSection("Aim Lock")
CombatTab:AddToggle("Aim Head (Killer)", SyncSavedToggle("Aim Head (Killer)", "aimHead", false), function(v) DIST_API.state.aimHead = v end)
CombatTab:AddToggle("Aim Killer", SyncSavedToggle("Aim Killer", "aimKiller", false), function(v) DIST_API.state.aimKiller = v end)
CombatTab:AddToggle("Aim Survivor", SyncSavedToggle("Aim Survivor", "aimSurvivor", false), function(v) DIST_API.state.aimSurvivor = v end)
CombatTab:AddToggle("Pistol Aimbot", SyncSavedToggle("Pistol Aimbot", "pistolAimbot", false), function(v) DIST_API.state.pistolAimbot = v end)
CombatTab:AddToggle("Gun Tracer", SyncSavedToggle("Gun Tracer", "gunTracer", false), function(v) DIST_API.state.gunTracer = v end)
CombatTab:AddToggle("Gun Hitmarker", SyncSavedToggle("Gun Hitmarker", "gunHitmarker", false), function(v) DIST_API.state.gunHitmarker = v end)
CombatTab:AddToggle("Gun No Recoil", SyncSavedToggle("Gun No Recoil", "gunNoRecoil", false), function(v) DIST_API.state.gunNoRecoil = v; if v then pcall(ensureNoRecoilHook) end end)
CombatTab:AddToggle("Attack Target Lock", SyncSavedToggle("Attack Target Lock", "attackTargetLock", false), function(v) DIST_API.state.attackTargetLock = v end)
CombatTab:AddToggle("Crosshair", SyncSavedToggle("Crosshair", "crosshair", false), function(v) DIST_API.state.crosshair = v end)
CombatTab:AddToggle("Draw FOV", SyncSavedToggle("Draw FOV", "drawFov", false), function(v) DIST_API.state.drawFov = v end)
CombatTab:AddSlider("FOV Radius", 40, 500, SyncSavedSlider("FOV Radius", "fovRadius", DIST_API.state.fovRadius), function(v) DIST_API.state.fovRadius = v end)
CombatTab:AddSection("Twist of Fate V4")
CombatTab:AddToggle("ToF Silent Aim", SyncSavedToggle("ToF Silent Aim", "tofSilentAim", false), function(v) DIST_API.state.tofSilentAim = v; if v then pcall(ensureTofSilentAimHook) end end)
CombatTab:AddSlider("ToF Prediction", 0, 50, SyncSavedSlider("ToF Prediction", "tofPrediction", DIST_API.state.tofPrediction), function(v) DIST_API.state.tofPrediction = v end)
CombatTab:AddSection("Auto Parry")
CombatTab:AddToggle("Auto Parry", SyncSavedToggle("Auto Parry", "autoParry", false), function(v) DIST_API.state.autoParry = v end)
CombatTab:AddSlider("Parry Distance", 5, 20, SyncSavedSlider("Parry Distance", "parryDist", DIST_API.state.parryDist), function(v) DIST_API.state.parryDist = v end)
CombatTab:AddToggle("Parry Circle", SyncSavedToggle("Parry Circle", "parryCircle", false), function(v) DIST_API.state.parryCircle = v end)
CombatTab:AddToggle("Parry Face Check", SyncSavedToggle("Parry Face Check", "parryFaceCheck", false), function(v) DIST_API.state.parryFaceCheck = v end)
CombatTab:AddSlider("Parry Face Angle", 30, 180, SyncSavedSlider("Parry Face Angle", "parryFaceAngle", DIST_API.state.parryFaceAngle), function(v) DIST_API.state.parryFaceAngle = v end)
CombatTab:AddToggle("Show Face Cone", SyncSavedToggle("Show Face Cone", "showFaceCone", false), function(v) DIST_API.state.showFaceCone = v end)

local SettingsTab = makeTab("EvA Settings", "settings")
SettingsTab:AddSection("Interface")
SettingsTab:AddColorSwatches("Interface Color", { {name="Emerald", color=Color3.fromRGB(52,211,153)}, {name="White", color=Color3.fromRGB(255,255,255)}, {name="Purple", color=Color3.fromRGB(168,85,247)}, {name="Cyan", color=Color3.fromRGB(56,189,248)}, {name="Rose", color=Color3.fromRGB(244,63,94)}, {name="Amber", color=Color3.fromRGB(251,191,36)} }, function(col, name) EvA:SetAccent(col); EvAHub:Notify("Theme", "Accent color set to " .. tostring(name), 2.2) end)
local HubI18nEnToPt = {
    ["Main"] = "Principal",
    ["Combat"] = "Combate",
    ["Visuals"] = "Visuais",
    ["Player"] = "Jogador",
    ["Settings"] = "Configurações",
    ["AUTOMATION"] = "AUTOMAÇÃO",
    ["TARGETING"] = "MIRA",
    ["ESP"] = "ESP",
    ["MOVEMENT"] = "MOVIMENTO",
    ["GLOBAL CONFIG"] = "CONFIGURAÇÃO GLOBAL",
    ["Auto Farm"] = "Auto Farm",
    ["Farm Mode"] = "Modo de Farm",
    ["Nearest"] = "Mais Próximo",
    ["Highest Level"] = "Maior Nível",
    ["Boss Only"] = "Apenas Boss",
    ["Teleport to Safe Zone"] = "Teleportar para Zona Segura",
    ["Silent Aim"] = "Mira Silenciosa",
    ["Silent Aim Keybind"] = "Tecla da Mira Silenciosa",
    ["Hitboxes"] = "Partes do Corpo",
    ["Head"] = "Cabeça",
    ["Torso"] = "Tronco",
    ["Left Arm"] = "Braço Esquerdo",
    ["Right Arm"] = "Braço Direito",
    ["FOV Radius"] = "Raio do FOV",
    ["Player ESP"] = "ESP de Jogadores",
    ["PLAYER ESP"] = "ESP DE JOGADORES",
    ["World ESP"] = "ESP do Mapa",
    ["WORLD ESP"] = "ESP DO MAPA",
    ["Helpers"] = "Auxílios",
    ["PLAYER HELPERS"] = "AUXÍLIOS DO JOGADOR",
    ["Map"] = "Mapa",
    ["MAP"] = "MAPA",
    ["ESP Master"] = "Ativar ESP Geral",
    ["Killer Aura"] = "Aura do Killer",
    ["Survivor Aura"] = "Aura dos Sobreviventes",
    ["Player Names"] = "Nomes dos Jogadores",
    ["Generator Aura"] = "Aura dos Geradores",
    ["Generator Progress"] = "Progresso do Gerador",
    ["Window Aura"] = "Aura das Janelas",
    ["Pallet Aura"] = "Aura dos Pallets",
    ["Exit Aura"] = "Aura das Saídas",
    ["Hook Aura"] = "Aura dos Ganchos",
    ["Trap Aura"] = "Aura das Armadilhas",
    ["Survivor Item ESP"] = "ESP dos Itens",
    ["Hook/Hatch ESP"] = "ESP de Ganchos e Hatches",
    ["Halloween/Pumpkin ESP"] = "ESP de Abóboras",
    ["Wall Xray"] = "Xray de Paredes",
    ["No Blur"] = "Remover Blur",
    ["No Screen FX"] = "Remover Efeitos da Tela",
    ["Remove Grass"] = "Remover Grama",
    ["Auto Skill Check"] = "Auto Skill Check",
    ["Auto Skill Check Mode"] = "Modo do Auto Skill Check",
    ["Auto Trap Skill Check"] = "Auto Skill Check da Trap",
    ["Auto Bear Trap Escape"] = "Escapar da Bear Trap",
    ["Auto Continuous Repair"] = "Reparo Contínuo Automático",
    ["Auto Sprint"] = "Sprint Automático",
    ["Fast Vault"] = "Vault Rápido",
    ["Fast Vault Speed"] = "Velocidade do Vault",
    ["Fast Pallet Drop"] = "Derrubar Pallet Rápido",
    ["Fast Pallet Drop Speed"] = "Velocidade de Derrubar Pallet",
    ["Fast Pallet Slide"] = "Deslizar no Pallet Rápido",
    ["Fast Pallet Slide Speed"] = "Velocidade do Slide",
    ["Fast Unhook"] = "Desengate Rápido",
    ["Insta Vault"] = "Pulo Instantâneo",
    ["Pistol Aimbot"] = "Aimbot de Pistola",
    ["Gun Tracer"] = "Rastro da Arma",
    ["Gun Hitmarker"] = "Hitmarker da Arma",
    ["Gun No Recoil"] = "Sem Recuo da Arma",
    ["Attack Target Lock"] = "Travar Alvo ao Atacar",
    ["Crosshair"] = "Mira Central",
    ["Draw FOV"] = "Mostrar FOV",
    ["FOV Radius"] = "Raio do FOV",
    ["Auto Parry"] = "Auto Parry",
    ["Parry Distance"] = "Distância do Parry",
    ["Parry Circle"] = "Círculo do Parry",
    ["Parry Face Check"] = "Checar Direção do Killer",
    ["Parry Face Angle"] = "Ângulo do Parry",
    ["Show Face Cone"] = "Mostrar Cone do Killer",
    ["MOVEMENT & SURVIVAL"] = "MOVIMENTO & SOBREVIVÊNCIA",
    ["No Window Blocked"] = "Passar Janela Bloqueada",
    ["Fast Gesture"] = "Giro Rápido",
    ["Invis Dive"] = "Invisível no Chão (Fly)",
    ["Invis Flow"] = "Invisível com Clone",
    ["Silent Anim Trigger"] = "Disparar Animação Silenciosa",
    ["AIM LOCK"] = "MIRA TRAVADA",
    ["Aim Head (Killer)"] = "Mirar Cabeça (Killer)",
    ["Aim Killer"] = "Mirar no Killer",
    ["Aim Survivor"] = "Mirar em Sobrevivente",
    ["TWIST OF FATE V4"] = "TWIST OF FATE V4",
    ["ToF Silent Aim"] = "ToF Mira Silenciosa",
    ["ToF Prediction"] = "ToF Predição",
    ["Anti Knock"] = "Anti Derrubada",
    ["No Pickup Slow (Killer)"] = "Sem Lentidão ao Carregar (Killer)",
    ["Fullbright"] = "Brilho Total",
    ["No Fog"] = "Remover Neblina",
    ["Camera FOV"] = "Campo de Visão (FOV)",
    ["ESP Color"] = "Cor do ESP",
    ["Show Health Bar"] = "Mostrar Barra de Vida",
    ["Show Names"] = "Mostrar Nomes",
    ["Show Distance"] = "Mostrar Distância",
    ["WalkSpeed"] = "Velocidade",
    ["JumpPower"] = "Força do Pulo",
    ["Interface Color"] = "Cor da Interface",
    ["Language"] = "Idioma",
    ["Panel Keybind"] = "Tecla do Painel",
    ["Search..."] = "Pesquisar...",
    ["SERVER"] = "SERVIDOR",
    ["Server Hop"] = "Trocar de Servidor",
    ["Empty"] = "Vazio",
    ["Random"] = "Aleatório",
    ["Populated"] = "Com Gente",
    ["Join"] = "Entrar",
    ["Rejoin Current Server"] = "Reconectar ao Servidor Atual",
    ["Copy Current Job ID"] = "Copiar Job ID Atual",
    ["Performance HUD"] = "HUD de Desempenho",
    ["Performance Mode"] = "Modo Performance",
}
local function ApplyHubLanguage(lang)
    EvAHub.Language = lang
    SaveVal("lang", lang)
    local isPt = lang == "PT"
    if not Window.Root then return end
    for _, d in ipairs(Window.Root:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
            local original = d:GetAttribute("EvAOrigEn")
            if not original then
                original = d.Text
                d:SetAttribute("EvAOrigEn", original)
            end
            local translated = HubI18nEnToPt[original]
            if isPt and translated then d.Text = translated else d.Text = original end
        end
    end
end
SettingsTab:AddDropdown("Language", {"English", "Português (BR)"}, "English", function(choice)
    local target = choice == "Português (BR)" and "PT" or "EN"
    ApplyHubLanguage(target)
    EvAHub:Notify(target == "PT" and "Idioma" or "Language", target == "PT" and "Idioma alterado para Português (BR)" or "Language set to English", 2)
end)
local StatsGuiParent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
local oldStatsGui = StatsGuiParent:FindFirstChild("ViolanceDistrictStatsHUD")
if oldStatsGui then pcall(function() oldStatsGui:Destroy() end) end
local StatsGui = Instance.new("ScreenGui")
StatsGui.Name = "ViolanceDistrictStatsHUD"
StatsGui.ResetOnSpawn = false
StatsGui.IgnoreGuiInset = true
StatsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
StatsGui.Parent = StatsGuiParent
local StatsPill = Instance.new("Frame")
StatsPill.Name = "PerformanceHUD"
StatsPill.Size = UDim2.fromOffset(304, 36)
StatsPill.Position = UDim2.new(0.5, -152, 0, 14)
StatsPill.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
StatsPill.BackgroundTransparency = 0.08
StatsPill.Visible = LoadVal("toggle:Performance HUD", false) == true
StatsPill.Active = true
StatsPill.Parent = StatsGui
local spCorner = Instance.new("UICorner"); spCorner.CornerRadius = UDim.new(1, 0); spCorner.Parent = StatsPill
local spStroke = Instance.new("UIStroke"); spStroke.Color = Color3.fromRGB(168, 85, 247); spStroke.Transparency = 0.25; spStroke.Parent = StatsPill
local function DragStats(handle, target)
    local dragging, start, origin
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, start, origin = true, input.Position, target.Position
        end
    end)
    Track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - start
            target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
        end
    end))
    Track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
end
DragStats(StatsPill, StatsPill)
local function statLabel(text, x, width, color)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromOffset(width, 36); label.Position = UDim2.fromOffset(x, 0)
    label.BackgroundTransparency = 1; label.Text = text; label.Font = Enum.Font.GothamBold
    label.TextSize = 11.5; label.TextColor3 = color or Color3.fromRGB(246,246,250)
    label.TextXAlignment = Enum.TextXAlignment.Center; label.Parent = StatsPill
    return label
end
local spLogo = statLabel("EvA", 8, 28, Color3.fromRGB(168,85,247))
local spFps = statLabel("FPS: 60", 40, 68)
local spPing = statLabel("Ping: --", 118, 82)
local spRegion = statLabel("SERVER", 212, 82, Color3.fromRGB(162,166,184))
for _, x in ipairs({112,206}) do local divider=Instance.new("Frame"); divider.Size=UDim2.fromOffset(1,16); divider.Position=UDim2.fromOffset(x,10); divider.BackgroundColor3=Color3.new(1,1,1); divider.BackgroundTransparency=.82; divider.BorderSizePixel=0; divider.Parent=StatsPill end
task.spawn(function()
    local region
    pcall(function()
        local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
        if req then
            local response = req({Url="http://ip-api.com/json/?fields=countryCode,region", Method="GET"})
            if response and response.Body then
                local data = HttpService:JSONDecode(response.Body)
                if data and data.countryCode then region = data.region and (data.countryCode.."-"..data.region) or data.countryCode end
            end
        end
    end)
    spRegion.Text = region or (tostring(#Players:GetPlayers()).."/"..tostring(Players.MaxPlayers))
end)
do
    local frames, elapsed = 0, 0
    Track(RunService.RenderStepped:Connect(function(dt)
        if not StatsPill.Visible then return end
        frames += 1; elapsed += dt
        if elapsed >= 0.5 then
            spFps.Text = "FPS: " .. tostring(math.floor(frames / elapsed + 0.5))
            local ping = 0
            pcall(function() ping = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
            spPing.Text = "Ping: " .. tostring(ping) .. "ms"
            frames, elapsed = 0, 0
        end
    end))
end
SettingsTab:AddToggle("Performance HUD", LoadVal("toggle:Performance HUD", false) == true, function(on)
    SaveVal("toggle:Performance HUD", on == true)
    StatsPill.Visible = on == true
end)

-- Full performance backup/restore: parts, decals, effects, lighting and terrain.
do
    local perfBackup, perfLightBackup, perfTerrainBackup, perfConn = {}, nil, nil, nil
    local function ApplyPerfToObj(obj)
        if perfBackup[obj] then return end
        if obj:IsA("BasePart") then
            perfBackup[obj] = {kind="Part", Material=obj.Material, CastShadow=obj.CastShadow, Reflectance=obj.Reflectance}
            pcall(function() obj.Material=Enum.Material.SmoothPlastic; obj.CastShadow=false; obj.Reflectance=0 end)
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            perfBackup[obj] = {kind="Decal", Transparency=obj.Transparency}; pcall(function() obj.Transparency=1 end)
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
            perfBackup[obj] = {kind="Effect", Enabled=obj.Enabled}; pcall(function() obj.Enabled=false end)
        end
    end
    local function SetPerformanceMode(enabled)
        local Lighting = game:GetService("Lighting")
        local Terrain = workspace:FindFirstChildOfClass("Terrain")
        if enabled then
            if not perfLightBackup then
                perfLightBackup={GlobalShadows=Lighting.GlobalShadows, ShadowSoftness=Lighting.ShadowSoftness, effects={}}
                for _, fx in ipairs(Lighting:GetChildren()) do if fx:IsA("PostEffect") then perfLightBackup.effects[fx]=fx.Enabled; pcall(function() fx.Enabled=false end) end end
                pcall(function() Lighting.GlobalShadows=false; Lighting.ShadowSoftness=0 end)
            end
            if Terrain and not perfTerrainBackup then
                perfTerrainBackup={WaterWaveSize=Terrain.WaterWaveSize,WaterWaveSpeed=Terrain.WaterWaveSpeed,WaterReflectance=Terrain.WaterReflectance,WaterTransparency=Terrain.WaterTransparency}
                pcall(function() Terrain.WaterWaveSize=0; Terrain.WaterWaveSpeed=0; Terrain.WaterReflectance=0; Terrain.WaterTransparency=0 end)
            end
            task.spawn(function() for _, obj in ipairs(workspace:GetDescendants()) do ApplyPerfToObj(obj) end end)
            if not perfConn then perfConn=Track(workspace.DescendantAdded:Connect(ApplyPerfToObj)) end
        else
            if perfConn then pcall(function() perfConn:Disconnect() end); perfConn=nil end
            for obj,data in pairs(perfBackup) do if obj and obj.Parent then pcall(function()
                if data.kind=="Part" then obj.Material=data.Material; obj.CastShadow=data.CastShadow; obj.Reflectance=data.Reflectance
                elseif data.kind=="Decal" then obj.Transparency=data.Transparency
                elseif data.kind=="Effect" then obj.Enabled=data.Enabled end
            end) end end
            table.clear(perfBackup)
            if perfLightBackup then
                pcall(function() Lighting.GlobalShadows=perfLightBackup.GlobalShadows; Lighting.ShadowSoftness=perfLightBackup.ShadowSoftness end)
                for fx,wasOn in pairs(perfLightBackup.effects) do if fx and fx.Parent then pcall(function() fx.Enabled=wasOn end) end end
                perfLightBackup=nil
            end
            if Terrain and perfTerrainBackup then pcall(function() Terrain.WaterWaveSize=perfTerrainBackup.WaterWaveSize; Terrain.WaterWaveSpeed=perfTerrainBackup.WaterWaveSpeed; Terrain.WaterReflectance=perfTerrainBackup.WaterReflectance; Terrain.WaterTransparency=perfTerrainBackup.WaterTransparency end); perfTerrainBackup=nil end
        end
    end
    SettingsTab:AddToggle("Performance Mode", LoadVal("toggle:Performance Mode", false) == true, function(on) SaveVal("toggle:Performance Mode", on == true); SetPerformanceMode(on == true) end)
    if LoadVal("toggle:Performance Mode", false) == true then SetPerformanceMode(true) end
end

SettingsTab:AddKeybind("Panel Keybind", Enum.KeyCode.RightShift, function(newKey) EvAHub:Notify("Keybind", "Toggle key set to " .. newKey.Name, 2) end)
SettingsTab:AddSection("Server")
SettingsTab:AddDropdownWithAction("Server Hop", {"Empty", "Random", "Populated"}, "Random", "Join", function(mode)
    task.spawn(function()
        local HttpService = game:GetService("HttpService")
        EvAHub:Notify("Server", "Searching " .. tostring(mode) .. " server...", 2)
        local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
        local body
        pcall(function() body = game:HttpGet(url) end)
        if not body then EvAHub:Notify("Server", "Failed to fetch servers", 2.5); return end
        local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok or not data or not data.data then EvAHub:Notify("Server", "Invalid server list response", 2.5); return end
        local candidates = {}
        for _, srv in ipairs(data.data) do if srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 1) then table.insert(candidates, srv) end end
        if #candidates == 0 then EvAHub:Notify("Server", "No available servers found", 2.5); return end
        if mode == "Empty" then table.sort(candidates, function(a,b) return (a.playing or 0) < (b.playing or 0) end) elseif mode == "Populated" then table.sort(candidates, function(a,b) return (a.playing or 0) > (b.playing or 0) end) end
        local chosen = mode == "Random" and candidates[math.random(1,#candidates)] or candidates[1]
        if chosen then EvAHub:Notify("Server", "Joining server...", 2.5); pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen.id, LocalPlayer) end) end
    end)
end)
SettingsTab:AddButton("Rejoin Current Server", function() EvAHub:Notify("Server", "Rejoining current server...", 2.5); pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end) end)
SettingsTab:AddInputWithAction("Job ID...", "Join", function(jobId) local clean = string.gsub(tostring(jobId or ""), "^%s*(.-)%s*$", "%1"); if clean ~= "" then EvAHub:Notify("Server", "Joining Job ID...", 2.5); pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, clean, LocalPlayer) end) end end)
SettingsTab:AddButton("Copy Current Job ID", function() local jid=tostring(game.JobId or ""); local fn=setclipboard or toclipboard; if fn and jid~="" then pcall(fn,jid); EvAHub:Notify("Server","Job ID copied to clipboard!",2.2) end end)

if LoadVal("lang", "EN") == "PT" then task.defer(function() ApplyHubLanguage("PT") end) end
EvAHub:Notify("Violance District", "Interface loaded successfully!", 3)
