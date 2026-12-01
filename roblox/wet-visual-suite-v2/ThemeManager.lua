-- Wet Visual Suite v2.0 / STEP 8.3
-- Native GUI-only theme registry; no Lighting or world effects.
local TweenService = game:GetService("TweenService")
local Manager = {}
Manager.__index = Manager

local rgb = Color3.fromRGB
local THEMES = {
    ["Noir Native"] = {
        window=rgb(17,17,17), sidebar=rgb(28,28,28), surface=rgb(36,36,36),
        selected=rgb(54,54,54), text=rgb(245,245,245), muted=rgb(163,163,163),
        accent=rgb(238,238,238), ink=rgb(17,17,17), border=rgb(117,117,117),
        glow=rgb(238,238,238), scrollbar=rgb(141,141,141),
    },
    ["Aurora Glass"] = {
        window=rgb(22,16,68), sidebar=rgb(40,32,107), surface=rgb(57,48,128),
        selected=rgb(35,87,217), text=rgb(243,242,255), muted=rgb(195,186,222),
        accent=rgb(56,200,245), ink=rgb(20,35,65), border=rgb(171,151,239),
        glow=rgb(124,93,255), scrollbar=rgb(112,155,240),
    },
}
local DEFAULTS = {
    theme="Noir Native", opacity=100, glass=70, glow=35, border=50,
    round=18, scale=100, animations=true, speed=100, rememberTheme=true,
    reducedMotion=false, sound=false,
    rememberWindow=true,snapLauncher=true,windowX=.5,windowY=.5,windowW=960,windowH=620,launcherX=1,launcherY=.5,
}
local RANGES = {
    opacity={40,100}, glass={0,100}, glow={0,100}, border={0,100},
    round={8,24}, scale={70,130}, speed={0,200},
    windowX={0,1},windowY={0,1},windowW={340,1600},windowH={280,1000},launcherX={0,1},launcherY={0,1},
}
local function valid(key, value)
    if key=="theme" then
        if type(value)=="string" and THEMES[value] then return value end
        return nil
    end
    local range=RANGES[key]
    if range then
        if type(value)~="number" or value~=value or math.abs(value)==math.huge then return nil end
        return math.clamp(value,range[1],range[2])
    end
    if type(DEFAULTS[key])=="boolean" and type(value)=="boolean" then return value end
    return nil
end
function Manager.new(preferences)
    local p=table.clone(DEFAULTS)
    if type(preferences)=="table" then
        for key in pairs(DEFAULTS) do
            local value=valid(key,preferences[key])
            if value~=nil then p[key]=value end
        end
    end
    if not p.rememberTheme then p.theme=DEFAULTS.theme end
    if not p.rememberWindow then for _,k in ipairs({"windowX","windowY","windowW","windowH"}) do p[k]=DEFAULTS[k] end end
    return setmetatable({_alive=true,_prefs=p,_registry={},_tweens={}},Manager)
end
function Manager:GetTheme() return self._prefs.theme end
function Manager:GetTokens() return table.clone(THEMES[self._prefs.theme]) end
function Manager:GetPreferences() return table.clone(self._prefs) end
function Manager:ExportPreferences()
    local out=self:GetPreferences()
    if not out.rememberTheme then out.theme=DEFAULTS.theme end
    if not out.rememberWindow then for _,k in ipairs({"windowX","windowY","windowW","windowH"}) do out[k]=DEFAULTS[k] end end
    return out
end
function Manager:IsAurora() return self:GetTheme()=="Aurora Glass" end
function Manager:SurfaceTransparency(role)
    local p=self._prefs
    local base=1-p.opacity/100
    if role=="window" or not self:IsAurora() then return base end
    local glass=p.glass/100
    local strength=role=="sidebar" and .16 or .24
    return math.clamp(base+(1-base)*glass*strength,0,.88)
end
function Manager:_cancel(object)
    local tween=self._tweens[object]
    if tween then
        self._tweens[object]=nil
        tween.connection:Disconnect()
        tween.destroying:Disconnect()
        tween.instance:Cancel()
        tween.instance:Destroy()
    end
end
function Manager:_apply(object,spec,animate,seconds)
    self:_cancel(object)
    local tokens=THEMES[self._prefs.theme]
    local goals={}
    local p=self._prefs
    local duration=math.min(2,(seconds or .25)*100/math.max(p.speed,1))
    local motion=animate==true and p.animations and not p.reducedMotion and p.speed>0
    for property, resolver in pairs(spec) do
        local value
        if type(resolver)=="function" then value=resolver(tokens,p,self)
        else value=tokens[resolver] end
        if value~=nil then
            local kind=typeof(value)
            if motion and (kind=="number" or kind=="Color3") then
                goals[property]=value
            else
                object[property]=value
            end
        end
    end
    if next(goals) then
        local tween=TweenService:Create(object,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goals)
        local record={instance=tween}
        self._tweens[object]=record
        record.destroying=object.Destroying:Connect(function() self:_cancel(object) end)
        record.connection=tween.Completed:Connect(function()
            if self._tweens[object]~=record then return end
            self._tweens[object]=nil
            record.connection:Disconnect()
            record.destroying:Disconnect()
            tween:Destroy()
        end)
        tween:Play()
    end
end
function Manager:Register(object,spec,animate,seconds)
    if not self._alive or typeof(object)~="Instance" or type(spec)~="table" then return false end
    self._registry[object]=table.clone(spec)
    self:_apply(object,spec,animate==true,seconds)
    return true
end
function Manager:Unregister(object)
    self:_cancel(object)
    self._registry[object]=nil
end
function Manager:Apply(animate)
    if not self._alive then return false end
    for object,spec in pairs(self._registry) do
        if object.Parent==nil then self:Unregister(object)
        else self:_apply(object,spec,animate) end
    end
    return true
end
function Manager:SetTheme(name,animate)
    if not self._alive or valid("theme",name)==nil then return false end
    self._prefs.theme=name
    return self:Apply(animate~=false)
end
function Manager:SetPreference(key,value,animate)
    if not self._alive then return false end
    if key=="theme" then return self:SetTheme(value,animate) end
    local result=valid(key,value)
    if result==nil then return false end
    self._prefs[key]=result
    return self:Apply(animate==true)
end
function Manager:SetGeometry(values)
    if not self._alive or type(values)~="table" then return false end
    local clean={}
    local keys={windowX=true,windowY=true,windowW=true,windowH=true,launcherX=true,launcherY=true}
    for k,v in pairs(values) do
        if not keys[k] then return false end
        local n=valid(k,v)
        if n==nil then return false end
        clean[k]=n
    end
    for k,v in pairs(clean) do self._prefs[k]=v end
    return true
end
function Manager:Destroy()
    if not self._alive then return end
    self._alive=false
    for object in pairs(self._tweens) do self:_cancel(object) end
    table.clear(self._registry)
end
return Manager
