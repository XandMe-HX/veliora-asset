--!nocheck
-- XandMe Wet Visual Suite v2.8.5 | Adaptive Realism
-- Self-contained client Luau. Native Roblox effects, not SSR or neural upscaling.
-- Install as a LocalScript in StarterPlayerScripts in owned games, or run client-side.
-- Cleanup from old sessions is not possible if old scripts never exposed shutdown.

local Players=game:GetService("Players")
local Workspace=game:GetService("Workspace")
local Lighting=game:GetService("Lighting")
local UIS=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local Stats=game:GetService("Stats")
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
local managedOriginals=setmetatable({},{__mode="k"})
local oldAtmosphere=nil
local previousSunRays=nil
local layerCount=0
local wetGeneration=0
local wetRoot=Instance.new("Folder")
wetRoot.Name="XWM_WetLayers_"..tostring(LocalPlayer.UserId)
wetRoot.Parent=Workspace

local S={
    enabled=true,autoApply=true,
    adaptivePerformance=true,targetFPS=60,performanceMonitor=true,performanceScaleOptics=false,
    adaptiveGrade=true,adaptiveStrength=.75,smartMaterials=true,glossMode="Direct",
    visualFidelity=false,textureDetail=.55,specularBalance=.45,
    colorCorrectionEnabled=true,respectSceneColor=true,
    fabricSheen=.035,leatherSheen=.09,metalSheen=.30,plasticSheen=.11,
    wetFilmEnabled=true,wetStrength=1,reflectionBalance=.80,manualWet=false,wetMode="Original V10",
    adaptiveAtmosphere=true,atmosphereAdaptStrength=.65,distanceDetail=.70,nightAtmosphere=.55,atmosphereSmoothness=.65,
    autoWhiteBalance=true,whiteBalanceStrength=.45,colorTemperature=6500,colorTint=0,
    naturalSaturation=.65,gradeHighlight=.60,gradeShadow=.50,colorSmoothness=.60,
    dynamicLighting=true,lightingAdaptStrength=.70,indoorLift=.45,lightingAdaptSpeed=.55,
    charEnabled=true,charReflectance=.30,charAccessoryBoost=.12,charGlossBias=.45,
    charMaterial=Enum.Material.SmoothPlastic,shinyAccessories=true,
    varnishEnabled=true,applyToFloors=true,applyToWalls=true,
    applyToNamedObjects=true,overlayReflectance=.01,
    overlayTransparency=.85,overlayDarkness=.12,overlayExpand=.04,
    maxLayers=800,
    lightingEnabled=true,brightness=1.95,envSpecular=1,envDiffuse=.87,
    exposure=-.04,shadowSoftness=.22,shadowLift=.57,highlightProtection=.60,
    bloomIntensity=.15,bloomSize=27,bloomThreshold=1.13,
    contrast=.14,saturation=.12,ccBrightness=0,
    highlightSoftness=.35,shadowDetail=.50,shadowTone=.35,specularRetention=.65,
    dofEnabled=false,dofFocusDistance=24,dofInFocusRadius=20,
    dofNearIntensity=0,dofFarIntensity=.12,
    cameraAutoFocus=true,cameraAdaptiveDOF=true,focusSpeed=.60,focusRange=160,cameraGuides=true,
    fogEnabled=true,atmosphereDensity=.32,atmosphereHaze=1.50,
    atmosphereGlare=.13,atmosphereOffset=.04,fogDistance=.52,fogTint=.45,
    sunRaysEnabled=true,sunRaysIntensity=.55,sunRaysSpread=.89,
    sunlightGlow=.40,
    terrainWaterReflectance=.22,terrainWaterTransparency=.25,
    terrainWaterWaveSize=.16,terrainWaterWaveSpeed=14,
    quality="Adaptive Realism",mode="Auto",menuOpen=false,selectedTab="looks",advancedUI=false,
}
Suite.Settings=S
local status="Siap"
-- Runtime scaling is separate from user presets; never persist transient tiers.
local Performance={tier=0,frames=0,total=0,slow=0,peak=0,bad=0,good=0,
    lastChange=-math.huge,lastFPS=nil,lastMs=nil,memory=nil,slowRatio=0,
    factors={1,.80,.55,.30},names={"Full","Balanced","Reduced","Minimal"}}

-- Preset quality data. They adjust only existing, client-side visual settings.
local QUALITY_ORDER={"Performance","Balanced","Adaptive Realism","Realistic","Cinematic","Photorealism","Ultra Realism","Wet Cinematic","Night Realism","Photography","Ultra","High Ultra","Max","Off"}
local QUALITY_PRESETS={
    ["Adaptive Realism"]={adaptiveGrade=true,adaptiveStrength=.75,smartMaterials=true,
        visualFidelity=false,textureDetail=.55,specularBalance=.45,
        fabricSheen=.035,leatherSheen=.09,metalSheen=.30,plasticSheen=.11,
        wetFilmEnabled=true,wetStrength=.70,reflectionBalance=.80,
        adaptiveAtmosphere=true,atmosphereAdaptStrength=.65,distanceDetail=.70,nightAtmosphere=.55,atmosphereSmoothness=.65,
        autoWhiteBalance=true,whiteBalanceStrength=.45,colorTemperature=6500,colorTint=0,
        naturalSaturation=.65,gradeHighlight=.60,gradeShadow=.50,colorSmoothness=.60,
        dynamicLighting=true,lightingAdaptStrength=.70,indoorLift=.45,lightingAdaptSpeed=.55,
        charReflectance=.28,charAccessoryBoost=.08,charGlossBias=.18,
        varnishEnabled=true,applyToFloors=true,applyToWalls=false,applyToNamedObjects=false,
        overlayReflectance=.045,overlayTransparency=.94,overlayDarkness=.025,overlayExpand=.015,
        maxLayers=350,brightness=1.85,envSpecular=.85,envDiffuse=.90,
        exposure=.02,shadowSoftness=.38,shadowLift=.58,highlightProtection=.75,
        bloomIntensity=.075,bloomSize=19,bloomThreshold=1.45,
        contrast=.10,saturation=.055,ccBrightness=0,highlightSoftness=.70,
        shadowDetail=.62,shadowTone=.36,specularRetention=.70,
        dofEnabled=false,cameraAutoFocus=true,cameraAdaptiveDOF=true,
        focusSpeed=.60,focusRange=160,cameraGuides=true,atmosphereDensity=.19,atmosphereHaze=.65,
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
    Performance={wetFilmEnabled=false,maxLayers=100,bloomIntensity=.025,sunRaysEnabled=false,
        dofEnabled=false,brightness=1.65,shadowSoftness=.35,envSpecular=.70},
    Realistic={wetFilmEnabled=false,contrast=.08,saturation=.045,envSpecular=.85,
        atmosphereDensity=.16,atmosphereHaze=.50,bloomIntensity=.055},
    Cinematic={contrast=.15,saturation=.075,shadowTone=.55,highlightProtection=.80,
        bloomIntensity=.12,bloomSize=26,atmosphereHaze=.90,sunRaysIntensity=.35},
    Photorealism={wetFilmEnabled=false,smartMaterials=true,envSpecular=1,
        visualFidelity=true,textureDetail=.85,specularBalance=.70,glossMode="Natural",
        envDiffuse=.96,shadowSoftness=.47,highlightProtection=.82,
        naturalSaturation=.78,contrast=.07,saturation=.045,atmosphereDensity=.14,
        atmosphereHaze=.48,distanceDetail=.90,bloomIntensity=.045},
    ["Ultra Realism"]={maxLayers=550,envSpecular=1,envDiffuse=.96,
        visualFidelity=true,textureDetail=.55,specularBalance=.40,glossMode="Enhanced",
        shadowSoftness=.50,highlightProtection=.82,contrast=.09,saturation=.055,
        atmosphereDensity=.19,atmosphereHaze=.60,bloomIntensity=.085,wetStrength=.75},
    ["Wet Cinematic"]={wetFilmEnabled=true,smartMaterials=true,maxLayers=450,wetStrength=.90,
        overlayReflectance=.10,overlayTransparency=.88,reflectionBalance=.85,
        contrast=.14,bloomIntensity=.10,atmosphereHaze=.85},
    ["Night Realism"]={mode="Night",brightness=1.7,exposure=.06,shadowLift=.63,
        nightAtmosphere=.80,distanceDetail=.85,atmosphereDensity=.16,atmosphereHaze=.55,
        sunRaysEnabled=false,bloomIntensity=.09},
    Photography={wetFilmEnabled=false,dofEnabled=true,cameraAutoFocus=true,cameraAdaptiveDOF=true,
        dofFarIntensity=.18,dofNearIntensity=.01,highlightProtection=.80,
        shadowSoftness=.48,atmosphereDensity=.15,atmosphereHaze=.50},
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
    "adaptivePerformance","targetFPS","performanceMonitor","advancedUI","performanceScaleOptics",
    "adaptiveGrade","adaptiveStrength","smartMaterials","glossMode",
    "visualFidelity","textureDetail","specularBalance","colorCorrectionEnabled","respectSceneColor",
    "fabricSheen","leatherSheen","metalSheen","plasticSheen",
    "wetFilmEnabled","wetStrength","reflectionBalance","manualWet","wetMode",
    "adaptiveAtmosphere","atmosphereAdaptStrength","distanceDetail","nightAtmosphere","atmosphereSmoothness",
    "autoWhiteBalance","whiteBalanceStrength","colorTemperature","colorTint",
    "naturalSaturation","gradeHighlight","gradeShadow","colorSmoothness",
    "dynamicLighting","lightingAdaptStrength","indoorLift","lightingAdaptSpeed",
    "enabled","autoApply","charEnabled","charReflectance","charAccessoryBoost","charGlossBias",
    "shinyAccessories","varnishEnabled","applyToFloors","applyToWalls",
    "applyToNamedObjects","overlayReflectance","overlayTransparency",
    "overlayDarkness","overlayExpand","maxLayers","lightingEnabled",
    "brightness","envSpecular","envDiffuse","exposure","shadowSoftness",
    "shadowLift","highlightProtection","bloomIntensity","bloomSize","bloomThreshold",
    "contrast","saturation","ccBrightness","highlightSoftness","shadowDetail","shadowTone","specularRetention",
    "dofEnabled","dofFocusDistance","dofInFocusRadius",
    "cameraAutoFocus","cameraAdaptiveDOF","focusSpeed","focusRange","cameraGuides",
    "dofNearIntensity","dofFarIntensity","fogEnabled",
    "atmosphereDensity","atmosphereHaze","atmosphereGlare","atmosphereOffset",
    "fogDistance","fogTint","sunRaysEnabled","sunRaysIntensity","sunRaysSpread",
    "sunlightGlow",
    "terrainWaterReflectance","terrainWaterTransparency","terrainWaterWaveSize",
    "terrainWaterWaveSpeed","quality","mode"
}
local FIELD_RANGES={
    textureDetail={0,1},specularBalance={0,1},
    targetFPS={30,120},
    atmosphereAdaptStrength={0,1},distanceDetail={0,1},nightAtmosphere={0,1},atmosphereSmoothness={0,1},
    wetStrength={0,1},reflectionBalance={0,1},
    fabricSheen={0,.08},leatherSheen={0,.18},metalSheen={0,.45},plasticSheen={0,.20},
    adaptiveStrength={0,1},lightingAdaptStrength={0,1},indoorLift={0,1},lightingAdaptSpeed={0,1},
    whiteBalanceStrength={0,1},colorTemperature={3500,9500},colorTint={-1,1},
    naturalSaturation={0,1},gradeHighlight={0,1},gradeShadow={0,1},colorSmoothness={0,1},
    charReflectance={0,1},charAccessoryBoost={0,.6},charGlossBias={0,1},
    overlayReflectance={0,.4},overlayTransparency={.55,.98},
    overlayDarkness={0,.35},overlayExpand={.012,.05},
    maxLayers={100,1200},brightness={.5,4},envSpecular={0,1},
    envDiffuse={0,1},exposure={-.5,.5},shadowSoftness={0,1},
    shadowLift={0,1},highlightProtection={0,1},
    bloomIntensity={0,.4},bloomSize={0,56},bloomThreshold={.5,2},
    contrast={0,.4},saturation={-.4,.4},ccBrightness={-.1,.1},
    highlightSoftness={0,1},shadowDetail={0,1},shadowTone={0,1},specularRetention={0,1},
    dofFocusDistance={1,200},dofInFocusRadius={0,100},focusSpeed={0,1},focusRange={20,200},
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
local PresetUI={defaults=snapshot(),slotCount=6,format="XWM_CONFIG",version=1}
function PresetUI.validate(data)
    if type(data)~="table" then return nil,"Konfigurasi harus berupa objek JSON" end
    local clean={}
    local count=0
    for _,key in ipairs(SAVE_FIELDS) do
        local value=data[key]
        if value~=nil then
            local default=PresetUI.defaults[key]
            if type(value)~=type(default) then return nil,"Tipe tidak valid: "..key end
            if type(value)=="number" then
                local bounds=FIELD_RANGES[key]
                if not bounds or value~=value or math.abs(value)==math.huge
                    or value<bounds[1] or value>bounds[2] then return nil,"Nilai di luar batas: "..key end
            elseif key=="wetMode" and value~="Original V9" and value~="Original V10" and value~="Adaptive" then return nil,"Wet mode tidak dikenal"
            elseif key=="glossMode" and value~="Natural" and value~="Enhanced" and value~="Legacy" and value~="Original" and value~="Direct" then return nil,"Gloss mode tidak dikenal"
            elseif key=="mode" and not MODE_PROFILES[value] then return nil,"Mode tidak dikenal"
            elseif key=="quality" and not (QUALITY_PRESETS[value] or value=="Custom") then return nil,"Preset tidak dikenal" end
            clean[key]=value;count+=1
        end
    end
    if data.charMaterial~=nil then
        if data.charMaterial~="SmoothPlastic" and data.charMaterial~="Plastic" then return nil,"Material glossy tidak dikenal" end
        clean.charMaterial=data.charMaterial;count+=1
    end
    if count==0 then return nil,"Tidak ada pengaturan yang dikenali" end
    return clean
end
function PresetUI.decode(raw)
    if type(raw)~="string" or #raw>32768 then return nil,"JSON maksimum 32 KB" end
    local ok,doc=pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok or type(doc)~="table" then return nil,"JSON tidak valid" end
    if doc.format~=PresetUI.format or doc.version~=PresetUI.version then return nil,"Format atau versi konfigurasi tidak didukung" end
    return PresetUI.validate(doc.settings)
end
local function applySnapshot(data)
    if type(data)~="table" then return false end
    for _,key in ipairs(SAVE_FIELDS) do S[key]=PresetUI.defaults[key] end
    S.charMaterial=Enum.Material.SmoothPlastic
    -- Older saved wet configurations were authored for the thin film engine.
    if data.wetMode==nil then S.wetMode="Adaptive" end
    for _,key in ipairs(SAVE_FIELDS)do
        local value=data[key]
        local current=S[key]
        if type(current)=="number" and type(value)=="number" and value==value and math.abs(value)<math.huge then
            local bounds=FIELD_RANGES[key]
            if bounds then
                S[key]=math.clamp(value,bounds[1],bounds[2])
            end
        elseif type(current)=="boolean" and type(value)=="boolean" then
            S[key]=value
        elseif key=="wetMode" and (value=="Original V9" or value=="Original V10" or value=="Adaptive") then
            S[key]=value
        elseif key=="glossMode" and (value=="Natural" or value=="Enhanced" or value=="Legacy" or value=="Original" or value=="Direct") then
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
    if S.quality=="Off" then S.enabled=false end
    return true
end
local function importSaved(container)
    if type(container)~="table" then return end
    local src=container.slots
    if type(src)=="table" then
        for i=1,PresetUI.slotCount do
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
    if current and current==current and math.abs(current)<math.huge then
        selectedSlot=math.clamp(math.floor(current),1,PresetUI.slotCount)
    end
    if container.autoLoad~=false then
        local active=savedSlots[tostring(selectedSlot)]
        if active then applySnapshot(active.data);selectedName=active.name end
    end
end
local dataRead=false
if diskSaveAvailable then
    local ok,content=pcall(fileRead,FILE_PATH)
    if ok and type(content)=="string" and #content<=262144 then
        local good,decoded=pcall(function()return HttpService:JSONDecode(content)end)
        if good and type(decoded)=="table" then importSaved(decoded);dataRead=true end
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
function Performance.level()
    return if S.adaptivePerformance then Performance.tier else 0
end
function Performance.opticalLevel()
    return if S.performanceScaleOptics then Performance.level() else 0
end
function Performance.budget()
    return math.max(0,math.floor(S.maxLayers*Performance.factors[Performance.level()+1]))
end
function Performance.sample(dt)
    -- Render callback only records numeric counters, never changes instances.
    if not Suite.Alive or not S.enabled or dt<=0 or dt~=dt then return end
    dt=math.min(dt,1)
    Performance.frames+=1
    Performance.total+=dt
    Performance.peak=math.max(Performance.peak,dt)
    if dt>1.5/math.max(30,S.targetFPS) then Performance.slow+=1 end
end
function Performance.resetWindow()
    Performance.frames=0;Performance.total=0;Performance.slow=0;Performance.peak=0
end
local function safeGet(obj,key)
    local ok,value=pcall(function()return obj[key]end)
    return if ok then value else nil
end
local function safeSet(obj,key,value)
    return pcall(function() obj[key]=value end)
end
-- Record only properties actually changed by this suite. If the experience
-- changes a property later, its new value becomes the baseline on next write.
local function managedBase(obj,key)
    local current=safeGet(obj,key)
    local record=managedOriginals[obj]
    local entry=record and record[key]
    if entry and current==entry.last then return entry.original end
    return current
end
local function managedSet(obj,key,value)
    local current=safeGet(obj,key)
    if current==nil then return false end
    local record=managedOriginals[obj]
    local entry=record and record[key]
    local original=current
    if entry and current==entry.last then original=entry.original end
    if current==value then
        if entry and current~=entry.last then record[key]=nil end
        return true
    end
    if not safeSet(obj,key,value) then return false end
    local actual=safeGet(obj,key)
    if actual==nil then return false end
    if not record then record={};managedOriginals[obj]=record end
    record[key]={original=original,last=actual}
    return true
end
local function restoreManaged(obj,onlyKey)
    local record=managedOriginals[obj]
    if not record then return end
    for key,entry in pairs(record) do
        if onlyKey==nil or key==onlyKey then
            local current=safeGet(obj,key)
            if current==entry.last then safeSet(obj,key,entry.original) end
            record[key]=nil
        end
    end
    if next(record)==nil then managedOriginals[obj]=nil end
end
local function restorePart(part)
    restoreManaged(part)
    partOriginals[part]=nil
end
local function restoreParts()
    for part in pairs(partOriginals) do restorePart(part) end
end
local function dropLayer(part)
    local layer=layers[part]
    if not layer then return end
    layers[part]=nil
    layerCount=math.max(0,layerCount-1)
    pcall(function()layer:Destroy()end)
end
local function clearLayers()
    wetGeneration+=1
    for part in pairs(layers) do dropLayer(part) end
    layerCount=0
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
local Terrain=Workspace.Terrain
-- Identity-based ownership: never destroy or reuse another script's effect
-- just because its name happens to match our own.
local function findOwnedEffect(name)
    local obj=ownedEffects[name]
    if obj and obj.Parent==Lighting then return obj end
    if obj then
        ownedEffects[name]=nil
        managedOriginals[obj]=nil
        pcall(function()obj:Destroy()end)
    end
    return nil
end
local function destroyOwnedEffect(name)
    local obj=ownedEffects[name]
    ownedEffects[name]=nil
    if obj then
        managedOriginals[obj]=nil
        pcall(function()obj:Destroy()end)
    end
end
local function getEffect(className,name)
    local obj=findOwnedEffect(name)
    if obj then return obj end
    obj=Instance.new(className)
    obj.Name=name
    ownedEffects[name]=obj
    obj.Parent=Lighting
    return obj
end
local function findSceneEffect(className,name)
    local owned=findOwnedEffect(name)
    for _,obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA(className) and obj~=owned then
            if owned then destroyOwnedEffect(name) end
            return obj
        end
    end
    return owned
end

local FOG_MODE_MULTIPLIER={
    Auto=1,Day=.94,["Golden Hour"]=1.10,Sunset=1.20,
    Dusk=1.24,Night=1.24,["Neon Night"]=1.18,
    Cinematic=1.10,Realistic=.90,
}
-- Phase 03: scene-property-based color grading. This is not a pixel
-- histogram, per-tone curve, calibrated camera white balance or AI model.
local gradeState={effect=nil,target=nil,elapsed=0}
local function resetColorGrade()
    gradeState.effect=nil
    gradeState.target=nil
    gradeState.elapsed=0
    Suite.ColorDiagnostics=nil
end
local function estimateWhiteBalance(ambient)
    -- RGB inverse cast, normalized to a maximum gain of 1 because Roblox
    -- TintColor is multiplicative. Weak/near-black estimates are rejected.
    local hi=math.max(ambient.R,ambient.G,ambient.B)
    local lo=math.min(ambient.R,ambient.G,ambient.B)
    if hi<.08 then return Color3.new(1,1,1),0 end
    local confidence=clamp((hi-.08)/.30,0,1)
    local floor=math.max(lo,.04)
    return Color3.new(clamp(floor/math.max(ambient.R,.04),.80,1),
        clamp(floor/math.max(ambient.G,.04),.80,1),
        clamp(floor/math.max(ambient.B,.04),.80,1)),confidence
end
local function manualColorTint(temperature,tint)
    -- Kelvin-labelled artistic control, neutral at 6500 K. This is an
    -- approximate RGB tint, not a measured blackbody chromatic adaptation.
    local warm=clamp((6500-temperature)/3000,0,1)
    local cool=clamp((temperature-6500)/3000,0,1)
    local magenta=math.max(0,tint)
    local green=math.max(0,-tint)
    return Color3.new(1-.17*cool-.07*green,1-.05*(warm+cool)-.13*magenta,
        1-.23*warm-.07*green)
end
local function computeColorTarget(profile)
    local protection=clamp(S.highlightProtection,0,1)
    local tone=clamp(S.shadowTone,0,1)
    local brightness=clamp(S.ccBrightness-.008*protection+.035*tone,-.1,.1)
    local contrast=clamp(S.contrast+profile.contrast-.18*S.shadowDetail-.10*tone,-.07,.4)
    local saturation=clamp(S.saturation+profile.saturation,-.4,.4)
    local tint=if S.mode=="Auto" or S.mode=="Realistic" then Color3.new(1,1,1) else profile.tint
    local clock=Lighting.ClockTime
    local daylight=clamp(math.sin((clock-6)*math.pi/12),0,1)
    local indoor=if S.dynamicLighting and Suite.LightingDiagnostics
        then clamp(Suite.LightingDiagnostics.RoofCoverage,0,1) else 0
    local ambient=managedBase(Lighting,"Ambient") or Color3.fromRGB(90,90,90)
    local outdoor=managedBase(Lighting,"OutdoorAmbient") or ambient
    local sceneColor=ambient:Lerp(outdoor,(1-indoor)*(.25+.75*daylight))
    local sunTint=managedBase(Lighting,"ColorShift_Top")
    if sunTint and math.max(sunTint.R,sunTint.G,sunTint.B)>.20 then
        sceneColor=sceneColor:Lerp(sunTint,.25*daylight*(1-indoor))
    end
    local correction,confidence=estimateWhiteBalance(sceneColor)
    local strength=if S.adaptiveGrade then clamp(S.adaptiveStrength,0,1) else 0
    local exposure=safeGet(Lighting,"ExposureCompensation") or 0
    local brightRisk=clamp(.65*daylight*(1-indoor)+.35*math.max(0,exposure)/.45,0,1)
    local shadowRisk=clamp(.65*indoor+.35*(1-daylight),0,1)
    local highlight=clamp(S.gradeHighlight,0,1)*brightRisk*strength
    local shadow=clamp(S.gradeShadow,0,1)*shadowRisk*strength
    -- Global compensation approximates highlight/shadow balance; cannot
    -- recover clipped pixels or independently address tonal ranges.
    brightness=clamp(brightness+.055*shadow-.045*highlight,-.1,.1)
    contrast=clamp(contrast-.075*shadow-.045*highlight,-.10,.4)
    local natural=clamp(S.naturalSaturation,0,1)*strength
    saturation=clamp(saturation*(1-.55*natural)-.025*natural*(1-daylight),-.4,.4)
    tint=tint:Lerp(Color3.new(1,1,1),strength*.45)
    if S.autoWhiteBalance then
        tint=tint:Lerp(Color3.new(tint.R*correction.R,tint.G*correction.G,
            tint.B*correction.B),strength*clamp(S.whiteBalanceStrength,0,1)*confidence)
    end
    if not S.adaptiveGrade then
        brightness=S.ccBrightness;contrast=S.contrast;saturation=S.saturation
        tint=Color3.new(1,1,1)
    end
    local manual=manualColorTint(clamp(S.colorTemperature,3500,9500),clamp(S.colorTint,-1,1))
    tint=Color3.new(clamp(tint.R*manual.R,.60,1),clamp(tint.G*manual.G,.60,1),
        clamp(tint.B*manual.B,.60,1))
    Suite.ColorDiagnostics={WhiteBalanceConfidence=confidence,SceneColor=sceneColor,
        TemperatureSetting=S.colorTemperature,IndoorCoverage=indoor,
        HighlightRisk=brightRisk,ShadowRisk=shadowRisk,TargetTint=tint}
    return {Brightness=brightness,Contrast=contrast,Saturation=saturation,TintColor=tint}
end
local function queueColorGrade(color,profile)
    if gradeState.effect~=color then
        resetColorGrade()
        gradeState.effect=color
    end
    gradeState.target=computeColorTarget(profile)
end
-- Independent grade lifecycle: do not stack against authored color correction
-- unless the developer explicitly opts in. Never modify external effects.
function gradeState.sync(profile)
    local owned=findOwnedEffect("XWM_Color")
    if not Suite.Alive or not S.enabled or not S.lightingEnabled or not S.colorCorrectionEnabled then
        resetColorGrade()
        destroyOwnedEffect("XWM_Color")
        gradeState.status="Off"
        return
    end
    if S.respectSceneColor then
        local function hasExternal(parent)
            if not parent then return false end
            for _,fx in ipairs(parent:GetChildren()) do
                if fx~=owned and fx:IsA("ColorCorrectionEffect") and fx.Enabled then return true end
            end
            return false
        end
        if hasExternal(Lighting) or hasExternal(Workspace.CurrentCamera) then
            resetColorGrade()
            destroyOwnedEffect("XWM_Color")
            gradeState.status="Authored color correction"
            return
        end
    end
    local color=owned or getEffect("ColorCorrectionEffect","XWM_Color")
    color.Enabled=true
    queueColorGrade(color,profile)
    gradeState.status="Suite color correction"
end
local function stepColorGrade(dt)
    if not (Suite.Alive and S.enabled and S.lightingEnabled) then return end
    local color=gradeState.effect
    local target=gradeState.target
    if not color or color.Parent~=Lighting or not color.Enabled or not target then return end
    -- Accumulate delta time, cap updates around 30 Hz; no map/pixel reads here.
    gradeState.elapsed+=math.max(0,dt)
    if gradeState.elapsed<1/30 then return end
    local elapsed=math.min(gradeState.elapsed,.25)
    gradeState.elapsed=0
    local tau=.12+1.38*clamp(S.colorSmoothness,0,1)
    local alpha=1-math.exp(-elapsed/tau)
    for _,key in ipairs({"Brightness","Contrast","Saturation"}) do
        local current=color[key]
        local difference=target[key]-current
        if math.abs(difference)>.0001 then color[key]=current+difference*alpha end
    end
    local current=color.TintColor
    if math.max(math.abs(current.R-target.TintColor.R),
        math.abs(current.G-target.TintColor.G),math.abs(current.B-target.TintColor.B))>.0001 then
        color.TintColor=current:Lerp(target.TintColor,alpha)
    end
end
-- Phase 02: geometry/clock-based lighting approximation. No pixel readback,
-- no added lights, no renderer overrides, and no character or gameplay writes.
local lightState={coverage=nil,base={},last={},blocked={},lastTick=nil}
local function resetDynamicLighting()
    lightState.coverage=nil
    lightState.lastTick=nil
    table.clear(lightState.base)
    table.clear(lightState.last)
    table.clear(lightState.blocked)
    Suite.LightingDiagnostics=nil
end
local function sampleRoofCoverage()
    local camera=Workspace.CurrentCamera
    if not camera then return nil end
    local origin=camera.CFrame.Position
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.IgnoreWater=true
    local excluded={wetRoot,camera}
    if LocalPlayer.Character then excluded[#excluded+1]=LocalPlayer.Character end
    params.FilterDescendantsInstances=excluded
    -- Five local upward samples, at most one cast each, every half second.
    -- Transparent and moving hits are treated as uncertain, not as a roof.
    local coverage,valid=0,0
    for _,offset in ipairs({Vector3.zero,Vector3.new(4,0,0),Vector3.new(-4,0,0),
        Vector3.new(0,0,4),Vector3.new(0,0,-4)}) do
        local hit=Workspace:Raycast(origin+offset,Vector3.new(0,64,0),params)
        if not hit then
            valid+=1
        elseif hit.Instance==Terrain then
            valid+=1;coverage+=1
        elseif hit.Instance:IsA("BasePart") and hit.Instance.Anchored
            and hit.Instance.Transparency<.25 and hit.Instance.CastShadow
            and hit.Instance.Material~=Enum.Material.Glass then
            valid+=1;coverage+=1
        end
    end
    if valid<3 then return nil end
    return coverage/valid
end
-- A shadow-lift operation must not darken authored ambient channels.
function lightState.liftAmbient(base,target,amount)
    local raised=Color3.new(math.max(base.R,target.R),math.max(base.G,target.G),math.max(base.B,target.B))
    return base:Lerp(raised,clamp(amount,0,1))
end
function lightState.exposureBase(exposure,modeExposure)
    return clamp(exposure+modeExposure,-.55,.45)
end
local function lightingTargets(base,coverage,daylight,strength,indoorLift,protection)
    -- Relative to the user's current manual profile, with bounded adjustments.
    -- Preserve night darkness and authored colored light; compensate softly.
    local indoor=coverage
    local outdoor=1-indoor
    local amount=strength
    local lift=amount*indoorLift*indoor*(.45+.55*daylight)
    local ambientTarget=lightState.liftAmbient(base.Ambient,Color3.fromRGB(145,145,145),.22*lift)
    local outdoorTarget=lightState.liftAmbient(base.OutdoorAmbient,Color3.fromRGB(145,149,155),
        .10*amount*outdoor*daylight)
    local positiveExposure=clamp(math.max(0,base.ExposureCompensation)/.45,0,1)
    local exposureDelta=amount*(.10*indoor*indoorLift*(.45+.55*daylight)
        -.08*outdoor*daylight*protection*positiveExposure)
    return {
        Ambient=ambientTarget,
        OutdoorAmbient=outdoorTarget,
        ExposureCompensation=clamp(base.ExposureCompensation+exposureDelta,-.55,.45),
        EnvironmentDiffuseScale=base.EnvironmentDiffuseScale,
        ShadowSoftness=clamp(base.ShadowSoftness+.22*amount*indoor,0,1),
        Brightness=base.Brightness,
    }
end
local function captureDynamicBaseline()
    resetDynamicLighting()
    for _,key in ipairs({"Ambient","OutdoorAmbient","ExposureCompensation",
        "EnvironmentDiffuseScale","ShadowSoftness","Brightness"}) do
        local value=safeGet(Lighting,key)
        if value==nil then return end
        lightState.base[key]=value
        lightState.last[key]=value
    end
end
local function updateDynamicLighting()
    if not (Suite.Alive and S.enabled and S.lightingEnabled and S.dynamicLighting) then return end
    local state=lightState
    if state.base.Brightness==nil or not Workspace.CurrentCamera then return end
    local now=os.clock()
    local dt=if state.lastTick then clamp(now-state.lastTick,.05,1) else .5
    state.lastTick=now
    local tau=2.5-2*clamp(S.lightingAdaptSpeed,0,1)
    local alpha=1-math.exp(-dt/tau)
    local coverage=sampleRoofCoverage()
    if coverage~=nil then
        state.coverage=if state.coverage==nil then coverage
            else state.coverage+(coverage-state.coverage)*alpha
    end
    if state.coverage==nil then return end
    local daylight=clamp(math.sin((Lighting.ClockTime-6)*math.pi/12),0,1)
    local targets=lightingTargets(state.base,state.coverage,daylight,
        clamp(S.lightingAdaptStrength,0,1),clamp(S.indoorLift,0,1),
        clamp(S.highlightProtection,0,1))
    for key,target in pairs(targets) do
        local current=safeGet(Lighting,key)
        -- Yield to game-authored changes until the user explicitly reapplies
        -- lighting or a profile is applied. Never fight another lighting loop.
        if current~=state.last[key] then state.blocked[key]=true end
        if not state.blocked[key] and current~=nil then
            local nextValue=if typeof(current)=="Color3" then current:Lerp(target,alpha)
                else current+(target-current)*alpha
            local different=if typeof(current)=="Color3"
                then math.max(math.abs(current.R-nextValue.R),math.abs(current.G-nextValue.G),
                    math.abs(current.B-nextValue.B))>.0005
                else math.abs(current-nextValue)>.0005
            if different and managedSet(Lighting,key,nextValue) then
                state.last[key]=safeGet(Lighting,key)
            end
        end
    end
    local blockedCount=0
    for _ in pairs(state.blocked) do blockedCount+=1 end
    Suite.LightingDiagnostics={
        Environment=if state.coverage>.65 then "Indoor"
            elseif state.coverage<.25 then "Outdoor" else "Mixed",
        RoofCoverage=state.coverage,Daylight=daylight,
        Exposure=safeGet(Lighting,"ExposureCompensation"),YieldedProperties=blockedCount,
    }
end
-- Phase 06: native atmospheric approximation, not volumetric light transport.
-- Only the existing atmosphere and suite-owned effects are used.
local AtmosphereEngine={states={},lastTick=nil}
function AtmosphereEngine.reset()
    table.clear(AtmosphereEngine.states)
    AtmosphereEngine.lastTick=nil
    Suite.AtmosphereDiagnostics=nil
end
function AtmosphereEngine.bind(obj,kind,owned)
    if not obj then return end
    local state={kind=kind,owned=owned,last={},blocked={},base={}}
    local keys=if kind=="fog" then {"Density","Haze","Glare","Offset","Color","Decay"}
        else {"Intensity","Spread"}
    for _,key in ipairs(keys) do
        state.base[key]=managedBase(obj,key)
        state.last[key]=safeGet(obj,key)
    end
    AtmosphereEngine.states[obj]=state
end
function AtmosphereEngine.conditions()
    local clock=Lighting.ClockTime
    local sunHeight=math.sin((clock-6)*math.pi/12)
    local ok,dir=pcall(function() return Lighting:GetSunDirection() end)
    if ok then sunHeight=clamp(dir.Y,-1,1) end
    local day=clamp(sunHeight*2,0,1)
    local twilight=clamp(1-math.abs(sunHeight)/.30,0,1)
    local night=clamp(-sunHeight*3,0,1)
    local coverage=lightState.coverage or 0
    return day,twilight,night,coverage
end
function AtmosphereEngine.targets(state,profile,day,twilight,night,coverage)
    local a=if S.adaptiveAtmosphere then clamp(S.atmosphereAdaptStrength,0,1) else 0
    local detail=clamp(S.distanceDetail,0,1)
    local nightTone=clamp(S.nightAtmosphere,0,1)
    if state.kind=="rays" then
        local modeStrength=if S.mode=="Golden Hour" or S.mode=="Sunset"
            then 1.14 elseif S.mode=="Realistic" then .82 else 1
        local solar=clamp(day+.30*twilight*(1-night),0,1)
        local visibility=(1-a)+a*solar*(1-.30*coverage)
        local scale=if state.owned then ({1,.75,.40,0})[Performance.opticalLevel()+1] else 1
        return {Intensity=clamp(.78*(S.sunRaysIntensity^1.18)*modeStrength*scale
            *(1-.18*S.highlightProtection)*visibility,0,.82),
            Spread=clamp(S.sunRaysSpread*(1-.18*a*coverage),0,1)}
    end
    local multiplier=FOG_MODE_MULTIPLIER[S.mode] or 1
    local distanceFactor=1.42-.78*S.fogDistance
    -- Keep the extra suite fog restrained in covered areas and at night.
    local density=clamp(S.atmosphereDensity*multiplier*distanceFactor
        *(1+a*(.08*twilight-.24*coverage-.14*night*nightTone)),0,.7)
    local haze=clamp(S.atmosphereHaze*multiplier*(1.25-.40*S.fogDistance)
        *(1+a*(.14*twilight-.32*coverage-.18*night*nightTone)),0,5)
    if S.adaptiveAtmosphere then
        density=density*(1-.28*detail*a)
        haze=haze*(1-.30*detail*a)
    else
        density=clamp(S.atmosphereDensity,0,.6)
        haze=clamp(S.atmosphereHaze,0,3.5)
    end
    -- Never lower fog density or haze authored by the experience itself.
    if not state.owned then
        density=math.max(density,state.base.Density or 0)
        haze=math.max(haze,state.base.Haze or 0)
    end
    local baseColor=if state.owned then Color3.fromRGB(180,199,220)
        else state.base.Color or Color3.fromRGB(180,199,220)
    local baseDecay=if state.owned then Color3.fromRGB(111,124,143)
        else state.base.Decay or Color3.fromRGB(111,124,143)
    local neutral=Color3.fromRGB(171,193,211):Lerp(Color3.fromRGB(130,151,189),night*nightTone)
    neutral=neutral:Lerp(Color3.fromRGB(215,177,148),.30*twilight*(1-night))
    local color=baseColor:Lerp(neutral,clamp(.18*S.fogTint+.22*a*S.fogTint,0,1))
    color=color:Lerp(profile.tint,.10*S.fogTint)
    local decay=baseDecay:Lerp(Color3.fromRGB(103,117,139):Lerp(
        Color3.fromRGB(74,88,120),night*nightTone),.36*S.fogTint*a)
    local glow=if S.sunRaysEnabled then .34*S.sunlightGlow else 0
    local glare=clamp((S.atmosphereGlare+glow)*((1-a)+a*clamp(day+.45*twilight,0,1))
        *(1-.45*a*coverage),0,1)
    return {Density=density,Haze=haze,Glare=glare,Offset=clamp(S.atmosphereOffset,-.35,.65),
        Color=color,Decay=decay}
end
function AtmosphereEngine.update(force)
    if not Suite.Alive or not S.enabled or not S.lightingEnabled then return end
    local now=os.clock()
    local dt=if AtmosphereEngine.lastTick then clamp(now-AtmosphereEngine.lastTick,.01,1) else .5
    AtmosphereEngine.lastTick=now
    local tau=.35+2.15*clamp(S.atmosphereSmoothness,0,1)
    local alpha=if force then 1 else 1-math.exp(-dt/tau)
    local day,twilight,night,coverage=AtmosphereEngine.conditions()
    local profile=MODE_PROFILES[S.mode] or MODE_PROFILES.Auto
    for obj,state in pairs(AtmosphereEngine.states) do
        if obj.Parent~=Lighting then
            AtmosphereEngine.states[obj]=nil
        else
            local targets=AtmosphereEngine.targets(state,profile,day,twilight,night,coverage)
            for key,target in pairs(targets) do
                local current=safeGet(obj,key)
                -- Yield when another controller changes a property. Never
                -- continually fight authored weather or lighting scripts.
                if current~=state.last[key] then state.blocked[key]=true end
                if current~=nil and not state.blocked[key] then
                    local value=if typeof(target)=="Color3" then current:Lerp(target,alpha)
                        else current+(target-current)*alpha
                    local changed=if typeof(target)=="Color3" then
                        math.max(math.abs(value.R-current.R),math.abs(value.G-current.G),
                            math.abs(value.B-current.B))>.0001
                        else math.abs(value-current)>.0001
                    if changed and managedSet(obj,key,value) then state.last[key]=safeGet(obj,key) end
                end
            end
        end
    end
    Suite.AtmosphereDiagnostics={Daylight=day,Twilight=twilight,Night=night,
        RoofCoverage=coverage,DistanceDetail=S.distanceDetail}
end
-- Phase 07: optical effects only. Never control CFrame, CameraSubject,
-- CameraType, field of view, movement, targeting, or an experience's own UI.
local CameraEngine={profile=nil,camera=nil,effect=nil,target=nil,elapsed=0,writeElapsed=0}
function CameraEngine.reset()
    CameraEngine.profile=nil
    CameraEngine.camera=nil
    CameraEngine.effect=nil
    CameraEngine.target=nil
    CameraEngine.elapsed=0
    CameraEngine.writeElapsed=0
    Suite.CameraDiagnostics=nil
    if CameraEngine.drawGuide then CameraEngine.drawGuide() end
end
function CameraEngine.hasExternalDOF(camera,owned)
    for _,parent in ipairs({Lighting,camera}) do
        for _,fx in ipairs(parent:GetChildren()) do
            if fx~=owned and fx:IsA("DepthOfFieldEffect") and fx.Enabled then return true end
        end
    end
    return false
end
function CameraEngine.sampleDistance(camera)
    local size=camera.ViewportSize
    if size.X<=0 or size.Y<=0 then return nil end
    local ray=camera:ViewportPointToRay(size.X*.5,size.Y*.5)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={wetRoot,camera}
    params.IgnoreWater=true
    local hit=Workspace:Raycast(ray.Origin,ray.Direction*clamp(S.focusRange,20,200),params)
    if not hit then return nil end
    if hit.Instance:IsA("BasePart") and hit.Instance.Transparency>.85 then return nil end
    -- An optical distance along the view axis, not a selected player target.
    return clamp((hit.Position-camera.CFrame.Position):Dot(camera.CFrame.LookVector),1,200)
end
function CameraEngine.computeTarget(camera)
    local profile=CameraEngine.profile
    local distance=clamp(S.dofFocusDistance,1,200)
    local autofocus=S.cameraAutoFocus or profile~=nil
    if autofocus then
        local sample=CameraEngine.sampleDistance(camera)
        distance=sample or (CameraEngine.target and CameraEngine.target.FocusDistance)
            or distance
    end
    local radius=clamp(S.dofInFocusRadius,0,100)
    local near=clamp(S.dofNearIntensity,0,1)
    local far=clamp(S.dofFarIntensity,0,1)
    if profile=="Portrait" then
        radius=clamp(distance*.22,3,18);near=.035;far=.35
    elseif profile=="Photography" then
        radius=clamp(distance*.36,6,45);near=.015;far=.20
    elseif S.cameraAdaptiveDOF and autofocus then
        radius=clamp(math.max(radius*.45,distance*.24),2,100)
        far=far*clamp(1-distance/240,.30,1)
        near=near*clamp(distance/25,0,1)
    end
    -- Photo profiles protect foreground readability and soften far blur
    -- as subjects become distant. Manual controls retain their full range.
    if profile~=nil then
        far=far*clamp(1-distance/300,.35,1)
        near=near*clamp(distance/15,0,1)
    end
    local scale=if Performance.opticalLevel()==2 then .45 elseif Performance.opticalLevel()==1 then .75 else 1
    return {FocusDistance=distance,InFocusRadius=radius,NearIntensity=near*scale,FarIntensity=far*scale}
end
function CameraEngine.sync()
    local camera=Workspace.CurrentCamera
    local fx=findOwnedEffect("XWM_DOF")
    local active=Suite.Alive and S.enabled and S.lightingEnabled and Performance.opticalLevel()<3
        and (S.dofEnabled or CameraEngine.profile~=nil)
    if CameraEngine.camera~=camera then
        CameraEngine.camera=camera
        CameraEngine.target=nil
    end
    if not active or not camera then
        if fx then fx.Enabled=false end
        CameraEngine.effect=nil
        CameraEngine.target=nil
        Suite.CameraDiagnostics=nil
        return
    end
    if CameraEngine.hasExternalDOF(camera,fx) then
        if fx then fx.Enabled=false end
        CameraEngine.effect=nil
        CameraEngine.target=nil
        Suite.CameraDiagnostics={Mode=CameraEngine.profile or "Manual",Status="External DOF"}
        return
    end
    if not fx then fx=getEffect("DepthOfFieldEffect","XWM_DOF") end
    if CameraEngine.effect~=fx or not fx.Enabled then
        -- Initialize with no blur; avoid a visible flash on activation.
        fx.FocusDistance=clamp(S.dofFocusDistance,1,200)
        fx.InFocusRadius=clamp(S.dofInFocusRadius,0,100)
        fx.NearIntensity=0;fx.FarIntensity=0
        fx.Enabled=true
    end
    CameraEngine.effect=fx
    CameraEngine.target=CameraEngine.computeTarget(camera)
    Suite.CameraDiagnostics={Mode=CameraEngine.profile or "Manual",Status="Active",
        FocusDistance=CameraEngine.target.FocusDistance,InFocusRadius=CameraEngine.target.InFocusRadius}
end
function CameraEngine.setProfile(profile)
    CameraEngine.profile=profile
    CameraEngine.target=nil
    CameraEngine.elapsed=0
    CameraEngine.sync()
    if CameraEngine.drawGuide then CameraEngine.drawGuide() end
end
function CameraEngine.step(dt)
    if not Suite.Alive then return end
    if CameraEngine.drawGuide then CameraEngine.drawGuide() end
    if not S.enabled or not S.lightingEnabled then return end
    if not S.dofEnabled and CameraEngine.profile==nil then return end
    CameraEngine.elapsed+=math.max(0,dt)
    CameraEngine.writeElapsed+=math.max(0,dt)
    -- At most four optical samples per second in steady state.
    local interval=if Performance.opticalLevel()>=2 then .75 elseif Performance.opticalLevel()==1 then .4 else .25
    if CameraEngine.elapsed>=interval or CameraEngine.camera~=Workspace.CurrentCamera then
        CameraEngine.elapsed=0
        local ok,err=pcall(CameraEngine.sync)
        if not ok then Suite.LastVisualError=tostring(err);return end
    end
    local fx,target=CameraEngine.effect,CameraEngine.target
    if not fx or fx.Parent~=Lighting or not fx.Enabled or not target then return end
    if CameraEngine.writeElapsed<1/30 then return end
    local elapsed=math.min(CameraEngine.writeElapsed,.25)
    CameraEngine.writeElapsed=0
    local tau=1.55-1.30*clamp(S.focusSpeed,0,1)
    local alpha=1-math.exp(-elapsed/tau)
    for _,key in ipairs({"FocusDistance","InFocusRadius","NearIntensity","FarIntensity"}) do
        local current=fx[key]
        local difference=target[key]-current
        if math.abs(difference)>.0001 then safeSet(fx,key,current+difference*alpha) end
    end
end
function Performance.applyBloom()
    local bloom=findOwnedEffect("XWM_Bloom")
    if not bloom or not S.enabled or not S.lightingEnabled then return end
    local tier=Performance.opticalLevel()
    local profile=MODE_PROFILES[S.mode] or MODE_PROFILES.Auto
    local glow=if S.sunRaysEnabled then S.sunlightGlow else 0
    local soft=S.highlightSoftness
    local protection=S.highlightProtection
    local scale=({1,.72,.38,0})[tier+1]
    bloom.Intensity=clamp(S.bloomIntensity*profile.bloom*(1-protection*.24)
        *(1+.22*glow)*(1-.22*soft)*scale,0,.38)
    bloom.Size=clamp((S.bloomSize+18*soft)*math.max(.50,scale),0,56)
    bloom.Threshold=clamp(S.bloomThreshold+.14*protection-.07*glow+.04*soft,.65,2)
    bloom.Enabled=tier<3
end
local function applyLighting()
    if not Suite.Alive or not S.enabled or not S.lightingEnabled then return end
    local profile=MODE_PROFILES[S.mode] or MODE_PROFILES.Auto
    if profile.clock~=nil then managedSet(Lighting,"ClockTime",profile.clock) end
    -- Gentle tone mapping of existing game lighting:
    -- highlight protection reduces overexposure; shadow lift raises ambient
    -- only, leaving unlit places darker than sunlit ones.
    local protection=S.highlightProtection
    local brightness=clamp(S.brightness,.5,4)
    local exposure=lightState.exposureBase(S.exposure,profile.exposure)
    managedSet(Lighting,"Brightness",brightness)
    managedSet(Lighting,"EnvironmentDiffuseScale",S.envDiffuse)
    -- Reduce environmental highlight strength without changing materials or maps.
    -- This is an approximation, not a specular anti-aliasing filter.
    local soft=S.highlightSoftness
    -- Global environment specular only; no new illumination or local light sources.
    local retention=clamp(S.specularRetention,0,1)
    local specular=clamp(S.envSpecular*(1-.35*soft*(1-retention)),0,1)
    managedSet(Lighting,"EnvironmentSpecularScale",specular)
    managedSet(Lighting,"ExposureCompensation",exposure)
    managedSet(Lighting,"GlobalShadows",true)
    managedSet(Lighting,"ShadowSoftness",S.shadowSoftness)
    local baseAmbient=managedBase(Lighting,"Ambient") or Color3.fromRGB(75,75,75)
    local baseOutdoor=managedBase(Lighting,"OutdoorAmbient") or Color3.fromRGB(110,110,110)
    local lift=clamp(.12+.72*S.shadowLift,0,.84)
    if S.mode=="Auto" or S.mode=="Realistic" then
        managedSet(Lighting,"Ambient",lightState.liftAmbient(baseAmbient,profile.ambient,lift))
        managedSet(Lighting,"OutdoorAmbient",lightState.liftAmbient(baseOutdoor,profile.outdoor,lift*.66))
    else
        managedSet(Lighting,"Ambient",baseAmbient:Lerp(profile.ambient,lift))
        managedSet(Lighting,"OutdoorAmbient",baseOutdoor:Lerp(profile.outdoor,lift*.66))
    end
    -- Preserve authored global light shifts instead of stacking another tint.
    restoreManaged(Lighting,"ColorShift_Top")
    restoreManaged(Lighting,"ColorShift_Bottom")
    captureDynamicBaseline()

    getEffect("BloomEffect","XWM_Bloom")
    Performance.applyBloom()
    gradeState.sync(profile)

    CameraEngine.sync()

    local at=findSceneEffect("Atmosphere","XWM_Atmosphere")
    if oldAtmosphere and oldAtmosphere~=at then
        restoreManaged(oldAtmosphere)
        oldAtmosphere=nil
    end
    if S.fogEnabled then
        if not at then at=getEffect("Atmosphere","XWM_Atmosphere") end
        if at~=findOwnedEffect("XWM_Atmosphere") then oldAtmosphere=at end
    else
        if oldAtmosphere then restoreManaged(oldAtmosphere);oldAtmosphere=nil end
        destroyOwnedEffect("XWM_Atmosphere")
        at=nil
    end
    -- Phase 06 binds atmosphere after resolving effect ownership.
    -- Sun rays are directional light scattering around the sun;
    -- they are not true per-lamp volumetric beams.
    local rays=findSceneEffect("SunRaysEffect","XWM_SunRays")
    if previousSunRays and previousSunRays~=rays then
        restoreManaged(previousSunRays)
        previousSunRays=nil
    end
    if S.sunRaysEnabled then
        if not rays then rays=getEffect("SunRaysEffect","XWM_SunRays") end
        if rays~=findOwnedEffect("XWM_SunRays") then previousSunRays=rays end
    else
        if previousSunRays then restoreManaged(previousSunRays);previousSunRays=nil end
        destroyOwnedEffect("XWM_SunRays")
        rays=nil
    end
    -- Sun rays are native screen-space sun halos, not local volumetric beams.
    if rays then managedSet(rays,"Enabled",true) end
    AtmosphereEngine.reset()
    AtmosphereEngine.bind(at,"fog",at~=nil and at==findOwnedEffect("XWM_Atmosphere"))
    AtmosphereEngine.bind(rays,"rays",rays~=nil and rays==findOwnedEffect("XWM_SunRays"))
    AtmosphereEngine.update(true)

    managedSet(Terrain,"WaterReflectance",S.terrainWaterReflectance)
    managedSet(Terrain,"WaterTransparency",S.terrainWaterTransparency)
    managedSet(Terrain,"WaterWaveSize",S.terrainWaterWaveSize)
    managedSet(Terrain,"WaterWaveSpeed",S.terrainWaterWaveSpeed)
end
local function restoreLighting()
    CameraEngine.reset()
    AtmosphereEngine.reset()
    resetColorGrade()
    resetDynamicLighting()
    restoreManaged(Lighting)
    restoreManaged(Terrain)
    if oldAtmosphere then restoreManaged(oldAtmosphere);oldAtmosphere=nil end
    if previousSunRays then restoreManaged(previousSunRays);previousSunRays=nil end
    for name in pairs(ownedEffects) do destroyOwnedEffect(name) end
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
-- Phase 04: classify authored materials without mutating native Material,
-- MaterialVariant, texture maps, color, geometry or physical properties.
local MaterialEngine={
    service=game:GetService("MaterialService"),
    classes={
        Fabric="fabric",Carpet="fabric",Leather="leather",
        Metal="metal",DiamondPlate="metal",Foil="metal",CorrodedMetal="corroded",
        Plastic="plastic",SmoothPlastic="plastic",
        Wood="wood",WoodPlanks="wood",
        Asphalt="stone",Concrete="stone",Pavement="stone",Cobblestone="stone",
        Slate="stone",Rock="stone",Brick="stone",Basalt="stone",Limestone="stone",
        Sandstone="stone",Granite="stone",Marble="polished",CeramicTiles="polished",
        Glass="protected",ForceField="protected",Neon="protected",Ice="protected",
        Glacier="protected",Water="protected",CrackedLava="protected",
        Grass="matte",LeafyGrass="matte",Ground="matte",Mud="matte",
        Sand="matte",Snow="matte",Rubber="matte",Cardboard="matte",
        Plaster="matte",Salt="matte",Pebble="matte",
    },
}
function MaterialEngine.protectedSurface(part,allowClassicTexture,baseMaterial)
    if part:GetAttribute("XWM_PreserveMaterial")==true then return true end
    if part.MaterialVariant~="" or part:FindFirstChildOfClass("SurfaceAppearance")
        or part:FindFirstChildOfClass("WrapLayer") then return true end
    -- MaterialService can override the base material without an explicit
    -- MaterialVariant on the instance. Preserve that authored variant too.
    local ok,variant=pcall(function()
        return MaterialEngine.service:GetBaseMaterialOverride(baseMaterial or part.Material)
    end)
    if ok and type(variant)=="string" and variant~="" then return true end
    -- Only allowlisted avatar parts may opt into classic texture reflectance.
    if allowClassicTexture then return false end
    -- A texture can carry baked cloth, skin, face, lighting or other detail.
    -- Avoid artificial reflectance and glass overlays on those surfaces.
    if part:IsA("MeshPart") and part.TextureID~="" then return true end
    local mesh=part:FindFirstChildOfClass("SpecialMesh")
    if mesh and mesh.TextureId~="" then return true end
    if part:FindFirstChildOfClass("Decal") or part:FindFirstChildOfClass("Texture") then
        return true
    end
    return false
end
function MaterialEngine.classicClothing(part,model)
    local name=part.Name
    local torso=name=="Torso" or name=="UpperTorso" or name=="LowerTorso"
    local arm=string.find(name,"Arm",1,true)~=nil or string.find(name,"Hand",1,true)~=nil
    local leg=string.find(name,"Leg",1,true)~=nil or string.find(name,"Foot",1,true)~=nil
    local shirt=model:FindFirstChildOfClass("Shirt")
    local pants=model:FindFirstChildOfClass("Pants")
    local graphic=model:FindFirstChildOfClass("ShirtGraphic")
    return (shirt~=nil and (torso or arm)) or (pants~=nil and (torso or leg))
        or (graphic~=nil and torso)
end
function MaterialEngine.classify(part,model,target,allowClassicTexture)
    if MaterialEngine.protectedSurface(part,allowClassicTexture) then return "protected" end
    if target=="body" and model and MaterialEngine.classicClothing(part,model) then
        return "fabric"
    end
    local class=MaterialEngine.classes[part.Material.Name]
    if target=="body" and class=="plastic" then return "body" end
    return class or "protected"
end
function MaterialEngine.cap(class)
    if class=="fabric" then return S.fabricSheen end
    if class=="leather" then return S.leatherSheen end
    if class=="metal" then return S.metalSheen end
    if class=="plastic" then return S.plasticSheen end
    if class=="body" then return math.min(S.plasticSheen,.045) end
    if class=="corroded" then return math.min(S.metalSheen,.055) end
    if class=="wood" then return .045 end
    if class=="stone" then return .04 end
    if class=="polished" then return .15 end
    return 0
end
function MaterialEngine.glossValue(raw,bias,boost,cap,original,mode)
    raw=clamp(raw,0,1)
    local result=1-(1-raw)^1.6
    result=clamp(result+result*(1-result)*clamp(bias,0,1),0,1)
    result=clamp(result*(1+boost),0,1)
    if mode=="Legacy" then return math.max(original,result) end
    return if cap>original then original+(cap-original)*result else original
end
-- Phase 13: optional material-aware highlight restraint. No normal-map or
-- roughness-map reconstruction; never write material, color or texture assets.
function MaterialEngine.fidelityCap(cap,class,mode,luminance,detail,balance)
    if mode=="Legacy" or cap<=0 then return cap end
    local sensitive=if class=="fabric" then .85 elseif class=="body" then 1
        elseif class=="plastic" then .75 elseif class=="leather" then .45
        elseif class=="metal" or class=="polished" then .10 else .30
    local bright=clamp(luminance,0,1)
    -- Small restraint only: at most 24% of the prior cap, not a new hard ceiling.
    return cap*(1-.24*sensitive*clamp(detail,0,1)*clamp(balance,0,1)*(.45+.55*bright))
end
function MaterialEngine.luminance(color)
    return .2126*color.R+.7152*color.G+.0722*color.B
end
-- Original v1.7.1 coating: the original curve AND native material selection.
-- Keep the v1.7.1 head/accessory allowlist and later authored-PBR/variant opt-outs.
function MaterialEngine.originalGlossValue(requested,bias,boost,target)
    local raw=clamp(requested,0,1)
    local result=1-(1-raw)^1.6
    -- Extra coating bias, monotonic with exact 0 and 1 endpoints.
    -- This does not measure ambient light or create reflections in total darkness.
    result=clamp(result+result*(1-result)*clamp(bias,0,1),0,1)
    if target=="accessory" then
        result=clamp(result*(1+boost),0,1)
    end
    return result
end
function MaterialEngine.originalEligible(part,model,material,shiny)
    local target=glossTarget(part,model)
    if target==nil or (target=="accessory" and not shiny) then return nil end
    local base=managedBase(part,"Material")
    if not base or MaterialEngine.protectedSurface(part,true,base)
        or MaterialEngine.protectedSurface(part,true,material) then return nil end
    return target
end
-- Direct mode follows the supplied makeCharacterShiny implementation.
-- The only exceptions are root/head protection and an explicit authored opt-out.
function MaterialEngine.directTarget(part,model,shiny)
    if not part:IsA("BasePart") or not part:IsDescendantOf(model) then return nil end
    if part:GetAttribute("XWM_PreserveMaterial")==true then return nil end
    local node=part
    local accessory=nil
    while node and node~=model do
        if node.Name=="Head" or node.Name=="HumanoidRootPart" then return nil end
        if node:IsA("Accessory") then accessory=node end
        node=node.Parent
    end
    if not accessory then return "body" end
    if not shiny then return nil end
    local kind=accessory.AccessoryType.Name
    if kind=="Hat" or kind=="Hair" or kind=="Face" or kind=="Eyebrow" or kind=="Eyelash" then return nil end
    -- Protect head-mounted accessories even when AccessoryType is incorrect.
    local handle=accessory:FindFirstChild("Handle")
    if handle then
        for _,joint in ipairs(handle:GetChildren()) do
            if joint:IsA("JointInstance") or joint:IsA("WeldConstraint") then
                local other=if joint.Part0==handle then joint.Part1 elseif joint.Part1==handle then joint.Part0 else nil
                if other and other.Name=="Head" then return nil end
            end
        end
        local head=model:FindFirstChild("Head")
        if head then
            for _,attachment in ipairs(handle:GetChildren()) do
                if attachment:IsA("Attachment") and head:FindFirstChild(attachment.Name) then return nil end
            end
        end
    end
    return "accessory"
end
function MaterialEngine.directGlossValue(requested)
    return clamp(requested,0,1)
end
function MaterialEngine.applyOriginal(part,model,material,requested,bias,boost,shiny,direct)
    local target=if direct then MaterialEngine.directTarget(part,model,shiny)
        else MaterialEngine.originalEligible(part,model,material,shiny)
    if not target then restorePart(part);return false end
    if not managedSet(part,"Material",material) then restorePart(part);return false end
    local reflectance=if direct then MaterialEngine.directGlossValue(requested)
        else MaterialEngine.originalGlossValue(requested,bias,boost,target)
    if not managedSet(part,"Reflectance",reflectance) then
        restorePart(part);return false
    end
    partOriginals[part]=true
    return true
end
local function applyCharacterPart(part,model)
    if not Suite.Alive or not S.enabled or not S.charEnabled then restorePart(part);return end
    if S.glossMode=="Original" or S.glossMode=="Direct" then
        MaterialEngine.applyOriginal(part,model,S.charMaterial,S.charReflectance,S.charGlossBias,S.charAccessoryBoost,S.shinyAccessories,S.glossMode=="Direct")
        return
    end
    local target=glossTarget(part,model)
    if target==nil or (target=="accessory" and not S.shinyAccessories) then
        restorePart(part)
        return
    end
    -- Keep face/head allowlist, PBR, layered clothes and original material.
    restoreManaged(part,"Material")
    local mode=S.glossMode
    local class=MaterialEngine.classify(part,model,target,mode~="Natural")
    if class=="protected" or class=="matte" then restorePart(part);return end
    local cap=MaterialEngine.cap(class)
    if mode=="Enhanced" then
        local caps={fabric=.32,leather=.48,metal=.75,plastic=.60,body=.55,
            corroded=.20,wood=.16,stone=.20,polished=.65}
        cap=math.max(cap,caps[class] or 0)
    elseif mode=="Legacy" then
        cap=1
    end
    if S.visualFidelity and mode~="Legacy" then
        cap=MaterialEngine.fidelityCap(cap,class,mode,MaterialEngine.luminance(part.Color),S.textureDetail,S.specularBalance)
    end
    if cap<=0 then restorePart(part);return end
    local originalReflectance=managedBase(part,"Reflectance")
    if originalReflectance==nil then restorePart(part);return end
    partOriginals[part]=true
    local reflectance=MaterialEngine.glossValue(S.charReflectance,S.charGlossBias,
        if target=="accessory" then S.charAccessoryBoost else 0,cap,originalReflectance,mode)
    managedSet(part,"Reflectance",reflectance)
end
local function applyCharacter(model)
    if not Suite.Alive or not model or not model:IsDescendantOf(Workspace) then return end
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
function MaterialEngine.revalidate()
    local batch={}
    for part in pairs(partOriginals) do batch[#batch+1]=part end
    for index,part in ipairs(batch) do
        if not Suite.Alive or not S.enabled or not S.charEnabled then return end
        if partOriginals[part] then
            local ok,err=pcall(function()
                local model=if part:IsDescendantOf(Workspace) then characterAncestor(part) else nil
                if not model then restorePart(part)
                else
                    applyCharacterPart(part,model)
                end
            end)
            if not ok then Suite.LastVisualError=tostring(err) end
        end
        if index%48==0 then task.wait() end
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
-- Phase 05: native environment reflections remain the primary lighting
-- mechanism. The optional film is a cosmetic, sky-reflecting planar coat.
-- Never use a glass shell or claim screen-space reflections.
local ReflectionEngine={
    caps={stone=.075,polished=.13,metal=.15,plastic=.045},
    weights={stone=.85,polished=1,metal=.85,plastic=.45},
}
function ReflectionEngine.face(part)
    if S.wetMode~="Adaptive" then return ReflectionEngine.originalGeometry(part,S.wetMode,S.applyToFloors,S.applyToWalls,S.applyToNamedObjects) end
    local size=part.Size
    local cf=part.CFrame
    local up=cf.UpVector:Dot(Vector3.yAxis)
    local namedFloor=hasName(part.Name,floorNames)
    local namedWall=hasName(part.Name,wallNames)
    -- Names may select a geometrically valid surface, never bypass geometry.
    local thickness=clamp(S.overlayExpand,.012,.05)
    local inset=.025
    local function extent(v) return math.max(.05,v-2*inset) end
    if math.abs(up)>.85 and size.X>4 and size.Z>4
        and (S.applyToFloors or (S.applyToNamedObjects and namedFloor)) then
        local sign=if up>=0 then 1 else -1
        return Vector3.new(extent(size.X),thickness,extent(size.Z)),
            cf*CFrame.new(0,sign*(size.Y/2+thickness/2+.004),0)
    end
    -- Wall coating is opt-in and uses the positive local face of a thin slab.
    if not (S.applyToWalls or (S.applyToNamedObjects and namedWall)) then return nil end
    if size.Y>4 and size.Z>4 and size.X<=math.min(size.Y,size.Z)*.25
        and math.abs(cf.RightVector:Dot(Vector3.yAxis))<.25 then
        return Vector3.new(thickness,extent(size.Y),extent(size.Z)),
            cf*CFrame.new(size.X/2+thickness/2+.004,0,0)
    end
    if size.Y>4 and size.X>4 and size.Z<=math.min(size.Y,size.X)*.25
        and math.abs(cf.LookVector:Dot(Vector3.yAxis))<.25 then
        return Vector3.new(extent(size.X),extent(size.Y),thickness),
            cf*CFrame.new(0,0,size.Z/2+thickness/2+.004)
    end
    return nil
end
-- V9/V10 are separate native Glass profiles, not adaptive material caps.
-- Only owned, anchored, rectangular map decoration is supported.
function ReflectionEngine.originalGeometry(part,mode,floors,walls,named)
    local size,cf=part.Size,part.CFrame
    local up=math.abs(cf.UpVector:Dot(Vector3.yAxis))
    local namedFloor=hasName(part.Name,floorNames)
    local namedWall=hasName(part.Name,wallNames)
    local floor=up>.85 and ((size.X>4 and size.Z>4) or (named and namedFloor))
        and (floors or (named and namedFloor))
    if floor then
        -- V9 and V10 original centered, expanded Glass shell geometry.
        local expand=if mode=="Original V9" then Vector3.new(.1,.05,.1) else Vector3.new(.05,.05,.05)
        return size+expand,cf
    end
    if mode~="Original V10" then return nil end
    local upright=up>.85 and size.Y>4 and
        (size.X<=math.min(size.Y,size.Z)*.25 or size.Z<=math.min(size.Y,size.X)*.25)
    local rotated=up<.5 and size.Y>4
    if (walls and (upright or rotated)) or (named and namedWall) then
        return size+Vector3.new(.04,.04,.04),cf
    end
    return nil
end
function ReflectionEngine.originalValues(color,mode,transparency,reflectance,strength)
    local _,saturation,value=color:ToHSV()
    local base=clamp(transparency,0,1)
    if mode=="Original V9" and saturation>.2 then
        base=math.max(base,.95)
    elseif mode=="Original V10" and (value>.7 or saturation>.3) then
        base=math.max(base,.92)
    end
    strength=clamp(strength,0,1)
    return 1-(1-base)*strength,clamp(reflectance,0,1)*strength,Color3.new(0,0,0)
end
function ReflectionEngine.filmValues(source,class)
    if S.wetMode~="Adaptive" then
        return ReflectionEngine.originalValues(source.Color,S.wetMode,S.overlayTransparency,S.overlayReflectance,S.wetStrength)
    end
    local cap=if S.manualWet then .40 else ReflectionEngine.caps[class] or 0
    local weight=if S.manualWet then 1 else ReflectionEngine.weights[class] or 0
    local strength=clamp(S.wetStrength,0,1)
    local balance=clamp(S.reflectionBalance,0,1)
    local value=select(3,source.Color:ToHSV())
    local daylight=clamp(math.sin((Lighting.ClockTime-6)*math.pi/12),0,1)
    local risk=clamp(.60*value+.40*daylight,0,1)
    local restraint=if S.manualWet then 1 else 1-.45*balance*risk
    if S.visualFidelity and not S.manualWet then
        restraint=restraint*(1-.12*S.specularBalance*risk)
    end
    local reflectance=math.min(math.max(0,cap-source.Reflectance),S.overlayReflectance)*strength*weight*restraint
    -- Reflectance is independent of partial transparency in Roblox.
    -- Cap it separately; make the film nearly clear and source-colored.
    local opacity=clamp((1-S.overlayTransparency)*strength*weight*restraint,0,if S.manualWet then .45 else .12)
    if opacity<.001 and reflectance<.001 then return 1,0,source.Color end
    local transparency=clamp(1-math.max(opacity,.001),if S.manualWet then .55 else .88,.999)
    local darkness=clamp(S.overlayDarkness*strength*weight,0,if S.manualWet then .35 else .07)
    local color=source.Color:Lerp(Color3.new(0,0,0),darkness)
    return transparency,reflectance,color
end
local function wetCandidate(part)
    if not S.wetFilmEnabled or S.wetStrength<=0 or Performance.budget()==0 then return false end
    if S.wetMode=="Adaptive" then
        if not part:IsA("Part") or part.Shape~=Enum.PartType.Block then return false end
    elseif not (part:IsA("Part") or part:IsA("MeshPart") or part:IsA("UnionOperation")) then return false end
    if not part.Anchored or part.Transparency>.02 then return false end
    if part:IsDescendantOf(wetRoot) or characterAncestor(part) then return false end
    if S.wetMode~="Adaptive" then
        if part:GetAttribute("XWM_PreserveMaterial")==true or part.Material==Enum.Material.Glass then return false end
        local ok,variant=pcall(function() return MaterialEngine.service:GetBaseMaterialOverride(Enum.Material.Glass) end)
        if ok and type(variant)=="string" and variant~="" then return false end
        return ReflectionEngine.face(part)~=nil
    end
    if MaterialEngine.protectedSurface(part) then return false end
    -- A custom SmoothPlastic override would texture the film unpredictably.
    local ok,variant=pcall(function()
        return MaterialEngine.service:GetBaseMaterialOverride(Enum.Material.SmoothPlastic)
    end)
    if ok and type(variant)=="string" and variant~="" then return false end
    local class=MaterialEngine.classes[part.Material.Name]
    if not class or not ReflectionEngine.caps[class] then return false end
    if S.smartMaterials and class=="plastic" then return false end
    if part.Reflectance>=(if S.manualWet then .40 else ReflectionEngine.caps[class]) then return false end
    return ReflectionEngine.face(part)~=nil
end
local function updateLayer(source,layer)
    if not layer or not layer.Parent then return end
    local size,cf=ReflectionEngine.face(source)
    if not size then dropLayer(source);return end
    local class=MaterialEngine.classes[source.Material.Name]
    local transparency,reflectance,color=ReflectionEngine.filmValues(source,class)
    -- Avoid redundant property writes during maintenance.
    local material=if S.wetMode=="Adaptive" then Enum.Material.SmoothPlastic else Enum.Material.Glass
    if layer.Material~=material then layer.Material=material end
    if layer.Size~=size then layer.Size=size end
    if layer.CFrame~=cf then layer.CFrame=cf end
    if math.abs(layer.Transparency-transparency)>.001 then layer.Transparency=transparency end
    if math.abs(layer.Reflectance-reflectance)>.001 then layer.Reflectance=reflectance end
    if layer.Color~=color then layer.Color=color end
end
-- Clone the original geometry for the V9/V10 glass coat. Never parent a clone
-- until all cloned children (scripts, joints, textures, effects) are removed.
function ReflectionEngine.createOriginalLayer(source)
    if not source.Archivable then return nil end
    local layer=source:Clone()
    if not layer then return nil end
    layer:ClearAllChildren()
    layer.MaterialVariant=""
    layer.LocalTransparencyModifier=0
    layer.Anchored=true
    layer.CanCollide=false
    layer.CanTouch=false
    layer.CanQuery=false
    layer.CastShadow=false
    layer.Material=Enum.Material.Glass
    layer.Color=Color3.new(0,0,0)
    return layer
end
local function applyWetPart(part)
    if not Suite.Alive or not S.enabled or not S.varnishEnabled or not S.wetFilmEnabled then return end
    if not part:IsDescendantOf(Workspace) or not wetCandidate(part) then dropLayer(part);return end
    ensureWetRoot()
    local layer=layers[part]
    if layer and layer.Parent~=wetRoot then
        dropLayer(part)
        layer=nil
    end
    if not layer then
        if layerCount>=Performance.budget() then return end
        layer=if S.wetMode=="Adaptive" then Instance.new("Part") else ReflectionEngine.createOriginalLayer(part)
        if not layer then return end
        layer.Name="XWM_WetOverlay"
        layer.Anchored=true
        layer.CanCollide=false
        layer.CanTouch=false
        layer.CanQuery=false
        layer.CastShadow=false
        layer.Material=if S.wetMode=="Adaptive" then Enum.Material.SmoothPlastic else Enum.Material.Glass
        layer.Transparency=1
        layer.Locked=true
        layer.Parent=wetRoot
        layers[part]=layer
        layerCount+=1
    end
    updateLayer(part,layer)
end
local function refreshLayers()
    for source,layer in pairs(layers)do
        if not S.enabled or not S.varnishEnabled
            or not source:IsDescendantOf(Workspace)
            or layer.Parent~=wetRoot or not wetCandidate(source) or layerCount>Performance.budget() then
            dropLayer(source)
        else
            updateLayer(source,layer)
        end
    end
end
-- Revalidate only currently allocated films in small batches.
-- No additional full-map scans and no per-frame geometry creation.
function ReflectionEngine.maintain()
    local generation=wetGeneration
    local snapshot={}
    for source,layer in pairs(layers) do
        snapshot[#snapshot+1]={source,layer}
    end
    for i,entry in ipairs(snapshot) do
        if not Suite.Alive or not S.enabled or generation~=wetGeneration then return end
        local source,layer=entry[1],entry[2]
        if layers[source]==layer then
            local ok,err=pcall(function()
                if not S.varnishEnabled or not S.wetFilmEnabled
                    or not source:IsDescendantOf(Workspace)
                    or layer.Parent~=wetRoot or not wetCandidate(source) or layerCount>Performance.budget() then
                    dropLayer(source)
                else
                    updateLayer(source,layer)
                end
            end)
            if not ok then Suite.LastVisualError=tostring(err);dropLayer(source) end
        end
        if i%32==0 then task.wait() end
    end
end
local scanRunning=false
local scanRequested=false
local function scanWet()
    if not Suite.Alive or not S.enabled or not S.varnishEnabled or not S.wetFilmEnabled
        or Performance.budget()==0 or layerCount>=Performance.budget() then return end
    if scanRunning then scanRequested=true;return end
    scanRunning=true
    repeat
        scanRequested=false
        local ok,err=pcall(function()
            ensureWetRoot()
            local generation=wetGeneration
            local count=0
            for _,obj in ipairs(Workspace:GetDescendants()) do
                if not (Suite.Alive and S.enabled and S.varnishEnabled and S.wetFilmEnabled
                    and generation==wetGeneration) then break end
                if layerCount>=Performance.budget() then break end
                if obj:IsA("BasePart") and obj:IsDescendantOf(Workspace)
                    and not obj:IsDescendantOf(wetRoot) then
                    local applied,message=pcall(applyWetPart,obj)
                    if not applied then Suite.LastVisualError=tostring(message) end
                    count+=1
                    local batch=if Performance.level()>=2 then 24 elseif Performance.level()==1 then 60 else 120
                    if count%batch==0 then task.wait() end
                end
            end
        end)
        if not ok then Suite.LastVisualError=tostring(err) end
    until not (scanRequested and Suite.Alive and S.enabled and S.varnishEnabled and S.wetFilmEnabled)
    scanRunning=false
end
-- Trim farther films first only on tier transitions. Destroy instances rather
-- than merely hiding them; release references without touching game assets.
function Performance.trim()
    local budget=Performance.budget()
    if layerCount<=budget then return end
    if budget==0 then clearLayers();return end
    local camera=Workspace.CurrentCamera
    local origin=if camera then camera.CFrame.Position else Vector3.zero
    local ranked={}
    for source in pairs(layers) do
        if not source:IsDescendantOf(Workspace) then dropLayer(source)
        else
            local delta=source.Position-origin
            ranked[#ranked+1]={source=source,distance=delta:Dot(delta)}
        end
    end
    table.sort(ranked,function(a,b) return a.distance>b.distance end)
    for _,item in ipairs(ranked) do
        if layerCount<=budget then break end
        dropLayer(item.source)
    end
end
function Performance.setTier(tier)
    tier=math.floor(clamp(tier,0,3))
    if Performance.tier==tier then return end
    local old=Performance.tier
    Performance.tier=tier
    Performance.lastChange=os.clock()
    Performance.bad=0;Performance.good=0
    if not Suite.Alive or not S.enabled then return end
    Performance.trim()
    if S.lightingEnabled then
        Performance.applyBloom()
        CameraEngine.sync()
        -- Atmosphere update preserves its ownership guards.
        AtmosphereEngine.update(false)
    end
    if tier<old and S.varnishEnabled and S.wetFilmEnabled then task.spawn(scanWet) end
end
function Performance.evaluate()
    local frames,total=Performance.frames,Performance.total
    if frames<1 or total<=0 then return end
    local fps=frames/total
    local slowRatio=Performance.slow/frames
    local peak=Performance.peak
    Performance.lastFPS=fps;Performance.lastMs=1000*total/frames
    Performance.slowRatio=slowRatio
    Performance.resetWindow()
    local ok,memory=pcall(function() return Stats:GetTotalMemoryUsageMb() end)
    Performance.memory=if ok and type(memory)=="number" and memory>=0 then memory else nil
    if not S.adaptivePerformance then Performance.setTier(0)
    else
        local target=clamp(S.targetFPS,30,120)
        local bad=fps<target*.78 or (slowRatio>.40 and fps<target*.88)
        local good=(fps>=target*.95 and slowRatio<.20) or fps>=target*1.08
        Performance.bad=if bad then Performance.bad+1 else 0
        Performance.good=if good then Performance.good+1 else 0
        local elapsed=os.clock()-Performance.lastChange
        if Performance.bad>=3 and elapsed>=6 and Performance.tier<3 then
            Performance.setTier(Performance.tier+1)
        elseif Performance.good>=3 and elapsed>=6 and Performance.tier>0 then
            Performance.setTier(Performance.tier-1)
        end
    end
    Suite.PerformanceDiagnostics={FPS=fps,FrameTimeMs=Performance.lastMs,
        PeakFrameMs=peak*1000,SlowFrameRatio=slowRatio,MemoryMB=Performance.memory,
        Tier=Performance.names[Performance.level()+1],OverlayCount=layerCount,
        OverlayBudget=Performance.budget(),TargetFPS=S.targetFPS}
    if Performance.draw then Performance.draw() end
end
local function fullApply()
    S.enabled=true
    Performance.bad=0;Performance.good=0;Performance.resetWindow()
    if not S.adaptivePerformance then Performance.tier=0 end
    if S.lightingEnabled then applyLighting() else restoreLighting() end
    if not S.charEnabled then restoreCharacterOnly() end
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
        Performance.tier=0;Performance.bad=0;Performance.good=0;Performance.resetWindow()
        Performance.lastFPS=nil;Performance.lastMs=nil;Performance.memory=nil;Performance.slowRatio=0
        Suite.PerformanceDiagnostics=nil
        if Performance.draw then Performance.draw() end
        clearLayers()
        restoreCharacterOnly()
        restoreLighting()
        status="Quality Off"
        return
    end
    -- All quality presets start from one complete baseline. Session/UI
    -- preferences and user-selected time mode are kept unless overridden.
    local keep={enabled=true,autoApply=true,adaptivePerformance=true,targetFPS=true,
        performanceMonitor=true,performanceScaleOptics=true,advancedUI=true,quality=true,mode=true,glossMode=true,wetMode=true}
    restoreParts()
    restoreLighting()
    clearLayers()
    Performance.tier=0
    for _,key in ipairs(SAVE_FIELDS) do
        if not keep[key] then S[key]=PresetUI.defaults[key] end
    end
    for key,value in pairs(preset)do
        if key~="glossMode" or (S.glossMode~="Legacy" and S.glossMode~="Original" and S.glossMode~="Direct") then S[key]=value end
    end
    -- Keep original Glass tuning when changing global quality profiles.
    if S.wetMode~="Adaptive" then
        S.overlayReflectance=.01;S.overlayTransparency=.85;S.wetStrength=1
        S.applyToFloors=true;S.applyToWalls=S.wetMode=="Original V10";S.applyToNamedObjects=true
    end
    S.enabled=true
    fullApply()
    status="Quality "..name
end
local function applyMode(name)
    if not MODE_PROFILES[name] then return end
    local old=S.mode
    S.mode=name
    if MODE_PROFILES[name].clock==nil and MODE_PROFILES[old] and MODE_PROFILES[old].clock~=nil then
        restoreManaged(Lighting,"ClockTime")
    end
    if S.enabled and S.lightingEnabled then applyLighting() end
    status="Mode "..name
end
local function loadSelectedSlot()
    local slot=savedSlots[tostring(selectedSlot)]
    if not slot then status="Slot "..selectedSlot.." masih kosong";return end
    applySnapshot(slot.data)
    Performance.tier=0;Performance.bad=0;Performance.good=0;Performance.resetWindow()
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
    Performance.tier=0;Performance.bad=0;Performance.good=0;Performance.resetWindow()
    Suite.PerformanceDiagnostics=nil
    Performance.lastFPS=nil;Performance.lastMs=nil;Performance.memory=nil;Performance.slowRatio=0
    if Performance.draw then Performance.draw() end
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
local dark=Color3.fromRGB(23,26,32)
local muted=Color3.fromRGB(35,40,49)
local blue=Color3.fromRGB(49,107,177)
local fg=Color3.fromRGB(241,242,247)
local sub=Color3.fromRGB(172,177,187)
local main=make("Frame",gui,{
    Name="Main",Size=UDim2.fromOffset(860,600),
    AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
    BackgroundColor3=dark,BackgroundTransparency=.035,
    BorderSizePixel=0,Visible=false
})
corner(main,12)
make("UIStroke",main,{Color=Color3.fromRGB(100,105,113),Transparency=.55,Thickness=1})
local scale=make("UIScale",main,{Scale=1})
local sidebar=make("Frame",main,{
    Size=UDim2.new(0,190,1,0),BackgroundColor3=Color3.fromRGB(18,21,27),
    BackgroundTransparency=.08,BorderSizePixel=0
})
corner(sidebar,8)
local brand=make("TextLabel",sidebar,{
    Size=UDim2.fromOffset(172,30),Position=UDim2.fromOffset(14,14),
    BackgroundTransparency=1,Text="XANDME VISUAL",
    TextColor3=fg,Font=Enum.Font.GothamBold,TextSize=15,
    TextXAlignment=Enum.TextXAlignment.Left
})
local versionLabel=make("TextLabel",sidebar,{
    Size=UDim2.fromOffset(172,20),Position=UDim2.fromOffset(14,45),
    BackgroundTransparency=1,Text="VISUAL ENGINE  /  v2.8.5",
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
    Position=UDim2.fromOffset(18,5),Size=UDim2.new(1,-218,0,27),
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
PresetUI.minimize=make("TextButton",topbar,{
    Size=UDim2.fromOffset(34,32),AnchorPoint=Vector2.new(1,0),
    Position=UDim2.new(1,-54,0,12),Text="−",TextSize=22,
    BackgroundColor3=Color3.fromRGB(53,53,53),BackgroundTransparency=.25,
    TextColor3=fg,Font=Enum.Font.GothamMedium,AutoButtonColor=true
})
corner(PresetUI.minimize,6)
PresetUI.switch=make("TextButton",topbar,{Size=UDim2.fromOffset(92,30),AnchorPoint=Vector2.new(1,0),
    Position=UDim2.new(1,-94,0,12),BackgroundColor3=muted,Text="Basic",TextSize=12,
    TextColor3=fg,Font=Enum.Font.GothamMedium,AutoButtonColor=true})
corner(PresetUI.switch,6)
Performance.header=make("TextLabel",topbar,{Position=UDim2.fromOffset(18,32),
    Size=UDim2.new(1,-218,0,17),BackgroundTransparency=1,Text="FPS -- | -- ms",
    TextColor3=sub,Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,
    TextTruncate=Enum.TextTruncate.AtEnd})
track(PresetUI.minimize.Activated:Connect(function()
    S.menuOpen=false
    main.Visible=false
end))
track(closeButton.Activated:Connect(function()
    Suite:Destroy()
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
    {"looks","Overview"},
    {"characters","Characters"},
    {"varnish","Reflection"},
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
function PresetUI.isBasicTab(name)
    return name=="looks" or name=="presets" or name=="system"
end
local function showTab(name)
    if not pages[name] or (not S.advancedUI and not PresetUI.isBasicTab(name)) then name="looks" end
    S.selectedTab=name
    for key,page in pairs(pages) do
        local selected=key==name
        page.Visible=selected
        local button=navButtons[key]
        button.Visible=S.advancedUI or PresetUI.isBasicTab(key)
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
    PresetUI.switch.Text=if S.advancedUI then "Advanced" else "Basic"
    PresetUI.switch.BackgroundColor3=if S.advancedUI then blue else muted
end
track(PresetUI.switch.Activated:Connect(function()
    S.advancedUI=not S.advancedUI
    showTab(S.selectedTab)
end))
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
    if PresetUI.switch.Text~=(if S.advancedUI then "Advanced" else "Basic") then showTab(S.selectedTab) end
    statusLabel.Text=string.format("%s  |  %s · %s",status,S.quality,S.mode)
    if Performance.draw then Performance.draw() end
end
local function changed(kind)
    if kind=="camera" or kind=="color" or kind=="materials" or kind=="char" or kind=="wet" or kind=="wetValues" or kind=="lighting" or kind=="fog" then
        S.quality="Custom"
    end
    if kind=="materials" then
        if S.enabled and S.charEnabled then refreshKnownCharacters() else restoreCharacterOnly() end
        refreshLayers();task.spawn(scanWet)
        if S.enabled and S.lightingEnabled then applyLighting() end
    elseif kind=="char" then
        if S.enabled and S.charEnabled then refreshKnownCharacters()
        else restoreCharacterOnly() end
    elseif kind=="wet" then
        if not S.varnishEnabled or not S.wetFilmEnabled then clearLayers()
        else refreshLayers();task.spawn(scanWet)end
    elseif kind=="wetValues" then
        if S.enabled and S.varnishEnabled and S.wetFilmEnabled then
            Performance.trim();refreshLayers();task.spawn(scanWet)
        else clearLayers() end
    elseif kind=="performance" then
        Performance.bad=0;Performance.good=0;Performance.resetWindow()
        if not S.adaptivePerformance then Performance.setTier(0) end
        if S.enabled and S.lightingEnabled then
            Performance.applyBloom();CameraEngine.sync();AtmosphereEngine.update(false)
        end
        if Performance.draw then Performance.draw() end
    elseif kind=="camera" then
        CameraEngine.sync()
        if CameraEngine.drawGuide then CameraEngine.drawGuide() end
    elseif kind=="color" then
        gradeState.sync(MODE_PROFILES[S.mode] or MODE_PROFILES.Auto)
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
    local lastApply=-math.huge
    local function setX(x,commit)
        local width=trackFrame.AbsoluteSize.X
        if width<=0 then return end
        local alpha=clamp((x-trackFrame.AbsolutePosition.X)/width,0,1)
        S[key]=minValue+(maxValue-minValue)*alpha
        draw()
        local now=os.clock()
        -- Heavy edits apply on release; optical/color preview is throttled.
        if commit or ((kind=="color" or kind=="camera") and now-lastApply>=.12) then
            lastApply=now;changed(kind)
        end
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
                callback=setX,page=pages[S.selectedTab],commit=function() changed(kind) end}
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
local looks=section(pages.looks,"QUALITY PROFILES")
optionGrid(looks,QUALITY_ORDER,"quality",applyQuality,2)
local timeOptions=section(pages.looks,"TIME & CINEMATIC MODES")
optionGrid(timeOptions,MODE_ORDER,"mode",applyMode,3)
PresetUI.quick=section(pages.looks,"QUICK CONTROLS")
toggle(PresetUI.quick,"Visual Suite","enabled","system")
toggle(PresetUI.quick,"Adaptive Performance","adaptivePerformance","performance")
toggle(PresetUI.quick,"Wet Reflections","varnishEnabled","wet")
toggle(PresetUI.quick,"Atmosphere","fogEnabled","fog")
toggle(PresetUI.quick,"Depth of Field","dofEnabled","camera")
slider(PresetUI.quick,"Character Gloss","charReflectance",0,1,"char")
slider(PresetUI.quick,"Brightness","brightness",.5,4,"lighting")

local a=section(pages.characters,"CHARACTER GLOSS")
toggle(a,"Aktifkan player dan NPC","charEnabled","char")
toggle(a,"Smart Map Materials","smartMaterials","materials")
optionGrid(a,{"Direct","Original","Legacy","Natural","Enhanced"},"glossMode",function(mode)
    S.glossMode=mode;changed("char");status="Gloss mode: "..mode;syncControls()
end,2)
toggle(a,"Aksesori tubuh ikut mengilap","shinyAccessories","char")
slider(a,"Character Gloss / Direct Reflectance","charReflectance",0,1,"char")
slider(a,"Gloss Boost (curve modes)","charGlossBias",0,1,"char")
slider(a,"Accessory Boost (curve modes)","charAccessoryBoost",0,.6,"char")
slider(a,"Specular Retention (global)","specularRetention",0,1,"lighting")
rowButton(a,"Gloss Boost • Strong",function()
    if S.glossMode=="Direct" then S.charReflectance=.5 else S.charGlossBias=.85 end
    S.specularRetention=1
    changed("char")
    changed("lighting")
    status="Gloss boost aktif";syncControls()
end,Color3.fromRGB(60,88,124))
rowButton(a,"Natural Material Profile",function()
    S.smartMaterials=true;S.glossMode="Natural"
    S.fabricSheen=.035;S.leatherSheen=.09;S.metalSheen=.30;S.plasticSheen=.11
    changed("materials")
    status="Material asli dipertahankan";syncControls()
end)
rowButton(a,"My Original Glossy 0.3",function()
    S.glossMode="Direct";S.charMaterial=Enum.Material.SmoothPlastic
    S.charReflectance=.3;S.shinyAccessories=true
    changed("char");status="Direct reflectance aktif";syncControls()
end,Color3.fromRGB(60,88,124))
rowButton(a,"Original Glossy v1.7.1",function()
    S.glossMode="Original";S.charMaterial=Enum.Material.SmoothPlastic
    S.charReflectance=.45;S.charGlossBias=.45;S.charAccessoryBoost=.12;S.shinyAccessories=true
    changed("char");status="Original v1.7.1 gloss aktif";syncControls()
end,Color3.fromRGB(60,88,124))
rowButton(a,"Material SmoothPlastic (Original)",function()
    S.charMaterial=Enum.Material.SmoothPlastic; if S.glossMode~="Direct" then S.glossMode="Original" end;changed("char")
end)
rowButton(a,"Material Plastic (Original)",function()
    S.charMaterial=Enum.Material.Plastic; if S.glossMode~="Direct" then S.glossMode="Original" end;changed("char")
end)
rowButton(a,"Legacy Character Gloss",function()
    S.glossMode="Legacy";S.charReflectance=.45;S.charGlossBias=.45
    changed("materials")
    status="Legacy reflectance-only aktif";syncControls()
end,Color3.fromRGB(60,88,124))
local materialSection=section(pages.characters,"ADVANCED MATERIAL & TEXTURE")
toggle(materialSection,"Visual Fidelity Refinement","visualFidelity","materials")
slider(materialSection,"Texture Detail Preservation","textureDetail",0,1,"materials")
slider(materialSection,"Natural Specular Balance","specularBalance",0,1,"materials")
slider(materialSection,"Fabric Sheen Cap","fabricSheen",0,.08,"char")
slider(materialSection,"Leather Sheen Cap","leatherSheen",0,.18,"char")
slider(materialSection,"Metal Reflection Cap","metalSheen",0,.45,"char")
slider(materialSection,"Plastic Reflection Cap","plasticSheen",0,.20,"char")
rowButton(a,"Terapkan ke seluruh karakter",function()
    scanCharacters();status="Karakter diperbarui";syncControls()
end,Color3.fromRGB(60,88,124))

local b=section(pages.varnish,"ADVANCED REFLECTION ENGINE")
toggle(b,"Aktifkan lapisan basah","varnishEnabled","wet")
toggle(b,"Wet Overlay (off = native only)","wetFilmEnabled","wet")
optionGrid(b,{"Original V9","Original V10","Adaptive"},"wetMode",function(mode)
    S.wetMode=mode
    S.varnishEnabled=true;S.wetFilmEnabled=true
    if mode~="Adaptive" then
        S.overlayReflectance=.01;S.overlayTransparency=.85;S.wetStrength=1
        S.applyToFloors=true;S.applyToWalls=mode=="Original V10";S.applyToNamedObjects=true
    else
        S.overlayReflectance=.045;S.overlayTransparency=.94;S.wetStrength=.70
        S.overlayDarkness=.025;S.overlayExpand=.015
        S.applyToFloors=true;S.applyToWalls=false;S.applyToNamedObjects=false
    end
    clearLayers();changed("wet")
    status="Wet mode: "..mode;syncControls()
end,3)
slider(b,"Wet Strength","wetStrength",0,1,"wet")
toggle(b,"Manual Wet Intensity","manualWet","wetValues")
slider(b,"Reflection Balance","reflectionBalance",0,1,"wetValues")
slider(b,"Native Environment Specular","envSpecular",0,1,"lighting")
toggle(b,"Lantai dan jalan","applyToFloors","wet")
toggle(b,"Dinding dan bangunan","applyToWalls","wet")
toggle(b,"Deteksi berdasarkan nama","applyToNamedObjects","wet")
slider(b,"Reflectance overlay","overlayReflectance",0,.4,"wetValues")
slider(b,"Transparansi overlay","overlayTransparency",.55,.98,"wetValues")
slider(b,"Darkness overlay","overlayDarkness",0,.35,"wetValues")
slider(b,"Ketebalan film","overlayExpand",.012,.05,"wetValues")
rowButton(b,"Native Reflections Only",function()
    S.wetFilmEnabled=false
    clearLayers()
    changed("wet")
    status="Native environment reflections";syncControls()
end)
rowButton(b,"Natural Wet Film",function()
    S.wetMode="Adaptive";S.varnishEnabled=true;S.wetFilmEnabled=true
    S.smartMaterials=true;S.manualWet=false;S.wetStrength=.70;S.reflectionBalance=.80
    S.overlayReflectance=.045;S.overlayTransparency=.94
    S.overlayDarkness=.025;S.overlayExpand=.015
    S.applyToFloors=true;S.applyToWalls=false;S.applyToNamedObjects=false
    changed("materials")
    status="Natural wet film aktif";syncControls()
end)
rowButton(b,"Terapkan Wet Map",function()
    refreshLayers();task.spawn(scanWet)
    status="Memproses lapisan basah";syncControls()
end)
rowButton(b,"Bersihkan lapisan basah",function()
    clearLayers();status="Lapisan dibersihkan";syncControls()
end,Color3.fromRGB(120,65,79))

local c=section(pages.lighting,"LIGHTING / POST-PROCESSING")
toggle(c,"Aktifkan pencahayaan","lightingEnabled","lighting")
toggle(c,"Dynamic Lighting","dynamicLighting","lighting")
slider(c,"Lighting Adapt Strength","lightingAdaptStrength",0,1,"lighting")
slider(c,"Indoor Shadow Lift","indoorLift",0,1,"lighting")
slider(c,"Lighting Adapt Speed","lightingAdaptSpeed",0,1,"lighting")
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
slider(c,"Terrain Water Reflection","terrainWaterReflectance",0,1,"lighting")
slider(c,"Terrain Water Clarity","terrainWaterTransparency",0,1,"lighting")
rowButton(c,"Terapkan pencahayaan",function()
    applyLighting();status="Pencahayaan diperbarui";syncControls()
end)

local colorSection=section(pages.lighting,"INTELLIGENT COLOR CORRECTION")
toggle(colorSection,"Suite Color Correction","colorCorrectionEnabled","color")
toggle(colorSection,"Respect Map Color Effects","respectSceneColor","color")
toggle(colorSection,"Adaptive Color Grading","adaptiveGrade","color")
slider(colorSection,"Adaptive Strength","adaptiveStrength",0,1,"color")
toggle(colorSection,"Estimated White Balance","autoWhiteBalance","color")
slider(colorSection,"White Balance Strength","whiteBalanceStrength",0,1,"color")
slider(colorSection,"Color Temperature (K)","colorTemperature",3500,9500,"color")
slider(colorSection,"Tint (green / magenta)","colorTint",-1,1,"color")
slider(colorSection,"Natural Saturation","naturalSaturation",0,1,"color")
slider(colorSection,"Highlight Balance","gradeHighlight",0,1,"color")
slider(colorSection,"Shadow Balance","gradeShadow",0,1,"color")
slider(colorSection,"Color Smoothness","colorSmoothness",0,1,"color")
slider(colorSection,"Color Brightness","ccBrightness",-.1,.1,"color")
slider(colorSection,"Contrast","contrast",0,.4,"color")
slider(colorSection,"Saturation","saturation",-.4,.4,"color")
rowButton(colorSection,"Reset Color Grading",function()
    S.colorCorrectionEnabled=true;S.respectSceneColor=true
    S.adaptiveGrade=true;S.adaptiveStrength=.75
    S.autoWhiteBalance=true;S.whiteBalanceStrength=.45
    S.colorTemperature=6500;S.colorTint=0
    S.naturalSaturation=.65;S.gradeHighlight=.60;S.gradeShadow=.50
    S.colorSmoothness=.60;S.ccBrightness=0;S.contrast=.10;S.saturation=.055
    changed("color")
    status="Color grading kembali ke default";syncControls()
end,Color3.fromRGB(60,88,124))

local focusSection=section(pages.lighting,"CINEMATIC CAMERA ENGINE")
toggle(focusSection,"Depth of Field (DOF)","dofEnabled","camera")
toggle(focusSection,"Auto Focus","cameraAutoFocus","camera")
toggle(focusSection,"Adaptive Depth of Field","cameraAdaptiveDOF","camera")
slider(focusSection,"Focus Speed","focusSpeed",0,1,"camera")
slider(focusSection,"Focus Range (studs)","focusRange",20,200,"camera")
slider(focusSection,"Manual / Fallback Distance","dofFocusDistance",1,200,"camera")
slider(focusSection,"In-Focus Radius (studs)","dofInFocusRadius",0,100,"camera")
slider(focusSection,"Near Blur","dofNearIntensity",0,1,"camera")
slider(focusSection,"Far Blur","dofFarIntensity",0,1,"camera")
toggle(focusSection,"Framing Guides","cameraGuides","camera")
rowButton(focusSection,"Portrait Mode (4:5 guide)",function()
    if not S.enabled or not S.lightingEnabled then
        status="Aktifkan suite dan lighting dahulu";syncControls();return
    end
    CameraEngine.setProfile("Portrait")
    S.menuOpen=false;main.Visible=false
    status="Portrait mode aktif";syncControls()
end)
rowButton(focusSection,"Photography Mode (2.39:1 guide)",function()
    if not S.enabled or not S.lightingEnabled then
        status="Aktifkan suite dan lighting dahulu";syncControls();return
    end
    CameraEngine.setProfile("Photography")
    S.menuOpen=false;main.Visible=false
    status="Photography mode aktif";syncControls()
end)
rowButton(focusSection,"Exit Photo Mode",function()
    CameraEngine.setProfile(nil)
    status="Mode foto nonaktif";syncControls()
end,Color3.fromRGB(120,65,79))
rowButton(focusSection,"Reset DOF",function()
    S.dofEnabled=false;S.cameraAutoFocus=true;S.cameraAdaptiveDOF=true
    S.focusSpeed=.60;S.focusRange=160;S.cameraGuides=true
    S.dofFocusDistance=24;S.dofInFocusRadius=20
    S.dofNearIntensity=0;S.dofFarIntensity=.12
    CameraEngine.setProfile(nil)
    changed("camera")
    status="DOF kembali ke default";syncControls()
end)
-- Non-interactive framing overlay, owned by this suite only.
-- No cropping, capture automation or hiding of game-owned UI.
CameraEngine.guide=make("Frame",gui,{Name="XWM_PhotoGuide",BackgroundTransparency=1,
    AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
    Size=UDim2.fromScale(.8,.8),Visible=false,Active=false,ZIndex=1})
make("UIStroke",CameraEngine.guide,{Color=Color3.fromRGB(240,240,240),Transparency=.35,Thickness=1})
for _,v in ipairs({1/3,2/3}) do
    make("Frame",CameraEngine.guide,{Position=UDim2.fromScale(v,0),Size=UDim2.new(0,1,1,0),
        BackgroundColor3=Color3.fromRGB(240,240,240),BackgroundTransparency=.65,
        BorderSizePixel=0,Active=false,ZIndex=1})
    make("Frame",CameraEngine.guide,{Position=UDim2.fromScale(0,v),Size=UDim2.new(1,0,0,1),
        BackgroundColor3=Color3.fromRGB(240,240,240),BackgroundTransparency=.65,
        BorderSizePixel=0,Active=false,ZIndex=1})
end
function CameraEngine.drawGuide()
    local guide=CameraEngine.guide
    if not guide or not guide.Parent then return end
    local profile=CameraEngine.profile
    local camera=Workspace.CurrentCamera
    local visible=Suite.Alive and S.enabled and S.lightingEnabled and S.cameraGuides
        and profile~=nil and camera~=nil and not S.menuOpen
    if guide.Visible~=visible then guide.Visible=visible end
    if not visible then return end
    local vp=camera.ViewportSize
    if vp.X<=0 or vp.Y<=0 then return end
    local aspect=if profile=="Portrait" then 4/5 else 2.39
    local width=math.min(vp.X*.85,vp.Y*.80*aspect)
    local size=UDim2.fromOffset(width,width/aspect)
    if guide.Size~=size then guide.Size=size end
end
local fogSection=section(pages.fog,"ATMOSPHERE & ENVIRONMENT ENGINE")
toggle(fogSection,"Adaptive Atmosphere","adaptiveAtmosphere","fog")
slider(fogSection,"Atmosphere Adapt Strength","atmosphereAdaptStrength",0,1,"fog")
slider(fogSection,"Distance Detail Protection","distanceDetail",0,1,"fog")
slider(fogSection,"Night Atmosphere","nightAtmosphere",0,1,"fog")
slider(fogSection,"Atmosphere Smoothness","atmosphereSmoothness",0,1,"fog")
toggle(fogSection,"Aktifkan kabut atmosfer","fogEnabled","fog")
slider(fogSection,"Fog Density","atmosphereDensity",0,.6,"fog")
slider(fogSection,"Fog Haze","atmosphereHaze",0,3.5,"fog")
slider(fogSection,"Fog Glare","atmosphereGlare",0,1,"fog")
slider(fogSection,"Fog Offset","atmosphereOffset",-.35,.65,"fog")
slider(fogSection,"Jarak kabut (perkiraan)","fogDistance",0,1,"fog")
slider(fogSection,"Fog Color Tint","fogTint",0,1,"fog")
rowButton(fogSection,"Natural Distance Haze",function()
    S.fogEnabled=true;S.adaptiveAtmosphere=true
    S.atmosphereDensity=.19;S.atmosphereHaze=.65;S.atmosphereGlare=.035
    S.atmosphereOffset=.04;S.fogDistance=.65;S.fogTint=.45
    S.distanceDetail=.85;S.atmosphereAdaptStrength=.65
    changed("fog")
    status="Natural distance haze aktif";syncControls()
end)
rowButton(fogSection,"Natural Night Atmosphere",function()
    S.fogEnabled=true;S.adaptiveAtmosphere=true;S.mode="Night"
    S.atmosphereDensity=.20;S.atmosphereHaze=.70;S.atmosphereGlare=.025
    S.nightAtmosphere=.75;S.distanceDetail=.75;S.fogDistance=.62
    changed("fog")
    status="Night atmosphere aktif";syncControls()
end)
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
    Size=UDim2.new(1,0,0,math.ceil(PresetUI.slotCount/3)*37),BackgroundTransparency=1
})
make("UIGridLayout",slotRow,{
    CellSize=UDim2.new(1/3,-7,0,34),
    CellPadding=UDim2.fromOffset(7,3),
    SortOrder=Enum.SortOrder.LayoutOrder
})
for i=1,PresetUI.slotCount do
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
rowButton(presetSection,"Rename slot",function()
    local entry=savedSlots[tostring(selectedSlot)]
    if not entry then status="Slot kosong";syncControls();return end
    local name=string.sub(presetNameBox.Text,1,32)
    if string.match(name,"^%s*$") then name="Preset "..selectedSlot end
    entry.name=name;selectedName=name;saveContainer()
    status="Nama preset diperbarui";syncControls()
end)
local saveInfo=make("TextLabel",presetSection,{
    Size=UDim2.new(1,0,0,50),BackgroundTransparency=1,
    TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,
    TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.Gotham,
    TextSize=11,TextColor3=sub,
    Text=if diskSaveAvailable then
        "Penyimpanan: file lokal executor (jika izin file tersedia). Slot terakhir dimuat otomatis pada eksekusi berikutnya."
        else "Penyimpanan: sesi saja. Executor tidak menyediakan readfile/writefile; preset tidak dijamin tersimpan setelah aplikasi ditutup."
})

PresetUI.transfer=section(pages.presets,"IMPORT / EXPORT JSON")
PresetUI.json=make("TextBox",PresetUI.transfer,{Size=UDim2.new(1,0,0,110),
    BackgroundColor3=Color3.fromRGB(20,24,31),Text="",PlaceholderText="Paste konfigurasi JSON di sini",
    ClearTextOnFocus=false,MultiLine=true,TextWrapped=true,TextSize=11,
    Font=Enum.Font.Code,TextColor3=fg,PlaceholderColor3=sub,
    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
corner(PresetUI.json,6)
make("UIPadding",PresetUI.json,{PaddingTop=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
rowButton(PresetUI.transfer,"Export current configuration",function()
    local ok,encoded=pcall(function()
        return HttpService:JSONEncode({format=PresetUI.format,version=PresetUI.version,settings=snapshot()})
    end)
    if ok then PresetUI.json.Text=encoded;status="JSON siap disalin"
    else status="Export gagal" end
    syncControls()
end)
rowButton(PresetUI.transfer,"Import & apply configuration",function()
    local data,err=PresetUI.decode(PresetUI.json.Text)
    if not data then status=err;syncControls();return end
    -- Validate all values before any writes. Imported data cannot run code.
    restoreParts();clearLayers();restoreLighting()
    Performance.tier=0
    applySnapshot(data)
    if data.quality==nil then S.quality=if S.enabled then "Custom" else "Off" end
    if S.quality=="Off" then S.enabled=false end
    if S.enabled then fullApply() else restoreAll() end
    showTab(S.selectedTab)
    status="Konfigurasi berhasil diimpor";syncControls()
end)
PresetUI.categories={
    {"Character & Materials",{"charEnabled","smartMaterials","glossMode","visualFidelity","textureDetail","specularBalance","shinyAccessories","charReflectance","charAccessoryBoost","charGlossBias","fabricSheen","leatherSheen","metalSheen","plasticSheen"}},
    {"Reflection",{"varnishEnabled","wetFilmEnabled","wetStrength","reflectionBalance","manualWet","wetMode","applyToFloors","applyToWalls","applyToNamedObjects","overlayReflectance","overlayTransparency","overlayDarkness","overlayExpand","maxLayers"}},
    {"Lighting",{"lightingEnabled","dynamicLighting","lightingAdaptStrength","indoorLift","lightingAdaptSpeed","brightness","envSpecular","envDiffuse","exposure","shadowSoftness","shadowLift","highlightProtection","highlightSoftness","shadowDetail","shadowTone","specularRetention","bloomIntensity","bloomSize","bloomThreshold","terrainWaterReflectance","terrainWaterTransparency","terrainWaterWaveSize","terrainWaterWaveSpeed"}},
    {"Color Correction",{"colorCorrectionEnabled","respectSceneColor","adaptiveGrade","adaptiveStrength","autoWhiteBalance","whiteBalanceStrength","colorTemperature","colorTint","naturalSaturation","gradeHighlight","gradeShadow","colorSmoothness","ccBrightness","contrast","saturation"}},
    {"Atmosphere",{"fogEnabled","adaptiveAtmosphere","atmosphereAdaptStrength","distanceDetail","nightAtmosphere","atmosphereSmoothness","atmosphereDensity","atmosphereHaze","atmosphereGlare","atmosphereOffset","fogDistance","fogTint","sunRaysEnabled","sunRaysIntensity","sunRaysSpread","sunlightGlow"}},
    {"Camera",{"dofEnabled","cameraAutoFocus","cameraAdaptiveDOF","focusSpeed","focusRange","cameraGuides","dofFocusDistance","dofInFocusRadius","dofNearIntensity","dofFarIntensity"}},
    {"Performance",{"adaptivePerformance","targetFPS","performanceMonitor","performanceScaleOptics"}},
}
PresetUI.resetSection=section(pages.system,"RESET BY CATEGORY")
for _,category in ipairs(PresetUI.categories) do
    local label,keys=category[1],category[2]
    rowButton(PresetUI.resetSection,"Reset "..label,function()
        for _,key in ipairs(keys) do S[key]=PresetUI.defaults[key] end
        if label=="Character & Materials" then S.charMaterial=Enum.Material.SmoothPlastic end
        S.quality=if S.enabled then "Custom" else "Off"
        if S.enabled then
            if label=="Character & Materials" then changed("materials")
            elseif label=="Reflection" then changed("wet")
            elseif label=="Color Correction" then changed("color")
            elseif label=="Camera" then CameraEngine.setProfile(nil);changed("camera")
            elseif label=="Performance" then Performance.setTier(0);changed("performance")
            else changed("lighting") end
        end
        status=label.." kembali ke default";syncControls()
    end,Color3.fromRGB(60,88,124))
end
local performanceSection=section(pages.system,"ADAPTIVE PERFORMANCE ENGINE")
toggle(performanceSection,"Adaptive Performance","adaptivePerformance","performance")
toggle(performanceSection,"Scale Cinematic Effects","performanceScaleOptics","performance")
toggle(performanceSection,"Performance Monitor","performanceMonitor","performance")
slider(performanceSection,"Target FPS (match client limit)","targetFPS",30,120,"performance")
Performance.label=make("TextLabel",performanceSection,{
    Size=UDim2.new(1,0,0,64),BackgroundTransparency=1,
    Text="Collecting frame-time samples...",TextWrapped=true,
    TextColor3=fg,Font=Enum.Font.Gotham,TextSize=12,
    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center})
function Performance.draw()
    local label=Performance.label
    if not label or not label.Parent then return end
    label.Visible=S.performanceMonitor
    if Performance.header then
        Performance.header.Visible=S.performanceMonitor
        Performance.header.Text=if not S.enabled then "Suite off" elseif Performance.lastFPS then
            string.format("%.0f FPS  |  %.1f ms  |  %s",Performance.lastFPS,Performance.lastMs,Performance.names[Performance.level()+1])
            else "FPS -- | -- ms"
    end
    if not S.performanceMonitor then return end
    if not S.enabled then label.Text="Suite off";return end
    if Performance.lastFPS==nil then label.Text="Collecting frame-time samples...";return end
    local memory=if Performance.memory then string.format("%.0f MB total",Performance.memory) else "N/A"
    label.Text=string.format("%.1f FPS | %.2f ms | slow %.0f%%\nTier: %s | Films: %d / %d\nClient RAM: %s",
        Performance.lastFPS,Performance.lastMs,Performance.slowRatio*100,
        Performance.names[Performance.level()+1],layerCount,Performance.budget(),memory)
end
rowButton(performanceSection,"Reset Adaptive Quality",function()
    Performance.setTier(0);Performance.bad=0;Performance.good=0
    Performance.lastChange=os.clock();Performance.resetWindow()
    Performance.draw();status="Adaptive quality reset";syncControls()
end)
-- Phase 12: diagnostics read the current client state on demand.
-- No player names, account IDs, positions, file paths or network calls.
function Suite:GetVisualReport()
    local report={Version="2.8.5",Studio=RunService:IsStudio(),Enabled=S.enabled,
        Preset=S.quality,GlossMode=S.glossMode,GlossRequested=S.charReflectance,
        OriginalMaterial=S.charMaterial.Name,WetMode=S.wetMode,
        VisualFidelity=S.visualFidelity,TextureDetail=S.textureDetail,SpecularBalance=S.specularBalance,
        LightingEnabled=S.lightingEnabled,EnvironmentSpecular=safeGet(Lighting,"EnvironmentSpecularScale"),
        ActualExposure=safeGet(Lighting,"ExposureCompensation"),ActualBrightness=safeGet(Lighting,"Brightness"),
        ColorCorrectionStatus=if S.enabled and S.lightingEnabled then gradeState.status or "Not evaluated" else "Off",
        OverlayCount=layerCount,OverlayBudget=Performance.budget(),
        PerformanceTier=Performance.names[Performance.level()+1],
        LastVisualError=Suite.LastVisualError and "A visual update reported an error; inspect local Output" or nil,
        Character={Eligible=0,Excluded=0,Protected=0,Managed=0,VisibleReflectance=0,Classes={}}}
    local char=LocalPlayer.Character
    if char then
        for _,part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                local target=if S.glossMode=="Direct" then MaterialEngine.directTarget(part,char,S.shinyAccessories) else glossTarget(part,char)
                if not target or (target=="accessory" and not S.shinyAccessories) then
                    report.Character.Excluded+=1
                else
                    local class=MaterialEngine.classify(part,char,target,S.glossMode~="Natural")
                    report.Character.Classes[class]=(report.Character.Classes[class] or 0)+1
                    local eligible=if S.glossMode=="Direct" then true
                        elseif S.glossMode=="Original" then MaterialEngine.originalEligible(part,char,S.charMaterial,S.shinyAccessories)~=nil
                        else class~="protected" and class~="matte" and MaterialEngine.cap(class)>0
                    if not eligible then
                        report.Character.Protected+=1
                    else
                        report.Character.Eligible+=1
                        if part.Reflectance>.01 then report.Character.VisibleReflectance+=1 end
                    end
                    if partOriginals[part] then report.Character.Managed+=1 end
                end
            end
        end
    end
    -- This indicates property values, not measured pixel reflections.
    report.Performance=Suite.PerformanceDiagnostics
    report.HasOwnBloom=findOwnedEffect("XWM_Bloom")~=nil
    report.HasOwnDOF=findOwnedEffect("XWM_DOF")~=nil
    return report
end
function Suite:RunStudioChecks()
    if not RunService:IsStudio() then return nil,"Studio only" end
    local results={Passed=0,Failed=0,Tests={}}
    local fixtures={}
    local function makeFixture(class,parent,name)
        local obj=Instance.new(class)
        fixtures[#fixtures+1]=obj
        if name then obj.Name=name end
        if parent then obj.Parent=parent end
        return obj
    end
    local function check(name,fn)
        local ok,err=pcall(fn)
        results.Tests[#results.Tests+1]={Name=name,Passed=ok,Error=if ok then nil else tostring(err)}
        if ok then results.Passed+=1 else results.Failed+=1 end
    end
    local function near(a,b) return math.abs(a-b)<.0001 end
    local model=makeFixture("Model")
    local torso=makeFixture("Part",model,"Torso")
    local head=makeFixture("Part",model,"Head")
    local r15=makeFixture("Part",model,"UpperTorso")
    local root=makeFixture("Part",model,"HumanoidRootPart")
    check("R6 and R15 body eligibility",function()
        assert(glossTarget(torso,model)=="body")
        assert(glossTarget(r15,model)=="body")
    end)
    check("Head and root exclusion",function()
        assert(glossTarget(head,model)==nil)
        assert(glossTarget(root,model)==nil)
    end)
    check("Explicit material opt-out",function()
        torso:SetAttribute("XWM_PreserveMaterial",true)
        assert(MaterialEngine.protectedSurface(torso,true))
        torso:SetAttribute("XWM_PreserveMaterial",nil)
    end)
    check("PBR protection in Legacy mode",function()
        local mesh=makeFixture("MeshPart",model,"LeftUpperArm")
        makeFixture("SurfaceAppearance",mesh)
        assert(MaterialEngine.protectedSurface(mesh,true))
    end)
    check("Original v1.7.1 formula and material round trip",function()
        local body=makeFixture("Part",model,"Left Arm")
        body.Material=Enum.Material.Fabric
        body.Reflectance=.15
        local expected=MaterialEngine.originalGlossValue(.45,.45,.12,"body")
        assert(MaterialEngine.applyOriginal(body,model,Enum.Material.SmoothPlastic,.45,.45,.12,true))
        assert(body.Material==Enum.Material.SmoothPlastic)
        assert(near(body.Reflectance,expected))
        assert(MaterialEngine.applyOriginal(body,model,Enum.Material.SmoothPlastic,0,.45,.12,true))
        assert(near(body.Reflectance,0))
        restorePart(body)
        assert(body.Material==Enum.Material.Fabric and near(body.Reflectance,.15))
    end)
    check("Original coating keeps head and authored opt-out unchanged",function()
        local original=head.Material
        assert(not MaterialEngine.applyOriginal(head,model,Enum.Material.SmoothPlastic,1,1,.6,true))
        assert(head.Material==original and near(head.Reflectance,0))
        torso:SetAttribute("XWM_PreserveMaterial",true)
        assert(not MaterialEngine.applyOriginal(torso,model,Enum.Material.SmoothPlastic,1,1,.6,true))
        torso:SetAttribute("XWM_PreserveMaterial",nil)
    end)
    check("Original preset material validation",function()
        local clean=PresetUI.validate({glossMode="Original",charMaterial="Plastic"})
        assert(clean and clean.glossMode=="Original" and clean.charMaterial=="Plastic")
        assert(PresetUI.validate({glossMode="Original",charMaterial="Neon"})==nil)
    end)
    check("Legacy gloss endpoints",function()
        assert(near(MaterialEngine.glossValue(0,.45,0,1,0,"Legacy"),0))
        assert(near(MaterialEngine.glossValue(1,.45,0,1,0,"Legacy"),1))
    end)
    check("Enhanced gloss cap and monotonic response",function()
        local last=0
        for i=0,10 do
            local value=MaterialEngine.glossValue(i/10,.45,0,.32,0,"Enhanced")
            assert(value>=last and value<=.3201);last=value
        end
        assert(near(last,.32))
    end)
    check("Legacy fidelity cap is unchanged",function()
        assert(near(MaterialEngine.fidelityCap(1,"body","Legacy",1,1,1),1))
    end)
    check("Fidelity cap is bounded and material-specific",function()
        local body=MaterialEngine.fidelityCap(.55,"body","Enhanced",1,1,1)
        local metal=MaterialEngine.fidelityCap(.75,"metal","Enhanced",1,1,1)
        assert(body>=.55*.76-.0001 and body<=.55)
        assert(metal/.75>body/.55)
        assert(near(MaterialEngine.fidelityCap(.55,"body","Enhanced",1,0,1),.55))
    end)
    check("Shadow lift does not darken authored ambient",function()
        local base=Color3.new(.8,.3,.1)
        local value=lightState.liftAmbient(base,Color3.new(.4,.5,.2),1)
        assert(near(value.R,base.R) and value.G>=base.G and value.B>=base.B)
        assert(lightState.liftAmbient(base,Color3.new(1,1,1),0)==base)
    end)
    check("Manual exposure has no hidden subtraction",function()
        assert(near(lightState.exposureBase(.02,0),.02))
        assert(near(lightState.exposureBase(.5,.3),.45))
    end)
    check("Authored reflectance floor",function()
        assert(near(MaterialEngine.glossValue(0,0,0,.1,.4,"Natural"),.4))
    end)
    check("Managed restore",function()
        local part=makeFixture("Part")
        part.Reflectance=.1
        assert(managedSet(part,"Reflectance",.6))
        assert(near(part.Reflectance,.6))
        restoreManaged(part)
        assert(near(part.Reflectance,.1))
    end)
    check("Restore preserves external edits",function()
        local part=makeFixture("Part")
        part.Reflectance=.1
        assert(managedSet(part,"Reflectance",.6))
        part.Reflectance=.25
        restoreManaged(part)
        assert(near(part.Reflectance,.25))
    end)
    check("Reject invalid configuration",function()
        assert(PresetUI.validate({glossMode="Invalid"})==nil)
        assert(PresetUI.validate({targetFPS=999})==nil)
        assert(PresetUI.validate({charReflectance="1"})==nil)
    end)
    check("Accept valid partial configuration",function()
        local clean=PresetUI.validate({glossMode="Legacy",charReflectance=1,targetFPS=60})
        assert(clean and clean.glossMode=="Legacy" and clean.charReflectance==1)
    end)
    check("Direct gloss uses requested reflectance exactly",function()
        local body=makeFixture("Part",model,"Right Arm")
        assert(MaterialEngine.applyOriginal(body,model,Enum.Material.SmoothPlastic,.3,.9,.6,true,true))
        assert(near(body.Reflectance,.3) and body.Material==Enum.Material.SmoothPlastic)
        restorePart(body)
    end)
    check("Direct mode coats arbitrary named character descendants",function()
        local folder=makeFixture("Folder",model,"CustomBody")
        local body=makeFixture("Part",folder,"CustomMesh")
        body.Material=Enum.Material.Fabric
        body.Reflectance=.1
        assert(MaterialEngine.applyOriginal(body,model,Enum.Material.SmoothPlastic,.3,.9,.6,true,true))
        assert(body.Material==Enum.Material.SmoothPlastic and near(body.Reflectance,.3))
        restorePart(body)
        assert(body.Material==Enum.Material.Fabric and near(body.Reflectance,.1))
        assert(not MaterialEngine.applyOriginal(head,model,Enum.Material.SmoothPlastic,.3,0,0,true,true))
        assert(not MaterialEngine.applyOriginal(root,model,Enum.Material.SmoothPlastic,.3,0,0,true,true))
        local acc=makeFixture("Accessory",model,"CustomAccessory")
        local handle=makeFixture("Part",acc,"Handle")
        assert(MaterialEngine.directTarget(handle,model,true)=="accessory")
        assert(MaterialEngine.directTarget(handle,model,false)==nil)
        local weld=makeFixture("WeldConstraint",handle,"AccessoryWeld")
        weld.Part0=handle;weld.Part1=head
        assert(MaterialEngine.directTarget(handle,model,true)==nil)
    end)
    check("Original clone keeps shape and removes children",function()
        local source=makeFixture("Part")
        source.Shape=Enum.PartType.Cylinder
        source.Size=Vector3.new(8,5,5)
        makeFixture("Folder",source,"RemoveMe")
        local coat=ReflectionEngine.createOriginalLayer(source)
        assert(coat~=nil)
        fixtures[#fixtures+1]=coat
        assert(coat.Shape==source.Shape and coat.Size==source.Size)
        assert(#coat:GetChildren()==0 and #source:GetChildren()==1)
        assert(coat.Material==Enum.Material.Glass and not coat.CanCollide and not coat.CanQuery and not coat.CanTouch)
    end)
    check("V9 and V10 Glass geometry and color protection",function()
        local floor=makeFixture("Part",nil,"road")
        floor.Size=Vector3.new(10,1,10)
        local v9=ReflectionEngine.originalGeometry(floor,"Original V9",true,false,true)
        assert(v9 and near(v9.X,10.1) and near(v9.Y,1.05))
        local wall=makeFixture("Part",nil,"wall")
        wall.Size=Vector3.new(10,8,1)
        assert(ReflectionEngine.originalGeometry(wall,"Original V9",true,true,true)==nil)
        local v10=ReflectionEngine.originalGeometry(wall,"Original V10",true,true,true)
        assert(v10 and near(v10.Z,1.04))
        local t,r,c=ReflectionEngine.originalValues(Color3.new(.3,.3,.3),"Original V10",.85,.01,1)
        assert(near(t,.85) and near(r,.01) and c==Color3.new(0,0,0))
        assert(near(ReflectionEngine.originalValues(Color3.new(1,0,0),"Original V9",.85,.01,1),.95))
        assert(near(ReflectionEngine.originalValues(Color3.new(1,1,1),"Original V10",.85,.01,1),.92))
    end)
    check("Overlay count within current budget",function()
        assert(layerCount>=0 and layerCount<=Performance.budget())
    end)
    for i=#fixtures,1,-1 do
        restoreManaged(fixtures[i])
        fixtures[i]:Destroy()
    end
    return results
end
PresetUI.diagnostics=section(pages.system,"RUNTIME DIAGNOSTICS")
PresetUI.reportBox=make("TextBox",PresetUI.diagnostics,{Size=UDim2.new(1,0,0,120),
    BackgroundColor3=Color3.fromRGB(20,24,31),Text="Generate a visual report",
    ClearTextOnFocus=false,MultiLine=true,TextWrapped=true,TextSize=11,
    Font=Enum.Font.Code,TextColor3=fg,TextXAlignment=Enum.TextXAlignment.Left,
    TextYAlignment=Enum.TextYAlignment.Top})
corner(PresetUI.reportBox,6)
rowButton(PresetUI.diagnostics,"Generate Visual Report",function()
    local ok,encoded=pcall(function() return HttpService:JSONEncode(Suite:GetVisualReport()) end)
    PresetUI.reportBox.Text=if ok then encoded else "Report unavailable; inspect Output"
    status=if ok then "Diagnostic report ready" else "Diagnostic report failed"
    syncControls()
end)
if RunService:IsStudio() then
    rowButton(PresetUI.diagnostics,"Run Studio Self Tests",function()
        local ok,results=pcall(function() return Suite:RunStudioChecks() end)
        PresetUI.reportBox.Text=if ok then HttpService:JSONEncode(results) else tostring(results)
        status=if ok then ("Studio checks: "..results.Passed.." passed / "..results.Failed.." failed") else "Studio checks failed"
        syncControls()
    end)
end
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
        activeSlider.callback(input.Position.X,true)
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
track(UIS.WindowFocusReleased:Connect(function()
    if activeSlider then
        local drag=activeSlider;activeSlider=nil
        if drag.page then drag.page.ScrollingEnabled=true end
        drag.commit()
    end
    launcherDrag=nil;panelDrag=nil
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
    local width=math.max(1,math.min(860,(vp.X-20)/factor))
    local height=math.max(1,math.min(600,(vp.Y-55)/factor))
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
    if cameraConn then cameraConn:Disconnect();cameraConn=nil end
    local camera=Workspace.CurrentCamera
    if camera then cameraConn=camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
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
local function processQueuedItem(item)
    if not item:IsDescendantOf(Workspace) or item:IsDescendantOf(wetRoot) then return end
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
            if partOriginals[item] then restorePart(item) end
            applyWetPart(item)
        end
    end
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
                local ok,err=pcall(processQueuedItem,item)
                if not ok then Suite.LastVisualError=tostring(err) end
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
            not findOwnedEffect("XWM_Bloom")
            or (S.fogEnabled and not Lighting:FindFirstChildOfClass("Atmosphere"))
            or (S.sunRaysEnabled and not Lighting:FindFirstChildOfClass("SunRaysEffect"))
        ) then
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
        if layer then
            layers[obj]=nil
            layerCount=math.max(0,layerCount-1)
        end
        if layer or partOriginals[obj] then
            task.defer(function()
                if layer then pcall(function() layer:Destroy() end) end
                if partOriginals[obj] and not obj:IsDescendantOf(Workspace) then
                    restorePart(obj)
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
    elseif (obj.Name=="AccessoryWeld" or obj:IsA("SurfaceAppearance") or obj:IsA("WrapLayer")
        or obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SpecialMesh"))
        and obj.Parent and obj.Parent:IsA("BasePart") then
        queueMapPart(obj.Parent)
    elseif obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic") then
        local model=obj.Parent
        local humanoid=model and model:FindFirstChildOfClass("Humanoid")
        if humanoid then queueMapPart(humanoid) end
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
            if not autoActive() or player.Character~=ch or not ch:IsDescendantOf(Workspace) then return end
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

-- Bounded visual update: at most five upward rays per half second.
-- No full-map scans; dynamic properties yield to authored changes.
task.spawn(function()
    while Suite.Alive do
        task.wait(.5)
        if Suite.Alive and S.enabled and S.lightingEnabled and S.dynamicLighting then
            local ok,err=pcall(updateDynamicLighting)
            if not ok then Suite.LastVisualError=tostring(err) end
        end
        if Suite.Alive and S.enabled and S.lightingEnabled then
            if S.adaptiveAtmosphere then
                local ok,err=pcall(AtmosphereEngine.update,false)
                if not ok then Suite.LastVisualError=tostring(err) end
            end
            local ok,err=pcall(gradeState.sync,MODE_PROFILES[S.mode] or MODE_PROFILES.Auto)
            if not ok then Suite.LastVisualError=tostring(err) end
        end
    end
end)

-- Track this single connection so Destroy disconnects it with the other resources.
track(RunService.Heartbeat:Connect(stepColorGrade))
track(RunService.Heartbeat:Connect(CameraEngine.step))
track(RunService.RenderStepped:Connect(Performance.sample))
task.spawn(function()
    while Suite.Alive do
        task.wait(2)
        if not Suite.Alive then break end
        if S.enabled then
            local ok,err=pcall(Performance.evaluate)
            if not ok then Suite.LastVisualError=tostring(err) end
        else
            Performance.resetWindow()
            if Performance.draw then Performance.draw() end
        end
    end
end)

-- Independent low-frequency maintenance; stops after Suite:Destroy().
task.spawn(function()
    while Suite.Alive do
        task.wait(2)
        if Suite.Alive and next(layers) then
            local ok,err=pcall(ReflectionEngine.maintain)
            if not ok then Suite.LastVisualError=tostring(err) end
        end
        if Suite.Alive and S.enabled and S.charEnabled and next(partOriginals) then
            local ok,err=pcall(MaterialEngine.revalidate)
            if not ok then Suite.LastVisualError=tostring(err) end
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
    S.enabled=false;S.menuOpen=false
    scanRequested=false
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
print("[XandMe Wet Visual Suite v2.8.5] Original Character Gloss ready. Press F3 or V.")
