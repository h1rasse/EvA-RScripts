-- Violence District | Standalone Auto Skill Check
-- Logika lengkap diekstrak dari file sumber (Generator, Healing, King Scourge, Bear Trap, Anti-Stuck)

if type(_G.VD_AutoSkillCheckCleanup) == "function" then
	pcall(_G.VD_AutoSkillCheckCleanup)
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local VirtualInputManager = nil
pcall(function()
	VirtualInputManager = game:GetService("VirtualInputManager")
end)

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

--==================================================
-- Konfigurasi
--==================================================
local Config = {
	AutoSkillCheck = true,
	AutoSkillCheckMode = "Great", -- "Great" | "Legit" | "Good"
	AutoBearTrapEscape = true,
	ShowMiniUI = true,
}

local Connections = {}
local function addConnection(conn)
	if conn then
		table.insert(Connections, conn)
	end
	return conn
end

--==================================================
-- Helper: Deteksi Role Killer, Mobile, dan Lobby
--==================================================
local killerCache = setmetatable({}, { __mode = "k" })

local function isKiller(player)
	if not player then
		return false
	end

	local now = tick()
	local team = player.Team
	local char = player.Character
	local cached = killerCache[player]
	if cached and cached.team == team and cached.char == char and (now - cached.at) < 1 then
		return cached.val
	end

	local result = false
	if team then
		local teamName = team.Name:lower()
		if teamName:find("survivor") then
			killerCache[player] = { val = false, at = now, team = team, char = char }
			return false
		end
		if teamName:find("killer") then
			killerCache[player] = { val = true, at = now, team = team, char = char }
			return true
		end
	end

	if player:GetAttribute("RoundSurvivor") == true
		or player:GetAttribute("Survivor") == true
		or player:GetAttribute("RankedRole") == "Survivor"
	then
		killerCache[player] = { val = false, at = now, team = team, char = char }
		return false
	end

	if player:GetAttribute("RoundKiller") == true
		or player:GetAttribute("IsKiller") == true
		or player:GetAttribute("RankedRole") == "Killer"
	then
		killerCache[player] = { val = true, at = now, team = team, char = char }
		return true
	end

	if char then
		if char:FindFirstChild("Skillcheck-gen") or char:FindFirstChild("Skillcheck-player") then
			result = false
		elseif char:GetAttribute("MorphedKiller") ~= nil
			or char:GetAttribute("RankedMorphedKiller") ~= nil
			or char:GetAttribute("IsKiller") == true
		then
			result = true
		elseif char:FindFirstChild("Lookscriptkiller")
			or char:FindFirstChild("KillerCollider")
			or char:FindFirstChild("Killerost")
			or char:FindFirstChild("Instinct")
		then
			result = true
		else
			local root = char:FindFirstChild("HumanoidRootPart")
				or char:FindFirstChild("Torso")
				or char:FindFirstChild("UpperTorso")
			if root and (
				root:FindFirstChild("RedSurfaceLight")
				or root:FindFirstChild("KillerRedStainAttachment")
				or root:FindFirstChild("KillerRedStain")
			) then
				result = true
			end
		end
	end

	killerCache[player] = { val = result, at = now, team = team, char = char }
	return result
end

local mobileCached = nil
local mobileCheckedAt = 0

local function isMobile()
	local now = os.clock()
	if mobileCached ~= nil and (now - mobileCheckedAt) < 5 then
		return mobileCached
	end
	mobileCheckedAt = now

	local platform = LocalPlayer and LocalPlayer:GetAttribute("platform")
	if platform == "PC" or platform == "Console" then
		mobileCached = false
		return false
	end
	if platform == "Mobile" then
		mobileCached = true
		return true
	end

	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		mobileCached = true
		return true
	end

	local playerGui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
	if playerGui and UserInputService.TouchEnabled then
		local survMob = playerGui:FindFirstChild("Survivor-mob")
		local killerMob = playerGui:FindFirstChild("Slasher-mob")
		if (survMob and survMob:IsA("ScreenGui") and survMob.Enabled)
			or (killerMob and killerMob:IsA("ScreenGui") and killerMob.Enabled)
		then
			mobileCached = true
			return true
		end
	end

	mobileCached = false
	return false
end

local lobbyCached = nil
local lobbyCheckedAt = 0

local function isInLobby()
	local now = tick()
	if lobbyCached ~= nil and (now - lobbyCheckedAt) < 0.25 then
		return lobbyCached
	end
	lobbyCheckedAt = now

	if not workspace:FindFirstChild("Map") and not workspace:FindFirstChild("GameMap") then
		lobbyCached = true
		return true
	end

	local char = LocalPlayer.Character
	if char and char.PrimaryPart and char.PrimaryPart.Position.Y > 500 then
		lobbyCached = true
		return true
	end

	local teamName = LocalPlayer.Team and LocalPlayer.Team.Name:lower() or ""
	if teamName:find("lobby") then
		lobbyCached = true
		return true
	end

	lobbyCached = false
	return false
end

local function getSafeGuiParent()
	if type(gethui) == "function" then
		local ok, gui = pcall(gethui)
		if ok and typeof(gui) == "Instance" then
			return gui
		end
	end
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		return coreGui
	end
	return LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
end

--==================================================
-- State & Logika Inti Auto Skill Check
--==================================================
local state = {
	hitting = false,
	lastGoal = nil,
	legitTargetDiff = nil,
	lastTrapTry = 0,
	trapSavedClickHold = nil,
	cachedNestedGui = nil,
	lastNestedScan = 0,
	remoteActiveUntil = 0,
	lastRemoteToken = nil,
	kingScourgeActive = false,
	kingScourgeUntil = 0,
	kingScourgeEvent = nil,
	lastGenModel = nil,
	lastGenPoint = nil,
	lastRepairAt = 0,
	stuckAnchorSince = 0,
}

local function isGeneratorFinished(genModel)
	if not genModel or not genModel.Parent then
		return true
	end
	if genModel:GetAttribute("Finished") == true
		or genModel:GetAttribute("Completed") == true
		or genModel:GetAttribute("Repaired") == true
	then
		return true
	end

	local prog = tonumber(genModel:GetAttribute("RepairProgress"))
		or tonumber(genModel:GetAttribute("Progress"))
	if prog and prog >= 100 then
		return true
	end

	if genModel.Parent then
		local parentProg = tonumber(genModel.Parent:GetAttribute("RepairProgress"))
			or tonumber(genModel.Parent:GetAttribute("Progress"))
		if parentProg and parentProg >= 100 then
			return true
		end
	end

	for _, child in ipairs(genModel:GetChildren()) do
		local childProg = tonumber(child:GetAttribute("RepairProgress"))
			or tonumber(child:GetAttribute("Progress"))
		if childProg and childProg >= 100 then
			return true
		end
	end

	return false
end

local function cancelSkillCheckTweens(remoteEvent)
	if not remoteEvent then
		return
	end
	if type(getconnections) ~= "function" or not (debug and type(debug.getupvalues) == "function") then
		return
	end

	pcall(function()
		local function scanUpvalues(fn, depth)
			if not fn or (type(iscclosure) == "function" and iscclosure(fn)) then
				return
			end
			local ok, upvalues = pcall(debug.getupvalues, fn)
			if not ok or type(upvalues) ~= "table" then
				return
			end
			for _, val in pairs(upvalues) do
				if typeof(val) == "Instance" and val:IsA("Tween") then
					pcall(function()
						val:Cancel()
					end)
				elseif depth > 0 and type(val) == "function" then
					scanUpvalues(val, depth - 1)
				end
			end
		end

		for _, conn in ipairs(getconnections(remoteEvent.OnClientEvent)) do
			scanUpvalues(conn.Function, 2)
		end
	end)
end

local function pressSkillCheckInput(forceKeyFallback)
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local firedMobile = false

	if playerGui and isMobile() then
		local survMob = playerGui:FindFirstChild("Survivor-mob")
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
							task.delay(0.03, function()
								pcall(firesignal, actionBtn.MouseButton1Up, 0, 0)
							end)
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
					task.delay(0.03, function()
						pcall(firesignal, actionBtn.MouseButton1Up, 0, 0)
					end)
				end)
			end
		end
	end

	if firedMobile and not forceKeyFallback then
		return
	end

	local keybind = LocalPlayer:GetAttribute("kb_skillcheck")
	if keybind == "MouseButton1" and VirtualInputManager then
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
			task.delay(0.04, function()
				pcall(function()
					VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
				end)
			end)
		end)
	else
		local keyCode = Enum.KeyCode.Space
		if keybind and Enum.KeyCode[keybind] then
			keyCode = Enum.KeyCode[keybind]
		end

		if VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
				task.delay(0.02, function()
					pcall(function()
						VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
					end)
				end)
			end)
		elseif type(keypress) == "function" and type(keyrelease) == "function" then
			pcall(function()
				keypress(keyCode.Value)
				task.delay(0.02, function()
					pcall(keyrelease, keyCode.Value)
				end)
			end)
		end
	end
end

local function executeGreatSkillCheck(remoteEvent, isGenerator, fallbackFire)
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local checkFrame = nil
	if playerGui then
		local promptGui = playerGui:FindFirstChild("SkillCheckPromptGui")
			or playerGui:FindFirstChild("SkillCheckPromptGui-con")
		checkFrame = promptGui and promptGui:FindFirstChild("Check")
	end

	cancelSkillCheckTweens(remoteEvent)

	if checkFrame then
		local line = checkFrame:FindFirstChild("Line")
		local goal = checkFrame:FindFirstChild("Goal")
		if line and goal then
			line.Rotation = 109 + goal.Rotation
		end
	end

	pressSkillCheckInput()

	task.delay(0.14, function()
		if checkFrame and checkFrame.Parent and checkFrame.Visible then
			cancelSkillCheckTweens(remoteEvent)
			checkFrame.Visible = false

			local line = checkFrame:FindFirstChild("Line")
			local goal = checkFrame:FindFirstChild("Goal")
			if line then
				line.Rotation = 0
			end
			if goal then
				goal.Rotation = 0
			end

			pcall(function()
				local mobCheck = playerGui
					and playerGui:FindFirstChild("Survivor-mob")
					and playerGui["Survivor-mob"]:FindFirstChild("Controls")
					and playerGui["Survivor-mob"].Controls:FindFirstChild("action")
					and playerGui["Survivor-mob"].Controls.action:FindFirstChild("check")
				if mobCheck then
					mobCheck.Visible = false
				end

				local char = LocalPlayer.Character
				local soundFolder = char and char:FindFirstChild(isGenerator and "Skillcheck-gen" or "Skillcheck-player")
				local greatSound = soundFolder and soundFolder:FindFirstChild("Great")
				if greatSound and greatSound:IsA("Sound") then
					greatSound.TimePosition = 0
					greatSound:Play()
				end
			end)

			if fallbackFire then
				pcall(fallbackFire)
			end
		end
	end)
end

--==================================================
-- Hook Remote Events (Generator, Healing, King Scourge)
--==================================================
pcall(function()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		return
	end

	-- 1. Generator SkillCheck
	local genFolder = remotes:FindFirstChild("Generator")
	local genSkillEvent = genFolder and genFolder:FindFirstChild("SkillCheckEvent")
	local genResultEvent = genFolder and genFolder:FindFirstChild("SkillCheckResultEvent")

	if genSkillEvent and genSkillEvent:IsA("RemoteEvent")
		and genResultEvent and genResultEvent:IsA("RemoteEvent")
	then
		addConnection(genSkillEvent.OnClientEvent:Connect(function(genModel, genPoint, token, targetChar, reqId)
			if not Config.AutoSkillCheck or isKiller(LocalPlayer) then
				return
			end

			local mode = Config.AutoSkillCheckMode or "Great"
			if mode == "Legit" or mode == "Good" then
				return
			end

			local char = LocalPlayer.Character
			if not char or targetChar ~= char then
				return
			end

			local interact = char:FindFirstChild("CheckInterractable")
			if not interact or not interact:GetAttribute("isRepairing") then
				return
			end

			if reqId and interact:GetAttribute("RepairRequestId") ~= reqId then
				return
			end

			state.lastRemoteToken = token
			state.lastGenModel = genModel
			state.lastGenPoint = genPoint

			local speedAttr = tonumber(char:GetAttribute("skillcheckspeed")) or 1
			local duration = math.max(1.3 * speedAttr, 0.4)
			local delayTime = 0.54 + math.clamp(duration * (0.26 + math.random() * 0.14), 0.12, 0.5)
			state.remoteActiveUntil = tick() + delayTime + 0.35

			task.delay(delayTime, function()
				if state.lastRemoteToken ~= token then
					return
				end
				if not Config.AutoSkillCheck or isKiller(LocalPlayer) then
					return
				end
				if LocalPlayer.Character ~= char or not char.Parent then
					return
				end

				local curInteract = char:FindFirstChild("CheckInterractable")
				if not curInteract or not curInteract:GetAttribute("isRepairing") then
					return
				end
				if reqId and curInteract:GetAttribute("RepairRequestId") ~= reqId then
					return
				end

				if isGeneratorFinished(genModel) then
					state.remoteActiveUntil = 0
					return
				end

				executeGreatSkillCheck(genSkillEvent, true, function()
					if not isGeneratorFinished(genModel) then
						genResultEvent:FireServer("success", 1, genModel, genPoint, token, char)
					end
				end)

				state.remoteActiveUntil = 0
			end)
		end))
	end

	-- 2. Killer Perk: King Scourge
	local killerPerks = remotes:FindFirstChild("KillerPerks")
	local kingScourge = killerPerks and killerPerks:FindFirstChild("kingscourge")
	local ksStart = kingScourge and kingScourge:FindFirstChild("KingScourgeStart")
	local ksEnd = kingScourge and kingScourge:FindFirstChild("KingScourgeEnd")

	if ksStart and ksStart:IsA("RemoteEvent") then
		state.kingScourgeEvent = ksStart
		addConnection(ksStart.OnClientEvent:Connect(function(_, _, _, _, targetChar)
			if targetChar == LocalPlayer.Character then
				state.kingScourgeActive = true
				state.kingScourgeUntil = tick() + 25
				state.hitting = false
				state.lastGoal = nil
			end
		end))
	end

	if ksEnd and ksEnd:IsA("RemoteEvent") then
		addConnection(ksEnd.OnClientEvent:Connect(function()
			state.kingScourgeActive = false
			state.hitting = false
			state.lastGoal = nil
		end))
	end

	-- 3. Healing SkillCheck
	local healFolder = remotes:FindFirstChild("Healing")
	local healSkillEvent = healFolder and healFolder:FindFirstChild("SkillCheckEvent")
	local healResultEvent = healFolder and healFolder:FindFirstChild("SkillCheckResultEvent")

	if healSkillEvent and healSkillEvent:IsA("RemoteEvent")
		and healResultEvent and healResultEvent:IsA("RemoteEvent")
	then
		addConnection(healSkillEvent.OnClientEvent:Connect(function(healTarget, token, targetChar, reqId)
			if not Config.AutoSkillCheck or isKiller(LocalPlayer) then
				return
			end

			local mode = Config.AutoSkillCheckMode or "Great"
			if mode == "Legit" or mode == "Good" then
				return
			end

			local char = LocalPlayer.Character
			if not char or targetChar ~= char then
				return
			end

			local interact = char:FindFirstChild("CheckInterractable")
			if not interact or not interact:GetAttribute("isHealing") then
				return
			end

			if reqId and interact:GetAttribute("HealRequestId") ~= reqId then
				return
			end

			state.lastRemoteToken = token

			local speedAttr = tonumber(char:GetAttribute("skillcheckspeed")) or 1
			local duration = math.max(1.3 * speedAttr, 0.4)
			local delayTime = 0.54 + math.clamp(duration * (0.26 + math.random() * 0.14), 0.12, 0.5)
			state.remoteActiveUntil = tick() + delayTime + 0.35

			task.delay(delayTime, function()
				if state.lastRemoteToken ~= token then
					return
				end
				if not Config.AutoSkillCheck or isKiller(LocalPlayer) then
					return
				end
				if LocalPlayer.Character ~= char or not char.Parent then
					return
				end

				local curInteract = char:FindFirstChild("CheckInterractable")
				if not curInteract or not curInteract:GetAttribute("isHealing") then
					return
				end
				if reqId and curInteract:GetAttribute("HealRequestId") ~= reqId then
					return
				end

				executeGreatSkillCheck(healSkillEvent, false, function()
					healResultEvent:FireServer("success", 1, healTarget, token, char)
				end)

				state.remoteActiveUntil = 0
			end)
		end))
	end
end)

--==================================================
-- Loop Utama Per-Frame (Anti-Stuck, Trap Escape, GUI Skill Check)
--==================================================
local function stepAutoSkillCheck()
	if (not Config.AutoSkillCheck and not Config.AutoBearTrapEscape) or isKiller(LocalPlayer) then
		return
	end

	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	if not playerGui then
		return
	end

	local char = LocalPlayer.Character

	-- 1. Anti-Stuck Generator Anchor Recovery
	if Config.AutoSkillCheck and char and char.Parent and not isInLobby() then
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local interact = char:FindFirstChild("CheckInterractable")
		local isRepairing = interact and interact:GetAttribute("isRepairing") == true
		local now = tick()

		if isRepairing then
			state.lastRepairAt = now
		end

		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local hasDoingAction = hrp ~= nil and CollectionService:HasTag(hrp, "doing action")
		local isLocked = (hrp ~= nil and hrp.Anchored)
			or (humanoid ~= nil and humanoid.WalkSpeed < 2)
			or hasDoingAction

		if hrp and isLocked then
			local genFinished = state.lastGenModel ~= nil and isGeneratorFinished(state.lastGenModel)
			local recentRepair = (now - (state.lastRepairAt or 0)) < 8
			local tryingToMove = (humanoid ~= nil and humanoid.MoveDirection.Magnitude > 0.1)
				or UserInputService:IsKeyDown(Enum.KeyCode.W)
				or UserInputService:IsKeyDown(Enum.KeyCode.A)
				or UserInputService:IsKeyDown(Enum.KeyCode.S)
				or UserInputService:IsKeyDown(Enum.KeyCode.D)
			local holdingLMB = (not isMobile())
				and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)

			local shouldUnstuck = (state.lastGenModel ~= nil and (genFinished or not isRepairing))
				or (recentRepair and not isRepairing)
				or (recentRepair and tryingToMove and (genFinished or not holdingLMB))

			if shouldUnstuck then
				local busyOther = char:GetAttribute("IsHooked") == true
					or char:GetAttribute("IsCarried") == true
					or char:GetAttribute("Trapped") == true
					or char:GetAttribute("Knocked") == true
					or char:GetAttribute("Rooted") == true
					or char:GetAttribute("Immobile") == true
					or char:GetAttribute("IsStunned") == true
					or char:GetAttribute("AC_ServerAnchor") == true
					or (interact and (
						interact:GetAttribute("isHealing") == true
						or interact:GetAttribute("isExiting") == true
						or interact:GetAttribute("isVaulting") == true
						or interact:GetAttribute("isDroppingPallet") == true
						or interact:GetAttribute("isSliding") == true
						or interact:GetAttribute("isUnhooking") == true
					))

				if not busyOther then
					local threshold = (genFinished or not isRepairing) and 0.3 or 0.55
					if state.stuckAnchorSince == 0 then
						state.stuckAnchorSince = now
					elseif (now - state.stuckAnchorSince) >= threshold then
						state.stuckAnchorSince = 0
						pcall(function()
							if isRepairing and interact then
								local remotes = ReplicatedStorage:FindFirstChild("Remotes")
								local genFolder = remotes and remotes:FindFirstChild("Generator")
								local repairEvent = genFolder and genFolder:FindFirstChild("RepairEvent")
								if repairEvent and state.lastGenPoint then
									repairEvent:FireServer(
										state.lastGenPoint,
										false,
										nil,
										interact:GetAttribute("RepairRequestId"),
										char
									)
								end
								interact:SetAttribute("isRepairing", false)
							end

							hrp.Anchored = false
							if CollectionService:HasTag(hrp, "doing action") then
								CollectionService:RemoveTag(hrp, "doing action")
							end
							if humanoid then
								humanoid.AutoRotate = true
								if humanoid.WalkSpeed < 2 then
									humanoid.WalkSpeed = 10
								end
							end
						end)
						state.lastGenModel = nil
						state.lastGenPoint = nil
						state.lastRepairAt = 0
					end
				end
			else
				state.stuckAnchorSince = 0
			end
		else
			state.stuckAnchorSince = 0
			if not isRepairing and state.lastGenModel ~= nil and (now - (state.lastRepairAt or 0)) >= 2 then
				state.lastGenModel = nil
				state.lastGenPoint = nil
			end
		end
	end

	-- 2. Cari SkillCheck GUI
	local isTrapped = char ~= nil and char:GetAttribute("Trapped") == true
	local promptGui = playerGui:FindFirstChild("SkillCheckPromptGui")
		or playerGui:FindFirstChild("SkillCheckPromptGui-con")

	if not promptGui then
		if state.cachedNestedGui and state.cachedNestedGui.Parent then
			promptGui = state.cachedNestedGui
		else
			local now = tick()
			if (now - state.lastNestedScan) >= 1.8 then
				state.lastNestedScan = now
				local survMob = playerGui:FindFirstChild("Survivor-mob")
				local survPc = playerGui:FindFirstChild("Survivor")
				local survCon = playerGui:FindFirstChild("Survivor-con")
				promptGui = (survMob and survMob:FindFirstChild("SkillCheck", true))
					or (survPc and survPc:FindFirstChild("SkillCheck", true))
					or (survCon and survCon:FindFirstChild("SkillCheck", true))
				state.cachedNestedGui = promptGui
			end
		end
	end

	local checkFrame = promptGui and (
		promptGui:FindFirstChild("Check")
		or promptGui:FindFirstChild("MainFrame")
		or promptGui
	)
	local isVisible = checkFrame ~= nil and checkFrame.Visible == true

	-- Kembalikan clickhold setelah bebas dari trap
	if not isTrapped and state.trapSavedClickHold ~= nil then
		local prevHold = state.trapSavedClickHold
		state.trapSavedClickHold = nil
		pcall(function()
			LocalPlayer:SetAttribute("clickhold", prevHold)
		end)
	end

	-- 3. Auto Bear Trap Escape
	if Config.AutoBearTrapEscape and isTrapped and not isVisible then
		local now = tick()
		if (now - state.lastTrapTry) >= 0.45 then
			local alreadyFreeing = false
			for _, barName in ipairs({ "ProgressBar", "TrapProgressBar" }) do
				local bar = playerGui:FindFirstChild(barName)
				if bar then
					local frame = bar:FindFirstChild("Frame", true)
					local label = frame and frame:FindFirstChildOfClass("TextLabel")
					if frame and frame.Visible and label and tostring(label.Text):upper():find("FREE") then
						alreadyFreeing = true
						break
					end
				end
			end

			local mobAction = playerGui:FindFirstChild("Survivor-mob")
				and playerGui["Survivor-mob"]:FindFirstChild("Controls")
				and playerGui["Survivor-mob"].Controls:FindFirstChild("action")
			local pcPrompts = playerGui:FindFirstChild("pcprompts")
			local pcTrapPrompt = pcPrompts and pcPrompts:FindFirstChild("beartrapfreeyourself", true)
			local conPrompts = playerGui:FindFirstChild("consoleprompts")
			local conTrapPrompt = conPrompts and conPrompts:FindFirstChild("beartrapfreeyourself", true)
			local hasPrompt = (pcTrapPrompt ~= nil and pcTrapPrompt.Visible == true)
				or (conTrapPrompt ~= nil and conTrapPrompt.Visible == true)

			if not alreadyFreeing then
				if mobAction and mobAction.Visible and typeof(firesignal) == "function" then
					state.lastTrapTry = now
					pcall(function()
						firesignal(mobAction.MouseButton1Down, 0, 0)
					end)
				elseif hasPrompt then
					state.lastTrapTry = now
					if LocalPlayer:GetAttribute("clickhold") ~= true then
						if state.trapSavedClickHold == nil then
							state.trapSavedClickHold = LocalPlayer:GetAttribute("clickhold") == true
						end
						pcall(function()
							LocalPlayer:SetAttribute("clickhold", true)
						end)
					end

					local interactKey = LocalPlayer:GetAttribute("kb_interact") or "MouseButton1"
					if interactKey == "MouseButton1" and VirtualInputManager then
						pcall(function()
							VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
							task.delay(0.04, function()
								pcall(function()
									VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
								end)
							end)
						end)
					elseif interactKey == "MouseButton2" and VirtualInputManager then
						pcall(function()
							VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 1)
							task.delay(0.04, function()
								pcall(function()
									VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 1)
								end)
							end)
						end)
					elseif Enum.KeyCode[interactKey] and VirtualInputManager then
						local kc = Enum.KeyCode[interactKey]
						pcall(function()
							VirtualInputManager:SendKeyEvent(true, kc, false, game)
							task.delay(0.04, function()
								pcall(function()
									VirtualInputManager:SendKeyEvent(false, kc, false, game)
								end)
							end)
						end)
					end
				end
			end
		end
	end

	-- 4. Reset state ketika GUI Skill Check tidak tampil
	if not isVisible then
		state.hitting = false
		state.lastGoal = nil
		state.legitTargetDiff = nil

		if state.kingScourgeActive then
			local interact = char and char:FindFirstChild("CheckInterractable")
			local isRepairing = interact and interact:GetAttribute("isRepairing") == true
			if (not isRepairing) or (tick() > (state.kingScourgeUntil or 0)) then
				state.kingScourgeActive = false
			end
		end
		return
	end

	-- 5. Eksekusi Skill Check Berbasis Rotasi GUI
	local trapGoal = checkFrame:FindFirstChild("TrapGoal")
	local trapPerfect = checkFrame:FindFirstChild("TrapPerfect")
	local isTrapCheck = isTrapped
		or (trapGoal ~= nil and trapGoal.Visible == true)
		or (trapPerfect ~= nil and trapPerfect.Visible == true)

	if not isTrapCheck and not Config.AutoSkillCheck then
		return
	end
	if not isTrapCheck and tick() < state.remoteActiveUntil then
		return
	end

	local line = checkFrame:FindFirstChild("Line", true)
	local goal = (trapPerfect and trapPerfect.Visible and trapPerfect)
		or (trapGoal and trapGoal.Visible and trapGoal)
		or checkFrame:FindFirstChild("Goal", true)

	if not line or not goal then
		return
	end

	local lineRot = line.Rotation
	local goalRot = goal.Rotation

	if state.lastGoal and math.abs(goalRot - state.lastGoal) > 1 then
		state.hitting = false
		state.legitTargetDiff = nil
	end

	local diff = lineRot - goalRot
	local mode = Config.AutoSkillCheckMode or "Great"

	-- Mode Legit / Good (tanpa snap jarum)
	if not isTrapCheck and (mode == "Legit" or mode == "Good") then
		if not state.legitTargetDiff then
			if mode == "Good" then
				state.legitTargetDiff = 121 + math.random() * 26
			elseif math.random() < 0.25 then
				state.legitTargetDiff = 104.5 + math.random() * 8.5
			else
				state.legitTargetDiff = 121 + math.random() * 26
			end
		end

		if not state.hitting and diff >= state.legitTargetDiff and diff <= 156 then
			state.hitting = true
			state.lastGoal = goalRot
			state.legitTargetDiff = nil
			pressSkillCheckInput(false)
		end
		return
	end

	-- Mode Great / Trap / King Scourge
	local inHitWindow = (isTrapCheck and (diff >= 99 and diff <= 115.5))
		or ((not isTrapCheck) and (diff >= 103.5 and diff <= 155))

	if not state.hitting and inHitWindow then
		state.hitting = true
		state.lastGoal = goalRot

		if state.kingScourgeActive and state.kingScourgeEvent then
			cancelSkillCheckTweens(state.kingScourgeEvent)
		end

		pcall(function()
			line.Rotation = 109 + goalRot
		end)

		pressSkillCheckInput(isTrapCheck)
	end
end

addConnection(RunService.RenderStepped:Connect(function()
	pcall(stepAutoSkillCheck)
end))

--==================================================
-- Mini UI Kontrol (Opsional, Draggable)
--==================================================
local miniGui = nil
if Config.ShowMiniUI then
	local parent = getSafeGuiParent()
	if parent then
		local old = parent:FindFirstChild("VD_AutoSkillCheckUI")
		if old then
			pcall(function()
				old:Destroy()
			end)
		end

		miniGui = Instance.new("ScreenGui")
		miniGui.Name = "VD_AutoSkillCheckUI"
		miniGui.ResetOnSpawn = false
		miniGui.IgnoreGuiInset = true
		miniGui.DisplayOrder = 999
		miniGui.Parent = parent

		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromOffset(210, 126)
		frame.Position = UDim2.new(0, 18, 0.5, -63)
		frame.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
		frame.BackgroundTransparency = 0.08
		frame.BorderSizePixel = 0
		frame.Active = true
		frame.Draggable = true
		frame.Parent = miniGui

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = frame

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(70, 130, 255)
		stroke.Thickness = 1.4
		stroke.Parent = frame

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -16, 0, 24)
		title.Position = UDim2.fromOffset(10, 6)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = Color3.fromRGB(235, 242, 255)
		title.Text = "Auto Skill Check"
		title.Parent = frame

		local function makeButton(yPos)
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -16, 0, 26)
			btn.Position = UDim2.fromOffset(8, yPos)
			btn.BackgroundColor3 = Color3.fromRGB(28, 34, 52)
			btn.BorderSizePixel = 0
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 12
			btn.TextColor3 = Color3.fromRGB(240, 245, 255)
			btn.Parent = frame
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 7)
			c.Parent = btn
			return btn
		end

		local toggleBtn = makeButton(34)
		local modeBtn = makeButton(64)
		local trapBtn = makeButton(94)

		local modes = { "Great", "Legit", "Good" }
		local modeIndex = 1

		local function refreshUI()
			toggleBtn.Text = "Skill Check: " .. (Config.AutoSkillCheck and "ON" or "OFF")
			toggleBtn.BackgroundColor3 = Config.AutoSkillCheck
				and Color3.fromRGB(32, 130, 85)
				or Color3.fromRGB(120, 42, 52)

			modeBtn.Text = "Mode: " .. tostring(Config.AutoSkillCheckMode)

			trapBtn.Text = "Bear Trap Escape: " .. (Config.AutoBearTrapEscape and "ON" or "OFF")
			trapBtn.BackgroundColor3 = Config.AutoBearTrapEscape
				and Color3.fromRGB(45, 105, 175)
				or Color3.fromRGB(60, 64, 80)
		end

		toggleBtn.Activated:Connect(function()
			Config.AutoSkillCheck = not Config.AutoSkillCheck
			refreshUI()
		end)

		modeBtn.Activated:Connect(function()
			modeIndex = (modeIndex % #modes) + 1
			Config.AutoSkillCheckMode = modes[modeIndex]
			refreshUI()
		end)

		trapBtn.Activated:Connect(function()
			Config.AutoBearTrapEscape = not Config.AutoBearTrapEscape
			refreshUI()
		end)

		refreshUI()
	end
end

--==================================================
-- Cleanup
--==================================================
_G.VD_AutoSkillCheckCleanup = function()
	for _, conn in ipairs(Connections) do
		pcall(function()
			if conn and conn.Disconnect then
				conn:Disconnect()
			end
		end)
	end
	table.clear(Connections)
	if miniGui and miniGui.Parent then
		pcall(function()
			miniGui:Destroy()
		end)
	end
	miniGui = nil
end
