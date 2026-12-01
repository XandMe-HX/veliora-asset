-- Studio test in an owned test place. Uses session-only storage.
return function()
    local player=game:GetService("Players").LocalPlayer
    local Engine=require(script.Parent.VisualEngineStudio)
    local Store=require(script.Parent.PresetStore)
    local Lifecycle=require(script.Parent.PreviewLifecycle)
    local engine=Engine.new()
    local life=Lifecycle.new(player,engine,Store.new(true))
    local ok,err=pcall(function()
        assert(life:Mount())
        local old=life.UI
        old:SetPage("Characters");old:SetTab("Advanced")
        old:SetTheme("Aurora Glass",false)
        old:SetThemePreference("rememberTheme",false,false)
        old:SetGeometryPreferences({windowX=.8})
        assert(engine:Set("charGlossBias",.85))
        old.Gui:Destroy()
        local deadline=os.clock()+5
        repeat task.wait() until (life.UI and life.UI~=old) or os.clock()>deadline
        assert(life.UI and life.UI~=old,"GUI was not rebuilt")
        assert(life.UI.Gui.Parent==player:FindFirstChildOfClass("PlayerGui"))
        assert(life.UI:GetPage()=="Characters" and life.UI:GetTab()=="Advanced")
        assert(life.UI:GetTheme()=="Aurora Glass")
        assert(life.UI.Theme:GetPreferences().windowX==.8)
        assert(engine:Get("charGlossBias")==.85)
        assert(life.Engine==engine)
        local saveDeadline=os.clock()+5
        repeat task.wait() until not life.Panel._dirty or os.clock()>saveDeadline
        assert(not life.Panel._dirty,"Pending UI save must resume after rebuild")
        assert(life.Store:Get("ui").windowX==.8)
        assert(life.Store:Get("ui").theme=="Noir Native")
    end)
    life:Destroy();engine:Destroy()
    if not ok then error(err,0) end
    print("[WVS] GUI lifecycle smoke tests passed")
end
