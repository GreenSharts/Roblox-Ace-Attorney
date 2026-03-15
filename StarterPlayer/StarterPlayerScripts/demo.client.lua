local vnm = require(script.Parent.vnModule) -- Retrieves the main script for the visual novel engine.
vnm.init() -- Starts up the visual novel engine.

-- CHAPTER 1
function demo1()
	vnm.titleCard({
		text = "Bonus title card!",
		duration = 3,
	})
	vnm.setBackground({backgroundName = "baseplate"})
	vnm.playSound({soundPath = "bgm/calm", track = 1})
	local narratorSprite = vnm.createSprite({
		name = "Narrator",
		defaultImageName = "dummy",
	})
	task.wait(3)
	vnm.dialog({subject = "Narrator", dialog = "Oh, hey there! What's your <b>name?</b>"})
	local playerName = vnm.promptTextInput({placeholderText = "Name", maxCharacters = 20, variableName = "playerName"})
	vnm.dialog({subject = "Narrator", dialog = `Nice to meet you, {playerName}!`})
	vnm.dialog({subject = "Narrator", dialog = "Hey, which of these colors do you like the most: Red, green, or blue?"})
	vnm.dialog({dialog = "What color should I pick?", scrollSoundSetName = "none"})
	local choice = vnm.promptChoice({choices = {"Red", "Green", "Blue"}, variableName = "favoriteColor"})
	if choice == 1 then
		vnm.dialog({subject = "You", dialog = "I like red."})
	elseif choice == 2 then
		vnm.dialog({subject = "You", dialog = "I like green."})
	elseif choice == 3 then
		vnm.dialog({subject = "You", dialog = "I like blue."})
	end
	vnm.dialog({subject = "Narrator", dialog = "You should see one option available in the next choice, depending on which color you picked!"})
	vnm.promptChoice({
		choices = {"Red option", "Green option", "Blue option"},
		choicesUnlocked = {choice == 1, choice == 2, choice == 3},
		lockedTexts = {"Locked: Didn't choose red", "Locked: Didn't choose green", "Locked: Didn't choose blue"},
		variableName = "favoriteColor"
	})
	vnm.addImageCover({coverName = "curtains", fadeTime = 0.5})
	vnm.dialog({subject = "Narrator", dialog = "Check out these curtains!"})
	vnm.removeImageCover(0.5)
	vnm.dialog({subject = "Narrator", dialog = "Alright, I'm tired of them now."})
	vnm.dialog({subject = "Narrator", dialog = "Did you know I can say something here..."})
	vnm.dialog({subject = "Narrator", dialog = "\n...And then say more without clearing the previous text?", append = true})
	vnm.dialog({subject = "Narrator", dialog = "Let's show off some premade animations!"})
	narratorSprite:shake()
	vnm.dialog({subject = "Narrator", dialog = "Shake!"})
	narratorSprite:jump()
	vnm.dialog({subject = "Narrator", dialog = "Hop!"})
	vnm.dialog({subject = "Narrator", dialog = "Hmm... what feature should I show off next-", waitForAdvanceInput = false})
	vnm.stopAudioTrack({track = 1, fade = false})
	local gnomeSprite = vnm.createSprite({
		name = "Gnome",
		defaultImageName = "gnome",
		allowAutoPosition = false,
		defaultPosition = UDim2.fromScale(-1, 0.9),
	})
	vnm.exitStage({spriteName = "Gnome", transitionType = "slideRight"})
	narratorSprite:setPositionOffset(UDim2.fromOffset(-100, 0), TweenInfo.new(.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
	vnm.dialog({subject = "Narrator", dialog = "Whoa!"})
	narratorSprite:setPositionOffset(UDim2.fromOffset(0, 0), TweenInfo.new(.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
	vnm.dialog({subject = "Narrator", dialog = "What was that? Did you see that?"})
	vnm.dialog({subject = "Narrator", dialog = "We gotta get out of here!"})
	vnm.setBackground({backgroundName = "geomijulEntrance", fadeTime = 0.5})
	task.wait(0.5)
	vnm.dialog({subject = "Narrator", dialog = "That was close..."})
end

function demo2()
	vnm.setBackground({backgroundName = "geomijulEntrance"})
	vnm.playSound({soundPath = "bgm/suspense", track = 1, fade = true})
	vnm.linkSubjectToPortrait({subject = "The First Noob", portraitName = "noob"})
	local narratorSprite = vnm.createSprite({
		name = "Narrator",
		defaultImageName = "dummy",
		autoPosition = 0,
	})
	vnm.dialog({subject = "Narrator", dialog = "Huh, where are we?"})
	local noobSprite = vnm.createSprite({
		name = "The First Noob",
		defaultImageName = "noob",
		autoPosition = 1,
		transitionType = "slideFromRight",
	})
	vnm.dialog({subject = "The First Noob", dialog = "You're at Noob HQ."})
	local carterSprite = vnm.createSprite({
		name = "Carter",
		defaultImageName = "carter",
		autoPosition = -1,
		transitionType = "slideFromLeft",
	})
	vnm.dialog({subject = "Carter", dialog = "Hey, is this Noob HQ?"})
	vnm.dialog({subject = "The First Noob", dialog = "That's right."})
	vnm.dialog({subject = "Carter", dialog = "I need to get some information."})
	vnm.dialog({subject = "The First Noob", dialog = "You're gonna have to get through me first."})
	carterSprite:setImage("carterAnnoyed")
	vnm.playSound({soundPath = "bgm/action", track = 1, fade = true})
	vnm.emphasize({"Carter", "The First Noob"})
	noobSprite:shake()
	carterSprite:shake()
	vnm.dialog({subject = "Both", spriteToEmphasize = "none", dialog = "Bring it on!"})
	vnm.dialog({dialog = "What the heck is going on?"})
	vnm.addColorCover({color = Color3.new(0, 0, 0), fadeTime = 0.1})
	vnm.scheduleCue("CRASH!", function()
		vnm.playSound({soundPath = "sfx/story/punchLight"})
		vnm.shake({intensity = 2, duration = .2})
	end)
	vnm.scheduleCue("BANG!", function()
		vnm.playSound({soundPath = "sfx/story/punchMedium"})
		vnm.shake({intensity = 5, duration = .2})
	end)
	vnm.scheduleCue("POW!", function()
		vnm.playSound({soundPath = "sfx/story/punchHeavy1"})
		vnm.shake({intensity = 10, duration = .2})
	end)
	vnm.scheduleCue("POW!", function()
		vnm.playSound({soundPath = "sfx/story/punchHeavy2"})
		vnm.shake({intensity = 15, duration = .2})
	end)
	vnm.dialog({dialog = [[CRASH! BANG! POW! POW!]], skippable = false})
	vnm.removeColorCover(0.5)
	carterSprite:setImage("carterHurt")
	vnm.dialog({subject = "Carter", dialog = "Owww..."})
	vnm.dialog({subject = "The First Noob", dialog = "Come back when you're stronger."})
	vnm.dialog({subject = "Narrator", dialog = "What a fight!"})
	
	local favoriteColor = vnm.getStoryVariable("favoriteColor")
	local favoriteColorString
	if favoriteColor ~= nil then
		if favoriteColor == 1 then
			favoriteColorString = "red"
		elseif favoriteColor == 2 then
			favoriteColorString = "green"
		elseif favoriteColor == 3 then
			favoriteColorString = "blue"
		end
		vnm.dialog({subject = "Narrator", dialog = `By the way, I remember your favorite color is {favoriteColorString}!`})
	else
		vnm.dialog({subject = "Narrator", dialog = "I would've told you your favorite color here, but you didn't play the first part..."})
	end
	
	local playerName = vnm.getStoryVariable("playerName")
	if playerName ~= nil then
		vnm.dialog({subject = "Narrator", dialog = `And that your name is {playerName}!`})
	else
		vnm.dialog({subject = "Narrator", dialog = "And I would've told you your name here, but you didn't play the first part..."})
	end
end

function spriteActivationDemo()
	vnm.setBackground({backgroundName = "baseplate"})
	vnm.playSound({soundPath = "bgm/calm", track = 1})
	local narratorSprite = vnm.createSprite({
		name = "Narrator",
		defaultImageName = "dummy",
		interactable = true,
	})
	vnm.dialog({subject = "Narrator", dialog = "Click on me to continue!"})
	vnm.hideDialogBox()
	vnm.deemphasize()
	local activated = false
	local disconnect = narratorSprite:onActivated(function()
		activated = true
	end)
	repeat task.wait()
	until activated
	disconnect()
	vnm.dialog({subject = "Narrator", dialog = "You did it!"})
end

function longDialogTest()
	vnm.dialog({
		scrollSpeed = 4,
		dialog = [[Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam consectetur nisi non ante aliquam ultrices. Donec a odio non dolor tristique mattis. In condimentum vestibulum risus, id iaculis sapien venenatis nec. Nunc pharetra augue in vehicula pharetra. Pellentesque euismod luctus dolor vel placerat. Donec ultricies lorem nec dui sodales, nec pulvinar magna malesuada. Fusce vel diam sed nibh ultrices blandit quis vitae nunc. Proin eget lorem et elit accumsan ullamcorper. Suspendisse auctor risus tellus, vel ultrices neque ultricies non. Integer dignissim malesuada pellentesque. Fusce mattis purus eros, nec sollicitudin mauris mattis non. Vestibulum ac ligula enim. Etiam at nisi eu metus luctus sollicitudin. Suspendisse sit amet lacus magna. Morbi elementum convallis odio non consectetur. Phasellus a justo non magna bibendum tempor. Nam id eleifend diam.]]
	})
end

function animationTest()
	vnm.setBackground({backgroundName = "baseplate"})
	local narratorSprite = vnm.createSprite({
		name = "Narrator",
		defaultImageName = "dummy",
	})
	vnm.dialog({subject = "Narrator", dialog = "Let's show off some premade animations!"})
	narratorSprite:shake()
	vnm.dialog({subject = "Narrator", dialog = "Shake!"})
	narratorSprite:jump()
	vnm.dialog({subject = "Narrator", dialog = "Hop!"})
end

function demo3D()
	-- Demo showing 3D camera functionality
	vnm.setBackground({backgroundName = "3d_1"}) -- Sets camera to cam1
	vnm.dialog({subject = "Narrator", dialog = "Welcome to 3D mode! The camera is now positioned at cam1."})
	task.wait(2)
	
	-- Smooth transition to camera 2
	vnm.setBackground({
		backgroundName = "3d_2",
		cameraTransition = {
			type = "smooth",
			duration = 2.0,
			easingStyle = Enum.EasingStyle.Sine,
			easingDirection = Enum.EasingDirection.InOut
		}
	})
	vnm.dialog({subject = "Narrator", dialog = "Now smoothly transitioning to camera 2..."})
	task.wait(3)
	
	-- Jump to camera 5 with zoom effect
	vnm.setBackground({
		backgroundName = "3d_5",
		cameraTransition = {
			type = "zoom",
			duration = 1.5
		}
	})
	vnm.dialog({subject = "Narrator", dialog = "Quick jump to camera 5!"})
	task.wait(2)
	
	-- Back to 2D mode
	vnm.setBackground({backgroundName = "baseplate"})
	vnm.dialog({subject = "Narrator", dialog = "And back to 2D background mode."})
end

vnm.registerScene({
	sceneName = "demo1",
	sceneFunction = demo1,
})

vnm.registerScene({
	sceneName = "demo3D",
	sceneFunction = demo3D,
})
vnm.registerScene({
	sceneName = "demo2",
	sceneFunction = demo2,
})
vnm.registerScene({
	sceneName = "spriteActivationDemo",
	sceneFunction = spriteActivationDemo,
})
vnm.registerScene({
	sceneName = "longDialogTest",
	sceneFunction = longDialogTest,
})
vnm.registerChapter({
	chapterName = "Feature Demo",
	chapterIndex = 1,
	scenes = {"demo1", "demo2", "spriteActivationDemo"},
})

-- CHAPTER 2
function outro()
	vnm.setBackground({backgroundName = "baseplate"})
	local narratorSprite = vnm.createSprite({
		name = "Steven",
		defaultImageName = "steven",
	})
	task.wait(1)
	vnm.dialog({subject = "Steven", dialog = "Hey, Steven_Scripts here! Thanks for trying out my visual novel engine. That's all the demos I have for now."})
	vnm.dialog({subject = "Steven", dialog = "If you need help figuring out how to use this engine, make sure to look at the tutorials and documentation in the README script."})
	vnm.dialog({subject = "Steven", dialog = "Before we end it off, would you like to roam around and see what's on the map?"})
	local choice = vnm.promptChoice({choices = {"Yes", "No"}})
	if choice == 1 then
		local clickConnection = workspace.SecretNPC.ClickDetector.MouseClick:Connect(function()
			print("NPC clicked")
			vnm.dialog({subject = "Joe", dialog = "Hi."})
			vnm.hideDialogBox()
		end)
		game:GetService("Players").LocalPlayer.Character:PivotTo(workspace.SpawnLocation.CFrame+Vector3.new(0, 4, 0))
		vnm.logStoryConnection(clickConnection)
		vnm.enterRoaming()
		vnm.hideSpritesFrame()
		
		workspace.ReturnButton.Head.Touched:Wait()
		
		vnm.exitRoaming()
		vnm.showSpritesFrame()
		clickConnection:Disconnect()
		
		vnm.dialog({subject = "Steven", dialog = "Welcome back!"})
	end
	vnm.dialog({subject = "Steven", dialog = "Alright then, I'll send you back to chapter 1 now. Good luck on your visual novel!"})
end

vnm.registerScene({
	sceneName = "outro",
	sceneFunction = outro,
})
vnm.registerChapter({
	chapterName = "Outro",
	chapterIndex = 2,
	scenes = {"outro"},
	nextChapterIndex = 1,
})