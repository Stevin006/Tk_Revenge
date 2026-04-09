local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local attackEvent = ReplicatedStorage:WaitForChild("ShortAttack")

attackEvent.OnServerEvent:Connect(function(player, combo)
	local character = player.Character
	if not character then return end

	local playerRoot = player.Character:FindFirstChild("HumanoidRootPart")
	local hitboxSize = Vector3.new(8, 8, 8)
	local knockbackForce = 20
	local upwardForce = 15
	if combo == 3 then
		hitboxSize = Vector3.new(10, 10, 10)
		knockbackForce = 100
		upwardForce = 60
		print("3")
	end
	local hitboxCFrame = playerRoot.CFrame * CFrame.new(0, 0, -2)
	local overlapParams = OverlapParams.new()
	overlapParams.FilterDescendantsInstances = {character}
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude

	local hitParts = workspace:GetPartBoundsInBox(hitboxCFrame, hitboxSize, overlapParams)
	local enemiesHit = {}



	for _, part in ipairs(hitParts) do

		local enemyModel = part:FindFirstAncestorOfClass("Model")
		if enemyModel then
			if CollectionService:HasTag(enemyModel, "enemy") and not enemiesHit[enemyModel] then
				local enemyHumanoid = enemyModel:FindFirstChild("Humanoid")
				local enemyRoot = enemyModel:FindFirstChild("HumanoidRootPart")
				if enemyHumanoid and enemyRoot then
					enemiesHit[enemyModel] = true
					local direction = (enemyRoot.Position - playerRoot.Position).Unit
					local howmuchPush = direction * 120
					enemyRoot:ApplyImpulse((direction * knockbackForce + Vector3.new(0, upwardForce, 0)) * enemyRoot.AssemblyMass)
					print("yo gurt")
				end
			end
		end
	end
end)
