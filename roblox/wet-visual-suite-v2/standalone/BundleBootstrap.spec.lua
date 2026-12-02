-- A.4 native Studio bootstrap contract. Run in a separate owned blank test place.
-- Pass the actual Bootstrap module and the running test LocalScript (under PlayerScripts).
return function(Bootstrap,owner)
    local player=game:GetService("Players").LocalPlayer
    assert(not player:FindFirstChild("WVSStandaloneOwner"),"Start in an empty test session")
    local events={}
    local function record(name) table.insert(events,name) end
    local function registry(failMount)
        local modules={
            PresetStore={new=function(sessionOnly)
                assert(sessionOnly==nil or sessionOnly==true,"Session Only default")
                record("store")
                return {}
            end},
            VisualEngineStudio={new=function()
                record("engine")
                return {Destroy=function() record("engine destroy") end}
            end},
            PreviewLifecycle={new=function(p,engine,store)
                assert(p==player and engine and store)
                record("lifecycle")
                return {Mount=function() record("mount");return not failMount end,
                    Destroy=function() record("lifecycle destroy") end}
            end},
        }
        return {Resolve=function(_,name) return assert(modules[name],name) end}
    end
    local first=assert(Bootstrap.Start(owner,registry(false)))
    local ok,err=Bootstrap.Start(owner,registry(false))
    assert(not ok and tostring(err):find("already",1,true),"Duplicate start rejected")
    assert(table.concat(events,",")=="store,engine,lifecycle,mount")
    local marker=assert(player:FindFirstChild("WVSStandaloneOwner"))
    assert(marker.Owner.Value==owner and marker.State.Value=="Running")
    assert(first:Stop("test stop"))
    first:Stop("repeated stop")
    assert(table.concat(events,",")=="store,engine,lifecycle,mount,lifecycle destroy,engine destroy","Ordered once-only cleanup")
    assert(not player:FindFirstChild("WVSStandaloneOwner"))
    table.clear(events)
    local failed,reason=Bootstrap.Start(owner,registry(true))
    assert(not failed and tostring(reason):find("mount",1,true))
    assert(table.concat(events,",")=="store,engine,lifecycle,mount,lifecycle destroy,engine destroy","Cleanup on failed mount")
    assert(not player:FindFirstChild("WVSStandaloneOwner"))
    local foreign=Instance.new("Folder")
    foreign.Name="WVSStandaloneOwner";foreign.Parent=player
    local blocked=Bootstrap.Start(owner,registry(false))
    assert(not blocked and foreign.Parent==player,"Never remove unrelated marker")
    foreign:Destroy()
    print("[WVS A.4] Bootstrap contract passed")
end
