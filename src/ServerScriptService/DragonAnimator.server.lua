local dragon = workspace:WaitForChild("dragon animation")
local controller = dragon:WaitForChild("AnimationController")
local animator = controller:WaitForChild("Animator")

local anim = Instance.new("Animation")
anim.AnimationId = "rbxassetid://111325326320463"

local track = animator:LoadAnimation(anim)
track.Looped = true
track:Play()
