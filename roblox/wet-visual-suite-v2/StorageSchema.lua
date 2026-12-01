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
