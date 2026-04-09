local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local camera = workspace.CurrentCamera

local crossbowEvent = ReplicatedStorage:WaitForChild("CrossbowAttack")

-- GUI refs
local playerGui = player:WaitForChild("PlayerGui")
local screenGui = playerGui:WaitForChild("ScreenGui")
local container = screenGui:WaitForChild("ChargeBarContainer")
local fill = container:WaitForChild("ChargeBarFill")
local crosshair = screenGui:WaitForChild("Crosshair")

-- Colors
local COLOR_CHARGING = Color3.fromRGB(242, 191, 25)
local COLOR_READY    = Color3.fromRGB(80, 220, 80)

-- Transparency: faded when idle, solid when active
local IDLE_TRANSPARENCY   = 0.8
local ACTIVE_TRANSPARENCY = 0.3

-- Tuning
local BASE_SPEED    = 30
local SLOW_SPEED    = 10
local CHARGE_TIME   = 0.7
local COOLDOWN_TIME = 0.1

-- ADS tuning
local DEFAULT_FOV   = 70
local ADS_FOV       = 40
local ADS_TWEEN_IN  = 0.5
local ADS_TWEEN_OUT = 0.15

-- State: "idle", "charging", "charged", "cooldown"
local state = "idle"
local chargeStart  = 0
local chargeThread = nil
local heartbeat    = nil
local adsTween     = nil

-- ── ADS helpers ─────────────────────────────────────────
local function enterADS()
	if adsTween then adsTween:Cancel() end
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	crosshair.Visible = true
	adsTween = TweenService:Create(camera, TweenInfo.new(ADS_TWEEN_IN, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {FieldOfView = ADS_FOV})
	adsTween:Play()
end

local function exitADS()
	if adsTween then adsTween:Cancel() end
	crosshair.Visible = false
	task.defer(function()
		player.CameraMode = Enum.CameraMode.Classic
	end)
	adsTween = TweenService:Create(camera, TweenInfo.new(ADS_TWEEN_OUT, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {FieldOfView = DEFAULT_FOV})
	adsTween:Play()
end

-- ── UI helpers ──────────────────────────────────────────
local function setBar(progress, color)
	fill.Size = UDim2.new(1, 0, math.clamp(progress, 0, 1), 0)
	fill.BackgroundColor3 = color
end

local function setContainerTransparency(t)
	container.BackgroundTransparency = t
end

-- ── Heartbeat loop ──────────────────────────────────────
local function startHeartbeat()
	if heartbeat then heartbeat:Disconnect() end
	heartbeat = RunService.Heartbeat:Connect(function()
		if state == "charging" then
			local progress = math.clamp((tick() - chargeStart) / CHARGE_TIME, 0, 1)
			setBar(progress, COLOR_CHARGING)
		elseif state == "charged" then
			setBar(1, COLOR_READY)
		elseif state == "cooldown" then
			local elapsed = tick() - chargeStart
			local progress = math.clamp(1 - elapsed / COOLDOWN_TIME, 0, 1)
			setBar(progress, COLOR_READY)
			if progress <= 0 then
				state = "idle"
				setContainerTransparency(IDLE_TRANSPARENCY)
				humanoid.WalkSpeed = BASE_SPEED
				exitADS()
				heartbeat:Disconnect()
				heartbeat = nil
			end
		end
	end)
end

local function stopHeartbeat()
	if heartbeat then
		heartbeat:Disconnect()
		heartbeat = nil
	end
end

-- ── State transitions ───────────────────────────────────
local function goIdle()
	if chargeThread then
		task.cancel(chargeThread)
		chargeThread = nil
	end
	state = "idle"
	humanoid.WalkSpeed = BASE_SPEED
	setBar(0, COLOR_CHARGING)
	setContainerTransparency(IDLE_TRANSPARENCY)
	exitADS()
	stopHeartbeat()
end

local function startCharge()
	if state ~= "idle" then return end
	state = "charging"
	chargeStart = tick()
	humanoid.WalkSpeed = SLOW_SPEED
	setContainerTransparency(ACTIVE_TRANSPARENCY)
	enterADS()
	startHeartbeat()

	chargeThread = task.delay(CHARGE_TIME, function()
		state = "charged"
	end)
end

local function fire()
	if chargeThread then
		task.cancel(chargeThread)
		chargeThread = nil
	end

	-- Fire the bolt
	crossbowEvent:FireServer(camera.CFrame.LookVector)

	-- Enter cooldown: bar drains green over COOLDOWN_TIME
	state = "cooldown"
	chargeStart = tick()
	-- ADS exits when cooldown finishes in heartbeat
end

-- ── Input ───────────────────────────────────────────────
UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		startCharge()
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		if state == "charged" then
			fire()
		elseif state == "charging" then
			goIdle()
		end
	end
end)

-- ── Init ────────────────────────────────────────────────
setBar(0, COLOR_CHARGING)
setContainerTransparency(IDLE_TRANSPARENCY)
crosshair.Visible = false
