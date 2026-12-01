-- STEP 8.8 Studio-only preview. See STORAGE_SETUP.md.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() or not RunService:IsClient() then return end
local player=game:GetService("Players").LocalPlayer
player:WaitForChild("PlayerGui")
local Engine=require(script.Parent:WaitForChild("VisualEngineStudio"))
local Store=require(script.Parent:WaitForChild("PresetStore"))
local Lifecycle=require(script.Parent:WaitForChild("PreviewLifecycle"))
local engine,life
local closed=false
local function cleanup()
    if closed then return end
    closed=true
    if life then life:Destroy() end
    if engine then engine:Destroy() end
end
script.Destroying:Connect(cleanup)
local ok,err=pcall(function()
    local store=Store.new()
    if closed then return end
    engine=Engine.new()
    life=Lifecycle.new(player,engine,store)
    assert(life:Mount(),"Wet Visual Suite UI mount failed")
end)
if not ok then cleanup();error(err,0) end
