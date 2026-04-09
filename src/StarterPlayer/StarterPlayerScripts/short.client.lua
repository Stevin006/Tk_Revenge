local input = game:GetService("UserInputService")
local player = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local attackEvent = ReplicatedStorage:WaitForChild("ShortAttack")
local debounce = false


local combo = 1
local lastClick = 0
local resetTime = 0.5



input.InputBegan:Connect(function(key, processed)
	if processed then return end
	if key.UserInputType == Enum.UserInputType.MouseButton1 then

		local currentTime = tick()
		if currentTime - lastClick > resetTime then
			combo = 1
		end
		debounce = true
		attackEvent:FireServer(combo)
		lastClick = currentTime
		combo = (combo %3)+1

	end
end)
