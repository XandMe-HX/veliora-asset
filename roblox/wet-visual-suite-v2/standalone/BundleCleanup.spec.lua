-- A.5: constructor acquisition/rollback smoke contract.
-- Requires the A.5 BundleModules registry in a blank owned Studio client.
return function(registry,parent)
    local Foundation=registry:Resolve("UIFoundation")
    local Components=registry:Resolve("Components")
    local original=Components.new
    local acquired
    -- Inject a failure after the component library has allocated its connections.
    Components.new=function(theme,gui,motion,acquire)
        local value=original(theme,gui,motion,acquire)
        error("A.5 fixture after component allocation")
    end
    local ok=pcall(function()
        Foundation.new(parent,nil,function(value) acquired=value end)
    end)
    Components.new=original
    assert(not ok and acquired,"Partial foundation must be exposed to its owner")
    acquired:Destroy()
    assert(not acquired._alive)
    assert(not acquired.Gui.Parent)
    assert(not acquired.Components._alive)
    assert(not acquired.Motion._alive)
    assert(not acquired.Theme._alive)
    local nextUI=Foundation.new(parent)
    nextUI:Destroy()
    print("[WVS A.5] Constructor acquisition contract passed")
end
