local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local crossbowEvent = ReplicatedStorage:WaitForChild("CrossbowAttack")

local BOLT_SPEED = 125
local BOLT_DAMAGE = 30
local BOLT_KNOCKBACK = 100
local BOLT_UPWARD = 60
local BOLT_LIFETIME = 5
local BOLT_GRAVITY_SCALE = 0.07 -- 0 = no gravity (straight), 1 = full gravity

crossbowEvent.OnServerEvent:Connect(function(player, direction)
	local character = player.Character
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local dir = direction.Unit

	-- Create the bolt
	local bolt = Instance.new("Part")
	bolt.Name = "CrossbowBolt"
	bolt.Size = Vector3.new(0.15, 0.15, 1.2)
	bolt.Color = Color3.fromRGB(120, 75, 35)
	bolt.Material = Enum.Material.Wood
	bolt.CastShadow = false
	bolt.CanCollide = false
	local head = character:FindFirstChild("Head")
	local spawnPos = head and (root.Position + Vector3.new(0, 1, 0))
	bolt.CFrame = CFrame.new(spawnPos + dir * 2, spawnPos + dir * 100)
	bolt.Parent = workspace

	-- Set initial velocity and let physics handle the arc
	bolt.AssemblyLinearVelocity = dir * BOLT_SPEED
	print("crossbow shot")

	-- Counteract most of gravity so only a fraction applies
	local attachment = Instance.new("Attachment")
	attachment.Parent = bolt

	local antiGrav = Instance.new("VectorForce")
	antiGrav.Attachment0 = attachment
	antiGrav.RelativeTo = Enum.ActuatorRelativeTo.World
	antiGrav.Force = Vector3.new(0, bolt.AssemblyMass * workspace.Gravity * (1 - BOLT_GRAVITY_SCALE), 0)
	antiGrav.Parent = bolt

	local hit = false

	local connection
	connection = bolt.Touched:Connect(function(part)
		if hit then return end
		if part:IsDescendantOf(character) then return end

		local enemyModel = part:FindFirstAncestorOfClass("Model")
		if enemyModel and CollectionService:HasTag(enemyModel, "enemy") then
			local enemyHumanoid = enemyModel:FindFirstChild("Humanoid")
			local enemyRoot = enemyModel:FindFirstChild("HumanoidRootPart")
			if enemyHumanoid and enemyRoot then
				hit = true
				local knockDir = (enemyRoot.Position - root.Position).Unit
				enemyRoot:ApplyImpulse(
					(knockDir * BOLT_KNOCKBACK + Vector3.new(0, BOLT_UPWARD, 0)) * enemyRoot.AssemblyMass
				)
			end
		else
			hit = true
		end

		if hit then
			connection:Disconnect()
			bolt:Destroy()
		end
	end)

	task.delay(BOLT_LIFETIME, function()
		if bolt and bolt.Parent then
			connection:Disconnect()
			bolt:Destroy()
		end
	end)
end)
