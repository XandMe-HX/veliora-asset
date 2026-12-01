-- STEP 8.6. Install as Script in ServerScriptService.
-- Studio-only development storage; use a separate test experience.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() or not RunService:IsServer() then return end
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local DS=game:GetService("DataStoreService")
local folder=assert(RS:WaitForChild("WVSStorage",10),"Install WVSStorage first")
local Schema=require(folder:WaitForChild("StorageSchema"))
local stores={presets=DS:GetDataStore("WVS_Studio_VisualPresets_v4"),ui=DS:GetDataStore("WVS_Studio_UIPreferences_v4")}
local validate={presets=Schema.Presets,ui=Schema.Preferences}
local defaults={presets=Schema.Empty,ui=function() return Schema.Preferences({}) end}
local function revision(n) return type(n)=="number" and n>=0 and n<=9007199254740990 and n%1==0 end
local function decode(section,record)
    if record==nil then return {revision=0,data=defaults[section]()} end
    if type(record)~="table" or not revision(record.revision) then return nil end
    local data=validate[section](record.data)
    if not data then return nil end
    return {revision=record.revision,data=data}
end
local remote=Instance.new("RemoteFunction")
remote.Name="Storage"
local busy,last={},{}
remote.OnServerInvoke=function(player,op,section,payload,expected)
    if type(section)~="string" or not stores[section] or (op~="get" and op~="save") then return false,"Invalid request" end
    local id=player.UserId
    if busy[id] or os.clock()-(last[id] or -math.huge)<1 then return false,"Busy; retry shortly" end
    local data
    if op=="save" then
        if not revision(expected) then return false,"Invalid revision" end
        data=validate[section](payload)
        if not data then return false,"Invalid data" end
    end
    busy[id]=true;last[id]=os.clock()
    local ok,result,reason=pcall(function()
        local key="player_"..id
        if op=="get" then
            local record=decode(section,stores[section]:GetAsync(key))
            if not record then return nil,"Stored data invalid; no overwrite" end
            return record
        end
        local conflict=false
        local updated=stores[section]:UpdateAsync(key,function(old)
            local current=decode(section,old)
            if not current or current.revision~=expected then conflict=true;return nil end
            conflict=false
            return {revision=current.revision+1,data=data}
        end)
        if conflict or not updated then return nil,"Revision conflict; reload storage before saving" end
        return decode(section,updated)
    end)
    busy[id]=nil
    if player.Parent~=Players then last[id]=nil end
    if not ok then return false,"DataStore unavailable; nothing confirmed saved" end
    if not result then return false,reason or "Invalid stored record" end
    return true,result
end
Players.PlayerRemoving:Connect(function(player) last[player.UserId]=nil end)
remote.Parent=folder
