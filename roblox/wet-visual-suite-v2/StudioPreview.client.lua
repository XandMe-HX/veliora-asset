-- STEP 8.6 Studio-only preview. See STORAGE_SETUP.md.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() or not RunService:IsClient() then return end
local Players=game:GetService("Players")
local parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local Engine=require(script.Parent:WaitForChild("VisualEngineStudio"))
local Foundation=require(script.Parent:WaitForChild("UIFoundation"))
local Pages=require(script.Parent:WaitForChild("VisualPages"))
local Store=require(script.Parent:WaitForChild("PresetStore"))
local Panel=require(script.Parent:WaitForChild("PresetPanel"))
local engine,ui,pages,panel,store
local closed=false
local function cleanup()
    if closed then return end
    closed=true
    if panel then panel:Destroy() end
    if pages then pages:Destroy() end
    if ui then ui:Destroy() end
    if engine then engine:Destroy() end
end
script.Destroying:Connect(cleanup)
local ok,err=pcall(function()
    store=Store.new()
    if closed then return end
    engine=Engine.new()
    ui=Foundation.new(parent,store:Get("ui"))
    pages=Pages.new(ui,engine,true)
    panel=Panel.new(ui,engine,store)
end)
if not ok then cleanup();error(err,0) end
