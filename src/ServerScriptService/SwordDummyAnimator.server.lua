local dummy = workspace:WaitForChild("SWORD_DUMMY")
local humanoid = dummy:WaitForChild("Humanoid")
local animator = humanoid:WaitForChild("Animator")

local anim = Instance.new("Animation")
anim.AnimationId = "rbxassetid://86264659846734"

local track = animator:LoadAnimation(anim)
track.Looped = true
track:Play()
