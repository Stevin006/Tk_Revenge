local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage.Events

local maid = require(ReplicatedStorage.Utils.Maid)

local GameController = {}

GameController.__index = GameController

function GameController.Setup()
	local self = setmetatable({},GameController)

	self.TK_Controller = require(ServerScriptService.ServerModules.TkController)
	self.EnemyController = require(ServerScriptService.ServerModules.EnemyController)
	self.Levels = require(script.Levels)

	self._maid = require(ReplicatedStorage.Utils.Maid).new()

	self.stats = {
		currentLevel = 0
	}

	self._maid:GiveTask(events.StartGame.OnServerEvent:Connect(function()
		self.stats.currentLevel += 1

		events.StartGame:FireAllClients()

		self:Start()
	end))

	return self
end

function GameController:Start()

	for i = 0, 3, 1 do
		self.TK_Controller:MoveToPoint(self.Levels[self.stats.currentLevel]['TK_Stop'])

		self.EnemyController:StartAttacking(self.TK_Controller.TK, self.TK_Controller.TK.Humanoid, self.stats.currentLevel*25,self.stats.currentLevel)
		self.stats.currentLevel += 1
	end

end

return GameController
