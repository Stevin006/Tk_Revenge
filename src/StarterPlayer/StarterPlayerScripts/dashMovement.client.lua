local input = game:GetService("UserInputService")
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")
local debounce = false
local dashSpeed = 550
local dashDuration = 0.5

local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://94257351997012"
sound.Looped = false
sound.PlaybackSpeed = 1.7
sound.Volume = 0.05
sound.Parent = root



input.InputBegan:Connect(function(key, processed)


	if debounce or processed then return end

	if key.KeyCode == Enum.KeyCode.Q and humanoid.floorMaterial ~= Enum.Material.Air then
		local runningSound = root:FindFirstChild("Running")
		print("working")
		if runningSound then
			runningSound.PlaybackSpeed = 2.5
		end
		debounce = true
		local dashDirection
		if humanoid.MoveDirection.Magnitude > 0 then

			dashDirection = humanoid.MoveDirection
		else

			dashDirection = root.CFrame.LookVector * 1.1
		end
		local totalMass = 0
		for _, part in ipairs(character:GetChildren()) do
			if part:IsA("BasePart") then
				totalMass += part.Mass
			end
		end
		local attachment = Instance.new("Attachment", root)
		local vectorForce = Instance.new("VectorForce")
		vectorForce.Attachment0 = attachment
		vectorForce.RelativeTo = Enum.ActuatorRelativeTo.World
		vectorForce.Force = dashDirection * (totalMass * dashSpeed)
		vectorForce.Parent = character
		sound:Play()
		vectorForce.Parent = root
		task.wait(dashDuration)
		runningSound.PlaybackSpeed = 2.0
		vectorForce:Destroy()
		attachment:Destroy()
		task.wait(0.5)
		debounce = false

	end
end)
