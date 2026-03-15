-- 3D Camera Guide for Stevens Visual Novel Engine
-- This guide explains how to use the new 3D camera functionality

local vnm = require(script.Parent.vnModule)

--[[
USAGE EXAMPLES:

1. DIRECT CAMERA CONTROL:
   vnm.setCamera({
       cameraName = "1",  -- or "2", "3", "4", "5"
       transitionInfo = {
           type = "cut"  -- or "smooth", "zoom"
       }
   })

2. BACKGROUND NAMES WITH 3D SUPPORT:
   vnm.setBackground({backgroundName = "3d_1"})  -- Goes to cam1
   vnm.setBackground({backgroundName = "3d_5"})  -- Goes to cam5
   vnm.setBackground({backgroundName = "5"})     -- Also goes to cam5

3. SMOOTH TRANSITIONS:
   vnm.setBackground({
       backgroundName = "3d_2",
       cameraTransition = {
           type = "smooth",
           duration = 2.0,
           easingStyle = Enum.EasingStyle.Sine,
           easingDirection = Enum.EasingDirection.InOut
       }
   })

4. ZOOM EFFECTS:
   vnm.setBackground({
       backgroundName = "3d_5",
       cameraTransition = {
           type = "zoom",
           duration = 1.5
       }
   })

5. MODE CONTROL:
   vnm.disable3DMode()  -- Return to 2D mode
   vnm.is3DMode()       -- Check if in 3D mode

CAMERA NAMING:
- Camera parts should be named: cam1, cam2, cam3, cam4, cam5
- Place them in workspace where you want the camera to be positioned
- The system will automatically find "camX" if you specify "X"

BACKGROUND NAMING:
- "3d_X" where X is 1-5: Enables 3D mode and goes to camX
- "X" where X is 1-5: Also enables 3D mode and goes to camX
- Regular names: Uses 2D mode

TIPS:
- Combine with character sprites for cutscenes
- Use smooth transitions for cinematic effects
- Zoom effects work great for dramatic moments
- Call disable3DMode() when returning to regular 2D scenes

-- Initialize the engine
vnm.init()

-- Register the demo scene (optional)
vnm.registerScene({
    sceneName = "3DCameraGuide",
    sceneFunction = function()
        -- This function is empty - the guide above explains everything
    end
})

vnm.registerChapter({
    chapterName = "3D Camera Guide",
    chapterIndex = 1,
    scenes = {"3DCameraGuide"},
})