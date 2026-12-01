-- STEP 8.6: local preset controller. Shared schema belongs in ReplicatedStorage.
local Http=game:GetService("HttpService")
local folder=assert(game:GetService("ReplicatedStorage"):WaitForChild("WVSStorage",10),"WVSStorage missing")
local Schema=require(folder:WaitForChild("StorageSchema"))
local Store={}
Store.__index=Store
local validators={presets=Schema.Presets,ui=Schema.Preferences}
function Store.new(sessionOnly)
    local self=setmetatable({data={presets=Schema.Empty(),ui=Schema.Preferences({})},rev={},mode={},busy=false},Store)
    self.remote=not sessionOnly and folder:WaitForChild("Storage",3) or nil
    for _,section in ipairs({"presets","ui"}) do
        self.mode[section]="Session only"
        if self.remote and self.remote:IsA("RemoteFunction") then
            local ok,accepted,result=pcall(function() return self.remote:InvokeServer("get",section) end)
            local data=ok and accepted and type(result)=="table" and validators[section](result.data)
            if data then
                self.data[section]=data;self.rev[section]=result.revision;self.mode[section]="DataStore"
            end
            if section=="presets" then task.wait(1.05) end
        end
    end
    return self
end
function Store:Get(section) return validators[section](self.data[section]) end
function Store:Status(section) return self.mode[section] end
function Store:_save(section,data)
    if self.busy then return false,"Another storage operation is running" end
    data=validators[section](data)
    if not data then return false,"Invalid data" end
    if self.mode[section]~="DataStore" then
        self.data[section]=data
        return true,"Session only; not saved across sessions"
    end
    self.busy=true
    local ok,accepted,result=pcall(function()
        return self.remote:InvokeServer("save",section,data,self.rev[section])
    end)
    self.busy=false
    if not ok then return false,"Storage request failed" end
    if not accepted then return false,tostring(result) end
    local clean=type(result)=="table" and validators[section](result.data)
    if not clean then return false,"Invalid storage response" end
    self.data[section]=clean;self.rev[section]=result.revision
    return true,"Saved to DataStore"
end
function Store:SaveUI(prefs) return self:_save("ui",prefs) end
function Store:Save(slot,name,snapshot,overwrite)
    if not Schema.Slot(slot) then return false,"Invalid slot" end
    local data=self:Get("presets")
    local key=tostring(slot)
    if data.slots[key] and not overwrite then return false,"Overwrite requires confirmation" end
    name=Schema.Name(name);snapshot=Schema.Visual(snapshot,false)
    if not name or not snapshot then return false,"Invalid name or configuration" end
    data.slots[key]={name=name,data=snapshot};data.selectedSlot=slot
    return self:_save("presets",data)
end
function Store:Load(slot,engine)
    if not Schema.Slot(slot) then return false,"Invalid slot" end
    local entry=self:Get("presets").slots[tostring(slot)]
    if not entry then return false,"Empty slot" end
    if not engine:LoadSnapshot(entry.data) then return false,"Configuration rejected" end
    return true,"Loaded "..entry.name
end
function Store:Rename(slot,name)
    if not Schema.Slot(slot) then return false,"Invalid slot" end
    local data=self:Get("presets");local entry=data.slots[tostring(slot)]
    name=Schema.Name(name)
    if not entry or not name then return false,"Empty slot or invalid name" end
    entry.name=name
    return self:_save("presets",data)
end
function Store:Duplicate(slot)
    if not Schema.Slot(slot) then return false,"Invalid slot" end
    local data=self:Get("presets");local entry=data.slots[tostring(slot)]
    if not entry then return false,"Empty slot" end
    for i=1,5 do
        if not data.slots[tostring(i)] then
            local endPos=utf8.offset(entry.name,28)
            local stem=endPos and entry.name:sub(1,endPos-1) or entry.name
            data.slots[tostring(i)]={name=Schema.Name(stem.." Copy"),data=Schema.Visual(entry.data,false)}
            data.selectedSlot=i
            return self:_save("presets",data)
        end
    end
    return false,"All five slots are occupied"
end
function Store:Delete(slot,confirmed)
    if not Schema.Slot(slot) or not confirmed then return false,"Confirmation required" end
    local data=self:Get("presets")
    if not data.slots[tostring(slot)] then return false,"Empty slot" end
    data.slots[tostring(slot)]=nil
    return self:_save("presets",data)
end
function Store:ImportLegacy(json)
    if type(json)~="string" or #json>32768 then return false,"Invalid or oversized JSON" end
    local ok,decoded=pcall(Http.JSONDecode,Http,json)
    local migrated=ok and Schema.Migrate(decoded)
    if not migrated then return false,"Unsupported or invalid legacy preset" end
    local data=self:Get("presets")
    for key in pairs(migrated.slots) do
        if data.slots[key] then return false,"Import conflict in slot "..key.."; no slots changed" end
    end
    for key,value in pairs(migrated.slots) do data.slots[key]=value end
    data.selectedSlot=migrated.selectedSlot
    return self:_save("presets",data)
end
return Store
