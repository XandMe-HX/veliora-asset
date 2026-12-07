--!nocheck
-- XandMe Wet Visual Suite v1.8 | Adaptive Realism
-- Self-contained client Luau. Native Roblox effects, not SSR or neural upscaling.
-- Install as a LocalScript in StarterPlayerScripts in owned games, or run client-side.
-- Cleanup from old sessions is not possible if old scripts never exposed shutdown.

local Players=game:GetService("Players")
local Workspace=game:GetService("Workspace")
local Lighting=game:GetService("Lighting")
local UIS=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local HttpService=game:GetService("HttpService")
local LocalPlayer=Players.LocalPlayer
if not LocalPlayer then return end

local previous=rawget(_G,"XandMeWetVisualSuite")
if type(previous)=="table" and type(previous.Destroy)=="function" then
    pcall(function() previous:Destroy() end)
end

local Suite={}
_G.XandMeWetVisualSuite=Suite
Suite.Alive=true
local connections={}
local partOriginals=setmetatable({},{__mode="k"})
local trackedCharacters=setmetatable({},{__mode="k"})
local layers={}
local ownedEffects={}
local lightingOriginal={}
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
    adaptiveGrade=true,adaptiveStrength=.75,smartMaterials=true,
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
    quality="Adaptive Realism",mode="Auto",menuOpen=false,selectedTab="looks",
}
Suite.Settings=S
local status="Siap"

-- Preset quality data. They adjust only existing, client-side visual settings.
local QUALITY_ORDER={"Adaptive Realism","Balanced","Ultra","High Ultra","Max","Off"}
local QUALITY_PRESETS={
    ["Adaptive Realism"]={adaptiveGrade=true,adaptiveStrength=.75,smartMaterials=true,
        charReflectance=.28,charAccessoryBoost=.08,charGlossBias=.18,
        varnishEnabled=true,applyToFloors=true,applyToWalls=false,applyToNamedObjects=false,
        overlayReflectance=.045,overlayTransparency=.94,overlayDarkness=.025,overlayExpand=.015,
        maxLayers=350,brightness=1.85,envSpecular=.85,envDiffuse=.90,
        exposure=.02,shadowSoftness=.38,shadowLift=.58,highlightProtection=.75,
        bloomIntensity=.075,bloomSize=19,bloomThreshold=1.45,
        contrast=.10,saturation=.055,ccBrightness=0,highlightSoftness=.70,
        shadowDetail=.62,shadowTone=.36,specularRetention=.70,
        dofEnabled=false,atmosphereDensity=.19,atmosphereHaze=.65,
        atmosphereGlare=.035,sunRaysIntensity=.22,sunlightGlow=.12},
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
for key,value in pairs(QUALITY_PRESETS["Adaptive Realism"]) do S[key]=value end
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
    "adaptiveGrade","adaptiveStrength","smartMaterials",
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
    adaptiveStrength={0,1},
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
local FILE_PATH="XandMe_WetVisualSuite_Presets_v1.json"
local savedSlots={}
local selectedSlot=1
local selectedName="Preset Saya"
-- Xeno versions expose either global file functions or Xeno.readfile/writefile.
-- Optional API: every filesystem operation is protected by pcall.
local xenoApi=if type(Xeno)=="table" then Xeno else nil
local fileRead=if type(readfile)=="function" then readfile
    elseif xenoApi and type(xenoApi.readfile)=="function" then xenoApi.readfile
    else nil
local fileWrite=if type(writefile)=="function" then writefile
    elseif xenoApi and type(xenoApi.writefile)=="function" then xenoApi.writefile
    else nil
local diskSaveAvailable=fileRead~=nil and fileWrite~=nil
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
local function importSaved(container)
    if type(container)~="table" then return end
    local src=container.slots
    if type(src)=="table" then
        for i=1,3 do
            local slot=src[tostring(i)]
            if type(slot)=="table" and type(slot.data)=="table" then
                local name=if type(slot.name)=="string" then slot.name else "Preset "..i
                -- v1/v2 saves encoded the sun-ray strength on a 0-.25 scale.
                -- Preserve their visible look on the expanded 0..1 control.
                if (tonumber(container.version) or 1)<3
                    and type(slot.data.sunRaysIntensity)=="number" then
                    slot.data.sunRaysIntensity=math.clamp(
                        slot.data.sunRaysIntensity*5.1,0,1)
                end
                savedSlots[tostring(i)]={name=string.sub(name,1,32),data=slot.data}
            end
        end
    end
    local current=tonumber(container.selectedSlot)
    if current then selectedSlot=math.clamp(math.floor(current),1,3)end
    if container.autoLoad~=false then
        local active=savedSlots[tostring(selectedSlot)]
        if active then applySnapshot(active.data);selectedName=active.name end
    end
end
local dataRead=false
if diskSaveAvailable then
    local ok,content=pcall(fileRead,FILE_PATH)
    if ok and type(content)=="string" then
        local good,decoded=pcall(function()return HttpService:JSONDecode(content)end)
        if good then importSaved(decoded);dataRead=true end
    end
end
if not dataRead then
    importSaved(rawget(_G,"XandMeWetVisualSuiteSaved"))
end
local function saveContainer()
    local out={version=3,slots=savedSlots,selectedSlot=selectedSlot,autoLoad=true}
    _G.XandMeWetVisualSuiteSaved=out
    if diskSaveAvailable then
        local ok,encoded=pcall(function()return HttpService:JSONEncode(out)end)
        if ok then
            local written,response=pcall(fileWrite,FILE_PATH,encoded)
            if written and response~=false then return true end
        end
    end
    return false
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

saveProps(Lighting,{"ClockTime","Brightness","EnvironmentDiffuseScale","EnvironmentSpecularScale",
    "ExposureCompensation","GlobalShadows","ShadowSoftness",
    "Ambient","OutdoorAmbient","ColorShift_Top","ColorShift_Bottom"},lightingOriginal)
local Terrain=Workspace.Terrain
saveProps(Terrain,{"WaterReflectance","WaterTransparency",
    "WaterWaveSize","WaterWaveSpeed"},terrainOriginal)

local function restoreProps(obj,record)
    for key,value in pairs(record)do safeSet(obj,key,value)end
end
local function getEffect(className,name)
    local found=Lighting:FindFirstChild(name)
    if found and found.ClassName==className then return found end
    if found then found:Destroy() end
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
-- Time-adaptive heuristic grading, not image analysis or neural rendering.
-- Only the suite's own ColorCorrectionEffect is updated periodically.
local function applyAdaptiveGrade(color,profile,alpha)
    local protection=clamp(S.highlightProtection,0,1)
    local tone=clamp(S.shadowTone,0,1)
    local brightness=clamp(S.ccBrightness-.008*protection+.035*tone,-.1,.1)
    local contrast=clamp(S.contrast+profile.contrast-.18*S.shadowDetail-.10*tone,-.07,.4)
    local saturation=clamp(S.saturation+profile.saturation,0,.4)
    local tint=profile.tint
    if S.adaptiveGrade then
        local strength=clamp(S.adaptiveStrength,0,1)
        local clock=Lighting.ClockTime
        local daylight=clamp(math.sin((clock-6)*math.pi/12),0,1)
        local dusk=1-daylight
        brightness=clamp(brightness+strength*(.032*dusk-.018*daylight),-.1,.1)
        contrast=clamp(contrast+strength*(.025*daylight-.025*dusk),-.07,.4)
        saturation=clamp(saturation-strength*(.035+.025*dusk),-.1,.4)
        local neutral=Color3.fromRGB(255,252,249):Lerp(Color3.fromRGB(240,246,255),dusk)
        tint=tint:Lerp(neutral,strength*.55)
    end
    color.Brightness=color.Brightness+(brightness-color.Brightness)*alpha
    color.Contrast=color.Contrast+(contrast-color.Contrast)*alpha
    color.Saturation=color.Saturation+(saturation-color.Saturation)*alpha
    color.TintColor=color.TintColor:Lerp(tint,alpha)
end
local function applyLighting()
    if not Suite.Alive or not S.enabled or not S.lightingEnabled then return end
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
    applyAdaptiveGrade(color,profile,1)

    -- Optional photographic depth of field. Never disable another
    -- effect authored by the experience or stack on an active external DOF.
    local focus=Lighting:FindFirstChild("XWM_DOF")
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
    elseif at and at~=oldAtmosphere and at.Name~="XWM_Atmosphere" then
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
    elseif rays.Name~="XWM_SunRays" and rays~=previousSunRays then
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
end

local function characterAncestor(part)
    local p=part.Parent
    while p and p~=Workspace do
        if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then return p end
        p=p.Parent
    end
    return nil
end
-- Avatar appearance protection: only standard body parts and verified
-- body-mounted accessories may receive gloss. Unknown/custom parts fail closed.
local function glossTarget(part,model)
    if part.Parent==model then
        local n=part.Name
        if n=="Torso" or n=="UpperTorso" or n=="LowerTorso"
            or n=="Left Arm" or n=="Right Arm" or n=="Left Leg" or n=="Right Leg"
            or n=="LeftUpperArm" or n=="RightUpperArm"
            or n=="LeftLowerArm" or n=="RightLowerArm"
            or n=="LeftHand" or n=="RightHand"
            or n=="LeftUpperLeg" or n=="RightUpperLeg"
            or n=="LeftLowerLeg" or n=="RightLowerLeg"
            or n=="LeftFoot" or n=="RightFoot" then
            return "body"
        end
        return nil
    end
    local accessory=part.Parent
    if not accessory or not accessory:IsA("Accessory")
        or accessory.Parent~=model or part.Name~="Handle" then return nil end
    -- Never coat hair, hats, face items, eyebrows, eyelashes or unknown items.
    local kind=accessory.AccessoryType.Name
    if kind~="Back" and kind~="Front" and kind~="Waist"
        and kind~="Shoulder" and kind~="Neck" then return nil end
    -- AccessoryType alone is not trustworthy for custom or late-loaded assets.
    local weld=part:FindFirstChild("AccessoryWeld")
    if not weld or not (weld:IsA("JointInstance") or weld:IsA("WeldConstraint")) then
        return nil
    end
    local other=if weld.Part0==part then weld.Part1
        elseif weld.Part1==part then weld.Part0 else nil
    if not other or other.Parent~=model or glossTarget(other,model)~="body" then
        return nil
    end
    return "accessory"
end
local function applyCharacterPart(part,model)
    if not Suite.Alive or not S.enabled or not S.charEnabled then return end
    local target=glossTarget(part,model)
    if target==nil or (target=="accessory" and not S.shinyAccessories) then
        local original=partOriginals[part]
        if original then
            safeSet(part,"Material",original.Material)
            safeSet(part,"Reflectance",original.Reflectance)
            partOriginals[part]=nil
        end
        return
    end
    rememberPart(part)
    local original=partOriginals[part]
    -- Nonlinear slider: left stays subtle, right produces strong glossy.
    local raw=clamp(S.charReflectance,0,1)
    local result=1-(1-raw)^1.6
    -- Extra coating bias, monotonic with exact 0 and 1 endpoints.
    -- This does not measure ambient light or create reflections in total darkness.
    result=clamp(result+result*(1-result)*clamp(S.charGlossBias,0,1),0,1)
    if target=="accessory" then
        result=clamp(result*(1+S.charAccessoryBoost),0,1)
    end
    if S.smartMaterials then
        -- Never replace authored material, textures or PBR maps in realism mode.
        local material=original.Material.Name
        local cap=.12
        if material=="Fabric" or material=="Leather" then cap=.025
        elseif material=="Metal" or material=="DiamondPlate" then cap=.32
        elseif material=="Glass" or material=="ForceField" or material=="Neon" then cap=0 end
        if part:FindFirstChildOfClass("SurfaceAppearance") or part:FindFirstChildOfClass("WrapLayer")
            or part.MaterialVariant~="" then cap=0 end
        if target=="body" and (model:FindFirstChildOfClass("Shirt") or model:FindFirstChildOfClass("Pants")) then
            cap=math.min(cap,.055)
        end
        if target=="accessory" then cap=math.min(cap,.12) end
        safeSet(part,"Material",original.Material)
        safeSet(part,"Reflectance",math.max(original.Reflectance,math.min(result,cap)))
    else
        safeSet(part,"Material",S.charMaterial)
        safeSet(part,"Reflectance",result)
    end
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
    if S.smartMaterials then
        local material=part.Material.Name
        if part.MaterialVariant~="" or material=="Fabric" or material=="Grass"
            or material=="LeafyGrass" or material=="Wood" or material=="WoodPlanks"
            or material=="Glass" or material=="Neon" or material=="ForceField"
            or material=="Sand" or material=="Ground" or material=="Snow" then return false end
        if not (material=="Asphalt" or material=="Concrete" or material=="Pavement"
            or material=="Cobblestone" or material=="Slate" or material=="Rock"
            or material=="Brick" or material=="Marble" or material=="Granite"
            or material=="Metal" or material=="DiamondPlate") then return false end
    end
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
local function scanWet()
    if scanRunning or not Suite.Alive then return end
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
end
local function fullApply()
    S.enabled=true
    applyLighting()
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
    if name=="Auto" and old~="Auto" then
        safeSet(Lighting,"ClockTime",lightingOriginal.ClockTime)
    end
    if S.enabled and S.lightingEnabled then applyLighting() end
    status="Mode "..name
end
local function loadSelectedSlot()
    local slot=savedSlots[tostring(selectedSlot)]
    if not slot then status="Slot "..selectedSlot.." masih kosong";return end
    applySnapshot(slot.data)
    selectedName=slot.name
    clearLayers()
    restoreParts()
    restoreLighting()
    if S.enabled then fullApply()
    else status="Preset dimuat dalam keadaan Off" end
    status="Loaded: "..slot.name
    saveContainer()
end
local function restoreAll()
    S.enabled=false
    clearLayers()
    restoreCharacterOnly()
    restoreLighting()
    status="Nilai awal dipulihkan"
end

local gui=Instance.new("ScreenGui")
gui.Name="XandMeWetVisualSuite"
gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset=false
gui.Parent=LocalPlayer:WaitForChild("PlayerGui")

local function make(class,parent,props)
    local x=Instance.new(class)
    for k,v in pairs(props or {})do x[k]=v end
    x.Parent=parent
    return x
end
local function corner(obj,r)
    make("UICorner",obj,{CornerRadius=UDim.new(0,r)})
end
local dark=Color3.fromRGB(30,30,30)
local muted=Color3.fromRGB(45,45,45)
local blue=Color3.fromRGB(0,120,212)
local fg=Color3.fromRGB(241,242,247)
local sub=Color3.fromRGB(172,177,187)
local main=make("Frame",gui,{
    Name="Main",Size=UDim2.fromOffset(820,540),
    AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
    BackgroundColor3=dark,BackgroundTransparency=.035,
    BorderSizePixel=0,Visible=false
})
corner(main,8)
make("UIStroke",main,{Color=Color3.fromRGB(100,105,113),Transparency=.55,Thickness=1})
local scale=make("UIScale",main,{Scale=1})
local sidebar=make("Frame",main,{
    Size=UDim2.new(0,190,1,0),BackgroundColor3=Color3.fromRGB(24,24,24),
    BackgroundTransparency=.08,BorderSizePixel=0
})
corner(sidebar,8)
local brand=make("TextLabel",sidebar,{
    Size=UDim2.fromOffset(172,30),Position=UDim2.fromOffset(14,14),
    BackgroundTransparency=1,Text="WET VISUAL SUITE",
    TextColor3=fg,Font=Enum.Font.GothamBold,TextSize=15,
    TextXAlignment=Enum.TextXAlignment.Left
})
local versionLabel=make("TextLabel",sidebar,{
    Size=UDim2.fromOffset(172,20),Position=UDim2.fromOffset(14,45),
    BackgroundTransparency=1,Text="VISUAL ENGINE  /  v1.8",
    TextColor3=sub,Font=Enum.Font.Gotham,TextSize=11,
    TextXAlignment=Enum.TextXAlignment.Left
})
local nav=make("Frame",sidebar,{
    Position=UDim2.fromOffset(12,80),Size=UDim2.new(1,-24,0,350),
    BackgroundTransparency=1
})
local navLayout=make("UIGridLayout",nav,{CellSize=UDim2.new(1,0,0,42),CellPadding=UDim2.fromOffset(6,5),SortOrder=Enum.SortOrder.LayoutOrder})
local content=make("Frame",main,{
    Position=UDim2.fromOffset(190,0),Size=UDim2.new(1,-190,1,0),
    BackgroundTransparency=1
})
local topbar=make("TextButton",content,{
    Size=UDim2.new(1,0,0,55),BackgroundTransparency=1,Text="",
    AutoButtonColor=false
})
local title=make("TextLabel",topbar,{
    Position=UDim2.fromOffset(18,13),Size=UDim2.new(1,-78,0,29),
    BackgroundTransparency=1,Text="Characters",TextSize=21,
    Font=Enum.Font.GothamBold,TextColor3=fg,
    TextXAlignment=Enum.TextXAlignment.Left
})
local closeButton=make("TextButton",topbar,{
    Size=UDim2.fromOffset(34,32),AnchorPoint=Vector2.new(1,0),
    Position=UDim2.new(1,-14,0,12),Text="×",TextSize=23,
    BackgroundColor3=Color3.fromRGB(53,53,53),BackgroundTransparency=.25,
    TextColor3=fg,Font=Enum.Font.GothamMedium,AutoButtonColor=true
})
corner(closeButton,6)
track(closeButton.Activated:Connect(function()
    S.menuOpen=false
    main.Visible=false
end))
local statusLabel=make("TextLabel",content,{
    Size=UDim2.new(1,-36,0,20),
    Position=UDim2.new(0,18,1,-26),
    BackgroundTransparency=1,Text=status,
    TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.Gotham,TextSize=12,TextColor3=sub,TextTruncate=Enum.TextTruncate.AtEnd
})
local pages={}
local navButtons={}
local names={
    {"looks","Visual Modes"},
    {"characters","Characters"},
    {"varnish","Wet Overlay"},
    {"lighting","Lighting"},
    {"fog","Fog & Rays"},
    {"presets","My Presets"},
    {"system","System"}
}
local navMarkers={}
for index,item in ipairs(names)do
    local key,label=item[1],item[2]
    local btn=make("TextButton",nav,{
        Size=UDim2.new(1,0,0,42),BackgroundColor3=muted,
        BackgroundTransparency=1,Text=label,LayoutOrder=index,
        Font=Enum.Font.GothamMedium,TextSize=13,
        TextColor3=fg,AutoButtonColor=false
    })
    corner(btn,6)
    navButtons[key]=btn
    local marker=make("Frame",btn,{Size=UDim2.fromOffset(3,18),
        Position=UDim2.new(0,4,.5,-9),BackgroundColor3=blue,BorderSizePixel=0,Visible=false})
    corner(marker,2);navMarkers[key]=marker
    track(btn.MouseEnter:Connect(function()
        if S.selectedTab~=key then btn.BackgroundTransparency=.60 end
    end))
    track(btn.MouseLeave:Connect(function()
        if S.selectedTab~=key then btn.BackgroundTransparency=1 end
    end))
    local page=make("ScrollingFrame",content,{
        Name=key,Position=UDim2.fromOffset(18,61),
        Size=UDim2.new(1,-36,1,-102),
        CanvasSize=UDim2.fromOffset(0,0),
        AutomaticCanvasSize=Enum.AutomaticSize.Y,
        ScrollBarThickness=4,ScrollBarImageColor3=blue,
        BackgroundTransparency=1,BorderSizePixel=0,Visible=false
    })
    make("UIPadding",page,{PaddingTop=UDim.new(0,4),
        PaddingBottom=UDim.new(0,9),PaddingRight=UDim.new(0,7)})
    make("UIListLayout",page,{Padding=UDim.new(0,9)})
    pages[key]=page
end
local function showTab(name)
    S.selectedTab=name
    for key,page in pairs(pages) do
        local selected=key==name
        page.Visible=selected
        local button=navButtons[key]
        TweenService:Create(button,TweenInfo.new(.13),{
            BackgroundColor3=muted,
            BackgroundTransparency=if selected then .05 else 1
        }):Play()
        navMarkers[key].Visible=selected
        button.TextColor3=if selected then fg else sub
    end
    for _,item in ipairs(names)do
        if item[1]==name then title.Text=item[2]break end
    end
end
for key,btn in pairs(navButtons)do
    track(btn.Activated:Connect(function()showTab(key)end))
end
local function section(page,label)
    local box=make("Frame",page,{
        Size=UDim2.new(1,-5,0,0),AutomaticSize=Enum.AutomaticSize.Y,
        BackgroundColor3=muted,BackgroundTransparency=.35,
        BorderSizePixel=0
    })
    corner(box,7)
    make("UIStroke",box,{Color=Color3.fromRGB(85,90,99),Transparency=.6,Thickness=1})
    make("UIPadding",box,{PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14)})
    make("UIListLayout",box,{Padding=UDim.new(0,9),SortOrder=Enum.SortOrder.LayoutOrder})
    local header=make("TextLabel",box,{
        LayoutOrder=1,Size=UDim2.new(1,0,0,24),
        BackgroundTransparency=1,Text=label,
        Font=Enum.Font.GothamBold,TextSize=13,TextColor3=fg,
        TextXAlignment=Enum.TextXAlignment.Left
    })
    local holder=make("Frame",box,{
        LayoutOrder=2,
        Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
        BackgroundTransparency=1
    })
    make("UIListLayout",holder,{Padding=UDim.new(0,9)})
    return holder
end
local redraw={}
local activeSlider=nil
local function syncControls()
    for _,func in ipairs(redraw)do func()end
    statusLabel.Text=string.format("%s  |  %s · %s",status,S.quality,S.mode)
end
local function changed(kind)
    if kind=="materials" or kind=="char" or kind=="wet" or kind=="wetValues" or kind=="lighting" or kind=="fog" then
        S.quality="Custom"
    end
    if kind=="materials" then
        if S.enabled and S.charEnabled then refreshKnownCharacters() else restoreCharacterOnly() end
        refreshLayers();task.spawn(scanWet)
    elseif kind=="char" then
        if S.enabled and S.charEnabled then refreshKnownCharacters()
        else restoreCharacterOnly() end
    elseif kind=="wet" then
        if not S.varnishEnabled then clearLayers()
        else refreshLayers();task.spawn(scanWet)end
    elseif kind=="wetValues" then
        refreshLayers()
    elseif kind=="lighting" or kind=="fog" then
        if S.enabled and S.lightingEnabled then applyLighting()
        else restoreLighting() end
    end
    syncControls()
end
local function rowButton(holder,label,callback,tint)
    local btn=make("TextButton",holder,{
        Size=UDim2.new(1,0,0,35),BackgroundColor3=tint or blue,
        Text=label,Font=Enum.Font.GothamMedium,TextSize=13,
        TextColor3=fg,BorderSizePixel=0,AutoButtonColor=false
    })
    corner(btn,6)
    track(btn.Activated:Connect(callback))
    track(btn.MouseEnter:Connect(function()
        TweenService:Create(btn,TweenInfo.new(.12),{BackgroundTransparency=.15}):Play()
    end))
    track(btn.MouseLeave:Connect(function()
        TweenService:Create(btn,TweenInfo.new(.12),{BackgroundTransparency=0}):Play()
    end))
    return btn
end
local function toggle(holder,label,key,kind)
    local row=make("Frame",holder,{Size=UDim2.new(1,0,0,30),BackgroundTransparency=1})
    make("TextLabel",row,{
        Size=UDim2.new(1,-70,1,0),Text=label,
        BackgroundTransparency=1,TextColor3=fg,
        Font=Enum.Font.Gotham,TextSize=13,
        TextXAlignment=Enum.TextXAlignment.Left
    })
    local btn=make("TextButton",row,{
        Size=UDim2.fromOffset(50,25),AnchorPoint=Vector2.new(1,.5),
        Position=UDim2.fromScale(1,.5),Text="",AutoButtonColor=false
    })
    corner(btn,13)
    local knob=make("Frame",btn,{
        Size=UDim2.fromOffset(19,19),
        BackgroundColor3=Color3.new(1,1,1),
        BorderSizePixel=0
    })
    corner(knob,10)
    local function draw()
        local on=S[key]
        btn.BackgroundColor3=if on then blue else Color3.fromRGB(85,85,85)
        knob.Position=if on then UDim2.fromOffset(28,3) else UDim2.fromOffset(3,3)
    end
    redraw[#redraw+1]=draw
    track(btn.Activated:Connect(function()
        S[key]=not S[key]
        if key=="enabled" then
            if S.enabled then
                S.quality="Custom"
                fullApply()
            else
                S.quality="Off"
                restoreAll()
            end
        else changed(kind)end
        syncControls()
    end))
    draw()
end
local function slider(holder,label,key,minValue,maxValue,kind)
    local row=make("Frame",holder,{Size=UDim2.new(1,0,0,57),BackgroundTransparency=1})
    make("TextLabel",row,{
        Size=UDim2.new(1,-94,0,19),Text=label,
        BackgroundTransparency=1,TextColor3=fg,
        Font=Enum.Font.Gotham,TextSize=13,
        TextXAlignment=Enum.TextXAlignment.Left
    })
    local numeric=make("TextBox",row,{
        Size=UDim2.fromOffset(76,25),AnchorPoint=Vector2.new(1,0),
        Position=UDim2.fromScale(1,0),Text="",ClearTextOnFocus=false,
        BackgroundColor3=Color3.fromRGB(27,27,29),BackgroundTransparency=.05,
        TextColor3=fg,Font=Enum.Font.GothamMedium,TextSize=12,
        TextXAlignment=Enum.TextXAlignment.Center
    })
    corner(numeric,5)
    make("UIStroke",numeric,{Thickness=1,Color=Color3.fromRGB(85,85,90),Transparency=.4})
    local trackFrame=make("Frame",row,{
        Position=UDim2.fromOffset(7,33),Size=UDim2.new(1,-14,0,7),
        BackgroundColor3=Color3.fromRGB(78,81,89),BorderSizePixel=0
    })
    corner(trackFrame,4)
    local fill=make("Frame",trackFrame,{
        BackgroundColor3=blue,BorderSizePixel=0,
        Size=UDim2.fromScale(0,1)
    })
    corner(fill,4)
    local knob=make("Frame",trackFrame,{
        AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(0,.5),
        Size=UDim2.fromOffset(15,15),BackgroundColor3=fg,BorderSizePixel=0
    })
    corner(knob,8)
    local hit=make("TextButton",trackFrame,{
        Size=UDim2.new(1,22,0,30),Position=UDim2.fromOffset(-11,-12),
        BackgroundTransparency=1,Text="",Selectable=true
    })
    local function draw()
        local val=S[key]
        local alpha=clamp((val-minValue)/(maxValue-minValue),0,1)
        fill.Size=UDim2.fromScale(alpha,1)
        knob.Position=UDim2.fromScale(alpha,.5)
        if not numeric:IsFocused() then numeric.Text=string.format("%.3f",val) end
    end
    redraw[#redraw+1]=draw
    local function setX(x)
        local width=trackFrame.AbsoluteSize.X
        if width<=0 then return end
        local alpha=clamp((x-trackFrame.AbsolutePosition.X)/width,0,1)
        S[key]=minValue+(maxValue-minValue)*alpha
        draw()
        changed(kind)
    end
    track(numeric.FocusLost:Connect(function()
        local value=tonumber(numeric.Text)
        if value and value==value and math.abs(value)<math.huge then
            S[key]=clamp(value,minValue,maxValue)
            changed(kind)
        end
        numeric.Text=string.format("%.3f",S[key])
        draw()
    end))
    track(hit.InputBegan:Connect(function(input)
        if activeSlider then return end
        local typ=input.UserInputType
        if typ==Enum.UserInputType.Touch or typ==Enum.UserInputType.MouseButton1 then
            activeSlider={input=input,touch=typ==Enum.UserInputType.Touch,
                callback=setX,page=pages[S.selectedTab]}
            if activeSlider.page then activeSlider.page.ScrollingEnabled=false end
            setX(input.Position.X)
        end
    end))
    draw()
end

local function optionGrid(holder,values,field,callback,columns)
    local rows=math.ceil(#values/columns)
    local frame=make("Frame",holder,{
        Size=UDim2.new(1,0,0,rows*40),
        BackgroundTransparency=1
    })
    make("UIGridLayout",frame,{
        CellSize=UDim2.new(1/columns,-7,0,34),
        CellPadding=UDim2.fromOffset(7,6),
        SortOrder=Enum.SortOrder.LayoutOrder
    })
    for index,label in ipairs(values)do
        local btn=make("TextButton",frame,{
            Size=UDim2.new(1/columns,-7,0,34),
            BackgroundColor3=muted,
            Text=label,TextColor3=fg,
            Font=Enum.Font.GothamMedium,TextSize=12,
            LayoutOrder=index,AutoButtonColor=false
        })
        corner(btn,6)
        local function draw()
            local on=S[field]==label
            btn.BackgroundColor3=if on then blue else muted
            btn.BackgroundTransparency=if on then 0 else .28
        end
        redraw[#redraw+1]=draw
        track(btn.Activated:Connect(function()
            callback(label)
            syncControls()
        end))
        draw()
    end
end
local looks=section(pages.looks,"GRAPHICS QUALITY")
optionGrid(looks,QUALITY_ORDER,"quality",applyQuality,2)
local timeOptions=section(pages.looks,"TIME & CINEMATIC MODES")
optionGrid(timeOptions,MODE_ORDER,"mode",applyMode,3)

local a=section(pages.characters,"CHARACTER GLOSS")
toggle(a,"Aktifkan player dan NPC","charEnabled","char")
toggle(a,"Smart Materials (material asli)","smartMaterials","materials")
toggle(a,"Aksesori tubuh ikut mengilap","shinyAccessories","char")
slider(a,"Character Gloss","charReflectance",0,1,"char")
slider(a,"Gloss Boost","charGlossBias",0,1,"char")
slider(a,"Accessory Boost","charAccessoryBoost",0,.6,"char")
slider(a,"Specular Retention (global)","specularRetention",0,1,"lighting")
rowButton(a,"Gloss Boost • Strong",function()
    S.charGlossBias=.85
    S.specularRetention=1
    changed("char")
    changed("lighting")
    status="Gloss boost aktif";syncControls()
end,Color3.fromRGB(60,88,124))
rowButton(a,"Material SmoothPlastic",function()
    S.charMaterial=Enum.Material.SmoothPlastic
    S.smartMaterials=false
    changed("materials")
end)
rowButton(a,"Material Plastic",function()
    S.charMaterial=Enum.Material.Plastic
    S.smartMaterials=false
    changed("materials")
end,Color3.fromRGB(60,88,124))
rowButton(a,"Terapkan ke seluruh karakter",function()
    scanCharacters();status="Karakter diperbarui";syncControls()
end,Color3.fromRGB(60,88,124))

local b=section(pages.varnish,"WET OVERLAY / NATIVE GLOSS")
toggle(b,"Aktifkan lapisan basah","varnishEnabled","wet")
toggle(b,"Lantai dan jalan","applyToFloors","wet")
toggle(b,"Dinding dan bangunan","applyToWalls","wet")
toggle(b,"Deteksi berdasarkan nama","applyToNamedObjects","wet")
slider(b,"Reflectance overlay","overlayReflectance",0,.4,"wetValues")
slider(b,"Transparansi overlay","overlayTransparency",.55,.98,"wetValues")
slider(b,"Darkness overlay","overlayDarkness",0,.35,"wetValues")
slider(b,"Ketebalan overlay","overlayExpand",.01,.12,"wetValues")
rowButton(b,"Terapkan Wet Map",function()
    refreshLayers();task.spawn(scanWet)
    status="Memproses lapisan basah";syncControls()
end)
rowButton(b,"Bersihkan lapisan basah",function()
    clearLayers();status="Lapisan dibersihkan";syncControls()
end,Color3.fromRGB(120,65,79))

local c=section(pages.lighting,"LIGHTING / POST-PROCESSING")
toggle(c,"Aktifkan pencahayaan","lightingEnabled","lighting")
toggle(c,"Adaptive Color Grading","adaptiveGrade","lighting")
slider(c,"Adaptive Strength","adaptiveStrength",0,1,"lighting")
slider(c,"Brightness","brightness",.5,4,"lighting")
slider(c,"Exposure","exposure",-.5,.5,"lighting")
slider(c,"Shadow Softness","shadowSoftness",0,1,"lighting")
slider(c,"Shadow Lift","shadowLift",0,1,"lighting")
slider(c,"Shadow Detail","shadowDetail",0,1,"lighting")
slider(c,"Cinematic Shadow Tone","shadowTone",0,1,"lighting")
rowButton(c,"Soft Cinematic Shadows",function()
    S.shadowTone=.60
    S.shadowDetail=.70
    S.contrast=.15
    S.ccBrightness=0
    changed("lighting")
    status="Soft cinematic grading";syncControls()
end,Color3.fromRGB(60,88,124))
slider(c,"Highlight Protection","highlightProtection",0,1,"lighting")
slider(c,"Highlight Softness","highlightSoftness",0,1,"lighting")
slider(c,"Environment Specular","envSpecular",0,1,"lighting")
slider(c,"Environment Diffuse","envDiffuse",0,1,"lighting")
slider(c,"Bloom","bloomIntensity",0,.4,"lighting")
slider(c,"Bloom Radius","bloomSize",0,56,"lighting")
slider(c,"Bloom Threshold","bloomThreshold",.5,2,"lighting")
slider(c,"Color Brightness","ccBrightness",-.1,.1,"lighting")
slider(c,"Contrast","contrast",0,.4,"lighting")
slider(c,"Saturation","saturation",0,.4,"lighting")
slider(c,"Terrain Water Reflection","terrainWaterReflectance",0,1,"lighting")
slider(c,"Terrain Water Clarity","terrainWaterTransparency",0,1,"lighting")
rowButton(c,"Terapkan pencahayaan",function()
    applyLighting();status="Pencahayaan diperbarui";syncControls()
end)

local focusSection=section(pages.lighting,"CAMERA / DEPTH OF FIELD")
toggle(focusSection,"Depth of Field (DOF)","dofEnabled","lighting")
slider(focusSection,"Focus Distance (studs)","dofFocusDistance",1,200,"lighting")
slider(focusSection,"In-Focus Radius (studs)","dofInFocusRadius",0,100,"lighting")
slider(focusSection,"Near Blur","dofNearIntensity",0,1,"lighting")
slider(focusSection,"Far Blur","dofFarIntensity",0,1,"lighting")
rowButton(focusSection,"Reset DOF",function()
    S.dofEnabled=false
    S.dofFocusDistance=24;S.dofInFocusRadius=20
    S.dofNearIntensity=0;S.dofFarIntensity=.12
    changed("lighting")
    status="DOF kembali ke default";syncControls()
end)
local fogSection=section(pages.fog,"CINEMATIC ATMOSPHERE")
toggle(fogSection,"Aktifkan kabut atmosfer","fogEnabled","fog")
slider(fogSection,"Fog Density","atmosphereDensity",0,.6,"fog")
slider(fogSection,"Fog Haze","atmosphereHaze",0,3.5,"fog")
slider(fogSection,"Fog Glare","atmosphereGlare",0,1,"fog")
slider(fogSection,"Fog Offset","atmosphereOffset",-.35,.65,"fog")
slider(fogSection,"Jarak kabut (perkiraan)","fogDistance",0,1,"fog")
slider(fogSection,"Fog Color Tint","fogTint",0,1,"fog")
local raySection=section(pages.fog,"SUNLIGHT SCATTERING")
toggle(raySection,"Sun Rays / God Rays","sunRaysEnabled","fog")
slider(raySection,"Light Shafts • kuat","sunRaysIntensity",0,1,"fog")
slider(raySection,"Light Shafts • lebar","sunRaysSpread",0,1,"fog")
slider(raySection,"Sunlight Glow","sunlightGlow",0,1,"fog")
rowButton(raySection,"Cinematic Fog (seimbang)",function()
    S.fogEnabled=true
    S.atmosphereDensity=.32;S.atmosphereHaze=1.50
    S.atmosphereGlare=.13;S.atmosphereOffset=.04
    S.fogDistance=.52;S.fogTint=.45
    S.sunRaysEnabled=true;S.sunRaysIntensity=.55
    S.sunRaysSpread=.89;S.sunlightGlow=.40
    S.quality="Custom"
    applyLighting();status="Cinematic Fog aktif";syncControls()
end)
rowButton(raySection,"Misty / Fog Tebal",function()
    S.fogEnabled=true
    S.atmosphereDensity=.46;S.atmosphereHaze=2.25
    S.atmosphereGlare=.12;S.atmosphereOffset=-.03
    S.fogDistance=.25;S.fogTint=.50
    S.sunRaysEnabled=true;S.sunRaysIntensity=.50
    S.sunRaysSpread=.90;S.sunlightGlow=.43
    S.quality="Custom"
    applyLighting();status="Misty Fog aktif";syncControls()
end,Color3.fromRGB(60,88,124))
rowButton(raySection,"GOD RAYS • Cinematic Strong",function()
    S.fogEnabled=true;S.sunRaysEnabled=true
    S.sunRaysIntensity=.85;S.sunRaysSpread=.95
    S.sunlightGlow=.63
    S.atmosphereDensity=.30;S.atmosphereHaze=1.45
    S.atmosphereGlare=.20;S.atmosphereOffset=.04
    S.fogDistance=.58;S.highlightProtection=.64
    S.quality="Custom"
    applyLighting();status="God Rays Cinematic aktif";syncControls()
end,Color3.fromRGB(47,91,138))
rowButton(raySection,"SUNBEAMS • Cahaya Pagi",function()
    S.fogEnabled=true;S.sunRaysEnabled=true
    S.mode="Golden Hour"
    S.sunRaysIntensity=.72;S.sunRaysSpread=.90
    S.sunlightGlow=.51
    S.atmosphereDensity=.28;S.atmosphereHaze=1.30
    S.atmosphereGlare=.22;S.highlightProtection=.67
    S.quality="Custom"
    applyLighting();status="Cahaya pagi aktif";syncControls()
end,Color3.fromRGB(47,91,138))
rowButton(raySection,"NONAKTIFKAN LIGHT SHAFTS",function()
    S.sunRaysEnabled=false
    applyLighting();status="Light Shafts nonaktif";syncControls()
end,Color3.fromRGB(116,65,77))
local note=make("TextLabel",pages.fog,{
    Size=UDim2.new(1,-16,0,52),BackgroundTransparency=1,
    TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,
    Font=Enum.Font.Gotham,TextSize=11,TextColor3=sub,
    Text="Light Shafts muncul ketika matahari terlihat atau terhalang objek dari arah kamera. Bukan volumetric beam sungguhan. Fog Distance adalah perkiraan visual."
})

local presetSection=section(pages.presets,"SAVE / LOAD PERSONAL PRESET")
local presetNameBox=make("TextBox",presetSection,{
    Size=UDim2.new(1,0,0,37),BackgroundColor3=Color3.fromRGB(38,41,47),
    Text=selectedName,PlaceholderText="Nama preset",
    ClearTextOnFocus=false,TextColor3=fg,PlaceholderColor3=sub,
    TextSize=13,Font=Enum.Font.Gotham,
    TextXAlignment=Enum.TextXAlignment.Left
})
corner(presetNameBox,6)
make("UIPadding",presetNameBox,{PaddingLeft=UDim.new(0,12),
    PaddingRight=UDim.new(0,12)})
local slotLabel=make("TextLabel",presetSection,{
    Size=UDim2.new(1,0,0,23),BackgroundTransparency=1,
    Text="",TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.Gotham,TextSize=12,TextColor3=sub
})
local slotRow=make("Frame",presetSection,{
    Size=UDim2.new(1,0,0,37),BackgroundTransparency=1
})
make("UIGridLayout",slotRow,{
    CellSize=UDim2.new(1/3,-7,0,34),
    CellPadding=UDim2.fromOffset(7,3),
    SortOrder=Enum.SortOrder.LayoutOrder
})
for i=1,3 do
    local slotNumber=i
    local slotButton=make("TextButton",slotRow,{
        Text="Slot "..i,Size=UDim2.new(1/3,-7,0,34),
        Font=Enum.Font.GothamMedium,TextSize=13,
        TextColor3=fg,BackgroundColor3=muted,
        LayoutOrder=i,AutoButtonColor=false
    })
    corner(slotButton,6)
    local function draw()
        local selected=selectedSlot==slotNumber
        slotButton.BackgroundColor3=if selected then blue else muted
        slotLabel.Text=if savedSlots[tostring(selectedSlot)]
            then ("Slot "..selectedSlot..": "..savedSlots[tostring(selectedSlot)].name)
            else ("Slot "..selectedSlot..": kosong")
    end
    redraw[#redraw+1]=draw
    track(slotButton.Activated:Connect(function()
        selectedSlot=slotNumber
        local entry=savedSlots[tostring(selectedSlot)]
        presetNameBox.Text=if entry then entry.name else "Preset "..selectedSlot
        syncControls()
    end))
    draw()
end
rowButton(presetSection,"Save ke slot terpilih",function()
    local name=string.sub(presetNameBox.Text,1,32)
    if string.match(name,"^%s*$") then name="Preset "..selectedSlot end
    savedSlots[tostring(selectedSlot)]={name=name,data=snapshot()}
    selectedName=name
    local persistent=saveContainer()
    status=if persistent then "Tersimpan lokal: "..name
        else "Tersimpan sesi ini: "..name.." (file tidak didukung)"
    syncControls()
end)
rowButton(presetSection,"Load slot terpilih",function()
    loadSelectedSlot()
    presetNameBox.Text=selectedName
    syncControls()
end,Color3.fromRGB(60,88,124))
rowButton(presetSection,"Hapus slot",function()
    savedSlots[tostring(selectedSlot)]=nil
    local persistent=saveContainer()
    status=if persistent then "Slot "..selectedSlot.." dihapus"
        else "Slot sesi "..selectedSlot.." dihapus"
    syncControls()
end,Color3.fromRGB(125,65,80))
local saveInfo=make("TextLabel",presetSection,{
    Size=UDim2.new(1,0,0,50),BackgroundTransparency=1,
    TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,
    TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.Gotham,
    TextSize=11,TextColor3=sub,
    Text=if diskSaveAvailable then
        "Penyimpanan: file lokal executor (jika izin file tersedia). Slot terakhir dimuat otomatis pada eksekusi berikutnya."
        else "Penyimpanan: sesi saja. Executor tidak menyediakan readfile/writefile; preset tidak dijamin tersimpan setelah aplikasi ditutup."
})

local d=section(pages.system,"SYSTEM")
toggle(d,"Aktifkan suite","enabled","system")
toggle(d,"Objek baru otomatis","autoApply","system")
rowButton(d,"Terapkan semuanya",function()
    fullApply();syncControls()
end)
rowButton(d,"Refresh Map Effects",function()
    if not S.enabled then
        status="Suite Off - aktifkan dahulu"
    else
        fullApply()
        status="Map diperbarui dengan pengaturan aktif"
    end
    syncControls()
end,Color3.fromRGB(60,88,124))
rowButton(d,"Preset Glossy",function()
    S.quality="Custom"
    S.charReflectance=.52;S.overlayReflectance=.1
    S.overlayTransparency=.82;S.overlayDarkness=.1
    S.brightness=2.3;S.exposure=.10;S.bloomIntensity=.18
    S.contrast=.17;S.saturation=.13
    fullApply();refreshLayers();status="Preset Glossy aktif";syncControls()
end,Color3.fromRGB(60,88,124))
rowButton(d,"Preset Wet Rain",function()
    S.quality="Custom"
    S.charReflectance=.40;S.overlayReflectance=.13
    S.overlayTransparency=.80;S.overlayDarkness=.16
    S.brightness=2.1;S.exposure=.02;S.bloomIntensity=.12
    S.contrast=.14;S.saturation=.09
    fullApply();refreshLayers();status="Preset Wet Rain aktif";syncControls()
end,Color3.fromRGB(60,88,124))
rowButton(d,"Restore Original",function()
    restoreAll();syncControls()
end,Color3.fromRGB(125,65,80))

local launcher=make("TextButton",gui,{
    Name="Launcher",Size=UDim2.fromOffset(48,48),
    AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-14,.5,0),
    BackgroundColor3=Color3.fromRGB(36,39,45),Text="V",
    TextColor3=fg,Font=Enum.Font.GothamBold,TextSize=19,
    AutoButtonColor=false
})
corner(launcher,24)
make("UIStroke",launcher,{Thickness=1,Color=Color3.fromRGB(88,97,111),Transparency=.35})
local launcherDrag=nil
local panelDrag=nil
local function positionClamped(obj,target)
    local camera=Workspace.CurrentCamera
    local vp=if camera then camera.ViewportSize else Vector2.new(1280,720)
    local size=obj.AbsoluteSize
    return Vector2.new(
        clamp(target.X,5,math.max(5,vp.X-size.X-5)),
        clamp(target.Y,5,math.max(5,vp.Y-size.Y-5)))
end
local function dragStart(input,obj)
    local kind=input.UserInputType
    if kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch then return nil end
    return {input=input,touch=kind==Enum.UserInputType.Touch,
        origin=obj.AbsolutePosition,start=Vector2.new(input.Position.X,input.Position.Y),
        object=obj,moved=false}
end
track(launcher.InputBegan:Connect(function(input)
    if not launcherDrag then launcherDrag=dragStart(input,launcher)end
end))
track(topbar.InputBegan:Connect(function(input)
    if not panelDrag then panelDrag=dragStart(input,main)end
end))
track(UIS.InputChanged:Connect(function(input)
    if activeSlider then
        if (activeSlider.touch and input==activeSlider.input)
            or (not activeSlider.touch and input.UserInputType==Enum.UserInputType.MouseMovement)then
            activeSlider.callback(input.Position.X)
        end
    end
    for _,drag in pairs({launcherDrag,panelDrag})do
        if drag and ((drag.touch and input==drag.input) or
            (not drag.touch and input.UserInputType==Enum.UserInputType.MouseMovement)) then
            local delta=Vector2.new(input.Position.X,input.Position.Y)-drag.start
            if delta.Magnitude>6 then drag.moved=true end
            local p=positionClamped(drag.object,drag.origin+delta)
            if drag.object==launcher then
                launcher.AnchorPoint=Vector2.new(0,0)
            elseif drag.object==main then
                main.AnchorPoint=Vector2.new(0,0)
            end
            drag.object.Position=UDim2.fromOffset(p.X,p.Y)
        end
    end
end))
track(UIS.InputEnded:Connect(function(input)
    if activeSlider and ((activeSlider.touch and input==activeSlider.input)
        or (not activeSlider.touch and input.UserInputType==Enum.UserInputType.MouseButton1))then
        activeSlider.callback(input.Position.X)
        if activeSlider.page then activeSlider.page.ScrollingEnabled=true end
        activeSlider=nil
    end
    if launcherDrag and ((launcherDrag.touch and input==launcherDrag.input) or
        (not launcherDrag.touch and input.UserInputType==Enum.UserInputType.MouseButton1)) then
        local moved=launcherDrag.moved
        launcherDrag=nil
        if not moved then
            S.menuOpen=not S.menuOpen
            main.Visible=S.menuOpen
        end
    end
    if panelDrag and ((panelDrag.touch and input==panelDrag.input) or
        (not panelDrag.touch and input.UserInputType==Enum.UserInputType.MouseButton1))then
        panelDrag=nil
    end
end))
track(UIS.InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.F3 then
        S.menuOpen=not S.menuOpen
        main.Visible=S.menuOpen
    end
end))
track(launcher.Activated:Connect(function()
    local t=UIS:GetLastInputType()
    if t==Enum.UserInputType.Keyboard or t==Enum.UserInputType.Gamepad1 then
        S.menuOpen=not S.menuOpen
        main.Visible=S.menuOpen
    end
end))
local function resize()
    local camera=Workspace.CurrentCamera
    if not camera then return end
    local vp=camera.ViewportSize
    local compact=vp.X<640
    local factor=if compact then .88 else 1
    local width=math.max(1,math.min(820,(vp.X-20)/factor))
    local height=math.max(1,math.min(540,(vp.Y-55)/factor))
    scale.Scale=factor
    main.Size=UDim2.fromOffset(width,height)
    if compact then
        sidebar.Size=UDim2.new(1,0,0,148)
        brand.Position=UDim2.fromOffset(12,5)
        versionLabel.Visible=false
        nav.Position=UDim2.fromOffset(10,37)
        nav.Size=UDim2.new(1,-20,0,105)
        navLayout.CellSize=UDim2.new(1/3,-4,0,31)
        navLayout.CellPadding=UDim2.fromOffset(6,4)
        content.Position=UDim2.fromOffset(0,148)
        content.Size=UDim2.new(1,0,1,-148)
    else
        sidebar.Size=UDim2.new(0,190,1,0)
        brand.Position=UDim2.fromOffset(14,14)
        versionLabel.Visible=true
        nav.Position=UDim2.fromOffset(12,80)
        nav.Size=UDim2.new(1,-24,1,-90)
        navLayout.CellSize=UDim2.new(1,0,0,math.clamp((height-125)/7,24,42))
        navLayout.CellPadding=UDim2.fromOffset(6,5)
        content.Position=UDim2.fromOffset(190,0)
        content.Size=UDim2.new(1,-190,1,0)
    end
    -- Center the window on orientation/viewport changes so it remains reachable.
    main.AnchorPoint=Vector2.new(.5,.5)
    main.Position=UDim2.fromScale(.5,.5)
end
local cameraConn=nil
local function watchCamera()
    if cameraConn then cameraConn:Disconnect()end
    local camera=Workspace.CurrentCamera
    if camera then cameraConn=track(camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize))end
    resize()
end
track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera))
watchCamera()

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
            not Lighting:FindFirstChild("XWM_Bloom")
            or not Lighting:FindFirstChild("XWM_Color")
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
        syncControls()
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
    if obj:IsA("BasePart") or obj:IsA("Humanoid") then
        queueMapPart(obj)
    elseif (obj.Name=="AccessoryWeld" or obj:IsA("SurfaceAppearance") or obj:IsA("WrapLayer")) and obj.Parent and obj.Parent:IsA("BasePart") then
        -- An accessory may arrive before its weld; reconsider only its handle.
        queueMapPart(obj.Parent)
    end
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

-- No map scans or game lighting writes in this loop. Stop on unload.
task.spawn(function()
    while Suite.Alive do
        task.wait(.5)
        if Suite.Alive and S.enabled and S.lightingEnabled and S.adaptiveGrade then
            local color=Lighting:FindFirstChild("XWM_Color")
            if color and color:IsA("ColorCorrectionEffect") and color.Enabled then
                applyAdaptiveGrade(color,MODE_PROFILES[S.mode] or MODE_PROFILES.Auto,.35)
            end
        end
    end
end)

function Suite:Restore()
    restoreAll()
    syncControls()
end
function Suite:Destroy()
    if not self.Alive then return end
    self.Alive=false
    table.clear(pendingMapParts)
    for _,conn in pairs(characterConnections) do conn:Disconnect() end
    table.clear(characterConnections)
    for _,conn in ipairs(connections)do pcall(function()conn:Disconnect()end)end
    table.clear(connections)
    if cameraConn then pcall(function()cameraConn:Disconnect()end)end
    clearLayers()
    restoreParts()
    restoreLighting()
    if gui then gui:Destroy()end
    if wetRoot then wetRoot:Destroy()end
    if rawget(_G,"XandMeWetVisualSuite")==self then _G.XandMeWetVisualSuite=nil end
end
showTab(S.selectedTab)
syncControls()
if S.enabled and S.quality~="Off" then fullApply() else S.enabled=false end
syncControls()
print("[XandMe Wet Visual Suite v1.8] Adaptive Realism ready. Press F3 or V.")
