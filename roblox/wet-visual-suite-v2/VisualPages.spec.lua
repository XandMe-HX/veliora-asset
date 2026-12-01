-- Studio-only smoke test. Invoke from a LocalScript in a blank owned test place.
return function(parent)
    local Engine=require(script.Parent.VisualEngineStudio)
    local Foundation=require(script.Parent.UIFoundation)
    local Pages=require(script.Parent.VisualPages)
    local Lighting=game:GetService("Lighting")
    local originalClock=Lighting.ClockTime
    local engine=Engine.new()
    local ui=Foundation.new(parent)
    local pages
    local ok,err=pcall(function()
        pages=Pages.new(ui,engine)
        assert(#ui:GetPages()==11)
        for _,name in ipairs(ui:GetPages()) do
            assert(ui:SetPage(name))
            assert(#ui:GetContent(name,ui:GetTab()):GetChildren()>1,"Empty page: "..name)
        end
        assert(engine:Get("enabled")==false)
        assert(engine:Set("charGlossBias",.85))
        assert(engine:Get("charGlossBias")==.85)
        assert(not engine:Set("charGlossBias",0/0))
        assert(not engine:Set("unknown",1))
        assert(engine:Set("charMaterial","Plastic"))
        assert(engine:Get("charMaterial")=="Plastic")
        assert(engine:Get("enabled")==false)
        assert(engine:Set("mode","Cinematic"))
        assert(engine:Get("mode")=="Cinematic")
        assert(engine:Get("enabled")==false)
        local snap=engine:Snapshot()
        ui:SetTheme("Aurora Glass",false)
        assert(engine:Get("charGlossBias")==snap.charGlossBias)
        assert(engine:Get("mode")==snap.mode)
        assert(engine:Set("enabled",true))
        assert(engine:Get("enabled"))
        assert(engine:Set("quality","Off"))
        Lighting.ClockTime=9
        assert(engine:Set("enabled",true))
        assert(engine:Set("mode","Night"))
        assert(engine:Set("mode","Cinematic"))
        assert(math.abs(Lighting.ClockTime-9)<.001,"Clock-neutral mode must restore activation baseline")
        assert(engine:Set("quality","Off"))
        assert(math.abs(Lighting.ClockTime-9)<.001,"Off must restore latest activation baseline")
        assert(not engine:Get("enabled"))
        assert(engine:Get("quality")=="Off")
    end)
    if pages then pages:Destroy() end
    ui:Destroy()
    engine:Destroy()
    Lighting.ClockTime=originalClock
    if not ok then error(err,0) end
    print("[WVS] Studio page integration smoke tests passed")
end
