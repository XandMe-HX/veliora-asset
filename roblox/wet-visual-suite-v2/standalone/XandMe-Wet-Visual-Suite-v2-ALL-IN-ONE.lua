-- STEP A.6 Wet Visual Suite 2.0.0-standalone-alpha.1; unverified native Studio alpha.
-- Native Studio client only; static factories, no external code loading.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() or not RunService:IsClient() then return end
local Registry=(function()
-- A.2: lexical module registry for a native Studio static bundle.
local Registry={}
Registry.__index=Registry

function Registry.new()
    return setmetatable({_definitions={},_cache={},_resolved={},_loading={},_stack={},_sealed=false},Registry)
end

function Registry:Register(name,dependencies,factory)
    assert(not self._sealed,"Bundle registry is sealed")
    assert(type(name)=="string" and name~="","Invalid module name")
    assert(not self._definitions[name],"Duplicate module: "..name)
    assert(type(dependencies)=="table" and type(factory)=="function","Invalid module definition: "..name)
    local allowed={}
    local ordered={}
    for _,dependency in ipairs(dependencies) do
        assert(type(dependency)=="string" and dependency~="" and not allowed[dependency],"Invalid or duplicate dependency in "..name)
        allowed[dependency]=true
        ordered[#ordered+1]=dependency
    end
    self._definitions[name]={allowed=allowed,ordered=ordered,factory=factory}
end

function Registry:Validate()
    local active,done,stack={},{},{}
    local function visit(name)
        local definition=self._definitions[name]
        assert(definition,"Missing module: "..name)
        if done[name] then return end
        if active[name] then
            error("Circular dependency: "..table.concat(stack," -> ").." -> "..name,0)
        end
        active[name]=true
        stack[#stack+1]=name
        for _,dependency in ipairs(definition.ordered) do visit(dependency) end
        stack[#stack]=nil
        active[name]=nil
        done[name]=true
    end
    for name in pairs(self._definitions) do visit(name) end
    return true
end

function Registry:Seal()
    self:Validate()
    self._sealed=true
    return self
end

function Registry:Resolve(name)
    assert(type(name)=="string","Invalid module name")
    local definition=self._definitions[name]
    assert(definition,"Unknown module: "..name)
    if self._resolved[name] then return self._cache[name] end
    local current=coroutine.running()
    if self._loading[name] then
        if self._loading[name]==current then
            error("Circular dependency: "..table.concat(self._stack," -> ").." -> "..name,0)
        end
        error("Concurrent initialization is unsupported: "..name,0)
    end
    if self._owner and self._owner~=current then
        error("Concurrent module resolution is unsupported: "..name,0)
    end
    self._owner=current
    self._loading[name]=current
    self._stack[#self._stack+1]=name
    local ok,value=pcall(function()
        local function import(dependency)
            assert(type(dependency)=="string" and definition.allowed[dependency],
                "Undeclared dependency in "..name..": "..tostring(dependency))
            return self:Resolve(dependency)
        end
        return definition.factory(import)
    end)
    self._stack[#self._stack]=nil
    self._loading[name]=nil
    if #self._stack==0 then self._owner=nil end
    if not ok then error("Module "..name.." failed: "..tostring(value),0) end
    assert(value~=nil,"Module returned nil: "..name)
    self._cache[name]=value
    self._resolved[name]=true
    return value
end

return Registry

end)()
local registry=Registry.new()

registry:Register("StorageSchema",{},function(import)
-- STEP 8.6: shared pure-data validation; install in ReplicatedStorage/WVSStorage.
local Schema={}
local DEFAULTS={
    enabled=true,autoApply=true,
    charEnabled=true,charReflectance=.45,charAccessoryBoost=.12,charGlossBias=.45,
    charMaterial="SmoothPlastic",shinyAccessories=true,
    varnishEnabled=true,applyToFloors=true,applyToWalls=true,
    applyToNamedObjects=true,overlayReflectance=.08,
    overlayTransparency=.83,overlayDarkness=.12,overlayExpand=.045,
    maxLayers=800,
    lightingEnabled=true,brightness=1.95,envSpecular=1,envDiffuse=.87,
    exposure=-.04,shadowSoftness=.22,shadowLift=.57,highlightProtection=.60,
    bloomIntensity=.15,bloomSize=27,bloomThreshold=1.13,
    contrast=.14,saturation=.12,ccBrightness=0,
    highlightSoftness=.35,shadowDetail=.50,shadowTone=.35,specularRetention=.65,
    dofEnabled=false,dofFocusDistance=24,dofInFocusRadius=20,
    dofNearIntensity=0,dofFarIntensity=.12,
    fogEnabled=true,atmosphereDensity=.32,atmosphereHaze=1.50,
    atmosphereGlare=.13,atmosphereOffset=.04,fogDistance=.52,fogTint=.45,
    sunRaysEnabled=true,sunRaysIntensity=.55,sunRaysSpread=.89,
    sunlightGlow=.40,
    terrainWaterReflectance=.22,terrainWaterTransparency=.25,
    terrainWaterWaveSize=.16,terrainWaterWaveSpeed=14,
    quality="Ultra",mode="Auto",
}

local FIELD_RANGES={
    charReflectance={0,1},charAccessoryBoost={0,.6},charGlossBias={0,1},
    overlayReflectance={0,.4},overlayTransparency={.55,.98},
    overlayDarkness={0,.35},overlayExpand={.01,.12},
    maxLayers={100,1200},brightness={.5,4},envSpecular={0,1},
    envDiffuse={0,1},exposure={-.5,.5},shadowSoftness={0,1},
    shadowLift={0,1},highlightProtection={0,1},
    bloomIntensity={0,.4},bloomSize={0,56},bloomThreshold={.5,2},
    contrast={0,.4},saturation={0,.4},ccBrightness={-.1,.1},
    highlightSoftness={0,1},shadowDetail={0,1},shadowTone={0,1},specularRetention={0,1},
    dofFocusDistance={1,200},dofInFocusRadius={0,100},
    dofNearIntensity={0,1},dofFarIntensity={0,1},
    atmosphereDensity={0,.6},atmosphereHaze={0,3.5},
    atmosphereGlare={0,1},atmosphereOffset={-.35,.65},
    fogDistance={0,1},fogTint={0,1},sunRaysIntensity={0,1},
    sunRaysSpread={0,1},sunlightGlow={0,1},terrainWaterReflectance={0,1},
    terrainWaterTransparency={0,1},terrainWaterWaveSize={0,1},
    terrainWaterWaveSpeed={0,40}
}

local qualities={Balanced=true,Ultra=true,["High Ultra"]=true,Max=true,Off=true,Custom=true}
local modes={Auto=true,Day=true,["Golden Hour"]=true,Sunset=true,Dusk=true,Night=true,["Neon Night"]=true,Cinematic=true,Realistic=true}
local uiDefaults={theme="Noir Native",opacity=100,glass=70,glow=35,border=50,round=18,scale=100,animations=true,speed=100,rememberTheme=true,reducedMotion=false,sound=false,rememberWindow=true,snapLauncher=true,windowX=.5,windowY=.5,windowW=960,windowH=620,launcherX=1,launcherY=.5}
local uiRanges={opacity={40,100},glass={0,100},glow={0,100},border={0,100},round={8,24},scale={70,130},speed={0,200},windowX={0,1},windowY={0,1},windowW={340,1600},windowH={280,1000},launcherX={0,1},launcherY={0,1}}
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<math.huge end
function Schema.Name(v)
    if type(v)~="string" or #v>128 or not utf8.len(v) then return nil end
    v=v:match("^%s*(.-)%s*$")
    if v=="" or v:find("[%c]") then return nil end
    local endPos=utf8.offset(v,33)
    return endPos and v:sub(1,endPos-1) or v
end
function Schema.Visual(data,legacy)
    if type(data)~="table" then return nil end
    local out={}
    local count=0
    for k,default in pairs(DEFAULTS) do
        local v=data[k]
        if v~=nil then
            local r=FIELD_RANGES[k]
            if r and finite(v) then
                v=math.clamp(v,r[1],r[2])
                if k=="maxLayers" then v=math.floor(v+.5) end
            elseif type(default)=="boolean" and type(v)=="boolean" then
                -- Preserve boolean exactly.
            elseif k=="quality" and type(v)=="string" and qualities[v] then
            elseif k=="mode" and type(v)=="string" and modes[v] then
            elseif k=="charMaterial" and (v=="Plastic" or v=="SmoothPlastic") then
            elseif legacy then v=default
            else return nil end
            count+=1
        elseif legacy then v=default
        else return nil end
        out[k]=v
    end
    if count==0 then return nil end
    if not out.enabled then out.quality="Off" elseif out.quality=="Off" then out.quality="Custom" end
    return out
end
function Schema.Preferences(data)
    if type(data)~="table" then return nil end
    local out={}
    for k,d in pairs(uiDefaults) do
        local v=data[k]
        if v==nil then v=d end
        local r=uiRanges[k]
        if r and finite(v) then v=math.clamp(v,r[1],r[2])
        elseif type(d)=="boolean" and type(v)=="boolean" then
        elseif k=="theme" and (v=="Noir Native" or v=="Aurora Glass") then
        else return nil end
        out[k]=v
    end
    if not out.rememberTheme then out.theme="Noir Native" end
    if not out.rememberWindow then for _,k in ipairs({"windowX","windowY","windowW","windowH"}) do out[k]=uiDefaults[k] end end
    return out
end
function Schema.Empty() return {version=4,slots={},selectedSlot=1} end
function Schema.Slot(i) return finite(i) and i%1==0 and i>=1 and i<=5 end
function Schema.Presets(data)
    if type(data)~="table" or data.version~=4 or type(data.slots)~="table" or not Schema.Slot(data.selectedSlot) then return nil end
    local out=Schema.Empty();out.selectedSlot=data.selectedSlot
    for i=1,5 do
        local key=tostring(i)
        local slot=data.slots[key]
        if slot~=nil then
            if type(slot)~="table" then return nil end
            local name=Schema.Name(slot.name)
            local visual=Schema.Visual(slot.data,false)
            if not name or not visual then return nil end
            out.slots[key]={name=name,data=visual}
        end
    end
    return out
end
function Schema.Migrate(data)
    if type(data)~="table" or type(data.slots)~="table" then return nil end
    local version=data.version==nil and 1 or tonumber(data.version)
    if version~=1 and version~=2 and version~=3 then return nil end
    local out=Schema.Empty()
    local count=0
    for i=1,3 do
        local slot=data.slots[tostring(i)]
        if slot==nil then slot=data.slots[i] end
        if slot~=nil then
            if type(slot)~="table" or type(slot.data)~="table" then return nil end
            local copy=table.clone(slot.data)
            if version<3 and finite(copy.sunRaysIntensity) then copy.sunRaysIntensity=math.clamp(copy.sunRaysIntensity*5.1,0,1) end
            local visual=Schema.Visual(copy,true)
            if not visual then return nil end
            out.slots[tostring(i)]={name=Schema.Name(slot.name) or ("Preset "..i),data=visual}
            count+=1
        end
    end
    if count==0 then return nil end
    local selected=tonumber(data.selectedSlot)
    if finite(selected) then out.selectedSlot=math.clamp(math.floor(selected),1,3) end
    return out
end
return Schema
end)

registry:Register("ThemeManager",{},function(import)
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
end)

registry:Register("MotionController",{},function(import)
-- STEP 8.7: owned UI tween lifecycle. No world effects.
local TweenService=game:GetService("TweenService")
local Motion={}
Motion.__index=Motion
function Motion.new(theme)
    return setmetatable({Theme=theme,_alive=true,_active={}},Motion)
end
function Motion:Duration(seconds)
    local p=self.Theme:GetPreferences()
    if not p.animations or p.reducedMotion or p.speed==0 then return 0 end
    return math.min(2,seconds*100/p.speed)
end
function Motion:Cancel(object,finish)
    local r=self._active[object]
    if not r then return end
    self._active[object]=nil
    r.connection:Disconnect()
    r.destroying:Disconnect()
    r.tween:Cancel();r.tween:Destroy()
    if finish and object.Parent then
        for k,v in pairs(r.goals) do object[k]=v end
        if r.done then r.done() end
    end
end
function Motion:Play(object,goals,seconds,done,instant,easing)
    if not self._alive then return false end
    self:Cancel(object,false)
    local duration=instant and 0 or self:Duration(seconds)
    if duration==0 then
        for k,v in pairs(goals) do object[k]=v end
        if done then done() end
        return true
    end
    local tween=TweenService:Create(object,TweenInfo.new(duration,easing or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goals)
    local record={tween=tween,goals=goals,done=done}
    self._active[object]=record
    record.destroying=object.Destroying:Connect(function() self:Cancel(object,false) end)
    record.connection=tween.Completed:Connect(function(state)
        if self._active[object]~=record then return end
        self._active[object]=nil
        record.connection:Disconnect();record.destroying:Disconnect();tween:Destroy()
        if state==Enum.PlaybackState.Completed and self._alive and done then done() end
    end)
    tween:Play()
    return true
end
function Motion:FinishAll()
    local objects={}
    for object in pairs(self._active) do table.insert(objects,object) end
    for _,object in ipairs(objects) do self:Cancel(object,true) end
end
function Motion:Count()
    local count=0
    for _ in pairs(self._active) do count+=1 end
    return count
end
function Motion:Destroy()
    if not self._alive then return end
    self._alive=false
    local objects={}
    for object in pairs(self._active) do table.insert(objects,object) end
    for _,object in ipairs(objects) do self:Cancel(object,false) end
end
return Motion
end)

registry:Register("Components",{},function(import)
-- Wet Visual Suite v2.0 / STEP 8.4
-- GUI-only reusable components for Roblox Studio experiences you own.
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local C={}
C.__index=C

local function make(class,parent,name,props)
    local o=Instance.new(class)
    o.Name=name
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=parent
    return o
end
local function round(o,r)
    return make("UICorner",o,"Corner",{CornerRadius=UDim.new(0,r)})
end
local function list(o,pad)
    return make("UIListLayout",o,"Layout",{Padding=UDim.new(0,pad),SortOrder=Enum.SortOrder.LayoutOrder})
end
local function padding(o,n)
    make("UIPadding",o,"Padding",{PaddingTop=UDim.new(0,n),PaddingBottom=UDim.new(0,n),PaddingLeft=UDim.new(0,n),PaddingRight=UDim.new(0,n)})
end
local function text(parent,name,value,size,props)
    local p={Text=tostring(value or ""),TextSize=size,Font=Enum.Font.Gotham,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true}
    for k,v in pairs(props or {}) do p[k]=v end
    return make("TextLabel",parent,name,p)
end
local function button(parent,name,value,props)
    local p={Text=tostring(value or ""),TextSize=13,Font=Enum.Font.GothamMedium,
        AutoButtonColor=false,BorderSizePixel=0,Selectable=true,TextTruncate=Enum.TextTruncate.AtEnd}
    for k,v in pairs(props or {}) do p[k]=v end
    local b=make("TextButton",parent,name,p)
    round(b,8)
    return b
end
local function row(parent,name,height)
    return make("Frame",parent,name,{Size=UDim2.new(1,-4,0,height),BackgroundTransparency=1})
end
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function invoke(fn,...)
    if type(fn)=="function" then
        local ok,err=pcall(fn,...)
        if not ok then warn("[WVS UI] "..tostring(err)) end
    end
end

function C.new(theme,screen,motion,acquire)
    assert(theme and screen:IsA("ScreenGui"),"Expected ThemeManager and ScreenGui")
    local self=setmetatable({_alive=true,Theme=theme,Screen=screen,_handles={},_roots={},_connections={}},C)
    self.Motion=motion
    if acquire then acquire(self) end
    -- Optional developer-owned, permitted Sound template. No external asset ID.
    local template=script:FindFirstChild("UIClick")
    if template and template:IsA("Sound") then
        self.ClickSound=template:Clone()
        self.ClickSound.Looped=false
        self.ClickSound.Volume=math.min(self.ClickSound.Volume,.25)
        self.ClickSound.Parent=screen
    end
    self.Overlay=make("Frame",screen,"ComponentOverlay",{Size=UDim2.fromScale(1,1),
        BackgroundTransparency=1,ZIndex=30,Active=false})
    self.ToastStack=make("Frame",self.Overlay,"ToastStack",{AnchorPoint=Vector2.new(1,1),
        Position=UDim2.new(1,-16,1,-16),Size=UDim2.new(1,-32,0,0),AutomaticSize=Enum.AutomaticSize.Y,
        BackgroundTransparency=1,ZIndex=31})
    make("UISizeConstraint",self.ToastStack,"MaxWidth",{MaxSize=Vector2.new(340,10000)})
    list(self.ToastStack,8)
    self._connections[1]=UIS.InputChanged:Connect(function(input)
        local d=self._drag
        if d and ((d.touch and input==d.input) or (not d.touch and input.UserInputType==Enum.UserInputType.MouseMovement)) then
            d.update(input.Position.X)
        end
    end)
    self._connections[2]=UIS.InputEnded:Connect(function(input)
        local d=self._drag
        if d and ((d.touch and input==d.input) or (not d.touch and input.UserInputType==Enum.UserInputType.MouseButton1)) then
            self:_endDrag(true)
        end
    end)
    self._connections[3]=UIS.WindowFocusReleased:Connect(function() self:_endDrag(false) end)
    self._connections[4]=UIS.InputBegan:Connect(function(input,processed)
        if UIS:GetFocusedTextBox() then return end
        if input.KeyCode==Enum.KeyCode.Escape and self._modal then
            self._modal:Cancel()
        elseif not processed and not UIS:GetFocusedTextBox() and self._dropdown and input.KeyCode==Enum.KeyCode.Escape then
            self._dropdown:SetExpanded(false)
        end
    end)
    return self
end
function C:_motion(object,goals,seconds,done,instant)
    if self.Motion then return self.Motion:Play(object,goals,seconds,done,instant) end
    for k,v in pairs(goals) do object[k]=v end
    if done then done() end
    return true
end
function C:_sound()
    if self.ClickSound and self.Theme:GetPreferences().sound then
        self.ClickSound:Play()
    end
end
function C:HasModal() return self._modal~=nil end
function C:DismissTransient()
    self:_endDrag(false)
    if self._dropdown then self._dropdown:SetExpanded(false,true) end
    for h in pairs(self._handles) do
        if h._hideTooltip then h._hideTooltip() end
    end
end
function C:_handle(root)
    local h={Root=root,_alive=true,_connections={},_bindings={},_children={},_cleanup={}}
    local owner=self
    self._handles[h]=true
    self._roots[root]=h
    local ancestor=root.Parent
    while ancestor do
        local parentHandle=self._roots[ancestor]
        if parentHandle then
            table.insert(parentHandle._children,h)
            h._parentHandle=parentHandle
            break
        end
        ancestor=ancestor.Parent
    end
    function h:Connect(signal,fn)
        local con=signal:Connect(fn)
        table.insert(self._connections,con)
        return con
    end
    function h:Bind(object,spec)
        self._bindings[object]=spec
        owner.Theme:Register(object,spec)
    end
    function h:Refresh(object,animate,seconds)
        if self._alive and self._bindings[object] then
            owner.Theme:Register(object,self._bindings[object],animate,seconds)
        end
    end
    function h:Destroy(external)
        if not self._alive then return end
        self._alive=false
        for _,fn in ipairs(self._cleanup) do invoke(fn) end
        local children=table.clone(self._children)
        for _,child in ipairs(children) do child:Destroy() end
        table.clear(self._children)
        if self._parentHandle then
            local siblings=self._parentHandle._children
            local index=table.find(siblings,self)
            if index then table.remove(siblings,index) end
            self._parentHandle=nil
        end
        for _,con in ipairs(self._connections) do con:Disconnect() end
        for object in pairs(self._bindings) do owner.Theme:Unregister(object) end
        owner._handles[self]=nil
        owner._roots[self.Root]=nil
        if not external then self.Root:Destroy() end
    end
    h:Connect(root.Destroying,function() h:Destroy(true) end)
    return h
end
function C:_label(h,parent,name,value,size,props,role)
    local l=text(parent,name,value,size,props)
    h:Bind(l,{TextColor3=role or "text"})
    return l
end
function C:_button(h,b,active,disabled,primary)
    local hovered=false
    local scale=make("UIScale",b,"PressScale",{Scale=1})
    local function selected() return active and active() or false end
    local function locked() return disabled and disabled() or false end
    h:Bind(b,{
        BackgroundColor3=function(t)
            if locked() then return t.sidebar end
            if selected() or primary then return t.accent end
            return hovered and t.selected or t.surface
        end,
        TextColor3=function(t)
            if locked() then return t.muted end
            return (selected() or primary) and t.ink or t.text
        end,
    })
    h:Connect(b.MouseEnter,function() hovered=true;h:Refresh(b,true,.14) end)
    h:Connect(b.MouseLeave,function() hovered=false;h:Refresh(b,true,.14) end)
    h:Connect(b.SelectionGained,function() hovered=true;h:Refresh(b,true,.14) end)
    h:Connect(b.SelectionLost,function() hovered=false;h:Refresh(b,true,.14);self:_motion(scale,{Scale=1},.1) end)
    h:Connect(b.MouseButton1Down,function() if not locked() then self:_motion(scale,{Scale=.98},.1) end end)
    h:Connect(b.MouseButton1Up,function() self:_motion(scale,{Scale=1},.1) end)
    h:Connect(b.MouseLeave,function() self:_motion(scale,{Scale=1},.1) end)
    h:Connect(b.Activated,function() if not locked() then self:_sound() end end)
end
function C:Button(parent,opts)
    local b=button(parent,"Button",opts.label,{Size=UDim2.new(1,-4,0,36)})
    local h=self:_handle(b)
    local disabled=false
    self:_button(h,b,nil,function() return disabled end,opts.primary)
    function h:SetDisabled(v)
        disabled=v==true;b.Selectable=not disabled;b.Active=not disabled;self:Refresh(b)
    end
    h:Connect(b.Activated,function() if not disabled then invoke(opts.onClick) end end)
    return h
end
function C:SectionCard(parent,title,description)
    local root=make("Frame",parent,"SectionCard",{Size=UDim2.new(1,-4,0,0),
        AutomaticSize=Enum.AutomaticSize.Y,BorderSizePixel=0})
    local h=self:_handle(root)
    h:Bind(root,{BackgroundColor3="surface",BackgroundTransparency=function(_,_,m) return m:SurfaceTransparency("surface") end})
    local corner=round(root,12)
    h:Bind(corner,{CornerRadius=function(_,p) return UDim.new(0,math.max(6,p.round-6)) end})
    padding(root,12);list(root,8)
    self:_label(h,root,"Title",title,16,{Size=UDim2.new(1,0,0,24),LayoutOrder=1})
    if description and description~="" then
        self:_label(h,root,"Description",description,12,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2},"muted")
    end
    h.Content=make("Frame",root,"Content",{Size=UDim2.new(1,0,0,0),
        AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=3})
    list(h.Content,8)
    return h
end
function C:_endDrag(commit)
    local d=self._drag
    if not d then return end
    self._drag=nil
    if d.scroll and d.scroll.Parent then d.scroll.ScrollingEnabled=d.wasScrolling end
    if d.handle._alive then
        if commit then invoke(d.commit,d.handle:GetValue())
        elseif d.rollback then d.handle:SetValue(d.startValue,true) end
    end
end
function C:Slider(parent,opts)
    local min,max,step=opts.min,opts.max,opts.step or .01
    assert(finite(min) and finite(max) and max>min and finite(step) and step>0,"Invalid slider bounds")
    local root=row(parent,"Slider",72)
    local h=self:_handle(root)
    local disabled=false
    local owner=self
    local function normalize(n)
        if not finite(n) then return nil end
        if n<=min then return min elseif n>=max then return max end
        return math.clamp(min+math.floor((n-min)/step+.5)*step,min,max)
    end
    local default=normalize(opts.default) or min
    local value=default
    self:_label(h,root,"Label",opts.label,14,{Size=UDim2.new(1,-114,0,28)})
    local input=make("TextBox",root,"Numeric",{Size=UDim2.fromOffset(72,28),
        Position=UDim2.new(1,-106,0,0),ClearTextOnFocus=false,TextSize=13,
        Font=Enum.Font.Gotham,BorderSizePixel=0,TextEditable=true})
    round(input,6);h:Bind(input,{BackgroundColor3="window",TextColor3="text"})
    local reset=button(root,"Reset","Reset",{Size=UDim2.fromOffset(32,28),Position=UDim2.new(1,-32,0,0),TextSize=10})
    self:_button(h,reset,nil,function() return disabled end)
    local hit=button(root,"TrackHit","",{Size=UDim2.new(1,0,0,44),Position=UDim2.fromOffset(0,28),BackgroundTransparency=1})
    local track=make("Frame",hit,"Track",{Position=UDim2.new(0,7,.5,-2),Size=UDim2.new(1,-14,0,4),BorderSizePixel=0})
    round(track,2);h:Bind(track,{BackgroundColor3="border"})
    local fill=make("Frame",track,"Fill",{Size=UDim2.fromScale(0,1),BorderSizePixel=0})
    round(fill,2);h:Bind(fill,{BackgroundColor3=function(t) return disabled and t.muted or t.accent end})
    local thumb=make("Frame",track,"Thumb",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(14,14),BorderSizePixel=0})
    round(thumb,7);h:Bind(thumb,{BackgroundColor3=function(t) return disabled and t.muted or t.accent end})
    local function draw()
        local alpha=(value-min)/(max-min)
        fill.Size=UDim2.fromScale(alpha,1);thumb.Position=UDim2.fromScale(alpha,.5)
        if not input:IsFocused() then input.Text=string.format("%.6g",value) end
    end
    function h:GetValue() return value end
    function h:SetValue(n,silent)
        if not self._alive or disabled then return false end
        if not finite(n) then return false end
        n=silent and math.clamp(n,min,max) or normalize(n)
        local changed=n~=value;value=n;draw()
        if changed and not silent then invoke(opts.onChange,value) end
        return true
    end
    function h:Reset()
        if self:SetValue(default) then invoke(opts.onCommit,value);return true end
        return false
    end
    function h:SetDisabled(v)
        if v==true and owner._drag and owner._drag.handle==self then owner:_endDrag(false) end
        disabled=v==true
        hit.Selectable=not disabled;hit.Active=not disabled;input.TextEditable=not disabled
        reset.Active=not disabled;reset.Selectable=not disabled
        self:Refresh(fill);self:Refresh(thumb);self:Refresh(reset)
    end
    h:Connect(input.FocusLost,function()
        local n=tonumber(input.Text)
        if h:SetValue(n) then invoke(opts.onCommit,value) end
        draw()
    end)
    h:Connect(reset.Activated,function() h:Reset() end)
    local function update(x)
        if track.AbsoluteSize.X>0 then
            h:SetValue(min+(max-min)*math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1))
        end
    end
    h:Connect(hit.InputBegan,function(i)
        if disabled or owner._drag then return end
        local touch=i.UserInputType==Enum.UserInputType.Touch
        if not touch and i.UserInputType~=Enum.UserInputType.MouseButton1 then return end
        local scroll=root:FindFirstAncestorWhichIsA("ScrollingFrame")
        owner._drag={handle=h,input=i,touch=touch,update=update,commit=opts.onCommit,rollback=opts.onCommit~=nil and opts.onChange==nil,startValue=value,scroll=scroll,wasScrolling=scroll and scroll.ScrollingEnabled}
        if scroll then scroll.ScrollingEnabled=false end
        update(i.Position.X)
    end)
    h:Connect(UIS.InputBegan,function(i,processed)
        if processed or disabled or GuiService.SelectedObject~=hit or UIS:GetFocusedTextBox() then return end
        local delta=i.KeyCode==Enum.KeyCode.Left and -step or i.KeyCode==Enum.KeyCode.Right and step or 0
        if delta~=0 and h:SetValue(value+delta) then invoke(opts.onCommit,value) end
    end)
    table.insert(h._cleanup,function() if owner._drag and owner._drag.handle==h then owner:_endDrag(false) end end)
    draw();return h
end
function C:Toggle(parent,opts)
    local root=row(parent,"Toggle",44)
    local h=self:_handle(root)
    local value=opts.default==true
    local disabled=false
    self:_label(h,root,"Label",opts.label,14,{Size=UDim2.new(1,-62,1,0)})
    local hit=button(root,"ToggleHit","",{Size=UDim2.fromOffset(52,44),Position=UDim2.new(1,-52,0,0),BackgroundTransparency=1})
    local track=make("Frame",hit,"Track",{Size=UDim2.fromOffset(42,24),Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0})
    round(track,12)
    local thumb=make("Frame",track,"Thumb",{Size=UDim2.fromOffset(18,18),BorderSizePixel=0})
    round(thumb,9)
    h:Bind(track,{BackgroundColor3=function(t) return disabled and t.sidebar or value and t.accent or t.selected end})
    h:Bind(thumb,{BackgroundColor3=function(t) return disabled and t.muted or value and t.ink or t.text end})
    local function draw(animate)
        self:_motion(thumb,{Position=UDim2.fromOffset(value and 21 or 3,3)},.15,nil,not animate)
        h:Refresh(track,animate,.15);h:Refresh(thumb,animate,.15)
    end
    function h:GetValue() return value end
    function h:SetValue(v,silent)
        if not self._alive or disabled or type(v)~="boolean" then return false end
        local changed=v~=value;value=v;draw(changed and not silent)
        if changed and not silent then invoke(opts.onChange,value) end
        return true
    end
    function h:SetDisabled(v) disabled=v==true;hit.Selectable=not disabled;hit.Active=not disabled;draw() end
    h:Connect(hit.Activated,function() if h:SetValue(not value) then self:_sound() end end)
    draw();return h
end
local function optionsOf(opts)
    local values,seen={},{}
    for _,v in ipairs(opts.options or {}) do
        assert(type(v)=="string" and not seen[v],"Expected unique string options")
        seen[v]=true;table.insert(values,v)
    end
    assert(#values>0,"Options required")
    return values,seen
end
function C:Dropdown(parent,opts)
    local values,seen=optionsOf(opts)
    local owner=self
    local root=make("Frame",parent,"Dropdown",{Size=UDim2.new(1,-4,0,44),BackgroundTransparency=1})
    local h=self:_handle(root)
    local value=seen[opts.default] and opts.default or values[1]
    local expanded,disabled=false,false
    local panelHeight=math.min(#values*40,160)
    root.ClipsDescendants=true
    self:_label(h,root,"Label",opts.label,14,{Size=UDim2.new(.45,0,0,36)})
    local trigger=button(root,"Trigger",value,{Size=UDim2.new(.55,0,0,36),Position=UDim2.fromScale(.45,0)})
    self:_button(h,trigger,nil,function() return disabled end)
    local panel=make("ScrollingFrame",root,"Options",{Size=UDim2.new(1,0,0,math.min(#values*40,160)),
        Position=UDim2.fromOffset(0,44),BackgroundTransparency=1,BorderSizePixel=0,
        ScrollBarThickness=3,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false})
    list(panel,4)
    local buttons={}
    function h:GetValue() return value end
    function h:SetExpanded(v,instant)
        if not self._alive or (disabled and v) then return false end
        if v and owner._dropdown and owner._dropdown~=self then owner._dropdown:SetExpanded(false,true) end
        expanded=v==true
        if expanded then panel.Visible=true;owner._dropdown=self
        elseif owner._dropdown==self then owner._dropdown=nil end
        owner:_motion(root,{Size=UDim2.new(1,-4,0,44+(expanded and panelHeight or 0))},.16,function()
            if h._alive and not expanded then panel.Visible=false end
        end,instant)
        return true
    end
    function h:SetValue(v,silent)
        if not self._alive or disabled or not seen[v] then return false end
        local changed=v~=value;value=v;trigger.Text=value
        for _,b in ipairs(buttons) do self:Refresh(b) end
        self:SetExpanded(false)
        if changed and not silent then invoke(opts.onChange,value) end
        return true
    end
    function h:SetDisabled(v)
        disabled=v==true;trigger.Active=not disabled;trigger.Selectable=not disabled
        if disabled then self:SetExpanded(false,true) end
        self:Refresh(trigger)
    end
    for i,v in ipairs(values) do
        local key=v
        local b=button(panel,"Option"..i,key,{Size=UDim2.new(1,-6,0,36),LayoutOrder=i})
        self:_button(h,b,function() return value==key end)
        table.insert(buttons,b)
        h:Connect(b.Activated,function() h:SetValue(key) end)
    end
    h:Connect(trigger.Activated,function() h:SetExpanded(not expanded) end)
    table.insert(h._cleanup,function() if owner._dropdown==h then owner._dropdown=nil end end)
    return h
end
function C:Tab(parent,opts)
    local values,seen=optionsOf(opts)
    local root=row(parent,"TabGroup",36)
    local h=self:_handle(root)
    local value=seen[opts.default] and opts.default or values[1]
    local buttons={}
    function h:GetValue() return value end
    function h:SetValue(v,silent)
        if not self._alive or not seen[v] then return false end
        local changed=v~=value;value=v
        for _,b in ipairs(buttons) do self:Refresh(b,changed and not silent,.18) end
        if changed and not silent then invoke(opts.onChange,value) end
        return true
    end
    for i,v in ipairs(values) do
        local key=v
        local b=button(root,"Tab"..i,key,{Position=UDim2.fromScale((i-1)/#values,0),Size=UDim2.new(1/#values,-4,1,0)})
        self:_button(h,b,function() return value==key end)
        table.insert(buttons,b);h:Connect(b.Activated,function() h:SetValue(key) end)
    end
    return h
end

-- Original monochrome line icons drawn from Frames; no remote image IDs.
local PATHS={
    Overview={{{3,3},{10,3},{10,10},{3,10},{3,3}},{{14,3},{21,3},{21,10},{14,10},{14,3}},{{3,14},{10,14},{10,21},{3,21},{3,14}},{{14,14},{21,14},{21,21},{14,21},{14,14}}},
    Looks={{{12,2},{21,8},{21,16},{12,22},{3,16},{3,8},{12,2}},{{12,2},{15,13},{12,22},{9,11},{12,2}}},
    Lighting={{{12,7},{17,9},{17,15},{12,17},{7,15},{7,9},{12,7}},{{12,1},{12,4}},{{12,20},{12,23}},{{1,12},{4,12}},{{20,12},{23,12}},{{4,4},{6,6}},{{18,18},{20,20}},{{4,20},{6,18}},{{18,6},{20,4}}},
    Shadows={{{12,2},{19,5},{22,12},{19,19},{12,22},{5,19},{2,12},{5,5},{12,2}},{{12,2},{12,22}}},
    Characters={{{12,3},{16,5},{16,10},{12,12},{8,10},{8,5},{12,3}},{{3,21},{3,18},{7,14},{17,14},{21,18},{21,21}}},
    Reflection={{{2,7},{12,2},{22,7},{12,12},{2,7}},{{2,12},{12,17},{22,12}},{{2,17},{12,22},{22,17}}},
    Water={{{12,2},{20,13},{20,17},{16,21},{8,21},{4,17},{4,13},{12,2}}},
    Atmosphere={{{3,8},{7,5},{12,8},{16,4},{21,8}},{{2,12},{22,12}},{{5,17},{19,17}},{{8,21},{16,21}}},
    Camera={{{2,7},{7,7},{9,4},{15,4},{17,7},{22,7},{22,20},{2,20},{2,7}},{{12,10},{16,12},{16,16},{12,18},{8,16},{8,12},{12,10}}},
    Presets={{{6,2},{18,2},{18,22},{12,17},{6,22},{6,2}}},
    Settings={{{9,3},{15,3},{17,7},{21,9},{21,15},{17,17},{15,21},{9,21},{7,17},{3,15},{3,9},{7,7},{9,3}},{{12,8},{16,12},{12,16},{8,12},{12,8}}},
    Info={{{12,2},{19,5},{22,12},{19,19},{12,22},{5,19},{2,12},{5,5},{12,2}},{{12,11},{12,17}},{{12,7},{12,8}}},
    Close={{{5,5},{19,19}},{{19,5},{5,19}}},
    Check={{{3,12},{9,18},{21,6}}},
    Warning={{{12,2},{23,21},{1,21},{12,2}},{{12,9},{12,14}},{{12,17},{12,18}}},
}
function C:Icon(parent,name,size,role)
    size=size or 20
    local root=make("Frame",parent,"Icon_"..name,{Size=UDim2.fromOffset(size,size),BackgroundTransparency=1})
    local h=self:_handle(root)
    for _,path in ipairs(PATHS[name] or PATHS.Info) do
        for i=2,#path do
            local a,b=path[i-1],path[i]
            local dx,dy=b[1]-a[1],b[2]-a[2]
            local line=make("Frame",root,"Stroke",{AnchorPoint=Vector2.new(.5,.5),
                Position=UDim2.fromScale((a[1]+b[1])/48,(a[2]+b[2])/48),
                Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)*size/24+1,1.6),
                Rotation=math.deg(math.atan2(dy,dx)),BorderSizePixel=0})
            round(line,1);h:Bind(line,{BackgroundColor3=role or "text"})
        end
    end
    return h
end
function C:Tooltip(target,message)
    local root=make("Frame",self.Overlay,"Tooltip",{Size=UDim2.fromOffset(210,0),
        AutomaticSize=Enum.AutomaticSize.Y,Visible=false,ZIndex=60,BorderSizePixel=0})
    local h=self:_handle(root);round(root,8);padding(root,8)
    h:Bind(root,{BackgroundColor3="surface"})
    self:_label(h,root,"Message",message,12,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,ZIndex=61})
    local generation=0
    local scale=make("UIScale",root,"TooltipScale",{Scale=1})
    local function hide()
        generation+=1
        if self.Motion then self.Motion:Cancel(scale,false) end
        root.Visible=false
    end
    h._hideTooltip=hide
    local function show()
        generation+=1;local token=generation
        task.delay(.35,function()
            if not h._alive or token~=generation or not target.Parent then return end
            local p=target.AbsolutePosition-self.Overlay.AbsolutePosition
            local x=math.clamp(p.X,0,math.max(0,self.Overlay.AbsoluteSize.X-210))
            local y=math.clamp(p.Y+target.AbsoluteSize.Y+5,0,math.max(0,self.Overlay.AbsoluteSize.Y-root.AbsoluteSize.Y-8))
            if not self.Overlay.Visible then return end
            root.Position=UDim2.fromOffset(x,y);root.Visible=true
            scale.Scale=.96;self:_motion(scale,{Scale=1},.12)
        end)
    end
    h:Connect(target.MouseEnter,show);h:Connect(target.MouseLeave,hide)
    h:Connect(target.SelectionGained,show);h:Connect(target.SelectionLost,hide)
    h:Connect(target.Destroying,function() h:Destroy() end)
    return h
end
function C:Modal(opts)
    if self._modal then self._modal:Cancel() end
    local owner=self
    local shield=make("TextButton",self.Overlay,"ModalShield",{Size=UDim2.fromScale(1,1),
        BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.4,Text="",
        AutoButtonColor=false,Selectable=false,ZIndex=70})
    local h=self:_handle(shield)
    self._modal=h
    local panel=make("Frame",shield,"Dialog",{Size=UDim2.new(1,-32,0,0),AutomaticSize=Enum.AutomaticSize.Y,
        Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),ZIndex=71,BorderSizePixel=0})
    make("UISizeConstraint",panel,"Bounds",{MaxSize=Vector2.new(360,10000)})
    round(panel,14);padding(panel,16);list(panel,12)
    h:Bind(panel,{BackgroundColor3="surface"})
    self:_label(h,panel,"Title",opts.title,18,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=1,ZIndex=72})
    self:_label(h,panel,"Message",opts.message,13,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2,ZIndex=72},"muted")
    local actions=make("Frame",panel,"Actions",{Size=UDim2.new(1,0,0,40),BackgroundTransparency=1,LayoutOrder=3,ZIndex=72})
    local cancel=button(actions,"Cancel","Cancel",{Size=UDim2.new(.5,-4,1,0),ZIndex=73})
    local confirm=button(actions,"Confirm",opts.confirmLabel or "Confirm",{Size=UDim2.new(.5,-4,1,0),Position=UDim2.fromScale(.5,0),ZIndex=73})
    self:_button(h,cancel);self:_button(h,confirm,nil,nil,true)
    local scale=make("UIScale",panel,"ModalScale",{Scale=.96})
    self:_motion(scale,{Scale=1},.22)
    local previous=GuiService.SelectedObject
    GuiService.SelectedObject=cancel
    table.insert(h._cleanup,function()
        if owner._modal==h then owner._modal=nil end
        if previous and previous.Parent then GuiService.SelectedObject=previous
        else GuiService.SelectedObject=nil end
    end)
    function h:Cancel() if not self._alive then return end;self:Destroy();invoke(opts.onCancel) end
    function h:Confirm() if not self._alive then return end;self:Destroy();invoke(opts.onConfirm) end
    h:Connect(cancel.Activated,function() h:Cancel() end)
    h:Connect(confirm.Activated,function() h:Confirm() end)
    return h
end
function C:Notification(opts)
    local root=make("Frame",self.ToastStack,"Notification",{Size=UDim2.new(1,0,0,0),
        AutomaticSize=Enum.AutomaticSize.Y,BorderSizePixel=0,ZIndex=32})
    local h=self:_handle(root);round(root,10);padding(root,12);list(root,4)
    h:Bind(root,{BackgroundColor3="surface"})
    self:_label(h,root,"Title",opts.title,14,{Size=UDim2.new(1,0,0,20),LayoutOrder=1,ZIndex=33})
    self:_label(h,root,"Message",opts.message,12,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2,ZIndex=33},"muted")
    local dismiss=button(root,"Dismiss","Dismiss",{Size=UDim2.new(1,0,0,26),LayoutOrder=3,ZIndex=33,TextSize=11})
    self:_button(h,dismiss);h:Connect(dismiss.Activated,function() h:Destroy() end)
    local scale=make("UIScale",root,"ToastScale",{Scale=.96})
    self:_motion(scale,{Scale=1},.18)
    local duration=finite(opts.duration) and math.clamp(opts.duration,1,15) or 3
    task.delay(duration,function()
        if h._alive then self:_motion(scale,{Scale=.96},.18,function() if h._alive then h:Destroy() end end) end
    end)
    return h
end
function C:SetVisible(visible)
    if not self._alive then return end
    self.Overlay.Visible=visible==true
    if not visible then
        self:_endDrag(false)
        self:DismissTransient()
        if self._modal then self._modal:Cancel() end
    end
end
function C:Destroy()
    if not self._alive then return end
    self._alive=false;self:_endDrag(false)
    for _,con in ipairs(self._connections) do con:Disconnect() end
    local handles={}
    for h in pairs(self._handles) do table.insert(handles,h) end
    for _,h in ipairs(handles) do h:Destroy() end
    if self.Overlay then self.Overlay:Destroy() end
    if self.ClickSound then self.ClickSound:Destroy() end
end
return C
end)

registry:Register("LayoutController",{},function(import)
-- STEP 8.8: GUI-only safe-area geometry and pointer interactions.
local UIS=game:GetService("UserInputService")
local Layout={}
Layout.__index=Layout
local function finite(n,default)
    return type(n)=="number" and n==n and math.abs(n)<math.huge and n or default
end
local function unit(n,default) return math.clamp(finite(n,default),0,1) end
function Layout.Compute(view,p,touch)
    local vx,vy=math.max(1,view.X),math.max(1,view.Y)
    local margin=math.min(16,math.floor(math.min(vx,vy)*.025))
    local ax,ay=vx-2*margin,vy-2*margin
    local scale=math.min(math.clamp(finite(p.scale,100),70,130)/100,ax/340,ay/280)
    local maxW,maxH=ax/scale,ay/scale
    local w=math.min(math.clamp(finite(p.windowW,960),340,1600),maxW)
    local h=math.min(math.clamp(finite(p.windowH,620),280,1000),maxH)
    local mobile=vx<760 or vy<500 or (touch and vx<1000)
    if mobile then w=math.min(960,maxW);h=math.min(620,maxH) end
    local compact=mobile or w<700
    local hw,hh=w*scale/2,h*scale/2
    local x=math.clamp(unit(p.windowX,.5)*vx,margin+hw,math.max(margin+hw,vx-margin-hw))
    local y=math.clamp(unit(p.windowY,.5)*vy,margin+hh,math.max(margin+hh,vy-margin-hh))
    local ls=math.min(46,ax,ay)
    local lx=math.clamp(unit(p.launcherX,1)*vx-ls/2,margin,math.max(margin,vx-margin-ls))
    local ly=math.clamp(unit(p.launcherY,.5)*vy-ls/2,margin,math.max(margin,vy-margin-ls))
    if p.snapLauncher then lx=unit(p.launcherX,1)<.5 and margin or vx-margin-ls end
    return {w=w,h=h,scale=scale,x=x,y=y,lx=lx,ly=ly,launcherSize=ls,compact=compact,mobile=mobile,short=h<430}
end
local function connect(self,signal,fn)
    table.insert(self._connections,signal:Connect(fn))
end
local function point(input) return Vector2.new(input.Position.X,input.Position.Y) end
function Layout.new(ui)
    local self=setmetatable({UI=ui,_alive=true,_connections={},_scale=1},Layout)
    ui.Layout=self
    local root=Instance.new("Frame")
    self.Root=root
    root.Name="SafeViewport";root.Size=UDim2.fromScale(1,1)
    root.BackgroundTransparency=1;root.BorderSizePixel=0;root.Parent=ui.Gui
    ui.Window.Parent=root;ui.Launcher.Parent=root
    ui.Launcher.AnchorPoint=Vector2.zero
    local bounds=ui.Window:FindFirstChild("DesktopBounds")
    if bounds then bounds:Destroy() end
    local resize=Instance.new("TextButton")
    resize.Name="ResizeHandle";resize.Text="◢";resize.TextSize=18
    resize.AnchorPoint=Vector2.new(1,1);resize.Position=UDim2.fromScale(1,1)
    resize.Size=UDim2.fromOffset(24,24);resize.BackgroundTransparency=1
    resize.AutoButtonColor=false;resize.Selectable=false;resize.ZIndex=10;resize.Parent=ui.Window
    ui.Theme:Register(resize,{TextColor3="muted"})
    self.ResizeHandle=resize
    ui.Crumb.Active=true
    connect(self,ui.Crumb.InputBegan,function(i) self:_begin("window",i) end)
    connect(self,resize.InputBegan,function(i) self:_begin("resize",i) end)
    connect(self,ui.Launcher.InputBegan,function(i) self:_begin("launcher",i) end)
    connect(self,ui.Launcher.Activated,function(i)
        if i and (i.UserInputType==Enum.UserInputType.Keyboard or i.UserInputType.Name:match("^Gamepad")) then ui:SetOpen(true,true) end
    end)
    connect(self,UIS.InputChanged,function(i)
        local d=self._drag
        if d and ((d.touch and i==d.input) or (not d.touch and i.UserInputType==Enum.UserInputType.MouseMovement)) then self:_move(point(i)) end
    end)
    connect(self,UIS.InputEnded,function(i)
        local d=self._drag
        if d and ((d.touch and i==d.input) or (not d.touch and i.UserInputType==Enum.UserInputType.MouseButton1)) then self:_finish(true) end
    end)
    connect(self,UIS.WindowFocusReleased,function() self:_finish(false) end)
    connect(self,root:GetPropertyChangedSignal("AbsoluteSize"),function()
        if self._drag then self:_finish(false) end
        self:Apply()
    end)
    self:Apply()
    return self
end
function Layout:GetScale() return self._scale end
function Layout:IsCompact() return self._geometry and self._geometry.compact or false end
function Layout:Apply(overrides,freeLauncher)
    if not self._alive then return end
    local view=self.Root.AbsoluteSize
    if view.X<2 or view.Y<2 then return end
    local ui=self.UI
    local p=ui.Theme:GetPreferences()
    for k,v in pairs(overrides or {}) do p[k]=v end
    if freeLauncher then p.snapLauncher=false end
    local g=Layout.Compute(view,p,UIS.TouchEnabled and not UIS.KeyboardEnabled)
    self._geometry=g
    -- Window scale also belongs to open/close motion. Finish that target before
    -- changing its base scale; avoid restarting animations on pointer moves.
    if self._scale~=g.scale then
        ui.Motion:Cancel(ui.WindowScale,true)
        self._scale=g.scale
        ui.WindowScale.Scale=ui:IsOpen() and g.scale or g.scale*.96
    end
    ui.Window.Size=UDim2.fromOffset(g.w,g.h)
    ui.Window.Position=UDim2.fromOffset(g.x,g.y)
    ui.Launcher.Size=UDim2.fromOffset(g.launcherSize,g.launcherSize)
    ui.Launcher.Position=UDim2.fromOffset(g.lx,g.ly)
    self.ResizeHandle.Visible=not g.mobile
    if self._compact~=g.compact then
        self._compact=g.compact
        ui:_applySidebar(false)
    end
    if self._short~=g.short then
        self._short=g.short
        ui:_applyHeader(g.short)
    end
end
function Layout:_begin(kind,input)
    if not self._alive or self._drag or not self._geometry or self.UI.Components:HasModal() then return end
    local touch=input.UserInputType==Enum.UserInputType.Touch
    if not touch and input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
    if kind=="resize" and self._geometry.mobile then return end
    if kind~="launcher" and not self.UI:IsOpen() then return end
    local g=self._geometry
    self._drag={kind=kind,input=input,touch=touch,start=point(input),geometry=table.clone(g),moved=false}
end
function Layout:_move(pos)
    local d=self._drag;if not d then return end
    local delta=pos-d.start
    if not d.moved and delta.Magnitude<6 then return end
    d.moved=true
    local v=self.Root.AbsoluteSize
    if v.X<2 or v.Y<2 then return end
    local g=d.geometry
    local values
    if d.kind=="launcher" then
        values={launcherX=unit((g.lx+g.launcherSize/2+delta.X)/v.X,1),launcherY=unit((g.ly+g.launcherSize/2+delta.Y)/v.Y,.5)}
    elseif d.kind=="window" then
        values={windowX=unit((g.x+delta.X)/v.X,.5),windowY=unit((g.y+delta.Y)/v.Y,.5)}
    else
        local w=math.clamp(g.w+delta.X/g.scale,340,1600)
        local h=math.clamp(g.h+delta.Y/g.scale,280,1000)
        values={windowW=w,windowH=h,windowX=unit((g.x+(w-g.w)*g.scale/2)/v.X,.5),windowY=unit((g.y+(h-g.h)*g.scale/2)/v.Y,.5)}
    end
    d.values=values
    self:Apply(values,d.kind=="launcher")
end
function Layout:_finish(commit)
    local d=self._drag;if not d then return end
    self._drag=nil
    if commit and d.moved and d.values then
        self.UI:SetGeometryPreferences(d.values)
    elseif commit and d.kind=="launcher" and not d.moved then
        self.UI:SetOpen(true,true)
    else self:Apply() end
end
function Layout:CancelDrag() self:_finish(false) end
function Layout:Destroy()
    if not self._alive then return end
    self._alive=false;self._drag=nil
    for _,c in ipairs(self._connections) do c:Disconnect() end
    table.clear(self._connections)
    if self.ResizeHandle then self.UI.Theme:Unregister(self.ResizeHandle) end
end
return Layout
end)

registry:Register("UIFoundation",{"ThemeManager","Components","MotionController","LayoutController"},function(import)
-- Wet Visual Suite v2.0 / STEP 8.4
-- Native Roblox Studio client UI foundation. No visual-engine side effects.
-- ModuleScript: require it from a LocalScript in an experience you own.
local ThemeManager = import("ThemeManager")
local Components = import("Components")
local UIS=game:GetService("UserInputService")
local MotionController=import("MotionController")
local LayoutController=import("LayoutController")
local Foundation = {}
Foundation.__index = Foundation

local PAGES = {
    {"Overview", "Visual engine at a glance."},
    {"Looks", "Graphics quality and visual profiles."},
    {"Lighting", "Light balance and color grading."},
    {"Shadows", "Shadow properties and tone."},
    {"Characters", "Surface and material appearance."},
    {"Reflection", "Surface reflections and wet overlays."},
    {"Water", "Terrain water properties."},
    {"Atmosphere", "Fog and atmospheric effects."},
    {"Camera", "Optical focus and depth of field."},
    {"Presets", "Personal visual configurations."},
    {"Settings", "Appearance, interface and engine preferences."},
}
local COLORS = {
    window = Color3.fromRGB(17,17,17),
    sidebar = Color3.fromRGB(28,28,28),
    surface = Color3.fromRGB(36,36,36),
    selected = Color3.fromRGB(54,54,54),
    text = Color3.fromRGB(245,245,245),
    muted = Color3.fromRGB(163,163,163),
}
local function make(class, parent, name, props)
    local item = Instance.new(class)
    item.Name = name
    for key, value in pairs(props or {}) do
        item[key] = value
    end
    item.Parent = parent
    return item
end
local function corner(parent, radius)
    make("UICorner", parent, "Corner", {CornerRadius = UDim.new(0, radius)})
end
local function label(parent, name, text, size, props)
    local values = {
        BackgroundTransparency = 1, Text = text,
        TextColor3 = COLORS.text, TextSize = size,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }
    for key, value in pairs(props or {}) do values[key] = value end
    return make("TextLabel", parent, name, values)
end
local function button(parent, name, text, props)
    local values = {
        Text = text, TextColor3 = COLORS.text, TextSize = 13,
        Font = Enum.Font.GothamMedium, AutoButtonColor = false,
        BorderSizePixel = 0, BackgroundColor3 = COLORS.surface,
        Selectable = true, TextTruncate = Enum.TextTruncate.AtEnd,
    }
    for key, value in pairs(props or {}) do values[key] = value end
    local item = make("TextButton", parent, name, values)
    corner(item, 8)
    return item
end
local function connect(self, signal, callback)
    local connection = signal:Connect(callback)
    self._connections[#self._connections + 1] = connection
end
local function tabsFor(name)
    if name == "Settings" then return {"Appearance", "Interface", "Engine"} end
    return {"General", "Advanced"}
end

function Foundation.new(parent, preferences, acquire)
    assert(typeof(parent) == "Instance" and parent:IsA("PlayerGui"),
        "UIFoundation.new expects a PlayerGui")
    local self = setmetatable({
        _alive = true, _open = true, _collapsed = false,
        _page = "Overview", _pages = {}, _order = {},
        _connections = {}, _nav = {}, _tabs = {}, _selectedTabs = {},
    }, Foundation)
    if acquire then acquire(self) end
    self.Theme = ThemeManager.new(preferences)
    self.Gui = make("ScreenGui", nil, "WetVisualSuiteV2Foundation", {
        ResetOnSpawn = false, IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    self.Motion=MotionController.new(self.Theme)
    self.Components = Components.new(self.Theme,self.Gui,self.Motion,function(value) self.Components=value end)
    self._appearanceControls = {}
    self._navIcons = {}
    self._navLabels = {}
    self.Window = make("Frame", self.Gui, "Window", {
        Size = UDim2.new(1, -32, 1, -32),
        Position = UDim2.fromScale(.5,.5), AnchorPoint = Vector2.new(.5,.5),
        BackgroundColor3 = COLORS.window, BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    make("UISizeConstraint", self.Window, "DesktopBounds", {
        MaxSize = Vector2.new(960,620),
    })
    corner(self.Window, 18)
    self.WindowStroke = make("UIStroke", self.Window, "ThemeBorder", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1,
    })
    self.WindowScale = make("UIScale", self.Window, "ThemeScale", {Scale=1})
    self.Sidebar = make("Frame", self.Window, "Sidebar", {
        Size = UDim2.new(0,210,1,0),
        BackgroundColor3 = COLORS.sidebar, BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    self.Brand = label(self.Sidebar, "Brand", "Wet Visual Suite", 16, {
        Size = UDim2.new(1,-24,0,30), Position = UDim2.fromOffset(12,12),
        Font = Enum.Font.GothamBold,
    })
    self.Version = label(self.Sidebar, "Version", "VISUAL ENGINE / 2.0", 10, {
        Size = UDim2.new(1,-24,0,18), Position = UDim2.fromOffset(12,42),
        TextColor3 = COLORS.muted,
    })
    local nav = make("ScrollingFrame", self.Sidebar, "Navigation", {
        Position = UDim2.fromOffset(8,70), Size = UDim2.new(1,-16,1,-126),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y,
    })
    make("UIListLayout", nav, "NavLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,4),
    })
    self.CollapseButton = button(self.Sidebar, "Collapse", "Collapse sidebar", {
        Position = UDim2.new(0,8,1,-46), Size = UDim2.new(1,-16,0,36),
    })
    self.Main = make("Frame", self.Window, "Main", {
        Position = UDim2.fromOffset(210,0), Size = UDim2.new(1,-210,1,0),
        BackgroundTransparency = 1,
    })
    self.Topbar = make("Frame", self.Main, "Topbar", {
        Size = UDim2.new(1,0,0,53), BackgroundColor3 = COLORS.sidebar,
        BorderSizePixel = 0,
    })
    self.Crumb = label(self.Topbar, "Breadcrumb", "Wet Visual Suite / Overview", 12, {
        Size = UDim2.new(1,-128,1,0), Position = UDim2.fromOffset(16,0),
        TextColor3 = COLORS.muted,
    })
    self.ThemeButton = button(self.Topbar, "Theme", "Theme", {
        AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-48,.5,0),
        Size = UDim2.fromOffset(64,30), TextSize=11,
    })
    local close = button(self.Topbar, "Close", "X", {
        AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-12,.5,0),
        Size = UDim2.fromOffset(30,30),
    })
    self.Title = label(self.Main, "Title", "", 24, {
        Position = UDim2.fromOffset(16,65), Size = UDim2.new(1,-32,0,32),
        Font = Enum.Font.GothamBold,
    })
    self.Description = label(self.Main, "Description", "", 12, {
        Position = UDim2.fromOffset(16,99), Size = UDim2.new(1,-32,0,22),
        TextColor3 = COLORS.muted,
    })
    self.TabBar = make("Frame", self.Main, "Tabs", {
        Position = UDim2.fromOffset(16,131), Size = UDim2.new(1,-32,0,34),
        BackgroundTransparency = 1,
    })
    self.Body = make("Frame", self.Main, "Body", {
        Position = UDim2.fromOffset(16,177), Size = UDim2.new(1,-32,1,-221),
        BackgroundTransparency = 1, ClipsDescendants = true,
    })
    self.Status = label(self.Main, "Status", "UI foundation / visual controls not connected", 11, {
        Position = UDim2.new(0,16,1,-33), Size = UDim2.new(1,-32,0,22),
        TextColor3 = COLORS.muted,
    })
    self.Launcher = button(self.Gui, "Launcher", "W", {
        Size = UDim2.fromOffset(46,46), AnchorPoint = Vector2.new(1,.5),
        Position = UDim2.new(1,-12,.5,0), TextSize = 22, Visible = false,
    })
    self.Launcher.Corner.CornerRadius = UDim.new(1,0)

    for index, entry in ipairs(PAGES) do
        local name, description = entry[1], entry[2]
        local tabNames = tabsFor(name)
        self._order[index] = name
        self._selectedTabs[name] = tabNames[1]
        local record = {description = description, tabs = tabNames, views = {}}
        self._pages[name] = record
        local navButton = button(nav, name, name, {
            Size = UDim2.new(1,-4,0,36), LayoutOrder = index,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
        navButton.Text=""
        local key=name
        local icon=self.Components:Icon(navButton,key,18,function(t)
            return self._page==key and t.text or t.muted
        end)
        icon.Root.AnchorPoint=Vector2.new(0,.5)
        icon.Root.Position=UDim2.new(0,10,.5,0)
        self._navIcons[name]=icon
        local navLabel=label(navButton,"NavLabel",name,13,{
            Size=UDim2.new(1,-40,1,0),Position=UDim2.fromOffset(36,0),
        })
        self._navLabels[name]=navLabel
        self.Theme:Register(navLabel,{TextColor3=function(t)
            return self._page==key and t.text or t.muted
        end})
        self._nav[name] = navButton
        connect(self, navButton.Activated, function() self:SetPage(name,true) end)
        for tabIndex, tabName in ipairs(tabNames) do
            local view = make("ScrollingFrame", self.Body, name .. "_" .. tabName, {
                Size = UDim2.fromScale(1,1), BackgroundTransparency = 1,
                BorderSizePixel = 0, ScrollBarThickness = 4,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(), Visible = false,
            })
            make("UIListLayout", view, "ContentLayout", {
                Padding = UDim.new(0,12), SortOrder = Enum.SortOrder.LayoutOrder,
            })
            local tabButton = button(self.TabBar, name .. "_" .. tabName, tabName, {
                Position = UDim2.new((tabIndex-1)/#tabNames, 0, 0, 0),
                Size = UDim2.new(1/#tabNames,-6,1,0), Visible = false,
            })
            record.views[tabName] = view
            self._tabs[tabButton] = {page = name, tab = tabName}
            connect(self, tabButton.Activated, function()
                if self._page == name then self:SetTab(tabName,true) end
            end)
        end
    end
    self.CloseButton = close
    connect(self, self.ThemeButton.Activated, function()
        self:SetTheme(self:GetTheme()=="Noir Native" and "Aurora Glass" or "Noir Native")
    end)
    connect(self, close.Activated, function() self:SetOpen(false,true) end)
    connect(self, UIS.InputBegan, function(input,processed)
        self:HandleShortcut(input.KeyCode,processed,UIS:GetFocusedTextBox()~=nil)
    end)
    connect(self, self.CollapseButton.Activated, function()
        self:SetCollapsed(not self._collapsed,true)
    end)
    self:_registerTheme()
    self:_buildThemePicker()
    self:_refresh()
    self.Gui.Parent = parent
    self.Layout=LayoutController.new(self)
    self.Layout:Apply()
    return self
end


-- Semantic bindings keep active states correct after a theme change.
function Foundation:_registerTheme()
    local theme = self.Theme
    local function surface(role)
        return function(_,_,manager) return manager:SurfaceTransparency(role) end
    end
    local function register(object, spec) theme:Register(object,spec) end
    register(self.Window,{
        BackgroundColor3="window",
        BackgroundTransparency=surface("window"),
    })
    register(self.Window.Corner,{
        CornerRadius=function(_,p) return UDim.new(0,p.round) end,
    })
    register(self.WindowStroke,{
        Color=function(tokens,p,manager) return manager:IsAurora() and tokens.border:Lerp(tokens.glow,p.glow/100) or tokens.border end,
        Transparency=function(_,p,manager)
            local amount=p.border/100
            if manager:IsAurora() then amount=math.max(amount,p.glow/100*.35) end
            return 1-amount
        end,
        Thickness=function(_,p,manager) return manager:IsAurora() and (1+2*p.glow/100) or 1 end,
    })
    -- The requested scale is capped by available space in STEP 8.8.
    -- Until then retain the responsive foundation size, avoiding clipping.
    register(self.Sidebar,{BackgroundColor3="sidebar",BackgroundTransparency=surface("sidebar")})
    register(self.Topbar,{BackgroundColor3="sidebar",BackgroundTransparency=surface("sidebar")})
    for _, item in ipairs({self.Brand,self.Title}) do register(item,{TextColor3="text"}) end
    for _, item in ipairs({self.Version,self.Crumb,self.Description,self.Status}) do register(item,{TextColor3="muted"}) end
    for _, item in ipairs({self.CollapseButton,self.CloseButton,self.ThemeButton,self.Launcher}) do
        register(item,{BackgroundColor3="surface",TextColor3="text",BackgroundTransparency=surface("surface")})
    end
    local nav=self.Sidebar.Navigation
    register(nav,{ScrollBarImageColor3="scrollbar"})
    for page,item in pairs(self._nav) do
        local key=page
        register(item,{
            BackgroundColor3=function(t) return self._page==key and t.selected or t.sidebar end,
            TextColor3=function(t) return self._page==key and t.text or t.muted end,
            BackgroundTransparency=surface("sidebar"),
        })
    end
    for item, info in pairs(self._tabs) do
        local key,tab=info.page,info.tab
        local function active() return self._page==key and self._selectedTabs[key]==tab end
        register(item,{
            BackgroundColor3=function(t) return active() and t.accent or t.surface end,
            TextColor3=function(t) return active() and t.ink or t.text end,
            BackgroundTransparency=function(_,_,manager) return active() and 0 or manager:SurfaceTransparency("surface") end,
        })
    end
    for _,record in pairs(self._pages) do
        for _,view in pairs(record.views) do register(view,{ScrollBarImageColor3="scrollbar"}) end
    end
end

-- Appearance uses the same reusable controls as later visual pages.
function Foundation:_buildThemePicker()
    local view=self:GetContent("Settings","Appearance")
    local card=self.Components:SectionCard(view,"Interface Theme","Choose appearance and adjust the interface. These settings do not change the world.")
    local prefs=self.Theme:GetPreferences()
    self._themeChoice=self.Components:Tab(card.Content,{
        options={"Noir Native","Aurora Glass"},default=prefs.theme,
        onChange=function(name) self:SetTheme(name) end,
    })
    local appearance=self.Components:SectionCard(view,"Window Appearance","Glass and glow are available in Aurora Glass.")
    appearance.Root.LayoutOrder=2
    local function slider(parent,key,name,min,max,step)
        local control=self.Components:Slider(parent,{
            label=name,min=min,max=max,step=step,default=prefs[key],
            onChange=function(value) self:SetThemePreference(key,value,false) end,
        })
        self._appearanceControls[key]=control
    end
    slider(appearance.Content,"opacity","Window Opacity (%)",40,100,1)
    slider(appearance.Content,"glass","Glass Intensity (%)",0,100,1)
    slider(appearance.Content,"glow","Glow Intensity (%)",0,100,1)
    slider(appearance.Content,"border","Border Intensity (%)",0,100,1)
    slider(appearance.Content,"round","Corner Radius (px)",8,24,1)
    local remember=self.Components:Toggle(appearance.Content,{
        label="Remember Theme",default=prefs.rememberTheme,
        onChange=function(value) self:SetThemePreference("rememberTheme",value,false) end,
    })
    self._appearanceControls.rememberTheme=remember
    local interface=self:GetContent("Settings","Interface")
    local motion=self.Components:SectionCard(interface,"Motion","Smooth Premium motion. Reduced Motion disables interface transitions.")
    self._appearanceControls.animations=self.Components:Toggle(motion.Content,{
        label="Enable Animations",default=prefs.animations,
        onChange=function(value) self:SetThemePreference("animations",value,false) end,
    })
    slider(motion.Content,"speed","Animation Speed (%)",0,200,10)
    for _,entry in ipairs({{"reducedMotion","Reduced Motion"},{"sound","Sound Feedback (requires local UI sound)"}}) do
        local key=entry[1]
        self._appearanceControls[key]=self.Components:Toggle(motion.Content,{
            label=entry[2],default=prefs[key],
            onChange=function(value) self:SetThemePreference(key,value,false) end,
        })
    end
    local layout=self.Components:SectionCard(interface,"Window & Layout","Scale is limited automatically to available screen space.")
    slider(layout.Content,"scale","UI Scale (%)",70,130,5)
    for _,entry in ipairs({{"rememberWindow","Remember Window"},{"snapLauncher","Snap Launcher"}}) do
        local key=entry[1]
        self._appearanceControls[key]=self.Components:Toggle(layout.Content,{
            label=entry[2],default=prefs[key],
            onChange=function(value) self:SetThemePreference(key,value,false) end,
        })
    end
    self.Components:Button(layout.Content,{label="Reset Window Position",onClick=function() self:ResetWindowPosition() end})
    self:_syncAppearance()
end
function Foundation:_syncAppearance()
    local p=self.Theme:GetPreferences()
    if self._themeChoice then self._themeChoice:SetValue(p.theme,true) end
    for key,control in pairs(self._appearanceControls) do
        local disabled=((key=="glass" or key=="glow") and p.theme~="Aurora Glass")
            or (key=="speed" and (not p.animations or p.reducedMotion))
        -- Temporarily enable only if needed to sync a disabled control.
        self._appearanceDisabled=self._appearanceDisabled or {}
        if self._appearanceDisabled[key] and control:GetValue()~=p[key] then
            control:SetDisabled(false)
            self._appearanceDisabled[key]=false
        end
        if control:GetValue()~=p[key] then control:SetValue(p[key],true) end
        if self._appearanceDisabled[key]~=disabled then
            control:SetDisabled(disabled)
            self._appearanceDisabled[key]=disabled
        end
    end
end
function Foundation:GetTheme() return self.Theme:GetTheme() end
function Foundation:SetTheme(name,animate)
    if not self._alive then return false end
    local ok=self.Theme:SetTheme(name,animate)
    if ok then
        self:_syncAppearance()
        if self.OnPreferencesChanged then self.OnPreferencesChanged() end
    end
    return ok
end
function Foundation:SetThemePreference(key,value,animate)
    if not self._alive then return false end
    local ok=self.Theme:SetPreference(key,value,animate)
    if ok then
        if self.Motion:Duration(.25)==0 then self.Motion:FinishAll() end
        if self.Layout and (key=="scale" or key=="snapLauncher" or key=="rememberWindow" or key=="windowX" or key=="windowY" or key=="windowW" or key=="windowH" or key=="launcherX" or key=="launcherY") then self.Layout:CancelDrag();self.Layout:Apply() end
        self:_syncAppearance()
        if self.OnPreferencesChanged then self.OnPreferencesChanged() end
    end
    return ok
end
function Foundation:ExportThemePreferences()
    return self.Theme:ExportPreferences()
end

function Foundation:_refresh()
    local name = self._page
    local selectedTab = self._selectedTabs[name]
    self.Crumb.Text = "Wet Visual Suite / " .. name
    self.Title.Text = name
    self.Description.Text = self._pages[name].description
    for page, record in pairs(self._pages) do
        local active = page == name
        for tab, view in pairs(record.views) do
            view.Visible = active and tab == selectedTab
        end
    end
    for item, info in pairs(self._tabs) do
        item.Visible = info.page == name
    end
    self.Theme:Apply(false)
end

function Foundation:GetPages() return table.clone(self._order) end
function Foundation:GetPage() return self._page end
function Foundation:GetTab() return self._selectedTabs[self._page] end
function Foundation:GetContent(page, tab)
    if not self._alive then return nil end
    local record = self._pages[page]
    return record and record.views[tab] or nil
end
function Foundation:_animatePage(animate)
    local base=self._bodyPosition or UDim2.fromOffset(16,177)
    self.Motion:Cancel(self.Body,false)
    self.Body.Position=base
    if not animate or self.Motion:Duration(.18)==0 then return end
    self.Body.Position=base+UDim2.fromOffset(0,5)
    self.Motion:Play(self.Body,{Position=base},.18)
end
function Foundation:_applyHeader(short)
    self.Motion:Cancel(self.Body,false)
    self.Topbar.Size=UDim2.new(1,0,0,short and 40 or 53)
    self.Title.Position=UDim2.fromOffset(16,short and 44 or 65)
    self.Description.Visible=not short
    self.TabBar.Position=UDim2.fromOffset(16,short and 80 or 131)
    local y=short and 120 or 177
    self._bodyPosition=UDim2.fromOffset(16,y)
    self.Body.Position=self._bodyPosition
    self.Body.Size=UDim2.new(1,-32,1,-(y+38))
end
function Foundation:SetGeometryPreferences(values)
    if not self._alive or not self.Theme:SetGeometry(values) then return false end
    if self.Layout then self.Layout:Apply() end
    if self.OnPreferencesChanged then self.OnPreferencesChanged() end
    return true
end
function Foundation:ResetWindowPosition()
    if self.Layout then self.Layout:CancelDrag() end
    return self:SetGeometryPreferences({windowX=.5,windowY=.5,windowW=960,windowH=620})
end
function Foundation:CaptureUIState()
    -- In-session geometry survives rebuilding even when persistence is disabled.
    return {preferences=self.Theme:GetPreferences(),page=self._page,tabs=table.clone(self._selectedTabs),collapsed=self._collapsed,open=self._open}
end
function Foundation:RestoreUIState(state)
    if not self._alive or type(state)~="table" then return end
    for page,tab in pairs(state.tabs or {}) do
        if self._pages[page] and self._pages[page].views[tab] then self._selectedTabs[page]=tab end
    end
    local prefs=state.preferences or {}
    local geometry={}
    for _,key in ipairs({"windowX","windowY","windowW","windowH","launcherX","launcherY"}) do geometry[key]=prefs[key] end
    self.Theme:SetGeometry(geometry)
    if self.Layout then self.Layout:Apply() end
    self:SetCollapsed(state.collapsed,false)
    self:SetPage(state.page,false)
    self:SetOpen(state.open,false)
end
function Foundation:SetPage(name,animate)
    if not self._alive or not self._pages[name] then return false end
    local changed=self._page~=name
    self._page = name
    self.Components:DismissTransient()
    self:_refresh()
    if changed then self:_animatePage(animate) end
    return true
end
function Foundation:SetTab(name,animate)
    if not self._alive or not self._pages[self._page].views[name] then return false end
    local changed=self._selectedTabs[self._page]~=name
    self._selectedTabs[self._page] = name
    self.Components:DismissTransient()
    self:_refresh()
    if changed then self:_animatePage(animate) end
    return true
end
function Foundation:HandleShortcut(key,processed,typing)
    if not self._alive or processed or typing or key~=Enum.KeyCode.F3 then return false end
    if self.Components:HasModal() then return false end
    self:SetOpen(not self._open,true)
    return true
end
function Foundation:IsOpen() return self._open end
function Foundation:SetOpen(open,animate)
    if not self._alive then return false end
    open=open==true
    self._open=open
    if self.Layout then self.Layout:CancelDrag() end
    local scale=self.Layout and self.Layout:GetScale() or 1
    self.Motion:Cancel(self.WindowScale,false)
    if open then
        if not self.Window.Visible then self.WindowScale.Scale=scale*.96 end
        self.Window.Visible=true
        self.Launcher.Visible=false
        self.Components:SetVisible(true)
        self.Motion:Play(self.WindowScale,{Scale=scale},.26,nil,not animate)
    else
        self.Components:SetVisible(false)
        self.Launcher.Visible=true
        self.Motion:Play(self.WindowScale,{Scale=scale*.96},.18,function()
            if self._alive and not self._open then self.Window.Visible=false end
        end,not animate)
    end
    return true
end
function Foundation:IsCollapsed() return self._collapsed end
function Foundation:SetCollapsed(collapsed,animate)
    if not self._alive then return false end
    self._collapsed = collapsed == true
    self:_applySidebar(animate)
    return true
end
function Foundation:_applySidebar(animate)
    local forced=self.Layout and self.Layout:IsCompact() or false
    local collapsed=self._collapsed or forced
    local width=collapsed and 56 or 210
    self.CollapseButton.Visible=not forced
    self.Motion:Play(self.Sidebar,{Size=UDim2.new(0,width,1,0)},.24,nil,not animate,Enum.EasingStyle.Sine)
    self.Motion:Play(self.Main,{Position=UDim2.fromOffset(width,0),Size=UDim2.new(1,-width,1,0)},.24,nil,not animate,Enum.EasingStyle.Sine)
    self.Brand.Text = collapsed and "W" or "Wet Visual Suite"
    self.Version.Visible = not collapsed
    self.CollapseButton.Text = collapsed and ">" or "Collapse sidebar"
    for _, name in ipairs(self._order) do
        self._navLabels[name].Visible=not collapsed
        local icon=self._navIcons[name].Root
        icon.AnchorPoint=collapsed and Vector2.new(.5,.5) or Vector2.new(0,.5)
        icon.Position=collapsed and UDim2.fromScale(.5,.5) or UDim2.new(0,10,.5,0)
    end
    return true
end
function Foundation:SetStatus(message)
    if not self._alive then return false end
    self.Status.Text = tostring(message)
    return true
end
function Foundation:Destroy()
    if not self._alive then return end
    self._alive = false
    local errors={}
    local function attempt(label,fn)
        local ok,err=pcall(fn)
        if not ok then table.insert(errors,label..": "..tostring(err)) end
    end
    for _,connection in ipairs(self._connections) do
        attempt("connection",function() connection:Disconnect() end)
    end
    table.clear(self._connections)
    for _,key in ipairs({"Layout","Components","Motion","Theme","Gui"}) do
        local value=self[key]
        if value then attempt(key,function() value:Destroy() end) end
    end
    for _,key in ipairs({"_pages","_nav","_navIcons","_navLabels","_appearanceControls","_tabs"}) do
        if self[key] then table.clear(self[key]) end
    end
    if #errors>0 then error(table.concat(errors," | "),0) end
end

return Foundation
end)

registry:Register("VisualEngineStudio",{"StorageSchema"},function(import)
-- Original module used --!nocheck; this is a nested factory.
-- Wet Visual Suite 2.0 STEP 8.5: native, Studio-only client preview.
-- Derived from v1.7 blob 98aaa50bbe600d7c4f9b36228cdc2e5fd199cf66.
-- Install only in a place you control. No external execution or file APIs.
local RunService=game:GetService("RunService")
local Players=game:GetService("Players")
local Workspace=game:GetService("Workspace")
local Lighting=game:GetService("Lighting")
local Engine={}
local function constructEngine(onRollback)
assert(RunService:IsStudio() and RunService:IsClient(),"Studio client preview only")
local LocalPlayer=assert(Players.LocalPlayer,"LocalPlayer unavailable")
local Suite={Alive=true}
Suite.Alive=true
local connections={}
onRollback(function()
    Suite.Alive=false
    for _,connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
end)
local partOriginals=setmetatable({},{__mode="k"})
local trackedCharacters=setmetatable({},{__mode="k"})
local layers={}
local ownedEffects={}
local lightingOriginal={}
local lightingTouched=false
local terrainOriginal={}
local oldAtmosphere=nil
local atmosphereOriginal=nil
local previousSunRays=nil
local sunRaysOriginal=nil
local wetRoot=Instance.new("Folder")
onRollback(function() wetRoot:Destroy() end)
wetRoot.Name="XWM_WetLayers_"..tostring(LocalPlayer.UserId)
wetRoot.Parent=Workspace

local S={
    enabled=true,autoApply=true,
    charEnabled=true,charReflectance=.45,charAccessoryBoost=.12,charGlossBias=.45,
    charMaterial=Enum.Material.SmoothPlastic,shinyAccessories=true,
    varnishEnabled=true,applyToFloors=true,applyToWalls=true,
    applyToNamedObjects=true,overlayReflectance=.08,
    overlayTransparency=.83,overlayDarkness=.12,overlayExpand=.045,
    maxLayers=800,
    lightingEnabled=true,brightness=1.95,envSpecular=1,envDiffuse=.87,
    exposure=-.04,shadowSoftness=.22,shadowLift=.57,highlightProtection=.60,
    bloomIntensity=.15,bloomSize=27,bloomThreshold=1.13,
    contrast=.14,saturation=.12,ccBrightness=0,
    highlightSoftness=.35,shadowDetail=.50,shadowTone=.35,specularRetention=.65,
    dofEnabled=false,dofFocusDistance=24,dofInFocusRadius=20,
    dofNearIntensity=0,dofFarIntensity=.12,
    fogEnabled=true,atmosphereDensity=.32,atmosphereHaze=1.50,
    atmosphereGlare=.13,atmosphereOffset=.04,fogDistance=.52,fogTint=.45,
    sunRaysEnabled=true,sunRaysIntensity=.55,sunRaysSpread=.89,
    sunlightGlow=.40,
    terrainWaterReflectance=.22,terrainWaterTransparency=.25,
    terrainWaterWaveSize=.16,terrainWaterWaveSpeed=14,
    quality="Ultra",mode="Auto",menuOpen=false,selectedTab="looks",
}
S.enabled=false
local status="Ready (Studio preview off)"

-- Preset quality data. They adjust only existing, client-side visual settings.
local QUALITY_ORDER={"Balanced","Ultra","High Ultra","Max","Off"}
local QUALITY_PRESETS={
    Balanced={charReflectance=.25,charAccessoryBoost=.05,
        overlayReflectance=.04,overlayTransparency=.90,overlayDarkness=.07,
        brightness=1.75,exposure=-.10,shadowSoftness=.32,bloomIntensity=.10,
        bloomSize=20,contrast=.09,saturation=.08,shadowLift=.48,highlightProtection=.65,
        atmosphereDensity=.24,atmosphereHaze=.85,
        atmosphereGlare=.06,sunRaysIntensity=.27,sunlightGlow=.20},
    Ultra={charReflectance=.45,charAccessoryBoost=.12,
        overlayReflectance=.08,overlayTransparency=.83,overlayDarkness=.12,
        brightness=1.95,exposure=-.04,shadowSoftness=.22,bloomIntensity=.15,
        bloomSize=27,contrast=.14,saturation=.12,shadowLift=.57,highlightProtection=.60,
        atmosphereDensity=.32,atmosphereHaze=1.5,
        atmosphereGlare=.13,sunRaysIntensity=.55,sunlightGlow=.40},
    ["High Ultra"]={charReflectance=.60,charAccessoryBoost=.17,
        overlayReflectance=.11,overlayTransparency=.83,overlayDarkness=.13,
        brightness=2.03,exposure=-.02,shadowSoftness=.17,bloomIntensity=.18,
        bloomSize=30,contrast=.16,saturation=.14,shadowLift=.61,highlightProtection=.60,
        atmosphereDensity=.35,atmosphereHaze=1.75,
        atmosphereGlare=.17,sunRaysIntensity=.68,sunlightGlow=.46},
    Max={charReflectance=.78,charAccessoryBoost=.23,
        overlayReflectance=.15,overlayTransparency=.81,overlayDarkness=.14,
        brightness=2.10,exposure=0,shadowSoftness=.12,bloomIntensity=.21,
        bloomSize=32,contrast=.19,saturation=.16,shadowLift=.65,highlightProtection=.58,
        atmosphereDensity=.38,atmosphereHaze=1.95,
        atmosphereGlare=.21,sunRaysIntensity=.81,sunlightGlow=.52},
    Off={off=true},
}
local MODE_ORDER={"Auto","Day","Golden Hour","Sunset","Dusk",
    "Night","Neon Night","Cinematic","Realistic"}
local MODE_PROFILES={
    Auto={clock=nil,ambient=Color3.fromRGB(90,96,108),
        outdoor=Color3.fromRGB(132,138,150),tint=Color3.fromRGB(255,249,243),
        exposure=0,bloom=1,contrast=0,saturation=0},
    Day={clock=13,ambient=Color3.fromRGB(92,98,110),
        outdoor=Color3.fromRGB(137,143,155),tint=Color3.fromRGB(255,251,247),
        exposure=-.05,bloom=.85,contrast=.01,saturation=.02},
    ["Golden Hour"]={clock=17.0,ambient=Color3.fromRGB(100,86,88),
        outdoor=Color3.fromRGB(156,130,119),tint=Color3.fromRGB(255,219,185),
        exposure=.035,bloom=1.15,contrast=.025,saturation=.035},
    Sunset={clock=18.25,ambient=Color3.fromRGB(100,74,91),
        outdoor=Color3.fromRGB(148,113,130),tint=Color3.fromRGB(255,200,193),
        exposure=.12,bloom=1.20,contrast=.025,saturation=.05},
    Dusk={clock=19.1,ambient=Color3.fromRGB(79,85,108),
        outdoor=Color3.fromRGB(112,120,146),tint=Color3.fromRGB(219,228,255),
        exposure=.22,bloom=1.03,contrast=.01,saturation=.015},
    Night={clock=0.3,ambient=Color3.fromRGB(80,88,111),
        outdoor=Color3.fromRGB(96,108,135),tint=Color3.fromRGB(221,230,255),
        exposure=.30,bloom=1.1,contrast=.01,saturation=-.02},
    ["Neon Night"]={clock=23.3,ambient=Color3.fromRGB(84,80,113),
        outdoor=Color3.fromRGB(105,102,144),tint=Color3.fromRGB(240,225,255),
        exposure=.30,bloom=1.55,contrast=.06,saturation=.09},
    Cinematic={clock=nil,ambient=Color3.fromRGB(91,94,108),
        outdoor=Color3.fromRGB(137,139,151),tint=Color3.fromRGB(255,244,232),
        exposure=-.01,bloom=1.08,contrast=.04,saturation=.03},
    Realistic={clock=nil,ambient=Color3.fromRGB(88,91,100),
        outdoor=Color3.fromRGB(130,134,144),tint=Color3.fromRGB(255,255,255),
        exposure=0,bloom=.80,contrast=-.02,saturation=-.015},
}

-- Saved presets only contain whitelisted visual parameters.
local SAVE_FIELDS={
    "enabled","autoApply","charEnabled","charReflectance","charAccessoryBoost","charGlossBias",
    "shinyAccessories","varnishEnabled","applyToFloors","applyToWalls",
    "applyToNamedObjects","overlayReflectance","overlayTransparency",
    "overlayDarkness","overlayExpand","maxLayers","lightingEnabled",
    "brightness","envSpecular","envDiffuse","exposure","shadowSoftness",
    "shadowLift","highlightProtection","bloomIntensity","bloomSize","bloomThreshold",
    "contrast","saturation","ccBrightness","highlightSoftness","shadowDetail","shadowTone","specularRetention",
    "dofEnabled","dofFocusDistance","dofInFocusRadius",
    "dofNearIntensity","dofFarIntensity","fogEnabled",
    "atmosphereDensity","atmosphereHaze","atmosphereGlare","atmosphereOffset",
    "fogDistance","fogTint","sunRaysEnabled","sunRaysIntensity","sunRaysSpread",
    "sunlightGlow",
    "terrainWaterReflectance","terrainWaterTransparency","terrainWaterWaveSize",
    "terrainWaterWaveSpeed","quality","mode"
}
local FIELD_RANGES={
    charReflectance={0,1},charAccessoryBoost={0,.6},charGlossBias={0,1},
    overlayReflectance={0,.4},overlayTransparency={.55,.98},
    overlayDarkness={0,.35},overlayExpand={.01,.12},
    maxLayers={100,1200},brightness={.5,4},envSpecular={0,1},
    envDiffuse={0,1},exposure={-.5,.5},shadowSoftness={0,1},
    shadowLift={0,1},highlightProtection={0,1},
    bloomIntensity={0,.4},bloomSize={0,56},bloomThreshold={.5,2},
    contrast={0,.4},saturation={0,.4},ccBrightness={-.1,.1},
    highlightSoftness={0,1},shadowDetail={0,1},shadowTone={0,1},specularRetention={0,1},
    dofFocusDistance={1,200},dofInFocusRadius={0,100},
    dofNearIntensity={0,1},dofFarIntensity={0,1},
    atmosphereDensity={0,.6},atmosphereHaze={0,3.5},
    atmosphereGlare={0,1},atmosphereOffset={-.35,.65},
    fogDistance={0,1},fogTint={0,1},sunRaysIntensity={0,1},
    sunRaysSpread={0,1},sunlightGlow={0,1},terrainWaterReflectance={0,1},
    terrainWaterTransparency={0,1},terrainWaterWaveSize={0,1},
    terrainWaterWaveSpeed={0,40}
}

local function snapshot()
    local data={}
    for _,key in ipairs(SAVE_FIELDS)do data[key]=S[key]end
    data.charMaterial=S.charMaterial.Name
    return data
end
local function applySnapshot(data)
    if type(data)~="table" then return false end
    for _,key in ipairs(SAVE_FIELDS)do
        local value=data[key]
        local current=S[key]
        if type(current)=="number" and type(value)=="number" and value==value then
            local bounds=FIELD_RANGES[key]
            if bounds then
                S[key]=math.clamp(value,bounds[1],bounds[2])
            end
        elseif type(current)=="boolean" and type(value)=="boolean" then
            S[key]=value
        elseif key=="mode" and type(value)=="string" and MODE_PROFILES[value] then
            S[key]=value
        elseif key=="quality" and type(value)=="string"
            and (QUALITY_PRESETS[value] or value=="Custom") then
            S[key]=value
        end
    end
    if data.charMaterial=="Plastic" then
        S.charMaterial=Enum.Material.Plastic
    elseif data.charMaterial=="SmoothPlastic" then
        S.charMaterial=Enum.Material.SmoothPlastic
    end
    return true
end

local function track(conn) connections[#connections+1]=conn;return conn end
local function clamp(x,a,b)return math.clamp(x,a,b)end
local function safeGet(obj,key)
    local ok,value=pcall(function()return obj[key]end)
    return if ok then value else nil
end
local function safeSet(obj,key,value)
    return pcall(function() obj[key]=value end)
end
local function rememberPart(part)
    if not partOriginals[part] then
        partOriginals[part]={Material=part.Material,Reflectance=part.Reflectance}
    end
end
local function restoreParts()
    for part,original in pairs(partOriginals) do
        if part and part.Parent then
            safeSet(part,"Material",original.Material)
            safeSet(part,"Reflectance",original.Reflectance)
        end
        partOriginals[part]=nil
    end
end
local function dropLayer(part)
    local layer=layers[part]
    layers[part]=nil
    if layer then pcall(function()layer:Destroy()end) end
end
local function clearLayers()
    for part in pairs(layers) do dropLayer(part) end
end
local function ensureWetRoot()
    if wetRoot.Parent==Workspace then return end
    -- The game's map cleanup may also remove our client-only folder.
    -- Never recreate or modify the game's own map containers.
    clearLayers()
    pcall(function() wetRoot:Destroy() end)
    wetRoot=Instance.new("Folder")
    wetRoot.Name="XWM_WetLayers_"..tostring(LocalPlayer.UserId)
    wetRoot.Parent=Workspace
end
local function saveProps(obj,props,target)
    for _,key in ipairs(props) do
        if target[key]==nil then target[key]=safeGet(obj,key) end
    end
end

local Terrain=Workspace.Terrain
local function captureLighting()
    table.clear(lightingOriginal);table.clear(terrainOriginal)
    saveProps(Lighting,{"ClockTime","Brightness","EnvironmentDiffuseScale","EnvironmentSpecularScale",
        "ExposureCompensation","GlobalShadows","ShadowSoftness",
        "Ambient","OutdoorAmbient","ColorShift_Top","ColorShift_Bottom"},lightingOriginal)
    saveProps(Terrain,{"WaterReflectance","WaterTransparency","WaterWaveSize","WaterWaveSpeed"},terrainOriginal)
end

local function restoreProps(obj,record)
    for key,value in pairs(record)do safeSet(obj,key,value)end
end
local function findOwned(name)
    for _,fx in ipairs(ownedEffects) do
        if fx.Parent==Lighting and fx.Name==name then return fx end
    end
    return nil
end
local function getEffect(className,name)
    local found=findOwned(name)
    if found and found.ClassName==className then return found end
    local obj=Instance.new(className)
    obj.Name=name
    obj.Parent=Lighting
    ownedEffects[#ownedEffects+1]=obj
    return obj
end

local FOG_MODE_MULTIPLIER={
    Auto=1,Day=.94,["Golden Hour"]=1.10,Sunset=1.20,
    Dusk=1.24,Night=1.24,["Neon Night"]=1.18,
    Cinematic=1.10,Realistic=.90,
}
local function applyLighting()
    if not Suite.Alive or not S.enabled or not S.lightingEnabled then return end
    if not lightingTouched then captureLighting() end
    lightingTouched=true
    local profile=MODE_PROFILES[S.mode] or MODE_PROFILES.Auto
    if profile.clock~=nil then safeSet(Lighting,"ClockTime",profile.clock) end
    -- Gentle tone mapping of existing game lighting:
    -- highlight protection reduces overexposure; shadow lift raises ambient
    -- only, leaving unlit places darker than sunlit ones.
    local protection=S.highlightProtection
    local brightness=clamp(S.brightness-.36*protection,.5,4)
    local exposure=clamp(S.exposure+profile.exposure-.20*protection,-.55,.45)
    safeSet(Lighting,"Brightness",brightness)
    safeSet(Lighting,"EnvironmentDiffuseScale",S.envDiffuse)
    -- Reduce environmental highlight strength without changing materials or maps.
    -- This is an approximation, not a specular anti-aliasing filter.
    local soft=S.highlightSoftness
    -- Global environment specular only; no new illumination or local light sources.
    local retention=clamp(S.specularRetention,0,1)
    safeSet(Lighting,"EnvironmentSpecularScale",clamp(S.envSpecular*(1-.35*soft*(1-retention)),0,1))
    safeSet(Lighting,"ExposureCompensation",exposure)
    safeSet(Lighting,"GlobalShadows",true)
    safeSet(Lighting,"ShadowSoftness",S.shadowSoftness)
    local baseAmbient=lightingOriginal.Ambient or Color3.fromRGB(75,75,75)
    local baseOutdoor=lightingOriginal.OutdoorAmbient or Color3.fromRGB(110,110,110)
    local lift=clamp(.12+.72*S.shadowLift,0,.84)
    safeSet(Lighting,"Ambient",baseAmbient:Lerp(profile.ambient,lift))
    safeSet(Lighting,"OutdoorAmbient",baseOutdoor:Lerp(profile.outdoor,lift*.66))
    safeSet(Lighting,"ColorShift_Top",profile.tint)
    safeSet(Lighting,"ColorShift_Bottom",Color3.fromRGB(96,104,118))

    local bloom=getEffect("BloomEffect","XWM_Bloom")
    bloom.Enabled=true
    -- Sunlight glow adds restrained lens bloom, not global white haze.
    local glow=if S.sunRaysEnabled then S.sunlightGlow else 0
    bloom.Intensity=clamp(
        S.bloomIntensity*profile.bloom*(1-protection*.24)*(1+.22*glow)
        *(1-.22*soft),0,.38)
    bloom.Size=clamp(S.bloomSize+18*soft,0,56)
    bloom.Threshold=clamp(S.bloomThreshold+.14*protection-.07*glow+.04*soft,.65,2)
    local color=getEffect("ColorCorrectionEffect","XWM_Color")
    color.Enabled=true
    -- Limit contrast-driven loss of dark texture detail. Keep the original
    -- map lighting, shadow geometry and local lights intact.
    -- Gentle global color grading, not a light sensor or a shadow-only HDR curve.
    -- Preserve authored local lights; do not add light sources or disable shadows.
    local tone=clamp(S.shadowTone,0,1)
    color.Brightness=clamp(S.ccBrightness-.008*protection+.035*tone,-.1,.1)
    color.Contrast=clamp(S.contrast+profile.contrast-.18*S.shadowDetail-.10*tone,-.07,.4)
    color.Saturation=clamp(S.saturation+profile.saturation,0,.4)
    color.TintColor=profile.tint

    -- Optional photographic depth of field. Never disable another
    -- effect authored by the experience or stack on an active external DOF.
    local focus=findOwned("XWM_DOF")
    if focus and not focus:IsA("DepthOfFieldEffect") then focus=nil end
    if S.dofEnabled then
        local external=false
        for _,parent in ipairs({Lighting,Workspace.CurrentCamera}) do
            for _,fx in ipairs(parent:GetChildren()) do
                if fx:IsA("DepthOfFieldEffect") and fx~=focus and fx.Enabled then
                    external=true
                    break
                end
            end
            if external then break end
        end
        if external then
            if focus then focus.Enabled=false end
        else
            if not focus then focus=getEffect("DepthOfFieldEffect","XWM_DOF") end
            focus.FocusDistance=S.dofFocusDistance
            focus.InFocusRadius=S.dofInFocusRadius
            focus.NearIntensity=S.dofNearIntensity
            focus.FarIntensity=S.dofFarIntensity
            focus.Enabled=true
        end
    elseif focus then
        focus.Enabled=false
    end

    local at=Lighting:FindFirstChildOfClass("Atmosphere")
    if not at and S.fogEnabled then
        at=Instance.new("Atmosphere")
        at.Name="XWM_Atmosphere"
        at.Parent=Lighting
        ownedEffects[#ownedEffects+1]=at
    elseif at and at~=oldAtmosphere and at~=findOwned("XWM_Atmosphere") then
        if oldAtmosphere and oldAtmosphere.Parent and atmosphereOriginal then
            restoreProps(oldAtmosphere,atmosphereOriginal)
        end
        oldAtmosphere=at
        atmosphereOriginal={}
        saveProps(at,{"Density","Offset","Color","Decay","Glare","Haze"},atmosphereOriginal)
    end
    if at then
        if S.fogEnabled then
            local multiplier=FOG_MODE_MULTIPLIER[S.mode] or 1
            -- The distance slider is approximate for Atmosphere: more to the
            -- right means visibility travels farther, not a literal FogEnd.
            local distanceFactor=1.42-.78*S.fogDistance
            at.Density=clamp(S.atmosphereDensity*multiplier*distanceFactor,0,.7)
            at.Haze=clamp(S.atmosphereHaze*multiplier*(1.25-.40*S.fogDistance),0,5)
            at.Offset=S.atmosphereOffset
            at.Glare=clamp(S.atmosphereGlare+
                (if S.sunRaysEnabled then .34*S.sunlightGlow else 0),0,1)
            -- Tint stays near the original map palette so distant objects
            -- remain readable instead of being washed into bright white.
            local baseColor=if atmosphereOriginal and atmosphereOriginal.Color
                then atmosphereOriginal.Color else Color3.fromRGB(180,199,220)
            local baseDecay=if atmosphereOriginal and atmosphereOriginal.Decay
                then atmosphereOriginal.Decay else Color3.fromRGB(111,124,143)
            local fogColor=baseColor:Lerp(Color3.fromRGB(171,193,211),.33)
            at.Color=fogColor:Lerp(profile.tint,.16*S.fogTint)
            at.Decay=baseDecay:Lerp(Color3.fromRGB(103,117,139),.36*S.fogTint)
        elseif oldAtmosphere and at==oldAtmosphere and atmosphereOriginal then
            restoreProps(at,atmosphereOriginal)
        else
            at.Density=0
            at.Haze=0
            at.Glare=0
        end
    end
    -- Sun rays are directional light scattering around the sun;
    -- they are not true per-lamp volumetric beams.
    local rays=Lighting:FindFirstChildOfClass("SunRaysEffect")
    if not rays then
        rays=Instance.new("SunRaysEffect")
        rays.Name="XWM_SunRays"
        rays.Parent=Lighting
        ownedEffects[#ownedEffects+1]=rays
    elseif rays~=findOwned("XWM_SunRays") and rays~=previousSunRays then
        if previousSunRays and previousSunRays.Parent and sunRaysOriginal then
            restoreProps(previousSunRays,sunRaysOriginal)
        end
        previousSunRays=rays
        sunRaysOriginal={}
        saveProps(rays,{"Enabled","Intensity","Spread"},sunRaysOriginal)
    end
    -- Sun rays are independently switchable from fog. The occlusion effect
    -- appears when the sun is in/near the camera view and geometry blocks it.
    -- It does not create rays from lamps or real volumetric fog shafts.
    rays.Enabled=S.sunRaysEnabled
    if rays.Enabled then
        local shaft=S.sunRaysIntensity
        local modeStrength=if S.mode=="Golden Hour" or S.mode=="Sunset"
            then 1.14 elseif S.mode=="Realistic" then .82 else 1
        rays.Intensity=clamp(.78*(shaft^1.18)*modeStrength
            *(1-.18*protection),0,.82)
        rays.Spread=clamp(S.sunRaysSpread,0,1)
    end

    safeSet(Terrain,"WaterReflectance",S.terrainWaterReflectance)
    safeSet(Terrain,"WaterTransparency",S.terrainWaterTransparency)
    safeSet(Terrain,"WaterWaveSize",S.terrainWaterWaveSize)
    safeSet(Terrain,"WaterWaveSpeed",S.terrainWaterWaveSpeed)
end
local function restoreLighting()
    if not lightingTouched then return end
    lightingTouched=false
    restoreProps(Lighting,lightingOriginal)
    restoreProps(Terrain,terrainOriginal)
    if oldAtmosphere and oldAtmosphere.Parent and atmosphereOriginal then
        restoreProps(oldAtmosphere,atmosphereOriginal)
    end
    if previousSunRays and previousSunRays.Parent and sunRaysOriginal then
        restoreProps(previousSunRays,sunRaysOriginal)
    end
    for _,fx in ipairs(ownedEffects)do
        if fx and fx.Parent then fx:Destroy()end
    end
    table.clear(ownedEffects)
    oldAtmosphere=nil;atmosphereOriginal=nil
    previousSunRays=nil;sunRaysOriginal=nil
end

local function characterAncestor(part)
    local p=part.Parent
    while p and p~=Workspace do
        if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then return p end
        p=p.Parent
    end
    return nil
end
local function accessoryAncestor(part,model)
    local p=part.Parent
    while p and p~=model do
        if p:IsA("Accessory") then return true end
        p=p.Parent
    end
    return false
end
local function applyCharacterPart(part,model)
    if not Suite.Alive or not S.enabled or not S.charEnabled then return end
    if part.Name=="HumanoidRootPart" then return end
    if not S.shinyAccessories and accessoryAncestor(part,model) then
        local original=partOriginals[part]
        if original then
            safeSet(part,"Material",original.Material)
            safeSet(part,"Reflectance",original.Reflectance)
            partOriginals[part]=nil
        end
        return
    end
    rememberPart(part)
    safeSet(part,"Material",S.charMaterial)
    -- Nonlinear slider: left stays subtle, right produces strong glossy.
    local raw=clamp(S.charReflectance,0,1)
    local result=1-(1-raw)^1.6
    -- Extra coating bias, monotonic with exact 0 and 1 endpoints.
    -- This does not measure ambient light or create reflections in total darkness.
    result=clamp(result+result*(1-result)*clamp(S.charGlossBias,0,1),0,1)
    if accessoryAncestor(part,model) then
        result=clamp(result*(1+S.charAccessoryBoost),0,1)
    end
    safeSet(part,"Reflectance",result)
end
local function applyCharacter(model)
    if not model or not model.Parent then return end
    trackedCharacters[model]=true
    for _,v in ipairs(model:GetDescendants())do
        if v:IsA("BasePart") then
            dropLayer(v)
            applyCharacterPart(v,model)
        end
    end
end
local function scanCharacters()
    local seen={}
    for _,player in ipairs(Players:GetPlayers())do
        local ch=player.Character
        if ch then seen[ch]=true;applyCharacter(ch)end
    end
    for _,obj in ipairs(Workspace:GetDescendants())do
        if obj:IsA("Model") and not seen[obj]
            and obj:FindFirstChildOfClass("Humanoid") then
            applyCharacter(obj)
        end
    end
end
local function refreshKnownCharacters()
    for model in pairs(trackedCharacters)do
        if model and model.Parent then applyCharacter(model)
        else trackedCharacters[model]=nil end
    end
end
local function restoreCharacterOnly()
    restoreParts()
    -- Only character entries are recorded in partOriginals.
end

local floorNames={"road","jalan","aspal","floor","trotoar","ground"}
local wallNames={"wall","tembok","building","pillar","tiang","fence"}
local function hasName(name,terms)
    name=string.lower(name)
    for _,word in ipairs(terms)do
        if string.find(name,word,1,true) then return true end
    end
    return false
end
local function wetCandidate(part)
    if not part:IsA("Part") or part.Shape~=Enum.PartType.Block then return false end
    if not part.Anchored or part.Transparency>=.95 then return false end
    if part:IsDescendantOf(wetRoot) or characterAncestor(part) then return false end
    local sz=part.Size
    local up=part.CFrame.UpVector:Dot(Vector3.yAxis)
    local floor=up>.85 and sz.X>4 and sz.Z>4
    local wall=math.abs(up)<.5 and sz.Y>4
    local namedFloor=hasName(part.Name,floorNames)
    local namedWall=hasName(part.Name,wallNames)
    return (S.applyToFloors and floor)
        or (S.applyToWalls and wall)
        or (S.applyToNamedObjects and (namedFloor or namedWall))
end
local function updateLayer(source,layer)
    if not layer or not layer.Parent then return end
    local extra=S.overlayExpand
    layer.Size=source.Size+Vector3.new(extra,extra,extra)
    layer.CFrame=source.CFrame
    layer.Transparency=S.overlayTransparency
    layer.Reflectance=S.overlayReflectance
    local v=select(3,source.Color:ToHSV())
    if v>.73 then layer.Transparency=math.max(layer.Transparency,.90)end
    local channel=math.floor(255*(1-S.overlayDarkness))
    layer.Color=Color3.fromRGB(channel,channel,channel)
end
local function applyWetPart(part)
    if not Suite.Alive or not S.enabled or not S.varnishEnabled then return end
    if not part:IsDescendantOf(Workspace) or not wetCandidate(part) then return end
    ensureWetRoot()
    local layer=layers[part]
    if layer and layer.Parent~=wetRoot then
        dropLayer(part)
        layer=nil
    end
    if not layer then
        local count=0
        for _ in pairs(layers) do count+=1 end
        if count>=S.maxLayers then return end
        layer=Instance.new("Part")
        layer.Name="XWM_WetOverlay"
        layer.Anchored=true
        layer.CanCollide=false
        layer.CanTouch=false
        layer.CanQuery=false
        layer.CastShadow=false
        layer.Material=Enum.Material.Glass
        layer.Transparency=1
        layer.Locked=true
        layer.Parent=wetRoot
        layers[part]=layer
    end
    updateLayer(part,layer)
end
local function refreshLayers()
    for source,layer in pairs(layers)do
        if not S.enabled or not S.varnishEnabled
            or not source:IsDescendantOf(Workspace)
            or layer.Parent~=wetRoot or not wetCandidate(source) then
            dropLayer(source)
        else
            updateLayer(source,layer)
        end
    end
end
local scanRunning=false
local scanAgain=false
local function scanWet()
    if not Suite.Alive then return end
    if scanRunning then scanAgain=true;return end
    scanRunning=true
    if S.enabled and S.varnishEnabled then
        local count=0
        for _,obj in ipairs(Workspace:GetDescendants())do
            if not Suite.Alive or not S.enabled or not S.varnishEnabled then break end
            if obj:IsA("Part") and obj:IsDescendantOf(Workspace)
                and not obj:IsDescendantOf(wetRoot) then
                applyWetPart(obj)
                count+=1
                if count%120==0 then task.wait()end
            end
        end
    end
    scanRunning=false
    if scanAgain then
        scanAgain=false
        if Suite.Alive and S.enabled and S.varnishEnabled then task.defer(scanWet) end
    end
end
local function fullApply()
    S.enabled=true
    if S.lightingEnabled then applyLighting() else restoreLighting() end
    scanCharacters()
    refreshLayers()
    task.spawn(scanWet)
    status="Efek diterapkan"
end
local function applyQuality(name)
    local preset=QUALITY_PRESETS[name]
    if not preset then return end
    S.quality=name
    if preset.off then
        S.enabled=false
        clearLayers()
        restoreCharacterOnly()
        restoreLighting()
        status="Quality Off"
        return
    end
    for key,value in pairs(preset)do S[key]=value end
    S.enabled=true
    fullApply()
    status="Quality "..name
end
local function applyMode(name)
    if not MODE_PROFILES[name] then return end
    local old=S.mode
    S.mode=name
    if S.enabled and S.lightingEnabled and MODE_PROFILES[name].clock==nil and MODE_PROFILES[old].clock~=nil then
        safeSet(Lighting,"ClockTime",lightingOriginal.ClockTime)
    end
    if S.enabled and S.lightingEnabled then applyLighting() end
    status="Mode "..name
end

local function restoreAll()
    S.enabled=false
    clearLayers()
    restoreCharacterOnly()
    restoreLighting()
    S.quality="Off"
    status="Original visuals restored"
end

local initial=snapshot()
initial.enabled=true
initial.quality="Ultra"
S.quality="Off"
local lastQuality="Ultra"
local changedEvent=Instance.new("BindableEvent")
onRollback(function() changedEvent:Destroy() end)
local function notify() if Suite.Alive then changedEvent:Fire() end end

local FIELD_KIND={}
for _,key in ipairs({"charEnabled","charReflectance","charAccessoryBoost","charGlossBias","charMaterial","shinyAccessories"}) do FIELD_KIND[key]="char" end
for _,key in ipairs({"varnishEnabled","applyToFloors","applyToWalls","applyToNamedObjects","maxLayers"}) do FIELD_KIND[key]="wet" end
for _,key in ipairs({"overlayReflectance","overlayTransparency","overlayDarkness","overlayExpand"}) do FIELD_KIND[key]="wetValues" end
for _,key in ipairs(SAVE_FIELDS) do
    if not FIELD_KIND[key] and key~="enabled" and key~="autoApply" and key~="quality" and key~="mode" then FIELD_KIND[key]="lighting" end
end
local function applyKinds(kinds)
    if not S.enabled then return end
    if kinds.char then
        if S.charEnabled then scanCharacters() else restoreCharacterOnly() end
    end
    if kinds.wet then
        if not S.varnishEnabled then clearLayers()
        else
            refreshLayers()
            local count=0
            for source in pairs(layers) do
                count+=1
                if count>S.maxLayers then dropLayer(source) end
            end
            task.spawn(scanWet)
        end
    elseif kinds.wetValues then refreshLayers() end
    if kinds.lighting then
        if S.lightingEnabled then applyLighting() else restoreLighting() end
    end
end
local function clean(key,value)
    if key=="charMaterial" then
        if value=="Plastic" or value=="SmoothPlastic" then return Enum.Material[value] end
        return nil
    end
    local bounds=FIELD_RANGES[key]
    if bounds then
        if type(value)~="number" or value~=value or math.abs(value)==math.huge then return nil end
        value=math.clamp(value,bounds[1],bounds[2])
        return key=="maxLayers" and math.floor(value+.5) or value
    end
    if (FIELD_KIND[key] or key=="enabled" or key=="autoApply") and type(S[key])=="boolean" and type(value)=="boolean" then return value end
    return nil
end
function Suite:Get(key)
    if key=="charMaterial" then return S.charMaterial.Name end
    return S[key]
end
function Suite:GetDefault(key) return initial[key] end
function Suite:GetRange(key)
    local r=FIELD_RANGES[key]
    return r and r[1],r and r[2]
end
function Suite:GetOptions(key)
    if key=="quality" then return table.clone(QUALITY_ORDER) end
    if key=="mode" then return table.clone(MODE_ORDER) end
    if key=="charMaterial" then return {"SmoothPlastic","Plastic"} end
    return {}
end
function Suite:Snapshot() return snapshot() end
function Suite:LoadSnapshot(data)
    if not self.Alive then return false end
    -- The same validated schema is bundled as an internal module.
    -- A.2: no shared schema instance is needed for this validation path.
    local validated=import("StorageSchema").Visual(data,false)
    if not validated then return false end
    -- Restore prior effects before applying the exact saved settings.
    -- Do not re-run a quality preset: that would overwrite custom values.
    restoreAll()
    applySnapshot(validated)
    if S.enabled then
        lastQuality=S.quality
        fullApply()
    else
        S.quality="Off"
    end
    status="Personal preset loaded"
    notify()
    return true
end
function Suite:Subscribe(fn) return changedEvent.Event:Connect(fn) end
function Suite:GetStatus() return status end
function Suite:GetDiagnostics()
    local layerCount,characterCount=0,0
    for source,layer in pairs(layers) do if source.Parent and layer.Parent then layerCount+=1 end end
    for model in pairs(trackedCharacters) do if model.Parent then characterCount+=1 end end
    return {layers=layerCount,characters=characterCount,scanning=scanRunning}
end
function Suite:Set(key,value)
    if not self.Alive then return false end
    if key=="quality" then
        if type(value)~="string" or not QUALITY_PRESETS[value] then return false end
        if value~="Off" then lastQuality=value end
        applyQuality(value)
    elseif key=="mode" then
        if type(value)~="string" or not MODE_PROFILES[value] then return false end
        applyMode(value)
    elseif key=="enabled" then
        if type(value)~="boolean" then return false end
        if value and not S.enabled then S.quality=lastQuality;fullApply()
        elseif not value then restoreAll() end
    else
        local v=clean(key,value)
        if v==nil then return false end
        if S[key]==v then return true end
        S[key]=v
        local kind=FIELD_KIND[key]
        if kind then
            if S.enabled then S.quality="Custom" end
            applyKinds({[kind]=true})
        end
        status="Updated: "..key
    end
    notify();return true
end
function Suite:SetMany(values)
    if not self.Alive or type(values)~="table" then return false end
    local cleaned,kinds={},{}
    for key,value in pairs(values) do
        if not FIELD_KIND[key] then return false end
        local v=clean(key,value)
        if v==nil then return false end
        cleaned[key]=v
        kinds[FIELD_KIND[key]]=true
    end
    for key,value in pairs(cleaned) do S[key]=value end
    if S.enabled then S.quality="Custom" end
    applyKinds(kinds)
    status="Updated visual settings"
    notify();return true
end
function Suite:Action(name)
    if not self.Alive then return false end
    if name=="restore" then restoreAll()
    elseif name=="refresh" then
        if not S.enabled then return false end
        fullApply()
    elseif name=="reapplyCharacters" then
        if not S.enabled or not S.charEnabled then return false end
        scanCharacters()
    elseif name=="applyWet" then
        if not S.enabled or not S.varnishEnabled then return false end
        refreshLayers();task.spawn(scanWet)
    elseif name=="clearWet" then
        S.varnishEnabled=false
        clearLayers()
        if S.enabled then S.quality="Custom" end
    else return false end
    status="Action: "..name
    notify();return true
end

-- Map streaming and replacement lifecycle. No per-frame full-map scan and
-- no property-change loop that fights the experience's own lighting scripts.
local pendingMapParts={}
local queueRunning=false
local recoveryScheduled=false
local lastRecovery=-math.huge
local lastMapRemoval=-math.huge
local removedMapParts=0
local addedMapParts=0
local mapRootRemoved=false
local function autoActive()
    return Suite.Alive and S.enabled and S.autoApply
end
local function queueMapPart(obj)
    if not autoActive() then return end
    pendingMapParts[obj]=true
    if queueRunning then return end
    queueRunning=true
    task.defer(function()
        while autoActive() and next(pendingMapParts) do
            for _=1,96 do
                local item=next(pendingMapParts)
                if not item then break end
                pendingMapParts[item]=nil
                if item:IsDescendantOf(Workspace) and not item:IsDescendantOf(wetRoot) then
                    if item:IsA("Humanoid") then
                        local model=item.Parent
                        if model and model:IsA("Model") then applyCharacter(model) end
                    elseif item:IsA("BasePart") then
                        local model=characterAncestor(item)
                        if model then
                            trackedCharacters[model]=true
                            dropLayer(item)
                            applyCharacterPart(item,model)
                        else
                            applyWetPart(item)
                        end
                    end
                end
            end
            if next(pendingMapParts) then task.wait() end
        end
        table.clear(pendingMapParts)
        queueRunning=false
    end)
end
local function scheduleMapRecovery()
    if not autoActive() or recoveryScheduled or os.clock()-lastRecovery<5 then return end
    recoveryScheduled=true
    task.delay(1,function()
        recoveryScheduled=false
        if not autoActive() then return end
        lastRecovery=os.clock()
        -- Keep current settings; only recover missing suite effects. Do not
        -- repeatedly overwrite lighting values that the game changes.
        if S.lightingEnabled and (
            not findOwned("XWM_Bloom")
            or not findOwned("XWM_Color")
            or (S.fogEnabled and not Lighting:FindFirstChildOfClass("Atmosphere"))
            or (S.sunRaysEnabled and not Lighting:FindFirstChildOfClass("SunRaysEffect"))
        ) then
            for i=#ownedEffects,1,-1 do
                if not ownedEffects[i].Parent then table.remove(ownedEffects,i) end
            end
            applyLighting()
        end
        refreshLayers()
        scanCharacters()
        task.spawn(scanWet)
        status="Map reload: efek aktif dipulihkan"
        notify()
    end)
end
track(Workspace.DescendantRemoving:Connect(function(obj)
    if obj==wetRoot or obj:IsDescendantOf(wetRoot) then return end
    pendingMapParts[obj]=nil
    if obj:IsA("BasePart") then
        -- The event runs before removal. Release the layer slot immediately,
        -- then destroy only our separate overlay outside the signal.
        local layer=layers[obj]
        layers[obj]=nil
        local original=partOriginals[obj]
        if layer or original then
            task.defer(function()
                if layer then pcall(function() layer:Destroy() end) end
                if original and partOriginals[obj]==original
                    and not obj:IsDescendantOf(Workspace) then
                    safeSet(obj,"Material",original.Material)
                    safeSet(obj,"Reflectance",original.Reflectance)
                    partOriginals[obj]=nil
                end
            end)
        end
        if autoActive() and obj.Anchored and not characterAncestor(obj) then
            if os.clock()-lastMapRemoval>15 then
                removedMapParts=0;addedMapParts=0;mapRootRemoved=false
            end
            removedMapParts+=1
            lastMapRemoval=os.clock()
        end
    elseif obj:IsA("Model") or obj:IsA("Folder") then
        trackedCharacters[obj]=nil
        if autoActive() and obj.Parent==Workspace
            and not (obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid")) then
            if os.clock()-lastMapRemoval>15 then removedMapParts=0;addedMapParts=0 end
            mapRootRemoved=true
            lastMapRemoval=os.clock()
        end
    end
end))
track(Workspace.DescendantAdded:Connect(function(obj)
    if not autoActive() or obj==wetRoot or obj:IsDescendantOf(wetRoot) then return end
    if obj:IsA("BasePart") or obj:IsA("Humanoid") then queueMapPart(obj) end
    if obj:IsA("BasePart") and obj.Anchored and os.clock()-lastMapRemoval<=15 then
        addedMapParts+=1
        if mapRootRemoved or (removedMapParts>=32 and addedMapParts>=24) then
            scheduleMapRecovery()
            mapRootRemoved=false;removedMapParts=0;addedMapParts=0
        end
    end
end))
local characterConnections={}
onRollback(function()
    Suite.Alive=false
    for _,connection in pairs(characterConnections) do connection:Disconnect() end
    table.clear(characterConnections)
end)
local function watchPlayer(player)
    if characterConnections[player] then return end
    characterConnections[player]=player.CharacterAdded:Connect(function(ch)
        task.delay(.35,function()
            if not autoActive() or not ch:IsDescendantOf(Workspace) then return end
            applyCharacter(ch)
            if player==LocalPlayer then scheduleMapRecovery() end
        end)
    end)
end
track(Players.PlayerAdded:Connect(watchPlayer))
track(Players.PlayerRemoving:Connect(function(player)
    local connection=characterConnections[player]
    if connection then connection:Disconnect();characterConnections[player]=nil end
end))
for _,player in ipairs(Players:GetPlayers()) do watchPlayer(player) end


function Suite:Destroy()
    if not self.Alive then return end
    self.Alive=false
    table.clear(pendingMapParts)
    for _,conn in pairs(characterConnections) do conn:Disconnect() end
    table.clear(characterConnections)
    for _,conn in ipairs(connections) do conn:Disconnect() end
    table.clear(connections)
    clearLayers();restoreParts();restoreLighting()
    wetRoot:Destroy()
    changedEvent:Destroy()
end
return Suite
end
function Engine.new()
    local rollback={}
    local ok,value=pcall(constructEngine,function(fn) table.insert(rollback,fn) end)
    if ok then return value end
    local failures={}
    for i=#rollback,1,-1 do
        local cleaned,err=pcall(rollback[i])
        if not cleaned then table.insert(failures,tostring(err)) end
    end
    if #failures>0 then error(tostring(value).." | constructor rollback: "..table.concat(failures," | "),0) end
    error(value,0)
end
return Engine
end)

registry:Register("VisualPages",{},function(import)
-- Wet Visual Suite v2.0 / STEP 8.5
-- Bind the approved pages to the native Studio engine; no direct world mutations.
local Pages={}
Pages.__index=Pages

local function fields(...)
    return {...}
end
-- Each entry is an existing v1.7 key; numeric bounds are read from the engine.
local SCHEMA={
    Overview={General={
        {"Quick Settings",fields({"toggle","enabled","Visual Engine"},{"slider","charReflectance","Character Gloss",.01,"charEnabled",true},{"slider","shadowTone","Shadow Tone",.01,"lightingEnabled"},{"toggle","varnishEnabled","Wet Overlay"})},
    },Advanced={}},
    Looks={General={},Advanced={
        {"Color Grading",fields({"slider","contrast","Contrast",.01,"lightingEnabled"},{"slider","saturation","Saturation",.01,"lightingEnabled"},{"slider","ccBrightness","Color Brightness",.005,"lightingEnabled"})},
    }},
    Lighting={General={
        {"Light Balance",fields({"toggle","lightingEnabled","Enable Lighting"},{"slider","brightness","Brightness",.01,"lightingEnabled"},{"slider","exposure","Exposure",.01,"lightingEnabled"},{"slider","envDiffuse","Environment Diffuse",.01,"lightingEnabled"})},
        {"Bloom",fields({"slider","bloomIntensity","Bloom Intensity",.01,"lightingEnabled"},{"slider","bloomSize","Bloom Radius",1,"lightingEnabled"})},
    },Advanced={
        {"Highlights",fields({"slider","highlightProtection","Highlight Protection",.01,"lightingEnabled"},{"slider","highlightSoftness","Highlight Softness",.01,"lightingEnabled"},{"slider","specularRetention","Specular Retention (Global)",.01,"lightingEnabled"},{"slider","bloomThreshold","Bloom Threshold",.01,"lightingEnabled"})},
    }},
    Shadows={General={
        {"Shadow Properties",fields({"slider","shadowLift","Shadow Lift",.01,"lightingEnabled"},{"slider","shadowSoftness","Shadow Softness",.01,"lightingEnabled"},{"slider","shadowDetail","Shadow Detail",.01,"lightingEnabled"},{"slider","shadowTone","Cinematic Shadow Tone",.01,"lightingEnabled"})},
    },Advanced={}},
    Characters={General={
        {"Surface Properties",fields({"toggle","charEnabled","Character Gloss"},{"slider","charReflectance","Gloss Intensity",.01,"charEnabled",true},{"slider","charGlossBias","Gloss Boost",.01,"charEnabled",true},{"toggle","shinyAccessories","Accessories",nil,"charEnabled"},{"slider","charAccessoryBoost","Accessory Boost",.01,{"charEnabled","shinyAccessories"},true})},
    },Advanced={
        {"Material",fields({"select","charMaterial","Surface Material",nil,"charEnabled"})},
    }},
    Reflection={General={
        {"Wet Surfaces",fields({"toggle","varnishEnabled","Wet Overlay"},{"toggle","applyToFloors","Floor Reflection",nil,"varnishEnabled"},{"toggle","applyToWalls","Wall Reflection",nil,"varnishEnabled"},{"toggle","applyToNamedObjects","Named Objects",nil,"varnishEnabled"},{"slider","overlayReflectance","Overlay Reflectance",.01,"varnishEnabled",true})},
    },Advanced={
        {"Surface Properties",fields({"slider","envSpecular","Environment Specular",.01,"lightingEnabled"},{"slider","overlayTransparency","Overlay Transparency",.01,"varnishEnabled",true},{"slider","overlayDarkness","Overlay Darkness",.01,"varnishEnabled",true},{"slider","overlayExpand","Overlay Thickness",.005,"varnishEnabled",true},{"slider","maxLayers","Maximum Layers",50,"varnishEnabled",true})},
    }},
    Water={General={
        {"Terrain Water",fields({"slider","terrainWaterReflectance","Water Reflectance",.01,"lightingEnabled"},{"slider","terrainWaterTransparency","Water Transparency",.01,"lightingEnabled"})},
    },Advanced={
        {"Water Motion",fields({"slider","terrainWaterWaveSize","Wave Size",.01,"lightingEnabled"},{"slider","terrainWaterWaveSpeed","Wave Speed",1,"lightingEnabled"})},
    }},
    Atmosphere={General={
        {"Atmospheric Fog",fields({"toggle","fogEnabled","Enable Atmosphere",nil,"lightingEnabled"},{"slider","atmosphereDensity","Fog Density",.01,{"lightingEnabled","fogEnabled"}},{"slider","atmosphereHaze","Fog Haze",.05,{"lightingEnabled","fogEnabled"}},{"slider","fogDistance","Fog Distance (Approx.)",.01,{"lightingEnabled","fogEnabled"}})},
        {"Sun Rays",fields({"toggle","sunRaysEnabled","Enable Sun Rays",nil,"lightingEnabled"},{"slider","sunRaysIntensity","Light Shafts Strength",.01,{"lightingEnabled","sunRaysEnabled"}})},
    },Advanced={
        {"Atmospheric Details",fields({"slider","atmosphereOffset","Fog Offset",.01,{"lightingEnabled","fogEnabled"}},{"slider","fogTint","Fog Tint",.01,{"lightingEnabled","fogEnabled"}},{"slider","atmosphereGlare","Fog Glare",.01,{"lightingEnabled","fogEnabled"}},{"slider","sunRaysSpread","Light Shafts Spread",.01,{"lightingEnabled","sunRaysEnabled"}},{"slider","sunlightGlow","Sunlight Glow",.01,{"lightingEnabled","sunRaysEnabled"}})},
    }},
    Camera={General={
        {"Depth of Field",fields({"toggle","dofEnabled","Enable DOF",nil,"lightingEnabled"},{"slider","dofFocusDistance","Focus Distance (studs)",1,{"lightingEnabled","dofEnabled"}},{"slider","dofInFocusRadius","In-Focus Radius (studs)",1,{"lightingEnabled","dofEnabled"}})},
    },Advanced={
        {"Lens Focus",fields({"slider","dofNearIntensity","Near Blur",.01,{"lightingEnabled","dofEnabled"}},{"slider","dofFarIntensity","Far Blur",.01,{"lightingEnabled","dofEnabled"}})},
    }},
    Presets={General={},Advanced={}},
    Settings={Engine={
        {"Engine",fields({"toggle","autoApply","Auto Apply / Map Recovery"})},
    }},
}
-- Exact existing named profiles (new shadow alternatives are not fabricated).
local PROFILES={
    softShadow={shadowTone=.60,shadowDetail=.70,contrast=.15,ccBrightness=0},
    strongGloss={charGlossBias=.85,specularRetention=1},
    resetDOF={dofEnabled=false,dofFocusDistance=24,dofInFocusRadius=20,dofNearIntensity=0,dofFarIntensity=.12},
    cinematicFog={fogEnabled=true,atmosphereDensity=.32,atmosphereHaze=1.50,atmosphereGlare=.13,atmosphereOffset=.04,fogDistance=.52,fogTint=.45,sunRaysEnabled=true,sunRaysIntensity=.55,sunRaysSpread=.89,sunlightGlow=.40},
    mistyFog={fogEnabled=true,atmosphereDensity=.46,atmosphereHaze=2.25,atmosphereGlare=.12,atmosphereOffset=-.03,fogDistance=.25,fogTint=.50,sunRaysEnabled=true,sunRaysIntensity=.50,sunRaysSpread=.90,sunlightGlow=.43},
    strongRays={fogEnabled=true,sunRaysEnabled=true,sunRaysIntensity=.85,sunRaysSpread=.95,sunlightGlow=.63,atmosphereDensity=.30,atmosphereHaze=1.45,atmosphereGlare=.20,atmosphereOffset=.04,fogDistance=.58,highlightProtection=.64},
    sunbeams={fogEnabled=true,sunRaysEnabled=true,sunRaysIntensity=.72,sunRaysSpread=.90,sunlightGlow=.51,atmosphereDensity=.28,atmosphereHaze=1.30,atmosphereGlare=.22,highlightProtection=.67},
}
function Pages.new(ui,engine,hasPresetPanel,acquire)
    local self=setmetatable({_alive=true,UI=ui,Engine=engine,C=ui.Components,_cards={},_bindings={},_labels={},_orders={}},Pages)
    if acquire then acquire(self) end
    for _,page in ipairs(ui:GetPages()) do
        local tabs=SCHEMA[page]
        if tabs then
            local order=page=="Settings" and {"Engine"} or {"General","Advanced"}
            for _,tab in ipairs(order) do
                for _,section in ipairs(tabs[tab] or {}) do
                    local card=self:_card(page,tab,section[1])
                    for _,field in ipairs(section[2]) do self:_control(card,field) end
                    self:_reset(card,section[2])
                end
            end
        end
    end
    self:_extras(hasPresetPanel)
    self._connection=engine:Subscribe(function() self:Sync() end)
    self:Sync()
    return self
end
function Pages:_card(page,tab,title,description)
    local view=assert(self.UI:GetContent(page,tab),page.."/"..tab)
    local card=self.C:SectionCard(view,title,description)
    local order=(self._orders[view] or 0)+1
    self._orders[view]=order
    card.Root.LayoutOrder=order
    table.insert(self._cards,card)
    return card
end
function Pages:_note(card,content,reader)
    local l=Instance.new("TextLabel")
    l.Name="Information";l.BackgroundTransparency=1
    l.Size=UDim2.new(1,0,0,0);l.AutomaticSize=Enum.AutomaticSize.Y
    l.TextWrapped=true;l.TextXAlignment=Enum.TextXAlignment.Left
    l.Font=Enum.Font.Gotham;l.TextSize=12;l.Text=content
    l.Parent=card.Content
    card:Bind(l,{TextColor3="muted"})
    if reader then table.insert(self._labels,{object=l,read=reader}) end
    return l
end
function Pages:_button(card,label,callback)
    return self.C:Button(card.Content,{label=label,onClick=callback})
end
function Pages:_run(callback)
    if not self._alive then return false end
    local ok=callback()
    self:Sync()
    if ok==false then
        self.C:Notification({title="Not applied",message="Enable the required effect or choose a supported value."})
    end
    return ok
end
function Pages:_control(card,field)
    local kind,key,label,step,depends,heavy=table.unpack(field,1,6)
    local E=self.Engine
    local opts={label=label,default=E:GetDefault(key)}
    local function change(value) self:_run(function() return E:Set(key,value) end) end
    if kind=="slider" then
        opts.min,opts.max=E:GetRange(key)
        assert(opts.min~=nil,"Missing range: "..key)
        opts.step=step
        if heavy then opts.onCommit=change else opts.onChange=change end
    else opts.onChange=change end
    local control
    if kind=="slider" then control=self.C:Slider(card.Content,opts)
    elseif kind=="toggle" then control=self.C:Toggle(card.Content,opts)
    elseif kind=="select" then opts.options=E:GetOptions(key);control=self.C:Dropdown(card.Content,opts)
    else error("Unknown control: "..kind) end
    table.insert(self._bindings,{key=key,handle=control,depends=depends,disabled=false})
end
function Pages:_reset(card,entries)
    local values={}
    for _,field in ipairs(entries) do
        local key=field[2]
        if key~="enabled" and key~="autoApply" then values[key]=self.Engine:GetDefault(key) end
    end
    if not next(values) then return end
    self:_button(card,"Reset Section",function()
        self:_run(function() return self.Engine:SetMany(values) end)
    end)
end
function Pages:_profile(card,label,name)
    self:_button(card,label,function()
        self:_run(function() return self.Engine:SetMany(PROFILES[name]) end)
    end)
end
function Pages:_action(card,label,name,confirm)
    self:_button(card,label,function()
        local run=function() self:_run(function() return self.Engine:Action(name) end) end
        if confirm then
            self.C:Modal({title=label.."?",message="Restore the original visual properties in this Studio session.",onConfirm=run})
        else run() end
    end)
end
function Pages:_quality(card)
    self:_note(card,"",function() return "Current quality: "..self.Engine:Get("quality") end)
    for _,name in ipairs(self.Engine:GetOptions("quality")) do
        local key=name
        self:_button(card,key,function() self:_run(function() return self.Engine:Set("quality",key) end) end)
    end
end
function Pages:_extras(hasPresetPanel)
    local E=self.Engine
    local overview=self:_card("Overview","General","Engine Status","Studio-only preview. Effects start disabled.")
    overview.Root.LayoutOrder=0
    self:_note(overview,"",function() return (E:Get("enabled") and "Active" or "Off").." | "..E:Get("quality").." | "..E:Get("mode") end)
    local diagnostic=self:_card("Overview","Advanced","Diagnostics","Counts are sampled from the current engine state.")
    self:_note(diagnostic,"",function()
        local d=E:GetDiagnostics()
        return ("Tracked characters: %d\nWet layers: %d\nScan running: %s"):format(d.characters,d.layers,tostring(d.scanning))
    end)
    self:_button(diagnostic,"Refresh Diagnostics",function() self:Sync() end)
    self:_quality(self:_card("Looks","General","Graphics Quality","Native visual profiles, not renderer resolution or upscaling."))
    local looks=self:_card("Looks","General","Visual Mode")
    self:_control(looks,{"select","mode","Visual Mode"})
    self:_profile(self:_card("Shadows","Advanced","Shadow Profile"),"Soft Cinematic Shadows","softShadow")
    local char=self:_card("Characters","Advanced","Actions","Gloss uses native material reflection, not added illumination.")
    self:_profile(char,"Gloss Boost - Strong","strongGloss")
    self:_action(char,"Reapply Character Gloss","reapplyCharacters")
    local wet=self:_card("Reflection","Advanced","Wet Map","Clear Wet Layers also disables Wet Overlay, preventing immediate regeneration.")
    self:_action(wet,"Apply Wet Map","applyWet")
    self:_action(wet,"Clear Wet Layers","clearWet")
    local fog=self:_card("Atmosphere","Advanced","Atmosphere Profiles","Sun rays are native directional scattering, not per-lamp volumetric beams.")
    self:_profile(fog,"Cinematic Fog","cinematicFog")
    self:_profile(fog,"Misty Fog","mistyFog")
    self:_profile(fog,"God Rays Strong","strongRays")
    self:_button(fog,"Sunbeams",function()
        self:_run(function()
            if not E:SetMany(PROFILES.sunbeams) then return false end
            return E:Set("mode","Golden Hour")
        end)
    end)
    self:_profile(self:_card("Camera","Advanced","Restore Lens Defaults","Existing external enabled DOF is respected."),"Reset DOF","resetDOF")
    self:_quality(self:_card("Presets","General","Built-in Visual Presets","These are actual v1.7 quality presets."))
    if not hasPresetPanel then
        self:_note(self:_card("Presets","Advanced","Personal Preset Storage"),"Preset panel is not mounted in this test.")
    end
    local sys=self:_card("Settings","Engine","Actions","Map recovery follows Auto Apply. No continuous property override loop.")
    self:_action(sys,"Refresh Map Effects","refresh")
    self:_action(sys,"Restore Original","restore",true)
end
function Pages:Sync()
    if not self._alive then return end
    local E=self.Engine
    for _,b in ipairs(self._bindings) do
        local disabled=false
        if type(b.depends)=="table" then
            for _,key in ipairs(b.depends) do if not E:Get(key) then disabled=true end end
        elseif b.depends then disabled=not E:Get(b.depends) end
        local value=E:Get(b.key)
        if b.disabled and b.handle:GetValue()~=value then b.handle:SetDisabled(false);b.disabled=false end
        if b.handle:GetValue()~=value then b.handle:SetValue(value,true) end
        if b.disabled~=disabled then b.handle:SetDisabled(disabled);b.disabled=disabled end
    end
    for _,item in ipairs(self._labels) do item.object.Text=item.read() end
    self.UI:SetStatus(E:GetStatus().." | "..E:Get("quality").." | "..E:Get("mode"))
end
function Pages:Destroy()
    if not self._alive then return end
    self._alive=false
    if self._connection then self._connection:Disconnect() end
    for _,card in ipairs(self._cards) do card:Destroy() end
    table.clear(self._cards);table.clear(self._bindings);table.clear(self._labels)
end
return Pages
end)

registry:Register("PresetStore",{"StorageSchema"},function(import)
-- STEP A.3: standalone client store, bundled validation and optional Studio backend.
local Http=game:GetService("HttpService")
local Schema=import("StorageSchema")
local Store={}
Store.__index=Store
local validators={presets=Schema.Presets,ui=Schema.Preferences}
local function validRevision(n)
    return type(n)=="number" and n>=0 and n<=9007199254740990 and n%1==0
end
local function decode(section,result)
    if type(result)~="table" or not validRevision(result.revision) then return nil end
    return validators[section](result.data)
end
local function discoverRemote()
    local RS=game:GetService("ReplicatedStorage")
    local folder=RS:FindFirstChild("WVSStorage") or RS:WaitForChild("WVSStorage",3)
    if not folder or not folder:IsA("Folder") then return nil end
    local remote=folder:FindFirstChild("Storage") or folder:WaitForChild("Storage",3)
    if remote and remote:IsA("RemoteFunction") then return remote end
    return nil
end
function Store.new(sessionOnly)
    assert(sessionOnly==nil or type(sessionOnly)=="boolean","Expected optional sessionOnly boolean")
    local self=setmetatable({data={presets=Schema.Empty(),ui=Schema.Preferences({})},rev={},mode={},busy=false},Store)
    -- Default is session-only. Only explicit false requests native persistence.
    self.remote=sessionOnly==false and discoverRemote() or nil
    self.requestedPersistence=sessionOnly==false
    self.readErrors={}
    for _,section in ipairs({"presets","ui"}) do
        self.mode[section]="Session only"
        if self.remote and self.remote:IsA("RemoteFunction") then
            local ok,accepted,result=pcall(function() return self.remote:InvokeServer("get",section) end)
            local data=ok and accepted==true and decode(section,result)
            if data then
                self.data[section]=data;self.rev[section]=result.revision;self.mode[section]="DataStore"
            else
                self.readErrors[section]=not ok and "Storage request failed" or (accepted==true and "Invalid storage response" or tostring(result))
            end
            if section=="presets" then task.wait(1.05) end
        elseif self.requestedPersistence then
            self.readErrors[section]="Optional storage backend unavailable"
        end
    end
    return self
end
function Store:Get(section) return validators[section](self.data[section]) end
function Store:Status(section)
    return self.mode[section]
end
function Store:StorageDetail(section)
    return self.mode[section],self.readErrors[section]
end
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
    if accepted~=true then return false,tostring(result) end
    local clean=decode(section,result)
    if not clean or result.revision~=self.rev[section]+1 then return false,"Invalid storage response; no local commit" end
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
end)

registry:Register("PresetPanel",{},function(import)
-- STEP 8.6: native preset UI; no visual formula changes.
local PresetPanel={}
PresetPanel.__index=PresetPanel
function PresetPanel.new(ui,engine,store,acquire)
    local self=setmetatable({UI=ui,Engine=engine,Store=store,C=ui.Components,_cards={},_alive=true,selected=store:Get("presets").selectedSlot},PresetPanel)
    if acquire then acquire(self) end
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
    if self._saveTask then task.cancel(self._saveTask) end
    self._saveTask=task.delay(2.5,function()
        self._saveTask=nil
        if self._alive and self._saveGeneration==generation then self:SaveUI(false) end
    end)
end
function PresetPanel:SaveUI(show)
    if not self._alive then return end
    if show then
        if self._saveTask then task.cancel(self._saveTask);self._saveTask=nil end
        self._saveGeneration+=1;self._dirty=true
    end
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
    if self._saveTask then task.cancel(self._saveTask);self._saveTask=nil end
    self.UI.OnPreferencesChanged=nil
    for _,c in ipairs(self._cards) do c:Destroy() end
    table.clear(self._cards)
end
return PresetPanel
end)

registry:Register("PreviewLifecycle",{"UIFoundation","VisualPages","PresetPanel"},function(import)
-- STEP 8.8: rebuild only owned UI. Engine and storage stay alive.
local Foundation=import("UIFoundation")
local Pages=import("VisualPages")
local Panel=import("PresetPanel")
local Lifecycle={}
Lifecycle.__index=Lifecycle
function Lifecycle.new(player,engine,store)
    return setmetatable({Player=player,Engine=engine,Store=store,_alive=true,_connections={},_history={}},Lifecycle)
end
local function dispose(object,errors)
    if not object then return end
    local ok,err=pcall(function() object:Destroy() end)
    if not ok then table.insert(errors,tostring(err)) end
end
function Lifecycle:_unmount()
    for _,connection in ipairs(self._connections) do connection:Disconnect() end
    table.clear(self._connections)
    local panel,pages,ui=self.Panel,self.Pages,self.UI
    self.Panel=nil;self.Pages=nil;self.UI=nil
    local errors={}
    dispose(panel,errors);dispose(pages,errors);dispose(ui,errors)
    if #errors>0 then
        self._cleanupFailure=table.concat(errors," | ")
        error(self._cleanupFailure,0)
    end
    if self._cleanupFailure then error(self._cleanupFailure,0) end
end
function Lifecycle:Mount(state)
    if not self._alive or self.UI or self._cleanupFailure then return false end
    local parent=self.Player:FindFirstChildOfClass("PlayerGui")
    if not parent then return false end
    local ok,err=pcall(function()
        local prefs=state and table.clone(state.preferences) or self.Store:Get("ui")
        -- Rebuild is not a new session. Preserve current appearance even
        -- when Remember Theme or Remember Window is disabled.
        if state then prefs.rememberTheme=true;prefs.rememberWindow=true end
        self.UI=Foundation.new(parent,prefs,function(value) self.UI=value end)
        if state then
            self.UI:RestoreUIState(state)
            self.UI:SetThemePreference("rememberTheme",state.preferences.rememberTheme,false)
            self.UI:SetThemePreference("rememberWindow",state.preferences.rememberWindow,false)
        end
        self.Pages=Pages.new(self.UI,self.Engine,true,function(value) self.Pages=value end)
        self.Panel=Panel.new(self.UI,self.Engine,self.Store,function(value) self.Panel=value end)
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
    if not ok then
        local cleaned,cleanupError=pcall(function() self:_unmount() end)
        warn("[WVS mount] "..tostring(err))
        if not cleaned then error("Mount rollback incomplete: "..tostring(cleanupError),0) end
        return false
    end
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
        local cleaned,err=pcall(function() self:_unmount() end)
        if not cleaned then
            self._pending=false
            warn("[WVS] UI recovery stopped: "..tostring(err))
            return
        end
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
        local mounted,result=pcall(function() return self:Mount(state) end)
        if not mounted or not result then warn("[WVS] UI rebuild failed; restart the Studio preview: "..tostring(result)) end
    end)
end
function Lifecycle:Destroy()
    if not self._alive then return end
    self._alive=false
    self:_unmount()
end
return Lifecycle
end)

registry:Seal()

local Bootstrap=(function()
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
    -- A.6 read-only diagnostics. No additional connections, loops or visual effects.
    function handle:GetStartupDiagnostics()
        local ui=life and life.UI
        local camera=workspace.CurrentCamera
        local counts=engine and engine:GetDiagnostics() or {}
        return {
            state=state.Value, owned=marker.Parent==player and reference.Value==owner,
            guiMounted=ui~=nil and ui.Gui~=nil and ui.Gui:IsDescendantOf(player),
            persistenceRequested=owner:GetAttribute("EnablePersistence")==true,
            presets=store and store:Status("presets") or "Unavailable",
            uiPreferences=store and store:Status("ui") or "Unavailable",
            enabled=engine and engine:Get("enabled")==true or false,
            quality=engine and engine:Get("quality") or "Unavailable",
            layers=counts.layers or 0, characters=counts.characters or 0,
            scanning=counts.scanning==true,
            viewport=camera and tostring(camera.ViewportSize) or "Unavailable",
        }
    end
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
end)()

-- A.6: native Studio alpha entry, diagnostic observations only.
local build="2.0.0-standalone-alpha.1"
local source="1eba57b1e24ebf9638a65aef2b944169d813ace6"
print("[WVS alpha] "..build.." | A.5 source "..source)
local ok,controller,reason=pcall(Bootstrap.Start,script,registry)
if not ok then
    warn("[WVS alpha] STARTUP ERROR: "..tostring(controller))
elseif not controller then
    warn("[WVS alpha] STARTUP NOT COMPLETED: "..tostring(reason))
elseif script:GetAttribute("EnableDiagnostics")~=false then
    local observed,info=pcall(function() return controller:GetStartupDiagnostics() end)
    if observed then
        print("[WVS alpha] OBSERVATION state="..tostring(info.state).." owned="..tostring(info.owned).." gui="..tostring(info.guiMounted))
        print("[WVS alpha] STORAGE requested="..tostring(info.persistenceRequested).." presets="..tostring(info.presets).." ui="..tostring(info.uiPreferences))
        print("[WVS alpha] ENGINE enabled="..tostring(info.enabled).." quality="..tostring(info.quality).." layers="..tostring(info.layers).." characters="..tostring(info.characters).." scanning="..tostring(info.scanning).." viewport="..tostring(info.viewport))
        if info.state~="Running" or not info.owned or not info.guiMounted or info.enabled or info.quality~="Off" then
            warn("[WVS alpha] Unexpected startup observation; inspect Output and stop preview")
        end
        print("[WVS alpha] Startup observations only; no regression tests executed by diagnostics.")
    else
        warn("[WVS alpha] Diagnostic read failed: "..tostring(info))
    end
end
