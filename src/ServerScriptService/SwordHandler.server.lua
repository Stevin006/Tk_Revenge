local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local swordEquipRemote = ReplicatedStorage:WaitForChild("SwordEquip")
local swordDummy = workspace:WaitForChild("SWORD_DUMMY")

-- TODO: SwordAttack remote for hitboxes/damage (future work)

local function equipSwordCharacter(player)
	local oldChar = player.Character
	if not oldChar then return end
	local oldRoot = oldChar:FindFirstChild("HumanoidRootPart")
	if not oldRoot then return end
	local rootCF = oldRoot.CFrame

	-- Build fresh R6 character with player's actual appearance
	-- Animation IDs are overridden on the client side (Animate runs as a LocalScript)
	local desc = Players:GetHumanoidDescriptionFromUserId(player.UserId)
	local newChar = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6, Enum.AssetTypeVerification.Default)
	newChar.Name = player.Name

	local torso    = newChar:FindFirstChild("Torso")
	local rightArm = newChar:FindFirstChild("Right Arm")

	-- Clone Hilt → wire to Right Arm
	local clonedHilt
	local baseFolder = swordDummy:FindFirstChild("Base_Part")
	if baseFolder then
		local hiltOriginal = baseFolder:FindFirstChild("Hilt")
		if hiltOriginal then
			clonedHilt = hiltOriginal:Clone()
			clonedHilt.Parent = newChar
			local wHilt = clonedHilt:FindFirstChild("WHilt")
			if wHilt then
				wHilt.Part0 = rightArm
				wHilt.Part1 = clonedHilt
			end
		end
	end

	-- Clone Sheathed → wire to Torso
	local clonedSheathed
	local sheathedOriginal = swordDummy:FindFirstChild("Sheathed")
	if sheathedOriginal then
		clonedSheathed = sheathedOriginal:Clone()
		clonedSheathed.Parent = newChar
		local w = clonedSheathed:FindFirstChild("Weld")
		if w then
			w.Part0 = torso
			w.Part1 = clonedSheathed
		end
	end

	-- Clone Great Sword → wire to Hilt; fix SheatheWeld to Sheathed
	local swordOriginal = swordDummy:FindFirstChild("Great Sword")
	if swordOriginal then
		local clonedSword = swordOriginal:Clone()
		clonedSword.Parent = newChar
		local swordWeld = clonedSword:FindFirstChild("Weld")
		if swordWeld then
			swordWeld.Part0 = clonedSword
			swordWeld.Part1 = clonedHilt
		end
		local sheatheWeld = clonedSword:FindFirstChild("SheatheWeld")
		if sheatheWeld then
			sheatheWeld.Part0 = clonedSword
			sheatheWeld.Part1 = clonedSheathed
		end
	end

	newChar.Humanoid.DisplayName = player.DisplayName
	newChar:PivotTo(rootCF)
	newChar.Parent = workspace
	player.Character = newChar

	-- Mark on character so client knows equip is complete
	newChar:SetAttribute("SwordClass", true)
end

swordEquipRemote.OnServerEvent:Connect(function(player)
	if player:GetAttribute("SwordClass") then return end
	player:SetAttribute("SwordClass", true)
	equipSwordCharacter(player)
end)

local function hookRespawn(player)
	player.CharacterAdded:Connect(function(character)
		if not player:GetAttribute("SwordClass") then return end
		if character:GetAttribute("SwordClass") then return end
		task.delay(0.5, function()
			if character.Parent and not character:GetAttribute("SwordClass") then
				equipSwordCharacter(player)
			end
		end)
	end)
end

Players.PlayerAdded:Connect(hookRespawn)
for _, player in ipairs(Players:GetPlayers()) do
	hookRespawn(player)
end
