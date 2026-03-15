local vnm = require(script.Parent.vnModule)

-- [[ INITIALIZATION ]]
vnm.init() 

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local clientToServer = remoteEvents:WaitForChild("ClientToServer")
local serverToClient = remoteEvents:WaitForChild("ServerToClient")
local guiVariables = require(script.Parent.vnModule.gui.guiVariables)

-- ======================================
-- SYSTEM LINKS (Run Once)
-- ======================================
vnm.linkSubjectToScrollSoundSet({subject = "Me", scrollSoundSetName = "male"})
vnm.linkSubjectToScrollSoundSet({subject = "Clara", scrollSoundSetName = "female"})
vnm.linkSubjectToScrollSoundSet({subject = "Conductor", scrollSoundSetName = "male"})

-- [[ FACE SYSTEM LINKS ]]
vnm.linkSubjectToModel({subject = "Me", modelName = "PlayerModel_Cutscene"})
vnm.linkSubjectToModel({subject = "Clara", modelName = "Clara Case"})
vnm.linkSubjectToModel({subject = "Conductor", modelName = "Conductor"})
vnm.linkSubjectToModel({subject = "Stewie", modelName = "Stewie Dent"})
vnm.linkSubjectToModel({subject = "Lady", modelName = "RichLady"})
vnm.linkSubjectToModel({subject = "Chef", modelName = "Chef"})
vnm.linkSubjectToModel({subject = "Prosecutor", modelName = "Victor Vance"})
vnm.linkSubjectToModel({subject = "???", modelName = "Victor Vance"})

-- Link Subjects to Default Moods (Optional, defaults to "Idle" if not set)
vnm.linkSubjectToMood({subject = "Clara", mood = "Idle"}) 
vnm.linkSubjectToMood({subject = "Conductor", mood = "Idle"})
vnm.linkSubjectToMood({subject = "Stewie", mood = "Idle"})
vnm.linkSubjectToMood({subject = "Lady", mood = "Idle"})
vnm.linkSubjectToMood({subject = "Chef", mood = "Idle"})

-- ======================================
-- STATE VARIABLES
-- ======================================
local currentRoom = "TrainStation" 
local cameraSide = 1 

local flags = {
	-- Phase 1: Intro
	talkedToConductor = false,
	trainDeparted = false,

	-- Phase 2: Exploration
	visitedLounge = false,
	visitedRooms = false,
	visitedCafe = false,
	visitedKitchen = false,

	-- Intro Dialog Flags
	introSeen_Kitchen = false,
	introSeen_Cafe = false,
	introSeen_Rooms = false,

	-- Phase 3: The Incident
	blackoutOccurred = false,

	-- Puzzles
	hasHotTubKey = false,
	unlockedHotTub = false,
	sawBody = false,
	examinedCrimeScene = false,
	chasedWaiter = false,
	detectiveTackle = false
}

local locationCardsSeen = {
	["TrainStation"] = false, ["TrainLounge"] = false, ["Rooms"] = false, 
	["Cafe"] = false, ["Kitchen"] = false, ["HotTub"] = false
}

-- ======================================
-- HELPER: ROOM & CAMERA
-- ======================================
local function showLocationCard(roomName)
	local locationName = ""
	local dateString = "January 24th"
	local timeString = "9:45 AM"

	if roomName == "TrainStation" then locationName = "Grand Central Station"
	elseif roomName == "TrainLounge" then locationName = "Silver Star Express - Lounge"
	elseif roomName == "Rooms" then locationName = "Silver Star Express - Hallway"
	elseif roomName == "Cafe" then locationName = "Silver Star Express - Dining Car"
	elseif roomName == "Kitchen" then locationName = "Silver Star Express - Kitchen"
	elseif roomName == "HotTub" then locationName = "Silver Star Express - Private Spa"
	end

	if flags.trainDeparted then timeString = "10:15 AM" end
	if flags.blackoutOccurred then timeString = "11:30 AM" end

	vnm.dialog({subject = "...", dialog = dateString .. ", " .. timeString})
	vnm.dialog({subject = "...", dialog = "New York"})
	vnm.dialog({subject = "...", dialog = locationName})
end

local function updateSlideButton()
	if currentRoom == "Kitchen" or (currentRoom == "HotTub" and flags.unlockedHotTub) then
		guiVariables.slideButton.Visible = true
	else
		guiVariables.slideButton.Visible = false
	end
end

guiVariables.slideButton.Activated:Connect(function()
	if currentRoom == "Kitchen" then
		if cameraSide == 1 then
			vnm.setCamera({ cameraName = "18", transitionInfo = { type = "tween", time = 1 } })
			cameraSide = 2
		else
			vnm.setCamera({ cameraName = "17", transitionInfo = { type = "tween", time = 1 } })
			cameraSide = 1
		end
	elseif currentRoom == "HotTub" then
		if cameraSide == 1 then
			vnm.setCamera({ cameraName = "20", transitionInfo = { type = "tween", time = 1 } })
			cameraSide = 2
		else
			vnm.setCamera({ cameraName = "19", transitionInfo = { type = "tween", time = 1 } })
			cameraSide = 1
		end
	end
end)

local function checkExplorationComplete()
	if flags.visitedLounge and flags.visitedRooms and flags.visitedCafe and flags.visitedKitchen 
		and flags.introSeen_Kitchen and flags.introSeen_Cafe and flags.introSeen_Rooms then
		return true
	end
	return false
end

-- ======================================
-- HELPER: AUTO DIALOGUE (ENTRANCE EVENTS)
-- ======================================
local function playAutoDialog(roomName)

	-- [[ PHASE 2: EXPLORATION INTROS ]]
	if flags.trainDeparted and not flags.blackoutOccurred then

		if roomName == "Kitchen" and not flags.introSeen_Kitchen then
			vnm.dialog({subject="Clara", dialog="Wow! It smells so good in here!"})
			vnm.dialog({subject="Me", dialog="Don't get any ideas, Clara."})
			vnm.dialog({subject="Clara", dialog="What! No one would notice if I steal a little something..."})

			-- INSTANT SWAP: Clara -> Chef (Remapped to AutoFade)
			vnm.dialog({subject="Chef", dialog="STOP IT RIGHT THERE!"})

			-- INSTANT SWAP: Chef -> Clara
			vnm.dialog({subject="Clara", dialog="Eeek!"})

			-- INSTANT SWAP: Clara -> Chef
			vnm.dialog({subject="Chef", dialog="No passengers in my kitchen! Out! Out!"})
			flags.introSeen_Kitchen = true

		elseif roomName == "Cafe" and not flags.introSeen_Cafe then
			vnm.dialog({subject="Stewie", dialog="O-Oh! H-Hello! Do you require refreshments?"})
			vnm.dialog({subject="Me", dialog="I'm good, thank--"})

			-- INSTANT SWAP: Stewie -> Clara
			vnm.dialog({subject="Clara", dialog="I'll take a tea! And a scone! And maybe those little sandwiches!"})

			-- INSTANT SWAP: Clara -> Stewie
			vnm.dialog({subject="Stewie", dialog="R-Right away, miss! Please don't yell!"})
			vnm.dialog({subject="Me", dialog="(You are making the poor man work harder than he needs to...)"})
			flags.introSeen_Cafe = true

		elseif roomName == "Rooms" and not flags.introSeen_Rooms then
			vnm.dialog({subject="Clara", dialog="Look at this fancy carpet! It's so squishy!"})

			-- INSTANT SWAP: Clara -> Lady
			clientToServer:FireServer("PlayLoopAnim", "RichLady", "118656912444184") -- Impatient Idle
			vnm.dialog({subject="Lady", dialog="Excuse me. Could you be any louder?"})


			-- INSTANT SWAP: Lady -> Clara
			vnm.dialog({subject="Clara", dialog="Oh! Sorry, I didn't see you there."})

			-- INSTANT SWAP: Clara -> Lady
			vnm.dialog({subject="Lady", dialog="Clearly. Some of us pay for peace and quiet."})
			vnm.dialog({subject="Me", dialog="(She seems pleasant...)"})
			flags.introSeen_Rooms = true
		end
	end

	-- [[ PHASE 3: BLACKOUT REACTIONS ]]
	if flags.blackoutOccurred then
		if roomName == "Cafe" then
			clientToServer:FireServer("PlayLoopAnim", "RichLady", "118656912444184") -- Impatient Idle
			vnm.dialog({subject="Lady", dialog="This is unacceptable! My reading light died!"})
			vnm.dialog({subject="Lady", dialog="I had to move here just to see my book!"})
		elseif roomName == "Kitchen" then
			vnm.dialog({subject="Chef", dialog="Ruined! My soufflé is ruined because of the power outage!"})
		end
	end

end

local function changeRoom(newRoom)
	if currentRoom == newRoom then return end
	vnm.addColorCover({color=Color3.new(0,0,0), fadeTime=0.5})
	task.wait(0.5)

	local phase = "Intro"
	if flags.trainDeparted then phase = "Exploration" end
	if flags.blackoutOccurred then phase = "Blackout" end

	if newRoom == "TrainStation" then
		clientToServer:FireServer("SetupTrainStation")
	elseif newRoom == "TrainLounge" then
		clientToServer:FireServer("SetupTrainLounge", phase)
		flags.visitedLounge = true
	elseif newRoom == "Rooms" then
		clientToServer:FireServer("SetupRooms", phase)
		flags.visitedRooms = true
	elseif newRoom == "Cafe" then
		clientToServer:FireServer("SetupCafe", phase)
		flags.visitedCafe = true
	elseif newRoom == "Kitchen" then
		clientToServer:FireServer("SetupKitchen", phase)
		flags.visitedKitchen = true
	elseif newRoom == "HotTub" then
		clientToServer:FireServer("SetupHotTub", phase)
	end

	serverToClient.OnClientEvent:Wait()

	-- CLARA IDLE ANIM
	clientToServer:FireServer("PlayLoopAnim", "Clara Case", "109340273097578")

	if newRoom == "TrainStation" then vnm.setCamera({ cameraName = "13", transitionInfo = { type = "cut" } })

	elseif newRoom == "TrainLounge" then vnm.setCamera({ cameraName = "14", transitionInfo = { type = "cut" } })
	elseif newRoom == "Rooms" then vnm.setCamera({ cameraName = "15", transitionInfo = { type = "cut" } })
	elseif newRoom == "Cafe" then vnm.setCamera({ cameraName = "16", transitionInfo = { type = "cut" } })
	elseif newRoom == "Kitchen" then 
		vnm.setCamera({ cameraName = "17", transitionInfo = { type = "cut" } })
		cameraSide = 1
	elseif newRoom == "HotTub" then 
		vnm.setCamera({ cameraName = "19", transitionInfo = { type = "cut" } })
		cameraSide = 1
	end

	currentRoom = newRoom
	vnm.resetActiveCharacter() -- FIX GHOST FACE: Reset active character tracking on room change
	updateSlideButton()
	vnm.removeColorCover(0.5)

	if locationCardsSeen[newRoom] == false or flags.blackoutOccurred then
		if locationCardsSeen[newRoom] == false then
			showLocationCard(newRoom)
			locationCardsSeen[newRoom] = true
		end
	end

	playAutoDialog(newRoom)
end


-- ======================================
-- SCENE 1: LAW OFFICE
-- ======================================
function Chapter2Intro()
	vnm.addImageCover({ coverName = "Black", fadeTime = 0 })
	clientToServer:FireServer("SetupLawOffice")
	serverToClient.OnClientEvent:Wait()
	vnm.setCamera({ cameraName = "11", transitionInfo = { type = "cut" } })
	clientToServer:FireServer("PlayLoopAnim", "PlayerModel_Cutscene", "126824773606010")



	local playerName = vnm.getStoryVariable("playerName") or "GreenArts"
	vnm.dialog({subject="Me", dialog="*Yawn*..."})
	vnm.removeImageCover(1)
	task.wait(1)
	vnm.dialog({subject="TV", dialog="In other news, are you sick of being stuck in the house all day?"})
	vnm.playSound({soundPath = "sfx/story/lightbulb"})
	vnm.dialog({subject="Me", dialog="!?"})

	vnm.setCamera({ cameraName = "12", transitionInfo = { type = "cut" } })
	vnm.dialog({subject="TV", dialog="Come join us in a one of a kind luxury steam train cruise!"})
	vnm.dialog({subject="Clara", dialog="Ooo! That sounds fun! " .. playerName .. "! We should go there!"})
	vnm.dialog({subject="Me", dialog="I do need a break from work..."})

	clientToServer:FireServer("PlayLoopAnim", "PlayerModel_Cutscene", "107073225451274") 
	vnm.dialog({subject="Me", dialog="Fine, I'm convinced."})


	vnm.playSound({soundPath = "sfx/story/sfx-whoops"})
	clientToServer:FireServer("PlayLoopAnim", "PlayerModel_Cutscene", "125400831802996") 
	vnm.dialog({subject="Me", dialog="(This is going to hurt my wallet...)"})

	clientToServer:FireServer("PlayLoopAnim", "Clara Case", "104857534651045") -- Oops Idle
	vnm.dialog({subject="Clara", dialog="Yay!!!! Steam Train here we come!"})


	vnm.addImageCover({ coverName = "Black", fadeTime = 2 })
	task.wait(2)
end

-- ======================================
-- SCENE 2: THE TRAIN
-- ======================================
function InvestigationScene()
	vnm.stopAudioTrack({track=1})

	-- [[ STATION ]]
	vnm.addImageCover({ coverName = "Black", fadeTime = 0 })
	vnm.setAutoFade(true) -- [[ ENABLE AUTO FADE ]]
	clientToServer:FireServer("SetupTrainStation") 
	serverToClient.OnClientEvent:Wait()
	clientToServer:FireServer("PlayLoopAnim", "Clara Case", "109340273097578") -- Clara Idle
	vnm.setCamera({ cameraName = "13", transitionInfo = { type = "cut" } })

	currentRoom = "TrainStation"
	vnm.removeImageCover(1)
	task.wait(1)

	showLocationCard("TrainStation")
	locationCardsSeen["TrainStation"] = true

	vnm.dialog({subject="Me", dialog="It's freezing out here! Where is the train?"})
	vnm.dialog({subject="Clara", dialog="Look! It's pulling in now! It's huge!"})
	vnm.dialog({subject="Me", dialog="The Silver Star Express... let's hope it's worth the price."})
	vnm.dialog({subject="Clara", dialog="Come on! The Lounge Car is this way!"})

	-- [[ LOUNGE INTRO ]]
	vnm.addImageCover({ coverName = "Black", fadeTime = 0.5 })
	task.wait(0.5)
	clientToServer:FireServer("SetupTrainLounge", "Intro") 
	serverToClient.OnClientEvent:Wait()
	clientToServer:FireServer("PlayLoopAnim", "Clara Case", "109340273097578") -- Clara Idle
	clientToServer:FireServer("FadeModel", "Conductor", 1, 0) -- Hide initially


	vnm.setCamera({ cameraName = "14", transitionInfo = { type = "cut" } })
	currentRoom = "TrainLounge"
	vnm.removeImageCover(0.5)

	showLocationCard("TrainLounge")
	locationCardsSeen["TrainLounge"] = true

	vnm.dialog({subject="Me", dialog="Wow, this really is luxury."})

	-- Fade In Conductor (Auto handled by dialog now)
	-- clientToServer:FireServer("FadeModel", "Conductor", 0, 0.5) 
	vnm.dialog({subject="Conductor", dialog="Welcome aboard the Silver Star Express!"})


	local investigating = true

	while investigating do
		-- [[ CHECK: BODY DISCOVERY TRIGGER (HotTub Entry) ]]
		if currentRoom == "HotTub" and flags.blackoutOccurred and not flags.sawBody then
			vnm.dialog({subject="Me", dialog="It's.. It's..."})
			vnm.setCamera({ cameraName = "21", transitionInfo = { type = "cut" } }) 
			vnm.dialog({subject="Clara", dialog="AHHHHH! A BODY! HELP! HELP!"})
			vnm.setCamera({ cameraName = "19", transitionInfo = { type = "cut" } }) 
			vnm.dialog({subject="Me", dialog="He's dead. Stabbed..."})

			-- Blackout & Transition
			vnm.addImageCover({ coverName = "Black", fadeTime = 0.5 })
			task.wait(0.5)

			vnm.titleCard({text = "1 Hour Later", duration = 2.0})

			flags.sawBody = true
			changeRoom("TrainLounge") 

			vnm.removeImageCover(0.5)
			vnm.dialog({subject="Me", dialog="...What just happened?"})
		end

		updateSlideButton() 
		local action = vnm.investigationMenu() 

		-- ====================================================
		-- ACTION: TALK
		-- ====================================================
		if action == "Talk" then

			-- [[ PHASE 1: INTRO (TALK TO CONDUCTOR) ]]
			if currentRoom == "TrainLounge" and not flags.trainDeparted then
				clientToServer:FireServer("FadeModel", "Conductor", 0, 0.5) -- Show Conductor
				clientToServer:FireServer("FadeModel", "Clara Case", 1, 0) -- Ensure Clara is HIDDEN until she speaks

				local options = { 
					{text="About the train...", id="About"}, 
					{text="Who are you?", id="Who"},
					{text="When do we leave?", id="Leave"}
				}
				local topic = vnm.enterTalkMode(options)

				if topic == "About" then
					vnm.dialog({subject="Me", dialog="So, about the train..."})
					vnm.dialog({subject="Conductor", dialog="Ah, the Silver Star! Built in 1920, fully restored to its former glory."})
					vnm.dialog({subject="Conductor", dialog="It features a 5-star kitchen, a lounge, and private suites."})

					-- REPLACE: Conductor -> Clara
					clientToServer:FireServer("ReplaceModel", "Conductor", "Clara Case")

					vnm.dialog({subject="Clara", dialog="It looks brand new!"})

					-- REPLACE: Clara -> Conductor
					clientToServer:FireServer("ReplaceModel", "Clara Case", "Conductor")

					vnm.dialog({subject="Conductor", dialog="We polish the brass daily, Miss."})

				elseif topic == "Who" then
					vnm.dialog({subject="Me", dialog="Who are you exactly?"})
					vnm.dialog({subject="Conductor", dialog="I am the Conductor. I ensure order and luxury for our guests."})

					-- REPLACE: Conductor -> Clara
					clientToServer:FireServer("ReplaceModel", "Conductor", "Clara Case")

					vnm.dialog({subject="Clara", dialog="A real train conductor! Like in the movies!"})

					-- REPLACE: Clara -> Conductor
					clientToServer:FireServer("ReplaceModel", "Clara Case", "Conductor")

					vnm.dialog({subject="Conductor", dialog="Ahem. Yes. Quite."})

				elseif topic == "Leave" then
					vnm.dialog({subject="Me", dialog="When do we leave?"})
					vnm.dialog({subject="Conductor", dialog="Right now. Please verify your tickets."})

					-- REPLACE: Conductor -> Clara
					clientToServer:FireServer("ReplaceModel", "Conductor", "Clara Case")

					vnm.dialog({subject="Clara", dialog="I can't wait! I'm so excited!"})


					-- TRIGGER DEPARTURE
					vnm.addImageCover({ coverName = "Black", fadeTime = 0.5 })
					task.wait(0.5)
					vnm.titleCard({text = "*CHOO CHOO*", duration = 1.5})

					flags.trainDeparted = true
					clientToServer:FireServer("SetupTrainLounge", "Exploration") 
					serverToClient.OnClientEvent:Wait()
					
					-- Restore Clara's Idle Animation
					clientToServer:FireServer("PlayLoopAnim", "Clara Case", "109340273097578")

					vnm.removeImageCover(0.5)

					-- Ensure Clara is shown (Exploration Start)
					clientToServer:FireServer("FadeModel", "Clara Case", 0, 0)
					vnm.dialog({subject="Clara", dialog="We're moving! Let's explore the train!"})
				end

				-- [[ PHASE 2: EXPLORATION (TALK TO CLARA & GUESTS) ]]
			elseif flags.trainDeparted and not flags.blackoutOccurred then

				if currentRoom == "TrainLounge" then
					local options = {{text="What to do", id="What"}, {text="Any ideas?", id="Ideas"}}
					local topic = vnm.enterTalkMode(options)
					if topic then
						vnm.dialog({subject="Clara", dialog="Let's check out the other cars! I want to see the kitchen!"})
					end

				elseif currentRoom == "Rooms" then -- RICH LADY
					local options = {{text="The Train", id="Train"}, {text="Who are you?", id="Who"}}
					local topic = vnm.enterTalkMode(options)
					if topic == "Train" then
						vnm.dialog({subject="Me", dialog="Enjoying the ride?"})
						vnm.dialog({subject="Lady", dialog="Hardly. The engine is too loud."})

						-- REPLACE: Lady -> Clara
						clientToServer:FireServer("ReplaceModel", "RichLady", "Clara Case")
						vnm.dialog({subject="Clara", dialog="You need to be more positive!"})

						-- REPLACE: Clara -> Lady
						clientToServer:FireServer("ReplaceModel", "Clara Case", "RichLady")
						vnm.dialog({subject="Lady", dialog="QUIET!"})

						-- REPLACE: Lady -> Clara
						clientToServer:FireServer("ReplaceModel", "RichLady", "Clara Case")
						vnm.dialog({subject="Clara", dialog="Ahh!"})
						vnm.dialog({subject="Clara", dialog="Why is she so mean!"})
						vnm.dialog({subject="Me", dialog="(Why are you asking me?)"})

						-- REPLACE: Clara -> Lady
						clientToServer:FireServer("ReplaceModel", "Clara Case", "RichLady")

					elseif topic == "Who" then
						vnm.dialog({subject="Me", dialog="May I ask your name?"})
						vnm.dialog({subject="Lady", dialog="No. You may not."})
					end

				elseif currentRoom == "Cafe" then -- STEWIE
					local options = {{text="Work", id="Work"}}
					local topic = vnm.enterTalkMode(options)
					if topic == "Work" then
						vnm.dialog({subject="Me", dialog="Busy day?"})
						vnm.dialog({subject="Stewie", dialog="Y-Yes! So many orders! I hope I don't drop anything!"})
					end

				elseif currentRoom == "Kitchen" then -- CHEF
					local options = {{text="The Menu", id="Menu"}}
					local topic = vnm.enterTalkMode(options)
					if topic == "Menu" then
						vnm.dialog({subject="Chef", dialog="Today we serve French Cuisine! No substitutions!"})
					end
				end

				-- [[ PHASE 3: POST-BLACKOUT (TALK) ]]
			elseif flags.blackoutOccurred then

				local bOptions = {{text="What happened?", id="What"}, {text="The Blackout", id="Blackout"}}

				if currentRoom == "Cafe" then 
					local topic = vnm.enterTalkMode(bOptions)
					if topic then
						vnm.dialog({subject="Lady", dialog="The lights just died! I was in the middle of a chapter!"})
						vnm.dialog({subject="Lady", dialog="I came here because the windows are larger."})
					end

				elseif currentRoom == "Kitchen" then 
					local topic = vnm.enterTalkMode(bOptions)
					if topic then
						vnm.dialog({subject="Chef", dialog="The oven timers reset! The temperature dropped!"})
						vnm.dialog({subject="Chef", dialog="This is a culinary disaster!"})
					end
				end
			end

			-- ====================================================
			-- ACTION: MOVE
			-- ====================================================
		elseif action == "Move" then
			if not flags.trainDeparted then
				vnm.dialog({subject="Me", dialog="(We haven't even left the station yet. I should talk to the Conductor first.)"})
			else
				local locations = {}
				if currentRoom == "TrainLounge" then
					locations["Rooms"] = {ImageName="RoomsBG"}
					locations["Cafe"] = {ImageName="CafeBG"}
				elseif currentRoom == "Cafe" then
					locations["TrainLounge"] = {ImageName="LoungeBG"}
					locations["Kitchen"] = {ImageName="KitchenBG"}
				elseif currentRoom == "Kitchen" then
					locations["Cafe"] = {ImageName="CafeBG"}
				elseif currentRoom == "Rooms" then
					locations["TrainLounge"] = {ImageName="LoungeBG"}
					if flags.unlockedHotTub then locations["HotTub"] = {ImageName="HotTubBG"} end
				elseif currentRoom == "HotTub" then
					locations["Rooms"] = {ImageName="RoomsBG"}
				end
				local newLoc = vnm.enterMoveMode(locations)
				if newLoc then changeRoom(newLoc) end
			end

			-- ====================================================
			-- ACTION: EXAMINE
			-- ====================================================
		elseif action == "Examine" then
			-- Dynamic Actor Switching Helper
			local currentExamineActor = nil
			local function switchActor(newActor)
				if currentExamineActor == newActor then return end

				-- Hide old actor (only if they aren't naturally in this room)
				if currentExamineActor then
					if not (currentRoom == "TrainLounge" and currentExamineActor == "Conductor" and not flags.trainDeparted)
						and not (currentRoom == "Cafe" and currentExamineActor == "Stewie Dent")
						and not (currentRoom == "Kitchen" and currentExamineActor == "Chef")
						and not (currentRoom == "Rooms" and currentExamineActor == "RichLady") then
						clientToServer:FireServer("FadeModel", currentExamineActor, 1, 0.2)
						task.wait(0.2)
					end
				end

				-- Show new actor
				if newActor then
					clientToServer:FireServer("FadeModel", newActor, 0, 0.2)
				end
				currentExamineActor = newActor
			end

			-- [[ EXAMINE LOOP ]]
			while true do
				local itemID = vnm.enterExamineMode()

				if itemID == "Exit" then
					break
				end

				local found = false

				-- [[ 1. CHARACTERS ]] --
				if itemID == "Clara Case" then
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="Is there something on my face? Is it crumbs?"})
					vnm.dialog({subject="Me", dialog="No, you're fine. Just checking if you're holding up."})
					vnm.dialog({subject="Clara", dialog="I was born ready! Let's find some clues!"})
					switchActor(nil) -- Auto-Hide
					found = true
				elseif itemID == "Conductor" then
					switchActor("Clara Case")
					vnm.dialog({subject="Me", dialog="He stands so still. It's almost unnatural."})
					vnm.dialog({subject="Clara", dialog="Maybe he's a robot! A Steam-Powered Automaton Conductor!"})
					vnm.dialog({subject="Me", dialog="He's just breathing very quietly, Clara."})
					switchActor(nil) -- Auto-Hide
					found = true
				elseif itemID == "Stewie Dent" then
					switchActor("Clara Case")
					vnm.dialog({subject="Me", dialog="He's shaking like a leaf."})
					vnm.dialog({subject="Clara", dialog="Maybe he's vibrating with excitement?"})
					vnm.dialog({subject="Me", dialog="No, that is the frequency of pure terror."})
					switchActor(nil) -- Auto-Hide
					found = true
				elseif itemID == "RichLady" then
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="Look at that hat! It's huge!"})
					vnm.dialog({subject="Me", dialog="Shh! She'll hear you."})
					vnm.dialog({subject="Clara", dialog="It's like a satellite dish. Maybe she gets cable on that thing."})
					vnm.dialog({subject="Me", dialog="Please stop before we get sued."})
					switchActor(nil) -- Auto-Hide
					found = true
				elseif itemID == "Chef" then
					switchActor("Clara Case")
					vnm.dialog({subject="Me", dialog="He looks intense."})
					vnm.dialog({subject="Clara", dialog="He's fighting that dough like it owes him money!"})
					vnm.dialog({subject="Me", dialog="It's a battle of wills. I think the dough is winning."})
					switchActor(nil) -- Auto-Hide
					found = true
				end

				-- [[ 2. LOUNGE ]] --
				if itemID == "TrainSeats" then
					switchActor(nil) -- Me speaks first
					vnm.dialog({subject="Me", dialog="Genuine leather seats. Very expensive."})
					switchActor("Clara Case") -- Clara pops in
					vnm.dialog({subject="Clara", dialog="I bet if I bounce on them, I'd fly right into the ceiling!"})
					vnm.dialog({subject="Me", dialog="Please do not test that theory."})
					vnm.dialog({subject="Clara", dialog="Boing! Boing!"})
					vnm.dialog({subject="Me", dialog="I'm pretending I don't know you."})
					switchActor(nil) -- Auto-Hide
					found = true
				end

				-- [[ 3. KITCHEN ]] --
				if itemID == "Fridge" then
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="Ooh! A giant metal box of mystery!"})
					vnm.dialog({subject="Me", dialog="It's a fridge, Clara."})
					vnm.dialog({subject="Clara", dialog="It could be a portal to the land of cold snacks!"})
					vnm.dialog({subject="Me", dialog="It's locked. The Chef is glaring at us."})
					switchActor(nil) -- Auto-Hide
					found = true
				elseif itemID == "Microwave" then
					switchActor(nil)
					vnm.dialog({subject="Me", dialog="A microwave? On a steam train?"})
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="It's steam-powered! Just kidding."})
					vnm.dialog({subject="Me", dialog="It feels out of place... an anachronism?"})
					vnm.dialog({subject="Clara", dialog="Don't use big words, it makes my head spin."})
					switchActor(nil) -- Auto-Hide
					found = true
				elseif itemID == "Ovens" then
					switchActor(nil)
					vnm.dialog({subject="Me", dialog="Industrial ovens. Hot."})
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="Imagine how many pizzas you could fit in there!"})
					vnm.dialog({subject="Me", dialog="At least twenty."})
					vnm.dialog({subject="Clara", dialog="We need to buy one for the office!"})
					switchActor(nil) -- Auto-Hide
					found = true
				elseif (itemID == "Dishwasher" or itemID == "DishwasherwithHotTubKey") and not flags.hasHotTubKey then
					switchActor(nil)
					vnm.dialog({subject="Me", dialog="An industrial dishwasher."})
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="I bet I could fit inside that!"})
					vnm.dialog({subject="Me", dialog="Clara, absolutely not."})
					vnm.dialog({subject="Clara", dialog="It would be like a water park ride! Wheeee!"})
					switchActor(nil) -- Auto-Hide
					found = true
				end

				-- [[ 4. CAFE ]] --
				if itemID == "DiningTable" then
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="This table is fancier than my whole apartment."})
					vnm.dialog({subject="Me", dialog="Don't scratch it, or we'll have to mortgage your apartment."})
					vnm.dialog({subject="Clara", dialog="I'll just... hover my hands over it respectfully."})
					switchActor(nil) -- Auto-Hide
					found = true
				elseif itemID == "DiningChairs" then
					switchActor(nil)
					vnm.dialog({subject="Me", dialog="It's a chair."})
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="It's a *throne*! King 'PlayerName' and Queen Clara!"})
					vnm.dialog({subject="Me", dialog="I am not playing make-believe in the dining car."})
					switchActor(nil) -- Auto-Hide
					found = true
				elseif itemID == "FoodPlate" then
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="Leftover crumbs! Evidence!"})
					vnm.dialog({subject="Me", dialog="Evidence that someone ate a croissant?"})
					vnm.dialog({subject="Clara", dialog="Exactly! The plot thickens! The 'Case of the Missing Pastry'!"})
					vnm.dialog({subject="Me", dialog="I think we have bigger fish to fry."})
					switchActor(nil) -- Auto-Hide
					found = true
				end

				-- [[ 5. ROOMS ]] --
				if itemID == "RoomDoor" then
					switchActor(nil)
					vnm.dialog({subject="Me", dialog="That's my room."})
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="Can we order room service?"})
					vnm.dialog({subject="Me", dialog="I'm not paying $50 for a club sandwich."})
					vnm.dialog({subject="Clara", dialog="But it comes with a tiny pickle!"})
					switchActor(nil) -- Auto-Hide
					found = true
				end

				-- [[ 6. PUZZLE / PLOT ITEMS ]] --
				if itemID == "HotTubDoor" and not flags.hasHotTubKey then
					switchActor(nil)
					vnm.dialog({subject="Me", dialog="It's locked tight. 'Private Spa'."})
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="Maybe if we say 'Open Sesame'?"})
					vnm.dialog({subject="Me", dialog="..."})
					vnm.dialog({subject="Clara", dialog="Open Sesame!... Nope."})
					vnm.dialog({subject="Me", dialog="We need a key, Clara."})
					switchActor(nil) -- Auto-Hide
					found = true
				end

				-- KEY PUZZLE (BLACKOUT)
				if flags.blackoutOccurred and currentRoom == "Kitchen" and (itemID == "DishwasherwithHotTubKey" or itemID == "Counter") then
					if not flags.hasHotTubKey then
						switchActor("Chef")
						vnm.dialog({subject="Chef", dialog="Hey! Hands off my equipment!"})
						switchActor(nil)
						vnm.dialog({subject="Me", dialog="Just checking around... wait, what's this?"})
						vnm.addEvidence({id="HotTubKey"})
						vnm.dialog({subject="Me", dialog="A key? 'Private Spa'..."})
						vnm.dialog({subject="...", dialog="[Hot Tub Key Added to Evidence]"})
						flags.hasHotTubKey = true
						found = true
					end
				end

				-- UNLOCKING DOOR (BLACKOUT)
				if flags.blackoutOccurred and currentRoom == "Rooms" and itemID == "HotTubDoor" then
					if flags.hasHotTubKey and not flags.unlockedHotTub then
						switchActor(nil)
						vnm.playSound({soundPath = "sfx/story/unlock"})
						vnm.dialog({subject="Me", dialog="The key fits! Unlocking the door..."})
						flags.unlockedHotTub = true
						found = true
					elseif not flags.hasHotTubKey then
						switchActor(nil)
						vnm.dialog({subject="Me", dialog="It's locked tight."})
						found = true
					end
				end

				-- [[ 7. CRIME SCENE (HOT TUB) ]]
				if currentRoom == "HotTub" and flags.sawBody then
					if itemID == "HotTub" or itemID == "Body" or itemID == "Victim" then
						switchActor(nil)
						vnm.dialog({subject="Me", dialog="The victim... he was killed during the blackout."})
						switchActor("Clara Case")
						vnm.dialog({subject="Clara", dialog="Wait, look at this! Are those... bloody footprints leading out?"})
						switchActor(nil)
						vnm.dialog({subject="Me", dialog="You're right. We should follow them."})
						vnm.dialog({subject="...", dialog="[Crime Scene Examined]"})
						flags.examinedCrimeScene = true
						found = true
					end
				end

				-- DEFAULT FALLBACK
				if not found and itemID ~= "Exit" then
					switchActor(nil)
					vnm.dialog({subject="Me", dialog="I see nothing interesting about the " .. itemID .. "."})
					switchActor("Clara Case")
					vnm.dialog({subject="Clara", dialog="Really? It looks suspicious to me!"})
					vnm.dialog({subject="Me", dialog="Everything looks suspicious to you."})
					switchActor(nil) -- Auto-Hide
				end
			end -- END WHILE LOOP

			-- [[ EXIT EXAMINE MODE ]]
			-- Fade out/Teleport Down last displayed actor
			if currentExamineActor then
				clientToServer:FireServer("FadeModel", currentExamineActor, 1, 0.2)
				clientToServer:FireServer("MoveModel", currentExamineActor, "TrainLounge Placeholder", CFrame.new(0, -50, 0))
			end

			-- Restore Room Actors
			if currentRoom == "TrainLounge" and not flags.trainDeparted then
				clientToServer:FireServer("MoveModel", "Conductor", "TrainLounge Placeholder", CFrame.new(0, 0, 0)) -- Move Back
				clientToServer:FireServer("FadeModel", "Conductor", 0, 0.5) -- Show Conductor

				clientToServer:FireServer("FadeModel", "Clara Case", 1, 0) -- Hide Clara FIRST (0s = Instant)
				task.wait(0.05) -- Ensure processed
			elseif currentRoom == "Cafe" and not flags.blackoutOccurred then
			    clientToServer:FireServer("MoveModel", "Stewie Dent", "Cafe Placeholder", CFrame.new(0, 0, 0))
				clientToServer:FireServer("FadeModel", "Stewie Dent", 0, 0.5)
			elseif currentRoom == "Kitchen" and not flags.blackoutOccurred then
			    clientToServer:FireServer("MoveModel", "Chef", "Kitchen Placeholder", CFrame.new(0, 0, 0))
				clientToServer:FireServer("FadeModel", "Chef", 0, 0.5)
			elseif currentRoom == "Rooms" and not flags.blackoutOccurred then
			    clientToServer:FireServer("MoveModel", "RichLady", "Rooms Placeholder", CFrame.new(0, 0, 0))
				clientToServer:FireServer("FadeModel", "RichLady", 0, 0.5)
			end
		end

		-- ====================================================
		-- CHECK: BLACKOUT EVENT TRIGGER
		-- ====================================================
		if flags.trainDeparted and not flags.blackoutOccurred and currentRoom == "TrainLounge" and checkExplorationComplete() then

			vnm.dialog({subject="Clara", dialog="This train is amazing! Did you see the--"})

			vnm.addImageCover({ coverName = "Black", fadeTime = 0.1 }) 
			vnm.stopAudioTrack({track=1}) 

			vnm.dialog({subject="Clara", dialog="Eek! The lights!"})
			vnm.dialog({subject="Conductor", dialog="Ladies and Gentlemen, please remain calm!"})
			vnm.dialog({subject="Conductor", dialog="Just a minor fuse malfunction!"})
			vnm.dialog({subject="Me", dialog="(The train is stopping... this feels ominous.)"})

			task.wait(4)

			vnm.removeImageCover(0.5)
			vnm.playSound({soundPath = "bgm/InvestigationSuspense", track = 1, fade=true})

			flags.blackoutOccurred = true

			for k,v in pairs(locationCardsSeen) do locationCardsSeen[k] = false end
			showLocationCard("TrainLounge") 
			locationCardsSeen["TrainLounge"] = true

			clientToServer:FireServer("SetupTrainLounge", "Blackout") 
			serverToClient.OnClientEvent:Wait()

			vnm.dialog({subject="Me", dialog="Is everyone okay?"})
			vnm.dialog({subject="Clara", dialog="I'm okay... what happend?"})
			vnm.dialog({subject="Me", dialog="I dont know... Lets find out."})
		end

		-- ====================================================
		-- CHECK: WAITER CHASE EVENT TRIGGER
		-- ====================================================
		if currentRoom == "Rooms" and flags.examinedCrimeScene and not flags.chasedWaiter then
			vnm.dialog({subject="Me", dialog="The footprints lead here..."})
			
			-- Show Stewie Dent
			clientToServer:FireServer("MoveModel", "Stewie Dent", "Rooms Placeholder", CFrame.new(0, 0, 0))
			clientToServer:FireServer("FadeModel", "Stewie Dent", 0, 0.5)
			
			vnm.dialog({subject="Stewie", dialog="I-It's not what it looks like! I didn't do it!"})
			vnm.dialog({subject="Clara", dialog="Stewie! You have blood all over your hands!"})
			vnm.dialog({subject="Stewie", dialog="Eeeek! Stay away from me!"})
			
			clientToServer:FireServer("FadeModel", "Stewie Dent", 1, 0.5)
			vnm.dialog({subject="Me", dialog="He's making a run for the Lounge! After him!"})
			
			flags.chasedWaiter = true
			changeRoom("TrainLounge")
		end

		-- ====================================================
		-- CHECK: DETECTIVE TACKLE EVENT TRIGGER
		-- ====================================================
		if currentRoom == "TrainLounge" and flags.chasedWaiter and not flags.detectiveTackle then
			flags.detectiveTackle = true
			
			clientToServer:FireServer("MoveModel", "Stewie Dent", "TrainLounge Placeholder", CFrame.new(0, 0, 0))
			clientToServer:FireServer("FadeModel", "Stewie Dent", 0, 0)
			
			vnm.dialog({subject="Stewie", dialog="Let me go! Let me go!"})
			vnm.dialog({subject="Me", dialog="Stop right there, Stewie!"})
			
			vnm.playSound({soundPath = "sfx/story/smack"})
			clientToServer:FireServer("PlayLoopAnim", "Stewie Dent", "125400831802996") 

			vnm.dialog({subject="???", dialog="Gotcha!"})
			vnm.dialog({subject="Stewie", dialog="Oof!"})
			vnm.dialog({subject="???", dialog="Going somewhere in a hurry, buddy? With blood on your hands, no less?"})
			vnm.dialog({subject="Me", dialog="Who are you?"})
			vnm.dialog({subject="Detective", dialog="Just a concerned passenger. And a detective, unofficially. Name's Vance."})
			vnm.dialog({subject="Detective", dialog="Seems our waiter here has some explaining to do."})
			vnm.dialog({subject="Stewie", dialog="I told you, I didn't do it! It was an accident! I just found him like that!"})
			vnm.dialog({subject="Detective", dialog="Save it for the Conductor. Or better yet, the detention center."})
			vnm.dialog({subject="Detective", dialog="Come on, pal. We're going for a walk."})
			
			clientToServer:FireServer("FadeModel", "Stewie Dent", 1, 0.5)

			vnm.dialog({subject="Clara", dialog="Wow... He was so cool..."})
			vnm.dialog({subject="Me", dialog="Well... I guess that's our suspect caught. But something tells me it's not that simple."})

			investigating = false
			vnm.addImageCover({ coverName = "Black", fadeTime = 2 })
			task.wait(2)
			vnm.titleCard({text = "To Be Continued...", duration = 3.0})
		end

	end -- End of while loop
end -- End of function

-- ======================================
-- REGISTRATION
-- ======================================
vnm.registerScene({ sceneName = "Chapter2Intro", sceneFunction = Chapter2Intro })
vnm.registerScene({ sceneName = "InvestigationScene", sceneFunction = InvestigationScene })

vnm.registerChapter({
	chapterName = "The Clockwork Turnabout",
	chapterIndex = 1,
	scenes = {"Chapter2Intro", "InvestigationScene"}
})