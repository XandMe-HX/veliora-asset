--!nocheck
-- Wet Visual Suite 2.0 STEP 8.5: native, Studio-only client preview.
-- Derived from v1.7 blob 98aaa50bbe600d7c4f9b36228cdc2e5fd199cf66.
-- Install only in a place you control. No external execution or file APIs.
local RunService=game:GetService("RunService")
local Players=game:GetService("Players")
local Workspace=game:GetService("Workspace")
local Lighting=game:GetService("Lighting")
local Engine={}
function Engine.new()
assert(RunService:IsStudio() and RunService:IsClient(),"Studio client preview only")
local LocalPlayer=assert(Players.LocalPlayer,"LocalPlayer unavailable")
local Suite={Alive=true}
Suite.Alive=true
local connections={}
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
    local folder=game:GetService("ReplicatedStorage"):FindFirstChild("WVSStorage")
    local schema=folder and folder:FindFirstChild("StorageSchema")
    if not schema then return false end
    local validated=require(schema).Visual(data,false)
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
return Engine
