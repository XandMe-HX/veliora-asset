-- A.4: native Studio client bootstrap, owned-state cleanup.
local Bootstrap={}
local MARKER="WVSStandaloneOwner"
local GUI="WetVisualSuiteV2Foundation"

local function child(class,name,parent)
    local object=Instance.new(class)
    object.Name=name
    object.Parent=parent
    return object
end

function Bootstrap.Start(owner,registry)
    local run=game:GetService("RunService")
    if not run:IsStudio() or not run:IsClient() then return nil,"Studio client only" end
    local player=game:GetService("Players").LocalPlayer
    if not player then return nil,"LocalPlayer unavailable" end
    local scripts=player:FindFirstChildOfClass("PlayerScripts")
    if typeof(owner)~="Instance" or not owner:IsA("LocalScript")
        or not scripts or not owner:IsDescendantOf(scripts) then
        return nil,"Install the bundle as a LocalScript under StarterPlayerScripts"
    end
    local gui=player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui",10)
    if not gui or not gui:IsA("PlayerGui") then return nil,"PlayerGui unavailable" end
    if not owner:IsDescendantOf(scripts) then return nil,"Owner removed during startup" end
    if player:FindFirstChild(MARKER) or gui:FindFirstChild(GUI) then
        return nil,"Wet Visual Suite is already running, or its reserved marker exists; use a clean Play session"
    end

    -- Claim before any yielding storage calls. Never replace a foreign marker.
    local marker=child("Folder",MARKER,nil)
    local reference=child("ObjectValue","Owner",marker)
    reference.Value=owner
    local state=child("StringValue","State",marker)
    state.Value="Starting"
    local stopRequest=child("BindableEvent","RequestStop",marker)
    marker.Parent=player

    local handle={_closed=false,_connections={},_marker=marker}
    local engine,life,store
    local function connect(signal,fn)
        local connection=signal:Connect(fn)
        table.insert(handle._connections,connection)
    end
    function handle:Stop(reason)
        if self._closed then return false end
        self._closed=true
        local errors={}
        local function attempt(label,fn)
            local ok,err=pcall(fn)
            if not ok then table.insert(errors,label..": "..tostring(err)) end
        end
        attempt("state",function() state.Value="Stopping" end)
        for _,connection in ipairs(self._connections) do
            attempt("connection",function() connection:Disconnect() end)
        end
        table.clear(self._connections)
        if life then attempt("UI lifecycle",function() life:Destroy() end);life=nil end
        if engine then attempt("visual engine",function() engine:Destroy() end);engine=nil end
        store=nil
        if #errors==0 then
            attempt("owned marker",function() marker:Destroy() end)
        else
            pcall(function() state.Value="CleanupFailed" end)
        end
        if #errors>0 then
            warn("[WVS bootstrap] Cleanup incomplete; restart Play: "..table.concat(errors," | "))
            return false
        end
        print("[WVS bootstrap] Stopped: "..tostring(reason or "requested"))
        return true
    end
    local phase="connect"
    local ok,err=pcall(function()
        connect(stopRequest.Event,function() handle:Stop("explicit stop") end)
        -- Best effort if the script is removed. Explicit stop before disabling or
        -- destroying the LocalScript is the supported shutdown path.
        connect(owner.Destroying,function() handle:Stop("owner destroying") end)
        connect(owner.AncestryChanged,function()
            if not owner:IsDescendantOf(scripts) then handle:Stop("owner removed") end
        end)
        connect(marker.AncestryChanged,function()
            if marker.Parent~=player then handle:Stop("owned marker removed") end
        end)
        phase="dependencies"
        local Store=registry:Resolve("PresetStore")
        local Engine=registry:Resolve("VisualEngineStudio")
        local Lifecycle=registry:Resolve("PreviewLifecycle")
        phase="storage"
        -- Explicit opt-in only. The normal path does not discover a remote.
        store=Store.new(owner:GetAttribute("EnablePersistence")~=true)
        if handle._closed then store=nil;return end
        assert(owner:IsDescendantOf(scripts) and marker.Parent==player,"Startup cancelled")
        gui=player:FindFirstChildOfClass("PlayerGui")
        assert(gui,"PlayerGui removed during startup")
        assert(not gui:FindFirstChild(GUI),"Another preview mounted during startup")
        phase="engine"
        engine=Engine.new()
        phase="lifecycle"
        life=Lifecycle.new(player,engine,store)
        phase="mount"
        assert(life:Mount(),"UI mount failed")
        assert(not handle._closed,"Startup cancelled")
        state.Value="Running"
    end)
    if not ok then
        handle:Stop("startup failure")
        return nil,phase..": "..tostring(err)
    end
    if handle._closed then return nil,"Startup cancelled" end
    print("[WVS bootstrap] Running (Studio client)")
    return handle
end

return Bootstrap
