local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local clientToServer = remoteEvents:WaitForChild("ClientToServer")
local serverToClient = remoteEvents:WaitForChild("ServerToClient")

-- [[ 1. LIST OF MODELS TO CLEAN UP ]]
-- Courtroom Characters
local SCENE_MODELS = {
	"JudgeV1",
	"Percy Petty",
	"Robbie Banks",
	"Clara Case",
	"Otto Lock",
	"PlayerModel_Cutscene",
	"Black BG"
}

-- Investigation Characters
local TRAIN_ACTORS = {
	"Conductor",
	"Stewie Dent",
	"RichLady",
	"Chef"
}

-- ======================================
-- SERVER-SIDE MODEL CONTROL FUNCTIONS
-- ======================================

-- [[ HELPER: CLEARS THE STAGE ]]
local function clearStage()


	for _, modelName in pairs(SCENE_MODELS) do
		local model = workspace:FindFirstChild(modelName)
		if model then model:Destroy() end
	end

	for _, modelName in pairs(TRAIN_ACTORS) do
		local model = workspace:FindFirstChild(modelName)
		if model then model:Destroy() end
	end
end

-- [[ HELPER: SPAWN AT SPECIFIC PLACEHOLDER ]]
local function spawnAt(characterName, placeholderName, offset)
	local placeholder = workspace:FindFirstChild(placeholderName)
	if not placeholder then 
		warn("[SERVER] Missing placeholder: " .. tostring(placeholderName))
		return 
	end

	local charactersFolder = game.ReplicatedStorage:WaitForChild("Characters")
	local storedModel = charactersFolder:FindFirstChild(characterName)

	if storedModel then
		local old = workspace:FindFirstChild(characterName)
		if old then old:Destroy() end

		local newModel = storedModel:Clone()
		newModel.Parent = workspace

		local targetCFrame = placeholder:GetPivot()
		if offset then targetCFrame = targetCFrame * offset end

		newModel:PivotTo(targetCFrame)
		newModel:SetAttribute("ActiveFace", "Idle_Closed")

		for _, part in newModel:GetDescendants() do
			if part:IsA("BasePart") or part:IsA("Decal") then
				if part.Name ~= "HumanoidRootPart" then part.Transparency = 1 end -- Start Invisible
			end
		end
	else

		warn("[SERVER] Missing Character: " .. tostring(characterName))
	end
end

-- Function to set transparency of all parts in a model
local function setModelTransparency(modelName, transparency)
	local model = workspace:FindFirstChild(modelName)
	if model then
		local activeFace = model:GetAttribute("ActiveFace") or "Idle_Closed"
		for _, part in model:GetDescendants() do
			if part.Name == "HumanoidRootPart" then
				part.Transparency = 1 
			elseif part:IsA("BasePart") then
				part.Transparency = transparency
			elseif part:IsA("Decal") then
				if string.find(part.Name, "_Closed") or string.find(part.Name, "_Half") or string.find(part.Name, "_Open") then
					if part.Name == activeFace then
						part.Transparency = transparency
					else
						part.Transparency = 1
					end
				else
					part.Transparency = transparency
				end
			end
		end
	end
end

-- Function to smoothly fade model transparency
local function fadeModelTransparency(modelName, targetTransparency, duration)
	local model = workspace:FindFirstChild(modelName)
	if not model then 
		warn("[SERVER] FadeModel: Model not found - " .. tostring(modelName))
		return 
	end

	-- Get current transparency from a visible part
	local startTransparency = 0
	local visiblePart = model:FindFirstChild("Head") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
	
	if not visiblePart then
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				visiblePart = part
				break
			end
		end
	end

	if visiblePart then startTransparency = visiblePart.Transparency end



	-- Optimization: If already close to target, just set it (avoid redundant loops, but ensure it sets)
	if math.abs(startTransparency - targetTransparency) < 0.05 then

		setModelTransparency(modelName, targetTransparency)
		return
	end

	local startTime = tick()
	while tick() - startTime < duration do
		local alpha = (tick() - startTime) / duration
		local current = startTransparency + (targetTransparency - startTransparency) * alpha
		setModelTransparency(modelName, current)
		task.wait()
	end
	setModelTransparency(modelName, targetTransparency)
end

-- Function to play animation on a character model
local function playCharacterAnimation(modelName, animationId, shouldLoop)
	local model = workspace:FindFirstChild(modelName)
	if not model then return end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	local animator = humanoid:FindFirstChild("Animator") or Instance.new("Animator", humanoid)

	for _, track in animator:GetPlayingAnimationTracks() do
		track:Stop(0.1)
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. animationId

	local success, animationTrack = pcall(function()
		return animator:LoadAnimation(animation)
	end)

	if success then
		animationTrack.Looped = shouldLoop
		animationTrack.Priority = Enum.AnimationPriority.Action
		animationTrack:Play()
	end
end

-- ======================================
-- FACE CONTROL VARIABLES & FUNCTIONS
-- ======================================
-- (MOVED TO CLIENT SIDE for instant sync)


-- ======================================
-- REMOTE EVENT HANDLING
-- ======================================
clientToServer.OnServerEvent:Connect(function(player, eventName, ...)
	local args = {...}

	-- [[ CLEAR STAGE ]]
	if eventName == "ClearStage" then
		clearStage()

		-- [[ GENERIC FADE (Over time) ]]
	elseif eventName == "FadeModel" then
		local modelName, targetTrans, duration = args[1], args[2], args[3] or 0.5
		-- args[2] is target transparency. We calculate start inside function now.
		fadeModelTransparency(modelName, targetTrans, duration)

		-- [[ NEW: MOVE MODEL (Teleport) ]]
	elseif eventName == "MoveModel" then
		local modelName, placeholderName, offset = args[1], args[2], args[3]
		local model = workspace:FindFirstChild(modelName)
		local placeholder = workspace:FindFirstChild(placeholderName)
		
		if model and placeholder then
			local targetCFrame = placeholder:GetPivot()
			if offset then targetCFrame = targetCFrame * offset end
			model:PivotTo(targetCFrame)
		end

		-- [[ NEW: REPLACE MODEL (Instant Swap) ]]
	elseif eventName == "ReplaceModel" then
		local modelToHide, modelToShow = args[1], args[2]
		setModelTransparency(modelToHide, 1) -- Instant Hide
		setModelTransparency(modelToShow, 0) -- Instant Show

		-- [[ ANIMATIONS ]]
	elseif eventName == "PlayLoopAnim" then
		playCharacterAnimation(args[1], args[2], true)
	elseif eventName == "PlayOneShotAnim" then
		playCharacterAnimation(args[1], args[2], false)

		-- [[ FACE CONTROL (DEPRECATED/REMOVED) ]]
		-- Logic moved to client to fix latency

	-- [[ STORY 1 HANDLERS (COURTROOM) ]]
	elseif eventName == "SetupCourtroom" then
		clearStage()
		-- Judge
		spawnAt("JudgeV1", "Judge Placeholder")
		playCharacterAnimation("JudgeV1", "70819007264019", true) -- Judge Idle

		-- Petty
		spawnAt("Percy Petty", "Petty Placeholder")
		playCharacterAnimation("Percy Petty", "125400831802996", true) -- Petty Idle (Standard)

		-- Player (Uses current player appearance if possible, else generic)
		if player.Character then
			player.Character.Archivable = true
			local pModel = player.Character:Clone()
			pModel.Name = "PlayerModel_Cutscene"
			pModel.Parent = workspace
			local pSpot = workspace:FindFirstChild("Player Placeholder")
			if pSpot then pModel:PivotTo(pSpot:GetPivot()) end
			playCharacterAnimation("PlayerModel_Cutscene", "107073225451274", true) -- Check ID or use generic
		end
		serverToClient:FireClient(player, "Ready")

	elseif eventName == "SetupCourtroom2" then
		-- Spawns Otto instead of generic witness? Or just ensures room is set
		-- Story logic suggests this is for Otto's entrance or testimony
		clearStage()
		spawnAt("JudgeV1", "Judge Placeholder")
		playCharacterAnimation("JudgeV1", "70819007264019", true)

		spawnAt("Percy Petty", "Petty Placeholder")
		playCharacterAnimation("Percy Petty", "125400831802996", true)

		spawnAt("Otto Lock", "Witness Placeholder")
		playCharacterAnimation("Otto Lock", "107073225451274", true) -- Generic Idle for Otto initially

		if player.Character then
			player.Character.Archivable = true
			local pModel = player.Character:Clone()
			pModel.Name = "PlayerModel_Cutscene"
			pModel.Parent = workspace
			local pSpot = workspace:FindFirstChild("Player Placeholder")
			if pSpot then pModel:PivotTo(pSpot:GetPivot()) end
			playCharacterAnimation("PlayerModel_Cutscene", "107073225451274", true)
		end
		serverToClient:FireClient(player, "Ready")

	elseif eventName == "ShowClara" then
		spawnAt("Clara Case", "Sidekick Placeholder") -- Check if this placeholder exists in map
		playCharacterAnimation("Clara Case", "100022269866843", true) -- Idle
		fadeModelTransparency("Clara Case", 0, 0.5)
		serverToClient:FireClient(player, "Ready")

	elseif eventName == "HideClara" then
		fadeModelTransparency("Clara Case", 1, 0.5)
		task.wait(0.5)
		local c = workspace:FindFirstChild("Clara Case")
		if c then c:Destroy() end
		serverToClient:FireClient(player, "Ready")

	elseif eventName == "ShowRobbie" then
		spawnAt("Robbie Banks", "Sidekick Placeholder") -- Reuses sidekick spot? Or Defendant spot? 
		-- Usually defendant lobby has them next to you or across. 
		-- Assuming "Sidekick Placeholder" or specific "Robbie Placeholder". 
		-- Let's use Sidekick for lobby scene as they swap out.
		playCharacterAnimation("Robbie Banks", "115473581709574", true) -- NEW ROBBIE IDLE
		fadeModelTransparency("Robbie Banks", 0, 0.5)
		serverToClient:FireClient(player, "Ready")

	elseif eventName == "HideRobbie" then
		fadeModelTransparency("Robbie Banks", 1, 0.5)
		task.wait(0.5)
		local r = workspace:FindFirstChild("Robbie Banks")
		if r then r:Destroy() end
		serverToClient:FireClient(player, "Ready")

	elseif eventName == "ShowBlackBG" then
		-- Spawn Black BG model locally or move it?
		local bg = game.ReplicatedStorage.Characters:FindFirstChild("Black BG")
		if bg then
			local newBG = bg:Clone()
			newBG.Parent = workspace
			-- Position?? Usually covers camera. 
			-- If it's a model, it might have a set position part.
			-- Or just use UI cover... referencing script used model.
		end
		serverToClient:FireClient(player, "Ready")
	elseif eventName == "HideBlackBG" then
		local bg = workspace:FindFirstChild("Black BG")
		if bg then bg:Destroy() end
		serverToClient:FireClient(player, "Ready")

		-- [[ SETUP LAW OFFICE ]]
	elseif eventName == "SetupLawOffice" then
		clearStage()
		local clara = game.ReplicatedStorage.Characters["Clara Case"]:Clone()
		clara.Parent = workspace
		local cSpot = workspace:FindFirstChild("Clara Placeholder")
		if cSpot then clara:PivotTo(cSpot:GetPivot()) end
		setModelTransparency("Clara Case", 0) 

		if player.Character then
			player.Character.Archivable = true
			local pModel = player.Character:Clone()
			pModel.Name = "PlayerModel_Cutscene"
			pModel.Parent = workspace
			local pSpot = workspace:FindFirstChild("cutscene1 placeholder")
			if pSpot then pModel:PivotTo(pSpot:GetPivot()) end
			playCharacterAnimation("PlayerModel_Cutscene", "107073225451274", true)
		end
		serverToClient:FireClient(player, "OfficeReady")

		-- ========================================================
		-- [[ TRAIN INVESTIGATION ]]
		-- ========================================================

		-- [[ TRAIN: STATION ]]
	elseif eventName == "SetupTrainStation" then
		clearStage()
		spawnAt("Clara Case", "TrainStation Placeholder")
		serverToClient:FireClient(player, "Ready")

		-- [[ TRAIN: LOUNGE ]]
	elseif eventName == "SetupTrainLounge" then
		local phase = args[1] or "Intro"
		clearStage()
		if phase == "Intro" then
			spawnAt("Conductor", "TrainLounge Placeholder")
			spawnAt("Clara Case", "TrainLounge Placeholder") -- Pre-spawn for swapping
			setModelTransparency("Clara Case", 1) -- Hide Clara initially
		elseif phase == "Exploration" then
			local conductor = workspace:FindFirstChild("Conductor")
			if conductor then conductor:Destroy() end
			
			spawnAt("Clara Case", "TrainLounge Placeholder")
			-- spawnAt("Stewie Dent", "TrainLounge Placeholder", CFrame.new(-4, 0, 0)) -- REMOVED BY REQUEST
		elseif phase == "Blackout" then
			spawnAt("Clara Case", "TrainLounge Placeholder")
		end
		serverToClient:FireClient(player, "Ready")

		-- [[ TRAIN: ROOMS ]]
	elseif eventName == "SetupRooms" then
		local phase = args[1] or "Intro"
		clearStage()
		if phase == "Exploration" or phase == "Blackout" then
			spawnAt("RichLady", "Rooms Placeholder")
			spawnAt("Clara Case", "Rooms Placeholder") -- Pre-spawn for swapping
			setModelTransparency("Clara Case", 1)
		end
		serverToClient:FireClient(player, "Ready")

		-- [[ TRAIN: CAFE ]]
	elseif eventName == "SetupCafe" then
		local phase = args[1] or "Intro"
		clearStage()
		if phase == "Exploration" then
			spawnAt("Clara Case", "Cafe Placeholder") -- Pre-spawn
			setModelTransparency("Clara Case", 1)
			-- Cafe usually has Stewie here via map or separate logic? 
			-- Assuming Stewie is handled via map or added later. 
			-- If Stewie is a model, spawn him here:
			spawnAt("Stewie Dent", "Cafe Placeholder") 
		end
		serverToClient:FireClient(player, "Ready")

		-- [[ TRAIN: KITCHEN ]]
	elseif eventName == "SetupKitchen" then
		local phase = args[1] or "Intro"
		clearStage()
		if phase == "Exploration" or phase == "Blackout" then
			spawnAt("Chef", "Kitchen Placeholder")
			spawnAt("Clara Case", "Kitchen Placeholder") -- Pre-spawn
			setModelTransparency("Clara Case", 1)
		end
		serverToClient:FireClient(player, "Ready")

		-- [[ TRAIN: HOT TUB ]]
	elseif eventName == "SetupHotTub" then
		clearStage()
		serverToClient:FireClient(player, "Ready")

		-- [[ HIDE/SHOW ALL ]]
	elseif eventName == "HideAllCharacters" then
		for _, name in pairs(SCENE_MODELS) do setModelTransparency(name, 1) end
		for _, name in pairs(TRAIN_ACTORS) do setModelTransparency(name, 1) end
	elseif eventName == "ShowAllCharacters" then
		for _, name in pairs(SCENE_MODELS) do setModelTransparency(name, 0) end
		for _, name in pairs(TRAIN_ACTORS) do setModelTransparency(name, 0) end

		-- [[ NEW: FOCUS CHARACTER (Auto-Fade System) ]]
	elseif eventName == "FocusCharacter" then
		local targetName = args[1]
		local duration = args[2] or 0.2

		-- List of all character models to manage
		local allModels = {}
		for _, v in pairs(SCENE_MODELS) do table.insert(allModels, v) end
		for _, v in pairs(TRAIN_ACTORS) do table.insert(allModels, v) end

		for _, name in pairs(allModels) do
			if name ~= "Black BG" then -- Ignore non-character scene elements if any
				if name == targetName then
					fadeModelTransparency(name, 0, duration) -- Show Target
				else
					fadeModelTransparency(name, 1, duration) -- Hide Others
				end
			end
		end
	end
end)