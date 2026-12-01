-- Studio client smoke test; run with PlayerGui in an owned test place.
return function(parent)
    local Layout=require(script.Parent.LayoutController)
    local Foundation=require(script.Parent.UIFoundation)
    for _,size in ipairs({Vector2.new(1920,1080),Vector2.new(1366,768),Vector2.new(390,844),Vector2.new(844,390),Vector2.new(320,240)}) do
        for _,scale in ipairs({70,100,130}) do
            local g=Layout.Compute(size,{scale=scale,windowW=960,windowH=620,windowX=1,windowY=0,launcherX=1,launcherY=1,snapLauncher=true},false)
            assert(g.w*g.scale<=size.X and g.h*g.scale<=size.Y)
            assert(g.x-g.w*g.scale/2>=0 and g.x+g.w*g.scale/2<=size.X+.001)
            assert(g.y-g.h*g.scale/2>=0 and g.y+g.h*g.scale/2<=size.Y+.001)
            assert(g.lx>=0 and g.ly>=0 and g.lx+g.launcherSize<=size.X+.001 and g.ly+g.launcherSize<=size.Y+.001)
            assert(g.scale<=scale/100)
            if size.X==390 then assert(g.compact) end
        end
    end
    local ui=Foundation.new(parent)
    local ok,err=pcall(function()
        assert(ui:SetThemePreference("scale",130,false))
        assert(ui:SetThemePreference("rememberWindow",true,false))
        assert(ui:SetThemePreference("windowX",.9,false))
        assert(ui:ResetWindowPosition())
        local p=ui:ExportThemePreferences()
        assert(p.windowX==.5 and p.windowY==.5 and p.windowW==960 and p.windowH==620)
        assert(ui:SetThemePreference("rememberWindow",false,false))
        assert(ui:SetThemePreference("windowX",.7,false))
        assert(ui:ExportThemePreferences().windowX==.5)
        assert(ui:SetPage("Characters") and ui:SetTab("Advanced"))
        local state=ui:CaptureUIState()
        assert(state.page=="Characters" and state.tabs.Characters=="Advanced")
    end)
    ui:Destroy()
    if not ok then error(err,0) end
    print("[WVS] Responsive layout smoke tests passed")
end
