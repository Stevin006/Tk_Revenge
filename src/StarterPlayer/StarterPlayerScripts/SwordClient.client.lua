local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local localPlayer = Players.LocalPlayer
local swordEquipRemote = ReplicatedStorage:WaitForChild("SwordEquip")

local IDLE_ANIM  = "rbxassetid://107931049325202"
local RUN_ANIM   = "rbxassetid://131535934917012"

local SWING_ANIMS = {
	"rbxassetid://77805315388807",
	"rbxassetid://86011772800535",
	"rbxassetid://131845075958252",
	"rbxassetid://130491648090758",
}

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local swordEquipped = false
local isSwinging = false
local currentAnimator = nil
local currentHumanoid = nil

local playerGui = localPlayer:WaitForChild("PlayerGui")
local screenGui = playerGui:WaitForChild("ScreenGui")
local swordButton = screenGui:WaitForChild("SwordPLAYER")
local mobileControls = screenGui:WaitForChild("MobileSwordControls")
local swingButton = mobileControls:WaitForChild("Swing")

mobileControls.Visible = false

local function doSwing()
	if isSwinging or not currentAnimator or not currentHumanoid then return end
	isSwinging = true

	local id = SWING_ANIMS[math.random(1, #SWING_ANIMS)]
	local anim = Instance.new("Animation")
	anim.AnimationId = id

	local track = currentAnimator:LoadAnimation(anim)
	track.Priority = Enum.AnimationPriority.Action

	local normalSpeed = currentHumanoid.WalkSpeed
	currentHumanoid.WalkSpeed = normalSpeed / 2

	track:Play()
	track.Stopped:Wait()

	currentHumanoid.WalkSpeed = normalSpeed
	isSwinging = false
end

local function setupSwordAnimations(character, humanoid, animator)
	-- Disable the default Animate script so it doesn't fight us
	local animScript = character:FindFirstChild("Animate")
	if animScript then
		animScript.Enabled = false
	end

	-- Stop any tracks the Animate script may have started
	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
		track:Stop(0)
	end

	-- Load sword idle and run tracks
	local idleObj = Instance.new("Animation")
	idleObj.AnimationId = IDLE_ANIM
	local idleTrack = animator:LoadAnimation(idleObj)
	idleTrack.Priority = Enum.AnimationPriority.Idle
	idleTrack.Looped = true

	local runObj = Instance.new("Animation")
	runObj.AnimationId = RUN_ANIM
	local runTrack = animator:LoadAnimation(runObj)
	runTrack.Priority = Enum.AnimationPriority.Movement
	runTrack.Looped = true

	-- Start idle
	idleTrack:Play()

	-- Switch between idle and run based on movement speed
	humanoid.Running:Connect(function(speed)
		if speed > 0.5 then
			idleTrack:Stop(0.1)
			runTrack:Play(0.1)
		else
			runTrack:Stop(0.1)
			idleTrack:Play(0.1)
		end
	end)
end

local function onCharacterAdded(character)
	if not swordEquipped then return end

	if not character:GetAttribute("SwordClass") then
		local conn
		conn = character:GetAttributeChangedSignal("SwordClass"):Connect(function()
			conn:Disconnect()
			onCharacterAdded(character)
		end)
		return
	end

	local humanoid = character:WaitForChild("Humanoid")
	local animator = humanoid:WaitForChild("Animator")
	currentAnimator = animator
	currentHumanoid = humanoid

	-- Fix camera
	local camera = workspace.CurrentCamera
	camera.CameraSubject = humanoid
	camera.CameraType = Enum.CameraType.Custom

	swordButton.Visible = false
	if isMobile then
		mobileControls.Visible = true
	end

	setupSwordAnimations(character, humanoid, animator)
end

local function onSwordButtonClicked()
	if swordEquipped then return end
	swordEquipped = true
	swordButton.Visible = false
	swordEquipRemote:FireServer()
end

localPlayer.CharacterAdded:Connect(onCharacterAdded)

swordButton.Activated:Connect(onSwordButtonClicked)
swordButton.MouseButton1Click:Connect(onSwordButtonClicked)

swingButton.Activated:Connect(doSwing)
swingButton.MouseButton1Click:Connect(doSwing)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if not swordEquipped then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		doSwing()
	end
end)
