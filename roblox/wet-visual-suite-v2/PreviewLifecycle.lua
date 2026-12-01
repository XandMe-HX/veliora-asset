-- STEP 8.8: rebuild only owned UI. Engine and storage stay alive.
local Foundation=require(script.Parent.UIFoundation)
local Pages=require(script.Parent.VisualPages)
local Panel=require(script.Parent.PresetPanel)
local Lifecycle={}
Lifecycle.__index=Lifecycle
function Lifecycle.new(player,engine,store)
    return setmetatable({Player=player,Engine=engine,Store=store,_alive=true,_connections={},_history={}},Lifecycle)
end
local function dispose(object)
    if not object then return end
    local ok,err=pcall(function() object:Destroy() end)
    if not ok then warn("[WVS UI cleanup] "..tostring(err)) end
end
function Lifecycle:_unmount()
    for _,connection in ipairs(self._connections) do connection:Disconnect() end
    table.clear(self._connections)
    local panel,pages,ui=self.Panel,self.Pages,self.UI
    self.Panel=nil;self.Pages=nil;self.UI=nil
    dispose(panel);dispose(pages);dispose(ui)
end
function Lifecycle:Mount(state)
    if not self._alive or self.UI then return false end
    local parent=self.Player:FindFirstChildOfClass("PlayerGui")
    if not parent then return false end
    local ok,err=pcall(function()
        local prefs=state and table.clone(state.preferences) or self.Store:Get("ui")
        -- Rebuild is not a new session. Preserve current appearance even
        -- when Remember Theme or Remember Window is disabled.
        if state then prefs.rememberTheme=true;prefs.rememberWindow=true end
        self.UI=Foundation.new(parent,prefs)
        if state then
            self.UI:RestoreUIState(state)
            self.UI:SetThemePreference("rememberTheme",state.preferences.rememberTheme,false)
            self.UI:SetThemePreference("rememberWindow",state.preferences.rememberWindow,false)
        end
        self.Pages=Pages.new(self.UI,self.Engine,true)
        self.Panel=Panel.new(self.UI,self.Engine,self.Store)
        if state and state.selectedSlot then
            self.Panel.selected=state.selectedSlot
            self.Panel:Refresh(true)
        end
        if state and state.preferencesDirty then self.Panel:QueueUI() end
        local ui=self.UI
        table.insert(self._connections,ui.Gui.Destroying:Connect(function() self:_request(ui) end))
        table.insert(self._connections,ui.Gui.AncestryChanged:Connect(function()
            if not ui.Gui:IsDescendantOf(self.Player) then self:_request(ui) end
        end))
    end)
    if not ok then self:_unmount();warn("[WVS mount] "..tostring(err));return false end
    return true
end
function Lifecycle:_request(ui)
    if not self._alive or self._pending or self.UI~=ui then return end
    self._pending=true
    local state=ui:CaptureUIState()
    if self.Panel then
        state.selectedSlot=self.Panel.selected
        state.preferencesDirty=self.Panel._dirty
    end
    task.defer(function()
        if not self._alive then return end
        self:_unmount()
        local now=os.clock()
        for i=#self._history,1,-1 do
            if now-self._history[i]>10 then table.remove(self._history,i) end
        end
        if #self._history>=3 then
            self._pending=false
            warn("[WVS] UI recovery paused after repeated removals; restart the Studio preview.")
            return
        end
        table.insert(self._history,now)
        if not self.Player:FindFirstChildOfClass("PlayerGui") then
            self.Player:WaitForChild("PlayerGui",5)
        end
        if not self._alive then return end
        self._pending=false
        if not self:Mount(state) then warn("[WVS] UI rebuild failed; restart the Studio preview.") end
    end)
end
function Lifecycle:Destroy()
    if not self._alive then return end
    self._alive=false
    self:_unmount()
end
return Lifecycle
