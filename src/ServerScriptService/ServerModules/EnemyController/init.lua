local ReplicatedStorage = game:GetService("ReplicatedStorage")
local objects = ReplicatedStorage.Replicables

local AI_Controller = {}

AI_Controller.__index = AI_Controller

function AI_Controller.Setup()
	local self = setmetatable({},AI_Controller)

	self.Levels = game.Workspace.Levels
	self.stats = {
		attacking = false
	}

	--When TK reaches level, spawn enemies, keep track of TK's power
	--Stop spawning enemies when TK's power reaches threshold for the specific level(25, 50, 75, 100))

	return self
end

function AI_Controller:StartAttacking(TK: Model, TK_Humanoid: Humanoid, HealthBarrier: number, currentLevel: number)
	self:SpawnEnemies(currentLevel, self.Levels["Level"..currentLevel].EnemySpawns)
	while TK_Humanoid.Health < HealthBarrier or TK_Humanoid.Health <= 0 do
		task.wait(1)
		print("Attacking")
		TK_Humanoid.Health += 1
	end

end

function AI_Controller:SpawnEnemies(Level : number, EnemySpawns: Folder)

	local function SpawnInBox(box: Part, Enemy: Model)
		local x = box.Size.X / 2
		local z = box.Size.Z / 2

		local randomLocalOffset = Vector3.new(
			math.random(-x, x),
			math.random(-z, z),
			0
		)

		local worldCFrame = box.CFrame * CFrame.new(randomLocalOffset)
		Enemy:PivotTo(worldCFrame)
	end
	for i,box in pairs(EnemySpawns:GetChildren()) do
		for i = 1, math.random(1,10) do
			local enemy = objects.CommonEnemy:Clone()
			enemy.Parent = game.Workspace.Enemies
			SpawnInBox(box, enemy)
		end
	end
end



return AI_Controller.Setup()
