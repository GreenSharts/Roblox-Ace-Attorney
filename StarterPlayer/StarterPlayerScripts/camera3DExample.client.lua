-- Example script demonstrating 3D camera functionality
local vnm = require(script.Parent.vnModule)
vnm.init()

-- Example scene showing 3D camera usage
function cameraDemo()
	-- Set camera to position 1 (cam1 part)
	vnm.setCamera({
		cameraName = "5",
		transitionInfo = {
			type = "cut"
		}
	})
	
	vnm.dialog({subject = "Director", dialog = "Camera positioned at cam1."})
	task.wait(2)
	
	-- Smooth transition to camera 2
	vnm.setCamera({
		cameraName = "2",
		transitionInfo = {
			type = "smooth",
			duration = 1.5,
			easingStyle = Enum.EasingStyle.Sine,
			easingDirection = Enum.EasingDirection.InOut
		}
	})
	
	vnm.dialog({subject = "Director", dialog = "Smoothly transitioning to cam2..."})
	task.wait(2)
	
	-- Jump to camera 5
	vnm.setCamera({
		cameraName = "5",
		transitionInfo = {
			type = "zoom",
			duration = 1.0
		}
	})
	
	vnm.dialog({subject = "Director", dialog = "Quick zoom to cam5!"})
	task.wait(2)
	
	-- You can also use background names directly:
	vnm.setBackground({
		backgroundName = "3d_3",
		cameraTransition = {
			type = "smooth",
			duration = 2.0
		}
	})
	
	vnm.dialog({subject = "Director", dialog = "Using background name with 3d_ prefix."})
	task.wait(2)
	
	-- Return to 2D mode
	vnm.disable3DMode()
	vnm.dialog({subject = "Director", dialog = "Back to 2D mode."})
end

vnm.registerScene({
	sceneName = "cameraDemo",
	sceneFunction = cameraDemo,
})

vnm.registerChapter({
	chapterName = "3D Camera Demo",
	chapterIndex = 1,
	scenes = {"cameraDemo"},
})