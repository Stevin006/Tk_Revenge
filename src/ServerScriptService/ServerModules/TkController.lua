local ReplicatedStorage = game:GetService("ReplicatedStorage")
local objects = ReplicatedStorage.Replicables

local TK_Controller = {}

TK_Controller.__index = TK_Controller

function TK_Controller.Start(Level)
	local self = setmetatable({},TK_Controller)

	self.Levels = game.Workspace.Levels
	self.points = {
		[0] = self.Levels.Spawn.TK_Stop,
		[1] = self.Levels.Level1.TK_Stop,
		[2] = self.Levels.Level2.TK_Stop,
	}

	self.TK = {
		Model = objects.TK:Clone(),
		Humanoid = nil,
		CurrentPosition = nil,
	}


	self:Init()

	return self
end

function TK_Controller:Init()
	self.TK.Humanoid = self.TK.Model.Humanoid


	self.TK.Model.Parent = workspace
	self.TK.Model:PivotTo(self.points[0].CFrame)

	self:UpdatePosition(self.points[0])
end

function TK_Controller:UpdatePosition(newPosition)
	if self.TK.CurrentPosition == newPosition.Parent then return end
	if newPosition == nil then return end

	self.TK.CurrentPosition = newPosition.Parent.Name
end

function TK_Controller:CurrentPosition()
	return self.TK.CurrentPosition
end

function TK_Controller:MoveToPoint(endPart : Part)
	self.TK.Humanoid:MoveTo(endPart.Position)
	self.TK.Humanoid.MoveToFinished:Wait()

	self:UpdatePosition(endPart)
end

function TK_Controller:Test()
	for i,v in pairs(self.points) do
		self:MoveToPoint(v)
	end
end


return TK_Controller.Start()
