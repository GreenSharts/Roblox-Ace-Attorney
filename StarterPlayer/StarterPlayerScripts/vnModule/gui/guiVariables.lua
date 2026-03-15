local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer
local vnGui = localPlayer.PlayerGui:WaitForChild("vnGui")

local storyFrame = vnGui.Story
local dialogBox = storyFrame.DialogBox
local dialogLabel = dialogBox.Dialog
local portraitLabel = dialogBox.Portrait
local subjectFrame = dialogBox.Subject
local subjectLabel = subjectFrame.TextLabel
local advanceInputIndicator = dialogBox.ContinueIndicator
local storyOptionsFrame = storyFrame.Options
local autoButton = storyOptionsFrame.Auto

-- [[ COURT RECORD BUTTON ]]
local courtRecordButton = storyOptionsFrame:WaitForChild("CourtRecordButton") 

-- [[ INVESTIGATION UI ]]
local investigationFrame = vnGui:WaitForChild("InvestigationFrame")
local examineButton = investigationFrame:WaitForChild("ExamineButton")
local moveButton = investigationFrame:WaitForChild("MoveButton")
local talkButton = investigationFrame:WaitForChild("TalkButton")
local presentButton = investigationFrame:WaitForChild("PresentButton")
local slideButton = investigationFrame:WaitForChild("SlideButton") 

-- [[ FIXED: STOP BUTTON PATH ]]
-- It is now directly in vnGui, NOT inside InvestigationFrame
local stopExaminingButton = vnGui:WaitForChild("StopExaminingButton")

-- [[ FIXED: MOVE FRAME STRUCTURE ]]
local moveFrame = vnGui:WaitForChild("MoveFrame")
local locationScroll = moveFrame:WaitForChild("LocationScroll") -- Points to the scroll box
local locationPreview = moveFrame:WaitForChild("LocationPreview")

local colorCover = storyFrame.ColorCover
local imageCover = storyFrame.ImageCover

local choicesFrame = storyFrame.Choices

local background = storyFrame.Background

local loadingScreen = vnGui.LoadingScreen

local spritesFrame = storyFrame.Sprites

local menuFrame = vnGui.Menu
local newGameButton = menuFrame.Sidebar.Buttons.NewGame
local continueGameButton = menuFrame.Sidebar.Buttons.Continue
local menuSettingsButton = menuFrame.Sidebar.Buttons.Settings
local chapterSelectButton = menuFrame.Sidebar.Buttons.ChapterSelect

local savesFrame = vnGui.Saves
local savePageFrames = savesFrame.PageFrames
local savePageNavigator = savesFrame.PageNavigator

local chapterSelectFrame = vnGui.ChapterSelect

local settingsFrame = vnGui.Settings

-- [[ COURT RECORD FRAME ]]
local courtRecordFrame = vnGui:WaitForChild("CourtRecord") 

local titleCardFrame = storyFrame.TitleCard

local textInputBox = storyFrame.TextInputBox

local guiVariables = {
	vnGui = vnGui,

	storyFrame = storyFrame,
	dialogBox = dialogBox,
	dialogLabel = dialogLabel,
	portraitLabel = portraitLabel,
	subjectFrame = subjectFrame,
	subjectLabel = subjectLabel,
	advanceInputIndicator = advanceInputIndicator,
	storyOptionsFrame = storyOptionsFrame,
	autoButton = autoButton,

	-- [[ EXPORTS ]]
	courtRecordButton = courtRecordButton,
	courtRecordFrame = courtRecordFrame,

	-- [[ NEW EXPORTS ]]
	investigationFrame = investigationFrame,
	examineButton = examineButton,
	moveButton = moveButton,
	talkButton = talkButton,
	presentButton = presentButton,
	slideButton = slideButton,
	stopExaminingButton = stopExaminingButton,

	moveFrame = moveFrame,
	locationScroll = locationScroll,
	locationPreview = locationPreview,

	choicesFrame = choicesFrame,
	background = background,
	loadingScreen = loadingScreen,
	spritesFrame = spritesFrame,
	colorCover = colorCover,
	imageCover = imageCover,
	textInputBox = textInputBox,

	menuFrame = menuFrame,
	newGameButton = newGameButton,
	continueGameButton = continueGameButton,
	menuSettingsButton = menuSettingsButton,
	chapterSelectButton = chapterSelectButton,

	settingsFrame = settingsFrame,
	savesFrame = savesFrame,
	savePageFrames = savePageFrames,
	savePageNavigator = savePageNavigator,

	chapterSelectFrame = chapterSelectFrame,

	titleCardFrame = titleCardFrame,
}

return guiVariables