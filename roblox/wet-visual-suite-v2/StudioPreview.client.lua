-- STEP 8.5 Studio-only preview. Install alongside the four ModuleScripts
-- in a Folder under StarterPlayerScripts of your own test experience.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() or not RunService:IsClient() then return end
local Players=game:GetService("Players")
local parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local Engine=require(script.Parent:WaitForChild("VisualEngineStudio"))
local Foundation=require(script.Parent:WaitForChild("UIFoundation"))
local Pages=require(script.Parent:WaitForChild("VisualPages"))
local engine,ui,pages
local closed=false
local function cleanup()
    if closed then return end
    closed=true
    if pages then pages:Destroy() end
    if ui then ui:Destroy() end
    if engine then engine:Destroy() end
end
script.Destroying:Connect(cleanup)
local ok,err=pcall(function()
    engine=Engine.new()
    ui=Foundation.new(parent)
    pages=Pages.new(ui,engine)
end)
if not ok then cleanup();error(err,0) end
