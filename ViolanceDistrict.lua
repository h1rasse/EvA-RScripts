-- ViolanceDistrict.lua
-- Direct port source: vd.lua
-- Feature logic is preserved from vd.lua; the UI integration remains an independent layer.

return (function(...)
  if _G["ViolanceDistrictCleanup"] then
    pcall(_G["ViolanceDistrictCleanup"])
  end
  _G["ViolanceDistrictLoaded"] = nil
  _G["ViolanceDistrictSavedConfig"] = (type(_G["ViolanceDistrictSavedConfig"]) == "table")
      and _G["ViolanceDistrictSavedConfig"]
    or {}
  local function V()
    local j = {}
    if type(gethui) == "function" then
      pcall(function()
        table["insert"](j, gethui())
      end)
    end
    pcall(function()
      table["insert"](j, game:GetService("CoreGui"))
    end)
    local u = (game:GetService("Players"))["LocalPlayer"]
    if u and u:FindFirstChild("PlayerGui") then
      table["insert"](j, u["PlayerGui"])
    end
    local Y = workspace["CurrentCamera"]
    if Y then
      table["insert"](j, Y)
    end
    for j, u in ipairs(j) do
      pcall(function()
        for j, u in ipairs(u:GetChildren()) do
          if
            u["Name"] == "fAst_ESP_Labels"
            or u["Name"] == "ViolanceDistrict_ESP_Storage"
            or u["Name"] == "fAst_2D_ESP_Gui"
            or u["Name"]:find("^fAst_")
          then
            pcall(function()
              u:Destroy()
            end)
          end
        end
      end)
    end
    for j, u in ipairs({ "Map", "GameMap" }) do
      local Y = workspace:FindFirstChild(u)
      if Y then
        pcall(function()
          for j, u in ipairs(Y:QueryDescendants("BoxHandleAdornment, Highlight, SelectionBox")) do
            if u["Name"]:find("^fAst_") then
              pcall(function()
                u:Destroy()
              end)
            end
          end
        end)
      end
    end
  end
  pcall(V)
  local o = game:GetService("Players")
  local A = game:GetService("RunService")
  local K = game:GetService("UserInputService")
  local g = nil
  pcall(function()
    g = game:GetService("VirtualInputManager")
  end)
  local J = game:GetService("ReplicatedStorage")
  local U = game:GetService("TweenService")
  local n = game:GetService("HttpService")
  local Z = game:GetService("Lighting")
  local R = game:GetService("CollectionService")
  local N = o["LocalPlayer"]
  while not N do
    (o:GetPropertyChangedSignal("LocalPlayer")):Wait()
    N = o["LocalPlayer"]
  end
  local G = (_G["_fAstScriptRunId"] or 0) + 1
  _G["_fAstScriptRunId"] = G
  if type(_G["_fAstActiveConnections"]) == "table" then
    for j, u in ipairs(_G["_fAstActiveConnections"]) do
      pcall(function()
        if u and u["Disconnect"] then
          u:Disconnect()
        end
      end)
    end
    table["clear"](_G["_fAstActiveConnections"])
  end
  local c = {}
  _G["_fAstActiveConnections"] = c
  if type(_G["ViolanceDistrictCleanup"]) ~= "function" then
    _G["ViolanceDistrictCleanup"] = function()
      _G["_fAstScriptRunId"] = (_G["_fAstScriptRunId"] or 0) + 1
      for j, u in ipairs(c) do
        pcall(function()
          if u and u["Disconnect"] then
            u:Disconnect()
          end
        end)
      end
      table["clear"](c)
      if _G["_fAstMainLoopConn"] then
        pcall(function()
          _G["_fAstMainLoopConn"]:Disconnect()
        end)
        _G["_fAstMainLoopConn"] = nil
      end
      _G["ViolanceDistrictLoaded"] = nil
      _G["ViolanceDistrictCleanup"] = nil
    end
  end
  local function D(j)
    if not j or typeof(j) ~= "Instance" then
      return false
    end
    local u = pcall(function()
      local u = j["Parent"]
      local Y = Instance["new"]("Folder")
      Y["Name"] = "_fAstProbe"
      Y["Parent"] = j
      local F = Y["Parent"]
      Y:Destroy()
    end)
    return u == true
  end
  local function x()
    local j = _G["_fAstSafeGuiParent"]
    if D(j) then
      return j
    end
    if type(gethui) == "function" then
      local j, u = pcall(gethui)
      if j and D(u) then
        _G["_fAstSafeGuiParent"] = u
        return u
      end
    end
    if type(get_hidden_gui) == "function" then
      local j, u = pcall(get_hidden_gui)
      if j and D(u) then
        _G["_fAstSafeGuiParent"] = u
        return u
      end
    end
    local u, Y = pcall(function()
      return game:GetService("CoreGui")
    end)
    if u and D(Y) then
      _G["_fAstSafeGuiParent"] = Y
      return Y
    end
    local F = o["LocalPlayer"]
    if F then
      local j = F:FindFirstChild("PlayerGui") or F:WaitForChild("PlayerGui", 5)
      if j then
        _G["_fAstSafeGuiParent"] = j
        return j
      end
    end
    local d, e = pcall(function()
      return N:FindFirstChildOfClass("PlayerGui")
    end)
    if d and e then
      _G["_fAstSafeGuiParent"] = e
      return e
    end
    return game:GetService("CoreGui")
  end
  local function s()
    pcall(function()
      local j = { game:GetService("CoreGui"), N:FindFirstChild("PlayerGui"), workspace["CurrentCamera"] }
      if gethui then
        local u = gethui()
        if u and not table["find"](j, u) then
          table["insert"](j, u)
        end
      end
      for j, u in ipairs(j) do
        if u then
          for j, B in ipairs({ "fAst_ESP_Labels", "fAst_Adornments_Container", "fAst_Labels_Container" }) do
            local P = u:FindFirstChild(B)
            if P then
              pcall(function()
                P:Destroy()
              end)
            end
          end
        end
      end
      for j, u in ipairs(o:GetPlayers()) do
        if u["Character"] then
          local j = u["Character"]:FindFirstChild("Head")
          if j and j:FindFirstChild("ESPBills") then
            pcall(function()
              j["ESPBills"]:Destroy()
            end)
          end
          local Y = u["Character"]:FindFirstChild("ESPHighlight")
          if Y then
            pcall(function()
              Y:Destroy()
            end)
          end
        end
      end
    end)
  end
  s()
  local I = _G["_fAstLiveConfig"]
  if type(I) ~= "table" then
    I = {}
    _G["_fAstLiveConfig"] = I
  end
  for j, B in pairs({
    ["KillerESP"] = false,
    ["KillerColor"] = Color3["fromRGB"](255, 0, 0),
    ["SurvivorESP"] = false,
    ["SurvivorColor"] = Color3["fromRGB"](0, 176, 255),
    ["GenESP"] = false,
    ["GenColor"] = Color3["fromRGB"](255, 214, 0),
    ["PalletESP"] = false,
    ["PalletColor"] = Color3["fromRGB"](170, 0, 255),
    ["WindowESP"] = false,
    ["WindowColor"] = Color3["fromRGB"](0, 230, 118),
    ["HalloweenESP"] = false,
    ["HalloweenColor"] = Color3["fromRGB"](255, 140, 0),
    ["TrapESP"] = false,
    ["TrapColor"] = Color3["fromRGB"](255, 45, 45),
    ["ZombieESP"] = false,
    ["ZombieColor"] = Color3["fromRGB"](0, 255, 110),
    ["SurvivorItemESP"] = false,
    ["HookHatchESP"] = false,
    ["HookColor"] = Color3["fromRGB"](255, 65, 165),
    ["HatchColor"] = Color3["fromRGB"](0, 255, 210),
    ["ChamsEnabled"] = false,
    ["ChamsOpacity"] = 35,
    ["ChamsColorR"] = 140,
    ["ChamsColorG"] = 90,
    ["ChamsColorB"] = 255,
    ["MaskAlert"] = false,
    ["CustomRedStain"] = false,
    ["RedStainColorR"] = 180,
    ["RedStainColorG"] = 70,
    ["RedStainColorB"] = 255,
    ["PlayerAuraRing"] = false,
    ["SigilStyle"] = "Pentagram",
    ["AuraRingRadius"] = 6,
    ["SigilRotateSpeed"] = 100,
    ["CosmeticWings"] = false,
    ["WingStyle"] = "Phoenix",
    ["WingSize"] = 125,
    ["PlayerHeadHalo"] = false,
    ["HaloStyle"] = "AngelRing",
    ["CosmeticDemonHorns"] = false,
    ["CosmeticSoulTrail"] = false,
    ["CosmeticChinaHat"] = false,
    ["CosmeticOrbitOrbs"] = false,
    ["CosmeticJumpWave"] = false,
    ["CosmeticKorblox"] = false,
    ["CosmeticHeadless"] = false,
    ["CosmeticBodyAura"] = false,
    ["BodyAuraStyle"] = "SuperSaiyan",
    ["CosmeticWalkWave"] = false,
    ["WalkWaveStyle"] = "Ripple",
    ["CosmeticGlow"] = 46,
    ["AuraRingRainbow"] = false,
    ["AuraRingColorR"] = 110,
    ["AuraRingColorG"] = 205,
    ["AuraRingColorB"] = 255,
    ["VisualSkinEnabled"] = false,
    ["VisualSkinKiller"] = "Slasher",
    ["VisualSkinName"] = "DefaultSkin",
    ["VisualSkinWeapon"] = "Auto",
    ["VisualSkinVM"] = true,
    ["VisualSkinAllMatch"] = false,
    ["ShowName"] = false,
    ["ShowDistance"] = false,
    ["GunAimbot"] = false,
    ["GunTracer"] = false,
    ["GunNoRecoil"] = true,
    ["GunShootVFX"] = false,
    ["GunHitmarker"] = false,
    ["GunInstantCharge"] = false,
    ["GunAimHoldSync"] = true,
    ["GunChargeStatus"] = true,
    ["ParryVFX"] = false,
    ["VeilSpearAimbot"] = false,
    ["VeilSpearSilentAim"] = false,
    ["VeilSpearTrajectory"] = false,
    ["CureFlaskAimbot"] = false,
    ["CureFlaskTrajectory"] = false,
    ["StalkerGrabAimbot"] = false,
    ["StalkerAutoStalk"] = false,
    ["ButcherChainAimbot"] = false,
    ["EnemySpearTrajectory"] = true,
    ["KillerAttackWarning"] = false,
    ["KillerFacingLine"] = false,
    ["DrawFOV"] = false,
    ["FovRadius"] = 150,
    ["Crosshair"] = true,
    ["FlashlightLock"] = false,
    ["JukeCamLock"] = false,
    ["JukeCamKey"] = "Q",
    ["AttackTargetLock"] = false,
    ["AttackLockRange"] = 22,
    ["KillerAutoAttack"] = false,
    ["KillerAutoAttackRange"] = 12,
    ["KillerAutoFarm"] = false,
    ["KillerFarmMode"] = "Normal",
    ["KillerFarmChar"] = "Auto",
    ["KillerAutoSkill"] = false,
    ["KillerTeleportHit"] = false,
    ["KillerTeleportHitKey"] = "T",
    ["KillerTeleportHitReturn"] = true,
    ["KillerTeleportHitMode"] = "Key",
    ["KillerTeleportHitRange"] = 45,
    ["KillerTeleportHitHoldMs"] = 130,
    ["LungeTargetLock"] = false,
    ["AbyssSlowLock"] = false,
    ["AutoParry"] = false,
    ["ParryCircle"] = true,
    ["ParryPlatformPreset"] = "Auto",
    ["ParrySpeed"] = 55,
    ["ParryMaxRange"] = 18,
    ["AutoPalletStun"] = false,
    ["ShadowCloneBlock"] = false,
    ["ShadowCloneInstant"] = false,
    ["ShadowCloneKey"] = "G",
    ["ShadowCloneMode"] = "towards",
    ["ShadowCloneAutoBait"] = false,
    ["ShadowCloneAutoRange"] = 19,
    ["AutoCrouchDodge"] = false,
    ["AutoCrouchRange"] = 150,
    ["AutoDodgeHidden"] = false,
    ["AutoSkillCheck"] = false,
    ["AutoSkillCheckMode"] = "Great",
    ["AutoBearTrapEscape"] = false,
    ["AutoContinuousRepair"] = false,
    ["AntiFallSlow"] = false,
    ["DeadHard"] = false,
    ["DeadHardKey"] = "Q",
    ["DeadHardFloatBtn"] = true,
    ["DeadHardDist"] = 4.5,
    ["DeadHardCooldown"] = 2.5,
    ["Moonwalk"] = false,
    ["MoonwalkKey"] = "V",
    ["MoonwalkFloatBtn"] = true,
    ["FakeLag"] = false,
    ["FakeLagKey"] = "B",
    ["FakeLagFloatBtn"] = true,
    ["Spin360"] = false,
    ["Spin360Key"] = "X",
    ["Spin360FloatBtn"] = true,
    ["Spin360Speed"] = 8,
    ["Invisible"] = false,
    ["InvisibleKey"] = "N",
    ["InvisibleFloatBtn"] = true,
    ["AutoSprint"] = false,
    ["EmoteSpamUI"] = false,
    ["EmoteSpamKey"] = "G",
    ["FastVault"] = false,
    ["FastVaultSpeed"] = 125,
    ["KillerFastVault"] = false,
    ["KillerVaultSpeed"] = 350,
    ["KillerFastBreak"] = false,
    ["KillerBreakSpeed"] = 400,
    ["KillerFastPickup"] = false,
    ["KillerPickupSpeed"] = 400,
    ["ClearStun"] = false,
    ["FastPalletDrop"] = false,
    ["FastPalletDropSpeed"] = 125,
    ["FastPalletSlide"] = false,
    ["FastPalletSlideSpeed"] = 125,
    ["FastUnhook"] = false,
    ["WallXray"] = false,
    ["FakePerkHUD"] = true,
    ["FakePerkSprintBurst"] = false,
    ["FakePerkLithe"] = false,
    ["QuickRecoveryHUD"] = true,
    ["FakePerkAdrenaline"] = false,
    ["FakePerkTenacity"] = false,
    ["FakePerkAlertJuke"] = false,
    ["FakePerkSnakeStep"] = false,
    ["FakePerkHyperactive"] = false,
    ["StaffDetectEnabled"] = true,
    ["StaffAutoHop"] = false,
    ["AutoKillerHop"] = false,
    ["KillerHopMaxPlayers"] = 4,
    ["KillerInfoCard"] = true,
    ["Fullbright"] = false,
    ["RemoveFog"] = false,
    ["NoBlur"] = true,
    ["LightingPreset"] = "None",
    ["WorldCustomLight"] = false,
    ["WorldClockTime"] = 14,
    ["WorldBrightness"] = 200,
    ["WorldExposure"] = 0,
    ["WorldDiffuse"] = 100,
    ["WorldSpecular"] = 100,
    ["WorldNoShadows"] = false,
    ["WorldCustomFog"] = false,
    ["WorldFogDensity"] = 30,
    ["WorldFogHaze"] = 20,
    ["WorldFogGlare"] = 10,
    ["WorldAtmosR"] = 120,
    ["WorldAtmosG"] = 145,
    ["WorldAtmosB"] = 255,
    ["WorldCustomColorGrade"] = false,
    ["WorldContrast"] = 10,
    ["WorldSaturation"] = 20,
    ["WorldTintR"] = 255,
    ["WorldTintG"] = 255,
    ["WorldTintB"] = 255,
    ["WorldDisableBloom"] = false,
    ["WorldDisableSunRays"] = false,
    ["WorldCustomSky"] = false,
    ["WorldStarCount"] = 3000,
    ["WorldCelestial"] = true,
    ["WorldCloudsEnabled"] = false,
    ["WorldCloudCover"] = 60,
    ["WorldCloudDensity"] = 70,
    ["CopyAvatarEnabled"] = false,
    ["CopyAvatarUsername"] = "",
    ["RemoveVisualEffects"] = false,
    ["RemoveGrass"] = false,
    ["FPSBoost"] = false,
    ["StretchedRes"] = false,
    ["StretchRatio"] = 0.75,
    ["WideCamera"] = false,
    ["CameraFov"] = 95,
    ["CameraZoomOut"] = 20,
    ["CustomCamEnabled"] = false,
    ["CustomCamPreset"] = "DBDClose",
    ["CustomCamLockDist"] = true,
    ["CustomCamWallCollide"] = true,
    ["CustomCamDist"] = 8,
    ["CustomCamLag"] = 85,
    ["CustomCamShoulderX"] = 10,
    ["CustomCamHeightY"] = 18,
    ["CustomCamDepthZ"] = 0,
  }) do
    I[j] = B
  end
  local L = "fAst_ViolenceDistrict_Config.json"
  local h = (
    type(_G["ViolanceDistrictSavedConfig"]) == "table"
    and (_G["ViolanceDistrictSavedConfig"]["Language"] or _G["ViolanceDistrictSavedConfig"]["__language"])
  ) or "TH"
  local function W()
    local j = {}
    for u, Y in pairs(I) do
      local F = typeof(Y)
      if F == "boolean" or F == "number" or F == "string" then
        j[u] = Y
      end
    end
    j["__language"] = h or "TH"
    j["Language"] = h or "TH"
    _G["ViolanceDistrictSavedConfig"] = j
    pcall(function()
      if writefile then
        local B = n:JSONEncode(j)
        writefile(L, B)
      end
    end)
  end
  local function v()
    local j = nil
    pcall(function()
      if isfile and (readfile and isfile(L)) then
        local u = readfile(L)
        if u and #u > 2 then
          local Y = n:JSONDecode(u)
          if type(Y) == "table" then
            j = Y
          end
        end
      end
    end)
    if not j and type(_G["ViolanceDistrictSavedConfig"]) == "table" then
      j = _G["ViolanceDistrictSavedConfig"]
    end
    if j then
      for j, u in pairs(j) do
        if (j == "__language" or j == "Language") and (u == "TH" or u == "EN") then
          h = u
        elseif I[j] ~= nil and typeof(I[j]) == typeof(u) then
          I[j] = u
        end
      end
    end
    I["GunNoRecoil"] = true
    I["GunShootVFX"] = false
    I["GunHitmarker"] = false
    _G["ViolanceDistrictSavedConfig"] = (type(_G["ViolanceDistrictSavedConfig"]) == "table")
        and _G["ViolanceDistrictSavedConfig"]
      or {}
    _G["ViolanceDistrictSavedConfig"]["__language"] = h
    _G["ViolanceDistrictSavedConfig"]["Language"] = h
    for j, u in pairs(I) do
      if _G["ViolanceDistrictSavedConfig"][j] == nil then
        if type(_G["ViolanceDistrictSavedConfig"]) ~= "table" then
          _G["ViolanceDistrictSavedConfig"] = {}
        end
        _G["ViolanceDistrictSavedConfig"][j] = u
      end
    end
  end
  v()
  pcall(function()
    if I["FPSBoost"] or I["Fullbright"] or I["WorldNoShadows"] then
      if Z["GlobalShadows"] ~= false then
        Z["GlobalShadows"] = false
      end
    end
    if I["FPSBoost"] or I["RemoveGrass"] then
      local j = workspace:FindFirstChildOfClass("Terrain")
      if j and j["Decoration"] ~= false then
        j["Decoration"] = false
      end
    end
  end)
  -- All features are enabled locally.
  _G["_fAstVip"] = {
    ["keys"] = {},
    ["refreshHooks"] = {},
    ["isVip"] = function()
      return true
    end,
    ["isLocked"] = function()
      return false
    end,
    ["enforceConfig"] = function() end,
  }
  _G["_fAstActiveConfig"] = I
  _G["_fAstBuildVersion"] = "2026-12-17-v42-nogcfreeze-s360"
  I["KillerBreakSpeed"] = 400
  I["KillerPickupSpeed"] = 400
  I["ChamsEnabled"] = false
  I["NoBlur"] = true
  I["DeadHardDist"] = 4.5
  I["DeadHardCooldown"] = 2.5
  I["AttackLockRange"] = 22
  I["JukeCamLock"] = false
  I["CosmeticDemonHorns"] = false
  I["CosmeticChinaHat"] = false
  I["AuraRingRadius"] = 5
  I["SigilRotateSpeed"] = 65
  if
    I["WingStyle"] ~= "Phoenix"
    and (I["WingStyle"] ~= "VoidDragon" and (I["WingStyle"] ~= "FrostIce" and I["WingStyle"] ~= "SakuraBlossom"))
  then
    I["WingStyle"] = "Phoenix"
  end
  local q = false
  local b = nil
  local k = nil
  local m = setmetatable({}, { ["__mode"] = "k" })
  local function t(j)
    if not j then
      return false
    end
    local u = tick()
    local Y = j["Team"]
    local F = j["Character"]
    local d = m[j]
    if d and (d["team"] == Y and (d["char"] == F and (u - d["at"]) < 1)) then
      return d["val"]
    end
    local e = false
    if Y then
      local d = Y["Name"]:lower()
      if d:find("survivor") then
        e = false
        m[j] = { ["val"] = e, ["at"] = u, ["team"] = Y, ["char"] = F }
        return e
      end
      if d:find("killer") then
        e = true
        m[j] = { ["val"] = e, ["at"] = u, ["team"] = Y, ["char"] = F }
        return e
      end
    end
    if
      j:GetAttribute("RoundSurvivor") == true
      or j:GetAttribute("Survivor") == true
      or j:GetAttribute("RankedRole") == "Survivor"
    then
      m[j] = { ["val"] = false, ["at"] = u, ["team"] = Y, ["char"] = F }
      return false
    end
    if
      j:GetAttribute("RoundKiller") == true
      or j:GetAttribute("IsKiller") == true
      or j:GetAttribute("RankedRole") == "Killer"
    then
      m[j] = { ["val"] = true, ["at"] = u, ["team"] = Y, ["char"] = F }
      return true
    end
    if F then
      if F:FindFirstChild("Skillcheck-gen") or F:FindFirstChild("Skillcheck-player") then
        e = false
      elseif
        F:GetAttribute("MorphedKiller") ~= nil
        or F:GetAttribute("RankedMorphedKiller") ~= nil
        or F:GetAttribute("IsKiller") == true
      then
        e = true
      elseif
        F:FindFirstChild("Lookscriptkiller")
        or F:FindFirstChild("KillerCollider")
        or F:FindFirstChild("Killerost")
        or F:FindFirstChild("Instinct")
      then
        e = true
      else
        local j = F:FindFirstChild("HumanoidRootPart") or F:FindFirstChild("Torso") or F:FindFirstChild("UpperTorso")
        if
          j
          and (
            j:FindFirstChild("RedSurfaceLight")
            or j:FindFirstChild("KillerRedStainAttachment")
            or j:FindFirstChild("KillerRedStain")
          )
        then
          e = true
        end
      end
    end
    m[j] = { ["val"] = e, ["at"] = u, ["team"] = Y, ["char"] = F }
    return e
  end
  local z = setmetatable({}, { ["__mode"] = "k" })
  local l = 0
  local r = nil
  local w = false
  local Q = false
  local function p()
    if Q then
      return
    end
    Q = true
    pcall(function()
      local j = J:FindFirstChild("Modules")
        and (
          J["Modules"]:FindFirstChild("Survivors") and J["Modules"]["Survivors"]:FindFirstChild("SurvivorController")
        )
      if j then
        local u = require(j)
        if u and (type(u["start"]) == "function" and not u["_fAstStartHooked"]) then
          u["_fAstStartHooked"] = true
          local j = u["start"]
          u["start"] = function(u, ...)
            if type(u) == "table" then
              z[u] = true
              if u["platform"] == "Mobile" then
                u["repairStopMode"] = "movement"
                u["healStopMode"] = "movement"
                u["exitStopMode"] = "release"
              elseif I["AutoContinuousRepair"] == true then
                u["repairStopMode"] = "movement"
                u["healStopMode"] = "movement"
                u["exitStopMode"] = "movement"
                u["clickHold"] = true
              end
            end
            return j(u, ...)
          end
        end
      end
    end)
  end
  if I["AutoContinuousRepair"] == true then
    p()
  end
  local H = nil
  local T = 0
  local function a()
    local j = os["clock"]()
    if H ~= nil and (j - T) < 5 then
      return H
    end
    T = j
    local u = N and N:GetAttribute("platform")
    if u == "PC" or u == "Console" then
      H = false
      return false
    end
    if u == "Mobile" then
      H = true
      return true
    end
    local Y = K["TouchEnabled"] and not K["KeyboardEnabled"]
    if Y then
      H = true
      return true
    end
    local F = N and N:FindFirstChild("PlayerGui")
    if F and K["TouchEnabled"] then
      local j = F:FindFirstChild("Survivor-mob")
      local u = F:FindFirstChild("Slasher-mob")
      if (j and (j:IsA("ScreenGui") and j["Enabled"])) or (u and (u:IsA("ScreenGui") and u["Enabled"])) then
        H = true
        return true
      end
    end
    H = false
    return false
  end
  local function C(j)
    if t(N) then
      if r ~= false then
        r = false
        pcall(function()
          N:SetAttribute("clickhold", false)
        end)
      end
      return
    end
    if a() then
      for j in pairs(z) do
        if type(j) == "table" and rawget(j, "repairStopMode") ~= nil then
          j["repairStopMode"] = "movement"
          j["healStopMode"] = "movement"
          j["exitStopMode"] = "release"
        end
      end
      if not w then
        w = true
      end
      return
    end
    if j == nil and not I["AutoContinuousRepair"] then
      return
    end
    if j == true or I["AutoContinuousRepair"] == true then
      p()
    end
    local u = (j ~= nil) and j or (I["AutoContinuousRepair"] == true)
    local Y = u and "movement" or "release"
    if r ~= u or N:GetAttribute("clickhold") ~= (u == true) then
      r = u
      pcall(function()
        local j = (game:GetService("ReplicatedStorage")):FindFirstChild("Remotes")
        local Y = j and (j:FindFirstChild("Options") and j["Options"]:FindFirstChild("changeoption"))
        if Y then
          Y:FireServer("clickhold", u == true)
        end
        N:SetAttribute("clickhold", u == true)
      end)
    end
    for j in pairs(z) do
      if type(j) == "table" and (rawget(j, "repairStopMode") ~= nil and rawget(j, "platform") ~= "Mobile") then
        j["repairStopMode"] = Y
        j["healStopMode"] = Y
        j["exitStopMode"] = Y
        j["clickHold"] = (u == true)
      end
    end
  end
  local function i()
    C(false)
  end
  _G["_fAstAdapterSetAutoContinuousRepair"] = function(enabled)
    if enabled then
      C(true)
    else
      i()
    end
  end
  pcall(function()
    C()
  end)
  local function jF(j)
    local u = N["Character"]
    local Y = u and u:FindFirstChild("HumanoidRootPart")
    if not Y then
      return nil
    end
    local F = nil
    local d = j or 250
    for j, u in ipairs(o:GetPlayers()) do
      if u ~= N and (t(u) and u["Character"]) then
        local j = u["Character"]
        local e = j:FindFirstChild("Humanoid")
        if (not e or e["Health"] > 0) and j:GetAttribute("Knocked") ~= true then
          local e = j:FindFirstChild("Head") or j:FindFirstChild("HumanoidRootPart")
          if e then
            local S = ((Y["Position"] - e["Position"]))["Magnitude"]
            if S < d then
              d = S
              F = {
                ["Char"] = j,
                ["Head"] = e,
                ["Root"] = j:FindFirstChild("HumanoidRootPart") or e,
                ["Name"] = u["Name"],
              }
            end
          end
        end
      end
    end
    if not F then
      for j, e in ipairs(workspace:GetChildren()) do
        if e:IsA("Model") and (e ~= u and e:FindFirstChild("Humanoid")) then
          local j = e:FindFirstChild("Head") or e:FindFirstChild("HumanoidRootPart")
          if j and (e:FindFirstChild("RedSurfaceLight", true) or e:FindFirstChild("KillerRedStain", true)) then
            local u = ((Y["Position"] - j["Position"]))["Magnitude"]
            if u < d then
              d = u
              F = {
                ["Char"] = e,
                ["Head"] = j,
                ["Root"] = e:FindFirstChild("HumanoidRootPart") or j,
                ["Name"] = e["Name"],
              }
            end
          end
        end
      end
    end
    if not F and not workspace:FindFirstChild("Map") then
      for j, u in ipairs(o:GetPlayers()) do
        if u ~= N and (u["Character"] and u["Character"]:FindFirstChild("Head")) then
          local j = ((Y["Position"] - u["Character"]["Head"]["Position"]))["Magnitude"]
          if j < d then
            d = j
            F = {
              ["Char"] = u["Character"],
              ["Head"] = u["Character"]["Head"],
              ["Root"] = u["Character"]:FindFirstChild("HumanoidRootPart") or u["Character"]["Head"],
              ["Name"] = u["Name"],
            }
          end
        end
      end
    end
    return F
  end
  local function BF()
    pcall(function()
      N["DevCameraOcclusionMode"] = Enum["DevCameraOcclusionMode"]["Invisicam"]
      local j = N:FindFirstChild("PlayerScripts")
      if j then
        local u = j:FindFirstChild("FovChange")
        if u and u:IsA("LocalScript") then
          u["Disabled"] = true
        end
        local Y = j:FindFirstChild("LowGraphics")
        if Y and Y:IsA("LocalScript") then
          Y["Disabled"] = true
        end
      end
    end)
  end
  BF()
  N["CharacterAdded"]:Connect(function()
    task["wait"](0.4)
    BF()
  end)
  local PF = nil
  pcall(function()
    local j = J:FindFirstChild("Modules")
    local u = j and j:FindFirstChild("Survivors")
    local Y = u and u:FindFirstChild("SurvivorFacing")
    if Y then
      PF = require(Y)
    end
  end)
  local function MF(j, u, Y, F)
    local d = u["Magnitude"]
    if d <= 0.05 then
      return nil
    end
    local e = u["Unit"]
    local S = { workspace["CurrentCamera"] }
    if Y then
      table["insert"](S, Y)
    end
    if type(F) == "table" then
      for j, u in ipairs(F) do
        if u then
          table["insert"](S, u)
        end
      end
    end
    local f = RaycastParams["new"]()
    f["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
    f["FilterDescendantsInstances"] = S
    f["IgnoreWater"] = true
    local y = j
    local V = Vector3["new"](0.5, 0.5, 0.5)
    for j = 1, 10, 1 do
      if d <= 0.05 then
        return nil
      end
      local u = workspace:Blockcast(CFrame["new"](y, y + e), V, e * d, f)
      if not u or not u["Instance"] then
        return nil
      end
      local Y = u["Instance"]
      local F = Y:FindFirstAncestorOfClass("Model")
      local A = false
      if F then
        local j = o:GetPlayerFromCharacter(F)
        if j and not t(j) then
          A = true
        end
      end
      local K = Y:FindFirstAncestorWhichIsA("Accessory") ~= nil
      local g = (Y["Transparency"] > 0.01 and Y["Name"] ~= "HumanoidRootPart")
      if not A and (not K and not g) then
        return u
      end
      table["insert"](S, (A and F) or (K and Y:FindFirstAncestorWhichIsA("Accessory")) or Y)
      f["FilterDescendantsInstances"] = S
      d = d - u["Distance"]
      if d <= 0.05 then
        return nil
      end
      y = u["Position"] + e * 0.015
    end
    return nil
  end
  local function uF(j, u, Y, F)
    local d = u - j
    local e = d["Magnitude"]
    if e < 0.35 then
      return false
    end
    local S = MF(j, d, Y)
    if not S or not S["Instance"] then
      return false
    end
    if F and S["Instance"]:IsDescendantOf(F) then
      return false
    end
    return true
  end
  local function YF(j, u)
    local Y = u["Position"] + Vector3["new"](0, 1.373, 0)
    local F = ((u["CFrame"] * CFrame["new"](0.7, 1.373, -2.5)))["Position"]
    local d = F
    local e = F - Y
    if e["Magnitude"] > 0 then
      local u = RaycastParams["new"]()
      u["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      u["FilterDescendantsInstances"] = { j }
      u["IgnoreWater"] = true
      local S = workspace:Blockcast(CFrame["new"](Y, F), Vector3["new"](0.5, 0.5, 0.5), e, u)
      if S then
        d = S["Position"] - (e["Unit"] * 0.5)
      end
    end
    return Y, d
  end
  local function FF()
    local j, u = pcall(function()
      local j = game:GetService("Stats")
      local u = j and j:FindFirstChild("Network")
      local Y = u and u:FindFirstChild("ServerStatsItem")
      local F = Y and Y:FindFirstChild("Data Ping")
      return F and F:GetValue() or 60
    end)
    if j and (type(u) == "number" and u == u) then
      return math["clamp"](u / 1000, 0.02, 0.35)
    end
    return 0.06
  end
  local function dF()
    local j = N["Character"]
    local u = j and (j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"])
    if not u then
      return nil, nil, nil
    end
    local Y, F = YF(j, u)
    local d = workspace["CurrentCamera"]
    local e = d and d["CFrame"]["LookVector"] or u["CFrame"]["LookVector"]
    local S, f, y, V = nil, nil, nil, false
    local A = math["huge"]
    local K = 280
    local function g(u)
      if not u or not u["Parent"] then
        return
      end
      local d = u:FindFirstChildOfClass("Humanoid")
      if d and d["Health"] <= 0 then
        return
      end
      if u:GetAttribute("Knocked") == true then
        return
      end
      local o = u:FindFirstChild("UpperTorso") or u:FindFirstChild("Torso")
      local g = u:FindFirstChild("Head")
      local J = u:FindFirstChild("HumanoidRootPart")
      local U = u:FindFirstChild("Right Arm") or u:FindFirstChild("RightUpperArm")
      local n = u:FindFirstChild("Left Arm") or u:FindFirstChild("LeftUpperArm")
      local Z = u:FindFirstChild("Right Leg") or u:FindFirstChild("RightUpperLeg")
      local R = u:FindFirstChild("Left Leg") or u:FindFirstChild("LeftUpperLeg")
      local N = {}
      if o then
        table["insert"](
          N,
          { ["part"] = o, ["pos"] = o["Position"] + Vector3["new"](0, 0.15, 0), ["bonus"] = 0, ["center"] = true }
        )
      end
      if J then
        table["insert"](
          N,
          { ["part"] = J, ["pos"] = J["Position"] + Vector3["new"](0, 0.1, 0), ["bonus"] = 1, ["center"] = true }
        )
      end
      if g then
        table["insert"](N, { ["part"] = g, ["pos"] = g["Position"], ["bonus"] = 2, ["center"] = true })
      end
      if o then
        table["insert"](N, {
          ["part"] = o,
          ["pos"] = ((o["CFrame"] * CFrame["new"](0.45, 0.2, 0)))["Position"],
          ["bonus"] = 5,
          ["center"] = false,
        })
        table["insert"](N, {
          ["part"] = o,
          ["pos"] = ((o["CFrame"] * CFrame["new"](-0.45, 0.2, 0)))["Position"],
          ["bonus"] = 5,
          ["center"] = false,
        })
      end
      if U then
        table["insert"](N, { ["part"] = U, ["pos"] = U["Position"], ["bonus"] = 9, ["center"] = false })
      end
      if n then
        table["insert"](N, { ["part"] = n, ["pos"] = n["Position"], ["bonus"] = 9, ["center"] = false })
      end
      if Z then
        table["insert"](N, { ["part"] = Z, ["pos"] = Z["Position"], ["bonus"] = 11, ["center"] = false })
      end
      if R then
        table["insert"](N, { ["part"] = R, ["pos"] = R["Position"], ["bonus"] = 11, ["center"] = false })
      end
      local G = (u:GetAttribute("IsStunned") == true) and 40 or 0
      for d, o in ipairs(N) do
        local g = o["part"]
        local J = o["pos"]
        local U = J - F
        local n = U["Magnitude"]
        if n <= K and n > 0.1 then
          local d = (n < 0.85) and Y or F
          local K = not uF(d, J, j, u)
          if K then
            local j = e:Dot(((J - d))["Unit"])
            local Y = ((n - (j * 28)) + o["bonus"]) + G
            if Y < A then
              A = Y
              S = u
              f = g
              y = J
              V = o["center"] == true
            end
            if o["center"] then
              break
            end
          end
        end
      end
    end
    for j, u in ipairs(o:GetPlayers()) do
      if u ~= N and (t(u) and u["Character"]) then
        g(u["Character"])
      end
    end
    if not S and jF then
      local j = jF(K)
      if j and j["Char"] then
        g(j["Char"])
      end
    end
    return S, f, y, V
  end
  local eF = false
  local SF = false
  local fF = false
  local yF = 0
  local VF = 0
  local function oF()
    if not I["GunNoRecoil"] then
      return
    end
    VF = tick()
    pcall(function()
      A:UnbindFromRenderStep("TofRecoil")
    end)
    task["defer"](function()
      if I["GunNoRecoil"] then
        pcall(function()
          A:UnbindFromRenderStep("TofRecoil")
        end)
      end
    end)
  end
  pcall(function()
    A:UnbindFromRenderStep("fAst_NoRecoilGuard")
  end)
  A:BindToRenderStep("fAst_NoRecoilGuard", Enum["RenderPriority"]["Character"]["Value"], function()
    if I["GunNoRecoil"] and (tick() - VF) <= 0.75 then
      pcall(function()
        A:UnbindFromRenderStep("TofRecoil")
      end)
    end
  end)
  local AF = false
  local function KF()
    if AF then
      return
    end
    AF = true
    pcall(function()
      local j = J:FindFirstChild("Modules")
      local u = j and j:FindFirstChild("CameraShaker")
      if u then
        local j = require(u)
        if j and type(j["ShakeOnce"]) == "function" then
          j["_fAstOrigShakeOnce"] = j["_fAstOrigShakeOnce"] or j["ShakeOnce"]
          local u = j["_fAstOrigShakeOnce"]
          j["ShakeOnce"] = function(j, ...)
            if I["GunNoRecoil"] then
              return nil
            end
            return u(j, ...)
          end
        end
        if j and type(j["StartShake"]) == "function" then
          j["_fAstOrigStartShake"] = j["_fAstOrigStartShake"] or j["StartShake"]
          local u = j["_fAstOrigStartShake"]
          j["StartShake"] = function(j, ...)
            if I["GunNoRecoil"] then
              return { ["StartFadeOut"] = function() end }
            end
            return u(j, ...)
          end
        end
      end
    end)
  end
  _G["_fAstEnsureNoRecoilCameraHook"] = KF
  if I["GunAimbot"] then
    KF()
  end
  local function gF(j)
    if not I["GunAimbot"] then
      return j
    end
    local u, Y, F, d = dF()
    local e = N["Character"]
    local S = e and (e:FindFirstChild("HumanoidRootPart") or e["PrimaryPart"])
    if Y and S then
      local j, f = YF(e, S)
      local y = F or Y["Position"]
      local V = ((y - f))["Magnitude"]
      local o = (V < 0.85) and j or f
      local A = u and u:FindFirstChildOfClass("Humanoid")
      local K = (Y:IsA("BasePart") and (Y["AssemblyLinearVelocity"] or Y["Velocity"])) or Vector3["zero"]
      if K["Magnitude"] < 0.8 and (A and A["MoveDirection"]["Magnitude"] > 0.05) then
        K = A["MoveDirection"] * (A["WalkSpeed"] or 18)
      end
      local g = Vector3["new"](K["X"], K["Y"] * 0.2, K["Z"])
      if d and (g["Magnitude"] > 1 and (g["Magnitude"] < 48 and V > 3)) then
        local j = FF()
        local Y = math["clamp"](j * 0.5, 0, 0.14)
        local F = g * Y
        if F["Magnitude"] > 2.6 then
          F = F["Unit"] * 2.6
        end
        local d = y + F
        if not uF(o, d, e, u) then
          y = d
        end
      end
      local J = y - o
      if J["Magnitude"] < 0.2 then
        J = y - j
      end
      if J["Magnitude"] > 0.05 then
        return J["Unit"]
      end
    end
    return j
  end
  _G["_fAstIsGunAimEnabled"] = function()
    return I["GunAimbot"] == true
  end
  _G["_fAstComputeGunAim"] = gF
  _G["_fAstSuppressGunRecoil"] = oF
  do
    local j = game:GetService("SoundService")
    local u = game:GetService("ContentProvider")
    local Y = "rbxassetid://4817809188"
    local F = "rbxassetid://160432334"
    task["spawn"](function()
      pcall(function()
        local j = Instance["new"]("Sound")
        j["SoundId"] = Y
        local d = Instance["new"]("Sound")
        d["SoundId"] = F
        u:PreloadAsync({ j, d })
        j:Destroy()
        d:Destroy()
      end)
    end)
    local d, e, S, f, y = nil, nil, nil, nil, nil
    local V = {}
    local A = 0
    local function K()
      if d and (d["Parent"] and (e and e["Parent"])) then
        return true
      end
      local j = x()
      if not j then
        return false
      end
      local u = j:FindFirstChild("fAst_GunHitmarker")
      if u then
        pcall(function()
          u:Destroy()
        end)
      end
      d = Instance["new"]("ScreenGui")
      d["Name"] = "fAst_GunHitmarker"
      d["ResetOnSpawn"] = false
      d["IgnoreGuiInset"] = true
      d["DisplayOrder"] = 1005
      d["Parent"] = j
      e = Instance["new"]("Frame")
      e["Name"] = "HitmarkerRoot"
      e["AnchorPoint"] = Vector2["new"](0.5, 0.5)
      e["Position"] = UDim2["fromScale"](0.5, 0.5)
      e["Size"] = UDim2["fromOffset"](64, 64)
      e["BackgroundTransparency"] = 1
      e["Visible"] = false
      e["Parent"] = d
      S = Instance["new"]("UIScale")
      S["Scale"] = 1
      S["Parent"] = e
      V = {}
      local Y = {
        { ["dx"] = -1, ["dy"] = -1, ["rot"] = 45 },
        { ["dx"] = 1, ["dy"] = -1, ["rot"] = 135 },
        { ["dx"] = 1, ["dy"] = 1, ["rot"] = 225 },
        { ["dx"] = -1, ["dy"] = 1, ["rot"] = 315 },
      }
      for j, u in ipairs(Y) do
        local Y = Instance["new"]("Frame")
        Y["Name"] = "Tick" .. j
        Y["AnchorPoint"] = Vector2["new"](0.5, 0.5)
        Y["Position"] = UDim2["new"](0.5, u["dx"] * 11, 0.5, u["dy"] * 11)
        Y["Size"] = UDim2["fromOffset"](15, 3.2)
        Y["Rotation"] = u["rot"]
        Y["BorderSizePixel"] = 0
        Y["BackgroundColor3"] = Color3["fromRGB"](255, 255, 255)
        Y["BackgroundTransparency"] = 0
        Y["Parent"] = e
        local F = Instance["new"]("UICorner")
        F["CornerRadius"] = UDim["new"](1, 0)
        F["Parent"] = Y
        local d = Instance["new"]("UIStroke")
        d["Color"] = Color3["fromRGB"](15, 15, 20)
        d["Thickness"] = 1.4
        d["Transparency"] = 0.15
        d["Parent"] = Y
        table["insert"](V, { ["frame"] = Y, ["stroke"] = d })
      end
      y = Instance["new"]("Frame")
      y["Name"] = "HitRing"
      y["AnchorPoint"] = Vector2["new"](0.5, 0.5)
      y["Position"] = UDim2["fromScale"](0.5, 0.5)
      y["Size"] = UDim2["fromOffset"](14, 14)
      y["BackgroundTransparency"] = 1
      y["Parent"] = e
      local F = Instance["new"]("UICorner")
      F["CornerRadius"] = UDim["new"](1, 0)
      F["Parent"] = y
      local o = Instance["new"]("UIStroke")
      o["Name"] = "RingStroke"
      o["Color"] = Color3["fromRGB"](255, 65, 95)
      o["Thickness"] = 2
      o["Transparency"] = 0.2
      o["Parent"] = y
      f = Instance["new"]("TextLabel")
      f["Name"] = "HitTag"
      f["AnchorPoint"] = Vector2["new"](0.5, 0)
      f["Position"] = UDim2["new"](0.5, 0, 1, -4)
      f["Size"] = UDim2["fromOffset"](130, 20)
      f["BackgroundTransparency"] = 1
      f["Font"] = Enum["Font"]["GothamBlack"]
      f["TextSize"] = 13
      f["TextColor3"] = Color3["fromRGB"](255, 255, 255)
      f["TextStrokeColor3"] = Color3["fromRGB"](0, 0, 0)
      f["TextStrokeTransparency"] = 0.2
      f["Text"] = "HIT!"
      f["Parent"] = e
      return true
    end
    local function g(u)
      pcall(function()
        local d = Instance["new"]("Sound")
        d["Name"] = "fAst_HitSound"
        d["SoundId"] = u and F or Y
        d["Volume"] = u and 1.35 or 1.15
        d["PlaybackSpeed"] = u and 1.04 or 1.1
        d["Parent"] = j
        d:Play()
        local e = false
        local function S()
          if e then
            return
          end
          e = true
          pcall(function()
            d:Destroy()
          end)
        end
        d["Ended"]:Connect(S)
        task["delay"](1.6, S)
      end)
    end
    local function J(j, u, Y)
      if not I["GunHitmarker"] then
        return
      end
      if not Y then
        g(j)
      end
      if not K() then
        return
      end
      A = A + 1
      local F = A
      local d = j and Color3["fromRGB"](255, 45, 75) or Color3["fromRGB"](255, 255, 255)
      local o = j and Color3["fromRGB"](255, 215, 75) or Color3["fromRGB"](255, 255, 255)
      e["Visible"] = true
      S["Scale"] = j and 1.65 or 1.42
      f["Text"] = u or (j and "STUNNED!" or "HIT!")
      f["TextColor3"] = o
      f["TextTransparency"] = 0
      f["TextStrokeTransparency"] = 0.2
      for j, u in ipairs(V) do
        u["frame"]["BackgroundColor3"] = d
        u["frame"]["BackgroundTransparency"] = 0
        u["stroke"]["Transparency"] = 0.12
      end
      local J = y and y:FindFirstChild("RingStroke")
      if y and J then
        y["Size"] = UDim2["fromOffset"](10, 10)
        J["Color"] = d
        J["Transparency"] = 0.1
      end
      if U then
        pcall(function()
          (U:Create(
            S,
            TweenInfo["new"](0.08, Enum["EasingStyle"]["Back"], Enum["EasingDirection"]["Out"]),
            { ["Scale"] = 1 }
          )):Play()
          if y and J then
            (U:Create(
              y,
              TweenInfo["new"](0.24, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["Out"]),
              { ["Size"] = UDim2["fromOffset"](44, 44) }
            )):Play();
            (U:Create(
              J,
              TweenInfo["new"](0.24, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["Out"]),
              { ["Transparency"] = 1 }
            )):Play()
          end
        end)
      end
      task["delay"](0.18, function()
        if A ~= F then
          return
        end
        if U then
          local j = TweenInfo["new"](0.24, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["In"])
          pcall(function()
            for u, Y in ipairs(V) do
              (U:Create(Y["frame"], j, { ["BackgroundTransparency"] = 1 })):Play();
              (U:Create(Y["stroke"], j, { ["Transparency"] = 1 })):Play()
            end
            (U:Create(f, j, { ["TextTransparency"] = 1, ["TextStrokeTransparency"] = 1 })):Play()
          end)
        end
        task["delay"](0.26, function()
          if A == F and e then
            e["Visible"] = false
          end
        end)
      end)
    end
    _G["_fAstTriggerGunHitmarker"] = J
    local n = nil
    local function Z()
      local j = workspace["CurrentCamera"]
      if not j then
        return nil
      end
      if not n or not n["Parent"] or n["Parent"] ~= j then
        local u = j:FindFirstChild("fAst_GunShootVFX")
        if u then
          n = u
        else
          n = Instance["new"]("Folder")
          n["Name"] = "fAst_GunShootVFX"
          n["Parent"] = j
        end
      end
      return n
    end
    local function R(j, u, Y)
      if not I["GunShootVFX"] and not I["GunHitmarker"] then
        return
      end
      if not j or not j["Parent"] then
        return
      end
      local F = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
      if not F then
        return
      end
      if typeof(Y) ~= "Vector3" or Y["Magnitude"] < 0.01 then
        return
      end
      local d = Z()
      local e, S = YF(j, F)
      local f = Y["Unit"]
      local y = S - e
      local V = (y["Magnitude"] > 0.05 and MF(e, y, j, { d })) or MF(S, f * 300, j, { d })
      local A = V and V["Position"] or (S + f * 140)
      local K = false
      local g = false
      local n = nil
      if V and V["Instance"] then
        local j = V["Instance"]:FindFirstAncestorOfClass("Model")
        if j then
          local u = o:GetPlayerFromCharacter(j)
          if (u and t(u)) or j:GetAttribute("MorphedKiller") ~= nil or j:GetAttribute("IsKiller") == true then
            K = true
            n = j
            if V["Instance"]["Name"] == "Head" then
              g = true
            end
          end
        end
      end
      if I["GunHitmarker"] then
        local j = false
        if K then
          j = true
          J(g, g and "HEADSHOT!" or "HIT!", false)
        end
        task["spawn"](function()
          local u = {}
          if n then
            table["insert"](u, n)
          else
            for j, Y in ipairs(o:GetPlayers()) do
              if Y ~= N and (t(Y) and Y["Character"]) then
                table["insert"](u, Y["Character"])
              end
            end
          end
          local Y = {}
          for j, u in ipairs(u) do
            Y[u] = (u:GetAttribute("IsStunned") == true)
          end
          local F = tick()
          while (tick() - F) < 0.45 do
            for u, F in ipairs(u) do
              if F and (F["Parent"] and (not Y[F] and F:GetAttribute("IsStunned") == true)) then
                J(true, "STUNNED!", j)
                return
              end
            end
            task["wait"](0.03)
          end
        end)
      end
      if not I["GunShootVFX"] or not d then
        return
      end
      local R = ((A - S))["Magnitude"]
      if R < 0.2 then
        return
      end
      local G = K and Color3["fromRGB"](255, 45, 85) or Color3["fromRGB"](45, 225, 255)
      local c = K and Color3["fromRGB"](255, 210, 80) or Color3["fromRGB"](160, 120, 255)
      local D = Color3["fromRGB"](255, 255, 255)
      local x = CFrame["lookAt"](S, A) * CFrame["new"](0, 0, -R * 0.5)
      local s = Instance["new"]("Part")
      s["Name"] = "fAst_BeamCore"
      s["Anchored"] = true
      s["CanCollide"] = false
      s["CanQuery"] = false
      s["CanTouch"] = false
      s["CastShadow"] = false
      s["Material"] = Enum["Material"]["Neon"]
      s["Color"] = D
      s["Transparency"] = 0.05
      s["Size"] = Vector3["new"](0.14, 0.14, R)
      s["CFrame"] = x
      s["Parent"] = d
      local L = Instance["new"]("Part")
      L["Name"] = "fAst_BeamOuter"
      L["Anchored"] = true
      L["CanCollide"] = false
      L["CanQuery"] = false
      L["CanTouch"] = false
      L["CastShadow"] = false
      L["Material"] = Enum["Material"]["Neon"]
      L["Color"] = G
      L["Transparency"] = 0.32
      L["Size"] = Vector3["new"](0.42, 0.42, R)
      L["CFrame"] = x
      L["Parent"] = d
      local h = Instance["new"]("Part")
      h["Name"] = "fAst_MuzzleRing"
      h["Shape"] = Enum["PartType"]["Cylinder"]
      h["Anchored"] = true
      h["CanCollide"] = false
      h["CanQuery"] = false
      h["CanTouch"] = false
      h["CastShadow"] = false
      h["Material"] = Enum["Material"]["Neon"]
      h["Color"] = c
      h["Transparency"] = 0.15
      h["Size"] = Vector3["new"](0.08, 0.5, 0.5)
      h["CFrame"] = CFrame["lookAt"](S, A) * CFrame["Angles"](0, math["pi"] * 0.5, 0)
      h["Parent"] = d
      local W = Instance["new"]("PointLight")
      W["Color"] = G
      W["Range"] = 16
      W["Brightness"] = 4
      W["Parent"] = h
      local v = Instance["new"]("Part")
      v["Name"] = "fAst_HitRing"
      v["Shape"] = Enum["PartType"]["Ball"]
      v["Anchored"] = true
      v["CanCollide"] = false
      v["CanQuery"] = false
      v["CanTouch"] = false
      v["CastShadow"] = false
      v["Material"] = Enum["Material"]["Neon"]
      v["Color"] = G
      v["Transparency"] = 0.12
      v["Size"] = Vector3["new"](0.6, 0.6, 0.6)
      v["CFrame"] = CFrame["new"](A)
      v["Parent"] = d
      local E = {}
      for j = 1, 8, 1 do
        local u = Instance["new"]("Part")
        u["Name"] = "fAst_Spark"
        u["Anchored"] = true
        u["CanCollide"] = false
        u["CanQuery"] = false
        u["CanTouch"] = false
        u["CastShadow"] = false
        u["Material"] = Enum["Material"]["Neon"]
        u["Color"] = (j % 2 == 0) and c or G
        u["Transparency"] = 0.05
        u["Size"] = Vector3["new"](0.11, 0.11, 0.95)
        local Y = (math["random"]() * 2 - 1)
        local F = (math["random"]() * 1.4 - 0.3)
        local e = (math["random"]() * 2 - 1)
        local S = Vector3["new"](Y, F, e)
        if S["Magnitude"] < 0.05 then
          S = Vector3["new"](0, 1, 0)
        else
          S = S["Unit"]
        end
        u["CFrame"] = CFrame["lookAt"](A, A + S)
        u["Parent"] = d
        table["insert"](E, { ["part"] = u, ["targetCF"] = CFrame["lookAt"](A + S * (K and 4.2 or 2.8), A + S * 8) })
      end
      if U then
        local j = TweenInfo["new"](0.32, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["Out"])
        local u = TweenInfo["new"](0.36, Enum["EasingStyle"]["Quint"], Enum["EasingDirection"]["Out"])
        pcall(function()
          (U:Create(s, j, { ["Transparency"] = 1, ["Size"] = Vector3["new"](0.02, 0.02, R) })):Play();
          (U:Create(L, j, { ["Transparency"] = 1, ["Size"] = Vector3["new"](0.85, 0.85, R) })):Play();
          (U:Create(h, u, { ["Transparency"] = 1, ["Size"] = Vector3["new"](0.04, 2.8, 2.8) })):Play();
          (U:Create(W, j, { ["Brightness"] = 0, ["Range"] = 0 })):Play();
          (U:Create(
            v,
            u,
            { ["Transparency"] = 1, ["Size"] = K and Vector3["new"](5.2, 5.2, 5.2) or Vector3["new"](3.2, 3.2, 3.2) }
          )):Play()
          for j, Y in ipairs(E) do
            (U:Create(
              Y["part"],
              u,
              { ["CFrame"] = Y["targetCF"], ["Transparency"] = 1, ["Size"] = Vector3["new"](0.03, 0.03, 0.25) }
            )):Play()
          end
        end)
      end
      task["delay"](0.4, function()
        pcall(function()
          s:Destroy()
        end)
        pcall(function()
          L:Destroy()
        end)
        pcall(function()
          h:Destroy()
        end)
        pcall(function()
          v:Destroy()
        end)
        for j, u in ipairs(E) do
          pcall(function()
            u["part"]:Destroy()
          end)
        end
      end)
    end
    _G["_fAstSpawnGunVFX"] = R
  end
  do
    local j = nil
    task["spawn"](function()
      task["wait"](1)
      pcall(function()
        local j = game:GetService("ContentProvider")
        local u = Instance["new"]("ImageLabel")
        u["Image"] = "rbxassetid://1084991215"
        j:PreloadAsync({ u })
        u:Destroy()
      end)
    end)
    local u = 0
    local Y = 0
    local function F()
      local u = workspace["CurrentCamera"]
      local Y = u or workspace
      local F = workspace:FindFirstChild("fAst_ParryVFX")
      if F then
        pcall(function()
          F:Destroy()
        end)
      end
      if not j or not j["Parent"] or j["Parent"] ~= Y then
        local u = Y:FindFirstChild("fAst_ParryVFX")
        if u then
          j = u
        else
          j = Instance["new"]("Folder")
          j["Name"] = "fAst_ParryVFX"
          j["Parent"] = Y
        end
      end
      return j
    end
    local function d(j, u, Y, F, d, e, S)
      local f = Instance["new"]("Part")
      f["Name"] = u
      if Y then
        f["Shape"] = Y
      end
      f["Anchored"] = true
      f["CanCollide"] = false
      f["CanQuery"] = false
      f["CanTouch"] = false
      f["CastShadow"] = false
      f["Material"] = Enum["Material"]["Neon"]
      f["Color"] = F
      f["Transparency"] = d
      f["Size"] = e
      f["CFrame"] = S
      f["Parent"] = j
      return f
    end
    local e, S, f, y = nil, nil, nil, nil
    local V = 0
    local function o()
      if _G["_fAstStreamModeActive"] then
        return
      end
      local j = x()
      if not j then
        return
      end
      if not e or not e["Parent"] then
        local u = j:FindFirstChild("fAst_ParryBanner")
        if u then
          pcall(function()
            u:Destroy()
          end)
        end
        e = Instance["new"]("ScreenGui")
        e["Name"] = "fAst_ParryBanner"
        e["ResetOnSpawn"] = false
        e["IgnoreGuiInset"] = true
        e["DisplayOrder"] = 1006
        e["Parent"] = j
        y = Instance["new"]("Frame")
        y["Name"] = "ImpactFlash"
        y["Size"] = UDim2["fromScale"](1, 1)
        y["BackgroundColor3"] = Color3["fromRGB"](165, 240, 255)
        y["BackgroundTransparency"] = 1
        y["BorderSizePixel"] = 0
        y["ZIndex"] = 1
        y["Parent"] = e
        S = Instance["new"]("TextLabel")
        S["Name"] = "Banner"
        S["AnchorPoint"] = Vector2["new"](0.5, 0.5)
        S["Position"] = UDim2["new"](0.5, 0, 0.36, 0)
        S["Size"] = UDim2["fromOffset"](360, 44)
        S["BackgroundTransparency"] = 1
        S["Font"] = Enum["Font"]["GothamBlack"]
        S["TextSize"] = 26
        S["Text"] = "⚡ PERFECT PARRY! ⚡"
        S["TextColor3"] = Color3["fromRGB"](235, 252, 255)
        S["TextStrokeColor3"] = Color3["fromRGB"](0, 175, 255)
        S["TextStrokeTransparency"] = 0.05
        S["ZIndex"] = 2
        S["Visible"] = false
        S["Parent"] = e
        f = Instance["new"]("UIScale")
        f["Scale"] = 1
        f["Parent"] = S
      end
      V = V + 1
      local u = V
      S["Visible"] = true
      S["TextTransparency"] = 0
      S["TextStrokeTransparency"] = 0.1
      local Y = a()
      S["Position"] = UDim2["new"](0.5, 0, Y and 0.3 or 0.39, 0)
      f["Scale"] = Y and 1.12 or 1.65
      if y then
        y["BackgroundTransparency"] = Y and 0.88 or 0.8
      end
      if U then
        pcall(function()
          if y then
            (U:Create(
              y,
              TweenInfo["new"](0.22, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["Out"]),
              { ["BackgroundTransparency"] = 1 }
            )):Play()
          end
          (U:Create(
            f,
            TweenInfo["new"](0.16, Enum["EasingStyle"]["Back"], Enum["EasingDirection"]["Out"]),
            { ["Scale"] = Y and 0.78 or 1 }
          )):Play();
          (U:Create(
            S,
            TweenInfo["new"](0.5, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["Out"]),
            { ["Position"] = UDim2["new"](0.5, 0, Y and 0.25 or 0.33, 0) }
          )):Play()
        end)
      end
      task["delay"](0.48, function()
        if V ~= u then
          return
        end
        if U then
          pcall(function()
            (U:Create(
              S,
              TweenInfo["new"](0.3, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["In"]),
              { ["TextTransparency"] = 1, ["TextStrokeTransparency"] = 1 }
            )):Play()
          end)
        end
        task["delay"](0.32, function()
          if V == u and S then
            S["Visible"] = false
          end
        end)
      end)
    end
    local function A() end
    local function K(j, u, Y, F, e, S, f, y, V)
      local o = TweenInfo["new"](V, Enum["EasingStyle"]["Quint"], Enum["EasingDirection"]["Out"])
      local A = (math["pi"] * 2) / S
      local K = math["max"](0.25, ((2 * F) * math["sin"](A * 0.5)) * 1.08)
      local g = math["max"](0.4, ((2 * e) * math["sin"](A * 0.5)) * 1.08)
      for S = 1, S, 1 do
        local V = (S - 1) * A
        local J = (Y * CFrame["Angles"](0, 0, V)) * CFrame["new"](0, F, 0)
        local n = (Y * CFrame["Angles"](0, 0, V)) * CFrame["new"](0, e, 0)
        local Z = d(j, "fAst_ParryRingSeg", nil, y, 0.06, Vector3["new"](K, f, f), J)
        table["insert"](u, Z)
        if U then
          pcall(function()
            (U:Create(Z, o, { ["CFrame"] = n, ["Size"] = Vector3["new"](g, f * 0.25, f * 0.25), ["Transparency"] = 1 })):Play()
          end)
        end
      end
    end
    local function g(j, u)
      if not j then
        return
      end
      local Y = {}
      local function F(j)
        if not j then
          return
        end
        for j, u in ipairs(j:GetChildren()) do
          local F = u["Name"]:lower()
          if
            (u:IsA("Tool") or u:IsA("Model"))
            and (
              F:find("parry")
              or F:find("dagger")
              or F:find("scythe")
              or F:find("enten")
              or F:find("shield")
              or F:find("blade")
              or F:find("knife")
            )
          then
            table["insert"](Y, u)
          end
        end
      end
      F(j)
      local d = workspace["CurrentCamera"]
      if d then
        F(d)
        for j, u in ipairs(d:GetChildren()) do
          if u:IsA("Model") and (u["Name"]:lower()):find("view") then
            F(u)
          end
        end
      end
      local e = ColorSequence["new"]({
        ColorSequenceKeypoint["new"](0, Color3["fromRGB"](255, 255, 255)),
        ColorSequenceKeypoint["new"](0.28, Color3["fromRGB"](0, 245, 255)),
        ColorSequenceKeypoint["new"](0.65, Color3["fromRGB"](195, 70, 255)),
        ColorSequenceKeypoint["new"](1, Color3["fromRGB"](255, 65, 195)),
      })
      local S = ColorSequence["new"]({
        ColorSequenceKeypoint["new"](0, Color3["fromRGB"](255, 255, 255)),
        ColorSequenceKeypoint["new"](0.22, Color3["fromRGB"](255, 225, 65)),
        ColorSequenceKeypoint["new"](0.55, Color3["fromRGB"](0, 248, 255)),
        ColorSequenceKeypoint["new"](0.82, Color3["fromRGB"](220, 65, 255)),
        ColorSequenceKeypoint["new"](1, Color3["fromRGB"](255, 60, 140)),
      })
      local f = u and S or e
      local y = u and 0.95 or 0.55
      for j, Y in ipairs(Y) do
        pcall(function()
          local j = Y:FindFirstChild("fAst_DaggerGlowHL")
          if j then
            pcall(function()
              j:Destroy()
            end)
          end
          local F = Y:FindFirstChild("Blade") or Y:FindFirstChild("Handle")
          if not (F and F:IsA("BasePart")) then
            F = nil
            for j, u in ipairs(Y:QueryDescendants("BasePart")) do
              if u:IsA("BasePart") then
                local j = u["Name"]:lower()
                if not (j:find("arm") or j:find("leg") or j:find("torso") or j:find("head") or j:find("root")) then
                  F = u
                  if j:find("blade") or j:find("dagger") or j:find("knife") or j:find("sword") or j:find("mesh") then
                    break
                  end
                end
              end
            end
          end
          if F and F:IsA("BasePart") then
            local j = F:FindFirstChild("fAst_BladeTop")
            local Y = F:FindFirstChild("fAst_BladeBot")
            local d = math["max"](0.65, math["max"](F["Size"]["X"], F["Size"]["Y"], F["Size"]["Z"]) * 0.55)
            if not j then
              j = Instance["new"]("Attachment")
              j["Name"] = "fAst_BladeTop"
              j["Position"] = Vector3["new"](0, d, 0)
              j["Parent"] = F
            end
            if not Y then
              Y = Instance["new"]("Attachment")
              Y["Name"] = "fAst_BladeBot"
              Y["Position"] = Vector3["new"](0, -d * 0.65, 0)
              Y["Parent"] = F
            end
            local e = F:FindFirstChild("fAst_BladePrismaticTrail")
            if not e then
              e = Instance["new"]("Trail")
              e["Name"] = "fAst_BladePrismaticTrail"
              e["Attachment0"] = j
              e["Attachment1"] = Y
              e["LightEmission"] = 1
              e["LightInfluence"] = 0
              e["FaceCamera"] = false
              e["MinLength"] = 0.04
              e["Transparency"] = NumberSequence["new"]({
                NumberSequenceKeypoint["new"](0, 0),
                NumberSequenceKeypoint["new"](0.45, 0.18),
                NumberSequenceKeypoint["new"](1, 1),
              })
              e["WidthScale"] = NumberSequence["new"]({
                NumberSequenceKeypoint["new"](0, 1.25),
                NumberSequenceKeypoint["new"](0.5, 0.9),
                NumberSequenceKeypoint["new"](1, 0.1),
              })
              e["Parent"] = F
            end
            e["Color"] = f
            e["Lifetime"] = u and 0.42 or 0.28
            e["Enabled"] = true
            local S = F:FindFirstChild("fAst_BladeSparks")
            if not S then
              S = Instance["new"]("ParticleEmitter")
              S["Name"] = "fAst_BladeSparks"
              S["LightEmission"] = 1
              S["LightInfluence"] = 0
              S["Texture"] = "rbxassetid://243098098"
              S["Lifetime"] = NumberRange["new"](0.28, 0.52)
              S["Speed"] = NumberRange["new"](4, 11)
              S["SpreadAngle"] = Vector2["new"](180, 180)
              S["Drag"] = 4
              S["Size"] = NumberSequence["new"]({
                NumberSequenceKeypoint["new"](0, 0.55),
                NumberSequenceKeypoint["new"](0.4, 0.35),
                NumberSequenceKeypoint["new"](1, 0),
              })
              S["Transparency"] = NumberSequence["new"]({
                NumberSequenceKeypoint["new"](0, 0),
                NumberSequenceKeypoint["new"](0.7, 0.2),
                NumberSequenceKeypoint["new"](1, 1),
              })
              S["Rate"] = 0
              S["Parent"] = F
            end
            S["Color"] = f
            S:Emit(u and 12 or 6)
            local V = tick()
            F:SetAttribute("_fAstParryGlowStamp", V)
            task["delay"](y, function()
              pcall(function()
                if F and (F["Parent"] and F:GetAttribute("_fAstParryGlowStamp") == V) then
                  if e and e["Parent"] then
                    e["Enabled"] = false
                  end
                end
              end)
            end)
          end
        end)
      end
    end
    local function n(j, e)
      if not I["ParryVFX"] then
        return
      end
      local S = j or N["Character"]
      if not S or not S["Parent"] then
        return
      end
      local f = S:FindFirstChild("HumanoidRootPart") or S["PrimaryPart"]
      if not f then
        return
      end
      local y = tick()
      if e then
        if (y - Y) < 0.25 then
          return
        end
        Y = y
      else
        if (y - u) < 0.22 then
          return
        end
        u = y
      end
      task["defer"](pcall, g, S, e)
      local V = F()
      if not V then
        return
      end
      local K = f["CFrame"] * CFrame["new"](0, 0.45, -1.5)
      local J = CFrame["new"](f["Position"] - Vector3["new"](0, 2.7, 0))
      local n = K["Position"]
      local Z = {}
      local R = Color3["fromRGB"](245, 253, 255)
      local G = Color3["fromRGB"](0, 240, 255)
      local c = Color3["fromRGB"](65, 165, 255)
      local function D(j, u, Y, F, e, S, f, y, o)
        local A = u - j
        local K = A["Magnitude"]
        if K < 0.2 then
          return
        end
        local g = A["Unit"]
        local J = math["abs"](g["Y"]) > 0.92 and Vector3["new"](1, 0, 0) or Vector3["new"](0, 1, 0)
        local n = (g:Cross(J))["Unit"]
        local R = (n:Cross(g))["Unit"]
        local N = { j }
        for d = 1, Y - 1, 1 do
          local e = d / Y
          local S = j:Lerp(u, e)
          local f = F * (1 - math["abs"](e - 0.5) * 1.1)
          local y = (math["random"]() * 2 - 1) * f
          local V = (math["random"]() * 2 - 1) * f
          table["insert"](N, (S + n * y) + R * V)
        end
        table["insert"](N, u)
        local G = {}
        for j = 1, #N - 1, 1 do
          local u, Y = N[j], N[j + 1]
          local F = Y - u
          local y = F["Magnitude"]
          if y > 0.05 then
            local F = (u + Y) * 0.5
            local o = CFrame["lookAt"](F, Y)
            local A = 1 - ((j - 1) / #N) * 0.45
            local K = e * A
            local g = (j % 2 == 1) and S or f
            local J = d(V, "fAst_BoltSeg", nil, g, 0, Vector3["new"](K, K, y + 0.08), o)
            table["insert"](Z, J)
            table["insert"](G, { ["part"] = J, ["baseSize"] = J["Size"] })
          end
        end
        if o and #N >= 4 then
          local j = math["random"](2, #N - 2)
          local u = N[j]
          local Y = (((g + n * (math["random"]() * 1.4 - 0.7)) + R * (math["random"]() * 1.4 - 0.7)))["Unit"]
          local d = u + Y * (K * (0.38 + math["random"]() * 0.25))
          D(u, d, 3, F * 0.55, e * 0.58, f, S, y * 0.85, false)
        end
        task["spawn"](function()
          task["wait"](0.035)
          for j, u in ipairs(G) do
            if u["part"]["Parent"] then
              u["part"]["Transparency"] = 0.55
            end
          end
          task["wait"](0.03)
          for j, u in ipairs(G) do
            if u["part"]["Parent"] then
              u["part"]["Transparency"] = 0.05
            end
          end
          if U then
            local j = math["max"](0.12, y - 0.07)
            local u = TweenInfo["new"](j, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["Out"])
            for j, Y in ipairs(G) do
              if Y["part"]["Parent"] then
                pcall(function()
                  (U:Create(
                    Y["part"],
                    u,
                    { ["Transparency"] = 1, ["Size"] = Vector3["new"](0.02, 0.02, Y["baseSize"]["Z"]) }
                  )):Play()
                end)
              end
            end
          end
        end)
      end
      local function x(j, u, Y, F, e, S, f)
        local y = TweenInfo["new"](f, Enum["EasingStyle"]["Quint"], Enum["EasingDirection"]["Out"])
        local o = (math["pi"] * 2) / F
        local A = math["max"](0.2, ((2 * u) * math["sin"](o * 0.5)) * 1.12)
        local K = math["max"](0.35, ((2 * Y) * math["sin"](o * 0.5)) * 1.12)
        for F = 1, F, 1 do
          local f = (F - 1) * o
          local g = (j * CFrame["Angles"](0, f, 0)) * CFrame["new"](0, 0, -u)
          local J = (j * CFrame["Angles"](0, f, 0)) * CFrame["new"](0, 0, -Y)
          local n = d(V, "fAst_ShockSeg", nil, S, 0.05, Vector3["new"](A, e, e * 1.2), g)
          table["insert"](Z, n)
          if U then
            pcall(function()
              (U:Create(
                n,
                y,
                { ["CFrame"] = J, ["Size"] = Vector3["new"](K, e * 0.25, e * 0.35), ["Transparency"] = 1 }
              )):Play()
            end)
          end
        end
      end
      local function s(j, u, Y, F, S, f)
        local y =
          d(V, "fAst_ParryGlowAnchor", Enum["PartType"]["Ball"], u, 1, Vector3["new"](0.2, 0.2, 0.2), CFrame["new"](j))
        table["insert"](Z, y)
        local o = Instance["new"]("PointLight")
        o["Color"] = u
        o["Brightness"] = e and 6 or 3
        o["Range"] = e and 22 or 12
        o["Parent"] = y
        if U then
          pcall(function()
            (U:Create(
              o,
              TweenInfo["new"](f, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["Out"]),
              { ["Brightness"] = 0, ["Range"] = 2 }
            )):Play()
          end)
        end
        local A = Instance["new"]("BillboardGui")
        A["Name"] = "fAst_ParryGlowBB"
        A["Size"] = UDim2["fromScale"](F, F)
        A["AlwaysOnTop"] = false
        A["LightInfluence"] = 0
        A["Parent"] = y
        local K = Instance["new"]("ImageLabel")
        K["BackgroundTransparency"] = 1
        K["Size"] = UDim2["fromScale"](1, 1)
        K["AnchorPoint"] = Vector2["new"](0.5, 0.5)
        K["Position"] = UDim2["fromScale"](0.5, 0.5)
        K["Image"] = "rbxassetid://1084991215"
        K["ImageColor3"] = u
        K["ImageTransparency"] = 0.05
        K["Parent"] = A
        local g = Instance["new"]("ImageLabel")
        g["BackgroundTransparency"] = 1
        g["Size"] = UDim2["fromScale"](0.6, 0.6)
        g["AnchorPoint"] = Vector2["new"](0.5, 0.5)
        g["Position"] = UDim2["fromScale"](0.5, 0.5)
        g["Image"] = "rbxassetid://1084991215"
        g["ImageColor3"] = Y
        g["ImageTransparency"] = 0
        g["Parent"] = A
        if U then
          local j = TweenInfo["new"](f, Enum["EasingStyle"]["Quint"], Enum["EasingDirection"]["Out"])
          pcall(function()
            (U:Create(A, j, { ["Size"] = UDim2["fromScale"](S, S) })):Play();
            (U:Create(K, j, { ["ImageTransparency"] = 1, ["Rotation"] = 75 })):Play();
            (U:Create(g, j, { ["ImageTransparency"] = 1, ["Rotation"] = -60 })):Play()
          end)
        end
      end
      local L = a()
      if e then
        o()
        A()
        s(n, G, R, 2.8, 9.5, 0.45)
        local j =
          d(V, "fAst_ParryCore", Enum["PartType"]["Ball"], R, 0, Vector3["new"](1.1, 1.1, 1.1), CFrame["new"](n))
        table["insert"](Z, j)
        if U then
          pcall(function()
            (U:Create(
              j,
              TweenInfo["new"](0.32, Enum["EasingStyle"]["Quad"], Enum["EasingDirection"]["Out"]),
              { ["Size"] = Vector3["new"](4.2, 4.2, 4.2), ["Transparency"] = 1 }
            )):Play()
          end)
        end
        local u = L and 5 or 8
        local Y = L and 4 or 5
        for j = 1, u, 1 do
          local F = ((j / u) * math["pi"]) * 2 + (math["random"]() * 0.35 - 0.17)
          local d = (j % 3 == 0) and (0.45 + math["random"]() * 0.4)
            or (j % 3 == 1 and (-0.25 + math["random"]() * 0.35) or (0.05 + math["random"]() * 0.25))
          local e = (Vector3["new"](math["cos"](F), d, math["sin"](F)))["Unit"]
          local S = 8.5 + math["random"]() * 4.5
          local f = n + e * S
          D(n, f, Y, 1.15, 0.22, R, (j % 2 == 0) and G or c, 0.42, (not L) or (j % 2 == 1))
        end
        x(J, 1.5, 11, L and 10 or 16, 0.2, G, 0.48)
        task["delay"](0.05, function()
          x(J * CFrame["new"](0, 0.12, 0), 1, 7.6, L and 6 or 12, 0.14, R, 0.38)
        end)
        local F = L and 5 or 8
        for j = 1, F, 1 do
          local u = ((j / F) * math["pi"]) * 2 + (math["random"]() * 0.3)
          local Y = (math["random"]() * 1.1 - 0.25)
          local e = (Vector3["new"](math["cos"](u), Y, math["sin"](u)))["Unit"]
          local S = d(
            V,
            "fAst_ParrySpark",
            nil,
            (j % 2 == 0) and R or G,
            0,
            Vector3["new"](0.1, 0.1, 1.6),
            CFrame["lookAt"](n, n + e)
          )
          table["insert"](Z, S)
          local f = n + e * (7 + math["random"]() * 3)
          if U then
            pcall(function()
              (U:Create(S, TweenInfo["new"](0.42, Enum["EasingStyle"]["Quint"], Enum["EasingDirection"]["Out"]), {
                ["CFrame"] = CFrame["lookAt"](f, f + e),
                ["Size"] = Vector3["new"](0.02, 0.02, 0.2),
                ["Transparency"] = 1,
              })):Play()
            end)
          end
        end
        task["delay"](0.68, function()
          for j, B in ipairs(Z) do
            pcall(function()
              B:Destroy()
            end)
          end
        end)
      else
        s(n, G, R, 1.6, 4.8, 0.34)
        x(J, 1.1, 5.2, L and 8 or 12, 0.14, G, 0.36)
        local j = L and 3 or 4
        for u = 1, j, 1 do
          local Y = ((u / j) * math["pi"]) * 2 + (math["random"]() * 0.4)
          local F = (Vector3["new"](math["cos"](Y), 0.15 + math["random"]() * 0.35, math["sin"](Y)))["Unit"]
          local d = n + F * (3.6 + math["random"]() * 1.6)
          D(n, d, 4, 0.65, 0.13, R, G, 0.28, false)
        end
        task["delay"](0.48, function()
          for j, B in ipairs(Z) do
            pcall(function()
              B:Destroy()
            end)
          end
        end)
      end
    end
    _G["_fAstSpawnParryVFX"] = n
    local function Z(j)
      if not j then
        return
      end
      pcall(function()
        local u = (j:GetAttributeChangedSignal("Parry")):Connect(function()
          if I["ParryVFX"] and j:GetAttribute("Parry") == true then
            task["defer"](pcall, n, j, false)
          end
        end)
        table["insert"](c, u)
        local Y = (j:GetAttributeChangedSignal("Parrying")):Connect(function()
          if I["ParryVFX"] and j:GetAttribute("Parrying") == true then
            task["defer"](pcall, n, j, false)
          end
        end)
        table["insert"](c, Y)
        local F = tonumber(j:GetAttribute("ParryLands")) or 0
        local d = (j:GetAttributeChangedSignal("ParryLands")):Connect(function()
          local u = tonumber(j:GetAttribute("ParryLands")) or 0
          if u > F then
            F = u
            if I["ParryVFX"] then
              task["spawn"](pcall, n, j, true)
            end
          else
            F = u
          end
        end)
        table["insert"](c, d)
      end)
    end
    if N["Character"] then
      Z(N["Character"])
    end
    table["insert"](c, N["CharacterAdded"]:Connect(Z))
    task["spawn"](function()
      pcall(function()
        local j = game:GetService("ContentProvider")
        if j then
          local u = Instance["new"]("ImageLabel")
          u["Image"] = "rbxassetid://1084991215"
          local Y = Instance["new"]("ImageLabel")
          Y["Image"] = "rbxassetid://243098098"
          j:PreloadAsync({ u, Y })
          u:Destroy()
          Y:Destroy()
        end
      end)
    end)
    task["spawn"](function()
      pcall(function()
        local j = J:WaitForChild("Remotes", 15)
        local u = j and j:WaitForChild("Items", 15)
        local Y = u and u:WaitForChild("Parrying Dagger", 15)
        local F = Y and Y:WaitForChild("parryResult", 15)
        if F and F:IsA("RemoteEvent") then
          local j = F["OnClientEvent"]:Connect(function(j, u, Y, F, d)
            if not I["ParryVFX"] or F == true then
              return
            end
            local e = N["Character"]
            local S = (j == true) or (type(j) == "table" and j["success"] == true)
            if d == nil or d == e then
              if S then
                task["spawn"](pcall, n, e, true)
              end
            end
          end)
          table["insert"](c, j)
        end
      end)
    end)
  end
  _G["_fAstTofFxHooked"] = false
  local function JF()
    if _G["_fAstTofFxHooked"] then
      return
    end
    pcall(function()
      local j = J:FindFirstChild("Modules")
        and (
          J["Modules"]:FindFirstChild("Items")
          and (
            J["Modules"]["Items"]:FindFirstChild("TwistOfFate")
            and J["Modules"]["Items"]["TwistOfFate"]:FindFirstChild("TwistoffateEffects")
          )
        )
      if j then
        local u = require(j)
        if u and type(u["aimDirection"]) == "function" then
          u["_fAstOrigAimDir"] = u["_fAstOrigAimDir"] or u["aimDirection"]
          local j = u["_fAstOrigAimDir"]
          u["_fAstAimHooked"] = true
          u["aimDirection"] = function(u, Y, ...)
            local F = j(u, Y, ...)
            local d = o["LocalPlayer"]
            if d and u == d["Character"] then
              if type(_G["_fAstSuppressGunRecoil"]) == "function" then
                pcall(_G["_fAstSuppressGunRecoil"])
              end
              if
                type(_G["_fAstIsGunAimEnabled"]) == "function"
                and (_G["_fAstIsGunAimEnabled"]() and type(_G["_fAstComputeGunAim"]) == "function")
              then
                local j, u = pcall(_G["_fAstComputeGunAim"], F)
                if j and (typeof(u) == "Vector3" and (u["Magnitude"] > 0.01 and u == u)) then
                  return u
                end
              end
            end
            return F
          end
          if type(u["own"]) == "function" then
            u["_fAstOrigOwn"] = u["_fAstOrigOwn"] or u["own"]
            local j = u["_fAstOrigOwn"]
            u["own"] = function(u, Y, F, ...)
              local d = o["LocalPlayer"]
              if d and u == d["Character"] then
                if type(_G["_fAstSuppressGunRecoil"]) == "function" then
                  pcall(_G["_fAstSuppressGunRecoil"])
                end
                if type(_G["_fAstSpawnGunVFX"]) == "function" then
                  task["spawn"](pcall, _G["_fAstSpawnGunVFX"], u, Y, F)
                end
                if type(_G["_fAstOnTofShotFired"]) == "function" then
                  pcall(_G["_fAstOnTofShotFired"])
                end
              end
              return j(u, Y, F, ...)
            end
          end
          _G["_fAstTofFxHooked"] = true
        end
      end
    end)
  end
  _G["_fAstEnsureTofFxHook"] = JF
  if I["GunAimbot"] then
    JF()
  end
  local UF = nil
  local nF = nil
  local ZF = false
  local function RF()
    if ZF then
      return
    end
    ZF = true
    pcall(function()
      local j = J:FindFirstChild("Modules")
      local u = j and j:FindFirstChild("World")
      local Y = u and u:FindFirstChild("ProjectileVisualsClient")
      if Y then
        local j = require(Y)
        nF = j
        if j and type(j["predict"]) == "function" then
          _G["_fAstSpearPredictCb"] = function(j, u, Y, F, d, e, S, f, ...)
            local y = not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("VeilSpearSilentAim"))
            local V = not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("KillerAutoSkill"))
            if
              u == N["Character"]
              and (
                ((I["VeilSpearSilentAim"] and y) or (V and tick() <= (_G["_fAstAutoSkillVeilUntil"] or 0)))
                and type(UF) == "function"
              )
            then
              local j = _G["_fAstLastSpearThrow"]
              if type(j) == "table" and (j["seq"] == Y and typeof(j["dir"]) == "Vector3") then
                d = j["dir"]
              else
                local j = (type(e) == "number") and math["clamp"](e * 165, 1, 165) or 165
                local u, Y = pcall(UF, F, d, j)
                if u and (typeof(Y) == "Vector3" and (Y["Magnitude"] > 0.01 and Y == Y)) then
                  d = Y
                end
              end
            end
            return j(u, Y, F, d, e, S, f, ...)
          end
          if not j["_fAstSpearPredictHooked"] then
            j["_fAstSpearPredictHooked"] = true
            local u = j["predict"]
            j["_fAstOrigPredict"] = u
            j["predict"] = function(j, Y, F, d, e, S, f, ...)
              local y = _G["_fAstSpearPredictCb"]
              if type(y) == "function" then
                return y(u, j, Y, F, d, e, S, f, ...)
              end
              return u(j, Y, F, d, e, S, f, ...)
            end
          end
        end
      end
    end)
  end
  local NF = false
  local function GF()
    if NF then
      return
    end
    NF = true
    pcall(function()
      local j = J:FindFirstChild("Modules")
      local u = j
        and (
          j:FindFirstChild("Killers")
          and (j["Killers"]:FindFirstChild("Cure") and j["Killers"]["Cure"]:FindFirstChild("Visuals"))
        )
      if u and u:IsA("ModuleScript") then
        local j = require(u)
        if j and type(j["predict"]) == "function" then
          _G["_fAstFlaskPredictCb"] = function(j, u, Y, F, d, e, ...)
            if
              I["CureFlaskAimbot"]
              and (
                not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("CureFlaskAimbot"))
                and (typeof(F) == "Vector3" and type(_G["_fAstComputeSilentFlaskDir"]) == "function")
              )
            then
              local j = typeof(Y) == "Vector3" and Y
                or (workspace["CurrentCamera"] and workspace["CurrentCamera"]["CFrame"]["Position"])
              if j then
                local Y, d = pcall(_G["_fAstComputeSilentFlaskDir"], j)
                if Y and (typeof(d) == "Vector3" and (d["Magnitude"] > 0.01 and d == d)) then
                  F = d["Unit"]
                  _G["_fAstLastFlaskThrow"] = { ["seq"] = u, ["dir"] = F, ["at"] = tick() }
                end
              end
            end
            return j(u, Y, F, d, e, ...)
          end
          if not j["_fAstFlaskPredictHooked"] then
            j["_fAstFlaskPredictHooked"] = true
            local u = j["predict"]
            j["_fAstOrigPredict"] = u
            j["predict"] = function(j, Y, F, d, e, ...)
              local S = _G["_fAstFlaskPredictCb"]
              if type(S) == "function" then
                return S(u, j, Y, F, d, e, ...)
              end
              return u(j, Y, F, d, e, ...)
            end
          end
        end
      end
    end)
  end
  local cF = false
  local function DF()
    if cF then
      return
    end
    cF = true
    task["spawn"](function()
      pcall(function()
        local j = J:FindFirstChild("Modules")
        local u = j
          and (
            j:FindFirstChild("Killers")
            and (j["Killers"]:FindFirstChild("Butcher") and j["Killers"]["Butcher"]:FindFirstChild("Visuals"))
          )
        if u and u:IsA("ModuleScript") then
          local j = require(u)
          if j and type(j["predictThrow"]) == "function" then
            _G["_fAstChainPredictCb"] = function(j, u, ...)
              local Y = nil
              if
                I["ButcherChainAimbot"]
                and (
                  not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("ButcherChainAimbot"))
                  and (typeof(u) == "Vector3" and type(_G["_fAstComputeSilentChainDir"]) == "function")
                )
              then
                local j, F = pcall(_G["_fAstComputeSilentChainDir"], u)
                if j and (typeof(F) == "Vector3" and (F["Magnitude"] > 0.01 and F == F)) then
                  Y = F["Unit"]
                  u = Y
                end
              end
              local F, d = j(u, ...)
              if Y then
                _G["_fAstLastChainThrow"] = { ["seq"] = F, ["dir"] = Y, ["at"] = tick() }
              end
              return F, d
            end
            if not j["_fAstChainPredictHooked"] then
              j["_fAstChainPredictHooked"] = true
              local u = j["predictThrow"]
              j["_fAstOrigPredictThrow"] = u
              j["predictThrow"] = function(j, ...)
                local Y = _G["_fAstChainPredictCb"]
                if type(Y) == "function" then
                  return Y(u, j, ...)
                end
                return u(j, ...)
              end
            end
          end
        end
      end)
    end)
  end
  _G["_fAstEnsureVeilPredictHook"] = RF
  _G["_fAstEnsureCurePredictHook"] = GF
  _G["_fAstEnsureButcherPredictHook"] = DF
  if I["VeilSpearSilentAim"] or I["KillerAutoSkill"] then
    RF()
  end
  if I["CureFlaskAimbot"] then
    GF()
  end
  if I["ButcherChainAimbot"] then
    DF()
  end
  _G["_fAstComputeShadowCloneDir"] = function()
    if not (I["ShadowCloneInstant"] or I["ShadowCloneAutoBait"] or I["ShadowCloneBlock"]) then
      return nil
    end
    local j = N["Character"]
    local u = j and j:FindFirstChild("HumanoidRootPart")
    if not u then
      return nil
    end
    local Y, F = nil, math["huge"]
    local d = {}
    for e, S in ipairs(R:GetTagged("Killer")) do
      if S:IsA("Model") and (S ~= j and S:IsDescendantOf(workspace)) then
        local j = S:FindFirstChild("HumanoidRootPart")
        if j then
          d[S] = true
          local e = ((j["Position"] - u["Position"]))["Magnitude"]
          if e < F then
            Y, F = j, e
          end
        end
      end
    end
    for j, e in ipairs(o:GetPlayers()) do
      if e ~= N and (e["Team"] and (e["Team"]["Name"]:lower()):find("kill")) then
        local j = e["Character"]
        if j and (not d[j] and j:IsDescendantOf(workspace)) then
          local d = j:FindFirstChild("HumanoidRootPart")
          if d then
            local j = ((d["Position"] - u["Position"]))["Magnitude"]
            if j < F then
              Y, F = d, j
            end
          end
        end
      end
    end
    if Y then
      local j = Vector3["new"](Y["Position"]["X"] - u["Position"]["X"], 0, Y["Position"]["Z"] - u["Position"]["Z"])
      if j["Magnitude"] > 0.001 then
        return j["Unit"]
      end
    end
    local e = j:FindFirstChildOfClass("Humanoid")
    local S = e and e["MoveDirection"]
    if S then
      local j = Vector3["new"](-S["X"], 0, -S["Z"])
      if j["Magnitude"] > 0.05 then
        return j["Unit"]
      end
    end
    local f = u["CFrame"]["LookVector"]
    local y = Vector3["new"](-f["X"], 0, -f["Z"])
    if y["Magnitude"] > 0.001 then
      return y["Unit"]
    end
    return nil
  end
  local function xF()
    pcall(function()
      local j = J:FindFirstChild("Modules")
      local u = j and j:FindFirstChild("Items")
      local Y = u and u:FindFirstChild("ShadowClone")
      local F = Y and Y:FindFirstChild("ShadowCloneClient")
      if F and F:IsA("ModuleScript") then
        local j = require(F)
        if type(j) == "table" and type(j["aimDirection"]) == "function" then
          if not j["_fAstShadowCloneHooked"] then
            j["_fAstShadowCloneHooked"] = true
            local u = j["aimDirection"]
            j["_fAstOrigAimDirection"] = u
            j["aimDirection"] = function(j, Y)
              local F = _G["_fAstComputeShadowCloneDir"]
              if type(F) == "function" then
                local j, u = pcall(F)
                if j and (typeof(u) == "Vector3" and (u["Magnitude"] > 0.01 and u == u)) then
                  return u
                end
              end
              return u(j, Y)
            end
          end
        end
      end
    end)
  end
  _G["_fAstEnsureShadowCloneHook"] = xF
  if I["ShadowCloneInstant"] or I["ShadowCloneAutoBait"] or I["ShadowCloneBlock"] then
    xF()
  end
  do
    if type(_G["_fAstShadowCloneCleanup"]) == "function" then
      pcall(_G["_fAstShadowCloneCleanup"])
    end
    local j = { ["cooldownUntil"] = 0, ["casting"] = false, ["lastAutoAttempt"] = 0, ["connections"] = {} }
    local u = 40
    local Y = { "isVaulting", "isSliding", "isDroppingPallet", "isRepairing", "isHealing", "isUnhooking", "isExiting" }
    local F, d, e, S
    pcall(function()
      local j = J:FindFirstChild("Modules")
      local u = j and j:FindFirstChild("ItemRechargeClock")
      if u and u:IsA("ModuleScript") then
        F = require(u)
      end
      local Y = j and j:FindFirstChild("CooldownReset")
      if Y and Y:IsA("ModuleScript") then
        d = require(Y)
      end
      local f = J:FindFirstChild("Remotes")
      local y = f and f:FindFirstChild("Items")
      local V = y and y:FindFirstChild("Shadow Clone")
      if V then
        e = V:FindFirstChild("clonespawn")
        S = V:FindFirstChild("ActionSound ")
      end
    end)
    local function f()
      if F and type(F["now"]) == "function" then
        local j, u = pcall(F["now"], N, os["clock"]())
        if j and type(u) == "number" then
          return u
        end
      end
      return os["clock"]()
    end
    local function y(j, u)
      local Y, F = nil, math["huge"]
      local d = {}
      for e, S in ipairs(R:GetTagged("Killer")) do
        if S:IsA("Model") and (S ~= j and S:IsDescendantOf(workspace)) then
          local j = S:FindFirstChild("HumanoidRootPart")
          if j then
            d[S] = true
            local e = ((j["Position"] - u["Position"]))["Magnitude"]
            if e < F then
              Y, F = j, e
            end
          end
        end
      end
      for j, e in ipairs(o:GetPlayers()) do
        if e ~= N and (e["Team"] and (e["Team"]["Name"]:lower()):find("kill")) then
          local j = e["Character"]
          if j and (not d[j] and j:IsDescendantOf(workspace)) then
            local d = j:FindFirstChild("HumanoidRootPart")
            if d then
              local j = ((d["Position"] - u["Position"]))["Magnitude"]
              if j < F then
                Y, F = d, j
              end
            end
          end
        end
      end
      return Y, F
    end
    local function V()
      local u = N["Character"]
      local F = u and u:FindFirstChild("HumanoidRootPart")
      local d = u and u:FindFirstChildOfClass("Humanoid")
      if not u or not u["Parent"] or not F or not d then
        return false, "no_character"
      end
      if not u:FindFirstChild("Shadow Clone") then
        return false, "no_shadow_clone_item"
      end
      if d["Health"] <= 0 or N:GetAttribute("IsDead") then
        return false, "dead"
      end
      if d["Health"] < d["MaxHealth"] * 0.5 then
        return false, "low_hp"
      end
      if
        u:GetAttribute("Trapped")
        or u:GetAttribute("IsCarried")
        or u:GetAttribute("IsHooked")
        or u:GetAttribute("Knocked")
        or u:GetAttribute("IsBeingHealed")
        or u:GetAttribute("IsStunned")
        or R:HasTag(u, "Silenced")
        or R:HasTag(F, "doing action")
      then
        return false, "busy"
      end
      local e = u:FindFirstChild("CheckInterractable")
      if e then
        for j, B in ipairs(Y) do
          if e:GetAttribute(B) then
            return false, B
          end
        end
      end
      if math["max"](0, j["cooldownUntil"] - f()) > 0 then
        return false, "cooldown"
      end
      return true, "ready"
    end
    local function g(j)
      local u = N["Character"]
      local Y = u and u:FindFirstChild("HumanoidRootPart")
      local F = workspace["CurrentCamera"]
      if typeof(j) == "Vector3" then
        return j["Magnitude"] > 0.001 and j["Unit"] or Vector3["new"](0, 0, -1)
      end
      local d = j or "towards"
      if d == "character" and Y then
        return Y["CFrame"]["LookVector"]
      end
      if (d == "towards" or d == "away" or d == "side") and (u and Y) then
        local j = y(u, Y)
        if j then
          local u = Vector3["new"](j["Position"]["X"] - Y["Position"]["X"], 0, j["Position"]["Z"] - Y["Position"]["Z"])
          if u["Magnitude"] > 0.001 then
            local j = u["Unit"]
            if d == "towards" then
              return j
            elseif d == "away" then
              return -j
            elseif d == "side" then
              return Vector3["new"](-j["Z"], 0, j["X"])
            end
          end
        end
      end
      local e = (F and F["CFrame"]["LookVector"]) or (Y and Y["CFrame"]["LookVector"]) or Vector3["new"](0, 0, -1)
      if F and (Vector3["new"](e["X"], 0, e["Z"]))["Magnitude"] < 0.001 then
        e = (Vector3["new"](0, 1, 0)):Cross(F["CFrame"]["RightVector"])
      end
      return e
    end
    local function U(j, u)
      local Y = os["clock"]() + (u or 0.5)
      while os["clock"]() < Y do
        if #R:GetTagged("ShadowClone") > j then
          return true
        end
        task["wait"](0.05)
      end
      return false
    end
    local function n(Y, F)
      if j["casting"] then
        return false, "casting"
      end
      if not e or not e["Parent"] then
        local j = J:FindFirstChild("Remotes")
        local u = j and j:FindFirstChild("Items")
        local Y = u and u:FindFirstChild("Shadow Clone")
        e = Y and Y:FindFirstChild("clonespawn")
        S = Y and Y:FindFirstChild("ActionSound ")
      end
      if not e then
        return false, "no_remote"
      end
      local d = N["Character"]
      if not d or not d["Parent"] then
        return false, "no_character"
      end
      if not F then
        local j, B = V()
        if not j then
          return false, B
        end
      end
      j["casting"] = true
      local y = g(Y)
      local o = #R:GetTagged("ShadowClone")
      e:FireServer(y, d)
      if U(o, 0.5) then
        j["cooldownUntil"] = f() + u
        j["casting"] = false
        return true, "spawned_instant"
      end
      if S then
        S:FireServer("start")
        task["wait"](1.02)
        local F = N["Character"]
        if F and F["Parent"] then
          y = g(Y)
          e:FireServer(y, F)
          if U(o, 0.5) then
            j["cooldownUntil"] = f() + u
            j["casting"] = false
            return true, "spawned_standard"
          end
        end
        S:FireServer("stop")
      end
      j["casting"] = false
      return false, "server_rejected"
    end
    if d and type(d["connect"]) == "function" then
      local u, Y = pcall(d["connect"], N, function()
        j["cooldownUntil"] = 0
      end)
      if u and Y then
        table["insert"](j["connections"], Y)
      end
    end
    table["insert"](
      j["connections"],
      N["CharacterAdded"]:Connect(function()
        j["cooldownUntil"] = 0
      end)
    )
    table["insert"](
      j["connections"],
      K["InputBegan"]:Connect(function(j, u)
        if u or not I["ShadowCloneInstant"] then
          return
        end
        local Y = tostring(I["ShadowCloneKey"] or "G")
        if j["KeyCode"] ~= Enum["KeyCode"]["Unknown"] and j["KeyCode"]["Name"] == Y then
          task["spawn"](n, "towards")
        end
      end)
    )
    local Z = setmetatable({}, { ["__mode"] = "k" })
    local function G()
      local u = N:FindFirstChildOfClass("PlayerGui")
      if not u then
        return
      end
      local Y = u:FindFirstChild("Survivor-mob")
      local F = Y and Y:FindFirstChild("Controls")
      local d = F and F:FindFirstChild("Gui-mob")
      if d and (d:IsA("GuiButton") and not Z[d]) then
        Z[d] = true
        table["insert"](
          j["connections"],
          d["MouseButton1Down"]:Connect(function()
            if I["ShadowCloneInstant"] then
              task["spawn"](n, "towards")
            end
          end)
        )
      end
    end
    G()
    local c = N:FindFirstChildOfClass("PlayerGui")
    if c then
      table["insert"](
        j["connections"],
        c["DescendantAdded"]:Connect(function(j)
          if j["Name"] == "Gui-mob" or j["Name"] == "Survivor-mob" then
            task["defer"](G)
          end
        end)
      )
    end
    local D = nil
    local function s()
      if not K["TouchEnabled"] then
        return
      end
      local j = (I["ShadowCloneInstant"] == true)
        and not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("ShadowCloneInstant"))
      if not j then
        if D and D["Parent"] then
          D["Enabled"] = false
        end
        return
      end
      if D and D["Parent"] then
        D["Enabled"] = true
        return
      end
      local u = x()
      if not u then
        return
      end
      local Y = u:FindFirstChild("fAst_ShadowCloneMobGui")
      if Y then
        Y:Destroy()
      end
      local F = Instance["new"]("ScreenGui")
      F["Name"] = "fAst_ShadowCloneMobGui"
      F["ResetOnSpawn"] = false
      F["ZIndexBehavior"] = Enum["ZIndexBehavior"]["Sibling"]
      F["Parent"] = u
      local d = Instance["new"]("TextButton")
      d["Name"] = "CloneBtn"
      d["Size"] = UDim2["new"](0, 68, 0, 68)
      d["Position"] = UDim2["new"](1, -165, 0.56, 0)
      d["BackgroundColor3"] = Color3["fromRGB"](14, 24, 42)
      d["BackgroundTransparency"] = 0.15
      d["Text"] = "CLONE"
      d["Font"] = Enum["Font"]["GothamBold"]
      d["TextSize"] = 13
      d["TextColor3"] = Color3["fromRGB"](115, 235, 255)
      d["AutoButtonColor"] = true
      d["Parent"] = F
      local e = Instance["new"]("UICorner")
      e["CornerRadius"] = UDim["new"](1, 0)
      e["Parent"] = d
      local S = Instance["new"]("UIStroke")
      S["Color"] = Color3["fromRGB"](56, 210, 255)
      S["Thickness"] = 1.6
      S["Parent"] = d
      local f, y, V, o = false, nil, nil, false
      d["InputBegan"]:Connect(function(j)
        if
          j["UserInputType"] == Enum["UserInputType"]["Touch"]
          or j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
        then
          f = true
          o = false
          y = j["Position"]
          V = d["Position"]
        end
      end)
      d["InputChanged"]:Connect(function(j)
        if
          f
          and (
            j["UserInputType"] == Enum["UserInputType"]["Touch"]
            or j["UserInputType"] == Enum["UserInputType"]["MouseMovement"]
          )
        then
          local u = j["Position"] - y
          if u["Magnitude"] > 8 then
            o = true
            d["Position"] =
              UDim2["new"](V["X"]["Scale"], V["X"]["Offset"] + u["X"], V["Y"]["Scale"], V["Y"]["Offset"] + u["Y"])
          end
        end
      end)
      d["InputEnded"]:Connect(function(j)
        if
          j["UserInputType"] == Enum["UserInputType"]["Touch"]
          or j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
        then
          if f and (not o and I["ShadowCloneInstant"]) then
            task["spawn"](n, "towards")
          end
          f = false
        end
      end)
      D = F
    end
    _G["_fAstUpdateShadowCloneMobBtn"] = s
    if _G["_fAstVip"] and type(_G["_fAstVip"]["refreshHooks"]) == "table" then
      table["insert"](_G["_fAstVip"]["refreshHooks"], s)
    end
    pcall(s)
    table["insert"](
      j["connections"],
      A["Heartbeat"]:Connect(function()
        if not I["ShadowCloneAutoBait"] or j["casting"] then
          return
        end
        local u = os["clock"]()
        if u - j["lastAutoAttempt"] < 0.3 then
          return
        end
        j["lastAutoAttempt"] = u
        local Y = V()
        if not Y then
          return
        end
        local F = N["Character"]
        local d = F and F:FindFirstChild("HumanoidRootPart")
        if not d then
          return
        end
        local e, S = y(F, d)
        local f = 19
        if e and S <= f then
          task["spawn"](n, "towards")
        end
      end)
    )
    _G["_fAstCanUseShadowClone"] = V
    _G["_fAstUseShadowClone"] = n
    _G["_fAstShadowCloneCleanup"] = function()
      for j, u in ipairs(j["connections"]) do
        if typeof(u) == "RBXScriptConnection" then
          u:Disconnect()
        elseif type(u) == "function" then
          pcall(u)
        end
      end
      table["clear"](j["connections"])
      if D and D["Parent"] then
        pcall(function()
          D:Destroy()
        end)
        D = nil
      end
    end
  end
  _G["_fAstSpearChargeStart"] = 0
  pcall(function()
    local j = Instance["new"]("RemoteEvent")
    local u = j["FireServer"]
    _G["_fAstRawFireServer"] = u
    j:Destroy()
    local function Y(j)
      return (type(newcclosure) == "function") and newcclosure(j) or j
    end
    local function F(j, u)
      local Y = j["Name"]
      if Y == "SpearState" then
        local j = u[1]
        if j == "start" or j == "charge" or j == "begin" then
          if type(u[3]) == "number" and u[3] > 0 then
            _G["_fAstSpearChargeStart"] = u[3]
          else
            local j, u = pcall(function()
              return workspace:GetServerTimeNow()
            end)
            _G["_fAstSpearChargeStart"] = (j and type(u) == "number") and u or tick()
          end
        elseif j == "cancel" then
          _G["_fAstSpearChargeStart"] = 0
        end
        return
      end
      if
        Y == "Spearthrow"
        and (
          (
            (I["VeilSpearSilentAim"] and not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("VeilSpearSilentAim")))
            or (
              not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("KillerAutoSkill"))
              and tick() <= (_G["_fAstAutoSkillVeilUntil"] or 0)
            )
          ) and type(UF) == "function"
        )
      then
        local j = u[1]
        if type(j) == "table" and typeof(j["Direction"]) == "Vector3" then
          local u = typeof(j["Origin"]) == "Vector3" and j["Origin"]
            or (workspace["CurrentCamera"] and workspace["CurrentCamera"]["CFrame"]["Position"])
          local Y = 1
          if type(j["ReleasedAt"]) == "number" and (_G["_fAstSpearChargeStart"] or 0) > 0 then
            Y = math["clamp"](j["ReleasedAt"] - _G["_fAstSpearChargeStart"], 0.7, 7)
          end
          local F = math["clamp"](Y * 165, 1, 165)
          local d, e, S = pcall(UF, u, j["Direction"], F)
          if d and (typeof(e) == "Vector3" and (e["Magnitude"] > 0.01 and e == e)) then
            e = e["Unit"]
            j["Direction"] = e
            local Y = false
            if S and typeof(S) == "Instance" then
              local u = S:GetAttribute("VeilRenderedAt")
              if type(u) == "number" and (u == u and math["abs"](u) < 1e+308) then
                local F, d = pcall(function()
                  return workspace:GetServerTimeNow()
                end)
                if F and type(d) == "number" then
                  j["ViewDelay"] = math["max"](d - u, 0)
                  Y = true
                end
              end
            end
            if not Y and (nF and (type(nF["viewDelay"]) == "function" and u)) then
              local Y = e
              if S and typeof(S) == "Instance" then
                local j = S:FindFirstChild("HumanoidRootPart")
                if j and j:IsA("BasePart") then
                  local F = j["Position"] - u
                  if F["Magnitude"] > 0.1 then
                    Y = F["Unit"]
                  end
                end
              end
              local F, d = pcall(nF["viewDelay"], u, Y)
              if F and d ~= nil then
                j["ViewDelay"] = d
              end
            end
            _G["_fAstLastSpearThrow"] = { ["seq"] = j["Sequence"], ["dir"] = e, ["at"] = tick() }
          end
        elseif typeof(j) == "Vector3" then
          local Y = workspace["CurrentCamera"]
          local F = Y and Y["CFrame"]["Position"]
          local d, e = pcall(UF, F, j, 165)
          if d and (typeof(e) == "Vector3" and (e["Magnitude"] > 0.01 and e == e)) then
            u[1] = e["Unit"]
          end
        end
      elseif
        Y == "ThrowFlask"
        and (
          I["CureFlaskAimbot"]
          and (
            not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("CureFlaskAimbot"))
            and type(_G["_fAstComputeSilentFlaskDir"]) == "function"
          )
        )
      then
        local j = u[1]
        local Y = typeof(u[2]) == "Vector3" and u[2]
          or (workspace["CurrentCamera"] and workspace["CurrentCamera"]["CFrame"]["Position"])
        local F = u[3]
        if typeof(j) == "Vector3" and Y then
          local j = _G["_fAstLastFlaskThrow"]
          if
            type(j) == "table"
            and (j["seq"] == F and (typeof(j["dir"]) == "Vector3" and (tick() - (j["at"] or 0)) <= 0.5))
          then
            u[1] = j["dir"]["Unit"]
          else
            local j, F = pcall(_G["_fAstComputeSilentFlaskDir"], Y)
            if j and (typeof(F) == "Vector3" and (F["Magnitude"] > 0.01 and F == F)) then
              u[1] = F["Unit"]
            end
          end
        end
      elseif
        Y == "ChainThrow"
        and (
          I["ButcherChainAimbot"]
          and (
            not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("ButcherChainAimbot"))
            and type(_G["_fAstComputeSilentChainDir"]) == "function"
          )
        )
      then
        local j = u[1]
        local Y = u[2]
        if typeof(j) == "Vector3" then
          local F = _G["_fAstLastChainThrow"]
          if
            type(F) == "table"
            and ((Y == nil or F["seq"] == Y) and (typeof(F["dir"]) == "Vector3" and (tick() - (F["at"] or 0)) <= 0.6))
          then
            u[1] = F["dir"]["Unit"]
          else
            local Y, F = pcall(_G["_fAstComputeSilentChainDir"], j)
            if Y and (typeof(F) == "Vector3" and (F["Magnitude"] > 0.01 and F == F)) then
              u[1] = F["Unit"]
            end
          end
        end
      elseif Y == "clonespawn" and I["ShadowCloneBlock"] then
        local Y = j["Parent"]
        if Y and (Y["Name"] == "Shadow Clone" and type(_G["_fAstComputeShadowCloneDir"]) == "function") then
          local j, Y = pcall(_G["_fAstComputeShadowCloneDir"])
          if j and (typeof(Y) == "Vector3" and (Y["Magnitude"] > 0.01 and Y == Y)) then
            u[1] = Y
          end
        end
      end
    end
    _G["_fAstHandleSpearNamecall"] = F
    local function d()
      if _G["_fAstSpearProxyRunning"] then
        return false
      end
      if not (debug and (type(debug["getupvalues"]) == "function" and type(debug["setupvalue"]) == "function")) then
        return false
      end
      _G["_fAstSpearProxyRunning"] = true
      local j, Y = pcall(function()
        local j = J:FindFirstChild("Remotes")
        local Y = j and j:FindFirstChild("Killers")
        local F = Y and Y:FindFirstChild("Veil")
        local d = F and F:FindFirstChild("Spearthrow")
        local e = F and F:FindFirstChild("SpearState")
        local S = Y and Y:FindFirstChild("Cure")
        local f = S and S:FindFirstChild("ThrowFlask")
        local y = Y and Y:FindFirstChild("Butcher")
        local V = y and y:FindFirstChild("ChainThrow")
        if
          not (d and d:IsA("RemoteEvent"))
          and (
            not (e and e:IsA("RemoteEvent")) and (not (f and f:IsA("RemoteEvent")) and not (V and V:IsA("RemoteEvent")))
          )
        then
          return false
        end
        local o = nil
        if d and d:IsA("RemoteEvent") then
          o = _G["_fAstSpearRemProxy"]
          if type(o) ~= "table" or o["_real"] ~= d then
            local j = { ["_real"] = d, ["_fAstProxy"] = true }
            j["FireServer"] = function(Y, ...)
              local F = j["_real"]
              local d = select("#", ...)
              local e = { ... }
              local S = _G["_fAstHandleSpearNamecall"]
              if type(S) == "function" then
                pcall(S, F, e)
              end
              return u(F, table["unpack"](e, 1, d))
            end
            o = setmetatable(j, { ["__index"] = d })
            _G["_fAstSpearRemProxy"] = o
          end
        end
        local A = nil
        if e and e:IsA("RemoteEvent") then
          A = _G["_fAstSpearStateProxy"]
          if type(A) ~= "table" or A["_real"] ~= e then
            local j = { ["_real"] = e, ["_fAstProxy"] = true }
            j["FireServer"] = function(Y, ...)
              local F = j["_real"]
              local d = select("#", ...)
              local e = { ... }
              local S = _G["_fAstHandleSpearNamecall"]
              if type(S) == "function" then
                pcall(S, F, e)
              end
              return u(F, table["unpack"](e, 1, d))
            end
            A = setmetatable(j, { ["__index"] = e })
            _G["_fAstSpearStateProxy"] = A
          end
        end
        local K = nil
        if f and f:IsA("RemoteEvent") then
          K = _G["_fAstFlaskRemProxy"]
          if type(K) ~= "table" or K["_real"] ~= f then
            local j = { ["_real"] = f, ["_fAstProxy"] = true }
            j["FireServer"] = function(Y, ...)
              local F = j["_real"]
              local d = select("#", ...)
              local e = { ... }
              local S = _G["_fAstHandleSpearNamecall"]
              if type(S) == "function" then
                pcall(S, F, e)
              end
              return u(F, table["unpack"](e, 1, d))
            end
            K = setmetatable(j, { ["__index"] = f })
            _G["_fAstFlaskRemProxy"] = K
          end
        end
        local g = nil
        if V and V:IsA("RemoteEvent") then
          g = _G["_fAstChainRemProxy"]
          if type(g) ~= "table" or g["_real"] ~= V then
            local j = { ["_real"] = V, ["_fAstProxy"] = true }
            j["FireServer"] = function(Y, ...)
              local F = j["_real"]
              local d = select("#", ...)
              local e = { ... }
              local S = _G["_fAstHandleSpearNamecall"]
              if type(S) == "function" then
                pcall(S, F, e)
              end
              return u(F, table["unpack"](e, 1, d))
            end
            g = setmetatable(j, { ["__index"] = V })
            _G["_fAstChainRemProxy"] = g
          end
        end
        local U = 0
        local n = 0
        local Z = 0
        local R = 0
        local function G(j)
          if type(j) ~= "function" then
            return
          end
          if
            (o and j == o["FireServer"])
            or (A and j == A["FireServer"])
            or (K and j == K["FireServer"])
            or (g and j == g["FireServer"])
          then
            return
          end
          if type(islclosure) == "function" then
            local B, P = pcall(islclosure, j)
            if B and not P then
              return
            end
          end
          if debug and type(debug["info"]) == "function" then
            local u, Y = pcall(debug["info"], j, "s")
            if u and (type(Y) == "string" and (Y == "" or Y:find("loadstring", 1, true))) then
              return
            end
          end
          local u, Y = pcall(debug["getupvalues"], j)
          if not u or type(Y) ~= "table" then
            return
          end
          for j, u in pairs(Y) do
            if type(u) == "table" and rawget(u, "_fAstProxy") == true then
              return
            end
          end
          for u, Y in pairs(Y) do
            if d and (o and Y == d) then
              local Y = pcall(debug["setupvalue"], j, u, o)
              if Y then
                U = U + 1
              end
            elseif o and Y == o then
              U = U + 1
            elseif e and (A and Y == e) then
              local Y = pcall(debug["setupvalue"], j, u, A)
              if Y then
                n = n + 1
              end
            elseif A and Y == A then
              n = n + 1
            elseif f and (K and Y == f) then
              local Y = pcall(debug["setupvalue"], j, u, K)
              if Y then
                Z = Z + 1
              end
            elseif K and Y == K then
              Z = Z + 1
            elseif V and (g and Y == V) then
              local Y = pcall(debug["setupvalue"], j, u, g)
              if Y then
                R = R + 1
              end
            elseif g and Y == g then
              R = R + 1
            end
          end
        end
        if not t(N) then
          return false
        end
        local c = N and N["Character"]
        local D = c and tostring(c:GetAttribute("MorphedKiller") or c:GetAttribute("RankedMorphedKiller") or "") or ""
        local x, s, L
        if D ~= "" then
          x = (D == "Cure")
          s = (D == "Veil")
          L = (D == "Butcher")
        else
          local j = N and tostring(N:GetAttribute("RankedKiller") or "") or ""
          local u = N and tostring(N:GetAttribute("SelectedKiller") or "") or ""
          local Y = (j ~= "" and j) or u
          x = (Y == "Cure") or (c and (c:GetAttribute("Cure") == true or c:FindFirstChild("Flask") ~= nil))
          s = (Y == "Veil") or (c and (c:GetAttribute("Veil") == true or c:FindFirstChild("Spear") ~= nil))
          L = (Y == "Butcher") or (c and c:GetAttribute("Butcher") == true)
        end
        x = x and ((I["CureFlaskAimbot"] == true) and (_G["_fAstFlaskProxyHookedChar"] ~= c))
        s = s
          and (
            (I["VeilSpearSilentAim"] == true or I["KillerAutoSkill"] == true) and (_G["_fAstSpearProxyHookedChar"] ~= c)
          )
        L = L and ((I["ButcherChainAimbot"] == true) and (_G["_fAstChainProxyHookedChar"] ~= c))
        if not x and (not s and not L) then
          return false
        end
        local h = _G["_fAstSpearProxyTries"] or setmetatable({}, { ["__mode"] = "k" })
        _G["_fAstSpearProxyTries"] = h
        local W = h[c] or 0
        if W >= 2 then
          return false
        end
        h[c] = W + 1
        if type(getgc) == "function" then
          local j, u = pcall(getgc, false)
          if j and type(u) == "table" then
            local j = os["clock"]()
            for Y = 1, #u, 1 do
              if (Y % 128) == 0 and (os["clock"]() - j) >= 0.002 then
                task["wait"]()
                j = os["clock"]()
              end
              local F = u[Y]
              if type(F) == "function" then
                G(F)
              end
            end
          end
        end
        if U > 0 then
          _G["_fAstSpearProxyHookedChar"] = N["Character"]
        end
        if Z > 0 then
          _G["_fAstFlaskProxyHookedChar"] = N["Character"]
        end
        if R > 0 then
          _G["_fAstChainProxyHookedChar"] = N["Character"]
        end
        return (U > 0) or (Z > 0) or (R > 0)
      end)
      _G["_fAstSpearProxyRunning"] = false
      return j and Y == true
    end
    _G["_fAstInstallSpearProxy"] = d
    local function e()
      if _G["_fAstSpearNcHooked"] then
        return
      end
      local j = ""
      pcall(function()
        if type(identifyexecutor) == "function" then
          j = (tostring(identifyexecutor() or "")):lower()
        end
      end)
      if _G["_fAstSpearNcUnsafe"] or a() or j == "real" or j:find("real", 1, true) then
        _G["_fAstSpearNcUnsafe"] = true
        task["spawn"](pcall, d)
        return
      end
      local function F(j)
        task["spawn"](function()
          task["wait"]()
          local u = pcall(function()
            return game:FindFirstChild("Players") ~= nil
          end)
          if not u then
            _G["_fAstSpearNcHooked"] = false
            _G["_fAstSpearNcUnsafe"] = true
            pcall(j)
            pcall(d)
          end
        end)
      end
      if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
        local j
        local d = pcall(function()
          j = hookmetamethod(
            game,
            "__namecall",
            Y(function(Y, ...)
              if not (type(checkcaller) == "function" and checkcaller()) then
                if getnamecallmethod() == "FireServer" and typeof(Y) == "Instance" then
                  local j = Y["ClassName"]
                  if
                    j == "UnreliableRemoteEvent"
                    and (
                      Y["Name"] == "PushRemote"
                      and (
                        _G["_fAstFakeLagChoking"] == true
                        or _G["_fAstInvisActive"] == true
                        or _G["_fAstInvisSyncing"] == true
                      )
                    )
                  then
                    return
                  elseif j == "RemoteEvent" then
                    local j = Y["Name"]
                    if
                      j == "Spearthrow"
                      or j == "SpearState"
                      or j == "ThrowFlask"
                      or j == "ChainThrow"
                      or j == "clonespawn"
                    then
                      local j = select("#", ...)
                      local F = { ... }
                      local d = _G["_fAstHandleSpearNamecall"]
                      if type(d) == "function" then
                        pcall(d, Y, F)
                      end
                      return u(Y, table["unpack"](F, 1, j))
                    elseif j == "EmoteHandler" then
                      local j = select(1, ...)
                      if
                        type(j) == "string" and (j ~= "StopEmote" and type(_G["_fAstOnGameEmotePicked"]) == "function")
                      then
                        task["defer"](pcall, _G["_fAstOnGameEmotePicked"], j)
                      end
                    elseif j == "AimHold" or j == "Fire" then
                      local j = Y["Parent"]
                      if j and j["Name"] == "Twist of Fate" then
                        local j = select("#", ...)
                        local F = { ... }
                        local d = _G["_fAstHandleTofNamecall"]
                        if type(d) == "function" then
                          local j, u = pcall(d, Y, F)
                          if j and u == "BLOCK" then
                            return
                          end
                        end
                        return u(Y, table["unpack"](F, 1, j))
                      end
                    end
                  end
                end
              end
              return j(Y, ...)
            end)
          )
        end)
        if d and type(j) == "function" then
          _G["_fAstSpearNcHooked"] = true
          local u = function()
            _G["_fAstSpearNcHooked"] = false
            pcall(hookmetamethod, game, "__namecall", j)
          end
          _G["_fAstRestoreSpearNcHook"] = u
          F(u)
        end
      end
      if
        not _G["_fAstSpearNcHooked"]
        and (
          type(getrawmetatable) == "function"
          and (type(setreadonly) == "function" and type(getnamecallmethod) == "function")
        )
      then
        local j = getrawmetatable(game)
        if j and type(j["__namecall"]) == "function" then
          local d = j["__namecall"]
          local e = pcall(function()
            setreadonly(j, false)
            j["__namecall"] = Y(function(j, ...)
              if not (type(checkcaller) == "function" and checkcaller()) then
                if getnamecallmethod() == "FireServer" and typeof(j) == "Instance" then
                  local Y = j["ClassName"]
                  if
                    Y == "UnreliableRemoteEvent"
                    and (
                      j["Name"] == "PushRemote"
                      and (
                        _G["_fAstFakeLagChoking"] == true
                        or _G["_fAstInvisActive"] == true
                        or _G["_fAstInvisSyncing"] == true
                      )
                    )
                  then
                    return
                  elseif Y == "RemoteEvent" then
                    local Y = j["Name"]
                    if
                      Y == "Spearthrow"
                      or Y == "SpearState"
                      or Y == "ThrowFlask"
                      or Y == "ChainThrow"
                      or Y == "clonespawn"
                    then
                      local Y = select("#", ...)
                      local F = { ... }
                      local d = _G["_fAstHandleSpearNamecall"]
                      if type(d) == "function" then
                        pcall(d, j, F)
                      end
                      return u(j, table["unpack"](F, 1, Y))
                    elseif Y == "EmoteHandler" then
                      local j = select(1, ...)
                      if
                        type(j) == "string" and (j ~= "StopEmote" and type(_G["_fAstOnGameEmotePicked"]) == "function")
                      then
                        task["defer"](pcall, _G["_fAstOnGameEmotePicked"], j)
                      end
                    elseif Y == "AimHold" or Y == "Fire" then
                      local Y = j["Parent"]
                      if Y and Y["Name"] == "Twist of Fate" then
                        local Y = select("#", ...)
                        local F = { ... }
                        local d = _G["_fAstHandleTofNamecall"]
                        if type(d) == "function" then
                          local u, Y = pcall(d, j, F)
                          if u and Y == "BLOCK" then
                            return
                          end
                        end
                        return u(j, table["unpack"](F, 1, Y))
                      end
                    end
                  end
                end
              end
              return d(j, ...)
            end)
            setreadonly(j, true)
          end)
          if e then
            _G["_fAstSpearNcHooked"] = true
            local u = function()
              _G["_fAstSpearNcHooked"] = false
              pcall(function()
                setreadonly(j, false)
                j["__namecall"] = d
                setreadonly(j, true)
              end)
            end
            _G["_fAstRestoreSpearNcHook"] = u
            F(u)
          end
        end
      end
      if not _G["_fAstSpearNcHooked"] then
        task["spawn"](pcall, d)
      end
    end
    _G["_fAstEnsureSpearNcHook"] = e
    if
      I["VeilSpearSilentAim"]
      or I["KillerAutoSkill"]
      or I["CureFlaskAimbot"]
      or I["ButcherChainAimbot"]
      or I["ShadowCloneBlock"]
      or I["GunAimbot"]
      or I["FakeLag"]
      or I["Invisible"]
    then
      e()
    end
    local function S(j)
      if not j then
        return
      end
      task["spawn"](function()
        for u, Y in ipairs({ 4, 6.5, 9.5 }) do
          task["wait"](Y)
          if not j or not j["Parent"] or N["Character"] ~= j then
            return
          end
          local F = _G["_fAstMapSpawningUntil"] or 0
          if F > tick() then
            task["wait"](math["min"]((F - tick()) + 0.25, 4.5))
            if not j or not j["Parent"] or N["Character"] ~= j then
              return
            end
          end
          if
            (I["VeilSpearSilentAim"] or I["KillerAutoSkill"] or I["CureFlaskAimbot"] or I["ButcherChainAimbot"])
            and (not _G["_fAstSpearNcHooked"] and t(N))
          then
            if
              pcall(d)
              and (
                _G["_fAstSpearProxyHookedChar"] == j
                or _G["_fAstFlaskProxyHookedChar"] == j
                or _G["_fAstChainProxyHookedChar"] == j
              )
            then
              return
            end
          else
            return
          end
        end
      end)
    end
    if N["Character"] then
      S(N["Character"])
    end
    table["insert"](c, N["CharacterAdded"]:Connect(S))
  end)
  local sF = false
  local IF = 0.75
  F = function()
    local j = workspace["CurrentCamera"]
    if not j then
      return
    end
    local u = j["CFrame"]
    local Y = u["Position"]
    local F = u["LookVector"]
    local d = u["RightVector"]
    if d["Magnitude"] > 0 and F["Magnitude"] > 0 then
      local u = d["Unit"]
      local e = F["Unit"]
      local S = (u:Cross(e))["Unit"]
      j["CFrame"] = CFrame["fromMatrix"](Y, u, S, -e)
    end
  end
  local function LF()
    local j = workspace["CurrentCamera"]
    return j and j["CFrame"] or CFrame["new"]()
  end
  local hF = {
    ["Brightness"] = Z["Brightness"],
    ["ClockTime"] = Z["ClockTime"],
    ["FogEnd"] = Z["FogEnd"],
    ["FogStart"] = Z["FogStart"],
    ["FogColor"] = Z["FogColor"],
    ["Ambient"] = Z["Ambient"],
    ["OutdoorAmbient"] = Z["OutdoorAmbient"],
    ["GlobalShadows"] = Z["GlobalShadows"],
    ["EnvironmentDiffuseScale"] = Z["EnvironmentDiffuseScale"],
    ["EnvironmentSpecularScale"] = Z["EnvironmentSpecularScale"],
  }
  local WF = {}
  local function vF()
    for j, u in ipairs(Z:GetChildren()) do
      if u:IsA("Atmosphere") and (u["Name"] ~= "fAst_LightingAtmos" and not WF[u]) then
        WF[u] = {
          ["Density"] = u["Density"],
          ["Offset"] = u["Offset"],
          ["Color"] = u["Color"],
          ["Decay"] = u["Decay"],
          ["Haze"] = u["Haze"],
          ["Glare"] = u["Glare"],
        }
      end
    end
    local j = workspace:FindFirstChildOfClass("Terrain")
    local u = j and j:FindFirstChildOfClass("Clouds")
    if u and not WF["_clouds"] then
      WF["_clouds"] = {
        ["obj"] = u,
        ["Enabled"] = u["Enabled"],
        ["Color"] = u["Color"],
        ["Cover"] = u["Cover"],
        ["Density"] = u["Density"],
      }
    end
  end
  pcall(vF)
  local EF = {
    ["BloodMoon"] = {
      ["tag"] = "BLOOD • ASH",
      ["tag_TH"] = "หมอกโลหิต • เถ้าถ่าน",
      ["tag_EN"] = "BLOOD • ASH",
      ["title_TH"] = "พระจันทร์สีเลือด",
      ["title_EN"] = "Blood Moon",
      ["weather"] = "BloodAsh",
      ["gradTop"] = Color3["fromRGB"](12, 4, 8),
      ["gradMid"] = Color3["fromRGB"](135, 14, 24),
      ["gradBot"] = Color3["fromRGB"](245, 42, 48),
      ["atmosCol"] = Color3["fromRGB"](235, 34, 44),
      ["atmosDecay"] = Color3["fromRGB"](48, 8, 14),
      ["cloudCol"] = Color3["fromRGB"](98, 20, 26),
      ["clockTime"] = 18.12,
      ["brightness"] = 1.95,
      ["ambient"] = Color3["fromRGB"](72, 36, 42),
      ["outdoor"] = Color3["fromRGB"](125, 56, 64),
      ["tint"] = Color3["fromRGB"](255, 206, 212),
      ["sat"] = 0.2,
      ["contrast"] = 0.17,
      ["fogCol"] = Color3["fromRGB"](125, 22, 32),
      ["fogEnd"] = 900,
      ["pCol1"] = Color3["fromRGB"](255, 58, 48),
      ["pCol2"] = Color3["fromRGB"](255, 138, 72),
    },
    ["GoldenSunset"] = {
      ["tag"] = "DUSK • EMBERS",
      ["tag_TH"] = "สนธยา • ประกายไฟ",
      ["tag_EN"] = "DUSK • EMBERS",
      ["title_TH"] = "อาทิตย์อัสดง",
      ["title_EN"] = "Golden Sunset",
      ["weather"] = "Embers",
      ["gradTop"] = Color3["fromRGB"](48, 16, 8),
      ["gradMid"] = Color3["fromRGB"](220, 92, 16),
      ["gradBot"] = Color3["fromRGB"](255, 195, 58),
      ["atmosCol"] = Color3["fromRGB"](255, 150, 38),
      ["atmosDecay"] = Color3["fromRGB"](118, 38, 10),
      ["cloudCol"] = Color3["fromRGB"](185, 86, 30),
      ["clockTime"] = 17.78,
      ["brightness"] = 2.05,
      ["ambient"] = Color3["fromRGB"](86, 58, 40),
      ["outdoor"] = Color3["fromRGB"](156, 98, 56),
      ["tint"] = Color3["fromRGB"](255, 226, 192),
      ["sat"] = 0.2,
      ["contrast"] = 0.16,
      ["fogCol"] = Color3["fromRGB"](215, 118, 45),
      ["fogEnd"] = 950,
      ["pCol1"] = Color3["fromRGB"](255, 168, 38),
      ["pCol2"] = Color3["fromRGB"](255, 228, 118),
    },
    ["SakuraDawn"] = {
      ["tag"] = "DAWN • SAKURA",
      ["tag_TH"] = "รุ่งอรุณ • ซากุระ",
      ["tag_EN"] = "DAWN • SAKURA",
      ["title_TH"] = "รุ่งอรุณซากุระ",
      ["title_EN"] = "Sakura Dawn",
      ["weather"] = "Sakura",
      ["gradTop"] = Color3["fromRGB"](58, 34, 68),
      ["gradMid"] = Color3["fromRGB"](185, 98, 162),
      ["gradBot"] = Color3["fromRGB"](255, 196, 240),
      ["atmosCol"] = Color3["fromRGB"](255, 188, 240),
      ["atmosDecay"] = Color3["fromRGB"](92, 42, 82),
      ["cloudCol"] = Color3["fromRGB"](152, 84, 108),
      ["clockTime"] = 6.18,
      ["brightness"] = 1.95,
      ["ambient"] = Color3["fromRGB"](78, 58, 78),
      ["outdoor"] = Color3["fromRGB"](132, 98, 130),
      ["tint"] = Color3["fromRGB"](255, 222, 245),
      ["sat"] = 0.16,
      ["contrast"] = 0.16,
      ["fogCol"] = Color3["fromRGB"](220, 155, 205),
      ["fogEnd"] = 950,
      ["pCol1"] = Color3["fromRGB"](255, 132, 212),
      ["pCol2"] = Color3["fromRGB"](255, 198, 242),
    },
    ["CyberViolet"] = {
      ["tag"] = "NEON • RAIN",
      ["tag_TH"] = "นีออน • สายฝน",
      ["tag_EN"] = "NEON • RAIN",
      ["title_TH"] = "ไซเบอร์ไวโอเล็ต",
      ["title_EN"] = "Cyber Violet",
      ["weather"] = "NeonRain",
      ["gradTop"] = Color3["fromRGB"](14, 10, 44),
      ["gradMid"] = Color3["fromRGB"](78, 45, 195),
      ["gradBot"] = Color3["fromRGB"](165, 108, 255),
      ["atmosCol"] = Color3["fromRGB"](150, 92, 255),
      ["atmosDecay"] = Color3["fromRGB"](34, 18, 98),
      ["cloudCol"] = Color3["fromRGB"](72, 48, 152),
      ["clockTime"] = 18.22,
      ["brightness"] = 1.95,
      ["ambient"] = Color3["fromRGB"](68, 58, 122),
      ["outdoor"] = Color3["fromRGB"](112, 96, 185),
      ["tint"] = Color3["fromRGB"](224, 212, 255),
      ["sat"] = 0.22,
      ["contrast"] = 0.17,
      ["fogCol"] = Color3["fromRGB"](92, 62, 185),
      ["fogEnd"] = 900,
      ["pCol1"] = Color3["fromRGB"](172, 112, 255),
      ["pCol2"] = Color3["fromRGB"](92, 222, 255),
    },
    ["MidnightAurora"] = {
      ["tag"] = "NIGHT • FIREFLY",
      ["tag_TH"] = "ราตรี • หิ่งห้อย",
      ["tag_EN"] = "NIGHT • FIREFLY",
      ["title_TH"] = "แสงเหนือยามค่ำ",
      ["title_EN"] = "Midnight Aurora",
      ["weather"] = "Firefly",
      ["gradTop"] = Color3["fromRGB"](8, 22, 26),
      ["gradMid"] = Color3["fromRGB"](16, 132, 108),
      ["gradBot"] = Color3["fromRGB"](58, 242, 178),
      ["atmosCol"] = Color3["fromRGB"](52, 238, 172),
      ["atmosDecay"] = Color3["fromRGB"](12, 62, 54),
      ["cloudCol"] = Color3["fromRGB"](52, 110, 86),
      ["clockTime"] = 18.18,
      ["brightness"] = 1.95,
      ["ambient"] = Color3["fromRGB"](56, 94, 82),
      ["outdoor"] = Color3["fromRGB"](88, 146, 126),
      ["tint"] = Color3["fromRGB"](214, 255, 238),
      ["sat"] = 0.18,
      ["contrast"] = 0.16,
      ["fogCol"] = Color3["fromRGB"](28, 128, 105),
      ["fogEnd"] = 920,
      ["pCol1"] = Color3["fromRGB"](98, 255, 178),
      ["pCol2"] = Color3["fromRGB"](228, 255, 135),
    },
    ["CrystalFrost"] = {
      ["tag"] = "ICE • SNOW",
      ["tag_TH"] = "น้ำแข็ง • เกล็ดหิมะ",
      ["tag_EN"] = "ICE • SNOW",
      ["title_TH"] = "ผลึกน้ำแข็ง",
      ["title_EN"] = "Crystal Frost",
      ["weather"] = "Snow",
      ["gradTop"] = Color3["fromRGB"](24, 42, 66),
      ["gradMid"] = Color3["fromRGB"](108, 152, 198),
      ["gradBot"] = Color3["fromRGB"](215, 238, 255),
      ["atmosCol"] = Color3["fromRGB"](210, 238, 255),
      ["atmosDecay"] = Color3["fromRGB"](58, 90, 128),
      ["cloudCol"] = Color3["fromRGB"](148, 178, 208),
      ["clockTime"] = 6.28,
      ["brightness"] = 2.08,
      ["ambient"] = Color3["fromRGB"](92, 112, 136),
      ["outdoor"] = Color3["fromRGB"](142, 168, 198),
      ["tint"] = Color3["fromRGB"](234, 246, 255),
      ["sat"] = 0.08,
      ["contrast"] = 0.14,
      ["fogCol"] = Color3["fromRGB"](175, 208, 238),
      ["fogEnd"] = 980,
      ["pCol1"] = Color3["fromRGB"](245, 250, 255),
      ["pCol2"] = Color3["fromRGB"](165, 222, 255),
    },
  }
  local XF = {}
  local OF = false
  local function qF(j)
    pcall(function()
      local u = (not j) and (I["Fullbright"] == true)
      local Y = (not j) and (I["RemoveFog"] == true)
      local F = (not j) and (I["NoBlur"] == true)
      local d = (not j) and (I["LightingPreset"] and EF[I["LightingPreset"]]) or nil
      if F or Y or u or d then
        for j, u in ipairs(Z:QueryDescendants("DepthOfFieldEffect, BlurEffect, BloomEffect, SunRaysEffect")) do
          if u["Name"]:sub(1, 5) ~= "fAst_" then
            if
              u:IsA("DepthOfFieldEffect")
              or u:IsA("BlurEffect")
              or (d and (u:IsA("BloomEffect") or u:IsA("SunRaysEffect")))
            then
              if XF[u] == nil then
                XF[u] = u["Enabled"]
              end
              u["Enabled"] = false
            end
          end
        end
      else
        for j, u in pairs(XF) do
          if j and j["Parent"] then
            pcall(function()
              j["Enabled"] = u
            end)
          end
        end
        table["clear"](XF)
      end
      local e = (u or Y or (d ~= nil))
      if not e and (not OF and not j) then
        return
      end
      vF()
      OF = e
      local S = Z:FindFirstChild("fAst_LightingCC")
      local f = Z:FindFirstChild("fAst_LightingBloom")
      local y = Z:FindFirstChild("fAst_LightingSunRays")
      local V = Z:FindFirstChild("fAst_LightingAtmos")
      local o = (not j) and (I["WorldCustomLight"] == true)
      local A = (not j) and (I["WorldCustomFog"] == true)
      local K = (not j) and (I["WorldCustomColorGrade"] == true)
      if d then
        if not K then
          if not S then
            S = Instance["new"]("ColorCorrectionEffect")
            S["Name"] = "fAst_LightingCC"
            S["Parent"] = Z
          end
          S["Enabled"] = true
          S["TintColor"] = d["tint"]
          S["Saturation"] = d["sat"]
          S["Contrast"] = d["contrast"] or 0.12
          S["Brightness"] = u and 0.06 or 0.03
        elseif S then
          S["Enabled"] = false
        end
        if not f then
          f = Instance["new"]("BloomEffect")
          f["Name"] = "fAst_LightingBloom"
          f["Parent"] = Z
        end
        f["Enabled"] = true
        f["Intensity"] = 0.96
        f["Size"] = 36
        f["Threshold"] = 0.8
        if not y then
          y = Instance["new"]("SunRaysEffect")
          y["Name"] = "fAst_LightingSunRays"
          y["Parent"] = Z
        end
        y["Enabled"] = true
        y["Intensity"] = 0.18
        y["Spread"] = 0.88
        Z["EnvironmentDiffuseScale"] = 0.55
        Z["EnvironmentSpecularScale"] = 1
      else
        if S then
          S:Destroy()
        end
        if f then
          f:Destroy()
        end
        if y then
          y:Destroy()
        end
        if V then
          V:Destroy()
        end
        Z["EnvironmentDiffuseScale"] = hF["EnvironmentDiffuseScale"] or 0.22
        Z["EnvironmentSpecularScale"] = hF["EnvironmentSpecularScale"] or 1
      end
      if u and d then
        if not o then
          Z["Brightness"] = d["brightness"] + 0.55
          Z["ClockTime"] = d["clockTime"]
          if Z["GlobalShadows"] ~= false then
            Z["GlobalShadows"] = false
          end
        end
        Z["Ambient"] = d["ambient"]:Lerp(Color3["fromRGB"](225, 225, 235), 0.46)
        Z["OutdoorAmbient"] = d["outdoor"]:Lerp(Color3["fromRGB"](235, 235, 245), 0.38)
      elseif u then
        if not o then
          Z["Brightness"] = 2.5
          Z["ClockTime"] = 14
          if Z["GlobalShadows"] ~= false then
            Z["GlobalShadows"] = false
          end
        end
        Z["Ambient"] = Color3["fromRGB"](180, 180, 180)
        Z["OutdoorAmbient"] = Color3["fromRGB"](180, 180, 180)
      elseif d then
        if not o then
          Z["Brightness"] = d["brightness"]
          Z["ClockTime"] = d["clockTime"]
          if not I["FPSBoost"] and Z["GlobalShadows"] ~= hF["GlobalShadows"] then
            Z["GlobalShadows"] = hF["GlobalShadows"]
          end
        end
        Z["Ambient"] = d["ambient"]
        Z["OutdoorAmbient"] = d["outdoor"]
      else
        if not o then
          Z["Brightness"] = hF["Brightness"]
          Z["ClockTime"] = hF["ClockTime"]
          if not I["FPSBoost"] then
            Z["GlobalShadows"] = hF["GlobalShadows"]
          end
        end
        Z["Ambient"] = hF["Ambient"]
        Z["OutdoorAmbient"] = hF["OutdoorAmbient"]
      end
      local g = WF["_clouds"]
      if A then
      elseif d then
        Z["FogColor"] = d["fogCol"]
        Z["FogStart"] = Y and 100000 or 140
        Z["FogEnd"] = Y and 100000 or d["fogEnd"]
        local j = false
        for u, F in ipairs(Z:GetChildren()) do
          if F:IsA("Atmosphere") and F["Name"] ~= "fAst_WorldAtmos" then
            j = true
            F["Color"] = d["atmosCol"]
            F["Decay"] = d["atmosDecay"]
            F["Density"] = Y and 0.12 or 0.34
            F["Offset"] = 0.22
            F["Haze"] = Y and 1.75 or 2.25
            F["Glare"] = Y and 0.65 or 0.9
          end
        end
        if not j then
          V = Instance["new"]("Atmosphere")
          V["Name"] = "fAst_LightingAtmos"
          V["Color"] = d["atmosCol"]
          V["Decay"] = d["atmosDecay"]
          V["Density"] = Y and 0.12 or 0.34
          V["Offset"] = 0.22
          V["Haze"] = Y and 1.75 or 2.25
          V["Glare"] = Y and 0.65 or 0.9
          V["Parent"] = Z
        end
        if g and (g["obj"] and g["obj"]["Parent"]) then
          g["obj"]["Enabled"] = true
          g["obj"]["Color"] = d["cloudCol"]
          g["obj"]["Cover"] = 0.68
          g["obj"]["Density"] = 0.38
        end
      elseif Y or u then
        Z["FogStart"] = 100000
        Z["FogEnd"] = 100000
        for j, u in ipairs(Z:QueryDescendants("Atmosphere")) do
          if u:IsA("Atmosphere") and u["Name"] ~= "fAst_WorldAtmos" then
            u["Density"] = 0
            u["Haze"] = 0
            u["Glare"] = 0
          end
        end
        if g and (g["obj"] and g["obj"]["Parent"]) then
          g["obj"]["Color"] = g["Color"]
        end
      else
        Z["FogColor"] = hF["FogColor"] or Color3["fromRGB"](192, 192, 192)
        Z["FogStart"] = hF["FogStart"]
        Z["FogEnd"] = hF["FogEnd"]
        for j, u in pairs(WF) do
          if j ~= "_clouds" and (j and (j["Parent"] and j["Name"] ~= "fAst_WorldAtmos")) then
            j["Density"] = u["Density"]
            j["Offset"] = u["Offset"]
            j["Color"] = u["Color"]
            j["Decay"] = u["Decay"]
            j["Haze"] = u["Haze"]
            j["Glare"] = u["Glare"]
          end
        end
        if g and (g["obj"] and g["obj"]["Parent"]) then
          g["obj"]["Enabled"] = g["Enabled"]
          g["obj"]["Color"] = g["Color"]
          g["obj"]["Cover"] = g["Cover"]
          g["obj"]["Density"] = g["Density"]
        end
      end
      if not j and (_G["_fAstApplyWorldCustom"] and (o or A or K or I["WorldCustomSky"])) then
        pcall(_G["_fAstApplyWorldCustom"], false)
      end
    end)
  end
  _G["_fAstAdapterRefreshLighting"] = qF
  local function bF(j, u, Y, F)
    if not j or not j["Parent"] then
      return
    end
    local d = u or 0.0015
    local e = { j }
    local S = 1
    local f = os["clock"]()
    local y = 0
    while S > 0 do
      if F and not F() then
        return
      end
      local j = e[S]
      e[S] = nil
      S = S - 1
      if j and j["Parent"] then
        if (os["clock"]() - f) >= d then
          task["wait"]()
          f = os["clock"]()
          if F and not F() then
            return
          end
        end
        local u, V = pcall(j["GetChildren"], j)
        if u and V then
          for j = 1, #V, 1 do
            local u = V[j]
            if u and u["Parent"] then
              y = y + 1
              local j = Y(u)
              if j ~= true then
                S = S + 1
                e[S] = u
              end
              if y % 64 == 0 or (os["clock"]() - f) >= d then
                task["wait"]()
                f = os["clock"]()
                if F and not F() then
                  return
                end
              end
            end
          end
        end
      end
    end
  end
  local kF = setmetatable({}, { ["__mode"] = "k" })
  local mF = setmetatable({}, { ["__mode"] = "k" })
  local tF = nil
  local function zF(j)
    local u = j:lower()
    return u == "plant"
      or u:find("grass")
      or u:find("bush")
      or u:find("foliage")
      or u:find("weed")
      or u:find("shrub")
      or u:find("fern")
      or u:find("moss")
      or u:find("vine")
      or u:find("clover")
      or u:find("leaf")
      or u:find("leaves")
  end
  local function lF(j)
    if not j or not j["Parent"] then
      return
    end
    if j:IsA("BasePart") then
      if j["CanCollide"] then
        return
      end
      if mF[j] == nil then
        mF[j] = { ["trans"] = j["Transparency"], ["shadow"] = j["CastShadow"] }
      end
      j["Transparency"] = 1
      j["CastShadow"] = false
    elseif j:IsA("Decal") or j:IsA("Texture") then
      if j["Parent"]:IsA("BasePart") and j["Parent"]["CanCollide"] then
        return
      end
      if mF[j] == nil then
        mF[j] = { ["trans"] = j["Transparency"] }
      end
      j["Transparency"] = 1
    elseif j:IsA("ParticleEmitter") then
      if mF[j] == nil then
        mF[j] = { ["enabled"] = j["Enabled"] }
      end
      j["Enabled"] = false
    end
  end
  local function rF(j)
    local u = (j ~= nil) and j or (I["RemoveGrass"] == true)
    pcall(function()
      local j = workspace:FindFirstChildOfClass("Terrain")
      if j then
        if u then
          if tF == nil then
            tF = j["Decoration"]
          end
          j["Decoration"] = false
        elseif not I["FPSBoost"] and tF ~= nil then
          j["Decoration"] = tF
          tF = nil
        end
      end
    end)
    if u then
      local j = workspace:FindFirstChild("Map") or workspace:FindFirstChild("GameMap") or workspace
      bF(j, 0.0012, function(j)
        if zF(j["Name"]) then
          if j:IsA("Model") or j:IsA("Folder") then
            bF(j, 0.0012, function(j)
              lF(j)
            end)
            return true
          else
            lF(j)
          end
        end
      end)
    else
      for j, u in pairs(mF) do
        if j and j["Parent"] then
          pcall(function()
            if j:IsA("BasePart") then
              j["Transparency"] = u["trans"]
              j["CastShadow"] = u["shadow"]
            elseif j:IsA("Decal") or j:IsA("Texture") then
              j["Transparency"] = u["trans"]
            elseif j:IsA("ParticleEmitter") then
              j["Enabled"] = u["enabled"]
            end
          end)
        end
      end
      table["clear"](mF)
    end
  end
  _G["_fAstAdapterRefreshRemoveGrass"] = rF
  local function wF(j)
    local u = (j ~= nil) and j or (I["RemoveVisualEffects"] == true)
    if u then
      local j = workspace["CurrentCamera"]
      local u = workspace:FindFirstChild("Map") or workspace:FindFirstChild("GameMap") or workspace
      bF(u, 0.0012, function(u)
        if j and u == j then
          return true
        end
        local Y = N["Character"]
        if Y and (u == Y or u:IsDescendantOf(Y)) then
          return true
        end
        if u["Name"]:sub(1, 5) == "fAst_" then
          return true
        end
        if
          u:IsA("ParticleEmitter")
          or u:IsA("Trail")
          or u:IsA("Beam")
          or u:IsA("Fire")
          or u:IsA("Smoke")
          or u:IsA("Sparkles")
        then
          if u["Enabled"] then
            kF[u] = true
            u["Enabled"] = false
          end
        end
      end)
      pcall(function()
        local j = N:FindFirstChild("PlayerGui")
        if j then
          local u = j:FindFirstChild("Killerblood")
          if u then
            u["Enabled"] = false
          end
          local Y = j:FindFirstChild("Darkness")
          if Y then
            Y["Enabled"] = false
          end
        end
      end)
    else
      for j in pairs(kF) do
        if j and j["Parent"] then
          pcall(function()
            j["Enabled"] = true
          end)
        end
      end
      table["clear"](kF)
      pcall(function()
        local j = N:FindFirstChild("PlayerGui")
        if j then
          local u = j:FindFirstChild("Killerblood")
          if u then
            u["Enabled"] = true
          end
          local Y = j:FindFirstChild("Darkness")
          if Y then
            Y["Enabled"] = true
          end
        end
      end)
    end
  end
  _G["_fAstAdapterRefreshVisualEffects"] = wF
  local QF = {}
  local function pF(j)
    local u = (j ~= nil) and j or (I["FPSBoost"] == true)
    pcall(function()
      if u then
        if setfpscap then
          setfpscap(999)
        end
        if set_fps_cap then
          set_fps_cap(999)
        end
      end
    end)
    pcall(function()
      local j = workspace:FindFirstChildOfClass("Terrain")
      if j then
        if j["Decoration"] ~= not u then
          j["Decoration"] = not u
        end
        local Y = u and 0 or 0.15
        if math["abs"](j["WaterWaveSize"] - Y) > 0.001 then
          j["WaterWaveSize"] = Y
        end
        local F = u and 0 or 10
        if math["abs"](j["WaterWaveSpeed"] - F) > 0.001 then
          j["WaterWaveSpeed"] = F
        end
      end
      if Z["GlobalShadows"] ~= not u then
        if u then
          task["wait"]()
        end
        Z["GlobalShadows"] = not u
      end
      for j, Y in ipairs(Z:GetChildren()) do
        if Y["Name"]:sub(1, 5) ~= "fAst_" and (Y:IsA("PostEffect") or Y:IsA("Clouds")) then
          if u then
            if Y["Enabled"] then
              QF[Y] = true
              Y["Enabled"] = false
            end
          else
            if QF[Y] then
              Y["Enabled"] = true
            end
          end
        end
      end
      if not u then
        table["clear"](QF)
      end
    end)
    pcall(qF)
  end
  _G["_fAstAdapterRefreshFPSBoost"] = pF
  local function HF()
    if not I["RemoveVisualEffects"] then
      return
    end
    pcall(function()
      local j = N:FindFirstChild("PlayerGui")
      if j then
        local u = j:FindFirstChild("Killerblood")
        if u and u["Enabled"] then
          u["Enabled"] = false
        end
        local Y = j:FindFirstChild("Darkness")
        if Y and Y["Enabled"] then
          Y["Enabled"] = false
        end
      end
    end)
  end
  local function TF()
    if not I["FPSBoost"] then
      return
    end
    pcall(function()
      local j = workspace:FindFirstChildOfClass("Terrain")
      if j and j["Decoration"] then
        j["Decoration"] = false
      end
      if Z["GlobalShadows"] ~= false then
        Z["GlobalShadows"] = false
      end
      local u = I["LightingPreset"] and EF[I["LightingPreset"]] ~= nil
      for j, Y in ipairs(Z:GetChildren()) do
        if Y["Name"]:sub(1, 5) ~= "fAst_" and (Y:IsA("PostEffect") or (not u and Y:IsA("Clouds"))) then
          if Y["Enabled"] then
            QF[Y] = true
            Y["Enabled"] = false
          end
        end
      end
    end)
  end
  do
    local j = 0
    local function u()
      local j = 0
      for u in pairs(mF) do
        if not u or not u["Parent"] then
          mF[u] = nil
        end
        j = j + 1
        if j % 400 == 0 then
          task["wait"]()
        end
      end
      for u in pairs(kF) do
        if not u or not u["Parent"] then
          kF[u] = nil
        end
        j = j + 1
        if j % 400 == 0 then
          task["wait"]()
        end
      end
      for j in pairs(QF) do
        if not j or not j["Parent"] then
          QF[j] = nil
        end
      end
    end
    local Y = false
    local F = 0
    local d = nil
    local e = nil
    local function S()
      local j = (I["RemoveGrass"] == true)
      local u = (I["RemoveVisualEffects"] == true)
      if j then
        pcall(function()
          local j = workspace:FindFirstChildOfClass("Terrain")
          if j then
            if tF == nil then
              tF = j["Decoration"]
            end
            if j["Decoration"] ~= false then
              j["Decoration"] = false
            end
          end
        end)
      end
      if u then
        pcall(function()
          local j = N:FindFirstChild("PlayerGui")
          if j then
            local u = j:FindFirstChild("Killerblood")
            if u then
              u["Enabled"] = false
            end
            local Y = j:FindFirstChild("Darkness")
            if Y then
              Y["Enabled"] = false
            end
          end
        end)
      end
      if j or u then
        local Y = workspace:FindFirstChild("Map") or workspace:FindFirstChild("GameMap")
        if Y then
          local F = (j and "1" or "0") .. (u and "1" or "0")
          if d == Y and e == F then
            return
          end
          d = Y
          e = F
          while _G["_fAstScanningMap"] do
            task["wait"](0.2)
          end
          if not Y["Parent"] then
            return
          end
          local S = 0
          local f = {}
          local function y(j)
            local u = j
            local Y = nil
            while u and u ~= workspace do
              local j = f[u]
              if j ~= nil then
                if Y then
                  for B, P in ipairs(Y) do
                    f[P] = j
                  end
                end
                return j
              end
              local F = u["Name"]:lower()
              if F:find("pallet", 1, true) or R:HasTag(u, "pallet") then
                f[u] = true
                if Y then
                  for j, B in ipairs(Y) do
                    f[B] = true
                  end
                end
                return true
              end
              Y = Y or {}
              Y[#Y + 1] = u
              u = u["Parent"]
            end
            if Y then
              for j, B in ipairs(Y) do
                f[B] = false
              end
            end
            return false
          end
          bF(Y, 0.0008, function(F)
            if not Y["Parent"] then
              return true
            end
            if j and zF(F["Name"]) then
              if not (F:IsA("Model") or F:IsA("Folder")) then
                lF(F)
                S = S + 1
              end
            end
            if
              u
              and (
                F:IsA("ParticleEmitter")
                or F:IsA("Trail")
                or F:IsA("Beam")
                or F:IsA("Fire")
                or F:IsA("Smoke")
                or F:IsA("Sparkles")
              )
            then
              if F["Enabled"] then
                kF[F] = true
                F["Enabled"] = false
                S = S + 1
              end
            end
            if S >= 4 then
              S = 0
              task["wait"]()
            end
          end)
        end
      end
    end
    local function f()
      if Y then
        return
      end
      Y = true
      local j = _G["_fAstMapSpawningUntil"] or 0
      if j > tick() then
        task["wait"](math["min"]((j - tick()) + 3.2, 7.5))
      end
      F = tick()
      pcall(function()
        u()
        task["wait"]()
        S()
        task["wait"]()
        local j = false
        if I["FPSBoost"] then
          pcall(pF, true)
          j = true
        end
        if
          not j
          and (
            I["Fullbright"]
            or I["RemoveFog"]
            or I["NoBlur"]
            or (I["LightingPreset"] and I["LightingPreset"] ~= "None")
            or I["WorldCustomLight"]
            or I["WorldCustomFog"]
            or I["WorldCustomColorGrade"]
            or I["WorldCustomSky"]
          )
        then
          pcall(qF)
        end
      end)
      Y = false
    end
    _G["_fAstRunGraphicsPass"] = f
    local function y()
      if
        not (
          I["RemoveGrass"]
          or I["RemoveVisualEffects"]
          or I["FPSBoost"]
          or I["Fullbright"]
          or I["RemoveFog"]
          or I["NoBlur"]
          or (I["LightingPreset"] and I["LightingPreset"] ~= "None")
          or I["WorldCustomLight"]
          or I["WorldCustomFog"]
          or I["WorldCustomColorGrade"]
          or I["WorldCustomSky"]
        )
      then
        return
      end
      if (tick() - F) < 6 then
        return
      end
      j = j + 1
      local u = j
      task["delay"](7.5, function()
        if j ~= u then
          return
        end
        task["spawn"](f)
      end)
    end
    table["insert"](
      c,
      workspace["ChildAdded"]:Connect(function(j)
        if j and (j["Name"] == "Map" or j["Name"] == "GameMap" or j["Name"] == "Mazes") then
          _G["_fAstMapSpawningUntil"] = tick() + 4.5
          if j["Name"] ~= "Mazes" then
            y()
          end
        end
      end)
    )
    pcall(function()
      table["insert"](
        c,
        (J:GetAttributeChangedSignal("RoundInProgress")):Connect(function()
          if J:GetAttribute("RoundInProgress") == true then
            _G["_fAstMapSpawningUntil"] = math["max"](_G["_fAstMapSpawningUntil"] or 0, tick() + 5)
            y()
          end
        end)
      )
    end)
    pcall(function()
      table["insert"](
        c,
        (N:GetPropertyChangedSignal("Team")):Connect(function()
          _G["_fAstMapSpawningUntil"] = math["max"](_G["_fAstMapSpawningUntil"] or 0, tick() + 4)
          y()
        end)
      )
    end)
    if
      workspace:FindFirstChild("Map")
      or workspace:FindFirstChild("GameMap")
      or workspace:FindFirstChild("Mazes")
      or J:GetAttribute("RoundInProgress") == true
    then
      _G["_fAstMapSpawningUntil"] = math["max"](_G["_fAstMapSpawningUntil"] or 0, tick() + 3.5)
    end
  end
  local aF = nil
  local CF = 0
  local function iF()
    local j = workspace["CurrentCamera"]
    if not j then
      return nil
    end
    if not aF or not aF["Parent"] or aF["Parent"] ~= j then
      local u = j:FindFirstChild("ViolanceDistrict_ESP_Storage")
      if u then
        aF = u
      else
        aF = Instance["new"]("Folder")
        aF["Name"] = "ViolanceDistrict_ESP_Storage"
        aF["Parent"] = j
      end
    end
    return aF
  end
  local jc = nil
  local function Bc()
    local j, u = pcall(function()
      return jc ~= nil and jc["Parent"] ~= nil
    end)
    if not j or not u then
      local j = x()
      local u, Y = pcall(function()
        return j:FindFirstChild("fAst_ESP_Labels")
      end)
      if u and Y then
        jc = Y
        pcall(function()
          jc["AutoLocalize"] = false
        end)
      else
        jc = Instance["new"]("ScreenGui")
        jc["Name"] = "fAst_ESP_Labels"
        jc["ResetOnSpawn"] = false
        jc["DisplayOrder"] = 15
        jc["IgnoreGuiInset"] = true
        jc["AutoLocalize"] = false
        local u = pcall(function()
          jc["Parent"] = j
        end)
        if not u then
          local j = o["LocalPlayer"]
          local u = j and (j:FindFirstChild("PlayerGui") or j:FindFirstChildOfClass("PlayerGui"))
          if u then
            jc["Parent"] = u
          end
        end
      end
    end
    return jc
  end
  local function Pc(j)
    if u[j] then
      if u[j]["highlight"] then
        pcall(function()
          u[j]["highlight"]:Destroy()
        end)
      end
      if u[j]["boxAdornment"] then
        pcall(function()
          u[j]["boxAdornment"]:Destroy()
        end)
      end
      if u[j]["selectionBox"] then
        pcall(function()
          u[j]["selectionBox"]:Destroy()
        end)
      end
      if u[j]["billboard"] then
        pcall(function()
          u[j]["billboard"]:Destroy()
        end)
      end
      if u[j]["label"] then
        pcall(function()
          u[j]["label"]:Destroy()
        end)
      end
      if u[j]["bottomLabel"] then
        pcall(function()
          u[j]["bottomLabel"]:Destroy()
        end)
      end
      u[j] = nil
    end
  end
  local function Mc(j)
    local u = workspace["CurrentCamera"]
    if not u then
      return 0, 0, false
    end
    local Y, F = u:WorldToViewportPoint(j)
    if not F or Y["Z"] <= 0.1 then
      return 0, 0, false
    end
    return Y["X"], Y["Y"], true
  end
  local function uc(j, Y, F, d, e, S, f)
    if not Y then
      return
    end
    local y = iF()
    if not y then
      return
    end
    if u[j] then
      Pc(j)
    end
    e = e or Vector3["new"](0, 2.5, 0)
    f = f or (Y:IsA("BasePart") and Y) or Y:FindFirstChildWhichIsA("BasePart", true)
    local V, o, A
    if S then
      local u = f or Y
      if u then
        local Y = u:FindFirstChild("fAst_BHA_" .. j)
        while Y do
          pcall(function()
            Y:Destroy()
          end)
          Y = u:FindFirstChild("fAst_BHA_" .. j)
        end
      end
      o = Instance["new"]("BoxHandleAdornment")
      o["Name"] = "fAst_BHA_" .. j
      o["Adornee"] = f or Y
      local F = (f and (f:IsA("BasePart") and f["Size"]))
        or (Y:IsA("BasePart") and Y["Size"])
        or Vector3["new"](4.5, 3, 1)
      o["Size"] =
        Vector3["new"](math["clamp"](F["X"], 0.5, 8), math["clamp"](F["Y"], 0.5, 5), math["clamp"](F["Z"], 0.5, 3))
      o["Color3"] = d
      o["Transparency"] = 0.48
      o["AlwaysOnTop"] = true
      o["ZIndex"] = 5
      o["Parent"] = f or Y
    elseif j:find("^Killer_") or j:find("^Surv_") or j:find("^Gen_") then
      V = Instance["new"]("Highlight")
      V["Name"] = "fAst_HL_" .. j
      if j:find("^Killer_") then
        V["FillColor"] = Color3["fromRGB"](220, 0, 0)
        V["OutlineColor"] = I["KillerColor"]
        V["FillTransparency"] = 0.5
        V["OutlineTransparency"] = 0.02
      else
        V["FillColor"] = d
        V["OutlineColor"] = d
        V["FillTransparency"] = 0.76
        V["OutlineTransparency"] = 0.04
      end
      V["DepthMode"] = Enum["HighlightDepthMode"]["AlwaysOnTop"]
      V["Adornee"] = Y
      V["Parent"] = (j:find("^Killer_") or j:find("^Surv_")) and y or Y
    elseif j:find("^Pallet_") or j:find("^Halloween_") then
      local u = f or (Y:IsA("BasePart") and Y) or Y:FindFirstChildWhichIsA("BasePart", true)
      if j:find("^Pallet_") then
        local j = Y:FindFirstChild("Intact")
        local F = j and (j:FindFirstChild("Pallet") or j:FindFirstChildWhichIsA("BasePart", true))
        if F and F:IsA("BasePart") then
          u = F
        end
      end
      if u and u:IsA("BasePart") then
        o = Instance["new"]("BoxHandleAdornment")
        o["Name"] = "fAst_BHA_" .. j
        o["Adornee"] = u
        local Y = u["Size"]
        o["Size"] =
          Vector3["new"](math["clamp"](Y["X"], 0.8, 10), math["clamp"](Y["Y"], 0.4, 8), math["clamp"](Y["Z"], 0.8, 10))
        o["Color3"] = d
        o["Transparency"] = 0.58
        o["AlwaysOnTop"] = true
        o["ZIndex"] = 4
        o["Parent"] = u
      else
        A = Instance["new"]("SelectionBox")
        A["Name"] = "fAst_SB_" .. j
        A["Adornee"] = f or Y
        A["Color3"] = d
        A["SurfaceColor3"] = d
        A["SurfaceTransparency"] = 0.72
        A["LineThickness"] = 0.06
        A["Parent"] = f or Y
      end
    else
      A = Instance["new"]("SelectionBox")
      A["Name"] = "fAst_SB_" .. j
      A["Adornee"] = f or Y
      A["Color3"] = d
      A["SurfaceColor3"] = d
      A["SurfaceTransparency"] = 0.82
      A["LineThickness"] = 0.05
      A["Parent"] = f or Y
    end
    local K = 450
    local g = Vector3["new"](0, 1.8, 0)
    if j:find("^Window_") then
      K = 280
      g = Vector3["new"](0, 0.5, 0)
    elseif j:find("^Pallet_") then
      K = 280
      g = Vector3["new"](0, 0.5, 0)
    elseif j:find("^Halloween_") then
      K = 160
      g = Vector3["new"](0, 0.5, 0)
    elseif j:find("^Gen_") then
      K = 320
      g = Vector3["new"](0, 2.8, 0)
    elseif j:find("^Surv_") then
      K = 450
      g = Vector3["new"](0, 3.1, 0)
    elseif j:find("^Killer_") then
      K = 900
      g = Vector3["new"](0, 3.2, 0)
    end
    local J = j:find("^Surv_") or j:find("^Killer_")
    local U = Bc()
    local n = Instance["new"]("TextLabel")
    n["Name"] = "Label_" .. j
    n["AutoLocalize"] = false
    n["Size"] = J and UDim2["new"](0, 140, 0, 20) or UDim2["new"](0, 115, 0, 17)
    n["AnchorPoint"] = Vector2["new"](0.5, 1)
    n["BackgroundTransparency"] = 1
    n["BorderSizePixel"] = 0
    n["TextColor3"] = d
    n["TextStrokeColor3"] = Color3["fromRGB"](0, 0, 0)
    n["TextStrokeTransparency"] = 0
    n["TextSize"] = J and 14 or 11
    n["Font"] = Enum["Font"]["GothamBold"]
    n["Text"] = F
    n["TextWrapped"] = false
    n["Visible"] = false
    n["Parent"] = U
    local Z = nil
    if J then
      Z = Instance["new"]("TextLabel")
      Z["Name"] = "BottomLabel_" .. j
      Z["AutoLocalize"] = false
      Z["Size"] = UDim2["new"](0, 160, 0, 20)
      Z["AnchorPoint"] = Vector2["new"](0.5, 0)
      Z["BackgroundTransparency"] = 1
      Z["BorderSizePixel"] = 0
      Z["TextColor3"] = d
      Z["TextStrokeColor3"] = Color3["fromRGB"](0, 0, 0)
      Z["TextStrokeTransparency"] = 0
      Z["TextSize"] = 14
      Z["Font"] = Enum["Font"]["GothamBold"]
      Z["Text"] = F
      Z["TextWrapped"] = false
      Z["Visible"] = false
      Z["Parent"] = U
    end
    u[j] = {
      ["id"] = j,
      ["highlight"] = V,
      ["boxAdornment"] = o,
      ["selectionBox"] = A,
      ["label"] = n,
      ["bottomLabel"] = Z,
      ["target"] = Y,
      ["posPart"] = f,
      ["baseText"] = F,
      ["color"] = d,
      ["maxDist"] = K,
      ["baseOffset"] = g,
    }
    return u[j]
  end
  local function Yc()
    local j = N["Character"]
    for u, Y in pairs(u) do
      local F = false
      if Y["target"] and (j and (Y["target"] == j or Y["target"]:IsDescendantOf(j))) then
        F = true
      end
      if Y["isPlayer"] then
        if not Y["player"] or not Y["player"]["Parent"] then
          F = true
        else
          local j = Y["player"]["Team"] and Y["player"]["Team"]["Name"]:lower() or ""
          if j:find("spectator") or j:find("lobby") then
            F = true
          elseif Y["player"]:GetAttribute("IsDead") == true or Y["player"]:GetAttribute("Dead") == true then
            F = true
          elseif
            not Y["player"]["Character"]
            or not Y["player"]["Character"]["Parent"]
            or not Y["player"]["Character"]:IsDescendantOf(workspace)
          then
            F = true
          elseif Y["target"] and Y["target"] ~= Y["player"]["Character"] then
            F = true
          else
            local j = Y["player"]["Character"]:FindFirstChild("HumanoidRootPart")
            if j and j["Position"]["Y"] > 500 then
              F = true
            else
              local j = Y["player"]["Character"]:FindFirstChildOfClass("Humanoid")
              if j and j["Health"] <= 0 then
                F = true
              end
            end
          end
        end
      else
        if not Y["target"] or not Y["target"]["Parent"] or not Y["target"]:IsDescendantOf(workspace) then
          F = true
        end
      end
      if not F then
        if
          (Y["highlight"] and not Y["highlight"]["Parent"])
          or (Y["boxAdornment"] and not Y["boxAdornment"]["Parent"])
          or (Y["selectionBox"] and not Y["selectionBox"]["Parent"])
          or (Y["label"] and not Y["label"]["Parent"])
        then
          F = true
        end
      end
      if F then
        Pc(u)
      end
    end
    local Y = Bc()
    if Y then
      local j = {}
      for u, Y in pairs(u) do
        if Y["label"] then
          j[Y["label"]] = true
        end
        if Y["bottomLabel"] then
          j[Y["bottomLabel"]] = true
        end
      end
      for u, Y in ipairs(Y:GetChildren()) do
        if Y:IsA("TextLabel") and ((Y["Name"]:find("^Label_") or Y["Name"]:find("^BottomLabel_")) and not j[Y]) then
          pcall(function()
            Y:Destroy()
          end)
        end
      end
    end
  end
  local Fc, dc
  do
    local j, u = nil, 0
    Fc = function()
      local Y = tick()
      if j ~= nil and (Y - u) < 0.25 then
        return j
      end
      u = Y
      if
        not workspace:FindFirstChild("Map")
        and not workspace:FindFirstChild("GameMap")
        and not workspace:FindFirstChild("Mazes")
      then
        j = true
        return true
      end
      local F = N["Character"]
      if F and F["PrimaryPart"] then
        if F["PrimaryPart"]["Position"]["Y"] > 500 then
          j = true
          return true
        end
      end
      local d = N["Team"] and N["Team"]["Name"]:lower() or ""
      if d:find("lobby") then
        j = true
        return true
      end
      j = false
      return false
    end
    local Y, F = nil, 0
    dc = function()
      local j = tick()
      if Y ~= nil and (j - F) < 0.25 then
        return Y
      end
      F = j
      if
        workspace:FindFirstChild("Map")
        or workspace:FindFirstChild("GameMap")
        or workspace:FindFirstChild("Mazes")
      then
        Y = true
        return true
      end
      if J:GetAttribute("RoundInProgress") == true then
        Y = true
        return true
      end
      Y = false
      return false
    end
  end
  local function ec()
    local j = dc()
    local Y = j and (I["ShowName"] or I["ShowDistance"])
    for u, F in pairs(u) do
      local d = false
      if j then
        if u:find("^Killer_") then
          d = (I["KillerESP"] == true)
        elseif u:find("^Surv_") then
          d = (I["SurvivorESP"] == true)
        elseif u:find("^Gen_") then
          d = (I["GenESP"] == true)
        elseif u:find("^Pallet_") then
          d = (I["PalletESP"] == true)
        elseif u:find("^Window_") then
          d = (I["WindowESP"] == true)
        elseif u:find("^Halloween_") then
          d = (I["HalloweenESP"] == true)
        elseif u:find("^Trap_") then
          d = (I["TrapESP"] == true)
        elseif u:find("^Hook_") or u:find("^Hatch_") or u:find("^Gate_") then
          d = (I["HookHatchESP"] == true)
        end
      end
      if F["highlight"] then
        if F["highlight"]["Enabled"] ~= d then
          F["highlight"]["Enabled"] = d
        end
        if u:find("^Killer_") then
          local j = Color3["fromRGB"](220, 0, 0)
          local u = I["ChamsEnabled"] and (1 - (math["clamp"](tonumber(I["ChamsOpacity"]) or 35, 0, 100) / 100)) or 0.55
          if F["highlight"]["FillColor"] ~= j then
            F["highlight"]["FillColor"] = j
          end
          if F["highlight"]["OutlineColor"] ~= I["KillerColor"] then
            F["highlight"]["OutlineColor"] = I["KillerColor"]
          end
          if math["abs"](F["highlight"]["FillTransparency"] - u) > 0.005 then
            F["highlight"]["FillTransparency"] = u
          end
        elseif I["ChamsEnabled"] and u:find("^Surv_") then
          local j = Color3["fromRGB"](I["ChamsColorR"] or 140, I["ChamsColorG"] or 90, I["ChamsColorB"] or 255)
          local u = 1 - (math["clamp"](tonumber(I["ChamsOpacity"]) or 35, 0, 100) / 100)
          if F["highlight"]["FillColor"] ~= j then
            F["highlight"]["FillColor"] = j
          end
          if F["highlight"]["OutlineColor"] ~= j then
            F["highlight"]["OutlineColor"] = j
          end
          if math["abs"](F["highlight"]["FillTransparency"] - u) > 0.005 then
            F["highlight"]["FillTransparency"] = u
          end
        elseif u:find("^Surv_") then
          if F["highlight"]["FillColor"] ~= I["SurvivorColor"] then
            F["highlight"]["FillColor"] = I["SurvivorColor"]
          end
          if F["highlight"]["OutlineColor"] ~= I["SurvivorColor"] then
            F["highlight"]["OutlineColor"] = I["SurvivorColor"]
          end
          if math["abs"](F["highlight"]["FillTransparency"] - 0.76) > 0.005 then
            F["highlight"]["FillTransparency"] = 0.76
          end
        end
      end
      if F["boxAdornment"] and F["boxAdornment"]["Visible"] ~= d then
        F["boxAdornment"]["Visible"] = d
      end
      if F["selectionBox"] and F["selectionBox"]["Visible"] ~= d then
        F["selectionBox"]["Visible"] = d
      end
      local e = d and (Y or F["alwaysShowLabel"] == true)
      if F["billboard"] and F["billboard"]["Enabled"] ~= e then
        F["billboard"]["Enabled"] = e
      end
      if F["label"] and F["label"]["Visible"] ~= e then
        F["label"]["Visible"] = e
      end
    end
  end
  local Sc = {}
  local fc = nil
  _G["__fAstZombieKnown"] = setmetatable({}, { ["__mode"] = "k" })
  _G["__fAstZombieSeeded"] = false
  _G["__fAstExtraStepTick"] = 0
  table["insert"](
    c,
    workspace["ChildAdded"]:Connect(function(j)
      if I["ZombieESP"] ~= true then
        return
      end
      if (_G["_fAstMapSpawningUntil"] or 0) > tick() then
        return
      end
      if j and (j:IsA("Model") and (j["Name"] ~= "Map" and (j["Name"] ~= "GameMap" and j["Name"] ~= "Mazes"))) then
        if not o:GetPlayerFromCharacter(j) and j:FindFirstChildOfClass("Humanoid") then
          local u = string["lower"](j["Name"])
          local Y = R:HasTag(j, "049-2")
            or R:HasTag(j, "Zombie")
            or R:HasTag(j, "zombie")
            or R:HasTag(j, "SCP-049-2")
            or R:HasTag(j, "049_2")
            or u:find("zombie", 1, true)
            or u:find("049-2", 1, true)
            or u:find("049_2", 1, true)
          if Y then
            _G["__fAstZombieKnown"][j] = true
          end
        end
      end
    end)
  )
  pcall(function()
    table["insert"](
      c,
      (R:GetInstanceAddedSignal("049-2")):Connect(function(j)
        local u = j:IsA("Model") and j or j:FindFirstAncestorOfClass("Model")
        if u then
          _G["__fAstZombieKnown"][u] = true
        end
      end)
    )
  end)
  local yc = 0
  local Vc = 0
  local function oc(j)
    local u = tick()
    local Y = (I["CustomRedStain"] == true)
    local F = (_G["__fAstTrackedGameStains"] ~= nil and next(_G["__fAstTrackedGameStains"]) ~= nil)
    local d = (Y or F) and 0.06 or 0.25
    if not j and (u - (_G["__fAstExtraStepTick"] or 0)) < d then
      return
    end
    _G["__fAstExtraStepTick"] = u
    local e = dc()
    local S = j or (u - yc >= 0.25)
    if S then
      yc = u
      pcall(function()
        local j = N:FindFirstChild("PlayerGui")
        if j and j:FindFirstChild("fAst_SkillCdHUD") then
          j["fAst_SkillCdHUD"]:Destroy()
        end
      end)
    end
    if Y then
      local Y = I["RedStainColorR"] or 180
      local F = I["RedStainColorG"] or 70
      local d = I["RedStainColorB"] or 255
      local e = (Y * 65536 + F * 256) + d
      if _G["__fAstStainColKey"] ~= e or not _G["__fAstStainColCache"] or not _G["__fAstStainSeqCache"] then
        _G["__fAstStainColKey"] = e
        _G["__fAstStainColCache"] = Color3["fromRGB"](Y, F, d)
        _G["__fAstStainSeqCache"] = ColorSequence["new"](_G["__fAstStainColCache"])
      end
      local S = _G["__fAstStainColCache"]
      local f = _G["__fAstStainSeqCache"]
      if not _G["__fAstTrackedGameStains"] then
        _G["__fAstTrackedGameStains"] = {}
      end
      if not _G["__fAstTrackedStainColKey"] then
        _G["__fAstTrackedStainColKey"] = {}
      end
      local y = _G["__fAstTrackedGameStains"]
      local V = _G["__fAstTrackedStainColKey"]
      local function A(j)
        if not j or not j["Parent"] then
          return
        end
        if j["Name"]:sub(1, 5) == "fAst_" then
          return
        end
        if j:IsA("Light") then
          if y[j] == nil then
            y[j] = j["Color"]
          end
          if j["Color"] ~= S then
            pcall(function()
              j["Color"] = S
            end)
          end
        elseif j:IsA("Beam") or j:IsA("ParticleEmitter") then
          if y[j] == nil then
            y[j] = j["Color"]
          end
          if V[j] ~= e then
            V[j] = e
            pcall(function()
              j["Color"] = f
            end)
          end
        elseif j:IsA("BasePart") then
          local u = j["Name"]:lower()
          if u:find("stain", 1, true) or u:find("redsurface", 1, true) then
            if y[j] == nil then
              y[j] = j["Color"]
            end
            if j["Color"] ~= S then
              pcall(function()
                j["Color"] = S
              end)
            end
          end
        end
      end
      for j in pairs(y) do
        if j and j["Parent"] then
          A(j)
        else
          y[j] = nil
          V[j] = nil
        end
      end
      local K = (next(y) ~= nil) and 6 or 4
      if (j or (u - Vc) >= K) and not _G["__fAstStainScanning"] then
        Vc = u
        _G["__fAstStainScanning"] = true
        task["spawn"](function()
          local function j(j)
            if not j or not j["Parent"] then
              return
            end
            local u = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
            if u then
              for j, u in ipairs(u:GetChildren()) do
                if u["Name"]:sub(1, 5) ~= "fAst_" then
                  local j = u["Name"]:lower()
                  if
                    u:IsA("Light")
                    or j:find("stain", 1, true)
                    or j:find("redsurface", 1, true)
                    or j:find("terror", 1, true)
                  then
                    A(u)
                    bF(u, 0.0008, function(j)
                      A(j)
                    end)
                  end
                end
              end
            end
            bF(j, 0.0008, function(j)
              if j["Name"]:sub(1, 5) ~= "fAst_" then
                local u = j["Name"]:lower()
                local Y = u:find("stain", 1, true) or u:find("redsurface", 1, true) or u:find("terror", 1, true)
                if Y then
                  A(j)
                elseif j:IsA("Light") then
                  local u = j["Color"]
                  if y[j] ~= nil or (u["R"] >= 0.6 and (u["G"] <= 0.35 and u["B"] <= 0.35)) then
                    A(j)
                  end
                end
              end
            end)
          end
          pcall(function()
            for u, Y in ipairs(o:GetPlayers()) do
              if Y["Character"] and t(Y) then
                pcall(j, Y["Character"])
              end
            end
            for u, Y in ipairs(R:GetTagged("Killer")) do
              if Y and (Y:IsA("Model") and Y["Parent"]) then
                pcall(j, Y)
              end
            end
            for u, Y in ipairs(workspace:GetChildren()) do
              if Y:IsA("Model") and not o:GetPlayerFromCharacter(Y) then
                local u = Y:FindFirstChild("HumanoidRootPart")
                if
                  u
                  and (
                    u:FindFirstChild("RedSurfaceLight")
                    or u:FindFirstChild("KillerRedStainAttachment")
                    or u:FindFirstChild("KillerRedStain")
                  )
                then
                  pcall(j, Y)
                end
              end
            end
          end)
          _G["__fAstStainScanning"] = false
        end)
      end
    elseif _G["__fAstTrackedGameStains"] and next(_G["__fAstTrackedGameStains"]) ~= nil then
      for j, u in pairs(_G["__fAstTrackedGameStains"]) do
        if j and j["Parent"] then
          pcall(function()
            if typeof(u) == "Color3" or typeof(u) == "ColorSequence" then
              j["Color"] = u
            elseif j:IsA("Light") then
              j["Color"] = Color3["fromRGB"](255, 0, 0)
            end
          end)
        end
        _G["__fAstTrackedGameStains"][j] = nil
      end
    end
    if fc then
      pcall(function()
        fc:Destroy()
      end)
      fc = nil
      table["clear"](Sc)
    end
    if not S then
      return
    end
    if not _G["__fAstZombieESP"] then
      _G["__fAstZombieESP"] = {}
    end
    local f = _G["__fAstZombieESP"]
    if I["ZombieESP"] == true and (e and not Fc()) then
      _G["__fAstZombieSeeded"] = true
      local j = {}
      local u = workspace["CurrentCamera"]
      local Y = {}
      for j, u in ipairs(o:GetPlayers()) do
        if u["Character"] then
          table["insert"](Y, u["Character"])
        end
      end
      local function F(j)
        if not j or not j:IsA("Model") or not j["Parent"] or not j:IsDescendantOf(workspace) then
          return nil
        end
        if j["Name"]:sub(1, 5) == "fAst_" then
          return nil
        end
        if u and j:IsDescendantOf(u) then
          return nil
        end
        if o:GetPlayerFromCharacter(j) then
          return nil
        end
        local F = j["Parent"]
        while F and F ~= workspace do
          local j = string["lower"](F["Name"])
          if
            string["find"](j, "lobby", 1, true)
            or string["find"](j, "preview", 1, true)
            or string["find"](j, "shop", 1, true)
            or string["find"](j, "store", 1, true)
            or string["find"](j, "showcase", 1, true)
            or string["find"](j, "locker", 1, true)
            or string["find"](j, "cutscene", 1, true)
          then
            return nil
          end
          F = F["Parent"]
        end
        for B = 1, #Y, 1 do
          local P = Y[B]
          if j == P or j:IsDescendantOf(P) then
            return nil
          end
        end
        local d = R:HasTag(j, "049-2")
          or R:HasTag(j, "Zombie")
          or R:HasTag(j, "zombie")
          or R:HasTag(j, "SCP-049-2")
          or R:HasTag(j, "049_2")
        if R:HasTag(j, "corpse") or R:HasTag(j, "Corpse") then
          return nil
        end
        local e = string["lower"](j["Name"])
        if string["find"](e, "corpse", 1, true) then
          return nil
        end
        local S = d
          or string["find"](e, "zombie", 1, true) ~= nil
          or string["find"](e, "049-2", 1, true) ~= nil
          or string["find"](e, "049_2", 1, true) ~= nil
          or j:GetAttribute("IsZombie") == true
          or j:GetAttribute("ZombieOwner") ~= nil
          or j:GetAttribute("049-2") == true
        if not S then
          return nil
        end
        if not d and j:GetAttribute("CorpseCreated0492") == true then
          return nil
        end
        if j:GetAttribute("Dead") == true or j:GetAttribute("IsDead") == true or j:GetAttribute("Knocked") == true then
          return nil
        end
        if
          R:HasTag(j, "Killer")
          or j:GetAttribute("MorphedKiller") ~= nil
          or j:GetAttribute("RankedMorphedKiller") ~= nil
          or j:FindFirstChild("Killer")
          or j:FindFirstChild("Lookscriptkiller")
        then
          return nil
        end
        local f = j:FindFirstChildOfClass("Humanoid")
        if not f or f["Health"] <= 0 then
          return nil
        end
        if f:GetState() == Enum["HumanoidStateType"]["Dead"] then
          return nil
        end
        local y = j:FindFirstChild("HumanoidRootPart")
          or j:FindFirstChild("Torso")
          or j:FindFirstChild("UpperTorso")
          or j:FindFirstChild("Head")
          or j["PrimaryPart"]
          or j:FindFirstChildWhichIsA("BasePart")
        if not y or not y:IsA("BasePart") then
          return nil
        end
        if y["Position"]["Y"] > 500 or y["Position"]["Y"] < -200 then
          return nil
        end
        return y
      end
      local function d(u)
        if not u or not u["Parent"] then
          return
        end
        local Y = u:IsA("Model") and u or u:FindFirstAncestorOfClass("Model")
        if not Y or j[Y] then
          return
        end
        local d = F(Y)
        if d then
          j[Y] = d
        end
      end
      local function e(u)
        if not u then
          return
        end
        for u, Y in ipairs(u:GetChildren()) do
          if Y:IsA("Model") and (not j[Y] and Y:FindFirstChildOfClass("Humanoid")) then
            d(Y)
          end
        end
      end
      for j, B in ipairs({ "049-2", "Zombie", "zombie", "SCP-049-2", "049_2" }) do
        for j, B in ipairs(R:GetTagged(B)) do
          d(B)
        end
      end
      for u in pairs(_G["__fAstZombieKnown"]) do
        if not u or not u["Parent"] then
          _G["__fAstZombieKnown"][u] = nil
        elseif not j[u] then
          d(u)
        end
      end
      local S = tick()
      if (S - (_G["__fAstLastZombieContainerScan"] or 0)) >= 12 then
        _G["__fAstLastZombieContainerScan"] = S
        local j = { "Zombies", "zombies", "Summons" }
        for B, P in ipairs({
          workspace,
          workspace:FindFirstChild("Map"),
          workspace:FindFirstChild("GameMap"),
          workspace:FindFirstChild("Mazes"),
        }) do
          if P then
            for j, B in ipairs(j) do
              local M = P:FindFirstChild(B)
              if M then
                e(M)
              end
            end
          end
        end
      end
      local y = N and N["Character"]
      local V = y and (y:FindFirstChild("HumanoidRootPart") or y:FindFirstChild("Torso") or y["PrimaryPart"])
      local A = I["ZombieColor"] or Color3["fromRGB"](0, 255, 110)
      local K = Color3["fromRGB"](170, 255, 195)
      local g = Color3["fromRGB"](85, 255, 145)
      for j, u in pairs(j) do
        local Y = f[j]
        if not Y then
          Y = {}
          f[j] = Y
        end
        if not Y["hl"] or not Y["hl"]["Parent"] then
          local u = j:FindFirstChild("fAst_ZombieHL")
          if u then
            u:Destroy()
          end
          local F = Instance["new"]("Highlight")
          F["Name"] = "fAst_ZombieHL"
          F["Adornee"] = j
          F["DepthMode"] = Enum["HighlightDepthMode"]["AlwaysOnTop"]
          F["FillColor"] = A
          F["FillTransparency"] = 0.42
          F["OutlineColor"] = K
          F["OutlineTransparency"] = 0
          F["Enabled"] = true
          F["Parent"] = j
          Y["hl"] = F
        else
          Y["hl"]["FillColor"] = A
          Y["hl"]["OutlineColor"] = K
          Y["hl"]["Enabled"] = true
        end
        local F = u:FindFirstChild("fAst_ZombieBot")
        if F then
          pcall(function()
            F:Destroy()
          end)
        end
        local d = u:FindFirstChild("fAst_ZombieTop")
        if d then
          pcall(function()
            d:Destroy()
          end)
        end
        if Y["botGui"] then
          pcall(function()
            Y["botGui"]:Destroy()
          end)
          Y["botGui"] = nil
        end
        if Y["topGui"] then
          pcall(function()
            Y["topGui"]:Destroy()
          end)
          Y["topGui"] = nil
        end
        if not Y["screenLbl"] or not Y["screenLbl"]["Parent"] then
          local u = Bc()
          local F = Instance["new"]("TextLabel")
          F["Name"] = "Label_Zombie_" .. tostring(j["Name"])
          F["Size"] = UDim2["new"](0, 140, 0, 20)
          F["AnchorPoint"] = Vector2["new"](0.5, 1)
          F["BackgroundTransparency"] = 1
          F["BorderSizePixel"] = 0
          F["Font"] = Enum["Font"]["GothamBold"]
          F["TextSize"] = 13
          F["TextColor3"] = g
          F["TextStrokeColor3"] = Color3["new"](0, 0, 0)
          F["TextStrokeTransparency"] = 0
          F["TextWrapped"] = false
          F["Text"] = "Zombie"
          F["Visible"] = false
          F["Parent"] = u
          Y["screenLbl"] = F
        end
        Y["root"] = u
        local e = (I["ShowName"] ~= false)
        local S = (I["ShowDistance"] ~= false)
        local y = (e or S)
        Y["wantLabel"] = y
        if y then
          local j = ""
          if S and V then
            local Y = math["floor"](((u["Position"] - V["Position"]))["Magnitude"] * 0.28 + 0.5)
            j = "[" .. (tostring(Y) .. "m]")
          end
          if e and j ~= "" then
            Y["screenLbl"]["Text"] = "Zombie " .. j
          elseif e then
            Y["screenLbl"]["Text"] = "Zombie"
          else
            Y["screenLbl"]["Text"] = j
          end
        elseif Y["screenLbl"]["Visible"] then
          Y["screenLbl"]["Visible"] = false
        end
      end
      for u, Y in pairs(f) do
        if not j[u] then
          if Y["hl"] then
            pcall(function()
              Y["hl"]:Destroy()
            end)
          end
          if Y["topGui"] then
            pcall(function()
              Y["topGui"]:Destroy()
            end)
          end
          if Y["botGui"] then
            pcall(function()
              Y["botGui"]:Destroy()
            end)
          end
          if Y["screenLbl"] then
            pcall(function()
              Y["screenLbl"]:Destroy()
            end)
          end
          f[u] = nil
        end
      end
    else
      for j, u in pairs(f) do
        if u["hl"] then
          pcall(function()
            u["hl"]:Destroy()
          end)
        end
        if u["topGui"] then
          pcall(function()
            u["topGui"]:Destroy()
          end)
        end
        if u["botGui"] then
          pcall(function()
            u["botGui"]:Destroy()
          end)
        end
        if u["screenLbl"] then
          pcall(function()
            u["screenLbl"]:Destroy()
          end)
        end
        f[j] = nil
      end
    end
    if not _G["__fAstItemESP"] then
      _G["__fAstItemESP"] = {}
    end
    if not _G["__fAstItemCooldowns"] then
      _G["__fAstItemCooldowns"] = {}
    end
    if not _G["__fAstItemIconCache"] then
      _G["__fAstItemIconCache"] = {}
    end
    local y = _G["__fAstItemESP"]
    local V = _G["__fAstItemCooldowns"]
    local A = _G["__fAstItemIconCache"]
    if not _G["__fAstItemRemotesHooked"] then
      _G["__fAstItemRemotesHooked"] = true
      local j = {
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
      local function u(j, u, Y, F)
        local d = nil
        if typeof(j) == "Instance" then
          if j:IsA("Player") then
            d = j
          else
            local u = j:IsA("Model") and j or j:FindFirstAncestorOfClass("Model")
            if u then
              d = o:GetPlayerFromCharacter(u)
            end
          end
        end
        if not d then
          return
        end
        local e = V[d]
        if not e then
          e = {}
          V[d] = e
        end
        e["item"] = u or e["item"] or tostring(d:GetAttribute("EquippedItem") or "")
        if F then
          e["permUsed"] = true
          e["cdUntil"] = 0
        elseif Y and Y > 0 then
          e["permUsed"] = false
          e["cdUntil"] = tick() + Y
        else
          e["permUsed"] = false
          e["cdUntil"] = 0
        end
      end
      pcall(function()
        local Y = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Items")
        if not Y then
          return
        end
        local F = Y:FindFirstChild("Parrying Dagger")
        local d = F and F:FindFirstChild("parryResult")
        if d and d:IsA("RemoteEvent") then
          table["insert"](
            c,
            d["OnClientEvent"]:Connect(function(Y, F, d, e, S)
              if e == true then
                u(S, "Parrying Dagger", 0, false)
              elseif d == true then
                u(S, "Parrying Dagger", 0, true)
              else
                u(S, "Parrying Dagger", tonumber(F) or j["Parrying Dagger"], false)
              end
            end)
          )
        end
        local e = Y:FindFirstChild("Twist of Fate")
        local S = e and e:FindFirstChild("VisualizeBullet")
        if S and S:IsA("RemoteEvent") then
          table["insert"](
            c,
            S["OnClientEvent"]:Connect(function(Y, F)
              u(Y, "Twist of Fate", j["Twist of Fate"], false)
              if typeof(F) == "Instance" then
                u(F, "Twist of Fate", j["Twist of Fate"], false)
              end
            end)
          )
        end
        local f = {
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
        for j, F in ipairs(f) do
          local d = Y:FindFirstChild(F[1])
          local e = d and d:FindFirstChild(F[2])
          if e and e:IsA("RemoteEvent") then
            table["insert"](
              c,
              e["OnClientEvent"]:Connect(function(j, Y)
                u(j, F[1], F[3], F[4])
                if typeof(Y) == "Instance" then
                  u(Y, F[1], F[3], F[4])
                end
              end)
            )
          end
        end
      end)
    end
    local K = {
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
    local function g(j)
      if not j or j == "" then
        return ""
      end
      if A[j] ~= nil then
        return A[j]
      end
      local u = ""
      local Y = J:FindFirstChild("Items")
      local F = Y and Y:FindFirstChild(j)
      local d = F and F:FindFirstChild("Skins")
      if d then
        local j = d:FindFirstChild("Default") or d:FindFirstChildWhichIsA("Decal")
        if j and (j:IsA("Decal") and j["Texture"] ~= "") then
          u = j["Texture"]
        end
      end
      if u == "" and K[j] then
        u = K[j]
      end
      A[j] = u
      return u
    end
    if I["SurvivorItemESP"] == true then
      local j = {}
      local u = tick()
      local Y = Fc()
      for F, d in ipairs(o:GetPlayers()) do
        if d ~= N and (not t(d) and d["Character"]) then
          local F = d["Team"] and d["Team"]["Name"]:lower() or ""
          if not F:find("killer") then
            local F = d["Character"]
            local e = F:FindFirstChild("HumanoidRootPart")
              or F:FindFirstChild("Head")
              or F:FindFirstChild("UpperTorso")
              or F:FindFirstChild("Torso")
              or F["PrimaryPart"]
            local S = F:FindFirstChildOfClass("Humanoid")
            local f = (d:GetAttribute("IsDead") == true) or (d:GetAttribute("Dead") == true) or (S and S["Health"] <= 0)
            local o = e and (Y or e["Position"]["Y"] <= 500)
            if o and not f then
              local Y = tostring(d:GetAttribute("EquippedItem") or "")
              if Y == "" then
                for j, u in ipairs(F:GetChildren()) do
                  if K[u["Name"]] then
                    Y = u["Name"]
                    break
                  end
                end
              end
              local S = V[d]
              if Y ~= "" then
                if not S then
                  S = {}
                  V[d] = S
                end
                if S["item"] ~= Y then
                  S["item"] = Y
                  S["cdUntil"] = 0
                  S["permUsed"] = false
                end
              elseif S and (S["item"] and S["item"] ~= "") then
                Y = S["item"]
                S["permUsed"] = true
              end
              if Y ~= "" then
                j[d] = true
                local f = y[d]
                if not f or not f["box"] or not f["box"]["Parent"] then
                  local j = Bc()
                  local u = Instance["new"]("Frame")
                  u["Name"] = "ItemESP_" .. tostring(d["UserId"])
                  u["Size"] = UDim2["fromOffset"](34, 34)
                  u["AnchorPoint"] = Vector2["new"](0.5, 1)
                  u["BackgroundColor3"] = Color3["fromRGB"](10, 14, 24)
                  u["BackgroundTransparency"] = 0.22
                  u["BorderSizePixel"] = 0
                  u["Visible"] = false
                  u["Parent"] = j
                  local Y = Instance["new"]("UICorner")
                  Y["CornerRadius"] = UDim["new"](0, 8)
                  Y["Parent"] = u
                  local F = Instance["new"]("UIStroke")
                  F["Color"] = Color3["fromRGB"](0, 215, 255)
                  F["Thickness"] = 1.4
                  F["Parent"] = u
                  local e = Instance["new"]("ImageLabel")
                  e["Name"] = "Icon"
                  e["Size"] = UDim2["new"](1, -6, 1, -6)
                  e["Position"] = UDim2["fromOffset"](3, 3)
                  e["BackgroundTransparency"] = 1
                  e["ScaleType"] = Enum["ScaleType"]["Fit"]
                  e["Parent"] = u
                  local S = Instance["new"]("TextLabel")
                  S["Name"] = "CD"
                  S["Size"] = UDim2["new"](1, 6, 0, 14)
                  S["Position"] = UDim2["new"](0.5, 0, 1, 2)
                  S["AnchorPoint"] = Vector2["new"](0.5, 0)
                  S["BackgroundColor3"] = Color3["fromRGB"](8, 12, 20)
                  S["BackgroundTransparency"] = 0.25
                  S["Font"] = Enum["Font"]["GothamBlack"]
                  S["TextSize"] = 10
                  S["TextColor3"] = Color3["fromRGB"](85, 255, 165)
                  S["TextStrokeColor3"] = Color3["new"](0, 0, 0)
                  S["TextStrokeTransparency"] = 0.2
                  S["Text"] = "RDY"
                  S["Parent"] = u
                  local V = Instance["new"]("UICorner")
                  V["CornerRadius"] = UDim["new"](0, 4)
                  V["Parent"] = S
                  f = { ["box"] = u, ["stroke"] = F, ["img"] = e, ["cdLbl"] = S, ["plr"] = d }
                  y[d] = f
                end
                f["plr"] = d
                f["root"] = e
                f["wantShow"] = true
                local V = g(Y)
                if f["lastIcon"] ~= V then
                  f["lastIcon"] = V
                  f["img"]["Image"] = V
                end
                local o = (F:GetAttribute("ParryCooldown") == true)
                local A = (S and S["permUsed"] == true)
                local K = (S and (S["cdUntil"] and S["cdUntil"] > u)) and (S["cdUntil"] - u) or 0
                if o and K <= 0 then
                  K = 14
                  if S then
                    S["cdUntil"] = u + 14
                  end
                end
                if A then
                  f["img"]["ImageTransparency"] = 0.62
                  f["stroke"]["Color"] = Color3["fromRGB"](120, 130, 150)
                  f["cdLbl"]["Text"] = "USED"
                  f["cdLbl"]["TextColor3"] = Color3["fromRGB"](165, 175, 195)
                elseif K > 0.1 then
                  f["img"]["ImageTransparency"] = 0.45
                  f["stroke"]["Color"] = Color3["fromRGB"](255, 165, 45)
                  f["cdLbl"]["Text"] = string["format"]("%ds", math["ceil"](K))
                  f["cdLbl"]["TextColor3"] = Color3["fromRGB"](255, 195, 70)
                else
                  f["img"]["ImageTransparency"] = 0
                  f["stroke"]["Color"] = Color3["fromRGB"](45, 240, 165)
                  f["cdLbl"]["Text"] = "RDY"
                  f["cdLbl"]["TextColor3"] = Color3["fromRGB"](85, 255, 165)
                end
              end
            end
          end
        end
      end
      for u, Y in pairs(y) do
        if not j[u] then
          if Y["box"] then
            pcall(function()
              Y["box"]:Destroy()
            end)
          end
          y[u] = nil
        end
      end
    else
      for j, u in pairs(y) do
        if u["box"] then
          pcall(function()
            u["box"]:Destroy()
          end)
        end
        y[j] = nil
      end
    end
  end
  do
    local j = nil
    local u = nil
    local Y = false
    local F = {}
    local d = nil
    local e
    local S = { "Head", "Torso", "Legs", "Weapon" }
    local function f(j)
      if not j or not j["Parent"] then
        return
      end
      if j:GetAttribute("MorphedKiller") then
        return
      end
      if d and d["char"] == j then
        return
      end
      local u = {
        ["char"] = j,
        ["shirt"] = nil,
        ["pants"] = nil,
        ["tshirt"] = nil,
        ["bodyColors"] = nil,
        ["charMeshes"] = {},
        ["accessories"] = {},
        ["headDecals"] = {},
        ["partProps"] = {},
      }
      local Y = j:FindFirstChildOfClass("Shirt")
      if Y then
        u["shirt"] = Y["ShirtTemplate"]
      end
      local F = j:FindFirstChildOfClass("Pants")
      if F then
        u["pants"] = F["PantsTemplate"]
      end
      local e = j:FindFirstChildOfClass("ShirtGraphic")
      if e then
        u["tshirt"] = e["Graphic"]
      end
      local S = j:FindFirstChildOfClass("BodyColors")
      if S then
        u["bodyColors"] = {
          ["HeadColor3"] = S["HeadColor3"],
          ["TorsoColor3"] = S["TorsoColor3"],
          ["LeftArmColor3"] = S["LeftArmColor3"],
          ["RightArmColor3"] = S["RightArmColor3"],
          ["LeftLegColor3"] = S["LeftLegColor3"],
          ["RightLegColor3"] = S["RightLegColor3"],
        }
      end
      for j, Y in ipairs(j:GetChildren()) do
        if Y:IsA("CharacterMesh") and Y:GetAttribute("Slot") == nil then
          table["insert"](u["charMeshes"], {
            ["Name"] = Y["Name"],
            ["BodyPart"] = Y["BodyPart"],
            ["MeshId"] = Y["MeshId"],
            ["BaseTextureId"] = Y["BaseTextureId"],
            ["OverlayTextureId"] = Y["OverlayTextureId"],
          })
        elseif Y:IsA("Accessory") and Y:GetAttribute("Slot") == nil then
          local j, F = pcall(function()
            return Y:Clone()
          end)
          if j and F then
            table["insert"](u["accessories"], F)
          end
        elseif Y:IsA("BasePart") then
          u["partProps"][Y["Name"]] =
            { ["Color"] = Y["Color"], ["Transparency"] = Y["Transparency"], ["Material"] = Y["Material"] }
        end
      end
      local f = j:FindFirstChild("Head")
      if f then
        for j, Y in ipairs(f:GetChildren()) do
          if Y:IsA("Decal") and Y:GetAttribute("Slot") == nil then
            table["insert"](u["headDecals"], { ["Name"] = Y["Name"], ["Texture"] = Y["Texture"], ["Face"] = Y["Face"] })
          end
        end
      end
      d = u
    end
    local function y(j)
      if not j or not j["Parent"] then
        return
      end
      local u = (d and d["char"] == j) and d or nil
      local Y = (j:GetAttribute("fAst_VisualSkin") ~= nil)
      if not Y then
        for j, u in ipairs(j:GetChildren()) do
          if u:GetAttribute("Slot") ~= nil then
            Y = true
            break
          end
        end
      end
      if not u and not Y then
        e(j, false)
        if _G["_fAstApplyBodyCosmetics"] then
          task["defer"](function()
            pcall(_G["_fAstApplyBodyCosmetics"], false)
          end)
        end
        return
      end
      for j, Y in ipairs(j:GetChildren()) do
        local F = (Y:GetAttribute("Slot") ~= nil)
          or Y["Name"] == "Weapon"
          or Y["Name"] == "WeaponHolder"
          or Y["Name"] == "Hat"
          or Y["Name"] == "hat"
          or (u ~= nil and (Y:IsA("Shirt") or Y:IsA("Pants") or Y:IsA("CharacterMesh")))
        if F then
          pcall(function()
            Y:Destroy()
          end)
        end
      end
      local F = j:FindFirstChild("Head")
      if F then
        for j, Y in ipairs(F:GetChildren()) do
          if Y:GetAttribute("Slot") ~= nil or (u ~= nil and (Y:IsA("Decal") and Y["Name"] == "Face")) then
            pcall(function()
              Y:Destroy()
            end)
          end
        end
      end
      if u then
        if u["shirt"] then
          local Y = Instance["new"]("Shirt")
          Y["Name"] = "Shirt"
          Y["ShirtTemplate"] = u["shirt"]
          Y["Parent"] = j
        end
        if u["pants"] then
          local Y = Instance["new"]("Pants")
          Y["Name"] = "Pants"
          Y["PantsTemplate"] = u["pants"]
          Y["Parent"] = j
        end
        if u["tshirt"] then
          local Y = j:FindFirstChildOfClass("ShirtGraphic") or Instance["new"]("ShirtGraphic")
          Y["Graphic"] = u["tshirt"]
          Y["Parent"] = j
        end
        if u["bodyColors"] then
          local Y = j:FindFirstChildOfClass("BodyColors") or Instance["new"]("BodyColors")
          Y["Name"] = "Body Colors"
          for j, B in pairs(u["bodyColors"]) do
            Y[j] = B
          end
          Y["Parent"] = j
        end
        for u, Y in ipairs(u["charMeshes"]) do
          local F = Instance["new"]("CharacterMesh")
          F["Name"] = Y["Name"]
          F["BodyPart"] = Y["BodyPart"]
          F["MeshId"] = Y["MeshId"]
          F["BaseTextureId"] = Y["BaseTextureId"]
          F["OverlayTextureId"] = Y["OverlayTextureId"]
          F["Parent"] = j
        end
        for u, Y in ipairs(u["accessories"]) do
          if Y and not j:FindFirstChild(Y["Name"]) then
            local u, F = pcall(function()
              return Y:Clone()
            end)
            if u and F then
              F["Parent"] = j
            end
          end
        end
        for u, Y in pairs(u["partProps"]) do
          local F = j:FindFirstChild(u)
          if F and F:IsA("BasePart") then
            F["Color"] = Y["Color"]
            F["Transparency"] = Y["Transparency"]
            F["Material"] = Y["Material"]
          end
        end
        if F then
          for j, u in ipairs(u["headDecals"]) do
            local Y = Instance["new"]("Decal")
            Y["Name"] = u["Name"]
            Y["Texture"] = u["Texture"]
            Y["Face"] = u["Face"]
            Y["Parent"] = F
          end
        end
        d = nil
      else
        pcall(function()
          local u = o:GetHumanoidDescriptionFromUserId(N["UserId"])
          if u then
            local Y = j:FindFirstChildOfClass("BodyColors") or Instance["new"]("BodyColors")
            Y["Name"] = "Body Colors"
            Y["HeadColor3"] = u["HeadColor"]
            Y["TorsoColor3"] = u["TorsoColor"]
            Y["LeftArmColor3"] = u["LeftArmColor"]
            Y["RightArmColor3"] = u["RightArmColor"]
            Y["LeftLegColor3"] = u["LeftLegColor"]
            Y["RightLegColor3"] = u["RightLegColor"]
            Y["Parent"] = j
          end
        end)
      end
      e(j, false)
      if _G["_fAstApplyBodyCosmetics"] then
        task["defer"](function()
          pcall(_G["_fAstApplyBodyCosmetics"], false)
        end)
      end
    end
    local function V()
      if j then
        return j
      end
      local u, Y = pcall(function()
        local j = J:FindFirstChild("Modules")
        local u = j and j:FindFirstChild("Spectate")
        local Y = u and u:FindFirstChild("KillerSkinDresser")
        if Y then
          return require(Y)
        end
        return nil
      end)
      if u and type(Y) == "table" then
        j = Y
        return Y
      end
      return nil
    end
    local function A(j)
      if u and not j then
        return u
      end
      local Y = {}
      local F = {}
      local d = {}
      local e = {}
      local S = 0
      local f = J:FindFirstChild("Killers")
      if f then
        for j, u in ipairs(f:GetChildren()) do
          local e = u:FindFirstChild("Skins")
          if e then
            local j = {}
            local f = {}
            for u, Y in ipairs(e:GetChildren()) do
              if Y:IsA("Folder") or Y:IsA("Model") then
                table["insert"](j, Y["Name"])
                local u = Y:FindFirstChild("Weapon")
                if u and #u:GetChildren() > 0 then
                  table["insert"](f, Y["Name"])
                end
              end
            end
            if #j > 0 then
              table["sort"](j)
              table["insert"](Y, u["Name"])
              F[u["Name"]] = j
              S = S + #j
            end
            if #f > 0 then
              table["sort"](f)
              d[u["Name"]] = f
            end
          end
        end
      end
      table["sort"](Y)
      for j, u in ipairs(Y) do
        local Y = d[u]
        if Y then
          for j, Y in ipairs(Y) do
            table["insert"](e, u .. (":" .. Y))
          end
        end
      end
      u = { ["killers"] = Y, ["skins"] = F, ["weaponsByKiller"] = d, ["allWeapons"] = e, ["total"] = S }
      return u
    end
    local function K(j, u)
      local Y = J:FindFirstChild("Killers")
      local F = Y and Y:FindFirstChild(j)
      local d = F and F:FindFirstChild("Skins")
      local e = d and d:FindFirstChild(u)
      return F, d, e
    end
    local function g(j, u)
      local Y = tostring(I["VisualSkinWeapon"] or "Auto")
      if Y ~= "" and Y ~= "Auto" then
        local j, u = Y:match("^([^:]+):(.+)$")
        if j and u then
          local Y, F, d = K(j, u)
          if d and d:FindFirstChild("Weapon") then
            return j, u
          end
        end
      end
      return j, u
    end
    e = function(j, u)
      if not j or not j["Parent"] then
        return
      end
      local Y = j:FindFirstChild("HumanoidRootPart")
      if Y and Y:IsA("BasePart") then
        Y["Anchored"] = (u == true)
      end
      for u, F in ipairs(j:QueryDescendants("BasePart")) do
        if F:IsA("BasePart") then
          if F ~= Y then
            local u = (F["Parent"] == j)
              and (
                F["Name"] == "Head"
                or F["Name"] == "Torso"
                or F["Name"] == "Left Arm"
                or F["Name"] == "Right Arm"
                or F["Name"] == "Left Leg"
                or F["Name"] == "Right Leg"
                or F["Name"] == "UpperTorso"
                or F["Name"] == "LowerTorso"
              )
            if not u then
              F["Anchored"] = false
              F["CanCollide"] = false
              F["Massless"] = true
            else
              F["Anchored"] = false
            end
          end
        end
      end
    end
    local function U(j, u, Y, F)
      if not j or not j["Parent"] then
        return false
      end
      local d = V()
      if not d or type(d["applyLocal"]) ~= "function" then
        return false
      end
      local f, y, o = K(u, Y)
      if not y or not o then
        return false
      end
      local A, J = g(u, Y)
      local U = u .. (":" .. (Y .. ("|" .. (A .. (":" .. J)))))
      local n = j:FindFirstChild("HumanoidRootPart")
      local Z = (n and n:IsA("BasePart")) and n["Anchored"] or false
      local R = false
      for F, e in ipairs(S) do
        local S = u
        local f = nil
        local V = o:FindFirstChild(e)
        local K = V ~= nil and (e ~= "Weapon" or #V:GetChildren() > 0)
        if e == "Weapon" and (A ~= u or J ~= Y) then
          S = A
          f = J
        elseif K then
          f = Y
        elseif y:FindFirstChild("DefaultSkin") and y["DefaultSkin"]:FindFirstChild(e) then
          f = "DefaultSkin"
        end
        if f then
          pcall(function()
            j:SetAttribute("applied_" .. e, nil)
          end)
          local u = pcall(d["applyLocal"], j, S, e, f, false)
          if u then
            R = true
          end
          task["wait"]()
          if not j or not j["Parent"] then
            return R
          end
        end
      end
      if F then
        e(j, false)
        if
          j == N["Character"]
          and (j:GetAttribute("MorphedKiller") ~= nil or j:GetAttribute("RankedMorphedKiller") ~= nil)
        then
          local u = j:FindFirstChild("Head")
          local Y = workspace["CurrentCamera"]
          local F = (Y and Y:FindFirstChild("VM") ~= nil)
            or (u and u["LocalTransparencyModifier"] >= 0.8)
            or (u and (Y and ((Y["CFrame"]["Position"] - u["Position"]))["Magnitude"] < 2.5))
          if F then
            for j, u in ipairs(j:QueryDescendants("BasePart")) do
              if u:IsA("BasePart") and (u["Name"] ~= "Left Leg" and u["Name"] ~= "Right Leg") then
                u["LocalTransparencyModifier"] = 1
              end
            end
          end
        end
      elseif Z == false then
        e(j, false)
      end
      if R then
        pcall(function()
          j:SetAttribute("fAst_VisualSkin", U)
        end)
      end
      return R
    end
    local function n(j, u)
      if not I["VisualSkinVM"] then
        return false
      end
      local Y, F, d = K(j, u)
      if not F or not d then
        return false
      end
      local e = nil
      local S = workspace["CurrentCamera"]
      if S then
        e = S:FindFirstChild("VM")
        if not e then
          for j, u in ipairs(S:GetChildren()) do
            if u:IsA("Model") and u:FindFirstChild("Melee") then
              e = u
              break
            end
          end
        end
      end
      if not e then
        local j = J:FindFirstChild("Animations")
        e = j and j:FindFirstChild("VM")
      end
      if not e or not e["Parent"] then
        return false
      end
      local f, y = g(j, u)
      local V, o, A = K(f, y)
      local U = j .. (":" .. (u .. ("|" .. (f .. (":" .. y)))))
      local n = e:FindFirstChild("Melee") or e:FindFirstChild("WeaponHolder") or e:FindFirstChild("Weapon")
      local Z = e:FindFirstChild("Spear1")
      if e:GetAttribute("fAst_VisualSkinVM") == U then
        local j = true
        if n then
          j = false
          for u, Y in ipairs(n:GetChildren()) do
            if Y:GetAttribute("fAst_VMwep") == true then
              j = true
              break
            end
          end
        end
        local u = true
        if Z and Z:IsA("BasePart") then
          u = false
          for j, Y in ipairs(e:GetChildren()) do
            if Y:GetAttribute("fAst_VMSpear") == true then
              u = true
              break
            end
          end
        end
        if j and u then
          return true
        end
      end
      local R = false
      local function N(j)
        if not j then
          return nil
        end
        for j, u in ipairs(j:GetChildren()) do
          local Y = u["Name"]:lower()
          if Y == "vmwep" then
            return u
          end
        end
        return j:FindFirstChild("WeaponHolder") or j:FindFirstChild("Weapon")
      end
      local function G(j)
        if not j then
          return nil
        end
        local u = j:FindFirstChild("spear") or j:FindFirstChild("Spear")
        if u and u:IsA("Folder") then
          return u:FindFirstChild("Spear") or u:FindFirstChildWhichIsA("Model")
        elseif u and u:IsA("Model") then
          return u
        end
        return nil
      end
      local function c(j, u)
        local Y = u:GetAttribute("loc")
        if typeof(Y) == "CFrame" then
          return Y
        end
        local F = j:GetAttribute("loc")
        if typeof(F) == "CFrame" then
          return F
        end
        local d = j:GetAttribute("position")
        local e = j:GetAttribute("orientation")
        if typeof(d) ~= "Vector3" or typeof(e) ~= "Vector3" then
          d = u:GetAttribute("position")
          e = u:GetAttribute("orientation")
        end
        if typeof(d) == "Vector3" and typeof(e) == "Vector3" then
          return CFrame["new"](d) * CFrame["Angles"](math["rad"](e["X"]), math["rad"](e["Y"]), math["rad"](e["Z"]))
        end
        return CFrame["new"]()
      end
      local function D(j)
        local u = e:FindFirstChild("HumanoidRootPart")
        local Y = e:FindFirstChild("Right Arm")
        local F = e:FindFirstChild("Left Arm")
        for d, e in ipairs(j:GetChildren()) do
          if e:IsA("Motor6D") or e:IsA("Weld") or e:IsA("WeldConstraint") then
            if e["Part0"] == j and (e["Part1"] ~= u and (e["Part1"] ~= Y and e["Part1"] ~= F)) then
              pcall(function()
                e:Destroy()
              end)
            end
          end
        end
      end
      local function x(j, u, Y, F, d, e)
        if not j or not u or not u:IsA("BasePart") or not Y then
          return false
        end
        D(u)
        local S = Y:Clone()
        S["Name"] = e or Y["Name"]
        S:SetAttribute(F, true)
        for j, u in ipairs(S:QueryDescendants("BasePart, Trail")) do
          if u:IsA("BasePart") then
            u["Anchored"] = false
            u["CanCollide"] = false
            u["Massless"] = true
          elseif u:IsA("Trail") and u:GetAttribute("SwingTrail") then
            u["Enabled"] = false
          end
        end
        local f = S["PrimaryPart"] or S:FindFirstChild("Main") or S:FindFirstChildWhichIsA("BasePart", true)
        if not f then
          pcall(function()
            S:Destroy()
          end)
          return false
        end
        S["PrimaryPart"] = f
        S["Parent"] = j
        local y = c(S, f)
        pcall(function()
          S:PivotTo(u["CFrame"] * y)
        end)
        f["Anchored"] = false
        local V = Instance["new"]("Motor6D")
        V["Name"] = f["Name"]
        V:SetAttribute(d, true)
        V["Part0"] = u
        V["Part1"] = f
        V["C0"] = y
        V["C1"] = CFrame["new"]()
        V["Parent"] = u
        return true
      end
      local s = (A and A:FindFirstChild("Weapon")) or d:FindFirstChild("Weapon")
      local L = N(s)
      if not L and (o and o:FindFirstChild("DefaultSkin")) then
        local j = o["DefaultSkin"]:FindFirstChild("Weapon")
        L = N(j)
      end
      if not L and F:FindFirstChild("DefaultSkin") then
        local j = F["DefaultSkin"]:FindFirstChild("Weapon")
        L = N(j)
      end
      local h = n and (n:FindFirstChild("Handle") or n["PrimaryPart"] or n:FindFirstChildWhichIsA("BasePart"))
      if L and (h and h:IsA("BasePart")) then
        for j, B in ipairs(n:GetChildren()) do
          if B ~= h then
            pcall(function()
              B:Destroy()
            end)
          end
        end
        if x(n, h, L, "fAst_VMwep", "fAst_VMwepJoint", nil) then
          R = true
        end
      end
      if Z and Z:IsA("BasePart") then
        local j = G(s)
        if not j and (o and o:FindFirstChild("DefaultSkin")) then
          j = G(o["DefaultSkin"]:FindFirstChild("Weapon"))
        end
        if not j and F:FindFirstChild("DefaultSkin") then
          j = G(F["DefaultSkin"]:FindFirstChild("Weapon"))
        end
        if j then
          for j, u in ipairs(e:GetChildren()) do
            if (u:IsA("Model") and u["Name"] == "Spear") or u:GetAttribute("fAst_VMSpear") == true then
              pcall(function()
                u:Destroy()
              end)
            end
          end
          if x(e, Z, j, "fAst_VMSpear", "fAst_VMSpearJoint", "Spear") then
            R = true
          end
        end
      end
      local W = e:FindFirstChild("Flask")
      if W then
        local j = (s and s:FindFirstChild("Flask"))
          or (o and (o:FindFirstChild("DefaultSkin") and (o["DefaultSkin"]:FindFirstChild("Weapon") and o["DefaultSkin"]["Weapon"]:FindFirstChild(
            "Flask"
          ))))
          or (
            F:FindFirstChild("DefaultSkin")
            and (F["DefaultSkin"]:FindFirstChild("Weapon") and F["DefaultSkin"]["Weapon"]:FindFirstChild("Flask"))
          )
        if j and j:IsA("Model") then
          local u = W:IsA("BasePart") and W
            or (W:FindFirstChild("Handle") or W["PrimaryPart"] or W:FindFirstChildWhichIsA("BasePart"))
          if u and u:IsA("BasePart") then
            local Y = W:IsA("BasePart") and e or W
            if W:IsA("Model") then
              for j, B in ipairs(W:GetChildren()) do
                if B ~= u then
                  pcall(function()
                    B:Destroy()
                  end)
                end
              end
            else
              for j, u in ipairs(e:GetChildren()) do
                if u:GetAttribute("fAst_VMFlask") == true then
                  pcall(function()
                    u:Destroy()
                  end)
                end
              end
            end
            if x(Y, u, j, "fAst_VMFlask", "fAst_VMFlaskJoint", "Flask") then
              R = true
            end
          end
        end
      end
      local v = d:FindFirstChild("Torso")
      local E = v and v:FindFirstChild("VM")
      if E then
        local j = E:FindFirstChildOfClass("Shirt")
        if j then
          local u = e:FindFirstChildOfClass("Shirt")
          if not u then
            u = Instance["new"]("Shirt")
            u["Parent"] = e
          end
          u["ShirtTemplate"] = j["ShirtTemplate"]
          R = true
        end
        local Y = E:FindFirstChildOfClass("BodyColors")
        if Y then
          local j = e:FindFirstChildOfClass("BodyColors")
          if not j then
            j = Instance["new"]("BodyColors")
            j["Parent"] = e
          end
          j["LeftArmColor3"] = Y["LeftArmColor3"]
          j["RightArmColor3"] = Y["RightArmColor3"]
          j["TorsoColor3"] = Y["TorsoColor3"]
          R = true
        end
        for j, u in ipairs(e:GetDescendants()) do
          if u:GetAttribute("fAst_VMArm") then
            pcall(function()
              u:Destroy()
            end)
          end
        end
        local F = {
          ["Left Arm"] = true,
          ["Right Arm"] = true,
          ["HumanoidRootPart"] = true,
          ["Camera"] = true,
          ["Torso"] = true,
          ["Head"] = true,
          ["Melee"] = true,
          ["Left Leg"] = true,
          ["Right Leg"] = true,
          ["Flask"] = true,
          ["Spear"] = true,
          ["Spear1"] = true,
        }
        for j in pairs({ ["Left Arm"] = true, ["Right Arm"] = true }) do
          local u = e:FindFirstChild(j)
          local Y = E:FindFirstChild(j)
          if u and (u:IsA("BasePart") and (Y and Y:IsA("BasePart"))) then
            if u:GetAttribute("fAst_OrigTrans") == nil then
              u:SetAttribute("fAst_OrigTrans", u["Transparency"])
            end
            u["Transparency"] = Y["Transparency"]
            u["Color"] = Y["Color"]
            u["Material"] = Y["Material"]
            R = true
          end
        end
        local d = (u == "DefaultSkin")
        for j, u in ipairs(e:GetChildren()) do
          if
            not F[u["Name"]]
            and (
              not u:GetAttribute("fAst_VMArm")
              and (
                not u:GetAttribute("fAst_VMwep")
                and (not u:GetAttribute("fAst_VMSpear") and not u:GetAttribute("fAst_VMFlask"))
              )
            )
          then
            if u:IsA("BasePart") then
              if u:GetAttribute("fAst_OrigTrans") == nil then
                u:SetAttribute("fAst_OrigTrans", u["Transparency"])
              end
              u["Transparency"] = d and (u:GetAttribute("fAst_OrigTrans") or 0) or 1
              R = true
            elseif u:IsA("Model") then
              for j, u in ipairs(u:QueryDescendants("BasePart")) do
                if u:IsA("BasePart") then
                  if u:GetAttribute("fAst_OrigTrans") == nil then
                    u:SetAttribute("fAst_OrigTrans", u["Transparency"])
                  end
                  u["Transparency"] = d and (u:GetAttribute("fAst_OrigTrans") or 0) or 1
                  R = true
                end
              end
            end
          end
        end
        if not d then
          local j = {}
          for u, Y in ipairs(E:GetChildren()) do
            if not F[Y["Name"]] and (Y:IsA("BasePart") or Y:IsA("Model")) then
              local u = Y:Clone()
              u:SetAttribute("fAst_VMArm", true)
              if u:IsA("BasePart") then
                u["Anchored"] = false
                u["CanCollide"] = false
                u["Massless"] = true
                j[Y] = u
              else
                local F, d = {}, {}
                for j, u in ipairs(Y:QueryDescendants("BasePart")) do
                  if u:IsA("BasePart") then
                    table["insert"](F, u)
                  end
                end
                for j, u in ipairs(u:QueryDescendants("BasePart")) do
                  if u:IsA("BasePart") then
                    table["insert"](d, u)
                  end
                end
                for B = 1, math["min"](#F, #d), 1 do
                  j[F[B]] = d[B]
                end
              end
              for j, u in ipairs(u:QueryDescendants("BasePart")) do
                if u:IsA("BasePart") then
                  u["Anchored"] = false
                  u["CanCollide"] = false
                  u["Massless"] = true
                end
              end
              u["Parent"] = e
              R = true
            end
          end
          local function u(u)
            if not u then
              return nil
            end
            if j[u] then
              return j[u]
            end
            local Y = e:FindFirstChild(u["Name"])
            if Y and Y:IsA("BasePart") then
              return Y
            end
            return nil
          end
          for Y, F in ipairs(E:QueryDescendants("Weld, Motor6D")) do
            if F:IsA("Weld") or F:IsA("Motor6D") then
              local Y = j[F["Part0"]] ~= nil
              local d = j[F["Part1"]] ~= nil
              if Y ~= d then
                local j = u(F["Part0"])
                local Y = u(F["Part1"])
                if j and Y then
                  local u = Instance["new"](F["ClassName"])
                  u["Name"] = F["Name"]
                  u:SetAttribute("fAst_VMArm", true)
                  u["Part0"] = j
                  u["Part1"] = Y
                  u["C0"] = F["C0"]
                  u["C1"] = F["C1"]
                  u["Parent"] = j
                  R = true
                end
              end
            elseif F:IsA("WeldConstraint") then
              local Y = j[F["Part0"]] ~= nil
              local d = j[F["Part1"]] ~= nil
              if Y ~= d then
                local j = u(F["Part0"])
                local Y = u(F["Part1"])
                if j and (Y and (F["Part0"] and F["Part1"])) then
                  local u = F["Part0"]["CFrame"]:ToObjectSpace(F["Part1"]["CFrame"])
                  Y["CFrame"] = j["CFrame"] * u
                  local d = Instance["new"]("WeldConstraint")
                  d:SetAttribute("fAst_VMArm", true)
                  d["Part0"] = j
                  d["Part1"] = Y
                  d["Parent"] = j
                  R = true
                end
              end
            end
          end
        end
      end
      if R then
        pcall(function()
          e:SetAttribute("fAst_VisualSkinVM", U)
        end)
      end
      return R
    end
    local Z = false
    local R = 0
    local function D(j, u)
      local Y = tick()
      if not j then
        if Z then
          return false
        end
        if not u and (Y - R) < 2.2 then
          return false
        end
        if (_G["_fAstParryActiveUntil"] or 0) > Y or (_G["_fAstMapSpawningUntil"] or 0) > Y then
          return false
        end
      end
      Z = true
      R = Y
      local F, d = pcall(function()
        local u = tostring(I["VisualSkinKiller"] or "Slasher")
        local Y = tostring(I["VisualSkinName"] or "DefaultSkin")
        local F, d, e = K(u, Y)
        if not d or not e then
          return false
        end
        local S, y = g(u, Y)
        local V = u .. (":" .. (Y .. ("|" .. (S .. (":" .. y)))))
        local A = 0
        local J = N and N["Character"]
        if J and J["Parent"] then
          local F = J:GetAttribute("MorphedKiller") or J:GetAttribute("RankedMorphedKiller")
          if j then
            if not F then
              pcall(f, J)
            end
            if U(J, u, Y, true) then
              A = A + 1
            end
          elseif F and tostring(F) == u then
            if J:GetAttribute("fAst_VisualSkin") ~= V then
              if U(J, u, Y, true) then
                A = A + 1
              end
            end
            local j = J:FindFirstChild("Head")
            local F = workspace["CurrentCamera"]
            if (F and F:FindFirstChild("VM") ~= nil) or (j and j["LocalTransparencyModifier"] >= 0.8) then
              for j, u in ipairs(J:QueryDescendants("BasePart")) do
                if
                  u:IsA("BasePart")
                  and (u["Name"] ~= "Left Leg" and (u["Name"] ~= "Right Leg" and u["LocalTransparencyModifier"] ~= 1))
                then
                  u["LocalTransparencyModifier"] = 1
                end
              end
            end
            if
              not (Y == "DefaultSkin" and (y == "DefaultSkin" and tostring(I["VisualSkinWeapon"] or "Auto") == "Auto"))
            then
              n(u, Y)
            end
          end
        end
        if I["VisualSkinAllMatch"] or j then
          local j = workspace:FindFirstChild("KillerPreviewModels")
          if j then
            local F = j:FindFirstChild(u)
            if F and F:GetAttribute("fAst_VisualSkin") ~= V then
              if U(F, u, Y, false) then
                A = A + 1
              end
            end
          end
        end
        if I["VisualSkinAllMatch"] then
          local j = J and J:FindFirstChild("HumanoidRootPart")
          for F, d in ipairs(o:GetPlayers()) do
            if d ~= N and (d["Character"] and d["Character"]["Parent"]) then
              local F = d["Character"]:GetAttribute("MorphedKiller")
                or d["Character"]:GetAttribute("RankedMorphedKiller")
              if F and (tostring(F) == u and d["Character"]:GetAttribute("fAst_VisualSkin") ~= V) then
                local F = d["Character"]:FindFirstChild("HumanoidRootPart")
                local e = j and (F and (not t(N) and ((j["Position"] - F["Position"]))["Magnitude"] < 32))
                if not e then
                  if U(d["Character"], u, Y, true) then
                    A = A + 1
                  end
                end
              end
            end
          end
        end
        return A > 0
      end)
      Z = false
      return F and (d == true)
    end
    local function x()
      local j = V()
      local u = N and N["Character"]
      local Y = nil
      if u and u["Parent"] then
        local F = u:GetAttribute("MorphedKiller") or u:GetAttribute("RankedMorphedKiller")
        if F then
          Y = tostring(F)
        end
        u:SetAttribute("fAst_VisualSkin", nil)
        for j, Y in ipairs(S) do
          pcall(function()
            u:SetAttribute("applied_" .. Y, nil)
          end)
        end
        if F and (j and type(j["dress"]) == "function") then
          pcall(j["dress"], u, tostring(F), true)
          e(u, false)
        else
          pcall(y, u)
        end
      end
      local F = workspace["CurrentCamera"]
      if F then
        local j = F:FindFirstChild("VM")
        if j then
          pcall(function()
            j:SetAttribute("fAst_VisualSkinVM", nil)
          end)
          for j, u in ipairs(j:GetDescendants()) do
            if u:GetAttribute("fAst_VMArm") then
              pcall(function()
                u:Destroy()
              end)
            elseif u:IsA("BasePart") and u:GetAttribute("fAst_OrigTrans") ~= nil then
              u["Transparency"] = u:GetAttribute("fAst_OrigTrans")
            end
          end
          if Y then
            local u = I["VisualSkinWeapon"]
            I["VisualSkinWeapon"] = "Auto"
            pcall(n, Y, "DefaultSkin")
            I["VisualSkinWeapon"] = u
            pcall(function()
              j:SetAttribute("fAst_VisualSkinVM", nil)
            end)
          end
        end
      end
      local d = workspace:FindFirstChild("KillerPreviewModels")
      if d and (j and type(j["dress"]) == "function") then
        local u = tostring(I["VisualSkinKiller"] or "Slasher")
        local Y = d:FindFirstChild(u)
        if Y then
          Y:SetAttribute("fAst_VisualSkin", nil)
          for j, u in ipairs(S) do
            pcall(function()
              Y:SetAttribute("applied_" .. u, nil)
            end)
          end
          pcall(j["dress"], Y, u, true)
        end
      end
    end
    local function s(j)
      if not j then
        return
      end
      local function u()
        if I["VisualSkinEnabled"] then
          task["delay"](1.4, function()
            if I["VisualSkinEnabled"] then
              pcall(D, false, true)
            end
          end)
        end
      end
      local Y = (j:GetAttributeChangedSignal("MorphedKiller")):Connect(u)
      local d = (j:GetAttributeChangedSignal("RankedMorphedKiller")):Connect(u)
      table["insert"](F, Y)
      table["insert"](F, d)
      table["insert"](c, Y)
      table["insert"](c, d)
    end
    if N and N["Character"] then
      s(N["Character"])
    end
    table["insert"](
      c,
      N["CharacterAdded"]:Connect(function(j)
        d = nil
        s(j)
        if I["VisualSkinEnabled"] then
          task["delay"](1.8, function()
            if I["VisualSkinEnabled"] then
              pcall(D, false)
            end
          end)
        end
      end)
    )
    Y = true
    task["spawn"](function()
      while Y and _G["_fAstScriptRunId"] == G do
        task["wait"](4)
        if not Y or _G["_fAstScriptRunId"] ~= G then
          break
        end
        if I["VisualSkinEnabled"] then
          pcall(D, false)
        end
      end
    end)
    _G["_fAstSkinChanger"] = {
      ["getCatalog"] = A,
      ["applyNow"] = function()
        return D(false, true)
      end,
      ["previewAvatar"] = function()
        return D(true, true)
      end,
      ["reset"] = x,
      ["stop"] = function()
        Y = false
      end,
    }
  end
  do
    local j, u = nil, nil
    local Y = {}
    local F = {
      ["sprintEnd"] = 0,
      ["sprintReady"] = 0,
      ["litheEnd"] = 0,
      ["litheReady"] = 0,
      ["wasVaulting"] = false,
      ["jukeEnd"] = 0,
      ["jukeReady"] = 0,
      ["crawlPulseAt"] = 0,
      ["adrenHighlight"] = nil,
    }
    local d = {
      {
        ["id"] = "lithe",
        ["cfg"] = "FakePerkLithe",
        ["icon"] = "⚡",
        ["nameTH"] = "หน้าต่างไว",
        ["nameEN"] = "QuickRec",
        ["col"] = Color3["fromRGB"](235, 65, 85),
      },
      {
        ["id"] = "adrenaline",
        ["cfg"] = "FakePerkAdrenaline",
        ["icon"] = "🩸",
        ["nameTH"] = "อะดรีนาลีน",
        ["nameEN"] = "Adren",
        ["col"] = Color3["fromRGB"](255, 70, 95),
      },
      {
        ["id"] = "snakestep",
        ["cfg"] = "FakePerkSnakeStep",
        ["icon"] = "🐍",
        ["nameTH"] = "ย่องไว",
        ["nameEN"] = "Snake",
        ["col"] = Color3["fromRGB"](95, 240, 120),
      },
      {
        ["id"] = "hyperact",
        ["cfg"] = "FakePerkHyperactive",
        ["icon"] = "🏃",
        ["nameTH"] = "เดินไว",
        ["nameEN"] = "Hyper",
        ["col"] = Color3["fromRGB"](110, 185, 255),
      },
    }
    local function e(j, u, Y)
      pcall(function()
        local F = workspace["CurrentCamera"]
        if not F then
          return
        end
        local d = Instance["new"]("Part")
        d["Name"] = "fAst_PerkBurst"
        d["Shape"] = Enum["PartType"]["Cylinder"]
        d["Anchored"] = true
        d["CanCollide"] = false
        d["CanQuery"] = false
        d["CanTouch"] = false
        d["CastShadow"] = false
        d["Material"] = Enum["Material"]["Neon"]
        d["Color"] = u
        d["Transparency"] = 0.2
        d["Size"] = Vector3["new"](0.12, 1.4, 1.4)
        d["CFrame"] = CFrame["new"](j) * CFrame["Angles"](0, 0, math["pi"] * 0.5)
        d["Parent"] = F
        if U then
          local j = TweenInfo["new"](0.42, Enum["EasingStyle"]["Quint"], Enum["EasingDirection"]["Out"]);
          (U:Create(d, j, { ["Transparency"] = 1, ["Size"] = Vector3["new"](0.05, Y or 8, Y or 8) })):Play()
        end
        task["delay"](0.46, function()
          pcall(function()
            d:Destroy()
          end)
        end)
      end)
    end
    local function S(j)
      local u, Y, F = nil, nil, math["huge"]
      for d, e in ipairs(o:GetPlayers()) do
        if e ~= N and (t(e) and (e["Character"] and e["Character"]["Parent"])) then
          local d = e["Character"]:FindFirstChild("HumanoidRootPart") or e["Character"]["PrimaryPart"]
          if d and d["Position"]["Y"] < 500 then
            local S = ((d["Position"] - j))["Magnitude"]
            if S < F then
              F = S
              u = e["Character"]
              Y = d
            end
          end
        end
      end
      return u, Y, F
    end
    local f = 0
    local y = false
    local function V(j, u)
      if not j or not u then
        return false
      end
      if
        j:GetAttribute("Vaulting") == true
        or j:GetAttribute("IsVaulting") == true
        or j:GetAttribute("isvaulting") == true
        or j:GetAttribute("Sliding") == true
        or j:GetAttribute("issliding") == true
      then
        return true
      end
      local Y = j:FindFirstChild("CheckInterractable")
      if Y and (Y:GetAttribute("isVaulting") == true or Y:GetAttribute("isSliding") == true) then
        return true
      end
      local F = tick()
      if (F - f) < 0.12 then
        return y
      end
      f = F
      y = false
      local d = u:FindFirstChildOfClass("Animator")
      if d then
        for j, u in ipairs(d:GetPlayingAnimationTracks()) do
          local Y = ((u["Name"] or "")):lower()
          if Y:find("vault") or Y:find("window") or Y:find("pallet") or Y:find("slide") then
            y = true
            return true
          end
        end
      end
      return false
    end
    local function g()
      if j and j["Parent"] then
        return j
      end
      local F = x()
      if not F then
        return nil
      end
      local e = F:FindFirstChild("fAst_FakePerkHUD")
      if e then
        pcall(function()
          e:Destroy()
        end)
      end
      j = Instance["new"]("ScreenGui")
      j["Name"] = "fAst_FakePerkHUD"
      j["ResetOnSpawn"] = false
      j["IgnoreGuiInset"] = true
      j["DisplayOrder"] = 995
      j["Parent"] = F
      u = Instance["new"]("Frame")
      u["Name"] = "PerkBar"
      local S = a()
      u["Size"] = UDim2["new"](0, 420, 0, 74)
      u["Position"] = S and UDim2["new"](0.5, -210, 0, 56) or UDim2["new"](1, -630, 1, -92)
      u["BackgroundTransparency"] = 1
      u["Parent"] = j
      if S then
        local j = Instance["new"]("UIScale")
        j["Scale"] = 0.78
        j["Parent"] = u
      end
      local f = Instance["new"]("UIListLayout")
      f["FillDirection"] = Enum["FillDirection"]["Horizontal"]
      f["HorizontalAlignment"] = S and Enum["HorizontalAlignment"]["Center"] or Enum["HorizontalAlignment"]["Right"]
      f["VerticalAlignment"] = Enum["VerticalAlignment"]["Center"]
      f["Padding"] = UDim["new"](0, S and 12 or 18)
      f["Parent"] = u
      table["clear"](Y)
      for j, F in ipairs(d) do
        local d = Instance["new"]("TextButton")
        d["Name"] = "Perk_" .. F["id"]
        d["LayoutOrder"] = j
        d["Size"] = UDim2["new"](0, 52, 0, 52)
        d["BackgroundTransparency"] = 1
        d["Text"] = ""
        d["AutoButtonColor"] = false
        d["Visible"] = false
        d["Parent"] = u
        local e = Instance["new"]("Frame")
        e["Size"] = UDim2["new"](0, 42, 0, 42)
        e["Position"] = UDim2["new"](0.5, 0, 0.5, 0)
        e["AnchorPoint"] = Vector2["new"](0.5, 0.5)
        e["Rotation"] = 45
        e["BackgroundColor3"] = Color3["fromRGB"](18, 20, 32)
        e["BackgroundTransparency"] = 0.12
        e["Parent"] = d
        local S = Instance["new"]("UICorner")
        S["CornerRadius"] = UDim["new"](0, 6)
        S["Parent"] = e
        local f = Instance["new"]("UIStroke")
        f["Color"] = F["col"]
        f["Thickness"] = 2
        f["Parent"] = e
        local y = Instance["new"]("TextLabel")
        y["Size"] = UDim2["new"](1, 0, 0, 28)
        y["Position"] = UDim2["new"](0, 0, 0, 6)
        y["BackgroundTransparency"] = 1
        y["Font"] = Enum["Font"]["GothamBlack"]
        y["TextSize"] = 20
        y["TextColor3"] = Color3["fromRGB"](255, 255, 255)
        y["Text"] = F["icon"]
        y["ZIndex"] = 3
        y["Parent"] = d
        local V = Instance["new"]("TextLabel")
        V["Size"] = UDim2["new"](1, 14, 0, 18)
        V["Position"] = UDim2["new"](0, -7, 1, -11)
        V["BackgroundTransparency"] = 1
        V["Font"] = Enum["Font"]["GothamBlack"]
        V["TextSize"] = 12
        V["TextColor3"] = F["col"]
        V["TextStrokeTransparency"] = 0.2
        V["Text"] = F["nameTH"]
        V["ZIndex"] = 4
        V["Parent"] = d
        Y[F["id"]] = { ["slot"] = d, ["diamond"] = e, ["stroke"] = f, ["iconLbl"] = y, ["cdLbl"] = V, ["def"] = F }
      end
      return j
    end
    local J = 0
    local n = 0
    local Z, R, G, D = nil, nil, nil, nil
    local s = 1.35
    local L = 27.2
    local function W()
      if Z and (Z["Parent"] and (R and R["Parent"])) then
        return R
      end
      pcall(function()
        local j = (type(gethui) == "function" and gethui()) or CoreGui or N:FindFirstChild("PlayerGui")
        if not j then
          return
        end
        local u = j:FindFirstChild("fAst_QuickRecoveryHUD")
        if u then
          u:Destroy()
        end
        Z = Instance["new"]("ScreenGui")
        Z["Name"] = "fAst_QuickRecoveryHUD"
        Z["ResetOnSpawn"] = false
        Z["IgnoreGuiInset"] = true
        Z["DisplayOrder"] = 950
        Z["Parent"] = j
        R = Instance["new"]("Frame")
        R["Name"] = "Bar"
        R["Size"] = UDim2["new"](0, 260, 0, 52)
        R["Position"] = UDim2["new"](0.5, -130, 1, -86)
        R["BackgroundColor3"] = Color3["fromRGB"](14, 15, 22)
        R["BackgroundTransparency"] = 0.08
        R["BorderSizePixel"] = 0
        R["Visible"] = false
        R["Parent"] = Z
        local Y = Instance["new"]("UICorner")
        Y["CornerRadius"] = UDim["new"](0, 10)
        Y["Parent"] = R
        local F = Instance["new"]("UIStroke")
        F["Color"] = Color3["fromRGB"](235, 55, 75)
        F["Thickness"] = 1.5
        F["Transparency"] = 0.25
        F["Parent"] = R
        local d = Instance["new"]("Frame")
        d["Size"] = UDim2["new"](0, 32, 0, 32)
        d["Position"] = UDim2["new"](0, 10, 0, 7)
        d["BackgroundColor3"] = Color3["fromRGB"](48, 18, 26)
        d["BorderSizePixel"] = 0
        d["Parent"] = R
        local e = Instance["new"]("UICorner")
        e["CornerRadius"] = UDim["new"](0, 7)
        e["Parent"] = d
        local S = Instance["new"]("TextLabel")
        S["Size"] = UDim2["new"](1, 0, 1, 0)
        S["BackgroundTransparency"] = 1
        S["Font"] = Enum["Font"]["GothamBold"]
        S["TextSize"] = 18
        S["TextColor3"] = Color3["fromRGB"](255, 95, 110)
        S["Text"] = "⚡"
        S["Parent"] = d
        local f = Instance["new"]("TextLabel")
        f["Size"] = UDim2["new"](0, 150, 0, 18)
        f["Position"] = UDim2["new"](0, 50, 0, 7)
        f["BackgroundTransparency"] = 1
        f["Font"] = Enum["Font"]["GothamBold"]
        f["TextSize"] = 13
        f["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
        f["TextColor3"] = Color3["fromRGB"](245, 247, 255)
        f["Text"] = "Quick Recovery"
        f["Parent"] = R
        local y = Instance["new"]("TextLabel")
        y["Size"] = UDim2["new"](0, 165, 0, 14)
        y["Position"] = UDim2["new"](0, 50, 0, 24)
        y["BackgroundTransparency"] = 1
        y["Font"] = Enum["Font"]["GothamMedium"]
        y["TextSize"] = 11
        y["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
        y["TextColor3"] = Color3["fromRGB"](255, 90, 105)
        y["Text"] = "SPEED +70% (27.2 WS)"
        y["Parent"] = R
        G = Instance["new"]("TextLabel")
        G["Size"] = UDim2["new"](0, 48, 0, 20)
        G["Position"] = UDim2["new"](1, -56, 0, 10)
        G["BackgroundTransparency"] = 1
        G["Font"] = Enum["Font"]["GothamBold"]
        G["TextSize"] = 13
        G["TextXAlignment"] = Enum["TextXAlignment"]["Right"]
        G["TextColor3"] = Color3["fromRGB"](255, 195, 200)
        G["Text"] = "1.3s"
        G["Parent"] = R
        local V = Instance["new"]("Frame")
        V["Size"] = UDim2["new"](1, -20, 0, 4)
        V["Position"] = UDim2["new"](0, 10, 1, -9)
        V["BackgroundColor3"] = Color3["fromRGB"](36, 38, 50)
        V["BorderSizePixel"] = 0
        V["Parent"] = R
        local o = Instance["new"]("UICorner")
        o["CornerRadius"] = UDim["new"](1, 0)
        o["Parent"] = V
        D = Instance["new"]("Frame")
        D["Size"] = UDim2["new"](1, 0, 1, 0)
        D["BackgroundColor3"] = Color3["fromRGB"](240, 62, 82)
        D["BorderSizePixel"] = 0
        D["Parent"] = V
        local A = Instance["new"]("UICorner")
        A["CornerRadius"] = UDim["new"](1, 0)
        A["Parent"] = D
      end)
      return R
    end
    table["insert"](
      c,
      A["Heartbeat"]:Connect(function()
        local j = I["FakePerkLithe"] or I["FakePerkAdrenaline"] or I["FakePerkSnakeStep"] or I["FakePerkHyperactive"]
        if not j then
          if u and u["Visible"] then
            u["Visible"] = false
          end
          if R and R["Visible"] then
            R["Visible"] = false
          end
          _G["_fAstQuickRecEnd"] = 0
          if F["adrenHighlight"] then
            pcall(function()
              F["adrenHighlight"]:Destroy()
            end)
            F["adrenHighlight"] = nil
          end
          return
        end
        local e = tick()
        local f = (e < F["litheEnd"]) or F["wasVaulting"]
        if a() and ((not f) and (e - n) < 0.08) then
          return
        end
        n = e
        local y = (N:GetAttribute("spectate") == true)
          or (N:GetAttribute("spectatingplayer") ~= nil)
          or (N:GetAttribute("IsDead") == true)
        local V = N["Team"] and N["Team"]["Name"]:lower() or ""
        if V:find("spectator") or V:find("lobby") then
          y = true
        end
        if y or t(N) then
          if u and u["Visible"] then
            u["Visible"] = false
          end
          if R and R["Visible"] then
            R["Visible"] = false
          end
          _G["_fAstQuickRecEnd"] = 0
          return
        end
        local o = N["Character"]
        local A = o and o:FindFirstChild("HumanoidRootPart")
        local U = o and o:FindFirstChildOfClass("Humanoid")
        if not o or not A or not U or A["Position"]["Y"] > 500 then
          if u then
            u["Visible"] = false
          end
          return
        end
        local Z = tick()
        local c = (o:GetAttribute("Knocked") == true)
          or (o:GetAttribute("Dying") == true)
          or (U["Health"] > 0 and (U["MaxHealth"] > 0 and U["Health"] < U["MaxHealth"] * 0.45))
        local x = (o:GetAttribute("IsCarried") == true) or (o:GetAttribute("IsHooked") == true)
        local v = U["MoveDirection"]
        local E = Vector3["new"](v["X"], 0, v["Z"])
        local X = E["Magnitude"] > 0.1
        local O = S(A["Position"])
        local q = I["FakePerkAdrenaline"]
          and (not c and (not x and (U["Health"] > 1 and U["Health"] < (U["MaxHealth"] * 0.92))))
        local b = O
          and (
            O:FindFirstChildOfClass("Highlight") ~= nil
            and O:FindFirstChildOfClass("Highlight") ~= F["adrenHighlight"]
          )
        if q and (O and (O["Parent"] and (not I["KillerESP"] or not b))) then
          local j = F["adrenHighlight"]
          if not j or not j["Parent"] or j["Adornee"] ~= O then
            if j then
              pcall(function()
                j:Destroy()
              end)
            end
            j = Instance["new"]("Highlight")
            j["Name"] = "fAst_AdrenKillerAura"
            j["FillColor"] = Color3["fromRGB"](255, 35, 70)
            j["FillTransparency"] = 0.55
            j["OutlineColor"] = Color3["fromRGB"](255, 210, 80)
            j["OutlineTransparency"] = 0.05
            j["DepthMode"] = Enum["HighlightDepthMode"]["AlwaysOnTop"]
            j["Adornee"] = O
            j["Parent"] = O
            F["adrenHighlight"] = j
          end
        elseif F["adrenHighlight"] then
          pcall(function()
            F["adrenHighlight"]:Destroy()
          end)
          F["adrenHighlight"] = nil
        end
        local k = K:IsKeyDown(Enum["KeyCode"]["LeftControl"]) or K:IsKeyDown(Enum["KeyCode"]["C"])
        local m = k
          or (o:GetAttribute("Crouching") == true)
          or (o:GetAttribute("IsCrouching") == true)
          or (o:GetAttribute("Crouchingserver") == true)
        local z = (o:GetAttribute("Sprinting") == true)
          or (o:GetAttribute("IsRunning") == true)
          or K:IsKeyDown(Enum["KeyCode"]["LeftShift"])
          or (U["WalkSpeed"] >= 15.2)
        local l = (not m) and ((not z) and (U["WalkSpeed"] > 8 and U["WalkSpeed"] <= 15))
        local r = o:FindFirstChild("CheckInterractable")
        local w = r ~= nil and (r:GetAttribute("isVaulting") == true or r:GetAttribute("isSliding") == true)
        if I["FakePerkLithe"] and (not Fc() and (not c and not x)) then
          if w then
            F["wasVaulting"] = true
          elseif F["wasVaulting"] then
            F["wasVaulting"] = false
            F["litheEnd"] = Z + s
            _G["_fAstQuickRecEnd"] = F["litheEnd"]
          end
        else
          F["wasVaulting"] = false
          if Z >= F["litheEnd"] then
            _G["_fAstQuickRecEnd"] = 0
          end
        end
        local Q = I["FakePerkLithe"] and ((Z < F["litheEnd"]) and (not c and (not x and not Fc())))
        if not Q then
          _G["_fAstQuickRecEnd"] = 0
        end
        if I["QuickRecoveryHUD"] and Q then
          local j = W()
          if j then
            local u = math["max"](0, F["litheEnd"] - Z)
            j["Visible"] = true
            if G then
              G["Text"] = string["format"]("%.1fs", u)
            end
            if D then
              D["Size"] = UDim2["new"](math["clamp"](u / s, 0, 1), 0, 1, 0)
            end
          end
        elseif R and R["Visible"] then
          R["Visible"] = false
        end
        local p = false
        local H = false
        local T = (_G["_fAstLastCharSpawnAt"] ~= nil) and ((Z - _G["_fAstLastCharSpawnAt"]) < 1.5)
        if
          not T
          and (
            not Fc()
            and (
              not c
              and (
                not x
                and (
                  X
                  and (
                    o:GetAttribute("Immobile") ~= true
                    and (o:GetAttribute("IsStunned") ~= true and o:GetAttribute("AC_ServerAnchor") ~= true)
                  )
                )
              )
            )
          )
        then
          local j = nil
          if Q and not w then
            j = L
          elseif I["FakePerkSnakeStep"] and (m and (U["WalkSpeed"] >= 3.5 and U["WalkSpeed"] <= 9.6)) then
            p = true
            j = 9.2
          elseif I["FakePerkHyperactive"] and l then
            H = true
            j = 14.5
          end
          if j and U["WalkSpeed"] < j then
            U["WalkSpeed"] = j
          end
        end
        if Z - J >= 0.1 then
          J = Z
          if I["FakePerkHUD"] then
            g()
            if u then
              u["Visible"] = true
              local j = (h == "EN")
              for u, d in ipairs(d) do
                local e = Y[d["id"]]
                if e then
                  local u = (I[d["cfg"]] == true)
                  e["slot"]["Visible"] = u
                  if u then
                    local u, Y = false, 0
                    if d["id"] == "sprint" then
                      u = Z < F["sprintEnd"]
                      Y = math["max"](0, F["sprintReady"] - Z)
                    elseif d["id"] == "lithe" then
                      u = Z < F["litheEnd"]
                      Y = math["max"](0, F["litheReady"] - Z)
                    elseif d["id"] == "adrenaline" then
                      u = (not c and (U["Health"] > 1 and U["Health"] < U["MaxHealth"] * 0.92))
                    elseif d["id"] == "tenacity" then
                      u = c and not x
                    elseif d["id"] == "alertjuke" then
                      u = Z < F["jukeEnd"]
                      Y = math["max"](0, F["jukeReady"] - Z)
                    elseif d["id"] == "snakestep" then
                      u = p
                    elseif d["id"] == "hyperact" then
                      u = H
                    end
                    if u then
                      e["diamond"]["BackgroundColor3"] = d["col"]
                      e["diamond"]["BackgroundTransparency"] = 0.35
                      e["stroke"]["Color"] = Color3["fromRGB"](255, 255, 255)
                      e["stroke"]["Thickness"] = 2.6
                      e["iconLbl"]["TextTransparency"] = 0
                      e["cdLbl"]["Text"] = "ACTIVE"
                      e["cdLbl"]["TextColor3"] = Color3["fromRGB"](255, 255, 255)
                    elseif Y > 0.1 then
                      e["diamond"]["BackgroundColor3"] = Color3["fromRGB"](14, 15, 22)
                      e["diamond"]["BackgroundTransparency"] = 0.25
                      e["stroke"]["Color"] = Color3["fromRGB"](70, 76, 98)
                      e["stroke"]["Thickness"] = 1.5
                      e["iconLbl"]["TextTransparency"] = 0.55
                      e["cdLbl"]["Text"] = string["format"]("%.0fs", math["ceil"](Y))
                      e["cdLbl"]["TextColor3"] = Color3["fromRGB"](165, 175, 200)
                    else
                      e["diamond"]["BackgroundColor3"] = Color3["fromRGB"](18, 22, 36)
                      e["diamond"]["BackgroundTransparency"] = 0.12
                      e["stroke"]["Color"] = d["col"]
                      e["stroke"]["Thickness"] = 2
                      e["iconLbl"]["TextTransparency"] = 0
                      e["cdLbl"]["Text"] = j and d["nameEN"] or d["nameTH"]
                      e["cdLbl"]["TextColor3"] = d["col"]
                    end
                  end
                end
              end
            end
          elseif u then
            u["Visible"] = false
          end
        end
      end)
    )
    _G["_fAstClearFakePerks"] = function()
      _G["_fAstQuickRecEnd"] = 0
      if Z then
        pcall(function()
          Z:Destroy()
        end)
        Z, R, G, D = nil, nil, nil, nil
      end
      if F["adrenHighlight"] then
        pcall(function()
          F["adrenHighlight"]:Destroy()
        end)
        F["adrenHighlight"] = nil
      end
      if j then
        pcall(function()
          j:Destroy()
        end)
        j = nil
        u = nil
      end
    end
  end
  do
    local j = 196.2
    local u = 95
    local Y = 0.35
    local F = 70
    local d = 22
    local e = nil
    local S = {}
    local f = nil
    local y, V = nil, nil
    local A = 0
    local function g()
      local j = workspace["CurrentCamera"]
      if not j then
        return nil
      end
      if not e or not e["Parent"] or e["Parent"] ~= j then
        local u = j:FindFirstChild("fAst_CureFlaskArc")
        if u then
          e = u
        else
          e = Instance["new"]("Folder")
          e["Name"] = "fAst_CureFlaskArc"
          e["Parent"] = j
        end
      end
      return e
    end
    local function U()
      for j, u in ipairs(S) do
        if u then
          u["Transparency"] = 1
        end
      end
      if f then
        f["Transparency"] = 1
      end
      if V then
        V["Visible"] = false
      end
    end
    local function n(F, e, y, V)
      local o = g()
      if not o then
        return
      end
      local A = V and Color3["fromRGB"](70, 255, 165) or Color3["fromRGB"](165, 225, 255)
      local K = ((e["Unit"] + Vector3["new"](0, Y, 0)))["Unit"] * u
      local J = Vector3["new"](0, -j, 0)
      local U = F
      local n = false
      for j = 1, d, 1 do
        local u = S[j]
        if not u or not u["Parent"] then
          u = Instance["new"]("Part")
          u["Name"] = "fAst_ArcSeg_" .. j
          u["Anchored"] = true
          u["CanCollide"] = false
          u["CanQuery"] = false
          u["CanTouch"] = false
          u["CastShadow"] = false
          u["Material"] = Enum["Material"]["Neon"]
          u["Parent"] = o
          S[j] = u
        end
        if n then
          u["Transparency"] = 1
        else
          local Y = j * 0.055
          local d = (F + K * Y) + ((0.5 * J) * Y) * Y
          local e = d - U
          local S = e["Magnitude"]
          if S > 0.05 then
            u["Color"] = A
            u["Transparency"] = 0.2
            u["Size"] = Vector3["new"](0.14, 0.14, S)
            u["CFrame"] = CFrame["lookAt"](U, d) * CFrame["new"](0, 0, -S * 0.5)
          else
            u["Transparency"] = 1
          end
          if y and ((d - y))["Magnitude"] < 3.5 then
            n = true
          end
          U = d
        end
      end
      if y then
        if not f or not f["Parent"] then
          f = Instance["new"]("Part")
          f["Name"] = "fAst_CureLandRing"
          f["Shape"] = Enum["PartType"]["Cylinder"]
          f["Anchored"] = true
          f["CanCollide"] = false
          f["CanQuery"] = false
          f["CanTouch"] = false
          f["CastShadow"] = false
          f["Material"] = Enum["Material"]["Neon"]
          f["Size"] = Vector3["new"](0.12, 4.2, 4.2)
          f["Parent"] = o
        end
        f["Color"] = A
        f["Transparency"] = 0.25
        f["CFrame"] = CFrame["new"](y + Vector3["new"](0, 0.15, 0)) * CFrame["Angles"](0, 0, math["pi"] * 0.5)
      elseif f then
        f["Transparency"] = 1
      end
    end
    local function Z(j, u, Y)
      if not j then
        if V then
          V["Visible"] = false
        end
        return
      end
      local F = workspace["CurrentCamera"]
      if not F then
        if V then
          V["Visible"] = false
        end
        return
      end
      local d, e = F:WorldToViewportPoint(j)
      if not e or d["Z"] <= 0 then
        if V then
          V["Visible"] = false
        end
        return
      end
      if not y or not y["Parent"] then
        local j = x()
        if not j then
          return
        end
        local u = j:FindFirstChild("fAst_KillerSkillLockGui")
        if u then
          pcall(function()
            u:Destroy()
          end)
        end
        y = Instance["new"]("ScreenGui")
        y["Name"] = "fAst_KillerSkillLockGui"
        y["ResetOnSpawn"] = false
        y["IgnoreGuiInset"] = true
        y["DisplayOrder"] = 997
        y["Parent"] = j
        V = Instance["new"]("TextLabel")
        V["Size"] = UDim2["new"](0, 150, 0, 26)
        V["AnchorPoint"] = Vector2["new"](0.5, 1)
        V["BackgroundTransparency"] = 1
        V["Font"] = Enum["Font"]["GothamBlack"]
        V["TextSize"] = 14
        V["TextStrokeTransparency"] = 0.25
        V["Parent"] = y
      end
      V["Visible"] = true
      V["Position"] = UDim2["fromOffset"](d["X"], d["Y"] - 12)
      V["Text"] = u
      V["TextColor3"] = Y
    end
    local function G(j, u)
      local Y = workspace["CurrentCamera"]
      local F = N and N["Character"]
      local d = F and (F:FindFirstChild("HumanoidRootPart") or F["PrimaryPart"])
      if not Y or not d then
        return nil, nil
      end
      local e = Vector2["new"](Y["ViewportSize"]["X"] * 0.5, Y["ViewportSize"]["Y"] * 0.5)
      local S, f, y = nil, nil, math["huge"]
      for F, V in ipairs(o:GetPlayers()) do
        if V ~= N and (not t(V) and (V["Character"] and V["Character"]["Parent"])) then
          local F = V["Character"]
          local o = F:FindFirstChildOfClass("Humanoid")
          local A = F:FindFirstChild("UpperTorso") or F:FindFirstChild("Torso") or F:FindFirstChild("HumanoidRootPart")
          if
            o
            and (
              o["Health"] > 1
              and (
                A
                and (
                  A["Position"]["Y"] < 500
                  and (
                    F:GetAttribute("Knocked") ~= true
                    and (
                      F:GetAttribute("IsCarried") ~= true
                      and (F:GetAttribute("IsHooked") ~= true and F:GetAttribute("Dying") ~= true)
                    )
                  )
                )
              )
            )
          then
            local V = ((A["Position"] - d["Position"]))["Magnitude"]
            if V <= j and V > 1 then
              local j, d = Y:WorldToViewportPoint(A["Position"])
              if d and j["Z"] > 0 then
                local Y = ((Vector2["new"](j["X"], j["Y"]) - e))["Magnitude"]
                if Y <= u then
                  local j = Y + (V * 1.4)
                  if j < y then
                    y = j
                    S = F
                    f = A
                  end
                end
              end
            end
          end
        end
      end
      return S, f
    end
    local D = nil
    local s = RaycastParams["new"]()
    s["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
    s["IgnoreWater"] = true
    local function L()
      if D ~= nil then
        return D or nil
      end
      local j, u = pcall(function()
        local j = J:FindFirstChild("Modules")
        local u = j and (j:FindFirstChild("Killers") and j["Killers"]:FindFirstChild("Cure"))
        local Y = u and u:FindFirstChild("FlaskTrajectory")
        return Y and require(Y) or nil
      end)
      D = (j and (type(u) == "table" and type(u["trace"]) == "function")) and u or false
      return D or nil
    end
    local function h()
      local d = L()
      if d then
        local e = (typeof(d["Gravity"]) == "Vector3" and math["abs"](d["Gravity"]["Y"])) or j
        local S = tonumber(d["ThrowSpeed"]) or u
        local f = tonumber(d["UpBias"]) or Y
        local y = tonumber(d["TravelSpeed"]) or F
        local V = tonumber(d["TimeStep"]) or 0.04
        local o = tonumber(d["Steps"]) or 80
        return e, S, f, y, V, o, d
      end
      return j, u, Y, F, 0.04, 80, nil
    end
    local function W(j, u)
      local Y = j["Unit"]
      local F = u
      local d = Y["Y"]
      local e = (F * d) * (F * d) - (F * F - 1)
      local S = (F * d) + math["sqrt"](math["max"](0, e))
      local f = (Y * S) - Vector3["new"](0, F, 0)
      if f["Magnitude"] < 0.05 then
        return Y
      end
      return f["Unit"]
    end
    local function v(j, u, Y, F, d, e, S)
      local f = u - j
      local y = Vector3["new"](f["X"], 0, f["Z"])
      local V = y["Magnitude"]
      local o = f["Y"]
      if V < 0.5 then
        local j = f["Magnitude"] > 0.01 and W(f["Unit"], e) or Vector3["new"](0, -1, 0)
        return j, math["clamp"](f["Magnitude"] / S, 0.04, 1.5), true
      end
      local A = d * d
      local K = A * A
      local g = K - F * ((F * V) * V + (2 * o) * A)
      if g < 0 then
        if Y then
          return nil, 0, false
        end
        local j = math["rad"](42)
        local u = y["Unit"]
        local F = ((u * math["cos"](j) + Vector3["new"](0, math["sin"](j), 0)))["Unit"]
        local d = f["Magnitude"] * 1.15
        return W(F, e), math["clamp"](d / S, 0.05, 2.2), false
      end
      local J = math["sqrt"](g)
      local U = Y and math["atan2"](A + J, F * V) or math["atan2"](A - J, F * V)
      if Y and U > math["rad"](76) then
        return nil, 0, false
      end
      local n = math["cos"](U)
      local Z = math["sin"](U)
      local R = y["Unit"]
      local N = ((R * n + Vector3["new"](0, Z, 0)))["Unit"]
      local G = W(N, e)
      local c = V / math["max"](d * n, 1)
      local D = N * d
      local x = Vector3["new"](0, -F, 0)
      local s = math["clamp"](math["ceil"](c / 0.04), 2, 40)
      local I = 0
      local L = j
      for u = 1, s, 1 do
        local Y = c * (u / s)
        local F = (j + D * Y) + (0.5 * x) * (Y * Y)
        I = I + ((F - L))["Magnitude"]
        L = F
      end
      local h = math["clamp"](I / S, 0.04, 2.4)
      return G, h, true
    end
    local function E(j, u, Y, F, d, e)
      if not e or type(e["trace"]) ~= "function" or type(e["cast"]) ~= "function" then
        return true, nil
      end
      local S = d and { d } or {}
      local f, y, V = pcall(e["trace"], j, u, function(j, u)
        return e["cast"](workspace, j, u, S)
      end)
      if not f or not y then
        return true, nil
      end
      if V and (Y and V:IsDescendantOf(Y)) then
        return true, V
      end
      local o = y["EndPosition"]
      if typeof(o) == "Vector3" and ((o - F))["Magnitude"] <= 4.5 then
        return true, V
      end
      return false, V
    end
    local function X(j, u, Y)
      local F = N and N["Character"]
      local d = Y or (u and u["Parent"])
      local e = (d and d:FindFirstChild("HumanoidRootPart")) or u
      local S = d and d:FindFirstChildOfClass("Humanoid")
      local f, y, V, o, A, K, g = h()
      local J = Vector3["zero"]
      if type(_G["_fAstSampleSurvVel"]) == "function" and (d and e) then
        J = _G["_fAstSampleSurvVel"](d, e, S)
      else
        local j = (e and e["AssemblyLinearVelocity"]) or u["AssemblyLinearVelocity"] or Vector3["zero"]
        J = Vector3["new"](j["X"], 0, j["Z"])
        if J["Magnitude"] > 35 then
          J = Vector3["zero"]
        end
      end
      local U = 0.04
      pcall(function()
        local j = N:GetNetworkPing()
        if type(j) == "number" and (j > 0 and j < 0.5) then
          U = math["clamp"](j * 0.75, 0.015, 0.11)
        end
      end)
      local n = {}
      if F then
        table["insert"](n, F)
      end
      if d then
        table["insert"](n, d)
      end
      s["FilterDescendantsInstances"] = n
      local function Z(u, Y)
        local F = u
        local d, e, S = nil, 0.15, false
        for A = 1, 3, 1 do
          d, e, S = v(j, F, Y, f, y, V, o)
          if not d then
            return nil, nil, false
          end
          local K = u + J * (e + U)
          local g = K - u
          if g["Magnitude"] > 0.5 then
            local j = workspace:Raycast(u, g, s)
            if j then
              local Y = math["max"](0, j["Distance"] - 1.25)
              K = u + g["Unit"] * Y
            end
          end
          F = K
        end
        d, K, S = v(j, F, Y, f, y, V, o)
        return d, F, S
      end
      local R = {}
      if e then
        table["insert"](R, e["Position"] - Vector3["new"](0, 0.85, 0))
      end
      local G = d and (d:FindFirstChild("UpperTorso") or d:FindFirstChild("Torso"))
      if G then
        table["insert"](R, G["Position"])
      elseif u and u ~= e then
        table["insert"](R, u["Position"])
      end
      local c = d and d:FindFirstChild("Head")
      if c then
        table["insert"](R, c["Position"])
      end
      if #R == 0 then
        table["insert"](R, u["Position"])
      end
      local D, x = nil, R[1]
      for B, P in ipairs(R) do
        local M, u = Z(P, false)
        if M then
          if not D then
            D, x = M, u
          end
          if E(j, M, d, u, F, g) then
            return M, u, true, false
          end
        end
      end
      local I = e and (e["Position"] - Vector3["new"](0, 0.5, 0)) or R[1]
      local L, W = Z(I, true)
      if L and E(j, L, d, W, F, g) then
        return L, W, true, true
      end
      return D or ((R[1] - j))["Unit"], x, false, false
    end
    local function O(j, u)
      local Y = workspace["CurrentCamera"]
      local F = N and N["Character"]
      local d = F and (F:FindFirstChild("HumanoidRootPart") or F["PrimaryPart"])
      if not Y or not d then
        return nil, nil, nil, nil, false, false
      end
      local e = Vector2["new"](Y["ViewportSize"]["X"] * 0.5, Y["ViewportSize"]["Y"] * 0.5)
      local S = {}
      for j, F in ipairs(o:GetPlayers()) do
        if F ~= N and (not t(F) and (F["Character"] and F["Character"]["Parent"])) then
          local j = F["Character"]
          local f = j:FindFirstChildOfClass("Humanoid")
          local y = j:FindFirstChild("HumanoidRootPart") or j:FindFirstChild("UpperTorso") or j:FindFirstChild("Torso")
          if
            f
            and (
              f["Health"] > 1
              and (
                y
                and (
                  y["Position"]["Y"] < 500
                  and (
                    j:GetAttribute("Knocked") ~= true
                    and (
                      j:GetAttribute("IsCarried") ~= true
                      and (j:GetAttribute("IsHooked") ~= true and j:GetAttribute("Dying") ~= true)
                    )
                  )
                )
              )
            )
          then
            if type(_G["_fAstSampleSurvVel"]) == "function" then
              _G["_fAstSampleSurvVel"](j, y, f)
            end
            local F = ((y["Position"] - d["Position"]))["Magnitude"]
            if F <= 140 and F > 1 then
              local d, f = Y:WorldToViewportPoint(y["Position"])
              if f and d["Z"] > 0 then
                local Y = ((Vector2["new"](d["X"], d["Y"]) - e))["Magnitude"]
                if Y <= u then
                  table["insert"](S, { ["c"] = j, ["hrp"] = y, ["baseScore"] = Y + (F * 1.4) })
                end
              end
            end
          end
        end
      end
      if #S == 0 then
        return nil, nil, nil, nil, false, false
      end
      if #S > 1 then
        table["sort"](S, function(j, u)
          return j["baseScore"] < u["baseScore"]
        end)
      end
      local f, y, V, A = nil, nil, nil, nil
      local K, g, J = false, false, math["huge"]
      local U = math["min"](#S, 3)
      for u = 1, U, 1 do
        local Y = S[u]
        if K and (not g and Y["baseScore"] >= J) then
          break
        end
        local F, d, e, o = X(j, Y["hrp"], Y["c"])
        local U = ((e and 0 or 10000) + (o and 120 or 0)) + Y["baseScore"]
        if U < J then
          J = U
          f = Y["c"]
          y = Y["hrp"]
          V = F
          A = d
          K = e
          g = o
        end
      end
      return f, y, V, A, K, g
    end
    _G["_fAstComputeSilentFlaskDir"] = function(j)
      local u = N and N["Character"]
      if not u or u:GetAttribute("IsCarrying") == true then
        return nil
      end
      local Y = math["max"](tonumber(I["FovRadius"]) or 220, 520)
      local F, d, e = O(j, Y)
      return e
    end
    local q = 59.5
    local b = 140
    local k = 4
    local m = nil
    local z = RaycastParams["new"]()
    z["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
    z["IgnoreWater"] = true
    local l = setmetatable({}, { ["__mode"] = "k" })
    task["spawn"](function()
      pcall(function()
        local j = J:FindFirstChild("Modules")
        local u = j and (j:FindFirstChild("Killers") and j["Killers"]:FindFirstChild("Butcher"))
        local Y = u and u:FindFirstChild("ChainWrap")
        local F = Y and require(Y) or nil
        m = (type(F) == "table" and type(F["castSkippingInvisible"]) == "function") and F or false
      end)
    end)
    local function r(j, u, Y)
      local F = os["clock"]()
      local d = u["Position"]
      local e = l[j]
      if not e then
        e = { ["pos"] = d, ["t"] = F, ["vel"] = Vector3["zero"] }
        l[j] = e
      else
        local j = F - e["t"]
        if j >= 0.03 then
          if j <= 0.45 then
            local u = (d - e["pos"]) / j
            local Y = Vector3["new"](u["X"], 0, u["Z"])
            if Y["Magnitude"] <= 38 then
              e["vel"] = e["vel"]:Lerp(Y, 0.55)
            else
              e["vel"] = Vector3["zero"]
            end
          else
            e["vel"] = Vector3["zero"]
          end
          e["pos"] = d
          e["t"] = F
        end
      end
      if e["vel"]["Magnitude"] > 0.6 then
        return e["vel"]
      end
      local S = u["AssemblyLinearVelocity"]
      if S and ((Vector3["new"](S["X"], 0, S["Z"]))["Magnitude"] > 0.8 and S["Magnitude"] < 40) then
        return Vector3["new"](S["X"], 0, S["Z"])
      end
      if Y and Y["MoveDirection"]["Magnitude"] > 0.05 then
        local u = math["max"](tonumber(j:GetAttribute("Speed")) or tonumber(Y["WalkSpeed"]) or 16, 14)
        local F = Vector3["new"](Y["MoveDirection"]["X"], 0, Y["MoveDirection"]["Z"])
        if F["Magnitude"] > 0.01 then
          return F["Unit"] * u
        end
      end
      return Vector3["zero"]
    end
    _G["_fAstSampleSurvVel"] = r
    local function w()
      if m ~= nil then
        return m or nil
      end
      local j, u = pcall(function()
        local j = J:FindFirstChild("Modules")
        local u = j and (j:FindFirstChild("Killers") and j["Killers"]:FindFirstChild("Butcher"))
        local Y = u and u:FindFirstChild("ChainWrap")
        return Y and require(Y) or nil
      end)
      m = (j and (type(u) == "table" and type(u["castSkippingInvisible"]) == "function")) and u or false
      return m or nil
    end
    local function Q(j)
      local u = j and j:FindFirstChild("Head")
      if u then
        return u["Position"]
      end
      local Y = j and (j:FindFirstChild("Left Arm") or j:FindFirstChild("LeftHand"))
      if Y then
        return ((Y["CFrame"] * CFrame["new"](0, -Y["Size"]["Y"] * 0.5, 0)))["Position"]
      end
      local F = j and (j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"])
      return F and (F["Position"] + Vector3["new"](0, 1.5, 0)) or nil
    end
    local function p(j, u)
      local Y = j and j:FindFirstChild("HumanoidRootPart")
      if not Y or typeof(u) ~= "Vector3" then
        return false
      end
      local F = Vector3["new"](u["X"], 0, u["Z"])
      if F["Magnitude"] <= 0.2 then
        return true
      end
      local d = Y["CFrame"]["LookVector"]
      local e = Vector3["new"](d["X"], 0, d["Z"])
      if e["Magnitude"] < 0.001 then
        return true
      end
      return F["Unit"]:Dot(e["Unit"]) >= -0.18
    end
    local function H(j, u, Y, F)
      local d = F - Y
      if d["Magnitude"] <= 0.5 then
        return true
      end
      local e = { j }
      for j, B in ipairs(u) do
        e[#e + 1] = B
      end
      for j, B in ipairs(R:GetTagged("Endurance")) do
        e[#e + 1] = B
      end
      z["FilterDescendantsInstances"] = e
      local S = w()
      if S then
        local j, u = pcall(S["castSkippingInvisible"], Y, d, 0, z)
        if j then
          return u == nil
        end
      end
      local f = workspace:Raycast(Y, d, z)
      return f == nil
    end
    local function T(j, u)
      local Y = workspace["CurrentCamera"]
      local F = N and N["Character"]
      local d = Q(F)
      if not Y or not F or not d then
        return nil, nil, nil
      end
      local e = Y["CFrame"]["LookVector"]
      local S = 0.015
      if u then
        pcall(function()
          if N and type(N["GetNetworkPing"]) == "function" then
            S = math["clamp"](N:GetNetworkPing() * 0.35, 0.01, 0.06)
          end
        end)
      end
      local f = {}
      local y = {}
      for j, u in ipairs(o:GetPlayers()) do
        if u ~= N and (not t(u) and (u["Character"] and u["Character"]["Parent"])) then
          y[u["Character"]] = true
          f[#f + 1] = u["Character"]
        end
      end
      for j, u in ipairs(R:GetTagged("SurvivorBot")) do
        if u ~= F and (u["Parent"] and not y[u]) then
          y[u] = true
          f[#f + 1] = u
        end
      end
      local V, A, K, g = nil, nil, nil, math["huge"]
      for j, Y in ipairs(f) do
        local y = Y:FindFirstChildOfClass("Humanoid")
        local o = Y:FindFirstChild("HumanoidRootPart") or Y:FindFirstChild("UpperTorso") or Y:FindFirstChild("Torso")
        if
          y
          and (
            y["Health"] > 0
            and (
              o
              and (
                o["Position"]["Y"] < 500
                and (
                  Y:GetAttribute("Knocked") ~= true
                  and (
                    not Y:HasTag("Knocked")
                    and (
                      Y:GetAttribute("IsCarried") ~= true
                      and (
                        Y:GetAttribute("IsCarrying") ~= true
                        and (
                          Y:GetAttribute("IsHooked") ~= true
                          and (
                            Y:GetAttribute("Trapped") ~= true
                            and (Y:GetAttribute("Dying") ~= true and not Y:HasTag("Endurance"))
                          )
                        )
                      )
                    )
                  )
                )
              )
            )
          )
        then
          local j = r(Y, o, y)
          local J = o["Position"] + Vector3["new"](0, 0.25, 0)
          local U = ((J - d))["Magnitude"]
          if U <= q and U > 1 then
            local y = J
            for u = 1, 3, 1 do
              local Y = ((y - d))["Magnitude"]
              local F = math["clamp"](math["max"](Y - k, 0) / b, 0, 0.45)
              y = J + j * (F + S)
            end
            local U = y
            local n = true
            if u then
              local j = H(F, f, d, y)
              n = j
              if not j and H(F, f, d, J) then
                U = J
                n = true
              end
            end
            local Z = U - d
            local R = Z["Magnitude"]
            if R <= q and R > 0.5 then
              local j = Z["Unit"]
              if p(F, j) then
                local u = math["clamp"](e:Dot(j), -1, 1)
                local F = math["deg"](math["acos"](u))
                local d = ((F * 1.8) + (R * 0.9)) + (n and 0 or 5000)
                if d < g then
                  g = d
                  V = Y
                  A = o
                  K = j
                end
              end
            end
          end
        end
      end
      return V, A, K
    end
    _G["_fAstComputeSilentChainDir"] = function(j)
      local u = N and N["Character"]
      if not u or u:GetAttribute("IsCarrying") == true or u:GetAttribute("IsStunned") == true then
        return nil
      end
      local Y = math["max"](tonumber(I["FovRadius"]) or 220, 420)
      local F, d, e = T(Y, true)
      return e
    end
    local C = 0
    local i = setmetatable({}, { ["__mode"] = "k" })
    local function jF()
      if not K["TouchEnabled"] then
        return
      end
      local j = N and N:FindFirstChild("PlayerGui")
      if not j then
        return
      end
      for j, u in ipairs(j:GetChildren()) do
        if u:IsA("ScreenGui") and not u["Name"]:find("fAst") then
          for j, u in ipairs(u:QueryDescendants("TextButton, ImageButton")) do
            if (u:IsA("TextButton") or u:IsA("ImageButton")) and not i[u] then
              local j = u["Name"]:lower()
              if
                j:find("ability")
                or j:find("power")
                or j:find("skill")
                or j:find("flask")
                or j:find("throw")
                or j:find("grab")
                or j:find("stalk")
                or j:find("move")
                or j:find("secondary")
                or j:find("alt")
              then
                i[u] = true
                table["insert"](
                  c,
                  u["InputBegan"]:Connect(function(j)
                    if
                      j["UserInputType"] == Enum["UserInputType"]["Touch"]
                      or j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
                    then
                      local j = N and N["Character"]
                      if not j then
                        return
                      end
                      local u = tostring(j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or "")
                      if (u == "Stalker" or j:GetAttribute("Stalker") == true) and I["StalkerGrabAimbot"] then
                        A = tick() + 1.35
                      elseif (u == "Cure" or j:GetAttribute("Cure") == true) and I["CureFlaskAimbot"] then
                        C = tick() + 1.8
                      end
                    end
                  end)
                )
              end
            end
          end
        end
      end
    end
    task["defer"](jF)
    local BF = 0
    table["insert"](
      c,
      K["InputBegan"]:Connect(function(j, u)
        if u then
          return
        end
        local Y = N and N["Character"]
        if not Y or Y:GetAttribute("IsCarrying") == true then
          return
        end
        local F = tostring(Y:GetAttribute("MorphedKiller") or Y:GetAttribute("RankedMorphedKiller") or "")
        if I["StalkerGrabAimbot"] and (F == "Stalker" or Y:GetAttribute("Stalker") == true) then
          if
            j["KeyCode"] == Enum["KeyCode"]["Q"]
            or j["KeyCode"] == Enum["KeyCode"]["E"]
            or j["KeyCode"] == Enum["KeyCode"]["R"]
          then
            A = tick() + 1.1
          end
        elseif I["CureFlaskAimbot"] and (F == "Cure" or Y:GetAttribute("Cure") == true) then
          if
            j["UserInputType"] == Enum["UserInputType"]["MouseButton2"]
            or j["KeyCode"] == Enum["KeyCode"]["Q"]
            or j["KeyCode"] == Enum["KeyCode"]["E"]
          then
            C = tick() + 1.6
          end
        end
      end)
    )
    local function PF()
      local j = N and N["Character"]
      local u = workspace["CurrentCamera"]
      if not j or not u then
        U()
        return
      end
      local Y = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
      if not Y then
        U()
        return
      end
      local F = tick()
      local d = tostring(j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or "")
      local e = (d == "Cure") or (j:GetAttribute("Cure") == true) or (j:FindFirstChild("Flask") ~= nil)
      local y = (d == "Stalker") or (j:GetAttribute("Stalker") == true)
      local o = (d == "Butcher") or (j:GetAttribute("Butcher") == true)
      local g = a()
      if K["TouchEnabled"] and (((e and I["CureFlaskAimbot"]) or (y and I["StalkerGrabAimbot"])) and (F - BF) >= 8) then
        BF = F
        task["spawn"](pcall, jF)
      end
      if e and I["CureFlaskAimbot"] then
        if
          not _G["_fAstSpearNcHooked"]
          and (
            _G["_fAstFlaskProxyHookedChar"] ~= j
            and (
              j:FindFirstChild("Animations") ~= nil
              and ((F - (_G["_fAstCureHookLastTry"] or 0)) >= 5 and type(_G["_fAstEnsureSpearNcHook"]) == "function")
            )
          )
        then
          _G["_fAstCureHookLastTry"] = F
          pcall(_G["_fAstEnsureSpearNcHook"])
        end
        for j, u in ipairs(S) do
          if u then
            u["Transparency"] = 1
          end
        end
        if f then
          f["Transparency"] = 1
        end
        if j:GetAttribute("IsCarrying") == true then
          U()
          return
        end
        local u = workspace["CurrentCamera"]
        local d = (u and u["CFrame"]["Position"]) or (Y["Position"] + Vector3["new"](0, 1.8, 0))
        local e = math["max"](tonumber(I["FovRadius"]) or 220, 520)
        local y = _G["_fAstCureTagCache"]
        if not y or (F - (y["at"] or 0)) >= 0.08 then
          local j, u, Y, S, f, V = O(d, e)
          y = { ["at"] = F, ["part"] = u, ["isClear"] = f, ["isLob"] = V }
          _G["_fAstCureTagCache"] = y
        end
        local V = (y["part"] and y["part"]["Parent"]) and y["part"] or nil
        local o, A = y["isClear"] == true, y["isLob"] == true
        if V then
          local u = math["floor"](((V["Position"] - Y["Position"]))["Magnitude"] * 0.28 + 0.5)
          local F = _G["_fAstSpearNcHooked"] or (_G["_fAstFlaskProxyHookedChar"] == j)
          local d, e
          if not o then
            d = "▼ FLASK BLOCKED • " .. (u .. "m")
            e = Color3["fromRGB"](255, 165, 65)
          elseif A then
            d = (F and "▼ FLASK LOB • " or "▼ FLASK AIM • ") .. (u .. "m")
            e = Color3["fromRGB"](115, 225, 255)
          else
            d = (F and "▼ FLASK SILENT • " or "▼ FLASK AIM • ") .. (u .. "m")
            e = Color3["fromRGB"](75, 255, 165)
          end
          Z(V["Position"] + Vector3["new"](0, 2.2, 0), d, e)
        else
          U()
        end
        return
      end
      if o and I["ButcherChainAimbot"] then
        U()
        if
          not _G["_fAstSpearNcHooked"]
          and (
            _G["_fAstChainProxyHookedChar"] ~= j
            and (
              j:FindFirstChild("Animations") ~= nil
              and ((F - (_G["_fAstChainHookLastTry"] or 0)) >= 5 and type(_G["_fAstEnsureSpearNcHook"]) == "function")
            )
          )
        then
          _G["_fAstChainHookLastTry"] = F
          pcall(_G["_fAstEnsureSpearNcHook"])
        end
        if j:GetAttribute("IsCarrying") == true or j:GetAttribute("IsStunned") == true then
          if V then
            V["Visible"] = false
          end
          return
        end
        local u = math["max"](tonumber(I["FovRadius"]) or 220, 420)
        local d, e = T(u, false)
        if e then
          local u = math["floor"](((e["Position"] - Y["Position"]))["Magnitude"] * 0.28 + 0.5)
          local F = _G["_fAstSpearNcHooked"] or (_G["_fAstChainProxyHookedChar"] == j)
          Z(
            e["Position"] + Vector3["new"](0, 2.2, 0),
            (F and "▼ CHAIN SILENT • " or "▼ CHAIN AIM • ") .. (u .. "m"),
            Color3["fromRGB"](255, 130, 60)
          )
        else
          if V then
            V["Visible"] = false
          end
        end
        return
      end
      if y and I["StalkerGrabAimbot"] then
        U()
        if j:GetAttribute("IsCarrying") == true or j:GetAttribute("IsStunned") == true then
          if V then
            V["Visible"] = false
          end
          return
        end
        local d = math["max"](tonumber(I["FovRadius"]) or 150, 260)
        local e, S = G(30, d)
        if S then
          local d = ((S["Position"] - Y["Position"]))["Magnitude"]
          local e = math["floor"](d * 0.28 + 0.5)
          local f = (d <= 24)
          Z(
            S["Position"] + Vector3["new"](0, 2.3, 0),
            f and ("▼ GRAB READY • " .. (e .. "m")) or ("▼ STALKER • " .. (e .. "m")),
            f and Color3["fromRGB"](255, 70, 90) or Color3["fromRGB"](255, 210, 75)
          )
          local y = (F <= A) or (j:GetAttribute("Grabbing") == true) or (j:GetAttribute("Dashing") == true)
          if y and f then
            local j = S["AssemblyLinearVelocity"] or Vector3["zero"]
            local F = S["Position"] + Vector3["new"](j["X"], 0, j["Z"]) * 0.07
            local d = u["CFrame"]["Position"]
            u["CFrame"] = u["CFrame"]:Lerp(CFrame["lookAt"](d, F), 0.72)
            local e = Vector3["new"](F["X"], Y["Position"]["Y"], F["Z"])
            if ((e - Y["Position"]))["Magnitude"] > 0.5 then
              Y["CFrame"] = Y["CFrame"]:Lerp(CFrame["lookAt"](Y["Position"], e), 0.65)
            end
          end
        else
          if V then
            V["Visible"] = false
          end
        end
        return
      end
      U()
    end
    _G["_fAstRunKillerSkillAim"] = PF
    _G["_fAstClearKillerSkillAim"] = function()
      U()
      if e then
        pcall(function()
          e:Destroy()
        end)
        e = nil
      end
      table["clear"](S)
      f = nil
      if y then
        pcall(function()
          y:Destroy()
        end)
        y = nil
        V = nil
      end
    end
  end
  do
    local j, u, Y, F, d = nil, nil, nil, nil, nil
    local e = 0
    local S = {}
    local f = true
    local y = setmetatable({}, { ["__mode"] = "k" })
    local function V()
      if j and (j["Parent"] and u) then
        return true
      end
      local e = x()
      if not e then
        return false
      end
      local S = e:FindFirstChild("fAst_KillerSkillAlertGui")
      if S then
        pcall(function()
          S:Destroy()
        end)
      end
      j = Instance["new"]("ScreenGui")
      j["Name"] = "fAst_KillerSkillAlertGui"
      j["ResetOnSpawn"] = false
      j["IgnoreGuiInset"] = true
      j["DisplayOrder"] = 95
      j["Parent"] = e
      u = Instance["new"]("Frame")
      u["Name"] = "AlertPill"
      u["AnchorPoint"] = Vector2["new"](0.5, 0)
      u["Size"] = UDim2["new"](0, 340, 0, 42)
      u["Position"] = UDim2["new"](0.5, 0, 0, 56)
      u["BackgroundColor3"] = Color3["fromRGB"](16, 15, 26)
      u["BackgroundTransparency"] = 0.1
      u["BorderSizePixel"] = 0
      u["Visible"] = false
      u["Parent"] = j
      local f = Instance["new"]("UICorner")
      f["CornerRadius"] = UDim["new"](0, 11)
      f["Parent"] = u
      d = Instance["new"]("UIStroke")
      d["Color"] = Color3["fromRGB"](255, 75, 95)
      d["Thickness"] = 1.4
      d["Parent"] = u
      F = Instance["new"]("Frame")
      F["Size"] = UDim2["new"](0, 4, 1, -12)
      F["Position"] = UDim2["new"](0, 7, 0, 6)
      F["BackgroundColor3"] = Color3["fromRGB"](255, 75, 95)
      F["BorderSizePixel"] = 0
      F["Parent"] = u
      local y = Instance["new"]("UICorner")
      y["CornerRadius"] = UDim["new"](1, 0)
      y["Parent"] = F
      Y = Instance["new"]("TextLabel")
      Y["Size"] = UDim2["new"](1, -24, 1, 0)
      Y["Position"] = UDim2["new"](0, 18, 0, 0)
      Y["BackgroundTransparency"] = 1
      Y["Font"] = Enum["Font"]["GothamBold"]
      Y["TextSize"] = 14
      Y["TextColor3"] = Color3["fromRGB"](245, 247, 255)
      Y["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
      Y["TextTruncate"] = Enum["TextTruncate"]["AtEnd"]
      Y["Text"] = ""
      Y["Parent"] = u
      return true
    end
    local function A(j, f, y, o)
      if not I["MaskAlert"] then
        return
      end
      if t(N) then
        return
      end
      local A = ((N and (N["Team"] and N["Team"]["Name"]) or "")):lower()
      if A == "spectator" or A == "lobby" or A == "" then
        return
      end
      local K = tick()
      if S[j] and (K - S[j]) < 1.6 then
        return
      end
      S[j] = K
      if not V() then
        return
      end
      local g = o or Color3["fromRGB"](255, 75, 95)
      local J = (I["Language"] == "EN")
      Y["Text"] = J and y or f
      F["BackgroundColor3"] = g
      d["Color"] = g
      u["Visible"] = true
      e = e + 1
      local U = e
      task["delay"](2.6, function()
        if U == e and u then
          u["Visible"] = false
        end
      end)
    end
    local K = {
      ["Jason"] = {
        ["LakeMist"] = {
          "⚡ SLASHER กดสกิล: หมอกหายตัว (Lake Mist)",
          "⚡ SLASHER Skill: Lake Mist",
          Color3["fromRGB"](115, 225, 255),
        },
        ["Pursuit"] = {
          "⚡ SLASHER กดสกิล: พุ่งไล่ล่า (Pursuit)",
          "⚡ SLASHER Skill: Pursuit",
          Color3["fromRGB"](255, 80, 95),
        },
      },
      ["Abysswalker"] = {
        ["corrupt"] = {
          "⚡ ABYSSWALKER กดสกิล: คลื่นดาบไกล!",
          "⚡ ABYSSWALKER Skill: Corrupt Wave!",
          Color3["fromRGB"](185, 90, 255),
        },
        ["visualize"] = {
          "⚡ ABYSSWALKER กดสกิล: ปล่อยคลื่นดาบ!",
          "⚡ ABYSSWALKER Skill: Dark Wave!",
          Color3["fromRGB"](185, 90, 255),
        },
      },
      ["Veil"] = {
        ["Spearthrow"] = {
          "⚡ VEIL กดสกิล: ปาหอก!",
          "⚡ VEIL Skill: Spear Throw!",
          Color3["fromRGB"](90, 210, 255),
        },
        ["visualize"] = {
          "⚡ VEIL กดสกิล: ปาหอก!",
          "⚡ VEIL Skill: Spear Throw!",
          Color3["fromRGB"](90, 210, 255),
        },
        ["EchoVoid_Trigger"] = {
          "⚡ VEIL กดสกิล: วาร์ป Echo Void!",
          "⚡ VEIL Skill: Echo Void!",
          Color3["fromRGB"](165, 110, 255),
        },
      },
      ["Butcher"] = {
        ["PlaceTrap"] = {
          "⚡ BUTCHER กดสกิล: วางกับดักหมี",
          "⚡ BUTCHER Skill: Bear Trap",
          Color3["fromRGB"](255, 130, 55),
        },
        ["ChainThrow"] = {
          "⚡ BUTCHER กดสกิล: ปาโซ่!",
          "⚡ BUTCHER Skill: Chain Throw!",
          Color3["fromRGB"](255, 85, 75),
        },
      },
      ["Stalker"] = {
        ["EvolveStage"] = {
          "⚡ STALKER กดสกิล: อัปเฟสพลัง!",
          "⚡ STALKER Skill: Stage Up!",
          Color3["fromRGB"](255, 65, 85),
        },
        ["grab"] = {
          "⚡ STALKER กดสกิล: พุ่งจับคอ!",
          "⚡ STALKER Skill: Grab Lunge!",
          Color3["fromRGB"](255, 55, 75),
        },
        ["StartGrabHitbox"] = {
          "⚡ STALKER กดสกิล: พุ่งจับคอ!",
          "⚡ STALKER Skill: Grab Lunge!",
          Color3["fromRGB"](255, 55, 75),
        },
      },
      ["Masked"] = {
        ["Activatepower"] = {
          "⚡ MASKED กดสกิล: เปิดโหมดพลัง/เลื่อย!",
          "⚡ MASKED Skill: Power Active!",
          Color3["fromRGB"](255, 110, 60),
        },
        ["alexattack"] = {
          "⚡ MASKED กดสกิล: พุ่งฟัน!",
          "⚡ MASKED Skill: Dash Slash!",
          Color3["fromRGB"](255, 70, 85),
        },
      },
      ["Killer"] = {
        ["ActivatePower"] = {
          "⚡ KILLER กดสกิล: เปิดโหมด Frenzy!",
          "⚡ KILLER Skill: Frenzy!",
          Color3["fromRGB"](255, 65, 95),
        },
      },
      ["Hidden"] = {
        ["M2"] = {
          "⚡ HIDDEN กดสกิล: พุ่งโจมตี (M2)!",
          "⚡ HIDDEN Skill: M2 Dash!",
          Color3["fromRGB"](160, 120, 255),
        },
        ["Leap"] = {
          "⚡ HIDDEN กดสกิล: กระโดดพุ่ง (Leap)!",
          "⚡ HIDDEN Skill: Leap!",
          Color3["fromRGB"](160, 120, 255),
        },
      },
      ["Cure"] = {
        ["ThrowFlask"] = {
          "⚡ CURE กดสกิล: ปาขวดยา!",
          "⚡ CURE Skill: Throw Flask!",
          Color3["fromRGB"](70, 255, 145),
        },
        ["VisualizeFlask"] = {
          "⚡ CURE กดสกิล: ปาขวดยา!",
          "⚡ CURE Skill: Throw Flask!",
          Color3["fromRGB"](70, 255, 145),
        },
        ["PrepareFlask"] = {
          "⚡ CURE กดสกิล: เตรียมปาขวดยา!",
          "⚡ CURE Skill: Preparing Flask!",
          Color3["fromRGB"](70, 255, 145),
        },
        ["inject"] = {
          "⚡ CURE กดสกิล: ปลุกซอมบี้!",
          "⚡ CURE Skill: Summon Zombie!",
          Color3["fromRGB"](70, 255, 145),
        },
      },
    }
    pcall(function()
      local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Killers")
      if not j then
        return
      end
      for u, Y in pairs(K) do
        local F = j:FindFirstChild(u)
        if F then
          for j, Y in pairs(Y) do
            local d = F:FindFirstChild(j)
            if d and d:IsA("RemoteEvent") then
              table["insert"](
                c,
                d["OnClientEvent"]:Connect(function()
                  A(u .. ("_" .. j), Y[1], Y[2], Y[3])
                end)
              )
            end
          end
        end
      end
    end)
    local g = setmetatable({}, { ["__mode"] = "k" })
    local function U(j)
      if not j or not j:IsA("Model") or g[j] then
        return
      end
      g[j] = true
      local u = {
        ["Beartraps"] = tonumber(j:GetAttribute("Beartraps")),
        ["ChainThrows"] = tonumber(j:GetAttribute("ChainThrows")),
        ["Stage"] = tonumber(j:GetAttribute("Stage")) or 0,
      }
      local Y = string["upper"](tostring(j:GetAttribute("MorphedKiller") or "KILLER"))
      table["insert"](
        c,
        j["AttributeChanged"]:Connect(function(F)
          if not I["MaskAlert"] or t(N) then
            return
          end
          local d = j:GetAttribute(F)
          local e = F:lower()
          Y = string["upper"](tostring(j:GetAttribute("MorphedKiller") or Y))
          if F == "ChainWindupAt" or (F == "ChainInUse" and d == true) then
            A(
              "Butcher_Chain",
              "⚡ BUTCHER กดสกิล: ปาโซ่!",
              "⚡ BUTCHER Skill: Chain Throw!",
              Color3["fromRGB"](255, 85, 75)
            )
          elseif F == "Beartraps" then
            local j = tonumber(d)
            if j and (u["Beartraps"] and j < u["Beartraps"]) then
              A(
                "Butcher_Trap",
                "⚡ BUTCHER กดสกิล: วางกับดักหมี!",
                "⚡ BUTCHER Skill: Bear Trap!",
                Color3["fromRGB"](255, 130, 55)
              )
            end
            u["Beartraps"] = j
          elseif F == "ChainThrows" then
            local j = tonumber(d)
            if j and (u["ChainThrows"] and j < u["ChainThrows"]) then
              A(
                "Butcher_Chain",
                "⚡ BUTCHER กดสกิล: ปาโซ่!",
                "⚡ BUTCHER Skill: Chain Throw!",
                Color3["fromRGB"](255, 85, 75)
              )
            end
            u["ChainThrows"] = j
          elseif F == "CorruptWindupAt" or F == "CorruptWaveAt" then
            A(
              "Abyss_Wave",
              "⚡ ABYSSWALKER กดสกิล: คลื่นดาบไกล!",
              "⚡ ABYSSWALKER Skill: Corrupt Wave!",
              Color3["fromRGB"](185, 90, 255)
            )
          elseif F == "Stage" then
            local j = tonumber(d) or 0
            if j > u["Stage"] and u["Stage"] > 0 then
              A(
                "Stalker_Stage",
                "⚡ STALKER กดสกิล: อัปเฟส Stage " .. (tostring(j) .. "!"),
                "⚡ STALKER Skill: Stage " .. (tostring(j) .. "!"),
                Color3["fromRGB"](255, 65, 85)
              )
            end
            u["Stage"] = j
          elseif F == "Stalking" and d == true then
            A(
              "Stalker_Stalk",
              "⚡ STALKER กดสกิล: จ้องสะสมพลัง!",
              "⚡ STALKER Skill: Stalking!",
              Color3["fromRGB"](255, 145, 75)
            )
          elseif F == "Grabbing" and d == true then
            A(
              "Stalker_Grab",
              "⚡ STALKER กดสกิล: พุ่งจับคอ!",
              "⚡ STALKER Skill: Grab Lunge!",
              Color3["fromRGB"](255, 55, 75)
            )
          elseif
            (e:find("mist") or e:find("cloak") or e:find("invis")) and (d == true or (type(d) == "number" and d > 1000))
          then
            A(
              Y .. "_Mist",
              "⚡ " .. (Y .. " กดสกิล: หายตัว/หมอก!"),
              "⚡ " .. (Y .. " Skill: Stealth/Mist!"),
              Color3["fromRGB"](115, 225, 255)
            )
          elseif
            (e:find("pursuit") or e:find("frenzy") or e:find("rage") or e:find("chainsaw") or e:find("poweractive"))
            and (d == true or (type(d) == "number" and d > 1000))
          then
            A(
              Y .. "_Power",
              "⚡ " .. (Y .. " กดสกิล: เปิดโหมดพลัง!"),
              "⚡ " .. (Y .. " Skill: Power Active!"),
              Color3["fromRGB"](255, 75, 95)
            )
          elseif (e:find("leap") or e:find("dashing")) and d == true then
            A(
              Y .. "_Dash",
              "⚡ " .. (Y .. " กดสกิล: พุ่งโจมตี!"),
              "⚡ " .. (Y .. " Skill: Dash/Leap!"),
              Color3["fromRGB"](165, 115, 255)
            )
          elseif (e:find("spear") or e:find("echovoid")) and (d == true or (type(d) == "number" and d > 1000)) then
            A(
              "Veil_Skill",
              "⚡ VEIL กดสกิล: ปาหอก/วาร์ป!",
              "⚡ VEIL Skill: Spear/Void!",
              Color3["fromRGB"](90, 210, 255)
            )
          elseif (e:find("flask")) and (d == true or (type(d) == "number" and d > 1000)) then
            A(
              "Cure_Flask",
              "⚡ CURE กดสกิล: ปาขวดยา!",
              "⚡ CURE Skill: Throw Flask!",
              Color3["fromRGB"](70, 255, 145)
            )
          elseif
            (
              e:find("windupat")
              or e:find("waveat")
              or e:find("castat")
              or e:find("throwat")
              or e:find("skillat")
              or e:find("abilityat")
            ) and (type(d) == "number" and d > 1000)
          then
            A(
              Y .. ("_" .. F),
              "⚡ " .. (Y .. " กดสกิลพิเศษ!"),
              "⚡ " .. (Y .. " Used Skill!"),
              Color3["fromRGB"](255, 95, 120)
            )
          end
        end)
      )
    end
    table["insert"](
      c,
      workspace["ChildAdded"]:Connect(function(j)
        if not I["MaskAlert"] or t(N) then
          return
        end
        local u = j["Name"]
        if u == "FlaskZone" then
          A(
            "Cure_Flask",
            "⚡ CURE กดสกิล: ปาขวดยา!",
            "⚡ CURE Skill: Flask Zone!",
            Color3["fromRGB"](70, 255, 145)
          )
        elseif u == "Wave" then
          A(
            "Abyss_Wave",
            "⚡ ABYSSWALKER กดสกิล: ปล่อยคลื่นดาบ!",
            "⚡ ABYSSWALKER Skill: Dark Wave!",
            Color3["fromRGB"](185, 90, 255)
          )
        end
      end)
    )
    table["insert"](
      c,
      (R:GetInstanceAddedSignal("049-2")):Connect(function()
        A(
          "Cure_Zombie",
          "⚡ CURE กดสกิล: ปลุกซอมบี้!",
          "⚡ CURE Skill: Summon Zombie!",
          Color3["fromRGB"](70, 255, 145)
        )
      end)
    )
    table["insert"](
      c,
      (R:GetInstanceAddedSignal("BearTrap")):Connect(function()
        A(
          "Butcher_Trap",
          "⚡ BUTCHER กดสกิล: วางกับดักหมี!",
          "⚡ BUTCHER Skill: Bear Trap!",
          Color3["fromRGB"](255, 130, 55)
        )
      end)
    )
    task["spawn"](function()
      while f and _G["_fAstScriptRunId"] == G do
        task["wait"](0.8)
        if not f or _G["_fAstScriptRunId"] ~= G then
          break
        end
        if I["MaskAlert"] and not t(N) then
          for j, u in ipairs(o:GetPlayers()) do
            if u ~= N and (u["Character"] and (t(u) or u["Character"]:GetAttribute("MorphedKiller") ~= nil)) then
              U(u["Character"])
            end
          end
        end
      end
    end)
    _G["_fAstClearSkillAlert"] = function()
      f = false
      if j then
        pcall(function()
          j:Destroy()
        end)
        j = nil
        u = nil
      end
    end
  end
  do
    local j = nil
    local function u()
      if j then
        return
      end
      j = {
        ["ClockTime"] = Z["ClockTime"],
        ["Brightness"] = Z["Brightness"],
        ["ExposureCompensation"] = Z["ExposureCompensation"],
        ["EnvironmentDiffuseScale"] = Z["EnvironmentDiffuseScale"],
        ["EnvironmentSpecularScale"] = Z["EnvironmentSpecularScale"],
        ["GlobalShadows"] = Z["GlobalShadows"],
        ["Ambient"] = Z["Ambient"],
        ["OutdoorAmbient"] = Z["OutdoorAmbient"],
      }
    end
    local function Y(Y)
      pcall(function()
        u()
        local F = (not Y) and (I["WorldCustomLight"] == true)
        local d = (not Y) and (I["WorldCustomFog"] == true)
        local e = (not Y) and (I["WorldCustomColorGrade"] == true)
        local S = (not Y) and (I["WorldCustomSky"] == true)
        local f = (not Y) and (I["WorldDisableBloom"] == true)
        local y = (not Y) and (I["WorldDisableSunRays"] == true)
        if F then
          local j = math["clamp"](tonumber(I["WorldClockTime"]) or 14, 0, 24)
          local u = math["clamp"](tonumber(I["WorldBrightness"]) or 200, 0, 400) / 100
          local Y = not (I["WorldNoShadows"] == true or I["FPSBoost"] == true or I["Fullbright"] == true)
          if math["abs"](Z["ClockTime"] - j) > 0.01 then
            Z["ClockTime"] = j
          end
          if math["abs"](Z["Brightness"] - u) > 0.01 then
            Z["Brightness"] = u
          end
          if Z["GlobalShadows"] ~= Y then
            Z["GlobalShadows"] = Y
          end
        elseif j and Y then
          Z["ClockTime"] = j["ClockTime"]
          Z["Brightness"] = j["Brightness"]
          Z["GlobalShadows"] = j["GlobalShadows"]
          Z["Ambient"] = j["Ambient"]
          Z["OutdoorAmbient"] = j["OutdoorAmbient"]
        end
        local V = Z:FindFirstChild("fAst_WorldAtmos")
        if d then
          local j = math["clamp"](tonumber(I["WorldFogDensity"]) or 30, 0, 100)
          local u = Color3["fromRGB"](I["WorldAtmosR"] or 120, I["WorldAtmosG"] or 145, I["WorldAtmosB"] or 255)
          local Y = Z:FindFirstChildOfClass("Atmosphere")
          if not Y then
            Y = Instance["new"]("Atmosphere")
            Y["Name"] = "fAst_WorldAtmos"
            Y["Parent"] = Z
          end
          for j, u in ipairs(Z:GetChildren()) do
            if u:IsA("Atmosphere") and (u ~= Y and u["Density"] ~= 0) then
              u["Density"] = 0
            end
          end
          local F = math["clamp"]((j / 100) * 0.85, 0, 0.85)
          local d = (j > 0) and math["clamp"](j / 45, 0.3, 2.2) or 0
          if math["abs"](Y["Density"] - F) > 0.002 then
            Y["Density"] = F
          end
          if Y["Color"] ~= u then
            Y["Color"] = u
          end
          if Y["Decay"] ~= u then
            Y["Decay"] = u
          end
          if math["abs"](Y["Haze"] - d) > 0.005 then
            Y["Haze"] = d
          end
          if Y["Glare"] ~= 0 then
            Y["Glare"] = 0
          end
          if Z["FogColor"] ~= u then
            Z["FogColor"] = u
          end
          if j <= 0 then
            if Z["FogStart"] ~= 100000 then
              Z["FogStart"] = 100000
            end
            if Z["FogEnd"] ~= 100000 then
              Z["FogEnd"] = 100000
            end
          else
            local u = math["clamp"](1200 - (j * 10.5), 110, 1200)
            if Z["FogStart"] ~= 0 then
              Z["FogStart"] = 0
            end
            if math["abs"](Z["FogEnd"] - u) > 0.5 then
              Z["FogEnd"] = u
            end
          end
        else
          if V then
            V:Destroy()
          end
          if Y and j then
            Z["FogColor"] = j["FogColor"] or Color3["fromRGB"](192, 192, 192)
            Z["FogStart"] = j["FogStart"] or 0
            Z["FogEnd"] = j["FogEnd"] or 100000
          end
        end
        local o = Z:FindFirstChild("fAst_WorldCC")
        local A = Z:FindFirstChild("fAst_LightingCC")
        if e then
          if A then
            A["Enabled"] = false
          end
          if not o then
            o = Instance["new"]("ColorCorrectionEffect")
            o["Name"] = "fAst_WorldCC"
            o["Parent"] = Z
          end
          o["Enabled"] = true
          o["Saturation"] = math["clamp"](tonumber(I["WorldSaturation"]) or 20, -100, 100) / 100
          o["TintColor"] = Color3["fromRGB"](I["WorldTintR"] or 255, I["WorldTintG"] or 255, I["WorldTintB"] or 255)
        elseif o then
          o:Destroy()
        end
        local K = Z:FindFirstChild("fAst_WorldSky")
        if S then
          if not K then
            K = Instance["new"]("Sky")
            K["Name"] = "fAst_WorldSky"
            K["Parent"] = Z
          end
          K["StarCount"] = math["clamp"](tonumber(I["WorldStarCount"]) or 3000, 0, 5000)
          K["CelestialBodiesShown"] = (I["WorldCelestial"] ~= false)
        elseif K then
          K:Destroy()
        end
        local g = workspace:FindFirstChildOfClass("Terrain")
        if g then
          local j = g:FindFirstChild("fAst_WorldClouds") or g:FindFirstChildOfClass("Clouds")
          if S and I["WorldCloudsEnabled"] then
            if not j then
              j = Instance["new"]("Clouds")
              j["Name"] = "fAst_WorldClouds"
              j["Parent"] = g
            end
            j["Enabled"] = true
            j["Cover"] = math["clamp"](tonumber(I["WorldCloudCover"]) or 60, 0, 100) / 100
            j["Density"] = math["clamp"](tonumber(I["WorldCloudDensity"]) or 70, 0, 100) / 100
          elseif g:FindFirstChild("fAst_WorldClouds") then
            g["fAst_WorldClouds"]:Destroy()
          end
        end
      end)
    end
    local F = true
    _G["_fAstClearWorldCustom"] = function()
      F = false
    end
    task["spawn"](function()
      while F and _G["_fAstScriptRunId"] == G do
        task["wait"](4)
        if not F or _G["_fAstScriptRunId"] ~= G then
          break
        end
        if I["WorldCustomLight"] or I["WorldCustomFog"] or I["WorldCustomColorGrade"] or I["WorldCustomSky"] then
          Y(false)
        end
      end
    end)
    local d = nil
    local e = nil
    local S = false
    local f = {}
    local y = 0
    local V = false
    local function A()
      if e and e ~= "" then
        return e
      end
      if not S and I["CopyAvatarEnabled"] then
        local j = ((tostring(I["CopyAvatarUsername"] or "")):gsub("^%s+", "")):gsub("%s+$", "")
        if j ~= "" then
          return j
        end
      end
      return nil
    end
    local function K(j)
      if not j then
        return false
      end
      local u = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller")
      if u ~= nil and (u ~= "" and u ~= false) then
        return true
      end
      if t(N) and dc() then
        return true
      end
      return false
    end
    local function g(j)
      if not j or not j["Parent"] then
        return true
      end
      local u = tick()
      if (_G["_fAstParryActiveUntil"] or 0) > u or j:GetAttribute("Parrying") == true then
        return true
      end
      local Y = j:FindFirstChild("HumanoidRootPart")
      if Y and not t(N) then
        for j, u in ipairs(o:GetPlayers()) do
          if u ~= N and (t(u) and u["Character"]) then
            local j = u["Character"]:FindFirstChild("HumanoidRootPart") or u["Character"]["PrimaryPart"]
            if j and ((Y["Position"] - j["Position"]))["Magnitude"] < 36 then
              return true
            end
          end
        end
      end
      return false
    end
    local function U(j, u)
      if not j or not j["Parent"] or not u then
        return false
      end
      if j:GetAttribute("_fAstCopiedTarget") ~= u then
        return false
      end
      local Y = 0
      for j, u in ipairs(j:GetChildren()) do
        if u:GetAttribute("_fAstCopiedAvatar") == true then
          Y = Y + 1
        end
      end
      local F = f[u]
      if F and (F["expectedItemCount"] and (F["expectedItemCount"] > 0 and Y == 0)) then
        return false
      end
      return true
    end
    local function n(j)
      if not j or not j["Parent"] then
        return
      end
      if d and d["char"] == j then
        return
      end
      local u = {
        ["char"] = j,
        ["shirt"] = nil,
        ["pants"] = nil,
        ["tshirt"] = nil,
        ["bc"] = nil,
        ["accs"] = {},
        ["meshes"] = {},
        ["decals"] = {},
      }
      local Y = j:FindFirstChildOfClass("Shirt")
      if Y then
        u["shirt"] = Y["ShirtTemplate"]
      end
      local F = j:FindFirstChildOfClass("Pants")
      if F then
        u["pants"] = F["PantsTemplate"]
      end
      local e = j:FindFirstChildOfClass("ShirtGraphic")
      if e then
        u["tshirt"] = e["Graphic"]
      end
      local S = j:FindFirstChildOfClass("BodyColors")
      if S then
        u["bc"] = {
          ["HeadColor3"] = S["HeadColor3"],
          ["TorsoColor3"] = S["TorsoColor3"],
          ["LeftArmColor3"] = S["LeftArmColor3"],
          ["RightArmColor3"] = S["RightArmColor3"],
          ["LeftLegColor3"] = S["LeftLegColor3"],
          ["RightLegColor3"] = S["RightLegColor3"],
        }
      end
      for j, Y in ipairs(j:GetChildren()) do
        if Y:IsA("Accessory") then
          local j, F = pcall(function()
            return Y:Clone()
          end)
          if j and F then
            table["insert"](u["accs"], F)
          end
        elseif Y:IsA("CharacterMesh") then
          table["insert"](u["meshes"], {
            ["Name"] = Y["Name"],
            ["BodyPart"] = Y["BodyPart"],
            ["MeshId"] = Y["MeshId"],
            ["BaseTextureId"] = Y["BaseTextureId"],
            ["OverlayTextureId"] = Y["OverlayTextureId"],
          })
        end
      end
      local f = j:FindFirstChild("Head")
      if f then
        for j, Y in ipairs(f:GetChildren()) do
          if Y:IsA("Decal") then
            table["insert"](u["decals"], { ["Name"] = Y["Name"], ["Texture"] = Y["Texture"], ["Face"] = Y["Face"] })
          end
        end
      end
      d = u
    end
    local R = {
      ["HatAttachment"] = "Head",
      ["HairAttachment"] = "Head",
      ["FaceCenterAttachment"] = "Head",
      ["FaceFrontAttachment"] = "Head",
      ["NeckAttachment"] = "Torso",
      ["BodyFrontAttachment"] = "Torso",
      ["BodyBackAttachment"] = "Torso",
      ["WaistCenterAttachment"] = "Torso",
      ["WaistFrontAttachment"] = "Torso",
      ["WaistBackAttachment"] = "Torso",
      ["LeftCollarAttachment"] = "Torso",
      ["RightCollarAttachment"] = "Torso",
      ["LeftShoulderAttachment"] = "Left Arm",
      ["RightShoulderAttachment"] = "Right Arm",
      ["LeftGripAttachment"] = "Left Arm",
      ["RightGripAttachment"] = "Right Arm",
    }
    local function D(j)
      local u = {}
      for j, Y in ipairs(j:GetChildren()) do
        if Y:IsA("BasePart") then
          for j, Y in ipairs(Y:GetChildren()) do
            if Y:IsA("Attachment") and not u[Y["Name"]] then
              u[Y["Name"]] = Y
            end
          end
        end
      end
      return u
    end
    local function x(j, u, Y)
      local F = u:FindFirstChild("Handle")
      if not F or not F:IsA("BasePart") then
        return false
      end
      local d = j:FindFirstChildOfClass("Humanoid")
      local e = (d and d["RigType"] == Enum["HumanoidRigType"]["R6"]) or (j:FindFirstChild("Torso") ~= nil)
      if e and u:FindFirstChildWhichIsA("WrapLayer", true) ~= nil then
        pcall(function()
          u:Destroy()
        end)
        return false
      end
      for u, Y in ipairs(u:QueryDescendants("BasePart, WrapLayer, WrapTarget, Bone")) do
        if e and (Y:IsA("WrapLayer") or Y:IsA("WrapTarget") or Y:IsA("Bone")) then
          pcall(function()
            Y:Destroy()
          end)
        elseif Y:IsA("BasePart") then
          Y["Anchored"] = false
          Y["CanCollide"] = false
          Y["CanQuery"] = false
          Y["CanTouch"] = false
          Y["Massless"] = true
          local u = (j:GetAttribute("MorphedKiller") ~= nil) or (j:GetAttribute("RankedMorphedKiller") ~= nil)
          Y["LocalTransparencyModifier"] = u and 1 or 0
          if Y["Transparency"] >= 0.99 then
            Y["Transparency"] = 0
          end
        elseif Y:IsA("Weld") or Y:IsA("WeldConstraint") or Y:IsA("Motor6D") then
          if Y["Name"] == "AccessoryWeld" then
            Y:Destroy()
          end
        end
      end
      local S = F:FindFirstChildOfClass("Attachment")
      local f = j:FindFirstChild("Head")
      local y = nil
      if S then
        local u = (Y and Y[S["Name"]]) or j:FindFirstChild(S["Name"], true)
        if u and (u:IsA("Attachment") and (u["Parent"] and u["Parent"]:IsA("BasePart"))) then
          y = u
          f = u["Parent"]
        else
          local u = R[S["Name"]]
          local Y = u and j:FindFirstChild(u)
          if Y and Y:IsA("BasePart") then
            f = Y
          end
        end
      end
      if not f then
        return false
      end
      u["Parent"] = j
      local V = Instance["new"]("Weld")
      V["Name"] = "AccessoryWeld"
      V["Part0"] = f
      V["Part1"] = F
      if y and S then
        V["C0"] = y["CFrame"]
        V["C1"] = S["CFrame"]
      elseif S then
        V["C0"] = CFrame["new"]()
        V["C1"] = S["CFrame"]
      else
        V["C0"] = CFrame["new"](0, 0.5, 0)
        V["C1"] = u["AttachmentPoint"] or CFrame["new"]()
      end
      V["Parent"] = F
      return true
    end
    local function s(j, u, Y)
      j = ((tostring(j or "")):gsub("^%s+", "")):gsub("%s+$", "")
      if j == "" then
        return false, "กรุณาพิมพ์ชื่อผู้เล่น"
      end
      if V then
        return false, "กำลังโหลดชุด..."
      end
      local F = N and N["Character"]
      local d = F and F:FindFirstChildOfClass("Humanoid")
      if not F or not d then
        return false, "ไม่พบตัวละคร"
      end
      if u and K(F) then
        return false, "อยู่ในร่าง Killer"
      end
      if u and g(F) then
        return false,
          "กำลังหนี/แพรี่อยู่ ข้ามการโหลดชุดชั่วคราว"
      end
      local y = j:lower()
      if u and U(F, y) then
        return true, "ชุดเดิมยังอยู่"
      end
      V = true
      local A = nil
      local J = false
      local Z = f[y]
      if not Y and (Z and Z["model"]) then
        A = Z["model"]
      end
      if not A then
        local u = nil
        for j, Y in ipairs(o:GetPlayers()) do
          if Y["Name"]:lower() == y or Y["DisplayName"]:lower() == y then
            u = Y
            break
          end
        end
        local Y = u and u["UserId"] or nil
        if not Y then
          local B, P = pcall(function()
            return o:GetUserIdFromNameAsync(j)
          end)
          if B and P then
            Y = P
          end
        end
        if Y then
          local j, B = pcall(function()
            return o:CreateHumanoidModelFromUserId(Y)
          end)
          if j and B then
            A = B
            J = true
          end
        end
        if not A and (u and (u["Character"] and u["Character"]:GetAttribute("MorphedKiller") == nil)) then
          A = u["Character"]
        end
      end
      if not A then
        V = false
        return false, "ไม่พบชื่อหรือโหลดชุดไม่สำเร็จ: " .. j
      end
      if not Y and (not Z or not Z["model"]) then
        local j = 0
        for u, Y in ipairs(A:GetChildren()) do
          if
            Y:IsA("Shirt")
            or Y:IsA("Pants")
            or Y:IsA("ShirtGraphic")
            or Y:IsA("Accessory")
            or Y:IsA("CharacterMesh")
          then
            j = j + 1
          end
        end
        if J then
          f[y] = { ["model"] = A, ["expectedItemCount"] = j }
          J = false
        else
          local u, Y = pcall(function()
            local j = A["Archivable"]
            A["Archivable"] = true
            local u = A:Clone()
            A["Archivable"] = j
            return u
          end)
          if u and Y then
            f[y] = { ["model"] = Y, ["expectedItemCount"] = j }
          end
        end
      end
      if not F["Parent"] then
        if J then
          pcall(function()
            A:Destroy()
          end)
        end
        V = false
        return false, "ตัวละครหายระหว่างโหลด"
      end
      if not Y then
        n(F)
      end
      for j, u in ipairs(F:GetChildren()) do
        local Y = u:IsA("Accessory") and (u:GetAttribute("Slot") ~= nil or u:FindFirstChildOfClass("Tool") ~= nil)
        if
          not Y
          and (
            u:IsA("Shirt")
            or u:IsA("Pants")
            or u:IsA("ShirtGraphic")
            or u:IsA("Accessory")
            or u:IsA("CharacterMesh")
          )
        then
          pcall(function()
            u:Destroy()
          end)
        end
      end
      local R = D(F)
      local G = 0
      for j, u in ipairs(A:GetChildren()) do
        if not F["Parent"] then
          break
        end
        if u:IsA("Shirt") or u:IsA("Pants") or u:IsA("ShirtGraphic") or u:IsA("CharacterMesh") then
          local j = u:Clone()
          if not Y then
            j:SetAttribute("_fAstCopiedAvatar", true)
          end
          j["Parent"] = F
        elseif u:IsA("BodyColors") then
          local j = F:FindFirstChildOfClass("BodyColors") or Instance["new"]("BodyColors")
          j["Name"] = "Body Colors"
          j["HeadColor3"] = u["HeadColor3"]
          j["TorsoColor3"] = u["TorsoColor3"]
          j["LeftArmColor3"] = u["LeftArmColor3"]
          j["RightArmColor3"] = u["RightArmColor3"]
          j["LeftLegColor3"] = u["LeftLegColor3"]
          j["RightLegColor3"] = u["RightLegColor3"]
          j["Parent"] = F
          local Y = {
            ["Head"] = u["HeadColor3"],
            ["Torso"] = u["TorsoColor3"],
            ["UpperTorso"] = u["TorsoColor3"],
            ["LowerTorso"] = u["TorsoColor3"],
            ["Left Arm"] = u["LeftArmColor3"],
            ["Right Arm"] = u["RightArmColor3"],
            ["Left Leg"] = u["LeftLegColor3"],
            ["Right Leg"] = u["RightLegColor3"],
          }
          for j, u in pairs(Y) do
            local Y = F:FindFirstChild(j)
            if Y and Y:IsA("BasePart") then
              Y["Color"] = u
            end
          end
        elseif u:IsA("Accessory") then
          local j = u:Clone()
          if not Y then
            j:SetAttribute("_fAstCopiedAvatar", true)
          end
          pcall(x, F, j, R)
          G = G + 1
          if G % 2 == 0 then
            task["wait"]()
          end
        end
      end
      local c = A:FindFirstChild("Head")
      local s = F:FindFirstChild("Head")
      if c and s then
        s["Color"] = c["Color"]
        local j = c:FindFirstChildOfClass("SpecialMesh")
        if j then
          local u = s:FindFirstChildOfClass("SpecialMesh")
          if not u then
            u = j:Clone()
            u["Parent"] = s
          else
            pcall(function()
              u["MeshType"] = j["MeshType"]
              u["MeshId"] = j["MeshId"]
              u["TextureId"] = j["TextureId"]
              u["Scale"] = j["Scale"]
              u["Offset"] = j["Offset"]
            end)
          end
        end
        local u = c:FindFirstChild("face") or c:FindFirstChildOfClass("Decal")
        if u then
          for j, u in ipairs(s:GetChildren()) do
            if u:IsA("Decal") then
              pcall(function()
                u:Destroy()
              end)
            end
          end
          local j = u:Clone()
          if not Y then
            j:SetAttribute("_fAstCopiedAvatar", true)
          end
          j["Parent"] = s
        end
      end
      if not Y then
        F:SetAttribute("_fAstCopiedTarget", y)
        e = j
        S = false
      else
        F:SetAttribute("_fAstCopiedTarget", nil)
      end
      if J then
        pcall(function()
          A:Destroy()
        end)
      end
      V = false
      if _G["_fAstApplyBodyCosmetics"] then
        task["defer"](function()
          pcall(_G["_fAstApplyBodyCosmetics"], false)
        end)
      end
      return true, "ก็อปชุด " .. (j .. " สำเร็จ!")
    end
    local function L()
      e = nil
      S = true
      y = y + 1
      local j = N and N["Character"]
      if not j then
        return
      end
      j:SetAttribute("_fAstCopiedTarget", nil)
      local u = (d and d["char"] == j) and d or nil
      if u then
        for j, u in ipairs(j:GetChildren()) do
          if
            u:IsA("Shirt")
            or u:IsA("Pants")
            or u:IsA("ShirtGraphic")
            or u:IsA("Accessory")
            or u:IsA("CharacterMesh")
          then
            pcall(function()
              u:Destroy()
            end)
          end
        end
        if u["shirt"] then
          local Y = Instance["new"]("Shirt")
          Y["Name"] = "Shirt"
          Y["ShirtTemplate"] = u["shirt"]
          Y["Parent"] = j
        end
        if u["pants"] then
          local Y = Instance["new"]("Pants")
          Y["Name"] = "Pants"
          Y["PantsTemplate"] = u["pants"]
          Y["Parent"] = j
        end
        if u["tshirt"] then
          local Y = Instance["new"]("ShirtGraphic")
          Y["Graphic"] = u["tshirt"]
          Y["Parent"] = j
        end
        if u["bc"] then
          local Y = j:FindFirstChildOfClass("BodyColors") or Instance["new"]("BodyColors")
          Y["Name"] = "Body Colors"
          for j, B in pairs(u["bc"]) do
            Y[j] = B
          end
          Y["Parent"] = j
        end
        for u, Y in ipairs(u["meshes"]) do
          local F = Instance["new"]("CharacterMesh")
          F["Name"] = Y["Name"]
          F["BodyPart"] = Y["BodyPart"]
          F["MeshId"] = Y["MeshId"]
          F["BaseTextureId"] = Y["BaseTextureId"]
          F["OverlayTextureId"] = Y["OverlayTextureId"]
          F["Parent"] = j
        end
        for u, Y in ipairs(u["accs"]) do
          local F, d = pcall(function()
            return Y:Clone()
          end)
          if F and d then
            d["Parent"] = j
          end
        end
        local Y = j:FindFirstChild("Head")
        if Y then
          for j, u in ipairs(Y:GetChildren()) do
            if u:IsA("Decal") then
              pcall(function()
                u:Destroy()
              end)
            end
          end
          for j, u in ipairs(u["decals"]) do
            local F = Instance["new"]("Decal")
            F["Name"] = u["Name"]
            F["Texture"] = u["Texture"]
            F["Face"] = u["Face"]
            F["Parent"] = Y
          end
        end
        d = nil
      else
        pcall(function()
          s(N["Name"], false, true)
        end)
      end
      if _G["_fAstApplyBodyCosmetics"] then
        task["defer"](function()
          pcall(_G["_fAstApplyBodyCosmetics"], false)
        end)
      end
    end
    local function h(j)
      local u = A()
      if not u then
        return
      end
      y = y + 1
      local Y = y
      for j, u in ipairs(j) do
        task["delay"](u, function()
          if Y ~= y then
            return
          end
          local j = _G["_fAstMapSpawningUntil"] or 0
          if j > tick() then
            task["wait"](math["min"]((j - tick()) + 1.6, 6))
            if Y ~= y then
              return
            end
          end
          local u = A()
          if u then
            pcall(s, u, true, false)
          end
        end)
      end
    end
    table["insert"](
      c,
      N["CharacterAdded"]:Connect(function()
        d = nil
        h({ 2.6, 5 })
      end)
    )
    table["insert"](
      c,
      N["CharacterAppearanceLoaded"]:Connect(function()
        h({ 2.4 })
      end)
    )
    pcall(function()
      table["insert"](
        c,
        (J:GetAttributeChangedSignal("RoundInProgress")):Connect(function()
          if J:GetAttribute("RoundInProgress") == true then
            h({ 2.4, 4.8 })
          end
        end)
      )
    end)
    local W = nil
    local v = 0
    task["spawn"](function()
      while F and _G["_fAstScriptRunId"] == G do
        task["wait"](4)
        if not F or _G["_fAstScriptRunId"] ~= G then
          break
        end
        local j = A()
        if j then
          local u = N and N["Character"]
          if u and (u["Parent"] and (not K(u) and not g(u))) then
            local B = tick()
            if W ~= u or (B - v) >= 15 then
              if not U(u, j:lower()) then
                W = u
                v = B
                pcall(s, j, true, false)
              end
            end
          end
        end
      end
    end)
    _G["_fAstApplyWorldCustom"] = Y
    _G["_fAstStopWorldCustom"] = function()
      F = false
      Y(true)
    end
    _G["_fAstAvatarCopier"] = { ["copy"] = s, ["reset"] = L }
  end
  do
    local j = game:GetService("TeleportService")
    local u = nil
    local Y, F = nil, nil
    local d = false
    local e = {}
    local S = true
    local function f()
      pcall(function()
        local u = "https://games.roblox.com/v1/games/"
          .. (tostring(game["PlaceId"]) .. "/servers/Public?sortOrder=Asc&limit=50")
        local Y = game:HttpGet(u)
        local F = n:JSONDecode(Y)
        if type(F) == "table" and type(F["data"]) == "table" then
          for u, Y in ipairs(F["data"]) do
            if Y["id"] and (Y["id"] ~= game["JobId"] and (Y["playing"] or 0) < (Y["maxPlayers"] or 99)) then
              j:TeleportToPlaceInstance(game["PlaceId"], Y["id"], N)
              return
            end
          end
        end
      end)
      pcall(function()
        j:Teleport(game["PlaceId"], N)
      end)
    end
    local y = "fAst_VD_VisitedServers.json"
    local V = false
    local A = {}
    local g = 0
    local function U()
      local j = {}
      local u = os["time"]()
      pcall(function()
        if type(isfile) == "function" and (type(readfile) == "function" and isfile(y)) then
          local Y = readfile(y)
          if type(Y) == "string" and #Y > 2 then
            local F = n:JSONDecode(Y)
            if type(F) == "table" then
              for Y, F in pairs(F) do
                if type(F) == "number" and (u - F) < 900 then
                  j[tostring(Y)] = F
                end
              end
            end
          end
        end
      end)
      if type(_G["_fAstVisitedServers"]) == "table" then
        for Y, F in pairs(_G["_fAstVisitedServers"]) do
          if type(F) == "number" and (u - F) < 900 then
            j[tostring(Y)] = F
          end
        end
      end
      _G["_fAstVisitedServers"] = j
      return j
    end
    local function Z(j)
      if not j or j == "" then
        return
      end
      local u = U()
      u[tostring(j)] = os["time"]()
      local Y = {}
      for j, u in pairs(u) do
        table["insert"](Y, { ["id"] = j, ["ts"] = u })
      end
      if #Y > 30 then
        table["sort"](Y, function(j, u)
          return j["ts"] > u["ts"]
        end)
        local j = {}
        for u = 1, 25, 1 do
          j[Y[u]["id"]] = Y[u]["ts"]
        end
        u = j
      end
      _G["_fAstVisitedServers"] = u
      pcall(function()
        if type(writefile) == "function" then
          writefile(y, n:JSONEncode(u))
        end
      end)
    end
    local function D(j)
      local u = nil
      local Y, F = pcall(function()
        return game:HttpGet(j)
      end)
      if Y and (type(F) == "string" and #F > 2) then
        u = F
      else
        local Y = request or http_request or (type(syn) == "table" and syn["request"])
        if type(Y) == "function" then
          local F, d = pcall(Y, { ["Url"] = j, ["Method"] = "GET" })
          if F and (type(d) == "table" and type(d["Body"]) == "string") then
            u = d["Body"]
          end
        end
      end
      if not u then
        return nil
      end
      local d, e = pcall(function()
        return n:JSONDecode(u)
      end)
      return d and e or nil
    end
    local function s()
      local j = N:GetAttribute("InitDone") == true
      local u = N:GetAttribute("AllowKiller") == true
      local Y = tonumber(N:GetAttribute("KillerChance")) or 0
      local F = t(N) or N:GetAttribute("RankedRole") == "Killer"
      local d = o:GetPlayers()
      local e = #d
      local S = 0
      local f = 0
      local y = 0
      local V = 0
      local A = 0
      local K = 0
      local g = -1
      local J = nil
      local U = 0
      for j, u in ipairs(d) do
        local F = u:GetAttribute("InitDone") == true
        local d = u:GetAttribute("AllowKiller") == true
        if not F then
          y = y + 1
        elseif not d then
          f = f + 1
        else
          S = S + 1
          local j = tonumber(u:GetAttribute("KillerChance")) or 0
          K = K + j
          if j > g then
            g = j
            J = u
            U = 1
          elseif j == g then
            U = U + 1
          end
          if u ~= N then
            if j > Y then
              V = V + 1
            elseif j == Y then
              A = A + 1
            end
          end
        end
      end
      if j and u then
        A = A + 1
      end
      if g < 0 then
        g = 0
      end
      local n = (j and (u and K > 0)) and ((Y / K) * 100) or 0
      local Z = (K > 0 and g > 0) and ((g / K) * 100) or 0
      local R = j and (u and (V == 0))
      local G = R and (A <= 1)
      return {
        ["initDone"] = j,
        ["allowKiller"] = u,
        ["isAlreadyKiller"] = F,
        ["isTopChance"] = R,
        ["isStrictTop"] = G,
        ["myChance"] = Y,
        ["myPercent"] = n,
        ["topChance"] = g,
        ["topPercent"] = Z,
        ["topPlayer"] = J,
        ["topTiedCount"] = U,
        ["tiedCount"] = A,
        ["totalEligibleChance"] = K,
        ["myRank"] = (j and u) and (V + 1) or (S + 1),
        ["playerCount"] = e,
        ["eligibleCount"] = S,
        ["disabledCount"] = f,
        ["loadingCount"] = y,
      }
    end
    local function L(u)
      while #A > 0 do
        local Y = table["remove"](A, 1)
        if Y and (Y["id"] and Y["id"] ~= game["JobId"]) then
          Z(game["JobId"])
          Z(Y["id"])
          if u then
            pcall(
              u,
              string["format"](
                (h == "EN") and "Hopping (%d/%d players)..." or "กำลังย้าย (%d/%d คน)...",
                Y["playing"] or 0,
                Y["maxPlayers"] or 0
              )
            )
          end
          if type(_G["_fAstPrepareSafeTeleport"]) == "function" then
            pcall(_G["_fAstPrepareSafeTeleport"])
          end
          local F = pcall(function()
            j:TeleportToPlaceInstance(game["PlaceId"], Y["id"], N)
          end)
          if F then
            return true
          end
        end
      end
      return false
    end
    local function v(u)
      if V then
        return
      end
      V = true
      g = 0
      table["clear"](A)
      Z(game["JobId"])
      local Y = U()
      local F = math["clamp"](tonumber(I["KillerHopMaxPlayers"]) or 4, 2, 8)
      if u then
        pcall(
          u,
          (h == "EN") and "Scanning low-pop servers..."
            or "กำลังหาเซิร์ฟคนน้อย..."
        )
      end
      local d = {}
      local e = {}
      local S = ""
      for j = 1, 6, 1 do
        local u = "https://games.roblox.com/v1/games/"
          .. (
            tostring(game["PlaceId"])
            .. ("/servers/Public?sortOrder=Asc&limit=100" .. (S ~= "" and ("&cursor=" .. n:UrlEncode(S)) or ""))
          )
        local f = D(u)
        if type(f) ~= "table" or type(f["data"]) ~= "table" then
          break
        end
        for j, u in ipairs(f["data"]) do
          local S = u["id"]
          local f = tonumber(u["playing"]) or 0
          local y = tonumber(u["maxPlayers"]) or 99
          if S and (S ~= game["JobId"] and (f >= 1 and f < y)) then
            local j = Y[S] ~= nil
            local V = {
              ["id"] = S,
              ["playing"] = f,
              ["maxPlayers"] = y,
              ["ping"] = tonumber(u["ping"]) or 999,
              ["visited"] = j,
            }
            if f >= 2 and (f <= math["max"](F, 3) and not j) then
              table["insert"](d, V)
            elseif f <= math["max"](F + 1, 4) then
              table["insert"](e, V)
            end
          end
        end
        if #d >= 8 then
          break
        end
        S = (type(f["nextPageCursor"]) == "string") and f["nextPageCursor"] or ""
        if S == "" then
          break
        end
        task["wait"](0.2)
      end
      local function f(j, u)
        if j["visited"] ~= u["visited"] then
          return not j["visited"]
        end
        if j["playing"] ~= u["playing"] then
          return j["playing"] < u["playing"]
        end
        return j["ping"] < u["ping"]
      end
      table["sort"](d, f)
      table["sort"](e, f)
      for j, u in ipairs(d) do
        table["insert"](A, u)
      end
      for j, u in ipairs(e) do
        table["insert"](A, u)
      end
      if not L(u) then
        V = false
        if u then
          pcall(
            u,
            (h == "EN") and "No server found, retrying..."
              or "ไม่พบเซิร์ฟว่าง กำลังสุ่มย้าย..."
          )
        end
        pcall(function()
          j:Teleport(game["PlaceId"], N)
        end)
        return
      end
      task["delay"](8, function()
        V = false
      end)
    end
    pcall(function()
      table["insert"](
        c,
        j["TeleportInitFailed"]:Connect(function()
          if V and (g < 4 and #A > 0) then
            g = g + 1
            task["delay"](0.6, function()
              if not L() then
                V = false
              end
            end)
          else
            V = false
          end
        end)
      )
    end)
    _G["_fAstHopLowPopKiller"] = v
    _G["_fAstGetKillerQueueInfo"] = s
    task["spawn"](function()
      task["wait"](4.5)
      while S and _G["_fAstScriptRunId"] == G do
        task["wait"](3)
        if not S or _G["_fAstScriptRunId"] ~= G then
          break
        end
        if I["AutoKillerHop"] and not V then
          local j = (J:GetAttribute("RoundInProgress") == true) and not Fc()
          if not j then
            local j, u = pcall(s)
            if j and (u and u["initDone"]) then
              if not u["allowKiller"] then
                I["AutoKillerHop"] = false
                _G["ViolanceDistrictSavedConfig"]["AutoKillerHop"] = false
                if type(_G["_fAstNotifyToast"]) == "function" then
                  pcall(
                    _G["_fAstNotifyToast"],
                    (h == "EN") and "Enable 'Allow Killer' in game settings first!"
                      or "กรุณาเปิด Allow Killer ในตั้งค่าเกมก่อน!"
                  )
                end
              elseif u["isAlreadyKiller"] or (u["isTopChance"] and u["playerCount"] >= 3) then
                I["AutoKillerHop"] = false
                _G["ViolanceDistrictSavedConfig"]["AutoKillerHop"] = false
                if type(_G["_fAstNotifyToast"]) == "function" then
                  local j = math["floor"]((u["myPercent"] or 0) + 0.5)
                  local Y = (u["tiedCount"] and u["tiedCount"] > 1) and (" • Tie x" .. tostring(u["tiedCount"])) or ""
                  pcall(
                    _G["_fAstNotifyToast"],
                    string["format"](
                      (h == "EN") and "Killer queue secured! (Chance %d • %d%%%s • %d/%d eligible)"
                        or "ได้คิวฆาตกรแล้ว! (Chance %d • %d%%%s • พร้อมเป็น %d/%d คน)",
                      u["myChance"],
                      j,
                      Y,
                      u["eligibleCount"] or 0,
                      u["playerCount"]
                    )
                  )
                end
              else
                local j = math["clamp"](tonumber(I["KillerHopMaxPlayers"]) or 4, 2, 8)
                if (not u["isTopChance"]) or u["playerCount"] > j or u["playerCount"] < 3 then
                  if type(_G["_fAstNotifyToast"]) == "function" then
                    local j = math["floor"]((u["myPercent"] or 0) + 0.5)
                    pcall(
                      _G["_fAstNotifyToast"],
                      string["format"](
                        (h == "EN") and "Rank #%d/%d (Chance %d vs %d • %d%%) — Hopping..."
                          or "คิวที่ #%d/%d (Chance %d vs %d • %d%%) — กำลัง Hop...",
                        u["myRank"],
                        math["max"](u["eligibleCount"] or 1, 1),
                        u["myChance"],
                        u["topChance"],
                        j
                      )
                    )
                  end
                  task["spawn"](v)
                  task["wait"](6)
                end
              end
            end
          end
        end
      end
    end)
    local function E(j)
      if not j or j == N then
        return nil, nil
      end
      if game["CreatorType"] == Enum["CreatorType"]["Group"] and (game["CreatorId"] and game["CreatorId"] > 0) then
        local u, Y = pcall(function()
          return j:GetRankInGroup(game["CreatorId"])
        end)
        local F, d = pcall(function()
          return j:GetRoleInGroup(game["CreatorId"])
        end)
        if u and (type(Y) == "number" and Y > 1) then
          local j = (tostring(d or "")):lower()
          if j:find("owner") or j:find("dev") or j:find("founder") or j:find("scripter") or Y >= 250 then
            return "Developer", Color3["fromRGB"](255, 85, 115)
          elseif j:find("admin") or j:find("mod") or j:find("staff") or Y >= 200 then
            return "Moderator", Color3["fromRGB"](165, 120, 255)
          elseif
            j:find("content")
            or j:find("creator")
            or j:find("youtube")
            or j:find("tiktok")
            or j:find("cc")
            or j:find("partner")
          then
            return "Content Creator", Color3["fromRGB"](255, 185, 65)
          elseif j:find("test") or j:find("qa") or j:find("beta") or j:find("contrib") then
            return "Tester", Color3["fromRGB"](85, 175, 255)
          elseif Y >= 50 then
            return tostring(d or "Staff"), Color3["fromRGB"](165, 120, 255)
          end
        end
      elseif game["CreatorType"] == Enum["CreatorType"]["User"] and j["UserId"] == game["CreatorId"] then
        return "Developer", Color3["fromRGB"](255, 85, 115)
      end
      local u = j:GetAttributes()
      if type(u) == "table" then
        for j, u in pairs(u) do
          local Y = (tostring(j)):lower()
          local F = (tostring(u)):lower()
          if (Y == "admin" or Y == "isadmin" or Y == "developer" or Y == "isdev") and (u == true or F == "true") then
            return "Developer", Color3["fromRGB"](255, 85, 115)
          elseif (Y == "staff" or Y == "moderator" or Y == "ismod") and (u == true or F == "true") then
            return "Moderator", Color3["fromRGB"](165, 120, 255)
          elseif (Y == "contentcreator" or Y == "iscc" or Y == "creator") and (u == true or F == "true") then
            return "Content Creator", Color3["fromRGB"](255, 185, 65)
          elseif (Y == "tester" or Y == "istester") and (u == true or F == "true") then
            return "Tester", Color3["fromRGB"](85, 175, 255)
          elseif Y == "title" or Y == "role" or Y == "tag" then
            if F:find("dev") or F:find("admin") then
              return "Developer", Color3["fromRGB"](255, 85, 115)
            elseif F:find("mod") or F:find("staff") then
              return "Moderator", Color3["fromRGB"](165, 120, 255)
            elseif F:find("creator") or F:find("youtuber") or F:find("tiktok") then
              return "Content Creator", Color3["fromRGB"](255, 185, 65)
            elseif F:find("tester") then
              return "Tester", Color3["fromRGB"](85, 175, 255)
            end
          end
        end
      end
      return nil, nil
    end
    local function X(j)
      if not j or #j == 0 then
        return
      end
      local Y = x()
      if not Y then
        return
      end
      if u then
        pcall(function()
          u:Destroy()
        end)
        u = nil
      end
      u = Instance["new"]("ScreenGui")
      u["Name"] = "fAst_StaffGuardPopup"
      u["ResetOnSpawn"] = false
      u["IgnoreGuiInset"] = true
      u["DisplayOrder"] = 1010
      u["Parent"] = Y
      local F = math["min"](400, 155 + (#j * 66))
      local d = Instance["new"]("Frame")
      d["Size"] = UDim2["new"](0, 480, 0, F)
      d["Position"] = UDim2["new"](0.5, -240, 0.5, -math["floor"](F / 2))
      d["BackgroundColor3"] = Color3["fromRGB"](14, 13, 22)
      d["BorderSizePixel"] = 0
      d["Parent"] = u
      local e = Instance["new"]("UICorner")
      e["CornerRadius"] = UDim["new"](0, 14)
      e["Parent"] = d
      local S = Instance["new"]("UIStroke")
      S["Color"] = Color3["fromRGB"](82, 72, 135)
      S["Thickness"] = 1.5
      S["Parent"] = d
      local y = Instance["new"]("TextLabel")
      y["Size"] = UDim2["new"](1, -130, 0, 26)
      y["Position"] = UDim2["new"](0, 20, 0, 16)
      y["BackgroundTransparency"] = 1
      y["Font"] = Enum["Font"]["GothamBlack"]
      y["TextSize"] = 18
      y["TextColor3"] = Color3["fromRGB"](190, 175, 255)
      y["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
      y["Text"] = "🛡️ Staff / Creator in Server"
      y["Parent"] = d
      local V = Instance["new"]("TextLabel")
      V["Size"] = UDim2["new"](1, -40, 0, 18)
      V["Position"] = UDim2["new"](0, 20, 0, 44)
      V["BackgroundTransparency"] = 1
      V["Font"] = Enum["Font"]["Gotham"]
      V["TextSize"] = 12
      V["TextColor3"] = Color3["fromRGB"](155, 160, 188)
      V["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
      V["Text"] = (h == "EN") and "A game staff member, tester, or content creator is in this lobby."
        or "ตรวจพบผู้พัฒนา / แอดมิน / เทสเตอร์ หรือครีเอเตอร์อยู่ในเซิร์ฟเวอร์นี้"
      V["Parent"] = d
      local o = Instance["new"]("TextLabel")
      o["Size"] = UDim2["new"](0, 74, 0, 24)
      o["Position"] = UDim2["new"](1, -112, 0, 16)
      o["BackgroundColor3"] = Color3["fromRGB"](28, 25, 44)
      o["Font"] = Enum["Font"]["GothamBold"]
      o["TextSize"] = 11
      o["TextColor3"] = Color3["fromRGB"](195, 190, 235)
      o["Text"] = "GUARD"
      o["Parent"] = d
      local A = Instance["new"]("UICorner")
      A["CornerRadius"] = UDim["new"](1, 0)
      A["Parent"] = o
      local K = Instance["new"]("UIStroke")
      K["Color"] = Color3["fromRGB"](80, 72, 128)
      K["Thickness"] = 1
      K["Parent"] = o
      local g = Instance["new"]("TextButton")
      g["Size"] = UDim2["new"](0, 26, 0, 26)
      g["Position"] = UDim2["new"](1, -34, 0, 15)
      g["BackgroundTransparency"] = 1
      g["Font"] = Enum["Font"]["GothamBold"]
      g["TextSize"] = 16
      g["TextColor3"] = Color3["fromRGB"](170, 175, 200)
      g["Text"] = "×"
      g["Parent"] = d
      g["Activated"]:Connect(function()
        if u then
          pcall(function()
            u:Destroy()
          end)
          u = nil
        end
      end)
      local J = Instance["new"]("ScrollingFrame")
      J["Size"] = UDim2["new"](1, -32, 1, -132)
      J["Position"] = UDim2["new"](0, 16, 0, 72)
      J["BackgroundTransparency"] = 1
      J["BorderSizePixel"] = 0
      J["ScrollBarThickness"] = 4
      J["AutomaticCanvasSize"] = Enum["AutomaticSize"]["Y"]
      J["CanvasSize"] = UDim2["new"](0, 0, 0, 0)
      J["Parent"] = d
      local U = Instance["new"]("UIListLayout")
      U["Padding"] = UDim["new"](0, 8)
      U["Parent"] = J
      for j, u in ipairs(j) do
        local Y = Instance["new"]("Frame")
        Y["Size"] = UDim2["new"](1, -4, 0, 56)
        Y["BackgroundColor3"] = Color3["fromRGB"](22, 20, 34)
        Y["BorderSizePixel"] = 0
        Y["Parent"] = J
        local F = Instance["new"]("UICorner")
        F["CornerRadius"] = UDim["new"](0, 10)
        F["Parent"] = Y
        local d = Instance["new"]("UIStroke")
        d["Color"] = Color3["fromRGB"](48, 44, 76)
        d["Thickness"] = 1
        d["Parent"] = Y
        local e = Instance["new"]("Frame")
        e["Size"] = UDim2["new"](0, 3, 1, -16)
        e["Position"] = UDim2["new"](0, 8, 0, 8)
        e["BackgroundColor3"] = u["color"]
        e["BorderSizePixel"] = 0
        e["Parent"] = Y
        local S = Instance["new"]("UICorner")
        S["CornerRadius"] = UDim["new"](1, 0)
        S["Parent"] = e
        local f = Instance["new"]("ImageLabel")
        f["Size"] = UDim2["new"](0, 38, 0, 38)
        f["Position"] = UDim2["new"](0, 18, 0.5, -19)
        f["BackgroundColor3"] = Color3["fromRGB"](32, 30, 48)
        f["Image"] = "rbxthumb://type=AvatarHeadShot&id=" .. (tostring(u["player"]["UserId"]) .. "&w=100&h=100")
        f["Parent"] = Y
        local y = Instance["new"]("UICorner")
        y["CornerRadius"] = UDim["new"](1, 0)
        y["Parent"] = f
        local V = Instance["new"]("TextLabel")
        V["Size"] = UDim2["new"](1, -210, 0, 20)
        V["Position"] = UDim2["new"](0, 66, 0, 9)
        V["BackgroundTransparency"] = 1
        V["Font"] = Enum["Font"]["GothamBold"]
        V["TextSize"] = 14
        V["TextColor3"] = Color3["fromRGB"](245, 245, 255)
        V["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
        V["TextTruncate"] = Enum["TextTruncate"]["AtEnd"]
        V["Text"] = u["player"]["DisplayName"]
        V["Parent"] = Y
        local o = Instance["new"]("TextLabel")
        o["Size"] = UDim2["new"](1, -210, 0, 16)
        o["Position"] = UDim2["new"](0, 66, 0, 30)
        o["BackgroundTransparency"] = 1
        o["Font"] = Enum["Font"]["Gotham"]
        o["TextSize"] = 11
        o["TextColor3"] = Color3["fromRGB"](145, 150, 178)
        o["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
        o["TextTruncate"] = Enum["TextTruncate"]["AtEnd"]
        o["Text"] = "@" .. u["player"]["Name"]
        o["Parent"] = Y
        local A = Instance["new"]("TextLabel")
        A["Size"] = UDim2["new"](0, 126, 0, 28)
        A["Position"] = UDim2["new"](1, -138, 0.5, -14)
        A["BackgroundColor3"] = Color3["fromRGB"](28, 25, 44)
        A["Font"] = Enum["Font"]["GothamBold"]
        A["TextSize"] = 11
        A["TextColor3"] = u["color"]
        A["Text"] = u["role"]
        A["Parent"] = Y
        local K = Instance["new"]("UICorner")
        K["CornerRadius"] = UDim["new"](1, 0)
        K["Parent"] = A
        local g = Instance["new"]("UIStroke")
        g["Color"] = u["color"]
        g["Thickness"] = 1
        g["Transparency"] = 0.35
        g["Parent"] = A
      end
      local n = Instance["new"]("TextButton")
      n["Size"] = UDim2["new"](0, 74, 0, 34)
      n["Position"] = UDim2["new"](1, -212, 1, -46)
      n["BackgroundColor3"] = Color3["fromRGB"](32, 34, 52)
      n["Font"] = Enum["Font"]["GothamBold"]
      n["TextSize"] = 13
      n["TextColor3"] = Color3["fromRGB"](235, 238, 255)
      n["Text"] = "OK"
      n["AutoButtonColor"] = false
      n["Parent"] = d
      local Z = Instance["new"]("UICorner")
      Z["CornerRadius"] = UDim["new"](0, 8)
      Z["Parent"] = n
      n["Activated"]:Connect(function()
        if u then
          pcall(function()
            u:Destroy()
          end)
          u = nil
        end
      end)
      local R = Instance["new"]("TextButton")
      R["Size"] = UDim2["new"](0, 120, 0, 34)
      R["Position"] = UDim2["new"](1, -130, 1, -46)
      R["BackgroundColor3"] = Color3["fromRGB"](115, 102, 255)
      R["Font"] = Enum["Font"]["GothamBold"]
      R["TextSize"] = 13
      R["TextColor3"] = Color3["fromRGB"](255, 255, 255)
      R["Text"] = (h == "EN") and "Hop Server" or "ย้ายเซิร์ฟเวอร์"
      R["AutoButtonColor"] = false
      R["Parent"] = d
      local N = Instance["new"]("UICorner")
      N["CornerRadius"] = UDim["new"](0, 8)
      N["Parent"] = R
      R["Activated"]:Connect(function()
        R["Text"] = "..."
        task["spawn"](f)
      end)
    end
    local function O(j)
      if not I["StaffDetectEnabled"] then
        return
      end
      local u = {}
      local Y = false
      for j, F in ipairs(o:GetPlayers()) do
        if F ~= N then
          local j, d = E(F)
          if j then
            table["insert"](u, { ["player"] = F, ["role"] = j, ["color"] = d })
            if not e[F["UserId"]] then
              e[F["UserId"]] = true
              Y = true
            end
          end
        end
      end
      if #u > 0 and (Y or j) then
        X(u)
        if I["StaffAutoHop"] then
          task["delay"](1.5, function()
            if I["StaffDetectEnabled"] and I["StaffAutoHop"] then
              f()
            end
          end)
        end
      end
    end
    table["insert"](
      c,
      o["PlayerAdded"]:Connect(function(j)
        if not I["StaffDetectEnabled"] then
          return
        end
        task["delay"](2, function()
          if j and j["Parent"] then
            pcall(O, false)
          end
        end)
      end)
    )
    task["delay"](3, function()
      pcall(O, false)
    end)
    local q = {}
    local function b()
      if Y and Y["Parent"] then
        return F
      end
      local j = x()
      if not j then
        return nil
      end
      local u = j:FindFirstChild("fAst_KillerInfoCardGui")
      if u then
        pcall(function()
          u:Destroy()
        end)
      end
      Y = Instance["new"]("ScreenGui")
      Y["Name"] = "fAst_KillerInfoCardGui"
      Y["ResetOnSpawn"] = false
      Y["IgnoreGuiInset"] = true
      Y["DisplayOrder"] = 994
      Y["AutoLocalize"] = false
      Y["Parent"] = j
      F = Instance["new"]("Frame")
      F["Name"] = "NextKillerCard"
      F["Size"] = UDim2["new"](0, 345, 0, 92)
      local e = a()
      local S = tonumber(I["KillerCardPosX"])
      local f = tonumber(I["KillerCardPosY"])
      if S and f then
        F["Position"] = UDim2["new"](0, S, 0, f)
      else
        F["Position"] = e and UDim2["new"](0, 10, 0, 48) or UDim2["new"](0, 18, 0, 62)
      end
      F["BackgroundColor3"] = Color3["fromRGB"](16, 17, 24)
      F["BackgroundTransparency"] = 0.08
      F["BorderSizePixel"] = 0
      F["Active"] = true
      F["Visible"] = false
      F["Parent"] = Y
      local y = Instance["new"]("UIScale")
      y["Name"] = "fAst_KillerCardScale"
      local V = workspace["CurrentCamera"]
      local o = V and V["ViewportSize"]
      local A = tonumber(I["KillerCardScale"])
      if A then
        y["Scale"] = math["clamp"](A, 0.5, 1.6)
      elseif e or (o and (o["Y"] < 560 or o["X"] < 900)) then
        y["Scale"] = 0.68
      else
        y["Scale"] = 1
      end
      y["Parent"] = F
      local g = Instance["new"]("UICorner")
      g["CornerRadius"] = UDim["new"](0, 12)
      g["Parent"] = F
      local J = Instance["new"]("UIStroke")
      J["Color"] = Color3["fromRGB"](62, 58, 78)
      J["Thickness"] = 1.2
      J["Parent"] = F
      local U = Instance["new"]("ImageLabel")
      U["Size"] = UDim2["new"](0, 66, 0, 66)
      U["Position"] = UDim2["new"](0, 12, 0.5, -33)
      U["BackgroundColor3"] = Color3["fromRGB"](48, 14, 18)
      U["Parent"] = F
      local n = Instance["new"]("UICorner")
      n["CornerRadius"] = UDim["new"](0, 10)
      n["Parent"] = U
      local Z = Instance["new"]("UIStroke")
      Z["Color"] = Color3["fromRGB"](195, 72, 48)
      Z["Thickness"] = 1.4
      Z["Parent"] = U
      local R = Instance["new"]("TextLabel")
      R["Size"] = UDim2["new"](0, 140, 0, 16)
      R["Position"] = UDim2["new"](0, 90, 0, 10)
      R["BackgroundTransparency"] = 1
      R["Font"] = Enum["Font"]["GothamBold"]
      R["TextSize"] = 11
      R["TextColor3"] = Color3["fromRGB"](240, 155, 85)
      R["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
      R["Text"] = "NEXT KILLER"
      R["Parent"] = F
      local N = Instance["new"]("TextLabel")
      N["AutoLocalize"] = false
      N["Size"] = UDim2["new"](1, -185, 0, 22)
      N["Position"] = UDim2["new"](0, 90, 0, 27)
      N["BackgroundTransparency"] = 1
      N["Font"] = Enum["Font"]["GothamBlack"]
      N["TextSize"] = 16
      N["TextColor3"] = Color3["fromRGB"](255, 255, 255)
      N["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
      N["TextTruncate"] = Enum["TextTruncate"]["AtEnd"]
      N["Text"] = "UNKNOWN"
      N["Parent"] = F
      local G = Instance["new"]("TextLabel")
      G["Size"] = UDim2["new"](1, -104, 0, 16)
      G["Position"] = UDim2["new"](0, 90, 0, 50)
      G["BackgroundTransparency"] = 1
      G["Font"] = Enum["Font"]["Gotham"]
      G["TextSize"] = 12
      G["TextColor3"] = Color3["fromRGB"](185, 190, 210)
      G["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
      G["TextTruncate"] = Enum["TextTruncate"]["AtEnd"]
      G["Text"] = ""
      G["Parent"] = F
      local D = Instance["new"]("TextLabel")
      D["Size"] = UDim2["new"](1, -104, 0, 15)
      D["Position"] = UDim2["new"](0, 90, 0, 68)
      D["BackgroundTransparency"] = 1
      D["Font"] = Enum["Font"]["Gotham"]
      D["TextSize"] = 11
      D["TextColor3"] = Color3["fromRGB"](132, 138, 162)
      D["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
      D["TextTruncate"] = Enum["TextTruncate"]["AtEnd"]
      D["Text"] = ""
      D["Parent"] = F
      local s = Instance["new"]("TextLabel")
      s["Size"] = UDim2["new"](0, 82, 0, 16)
      s["Position"] = UDim2["new"](1, -110, 0, 10)
      s["BackgroundTransparency"] = 1
      s["Font"] = Enum["Font"]["GothamBold"]
      s["TextSize"] = 11
      s["TextColor3"] = Color3["fromRGB"](165, 175, 200)
      s["TextXAlignment"] = Enum["TextXAlignment"]["Right"]
      s["Text"] = "PC"
      s["Parent"] = F
      local L = Instance["new"]("TextLabel")
      L["Size"] = UDim2["new"](0, 96, 0, 18)
      L["Position"] = UDim2["new"](1, -108, 0, 29)
      L["BackgroundTransparency"] = 1
      L["Font"] = Enum["Font"]["GothamBold"]
      L["TextSize"] = 12
      L["TextColor3"] = Color3["fromRGB"](230, 235, 250)
      L["TextXAlignment"] = Enum["TextXAlignment"]["Right"]
      L["Text"] = ""
      L["Parent"] = F
      local h = Instance["new"]("TextButton")
      h["Size"] = UDim2["new"](0, 22, 0, 22)
      h["Position"] = UDim2["new"](1, -26, 0, 6)
      h["BackgroundTransparency"] = 1
      h["Font"] = Enum["Font"]["GothamBold"]
      h["TextSize"] = 14
      h["TextColor3"] = Color3["fromRGB"](155, 160, 185)
      h["Text"] = "×"
      h["Parent"] = F
      h["Activated"]:Connect(function()
        d = true
        if F then
          F["Visible"] = false
        end
      end)
      local v = Instance["new"]("TextButton")
      v["Name"] = "ResizeGrip"
      v["Size"] = UDim2["new"](0, 28, 0, 28)
      v["Position"] = UDim2["new"](1, -28, 1, -28)
      v["BackgroundTransparency"] = 1
      v["Font"] = Enum["Font"]["GothamBold"]
      v["TextSize"] = 14
      v["TextColor3"] = Color3["fromRGB"](140, 150, 178)
      v["Text"] = "◢"
      v["AutoButtonColor"] = false
      v["ZIndex"] = 5
      v["Parent"] = F
      local function E(j, u)
        local Y = workspace["CurrentCamera"]
        local F = Y and Y["ViewportSize"] or Vector2["new"](1280, 720)
        local d = y["Scale"]
        local e = math["floor"](345 * d)
        local S = math["floor"](92 * d)
        return math["clamp"](math["floor"](j), 4, math["max"](4, (F["X"] - e) - 4)),
          math["clamp"](math["floor"](u), 4, math["max"](4, (F["Y"] - S) - 4))
      end
      local function X()
        I["KillerCardPosX"] = F["Position"]["X"]["Offset"]
        I["KillerCardPosY"] = F["Position"]["Y"]["Offset"]
        I["KillerCardScale"] = math["floor"](y["Scale"] * 100 + 0.5) / 100
        if type(_G["ViolanceDistrictSavedConfig"]) ~= "table" then
          _G["ViolanceDistrictSavedConfig"] = {}
        end
        _G["ViolanceDistrictSavedConfig"]["KillerCardPosX"] = I["KillerCardPosX"]
        _G["ViolanceDistrictSavedConfig"]["KillerCardPosY"] = I["KillerCardPosY"]
        _G["ViolanceDistrictSavedConfig"]["KillerCardScale"] = I["KillerCardScale"]
        pcall(W)
      end
      local O = false
      local b = nil
      local k = nil
      local m = nil
      local t = false
      local z = nil
      local l = nil
      local r = 1
      v["InputBegan"]:Connect(function(j)
        if
          j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
          or j["UserInputType"] == Enum["UserInputType"]["Touch"]
        then
          t = true
          z = j
          l = j["Position"]
          r = y["Scale"]
          v["TextColor3"] = Color3["fromRGB"](240, 155, 85)
        end
      end)
      F["InputBegan"]:Connect(function(j)
        if t then
          return
        end
        if
          j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
          or j["UserInputType"] == Enum["UserInputType"]["Touch"]
        then
          O = true
          b = j
          k = j["Position"]
          m = F["Position"]
        end
      end)
      F["InputChanged"]:Connect(function(j)
        if j["UserInputType"] == Enum["UserInputType"]["MouseWheel"] and F["Visible"] then
          local u = (j["Position"]["Z"] > 0) and 0.08 or -0.08
          y["Scale"] = math["clamp"](y["Scale"] + u, 0.5, 1.6)
          local Y, d = E(F["Position"]["X"]["Offset"], F["Position"]["Y"]["Offset"])
          F["Position"] = UDim2["new"](0, Y, 0, d)
          X()
        end
      end)
      table["insert"](
        c,
        K["InputChanged"]:Connect(function(j)
          if not F or not F["Parent"] then
            return
          end
          if t and (j == z or j["UserInputType"] == Enum["UserInputType"]["MouseMovement"]) then
            local u = j["Position"] - l
            local Y = (u["X"] / 345 + u["Y"] / 92) * 0.5
            y["Scale"] = math["clamp"](r + Y, 0.5, 1.6)
            local d, e = E(F["Position"]["X"]["Offset"], F["Position"]["Y"]["Offset"])
            F["Position"] = UDim2["new"](0, d, 0, e)
          elseif O and (j == b or j["UserInputType"] == Enum["UserInputType"]["MouseMovement"]) then
            local u = j["Position"] - k
            local Y, d = E(m["X"]["Offset"] + u["X"], m["Y"]["Offset"] + u["Y"])
            F["Position"] = UDim2["new"](0, Y, 0, d)
          end
        end)
      )
      table["insert"](
        c,
        K["InputEnded"]:Connect(function(j)
          if
            t
            and (
              j == z
              or j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
              or j["UserInputType"] == Enum["UserInputType"]["Touch"]
            )
          then
            t = false
            z = nil
            if v and v["Parent"] then
              v["TextColor3"] = Color3["fromRGB"](140, 150, 178)
            end
            X()
          elseif
            O
            and (
              j == b
              or j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
              or j["UserInputType"] == Enum["UserInputType"]["Touch"]
            )
          then
            O = false
            b = nil
            X()
          end
        end)
      )
      q = { ["av"] = U, ["tag"] = R, ["kName"] = N, ["pName"] = G, ["stat"] = D, ["plat"] = s, ["chance"] = L }
      return F
    end
    local k = false
    local function m()
      local j = ((N and (N["Team"] and N["Team"]["Name"]) or "")):lower()
      if j == "killer" or j == "survivors" or j == "survivor" then
        return true
      end
      local u = N and N["Character"]
      if u and (R:HasTag(u, "PlayingRound") or R:HasTag(u, "Killer")) then
        return true
      end
      return false
    end
    _G["_fAstResetKillerInfoCard"] = function()
      d = false
    end
    task["spawn"](function()
      while S and _G["_fAstScriptRunId"] == G do
        task["wait"](0.8)
        if not S or _G["_fAstScriptRunId"] ~= G then
          break
        end
        pcall(function()
          local j = m()
          if j ~= k then
            k = j
            if not j then
              d = false
            end
          end
          if j or not I["KillerInfoCard"] or d then
            if F then
              F["Visible"] = false
            end
          else
            local j, u = nil, false
            local Y, d, e = nil, 1, 0
            for Y, F in ipairs(o:GetPlayers()) do
              if t(F) or F:GetAttribute("RankedRole") == "Killer" then
                j = F
                u = t(F)
                break
              end
            end
            if not j then
              local u = -1
              local F = 0
              local S = 0
              for Y, d in ipairs(o:GetPlayers()) do
                local f = d:GetAttribute("InitDone") == true
                local y = d:GetAttribute("AllowKiller") == true
                if f and y then
                  e = e + 1
                  local Y = tonumber(d:GetAttribute("KillerChance")) or 0
                  F = F + Y
                  if Y > u then
                    u = Y
                    j = d
                    S = 1
                  elseif Y == u then
                    S = S + 1
                    if d == N then
                      j = d
                    end
                  end
                end
              end
              d = S
              if F > 0 and u > 0 then
                Y = math["floor"]((u / F) * 100 + 0.5)
              end
            end
            if j and j["Parent"] then
              local F = b()
              if F then
                F["Visible"] = true
                local e = j["Character"]
                local S = tostring(
                  (e and e:GetAttribute("MorphedKiller"))
                    or j:GetAttribute("RankedKiller")
                    or j:GetAttribute("SelectedKiller")
                    or "Killer"
                )
                local f = tostring(j:GetAttribute("platform") or "PC")
                local y = tonumber(j:GetAttribute("KillerChance"))
                local V = tonumber(j:GetAttribute("MMR")) or tonumber(j:GetAttribute("Rating"))
                local o = j:FindFirstChild("leaderstats")
                local A = tonumber(j:GetAttribute("Level"))
                  or (o and (o:FindFirstChild("Level") and o["Level"]["Value"]))
                local K = tonumber(j:GetAttribute("Screws"))
                  or (o and (o:FindFirstChild("Screws") and o["Screws"]["Value"]))
                q["av"]["Image"] = "rbxthumb://type=AvatarHeadShot&id=" .. (tostring(j["UserId"]) .. "&w=100&h=100")
                if u then
                  q["tag"]["Text"] = "ACTIVE KILLER"
                elseif j == N then
                  q["tag"]["Text"] = (d > 1) and ("NEXT KILLER (YOU • TIE x" .. (tostring(d) .. ")"))
                    or "NEXT KILLER (YOU)"
                else
                  q["tag"]["Text"] = (d > 1) and ("NEXT KILLER (TIE x" .. (tostring(d) .. ")")) or "NEXT KILLER"
                end
                q["kName"]["Text"] = "THE " .. string["upper"](S)
                q["pName"]["Text"] = j["DisplayName"] .. (" (@" .. (j["Name"] .. ")"))
                q["plat"]["Text"] = f
                if V then
                  q["chance"]["Text"] = tostring(V) .. " MMR"
                elseif y then
                  if (not u) and Y then
                    q["chance"]["Text"] = string["format"]("Chance %d (%d%%)", y, Y)
                  else
                    q["chance"]["Text"] = "Chance " .. tostring(y)
                  end
                else
                  q["chance"]["Text"] = ""
                end
                local g = {}
                if A then
                  table["insert"](g, "Lv. " .. tostring(A))
                end
                if K then
                  table["insert"](g, tostring(K) .. " Screws")
                end
                q["stat"]["Text"] = (#g > 0) and table["concat"](g, " • ") or ("ID: " .. tostring(j["UserId"]))
              end
            elseif F then
              F["Visible"] = false
            end
          end
        end)
      end
    end)
    _G["_fAstScanStaffNow"] = function()
      task["spawn"](O, true)
    end
    _G["_fAstClearServerGuard"] = function()
      S = false
      if u then
        pcall(function()
          u:Destroy()
        end)
        u = nil
      end
      if Y then
        pcall(function()
          Y:Destroy()
        end)
        Y = nil
        F = nil
      end
    end
  end
  do
    (function()
      local j = 36
      local u = 36
      local Y = 24
      local F = 6
      local d = 18
      local e = 3
      local S = 6
      local f = 30
      local y = 24
      local V = 16
      local o = 9
      local A = 5
      local K = 4
      local g = 16
      local J = 24
      local U = 4
      local n = 2
      local Z = 24
      local R = 16
      local G = 18
      local D = a() and 22 or 46
      local x = CFrame["new"](0, -9000, 0)
      local s = nil
      local L = nil
      local h = nil
      local W = nil
      local v = nil
      local E = nil
      local X = nil
      local O = nil
      local q = nil
      local b = nil
      local k = nil
      local m = nil
      local z = {}
      local l = {}
      local r = nil
      local w = nil
      local Q = 0
      local p = 0
      local H = os["clock"]()
      local T = true
      local C = true
      local i = true
      local jF = true
      local BF = true
      local PF = true
      local MF = true
      local uF = true
      local YF = true
      local FF = true
      local dF = true
      local eF = 0
      local SF = 0
      local fF = ""
      local yF = false
      local VF = 0
      local oF = {
        { ["active"] = false, ["startAt"] = 0, ["x"] = 0, ["y"] = 0, ["z"] = 0, ["wasShown"] = false },
        { ["active"] = false, ["startAt"] = 0, ["x"] = 0, ["y"] = 0, ["z"] = 0, ["wasShown"] = false },
      }
      local AF = RaycastParams["new"]()
      AF["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      AF["IgnoreWater"] = true
      local KF = { 0.74, 0.28, 0.52, 0.18, 0.66, 0.34 }
      local gF = { 0.56, 0.2, 0.4, 0, 0.48, 0.22 }
      local JF = {
        { 0.44, 0.38, -0.04 },
        { 0.76, 0.58, -0.15 },
        { 1.02, 0.9, -0.17 },
        { 1.12, 1.3, -0.07 },
        { 0.98, 1.72, 0.08 },
        { 0.76, 2.08, 0.2 },
      }
      local UF = { 0.18, 0.145, 0.115, 0.085, 0.052 }
      local function nF(j, u, Y, F, d)
        local e = Instance["new"]("Part")
        e["Name"] = j
        e["Shape"] = Y or Enum["PartType"]["Block"]
        e["Material"] = d or Enum["Material"]["Neon"]
        e["Anchored"] = true
        e["CanCollide"] = false
        e["CanQuery"] = false
        e["CanTouch"] = false
        e["CastShadow"] = false
        e["TopSurface"] = Enum["SurfaceType"]["Smooth"]
        e["BottomSurface"] = Enum["SurfaceType"]["Smooth"]
        e["Transparency"] = (F ~= nil) and F or 0.24
        e["Size"] = Vector3["new"](0.1, 0.1, 0.2)
        e["CFrame"] = x
        e["Parent"] = u
        return e
      end
      local function ZF()
        local j = workspace["CurrentCamera"]
        if not j then
          return false
        end
        if s and s["Parent"] == j then
          return true
        end
        if s then
          pcall(function()
            s:Destroy()
          end)
        end
        local u = j:FindFirstChild("fAst_AuraVisuals")
        if u then
          pcall(function()
            u:Destroy()
          end)
        end
        s = Instance["new"]("Folder")
        s["Name"] = "fAst_AuraVisuals"
        s["Parent"] = j
        L = nil
        h = nil
        W = nil
        v = nil
        E = nil
        X = nil
        O = nil
        q = nil
        b = nil
        k = nil
        m = nil
        T = true
        C = true
        i = true
        jF = true
        BF = true
        PF = true
        MF = true
        uF = true
        YF = true
        FF = true
        dF = true
        fF = ""
        return true
      end
      local function RF()
        if m then
          return m
        end
        local j = { ["parts"] = {}, ["seeds"] = {}, ["all"] = {} }
        for u = 1, D, 1 do
          local Y = nF("WeatherFX_" .. u, s, Enum["PartType"]["Block"], 0.12)
          j["parts"][u] = Y
          j["all"][#j["all"] + 1] = Y
          j["seeds"][u] = {
            ["ox"] = ((u * 19.371) % 56),
            ["oy"] = ((u * 7.823) % 24),
            ["oz"] = ((u * 31.197) % 56),
            ["ph"] = (u * 1.61803),
            ["sp"] = 0.78 + ((u * 0.271) % 0.52),
          }
        end
        m = j
        fF = ""
        return j
      end
      local function NF(j, B)
        if not j then
          return B
        end
        for P = 1, #j, 1 do
          B = B + 1
          z[B] = j[P]
          l[B] = x
        end
        return B
      end
      local GF = {}
      local function cF(j)
        local u = N and N["Character"]
        if not u then
          return
        end
        local Y = (t(N) and dc())
          or (u:GetAttribute("MorphedKiller") ~= nil and (u:GetAttribute("MorphedKiller") ~= "" and u:GetAttribute(
            "MorphedKiller"
          ) ~= false))
          or (
            u:GetAttribute("RankedMorphedKiller") ~= nil
            and (u:GetAttribute("RankedMorphedKiller") ~= "" and u:GetAttribute("RankedMorphedKiller") ~= false)
          )
        local F = (not j) and ((not Y) and (I["CosmeticKorblox"] == true))
        local d = (not j) and ((not Y) and (I["CosmeticHeadless"] == true))
        local e = u:FindFirstChild("Head")
        if e and e:IsA("BasePart") then
          if d then
            if GF["headTrans"] == nil then
              GF["headTrans"] = e["Transparency"]
            end
            e["Transparency"] = 1
            for j, u in ipairs(e:GetChildren()) do
              if u:IsA("Decal") then
                if GF[u] == nil then
                  GF[u] = u["Transparency"]
                end
                u["Transparency"] = 1
              end
            end
          elseif GF["headTrans"] ~= nil then
            e["Transparency"] = GF["headTrans"]
            GF["headTrans"] = nil
            for j, u in ipairs(e:GetChildren()) do
              if u:IsA("Decal") and GF[u] ~= nil then
                u["Transparency"] = GF[u]
                GF[u] = nil
              end
            end
          end
        end
        local S = u:FindFirstChild("RightUpperLeg")
        local f = u:FindFirstChild("RightLowerLeg")
        local y = u:FindFirstChild("RightFoot")
        local V = u:FindFirstChild("Right Leg")
        local o = S or V
        local A = u:FindFirstChild("fAst_KorbloxLeg")
        if F and (o and o:IsA("BasePart")) then
          local j = S and { S, f, y } or { V }
          for j, u in ipairs(j) do
            if u and u:IsA("BasePart") then
              if GF[u] == nil then
                GF[u] = u["Transparency"]
              end
              u["Transparency"] = 1
            end
          end
          if not A then
            local j = Instance["new"]("Part")
            j["Name"] = "fAst_KorbloxLeg"
            j["Size"] = Vector3["new"](0.8, 1.8, 0.8)
            j["Color"] = Color3["fromRGB"](36, 42, 62)
            j["Material"] = Enum["Material"]["SmoothPlastic"]
            j["CanCollide"] = false
            j["CanQuery"] = false
            j["CanTouch"] = false
            j["Massless"] = true
            j["CastShadow"] = true
            local Y = Instance["new"]("SpecialMesh")
            Y["MeshType"] = Enum["MeshType"]["FileMesh"]
            Y["MeshId"] = "rbxassetid://101851696"
            Y["TextureId"] = "rbxassetid://101851254"
            Y["Scale"] = S and Vector3["new"](0.92, 0.92, 0.92) or Vector3["new"](1, 1, 1)
            Y["Parent"] = j
            j["CFrame"] = o["CFrame"] * CFrame["new"](0, S and -0.18 or 0.15, 0)
            j["Parent"] = u
            local F = Instance["new"]("WeldConstraint")
            F["Part0"] = o
            F["Part1"] = j
            F["Parent"] = j
          end
        else
          if A then
            pcall(function()
              A:Destroy()
            end)
          end
          local j = S and { S, f, y } or { V }
          for j, u in ipairs(j) do
            if u and (u:IsA("BasePart") and GF[u] ~= nil) then
              u["Transparency"] = GF[u]
              GF[u] = nil
            end
          end
        end
      end
      _G["_fAstApplyBodyCosmetics"] = cF
      table["insert"](
        c,
        N["CharacterAdded"]:Connect(function(j)
          table["clear"](GF)
          if j then
            pcall(function()
              table["insert"](
                c,
                (j:GetAttributeChangedSignal("MorphedKiller")):Connect(function()
                  task["defer"](pcall, cF, false)
                end)
              )
              table["insert"](
                c,
                (j:GetAttributeChangedSignal("RankedMorphedKiller")):Connect(function()
                  task["defer"](pcall, cF, false)
                end)
              )
            end)
          end
          task["delay"](0.8, function()
            pcall(cF, false)
          end)
        end)
      )
      _G["_fAstClearAuraRings"] = function()
        if _G["_fAstSkinChanger"] and _G["_fAstSkinChanger"]["stop"] then
          pcall(_G["_fAstSkinChanger"]["stop"])
        end
        if _G["_fAstClearSkillAlert"] then
          pcall(_G["_fAstClearSkillAlert"])
        end
        if _G["_fAstClearFakePerks"] then
          pcall(_G["_fAstClearFakePerks"])
        end
        if _G["_fAstClearKillerSkillAim"] then
          pcall(_G["_fAstClearKillerSkillAim"])
        end
        if _G["_fAstStopWorldCustom"] then
          pcall(_G["_fAstStopWorldCustom"])
        end
        if _G["_fAstClearServerGuard"] then
          pcall(_G["_fAstClearServerGuard"])
        end
        pcall(cF, true)
        table["clear"](GF)
        if s then
          pcall(function()
            s:Destroy()
          end)
          s = nil
        end
        L = nil
        h = nil
        W = nil
        v = nil
        E = nil
        X = nil
        O = nil
        q = nil
        b = nil
        k = nil
        m = nil
        r = nil
        w = nil
        T = true
        C = true
        i = true
        jF = true
        BF = true
        PF = true
        MF = true
        uF = true
        YF = true
        FF = true
        dF = true
        fF = ""
        for j = 1, n, 1 do
          oF[j]["active"] = false
          oF[j]["wasShown"] = false
        end
      end
      local DF = 0
      _G["_fAstUpdateAuraRings"] = function()
        local j = tick()
        local u = a() and 0.05 or 0.033
        if (j - DF) < u then
          return
        end
        DF = j
        local Y = I["LightingPreset"]
        local F = Y and EF[Y] or nil
        local d = (F ~= nil)
        if not d then
          if s and (not dF and m) then
            dF = true
            table["clear"](z)
            table["clear"](l)
            local j = NF(m["all"], 0)
            if j > 0 then
              pcall(workspace["BulkMoveTo"], workspace, z, l, Enum["BulkMoveMode"]["FireCFrameChanged"])
            end
          end
          return
        end
        if not ZF() then
          return
        end
        local e = workspace["CurrentCamera"]
        local S = os["clock"]()
        H = S
        local f = (S - p) >= 0.08
        if f then
          p = S
        end
        local y = 0
        table["clear"](z)
        table["clear"](l)
        if d and e then
          dF = false
          local j = RF()
          local u = F["weather"] or "Sakura"
          local d = (fF ~= Y)
          if d then
            fF = Y
            for Y = 1, D, 1 do
              local d = j["parts"][Y]
              d["Color"] = (Y % 2 == 0) and F["pCol2"] or F["pCol1"]
              if u == "Sakura" then
                d["Shape"] = Enum["PartType"]["Block"]
                local j = 0.9 + ((Y % 4) * 0.16)
                d["Size"] = Vector3["new"](0.32 * j, 0.036, 0.16 * j)
                d["Transparency"] = 0
              elseif u == "NeonRain" then
                d["Shape"] = Enum["PartType"]["Block"]
                d["Size"] = Vector3["new"](0.04, 0.04, 1.55 + (Y % 3) * 0.35)
                d["Transparency"] = 0
              elseif u == "Firefly" then
                d["Shape"] = Enum["PartType"]["Ball"]
                local j = 0.14 + (Y % 3) * 0.04
                d["Size"] = Vector3["new"](j, j, j)
                d["Transparency"] = 0
              elseif u == "Snow" then
                d["Shape"] = Enum["PartType"]["Ball"]
                local j = 0.12 + (Y % 3) * 0.04
                d["Size"] = Vector3["new"](j, j, j)
                d["Transparency"] = 0
              else
                d["Shape"] = Enum["PartType"]["Block"]
                local j = 0.13 + (Y % 3) * 0.045
                d["Size"] = Vector3["new"](j, 0.042, j * 1.4)
                d["Transparency"] = 0
              end
            end
          end
          local V = e["CFrame"]
          local o = V["Position"] + V["LookVector"] * 12
          local A, K = 56, 24
          local g, J = A * 0.5, K * 0.5
          for Y = 1, D, 1 do
            local F = j["parts"][Y]
            local d = j["seeds"][Y]
            local e = d["sp"]
            local V = d["ph"]
            local U, n, Z = 0, 0, 0
            local R = CFrame["identity"]
            if u == "Sakura" then
              U = (S * 2.3) * e + math["sin"](S * 1.4 + V) * 1.8
              n = (-S * 1.85) * e + math["cos"](S * 1.9 + V) * 0.65
              Z = (S * 1.15) * e + math["cos"](S * 1.2 + V) * 1.5
              R = CFrame["Angles"]((S * 1.9) * e + V, S * 1.3 + V, math["sin"](S * 2.2 + V) * 0.75)
            elseif u == "NeonRain" then
              U = S * 4.5
              n = (-S * 34) * e
              Z = S * 1.5
              R = CFrame["Angles"](math["rad"](78), 0, math["rad"](-8))
            elseif u == "Firefly" then
              U = math["sin"]((S * 0.85) * e + V) * 3.4
              n = math["sin"]((S * 1.25) * e + V * 1.3) * 1.8
              Z = math["cos"]((S * 0.78) * e + V) * 3.4
              if f then
                local j = 0.08 + (0.5 + 0.5 * math["sin"]((S * 3.2) * e + V)) * 0.14
                F["Size"] = Vector3["new"](j, j, j)
              end
            elseif u == "Snow" then
              U = (S * 0.9) * e + math["sin"](S * 1.3 + V) * 1.4
              n = (-S * 2.4) * e
              Z = math["cos"](S * 1.1 + V) * 1.4
            else
              U = (S * 1.7) * e + math["sin"](S * 1.8 + V) * 1.6
              n = (S * 2.35) * e
              Z = (S * 0.9) * e + math["cos"](S * 1.5 + V) * 1.6
              R = CFrame["Angles"](S * 2.4 + V, S * 1.7 + V, 0)
            end
            local N = ((((d["ox"] + U) - o["X"]) % A) - g) + o["X"]
            local G = ((((d["oy"] + n) - o["Y"]) % K) - J) + o["Y"]
            local c = ((((d["oz"] + Z) - o["Z"]) % A) - g) + o["Z"]
            y = y + 1
            z[y] = F
            l[y] = CFrame["new"](N, G, c) * R
          end
        elseif not dF and m then
          dF = true
          y = NF(m["all"], y)
        end
        if y > 0 then
          pcall(workspace["BulkMoveTo"], workspace, z, l, Enum["BulkMoveMode"]["FireCFrameChanged"])
        end
      end
    end)()
  end
  local function Ac(j, u)
    local Y
    if j["GetDebugId"] then
      pcall(function()
        Y = j:GetDebugId()
      end)
    end
    if not Y then
      Y = j:GetFullName()
    end
    return u .. Y
  end
  f = function(j, u, Y)
    local F = u - j
    local d = F["Magnitude"]
    if d < 0.5 then
      return false
    end
    local e = RaycastParams["new"]()
    e["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
    local S = { workspace["CurrentCamera"] }
    if Y then
      for j, u in ipairs(Y) do
        table["insert"](S, u)
      end
    end
    e["FilterDescendantsInstances"] = S
    e["IgnoreWater"] = true
    local f = workspace:Raycast(j, F, e)
    if f and f["Instance"] then
      local j = f["Instance"]
      if j["CanCollide"] or j["Transparency"] < 0.85 then
        return true
      end
    end
    return false
  end
  local Kc = nil
  local function gc()
    if not Kc or not Kc["Parent"] or Kc["Parent"] ~= workspace then
      Kc = workspace:FindFirstChild("fAst_SpearVisuals")
      if not Kc then
        Kc = Instance["new"]("Folder")
        Kc["Name"] = "fAst_SpearVisuals"
        Kc["Parent"] = workspace
      end
    end
    return Kc
  end
  local Jc = nil
  local Uc = nil
  local function nc(j, u, Y)
    local F = Instance["new"]("Part")
    F["Name"] = j
    F["Anchored"] = true
    F["CanCollide"] = false
    F["CanQuery"] = false
    F["CanTouch"] = false
    F["CastShadow"] = false
    F["Material"] = Enum["Material"]["Neon"]
    F["Color"] = u
    if Y then
      F["Shape"] = Y
    end
    F["Transparency"] = 1
    return F
  end
  local Zc = CFrame["Angles"](0, math["pi"] / 2, 0)
  e = function(j, u, Y)
    local F = gc()
    if not Jc or not Jc["Parent"] or Jc["Parent"] ~= F then
      if Jc then
        pcall(function()
          Jc:Destroy()
        end)
      end
      if Uc then
        pcall(function()
          Uc:Destroy()
        end)
      end
      Jc = nc("fAst_GunLaserCore", Color3["fromRGB"](0, 235, 255), Enum["PartType"]["Cylinder"])
      Jc["Parent"] = F
      Uc = nc("fAst_GunImpactDot", Color3["fromRGB"](0, 240, 255), Enum["PartType"]["Ball"])
      Uc["Size"] = Vector3["new"](0.45, 0.45, 0.45)
      Uc["Parent"] = F
    end
    if not Y or not j or not u then
      Jc["Transparency"] = 1
      Uc["Transparency"] = 1
      return
    end
    local d = ((u - j))["Magnitude"]
    if d < 0.1 then
      Jc["Transparency"] = 1
      Uc["Transparency"] = 1
      return
    end
    Jc["Size"] = Vector3["new"](d, 0.045, 0.045)
    Jc["CFrame"] = CFrame["lookAt"]((j + u) / 2, u) * Zc
    Jc["Transparency"] = 0.08
    Uc["Position"] = u
    Uc["Transparency"] = 0.1
  end
  local Rc = {}
  local Nc = {}
  local Gc = nil
  local cc = nil
  local Dc = nil
  local xc = false
  S = function(j, u, Y, F, d, e, S)
    local f = (typeof(j) == "table" and u == true)
      or (typeof(j) == "Vector3" and (typeof(u) == "Vector3" and Y == true))
    if not f and not xc then
      return
    end
    local y = gc()
    local V = workspace:FindFirstChildOfClass("Terrain")
    if not Gc or not Gc["Parent"] or Gc["Parent"] ~= y then
      if Gc then
        pcall(function()
          Gc:Destroy()
        end)
      end
      Gc = Instance["new"]("Part")
      Gc["Name"] = "fAst_SpearImpactDot"
      Gc["Shape"] = Enum["PartType"]["Ball"]
      Gc["Material"] = Enum["Material"]["Neon"]
      Gc["Anchored"] = true
      Gc["CanCollide"] = false
      Gc["CanTouch"] = false
      Gc["CanQuery"] = false
      Gc["CastShadow"] = false
      Gc["Size"] = Vector3["new"](0.7, 0.7, 0.7)
      Gc["Transparency"] = 1
      Gc["Parent"] = y
    end
    if not cc or not cc["Parent"] or cc["Parent"] ~= y then
      if cc then
        pcall(function()
          cc:Destroy()
        end)
      end
      cc = Instance["new"]("Part")
      cc["Name"] = "fAst_SpearTip"
      cc["Shape"] = Enum["PartType"]["Block"]
      cc["Material"] = Enum["Material"]["Neon"]
      cc["Anchored"] = true
      cc["CanCollide"] = false
      cc["CanTouch"] = false
      cc["CanQuery"] = false
      cc["CastShadow"] = false
      cc["Size"] = Vector3["new"](0.14, 0.14, 0.9)
      cc["Transparency"] = 1
      cc["Parent"] = y
    end
    local o = nil
    local A = false
    local K = (F == true)
    local g = d
    local J = tonumber(e) or 0.085
    local U = (S == true)
    if typeof(j) == "table" then
      A = (u == true)
      o = j
      if Y ~= nil then
        K = (Y == true)
      end
      if typeof(F) == "Color3" then
        g = F
      end
      if type(d) == "number" then
        J = d
      end
      if type(e) == "boolean" then
        U = e
      end
    elseif typeof(j) == "Vector3" and typeof(u) == "Vector3" then
      A = (Y == true)
      o = { j, u }
    end
    local n = (A and (o and #o >= 2)) and (#o - 1) or 0
    if n == 0 then
      xc = false
      for j = 1, #Rc, 1 do
        if Rc[j] then
          Rc[j]["Transparency"] = 1
        end
      end
      for j = 1, #Nc, 1 do
        if Nc[j] then
          Nc[j]["Visible"] = false
        end
      end
      if Dc then
        Dc["Visible"] = false
      end
      cc["Transparency"] = 1
      Gc["Transparency"] = 1
      return
    end
    xc = true
    local Z = g or (K and Color3["fromRGB"](0, 255, 212) or Color3["fromRGB"](255, 46, 110))
    local R = g and g:Lerp(Color3["new"](1, 1, 1), 0.18)
      or (K and Color3["fromRGB"](0, 168, 255) or Color3["fromRGB"](255, 107, 74))
    local N = g and g:Lerp(Color3["new"](1, 1, 1), 0.4)
      or (K and Color3["fromRGB"](155, 92, 255) or Color3["fromRGB"](255, 200, 60))
    local G = (U and V ~= nil)
    for j = 1, n, 1 do
      local u, Y = o[j], o[j + 1]
      local F = ((Y - u))["Magnitude"]
      local d = Rc[j]
      if not G then
        if not d or not d["Parent"] or d["Parent"] ~= y then
          if d then
            pcall(function()
              d:Destroy()
            end)
          end
          d = nc("fAst_SpearSeg_" .. j, Z, Enum["PartType"]["Cylinder"])
          d["Parent"] = y
          Rc[j] = d
        end
      elseif d and d["Transparency"] < 1 then
        d["Transparency"] = 1
      end
      local e = Nc[j]
      if U and V then
        if not e or not e["Parent"] or e["Parent"] ~= y then
          if e then
            pcall(function()
              e:Destroy()
            end)
          end
          e = Instance["new"]("BoxHandleAdornment")
          e["Name"] = "fAst_SpearTopSeg_" .. j
          e["Adornee"] = V
          e["AlwaysOnTop"] = true
          e["ZIndex"] = 9
          e["Visible"] = false
          e["Parent"] = y
          Nc[j] = e
        elseif e["Adornee"] ~= V then
          e["Adornee"] = V
        end
      elseif e then
        e["Visible"] = false
      end
      if F >= 0.05 then
        local S = (j - 1) / math["max"](1, n - 1)
        local f = (S < 0.5) and Z:Lerp(R, S * 2) or R:Lerp(N, (S - 0.5) * 2)
        local y = 1.15 - (0.35 * S)
        local V = math["max"](0.05, J * y)
        local o = math["clamp"](1 - (S * 0.12), 0.84, 1)
        if not G and d then
          d["Color"] = f
          d["Size"] = Vector3["new"](F + 0.08, V, V)
          d["CFrame"] = CFrame["lookAt"]((u + Y) / 2, Y) * Zc
          d["Transparency"] = 1 - (0.98 * o)
        end
        if U and e then
          local j = math["max"](0.08, V * 0.72)
          e["Color3"] = f
          e["Size"] = Vector3["new"](j, j, F + 0.08)
          e["CFrame"] = CFrame["lookAt"]((u + Y) / 2, Y)
          e["Transparency"] = K and 0.12 or 0.28
          e["Visible"] = true
        end
      else
        if d and d["Transparency"] < 1 then
          d["Transparency"] = 1
        end
        if e then
          e["Visible"] = false
        end
      end
    end
    for j = n + 1, #Rc, 1 do
      if Rc[j] then
        Rc[j]["Transparency"] = 1
      end
    end
    for j = n + 1, #Nc, 1 do
      if Nc[j] then
        Nc[j]["Visible"] = false
      end
    end
    local c = o[math["max"](1, #o - 1)]
    local D = o[#o]
    local x = D - c
    if x["Magnitude"] > 0.05 then
      local j = math["max"](0.14, J * 1.9)
      cc["Size"] = Vector3["new"](j, j, math["max"](0.95, J * 8))
      cc["Color"] = N:Lerp(Color3["new"](1, 1, 1), 0.3)
      cc["CFrame"] = CFrame["lookAt"](D - x["Unit"] * 0.25, D + x["Unit"])
      cc["Transparency"] = 0.02
      local u = math["max"](0.65, J * 3.8)
      Gc["Size"] = Vector3["new"](u, u, u)
      Gc["Color"] = Z:Lerp(Color3["new"](1, 1, 1), 0.2)
      Gc["CFrame"] = CFrame["new"](D)
      Gc["Transparency"] = 0.12
      if U and V then
        if not Dc or not Dc["Parent"] or Dc["Parent"] ~= y then
          if Dc then
            pcall(function()
              Dc:Destroy()
            end)
          end
          Dc = Instance["new"]("SphereHandleAdornment")
          Dc["Name"] = "fAst_SpearImpactTop"
          Dc["Adornee"] = V
          Dc["AlwaysOnTop"] = true
          Dc["ZIndex"] = 10
          Dc["Parent"] = y
        elseif Dc["Adornee"] ~= V then
          Dc["Adornee"] = V
        end
        Dc["Radius"] = math["max"](0.42, J * 2.2)
        Dc["Color3"] = Z:Lerp(Color3["new"](1, 1, 1), 0.25)
        Dc["CFrame"] = CFrame["new"](D)
        Dc["Transparency"] = K and 0.12 or 0.3
        Dc["Visible"] = true
      elseif Dc then
        Dc["Visible"] = false
      end
    else
      cc["Transparency"] = 1
      Gc["Transparency"] = 1
      if Dc then
        Dc["Visible"] = false
      end
    end
  end
  local sc = nil
  pcall(function()
    if Drawing and Drawing["new"] then
      sc = Drawing["new"]("Circle")
      sc["Thickness"] = 1.5
      sc["NumSides"] = 64
      sc["Radius"] = tonumber(I["FovRadius"]) or 150
      sc["Filled"] = false
      sc["Color"] = Color3["fromRGB"](255, 255, 255)
      sc["Transparency"] = 1
      sc["Visible"] = false
    end
  end)
  local Ic = nil
  local function Lc()
    if Ic and Ic["Parent"] then
      return Ic
    end
    local j = x()
    if not j then
      return nil
    end
    local u = j:FindFirstChild("fAst_DrawFOV_Screen")
    if u then
      pcall(function()
        u:Destroy()
      end)
    end
    local Y = Instance["new"]("ScreenGui")
    Y["Name"] = "fAst_DrawFOV_Screen"
    Y["ResetOnSpawn"] = false
    Y["IgnoreGuiInset"] = true
    Y["DisplayOrder"] = 24
    Y["Parent"] = j
    local F = Instance["new"]("Frame")
    F["Name"] = "fAst_DrawFOV_Gui"
    F["AnchorPoint"] = Vector2["new"](0.5, 0.5)
    F["Position"] = UDim2["new"](0.5, 0, 0.5, 0)
    local d = tonumber(I["FovRadius"]) or 150
    F["Size"] = UDim2["new"](0, d * 2, 0, d * 2)
    F["BackgroundTransparency"] = 1
    F["Active"] = false
    F["Visible"] = false
    F["Parent"] = Y
    local e = Instance["new"]("UIStroke")
    e["Name"] = "Stroke"
    e["Color"] = Color3["fromRGB"](255, 255, 255)
    e["Thickness"] = 1.5
    e["Transparency"] = 0.15
    e["Parent"] = F
    local S = Instance["new"]("UICorner")
    S["CornerRadius"] = UDim["new"](1, 0)
    S["Parent"] = F
    Ic = F
    return F
  end
  do
    local j, u, Y, F = nil, nil, nil, nil
    local e = Color3["fromRGB"](255, 255, 255)
    d = function()
      local d = (I["DrawFOV"] == true) and not Fc()
      local S = tonumber(I["FovRadius"]) or 150
      local f = workspace["CurrentCamera"]
      local y = f and f["ViewportSize"]["X"] or 0
      local V = f and f["ViewportSize"]["Y"] or 0
      if d == j and (S == u and (y == Y and V == F)) then
        return
      end
      j, u, Y, F = d, S, y, V
      if sc then
        if d and f then
          sc["Position"] = Vector2["new"](y * 0.5, V * 0.5)
          sc["Radius"] = S
          sc["Color"] = e
          sc["Thickness"] = 1.5
          sc["Visible"] = true
        else
          sc["Visible"] = false
        end
      end
      local o = Lc()
      if o then
        if d and not sc then
          o["Size"] = UDim2["fromOffset"](S * 2, S * 2)
          o["Visible"] = true
        else
          o["Visible"] = false
        end
      end
    end
    _G["_fAstAdapterRefreshFOV"] = d
  end
  local hc = nil
  local function Wc()
    if hc and hc["Parent"] then
      return hc
    end
    local j = x()
    local u = j:FindFirstChild("fAst_Crosshair_Gui")
    if u then
      u:Destroy()
    end
    local Y = Instance["new"]("ScreenGui")
    Y["Name"] = "fAst_Crosshair_Gui"
    Y["ResetOnSpawn"] = false
    Y["IgnoreGuiInset"] = true
    Y["DisplayOrder"] = 25
    Y["Parent"] = j
    local F = Instance["new"]("Frame")
    F["Name"] = "CrosshairHolder"
    F["AnchorPoint"] = Vector2["new"](0.5, 0.5)
    F["Position"] = UDim2["new"](0.5, 0, 0.5, 0)
    F["Size"] = UDim2["new"](0, 26, 0, 26)
    F["BackgroundTransparency"] = 1
    F["Active"] = false
    F["Parent"] = Y
    local function d(j, u)
      local Y = Instance["new"]("Frame")
      Y["AnchorPoint"] = Vector2["new"](0.5, 0.5)
      Y["Size"] = j
      Y["Position"] = u
      Y["BackgroundColor3"] = Color3["fromRGB"](255, 35, 35)
      Y["BorderSizePixel"] = 0
      Y["Active"] = false
      Y["Parent"] = F
      local d = Instance["new"]("UIStroke")
      d["Color"] = Color3["fromRGB"](0, 0, 0)
      d["Thickness"] = 1
      d["Transparency"] = 0.2
      d["Parent"] = Y
    end
    d(UDim2["new"](0, 2, 0, 6), UDim2["new"](0.5, 0, 0.5, -7))
    d(UDim2["new"](0, 2, 0, 6), UDim2["new"](0.5, 0, 0.5, 7))
    d(UDim2["new"](0, 6, 0, 2), UDim2["new"](0.5, -7, 0.5, 0))
    d(UDim2["new"](0, 6, 0, 2), UDim2["new"](0.5, 7, 0.5, 0))
    hc = Y
    return Y
  end
  local function vc()
    local j = (I["Crosshair"] ~= false)
    local u = Wc()
    if u and u["Enabled"] ~= j then
      u["Enabled"] = j
    end
  end
  _G["_fAstAdapterRefreshCrosshair"] = vc
  local function Ec(j)
    if not j then
      return nil
    end
    local u = j:FindFirstChild("Twist of Fate")
    if u then
      return u
    end
    if N:GetAttribute("EquippedItem") == "Twist of Fate" then
      for j, u in ipairs(j:GetChildren()) do
        if u:IsA("Tool") or u:IsA("Model") then
          local j = u["Name"]:lower()
          if j:find("twist") or j:find("fate") or j:find("gun") then
            return u
          end
        end
      end
    end
    for j, u in ipairs(j:GetChildren()) do
      local Y = u["Name"]:lower()
      if
        Y:find("twist")
        or Y:find("fate")
        or Y:find("gun")
        or u:GetAttribute("drawsound") ~= nil
        or u:GetAttribute("tofRoll") ~= nil
        or u:GetAttribute("shots") ~= nil
      then
        return u
      end
    end
    return nil
  end
  local Xc, Oc, qc
  do
    local j = nil
    local u = nil
    local Y = nil
    local function F()
      local function j(j)
        if not j or not j:IsA("Model") then
          return false
        end
        if j["Name"] == "Map" or j["Name"] == "GameMap" or j["Name"] == "Mazes" then
          return false
        end
        local u = o:GetPlayerFromCharacter(j)
        if u then
          return t(u)
        end
        if not j:FindFirstChildOfClass("Humanoid") then
          return false
        end
        local Y = j:GetAttribute("MorphedKiller")
        if (Y ~= nil and (Y ~= "" and Y ~= false)) or j:GetAttribute("IsKiller") == true then
          return true
        end
        if
          j:FindFirstChild("Lookscriptkiller")
          or j:FindFirstChild("KillerCollider")
          or j:FindFirstChild("Killerost")
          or j:FindFirstChild("Instinct")
        then
          return true
        end
        if
          j:FindFirstChild("RedSurfaceLight", true)
          or j:FindFirstChild("KillerRedStainAttachment", true)
          or j:FindFirstChild("KillerRedStain", true)
        then
          return true
        end
        return false
      end
      local u = N["Character"]
      local Y = u and u:FindFirstChild("HumanoidRootPart")
      if not Y then
        return nil
      end
      local F = nil
      local d = 9999
      for j, u in ipairs(o:GetPlayers()) do
        if u ~= N and (t(u) and u["Character"]) then
          local j = u["Character"]
          local e = j:FindFirstChild("Humanoid")
          if (not e or e["Health"] > 0) and j:GetAttribute("Knocked") ~= true then
            local u = j:FindFirstChild("Torso") or j:FindFirstChild("HumanoidRootPart") or j:FindFirstChild("Head")
            if u and u:IsA("BasePart") then
              local j = ((Y["Position"] - u["Position"]))["Magnitude"]
              if j < d then
                d = j
                F = u
              end
            end
          end
        end
      end
      if not F then
        for Y, d in ipairs(workspace:GetChildren()) do
          if d:IsA("Model") and (d ~= u and d:FindFirstChildOfClass("Humanoid")) then
            if j(d) and d:GetAttribute("Knocked") ~= true then
              local j = d:FindFirstChild("Torso") or d:FindFirstChild("HumanoidRootPart") or d:FindFirstChild("Head")
              if j and j:IsA("BasePart") then
                F = j
                break
              end
            end
          end
        end
      end
      return F
    end
    local function d(j)
      local u = j and j:FindFirstChild("HumanoidRootPart")
      if not u then
        return nil
      end
      return ((u["CFrame"] * CFrame["new"](0.7, 1.373, -2.5)))["Position"]
    end
    local function f(j)
      return
    end
    local function y()
      return
    end
    local V, A, g, U = nil, nil, nil, nil
    local n = nil
    local Z = nil
    local G = false
    local D = 0
    local s = nil
    local L = false
    local h = false
    local W = nil
    local v, E, X = nil, nil, nil
    local O = nil
    local q = nil
    local b, k, m = false, -1, false
    local z, l, r, w, Q, p = nil, nil, nil, nil, nil, nil
    local function H()
      if v and (v["Parent"] and (E and E["Parent"])) then
        return v, E, X
      end
      local j = J:FindFirstChild("Remotes")
      local u = j and j:FindFirstChild("Items")
      local Y = u and u:FindFirstChild("Twist of Fate")
      if not Y then
        return nil, nil, nil
      end
      v = Y:FindFirstChild("AimHold")
      E = Y:FindFirstChild("Fire")
      X = Y:FindFirstChild("Jammed")
      return v, E, X
    end
    local function T()
      if O then
        return O
      end
      local j, u = pcall(function()
        local j = J:FindFirstChild("Modules")
        local u = j and j:FindFirstChild("Items")
        local Y = u and u:FindFirstChild("TwistOfFate")
        local F = Y and Y:FindFirstChild("TwistoffateTuning")
        return F and require(F) or nil
      end)
      if j and u then
        O = u
      end
      return O
    end
    local function C()
      local j = T()
      if j and (type(j["STEPS"]) == "table" and #j["STEPS"] > 0) then
        local u = j["STEPS"][#j["STEPS"]]
        if type(u) == "table" and (type(u["at"]) == "number" and u["at"] > 0) then
          return u["at"]
        end
      end
      return (J:GetAttribute("RankedMode") == true) and 2 or 3
    end
    local function i(j, ...)
      if not j then
        return
      end
      local u = _G["_fAstRawFireServer"]
      if type(u) == "function" then
        pcall(u, j, ...)
      else
        pcall(j["FireServer"], j, ...)
      end
    end
    local function jF()
      if not I["GunAimbot"] or not Z then
        return 0
      end
      return math["max"](0, tick() - Z)
    end
    _G["_fAstGetTofChargeElapsed"] = jF
    local function BF(j)
      local u = T()
      if u then
        local Y = u["_fAstOrigStepFor"] or u["stepFor"]
        if type(Y) == "function" then
          local u, F = pcall(Y, j)
          if u and type(F) == "number" then
            return F
          end
        end
      end
      local Y = C()
      if j >= Y then
        return 3
      elseif j >= (Y * 0.6) then
        return 2
      end
      return 1
    end
    local function PF()
      local j = T()
      if not j or type(j["stepFor"]) ~= "function" then
        return false
      end
      if not j["_fAstStepForHooked"] then
        j["_fAstOrigStepFor"] = j["_fAstOrigStepFor"] or j["stepFor"]
        local u = j["_fAstOrigStepFor"]
        Y = u
        j["_fAstStepForHooked"] = true
        j["stepFor"] = function(j)
          local Y = tonumber(j) or 0
          if I["GunAimbot"] and type(_G["_fAstGetTofChargeElapsed"]) == "function" then
            local j = _G["_fAstGetTofChargeElapsed"]()
            if type(j) == "number" and j > Y then
              Y = j
            end
          end
          return u(Y)
        end
      end
      return true
    end
    local function MF()
      local j = tick()
      if j - D < 0.12 then
        return
      end
      D = j
      if n then
        Z = j
        G = false
      end
    end
    _G["_fAstOnTofShotFired"] = MF
    local function uF(j, u)
      local Y = j["Name"]
      if Y == "AimHold" then
        if I["GunAimbot"] and n ~= nil then
          local j = u[1]
          if j == n or j == nil then
            return "BLOCK"
          end
        end
      elseif Y == "Fire" then
        if I["GunAimbot"] then
          local j = jF()
          if j > 0 then
            local B = BF(j)
            local P = tonumber(u[3]) or 1
            if B > P then
              u[3] = B
            end
          end
          MF()
        end
      end
      return nil
    end
    _G["_fAstHandleTofNamecall"] = uF
    local function FF(j, u)
      if h then
        return false
      end
      if not (debug and (type(debug["getupvalues"]) == "function" and type(debug["setupvalue"]) == "function")) then
        return false
      end
      if not j and (L and (u == nil or s == u)) then
        return false
      end
      local Y, F = H()
      if not Y and not F then
        return false
      end
      h = true
      task["spawn"](function()
        local j, d = pcall(function()
          local j = nil
          if Y and Y:IsA("RemoteEvent") then
            j = _G["_fAstTofAimHoldProxy"]
            if type(j) ~= "table" or j["_real"] ~= Y then
              local u = { ["_real"] = Y, ["_fAstProxy"] = true }
              u["FireServer"] = function(j, ...)
                local Y = select("#", ...)
                local F = { ... }
                local d = _G["_fAstHandleTofNamecall"]
                if type(d) == "function" then
                  local j, Y = pcall(d, u["_real"], F)
                  if j and Y == "BLOCK" then
                    return
                  end
                end
                return i(u["_real"], table["unpack"](F, 1, Y))
              end
              j = setmetatable(u, { ["__index"] = Y })
              _G["_fAstTofAimHoldProxy"] = j
            end
          end
          local d = nil
          if F and F:IsA("RemoteEvent") then
            d = _G["_fAstTofFireProxy"]
            if type(d) ~= "table" or d["_real"] ~= F then
              local j = { ["_real"] = F, ["_fAstProxy"] = true }
              j["FireServer"] = function(u, ...)
                local Y = select("#", ...)
                local F = { ... }
                local d = _G["_fAstHandleTofNamecall"]
                if type(d) == "function" then
                  pcall(d, j["_real"], F)
                end
                return i(j["_real"], table["unpack"](F, 1, Y))
              end
              d = setmetatable(j, { ["__index"] = F })
              _G["_fAstTofFireProxy"] = d
            end
          end
          local e = 0
          local function S(u)
            if type(u) ~= "function" then
              return
            end
            if (j and u == j["FireServer"]) or (d and u == d["FireServer"]) then
              return
            end
            if type(islclosure) == "function" then
              local j, B = pcall(islclosure, u)
              if j and not B then
                return
              end
            end
            local S, f = pcall(debug["getupvalues"], u)
            if S and type(f) == "table" then
              for S, f in pairs(f) do
                if Y and (j and f == Y) then
                  if pcall(debug["setupvalue"], u, S, j) then
                    e = e + 1
                  end
                elseif F and (d and f == F) then
                  if pcall(debug["setupvalue"], u, S, d) then
                    e = e + 1
                  end
                end
              end
            end
          end
          pcall(function()
            local j = J:FindFirstChild("Modules")
            local u = j and j:FindFirstChild("Items")
            local Y = u and u:FindFirstChild("TwistOfFate")
            local F = Y and Y:FindFirstChild("TwistoffateClient")
            if F then
              local j = require(F)
              if type(j) == "table" and type(j["start"]) == "function" then
                S(j["start"])
                L = true
              end
            end
          end)
          if (not L or u ~= nil) and type(getgc) == "function" then
            local j, u = pcall(getgc, false)
            if j and type(u) == "table" then
              local j = os["clock"]()
              for Y = 1, #u, 1 do
                local F = u[Y]
                if type(F) == "function" then
                  local j, u = pcall(debug["info"], F, "s")
                  if j and (type(u) == "string" and u:find("TwistoffateClient", 1, true)) then
                    S(F)
                  end
                end
                if (Y % 128) == 0 and (os["clock"]() - j) >= 0.002 then
                  task["wait"]()
                  j = os["clock"]()
                end
              end
            end
          end
          return e
        end)
        h = false
        if u then
          s = u
        end
        if j and (type(d) == "number" and d > 0) then
          if n then
            n = nil
            Z = nil
            G = false
          end
        end
      end)
      return true
    end
    _G["_fAstInstallTofProxy"] = FF
    local function eF()
      pcall(function()
        if not q or not q["Parent"] then
          q = Instance["new"]("Sound")
          q["Name"] = "fAst_TofReadyClick"
          q["SoundId"] = "rbxassetid://86459429015836"
          q["Volume"] = 0.65
          q["Parent"] = SoundService or workspace
        end
        q["TimePosition"] = 0
        q:Play()
      end)
    end
    local function yF(j, u, Y)
      if not j or not I["GunAimbot"] then
        if b and l then
          l["Visible"] = false
        end
        b = false
        k = -1
        m = false
        return
      end
      local F = math["clamp"](u or 0, 0, 1)
      local d = Y == true
      if b and (l and (l["Parent"] and (m == d and (d or math["abs"](F - k) < 0.008)))) then
        return
      end
      if not z or not z["Parent"] then
        local j = x()
        if not j then
          return
        end
        local u = j:FindFirstChild("fAst_TofChargeHud")
        if u then
          pcall(function()
            u:Destroy()
          end)
        end
        z = Instance["new"]("ScreenGui")
        z["Name"] = "fAst_TofChargeHud"
        z["ResetOnSpawn"] = false
        z["IgnoreGuiInset"] = true
        z["DisplayOrder"] = 997
        z["Parent"] = j
        l = Instance["new"]("Frame")
        l["Name"] = "BarContainer"
        l["Size"] = UDim2["new"](0, 236, 0, 34)
        l["Position"] = UDim2["new"](0.5, 0, 1, -66)
        l["AnchorPoint"] = Vector2["new"](0.5, 1)
        l["Active"] = false
        l["Selectable"] = false
        l["BackgroundColor3"] = Color3["fromRGB"](14, 16, 22)
        l["BackgroundTransparency"] = 0.18
        l["BorderSizePixel"] = 0
        l["Parent"] = z
        local Y = Instance["new"]("UICorner")
        Y["CornerRadius"] = UDim["new"](0, 7)
        Y["Parent"] = l
        p = Instance["new"]("UIStroke")
        p["Color"] = Color3["fromRGB"](70, 78, 95)
        p["Thickness"] = 1.2
        p["Transparency"] = 0.25
        p["Parent"] = l
        r = Instance["new"]("TextLabel")
        r["Size"] = UDim2["new"](0.65, 0, 0, 16)
        r["Position"] = UDim2["new"](0, 10, 0, 5)
        r["BackgroundTransparency"] = 1
        r["Font"] = Enum["Font"]["GothamBold"]
        r["TextSize"] = 11
        r["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
        r["TextColor3"] = Color3["fromRGB"](225, 230, 240)
        r["Text"] = "TWIST OF FATE"
        r["Parent"] = l
        w = Instance["new"]("TextLabel")
        w["Size"] = UDim2["new"](0.35, -10, 0, 16)
        w["Position"] = UDim2["new"](0.65, 0, 0, 5)
        w["BackgroundTransparency"] = 1
        w["Font"] = Enum["Font"]["GothamBlack"]
        w["TextSize"] = 11
        w["TextXAlignment"] = Enum["TextXAlignment"]["Right"]
        w["TextColor3"] = Color3["fromRGB"](255, 210, 75)
        w["Text"] = "0%"
        w["Parent"] = l
        local F = Instance["new"]("Frame")
        F["Name"] = "Track"
        F["Size"] = UDim2["new"](1, -20, 0, 4)
        F["Position"] = UDim2["new"](0, 10, 1, -9)
        F["BackgroundColor3"] = Color3["fromRGB"](40, 44, 56)
        F["BorderSizePixel"] = 0
        F["Parent"] = l
        local d = Instance["new"]("UICorner")
        d["CornerRadius"] = UDim["new"](1, 0)
        d["Parent"] = F
        Q = Instance["new"]("Frame")
        Q["Name"] = "Fill"
        Q["Size"] = UDim2["new"](0, 0, 1, 0)
        Q["BackgroundColor3"] = Color3["fromRGB"](255, 195, 65)
        Q["BorderSizePixel"] = 0
        Q["Parent"] = F
        local e = Instance["new"]("UICorner")
        e["CornerRadius"] = UDim["new"](1, 0)
        e["Parent"] = Q
      end
      b = true
      k = F
      m = d
      l["Visible"] = true
      if Q then
        Q["Size"] = UDim2["new"](F, 0, 1, 0)
        if d then
          Q["BackgroundColor3"] = Color3["fromRGB"](60, 240, 140)
        elseif F >= 0.5 then
          Q["BackgroundColor3"] = Color3["fromRGB"](255, 215, 65)
        else
          Q["BackgroundColor3"] = Color3["fromRGB"](255, 130, 60)
        end
      end
      if w then
        if d then
          w["Text"] = "READY"
          w["TextColor3"] = Color3["fromRGB"](60, 240, 140)
        else
          w["Text"] = string["format"]("%d%%", math["floor"](F * 100 + 0.5))
          w["TextColor3"] = Color3["fromRGB"](240, 244, 250)
        end
      end
      if p then
        p["Color"] = d and Color3["fromRGB"](60, 240, 140) or Color3["fromRGB"](70, 78, 95)
      end
    end
    local function VF(j)
      if n then
        if j and n["Parent"] then
          local j = N and N["Character"]
          local u = j and j:GetAttribute("Aiming") == true
          if not u then
            local j = H()
            if j then
              i(j, n, false)
            end
          end
        end
        n = nil
      end
      Z = nil
      G = false
      yF(false, 0, false)
    end
    _G["_fAstResetTofInstantCharge"] = VF
    local function oF(j, u, Y)
      if not I["GunAimbot"] or t(N) then
        VF(true)
        return
      end
      PF()
      if not _G["_fAstSpearNcHooked"] then
        if type(_G["_fAstEnsureSpearNcHook"]) == "function" then
          pcall(_G["_fAstEnsureSpearNcHook"])
        end
        if not _G["_fAstSpearNcHooked"] and (Y and (not L or s ~= Y)) then
          FF(false, Y)
        end
      end
      if not W then
        local j, u, Y = H()
        if Y and Y:IsA("RemoteEvent") then
          W = Y["OnClientEvent"]:Connect(function(j)
            if n and (j == n or j == nil) then
              Z = tick()
              G = false
            end
          end)
          table["insert"](c, W)
        end
      end
      if
        not j
        or not u
        or u["Health"] <= 50
        or N:GetAttribute("IsDead") == true
        or j:GetAttribute("Knocked") == true
        or j:GetAttribute("IsCarried") == true
        or j:GetAttribute("IsHooked") == true
        or j:GetAttribute("Trapped") == true
        or R:HasTag(j, "Silenced")
        or not Y
        or not Y["Parent"]
      then
        VF(true)
        return
      end
      local F = Y:GetAttribute("tofState")
      local d = Y:GetAttribute("shots")
      local e = (d == nil) or (tonumber(d) or 0) > 0
      if F == "cooldown" or not e then
        VF(true)
        return
      end
      local S = H()
      if n ~= Y or Z == nil then
        if n and (n ~= Y and (n["Parent"] and S)) then
          i(S, n, false)
        end
        n = Y
        Z = tick()
        G = false
        if S then
          i(S, Y, true)
        end
      end
      local f = C()
      local y = Z and math["max"](0, tick() - Z) or 0
      local V = math["clamp"](y / math["max"](f, 0.1), 0, 1)
      local o = V >= 1
      if o and not G then
        G = true
        eF()
      end
      yF(true, V, o)
    end
    local function AF(j, u, Y)
      if not u or not j then
        if A then
          A["Visible"] = false
        end
        return
      end
      local F = workspace["CurrentCamera"]
      if not F then
        if A then
          A["Visible"] = false
        end
        return
      end
      local d, e = F:WorldToViewportPoint(j)
      if not e or d["Z"] <= 0 then
        if A then
          A["Visible"] = false
        end
        return
      end
      if not V or not V["Parent"] then
        local j = x()
        if not j then
          return
        end
        local u = j:FindFirstChild("fAst_GunLockReticle")
        if u then
          pcall(function()
            u:Destroy()
          end)
        end
        V = Instance["new"]("ScreenGui")
        V["Name"] = "fAst_GunLockReticle"
        V["ResetOnSpawn"] = false
        V["IgnoreGuiInset"] = true
        V["DisplayOrder"] = 998
        V["Parent"] = j
        A = Instance["new"]("Frame")
        A["Size"] = UDim2["new"](0, 44, 0, 44)
        A["AnchorPoint"] = Vector2["new"](0.5, 0.5)
        A["BackgroundTransparency"] = 1
        A["Parent"] = V
        g = Instance["new"]("Frame")
        g["Size"] = UDim2["new"](0, 26, 0, 26)
        g["Position"] = UDim2["new"](0.5, 0, 0.5, 0)
        g["AnchorPoint"] = Vector2["new"](0.5, 0.5)
        g["Rotation"] = 45
        g["BackgroundColor3"] = Color3["fromRGB"](255, 45, 85)
        g["BackgroundTransparency"] = 0.82
        g["Parent"] = A
        local Y = Instance["new"]("UIStroke")
        Y["Color"] = Color3["fromRGB"](255, 65, 105)
        Y["Thickness"] = 2.2
        Y["Parent"] = g
        local F = Instance["new"]("Frame")
        F["Size"] = UDim2["new"](0, 6, 0, 6)
        F["Position"] = UDim2["new"](0.5, 0, 0.5, 0)
        F["AnchorPoint"] = Vector2["new"](0.5, 0.5)
        F["BackgroundColor3"] = Color3["fromRGB"](255, 245, 150)
        F["BorderSizePixel"] = 0
        F["Parent"] = A
        local d = Instance["new"]("UICorner")
        d["CornerRadius"] = UDim["new"](1, 0)
        d["Parent"] = F
        U = Instance["new"]("TextLabel")
        U["Size"] = UDim2["new"](0, 120, 0, 18)
        U["Position"] = UDim2["new"](0.5, -60, 1, 2)
        U["BackgroundTransparency"] = 1
        U["Font"] = Enum["Font"]["GothamBlack"]
        U["TextSize"] = 11
        U["TextColor3"] = Color3["fromRGB"](255, 95, 125)
        U["TextStrokeTransparency"] = 0.3
        U["Text"] = "LOCKED"
        U["Parent"] = A
      end
      A["Visible"] = true
      A["Position"] = UDim2["fromOffset"](d["X"], d["Y"])
      if g then
        g["Rotation"] = (tick() * 90) % 360
      end
      if U then
        U["Text"] = string["format"]("LOCKED • %.0fm", Y or 0)
      end
    end
    Xc = function()
      if t(N) then
        VF(true)
        e(nil, nil, false)
        AF(nil, false, 0)
        return
      end
      local j = N["Character"]
      local u = j and j:FindFirstChildOfClass("Humanoid")
      local Y = j and (Ec(j) or j:FindFirstChild("Twist of Fate")) or nil
      oF(j, u, Y)
      if not I["GunAimbot"] and not I["GunTracer"] then
        e(nil, nil, false)
        AF(nil, false, 0)
        return
      end
      if not j then
        e(nil, nil, false)
        AF(nil, false, 0)
        return
      end
      if not u or u["Health"] <= 1 or j:GetAttribute("Knocked") == true or j:GetAttribute("IsCarried") == true then
        e(nil, nil, false)
        AF(nil, false, 0)
        return
      end
      if not Y then
        SF = false
      end
      local F = K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton2"])
        or (j:GetAttribute("Aiming") == true)
        or (N:GetAttribute("TofAimZoom") == true)
        or (Y and Y:GetAttribute("tofState") == "aiming")
        or (j:GetAttribute("tofState") == "aiming")
        or SF
      if not F or not Y then
        e(nil, nil, false)
        AF(nil, false, 0)
        return
      end
      local d = j:FindFirstChild("HumanoidRootPart")
      if not d then
        e(nil, nil, false)
        AF(nil, false, 0)
        return
      end
      local S = workspace["CurrentCamera"]
      if not S then
        return
      end
      local f = d["Position"] + Vector3["new"](0, 1.5, 0)
      local y, V, o = dF()
      if V then
        local u = o or (V["Position"] + Vector3["new"](0, 0.25, 0))
        local Y = ((u - d["Position"]))["Magnitude"] * 0.28
        if I["GunAimbot"] then
          AF(u, true, Y)
        else
          AF(nil, false, 0)
        end
        if I["GunTracer"] then
          local B, P = YF(j, d)
          e(P, u, true)
        else
          e(nil, nil, false)
        end
      else
        AF(nil, false, 0)
        if I["GunTracer"] then
          local u, Y = YF(j, d)
          local F = Y + S["CFrame"]["LookVector"] * 150
          e(Y, F, true)
        else
          e(nil, nil, false)
        end
      end
    end
    local KF = nil
    local gF = 0
    local JF = RaycastParams["new"]()
    JF["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
    JF["IgnoreWater"] = true
    local nF = RaycastParams["new"]()
    nF["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
    nF["IgnoreWater"] = true
    local ZF = RaycastParams["new"]()
    ZF["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
    ZF["IgnoreWater"] = true
    local function RF(j, u, Y)
      local F = workspace["CurrentCamera"]
      if not F then
        return nil
      end
      local d = F["CFrame"]["Position"]
      local e = F["CFrame"]["LookVector"]
      local S = N["Character"]
      local f = math["clamp"](tonumber(Y) or 165, 66, 165)
      local y = tonumber(I["FovRadius"]) or 150
      local V = a() or (K["TouchEnabled"] and not K["KeyboardEnabled"])
      local A = V and math["max"](y, 220) or math["max"](y, 110)
      if u then
        A = math["clamp"](A * 1.8, 240, 420)
      end
      local g = Vector2["new"](F["ViewportSize"]["X"] / 2, F["ViewportSize"]["Y"] / 2)
      local function J(j, u)
        if not j or not j["Parent"] then
          return false
        end
        if not u or u["Health"] <= 1 then
          return false
        end
        if j:HasTag("Killer") then
          return false
        end
        if
          j:GetAttribute("Knocked") == true
          or j:GetAttribute("IsCarried") == true
          or j:GetAttribute("IsHooked") == true
          or j:GetAttribute("Dying") == true
          or j:GetAttribute("IsDead") == true
        then
          return false
        end
        if R:HasTag(j, "Hooked") or R:HasTag(j, "Knocked") then
          return false
        end
        local Y = o:GetPlayerFromCharacter(j)
        if Y and Y:GetAttribute("IsDead") == true then
          return false
        end
        return true
      end
      local function U(j, u, Y, F, d)
        local e = JF
        local f = { S, F, workspace["CurrentCamera"], gc() }
        local y = Vector3["new"](0, -98.1, 0)
        local V = j + (u * 3)
        local o = u * Y
        local A = 0.05
        local K = d and ((d - j))["Magnitude"] or 120
        local g = math["clamp"](math["ceil"]((math["max"](K - 3, 1) / math["max"](Y, 66)) / A), 2, 26)
        for j = 1, g, 1 do
          local u = o + (y * A)
          local Y = (V + (o * A)) + (y * ((0.5 * A) * A))
          for j = 1, 4, 1 do
            e["FilterDescendantsInstances"] = f
            local u = workspace:Raycast(V, Y - V, e)
            if not u then
              break
            end
            local F = u["Instance"]
            if
              F
              and (
                F ~= workspace["Terrain"]
                and (
                  F["Name"] == "Plant"
                  or not F["CanCollide"]
                  or (F["Transparency"] >= 0.05 and not F:HasTag("TrueInvis"))
                )
              )
            then
              table["insert"](f, F)
            else
              return false
            end
          end
          V = Y
          o = u
        end
        return true
      end
      local function n(j, u)
        local Y = nF
        local F = { S, j, workspace["CurrentCamera"], gc() }
        local e = { j:FindFirstChild("UpperTorso") or j:FindFirstChild("Torso"), j:FindFirstChild("Head"), u }
        for j, u in ipairs(e) do
          if u and u:IsA("BasePart") then
            local j = u["Position"] - d
            if j["Magnitude"] > 0.5 then
              local e = false
              for u = 1, 6, 1 do
                Y["FilterDescendantsInstances"] = F
                local S = workspace:Raycast(d, j, Y)
                if not S then
                  break
                end
                local f = S["Instance"]
                if
                  f
                  and (
                    f ~= workspace["Terrain"]
                    and (
                      f["Name"] == "Plant"
                      or not f["CanCollide"]
                      or (f["Transparency"] >= 0.05 and not f:HasTag("TrueInvis"))
                    )
                  )
                then
                  table["insert"](F, f)
                else
                  e = true
                  break
                end
              end
              if not e then
                return u
              end
            end
          end
        end
        local y = j:FindFirstChild("UpperTorso")
          or j:FindFirstChild("HumanoidRootPart")
          or j:FindFirstChild("Torso")
          or j:FindFirstChild("Head")
        if y and y:IsA("BasePart") then
          local u = y["Position"] - d
          local Y = u["Magnitude"]
          if Y > 4 and Y <= 160 then
            local u = math["max"](Y - 3, 1) / f
            local F = y["Position"] + Vector3["new"](0, (49.05 * u) * u, 0)
            local e = F - d
            if e["Magnitude"] > 0.5 and U(d, e["Unit"], f, j, y["Position"]) then
              return y
            end
          end
        end
        return nil
      end
      local Z = tick()
      local G = nil
      local c = false
      local D = math["huge"]
      if KF and (KF["character"] and KF["character"]["Parent"]) then
        local u = KF["character"]
        local Y = u:FindFirstChildOfClass("Humanoid")
        local F = KF["root"]
        if F and (F["Parent"] and J(u, Y)) then
          local Y = F["Position"] - d
          local S = Y["Magnitude"]
          if S <= (j or 250) and S > 0.5 then
            local j = Y["Unit"]
            local d = e:Dot(j)
            local f, y, V = Mc(F["Position"])
            local o = V and ((Vector2["new"](f, y) - g))["Magnitude"] or math["huge"]
            if d > 0.35 and (V and o <= A) then
              local j = n(u, F)
              if j then
                gF = Z
                KF["aimPart"] = j
                KF["distance"] = S
                G = KF
                c = true
                D = o
              else
                KF["aimPart"] = u:FindFirstChild("UpperTorso") or u:FindFirstChild("Torso") or F
                KF["distance"] = S
                G = KF
                D = o
              end
            end
          end
        end
        if not G then
          KF = nil
        end
      end
      if G and (c and D <= 45) then
        return G
      end
      local x = nil
      local s = math["huge"]
      local L = math["huge"]
      local h = {}
      local function W(Y, F)
        if not Y or h[Y] or Y == S then
          return
        end
        h[Y] = true
        local f = Y:FindFirstChildOfClass("Humanoid")
        local y = Y:FindFirstChild("HumanoidRootPart") or Y:FindFirstChild("Torso")
        if not y or not J(Y, f) then
          return
        end
        if type(_G["_fAstSampleSurvVel"]) == "function" then
          _G["_fAstSampleSurvVel"](Y, y, f)
        end
        local V = y["Position"] - d
        local o = V["Magnitude"]
        if o > (j or 250) or o <= 0.5 then
          return
        end
        local K = e:Dot(V["Unit"])
        local U = u and -0.2 or ((o < 15) and 0.2 or 0.35)
        if K <= U then
          return
        end
        local Z = 0
        if not u then
          local j, u, Y = Mc(y["Position"])
          if not Y then
            return
          end
          Z = ((Vector2["new"](j, u) - g))["Magnitude"]
          if Z > A then
            return
          end
        else
          local j = math["deg"](math["acos"](math["clamp"](K, -1, 1)))
          Z = j * 3
        end
        local R = n(Y, y)
        if u and not R then
          return
        end
        local N = R or Y:FindFirstChild("UpperTorso") or Y:FindFirstChild("Torso") or y
        if N then
          local j = R and 0 or 450
          local u = (Z * 2 + (o * 0.45)) + j
          if u < s then
            s = u
            L = Z
            x = { ["player"] = F, ["character"] = Y, ["root"] = y, ["aimPart"] = N, ["distance"] = o }
          end
        end
      end
      for j, u in ipairs(o:GetPlayers()) do
        if u ~= N and (not t(u) and u["Character"]) then
          W(u["Character"], u)
        end
      end
      for j, u in ipairs(R:GetTagged("SurvivorBot")) do
        if u:IsA("Model") then
          W(u, nil)
        end
      end
      if G then
        if x and (x["character"] ~= G["character"] and L < (D * 0.85)) then
          KF = x
          gF = Z
          return x
        end
        return G
      end
      if x then
        KF = x
        gF = Z
      end
      return x
    end
    UF = function(j, u, Y, F)
      local d = workspace["CurrentCamera"]
      local e = j or (d and d["CFrame"]["Position"])
      local S = (d and d["CFrame"]["LookVector"]) or u or Vector3["new"](0, 0, -1)
      if not e then
        return u
      end
      local f = math["clamp"](Y or 165, 66, 165)
      local y = _G["_fAstAutoSkillVeilTarget"]
      local V = (y and (y["Parent"] and tick() <= (_G["_fAstAutoSkillVeilUntil"] or 0)))
      local o = (F and (F["root"] and F["root"]["Parent"])) and F
        or (V and { ["character"] = y["Parent"], ["root"] = y, ["aimPart"] = y })
        or RF(320, false, f)
        or RF(320, true, f)
      if not o or not o["root"] then
        return u
      end
      local A = 98.1
      local K = (o["aimPart"] and (o["aimPart"]:IsA("BasePart") and (o["aimPart"]["Parent"] and o["aimPart"])))
        or (o["character"] and (o["character"]:FindFirstChild("HumanoidRootPart") or o["character"]:FindFirstChild(
          "UpperTorso"
        ) or o["character"]:FindFirstChild("Torso")))
        or o["root"]
      local g = (K["Name"] == "HumanoidRootPart") and 0.35 or 0
      local J = K["Position"] + Vector3["new"](0, g, 0)
      local U = o["character"] and o["character"]:FindFirstChildOfClass("Humanoid")
      local n = Vector3["zero"]
      local Z = o["root"]["AssemblyLinearVelocity"]
      if Z and (Z["Magnitude"] > 0.8 and Z["Magnitude"] < 70) then
        local j = U and (U["FloorMaterial"] == Enum["Material"]["Air"])
        n = j and Z or Vector3["new"](Z["X"], 0, Z["Z"])
      elseif U and U["MoveDirection"]["Magnitude"] > 0.05 then
        local j = math["max"](
          tonumber(o["character"] and o["character"]:GetAttribute("Speed")) or tonumber(U["WalkSpeed"]) or 16,
          15
        )
        n = U["MoveDirection"] * j
      elseif type(_G["_fAstSampleSurvVel"]) == "function" and (o["character"] and o["root"]) then
        n = _G["_fAstSampleSurvVel"](o["character"], o["root"], U)
      end
      local R = J - e
      if R["Magnitude"] < 0.1 then
        return u
      end
      local N, G = 0.005, 2.8
      for j = 1, 14, 1 do
        local u = (N + G) * 0.5
        local Y = J + n * u
        local F = (Y - e) + Vector3["new"](0, ((0.5 * A) * u) * u, 0)
        if F["Magnitude"] > (3 + f * u) then
          N = u
        else
          G = u
        end
      end
      local c = (N + G) * 0.5
      local D = J + n * c
      local x = (D + Vector3["new"](0, ((0.5 * A) * c) * c, 0)) - e
      if x["Magnitude"] < 0.1 then
        return u
      end
      local s = x["Unit"]
      if V or s:Dot(S) > -0.25 then
        return s, o["character"]
      end
      return u
    end
    local NF = {
      ["chargeStart"] = {},
      ["hl"] = nil,
      ["hlTarget"] = nil,
      ["hlCol"] = nil,
      ["lastFlyScan"] = 0,
      ["lastArcTick"] = 0,
      ["lastPollTick"] = 0,
      ["rayParams"] = nil,
    }
    Oc = function()
      if NF["hl"] then
        pcall(function()
          NF["hl"]:Destroy()
        end)
        NF["hl"] = nil
      end
      NF["hlTarget"] = nil
      for j, u in ipairs(workspace:GetChildren()) do
        if u:IsA("Model") and u:GetAttribute("VeilSpearPhase") == "flight" then
          local j = u:FindFirstChild("fAst_FlyingSpearHL")
          if j then
            pcall(function()
              j:Destroy()
            end)
          end
        end
      end
    end
    function NF.updateHL(j, u)
      if not j or not j["Parent"] then
        if NF["hl"] then
          pcall(function()
            NF["hl"]:Destroy()
          end)
          NF["hl"] = nil
        end
        NF["hlTarget"] = nil
        return
      end
      if NF["hlTarget"] ~= j or not NF["hl"] or not NF["hl"]["Parent"] then
        if NF["hl"] then
          pcall(function()
            NF["hl"]:Destroy()
          end)
        end
        local u = Instance["new"]("Highlight")
        u["Name"] = "fAst_VeilAlertHL"
        u["DepthMode"] = Enum["HighlightDepthMode"]["AlwaysOnTop"]
        u["FillTransparency"] = 0.55
        u["OutlineTransparency"] = 0
        u["Adornee"] = j
        u["Parent"] = j
        NF["hl"] = u
        NF["hlTarget"] = j
      end
      local Y = u and Color3["fromRGB"](255, 20, 45) or Color3["fromRGB"](220, 0, 0)
      if NF["hlCol"] ~= Y then
        NF["hlCol"] = Y
        NF["hl"]["FillColor"] = Y
        NF["hl"]["OutlineColor"] = Y
      end
    end
    function NF.scanFlying()
      local j = tick()
      if j - NF["lastFlyScan"] < 0.15 then
        return
      end
      NF["lastFlyScan"] = j
      for j, u in ipairs(workspace:GetChildren()) do
        if u:IsA("Model") and u:GetAttribute("VeilSpearPhase") == "flight" then
          if not u:FindFirstChild("fAst_FlyingSpearHL") then
            local j = Instance["new"]("Highlight")
            j["Name"] = "fAst_FlyingSpearHL"
            j["DepthMode"] = Enum["HighlightDepthMode"]["AlwaysOnTop"]
            j["FillColor"] = Color3["fromRGB"](255, 45, 75)
            j["OutlineColor"] = Color3["fromRGB"](255, 230, 100)
            j["FillTransparency"] = 0.25
            j["OutlineTransparency"] = 0
            j["Adornee"] = u
            j["Parent"] = u
          end
        end
      end
    end
    qc = function()
      if
        not I["VeilSpearAimbot"]
        and (not I["VeilSpearSilentAim"] and (not I["VeilSpearTrajectory"] and not I["EnemySpearTrajectory"]))
      then
        KF = nil
        Oc()
        S(nil, false)
        return
      end
      local j = N["Character"]
      if not j then
        KF = nil
        fF = false
        S(nil, false)
        return
      end
      local u = t(N)
      local Y = u
        and (
          (j:FindFirstChild("Spear") ~= nil)
          or (j:GetAttribute("MorphedKiller") == "Veil")
          or (j:GetAttribute("RankedMorphedKiller") == "Veil")
          or (j:GetAttribute("Veil") == true)
          or (j:GetAttribute("EmpoweredSpear") ~= nil)
          or (N:GetAttribute("SelectedKiller") == "Veil")
          or (N:GetAttribute("RoundKiller") == "Veil")
        )
      if not Y then
        KF = nil
        fF = false
        if not u and I["EnemySpearTrajectory"] then
          local u = tick()
          local Y = xc and 0.05 or 0.08
          if (u - NF["lastPollTick"]) < Y then
            return
          end
          NF["lastPollTick"] = u
          local F = nil
          local d = false
          for u, Y in ipairs(o:GetPlayers()) do
            if Y ~= N and (Y["Character"] and (t(Y) or Y["Character"]:HasTag("Killer"))) then
              local u = Y["Character"]
              local e = (u:GetAttribute("Veil") == true)
                or (u:GetAttribute("MorphedKiller") == "Veil")
                or (u:GetAttribute("RankedMorphedKiller") == "Veil")
                or (Y:GetAttribute("SelectedKiller") == "Veil")
                or (Y:GetAttribute("RoundKiller") == "Veil")
                or (Y:GetAttribute("RankedKiller") == "Veil")
                or (u:FindFirstChild("Spear") ~= nil)
                or (u:GetAttribute("spearmode") ~= nil)
              if e then
                local Y = j:FindFirstChild("HumanoidRootPart")
                local e = u:FindFirstChild("HumanoidRootPart")
                local S = (Y and (e and ((Y["Position"] - e["Position"]))["Magnitude"] <= 145))
                local f = (u:GetAttribute("spearmode") == true)
                  or (u:GetAttribute("VeilSpearCharging") == true)
                  or (u:GetAttribute("Aiming") == true)
                  or (u:GetAttribute("Charging") == true)
                  or (u:GetAttribute("SpearAim") == true)
                local y = false
                local V = false
                if S and not f then
                  local j = u:FindFirstChildOfClass("Humanoid")
                  local Y = j and j:FindFirstChildOfClass("Animator")
                  if Y then
                    for j, u in ipairs(Y:GetPlayingAnimationTracks()) do
                      local Y = ((u["Animation"] and u["Animation"]["Name"] or u["Name"] or "")):lower()
                      local F = (u["Animation"] and tostring(u["Animation"]["AnimationId"]) or "")
                      if
                        Y:find("charge")
                        or Y:find("power")
                        or Y:find("spearthrow")
                        or F:find("77303734522729")
                        or F:find("87436543050891")
                        or F:find("79809716042968")
                        or F:find("122765810542358")
                        or F:find("101443662521580")
                        or F:find("127622545856523")
                        or F:find("124191224140066")
                        or F:find("113533654376452")
                      then
                        y = true
                        break
                      elseif F:find("84404617799721") or F:find("129669521834246") then
                        V = true
                      end
                    end
                  end
                end
                local o = y or f or V
                if S and o then
                  F = u
                  d = y or f
                  break
                else
                  NF["chargeStart"][u] = nil
                end
              end
            end
          end
          NF["scanFlying"]()
          if F then
            NF["updateHL"](F, d)
            if d then
              if not NF["chargeStart"][F] then
                NF["chargeStart"][F] = u
              end
            else
              NF["chargeStart"][F] = nil
            end
            local Y = F:FindFirstChild("Head")
            local e = F:FindFirstChild("HumanoidRootPart")
            local f = Y and Y["Position"] or (e and (e["Position"] + Vector3["new"](0, 1.5, 0)))
            if f then
              local y = nil
              local V = F:GetAttribute("CamLook")
              if typeof(V) == "Vector3" and V["Magnitude"] > 0.01 then
                y = V["Unit"]
              elseif type(V) == "string" then
                local j, u, Y = V:match("([^,%s]+)[,%s]+([^,%s]+)[,%s]+([^,%s]+)")
                local F, d, e = tonumber(j), tonumber(u), tonumber(Y)
                if F and (d and e) then
                  local j = Vector3["new"](F, d, e)
                  if j["Magnitude"] > 0.01 then
                    y = j["Unit"]
                  end
                end
              end
              if not y then
                y = Y and Y["CFrame"]["LookVector"] or (e and e["CFrame"]["LookVector"])
              end
              if y then
                local Y = NF["chargeStart"][F] and (u - NF["chargeStart"][F]) or 1
                local e = d and math["clamp"](math["max"](0.4, Y) * 165, 66, 165) or 165
                local V = -98.1
                local A = f + (y * 3)
                local K = { A }
                local g = A
                local J = y * e
                local U = NF["rayParams"]
                if not U then
                  U = RaycastParams["new"]()
                  U["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
                  U["IgnoreWater"] = true
                  NF["rayParams"] = U
                end
                local n = { F, gc() }
                for j, u in ipairs(o:GetPlayers()) do
                  if u["Character"] then
                    table["insert"](n, u["Character"])
                  end
                end
                U["FilterDescendantsInstances"] = n
                local Z = 0.085
                for j = 1, 16, 1 do
                  local u = J + Vector3["new"](0, V * Z, 0)
                  local Y = (g + (J * Z)) + Vector3["new"](0, ((0.5 * V) * Z) * Z, 0)
                  local F = workspace:Raycast(g, Y - g, U)
                  if F then
                    local j = F["Instance"]
                    if
                      j
                      and (
                        j ~= workspace["Terrain"]
                        and (j["Name"] == "Plant" or (j["Transparency"] >= 0.05 and not j:HasTag("TrueInvis")))
                      )
                    then
                      table["insert"](n, j)
                      U["FilterDescendantsInstances"] = n
                      F = workspace:Raycast(g, Y - g, U)
                    end
                    if F then
                      table["insert"](K, F["Position"])
                      break
                    end
                  end
                  table["insert"](K, Y)
                  g = Y
                  J = u
                end
                local R = false
                local N = j:FindFirstChild("HumanoidRootPart")
                if N then
                  local j = N["Position"]
                  for u = 1, #K, 1 do
                    if ((K[u] - j))["Magnitude"] <= 6.5 then
                      R = true
                      break
                    end
                  end
                end
                local G = R and Color3["fromRGB"](255, 0, 45)
                  or (d and Color3["fromRGB"](255, 35, 35) or Color3["fromRGB"](255, 95, 55))
                local c = R and 0.42 or (d and 0.3 or 0.2)
                S(K, true, R, G, c, true)
                return
              end
            end
          else
            NF["hlCol"] = nil
            NF["updateHL"](nil, false)
          end
        else
          Oc()
        end
        S(nil, false)
        return
      end
      local F = (tostring(
        j:GetAttribute("MorphedKiller")
          or j:GetAttribute("RankedMorphedKiller")
          or N:GetAttribute("SelectedKiller")
          or ""
      )):lower()
      local d = (F:find("veil") ~= nil) or (j:GetAttribute("Spears") ~= nil) or (j:GetAttribute("spearmode") == true)
      if not d then
        KF = nil
        S(nil, false, false)
        return
      end
      local e = _G["_fAstSpearAimStartedAt"] or 0
      if fF and ((e > 0 and (tick() - e) > 8) or j:GetAttribute("Stunned") == true) then
        fF = false
        _G["_fAstSpearAimStartedAt"] = 0
      end
      local f = I["JukeCamKey"] and Enum["KeyCode"][I["JukeCamKey"]] or Enum["KeyCode"]["Q"]
      local y = (j:GetAttribute("spearmode") == true)
      local V = y
        or (f and K:IsKeyDown(f))
        or K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton2"])
        or K:IsKeyDown(Enum["KeyCode"]["C"])
        or (j:GetAttribute("Aiming") == true)
        or (j:GetAttribute("Charging") == true)
        or (j:GetAttribute("SpearAim") == true)
        or (fF == true)
      if V then
        _G["_fAstLastVeilAimAt"] = tick()
      end
      if
        (I["VeilSpearTrajectory"] or I["VeilSpearAimbot"] or I["VeilSpearSilentAim"])
        and (V or (tick() - (_G["_fAstLastVeilAimAt"] or 0)) <= 3.5)
      then
        local j = tick()
        if j - (_G["_fAstMySpearAuraScanAt"] or 0) >= 0.18 then
          _G["_fAstMySpearAuraScanAt"] = j
          for j, u in ipairs(workspace:GetChildren()) do
            if
              u:IsA("Model")
              and (
                u:GetAttribute("VeilSpearPhase") == "flight"
                or u["Name"] == "Spear"
                or u["Name"] == "Spearprojectile"
              )
            then
              if not u:FindFirstChild("fAst_MySpearAuraHL") then
                local j = Instance["new"]("Highlight")
                j["Name"] = "fAst_MySpearAuraHL"
                j["DepthMode"] = Enum["HighlightDepthMode"]["AlwaysOnTop"]
                j["FillColor"] = Color3["fromRGB"](0, 240, 255)
                j["OutlineColor"] = Color3["fromRGB"](220, 255, 255)
                j["FillTransparency"] = 0.2
                j["OutlineTransparency"] = 0
                j["Adornee"] = u
                j["Parent"] = u
                local Y = u["PrimaryPart"] or u:FindFirstChildWhichIsA("BasePart", true)
                if Y then
                  local j = Instance["new"]("Attachment")
                  j["Name"] = "fAst_SpearCore0"
                  j["Position"] = Vector3["new"](0, 0.14, 0)
                  j["Parent"] = Y
                  local u = Instance["new"]("Attachment")
                  u["Name"] = "fAst_SpearCore1"
                  u["Position"] = Vector3["new"](0, -0.14, 0)
                  u["Parent"] = Y
                  local F = Instance["new"]("Trail")
                  F["Name"] = "fAst_MySpearTrailCore"
                  F["Attachment0"] = j
                  F["Attachment1"] = u
                  F["Color"] = ColorSequence["new"]({
                    ColorSequenceKeypoint["new"](0, Color3["fromRGB"](255, 255, 255)),
                    ColorSequenceKeypoint["new"](1, Color3["fromRGB"](110, 255, 240)),
                  })
                  F["Transparency"] =
                    NumberSequence["new"]({ NumberSequenceKeypoint["new"](0, 0), NumberSequenceKeypoint["new"](1, 1) })
                  F["WidthScale"] =
                    NumberSequence["new"]({ NumberSequenceKeypoint["new"](0, 1), NumberSequenceKeypoint["new"](1, 0) })
                  F["Lifetime"] = 0.25
                  F["MinLength"] = 0.04
                  F["LightEmission"] = 1
                  F["FaceCamera"] = true
                  F["Parent"] = Y
                  local d = Instance["new"]("Attachment")
                  d["Name"] = "fAst_SpearAtt0"
                  d["Position"] = Vector3["new"](0, 0.45, 0)
                  d["Parent"] = Y
                  local e = Instance["new"]("Attachment")
                  e["Name"] = "fAst_SpearAtt1"
                  e["Position"] = Vector3["new"](0, -0.45, 0)
                  e["Parent"] = Y
                  local S = Instance["new"]("Trail")
                  S["Name"] = "fAst_MySpearTrail"
                  S["Attachment0"] = d
                  S["Attachment1"] = e
                  S["Color"] = ColorSequence["new"]({
                    ColorSequenceKeypoint["new"](0, Color3["fromRGB"](0, 255, 215)),
                    ColorSequenceKeypoint["new"](0.35, Color3["fromRGB"](50, 140, 255)),
                    ColorSequenceKeypoint["new"](0.7, Color3["fromRGB"](175, 70, 255)),
                    ColorSequenceKeypoint["new"](1, Color3["fromRGB"](255, 65, 175)),
                  })
                  S["Transparency"] = NumberSequence["new"]({
                    NumberSequenceKeypoint["new"](0, 0.05),
                    NumberSequenceKeypoint["new"](0.65, 0.35),
                    NumberSequenceKeypoint["new"](1, 1),
                  })
                  S["WidthScale"] = NumberSequence["new"]({
                    NumberSequenceKeypoint["new"](0, 1.9),
                    NumberSequenceKeypoint["new"](1, 0),
                  })
                  S["Lifetime"] = 0.55
                  S["MinLength"] = 0.04
                  S["LightEmission"] = 1
                  S["FaceCamera"] = true
                  S["Parent"] = Y
                  local f = Instance["new"]("ParticleEmitter")
                  f["Name"] = "fAst_MySpearSparks"
                  f["Color"] = ColorSequence["new"]({
                    ColorSequenceKeypoint["new"](0, Color3["fromRGB"](120, 255, 245)),
                    ColorSequenceKeypoint["new"](0.5, Color3["fromRGB"](80, 165, 255)),
                    ColorSequenceKeypoint["new"](1, Color3["fromRGB"](210, 90, 255)),
                  })
                  f["Size"] = NumberSequence["new"]({
                    NumberSequenceKeypoint["new"](0, 0.35),
                    NumberSequenceKeypoint["new"](1, 0),
                  })
                  f["Transparency"] = NumberSequence["new"]({
                    NumberSequenceKeypoint["new"](0, 0.1),
                    NumberSequenceKeypoint["new"](1, 1),
                  })
                  f["Lifetime"] = NumberRange["new"](0.2, 0.45)
                  f["Rate"] = 55
                  f["Speed"] = NumberRange["new"](1, 3)
                  f["SpreadAngle"] = Vector2["new"](35, 35)
                  f["LightEmission"] = 1
                  f["Parent"] = Y
                  local y = Instance["new"]("PointLight")
                  y["Name"] = "fAst_MySpearLight"
                  y["Color"] = Color3["fromRGB"](40, 230, 255)
                  y["Range"] = 18
                  y["Brightness"] = 3.2
                  y["Parent"] = Y
                end
              end
            end
          end
        end
      end
      if not V then
        KF = nil
        S(nil, false)
        return
      end
      local A = workspace["CurrentCamera"]
      if not A then
        return
      end
      local g = A["CFrame"]["Position"]
      local J = (fF and e > 0) and math["clamp"](math["max"](0.4, tick() - e) * 165, 66, 165) or 165
      local U = -98.1
      local n = I["VeilSpearSilentAim"] and not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("VeilSpearSilentAim"))
      local Z = I["VeilSpearAimbot"] and not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("VeilSpearAimbot"))
      local R = RF(320, false, J)
      local G = R or (n and RF(320, true, J) or nil)
      if n and (not _G["_fAstSpearNcHooked"] and _G["_fAstSpearProxyHookedChar"] ~= j) then
        local u = _G["_fAstSpearProxyTries"]
        local Y = (u and u[j]) or 0
        local F = tick()
        if Y < 2 and (not _G["_fAstSpearProxyBusy"] and (F - (_G["_fAstSpearProxyRetryAt"] or 0)) >= 8) then
          _G["_fAstSpearProxyRetryAt"] = F
          if type(_G["_fAstInstallSpearProxy"]) == "function" then
            _G["_fAstSpearProxyBusy"] = true
            task["spawn"](function()
              pcall(_G["_fAstInstallSpearProxy"])
              _G["_fAstSpearProxyBusy"] = false
            end)
          end
        end
      end
      if G and (G["root"] and ((Z or n) and G["distance"] >= 3)) then
        KF = G
        if Z then
          local j = K:GetMouseDelta()
          local u = (j["Magnitude"] > 7)
          if
            R
            and (R["root"] and (not u and (A["CameraType"] == Enum["CameraType"]["Custom"] and type(UF) == "function")))
          then
            local j, u = pcall(UF, g, A["CFrame"]["LookVector"], J, R)
            if j and (typeof(u) == "Vector3" and (u["Magnitude"] > 0.01 and u == u)) then
              local j = g + u["Unit"] * 50
              A["CFrame"] = A["CFrame"]:Lerp(CFrame["lookAt"](g, j), 0.16)
            end
          end
        end
      end
      if I["VeilSpearTrajectory"] then
        local u = A["CFrame"]["LookVector"]
        local Y = false
        if n and (G and (G["root"] and type(UF) == "function")) then
          local j, F = pcall(UF, g, u, J, G)
          if j and (typeof(F) == "Vector3" and F["Magnitude"] > 0.01) then
            u = F
            Y = true
          end
        end
        local F = g + (u * 3)
        local d = { F }
        local e = F
        local f = u * J
        local y = ZF
        y["FilterDescendantsInstances"] = { j, gc() }
        local V = 0.06
        for j = 1, 20, 1 do
          local u = f + Vector3["new"](0, U * V, 0)
          local Y = (e + (f * V)) + Vector3["new"](0, ((0.5 * U) * V) * V, 0)
          local F = workspace:Raycast(e, Y - e, y)
          if F then
            table["insert"](d, F["Position"])
            break
          end
          table["insert"](d, Y)
          e = Y
          f = u
        end
        S(d, true, Y)
      else
        S(nil, false, false)
      end
    end
  end
  local function bc(j)
    if not j then
      return nil
    end
    local u = j:FindFirstChild("Flashlight")
    if not u then
      for j, Y in ipairs(j:GetChildren()) do
        local F = Y["Name"]:lower()
        if F:find("flash") or Y:GetAttribute("remaining") ~= nil or Y:GetAttribute("BeamStyle") ~= nil then
          u = Y
          break
        end
      end
    end
    if not u then
      return nil
    end
    local Y = nil
    local F = u:FindFirstChild("Right Arm")
    if F then
      Y = F:FindFirstChild("Flashlight")
    end
    if not Y then
      for j, u in ipairs(u:GetDescendants()) do
        if u:GetAttribute("remaining") ~= nil then
          Y = u
          break
        end
      end
    end
    local d = Y or u
    local e = d:FindFirstChild("light") or u:FindFirstChild("light", true)
    local S = e and e:FindFirstChildOfClass("SpotLight") or u:FindFirstChildOfClass("SpotLight")
    return { ["root"] = u, ["part"] = d, ["light"] = e, ["spot"] = S }
  end
  local function kc(j)
    local u = bc(j)
    return u and u["root"] or nil
  end
  local mc = false
  local function tc()
    if not I["JukeCamLock"] then
      return false
    end
    if mc then
      return true
    end
    if K["TouchEnabled"] and not K["KeyboardEnabled"] then
      return true
    end
    local j = I["JukeCamKey"] or "Q"
    if (j == "MouseButton2" or j == "RMB") and K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton2"]) then
      return true
    elseif (j == "MouseButton3" or j == "MMB") and K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton3"]) then
      return true
    elseif Enum["KeyCode"][j] and K:IsKeyDown(Enum["KeyCode"][j]) then
      return true
    end
    if K:IsKeyDown(Enum["KeyCode"]["Q"]) then
      return true
    end
    return false
  end
  local zc
  do
    local j = nil
    local u = 0
    local Y = 0
    local F = 0
    local function d(j)
      return math["atan2"](math["sin"](j), math["cos"](j))
    end
    local function e()
      local j = N and N:GetAttribute("kb_item")
      if type(j) == "string" and j ~= "" then
        if j == "MouseButton1" then
          return K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton1"])
        elseif j == "MouseButton2" then
          return K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton2"])
        elseif j == "MouseButton3" then
          return K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton3"])
        elseif Enum["KeyCode"][j] then
          return K:IsKeyDown(Enum["KeyCode"][j])
        end
      end
      return K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton2"])
    end
    zc = function()
      if not I["FlashlightLock"] then
        j = nil
        Y = 0
        F = 0
        return
      end
      if t(N) then
        j = nil
        return
      end
      local S = N["Character"]
      if not S then
        j = nil
        return
      end
      local f = S:FindFirstChild("Humanoid")
      if not f or f["Health"] <= 1 then
        j = nil
        return
      end
      if
        S:GetAttribute("Knocked") == true
        or S:GetAttribute("IsCarried") == true
        or S:GetAttribute("IsHooked") == true
        or S:GetAttribute("Trapped") == true
        or N:GetAttribute("IsDead") == true
      then
        j = nil
        return
      end
      if
        Ec(S)
        and (K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton2"]) or N:GetAttribute("TofAimZoom") == true)
      then
        j = nil
        return
      end
      local y = bc(S)
      if not y then
        j = nil
        return
      end
      local V = y["part"]:GetAttribute("remaining")
      if V == nil then
        V = y["root"]:GetAttribute("remaining")
      end
      if V ~= nil and V <= 0 then
        j = nil
        return
      end
      local A = false
      if y["spot"] and y["spot"]["Enabled"] then
        A = true
      elseif y["light"] then
        for j, u in ipairs(y["light"]:GetChildren()) do
          if (u:IsA("Light") or u:IsA("Beam")) and u["Enabled"] then
            A = true
            break
          end
        end
      else
        for j, u in ipairs(y["root"]:QueryDescendants("Light, Beam")) do
          if (u:IsA("Light") or u:IsA("Beam")) and u["Enabled"] then
            A = true
            break
          end
        end
      end
      local g = e()
      local U = f["MaxHealth"] > 0 and (f["Health"] < f["MaxHealth"] * 0.5)
      local n = A or (g and not U) or (S:GetAttribute("Aiming") == true) or (eF == true)
      if not n then
        j = nil
        Y = 0
        F = 0
        return
      end
      local Z = S:FindFirstChild("HumanoidRootPart")
      if not Z then
        j = nil
        return
      end
      local R = workspace["CurrentCamera"]
      if not R then
        j = nil
        return
      end
      local G = nil
      local c = 150
      for j, u in ipairs(o:GetPlayers()) do
        if u ~= N and (t(u) and u["Character"]) then
          local j = u["Character"]
          local Y = j:FindFirstChild("Humanoid")
          if (not Y or Y["Health"] > 0) and j:GetAttribute("Knocked") ~= true then
            local u = j:FindFirstChild("Head") or j:FindFirstChild("HumanoidRootPart")
            if u and u:IsA("BasePart") then
              local j = ((Z["Position"] - u["Position"]))["Magnitude"]
              if j < c then
                c = j
                G = u
              end
            end
          end
        end
      end
      if not G then
        j = nil
        return
      end
      local D = G:FindFirstChild("FaceCenterAttachment")
      local x = (D and D:IsA("Attachment")) and D["WorldPosition"] or (G["Position"] + Vector3["new"](0, 0.08, 0))
      local s = G["AssemblyLinearVelocity"] or Vector3["zero"]
      local L = Vector3["new"](s["X"], 0, s["Z"])
      if L["Magnitude"] > 0.5 and L["Magnitude"] < 35 then
        x = x + L * 0.075
      end
      local h = (y["light"] and y["light"]:IsA("BasePart")) and y["light"]:FindFirstChild("Lens") or nil
      local W = (h and h:IsA("Attachment")) and h["WorldPosition"]
        or ((y["light"] and y["light"]:IsA("BasePart")) and y["light"]["Position"])
        or ((Z["Position"] + Z["CFrame"]["RightVector"] * 1.4) + Vector3["new"](0, 1.1, 0))
      local v = x - W
      if v["Magnitude"] < 0.1 then
        return
      end
      local E = v["Unit"]
      local X = os["clock"]()
      local O = (u > 0) and math["clamp"](X - u, 0.001, 0.1) or 0.016
      u = X
      if A and (y["light"] and y["light"]:IsA("BasePart")) then
        local j = y["light"]["CFrame"]["LookVector"]
        local u = Z["CFrame"]["LookVector"]
        local e = Vector3["new"](j["X"], 0, j["Z"])
        local S = Vector3["new"](u["X"], 0, u["Z"])
        if e["Magnitude"] > 0.05 and S["Magnitude"] > 0.05 then
          local j = math["atan2"](-e["X"], -e["Z"])
          local u = math["atan2"](-S["X"], -S["Z"])
          local F = math["clamp"](d(j - u), -math["rad"](30), math["rad"](30))
          Y = Y + (F - Y) * (1 - math["exp"](-15 * O))
        end
        local f = math["asin"](math["clamp"](j["Y"], -0.98, 0.98))
        local V = math["asin"](math["clamp"](R["CFrame"]["LookVector"]["Y"], -0.98, 0.98))
        local o = math["clamp"](f - V, -math["rad"](22), math["rad"](22))
        F = F + (o - F) * (1 - math["exp"](-6 * O))
      end
      local q = math["atan2"](-E["X"], -E["Z"])
      local b = math["asin"](math["clamp"](E["Y"], -0.98, 0.98))
      local k = q - Y
      local m = math["clamp"](b - F, -1.04, 1.3)
      local z = math["cos"](m)
      local l = (Vector3["new"](-math["sin"](k) * z, math["sin"](m), -math["cos"](k) * z))["Unit"]
      if not j then
        j = R["CFrame"]["LookVector"]
      end
      local r = 1 - math["exp"](-42 * O)
      local w = j:Lerp(l, r)
      if w["Magnitude"] > 0.001 then
        j = w["Unit"]
      else
        j = l
      end
      local Q = Vector3["new"](j["X"], 0, j["Z"])
      if Q["Magnitude"] > 0.01 then
        local j = Q["Unit"]
        if not PF then
          pcall(function()
            local j = J:FindFirstChild("Modules")
            local u = j and j:FindFirstChild("Survivors")
            local Y = u and u:FindFirstChild("SurvivorFacing")
            if Y then
              PF = require(Y)
            end
          end)
        end
        if PF and PF["request"] then
          pcall(function()
            PF["request"](Z, j)
          end)
        end
      end
      local p = R["CFrame"]["Position"]
      R["CFrame"] = CFrame["lookAt"](p, p + j)
    end
  end
  local lc = {}
  local rc = {}
  local wc = nil
  local Qc = nil
  local pc, Hc, Tc, ac
  do
    (function()
      local j = 0
      local u = 0
      local Y = false
      local F = 14.5
      local d = 8.6
      local e = {
        ["74968262036854"] = true,
        ["82666958311998"] = true,
        ["106987488279654"] = true,
        ["83333467665074"] = true,
        ["81642897917718"] = true,
        ["113691709436161"] = true,
        ["109162624866997"] = true,
        ["101636125032002"] = true,
        ["77081789642514"] = true,
        ["121216847022485"] = true,
        ["75618342544502"] = true,
        ["79310600168078"] = true,
        ["81963230963908"] = true,
        ["80411309607666"] = true,
        ["133963973694098"] = true,
        ["95934119190708"] = true,
        ["111920872708571"] = true,
        ["138720291317243"] = true,
        ["130593238885843"] = true,
        ["106871536134254"] = true,
      }
      local S = {
        ["127417297154354"] = true,
        ["93902163029544"] = true,
        ["84926129581106"] = true,
        ["113255068724446"] = true,
        ["117042998468241"] = true,
        ["129918027564423"] = true,
        ["135002183282873"] = true,
        ["105374834496520"] = true,
        ["115244153053858"] = true,
        ["129626174716003"] = true,
        ["125430111937587"] = true,
      }
      local f = {
        ["104540716539347"] = true,
        ["81877269249538"] = true,
        ["72040251463655"] = true,
        ["132475036202731"] = true,
        ["134450878841800"] = true,
        ["110719912556676"] = true,
        ["93916891177609"] = true,
        ["121332705762895"] = true,
        ["111799506306582"] = true,
        ["124523170794306"] = true,
        ["113567188990502"] = true,
        ["139621694019802"] = true,
        ["78196404793645"] = true,
        ["132493859298130"] = true,
        ["73426590603915"] = true,
        ["136820376940910"] = true,
        ["111092602501258"] = true,
        ["75613723058031"] = true,
        ["97354662952727"] = true,
        ["104895412089202"] = true,
        ["81198376178242"] = true,
        ["92879219832515"] = true,
        ["111387253672755"] = true,
        ["127657662249554"] = true,
        ["135181748009911"] = true,
        ["77647134875637"] = true,
        ["98704572602731"] = true,
        ["72346764885778"] = true,
        ["70835133748914"] = true,
        ["128740017848860"] = true,
        ["121108316060822"] = true,
        ["79390410596403"] = true,
        ["99210996402874"] = true,
        ["75857500533792"] = true,
        ["71008020992570"] = true,
        ["88834412529932"] = true,
        ["114434795600925"] = true,
        ["138852510462460"] = true,
        ["136395086944372"] = true,
        ["140115024869914"] = true,
        ["132260585026028"] = true,
        ["113398768482366"] = true,
        ["81027472539794"] = true,
        ["103418487701964"] = true,
        ["134871148736471"] = true,
        ["109608977846075"] = true,
        ["106941340933114"] = true,
        ["120400369811459"] = true,
        ["74430193355235"] = true,
        ["112166042383605"] = true,
        ["100092272524635"] = true,
        ["129669521834246"] = true,
        ["71001061734896"] = true,
        ["77303734522729"] = true,
        ["87436543050891"] = true,
        ["79809716042968"] = true,
        ["122765810542358"] = true,
        ["101443662521580"] = true,
        ["127622545856523"] = true,
        ["84404617799721"] = true,
        ["78832148235473"] = true,
        ["105162876518243"] = true,
        ["81499468767530"] = true,
        ["128521136004279"] = true,
        ["117070354890871"] = true,
        ["109402730355822"] = true,
        ["79935565590141"] = true,
        ["117187218825161"] = true,
        ["92362656727126"] = true,
        ["130012819736632"] = true,
        ["102055678391920"] = true,
        ["133881825716964"] = true,
        ["136365031119137"] = true,
        ["85030641905220"] = true,
        ["121637008812444"] = true,
        ["137795837089724"] = true,
        ["73923929500477"] = true,
        ["92115952589709"] = true,
        ["96839438835309"] = true,
      }
      task["spawn"](function()
        pcall(function()
          local j = J:FindFirstChild("Modules") and J["Modules"]:FindFirstChild("Killers")
          local u = j and j:FindFirstChild("SwingVisuals")
          if u and u:IsA("ModuleScript") then
            local j = require(u)
            if type(j) == "table" and (type(j["attach"]) == "function" and not j["_fAstParryHooked"]) then
              j["_fAstParryHooked"] = true
              local u = j["attach"]
              j["attach"] = function(j, Y, ...)
                if type(Y) == "table" and type(Y["animations"]) == "table" then
                  for j in pairs(Y["animations"]) do
                    local u = (tostring(j)):match("%d+")
                    if u and not f[u] then
                      lc[u] = true
                    end
                  end
                end
                return u(j, Y, ...)
              end
            end
          end
          local Y = J:FindFirstChild("Killers") and J["Killers"]:FindFirstChild("Moves")
          if Y and Y:IsA("ModuleScript") then
            local j, u = pcall(require, Y)
            if j and type(u) == "table" then
              for j, u in pairs(u) do
                if type(u) == "table" then
                  for j, u in pairs(u) do
                    local Y = (tostring(u)):match("%d+")
                    if Y then
                      f[Y] = true
                    end
                  end
                end
              end
            end
          end
        end)
      end)
      local y = setmetatable({}, { ["__mode"] = "k" })
      local function V(j)
        if not j then
          return
        end
        local u = j:FindFirstChild("Animations")
        if not u or not u:IsA("ModuleScript") or y[u] then
          return
        end
        y[u] = true
        pcall(function()
          local j, Y = pcall(require, u)
          if not j or type(Y) ~= "table" then
            return
          end
          local function F(j)
            if type(j) ~= "table" then
              return
            end
            for j, u in pairs(j) do
              if type(u) == "string" then
                local Y = u:match("%d+")
                if Y then
                  local u = (tostring(j)):lower()
                  if
                    u:find("lungehold", 1, true)
                    or u:find("hold", 1, true)
                    or u:find("wipe", 1, true)
                    or u:find("stun", 1, true)
                    or u:find("wallhit", 1, true)
                    or u:find("vault", 1, true)
                    or u:find("break", 1, true)
                    or u:find("pick", 1, true)
                    or u:find("carry", 1, true)
                    or u:find("drop", 1, true)
                    or u:find("hook", 1, true)
                    or u:find("move", 1, true)
                    or u:find("ability", 1, true)
                    or u:find("power", 1, true)
                    or u:find("charge", 1, true)
                    or u:find("frenzy", 1, true)
                    or u:find("spear", 1, true)
                    or u:find("throw", 1, true)
                    or u:find("aim", 1, true)
                    or u:find("flask", 1, true)
                    or u:find("idle", 1, true)
                    or u:find("walk", 1, true)
                    or u:find("run", 1, true)
                    or u:find("done", 1, true)
                  then
                    f[Y] = true
                    lc[Y] = nil
                  elseif
                    (
                      u:sub(1, 6) == "attack"
                      or u:find("swing", 1, true)
                      or u:find("slash", 1, true)
                      or u:find("stab", 1, true)
                      or u:find("strike", 1, true)
                      or u:find("melee", 1, true)
                      or u:find("cane", 1, true)
                    ) and (not u:find("vm", 1, true) and (Y ~= "100014992013740" and not f[Y]))
                  then
                    lc[Y] = true
                  end
                end
              end
            end
          end
          F(Y["animations"])
        end)
      end
      local K = nil
      local g = 0
      local U = setmetatable({}, { ["__mode"] = "k" })
      local n = setmetatable({}, { ["__mode"] = "k" })
      local Z = setmetatable({}, { ["__mode"] = "k" })
      local G = setmetatable({}, { ["__mode"] = "k" })
      local D = nil
      local x = nil
      local s = 0
      local function L()
        s = s + 1
        if D then
          pcall(function()
            D:Disconnect()
          end)
          D = nil
        end
        if x then
          pcall(function()
            x:Disconnect()
          end)
          x = nil
        end
      end
      local function h(j, u, Y, F, d, e, S, f)
        if not u or not u["Parent"] then
          return
        end
        local y = F and Vector3["new"](F["X"], 0, F["Z"]) or Vector3["zero"]
        if y["Magnitude"] < 0.01 then
          return
        end
        local V = y["Unit"]
        L()
        s = s + 1
        local o = s
        local K = tick()
        local g = math["clamp"](S or 0.72, 0.35, 0.85)
        _G["_fAstParryActiveUntil"] = K + g
        local U = (j and j:GetAttribute("ParryLands")) or 0
        local n = (Y and Y["Parent"]) and Y["Health"] or 100
        if Y and Y["Parent"] then
          Y["AutoRotate"] = false
        end
        if not PF then
          pcall(function()
            local j = J:FindFirstChild("Modules")
            local u = j and j:FindFirstChild("Survivors")
            local Y = u and u:FindFirstChild("SurvivorFacing")
            if Y then
              PF = require(Y)
            end
          end)
        end
        local function Z()
          if not u or not u["Parent"] then
            return false
          end
          local j = V
          local Y = (d and (d["Parent"] and d)) or _G["_fAstParryTargetRoot"]
          if Y and Y["Parent"] then
            local F = Y["Position"] - u["Position"]
            local d = Vector3["new"](F["X"], 0, F["Z"])
            if d["Magnitude"] > 0.1 then
              j = d["Unit"]
              V = j
            end
          end
          if PF and PF["request"] then
            pcall(PF["request"], u, j)
          end
          local F = u["CFrame"]["LookVector"]
          local e = Vector3["new"](F["X"], 0, F["Z"])
          if e["Magnitude"] < 0.01 or e["Unit"]:Dot(j) < 0.9985 then
            local Y = CFrame["lookAt"](u["Position"], u["Position"] + j)
            if f then
              u["CFrame"] = u["CFrame"]:Lerp(Y, 0.45)
            else
              u["CFrame"] = Y
            end
          end
          return true
        end
        Z()
        local function G(F, d, S)
          if s ~= o then
            return
          end
          L()
          _G["_fAstParryActiveUntil"] = 0
          if (F or d) and (e and (u and u["Parent"])) then
            pcall(function()
              if e["parryTrack"] and e["parryTrack"]["IsPlaying"] then
                e["parryTrack"]:Stop(0.1)
              end
              if e["slow"] and e["slow"]["Fire"] then
                e["slow"]:Fire(1, 0)
              end
              R:RemoveTag(u, "doing action")
            end)
          end
          if Y and (Y["Parent"] and not S) then
            local u = j or N["Character"]
            local F = u and u:FindFirstChild("CheckInterractable")
            local d = F and (F:GetAttribute("isVaulting") == true or F:GetAttribute("isSliding") == true)
            if not d then
              Y["AutoRotate"] = true
            end
          end
        end
        local function c()
          if s ~= o then
            return
          end
          local F = tick() - K
          local d = j or N["Character"]
          local S = d and ((d:GetAttribute("ParryLands") or 0) > U)
          local f = Y and (Y["Parent"] and (Y["Health"] < n - 0.5))
          local y = d
            and (
              d:GetAttribute("Knocked") == true
              or d:GetAttribute("IsCarried") == true
              or d:GetAttribute("IsHooked") == true
            )
          local V = e and (e["parryTrack"] and e["parryTrack"]["IsPlaying"])
          local A = e and e["isParryResolving"] == true
          local J = not S
            and ((not f) and ((not y) and ((F < 0.28) or V or A or (d and d:GetAttribute("Parrying") == true))))
          if F < g and (J and (u and u["Parent"])) then
            if Y and (Y["Parent"] and Y["AutoRotate"]) then
              Y["AutoRotate"] = false
            end
            Z()
          else
            G(f, S, y)
          end
        end
        x = A["Heartbeat"]:Connect(c)
      end
      local W = {
        ["onNew"] = function(j)
          if type(j) == "table" and rawget(j, "parryEvent") then
            K = j
          end
        end,
        ["onCanUse"] = function(j)
          if type(j) == "table" and rawget(j, "parryEvent") then
            K = j
          end
        end,
        ["onFaceLook"] = function(j, u, ...)
          local Y = _G["_fAstParryForceDir"]
          if
            Y
            and (
              (tick() - (_G["_fAstParryForceAt"] or 0)) <= 0.45 and (u and (u["rootPart"] and u["rootPart"]["Parent"]))
            )
          then
            local j = Vector3["new"](Y["X"], 0, Y["Z"])
            if j["Magnitude"] > 0.01 then
              u["faceToken"] = (u["faceToken"] or 0) + 1
              if u["faceTween"] then
                pcall(function()
                  u["faceTween"]:Cancel()
                end)
                u["faceTween"] = nil
              end
              h(
                u["character"] or N["Character"],
                u["rootPart"],
                u["humanoid"],
                j["Unit"],
                _G["_fAstParryTargetRoot"],
                u,
                math["clamp"](u["lockDuration"] or 0.72, 0.45, 0.85),
                false
              )
              return
            end
          end
          return j(u, ...)
        end,
        ["onParry"] = function(j, u, ...)
          g = tick()
          if type(u) == "table" and rawget(u, "parryEvent") then
            K = u
          end
          local Y = (type(u) == "table" and u["character"]) or N["Character"]
          local F = (type(u) == "table" and u["humanoid"]) or (Y and Y:FindFirstChildOfClass("Humanoid"))
          local d = (type(u) == "table" and u["rootPart"]) or (Y and Y:FindFirstChild("HumanoidRootPart"))
          local e = _G["_fAstParryForceDir"]
          local S = e and (tick() - (_G["_fAstParryForceAt"] or 0)) <= 0.45
          if S and (d and d["Parent"]) then
            local j = Vector3["new"](e["X"], 0, e["Z"])
            if j["Magnitude"] > 0.01 then
              local u = j["Unit"]
              if F and F["Parent"] then
                F["AutoRotate"] = false
              end
              if PF and PF["request"] then
                pcall(PF["request"], d, u)
              end
              d["CFrame"] = CFrame["lookAt"](d["Position"], d["Position"] + u)
            end
          elseif
            F and (F["Parent"] and (Y and (not Y:GetAttribute("IsCarried") and not Y:GetAttribute("IsHooked"))))
          then
            F["AutoRotate"] = true
          end
          if I["ParryVFX"] and type(_G["_fAstSpawnParryVFX"]) == "function" then
            if Y == N["Character"] then
              task["defer"](pcall, _G["_fAstSpawnParryVFX"], Y, false)
            end
          end
          if type(u) == "table" then
            local j = u["cooldownToken"]
            task["delay"](1.6, function()
              if u and (u["isParryResolving"] == true and (not u["isParryOnCooldown"] and u["cooldownToken"] == j)) then
                u["isParryResolving"] = false
                if type(u["_refreshVisual"]) == "function" then
                  pcall(u["_refreshVisual"], u)
                end
              end
            end)
          end
          local f, y = pcall(j, u, ...)
          L()
          _G["_fAstParryActiveUntil"] = 0
          pcall(function()
            if Y and Y == N["Character"] then
              local j = Y:FindFirstChild("CheckInterractable")
              local u = Y:GetAttribute("IsCarried") == true
                or Y:GetAttribute("IsHooked") == true
                or Y:GetAttribute("Knocked") == true
                or (j and (j:GetAttribute("isVaulting") == true or j:GetAttribute("isSliding") == true))
              if not u then
                if F and F["Parent"] then
                  F["AutoRotate"] = true
                end
                if d and (d["Parent"] and R:HasTag(d, "doing action")) then
                  R:RemoveTag(d, "doing action")
                end
                if Y:GetAttribute("overridelookscript") == true then
                  Y:SetAttribute("overridelookscript", false)
                end
              end
            end
          end)
          if not f then
            error(y)
          end
          return y
        end,
      }
      _G["_fAstParryHookBridge"] = W
      local v = false
      local function E()
        if v then
          return
        end
        v = true
        pcall(function()
          local j = J:FindFirstChild("Modules")
          local u = j and j:FindFirstChild("Items")
          local Y = u and u:FindFirstChild("ParryingDagger")
          local F = Y and Y:FindFirstChild("ParryClient")
          if F then
            local j = require(F)
            if j and (type(j["new"]) == "function" and not j["_fAstParryBridgeInstalled"]) then
              j["_fAstParryBridgeInstalled"] = true
              j["_fAstParryNewHooked"] = true
              local u = j["new"]
              j["new"] = function(...)
                local j = u(...)
                local Y = _G["_fAstParryHookBridge"]
                if Y and Y["onNew"] then
                  pcall(Y["onNew"], j)
                end
                return j
              end
              if type(j["CanUse"]) == "function" then
                j["_fAstParryCanUseHooked"] = true
                local u = j["CanUse"]
                j["CanUse"] = function(j, ...)
                  local Y = _G["_fAstParryHookBridge"]
                  if Y and Y["onCanUse"] then
                    pcall(Y["onCanUse"], j)
                  end
                  return u(j, ...)
                end
              end
              if type(j["_faceLookDirection"]) == "function" then
                j["_fAstFaceHooked"] = true
                local u = j["_faceLookDirection"]
                j["_faceLookDirection"] = function(j, ...)
                  local Y = _G["_fAstParryHookBridge"]
                  if Y and Y["onFaceLook"] then
                    return Y["onFaceLook"](u, j, ...)
                  end
                  return u(j, ...)
                end
              end
              if type(j["Parry"]) == "function" then
                j["_fAstParryFnHooked"] = true
                local u = j["Parry"]
                j["Parry"] = function(j, ...)
                  local Y = _G["_fAstParryHookBridge"]
                  if Y and Y["onParry"] then
                    return Y["onParry"](u, j, ...)
                  end
                  return u(j, ...)
                end
              end
            end
          end
        end)
      end
      _G["_fAstEnsureParryClientHook"] = E
      if I["AutoParry"] then
        E()
      end
      local function X(j)
        if j then
          if j:FindFirstChild("Parrying Dagger") then
            return true
          end
          for j, u in ipairs(j:GetChildren()) do
            if u:IsA("Tool") then
              local j = u["Name"]:lower()
              if j:find("parry", 1, true) or j:find("dagger", 1, true) then
                return true
              end
            end
          end
        end
        local u = N and N:FindFirstChild("Backpack")
        if u then
          if u:FindFirstChild("Parrying Dagger") then
            return true
          end
          for j, u in ipairs(u:GetChildren()) do
            if u:IsA("Tool") then
              local j = u["Name"]:lower()
              if j:find("parry", 1, true) or j:find("dagger", 1, true) then
                return true
              end
            end
          end
        end
        return false
      end
      local function O()
        local j = N["Character"]
        if K and (K["tool"] and (K["tool"]["Parent"] and (not j or K["character"] == j))) then
          local u = K["tool"]
          if (j and u:IsDescendantOf(j)) or u:IsDescendantOf(N) then
            return K
          end
          K = nil
        elseif K and (j and K["character"] ~= j) then
          K = nil
        end
        if not j or t(N) or not X(j) then
          return nil
        end
        local u = tick()
        if _G["_fAstPcLookupChar"] ~= j then
          _G["_fAstPcLookupChar"] = j
          _G["_fAstPcLookupFails"] = 0
          _G["_fAstPcInputScanned"] = false
          _G["_fAstPcLookupAt"] = 0
        end
        if (u - (_G["_fAstPcLookupAt"] or 0)) < 0.15 then
          return nil
        end
        _G["_fAstPcLookupAt"] = u
        if j and (type(getconnections) == "function" and (debug and type(debug["getupvalues"]) == "function")) then
          pcall(function()
            local u = J:FindFirstChild("Remotes")
              and (
                J["Remotes"]:FindFirstChild("Items")
                and (
                  J["Remotes"]["Items"]:FindFirstChild("Parrying Dagger")
                  and J["Remotes"]["Items"]["Parrying Dagger"]:FindFirstChild("parryResult")
                )
              )
            if u and u:IsA("RemoteEvent") then
              for u, Y in ipairs(getconnections(u["OnClientEvent"])) do
                local F = Y["Function"]
                if F and (type(iscclosure) ~= "function" or not iscclosure(F)) then
                  local u, Y = pcall(debug["getupvalues"], F)
                  if u and type(Y) == "table" then
                    for u, Y in pairs(Y) do
                      if
                        type(Y) == "table"
                        and (
                          rawget(Y, "parryEvent")
                          and (
                            rawget(Y, "player") == N
                            and (Y["tool"] and (Y["tool"]["Parent"] and (not j or Y["character"] == j)))
                          )
                        )
                      then
                        K = Y
                        _G["_fAstPcLookupFails"] = 0
                        return
                      end
                    end
                  end
                end
              end
            end
          end)
          if K then
            return K
          end
        end
        return nil
      end
      task["spawn"](function()
        task["wait"](0.5)
        if not PF then
          pcall(function()
            local j = J:FindFirstChild("Modules")
            local u = j and j:FindFirstChild("Survivors")
            local Y = u and u:FindFirstChild("SurvivorFacing")
            if Y then
              PF = require(Y)
            end
          end)
        end
        pcall(O)
      end)
      local q = 0
      local b = nil
      local k = nil
      local m = false
      local function z(j)
        if K and (K["tool"] and K["tool"]["Parent"]) then
          local u = K["tool"]
          if j and u:IsDescendantOf(j) then
            return u, true
          elseif u:IsDescendantOf(N) then
            return u, false
          end
        end
        local u = tick()
        if b == j and (u - q) < 0.4 then
          if k and k["Parent"] then
            local B = (j ~= nil) and k:IsDescendantOf(j)
            if B or k:IsDescendantOf(N) then
              m = B
              return k, B
            end
          elseif not k then
            return nil, false
          end
        end
        q = u
        b = j
        k = nil
        m = false
        if j then
          local u = j:FindFirstChild("Parrying Dagger")
          if u then
            k, m = u, true
            return u, true
          end
          for j, u in ipairs(j:GetChildren()) do
            if u:IsA("Tool") then
              local j = u["Name"]:lower()
              if j:find("parry") or j:find("dagger") then
                k, m = u, true
                return u, true
              end
            end
          end
        end
        local Y = N:FindFirstChild("Backpack")
        if Y then
          local j = Y:FindFirstChild("Parrying Dagger")
          if j then
            k, m = j, false
            return j, false
          end
          for j, u in ipairs(Y:GetChildren()) do
            if u:IsA("Tool") then
              local j = u["Name"]:lower()
              if j:find("parry") or j:find("dagger") then
                k, m = u, false
                return u, false
              end
            end
          end
        end
        return nil, false
      end
      local l = 0.08
      local r = 0
      local function w()
        local j = tick()
        if (j - r) < 0.5 then
          return l
        end
        r = j
        local u = nil
        pcall(function()
          local j = game:GetService("Stats")
          local Y = j and j:FindFirstChild("Network")
          local F = Y and Y:FindFirstChild("ServerStatsItem")
          local d = F and F:FindFirstChild("Data Ping")
          if d then
            local j = d:GetValue()
            if type(j) == "number" and (j > 0 and j < 1000) then
              u = j / 1000
            end
          end
        end)
        pcall(function()
          if type(N["GetNetworkPing"]) == "function" then
            local j = N:GetNetworkPing()
            if type(j) == "number" and (j > 0 and j < 0.6) then
              local B = j * 2
              if not u or B > u then
                u = B
              end
            end
          end
        end)
        if u then
          l = math["clamp"](u, 0.02, 0.6)
        end
        return l
      end
      local Q = nil
      local p = 0
      local function H()
        local function j(j)
          if not j or not j["Parent"] then
            return false
          end
          local u = j["Parent"]
          if u:IsA("GuiObject") then
            if not u["Visible"] then
              return false
            end
            if u["BackgroundTransparency"] >= 0.99 and (not u:IsA("ImageLabel") or u["ImageTransparency"] >= 0.99) then
              return false
            end
          end
          if j["Enabled"] == false then
            return false
          end
          local Y = j["Offset"]["Y"]
          return Y > 0.28 and Y <= 0.85
        end
        if Q and Q["Parent"] then
          return j(Q)
        end
        local u = tick()
        if (u - p) < 1.5 then
          return false
        end
        p = u
        Q = nil
        local Y = N:FindFirstChild("PlayerGui")
        if not Y then
          return false
        end
        local F = Y:FindFirstChild("Survivor") or Y:FindFirstChild("Survivor-con")
        local d = F and F:FindFirstChild("Gen", true)
        local e = d and d:FindFirstChild("ItemFrame")
        local S = e and e:FindFirstChild("Bar", true)
        local f = S and S:FindFirstChild("UIGradient")
        if f then
          Q = f
          return j(f)
        end
        local y = Y:FindFirstChild("Survivor-mob")
        local V = y and y:FindFirstChild("Controls")
        local o = V and (V:FindFirstChild("Gui-mob") or V:FindFirstChild("ItemFrame"))
        local A = o and o:FindFirstChild("Bar", true)
        local K = A and A:FindFirstChildOfClass("UIGradient")
        if K then
          Q = K
          return j(K)
        end
        return false
      end
      local function T()
        local F = N["Character"]
        if not F then
          return false
        end
        local d = F:FindFirstChildOfClass("Humanoid")
        if
          not d
          or d["Health"] <= 1
          or (d["MaxHealth"] > 0 and d["Health"] < d["MaxHealth"] * 0.5)
          or F:GetAttribute("Knocked") == true
          or F:GetAttribute("IsCarried") == true
          or F:GetAttribute("IsHooked") == true
          or F:GetAttribute("Trapped") == true
          or F:GetAttribute("Dying") == true
          or N:GetAttribute("IsDead") == true
          or R:HasTag(F, "Silenced")
        then
          return false
        end
        local e = F:FindFirstChild("CheckInterractable")
        if e then
          if
            e:GetAttribute("isVaulting")
            or e:GetAttribute("isSliding")
            or e:GetAttribute("isDroppingPallet")
            or e:GetAttribute("isRepairing")
            or e:GetAttribute("isHealing")
            or e:GetAttribute("isUnhooking")
            or e:GetAttribute("isExiting")
          then
            return false
          end
        end
        local S = F:FindFirstChild("HumanoidRootPart")
        if S and R:HasTag(S, "doing action") then
          return false
        end
        if tick() - j < 0.45 then
          return false
        end
        local f, y = z(F)
        local V = (f ~= nil) or (N:GetAttribute("EquippedItem") == "Parrying Dagger")
        if not V then
          return false
        end
        if
          F:GetAttribute("ParryCooldown") == true
          or F:GetAttribute("Parrying") == true
          or F:GetAttribute("Parry") == true
        then
          return false
        end
        if F:GetAttribute("ParryCooldown") == false and (u > 0 and tick() >= (j + 1.5)) then
          u = 0
        end
        local o = O()
        if o then
          if o["isSilenced"] or o["isParryOnCooldown"] or o["isParryResolving"] then
            return false
          end
          if y and type(o["CanUse"]) == "function" then
            local j, u = pcall(o["CanUse"], o)
            if not j or u ~= true then
              return false
            end
          end
          u = 0
          Y = false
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
      pcall(function()
        local j = J:FindFirstChild("Remotes")
        local F = j and j:FindFirstChild("Items")
        local d = F and F:FindFirstChild("Parrying Dagger")
        local e = d and d:FindFirstChild("parryResult")
        if e and e:IsA("RemoteEvent") then
          table["insert"](
            c,
            e["OnClientEvent"]:Connect(function(j, F, d, e, S)
              local f = N["Character"]
              if not f or S ~= f then
                return
              end
              if e == true then
                u = 0
                Y = false
                return
              end
              if d == true then
                Y = true
                return
              end
              local y = tonumber(F)
              if y and y > 0 then
                u = tick() + y
              end
            end)
          )
        end
      end)
      local function C()
        local j = J:FindFirstChild("Remotes")
        local u = j and j:FindFirstChild("Items")
        local Y = u and u:FindFirstChild("Parrying Dagger")
        return Y and Y:FindFirstChild("parry")
      end
      local function i()
        local j = I["ParryPlatformPreset"] or "Auto"
        local u
        if j == "Mobile" then
          u = true
        elseif j == "PC" then
          u = false
        else
          u = a()
        end
        local Y = tonumber(I["ParrySpeed"])
        if not Y then
          Y = u and 60 or 55
        end
        Y = math["clamp"](Y, 1, 100)
        local F
        local d
        local e
        if Y >= 50 then
          local j = (Y - 50) / 50
          F = j * 1.15
          d = 1 + j * 0.2
          e = 0
        else
          local j = (50 - Y) / 49
          F = -j * 1.15
          d = 1 - j * 0.2
          e = j * 0.035
        end
        return {
          ["mobileMode"] = u,
          ["speed"] = Y,
          ["rangeOffset"] = F,
          ["leadMult"] = d,
          ["reactionDelay"] = e,
          ["platformBonus"] = u and 0.35 or 0,
          ["equipWait"] = u and 0.1 or 0.06,
          ["recentWindow"] = u and 0.28 or 0.24,
        }
      end
      local function jF()
        local j = tonumber(I["ParryMaxRange"])
        if not j then
          j = 18
        end
        j = math["clamp"](j, 6, 18)
        return {
          ["maxRange"] = (j < 18) and j or nil,
          ["wallCheck"] = false,
          ["onlyEquipped"] = false,
          ["requireLookOrCam"] = false,
          ["facingMode"] = "Instant",
        }
      end
      local BF = 0
      local MF = 0
      local function uF(F, d)
        local e = tick()
        if e - j < 0.45 then
          return
        end
        if e < MF then
          if d and d["Parent"] then
            _G["_fAstParryTargetRoot"] = d
          end
          return
        end
        local S = i()
        local f = O()
        if not f and (Y or e < u) then
          return
        end
        local y = N["Character"]
        local V = y and y:FindFirstChild("HumanoidRootPart")
        local A = y and y:FindFirstChildOfClass("Humanoid")
        if not y or not V or not A then
          return
        end
        local function K()
          local u = tick()
          if u - j < 0.45 then
            return
          end
          local Y = N["Character"]
          local e = Y and Y:FindFirstChild("HumanoidRootPart")
          local f = Y and Y:FindFirstChildOfClass("Humanoid")
          if not Y or not e or not f then
            return
          end
          if _G["_fAstMoveTech"] and _G["_fAstMoveTech"]["flushChoke"] then
            pcall(_G["_fAstMoveTech"]["flushChoke"], 0.85)
          end
          local y = jF()
          local V, o = z(Y)
          local A = o
          local K = o or (V == nil and N:GetAttribute("EquippedItem") == "Parrying Dagger")
          if y["onlyEquipped"] and not K then
            return
          end
          if not y["onlyEquipped"] and (V and (not o and (V:IsA("Tool") and f["EquipTool"]))) then
            pcall(function()
              f:EquipTool(V)
            end)
          end
          _G["_fAstParryForceDir"] = nil
          _G["_fAstParryForceAt"] = 0
          _G["_fAstParryTargetRoot"] = (d and d["Parent"]) and d or nil
          local U = nil
          local n = (d and (d["Parent"] and d["Position"])) or F
          local R = (y["facingMode"] == "Smooth")
          if y["facingMode"] ~= "Off" and n then
            local j = n - e["Position"]
            local Y = Vector3["new"](j["X"], 0, j["Z"])
            if Y["Magnitude"] > 0.1 then
              local j = Y["Unit"]
              U = j
              _G["_fAstParryForceDir"] = j
              _G["_fAstParryForceAt"] = u
              if not PF then
                pcall(function()
                  local j = J:FindFirstChild("Modules")
                  local u = j and j:FindFirstChild("Survivors")
                  local Y = u and u:FindFirstChild("SurvivorFacing")
                  if Y then
                    PF = require(Y)
                  end
                end)
              end
              if PF and PF["request"] then
                pcall(function()
                  PF["request"](e, j)
                end)
              end
              pcall(function()
                local u = CFrame["lookAt"](e["Position"], e["Position"] + j)
                if R then
                  e["CFrame"] = e["CFrame"]:Lerp(u, 0.65)
                else
                  e["CFrame"] = u
                end
              end)
              if _G["_fAstMoveTech"] and _G["_fAstMoveTech"]["flushChoke"] then
                pcall(_G["_fAstMoveTech"]["flushChoke"], 0.85)
              end
            end
          end
          j = u
          local function G()
            local F = false
            local S = false
            local y = O()
            if y and type(y["Parry"]) == "function" then
              if y["isSilenced"] or y["isParryOnCooldown"] or y["isParryResolving"] then
                if j == u then
                  j = 0
                end
                return
              end
              local V = true
              if type(y["CanUse"]) == "function" then
                local j, u = pcall(y["CanUse"], y)
                V = j and (u == true)
              end
              if V then
                if U and (e and e["Parent"]) then
                  h(Y, e, f, U, d, y, math["clamp"](y["lockDuration"] or 0.72, 0.45, 0.85), R)
                end
                F = true
                task["spawn"](function()
                  pcall(y["Parry"], y)
                end)
              else
                S = true
              end
            end
            if not F and (not S and (a() and type(getconnections) == "function")) then
              local j = g
              local u = false
              if U and (e and e["Parent"]) then
                h(Y, e, f, U, d, y, 0.72, R)
              end
              pcall(function()
                local Y = N:FindFirstChild("PlayerGui")
                local F = Y and Y:FindFirstChild("Survivor-mob")
                local d = F and F:FindFirstChild("Controls")
                local e = d and d:FindFirstChild("Gui-mob")
                if e and e:IsA("GuiButton") then
                  local Y = e["AbsolutePosition"]["X"] + e["AbsoluteSize"]["X"] * 0.5
                  local F = e["AbsolutePosition"]["Y"] + e["AbsoluteSize"]["Y"] * 0.5
                  for B, P in ipairs(getconnections(e["MouseButton1Down"])) do
                    pcall(function()
                      P:Fire(Y, F)
                      u = true
                    end)
                    if g > j then
                      break
                    end
                  end
                end
              end)
              if u or g > j or Y:GetAttribute("Parrying") == true or Y:GetAttribute("Parry") == true then
                F = true
              else
                L()
              end
            end
            if not F and not S then
              local j = (not V) or (not V:IsA("Tool")) or V:IsDescendantOf(Y)
              local u = C()
              if j and (u and (u:IsA("RemoteEvent") and not H())) then
                if U and (e and e["Parent"]) then
                  h(Y, e, f, U, d, nil, 0.72, R)
                end
                local j = pcall(function()
                  u:FireServer(Y)
                end)
                if j then
                  F = true
                  pcall(function()
                    local j = f and f:FindFirstChildOfClass("Animator")
                    if j then
                      local u = nil
                      local F = Y:FindFirstChild("Parrying Dagger") or V
                      if F then
                        u = F:GetAttribute("useanim")
                        if not u then
                          for j, Y in ipairs(F:GetDescendants()) do
                            local F = Y:GetAttribute("useanim")
                            if F then
                              u = F
                              break
                            end
                          end
                        end
                      end
                      if u then
                        local Y = (tostring(u)):match("%d+")
                        if Y then
                          local u = Instance["new"]("Animation")
                          u["AnimationId"] = "rbxassetid://" .. Y
                          local F = j:LoadAnimation(u)
                          F["Priority"] = Enum["AnimationPriority"]["Action"]
                          F:Play()
                        end
                      end
                    end
                  end)
                  if I["ParryVFX"] and type(_G["_fAstSpawnParryVFX"]) == "function" then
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
            task["spawn"](function()
              local F = tick()
              while (tick() - F) < S["equipWait"] do
                if not Y or not Y["Parent"] then
                  break
                end
                if V:IsDescendantOf(Y) then
                  local j = O()
                  if not j or type(j["CanUse"]) ~= "function" then
                    task["wait"]()
                    break
                  end
                  if j["isSilenced"] or j["isParryOnCooldown"] or j["isParryResolving"] then
                    break
                  end
                  local u, Y = pcall(j["CanUse"], j)
                  if u and Y == true then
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
              if y["facingMode"] ~= "Off" and (d and (d["Parent"] and (e and e["Parent"]))) then
                local j = d["Position"] - e["Position"]
                local u = Vector3["new"](j["X"], 0, j["Z"])
                if u["Magnitude"] > 0.1 then
                  U = u["Unit"]
                  _G["_fAstParryForceDir"] = U
                  _G["_fAstParryForceAt"] = tick()
                end
              end
              if U and (e and e["Parent"]) then
                pcall(function()
                  local j = CFrame["lookAt"](e["Position"], e["Position"] + U)
                  if R then
                    e["CFrame"] = e["CFrame"]:Lerp(j, 0.65)
                  else
                    e["CFrame"] = j
                  end
                end)
              end
              G()
            end)
          end
        end
        local U = (d and (d["Parent"] and ((d["Position"] - V["Position"]))["Magnitude"]))
          or (F and ((F - V["Position"]))["Magnitude"])
          or 0
        local n = d and d["Parent"]
        local R = false
        local G = false
        local c = false
        local D = false
        local x = false
        if n and n:IsA("Model") then
          local j = o:GetPlayerFromCharacter(n)
          local u = n:GetAttribute("MorphedKiller")
            or n:GetAttribute("RankedMorphedKiller")
            or (j and (j:GetAttribute("SelectedKiller") or j:GetAttribute("RankedKiller")))
            or ""
          local Y = (tostring(u)):lower()
          if Y:find("slasher", 1, true) or Y:find("jason", 1, true) or n:GetAttribute("Slasher") == true then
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
        local s = (U <= 6.2 or D or G or c or x) and 0 or S["reactionDelay"]
        if s > 0.004 then
          BF = BF + 1
          local j = BF
          MF = (e + s) + 0.02
          task["delay"](s, function()
            MF = 0
            if BF ~= j or not I["AutoParry"] then
              return
            end
            if T() then
              K()
            end
          end)
        else
          MF = 0
          K()
        end
      end
      local YF = {
        "lungehold",
        "charge",
        "windup",
        "hold",
        "aim",
        "spear",
        "javelin",
        "lance",
        "pierce",
        "reverie",
        "throw",
        "toss",
        "bottle",
        "vial",
        "potion",
        "poison",
        "toxic",
        "gas",
        "flask",
        "acid",
        "inject",
        "summon",
        "syringe",
        "plague",
        "zombie",
        "revive",
        "trap",
        "place",
        "reload",
        "equip",
        "draw",
        "sheath",
        "drink",
        "cast",
        "channel",
        "prep",
        "ready",
        "ability",
        "skill",
        "stun",
        "vault",
        "break",
        "kick",
        "pick",
        "carry",
        "drop",
        "hook",
        "wipe",
        "clean",
        "cooldown",
        "recover",
        "miss",
        "fatigue",
        "emote",
        "idle",
        "walk",
        "run",
        "roar",
        "scream",
        "laugh",
        "blink",
        "teleport",
        "uncloak",
        "cloak",
        "stalk",
        "pursuit",
        "pallet",
        "generator",
        "window",
        "locker",
        "closet",
        "search",
        "frenzy",
        "start",
        "into",
      }
      local function FF(j, u)
        if not j then
          return false, false
        end
        local Y = j["Length"] or 0
        local F = j["TimePosition"] or 0
        local d = j["Animation"]
        local y = d and (d["AnimationId"] and d["AnimationId"]:match("%d+")) or nil
        if y == "100014992013740" or y == "75613723058031" or y == "86213737463907" or y == "100395868673407" then
          return false, false, false
        end
        if y == "98163597193511" then
          return false, false, false
        end
        if y and S[y] then
          if F <= 0.72 then
            return true, true, true
          end
          return false, false, false
        end
        if j["Looped"] then
          return false, false
        end
        if F > 0.42 or (Y > 0.35 and F > Y * 0.62) then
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
        local V = ((j["Name"] .. (" " .. (d and d["Name"] or "")))):lower()
        if V:find("lungehold", 1, true) then
          return true, true, true
        end
        for j, B in ipairs(YF) do
          if V:find(B, 1, true) then
            return false, false, false
          end
        end
        if
          V:find("attack")
          or V:find("swing")
          or V:find("slash")
          or V:find("strike")
          or V:find("stab")
          or V:find("melee")
          or V:find("greatsword")
          or V:find("cleave")
          or V:find("punch")
          or V:find("fist")
          or V:find("tony")
          or V:find("cobra")
          or V:find("alex")
          or V:find("jab")
          or V:find("uppercut")
        then
          return true, true, false
        end
        return false, false, false
      end
      local function dF(j, u)
        local Y = j["Position"] - u["Position"]
        local F = nil
        if math["abs"](Y["Y"]) <= 8 then
          local j = Y["Magnitude"]
          local u = (Vector3["new"](Y["X"], 0, Y["Z"]))["Magnitude"]
          F = math["min"](j, u + 0.5)
        end
        if _G["_fAstFakeLagChoking"] == true and typeof(_G["_fAstFakeLagFrozenPos"]) == "Vector3" then
          local j = _G["_fAstFakeLagFrozenPos"] - u["Position"]
          if math["abs"](j["Y"]) <= 8 then
            local u = j["Magnitude"]
            local Y = (Vector3["new"](j["X"], 0, j["Z"]))["Magnitude"]
            local d = math["min"](u, Y + 0.5)
            if not F or d < F then
              F = d
            end
          end
        end
        return F
      end
      local eF = RaycastParams["new"]()
      eF["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      eF["IgnoreWater"] = true
      local SF = 0
      local fF = nil
      local yF = true
      local function VF(j, u, Y)
        if not j or not u or (Y and Y <= 6) then
          return true
        end
        local F = tick()
        if fF == u and (F - SF) < 0.06 then
          return yF
        end
        local d = {}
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
        local e = #d
        local function S(Y)
          local F = j["Position"] + Vector3["new"](0, Y, 0)
          local S = u["Position"] + Vector3["new"](0, Y, 0)
          local f = S - F
          if f["Magnitude"] < 0.5 then
            return true
          end
          for j = #d, e + 1, -1 do
            d[j] = nil
          end
          for j = 1, 4, 1 do
            eF["FilterDescendantsInstances"] = d
            local u = workspace:Raycast(F, f, eF)
            if not u or not u["Instance"] then
              return true
            end
            local Y = u["Instance"]
            local e = Y["Name"]:lower()
            local S = ((Y["Parent"] and Y["Parent"]["Name"] or "")):lower()
            if
              Y["CanCollide"] == false
              or Y["Transparency"] >= 0.85
              or e:find("pallet", 1, true)
              or S:find("pallet", 1, true)
              or e:find("window", 1, true)
              or S:find("window", 1, true)
            then
              table["insert"](d, Y)
            else
              return false
            end
          end
          return true
        end
        local f = S(1.2) or S(2.6)
        SF = F
        fF = u
        yF = f
        return f
      end
      local function oF(j, u, Y)
        if not j or not u or (Y and Y <= 5) then
          return true
        end
        local F = u["Position"] - j["Position"]
        local d = Vector3["new"](F["X"], 0, F["Z"])
        if d["Magnitude"] < 0.1 then
          return true
        end
        local e = d["Unit"]
        local S = j["CFrame"]["LookVector"]
        local f = Vector3["new"](S["X"], 0, S["Z"])
        if f["Magnitude"] > 0.1 and e:Dot(f["Unit"]) >= -0.35 then
          return true
        end
        local y = workspace["CurrentCamera"]
        if y then
          local j = y["CFrame"]["LookVector"]
          local u = Vector3["new"](j["X"], 0, j["Z"])
          if u["Magnitude"] > 0.1 and e:Dot(u["Unit"]) >= -0.25 then
            return true
          end
        end
        return false
      end
      local function AF(j, u, Y, F)
        local d = jF()
        if d["wallCheck"] and not VF(u, j, Y) then
          return false
        end
        if d["requireLookOrCam"] and not oF(u, j, Y) then
          return false
        end
        if Y <= 6.2 then
          return true
        end
        local e = u["Position"] - j["Position"]
        local S = Vector3["new"](e["X"], 0, e["Z"])
        if S["Magnitude"] < 0.1 then
          return true
        end
        local f = S["Unit"]
        local y = F and 0.45 or 0.2
        local V = F and 0.48 or 0.25
        local o = F and 0.65 or 0.45
        local A = j["CFrame"]["LookVector"]
        local K = Vector3["new"](A["X"], 0, A["Z"])
        if K["Magnitude"] < 0.1 then
          return true
        end
        if f:Dot(K["Unit"]) >= y then
          return true
        end
        local g = j["Parent"]
        local J = g and g:GetAttribute("CamLook")
        if typeof(J) == "Vector3" then
          local j = Vector3["new"](J["X"], 0, J["Z"])
          if j["Magnitude"] > 0.1 and f:Dot(j["Unit"]) >= V then
            return true
          end
        end
        local U = j["AssemblyLinearVelocity"]
        if U then
          local j = Vector3["new"](U["X"], 0, U["Z"])
          if j["Magnitude"] > 6 and f:Dot(j["Unit"]) >= o then
            return true
          end
        end
        return false
      end
      local function KF(j)
        if not j then
          return false
        end
        if j:GetAttribute("Slasher") == true then
          return true
        end
        local u = o:GetPlayerFromCharacter(j)
        local Y = j:GetAttribute("MorphedKiller")
          or j:GetAttribute("RankedMorphedKiller")
          or (u and (u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))
          or ""
        local F = (tostring(Y)):lower()
        return (F:find("slasher", 1, true) ~= nil) or (F:find("jason", 1, true) ~= nil)
      end
      local function gF(j)
        if not j then
          return false
        end
        if j:GetAttribute("Stalker") == true then
          return true
        end
        local u = o:GetPlayerFromCharacter(j)
        local Y = j:GetAttribute("MorphedKiller")
          or j:GetAttribute("RankedMorphedKiller")
          or (u and (u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))
          or ""
        local F = (tostring(Y)):lower()
        return (F:find("stalker", 1, true) ~= nil) or (F:find("myers", 1, true) ~= nil)
      end
      local function JF(j)
        if not j then
          return false
        end
        if j:GetAttribute("Veil") == true then
          return true
        end
        local u = o:GetPlayerFromCharacter(j)
        local Y = j:GetAttribute("MorphedKiller")
          or j:GetAttribute("RankedMorphedKiller")
          or (u and (u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))
          or ""
        local F = (tostring(Y)):lower()
        return F:find("veil", 1, true) ~= nil
      end
      local function UF(j)
        if not j then
          return false
        end
        if j:GetAttribute("Abysswalker") == true then
          return true
        end
        local u = o:GetPlayerFromCharacter(j)
        local Y = j:GetAttribute("MorphedKiller")
          or j:GetAttribute("RankedMorphedKiller")
          or (u and (u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))
          or ""
        local F = (tostring(Y)):lower()
        return F:find("abyss", 1, true) ~= nil
      end
      local function nF(j)
        if not j then
          return false
        end
        if j:GetAttribute("Butcher") == true then
          return true
        end
        local u = o:GetPlayerFromCharacter(j)
        local Y = j:GetAttribute("MorphedKiller")
          or j:GetAttribute("RankedMorphedKiller")
          or (u and (u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))
          or ""
        local F = (tostring(Y)):lower()
        return F:find("butcher", 1, true) ~= nil
      end
      local function ZF(j)
        if not j then
          return false
        end
        if j:GetAttribute("Hidden") == true then
          return true
        end
        local u = o:GetPlayerFromCharacter(j)
        local Y = j:GetAttribute("MorphedKiller")
          or j:GetAttribute("RankedMorphedKiller")
          or (u and (u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))
          or ""
        local F = (tostring(Y)):lower()
        return F:find("hidden", 1, true) ~= nil
      end
      local function RF(j)
        if not j then
          return false
        end
        if j:GetAttribute("Cure") == true then
          return true
        end
        local u = o:GetPlayerFromCharacter(j)
        local Y = j:GetAttribute("MorphedKiller")
          or j:GetAttribute("RankedMorphedKiller")
          or (u and (u:GetAttribute("SelectedKiller") or u:GetAttribute("RankedKiller")))
          or ""
        local F = (tostring(Y)):lower()
        return F:find("cure", 1, true) ~= nil or F:find("scp", 1, true) ~= nil
      end
      local NF = setmetatable({}, { ["__mode"] = "k" })
      local GF = setmetatable({}, { ["__mode"] = "k" })
      pcall(function()
        local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Killers")
        local u = j and j:FindFirstChild("Veil")
        local Y = u and u:FindFirstChild("SpearState")
        if Y and Y:IsA("RemoteEvent") then
          table["insert"](
            c,
            Y["OnClientEvent"]:Connect(function(j, u)
              if type(u) == "table" and typeof(u["Source"]) == "Instance" then
                if j == "spawn" or j == "charge" or j == "aim" or j == "throw" then
                  NF[u["Source"]] = tick()
                end
              end
            end)
          )
        end
        local F = j and j:FindFirstChild("Cure")
        local d = F and F:FindFirstChild("VisualizeFlask")
        if d and d:IsA("RemoteEvent") then
          table["insert"](
            c,
            d["OnClientEvent"]:Connect(function(j)
              if typeof(j) == "Instance" then
                GF[j] = tick()
              end
            end)
          )
        end
      end)
      local function cF(j)
        if not j then
          return false
        end
        return j:GetAttribute("Frenzy") == true
          or j:GetAttribute("FrenzyActive") == true
          or j:GetAttribute("InFrenzy") == true
      end
      local function DF(j)
        if not j or not JF(j) then
          return false
        end
        local u = NF[j]
        if u and (tick() - u) <= 1 then
          return true
        end
        if
          j:GetAttribute("SpearCharging") == true
          or j:GetAttribute("ChargingSpear") == true
          or j:GetAttribute("HoldingSpear") == true
          or j:GetAttribute("AimingSpear") == true
          or j:GetAttribute("SpearAiming") == true
          or j:GetAttribute("UsingSpear") == true
          or j:GetAttribute("ThrowingSpear") == true
        then
          return true
        end
        local Y = j:GetAttribute("ActionState")
        if type(Y) == "string" then
          local j = Y:lower()
          if j:find("spear", 1, true) or j:find("throw", 1, true) or j:find("aim", 1, true) then
            return true
          end
        end
        return false
      end
      local function xF(j, u)
        if not j or not ZF(j) then
          return false
        end
        if j:GetAttribute("Leap") == true or j:GetAttribute("Dashing") == true then
          return true
        end
        local Y, F = pcall(function()
          return workspace:GetServerTimeNow()
        end)
        if Y and type(F) == "number" then
          local u = j:GetAttribute("HiddenLeapReplicationUntil")
          if type(u) == "number" and (F < u and u <= (F + 3.25)) then
            return true
          end
          local Y = j:GetAttribute("HiddenDashReplicationUntil")
          if type(Y) == "number" and (F < Y and Y <= (F + 1.55)) then
            return true
          end
        end
        local d = u or j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
        if d and d["Parent"] then
          if
            d:FindFirstChild("HiddenMarkVelocity")
            or d:FindFirstChildOfClass("LinearVelocity")
            or d:FindFirstChildOfClass("BodyVelocity")
          then
            return true
          end
        end
        local e = j:GetAttribute("ActionState")
        if type(e) == "string" and #e > 0 then
          local j = e:lower()
          if j:find("leap", 1, true) or j:find("dash", 1, true) or j:find("pounce", 1, true) then
            return true
          end
        end
        local S = j:FindFirstChildOfClass("Humanoid")
        if S then
          local j = S:GetState()
          if j == Enum["HumanoidStateType"]["Freefall"] or j == Enum["HumanoidStateType"]["Jumping"] then
            return true
          end
          local u = S:FindFirstChildOfClass("Animator")
          if u then
            for j, u in ipairs(u:GetPlayingAnimationTracks()) do
              local Y = u["Animation"]
              local F = Y and Y["AnimationId"] or ""
              if F:find("98163597193511", 1, true) or F:find("73426590603915", 1, true) then
                return true
              end
              local d = (((u["Name"] or "") .. (" " .. (Y and Y["Name"] or "")))):lower()
              if d:find("leap", 1, true) or d:find("pounce", 1, true) or d:find("dash", 1, true) then
                return true
              end
            end
          end
        end
        return false
      end
      local function sF(j)
        if not UF(j) then
          return false
        end
        if j:GetAttribute("Dashing") == true or j:GetAttribute("Slashing") == true then
          return true
        end
        local u = j:FindFirstChildOfClass("Humanoid")
        local Y = u and u:FindFirstChildOfClass("Animator")
        if Y then
          for j, u in ipairs(Y:GetPlayingAnimationTracks()) do
            if u and u["IsPlaying"] then
              local j = u["Animation"]
                and (u["Animation"]["AnimationId"] and u["Animation"]["AnimationId"]:match("%d+"))
              if j == "100014992013740" or j == "75613723058031" or j == "86213737463907" or j == "100395868673407" then
                return true
              end
            end
          end
        end
        return false
      end
      local function IF(j)
        if not j then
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
      local function LF(j, u)
        if not ZF(j) then
          return false
        end
        local Y = j:GetAttribute("HiddenDashReplicationUntil")
        if type(Y) == "number" then
          local j, u = pcall(function()
            return workspace:GetServerTimeNow()
          end)
          if j and (type(u) == "number" and (u < Y and Y <= (u + 1.55))) then
            return true
          end
        end
        if u and u["Parent"] then
          if u:FindFirstChild("HiddenMarkVelocity") then
            return true
          end
          local Y = u["AssemblyLinearVelocity"]
          if Y and (Vector3["new"](Y["X"], 0, Y["Z"]))["Magnitude"] >= 30 then
            local u = j:GetAttribute("HiddenLeapReplicationUntil")
            local Y, F = pcall(function()
              return workspace:GetServerTimeNow()
            end)
            local d = Y and (type(u) == "number" and (F < u and u <= (F + 3.25)))
            if not d then
              return true
            end
          end
        end
        return false
      end
      local function hF(j, u, Y, F, d, e)
        local S = i()
        local f = not S["mobileMode"]
        local y = KF(j)
        local V = gF(j)
        local o = JF(j)
        local A = UF(j)
        local K = RF(j)
        local g = (not e) and LF(j, u)
        local J = (
          j:GetAttribute("MorphedKiller") == "Masked"
          or j:GetAttribute("RankedMorphedKiller") == "Masked"
          or j:GetAttribute("Masked") == true
        )
        local U = J and (j:GetAttribute("Mask") == "Tony")
        local n = J and (j:GetAttribute("Mask") == "Alex" or j:GetAttribute("ChainsawRushActive") == true)
        local Z = w()
        local R = math["max"](0, Z - 0.11)
        local G = math["clamp"](R * (f and 9 or 8), 0, f and 1.4 or 1.2)
        local c = math["clamp"]((Z - 0.04) * (f and 4.5 or 5.2), 0, f and 1.5 or 1.7) + G
        local D = (u and u["AssemblyLinearVelocity"]) or Vector3["zero"]
        local x = D["Magnitude"]
        local s = g
          or (j:GetAttribute("Frenzy") == true)
          or (j:GetAttribute("Pursuit") == true)
          or (j:GetAttribute("ChainsawRushActive") == true)
          or ((j:GetAttribute("Speed") or 0) >= 21.5)
          or (x >= 21.5)
        local I = 0
        local L = 0
        if u and Y then
          local j = Y["Position"] - u["Position"]
          if j["Magnitude"] > 0.1 then
            local u = Y["AssemblyLinearVelocity"] or Vector3["zero"]
            L = math["max"](0, ((D - u)):Dot(j["Unit"]))
            local F = math["clamp"](R * 8, 0, f and 1.2 or 1)
            local d = math["clamp"](R * 0.35, 0, 0.055)
            local e = g and (f and 8 or 9) or ((f and (s and 2.1 or 1.7) or (s and 2.5 or 2.1)) + F)
            local y = g and ((Z * 0.85 + (f and 0.04 or 0.055)) + d)
              or ((Z * (f and 0.75 or 0.88) + (f and 0.018 or 0.028)) + d)
            I = math["clamp"]((L * y) * S["leadMult"], 0, e)
          end
        end
        if e then
          local u = (V and (tonumber(j:GetAttribute("Stage")) or 0) >= 3) and 0.35 or 0
          local Y = U and (f and 6.4 or 6.8)
            or (
              f and (V and (6.4 + u) or (o and 7 or (A and 6.7 or (y and 6.6 or 6.3))))
              or (A and 6.9 or (V and (6.6 + u) or (o and 7.2 or (y and 6.8 or 6.5))))
            )
          local F = math["clamp"](R * 8, 0, f and 1.1 or 1)
          local d = (
            U and (f and 8.2 or 8.6)
            or (
              f and (V and (8.4 + u) or (o and 9 or (A and 8.7 or (y and 8.6 or 8.2))))
              or (A and 8.9 or (V and (8.6 + u) or (o and 9.2 or (y and 8.8 or 8.5))))
            )
          ) + F
          local e = math["clamp"]((((Y + S["platformBonus"]) + S["rangeOffset"] * 0.65) + c * 0.7) + I * 0.55, 5.8, d)
          local K = (jF())["maxRange"]
          if K then
            e = math["min"](e, K)
          end
          return e
        end
        if n then
          local j = f and 5.8 or 6.3
          local u = (f and 7.8 or 8.4) + math["clamp"](R * 7, 0, 1)
          local Y = math["clamp"]((((j + S["platformBonus"]) + S["rangeOffset"] * 0.5) + c * 0.65) + I * 0.5, 5.4, u)
          local F = (jF())["maxRange"]
          if F then
            Y = math["min"](Y, F)
          end
          return Y
        end
        local h = g and (f and 8.2 or 8.8) or (f and (s and 7.9 or 7.3) or (s and 8.3 or 7.6))
        if U then
          h = h + 0.65
        elseif V then
          local u = ((tonumber(j:GetAttribute("Stage")) or 0) >= 3) and 0.3 or 0
          h = (h + 0.35) + u
        elseif o then
          h = h + 0.6
        elseif A then
          h = h + 0.45
        elseif y then
          h = h + 0.4
        elseif K then
          h = h + 0.35
        end
        if d and not F then
          h = h - 0.25
        end
        local W = 0
        local v = N["Character"]
        if v then
          local j, u = z(v)
          if not u then
            W = S["mobileMode"] and 0.45 or 0.25
          end
        end
        local E = math["clamp"](R * 9, 0, f and 1.4 or 1.2)
        local X = g and (f and 16.5 or 18) or ((f and (s and 10.4 or 9.6) or (s and 11 or 10.2)) + E)
        if U then
          X = X + 0.75
        elseif V then
          local u = ((tonumber(j:GetAttribute("Stage")) or 0) >= 3) and 0.35 or 0
          X = (X + 0.4) + u
        elseif o then
          X = X + 0.65
        elseif A then
          X = X + 0.5
        elseif y then
          X = X + 0.45
        elseif K then
          X = X + 0.4
        end
        local O = math["clamp"](((((h + S["platformBonus"]) + S["rangeOffset"]) + c) + I) + W, 5.8, X)
        local q = (jF())["maxRange"]
        if q then
          O = math["min"](O, q)
        end
        return O
      end
      local WF = {
        "blood",
        "foot",
        "step",
        "smoke",
        "mist",
        "aura",
        "hair",
        "cape",
        "cloak",
        "scratch",
        "dash",
        "sprint",
        "run",
        "pursuit",
        "frenzy",
        "spear",
        "flask",
      }
      local function vF(j)
        if not j or not j:IsA("Trail") then
          return false
        end
        local u = (j:GetFullName()):lower()
        if u:find("spear", 1, true) or u:find("flask", 1, true) then
          return false
        end
        if j:GetAttribute("SwingTrail") then
          return true
        end
        local Y = j["Name"]:lower()
        for j, B in ipairs(WF) do
          if Y:find(B, 1, true) then
            return false
          end
        end
        if
          Y:find("swing", 1, true)
          or Y:find("slash", 1, true)
          or Y:find("attack", 1, true)
          or Y:find("weapon", 1, true)
          or Y:find("blade", 1, true)
          or Y:find("knife", 1, true)
          or Y:find("axe", 1, true)
          or Y:find("sword", 1, true)
          or Y:find("scythe", 1, true)
          or Y:find("machete", 1, true)
          or Y:find("hit", 1, true)
        then
          return true
        end
        if Y == "trail" then
          local u = ((j["Parent"] and j["Parent"]["Name"] or "")):lower()
          if
            u:find("weapon", 1, true)
            or u:find("blade", 1, true)
            or u:find("knife", 1, true)
            or u:find("axe", 1, true)
            or u:find("sword", 1, true)
            or u:find("scythe", 1, true)
            or u:find("machete", 1, true)
            or u:find("hand", 1, true)
            or u:find("arm", 1, true)
            or u:find("fist", 1, true)
            or u:find("punch", 1, true)
            or u:find("glove", 1, true)
            or u:find("knuckle", 1, true)
            or u:find("tony", 1, true)
          then
            return true
          end
        end
        return false
      end
      local function EF(j, u, Y)
        if not j then
          return false
        end
        if Y and IF(j) then
          return false
        end
        if
          j:GetAttribute("IsStunned") == true
          or j:GetAttribute("IsCarrying") == true
          or j:GetAttribute("IsCarried") == true
        then
          return false
        end
        local F = j:FindFirstChild("CheckInterractable")
        if F then
          if
            F:GetAttribute("isVaulting") == true
            or F:GetAttribute("isBreakingPallet") == true
            or F:GetAttribute("isBreakingGen") == true
          then
            return false
          end
        end
        if
          j:GetAttribute("IsAttacking") == true
          or j:GetAttribute("Attacking") == true
          or j:GetAttribute("ChainsawRushActive") == true
        then
          return true, false
        end
        local d = U[j]
        if not d then
          d = { ["list"] = {}, ["at"] = tick(), ["scanning"] = true }
          U[j] = d
          task["spawn"](function()
            task["wait"]()
            if not j or not j["Parent"] then
              return
            end
            local u = d["list"]
            bF(j, 0.0008, function(j)
              if j and (j["Parent"] and (j:IsA("Trail") and vF(j))) then
                if not table["find"](u, j) then
                  table["insert"](u, j)
                end
              end
            end)
            d["at"] = tick()
            d["scanning"] = false
          end)
        end
        local e = n[j]
        if e and (tick() - e) <= 0.35 then
          for j, u in ipairs(d["list"]) do
            if u["Parent"] and u["Enabled"] then
              return true
            end
          end
        end
        local S = j:GetAttribute("ActionState")
        if type(S) == "string" and #S > 0 then
          local j = S:lower()
          if
            (j:find("attack") or j:find("swing") or j:find("slash") or j:find("stab"))
            and not (
              j:find("throw")
              or j:find("bottle")
              or j:find("poison")
              or j:find("reload")
              or j:find("hold")
              or j:find("charge")
              or j:find("frenzy")
              or j:find("uncloak")
              or j:find("stalk")
              or j:find("pursuit")
            )
          then
            return true
          end
        end
        if u then
          local Y = false
          local F = false
          for u, d in ipairs(u:GetPlayingAnimationTracks()) do
            local e, S, f = FF(d, j)
            if e then
              if f then
                local u = d["Animation"]
                  and (d["Animation"]["AnimationId"] and d["Animation"]["AnimationId"]:match("%d+"))
                local Y = ZF(j) or u == "93902163029544" or u == "104540716539347" or u == "113255068724446"
                local e = 999
                local S = N and N["Character"]
                local f = S and S:FindFirstChild("HumanoidRootPart")
                local y = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
                if f and y then
                  e = ((f["Position"] - y["Position"]))["Magnitude"]
                end
                local V = w()
                local o = math["max"](0, V - 0.08)
                local A = math["clamp"](o * 0.7, 0, 0.11)
                local K = math["clamp"]((V - 0.03) * 0.95 + A, 0, 0.3)
                local g = (i())["speed"]
                local J = ((g - 50) / 50) * 0.05
                local U
                if e <= 6.5 then
                  local j = (o > 0) and 0.04 or 0.05
                  U = math["max"](j, (0.12 - K) - J)
                else
                  local u = nF(j) and 0.32
                    or (
                      gF(j) and 0.28 or (RF(j) and 0.24 or (JF(j) and 0.18 or (Y and 0.22 or (KF(j) and 0.26 or 0.26))))
                    )
                  local F = (o > 0) and 0.06 or 0.09
                  U = math["max"](F, (u - K) - J)
                end
                if (d["TimePosition"] or 0) >= U then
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
        local y = Y and (i())["recentWindow"] or 0.3
        if not Y and ZF(j) then
          local u = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
          if LF(j, u) then
            if y < 0.45 then
              y = 0.45
            end
            local j = u and u["AssemblyLinearVelocity"]
            local Y = j and (Vector3["new"](j["X"], 0, j["Z"]))["Magnitude"] or 0
            if Y >= 28 then
              return true, false, false
            end
          end
        end
        if f and (tick() - f) <= y then
          return true, false
        end
        local V = (
          j:GetAttribute("MorphedKiller") == "Masked"
          or j:GetAttribute("RankedMorphedKiller") == "Masked"
          or j:GetAttribute("Masked") == true
        )
        local o = V and (j:GetAttribute("Mask") == "Tony")
        local A = V and (j:GetAttribute("Mask") == "Alex" or j:GetAttribute("ChainsawRushActive") == true)
        if o and not (G[j] and (tick() - G[j]) < 0.8) then
          local u = j:FindFirstChildOfClass("Humanoid")
          local Y = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
          if u and u:GetState() ~= Enum["HumanoidStateType"]["Freefall"] then
            local F = tonumber(j:GetAttribute("lungespeed")) or 27
            local d = (tonumber(j:GetAttribute("Speed")) or 19.55) * (tonumber(j:GetAttribute("speedboost")) or 1)
            local e = math["max"](d + 2.5, F - 3.2)
            local S = Y
                and (Vector3["new"](Y["AssemblyLinearVelocity"]["X"], 0, Y["AssemblyLinearVelocity"]["Z"]))["Magnitude"]
              or 0
            if u["WalkSpeed"] >= e or S >= e then
              return true, false, true
            end
          end
        end
        return false, false
      end
      local XF = {}
      local OF = {}
      local qF = {}
      local kF = {}
      local mF = {}
      local tF = nil
      local zF = nil
      local lF = nil
      local rF = {}
      local wF = 0
      local QF = 0
      local pF = 0
      local HF = a() and 10 or 12
      local TF = a() and 12 or 16
      local aF = {}
      for j = 1, HF, 1 do
        local u = (((j - 1) / HF) * math["pi"]) * 2
        local Y = ((j / HF) * math["pi"]) * 2
        aF[j] = { math["cos"](u), math["sin"](u), math["cos"](Y), math["sin"](Y) }
      end
      local CF = {}
      for j = 1, TF, 1 do
        local u = (((j - 1) / TF) * math["pi"]) * 2
        local Y = ((j / TF) * math["pi"]) * 2
        CF[j] = { math["cos"](u), math["sin"](u), math["cos"](Y), math["sin"](Y) }
      end
      local iF = math["rad"](22)
      local function jc()
        local j = workspace["CurrentCamera"]
        if not j then
          return nil
        end
        if not wc or not wc["Parent"] or wc["Parent"] ~= j then
          local u = j:FindFirstChild("fAst_KillerDefenseVisuals")
          if u then
            wc = u
          else
            wc = Instance["new"]("Folder")
            wc["Name"] = "fAst_KillerDefenseVisuals"
            wc["Parent"] = j
          end
        end
        return wc
      end
      local function Bc()
        for j, u in ipairs(kF) do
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
      local function Pc()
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
        for j, u in ipairs(qF) do
          if u then
            u["Visible"] = false
          end
        end
        if tF then
          tF["Visible"] = false
        end
        for j, u in ipairs(o:GetPlayers()) do
          local Y = u["Character"]
            and (u["Character"]:FindFirstChild("HumanoidRootPart") or u["Character"]["PrimaryPart"])
          local F = Y and Y:FindFirstChild("fAst_KillerNeonLight")
          if F then
            F["Enabled"] = false
          end
        end
      end
      pc = function()
        Pc()
        Bc()
      end
      local function Mc(j, u, Y, F, d, e)
        local S = j[u]
        if not S or not S["Parent"] or S["Parent"] ~= d then
          if S then
            pcall(function()
              S:Destroy()
            end)
          end
          S = Instance["new"]("BoxHandleAdornment")
          S["Name"] = Y .. u
          S["Adornee"] = e
          S["AlwaysOnTop"] = true
          S["ZIndex"] = F
          S["Visible"] = false
          S["Parent"] = d
          j[u] = S
        elseif S["Adornee"] ~= e then
          S["Adornee"] = e
        end
        return S
      end
      local function uc(j, u, Y, F, d, e, S)
        local f = Y - u
        local y = f["Magnitude"]
        if y < 0.05 then
          if j["Visible"] then
            j["Visible"] = false
          end
          return
        end
        local V = j["Size"]
        if math["abs"](V["Z"] - y) > 0.05 or math["abs"](V["X"] - F) > 0.01 or math["abs"](V["Y"] - d) > 0.01 then
          j["Size"] = Vector3["new"](F, d, y)
        end
        local o = (u + Y) * 0.5
        local A = f / y
        local K = j["CFrame"]
        if ((K["Position"] - o))["Magnitude"] > 0.03 or ((K["LookVector"] - A))["Magnitude"] > 0.015 then
          j["CFrame"] = CFrame["lookAt"](o, Y)
        end
        if j["Color3"] ~= e then
          j["Color3"] = e
        end
        if math["abs"](j["Transparency"] - S) > 0.01 then
          j["Transparency"] = S
        end
        if not j["Visible"] then
          j["Visible"] = true
        end
      end
      local function Yc(j)
        if not j or not j:IsA("Model") then
          return false
        end
        if j["Name"] == "Map" or j["Name"] == "GameMap" or j["Name"] == "Mazes" then
          return false
        end
        local u = o:GetPlayerFromCharacter(j)
        if u then
          return t(u)
        end
        if not j:FindFirstChildOfClass("Humanoid") then
          return false
        end
        local Y = j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller")
        if (Y ~= nil and (Y ~= "" and Y ~= false)) or j:GetAttribute("IsKiller") == true then
          return true
        end
        if
          j:FindFirstChild("Lookscriptkiller")
          or j:FindFirstChild("KillerCollider")
          or j:FindFirstChild("Killerost")
          or j:FindFirstChild("Instinct")
        then
          return true
        end
        local F = j:FindFirstChild("HumanoidRootPart")
        if
          F
          and (
            F:FindFirstChild("RedSurfaceLight")
            or F:FindFirstChild("KillerRedStainAttachment")
            or F:FindFirstChild("KillerRedStain")
          )
        then
          return true
        end
        return false
      end
      local dc = 0
      local ec = nil
      local function Sc()
        for j, u in ipairs(o:GetPlayers()) do
          if u ~= N and (t(u) and u["Character"]) then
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
        local j = tick()
        if (j - dc) < 2 then
          return nil, nil
        end
        dc = j
        ec = nil
        for j, u in ipairs(workspace:GetChildren()) do
          if u:IsA("Model") and (u ~= N["Character"] and Yc(u)) then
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
      local function Vc()
        if fc then
          return
        end
        fc = true
        yc = false
        task["spawn"](function()
          local j = workspace:FindFirstChildOfClass("Terrain")
          local u = jc()
          if not j or not u then
            fc = false
            return
          end
          for Y = 1, HF, 1 do
            Mc(XF, Y, "fAst_AtkRing_", 6, u, j)
            Mc(OF, Y, "fAst_Facing_", 5, u, j)
            if Y % 3 == 0 then
              task["wait"]()
            end
          end
          for Y = 1, 6, 1 do
            Mc(qF, Y, "fAst_LookLine_", Y % 2 == 1 and 7 or 8, u, j)
            if Y % 3 == 0 then
              task["wait"]()
            end
          end
          for Y = 1, TF, 1 do
            Mc(kF, Y, "fAst_ParryRngGlow_", 4, u, j)
            Mc(mF, Y, "fAst_ParryRngCore_", 5, u, j)
            if Y % 4 == 0 then
              task["wait"]()
            end
          end
          yc = true
        end)
      end
      task["delay"](1.5, function()
        if I["KillerAttackWarning"] or I["KillerFacingLine"] or I["AutoParry"] then
          Vc()
        end
      end)
      Hc = function(j)
        if (not I["KillerAttackWarning"] and (not I["KillerFacingLine"] and not I["AutoParry"])) or t(N) or Fc() then
          if QF ~= 0 or j then
            QF = 0
            pc()
          end
          return
        end
        if not fc then
          Vc()
        end
        if not yc then
          return
        end
        local u = tick()
        local Y = a() and 0.05 or 0.025
        if not j and (u - QF) < Y then
          return
        end
        QF = u
        local F = workspace:FindFirstChildOfClass("Terrain")
        local d = jc()
        if not F or not d then
          pc()
          return
        end
        local e = N["Character"] and N["Character"]:FindFirstChild("HumanoidRootPart")
        local S, f = Sc()
        local y = false
        local V = nil
        if S and f then
          if (u - pF) >= 0.1 then
            pF = u
            local j = S:FindFirstChildOfClass("Humanoid")
            local Y = j and j:FindFirstChildOfClass("Animator")
            if EF(S, Y) then
              wF = u
            end
          end
          y = (u - wF) <= 0.35
          if e and e["Parent"] then
            V = ((e["Position"] - f["Position"]))["Magnitude"]
          end
        end
        if I["AutoParry"] and ((I["ParryCircle"] ~= false) and (e and e["Parent"])) then
          local j = i()
          local u = w()
          local Y = math["max"](0, u - 0.09)
          local S = math["clamp"](Y * (j["mobileMode"] and 10 or 12), 0, j["mobileMode"] and 1.5 or 1.8)
          local f = math["clamp"]((u - 0.03) * (j["mobileMode"] and 6.5 or 5.5), 0, j["mobileMode"] and 1.8 or 1.5) + S
          local o = j["mobileMode"] and 8.8 or 8.7
          local A =
            math["clamp"](((o + j["platformBonus"]) + j["rangeOffset"]) + f, 6.4, (j["mobileMode"] and 11.6 or 11) + S)
          local K = (jF())["maxRange"]
          if K then
            A = math["min"](A, K)
          end
          local g = T()
          local J = (V ~= nil and V <= A)
          local U, n, Z, R
          if not g then
            U = Color3["fromRGB"](130, 145, 175)
            n = Color3["fromRGB"](190, 200, 220)
            Z = 0.72
            R = 0.55
          elseif J and y then
            U = Color3["fromRGB"](255, 215, 50)
            n = Color3["fromRGB"](255, 252, 225)
            Z = 0.22
            R = 0.02
          elseif J then
            U = Color3["fromRGB"](50, 255, 145)
            n = Color3["fromRGB"](220, 255, 235)
            Z = 0.32
            R = 0.04
          else
            U = Color3["fromRGB"](0, 210, 255)
            n = Color3["fromRGB"](195, 245, 255)
            Z = 0.48
            R = 0.1
          end
          local N = e["Position"] - Vector3["new"](0, 2.65, 0)
          for j = 1, TF, 1 do
            local u = CF[j]
            local Y = N + Vector3["new"](u[1] * A, 0, u[2] * A)
            local e = N + Vector3["new"](u[3] * A, 0, u[4] * A)
            local S = Mc(kF, j, "fAst_ParryRngGlow_", 4, d, F)
            local f = Mc(mF, j, "fAst_ParryRngCore_", 5, d, F)
            uc(S, Y, e, 0.28, 0.08, U, Z)
            uc(f, Y, e, 0.08, 0.06, n, R)
          end
        else
          Bc()
        end
        if not S or not f then
          Pc()
          return
        end
        if tF then
          tF["Visible"] = false
        end
        local o = f["CFrame"]["LookVector"]
        local A = Vector3["new"](o["X"], 0, o["Z"])
        if A["Magnitude"] < 0.01 then
          A = Vector3["new"](0, 0, -1)
        else
          A = A["Unit"]
        end
        local K = (I["CustomRedStain"] == true)
        local g = K
            and Color3["fromRGB"](I["RedStainColorR"] or 180, I["RedStainColorG"] or 70, I["RedStainColorB"] or 255)
          or nil
        if I["KillerAttackWarning"] then
          local j = f["Position"] - Vector3["new"](0, 2.65, 0)
          local u = 3.2
          local Y = K and g or (y and Color3["fromRGB"](255, 15, 35) or Color3["fromRGB"](255, 35, 65))
          local e = K and g:Lerp(Color3["new"](1, 1, 1), y and 0.72 or 0.55)
            or (y and Color3["fromRGB"](255, 240, 195) or Color3["fromRGB"](255, 210, 220))
          local S = HF
          for S = 1, S, 1 do
            local f = aF[S]
            local V = j + Vector3["new"](f[1] * u, 0, f[2] * u)
            local o = j + Vector3["new"](f[3] * u, 0, f[4] * u)
            local A = Mc(XF, S, "fAst_AtkRing_", 6, d, F)
            local K = Mc(OF, S, "fAst_Facing_", 5, d, F)
            uc(A, V, o, 0.36, 0.1, Y, y and 0.35 or 0.52)
            uc(K, V, o, 0.09, 0.07, e, y and 0.02 or 0.08)
          end
          local V = f:FindFirstChild("fAst_KillerNeonLight")
          if V and V["Enabled"] then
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
          local j = f:FindFirstChild("fAst_KillerNeonLight")
          if j then
            j["Enabled"] = false
          end
        end
        if I["KillerFacingLine"] then
          local j = 16
          local u = (f["Position"] + Vector3["new"](0, 0.55, 0)) + A * 1
          local Y = u + A * j
          local S = false
          if e and (e["Parent"] and (V and V <= 70)) then
            local j =
              Vector3["new"](e["Position"]["X"] - f["Position"]["X"], 0, e["Position"]["Z"] - f["Position"]["Z"])
            if j["Magnitude"] > 0.1 and j["Unit"]:Dot(A) >= 0.86 then
              S = true
            end
          end
          local o = (y or S)
          local J = K and g or (o and Color3["fromRGB"](255, 0, 20) or Color3["fromRGB"](255, 25, 40))
          local U = K and g:Lerp(Color3["new"](1, 1, 1), o and 0.75 or 0.45)
            or (o and Color3["fromRGB"](255, 225, 225) or Color3["fromRGB"](255, 95, 105))
          local n = o and 0.28 or 0.22
          local Z = o and 0.11 or 0.085
          local R = Mc(qF, 1, "fAst_LookLine_", 7, d, F)
          local N = Mc(qF, 2, "fAst_LookLine_", 8, d, F)
          uc(R, u, Y, n, 0.09, J, o and 0.22 or 0.3)
          uc(N, u, Y, Z, 0.06, U, 0.02)
          local G = Vector3["new"](-A["Z"], 0, A["X"])
          local c = 2
          local D = 1.05
          local x = Y - A * c
          local s = x - G * D
          local I = x + G * D
          local L = Mc(qF, 3, "fAst_LookLine_", 7, d, F)
          local h = Mc(qF, 4, "fAst_LookLine_", 8, d, F)
          local W = Mc(qF, 5, "fAst_LookLine_", 7, d, F)
          local v = Mc(qF, 6, "fAst_LookLine_", 8, d, F)
          uc(L, Y, s, n * 0.9, 0.08, J, o and 0.22 or 0.3)
          uc(h, Y, s, Z * 0.9, 0.06, U, 0.02)
          uc(W, Y, I, n * 0.9, 0.08, J, o and 0.22 or 0.3)
          uc(v, Y, I, Z * 0.9, 0.06, U, 0.02)
        else
          for j, u in ipairs(qF) do
            if u then
              u["Visible"] = false
            end
          end
        end
      end
      local function oc(j)
        if not j or rc[j] then
          return
        end
        task["defer"](pcall, V, j)
        local u = {}
        rc[j] = u
        local function Y(j)
          if j then
            table["insert"](u, j)
            table["insert"](c, j)
          end
        end
        local function F()
          if
            j:GetAttribute("IsStunned") == true
            or j:GetAttribute("IsCarrying") == true
            or j:GetAttribute("IsCarried") == true
            or IF(j)
          then
            return true
          end
          local u = j:FindFirstChild("CheckInterractable")
          if u then
            if
              u:GetAttribute("isVaulting") == true
              or u:GetAttribute("isBreakingPallet") == true
              or u:GetAttribute("isBreakingGen") == true
            then
              return true
            end
          end
          return false
        end
        local function d(u, Y, d)
          if F() or IF(j) then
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
          local S = e and e:FindFirstChild("HumanoidRootPart")
          local f = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"] or j:FindFirstChild("Head")
          if S and f then
            local F = dF(S, f)
            if F and (F <= hF(j, f, S, u, Y, d) and AF(f, S, F, d)) then
              uF(f["Position"], f)
            end
          end
        end
        pcall(function()
          local u = setmetatable({}, { ["__mode"] = "k" })
          local F = U[j]
          local e = false
          if not F then
            F = { ["list"] = {}, ["at"] = tick(), ["scanning"] = true }
            U[j] = F
            e = true
          end
          local function S(e)
            if not vF(e) or u[e] then
              return
            end
            u[e] = true
            if not table["find"](F["list"], e) then
              table["insert"](F["list"], e)
            end
            local S = e["Enabled"]
            local f = (e:GetPropertyChangedSignal("Enabled")):Connect(function()
              local u = e["Enabled"]
              if u and not S then
                n[j] = tick()
                d(true)
              end
              S = u
            end)
            Y(f)
          end
          if e then
            task["spawn"](function()
              task["wait"]()
              if not j or not j["Parent"] then
                return
              end
              bF(j, 0.0008, function(j)
                if j and (j["Parent"] and j:IsA("Trail")) then
                  S(j)
                end
              end)
              F["at"] = tick()
              F["scanning"] = false
            end)
          else
            for j, u in ipairs(F["list"]) do
              if u and u["Parent"] then
                S(u)
              end
            end
          end
          local f = j["DescendantAdded"]:Connect(function(j)
            if j:IsA("Trail") then
              S(j)
            end
          end)
          Y(f)
        end)
        pcall(function()
          for B, P in ipairs({ "IsAttacking", "Attacking", "ChainsawRushActive" }) do
            local M = (j:GetAttributeChangedSignal(P)):Connect(function()
              if j:GetAttribute(P) == true then
                d(true)
              end
            end)
            Y(M)
          end
          local u = (j:GetAttributeChangedSignal("Mask")):Connect(function()
            G[j] = tick()
          end)
          Y(u)
          local F = (j:GetAttributeChangedSignal("ActionState")):Connect(function()
            local u = j:GetAttribute("ActionState")
            if type(u) == "string" and #u > 0 then
              local j = u:lower()
              if
                (j:find("attack") or j:find("swing") or j:find("slash") or j:find("stab"))
                and not (
                  j:find("throw")
                  or j:find("bottle")
                  or j:find("poison")
                  or j:find("reload")
                  or j:find("hold")
                  or j:find("charge")
                  or j:find("frenzy")
                  or j:find("uncloak")
                  or j:find("stalk")
                  or j:find("pursuit")
                )
              then
                d(true)
              end
            end
          end)
          Y(F)
        end)
        local e = false
        local function S(u)
          if not u or e then
            return
          end
          e = true
          local F = u["AnimationPlayed"]:Connect(function(u)
            if not I["AutoParry"] then
              return
            end
            if t(N) then
              return
            end
            local Y, F, e = FF(u, j)
            if Y and not e then
              if
                not F
                and (
                  (u["WeightTarget"] or 1) <= 0.01 and ((u["WeightCurrent"] or 0) <= 0.01 and (u["Speed"] or 0) == 0)
                )
              then
                return
              end
              d(false, not F, false)
            elseif not e and (not u["Looped"] and (u["Length"] or 0) == 0) then
              task["defer"](function()
                if I["AutoParry"] and (u["IsPlaying"] and (j and j["Parent"])) then
                  local B, P, M = FF(u, j)
                  if B and not M then
                    d(false, not P, false)
                  end
                end
              end)
            end
          end)
          Y(F)
        end
        local f = j:FindFirstChildOfClass("Humanoid")
        local y = f and f:FindFirstChildOfClass("Animator")
        if y then
          S(y)
        else
          local u = j["DescendantAdded"]:Connect(function(j)
            if j:IsA("Animator") and not e then
              S(j)
            end
          end)
          Y(u)
        end
        local o = j["AncestryChanged"]:Connect(function(u, Y)
          if not Y then
            local u = rc[j]
            if type(u) == "table" then
              for j, B in ipairs(u) do
                pcall(function()
                  B:Disconnect()
                end)
              end
            elseif u then
              pcall(function()
                u:Disconnect()
              end)
            end
            rc[j] = nil
            U[j] = nil
            Z[j] = nil
          end
        end)
        Y(o)
      end
      pcall(function()
        local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("PlaySoundClient")
        if j and j:IsA("RemoteEvent") then
          local u = {
            ["114893943870491"] = true,
            ["70901451546445"] = true,
            ["89569674194238"] = true,
            ["109162624866997"] = true,
            ["134448224935338"] = true,
            ["106733623297543"] = true,
            ["94316462593710"] = true,
          }
          table["insert"](
            c,
            j["OnClientEvent"]:Connect(function(j, Y, F, d, e, y, V, A)
              if not I["AutoParry"] or t(N) then
                return
              end
              if typeof(Y) ~= "Instance" or not Y:IsA("BasePart") then
                return
              end
              local K = (tostring(j or "")):match("%d+")
              local g = (K and u[K]) == true
              if not g then
                return
              end
              local J = Y:FindFirstAncestorOfClass("Model")
              if not J or J == N["Character"] then
                return
              end
              local U = o:GetPlayerFromCharacter(J)
              local n = (U and (U ~= N and t(U))) or ((not U) and Yc(J))
              if not n then
                return
              end
              if J:GetAttribute("IsStunned") == true or J:GetAttribute("IsCarrying") == true or IF(J) then
                return
              end
              Z[J] = tick()
              pcall(function()
                local j = J:FindFirstChildOfClass("Humanoid")
                local u = j and j:FindFirstChildOfClass("Animator")
                if u then
                  for j, u in ipairs(u:GetPlayingAnimationTracks()) do
                    if not u["Looped"] and ((u["TimePosition"] or 0) <= 0.25 and u["Animation"]) then
                      local j = u["Animation"]["AnimationId"]:match("%d+")
                      if j and (not f[j] and not S[j]) then
                        lc[j] = true
                      end
                    end
                  end
                end
              end)
              if not T() then
                return
              end
              local R = N["Character"]
              local G = R and R:FindFirstChild("HumanoidRootPart")
              local c = J:FindFirstChild("HumanoidRootPart") or J["PrimaryPart"]
              if G and c then
                local j = dF(G, c)
                if j and (j <= hF(J, c, G, true, false) and AF(c, G, j)) then
                  uF(c["Position"], c)
                end
              end
            end)
          )
        end
        local u = J:FindFirstChild("Remotes")
          and (J["Remotes"]:FindFirstChild("Killers") and J["Remotes"]["Killers"]:FindFirstChild("Masked"))
        local Y = u and u:FindFirstChild("alexattack")
        if Y and Y:IsA("RemoteEvent") then
          table["insert"](
            c,
            Y["OnClientEvent"]:Connect(function()
              if not I["AutoParry"] or t(N) then
                return
              end
              local j, u = Sc()
              if not j or not u then
                return
              end
              if j:GetAttribute("IsStunned") == true or j:GetAttribute("IsCarrying") == true or IF(j) then
                return
              end
              Z[j] = tick()
              pcall(function()
                local u = j:FindFirstChildOfClass("Humanoid")
                local Y = u and u:FindFirstChildOfClass("Animator")
                if Y then
                  for j, u in ipairs(Y:GetPlayingAnimationTracks()) do
                    if not u["Looped"] and ((u["TimePosition"] or 0) <= 0.25 and u["Animation"]) then
                      local j = u["Animation"]["AnimationId"]:match("%d+")
                      if j and (not f[j] and not S[j]) then
                        lc[j] = true
                      end
                    end
                  end
                end
              end)
              if not T() then
                return
              end
              local Y = N["Character"]
              local F = Y and Y:FindFirstChild("HumanoidRootPart")
              if F then
                local Y = dF(F, u)
                if Y and (Y <= hF(j, u, F, true, false) and AF(u, F, Y)) then
                  uF(u["Position"], u)
                end
              end
            end)
          )
        end
      end)
      local Ac = {}
      local Kc = 0
      local gc = 0
      local Jc = 0
      local Uc = false
      Tc = function()
        if not I["AutoParry"] then
          return
        end
        local j = tick()
        local u = a()
        local Y = Uc and 0 or (u and 0.033 or 0.02)
        if Y > 0 and (j - gc) < Y then
          return
        end
        gc = j
        Uc = false
        if t(N) then
          return
        end
        local F = N["Character"]
        local d = F and F:FindFirstChild("HumanoidRootPart")
        if not d then
          return
        end
        local e = false
        local S = T()
        local f = F:FindFirstChildOfClass("Humanoid")
        local y = F:FindFirstChild("CheckInterractable")
        local V = F:GetAttribute("Knocked") == true
          or F:GetAttribute("IsCarried") == true
          or F:GetAttribute("IsHooked") == true
          or (
            y
            and (
              y:GetAttribute("isVaulting")
              or y:GetAttribute("isSliding")
              or y:GetAttribute("isRepairing")
              or y:GetAttribute("isHealing")
              or y:GetAttribute("isUnhooking")
            )
          )
        for u, Y in ipairs(o:GetPlayers()) do
          if Y ~= N and (t(Y) and Y["Character"]) then
            e = true
            local u = Y["Character"]
            if not rc[u] then
              oc(u)
            end
            local y = u:FindFirstChild("HumanoidRootPart") or u["PrimaryPart"] or u:FindFirstChild("Head")
            if y then
              local Y = dF(d, y)
              if Y and (Y <= 45 and not K) then
                O()
              end
              local e = ZF(u)
              if Y and Y <= (e and 38 or 28) then
                Uc = true
              end
              local o = jF()
              if
                not o["onlyEquipped"]
                and (
                  Y and (Y <= 28 and (not V and (f and (f["EquipTool"] and (j - Jc) >= (Y <= 18 and 0.25 or 0.75)))))
                )
              then
                local u, Y = z(F)
                if u and (not Y and u:IsA("Tool")) then
                  Jc = j
                  pcall(function()
                    f:EquipTool(u)
                  end)
                end
              end
              if S and (Y and (Y <= (e and 30 or 19) and AF(y, d, Y))) then
                local j = u:FindFirstChildOfClass("Humanoid")
                local F = j and j:FindFirstChildOfClass("Animator")
                local e, S, f = EF(u, F, true)
                if e and (Y <= hF(u, y, d, true, S, f) and (not f or AF(y, d, Y, true))) then
                  uF(y["Position"], y)
                  return
                end
              end
            end
          end
        end
        if e or not S then
          return
        end
        local A = tick()
        if (A - Kc) > 4 then
          Kc = A
          table["clear"](Ac)
          for j, u in ipairs(workspace:GetChildren()) do
            if
              u:IsA("Model")
              and (
                u ~= F
                and (
                  u["Name"] ~= "Map"
                  and (
                    u["Name"] ~= "GameMap"
                    and (
                      u:FindFirstChildOfClass("Humanoid")
                      and (
                        u:FindFirstChild("Killer")
                        or u:FindFirstChild("Lookscriptkiller")
                        or R:HasTag(u, "Killer")
                        or u:GetAttribute("MorphedKiller") ~= nil
                        or u:GetAttribute("RankedMorphedKiller") ~= nil
                      )
                    )
                  )
                )
              )
            then
              table["insert"](Ac, u)
            end
          end
        end
        for j, u in ipairs(Ac) do
          if u and u["Parent"] then
            if not rc[u] then
              oc(u)
            end
            local j = u:FindFirstChild("HumanoidRootPart") or u["PrimaryPart"] or u:FindFirstChild("Head")
            if j then
              local Y = dF(d, j)
              if Y and (Y <= 45 and not K) then
                O()
              end
              if Y and Y <= 28 then
                Uc = true
              end
              if Y and (Y <= 18 and AF(j, d, Y)) then
                local F = u:FindFirstChildOfClass("Humanoid") or u:FindFirstChildOfClass("AnimationController")
                local e = F and F:FindFirstChildOfClass("Animator")
                local S, f = e and EF(u, e, true)
                if S and Y <= hF(u, j, d, false, f) then
                  uF(j["Position"], j)
                  return
                end
              end
            end
          end
        end
      end
      local nc = game:GetService("HttpService")
      local Zc = nil
      local Rc = nil
      local Nc = nil
      local Gc = false
      local cc = 0
      local Dc = 0
      local xc = nil
      local sc = 0
      local function Ic()
        if Zc and Zc["Parent"] then
          return Zc, Rc
        end
        local j = J:FindFirstChild("Remotes")
        local u = j and j:FindFirstChild("Pallet")
        if u then
          local j = u:FindFirstChild("PalletDropEvent")
          if j and j:IsA("RemoteEvent") then
            Zc = j
          end
          local Y = u:FindFirstChild("Dropbindable")
          if Y and Y:IsA("BindableEvent") then
            Rc = Y
          end
        end
        return Zc, Rc
      end
      local function Lc()
        if Gc then
          return Nc
        end
        Gc = true
        pcall(function()
          local j = J:FindFirstChild("Modules")
          local u = j and j:FindFirstChild("Survivors")
          local Y = u and u:FindFirstChild("PalletDropTargeting")
          if Y and Y:IsA("ModuleScript") then
            Nc = require(Y)
          end
        end)
        return Nc
      end
      task["spawn"](function()
        task["wait"](1.2)
        pcall(Lc)
      end)
      local function hc(j, u, Y)
        local F = j["CFrame"]:PointToObjectSpace(u)
        local d = (j["Size"]["X"] * 0.5) * Y
        local e = (j["Size"]["Z"] * 0.5) * Y
        local S = j["Size"]["Y"] * 0.55
        return math["abs"](F["X"]) <= d and (math["abs"](F["Z"]) <= e and math["abs"](F["Y"]) <= S)
      end
      ac = function()
        I["AutoPalletStun"] = false
        return
      end
      local function Wc()
        if not I["AutoPalletStun"] or t(N) then
          return
        end
        local j = tick()
        local u = a() and 0.05 or 0.033
        if (j - cc) < u then
          return
        end
        cc = j
        if (j - Dc) < 0.65 then
          return
        end
        local Y = N["Character"]
        local F = Y and Y:FindFirstChild("HumanoidRootPart")
        local d = Y and Y:FindFirstChildOfClass("Humanoid")
        if
          not Y
          or not F
          or not d
          or d["Health"] <= 1
          or Y:GetAttribute("Knocked") == true
          or Y:GetAttribute("IsCarried") == true
          or Y:GetAttribute("IsHooked") == true
          or Y:GetAttribute("Trapped") == true
          or Y:GetAttribute("Rooted") == true
          or Y:GetAttribute("Dying") == true
          or N:GetAttribute("IsDead") == true
          or R:HasTag(F, "doing action")
        then
          return
        end
        local e = Y:FindFirstChild("CheckInterractable")
        if e then
          if
            e:GetAttribute("isDroppingPallet")
            or e:GetAttribute("isVaulting")
            or e:GetAttribute("isSliding")
            or e:GetAttribute("isRepairing")
            or e:GetAttribute("isHealing")
            or e:GetAttribute("isUnhooking")
            or e:GetAttribute("isExiting")
          then
            return
          end
        end
        local S, f = Sc()
        if not S or not f or not f["Parent"] then
          return
        end
        if
          S:GetAttribute("IsStunned") == true
          or S:GetAttribute("Pursuit") == true
          or S:GetAttribute("LakeMist") == true
        then
          return
        end
        if ((F["Position"] - f["Position"]))["Magnitude"] > 22 then
          return
        end
        local y, V = Ic()
        if not y then
          return
        end
        local o = {}
        local A = xc
        if not A or (j - sc) >= 1.5 then
          local u, Y = pcall(function()
            return R:GetTagged("PalletPoint")
          end)
          if u and type(Y) == "table" then
            A = Y
            xc = Y
            sc = j
          else
            return
          end
        end
        local K = {}
        for j, u in ipairs(A) do
          if u and (u["Parent"] and u:IsA("BasePart")) then
            local j = u["Parent"]
            local Y = (j["Name"] == "Intact" and (j["Parent"] and j["Parent"]:IsA("Model"))) and j["Parent"] or j
            if Y and Y:IsA("Model") then
              local j = Y:FindFirstChild("Intact")
              local d = j and j:FindFirstChild("Pallet")
              local e = (tostring(Y:GetAttribute("State") or Y:GetAttribute("PalletState") or "")):lower()
              local S = (e ~= "dropped" and (e ~= "broken" and e ~= "falling"))
                and (not d or not d:IsA("BasePart") or d["CanCollide"] == true)
              if S then
                local j = u["Position"] - F["Position"]
                if math["abs"](j["Y"]) <= 5.5 and j["Magnitude"] <= 9.2 then
                  local j = K[Y]
                  if not j then
                    j = {}
                    K[Y] = j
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
            if ((u["Position"] - F["Position"]))["Magnitude"] <= 6.2 then
              Y = true
              break
            end
          end
          if not Y and #u >= 2 then
            local j = u[1]["Position"]
            local d = u[2]["Position"] - j
            local e = d:Dot(d)
            if e > 0.01 then
              local u = j + d * math["clamp"](((F["Position"] - j)):Dot(d) / e, 0, 1)
              if ((F["Position"] - u))["Magnitude"] < 3.8 then
                Y = true
              end
            end
          end
          if Y then
            o[j] = u
          end
        end
        local g = w()
        local J = f["AssemblyLinearVelocity"] or Vector3["zero"]
        local U = Vector3["new"](J["X"], 0, J["Z"])
        local n = S:FindFirstChildOfClass("Humanoid")
        local Z = n and n:FindFirstChildOfClass("Animator")
        local G = EF(S, Z, false)
        local c = G
          or (U["Magnitude"] >= 22.5)
          or (n and n["WalkSpeed"] >= 23)
          or (S:GetAttribute("IsAttacking") == true)
          or (S:GetAttribute("Attacking") == true)
        local D = math["clamp"](g + 0.22, 0.2, 0.38)
        local x = c and math["clamp"](g + 0.3, 0.28, 0.48) or D
        local s = U
        if c and U["Magnitude"] < 26 then
          local j = f["CFrame"]["LookVector"]
          local u = Vector3["new"](j["X"], 0, j["Z"])
          local Y = (U["Magnitude"] > 1 and U["Unit"]) or (u["Magnitude"] > 0.05 and u["Unit"])
          if Y then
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
          local f = u:FindFirstChild("hitbox") or u:FindFirstChild("HitBox")
          if f and f:IsA("BasePart") then
            local u = math["huge"]
            for j, Y in ipairs(S) do
              local d = ((Y["Position"] - F["Position"]))["Magnitude"]
              if d < u then
                u = d
              end
            end
            local o = (u < math["huge"]) and math["clamp"](u / 26, 0, 0.08) or 0
            local A = math["min"](x + o, c and 0.52 or 0.42)
            local K = Vector3["new"](f["Position"]["X"] - L["X"], 0, f["Position"]["Z"] - L["Z"])
            local g = K["Magnitude"]
            local J = (s["Magnitude"] > 1.5) and ((g <= v) and (g < 2.2 or K["Unit"]:Dot(s["Unit"]) > 0.55))
            local U = hc(f, L, h)
            if not U and J then
              for j, B in ipairs({ 0.25, 0.5, 0.75, 1 }) do
                local P = L + s * (A * B)
                if hc(f, P, W) then
                  U = true
                  break
                end
              end
            end
            if U then
              local u = nil
              local f = Lc()
              if f and type(f["choose"]) == "function" then
                local j, Y = pcall(f["choose"], S, F["Position"], d["MoveDirection"], F["AssemblyLinearVelocity"], nil)
                if j and typeof(Y) == "Instance" then
                  u = Y
                end
              end
              if not u then
                local j = math["huge"]
                for Y, d in ipairs(S) do
                  local e = ((d["Position"] - F["Position"]))["Magnitude"]
                  if e < j then
                    j = e
                    u = d
                  end
                end
              end
              if u then
                Dc = j
                local S = nc:GenerateGUID(false)
                if e then
                  pcall(function()
                    e:SetAttribute("isDroppingPallet", true)
                    e:SetAttribute("PalletDropRequestId", S)
                  end)
                end
                pcall(function()
                  y:FireServer(u, F["Position"], d["MoveDirection"], S, Y)
                end)
                if V then
                  pcall(function()
                    V:Fire(u, S)
                  end)
                end
                return
              end
            end
          end
        end
      end
      table["insert"](
        c,
        N["CharacterAdded"]:Connect(function(j)
          L()
          _G["_fAstParryActiveUntil"] = 0
          u = 0
          Y = false
          if K and K["tool"] then
            local u = K["tool"]
            if not u["Parent"] or (j and (not u:IsDescendantOf(j) and not u:IsDescendantOf(N))) then
              K = nil
            end
          end
          task["delay"](1.5, function()
            if I["AutoParry"] and (N["Character"] == j and X(j)) then
              pcall(O)
            end
          end)
          task["delay"](3.5, function()
            if I["AutoParry"] and (N["Character"] == j and (not K and X(j))) then
              pcall(O)
            end
          end)
        end)
      )
      for j, u in ipairs(o:GetPlayers()) do
        if u ~= N then
          if t(u) and u["Character"] then
            oc(u["Character"])
          end
          local j = u["CharacterAdded"]:Connect(function(j)
            task["wait"](0.5)
            if j["Parent"] and t(u) then
              oc(j)
              return
            end
            task["wait"](1.5)
            if j["Parent"] and t(u) then
              oc(j)
            end
          end)
          table["insert"](c, j)
        end
      end
      local vc = o["PlayerAdded"]:Connect(function(j)
        local u = j["CharacterAdded"]:Connect(function(u)
          task["wait"](0.5)
          if t(j) then
            oc(u)
          end
        end)
        table["insert"](c, u)
      end)
      table["insert"](c, vc)
    end)()
  end
  do
    (function()
      local j = false
      local u = 0
      local Y = 0
      local F = 0
      local d = 0
      local e = Vector3["zero"]
      local S = {}
      local f = "100014992013740"
      local y = "75613723058031"
      local V =
        { ["100014992013740"] = true, ["75613723058031"] = true, ["86213737463907"] = true, ["100395868673407"] = true }
      local function g(u)
        local Y = N["Character"]
        if not Y then
          return
        end
        local F = Y:FindFirstChildOfClass("Humanoid")
        if not F or F["Health"] <= 1 then
          return
        end
        if not u and K:IsKeyDown(Enum["KeyCode"]["LeftControl"]) then
          return
        end
        pcall(function()
          local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Mechanics")
          local Y = j and j:FindFirstChild("ChangeAttribute")
          if Y and Y:IsA("RemoteEvent") then
            Y:FireServer("Crouchingserver", u)
          end
          local F = j and j:FindFirstChild("Crouch")
          if F and F:IsA("RemoteEvent") then
            F:FireServer(u)
          end
        end)
        pcall(function()
          local j = K:IsKeyDown(Enum["KeyCode"]["LeftShift"])
          if u then
            Y:SetAttribute("Sprinting", false)
            Y:SetAttribute("Crouching", true)
            if Y:GetAttribute("Knocked") ~= true and Y:GetAttribute("IsStunned") ~= true then
              F["WalkSpeed"] = 0
            end
            F:Move(Vector3["zero"], false)
            local j = Y:FindFirstChild("HumanoidRootPart")
            if j then
              local u = j["AssemblyLinearVelocity"]
              j["AssemblyLinearVelocity"] = Vector3["new"](0, u["Y"], 0)
            end
          else
            Y:SetAttribute("Crouching", false)
            if j then
              Y:SetAttribute("Sprinting", true)
            end
            local u = tonumber(Y:GetAttribute("speedboost")) or 1
            local d = (j and 17 or 10) * math["max"](u, 1)
            if F["WalkSpeed"] < d and (Y:GetAttribute("Knocked") ~= true and Y:GetAttribute("IsStunned") ~= true) then
              F["WalkSpeed"] = d
            end
          end
        end)
        pcall(function()
          local j = N:FindFirstChild("PlayerGui")
          local Y = j and j:FindFirstChild("Survivor-mob")
          local F = Y and Y:FindFirstChild("Controls")
          if F then
            for j, Y in ipairs(F:QueryDescendants("ImageButton")) do
              if Y:IsA("ImageButton") and (Y["Name"]:lower()):find("crouch") then
                Y["ImageColor3"] = u and Color3["fromRGB"](255, 255, 255) or Color3["fromRGB"](170, 170, 170)
              end
            end
          end
        end)
        if not u then
          task["delay"](0.12, function()
            if j or K:IsKeyDown(Enum["KeyCode"]["LeftControl"]) then
              return
            end
            local u = N["Character"]
            local Y = u and u:FindFirstChildOfClass("Humanoid")
            if not u or not Y or Y["Health"] <= 1 then
              return
            end
            if u:GetAttribute("Crouching") == true then
              pcall(function()
                u:SetAttribute("Crouching", false)
                local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Mechanics")
                local Y = j and j:FindFirstChild("ChangeAttribute")
                if Y and Y:IsA("RemoteEvent") then
                  Y:FireServer("Crouchingserver", false)
                end
              end)
            end
            pcall(function()
              local j = K:IsKeyDown(Enum["KeyCode"]["LeftShift"])
              if j then
                u:SetAttribute("Sprinting", true)
              end
              local F = tonumber(u:GetAttribute("speedboost")) or 1
              local d = (j and 17 or 10) * math["max"](F, 1)
              if Y["WalkSpeed"] < d and (u:GetAttribute("Knocked") ~= true and u:GetAttribute("IsStunned") ~= true) then
                Y["WalkSpeed"] = d
              end
            end)
          end)
        end
      end
      local U = 0
      local n = 0
      local Z = 0
      local R = 0
      local D = 1.45
      local function x()
        local j = tonumber(I["AutoCrouchRange"])
        if not j then
          return 150
        end
        return math["clamp"](j, 25, 150)
      end
      local function s()
        if not I["AutoCrouchDodge"] then
          return false
        end
        if t(N) then
          return false
        end
        local j = N["Character"]
        if not j then
          return false
        end
        local u = j:FindFirstChildOfClass("Humanoid")
        if not u or u["Health"] <= 1 then
          return false
        end
        if
          j:GetAttribute("Knocked") == true
          or j:GetAttribute("IsCarried") == true
          or j:GetAttribute("IsHooked") == true
          or j:GetAttribute("Trapped") == true
          or j:GetAttribute("Immobile") == true
          or j:GetAttribute("IsStunned") == true
          or j:GetAttribute("AC_ServerAnchor") == true
          or j:GetAttribute("Dying") == true
          or N:GetAttribute("IsDead") == true
        then
          return false
        end
        local Y = j:FindFirstChild("CheckInterractable")
        if
          Y
          and (
            Y:GetAttribute("isVaulting")
            or Y:GetAttribute("isSliding")
            or Y:GetAttribute("isDroppingPallet")
            or Y:GetAttribute("isRepairing")
            or Y:GetAttribute("isHealing")
            or Y:GetAttribute("isUnhooking")
            or Y:GetAttribute("isExiting")
          )
        then
          return false
        end
        return true
      end
      local function L(F, d)
        if not s() then
          return
        end
        local e = math["clamp"](F or 0.45, 0.28, D)
        local S = tick()
        if type(d) == "number" and d > 0.08 then
          if j or S < n then
            return
          end
          local u = math["min"](d, 2)
          local Y = S + u
          if R > S and Y >= (R - 0.05) then
            return
          end
          Z = Z + 1
          R = Y
          local F = Z
          task["delay"](u, function()
            if Z ~= F then
              return
            end
            R = 0
            L(e, 0)
          end)
          return
        end
        if j then
          local j = U + D
          u = math["min"](math["max"](u, S + e), j)
          return
        end
        if S < n then
          return
        end
        Z = Z + 1
        R = 0
        Y = S
        local f = N["Character"]
        if f and (f:GetAttribute("Crouching") == true and not j) then
          return
        end
        j = true
        U = S
        u = S + e
        g(true)
      end
      local function h(Y, S)
        if not s() then
          return
        end
        local f = tick()
        if (f - F) < 1.35 then
          return
        end
        local y = N["Character"]
        local V = y and y:FindFirstChild("HumanoidRootPart")
        if not V or not Y then
          return
        end
        local o = Vector3["new"](S["X"], 0, S["Z"])
        if o["Magnitude"] < 0.05 then
          local j = Y["CFrame"]["LookVector"]
          o = Vector3["new"](j["X"], 0, j["Z"])
        end
        if o["Magnitude"] < 0.05 then
          return
        end
        o = o["Unit"]
        local A = V["Position"] - Y["Position"]
        local K = Vector3["new"](A["X"], 0, A["Z"])
        local J = K:Dot(o)
        local U = K - o * J
        if U["Magnitude"] > 8.5 then
          return
        end
        local n = (Vector3["new"](-o["Z"], 0, o["X"]))["Unit"]
        local Z = -n
        local R = (U:Dot(n) >= 0) and n or Z
        local G = -R
        local c = RaycastParams["new"]()
        c["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
        c["FilterDescendantsInstances"] = { y }
        c["IgnoreWater"] = true
        local D = R
        local x = workspace:Raycast(V["Position"], R * 7.5, c)
        if x then
          local j = workspace:Raycast(V["Position"], G * 7.5, c)
          if not j or j["Distance"] > x["Distance"] then
            D = G
          end
        end
        if j then
          j = false
          u = 0
          g(false)
        end
        F = f
        e = D
        d = f + 0.22
      end
      local function W(j)
        local u = math["huge"]
        local Y = nil
        local F = math["huge"]
        local d = nil
        for e, S in ipairs(o:GetPlayers()) do
          if S ~= N and (t(S) and S["Character"]) then
            local e = S["Character"]
            local f = e:FindFirstChild("HumanoidRootPart") or e["PrimaryPart"]
            if f then
              local y = ((j - f["Position"]))["Magnitude"]
              if y < F then
                F = y
                d = f
              end
              local V = (e:GetAttribute("MorphedKiller") == "Abysswalker")
                or (e:GetAttribute("RankedMorphedKiller") == "Abysswalker")
                or (e:GetAttribute("Abysswalker") == true)
                or (S:GetAttribute("SelectedKiller") == "Abysswalker")
                or (S:GetAttribute("RoundKiller") == "Abysswalker")
                or (S:GetAttribute("RankedKiller") == "Abysswalker")
                or (e:FindFirstChild("Wave") ~= nil)
              if V and y < u then
                u = y
                Y = f
              end
            end
          end
        end
        if Y then
          return u, Y
        end
        return F, d
      end
      local function v(j)
        if not j or not (j:IsA("Model") or j:IsA("BasePart")) then
          return false
        end
        local u = workspace["CurrentCamera"]
        if u and j:IsDescendantOf(u) then
          return false
        end
        local Y = j["Name"]:lower()
        if
          Y:find("^fast_")
          or Y:find("walkwave")
          or Y:find("jumpwave")
          or Y:find("bodyaura")
          or Y:find("auravisual")
        then
          return false
        end
        if
          Y == "wave"
          or Y:find("slashwave")
          or Y:find("darkwave")
          or Y:find("abysswave")
          or Y:find("severance")
          or Y:find("bladewave")
          or (Y:find("wave") and (not Y:find("water") and (not Y:find("sound") and not Y:find("ui"))))
          or (Y:find("corrupt") and Y:find("slash"))
        then
          return true
        end
        return false
      end
      local function E(j)
        if j:IsA("BasePart") then
          return j["Position"], j["CFrame"]
        elseif j:IsA("Model") then
          local u, Y = pcall(j["GetPivot"], j)
          if u and typeof(Y) == "CFrame" then
            return Y["Position"], Y
          end
        end
        return nil, nil
      end
      pcall(function()
        local j = J:FindFirstChild("Remotes")
          and (J["Remotes"]:FindFirstChild("Killers") and J["Remotes"]["Killers"]:FindFirstChild("Abysswalker"))
        if not j then
          return
        end
        for u, Y in ipairs({ "SlashStartAC" }) do
          local F = j:FindFirstChild(Y)
          if F and F:IsA("RemoteEvent") then
            local j = (Y == "SlashStartAC")
            table["insert"](
              c,
              F["OnClientEvent"]:Connect(function()
                if not s() then
                  return
                end
                local u = N["Character"]
                local Y = u and u:FindFirstChild("HumanoidRootPart")
                if not Y then
                  return
                end
                local F = x()
                local d, e = W(Y["Position"])
                if not e or d > math["min"](135, F) then
                  return
                end
                local S = Y["Position"] - e["Position"]
                local f = Vector3["new"](S["X"], 0, S["Z"])
                local y = Vector3["new"](e["CFrame"]["LookVector"]["X"], 0, e["CFrame"]["LookVector"]["Z"])
                local V = (f["Magnitude"] > 0.05 and y["Magnitude"] > 0.05) and f["Unit"]:Dot(y["Unit"]) or 0
                local o = (d <= 10) or (V > 0.35)
                if not o then
                  return
                end
                if d > 6 then
                  local j = RaycastParams["new"]()
                  j["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
                  j["FilterDescendantsInstances"] = { u, e["Parent"] }
                  j["IgnoreWater"] = true
                  local F =
                    workspace:Raycast(e["Position"] + Vector3["new"](0, 1.5, 0), (Y["Position"] - e["Position"]), j)
                  if
                    F and (F["Instance"] and (F["Instance"]["CanCollide"] and F["Instance"]["Transparency"] < 0.75))
                  then
                    return
                  end
                end
                local A = math["clamp"]((getLocalPingSeconds and getLocalPingSeconds() or 0.08), 0.04, 0.25)
                local K = 0.42 + A
                if j then
                  if d <= math["min"](55, F) and o then
                    L(1.05, 0)
                  elseif d <= math["min"](95, F) and o then
                    local j = d / 65
                    L(1.05, math["max"](0, j - K))
                  end
                elseif o then
                  local j = d / 60
                  if j > (K + 0.1) then
                    L(0.95, math["max"](0, j - K))
                  else
                    L(0.95, 0)
                  end
                end
              end)
            )
          end
        end
      end)
      local function X(j)
        return
      end
      table["insert"](c, workspace["ChildAdded"]:Connect(X))
      pcall(function()
        A:UnbindFromRenderStep("fAst_AutoCrouchStop")
      end)
      A:BindToRenderStep("fAst_AutoCrouchStop", Enum["RenderPriority"]["Input"]["Value"] + 6, function()
        if _G["_fAstScriptRunId"] ~= G then
          pcall(function()
            A:UnbindFromRenderStep("fAst_AutoCrouchStop")
          end)
          return
        end
        if not j then
          return
        end
        local u = N["Character"]
        local Y = u and u:FindFirstChildOfClass("Humanoid")
        if u and (Y and Y["Health"] > 1) then
          if u:GetAttribute("Knocked") ~= true and (u:GetAttribute("IsStunned") ~= true and Y["WalkSpeed"] > 0) then
            Y["WalkSpeed"] = 0
          end
          Y:Move(Vector3["zero"], false)
        end
      end)
      local O = 0
      table["insert"](
        c,
        A["Heartbeat"]:Connect(function(Y)
          local F = tick()
          if j then
            if F >= u or (F - U) >= D or not I["AutoCrouchDodge"] then
              j = false
              u = 0
              Z = Z + 1
              R = 0
              n = F + 0.15
              g(false)
            else
              local j = N["Character"]
              if j and j:GetAttribute("Crouching") ~= true then
                pcall(function()
                  j:SetAttribute("Crouching", true)
                end)
              end
            end
          end
          if not s() then
            return
          end
          if a() and (F - O) < 0.033 then
            return
          end
          O = F
          local d = N["Character"]
          local e = d and d:FindFirstChild("HumanoidRootPart")
          if not e then
            return
          end
          local V = (type(Y) == "number" and Y > 0.001) and Y or 0.016666666666666666
          for j, u in pairs(S) do
            if not j["Parent"] or (F - u["spawnedAt"]) > 6 then
              S[j] = nil
            else
              local Y = E(j)
              if Y then
                local j = Y - u["lastPos"]
                u["lastPos"] = Y
                local F = e["Position"] - Y
                local d = F["Magnitude"]
                local S = x()
                if d <= 24 then
                  L(0.55)
                elseif d <= math["min"](130, S) and j["Magnitude"] > 0.08 then
                  local u = j["Unit"]
                  local Y = j["Magnitude"] / V
                  local d = F:Dot(u)
                  if d >= -4 and d <= math["min"](125, S) then
                    local j = ((F - u * d))["Magnitude"]
                    if j <= 18 then
                      local j = d / math["max"](Y, 25)
                      if j <= 0.55 then
                        L(math["clamp"](j + 0.5, 0.5, 1.25))
                      end
                    end
                  end
                end
              end
            end
          end
          if not _G["__fAstAbyssSeen"] then
            _G["__fAstAbyssSeen"] = {}
          end
          local A = _G["__fAstAbyssSeen"]
          local K = 0
          pcall(function()
            K = workspace:GetServerTimeNow()
          end)
          if K <= 0 then
            K = os["time"]()
          end
          for j, u in ipairs(o:GetPlayers()) do
            if u ~= N and (t(u) and u["Character"]) then
              local j = u["Character"]
              local Y = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
              if Y then
                local S = e["Position"] - Y["Position"]
                local V = S["Magnitude"]
                if V <= 160 then
                  local o = (j:GetAttribute("MorphedKiller") == "Abysswalker")
                    or (j:GetAttribute("RankedMorphedKiller") == "Abysswalker")
                    or (j:GetAttribute("Abysswalker") == true)
                    or (u:GetAttribute("SelectedKiller") == "Abysswalker")
                    or (u:GetAttribute("RoundKiller") == "Abysswalker")
                    or (u:GetAttribute("RankedKiller") == "Abysswalker")
                    or (j:FindFirstChild("Wave") ~= nil)
                  local K = Vector3["new"](S["X"], 0, S["Z"])
                  local g = (K["Magnitude"] > 0.01) and K["Unit"] or Vector3["new"](0, 0, 1)
                  local J = Y["CFrame"]["LookVector"]
                  local U = j:GetAttribute("CamLook")
                  local n = (typeof(U) == "Vector3" and U["Magnitude"] > 0.01) and U["Unit"] or J
                  local Z = Y["AssemblyLinearVelocity"]
                  local R = Vector3["new"](Z["X"], 0, Z["Z"])
                  local N = R["Magnitude"]
                  local G = A[j]
                  if not G then
                    G = { ["waveAt"] = 0, ["windupAt"] = 0, ["lastPos"] = Y["Position"], ["lastAt"] = F }
                    A[j] = G
                  end
                  local c = Vector3["zero"]
                  local D = 0
                  local s = F - (G["lastAt"] or F)
                  if G["lastPos"] and (s > 0.005 and s < 0.5) then
                    local j = Y["Position"] - G["lastPos"]
                    c = Vector3["new"](j["X"], 0, j["Z"]) / s
                    D = c["Magnitude"]
                  end
                  G["lastPos"] = Y["Position"]
                  G["lastAt"] = F
                  local I = (D > N) and c or R
                  local h = math["max"](N, D)
                  local W = (h > 2 and I["Unit"]:Dot(g) > 0.25)
                  local v = (V <= 10)
                    or (V > 0.01 and S["Unit"]:Dot(J) > 0.35)
                    or (V > 0.01 and S["Unit"]:Dot(n) > 0.35)
                    or W
                  local function E()
                    if V <= 8 then
                      return true
                    end
                    local u = RaycastParams["new"]()
                    u["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
                    u["FilterDescendantsInstances"] = { d, j }
                    u["IgnoreWater"] = true
                    local F = Y["Position"] + Vector3["new"](0, 3, 0)
                    local S = e["Position"] + Vector3["new"](0, 2.2, 0)
                    local f = workspace:Raycast(F, S - F, u)
                    if
                      f and (f["Instance"] and (f["Instance"]["CanCollide"] and f["Instance"]["Transparency"] < 0.75))
                    then
                      return false
                    end
                    return true
                  end
                  local X = x()
                  local O = false
                  local q = j:FindFirstChildOfClass("Humanoid")
                  local b = (V <= math["min"](46, X) and v) or (V <= math["min"](65, X) and W)
                  local k = (V <= math["min"](95, X) and (v or W))
                  local function m()
                    local j = math["clamp"]((getLocalPingSeconds and getLocalPingSeconds() or 0.08), 0.04, 0.25)
                    local u = 0.42 + j
                    if V <= 55 then
                      L(1.1, 0)
                    else
                      local j = math["max"](h, 55)
                      local Y = V / j
                      if Y > (u + 0.1) then
                        L(1.1, math["max"](0, Y - u))
                      else
                        L(1.1, 0)
                      end
                    end
                  end
                  if not O and (o and k) then
                    local u = (Y:FindFirstChildOfClass("LinearVelocity") ~= nil)
                      or (Y:FindFirstChildOfClass("BodyVelocity") ~= nil)
                      or (j:GetAttribute("Dashing") == true)
                      or (j:GetAttribute("Slashing") == true)
                    if ((N >= 34 and W) or (u and b)) and E() then
                      m()
                      O = true
                    end
                  end
                  if not O and (o and k) then
                    local u = G["slashSnd"]
                    if not u or not u["Parent"] then
                      local d = j:FindFirstChild("Right Arm") or Y
                      u = (d and d:FindFirstChild("abyssSlash")) or Y:FindFirstChild("abyssSlash")
                      if not u and (F - (G["slashSndScanAt"] or 0)) >= 2.5 then
                        G["slashSndScanAt"] = F
                        u = j:FindFirstChild("abyssSlash", true)
                      end
                      G["slashSnd"] = u
                    end
                    if u and (u:IsA("Sound") and (u["IsPlaying"] and (u["TimePosition"] < 1.35 and E()))) then
                      m()
                      O = true
                    end
                  end
                  if not O and (o and V <= math["min"](120, X)) then
                    local j = q and q:FindFirstChildOfClass("Animator")
                    if j then
                      for j, u in ipairs(j:GetPlayingAnimationTracks()) do
                        local Y = u["Animation"]
                          and (u["Animation"]["AnimationId"] and u["Animation"]["AnimationId"]:match("%d+"))
                        local F = ((u["Animation"] and u["Animation"]["Name"] or u["Name"] or "")):lower()
                        local d = (Y == y)
                          or (Y == "100395868673407")
                          or F:find("corrupt")
                          or F:find("wave")
                          or F:find("burst")
                          or F:find("beam")
                          or F:find("ranged")
                        local e = (Y == f)
                          or (Y == "86213737463907")
                          or (
                            o
                            and (
                              F:find("dash")
                              or F:find("leap")
                              or F:find("thrust")
                              or F:find("severance")
                              or F:find("move1")
                            )
                          )
                        if e and (u["TimePosition"] < 1.45 and (k and E())) then
                          m()
                          break
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end)
      )
    end)()
  end
  do
    (function()
      local j = 0
      local u = 0
      local Y = Vector3["zero"]
      local F = RaycastParams["new"]()
      F["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      F["IgnoreWater"] = true
      F["RespectCanCollide"] = true
      local d = nil
      local e = setmetatable({}, { ["__mode"] = "k" })
      local function S()
        if not I["AutoDodgeHidden"] then
          return false
        end
        if t(N) then
          return false
        end
        local j = N["Character"]
        if not j then
          return false
        end
        local u = j:FindFirstChildOfClass("Humanoid")
        if not u or u["Health"] <= 1 then
          return false
        end
        if
          j:GetAttribute("Knocked") == true
          or j:GetAttribute("IsCarried") == true
          or j:GetAttribute("IsHooked") == true
          or j:GetAttribute("Trapped") == true
          or j:GetAttribute("Immobile") == true
          or j:GetAttribute("IsStunned") == true
          or j:GetAttribute("AC_ServerAnchor") == true
          or j:GetAttribute("Dying") == true
          or N:GetAttribute("IsDead") == true
        then
          return false
        end
        local Y = j:FindFirstChild("CheckInterractable")
        if
          Y
          and (
            Y:GetAttribute("isVaulting")
            or Y:GetAttribute("isSliding")
            or Y:GetAttribute("isDroppingPallet")
            or Y:GetAttribute("isRepairing")
            or Y:GetAttribute("isHealing")
            or Y:GetAttribute("isUnhooking")
            or Y:GetAttribute("isExiting")
          )
        then
          return false
        end
        return true
      end
      local function f(j, u)
        if not u then
          return false
        end
        return (u:GetAttribute("MorphedKiller") == "Hidden")
          or (u:GetAttribute("RankedMorphedKiller") == "Hidden")
          or (u:GetAttribute("Hidden") == true)
          or (u:GetAttribute("HiddenPalletLeapCooldownUntil") ~= nil)
          or (
            j
            and (
              j:GetAttribute("SelectedKiller") == "Hidden"
              or j:GetAttribute("RoundKiller") == "Hidden"
              or j:GetAttribute("RankedKiller") == "Hidden"
            )
          )
      end
      local function y(e, S, f, y)
        local V = tick()
        if V < u then
          return
        end
        local o = Vector3["new"](y["X"], 0, y["Z"])
        if o["Magnitude"] < 0.05 then
          local j = f["Position"] - e["Position"]
          o = Vector3["new"](j["X"], 0, j["Z"])
        end
        if o["Magnitude"] < 0.05 then
          return
        end
        o = o["Unit"]
        local A = Vector3["new"](-o["Z"], 0, o["X"])
        local K = -A
        if d ~= S then
          d = S
          F["FilterDescendantsInstances"] = { S }
        end
        local g = f["Position"] + Vector3["new"](0, 0.5, 0)
        local J = workspace:Raycast(g, A * 10, F)
        local U = workspace:Raycast(g, K * 10, F)
        local n = J and J["Distance"] or 10
        local Z = U and U["Distance"] or 10
        local R = Vector3["new"](f["Position"]["X"] - e["Position"]["X"], 0, f["Position"]["Z"] - e["Position"]["Z"])
        local N = R:Dot(A)
        if N > 0.3 then
          n = n + 1.5
        elseif N < -0.3 then
          Z = Z + 1.5
        end
        Y = (n >= Z) and A or K
        j = V + 0.48
        u = V + 0.75
      end
      pcall(function()
        local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("PlaySoundClient")
        if j and j:IsA("RemoteEvent") then
          local u = { ["114893943870491"] = true, ["70901451546445"] = true, ["89569674194238"] = true }
          table["insert"](
            c,
            j["OnClientEvent"]:Connect(function(j, Y, F, d, e, V, A, K)
              if not S() then
                return
              end
              local g = tonumber(K) or 1
              if g < 1.7 then
                return
              end
              local J = (tostring(j or "")):match("%d+")
              if not J or not u[J] then
                return
              end
              if typeof(Y) ~= "Instance" or not Y:IsA("BasePart") then
                return
              end
              local U = Y:FindFirstAncestorOfClass("Model")
              if not U then
                return
              end
              local n = o:GetPlayerFromCharacter(U)
              if not n or n == N or not t(n) or not f(n, U) then
                return
              end
              local Z = N["Character"]
              local R = Z and Z:FindFirstChild("HumanoidRootPart")
              local G = U:FindFirstChild("HumanoidRootPart") or U["PrimaryPart"]
              if R and G then
                local j = R["Position"] - G["Position"]
                local u = j["Magnitude"]
                if u <= 46 and u > 0.1 then
                  local Y = G["CFrame"]["LookVector"]
                  if u <= 16 or j["Unit"]:Dot(Y) >= 0.35 then
                    y(G, Z, R, Y)
                  end
                end
              end
            end)
          )
        end
      end)
      pcall(function()
        local j = J:FindFirstChild("Remotes")
        local u = j and j:FindFirstChild("Killers")
        local Y = u and u:FindFirstChild("Hidden")
        if Y then
          for j, u in ipairs(Y:GetChildren()) do
            local Y = u["Name"]:lower()
            if
              u:IsA("RemoteEvent")
              and (
                Y == "m2"
                or Y:find("m2start")
                or Y:find("leap")
                or Y:find("dash")
                or Y:find("lunge")
                or Y:find("pounce")
              )
            then
              table["insert"](
                c,
                u["OnClientEvent"]:Connect(function()
                  if not S() then
                    return
                  end
                  local j = N["Character"]
                  local u = j and j:FindFirstChild("HumanoidRootPart")
                  if not u then
                    return
                  end
                  for Y, F in ipairs(o:GetPlayers()) do
                    if F ~= N and (t(F) and (F["Character"] and f(F, F["Character"]))) then
                      local Y = F["Character"]:FindFirstChild("HumanoidRootPart") or F["Character"]["PrimaryPart"]
                      if Y then
                        local F = u["Position"] - Y["Position"]
                        local d = F["Magnitude"]
                        if d <= 42 and d > 0.1 then
                          local e = Y["CFrame"]["LookVector"]
                          if d <= 16 or F["Unit"]:Dot(e) >= 0.3 then
                            y(Y, j, u, e)
                            return
                          end
                        end
                      end
                    end
                  end
                end)
              )
            end
          end
        end
      end)
      pcall(function()
        A:UnbindFromRenderStep("fAst_HiddenDodgeMove")
      end)
      _G["__fAstItemRemotesHooked"] = nil
      _G["__fAstItemIconCache"] = {}
      if _G["__fAstItemESP"] then
        for j, u in pairs(_G["__fAstItemESP"]) do
          if u["box"] then
            pcall(function()
              u["box"]:Destroy()
            end)
          end
          _G["__fAstItemESP"][j] = nil
        end
      end
      local V = false
      A:BindToRenderStep("fAst_HiddenDodgeMove", Enum["RenderPriority"]["Input"]["Value"] + 5, function()
        local u = N["Character"]
        local F = u and u:FindFirstChildOfClass("Humanoid")
        if not I["AutoDodgeHidden"] or tick() >= j or not u or not F or not S() then
          if V then
            V = false
            j = 0
            if F then
              F:Move(Vector3["zero"], false)
            end
          end
          return
        end
        V = true
        local d = tonumber(u:GetAttribute("speedboost")) or 1
        local e = 17 * math["max"](d, 1)
        if F["WalkSpeed"] < e then
          F["WalkSpeed"] = e
        end
        F:Move(Y, false)
      end)
      local K = 0
      table["insert"](
        c,
        A["Heartbeat"]:Connect(function()
          if not I["AutoDodgeHidden"] then
            j = 0
            return
          end
          local Y = tick()
          if Y < j or Y < u then
            return
          end
          if a() and (Y - K) < 0.033 then
            return
          end
          K = Y
          local F = N["Character"]
          local d = F and F:FindFirstChild("HumanoidRootPart")
          local V = F and F:FindFirstChildOfClass("Humanoid")
          if not F or not d or not V or not S() then
            return
          end
          for j, u in ipairs(o:GetPlayers()) do
            if u ~= N and (t(u) and u["Character"]) then
              local j = u["Character"]
              if f(u, j) then
                local u = j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"]
                if u then
                  local S = d["Position"] - u["Position"]
                  local f = S["Magnitude"]
                  if f <= 46 and f > 0.2 then
                    local V = u["AssemblyLinearVelocity"]
                    local o = Vector3["new"](V["X"], 0, V["Z"])
                    local A = o["Magnitude"]
                    local K = u["CFrame"]["LookVector"]
                    local g = Vector3["new"](S["X"], 0, S["Z"])
                    local J = (g["Magnitude"] > 0.05) and g["Unit"] or Vector3["new"](0, 0, 1)
                    local U = (A >= 16) and o["Unit"] or Vector3["new"](K["X"], 0, K["Z"])
                    local n = (f <= 14) or (U["Magnitude"] > 0.05 and U["Unit"]:Dot(J) >= 0.4)
                    if n then
                      local S = (j:GetAttribute("Leap") == true)
                        or (j:GetAttribute("Dashing") == true)
                        or (j:GetAttribute("IsLunging") == true)
                        or (j:GetAttribute("LungeActive") == true)
                      local V = (u:FindFirstChildOfClass("LinearVelocity") ~= nil)
                        or (u:FindFirstChildOfClass("BodyVelocity") ~= nil)
                      local o = j:GetAttribute("ActionState")
                      local K = false
                      if type(o) == "string" and #o > 0 then
                        local j = o:lower()
                        if
                          (j:find("leap") or j:find("dash") or j:find("lunge") or j:find("pounce"))
                          and not (j:find("hold") or j:find("charge"))
                        then
                          K = true
                        end
                      end
                      local g = false
                      local J = false
                      if not _G["_fAstHiddenAnimTick"] or (Y - _G["_fAstHiddenAnimTick"]) >= 0.03 then
                        _G["_fAstHiddenAnimTick"] = Y
                        local u = false
                        local F = j:FindFirstChildOfClass("Humanoid")
                        local d = F and F:FindFirstChildOfClass("Animator")
                        if d then
                          for j, Y in ipairs(d:GetPlayingAnimationTracks()) do
                            local F = Y["Animation"] and Y["Animation"]["AnimationId"] or ""
                            if F:find("98163597193511", 1, true) then
                              u = true
                              if (Y["TimePosition"] or 0) >= 0.48 and f <= 46 then
                                J = true
                              end
                              break
                            elseif F:find("113255068724446", 1, true) or F:find("73426590603915", 1, true) then
                              u = true
                              break
                            end
                          end
                        end
                        g = (e[j] == true and (not u and f <= 32))
                        e[j] = u
                      end
                      if J or S or V or K or A >= 23 or g then
                        y(u, F, d, U)
                        return
                      end
                    end
                  end
                end
              end
            end
          end
        end)
      )
    end)()
  end
  local Cc
  do
    Cc = function()
      return
    end
  end
  local function ic()
    if not dc() then
      return
    end
    iF()
    Yc()
    if not I["HookHatchESP"] then
      for j in pairs(u) do
        if j:find("^Hook_") or j:find("^Hatch_") or j:find("^Gate_") then
          Pc(j)
        end
      end
    end
    local j = tick()
    while (_G["_fAstMapSpawningUntil"] or 0) > tick() and (tick() - j) < 3 do
      task["wait"](0.35)
    end
    local Y =
      workspace:FindFirstChild("Map")
      or workspace:FindFirstChild("GameMap")
      or workspace:FindFirstChild("Mazes")
      or workspace
    local F = workspace:FindFirstChild("Mazes")
    local d = (Y and Y:FindFirstChild("resources")) or workspace:FindFirstChild("resources")
    if _G["_fAstFallbackScannedMapRef"] ~= Y then
      _G["_fAstFallbackScannedMapRef"] = Y
      _G["_fAstMapFirstSeenAt"] = tick()
      _G["_fAstFallbackGenDone"] = false
      _G["_fAstFallbackPalletDone"] = false
      _G["_fAstFallbackVaultDone"] = false
    end
    local e = (tick() - (_G["_fAstMapFirstSeenAt"] or 0)) >= 3.2
    local function S(j, u)
      if not j or not j["Parent"] or j == workspace then
        return
      end
      bF(j, 0.0015, u)
    end
    local function f(j)
      if not j or not j["Parent"] then
        return 0
      end
      local u = j:GetAttribute("RepairProgress")
      if u ~= nil then
        return tonumber(u) or 0
      end
      if j["Parent"] and j["Parent"]:GetAttribute("RepairProgress") ~= nil then
        return tonumber(j["Parent"]:GetAttribute("RepairProgress")) or 0
      end
      for j, u in ipairs(j:GetChildren()) do
        if u:GetAttribute("RepairProgress") ~= nil then
          return tonumber(u:GetAttribute("RepairProgress")) or 0
        end
      end
      return 0
    end
    local y = {}
    local V = {}
    local function A(j)
      if not j then
        return
      end
      if j:IsA("BasePart") then
        j = j:FindFirstAncestorOfClass("Model")
      end
      if j and (j:IsA("Model") and (j["Parent"] and not V[j])) then
        V[j] = true
        table["insert"](y, j)
      end
    end
    if I["GenESP"] then
      pcall(function()
        for j, B in ipairs(R:GetTagged("Generator")) do
          A(B)
        end
        for j, u in ipairs(R:GetTagged("GeneratorPoint")) do
          if u["Parent"] and u["Parent"]:IsA("Model") then
            A(u["Parent"])
          end
        end
      end)
      for j, u in ipairs({ d, Y }) do
        if u then
          for j, B in ipairs({ "Generators", "Generator", "Gens", "gens" }) do
            local P = u:FindFirstChild(B)
            if P then
              for j, B in ipairs(P:GetChildren()) do
                A(B)
              end
            end
          end
        end
      end
      if #y == 0 and (e and not _G["_fAstFallbackGenDone"]) then
        for j, u in ipairs({ Y, F }) do
          S(u, function(j)
            if j:IsA("Model") then
              local u = j["Name"]:lower()
              if
                u == "generator"
                or u:find("generator")
                or j:GetAttribute("RepairProgress") ~= nil
                or j:FindFirstChild("GeneratorBody")
                or j:FindFirstChild("GeneratorPoint1")
              then
                A(j)
              end
            end
          end)
        end
        if #y > 0 then
          _G["_fAstFallbackGenDone"] = true
        end
      end
    end
    local K = 0
    local function g()
      K = K + 1
      task["wait"]()
    end
    for j, Y in ipairs(y) do
      if Y:IsA("Model") then
        local j = Ac(Y, "Gen_")
        if not u[j] then
          g()
          local u = Y:FindFirstChild("HitBox", true)
            or Y:FindFirstChild("RootPart", true)
            or Y:FindFirstChild("GeneratorBody", true)
            or Y["PrimaryPart"]
            or Y:FindFirstChildWhichIsA("BasePart", true)
          local F = f(Y)
          local d = (F >= 100 and "Gen [100% ✓]") or string["format"]("Gen [%d%%]", math["floor"](F))
          local e = uc(j, Y, d, I["GenColor"], Vector3["new"](0, 4, 0), false, u)
          if e then
            if e["highlight"] then
              e["highlight"]["Enabled"] = I["GenESP"]
            end
            if e["selectionBox"] then
              e["selectionBox"]["Visible"] = I["GenESP"]
            end
            if e["label"] then
              e["label"]["Visible"] = I["GenESP"] and (I["ShowName"] or I["ShowDistance"])
            end
            e["customUpdate"] = function()
              local j = f(Y)
              local u, F, d
              local S = t(N)
              if j >= 100 then
                u = Color3["fromRGB"](45, 255, 115)
                F = "100% ✓"
                d = "Gen [100% ✓]"
              elseif S and j >= 80 then
                u = Color3["fromRGB"](255, 20, 120)
                F = string["format"]("%d%%", math["floor"](j))
                d = string["format"]("🔥 Gen [%s]", F)
              elseif S and j > 50 then
                u = Color3["fromRGB"](255, 65, 65)
                F = string["format"]("%d%%", math["floor"](j))
                d = string["format"]("⚠ Gen [%s]", F)
              elseif j > 0 then
                u = Color3["fromRGB"](255, 185, 40)
                F = string["format"]("%d%%", math["floor"](j))
                d = string["format"]("Gen [%s]", F)
              else
                u = I["GenColor"]
                F = "0%"
                d = "Gen [0%]"
              end
              e["genPctText"] = F
              if e["highlight"] then
                if e["highlight"]["FillColor"] ~= u then
                  e["highlight"]["FillColor"] = u
                end
                if e["highlight"]["OutlineColor"] ~= u then
                  e["highlight"]["OutlineColor"] = u
                end
              end
              if e["selectionBox"] then
                pcall(function()
                  if e["selectionBox"]["Color3"] ~= u then
                    e["selectionBox"]["Color3"] = u
                  end
                end)
              end
              if e["label"] then
                pcall(function()
                  if e["label"]["TextColor3"] ~= u then
                    e["label"]["TextColor3"] = u
                  end
                end)
              end
              return d
            end
          end
        end
      end
    end
    local function J(j)
      if not j or not j:IsA("Model") or not j["Parent"] or j == Y or j == workspace or j == F then
        return false
      end
      if j:GetAttribute("_fAstValidPallet") == true then
        return true
      end
      local u = j["Name"]:lower()
      if
        u == "intact"
        or u == "broken"
        or u == "pallet_broken"
        or u == "model"
        or u == "map"
        or u == "gamemap"
        or u == "mazes"
        or u == "resources"
        or u == "buildings"
        or u == "props"
        or u == "walls"
        or u == "floors"
        or u == "decor"
        or u == "environment"
        or u == "foliage"
      then
        return false
      end
      local d, e = pcall(function()
        return R:HasTag(j, "pallet")
      end)
      if d and e then
        pcall(function()
          j:SetAttribute("_fAstValidPallet", true)
        end)
        return true
      end
      if
        j:FindFirstChild("Intact")
        and (j:FindFirstChild("Broken") or j:FindFirstChild("hitbox") or j:FindFirstChild("HitBox"))
      then
        pcall(function()
          j:SetAttribute("_fAstValidPallet", true)
        end)
        return true
      end
      if
        j:FindFirstChild("PalletPoint")
        or j:FindFirstChild("PalletPointSlide")
        or j:FindFirstChild("PrimaryPartPallet")
      then
        pcall(function()
          j:SetAttribute("_fAstValidPallet", true)
        end)
        return true
      end
      if j:GetAttribute("PalletState") ~= nil then
        pcall(function()
          j:SetAttribute("_fAstValidPallet", true)
        end)
        return true
      end
      return false
    end
    for j, u in pairs(u) do
      if j:find("^Pallet_") and not J(u["target"]) then
        Pc(j)
      end
    end
    local U = {}
    local n = {}
    local function Z(j)
      if not j or not j["Parent"] then
        return
      end
      local u = j
      if u:IsA("BasePart") then
        u = u:FindFirstAncestorOfClass("Model")
      end
      if u and u:IsA("Model") then
        local j = u["Name"]:lower()
        if (j == "intact" or j == "broken") and (u["Parent"] and u["Parent"]:IsA("Model")) then
          u = u["Parent"]
        end
      end
      if u and (not n[u] and J(u)) then
        n[u] = true
        table["insert"](U, u)
      end
    end
    if I["PalletESP"] then
      pcall(function()
        for j, B in ipairs(R:GetTagged("pallet")) do
          Z(B)
        end
        for j, B in ipairs(R:GetTagged("PalletPoint")) do
          Z(B)
        end
        for j, B in ipairs(R:GetTagged("PalletPointSlide")) do
          Z(B)
        end
      end)
      for j, u in ipairs({ d, Y }) do
        if u then
          for j, B in ipairs({ "Pallets", "pallets", "Pallet" }) do
            local P = u:FindFirstChild(B)
            if P then
              for j, B in ipairs(P:GetChildren()) do
                Z(B)
              end
            end
          end
        end
      end
      if #U == 0 and (e and not _G["_fAstFallbackPalletDone"]) then
        for j, u in ipairs({ Y, F }) do
          S(u, function(j)
            if j:IsA("Model") and J(j) then
              Z(j)
            end
          end)
        end
        if #U > 0 then
          _G["_fAstFallbackPalletDone"] = true
        end
      end
    end
    for j, Y in ipairs(U) do
      if Y:IsA("Model") then
        local j = Ac(Y, "Pallet_")
        local F = Y:FindFirstChild("Broken")
        local d = F and (F:FindFirstChild("Pallet_Broken") or F:FindFirstChildWhichIsA("BasePart", true))
        local e = Y:FindFirstChild("Intact")
        local S = e and (e:FindFirstChild("Pallet") or e:FindFirstChildWhichIsA("BasePart", true))
        local f = (Y:GetAttribute("Broken") == true)
          or (Y:GetAttribute("PalletState") == "Broken")
          or (Y:GetAttribute("Destroyed") == true)
          or (d and d["Transparency"] < 0.5)
          or (S and (S["Transparency"] >= 0.95 and F ~= nil))
        if f then
          Pc(j)
        elseif not u[j] then
          g()
          local u = S
            or Y["PrimaryPart"]
            or Y:FindFirstChild("hitbox", true)
            or Y:FindFirstChild("HitBox", true)
            or Y:FindFirstChildWhichIsA("BasePart", true)
          local F = uc(j, Y, "Pallet", I["PalletColor"], Vector3["new"](0, 2, 0), false, u)
          if F then
            if F["highlight"] then
              F["highlight"]["Enabled"] = I["PalletESP"]
            end
            if F["boxAdornment"] then
              F["boxAdornment"]["Visible"] = I["PalletESP"]
            end
            if F["selectionBox"] then
              F["selectionBox"]["Visible"] = I["PalletESP"]
            end
            if F["label"] then
              F["label"]["Visible"] = I["PalletESP"] and (I["ShowName"] or I["ShowDistance"])
            end
          end
        end
      end
    end
    local G = {}
    local c = {}
    local function D(j)
      if not j or not j["Parent"] then
        return
      end
      local u = nil
      if j:IsA("BasePart") then
        u = j
      elseif j:IsA("ValueBase") and (j["Parent"] and j["Parent"]:IsA("BasePart")) then
        u = j["Parent"]
      elseif j:IsA("Model") then
        u = j:FindFirstChild("VaultTrigger", true)
          or j:FindFirstChild("Bottom", true)
          or j:FindFirstChildWhichIsA("BasePart", true)
      end
      if u and (u:IsA("BasePart") and not c[u]) then
        c[u] = true
        table["insert"](G, u)
      end
    end
    if I["WindowESP"] or I["WallXray"] then
      pcall(function()
        for j, B in ipairs(R:GetTagged("VaultPoint")) do
          D(B)
        end
      end)
      if #G == 0 and (e and not _G["_fAstFallbackVaultDone"]) then
        for j, u in ipairs({ Y, F }) do
          S(u, function(j)
            if j:IsA("BasePart") and j["Name"] == "VaultTrigger" then
              D(j)
            end
          end)
        end
        if #G > 0 then
          _G["_fAstFallbackVaultDone"] = true
        end
      end
    end
    local x = {}
    local s = {}
    local L = {}
    for j, u in ipairs(G) do
      local F = u["Size"]
      if F["Y"] <= 20 and (F["X"] <= 25 and (F["Z"] <= 25 and F["Y"] >= 0.2)) then
        local j = u["Parent"]
        local F = u
        local d = nil
        if j and (j:IsA("Model") and (j ~= Y and j ~= workspace)) then
          local u = j["Name"]:lower()
          local Y = j:FindFirstChild("Bottom")
          if Y and Y:IsA("BasePart") then
            F = Y
            d = j
          elseif u == "window" or u:find("window") or u:find("vault") then
            d = j
          end
        end
        if d then
          if not s[d] then
            s[d] = true
            table["insert"](L, F["Position"])
            table["insert"](x, F)
          end
        else
          local j = F["Position"]
          local u = false
          for Y, F in ipairs(L) do
            if ((F - j))["Magnitude"] < 6.8 then
              u = true
              break
            end
          end
          if not u then
            table["insert"](L, j)
            table["insert"](x, F)
          end
        end
      end
    end
    _G["_fAstWindowPositions"] = L
    if I["WindowESP"] then
      for j, Y in ipairs(x) do
        local F = Ac(Y, "Window_")
        if not u[F] then
          g()
          local j = uc(F, Y, "Window", I["WindowColor"], Vector3["new"](0, 2, 0), true, Y)
          if j then
            if j["boxAdornment"] then
              j["boxAdornment"]["Visible"] = I["WindowESP"]
            end
            if j["selectionBox"] then
              j["selectionBox"]["Visible"] = I["WindowESP"]
            end
            if j["label"] then
              j["label"]["Visible"] = I["WindowESP"] and (I["ShowName"] or I["ShowDistance"])
            end
          end
        end
      end
    end
    local h = {}
    if I["HalloweenESP"] then
      pcall(function()
        local j = R:GetTagged("pumpkin")
        for j, u in ipairs(j) do
          local Y = (u:IsA("Model") and u) or u["Parent"]
          if Y and (Y["Parent"] and not table["find"](h, Y)) then
            table["insert"](h, Y)
          end
        end
      end)
      if #h == 0 then
        if Y and Y:FindFirstChild("Pumpkins") then
          for j, u in ipairs(Y["Pumpkins"]:GetChildren()) do
            if not table["find"](h, u) then
              table["insert"](h, u)
            end
          end
        end
        if workspace:FindFirstChild("Lobby") then
          for j, u in ipairs(workspace["Lobby"]:GetChildren()) do
            if (u["Name"]:lower()):find("pumpkin") and not table["find"](h, u) then
              table["insert"](h, u)
            end
          end
        end
      end
    end
    for j, Y in ipairs(h) do
      if Y and Y["Parent"] then
        local j = Ac(Y, "Halloween_")
        local F = Y:FindFirstChild("HB")
          or Y:FindFirstChild("vfx")
          or Y:FindFirstChildWhichIsA("BasePart")
          or (Y:IsA("BasePart") and Y)
        if F and not u[j] then
          g()
          local u = uc(j, Y, "🎃 Pumpkin", I["HalloweenColor"], Vector3["new"](0, 2.5, 0), false, F)
          if u then
            if u["highlight"] then
              u["highlight"]["Enabled"] = I["HalloweenESP"]
            end
            if u["boxAdornment"] then
              u["boxAdornment"]["Visible"] = I["HalloweenESP"]
            end
            if u["selectionBox"] then
              u["selectionBox"]["Visible"] = I["HalloweenESP"]
            end
            if u["label"] then
              u["label"]["Visible"] = I["HalloweenESP"] and (I["ShowName"] or I["ShowDistance"])
            end
          end
        end
      end
    end
    local W = {}
    if I["TrapESP"] then
      pcall(function()
        for j, u in ipairs(R:GetTagged("BearTrap")) do
          if u and u:IsDescendantOf(workspace) then
            local j = (u:IsA("Model") and u) or u:FindFirstAncestorOfClass("Model") or u
            local Y = nil
            local F = j
            while F and F ~= workspace do
              if F:IsA("Model") and F:FindFirstChildOfClass("Humanoid") then
                Y = F
                break
              end
              F = F["Parent"]
            end
            if not Y and not table["find"](W, j) then
              table["insert"](W, j)
            end
          end
        end
      end)
    end
    for j, Y in ipairs(W) do
      if Y and Y["Parent"] then
        local j = Ac(Y, "Trap_")
        local F = (
          Y:IsA("Model")
          and (Y["PrimaryPart"] or Y:FindFirstChild("HitBox", true) or Y:FindFirstChildWhichIsA("BasePart", true))
        ) or (Y:IsA("BasePart") and Y)
        if F and not u[j] then
          g()
          local u = uc(j, Y, "BearTrap", I["TrapColor"], Vector3["new"](0, 1.8, 0), false, F)
          if u then
            u["espType"] = "Trap"
            if u["highlight"] then
              u["highlight"]["Enabled"] = I["TrapESP"]
            end
            if u["selectionBox"] then
              u["selectionBox"]["Visible"] = I["TrapESP"]
            end
            if u["label"] then
              u["label"]["Visible"] = I["TrapESP"] and (I["ShowName"] or I["ShowDistance"])
            end
          end
        end
      end
    end
    if I["HookHatchESP"] then
      local j = {}
      local F = {}
      local d = {}
      local e = 0
      local S = {}
      for j, u in ipairs(o:GetPlayers()) do
        local Y = u["Team"] and u["Team"]["Name"]:lower() or ""
        if not t(u) and (not Y:find("spectator") and not Y:find("lobby")) then
          local j = u["Character"]
          local Y = j and j:FindFirstChild("HumanoidRootPart")
          local F = j and j:FindFirstChildOfClass("Humanoid")
          local d = (u:GetAttribute("IsDead") == true) or (u:GetAttribute("Dead") == true) or (F and F["Health"] <= 0)
          if j and (Y and (Y["Position"]["Y"] <= 500 and not d)) then
            e = e + 1
            local d = (j:GetAttribute("Knocked") == true)
              or (j:GetAttribute("IsCarried") == true)
              or (F and F["MoveDirection"]["Magnitude"] > 0.1)
            local f = not d
              and (
                (j:GetAttribute("IsHooked") == true)
                or (j:GetAttribute("Hooked") == true)
                or (u:GetAttribute("IsHooked") == true)
                or R:HasTag(j, "Hooked")
                or R:HasTag(u, "Hooked")
              )
            if f and u ~= N then
              table["insert"](S, { ["player"] = u, ["char"] = j, ["hrp"] = Y })
            end
          end
        end
      end
      local f = t(N)
      local y = Color3["fromRGB"](255, 42, 52)
      local V = {}
      local A = {}
      if #S > 0 or f then
        if not _G["__fAstHookPoleCache"] then
          _G["__fAstHookPoleCache"] = setmetatable({}, { ["__mode"] = "k" })
        end
        local j = _G["__fAstHookPoleCache"]
        local function u(u)
          if not u or not u:IsA("Model") or A[u] then
            return
          end
          local Y = j[u]
          if not Y or not Y["Parent"] then
            g()
            local F, d = nil, -1
            for j, u in ipairs(u:QueryDescendants("BasePart")) do
              if u:IsA("BasePart") and u["Transparency"] < 0.85 then
                local j = u["Name"]:lower()
                if not j:find("hitbox") and (not j:find("point") and not j:find("trigger")) then
                  local j = u["Size"]["Y"]
                  if j > d then
                    d = j
                    F = u
                  end
                end
              end
            end
            Y = F or u["PrimaryPart"] or u:FindFirstChildWhichIsA("BasePart", true)
            if Y then
              j[u] = Y
            end
          end
          if Y then
            A[u] = true
            table["insert"](V, { ["model"] = u, ["part"] = Y })
          end
        end
        for j, Y in ipairs(R:GetTagged("Spike")) do
          if Y:IsA("Model") then
            u(Y)
          elseif Y["Parent"] and Y["Parent"]:IsA("Model") then
            u(Y["Parent"])
          end
        end
        for j, Y in ipairs(R:GetTagged("HookPoint")) do
          local F = Y:IsA("Model") and Y or (Y["Parent"] and (Y["Parent"]:IsA("Model") and Y["Parent"]))
          if F then
            u(F)
          end
        end
        local F = Y and Y:FindFirstChild("Hooks")
        if F then
          for j, Y in ipairs(F:GetChildren()) do
            if Y:IsA("Model") then
              u(Y)
            end
          end
        end
      end
      for Y, F in ipairs(S) do
        local d, e, S = nil, nil, 12
        for j, u in ipairs(V) do
          local Y = ((u["part"]["Position"] - F["hrp"]["Position"]))["Magnitude"]
          if Y < S then
            S = Y
            d = u["model"]
            e = u["part"]
          end
        end
        if d and e then
          local Y = d
          local S = e
          local V = Ac(Y, "Hook_")
          j[V] = true
          local o = F["player"]["DisplayName"] or F["player"]["Name"]
          local A = "HOOK: " .. o
          local K = f and y or I["HookColor"]
          local g = u[V]
          if not g then
            local j = uc(V, Y, A, K, Vector3["new"](0, 4.5, 0), false, S)
            if j then
              j["espType"] = "Hook"
              j["alwaysShowLabel"] = true
              if j["highlight"] then
                j["highlight"]["FillColor"] = K
                j["highlight"]["OutlineColor"] = Color3["fromRGB"](255, 255, 255)
                j["highlight"]["FillTransparency"] = 0.35
                j["highlight"]["Enabled"] = true
              end
              if j["label"] then
                j["label"]["TextColor3"] = K
                j["label"]["Visible"] = true
              end
            end
          else
            g["baseText"] = A
            g["alwaysShowLabel"] = true
            if g["highlight"] then
              g["highlight"]["FillColor"] = K
            end
            if g["label"] then
              g["label"]["TextColor3"] = K
            end
          end
        end
      end
      if f then
        local function Y(j, u)
          if not j then
            return
          end
          if j["_hookStyled"] == u and (j["highlight"] and j["highlight"]["Parent"]) then
            return
          end
          j["espType"] = "Hook"
          j["alwaysShowLabel"] = true
          if j["selectionBox"] then
            pcall(function()
              j["selectionBox"]:Destroy()
            end)
            j["selectionBox"] = nil
          end
          if j["boxAdornment"] then
            pcall(function()
              j["boxAdornment"]:Destroy()
            end)
            j["boxAdornment"] = nil
          end
          if not j["highlight"] or not j["highlight"]["Parent"] then
            local Y = Instance["new"]("Highlight")
            Y["Name"] = "fAst_HookHL"
            Y["Adornee"] = u
            Y["DepthMode"] = Enum["HighlightDepthMode"]["AlwaysOnTop"]
            Y["Parent"] = iF() or u
            j["highlight"] = Y
          elseif j["highlight"]["Adornee"] ~= u then
            j["highlight"]["Adornee"] = u
          end
          j["highlight"]["FillColor"] = Color3["fromRGB"](255, 35, 45)
          j["highlight"]["OutlineColor"] = Color3["fromRGB"](255, 115, 120)
          j["highlight"]["FillTransparency"] = 0.55
          j["highlight"]["OutlineTransparency"] = 0
          j["highlight"]["Enabled"] = false
          if j["label"] then
            j["label"]["TextColor3"] = Color3["fromRGB"](255, 65, 75)
            j["label"]["TextSize"] = 11
            j["label"]["Visible"] = true
          end
          j["_hookStyled"] = u
        end
        for F, d in ipairs(V) do
          local e = Ac(d["model"], "Hook_")
          if not j[e] then
            j[e] = true
            local F = math["max"](3.6, (d["part"]["Size"]["Y"] * 0.5) + 1.2)
            local S = u[e]
            if not S then
              g()
              local j = uc(e, d["model"], "Hook", y, Vector3["new"](0, F, 0), false, d["part"])
              Y(j, d["model"])
            else
              S["baseText"] = "Hook"
              S["offset"] = Vector3["new"](0, F, 0)
              Y(S, d["model"])
            end
          end
        end
      end
      local K = {}
      pcall(function()
        for j, u in ipairs(R:GetTagged("Hatch")) do
          table["insert"](K, u)
        end
      end)
      for j, u in ipairs({ Y, workspace }) do
        if u then
          for j, u in ipairs(u:GetChildren()) do
            table["insert"](K, u)
          end
        end
      end
      for j, Y in ipairs(K) do
        if Y and (Y["Parent"] and (Y:IsA("Model") or Y:IsA("BasePart"))) then
          local j = Y["Name"]:lower()
          if j:find("hatch") or j:find("trapdoor") or R:HasTag(Y, "Hatch") then
            local j = Y:IsA("BasePart") and Y or (Y["PrimaryPart"] or Y:FindFirstChildWhichIsA("BasePart", true))
            if j then
              local d = Ac(Y, "Hatch_")
              F[d] = true
              if not u[d] then
                local u = uc(d, Y, "HATCH", I["HatchColor"], Vector3["new"](0, 2.8, 0), false, j)
                if u then
                  u["espType"] = "Hatch"
                  u["alwaysShowLabel"] = true
                  if u["highlight"] then
                    u["highlight"]["FillColor"] = I["HatchColor"]
                    u["highlight"]["OutlineColor"] = Color3["fromRGB"](255, 255, 255)
                    u["highlight"]["FillTransparency"] = 0.3
                    u["highlight"]["Enabled"] = true
                  end
                  if u["label"] then
                    u["label"]["TextColor3"] = I["HatchColor"]
                    u["label"]["Visible"] = true
                  end
                end
              end
            end
          end
        end
      end
      if e <= 1 and not t(N) then
        local j = {}
        pcall(function()
          j = R:GetTagged("Exit")
        end)
        for j, Y in ipairs(j) do
          if Y and Y:IsDescendantOf(workspace) then
            local j = Y:FindFirstAncestorOfClass("Model") or Y
            local F = Y:IsA("BasePart") and Y
              or (j:IsA("Model") and (j["PrimaryPart"] or j:FindFirstChildWhichIsA("BasePart", true)))
            if F then
              local Y = Ac(j, "Gate_")
              d[Y] = true
              if not u[Y] then
                local u = uc(Y, j, "EXIT GATE", I["HatchColor"], Vector3["new"](0, 4, 0), false, F)
                if u then
                  u["espType"] = "Gate"
                  u["alwaysShowLabel"] = true
                  if u["highlight"] then
                    u["highlight"]["FillColor"] = I["HatchColor"]
                    u["highlight"]["OutlineColor"] = Color3["fromRGB"](255, 255, 255)
                    u["highlight"]["FillTransparency"] = 0.4
                    u["highlight"]["Enabled"] = true
                  end
                  if u["label"] then
                    u["label"]["TextColor3"] = I["HatchColor"]
                    u["label"]["Visible"] = true
                  end
                end
              end
            end
          end
        end
      end
      for u in pairs(u) do
        if u:find("^Hook_") and not j[u] then
          Pc(u)
        elseif u:find("^Hatch_") and not F[u] then
          Pc(u)
        elseif u:find("^Gate_") and not d[u] then
          Pc(u)
        end
      end
    end
    pcall(ec)
  end
  local function jg(j, u)
    local function Y(j)
      if type(j) == "string" and (#j > 0 and (j ~= "None" and j ~= "nil")) then
        return j
      end
      return nil
    end
    if u then
      local j = Y(u:GetAttribute("MorphedKiller"))
        or Y(u:GetAttribute("RankedMorphedKiller"))
        or Y(u:GetAttribute("KillerName"))
        or Y(u:GetAttribute("KillerType"))
        or Y(u:GetAttribute("Killer"))
      if j then
        return j
      end
    end
    if j then
      local u = Y(j:GetAttribute("SelectedKiller"))
        or Y(j:GetAttribute("RankedKiller"))
        or Y(j:GetAttribute("KillerName"))
        or Y(j:GetAttribute("KillerType"))
        or Y(j:GetAttribute("Killer"))
      if u then
        return u
      end
    end
    local F = Y(J:GetAttribute("CurrentKiller")) or Y(J:GetAttribute("Killer")) or Y(J:GetAttribute("SelectedKiller"))
    if F then
      return F
    end
    return ""
  end
  local function Bg()
    if not dc() then
      return
    end
    for j, Y in ipairs(o:GetPlayers()) do
      if Y ~= N and Y["Character"] then
        local j = Y["Team"] and Y["Team"]["Name"]:lower() or ""
        if j:find("spectator") or j:find("lobby") then
          continue
        end
        local F = Y["Character"]:FindFirstChild("HumanoidRootPart")
        if F and F["Position"]["Y"] > 500 then
          continue
        end
        if Y:GetAttribute("IsDead") == true or Y:GetAttribute("Dead") == true then
          continue
        end
        local d = Y["Character"]:FindFirstChildOfClass("Humanoid")
        if d and d["Health"] <= 0 then
          continue
        end
        local e = t(Y)
        local S = Ac(Y["Character"], e and "Killer_" or "Surv_")
        local f = Ac(Y["Character"], e and "Surv_" or "Killer_")
        if u[f] then
          Pc(f)
        end
        local y = u[S]
        if y then
          if not y["highlight"] or not y["highlight"]["Parent"] or y["highlight"]["Adornee"] ~= Y["Character"] then
            local j = iF()
            if j then
              if y["highlight"] then
                pcall(function()
                  y["highlight"]:Destroy()
                end)
              end
              local u = Instance["new"]("Highlight")
              u["Name"] = "fAst_HL_" .. S
              if e then
                u["FillColor"] = Color3["fromRGB"](220, 0, 0)
                u["OutlineColor"] = I["KillerColor"]
                u["FillTransparency"] = 0.5
                u["OutlineTransparency"] = 0.02
              else
                u["FillColor"] = I["SurvivorColor"]
                u["OutlineColor"] = I["SurvivorColor"]
                u["FillTransparency"] = 0.76
                u["OutlineTransparency"] = 0.04
              end
              u["DepthMode"] = Enum["HighlightDepthMode"]["AlwaysOnTop"]
              u["Adornee"] = Y["Character"]
              u["Enabled"] = e and (I["KillerESP"] == true) or (I["SurvivorESP"] == true)
              u["Parent"] = j
              y["highlight"] = u
              task["wait"]()
            end
          end
        else
          local j = e and Color3["fromRGB"](255, 0, 0) or I["SurvivorColor"]
          local u = e and jg(Y, Y["Character"]) or ""
          local F = Y["DisplayName"] or Y["Name"]
          local d = e and ((u ~= "" and u) or F) or F
          local f = uc(S, Y["Character"], d, j, Vector3["new"](0, 0.4, 0), false)
          if f then
            f["isPlayer"] = true
            f["player"] = Y
            f["isKiller"] = e
            f["espType"] = e and "Killer" or "Surv"
            if f["highlight"] then
              f["highlight"]["Enabled"] = e and (I["KillerESP"] == true) or (I["SurvivorESP"] == true)
            end
            if e and f["label"] then
              f["label"]["TextColor3"] = Color3["fromRGB"](255, 0, 0)
              f["label"]["Text"] = d
            end
          end
          task["wait"]()
        end
      end
    end
  end
  local Pg
  do
    local j = false
    local u = 0
    Pg = function(Y)
      if Y and Y > 0 then
        u = u + 1
        local j = u
        task["delay"](Y, function()
          if u ~= j then
            return
          end
          Pg(0)
        end)
        return
      end
      if _G["_fAstScanningMap"] then
        j = true
        return
      end
      _G["_fAstScanningMap"] = true
      task["spawn"](function()
        repeat
          j = false
          pcall(ic)
          pcall(Bg)
        until not j
        _G["_fAstScanningMap"] = false
      end)
    end
  end
  local Mg = 0
  local function ug()
    local j = tick()
    if (j - Mg) < 0.75 then
      return
    end
    Mg = j
    local u = (_G["_fAstEspWaveSerial"] or 0) + 1
    _G["_fAstEspWaveSerial"] = u
    for j, Y in ipairs({ 1.2, 4, 8.5, 14 }) do
      task["delay"](Y, function()
        if _G["_fAstEspWaveSerial"] ~= u then
          return
        end
        if dc() then
          Pg(0)
        end
      end)
    end
  end
  pcall(function()
    table["insert"](
      c,
      workspace["ChildAdded"]:Connect(function(j)
        if j and (j["Name"] == "Map" or j["Name"] == "GameMap" or j["Name"] == "Mazes") then
          _G["_fAstFallbackScannedMapRef"] = nil
          _G["_fAstFallbackGenDone"] = false
          _G["_fAstFallbackPalletDone"] = false
          _G["_fAstFallbackVaultDone"] = false
          ug()
        end
      end)
    )
    table["insert"](
      c,
      workspace["ChildRemoved"]:Connect(function(j)
        if j and (j["Name"] == "Map" or j["Name"] == "GameMap" or j["Name"] == "Mazes") then
          _G["_fAstFallbackScannedMapRef"] = nil
          _G["_fAstFallbackGenDone"] = false
          _G["_fAstFallbackPalletDone"] = false
          _G["_fAstFallbackVaultDone"] = false
          pcall(Yc)
        end
      end)
    )
    table["insert"](
      c,
      (J:GetAttributeChangedSignal("RoundInProgress")):Connect(function()
        if J:GetAttribute("RoundInProgress") == true then
          ug()
        end
      end)
    )
    table["insert"](
      c,
      (N:GetPropertyChangedSignal("Team")):Connect(function()
        task["delay"](0.6, function()
          if dc() then
            ug()
          end
        end)
      end)
    )
    local j = { "Generator", "pallet", "VaultPoint", "Hatch" }
    for j, u in ipairs(j) do
      table["insert"](
        c,
        (R:GetInstanceAddedSignal(u)):Connect(function()
          local j = tick()
          if dc() and ((_G["_fAstMapSpawningUntil"] or 0) <= j and (j - (Mg or 0)) >= 7) then
            Pg(0.85)
          end
        end)
      )
    end
    table["insert"](
      c,
      (R:GetInstanceAddedSignal("BearTrap")):Connect(function(j)
        if not I["TrapESP"] or not dc() then
          return
        end
        task["delay"](0.15, function()
          if not I["TrapESP"] or not j or not j["Parent"] or not j:IsDescendantOf(workspace) then
            return
          end
          local Y = (j:IsA("Model") and j) or j:FindFirstAncestorOfClass("Model") or j
          local F = Y
          while F and F ~= workspace do
            if F:IsA("Model") and F:FindFirstChildOfClass("Humanoid") then
              return
            end
            F = F["Parent"]
          end
          local d = Ac(Y, "Trap_")
          if u[d] then
            return
          end
          local e = (
            Y:IsA("Model")
            and (Y["PrimaryPart"] or Y:FindFirstChild("HitBox", true) or Y:FindFirstChildWhichIsA("BasePart", true))
          ) or (Y:IsA("BasePart") and Y)
          if e then
            iF()
            local j = uc(d, Y, "BearTrap", I["TrapColor"], Vector3["new"](0, 1.8, 0), false, e)
            if j then
              j["espType"] = "Trap"
              if j["highlight"] then
                j["highlight"]["Enabled"] = I["TrapESP"]
              end
              if j["selectionBox"] then
                j["selectionBox"]["Visible"] = I["TrapESP"]
              end
              if j["label"] then
                j["label"]["Visible"] = I["TrapESP"] and (I["ShowName"] or I["ShowDistance"])
              end
            end
          end
        end)
      end)
    )
  end)
  local Yg
  do
    local j = {
      ["hitting"] = false,
      ["lastGoal"] = nil,
      ["lastTrapTry"] = 0,
      ["cachedNestedGui"] = nil,
      ["lastNestedScan"] = 0,
      ["remoteActiveUntil"] = 0,
      ["lastRemoteToken"] = nil,
      ["kingScourgeActive"] = false,
      ["kingScourgeEvent"] = nil,
      ["lastGenModel"] = nil,
      ["lastGenPoint"] = nil,
      ["stuckAnchorSince"] = 0,
    }
    local function u(j)
      if not j or not j["Parent"] then
        return true
      end
      if
        j:GetAttribute("Finished") == true
        or j:GetAttribute("Completed") == true
        or j:GetAttribute("Repaired") == true
      then
        return true
      end
      local u = tonumber(j:GetAttribute("RepairProgress")) or tonumber(j:GetAttribute("Progress"))
      if u and u >= 100 then
        return true
      end
      if j["Parent"] then
        local u = tonumber(j["Parent"]:GetAttribute("RepairProgress")) or tonumber(j["Parent"]:GetAttribute("Progress"))
        if u and u >= 100 then
          return true
        end
      end
      for j, u in ipairs(j:GetChildren()) do
        local Y = tonumber(u:GetAttribute("RepairProgress")) or tonumber(u:GetAttribute("Progress"))
        if Y and Y >= 100 then
          return true
        end
      end
      return false
    end
    local function Y(j)
      if not j then
        return
      end
      if type(getconnections) == "function" and (debug and type(debug["getupvalues"]) == "function") then
        pcall(function()
          local function u(j, Y)
            if not j or (type(iscclosure) == "function" and iscclosure(j)) then
              return
            end
            local F, d = pcall(debug["getupvalues"], j)
            if not F or type(d) ~= "table" then
              return
            end
            for j, F in pairs(d) do
              if typeof(F) == "Instance" and F:IsA("Tween") then
                pcall(function()
                  F:Cancel()
                end)
              elseif Y > 0 and type(F) == "function" then
                u(F, Y - 1)
              end
            end
          end
          for j, Y in ipairs(getconnections(j["OnClientEvent"])) do
            u(Y["Function"], 2)
          end
        end)
      end
    end
    local function F(j)
      local u = N:FindFirstChild("PlayerGui")
      local Y = false
      if u and a() then
        local j = u:FindFirstChild("Survivor-mob")
          and (u["Survivor-mob"]:FindFirstChild("Controls") and u["Survivor-mob"]["Controls"]:FindFirstChild("action"))
        if j and j["Visible"] then
          if typeof(getconnections) == "function" then
            pcall(function()
              local u = getconnections(j["MouseButton1Down"])
              if type(u) == "table" and #u > 0 then
                if typeof(firesignal) == "function" then
                  firesignal(j["MouseButton1Down"], 0, 0)
                  Y = true
                  task["delay"](0.03, function()
                    pcall(firesignal, j["MouseButton1Up"], 0, 0)
                  end)
                else
                  for j, B in ipairs(u) do
                    B:Fire(0, 0)
                    Y = true
                  end
                  task["delay"](0.03, function()
                    pcall(function()
                      for j, B in ipairs(getconnections(j["MouseButton1Up"])) do
                        B:Fire(0, 0)
                      end
                    end)
                  end)
                end
              end
            end)
          elseif typeof(firesignal) == "function" then
            pcall(function()
              firesignal(j["MouseButton1Down"], 0, 0)
              Y = true
              task["delay"](0.03, function()
                pcall(firesignal, j["MouseButton1Up"], 0, 0)
              end)
            end)
          end
        end
      end
      if Y and not j then
        return
      end
      local F = N:GetAttribute("kb_skillcheck")
      if F == "MouseButton1" and g then
        pcall(function()
          g:SendMouseButtonEvent(0, 0, 0, true, game, 1)
          task["delay"](0.04, function()
            pcall(function()
              g:SendMouseButtonEvent(0, 0, 0, false, game, 1)
            end)
          end)
        end)
      else
        local j = Enum["KeyCode"]["Space"]
        if F and Enum["KeyCode"][F] then
          j = Enum["KeyCode"][F]
        end
        if g then
          pcall(function()
            g:SendKeyEvent(true, j, false, game)
            task["delay"](0.02, function()
              pcall(function()
                g:SendKeyEvent(false, j, false, game)
              end)
            end)
          end)
        elseif keypress and keyrelease then
          pcall(function()
            keypress(j["Value"])
            task["delay"](0.02, function()
              pcall(keyrelease, j["Value"])
            end)
          end)
        end
      end
    end
    local function d(j, u, d)
      local e = N:FindFirstChild("PlayerGui")
      local S = nil
      if e then
        local j = e:FindFirstChild("SkillCheckPromptGui") or e:FindFirstChild("SkillCheckPromptGui-con")
        S = j and j:FindFirstChild("Check")
      end
      Y(j)
      if S then
        local j = S:FindFirstChild("Line")
        local u = S:FindFirstChild("Goal")
        if j and u then
          j["Rotation"] = 109 + u["Rotation"]
        end
      end
      F()
      task["delay"](0.14, function()
        if S and (S["Parent"] and S["Visible"]) then
          Y(j)
          S["Visible"] = false
          local F = S:FindFirstChild("Line")
          local f = S:FindFirstChild("Goal")
          if F then
            F["Rotation"] = 0
          end
          if f then
            f["Rotation"] = 0
          end
          pcall(function()
            local j = e
              and (
                e:FindFirstChild("Survivor-mob")
                and (
                  e["Survivor-mob"]:FindFirstChild("Controls")
                  and (
                    e["Survivor-mob"]["Controls"]:FindFirstChild("action")
                    and e["Survivor-mob"]["Controls"]["action"]:FindFirstChild("check")
                  )
                )
              )
            if j then
              j["Visible"] = false
            end
            local Y = N["Character"]
            local F = Y and Y:FindFirstChild(u and "Skillcheck-gen" or "Skillcheck-player")
            local d = F and F:FindFirstChild("Great")
            if d and d:IsA("Sound") then
              d["TimePosition"] = 0
              d:Play()
            end
          end)
          if d then
            pcall(d)
          end
        end
      end)
    end
    pcall(function()
      local Y = J:FindFirstChild("Remotes")
      local F = Y and Y:FindFirstChild("Generator")
      local e = F and F:FindFirstChild("SkillCheckEvent")
      local S = F and F:FindFirstChild("SkillCheckResultEvent")
      if e and (e:IsA("RemoteEvent") and (S and S:IsA("RemoteEvent"))) then
        table["insert"](
          c,
          e["OnClientEvent"]:Connect(function(Y, F, f, y, V)
            if not I["AutoSkillCheck"] or t(N) then
              return
            end
            local o = I["AutoSkillCheckMode"] or "Great"
            if o == "Legit" or o == "Good" then
              return
            end
            local A = N["Character"]
            if not A or y ~= A then
              return
            end
            local K = A:FindFirstChild("CheckInterractable")
            if not K or not K:GetAttribute("isRepairing") then
              return
            end
            if V and K:GetAttribute("RepairRequestId") ~= V then
              return
            end
            j["lastRemoteToken"] = f
            j["lastGenModel"] = Y
            j["lastGenPoint"] = F
            local g = tonumber(A:GetAttribute("skillcheckspeed")) or 1
            local J = math["max"](1.3 * g, 0.4)
            local U = 0.54 + math["clamp"](J * (0.26 + math["random"]() * 0.14), 0.12, 0.5)
            j["remoteActiveUntil"] = (tick() + U) + 0.35
            task["delay"](U, function()
              if j["lastRemoteToken"] ~= f then
                return
              end
              if not I["AutoSkillCheck"] or t(N) then
                return
              end
              if N["Character"] ~= A or not A["Parent"] then
                return
              end
              local y = A:FindFirstChild("CheckInterractable")
              if not y or not y:GetAttribute("isRepairing") then
                return
              end
              if V and y:GetAttribute("RepairRequestId") ~= V then
                return
              end
              if u(Y) then
                j["remoteActiveUntil"] = 0
                return
              end
              d(e, true, function()
                if not u(Y) then
                  S:FireServer("success", 1, Y, F, f, A)
                end
              end)
              j["remoteActiveUntil"] = 0
            end)
          end)
        )
      end
      local f = Y and Y:FindFirstChild("KillerPerks")
      local y = f and f:FindFirstChild("kingscourge")
      local V = y and y:FindFirstChild("KingScourgeStart")
      local o = y and y:FindFirstChild("KingScourgeEnd")
      if V and V:IsA("RemoteEvent") then
        j["kingScourgeEvent"] = V
        table["insert"](
          c,
          V["OnClientEvent"]:Connect(function(u, Y, F, d, e)
            if e == N["Character"] then
              j["kingScourgeActive"] = true
              j["kingScourgeUntil"] = tick() + 25
              j["hitting"] = false
              j["lastGoal"] = nil
            end
          end)
        )
      end
      if o and o:IsA("RemoteEvent") then
        table["insert"](
          c,
          o["OnClientEvent"]:Connect(function()
            j["kingScourgeActive"] = false
            j["hitting"] = false
            j["lastGoal"] = nil
          end)
        )
      end
      local A = Y and Y:FindFirstChild("Healing")
      local K = A and A:FindFirstChild("SkillCheckEvent")
      local g = A and A:FindFirstChild("SkillCheckResultEvent")
      if K and (K:IsA("RemoteEvent") and (g and g:IsA("RemoteEvent"))) then
        table["insert"](
          c,
          K["OnClientEvent"]:Connect(function(u, Y, F, e)
            if not I["AutoSkillCheck"] or t(N) then
              return
            end
            local S = I["AutoSkillCheckMode"] or "Great"
            if S == "Legit" or S == "Good" then
              return
            end
            local f = N["Character"]
            if not f or F ~= f then
              return
            end
            local y = f:FindFirstChild("CheckInterractable")
            if not y or not y:GetAttribute("isHealing") then
              return
            end
            if e and y:GetAttribute("HealRequestId") ~= e then
              return
            end
            j["lastRemoteToken"] = Y
            local V = tonumber(f:GetAttribute("skillcheckspeed")) or 1
            local o = math["max"](1.3 * V, 0.4)
            local A = 0.54 + math["clamp"](o * (0.26 + math["random"]() * 0.14), 0.12, 0.5)
            j["remoteActiveUntil"] = (tick() + A) + 0.35
            task["delay"](A, function()
              if j["lastRemoteToken"] ~= Y then
                return
              end
              if not I["AutoSkillCheck"] or t(N) then
                return
              end
              if N["Character"] ~= f or not f["Parent"] then
                return
              end
              local F = f:FindFirstChild("CheckInterractable")
              if not F or not F:GetAttribute("isHealing") then
                return
              end
              if e and F:GetAttribute("HealRequestId") ~= e then
                return
              end
              d(K, false, function()
                g:FireServer("success", 1, u, Y, f)
              end)
              j["remoteActiveUntil"] = 0
            end)
          end)
        )
      end
    end)
    Yg = function()
      if (not I["AutoSkillCheck"] and not I["AutoBearTrapEscape"]) or t(N) then
        return
      end
      local d = N:FindFirstChild("PlayerGui")
      if not d then
        return
      end
      local e = N["Character"]
      if I["AutoSkillCheck"] and (e and (e["Parent"] and not Fc())) then
        local Y = e:FindFirstChild("HumanoidRootPart")
        local F = e:FindFirstChild("CheckInterractable")
        local d = F and F:GetAttribute("isRepairing") == true
        local S = tick()
        if d then
          j["lastRepairAt"] = S
        end
        local f = e:FindFirstChildOfClass("Humanoid")
        local y = Y ~= nil and R:HasTag(Y, "doing action")
        local V = (Y ~= nil and Y["Anchored"]) or (f ~= nil and f["WalkSpeed"] < 2) or y
        if Y and V then
          local y = j["lastGenModel"] ~= nil and u(j["lastGenModel"])
          local V = (S - (j["lastRepairAt"] or 0)) < 8
          local o = (f ~= nil and f["MoveDirection"]["Magnitude"] > 0.1)
            or K:IsKeyDown(Enum["KeyCode"]["W"])
            or K:IsKeyDown(Enum["KeyCode"]["A"])
            or K:IsKeyDown(Enum["KeyCode"]["S"])
            or K:IsKeyDown(Enum["KeyCode"]["D"])
          local A = (not a()) and K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton1"])
          local g = (j["lastGenModel"] ~= nil and (y or not d)) or (V and not d) or (V and (o and (y or not A)))
          if g then
            local u = e:GetAttribute("IsHooked") == true
              or e:GetAttribute("IsCarried") == true
              or e:GetAttribute("Trapped") == true
              or e:GetAttribute("Knocked") == true
              or e:GetAttribute("Rooted") == true
              or e:GetAttribute("Immobile") == true
              or e:GetAttribute("IsStunned") == true
              or e:GetAttribute("AC_ServerAnchor") == true
              or (
                F
                and (
                  F:GetAttribute("isHealing") == true
                  or F:GetAttribute("isExiting") == true
                  or F:GetAttribute("isVaulting") == true
                  or F:GetAttribute("isDroppingPallet") == true
                  or F:GetAttribute("isSliding") == true
                  or F:GetAttribute("isUnhooking") == true
                )
              )
            if not u then
              local u = (y or not d) and 0.3 or 0.55
              if j["stuckAnchorSince"] == 0 then
                j["stuckAnchorSince"] = S
              elseif (S - j["stuckAnchorSince"]) >= u then
                j["stuckAnchorSince"] = 0
                pcall(function()
                  if d and F then
                    local u = J:FindFirstChild("Remotes")
                    local Y = u and u:FindFirstChild("Generator")
                    local d = Y and Y:FindFirstChild("RepairEvent")
                    if d and j["lastGenPoint"] then
                      d:FireServer(j["lastGenPoint"], false, nil, F:GetAttribute("RepairRequestId"), e)
                    end
                    F:SetAttribute("isRepairing", false)
                  end
                  Y["Anchored"] = false
                  if R:HasTag(Y, "doing action") then
                    R:RemoveTag(Y, "doing action")
                  end
                  if f then
                    f["AutoRotate"] = true
                    if f["WalkSpeed"] < 2 then
                      f["WalkSpeed"] = 10
                    end
                  end
                end)
                j["lastGenModel"] = nil
                j["lastGenPoint"] = nil
                j["lastRepairAt"] = 0
              end
            else
              j["stuckAnchorSince"] = 0
            end
          else
            j["stuckAnchorSince"] = 0
          end
        else
          j["stuckAnchorSince"] = 0
          if not d and (j["lastGenModel"] ~= nil and (S - (j["lastRepairAt"] or 0)) >= 2) then
            j["lastGenModel"] = nil
            j["lastGenPoint"] = nil
          end
        end
      end
      local S = (e ~= nil and e:GetAttribute("Trapped") == true)
      local f = d:FindFirstChild("SkillCheckPromptGui") or d:FindFirstChild("SkillCheckPromptGui-con")
      if not f then
        if j["cachedNestedGui"] and j["cachedNestedGui"]["Parent"] then
          f = j["cachedNestedGui"]
        else
          local u = tick()
          if (u - j["lastNestedScan"]) >= 1.8 then
            j["lastNestedScan"] = u
            local Y = d:FindFirstChild("Survivor-mob")
            local F = d:FindFirstChild("Survivor")
            local e = d:FindFirstChild("Survivor-con")
            f = (Y and Y:FindFirstChild("SkillCheck", true))
              or (F and F:FindFirstChild("SkillCheck", true))
              or (e and e:FindFirstChild("SkillCheck", true))
            j["cachedNestedGui"] = f
          end
        end
      end
      local y = f and (f:FindFirstChild("Check") or f:FindFirstChild("MainFrame") or f)
      local V = (y ~= nil and y["Visible"] == true)
      if not S and j["trapSavedClickHold"] ~= nil then
        local u = j["trapSavedClickHold"]
        j["trapSavedClickHold"] = nil
        pcall(function()
          N:SetAttribute("clickhold", u)
        end)
      end
      if I["AutoBearTrapEscape"] and (S and not V) then
        local u = tick()
        if u - j["lastTrapTry"] >= 0.45 then
          local Y = false
          for j, u in ipairs({ "ProgressBar", "TrapProgressBar" }) do
            local F = d:FindFirstChild(u)
            if F then
              local j = F:FindFirstChild("Frame", true)
              local u = j and j:FindFirstChildOfClass("TextLabel")
              if j and (j["Visible"] and (u and ((tostring(u["Text"])):upper()):find("FREE"))) then
                Y = true
                break
              end
            end
          end
          local F = d:FindFirstChild("Survivor-mob")
            and (
              d["Survivor-mob"]:FindFirstChild("Controls") and d["Survivor-mob"]["Controls"]:FindFirstChild("action")
            )
          local e = d:FindFirstChild("pcprompts")
          local S = e and e:FindFirstChild("beartrapfreeyourself", true)
          local f = d:FindFirstChild("consoleprompts")
          local y = f and f:FindFirstChild("beartrapfreeyourself", true)
          local V = (S ~= nil and S["Visible"] == true) or (y ~= nil and y["Visible"] == true)
          if not Y then
            if F and (F["Visible"] and typeof(firesignal) == "function") then
              j["lastTrapTry"] = u
              pcall(function()
                firesignal(F["MouseButton1Down"], 0, 0)
              end)
            elseif V then
              j["lastTrapTry"] = u
              if N:GetAttribute("clickhold") ~= true then
                if j["trapSavedClickHold"] == nil then
                  j["trapSavedClickHold"] = N:GetAttribute("clickhold") == true
                end
                pcall(function()
                  N:SetAttribute("clickhold", true)
                end)
              end
              local Y = N:GetAttribute("kb_interact") or "MouseButton1"
              if Y == "MouseButton1" and g then
                pcall(function()
                  g:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                  task["delay"](0.04, function()
                    pcall(function()
                      g:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                    end)
                  end)
                end)
              elseif Y == "MouseButton2" and g then
                pcall(function()
                  g:SendMouseButtonEvent(0, 0, 1, true, game, 1)
                  task["delay"](0.04, function()
                    pcall(function()
                      g:SendMouseButtonEvent(0, 0, 1, false, game, 1)
                    end)
                  end)
                end)
              elseif Enum["KeyCode"][Y] and g then
                local j = Enum["KeyCode"][Y]
                pcall(function()
                  g:SendKeyEvent(true, j, false, game)
                  task["delay"](0.04, function()
                    pcall(function()
                      g:SendKeyEvent(false, j, false, game)
                    end)
                  end)
                end)
              end
            end
          end
        end
      end
      if not V then
        j["hitting"] = false
        j["lastGoal"] = nil
        j["legitTargetDiff"] = nil
        if j["kingScourgeActive"] then
          local u = e and e:FindFirstChild("CheckInterractable")
          local Y = u and u:GetAttribute("isRepairing") == true
          if (not Y) or (tick() > (j["kingScourgeUntil"] or 0)) then
            j["kingScourgeActive"] = false
          end
        end
        return
      end
      local o = y:FindFirstChild("TrapGoal")
      local A = y:FindFirstChild("TrapPerfect")
      local U = S or (o ~= nil and o["Visible"] == true) or (A ~= nil and A["Visible"] == true)
      if not U and not I["AutoSkillCheck"] then
        return
      end
      if not U and tick() < j["remoteActiveUntil"] then
        return
      end
      local n = y:FindFirstChild("Line", true)
      local Z = (A and (A["Visible"] and A)) or (o and (o["Visible"] and o)) or y:FindFirstChild("Goal", true)
      if not n or not Z then
        return
      end
      local G = n["Rotation"]
      local c = Z["Rotation"]
      if j["lastGoal"] and math["abs"](c - j["lastGoal"]) > 1 then
        j["hitting"] = false
        j["legitTargetDiff"] = nil
      end
      local D = G - c
      local x = I["AutoSkillCheckMode"] or "Great"
      if not U and (x == "Legit" or x == "Good") then
        if not j["legitTargetDiff"] then
          if x == "Good" then
            j["legitTargetDiff"] = 121 + math["random"]() * 26
          elseif math["random"]() < 0.25 then
            j["legitTargetDiff"] = 104.5 + math["random"]() * 8.5
          else
            j["legitTargetDiff"] = 121 + math["random"]() * 26
          end
        end
        if not j["hitting"] and (D >= j["legitTargetDiff"] and D <= 156) then
          j["hitting"] = true
          j["lastGoal"] = c
          j["legitTargetDiff"] = nil
          F(false)
        end
        return
      end
      local s = U and (D >= 99 and D <= 115.5) or (not U and (D >= 103.5 and D <= 155))
      if not j["hitting"] and s then
        j["hitting"] = true
        j["lastGoal"] = c
        if j["kingScourgeActive"] and j["kingScourgeEvent"] then
          Y(j["kingScourgeEvent"], false)
        end
        pcall(function()
          n["Rotation"] = 109 + c
        end)
        F(U)
      end
    end
  end
  local Fg = {
    ["vault"] = function()
      return math["clamp"](tonumber(I["FastVaultSpeed"]) or 125, 100, 215) / 100
    end,
    ["vaultAttr"] = function()
      return math["clamp"]((tonumber(I["FastVaultSpeed"]) or 125) / 100, 1, 1.55)
    end,
    ["palletDrop"] = function()
      return math["clamp"](tonumber(I["FastPalletDropSpeed"]) or 125, 100, 250) / 100
    end,
    ["palletSlide"] = function()
      return math["clamp"](tonumber(I["FastPalletSlideSpeed"]) or 125, 100, 215) / 100
    end,
    ["palletSlideAttr"] = function()
      return math["clamp"]((tonumber(I["FastPalletSlideSpeed"]) or 125) / 100, 1, 1.6)
    end,
  }
  local dg, eg, Sg, fg, yg, Vg, og
  do
    local j = false
    local u = nil
    dg = function(j)
      pcall(function()
        if not u then
          local j = J:FindFirstChild("Modules")
          local Y = j and j:FindFirstChild("Killers")
          local F = Y and Y:FindFirstChild("KillerConfig")
          if F then
            u = require(F)
          end
        end
        if u then
          if j then
            u["TWEEN_DURATION_AT_REF_DIST"] = 0.08
            u["TWEEN_MIN_DURATION"] = 0.025
            u["TWEEN_MAX_DURATION"] = 0.09
          else
            u["TWEEN_DURATION_AT_REF_DIST"] = 0.25
            u["TWEEN_MIN_DURATION"] = 0.07
            u["TWEEN_MAX_DURATION"] = 0.25
          end
        end
      end)
    end
    local Y = false
    eg = function()
      local u = N["Character"]
      if t(N) then
        local j = (I["KillerFastVault"] == true)
        dg(j or (I["KillerFastBreak"] == true))
        if u then
          local Y = math["clamp"](tonumber(I["KillerVaultSpeed"]) or 350, 100, 350) / 100
          local F = tonumber(u:GetAttribute("swift")) or 1
          if F <= 0 then
            F = 1
          end
          local d = (u:GetAttribute("Hidden") == true) and 1.25 or 1.05
          local e = 3.4 / (F * d)
          local S = j and math["max"](1, math["min"](Y, e)) or 1
          local f = u:GetAttribute("vaultspeedboost")
          if f == nil or math["abs"]((tonumber(f) or 1) - S) > 0.01 then
            pcall(function()
              u:SetAttribute("vaultspeedboost", S)
            end)
          end
        end
        return
      end
      dg(false)
      if not u then
        return
      end
      if j and I["FastPalletSlide"] then
        return
      end
      if I["FastVault"] then
        Y = true
        local j = Fg["vaultAttr"]()
        local F = u:GetAttribute("vaultspeed")
        if F == nil or math["abs"]((tonumber(F) or 1) - j) > 0.01 then
          pcall(function()
            u:SetAttribute("vaultspeed", j)
          end)
        end
      elseif Y then
        Y = false
        if u:GetAttribute("vaultspeed") ~= 1 then
          pcall(function()
            u:SetAttribute("vaultspeed", 1)
          end)
        end
      end
    end
    local F = false
    Sg = function()
      local j = N["Character"]
      local u = t(N)
      local Y = u and (I["KillerFastBreak"] == true)
      dg(u and ((I["KillerFastVault"] == true) or Y))
      if not j then
        return
      end
      if Y then
        F = true
        local u = math["clamp"](tonumber(I["KillerBreakSpeed"]) or 250, 120, 395) / 100
        local Y = j:GetAttribute("breakspeed")
        if Y == nil or math["abs"]((tonumber(Y) or 1) - u) > 0.01 then
          pcall(function()
            j:SetAttribute("breakspeed", u)
          end)
        end
      elseif F then
        F = false
        local u = j:GetAttribute("breakspeed")
        if u ~= nil and math["abs"]((tonumber(u) or 1) - 1) > 0.01 then
          pcall(function()
            j:SetAttribute("breakspeed", 1)
          end)
        end
      end
      local d = u and (I["KillerFastPickup"] == true)
      if d then
        _G["_fAstKillerPickupApplied"] = true
        local u = math["clamp"](tonumber(I["KillerPickupSpeed"]) or 250, 120, 395) / 100
        local Y = j:GetAttribute("pickupspeed")
        if Y == nil or math["abs"]((tonumber(Y) or 1) - u) > 0.01 then
          pcall(function()
            j:SetAttribute("pickupspeed", u)
          end)
        end
      elseif _G["_fAstKillerPickupApplied"] then
        _G["_fAstKillerPickupApplied"] = false
        local u = j:GetAttribute("pickupspeed")
        if u ~= nil and math["abs"]((tonumber(u) or 1) - 1) > 0.01 then
          pcall(function()
            j:SetAttribute("pickupspeed", 1)
          end)
        end
      end
    end
    do
      local j = {
        ["113567188990502"] = true,
        ["139621694019802"] = true,
        ["102055678391920"] = true,
        ["133881825716964"] = true,
        ["136365031119137"] = true,
        ["78832148235473"] = true,
        ["105162876518243"] = true,
        ["139610361987372"] = true,
        ["118699522268698"] = true,
      }
      local u = 0
      local Y = 0
      local F = {}
      local d = nil
      local function e()
        local j = J:FindFirstChild("Remotes")
        local u = j and j:FindFirstChild("Pallet")
        local Y = u and u:FindFirstChild("Jason")
        if not Y then
          return nil, nil
        end
        return Y:FindFirstChild("Stun"), Y:FindFirstChild("Stunover")
      end
      yg = function(j)
        if type(getconnections) ~= "function" then
          return
        end
        local u = e()
        if not (u and u:IsA("RemoteEvent")) then
          return
        end
        if j then
          local j, Y = pcall(getconnections, u["OnClientEvent"])
          if j and type(Y) == "table" then
            for j, u in ipairs(Y) do
              local Y = u and u["Function"]
              if Y and Y ~= d then
                local j, Y = pcall(function()
                  return u["Enabled"]
                end)
                if (not j) or Y ~= false then
                  pcall(function()
                    u:Disable()
                    table["insert"](F, u)
                  end)
                end
              end
            end
          end
        else
          for j = #F, 1, -1 do
            local u = F[j]
            F[j] = nil
            pcall(function()
              if u and u["Enable"] then
                u:Enable()
              end
            end)
          end
        end
      end
      local function S(u)
        if not u then
          return false
        end
        local Y = ((u["Name"] or "")):lower()
        local F = u["Animation"]
        local d = ((F and F["Name"] or "")):lower()
        if Y:find("stun", 1, true) or d:find("stun", 1, true) then
          return true
        end
        local e = F and tostring(F["AnimationId"] or "") or ""
        local S = e:match("%d+")
        if S and j[S] then
          return true
        end
        return false
      end
      local function f(j)
        local u = false
        if not j then
          return false
        end
        local Y, F = pcall(function()
          return j:GetPlayingAnimationTracks()
        end)
        if Y and type(F) == "table" then
          for j, B in ipairs(F) do
            if S(B) then
              pcall(function()
                B:Stop(0)
              end)
              u = true
            end
          end
        end
        return u
      end
      local y = setmetatable({}, { ["__mode"] = "k" })
      local function V(j, u)
        if type(j) ~= "table" then
          return false
        end
        if j["character"] ~= nil and j["character"] ~= u then
          return false
        end
        local Y = false
        if type(j["vmAnimations"]) == "table" then
          for j, u in pairs(j["vmAnimations"]) do
            if ((tostring(j)):lower()):find("stun", 1, true) and u then
              local j, F = pcall(function()
                return u["IsPlaying"]
              end)
              if j and F then
                pcall(function()
                  u:Stop(0)
                end)
                Y = true
              end
            end
          end
        end
        if type(j["state"]) == "table" then
          if j["state"]["isTrueStunned"] or j["state"]["isStunned"] then
            j["state"]["isStunned"] = false
            j["state"]["isTrueStunned"] = false
            j["state"]["canUpdateSpeed"] = true
            Y = true
          end
        end
        return Y
      end
      local function o(j)
        local u = false
        local Y = false
        for B in pairs(y) do
          Y = true
          if V(B, j) then
            u = true
          end
        end
        if not Y and (type(getconnections) == "function" and (debug and type(debug["getupvalues"]) == "function")) then
          local Y = e()
          if Y and Y:IsA("RemoteEvent") then
            local F, d = pcall(getconnections, Y["OnClientEvent"])
            if F and type(d) == "table" then
              for Y, F in ipairs(d) do
                local d = F and F["Function"]
                if d and (type(iscclosure) ~= "function" or not iscclosure(d)) then
                  local Y, F = pcall(debug["getupvalues"], d)
                  if Y and type(F) == "table" then
                    for Y, F in pairs(F) do
                      if type(F) == "table" then
                        if rawget(F, "vmAnimations") or rawget(F, "stopAnimation") then
                          y[F] = true
                          if V(F, j) then
                            u = true
                          end
                        elseif rawget(F, "isTrueStunned") ~= nil or rawget(F, "isStunned") ~= nil then
                          if F["isTrueStunned"] or F["isStunned"] then
                            F["isStunned"] = false
                            F["isTrueStunned"] = false
                            F["canUpdateSpeed"] = true
                            u = true
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
        return u
      end
      local A = nil
      local g = {}
      local function U()
        local j = workspace["CurrentCamera"]
        if not j or j["CameraType"] ~= Enum["CameraType"]["Custom"] then
          return
        end
        pcall(function()
          local u = j["CFrame"]
          local Y, F, d = u:ToOrientation()
          if math["abs"](d) > 0.005 then
            local Y = u["Position"]
            local F = u["LookVector"]
            if F["Magnitude"] > 0.001 then
              j["CFrame"] = CFrame["lookAt"](Y, Y + F, Vector3["yAxis"])
            end
          end
        end)
      end
      fg = function(j)
        if not I["ClearStun"] then
          return
        end
        local F = os["clock"]()
        if (F - Y) >= 1.5 then
          Y = F
          pcall(yg, true)
        end
        local d = N["Character"]
        if not d or not d["Parent"] then
          return
        end
        local S = d:FindFirstChildOfClass("Humanoid")
        local y = d:FindFirstChild("HumanoidRootPart")
        local V = (d:GetAttribute("IsStunned") == true)
        local J = (d:GetAttribute("Stunned") == true)
        local n = false
        if S then
          local j = S:FindFirstChildOfClass("Animator")
          if f(j) then
            n = true
          end
        end
        local Z = workspace["CurrentCamera"]
        if Z then
          local j = Z:FindFirstChild("VM")
          if j then
            if A ~= j then
              A = j
              table["clear"](g)
              for j, u in ipairs(j:QueryDescendants("Animator")) do
                if u:IsA("Animator") then
                  table["insert"](g, u)
                end
              end
            end
            for j, u in ipairs(g) do
              if u and (u["Parent"] and f(u)) then
                n = true
              end
            end
          elseif A ~= nil then
            A = nil
            table["clear"](g)
          end
        end
        local R = false
        if y then
          local j = y:FindFirstChild("StunShove")
          if j then
            pcall(function()
              j:Destroy()
            end)
            R = true
          end
        end
        if not (j or V or J or n or R) then
          return
        end
        if o(d) then
          n = true
        end
        if (F - u) >= 0.2 then
          u = F
          pcall(function()
            local j, u = e()
            if u and u:IsA("RemoteEvent") then
              u:FireServer(d)
            end
          end)
        end
        if V then
          pcall(function()
            d:SetAttribute("IsStunned", false)
          end)
        end
        if J then
          pcall(function()
            d:SetAttribute("Stunned", false)
          end)
        end
        if d:GetAttribute("Immobile") == true then
          pcall(function()
            d:SetAttribute("Immobile", false)
          end)
        end
        pcall(function()
          if K["MouseDeltaSensitivity"] < 0.5 then
            K["MouseDeltaSensitivity"] = 1
          end
        end)
        if S then
          pcall(function()
            S["AutoRotate"] = true
            if S["PlatformStand"] then
              S["PlatformStand"] = false
            end
            if S["WalkSpeed"] <= 0.1 then
              local j = tonumber(d:GetAttribute("Speed"))
              if not j or j <= 0 then
                j = t(N) and 18 or 16
              end
              local u = tonumber(d:GetAttribute("speedboost")) or 1
              if u <= 0 then
                u = 1
              end
              S["WalkSpeed"] = math["max"](12, j * u)
            end
          end)
        end
        U()
      end
      pcall(function()
        local j = e()
        if j and j:IsA("RemoteEvent") then
          d = function()
            if not I["ClearStun"] then
              return
            end
            pcall(yg, true)
            pcall(fg, true)
            task["defer"](pcall, fg, false)
            task["delay"](0.05, pcall, U)
          end
          local u = j["OnClientEvent"]:Connect(d)
          table["insert"](c, u)
          if I["ClearStun"] then
            pcall(yg, true)
          end
        end
      end)
    end
    Vg = function()
      if not I["FastPalletDrop"] or t(N) then
        return
      end
      local j = N["Character"]
      if not j then
        return
      end
      local u = Fg["palletDrop"]()
      local Y = j:FindFirstChildOfClass("Humanoid")
      local F = Y and Y:FindFirstChildOfClass("Animator")
      if F then
        for j, Y in ipairs(F:GetPlayingAnimationTracks()) do
          local F = ((Y["Animation"] and Y["Animation"]["Name"] or Y["Name"] or "")):lower()
          if F:find("palletdrop") then
            pcall(function()
              if math["abs"](Y["Speed"] - u) > 0.02 then
                Y:AdjustSpeed(u)
              end
            end)
          end
        end
      end
    end
    og = function()
      local u = N["Character"]
      if not u or t(N) then
        j = false
        return
      end
      if not I["FastPalletSlide"] then
        if j then
          j = false
          local Y = I["FastVault"] and Fg["vaultAttr"]() or 1
          local F = u:GetAttribute("vaultspeed")
          if F == nil or math["abs"]((tonumber(F) or 1) - Y) > 0.01 then
            pcall(function()
              u:SetAttribute("vaultspeed", Y)
            end)
          end
        end
        return
      end
      local Y = Fg["palletSlide"]()
      local F = Fg["palletSlideAttr"]()
      local d = u:FindFirstChild("CheckInterractable")
      local e = (d and d:GetAttribute("isSliding") == true) or false
      local S = u:FindFirstChildOfClass("Humanoid")
      local f = S and S:FindFirstChildOfClass("Animator")
      local y = false
      if f then
        for j, u in ipairs(f:GetPlayingAnimationTracks()) do
          local F = ((u["Animation"] and u["Animation"]["Name"] or u["Name"] or "")):lower()
          if F:find("runningslide") or F:find("palletslide") or F:find("slide") then
            y = true
            pcall(function()
              if math["abs"](u["Speed"] - Y) > 0.02 then
                u:AdjustSpeed(Y)
              end
            end)
          end
        end
      end
      if e or y then
        j = true
        local Y = u:GetAttribute("vaultspeed")
        if Y == nil or math["abs"]((tonumber(Y) or 1) - F) > 0.01 then
          pcall(function()
            u:SetAttribute("vaultspeed", F)
          end)
        end
      elseif j then
        j = false
        local Y = I["FastVault"] and Fg["vaultAttr"]() or 1
        local F = u:GetAttribute("vaultspeed")
        if F == nil or math["abs"]((tonumber(F) or 1) - Y) > 0.01 then
          pcall(function()
            u:SetAttribute("vaultspeed", Y)
          end)
        end
      end
    end
    local d = nil
    local function e(j)
      if d then
        pcall(function()
          d:Disconnect()
        end)
        d = nil
      end
      if not j then
        return
      end
      task["spawn"](function()
        local u = j:WaitForChild("Humanoid", 5)
        local Y = u and u:WaitForChild("Animator", 5)
        if not Y or not j["Parent"] then
          return
        end
        d = Y["AnimationPlayed"]:Connect(function(u)
          if not u or t(N) then
            return
          end
          local Y = ((u["Animation"] and u["Animation"]["Name"] or u["Name"] or "")):lower()
          if I["FastPalletSlide"] and (Y:find("runningslide") or Y:find("palletslide") or Y:find("slide")) then
            local Y = Fg["palletSlide"]()
            local F = Fg["palletSlideAttr"]()
            pcall(function()
              local d = j:GetAttribute("vaultspeed")
              if d == nil or math["abs"]((tonumber(d) or 1) - F) > 0.01 then
                j:SetAttribute("vaultspeed", F)
              end
              if math["abs"](u["Speed"] - Y) > 0.02 then
                u:AdjustSpeed(Y)
              end
            end)
          elseif I["FastPalletDrop"] and Y:find("palletdrop") then
            local j = Fg["palletDrop"]()
            pcall(function()
              if math["abs"](u["Speed"] - j) > 0.02 then
                u:AdjustSpeed(j)
              end
            end)
          end
        end)
        table["insert"](c, d)
      end)
    end
    if N["Character"] then
      e(N["Character"])
    end
    table["insert"](
      c,
      N["CharacterAdded"]:Connect(function(j)
        e(j)
      end)
    )
  end
  local Ag = nil
  local function Kg()
    pcall(function()
      if not Ag then
        local j = J:FindFirstChild("Modules")
        local u = j and j:FindFirstChild("Survivors")
        local Y = u and u:FindFirstChild("SurvivorConfig")
        if Y then
          Ag = require(Y)
        end
      end
      if Ag then
        if I["FastUnhook"] and not t(N) then
          Ag["UNHOOK_DURATION"] = 0.05
          Ag["UNHOOK_COOLDOWN"] = 0.1
          Ag["DETECTION_RADIUS"] = 6.2
          Ag["INTERACTION_NO_LOS_RADIUS"] = 6.2
        else
          Ag["UNHOOK_DURATION"] = 2
          Ag["UNHOOK_COOLDOWN"] = 3
          Ag["DETECTION_RADIUS"] = 4
          Ag["INTERACTION_NO_LOS_RADIUS"] = 3.5
        end
      end
    end)
  end
  local gg = 0
  local Jg = nil
  local function Ug()
    if not I["FastUnhook"] or t(N) then
      return
    end
    Kg()
    local j = N["Character"]
    if not j then
      return
    end
    local u = j:FindFirstChildOfClass("Humanoid")
    local Y = j:FindFirstChild("HumanoidRootPart")
    if not u or not Y or u["Health"] <= 1 then
      return
    end
    local F = j:FindFirstChild("CheckInterractable")
    local d = F
      and (
        F:GetAttribute("isRepairing") == true
        or F:GetAttribute("isHealing") == true
        or F:GetAttribute("isExiting") == true
      )
    local e = (j:GetAttribute("IsUnhooking") == true) or (F and F:GetAttribute("isUnhooking") == true)
    if j:GetAttribute("IsUnhooking") == true then
      pcall(function()
        j:SetAttribute("IsUnhooking", false)
      end)
    end
    if F and F:GetAttribute("isUnhooking") == true then
      pcall(function()
        F:SetAttribute("isUnhooking", false)
      end)
    end
    for j, u in ipairs(j:GetChildren()) do
      if u:GetAttribute("isUnhooking") == true then
        e = true
        pcall(function()
          u:SetAttribute("isUnhooking", false)
        end)
      end
    end
    if e and not d then
      if j:GetAttribute("MovementLocked") == true then
        pcall(function()
          j:SetAttribute("MovementLocked", false)
        end)
      end
      if j:GetAttribute("Rooted") == true then
        pcall(function()
          j:SetAttribute("Rooted", false)
        end)
      end
      if j:GetAttribute("Immobile") == true then
        pcall(function()
          j:SetAttribute("Immobile", false)
        end)
      end
      if R:HasTag(Y, "doing action") then
        pcall(function()
          R:RemoveTag(Y, "doing action")
        end)
      end
      pcall(function()
        u["AutoRotate"] = true
        if u["WalkSpeed"] < 12 then
          u["WalkSpeed"] = (j:GetAttribute("Speed") or 16) * (j:GetAttribute("speedboost") or 1)
        end
      end)
    end
    local S = u:FindFirstChildOfClass("Animator")
    if S then
      for j, u in ipairs(S:GetPlayingAnimationTracks()) do
        local Y = ((u["Animation"] and u["Animation"]["Name"] or u["Name"] or "")):lower()
        if Y:find("unhook") or Y:find("rescue") or Y:find("save") then
          pcall(function()
            if u["Speed"] < 3 then
              u:AdjustSpeed(3.5)
            end
          end)
        end
      end
    end
    local f = tick()
    if
      (f - gg) >= 0.2
      and (
        not d
        and (
          u["Health"] > 50
          and (
            j:GetAttribute("IsHooked") ~= true
            and (
              j:GetAttribute("Knocked") ~= true
              and (j:GetAttribute("IsCarried") ~= true and j:GetAttribute("Trapped") ~= true)
            )
          )
        )
      )
    then
      if not Jg or not Jg["Parent"] then
        local j = J:FindFirstChild("Remotes")
          and (J["Remotes"]:FindFirstChild("Carry") and J["Remotes"]["Carry"]:FindFirstChild("UnHookEvent"))
        if j and j:IsA("RemoteEvent") then
          Jg = j
        end
      end
      if Jg then
        local u = nil
        local F = 6.2
        for d, e in ipairs(R:GetTagged("UnhookPoint")) do
          if
            e
            and (
              e:IsA("BasePart")
              and (
                not e:IsDescendantOf(j)
                and (not R:HasTag(e, "doing action") and not (e["Parent"] and R:HasTag(e["Parent"], "Blocked")))
              )
            )
          then
            local j = ((e["Position"] - Y["Position"]))["Magnitude"]
            if j <= F then
              F = j
              u = e
            end
          end
        end
        if u then
          gg = f
          pcall(function()
            Jg:FireServer(u, j)
          end)
        end
      end
    end
  end
  _G["_fAstAdapterRefreshUnhook"] = function()
    if type(Kg) == "function" then
      pcall(Kg)
    end
    if type(Ug) == "function" then
      pcall(Ug)
    end
  end
  pcall(function()
    local j = J:FindFirstChild("Modules")
    local u = j and j:FindFirstChild("Survivors")
    local Y = u and u:FindFirstChild("SurvivorActions")
    if Y then
      local j = require(Y)
      if j and (type(j["startUnhook"]) == "function" and not j["_fAstUnhookHooked"]) then
        j["_fAstUnhookHooked"] = true
        local u = j["startUnhook"]
        j["startUnhook"] = function(j, Y, ...)
          Kg()
          local F = u(j, Y, ...)
          if I["FastUnhook"] and (type(j) == "table" and j["script"]) then
            pcall(function()
              j["script"]:SetAttribute("isUnhooking", false)
            end)
          end
          return F
        end
      end
    end
  end)
  local function ng()
    if not t(N) then
      return
    end
    if N:GetAttribute("clickhold") == true then
      pcall(function()
        N:SetAttribute("clickhold", false)
      end)
    end
  end
  local Zg = false
  local Rg = 0
  local Ng = 6
  local Gg, cg, Dg, xg, sg, Ig, Lg
  do
    (function()
      local j = 0
      local u = false
      local Y = Vector3["zero"]
      local F = {}
      local d = false
      local e = 0
      local S = Vector3["zero"]
      local f = 0
      local y = 0
      local V = 0
      local o = {}
      Gg = function()
        for j, u in pairs(o) do
          if j and j["Parent"] then
            pcall(function()
              j["CanCollide"] = u
            end)
          end
        end
        table["clear"](o)
      end
      cg = function(j)
        if not j then
          return
        end
        for j, u in ipairs(j:QueryDescendants("BasePart")) do
          if u:IsA("BasePart") then
            if u["Name"] == "Torso" or u["Name"] == "UpperTorso" or u["Name"] == "LowerTorso" then
              u["CanCollide"] = true
            elseif u["Name"] == "HumanoidRootPart" then
              u["CanCollide"] = false
            end
          end
        end
      end
      local function g(j, u)
        if not j or not u or u["Health"] <= 1 then
          return false
        end
        if
          j:GetAttribute("Knocked") == true
          or j:GetAttribute("IsCarried") == true
          or j:GetAttribute("IsHooked") == true
          or j:GetAttribute("Trapped") == true
          or j:GetAttribute("Crouching") == true
          or j:GetAttribute("IsCrouching") == true
        then
          return false
        end
        local Y = j:FindFirstChild("CheckInterractable")
        if
          Y
          and (
            Y:GetAttribute("isRepairing") == true
            or Y:GetAttribute("isHealing") == true
            or Y:GetAttribute("isUnhooking") == true
            or Y:GetAttribute("isExiting") == true
          )
        then
          return false
        end
        return true
      end
      local function n(u)
        local Y = tonumber(u and u:GetAttribute("speedboost")) or 1
        if Y < 1 and (I["AntiFallSlow"] and (tick() - j <= 1.5)) then
          return 1
        end
        return Y
      end
      Dg = function(j)
        if not Ag and (j or not I["AntiFallSlow"]) then
          return
        end
        pcall(function()
          if not Ag then
            local j = J:FindFirstChild("Modules")
            local u = j and j:FindFirstChild("Survivors")
            local Y = u and u:FindFirstChild("SurvivorConfig")
            if Y then
              Ag = require(Y)
            end
          end
          if type(Ag) ~= "table" then
            return
          end
          if not d then
            d = true
            for j, u in pairs(Ag) do
              if type(j) == "string" and type(u) == "number" then
                local Y = j:lower()
                if Y:find("fall") or Y:find("land") or Y:find("stagger") then
                  F[j] = u
                end
              end
            end
          end
          local u = (not j) and (I["AntiFallSlow"] == true)
          for j, Y in pairs(F) do
            if u then
              local u = j:lower()
              if u:find("mult") or u:find("factor") or u:find("ratio") then
                Ag[j] = math["max"](Y, 1)
              elseif u:find("height") or u:find("threshold") or u:find("dist") or u:find("vel") then
                Ag[j] = 9999
              elseif u:find("dur") or u:find("time") or u:find("slow") or u:find("penalt") or u:find("stagger") then
                Ag[j] = 0
              end
            else
              Ag[j] = Y
            end
          end
        end)
      end
      local Z = false
      local function G()
        if Z then
          return
        end
        Z = true
        pcall(function()
          local u = J:FindFirstChild("Modules")
          local Y = u and u:FindFirstChild("Survivors")
          if not Y then
            return
          end
          local F = Y:FindFirstChild("SurvivorMovement")
          if F then
            local u = require(F)
            if u and not u["_fAstNoJukeHooked"] then
              u["_fAstNoJukeHooked"] = true
              for j, Y in pairs(u) do
                if type(j) == "string" and type(Y) == "function" then
                  local F = j:lower()
                  if
                    (F:find("fall") or F:find("land") or F:find("stagger"))
                    and (j ~= "step" and j ~= "updateAcceleration")
                  then
                    local F = Y
                    u[j] = function(j, ...)
                      if I["AntiFallSlow"] then
                        return
                      end
                      return F(j, ...)
                    end
                  end
                end
              end
              if type(u["updateAcceleration"]) == "function" then
                local j = u["updateAcceleration"]
                u["updateAcceleration"] = function(u, Y, F, d)
                  if type(u) == "table" and I["AntiFallSlow"] then
                    for j, Y in pairs(u) do
                      if type(j) == "string" and type(Y) == "number" then
                        local Y = j:lower()
                        if Y:find("fall") or Y:find("land") or Y:find("stagger") then
                          u[j] = (Y:find("mult") or Y:find("scale")) and 1 or 0
                        end
                      end
                    end
                  end
                  return j(u, Y, F, d)
                end
              end
              if type(u["step"]) == "function" then
                local Y = u["step"]
                u["step"] = function(u, F, d, e, S, f)
                  local y = d
                  local V = e
                  local o = N and N["Character"]
                  local A = o and o:FindFirstChildOfClass("Humanoid")
                  if o and (A and g(o, A)) then
                    if I["AntiFallSlow"] then
                      local u = n(o)
                      local Y = (o:GetAttribute("Sprinting") == true)
                        or (o:GetAttribute("IsRunning") == true)
                        or K:IsKeyDown(Enum["KeyCode"]["LeftShift"])
                      local F = Y and 17 or 10
                      local d = F * u
                      if tick() - j <= 1.35 then
                        if type(y) == "number" and y < d then
                          y = d
                        end
                        if type(V) == "number" and V < 17 * u then
                          V = 17 * u
                        end
                      end
                    end
                    if I["FakePerkLithe"] and (not Fc() and tick() < (_G["_fAstQuickRecEnd"] or 0)) then
                      if type(y) == "number" and y < 27.2 then
                        y = 27.2
                      end
                      if type(V) == "number" and V < 27.2 then
                        V = 27.2
                      end
                    elseif (I["FakePerkSnakeStep"] or I["FakePerkHyperactive"]) and not Fc() then
                      local j = K:IsKeyDown(Enum["KeyCode"]["LeftControl"])
                        or K:IsKeyDown(Enum["KeyCode"]["C"])
                        or (o:GetAttribute("Crouching") == true)
                        or (o:GetAttribute("IsCrouching") == true)
                        or (o:GetAttribute("Crouchingserver") == true)
                      local u = (o:GetAttribute("Sprinting") == true)
                        or (o:GetAttribute("IsRunning") == true)
                        or K:IsKeyDown(Enum["KeyCode"]["LeftShift"])
                      if I["FakePerkSnakeStep"] and (j and (type(y) == "number" and (y >= 3 and y < 9.2))) then
                        y = 9.2
                      elseif
                        I["FakePerkHyperactive"]
                        and ((not j) and ((not u) and (type(y) == "number" and (y >= 8 and y < 14.5))))
                      then
                        y = 14.5
                      end
                    end
                  end
                  return Y(u, F, y, V, S, f)
                end
              end
            end
          end
        end)
      end
      local D = false
      local function x()
        if D then
          return
        end
        D = true
        pcall(function()
          local j = J:FindFirstChild("Modules")
          local u = j and j:FindFirstChild("Survivors")
          if not u then
            return
          end
          local Y = u:FindFirstChild("SurvivorVault")
          local F = nil
          if Y then
            local j = require(Y)
            F = j
            if j and (type(j["evaluate"]) == "function" and not j["_fAstVaultHooked"]) then
              j["_fAstVaultHooked"] = true
              local u = j["evaluate"]
              j["evaluate"] = function(j, Y)
                if type(Y) == "table" and not Y["blocked"] then
                  local j = _G["_fAstActiveConfig"] or I
                  local u = j["FastVault"] and not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("FastVault"))
                  if u then
                    return true, "ready", 4
                  end
                end
                return u(j, Y)
              end
            end
          end
          pcall(function()
            local j = u:FindFirstChild("SurvivorAnimationsController")
            if not j then
              return
            end
            local Y = require(j)
            if not Y then
              return
            end
            local function d(j, u, Y, F, d)
              local e = Instance["new"]("CFrameValue")
              e["Value"] = j["CFrame"]
              local S = U:Create(e, TweenInfo["new"](Y, Enum["EasingStyle"]["Linear"]), { ["Value"] = F })
              local f = A["RenderStepped"]:Connect(function()
                if not j["Parent"] or not u["Parent"] or u["Health"] <= 0 or (d and not d()) then
                  S:Cancel()
                  return
                end
                u["AutoRotate"] = false
                j["AssemblyAngularVelocity"] = Vector3["zero"]
                j["AssemblyLinearVelocity"] = Vector3["new"](0, j["AssemblyLinearVelocity"]["Y"], 0)
                j["CFrame"] = e["Value"]
              end)
              S:Play()
              local y = S["Completed"]:Wait()
              f:Disconnect()
              e:Destroy()
              return y == Enum["PlaybackState"]["Completed"]
                and (j["Parent"] ~= nil and (u["Parent"] ~= nil and (u["Health"] > 0 and (not d or d()))))
            end
            if type(Y["_onVaultAnimation"]) == "function" and not Y["_fAstVaultAnimHooked"] then
              Y["_fAstVaultAnimHooked"] = true
              local j = Y["_onVaultAnimation"]
              Y["_onVaultAnimation"] = function(u, Y, e, S)
                local f = _G["_fAstActiveConfig"] or I
                if not (f["FastVault"] and not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("FastVault"))) then
                  return j(u, Y, e, S)
                end
                if not (u and (u["character"] and (u["humanoid"] and (u["humanoidRootPart"] and u["animator"])))) then
                  return
                end
                if u["isVaulting"] then
                  return
                end
                u["character"]:SetAttribute(
                  "__VaultFireCount",
                  (u["character"]:GetAttribute("__VaultFireCount") or 0) + 1
                )
                if u["humanoidRootPart"]:HasTag("doing action") then
                  return
                end
                local y, V = u:_validateFastVault(Y, true)
                local o = true
                e = true
                u["character"]:SetAttribute("VaultTier", "fast")
                u["character"]:SetAttribute("VaultReason", V or "ready")
                if u["_runUpSamples"] then
                  table["clear"](u["_runUpSamples"])
                end
                u:_stopAllAnimations()
                u["isVaulting"] = true
                u["vaultToken"] = (u["vaultToken"] or 0) + 1
                local A = u["vaultToken"]
                local K = Y and Y["Parent"]
                local g = K and K:FindFirstChild("inviswall")
                local J = K and K:FindFirstChild("Bottom")
                local U = u["character"]:FindFirstChild("HumanoidRootPart") or u["humanoidRootPart"]
                u["vaultEntryCFrame"] = U["CFrame"]
                u["activeVaultPoint"] = Y
                u["activeVaultRequestId"] = S
                u["activeVaultWall"] = g
                u["activeVaultBottom"] = J
                u["activeVaultWallCollision"] = g and g["CanCollide"]
                u["activeVaultBottomCollision"] = J and J["CanCollide"]
                u["vaultEvent"]:FireServer(Y, e, S, u["character"], nil)
                u["character"]:SetAttribute("ChainPullbackFacePoint", U["Position"])
                u["character"]:SetAttribute("ChainPullbackAxis", Y["CFrame"]["LookVector"])
                u:_setWalkSpeedInstant(0)
                u["humanoid"]["JumpPower"] = 0
                u["humanoid"]["AutoRotate"] = false
                local n = Y["CFrame"] * CFrame["new"](0, 2, -1)
                local Z = U["Position"] - n["Position"]
                local R = (Vector3["new"](Z["X"], 0, Z["Z"]))["Magnitude"]
                local N = math["max"]((e and u["runSpeed"] or u["normalWalkSpeed"]) * (u:_getSpeedBoost()), 1)
                local G = Fg["vault"]()
                local c = math["clamp"](G, 1, 2)
                local D = math["clamp"](0.22 / c, 0.1, 0.22)
                local x = math["clamp"]((R / N) / c, 0.02, D)
                local s = u:_getWindupStride(e)
                u["character"]:SetAttribute("overridelookscript", true)
                local L = d(U, u["humanoid"], x, n, function()
                  return u["vaultToken"] == A and u["isVaulting"]
                end)
                local function h(j)
                  if s and s["IsPlaying"] then
                    s:Stop(j or 0.15)
                  end
                end
                if L and u["vaultToken"] == A then
                  local j = false
                  local d
                  if o and u["character"]:GetAttribute("Flowstate") then
                    d = "finessevault"
                    j = true
                  elseif o then
                    d = (math["random"]() < 0.5) and "RunningVaultAnimation" or "RunningVaultAnimation2"
                    task["delay"](0.1, function()
                      pcall(function()
                        u["fastvault"]:FireServer(u["player"])
                      end)
                    end)
                  else
                    d = "WalkingVaultAnimation"
                  end
                  local e = (u["smartAnimations"] and u["smartAnimations"][d]) or u:_tryLoadSmartAnimation(d)
                  if u["vaultToken"] == A and u["isVaulting"] then
                    u["activeVaultTrack"] = e
                    if e then
                      if g then
                        g["CanCollide"] = false
                      end
                      if J then
                        J["CanCollide"] = false
                      end
                      local j = nil
                      pcall(function()
                        j = (e:GetMarkerReachedSignal("isvaulting")):Connect(function()
                          if u["vaultToken"] == A and u["isVaulting"] then
                            u["VaultCompleteEventpart1"]:FireServer(S, u["character"])
                          end
                        end)
                      end)
                      h(0.12)
                      local Y = math["clamp"](Fg["vault"](), 1, 2.15)
                      pcall(function()
                        e:Play(Y, true)
                      end)
                      if j then
                        pcall(function()
                          j:Disconnect()
                        end)
                      end
                    end
                    h(0.12)
                    if u["vaultToken"] ~= A then
                      return
                    end
                    u["_lastVaultWindow"] = K
                    u["_lastVaultWindowUntil"] = os["clock"]() + ((F and F["REPEAT_WINDOW_TIME"]) or 2)
                    u["isVaulting"] = false
                    u["character"]:SetAttribute("overridelookscript", false)
                    u["humanoid"]["JumpPower"] = 0
                    u["humanoid"]["AutoRotate"] = true
                    u:_finishVaultOrSlideSpeed(true)
                    if g then
                      g["CanCollide"] = true
                    end
                    if J then
                      J["CanCollide"] = true
                    end
                    if u["motherscript"] then
                      u["motherscript"]:SetAttribute("isVaulting", false)
                    end
                    u["activeVaultTrack"] = nil
                    u["activeVaultPoint"] = nil
                    u["activeVaultWall"] = nil
                    u["activeVaultBottom"] = nil
                    u:_checkConditions()
                    task["wait"](0.03)
                    u["VaultCompleteEvent"]:FireServer(Y, j, S, u["character"])
                    return
                  end
                  h(0.1)
                  if u["isVaulting"] and u["activeVaultRequestId"] == S then
                    u:_cancelVaultTraversal()
                  end
                  return
                end
                h(0.1)
                if not u["isVaulting"] then
                  return
                end
                u["isVaulting"] = false
                u["character"]:SetAttribute("overridelookscript", false)
                u["humanoid"]["AutoRotate"] = true
                u:_finishVaultOrSlideSpeed()
                u["activeVaultPoint"] = nil
                u["activeVaultWall"] = nil
                u["activeVaultBottom"] = nil
                if u["motherscript"] then
                  u["motherscript"]:SetAttribute("isVaulting", false)
                end
                u:_checkConditions()
              end
            end
            if type(Y["_onPalletSlide"]) == "function" and not Y["_fAstSlideAnimHooked"] then
              Y["_fAstSlideAnimHooked"] = true
              local j = Y["_onPalletSlide"]
              local function u(j)
                local u = j and j["Parent"]
                while u and u ~= workspace do
                  if
                    u:GetAttribute("PalletState") == "Broken"
                    or u:GetAttribute("BreakthroughSmashed")
                    or u:GetAttribute("PursuitSmashed")
                  then
                    return false
                  end
                  u = u["Parent"]
                end
                return j ~= nil and j["Parent"] ~= nil
              end
              Y["_onPalletSlide"] = function(Y, F, e, S)
                local f = _G["_fAstActiveConfig"] or I
                if
                  not (f["FastPalletSlide"] and not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("FastPalletSlide")))
                then
                  return j(Y, F, e, S)
                end
                if not (Y and (Y["character"] and (Y["humanoid"] and (Y["humanoidRootPart"] and F)))) then
                  return
                end
                if Y["isSlideingPallet"] or Y["humanoidRootPart"]:HasTag("doing action") then
                  return
                end
                e = true
                Y:_stopAllAnimations()
                local y = F["Parent"]
                local V = y and y["PrimaryPart"]
                local o = not (not F:FindFirstChild("Reversed"))
                local A = V and V:FindFirstChild("inviswall")
                local K = Y["character"]:FindFirstChild("HumanoidRootPart") or Y["humanoidRootPart"]
                Y["isSlideingPallet"] = true
                Y["character"]:SetAttribute("overridelookscript", true)
                Y["characterspeed"] = K["Velocity"]["Magnitude"]
                Y["slideToken"] = (Y["slideToken"] or 0) + 1
                local g = Y["slideToken"]
                Y["slideEntryCFrame"] = K["CFrame"]
                Y["activeSlidePoint"] = F
                Y["activeSlideRequestId"] = S
                Y["activeSlideWall"] = A
                Y["activeSlideWallCollision"] = A and A["CanCollide"]
                Y["character"]:SetAttribute("ChainPullbackFacePoint", K["Position"])
                Y["character"]:SetAttribute("ChainPullbackAxis", F["CFrame"]["LookVector"])
                Y:_setWalkSpeedInstant(0)
                Y["humanoid"]["JumpPower"] = 0
                Y["humanoid"]["AutoRotate"] = false
                local J = Y:_getWindupStride(true)
                local U = F["CFrame"] * CFrame["new"](0.05, 0.9, 0.4)
                local n = K["Position"] - U["Position"]
                local Z = (Vector3["new"](n["X"], 0, n["Z"]))["Magnitude"]
                local R = math["max"]((Y["runSpeed"] or Y["normalWalkSpeed"] or 16) * (Y:_getSpeedBoost()), 1)
                local N = Fg["palletSlide"]()
                local G = math["clamp"](N, 1, 2.2)
                local c = math["clamp"](0.2 / G, 0.08, 0.2)
                local D = math["clamp"]((Z / R) / G, 0.016, c)
                local x = d(K, Y["humanoid"], D, U, function()
                  return Y["slideToken"] == g and Y["isSlideingPallet"]
                end)
                local function s(j)
                  if J and J["IsPlaying"] then
                    J:Stop(j or 0.1)
                  end
                end
                if x and Y["slideToken"] == g then
                  local j = o and "RunningSlideAnimationReversed2" or "RunningSlideAnimation2"
                  local d = (Y["smartAnimations"] and Y["smartAnimations"][j]) or Y:_tryLoadSmartAnimation(j)
                  if Y["slideToken"] == g and Y["isSlideingPallet"] then
                    Y["activeSlideTrack"] = d
                    if d then
                      if A then
                        A["CanCollide"] = false
                      end
                      s(0.08)
                      local j = math["clamp"](Fg["palletSlide"](), 1, 2.15)
                      pcall(function()
                        d:Play(j, true)
                      end)
                    end
                    s(0.08)
                    if Y["slideToken"] == g then
                      Y["isSlideingPallet"] = false
                      Y["activeSlideTrack"] = nil
                      Y["activeSlidePoint"] = nil
                      Y["activeSlideWall"] = nil
                      Y["character"]:SetAttribute("overridelookscript", false)
                      Y["humanoid"]["JumpPower"] = 0
                      Y["humanoid"]["AutoRotate"] = true
                      if A and u(A) then
                        A["CanCollide"] = true
                      end
                      if Y["motherscript"] then
                        Y["motherscript"]:SetAttribute("isSliding", false)
                      end
                      Y:_finishVaultOrSlideSpeed(true)
                      pcall(function()
                        local j = Y:_getDesiredBaseSpeed()
                        if j and j > 0 then
                          Y:_setWalkSpeedInstant(j)
                        end
                      end)
                      Y:_checkConditions()
                      Y["slideCompleteEvent"]:FireServer(F, S, Y["character"])
                    end
                    return
                  end
                  s(0.08)
                  if Y["isSlideingPallet"] and Y["activeSlideRequestId"] == S then
                    Y:_cancelSlideTraversal()
                  end
                  return
                end
                s(0.08)
                if Y["isSlideingPallet"] then
                  Y["isSlideingPallet"] = false
                  Y["character"]:SetAttribute("overridelookscript", false)
                  Y["humanoid"]["AutoRotate"] = true
                  Y:_finishVaultOrSlideSpeed()
                  Y["activeSlidePoint"] = nil
                  Y["activeSlideWall"] = nil
                  if Y["motherscript"] then
                    Y["motherscript"]:SetAttribute("isSliding", false)
                  end
                  Y:_checkConditions()
                end
              end
            end
            if type(Y["_getDesiredBaseSpeed"]) == "function" and not Y["_fAstAutoSprintHooked"] then
              Y["_fAstAutoSprintHooked"] = true
              local j = Y["_getDesiredBaseSpeed"]
              local u = Y["_checkConditions"]
              local function F(j)
                if type(j) ~= "table" or not j["character"] or not j["humanoid"] then
                  return
                end
                local u = _G["_fAstActiveConfig"] or I
                local Y = u and (u["AutoSprint"] == true)
                if Y then
                  local u = j["character"]
                  local Y = j["humanoid"]
                  local F = (type(j["_movementLocked"]) == "function") and j:_movementLocked()
                  local d = Y["MoveDirection"]["Magnitude"] >= 0.05
                  local e = Y["Health"] > 50
                    and (
                      not j["isCtrlHeld"]
                      and (
                        not j["isEmoting"]
                        and (
                          not F and (u:GetAttribute("Crouching") ~= true and (u:GetAttribute("Aiming") ~= true and d))
                        )
                      )
                    )
                  if e then
                    if not j["isShiftHeld"] then
                      j["isShiftHeld"] = true
                      j["_fAstAutoSprinting"] = true
                      if type(j["_syncSprint"]) == "function" then
                        pcall(j["_syncSprint"], j)
                      end
                      if type(j["_refreshMobileButtons"]) == "function" then
                        pcall(j["_refreshMobileButtons"], j)
                      end
                    end
                  elseif j["_fAstAutoSprinting"] then
                    j["_fAstAutoSprinting"] = false
                    if not K:IsKeyDown(Enum["KeyCode"]["LeftShift"]) then
                      j["isShiftHeld"] = false
                      if type(j["_syncSprint"]) == "function" then
                        pcall(j["_syncSprint"], j)
                      end
                      if type(j["_refreshMobileButtons"]) == "function" then
                        pcall(j["_refreshMobileButtons"], j)
                      end
                    end
                  end
                elseif j["_fAstAutoSprinting"] then
                  j["_fAstAutoSprinting"] = false
                  if not K:IsKeyDown(Enum["KeyCode"]["LeftShift"]) then
                    j["isShiftHeld"] = false
                    if type(j["_syncSprint"]) == "function" then
                      pcall(j["_syncSprint"], j)
                    end
                    if type(j["_refreshMobileButtons"]) == "function" then
                      pcall(j["_refreshMobileButtons"], j)
                    end
                  end
                end
              end
              Y["_getDesiredBaseSpeed"] = function(B, ...)
                pcall(F, B)
                return j(B, ...)
              end
              if type(u) == "function" then
                Y["_checkConditions"] = function(j, ...)
                  pcall(F, j)
                  return u(j, ...)
                end
              end
            end
          end)
        end)
      end
      local s = false
      local function L()
        if s then
          return
        end
        s = true
        pcall(function()
          local j = J:FindFirstChild("Modules")
          local u = j and j:FindFirstChild("Survivors")
          if not u then
            return
          end
          local Y = u:FindFirstChild("SurvivorActions")
          if Y then
            local j = require(Y)
            if j and (type(j["startPalletSlide"]) == "function" and not j["_fAstSlideHooked"]) then
              j["_fAstSlideHooked"] = true
              local u = j["startPalletSlide"]
              j["startPalletSlide"] = function(j, Y)
                local F = _G["_fAstActiveConfig"] or I
                if
                  F["FastPalletSlide"]
                  and (
                    not (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("FastPalletSlide"))
                    and (type(j) == "table" and j["character"])
                  )
                then
                  local F = Fg["palletSlideAttr"]()
                  pcall(function()
                    local u = j["character"]:GetAttribute("vaultspeed")
                    if u == nil or math["abs"]((tonumber(u) or 1) - F) > 0.01 then
                      j["character"]:SetAttribute("vaultspeed", F)
                    end
                  end)
                  local d = j["getSprintFlag"]
                  j["getSprintFlag"] = function()
                    return true
                  end
                  local e, S = pcall(u, j, Y)
                  j["getSprintFlag"] = d
                  if not e then
                    warn(S)
                  end
                  return
                end
                return u(j, Y)
              end
            end
          end
        end)
      end
      _G["_fAstEnsureSurvMoveHook"] = G
      _G["_fAstEnsureSurvAnimHook"] = x
      _G["_fAstEnsureSurvActHook"] = L
      if I["AntiFallSlow"] or I["FakePerkLithe"] or I["FakePerkSnakeStep"] or I["FakePerkHyperactive"] then
        G()
      end
      if I["FastVault"] or I["FastPalletSlide"] or I["AutoSprint"] then
        x()
      end
      if I["FastPalletSlide"] then
        L()
      end
      local h = nil
      xg = function(j)
        if h then
          pcall(function()
            h:Disconnect()
          end)
          h = nil
        end
        if not j then
          return
        end
        if I["AntiFallSlow"] and j:GetAttribute("PaceCap") ~= nil then
          pcall(function()
            j:SetAttribute("PaceCap", nil)
          end)
        end
        h = (j:GetAttributeChangedSignal("PaceCap")):Connect(function()
          if I["AntiFallSlow"] and j:GetAttribute("PaceCap") ~= nil then
            pcall(function()
              j:SetAttribute("PaceCap", nil)
            end)
          end
        end)
        table["insert"](c, h)
      end
      if N["Character"] then
        pcall(xg, N["Character"])
      end
      if I["AntiFallSlow"] then
        pcall(Dg, false)
      end
      local W = RaycastParams["new"]()
      W["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      W["IgnoreWater"] = true
      W["RespectCanCollide"] = true
      local v = OverlapParams["new"]()
      v["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      local E = false
      local function X()
        if E then
          return
        end
        E = true
        pcall(function()
          local j = J:FindFirstChild("Modules")
          local u = j and j:FindFirstChild("WallSlide")
          if u then
            local j = require(u)
            if j and not j["_fAstDashHooked"] then
              j["_fAstDashHooked"] = true
              if type(j["getMove"]) == "function" then
                local u = j["getMove"]
                j["getMove"] = function(...)
                  if Zg then
                    return nil
                  end
                  return u(...)
                end
              end
              if type(j["resolve"]) == "function" then
                local u = j["resolve"]
                j["resolve"] = function(j, ...)
                  if Zg then
                    return j
                  end
                  return u(j, ...)
                end
              end
            end
          end
        end)
      end
      sg = function()
        if not I["DeadHard"] then
          return
        end
        if t(N) and dc() then
          return
        end
        X()
        local j = tick()
        if j < Rg or j < V or Zg then
          return
        end
        local u = N and N["Character"]
        local Y = u and u:FindFirstChildOfClass("Humanoid")
        local F = u and u:FindFirstChild("HumanoidRootPart")
        if not u or not Y or not F or Y["Health"] <= 1 then
          return
        end
        if
          u:GetAttribute("Knocked") == true
          or u:GetAttribute("IsCarried") == true
          or u:GetAttribute("IsHooked") == true
          or u:GetAttribute("Trapped") == true
          or u:GetAttribute("Rooted") == true
          or u:GetAttribute("Immobile") == true
          or u:GetAttribute("IsStunned") == true
          or u:GetAttribute("AC_ServerAnchor") == true
          or F["Anchored"]
        then
          return
        end
        local d = Y["MoveDirection"]
        local o = Vector3["new"](d["X"], 0, d["Z"])
        if o["Magnitude"] < 0.05 then
          local j = F["CFrame"]["LookVector"]
          o = Vector3["new"](j["X"], 0, j["Z"])
        end
        if o["Magnitude"] < 0.01 then
          return
        end
        local A = o["Unit"]
        local K = math["clamp"](tonumber(I["DeadHardDist"]) or 4.5, 2, 10)
        W["FilterDescendantsInstances"] = { u }
        local g = K
        local J = workspace:Raycast(F["Position"], A * (K + 1.2), W)
        local U = workspace:Raycast(F["Position"] + Vector3["new"](0, 1.4, 0), A * (K + 1.2), W)
        local n = nil
        if J and (J["Instance"] and J["Instance"]["CanCollide"]) then
          n = J["Distance"]
        end
        if U and (U["Instance"] and U["Instance"]["CanCollide"]) then
          if not n or U["Distance"] < n then
            n = U["Distance"]
          end
        end
        if n then
          g = math["max"](0, n - 1.5)
        end
        if g < 0.6 then
          return
        end
        local Z = math["clamp"](tonumber(I["DeadHardCooldown"]) or 2.5, 2, 15)
        local R = 25
        local G = math["clamp"](g / 16, 0.24, 0.36)
        Ng = Z
        y = j
        Rg = j + Z
        S = A
        f = R
        e = j + G
        Zg = true
      end
      Ig = function()
        if not Zg then
          return
        end
        if tick() >= e then
          return
        end
      end
      _G["_fAstFallSlowAttrs"] = { "FallSlow", "LandingSlow", "FallStagger", "LandStagger", "Staggered" }
      _G["_fAstAntiFallChar"] = nil
      local O, q, b = nil, nil, nil
      local k = 0
      Lg = function(F)
        local d = tick()
        local o = N and N["Character"]
        if o ~= O then
          O = o
          q = o and o:FindFirstChildOfClass("Humanoid") or nil
          b = o and o:FindFirstChild("HumanoidRootPart") or nil
        else
          if o then
            if not q or q["Parent"] ~= o then
              q = o:FindFirstChildOfClass("Humanoid")
            end
            if not b or b["Parent"] ~= o then
              b = o:FindFirstChild("HumanoidRootPart")
            end
          end
        end
        local A = q
        local J = b
        if o and o:GetAttribute("AC_ServerAnchor") == true then
          V = math["max"](V, d + 1.2)
        end
        if Zg then
          local j = (not o or not A or not J or A["Health"] <= 1)
            or (d >= e)
            or J["Anchored"]
            or (o:GetAttribute("AC_ServerAnchor") == true)
            or (o:GetAttribute("Knocked") == true)
            or (o:GetAttribute("Rooted") == true)
            or (o:GetAttribute("Immobile") == true)
            or (o:GetAttribute("IsStunned") == true)
          if j then
            Zg = false
            Gg()
          else
            local j = math["max"](0.1, e - y)
            local u = math["clamp"]((d - y) / j, 0, 1)
            local Y = u <= 0.6 and f or (f + (20 - f) * ((u - 0.6) / 0.4))
            local V = math["clamp"](tonumber(F) or 0.016, 0.004, 0.035)
            local A = J["AssemblyLinearVelocity"]
            local K = Vector3["new"](A["X"], 0, A["Z"])
            local g = math["max"](0, K:Dot(S))
            local U = math["clamp"](Y - g, 0, 14)
            local n = math["clamp"](U * V, 0, 0.45)
            if n > 0.005 then
              W["FilterDescendantsInstances"] = { o }
              local j = n + 1.35
              local u = workspace:Raycast(J["Position"], S * j, W)
              local Y = workspace:Raycast(J["Position"] + Vector3["new"](0, 1.3, 0), S * j, W)
              if
                (u and (u["Instance"] and u["Instance"]["CanCollide"]))
                or (Y and (Y["Instance"] and Y["Instance"]["CanCollide"]))
              then
                Zg = false
                Gg()
              else
                J["CFrame"] = J["CFrame"] + (S * n)
              end
            end
          end
        end
        if not o or not A or not J or A["Health"] <= 1 then
          u = false
          return
        end
        local U = A:GetState()
        local n = (A["FloorMaterial"] == Enum["Material"]["Air"])
          or (U == Enum["HumanoidStateType"]["Freefall"])
          or (U == Enum["HumanoidStateType"]["Jumping"])
        if n then
          if not _G["_fAstAirStartTick"] then
            _G["_fAstAirStartTick"] = d
          end
          if (d - _G["_fAstAirStartTick"]) >= 0.25 then
            j = d
            u = true
            local F = J["AssemblyLinearVelocity"]
            local e = Vector3["new"](F["X"], 0, F["Z"])
            if e["Magnitude"] > 1 then
              Y = e
            end
          end
        else
          _G["_fAstAirStartTick"] = nil
        end
        if I["AntiFallSlow"] and not (t(N) and dc()) then
          if _G["_fAstAntiFallChar"] ~= o then
            _G["_fAstAntiFallChar"] = o
            pcall(function()
              A:SetStateEnabled(Enum["HumanoidStateType"]["FallingDown"], false)
              A:SetStateEnabled(Enum["HumanoidStateType"]["Ragdoll"], false)
            end)
          end
          local Y = (u and not n)
          local F = (d - j <= 1.25)
          if n or Y or F or (d - k) >= 0.15 then
            k = d
            local j = _G["_fAstFallSlowAttrs"]
            if j then
              for u = 1, #j, 1 do
                local Y = j[u]
                local F = o:GetAttribute(Y)
                if F == true then
                  pcall(function()
                    o:SetAttribute(Y, false)
                  end)
                elseif type(F) == "number" and F > 0 then
                  pcall(function()
                    o:SetAttribute(Y, 0)
                  end)
                end
              end
            end
          end
          if (Y or F) and g(o, A) then
            local j = tonumber(o:GetAttribute("speedboost")) or 1
            if j < 1 then
              pcall(function()
                o:SetAttribute("speedboost", 1)
              end)
              j = 1
            end
            local u = (o:GetAttribute("Sprinting") == true)
              or (o:GetAttribute("IsRunning") == true)
              or K:IsKeyDown(Enum["KeyCode"]["LeftShift"])
            local Y = (u and 17 or 10) * math["max"](j, 1)
            if A["WalkSpeed"] < Y then
              A["WalkSpeed"] = Y
            end
          end
        end
        if not n then
          u = false
        end
        if not t(N) and (A["MoveDirection"]["Magnitude"] > 0.05 and A["WalkSpeed"] <= 1.2) then
          local j = o:FindFirstChild("CheckInterractable")
          local u = (o:GetAttribute("Knocked") == true)
            or (o:GetAttribute("IsCarried") == true)
            or (o:GetAttribute("IsHooked") == true)
            or (o:GetAttribute("Trapped") == true)
            or (o:GetAttribute("Rooted") == true)
            or (o:GetAttribute("IsStunned") == true)
            or (o:GetAttribute("AC_ServerAnchor") == true)
            or (o:GetAttribute("Immobile") == true)
            or (o:GetAttribute("IsVaulting") == true)
            or (o:GetAttribute("isvaulting") == true)
            or (o:GetAttribute("issliding") == true)
            or (
              j
              and (
                j:GetAttribute("isRepairing") == true
                or j:GetAttribute("isHealing") == true
                or j:GetAttribute("isUnhooking") == true
                or j:GetAttribute("isExiting") == true
                or j:GetAttribute("isVaulting") == true
                or j:GetAttribute("isSliding") == true
                or j:GetAttribute("isDroppingPallet") == true
              )
            )
          if not u and not J["Anchored"] then
            if not _G["_fAstStuckWalkSince"] then
              _G["_fAstStuckWalkSince"] = d
            elseif (d - _G["_fAstStuckWalkSince"]) >= 0.2 then
              _G["_fAstStuckWalkSince"] = nil
              local j = (o:GetAttribute("Sprinting") == true)
                or (o:GetAttribute("IsRunning") == true)
                or K:IsKeyDown(Enum["KeyCode"]["LeftShift"])
              local u = tonumber(o:GetAttribute("speedboost")) or 1
              A["AutoRotate"] = true
              A["WalkSpeed"] = (j and 17 or 10) * math["max"](u, 1)
            end
          else
            _G["_fAstStuckWalkSince"] = nil
          end
        else
          _G["_fAstStuckWalkSince"] = nil
        end
        if not t(N) and A["Health"] > 1 then
          local j = o:FindFirstChild("CheckInterractable")
          local u = (o:GetAttribute("Knocked") == true)
            or (o:GetAttribute("IsCarried") == true)
            or (o:GetAttribute("IsHooked") == true)
            or (o:GetAttribute("Trapped") == true)
            or (o:GetAttribute("Rooted") == true)
            or (o:GetAttribute("IsStunned") == true)
            or (o:GetAttribute("AC_ServerAnchor") == true)
            or (o:GetAttribute("Immobile") == true)
            or (o:GetAttribute("Parrying") == true)
            or ((_G["_fAstParryActiveUntil"] or 0) > d)
            or (o:GetAttribute("IsVaulting") == true)
            or (o:GetAttribute("isvaulting") == true)
            or (o:GetAttribute("issliding") == true)
            or (
              j
              and (
                j:GetAttribute("isRepairing") == true
                or j:GetAttribute("isHealing") == true
                or j:GetAttribute("isUnhooking") == true
                or j:GetAttribute("isExiting") == true
                or j:GetAttribute("isVaulting") == true
                or j:GetAttribute("isSliding") == true
                or j:GetAttribute("isDroppingPallet") == true
              )
            )
          if not u and not J["Anchored"] then
            if A["AutoRotate"] == false then
              if not _G["_fAstStuckRotSince"] then
                _G["_fAstStuckRotSince"] = d
              elseif (d - _G["_fAstStuckRotSince"]) >= 0.3 then
                _G["_fAstStuckRotSince"] = nil
                A["AutoRotate"] = true
              end
            else
              _G["_fAstStuckRotSince"] = nil
            end
            if o:GetAttribute("overridelookscript") == true then
              if not _G["_fAstStuckLookSince"] then
                _G["_fAstStuckLookSince"] = d
              elseif (d - _G["_fAstStuckLookSince"]) >= 0.35 then
                _G["_fAstStuckLookSince"] = nil
                pcall(function()
                  o:SetAttribute("overridelookscript", false)
                end)
              end
            else
              _G["_fAstStuckLookSince"] = nil
            end
            if R:HasTag(J, "doing action") then
              if not _G["_fAstStuckActionSince"] then
                _G["_fAstStuckActionSince"] = d
              elseif (d - _G["_fAstStuckActionSince"]) >= 1.15 then
                _G["_fAstStuckActionSince"] = nil
                pcall(function()
                  R:RemoveTag(J, "doing action")
                end)
              end
            else
              _G["_fAstStuckActionSince"] = nil
            end
          else
            _G["_fAstStuckRotSince"] = nil
            _G["_fAstStuckLookSince"] = nil
            _G["_fAstStuckActionSince"] = nil
          end
        end
      end
    end)()
  end
  local hg
  local Wg
  do
    (function()
      local j = {}
      local u = setmetatable({}, { ["__mode"] = "k" })
      local Y = OverlapParams["new"]()
      Y["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      local F = RaycastParams["new"]()
      F["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      local d = nil
      local e = 0
      hg = function()
        for j, u in pairs(j) do
          if j and j["Parent"] then
            pcall(function()
              j["LocalTransparencyModifier"] = 0
            end)
          end
        end
        table["clear"](j)
      end
      local function S(j, Y)
        if not j or not j:IsA("BasePart") then
          return true
        end
        if j == workspace["Terrain"] then
          return true
        end
        if j["Transparency"] >= 0.92 then
          return true
        end
        local F = j["Position"]["Y"] + (j["Size"]["Y"] * 0.5)
        if F <= (Y["Y"] - 2.1) and (j["Size"]["X"] >= 10 or j["Size"]["Z"] >= 10) then
          return true
        end
        if j["Size"]["Y"] <= 5.2 and F <= (Y["Y"] + 2) then
          return true
        end
        local d = u[j]
        if d == nil then
          d = false
          local Y = j
          while Y and Y ~= workspace do
            local j = Y["Name"]:lower()
            if
              j:find("window")
              or j:find("vault")
              or j:find("pallet")
              or j:find("fence")
              or j:find("rail")
              or j:find("barrier")
              or j:find("barricade")
              or j:find("hedge")
              or j:find("gate")
              or R:HasTag(Y, "pallet")
              or Y:GetAttribute("PalletState") ~= nil
            then
              d = true
              break
            end
            if Y:IsA("Model") and Y:FindFirstChildOfClass("Humanoid") then
              d = true
              break
            end
            Y = Y["Parent"]
          end
          u[j] = d
        end
        if d then
          return true
        end
        if j["Size"]["Y"] <= 7.5 and type(_G["_fAstWindowPositions"]) == "table" then
          local u = j["Position"]
          for j, Y in ipairs(_G["_fAstWindowPositions"]) do
            if math["abs"](u["Y"] - Y["Y"]) <= 4.5 then
              local j = u["X"] - Y["X"]
              local F = u["Z"] - Y["Z"]
              if (j * j + F * F) <= 20.25 then
                return true
              end
            end
          end
        end
        return false
      end
      local function f(j, u)
        j["LocalTransparencyModifier"] = u
      end
      local y = nil
      local V = nil
      Wg = function()
        if not I["WallXray"] or not dc() then
          if next(j) then
            hg()
          end
          y = nil
          V = nil
          return
        end
        local u = tick()
        local A = isMobile and 0.42 or 0.28
        if u - e < A then
          return
        end
        e = u
        local K = N["Character"]
        local g = K and K:FindFirstChild("HumanoidRootPart")
        local J = workspace["CurrentCamera"]
        if not K or not g or not J then
          if next(j) then
            hg()
          end
          return
        end
        local U = 10
        local n = {}
        if d ~= K then
          d = K
          local j = { K }
          Y["FilterDescendantsInstances"] = j
          F["FilterDescendantsInstances"] = j
          y = nil
        end
        local Z = g["Position"]
        if not y or ((Z - y))["Magnitude"] >= 2.2 or not V then
          y = Z
          local j, u = pcall(function()
            return workspace:GetPartBoundsInRadius(Z, U, Y)
          end)
          V = (j and type(u) == "table") and u or {}
        end
        for j, u in ipairs(V) do
          if u and (u["Parent"] and not S(u, Z)) then
            n[u] = true
          end
        end
        local R = J["CFrame"]["Position"]
        for j, u in ipairs(o:GetPlayers()) do
          if u ~= N and (t(u) and u["Character"]) then
            local j = u["Character"]:FindFirstChild("HumanoidRootPart") or u["Character"]:FindFirstChild("Torso")
            if j and ((j["Position"] - g["Position"]))["Magnitude"] <= 85 then
              local u = j["Position"] - R
              if u["Magnitude"] > 1 then
                local j = workspace:Raycast(R, u, F)
                if j and (j["Instance"] and not S(j["Instance"], g["Position"])) then
                  n[j["Instance"]] = true
                end
              end
            end
          end
        end
        for u, Y in pairs(n) do
          if u["LocalTransparencyModifier"] ~= 0.72 then
            pcall(f, u, 0.72)
          end
          j[u] = true
        end
        for u, Y in pairs(j) do
          if not n[u] then
            if u and u["Parent"] then
              pcall(f, u, 0)
            end
            j[u] = nil
          end
        end
      end
    end)()
  end
  table["insert"](
    c,
    A["Stepped"]:Connect(function()
      if Zg then
        pcall(Ig)
      end
    end)
  )
  table["insert"](
    c,
    A["Heartbeat"]:Connect(function(j)
      pcall(Lg, j)
      pcall(Wg)
      if
        _G["_fAstUpdateAuraRings"]
        and (
          I["PlayerAuraRing"]
          or I["CosmeticWings"]
          or I["PlayerHeadHalo"]
          or I["CosmeticSoulTrail"]
          or I["CosmeticOrbitOrbs"]
          or I["CosmeticJumpWave"]
          or I["CosmeticBodyAura"]
        )
      then
        pcall(_G["_fAstUpdateAuraRings"])
      end
    end)
  )
  Y = function(j)
    if j["isPlayer"] and j["player"] then
      local u = j["player"]["Character"]
      if u then
        local j = u:FindFirstChild("Head")
        if j and j:IsA("BasePart") then
          return j["Position"], j
        end
        local Y = u:FindFirstChild("HumanoidRootPart") or u:FindFirstChild("Torso") or u["PrimaryPart"]
        if Y and Y:IsA("BasePart") then
          return Y["Position"], Y
        end
        local F = u:FindFirstChildWhichIsA("BasePart")
        if F then
          return F["Position"], F
        end
      end
    end
    if j["posPart"] and (j["posPart"]["Parent"] and j["posPart"]:IsA("BasePart")) then
      return j["posPart"]["Position"], j["posPart"]
    end
    if j["target"] and j["target"]["Parent"] then
      if j["target"]:IsA("BasePart") then
        return j["target"]["Position"], j["target"]
      elseif j["target"]:IsA("Model") then
        local u = j["target"]["PrimaryPart"] or j["target"]:FindFirstChildWhichIsA("BasePart")
        if u then
          return u["Position"], u
        end
        local Y, F = pcall(function()
          return (j["target"]:GetPivot())["Position"]
        end)
        if Y and F then
          return F, j["target"]
        end
      end
    end
    return nil, nil
  end
  pcall(function()
    local j = N:FindFirstChild("PlayerGui")
    local u = j and j:FindFirstChild("ProgressPromptGui")
    local Y = u and u:FindFirstChild("Frame")
    local F = Y and Y:FindFirstChild("TextLabel")
    local d = J:FindFirstChild("Remotes")
    local e = d and d:FindFirstChild("Progress")
    local S = e and e:FindFirstChild("ProgressUpdateEvent")
    if S and F then
      local j = S["OnClientEvent"]:Connect(function(j, u, Y)
        if Y and (j and u) then
          task["defer"](function()
            pcall(function()
              F["Text"] = string["format"]("%s (%d%%)", tostring(u), math["clamp"](math["floor"](j), 0, 100))
            end)
          end)
        end
      end)
      table["insert"](c, j)
    end
  end)
  local vg = nil
  local Eg = nil
  local Xg = true
  local Og, qg = nil, nil
  local bg = nil
  local kg = (_G["_fAstMouseRunId"] or 0) + 1
  _G["_fAstMouseRunId"] = kg
  local function mg(j)
    if a() then
      return
    end
    if j then
      if not Og or not Og["Parent"] then
        local j = N and N:FindFirstChild("PlayerGui")
        if j then
          local u = j:FindFirstChild("fAst_ModalUnlock")
          if u then
            pcall(function()
              u:Destroy()
            end)
          end
          Og = Instance["new"]("ScreenGui")
          Og["Name"] = "fAst_ModalUnlock"
          Og["ResetOnSpawn"] = false
          Og["DisplayOrder"] = -10
          Og["Parent"] = j
          qg = Instance["new"]("TextButton")
          qg["Name"] = "ModalBtn"
          qg["Size"] = UDim2["fromOffset"](0, 0)
          qg["BackgroundTransparency"] = 1
          qg["Text"] = ""
          qg["Active"] = false
          qg["Selectable"] = false
          qg["Modal"] = true
          qg["Visible"] = true
          qg["Parent"] = Og
        end
      end
      if Og then
        Og["Enabled"] = true
      end
      if qg then
        qg["Modal"] = true
        qg["Visible"] = true
      end
    else
      if qg then
        pcall(function()
          qg["Modal"] = false
          qg["Visible"] = false
        end)
      end
      if Og then
        pcall(function()
          Og["Enabled"] = false
          Og:Destroy()
        end)
      end
      Og = nil
      qg = nil
      local j = N and N:FindFirstChild("PlayerGui")
      if j then
        for j, u in ipairs(j:GetChildren()) do
          if u["Name"] == "fAst_ModalUnlock" then
            pcall(function()
              for j, u in ipairs(u:QueryDescendants("GuiButton")) do
                if u:IsA("GuiButton") then
                  u["Modal"] = false
                  u["Visible"] = false
                end
              end
              u["Enabled"] = false
              u:Destroy()
            end)
          end
        end
      end
    end
  end
  do
    local j = 0
    local F = 0
    local d = 0
    local e = false
    local S = false
    local f = game:GetService("GuiService")
    pcall(function()
      A:UnbindFromRenderStep("fAst_MenuMouseGuard")
    end)
    _G["_fAstModalCleanAt"] = 0
    _G["_fAstIsEmoteWheelOpen"] = function()
      local j = N and N:FindFirstChild("PlayerGui")
      if not j then
        return false
      end
      local u = _G["_fAstGameEmotesGui"]
      if not u or u["Parent"] ~= j then
        u = j:FindFirstChild("Emotes")
        _G["_fAstGameEmotesGui"] = u
      end
      if not u then
        return false
      end
      local Y = u:FindFirstChild("EmoteWheel")
      if Y and (Y:IsA("GuiObject") and Y["Visible"]) then
        return true
      end
      local F = u:FindFirstChild("EmoteWheelvip")
      if F and (F:IsA("GuiObject") and F["Visible"]) then
        return true
      end
      return false
    end
    local function V()
      local j = (game:GetService("CoreGui")):FindFirstChild("RobloxGui")
      local u = j and j:FindFirstChild("EmotesMenu")
      local Y = u and u:FindFirstChild("Children")
      local F = Y and Y:FindFirstChild("Main")
      return F and F:FindFirstChild("EmotesWheel") or nil
    end
    local function g()
      if f["MenuIsOpen"] then
        return true
      end
      if K:GetFocusedTextBox() ~= nil then
        return true
      end
      if _G["_fAstIsEmoteWheelOpen"]() then
        return true
      end
      local j = _G["_fAstEmotesWheel"]
      if not j or not j["Parent"] then
        local u = os["clock"]()
        if (u - (_G["_fAstEmotesWheelProbeAt"] or 0)) >= 2 then
          _G["_fAstEmotesWheelProbeAt"] = u
          local Y, F = pcall(V)
          j = Y and F or nil
          _G["_fAstEmotesWheel"] = j
        else
          j = nil
        end
      end
      if j and j["Visible"] then
        return true
      end
      return false
    end
    local U = nil
    local n = nil
    local Z = 0
    local R = false
    A:BindToRenderStep("fAst_MenuMouseGuard", Enum["RenderPriority"]["Last"]["Value"] + 5, function()
      if _G["_fAstMouseRunId"] ~= kg then
        pcall(function()
          A:UnbindFromRenderStep("fAst_MenuMouseGuard")
        end)
        return
      end
      if a() then
        return
      end
      local j = (
        not _G["_fAstStreamModeActive"]
        and (Eg and (Eg["Parent"] ~= nil and (Eg["Visible"] and (Xg and (not y or y["Enabled"])))))
      )
      if j then
        mg(true)
        if K["MouseIcon"] ~= "" then
          bg = K["MouseIcon"]
          K["MouseIcon"] = ""
        end
        K["MouseIconEnabled"] = true
        if not K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton2"]) then
          K["MouseBehavior"] = Enum["MouseBehavior"]["Default"]
        end
      else
        if bg ~= nil then
          K["MouseIcon"] = bg
          bg = nil
        end
        if Eg then
          if not U or U["Parent"] ~= Eg then
            U = Eg:FindFirstChild("ModalFix")
          end
          if U and U["Modal"] then
            pcall(function()
              U["Modal"] = false
            end)
          end
        end
        if Og or qg then
          mg(false)
        end
        local j = tick()
        if (j - (_G["_fAstModalCleanAt"] or 0)) >= 0.25 then
          _G["_fAstModalCleanAt"] = j
          local u = N and N:FindFirstChild("PlayerGui")
          if u then
            for j, u in ipairs(u:GetChildren()) do
              if u["Name"] == "fAst_ModalUnlock" then
                pcall(function()
                  for j, u in ipairs(u:QueryDescendants("GuiButton")) do
                    if u:IsA("GuiButton") then
                      u["Modal"] = false
                      u["Visible"] = false
                    end
                  end
                  u["Enabled"] = false
                  u:Destroy()
                end)
              end
            end
          end
        end
        if not g() and (not Fc() and (N:GetAttribute("spectate") ~= true and N:GetAttribute("IsDead") ~= true)) then
          local j = N["Character"]
          local u = workspace["CurrentCamera"]
          if t(N) then
            if u and u["CameraType"] == Enum["CameraType"]["Custom"] then
              if K["MouseBehavior"] ~= Enum["MouseBehavior"]["LockCenter"] then
                K["MouseBehavior"] = Enum["MouseBehavior"]["LockCenter"]
              end
              if K["MouseIconEnabled"] then
                K["MouseIconEnabled"] = false
              end
            end
          elseif j and (u and u["CameraType"] == Enum["CameraType"]["Custom"]) then
            local u = os["clock"]()
            if n ~= j or (u - Z) >= 0.5 then
              n = j
              Z = u
              R = (j:FindFirstChild("SmoothCamera") ~= nil)
            end
            if R then
              if K["MouseBehavior"] ~= Enum["MouseBehavior"]["LockCenter"] then
                K["MouseBehavior"] = Enum["MouseBehavior"]["LockCenter"]
              end
              if K["MouseIconEnabled"] then
                K["MouseIconEnabled"] = false
              end
            end
          end
          if K["MouseBehavior"] == Enum["MouseBehavior"]["LockCenter"] and K["MouseIconEnabled"] then
            K["MouseIconEnabled"] = false
          end
        end
      end
    end)
    if _G["_fAstMainLoopConn"] then
      pcall(function()
        _G["_fAstMainLoopConn"]:Disconnect()
      end)
      _G["_fAstMainLoopConn"] = nil
    end
    local function G(j, u)
      local Y = j["player"]
      if not Y or not Y["Parent"] then
        return
      end
      local F = Y["Character"]
      if not F then
        return
      end
      if j["highlight"] and j["highlight"]["Adornee"] ~= F then
        j["highlight"]["Adornee"] = F
      end
      local d = a() and 1.25 or 0.75
      if (u - (j["_lastHlCleanAt"] or 0)) >= d then
        j["_lastHlCleanAt"] = u
        for u, Y in ipairs(F:GetChildren()) do
          if Y:IsA("Highlight") and (Y ~= j["highlight"] and (Y["Name"]:sub(1, 5) ~= "fAst_" and Y["Enabled"])) then
            Y["Enabled"] = false
          elseif Y:IsA("Tool") then
            local u = Y:FindFirstChildOfClass("Highlight")
            if u and (u ~= j["highlight"] and (u["Name"]:sub(1, 5) ~= "fAst_" and u["Enabled"])) then
              u["Enabled"] = false
            end
          end
        end
      end
    end
    local function D(j)
      local u = j["_cachedGenBody"]
      if u == nil and j["target"] then
        u = j["target"]:FindFirstChild("GeneratorBody") or false
        j["_cachedGenBody"] = u
      end
      if u and u["Parent"] then
        local Y = u:FindFirstChildOfClass("Highlight")
        if Y and (Y ~= j["highlight"] and (Y["Name"]:sub(1, 5) ~= "fAst_" and Y["Enabled"])) then
          Y["Enabled"] = false
        end
      end
    end
    local x
    x = A["RenderStepped"]:Connect(function()
      if _G["_fAstMouseRunId"] ~= kg then
        if x then
          pcall(function()
            x:Disconnect()
          end)
        end
        return
      end
      local f = a()
      if not f then
        local j = Fc()
        local u = (
          not _G["_fAstStreamModeActive"]
          and (Eg and (Eg["Parent"] ~= nil and (Eg["Visible"] and (Xg and (not y or y["Enabled"])))))
        )
        local Y = K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton2"])
        if u then
          K["MouseIconEnabled"] = true
          if not Y then
            K["MouseBehavior"] = Enum["MouseBehavior"]["Default"]
          end
        elseif j then
          K["MouseIconEnabled"] = true
          if not e then
            if K["MouseBehavior"] == Enum["MouseBehavior"]["LockCenter"] then
              K["MouseBehavior"] = Enum["MouseBehavior"]["Default"]
            end
          end
          if Y then
            if K["MouseBehavior"] == Enum["MouseBehavior"]["Default"] then
              K["MouseBehavior"] = Enum["MouseBehavior"]["LockCurrentPosition"]
            end
          else
            if K["MouseBehavior"] == Enum["MouseBehavior"]["LockCurrentPosition"] then
              K["MouseBehavior"] = Enum["MouseBehavior"]["Default"]
            end
          end
        else
          if not g() then
            if K["MouseBehavior"] == Enum["MouseBehavior"]["LockCenter"] and K["MouseIconEnabled"] then
              K["MouseIconEnabled"] = false
            elseif t(N) and N:GetAttribute("spectate") ~= true then
              local j = workspace["CurrentCamera"]
              if
                j
                and (
                  j["CameraType"] == Enum["CameraType"]["Custom"]
                  and ((j["CFrame"]["Position"] - j["Focus"]["Position"]))["Magnitude"] < 1
                )
              then
                if K["MouseBehavior"] ~= Enum["MouseBehavior"]["LockCenter"] then
                  K["MouseBehavior"] = Enum["MouseBehavior"]["LockCenter"]
                end
                if K["MouseIconEnabled"] then
                  K["MouseIconEnabled"] = false
                end
              end
            end
          end
        end
        e = j
      end
      local V = N["Character"]
      if V then
        if not vg or vg["Parent"] ~= V then
          vg = V:FindFirstChild("HumanoidRootPart")
        end
      else
        vg = nil
      end
      local A = tick()
      if (A - (_G["_fAstEnsureContainerAt"] or 0)) >= 2 then
        _G["_fAstEnsureContainerAt"] = A
        iF()
      end
      local U = (A - F > 30)
      if U then
        F = A
        if I["RemoveVisualEffects"] then
          task["spawn"](pcall, HF)
        end
        if I["FPSBoost"] then
          task["delay"](0.15, pcall, TF)
        end
        task["delay"](0.3, pcall, C)
      end
      local n = (
        I["CustomRedStain"] == true
        or (_G["__fAstTrackedGameStains"] ~= nil and next(_G["__fAstTrackedGameStains"]) ~= nil)
      )
          and 0.06
        or 0.25
      if (A - (_G["__fAstExtraStepTick"] or 0)) >= n then
        pcall(oc)
      end
      local Z = dc()
      if not Z then
        _G["_fAstStuckCamAt"] = nil
        if S then
          S = false
          pcall(pc)
        end
        if U then
          pcall(Yc)
          for j, u in pairs(u) do
            if u["highlight"] and u["highlight"]["Enabled"] then
              u["highlight"]["Enabled"] = false
            end
            if u["boxAdornment"] and u["boxAdornment"]["Visible"] then
              u["boxAdornment"]["Visible"] = false
            end
            if u["selectionBox"] and u["selectionBox"]["Visible"] then
              u["selectionBox"]["Visible"] = false
            end
            if u["label"] and u["label"]["Visible"] then
              u["label"]["Visible"] = false
            end
          end
        end
        return
      end
      do
        local j = workspace["CurrentCamera"]
        if
          j
          and (
            j["CameraType"] == Enum["CameraType"]["Scriptable"]
            and (
              not Fc()
              and (
                dc()
                and (
                  V
                  and (
                    V["Parent"]
                    and (
                      N:GetAttribute("spectate") ~= true
                      and (N:GetAttribute("spectatingplayer") == nil and N:GetAttribute("IsDead") ~= true)
                    )
                  )
                )
              )
            )
          )
        then
          local u = V:FindFirstChild("CheckInterractable")
          local Y = (V:GetAttribute("CamAnimLock") == true)
            or (V:GetAttribute("overridelookscript") == true)
            or (V:GetAttribute("Immobile") == true)
            or (u ~= nil and (u:GetAttribute("action") ~= nil and u:GetAttribute("action") ~= false))
          if not Y then
            local u = V:FindFirstChild("Head") or vg
            local Y = j["CFrame"]["Position"]
            local F = u and ((Y - u["Position"]))["Magnitude"] > 20
            local d = _G["_fAstStuckCamPos"]
            local e = d and ((Y - d))["Magnitude"] > 0.35
            _G["_fAstStuckCamPos"] = Y
            if e then
              _G["_fAstStuckCamAt"] = A
            elseif not _G["_fAstStuckCamAt"] then
              _G["_fAstStuckCamAt"] = A
            elseif F and (A - _G["_fAstStuckCamAt"]) >= 0.55 then
              local u = V:FindFirstChildOfClass("Humanoid")
              if u and u["Health"] > 0 then
                j["CameraSubject"] = u
                j["CameraType"] = Enum["CameraType"]["Custom"]
                _G["_fAstStuckCamAt"] = nil
                _G["_fAstStuckCamPos"] = nil
              end
            end
          else
            _G["_fAstStuckCamAt"] = nil
            _G["_fAstStuckCamPos"] = nil
          end
        else
          _G["_fAstStuckCamAt"] = nil
          _G["_fAstStuckCamPos"] = nil
        end
      end
      local R = not S
      S = true
      local s = t(N)
      local L = f and 0.6 or 0.45
      if s and (V and (V["Parent"] and (A - (_G["_fAstKillerFpHideAt"] or 0)) >= L)) then
        _G["_fAstKillerFpHideAt"] = A
        local j = workspace["CurrentCamera"]
        local u = j and j:FindFirstChild("VM")
        if u then
          local j = u:FindFirstChild("Camera")
          if j and (j:IsA("BasePart") and j["Transparency"] < 1) then
            j["Transparency"] = 1
          end
          local Y = u:FindFirstChild("HumanoidRootPart")
          if Y and (Y:IsA("BasePart") and Y["Transparency"] < 1) then
            Y["Transparency"] = 1
          end
        end
        local Y = V:FindFirstChild("Head")
        local F = (u ~= nil)
          or (Y and Y["LocalTransparencyModifier"] >= 0.8)
          or (j and (Y and ((j["CFrame"]["Position"] - Y["Position"]))["Magnitude"] < 1.8))
        if F then
          local j = _G["_fAstKillerFpParts"]
          if not j or j["char"] ~= V then
            local u = {}
            for j, Y in ipairs(V:QueryDescendants("BasePart")) do
              if Y:IsA("BasePart") and (Y["Name"] ~= "Left Leg" and Y["Name"] ~= "Right Leg") then
                table["insert"](u, Y)
              end
            end
            j = { ["char"] = V, ["parts"] = u }
            _G["_fAstKillerFpParts"] = j
            local Y = V["DescendantAdded"]:Connect(function(u)
              if j["char"] == V and (u:IsA("BasePart") and (u["Name"] ~= "Left Leg" and u["Name"] ~= "Right Leg")) then
                table["insert"](j["parts"], u)
              end
            end)
            table["insert"](c, Y)
          end
          local u = j["parts"]
          for j = #u, 1, -1 do
            local Y = u[j]
            if not Y or not Y["Parent"] then
              table["remove"](u, j)
            elseif Y["LocalTransparencyModifier"] ~= 1 then
              Y["LocalTransparencyModifier"] = 1
            end
          end
        end
      end
      if I["StalkerAutoStalk"] or (_G["_fAstAutoStalkState"] and _G["_fAstAutoStalkState"]["active"]) then
        local j = _G["_fAstAutoStalkState"]
        if not j then
          j = {
            ["active"] = false,
            ["target"] = nil,
            ["lastHoldAt"] = 0,
            ["lastScanAt"] = 0,
            ["rayParams"] = nil,
            ["progress"] = 0,
            ["ready"] = false,
            ["hookRem"] = nil,
            ["hookChar"] = nil,
          }
          _G["_fAstAutoStalkState"] = j
        end
        if j["hookChar"] ~= V then
          j["hookChar"] = V
          j["progress"] = 0
          j["ready"] = false
        end
        local function u(u, Y)
          if j["active"] then
            j["active"] = false
            j["target"] = nil
            j["lastHoldAt"] = 0
            j["lostAt"] = 0
            if u then
              local j = u:FindFirstChild("StopStalking")
              local Y = u:FindFirstChild("StalkHold")
              if j then
                pcall(function()
                  j:FireServer()
                end)
              end
              if Y then
                pcall(function()
                  Y:FireServer(false)
                end)
              end
            end
            if Y and Y["Parent"] then
              pcall(function()
                local j = Y:GetAttribute("Stage")
                local u = (j == 1) and 18.7 or 20.4
                Y:SetAttribute("Speed", u)
                local F = Y:FindFirstChildOfClass("Humanoid")
                local d = Y:FindFirstChild("CheckInterractable")
                local e = (Y:GetAttribute("Immobile") == true)
                  or (Y:GetAttribute("IsStunned") == true)
                  or (d ~= nil and (d:GetAttribute("action") ~= nil and d:GetAttribute("action") ~= false))
                if F and not e then
                  local j = tonumber(Y:GetAttribute("speedboost")) or 1
                  F["WalkSpeed"] = u * j
                end
              end)
            end
          end
        end
        local Y = s
          and (
            V and (V["Parent"] and (V:GetAttribute("MorphedKiller") == "Stalker" or V:GetAttribute("Stalker") == true))
          )
        local F = nil
        if Y or j["active"] then
          local u = J:FindFirstChild("Remotes")
          local Y = u and u:FindFirstChild("Killers")
          F = Y and Y:FindFirstChild("Stalker")
          if F and j["hookRem"] ~= F then
            local u = F:FindFirstChild("UpdateStalking")
            if u and u:IsA("RemoteEvent") then
              j["hookRem"] = F
              table["insert"](
                c,
                u["OnClientEvent"]:Connect(function(u, Y, F)
                  j["progress"] = tonumber(u) or 0
                  j["ready"] = (F == true) or (j["progress"] >= 99.5)
                end)
              )
            end
          end
        end
        local function d()
          if j["ready"] == true or (tonumber(j["progress"]) or 0) >= 99.5 then
            return true
          end
          local u = N and N:FindFirstChild("PlayerGui")
          if u then
            local j = u:FindFirstChild("Slasher") or u:FindFirstChild("Slasher-mob") or u:FindFirstChild("Slasher-con")
            local Y = j and j:FindFirstChild("bottom left")
            local F = Y and Y:FindFirstChild("Move")
            if F then
              local j = F:FindFirstChild("Icon")
              if
                j
                and (
                  j:IsA("ImageLabel")
                  and (j["ImageColor3"]["R"] > 0.85 and (j["ImageColor3"]["G"] > 0.85 and j["ImageColor3"]["B"] > 0.85))
                )
              then
                return true
              end
              local u = F:FindFirstChild("Bar")
              local Y = u and u:FindFirstChildOfClass("UIGradient")
              if Y and Y["Offset"]["Y"] <= 0.02 then
                return true
              end
            end
          end
          return false
        end
        local e = K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton2"])
        local S = K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton1"])
        if not I["StalkerAutoStalk"] or not Y or not F then
          u(F, V)
        elseif e then
          j["active"] = false
          j["target"] = nil
          j["lostAt"] = 0
        elseif S then
          u(F, V)
        elseif (A - j["lastScanAt"]) >= 0.1 then
          j["lastScanAt"] = A
          local Y = V:FindFirstChild("CheckInterractable")
          local e = tonumber(V:GetAttribute("Stage")) or 1
          local S = (e >= 2)
            or d()
            or (V:GetAttribute("IsCarrying") == true)
            or (V:GetAttribute("IsStunned") == true)
            or (V:GetAttribute("Immobile") == true)
            or (Y ~= nil and (Y:GetAttribute("action") ~= nil and Y:GetAttribute("action") ~= false))
          if S or not vg or not vg["Parent"] then
            u(F, V)
          else
            if not j["rayParams"] then
              local u = RaycastParams["new"]()
              u["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
              j["rayParams"] = u
            end
            local Y = j["rayParams"]
            local d = vg["Position"]
            local e = workspace["CurrentCamera"]
            local S = e and e["CFrame"]["LookVector"]["Unit"] or nil
            local f = nil
            local y = 100
            local K = false
            local function g(j, u)
              Y["FilterDescendantsInstances"] = { V, j }
              local F = d
              local e = u["Position"]
              local S = e - F
              local f = 0
              while f < 10 do
                local u = workspace:Raycast(F, S, Y)
                if not u then
                  return true
                end
                local d = u["Instance"]
                if d:IsDescendantOf(j) then
                  return true
                end
                if d["Transparency"] >= 0.99 and not d:HasTag("TrueInvis") then
                  f = f + 1
                  F = u["Position"] + S["Unit"] * 0.01
                  S = e - F
                else
                  return false
                end
              end
              return false
            end
            for j, u in ipairs(o:GetPlayers()) do
              if u ~= N and not t(u) then
                local j = u["Character"]
                local Y = j and j:FindFirstChild("HumanoidRootPart")
                local F = j and j:FindFirstChildOfClass("Humanoid")
                if
                  Y
                  and (
                    F
                    and (
                      F["Health"] > 0
                      and (
                        (F["MaxHealth"] <= 0 or (F["Health"] / F["MaxHealth"]) > 0.5)
                        and (
                          j:GetAttribute("IsHooked") ~= true
                          and (j:GetAttribute("IsDead") ~= true and j:GetAttribute("Knocked") ~= true)
                        )
                      )
                    )
                  )
                then
                  local F = Y["Position"] - d
                  local e = F["Magnitude"]
                  if e <= 10 then
                    K = true
                  elseif e <= 100 and (e > 0.1 and (S and (S:Dot(F["Unit"]) > 0.8 and g(j, Y)))) then
                    if e < y then
                      y = e
                      f = u
                    end
                  end
                end
              end
            end
            if f and not K then
              j["lostAt"] = 0
              pcall(function()
                if V:GetAttribute("Speed") ~= 12 then
                  V:SetAttribute("Speed", 12)
                end
                local j = V:FindFirstChildOfClass("Humanoid")
                if j then
                  local u = tonumber(V:GetAttribute("speedboost")) or 1
                  local Y = 12 * u
                  if j["WalkSpeed"] > Y + 0.1 then
                    j["WalkSpeed"] = Y
                  end
                end
              end)
              local u = F:FindFirstChild("StalkHold")
              local Y = F:FindFirstChild("StartStalking")
              if (not j["active"]) or (A - j["lastHoldAt"]) >= 0.45 then
                j["lastHoldAt"] = A
                if u then
                  pcall(function()
                    u:FireServer(true)
                  end)
                end
              end
              if (not j["active"]) or j["target"] ~= f then
                j["active"] = true
                j["target"] = f
                if Y then
                  pcall(function()
                    Y:FireServer(f)
                  end)
                end
              end
            else
              u(F, V)
            end
          end
        end
      end
      if not s then
        pcall(Yg)
      end
      local h = f and 0.12 or 0.05
      if not _G["_fAstActionTick"] or (A - _G["_fAstActionTick"]) >= h then
        _G["_fAstActionTick"] = A
        pcall(eg)
        pcall(Sg)
        pcall(fg)
        pcall(Vg)
        pcall(og)
        pcall(Ug)
        pcall(Cc)
        pcall(ng)
      end
      if not s then
        pcall(Tc)
      end
      local W = f and 0.05 or 0.025
      if (not _G["_fAstDefVisTick"]) or (A - _G["_fAstDefVisTick"]) >= W then
        _G["_fAstDefVisTick"] = A
        pcall(Hc)
      end
      local v = f and 0.65 or 0.33
      local E = (A - d > v)
      if E then
        d = A
      end
      if R or not _G["_fAstLastPlayerScan"] or (A - _G["_fAstLastPlayerScan"]) >= 2.5 then
        _G["_fAstLastPlayerScan"] = A
        task["spawn"](pcall, Bg)
      end
      if R or (A - j > 12) then
        local u = false
        if not R and (vg and type(_G["_fAstFindActiveKillerChar"]) == "function") then
          local j, Y, F = pcall(_G["_fAstFindActiveKillerChar"])
          if j and (F and (F["Parent"] and ((vg["Position"] - F["Position"]))["Magnitude"] <= 35)) then
            u = true
          end
        end
        if not u then
          j = A
          if R then
            ug()
          else
            Pg(0)
          end
        end
      end
      local X = workspace["CurrentCamera"]
      local O = X and X["CFrame"]["Position"]
      local q = (vg and vg["Position"]) or O
      if E and (q and X) then
        local j = I["ShowName"]
        local F = I["ShowDistance"]
        local d = j or F
        for u, e in pairs(u) do
          local S = false
          local y = e["espType"]
          if y == "Killer" then
            S = I["KillerESP"]
          elseif y == "Surv" then
            S = I["SurvivorESP"]
          elseif y == "Gen" then
            S = I["GenESP"]
          elseif y == "Pallet" then
            S = I["PalletESP"]
          elseif y == "Window" then
            S = I["WindowESP"]
          elseif y == "Halloween" then
            S = I["HalloweenESP"]
          elseif y == "Trap" then
            S = I["TrapESP"]
          elseif y == "Hook" or y == "Hatch" or y == "Gate" then
            S = I["HookHatchESP"]
          else
            local j = e["id"]
            if j:find("^Killer_") then
              S = I["KillerESP"]
              e["espType"] = "Killer"
            elseif j:find("^Surv_") then
              S = I["SurvivorESP"]
              e["espType"] = "Surv"
            elseif j:find("^Gen_") then
              S = I["GenESP"]
              e["espType"] = "Gen"
            elseif j:find("^Pallet_") then
              S = I["PalletESP"]
              e["espType"] = "Pallet"
            elseif j:find("^Window_") then
              S = I["WindowESP"]
              e["espType"] = "Window"
            elseif j:find("^Halloween_") then
              S = I["HalloweenESP"]
              e["espType"] = "Halloween"
            elseif j:find("^Trap_") then
              S = I["TrapESP"]
              e["espType"] = "Trap"
            elseif j:find("^Hook_") then
              S = I["HookHatchESP"]
              e["espType"] = "Hook"
            elseif j:find("^Hatch_") then
              S = I["HookHatchESP"]
              e["espType"] = "Hatch"
            elseif j:find("^Gate_") then
              S = I["HookHatchESP"]
              e["espType"] = "Gate"
            end
          end
          if e["espType"] == "Pallet" and e["target"] then
            if e["_palletPartsCached"] ~= e["target"] then
              e["_palletPartsCached"] = e["target"]
              local j = e["target"]:FindFirstChild("Broken")
              local u = e["target"]:FindFirstChild("Intact")
              e["_brokenModel"] = j
              e["_brokenPart"] = j and (j:FindFirstChild("Pallet_Broken") or j:FindFirstChildWhichIsA("BasePart", true))
              e["_intactPart"] = u and (u:FindFirstChild("Pallet") or u:FindFirstChildWhichIsA("BasePart", true))
            end
            local j = e["_brokenModel"]
            local Y = e["_brokenPart"]
            local F = e["_intactPart"]
            local d = (tostring(e["target"]:GetAttribute("PalletState") or e["target"]:GetAttribute("State") or "")):lower()
            local S = (e["target"]:GetAttribute("Broken") == true)
              or (d == "broken")
              or (e["target"]:GetAttribute("Destroyed") == true)
              or (Y and (Y["Parent"] and Y["Transparency"] < 0.5))
              or (F and (F["Parent"] and (F["Transparency"] >= 0.95 and j ~= nil)))
            if S then
              Pc(u)
              continue
            end
            local f = (d == "dropped")
              or (d == "falling")
              or (e["target"]:GetAttribute("Dropped") == true)
              or (e["target"]:GetAttribute("IsDropped") == true)
            e["_palletDropped"] = f
            e["alwaysShowLabel"] = f
            if e["_lastPalletDropped"] ~= f then
              e["_lastPalletDropped"] = f
              local j = f and Color3["fromRGB"](255, 95, 50) or I["PalletColor"]
              pcall(function()
                if e["boxAdornment"] then
                  e["boxAdornment"]["Color3"] = j
                  e["boxAdornment"]["Transparency"] = f and 0.42 or 0.58
                end
                if e["selectionBox"] then
                  e["selectionBox"]["Color3"] = j
                  e["selectionBox"]["SurfaceColor3"] = j
                end
                if e["highlight"] then
                  e["highlight"]["FillColor"] = j
                  e["highlight"]["OutlineColor"] = j
                end
                if e["label"] then
                  e["label"]["TextColor3"] = j
                end
              end)
            end
          elseif e["isPlayer"] then
            if not e["player"] or not e["player"]["Parent"] then
              Pc(u)
              continue
            end
            local j = t(e["player"])
            if e["isKiller"] ~= j then
              Pc(u)
              continue
            end
            local Y = e["player"]["Team"] and e["player"]["Team"]["Name"]:lower() or ""
            if Y:find("spectator") or Y:find("lobby") then
              Pc(u)
              continue
            end
            local F = e["player"]["Character"]
            if not F or not F["Parent"] or not F:IsDescendantOf(workspace) or F ~= e["target"] then
              Pc(u)
              continue
            end
            local d = F:FindFirstChild("HumanoidRootPart")
            if d and d["Position"]["Y"] > 500 then
              Pc(u)
              continue
            end
          elseif not e["target"] or not e["target"]["Parent"] or not e["target"]:IsDescendantOf(workspace) then
            Pc(u)
            continue
          end
          if not S then
            e["_wantLabel"] = false
            if e["highlight"] and e["highlight"]["Enabled"] then
              e["highlight"]["Enabled"] = false
            end
            if e["boxAdornment"] and e["boxAdornment"]["Visible"] then
              e["boxAdornment"]["Visible"] = false
            end
            if e["selectionBox"] and e["selectionBox"]["Visible"] then
              e["selectionBox"]["Visible"] = false
            end
            if e["label"] and e["label"]["Visible"] then
              e["label"]["Visible"] = false
            end
            if e["bottomLabel"] and e["bottomLabel"]["Visible"] then
              e["bottomLabel"]["Visible"] = false
            end
            continue
          end
          local V, o = Y(e)
          if not V then
            e["_wantLabel"] = false
            if e["highlight"] and e["highlight"]["Enabled"] then
              e["highlight"]["Enabled"] = false
            end
            if e["label"] and e["label"]["Visible"] then
              e["label"]["Visible"] = false
            end
            if e["bottomLabel"] and e["bottomLabel"]["Visible"] then
              e["bottomLabel"]["Visible"] = false
            end
            continue
          end
          local K = ((q - V))["Magnitude"]
          if e["highlight"] then
            if e["espType"] == "Hook" then
              local j = N["Character"] and N["Character"]:GetAttribute("IsCarrying") == true
              local u = f and 220 or 320
              local Y = j or (K <= u)
              if e["highlight"]["Enabled"] ~= Y then
                e["highlight"]["Enabled"] = Y
              end
            elseif e["espType"] == "Gen" and f then
              local j = (K <= 260)
              if e["highlight"]["Enabled"] ~= j then
                e["highlight"]["Enabled"] = j
              end
              if j and e["target"] then
                local j = e["_cachedGenBody"]
                if j == nil then
                  j = e["target"]:FindFirstChild("GeneratorBody") or false
                  e["_cachedGenBody"] = j
                end
                if j and j["Parent"] then
                  local u = j:FindFirstChildOfClass("Highlight")
                  if u and (u ~= e["highlight"] and (u["Name"]:sub(1, 5) ~= "fAst_" and u["Enabled"])) then
                    u["Enabled"] = false
                  end
                end
              end
            else
              if not e["highlight"]["Enabled"] then
                e["highlight"]["Enabled"] = true
              end
              if e["espType"] == "Gen" and e["target"] then
                D(e)
              elseif e["espType"] == "Surv" then
                G(e, A)
              end
            end
          end
          local g = (e["espType"] == "Pallet" or e["espType"] == "Window")
          local J = f and 200 or 280
          local U = (not g) or (K <= J)
          if e["boxAdornment"] and e["boxAdornment"]["Visible"] ~= U then
            e["boxAdornment"]["Visible"] = U
          end
          if e["selectionBox"] and e["selectionBox"]["Visible"] ~= U then
            e["selectionBox"]["Visible"] = U
          end
          if (not d and not e["alwaysShowLabel"]) or not e["label"] then
            e["_wantLabel"] = false
            if e["label"] and (e["label"]["Parent"] and e["label"]["Visible"]) then
              e["label"]["Visible"] = false
            end
            continue
          end
          local n = e["maxDist"] or (f and (g and 140 or 260) or 450)
          if K > n then
            e["_wantLabel"] = false
            if e["label"] and (e["label"]["Parent"] and e["label"]["Visible"]) then
              e["label"]["Visible"] = false
            end
            continue
          end
          local Z = e["baseOffset"] or Vector3["new"](0, 1.8, 0)
          e["_lastWorldPos"] = V + Z
          e["_wantLabel"] = true
          local R = math["floor"](K * 0.28)
          local c = e["baseText"] or ""
          local x = (e["espType"] == "Killer") or e["isKiller"]
          local s = (not x) and (e["espType"] == "Surv")
          if x then
            if e["player"] and e["player"]["Parent"] then
              local j = e["player"]["Character"]
              local u = jg(e["player"], j)
              local Y = e["player"]["DisplayName"] or e["player"]["Name"] or "Killer"
              c = (u ~= "" and u) or Y
            else
              c = "Killer"
            end
            local j = Color3["fromRGB"](255, 68, 60)
            if e["label"]["Parent"] and e["label"]["TextColor3"] ~= j then
              e["label"]["TextColor3"] = j
            end
            if e["bottomLabel"] and (e["bottomLabel"]["Parent"] and e["bottomLabel"]["TextColor3"] ~= j) then
              e["bottomLabel"]["TextColor3"] = j
            end
          elseif s then
            if e["player"] and e["player"]["Parent"] then
              c = e["player"]["DisplayName"] or e["player"]["Name"] or c
            end
            if e["label"]["Parent"] and e["label"]["TextColor3"] ~= I["SurvivorColor"] then
              e["label"]["TextColor3"] = I["SurvivorColor"]
            end
            if
              e["bottomLabel"] and (e["bottomLabel"]["Parent"] and e["bottomLabel"]["TextColor3"] ~= I["SurvivorColor"])
            then
              e["bottomLabel"]["TextColor3"] = I["SurvivorColor"]
            end
          elseif e["espType"] == "Pallet" and e["_palletDropped"] then
            c = "Pallet [DROPPED]"
          elseif e["customUpdate"] then
            local j, u = pcall(e["customUpdate"])
            if j and u then
              c = u
            end
          end
          if e["bottomLabel"] and (x or s) then
            e["_wantTopLabel"] = (F == true)
            e["_wantBottomLabel"] = (j == true) or (e["alwaysShowLabel"] == true)
            local u = e["_wantTopLabel"] and string["format"]("%dm", R) or ""
            if e["_lastTopTxt"] ~= u then
              e["_lastTopTxt"] = u
              if e["label"]["Parent"] then
                e["label"]["Text"] = u
              end
            end
            local Y = e["_wantBottomLabel"] and c or ""
            if e["_lastBotTxt"] ~= Y then
              e["_lastBotTxt"] = Y
              if e["bottomLabel"]["Parent"] then
                e["bottomLabel"]["Text"] = Y
              end
            end
          else
            e["_wantTopLabel"] = true
            e["_wantBottomLabel"] = false
            local u = nil
            if e["alwaysShowLabel"] or (j and F) then
              u = string["format"]("%s [%dm]", c, R)
            elseif j then
              u = c
            elseif F then
              if e["genPctText"] then
                u = string["format"]("[%s | %dm]", e["genPctText"], R)
              else
                u = string["format"]("[%dm]", R)
              end
            end
            if u ~= nil and e["_lastTopTxt"] ~= u then
              e["_lastTopTxt"] = u
              if e["label"]["Parent"] then
                e["label"]["Text"] = u
              end
            end
          end
        end
      end
    end)
    _G["_fAstMainLoopConn"] = x
    table["insert"](c, x)
  end
  local function tg(j, u)
    local Y = workspace["CurrentCamera"]
    local d = math["clamp"](tonumber(I["CameraZoomOut"]) or 20, 8, 45)
    local e = (not j) and (I["WideCamera"] == true or d > 8)
    if I["WideCamera"] and not j then
      if Y and Y["CameraType"] == Enum["CameraType"]["Custom"] then
        local j = math["clamp"](tonumber(I["CameraFov"]) or 95, 70, 150)
        local u = math["min"](j, 120)
        if math["abs"](Y["FieldOfView"] - u) > 0.05 then
          Y["FieldOfView"] = u
        end
      end
    elseif j then
      if Y and Y["CameraType"] == Enum["CameraType"]["Custom"] then
        Y["FieldOfView"] = 70
      end
      if type(F) == "function" then
        pcall(F)
      end
    end
    if N then
      if e then
        local j = N["Character"]
        local Y = j ~= nil
          and (
            (
              j:GetAttribute("MorphedKiller") ~= nil
              and (j:GetAttribute("MorphedKiller") ~= "" and j:GetAttribute("MorphedKiller") ~= false)
            )
            or (
              j:GetAttribute("RankedMorphedKiller") ~= nil
              and (j:GetAttribute("RankedMorphedKiller") ~= "" and j:GetAttribute("RankedMorphedKiller") ~= false)
            )
          )
        local F = t(N) or Y
        if not F then
          if N["CameraMode"] == Enum["CameraMode"]["LockFirstPerson"] then
            N["CameraMode"] = Enum["CameraMode"]["Classic"]
          end
          if N["CameraMaxZoomDistance"] ~= d then
            N["CameraMaxZoomDistance"] = d
          end
          if u then
            pcall(function()
              N["CameraMinZoomDistance"] = d
            end)
            task["defer"](function()
              task["wait"]()
              pcall(function()
                if N and N["CameraMinZoomDistance"] >= d - 0.1 then
                  N["CameraMinZoomDistance"] = 0.5
                end
              end)
            end)
          end
        end
      elseif j then
        N["CameraMinZoomDistance"] = 0.5
        N["CameraMaxZoomDistance"] = t(N) and 0.5 or 8
      end
    end
  end
  _G["_fAstAdapterApplyWideCamera"] = tg
  local zg
  do
    (function()
      local j = 0
      local u = false
      local Y = 0
      local F = nil
      local e = 0
      local f = nil
      local y = 0
      local V = nil
      local A = 48
      local g = 130
      local U = { ["root"] = nil, ["vel"] = Vector3["zero"], ["lastPos"] = nil, ["lastT"] = 0 }
      local n = RaycastParams["new"]()
      n["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      n["IgnoreWater"] = true
      task["spawn"](function()
        pcall(function()
          local j = J:FindFirstChild("Remotes")
          local u = j and (j:FindFirstChild("Killers") and j["Killers"]:FindFirstChild("Abysswalker"))
          local Y = u and u:FindFirstChild("visualize")
          if Y and Y:IsA("RemoteEvent") then
            table["insert"](
              c,
              Y["OnClientEvent"]:Connect(function(j, u, Y, F)
                if type(Y) == "number" and (Y > 10 and Y < 250) then
                  A = Y
                end
                if type(F) == "number" and (F > 20 and F < 300) then
                  g = F
                end
              end)
            )
          end
        end)
      end)
      local Z = nil
      local R = nil
      local G = RaycastParams["new"]()
      G["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      G["IgnoreWater"] = true
      local D = { ["75613723058031"] = true, ["116001811092257"] = true }
      local x = { ["98163597193511"] = true, ["114699370608778"] = true }
      local s = {
        ["127417297154354"] = true,
        ["93902163029544"] = true,
        ["104540716539347"] = true,
        ["84926129581106"] = true,
        ["113255068724446"] = true,
        ["117042998468241"] = true,
        ["129918027564423"] = true,
        ["135002183282873"] = true,
        ["105374834496520"] = true,
        ["115244153053858"] = true,
        ["129626174716003"] = true,
      }
      local function L(j)
        if type(j) ~= "string" then
          return nil
        end
        return j:match("(%d+)")
      end
      local function h(u)
        if not I["AttackTargetLock"] or not t(N) then
          return
        end
        j = math["max"](j, tick() + (u or 0.65))
      end
      local function W(j)
        if not I["LungeTargetLock"] or not t(N) then
          return
        end
        local u = N["Character"]
        if u and (u:GetAttribute("IsCarrying") == true or u:GetAttribute("IsStunned") == true) then
          return
        end
        e = math["max"](e, tick() + (j or 0.85))
      end
      local function v(j)
        if not I["AbyssSlowLock"] or not t(N) then
          return
        end
        local u = N["Character"]
        if u and (u:GetAttribute("IsCarrying") == true or u:GetAttribute("IsStunned") == true) then
          return
        end
        y = math["max"](y, tick() + (j or 1.25))
      end
      local function E(j)
        if not j then
          return false
        end
        local u = (tostring(j:GetAttribute("MorphedKiller") or j:GetAttribute("RankedMorphedKiller") or "")):lower()
        return u == "hidden"
          or u == "stalker"
          or u == "masked"
          or u == "abysswalker"
          or j:GetAttribute("Hidden") == true
      end
      table["insert"](
        c,
        K["InputBegan"]:Connect(function(j, F)
          if F or not t(N) then
            return
          end
          if j["UserInputType"] == Enum["UserInputType"]["MouseButton1"] then
            local j = N["Character"]
            local F = j
              and (
                j:GetAttribute("spearmode") == true
                or j:GetAttribute("SpearAim") == true
                or j:GetAttribute("SpearAiming") == true
              )
            if F or fF == true then
              u = false
              return
            end
            u = true
            Y = tick()
            if I["AttackTargetLock"] then
              h(0.65)
            end
          elseif j["UserInputType"] == Enum["UserInputType"]["MouseButton2"] then
            if I["LungeTargetLock"] and E(N["Character"]) then
              W(1.25)
            end
          end
        end)
      )
      table["insert"](
        c,
        K["InputEnded"]:Connect(function(j)
          if j["UserInputType"] == Enum["UserInputType"]["MouseButton1"] then
            u = false
            Y = 0
          end
        end)
      )
      local function X(j)
        if not j then
          return
        end
        pcall(function()
          table["insert"](
            c,
            (j:GetAttributeChangedSignal("ActionState")):Connect(function()
              if not I["AttackTargetLock"] and not I["LungeTargetLock"] then
                return
              end
              local u = j:GetAttribute("ActionState")
              if type(u) == "string" and #u > 0 then
                local j = u:lower()
                if j:find("lunge") or j:find("dash") or j:find("stab") or j:find("frenzy") or j:find("rush") then
                  h(0.7)
                  W(0.9)
                elseif j:find("attack") or j:find("swing") or j:find("slash") then
                  h(0.7)
                end
              end
            end)
          )
          table["insert"](
            c,
            (j:GetAttributeChangedSignal("HiddenDashReplicationUntil")):Connect(function()
              if I["LungeTargetLock"] then
                W(0.85)
              end
            end)
          )
        end)
        task["spawn"](function()
          local u = j:WaitForChild("Humanoid", 5)
          local Y = u and u:WaitForChild("Animator", 5)
          if not Y then
            return
          end
          table["insert"](
            c,
            Y["AnimationPlayed"]:Connect(function(j)
              if (not I["AttackTargetLock"] and (not I["LungeTargetLock"] and not I["AbyssSlowLock"])) or not j then
                return
              end
              local u = j["Animation"]
              local Y = u and L(u["AnimationId"]) or nil
              local F = (((j["Name"] or "") .. (" " .. (u and u["Name"] or "")))):lower()
              if Y and D[Y] then
                v(1.25)
                return
              end
              if Y and x[Y] then
                W(1.35)
                h(1.1)
                return
              end
              if
                (Y and s[Y])
                or F:find("lunge")
                or F:find("stab")
                or F:find("dash")
                or F:find("frenzy")
                or F:find("rush")
              then
                W(0.85)
                h(0.65)
              elseif F:find("attack") or F:find("swing") or F:find("slash") or F:find("strike") or F:find("melee") then
                h(0.65)
              end
            end)
          )
        end)
      end
      if N["Character"] then
        X(N["Character"])
      end
      table["insert"](
        c,
        N["CharacterAdded"]:Connect(function(B)
          F = nil
          f = nil
          V = nil
          Z = nil
          R = nil
          j = 0
          e = 0
          y = 0
          u = false
          Y = 0
          X(B)
        end)
      )
      local function O(j, u)
        if not j or j == N then
          return false
        end
        local Y = j["Character"]
        if not Y then
          return false
        end
        local F = Y:FindFirstChildOfClass("Humanoid")
        if not F or F["Health"] <= 1 then
          return false
        end
        if u then
          if t(j) then
            return false
          end
          if
            Y:GetAttribute("Knocked") == true
            or Y:GetAttribute("IsCarried") == true
            or Y:GetAttribute("IsHooked") == true
            or Y:GetAttribute("Dying") == true
            or j:GetAttribute("IsDead") == true
          then
            return false
          end
        else
          if not t(j) then
            return false
          end
        end
        return (Y:FindFirstChild("HumanoidRootPart") or Y["PrimaryPart"]) ~= nil
      end
      local function q(j, u, Y, F)
        local d = Y + Vector3["new"](0, 1.5, 0)
        local e = (F + Vector3["new"](0, 1, 0)) - d
        if e["Magnitude"] <= 1.2 then
          return true
        end
        G["FilterDescendantsInstances"] = { j, u }
        local S = workspace:Raycast(d, e, G)
        if not S or not S["Instance"] then
          return true
        end
        local f = S["Instance"]
        if not f["CanCollide"] or f["Transparency"] >= 0.9 then
          return true
        end
        return false
      end
      local function b(j, u)
        local Y = Vector3["new"](j["X"], 0, j["Z"])
        if Y["Magnitude"] > 0.001 then
          return Y["Unit"]
        end
        if u then
          local j = Vector3["new"](u["X"], 0, u["Z"])
          if j["Magnitude"] > 0.001 then
            return j["Unit"]
          end
        end
        return Vector3["new"](0, 0, -1)
      end
      local function k(j, u, Y, F)
        local d = b(Y, u["CFrame"]["LookVector"])
        local e = nil
        if F then
          e = b(F, nil)
        else
          local Y = u["AssemblyLinearVelocity"]
          local F = Vector3["new"](Y["X"], 0, Y["Z"])
          if F["Magnitude"] > 10 then
            e = F["Unit"]
          else
            local u = j:FindFirstChildOfClass("Humanoid")
            if u and u["MoveDirection"]["Magnitude"] > 0.15 then
              e = b(u["MoveDirection"], nil)
            end
          end
        end
        if e and d:Dot(e) > 0.15 then
          return d, b(d * 0.55 + e * 0.45, d)
        end
        return d, d
      end
      local function m(j, u, Y, F, d, e, S, f)
        local y = u["Position"]
        local V, A = k(j, u, Y, e)
        local K = S or 0.55
        local g = f or 0.35
        local J = nil
        local U = math["huge"]
        for u, Y in ipairs(o:GetPlayers()) do
          if O(Y, d) then
            local u = Y["Character"]
            local d = u:FindFirstChild("HumanoidRootPart") or u["PrimaryPart"]
            local e = d["Position"]
            if math["abs"](e["Y"] - y["Y"]) <= 14 then
              local Y = Vector3["new"](e["X"] - y["X"], 0, e["Z"] - y["Z"])
              local S = Y["Magnitude"]
              if S <= F and S > 0.25 then
                local F = Y["Unit"]
                local f = A:Dot(F)
                local o = V:Dot(F)
                if f >= K and o >= g then
                  if q(j, u, y, e) then
                    local j = math["clamp"](f, -1, 1)
                    local u = math["acos"](j)
                    local Y = math["deg"](u)
                    local F = S * math["sin"](u)
                    local e = (F * 2.5 + Y * 0.45) + S * 0.25
                    if e < U then
                      U = e
                      J = d
                    end
                  end
                end
              end
            end
          end
        end
        return J
      end
      local function z()
        local j, u = pcall(function()
          local j = J:FindFirstChild("Modules") and J["Modules"]:FindFirstChild("Killers")
          local u = j and j:FindFirstChild("HiddenMarkDash")
          if u then
            return require(u)
          end
          return nil
        end)
        if not j or type(u) ~= "table" or type(u["start"]) ~= "function" then
          return
        end
        _G["_fAstHiddenDashOnStart"] = function(j, u, Y)
          if j == N["Character"] and (I["LungeTargetLock"] and t(N)) then
            local Y = j:FindFirstChild("HumanoidRootPart")
            local F = workspace["CurrentCamera"]
            if Y and F then
              local d = math["max"](math["clamp"](tonumber(I["AttackLockRange"]) or 22, 8, 40), 44)
              local e = m(j, Y, F["CFrame"]["LookVector"], d, true, u, 0.5, 0.3)
              if e then
                f = e
                W(0.65)
                local j = e["AssemblyLinearVelocity"] or Vector3["zero"]
                local F = e["Position"] + Vector3["new"](j["X"], 0, j["Z"]) * 0.1
                local d = b(F - Y["Position"], u)
                local S = b(u, Y["CFrame"]["LookVector"])
                if S:Dot(d) >= 0.55 then
                  u = d
                end
              end
            end
          end
          local F = Y(j, u)
          if F and j == N["Character"] then
            Z = F
            R = b(F["direction"] or u, nil)
            if I["LungeTargetLock"] then
              W(0.55)
            end
          end
          return F
        end
        if not _G["_fAstHiddenDashHooked"] then
          local j = u["start"]
          _G["_fAstHiddenDashHooked"] = true
          u["start"] = function(u, Y)
            local F = _G["_fAstHiddenDashOnStart"]
            if type(F) == "function" then
              return F(u, Y, j)
            end
            return j(u, Y)
          end
        end
      end
      task["spawn"](z)
      local function l()
        if not I["AbyssSlowLock"] or not t(N) then
          V = nil
          U["root"] = nil
          return
        end
        local j = tick()
        if j > y then
          V = nil
          U["root"] = nil
          return
        end
        local u = N["Character"]
        local Y = u and u:FindFirstChild("HumanoidRootPart")
        local F = workspace["CurrentCamera"]
        if not u or not Y or not F or F["CameraType"] ~= Enum["CameraType"]["Custom"] then
          V = nil
          return
        end
        if u:GetAttribute("IsCarrying") == true or u:GetAttribute("IsStunned") == true then
          V = nil
          y = 0
          return
        end
        local d = math["clamp"](g, 85, 135)
        local e = b(F["CFrame"]["LookVector"], Y["CFrame"]["LookVector"])
        local S = nil
        if V and V["Parent"] then
          local j = o:GetPlayerFromCharacter(V["Parent"])
          if j and O(j, true) then
            local j =
              Vector3["new"](V["Position"]["X"] - Y["Position"]["X"], 0, V["Position"]["Z"] - Y["Position"]["Z"])
            local u = j["Magnitude"]
            if u <= d + 8 and (u > 0.25 and e:Dot(j["Unit"]) >= 0.45) then
              S = V
            end
          end
        end
        if not S then
          local j = math["huge"]
          local u = Y["Position"]
          for Y, F in ipairs(o:GetPlayers()) do
            if O(F, true) then
              local Y = F["Character"]
              local f = Y and (Y:FindFirstChild("HumanoidRootPart") or Y["PrimaryPart"])
              if f and math["abs"](f["Position"]["Y"] - u["Y"]) <= 18 then
                local Y = Vector3["new"](f["Position"]["X"] - u["X"], 0, f["Position"]["Z"] - u["Z"])
                local F = Y["Magnitude"]
                if F <= d and F > 0.25 then
                  local u = e:Dot(Y["Unit"])
                  if u >= 0.72 then
                    local Y = math["deg"](math["acos"](math["clamp"](u, -1, 1)))
                    local d = Y * 3 + F * 0.08
                    if d < j then
                      j = d
                      S = f
                    end
                  end
                end
              end
            end
          end
          V = S
          U["root"] = nil
        end
        if not S then
          return
        end
        local f = Y["Position"]
        local A = S["Position"] + Vector3["new"](0, 0.5, 0)
        local K = F["CFrame"]["Position"]
        if ((A - K))["Magnitude"] > 0.5 then
          local j = CFrame["lookAt"](K, A)
          F["CFrame"] = F["CFrame"]:Lerp(j, 0.78)
        end
        local J = Vector3["new"](A["X"] - f["X"], 0, A["Z"] - f["Z"])
        if J["Magnitude"] > 0.25 then
          local j = CFrame["lookAt"](f, f + J["Unit"])
          Y["CFrame"] = Y["CFrame"]:Lerp(j, 0.9)
        end
      end
      local function r()
        if not I["LungeTargetLock"] or not t(N) then
          f = nil
          return
        end
        local j = N["Character"]
        local F = j and j:FindFirstChild("HumanoidRootPart")
        local d = workspace["CurrentCamera"]
        if not j or not F or not d or d["CameraType"] ~= Enum["CameraType"]["Custom"] then
          f = nil
          return
        end
        if j:GetAttribute("IsCarrying") == true or j:GetAttribute("IsStunned") == true then
          f = nil
          return
        end
        local S = tick()
        if u and not K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton1"]) then
          u = false
          Y = 0
        end
        local y = (Z ~= nil and not Z["stopped"]) or (F:FindFirstChild("HiddenMarkVelocity") ~= nil)
        if Z and Z["stopped"] then
          Z = nil
          R = nil
        end
        local V = u and (Y > 0 and (S - Y) >= 0.14)
        local A = (j:GetAttribute("LungeActive") == true) or (j:GetAttribute("Dashing") == true)
        if y or V or A then
          e = math["max"](e, S + 0.18)
        end
        if S > e then
          f = nil
          return
        end
        local g = math["clamp"](tonumber(I["AttackLockRange"]) or 22, 8, 40)
        local J = (y or E(j)) and math["max"](g, 42) or math["max"](g, 24)
        local U = b(d["CFrame"]["LookVector"], F["CFrame"]["LookVector"])
        local n = nil
        if f and f["Parent"] then
          local j = o:GetPlayerFromCharacter(f["Parent"])
          if j and O(j, true) then
            local j =
              Vector3["new"](f["Position"]["X"] - F["Position"]["X"], 0, f["Position"]["Z"] - F["Position"]["Z"])
            local u = j["Magnitude"]
            if u <= J + 6 and u > 0.2 then
              if U:Dot(j["Unit"]) >= -0.15 then
                n = f
              end
            end
          end
        end
        if not n then
          local u = (Z and not Z["stopped"]) and Z["direction"] or nil
          n = m(j, F, d["CFrame"]["LookVector"], J, true, u, 0.55, 0.35)
          f = n
        end
        if not n then
          return
        end
        local G = n["AssemblyLinearVelocity"] or Vector3["zero"]
        local c = y and 0.1 or 0.08
        local D = (n["Position"] + Vector3["new"](G["X"], 0, G["Z"]) * c) + Vector3["new"](0, 0.5, 0)
        local x = d["CFrame"]["Position"]
        if ((D - x))["Magnitude"] > 0.5 then
          local j = CFrame["lookAt"](x, D)
          d["CFrame"] = d["CFrame"]:Lerp(j, y and 0.5 or 0.42)
        end
        local s = Vector3["new"](D["X"] - F["Position"]["X"], 0, D["Z"] - F["Position"]["Z"])
        if s["Magnitude"] > 0.25 then
          local j = s["Unit"]
          local u = CFrame["lookAt"](F["Position"], F["Position"] + j)
          F["CFrame"] = F["CFrame"]:Lerp(u, y and 0.65 or 0.55)
          if Z and (not Z["stopped"] and R) then
            if R:Dot(j) >= 0.55 then
              local u = b(Z["direction"] or j, j)
              Z["direction"] = b(u:Lerp(j, 0.45), j)
            end
          end
        end
      end
      local function w()
        if not I["AttackTargetLock"] or not t(N) then
          F = nil
          return
        end
        if I["LungeTargetLock"] and (tick() <= e and f) then
          return
        end
        local d = tick()
        if u and not K:IsMouseButtonPressed(Enum["UserInputType"]["MouseButton1"]) then
          u = false
          Y = 0
        end
        if u then
          j = math["max"](j, d + 0.18)
        end
        if d > j then
          F = nil
          return
        end
        local S = N["Character"]
        local y = S and S:FindFirstChild("HumanoidRootPart")
        local V = workspace["CurrentCamera"]
        if not S or not y or not V or V["CameraType"] ~= Enum["CameraType"]["Custom"] then
          return
        end
        if
          S:GetAttribute("spearmode") == true
          or S:GetAttribute("SpearAim") == true
          or S:GetAttribute("SpearAiming") == true
          or fF == true
        then
          F = nil
          u = false
          return
        end
        local A = math["clamp"](tonumber(I["AttackLockRange"]) or 22, 8, 40)
        local g = t(N)
        local J = b(V["CFrame"]["LookVector"], y["CFrame"]["LookVector"])
        local U = nil
        if F and F["Parent"] then
          local j = o:GetPlayerFromCharacter(F["Parent"])
          if j and O(j, g) then
            local j =
              Vector3["new"](F["Position"]["X"] - y["Position"]["X"], 0, F["Position"]["Z"] - y["Position"]["Z"])
            local u = j["Magnitude"]
            if u <= A + 4 and (u > 0.2 and J:Dot(j["Unit"]) >= -0.1) then
              U = F
            end
          end
        end
        if not U then
          U = m(S, y, V["CFrame"]["LookVector"], A, g, nil, 0.5, 0.3)
          F = U
        end
        if not U then
          return
        end
        local n = U["Parent"]
        local Z = n and n:FindFirstChildOfClass("Humanoid")
        local R = (type(_G["_fAstSampleSurvVel"]) == "function" and n) and _G["_fAstSampleSurvVel"](n, U, Z)
          or (U["AssemblyLinearVelocity"] or Vector3["zero"])
        local G = (U["Position"] + Vector3["new"](R["X"], 0, R["Z"]) * 0.1) + Vector3["new"](0, 0.4, 0)
        local c = V["CFrame"]["Position"]
        if ((G - c))["Magnitude"] > 0.5 then
          local j = CFrame["lookAt"](c, G)
          V["CFrame"] = V["CFrame"]:Lerp(j, 0.65)
        end
        local D = Vector3["new"](G["X"] - y["Position"]["X"], 0, G["Z"] - y["Position"]["Z"])
        if D["Magnitude"] > 0.25 then
          local j = CFrame["lookAt"](y["Position"], y["Position"] + D["Unit"])
          y["CFrame"] = y["CFrame"]:Lerp(j, 0.8)
        end
      end
      zg = function()
        if t(N) then
          pcall(qc)
          if _G["_fAstRunKillerSkillAim"] then
            pcall(_G["_fAstRunKillerSkillAim"])
          end
        else
          pcall(Xc)
          pcall(zc)
          if I["EnemySpearTrajectory"] then
            pcall(qc)
          else
            pcall(Oc)
            pcall(S, nil, false)
          end
        end
        pcall(l)
        pcall(r)
        pcall(w)
        if type(_G["_fAstHandleKillerAutoAttack"]) == "function" then
          pcall(_G["_fAstHandleKillerAutoAttack"])
        end
        if I["WideCamera"] or ((tonumber(I["CameraZoomOut"]) or 8) > 8) then
          pcall(tg, false)
        end
        pcall(d)
        pcall(vc)
      end
    end)()
  end
  do
    (function()
      if type(_G["_fAstKAACleanup"]) == "function" then
        pcall(_G["_fAstKAACleanup"])
      end
      local j = 0
      local u = 0
      local Y = 0
      local F = nil
      local d = 0
      local e = false
      local S = nil
      local f = {}
      local y = nil
      local V = nil
      local U = 0
      local Z = nil
      local G = RaycastParams["new"]()
      G["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      G["IgnoreWater"] = true
      pcall(function()
        local j = J:FindFirstChild("Remotes")
        local Y = j and j:FindFirstChild("Attacks")
        if Y then
          local j = Y:FindFirstChild("AttackLock")
          if j and j:IsA("RemoteEvent") then
            table["insert"](
              f,
              j["OnClientEvent"]:Connect(function(j)
                local Y = tonumber(j)
                u = math["max"](u, os["clock"]() + (Y and (Y > 0 and Y) or 1.4))
              end)
            )
          end
          local F = Y:FindFirstChild("AfterAttack")
          if F and F:IsA("RemoteEvent") then
            table["insert"](
              f,
              F["OnClientEvent"]:Connect(function()
                u = math["max"](u, os["clock"]() + 1.5)
              end)
            )
          end
        end
      end)
      _G["_fAstKAACleanup"] = function()
        for j, u in ipairs(f) do
          if typeof(u) == "RBXScriptConnection" then
            u:Disconnect()
          end
        end
        table["clear"](f)
      end
      local function c()
        if S and S["Parent"] then
          return S
        end
        local j = J:FindFirstChild("Remotes")
        local u = j and j:FindFirstChild("Attacks")
        S = u and u:FindFirstChild("BasicAttack")
        return S
      end
      local function D(j, u, Y, F)
        local d = Y["Position"] + Vector3["new"](0, 1.2, 0)
        local e = F["Position"] + Vector3["new"](0, 1, 0)
        local S = e - d
        if S["Magnitude"] <= 3.5 then
          return true
        end
        G["FilterDescendantsInstances"] = { j, u }
        local f = workspace:Raycast(d, S, G)
        if not f then
          return true
        end
        local y = f["Instance"]
        if not y or not y["CanCollide"] or y["Transparency"] >= 0.85 then
          return true
        end
        return false
      end
      local function s(j)
        if not j or j == N or not j["Parent"] then
          return false
        end
        if t(j) then
          return false
        end
        local u = ((j["Team"] and j["Team"]["Name"] or "")):lower()
        if u == "spectator" or u == "lobby" then
          return false
        end
        if j:GetAttribute("IsDead") then
          return false
        end
        local Y = j["Character"]
        if not Y or not Y:IsDescendantOf(workspace) then
          return false
        end
        local F = Y:FindFirstChildOfClass("Humanoid")
        if not F or F["Health"] <= 0 then
          return false
        end
        if Y:GetAttribute("Knocked") or Y:GetAttribute("IsHooked") or Y:GetAttribute("IsCarried") then
          return false
        end
        return true
      end
      _G["_fAstHandleKillerAutoAttack"] = function()
        if (not I["KillerAutoAttack"] and (not I["KillerAutoFarm"] and not I["KillerAutoSkill"])) or not t(N) then
          return
        end
        local S = N["Character"]
        local f = S and S:FindFirstChild("HumanoidRootPart")
        local A = S and S:FindFirstChildOfClass("Humanoid")
        if not S or not f or not A or A["Health"] <= 0 then
          return
        end
        if I["KillerAutoFarm"] then
          local j = (S:GetAttribute("isvaulting") == true)
            or (S:GetAttribute("BreakingPallet") == true)
            or (S:GetAttribute("Immobile") == true)
            or R:HasTag(f, "doing action")
          local u = os["clock"]()
          local Y = nil
          if j then
          elseif u < U and Z then
            Y = Z
          elseif y then
            local j = Vector3["new"](y["X"] - f["Position"]["X"], 0, y["Z"] - f["Position"]["Z"])
            if j["Magnitude"] > 1 then
              local u = j["Unit"]
              if not V then
                G["FilterDescendantsInstances"] = { S }
                local j = workspace:Raycast(f["Position"] - Vector3["new"](0, 0.7, 0), u * 3.5, G)
                  or workspace:Raycast(f["Position"] + Vector3["new"](0, 0.6, 0), u * 3.5, G)
                if j and (j["Instance"] and (j["Instance"]["CanCollide"] and j["Instance"]["Transparency"] < 0.85)) then
                  local Y = Vector3["new"](j["Normal"]["X"], 0, j["Normal"]["Z"])
                  if Y["Magnitude"] > 0.1 then
                    Y = Y["Unit"]
                    local j = Vector3["new"](-Y["Z"], 0, Y["X"])
                    local F = Vector3["new"](Y["Z"], 0, -Y["X"])
                    u = (j:Dot(u) >= F:Dot(u)) and j or F
                  end
                end
              end
              Y = u
            end
          end
          if Y then
            A:Move(Y, false)
            pcall(function()
              N:Move(Y, false)
            end)
          end
        end
        local J = os["clock"]()
        local n = (J < Y and (F and F["Parent"]))
        if n then
          local j = F["Parent"]
          local u = j and j:FindFirstChildOfClass("Humanoid")
          local Y = (type(_G["_fAstSampleSurvVel"]) == "function" and j) and _G["_fAstSampleSurvVel"](j, F, u)
            or (F["AssemblyLinearVelocity"] or Vector3["zero"])
          local d = F["Position"] + Vector3["new"](Y["X"], 0, Y["Z"]) * 0.11
          local e = Vector3["new"](d["X"], f["Position"]["Y"], d["Z"])
          local S = e - f["Position"]
          if S["Magnitude"] > 0.15 then
            f["CFrame"] = CFrame["lookAt"](f["Position"], e)
            if I["KillerAutoFarm"] then
              A:Move(S["Unit"], false)
            end
          end
          local y = workspace["CurrentCamera"]
          if y and y["CameraType"] == Enum["CameraType"]["Custom"] then
            local j = y["CFrame"]["Position"]
            local u = d + Vector3["new"](0, 0.4, 0)
            if ((u - j))["Magnitude"] > 0.5 then
              y["CFrame"] = y["CFrame"]:Lerp(CFrame["lookAt"](j, u), 0.9)
            end
          end
        end
        if (J - j) < 1.2 or J < u then
          return
        end
        if
          S:GetAttribute("IsStunned")
          or S:GetAttribute("Stunned")
          or S:GetAttribute("IsCarrying")
          or S:GetAttribute("Carrying")
          or S:GetAttribute("isvaulting")
          or S:GetAttribute("BreakingPallet")
          or S:GetAttribute("ChainBusy")
          or R:HasTag(f, "doing action")
        then
          return
        end
        if
          I["KillerAutoSkill"] and ((J - d) >= 3.8 and (g and (not K["TouchEnabled"] and not K:GetFocusedTextBox())))
        then
          local j = (tostring(
            S:GetAttribute("MorphedKiller")
              or S:GetAttribute("RankedMorphedKiller")
              or N:GetAttribute("SelectedKiller")
              or ""
          )):lower()
          local y = j:find("veil") ~= nil
          local V = y and (tonumber(S:GetAttribute("Spears")) or 0) or 1
          local A = y and (S:GetAttribute("spearmode") == true)
          local K, U = 9, 28
          if y then
            K, U = A and 2 or 13, 110
          elseif j:find("stalker") or j:find("cure") then
            K, U = 10, 38
          elseif j:find("abyss") then
            K, U = 9, 30
          end
          local n = S:FindFirstChild("Animations")
          local Z = n and (n:GetAttribute("action") == true)
          local R, G = nil, math["huge"]
          if (not y) or (V > 0 and (not Z and S:GetAttribute("VeilSpearCharging") ~= true)) then
            for j, u in ipairs(o:GetPlayers()) do
              if s(u) then
                local j = u["Character"]
                local Y = j and j:FindFirstChild("HumanoidRootPart")
                if Y and math["abs"](Y["Position"]["Y"] - f["Position"]["Y"]) <= (y and 16 or 7) then
                  local u = (Vector3["new"](
                    Y["Position"]["X"] - f["Position"]["X"],
                    0,
                    Y["Position"]["Z"] - f["Position"]["Z"]
                  ))["Magnitude"]
                  if u >= K and (u <= U and u < G) then
                    if D(S, j, f, Y) then
                      R, G = Y, u
                    end
                  end
                end
              end
            end
          end
          if R then
            d = J
            e = not e
            local V = y and (S:GetAttribute("spearmode") == true)
            if y then
              _G["_fAstAutoSkillVeilTarget"] = R
              _G["_fAstAutoSkillVeilUntil"] = tick() + (V and 3.5 or 5.5)
              u = math["max"](u, J + (V and 2.55 or 4.5))
              if
                not _G["_fAstSpearNcHooked"]
                and (_G["_fAstSpearProxyHookedChar"] ~= S and type(_G["_fAstEnsureSpearNcHook"]) == "function")
              then
                task["defer"](pcall, _G["_fAstEnsureSpearNcHook"])
              end
            else
              F = R
              Y = J + 0.75
              local j = R["AssemblyLinearVelocity"] or Vector3["zero"]
              local u = R["Position"] + Vector3["new"](j["X"], 0, j["Z"]) * 0.14
              local d = Vector3["new"](u["X"], f["Position"]["Y"], u["Z"])
              if ((d - f["Position"]))["Magnitude"] > 0.15 then
                f["CFrame"] = CFrame["lookAt"](f["Position"], d)
              end
              local e = workspace["CurrentCamera"]
              if e and e["CameraType"] == Enum["CameraType"]["Custom"] then
                local j = u + Vector3["new"](0, 0.5, 0)
                if ((j - e["CFrame"]["Position"]))["Magnitude"] > 0.5 then
                  e["CFrame"] = CFrame["lookAt"](e["CFrame"]["Position"], j)
                end
              end
            end
            task["spawn"](function()
              if j:find("abyss") then
                if e or G <= 22 then
                  pcall(function()
                    g:SendMouseButtonEvent(0, 0, 1, true, game, 1)
                  end)
                  task["wait"](0.15)
                  pcall(function()
                    g:SendMouseButtonEvent(0, 0, 1, false, game, 1)
                  end)
                else
                  pcall(function()
                    g:SendKeyEvent(true, Enum["KeyCode"]["Q"], false, game)
                  end)
                  task["wait"](0.08)
                  pcall(function()
                    g:SendKeyEvent(false, Enum["KeyCode"]["Q"], false, game)
                  end)
                end
              elseif y then
                local function j()
                  local j, u = nil, math["huge"]
                  local Y = S and S:FindFirstChild("HumanoidRootPart")
                  if not Y then
                    return nil, math["huge"]
                  end
                  for F, d in ipairs(o:GetPlayers()) do
                    if s(d) then
                      local F = d["Character"]
                      local e = F and F:FindFirstChild("HumanoidRootPart")
                      if e and math["abs"](e["Position"]["Y"] - Y["Position"]["Y"]) <= 16 then
                        local d = (Vector3["new"](
                          e["Position"]["X"] - Y["Position"]["X"],
                          0,
                          e["Position"]["Z"] - Y["Position"]["Z"]
                        ))["Magnitude"]
                        if d >= 1.5 and (d <= 115 and d < u) then
                          if D(S, F, Y, e) then
                            j, u = e, d
                          end
                        end
                      end
                    end
                  end
                  return j, u
                end
                local function u(j, u)
                  if not j or not j["Parent"] or not S or not S["Parent"] then
                    return
                  end
                  local Y = S:FindFirstChild("HumanoidRootPart")
                  local F = workspace["CurrentCamera"]
                  if not Y then
                    return
                  end
                  _G["_fAstAutoSkillVeilTarget"] = j
                  _G["_fAstAutoSkillVeilUntil"] = tick() + 1.5
                  local d = F and F["CFrame"]["Position"] or (Y["Position"] + Vector3["new"](0, 1.5, 0))
                  local e = nil
                  if type(UF) == "function" then
                    local Y, F = pcall(
                      UF,
                      d,
                      ((j["Position"] - d))["Unit"],
                      u or 165,
                      { ["character"] = j["Parent"], ["root"] = j, ["aimPart"] = j }
                    )
                    if Y and (typeof(F) == "Vector3" and (F["Magnitude"] > 0.01 and F == F)) then
                      e = F["Unit"]
                    end
                  end
                  if not e then
                    local u = j["AssemblyLinearVelocity"] or Vector3["zero"]
                    local Y = ((j["Position"] - d))["Magnitude"]
                    local F = (j["Position"] + Vector3["new"](u["X"], 0, u["Z"]) * math["clamp"](Y / 150, 0.05, 0.55))
                      + Vector3["new"](0, 0.5, 0)
                    e = ((F - d))["Unit"]
                  end
                  local f = Vector3["new"](e["X"], 0, e["Z"])
                  if f["Magnitude"] > 0.05 then
                    pcall(function()
                      Y["CFrame"] = CFrame["lookAt"](Y["Position"], Y["Position"] + f["Unit"])
                    end)
                  end
                  if F and F["CameraType"] == Enum["CameraType"]["Custom"] then
                    pcall(function()
                      F["CFrame"] = CFrame["lookAt"](d, d + e * 50)
                    end)
                  end
                end
                if S and (S["Parent"] and S:GetAttribute("spearmode") ~= true) then
                  pcall(function()
                    g:SendMouseButtonEvent(0, 0, 1, true, game, 1)
                  end)
                  task["wait"](0.08)
                  pcall(function()
                    g:SendMouseButtonEvent(0, 0, 1, false, game, 1)
                  end)
                  local j = os["clock"]() + 2.2
                  task["wait"](0.15)
                  while os["clock"]() < j and (S and S["Parent"]) do
                    local j = S:FindFirstChild("Animations")
                    if S:GetAttribute("spearmode") == true and (not j or j:GetAttribute("action") ~= true) then
                      break
                    end
                    task["wait"](0.06)
                  end
                end
                if
                  S and (S["Parent"] and (S:GetAttribute("spearmode") == true and not S:GetAttribute("IsStunned")))
                then
                  local Y, F = j()
                  if not Y then
                    _G["_fAstAutoSkillVeilTarget"] = nil
                    _G["_fAstAutoSkillVeilUntil"] = 0
                    pcall(function()
                      g:SendMouseButtonEvent(0, 0, 1, true, game, 1)
                    end)
                    task["wait"](0.06)
                    pcall(function()
                      g:SendMouseButtonEvent(0, 0, 1, false, game, 1)
                    end)
                    return
                  end
                  local function d(j)
                    if j <= 22 then
                      return 0.35
                    elseif j <= 45 then
                      return 0.85
                    else
                      return 1.65
                    end
                  end
                  local function e(j)
                    return math["clamp"](66 + (j / 2) * 99, 66, 165)
                  end
                  local f = d(F)
                  u(Y, e(f))
                  pcall(function()
                    g:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                  end)
                  local y = os["clock"]()
                  while
                    S and (S["Parent"] and (S:GetAttribute("spearmode") == true and not S:GetAttribute("IsStunned")))
                  do
                    local S = os["clock"]() - y
                    local V, o = j()
                    if V then
                      Y, F = V, o
                      f = d(F)
                      u(Y, e(math["max"](S, f)))
                      if S >= f then
                        break
                      end
                    elseif Y and Y["Parent"] then
                      u(Y, e(S))
                    end
                    if S >= 1.85 then
                      break
                    end
                    task["wait"](0.03)
                  end
                  local V = os["clock"]() - y
                  local o = e(V)
                  local A = j()
                  if not A then
                    local u = os["clock"]() + 0.35
                    while
                      os["clock"]() < u
                      and (
                        S
                        and (S["Parent"] and (S:GetAttribute("spearmode") == true and not S:GetAttribute("IsStunned")))
                      )
                    do
                      A = j()
                      if A then
                        break
                      end
                      task["wait"](0.03)
                    end
                  end
                  if A and A["Parent"] then
                    u(A, o)
                    task["wait"](0.02)
                    pcall(function()
                      g:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                    end)
                  else
                    _G["_fAstAutoSkillVeilTarget"] = nil
                    _G["_fAstAutoSkillVeilUntil"] = 0
                    pcall(function()
                      g:SendMouseButtonEvent(0, 0, 1, true, game, 1)
                    end)
                    task["wait"](0.05)
                    pcall(function()
                      g:SendMouseButtonEvent(0, 0, 1, false, game, 1)
                    end)
                    pcall(function()
                      g:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                    end)
                  end
                end
              else
                pcall(function()
                  g:SendMouseButtonEvent(0, 0, 1, true, game, 1)
                end)
                task["wait"](0.18)
                pcall(function()
                  g:SendMouseButtonEvent(0, 0, 1, false, game, 1)
                end)
              end
            end)
            return
          end
        end
        if S:GetAttribute("spearmode") == true then
          return
        end
        if not I["KillerAutoAttack"] and not I["KillerAutoFarm"] then
          return
        end
        local x = math["clamp"](tonumber(I["KillerAutoAttackRange"]) or 10, 5, 16)
        local L = K["TouchEnabled"] == true
        local h = L and 6 or 9.6
        local W = I["KillerAutoFarm"] and math["min"](x, h) or x
        local v, E, X = nil, nil, math["huge"]
        for j, u in ipairs(o:GetPlayers()) do
          if s(u) then
            local j = u["Character"]
            local Y = j and j:FindFirstChild("HumanoidRootPart")
            local F = j and j:FindFirstChildOfClass("Humanoid")
            if Y and type(_G["_fAstSampleSurvVel"]) == "function" then
              _G["_fAstSampleSurvVel"](j, Y, F)
            end
            if Y and math["abs"](Y["Position"]["Y"] - f["Position"]["Y"]) <= 6 then
              local u = (Vector3["new"](
                Y["Position"]["X"] - f["Position"]["X"],
                0,
                Y["Position"]["Z"] - f["Position"]["Z"]
              ))["Magnitude"]
              if u <= W and u < X then
                if D(S, j, f, Y) then
                  v, E, X = Y, j, u
                end
              end
            end
          end
        end
        if not v then
          return
        end
        local O = E and E:FindFirstChildOfClass("Humanoid")
        local q = (type(_G["_fAstSampleSurvVel"]) == "function" and E) and _G["_fAstSampleSurvVel"](E, v, O)
          or (v["AssemblyLinearVelocity"] or Vector3["zero"])
        local b = v["Position"] + Vector3["new"](q["X"], 0, q["Z"]) * 0.11
        local k = Vector3["new"](b["X"], f["Position"]["Y"], b["Z"])
        if ((k - f["Position"]))["Magnitude"] > 0.15 then
          f["CFrame"] = CFrame["lookAt"](f["Position"], k)
        end
        local m = workspace["CurrentCamera"]
        if m and m["CameraType"] == Enum["CameraType"]["Custom"] then
          local j = m["CFrame"]["Position"]
          local u = b + Vector3["new"](0, 0.4, 0)
          if ((u - j))["Magnitude"] > 0.5 then
            m["CFrame"] = CFrame["lookAt"](j, u)
          end
        end
        j = J
        if g and (not K["TouchEnabled"] and not K:GetFocusedTextBox()) then
          local j = (X <= 5.5) and 0.04 or math["clamp"]((X - 4.2) / 16, 0.14, 0.48)
          F = v
          Y = (J + j) + 0.2
          task["spawn"](function()
            pcall(function()
              g:SendMouseButtonEvent(0, 0, 0, true, game, 1)
            end)
            local u = os["clock"]() + j
            while os["clock"]() < u do
              if v and (v["Parent"] and (f and f["Parent"])) then
                local j = ((Vector3["new"](
                  v["Position"]["X"] - f["Position"]["X"],
                  0,
                  v["Position"]["Z"] - f["Position"]["Z"]
                )))["Magnitude"]
                if j <= 4.2 then
                  break
                end
              end
              task["wait"](0.03)
            end
            pcall(function()
              g:SendMouseButtonEvent(0, 0, 0, false, game, 1)
            end)
          end)
        else
          F = v
          Y = J + 0.35
          local j = c()
          if j then
            pcall(function()
              j:FireServer()
            end)
          end
        end
      end
      do
        if type(_G["_fAstBlinkHitCleanup"]) == "function" then
          pcall(_G["_fAstBlinkHitCleanup"])
        end
        local Y = {}
        local F = false
        local d = 0
        local e = nil
        local function S()
          for j, u in ipairs(Y) do
            if typeof(u) == "RBXScriptConnection" then
              pcall(function()
                u:Disconnect()
              end)
            end
          end
          table["clear"](Y)
          if e and e["Parent"] then
            pcall(function()
              e:Destroy()
            end)
          end
          e = nil
        end
        _G["_fAstBlinkHitCleanup"] = S
        local function f(j, u, Y)
          local F = workspace["CurrentCamera"]
          local d = F and F["CFrame"]["LookVector"] or j["CFrame"]["LookVector"]
          local e, S, f, y, V = nil, nil, nil, nil, math["huge"]
          for F, o in ipairs(o:GetPlayers()) do
            if s(o) then
              local F = o["Character"]
              local A = F and F:FindFirstChild("HumanoidRootPart")
              local K = F and F:FindFirstChildOfClass("Humanoid")
              if A and (K and K["Health"] > 0) then
                local g = A["Position"] - j["Position"]
                local J = g["Magnitude"]
                if J <= u and J >= (Y or 0) then
                  local j = J > 0.05 and (g / J) or d
                  local u = math["max"](0, d:Dot(j))
                  local Y = J * (1 - 0.28 * u)
                  if Y < V then
                    e, S, f, y, V = o, F, A, K, Y
                  end
                end
              end
            end
          end
          return e, S, f, y
        end
        local function y(j, u, Y, F, d)
          local e = (type(_G["_fAstSampleSurvVel"]) == "function" and Y) and _G["_fAstSampleSurvVel"](Y, F, d)
            or (F["AssemblyLinearVelocity"] or Vector3["zero"])
          local S = F["Position"] + Vector3["new"](e["X"], 0, e["Z"]) * 0.08
          local f = Vector3["new"](F["CFrame"]["LookVector"]["X"], 0, F["CFrame"]["LookVector"]["Z"])
          if f["Magnitude"] < 0.05 then
            f = Vector3["new"](0, 0, -1)
          else
            f = f["Unit"]
          end
          local y = Vector3["new"](u["Position"]["X"] - S["X"], 0, u["Position"]["Z"] - S["Z"])
          y = y["Magnitude"] > 0.05 and y["Unit"] or -f
          local V = Vector3["new"](-f["Z"], 0, f["X"])
          local o = { -f * 2.6, y * 2.6, V * 2.6, -V * 2.6, f * 2.4 }
          G["FilterDescendantsInstances"] = { j, Y }
          local A = S - f * 2.4
          for j, u in ipairs(o) do
            local Y = workspace:Raycast(S + Vector3["new"](0, 0.8, 0), u, G)
            if
              not Y
              or not Y["Instance"]
              or not Y["Instance"]["CanCollide"]
              or Y["Instance"]["Transparency"] >= 0.85
            then
              A = S + u
              break
            end
          end
          local K = Vector3["new"](S["X"], A["Y"], S["Z"])
          if ((K - A))["Magnitude"] > 0.05 then
            return CFrame["lookAt"](A, K)
          end
          return CFrame["new"](A)
        end
        local function V(Y)
          if F or not I["KillerTeleportHit"] or not t(N) then
            return false
          end
          if _G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("KillerTeleportHit") then
            return false
          end
          local e = os["clock"]()
          if (e - d) < 1.35 or e < u then
            return false
          end
          local S = N["Character"]
          local V = S and S:FindFirstChild("HumanoidRootPart")
          local o = S and S:FindFirstChildOfClass("Humanoid")
          if not S or not V or not o or o["Health"] <= 0 then
            return false
          end
          if
            S:GetAttribute("IsStunned")
            or S:GetAttribute("Stunned")
            or S:GetAttribute("IsCarrying")
            or S:GetAttribute("Carrying")
            or S:GetAttribute("isvaulting")
            or S:GetAttribute("BreakingPallet")
            or S:GetAttribute("ChainBusy")
            or S:GetAttribute("spearmode") == true
            or R:HasTag(V, "doing action")
          then
            return false
          end
          local K = math["clamp"](tonumber(I["KillerTeleportHitRange"]) or 45, 15, 120)
          local g = Y and 5.5 or 0
          local J, U, n, Z = f(V, K, g)
          if not n or not U then
            return false
          end
          local G = c()
          if not G then
            return false
          end
          F = true
          d = e
          j = e
          local D = V["CFrame"]
          local x = pcall(function()
            local j = y(S, V, U, n, Z)
            V["AssemblyLinearVelocity"] = Vector3["zero"]
            V["AssemblyAngularVelocity"] = Vector3["zero"]
            V["CFrame"] = j
            for j = 1, 2, 1 do
              A["Heartbeat"]:Wait()
              if not V["Parent"] or not n["Parent"] or o["Health"] <= 0 then
                return
              end
              V["AssemblyLinearVelocity"] = Vector3["zero"]
              V["AssemblyAngularVelocity"] = Vector3["zero"]
              V["CFrame"] = y(S, V, U, n, Z)
            end
            pcall(function()
              G:FireServer()
            end)
            local u = math["clamp"](tonumber(I["KillerTeleportHitHoldMs"]) or 130, 50, 400) / 1000
            local Y = os["clock"]() + u
            while os["clock"]() < Y do
              A["Heartbeat"]:Wait()
              if not V["Parent"] or not n["Parent"] or o["Health"] <= 0 then
                break
              end
              V["AssemblyLinearVelocity"] = Vector3["zero"]
              V["AssemblyAngularVelocity"] = Vector3["zero"]
              V["CFrame"] = y(S, V, U, n, Z)
            end
            if I["KillerTeleportHitReturn"] and (V["Parent"] and o["Health"] > 0) then
              V["AssemblyLinearVelocity"] = Vector3["zero"]
              V["AssemblyAngularVelocity"] = Vector3["zero"]
              V["CFrame"] = D
              A["Heartbeat"]:Wait()
              if V["Parent"] then
                V["AssemblyLinearVelocity"] = Vector3["zero"]
                V["AssemblyAngularVelocity"] = Vector3["zero"]
              end
            end
          end)
          F = false
          return x
        end
        _G["_fAstPerformBlinkHit"] = V
        table["insert"](
          Y,
          K["InputBegan"]:Connect(function(j, u)
            if u or not I["KillerTeleportHit"] then
              return
            end
            if K:GetFocusedTextBox() then
              return
            end
            local Y = tostring(I["KillerTeleportHitKey"] or "T")
            if j["KeyCode"] ~= Enum["KeyCode"]["Unknown"] and j["KeyCode"]["Name"] == Y then
              task["spawn"](V, false)
              return
            end
            if
              tostring(I["KillerTeleportHitMode"] or "Key") == "M1"
              and j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
            then
              task["spawn"](V, true)
            end
          end)
        )
        local function g()
          if not K["TouchEnabled"] then
            return
          end
          local j = (_G["_fAstVip"] and _G["_fAstVip"]["isLocked"]("KillerTeleportHit")) == true
          local u = (I["KillerTeleportHit"] == true) and not j
          if not u then
            if e and e["Parent"] then
              e["Enabled"] = false
            end
            return
          end
          if e and e["Parent"] then
            e["Enabled"] = true
            return
          end
          local F = x()
          if not F then
            return
          end
          local d = F:FindFirstChild("fAst_BlinkHitMobGui")
          if d then
            d:Destroy()
          end
          local S = Instance["new"]("ScreenGui")
          S["Name"] = "fAst_BlinkHitMobGui"
          S["ResetOnSpawn"] = false
          S["ZIndexBehavior"] = Enum["ZIndexBehavior"]["Sibling"]
          S["Parent"] = F
          local f = Instance["new"]("TextButton")
          f["Name"] = "BlinkHitBtn"
          f["Size"] = UDim2["new"](0, 68, 0, 68)
          f["Position"] = UDim2["new"](1, -165, 0.43, 0)
          f["BackgroundColor3"] = Color3["fromRGB"](36, 14, 24)
          f["BackgroundTransparency"] = 0.15
          f["Text"] = "BLINK"
          f["Font"] = Enum["Font"]["GothamBold"]
          f["TextSize"] = 13
          f["TextColor3"] = Color3["fromRGB"](255, 115, 145)
          f["AutoButtonColor"] = true
          f["Parent"] = S
          local y = Instance["new"]("UICorner")
          y["CornerRadius"] = UDim["new"](1, 0)
          y["Parent"] = f
          local o = Instance["new"]("UIStroke")
          o["Color"] = Color3["fromRGB"](255, 72, 118)
          o["Thickness"] = 1.6
          o["Parent"] = f
          local A, g, J, U, n = false, nil, nil, nil, false
          f["InputBegan"]:Connect(function(j)
            if
              j["UserInputType"] == Enum["UserInputType"]["Touch"]
              or j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
            then
              A = true
              g = j
              n = false
              J = j["Position"]
              U = f["Position"]
            end
          end)
          table["insert"](
            Y,
            K["InputChanged"]:Connect(function(j)
              if A and (j == g or j["UserInputType"] == Enum["UserInputType"]["MouseMovement"]) then
                local u = j["Position"] - J
                if u["Magnitude"] > 8 then
                  n = true
                  f["Position"] =
                    UDim2["new"](U["X"]["Scale"], U["X"]["Offset"] + u["X"], U["Y"]["Scale"], U["Y"]["Offset"] + u["Y"])
                end
              end
            end)
          )
          table["insert"](
            Y,
            K["InputEnded"]:Connect(function(j)
              if
                A
                and (
                  j == g
                  or j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
                  or j["UserInputType"] == Enum["UserInputType"]["Touch"]
                )
              then
                if not n and I["KillerTeleportHit"] then
                  pcall(function()
                    o["Color"] = Color3["fromRGB"](115, 255, 210)
                    task["delay"](0.18, function()
                      if o and o["Parent"] then
                        o["Color"] = Color3["fromRGB"](255, 72, 118)
                      end
                    end)
                  end)
                  task["spawn"](V, false)
                end
                A = false
                g = nil
              end
            end)
          )
          e = S
        end
        _G["_fAstUpdateBlinkHitMobBtn"] = g
        if _G["_fAstVip"] and type(_G["_fAstVip"]["refreshHooks"]) == "table" then
          table["insert"](_G["_fAstVip"]["refreshHooks"], g)
        end
        pcall(g)
      end
      if type(_G["_fAstKillerFarmCleanup"]) == "function" then
        pcall(_G["_fAstKillerFarmCleanup"])
      end
      local L = true
      _G["_fAstKillerFarmCleanup"] = function()
        L = false
      end
      task["spawn"](function()
        local j = game:GetService("PathfindingService")
        local u = {}
        local Y = 1
        local F = 0
        local d = nil
        local e = nil
        local S = 0
        local f = false
        local A = 0
        local c = os["clock"]()
        local D = 0
        local x = 0
        local h = 1000
        local W = 0
        local v = 0
        local E = 0
        local X = 0
        local O = setmetatable({}, { ["__mode"] = "k" })
        local q = setmetatable({}, { ["__mode"] = "k" })
        local b = setmetatable({}, { ["__mode"] = "k" })
        local function k()
          local j = N and N:FindFirstChild("PlayerGui")
          local u = j and j:FindFirstChild("Results")
          if u and (u:IsA("ScreenGui") and u["Enabled"] == true) then
            local j = u:FindFirstChild("FrameRanked")
            local Y = u:FindFirstChild("Frame")
            if j and j["Visible"] == true then
              return true, u, j
            end
            if Y and Y["Visible"] == true then
              return true, u, Y
            end
          end
          local Y = (J:GetAttribute("RankedMode") == true)
            and (tostring(J:GetAttribute("RankedState") or "") == "Completed")
          if Y then
            return true, u, nil
          end
          return false, nil, nil
        end
        local function m()
          local j = os["clock"]()
          if (j - X) < 2.5 then
            return false
          end
          local u, Y, F = k()
          if not u then
            return false
          end
          X = j
          local d = F and F:FindFirstChild("Close") or nil
          if d and (d:IsA("TextButton") or d:IsA("ImageButton")) then
            if type(firesignal) == "function" then
              pcall(firesignal, d["MouseButton1Click"])
              pcall(firesignal, d["Activated"])
            end
            if g and (not K["TouchEnabled"] and d["Visible"]) then
              pcall(function()
                local j = d["AbsolutePosition"]
                local u = d["AbsoluteSize"]
                if u["X"] > 4 and u["Y"] > 4 then
                  local Y = j["X"] + u["X"] * 0.5
                  local F = (j["Y"] + u["Y"] * 0.5) + 36
                  g:SendMouseButtonEvent(Y, F, 0, true, game, 1)
                  task["delay"](0.06, function()
                    pcall(function()
                      g:SendMouseButtonEvent(Y, F, 0, false, game, 1)
                    end)
                  end)
                end
              end)
            end
          end
          task["delay"](0.35, function()
            if not I["KillerAutoFarm"] then
              return
            end
            local j = k()
            if j then
              pcall(function()
                N:SetAttribute("isspectating", false)
                N:SetAttribute("killerend", false)
              end)
              local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Game")
              local u = j and j:FindFirstChild("loadcharevent")
              if u and u:IsA("RemoteEvent") then
                pcall(function()
                  u:FireServer()
                end)
              end
            end
          end)
          return true
        end
        local function z()
          local j = J:FindFirstChild("Remotes")
          local u = j and j:FindFirstChild("Window")
          if not u then
            return nil, nil
          end
          return u:FindFirstChild("VaultEvent-jason"), u:FindFirstChild("VaultCommit")
        end
        local l = 0
        local r = math["huge"]
        local function w(j)
          if not j then
            return false
          end
          if j:GetAttribute("isvaulting") == true or j:GetAttribute("IsVaulting") == true then
            return true
          end
          local u = j:FindFirstChild("CheckInterractable")
          if u and (u:GetAttribute("isVaulting") == true or u:GetAttribute("isvaulting") == true) then
            return true
          end
          return false
        end
        local function Q(j, u, Y, F)
          if not j or not u or not Y then
            return nil, math["huge"]
          end
          if j:GetAttribute("IsCarrying") == true or j:GetAttribute("Carrying") == true then
            return nil, math["huge"]
          end
          local d = os["clock"]()
          if (d - v) < 1.6 then
            return nil, math["huge"]
          end
          local e = u["Position"]
          local S = Vector3["new"](Y["X"] - e["X"], 0, Y["Z"] - e["Z"])
          local f = S["Magnitude"]
          if f < 2 then
            return nil, math["huge"]
          end
          local y = S["Unit"]
          local V = Vector3["new"](u["CFrame"]["LookVector"]["X"], 0, u["CFrame"]["LookVector"]["Z"])
          V = (V["Magnitude"] > 0.01) and V["Unit"] or y
          local o = {}
          for j, u in ipairs(R:GetTagged("VaultPoint")) do
            if
              u:IsA("BasePart") and (u:IsDescendantOf(workspace) and math["abs"](u["Position"]["Y"] - e["Y"]) <= 6)
            then
              local j = u["Parent"] or u
              local Y = (u:GetAttribute("Blocked") == true) or (j ~= u and j:GetAttribute("Blocked") == true)
              if not Y then
                local Y = o[j]
                if not Y then
                  Y = {}
                  o[j] = Y
                end
                table["insert"](Y, u)
              end
            end
          end
          local A, K = nil, math["huge"]
          local g = F and 11.5 or 9.5
          for j, u in pairs(o) do
            if not b[j] or (d - b[j]) > 2.8 then
              local j, Y = nil, math["huge"]
              local S, o = nil, -1
              for u, F in ipairs(u) do
                local d = ((F["Position"] - e))["Magnitude"]
                if d < Y then
                  Y = d
                  j = F
                end
                if d > o then
                  o = d
                  S = F
                end
              end
              if j and (Y <= g and not (b[j] and (d - b[j]) <= 2.8)) then
                local u = (Vector3["new"](j["Position"]["X"] - e["X"], 0, j["Position"]["Z"] - e["Z"]))["Magnitude"]
                if f > (u + 1.2) then
                  local u
                  if S and S ~= j then
                    u = Vector3["new"](S["Position"]["X"] - e["X"], 0, S["Position"]["Z"] - e["Z"])
                  else
                    u = Vector3["new"](j["Position"]["X"] - e["X"], 0, j["Position"]["Z"] - e["Z"])
                  end
                  local d = u["Magnitude"]
                  if d > 0.05 then
                    local B = u / d
                    local P = B:Dot(y)
                    local M = B:Dot(V)
                    local e = (Y <= 4.2 and P >= 0.2)
                    if e or (P >= 0.42 and M >= 0.05) or (F and P >= 0.15) then
                      if Y < K then
                        A, K = j, Y
                      end
                    end
                  end
                end
              end
            end
          end
          return A, K
        end
        local function p(j, d, e)
          local f = os["clock"]()
          v = f
          b[e] = f
          if e and e["Parent"] then
            b[e["Parent"]] = f
          end
          E = f + 0.55
          y = nil
          l = 0
          r = math["huge"]
          table["clear"](u)
          F = 0
          Y = 1
          S = 0
          local V = e["Position"]
          if e and e["Parent"] then
            local j, u = nil, -1
            for Y, F in ipairs(e["Parent"]:GetChildren()) do
              if F ~= e and (F:IsA("BasePart") and R:HasTag(F, "VaultPoint")) then
                local Y = ((F["Position"] - d["Position"]))["Magnitude"]
                if Y > u then
                  u = Y
                  j = F
                end
              end
            end
            if j then
              V = j["Position"]
            end
          end
          local o = Vector3["new"](V["X"], d["Position"]["Y"], V["Z"])
          if ((o - d["Position"]))["Magnitude"] > 0.15 then
            pcall(function()
              d["CFrame"] = CFrame["lookAt"](d["Position"], o)
            end)
          end
          local A = tostring(N:GetAttribute("kb_killervault") or "Space")
          local J = Enum["KeyCode"][A] or Enum["KeyCode"]["Space"]
          if g and not K["TouchEnabled"] then
            pcall(function()
              g:SendKeyEvent(true, J, false, game)
              task["delay"](0.08, function()
                pcall(function()
                  g:SendKeyEvent(false, J, false, game)
                end)
              end)
            end)
          end
          task["delay"](0.18, function()
            if not j or not j["Parent"] or not e or not e["Parent"] then
              return
            end
            if w(j) or j:GetAttribute("Immobile") == true or j:GetAttribute("IsStunned") == true then
              return
            end
            local u, Y = z()
            if u then
              local F = n:GenerateGUID(false)
              pcall(function()
                u:FireServer(e, F, j, false)
              end)
              if Y then
                task["delay"](0.08, function()
                  if j and (j["Parent"] and (e and e["Parent"])) then
                    pcall(function()
                      Y:FireServer(e, F, j)
                    end)
                  end
                end)
              end
            end
          end)
        end
        local function H()
          local j = J:FindFirstChild("Remotes")
          local u = j and j:FindFirstChild("Carry")
          if not u then
            return nil, nil, nil
          end
          return u:FindFirstChild("CarrySurvivorEvent"), u:FindFirstChild("HookEvent"), u:FindFirstChild("HookCommit")
        end
        local function T()
          local j = J:FindFirstChild("Remotes")
          local u = j and j:FindFirstChild("Pallet")
          local Y = u and u:FindFirstChild("Jason")
          local F = j and j:FindFirstChild("Generator")
          return Y and Y:FindFirstChild("Destroy-Global"),
            Y and Y:FindFirstChild("PalletBreakCommit"),
            F and F:FindFirstChild("BreakGenEvent"),
            F and F:FindFirstChild("BreakGenCommit")
        end
        local function a(j, u)
          local Y = os["clock"]()
          local F, d, e = nil, nil, u or math["huge"]
          for u, S in ipairs(R:GetTagged("PalletPointSlide")) do
            if
              S:IsA("BasePart")
              and (S:IsDescendantOf(workspace) and math["abs"](S["Position"]["Y"] - j["Position"]["Y"]) <= 6)
            then
              local u = S["Parent"]
              local f = u and u["Parent"]
              local y = (f and f:GetAttribute("PalletState") ~= nil) and f or u
              if y and (not q[y] or (Y - q[y]) > 15) then
                local u = (tostring(y:GetAttribute("PalletState") or y:GetAttribute("State") or "")):lower()
                local Y = (u == "dropped")
                local f = (u == "broken") or (y:GetAttribute("Broken") == true)
                if Y and not f then
                  local u = ((S["Position"] - j["Position"]))["Magnitude"]
                  if u < e then
                    F, d, e = S, y, u
                  end
                end
              end
            end
          end
          return F, d, e
        end
        local function C(j, u)
          local Y = os["clock"]()
          local F, d, e = nil, nil, u or math["huge"]
          for u, S in ipairs(R:GetTagged("GeneratorPoint")) do
            if
              S:IsA("BasePart")
              and (
                S:IsDescendantOf(workspace)
                and (not R:HasTag(S, "doing action") and math["abs"](S["Position"]["Y"] - j["Position"]["Y"]) <= 8)
              )
            then
              local u = S["Parent"]
              if u and (not O[u] or (Y - O[u]) > 10) then
                local Y = tonumber(u:GetAttribute("RepairProgress")) or 0
                local f = tonumber(u:GetAttribute("kickcount")) or 0
                local y = tonumber(u:GetAttribute("PlayersRepairingCount")) or 0
                local V = u:GetAttribute("ProgressPaused") == true
                local o = u:GetAttribute("Regressing") == true or u:GetAttribute("IsRegressing") == true
                if Y > 0 and (Y < 100 and (f <= 7 and (y == 0 and (not V and not o)))) then
                  local Y = ((S["Position"] - j["Position"]))["Magnitude"]
                  if Y < e then
                    F, d, e = S, u, Y
                  end
                end
              end
            end
          end
          return F, d, e
        end
        local function i(j)
          local u, Y, F, d = nil, nil, nil, math["huge"]
          for e, S in ipairs(o:GetPlayers()) do
            if S ~= N and (not t(S) and not S:GetAttribute("IsDead")) then
              local e = S["Character"]
              local f = e and e:FindFirstChildOfClass("Humanoid")
              local y = e and e:FindFirstChild("HumanoidRootPart")
              if
                e
                and (
                  y
                  and (
                    f
                    and (
                      f["Health"] > 0
                      and (
                        e:GetAttribute("Knocked") == true
                        and (not e:GetAttribute("IsCarried") and not e:GetAttribute("IsHooked"))
                      )
                    )
                  )
                )
              then
                local f = ((y["Position"] - j["Position"]))["Magnitude"]
                if f < d then
                  u, Y, F, d = S, e, y, f
                end
              end
            end
          end
          return u, Y, F, d
        end
        local jF = {}
        local BF = nil
        local PF = 0
        local function MF(j)
          local u = workspace:FindFirstChild("Map")
          if not u then
            return nil, math["huge"]
          end
          local Y = os["clock"]()
          if BF ~= u or (Y - PF) > 60 or #jF == 0 then
            BF = u
            PF = Y
            table["clear"](jF)
            local j = {}
            local function F(u)
              if u and (u:IsA("Model") and not j[u]) then
                local Y = u:FindFirstChild("HookPoint")
                if Y and Y:IsA("BasePart") then
                  j[u] = true
                  table["insert"](jF, { ["model"] = u, ["point"] = Y })
                end
              end
            end
            pcall(function()
              for j, u in ipairs(R:GetTagged("Hook")) do
                F(u:IsA("Model") and u or u:FindFirstAncestorOfClass("Model"))
              end
            end)
            if #jF == 0 then
              bF(u, 0.0015, function(j)
                if j["Name"] == "Hook" and j:IsA("Model") then
                  F(j)
                end
              end)
            end
          end
          local F = {}
          for j, u in ipairs(o:GetPlayers()) do
            local Y = u["Character"]
            local d = Y and Y:FindFirstChild("HumanoidRootPart")
            if Y and (d and Y:GetAttribute("IsHooked") == true) then
              table["insert"](F, d["Position"])
            end
          end
          local d, e = nil, math["huge"]
          for u, Y in ipairs(jF) do
            local S = Y["model"]
            local f = Y["point"]
            if
              S
              and (
                S["Parent"] and (f and (f["Parent"] and (not S:GetAttribute("Broken") and not S:GetAttribute("Used"))))
              )
            then
              local u = false
              for j, Y in ipairs(F) do
                if ((Y - f["Position"]))["Magnitude"] <= 7 then
                  u = true
                  break
                end
              end
              if not u then
                local u = ((f["Position"] - j["Position"]))["Magnitude"]
                if u < e then
                  d, e = f, u
                end
              end
            end
          end
          return d, e
        end
        local function uF(j, u, Y, F)
          if math["abs"](F["Y"] - Y["Position"]["Y"]) > 3.5 then
            return false
          end
          local d = Vector3["new"](F["X"] - Y["Position"]["X"], 0, F["Z"] - Y["Position"]["Z"])
          local e = d["Magnitude"]
          if e <= 3 then
            return true
          end
          local S = d["Unit"]
          local f = Vector3["new"](-S["Z"], 0, S["X"])
          G["FilterDescendantsInstances"] = u and { j, u } or { j }
          local y = {
            Y["Position"] + Vector3["new"](0, -0.8, 0),
            Y["Position"] + Vector3["new"](0, 1, 0),
            (Y["Position"] + f * 1.3) + Vector3["new"](0, -0.3, 0),
            (Y["Position"] - f * 1.3) + Vector3["new"](0, -0.3, 0),
          }
          for j, u in ipairs(y) do
            local Y = workspace:Raycast(u, S * (e - 1), G)
            if Y and (Y["Instance"] and (Y["Instance"]["CanCollide"] and Y["Instance"]["Transparency"] < 0.85)) then
              return false
            end
          end
          return true
        end
        local function YF(j, u)
          local Y = Vector3["new"](u["CFrame"]["LookVector"]["X"], 0, u["CFrame"]["LookVector"]["Z"])
          if Y["Magnitude"] < 0.01 then
            Y = Vector3["new"](0, 0, -1)
          else
            Y = Y["Unit"]
          end
          local F = Vector3["new"](-Y["Z"], 0, Y["X"])
          local d = { F, -F, ((-Y + F))["Unit"], ((-Y - F))["Unit"], -Y }
          G["FilterDescendantsInstances"] = { j }
          local e, S = F, -1
          for j, Y in ipairs(d) do
            local F = workspace:Raycast(u["Position"] - Vector3["new"](0, 0.5, 0), Y * 12, G)
            local d = F and ((F["Position"] - u["Position"]))["Magnitude"] or 12
            if d > S then
              S = d
              e = Y
            end
          end
          return e
        end
        local FF = nil
        local dF = 0
        local function eF(j)
          if not j then
            return false
          end
          if j:GetAttribute("BreakingPallet") == true or j:GetAttribute("Immobile") == true then
            return true
          end
          local u = j:FindFirstChild("CheckInterractable")
          if
            u
            and (
              u:GetAttribute("isBreakingGen") == true
              or u:GetAttribute("isBreakingPallet") == true
              or u:GetAttribute("action") == true
            )
          then
            return true
          end
          return false
        end
        local function SF(f, o, A, K, g, J, n, R)
          local N = os["clock"]()
          if N < U or N < E then
            FF = o["Position"]
            dF = N
            return
          end
          if w(f) or eF(f) then
            y = nil
            FF = o["Position"]
            dF = N
            return
          end
          local G = (S > 0 and (N - S) > 0.22)
          local c, D = Q(f, o, K, G)
          if c then
            if D <= 3.85 then
              V = nil
              p(f, o, c)
              return
            else
              if V ~= c then
                V = c
                l = N
                r = D
              elseif (N - l) > 0.7 and (r - D) < 0.75 then
                if D <= 5 then
                  V = nil
                  p(f, o, c)
                  return
                else
                  b[c] = N
                  if c["Parent"] then
                    b[c["Parent"]] = N
                  end
                  V = nil
                  l = 0
                end
              end
              if V == c then
                table["clear"](u)
                y = c["Position"]
                A:MoveTo(c["Position"])
                return
              end
            end
          else
            V = nil
            l = 0
          end
          local x = false
          if not FF or (N - dF) >= 1.2 then
            if FF and ((o["Position"] - FF))["Magnitude"] < 3 then
              x = true
            end
            FF = o["Position"]
            dF = N
          end
          if x or (e and ((o["Position"] - e))["Magnitude"] < 0.65) then
            if S == 0 then
              S = x and (N - 0.85) or N
            end
            if x or (N - S) > 0.8 then
              local j, d = Q(f, o, K, true)
              if j then
                if d <= 4.1 then
                  V = nil
                  p(f, o, j)
                else
                  V = j
                  y = j["Position"]
                  A:MoveTo(j["Position"])
                end
                return
              end
              Z = YF(f, o)
              U = N + 0.8
              table["clear"](u)
              F = 0
              Y = 1
              S = 0
              FF = o["Position"]
              dF = N
              return
            end
          else
            S = 0
          end
          e = o["Position"]
          if R <= 14 and uF(f, J, o, K) then
            table["clear"](u)
            y = K
            A:MoveTo(K)
            return
          end
          if n ~= d or (N - F) > 0.75 or Y > #u then
            d = n
            F = N
            if not y then
              y = g or K
            end
            local e = nil
            local S = pcall(function()
              e = j:CreatePath({
                ["AgentRadius"] = 1.8,
                ["AgentHeight"] = 5,
                ["AgentCanJump"] = false,
                ["AgentCanClimb"] = false,
                ["WaypointSpacing"] = 4,
              })
              e:ComputeAsync(o["Position"], K)
            end)
            if
              (not S or not e or e["Status"] ~= Enum["PathStatus"]["Success"]) and (g and ((g - K))["Magnitude"] > 1.5)
            then
              S = pcall(function()
                if not e then
                  e = j:CreatePath({
                    ["AgentRadius"] = 1.8,
                    ["AgentHeight"] = 5,
                    ["AgentCanJump"] = false,
                    ["AgentCanClimb"] = false,
                    ["WaypointSpacing"] = 4,
                  })
                end
                e:ComputeAsync(o["Position"], g)
              end)
            end
            if S and (e and e["Status"] == Enum["PathStatus"]["Success"]) then
              u = e:GetWaypoints()
              Y = (#u >= 2) and 2 or 1
            else
              table["clear"](u)
              y = g or K
              A:MoveTo(y)
              return
            end
          end
          while #u > 0 and Y <= #u do
            local j = u[Y]
            local F = (Vector3["new"](
              j["Position"]["X"] - o["Position"]["X"],
              0,
              j["Position"]["Z"] - o["Position"]["Z"]
            ))["Magnitude"]
            local d = math["abs"](j["Position"]["Y"] - o["Position"]["Y"])
            if F < 3.6 and d < 3.5 then
              Y = Y + 1
            else
              break
            end
          end
          if #u > 0 and Y <= #u then
            local j = u[Y]
            if j["Action"] == Enum["PathWaypointAction"]["Jump"] then
              A["Jump"] = true
            end
            y = j["Position"]
            A:MoveTo(j["Position"])
          else
            y = g or K
            A:MoveTo(y)
          end
        end
        while L do
          local j, Y = pcall(function()
            if not I["KillerAutoFarm"] then
              f = false
              y = nil
              table["clear"](u)
              task["wait"](0.4)
            else
              local j = (game["PlaceId"] == 9245727061)
                or (J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Party") ~= nil)
              local Y = k()
              local F = (not j) and ((not Y) and t(N))
              if F then
                f = true
                local j = N["Character"]
                local u = j and j:FindFirstChild("HumanoidRootPart")
                local Y = j and j:FindFirstChildOfClass("Humanoid")
                if j and (u and (Y and Y["Health"] > 0)) then
                  local F = os["clock"]()
                  local d = (j:GetAttribute("IsCarrying") == true) or (j:GetAttribute("Carrying") == true)
                  if d then
                    local d, e = MF(u)
                    if d then
                      SF(j, u, Y, d["Position"], d["Position"], nil, d, e)
                      if e <= 8.5 and (F - D) > 1 then
                        D = F
                        x = x + 1
                        local u = x
                        local Y, e, S = H()
                        if e then
                          pcall(function()
                            e:FireServer(d, u, j)
                          end)
                        end
                        if S then
                          task["delay"](0.08, function()
                            if j and (j["Parent"] and (d and d["Parent"])) then
                              pcall(function()
                                S:FireServer(d, u, j)
                              end)
                            end
                          end)
                        end
                      end
                    else
                      y = nil
                    end
                  else
                    local d, e, S, f = i(u)
                    if S then
                      SF(j, u, Y, S["Position"], S["Position"], e, d, f)
                      if f <= 7.5 and (F - D) > 0.8 then
                        D = F
                        local j = H()
                        if j then
                          pcall(function()
                            j:FireServer(e)
                          end)
                        end
                        if g and not K["TouchEnabled"] then
                          pcall(function()
                            g:SendKeyEvent(true, Enum["KeyCode"]["Space"], false, game)
                            task["delay"](0.08, function()
                              pcall(function()
                                g:SendKeyEvent(false, Enum["KeyCode"]["Space"], false, game)
                              end)
                            end)
                          end)
                        end
                      end
                    else
                      local d, e, S = a(u, 22)
                      if
                        d and ((F - W) > 1.2 and (not j:GetAttribute("Immobile") and not j:GetAttribute("IsStunned")))
                      then
                        SF(j, u, Y, d["Position"], d["Position"], nil, d, S)
                        if S <= 5.6 then
                          W = F
                          E = F + 0.45
                          y = nil
                          if e then
                            q[e] = F
                          end
                          local Y = Vector3["new"](d["Position"]["X"], u["Position"]["Y"], d["Position"]["Z"])
                          if ((Y - u["Position"]))["Magnitude"] > 0.15 then
                            pcall(function()
                              u["CFrame"] = CFrame["lookAt"](u["Position"], Y)
                            end)
                          end
                          h = h + 1
                          local S = h
                          local f, V = T()
                          if f then
                            pcall(function()
                              f:FireServer(d, S, j)
                            end)
                          end
                          if V then
                            task["delay"](0.08, function()
                              if j and (j["Parent"] and (d and d["Parent"])) then
                                pcall(function()
                                  V:FireServer(d, S, j)
                                end)
                              end
                            end)
                          end
                          if g and not K["TouchEnabled"] then
                            pcall(function()
                              g:SendKeyEvent(true, Enum["KeyCode"]["Space"], false, game)
                              task["delay"](0.08, function()
                                pcall(function()
                                  g:SendKeyEvent(false, Enum["KeyCode"]["Space"], false, game)
                                end)
                              end)
                            end)
                          end
                        end
                      else
                        _G["_fAstKfIgnoreUntil"] = _G["_fAstKfIgnoreUntil"] or setmetatable({}, { ["__mode"] = "k" })
                        local d = _G["_fAstKfIgnoreUntil"]
                        local e = _G["_fAstKfChasePlr"]
                        local S = {}
                        for j, Y in ipairs(o:GetPlayers()) do
                          if s(Y) then
                            local j = Y["Character"]
                            local f = j and j:FindFirstChild("HumanoidRootPart")
                            if f then
                              local j = ((f["Position"] - u["Position"]))["Magnitude"]
                              local y = math["abs"](f["Position"]["Y"] - u["Position"]["Y"])
                              local V = (y > 4.5) and 22 or 0
                              local o = (Y == e) and -8 or 0
                              local A = (d[Y] ~= nil and F < d[Y])
                              table["insert"](S, {
                                ["plr"] = Y,
                                ["root"] = f,
                                ["dist"] = j,
                                ["dy"] = y,
                                ["score"] = (j + V) + o,
                                ["ignored"] = A,
                              })
                            end
                          end
                        end
                        local f, V, A, J = nil, nil, math["huge"], 0
                        local U = math["huge"]
                        local Z = false
                        for j, u in ipairs(S) do
                          if not u["ignored"] then
                            Z = true
                            break
                          end
                        end
                        for j, u in ipairs(S) do
                          if (not Z) or not u["ignored"] then
                            if u["score"] < U then
                              U = u["score"]
                              f, V, A, J = u["plr"], u["root"], u["dist"], u["dy"]
                            end
                          end
                        end
                        if f then
                          local j = f["Character"] and f["Character"]:FindFirstChildOfClass("Humanoid")
                          local u = j and j["Health"] or 100
                          if e ~= f then
                            _G["_fAstKfChasePlr"] = f
                            _G["_fAstKfChaseLastProgressAt"] = F
                            _G["_fAstKfChaseLastHp"] = u
                          else
                            if (A <= 7.5 and J <= 4) or (u < (_G["_fAstKfChaseLastHp"] or u) - 1) then
                              _G["_fAstKfChaseLastProgressAt"] = F
                              _G["_fAstKfChaseLastHp"] = u
                            elseif #S >= 2 and (F - (_G["_fAstKfChaseLastProgressAt"] or F)) >= 12 then
                              d[f] = F + 14
                              _G["_fAstKfChasePlr"] = nil
                              local j = math["huge"]
                              for u, Y in ipairs(S) do
                                if Y["plr"] ~= f and Y["score"] < j then
                                  j = Y["score"]
                                  f, V, A, J = Y["plr"], Y["root"], Y["dist"], Y["dy"]
                                end
                              end
                              _G["_fAstKfChasePlr"] = f
                              _G["_fAstKfChaseLastProgressAt"] = F
                              local u = f and (f["Character"] and f["Character"]:FindFirstChildOfClass("Humanoid"))
                              _G["_fAstKfChaseLastHp"] = u and u["Health"] or 100
                            end
                          end
                        else
                          _G["_fAstKfChasePlr"] = nil
                        end
                        local R = (A > 55) and 120 or ((A > 12) and 40 or 26)
                        local G, c, D = C(u, R)
                        if
                          G and ((F - W) > 1.5 and (not j:GetAttribute("Immobile") and not j:GetAttribute("IsStunned")))
                        then
                          local d = G["CFrame"] * CFrame["new"](0, 0, 1)
                          local e = ((G["CFrame"] * CFrame["new"](0, 0, 1.2)))["Position"]
                          local S = ((e - u["Position"]))["Magnitude"]
                          SF(j, u, Y, e, G["Position"], nil, G, S)
                          if D <= 3.85 or S <= 3.1 then
                            W = F
                            E = F + 0.65
                            y = nil
                            local Y = tonumber(c:GetAttribute("kickcount")) or 0
                            pcall(function()
                              u["CFrame"] = CFrame["new"](d["Position"]["X"], u["Position"]["Y"], d["Position"]["Z"])
                                * (d - d["Position"])
                            end)
                            local e = tostring(N:GetAttribute("kb_killerinteract") or "Space")
                            local S = Enum["KeyCode"][e] or Enum["KeyCode"]["Space"]
                            if g and not K["TouchEnabled"] then
                              pcall(function()
                                g:SendKeyEvent(true, S, false, game)
                                task["delay"](0.08, function()
                                  pcall(function()
                                    g:SendKeyEvent(false, S, false, game)
                                  end)
                                end)
                              end)
                            end
                            task["delay"](0.16, function()
                              if not j or not j["Parent"] or not G or not G["Parent"] or not c or not c["Parent"] then
                                return
                              end
                              local u = j:FindFirstChild("CheckInterractable")
                              local F = (j:GetAttribute("Immobile") == true)
                                or (u and (u:GetAttribute("isBreakingGen") == true or u:GetAttribute("action") == true))
                                or (c:GetAttribute("Regressing") == true)
                              if F or j:GetAttribute("IsStunned") == true then
                                O[c] = os["clock"]()
                                return
                              end
                              local d = n:GenerateGUID(false)
                              local e, S, f, y = T()
                              if f then
                                pcall(function()
                                  f:FireServer(G, d, j)
                                end)
                              end
                              if y then
                                task["delay"](0.12, function()
                                  if j and (j["Parent"] and (G and G["Parent"])) then
                                    pcall(function()
                                      y:FireServer(G, d, j)
                                    end)
                                  end
                                end)
                              end
                              task["delay"](0.45, function()
                                if not c or not c["Parent"] then
                                  return
                                end
                                local j = (c:GetAttribute("Regressing") == true)
                                  or (c:GetAttribute("IsRegressing") == true)
                                  or ((tonumber(c:GetAttribute("kickcount")) or 0) > Y)
                                if j then
                                  O[c] = os["clock"]()
                                else
                                  _G["_fAstKfGenFailCnt"] = _G["_fAstKfGenFailCnt"]
                                    or setmetatable({}, { ["__mode"] = "k" })
                                  local j = (_G["_fAstKfGenFailCnt"][c] or 0) + 1
                                  _G["_fAstKfGenFailCnt"][c] = j
                                  if j >= 2 then
                                    O[c] = os["clock"]()
                                    _G["_fAstKfGenFailCnt"][c] = 0
                                  end
                                end
                              end)
                            end)
                          end
                        elseif V then
                          local F = V["Position"]
                          if J <= 3.5 then
                            local j = V["AssemblyLinearVelocity"] or Vector3["zero"]
                            local u = math["clamp"](A / 38, 0.12, 0.55)
                            F = V["Position"] + Vector3["new"](j["X"], 0, j["Z"]) * u
                          end
                          SF(j, u, Y, F, V["Position"], f["Character"], f, A)
                        else
                          y = nil
                        end
                      end
                    end
                  end
                end
                task["wait"](0.06)
              else
                y = nil
                table["clear"](u)
                e = nil
                S = 0
                local j = tostring(I["KillerFarmMode"] or "Normal")
                local Y = os["clock"]()
                local F = tostring(I["KillerFarmChar"] or "Auto")
                if F ~= "Auto" and N:GetAttribute("SelectedKiller") ~= F then
                  local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Shop")
                  local u = j and j:FindFirstChild("EquipKiller")
                  if u then
                    pcall(function()
                      u:FireServer(F)
                    end)
                  end
                end
                if j == "Ranked" then
                  local j = (game["PlaceId"] == 9245727061)
                    or (J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Party") ~= nil)
                  if j then
                    local j = J:FindFirstChild("Remotes")
                    local u = j and j:FindFirstChild("Party")
                    if u then
                      local j = u:FindFirstChild("SetLobbyRole")
                      local F = u:FindFirstChild("SetQueueReady")
                      local d = tostring(N:GetAttribute("QueueState") or "")
                      if d ~= "Matched" and d ~= "Teleporting" then
                        if N:GetAttribute("LobbyRole") ~= "Killer" then
                          if j and (Y - A) > 2 then
                            A = Y
                            pcall(function()
                              j:FireServer("Killer")
                            end)
                          end
                        elseif N:GetAttribute("QueueReady") ~= true then
                          if F and (Y - A) > 2.5 then
                            A = Y
                            pcall(function()
                              F:FireServer(true)
                            end)
                          end
                        end
                      end
                    end
                  else
                    local j = m()
                    if j then
                      f = false
                      task["wait"](1.5)
                    end
                    local u = (J:GetAttribute("RankedMode") == true)
                    local F = tostring(J:GetAttribute("RankedState") or "")
                    local d = u and (F == "Waiting" or F == "Loading" or N:GetAttribute("RankedReturning") == true)
                    if not d and (Y - A) > 5 then
                      local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("GoToRanked")
                      if j then
                        if f then
                          f = false
                          task["wait"](2)
                        end
                        if I["KillerAutoFarm"] and tostring(I["KillerFarmMode"] or "Normal") == "Ranked" then
                          A = os["clock"]()
                          if type(_G["_fAstPrepareSafeTeleport"]) == "function" then
                            pcall(_G["_fAstPrepareSafeTeleport"])
                          end
                          pcall(function()
                            j:FireServer()
                          end)
                        end
                      end
                    end
                  end
                  task["wait"](1.2)
                else
                  m()
                  local j = (game["PlaceId"] == 9245727061)
                    or (J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Party") ~= nil)
                  if j then
                    if (Y - A) > 8 then
                      A = Y
                      local j = J:FindFirstChild("Remotes") and J["Remotes"]:FindFirstChild("Party")
                      if j then
                        local u = j:FindFirstChild("SetQueueReady")
                        local Y = j:FindFirstChild("SetLobbyRole")
                        local F = j:FindFirstChild("ReturnToGame")
                        if N:GetAttribute("QueueReady") == true and u then
                          pcall(function()
                            u:FireServer(false)
                          end)
                          task["wait"](0.25)
                        end
                        if N:GetAttribute("LobbyRole") ~= "Mainmenu" and Y then
                          pcall(function()
                            Y:FireServer("Mainmenu")
                          end)
                          task["wait"](0.45)
                        end
                        if F then
                          pcall(function()
                            F:FireServer()
                          end)
                        end
                      else
                        pcall(function()
                          TeleportService:Teleport(93978595733734, N)
                        end)
                      end
                    end
                    task["wait"](1.5)
                  else
                    local j = ((N["Team"] and N["Team"]["Name"] or "")):lower()
                    local u = (j == "" or j == "spectator" or j == "lobby")
                    local F = (j == "survivor" or j == "survivors")
                    local function d()
                      for j, u in ipairs({ "Intermission", "LobbyTimer", "Timer", "TimeLeft", "Countdown" }) do
                        local Y = J:GetAttribute(u)
                        if type(Y) == "number" and (Y > 0 and Y <= 180) then
                          return Y
                        end
                      end
                      local j = N:FindFirstChildOfClass("PlayerGui")
                      if j then
                        local u = j:FindFirstChild("Spectator")
                        local Y = u and u:FindFirstChild("time")
                        local F = Y and Y:FindFirstChild("TimerLabel")
                        if F and (F:IsA("TextLabel") and (F["Visible"] and type(F["Text"]) == "string")) then
                          local j, u = F["Text"]:match("^%s*(%d+):(%d%d)%s*$")
                          if j and u then
                            local B = (tonumber(j) or 0) * 60 + (tonumber(u) or 0)
                            if B > 0 and B <= 120 then
                              return B
                            end
                          end
                        end
                        for j, u in ipairs(j:QueryDescendants("TextLabel")) do
                          if u:IsA("TextLabel") and u["Visible"] then
                            local j = u["Text"]
                            if type(j) == "string" and #j <= 12 then
                              local u, Y = j:match("^%s*(%d+):(%d%d)%s*$")
                              if u and Y then
                                local j = (tonumber(u) or 0) * 60 + (tonumber(Y) or 0)
                                if j > 0 and j <= 120 then
                                  return j
                                end
                              end
                            end
                          end
                        end
                      end
                      return nil
                    end
                    local e = (N:GetAttribute("KillerChance") ~= nil)
                    if (Y - c) >= 6 and (e and (Y - A) > 15) then
                      if F then
                        if type(_G["_fAstHopLowPopKiller"]) == "function" then
                          A = Y
                          pcall(_G["_fAstHopLowPopKiller"])
                        end
                      elseif u then
                        local j = (J:GetAttribute("RoundInProgress") == true)
                        if not j then
                          for B, P in ipairs(o:GetPlayers()) do
                            if P ~= N and t(P) then
                              j = true
                              break
                            end
                          end
                        end
                        if not j then
                          local u = N:FindFirstChildOfClass("PlayerGui")
                          local Y = u and u:FindFirstChild("Spectator")
                          local F = Y and Y:FindFirstChild("time")
                          local d = F and F:FindFirstChild("TimerLabel")
                          if d and (d:IsA("TextLabel") and (d["Visible"] and type(d["Text"]) == "string")) then
                            local u, Y = d["Text"]:match("^%s*(%d+):(%d%d)%s*$")
                            if u and (Y and ((tonumber(u) or 0) * 60 + (tonumber(Y) or 0)) > 120) then
                              j = true
                            end
                          end
                        end
                        if j then
                          if type(_G["_fAstHopLowPopKiller"]) == "function" then
                            A = Y
                            pcall(_G["_fAstHopLowPopKiller"])
                          end
                        else
                          local j, u = false, nil
                          if type(_G["_fAstGetKillerQueueInfo"]) == "function" then
                            j, u = pcall(_G["_fAstGetKillerQueueInfo"])
                          end
                          local Y = j
                            and (u and (u["allowKiller"] and (not u["isAlreadyKiller"] and not u["isTopChance"])))
                          if Y then
                            local j = d()
                            local u = false
                            if j ~= nil then
                              u = (j <= 30)
                            else
                              u = true
                            end
                            if u then
                              if f then
                                f = false
                                task["wait"](3.5)
                              end
                              if I["KillerAutoFarm"] and type(_G["_fAstHopLowPopKiller"]) == "function" then
                                A = os["clock"]()
                                pcall(_G["_fAstHopLowPopKiller"])
                              end
                            end
                          end
                        end
                      end
                    end
                    task["wait"](1)
                  end
                end
              end
            end
          end)
          if not j then
            _G["_fAstKfLastErr"] = tostring(Y)
            task["wait"](0.25)
          end
        end
      end)
    end)()
  end
  pcall(function()
    A:UnbindFromRenderStep("fAst_StretchedRes_Pre")
    A:UnbindFromRenderStep("fAst_SmoothCamLock")
    A:UnbindFromRenderStep("fAst_CustomCamera")
    A:UnbindFromRenderStep("fAst_ESPLabelProject")
    A:UnbindFromRenderStep("fAst_StretchedRes_Final")
  end)
  A:BindToRenderStep("fAst_SmoothCamLock", Enum["RenderPriority"]["Camera"]["Value"] + 1, function(j)
    pcall(zg)
  end)
  do
    (function()
      local j = nil
      local u = nil
      local Y = false
      local F = nil
      local d = nil
      local e = RaycastParams["new"]()
      e["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
      e["IgnoreWater"] = true
      e["RespectCanCollide"] = true
      local S = 0
      local f = nil
      local y = 0
      A:BindToRenderStep("fAst_CustomCamera", Enum["RenderPriority"]["Camera"]["Value"] + 2, function(V)
        if _G["_fAstInvisSyncing"] == true then
          return
        end
        local A = workspace["CurrentCamera"]
        if not A then
          return
        end
        local K = N and N:FindFirstChild("PlayerGui")
        local g = K and K:FindFirstChild("menu")
        local J = (g ~= nil and (g:IsA("ScreenGui") and g["Enabled"] == true))
        local U = (I["CustomCamEnabled"] == true) and ((not J) and not (t(N) and dc()))
        if not U then
          if Y then
            Y = false
            j = nil
            u = nil
            F = nil
            d = nil
            if not I["WideCamera"] and N then
              pcall(function()
                N["CameraMaxZoomDistance"] = t(N) and 0.5 or 12
              end)
            end
          end
          return
        end
        local n = tick()
        local Z = false
        if A["CameraType"] ~= Enum["CameraType"]["Custom"] then
          if Fc() then
            j = nil
            u = nil
            d = nil
            F = nil
            return
          end
          if A["CameraType"] == Enum["CameraType"]["Scriptable"] and (Y and j) then
            if not F then
              F = n
            end
            if _G["_fAstIsEmoteWheelOpen"]() or (n - F) < 0.25 then
              Z = true
            else
              j = nil
              u = nil
              d = nil
              return
            end
          else
            F = nil
            j = nil
            u = nil
            d = nil
            return
          end
        else
          F = nil
        end
        local R = N and N["Character"]
        local G = R and (R:FindFirstChild("HumanoidRootPart") or R["PrimaryPart"])
        local c = R and R:FindFirstChildOfClass("Humanoid")
        local D = (N:GetAttribute("spectate") == true)
          or (N:GetAttribute("spectatingplayer") ~= nil)
          or (N:GetAttribute("IsDead") == true)
        local x = N["Team"] and N["Team"]["Name"]:lower() or ""
        if x:find("spectator") then
          D = true
        end
        local s = A["CameraSubject"]
        local L = (s == nil) or (R and s:IsDescendantOf(R)) or (s["Name"] == "CameraBlock")
        if D or not L or not G or not c or c["Health"] <= 0 then
          j = nil
          u = nil
          return
        end
        Y = true
        local h = math["clamp"](V or 0.016, 0.001, 0.1)
        local W = math["clamp"](tonumber(I["CustomCamDist"]) or 8, 3, 28)
        if N and N["CameraMaxZoomDistance"] < 28 then
          N["CameraMaxZoomDistance"] = 28
        end
        local v = ((A["CFrame"]["Position"] - A["Focus"]["Position"]))["Magnitude"]
        local E = (I["CustomCamLockDist"] == true) and W or math["clamp"](v, 3, 28)
        local X = G["Position"] + Vector3["new"](0, 1.45, 0)
        local O = math["clamp"](tonumber(I["CustomCamLag"]) or 85, 0, 95) / 100
        if not j or O <= 0.01 or ((X - j))["Magnitude"] > 35 then
          j = X
        else
          local u = 28 * ((1 - O) ^ 1.25) + 3.4
          local Y = 1 - math["exp"](-u * h)
          j = j + (X - j) * Y
        end
        local q = A["CFrame"]
        local b = q["RightVector"]
        local k = q["LookVector"]
        local m
        if Z and d then
          m = d
        elseif b["Magnitude"] > 0.001 and k["Magnitude"] > 0.001 then
          local j = b["Unit"]
          local u = k["Unit"]
          local Y = (j:Cross(u))["Unit"]
          m = CFrame["fromMatrix"](Vector3["zero"], j, Y, -u)
          d = m
        else
          m = q["Rotation"]
          d = m
        end
        local z = math["clamp"](tonumber(I["CustomCamShoulderX"]) or 10, -30, 30) * 0.1
        local l = (math["clamp"](tonumber(I["CustomCamHeightY"]) or 18, -20, 40) - 14) * 0.1
        local r = math["clamp"](tonumber(I["CustomCamDepthZ"]) or 0, -20, 20) * 0.1
        local w = j + Vector3["new"](0, l, 0)
        local Q = (((CFrame["new"](w) * m) * CFrame["new"](z, 0, 0)))["Position"]
        local p = math["max"](1.8, E + r)
        local H = (((CFrame["new"](Q) * m) * CFrame["new"](0, 0, p)))["Position"]
        local T = p
        local a = tick()
        if I["CustomCamWallCollide"] == true then
          if f ~= R or (a - S) >= 0.5 then
            f = R
            S = a
            local j = { R, A }
            local u = workspace:FindFirstChild("CameraBlock")
            if u then
              table["insert"](j, u)
            end
            for u, Y in ipairs(o:GetPlayers()) do
              if Y ~= N and Y["Character"] then
                table["insert"](j, Y["Character"])
              end
            end
            e["FilterDescendantsInstances"] = j
          end
          local j = G["Position"] + Vector3["new"](0, 1.4, 0)
          local u = H - j
          if u["Magnitude"] > 0.2 then
            local Y = workspace:Raycast(j, u, e)
            if Y and (Y["Instance"] and (Y["Instance"]["Transparency"] < 0.75 and Y["Instance"]["CanCollide"])) then
              T = math["max"](1.4, (((Y["Position"] + Y["Normal"] * 0.35) - Q))["Magnitude"])
            end
          end
        end
        if not u then
          u = T
        elseif T < u then
          local j = 1 - math["exp"](-22 * h)
          u = u + (T - u) * j
        else
          local j = 1 - math["exp"](-8 * h)
          u = u + (T - u) * j
        end
        local C = (((CFrame["new"](Q) * m) * CFrame["new"](0, 0, u)))["Position"]
        A["CFrame"] = CFrame["new"](C) * m
        A["Focus"] = CFrame["new"](w)
        if u >= 2.2 and (a - y) >= 0.1 then
          y = a
          for j, u in ipairs(R:GetChildren()) do
            if u:IsA("BasePart") and u["LocalTransparencyModifier"] > 0 then
              u["LocalTransparencyModifier"] = 0
            end
          end
        end
      end)
    end)()
  end
  do
    local j = Vector3["new"](0, 3.1, 0)
    local Y = Vector3["new"](0, -3.15, 0)
    local F = Vector3["new"](0, 3.2, 0)
    local d = 0
    A:BindToRenderStep("fAst_ESPLabelProject", Enum["RenderPriority"]["Last"]["Value"] + 1, function()
      local e = next(u) ~= nil
      local S = _G["__fAstZombieESP"] ~= nil and next(_G["__fAstZombieESP"]) ~= nil
      local f = _G["__fAstItemESP"] ~= nil and next(_G["__fAstItemESP"]) ~= nil
      if not e and (not S and not f) then
        return
      end
      local y = a()
      local V = y and 0.033 or 0.016
      local o = os["clock"]()
      if (o - d) < V then
        return
      end
      d = o
      local A = workspace["CurrentCamera"]
      if not A then
        return
      end
      local K = A["CFrame"]
      local g = K["Position"]
      local J = K["LookVector"]
      for u, F in pairs(u) do
        local d = F["label"]
        if not d then
          continue
        end
        local e = F["bottomLabel"]
        if not F["_wantLabel"] then
          if d["Visible"] then
            d["Visible"] = false
          end
          if e and e["Visible"] then
            e["Visible"] = false
          end
          continue
        end
        local S = F["_lastWorldPos"]
        local f = nil
        local V = F["player"]
        if V then
          local u = V["Character"]
          if u then
            local d = F["_cachedHrp"]
            if not d or d["Parent"] ~= u then
              d = u:FindFirstChild("HumanoidRootPart") or u["PrimaryPart"]
              F["_cachedHrp"] = d
            end
            if d then
              local u = d["Position"]
              local e = F["baseOffset"]
              S = e and (u + e) or (u + j)
              f = u + Y
              F["_lastWorldPos"] = S
            end
          end
        end
        local o = y and 2 or 1
        if S and F["_wantTopLabel"] ~= false then
          if ((S - g)):Dot(J) > 0.1 then
            local j, u = A:WorldToViewportPoint(S)
            if u and j["Z"] > 0.1 then
              local u = math["floor"](j["X"] + 0.5)
              local Y = math["floor"](j["Y"] + 0.5)
              local e = F["_lastSx"]
              local S = F["_lastSy"]
              if not e or math["abs"](u - e) >= o or math["abs"](Y - S) >= o then
                F["_lastSx"] = u
                F["_lastSy"] = Y
                d["Position"] = UDim2["fromOffset"](u, Y)
              end
              if not d["Visible"] then
                d["Visible"] = true
              end
            elseif d["Visible"] then
              d["Visible"] = false
            end
          elseif d["Visible"] then
            d["Visible"] = false
          end
        elseif d["Visible"] then
          d["Visible"] = false
        end
        if e then
          if f and (F["_wantBottomLabel"] and ((f - g)):Dot(J) > 0.1) then
            local j, u = A:WorldToViewportPoint(f)
            if u and j["Z"] > 0.1 then
              local u = math["floor"](j["X"] + 0.5)
              local Y = math["floor"](j["Y"] + 0.5)
              local d = F["_lastBsx"]
              local S = F["_lastBsy"]
              if not d or math["abs"](u - d) >= o or math["abs"](Y - S) >= o then
                F["_lastBsx"] = u
                F["_lastBsy"] = Y
                e["Position"] = UDim2["fromOffset"](u, Y)
              end
              if not e["Visible"] then
                e["Visible"] = true
              end
            elseif e["Visible"] then
              e["Visible"] = false
            end
          elseif e["Visible"] then
            e["Visible"] = false
          end
        end
      end
      local U = _G["__fAstZombieESP"]
      if U then
        for j, u in pairs(U) do
          local Y = u["screenLbl"]
          if Y and Y["Parent"] then
            local j = u["root"]
            if u["wantLabel"] and (j and j["Parent"]) then
              local d = j["Position"]
              if ((d - g)):Dot(J) > 0.1 then
                local j, e = A:WorldToViewportPoint(d + F)
                if e and j["Z"] > 0.1 then
                  local F = math["floor"](j["X"] + 0.5)
                  local d = math["floor"](j["Y"] + 0.5)
                  local e = y and 2 or 1
                  if not u["_lastSx"] or math["abs"](u["_lastSx"] - F) >= e or math["abs"](u["_lastSy"] - d) >= e then
                    u["_lastSx"] = F
                    u["_lastSy"] = d
                    Y["Position"] = UDim2["fromOffset"](F, d)
                  end
                  if not Y["Visible"] then
                    Y["Visible"] = true
                  end
                elseif Y["Visible"] then
                  Y["Visible"] = false
                end
              elseif Y["Visible"] then
                Y["Visible"] = false
              end
            elseif Y["Visible"] then
              Y["Visible"] = false
            end
          end
        end
      end
      local n = _G["__fAstItemESP"]
      if n then
        for j, u in pairs(n) do
          local Y = u["box"]
          if Y and Y["Parent"] then
            local F = u["root"]
            if (not F or not F["Parent"]) and (j and j["Character"]) then
              local Y = j["Character"]
              F = Y:FindFirstChild("HumanoidRootPart")
                or Y:FindFirstChild("Head")
                or Y:FindFirstChild("UpperTorso")
                or Y:FindFirstChild("Torso")
                or Y["PrimaryPart"]
              u["root"] = F
            end
            if u["wantShow"] and (F and F["Parent"]) then
              local j = F["Position"]
              if ((j - g)):Dot(J) > 0.1 then
                local F, d = A:WorldToViewportPoint(Vector3["new"](j["X"], j["Y"] + 4.8, j["Z"]))
                if d and F["Z"] > 0.1 then
                  local j = math["floor"](F["X"] + 0.5)
                  local d = math["floor"](F["Y"] + 0.5)
                  local e = y and 2 or 1
                  if not u["_lastSx"] or math["abs"](u["_lastSx"] - j) >= e or math["abs"](u["_lastSy"] - d) >= e then
                    u["_lastSx"] = j
                    u["_lastSy"] = d
                    Y["Position"] = UDim2["fromOffset"](j, d)
                  end
                  if not Y["Visible"] then
                    Y["Visible"] = true
                  end
                elseif Y["Visible"] then
                  Y["Visible"] = false
                end
              elseif Y["Visible"] then
                Y["Visible"] = false
              end
            elseif Y["Visible"] then
              Y["Visible"] = false
            end
          end
        end
      end
    end)
    A:BindToRenderStep("fAst_StretchedRes_Final", Enum["RenderPriority"]["Last"]["Value"], function()
      local j = workspace["CurrentCamera"]
      if not j then
        return
      end
      local u = (j["CameraType"] == Enum["CameraType"]["Custom"])
      local Y = (I["StretchedRes"] == true) and u
      local F = (I["WideCamera"] == true) and math["clamp"](tonumber(I["CameraFov"]) or 95, 70, 150) or 70
      local d = (F > 120.5) and u
      if Y or d then
        local u = Y and math["clamp"](tonumber(I["StretchRatio"]) or 0.75, 0.5, 0.95) or 1
        local e = d and (math["tan"](math["rad"](F * 0.5)) / 1.7320508) or 1
        local S = e
        local f = e * u
        local y = j["CFrame"]
        local V = y["Position"]
        local o = y["LookVector"]
        local A = y["RightVector"]
        if A["Magnitude"] > 0 and o["Magnitude"] > 0 then
          local u = A["Unit"]
          local Y = o["Unit"]
          local F = (u:Cross(Y))["Unit"]
          j["CFrame"] = CFrame["fromMatrix"](V, u, F, -Y) * CFrame["new"](0, 0, 0, S, 0, 0, 0, f, 0, 0, 0, 1)
        end
      end
    end)
  end
  local function lg()
    local j = workspace["CurrentCamera"]
    if not j or j["CameraType"] ~= Enum["CameraType"]["Custom"] then
      return
    end
    if I["StretchedRes"] == true or (I["WideCamera"] == true and (tonumber(I["CameraFov"]) or 95) > 120.5) then
      F()
    end
  end
  A:BindToRenderStep("fAst_StretchedRes_Pre", Enum["RenderPriority"]["Camera"]["Value"] - 1, lg)
  _G["_fAstAdapterRestoreStretch"] = F
  do
    (function()
      local j = nil
      local u = nil
      local function Y(Y)
        if j == Y then
          return
        end
        if u then
          pcall(function()
            u:Disconnect()
          end)
          u = nil
        end
        j = Y
        if Y then
          u = (Y:GetPropertyChangedSignal("CameraType")):Connect(function()
            if I["StretchedRes"] == true then
              F()
            end
          end)
          table["insert"](c, u)
        end
      end
      Y(workspace["CurrentCamera"])
      table["insert"](
        c,
        (workspace:GetPropertyChangedSignal("CurrentCamera")):Connect(function()
          Y(workspace["CurrentCamera"])
        end)
      )
    end)()
  end
  (function()
    local j = "fAst_MoveTech_RenderStep"
    local u = "fAst_Spin360_RenderStep"
    local Y = false
    local F = 0
    local d = false
    local e = 0
    local S = 0
    local f = 24
    local y = 12
    local V = 14
    local function g()
      local j = N["Character"]
      if not j then
        return nil, nil, nil
      end
      local u = j:FindFirstChildOfClass("Humanoid")
      local Y = j:FindFirstChild("HumanoidRootPart")
      if not u or not Y or u["Health"] <= 0 then
        return nil, nil, nil
      end
      return j, u, Y
    end
    local U = 0
    local function n(j, u, Y)
      if Zg or Y["Anchored"] or u["Sit"] or u["PlatformStand"] then
        return true
      end
      if R:HasTag(Y, "doing action") then
        return true
      end
      if
        j:GetAttribute("overridelookscript")
        or j:GetAttribute("Immobile")
        or j:GetAttribute("IsStunned")
        or j:GetAttribute("Knocked")
        or j:GetAttribute("Chained")
        or j:GetAttribute("isvaulting") == true
        or j:GetAttribute("IsVaulting") == true
        or j:GetAttribute("DroppingPallet") == true
      then
        return true
      end
      local F = j:FindFirstChild("CheckInterractable")
      if
        F
        and (
          F:GetAttribute("isVaulting") == true
          or F:GetAttribute("isvaulting") == true
          or F:GetAttribute("isSliding") == true
          or F:GetAttribute("isDropping") == true
          or F:GetAttribute("isDroppingPallet") == true
          or F:GetAttribute("action") == true
        )
      then
        return true
      end
      return false
    end
    local function Z()
      local j, u = g()
      if j and (u and not j:GetAttribute("IsStunned")) then
        u["AutoRotate"] = true
      end
    end
    local function D(j)
      local u = (j == true) and (I["Moonwalk"] == true)
      if Y == u then
        return
      end
      Y = u
      if Y and d then
        d = false
        local j, u = g()
        if u then
          pcall(function()
            u:Move(Vector3["zero"], false)
          end)
        end
        pcall(function()
          N:Move(Vector3["zero"], false)
        end)
      end
      if not Y then
        F = 0
        Z()
      end
    end
    local function s()
      if not I["Moonwalk"] then
        return
      end
      D(not Y)
    end
    local function L(j)
      local u = (j == true) and (I["Spin360"] == true)
      if d == u then
        return
      end
      d = u
      S = 0
      if d then
        if Y then
          Y = false
          F = 0
        end
        local j, u, d = g()
        if d then
          local j = d["CFrame"]["LookVector"]
          if not t(N) then
            local u = d["Position"]
            local Y, F = nil, 22
            for j, d in ipairs(o:GetPlayers()) do
              if d ~= N and t(d) then
                local j = d["Character"]
                local e = j and (j:FindFirstChild("HumanoidRootPart") or j["PrimaryPart"])
                if e and math["abs"](e["Position"]["Y"] - u["Y"]) <= 8 then
                  local j = (Vector3["new"](e["Position"]["X"] - u["X"], 0, e["Position"]["Z"] - u["Z"]))["Magnitude"]
                  if j < F then
                    F = j
                    Y = e
                  end
                end
              end
            end
            if Y then
              local F = Vector3["new"](u["X"] - Y["Position"]["X"], 0, u["Z"] - Y["Position"]["Z"])
              if F["Magnitude"] > 0.1 then
                j = F["Unit"]
              end
            end
          end
          e = math["atan2"](j["Z"], j["X"])
        end
      else
        Z()
      end
    end
    local function h()
      if not I["Spin360"] then
        return
      end
      L(not d)
    end
    pcall(function()
      A:UnbindFromRenderStep(u)
    end)
    A:BindToRenderStep(u, Enum["RenderPriority"]["Camera"]["Value"] + 3, function(j)
      if _G["_fAstScriptRunId"] ~= G then
        pcall(function()
          A:UnbindFromRenderStep(u)
        end)
        return
      end
      if not (I["Spin360"] and d) then
        return
      end
      local Y, F, f = g()
      if not Y or n(Y, F, f) then
        d = false
        S = 0
        Z()
        return
      end
      local y = math["clamp"](type(j) == "number" and j or 0.016666666666666666, 0.001, 0.05)
      local V = math["clamp"](tonumber(I["Spin360Speed"]) or 8, 4, 16)
      local K = V * y
      S = S + K
      if S >= (math["pi"] * 2) then
        d = false
        S = 0
        Z()
        return
      end
      e = (e + K) % (math["pi"] * 2)
      local J = Vector3["new"](math["cos"](e), 0, math["sin"](e))
      local U = J
      local R = f["Position"]
      if not t(N) then
        local j, u = nil, 18
        for Y, F in ipairs(o:GetPlayers()) do
          if F ~= N and t(F) then
            local Y = F["Character"]
            local d = Y and (Y:FindFirstChild("HumanoidRootPart") or Y["PrimaryPart"])
            if d and math["abs"](d["Position"]["Y"] - R["Y"]) <= 8 then
              local Y = (Vector3["new"](d["Position"]["X"] - R["X"], 0, d["Position"]["Z"] - R["Z"]))["Magnitude"]
              if Y < u then
                u = Y
                j = d
              end
            end
          end
        end
        if j then
          local Y = Vector3["new"](R["X"] - j["Position"]["X"], 0, R["Z"] - j["Position"]["Z"])
          if Y["Magnitude"] > 0.1 then
            local j = math["clamp"]((18 - u) / 14, 0.22, 0.45)
            local F = J + Y["Unit"] * j
            if F["Magnitude"] > 0.05 then
              U = F["Unit"]
            end
          end
        end
      end
      local c = math["clamp"](F["WalkSpeed"], 12, 26)
      F["AutoRotate"] = false
      f["CFrame"] = CFrame["lookAt"](R, R + J)
      local D = f["AssemblyLinearVelocity"]
      f["AssemblyLinearVelocity"] = Vector3["new"](U["X"] * c, D["Y"], U["Z"] * c)
      F:Move(U, false)
      pcall(function()
        N:Move(U, false)
      end)
    end)
    pcall(function()
      A:UnbindFromRenderStep(j)
    end)
    local W = 0
    local v = RaycastParams["new"]()
    v["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
    v["IgnoreWater"] = true
    A:BindToRenderStep(j, Enum["RenderPriority"]["Character"]["Value"] - 1, function(u)
      if _G["_fAstScriptRunId"] ~= G then
        pcall(function()
          A:UnbindFromRenderStep(j)
        end)
        return
      end
      if not (I["Moonwalk"] and Y) then
        W = 0
        return
      end
      local d, e, S = g()
      if not d or n(d, e, S) then
        return
      end
      local o = e["MoveDirection"]
      local K = Vector3["new"](o["X"], 0, o["Z"])
      if K["Magnitude"] < 0.05 then
        return
      end
      if e["AutoRotate"] then
        e["AutoRotate"] = false
      end
      local J = S["Position"]
      local U = K["Unit"]
      local Z = -U
      local R = CFrame["lookAt"](J, J + Z)
      if y > 0 then
        F = F + u * V
        R = R * CFrame["Angles"](0, math["rad"](y) * math["sin"](F), 0)
      end
      local N = 1 - math["exp"](-f * u)
      S["CFrame"] = CFrame["new"](J) * S["CFrame"]["Rotation"]:Lerp(R["Rotation"], N)
    end)
    local E = false
    local X = false
    local O = 0
    local q = nil
    local b = nil
    local k = nil
    local m = nil
    local z = {}
    local l = nil
    local r = nil
    local w = nil
    pcall(function()
      local j = J:FindFirstChild("Remotes")
      local u = j and j:FindFirstChild("Mechanics")
      l = u and u:FindFirstChild("PushRemote")
      local Y = J:FindFirstChild("Modules")
      local F = Y and Y:FindFirstChild("NetPack")
      if F then
        r = require(F)
      end
      local d = Y and Y:FindFirstChild("NetConfig")
      if d then
        w = require(d)
      end
    end)
    local Q = "38760"
    if type(getfflag) == "function" then
      local j, u = pcall(getfflag, "PhysicsSenderMaxBandwidthBps")
      if j and (u and (tostring(u) ~= "" and (tostring(u) ~= "1" and tostring(u) ~= "0"))) then
        Q = tostring(u)
      end
    end
    local p = 0.44
    local H = 0.54
    local T = 0.62
    local C = 0.08
    local i = 0.08
    local jF = 16
    local BF = 36
    local PF = Color3["fromRGB"](0, 185, 255)
    local MF = Color3["fromRGB"](135, 240, 255)
    local uF = 0
    local YF = 0
    local function FF(j)
      if _G["_fAstInvisActive"] == true or _G["_fAstInvisSyncing"] == true then
        return
      end
      if not (j and (j["Parent"] and (l and r))) then
        return
      end
      pcall(function()
        local u = j["Position"]
        local Y = r["lookToYaw"](j["CFrame"]["LookVector"])
        l:FireServer(r["encodePush"](workspace:GetServerTimeNow(), u, Y))
      end)
    end
    local dF = 0
    local eF = false
    local function SF(j, u)
      local Y = math["huge"]
      local F = math["huge"]
      local d = math["huge"]
      local e = nil
      local S = false
      local f = os["clock"]()
      local y = (f - dF) >= 0.05
      local V = false
      for f, o in ipairs(o:GetPlayers()) do
        if o ~= N and t(o) then
          local f = o["Character"]
          local A = f and f:FindFirstChild("HumanoidRootPart")
          if A then
            local o = A["Position"]
            local K = A["AssemblyLinearVelocity"]
            local g = o + Vector3["new"](K["X"], 0, K["Z"]) * 0.35
            local J = ((o - j))["Magnitude"]
            if J < Y then
              Y = J
              e = o
            end
            local U = u and ((o - u))["Magnitude"] or J
            if U < F then
              F = U
            end
            local n = u and ((g - u))["Magnitude"] or J
            if n < d then
              d = n
            end
            if math["min"](J, U) <= 24 then
              local j = (tostring(f:GetAttribute("ActionState") or "")):lower()
              if
                f:GetAttribute("Attacking") == true
                or f:GetAttribute("IsAttacking") == true
                or f:GetAttribute("Lunging") == true
                or f:GetAttribute("isLunging") == true
                or f:GetAttribute("Swinging") == true
                or f:GetAttribute("ChainsawRushActive") == true
                or j:find("attack")
                or j:find("lunge")
                or j:find("swing")
              then
                S = true
              elseif y then
                local j = f:FindFirstChildOfClass("Humanoid")
                local u = j and j:FindFirstChildOfClass("Animator")
                if u then
                  for j, u in ipairs(u:GetPlayingAnimationTracks()) do
                    local Y = ((u["Animation"] and u["Animation"]["Name"] or u["Name"] or "")):lower()
                    if Y:find("attack") or Y:find("lunge") or Y:find("swing") or Y:find("slash") then
                      V = true
                      break
                    end
                  end
                end
              end
            end
          end
        end
      end
      if y then
        dF = f
        eF = V
      end
      if eF then
        S = true
      end
      return Y, F, d, S, e
    end
    local function fF()
      table["clear"](z)
      m = nil
      if k then
        pcall(function()
          k:Destroy()
        end)
        k = nil
      end
    end
    local function yF(j, u)
      local Y = nil
      if j:IsA("MeshPart") then
        local u = j["Archivable"]
        j["Archivable"] = true
        local F, d = pcall(function()
          return j:Clone()
        end)
        j["Archivable"] = u
        if F and d then
          for j, u in ipairs(d:GetChildren()) do
            if not u:IsA("SpecialMesh") then
              u:Destroy()
            end
          end
          Y = d
        end
      end
      if not Y then
        Y = Instance["new"]("Part")
        Y["Name"] = j["Name"]
        Y["Size"] = j["Size"]
        local u = j:FindFirstChildOfClass("SpecialMesh")
        if u then
          local j = Instance["new"]("SpecialMesh")
          j["MeshType"] = u["MeshType"]
          j["MeshId"] = u["MeshId"]
          j["Scale"] = u["Scale"]
          j["Offset"] = u["Offset"]
          j["TextureId"] = ""
          j["Parent"] = Y
        end
      end
      Y["Anchored"] = true
      Y["CanCollide"] = false
      Y["CanQuery"] = false
      Y["CanTouch"] = false
      Y["CastShadow"] = false
      Y["Massless"] = true
      Y["Material"] = Enum["Material"]["SmoothPlastic"]
      Y["Color"] = PF
      Y["Transparency"] = 0.52
      if Y:IsA("MeshPart") then
        Y["TextureID"] = ""
      end
      Y["CFrame"] = j["CFrame"]
      Y["Parent"] = u
      return Y
    end
    local function VF()
      if k and k["Parent"] ~= nil then
        k["Parent"] = nil
      end
    end
    local function oF(j)
      if not j then
        fF()
        return false
      end
      if k and (m == j and #z > 0) then
        if k["Parent"] ~= workspace then
          k["Parent"] = workspace
          local j = k:FindFirstChildOfClass("Highlight")
          if j then
            j["Enabled"] = false
            j["Adornee"] = k
            j["Enabled"] = true
          end
          for j, u in ipairs(z) do
            if u["live"] and (u["live"]["Parent"] and u["clone"]) then
              u["frozenCF"] = u["live"]["CFrame"]
              u["clone"]["CFrame"] = u["frozenCF"]
            end
          end
        end
        return true
      end
      fF()
      m = j
      local u = Instance["new"]("Model")
      u["Name"] = "fAst_FakeLag_ShadowClone"
      for j, Y in ipairs(j:GetChildren()) do
        if Y:IsA("BasePart") and (Y["Name"] ~= "HumanoidRootPart" and Y["Transparency"] < 0.95) then
          local j = yF(Y, u)
          table["insert"](z, { ["live"] = Y, ["clone"] = j, ["frozenCF"] = Y["CFrame"] })
        elseif Y:IsA("Accessory") then
          local j = Y:FindFirstChild("Handle")
          if j and (j:IsA("BasePart") and j["Transparency"] < 0.95) then
            local Y = yF(j, u)
            table["insert"](z, { ["live"] = j, ["clone"] = Y, ["frozenCF"] = j["CFrame"] })
          end
        end
      end
      local Y = Instance["new"]("Highlight")
      Y["Adornee"] = u
      Y["FillColor"] = PF
      Y["FillTransparency"] = 0.65
      Y["OutlineColor"] = MF
      Y["OutlineTransparency"] = 0.15
      Y["DepthMode"] = Enum["HighlightDepthMode"]["Occluded"]
      Y["Parent"] = u
      u["Parent"] = workspace
      k = u
      return true
    end
    local function AF()
      for j, u in ipairs(z) do
        if u["live"] and (u["live"]["Parent"] and (u["clone"] and u["clone"]["Parent"])) then
          u["frozenCF"] = u["live"]["CFrame"]
          u["clone"]["CFrame"] = u["frozenCF"]
        end
      end
    end
    local function KF(j)
      local u = 1 - math["exp"](-BF * j)
      for j, Y in ipairs(z) do
        if Y["live"] and (Y["live"]["Parent"] and (Y["clone"] and Y["clone"]["Parent"])) then
          Y["frozenCF"] = Y["frozenCF"]:Lerp(Y["live"]["CFrame"], u)
          Y["clone"]["CFrame"] = Y["frozenCF"]
        end
      end
    end
    local function gF(j, u, Y, F)
      local d = (_G["_fAstInvisActive"] == true or _G["_fAstInvisSyncing"] == true)
      if X == j then
        _G["_fAstFakeLagChoking"] = j
        if w and not d then
          w["CLIENT_PUSH"] = not j
        end
        if j and (not d and (Y and type(sethiddenproperty) == "function")) then
          pcall(sethiddenproperty, Y, "NetworkIsSleeping", true)
        end
        return
      end
      X = j
      _G["_fAstFakeLagChoking"] = j
      if w and not d then
        w["CLIENT_PUSH"] = not j
      end
      if type(setfflag) == "function" then
        pcall(setfflag, "PhysicsSenderMaxBandwidthBps", j and "1" or Q)
      end
      if Y and type(sethiddenproperty) == "function" then
        pcall(sethiddenproperty, Y, "NetworkIsSleeping", j)
      end
      if j then
        q = Y and Y["Position"] or nil
        _G["_fAstFakeLagFrozenPos"] = q
        if F and F["Magnitude"] > 0.05 then
          b = (Vector3["new"](F["X"], 0, F["Z"]))["Unit"]
        else
          b = nil
        end
        if u and (E and I["FakeLag"]) then
          if oF(u) then
            AF()
          end
        end
      else
        q = nil
        _G["_fAstFakeLagFrozenPos"] = nil
        b = nil
        FF(Y)
      end
    end
    local function JF(j)
      local u = (j == true) and (I["FakeLag"] == true)
      if u and (_G["_fAstInvisActive"] == true or _G["_fAstInvisSyncing"] == true) then
        return
      end
      if E == u then
        return
      end
      E = u
      O = 0
      uF = 0
      U = 0
      if E then
        if type(_G["_fAstEnsureSpearNcHook"]) == "function" then
          pcall(_G["_fAstEnsureSpearNcHook"])
        end
      else
        local j, B, P = g()
        gF(false, j, P)
        fF()
      end
    end
    local function UF()
      if not I["FakeLag"] then
        return
      end
      JF(not E)
    end
    local nF = A["Heartbeat"]:Connect(function(j)
      if _G["_fAstScriptRunId"] ~= G then
        return
      end
      if not (I["FakeLag"] and E) or _G["_fAstInvisActive"] == true or _G["_fAstInvisSyncing"] == true then
        if E and (_G["_fAstInvisActive"] == true or _G["_fAstInvisSyncing"] == true) then
          E = false
        end
        if X or k then
          local j, B, P = g()
          gF(false, j, P)
          fF()
        end
        return
      end
      local u, Y, F = g()
      if not u then
        gF(false, nil, nil)
        fF()
        return
      end
      if Zg then
        gF(false, u, F)
        oF(u)
        KF(j)
        O = 0
        return
      end
      if n(u, Y, F) or os["clock"]() < U or Y["MoveDirection"]["Magnitude"] < 0.05 then
        if n(u, Y, F) then
          U = math["max"](U, os["clock"]() + 0.45)
        end
        gF(false, u, F)
        VF()
        O = 0
        return
      end
      oF(u)
      O = O + j
      local d = F["Position"]
      local e = Vector3["new"](Y["MoveDirection"]["X"], 0, Y["MoveDirection"]["Z"])
      local S = e["Magnitude"] > 0.05 and e["Unit"] or nil
      local f, y, V, o, A = SF(d, q)
      local K = os["clock"]()
      local J = false
      if A and (S and f <= 9.5) then
        local j = Vector3["new"](d["X"] - A["X"], 0, d["Z"] - A["Z"])
        if j["Magnitude"] > 0.1 then
          local u = j["Unit"]:Dot(S)
          if u > 0.65 then
            J = true
          end
        end
      end
      local Z = (f <= 22) and p or ((f <= 38) and H or T)
      local R = (f <= 22) and C or i
      if X then
        local j = q and ((d - q))["Magnitude"] or 0
        local e = false
        local f = 0
        if j >= jF then
          e = true
        elseif J then
          e = true
          f = 0.06
        elseif o and ((y <= 16.5 or V <= 15) and j >= 2) then
          e = true
          f = 0.1
        elseif (y <= 12.5 or V <= 11) and j >= 3 then
          e = true
          f = 0.08
        elseif O >= 0.22 and (j >= 3.5 and (b and (S and b:Dot(S) < 0.4))) then
          e = true
          f = 0.05
        end
        if e or O >= Z then
          O = 0
          if f > 0 then
            uF = math["max"](uF, K + f)
          end
          gF(false, u, F)
          YF = K
        else
          gF(true, u, F, Y["MoveDirection"])
        end
      else
        if (K - YF) >= 0.04 then
          FF(F)
          YF = K
        end
        local d = J or (K < uF)
        if not d and O >= R then
          O = 0
          gF(true, u, F, Y["MoveDirection"])
        else
          KF(j)
        end
      end
    end)
    table["insert"](c, nF)
    do
      local j = nil
      local u = false
      local Y = {}
      local F = 1
      local d = 0.14
      local e = nil
      local S = nil
      local f = nil
      local function y()
        local j = J:FindFirstChild("Remotes")
        local u = j and j:FindFirstChild("EmoteHandler")
        local Y = j and j:FindFirstChild("Shop")
        local F = Y and Y:FindFirstChild("GetEquippedEmotes")
        return u, F
      end
      local function V()
        local j = {}
        local u = {}
        local function d(Y)
          if type(Y) == "string" then
            local F = Y:gsub("^%s*(.-)%s*$", "%1")
            if F ~= "" and (F ~= "None" and (F ~= "Empty" and (F ~= "Unknown Emote" and not u[F]))) then
              u[F] = true
              table["insert"](j, F)
            end
          end
        end
        local e, f = y()
        if f and f:IsA("RemoteFunction") then
          local j, u = pcall(function()
            return f:InvokeServer()
          end)
          if j and type(u) == "table" then
            local j = {}
            for u in pairs(u) do
              table["insert"](j, u)
            end
            table["sort"](j, function(j, B)
              local P, M = tonumber(j), tonumber(B)
              if P and M then
                return P < M
              end
              return tostring(j) < tostring(B)
            end)
            for j, B in ipairs(j) do
              d(u[B])
            end
          end
        end
        if #j == 0 then
          pcall(function()
            local j = N:FindFirstChild("PlayerGui")
            local u = j and j:FindFirstChild("Emotes")
            if u then
              for j, Y in ipairs({ "EmoteWheel", "EmoteWheelvip" }) do
                local F = u:FindFirstChild(Y)
                if F then
                  for j, u in ipairs(F:GetChildren()) do
                    if u:IsA("ImageButton") then
                      local j = u:FindFirstChild("title")
                      if j and j:IsA("TextLabel") then
                        d(j["Text"])
                      end
                    end
                  end
                end
              end
            end
          end)
        end
        Y = j
        if F > #Y then
          F = 1
        end
        if S and S["Parent"] then
          if #Y > 0 then
            S["Text"] = string["format"]("%s (%d/%d)", Y[F], F, #Y)
          else
            S["Text"] = "No Emotes Equipped"
          end
        end
      end
      local function o()
        if f and f["Parent"] then
          local j = tostring(I["EmoteSpamKey"] or "G")
          if u then
            f["Text"] = "⏹ SPAMMING [" .. (j .. "]")
            f["BackgroundColor3"] = Color3["fromRGB"](220, 55, 75)
          else
            f["Text"] = "▶ SPAM EMOTE [" .. (j .. "]")
            f["BackgroundColor3"] = Color3["fromRGB"](16, 130, 195)
          end
        end
      end
      local function A(j)
        u = false
        if e then
          pcall(task["cancel"], e)
          e = nil
        end
        if j then
          local j = y()
          if j and j:IsA("RemoteEvent") then
            pcall(function()
              j:FireServer("StopEmote")
            end)
          end
        end
        o()
      end
      local function g()
        if #Y == 0 then
          V()
        end
        if #Y == 0 then
          return
        end
        A(false)
        u = true
        o()
        e = task["spawn"](function()
          while u and _G["_fAstScriptRunId"] == G do
            local j = y()
            local e = N["Character"]
            local S = e and e:FindFirstChildOfClass("Humanoid")
            local f = e and e:FindFirstChild("HumanoidRootPart")
            local V = j
              and (
                j:IsA("RemoteEvent")
                and (
                  e
                  and (
                    S
                    and (
                      f
                      and (
                        (S["MaxHealth"] <= 0 or (S["Health"] / S["MaxHealth"]) >= 0.5)
                        and (e:GetAttribute("IsHooked") ~= true and not R:HasTag(f, "doing action"))
                      )
                    )
                  )
                )
              )
            local o = Y[F]
            if V and o then
              pcall(function()
                j:FireServer("StopEmote")
              end)
              task["wait"](0.03)
              if not u then
                break
              end
              pcall(function()
                j:FireServer(o)
              end)
            end
            task["wait"](d)
          end
        end)
      end
      local function U()
        local e = x()
        if not e then
          return nil
        end
        local y = e:FindFirstChild("fAst_EmoteSpamGui")
        if y then
          pcall(function()
            y:Destroy()
          end)
        end
        local o = Instance["new"]("ScreenGui")
        o["Name"] = "fAst_EmoteSpamGui"
        o["ResetOnSpawn"] = false
        o["IgnoreGuiInset"] = true
        o["DisplayOrder"] = 990
        o["Enabled"] = (I["EmoteSpamUI"] == true)
        o["Parent"] = e
        local J = a()
        local U = Instance["new"]("Frame")
        U["Size"] = UDim2["new"](0, 236, 0, 128)
        U["Position"] = J and UDim2["new"](0.5, -92, 0.03, 0) or UDim2["new"](1, -256, 0.5, -64)
        U["BackgroundColor3"] = Color3["fromRGB"](11, 20, 36)
        U["BackgroundTransparency"] = 0.14
        U["BorderSizePixel"] = 0
        U["Active"] = true
        U["ClipsDescendants"] = true
        U["Parent"] = o
        if J then
          local j = Instance["new"]("UIScale")
          j["Scale"] = 0.78
          j["Parent"] = U
        end
        local n = Instance["new"]("UICorner")
        n["CornerRadius"] = UDim["new"](0, 12)
        n["Parent"] = U
        local Z = Instance["new"]("UIStroke")
        Z["Color"] = Color3["fromRGB"](56, 189, 248)
        Z["Thickness"] = 1.4
        Z["Transparency"] = 0.35
        Z["Parent"] = U
        local R = Instance["new"]("Frame")
        R["Size"] = UDim2["new"](1, 0, 0, 28)
        R["BackgroundColor3"] = Color3["fromRGB"](18, 34, 62)
        R["BorderSizePixel"] = 0
        R["Parent"] = U
        local N = Instance["new"]("UICorner")
        N["CornerRadius"] = UDim["new"](0, 12)
        N["Parent"] = R
        local G = Instance["new"]("TextLabel")
        G["Size"] = UDim2["new"](1, -82, 1, 0)
        G["Position"] = UDim2["new"](0, 10, 0, 0)
        G["BackgroundTransparency"] = 1
        G["Font"] = Enum["Font"]["GothamBold"]
        G["TextSize"] = 12
        G["TextColor3"] = Color3["fromRGB"](224, 244, 255)
        G["TextXAlignment"] = Enum["TextXAlignment"]["Left"]
        G["Text"] = "💃 EMOTE SPAMMER"
        G["Parent"] = R
        local D = false
        local s = Instance["new"]("TextButton")
        s["Size"] = UDim2["new"](0, 22, 0, 22)
        s["Position"] = UDim2["new"](1, -78, 0.5, -11)
        s["BackgroundColor3"] = Color3["fromRGB"](26, 48, 84)
        s["Font"] = Enum["Font"]["GothamBold"]
        s["TextSize"] = 12
        s["TextColor3"] = Color3["fromRGB"](185, 230, 255)
        s["Text"] = "-"
        s["AutoButtonColor"] = true
        s["Parent"] = R
        local L = Instance["new"]("UICorner")
        L["CornerRadius"] = UDim["new"](0, 6)
        L["Parent"] = s
        s["Activated"]:Connect(function()
          D = not D
          s["Text"] = D and "+" or "-"
          U["Size"] = D and UDim2["new"](0, 236, 0, 28) or UDim2["new"](0, 236, 0, 128)
        end)
        local h = Instance["new"]("TextButton")
        h["Size"] = UDim2["new"](0, 24, 0, 22)
        h["Position"] = UDim2["new"](1, -52, 0.5, -11)
        h["BackgroundColor3"] = Color3["fromRGB"](30, 58, 100)
        h["Font"] = Enum["Font"]["GothamBold"]
        h["TextSize"] = 11
        h["TextColor3"] = Color3["fromRGB"](185, 230, 255)
        h["Text"] = "R"
        h["AutoButtonColor"] = true
        h["Parent"] = R
        local W = Instance["new"]("UICorner")
        W["CornerRadius"] = UDim["new"](0, 6)
        W["Parent"] = h
        h["Activated"]:Connect(function()
          task["spawn"](V)
        end)
        local v = Instance["new"]("TextButton")
        v["Size"] = UDim2["new"](0, 22, 0, 22)
        v["Position"] = UDim2["new"](1, -26, 0.5, -11)
        v["BackgroundColor3"] = Color3["fromRGB"](145, 38, 56)
        v["Font"] = Enum["Font"]["GothamBold"]
        v["TextSize"] = 11
        v["TextColor3"] = Color3["fromRGB"](255, 235, 240)
        v["Text"] = "X"
        v["Parent"] = R
        local E = Instance["new"]("UICorner")
        E["CornerRadius"] = UDim["new"](0, 6)
        E["Parent"] = v
        v["Activated"]:Connect(function()
          I["EmoteSpamUI"] = false
          A(true)
          o["Enabled"] = false
        end)
        local X, O, q = false, nil, nil
        R["InputBegan"]:Connect(function(j)
          if
            j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
            or j["UserInputType"] == Enum["UserInputType"]["Touch"]
          then
            X = true
            O = j["Position"]
            q = U["Position"]
          end
        end)
        table["insert"](
          c,
          K["InputChanged"]:Connect(function(j)
            if
              X
              and (
                j["UserInputType"] == Enum["UserInputType"]["MouseMovement"]
                or j["UserInputType"] == Enum["UserInputType"]["Touch"]
              )
            then
              local u = j["Position"] - O
              U["Position"] =
                UDim2["new"](q["X"]["Scale"], q["X"]["Offset"] + u["X"], q["Y"]["Scale"], q["Y"]["Offset"] + u["Y"])
            end
          end)
        )
        table["insert"](
          c,
          K["InputEnded"]:Connect(function(j)
            if
              j["UserInputType"] == Enum["UserInputType"]["MouseButton1"]
              or j["UserInputType"] == Enum["UserInputType"]["Touch"]
            then
              X = false
            end
          end)
        )
        local b = Instance["new"]("Frame")
        b["Size"] = UDim2["new"](1, -16, 0, 28)
        b["Position"] = UDim2["new"](0, 8, 0, 35)
        b["BackgroundColor3"] = Color3["fromRGB"](18, 30, 52)
        b["BorderSizePixel"] = 0
        b["Parent"] = U
        local k = Instance["new"]("UICorner")
        k["CornerRadius"] = UDim["new"](0, 8)
        k["Parent"] = b
        local m = Instance["new"]("TextButton")
        m["Size"] = UDim2["new"](0, 28, 1, 0)
        m["BackgroundTransparency"] = 1
        m["Font"] = Enum["Font"]["GothamBold"]
        m["TextSize"] = 13
        m["TextColor3"] = Color3["fromRGB"](125, 211, 252)
        m["Text"] = "◀"
        m["Parent"] = b
        local t = Instance["new"]("TextButton")
        t["Size"] = UDim2["new"](0, 28, 1, 0)
        t["Position"] = UDim2["new"](1, -28, 0, 0)
        t["BackgroundTransparency"] = 1
        t["Font"] = Enum["Font"]["GothamBold"]
        t["TextSize"] = 13
        t["TextColor3"] = Color3["fromRGB"](125, 211, 252)
        t["Text"] = "▶"
        t["Parent"] = b
        S = Instance["new"]("TextLabel")
        S["Size"] = UDim2["new"](1, -60, 1, 0)
        S["Position"] = UDim2["new"](0, 30, 0, 0)
        S["BackgroundTransparency"] = 1
        S["Font"] = Enum["Font"]["GothamSemibold"]
        S["TextSize"] = 11
        S["TextColor3"] = Color3["fromRGB"](240, 248, 255)
        S["TextTruncate"] = Enum["TextTruncate"]["AtEnd"]
        S["Text"] = "Loading..."
        S["Parent"] = b
        local function z(j)
          if #Y == 0 then
            task["spawn"](V)
            return
          end
          F = (((F - 1) + j) % #Y) + 1
          S["Text"] = string["format"]("%s (%d/%d)", Y[F], F, #Y)
        end
        m["Activated"]:Connect(function()
          z(-1)
        end)
        t["Activated"]:Connect(function()
          z(1)
        end)
        local l = Instance["new"]("Frame")
        l["Size"] = UDim2["new"](1, -16, 0, 20)
        l["Position"] = UDim2["new"](0, 8, 0, 68)
        l["BackgroundTransparency"] = 1
        l["Parent"] = U
        local r = {}
        local w = {
          { ["label"] = "Fast 0.08s", ["val"] = 0.08 },
          { ["label"] = "Med 0.14s", ["val"] = 0.14 },
          { ["label"] = "Slow 0.25s", ["val"] = 0.25 },
        }
        local function Q()
          for j, u in ipairs(r) do
            local Y = math["abs"](d - u["val"]) < 0.005
            u["btn"]["BackgroundColor3"] = Y and Color3["fromRGB"](20, 125, 190) or Color3["fromRGB"](22, 36, 62)
            u["btn"]["TextColor3"] = Y and Color3["fromRGB"](255, 255, 255) or Color3["fromRGB"](160, 190, 220)
          end
        end
        for j, u in ipairs(w) do
          local Y = Instance["new"]("TextButton")
          Y["Size"] = UDim2["new"](0.33333333333333331, -4, 1, 0)
          Y["Position"] = UDim2["new"]((j - 1) / 3, (j - 1) * 2, 0, 0)
          Y["Font"] = Enum["Font"]["GothamSemibold"]
          Y["TextSize"] = 10
          Y["Text"] = u["label"]
          Y["BorderSizePixel"] = 0
          Y["Parent"] = l
          local F = Instance["new"]("UICorner")
          F["CornerRadius"] = UDim["new"](0, 6)
          F["Parent"] = Y
          table["insert"](r, { ["btn"] = Y, ["val"] = u["val"] })
          Y["Activated"]:Connect(function()
            d = u["val"]
            Q()
          end)
        end
        Q()
        f = Instance["new"]("TextButton")
        f["Size"] = UDim2["new"](1, -16, 0, 28)
        f["Position"] = UDim2["new"](0, 8, 0, 93)
        f["BackgroundColor3"] = Color3["fromRGB"](16, 130, 195)
        f["Font"] = Enum["Font"]["GothamBlack"]
        f["TextSize"] = 12
        f["TextColor3"] = Color3["fromRGB"](255, 255, 255)
        f["Text"] = "▶ SPAM EMOTE [" .. (tostring(I["EmoteSpamKey"] or "G") .. "]")
        f["BorderSizePixel"] = 0
        f["Parent"] = U
        local p = Instance["new"]("UICorner")
        p["CornerRadius"] = UDim["new"](0, 8)
        p["Parent"] = f
        f["Activated"]:Connect(function()
          if u then
            A(true)
          else
            g()
          end
        end)
        j = o
        return o
      end
      _G["_fAstOnGameEmotePicked"] = function(j)
        if type(j) ~= "string" then
          return
        end
        local u = j:gsub("^%s*(.-)%s*$", "%1")
        if u == "" or u == "StopEmote" or u == "Unknown Emote" then
          return
        end
        local d = nil
        for j, B in ipairs(Y) do
          if B == u then
            d = j
            break
          end
        end
        if not d then
          table["insert"](Y, u)
          d = #Y
        end
        F = d
        if S and S["Parent"] then
          S["Text"] = string["format"]("%s (%d/%d)", Y[F], F, #Y)
        end
      end
      _G["_fAstToggleEmoteSpam"] = function()
        if u then
          A(true)
        else
          g()
        end
      end
      _G["_fAstRefreshEmoteSpamKeyLabel"] = o
      local n = false
      table["insert"](
        c,
        K["InputBegan"]:Connect(function(j, u)
          if _G["_fAstScriptRunId"] ~= G or not I["EmoteSpamUI"] then
            return
          end
          if K:GetFocusedTextBox() then
            return
          end
          if not u then
            local u = I["EmoteSpamKey"] or "G"
            local Y = false
            if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] and j["KeyCode"]["Name"] == u then
              Y = true
            elseif
              (u == "MouseButton2" or u == "RMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton2"]
            then
              Y = true
            elseif
              (u == "MouseButton3" or u == "MMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton3"]
            then
              Y = true
            end
            if Y then
              pcall(_G["_fAstToggleEmoteSpam"])
              return
            end
          end
          if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] then
            if j["KeyCode"] == Enum["KeyCode"]["F"] then
              n = true
              if #Y == 0 then
                task["spawn"](V)
              end
            elseif n then
              local u = {
                [Enum["KeyCode"]["One"]] = 1,
                [Enum["KeyCode"]["Two"]] = 2,
                [Enum["KeyCode"]["Three"]] = 3,
                [Enum["KeyCode"]["Four"]] = 4,
              }
              local d = u[j["KeyCode"]]
              if d and Y[d] then
                F = d
                if S and S["Parent"] then
                  S["Text"] = string["format"]("%s (%d/%d)", Y[F], F, #Y)
                end
              end
            end
          end
        end)
      )
      table["insert"](
        c,
        K["InputEnded"]:Connect(function(j)
          if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] and j["KeyCode"] == Enum["KeyCode"]["F"] then
            n = false
          end
        end)
      )
      _G["_fAstSetEmoteSpamUiVisible"] = function(u)
        if u then
          if type(_G["_fAstEnsureSpearNcHook"]) == "function" then
            pcall(_G["_fAstEnsureSpearNcHook"])
          end
          if not j or not j["Parent"] then
            U()
          end
          if j then
            j["Enabled"] = true
          end
          task["spawn"](V)
        else
          A(true)
          if j and j["Parent"] then
            j["Enabled"] = false
          end
        end
      end
      if I["EmoteSpamUI"] then
        task["defer"](function()
          pcall(_G["_fAstSetEmoteSpamUiVisible"], true)
        end)
      end
    end
    local ZF = false
    local RF = false
    local NF = nil
    local GF = nil
    local cF = nil
    local DF = {}
    local xF = nil
    local sF = 0
    local IF = 0
    local LF = nil
    local hF = nil
    local WF = 0
    local vF = nil
    local EF = nil
    local XF = 26
    local OF = 0.06
    local function qF()
      if vF then
        pcall(function()
          vF:Disconnect()
        end)
        vF = nil
      end
    end
    local function bF()
      if EF then
        pcall(function()
          EF:Disconnect()
        end)
        EF = nil
      end
    end
    local function kF()
      for j, u in pairs(DF) do
        if j and j["Parent"] then
          pcall(function()
            j["Transparency"] = u
          end)
        end
      end
      table["clear"](DF)
      if cF then
        pcall(function()
          cF:Destroy()
        end)
        cF = nil
      end
    end
    local function mF(j)
      kF()
      if not j then
        return
      end
      for j, u in ipairs(j:QueryDescendants("BasePart")) do
        if u:IsA("BasePart") and (u["Name"] ~= "HumanoidRootPart" and u["Transparency"] < 0.95) then
          DF[u] = u["Transparency"]
          pcall(function()
            u["Transparency"] = 0.55
          end)
        end
      end
      local u = Instance["new"]("Highlight")
      u["Name"] = "fAst_InvisHighlight"
      u["Adornee"] = j
      u["FillColor"] = Color3["fromRGB"](0, 210, 255)
      u["FillTransparency"] = 0.62
      u["OutlineColor"] = Color3["fromRGB"](145, 245, 255)
      u["OutlineTransparency"] = 0.1
      u["DepthMode"] = Enum["HighlightDepthMode"]["Occluded"]
      u["Parent"] = j
      cF = u
    end
    local function tF(j)
      if NF then
        pcall(function()
          NF:Destroy()
        end)
        NF = nil
      end
      local u = workspace:FindFirstChild("fAst_InvisChair")
      if u then
        pcall(function()
          u:Destroy()
        end)
      end
      if not j then
        if GF then
          pcall(function()
            GF:Destroy()
          end)
          GF = nil
        end
        local j = workspace:FindFirstChild("fAst_InvisFloor")
        if j then
          pcall(function()
            j:Destroy()
          end)
        end
      elseif GF then
        local j = GF
        GF = nil
        task["delay"](0.8, function()
          if j and j["Parent"] then
            pcall(function()
              j:Destroy()
            end)
          end
        end)
      end
    end
    local function zF(j)
      local u = (j == true) and (I["Invisible"] == true)
      if not u then
        WF = WF + 1
        local j = WF
        qF()
        bF()
        local u = ZF
        local Y = RF
        local F, d, e = g()
        local S = hF
        local f = xF
        ZF = false
        RF = false
        xF = nil
        sF = 0
        IF = 0
        LF = nil
        hF = nil
        _G["_fAstInvisActive"] = false
        _G["_fAstMtHudTick"] = 0
        pcall(function()
          A:UnbindFromRenderStep("fAst_InvisCamPin")
        end)
        kF()
        if Y and not u then
          _G["_fAstInvisSyncing"] = false
          tF(false)
          if w then
            w["CLIENT_PUSH"] = not X
          end
          if e and e["Parent"] then
            pcall(function()
              if S then
                e["CFrame"] = S
              end
              e["AssemblyLinearVelocity"] = Vector3["zero"]
              if type(sethiddenproperty) == "function" then
                sethiddenproperty(e, "NetworkIsSleeping", false)
              end
            end)
            FF(e)
          end
          return
        end
        local y = F and (F:GetAttribute("IsCarried") == true or F:GetAttribute("IsHooked") == true)
        if u and (e and (e["Parent"] and not y)) then
          _G["_fAstInvisSyncing"] = true
          if w then
            w["CLIENT_PUSH"] = false
          end
          if GF then
            pcall(function()
              GF:Destroy()
            end)
            GF = nil
          end
          local u = workspace:FindFirstChild("fAst_InvisFloor")
          if u then
            pcall(function()
              u:Destroy()
            end)
          end
          local function Y()
            if not (e and (e["Parent"] and (l and r))) then
              return
            end
            pcall(function()
              local j = e["Position"]
              local u = r["lookToYaw"](e["CFrame"]["LookVector"])
              l:FireServer(r["encodePush"](workspace:GetServerTimeNow(), j, u))
            end)
          end
          Y()
          task["spawn"](function()
            local u = os["clock"]()
            while (os["clock"]() - u) < OF do
              if j ~= WF or ZF or not (e and e["Parent"]) then
                return
              end
              if F and (F:GetAttribute("IsCarried") == true or F:GetAttribute("IsHooked") == true) then
                break
              end
              Y()
              A["Heartbeat"]:Wait()
            end
            if j ~= WF or ZF then
              return
            end
            local d = (e and e["Parent"]) and e["CFrame"] or nil
            local S = (e and e["Parent"]) and e["AssemblyLinearVelocity"] or Vector3["zero"]
            tF(false)
            _G["_fAstInvisSyncing"] = false
            if w then
              w["CLIENT_PUSH"] = not X
            end
            if not (e and (e["Parent"] and d)) then
              return
            end
            local y = F and (F:GetAttribute("IsCarried") == true or F:GetAttribute("IsHooked") == true)
            if not y then
              pcall(function()
                e["CFrame"] = d
                e["AssemblyLinearVelocity"] = Vector3["new"](S["X"], math["min"](S["Y"], 0), S["Z"])
                if type(sethiddenproperty) == "function" then
                  sethiddenproperty(e, "NetworkIsSleeping", false)
                end
              end)
            end
            FF(e)
            if y then
              return
            end
            local V = os["clock"]() + 1.2
            local o = d
            local K = 0
            bF()
            EF = A["Heartbeat"]:Connect(function()
              if
                j ~= WF
                or ZF
                or RF
                or os["clock"]() > V
                or not (e and e["Parent"])
                or (F and (F:GetAttribute("IsCarried") == true or F:GetAttribute("IsHooked") == true))
              then
                bF()
                return
              end
              local u = e["Position"]
              local Y = (u["Y"] - o["Position"]["Y"]) > 6
              local d = ((u - o["Position"]))["Magnitude"] > 4.5
              if Y or d or (f and (((u - f))["Magnitude"] < 6 and ((u - o["Position"]))["Magnitude"] > 2.5)) then
                local j = e["AssemblyLinearVelocity"]
                pcall(function()
                  e["CFrame"] = o
                  e["AssemblyLinearVelocity"] = Vector3["new"](j["X"], math["min"](j["Y"], 0), j["Z"])
                  if type(sethiddenproperty) == "function" then
                    sethiddenproperty(e, "NetworkIsSleeping", false)
                  end
                end)
                local u = os["clock"]()
                if (u - K) >= 0.05 then
                  K = u
                  FF(e)
                end
              else
                o = e["CFrame"]
              end
            end)
          end)
          return
        end
        _G["_fAstInvisSyncing"] = false
        tF(false)
        if w then
          w["CLIENT_PUSH"] = not X
        end
        if e and e["Parent"] then
          if type(sethiddenproperty) == "function" then
            pcall(sethiddenproperty, e, "NetworkIsSleeping", false)
          end
          FF(e)
        end
        return
      end
      if RF or ZF then
        return
      end
      local Y, F, d = g()
      local e = Y and (Y:FindFirstChild("Torso") or Y:FindFirstChild("UpperTorso"))
      if
        not (Y and (F and (d and e)))
        or F["Health"] <= 50
        or Y:GetAttribute("Knocked") == true
        or Y:GetAttribute("IsCarried") == true
        or Y:GetAttribute("IsHooked") == true
      then
        return
      end
      RF = true
      WF = WF + 1
      local S = WF
      local f = "fAst_InvisCamPin"
      local function y()
        _G["_fAstInvisSyncing"] = false
        pcall(function()
          A:UnbindFromRenderStep(f)
        end)
      end
      _G["_fAstInvisSyncing"] = true
      _G["_fAstInvisActive"] = false
      if w then
        w["CLIENT_PUSH"] = false
      end
      if type(_G["_fAstEnsureSpearNcHook"]) == "function" then
        pcall(_G["_fAstEnsureSpearNcHook"])
      end
      if E then
        JF(false)
      end
      if type(setfflag) == "function" then
        pcall(setfflag, "PhysicsSenderMaxBandwidthBps", Q)
      end
      qF()
      bF()
      tF(false)
      local V = d["CFrame"]
      hF = V
      local o = d["AssemblyLinearVelocity"]
      local K = Vector3["new"](o["X"], 0, o["Z"])
      local J = (r and r["lookToYaw"](V["LookVector"])) or 0
      local U = workspace["CurrentCamera"]
      local n = U and U["CFrame"] or nil
      local Z = U and U["Focus"] or nil
      local R = os["clock"]()
      local N = OF + 0.02
      local G = K["Magnitude"] * N
      if G > 0.2 then
        local j = RaycastParams["new"]()
        j["FilterType"] = Enum["RaycastFilterType"]["Exclude"]
        j["FilterDescendantsInstances"] = { Y }
        local u = workspace:Raycast(V["Position"], K["Unit"] * (G + 1.5), j)
        if u then
          G = math["max"](0, ((u["Position"] - V["Position"]))["Magnitude"] - 1.5)
        end
      end
      local function c(j)
        if K["Magnitude"] < 0.5 then
          return Vector3["zero"]
        end
        local u = math["min"](K["Magnitude"] * j, G)
        return K["Unit"] * u
      end
      if U and n then
        pcall(function()
          A:UnbindFromRenderStep(f)
        end)
        pcall(function()
          A:BindToRenderStep(f, Enum["RenderPriority"]["Camera"]["Value"] + 50, function()
            local j = workspace["CurrentCamera"]
            if j and n then
              local u = c(math["min"](os["clock"]() - R, N))
              j["CFrame"] = n + u
              if Z then
                j["Focus"] = Z + u
              end
            end
          end)
        end)
      end
      kF()
      for j, u in ipairs(Y:QueryDescendants("BasePart")) do
        if u:IsA("BasePart") and (u["Name"] ~= "HumanoidRootPart" and u["Transparency"] < 0.95) then
          DF[u] = u["Transparency"]
          pcall(function()
            u["Transparency"] = 1
          end)
        end
      end
      local D = V["Position"] + Vector3["new"](0, XF, 0)
      local x = CFrame["new"](D) * V["Rotation"]
      xF = D
      sF = J
      IF = R
      local s = Instance["new"]("Part")
      s["Name"] = "fAst_InvisFloor"
      s["Anchored"] = true
      s["CanCollide"] = true
      s["Transparency"] = 1
      s["Size"] = Vector3["new"](16, 2, 16)
      s["Position"] = D - Vector3["new"](0, 4, 0)
      s["Parent"] = workspace
      GF = s
      local function L()
        if not (d and d["Parent"]) then
          return
        end
        d["Anchored"] = false
        d["AssemblyLinearVelocity"] = Vector3["zero"]
        d["CFrame"] = x
        if type(sethiddenproperty) == "function" then
          pcall(sethiddenproperty, d, "NetworkIsSleeping", false)
        end
        if l and r then
          pcall(function()
            l:FireServer(r["encodePush"](workspace:GetServerTimeNow(), D, J))
          end)
        end
      end
      L()
      vF = A["Heartbeat"]:Connect(function()
        if S ~= WF or not (d and d["Parent"]) then
          qF()
          return
        end
        L()
      end)
      task["spawn"](function()
        pcall(function()
          while (os["clock"]() - R) < OF do
            if S ~= WF then
              return
            end
            A["Heartbeat"]:Wait()
          end
          qF()
          if S ~= WF then
            return
          end
          if
            not (
              Y["Parent"]
              and (d["Parent"] and (e["Parent"] and (F["Health"] > 50 and Y:GetAttribute("Knocked") ~= true)))
            )
          then
            tF(false)
            if w then
              w["CLIENT_PUSH"] = true
            end
            if d and d["Parent"] then
              d["CFrame"] = V
            end
            kF()
            y()
            xF = nil
            sF = 0
            RF = false
            return
          end
          _G["_fAstInvisActive"] = true
          local j = Instance["new"]("Seat")
          j["Name"] = "fAst_InvisChair"
          j["Size"] = Vector3["new"](0.05, 0.05, 0.05)
          j["Massless"] = false
          j["CustomPhysicalProperties"] = PhysicalProperties["new"](0.01, 0, 0, 0, 0)
          j["RootPriority"] = 127
          j["Anchored"] = false
          j["CanCollide"] = false
          j["CanTouch"] = false
          j["CanQuery"] = false
          j["Transparency"] = 1
          j["CFrame"] = x
          j["Parent"] = workspace
          local u = Instance["new"]("Weld")
          u["Part0"] = j
          u["Part1"] = e
          u["Parent"] = j
          local f = c(math["min"](os["clock"]() - R, N))
          local K = CFrame["new"]((V["Position"] + f) + Vector3["new"](0, 0.15, 0)) * V["Rotation"]
          j["CFrame"] = K
          d["AssemblyLinearVelocity"] = Vector3["new"](o["X"], math["max"](o["Y"], 0), o["Z"])
          if GF then
            pcall(function()
              GF:Destroy()
            end)
            GF = nil
          end
          NF = j
          ZF = true
          RF = false
          hF = nil
          IF = os["clock"]()
          LF = K
          _G["_fAstMtHudTick"] = 0
          for j in pairs(DF) do
            if j and j["Parent"] then
              pcall(function()
                j["Transparency"] = 0.55
              end)
            end
          end
          local g = Instance["new"]("Highlight")
          g["Name"] = "fAst_InvisHighlight"
          g["Adornee"] = Y
          g["FillColor"] = Color3["fromRGB"](0, 210, 255)
          g["FillTransparency"] = 0.62
          g["OutlineColor"] = Color3["fromRGB"](145, 245, 255)
          g["OutlineTransparency"] = 0.1
          g["DepthMode"] = Enum["HighlightDepthMode"]["Occluded"]
          g["Parent"] = Y
          cF = g
          task["spawn"](function()
            A["RenderStepped"]:Wait()
            y()
          end)
        end)
        qF()
        if not ZF and S == WF then
          tF(false)
          y()
        end
        if S == WF then
          RF = false
        end
      end)
    end
    local function lF()
      if not I["Invisible"] then
        return
      end
      zF(not ZF)
    end
    local rF = A["Heartbeat"]:Connect(function()
      if _G["_fAstScriptRunId"] ~= G then
        return
      end
      if not ZF then
        return
      end
      local j, u, Y = g()
      if
        not I["Invisible"]
        or not j
        or not u
        or not Y
        or u["Health"] <= 50
        or j:GetAttribute("Knocked") == true
        or j:GetAttribute("IsCarried") == true
        or j:GetAttribute("IsHooked") == true
        or j:GetAttribute("Trapped") == true
      then
        zF(false)
        return
      end
      if w then
        w["CLIENT_PUSH"] = false
      end
      if LF then
        local j = Y["Position"]
        if ((j - LF["Position"]))["Magnitude"] > 6.5 then
          pcall(function()
            Y["Anchored"] = false
            if NF and NF["Parent"] then
              NF["CFrame"] = LF
            end
            Y["CFrame"] = LF
          end)
        else
          LF = Y["CFrame"]
        end
      else
        LF = Y["CFrame"]
      end
      local F = os["clock"]()
      local d = F - IF
      if xF and (l and (r and d >= 0.05)) then
        IF = F
        local j = Y["Position"]
        local u = Vector3["new"](j["X"], xF["Y"], j["Z"])
        local e = u - xF
        local S = e["Magnitude"]
        if S > 12 then
          local j = math["min"](S, 6 * math["min"](d, 0.15))
          xF = xF + e["Unit"] * j
        end
        sF = (r and r["lookToYaw"](Y["CFrame"]["LookVector"])) or sF
        pcall(function()
          l:FireServer(r["encodePush"](workspace:GetServerTimeNow(), xF, sF))
        end)
      end
    end)
    table["insert"](c, rF)
    _G["_fAstMoveTech"] = {
      ["setMoonwalk"] = D,
      ["toggleMoonwalk"] = s,
      ["setFakeLag"] = JF,
      ["toggleFakeLag"] = UF,
      ["setSpin360"] = L,
      ["toggleSpin360"] = h,
      ["setInvisible"] = zF,
      ["toggleInvisible"] = lF,
      ["flushChoke"] = function(j)
        O = 0
        if type(j) == "number" and j > 0 then
          U = math["max"](U, os["clock"]() + j)
        end
        local u, Y, F = g()
        gF(false, u, F)
      end,
      ["getStatus"] = function()
        return Y, E, d, ZF
      end,
      ["resetOnSpawn"] = function()
        F = 0
        O = 0
        d = false
        WF = WF + 1
        qF()
        bF()
        ZF = false
        RF = false
        xF = nil
        sF = 0
        hF = nil
        _G["_fAstInvisActive"] = false
        _G["_fAstInvisSyncing"] = false
        tF()
        kF()
        gF(false, nil, nil)
        fF()
      end,
      ["cleanup"] = function()
        pcall(function()
          A:UnbindFromRenderStep(j)
          A:UnbindFromRenderStep(u)
          A:UnbindFromRenderStep("fAst_InvisCamPin")
        end)
        if type(_G["_fAstSetEmoteSpamUiVisible"]) == "function" then
          pcall(_G["_fAstSetEmoteSpamUiVisible"], false)
        end
        local F = workspace:FindFirstChild("fAst_InvisFloor")
        if F then
          pcall(function()
            F:Destroy()
          end)
        end
        Y = false
        E = false
        d = false
        WF = WF + 1
        qF()
        bF()
        ZF = false
        RF = false
        xF = nil
        sF = 0
        hF = nil
        _G["_fAstInvisActive"] = false
        _G["_fAstInvisSyncing"] = false
        tF()
        kF()
        local e, S, f = g()
        gF(false, e, f)
        if type(setfflag) == "function" then
          pcall(setfflag, "PhysicsSenderMaxBandwidthBps", Q)
        end
        fF()
        Z()
      end,
    }
  end)()
  table["insert"](
    c,
    K["InputBegan"]:Connect(function(j, u)
      if _G["_fAstScriptRunId"] ~= G then
        return
      end
      if not K:GetFocusedTextBox() then
        if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] and j["KeyCode"] == Enum["KeyCode"]["Space"] then
          if I["FakeLag"] and (_G["_fAstMoveTech"] and _G["_fAstMoveTech"]["flushChoke"]) then
            pcall(_G["_fAstMoveTech"]["flushChoke"], 0.75)
          end
        end
        if I["Spin360"] and _G["_fAstMoveTech"] then
          local u = I["Spin360Key"] or "X"
          local Y = false
          if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] and j["KeyCode"]["Name"] == u then
            Y = true
          elseif
            (u == "MouseButton2" or u == "RMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton2"]
          then
            Y = true
          elseif
            (u == "MouseButton3" or u == "MMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton3"]
          then
            Y = true
          end
          if Y then
            pcall(_G["_fAstMoveTech"]["toggleSpin360"])
          end
        end
      end
      if not u and not K:GetFocusedTextBox() then
        if I["DeadHard"] then
          local u = I["DeadHardKey"] or "Q"
          local Y = false
          if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] and j["KeyCode"]["Name"] == u then
            Y = true
          elseif
            (u == "MouseButton2" or u == "RMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton2"]
          then
            Y = true
          elseif
            (u == "MouseButton3" or u == "MMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton3"]
          then
            Y = true
          end
          if Y then
            pcall(sg)
          end
        end
        if I["Moonwalk"] and _G["_fAstMoveTech"] then
          local u = I["MoonwalkKey"] or "V"
          local Y = false
          if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] and j["KeyCode"]["Name"] == u then
            Y = true
          elseif
            (u == "MouseButton2" or u == "RMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton2"]
          then
            Y = true
          elseif
            (u == "MouseButton3" or u == "MMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton3"]
          then
            Y = true
          end
          if Y then
            pcall(_G["_fAstMoveTech"]["toggleMoonwalk"])
          end
        end
        if I["FakeLag"] and _G["_fAstMoveTech"] then
          local u = I["FakeLagKey"] or "B"
          local Y = false
          if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] and j["KeyCode"]["Name"] == u then
            Y = true
          elseif
            (u == "MouseButton2" or u == "RMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton2"]
          then
            Y = true
          elseif
            (u == "MouseButton3" or u == "MMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton3"]
          then
            Y = true
          end
          if Y then
            pcall(_G["_fAstMoveTech"]["toggleFakeLag"])
          end
        end
        if I["Invisible"] and _G["_fAstMoveTech"] then
          local u = I["InvisibleKey"] or "N"
          local Y = false
          if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] and j["KeyCode"]["Name"] == u then
            Y = true
          elseif
            (u == "MouseButton2" or u == "RMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton2"]
          then
            Y = true
          elseif
            (u == "MouseButton3" or u == "MMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton3"]
          then
            Y = true
          end
          if Y then
            pcall(_G["_fAstMoveTech"]["toggleInvisible"])
          end
        end
        if I["JukeCamLock"] then
          local u = I["JukeCamKey"] or "Q"
          local Y = false
          if j["UserInputType"] == Enum["UserInputType"]["Keyboard"] and j["KeyCode"]["Name"] == u then
            Y = true
          elseif
            (u == "MouseButton3" or u == "MMB") and j["UserInputType"] == Enum["UserInputType"]["MouseButton3"]
          then
            Y = true
          end
          if Y then
            mc = not mc
          end
        end
      end
    end)
  )
  -- Start the feature systems directly; the legacy UI is removed.
  pcall(C)
  task.spawn(pcall, ic)
  task.delay(0.35, pcall, Bg)

  local WR = N["CharacterAdded"]:Connect(function(j)
    _G["_fAstLastCharSpawnAt"] = tick()
    task["delay"](0.8, function()
      if dc() then
        ug()
      end
    end)
    _G["_fAstParryForceDir"] = nil
    _G["_fAstParryTargetRoot"] = nil
    _G["_fAstParryActiveUntil"] = 0
    _G["_fAstStuckWalkSince"] = nil
    Zg = false
    Gg()
    if _G["_fAstMoveTech"] then
      pcall(_G["_fAstMoveTech"]["resetOnSpawn"])
    end
    task["wait"](0.5)
    pcall(xg, j)
    pcall(Dg, not I["AntiFallSlow"])
    if not t(N) then
      task["spawn"](pcall, C)
      if I["FastVault"] and j then
        pcall(function()
          j:SetAttribute("vaultspeed", Fg["vaultAttr"]())
        end)
      end
      if j then
        pcall(function()
          local u = j:FindFirstChildOfClass("Humanoid")
          if u then
            u["AutoRotate"] = true
          end
          j:SetAttribute("overridelookscript", false)
          j:SetAttribute("Crouching", false)
        end)
      end
    else
      pcall(eg)
      pcall(Sg)
      if I["ClearStun"] then
        pcall(yg, true)
        task["delay"](1.5, pcall, yg, true)
      end
      pcall(function()
        N:SetAttribute("clickhold", false)
        local j = (game:GetService("ReplicatedStorage")):FindFirstChild("Remotes")
        local u = j and (j:FindFirstChild("Options") and j["Options"]:FindFirstChild("changeoption"))
        if u then
          u:FireServer("clickhold", false)
        end
      end)
    end
  end)
  table["insert"](c, WR)
  -- EvA adapter: the original vd.lua UI and feature logic remain intact.  This
  -- panel mirrors the same I table, so controls only change existing state.
  pcall(function()
    local EvA = loadstring(game:HttpGet("https://raw.githubusercontent.com/h1rasse/EvA-RScripts/main/EvA.lua"))()
    local evaWindow = EvA:CreateWindow({
      Title = "ViolanceDistrict",
      Subtitle = "EvA UI Adapter",
      Icon = "eva-logo",
      Folder = "Violance_District",
      GuiName = "ViolanceDistrictEvAAdapter",
      ToggleKey = Enum.KeyCode.RightShift,
      Theme = "Midnight",
      Search = true,
      Settings = true,
    })
    local tabs = {}
    local modules = {}
    local tabDefs = {
      Combat = { "Combat", "crosshair" },
      Survivor = { "Survivor", "heart" },
      Visuals = { "Visuals", "eye" },
      Players = { "Players", "users" },
      Camera = { "Camera", "camera" },
      World = { "World", "globe" },
      Cosmetics = { "Cosmetics", "sparkles" },
      Settings = { "Settings", "settings" },
    }

    local function cleanFlag(key)
      return "VD_" .. tostring(key):gsub("[^%w]", "_")
    end

    local function getTab(name)
      if tabs[name] then
        return tabs[name]
      end
      local def = tabDefs[name] or { name, "home" }
      tabs[name] = evaWindow:Tab({ Title = def[1], Icon = def[2] })
      return tabs[name]
    end

    local function getModule(tabName, sectionName)
      local id = tabName .. "/" .. sectionName
      if modules[id] then
        return modules[id]
      end
      modules[id] = getTab(tabName):Module({
        Title = sectionName,
        Toggle = false,
        Opened = true,
      })
      return modules[id]
    end

    local function groupFor(key)
      local k = tostring(key):lower()
      if k:find("visualskin") then
        return "Cosmetics", "Killer Skin Changer"
      end
      if
        k:find("cosmetic")
        or k:find("wing")
        or k:find("halo")
        or k:find("horn")
        or k:find("soultrail")
        or k:find("chinahat")
        or k:find("orbit")
        or k:find("jumpwave")
        or k:find("korblox")
        or k:find("headless")
        or k:find("bodyaura")
        or k:find("walkwave")
        or k:find("sigil")
        or k:find("auraring")
        or k:find("glow")
      then
        if k:find("korblox") or k:find("headless") then
          return "Cosmetics", "Avatar Cosmetics"
        end
        if k:find("wing") or k:find("halo") or k:find("horn") or k:find("chinahat") then
          return "Cosmetics", "Headwear & Wings"
        end
        return "Cosmetics", "Aura & Body Effects"
      end
      if k:find("customcam") or k:find("widecamera") or k:find("camerafov") or k:find("camerazoom") then
        if k:find("dist") or k:find("lag") or k:find("shoulder") or k:find("height") or k:find("depth") then
          return "Camera", "Camera Position"
        end
        return "Camera", "Custom Camera"
      end
      if
        k:find("world")
        or k == "fullbright"
        or k == "removefog"
        or k == "noblur"
        or k == "lightingpreset"
        or k == "removevisualeffects"
        or k == "removegrass"
        or k == "fpsboost"
        or k == "stretchedres"
        or k == "stretchratio"
      then
        if k:find("fog") or k:find("atmos") or k:find("saturation") or k:find("tint") or k:find("contrast") then
          return "World", "Fog & Color Grading"
        end
        if k:find("sky") or k:find("cloud") or k:find("star") or k:find("celestial") then
          return "World", "Sky & Clouds"
        end
        if k:find("fps") or k:find("grass") or k:find("visualeffects") or k:find("stretch") then
          return "World", "Performance"
        end
        return "World", "Lighting"
      end
      if k:find("copyavatar") or k:find("killerinfocard") then
        return "Players", "Player List & Avatar"
      end
      if k:find("esp") or k:find("cham") or k:find("maskalert") or k:find("showname") or k:find("showdistance") then
        if
          k:find("gen")
          or k:find("pallet")
          or k:find("window")
          or k:find("halloween")
          or k:find("trap")
          or k:find("zombie")
          or k:find("item")
          or k:find("hook")
          or k:find("hatch")
        then
          return "Visuals", "Map ESP"
        end
        return "Visuals", "Player ESP"
      end
      if
        k:find("parry")
        or k:find("shadowclone")
        or k:find("autocrouch")
        or k:find("autododge")
        or k:find("palletstun")
      then
        return "Combat", "Auto Defense"
      end
      if
        k:find("gun")
        or k:find("aim")
        or k:find("attack")
        or k:find("fov")
        or k:find("crosshair")
        or k:find("flashlight")
        or k:find("jukecam")
        or k:find("facingline")
        or k:find("warning")
        or k:find("targetlock")
        or k:find("lunge")
        or k:find("abyssslow")
        or k:find("trajectory")
      then
        return "Combat", "Aim & Lock-On"
      end
      if
        k:find("killer")
        or k:find("spear")
        or k:find("flask")
        or k:find("stalker")
        or k:find("butcher")
        or k:find("cure")
        or k:find("veil")
      then
        if k:find("farm") or k:find("autoattack") or k:find("teleport") or k:find("break") or k:find("pickup") then
          return "Combat", "Killer Auto-Farm"
        end
        return "Combat", "Killer Skill Lock"
      end
      if
        k:find("fakeperk")
        or k:find("quickrecovery")
        or k:find("adrenaline")
        or k:find("tenacity")
        or k:find("lithe")
        or k:find("sprintburst")
        or k:find("alert")
      then
        return "Survivor", "Fake Perks"
      end
      if
        k:find("moonwalk")
        or k:find("fakelag")
        or k:find("spin360")
        or k:find("invisible")
        or k:find("autosprint")
        or k:find("vault")
        or k:find("palletdrop")
        or k:find("palletslide")
        or k:find("unhook")
        or k:find("clearstun")
        or k:find("antifall")
        or k == "deadhard"
      then
        return "Survivor", "Movement & Tasks"
      end
      if k:find("skillcheck") or k:find("repair") or k:find("beartrap") or k:find("heal") or k:find("selfheal") then
        return "Survivor", "Skill Checks & Tasks"
      end
      if k:find("staff") or k:find("language") or k:find("config") or k:find("key") or k:find("stream") then
        return "Settings", "Settings & Keybinds"
      end
      return "Settings", "General"
    end

    local function safeCall(fn, ...)
      if type(fn) == "function" then
        return pcall(fn, ...)
      end
    end
    local function callGlobal(name, ...)
      return safeCall(_G[name], ...)
    end
    local controls = {}
    local skinCatalog = nil
    local skinChanger = _G["_fAstSkinChanger"]
    if skinChanger and type(skinChanger["getCatalog"]) == "function" then
      local ok, catalog = pcall(skinChanger["getCatalog"], true)
      if ok and type(catalog) == "table" then
        skinCatalog = catalog
      end
    end
    local function skinNameValues()
      local values = {}
      local available = skinCatalog and skinCatalog["skins"] and skinCatalog["skins"][I["VisualSkinKiller"]]
      if type(available) == "table" then
        for _, name in ipairs(available) do
          if type(name) == "string" and not table.find(values, name) then
            table.insert(values, name)
          end
        end
      end
      if #values == 0 and type(I["VisualSkinName"]) == "string" then
        table.insert(values, I["VisualSkinName"])
      end
      return values
    end
    local function skinWeaponValues()
      local values = { "Auto" }
      local killer = tostring(I["VisualSkinKiller"] or "")
      local byKiller = skinCatalog and skinCatalog["weaponsByKiller"] and skinCatalog["weaponsByKiller"][killer]
      if type(byKiller) == "table" then
        for _, name in ipairs(byKiller) do
          local value = killer .. ":" .. tostring(name)
          if not table.find(values, value) then
            table.insert(values, value)
          end
        end
      end
      local allWeapons = skinCatalog and skinCatalog["allWeapons"]
      if type(allWeapons) == "table" then
        for _, value in ipairs(allWeapons) do
          if type(value) == "string" and not table.find(values, value) then
            table.insert(values, value)
          end
        end
      end
      if type(I["VisualSkinWeapon"]) == "string" and not table.find(values, I["VisualSkinWeapon"]) then
        table.insert(values, I["VisualSkinWeapon"])
      end
      return values
    end
    local function updateSkinSelectorOptions()
      local names = skinNameValues()
      if #names > 0 and not table.find(names, I["VisualSkinName"]) then
        I["VisualSkinName"] = names[1]
      end
      local weapons = skinWeaponValues()
      if #weapons > 0 and not table.find(weapons, I["VisualSkinWeapon"]) then
        I["VisualSkinWeapon"] = weapons[1]
      end
      if controls["VisualSkinName"] then
        safeCall(controls["VisualSkinName"]["Refresh"], controls["VisualSkinName"], names, true)
      end
      if controls["VisualSkinWeapon"] then
        safeCall(controls["VisualSkinWeapon"]["Refresh"], controls["VisualSkinWeapon"], weapons, true)
      end
    end
    local function refreshState(key)
      pcall(W)
      if type(ec) == "function" then
        pcall(ec)
      end
      if key == "KillerESP" or key == "SurvivorESP" then
        safeCall(Bg)
      elseif
        key == "GenESP"
        or key == "HookHatchESP"
        or key == "HalloweenESP"
        or key == "PalletESP"
        or key == "WindowESP"
        or key == "TrapESP"
      then
        safeCall(Pg, 0)
      elseif key == "ZombieESP" or key == "SurvivorItemESP" then
        safeCall(oc, true)
      end
      if key == "Fullbright" or key == "RemoveFog" or key == "NoBlur" or key == "LightingPreset" then
        callGlobal("_fAstAdapterRefreshLighting")
      elseif key == "RemoveVisualEffects" then
        callGlobal("_fAstAdapterRefreshVisualEffects")
      elseif key == "RemoveGrass" then
        callGlobal("_fAstAdapterRefreshRemoveGrass")
      elseif key == "FPSBoost" then
        callGlobal("_fAstAdapterRefreshFPSBoost")
      end
      if key:find("World") then
        callGlobal("_fAstApplyWorldCustom", false)
        callGlobal("_fAstAdapterRefreshLighting")
      end

      if key == "AutoContinuousRepair" then
        callGlobal("_fAstAdapterSetAutoContinuousRepair", I[key] == true)
      elseif key == "Crosshair" then
        callGlobal("_fAstAdapterRefreshCrosshair")
      elseif key == "DrawFOV" or key == "FovRadius" then
        callGlobal("_fAstAdapterRefreshFOV")
        callGlobal("_fAstAdapterRefreshCrosshair")
      elseif key == "WideCamera" then
        callGlobal("_fAstAdapterApplyWideCamera", not I[key])
      elseif key == "CameraFov" and I["WideCamera"] then
        callGlobal("_fAstAdapterApplyWideCamera", false)
      elseif key == "CameraZoomOut" then
        callGlobal("_fAstAdapterApplyWideCamera", false, true)
      elseif key == "StretchedRes" and not I[key] then
        callGlobal("_fAstAdapterRestoreStretch")
      elseif key == "KillerAttackWarning" or key == "KillerFacingLine" or key == "AutoParry" then
        if not I["KillerAttackWarning"] and not I["KillerFacingLine"] and not I["AutoParry"] then
          safeCall(pc)
        else
          safeCall(Hc, true)
        end
        if key == "AutoParry" and I[key] then
          callGlobal("_fAstEnsureParryClientHook")
        end
      elseif key == "ParryCircle" or key == "ParrySpeed" or key == "ParryMaxRange" then
        if I["AutoParry"] or key == "ParryCircle" then
          safeCall(Hc, true)
        end
      elseif key == "FakePerkLithe" or key == "FakePerkSnakeStep" or key == "FakePerkHyperactive" or key == "AntiFallSlow" then
        if I[key] then
          callGlobal("_fAstEnsureSurvMoveHook")
        end
        if key == "AntiFallSlow" then
          safeCall(Dg, not I[key])
        end
      elseif key == "AutoSprint" then
        if I[key] then
          callGlobal("_fAstEnsureSurvAnimHook")
        end
      elseif key == "DeadHard" or key == "Moonwalk" or key == "FakeLag" or key == "Spin360" or key == "Invisible" then
        if key ~= "DeadHard" and not I[key] then
          local moveTech = _G["_fAstMoveTech"]
          local method = moveTech and moveTech[
            key == "Moonwalk" and "setMoonwalk"
              or key == "FakeLag" and "setFakeLag"
              or key == "Spin360" and "setSpin360"
              or "setInvisible"
          ]
          safeCall(method, false)
        end
      elseif key == "EmoteSpamUI" then
        callGlobal("_fAstSetEmoteSpamUiVisible", I[key] == true)
        callGlobal("_fAstRefreshEmoteSpamKeyLabel")
      elseif key == "FastVault" or key == "KillerFastVault" or key == "FastVaultSpeed" or key == "KillerVaultSpeed" then
        if I[key] and key == "FastVault" then
          callGlobal("_fAstEnsureSurvAnimHook")
        end
        safeCall(eg)
      elseif key == "KillerFastBreak" or key == "KillerFastPickup" then
        safeCall(Sg)
      elseif key == "ClearStun" then
        safeCall(yg, I[key])
        if I[key] then
          safeCall(fg)
        end
      elseif key == "FastPalletDrop" or key == "FastPalletDropSpeed" then
        safeCall(Vg)
      elseif key == "FastPalletSlide" or key == "FastPalletSlideSpeed" then
        if I["FastPalletSlide"] then
          callGlobal("_fAstEnsureSurvAnimHook")
          callGlobal("_fAstEnsureSurvActHook")
        end
        safeCall(og)
      elseif key == "FastUnhook" then
        callGlobal("_fAstAdapterRefreshUnhook")
      elseif key == "WallXray" then
        if not I[key] then
          safeCall(hg)
        end
      elseif key == "EnemySpearTrajectory" or key == "VeilSpearTrajectory" then
        if not I["EnemySpearTrajectory"] and not I["VeilSpearTrajectory"] then
          if key == "EnemySpearTrajectory" then
            safeCall(S, nil, false)
          else
            safeCall(S, nil, nil, false)
          end
        end
      elseif key == "GunTracer" and not I[key] then
        safeCall(e, nil, nil, false)
      elseif key == "GunAimbot" then
        if I[key] then
          callGlobal("_fAstEnsureNoRecoilCameraHook")
          callGlobal("_fAstEnsureTofFxHook")
          callGlobal("_fAstEnsureSpearNcHook")
          if not _G["_fAstSpearNcHooked"] then
            callGlobal("_fAstInstallTofProxy", true)
          end
        else
          callGlobal("_fAstResetTofInstantCharge", true)
        end
      elseif key == "VeilSpearSilentAim" then
        if I[key] then
          callGlobal("_fAstEnsureVeilPredictHook")
          callGlobal("_fAstEnsureSpearNcHook")
          if not _G["_fAstSpearNcHooked"] then
            callGlobal("_fAstInstallSpearProxy")
          end
        end
      elseif key == "CureFlaskAimbot" then
        if I[key] then
          callGlobal("_fAstEnsureCurePredictHook")
          callGlobal("_fAstEnsureSpearNcHook")
        end
      elseif key == "ButcherChainAimbot" then
        if I[key] then
          callGlobal("_fAstEnsureButcherPredictHook")
          callGlobal("_fAstEnsureSpearNcHook")
        end
      elseif key == "KillerAutoSkill" then
        if I[key] then
          callGlobal("_fAstEnsureVeilPredictHook")
        end
      elseif key == "KillerTeleportHit" or key == "KillerTeleportHitMode" then
        callGlobal("_fAstUpdateBlinkHitMobBtn")
      elseif key == "VisualSkinEnabled" then
        local skinChanger = _G["_fAstSkinChanger"]
        if skinChanger then
          safeCall(I[key] and skinChanger["applyNow"] or skinChanger["reset"])
        end
      elseif key == "VisualSkinKiller" or key == "VisualSkinName" or key == "VisualSkinWeapon" then
        if key == "VisualSkinKiller" then
          updateSkinSelectorOptions()
        end
        local skinChanger = _G["_fAstSkinChanger"]
        if I["VisualSkinEnabled"] and skinChanger then
          safeCall(skinChanger["applyNow"])
        end
      elseif key == "CosmeticKorblox" or key == "CosmeticHeadless" then
        callGlobal("_fAstApplyBodyCosmetics", false)
      elseif key == "KillerInfoCard" and I[key] then
        callGlobal("_fAstResetKillerInfoCard")
      elseif key == "StaffDetectEnabled" and I[key] then
        callGlobal("_fAstScanStaffNow")
      elseif key == "CustomRedStain" or key == "RedStainColor" or key == "RedStainColorR" or key == "RedStainColorG" or key == "RedStainColorB" then
        safeCall(oc, true)
        safeCall(Hc, true)
      elseif key == "ShadowCloneInstant" or key == "ShadowCloneAutoBait" then
        if I[key] then
          callGlobal("_fAstEnsureShadowCloneHook")
        end
        callGlobal("_fAstUpdateShadowCloneMobBtn")
      elseif key == "AutoKillerHop" and I[key] then
        callGlobal("_fAstGetKillerQueueInfo")
      end
      if key == "CustomCamPreset" then
        local presets = {
          DBDClose = { 8, 85, 10, 18, 0 },
          DBDWide = { 13, 78, 14, 22, 0 },
          Cinematic = { 10, 90, 18, 15, -4 },
        }
        local values = presets[I[key]] or presets.DBDClose
        I["CustomCamDist"], I["CustomCamLag"], I["CustomCamShoulderX"], I["CustomCamHeightY"], I["CustomCamDepthZ"] = table.unpack(values)
        local presetKeys = { "CustomCamDist", "CustomCamLag", "CustomCamShoulderX", "CustomCamHeightY", "CustomCamDepthZ" }
        for index, presetKey in ipairs(presetKeys) do
          local control = controls[presetKey]
          if control then
            safeCall(control.Set, control, values[index], true)
          end
        end
        pcall(W)
      elseif key == "ParryPlatformPreset" then
        local touch = game:GetService("UserInputService").TouchEnabled
        I["ParrySpeed"] = I[key] == "Mobile" and 60 or (I[key] == "PC" and 55 or (touch and 60 or 55))
        local speedControl = controls["ParrySpeed"]
        if speedControl then
          safeCall(speedControl.Set, speedControl, I["ParrySpeed"], true)
        end
        if I["AutoParry"] then
          safeCall(Hc, true)
        end
      end
      if key == "AutoSkillCheckMode" then
        pcall(W)
      end
    end
    local function sliderBounds(key, value)
      local k = tostring(key):lower()
      local cameraRanges = {
        CustomCamDist = { 3, 28 },
        CustomCamLag = { 0, 95 },
        CustomCamShoulderX = { -30, 30 },
        CustomCamHeightY = { -20, 40 },
        CustomCamDepthZ = { -20, 20 },
        CameraFov = { 70, 150 },
        CameraZoomOut = { 8, 45 },
      }
      local cameraRange = cameraRanges[key]
      if cameraRange then
        return cameraRange[1], cameraRange[2]
      end
      if k:find("color") or k:match("r$") or k:match("g$") or k:match("b$") then
        return 0, 255
      end
      if k:find("fov") then
        return 40, 180
      end
      if k:find("opacity") or k:find("transparency") or k:find("ratio") then
        return 0, 100
      end
      if
        k:find("speed")
        or k:find("range")
        or k:find("radius")
        or k:find("distance")
        or k:find("height")
        or k:find("width")
      then
        return 0, math.max(100, math.ceil(math.abs(value) * 2))
      end
      return math.min(0, math.floor(value)), math.max(100, math.ceil(math.abs(value) * 2))
    end
    local dropdowns = {
      AutoSkillCheckMode = { "Great", "Good", "Legit" },
      Language = { "TH", "EN" },
      LightingPreset = { "None", "Bright", "Night", "Cinematic" },
      WingStyle = { "Phoenix", "VoidDragon", "FrostIce", "SakuraBlossom" },
      ShadowCloneMode = { "towards", "away", "side" },
      KillerFarmMode = { "Normal", "Ranked" },
      KillerFarmChar = { "Auto", "Abysswalker", "Veil", "Stalker", "Hidden", "Cure", "Masked", "Jason", "Butcher" },
      KillerTeleportHitMode = { "Key", "M1" },
      CustomCamPreset = { "DBDClose", "DBDWide", "Cinematic" },
      ParryPlatformPreset = { "Auto", "PC", "Mobile" },
    }
    if skinCatalog then
      local killers = {}
      for _, name in ipairs(skinCatalog["killers"] or {}) do
        if type(name) == "string" and not table.find(killers, name) then
          table.insert(killers, name)
        end
      end
      if type(I["VisualSkinKiller"]) == "string" and not table.find(killers, I["VisualSkinKiller"]) then
        table.insert(killers, I["VisualSkinKiller"])
      end
      table.sort(killers)
      if #killers > 0 then
        dropdowns["VisualSkinKiller"] = killers
      end
      local names = skinNameValues()
      local weapons = skinWeaponValues()
      if #names > 0 then
        dropdowns["VisualSkinName"] = names
      end
      if #weapons > 0 then
        dropdowns["VisualSkinWeapon"] = weapons
      end
    end
    updateSkinSelectorOptions()
    local keys = {}
    for key in pairs(I) do
      table.insert(keys, tostring(key))
    end
    table.sort(keys)
    for _, key in ipairs(keys) do
      local value = I[key]
      local tabName, sectionName = groupFor(key)
      local tab = getModule(tabName, sectionName)
      if type(value) == "boolean" then
        controls[key] = tab:Toggle({
          Title = key,
          Default = value,
          Flag = cleanFlag(key),
          Callback = function(nextValue)
            I[key] = nextValue == true
            refreshState(key)
          end,
        })
      elseif type(value) == "number" and value == value then
        local minValue, maxValue = sliderBounds(key, value)
        controls[key] = tab:Slider({
          Title = key,
          Min = minValue,
          Max = maxValue,
          Default = math.clamp(value, minValue, maxValue),
          Flag = cleanFlag(key),
          Callback = function(nextValue)
            I[key] = tonumber(nextValue) or value
            refreshState(key)
          end,
        })
      elseif type(value) == "string" then
        local values = dropdowns[key]
        if values then
          controls[key] = tab:Dropdown({
            Title = key,
            Values = values,
            Default = table.find(values, value) and value or values[1],
            Flag = cleanFlag(key),
            Callback = function(nextValue)
              I[key] = tostring(nextValue)
              refreshState(key)
            end,
          })
        else
          tab:Input({
            Title = key,
            Default = value,
            Placeholder = value,
            Flag = cleanFlag(key),
            Callback = function(nextValue)
              I[key] = tostring(nextValue)
              refreshState(key)
            end,
          })
        end
      elseif typeof(value) == "Color3" then
        tab:ColorPicker({
          Title = key,
          Default = value,
          Flag = cleanFlag(key),
          Callback = function(nextValue)
            if typeof(nextValue) == "Color3" then
              I[key] = nextValue
            end
            refreshState(key)
          end,
        })
      end
    end
    local function addAction(tabName, sectionName, title, icon, style, callback, confirm)
      local module = getModule(tabName, sectionName)
      pcall(function()
        module:Button({
          Title = title,
          Icon = icon,
          Style = style or "Ghost",
          Confirm = confirm,
          Callback = callback,
        })
      end)
    end
    addAction("Cosmetics", "Killer Skin Changer", "Preview skin on avatar", "eye", "Ghost", function()
      local api = _G["_fAstSkinChanger"]
      if api then
        safeCall(api["previewAvatar"])
      end
    end)
    addAction("Cosmetics", "Killer Skin Changer", "Reset visual skin", "rotate-ccw", "Danger", function()
      local api = _G["_fAstSkinChanger"]
      if api then
        safeCall(api["reset"])
      end
    end)
    addAction("Players", "Player List & Avatar", "Copy avatar from username", "copy", "Primary", function()
      local api = _G["_fAstAvatarCopier"]
      if api then
        safeCall(api["copy"], tostring(I["CopyAvatarUsername"] or ""))
      end
    end)
    addAction("Players", "Player List & Avatar", "Reset copied avatar", "rotate-ccw", "Danger", function()
      local api = _G["_fAstAvatarCopier"]
      if api then
        safeCall(api["reset"])
      end
    end)
    addAction("Camera", "Camera Position", "Reset custom camera preset", "camera", "Ghost", function()
      I["CustomCamPreset"] = "DBDClose"
      local presetControl = controls["CustomCamPreset"]
      if presetControl then
        safeCall(presetControl.Set, presetControl, "DBDClose", true)
      end
      refreshState("CustomCamPreset")
    end)
    addAction("World", "Lighting", "Reset custom world settings", "rotate-ccw", "Danger", function()
      I["WorldCustomLight"] = false
      I["WorldCustomFog"] = false
      I["WorldCustomColorGrade"] = false
      I["WorldCustomSky"] = false
      I["WorldCloudsEnabled"] = false
      for _, key in ipairs({ "WorldCustomLight", "WorldCustomFog", "WorldCustomColorGrade", "WorldCustomSky", "WorldCloudsEnabled" }) do
        local control = controls[key]
        if control then
          safeCall(control.Set, control, false, true)
        end
      end
      pcall(W)
      callGlobal("_fAstApplyWorldCustom", true)
      callGlobal("_fAstAdapterRefreshLighting")
    end)
    addAction("Combat", "Killer Auto-Farm", "Hop to low-population server", "server", "Primary", function()
      callGlobal("_fAstHopLowPopKiller", function(message)
        callGlobal("_fAstNotifyToast", tostring(message or ""))
      end)
    end)

    local externalStreamSetter = _G["_fAstSetStreamCleanMode"]
    local streamModeEnabled = _G["_fAstStreamModeActive"] == true
    local function setStreamCleanMode(enabled, transient)
      enabled = enabled == true
      if type(externalStreamSetter) == "function" then
        safeCall(externalStreamSetter, enabled, transient == true)
      else
        _G["_fAstStreamModeActive"] = enabled
      end
      if not transient then
        streamModeEnabled = enabled
      end
      if evaWindow and type(evaWindow.SetVisible) == "function" then
        safeCall(evaWindow.SetVisible, evaWindow, not enabled)
      end
    end
    if type(externalStreamSetter) ~= "function" then
      _G["_fAstSetStreamCleanMode"] = setStreamCleanMode
    end
    addAction("Settings", "Settings & Keybinds", "Toggle stream-clean mode (F4)", "eye-off", "Ghost", function()
      setStreamCleanMode(not streamModeEnabled, false)
    end)
    local inputService = game:GetService("UserInputService")
    local previousStreamConnection = _G["_fAstEvAStreamInputConnection"]
    if previousStreamConnection then
      pcall(function()
        previousStreamConnection:Disconnect()
      end)
    end
    _G["_fAstEvAStreamInputConnection"] = inputService.InputBegan:Connect(function(input, processed)
      if not processed and input.KeyCode == Enum.KeyCode.F4 then
        setStreamCleanMode(not streamModeEnabled, false)
      end
    end)
    addAction("Settings", "Settings & Keybinds", "Take screenshot (hide UI)", "camera", "Primary", function()
      task.spawn(function()
        local ok, captureService = pcall(function()
          return game:GetService("CaptureService")
        end)
        if not ok or not captureService or type(captureService.CaptureScreenshot) ~= "function" then
          return
        end
        local wasClean = _G["_fAstStreamModeActive"] == true
        if not wasClean then
          setStreamCleanMode(true, true)
        end
        local runService = game:GetService("RunService")
        runService.RenderStepped:Wait()
        runService.RenderStepped:Wait()
        pcall(function()
          captureService:CaptureScreenshot(function(capture)
            if capture and type(captureService.PromptSaveCapturesToGallery) == "function" then
              pcall(function()
                captureService:PromptSaveCapturesToGallery({ capture })
              end)
            end
          end)
        end)
        task.wait(0.25)
        if not wasClean then
          setStreamCleanMode(false, true)
        end
      end)
    end)
    addAction("Settings", "Settings & Keybinds", "Unload ViolanceDistrict", "power", "Danger", function()
      local cleanup = _G["fAstHubCleanup"] or _G["_fAstHubCleanup"]
      if type(cleanup) == "function" then
        safeCall(cleanup)
      else
        local activeKeys = {}
        for key, value in pairs(I) do
          if value == true then
            I[key] = false
            table.insert(activeKeys, key)
          end
        end
        for _, key in ipairs(activeKeys) do
          refreshState(key)
        end
        callGlobal("_fAstStopWorldCustom")
        callGlobal("_fAstClearAuraRings")
        local skinApi = _G["_fAstSkinChanger"]
        if skinApi then
          safeCall(skinApi["reset"])
        end
        local avatarApi = _G["_fAstAvatarCopier"]
        if avatarApi then
          safeCall(avatarApi["reset"])
        end
      end
      if _G["_fAstEvAStreamInputConnection"] then
        pcall(function()
          _G["_fAstEvAStreamInputConnection"]:Disconnect()
        end)
        _G["_fAstEvAStreamInputConnection"] = nil
      end
      if type(externalStreamSetter) ~= "function" then
        setStreamCleanMode(false, true)
        if _G["_fAstSetStreamCleanMode"] == setStreamCleanMode then
          _G["_fAstSetStreamCleanMode"] = nil
        end
      end
      if evaWindow and type(evaWindow.Destroy) == "function" then
        safeCall(evaWindow.Destroy, evaWindow)
      end
      _G["fAst_EvAWindow"] = nil
    end, "Click again to unload")
    _G["fAst_EvAWindow"] = evaWindow
    _G["fAst_EvAState"] = I
  end)
  return "ViolanceDistrict loaded with EvA UI"
end)(...)

-- t.me/telurdadarz
