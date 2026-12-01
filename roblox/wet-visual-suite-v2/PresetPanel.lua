-- STEP 8.6: native preset UI; no visual formula changes.
local PresetPanel={}
PresetPanel.__index=PresetPanel
function PresetPanel.new(ui,engine,store)
    local self=setmetatable({UI=ui,Engine=engine,Store=store,C=ui.Components,_cards={},_alive=true,selected=store:Get("presets").selectedSlot},PresetPanel)
    local function card(page,tab,title,description)
        local c=self.C:SectionCard(ui:GetContent(page,tab),title,description)
        table.insert(self._cards,c)
        return c
    end
    local function field(c,placeholder,multi)
        local box=Instance.new("TextBox")
        box.Name="Input";box.Size=UDim2.new(1,-4,0,multi and 112 or 36)
        box.Text="";box.PlaceholderText=placeholder
        box.ClearTextOnFocus=false;box.MultiLine=multi==true;box.TextWrapped=true
        box.TextXAlignment=Enum.TextXAlignment.Left;box.TextYAlignment=multi and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
        box.TextSize=13;box.Font=Enum.Font.Gotham;box.BorderSizePixel=0
        box.Parent=c.Content
        local radius=Instance.new("UICorner");radius.CornerRadius=UDim.new(0,8);radius.Parent=box
        local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,8);pad.PaddingRight=UDim.new(0,8);pad.Parent=box
        c:Bind(box,{BackgroundColor3="window",TextColor3="text",PlaceholderColor3="muted"})
        return box
    end
    local function action(c,label,callback)
        return self.C:Button(c.Content,{label=label,onClick=callback})
    end
    local function info(c)
        local l=Instance.new("TextLabel");l.Name="StorageStatus";l.BackgroundTransparency=1
        l.Size=UDim2.new(1,0,0,0);l.AutomaticSize=Enum.AutomaticSize.Y
        l.TextWrapped=true;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextSize=12;l.Font=Enum.Font.Gotham
        l.Parent=c.Content;c:Bind(l,{TextColor3="muted"});return l
    end
    local main=card("Presets","General","My Presets","Five personal slots. Load is explicit; no visual settings are applied at startup.")
    main.Root.LayoutOrder=-1
    self.Status=info(main)
    self.SlotButtons={}
    for i=1,5 do
        local slot=i
        self.SlotButtons[i]=action(main,"Slot "..i,function() self.selected=slot;self:Refresh(true) end)
    end
    self.Name=field(main,"Preset name (32 characters)")
    action(main,"Save Current",function()
        local slot,name,snapshot=self.selected,self.Name.Text,self.Engine:Snapshot()
        local function save(overwrite)
            self:Run(function() return store:Save(slot,name,snapshot,overwrite) end)
        end
        if store:Get("presets").slots[tostring(slot)] then
            self.C:Modal({title="Overwrite preset?",message="Replace only slot "..slot..".",onConfirm=function() save(true) end})
        else save(false) end
    end)
    action(main,"Load Selected",function() self:Run(function() return store:Load(self.selected,engine) end) end)
    local advanced=card("Presets","Advanced","Manage Selected Slot","Select a slot in General first.")
    self.AdvancedStatus=info(advanced)
    self.Rename=field(advanced,"New preset name")
    action(advanced,"Rename",function() self:Run(function() return store:Rename(self.selected,self.Rename.Text) end) end)
    action(advanced,"Duplicate to Empty Slot",function()
        self:Run(function()
            local ok,message=store:Duplicate(self.selected)
            if ok then self.selected=store:Get("presets").selectedSlot end
            return ok,message
        end)
    end)
    action(advanced,"Delete Selected",function()
        local slot=self.selected
        self.C:Modal({title="Delete preset?",message="Delete slot "..slot..". Current visual settings remain unchanged.",onConfirm=function()
            self:Run(function() return store:Delete(slot,true) end)
        end})
    end)
    local migration=card("Presets","Advanced","Import v1.7 JSON","Paste an existing legacy JSON document. Occupied slots are never overwritten.")
    local json=field(migration,"Paste legacy JSON here",true)
    action(migration,"Import Legacy Presets",function()
        self:Run(function()
            local ok,message=store:ImportLegacy(json.Text)
            if ok then self.selected=store:Get("presets").selectedSlot;json.Text="" end
            return ok,message
        end)
    end)
    local prefs=card("Settings","Interface","UI Preference Storage","Independent from visual presets.")
    self.UIStatus=info(prefs)
    action(prefs,"Save UI Preferences",function() self:SaveUI(true) end)
    self:Refresh(true)
    self._saveGeneration=0
    self._dirty=false
    ui.OnPreferencesChanged=function() self:QueueUI() end
    return self
end
function PresetPanel:Refresh(names)
    if not self._alive then return end
    local data=self.Store:Get("presets")
    for i,b in ipairs(self.SlotButtons) do
        local slot=data.slots[tostring(i)]
        b.Root.Text=(i==self.selected and "> " or "  ").."Slot "..i.." - "..(slot and slot.name or "Empty")
    end
    self.Status.Text="Storage: "..self.Store:Status("presets").." | Selected: "..self.selected
    self.AdvancedStatus.Text="Selected slot: "..self.selected
    self.UIStatus.Text="UI storage: "..self.Store:Status("ui")
    if names then
        local slot=data.slots[tostring(self.selected)]
        self.Name.Text=slot and slot.name or ""
        self.Rename.Text=slot and slot.name or ""
    end
end
function PresetPanel:Run(callback)
    if not self._alive then return end
    if self._busy then return end
    self._busy=true
    local called,ok,message=pcall(callback)
    self._busy=false
    if not self._alive then return end
    self:Refresh(called and ok==true)
    self.C:Notification({title=called and ok and "Preset operation" or "Operation failed",message=called and tostring(message) or "Operation interrupted"})
end
function PresetPanel:QueueUI()
    if not self._alive then return end
    self._dirty=true
    self._saveGeneration+=1
    local generation=self._saveGeneration
    self.UIStatus.Text="UI preferences changed; waiting to save"
    task.delay(2.5,function()
        if self._alive and self._saveGeneration==generation then self:SaveUI(false) end
    end)
end
function PresetPanel:SaveUI(show)
    if not self._alive then return end
    if show then self._saveGeneration+=1;self._dirty=true end
    local generation=self._saveGeneration
    local ok,message=self.Store:SaveUI(self.UI:ExportThemePreferences())
    if not self._alive then return end
    if generation==self._saveGeneration then
        self._dirty=not ok
        self.UIStatus.Text="UI storage: "..self.Store:Status("ui").." | "..tostring(message)
    end
    if show then self.C:Notification({title=ok and "UI preferences" or "Save failed",message=message}) end
end
function PresetPanel:Destroy()
    if not self._alive then return end
    self._alive=false
    self.UI.OnPreferencesChanged=nil
    for _,c in ipairs(self._cards) do c:Destroy() end
    table.clear(self._cards)
end
return PresetPanel
