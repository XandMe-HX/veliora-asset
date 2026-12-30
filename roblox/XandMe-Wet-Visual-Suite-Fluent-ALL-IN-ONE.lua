--!nocheck
-- XandMe Wet Visual Suite v5.1.5 | Content Creator Edition
-- V4 reference is opt-in, for personally owned experiences only.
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
    adaptivePerformance=true,targetFPS=60,performanceMonitor=true,performanceScaleOptics=true,
    adaptiveGrade=true,adaptiveStrength=.75,smartMaterials=true,
    visualFidelity=false,textureDetail=.55,specularBalance=.45,
    preserveTextures=true,clarityStrength=.15,
    colorCorrectionEnabled=true,respectSceneColor=true,
    smartCorrectionEnabled=true,smartLook="Natural",smartStrength=.70,
    smartTone=.60,smartColor=.55,smartPreserve=.78,
    giEnabled=false,giMode="Balanced",giStrength=.55,giColorBleed=.65,giDistance=32,
    giLocalLights=false,giLightRange=16,giResponse=.65,
    lensFlareEnabled=false,lensFlareStrength=.42,lensFlareSize=.75,
    motionBlurEnabled=false,motionBlurStrength=.48,motionBlurMax=5,motionBlurSmoothness=.65,
    weatherEnabled=false,weatherMode="Fair",cloudCover=.42,cloudDensity=.55,cloudTint=0,
    wetFilmEnabled=true,wetStrength=1,reflectionBalance=.80,manualWet=false,wetMode="Original V10",
    adaptiveAtmosphere=true,atmosphereAdaptStrength=.65,distanceDetail=.70,nightAtmosphere=.55,atmosphereSmoothness=.65,
    autoWhiteBalance=true,whiteBalanceStrength=.45,colorTemperature=6500,colorTint=0,
    naturalSaturation=.65,gradeHighlight=.60,gradeShadow=.50,colorSmoothness=.60,
    dynamicLighting=true,lightingAdaptStrength=.70,indoorLift=.45,lightingAdaptSpeed=.55,
    cinematicV4=false,v4ExposureEnabled=true,v4ExposureStrength=.65,v4WetResponse=.75,
    v4GlossBody=.55,v4GlossAccessory=.85,v4GlossHair=.30,v4BloomResponse=.70,
    directorInterval=.5,directorGloss=0,charEnabled=true,charReflectance=.30,shinyAccessories=true,shinyHead=false,
    shinyHair=false,shinyHeadAccessories=false,cinematicStrength=1,
    enhancedCharGloss=false,glossBodyWeight=.75,glossAccessoryWeight=1,glossHairWeight=.30,glossHeadWeight=.25,
    enhancedVegetation=true,enhancedWood=true,enhancedMetal=true,enhancedDecor=false,enhancedMapGloss=.75,
    foliageGloss=.8,woodGloss=.85,metalGloss=1,decorGloss=.65,
    shaftEnabled=false,shaftAutoWindows=true,shaftIntensity=.38,shaftSoftness=.8,shaftLength=48,shaftDistance=160,shaftBudget=6,
    waterLightGuard=true,waterGuardStrength=.85,waterOverride=false,
    displayLook="Off",displayStrength=.65,displayShadowGuard=.75,
    varnishEnabled=true,applyToFloors=true,applyToWalls=true,
    applyToNamedObjects=true,overlayReflectance=.01,
    overlayTransparency=.85,overlayDarkness=.12,overlayExpand=.04,
    maxLayers=800,
    lightingEnabled=true,brightness=1.95,envSpecular=1,envDiffuse=.87,
    exposure=-.04,shadowSoftness=.22,shadowLift=.57,highlightProtection=.60,
    bloomIntensity=.15,bloomSize=27,bloomThreshold=1.13,
    contrast=.14,saturation=.12,ccBrightness=0,
    highlightSoftness=.35,shadowDetail=.50,shadowTone=.35,specularRetention=.65,
    freecamSpeed=24,freecamSmoothness=.68,freecamFov=60,freecamSensitivity=.55,
    dofEnabled=false,dofFocusDistance=24,dofInFocusRadius=20,
    dofNearIntensity=0,dofFarIntensity=.12,
    cameraAutoFocus=true,cameraAdaptiveDOF=true,focusSpeed=.60,focusRange=160,cameraGuides=true,
    focusLocalAvatar=true,protectAvatarFocus=true,
    fogEnabled=true,atmosphereDensity=.32,atmosphereHaze=1.50,
    atmosphereGlare=.13,atmosphereOffset=.04,fogDistance=.52,fogTint=.45,
    sunRaysEnabled=true,sunRaysIntensity=.55,sunRaysSpread=.89,
    sunlightGlow=.40,
    celestialEnabled=false,celestialOverrideOrbit=false,celestialTime=17,celestialLatitude=23.5,
    celestialSun=true,celestialMoon=true,celestialSunSize=21,celestialMoonSize=11,celestialStars=3000,
    celestialRotateSky=false,celestialYaw=0,celestialPitch=0,celestialRoll=0,
    celestialBuiltinTextures=true,celestialSunTexture="",celestialMoonTexture="",
    terrainWaterReflectance=.22,terrainWaterTransparency=.25,
    terrainWaterWaveSize=.16,terrainWaterWaveSpeed=14,
    quality="Adaptive Realism",mode="Auto",menuOpen=false,selectedTab="looks",advancedUI=true,uiScale=1,
    menuKey="RightAlt",freeCursor=true,
    uiTheme="Dark",uiMotion="Balanced",uiCompact=false,uiWidth=880,uiHeight=600,
    rainEnabled=false,rainIntensity=.55,rainDensity=.65,rainSpeed=65,rainWind=8,rainDirection=0,rainIndoor=true,rainSplash=true,rainRipple=true,rainDynamicWet=false,rainDrySeconds=45,rainLightning=false,
    lensRainEnabled=false,lensRainSync=true,lensWetness=.5,lensSize=1,lensDensity=.55,lensOpacity=.55,lensFlow=.4,lensLifetime=9,lensEvaporation=.5,lensMotion=true,
}
Suite.Settings=S
Suite.Creator={points={},samples={},sampleIndex=0,scenes={},playing=false,clean=false,freecamArmed=false}
S.shotRoll=0;S.segmentSeconds=3;S.rackSeconds=2;S.focusA=8;S.focusB=32
S.verticalGuide=false;S.exposureLock=false
-- Independent visual-menu shortcuts; never acquire VD's RightControl or the Shift+P chord.
Suite.MenuKeys={"RightAlt","F3","F6","F7","F8","Insert","Home","End"}
function Suite.MenuKeyAllowed(name)
    return type(name)=="string" and table.find(Suite.MenuKeys,name)~=nil
end
Suite.V4={name="Cinematic Reference V4",budgetFactors={1,.60,.28,0},
    glossCaps={metal=.30,polished=.18,plastic=.12,stone=.08,wood=.035,leather=.045},
    wetCaps={stone=.065,polished=.16,metal=.17},wetWeights={stone=.42,polished=1,metal=.85}}
function Suite.V4.allowed()
    return game.CreatorType==Enum.CreatorType.User and game.CreatorId>0 and game.CreatorId==LocalPlayer.UserId
end
function Suite.V4.active()
    return S.cinematicV4 and Suite.V4.allowed()
end
-- Cinematic freecam is a client-side camera tool, independent of the owned-experience V4 preset.
function Suite.FreecamAllowed()
    return true
end
local status="Siap"
-- Runtime scaling is separate from user presets; never persist transient tiers.
local Performance={tier=0,frames=0,total=0,slow=0,peak=0,bad=0,good=0,
    lastChange=-math.huge,lastFPS=nil,lastMs=nil,memory=nil,slowRatio=0,
    factors={1,.80,.55,.30},names={"Full","Balanced","Reduced","Minimal"}}

-- Preset quality data. They adjust only existing, client-side visual settings.
local QUALITY_ORDER={"Performance","Balanced","Adaptive Realism","Realistic","Cinematic","Photorealism","Ultra Realism","Wet Cinematic","Night Realism","Photography","Ultra","High Ultra","Max","Off"}
if Suite.V4.allowed() then table.insert(QUALITY_ORDER,4,Suite.V4.name) end
local QUALITY_PRESETS={
    [Suite.V4.name]={cinematicV4=true,adaptiveGrade=true,adaptiveStrength=.72,smartMaterials=true,
        visualFidelity=true,textureDetail=.70,specularBalance=.80,
        wetFilmEnabled=true,wetStrength=.82,reflectionBalance=.85,manualWet=false,
        varnishEnabled=true,applyToFloors=true,applyToWalls=false,applyToNamedObjects=false,
        overlayReflectance=.095,overlayTransparency=.94,overlayDarkness=.022,overlayExpand=.014,maxLayers=180,
        dynamicLighting=true,lightingAdaptStrength=.76,indoorLift=.34,lightingAdaptSpeed=.48,
        brightness=1.65,envSpecular=.94,envDiffuse=.70,exposure=-.04,shadowSoftness=.35,
        shadowLift=.22,highlightProtection=.83,highlightSoftness=.60,shadowDetail=.44,shadowTone=.32,
        bloomIntensity=.105,bloomSize=17,bloomThreshold=1.25,contrast=.115,saturation=.055,ccBrightness=0,
        autoWhiteBalance=true,whiteBalanceStrength=.38,gradeHighlight=.65,gradeShadow=.35,
        naturalSaturation=.75,colorSmoothness=.70,specularRetention=.90,
        adaptiveAtmosphere=true,atmosphereAdaptStrength=.48,atmosphereDensity=.18,atmosphereHaze=.60,
        atmosphereGlare=.025,atmosphereSmoothness=.75,sunRaysIntensity=.18,sunlightGlow=.09,
        dofEnabled=false},
    ["Adaptive Realism"]={adaptiveGrade=true,adaptiveStrength=.75,smartMaterials=true,
        visualFidelity=false,textureDetail=.55,specularBalance=.45,
        wetFilmEnabled=true,wetStrength=.70,reflectionBalance=.80,
        adaptiveAtmosphere=true,atmosphereAdaptStrength=.65,distanceDetail=.70,nightAtmosphere=.55,atmosphereSmoothness=.65,
        autoWhiteBalance=true,whiteBalanceStrength=.45,colorTemperature=6500,colorTint=0,
        naturalSaturation=.65,gradeHighlight=.60,gradeShadow=.50,colorSmoothness=.60,
        dynamicLighting=true,lightingAdaptStrength=.70,indoorLift=.45,lightingAdaptSpeed=.55,
        charReflectance=.28,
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
    Balanced={charReflectance=.25,
        overlayReflectance=.04,overlayTransparency=.90,overlayDarkness=.07,
        brightness=1.75,exposure=-.10,shadowSoftness=.32,bloomIntensity=.10,
        bloomSize=20,contrast=.09,saturation=.08,shadowLift=.48,highlightProtection=.65,
        atmosphereDensity=.24,atmosphereHaze=.85,
        atmosphereGlare=.06,sunRaysIntensity=.27,sunlightGlow=.20},
    Ultra={charReflectance=.45,
        overlayReflectance=.08,overlayTransparency=.83,overlayDarkness=.12,
        brightness=1.95,exposure=-.04,shadowSoftness=.22,bloomIntensity=.15,
        bloomSize=27,contrast=.14,saturation=.12,shadowLift=.57,highlightProtection=.60,
        atmosphereDensity=.32,atmosphereHaze=1.5,
        atmosphereGlare=.13,sunRaysIntensity=.55,sunlightGlow=.40},
    ["High Ultra"]={charReflectance=.60,
        overlayReflectance=.11,overlayTransparency=.83,overlayDarkness=.13,
        brightness=2.03,exposure=-.02,shadowSoftness=.17,bloomIntensity=.18,
        bloomSize=30,contrast=.16,saturation=.14,shadowLift=.61,highlightProtection=.60,
        atmosphereDensity=.35,atmosphereHaze=1.75,
        atmosphereGlare=.17,sunRaysIntensity=.68,sunlightGlow=.46},
    Max={charReflectance=.78,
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
        visualFidelity=true,textureDetail=.85,specularBalance=.70,
        envDiffuse=.96,shadowSoftness=.47,highlightProtection=.82,
        naturalSaturation=.78,contrast=.07,saturation=.045,atmosphereDensity=.14,
        atmosphereHaze=.48,distanceDetail=.90,bloomIntensity=.045},
    ["Ultra Realism"]={maxLayers=550,envSpecular=1,envDiffuse=.96,
        visualFidelity=true,textureDetail=.55,specularBalance=.40,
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
local MODE_ORDER={"Auto","Day","Sunset","Dusk",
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

-- Cinematic scene looks: use native environment/post-processing only.
-- Portrait direction and practical/bounce/volumetric looks are global approximations,
-- not a camera-relative light rig, per-light tracing, ray tracing or AI.
Suite.CinematicOrder={"Low-key","High-key","Butterfly","Silhouette","Split light","Short light","Light-dark","Rim light","Hard light","Soft light","Bounce light","Top light","Golden Hour","Day for night","Moonlight","Window light","Practical light","Volumetric light","Teal and orange","Theatrical light"}
Suite.CinematicProfiles={
    ["Low-key"]={clock=nil,ambient=Color3.fromRGB(27,30,40),outdoor=Color3.fromRGB(58,61,78),tint=Color3.fromRGB(220,229,255),
        exposure=-0.23,bloom=0.55,contrast=0.18,saturation=-0.04,brightnessFactor=0.61,shadowSoftness=0.17,diffuseFactor=0.38,ambientWeight=0.78,fogFactor=0.82,rayFactor=0.55,cc=-0.035},
    ["High-key"]={clock=nil,ambient=Color3.fromRGB(150,151,156),outdoor=Color3.fromRGB(184,186,192),tint=Color3.fromRGB(255,251,244),
        exposure=0.13,bloom=1.15,contrast=-0.09,saturation=-0.045,brightnessFactor=1.17,shadowSoftness=0.84,diffuseFactor=1,ambientWeight=0.95,fogFactor=0.7,rayFactor=0.65,cc=0.038},
    ["Butterfly"]={clock=13.8,ambient=Color3.fromRGB(66,63,74),outdoor=Color3.fromRGB(151,147,142),tint=Color3.fromRGB(255,240,226),
        exposure=0.02,bloom=0.82,contrast=0.09,saturation=0.015,brightnessFactor=0.93,shadowSoftness=0.43,diffuseFactor=0.62,ambientWeight=0.88,fogFactor=0.7,rayFactor=0.65,cc=0.012},
    ["Silhouette"]={clock=17.85,ambient=Color3.fromRGB(11,12,22),outdoor=Color3.fromRGB(55,47,53),tint=Color3.fromRGB(255,208,175),
        exposure=-0.16,bloom=1.28,contrast=0.22,saturation=-0.06,brightnessFactor=0.72,shadowSoftness=0.24,diffuseFactor=0.21,ambientWeight=0.77,fogFactor=1.08,rayFactor=1.12,cc=-0.045},
    ["Split light"]={clock=7.7,ambient=Color3.fromRGB(23,29,43),outdoor=Color3.fromRGB(115,108,112),tint=Color3.fromRGB(236,241,255),
        exposure=-0.08,bloom=0.69,contrast=0.17,saturation=-0.03,brightnessFactor=0.9,shadowSoftness=0.14,diffuseFactor=0.37,ambientWeight=0.8,fogFactor=0.8,rayFactor=0.75,cc=-0.025},
    ["Short light"]={clock=15.7,ambient=Color3.fromRGB(43,38,48),outdoor=Color3.fromRGB(119,108,99),tint=Color3.fromRGB(255,229,215),
        exposure=-0.075,bloom=0.78,contrast=0.13,saturation=0.015,brightnessFactor=0.87,shadowSoftness=0.33,diffuseFactor=0.48,ambientWeight=0.83,fogFactor=0.85,rayFactor=0.72,cc=-0.012},
    ["Light-dark"]={clock=nil,ambient=Color3.fromRGB(35,32,42),outdoor=Color3.fromRGB(105,97,102),tint=Color3.fromRGB(248,235,225),
        exposure=-0.1,bloom=0.68,contrast=0.21,saturation=-0.075,brightnessFactor=0.85,shadowSoftness=0.24,diffuseFactor=0.38,ambientWeight=0.87,fogFactor=0.78,rayFactor=0.54,cc=-0.025},
    ["Rim light"]={clock=17.6,ambient=Color3.fromRGB(33,38,52),outdoor=Color3.fromRGB(125,110,104),tint=Color3.fromRGB(255,222,190),
        exposure=-0.06,bloom=1.48,contrast=0.16,saturation=0.025,brightnessFactor=0.89,shadowSoftness=0.3,diffuseFactor=0.47,ambientWeight=0.84,fogFactor=1,rayFactor=1.25,cc=-0.02},
    ["Hard light"]={clock=14,ambient=Color3.fromRGB(42,45,52),outdoor=Color3.fromRGB(123,126,132),tint=Color3.fromRGB(255,249,239),
        exposure=-0.06,bloom=0.63,contrast=0.17,saturation=-0.02,brightnessFactor=1.2,shadowSoftness=0.04,diffuseFactor=0.48,ambientWeight=0.77,fogFactor=0.7,rayFactor=0.55,cc=-0.01},
    ["Soft light"]={clock=11.5,ambient=Color3.fromRGB(126,132,141),outdoor=Color3.fromRGB(161,168,178),tint=Color3.fromRGB(249,250,255),
        exposure=0.035,bloom=0.82,contrast=-0.055,saturation=-0.02,brightnessFactor=0.85,shadowSoftness=0.94,diffuseFactor=0.91,ambientWeight=0.88,fogFactor=0.8,rayFactor=0.6,cc=0.018},
    ["Bounce light"]={clock=nil,ambient=Color3.fromRGB(112,107,107),outdoor=Color3.fromRGB(151,145,141),tint=Color3.fromRGB(255,239,225),
        exposure=0.025,bloom=0.65,contrast=-0.025,saturation=0.01,brightnessFactor=0.78,shadowSoftness=0.72,diffuseFactor=1,ambientWeight=0.88,fogFactor=0.75,rayFactor=0.42,cc=0.013},
    ["Top light"]={clock=12,ambient=Color3.fromRGB(38,41,50),outdoor=Color3.fromRGB(115,123,132),tint=Color3.fromRGB(245,248,255),
        exposure=-0.05,bloom=0.6,contrast=0.14,saturation=-0.025,brightnessFactor=1.08,shadowSoftness=0.22,diffuseFactor=0.47,ambientWeight=0.82,fogFactor=0.82,rayFactor=0.7,cc=-0.025},
    ["Golden Hour"]={clock=17,ambient=Color3.fromRGB(93,70,58),outdoor=Color3.fromRGB(161,124,96),tint=Color3.fromRGB(255,219,174),
        exposure=0.035,bloom=1.18,contrast=0.06,saturation=0.055,brightnessFactor=1.04,shadowSoftness=0.46,diffuseFactor=0.79,ambientWeight=0.9,fogFactor=1.12,rayFactor=1.16,cc=0.008},
    ["Day for night"]={clock=15,ambient=Color3.fromRGB(26,37,65),outdoor=Color3.fromRGB(70,93,145),tint=Color3.fromRGB(178,210,255),
        exposure=-0.29,bloom=0.5,contrast=0.13,saturation=-0.13,brightnessFactor=0.68,shadowSoftness=0.28,diffuseFactor=0.55,ambientWeight=0.92,fogFactor=0.85,rayFactor=0.15,cc=-0.045},
    ["Moonlight"]={clock=0.5,ambient=Color3.fromRGB(37,49,78),outdoor=Color3.fromRGB(74,94,133),tint=Color3.fromRGB(196,217,255),
        exposure=-0.1,bloom=0.78,contrast=0.07,saturation=-0.07,brightnessFactor=0.79,shadowSoftness=0.56,diffuseFactor=0.7,ambientWeight=0.88,fogFactor=0.98,rayFactor=0.1,cc=-0.017},
    ["Window light"]={clock=8.4,ambient=Color3.fromRGB(51,53,67),outdoor=Color3.fromRGB(130,133,145),tint=Color3.fromRGB(255,244,230),
        exposure=0.005,bloom=0.93,contrast=0.075,saturation=0.01,brightnessFactor=0.96,shadowSoftness=0.42,diffuseFactor=0.65,ambientWeight=0.85,fogFactor=0.88,rayFactor=1.18,cc=-0.005},
    ["Practical light"]={clock=19.6,ambient=Color3.fromRGB(54,42,45),outdoor=Color3.fromRGB(87,75,82),tint=Color3.fromRGB(255,224,193),
        exposure=-0.1,bloom=1.45,contrast=0.1,saturation=0.045,brightnessFactor=0.76,shadowSoftness=0.48,diffuseFactor=0.65,ambientWeight=0.85,fogFactor=0.9,rayFactor=0.14,cc=-0.01},
    ["Volumetric light"]={clock=16.3,ambient=Color3.fromRGB(78,85,100),outdoor=Color3.fromRGB(148,154,162),tint=Color3.fromRGB(248,235,217),
        exposure=0.01,bloom=1.25,contrast=0.045,saturation=-0.01,brightnessFactor=0.98,shadowSoftness=0.61,diffuseFactor=0.78,ambientWeight=0.82,fogFactor=1.65,rayFactor=1.75,cc=0},
    ["Teal and orange"]={clock=17.2,ambient=Color3.fromRGB(39,76,88),outdoor=Color3.fromRGB(137,113,86),tint=Color3.fromRGB(255,222,191),
        exposure=0.015,bloom=1.13,contrast=0.11,saturation=0.065,brightnessFactor=0.98,shadowSoftness=0.43,diffuseFactor=0.72,ambientWeight=0.86,fogFactor=1.02,rayFactor=1,cc=0.008},
    ["Theatrical light"]={clock=19,ambient=Color3.fromRGB(46,28,66),outdoor=Color3.fromRGB(104,66,125),tint=Color3.fromRGB(246,209,255),
        exposure=-0.12,bloom=1.52,contrast=0.18,saturation=0.07,brightnessFactor=0.87,shadowSoftness=0.15,diffuseFactor=0.5,ambientWeight=0.86,fogFactor=1.1,rayFactor=0.45,cc=-0.025},
}
for name,profile in pairs(Suite.CinematicProfiles) do MODE_PROFILES[name]=profile end
function Suite.GetModeProfile()
    local authored=MODE_PROFILES[S.mode] or MODE_PROFILES.Auto
    if not Suite.CinematicProfiles[S.mode] then return authored end
    local strength=math.clamp(S.cinematicStrength,0,1)
    local base=MODE_PROFILES.Auto
    if strength<=0 then return base end
    -- A cinematic clock time is discrete; the other values blend with the
    -- Auto look. No additional frame loop or lighting instances.
    local result={cinematic=true,clock=authored.clock,strength=strength}
    for _,key in ipairs({"ambient","outdoor","tint"}) do
        result[key]=(if key=="tint" then Color3.new(1,1,1) else base[key]):Lerp(authored[key],strength)
    end
    for _,key in ipairs({"exposure","bloom","contrast","saturation"}) do
        result[key]=base[key]+(authored[key]-base[key])*strength
    end
    result.brightnessFactor=1+(authored.brightnessFactor-1)*strength
    result.shadowSoftness=S.shadowSoftness+(authored.shadowSoftness-S.shadowSoftness)*strength
    result.diffuseFactor=1+(authored.diffuseFactor-1)*strength
    result.ambientWeight=authored.ambientWeight
    result.fogFactor=1+(authored.fogFactor-1)*strength
    result.rayFactor=1+(authored.rayFactor-1)*strength
    result.cc=authored.cc*strength
    return result
end

-- Smart looks are artistic targets, not a model or neural image enhancement.
Suite.SmartLooks={Natural={contrast=.015,saturation=0,brightness=0},
    ["Clean HD"]={contrast=.045,saturation=.018,brightness=.005},
    Filmic={contrast=.045,saturation=-.025,brightness=-.01},
    Neutral={contrast=-.02,saturation=-.035,brightness=0},
    Vivid={contrast=.025,saturation=.06,brightness=0}}
Suite.SmartLookOrder={"Natural","Clean HD","Filmic","Neutral","Vivid"}
Suite.CelestialFields={"celestialEnabled","celestialOverrideOrbit","celestialTime","celestialLatitude",
    "celestialSun","celestialMoon","celestialSunSize","celestialMoonSize","celestialStars",
    "celestialRotateSky","celestialYaw","celestialPitch","celestialRoll","celestialBuiltinTextures","celestialSunTexture","celestialMoonTexture"}
-- Original visual look data, independent of third-party shader code/assets.
Suite.GIBudgets={Performance=4,Balanced=8,Ultra=16,Cinematic=24}
Suite.GIOrder={"Performance","Balanced","Ultra","Cinematic"}
Suite.GIFields={"giEnabled","giMode","giStrength","giColorBleed","giDistance","giLocalLights","giLightRange","giResponse"}
Suite.OpticsFields={"lensFlareEnabled","lensFlareStrength","lensFlareSize","motionBlurEnabled","motionBlurStrength","motionBlurMax","motionBlurSmoothness"}
Suite.WeatherProfiles={Fair={cover=.42,density=.55,tint=0},Clear={cover=.10,density=.35,tint=.12},
    Overcast={cover=.78,density=.70,tint=-.15},["Rainy Sky"]={cover=.88,density=.82,tint=-.30},
    ["Storm Sky"]={cover=.97,density=.96,tint=-.60},["Snowy Sky"]={cover=.80,density=.62,tint=-.35},
    ["Golden Clouds"]={cover=.58,density=.55,tint=.82},["Night Clouds"]={cover=.60,density=.75,tint=-.50}}
Suite.WeatherOrder={"Fair","Clear","Overcast","Rainy Sky","Storm Sky","Snowy Sky","Golden Clouds","Night Clouds"}
Suite.WeatherFields={"weatherEnabled","weatherMode","cloudCover","cloudDensity","cloudTint"}
function Suite.IsCelestialTextureId(value)
    -- Store only a numeric Roblox asset ID or blank; never accept arbitrary URLs/code.
    return type(value)=="string" and (value=="" or (#value<=19 and string.match(value,"^[1-9]%d*$")~=nil))
end

-- Saved presets only contain whitelisted visual parameters.
local SAVE_FIELDS={
    "shotRoll","segmentSeconds","rackSeconds","focusA","focusB","verticalGuide","exposureLock",
    "adaptivePerformance","targetFPS","performanceMonitor","advancedUI","uiScale","performanceScaleOptics",
    "menuKey","freeCursor",
    "uiTheme","uiMotion","uiCompact","uiWidth","uiHeight",
    "rainEnabled","rainIntensity","rainDensity","rainSpeed","rainWind","rainDirection","rainIndoor","rainSplash","rainRipple","rainDynamicWet","rainDrySeconds","rainLightning",
    "lensRainEnabled","lensRainSync","lensWetness","lensSize","lensDensity","lensOpacity","lensFlow","lensLifetime","lensEvaporation","lensMotion",
    "adaptiveGrade","adaptiveStrength","smartMaterials",
    "visualFidelity","textureDetail","specularBalance","preserveTextures","clarityStrength","colorCorrectionEnabled","respectSceneColor",
    "smartCorrectionEnabled","smartLook","smartStrength","smartTone","smartColor","smartPreserve",
    "giEnabled","giMode","giStrength","giColorBleed","giDistance","giLocalLights","giLightRange","giResponse",
    "lensFlareEnabled","lensFlareStrength","lensFlareSize","motionBlurEnabled","motionBlurStrength","motionBlurMax","motionBlurSmoothness",
    "weatherEnabled","weatherMode","cloudCover","cloudDensity","cloudTint",
    "wetFilmEnabled","wetStrength","reflectionBalance","manualWet","wetMode",
    "adaptiveAtmosphere","atmosphereAdaptStrength","distanceDetail","nightAtmosphere","atmosphereSmoothness",
    "autoWhiteBalance","whiteBalanceStrength","colorTemperature","colorTint",
    "naturalSaturation","gradeHighlight","gradeShadow","colorSmoothness",
    "dynamicLighting","lightingAdaptStrength","indoorLift","lightingAdaptSpeed",
    "cinematicV4","v4ExposureEnabled","v4ExposureStrength","v4WetResponse",
    "v4GlossBody","v4GlossAccessory","v4GlossHair","v4BloomResponse",
    "enabled","autoApply","charEnabled","charReflectance","directorGloss","directorInterval","shinyHead",
    "shinyHair","shinyHeadAccessories","cinematicStrength",
    "enhancedCharGloss","glossBodyWeight","glossAccessoryWeight","glossHairWeight","glossHeadWeight",
    "enhancedVegetation","enhancedWood","enhancedMetal","enhancedDecor","enhancedMapGloss",
    "foliageGloss","woodGloss","metalGloss","decorGloss",
    "shaftEnabled","shaftAutoWindows","shaftIntensity","shaftSoftness","shaftLength","shaftDistance","shaftBudget",
    "waterLightGuard","waterGuardStrength","waterOverride",
    "displayLook","displayStrength","displayShadowGuard",
    "shinyAccessories","varnishEnabled","applyToFloors","applyToWalls",
    "applyToNamedObjects","overlayReflectance","overlayTransparency",
    "overlayDarkness","overlayExpand","maxLayers","lightingEnabled",
    "brightness","envSpecular","envDiffuse","exposure","shadowSoftness",
    "shadowLift","highlightProtection","bloomIntensity","bloomSize","bloomThreshold",
    "contrast","saturation","ccBrightness","highlightSoftness","shadowDetail","shadowTone","specularRetention",
    "freecamSpeed","freecamSmoothness","freecamFov","freecamSensitivity",
    "dofEnabled","dofFocusDistance","dofInFocusRadius",
    "cameraAutoFocus","cameraAdaptiveDOF","focusSpeed","focusRange","cameraGuides","focusLocalAvatar","protectAvatarFocus",
    "dofNearIntensity","dofFarIntensity","fogEnabled",
    "atmosphereDensity","atmosphereHaze","atmosphereGlare","atmosphereOffset",
    "fogDistance","fogTint","sunRaysEnabled","sunRaysIntensity","sunRaysSpread",
    "sunlightGlow",
    "celestialEnabled","celestialOverrideOrbit","celestialTime","celestialLatitude",
    "celestialSun","celestialMoon","celestialSunSize","celestialMoonSize","celestialStars",
    "celestialRotateSky","celestialYaw","celestialPitch","celestialRoll","celestialBuiltinTextures","celestialSunTexture","celestialMoonTexture",
    "terrainWaterReflectance","terrainWaterTransparency","terrainWaterWaveSize",
    "terrainWaterWaveSpeed","quality","mode"
}
local FIELD_RANGES={
    uiWidth={420,1280},uiHeight={360,900},rainIntensity={0,1},rainDensity={0,1},rainSpeed={25,110},rainWind={0,30},rainDirection={-180,180},rainDrySeconds={10,120},lensWetness={0,1},lensSize={.5,2},lensDensity={0,1},lensOpacity={0,1},lensFlow={0,1},lensLifetime={2,20},lensEvaporation={0,1},
    shotRoll={-45,45},segmentSeconds={.5,15},rackSeconds={.25,10},focusA={1,200},focusB={1,200},
    textureDetail={0,1},specularBalance={0,1},enhancedMapGloss={0,1},clarityStrength={0,1},waterGuardStrength={0,1},giResponse={0,1},
    glossBodyWeight={0,1},glossAccessoryWeight={0,1},glossHairWeight={0,1},glossHeadWeight={0,1},
    foliageGloss={0,1},woodGloss={0,1},metalGloss={0,1},decorGloss={0,1},
    shaftIntensity={0,1},shaftSoftness={0,1},shaftLength={8,100},shaftDistance={30,250},shaftBudget={1,12},
    displayStrength={0,1},displayShadowGuard={0,1},
    v4ExposureStrength={0,1},v4WetResponse={0,1},v4GlossBody={0,1},
    v4GlossAccessory={0,1},v4GlossHair={0,1},v4BloomResponse={0,1},
    smartStrength={0,1},smartTone={0,1},smartColor={0,1},smartPreserve={0,1},
    giStrength={0,1},giColorBleed={0,1},giDistance={12,64},giLightRange={6,24},
    lensFlareStrength={0,1},lensFlareSize={.25,1.5},motionBlurStrength={0,1},motionBlurMax={0,8},motionBlurSmoothness={0,1},
    cloudCover={0,1},cloudDensity={0,1},cloudTint={-1,1},
    celestialTime={0,23.999},celestialLatitude={-90,90},celestialSunSize={1,60},celestialMoonSize={1,60},
    celestialStars={0,3000},celestialYaw={-180,180},celestialPitch={-90,90},celestialRoll={-180,180},
    targetFPS={30,120},
    atmosphereAdaptStrength={0,1},distanceDetail={0,1},nightAtmosphere={0,1},atmosphereSmoothness={0,1},
    wetStrength={0,1},reflectionBalance={0,1},
    adaptiveStrength={0,1},lightingAdaptStrength={0,1},indoorLift={0,1},lightingAdaptSpeed={0,1},
    whiteBalanceStrength={0,1},colorTemperature={3500,9500},colorTint={-1,1},
    naturalSaturation={0,1},gradeHighlight={0,1},gradeShadow={0,1},colorSmoothness={0,1},
    directorInterval={.5,1},directorGloss={0,.25},charReflectance={0,1},cinematicStrength={0,1},
    overlayReflectance={0,.4},overlayTransparency={.55,.98},
    overlayDarkness={0,.35},overlayExpand={.012,.05},
    maxLayers={100,1200},brightness={.5,4},envSpecular={0,1},
    envDiffuse={0,1},exposure={-.5,.5},shadowSoftness={0,1},
    shadowLift={0,1},highlightProtection={0,1},
    bloomIntensity={0,.4},bloomSize={0,56},bloomThreshold={.5,2},
    contrast={0,.4},saturation={-.4,.4},ccBrightness={-.1,.1},
    highlightSoftness={0,1},shadowDetail={0,1},shadowTone={0,1},specularRetention={0,1},
    uiScale={.75,1.2},freecamSpeed={4,64},freecamSmoothness={0,1},freecamFov={20,100},freecamSensitivity={.1,1},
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
    return data
end
local PresetUI={defaults=snapshot(),slotCount=6,format="XWM_CONFIG",version=1}
PresetUI.fluidDefaults={style="Classic",edge="Top",along=.29,width=152,height=44,shoulder=16,bottom=14,tint=95,glass=false,expressions=true,tracking=true,sleep=32,personality="Adaptive",hover=true,living=true,glow=true,glowIntensity=65,glowColor="Adaptive",glowMotion="Breathing",display="Robot"}
function PresetUI.cleanFluid(raw)
    local out=table.clone(PresetUI.fluidDefaults)
    if type(raw)~="table" then return out end
    for _,key in ipairs({"glass","expressions","tracking","hover","living","glow"}) do if type(raw[key])=="boolean" then out[key]=raw[key] end end
    for key,choices in pairs({style={"Classic","Floating"},edge={"Top","Bottom","Left","Right"},personality={"Adaptive","Cute","Playful","Chill","Professional","Robotic"},glowColor={"Adaptive","Aurora","Neon","Sunset","Emerald","Monochrome","Crimson"},glowMotion={"Static","Breathing","Wave"},display={"Robot","Information","Hybrid"}}) do
        if table.find(choices,raw[key]) then out[key]=raw[key] end
    end
    for key,bounds in pairs({along={0,1},width={112,210},height={36,58},shoulder={8,22},bottom={8,18},tint={40,100},sleep={10,120},glowIntensity={0,100}}) do
        local n=raw[key]
        if type(n)=="number" and n==n and math.abs(n)<math.huge then out[key]=math.clamp(n,bounds[1],bounds[2]) end
    end
    return out
end
PresetUI.fluid=PresetUI.cleanFluid(nil)
function PresetUI.validate(data)
    if type(data)~="table" then return nil,"Konfigurasi harus berupa objek JSON" end
    if (data.cinematicV4==true or data.quality==Suite.V4.name) and not Suite.V4.allowed() then
        return nil,"V4 Reference requires a personally owned experience"
    end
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
            elseif key=="uiTheme" and not table.find({"Dark","AMOLED","Glass","Soft Gray"},value) then return nil,"Invalid UI theme"
            elseif key=="uiMotion" and not table.find({"Premium","Balanced","Performance"},value) then return nil,"Invalid UI motion"
            elseif key=="displayLook" and not (value=="Off" or value=="Natural OLED" or value=="AMOLED Premium" or value=="Cinema Cool") then return nil,"Display look tidak dikenal"
            elseif key=="menuKey" and not Suite.MenuKeyAllowed(value) then return nil,"Invalid or reserved menu key"
            elseif key=="wetMode" and value~="Original V9" and value~="Original V10" and value~="V9 Enhanced" and value~="Adaptive" then return nil,"Wet mode tidak dikenal"
            elseif key=="mode" and not MODE_PROFILES[value] then return nil,"Mode tidak dikenal"
            elseif key=="smartLook" and not Suite.SmartLooks[value] then return nil,"Smart correction look tidak dikenal"
            elseif key=="giMode" and not Suite.GIBudgets[value] then return nil,"GI mode tidak dikenal"
            elseif key=="weatherMode" and not (Suite.WeatherProfiles[value] or value=="Custom") then return nil,"Weather mode tidak dikenal"
            elseif (key=="celestialSunTexture" or key=="celestialMoonTexture") and not Suite.IsCelestialTextureId(value) then return nil,"ID tekstur tidak valid: "..key
            elseif key=="quality" and not (QUALITY_PRESETS[value] or value=="Custom") then return nil,"Preset tidak dikenal" end
            clean[key]=value;count+=1
        end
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
    if (data.cinematicV4==true or data.quality==Suite.V4.name) and not Suite.V4.allowed() then return false end
    local uiPrefs={uiTheme=S.uiTheme,uiMotion=S.uiMotion,uiCompact=S.uiCompact,uiWidth=S.uiWidth,uiHeight=S.uiHeight}
    for _,key in ipairs(SAVE_FIELDS) do S[key]=PresetUI.defaults[key] end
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
        elseif key=="uiTheme" and table.find({"Dark","AMOLED","Glass","Soft Gray"},value) then S[key]=value
        elseif key=="uiMotion" and table.find({"Premium","Balanced","Performance"},value) then S[key]=value
        elseif key=="displayLook" and (value=="Off" or value=="Natural OLED" or value=="AMOLED Premium" or value=="Cinema Cool") then
            S[key]=value
        elseif key=="menuKey" and Suite.MenuKeyAllowed(value) then
            S.menuKey=value
        elseif key=="wetMode" and (value=="Original V9" or value=="Original V10" or value=="V9 Enhanced" or value=="Adaptive") then
            S[key]=value
        elseif key=="mode" and type(value)=="string" and MODE_PROFILES[value] then
            S[key]=value
        elseif key=="smartLook" and type(value)=="string" and Suite.SmartLooks[value] then
            S[key]=value
        elseif key=="giMode" and type(value)=="string" and Suite.GIBudgets[value] then
            S[key]=value
        elseif key=="weatherMode" and type(value)=="string" and (Suite.WeatherProfiles[value] or value=="Custom") then
            S[key]=value
        elseif (key=="celestialSunTexture" or key=="celestialMoonTexture") and Suite.IsCelestialTextureId(value) then
            S[key]=value
        elseif key=="quality" and type(value)=="string"
            and (QUALITY_PRESETS[value] or value=="Custom") then
            S[key]=value
        end
    end
    for key,value in pairs(uiPrefs) do S[key]=value end
    Suite.Creator.lock=nil;Suite.Creator.rack=nil
    if S.quality==Suite.V4.name then S.cinematicV4=true end
    if Suite.V4.active() then S.wetMode="Adaptive";S.manualWet=false end
    if S.quality=="Off" then S.enabled=false end
    return true
end
-- Store scene values as plain JSON. Camera points are only restored on the same owned place.
function Suite.Creator.pack()
    local out=table.clone(Suite.Creator.pendingScenes or {})
    for id,scene in pairs(Suite.Creator.scenes) do
        local row={data=scene.data,profile=scene.profile,place=scene.place,points={}}
        for _,p in ipairs(scene.points) do
            local x,y,z=p.cf:ToOrientation()
            local pos=p.cf.Position
            table.insert(row.points,{pos.X,pos.Y,pos.Z,x,y,z,p.fov})
        end
        local lock=scene.lock
        if lock then
            row.lock={lock.ev,lock.brightness}
            local g=lock.grade
            if g then row.grade={g.Brightness,g.Contrast,g.Saturation,g.TintColor.R,g.TintColor.G,g.TintColor.B} end
        end
        out[tostring(id)]=row
    end
    return out
end
function Suite.Creator.unpackScene(row)
    if type(row)~="table" then return end
    local settings=PresetUI.validate(row.data)
    if not settings or settings.enabled~=true or settings.quality=="Off" then return end
    local function valid(values,count,limit)
        if type(values)~="table" or #values~=count then return false end
        for i=1,count do
            local n=values[i]
            if type(n)~="number" or n~=n or math.abs(n)>limit then return false end
        end
        return true
    end
    local scene={data=settings,points={},place=row.place}
    if row.profile=="Portrait" or row.profile=="Photography" then scene.profile=row.profile end
    if valid(row.lock,2,10) and settings.exposureLock then
        scene.lock={ev=math.clamp(row.lock[1],-5,5),brightness=math.clamp(row.lock[2],0,10)}
        local g=row.grade
        if valid(g,6,1) and math.min(g[4],g[5],g[6])>=0 then
            scene.lock.grade={Brightness=g[1],Contrast=g[2],Saturation=g[3],TintColor=Color3.new(g[4],g[5],g[6])}
        end
    end
    if type(row.points)=="table" and #row.points<=24 then
        for _,p in ipairs(row.points) do
            if valid(p,7,1e6) and p[7]>=1 and p[7]<=120 then
                table.insert(scene.points,{cf=CFrame.new(p[1],p[2],p[3])*CFrame.fromOrientation(p[4],p[5],p[6]),fov=p[7]})
            end
        end
    end
    return scene
end
Suite.Creator.keys={toggle="P",mark="K",play="L",center="C",angle="V"}
Suite.Creator.keyOptions={"P","K","L","J","U","I","O","B","N","M","C","V","G","T","F","H","R","X","Y","Z",
    "Zero","One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Minus","Equals","LeftBracket","RightBracket","Comma","Period"}
function Suite.Creator.bind(action,key)
    local c=Suite.Creator
    if not c.keys[action] or not table.find(c.keyOptions,key) then return false end
    for other,value in pairs(c.keys) do if other~=action and value==key then return false end end
    c.keys[action]=key
    return true
end
local function importSaved(container)
    if type(container)~="table" then return end
    local c=Suite.Creator
    if type(container.cameraKeys)=="table" then
        local k=container.cameraKeys
        if table.find(c.keyOptions,k.toggle) and table.find(c.keyOptions,k.mark) and table.find(c.keyOptions,k.play)
            and k.toggle~=k.mark and k.toggle~=k.play and k.mark~=k.play then
            local used={[k.toggle]=true,[k.mark]=true,[k.play]=true}
            local function pick(value,default)
                if not table.find(c.keyOptions,value) or used[value] then value=default end
                if used[value] then
                    for _,option in ipairs(c.keyOptions) do if not used[option] then value=option;break end end
                end
                used[value]=true
                return value
            end
            c.keys={toggle=k.toggle,mark=k.mark,play=k.play}
            c.keys.center=pick(k.center,"C")
            c.keys.angle=pick(k.angle,"V")
        end
    end
    c.pendingScenes={}
    if type(container.scenes)=="table" then
        for id=1,4 do
            local ok,scene=pcall(c.unpackScene,container.scenes[tostring(id)])
            if ok and scene then c.scenes[id]=scene
            elseif type(container.scenes[tostring(id)])=="table" then c.pendingScenes[tostring(id)]=container.scenes[tostring(id)] end
        end
    end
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
        if active and applySnapshot(active.data) then selectedName=active.name end
    end
    PresetUI.fluid=PresetUI.cleanFluid(container.fluid)
    if type(container.appearance)=="table" then
        local clean=PresetUI.validate(container.appearance)
        if clean then for _,k in ipairs({"uiTheme","uiMotion","uiCompact","uiWidth","uiHeight"}) do if clean[k]~=nil then S[k]=clean[k] end end end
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
    local out={version=4,slots=savedSlots,selectedSlot=selectedSlot,autoLoad=true,
        cameraKeys=table.clone(Suite.Creator.keys),scenes=Suite.Creator.pack(),fluid=table.clone(PresetUI.fluid),appearance={uiTheme=S.uiTheme,uiMotion=S.uiMotion,uiCompact=S.uiCompact,uiWidth=S.uiWidth,uiHeight=S.uiHeight}}
    _G.XandMeWetVisualSuiteSaved=out
    if diskSaveAvailable then
        local ok,encoded=pcall(function()return HttpService:JSONEncode(out)end)
        if ok and #encoded<=262144 then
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
    if Suite.V4.active() then
        return math.max(0,math.floor(math.min(S.maxLayers,240)*Suite.V4.budgetFactors[Performance.level()+1]))
    end
    return math.max(0,math.floor(S.maxLayers*Performance.factors[Performance.level()+1]))
end
function Performance.sample(dt)
    -- Render callback only records numeric counters, never changes instances.
    if not Suite.Alive or not S.enabled or dt<=0 or dt~=dt or dt==math.huge then return end
    if Suite.Benchmark and Suite.Benchmark.job then Suite.Benchmark.frame(dt) end
    if Suite.Recommend and Suite.Recommend.job then Suite.Recommend.frame(dt) end
    local c=Suite.Creator
    c.sampleIndex=c.sampleIndex%1024+1
    c.samples[c.sampleIndex]=dt*1000
    Performance.frames+=1
    Performance.total+=dt
    Performance.peak=math.max(Performance.peak,dt)
    if dt>1.5/math.max(30,S.targetFPS) then Performance.slow+=1 end
end
function Performance.resetWindow()
    Performance.frames=0;Performance.total=0;Performance.slow=0;Performance.peak=0
    table.clear(Suite.Creator.samples);Suite.Creator.sampleIndex=0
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
    if layer==part then restoreManaged(part,"Reflectance")
    else pcall(function()layer:Destroy()end) end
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
Suite.Rain={wetness=0,active=false,coverage=0,particles={},splashes={},lastFlash=0}
function Suite.Rain.strength(base)
    return if S.rainDynamicWet then base*Suite.Rain.wetness else base
end
-- Native SunRays/Bloom are global, not per-material shaders. Sample the
-- visible environment at low frequency and attenuate only suite-authored additions.
Suite.Water={coverage=0,last=-math.huge,valid=0,camera=nil}
function Suite.Water.factor(coverage,strength)
    return 1-.72*clamp(coverage,0,1)*clamp(strength,0,1)
end
function Suite.Water.sample()
    local w=Suite.Water
    if not S.waterLightGuard or not (S.sunRaysEnabled or S.bloomIntensity>0 or S.shaftEnabled or S.giEnabled) then w.coverage=0;w.valid=0;return 1 end
    local camera=Workspace.CurrentCamera
    if not camera or camera.ViewportSize.X<=0 or camera.ViewportSize.Y<=0 then return 1 end
    if w.camera~=camera then w.camera=camera;w.last=-math.huge;w.coverage=0 end
    local now=os.clock()
    if now-w.last>=(({.8,1.05,1.5,2})[Performance.opticalLevel()+1]) then
        w.last=now
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        local excluded={wetRoot,camera}
        if LocalPlayer.Character then excluded[#excluded+1]=LocalPlayer.Character end
        params.FilterDescendantsInstances=excluded;params.IgnoreWater=false
        local water,valid=0,0
        local size=camera.ViewportSize
        for _,uv in ipairs({{.5,.5},{.2,.68},{.5,.82},{.8,.68},{.5,.28}}) do
            local ray=camera:ViewportPointToRay(size.X*uv[1],size.Y*uv[2])
            local hit=Workspace:Raycast(ray.Origin,ray.Direction*240,params)
            if hit then
                valid+=1
                if hit.Material==Enum.Material.Water then water+=1 end
            end
        end
        w.valid=valid
        -- Misses are unknown; fixed screen sample count avoids overstating coverage.
        local target=water/5
        w.coverage=w.coverage+(target-w.coverage)*.55
    end
    return Suite.Water.factor(w.coverage,S.waterGuardStrength)
end
function Suite.Water.reset()
    local w=Suite.Water;w.coverage=0;w.valid=0;w.last=-math.huge;w.camera=nil
end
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
-- Low-cost metadata-based correction. No pixel sampling, ML inference, 
-- network access, or artificial sharpening. All deltas are deliberately bounded.
Suite.SmartColor={}
function Suite.V4.luma(color)
    return .2126*color.R+.7152*color.G+.0722*color.B
end
-- Bound the metadata-based exposure estimate; there is no framebuffer readback.
function Suite.V4.exposureDelta(coverage,daylight,ambient,outdoor,baseExposure,brightness,strength)
    local luma=Suite.V4.luma(ambient:Lerp(outdoor,(1-coverage)*daylight))
    local high=clamp(daylight*(1-coverage)*.65+clamp((brightness-1.2)/3,0,1)*.20
        +clamp(math.max(baseExposure,0)/.45,0,1)*.15,0,1)
    local dark=clamp((.38-luma)/.38,0,1)*coverage
    return clamp((.12*dark*(.15+.85*daylight)-.14*high)*strength,-.14,.12),high,dark
end
function Suite.SmartColor.evaluate(sceneColor,daylight,indoor,exposure,sceneBrightness,profile)
    local look=Suite.SmartLooks[S.smartLook] or Suite.SmartLooks.Natural
    local strength=if S.smartCorrectionEnabled then clamp(S.smartStrength,0,1) else 0
    local preserve=clamp(S.smartPreserve,0,1)
    -- Reduce automatic corrections on cinematic looks and dark scenes so the
    -- chosen mood survives automatic processing.
    local cinematic=if profile.cinematic then 1-.82*preserve else 1
    local scale=strength*cinematic
    local luma=.2126*sceneColor.R+.7152*sceneColor.G+.0722*sceneColor.B
    local cast=math.max(sceneColor.R,sceneColor.G,sceneColor.B)-math.min(sceneColor.R,sceneColor.G,sceneColor.B)
    local daylightRisk=daylight*(1-indoor)
    local lightRisk=clamp((sceneBrightness-1.3)/2.7,0,1)
    local highRisk=clamp(.45*daylightRisk+.25*lightRisk+.20*clamp(exposure/.45,0,1)+.10*clamp((luma-.48)/.45,0,1),0,1)
    local darkRisk=clamp((.36-luma)/.32,0,1)*(.55+.45*indoor)
    local tone=clamp(S.smartTone,0,1)
    local chroma=clamp(S.smartColor,0,1)
    -- No visibility override: a dark scene is not made bright. Reduce excess
    -- contrast instead of trying to recover genuinely clipped pixels.
    local brightDelta=scale*(look.brightness-.045*tone*highRisk)
    local contrastDelta=scale*(look.contrast-.055*tone*highRisk-.025*tone*darkRisk)
    local saturationDelta=scale*(look.saturation-.09*chroma*clamp(cast/.36,0,1))
    local neutral,confidence=estimateWhiteBalance(sceneColor)
    local neutralWeight=scale*chroma*confidence*(1-.75*preserve)*.40
    if Suite.V4.active() then
        local excess=clamp((cast-.12)/.34,0,1)
        brightDelta=clamp(brightDelta,-.045,.01*daylight)
        contrastDelta=clamp(contrastDelta-.018*scale*tone*highRisk,-.085,.04)
        saturationDelta=clamp(saturationDelta-.045*scale*chroma*excess,-.13,.05)
        neutralWeight=neutralWeight*(1-.75*darkRisk)*(1-.45*indoor)
    end
    return {Brightness=brightDelta,Contrast=contrastDelta,Saturation=saturationDelta,
        Neutral=neutral,NeutralWeight=neutralWeight,Luma=luma,HighlightRisk=highRisk,DarkRisk=darkRisk,
        SceneCast=cast,Strength=scale}
end
-- Scene-aware indirect color simulation. Bounded samples, no per-frame map
-- scans, no renderer access. The general client mode changes tint only.
-- Local bounce sources are allowed only in experiences owned by this user
-- (or while developing in Studio); no third-party game visibility override.
Suite.GI={samples={},lights={},cursor=0,anchor=nil,camera=nil,tint=Color3.new(1,1,1),root=nil,
    materialWeights={Concrete=.90,Brick=.85,Wood=.72,WoodPlanks=.72,Fabric=.65,Grass=.55,LeafyGrass=.55,Metal=.32,DiamondPlate=.32,CorrodedMetal=.48,Marble=.65,Asphalt=.45}}
function Suite.GI.localAuthorized()
    return RunService:IsStudio() or (game.CreatorType==Enum.CreatorType.User and game.CreatorId==LocalPlayer.UserId)
end
function Suite.GI.budget()
    local limit=Suite.GIBudgets[S.giMode] or 8
    return math.max(1,math.floor(limit*Performance.factors[Performance.level()+1]))
end
function Suite.GI.releaseLights()
    local g=Suite.GI
    if g.root then pcall(function() g.root:Destroy() end);g.root=nil end
    table.clear(g.lights)
end
function Suite.GI.reset()
    local g=Suite.GI
    Suite.GI.releaseLights()
    table.clear(g.samples);g.cursor=0;g.anchor=nil;g.camera=nil
    g.count=nil;g.distance=nil;g.tint=Color3.new(1,1,1);Suite.GIDiagnostics=nil
end
function Suite.GI.params()
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.IgnoreWater=true
    local excluded={wetRoot}
    if LocalPlayer.Character then excluded[#excluded+1]=LocalPlayer.Character end
    if Suite.GI.root then excluded[#excluded+1]=Suite.GI.root end
    params.FilterDescendantsInstances=excluded
    return params
end
function Suite.GI.direction(index,count)
    -- Golden-angle sphere directions; deterministic, no external assets.
    local y=1-2*((index-.5)/count)
    local radial=math.sqrt(math.max(0,1-y*y))
    local angle=index*2.399963229728653
    return Vector3.new(math.cos(angle)*radial,y,math.sin(angle)*radial)
end
function Suite.GI.samplePart(part)
    if not part or part==Terrain or not part:IsA("BasePart") or not part.Anchored or part.Transparency>.20 then return false end
    if part.Material==Enum.Material.Glass or part.Material==Enum.Material.Neon or part.Material==Enum.Material.ForceField then return false end
    -- Sample only static environment geometry, never avatar/NPC surfaces.
    local node=part.Parent
    while node and node~=Workspace do
        if node:IsA("Model") and node:FindFirstChildOfClass("Humanoid") then return false end
        node=node.Parent
    end
    return true
end
function Suite.GI.lightAt(index,sample)
    local g=Suite.GI
    local existing=g.lights[index]
    if not sample or not sample.color or sample.energy<=.04 then
        if existing and existing.light.Parent then existing.light.Enabled=false end
        return
    end
    if not g.root or g.root.Parent~=Workspace then
        Suite.GI.releaseLights()
        g.root=Instance.new("Folder");g.root.Name="XWM_IndirectPreview";g.root.Parent=Workspace
    end
    existing=g.lights[index]
    if not existing or existing.part.Parent~=g.root then
        if existing then pcall(function()existing.part:Destroy()end) end
        local p=Instance.new("Part")
        p.Name="XWM_BounceSample";p.Size=Vector3.new(.2,.2,.2);p.Anchored=true
        p.Transparency=1;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
        p.Parent=g.root
        local light=Instance.new("PointLight");light.Enabled=false;light.Shadows=true;light.Parent=p
        existing={part=p,light=light};g.lights[index]=existing
    end
    existing.part.Position=sample.position
    local light=existing.light
    light.Color=Color3.new(1,1,1):Lerp(sample.color,clamp(S.giColorBleed,0,1)*.70)
    light.Range=clamp(S.giLightRange,6,24)
    light.Brightness=clamp(sample.energy*S.giStrength*(.28+.18*S.giResponse),0,.40)
    light.Enabled=light.Brightness>.004
end
function Suite.GI.tintFromColor(color,strength)
    -- Multiplicative tint cannot brighten the scene. It only colors existing
    -- light, preserving the selected mood instead of lifting shadows.
    local peak=math.max(color.R,color.G,color.B)
    if peak<.06 then return Color3.new(1,1,1) end
    local tint=Color3.new(clamp(color.R/peak,.55,1),clamp(color.G/peak,.55,1),clamp(color.B/peak,.55,1))
    return Color3.new(1,1,1):Lerp(tint,clamp(strength,0,.54))
end
function Suite.GI.update()
    local g=Suite.GI
    local camera=Workspace.CurrentCamera
    if not (Suite.Alive and S.enabled and S.lightingEnabled and S.giEnabled) or not camera or S.giStrength<=0 then
        if g.root or next(g.samples) then Suite.GI.reset() end
        return
    end
    local count=Suite.GI.budget()
    local owns=(S.giLocalLights and Suite.GI.localAuthorized() and Performance.level()<3)
    if not owns and g.root then Suite.GI.releaseLights() end
    if not owns and not S.colorCorrectionEnabled then
        Suite.GI.reset();Suite.GIDiagnostics={Budget=0,ValidSamples=0,ActiveLights=0,ColorOnly=true,GradeApplied=false,MaxChannelAttenuation=0};return
    end
    for index in pairs(g.samples) do if index>count then g.samples[index]=nil end end
    for index,item in pairs(g.lights) do
        if index>count then pcall(function()item.part:Destroy()end);g.lights[index]=nil end
    end
    local origin=camera.CFrame.Position
    local distance=clamp(S.giDistance,12,64)
    if g.camera~=camera or not g.anchor or (origin-g.anchor).Magnitude>distance*1.25 or g.count~=count or g.distance~=distance then
        table.clear(g.samples);g.cursor=0;g.anchor=origin;g.camera=camera;g.count=count;g.distance=distance
        for _,item in pairs(g.lights) do if item.light.Parent then item.light.Enabled=false end end
    end
    -- Drop stale samples as the camera moves instead of resetting the entire
    -- pool on every short movement. This retains useful adjacent samples.
    for index,sample in pairs(g.samples) do
        if (sample.position-origin).Magnitude>distance*1.25 then
            g.samples[index]=nil
            if g.lights[index] and g.lights[index].light.Parent then g.lights[index].light.Enabled=false end
        end
    end
    local params=Suite.GI.params()
    local sunlight=Lighting:GetSunDirection()
    local ambient=managedBase(Lighting,"Ambient") or Color3.fromRGB(75,75,75)
    local ambientLevel=.2126*ambient.R+.7152*ambient.G+.0722*ambient.B
    -- Only four samples per half-second, no task per probe. A secondary sun
    -- ray is permitted only for owner-only lighting and a sun-facing surface.
    local samplesThisTick=math.min(4,count)
    for _=1,samplesThisTick do
        g.cursor=g.cursor%count+1
        local index=g.cursor
        local hit=Workspace:Raycast(origin,Suite.GI.direction(index,count)*distance,params)
        local sample=nil
        if hit and Suite.GI.samplePart(hit.Instance) then
            local color=hit.Instance.Color
            local energy=clamp(ambientLevel*.45,0,.30)
            local facing=clamp(hit.Normal:Dot(sunlight),0,1)
            if owns and facing>.1 and sunlight.Y>.02 then
                local obstruction=Workspace:Raycast(hit.Position+hit.Normal*.18,sunlight*80,params)
                if not obstruction then energy=clamp(energy+facing*sunlight.Y*.65,0,1) end
            end
            energy=energy*(g.materialWeights[hit.Material.Name] or .65)
            local proximity=1-.65*clamp(hit.Distance/distance,0,1)
            local weight=math.max(.05,proximity*(.4+energy))
            sample={color=color,energy=energy,weight=weight,position=hit.Position+hit.Normal*1.8}
        end
        g.samples[index]=sample
        if owns then Suite.GI.lightAt(index,sample) end
    end
    local sumR,sumG,sumB,totalWeight,h=0,0,0,0,0
    for _,sample in pairs(g.samples) do
        if sample then
            local w=sample.weight or 1
            sumR+=sample.color.R*w;sumG+=sample.color.G*w;sumB+=sample.color.B*w;totalWeight+=w;h+=1
        end
    end
    local confidence=math.min(1,h/4)
    local target=if totalWeight>0 then Suite.GI.tintFromColor(Color3.new(sumR/totalWeight,sumG/totalWeight,sumB/totalWeight),S.giStrength*S.giColorBleed*(.22+.32*S.giResponse)*confidence) else Color3.new(1,1,1)
    g.tint=g.tint:Lerp(target,.35)
    local active=0
    for _,item in pairs(g.lights) do if item.light.Parent and item.light.Enabled then active+=1 end end
    Suite.GIDiagnostics={Budget=count,ValidSamples=h,ActiveLights=active,OwnerLighting=owns,
        ColorOnly=not owns,Strength=S.giStrength,MaxChannelAttenuation=1-math.min(g.tint.R,g.tint.G,g.tint.B),
        GradeApplied=S.colorCorrectionEnabled and gradeState~=nil and gradeState.effect~=nil and gradeState.effect.Enabled}
end
-- Display look is integrated into the existing grade, never a stacked post effect.
Suite.Display={}
function Suite.Display.target(look,strength,guard,shadowRisk)
    local profiles={["Natural OLED"]={.07,.04,-.004},["AMOLED Premium"]={.16,.09,-.012},["Cinema Cool"]={.09,.025,-.006}}
    local p=profiles[look]
    if not p then return 0,0,0 end
    local pressure=clamp(shadowRisk,0,1)*clamp(guard,0,1)
    local amount=clamp(strength,0,1)
    return p[1]*amount*(1-.8*pressure),p[2]*amount,p[3]*amount*(1-pressure)+.025*pressure*amount
end
local function computeColorTarget(profile)
    local protection=clamp(S.highlightProtection,0,1)
    local tone=clamp(S.shadowTone,0,1)
    local brightness=clamp(S.ccBrightness-.008*protection+.035*tone,-.1,.1)
    local contrast=clamp(S.contrast+profile.contrast-.18*S.shadowDetail-.10*tone,-.07,.4)
    local saturation=clamp(S.saturation+profile.saturation,-.4,.4)
    local tint=if S.mode=="Auto" or S.mode=="Realistic" or profile==MODE_PROFILES.Auto then Color3.new(1,1,1) else profile.tint
    local clock=Lighting.ClockTime
    local daylight=clamp(math.sin((clock-6)*math.pi/12),0,1)
    local ok,sun=pcall(function() return Lighting:GetSunDirection() end)
    if ok and typeof(sun)=="Vector3" then daylight=clamp(sun.Y,0,1) end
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
    tint=tint:Lerp(Color3.new(1,1,1),strength*(if profile.cinematic then .12 else .45))
    if S.autoWhiteBalance then
        tint=tint:Lerp(Color3.new(tint.R*correction.R,tint.G*correction.G,
            tint.B*correction.B),strength*clamp(S.whiteBalanceStrength,0,1)*confidence)
    end
    if not S.adaptiveGrade then
        brightness=S.ccBrightness
        contrast=clamp(S.contrast+(if profile.cinematic then profile.contrast else 0),-.4,.4)
        saturation=clamp(S.saturation+(if profile.cinematic then profile.saturation else 0),-.4,.4)
        tint=if profile.cinematic then profile.tint else Color3.new(1,1,1)
    end
    if profile.cinematic then brightness=clamp(brightness+profile.cc,-.1,.1) end
    local smart=Suite.SmartColor.evaluate(sceneColor,daylight,indoor,exposure,safeGet(Lighting,"Brightness") or 1,profile)
    if smart.Strength>0 then
        brightness=clamp(brightness+smart.Brightness,-.1,.1)
        contrast=clamp(contrast+smart.Contrast,-.10,.4)
        saturation=clamp(saturation+smart.Saturation,-.4,.4)
        tint=tint:Lerp(Color3.new(tint.R*smart.Neutral.R,tint.G*smart.Neutral.G,
            tint.B*smart.Neutral.B),smart.NeutralWeight)
    end
    if S.giEnabled and Suite.GI.tint then
        local bounce=Suite.GI.tint
        if S.waterLightGuard then bounce=Color3.new(1,1,1):Lerp(bounce,Suite.Water.factor(Suite.Water.coverage,S.waterGuardStrength)) end
        tint=Color3.new(tint.R*bounce.R,tint.G*bounce.G,tint.B*bounce.B)
    end
    -- Clarity is a conservative global contrast adjustment, not pixel sharpening.
    contrast=clamp(contrast+.035*S.clarityStrength*(1-.65*brightRisk)*(1-.65*shadowRisk),-.10,.4)
    local manual=manualColorTint(clamp(S.colorTemperature,3500,9500),clamp(S.colorTint,-1,1))
    tint=Color3.new(clamp(tint.R*manual.R,.60,1),clamp(tint.G*manual.G,.60,1),
        clamp(tint.B*manual.B,.60,1))
    local dc,ds,db=Suite.Display.target(S.displayLook,S.displayStrength,S.displayShadowGuard,shadowRisk)
    contrast=clamp(contrast+dc,-.10,.4);saturation=clamp(saturation+ds,-.4,.4);brightness=clamp(brightness+db,-.1,.1)
    if S.displayLook=="Cinema Cool" then tint=tint:Lerp(Color3.new(.94,.98,1),.35*S.displayStrength) end
    Suite.ColorDiagnostics={DisplayLook=S.displayLook,WhiteBalanceConfidence=confidence,SceneColor=sceneColor,
        TemperatureSetting=S.colorTemperature,IndoorCoverage=indoor,
        HighlightRisk=brightRisk,ShadowRisk=shadowRisk,TargetTint=tint,
        SmartLook=S.smartLook,SmartActive=smart.Strength>0,SmartStrength=smart.Strength,
        MetadataLuma=smart.Luma,SmartHighlightRisk=smart.HighlightRisk,SmartDarkRisk=smart.DarkRisk}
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
    if S.exposureLock and Suite.Creator.lock then
        local lock=Suite.Creator.lock
        if not lock.grade then lock.grade=computeColorTarget(profile) end
        for key,value in pairs(lock.grade) do color[key]=value end
        gradeState.effect=color;gradeState.target=lock.grade
    else queueColorGrade(color,profile) end
    gradeState.status="Suite color correction"
end
local function stepColorGrade(dt)
    if not (Suite.Alive and S.enabled and S.lightingEnabled) then return end
    if S.exposureLock then return end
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
        if math.abs(difference)>.0001 and not (S.exposureLock and key=="Brightness") then color[key]=current+difference*alpha end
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
    Suite.V4.exposure=nil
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
    if Suite.V4.active() then
        local ok,sun=pcall(function() return Lighting:GetSunDirection() end)
        if ok then daylight=clamp(sun.Y*2,0,1) end
    end
    local targets=lightingTargets(state.base,state.coverage,daylight,
        clamp(S.lightingAdaptStrength,0,1)*(if Suite.GetModeProfile().cinematic then .35 else 1),clamp(S.indoorLift,0,1),
        clamp(S.highlightProtection,0,1))
    if Suite.V4.active() then
        local ambient=managedBase(Lighting,"Ambient") or state.base.Ambient
        local outdoor=managedBase(Lighting,"OutdoorAmbient") or state.base.OutdoorAmbient
        local delta,high,dark=Suite.V4.exposureDelta(state.coverage,daylight,ambient,outdoor,
            state.base.ExposureCompensation,state.base.Brightness,if S.v4ExposureEnabled then S.v4ExposureStrength else 0)
        targets.ExposureCompensation=clamp(state.base.ExposureCompensation+delta,-.55,.45)
        targets.Ambient=state.base.Ambient:Lerp(targets.Ambient,.5+.35*daylight)
        targets.OutdoorAmbient=state.base.OutdoorAmbient:Lerp(targets.OutdoorAmbient,.75)
        Suite.V4.exposure={DeltaEV=delta,HighlightRisk=high,DarkRisk=dark,Daylight=daylight}
    end
    if S.exposureLock then
        targets.ExposureCompensation=nil
        targets.Brightness=nil;targets.Ambient=nil;targets.OutdoorAmbient=nil
    end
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
    local activeMode=if profile==MODE_PROFILES.Auto then "Auto" else S.mode
    local detail=clamp(S.distanceDetail,0,1)
    local nightTone=clamp(S.nightAtmosphere,0,1)
    if state.kind=="rays" then
        local modeStrength=if activeMode=="Golden Hour" or activeMode=="Sunset"
            then 1.14 elseif activeMode=="Realistic" then .82 else 1
        local solar=clamp(day+.30*twilight*(1-night),0,1)
        local visibility=(1-a)+a*solar*(1-.30*coverage)
        local scale=if state.owned then ({1,.75,.40,0})[Performance.opticalLevel()+1] else 1
        local intensity=clamp(.78*(S.sunRaysIntensity^1.18)*modeStrength*scale
            *(1-.18*S.highlightProtection)*visibility*(profile.rayFactor or 1),0,.82)
        if S.waterLightGuard then
            local base=if state.owned then 0 else (state.base.Intensity or 0)
            intensity=math.min(intensity,base)+math.max(0,intensity-base)*Suite.Water.factor(Suite.Water.coverage,S.waterGuardStrength)
        end
        return {Intensity=intensity,
            Spread=clamp(S.sunRaysSpread*(1-.18*a*coverage),0,1)}
    end
    local multiplier=(FOG_MODE_MULTIPLIER[activeMode] or 1)*(profile.fogFactor or 1)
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
        density=clamp(S.atmosphereDensity*(profile.fogFactor or 1),0,.6)
        haze=clamp(S.atmosphereHaze*(profile.fogFactor or 1),0,3.5)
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
    local guard=if S.waterLightGuard then Suite.Water.factor(Suite.Water.coverage,S.waterGuardStrength) else 1
    local glow=if S.sunRaysEnabled then .34*S.sunlightGlow*guard else 0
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
    Suite.Water.sample()
    local profile=Suite.GetModeProfile()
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
    Suite.Creator.rack=nil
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
-- Autofocus prioritizes the visible local avatar, never other players.
function CameraEngine.avatarDistance(camera)
    local character=LocalPlayer.Character
    if not character or not character:IsDescendantOf(Workspace) then return nil end
    local root=character:FindFirstChild("HumanoidRootPart")
    if not root or not root:IsA("BasePart") then return nil end
    local point,visible=camera:WorldToViewportPoint(root.Position)
    if not visible or point.Z<3 or point.Z>200 then return nil end
    local cf,size=character:GetBoundingBox()
    local look=camera.CFrame.LookVector
    local center=(cf.Position-camera.CFrame.Position):Dot(look)
    local half=.5*(math.abs(cf.RightVector:Dot(look))*size.X+math.abs(cf.UpVector:Dot(look))*size.Y+math.abs(cf.LookVector:Dot(look))*size.Z)
    if center~=center or half~=half or center<3 or center>200 or half>60 then return nil end
    return center,math.max(3,half+2)
end
function CameraEngine.focusEnvelope(distance,radius,subjectDistance,subjectRadius)
    if not subjectDistance then return radius,true end
    local needed=math.abs(distance-subjectDistance)+subjectRadius
    return math.min(100,math.max(radius,needed)),needed<=100
end
function CameraEngine.computeTarget(camera)
    local profile=CameraEngine.profile
    local distance=clamp(S.dofFocusDistance,1,200)
    local autofocus=S.cameraAutoFocus and not Suite.Creator.rack
    local avatarDistance,avatarRadius
    if not Suite.Creator.rack and (S.protectAvatarFocus or (autofocus and S.focusLocalAvatar)) then
        avatarDistance,avatarRadius=CameraEngine.avatarDistance(camera)
    end
    if autofocus then
        local sample=(S.focusLocalAvatar and avatarDistance) or CameraEngine.sampleDistance(camera)
        distance=sample or (CameraEngine.target and CameraEngine.target.FocusDistance) or distance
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
    local covered
    radius,covered=CameraEngine.focusEnvelope(distance,radius,avatarDistance,avatarRadius)
    if not covered then near=0;far=0 end
    local scale=if Performance.opticalLevel()==2 then .45 elseif Performance.opticalLevel()==1 then .75 else 1
    return {FocusDistance=distance,InFocusRadius=radius,NearIntensity=near*scale,FarIntensity=far*scale,AvatarDistance=avatarDistance,AvatarRadius=avatarRadius}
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
        FocusTarget=if Suite.Creator.rack then "Rack focus" elseif CameraEngine.target.AvatarDistance and S.cameraAutoFocus and S.focusLocalAvatar then "Local avatar" elseif S.cameraAutoFocus then "Screen center" else "Manual",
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
    if not S.dofEnabled and CameraEngine.profile==nil then Suite.Creator.rack=nil;return end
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
    if not fx or fx.Parent~=Lighting or not fx.Enabled or not target then Suite.Creator.rack=nil;return end
    if CameraEngine.writeElapsed<1/30 then return end
    local elapsed=math.min(CameraEngine.writeElapsed,.25)
    CameraEngine.writeElapsed=0
    local rack=Suite.Creator.rack
    if rack then
        local t=clamp((os.clock()-rack.start)/rack.duration,0,1)
        local distance=rack.a+(rack.b-rack.a)*t*t*(3-2*t)
        fx.FocusDistance=distance;target.FocusDistance=distance
        if t>=1 then S.dofFocusDistance=rack.b;Suite.Creator.rack=nil end
    end
    local tau=1.55-1.30*clamp(S.focusSpeed,0,1)
    local alpha=1-math.exp(-elapsed/tau)
    local nextDistance=fx.FocusDistance+(target.FocusDistance-fx.FocusDistance)*alpha
    local nextRadius=fx.InFocusRadius+(target.InFocusRadius-fx.InFocusRadius)*alpha
    local guardedDistance=if rack then nil else target.AvatarDistance
    local protectedRadius,covered=CameraEngine.focusEnvelope(nextDistance,nextRadius,guardedDistance,target.AvatarRadius)
    if math.abs(fx.FocusDistance-nextDistance)>.0001 then safeSet(fx,"FocusDistance",nextDistance) end
    if math.abs(fx.InFocusRadius-protectedRadius)>.0001 then safeSet(fx,"InFocusRadius",protectedRadius) end
    for _,key in ipairs({"NearIntensity","FarIntensity"}) do
        local current=fx[key]
        local value=if covered then current+(target[key]-current)*alpha else 0
        if math.abs(value-current)>.0001 then safeSet(fx,key,value) end
    end
end
function Performance.applyBloom()
    local bloom=findOwnedEffect("XWM_Bloom")
    if not bloom or not S.enabled or not S.lightingEnabled then return end
    local tier=Performance.opticalLevel()
    local profile=Suite.GetModeProfile()
    local guard=if S.waterLightGuard then Suite.Water.factor(Suite.Water.coverage,S.waterGuardStrength) else 1
    Suite.Water.lastBloomGuard=guard
    local glow=if S.sunRaysEnabled then S.sunlightGlow*guard else 0
    local soft=S.highlightSoftness
    local protection=S.highlightProtection
    local scale=({1,.72,.38,0})[tier+1]
    bloom.Intensity=clamp(S.bloomIntensity*profile.bloom*(1-protection*.24)
        *(1+.22*glow)*(1-.22*soft)*scale*guard,0,.38)
    bloom.Size=clamp((S.bloomSize+18*soft)*math.max(.50,scale),0,56)
    bloom.Threshold=clamp(S.bloomThreshold+.14*protection-.07*glow+.04*soft,.65,2)
    if Suite.V4.active() then
        local response=Suite.V4.exposure
        local high=if response then response.HighlightRisk else 0
        local indoor=if Suite.LightingDiagnostics then Suite.LightingDiagnostics.RoofCoverage else 0
        local adapt=S.v4BloomResponse
        bloom.Intensity=clamp(bloom.Intensity*(1-.45*adapt*high)*(1+.12*adapt*indoor),0,.20)
        bloom.Size=clamp(bloom.Size*(1-.18*adapt*high),0,32)
        bloom.Threshold=clamp(bloom.Threshold+.22*adapt*high,.85,2)
        -- Respect authored bloom rather than stacking a second halo.
        for _,parent in ipairs({Lighting,Workspace.CurrentCamera or Lighting}) do
            for _,fx in ipairs(parent:GetChildren()) do
                if fx~=bloom and fx:IsA("BloomEffect") and fx.Enabled then bloom.Enabled=false;return end
            end
        end
    end
    bloom.Enabled=tier<3
end
-- Native Sky ownership. Preserve authored cube textures and restore only
-- properties written by the suite; use a default Sky only if none exists.
Suite.CelestialSky={authored=nil,builtin=nil}
function Suite.CelestialSky.restore()
    local state=Suite.CelestialSky
    if state.authored then restoreManaged(state.authored);state.authored=nil end
    destroyOwnedEffect("XWM_Sky")
    restoreManaged(Lighting,"GeographicLatitude")
    Suite.CelestialDiagnostics=nil
end
function Suite.CelestialSky.texture(sky,key,id)
    if id~="" and Suite.IsCelestialTextureId(id) then
        managedSet(sky,key,"rbxassetid://"..id)
    elseif S.celestialBuiltinTextures then
        local state=Suite.CelestialSky
        if not state.builtin then
            local template=Instance.new("Sky")
            state.builtin={SunTextureId=safeGet(template,"SunTextureId"),MoonTextureId=safeGet(template,"MoonTextureId")}
            template:Destroy()
        end
        local value=state.builtin[key]
        if type(value)=="string" and value~="" then managedSet(sky,key,value)
        else restoreManaged(sky,key) end
    else restoreManaged(sky,key) end
end
function Suite.CelestialSky.altitude(direction)
    return math.deg(math.asin(clamp(direction.Y,-1,1)))
end
function Suite.CelestialSky.readDirections()
    local result={}
    local ok,sun=pcall(function() return Lighting:GetSunDirection() end)
    if ok and typeof(sun)=="Vector3" then result.SunAltitude=Suite.CelestialSky.altitude(sun) end
    local moonOk,moon=pcall(function() return Lighting:GetMoonDirection() end)
    if moonOk and typeof(moon)=="Vector3" then result.MoonAltitude=Suite.CelestialSky.altitude(moon) end
    return result
end
function Suite.CelestialSky.sync(profile)
    local state=Suite.CelestialSky
    -- Manual orbit takes precedence over scene looks only when explicitly enabled.
    if S.celestialEnabled and S.celestialOverrideOrbit then
        managedSet(Lighting,"ClockTime",clamp(S.celestialTime,0,23.999))
        managedSet(Lighting,"GeographicLatitude",clamp(S.celestialLatitude,-90,90))
    else
        restoreManaged(Lighting,"GeographicLatitude")
        if profile.clock~=nil then managedSet(Lighting,"ClockTime",profile.clock)
        else restoreManaged(Lighting,"ClockTime") end
    end
    if not S.celestialEnabled then Suite.CelestialSky.restore();return end
    local sky=findSceneEffect("Sky","XWM_Sky")
    if state.authored and state.authored~=sky then
        restoreManaged(state.authored);state.authored=nil
    end
    if not sky then sky=getEffect("Sky","XWM_Sky") end
    if sky~=findOwnedEffect("XWM_Sky") then state.authored=sky end
    managedSet(sky,"CelestialBodiesShown",true)
    managedSet(sky,"SunAngularSize",if S.celestialSun then clamp(S.celestialSunSize,1,60) else 0)
    managedSet(sky,"MoonAngularSize",if S.celestialMoon then clamp(S.celestialMoonSize,1,60) else 0)
    managedSet(sky,"StarCount",math.floor(clamp(S.celestialStars,0,3000)+.5))
    if S.celestialRotateSky then
        managedSet(sky,"SkyboxOrientation",Vector3.new(S.celestialPitch,S.celestialYaw,S.celestialRoll))
    else restoreManaged(sky,"SkyboxOrientation") end
    Suite.CelestialSky.texture(sky,"SunTextureId",S.celestialSunTexture)
    Suite.CelestialSky.texture(sky,"MoonTextureId",S.celestialMoonTexture)
    local diag=Suite.CelestialSky.readDirections()
    diag.OwnSky=sky==findOwnedEffect("XWM_Sky")
    diag.OverrideOrbit=S.celestialOverrideOrbit
    diag.SunSize=safeGet(sky,"SunAngularSize")
    diag.MoonSize=safeGet(sky,"MoonAngularSize")
    Suite.CelestialDiagnostics=diag
end
-- Native terrain clouds. A weather look is an atmospheric mood, not actual
-- precipitation, wind physics or server-time manipulation.
Suite.Weather={owned=nil,authored=nil}
function Suite.Weather.reset()
    local state=Suite.Weather
    if state.authored then restoreManaged(state.authored);state.authored=nil end
    if state.owned then
        managedOriginals[state.owned]=nil
        pcall(function()state.owned:Destroy()end);state.owned=nil
    end
    Suite.WeatherDiagnostics=nil
end
function Suite.Weather.cloudColor(tint)
    tint=clamp(tint,-1,1)
    local neutral=Color3.fromRGB(245,247,250)
    return if tint>=0 then neutral:Lerp(Color3.fromRGB(255,204,168),tint)
        else neutral:Lerp(Color3.fromRGB(143,164,197),-tint)
end
function Suite.Weather.sync()
    if not (Suite.Alive and S.enabled and S.lightingEnabled and S.weatherEnabled) then Suite.Weather.reset();return end
    local state=Suite.Weather
    local cloud=nil
    for _,obj in ipairs(Terrain:GetChildren()) do
        if obj:IsA("Clouds") and obj~=state.owned then
            cloud=obj
            if obj.Enabled then break end
        end
    end
    if state.authored and state.authored~=cloud then restoreManaged(state.authored);state.authored=nil end
    if cloud then
        if state.owned then
            managedOriginals[state.owned]=nil
            pcall(function()state.owned:Destroy()end);state.owned=nil
        end
        state.authored=cloud
    else
        if state.owned and state.owned.Parent~=Terrain then
            managedOriginals[state.owned]=nil
            pcall(function()state.owned:Destroy()end);state.owned=nil
        end
        if not state.owned then state.owned=Instance.new("Clouds");state.owned.Name="XWM_Clouds";state.owned.Parent=Terrain end
        cloud=state.owned
    end
    managedSet(cloud,"Enabled",true)
    managedSet(cloud,"Cover",clamp(S.cloudCover,0,1))
    managedSet(cloud,"Density",clamp(S.cloudDensity,0,1))
    managedSet(cloud,"Color",Suite.Weather.cloudColor(S.cloudTint))
    Suite.WeatherDiagnostics={Look=S.weatherMode,Cover=safeGet(cloud,"Cover"),Density=safeGet(cloud,"Density"),Owned=cloud==state.owned}
end
-- Original optical effects: a subtle screen glare and camera-speed blur.
-- No downloaded overlays, camera writes, input interception or screen sampling.
Suite.Optics={elapsed=0,occlusionElapsed=0,lastLook=nil,camera=nil,blurSize=0,visibility=0,clear=false,gui=nil,ghosts={}}
function Suite.Optics.resetMotion()
    local o=Suite.Optics
    destroyOwnedEffect("XWM_MotionBlur")
    o.lastLook=nil;o.blurSize=0
end
function Suite.Optics.resetFlare()
    local o=Suite.Optics
    if o.gui then pcall(function()o.gui:Destroy()end);o.gui=nil end
    table.clear(o.ghosts);o.streak=nil;o.clear=false;o.visibility=0;o.occlusionElapsed=0
end
function Suite.Optics.reset()
    Suite.Optics.resetMotion();Suite.Optics.resetFlare()
    Suite.Optics.camera=nil;Suite.Optics.elapsed=0;Suite.OpticsDiagnostics=nil
end
function Suite.Optics.externalBlur(camera,owned)
    for _,parent in ipairs({Lighting,camera}) do
        if parent then for _,effect in ipairs(parent:GetChildren()) do
            if effect~=owned and effect:IsA("BlurEffect") and effect.Enabled and effect.Size>0 then return true end
        end end
    end
    return false
end
function Suite.Optics.createFlare()
    local o=Suite.Optics
    if o.gui and o.gui.Parent then return end
    Suite.Optics.resetFlare()
    local overlay=Instance.new("ScreenGui")
    overlay.Name="XWM_OpticalGlare";overlay.ResetOnSpawn=false;overlay.IgnoreGuiInset=true;overlay.DisplayOrder=-5
    overlay.Enabled=false
    local parent=LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not parent then overlay:Destroy();return end
    overlay.Parent=parent;o.gui=overlay
    -- Procedural translucent shapes, not copied image assets.
    local definitions={
        {offset=0,size=100,color=Color3.fromRGB(255,219,170),opacity=.09,ring=false},
        {offset=.45,size=30,color=Color3.fromRGB(180,214,242),opacity=.12,ring=true},
        {offset=.88,size=54,color=Color3.fromRGB(165,213,199),opacity=.08,ring=true},
        {offset=1.25,size=19,color=Color3.fromRGB(246,190,148),opacity=.10,ring=false},
    }
    for _,d in ipairs(definitions) do
        local ghost=Instance.new("Frame")
        ghost.Name="OpticalGhost";ghost.AnchorPoint=Vector2.new(.5,.5);ghost.Active=false;ghost.Selectable=false
        ghost.BackgroundColor3=d.color;ghost.BackgroundTransparency=1;ghost.BorderSizePixel=0;ghost.Visible=false
        ghost.Parent=overlay
        local rounding=Instance.new("UICorner");rounding.CornerRadius=UDim.new(1,0);rounding.Parent=ghost
        local stroke=nil
        if d.ring then
            stroke=Instance.new("UIStroke");stroke.Color=d.color;stroke.Thickness=1;stroke.Transparency=1;stroke.Parent=ghost
        end
        o.ghosts[#o.ghosts+1]={frame=ghost,stroke=stroke,data=d}
    end
    local streak=Instance.new("Frame")
    streak.Name="OpticalStreak";streak.AnchorPoint=Vector2.new(.5,.5);streak.BackgroundColor3=Color3.fromRGB(255,225,185)
    streak.BackgroundTransparency=1;streak.BorderSizePixel=0;streak.Active=false;streak.Selectable=false;streak.Visible=false
    streak.Parent=overlay
    local gradient=Instance.new("UIGradient")
    gradient.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,0),NumberSequenceKeypoint.new(1,1)})
    gradient.Parent=streak;o.streak=streak
end
function Suite.Optics.sync()
    local o=Suite.Optics
    if not (Suite.Alive and S.enabled and S.lightingEnabled) then Suite.Optics.reset();return end
    local scale=Performance.opticalLevel()
    local camera=Workspace.CurrentCamera
    local owned=findOwnedEffect("XWM_MotionBlur")
    if not S.motionBlurEnabled or S.motionBlurStrength<=0 or S.motionBlurMax<=0 or scale>=3 or not camera or Suite.Optics.externalBlur(camera,owned) then
        Suite.Optics.resetMotion()
    elseif not owned then
        owned=getEffect("BlurEffect","XWM_MotionBlur")
        owned.Size=0;owned.Enabled=false
    end
    if not S.lensFlareEnabled or S.lensFlareStrength<=0 or scale>=3 then Suite.Optics.resetFlare()
    else
        Suite.Optics.createFlare()
        local clouds=Terrain:FindFirstChildOfClass("Clouds")
        o.cloudAttenuation=if clouds and clouds.Enabled then 1-.65*clouds.Cover*clouds.Density else 1
    end
end
function Suite.Optics.hasSunDisk()
    local sky=Lighting:FindFirstChildOfClass("Sky")
    if sky and (not sky.CelestialBodiesShown or sky.SunAngularSize<=0) then return false end
    return not (S.celestialEnabled and not S.celestialSun)
end
function Suite.Optics.step(dt)
    local o=Suite.Optics
    if not (Suite.Alive and S.enabled and S.lightingEnabled) or not (S.motionBlurEnabled or S.lensFlareEnabled) then return end
    local camera=Workspace.CurrentCamera
    if not camera then return end
    o.elapsed+=math.max(0,dt)
    if o.elapsed<1/30 then return end
    local elapsed=math.min(o.elapsed,.20);o.elapsed=0
    if o.camera~=camera then
        o.camera=camera;o.lastLook=nil;o.blurSize=0;o.clear=false;o.visibility=0;o.occlusionElapsed=.30
    end
    local tier=Performance.opticalLevel()
    local factor=({1,.75,.4,0})[tier+1]
    local blur=findOwnedEffect("XWM_MotionBlur")
    if blur and S.motionBlurEnabled and factor>0 then
        local look=camera.CFrame.LookVector
        local speed=if o.lastLook then math.acos(clamp(look:Dot(o.lastLook),-1,1))/math.max(elapsed,1/120) else 0
        o.lastLook=look
        local target=clamp((speed-.16)/5,0,1)*clamp(S.motionBlurMax,0,8)*S.motionBlurStrength*factor
        if S.protectAvatarFocus then
            local root=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") then
                local p,visible=camera:WorldToViewportPoint(root.Position)
                if visible and p.Z>3 then target=0;o.blurSize=0 end
            end
        end
        local alpha=1-math.exp(-elapsed/(.055+.20*S.motionBlurSmoothness))
        o.blurSize+= (target-o.blurSize)*alpha
        blur.Size=if o.blurSize<.05 then 0 else o.blurSize
        blur.Enabled=blur.Size>.05
    end
    if o.gui and o.gui.Parent and S.lensFlareEnabled and factor>0 then
        local sun=Lighting:GetSunDirection()
        local projected,onScreen=camera:WorldToViewportPoint(camera.CFrame.Position+sun*1000)
        local visible=onScreen and projected.Z>0 and sun.Y>.015 and Suite.Optics.hasSunDisk()
        o.occlusionElapsed+=elapsed
        if not visible then o.clear=false
        elseif o.occlusionElapsed>=.25 then
            o.occlusionElapsed=0
            o.clear=Workspace:Raycast(camera.CFrame.Position,sun*800,Suite.GI.params())==nil
        end
        local target=if visible and o.clear then clamp(sun.Y*2,0,1)*S.lensFlareStrength*factor*(o.cloudAttenuation or 1) else 0
        o.visibility+= (target-o.visibility)*(1-math.exp(-elapsed/.15))
        o.gui.Enabled=o.visibility>.008
        if o.gui.Enabled and visible then
            local center=camera.ViewportSize*.5
            local screen=Vector2.new(projected.X,projected.Y)
            local extent=clamp(math.min(camera.ViewportSize.X,camera.ViewportSize.Y)/720,.6,1.7)*S.lensFlareSize
            for _,item in ipairs(o.ghosts) do
                local d=item.data
                local pos=screen+(center-screen)*d.offset
                item.frame.Position=UDim2.fromOffset(pos.X,pos.Y)
                item.frame.Size=UDim2.fromOffset(d.size*extent,d.size*extent)
                item.frame.BackgroundTransparency=if d.ring then 1 else 1-d.opacity*o.visibility
                if item.stroke then item.stroke.Transparency=1-d.opacity*o.visibility end
                item.frame.Visible=true
            end
            if o.streak then
                o.streak.Position=UDim2.fromOffset(screen.X,screen.Y);o.streak.Size=UDim2.fromOffset(220*extent,2*extent)
                o.streak.BackgroundTransparency=1-.22*o.visibility;o.streak.Visible=true
            end
        else
            o.gui.Enabled=false
        end
    end
    local diagnostics=Suite.OpticsDiagnostics
    if not diagnostics then diagnostics={};Suite.OpticsDiagnostics=diagnostics end
    diagnostics.MotionBlur=o.blurSize;diagnostics.Flare=o.visibility;diagnostics.Tier=tier
end
local function applyLighting()
    if not Suite.Alive or not S.enabled or not S.lightingEnabled then return end
    if not S.exposureLock then Suite.Creator.lock=nil end
    local profile=Suite.GetModeProfile()
    Suite.CelestialSky.sync(profile)
    Suite.Weather.sync()
    Suite.Optics.sync()
    if not S.giEnabled then Suite.GI.reset() end
    -- Gentle tone mapping of existing game lighting:
    -- highlight protection reduces overexposure; shadow lift raises ambient
    -- only, leaving unlit places darker than sunlit ones.
    local protection=S.highlightProtection
    local brightness=clamp(S.brightness*(profile.brightnessFactor or 1),.5,4)
    local exposure=lightState.exposureBase(S.exposure,profile.exposure)
    if S.exposureLock and Suite.Creator.lock then
        brightness=Suite.Creator.lock.brightness
        exposure=Suite.Creator.lock.ev
    end
    managedSet(Lighting,"Brightness",brightness)
    managedSet(Lighting,"EnvironmentDiffuseScale",clamp(S.envDiffuse*(profile.diffuseFactor or 1),0,1))
    -- Reduce environmental highlight strength without changing materials or maps.
    -- This is an approximation, not a specular anti-aliasing filter.
    local soft=S.highlightSoftness
    -- Global environment specular only; no new illumination or local light sources.
    local retention=clamp(S.specularRetention,0,1)
    local specular=clamp(S.envSpecular*(1-.35*soft*(1-retention)),0,1)
    managedSet(Lighting,"EnvironmentSpecularScale",specular)
    managedSet(Lighting,"ExposureCompensation",exposure)
    if S.exposureLock and not Suite.Creator.lock then Suite.Creator.lock={ev=exposure,brightness=brightness} end
    managedSet(Lighting,"GlobalShadows",true)
    managedSet(Lighting,"ShadowSoftness",profile.shadowSoftness or S.shadowSoftness)
    local baseAmbient=managedBase(Lighting,"Ambient") or Color3.fromRGB(75,75,75)
    local baseOutdoor=managedBase(Lighting,"OutdoorAmbient") or Color3.fromRGB(110,110,110)
    local lift=clamp(.12+.72*S.shadowLift,0,.84)
    if profile.cinematic then
        local raw=Suite.CinematicProfiles[S.mode]
        local auto=MODE_PROFILES.Auto
        local autoAmbient=lightState.liftAmbient(baseAmbient,auto.ambient,lift)
        local autoOutdoor=lightState.liftAmbient(baseOutdoor,auto.outdoor,lift*.66)
        managedSet(Lighting,"Ambient",autoAmbient:Lerp(baseAmbient:Lerp(raw.ambient,profile.ambientWeight),profile.strength))
        managedSet(Lighting,"OutdoorAmbient",autoOutdoor:Lerp(baseOutdoor:Lerp(raw.outdoor,profile.ambientWeight),profile.strength))
    elseif S.mode=="Auto" or S.mode=="Realistic" or profile==MODE_PROFILES.Auto then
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
    if Suite.Shafts then Suite.Shafts.safeUpdate() end

    if S.waterOverride then
        managedSet(Terrain,"WaterReflectance",S.terrainWaterReflectance)
        managedSet(Terrain,"WaterTransparency",S.terrainWaterTransparency)
        managedSet(Terrain,"WaterWaveSize",S.terrainWaterWaveSize)
        managedSet(Terrain,"WaterWaveSpeed",S.terrainWaterWaveSpeed)
    else
        restoreManaged(Terrain)
    end
end
local function restoreLighting()
    if Suite.Shafts then Suite.Shafts.clear() end
    CameraEngine.reset()
    AtmosphereEngine.reset()
    Suite.Water.reset()
    resetColorGrade()
    resetDynamicLighting()
    Suite.CelestialSky.restore()
    Suite.GI.reset()
    Suite.Optics.reset()
    Suite.Weather.reset()
    if Suite.Rain then Suite.Rain.reset() end
    if Suite.LensRain then Suite.LensRain.reset() end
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
-- Map material classification is independent of character gloss.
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
-- Original character coating: direct material and reflectance.
function MaterialEngine.directTarget(part,model,shiny,headEnabled,hairEnabled,headAccessoriesEnabled)
    if not part:IsA("BasePart") or not part:IsDescendantOf(model) then return nil end
    if part:GetAttribute("XWM_PreserveMaterial")==true then return nil end
    local node=part
    local accessory=nil
    local onHead=false
    while node and node~=model do
        if node.Name=="HumanoidRootPart" then return nil end
        if node.Name=="Head" then onHead=true end
        if node:IsA("Accessory") then accessory=node end
        node=node.Parent
    end
    if not accessory then
        if onHead then return if not headEnabled then nil elseif Suite.V4.active() or S.enhancedCharGloss or S.preserveTextures then "head" else "body" end
        return "body"
    end
    local kind=accessory.AccessoryType.Name
    local isHair=kind=="Hair"
    if kind=="Hat" or isHair or kind=="Face" or kind=="Eyebrow" or kind=="Eyelash" then onHead=true end
    -- Protect head-mounted accessories even when AccessoryType is incorrect.
    local handle=accessory:FindFirstChild("Handle")
    if handle then
        for _,joint in ipairs(handle:GetChildren()) do
            if joint:IsA("JointInstance") or joint:IsA("WeldConstraint") then
                local other=if joint.Part0==handle then joint.Part1 elseif joint.Part1==handle then joint.Part0 else nil
                if other and other.Name=="Head" then onHead=true end
            end
        end
        local head=model:FindFirstChild("Head")
        for _,attachment in ipairs(handle:GetChildren()) do
            if attachment:IsA("Attachment") then
                if attachment.Name=="HairAttachment" and kind=="Unknown" then isHair=true;onHead=true end
                if head and head:FindFirstChild(attachment.Name) then onHead=true end
            end
        end
    end
    if isHair then return if hairEnabled then "hair" else nil end
    if onHead then return if headAccessoriesEnabled then "headAccessory" else nil end
    return if shiny then "accessory" else nil
end
function MaterialEngine.applyDirect(part,model,requested,shiny,headEnabled,hairEnabled,headAccessoriesEnabled)
    local target=MaterialEngine.directTarget(part,model,shiny,headEnabled,hairEnabled,headAccessoriesEnabled)
    if not target then restorePart(part);return false end
    if Suite.V4.active() then
        -- Keep authored materials and protect PBR meshes and material variants.
        restoreManaged(part,"Material")
        if MaterialEngine.protectedSurface(part,true) then restorePart(part);return false end
        local material=MaterialEngine.classes[part.Material.Name]
        local cap=Suite.V4.glossCaps[material] or 0
        local weight=if target=="hair" then S.v4GlossHair elseif target=="head" then .18
            elseif target=="body" then S.v4GlossBody else S.v4GlossAccessory
        if cap<=0 or weight<=0 or requested<=0 then restorePart(part);return false end
        local original=managedBase(part,"Reflectance") or 0
        local reflectance=math.max(original,math.min(cap,requested*weight))
        if reflectance<=original+.001 then restorePart(part);return false end
        if not managedSet(part,"Reflectance",reflectance) then restorePart(part);return false end
        partOriginals[part]=true
        return true
    end
    if S.enhancedCharGloss or S.preserveTextures then
        restoreManaged(part,"Material")
        if MaterialEngine.protectedSurface(part,true) or part.Transparency>.02 then restorePart(part);return false end
        local class=MaterialEngine.classes[part.Material.Name]
        local cap=({metal=.76,polished=.62,plastic=.35,stone=.28,wood=.22,leather=.24,fabric=.13,matte=.12,corroded=.30})[class] or 0
        local weight=if target=="hair" then S.glossHairWeight elseif target=="head" then S.glossHeadWeight
            elseif target=="body" then S.glossBodyWeight else S.glossAccessoryWeight
        local original=managedBase(part,"Reflectance") or 0
        local gloss=math.min(cap,clamp(requested,0,1)*weight)
        if gloss<=original+.001 then restorePart(part);return false end
        if not managedSet(part,"Reflectance",gloss) then restorePart(part);return false end
        partOriginals[part]=true
        return true
    end
    if target=="accessory" and S.directorGloss>0 then
        restoreManaged(part,"Material")
        if MaterialEngine.protectedSurface(part,true) then restorePart(part);return false end
        local class=MaterialEngine.classes[part.Material.Name]
        local cap=Suite.V4.glossCaps[class] or 0
        local original=managedBase(part,"Reflectance") or 0
        local gloss=math.min(cap,S.directorGloss,requested)
        if gloss<=original or not managedSet(part,"Reflectance",gloss) then restorePart(part);return false end
        partOriginals[part]=true
        return true
    end
    -- Same property writes as makeCharacterShiny; managed for restoration.
    if not managedSet(part,"Material",Enum.Material.SmoothPlastic) then restorePart(part);return false end
    if not managedSet(part,"Reflectance",clamp(requested,0,1)) then restorePart(part);return false end
    partOriginals[part]=true
    return true
end
local function applyCharacterPart(part,model)
    if not Suite.Alive or not S.enabled or not S.charEnabled then restorePart(part);return end
    MaterialEngine.applyDirect(part,model,S.charReflectance,S.shinyAccessories,S.shinyHead,S.shinyHair,S.shinyHeadAccessories)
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
-- Seed once, then maintain membership even when the suite is disabled.
-- World-space shaft approximation: transparent layered Beam ribbons, no particles
-- or custom GPU shader. Only existing glass windows / authored source markers.
Suite.Shafts={entries={},count=0}
function Suite.Shafts.source(part)
    if not part:IsA("BasePart") or not part.Anchored or part:GetAttribute("XWM_PreserveMaterial")==true then return false end
    if part:GetAttribute("XWM_SunShaft")==true then return true end
    if part.Material~=Enum.Material.Glass and part.Transparency<.35 then return false end
    local node=part
    for _=1,3 do
        if not node or node==Workspace then break end
        local name=string.lower((node.Name:gsub("(%l)(%u)","%1 %2")))
        for token in name:gmatch("%a+") do
            if token=="window" or token=="windows" or token=="jendela" or token=="skylight" then return true end
        end
        node=node.Parent
    end
    return false
end
function Suite.Shafts.dimensions(size,cf)
    local a,b,c=size.X,size.Y,size.Z
    if a<=b and a<=c then return cf.RightVector,a,math.min(b,c) end
    if b<=a and b<=c then return cf.UpVector,b,math.min(a,c) end
    return cf.LookVector,c,math.min(a,b)
end
function Suite.Shafts.cap(request,tier)
    return math.max(0,math.min(math.floor(request),({12,6,3,0})[tier+1] or 0))
end
function Suite.Shafts.alpha(intensity,softness,day,index)
    local soft=clamp(softness,0,1)
    local weight=({.12+.15*soft,.18+.14*soft,.55-.18*soft})[index] or 0
    -- Bound total opacity; avoid a bright opaque sheet formed by three layers.
    return clamp(intensity,0,1)*clamp(day,0,1)*weight*.38
end
function Suite.Shafts.drop(source)
    local entry=Suite.Shafts.entries[source]
    if entry then entry.part:Destroy();Suite.Shafts.entries[source]=nil end
end
function Suite.Shafts.clear()
    for source in pairs(Suite.Shafts.entries) do Suite.Shafts.drop(source) end
    Suite.Shafts.count=0
    Suite.ShaftDiagnostics={Active=0,Mode="World-space approximation"}
end
function Suite.Shafts.build(source)
    local e={beams={}}
    local part=Instance.new("Part")
    part.Name="XWM_SunShaft"
    part.Size=Vector3.new(.05,.05,.05);part.Transparency=1;part.Anchored=true
    part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false
    local a=Instance.new("Attachment");a.Parent=part
    local b=Instance.new("Attachment");b.Parent=part
    for i=1,3 do
        local beam=Instance.new("Beam")
        beam.Attachment0=a;beam.Attachment1=b;beam.FaceCamera=true
        beam.LightEmission=.26;beam.LightInfluence=.45;beam.Segments=12
        beam.Enabled=false;beam.Parent=part;e.beams[i]=beam
    end
    part.Parent=wetRoot
    e.part=part;e.finish=b
    Suite.Shafts.entries[source]=e
    return e
end
function Suite.Shafts.hitLimit(length,distance,water)
    return math.min(length,math.max(0,distance-(water and 1.5 or .25)))
end
function Suite.Shafts.segment(source,sun)
    local normal,thickness,width=Suite.Shafts.dimensions(source.Size,source.CFrame)
    if width<1 or thickness>width*.45 or math.abs(normal:Dot(sun))<.12 then return nil end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={wetRoot,source}
    params.IgnoreWater=not S.waterLightGuard
    local center=source.Position
    local start=center-sun*(thickness/(2*math.abs(normal:Dot(sun)))+.08)
    -- Reject blocked exterior paths; shorten all rays to the nearest hit.
    local exterior=center+sun*(thickness/(2*math.abs(normal:Dot(sun)))+.08)
    if Workspace:Raycast(exterior,sun*180,params) then return nil end
    local side=sun:Cross(Vector3.yAxis)
    if side.Magnitude<.01 then side=sun:Cross(Vector3.xAxis) end
    side=side.Unit
    local length=S.shaftLength
    local waterHit=false
    width=math.min(width*.72,14)
    for _,offset in ipairs({0,-.35,.35}) do
        local hit=Workspace:Raycast(start+side*width*offset,-sun*length,params)
        if hit then
            local water=hit.Material==Enum.Material.Water
            waterHit=waterHit or water
            length=Suite.Shafts.hitLimit(length,hit.Distance,water)
        end
    end
    if length<2 then return nil end
    return start,start-sun*length,width,waterHit
end
function Suite.Shafts.update()
    local shafts=Suite.Shafts
    local camera=Workspace.CurrentCamera
    local limit=shafts.cap(S.shaftBudget,Performance.opticalLevel())
    if not Suite.Alive or not S.enabled or not S.lightingEnabled or not S.shaftEnabled or S.shaftIntensity<=0 or limit==0 or not camera then shafts.clear();return end
    local sun=Lighting:GetSunDirection()
    if sun.Y<=.025 then shafts.clear();return end
    if wetRoot.Parent~=Workspace then ensureWetRoot() end
    Suite.MapIndex.seed()
    local candidates={}
    local pos=camera.CFrame.Position
    local candidateCount=0
    for source in pairs(Suite.MapIndex.windows) do
        if source:IsDescendantOf(Workspace) and shafts.source(source) and not characterAncestor(source)
            and (S.shaftAutoWindows or source:GetAttribute("XWM_SunShaft")==true) then
            local distance=(source.Position-pos).Magnitude
            if distance<=S.shaftDistance then
                candidateCount+=1
                local entry={source=source,distance=distance}
                if #candidates<limit*3 then candidates[#candidates+1]=entry
                else
                    local far=1
                    for j=2,#candidates do if candidates[j].distance>candidates[far].distance then far=j end end
                    if distance<candidates[far].distance then candidates[far]=entry end
                end
            end
        end
    end
    table.sort(candidates,function(a,b)return a.distance<b.distance end)
    local keep={};local active=0;local waterStops=0
    local daylight=clamp(sun.Y*3,0,1)
    local color=Color3.fromRGB(255,218,181):Lerp(Color3.fromRGB(239,243,255),clamp(sun.Y*2,0,1))
    for i=1,math.min(#candidates,limit*3) do
        if active>=limit then break end
        local item=candidates[i];local source=item.source
        local start,finish,width,waterHit=shafts.segment(source,sun)
        if start then
            local e=shafts.entries[source]
            if not e or e.part.Parent~=wetRoot then shafts.drop(source);e=shafts.build(source) end
            e.part.CFrame=CFrame.new(start)
            e.finish.Position=finish-start
            local fade=clamp((S.shaftDistance-item.distance)/math.max(8,S.shaftDistance*.2),0,1)
            fade=fade*fade*(3-2*fade)
            if waterHit then waterStops+=1;fade=fade*(1-.55*S.waterGuardStrength) end
            local layersCount=if Performance.opticalLevel()==0 then 3 elseif Performance.opticalLevel()==1 then 2 else 1
            e.alpha=e.alpha or {}
            if e.lastColor~=color then
                e.lastColor=color
                local tint=ColorSequence.new(color)
                for _,beam in ipairs(e.beams) do beam.Color=tint end
            end
            for j,beam in ipairs(e.beams) do
                local alpha=shafts.alpha(S.shaftIntensity,S.shaftSoftness,daylight,j)*fade
                if j<=3-layersCount or alpha<=.001 then
                    if beam.Enabled then beam.Enabled=false end
                    continue
                end
                local extent=width*(j==1 and 1 or j==2 and .78 or .48)*(.82+.18*S.shaftSoftness)
                beam.Width0=extent;beam.Width1=extent*.86
                if not e.alpha[j] or math.abs(alpha-e.alpha[j])>.0005 then
                    e.alpha[j]=alpha
                    beam.Transparency=NumberSequence.new({
                        NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.045,1-alpha*.26),
                        NumberSequenceKeypoint.new(.12,1-alpha*.78),NumberSequenceKeypoint.new(.24,1-alpha),
                        NumberSequenceKeypoint.new(.4,1-alpha*.95),NumberSequenceKeypoint.new(.6,1-alpha*.72),
                        NumberSequenceKeypoint.new(.84,1-alpha*.25),NumberSequenceKeypoint.new(.94,1-alpha*.05),
                        NumberSequenceKeypoint.new(1,1)})
                end
                if not beam.Enabled then beam.Enabled=true end
            end
            keep[source]=true;active+=1
        end
    end
    for source in pairs(shafts.entries) do if not keep[source] then shafts.drop(source) end end
    shafts.count=active
    Suite.ShaftDiagnostics={Active=active,Candidates=candidateCount,Budget=limit,WaterStops=waterStops,Mode="World-space approximation"}
end
function Suite.Shafts.safeUpdate()
    local ok,err=pcall(Suite.Shafts.update)
    if not ok then Suite.Shafts.clear();Suite.LastVisualError=tostring(err) end
end
Suite.MapIndex={parts={},humanoids={},windows={},partList={},partSlots={},wetCursor=0,ready=false}
function Suite.MapIndex.add(obj)
    if obj:IsA("BasePart") then
        local index=Suite.MapIndex
        if not index.parts[obj] then
            index.parts[obj]=true;index.partList[#index.partList+1]=obj;index.partSlots[obj]=#index.partList
        end
        if Suite.Shafts.source(obj) then index.windows[obj]=true else index.windows[obj]=nil end
    elseif obj:IsA("Humanoid") then Suite.MapIndex.humanoids[obj]=true end
end
function Suite.MapIndex.remove(obj)
    local index=Suite.MapIndex
    local slot=index.partSlots[obj]
    if slot then
        local last=#index.partList;local moved=index.partList[last]
        if slot~=last then index.partList[slot]=moved;index.partSlots[moved]=slot end
        index.partList[last]=nil;index.partSlots[obj]=nil
        if index.wetCursor> #index.partList then index.wetCursor=0 end
    end
    index.parts[obj]=nil;index.humanoids[obj]=nil;index.windows[obj]=nil
end
function Suite.MapIndex.nextWet()
    local index=Suite.MapIndex;local size=#index.partList
    if size==0 then return nil end
    index.wetCursor=index.wetCursor%size+1
    return index.partList[index.wetCursor]
end
function Suite.MapIndex.seed()
    local index=Suite.MapIndex
    if index.ready then return end
    for _,obj in ipairs(Workspace:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Humanoid")) and not obj:IsDescendantOf(wetRoot) then index.add(obj) end
    end
    index.ready=true
end
local function scanCharacters()
    if not S.charEnabled then return end
    Suite.MapIndex.seed()
    local seen={}
    for _,player in ipairs(Players:GetPlayers()) do
        local ch=player.Character
        if ch then seen[ch]=true;applyCharacter(ch) end
    end
    for humanoid in pairs(Suite.MapIndex.humanoids) do
        local model=humanoid.Parent
        if model and model:IsA("Model") and not seen[model] then
            seen[model]=true;applyCharacter(model)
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
-- Enhanced mode retains V9 on slabs, but irregular objects use native
-- reflectance instead of duplicated transparent geometry.
ReflectionEngine.vegetationTokens={tree=true,trees=true,trunk=true,bark=true,branch=true,branches=true,leaf=true,leaves=true,foliage=true,plant=true,plants=true,grass=true,flower=true,flowers=true,bush=true,pohon=true,daun=true,rumput=true}
function ReflectionEngine.vegetation(part)
    if part.Material==Enum.Material.Grass or part.Material==Enum.Material.LeafyGrass then return true end
    local node=part
    for _=1,4 do
        if not node or node==Workspace then break end
        local name=string.lower((node.Name:gsub("(%l)(%u)","%1 %2")))
        for token in string.gmatch(name,"%a+") do
            if ReflectionEngine.vegetationTokens[token] then return true end
        end
        node=node.Parent
    end
    return false
end
function ReflectionEngine.materialClass(part)
    local native=MaterialEngine.classes[part.Material.Name]
    if native=="protected" then return native end
    local category=part:GetAttribute("XWM_MaterialClass")
    if category=="vegetation" or category=="wood" or category=="stone" or category=="polished" or category=="metal" or category=="plastic" or category=="fabric" then return category end
    if ReflectionEngine.vegetation(part) then return "vegetation" end
    return native
end
function ReflectionEngine.enhancedKind(part)
    local class=ReflectionEngine.materialClass(part)
    if not class or class=="protected" then return nil end
    if class=="vegetation" then return if S.enhancedVegetation then "vegetation" else nil end
    if class=="wood" and not S.enhancedWood then return nil end
    if (class=="metal" or class=="corroded") and not S.enhancedMetal then return nil end
    local size,cf=part.Size,part.CFrame
    local normal,thickness,width=Suite.Shafts.dimensions(size,cf)
    local up=math.abs(normal:Dot(Vector3.yAxis))
    if width>4 and thickness<=width*.4 and up>.85 then
        return if S.applyToFloors then "floor" else nil
    end
    if width>4 and thickness<=width*.25 and up<.25 then
        return if S.applyToWalls then "wall" else nil
    end
    -- Use native reflectance for irregular meshes and sculpted decoration.
    if class=="wood" then return "wood" end
    if class=="metal" or class=="corroded" then return "metal" end
    if S.applyToNamedObjects and (hasName(part.Name,floorNames) or hasName(part.Name,wallNames)) then
        if hasName(part.Name,floorNames) and S.applyToFloors then return "decor" end
        if hasName(part.Name,wallNames) and S.applyToWalls then return "decor" end
    end
    return if S.enhancedDecor then "decor" else nil
end
function ReflectionEngine.enhancedNative(part,kind,baseOnly)
    local class=ReflectionEngine.materialClass(part)
    local cap=if kind=="vegetation" then (if MaterialEngine.classes[part.Material.Name]=="wood" then .20 else .12)
        elseif kind=="wood" then .30 elseif kind=="metal" then .65
        else ({stone=.24,polished=.45,plastic=.30,wood=.30,metal=.65,corroded=.28,matte=.08,fabric=.10,leather=.16})[class] or 0
    local weight=if kind=="vegetation" then S.foliageGloss elseif kind=="wood" then S.woodGloss elseif kind=="metal" then S.metalGloss else S.decorGloss
    local restraint=if S.preserveTextures and class~="metal" then .70+.30*S.specularBalance else 1
    return cap*clamp(weight,0,1)*clamp(S.enhancedMapGloss,0,1)*clamp(if baseOnly then S.wetStrength else Suite.Rain.strength(S.wetStrength),0,1)*restraint
end
function ReflectionEngine.face(part)
    if S.wetMode=="V9 Enhanced" then
        local kind=ReflectionEngine.enhancedKind(part)
        if kind=="floor" then
            local legacy,pose=ReflectionEngine.originalGeometry(part,"Original V9",true,false,false)
            if legacy then return legacy,pose end
            return part.Size+Vector3.new(.05,.05,.05),part.CFrame
        end
        if kind=="wall" then return part.Size+Vector3.new(.04,.04,.04),part.CFrame end
        return nil
    end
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
        local t,r,c=ReflectionEngine.originalValues(source.Color,if S.wetMode=="V9 Enhanced" then "Original V9" else S.wetMode,S.overlayTransparency,S.overlayReflectance,Suite.Rain.strength(S.wetStrength))
        -- Keep legacy Original V9 exact. Enhanced/V10 prioritize the original surface color.
        if S.preserveTextures and S.wetMode~="Original V9" then
            t=math.max(t,.86+.08*S.textureDetail);c=c:Lerp(source.Color,.45+.45*S.textureDetail)
        end
        return t,r,c
    end
    local cap=if S.manualWet then .40 else ReflectionEngine.caps[class] or 0
    local weight=if S.manualWet then 1 else ReflectionEngine.weights[class] or 0
    local strength=clamp(Suite.Rain.strength(S.wetStrength),0,1)
    local balance=clamp(S.reflectionBalance,0,1)
    local value=select(3,source.Color:ToHSV())
    local daylight=clamp(math.sin((Lighting.ClockTime-6)*math.pi/12),0,1)
    local risk=clamp(.60*value+.40*daylight,0,1)
    local restraint=if S.manualWet then 1 else 1-.45*balance*risk
    if S.visualFidelity and not S.manualWet then
        restraint=restraint*(1-.12*S.specularBalance*risk)
    end
    if Suite.V4.active() then
        -- Wet glazed tile and metal respond more strongly than concrete.
        restraint=1-.45*balance*risk
        cap=Suite.V4.wetCaps[class] or 0
        weight=(Suite.V4.wetWeights[class] or 0)*S.v4WetResponse
        restraint=restraint*(1-.15*daylight)
    end
    local reflectance=math.min(math.max(0,cap-source.Reflectance),S.overlayReflectance)*strength*weight*restraint
    -- Reflectance is independent of partial transparency in Roblox.
    -- Cap it separately; make the film nearly clear and source-colored.
    local manual=S.manualWet and not Suite.V4.active()
    local opacity=clamp((1-S.overlayTransparency)*strength*weight*restraint,0,if manual then .45 elseif Suite.V4.active() then .065 else .12)
    if S.preserveTextures and not manual then
        opacity=opacity*(1-.48*S.textureDetail)
        if S.wetMode=="Adaptive" and not Suite.V4.active() then
            local roughness=class=="stone" and .65 or class=="plastic" and .85 or .12
            opacity*=1-.35*roughness*S.textureDetail
            reflectance*=1-.45*roughness*risk*balance
        end
    end
    if opacity<.001 and reflectance<.001 then return 1,0,source.Color end
    local transparency=clamp(1-math.max(opacity,.001),if manual then .55 else .88,.999)
    local darkness=clamp(S.overlayDarkness*strength*weight,0,if manual then .35 elseif Suite.V4.active() then .045 else .07)
    local color=source.Color:Lerp(Color3.new(0,0,0),darkness)
    return transparency,reflectance,color
end
local function wetCandidate(part)
    if not S.wetFilmEnabled or S.wetStrength<=0 or Performance.budget()==0 then return false end
    if Suite.V4.active() and (S.wetMode~="Adaptive" or S.v4WetResponse<=0) then return false end
    if S.wetMode=="Adaptive" then
        if not part:IsA("Part") or part.Shape~=Enum.PartType.Block then return false end
    elseif not (part:IsA("Part") or part:IsA("MeshPart") or part:IsA("UnionOperation")) then return false end
    if not part.Anchored or part.Transparency>.02 then return false end
    if part:IsDescendantOf(wetRoot) or characterAncestor(part) then return false end
    if part.Material==Enum.Material.Water or part.Material==Enum.Material.Neon or part.Material==Enum.Material.ForceField then return false end
    if S.preserveTextures and S.wetMode~="Original V9" and MaterialEngine.protectedSurface(part,S.wetMode=="V9 Enhanced") then return false end
    if S.wetMode=="V9 Enhanced" then
        if MaterialEngine.protectedSurface(part,true) or part.LocalTransparencyModifier>.02 then return false end
        local kind=ReflectionEngine.enhancedKind(part)
        if not kind then return false end
        if kind=="floor" or kind=="wall" then
            if S.preserveTextures and MaterialEngine.protectedSurface(part,false) then return false end
            local ok,variant=pcall(function() return MaterialEngine.service:GetBaseMaterialOverride(Enum.Material.Glass) end)
            if ok and type(variant)=="string" and variant~="" then return false end
            return ReflectionEngine.face(part)~=nil
        end
        return ReflectionEngine.enhancedNative(part,kind,true)>(managedBase(part,"Reflectance") or 0)+.001
    end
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
    if Suite.V4.active() then
        local cap=Suite.V4.wetCaps[class]
        if not cap or part.Reflectance>=cap then return false end
    elseif part.Reflectance>=(if S.manualWet then .40 else ReflectionEngine.caps[class]) then return false end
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
    local kind=if S.wetMode=="V9 Enhanced" then ReflectionEngine.enhancedKind(part) else nil
    local native=kind and kind~="floor" and kind~="wall"
    if native then
        if layer and layer~=part then dropLayer(part);layer=nil end
        if not layer and layerCount>=Performance.budget() then return end
        local reflectance=math.max(managedBase(part,"Reflectance") or 0,ReflectionEngine.enhancedNative(part,kind))
        if managedSet(part,"Reflectance",reflectance) then
            if not layer then layers[part]=part;layerCount+=1 end
        else dropLayer(part) end
        return
    end
    if layer==part then dropLayer(part);layer=nil end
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
            or (layer~=source and layer.Parent~=wetRoot) or not wetCandidate(source) or layerCount>Performance.budget() then
            dropLayer(source)
        else
            applyWetPart(source)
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
                    or (layer~=source and layer.Parent~=wetRoot) or not wetCandidate(source) or layerCount>Performance.budget() then
                    dropLayer(source)
                else
                    applyWetPart(source)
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
            Suite.MapIndex.seed()
            -- Persistent dense index: no full-map copy or repeated GetDescendants.
            local remaining=#Suite.MapIndex.partList
            for _=1,remaining do
                local obj=Suite.MapIndex.nextWet()
                if not obj then break end
                if not (Suite.Alive and S.enabled and S.varnishEnabled and S.wetFilmEnabled
                    and generation==wetGeneration) then break end
                if layerCount>=Performance.budget() then break end
                if not layers[obj] and obj:IsA("BasePart") and obj:IsDescendantOf(Workspace)
                    and not obj:IsDescendantOf(wetRoot) then
                    local applied,message=pcall(applyWetPart,obj)
                    if not applied then Suite.LastVisualError=tostring(message) end
                end
                count+=1
                local batch=if Performance.level()>=2 then 24 elseif Performance.level()==1 then 60 else 120
                if count%batch==0 then task.wait() end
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
        Suite.Optics.sync()
        if S.giEnabled then Suite.GI.update() end
        -- Atmosphere update preserves its ownership guards.
        AtmosphereEngine.update(false)
    end
    if Suite.Shafts then Suite.Shafts.safeUpdate() end
    if tier<old and S.varnishEnabled and S.wetFilmEnabled then task.spawn(scanWet) end
end
function Performance.classifyWindow(fps,slow,p95,p99,n,target)
    local budget=1000/target
    local enough=n>=60
    local bad=fps<target*.78 or (slow>.12 and fps<target*.95)
        or (enough and (p95>1.35*budget or (p99>2.25*budget and (n>=120 or slow>.025))))
    local good=fps>=target*.97 and slow<.04 and enough and p95<=1.16*budget and p99<=1.65*budget
    return bad,good
end
function Performance.regressed(before,after,target)
    return after.Stability<before.Stability-4 or after.P95Ms>math.max(1200/target,before.P95Ms*1.18)
        or after.P99Ms>math.max(1800/target,before.P99Ms*1.25)
        or after.SlowPercent>math.max(before.SlowPercent+4,7)
        or after.FPS<math.min(target*.90,before.FPS*.90)
end
function Performance.evaluate()
    local frames,total=Performance.frames,Performance.total
    if frames<1 or total<=0 then return end
    local c=Suite.Creator
    local ordered=Performance.sortBuffer or {}
    Performance.sortBuffer=ordered
    table.clear(ordered)
    table.move(c.samples,1,#c.samples,1,ordered)
    if #ordered>0 then
        table.sort(ordered)
        c.sampleCount=#ordered
        c.p50=(ordered[math.floor((#ordered+1)/2)]+ordered[math.ceil((#ordered+1)/2)])/2
        c.p95=ordered[math.ceil(#ordered*.95)]
        c.p99=ordered[math.ceil(#ordered*.99)]
        c.worst=ordered[#ordered]
        c.spikes=0
        for _,ms in ipairs(ordered) do
            if ms>1500/S.targetFPS then c.spikes+=1 end
        end
    end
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
        local bad,good=Performance.classifyWindow(fps,slowRatio,c.p95,c.p99,#ordered,target)
        Performance.bad=if bad then Performance.bad+1 else 0
        Performance.good=if good then Performance.good+1 else 0
        local elapsed=os.clock()-Performance.lastChange
        -- Severe sustained drops get a faster resource reduction. Regular
        -- changes still use hysteresis to avoid oscillation.
        if fps<target*.50 and slowRatio>.5 and elapsed>=2 and Performance.tier<3 then
            Performance.setTier(Performance.tier+1)
        elseif Performance.bad>=3 and elapsed>=6 and Performance.tier<3 then
            Performance.setTier(Performance.tier+1)
        elseif Performance.good>=5 and elapsed>=10 and Performance.tier>0 then
            Performance.setTier(Performance.tier-1)
        end
    end
    Suite.PerformanceDiagnostics={FPS=fps,FrameTimeMs=Performance.lastMs,
        PeakFrameMs=peak*1000,MedianFrameMs=c.p50,P95FrameMs=c.p95,P99FrameMs=c.p99,SlowFrameRatio=slowRatio,MemoryMB=Performance.memory,
        Tier=Performance.names[Performance.level()+1],OverlayCount=layerCount,
        OverlayBudget=Performance.budget(),TargetFPS=S.targetFPS,SampleCount=c.sampleCount,ClientOnly=true}
    if Performance.draw then Performance.draw() end
end
local function fullApply()
    table.clear(Suite.Creator.samples);Suite.Creator.sampleIndex=0;Suite.Creator.p50=nil;Suite.Creator.p95=nil;Suite.Creator.p99=nil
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
    if name==Suite.V4.name and not Suite.V4.allowed() then status="V4 requires a personally owned experience";return end
    S.quality=name
    if preset.off then
        if Suite.Freecam then Suite.Freecam.stop("Visual Suite off") end
        Suite.Creator.freecamArmed=false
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
        performanceMonitor=true,performanceScaleOptics=true,advancedUI=true,uiScale=true,menuKey=true,freeCursor=true,quality=true,mode=true,wetMode=true,
        freecamSpeed=true,freecamSmoothness=true,freecamFov=true,freecamSensitivity=true,
        charEnabled=true,charReflectance=true,shinyAccessories=true,shinyHead=true,
        shinyHair=true,shinyHeadAccessories=true,cinematicStrength=true,
        enhancedCharGloss=true,glossBodyWeight=true,glossAccessoryWeight=true,glossHairWeight=true,glossHeadWeight=true,
        enhancedVegetation=true,enhancedWood=true,enhancedMetal=true,enhancedDecor=true,enhancedMapGloss=true,
        foliageGloss=true,woodGloss=true,metalGloss=true,decorGloss=true,
        shaftEnabled=true,shaftAutoWindows=true,shaftIntensity=true,shaftSoftness=true,shaftLength=true,shaftDistance=true,shaftBudget=true,
        displayLook=true,displayStrength=true,displayShadowGuard=true,focusLocalAvatar=true,protectAvatarFocus=true,
        preserveTextures=true,clarityStrength=true,waterLightGuard=true,waterGuardStrength=true,waterOverride=true,
        terrainWaterReflectance=true,terrainWaterTransparency=true,terrainWaterWaveSize=true,terrainWaterWaveSpeed=true}
    if S.wetMode=="V9 Enhanced" then
        for _,key in ipairs({"applyToFloors","applyToWalls","applyToNamedObjects","wetStrength","overlayReflectance","overlayTransparency","manualWet","varnishEnabled","wetFilmEnabled"}) do keep[key]=true end
    end
    for _,key in ipairs(SAVE_FIELDS) do if key:match("^rain") or key:match("^lensRain") or key:match("^lensWet") or key:match("^lensSize") or key:match("^lensDensity") or key:match("^lensOpacity") or key:match("^lensFlow") or key:match("^lensLifetime") or key:match("^lensEvaporation") or key:match("^lensMotion") or key:match("^ui") then keep[key]=true end end
    for _,fields in ipairs({Suite.CelestialFields,Suite.GIFields,Suite.OpticsFields,Suite.WeatherFields}) do
        for _,key in ipairs(fields) do keep[key]=true end
    end
    for _,key in ipairs({"smartCorrectionEnabled","smartLook","smartStrength","smartTone","smartColor","smartPreserve"}) do keep[key]=true end
    restoreParts()
    restoreLighting()
    clearLayers()
    Performance.tier=0
    for _,key in ipairs(SAVE_FIELDS) do
        if not keep[key] then S[key]=PresetUI.defaults[key] end
    end
    for key,value in pairs(preset)do
        if not keep[key] then S[key]=value end
    end
    if name==Suite.V4.name then
        S.wetMode="Adaptive";S.mode="Auto";S.charEnabled=true
        S.shinyHead=false;S.shinyHair=false;S.shinyHeadAccessories=false;S.shinyAccessories=true
        S.charReflectance=.24;S.smartCorrectionEnabled=true;S.smartLook="Natural"
        S.smartStrength=.70;S.smartTone=.72;S.smartColor=.48;S.smartPreserve=.86
        S.adaptivePerformance=true;S.performanceScaleOptics=true;S.targetFPS=60
        S.giLocalLights=false;S.motionBlurEnabled=false;S.lensFlareEnabled=false
    end
    -- Keep original Glass tuning when changing global quality profiles.
    if S.wetMode~="Adaptive" and S.wetMode~="V9 Enhanced" then
        S.overlayReflectance=.01;S.overlayTransparency=.85;S.wetStrength=1
        S.applyToFloors=true;S.applyToWalls=S.wetMode=="Original V10";S.applyToNamedObjects=true
    end
    S.enabled=true
    fullApply()
    status="Quality "..name
end
local function applyMode(name)
    if not MODE_PROFILES[name] then return end
    S.mode=name
    -- CelestialSky.sync resolves clock ownership consistently during apply.
    if S.enabled and S.lightingEnabled then applyLighting() end
    status="Mode "..name
end
local function loadSelectedSlot()
    local slot=savedSlots[tostring(selectedSlot)]
    if not slot then status="Slot "..selectedSlot.." masih kosong";return end
    if not applySnapshot(slot.data) then status="Preset unavailable in this experience";return end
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
    if Suite.Freecam then Suite.Freecam.stop("Visual Suite restored") end
    Suite.Creator.freecamArmed=false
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
gui.DisplayOrder=9000 -- separate from VD, which uses 10000
gui.Parent=LocalPlayer:WaitForChild("PlayerGui")
Suite.Brand=-- XandMe shared brand source: original uploaded PNG, SHA256 5a0f70bf78801f3aab91d812f2a25cadde586fb4e3801510d6a35676efef941b
-- Native image path only. If unavailable, the standard GUI geometry fallback
-- draws a bounded low-resolution alpha silhouette; no external asset injection.
(function()
    local B={images={},marks={},alive=true,mode="Geometry",intro=nil}
    local W,H=320,213
    local RLE=table.concat({
        "ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00be000101ff00ff00ff00ff0030000101db000101ff00eb0001070102380001070106ff000500012c0103360001010100011e012501000102ff000200010b015d010001013500010101000124015701000103ff000102010001310186010001033500010101000119019501000101ff00010401010170018801000104350001010100010601c20121010001010f000101ee000102010001bb01640100010336000101010001c70164010101040f000101ed0001020100012001f00130010001021600020101040100010101041a000104010001a501bc01000102a100010201015a0001040100018101ee010701000101150001010100012601070201013001090101180001040100017101fb0116010001025500020147000204020001020103010156000201010701e801b701000102150001020100012401420100010501000132015a01000102170001030100013801ff016a010001045200010101030102480001010108012e013d011e030001040102540001030100016301ff017001000104150001020101018501180100010101020103019f012401010102160001010100010d01ef01d30102010150000102010303000110011801064700010101220160018d015a01090200010201030101500001010102011101e301fc0131010001031400010301000158019b01000103010001040100016401aa0100010217000103010001af01ff0144010001034c00010101040300010c015001710148011601034a00012e019e01d1019001280300010301024e0001030100017f01ff01cf0105020114000101010401d3015001010103010001010100011501ef013501000103160001040100016901ff01b7010001024a00020303000139019b01c2018301244b00010101020200013701bc01f701bb014901050200010301020d0001013d0001020101012301ef01ff017b010001050700020102000101080001030100015901f2010e0100010102000102010001c001bb010001020b0001010a0001020100012301f301fd014001000103460001010103010102000117017301d901f101930120020002014b00010101030200013b01c001ff01dd017b011e02000102010349000104010001ab01ff01f20121010001020a00030106000201010301da01b901000102030001040101017401ff012901000102080003010b000102010001b601ff01c70105010201014300010101030300013c019601f601ff01a401230200010301014f0002020200015c01e401ff",
        "01f001990138030001030101450001040100015401ff01fe01ac010001030500020104000301060001030100014c01ff016e01010104030001030100013601ff019401000103080004010a0001040100016702ff015d0100010341000101010402000105015601bc02ff01c00134020001040101530002020100010e017e01f501ff01fc01b00144030001030101420001020100011d01e801fe01ff013f010001030c00020106000102010001bc01ff013501000103030001010100010f01e901ef01130100010106000101020002010a0001010100011b01f101fe01d80109010201013e00010101030200010d016b01d002ff01db0161020001030102570001040200012601a602ff01fe01c9015c0106020001040101200002010102010309040103020202010d0001010102010a01c402ff01b201000103140001020100012801fc01e1010a0100010104000103010001b001ff016401000104060001010f000103010001a202ff017b010001040e00010101020203060402030102010120000101010402000118017701da02ff01fb018a01100100010101025a00010101030200014a01cd03ff01d20170011302000104010119000101010201030104010211000102010402030102010108000104010001a701ff01f801f9012d01000102030004010d0001040100017901ff01ab01000102050001040100017b01fe01c101020101160001030100013801fd01fc01f6012b010001020700010101020103010401031000010301040102010119000101010302000117018101ea03ff01c90140020001035b0002010100010201030100010a018401f403ff01e301770113020001040101140001010203050001050119012f0147015e016b01720179017b0174016c016301530141012f011a01070d0001050100016f01ff01f601ff01960100010305000101010002010c000101010201c701ff018401000104050001040100014f01ff01f8012d01000102050004010d000102010101bf02ff01c50104010301010c0001120127013c0149015a0166016e0171016d01660156013d0126011205000203010114000101010302000112017a01e601ff01fd01ff01fb018301070100010401015c000201030001030200013001ba01ff01fa02ff01e3018001180200010301011000010201040300010301280159018c01b701d701ee01fd0dff01eb01c901a30176014b012b01110102050001040100014902fa01fc01e80116020203000101020002010c0001030100013201f901ff0157010001040400010101030100012801f401ff017e01000104040005010d0001030100014701fe01f801ff01860100010405000103011301300158018b01b901e001f90bff01f901e901ca019c",
        "01660135010b03000203110001030200010c016c01df02ff01f801ff01cf013d020001035e0002010400010101040200016d01f501ff01f602ff01e80183011802000104010110000106014b019601d301fa05ff01fd01f901f601f903ff01f801df01c101a6018d0178016c0162015b01560153014d0143013101120201020001040100014201f401fd01f901ff015c01000103030006010c0001040100018701ff01f8012d01000103050101020100010d01dd01ff01d6010802010300050107000401020001010103010001af01ff01f801ff01440100010403010102011901440163016a01720186019801ab01b701ca01e301fa03ff01fc02f701fb01fe05ff01df01a401580115030001010d000102010101000104016301d802ff01f602ff018d010901000104010160000101060002020100013101c501ff01fb01f802ff01e8018001130200010301010b000104013e019a01e704ff01fb01f901fa01fb01f901fb03ff01d00192015b012f010f0d000201010001040100013a01f301ff01f701ff01b001000103040006010b000201010301cb01ff01e701150100010206010102010001c501ff01fe013f0100010302000601070004010100020101040100013801fe01fa01fd01df01150101010303010a0001120132015b019001c701f103ff02fa01fb02fa01fc03ff01eb01ac014d010a0c00010201030200015201cc02ff01f901f801ff01e90152020001036a000101010501000105018c01fe01ff01f801f902ff01e10175011202000104010107000101010d01590194019b01bc01f701f901fb01fc02fd01fa01fd02ff01db0187013601020400010201040305050401030102030101040100013401ea01ff01f801ff01e1011802020500040102000201080001020100012a01f701ff01d701070100010206010105010001a802ff018d010001040300060103000401040003010103010001b801ff01f701ff01b8030203010103020403050104010301010500011d015901aa01ef02ff02fb02fd01fb01f901fa01f801b20193016e0130010601010700010101030200013901b902ff02fa01fc01ff01bb01220100010501026d0001030200013e01d201ff01fa01fb01f902ff01e10170010d0200010307000205030001ea01ff01fc01fd01fb01fc02ff01b1014d01090300010501040103010202010b00010101050100014d01f001ff01f901fc01f20131010001040200010104000901060001040100016a02ff01c50100080101060100018802ff01d3010405000401020006010200050101040100013201f901fb01f901ff01a60102010401020b0101020103020501020300011c016c01cd02ff01fa02fd01fa01ff01620200010201170107060001010104",
        "0200012a01a301fc01ff02fb01fa01ff01fe017b0101010001040101030002016a00010101040100010e019e01ff01fd01fb01fd01fa02ff01da0169010602000104010202010102020302000108019901ff01fc01fd01fa02ff01b5013c030001040103010205010b00010101040100016401fc01ff02fa01ff015d010001050101020002010300090106000103010001a802ff01b801000103070101060100017401ff01fa01fb012b0100010203000401010008010100060101040100018c01ff02f901ff018f010001050201020008010502020402000104015a01d402ff01fb01fa01ff01850100010401050100010104000101010402000111018701f501ff01fd01fa01fd01fa01ff01e50148010001020103010104000301590002010f00010101040200016a01f701ff01fa01fd01fc01fa02ff01cd0155010407000103014c01c701ff01fc01fb01fc01ff01d5014d0200010201030a01090001020200017101ff01fc01fb01f901ff01870100010502010300020102000701070001010100010b01e002ff01ad01000104070101050100016601ff01f601ff016e01000104020006010100030102000201010001010300020101020103010e01dc01ff01fa01f901ff016d01000105010102000801040203010102010501010100010b017501ed01ff01f901fc01fe0184010f030001010202010102000109016a01df01ff01fe01fa01fd01fc01fa01ff01c5012001000105010202015f0003010e00010101000101010201040100013701d701ff01f902fd01fb01fa02ff01cf0173012f0113011001220148018501cf02ff02fa01ff01fe018a010d010002030c01080001040100010d019f01ff01fb01fc01f901ff018d010001040401020002010200060103000101040001020100013401fd01fa01ff01a501000105070101050100015b01ff01f801ff01c001000102040102000101030001010b00020101040100014201fc03fb01ff016f010001040b010202070101040200012301b301ff02fb01ff01df018b013f010f0400011d016801d402ff01fa01fc01fd02fc01ff019e01090100010504015f000301050001010a00030101050100011201ac01ff01f901fc02fd02fc02ff01fe01e901e601f503ff02fb01fa01ff01e40146020001040e01030001010200010101030100012d01ce01ff01fa01fc01f901ff0195010001040102050105000501090001040100016d01ff01f601ff01a501000105070101050100015401ff01fb01fd01fb01300101010303011300020101040100018801ff01f901fc01fb01ff01790100010401021301010201050200017801fe01fc01f803ff01e401c201af01b101c701f102ff01fb01fc02fd01fb02fe016e010001010103",
        "04010e0003014f000401030001010a00050101040200018e01ff02fc01fd02fe01fc01f901fd03ff01fb01f901fb01fe01fb01ff01d201210100010501020f010100040101040200015e01f001ff01f901fd01f901ff01a80100010301020401050002020100050108000103010001a301ff01f601ff01b001000104070101040100015301ff01fb01f901ff018901000104040101000201020004010900020101020103010801cb01ff01fa01fc01fa01ff017b0100010101031401010301040100015501fa01fc01fa01f901fc06ff01fb01fc02fe01fd01fa01ff01f4014f010001040102040106000101080004014c000401050001010b00050102030100017501fe01fd01fc03fe02fd03fc03fd01fb01ff01cd011601000105110102000101020301000118019d01ff01fe01fa01fc01f901ff019e010201030102050102000101010303000103010204010900010301d101ff01f801ff01b701000103070101050100015a01ff01fb01fc01fe01e601130202050101000106010e0100010302010c0001030100012401e801fe01fb01fd01fa01ff01990109010001041401010201060100015e01fe02fc01fd01fc03fa01fb01fd04fe01fa01ff01e9013f010001050501050001010a0004014c0004010f000801010201040100014e01f502fc09fe01fb01ff01df011a0100010511010200010101040200015d01e501ff01fa01fc02fb01ff0183010001030102050101000102010302000101012b012f010f01020201090001020100011e01f301ff01fa01ff01c50100080101050100016601ff01fb01fe01fa01ff01850100010505010102010101210130010001030102050002010500010101040100013b01f801fb01fc01fd01fa01ff01c6011e010001040102140101050100019b01ff01fa0afe01fa01ff01cc0124010001050201140004014c00030110000a0101060100015701ff01fa08fe01fd01fc01f5013301000104130101040200012d01b002ff01f901fd01fa01fe01ff0174010001040102040101020104010202000114015e0178014601110401090001030100014301ff02fb01ff01d70106010001020200040101050100017c01ff01fa01fe02fd01f2012101010103050101030100014e016a02000103020006010200030101060100016701ff01f901fc01fd01f901ff01e3015102000104130101060101015a01ff01fb09fe01f901ff01ca0112010001050301050001010d00060141000101010202030304020303020101100003010200060101060100017e01ff01fb07fe01fb01ff017301000105010101000d010200010101040200010e017801f501ff01fa01fc01fd01f901ff01f2015401000104010203010103010503000135019401a5015f",
        "011002000401090001040100016d01ff01f901fc01ff01e70115010001020400020101040100019401ff01fb02fe01fb01ff01af01000105060101040100017f01ad010d0100010501020b01010201050100018301ff01f901fc01fd01fa02ff01970113010001020103040008010100030101050100010101b101ff01fb08fe01f901ff01d9011a010001040401050001010c0006010300040137000102010401030d000204010301011200060101020104010001b401ff01fb04fe01fd01fb01ff01d00105010301020d01020001010103010101000109016f01dc02ff01fa01fd01fc01f901ff01d50131010001050301010301040200010c015b01c401d4016901090200010301010300020108000104010001a001ff01fa02fd01fa012f01000103050001010104010001ab01ff01fb03fe01fb01ff01670100010606010104010001a601df013a020001040b01010201040100018901ff01f901fc01fd02fb01ff01de0157020001030102020006010400010101030100011f01ba01ff01fc03fe01fd04fe01fa01ff01ce011d010001040601020003010d0002010102010303040102050001020204010201012e0001010104010204000114012c014101550263015f014f013c012d011a0105040001020104010301010e00070101030100011d01ef01fd01fc03fe01fd01fa01ff0165010001040d0101000102010402000104015a01d202ff01fa01fd01fe01fb01fe01ff01a9011201000105010101020104010202000122017c01e101ff01a601110200010403010300020107000201010201cc01ff01fc01fd01fa01ff01510100010405000101020201c601ff01fc03fe01fd01fb01f9014601000106050101020103010001bd01ff018a01120100010101040102030101000501010201040100018101ff01fc01fb02fd01fa02ff01bb013c020002030101080001030200015601e701ff01fb03fe01fc01ff03fe01fa01ff01dc011a010001040701010004010b00010101030105010306000103010a010b0106060002032b000103030001240169019e01ca01ea01fc07ff01fb01ef01d501ac017a01450115040001040102070101000b01010001040100018301ff01f901fd01fe01fd01fc01fe01f2011b0100010201000101020008010103010202000107016001cd02ff01fa01fb02fd01fa01ff01f70170020001040102010503000139019d01ea01ff01ef01570200010501020401040001010500020101020100011901ee01ff02fd01f901ff017301000105050001020100011001df01ff01fd04fe01fb01fd01f40146010001050102040101030102010e01d001ff01da015e01020200010501030801010201040100017602ff01fb02fd02fb01ff01fe019e012d",
        "0300010401030102020101020103010201000113019e02ff01fa01fd01fe01fd01fc01ff01f402fd01fb01ff01ef012d010001040201010004010300030109000203040001120135015f018401a301bf01d201df01e001da01ca01b901980168013101060200020227000102010101000113016d01ba01f504ff01fe01fb01fa01f903fa02fb01fd04ff01e801b80177013901040200010301041101010001020101011c01f101fe01fc01fe01fd01fa01ff01c0010001010500020102000102020403000127017e01d502ff01fa01fb02fd01fa01fd01ff01c8013301000203010402000104014f01b701fd02ff01bf01200100010501020b010500020101030100013801fe01fc02fd01fa01ff019b01000104050001030100012d01f807fe01fb01ff01f7015f0100010101020200020101040100012401e302ff01c90164010d0200010201050104010304010100010101040100014701e301ff01fc03fe01fb01fd01ff01f801ad014b01080800015201dc01ff01fa01fc02fe01fc01fe01ff01a001a601ff01f901fc01f30141010001050301010004010c00010101040300010a013e017c01b801e401fb0cff01fe01d80197013a020001032500010201000101016b01e303ff02fa01fc01fd02fe02fd01fc01fa01fb0aff01fd01cf0179012502000102010401020c0104000103010001ab01ff01fa01fe01fd01f901ff019001000104060001010104010303000111015101aa01f502ff01fa01fb02fd01fc01fa01ff01f9017d01040100010601050200010d016601ce02ff01f901ff01a90109010001050d010400030101050100015d01ff01fa02fd01fa01ff01c2010001020101040001040100015101ff01fb06fe01fd01fc01fe01ff01940106010001030100030101050100013e01fa01f702ff01db017b0126040001030201040001040100012201e401fd01fc04fe01fb01fe02ff01d8018d0148011d020b011e015201b502ff01f903fe01fc01ff01f80169011101e701fe01f801fc014d0100010401000b010700010201040300013d019501e006ff01fd01f901f701f904fc01fb02fa01fe03ff01af012801000103230001020100011701b802ff01f901fb01fd06fe02fb03ff01f301db01be01b201af01ba01ce01e001f504ff01f101a50144030001040c010200010101040101015f01ff01fb01fe01fd01f901ff016b01000105010108000114014f019d01e503ff01f901fb03fd01fa02ff01c5013701000104010602000114017501da02ff01fb01f701ff01a3010001010104020102020a01030002010100010101050100018b01ff01f902fe01fc01ff01e7011001000102040001050100017601ff01fa06fe02fd01fc01fa01ff01c4011c010001050401",
        "01050100017601ff01f701fa02ff01f601be017a014c0124010001020101050001060100015701ff01fb05fe01fd01fa01fb03ff01f002df01f202ff02fb01fd02fe01fc01fe01f001450100015b01ff01f701ff01760100010502000b0105000101010302000113017001da03ff01e301cf01bf01bb01bd01ce01e903ff01fe01fc06fe01fc01fa01fd01ff01f1016001000103210001010100011601d201ff01f901fc08fe01fb02ff01db01900146011e010704000101010c01270150018001b201e003ff01be015a0106020001030a010100020101030100012c01f901fe02fd01fa01ff015a010001040401010001030126015601a501e703ff01fb01fa04fd01fb01fc01ff01ef017101040100010502000125018201e202ff01f901fb01fa01ff01b701030102010303010100010301020a010200010103000103010001b401ff01fb02fe02fd01fe013801000104030001010104010001a501ff01fa04fe01fc02fa01fc02fd01f901ff01d8012c01000104030101020105010001ab01ff01fa01fc01fa04ff01f3013a010001040101040001010104010101c201ff01fb05fe01fc01fa01f701f501f704ff02fb01fd03fe02fd01f7013e0100010101a701fe01ff01ab0100010404000601010302010500010102000128019401e401e501b1017901460124010f0103040001140139017201bd02ff01fb08fe01fa02ff016f010001031f0001010102010601c301ff01f908fe01fd01fa01ff01dd015801090400040301010500010f0148019801ea02ff01cf0165010401000102010306010300020101020100011301e601ff01fc01fd01fa01ff015b010001040301010201030109019303ff01fb01fa01fc05fe01f902ff01a401230400013e01a501f502ff01fa01fb01fd01fb01fd01e101140101010301010102010001070119010001030b0101000101020001010100010201d101ff01fb03fe01f901ff01670100010403000201010401d301ff01fc04fe04ff01fa01fc01fd01f901ff01ee01470100010503010202011001da01fe01fc01fe01fd01fb02f901ff01de0115010201030400010101040100014201ff01fc04fe01fb05ff02fc01fb01fd05fe01fd01fb01ff015601000103011101e601ff01d90111010201010600030101040200020105000121017c01a801800134010306000102020301010400013801c501ff01fa08fe01fc01fb01ff0152010001031e0001030100016d01ff01f909fe01fa01ff01b00116020001050104010301020501010201030104010501030300011d017601db02ff01c9014e02000102020403010300020101020100010b01dc01ff01fc01fd01fa01ff0169010001040100030101020101010001b701fb01f906fe02fc01ff",
        "01d6014d020001050111016a01c503ff01fa01fc02fe01fd01fb01ff015d0100010501010202010301010141011601010102020102020801020001020100011801ed01ff01fc03fe01f901ff01a001000103030001020100012201f501fe01fd02fe01fc01ff01c10180019f01e901ff01fd01fb01fd01fa01ff01f8014901000105030101040100014401ff01fb05fe01fa01ff01b101000104010103000201020201c601ff01fb02fe01fc01ff01f901b6028101c201ff01fc01fd06fe01fb01ff017f010001080100015101fe01fb013e0100010407000101010301020100012201060501010b01310153013704000104010501040103020204010103020501030100010601a501ff01fb08fe01fb01fe01e5011202011c000201010601d501fe01fc08fe01fb01ff01a50200010501020e010102020402000110018801fc02ff01af01310300010301010400020101020100010c01de01ff01fc01fd01f901ff0189010001040200030101060101017c01ff01f905fe01fb02ff0190010d010001040105010301be02ff01fd01fb01fd04fe01fc01ff01db010802020201010301040101011d017b010001040102020101020801020001040100013f01ff01fc01fd03fe01fb01ff01d7010501000101020001040100015801ff01fa03fe01fa01ff014902000118018701fd01ff01fa01fd01fa01fe01f001310100010403010104010001a401ff01fb05fe01fa01ff0172010001040400010101050100015a01ff01fc01fe01fc01ff01a5012b040001c201ff01fc05fe01fb01ff01c801020203010001a801ff01890100010501010600010101040200017301d101080100010202010102020f020001020105010301020a010302010101050101010201b701ff01fb08fe01f901ff0170010001041c0001020100012c01fc09fe01fc01fe01cf01080102010402001101010201050200014d01e901fb01ff01fb01c101a4016d010001040500010101020100011801ec01ff01fd01fe01fa01ff01bb01000102020003010104010001b401ff01fb03fe01fd01fb01ff01d70146020002040100016101ff01f801fb07fe01fa01ff019e0100010403010202010601000189018a0100010501020701050001040100017b01ff01f901fd05fe01fc012e01000102020001030100019e01ff01fa03fe01fb01ff0149010401070200014201db01ff01fa01fe01fb01ff01e5012701000103020101030101011a01eb02fd04fe01fd01fb01fa013b01000103040001020100011101e701ff01fa01ff01780200010301060105011901e401fe01fd05fe02fc013a010001050100012401f701cf01080103010203010300010201050100011b01b301ff01fa0128010001030301020002031301",
        "01030101011301df01fd01fc07fe01fa01fe01c502021c0001030100014601ff01fc08fe01fc01ff01470100010501010700080101000501010201060100013c01f401f901fd03ff014c010001050400010101040100013602fd02fe01fd01ff01f00117010001020200010101060100014202fc03fe01fc01fd01ff01a40110010001030302010c01df01fe01fc08fe01fa01ff01a601000104050101040101011b01fa0170010001030104050106000103010101cb01fd01f901fd04fe01fa01ff016a01010104010001010100010801dc01ff01fc03fe01fb01ff015501000104010201050100011701c401ff01fb01fe01f901ff01cf010b01030102020101050100017f01ff01fb05fe01fc01ff01d9010c01030101030001010103010001aa02ff01b60100020401010104010001a401ff01fb05fe01fb01ff01b50100010301050100017b01ff0137010001040401020001040200014f01e201ff01f601ff016e010001051b0101050100016a01ff01fa07fe01fc01ff01ee0119010001021b0001030100013c01ff01fd07fe01fc01ff01d801040201080007010300060101070100016e01ff01f901fa01f801fb01f401460100010401010200010101050100017601fc01fa03fe01fb01ff0168010001040100010101050100012a01e301fe01fc02fe01fb01ff01fe017602000103020001050100016d01ff01fa09fe02fd01f4012c01000103050101040100019801ff018701020100010501020401040001040100014f03ff01fb04fe01fb01ff01ae01000102010001020100013603fd03fe01f901ff018a01000105020101050100011301da01ff01fb01fd01f801ff019201000103020001020101011501ec01fe01fd05fe01fa01ff019001000104040001040101016d01fe01f8013001010103010001040100015401ff01fb06fe01fc01ff015101010105020101dd01a40100010405010103010101000114019b02ff01fa01fb01ff01ca0102010312010200070101030101011801ef01ff01fd06fe01fc01ff01f60127010001021b0001010100011401ec01ff01fd06fe01fa01ff019d010001030900020102000201050005010202010d01e501ff01fc01fd01fb01fe01f6015e0200010201010202010701ca01ff01fa01fc02fe01f901ff01e3010e010101030200014601e601ff01fb01fd01fe01fa01ff01e30146010001030102020001010102010d01df01fe01fc06fe01fb02fa01fb01fa01ff01c6010301040102040101030101012e01f701ff01bf01320200010501020101040001020100013601ec01d301c001ea01ff01fd03fe01fd01ff01ec01170100010101040100018201ff01f904fe01fb01ff01cc0102040101050100013201f203fc01fb01fc",
        "013701000103020001040100018801ff01fa05fe01fd01fb01fd014501000103030001020100013701ff01a70100010301000202011701e501fd01fc05fe01fc01ff01e2010d010101050100013e01e5011202020301010201040200015c01dd01ff01fb01fc02fe01fc01ff0153010001050f01040008010102010001c501ff01fc06fe01fd01ff01f2011e010001021c000102010001ac01ff01fa06fe01fa01ff017d0100010404000101020002010100010103000101080003010102010001c001ff01fb02fe01fd01fe01ff019301090100010402010103012701a202ff01fb01fa01ff01f7015d0105010601000107018101fd01ff01fb02fd01f901ff01ce011f010001050201020001040100016e01ff01fb05fe01fc01fd04ff01fb01fa01ff0188010001050101020002010102010001c601fd01ff01f70189011702000104010102000201011b0191014a01040100011c01cd01ff01fc03fe01fa01ff0163010001050101010701d701ff01fc04fe02fd01fa012a01010102030101060100016e01ff01fa01fd01fb01ff01bd01010102020001030101012701f807fe01fc01ff01dd010d01020101020001010100011001ef014a01010104010001030100019c01ff01f906fe01fa01ff019a0100020401000195016301000104030101050200013b01be02ff01fa04fe01fc01fe01dd010f010101030e01040008010104010001a801ff01fb06fe01fc01ff01de0108010001011c0001030100013f01ff01fb06fe01fa01ff017b010001050301050003010e0001010103010101d401ff01fc03fe01fc01fb01ff01cd01320100010101020300015b01ed02ff01e6013f0300013701ce01ff01fc01fb01fd01fc01fb01ff01af01110100010401000501010a01db01fe01fc04fe01fb02ff01b7016c016a01c001ff01fb01fa01ff017402000103030001040100018a01ff01f601fe01ff01e60179010b020001040301012001050100010101050100013501fa01fd03fe01fb01ff01c4010001030100014701ff01fb01fd05fe01f901ff018401000104030101020103010801d801fe01fb01fd01fb01ff013d0100010302000102010001c001ff01fb06fe01fa01ff0189010001030400010301a40117010002020101012b01f901fc01fd06fe01fa01ff016101010105010001120188020302010104010101000113018c01fc01ff01fa01fc06fe01fb01ff01ae010002030d010400080101040100019b01ff01fa06fe01fa01fe01ac010001031e000103010001a301ff01fa05fe01fa01ff019b010001050401040004010a0001010102010301050100014501fd01fc05fe01fd01f901ff01f40172010201000104010201040100012e01ec01db01270200010b017d01f6",
        "01ff01f901fc01fd01fb01fc01ff0186020001030200030101040100016701ff01fb02fe02fd01fa01ff01dc014b0400019c01ff01fa01fb01ff018f010c02000102010001030100015a01ff01fa01fc01fa02ff01d20162010a010001020103010102000104010201010104010001b201ff01fa02fe01fd01fc01fe01470100010601bb01ff01fa01fd04fe01fd01fb01fc01f8012301000103030101050100016901ff01fb01fd01f901ff01a401000103020001040100017901ff01fa06fe01fd01fc01f50124010101020400014b0107010001010103010001a501ff01fa06fe02fd01fc01330100010501000133012a01000203010401000103016401dd01ff01fd01fb01fe01fd01fb01fc01fb01fd02fe01fd01fa01ff0198020001050d0103000301020003010104010001a201ff01fa06fe01fb01ff0155010001031e000202011301e101ff01fc04fe01fc01ff01d10103050104000401060002010600013b01e202fc06fe01fd01fa01fe01ff01c3012f0200010401060100013201230200013b01d201ff01fe01fc02fe01fb01fd01ff016201000203050101020101010701d801fe02fb01fa02fd01ff01ba011401000104010501060101010701d601ff02fb01ff01d501560104020001020100013b01ff01fc02fd01fc01fa02ff01d7015a020001040202030101050101015b01ff01fa03fe01f901fe01aa0100014501ff01fc01fd05fe01fd01fb01ff01a9011a0202030101020101010e01e401ff01fd01fc01fe01f3011e01000101010001030100013f01ff01fd07fe01fb01ff01ad010001030400010b0102010101040100013401fa01fc07fe01fc01ff01e9011601000102010101120100010201040200014101c702ff01f901fd01fe01fb04ff01fa04fd01fa01ff01aa011201000103010401020c0101000101040003010103010001ba01ff01fb05fe01fc01fe01d901080101200001030100014101fd01fc01fd05fe01fa012b01010103030105000401050003010103011d0146017301b604ff01fa01fb01fd05fe01fc01f901ff01f3017b010601000103010402000109017d01f801ff01fa01fd02fe01fc01ff01f9015d01000104070101050100014f01ff01f903ff01fd01f701ba010b01000105030101060100018101ff01fa01fe01fa02ff01d30155010101040100012b01fb01fe01fc03fd01fb01fa02ff01b7012c01000104040101030100012701f601fe01fd02fe01fb01ff01540100011001d401fe01fb05fe01fb01ff017a02000102030102000103010001a601ff01fb01fe01f901ff016401000104010001010100011701ee01ff01fd07fe01fb01ff014701000103020004010103010001b701ff01fb07fe01fc01ff01d9010901000102",
        "0101010001050200012801a102ff01fa01fb01fd01fa01fe01ff01ef017e014301b701ff01fb01fc03fd01fa01ff01da015103000204010301020201020006010400020101020100010f01e401ff01fc05fe01fa01ff015901000103210001040100016801ff01fb01fd03fe01fa01ff01890100010403010f00020101020113012d01490165018a01b601dc01fc03ff01fa01fd03fe01fd01fe01fa01fe01ff01c901400300013901c901ff01fd01fc03fe01fb01ff01f2014a010001050101020005010103010001b701fc01ff01fb01ab0160013301220105010001030200020101050102017101ff01fa02fe02fa01fe013c010001040100012901fa01fe01fc05fd01fb01fa01ff01f3015f010001030102020101020100010c01dc01ff01fc01fe01fb01ff01d5010601030100016501ff01fb04fe01fb01ff01990100010401020301030001050101017201ff01fa01fe01fa01fe01a6010001030300010201cd01ff01fc07fe01fb01ff01d10107010201010200020101040100014801ff01fb08fe01fc01ff01cd010201000102010302000111017d01f101ff01fb01fa02fd01fa01ff01fb019901200300018301ff02fc02fe01fd01fa02ff01b501440104090005010400020101040101014801ff01fc05fe01fa01ff01b601000102230001040100016901ff01fb01fd02fe01fc01fd01ee011e01010103010119000108012e016701b301f602ff01fa02fd03fe01fd01fa02ff0193011e017d01fb01ff01fa01fd03fe01fb01ff01ee013a0100010501010200050101030100013301f701ff01c5013405000102030002010104010001af01ff01fb02fe01fa01ff01890100010301020100012f02fd01fc01fd01fe05fd01fa02ff018001000104010202010102010101c501ff01fa01fd01f901ff017a010001060101011401ea01ff01fd02fe01fc01fe01e0010e02020500020101040100014d01ff01fc01fe01fc01ff01db01070100010101000102010001b201ff01fb08fe01fb01ff016b01000103020002010102010101c201ff01fa08fe01fb01ff01c601000101010201000108016e01df02ff01fa03fd01fc01ff01b601350200020401030100015f02fc01fd03fe01fc01fb02ff01d3018701470122010d0106010c010f01080102010101000601010002010103010001ac01ff01fb04fe01fb01ff01df011801010102240001040100017301ff02fc02fd01fa01ff01aa01000105010113000101010201030104010501030400012a018f01f001ff01fb01fa05fe01fb01fd01ff01ef02ff01fb04fe01fb01ff01ec013b0100010503010100050101040100019501ff01980106010002040103010201010200030101060100014b01fd01fc02fe01fd01fe01f8",
        "0127010102030100013801ff01fc01fd03fe01fd01fc02fe01fd01fc01fa01ff01890100010502010103010001be01ff01fa01fd01fc01ff013c010001040103010001b101ff01fb02fe01fa01ff0181010001040600020101030100013303fe01fd01ff01f9012501000102010001030100019e01ff01fa08fe01fc01fe01e3010f040101040100014901ff01fb09fe01fb01ff01cc010101030101014701d802ff01f901fc02fe01fc01fb01fd01810200010401030201010201060100016101ff01fc05fe01fa01fc03ff01fd01f401d2019b0159011a010302010100070101030101012b01f901fd04fe01fc01fe01f0013201000103260001040100016c02ff01fa02fd01fa01ff015e010001041700020101020103010501030200012701ad02ff01fb01fd04fe01fc01fa01ff01fb01fd04fe01fb01ff01ea013601000105090101020101010b01f3019501000101010407000101010201060100011901e401fe01fc02fe01fb01ff01c70201010001030100014101ff01fb01fd04fe01ff01fb01fe02fd01fc01f901ff017a010001050201010301cc01ff01fb01fc01ff01e601110100010201050101018201ff01fa02fe01fd01ff013b010101030700010101030100012401f801ff01fc01fd01fb01ff014b01000103010001040100019601ff01fa05fe01fd03fe01fa01ff01720100010402010102010101c301ff01fa03fe02fd04fe01fc01ff01d8010701020101013602f901fa01fd03fe01fb01ff01740100020404010102010501060100018801ff01fb01fe03fd02fa03ff01d8018b013b010a02000301010007010104010001a901ff01fb03fe01fc01fe01fc014501000103280001030100014f01eb01ff01f901fd02fc01f1012a0100010315000701010301050200014201bc01ff01fe01fc04fe01fd01fc05fe01fb01ff01df012d0100010504010200040101040100016701ad0100010401030700010301050200012b01d001ff01fc03fe01fa01ff018601000104010001030100014f01ff01fa01fd03fe01fc01e501ff01fb03fd01fc01fa01ff0158010001060100011101e301ff01fc01fb01ff01c201000102010101050100015f01ff01fb01fe01fd01ff01ef011601000101080001030100012101f501ff01fc01fd01f901ff017501000104010001040100019401ff01fa03fe01fc01ff04fe01fc01fe01e1010f020201040100014101fe01fc04fd02ff04fe01fc01ff01e60113010001050100015f01ff01fb03fe01fd01ff01df01090203030101020104020001040141019701fe02fd01fc01f901fd02ff01de018d013e01070300020202010200060101040100014d01ff01fc03fe01fc01fe01fb0156010001042a0001040100012701cc01ff",
        "01fa01fc01fb01ff01d4010f01010102030001011100020101000201030002020200017701fb01ff01fd09fe01fc01ff01e401260100010503010500030101020107018d0112010101030101040001020104010102000110017301f001ff01fc04fe01fc01ff014f01000103010001040100016301ff01fa02fd01fb01ff0186011201a901ff01f902fd01fe02fc01f6013a01000102013302fc01fd01fa01ff01a601000104010101040100014c01ff01fc01fe01fc01ff01dd010801000101080001030100012501f901ff01fc01fd01fa01ff019c01000104010101040100019e01ff01fb01fe01fc01ff01e8016801fa02fd02fe01fa01ff0175010001050103010001b501ff01fa02fd02fc01f301d701fe01fc01fe01fd01fc01fd01fa012b01000204010001c401ff01fb02fe01fb01ff019c0100010403010104010101000108016601ce02ff01fe01fd01fa02ff01fd01b50152010c02000101010501030c010202011101e101fe01fc02fe01fb01ff01f7014c010001042c0001040100010d019f02ff02fa01ff01b3010101030102020112000201010004010300010401030100012f01dc01fe01fc07fe01fd01fe01da012201000105030003010100040101030100012e013701000103020101000101010304000138018a01de02ff01fb04fe01fd01ff01fb012b01000102010001040100017201ff01f903fd01fe01310100010101a901ff01f903fe01fb01ff01e601250100017c01ff01f901fd01f901ff019801000105010101040100014301ff01fc01fe01fc01ff01d901050100010101000201050001030100013601ff03fd01fa01ff01c1010002020103010001b101ff01fb01fe01fa01ff01bd0100018001ff01fb02fe01fc01fe01e3011001020100013402fc03fd01f901ff0185016c01ff01fa01fe02fd01fa01ff01460100010401050100015801ff01fa02fe01fa01ff01670101010501010102010301000103015901cf02ff01fb01f901fa02ff01f0019b013403000105010401020d0101020104010001a601ff01fb02fe01fa01ff01e8013e010001042e0001030200015d01ec01ff01f901f801ff019901000104010210000101020007010200010102030100015101e702fd07fe01fc01fe01d60128010001050200090101020101011a01030401010403000131017501c703ff01f601f901fc04fe01fc01ff01ea011301000102010101040100018401ff01f901fd01fc01ff01ea011201010103010501ac01ff01f902fe01fd01fa01ff01c7012901e001ff01fc01fd01fa01ff019501000105010101040100014301ff01fc01fe01fd01ff01e1010b0100010101000201050001040100015301ff01fb02fe01fc01ff01e3010d0100010301010103",
        "01cc01ff01fc01fe01f901ff01700102010701ce01ff01fb02fd01fa01ff017c020001a201ff01f902fd01fa01ff01b40103012901f801fe01fd01fe01fd01f901ff016e0100010501020100011201e901ff01fc01fe01fb01ff01510100010501040200014801c602ff01f901fa01f902ff01e301820120020001020103110101050100018001ff01fa01fe01fd01fa01ff01d20128010001043000010101030100012501bc01ff01fe01f601ff01930100010301010800010106000c01010401000101018e02ff01fd09fe01fd01ff01f101500100010401020a01010201000301010401010100010a016401c701fe02ff01f901f501fd03ff01fd03fe01fb01ff01d30103030101040100019c01ff01f901fd01fa01ff01c80100010201030101010301b601ff01fb01fe01fd01fe01fd01ff01ed01ff03fe01fa01ff019c01000105010101040100015201ff01fb01fe01fd01ff01f5012001000103080001040101017b01ff01fa04fe01fc012c010001050100011701eb01ff03fd01f901300200014001fd01fc02fd01fc01fd01f10119012b01f901fc02fd01fb01fd01e201160100010501d401ff01fc02fe01fa01ff01a00100010401010103010001b201ff01fa01fe01fa01ff0167010301020100012701ab02ff03fa02ff01df01720113020001030102030008010103060101060100017001ff01fa01fe02fc01ff01ab0110010001033300010401000101017401f201ff01f701ff018d0100010201010700010107000a0101050100011601b501ff01fb01fd0bfe01fb01ff01fe016b0100010301020c01020301000104016301d502ff01fe01f701fa02ff01f401ba016301c301ff01fb01fe01fd01fa01ff01bf0100010202010103010001b401ff01fa01fd01f901ff01a001000104010001030101011301dc01fe01fc03fe01fd01ff01fd03fe01fb01ff01bc01000102010101050100016d01ff01fa02fe01fb01ff015e01000104020106000102010001ae01ff01fb03fe01fc01ff0151010001070100013603fd01fb01ff01dc010b01000104010001b301ff01fa02fd01fa01ff018e019901ff01fa02fd01fa01ff015b01000107010001b001ff01fb02fe01fb01ff01cd030101050100017401ff01f901fe01fa01ff01a001000111018501f001ff04fb01ff01f3018a0113020001030102050005010103010503000301010201050100015e01ff01fb01fd01fa02ff017c020001033500010301020100012b01b403ff01900100010101020f00020102000301010201040100013401d801ff01f906fe03fc04fe01fd01fb01fc01ff018c0100010201030901010201040200014901c502ff01f901fa01fb02ff01bd016801230200015501ff01fa02fd01fa01ff",
        "01b2010001040301010001ca01ff01fb01fd01f901ff017601000104020001040100014101fe01fb01fd03fe01fd04fe01fc01ff01e601100100010201050100019501ff01fa02fe01fa01ff0193010001040301040001010100011201e601ff01fd03fe01fa01ff017b010001090100016501ff01f901fd01fa01ff01b60100010301040100014701ff01fc01fe03fd01fb01fa02fd01fe01fb01ff01bc0102010401050100019001ff01f902fe01fd01ff01f2011a0100010201030100013001fb01fd01fe01fd01ff01dc016201d901ff01fe01fa01fd01fa02ff01a501280200010501020800010101030105010202000109012e011d01030101010201040100016202fc02fb01ff01de014f0100010201013600020101050200014c01ce02ff01a10105010001030d0003010300010102030100016501f501ff01f905fe01fd01fa03ff01fc01fd04fe01fd01fa01ff01a9010401010103070101020200013801b602ff01fa01fb01fc01fd01ff01aa013803000204011801ef01ff01fc01fd01fa01ff01ac01000104010101020100010901dd01ff01fb01fd01fa01ff015301000103030001040100018301ff01fa08fe01fd01fc01fe0139010001040102010001c501ff01fb02fe01fd01fe013f010001030301040001040100016901ff01fa04fe01fa01fe01ac01000107010001a001ff01fa01fd01f901ff01860100010501020101010701d701ff01fc03fe01ff03fe01fd01fc01f9012d0100010301050100016901ff01f902fe01fd01fb01ff01460100010301000101010201c901ff01fc01fe01fd01fe02ff01fa01fd01fe01fa01ff01d8014b020001040102040104000101010301010300012e017d0182013601070102010301020100017e01ff01fc01f902ff01a001140100010438000301020301000108017901e801ff01b90112010001040d0002010300010401000101019302ff01fb01fd04fe01fb02ff01d80150018d01ff01fb01fd05fe01fa01ff01ab01060202050101020100011c019501fb01ff02fc01fe01fd01fe01f90162020001020104010201010100010301d301ff01fb01fd01fb01ff01a901000104010101020100011a01ef01ff01fc01fd01fc01ff013801000102030001010103010501cf01ff01fb08fe01f901ff0176010001070100012001f301fe01fd01fe01fc01ff01d10102050104000101010301cc01ff01fb04fe01fb01ff01d201020101010501d201ff01fb01fd01fa01ff015901000104010101050100018101ff01fa07fe01fb01ff019501000104010101040100015201ff01fb01fd01fe01fd01f901ff017e01010104010001040100018301ff01f903fd01fb01fc02fe01fb01ff01ac0111010001040103010106000101",
        "020303000125017001d001e10176010b01000101010501000101019701ff02f901ff01ec0165020001033900050101030200011e019301ff01e701330100010301010b00040101050100011401b301ff01fa01fd04fe01fd01fb01ff01f80184010d0200017b01ff01fd01fc05fe01f901ff01ad0302030101030100013f01f101ff01fd01fa03fe01fd01f9015101000104010304000101010001c901ff01fa01fd01fb01ff01a801000103010101030100013103fd01fc01ff01f6012101000102040001030100014101fe01fb08fe01fb01ff01c0010001050100017001ff01fa02fe01fa01ff0188010001050501020001030100014401fe01fb04fe02fd01f3014101020100012801f801fe01fd01fc02fd013101000103010101040100012e01fa07fe02fd01ea011701020103010101040100014a01ff01fb03fe01fa01ff01b501000102010001040100013d01fe01fc01fd02fe02fd01fe01fc01ff01a902000105030104000102010303000116016701b701fe01ff01a8011a0200010401060100011a01b501ff01f701fe01ff01b80123010001030101360002010200050101000101010402000128019a01e70164020001010c00010201040100013b01d901ff01fa05fe01fb02ff01b70131020002040100015c01f701ff01fb04fe01fd01f901ff01a801020103010202010202011301cc01fc01fa03fe02fd01f9012c020303000301010001cb01ff01fb01fe01fb01ff01ac01000103010001040100014801ff01fb01fd01fb01ff01e3010e0100010205000103010001a201ff01fb07fe02fd01f9012f0100010501ca01ff01fc01fe01fd01fb01ff014b0100010405010200020201bc01ff01fa03fe01fd01fb01fe014f010001070100016501ff01f901fd01fc01ff01ea01160100010202010102010301cb01ff01fb05fe01fb01ff017101000104020101040100014301ff01fb03fe01fd01ff01ed0115010002020101010801da01ff01fb02fe02fd01fb01fe01da010b01010103040101000101010301010200010f015701a701e602ff01ce01400200010402030100014701e001ff01f501ff01ef016c020001040101380002010100050103000102010302000129019b017601110c00010301020100016501f801ff01fa04fe01fd01fa01ff01f2016a020001050102020101050100014401f201ff01fb03fe02fd01f801ff0198010001050102020101040100013001fa01fc01fd03fe01fb01ff01ab010001020300010101020100010301d401ff01fc01fe01fb01ff01b701000102010001040100016401ff01fa01fd01fb01ff01d70105010001020101040001020101012101f502fd06fe01fd01fa01ff014e0100014001ff01fd02fe01fc01fe01f40122",
        "010001030501010001030101014801ff01fb04fe01f901ff017a010001060104010001a601ff01fa01fd01fc01ff01d8010601000102020101050100018701ff01fa04fe01fc01fe01de010b0202020101040100014101ff01fc04fe01fb01ff015d01010105010101040100019c01ff01fa04fe01f901ff016601000105040102030300012f018c01e103ff01fd0186010701000104010201040200017301fd01ff01fa01ff01bb0126010001020103020138000201010006010200020101030104020001340155012301030101030003010200010501000103019301ff01fd01fc04fe01fc01fd01ff01be012a01000203050101060100014401f601ff01fb01fd02fe02fd01f901ff017401000105030101050100018101ff01fb03fe02fd01f801250100010201000102010101020100010b01df01ff01fc01fe01fc01ff01cc030001040100018701ff01fb01fd01fb01ff01d70105010001020301030001030100019e01ff01f906fe01fd01fc01fe013a0100015501ff01fb02fe01fc01ff01e501120100010206010103010001b801ff01fb03fe01fb01ff01b00100010401020100010501d501ff01fb01fd01fb01ff01c101000102030101040100014801ff01fc04fe01fb01ff017301000105030101040100014501ff01fb04fe01fb01ff01b201000103010101050100015c01ff01fb03fe01fd01fe01fc012b01010102010101020104010302000114016101bc01fb02ff01f901ff01f0015502000103010101040100011b01b101ff01f801ff01f801720200010401010600010138000b01010301040200011b01130102070101050100012201bd01ff01fa01fc03fe01fd01f901ff01fc017c010201000105080101050100014601f401fe01fb04fd01fc01fa01fc015301000104020101020103010901d801fe01fc03fe01fa01ff0185010101070201010301060103011701ec01ff01fc01fd01fc01ff01e3010d010001010102010001b001ff01fb01fe01fb01ff01df010a01000102060101030101012c01f802fd05fe01fc01fe01f9012d0100014801ff01fb02fe01fb01ff01d90108010001010200030101040100014701fc01fd03fe01fc01fd01e30117010102020100012601f801fe01fc01fd01fb01ff01b601000103030101020100011a01ee01ff01fd02fe01fc01fe01e3011001010102030101040100015701ff01fb04fe01fd01fe01f401200100010301020100012201f501ff01fd04fe01fd012e01020106010401010200012c018f01e602ff01fe01fa01f901ff01da013101000104010102020100014701e201ff01f501ff01cf0137010001010102080001013b000a010103010101000101020202030104020501040100015101e901ff01fa04fe",
        "01fd01fa01ff01d7013f0100010101030100090101050100014501f501fd01fb01fd03fe02fc01f8013d01000104020101040100014c01ff01fa03fe01fc01fe01df0700012101f701ff02fd01fc01fe01f90127010001030100010b01df01ff01fd01fe01fc01ff01ea011401000102010006010103010001a601ff01fa05fe01fc01ff01f101230100013b01ff01fc02fe01fb01ff01d101020400020101030102011101df01ff01fc03fe01fb01ff014a01000103010001040101015901ff01fa01fd01fe01fb01ff01b4010001030501010201cc01ff01fb02fe01fa01ff017701000105040101050100017501ff01fa05fe01fa01ff0173010001040100020101ca01ff01fb03fe01fa01ff019403000104015101b601f902ff02fa01fd01fb01fe01dc011a01000104010101050200017b01fd01ff01f501ff01a3010a01000104040004013f000901010201030106010501020700017a02ff01fa04fe01fc01fd01ff01a70112010001040400090101060100014c03fc04fe01fb01ff01e301180100010302010104010001a901ff01fa03fe01fd01ff019f01a701ca01cb01b8018b0138012e01fc01ff01fd02fe01fb01ff014b010001060100013201fc01fd02fe01fd01fe01fb012a010001020200050101040101013d01fe01fd05fe01fc01ff01ec011c0100013302fc02fe01fc01ff01d10103010101040103030001070100018e01ff01fa03fe01fa01ff01a001000104020001030100019e01ff01fa02fe01fb01ff01bb0100010304010103010001ac01ff01fa01fe01fd01fe01ef011901010102040101050100019601ff01fa05fe01fc01ff01d5010702010104010001a301ff01fa03fe01fd01fc01ff019c0156017601cd02ff01fe01f901fc03fd01fc01fb013b01000105010101040100012501bb01ff01fb01f801ff01a902000104050004013f0006010103010501040500010a011f0137014c0167017b01b301ff02fc04fe01fa01ff01fd0178020001030400020101000701010201060100015d01fe01fb01fd04fe01fb01ff01bc01050202010101030101011c01ea02fd03fe01fc06ff01fe01da01fc04fe01fa01ff017e010001080100016e01ff01fa02fe01fd01fa01ff015a01010104030005010102010301ca01ff01fb03fe01fd01fc01ff01e501150100012e01f702fd01fe01fc01ff01d7010a03000101010801040100013301f901fb01fd02fe01fc01ff01dc011101020101010001010100010d01e201ff01fd02fe01fc01ff01d0060101040100018e01ff01fa01fd01f901ff018f0100010405010102010001c001ff01fb06fe01fb01ff01580100010401050100018b01ff01fa04fe02fd04ff01fb01fa01fd04fe01fa01ff019801000104",
        "01030200015201e901ff01f901fa01ff01a20100010401060102070003013f0002010102010401030300010d01300162019501c201de01f305ff01fb04fe01fd01f901ff01d501400100010301010d0001020200010401060100016201ff01fa01fd04fe01fa01ff01a601000104020101040100016401ff01fb04fe02fa02fb01fa01f901fd01ff05fe01fb01ff01c501020103010101c501ff01fb03fe01fa01ff01b0010001040300050101050100016701ff01fb03fe01fd01fb01ff01dc010c0100012801f401fe01fd01fe01fc01ff01e30102010f016401ac01d201de01d201a001d601ff01fc02fe01fd01fb01f9013a01000104020101050100015a01ff01fb03fe01fd01ff01f3011f01000103030101050100017601ff01fa02fd01ed011b010101030301010001020100011c01f101ff01fd06fe01fb01ff01cb0100010201050100018201ff01fa05fe01fd03fa01fb02fd04fe01fd01fe01f60122010201060100010f019d02ff01fa01fe01fc01fe01940135030001040102050003013f00010301040300011b015901a601e101fc05ff01fc02fb01fa01fb04fe01fd01fc01ff01ad01100100010401010d00010101040126010a0100010501060100017501ff01fa01fd04fe01fa01ff017b0100010502010103010201c501ff01fb05fe05fd01fc05fe01fd01fe01f801280100015501ff01fa04fe01fd01fc01fb013b010001060300040101020100011a01f101ff01fd02fe01fd01fb01ff01d601070100012501f201fe01fc01fe01fd01ff01f2018601dc07ff01fd03fe01fa01ff01840100010503010103010001bc01ff01fb04fe01fb01ff015b01010104030101050100016e01ff01fb01fa01ff019501000103050001040101015601ff01fb08fe01fc01ff0164010001080100018601ff01f909fe03fd01fc03fe01fb01ff01bf02020100013b01d501ff01fb01fc03fe01fd02ff01c10169011b0200010101040101010005013c000103010202000114015e01b601f003ff01fc01f901f801f901fa01fc01fd07fe01fd02ff018202000104030105000301040002010112015501220100010501060100019501ff01f904fe01fd01fb01fc013f01000104010101040100013401fb01fc01fd04fe01fb03fa01fc07fe01fa01ff01690100011f01ac01ff01fb01fd03fe01fb01fe01d9011e01000101020005010103010001b901ff01fa01fd01fe01fd01fb01ff01d201050100012401f001fe01fd02fe02fd02ff02fa02fc01fb01f901fc02fe01fd01fa01ff01d5010a01030102020101040101013001fa01fd05fe01fb01ff01b601000103030101050100017701ff01f901fd01f801290101010205000103010001a501ff01fa08fe01fa01ff01860100",
        "01080100019801ff01fa09fe02fa02ff03fe01fa01ff019401000104018001fb01ff01f901fd04fe01fd01fa01fd02ff01ed0199013603000104010205013900020202000135019701e603ff02fa02fb01f801f902ff01fd07fe02fd01dd01430100010301020401040004010500010201000112018a015a02000108010101a201ff01fa04fe01fc01fe01e4012201000103010101040100018501ff01f903fe01fd05ff01fa01fd05fe01fa01ff01c801040200018c01ff01fc01fb03fe01fb01ff01e20156010101020501010001040100017101ff01f901fd01fe01fd01fb01ff01ce01020100012101ed01ff01fd03fe01fd01fa01fb01fd04fe01fd03fe01fc01fb01f8013901000104030101030100019d01ff01fa06fe02fc013f01000104020101040100019301ff01f601ff01a401000103050001020101011a01f001fe01fd07fe01fb01fe01df010f01010103010001bf01ff01fa06fe01fd01fa01fd02ff01e501e301ff01fd01fe01fa01ff01a7013e01c701ff01fc01fb01fd05fe03fd01fb01fa02ff01fe01c1015f01090200010403013800010101030200014001b001fc02ff02fa02fc01fa01fb03ff01ed01cf01fc07fe01fc01fe01d301180100010606010200050101000201030001010100010a01a901a0010c01000102010801bd01ff01fc04fe01fb01ff01c80107010302020103010701c901ff01fa01fd01fb01ff01d50166016b01af01f202ff01fa01fd02fe02fd01fc01ff0141010201050100017201ff01fe01fb02fe01fd01f801ff01c4010001030401020001020100013203fd01fe01fd01fb01ff01cc01010100011f01eb01ff01fd05fe01fd01fc01fa01fb01fd05fe01fa01ff017001000105030101030101012901f601fc01fd06fe01fa01fc01ea011f0101010301010103010001b501ff01fa01fb013001010103050001040100017701ff01fa07fe01fd01f901ff014f010001050100011901ef01ff01fc04fe01fd01fb01fe02ff01c2015f0111013701fa01fd01fe01fd01fe01f402ff01fa01fd02fe01fc02fa01fc04fd02fe01fd01fb01fd02ff01d701670109010001030102380001030200013001af02ff01fd01f901fc01fd02fa03ff01e0019a0150011801a701fe01fc07fe01fc01ff01e50136010001050f0104000102020001ad01e6015f01070100010e01de01ff01fc04fe01f901ff019c01000105010101030100012801f001fc01fb02fc013b03000123017f01e702ff01fa03fd01f901ff01a4010002040100015401f201ff01fb01fe01fd01fb01fd01c80601020001010100010801db01ff01fb01fe01fd01fb01ff01c90200011b01e901ff01fd05fe01fc04ff04fe01fb01ff01bf01010104010203010104010001ad",
        "01ff01f906fe01fa02ff01b901200101010301020100010901da01fe01ff01aa01000103050001010102011101e401fe01fd07fe01fa01ff0196010002040101015901ff01fa01fd02fe01fd01fa02ff01f6019c0139040001cc01ff01fc02fe01ff01fd01fb01fd02fe01fc05ff02fb01fc03fe02fd02fa02ff01d301520200010335000101010301000114018d01f801ff01fc01fa01fd01fc01fa01fc02ff01e601a0014c010f0200019201ff01fb05fe01fd02fe01fd01fa01ff01ee013d0100010402000c0105000202010001a101ff01cb01680112014301f901fd05fe01fa01ff017701000105010101050100016101ff01f801ff01eb011401040106010302000118018501e901ff01fd01fa01fd01fc01fd01f501260101010401050100013401de01ff01f901fd01fc01ff01eb011301000102020104000103010001a701ff01fa02fe01fa01ff01c50200011901e801ff01fd02fe02fd01fb01ff01df019d01a701f701fe01fc01fd02fc01e8012201010103030101040100014a01ff01fc05fe01fb01fe01ff01dc015f02000102010101030100013101f901fc01f4012a01010103050001040100019301ff01fb07fe01fb01ff01c70109010301020103010001bb01ff01fa02fd01fa01fe01ff01f3019f012d020001020204010101b501ff01fb02fe01fd01fc03fd01fa01ff01dc0167019101cb01f503ff01fb01f901fc02fd02fe01fc01fa02ff01a401200100010301013200010201010100014d01e002ff01fb01fe01fd01fa03ff01c201600114020001030100019501ff01fa01fd03fe01fd01fb01ff01fb01fe02fd01fa01ff01f301470100010402001101010201030100018a02ff01ea01c701f801ff05fe01fd01fb01ff015801000105010101050100019601ff01f901f601250100010301010102010402000118018d01f901ff02fb01fa01ff01a701000104010101050100011d01cb01ff01f901fd01fc01ff013a010001040401020001040100017101ff01fa02fe01fb01ff01bd0200011601e801ff01fc02fe01fd01f901ff0194010c0200014d01fb02fc01fa01ff014d010001040200010101020103010f01dc01fe01fc03fe01fc01fa01ff01f801870110010001030102020101050100017002ff018d01000104050001040100014801ff01fb07fe01fa01ff01e201190100010301040100014501fe01fc01fe01fb01fa01ff01f801940125020001040103040101cb01ff01fc04fe02fd01f901ff01cd011c03000120016301a401de03ff02fa04fe02fc01ff01eb015c0100010101023000010301000104018c02ff01f901fd01fe01fb02ff01f501a201400300010501090100017c01ff01f902fd02fe01fb02ff01ec01ff04fd01fb01fe01f7",
        "01500100010403001001010201040100017d03ff08fe01fd01fc01f701420100010501020103010701c302ff015f010001040300010101050200013201a702ff01f901fb01fd013c01000104010101050100011101b301ff01fa01f801ff0178010001050401020001040100014701ff01fb02fe01fb01ff01b90200011801ea01ff01fc02fe01fa01ff0198020001060104010001ca01ff01f701ff0191010001040101030001050100019101ff01fa02fe01fd01fa02ff01be01350200010404010102010001ba01fe01e801180202040001030100011c01e401fe01fc06fe01fa01ff01ef01370100010401020104010801d301ff01fa01fb02ff01aa012f020001040103030101030100011701f001ff01fd04fe01fd01f901ff01c1011301000105010301010300010d0146019b01e902ff01fe01fa01fd03fe01fa02ff018f01020100010205000101280001040100011b01bd01ff02fb01fd01fb01fe01ff01f8019e0128020001020105010201050100016c01ff01fa01fc02fd01fc01fa01ff01f00177011a019102ff01fb02fd01fb01fd01fc01590100010401001201010201040100016701fa01fe01fa08fe01fc01fe01f101340100010501030100011b01de01ff01bc0100010204000101010201040200014d01d501ff01fb01fc01c7020301020101010401000103019401ff01fa01fd01cd01030102060101030100012901f801fe01fd01fe01fa01ff01b60200011a01ec01ff01fc01fe01fb01ff01b40101020301010104010101ad01fe01ff01c00104010301020201010001040100014b01fd01fa02fd01fb02ff01df0165020001050102040101030100012801f501ff01700100010404000202010701c201ff01fb06fe01fb01ff01ee013c01000105010201060100018801ff01f602ff01d30152020001040103050101050100015801ff01fb04fe01fd01fa01ff01b4010a010001030200010201030105010403000117015d01b901fe02ff01fb01fd02fe01fd01fb01ff01b501100100010304000201260001040100013d01e201ff01f901fd01fc01fa01ff01fc019c012b02000204020101050100016a01ff01fb01fd01fe01fd01fa02ff01b201250300015101e801ff01f902fd01fb01fd01fe0165010001040102080101000a0101040100014401e901ff01fa08fe01fb01ff01e601260100010401030100012a01e301ff01520100010303000301010301040100010a017b01f602ff0177010001040201010301020100016d01fb01ff01fd014e01000104050101020100010f01e201ff01fc01fd01fa01ff01b00200011a01ec01ff01fc01fd01fe01e801190100010302010104010001b301ff01dc011801010103030101040100011e01e901fd02fb",
        "01fa01ff01f6017e0111010001020103060101050100017c01ff01c70107010301020101020001010103010001a801ff01fa06fe01fa01ff01e9013601000106010201060100015f01fd01f801ff01e4016d010801000203060101020103010501cd01ff01fb03fe01fc01fd01ff018f010301000102030004010102020303000132019101ec02ff01fb03fe01fa01ff01ce011c0100010303000201250001040100015901f601ff01fa01fe01fa02ff01bb013a020001040103030101050100015901ff01fb01fd01fe01fd01fa01ff01ef016802000105010201040100012601ce01ff01fa01fc01fd02fc01ff0174010001050102060104000401050001040100012a01d301ff01fa01fd07fe01fb01ff01dc0123010002040100013201ed01e3010a010301010100060101040200013201c501ff01f50127010001030201010201040100014301e201ff01c10101010206010102010101c801ff01fb01fd01f901ff01ad0200011a01ec01ff01fc01fa01ff0183010001050401010401d401fa013501000104030101030102010c01c801ff02fa02ff01b701330200010407010202010b01de01fa01330100010402010100010101030100019101ff01f906fe01f901ff01e9013201000106010201060100013d01f602ff019e011902000104080101050100017001ff01fa03fe01fa01ff01fc016d010002010b000101010301020200011d018b01f101ff01fd01fb02fe01fa01ff01d5011c0100010202000101250001040100016a01ff01fd01fb01fd01fc01ff01e30161020001040103040101040100013801f401fd01fb01fe01fc01fe01ff01c0012801000203030101050100010d019b02ff01fa01fd01fc01fa01ff017f010001040102010109000601030001040100011001a402ff01fb07fe01fa01ff01de01280100010501040100013001e9019c01000104010007010102010501000106018901ff01c5010001040102030101060100012001c901ff014d0100010405010104010001af01ff01fa01fd01f901ff01ab0200011a01eb01ff01fc01fd01fb012d01010103020101030100012201ff016801000105030101020103010001ac01ff01f601fe01ff01de0159020001050102080101050100015b01ff017201000104040101020100018f01ff01f901fd04fe01fd01f901ff01d9012f01000105010101050100012b01e901ff01d4014d0200010501020701010201040100012601f002fc01fd01fe01fa01ff01e50144010001040101080002010500010201040200012301a001fe01ff01fb01fd01fe01fa01ff01d50117010001020101250001040100016a01ff01fb01fc01fa02ff019c0118010001030104050101040100013501ec01fe01fb01fd01fa01ff",
        "01f60178010201000105060101030200015701eb01ff01f901fd01fc01fa01ff018501000102010301010a000501030001030200016a01f401ff01fa07fe01fa01ff01e3012c0100010501040100011e01c7015f010001040901010401010100014901f1018d01000105040101050100010e01b001e301050202040101050100019601ff01fa01fd01f901ff01aa0200011a01eb01ff01fa01ff01d3010401000102020101040100017a0198010001050301010201040100019a01ff01f501ff01f6018d01130100020309010202010f01e601a501000105030101030200019401ff01f901fd04fe01fc01fa01ff01b1011601000104010101050100012c01ed01fb017b010c0100010401020801010201040103010d01ce01ff01fa01fd02fb01ff01b6011e01000104090003010700010201040200013c01c002ff01fb01fe01f901ff01c4010b0202240001040100016601ff02fb01f901ff01e3014f02000105060101040100012601e601ff01fb01fd01fb01ff01cf01330100010101020801010201040100012701c501ff01fd01fb01fd01fa01ff019c0201010301010a0004010400010101030100013101cc01ff01fd01fc06fe01fb01ff01e501350100010501040100010a01a1014c010001030901010201050100012401d5015f0100010404010103020001ad017701000104040101050100018401ff01f901fd01fa01ff01a801000101011901ea01ff01f801ff01a301000103020101020101011001810107010301020201010201060100017c01ff01fb01ff01b8012e020001040b0101040100019601e6010a01020103020101040100010801a401ff01f901fd04fe01fb01fe01ff019202000104010001040100013101f501c60132020001040a0101030105010001a401ff01fa01fe01fa02ff0182020001030a0002010a00010201030200017101f401ff01fa01fd01f901ff01af010001040101220001040100015201fe02fa01fc01ff01b7011b010001040102060101030100011401d901ff02fa02ff0195010b01000104030005010400010401000105018001fb01ff01f901fc01f901ff01ac0108010001040101080005010600010501000109018802ff01fa01fd05fe01fa01ff01f1014f0100010501040100010701710132010001020a0101050100011301aa013f0100010304010103010201010178012001000102030101050100017701ff01fa01fd01fa01ff01a401000102011701e801ff01f801ff0181010001050201010201000127011c010001020201010201060100016602ff01f001710200010501020b0101040100012e01f00134010001040102010101050100011701c301ff01f901fd03fe01fd01fa01ff01f0015b01000102010301010103",
        "0100014001dd01740200010501020a01010201040100018901ff01fb01fd01fa01ff01ea0153010002020b0003010b00010301020100012c01c201ff01fb01fc01f901ff017a01000104210001030100013401f401fd01f802ff0181020001040200050101030102010c01c001ff02f901ff01eb015802000103040004010600010301010100013c01d101ff01fd01fb01f901ff01ba0112010001040201060006010500010101030200014301cb02ff01fa05fe01fa01ff01fd016801000103010501010100013a0120010101020a0101040100010c0168011d010001020401010201010107014d0106040101050100017501ff01fa01fd01f901ff019d01000102011501e601ff01f801ff016d0100010504010104010001020201010201060100015f02ff01a901240100010201030d0101020103019f0149010001050102010301050100013101d301ff01f901fd03fe01fb01fe01ff01bf012a0100010403010100015501a8012b0100010201030b01010201040100018401ff01fa01fc01fd01ff01be0125010001041d00010401000104018b01ff01fe01fa01fb01fc0141010001031f0001020100011d01e401ff01f701ff01eb014a010002020500020101020103010201b501ff01f801fb01ff01c10124010001030101050004010700010101040100010a018a01fe01ff01f901f801ff01d401290100010505010200070106000101010301000105017001ec01ff01fe01fb01fd03fe01fc01fd01ff018602000106010201000114010b080102000201010302000132010f060101030100011a012601000102020101050100018101ff01f901fd01f901ff019901000103011201e401ff01f801ff016d01000105040101000102030101060100014a01ff01f30167020001050b01030201030100015f013d01000106010202040100015501f201ff01fb03fe01fd01fa01ff01f8017701020100010403010105015001630102010001040500020104000101010201050100018401ff02f901ff01fc017e0102010001041f00010201010100015c01f601ff01f801ff01e10110010201011d0001010103010401c001ff01f501ff01d501280100010501010700010201050100019901ff01f602ff019001050100010407000701060001030200014001d201ff01fe01f701ff01ea014001000105010203010400070106000103010101000121019d01fd01ff01fa01fc03fe01fd01fa01ff01af011501000107010301000104010208010200020101020101010001130104060101020100010d01040100020101050100019601ff01f901fd01f901ff019601000103011101e301ff01f801ff018401000105080101060100013b01fe01ba012c0100010401030d01010201040100",
        "0140014601000106010201060200017f01ff01fe01fb03fe01fb02ff01cc0137010001010103030101090135012b0100010101020c00010201030100017c01ff01f801fa01ff01da01400100010101022100010101040100013c01e801ff01f601ff018c010001041d0001030100018601ff01f501ff01b60114010001050101080001050100017401ff01f601ff01f3015e010001010102080007010700010101040100010c018601f801ff01f601ff01f60153010002020201040007010700010101040200013a01bd02ff01fb01fc02fe01fd01f901ff01d7012e010001030105020207010300060101030701010201010102010002010103010001b201ff01fa01fd01f901ff019301000103011101e301ff01f801ff01ac01000104070101040100013c01ed017b020001050f0101020101011201260100020401060100011d01aa01ff01fb01fc01fd01fe01fd01fb01ff01f6017e01080100010403000201010d01060100010301010c0002020100018501ff01f602ff01a0011301000104250001050100012901d901ff01f801f90130010001041b0001030100013e01fd01f701ff019801020100010306000101020001040100015401fe01f601ff01d6013001000103010109000801080001030200013201bf01ff01fd01fa01ff0180020001040101050009010600010201030200015701ce02ff01fa01fd02fe01fa01ff01f101740102010001070202040108000e01020001020100010801d701ff01fc01fe01f901ff019001000103011001e001ff01fa01ff01dd010901000102050101040100013701c80146010001020103050102000a010102010601000104010601020100015701e701ff01f901fc01fd01fc01fa02ff01ba013102000102080001020d0001040100010201a101ff01f701ff01de015202000103270001040100011b01d401ff01fe01be02031a0001010102010b01d501fd01ff018f010001010102090001030100013201f301f901ff01b60114010001040c0005010100010109000101010401000102017201ee01ff01f901ff01aa010a01000105010104000b0106000102010101000105016501de02ff01fa01fc01fe01fb01fe01ff01b9011d01000204040108000e010100010101030100012201f401fe01fd01fe01f901ff018d01000104010d01dc01ff01fb01fc01fe013d010101040401010301000133018c011a010001040100060103000a0101000104010601000108018902ff01fa01fd01fc01fa02ff01df0162020001030101160001040100010e01af03ff019f0114010001030101290001030100011e01df02ff015701000103190001030100018602ff018901000103010109000202011201d802ff019101010100010409000301",
        "130002020100012201ab03ff01c6012501000104010104000201040004010800010302000110017501e102ff01fb02fc01f901ff01e20156020001040102040104001001020001040100014501ff01fb01fe01fd01f901ff018501000104010b01d901ff01fb01f901ff019601000104030101020100012c015f0105010001030300060102000a01010401010100013501c801ff02fb01fd01fa02ff01f101830112010001010102170001040100012301c902ff01de0155020001032c0001040100012c01ec01ff01d001060201170001020100012d01f401ff0182010001030101090001010104010001a902ff01720100010101020a0004011300010101040200014f01cd02ff01e6015602000102090005010900010402000112017101d902ff03fa02ff01b4012f02000104030103000f01040001050100018101ff01f901fe01fd01f901ff018301000104010b01da01ff01fc02fd01ef012001010103010101020101011801320200010305000601010008010102010401000108018101f701ff01f901fc01fa01fd01ff01f40195012402000103170002020100014a01e401ff01fa018f01120100010301012e0001040100014301f801ff01560100010417000102010101b401ff018e0100010301010a0001050100016d01ff01f601590100010401012400020201000106017201e902ff018d010601000104090003010b00010101040200010a016501cf02ff01fd01f801f901ff01f60183010e01000204010103000f0104000101010301ce01ff01fb02fe01f901ff018201000104010b01db01ff01fc01fe01fa01ff01a901000103010101000106011001000101010201010500060101000601010201050200013c01cb01ff01fd01f901fa01fe01ff01fa019e0128020001030101170001030200017b02ff01c9014102000103310001040100016901ff01bf01010102160001030100014501ff01a10100010401010a0001030100013701fa01ef0148010001042800010302000120019b01f801ff01c2012401000103010117000101010402000104015401bb01fd02ff01f801fb01ff01d90158020001030102010011010300020201b401ff01fa02fe01f901ff018201000104010b01db01ff01fc01fe01fd01fa01ff015f0100010402010100010204010500040104000301010402000116019301fd01ff01f701f902ff01f701a001300200010301021700010101040100011a01b701ff01ef0173010601000104010133000104010001af01ff01260100010215000102010001ce01ba020201010a000202011401e301ec0137010001042a00010101030200013201ac01ff01f9015e0200010318000101010403000134018f01e102ff01fa02ff01b1013f02000103",
        "01041001030001030100015301ff01fb02fe01f901ff018101000104010c01db01ff01fc02fe01f901ff01870100010509010500010107000104010201000107016801e201ff01f801f702ff01eb0193012a020001030102180001030200014401ed01ff019e01220200010335000201011501ea018d01000103140001030100015701da010b010101020b000104010001bb01ed0130010001042d00010101030200014901c601ff01ae0117010001020101160002010102010301010200010e015501b101f603ff01fe01b2013a020001020104010102000d01010001010100011001e901ff01fd01fe01fa01ff018201000104010b01da01ff01fc01fe01fd01fe01f50121010001030a010a0002020200015301d201ff01fe01fb02ff01d6017301180200010301020b0001010c000101010401000106018e01ff01c20137020001040101370001030100015701f2010d0100010113000102010501bf0135010001030b0001030100017201e9012501000104300002020200015801e901f20162020001031600020102000102010303000126017201c501fb03ff01aa013d03000104010203000a0102000103010001ab01ff01fb01fe01f901ff018101000104010b01da01ff01fc01fe01fb01ff01b3010001030c01070002030200013f01b704ff01f801b201540109020001030102190001030200014001dc01ea01620200010301023a000103010001bd015201000103120001030100014e0167010001030b0001020100013001ce0122010001043300010301010100010d017301de01ad0120020001021a000101020303000132017f01c801f602ff01bc014a0102020001030104010105000501020001040100016601ff01fa01fd01f901ff017b01000104010b01da01ff01fc01fe01fb01ff015f010101050c0104000101010301010200013201a401fe03ff01d30181012a0300010401011900010101020100010e019401e0017c010c0100010101033c00010201000136018001000103120001010107015002020c000101010b0197012b010001043600010302000105016901b501680106020001011b000102010404000127016901b701f801ff01e30184012303000103010204000501010001020100012c01fa01fe01fc01f901ff017301000104010c01db01ff01fc01fd01ff01f4011d010001030a010400010101040300013d01aa03ff01df01990142010402000103010401011a0001020200015101c3018f0114020001033f0001020100015e010c120001010100020c0d000101010201470127010001033800010101030200010a0160017c013c01031f0001020104040001150151019d01e301f501be01620113060007010100010801dd01ff01fb01f901ff0170",
        "01000105010c01d901ff01fc01fb01ff01c201000a0104000102010302000102015401c502ff01dc0192014c010f0300010401021e0001220184018e012502000104010140000201011f011801000101140001010d00010b0117010001023b00010101030200010e014a014b011801022000010201040102030001010136017a01ae01b00182013c010e060004010103010001b101ff01fa01f901ff017101000105010c01d601ff01fb01fa01ff017d01000105030006010200010103000123018501e001ff01da018a013e010b0300020401011e0001090142016e013102000104010144000102010615000101100001013e000101010302000106011501042000020101000101010301040400010a0132014f01490125010501010200050101050100017d01ff02f901ff017101000107010c01d601ff01fb01fc01ff01410100010403000701020001100149019101be01aa016301230400020301011f000101010a012601200200010301016d0001014100010101022300020104000101010201040103040001050102080101040100014c01ff01fb01f901ff016f01000108010d01d501ff01fa01ff01eb01130100010204000601010f0135015f015e01370107040001050103010123000103020001010102670003014a000101220001010800010101020103010102000501030001020100012301f801fe01f901ff016c0100010a011001d701ff01f801ff01bf01000102010105000501010c010e040001040105010301020101270001016a0001017a000501060001010100010701dc01ff01f801ff01690100010a011301d701ff01f701ff018c010001040600050102000102010401030501ff000f00030109000102010001b801ff01f601ff016801000109011401d501ff01f801ff0159010001040b000101ff0018000301090001040100019201ff01f501ff01680100010a011301d301ff01fb01fd012f01000102ff00210001010e0001040100016d01ff01f601ff01630100010a011101d202ff01e6010f01000101ff00210001010e0001030100014501ff01f801ff015901000108010e01d402ff01be01000102ff00310001020100012101f501fc01ff015701000106010d01d701fe01ff019401000104ff00310001010100010601d702ff015a01000106010c01d702ff016c01000104ff0032000103010001b602ff015a01000106010a01d502ff014301000103ff00320001040100019302ff015501000106010901d301ff01f5012301000102ff00320001040100017102ff015401000106010d01d601ff01e0010c01000101ff00320001040100014d02ff015001000105010d01d901ff01c601000101ff00330001020100012b01f601ff014b01000103010c",
        "01da01ff01a601000104ff00330001010100011601e801ff014a01000103010901d501ff018401000105ff00330001010100010501d301ff014801000104010701d201ff015f01000104ff0034000102010001b301ff014401000104010601d501ff013e01000103ff00340001040100019401ff014301000104010601d701fe012401000102ff00340001040100017a01ff014101000104010501d901f0011001000101ff00340001040100015d01ff013a01000104010201db01d50101ff00360001030100014201ff013701000104010001dd01ba01000102ff00350001020100012901f9013601000104010101e2019f01000104ff00350001010100011601eb013901000104010001e3018001000104ff00350001010100010701de014001000104010001de016001000103ff0036000101010001c7014201000104010201d3014101000103ff0036000102010001a5014101000104010601c2012701000102ff003600010301000186013d01000103010901b0011501000101ff003600010301000168013801000102010d019b0107ff00380001030100014f01350100010101120181ff00390001020100013f013302000113015b01000102ff00370001020100012c012d02000110013c01000101ff003700010101000114011c0200010d012401000101ff00390001040107020001030106ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff000400"
    })
    local rectangles={{20,14,1,1},{53,14,1,1},{58,14,1,1},{16,15,3,1},{26,15,1,1},{46,15,1,1},{54,15,1,1},{56,15,1,1},{17,16,2,1},{25,16,1,1},{38,16,1,1},{47,16,1,1},{54,16,2,1},{6,17,2,1},{23,17,1,1},{34,17,1,1},{38,17,2,1},{48,17,2,1},{53,17,1,1},{65,17,1,1},{5,18,2,1},{21,18,2,1},{26,18,1,1},{34,18,2,1},{41,18,1,1},{44,18,2,1},{49,18,1,1},{17,17,1,3},{51,18,2,2},{4,19,2,1},{14,19,1,1},{21,19,1,1},{24,19,3,1},{45,19,1,1},{57,19,1,1},{66,18,2,3},{5,20,1,1},{14,20,2,1},{19,20,1,1},{24,20,1,1},{30,20,2,1},{45,20,2,1},{56,20,1,1},{58,20,1,1},{50,20,2,2},{6,21,1,1},{16,21,1,1},{18,21,1,1},{31,21,2,1},{45,21,3,1},{54,21,2,1},{59,21,1,1},{66,21,1,1},{35,19,1,4},{7,22,1,1},{16,22,3,1},{33,22,1,1},{47,22,1,1},{49,22,1,1},{65,22,1,1},{38,18,1,6},{15,23,2,1},{18,23,2,1},{24,23,1,1},{48,23,2,1},{55,23,2,1},{42,20,1,5},{27,21,1,4},{45,22,1,3},{52,22,1,3},{34,23,2,2},{14,24,2,1},{19,24,2,1},{23,24,2,1},{37,24,1,1},{55,24,1,1},{30,22,1,4},{48,24,1,2},{13,25,1,1},{20,25,2,1},{24,25,4,1},{41,25,1,1},{52,25,2,1},{55,25,5,1},{62,25,1,1},{44,25,2,2},{9,26,1,1},{11,26,3,1},{21,26,1,1},{25,26,1,1},{27,26,2,1},{31,26,1,1},{38,26,3,1},{51,26,2,1},{55,26,2,1},{59,26,5,1},{7,27,1,1},{11,27,1,1},{13,27,1,1},{21,27,2,1},{43,27,1,1},{51,27,1,1},{59,27,1,1},{64,27,2,1},{10,28,1,1},{22,28,2,1},{50,28,1,1},{58,28,1,1},{66,28,1,1},{24,29,1,1},{49,29,1,1},{57,29,1,1},{26,30,1,1},{47,30,1,1},{35,25,1,8}}
    local logoWidth,logoHeight=72,48
    local white=Color3.fromRGB(245,245,245)
    local function new(class,parent,props)
        local o=Instance.new(class)
        for k,v in pairs(props) do o[k]=v end
        o.Parent=parent
        return o
    end
    local function idOf(value)
        local str=tostring(value or "")
        return str:match("^rbxassetid://(%d+)$") or str:match("^(%d+)$")
    end
    function B.render(holder,kind,opacity)
        local prior=holder:FindFirstChild("Artwork")
        if prior then prior:Destroy() end
        local inner=new("Frame",holder,{Name="Artwork",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
            Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Active=false,ZIndex=holder.ZIndex})
        new("UIAspectRatioConstraint",inner,{AspectRatio=W/H,AspectType=Enum.AspectType.FitWithinMaxSize,DominantAxis=Enum.DominantAxis.Width})
        local img=B.images[kind=="glow" and "glow" or "clean"]
        if B.assetId or img then
            local icon=new("ImageLabel",inner,{Name="Logo",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ImageTransparency=1-opacity,
                ImageColor3=white,ScaleType=Enum.ScaleType.Fit,Active=false,ZIndex=holder.ZIndex})
            local ok=pcall(function()
                if B.assetId then icon.Image="rbxassetid://"..B.assetId else icon.ImageContent=Content.fromObject(img) end
            end)
            if ok then return end
            icon:Destroy()
        end
        -- 115 merged spans, not a per-pixel GUI and no frame update loop.
        for _,r in ipairs(rectangles) do
            new("Frame",inner,{BackgroundColor3=white,BackgroundTransparency=1-opacity,BorderSizePixel=0,Active=false,
                Position=UDim2.fromScale(r[1]/logoWidth,r[2]/logoHeight),Size=UDim2.fromScale(r[3]/logoWidth,r[4]/logoHeight),ZIndex=holder.ZIndex})
        end
    end
    function B.place(parent,props,kind,opacity)
        local holder=new("Frame",parent,props)
        holder.Active=false;holder.BackgroundTransparency=1;holder.BorderSizePixel=0
        B.render(holder,kind or "clean",opacity or 1)
        return holder
    end
    function B.prepare(assetId)
        if not B.alive or B.prepared then return end
        B.prepared=true
        B.assetId=idOf(assetId)
        if B.assetId then B.mode="Published asset";return end
        -- Allow the native engine to enforce EditableImage availability.
        -- No security settings or permissions are changed.
        local ok=pcall(function()
            local service=game:GetService("AssetService")
            local glow=service:CreateEditableImage({Size=Vector2.new(W,H)})
            if not glow then error("Native editable image unavailable") end
            B.images.glow=glow
            local clean=service:CreateEditableImage({Size=Vector2.new(W,H)})
            if not clean then error("Native editable image budget unavailable") end
            B.images.clean=clean
            local a,b=buffer.create(W*H*4),buffer.create(W*H*4)
            local pixel=0
            for i=1,#RLE,4 do
                local count=tonumber(RLE:sub(i,i+1),16)
                local alpha=tonumber(RLE:sub(i+2,i+3),16)
                if not count or count<1 or not alpha or pixel+count>W*H then error("Invalid brand data") end
                local ca=math.clamp(math.floor((alpha-190)*255/64+.5),0,255)
                for _=1,count do
                    buffer.writeu32(a,pixel*4,16777215+alpha*16777216)
                    buffer.writeu32(b,pixel*4,16777215+ca*16777216)
                    pixel+=1
                end
            end
            if pixel~=W*H then error("Invalid brand length") end
            glow:WritePixelsBuffer(Vector2.zero,Vector2.new(W,H),a)
            clean:WritePixelsBuffer(Vector2.zero,Vector2.new(W,H),b)
            -- Verify the content object can be assigned before advertising the image path.
            local probe=Instance.new("ImageLabel")
            local assigned=pcall(function() probe.ImageContent=Content.fromObject(clean) end)
            probe:Destroy()
            if not assigned then error("ImageContent unavailable") end
        end)
        if ok then B.mode="Native image" else
            for _,im in pairs(B.images) do pcall(function() im:Destroy() end) end
            table.clear(B.images)
        end
    end
    function B.start(parent,title,order)
        if not B.alive then return end
        local screen=new("ScreenGui",parent,{Name=title.."BrandLoader",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=order,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
        local group=new("CanvasGroup",screen,{Name="Intro",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(5,5,5),BorderSizePixel=0,GroupTransparency=0,Active=false})
        local holder=B.place(group,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.43),Size=UDim2.fromScale(.5,.32),ZIndex=2},"glow",1)
        new("UISizeConstraint",holder,{MaxSize=Vector2.new(470,310)})
        new("TextLabel",group,{Size=UDim2.new(1,0,0,40),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.63),
            Text="XandMe.",Font=Enum.Font.BuilderSansMedium,TextSize=32,TextColor3=white,BackgroundTransparency=1,ZIndex=2})
        local status=new("TextLabel",group,{Size=UDim2.new(1,0,0,26),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.69),
            Text="Preparing brand",Font=Enum.Font.BuilderSans,TextSize=13,TextColor3=Color3.fromRGB(155,155,155),BackgroundTransparency=1,ZIndex=2})
        local line=new("Frame",group,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.75),Size=UDim2.new(.32,0,0,2),BackgroundColor3=Color3.fromRGB(45,45,45),BorderSizePixel=0})
        new("UISizeConstraint",line,{MaxSize=Vector2.new(280,2)})
        local fill=new("Frame",line,{Size=UDim2.fromScale(0,1),BackgroundColor3=white,BorderSizePixel=0})
        B.intro={screen=screen,group=group,holder=holder,status=status,fill=fill,began=os.clock()}
        local token=B.intro
        task.delay(15,function() if B.intro==token then token.screen:Destroy();B.intro=nil end end)
        task.wait() -- one rendered frame before initializing the visual interface
    end
    function B.stage(message,progress,waitFrame)
        local intro=B.intro
        if not B.alive or not intro or not intro.screen.Parent then return end
        intro.status.Text=message
        intro.fill.Size=UDim2.fromScale(math.clamp(progress,0,1),1)
        if waitFrame then task.wait() end
    end
    function B.refreshIntro()
        if B.intro then B.render(B.intro.holder,"glow",1) end
    end
    function B.finish(motion,message)
        local intro=B.intro
        if not intro then return end
        B.stage(message or "Interface ready",1,false)
        local minTime=motion=="Premium" and 1.65 or motion=="Performance" and 0 or .55
        local hold=math.max(0,minTime-(os.clock()-intro.began))
        task.delay(hold,function()
            if not B.alive or B.intro~=intro or not intro.screen.Parent then return end
            if motion=="Performance" then intro.screen:Destroy();B.intro=nil;return end
            local service=game:GetService("TweenService")
            local tween=service:Create(intro.group,TweenInfo.new(motion=="Premium" and .38 or .18,Enum.EasingStyle.Quad),{GroupTransparency=1})
            tween:Play()
            task.delay(.42,function()
                if B.intro==intro then intro.screen:Destroy();B.intro=nil end
            end)
        end)
    end
    function B.destroy()
        B.alive=false
        if B.intro then B.intro.screen:Destroy();B.intro=nil end
        for _,image in pairs(B.images) do pcall(function() image:Destroy() end) end
        table.clear(B.images)
    end
    return B
end)()
Suite.Brand.start(gui.Parent,"VisualSuite",9001)
Suite.Brand.prepare(rawget(_G,"XandMeLogoAssetId"))
Suite.Brand.refreshIntro();Suite.Brand.stage("Preparing visual interface",.25,true)

local function make(class,parent,props)
    local x=Instance.new(class)
    for k,v in pairs(props or {})do x[k]=v end
    x.Parent=parent
    return x
end
local function corner(obj,r)
    make("UICorner",obj,{CornerRadius=UDim.new(0,r)})
end
-- Owned weather particles and a separate simulated lens layer. No map-wide scans.
do
    local r=Suite.Rain
    r.rng=Random.new()
    r.params=RaycastParams.new()
    r.params.FilterType=Enum.RaycastFilterType.Exclude
    r.params.IgnoreWater=true
    function r.budget(tier) return ({5,4,2,1})[math.clamp(tier,0,3)+1] end
    function r.reset()
        for _,p in pairs(r.particles) do p:Destroy() end
        for _,p in ipairs(r.splashes) do p:Destroy() end
        table.clear(r.particles);table.clear(r.splashes)
        if r.flash then r.flash:Destroy();r.flash=nil end
        r.active=false;r.cameraWet=false;r.coverage=0
        if not Suite.Creator.before then r.wetness=0 end
    end
    function r.marker(name,size)
        return make("Part",wetRoot,{Name=name,Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Transparency=1,Size=size})
    end
    function r.source()
        local p=r.marker("RainCell",Vector3.new(18,.2,18))
        local e=make("ParticleEmitter",p,{Texture="rbxasset://textures/particles/particle_main.dds",Rate=0,Enabled=false,
            EmissionDirection=Enum.NormalId.Bottom,Speed=NumberRange.new(55,75),Lifetime=NumberRange.new(.65,1),
            Size=NumberSequence.new(.12),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.25),NumberSequenceKeypoint.new(.85,.4),NumberSequenceKeypoint.new(1,1)}),
            Color=ColorSequence.new(Color3.fromRGB(190,211,228)),LightEmission=.12,LightInfluence=.65,SpreadAngle=Vector2.new(2,2)})
        pcall(function() e.Orientation=Enum.ParticleOrientation.VelocityParallel;e.Squash=NumberSequence.new(-.75) end)
        return p
    end
    function r.open(pos)
        return not S.rainIndoor or Workspace:Raycast(pos,Vector3.new(0,80,0),r.params)==nil
    end
    function r.wetStep(old,amount,dt,drySeconds)
        local rate=if amount>old then dt/12 else dt/math.max(10,drySeconds)
        return math.clamp(old+math.clamp(amount-old,-rate,rate),0,1)
    end
    function r.step(dt)
        local cam=Workspace.CurrentCamera
        if not Suite.Alive or not S.enabled or not cam then
            if next(r.particles) or #r.splashes>0 or r.flash then r.reset() end
            return
        end
        local tier=Performance.level()
        local count=r.budget(tier)
        local cp=cam.CFrame.Position
        local filter={wetRoot,cam}
        if LocalPlayer.Character then table.insert(filter,LocalPlayer.Character) end
        r.params.FilterDescendantsInstances=filter
        local offsets={Vector3.zero,Vector3.new(18,0,0),Vector3.new(-18,0,0),Vector3.new(0,0,18),Vector3.new(0,0,-18)}
        local outdoors=0
        local enabled=S.rainEnabled and S.rainIntensity>0 and S.rainDensity>0
        local a=math.rad(S.rainDirection)
        local wind=Vector3.new(math.sin(a)*S.rainWind,0,math.cos(a)*S.rainWind)
        for i=1,count do
            local ground=cp+offsets[i]
            local open=enabled and r.open(ground)
            if open then
                outdoors+=1
                if not r.particles[i] then r.particles[i]=r.source() end
                local p=r.particles[i];local e=p:FindFirstChildOfClass("ParticleEmitter")
                p.Position=ground+Vector3.new(0,26,0)-wind*.3
                e.Rate=math.floor((tier>=2 and 36 or 80)*S.rainIntensity*S.rainDensity)
                e.Speed=NumberRange.new(S.rainSpeed*.85,S.rainSpeed*1.1)
                e.Acceleration=wind*2+Vector3.new(0,-15,0)
                e.Enabled=true
            elseif r.particles[i] then r.particles[i]:FindFirstChildOfClass("ParticleEmitter").Enabled=false end
        end
        for i=count+1,5 do if r.particles[i] then r.particles[i]:FindFirstChildOfClass("ParticleEmitter").Enabled=false end end
        r.coverage=outdoors/count;r.active=outdoors>0
        r.cameraWet=enabled and r.open(cp)
        r.wetness=r.wetStep(r.wetness,if r.active then S.rainIntensity*r.coverage else 0,dt,S.rainDrySeconds)
        -- Bounded splash pool: one downward sample per tick; water gets a ring.
        if r.active and tier<2 and (S.rainSplash or S.rainRipple) then
            local pos=cp+Vector3.new(r.rng:NextNumber(-14,14),4,r.rng:NextNumber(-14,14))
            r.params.IgnoreWater=false
            local hit=Workspace:Raycast(pos,Vector3.new(0,-38,0),r.params)
            r.params.IgnoreWater=true
            if hit and hit.Normal.Y>.6 and r.open(hit.Position+Vector3.new(0,.2,0)) then
                local isWater=hit.Material==Enum.Material.Water
                if (isWater and S.rainRipple) or (not isWater and S.rainSplash) then
                    r.splashIndex=(r.splashIndex or 0)%3+1
                    local p=r.splashes[r.splashIndex]
                    if not p then
                        p=r.marker("RainSplash",Vector3.new(.1,.1,.1));r.splashes[r.splashIndex]=p
                        make("ParticleEmitter",p,{Texture="rbxasset://textures/particles/particle_main.dds",Enabled=false,Rate=0,
                            Lifetime=NumberRange.new(.15,.35),Speed=NumberRange.new(1,3),SpreadAngle=Vector2.new(50,50),Acceleration=Vector3.new(0,-12,0),
                            Size=NumberSequence.new(.1),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(1,1)}),
                            Color=ColorSequence.new(Color3.fromRGB(200,215,230)),LightInfluence=.65})
                        local surface=make("SurfaceGui",p,{Name="Ripple",Face=Enum.NormalId.Top,AlwaysOnTop=false,CanvasSize=Vector2.new(100,100),Enabled=false})
                        local ring=make("Frame",surface,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.2,.2),BackgroundTransparency=1})
                        corner(ring,100);make("UIStroke",ring,{Thickness=2,Color=Color3.fromRGB(210,224,237),Transparency=.45})
                    end
                    p.Position=hit.Position+Vector3.new(0,.065,0)
                    p.Size=if isWater then Vector3.new(2,.05,2) else Vector3.new(.1,.1,.1)
                    local surface=p:FindFirstChild("Ripple")
                    surface.Enabled=isWater
                    if isWater then
                        local ring=surface:FindFirstChildOfClass("Frame")
                        local stroke=ring:FindFirstChildOfClass("UIStroke")
                        ring.Size=UDim2.fromScale(.15,.15);stroke.Transparency=.45
                        TweenService:Create(ring,TweenInfo.new(.45),{Size=UDim2.fromScale(.95,.95)}):Play()
                        TweenService:Create(stroke,TweenInfo.new(.45),{Transparency=1}):Play()
                    else p:FindFirstChildOfClass("ParticleEmitter"):Emit(4) end
                end
            end
        end
        -- Optional restrained simulated flash; no repeated strobe and no lighting overrides.
        if enabled and r.active and S.rainLightning and tier<2 and not S.exposureLock and os.clock()-r.lastFlash>18 then
            r.lastFlash=os.clock()+r.rng:NextNumber(4,14)
            if not r.flash then
                r.flash=make("ScreenGui",gui.Parent,{Name="XWM_WeatherFlash",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=-2})
                make("Frame",r.flash,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(210,225,255),BorderSizePixel=0,BackgroundTransparency=1})
            end
            local f=r.flash:FindFirstChildOfClass("Frame")
            f.BackgroundTransparency=.93;TweenService:Create(f,TweenInfo.new(.65),{BackgroundTransparency=1}):Play()
        end
    end
end
do
    local l={drops={},rng=Random.new(),nextSpawn=0,cleanUntil=0}
    Suite.LensRain=l
    function l.cap(tier) return ({24,16,9,4})[math.clamp(tier,0,3)+1] end
    function l.clean()
        for _,d in ipairs(l.drops) do d.life=0;d.frame.Visible=false end
        l.cleanUntil=os.clock()+2
    end
    function l.reset()
        if l.gui then l.gui:Destroy();l.gui=nil end
        table.clear(l.drops);l.lastLook=nil;l.nextSpawn=0
    end
    function l.create()
        if not l.gui then l.gui=make("ScreenGui",gui.Parent,{Name="XWM_LensRaindrops",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=-1,ZIndexBehavior=Enum.ZIndexBehavior.Sibling}) end
        local f=make("Frame",l.gui,{AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=Color3.fromRGB(181,207,225),BackgroundTransparency=.88,Visible=false,BorderSizePixel=0})
        corner(f,100)
        local stroke=make("UIStroke",f,{Thickness=1,Color=Color3.fromRGB(220,232,245),Transparency=.6})
        make("UIGradient",f,{Rotation=100,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.12),NumberSequenceKeypoint.new(.55,.75),NumberSequenceKeypoint.new(1,.25)})})
        local spec=make("Frame",f,{Position=UDim2.fromScale(.15,.12),Size=UDim2.fromScale(.42,.13),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=.55,BorderSizePixel=0})
        corner(spec,100)
        return {frame=f,stroke=stroke,spec=spec,life=0}
    end
    function l.step(dt)
        local cam=Workspace.CurrentCamera
        if not Suite.Alive or not S.enabled or not S.lensRainEnabled or not cam then if l.gui then l.reset() end;return end
        local now=os.clock()
        local intensity=S.lensWetness*(if S.lensRainSync then (if Suite.Rain.cameraWet then S.rainIntensity else 0) else 1)
        local cap=l.cap(Performance.opticalLevel())
        local look=cam.CFrame.LookVector
        local drift=if l.lastLook and S.lensMotion then clamp((look.X-l.lastLook.X)*.15,-.025,.025) else 0
        l.lastLook=look
        local spawn=now>=l.nextSpawn and now>=l.cleanUntil and intensity>0 and S.lensDensity>0
        for i=1,cap do
            local d=l.drops[i]
            if not d and spawn then d=l.create();l.drops[i]=d end
            if d then
                if d.life<=0 and spawn then
                    d.x=l.rng:NextNumber(.03,.97);d.y=l.rng:NextNumber(.02,.8);d.size=l.rng:NextNumber(7,24)
                    d.total=S.lensLifetime*l.rng:NextNumber(.65,1.2);d.life=d.total;spawn=false
                    l.nextSpawn=now+.12+(.85*(1-S.lensDensity))/math.max(.1,intensity)
                end
                if d.life>0 then
                    d.life-=dt*(1+S.lensEvaporation*2)
                    d.x+=drift;d.y+=dt*S.lensFlow*(.012+d.size*.0007)
                    local fade=math.clamp(d.life/math.max(.01,d.total),0,1)
                    local p=d.size*S.lensSize*(.55+.45*fade)
                    local opacity=S.lensOpacity*math.min(1,fade*3)
                    d.frame.Visible=d.life>0 and d.y<1.06 and d.x>-.05 and d.x<1.05
                    if not d.frame.Visible then d.life=0 end
                    d.frame.Position=UDim2.fromScale(d.x,d.y);d.frame.Size=UDim2.fromOffset(p,p*(1+S.lensFlow*.65))
                    d.frame.BackgroundTransparency=1-.22*opacity;d.stroke.Transparency=1-.60*opacity
                    d.spec.BackgroundTransparency=1-.65*opacity
                else d.frame.Visible=false end
            end
        end
        for i=cap+1,#l.drops do l.drops[i].life=0;l.drops[i].frame.Visible=false end
    end
end

-- Visual identity adapted from XandMe's own Velion District Hub UI.
local dark=Color3.fromRGB(16,16,16)
local muted=Color3.fromRGB(26,26,26)
local blue=Color3.fromRGB(255,255,255) -- monochrome accent
local fg=Color3.fromRGB(245,245,245)
local sub=Color3.fromRGB(165,165,165)
PresetUI.theme={sidebar=Color3.fromRGB(20,20,20),button=Color3.fromRGB(34,34,34),
    border=Color3.fromRGB(49,49,49),danger=Color3.fromRGB(82,31,36)}
local main=make("Frame",gui,{
    Name="XandMeVisualWindow",Size=UDim2.fromOffset(810,570),
    AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
    BackgroundColor3=dark,BorderSizePixel=0,ClipsDescendants=true,Visible=false
})
corner(main,18)
make("UIGradient",main,{Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(229,229,234)),Rotation=90})
make("UIStroke",main,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
local scale=make("UIScale",main,{Scale=1})
local topbar=make("TextButton",main,{
    Size=UDim2.new(1,0,0,62),BackgroundColor3=dark,BorderSizePixel=0,Text="",
    AutoButtonColor=false,Modal=false
})
PresetUI.brandMark=Suite.Brand.place(topbar,{Name="BrandMark",Position=UDim2.fromOffset(12,8),Size=UDim2.fromOffset(67,46),ZIndex=2},"clean",1)
local brand=make("TextLabel",topbar,{
    Size=UDim2.new(1,-302,0,30),Position=UDim2.fromOffset(85,7),
    BackgroundTransparency=1,Text="XandMe.",
    TextColor3=fg,Font=Enum.Font.BuilderSansMedium,TextSize=26,
    TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd
})
local versionLabel=make("TextLabel",topbar,{
    Size=UDim2.new(1,-302,0,16),Position=UDim2.fromOffset(85,38),
    BackgroundTransparency=1,Text="VISUAL SUITE  /  NATIVE V5.1.5",
    TextColor3=sub,Font=Enum.Font.BuilderSans,TextSize=10,
    TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd
})
make("Frame",main,{Position=UDim2.fromOffset(0,62),Size=UDim2.new(1,0,0,1),BackgroundColor3=PresetUI.theme.border,BorderSizePixel=0})
local closeButton=make("TextButton",topbar,{
    Size=UDim2.fromOffset(60,30),AnchorPoint=Vector2.new(1,.5),
    Position=UDim2.new(1,-12,.5,0),Text="Close",TextSize=12,
    BackgroundColor3=PresetUI.theme.danger,TextColor3=Color3.fromRGB(255,230,230),
    Font=Enum.Font.BuilderSansMedium,AutoButtonColor=true,BorderSizePixel=0
})
corner(closeButton,6)
make("UIStroke",closeButton,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
PresetUI.minimize=make("TextButton",topbar,{
    Size=UDim2.fromOffset(34,30),AnchorPoint=Vector2.new(1,.5),
    Position=UDim2.new(1,-78,.5,0),Text="−",TextSize=12,
    BackgroundColor3=PresetUI.theme.button,TextColor3=fg,Font=Enum.Font.BuilderSansMedium,BorderSizePixel=0
})
corner(PresetUI.minimize,6)
make("UIStroke",PresetUI.minimize,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
PresetUI.switch=make("TextButton",topbar,{Size=UDim2.fromOffset(86,30),AnchorPoint=Vector2.new(1,.5),
    Position=UDim2.new(1,-118,.5,0),BackgroundColor3=PresetUI.theme.button,Text="Basic",TextSize=12,
    TextColor3=fg,Font=Enum.Font.BuilderSansMedium,BorderSizePixel=0})
corner(PresetUI.switch,6)
make("UIStroke",PresetUI.switch,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
local sidebar=make("Frame",main,{
    Position=UDim2.fromOffset(0,63),Size=UDim2.new(.24,0,1,-63),
    BackgroundColor3=PresetUI.theme.sidebar,BorderSizePixel=0
})
PresetUI.search=make("TextBox",sidebar,{Position=UDim2.fromOffset(8,8),Size=UDim2.new(1,-16,0,30),
    BackgroundColor3=muted,Text="",PlaceholderText="Search settings...",
    TextColor3=fg,PlaceholderColor3=sub,Font=Enum.Font.BuilderSans,TextSize=12,
    ClearTextOnFocus=false,BorderSizePixel=0})
corner(PresetUI.search,7)
make("UIStroke",PresetUI.search,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
local nav=make("ScrollingFrame",sidebar,{
    Position=UDim2.fromOffset(8,46),Size=UDim2.new(1,-16,1,-54),BackgroundTransparency=1,
    BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
    ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=2,ScrollBarImageColor3=PresetUI.theme.border
})
local navLayout=make("UIListLayout",nav,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
local content=make("Frame",main,{
    Position=UDim2.new(.24,0,0,63),Size=UDim2.new(.76,0,1,-63),BackgroundColor3=dark,BackgroundTransparency=1
})
local title=make("TextLabel",content,{
    Position=UDim2.fromOffset(14,7),Size=UDim2.new(1,-28,0,25),
    BackgroundTransparency=1,Text="Overview",TextSize=23,
    Font=Enum.Font.BuilderSansMedium,TextColor3=fg,
    TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd
})
Performance.header=make("TextLabel",content,{Position=UDim2.fromOffset(14,31),
    Size=UDim2.new(1,-28,0,16),BackgroundTransparency=1,Text="FPS -- | -- ms",
    TextColor3=sub,Font=Enum.Font.BuilderSans,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,
    TextTruncate=Enum.TextTruncate.AtEnd})
-- Native GUI modal releases the pointer only while our menu is visible.
-- No MouseBehavior heartbeat, no global cursor fighting, no VD dependency.
function PresetUI.syncCursor()
    local wantsModal=Suite.Alive and S.freeCursor and S.menuOpen and main.Visible
    if topbar.Modal~=wantsModal then topbar.Modal=wantsModal end
end
function PresetUI.setMenuOpen(open)
    Suite.Creator.bindingRequest=nil
    open=open==true and Suite.Alive
    if open and Suite.Creator.clean then Suite.Creator.capture(false) end
    if open and PresetUI.redrawCreator then PresetUI.redrawCreator() end
    if open and Suite.Freecam and Suite.Freecam.active then
        Suite.Freecam.stop("Freecam stopped to open menu")
    end
    S.menuOpen=open
    main.Visible=open
    PresetUI.syncCursor()
    if not open and PresetUI.toastGroup then PresetUI.toastGroup.Visible=false end
    if PresetUI.updateLauncher then PresetUI.updateLauncher() end
end
track(PresetUI.minimize.Activated:Connect(function()
    PresetUI.setMenuOpen(false)
end))
track(closeButton.Activated:Connect(function() Suite:Destroy() end))
local statusLabel=make("TextLabel",content,{
    Size=UDim2.new(1,-28,0,20),Position=UDim2.new(0,14,1,-24),
    BackgroundTransparency=1,Text=status,TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub,TextTruncate=Enum.TextTruncate.AtEnd
})
PresetUI.toastGroup=make("CanvasGroup",gui,{Name="XWM_Toast",Size=UDim2.fromOffset(268,48),
    AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-16,1,-16),BackgroundColor3=muted,
    BorderSizePixel=0,GroupTransparency=1,Visible=false,ZIndex=20})
corner(PresetUI.toastGroup,8)
make("UIStroke",PresetUI.toastGroup,{Color=PresetUI.theme.border,Thickness=1})
PresetUI.toastLabel=make("TextLabel",PresetUI.toastGroup,{Size=UDim2.new(1,-20,1,-8),Position=UDim2.fromOffset(10,4),
    BackgroundTransparency=1,Text="",TextWrapped=true,Font=Enum.Font.BuilderSansMedium,TextColor3=fg,
    TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=21})
PresetUI.toastSerial=0
function PresetUI.notify(message)
    if message==PresetUI.lastNotice then return end
    PresetUI.lastNotice=message
    if not Suite.Alive or not main.Visible or (Suite.Freecam and Suite.Freecam.active) then return end
    PresetUI.toastSerial+=1
    local serial=PresetUI.toastSerial
    local group=PresetUI.toastGroup
    if PresetUI.toastTween then PresetUI.toastTween:Cancel() end
    PresetUI.toastLabel.Text=message
    group.Visible=true
    local duration=if PresetUI.duration then PresetUI.duration() else .14
    group.GroupTransparency=if duration==0 then 0 else 1
    if duration>0 then PresetUI.toastTween=TweenService:Create(group,TweenInfo.new(duration),{GroupTransparency=0});PresetUI.toastTween:Play() end
    task.delay(2.4,function()
        if not Suite.Alive or serial~=PresetUI.toastSerial or not group.Parent then return end
        if duration==0 then group.Visible=false;return end
        PresetUI.toastTween=TweenService:Create(group,TweenInfo.new(duration),{GroupTransparency=1})
        PresetUI.toastTween:Play()
        task.delay(duration+.02,function()
            if Suite.Alive and serial==PresetUI.toastSerial and group.Parent then group.Visible=false end
        end)
    end)
end
local pages={}
local navButtons={}
local names={
    {"looks","Overview","GENERAL"},{"creator","Content Creator","GENERAL"},{"presets","My Presets","GENERAL"},{"recent","Recently Changed","GENERAL"},
    {"lighting","Lighting","RENDERING"},{"gi","Global Illumination","RENDERING"},
    {"color","Color Correction","RENDERING"},{"display","Display & Tone","RENDERING"},{"textures","Texture & Materials","RENDERING"},{"varnish","Reflection & Wet Surface","RENDERING"},{"water","Water & Light","RENDERING"},
    {"optics","Camera & Optics","RENDERING"},{"blur","Focus & Blur","RENDERING"},{"fog","Sky & Weather","RENDERING"},{"rain","Weather & Rain","RENDERING"},{"lens","Lens Effects","RENDERING"},{"shafts","Volumetric Lighting","RENDERING"},
    {"characters","Characters","RENDERING"},
    {"director","AI Visual Director","SYSTEM"},{"performance","Performance","SYSTEM"},{"appearance","Appearance","SYSTEM"},{"system","Settings","SYSTEM"},{"keybinds","Keybinds","SYSTEM"},{"diagnostics","Diagnostics","SYSTEM"}
}
PresetUI.groups={};PresetUI.sections={};PresetUI.holderIndex={}
do
    local lastGroup
    for index,item in ipairs(names)do
        local key,label,group=item[1],item[2],item[3]
        if group~=lastGroup then
            lastGroup=group
            local groupLabel=make("TextLabel",nav,{LayoutOrder=index*2-1,Size=UDim2.new(1,0,0,18),
                BackgroundTransparency=1,Text=group,TextColor3=sub,TextSize=10,
                Font=Enum.Font.BuilderSansMedium,TextXAlignment=Enum.TextXAlignment.Left})
            PresetUI.groups[group]=groupLabel
        end
        local btn=make("TextButton",nav,{
            Size=UDim2.new(1,0,0,32),BackgroundColor3=PresetUI.theme.sidebar,BackgroundTransparency=0,
            Text=label,LayoutOrder=index*2,Font=Enum.Font.BuilderSansMedium,TextSize=11,
            TextColor3=sub,AutoButtonColor=true,BorderSizePixel=0,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left
        })
        corner(btn,10)
        make("UIStroke",btn,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
        make("UIPadding",btn,{PaddingLeft=UDim.new(0,5),PaddingRight=UDim.new(0,5)})
        navButtons[key]=btn
        local page=make("ScrollingFrame",content,{
            Name=key,Position=UDim2.fromOffset(14,53),Size=UDim2.new(1,-28,1,-81),
            CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
            ScrollBarThickness=3,ScrollBarImageColor3=PresetUI.theme.border,
            BackgroundTransparency=1,BorderSizePixel=0,Visible=false
        })
        make("UIPadding",page,{PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,9),PaddingRight=UDim.new(0,6)})
        make("UIListLayout",page,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
        pages[key]=page
    end
end
PresetUI.noMatch=make("TextLabel",nav,{LayoutOrder=999,Size=UDim2.new(1,0,0,25),BackgroundTransparency=1,
    Text="No matching settings",TextColor3=sub,Font=Enum.Font.BuilderSans,TextSize=11,Visible=false})
function PresetUI.isBasicTab(name)
    return name=="looks" or name=="creator" or name=="presets" or name=="optics" or name=="blur" or name=="system" or name=="keybinds" or name=="appearance" or name=="recent" or name=="rain" or name=="lens"
end
function PresetUI.index(holder,label,row)
    local data=PresetUI.holderIndex[holder]
    if data then data.rows[row]=string.lower(label) end
end
function PresetUI.filter()
    local query=string.lower(PresetUI.search.Text):match("^%s*(.-)%s*$") or ""
    local shownGroups={}
    local count=0
    local first=nil
    for _,item in ipairs(names) do
        local key,label,group=item[1],item[2],item[3]
        local tabMatch=query=="" or string.find(string.lower(label.." "..group),query,1,true)~=nil
        local found=tabMatch
        for _,data in ipairs(PresetUI.sections[key] or {}) do
            local direct=false
            if query~="" then
                for _,keyword in pairs(data.rows) do
                    if string.find(keyword,query,1,true) then direct=true;break end
                end
            end
            local all=query=="" or (not direct and (tabMatch or string.find(data.keywords,query,1,true)~=nil))
            local matches=all
            for row,keyword in pairs(data.rows) do
                local hit=all or string.find(keyword,query,1,true)~=nil
                row.Visible=hit
                matches=matches or hit
            end
            for frame,columns in pairs(data.grids) do
                local n=0
                for _,child in ipairs(frame:GetChildren()) do
                    if child:IsA("TextButton") and child.Visible then n+=1 end
                end
                frame.Visible=n>0
                frame.Size=UDim2.new(1,0,0,math.ceil(n/columns)*40)
            end
            data.box.Visible=matches
            found=found or matches
        end
        local visible=found and (S.advancedUI or PresetUI.isBasicTab(key))
        navButtons[key].Visible=visible
        if visible then shownGroups[group]=true;count+=1;first=first or key end
    end
    for group,label in pairs(PresetUI.groups) do label.Visible=not PresetUI.compact and shownGroups[group]==true end
    PresetUI.noMatch.Visible=count==0
    return first
end
local function showTab(name)
    if not pages[name] or (not S.advancedUI and not PresetUI.isBasicTab(name)) then name="looks" end
    local previousTab=S.selectedTab
    S.selectedTab=name
    for key,page in pairs(pages) do
        local selected=key==name
        page.Visible=selected
        local button=navButtons[key]
        button.BackgroundColor3=if selected then blue else PresetUI.theme.sidebar
        button.TextColor3=if selected then dark else sub
    end
    for _,item in ipairs(names)do
        if item[1]==name then title.Text=item[2];break end
    end
    PresetUI.switch.Text=if S.advancedUI then "Advanced" else "Basic"
    PresetUI.switch.BackgroundColor3=if S.advancedUI then blue else PresetUI.theme.button
    PresetUI.switch.TextColor3=if S.advancedUI then dark else fg
    PresetUI.filter()
    if previousTab~=name and PresetUI.animate and main.Visible then
        pages[name].Position=UDim2.fromOffset(19,53)
        PresetUI.animate(pages[name],{Position=UDim2.fromOffset(14,53)})
    end
end
track(PresetUI.search:GetPropertyChangedSignal("Text"):Connect(function()
    nav.CanvasPosition=Vector2.zero
    for _,page in pairs(pages) do page.CanvasPosition=Vector2.zero end
    local first=PresetUI.filter()
    if first and (not navButtons[S.selectedTab] or not navButtons[S.selectedTab].Visible) then showTab(first) end
end))
track(PresetUI.switch.Activated:Connect(function()
    S.advancedUI=not S.advancedUI;showTab(S.selectedTab)
end))
for key,btn in pairs(navButtons)do
    track(btn.Activated:Connect(function()showTab(key)end))
end
local function section(page,label)
    local box=make("Frame",page,{
        Size=UDim2.new(1,-1,0,0),AutomaticSize=Enum.AutomaticSize.Y,
        BackgroundTransparency=1,BorderSizePixel=0
    })
    make("UIPadding",box,{PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,3),PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,1)})
    make("UIListLayout",box,{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
    make("TextLabel",box,{
        LayoutOrder=1,Size=UDim2.new(1,0,0,26),BackgroundTransparency=1,Text=label,
        Font=Enum.Font.BuilderSansMedium,TextSize=15,TextColor3=fg,TextXAlignment=Enum.TextXAlignment.Left,
        TextTruncate=Enum.TextTruncate.AtEnd
    })
    local holder=make("Frame",box,{
        LayoutOrder=2,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1
    })
    make("UIListLayout",holder,{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
    local data={box=box,keywords=string.lower(label),rows={},grids={}}
    PresetUI.sections[page.Name]=PresetUI.sections[page.Name] or {}
    table.insert(PresetUI.sections[page.Name],data);PresetUI.holderIndex[holder]=data
    return holder
end
local redraw={}
local activeSlider=nil
local function syncControls()
    if PresetUI.applyAppearance then PresetUI.applyAppearance() end
    for _,func in ipairs(redraw)do func()end
    if PresetUI.switch.Text~=(if S.advancedUI then "Advanced" else "Basic") then showTab(S.selectedTab) end
    if PresetUI.resize and (PresetUI.lastScale~=S.uiScale or PresetUI.lastWidth~=S.uiWidth or PresetUI.lastHeight~=S.uiHeight) then PresetUI.resize() end
    statusLabel.Text=string.format("%s  |  %s · %s",status,if Suite.V4.active() and S.quality=="Custom" then "V4 Custom" else S.quality,S.mode)
    PresetUI.syncCursor()
    PresetUI.notify(status)
    if not main.Visible then PresetUI.toastGroup.Visible=false end
    if PresetUI.updateLauncher then PresetUI.updateLauncher() end
    if Performance.draw then Performance.draw() end
end
local function changed(kind)
    if kind=="camera" or kind=="color" or kind=="materials" or kind=="char" or kind=="wet" or kind=="wetValues" or kind=="lighting" or kind=="fog" or kind=="gi" or kind=="optics" or kind=="weather" or kind=="weatherValues" or kind=="shaft" then
        S.quality="Custom"
    end
    if kind=="creatorLock" then
        local fx=gradeState.effect
        Suite.Creator.lock=if S.exposureLock then {ev=Lighting.ExposureCompensation,brightness=Lighting.Brightness,
            grade=if fx then {Brightness=fx.Brightness,Contrast=fx.Contrast,Saturation=fx.Saturation,TintColor=fx.TintColor} else nil} else nil
        if not S.exposureLock and S.enabled and S.lightingEnabled then applyLighting() end
    elseif kind=="uiInput" then
        PresetUI.syncCursor()
    elseif kind=="presentation" then
        if PresetUI.applyAppearance then PresetUI.applyAppearance() end
        saveContainer()
    elseif kind=="rain" or kind=="lens" then
        if not S.lensRainEnabled and Suite.LensRain then Suite.LensRain.reset() end
        -- Existing bounded wet-film maintenance handles wetness changes.
    elseif kind=="ui" then
        if PresetUI.resize then PresetUI.resize() end
    elseif kind=="materials" then
        if S.enabled and S.charEnabled then refreshKnownCharacters() else restoreCharacterOnly() end
        refreshLayers();task.spawn(scanWet)
        if S.enabled and S.lightingEnabled then applyLighting() end
    elseif kind=="freecamGate" then
        if not Suite.Creator.freecamArmed and Suite.Freecam then Suite.Freecam.stop("Freecam disarmed") end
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
        table.clear(Suite.Creator.samples);Suite.Creator.sampleIndex=0;Suite.Creator.p50=nil;Suite.Creator.p95=nil;Suite.Creator.p99=nil
        Performance.bad=0;Performance.good=0;Performance.resetWindow()
        if not S.adaptivePerformance then Performance.setTier(0) end
        if S.enabled and S.lightingEnabled then
            Performance.applyBloom();CameraEngine.sync();AtmosphereEngine.update(false)
        end
        if Performance.draw then Performance.draw() end
    elseif kind=="camera" then
        CameraEngine.sync()
        if CameraEngine.drawGuide then CameraEngine.drawGuide() end
    elseif kind=="gi" then
        if S.giEnabled and S.enabled and S.lightingEnabled then Suite.GI.reset();Suite.GI.update() else Suite.GI.reset() end
        gradeState.sync(Suite.GetModeProfile())
    elseif kind=="optics" then
        Suite.Optics.sync()
    elseif kind=="weather" or kind=="weatherValues" then
        if kind=="weatherValues" then S.weatherMode="Custom" end
        Suite.Weather.sync()
    elseif kind=="color" then
        gradeState.sync(Suite.GetModeProfile())
    elseif kind=="shaft" then
        Suite.Shafts.safeUpdate()
    elseif kind=="lighting" or kind=="fog" then
        if S.enabled and S.lightingEnabled then applyLighting()
        else restoreLighting() end
    end
    syncControls()
end
-- UI-only theme/motion state; never touches the scene's lighting or post effects.
PresetUI.metrics=setmetatable({},{__mode="k"})
PresetUI.tweens=setmetatable({},{__mode="k"})
PresetUI.recent={}
PresetUI.lastTheme="Dark"
function PresetUI.duration()
    if not main.Visible or S.uiMotion=="Performance" or Performance.level()>=2 then return 0 end
    return if S.uiMotion=="Premium" then .19 else .10
end
function PresetUI.animate(obj,props,style)
    local prior=PresetUI.tweens[obj]
    if prior then prior:Cancel();PresetUI.tweens[obj]=nil end
    local duration=PresetUI.duration()
    if duration==0 then for key,value in pairs(props) do obj[key]=value end;return end
    local tween=TweenService:Create(obj,TweenInfo.new(duration,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
    PresetUI.tweens[obj]=tween;tween:Play()
end
function PresetUI.buttonMotion(btn)
    track(btn.MouseEnter:Connect(function() PresetUI.animate(btn,{BackgroundTransparency=.13}) end))
    track(btn.MouseLeave:Connect(function() PresetUI.animate(btn,{BackgroundTransparency=0}) end))
    track(btn.Activated:Connect(function()
        if S.uiMotion~="Premium" or PresetUI.duration()==0 then return end
        local ripple=make("Frame",btn,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
            Size=UDim2.fromOffset(4,4),BackgroundColor3=Color3.new(.65,.65,.65),BackgroundTransparency=.65,BorderSizePixel=0,ZIndex=btn.ZIndex+1})
        corner(ripple,100);btn.ClipsDescendants=true
        TweenService:Create(ripple,TweenInfo.new(.25),{Size=UDim2.fromOffset(btn.AbsoluteSize.X*1.5,btn.AbsoluteSize.X*1.5),BackgroundTransparency=1}):Play()
        task.delay(.27,function() if ripple.Parent then ripple:Destroy() end end)
    end))
end
function PresetUI.record(key,label,old,row)
    if old==S[key] then return end
    for i=#PresetUI.recent,1,-1 do if PresetUI.recent[i].key==key then table.remove(PresetUI.recent,i) end end
    table.insert(PresetUI.recent,1,{key=key,label=label,tab=S.selectedTab,value=tostring(S[key]),row=row})
    if #PresetUI.recent>12 then table.remove(PresetUI.recent) end
end
function PresetUI.resetControl(row,key,label,kind,x)
    local btn=make("TextButton",row,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,x,.5,0),
        Size=UDim2.fromOffset(38,22),Text="Reset",TextSize=10,Font=Enum.Font.BuilderSans,TextColor3=sub,BackgroundColor3=PresetUI.theme.button,BorderSizePixel=0,AutoButtonColor=false})
    corner(btn,5);PresetUI.buttonMotion(btn)
    track(btn.Activated:Connect(function()
        local old=S[key];S[key]=PresetUI.defaults[key];PresetUI.record(key,label,old,row)
        if key=="uiWidth" or key=="uiHeight" then saveContainer() end
        if key=="enabled" then if S.enabled then S.quality="Custom";fullApply() else S.quality="Off";restoreAll() end
        else changed(kind) end
        syncControls()
    end))
    return btn
end
function PresetUI.applyAppearance()
    local theme=S.uiTheme
    if PresetUI.lastTheme~=theme then
        local old={dark,muted,PresetUI.theme.sidebar,PresetUI.theme.button,PresetUI.theme.border,fg,sub,blue}
        local rgb=if theme=="AMOLED" then {0,9,4,19,37,247,163,255} elseif theme=="Glass" then {25,36,30,48,67,248,180,255} elseif theme=="Soft Gray" then {28,42,35,53,76,245,188,255} else {16,26,20,34,49,245,165,255}
        local colors={}
        for i,n in ipairs(rgb) do colors[i]=Color3.fromRGB(n,n,n) end
        for _,obj in ipairs(gui:GetDescendants()) do
            for _,prop in ipairs({"BackgroundColor3","TextColor3","Color","ScrollBarImageColor3"}) do
                local ok,val=pcall(function() return obj[prop] end)
                if ok then for i,c in ipairs(old) do if val==c then pcall(function() obj[prop]=colors[i] end);break end end end
            end
        end
        dark,muted,PresetUI.theme.sidebar,PresetUI.theme.button,PresetUI.theme.border,fg,sub,blue=table.unpack(colors)
        main.BackgroundTransparency=if theme=="Glass" then .22 else 0
        topbar.BackgroundTransparency=if theme=="Glass" then .28 else 0
        sidebar.BackgroundTransparency=if theme=="Glass" then .25 else 0
        content.BackgroundColor3=dark;content.BackgroundTransparency=if theme=="Glass" then .70 else 1
        PresetUI.lastTheme=theme
    end
    if PresetUI.lastCompact~=S.uiCompact then
        for row,m in pairs(PresetUI.metrics) do
            row.Size=UDim2.new(1,0,0,if S.uiCompact then m.compact else m.normal)
            if m.track then m.track.Position=UDim2.fromOffset(12,if S.uiCompact then 43 else 53) end
        end
        PresetUI.lastCompact=S.uiCompact
    end
end
local function rowButton(holder,label,callback,tint)
    local btn=make("TextButton",holder,{
        Size=UDim2.new(1,0,0,34),BackgroundColor3=tint or PresetUI.theme.button,
        Text=label,Font=Enum.Font.BuilderSansMedium,TextSize=13,
        TextColor3=fg,BorderSizePixel=0,AutoButtonColor=false
    })
    corner(btn,10)
    make("UIStroke",btn,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    PresetUI.index(holder,label,btn)
    track(btn.Activated:Connect(callback))
    PresetUI.buttonMotion(btn)
    return btn
end
local function toggle(holder,label,key,kind)
    local row=make("Frame",holder,{Size=UDim2.new(1,0,0,54),BackgroundColor3=muted,BorderSizePixel=0})
    PresetUI.index(holder,label,row)
    corner(row,12)
    make("UIStroke",row,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    make("TextLabel",row,{
        Position=UDim2.fromOffset(10,0),Size=UDim2.new(1,-117,1,0),Text=label,
        BackgroundTransparency=1,TextColor3=fg,TextWrapped=true,
        Font=Enum.Font.BuilderSansMedium,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left
    })
    local btn=make("TextButton",row,{
        Size=UDim2.fromOffset(43,30),AnchorPoint=Vector2.new(1,.5),
        Position=UDim2.new(1,-10,.5,0),Text="",AutoButtonColor=false,BorderSizePixel=0,
        TextSize=12,Font=Enum.Font.BuilderSansMedium
    })
    corner(btn,10)
    make("UIStroke",btn,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    PresetUI.metrics[row]={normal=54,compact=40}
    PresetUI.resetControl(row,key,label,kind,-61)
    PresetUI.buttonMotion(btn)
    local function draw()
        local on=S[key]
        btn.Text=if on then "ON" else "OFF"
        btn.BackgroundColor3=if on then blue else PresetUI.theme.button
        btn.TextColor3=if on then dark else sub
    end
    redraw[#redraw+1]=draw
    track(btn.Activated:Connect(function()
        local old=S[key];S[key]=not S[key];PresetUI.record(key,label,old,row)
        if PresetUI.duration()>0 then btn.Size=UDim2.fromOffset(39,27);PresetUI.animate(btn,{Size=UDim2.fromOffset(43,30)},Enum.EasingStyle.Back) end
        if key=="enabled" then
            if S.enabled then S.quality="Custom";fullApply()
            else S.quality="Off";restoreAll() end
        else changed(kind) end
        syncControls()
    end))
    draw()
end
local function slider(holder,label,key,minValue,maxValue,kind)
    local row=make("Frame",holder,{Size=UDim2.new(1,0,0,76),BackgroundColor3=muted,BorderSizePixel=0})
    corner(row,12);make("UIStroke",row,{Color=PresetUI.theme.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    PresetUI.index(holder,label,row)
    make("TextLabel",row,{
        Position=UDim2.fromOffset(10,6),Size=UDim2.new(1,-142,0,32),Text=label,TextWrapped=true,
        BackgroundTransparency=1,TextColor3=fg,
        Font=Enum.Font.BuilderSansMedium,TextSize=13,
        TextXAlignment=Enum.TextXAlignment.Left
    })
    local numeric=make("TextBox",row,{
        Size=UDim2.fromOffset(76,25),AnchorPoint=Vector2.new(1,0),
        Position=UDim2.new(1,-10,0,10),Text="",ClearTextOnFocus=false,
        BackgroundColor3=PresetUI.theme.button,BackgroundTransparency=0,BorderSizePixel=0,
        TextColor3=fg,Font=Enum.Font.BuilderSansMedium,TextSize=12,
        TextXAlignment=Enum.TextXAlignment.Center
    })
    corner(numeric,5)
    make("UIStroke",numeric,{Thickness=1,Color=PresetUI.theme.border,Transparency=0})
    local trackFrame=make("Frame",row,{
        Position=UDim2.fromOffset(12,53),Size=UDim2.new(1,-24,0,8),
        BackgroundColor3=PresetUI.theme.border,BorderSizePixel=0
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
    PresetUI.metrics[row]={normal=76,compact=64,track=trackFrame}
    local reset=PresetUI.resetControl(row,key,label,kind,-91);reset.Position=UDim2.new(1,-91,0,22)
    track(hit.MouseEnter:Connect(function() PresetUI.animate(knob,{Size=UDim2.fromOffset(19,19)}) end))
    track(hit.MouseLeave:Connect(function() PresetUI.animate(knob,{Size=UDim2.fromOffset(15,15)}) end))
    local dragOld=S[key]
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
        if commit then PresetUI.record(key,label,dragOld,row);if key=="uiWidth" or key=="uiHeight" then saveContainer() end end
        if commit or ((kind=="color" or kind=="camera") and now-lastApply>=.12) then
            lastApply=now;changed(kind)
        end
    end
    track(numeric.FocusLost:Connect(function()
        local value=tonumber(numeric.Text)
        if value and value==value and math.abs(value)<math.huge then
            local old=S[key];S[key]=clamp(value,minValue,maxValue);PresetUI.record(key,label,old,row)
            if key=="uiWidth" or key=="uiHeight" then saveContainer() end
            changed(kind)
        end
        numeric.Text=string.format("%.3f",S[key])
        draw()
    end))
    track(hit.InputBegan:Connect(function(input)
        if activeSlider then return end
        local typ=input.UserInputType
        if typ==Enum.UserInputType.Touch or typ==Enum.UserInputType.MouseButton1 then
            dragOld=S[key]
            activeSlider={input=input,touch=typ==Enum.UserInputType.Touch,
                callback=setX,page=pages[S.selectedTab],commit=function() PresetUI.record(key,label,dragOld,row);changed(kind) end}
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
    PresetUI.holderIndex[holder].grids[frame]=columns
    for index,label in ipairs(values)do
        local btn=make("TextButton",frame,{
            Size=UDim2.new(1/columns,-7,0,34),
            BackgroundColor3=muted,
            Text=label,TextColor3=fg,
            Font=Enum.Font.BuilderSansMedium,TextSize=12,
            LayoutOrder=index,AutoButtonColor=false
        })
        corner(btn,10)
        PresetUI.index(holder,label,btn)
        local function draw()
            local on=S[field]==label
            btn.BackgroundColor3=if on then blue else PresetUI.theme.button
            btn.TextColor3=if on then dark else fg
            btn.BackgroundTransparency=0
        end
        redraw[#redraw+1]=draw
        PresetUI.buttonMotion(btn)
        track(btn.Activated:Connect(function()
            local old=S[field];callback(label);PresetUI.record(field,label,old,btn)
            syncControls()
        end))
        draw()
    end
end
local looks=section(pages.looks,"QUALITY PROFILES")
optionGrid(looks,QUALITY_ORDER,"quality",applyQuality,2)
if Suite.V4.allowed() then
    PresetUI.v4=section(pages.looks,"CINEMATIC REFERENCE V4")
    rowButton(PresetUI.v4,"Apply Reference V4",function() applyQuality(Suite.V4.name);syncControls() end)
    make("TextLabel",PresetUI.v4,{Size=UDim2.new(1,0,0,44),BackgroundTransparency=1,TextWrapped=true,
        Font=Enum.Font.BuilderSans,TextSize=11,TextColor3=sub,TextXAlignment=Enum.TextXAlignment.Left,
        Text="Apply the V4 profile first. Material-preserving gloss, estimated exposure and restrained bloom."})
    toggle(PresetUI.v4,"V4 Dynamic Exposure","v4ExposureEnabled","lighting")
    slider(PresetUI.v4,"V4 Exposure Adaptation","v4ExposureStrength",0,1,"lighting")
    slider(PresetUI.v4,"V4 Wet Material Response","v4WetResponse",0,1,"wetValues")
    slider(PresetUI.v4,"V4 Bloom Adaptation","v4BloomResponse",0,1,"lighting")
end
local timeOptions=section(pages.looks,"TIME & SCENE MODES")
optionGrid(timeOptions,MODE_ORDER,"mode",applyMode,3)
PresetUI.cinematic=section(pages.looks,"CINEMATIC LIGHTING • 20 LOOKS")
optionGrid(PresetUI.cinematic,Suite.CinematicOrder,"mode",applyMode,2)
slider(PresetUI.cinematic,"Cinematic Strength","cinematicStrength",0,1,"lighting")
rowButton(PresetUI.cinematic,"Reset cinematic look",function()
    S.cinematicStrength=1;applyMode("Auto");syncControls()
end)
make("TextLabel",PresetUI.cinematic,{Size=UDim2.new(1,0,0,48),BackgroundTransparency=1,TextWrapped=true,
    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Font=Enum.Font.BuilderSans,
    TextSize=11,TextColor3=sub,Text="Native scene looks; portrait direction, bounce, practical & volumetric are approximations. Strength 0 returns Auto grading."})
PresetUI.quick=section(pages.looks,"QUICK CONTROLS")
toggle(PresetUI.quick,"Visual Suite","enabled","system")
toggle(PresetUI.quick,"Smart Color Correction","smartCorrectionEnabled","color")
rowButton(PresetUI.quick,"Cinematic Balanced FX",function()
    if not S.enabled or not S.lightingEnabled then status="Aktifkan suite dan lighting dahulu";syncControls();return end
    S.giEnabled=true;S.giMode="Balanced";S.giStrength=.55;S.giColorBleed=.65;S.giLocalLights=false
    S.lensFlareEnabled=true;S.lensFlareStrength=.35;S.motionBlurEnabled=false
    S.adaptivePerformance=true;S.performanceScaleOptics=true
    changed("gi");changed("optics");status="Balanced FX applied";syncControls()
end)
rowButton(PresetUI.quick,"Open Global Illumination",function() S.advancedUI=true;PresetUI.search.Text="";showTab("gi");syncControls() end)
rowButton(PresetUI.quick,"Open Camera & Optics",function() S.advancedUI=true;PresetUI.search.Text="";showTab("optics");syncControls() end)
rowButton(PresetUI.quick,"Open AI Visual Director",function() S.advancedUI=true;PresetUI.search.Text="";showTab("director");syncControls() end)
rowButton(PresetUI.quick,"Open Volumetric Lighting",function() S.advancedUI=true;PresetUI.search.Text="";showTab("shafts");syncControls() end)
rowButton(PresetUI.quick,"Open Display & Tone",function() S.advancedUI=true;PresetUI.search.Text="";showTab("display");syncControls() end)
rowButton(PresetUI.quick,"Open Smart Correction",function() S.advancedUI=true;PresetUI.search.Text="";showTab("color");syncControls() end)
rowButton(PresetUI.quick,"Open Weather / Sun & Moon",function() S.advancedUI=true;PresetUI.search.Text="";showTab("fog");syncControls() end)
toggle(PresetUI.quick,"Adaptive Performance","adaptivePerformance","performance")
toggle(PresetUI.quick,"Wet Reflections","varnishEnabled","wet")
toggle(PresetUI.quick,"Atmosphere","fogEnabled","fog")
rowButton(PresetUI.quick,"Open Focus & Blur",function() PresetUI.search.Text="";showTab("blur");syncControls() end)
toggle(PresetUI.quick,"Depth of Field","dofEnabled","camera")
slider(PresetUI.quick,"Character Gloss","charReflectance",0,1,"char")
slider(PresetUI.quick,"Brightness","brightness",.5,4,"lighting")

local a=section(pages.characters,"ORIGINAL CHARACTER GLOSS")
toggle(a,"Character Glossy (Player & NPC)","charEnabled","char")
slider(a,"Gloss Strength / Reflectance","charReflectance",0,1,"char")
slider(a,"Director accessory cap (0 = legacy)","directorGloss",0,.25,"char")
toggle(a,"Glossy Accessories","shinyAccessories","char")
toggle(a,"Glossy Head (skin / mesh)","shinyHead","char")
toggle(a,"Glossy Hair","shinyHair","char")
toggle(a,"Glossy Head Accessories (hats / face)","shinyHeadAccessories","char")
PresetUI.enhancedGloss=section(pages.characters,"ENHANCED CHARACTER GLOSS")
toggle(PresetUI.enhancedGloss,"Material-preserving enhanced gloss","enhancedCharGloss","char")
slider(PresetUI.enhancedGloss,"Body gloss","glossBodyWeight",0,1,"char")
slider(PresetUI.enhancedGloss,"Accessory / hat gloss","glossAccessoryWeight",0,1,"char")
slider(PresetUI.enhancedGloss,"Hair gloss (if enabled)","glossHairWeight",0,1,"char")
slider(PresetUI.enhancedGloss,"Head gloss (if enabled)","glossHeadWeight",0,1,"char")
rowButton(PresetUI.enhancedGloss,"Enhanced Gloss preset",function()
    S.enhancedCharGloss=true;S.charReflectance=.72;S.directorGloss=0
    changed("char");status="Enhanced gloss";syncControls()
end)
if Suite.V4.allowed() then
    slider(a,"V4 Body Gloss Weight","v4GlossBody",0,1,"char")
    slider(a,"V4 Accessory Gloss Weight","v4GlossAccessory",0,1,"char")
    slider(a,"V4 Hair Gloss Weight","v4GlossHair",0,1,"char")
end
rowButton(a,"Reset Original 0.3",function()
    S.enhancedCharGloss=false;S.charReflectance=.3
    changed("char");status="Original gloss 0.3";syncControls()
end)
rowButton(a,"Strong Gloss 0.5",function()
    S.charReflectance=.5
    changed("char");status="Gloss 0.5";syncControls()
end,PresetUI.theme.button)
rowButton(a,"Terapkan ke seluruh karakter",function()
    scanCharacters();status="Karakter diperbarui";syncControls()
end)

local b=section(pages.varnish,"ADVANCED REFLECTION ENGINE")
toggle(b,"Smart Map Materials","smartMaterials","wetValues")
PresetUI.textureSection=section(pages.textures,"TEXTURE PRESERVATION & CLARITY")
make("TextLabel",PresetUI.textureSection,{Size=UDim2.new(1,0,0,58),BackgroundTransparency=1,TextWrapped=true,TextColor3=sub,Font=Enum.Font.BuilderSans,TextSize=12,Text="Preserve authored materials, textures and PBR. Clarity adjusts global contrast only; no native sharpening, upscaling or new texture resolution."})
toggle(PresetUI.textureSection,"Preserve original textures & materials","preserveTextures","materials")
toggle(PresetUI.textureSection,"Map Visual Fidelity","visualFidelity","wetValues")
slider(PresetUI.textureSection,"Wet coating detail preservation","textureDetail",0,1,"wetValues")
slider(PresetUI.textureSection,"Natural specular balance","specularBalance",0,1,"wetValues")
slider(PresetUI.textureSection,"Clarity (contrast approximation)","clarityStrength",0,1,"color")
rowButton(PresetUI.textureSection,"Reset Texture & Materials",function()
    for _,key in ipairs({"preserveTextures","visualFidelity","textureDetail","specularBalance","clarityStrength"}) do S[key]=PresetUI.defaults[key] end
    changed("materials")
end)
toggle(b,"Aktifkan lapisan basah","varnishEnabled","wet")
toggle(b,"Wet Overlay (off = native only)","wetFilmEnabled","wet")
optionGrid(b,{"Original V9","Original V10","Adaptive","V9 Enhanced"},"wetMode",function(mode)
    if Suite.V4.active() and mode~="Adaptive" then status="V4 uses Adaptive wet mode; select another quality first";syncControls();return end
    S.wetMode=mode
    S.varnishEnabled=true;S.wetFilmEnabled=true
    if mode~="Adaptive" then
        S.overlayReflectance=.01;S.overlayTransparency=.85;S.wetStrength=1
        S.applyToFloors=true;S.applyToWalls=mode=="Original V10" or mode=="V9 Enhanced";S.applyToNamedObjects=true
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
PresetUI.enhancedMap=section(pages.varnish,"V9 ENHANCED OBJECT COVERAGE")
toggle(PresetUI.enhancedMap,"Trees / leaves / plants","enhancedVegetation","wet")
toggle(PresetUI.enhancedMap,"Wood objects","enhancedWood","wet")
toggle(PresetUI.enhancedMap,"Metal objects","enhancedMetal","wet")
toggle(PresetUI.enhancedMap,"Other decoration","enhancedDecor","wet")
slider(PresetUI.enhancedMap,"Native object gloss","enhancedMapGloss",0,1,"wetValues")
slider(PresetUI.enhancedMap,"Foliage gloss","foliageGloss",0,1,"wetValues")
slider(PresetUI.enhancedMap,"Wood gloss","woodGloss",0,1,"wetValues")
slider(PresetUI.enhancedMap,"Metal gloss","metalGloss",0,1,"wetValues")
slider(PresetUI.enhancedMap,"Decoration gloss","decorGloss",0,1,"wetValues")
PresetUI.display=section(pages.display,"DISPLAY LOOK")
optionGrid(PresetUI.display,{"Off","Natural OLED","AMOLED Premium","Cinema Cool"},"displayLook",function(name)
    S.displayLook=name;changed("color")
end,2)
slider(PresetUI.display,"Display strength","displayStrength",0,1,"color")
slider(PresetUI.display,"Shadow detail protection","displayShadowGuard",0,1,"color")
toggle(PresetUI.display,"Respect authored color correction","respectSceneColor","color")
make("TextLabel",PresetUI.display,{Size=UDim2.new(1,0,0,46),BackgroundTransparency=1,TextWrapped=true,TextColor3=sub,Font=Enum.Font.BuilderSans,TextSize=12,Text="Color grade only. Authored color correction and exposure lock retain priority; no HDR or panel changes."})
PresetUI.shafts=section(pages.shafts,"WORLD-SPACE LIGHT SHAFTS")
toggle(PresetUI.shafts,"3D Light Shafts","shaftEnabled","shaft")
toggle(PresetUI.shafts,"Detect named glass windows","shaftAutoWindows","shaft")
slider(PresetUI.shafts,"Shaft intensity","shaftIntensity",0,1,"shaft")
slider(PresetUI.shafts,"Edge softness","shaftSoftness",0,1,"shaft")
slider(PresetUI.shafts,"Beam length (studs)","shaftLength",8,100,"shaft")
slider(PresetUI.shafts,"Visibility distance (studs)","shaftDistance",30,250,"shaft")
slider(PresetUI.shafts,"Max source budget","shaftBudget",1,12,"shaft")
rowButton(PresetUI.shafts,"Soft Cinematic",function()
    S.shaftEnabled=true;S.shaftSoftness=.9;S.shaftIntensity=.42;S.shaftLength=48;changed("shaft")
end)
rowButton(PresetUI.shafts,"Defined Light Shafts",function()
    S.shaftEnabled=true;S.shaftSoftness=.15;S.shaftIntensity=.65;S.shaftLength=55;changed("shaft")
end)
make("TextLabel",PresetUI.shafts,{Size=UDim2.new(1,0,0,48),BackgroundTransparency=1,TextWrapped=true,TextColor3=sub,Font=Enum.Font.BuilderSans,TextSize=12,Text="Beam-layer approximation; eligible glass windows or authored XWM_SunShaft markers. Native Sun Rays remain independent."})
PresetUI.shaftStatus=make("TextLabel",PresetUI.shafts,{Size=UDim2.new(1,0,0,25),BackgroundTransparency=1,TextColor3=sub,Text="Sources: 0",Font=Enum.Font.BuilderSans,TextSize=12})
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
end,PresetUI.theme.danger)

PresetUI.gi=section(pages.gi,"ADAPTIVE INDIRECT LIGHT / GI SIMULATION")
toggle(PresetUI.gi,"Indirect Color / GI","giEnabled","gi")
optionGrid(PresetUI.gi,Suite.GIOrder,"giMode",function(name) S.giMode=name;S.giEnabled=true;changed("gi") end,2)
slider(PresetUI.gi,"Indirect Strength","giStrength",0,1,"gi")
slider(PresetUI.gi,"Color Bleeding","giColorBleed",0,1,"gi")
slider(PresetUI.gi,"Indirect Color Response","giResponse",0,1,"gi")
slider(PresetUI.gi,"Sample Distance","giDistance",12,64,"gi")
toggle(PresetUI.gi,"Local Bounce Lights (owned places only)","giLocalLights","gi")
slider(PresetUI.gi,"Bounce Light Range","giLightRange",6,24,"gi")
rowButton(PresetUI.gi,"Reset GI",function()
    for _,key in ipairs(Suite.GIFields) do S[key]=PresetUI.defaults[key] end
    changed("gi");status="GI reset";syncControls()
end)
PresetUI.giStatus=make("TextLabel",PresetUI.gi,{Size=UDim2.new(1,0,0,52),BackgroundTransparency=1,TextWrapped=true,
    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Font=Enum.Font.BuilderSans,TextSize=11,TextColor3=sub})
function Suite.GI.draw()
    if not PresetUI.giStatus or not PresetUI.giStatus.Parent then return end
    local mode=if Suite.GI.localAuthorized() then "Owner-local lights available" else "Color-only (no added world lights)"
    local diag=Suite.GIDiagnostics
    local counts=if diag then string.format(" | %d/%d samples | %d lights",diag.ValidSamples,diag.Budget,diag.ActiveLights) else " | budget "..Suite.GI.budget()
    local response=if diag then string.format(" | tint %.1f%%",100*(diag.MaxChannelAttenuation or 0)) else ""
    local grade=if diag and diag.GradeApplied then "Suite grade active" else "No active suite grade"
    PresetUI.giStatus.Text=mode..counts..response.."\n"..grade.." • tint is not physical GI."
end
redraw[#redraw+1]=Suite.GI.draw
PresetUI.fx=section(pages.optics,"LENS FLARE")
toggle(PresetUI.fx,"Sun Lens Flare","lensFlareEnabled","optics")
slider(PresetUI.fx,"Flare Strength","lensFlareStrength",0,1,"optics")
slider(PresetUI.fx,"Flare Size","lensFlareSize",.25,1.5,"optics")
PresetUI.motion=section(pages.blur,"MOTION BLUR • WHOLE FRAME")
PresetUI.motion.Parent.LayoutOrder=2
make("TextLabel",PresetUI.motion,{LayoutOrder=0,Size=UDim2.new(1,0,0,44),BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub,Text="Camera turns soften the whole frame, including the avatar. Strength and Maximum Blur control intensity; Smoothness controls fade time."})
toggle(PresetUI.motion,"Camera Motion Blur","motionBlurEnabled","optics")
slider(PresetUI.motion,"Motion Blur Strength","motionBlurStrength",0,1,"optics")
slider(PresetUI.motion,"Maximum Blur (pixels)","motionBlurMax",0,8,"optics")
slider(PresetUI.motion,"Blur Smoothness (fade time)","motionBlurSmoothness",0,1,"optics")
rowButton(PresetUI.motion,"Reset Motion Blur",function()
    S.motionBlurEnabled=false;S.motionBlurStrength=PresetUI.defaults.motionBlurStrength;S.motionBlurMax=PresetUI.defaults.motionBlurMax;S.motionBlurSmoothness=PresetUI.defaults.motionBlurSmoothness
    changed("optics");status="Motion blur reset";syncControls()
end)
rowButton(PresetUI.fx,"Subtle Flare + Motion Blur",function()
    S.lensFlareEnabled=true;S.motionBlurEnabled=true;S.lensFlareStrength=.35;S.motionBlurStrength=.32;S.motionBlurMax=4
    changed("optics");status="Subtle optics applied";syncControls()
end)
rowButton(PresetUI.fx,"Reset Optics",function()
    for _,key in ipairs(Suite.OpticsFields) do S[key]=PresetUI.defaults[key] end
    changed("optics");status="Optics reset";syncControls()
end)
make("TextLabel",PresetUI.fx,{Size=UDim2.new(1,0,0,42),BackgroundTransparency=1,TextWrapped=true,
    TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,TextSize=11,TextColor3=sub,
    Text="Sun glare is a procedural optical effect. Motion Blur is separate in Focus & Blur and affects the whole frame."})
PresetUI.smart=section(pages.color,"SMART COLOR CORRECTION")
toggle(PresetUI.smart,"Smart Correction (scene-aware)","smartCorrectionEnabled","color")
optionGrid(PresetUI.smart,Suite.SmartLookOrder,"smartLook",function(name)
    S.smartLook=name;S.smartCorrectionEnabled=true;changed("color")
end,2)
slider(PresetUI.smart,"Correction Strength","smartStrength",0,1,"color")
slider(PresetUI.smart,"Highlight / Tone Balance","smartTone",0,1,"color")
slider(PresetUI.smart,"Color Cast Control","smartColor",0,1,"color")
slider(PresetUI.smart,"Preserve Scene & Cinematic Mood","smartPreserve",0,1,"color")
rowButton(PresetUI.smart,"Reset Smart Correction",function()
    for _,key in ipairs({"smartCorrectionEnabled","smartLook","smartStrength","smartTone","smartColor","smartPreserve"}) do S[key]=PresetUI.defaults[key] end
    changed("color");status="Smart correction reset";syncControls()
end)
make("TextLabel",PresetUI.smart,{Size=UDim2.new(1,0,0,48),BackgroundTransparency=1,TextWrapped=true,
    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,
    Font=Enum.Font.BuilderSans,TextSize=11,TextColor3=sub,
    Text="Scene-aware metadata correction, not AI inference or actual image upscaling. Respects existing map color effects by default."})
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
end,PresetUI.theme.button)
slider(c,"Highlight Protection","highlightProtection",0,1,"lighting")
slider(c,"Highlight Softness","highlightSoftness",0,1,"lighting")
slider(c,"Environment Specular","envSpecular",0,1,"lighting")
slider(c,"Environment Diffuse","envDiffuse",0,1,"lighting")
slider(c,"Bloom","bloomIntensity",0,.4,"lighting")
slider(c,"Bloom Radius","bloomSize",0,56,"lighting")
slider(c,"Bloom Threshold","bloomThreshold",.5,2,"lighting")
PresetUI.waterSection=section(pages.water,"WATER & LIGHT INTERACTION")
make("TextLabel",PresetUI.waterSection,{Size=UDim2.new(1,0,0,66),BackgroundTransparency=1,TextWrapped=true,TextColor3=sub,Font=Enum.Font.BuilderSans,TextSize=12,Text="Preserve native water by default. Water Light Guard reduces added global bloom/rays when sampled water is visible and clips light shafts at water. Native post effects do not support per-pixel water masks."})
toggle(PresetUI.waterSection,"Water Light Guard","waterLightGuard","lighting")
slider(PresetUI.waterSection,"Water highlight / shaft protection","waterGuardStrength",0,1,"lighting")
toggle(PresetUI.waterSection,"Override terrain water properties","waterOverride","lighting")
slider(PresetUI.waterSection,"Water reflection (override only)","terrainWaterReflectance",0,1,"lighting")
slider(PresetUI.waterSection,"Water transparency (override only)","terrainWaterTransparency",0,1,"lighting")
slider(PresetUI.waterSection,"Wave size (override only)","terrainWaterWaveSize",0,1,"lighting")
slider(PresetUI.waterSection,"Wave speed (override only)","terrainWaterWaveSpeed",0,40,"lighting")
PresetUI.waterStatus=make("TextLabel",PresetUI.waterSection,{Size=UDim2.new(1,0,0,38),BackgroundTransparency=1,TextWrapped=true,TextColor3=sub,Font=Enum.Font.BuilderSans,TextSize=11})
rowButton(PresetUI.waterSection,"Restore original water",function()
    S.waterOverride=false;S.waterLightGuard=true;S.waterGuardStrength=PresetUI.defaults.waterGuardStrength;changed("lighting")
end)
rowButton(c,"Terapkan pencahayaan",function()
    applyLighting();status="Pencahayaan diperbarui";syncControls()
end)

local colorSection=section(pages.color,"INTELLIGENT COLOR CORRECTION")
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
    for _,key in ipairs({"smartCorrectionEnabled","smartLook","smartStrength","smartTone","smartColor","smartPreserve"}) do S[key]=PresetUI.defaults[key] end
    S.colorCorrectionEnabled=true;S.respectSceneColor=true
    S.adaptiveGrade=true;S.adaptiveStrength=.75
    S.autoWhiteBalance=true;S.whiteBalanceStrength=.45
    S.colorTemperature=6500;S.colorTint=0
    S.naturalSaturation=.65;S.gradeHighlight=.60;S.gradeShadow=.50
    S.colorSmoothness=.60;S.ccBrightness=0;S.contrast=.10;S.saturation=.055
    changed("color")
    status="Color grading kembali ke default";syncControls()
end,PresetUI.theme.button)

if Suite.FreecamAllowed() then
    PresetUI.freecamSection=section(pages.optics,"CINEMATIC FREECAM")
    do
        local arm=rowButton(PresetUI.freecamSection,"Enable Freecam • OFF",function()
            Suite.Creator.freecamArmed=not Suite.Creator.freecamArmed
            if not Suite.Creator.freecamArmed and Suite.Freecam then Suite.Freecam.stop("Freecam disarmed") end
            status=if Suite.Creator.freecamArmed then "Freecam enabled for this session" else "Freecam shortcuts disabled"
            syncControls()
        end)
        redraw[#redraw+1]=function()
            arm.Text=if Suite.Creator.freecamArmed then "Enable Freecam • ON" else "Enable Freecam • OFF"
            arm.BackgroundColor3=if Suite.Creator.freecamArmed then blue else PresetUI.theme.button
            arm.TextColor3=if Suite.Creator.freecamArmed then dark else fg
        end
    end
    rowButton(PresetUI.freecamSection,"Start / Stop • enabled only",function() Suite.Freecam.toggle() end)
    rowButton(PresetUI.freecamSection,"Release Suite Camera",function() Suite.Freecam.stop("Suite camera released");syncControls() end)
    slider(PresetUI.freecamSection,"Camera Travel Speed","freecamSpeed",4,64,"freecam")
    slider(PresetUI.freecamSection,"Movement Smoothness","freecamSmoothness",0,1,"freecam")
    slider(PresetUI.freecamSection,"Camera FOV","freecamFov",20,100,"freecam")
    slider(PresetUI.freecamSection,"Mouse Sensitivity","freecamSensitivity",.1,1,"freecam")
    rowButton(PresetUI.freecamSection,"Wide Cinematic Shot",function()
        S.freecamSpeed=22;S.freecamFov=72;S.freecamSmoothness=.78;CameraEngine.setProfile("Photography");syncControls()
    end)
    rowButton(PresetUI.freecamSection,"Portrait / Slow Tracking",function()
        S.freecamSpeed=9;S.freecamFov=40;S.freecamSmoothness=.82;CameraEngine.setProfile("Portrait");syncControls()
    end)
    rowButton(PresetUI.freecamSection,"Neutral Camera Settings",function()
        S.freecamSpeed=24;S.freecamFov=60;S.freecamSmoothness=.68;S.freecamSensitivity=.55
        CameraEngine.setProfile(nil);syncControls()
    end)
    make("TextLabel",PresetUI.freecamSection,{Size=UDim2.new(1,0,0,48),BackgroundTransparency=1,
        TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub,
        Text="Enable manually before using shortcuts. If the game already owns the camera, Suite will not take control. Built-in shortcuts can still conflict while enabled."})
end
local focusSection=section(pages.blur,"DEPTH OF FIELD • SELECTIVE DISTANCE BLUR")
focusSection.Parent.LayoutOrder=1
make("TextLabel",focusSection,{LayoutOrder=0,Size=UDim2.new(1,0,0,62),BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub,Text="DOF blurs by distance, not object mask. Avatar protection expands the sharp zone and suppresses suite whole-frame blur when the avatar is visible. Rack focus intentionally moves focus."})
toggle(focusSection,"Depth of Field (DOF)","dofEnabled","camera")
toggle(focusSection,"Auto Focus","cameraAutoFocus","camera")
toggle(focusSection,"Prioritize local avatar (Auto Focus)","focusLocalAvatar","camera")
toggle(focusSection,"Protect avatar from blur","protectAvatarFocus","camera")
toggle(focusSection,"Adaptive Depth of Field","cameraAdaptiveDOF","camera")
slider(focusSection,"Focus Speed","focusSpeed",0,1,"camera")
slider(focusSection,"Focus Range (studs)","focusRange",20,200,"camera")
slider(focusSection,"Manual / Fallback Distance","dofFocusDistance",1,200,"camera")
slider(focusSection,"In-Focus Radius (studs)","dofInFocusRadius",0,100,"camera")
slider(focusSection,"Near Blur (foreground)","dofNearIntensity",0,1,"camera")
slider(focusSection,"Far Blur (background)","dofFarIntensity",0,1,"camera")
PresetUI.focusStatus=make("TextLabel",focusSection,{Size=UDim2.new(1,0,0,36),BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub,Text="Focus: off"})
rowButton(focusSection,"Sharp Avatar / Soft Background",function()
    S.dofEnabled=true;S.cameraAutoFocus=true;S.focusLocalAvatar=true;S.cameraAdaptiveDOF=false
    S.dofInFocusRadius=5;S.dofNearIntensity=0;S.dofFarIntensity=.25
    S.motionBlurEnabled=false;Suite.Optics.resetMotion();CameraEngine.setProfile(nil)
    changed("camera");status="Avatar focus • whole-frame blur off";syncControls()
end)
rowButton(focusSection,"Disable Suite Blur",function()
    S.dofEnabled=false;S.motionBlurEnabled=false;Suite.Creator.rack=nil;CameraEngine.setProfile(nil)
    changed("camera");changed("optics");status="Suite blur disabled";syncControls()
end)
PresetUI.photo=section(pages.optics,"PHOTO MODES & FRAMING")
toggle(PresetUI.photo,"Framing Guides","cameraGuides","camera")
rowButton(PresetUI.photo,"Portrait Mode (4:5 guide)",function()
    if not S.enabled or not S.lightingEnabled then
        status="Aktifkan suite dan lighting dahulu";syncControls();return
    end
    S.verticalGuide=false;CameraEngine.setProfile("Portrait")
    PresetUI.setMenuOpen(false)
    status="Portrait mode aktif";syncControls()
end)
rowButton(PresetUI.photo,"Photography Mode (2.39:1 guide)",function()
    if not S.enabled or not S.lightingEnabled then
        status="Aktifkan suite dan lighting dahulu";syncControls();return
    end
    S.verticalGuide=false;CameraEngine.setProfile("Photography")
    PresetUI.setMenuOpen(false)
    status="Photography mode aktif";syncControls()
end)
rowButton(PresetUI.photo,"Exit Photo Mode",function()
    CameraEngine.setProfile(nil)
    S.verticalGuide=false;status="Mode foto nonaktif";syncControls()
end,PresetUI.theme.danger)
rowButton(focusSection,"Reset DOF",function()
    S.dofEnabled=false;S.cameraAutoFocus=true;S.cameraAdaptiveDOF=true;S.focusLocalAvatar=true
    S.focusSpeed=.60;S.focusRange=160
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
        and (profile~=nil or S.verticalGuide) and camera~=nil and not S.menuOpen and not Suite.Creator.clean
    if guide.Visible~=visible then guide.Visible=visible end
    if not visible then return end
    local vp=gui.AbsoluteSize
    if vp.X<=0 or vp.Y<=0 then return end
    local aspect=if S.verticalGuide then 9/16 elseif profile=="Portrait" then 4/5 else 2.39
    local width=math.min(vp.X,vp.Y*aspect)*.98
    local size=UDim2.fromOffset(width,width/aspect)
    if guide.Size~=size then guide.Size=size end
end
PresetUI.weather=section(pages.fog,"WEATHER / CLOUD LOOKS")
toggle(PresetUI.weather,"Custom Cloud Layer","weatherEnabled","weather")
optionGrid(PresetUI.weather,Suite.WeatherOrder,"weatherMode",function(name)
    local look=Suite.WeatherProfiles[name]
    if look then S.weatherMode=name;S.weatherEnabled=true;S.cloudCover=look.cover;S.cloudDensity=look.density;S.cloudTint=look.tint;changed("weather") end
end,2)
slider(PresetUI.weather,"Cloud Cover","cloudCover",0,1,"weatherValues")
slider(PresetUI.weather,"Cloud Density","cloudDensity",0,1,"weatherValues")
slider(PresetUI.weather,"Cloud Tint (cool / warm)","cloudTint",-1,1,"weatherValues")
rowButton(PresetUI.weather,"Reset Cloud / Weather Look",function()
    for _,key in ipairs(Suite.WeatherFields) do S[key]=PresetUI.defaults[key] end
    changed("weather");status="Original clouds restored";syncControls()
end)
make("TextLabel",PresetUI.weather,{Size=UDim2.new(1,0,0,40),BackgroundTransparency=1,TextWrapped=true,
    TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,TextSize=11,TextColor3=sub,
    Text="Cloud palettes only; rainy/storm/snow looks do not add precipitation, thunder, or wind physics."})
PresetUI.celestial=section(pages.fog,"CELESTIAL SKY / SUN & MOON")
toggle(PresetUI.celestial,"Custom Celestial Sky","celestialEnabled","lighting")
toggle(PresetUI.celestial,"Manual Sun / Moon Orbit","celestialOverrideOrbit","lighting")
slider(PresetUI.celestial,"Orbit Time (0-24h)","celestialTime",0,23.999,"lighting")
slider(PresetUI.celestial,"Orbit Latitude (degrees)","celestialLatitude",-90,90,"lighting")
toggle(PresetUI.celestial,"Show Sun","celestialSun","lighting")
slider(PresetUI.celestial,"Sun Disk Size (degrees)","celestialSunSize",1,60,"lighting")
toggle(PresetUI.celestial,"Show Moon","celestialMoon","lighting")
slider(PresetUI.celestial,"Moon Disk Size (degrees)","celestialMoonSize",1,60,"lighting")
slider(PresetUI.celestial,"Star Count","celestialStars",0,3000,"lighting")
toggle(PresetUI.celestial,"Use Default Celestial Textures","celestialBuiltinTextures","lighting")
function PresetUI.celestialTextureField(label,key)
    local row=make("Frame",PresetUI.celestial,{Size=UDim2.new(1,0,0,48),BackgroundTransparency=1})
    make("TextLabel",row,{Size=UDim2.new(1,0,0,18),BackgroundTransparency=1,Text=label,
        TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=fg})
    local inputBox=make("TextBox",row,{Position=UDim2.fromOffset(0,20),Size=UDim2.new(1,0,0,28),
        BackgroundColor3=muted,Text=S[key],PlaceholderText="Roblox numeric asset ID (optional)",ClearTextOnFocus=false,
        Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=fg,PlaceholderColor3=sub})
    corner(inputBox,5)
    redraw[#redraw+1]=function() if not inputBox:IsFocused() then inputBox.Text=S[key] end end
    track(inputBox.FocusLost:Connect(function()
        local text=string.match(inputBox.Text,"^%s*(.-)%s*$") or ""
        if not Suite.IsCelestialTextureId(text) then status="ID texture harus angka";inputBox.Text=S[key];syncControls();return end
        S[key]=text;changed("lighting")
    end))
end
PresetUI.celestialTextureField("Custom Sun Texture ID","celestialSunTexture")
PresetUI.celestialTextureField("Custom Moon Texture ID","celestialMoonTexture")
toggle(PresetUI.celestial,"Rotate Skybox Background","celestialRotateSky","lighting")
slider(PresetUI.celestial,"Skybox Yaw","celestialYaw",-180,180,"lighting")
slider(PresetUI.celestial,"Skybox Pitch","celestialPitch",-90,90,"lighting")
slider(PresetUI.celestial,"Skybox Roll","celestialRoll",-180,180,"lighting")
rowButton(PresetUI.celestial,"Golden Sunset",function()
    S.celestialEnabled=true;S.celestialOverrideOrbit=true;S.celestialTime=17.6;S.celestialLatitude=23.5
    S.celestialSun=true;S.celestialSunSize=28;changed("lighting");status="Sunset orbit applied";syncControls()
end)
rowButton(PresetUI.celestial,"Moonlit Night",function()
    S.celestialEnabled=true;S.celestialOverrideOrbit=true;S.celestialTime=0.5;S.celestialLatitude=23.5
    S.celestialMoon=true;S.celestialMoonSize=18;changed("lighting");status="Moonlight orbit applied";syncControls()
end)
rowButton(PresetUI.celestial,"Reapply Celestial Settings",function() changed("lighting");status="Celestial settings reapplied";syncControls() end)
rowButton(PresetUI.celestial,"Restore Sky / Release Manual Orbit",function()
    for _,key in ipairs(Suite.CelestialFields) do S[key]=PresetUI.defaults[key] end
    changed("lighting");status="Sky restored; scene mode retained";syncControls()
end)
PresetUI.orbitLabel=make("TextLabel",PresetUI.celestial,{Size=UDim2.new(1,0,0,56),BackgroundTransparency=1,TextWrapped=true,
    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Font=Enum.Font.BuilderSans,TextSize=11,TextColor3=sub})
redraw[#redraw+1]=function()
    local directions=Suite.CelestialSky.readDirections()
    local sun=if directions.SunAltitude then string.format("%.0f°",directions.SunAltitude) else "--"
    local moon=if directions.MoonAltitude then string.format("%.0f°",directions.MoonAltitude) else "--"
    PresetUI.orbitLabel.Text="Sun altitude: "..sun.." | Moon altitude: "..moon.."\nOrbit is linked; skybox rotation does not move the sun/moon. Below-horizon or obscured disks are not visible."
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
end,PresetUI.theme.button)
rowButton(raySection,"GOD RAYS • Cinematic Strong",function()
    S.fogEnabled=true;S.sunRaysEnabled=true
    S.sunRaysIntensity=.85;S.sunRaysSpread=.95
    S.sunlightGlow=.63
    S.atmosphereDensity=.30;S.atmosphereHaze=1.45
    S.atmosphereGlare=.20;S.atmosphereOffset=.04
    S.fogDistance=.58;S.highlightProtection=.64
    S.quality="Custom"
    applyLighting();status="God Rays Cinematic aktif";syncControls()
end,PresetUI.theme.button)
rowButton(raySection,"SUNBEAMS • Cahaya Pagi",function()
    S.fogEnabled=true;S.sunRaysEnabled=true
    S.mode="Golden Hour"
    S.sunRaysIntensity=.72;S.sunRaysSpread=.90
    S.sunlightGlow=.51
    S.atmosphereDensity=.28;S.atmosphereHaze=1.30
    S.atmosphereGlare=.22;S.highlightProtection=.67
    S.quality="Custom"
    applyLighting();status="Cahaya pagi aktif";syncControls()
end,PresetUI.theme.button)
rowButton(raySection,"NONAKTIFKAN LIGHT SHAFTS",function()
    S.sunRaysEnabled=false
    applyLighting();status="Light Shafts nonaktif";syncControls()
end,PresetUI.theme.danger)
local note=make("TextLabel",pages.fog,{
    Size=UDim2.new(1,-16,0,52),BackgroundTransparency=1,
    TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,
    Font=Enum.Font.BuilderSans,TextSize=11,TextColor3=sub,
    Text="Light Shafts muncul ketika matahari terlihat atau terhalang objek dari arah kamera. Bukan volumetric beam sungguhan. Fog Distance adalah perkiraan visual."
})

local presetSection=section(pages.presets,"SAVE / LOAD PERSONAL PRESET")
local presetNameBox=make("TextBox",presetSection,{
    Size=UDim2.new(1,0,0,37),BackgroundColor3=PresetUI.theme.button,
    Text=selectedName,PlaceholderText="Nama preset",
    ClearTextOnFocus=false,TextColor3=fg,PlaceholderColor3=sub,
    TextSize=13,Font=Enum.Font.BuilderSans,
    TextXAlignment=Enum.TextXAlignment.Left
})
corner(presetNameBox,6)
make("UIPadding",presetNameBox,{PaddingLeft=UDim.new(0,12),
    PaddingRight=UDim.new(0,12)})
local slotLabel=make("TextLabel",presetSection,{
    Size=UDim2.new(1,0,0,23),BackgroundTransparency=1,
    Text="",TextXAlignment=Enum.TextXAlignment.Left,
    Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub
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
        Font=Enum.Font.BuilderSansMedium,TextSize=13,
        TextColor3=fg,BackgroundColor3=muted,
        LayoutOrder=i,AutoButtonColor=false
    })
    corner(slotButton,6)
    local function draw()
        local selected=selectedSlot==slotNumber
        slotButton.BackgroundColor3=if selected then blue else PresetUI.theme.button
        slotButton.TextColor3=if selected then dark else fg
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
end,PresetUI.theme.button)
rowButton(presetSection,"Hapus slot",function()
    savedSlots[tostring(selectedSlot)]=nil
    local persistent=saveContainer()
    status=if persistent then "Slot "..selectedSlot.." dihapus"
        else "Slot sesi "..selectedSlot.." dihapus"
    syncControls()
end,PresetUI.theme.danger)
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
    TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,
    TextSize=11,TextColor3=sub,
    Text=if diskSaveAvailable then
        "Penyimpanan: file lokal executor (jika izin file tersedia). Slot terakhir dimuat otomatis pada eksekusi berikutnya."
        else "Penyimpanan: sesi saja. Executor tidak menyediakan readfile/writefile; preset tidak dijamin tersimpan setelah aplikasi ditutup."
})

PresetUI.transfer=section(pages.presets,"IMPORT / EXPORT JSON")
PresetUI.json=make("TextBox",PresetUI.transfer,{Size=UDim2.new(1,0,0,110),
    BackgroundColor3=dark,Text="",PlaceholderText="Paste konfigurasi JSON di sini",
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
    {"Character & Materials",{"charEnabled","shinyAccessories","shinyHead","shinyHair","shinyHeadAccessories","charReflectance","enhancedCharGloss","glossBodyWeight","glossAccessoryWeight","glossHairWeight","glossHeadWeight"}},
    {"Reflection",{"foliageGloss","woodGloss","metalGloss","decorGloss","enhancedVegetation","enhancedWood","enhancedMetal","enhancedDecor","enhancedMapGloss","smartMaterials","visualFidelity","textureDetail","specularBalance","varnishEnabled","wetFilmEnabled","wetStrength","reflectionBalance","manualWet","wetMode","applyToFloors","applyToWalls","applyToNamedObjects","overlayReflectance","overlayTransparency","overlayDarkness","overlayExpand","maxLayers"}},
    {"Lighting",{"mode","cinematicStrength","lightingEnabled","dynamicLighting","lightingAdaptStrength","indoorLift","lightingAdaptSpeed","brightness","envSpecular","envDiffuse","exposure","shadowSoftness","shadowLift","highlightProtection","highlightSoftness","shadowDetail","shadowTone","specularRetention","bloomIntensity","bloomSize","bloomThreshold","terrainWaterReflectance","terrainWaterTransparency","terrainWaterWaveSize","terrainWaterWaveSpeed"}},
    {"Color Correction",{"smartCorrectionEnabled","smartLook","smartStrength","smartTone","smartColor","smartPreserve","colorCorrectionEnabled","respectSceneColor","adaptiveGrade","adaptiveStrength","autoWhiteBalance","whiteBalanceStrength","colorTemperature","colorTint","naturalSaturation","gradeHighlight","gradeShadow","colorSmoothness","ccBrightness","contrast","saturation"}},
    {"Texture & Materials",{"preserveTextures","clarityStrength","textureDetail","specularBalance","visualFidelity"}},
    {"Water & Light",{"waterLightGuard","waterGuardStrength","waterOverride","terrainWaterReflectance","terrainWaterTransparency","terrainWaterWaveSize","terrainWaterWaveSpeed"}},
    {"Display Look",{"displayLook","displayStrength","displayShadowGuard"}},
    {"Light Shafts",{"shaftEnabled","shaftAutoWindows","shaftIntensity","shaftSoftness","shaftLength","shaftDistance","shaftBudget"}},
    {"Indirect GI",Suite.GIFields},
    {"Optics",Suite.OpticsFields},
    {"Weather",Suite.WeatherFields},
    {"Celestial Sky",Suite.CelestialFields},
    {"Atmosphere",{"fogEnabled","adaptiveAtmosphere","atmosphereAdaptStrength","distanceDetail","nightAtmosphere","atmosphereSmoothness","atmosphereDensity","atmosphereHaze","atmosphereGlare","atmosphereOffset","fogDistance","fogTint","sunRaysEnabled","sunRaysIntensity","sunRaysSpread","sunlightGlow"}},
    {"Camera",{"dofEnabled","cameraAutoFocus","focusLocalAvatar","protectAvatarFocus","cameraAdaptiveDOF","focusSpeed","focusRange","cameraGuides","dofFocusDistance","dofInFocusRadius","dofNearIntensity","dofFarIntensity"}},
    {"Performance",{"adaptivePerformance","targetFPS","performanceMonitor","performanceScaleOptics"}},
}
PresetUI.resetSection=section(pages.system,"RESET BY CATEGORY")
for _,category in ipairs(PresetUI.categories) do
    local label,keys=category[1],category[2]
    rowButton(PresetUI.resetSection,"Reset "..label,function()
        for _,key in ipairs(keys) do S[key]=PresetUI.defaults[key] end
        S.quality=if S.enabled then "Custom" else "Off"
        if S.enabled then
            if label=="Character & Materials" then changed("materials")
            elseif label=="Texture & Materials" then changed("materials")
            elseif label=="Reflection" then changed("wet")
            elseif label=="Color Correction" or label=="Display Look" then changed("color")
            elseif label=="Light Shafts" then changed("shaft")
            elseif label=="Indirect GI" then changed("gi")
            elseif label=="Optics" then changed("optics")
            elseif label=="Weather" then changed("weather")
            elseif label=="Camera" then CameraEngine.setProfile(nil);changed("camera")
            elseif label=="Performance" then Performance.setTier(0);changed("performance")
            else changed("lighting") end
        end
        status=label.." kembali ke default";syncControls()
    end,PresetUI.theme.button)
end
-- Visual Director. All inputs are local; Vision accepts bounded observations, never commands.
function Suite.installDirector()
    local d={message="Select Quick or Deep, then analyze. Hold a steady view.",deep=false,vision=false}
    Suite.Recommend=d
    local weights={Lighting=20,Color=15,Shadow=10,Highlights=10,Materials=15,Atmosphere=10,Subject=5,Performance=15}
    local flags={Clipping=true,Crushed=true,CastWarm=true,CastCool=true,Plastic=true,ExcessBloom=true,
        IntentionalDark=true,Artificial=true,HighContrast=true,OverSaturated=true,UnderSaturated=true}
    local function valid(x,a,b) return type(x)=="number" and x>=a and x<=b end
    local function parse(raw)
        if #raw>4096 then return end
        local ok,t=pcall(function() return HttpService:JSONDecode(raw) end)
        if not ok or type(t)~="table" or t.Version~=1 or type(t.Before)~="table" then return end
        for k,v in pairs(t) do
            if k~="Version" then
                if (k~="Before" and k~="After") or type(v)~="table" or not next(v) then return end
                for key,x in pairs(v) do
                    if flags[key] then
                        if type(x)~="boolean" then return end
                    elseif not weights[key] or key=="Performance" or not valid(x,0,100) then return end
                end
            end
        end
        return t
    end
    local function score(stats,image)
        local sum,total,missing=0,0,{}
        local values={}
        for k,w in pairs(weights) do
            local v=k=="Performance" and stats.Stability or (image and image[k])
            if v then sum=sum+w*v;total=total+w;values[k]=v else missing[#missing+1]=k end
        end
        table.sort(missing)
        return {Weighted=math.floor(sum/total+.5),Coverage=total,Unavailable=missing,Values=values}
    end
    local function stats(j)
        local a=j.frames
        local n=#a
        assert(not j.overflow and n>=60 and j.seconds>=j.duration*.80,"Insufficient frames")
        table.sort(a)
        local budget=1000/j.target
        local median=(a[math.floor((n+1)/2)]+a[math.ceil((n+1)/2)])/2
        local p95,p99=a[math.ceil(n*.95)],a[math.ceil(n*.99)]
        local slow=0
        for _,x in ipairs(a) do if x>1.5*budget then slow=slow+1 end end
        local fps=n/j.seconds
        local stability=100*clamp(.4*math.min(1,fps/j.target)+.35*math.min(1,budget/p95)
            +.25*math.min(1,budget/p99)-slow/n,0,1)
        local r={FPS=fps,TargetFPS=j.target,Frames=n,MedianMs=median,P95Ms=p95,P99Ms=p99,WorstMs=a[n],
            SlowPercent=100*slow/n,JitterMs=p95-median,Stability=stability,Tier=Performance.level(),Seconds=j.seconds}
        local ok,mb=pcall(function() return Stats:GetTotalMemoryUsageMb() end)
        if ok and valid(mb,0,1e9) then r.MemoryMB=mb end
        return r
    end
    local function classify(e,v)
        if v.HighContrast then return "High Contrast Environment" end
        if v.Artificial then return "Artificial Lighting" end
        if not e.Roof then return "Unknown" end
        if e.Roof>.65 then
            if e.AmbientLuma<.28 and e.SunY<.2 then return "Dark Indoor" end
            if e.AmbientLuma>.5 then return "Bright Indoor" end
            return "Mixed Lighting"
        end
        if e.Roof>=.25 then return "Mixed Lighting" end
        if e.SunY<-.08 then return "Night Outdoor" end
        if e.SunY<.12 and e.Clock>12 then return "Sunset" end
        if e.SunY<.25 then return "Golden Hour" end
        if e.Cloud and e.Cloud>.6 then return "Cloudy Outdoor" end
        return "Bright Outdoor"
    end
    local function observe(j)
        local s=Lighting:GetSunDirection()
        local verified=0
        if s.Y>.025 and (j.intent.Shaft or S.shaftEnabled) then
            Suite.MapIndex.seed()
            local tested=0
            for source in pairs(Suite.MapIndex.windows) do
                if source:IsDescendantOf(Workspace) and Suite.Shafts.source(source) and not characterAncestor(source) and (S.shaftAutoWindows or source:GetAttribute("XWM_SunShaft")==true)
                    and (source.Position-j.camera.CFrame.Position).Magnitude<=S.shaftDistance then
                    tested+=1
                    if Suite.Shafts.segment(source,s) then verified+=1 end
                    if tested>=6 then break end
                end
            end
        end
        local a,b=Lighting.Ambient,Lighting.OutdoorAmbient
        local atm=Lighting:FindFirstChildOfClass("Atmosphere")
        local clouds=Terrain:FindFirstChildOfClass("Clouds")
        local effects={}
        for _,parent in ipairs({Lighting,j.camera}) do
            for _,child in ipairs(parent:GetChildren()) do
                if child:IsA("PostEffect") and child.Enabled then effects[#effects+1]=child.ClassName end
            end
        end
        local e={SunY=s.Y,Sun={s.X,s.Y,s.Z},Clock=Lighting.ClockTime,Brightness=Lighting.Brightness,
            Exposure=Lighting.ExposureCompensation,Ambient={a.R,a.G,a.B},Outdoor={b.R,b.G,b.B},
            AmbientLuma=.2126*a.R+.7152*a.G+.0722*a.B,FogEnd=Lighting.FogEnd,
            Density=atm and atm.Density,Haze=atm and atm.Haze,Cloud=clouds and clouds.Enabled and clouds.Cover or nil,
            Effects=effects,OverlayCount=layerCount,RoofSamples=j.count,Materials=j.materials,
            ShaftSources=Suite.ShaftDiagnostics and Suite.ShaftDiagnostics.Active or 0,
            ShaftCandidates=verified,DisplayLook=S.displayLook,
            CameraType=j.camera.CameraType.Name,FOV=j.camera.FieldOfView,Mode=S.mode,Preset=S.quality,
            WetMode=S.wetMode,Gloss=S.charReflectance,ExposureLocked=S.exposureLock}
        if j.count>=3 then e.Roof=j.roof/j.count end
        e.Scene=classify(e,j.image)
        return e
    end
    local function intent(text)
        local t=string.lower(text)
        local function has(...)
            for _,word in ipairs({...}) do if string.find(t,word,1,true) then return true end end
            return false
        end
        return {Cool=has("dingin","cool"),Warm=has("hangat","warm"),Soft=has("lembut","soft"),
            Film=has("cinema","film","sinematik"),Natural=has("natur","alami","realis"),
            Drama=has("drama","horror"),Record=has("record","rekam","obs","stream"),
            Fast=has("prioritas fps","performance","performa","low end"),Subject=has("subjek","subject","wajah","face"),
            Wet=has("basah","wet","hujan","rain") and not has("dry","kering","jangan basah","no wet"),
            Rain=has("hujan turun","hujan deras","gerimis","active rain","falling rain","heavy rain","light rain") and not has("after rain","setelah hujan","no rain","tanpa hujan"),
            LensRain=has("lens droplets","rain on lens","wet lens","tetesan lensa","air di lensa","air di kamera") and not has("no lens droplets","tanpa tetesan"),
            Gloss=has("gloss","aksesoris","accessor") and not has("no gloss","jangan glossy"),
            Shaft=has("volumetric","volumetrik","light shaft","cahaya jendela","god ray") and not has("no volumetric","jangan volumetric"),
            OLED=has("amoled","oled") and not has("no oled","jangan amoled"),
            GI=has("global illumination","bounce light","indirect light","cahaya pantul") and not has("no gi","tanpa gi"),
             Water=has("water","lake","kolam","danau") or string.find(t,"%f[%a]air%f[%A]")~=nil,
             Clarity=has("sharp","tajam","clarity","tekstur","texture"),
             Unsupported=has("ray trac","4k","dlss","resolusi","resolution","dpi")}
    end
    local function choose(a,o)
        local pressure=math.max(a.TargetFPS/a.FPS,a.P95Ms*a.TargetFPS/1100,a.P99Ms*a.TargetFPS/1600)
        if o.Fast or pressure>1.13 or a.SlowPercent>5 or a.Tier>=2 then return 1 end
        if pressure<.88 and a.Tier==0 and (o.Film or o.Natural) then return 3 end
        return 2
    end
    local function candidate(j,e,i)
        local v,o,s=j.image,j.intent,j.initial
        local inside=e.Roof or .5
        local day=clamp(e.SunY*2,0,1)*(1-inside)
        local dark=v.IntentionalDark or o.Drama or e.Scene=="Night Outdoor" or s.mode=="Low-key" or s.mode=="Silhouette"
        local soft=o.Soft and .68 or .42
        local p={quality="Custom",adaptivePerformance=true,performanceScaleOptics=true,
            bloomIntensity=({.05,.085,.115})[i]*(v.ExcessBloom and .5 or 1),bloomSize=10+6*i,bloomThreshold=1.18+.13*day,
            adaptiveAtmosphere=true,atmosphereAdaptStrength=.44+.12*day,
            envSpecular=v.Plastic and .52 or .73,envDiffuse=.84,shadowSoftness=soft,
            highlightProtection=v.Clipping and .9 or .62+.17*day,highlightSoftness=.49,shadowDetail=o.Subject and .62 or .5,
            shadowLift=dark and math.min(.36,s.shadowLift) or .43+.13*inside,indoorLift=dark and .22 or .42+.11*inside,
            dynamicLighting=true,lightingAdaptStrength=o.Record and .38 or .56,lightingAdaptSpeed=o.Record and .28 or .5,
            adaptiveGrade=true,adaptiveStrength=.54,smartCorrectionEnabled=true,smartStrength=.52,smartPreserve=.87,
            respectSceneColor=true,autoWhiteBalance=true,whiteBalanceStrength=.38,colorSmoothness=.72,
            contrast=o.Drama and .16 or o.Film and .09 or .065,saturation=v.OverSaturated and -.04 or v.UnderSaturated and .09 or .035,
            colorTint=0,gradeHighlight=.68+.12*day,gradeShadow=dark and .4 or .55,
            colorTemperature=(o.Cool and not o.Warm and 7020 or o.Warm and not o.Cool and 5900 or 6500)
                +(v.CastWarm and 180 or v.CastCool and -180 or 0),
            exposure=dark and math.min(s.exposure,0) or -.055*day+(v.Crushed and .065 or 0),
            brightness=clamp(s.brightness*(v.Clipping and .95 or 1),.5,4)}
        -- Roof coverage alone cannot measure sunlight entering windows. Preserve the authored/user ray intensity.
        if inside<.25 and s.sunRaysEnabled then p.sunRaysIntensity=math.max(s.sunRaysIntensity,(.05+.055*i)*day) end
        p.directorInterval=i==1 and .85 or i==2 and .65 or .5
        if o.Record or o.Subject then p.protectAvatarFocus=true end
        if o.Natural or o.Film or o.Record or o.Wet then p.preserveTextures=true end
        if o.Water or o.Record or o.Wet then p.waterLightGuard=true;p.waterGuardStrength=.85 end
        if o.Clarity then p.clarityStrength=(v.Clipping or v.Crushed) and .12 or .30 end
        if s.wetFilmEnabled and s.varnishEnabled and (i==1 or o.Record) then p.maxLayers=math.min(s.maxLayers,({200,400,650})[i]) end
        if v.Clipping then p.exposure=math.max(-.5,p.exposure-.075) end
        if s.fogEnabled then
            p.atmosphereDensity=clamp(s.atmosphereDensity,.05,.38)
            p.atmosphereHaze=math.min(s.atmosphereHaze,1.6);p.atmosphereGlare=math.min(s.atmosphereGlare,.14)
            p.fogDistance=math.max(.46,s.fogDistance)
        end
        if i==1 or o.Record then
            p.motionBlurEnabled=false;p.lensFlareEnabled=false;p.dofEnabled=false
        end
        if i==1 then p.giEnabled=false
        elseif o.GI or s.giEnabled then p.giEnabled=true;p.giResponse=.65 end
        if o.Wet and s.wetFilmEnabled and s.varnishEnabled and not s.manualWet and s.wetMode=="Adaptive" then
            p.wetMode="Adaptive";p.smartMaterials=true;p.applyToWalls=false;p.applyToNamedObjects=false
            p.wetStrength=v.Plastic and .48 or .76;p.overlayReflectance=.075;p.overlayTransparency=.89
            p.reflectionBalance=.72;p.specularBalance=.6
            p.maxLayers=math.min(p.maxLayers or s.maxLayers,({180,380,650})[i])
        end
        if o.Wet and s.wetMode=="V9 Enhanced" and s.wetFilmEnabled and s.varnishEnabled and not s.manualWet then
            p.maxLayers=math.min(p.maxLayers or s.maxLayers,({220,450,800})[i])
            if v.Plastic then p.enhancedMapGloss=math.min(s.enhancedMapGloss,.60) end
        end
        if o.Gloss and s.charEnabled and s.shinyAccessories then
            if s.enhancedCharGloss or s.preserveTextures or p.preserveTextures then p.charReflectance=if v.Plastic then math.min(s.charReflectance,.55) else math.max(s.charReflectance,.65)
            else p.directorGloss=v.Plastic and .06 or .12 end
        end
        if s.shaftEnabled or o.Shaft then
            if o.Shaft and e.SunY>.025 and e.ShaftCandidates and e.ShaftCandidates>0 then p.shaftEnabled=true end
            p.shaftBudget=math.min(s.shaftBudget,({2,4,8})[i])
            if o.Soft then p.shaftSoftness=math.max(s.shaftSoftness,.8) end
            if o.Record or o.Water or v.ExcessBloom then p.shaftIntensity=math.min(s.shaftIntensity,.42) end
        end
        if o.Rain then p.rainEnabled=true;p.rainIntensity=({.35,.55,.7})[i];p.rainDensity=({.35,.55,.75})[i];p.rainIndoor=true;p.rainSplash=i>1;p.rainRipple=i>1 end
        if o.LensRain then p.lensRainEnabled=true;p.lensRainSync=o.Rain or s.rainEnabled;p.lensWetness=({.3,.45,.55})[i];p.lensDensity=({.3,.5,.65})[i] end
        if o.OLED and s.colorCorrectionEnabled then
            p.displayLook="AMOLED Premium";p.displayStrength=if v.Crushed then .35 else .65
            p.displayShadowGuard=.85
        end
        for key in pairs(j.locks) do p[key]=nil end
        if not s.colorCorrectionEnabled then
            for k in ("adaptiveGrade adaptiveStrength smartCorrectionEnabled smartStrength smartPreserve respectSceneColor autoWhiteBalance whiteBalanceStrength colorSmoothness contrast saturation colorTint gradeHighlight gradeShadow colorTemperature clarityStrength"):gmatch("%S+") do p[k]=nil end
        end
        return p
    end
    local labels={"Performance","Balanced","Cinematic"}
    local function ready()
        return Suite.Alive and S.enabled and S.lightingEnabled and not S.exposureLock and not Suite.Creator.clean
            and not Suite.Creator.before and not Suite.Creator.playing and not (Suite.Benchmark and Suite.Benchmark.job) and Workspace.CurrentCamera~=nil
    end
    local function show(msg)
        d.message=msg
        if Suite.Alive then d.label.Text=msg end
    end
    local function check(j)
        if d.job~=j then error('Canceled') end
        if j.cameraState and (j.cameraState.kind~=j.camera.CameraType or math.abs(j.cameraState.field-j.camera.FieldOfView)>8) then error("Camera lens changed") end
        if j.pose and ((j.pose.Position-j.camera.CFrame.Position).Magnitude>12 or j.pose.LookVector:Dot(j.camera.CFrame.LookVector)<.8) then error("View changed; analyze again") end
        assert(d.job==j and ready() and j.camera==Workspace.CurrentCamera,"Camera, capture or exposure lock changed")
        for k,v in pairs(j.initial) do
            local expected=j.written[k]
            if expected==nil then expected=v end
            if S[k]~=expected then error("Changed: "..k) end
        end
    end
    function d.frame(dt)
        local j=d.job
        if not j or not j.collecting then return end
        if not valid(dt,.000001,1) or #j.frames>=8192 then j.overflow=true;return end
        j.frames[#j.frames+1]=dt*1000;j.seconds=j.seconds+dt
    end
    local function measure(j,stage,scene)
        j.frames={};j.seconds=0;j.overflow=false;j.collecting=true
        for n=1,j.duration*2 do
            task.wait(.5);check(j)
            if scene then
                local coverage=sampleRoofCoverage()
                if valid(coverage,0,1) then j.roof=j.roof+coverage;j.count=j.count+1 end
                local ray=j.camera:ViewportPointToRay(j.camera.ViewportSize.X*(.2+.3*((n-1)%3)),j.camera.ViewportSize.Y*(.45+.13*(n%4)))
                local hit=Workspace:Raycast(ray.Origin,ray.Direction*180,j.params)
                if hit then
                    local k=hit.Material.Name
                    j.materials[k]=(j.materials[k] or 0)+1
                end
            end
            show(string.format("%s • %d/%d • %d frames",stage,n,j.duration*2,#j.frames))
        end
        j.collecting=false
        return stats(j)
    end
    local function refresh(wet,gloss,refill)
        if not Suite.Alive then return end
        if S.enabled and S.lightingEnabled and not S.exposureLock then applyLighting() end
        if gloss and S.enabled and S.charEnabled then refreshKnownCharacters() end
        if wet and S.enabled then
            clearLayers()
            task.spawn(scanWet)
        elseif S.enabled and S.varnishEnabled then
            Performance.trim();refreshLayers()
            if refill then task.spawn(scanWet) end
        end
    end
    local function changeKinds(key)
        local rebuild=key=="wetMode"
        local gloss=key=="directorGloss" or key=="charReflectance" or key=="preserveTextures"
        local refill=rebuild or key=="wetStrength" or key=="applyToWalls" or key=="applyToNamedObjects" or key=="smartMaterials" or key=="maxLayers" or key=="preserveTextures"
        return rebuild,gloss,refill
    end
    local function rollback(j)
        local wet,gloss,edited,refill=false,false,false,false
        for k,v in pairs(j.written) do
            if S[k]==v then
                local a,b,c=changeKinds(k);wet=wet or a;gloss=gloss or b;refill=refill or c
                S[k]=j.initial[k]
            else edited=true end
        end
        if edited then S.quality="Custom" end
        if next(j.written) then refresh(wet,gloss,refill) end
        j.written={}
    end
    local function finish(msg)
        d.job=nil;show(msg)
        if Suite.Alive then status="Visual Director • "..string.match(msg,"^[^\n]+");syncControls() end
    end
    function d.cancel()
        local j=d.job
        if not j then return end
        d.job=nil
        local ok,err=pcall(rollback,j)
        if j.report then j.report.State="Canceled";j.report.Applied=nil end
        if not ok then Suite.LastVisualError=tostring(err) end
        finish(ok and "Canceled • changes reverted" or "Refresh failed • see Diagnostics")
    end
    local function write(j,p)
        local clean,reason=PresetUI.validate(p)
        assert(clean,reason)
        for k,v in pairs(p) do assert(clean[k]==v and not j.locks[k],"Invalid field "..k) end
        -- A lower candidate must not inherit settings unique to a previous pass.
        local effective=table.clone(p)
        for k in pairs(j.written) do if effective[k]==nil then effective[k]=j.initial[k] end end
        local wet,gloss,refill=false,false,false
        for step=1,3 do
            check(j)
            for k,v in pairs(effective) do
                if S[k]~=v then
                    local a,b,c=changeKinds(k);wet=wet or a;gloss=gloss or b;refill=refill or c
                    if type(v)=="number" and k~="maxLayers" and k~="directorGloss" and step<3 then
                        S[k]=S[k]+(v-S[k])/(4-step)
                    elseif step==3 then
                        S[k]=v
                    end
                    j.written[k]=S[k]
                end
            end
            if step<3 then
                -- Only grade/bloom preview here; defer lighting, shafts and material refresh to the final pass.
                gradeState.sync(Suite.GetModeProfile());Performance.applyBloom();task.wait(.12)
            end
        end
        refresh(wet,gloss,refill)
    end
    local function summary(r)
        local a,b=r.Before,r.After
        local scoreInfo=r.Score
        return string.format("%s • %s • %s\n%s • confidence %s • %d%% evidence\n%.1f FPS • P95 %.1f • P99 %.1f ms%s\n%s",
            r.Profile,r.Environment.Scene,r.Mode,r.State,r.Confidence,scoreInfo.Coverage,a.FPS,a.P95Ms,a.P99Ms,
            b and string.format("\nTrial %.1f FPS • P95 %.1f • P99 %.1f ms",b.FPS,b.P95Ms,b.P99Ms) or "",
            r.Note)
    end
    local function calibrate(j)
        assert(os.clock()-j.measured<60,"Preview expired; analyze again")
        local r=j.report
        local old=r.Before
        check(j)
        local index=j.index
        d.pending=nil
        for pass=1,(j.deep and 3 or 1) do
            local p=r.Candidates[index].Settings
            show("Applying "..labels[index].." • pass "..pass)
            write(j,p)
            show("Stabilizing effects")
            task.wait(.85);check(j)
            local trial=measure(j,"Checking pass "..pass,false)
            r.After=trial;r.Passes=pass;r.Profile=labels[index];r.Applied=p
            r.Trials[#r.Trials+1]={Profile=r.Profile,Metrics=trial}
            local loss=Performance.regressed(r.Before,trial,j.target)
            local stressed=choose(trial,{})==1
            if j.deep and pass<3 and index>1 and (loss or stressed) and (pass==1 or math.abs(old.Stability-trial.Stability)>1) then
                index=index-1;old=trial
            else
                if loss then
                    rollback(j);r.State="Rolled back";r.Applied=nil
                else
                    r.State="Applied";d.undo=j
                    r.PerformanceAfter=score(trial,nil)
                end
                finish(summary(r));return
            end
        end
    end
    local function analyze(j)
        local a=measure(j,"Baseline",true)
        local e=observe(j)
        local idx=choose(a,j.intent)
        local why={"Limit optics to protect frame time","Moderate effects near target","Extra frame budget for softer bloom"}
        local v=next(j.image)~=nil
        local r={Before=a,Environment=e,Profile=labels[idx],Candidates={},Trials={},State="Preview",
            Mode=v and "Vision + local" or (j.useVision and "Local heuristic (Vision unavailable)" or "Local heuristic"),
            Confidence=(not e.Roof or a.JitterMs>1000/j.target) and "Low" or (v and j.deep and a.Frames>240 and j.count>=10 and "High" or "Medium"),
            Score=score(a,j.image),Observations=j.image,Intent=j.intent,Locks=j.locks,Note=why[idx]}
        if j.intent.Unsupported then r.Note=r.Note.." • No resolution or ray tracing control" end
        if j.intent.Record then r.Note=r.Note.." • Client frame metrics only; OBS encoder not measured" end
        if j.intent.GI and not Suite.GI.localAuthorized() then r.Note=r.Note.." • GI tint only" end
        if j.intent.Shaft and (not e.ShaftCandidates or e.ShaftCandidates==0) then r.Note=r.Note.." • No verified shaft source; enable scene scan manually" end
        if j.intent.OLED and S.respectSceneColor then r.Note=r.Note.." • Authored color correction may override display look" end
        if r.Score.Coverage<60 and r.Confidence=="High" then r.Confidence="Medium" end
        if not e.Roof then r.Note=r.Note.." • Roof unknown" end
        if j.intent.Wet and (not S.applyToFloors or S.manualWet or not S.varnishEnabled or not S.wetFilmEnabled) then r.Note=r.Note.." • Wet preferences preserved" end
        for i=1,3 do
            local p=candidate(j,e,i)
            assert(PresetUI.validate(p))
            r.Candidates[i]={Name=labels[i],Settings=p,Tradeoff=why[i]}
        end
        if not j.intent.Cool and not j.intent.Warm and not j.intent.Natural and not j.intent.Film and not j.intent.Soft and not j.intent.Drama and not j.intent.Gloss and not j.intent.Wet and not j.intent.Record and not j.intent.Fast and not j.intent.Subject and not j.intent.Shaft and not j.intent.OLED and not j.intent.GI and not j.intent.Water and not j.intent.Clarity then r.Note=r.Note.." • No recognized keywords" end
        j.measured=os.clock();j.index=idx;j.report=r;d.report=r;d.pending=j
        if j.auto then calibrate(j) else finish(summary(r)) end
    end
    local function launch(j,fn)
        d.job=j
        task.spawn(function()
            local ok,err=pcall(fn,j)
            if not ok and d.job==j then
                d.job=nil;d.pending=nil
                local restored,problem=pcall(rollback,j)
                Suite.LastVisualError=tostring(err)..(restored and "" or tostring(problem))
                if j.report then j.report.State="Interrupted";j.report.Applied=nil end
                finish(restored and "Stopped • "..string.sub(tostring(err),1,125) or "Refresh failed • see Diagnostics")
            end
        end)
    end
    local panel=section(pages.director,"AI VISUAL DIRECTOR • OBS 1080p60")
    local function box(h,placeholder,value)
        local field=make("TextBox",panel,{Size=UDim2.new(1,0,0,h),ClearTextOnFocus=false,MultiLine=true,
            TextWrapped=true,Text=value or "",PlaceholderText=placeholder,TextSize=13,Font=Enum.Font.BuilderSans,
            TextColor3=fg,BackgroundColor3=PresetUI.theme.button})
        corner(field,6)
        return field
    end
    d.label=make("TextLabel",panel,{Size=UDim2.new(1,0,0,133),BackgroundTransparency=1,
        Text=d.message,TextWrapped=true,TextColor3=fg,Font=Enum.Font.BuilderSans,TextSize=13})
    local request=box(76,"Custom Visual Request • ID / EN","Film realistis, sedikit dingin, natural, bayangan lembut, jalan basah setelah hujan, aksesoris glossy, detail wajah dan rambut, recording OBS 1080p 60 FPS")
    local locked=box(40,"Lock fields e.g. brightness, exposure, wetMode")
    local function start(auto)
        if d.job then return end
        if not ready() then show("Enable lighting and exit capture, path or Exposure Lock.");return end
        if #request.Text>1500 or #locked.Text>1000 then show("Request or lock list too long");return end
        local locks={}
        for k in locked.Text:gmatch("[^,%s]+") do
            if PresetUI.defaults[k]==nil then show("Unknown lock: "..k);return end
            locks[k]=true
        end
        local vision=d.vision and parse(d.input.Text)
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={wetRoot,Workspace.CurrentCamera,LocalPlayer.Character}
        local j={camera=Workspace.CurrentCamera,initial=snapshot(),written={},params=params,locks=locks,
            target=S.targetFPS,auto=auto,deep=d.deep,duration=d.deep and 6 or 3,useVision=d.vision,
            image=vision and vision.Before or {},intent=intent(request.Text),count=0,roof=0,materials={}}
        j.pose=j.camera.CFrame;j.cameraState={focus=j.camera.Focus,field=j.camera.FieldOfView,kind=j.camera.CameraType};j.text=request.Text;j.lockText=locked.Text;j.raw=d.input.Text
        d.pending=nil;d.report=nil
        show("Collecting scene and frame times")
        launch(j,analyze)
    end
    local mode=rowButton(panel,"Local heuristic / AI Vision",function()
        if d.job then return end
        d.vision=not d.vision;d.pending=nil;syncControls()
        show(d.vision and "Paste companion JSON below. Missing or invalid input falls back to local. No image upload here." or "Local • keyword matching and frame metrics")
    end)
    local depth=rowButton(panel,"Quick Analysis / Deep Analysis",function()
        if d.job then return end
        d.deep=not d.deep;d.pending=nil;syncControls()
    end)
    redraw[#redraw+1]=function()
        mode.Text=d.vision and "AI Vision • import observations" or "Local Adaptive • heuristic"
        depth.Text=d.deep and "Deep Analysis • 6 s per sample, up to 3 passes" or "Quick Analysis • 3 s per sample"
    end
    slider(panel,"Target FPS","targetFPS",30,120,"performance")
    rowButton(panel,"OBS 1080p60 • recording objective",function()
        if d.job then return end
        S.targetFPS=60;S.adaptivePerformance=true;S.performanceScaleOptics=true
        request.Text="Film realistis, sedikit dingin, natural, bayangan lembut, jalan basah, warna air asli, tekstur tajam natural, detail wajah dan rambut, recording OBS 1080p60"
        d.pending=nil;changed("performance");show("Recording objective set • Analyze Only or Analyze and Apply")
    end)
    rowButton(panel,"Analyze and Apply",function() start(true) end)
    rowButton(panel,"Analyze Only",function() start(false) end)
    rowButton(panel,"Apply Recommendation",function()
        if d.job then return end
        local j=d.pending
        if not j or not ready() then show("Run Analyze Only in the current view first.");return end
        if j.text~=request.Text or j.lockText~=locked.Text or j.raw~=d.input.Text then show("Input changed • analyze again");return end
        launch(j,calibrate)
    end)
    rowButton(panel,"Cancel Analysis",d.cancel)
    local function undo()
        if d.job then return end
        if not ready() or not d.undo then show("No active recommendation or controls locked.");return end
        local j=d.undo
        local ok,err=pcall(rollback,j)
        if not ok then Suite.LastVisualError=tostring(err);show("Undo refresh failed");return end
        j.report.State="Undone";j.report.Applied=nil
        d.undo=nil;d.pending=nil;finish("Undone • manual edits kept")
    end
    rowButton(panel,"Undo Recommendation",undo)
    rowButton(panel,"Before / After • original vs current",function()
        if d.job or not Suite.Creator.compare then return end
        Suite.Creator.compare()
    end)
    rowButton(panel,"Save Recommended Preset • empty slot",function()
        if d.job then return end
        local j=d.pending or d.undo
        if not j or j.report~=d.report then show("Analyze first");return end
        local data=table.clone(j.initial)
        for k,v in pairs(j.report.Applied or j.report.Candidates[j.index].Settings) do data[k]=v end
        if not PresetUI.validate(data) then show("Preset validation failed");return end
        for i=1,PresetUI.slotCount do
            if not savedSlots[tostring(i)] then
                savedSlots[tostring(i)]={name="Director "..j.report.Profile,data=data}
                finish("Slot "..i..(saveContainer() and " saved locally" or " saved for session"));return
            end
        end
        show("All slots full. No preset overwritten.")
    end)
    d.input=box(62,"Vision JSON • xwm_vision.py • optional")
    rowButton(panel,"Before / After • compare Vision pair",function()
        if d.job or not d.report then return end
        local r=d.report
        local t=parse(d.input.Text)
        if not d.vision or not t or not t.After or not r.After or r.State~="Applied" then show(summary(r));return end
        local delta,weight=0,0
        for k,w in pairs(weights) do
            if t.Before[k] and t.After[k] then delta=delta+w*(t.After[k]-t.Before[k]);weight=weight+w end
        end
        if weight<30 then show("Insufficient shared image evidence");return end
        r.Pair={Before=score(r.Before,t.Before),After=score(r.After,t.After),VisualDelta=delta/weight,SharedWeight=weight}
        show(string.format("Visual change %+.1f • shared weight %d%%\n%s",delta/weight,weight,summary(r)))
    end)
    rowButton(panel,"Restore if paired visual loss exceeds 5 points",function()
        if d.job or not d.undo or d.report~=d.undo.report then return end
        if d.report.Pair and d.report.Pair.VisualDelta< -5 then undo() else show("Compare a matching pair first. No confirmed regression.") end
    end)
    local output=box(88,"Exported JSON • select and copy")
    rowButton(panel,"Export Diagnostics",function()
        if not d.report then show("Analyze first");return end
        local ok,data=pcall(function() return HttpService:JSONEncode(d.report) end)
        output.Text=ok and data or "Export failed"
    end)
    track(UIS.WindowFocusReleased:Connect(d.cancel))
end
Suite.installDirector()
local performanceSection=section(pages.performance,"ADAPTIVE PERFORMANCE ENGINE")
toggle(performanceSection,"Adaptive Performance","adaptivePerformance","performance")
toggle(performanceSection,"Scale Cinematic Effects","performanceScaleOptics","performance")
toggle(performanceSection,"Performance Monitor","performanceMonitor","performance")
slider(performanceSection,"Target FPS (match client limit)","targetFPS",30,120,"performance")
Performance.label=make("TextLabel",performanceSection,{
    Size=UDim2.new(1,0,0,120),BackgroundTransparency=1,
    Text="Collecting frame-time samples...",TextWrapped=true,
    TextColor3=fg,Font=Enum.Font.BuilderSans,TextSize=12,
    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center})
function Performance.draw()
    if Suite.GI.draw then Suite.GI.draw() end
    if PresetUI.focusStatus then
        local d=Suite.CameraDiagnostics
        PresetUI.focusStatus.Text=if d and d.FocusDistance then string.format("Focus: %s | %.1f studs | radius %.1f",d.FocusTarget or d.Mode,d.FocusDistance,d.InFocusRadius) elseif d then "Focus: "..d.Status else "Focus: off"
    end
    if PresetUI.shaftStatus then
        local d=Suite.ShaftDiagnostics or {};PresetUI.shaftStatus.Text=string.format("Shafts: %d / %d | water stops %d",d.Active or 0,d.Budget or 0,d.WaterStops or 0)
    end
    if PresetUI.waterStatus then
        local w=Suite.Water
        PresetUI.waterStatus.Text=string.format("%s | %d/5 scene hits | water estimate %.0f%%",S.waterOverride and "Manual water" or "Original water",w.valid or 0,100*w.coverage)
    end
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
    local c=Suite.Creator
    if c.p95 then
        label.Text..=string.format("\nP50 %.1f | P95 %.1f | P99 %.1f ms\nPeak %.1f ms | %d slow / %d samples",c.p50,c.p95,c.p99,c.worst,c.spikes,c.sampleCount or 0)
    end

end
rowButton(performanceSection,"Reset Adaptive Quality",function()
    Performance.setTier(0);Performance.bad=0;Performance.good=0
    Performance.lastChange=os.clock();Performance.resetWindow()
    Performance.draw();status="Adaptive quality reset";syncControls()
end)
-- 30-second measurement through the existing render sampler. Client timings
-- are not OBS encoder or output frame statistics.
Suite.Benchmark={}
function Suite.Benchmark.stats(samples,target)
    if #samples<30 then return nil,"Insufficient frame samples" end
    if type(target)~="number" or target~=target or target<30 or target>120 then return nil,"Invalid target" end
    local sum,slow=0,0
    for _,ms in ipairs(samples) do
        if type(ms)~="number" or ms~=ms or ms<=0 or ms==math.huge then return nil,"Invalid sample" end
        sum+=ms;if ms>1500/target then slow+=1 end
    end
    local list=table.clone(samples);table.sort(list)
    local n=#list
    local r={Frames=n,Seconds=sum/1000,FPS=1000*n/sum,Median=(list[math.floor((n+1)/2)]+list[math.ceil((n+1)/2)])/2,P95=list[math.ceil(n*.95)],P99=list[math.ceil(n*.99)],Peak=list[n],SlowPercent=100*slow/n,Target=target}
    r.Stable=r.FPS>=target*.95 and r.P95<=1200/target and r.P99<=1800/target and r.SlowPercent<=2
    return r
end
function Suite.Benchmark.frame(dt)
    local j=Suite.Benchmark.job
    if not j then return end
    if #j.samples>=12000 or dt~=dt or dt<=0 or dt>=10 then j.invalid=true;return end
    j.samples[#j.samples+1]=1000*dt
end
function Suite.Benchmark.cancel(message)
    local b=Suite.Benchmark;b.job=nil
    if b.label and b.label.Parent then b.label.Text=message or "Canceled" end
end
function Suite.Benchmark.start()
    local b=Suite.Benchmark
    if b.job or (Suite.Recommend and Suite.Recommend.job) or not S.enabled then status="Finish active analysis or enable suite first";syncControls();return end
    local j={samples={},target=S.targetFPS,started=os.clock(),settings=snapshot(),startTier=Performance.level()}
    b.job=j
    task.spawn(function()
        while Suite.Alive and b.job==j and os.clock()-j.started<30 do
            if not S.enabled or S.targetFPS~=j.target or j.invalid then b.cancel("Benchmark canceled: invalid or changed settings");return end
            for key,value in pairs(j.settings) do if S[key]~=value then b.cancel("Benchmark canceled: settings changed");return end end
            b.label.Text=string.format("Measuring %.0f / 30 s • %d frames",os.clock()-j.started,#j.samples)
            task.wait(.5)
        end
        if b.job~=j then return end
        if not Suite.Alive or not S.enabled or j.invalid then b.cancel("Benchmark canceled");return end
        for key,value in pairs(j.settings) do if S[key]~=value then b.cancel("Benchmark canceled: settings changed");return end end
        local result,reason=b.stats(j.samples,j.target);b.job=nil
        if not result or result.Seconds<25 then b.label.Text=reason or "Insufficient sample duration";return end
        result.StartTier=j.startTier;result.EndTier=Performance.level()
        b.previous=b.result;b.result=result
        local msg=string.format("%.1f FPS | P50 %.1f | P95 %.1f | P99 %.1f ms\nPeak %.1f ms | slow %.1f%% | %s for %d FPS",result.FPS,result.Median,result.P95,result.P99,result.Peak,result.SlowPercent,result.Stable and "Stable" or "Not stable",result.Target)
        if b.previous and b.previous.Target==result.Target then msg..=string.format("\nPrevious P95 %.1f ms | FPS %.1f",b.previous.P95,b.previous.FPS) end
        b.label.Text=msg
    end)
end
PresetUI.recordPerf=section(pages.performance,"RECORDING FRAME-TIME VALIDATION")
Suite.Benchmark.label=make("TextLabel",PresetUI.recordPerf,{Size=UDim2.new(1,0,0,82),BackgroundTransparency=1,TextWrapped=true,TextColor3=sub,Font=Enum.Font.BuilderSans,TextSize=12,Text="No benchmark. Client frame timing only; OBS encoding and dropped frames are not measured."})
rowButton(PresetUI.recordPerf,"Run 30-second benchmark",Suite.Benchmark.start)
rowButton(PresetUI.recordPerf,"Cancel benchmark",function() Suite.Benchmark.cancel() end)
-- Phase 12: diagnostics read the current client state on demand.
-- No player names, account IDs, positions, file paths or network calls.
function Suite:GetVisualReport()
    local nativeSlots=0
    for source,layer in pairs(layers) do if source==layer then nativeSlots+=1 end end
    local report={Rain={Enabled=S.rainEnabled,Active=Suite.Rain.active,Coverage=Suite.Rain.coverage,Wetness=Suite.Rain.wetness},LensRain={Enabled=S.lensRainEnabled,Sync=S.lensRainSync,Pool=#Suite.LensRain.drops},Appearance={Theme=S.uiTheme,Motion=S.uiMotion,Compact=S.uiCompact},Water={Guard=S.waterLightGuard,Override=S.waterOverride,Coverage=Suite.Water.coverage,ValidSamples=Suite.Water.valid},Shafts=Suite.ShaftDiagnostics,DisplayLook=S.displayLook,Benchmark=Suite.Benchmark.result,NativeMapGlossCount=nativeSlots,GlassOverlayCount=layerCount-nativeSlots,Version="5.1.5",Studio=RunService:IsStudio(),Enabled=S.enabled,
        Recommendation=Suite.Recommend.report and table.clone(Suite.Recommend.report) or nil,
        FrameP95Ms=Suite.Creator.p95,FrameP99Ms=Suite.Creator.p99,PeakSampleMs=Suite.Creator.worst,SlowFrames=Suite.Creator.spikes,
        PathPoints=#Suite.Creator.points,ExposureLocked=S.exposureLock,VerticalGuide=S.verticalGuide,
        CinematicV4=Suite.V4.active(),V4Authorized=Suite.V4.allowed(),V4Exposure=Suite.V4.exposure,
        FreecamActive=Suite.Freecam~=nil and Suite.Freecam.active,FreecamArmed=Suite.Creator.freecamArmed,FreecamAuthorized=Suite.FreecamAllowed(),
        MenuKey=S.menuKey,FreeCursor=S.freeCursor,
        Preset=S.quality,GlossMode=if Suite.V4.active() then "Material preserving" elseif S.enhancedCharGloss or S.preserveTextures then "Material preserving" else "Direct",GlossRequested=S.charReflectance,
        GlossyHead=S.shinyHead,GlossyAccessories=S.shinyAccessories,
        GlossyHair=S.shinyHair,GlossyHeadAccessories=S.shinyHeadAccessories,LightingMode=S.mode,CinematicStrength=S.cinematicStrength,
        OriginalMaterial=if Suite.V4.active() or S.enhancedCharGloss or S.preserveTextures then "Preserved" else "SmoothPlastic",WetMode=S.wetMode,
        VisualFidelity=S.visualFidelity,TextureDetail=S.textureDetail,SpecularBalance=S.specularBalance,
        LightingEnabled=S.lightingEnabled,EnvironmentSpecular=safeGet(Lighting,"EnvironmentSpecularScale"),
        ActualExposure=safeGet(Lighting,"ExposureCompensation"),ActualBrightness=safeGet(Lighting,"Brightness"),
        ColorCorrectionStatus=if S.enabled and S.lightingEnabled then gradeState.status or "Not evaluated" else "Off",
        SmartCorrection=Suite.ColorDiagnostics,CelestialSky=Suite.CelestialDiagnostics,
        GlobalIllumination=Suite.GIDiagnostics,Optics=Suite.OpticsDiagnostics,Weather=Suite.WeatherDiagnostics,
        OverlayCount=layerCount,OverlayBudget=Performance.budget(),
        PerformanceTier=Performance.names[Performance.level()+1],
        LastVisualError=Suite.LastVisualError and "A visual update reported an error; inspect local Output" or nil,
        Character={Eligible=0,Excluded=0,Protected=0,Managed=0,VisibleReflectance=0,Classes={}}}
    local char=LocalPlayer.Character
    if char then
        for _,part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                local target=MaterialEngine.directTarget(part,char,S.shinyAccessories,S.shinyHead,S.shinyHair,S.shinyHeadAccessories)
                if not target then report.Character.Excluded+=1
                else
                    report.Character.Eligible+=1
                    report.Character.Classes[target]=(report.Character.Classes[target] or 0)+1
                    if part.Reflectance>.01 then report.Character.VisibleReflectance+=1 end
                end
                if partOriginals[part] then report.Character.Managed+=1 end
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
    -- Validate legacy fixtures against the legacy path, even if V4 was selected.
    local selectedV4=S.cinematicV4
    local selectedEnhanced=S.enhancedCharGloss
    local selectedPreserve=S.preserveTextures
    S.cinematicV4=false;S.enhancedCharGloss=false;S.preserveTextures=false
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
        assert(MaterialEngine.directTarget(torso,model,true,false)=="body")
        assert(MaterialEngine.directTarget(r15,model,true,false)=="body")
    end)
    check("Head toggle and permanent root exclusion",function()
        assert(MaterialEngine.directTarget(head,model,true,false)==nil)
        assert(MaterialEngine.directTarget(head,model,true,true)=="body")
        assert(MaterialEngine.directTarget(root,model,true,true)==nil)
        head.Material=Enum.Material.Plastic
        head.Reflectance=.1
        assert(MaterialEngine.applyDirect(head,model,.5,true,true))
        assert(head.Material==Enum.Material.SmoothPlastic and near(head.Reflectance,.5))
        assert(not MaterialEngine.applyDirect(head,model,.5,true,false))
        assert(head.Material==Enum.Material.Plastic and near(head.Reflectance,.1))
    end)
    check("Explicit material opt-out",function()
        torso:SetAttribute("XWM_PreserveMaterial",true)
        assert(not MaterialEngine.applyDirect(torso,model,.3,true,true))
        torso:SetAttribute("XWM_PreserveMaterial",nil)
    end)
    check("Adaptive map PBR protection",function()
        local mesh=makeFixture("MeshPart",model,"LeftUpperArm")
        makeFixture("SurfaceAppearance",mesh)
        assert(MaterialEngine.protectedSurface(mesh))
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
    check("Weather, lens and presentation settings",function()
        assert(PresetUI.validate({rainEnabled=true,rainIntensity=.55,rainDirection=-180,lensSize=1.5,uiTheme="AMOLED",uiMotion="Premium",uiWidth=880,uiCompact=true}))
        assert(PresetUI.validate({rainSpeed=1000})==nil and PresetUI.validate({lensLifetime=0})==nil)
        assert(PresetUI.validate({uiTheme="Other"})==nil and PresetUI.validate({uiMotion="Other"})==nil)
        assert(PresetUI.validate({rainDensity=0/0})==nil and PresetUI.validate({uiWidth=math.huge})==nil)
        assert(Suite.Rain.budget(0)==5 and Suite.Rain.budget(3)==1)
        assert(Suite.LensRain.cap(0)==24 and Suite.LensRain.cap(3)==4)
        assert(near(Suite.Rain.wetStep(0,1,6,45),.5))
        assert(near(Suite.Rain.wetStep(.5,0,45,45),0))
    end)
    check("Reject invalid configuration",function()
        assert(PresetUI.validate({shinyHead="true"})==nil)
        assert(PresetUI.validate({targetFPS=999})==nil)
        assert(PresetUI.validate({charReflectance="1"})==nil)
    end)
    check("GI / optical / weather validation and bounded tint",function()
        assert(PresetUI.validate({giMode="Ultra",giStrength=.8,giDistance=32,motionBlurMax=5,weatherMode="Storm Sky",cloudDensity=.8}))
        assert(PresetUI.validate({giMode="unsupported"})==nil)
        assert(PresetUI.validate({giDistance=1000})==nil)
        assert(PresetUI.validate({motionBlurMax=20})==nil)
        assert(PresetUI.validate({weatherMode="invalid"})==nil)
        assert(Suite.GIBudgets.Performance==4 and Suite.GIBudgets.Balanced==8 and Suite.GIBudgets.Ultra==16 and Suite.GIBudgets.Cinematic==24)
        assert(near(Suite.GI.direction(3,8).Magnitude,1))
        local tint=Suite.GI.tintFromColor(Color3.new(.9,.2,.1),.22)
        assert(tint.R<=1 and tint.G<=1 and tint.B<=1 and tint.B>=.8)
    end)
    check("Smart and celestial settings validation",function()
        assert(PresetUI.validate({smartLook="Clean HD",smartStrength=.7,celestialTime=23.5,celestialLatitude=-23,celestialMoonSize=18,celestialSunTexture="1234567890"}))
        assert(PresetUI.validate({smartLook="invalid"})==nil)
        assert(PresetUI.validate({celestialTime=24})==nil)
        assert(PresetUI.validate({celestialLatitude=91})==nil)
        assert(PresetUI.validate({celestialSunTexture="https://example.com"})==nil)
        assert(Suite.IsCelestialTextureId("") and Suite.IsCelestialTextureId("1234"))
        assert(not Suite.IsCelestialTextureId("000") and not Suite.IsCelestialTextureId("1e4"))
        assert(near(Suite.CelestialSky.altitude(Vector3.new(0,1,0)),90))
        assert(near(Suite.CelestialSky.altitude(Vector3.new(0,-1,0)),-90))
        local original=S.smartCorrectionEnabled
        S.smartCorrectionEnabled=false
        local disabled=Suite.SmartColor.evaluate(Color3.new(.8,.5,.2),1,0,.45,4,MODE_PROFILES.Auto)
        S.smartCorrectionEnabled=original
        assert(near(disabled.Brightness,0) and near(disabled.Contrast,0) and near(disabled.Saturation,0))
        local fixture=makeFixture("Sky")
        fixture.SunAngularSize=12
        assert(managedSet(fixture,"SunAngularSize",25))
        restoreManaged(fixture)
        assert(near(fixture.SunAngularSize,12))
    end)
    check("20 cinematic modes and validated independent toggles",function()
        assert(#Suite.CinematicOrder==20)
        local seen={}
        for _,name in ipairs(Suite.CinematicOrder) do
            assert(not seen[name] and Suite.CinematicProfiles[name] and MODE_PROFILES[name])
            seen[name]=true
            assert(PresetUI.validate({mode=name,cinematicStrength=.5,shinyHair=true,shinyHeadAccessories=false}))
        end
        assert(PresetUI.validate({cinematicStrength=1.5})==nil)
    end)
    check("Accept valid partial configuration and ignore retired modes",function()
        local clean=PresetUI.validate({glossMode="Legacy",charReflectance=.3,shinyHead=true,targetFPS=60})
        assert(clean and clean.glossMode==nil and clean.charReflectance==.3 and clean.shinyHead==true)
    end)
    check("Direct character gloss and restore",function()
        local folder=makeFixture("Folder",model,"CustomBody")
        local body=makeFixture("Part",folder,"CustomMesh")
        body.Material=Enum.Material.Fabric
        body.Reflectance=.1
        assert(MaterialEngine.applyDirect(body,model,.3,true,false))
        assert(body.Material==Enum.Material.SmoothPlastic and near(body.Reflectance,.3))
        assert(MaterialEngine.applyDirect(body,model,1,true,false))
        assert(near(body.Reflectance,1))
        restorePart(body)
        assert(body.Material==Enum.Material.Fabric and near(body.Reflectance,.1))
        local acc=makeFixture("Accessory",model,"CustomAccessory")
        local handle=makeFixture("Part",acc,"Handle")
        assert(MaterialEngine.directTarget(handle,model,true,false)=="accessory")
        assert(MaterialEngine.directTarget(handle,model,false,true)==nil)
        local weld=makeFixture("WeldConstraint",handle,"AccessoryWeld")
        weld.Part0=handle;weld.Part1=head
        assert(MaterialEngine.directTarget(handle,model,true,false)==nil)
        assert(MaterialEngine.directTarget(handle,model,true,true)==nil)
        assert(MaterialEngine.directTarget(handle,model,true,false,false,true)=="headAccessory")
        -- A legacy/unknown hair accessory can be identified by its attachment.
        makeFixture("Attachment",head,"HairAttachment")
        makeFixture("Attachment",handle,"HairAttachment")
        assert(MaterialEngine.directTarget(handle,model,true,true,false,true)==nil)
        assert(MaterialEngine.directTarget(handle,model,false,false,true,false)=="hair")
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
    check("V4 exposure bounds and night protection",function()
        local black=Color3.new(0,0,0)
        local white=Color3.new(1,1,1)
        local night=Suite.V4.exposureDelta(1,0,black,white,0,1,1)
        local day=Suite.V4.exposureDelta(0,1,black,white,.45,4,1)
        local off=Suite.V4.exposureDelta(1,1,black,white,0,1,0)
        assert(night>=0 and night<=.019 and day>=-.14 and day<=0 and near(off,0))
        assert(Suite.V4.wetCaps.polished>Suite.V4.wetCaps.stone)
        assert(Suite.V4.glossCaps.fabric==nil and Suite.V4.budgetFactors[4]==0)
    end)
    check("Enhanced classification, settings and gloss preservation",function()
        assert(PresetUI.validate({wetMode="V9 Enhanced",enhancedCharGloss=true,enhancedMapGloss=.8}))
        assert(PresetUI.validate({enhancedMapGloss=2})==nil)
        local tree=makeFixture("Model",nil,"OakTree")
        local leaf=makeFixture("Part",tree,"Leaf001")
        local road=makeFixture("Part",nil,"Street001")
        assert(ReflectionEngine.vegetation(leaf) and not ReflectionEngine.vegetation(road))
        local metal=makeFixture("Part",model,"RightHand");metal.Material=Enum.Material.Metal
        S.enhancedCharGloss=true
        local oldWeight=S.glossBodyWeight;S.glossBodyWeight=1
        local ok,err=pcall(function()
            assert(MaterialEngine.applyDirect(metal,model,1,true,false))
            assert(metal.Material==Enum.Material.Metal and metal.Reflectance>0)
            restorePart(metal)
            assert(metal.Material==Enum.Material.Metal and near(metal.Reflectance,0))
        end)
        S.enhancedCharGloss=false;S.glossBodyWeight=oldWeight
        assert(ok,err)
    end)
    check("Display profile bounds and dark-scene guard",function()
        local off=Suite.Display.target("Off",1,1,1);assert(near(off,0))
        local bright=Suite.Display.target("AMOLED Premium",1,1,0)
        local dark=Suite.Display.target("AMOLED Premium",1,1,1)
        assert(dark<bright and dark>0)
        assert(PresetUI.validate({displayLook="AMOLED Premium",shaftEnabled=true,shaftBudget=6,foliageGloss=.8}))
        assert(not PresetUI.validate({displayLook="Invalid"}))
        assert(not PresetUI.validate({shaftBudget=99}))
    end)
    check("Shaft limits and profile response",function()
        assert(Suite.Shafts.cap(12,0)==12 and Suite.Shafts.cap(12,3)==0)
        assert(Suite.Shafts.alpha(0,1,1,1)==0)
        assert(Suite.Shafts.alpha(1,1,1,1)>Suite.Shafts.alpha(1,0,1,1))
        local normal,t,w=Suite.Shafts.dimensions(Vector3.new(8,10,.2),CFrame.new())
        assert(near(t,.2) and near(w,8) and near(math.abs(normal.Z),1))
    end)
    check("Avatar focus envelope preserves target during focus transition",function()
        local radius,covered=CameraEngine.focusEnvelope(20,5,30,4)
        assert(radius==14 and covered)
        radius,covered=CameraEngine.focusEnvelope(1,2,180,4)
        assert(radius==100 and not covered)
        assert(CameraEngine.focusEnvelope(20,5,nil,nil)==5)
    end)
    check("Frame-time validation rejects stutter",function()
        local smooth,stutter={},{}
        for i=1,120 do smooth[i]=1000/60;stutter[i]=if i%10==0 then 70 else 10 end
        assert(Suite.Benchmark.stats(smooth,60).Stable)
        assert(not Suite.Benchmark.stats(stutter,60).Stable)
        assert(Suite.Benchmark.stats({10,20},60)==nil)
    end)
    check("V5 water guard and settings validation",function()
        assert(near(Suite.Water.factor(0,1),1))
        assert(near(Suite.Water.factor(1,1),.28))
        assert(PresetUI.validate({waterLightGuard=true,waterGuardStrength=.85,waterOverride=false,protectAvatarFocus=true,preserveTextures=true,clarityStrength=.2,giResponse=.65}))
        assert(not PresetUI.validate({waterGuardStrength=2}))
        assert(not PresetUI.validate({clarityStrength=0/0}))
        assert(not PresetUI.validate({giResponse=math.huge}))
    end)
    check("V5 total beam opacity stays bounded",function()
        for _,softness in ipairs({0,.5,1}) do
            local sum=0
            for i=1,3 do sum+=Suite.Shafts.alpha(1,softness,1,i) end
            assert(sum<=.4)
        end
    end)
    check("V5 performance decisions and rollback",function()
        local bad,good=Performance.classifyWindow(60,0,16.67,16.67,120,60)
        assert(not bad and good)
        bad,good=Performance.classifyWindow(115,.04,12,70,200,60)
        assert(bad and not good)
        local before={FPS=60,Stability=98,P95Ms=17,P99Ms=20,SlowPercent=1}
        assert(not Performance.regressed(before,before,60))
        assert(Performance.regressed(before,{FPS=120,Stability=95,P95Ms=14,P99Ms=70,SlowPercent=6},60))
    end)
    check("V5 material-preserving character path",function()
        S.preserveTextures=true
        local oldWeight=S.glossBodyWeight;S.glossBodyWeight=1
        local metal=makeFixture("Part",model,"LeftHand")
        metal.Material=Enum.Material.Metal;metal.Reflectance=0
        local ok,err=pcall(function()
            assert(MaterialEngine.applyDirect(metal,model,.8,true,false,false,false))
            assert(metal.Material==Enum.Material.Metal and metal.Reflectance>0)
            restorePart(metal)
            assert(metal.Material==Enum.Material.Metal and near(metal.Reflectance,0))
        end)
        S.glossBodyWeight=oldWeight;assert(ok,err)
    end)
    S.cinematicV4=selectedV4;S.enhancedCharGloss=selectedEnhanced;S.preserveTextures=selectedPreserve
    check("Overlay count within current budget",function()
        assert(layerCount>=0 and layerCount<=Performance.budget())
    end)
    for i=#fixtures,1,-1 do
        restoreManaged(fixtures[i])
        fixtures[i]:Destroy()
    end
    return results
end
PresetUI.diagnostics=section(pages.diagnostics,"RUNTIME DIAGNOSTICS")
PresetUI.reportBox=make("TextBox",PresetUI.diagnostics,{Size=UDim2.new(1,0,0,120),
    BackgroundColor3=dark,Text="Generate a visual report",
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
PresetUI.keySection=section(pages.keybinds,"MENU SHORTCUT")
PresetUI.keyStatus=make("TextLabel",PresetUI.keySection,{Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,
    TextColor3=fg,Font=Enum.Font.BuilderSansMedium,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left})
redraw[#redraw+1]=function()
    PresetUI.keyStatus.Text="Open / close Visual Suite: "..S.menuKey
end
optionGrid(PresetUI.keySection,Suite.MenuKeys,"menuKey",function(key)
    if Suite.MenuKeyAllowed(key) then S.menuKey=key;status="Menu key: "..key end
end,2)
toggle(PresetUI.keySection,"Free cursor while menu is open","freeCursor","uiInput")
rowButton(PresetUI.keySection,"Reset Menu Shortcut",function()
    S.menuKey="RightAlt";S.freeCursor=true;PresetUI.syncCursor();status="Menu shortcut reset";syncControls()
end)
make("TextLabel",PresetUI.keySection,{Size=UDim2.new(1,0,0,58),BackgroundTransparency=1,TextWrapped=true,
    Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub,TextXAlignment=Enum.TextXAlignment.Left,
    Text="One active menu key at a time. Right Ctrl is reserved for VD Hub. Camera shortcuts are separate. The launcher also opens the menu."})
local d=section(pages.system,"SYSTEM")
rowButton(d,"Open Keybind Settings",function()
    PresetUI.search.Text="";showTab("keybinds");syncControls()
end)
slider(d,"Interface Scale","uiScale",.75,1.2,"ui")
rowButton(d,"Center Window / Reset UI Scale",function()
    S.uiScale=1;if PresetUI.resize then PresetUI.resize() end;if PresetUI.centerWindow then PresetUI.centerWindow() end;status="Interface reset";syncControls()
end)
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
end,PresetUI.theme.button)
rowButton(d,"Preset Glossy",function()
    S.quality="Custom"
    S.charReflectance=.52;S.overlayReflectance=.1
    S.overlayTransparency=.82;S.overlayDarkness=.1
    S.brightness=2.3;S.exposure=.10;S.bloomIntensity=.18
    S.contrast=.17;S.saturation=.13
    fullApply();refreshLayers();status="Preset Glossy aktif";syncControls()
end,PresetUI.theme.button)
rowButton(d,"Preset Wet Rain",function()
    S.quality="Custom"
    S.charReflectance=.40;S.overlayReflectance=.13
    S.overlayTransparency=.80;S.overlayDarkness=.16
    S.brightness=2.1;S.exposure=.02;S.bloomIntensity=.12
    S.contrast=.14;S.saturation=.09
    fullApply();refreshLayers();status="Preset Wet Rain aktif";syncControls()
end,PresetUI.theme.button)
rowButton(d,"Restore Original",function()
    restoreAll();syncControls()
end,PresetUI.theme.danger)

do
    local function note(holder,txt,height)
        return make("TextLabel",holder,{Size=UDim2.new(1,0,0,height or 38),BackgroundTransparency=1,Text=txt,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub})
    end
    local panel=section(pages.appearance,"FLUID UI • APPEARANCE")
    optionGrid(panel,{"Dark","AMOLED","Glass","Soft Gray"},"uiTheme",function(v) S.uiTheme=v;changed("presentation") end,2)
    local palette=make("Frame",panel,{Size=UDim2.new(1,0,0,54),BackgroundColor3=muted,BorderSizePixel=0})
    corner(palette,12)
    PresetUI.index(panel,"Live Theme Preview",palette)
    local chips={}
    for i=1,4 do
        local chip=make("Frame",palette,{Position=UDim2.new((i-1)/4,7,0,7),Size=UDim2.new(.25,-14,1,-14),BorderSizePixel=0})
        corner(chip,8);chips[i]=chip
    end
    redraw[#redraw+1]=function()
        local colors={dark,PresetUI.theme.sidebar,PresetUI.theme.button,blue}
        for i,chip in ipairs(chips) do chip.BackgroundColor3=colors[i] end
    end
    note(panel,"Glass uses translucent panels, not a full-screen blur.")
    toggle(panel,"Compact Mode","uiCompact","presentation")
    optionGrid(panel,{"Premium","Balanced","Performance"},"uiMotion",function(v) S.uiMotion=v;changed("presentation") end,3)
    note(panel,"Premium: ripple, subtle parallax and spring motion. Balanced: subtle transitions. Performance: instant controls.")
    slider(panel,"Window Width","uiWidth",420,1280,"ui")
    slider(panel,"Window Height","uiHeight",360,900,"ui")
    rowButton(panel,"Reset Window Size & Position",function()
        S.uiWidth=880;S.uiHeight=600;S.uiScale=1
        if PresetUI.resize then PresetUI.resize() end
        if PresetUI.centerWindow then PresetUI.centerWindow() end
        saveContainer();syncControls()
    end)
    rowButton(panel,"Save Interface Preferences",function() status=if saveContainer() then "Interface saved locally" else "Interface saved for this session";syncControls() end)
    local rec=section(pages.recent,"RECENTLY CHANGED")
    note(rec,"Last 12 manual edits in this session. Select an entry to reopen its category.")
    for i=1,12 do
        local btn=rowButton(rec,"",function()
            local entry=PresetUI.recent[i]
            if entry then
                PresetUI.search.Text="";showTab(entry.tab);syncControls()
                task.defer(function()
                    local page=pages[entry.tab];local row=entry.row
                    if Suite.Alive and page and row and row.Parent and row:IsDescendantOf(page) and S.selectedTab==entry.tab then
                        local y=page.CanvasPosition.Y+(row.AbsolutePosition.Y-page.AbsolutePosition.Y)/math.max(.1,scale.Scale)
                        page.CanvasPosition=Vector2.new(0,math.max(0,y-12))
                    end
                end)
            end
        end)
        PresetUI.holderIndex[rec].rows[btn]=nil
        redraw[#redraw+1]=function()
            local entry=PresetUI.recent[i]
            btn.Visible=entry~=nil
            if entry then btn.Text=entry.label.."  ·  "..string.sub(entry.value,1,35) end
        end
    end
    local empty=note(rec,"No manual changes yet.",28)
    redraw[#redraw+1]=function() empty.Visible=#PresetUI.recent==0 end
    rowButton(rec,"Clear History",function() table.clear(PresetUI.recent);syncControls() end)
    local weather=section(pages.rain,"LOCAL RAIN SIMULATION")
    note(weather,"Camera-local precipitation, roof sampling and pooled particles. Does not replace authored weather or simulate fluid physics.",52)
    toggle(weather,"Enable Rain","rainEnabled","rain")
    slider(weather,"Intensity","rainIntensity",0,1,"rain")
    slider(weather,"Density","rainDensity",0,1,"rain")
    slider(weather,"Fall Speed","rainSpeed",25,110,"rain")
    slider(weather,"Wind Strength","rainWind",0,30,"rain")
    slider(weather,"Wind Direction (degrees)","rainDirection",-180,180,"rain")
    toggle(weather,"Protect Covered Areas","rainIndoor","rain")
    toggle(weather,"Ground Splash","rainSplash","rain")
    toggle(weather,"Water Ripple","rainRipple","rain")
    toggle(weather,"Subtle Lightning Glow (optional)","rainLightning","rain")
    toggle(weather,"Rain-driven Wetness","rainDynamicWet","rain")
    slider(weather,"Drying Time (seconds)","rainDrySeconds",10,120,"rain")
    note(weather,"Dynamic wetness scales the existing wet-film strength, not character gloss. Indoor detection is approximate.",48)
    local live=note(weather,"Waiting for weather samples",32)
    Suite.Rain.draw=function() live.Text=string.format("Outdoor cells %.0f%% • wetness %.0f%% • max cells %d",Suite.Rain.coverage*100,Suite.Rain.wetness*100,Suite.Rain.budget(Performance.level())) end
    redraw[#redraw+1]=Suite.Rain.draw
    local function weatherPreset(intensity,density,speed,wind)
        S.rainEnabled=true;S.rainIntensity=intensity;S.rainDensity=density;S.rainSpeed=speed;S.rainWind=wind
        status="Rain preset applied";syncControls()
    end
    rowButton(weather,"Light Rain",function() weatherPreset(.28,.4,45,3) end)
    rowButton(weather,"Cinematic Rain",function() weatherPreset(.65,.7,65,8) end)
    rowButton(weather,"Heavy Rain",function() weatherPreset(.9,.9,90,20) end)
    rowButton(weather,"Stop Rain / Begin Drying",function() S.rainEnabled=false;status="Rain stopped";syncControls() end)
    local lens=section(pages.lens,"LENS WATER DROPLETS")
    note(lens,"Screen-space droplets slide and fade like water on a camera lens. Simulated glass appearance; no real scene refraction.",52)
    toggle(lens,"Lens Droplets","lensRainEnabled","lens")
    toggle(lens,"Sync With Rain / Roof","lensRainSync","lens")
    slider(lens,"Lens Wetness","lensWetness",0,1,"lens")
    slider(lens,"Droplet Size","lensSize",.5,2,"lens")
    slider(lens,"Droplet Density","lensDensity",0,1,"lens")
    slider(lens,"Droplet Visibility","lensOpacity",0,1,"lens")
    slider(lens,"Flow / Streaks","lensFlow",0,1,"lens")
    slider(lens,"Lifetime (seconds)","lensLifetime",2,20,"lens")
    slider(lens,"Evaporation","lensEvaporation",0,1,"lens")
    toggle(lens,"Camera Motion Response","lensMotion","lens")
    rowButton(lens,"Clean Lens",function() Suite.LensRain.clean();status="Lens cleaned";syncControls() end)
    rowButton(lens,"Test Lens Droplets (manual)",function() S.lensRainEnabled=true;S.lensRainSync=false;status="Manual lens preview enabled";syncControls() end)
    local function preview(page,titleText,description,labels,drawFn)
        local holder=section(page,titleText)
        note(holder,description,42)
        local frame=make("Frame",holder,{Size=UDim2.new(1,0,0,70),BackgroundColor3=muted,BorderSizePixel=0})
        corner(frame,8)
        local chips={}
        for i,label in ipairs(labels) do
            local chip=make("Frame",frame,{Position=UDim2.new((i-1)/#labels,4,0,5),Size=UDim2.new(1/#labels,-8,0,38),BorderSizePixel=0})
            corner(chip,5)
            make("TextLabel",frame,{Position=UDim2.new((i-1)/#labels,0,0,46),Size=UDim2.new(1/#labels,0,0,18),BackgroundTransparency=1,Text=label,TextColor3=sub,TextSize=10,Font=Enum.Font.BuilderSans})
            chips[i]=chip
        end
        redraw[#redraw+1]=function() drawFn(chips) end
        return holder
    end
    preview(pages.color,"LIVE COLOR SWATCH","Illustrative neutral patches respond to temperature, tint and saturation; not a sampled game image.",{"Reference","Warm / cool","Graded"},function(c)
        local k=clamp((S.colorTemperature-6500)/3000,-1,1)
        local t=S.colorTint*.1
        c[1].BackgroundColor3=Color3.fromRGB(150,150,150)
        c[2].BackgroundColor3=Color3.new(clamp(.59-k*.16,0,1),clamp(.59+t,0,1),clamp(.59+k*.16,0,1))
        c[3].BackgroundColor3=c[2].BackgroundColor3:Lerp(Color3.new(.59,.59,.59),clamp(.4-S.saturation,0,1))
    end)
    preview(pages.varnish,"MATERIAL RESPONSE PREVIEW","Illustrative dry, wet and glossy swatches. These are not physical reflection samples.",{"Dry","Wet","Gloss"},function(c)
        c[1].BackgroundColor3=Color3.fromRGB(100,105,109)
        c[2].BackgroundColor3=Color3.fromRGB(100,105,109):Lerp(Color3.fromRGB(41,48,55),Suite.Rain.strength(S.wetStrength))
        c[3].BackgroundColor3=Color3.fromRGB(100,105,109):Lerp(Color3.fromRGB(215,225,233),S.reflectionBalance)
    end)
    preview(pages.lighting,"LIGHTING RANGE PREVIEW","Illustrative shadow, midtone and highlight patches respond to the brightness/exposure controls.",{"Shadow","Midtone","Highlight"},function(c)
        for i,v in ipairs({.15,.45,.82}) do local x=clamp(v*(S.brightness/1.95)*2^S.exposure,0,1);c[i].BackgroundColor3=Color3.new(x,x,x) end
    end)
    preview(pages.blur,"FOCUS RANGE PREVIEW","A distance indicator, not a simulated blur image. Bright patches indicate distances inside your manual focus radius.",{"Near 5","Subject 24","Far 80"},function(c)
        for i,v in ipairs({5,24,80}) do local x=if not S.dofEnabled or math.abs(v-S.dofFocusDistance)<=S.dofInFocusRadius then .75 else .24;c[i].BackgroundColor3=Color3.new(x,x,x) end
    end)
    preview(pages.rain,"RAIN INTENSITY PREVIEW","Illustrative density comparison; the real effect remains visible in the scene.",{"Light","Current","Heavy"},function(c)
        c[1].BackgroundColor3=Color3.fromRGB(44,54,63)
        c[2].BackgroundColor3=Color3.fromRGB(44,54,63):Lerp(Color3.fromRGB(147,179,204),S.rainIntensity*S.rainDensity)
        c[3].BackgroundColor3=Color3.fromRGB(147,179,204)
    end)
    local lensPreview=section(pages.lens,"LENS PREVIEW")
    note(lensPreview,"Illustrative droplet size, visibility and streak length.",30)
    local glass=make("Frame",lensPreview,{Size=UDim2.new(1,0,0,90),BackgroundColor3=Color3.fromRGB(37,51,64),BorderSizePixel=0,ClipsDescendants=true})
    corner(glass,8)
    local droplets={}
    for i,pos in ipairs({{.12,.3},{.32,.7},{.51,.25},{.69,.6},{.87,.35}}) do
        local drop=make("Frame",glass,{Position=UDim2.fromScale(pos[1],pos[2]),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=Color3.fromRGB(180,207,229),BorderSizePixel=0})
        corner(drop,100);local stroke=make("UIStroke",drop,{Color=Color3.fromRGB(221,235,249),Thickness=1})
        droplets[i]={frame=drop,stroke=stroke}
    end
    redraw[#redraw+1]=function()
        for i,d in ipairs(droplets) do
            local x=(8+i*2)*S.lensSize
            d.frame.Visible=i<=math.max(1,math.ceil(S.lensDensity*5))
            d.frame.Size=UDim2.fromOffset(x,x*(1+S.lensFlow*.65))
            d.frame.BackgroundTransparency=1-.22*S.lensOpacity
            d.stroke.Transparency=1-.65*S.lensOpacity
        end
    end
    local angle=section(pages.creator,"CAMERA ANGLE PREVIEW")
    note(angle,"Overhead framing guide. Shows the current preset angle; not a replacement for the game view.",40)
    local compass=make("Frame",angle,{Size=UDim2.new(1,0,0,130),BackgroundColor3=muted,BorderSizePixel=0})
    corner(compass,8)
    local subject=make("Frame",compass,{Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(22,30),BackgroundColor3=sub,BorderSizePixel=0})
    corner(subject,5)
    local points={}
    for i=1,8 do
        local a=(i-1)*math.pi/4
        local p=make("Frame",compass,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,math.sin(a)*78,.5,-math.cos(a)*48),Size=UDim2.fromOffset(9,9),BackgroundColor3=PresetUI.theme.border,BorderSizePixel=0})
        corner(p,10);points[i]=p
    end
    local caption=note(angle,"No angle selected",27)
    redraw[#redraw+1]=function()
        local f=Suite.Freecam
        local idx=f and f.angleIndex or 0
        for i,p in ipairs(points) do p.BackgroundColor3=if i==idx then fg else PresetUI.theme.border;p.Size=UDim2.fromOffset(if i==idx then 14 else 9,if i==idx then 14 else 9) end
        caption.Text=if f and idx>0 and f.angles[idx] then f.angles[idx][1] else "No angle selected"
    end
end
PresetUI.brandFooter=Suite.Brand.place(nav,{Name="SidebarBrand",LayoutOrder=9998,Size=UDim2.new(1,0,0,40),ZIndex=1},"clean",.34)
Suite.Brand.stage("Interface controls ready",.55,true)
-- XandMe Living Notch: cosmetic GUI only; no gameplay or external data access.
function PresetUI.createLivingNotch(host, subscribe, onOpen, getMotion, initialEdge, sampleVisual, getPrefs, onPosition)
    local UIS=game:GetService("UserInputService")
    local Tween=game:GetService("TweenService")
    local function new(class,parent,props)
        local o=Instance.new(class)
        for k,v in pairs(props) do o[k]=v end
        o.Parent=parent
        return o
    end
    local function round(o,r)
        new("UICorner",o,{CornerRadius=UDim.new(0,r)})
    end
    local function rect(parent,name,z,color)
        return new("Frame",parent,{Name=name,BackgroundColor3=color,BorderSizePixel=0,ZIndex=z,Active=false})
    end
    local black=Color3.fromRGB(9,9,12)
    local white=Color3.fromRGB(242,244,250)
    local button=new("TextButton",host,{Name="XandMeLivingNotch",Size=UDim2.fromOffset(152,44),
        Text="",BackgroundTransparency=1,BorderSizePixel=0,AutoButtonColor=false,Visible=false,
        Selectable=true,Active=true,ZIndex=35})
    local shape=new("Frame",button,{Name="Contour",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=35})
    local rows={}
    local depth=44
    for i=1,depth do rows[i]=rect(shape,"ContourRow",35,black) end
    local colors={
        Aurora={Color3.fromRGB(0,153,255),Color3.fromRGB(111,47,255)},
        Neon={Color3.fromRGB(0,223,190),Color3.fromRGB(0,121,255)},
        Sunset={Color3.fromRGB(255,142,51),Color3.fromRGB(220,64,147)},
        Emerald={Color3.fromRGB(0,172,126),Color3.fromRGB(111,240,158)},
        Monochrome={Color3.fromRGB(109,111,122),Color3.fromRGB(230,231,240)},
        Crimson={Color3.fromRGB(158,21,62),Color3.fromRGB(255,69,80)},
    }
    local function attachGlow(targetRows)
        local strips={}
        for i=25,depth do
            local frame=rect(targetRows[i],"LiquidGlow",targetRows[i].ZIndex+1,Color3.new(1,1,1))
            frame.Size=UDim2.fromScale(1,1);frame.BackgroundTransparency=1
            strips[i]={frame=frame,gradient=new("UIGradient",frame,{Rotation=0})}
        end
        return strips
    end
    local function paintGlow(strips,cfg,expression,side,phase)
        local key=cfg.glowColor
        if key=="Adaptive" then
            key=(expression=="error" or expression=="scared") and "Crimson" or
                (expression=="happy" or expression=="proud" or expression=="relieved") and "Emerald" or
                (expression=="dizzy" or expression=="nervous") and "Sunset" or "Aurora"
        end
        local palette=colors[key] or colors.Aurora
        local state=strips[25]
        if not state then return end
        local now=os.clock()
        local seq
        if state.target~=key or phase==0 then
            state.fromA,state.fromB=state.a or palette[1],state.b or palette[2]
            state.target,state.start=key,now
            state.done=false
        end
        if not state.done then
            local t=phase==0 and 1 or math.clamp((now-state.start)/.42,0,1)
            local mix=t*t*(3-2*t)
            state.a,state.b=state.fromA:Lerp(palette[1],mix),state.fromB:Lerp(palette[2],mix)
            seq=ColorSequence.new(state.a,state.b)
            state.done=t>=1
        end
        local vertical=side=="Left" or side=="Right"
        for i,item in pairs(strips) do
            local f=item.frame
            if seq then item.gradient.Color=seq end
            f.Visible=cfg.living and cfg.glow
            if not f.Visible then continue end
            
            local alpha=((i-24)/(depth-24))^1.6*cfg.glowIntensity/100
            local pulse=cfg.glowMotion=="Static" and 1 or (.85+.15*math.sin(phase))
            if cfg.glowMotion=="Wave" then pulse=.82+.18*math.sin(phase+i*.22) end
            f.BackgroundTransparency=1-math.clamp(alpha*pulse,0,1)
            item.gradient.Rotation=vertical and 90 or 0
        end
    end
    local glowStrips=attachGlow(rows)
    local info=new("TextLabel",button,{Name="IslandInformation",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text="",TextColor3=white,TextSize=11,Font=Enum.Font.BuilderSansMedium,ZIndex=37,TextTruncate=Enum.TextTruncate.AtEnd,Visible=false})
    local face=new("Frame",button,{Name="Face",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
        Size=UDim2.fromOffset(36,33),BackgroundTransparency=1,ZIndex=37})
    local eyes={}
    for i=1,2 do
        local eye=rect(face,"Eye"..i,38,white)
        eye.AnchorPoint=Vector2.new(.5,.5);eye.Size=UDim2.fromOffset(7,15);eye.Position=UDim2.fromOffset(i==1 and 10 or 26,13);round(eye,8);eyes[i]=eye
    end
    local mouth=rect(face,"Mouth",38,white)
    mouth.AnchorPoint=Vector2.new(.5,.5);mouth.Size=UDim2.fromOffset(7,2);mouth.Position=UDim2.fromOffset(18,26);round(mouth,6)
    local smiles={}
    for i=1,2 do
        local s=rect(face,"Smile"..i,38,white);s.AnchorPoint=Vector2.new(.5,.5);s.Size=UDim2.fromOffset(6,2);round(s,2);s.Visible=false;smiles[i]=s
    end
    local status=new("TextLabel",face,{Name="ExpressionAccent",BackgroundTransparency=1,
        Text="",TextSize=11,TextColor3=Color3.fromRGB(167,190,245),Font=Enum.Font.BuilderSansBold,
        Size=UDim2.fromOffset(20,20),Position=UDim2.fromOffset(28,-5),ZIndex=39})
    local modes={
        idle={7,15,0,0,0,0,7,2,""},
        friendly={9,10,-8,0,8,0,10,3,""},
        happy={10,5,-20,-1,20,-1,12,4,""},
        excited={9,9,45,-1,45,-1,11,5,"+"},
        proud={8,11,-8,-1,8,-2,10,3,"+"},
        curious={8,13,0,0,0,-3,6,3,"?"},
        confused={9,14,-9,-1,12,3,8,2,"?"},
        surprised={11,17,0,-2,0,-2,6,7,"!"},
        nervous={7,16,-8,0,8,0,8,2,"!"},
        scared={8,19,-12,0,12,0,6,5,"!"},
        relieved={11,5,-12,0,12,0,10,3,""},
        bored={10,4,0,1,0,1,6,2,""},
        sleepy={8,4,0,1,0,1,5,2,"z"},
        sleep={10,2,0,2,0,2,0,0,"Z"},
        wink={8,12,0,0,0,0,11,3,""},
        thinking={7,10,0,-2,0,2,5,2,"..."},
        dizzy={8,7,45,0,-45,0,5,3,"~"},
        scanning={8,5,0,0,0,0,8,2,""},
        sad={8,10,14,1,-14,1,5,2,""},
        error={8,8,45,0,-45,0,6,3,"!"},
    }
    local prefs=getPrefs()
    local edge=prefs.edge or initialEdge or "Top"
    local along=prefs.along or .5
    local enlarged=false
    local drag=nil
    local moveTween=nil
    local lastActive=os.clock()
    local lastBlink=lastActive+2.5
    local blinkUntil,previousPose=0,os.clock()
    local override=nil
    local untilTime=0
    local hovered=false
    local previousDark=nil
    local information="XandMe"
    local darkSamples=0
    local slowSamples=0
    local nextIdle=lastActive+6
    local nextSample=lastActive
    local look=Vector2.zero
    local rng=Random.new()
    local controller={Button=button}
    local function dimensions(side)
        local w=prefs.width*(enlarged and 1.12 or 1)
        local h=prefs.height
        if side=="Left" or side=="Right" then return h,w end
        return w,h
    end
    local function spanAt(d,cfg,floating)
        local half
        if floating then
            local dy=math.abs(d-depth*.5)
            half=54+math.sqrt(math.max(0,22*22-dy*dy))
        else
            local shoulder=cfg.shoulder
            local bottom=cfg.bottom
            local core=76-shoulder
            if d<shoulder then
                half=76-math.sqrt(math.max(0,shoulder^2-(shoulder-d)^2))
            elseif d>depth-bottom then
                half=core-bottom+math.sqrt(math.max(0,bottom^2-(d-depth+bottom)^2))
            else half=core end
        end
        local span=math.floor(2*half+.5)
        return span,math.floor((152-span)/2)
    end
    local function contour(side)
        local vertical=side=="Left" or side=="Right"
        if side=="Floating" then vertical=false end
        for i,row in ipairs(rows) do
            local span,offset=spanAt(i-.5,prefs,side=="Floating" or prefs.style=="Floating")
            local index=((side=="Right" or side=="Bottom") and depth-i or i-1)
            row.Size=vertical and UDim2.fromScale(1/depth,span/152) or UDim2.fromScale(span/152,1/depth)
            row.Position=vertical and UDim2.fromScale(index/depth,offset/152) or UDim2.fromScale(offset/152,index/depth)
            row.BackgroundTransparency=prefs.glass and 1-prefs.tint/100 or 0
        end
    end
    local function place(animate)
        local v=host.AbsoluteSize
        if v.X<1 or v.Y<1 then return end
        local w,h=dimensions(edge)
        local targetSize=UDim2.fromOffset(w,h)
        local x,y
        if edge=="Left" or edge=="Right" then
            x=edge=="Left" and 0 or math.max(0,v.X-w)
            y=math.clamp(along*v.Y-h/2,0,math.max(0,v.Y-h))
        else
            x=math.clamp(along*v.X-w/2,0,math.max(0,v.X-w))
            y=edge=="Bottom" and math.max(0,v.Y-h) or 0
        end
        if prefs.style=="Floating" then
            if edge=="Top" then y=math.min(9,math.max(0,v.Y-h))
            elseif edge=="Bottom" then y=math.max(0,y-9)
            elseif edge=="Left" then x=math.min(9,math.max(0,v.X-w))
            else x=math.max(0,x-9) end
        end
        if moveTween then moveTween:Cancel();moveTween=nil end
        contour(edge)
        paintGlow(glowStrips,prefs,"idle",edge,0)
        local goal=UDim2.fromOffset(x,y)
        if animate and getMotion()~="Performance" then
            moveTween=Tween:Create(button,TweenInfo.new(.22,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=goal,Size=targetSize})
            moveTween:Play()
        else button.Position=goal;button.Size=targetSize end
    end
    function controller:React(name,seconds)
        if modes[name] then override=name;untilTime=os.clock()+(seconds or 1) end
    end
    local function resetActivity()
        lastActive=os.clock()
        nextIdle=lastActive+6
    end
    local function snap(point)
        local v=host.AbsoluteSize
        if v.X<1 or v.Y<1 then return end
        local p=point-host.AbsolutePosition
        local distances={Top=math.abs(p.Y),Bottom=math.abs(v.Y-p.Y),Left=math.abs(p.X),Right=math.abs(v.X-p.X)}
        local best="Top"
        for _,name in ipairs({"Bottom","Left","Right"}) do if distances[name]<distances[best] then best=name end end
        edge=best;along=math.clamp((edge=="Left" or edge=="Right") and p.Y/v.Y or p.X/v.X,0,1)
        place(true)
        if onPosition then onPosition(edge,along) end
    end
    subscribe(host:GetPropertyChangedSignal("AbsoluteSize"),function() if not drag then place(false) end end)
    subscribe(button:GetPropertyChangedSignal("Visible"),function()
        if button.Visible then resetActivity();controller:React("friendly",.8);place(false)
        else drag=nil;hovered=false;enlarged=false end
    end)
    subscribe(button.MouseEnter,function()
        hovered=true;resetActivity();controller:React("curious",.7)
        if prefs.living and prefs.hover and getMotion()~="Performance" and not drag then enlarged=true;place(true) end
    end)
    subscribe(button.MouseLeave,function()
        hovered=false
        if enlarged and not drag then enlarged=false;place(true) end
    end)
    subscribe(button.InputBegan,function(input)
        local kind=input.UserInputType
        if kind~=Enum.UserInputType.Touch and kind~=Enum.UserInputType.MouseButton1 then return end
        if not button.Visible then return end
        resetActivity()
        if moveTween then moveTween:Cancel();moveTween=nil end
        drag={input=input,touch=kind==Enum.UserInputType.Touch,start=Vector2.new(input.Position.X,input.Position.Y),
            origin=button.AbsolutePosition-host.AbsolutePosition,moved=false}
        controller:React("excited",.55)
    end)
    subscribe(UIS.InputChanged,function(input)
        if not drag then return end
        if not ((drag.touch and input==drag.input) or (not drag.touch and input.UserInputType==Enum.UserInputType.MouseMovement)) then return end
        local p=Vector2.new(input.Position.X,input.Position.Y)
        local delta=p-drag.start
        if delta.Magnitude>7 then drag.moved=true end
        if drag.moved then
            contour("Floating")
            enlarged=false
            local w,h=prefs.width,prefs.height
            button.Size=UDim2.fromOffset(w,h)
            local v=host.AbsoluteSize
            local localPoint=p-host.AbsolutePosition
            button.Position=UDim2.fromOffset(math.clamp(localPoint.X-w/2,0,math.max(0,v.X-w)),math.clamp(localPoint.Y-h/2,0,math.max(0,v.Y-h)))
            controller:React("surprised",.2)
        end
    end)
    subscribe(UIS.InputEnded,function(input)
        if not drag then return end
        if not ((drag.touch and input==drag.input) or (not drag.touch and input.UserInputType==Enum.UserInputType.MouseButton1)) then return end
        local moved=drag.moved;drag=nil
        resetActivity()
        if moved then snap(Vector2.new(input.Position.X,input.Position.Y));controller:React("proud",1.2)
        else controller:React("happy",.8);onOpen() end
    end)
    subscribe(UIS.WindowFocusReleased,function() if drag then drag=nil;place(false) end end)
    subscribe(button.Activated,function()
        local t=UIS:GetLastInputType()
        if t==Enum.UserInputType.Keyboard or t==Enum.UserInputType.Gamepad1 then onOpen() end
    end)
    function controller:SetPosition(side,fraction)
        if side~="Top" and side~="Bottom" and side~="Left" and side~="Right" then return end
        edge=side;along=math.clamp(tonumber(fraction) or .5,0,1);place(false)
    end
    function controller:Configure()
        prefs=getPrefs();edge=prefs.edge;along=prefs.along
        enlarged=false;override=nil;place(false);resetActivity()
    end
    function controller:MountPreview(parent)
        local panel=new("Frame",parent,{Name="LivingNotchPreview",Size=UDim2.new(1,0,0,74),BackgroundColor3=Color3.fromRGB(31,33,39),BorderSizePixel=0})
        round(panel,10)
        local shell=rect(panel,"PreviewShell",panel.ZIndex+1,black)
        shell.AnchorPoint=Vector2.new(.5,.5);shell.Position=UDim2.new(.5,0,0,27);shell.BackgroundTransparency=1
        local previewRows={}
        for i=1,depth do previewRows[i]=rect(shell,"PreviewRow",panel.ZIndex+1,black) end
        local previewGlow=attachGlow(previewRows)
        local left=rect(shell,"LeftEye",panel.ZIndex+2,white);round(left,8)
        local right=rect(shell,"RightEye",panel.ZIndex+2,white);round(right,8)
        local mouthView=rect(shell,"Mouth",panel.ZIndex+2,white);round(mouthView,4)
        local label=new("TextLabel",panel,{Size=UDim2.new(1,-10,0,15),Position=UDim2.fromOffset(5,56),Text="",TextSize=11,TextColor3=white,BackgroundTransparency=1,ZIndex=panel.ZIndex+3})
        return panel,function(name)
            local cfg=getPrefs()
            local m=modes[name] or modes.idle
            shell.Size=UDim2.fromOffset(math.min(180,cfg.width),math.min(44,cfg.height))
            for i,row in ipairs(previewRows) do
                local span,offset=spanAt(i-.5,cfg,cfg.style=="Floating")
                row.Size=UDim2.fromScale(span/152,1/depth);row.Position=UDim2.fromScale(offset/152,(i-1)/depth)
                row.BackgroundTransparency=cfg.glass and 1-cfg.tint/100 or 0
            end
            for i,eye in ipairs({left,right}) do
                eye.AnchorPoint=Vector2.new(.5,.5)
                eye.Position=UDim2.new(.5,i==1 and -10 or 10,.5,-5+(i==1 and m[4] or m[6]))
                eye.Size=UDim2.fromOffset(m[1],name=="wink" and i==2 and 2 or m[2])
                eye.Rotation=i==1 and m[3] or m[5]
            end
            mouthView.AnchorPoint=Vector2.new(.5,.5);mouthView.Position=UDim2.new(.5,0,.5,8);mouthView.Size=UDim2.fromOffset(m[7],m[8]);mouthView.Visible=m[7]>0
            paintGlow(previewGlow,cfg,name,"Top",0)
            label.Text=name.."  /  "..cfg.style
        end
    end
    place(false)
    task.spawn(function()
        while button.Parent do
            task.wait(button.Visible and (getMotion()=="Performance" and .16 or .08) or .4)
            if not button.Parent then break end
            if not button.Visible then continue end
            local now=os.clock()
            local elapsed=now-lastActive
            local perf=getMotion()=="Performance"
            local expression="idle"
            if sampleVisual and now>=nextSample then
                nextSample=now+.5
                local ok,dark,slow,summary=pcall(sampleVisual)
                if ok then
                    if type(summary)=="string" then information=summary end
                    darkSamples=dark and math.min(darkSamples+1,4) or math.max(darkSamples-1,0)
                    slowSamples=slow and math.min(slowSamples+1,4) or math.max(slowSamples-1,0)
                    if darkSamples>=3 and previousDark~=true then previousDark=true;controller:React("scared",2)
                    elseif darkSamples==0 and previousDark==true then previousDark=false;controller:React("relieved",1.5) end
                end
            end
            if override and now<untilTime then expression=override
            elseif drag then expression="surprised"
            elseif hovered then expression="curious"
            elseif elapsed>prefs.sleep then expression="sleep"
            elseif elapsed>prefs.sleep*.55 then expression="sleepy"
            elseif slowSamples>=3 then expression="dizzy"
            elseif darkSamples>=3 then expression="nervous"
            elseif now>=nextIdle and not perf then
                local opts=({Cute={"happy","friendly","wink"},Playful={"wink","excited","curious"},Chill={"bored","sleepy","friendly"},Professional={"idle","thinking"},Robotic={"scanning","thinking","confused"}})[prefs.personality] or {"wink","friendly","thinking","bored","excited"}
                controller:React(opts[rng:NextInteger(1,#opts)],rng:NextNumber(.6,1.1))
                nextIdle=now+rng:NextNumber(5,10);expression=override
            end
            if not prefs.expressions then expression="idle" end
            if now>=lastBlink then
                blinkUntil=now+rng:NextNumber(.10,.16);lastBlink=now+rng:NextNumber(2.3,5.8)
            end
            local m=modes[expression] or modes.idle
            local p=UIS:GetMouseLocation()-(button.AbsolutePosition+button.AbsoluteSize/2)
            local desired=Vector2.new(math.clamp(p.X/65,-3,3),math.clamp(p.Y/65,-2,2))
            if not prefs.tracking or not hovered or perf or expression=="sleep" then desired=Vector2.zero end
            local dt=math.clamp(now-previousPose,0,.25)
            previousPose=now
            local ease=perf and 1 or 1-math.exp(-10*dt)
            look=look:Lerp(desired,1-math.exp(-6*dt))
            local blink=prefs.expressions and not perf and now<blinkUntil
            for i,eye in ipairs(eyes) do
                local h=(blink or (expression=="wink" and i==2)) and 2 or m[2]
                local x=i==1 and 10 or 26
                eye.Size=eye.Size:Lerp(UDim2.fromOffset(m[1],h),blink and .9 or ease)
                eye.Position=eye.Position:Lerp(UDim2.fromOffset(x+look.X,13+look.Y+(i==1 and m[4] or m[6])),ease)
                eye.Rotation+=((i==1 and m[3] or m[5])-eye.Rotation)*ease
            end
            local smiling=expression=="happy" or expression=="friendly" or expression=="proud" or expression=="excited" or expression=="relieved" or expression=="wink"
            for i,s in ipairs(smiles) do
                s.Visible=smiling;s.Rotation=i==1 and 34 or -34;s.Position=UDim2.fromOffset(i==1 and 15 or 21,25)
            end
            mouth.Visible=m[7]>0 and not smiling
            mouth.Size=mouth.Size:Lerp(UDim2.fromOffset(m[7],m[8]),.6)
            mouth.Position=UDim2.fromOffset(18,26)
            status.Text=m[9]
            local vertical=edge=="Left" or edge=="Right"
            local hybrid=prefs.living and prefs.display=="Hybrid" and not vertical
            face.Visible=prefs.living and prefs.display~="Information"
            face.Position=hybrid and UDim2.fromScale(.25,.5) or UDim2.fromScale(.5,.5)
            info.Visible=not prefs.living or prefs.display=="Information" or hybrid
            info.Position=hybrid and UDim2.fromScale(.48,0) or UDim2.fromScale(0,0)
            info.Size=hybrid and UDim2.fromScale(.50,1) or UDim2.fromScale(1,1)
            info.Text=not prefs.living and "XandMe" or information
            info.Rotation=vertical and 90 or 0
            paintGlow(glowStrips,prefs,expression,drag and "Floating" or edge,perf and 0 or now*2)
        end
    end)
    return controller
end
PresetUI.livingNotch=PresetUI.createLivingNotch(gui,function(signal,callback) return track(signal:Connect(callback)) end,
    function() PresetUI.activateLauncher() end,function() return S.uiMotion end,"Top",
    function()
        local dark=Lighting.Brightness<.6 and Lighting.ExposureCompensation<0
        return dark,Performance.lastFPS>0 and Performance.lastFPS<S.targetFPS*.75,string.format("%.0f FPS",Performance.lastFPS)
    end,function() return PresetUI.fluid end,function(edge,along)
        PresetUI.fluid.edge=edge;PresetUI.fluid.along=along;saveContainer()
    end)
PresetUI.livingNotch:Configure()
local launcher=PresetUI.livingNotch.Button
do
    local panel=section(pages.appearance,"LIVING NOTCH • CONTROL STUDIO")
    local preview,paintPreview=PresetUI.livingNotch:MountPreview(panel)
    PresetUI.index(panel,"Living Notch Live Preview",preview)

    local controls={
        {"living","Living Island (off = plain launcher)",{false,true}},
        {"style","Notch Style",{"Classic","Floating"}},
        {"display","Display Mode",{"Robot","Information","Hybrid"}},
        {"glow","Liquid Glow",{false,true}},
        {"glowIntensity","Glow Intensity",{0,25,50,65,75,100}},
        {"glowColor","Glow Color",{"Adaptive","Aurora","Neon","Sunset","Emerald","Monochrome","Crimson"}},
        {"glowMotion","Glow Animation",{"Static","Breathing","Wave"}},
        {"edge","Dock Edge",{"Top","Right","Bottom","Left"}},
        {"width","Notch Width",{112,136,152,180,210}},
        {"height","Notch Height",{36,44,50,58}},
        {"shoulder","Shoulder Radius",{8,12,16,20,22}},
        {"bottom","Bottom Radius",{8,10,14,18}},
        {"glass","Glass Surface",{false,true}},
        {"tint","Glass Tint",{40,55,70,85,95,100}},
        {"hover","Hover Expansion",{false,true}},
        {"expressions","Robot Expressions",{false,true}},
        {"tracking","Eye Tracking",{false,true}},
        {"sleep","Sleep Timer (seconds)",{10,20,32,60,120}},
        {"personality","Personality",{"Adaptive","Cute","Playful","Chill","Professional","Robotic"}},
    }
    local expressionNames={"idle","friendly","happy","excited","proud","curious","confused","surprised","nervous","scared","relieved","bored","sleepy","sleep","wink","thinking","dizzy","scanning","sad","error"}
    local expressionIndex=1
    local function nextChoice(list,value)
        return list[(table.find(list,value) or 0)%#list+1]
    end

    local function refresh()
        PresetUI.livingNotch:Configure()
        paintPreview(expressionNames[expressionIndex])
    end
    for _,spec in ipairs(controls) do
        local key,label,choices=spec[1],spec[2],spec[3]
        local btn=rowButton(panel,label,function()
            local f=PresetUI.fluid
            f[key]=nextChoice(choices,f[key])
            if key=="edge" then f.along=.5 end
            refresh();saveContainer();syncControls()
        end)
        redraw[#redraw+1]=function() btn.Text=label.."  ·  "..tostring(PresetUI.fluid[key]) end
    end
    rowButton(panel,"Next Robot Expression",function()
        expressionIndex=expressionIndex%#expressionNames+1
        paintPreview(expressionNames[expressionIndex])
    end)
    rowButton(panel,"Reset Living Notch",function()
        PresetUI.fluid=PresetUI.cleanFluid(nil);expressionIndex=1;refresh();saveContainer();syncControls()
    end)
    refresh()
end

-- The panel is free-floating; the launcher is a recoverable viewport control.
function PresetUI.isClipped(x,y,w,h,vw,vh)
    return w>0 and h>0 and vw>0 and vh>0 and (x<0 or y<0 or x+w>vw or y+h>vh)
end
function PresetUI.headerClipped()
    local p=topbar.AbsolutePosition-gui.AbsolutePosition
    local size,vp=topbar.AbsoluteSize,gui.AbsoluteSize
    return PresetUI.isClipped(p.X,p.Y,size.X,size.Y,vp.X,vp.Y)
end
function PresetUI.updateLauncher()
    local blocked=not Suite.Alive or Suite.Creator.clean or (Suite.Freecam and Suite.Freecam.active)
    local clipped=main.Visible and PresetUI.headerClipped()
    launcher.Visible=not blocked and (not main.Visible or clipped)
end
function PresetUI.centerWindow()
    main.AnchorPoint=Vector2.new(.5,.5)
    main.Position=UDim2.fromScale(.5,.5)
    PresetUI.updateLauncher()
end
function PresetUI.activateLauncher()
    if main.Visible then
        PresetUI.centerWindow()
    else
        if PresetUI.headerClipped() then PresetUI.centerWindow() end
        PresetUI.setMenuOpen(true)
    end
end
track(main:GetPropertyChangedSignal("AbsolutePosition"):Connect(PresetUI.updateLauncher))
track(main:GetPropertyChangedSignal("AbsoluteSize"):Connect(PresetUI.updateLauncher))
track(main:GetPropertyChangedSignal("Visible"):Connect(PresetUI.updateLauncher))
track(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(PresetUI.updateLauncher))
-- Original camera component based on the supplied free-camera behavior.
-- Camera/input ownership is local; no experience ownership restriction applies.
-- No game-owned HUD or server state is modified.
Suite.Freecam={active=false,keys={},service=game:GetService("ContextActionService"),
    action="XWM_CinematicCameraMovement",binding="XWM_CinematicCameraFrame",velocity=Vector3.zero}
-- Supplied critically damped spring, shared by mouse, controller and lens motion.
do
    local f=Suite.Freecam
    f.pad={};f.speedScale=1
    f.angles={
        {"Front",0,1,10,48},{"Front left",-40,1.2,10,47},{"Left profile",-90,.8,9,46},
        {"Rear left",-135,1.8,11,52},{"Rear",180,1.6,12,54},{"Rear right",135,1.8,11,52},
        {"Right profile",90,.8,9,46},{"Front right",40,1.2,10,47},
        {"Low angle",20,-1.65,8,56},{"High angle",-25,8,8,58}
    }
    function f.spring(state,dt,goal,freq)
        local w=2*math.pi*freq
        local d=goal-state.p
        local decay=math.exp(-w*dt)
        state.p=goal+(state.v*dt-d*(w*dt+1))*decay
        state.v=(w*dt*(d*w-state.v)+state.v)*decay
        return state.p
    end
    function f.resetMotion()
        f.velocity=Vector3.zero
        f.travel={p=Vector3.zero,v=Vector3.zero}
        f.pan={p=Vector2.new(f.pitch,f.yaw),v=Vector2.zero}
        f.lens={p=f.fov,v=0}
        f.goalPitch=f.pitch;f.goalYaw=f.yaw
    end
    function f.axis(x)
        local t=clamp((math.abs(x)-.15)/.85,0,1)
        return math.sign(x)*(math.exp(2*t)-1)/(math.exp(2)-1)
    end
    function f.subject()
        local ch=LocalPlayer.Character
        local root=ch and ch:FindFirstChild("HumanoidRootPart")
        if not root or not root:IsA("BasePart") then return end
        return root.Position+Vector3.yAxis*.65,root
    end
    function f.selectAngle(index)
        if not Suite.FreecamAllowed() or not Suite.Creator.freecamArmed then status="Enable Freecam in UI first";syncControls();return end
        local target,root=f.subject()
        if not target then status="Avatar unavailable";syncControls();return end
        if not f.active then f.start() end
        if not f.active then return end
        Suite.Creator.playing=false
        local offset=f.pos-target
        if index then
            local spec=f.angles[index]
            local facing=root.CFrame.LookVector*Vector3.new(1,0,1)
            if facing.Magnitude<.01 then facing=Vector3.new(0,0,-1) end
            local basis=CFrame.lookAt(Vector3.zero,facing.Unit)
            local a=math.rad(spec[2])
            offset=basis:VectorToWorldSpace(Vector3.new(math.sin(a)*spec[4],spec[3],-math.cos(a)*spec[4]))
            S.freecamFov=spec[5];f.angleIndex=index
        elseif Vector3.new(offset.X,0,offset.Z).Magnitude<.1 then
            offset=Vector3.new(0,1,9)
        end
        local initial=f.saved.camera.CFrame.Rotation
        local origin=f.pos-target
        local base=if Vector2.new(origin.X,origin.Z).Magnitude>.01 then CFrame.lookAt(f.pos,target).Rotation else initial
        f.shot={offset=offset,origin=origin,elapsed=0,correction=base:Inverse()*initial}
        S.shotRoll=0
        f.resetMotion()
    end
    function f.shotStep(cam,dt)
        local shot=f.shot
        local target=f.subject()
        if not target then f.shot=nil;f.resetMotion();return end
        shot.elapsed+=dt
        local t=clamp(shot.elapsed/(.35+.65*S.freecamSmoothness),0,1)
        local u=t*t*(3-2*t)
        local a,b=shot.origin,shot.offset
        local yaw=math.atan2(a.X,a.Z)
        local delta=(math.atan2(b.X,b.Z)-yaw+math.pi)%(2*math.pi)-math.pi
        yaw+=delta*u
        local ra,rb=Vector2.new(a.X,a.Z).Magnitude,Vector2.new(b.X,b.Z).Magnitude
        local radius=math.max(.1,ra+(rb-ra)*u)
        local offset=Vector3.new(math.sin(yaw)*radius,a.Y+(b.Y-a.Y)*u,math.cos(yaw)*radius)
        local wall=Workspace:Raycast(target,offset,f.params)
        if wall then offset=offset.Unit*math.max(0,wall.Distance-.4) end
        local move=target+offset-f.pos
        if offset.Magnitude<.45 or (move.Magnitude>.001 and Workspace:Raycast(f.pos,move,f.params)) then
            f.shot=nil;status="Angle blocked by geometry";f.resetMotion();return
        end
        f.pos=target+offset
        local goal=CFrame.lookAt(f.pos,target)
        local pose=goal*shot.correction:Lerp(CFrame.identity,u)
        f.pitch,f.yaw=pose:ToOrientation()
        f.fov=clamp(f.spring(f.lens,dt,S.freecamFov,4),20,100)
        cam.CFrame=pose;cam.Focus=CFrame.new(target);cam.FieldOfView=f.fov
    end
end
function Suite.Freecam.stop(reason)
    local f=Suite.Freecam
    if not f.active then return end
    Suite.Creator.playing=false
    f.active=false;f.shot=nil;f.angleIndex=nil;table.clear(f.pad)
    pcall(function() RunService:UnbindFromRenderStep(f.binding) end)
    pcall(function() f.service:UnbindAction(f.action) end)
    table.clear(f.keys)
    local saved=f.saved
    f.saved=nil
    if saved then
        local cam=saved.camera
        -- If another controller replaced the camera, leave the new camera alone.
        if cam and cam.Parent and Workspace.CurrentCamera==cam and cam.CameraType==Enum.CameraType.Scriptable then
            safeSet(cam,"FieldOfView",saved.fov);safeSet(cam,"Focus",saved.focus);safeSet(cam,"CFrame",saved.cframe)
            if saved.subject and saved.subject.Parent then safeSet(cam,"CameraSubject",saved.subject) end
            safeSet(cam,"CameraType",saved.cameraType)
        end
        if UIS.MouseBehavior==Enum.MouseBehavior.LockCenter then safeSet(UIS,"MouseBehavior",saved.mouse) end
        if UIS.MouseIconEnabled==false then safeSet(UIS,"MouseIconEnabled",saved.icon) end
        if launcher.Parent then launcher.Visible=saved.launcherVisible end
    end
    f.velocity=Vector3.zero;f.params=nil
    status=reason or "Freecam stopped"
    if Suite.Alive then syncControls() end
end
function Suite.Freecam.input(_,state,input)
    local f=Suite.Freecam
    if not f.active then return Enum.ContextActionResult.Pass end
    local code=input.KeyCode
    local ended=state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel
    if code==Enum.KeyCode.Thumbstick1 or code==Enum.KeyCode.Thumbstick2 or code==Enum.KeyCode.ButtonL2 or code==Enum.KeyCode.ButtonR2 then
        f.pad[code]=if ended then nil else input.Position
    else
        f.keys[code]=if ended then nil else true
    end
    return Enum.ContextActionResult.Sink
end
function Suite.Freecam.step(dt)
    local f=Suite.Freecam
    local cam=f.saved and f.saved.camera
    if not Suite.Alive or not S.enabled or not Suite.FreecamAllowed() or not Suite.Creator.freecamArmed or not cam
        or Workspace.CurrentCamera~=cam or cam.CameraType~=Enum.CameraType.Scriptable
        or UIS:GetFocusedTextBox() or S.menuOpen then
        f.stop("Freecam stopped; camera/input released");return
    end
    if Suite.Creator.playing then f.wasPlaying=true;Suite.Creator.pathStep(f,cam,dt);return end
    if f.wasPlaying then f.wasPlaying=false;f.resetMotion() end
    dt=clamp(dt,0,.05)
    local k=f.keys
    local key=Enum.KeyCode
    local function held(code) return if k[code] then 1 else 0 end
    local left=f.pad[key.Thumbstick1] or Vector3.zero
    local right=f.pad[key.Thumbstick2] or Vector3.zero
    local lift=f.axis((f.pad[key.ButtonR2] or Vector3.zero).Z)-f.axis((f.pad[key.ButtonL2] or Vector3.zero).Z)
    local dir=Vector3.new(held(key.D)-held(key.A)+f.axis(left.X),
        held(key.E)-held(key.Q)+lift,held(key.S)-held(key.W)-f.axis(left.Y))
    if dir.Magnitude>1 then dir=dir.Unit end
    f.speedScale=clamp(f.speedScale+dt*.75*(held(key.Up)-held(key.Down)),.05,4)
    S.freecamFov=clamp(S.freecamFov+dt*30*(held(key.ButtonX)-held(key.ButtonY)),20,100)
    local look=UIS:GetMouseDelta()
    local stick=Vector2.new(f.axis(right.X),-f.axis(right.Y))
    if f.shot then
        if dir.Magnitude<.01 and stick.Magnitude<.01 and (look.Magnitude<2 or f.shot.elapsed<.08) then
            f.shotStep(cam,dt);return
        end
        f.shot=nil;f.resetMotion()
    end
    local zoom=math.sqrt(math.tan(math.rad(35))/math.tan(math.rad(clamp(f.fov,20,100)*.5)))
    local motion=(look*(.0015+.0045*S.freecamSensitivity)+stick*dt*2.6)/zoom
    f.goalPitch=clamp(f.goalPitch-motion.Y,-math.rad(85),math.rad(85))
    f.goalYaw-=motion.X
    local freq=1+5*(1-S.freecamSmoothness)
    local pan=f.spring(f.pan,dt,Vector2.new(f.goalPitch,f.goalYaw),freq)
    f.pitch=pan.X;f.yaw=pan.Y
    local rot=CFrame.fromOrientation(f.pitch,f.yaw,0)
    local slow=UIS:IsKeyDown(key.LeftShift) or UIS:IsKeyDown(key.RightShift)
    local speed=S.freecamSpeed*f.speedScale*(if slow then .25 else 1)
    local wanted=rot:VectorToWorldSpace(Vector3.new(dir.X,0,dir.Z))*speed+Vector3.yAxis*dir.Y*speed
    f.velocity=f.spring(f.travel,dt,wanted,freq+.5)
    local movement=f.velocity*dt
    if movement.Magnitude>.0001 then
        -- Stop in front of solid scene geometry; never intentionally fly through walls.
        local hit=Workspace:Raycast(f.pos,movement.Unit*(movement.Magnitude+.35),f.params)
        if hit then
            f.pos+=movement.Unit*math.max(0,hit.Distance-.35)
            f.velocity=Vector3.zero;f.travel.p=Vector3.zero;f.travel.v=Vector3.zero
        else f.pos+=movement end
    end
    f.fov=f.spring(f.lens,dt,S.freecamFov,4)
    cam.CFrame=CFrame.new(f.pos)*rot*CFrame.Angles(0,0,math.rad(S.shotRoll))
    cam.Focus=cam.CFrame*CFrame.new(0,0,-16)
    cam.FieldOfView=clamp(f.fov,20,100)
end
function Suite.Freecam.start()
    local f=Suite.Freecam
    if f.active then return end
    if not Suite.FreecamAllowed() or not Suite.Creator.freecamArmed then status="Enable Freecam manually in the UI first";syncControls();return end
    if not Suite.Alive or not S.enabled or Suite.Creator.clean then status="Exit clean capture and enable Visual Suite first";syncControls();return end
    local cam=Workspace.CurrentCamera
    if not cam or cam.CameraType==Enum.CameraType.Scriptable then status="Camera unavailable or already controlled";syncControls();return end
    f.saved={camera=cam,cameraType=cam.CameraType,subject=cam.CameraSubject,cframe=cam.CFrame,
        focus=cam.Focus,fov=cam.FieldOfView,mouse=UIS.MouseBehavior,icon=UIS.MouseIconEnabled,
        launcherVisible=launcher.Visible}
    f.pos=cam.CFrame.Position
    f.pitch,f.yaw=cam.CFrame:ToOrientation()
    f.goalPitch=f.pitch;f.goalYaw=f.yaw;f.fov=cam.FieldOfView;f.velocity=Vector3.zero
    f.shot=nil;f.wasPlaying=false;f.speedScale=1;table.clear(f.pad);f.resetMotion()
    f.params=RaycastParams.new();f.params.FilterType=Enum.RaycastFilterType.Exclude
    f.params.IgnoreWater=true;f.params.RespectCanCollide=true
    local excluded={wetRoot}
    if LocalPlayer.Character then excluded[#excluded+1]=LocalPlayer.Character end
    f.params.FilterDescendantsInstances=excluded
    table.clear(f.keys)
    f.active=true
    local ok,err=pcall(function()
        cam.CameraType=Enum.CameraType.Scriptable
        PresetUI.setMenuOpen(false)
        UIS.MouseBehavior=Enum.MouseBehavior.LockCenter;UIS.MouseIconEnabled=false
        launcher.Visible=false;PresetUI.toastGroup.Visible=false
        f.service:BindActionAtPriority(f.action,f.input,false,Enum.ContextActionPriority.High.Value,
            Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,Enum.KeyCode.Q,Enum.KeyCode.E,Enum.KeyCode.Space,
            Enum.KeyCode.Up,Enum.KeyCode.Down,Enum.KeyCode.ButtonX,Enum.KeyCode.ButtonY,
            Enum.KeyCode.ButtonR2,Enum.KeyCode.ButtonL2,Enum.KeyCode.Thumbstick1,Enum.KeyCode.Thumbstick2)
        RunService:BindToRenderStep(f.binding,Enum.RenderPriority.Camera.Value+1,function(dt)
            local success,reason=pcall(f.step,dt)
            if not success then Suite.LastVisualError=tostring(reason);f.stop("Freecam stopped after camera error") end
        end)
    end)
    if not ok then Suite.LastVisualError=tostring(err);f.stop("Freecam unavailable");return end
    status="Freecam active • Shift+"..Suite.Creator.keys.toggle.." to exit";syncControls()
end
track(UIS.GamepadDisconnected:Connect(function()
    local f=Suite.Freecam
    table.clear(f.pad);f.keys[Enum.KeyCode.ButtonX]=nil;f.keys[Enum.KeyCode.ButtonY]=nil
end))
function Suite.Freecam.toggle()
    if Suite.Freecam.active then Suite.Freecam.stop("Freecam stopped") else Suite.Freecam.start() end
end
track(UIS.InputChanged:Connect(function(input)
    if Suite.Freecam.active and input.UserInputType==Enum.UserInputType.MouseWheel then
        S.freecamFov=clamp(S.freecamFov-input.Position.Z*3,20,100)
    end
end))
track(LocalPlayer.CharacterAdded:Connect(function()
    Suite.Freecam.stop("Freecam ended on respawn")
end))
do
    local c=Suite.Creator
    PresetUI.redrawCreator=syncControls
    function c.mark()
        local cam=Workspace.CurrentCamera
        if not Suite.FreecamAllowed() or not c.freecamArmed or not cam or c.playing or #c.points>=24 then return end
        table.insert(c.points,{cf=cam.CFrame,fov=cam.FieldOfView})
        status="Camera points: "..#c.points;syncControls()
    end
    function c.play()
        if not c.freecamArmed then status="Enable Freecam in UI first";syncControls();return end
        if not Suite.FreecamAllowed() or #c.points<2 then status="Add at least two camera points";syncControls();return end
        local f=Suite.Freecam
        if not f.active then f.start() end
        if not f.active then return end
        f.shot=nil;f.velocity=Vector3.zero
        c.playing=true;c.segment=1;c.time=0
        c.origin={cf=Workspace.CurrentCamera.CFrame,fov=Workspace.CurrentCamera.FieldOfView}
        if (c.origin.cf.Position-c.points[1].cf.Position).Magnitude<.01 then c.segment=2 end
        c.approach=if c.segment==1 then c.origin else nil
    end
    -- Cubic Hermite with shared tangents. Only the first and last points ease to rest.
    function c.curve(prev,a,b,nextValue,t)
        local m0=if prev then (b-prev)*.5 else (b-a)*0
        local m1=if nextValue then (nextValue-a)*.5 else (b-a)*0
        return a+(b-a)*(t*t*(3-2*t))+m0*(t*(1-t)*(1-t))+m1*(t*t*(t-1))
    end
    function c.pathStep(f,cam,dt)
        local b=c.points[c.segment]
        if not b then c.playing=false;return end
        local a=if c.segment==1 then c.origin else c.points[c.segment-1]
        c.time+=math.min(dt,.1)
        local t=clamp(c.time/S.segmentSeconds,0,1)
        local i=c.segment
        local prev=if i==2 then c.approach elseif i>2 then c.points[i-2] else nil
        local following=c.points[i+1]
        local pos=c.curve(prev and prev.cf.Position,a.cf.Position,b.cf.Position,following and following.cf.Position,t)
        local u=t
        if not prev and not following then u=t*t*(3-2*t)
        elseif not prev then u=t*t*(2-t)
        elseif not following then u=t+t*t*(1-t) end
        local pose=CFrame.new(pos)*a.cf.Rotation:Lerp(b.cf.Rotation,u)
        local delta=pose.Position-f.pos
        if delta.Magnitude>.00001 and Workspace:Raycast(f.pos,delta.Unit*(delta.Magnitude+.35),f.params) then
            c.playing=false;status="Path stopped at solid geometry";return
        end
        f.pos=pose.Position;f.pitch,f.yaw,f.roll=pose:ToOrientation()
        f.goalPitch=f.pitch;f.goalYaw=f.yaw
        S.shotRoll=clamp(math.deg(f.roll),-45,45)
        f.fov=clamp(c.curve(prev and prev.fov,a.fov,b.fov,following and following.fov,t),20,100);S.freecamFov=f.fov
        cam.CFrame=pose;cam.Focus=pose*CFrame.new(0,0,-16);cam.FieldOfView=f.fov
        if t>=1 then
            c.time=math.max(0,c.time-S.segmentSeconds);c.segment+=1
            if c.segment>#c.points then c.playing=false;status="Path complete" end
        end
    end
    function c.capture(on)
        c.clean=on
        if on then PresetUI.setMenuOpen(false) end
        PresetUI.updateLauncher()
        PresetUI.toastGroup.Visible=false
        CameraEngine.drawGuide()
    end
    function c.compare()
        if c.before then
            local saved=c.before;c.before=nil
            S.enabled=true
            if S.lightingEnabled then applyLighting();CameraEngine.setProfile(saved.profile) end
            for source,layer in pairs(layers) do
                if layer==source then applyWetPart(source) else safeSet(layer,"LocalTransparencyModifier",0) end
            end
            if S.charEnabled then
                if c.dirty then scanCharacters() else refreshKnownCharacters() end
            end
            if c.dirty then task.spawn(scanWet) end
            c.dirty=false;Performance.resetWindow()
            status="After • Visual Suite restored"
        elseif S.enabled then
            c.before={profile=CameraEngine.profile}
            c.dirty=scanRunning
            S.enabled=false;wetGeneration+=1
            for source,layer in pairs(layers) do
                if layer==source then restoreManaged(source,"Reflectance") else safeSet(layer,"LocalTransparencyModifier",1) end
            end
            restoreCharacterOnly();restoreLighting()
            status="Before • press menu key to restore"
        else status="Enable Visual Suite first";syncControls();return end
        c.capture(true)
    end
    if Suite.FreecamAllowed() then
        local shortcuts=section(pages.keybinds,"CAMERA SHORTCUTS")
        make("TextLabel",shortcuts,{Size=UDim2.new(1,0,0,52),BackgroundTransparency=1,TextWrapped=true,
            Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub,
            Text="Enable Freecam in Camera & Optics first. Recenter and Cycle then work; Shift reverses Cycle. Select a shortcut, then press a key."})
        for _,entry in ipairs({{"toggle","Shift + "},{"mark","Add point • "},{"play","Play / stop • "},{"center","Recenter • "},{"angle","Cycle angle • "}}) do
            local action,prefix=entry[1],entry[2]
            local button=rowButton(shortcuts,prefix.."change key",function()
                if c.bindingRequest and c.bindingRequest.action==action then
                    c.bindingRequest=nil;status="Key change canceled";syncControls();return
                end
                local request={action=action}
                c.bindingRequest=request
                status="Press a letter or number • click again to cancel"
                syncControls()
                task.delay(10,function()
                    if Suite.Alive and c.bindingRequest==request then
                        c.bindingRequest=nil;status="Key change timed out";syncControls()
                    end
                end)
            end)
            redraw[#redraw+1]=function()
                button.Text=prefix..(if c.bindingRequest and c.bindingRequest.action==action then "Press a key…" else c.keys[action].."  •  click to rebind")
            end
        end
    end
    local tools=section(pages.creator,"CAPTURE • MENU KEY RETURNS TO CONTROLS")
    toggle(tools,"Lock Suite exposure and brightness","exposureLock","creatorLock")
    toggle(tools,"Vertical framing guide • 9:16","verticalGuide","creator")
    rowButton(tools,"Show 9:16 guide",function()
        S.verticalGuide=true;S.cameraGuides=true;PresetUI.setMenuOpen(false);CameraEngine.drawGuide();syncControls()
    end)
    rowButton(tools,"Clean capture • hide Visual Suite",function() c.capture(true) end)
    rowButton(tools,"Before / After • original view",c.compare)
    make("TextLabel",tools,{Size=UDim2.new(1,0,0,52),BackgroundTransparency=1,TextWrapped=true,
        Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub,
        Text="In Before view, press the menu key once to restore effects, twice to reopen. Clean capture hides guides too. Use your menu key to exit capture. Alt+Tab keeps capture active."})
    rowButton(section(pages.creator,"FOCUS CONTROL"),"Open Rack Focus",function() PresetUI.search.Text="";showTab("blur");syncControls() end)
    local focus=section(pages.blur,"RACK FOCUS • DISTANCE IN STUDS")
    focus.Parent.LayoutOrder=3
    make("TextLabel",focus,{Size=UDim2.new(1,0,0,42),BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub,Text="Shifts the sharp distance from A to B. This intentionally overrides autofocus until you return to it."})
    slider(focus,"Start distance","focusA",1,200,"creator")
    slider(focus,"End distance","focusB",1,200,"creator")
    slider(focus,"Transition (seconds)","rackSeconds",.25,10,"creator")
    function c.focus(reverse)
        if not S.enabled or not S.lightingEnabled or Performance.opticalLevel()>=3 or not Workspace.CurrentCamera
            or CameraEngine.hasExternalDOF(Workspace.CurrentCamera,findOwnedEffect("XWM_DOF")) then
            status="Focus unavailable • check lighting, DOF and performance";syncControls();return
        end
        local a,b=S.focusA,S.focusB
        if reverse then a,b=b,a end
        S.dofEnabled=true;S.cameraAutoFocus=false;S.dofFocusDistance=a
        -- Keep the user-selected blur intensity and focus radius; only animate distance.
        CameraEngine.setProfile(nil)
        c.rack={start=os.clock(),duration=S.rackSeconds,a=a,b=b}
        c.capture(true)
    end
    rowButton(focus,"Pull focus A to B",function() c.focus(false) end)
    rowButton(focus,"Pull focus B to A",function() c.focus(true) end)
    rowButton(focus,"Return to autofocus",function() c.rack=nil;S.cameraAutoFocus=true;changed("camera") end)
    if Suite.FreecamAllowed() then
        local angles=section(pages.creator,"FREECAM • AVATAR ANGLES")
        local hint=make("TextLabel",angles,{Size=UDim2.new(1,0,0,48),BackgroundTransparency=1,
            TextWrapped=true,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub})
        redraw[#redraw+1]=function()
            hint.Text=c.keys.center.." centers and levels • "..c.keys.angle.." next • Shift+"..c.keys.angle.." previous. Move or pan to release follow."
        end
        rowButton(angles,"Center avatar & level horizon",function() Suite.Freecam.selectAngle(nil) end)
        for i,spec in ipairs(Suite.Freecam.angles) do
            rowButton(angles,string.format("%02d • %s",i,spec[1]),function() Suite.Freecam.selectAngle(i) end)
        end
        local lens=section(pages.creator,"FREECAM • LENS & ROLL")
        slider(lens,"Dutch angle (degrees)","shotRoll",-45,45,"creator")
        slider(lens,"Field of view","freecamFov",20,100,"creator")
        for _,spec in ipairs({{"Wide",82,28},{"Standard",60,22},{"Portrait",40,10},{"Telephoto",23,6}}) do
            rowButton(lens,spec[1].." • "..spec[2].." degrees",function()
                S.freecamFov=spec[2];S.freecamSpeed=spec[3];status=spec[1].." lens selected";syncControls()
            end)
        end
        local path=section(pages.creator,"CAMERA PATH • SAVE WITH SCENE")
        local pathInfo=make("TextLabel",path,{Size=UDim2.new(1,0,0,45),BackgroundTransparency=1,
            TextWrapped=true,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub})
        redraw[#redraw+1]=function()
            pathInfo.Text=#c.points.."/24 points • "..c.keys.mark.." adds a point, "..c.keys.play.." plays or stops. Save a scene to keep the path."
        end
        slider(path,"Seconds per segment","segmentSeconds",.5,15,"creator")
        rowButton(path,"Add current camera",c.mark)
        rowButton(path,"Play camera path",c.play)
        rowButton(path,"Undo last point",function() if #c.points>0 then table.remove(c.points) end;syncControls() end)
        rowButton(path,"Clear path",function() table.clear(c.points);syncControls() end)
    end
    local scene=section(pages.creator,"SCENES • SAVE AND LOAD")
    local sceneInfo=make("TextLabel",scene,{Size=UDim2.new(1,0,0,36),BackgroundTransparency=1,TextWrapped=true,
        Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=sub})
    redraw[#redraw+1]=function()
        local slots={}
        for id=1,4 do if c.scenes[id] then table.insert(slots,tostring(id)) end end
        sceneInfo.Text=(if diskSaveAvailable then "Local storage" else "Session only").." • Saved slots: "..(#slots>0 and table.concat(slots,", ") or "none")
    end
    for index=1,4 do
        local id=index
        rowButton(scene,"Save scene "..id,function()
            if not S.enabled then status="Enable Visual Suite first";syncControls();return end
            c.scenes[id]={data=snapshot(),profile=CameraEngine.profile,lock=c.lock,place=tostring(game.PlaceId),points=table.clone(c.points)}
            status=if saveContainer() then "Saved scene "..id.." locally" else "Scene "..id.." saved for session only"
            syncControls()
        end)
        rowButton(scene,"Load scene "..id,function()
            local saved=c.scenes[id]
            if not saved then status="Scene "..id.." is empty";syncControls();return end
            local key,cursor,scaleValue=S.menuKey,S.freeCursor,S.uiScale
            restoreAll();applySnapshot(saved.data);c.lock=saved.lock
            S.menuKey=key;S.freeCursor=cursor;S.uiScale=scaleValue
            c.points=if Suite.FreecamAllowed() and saved.place==tostring(game.PlaceId) then table.clone(saved.points) else {}
            fullApply();CameraEngine.setProfile(saved.profile);status="Loaded scene "..id;syncControls()
        end)
    end
end
local panelDrag=nil
PresetUI.grip=make("TextButton",main,{AnchorPoint=Vector2.new(1,1),Position=UDim2.fromScale(1,1),Size=UDim2.fromOffset(21,21),Text="◢",TextSize=15,TextColor3=sub,BackgroundTransparency=1,ZIndex=20})
track(PresetUI.grip.InputBegan:Connect(function(input)
    local kind=input.UserInputType
    if kind==Enum.UserInputType.MouseButton1 or kind==Enum.UserInputType.Touch then
        PresetUI.resizeDrag={input=input,touch=kind==Enum.UserInputType.Touch,start=Vector2.new(input.Position.X,input.Position.Y),width=main.Size.X.Offset,height=main.Size.Y.Offset}
    end
end))

local function positionClamped(obj,target)
    local vp=gui.AbsoluteSize
    local size=obj.AbsoluteSize
    return Vector2.new(
        clamp(target.X,5,math.max(5,vp.X-size.X-5)),
        clamp(target.Y,5,math.max(5,vp.Y-size.Y-5)))
end
local function dragStart(input,obj)
    local kind=input.UserInputType
    if kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch then return nil end
    local start=Vector2.new(input.Position.X,input.Position.Y)
    local origin=obj.AbsolutePosition-gui.AbsolutePosition
    if obj==main then
        for _,button in ipairs({closeButton,PresetUI.minimize,PresetUI.switch}) do
            local p,z=button.AbsolutePosition,button.AbsoluteSize
            if button.Visible and start.X>=p.X and start.X<=p.X+z.X
                and start.Y>=p.Y and start.Y<=p.Y+z.Y then return nil end
        end
        origin+=obj.AbsoluteSize*.5
    end
    return {input=input,touch=kind==Enum.UserInputType.Touch,
        origin=origin,start=start,object=obj,moved=false}
end
track(topbar.InputBegan:Connect(function(input)
    if main.Visible and not panelDrag then panelDrag=dragStart(input,main)end
end))
track(main:GetPropertyChangedSignal("Visible"):Connect(function()
    if not main.Visible then panelDrag=nil;PresetUI.resizeDrag=nil;brand.Position=UDim2.fromOffset(85,7) end
end))
track(UIS.InputChanged:Connect(function(input)
    local rd=PresetUI.resizeDrag
    if rd and ((rd.touch and input==rd.input) or (not rd.touch and input.UserInputType==Enum.UserInputType.MouseMovement)) then
        local delta=(Vector2.new(input.Position.X,input.Position.Y)-rd.start)/math.max(.1,scale.Scale)
        S.uiWidth=clamp(rd.width+delta.X*2,420,1280);S.uiHeight=clamp(rd.height+delta.Y*2,360,900)
        if PresetUI.resize then PresetUI.resize() end
    end
    if main.Visible and not rd and S.uiMotion=="Premium" and Performance.level()<2 and input.UserInputType==Enum.UserInputType.MouseMovement then
        local offset=clamp((input.Position.X-main.AbsolutePosition.X)/math.max(1,main.AbsoluteSize.X),0,1)
        brand.Position=UDim2.fromOffset(85+(offset-.5)*5,7)
    elseif main.Visible then brand.Position=UDim2.fromOffset(85,7) end
    if activeSlider then
        if (activeSlider.touch and input==activeSlider.input)
            or (not activeSlider.touch and input.UserInputType==Enum.UserInputType.MouseMovement)then
            activeSlider.callback(input.Position.X)
        end
    end
    for _,drag in pairs({panelDrag})do
        if drag and ((drag.touch and input==drag.input) or
            (not drag.touch and input.UserInputType==Enum.UserInputType.MouseMovement)) then
            local delta=Vector2.new(input.Position.X,input.Position.Y)-drag.start
            if delta.Magnitude>6 then drag.moved=true end
            if drag.moved then
                local p=drag.origin+delta
                main.AnchorPoint=Vector2.new(.5,.5)
                drag.object.Position=UDim2.fromOffset(p.X,p.Y)
                PresetUI.updateLauncher()
            end
        end
    end
end))
track(UIS.InputEnded:Connect(function(input)
    local rd=PresetUI.resizeDrag
    if rd and ((rd.touch and input==rd.input) or (not rd.touch and input.UserInputType==Enum.UserInputType.MouseButton1)) then PresetUI.resizeDrag=nil;saveContainer();syncControls() end
    if activeSlider and ((activeSlider.touch and input==activeSlider.input)
        or (not activeSlider.touch and input.UserInputType==Enum.UserInputType.MouseButton1))then
        activeSlider.callback(input.Position.X,true)
        if activeSlider.page then activeSlider.page.ScrollingEnabled=true end
        activeSlider=nil
    end
    if panelDrag and ((panelDrag.touch and input==panelDrag.input) or
        (not panelDrag.touch and input.UserInputType==Enum.UserInputType.MouseButton1))then
        panelDrag=nil
    end
end))
track(UIS.WindowFocusReleased:Connect(function()
    if Suite.Creator.bindingRequest then Suite.Creator.bindingRequest=nil;status="Key change canceled";syncControls() end
    if Suite.Freecam.active then Suite.Freecam.stop("Freecam ended when window lost focus") end
    -- Keep capture and comparison state intact when switching to OBS.
    if activeSlider then
        local drag=activeSlider;activeSlider=nil
        if drag.page then drag.page.ScrollingEnabled=true end
        drag.commit()
    end
    panelDrag=nil;PresetUI.resizeDrag=nil
end))
track(UIS.InputBegan:Connect(function(input,processed)
    if UIS:GetFocusedTextBox() then return end
    local creator=Suite.Creator
    if creator.bindingRequest and input.UserInputType==Enum.UserInputType.Keyboard then
        local key=input.KeyCode.Name
        if key=="LeftShift" or key=="RightShift" then return end
        local action=creator.bindingRequest.action
        creator.bindingRequest=nil
        if key=="Escape" or key==S.menuKey then
            status="Key change canceled"
        elseif processed or not table.find(creator.keyOptions,key) then
            status="Key unavailable • choose another letter or number"
        elseif not creator.bind(action,key) then
            status="Key already assigned to a camera shortcut"
        else
            status=if saveContainer() then "Camera keys saved" else "Camera keys changed for this session"
        end
        syncControls();return
    end
    if processed and not (creator.clean and input.KeyCode.Name==S.menuKey) then return end
    if creator.clean and input.KeyCode.Name==S.menuKey then
        if creator.before then creator.compare()
        else creator.capture(false);PresetUI.setMenuOpen(true);syncControls() end
        return
    end
    local cameraShortcut=creator.freecamArmed and input.UserInputType==Enum.UserInputType.Keyboard and not creator.clean
        and not UIS:IsKeyDown(Enum.KeyCode.LeftControl) and not UIS:IsKeyDown(Enum.KeyCode.RightControl)
        and not UIS:IsKeyDown(Enum.KeyCode.LeftAlt) and not UIS:IsKeyDown(Enum.KeyCode.RightAlt)
    if cameraShortcut and input.KeyCode.Name==creator.keys.center then Suite.Freecam.selectAngle(nil);return end
    if cameraShortcut and input.KeyCode.Name==creator.keys.angle then
        local f=Suite.Freecam
        local reverse=UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)
        local current=f.angleIndex or (if reverse then 1 else 0)
        f.selectAngle((current-1+(if reverse then -1 else 1))%#f.angles+1)
        return
    end
    if Suite.Freecam.active and input.KeyCode.Name==creator.keys.mark then creator.mark();return end
    if Suite.Freecam.active and input.KeyCode.Name==creator.keys.play then
        if creator.playing then creator.playing=false else creator.play() end
        return
    end
    if creator.freecamArmed and input.KeyCode.Name==creator.keys.toggle and (UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)) then
        if Suite.FreecamAllowed() then Suite.Freecam.toggle() end
        return
    end
    if Suite.MenuKeyAllowed(S.menuKey) and input.KeyCode.Name==S.menuKey then
        PresetUI.setMenuOpen(not S.menuOpen)
    end
end))
local function resize()
    local camera=Workspace.CurrentCamera
    if not camera then return end
    local vp=gui.AbsoluteSize
    if vp.X<=0 or vp.Y<=0 then vp=camera.ViewportSize end
    local wasCompact=PresetUI.compact
    local compact=vp.X<640
    local factor=if compact then math.min(.86,S.uiScale) else S.uiScale
    local width=math.max(1,math.min(S.uiWidth,(vp.X*.94)/factor))
    local height=math.max(1,math.min(S.uiHeight,(vp.Y*.88)/factor))
    scale.Scale=factor;main.Size=UDim2.fromOffset(width,height);PresetUI.lastScale=S.uiScale;PresetUI.lastWidth=S.uiWidth;PresetUI.lastHeight=S.uiHeight
    PresetUI.compact=compact
    if compact then
        sidebar.Position=UDim2.fromOffset(0,63);sidebar.Size=UDim2.new(1,0,0,88)
        nav.Position=UDim2.fromOffset(8,44);nav.Size=UDim2.new(1,-16,0,36)
        navLayout.FillDirection=Enum.FillDirection.Horizontal
        nav.AutomaticCanvasSize=Enum.AutomaticSize.X;nav.ScrollingDirection=Enum.ScrollingDirection.X
        for _,btn in pairs(navButtons) do btn.Size=UDim2.fromOffset(132,32) end
        content.Position=UDim2.fromOffset(0,151);content.Size=UDim2.new(1,0,1,-151)
        PresetUI.brandFooter.Visible=false;PresetUI.brandMark.Size=UDim2.fromOffset(54,43)
        brand.TextSize=20;brand.Size=UDim2.new(1,-250,0,30);versionLabel.Size=UDim2.new(1,-250,0,16);versionLabel.Text="VISUAL V5.1.5"
        closeButton.Size=UDim2.fromOffset(44,30);closeButton.Position=UDim2.new(1,-8,.5,0)
        PresetUI.minimize.Size=UDim2.fromOffset(28,30);PresetUI.minimize.Position=UDim2.new(1,-58,.5,0)
        PresetUI.switch.Size=UDim2.fromOffset(72,30);PresetUI.switch.Position=UDim2.new(1,-91,.5,0)
    else
        sidebar.Position=UDim2.fromOffset(0,63);sidebar.Size=UDim2.new(.24,0,1,-63)
        nav.Position=UDim2.fromOffset(8,46);nav.Size=UDim2.new(1,-16,1,-54)
        navLayout.FillDirection=Enum.FillDirection.Vertical
        nav.AutomaticCanvasSize=Enum.AutomaticSize.Y;nav.ScrollingDirection=Enum.ScrollingDirection.Y
        for _,btn in pairs(navButtons) do btn.Size=UDim2.new(1,0,0,32) end
        content.Position=UDim2.new(.24,0,0,63);content.Size=UDim2.new(.76,0,1,-63)
        PresetUI.brandFooter.Visible=true;PresetUI.brandMark.Size=UDim2.fromOffset(67,46)
        brand.TextSize=26;brand.Size=UDim2.new(1,-302,0,30);versionLabel.Size=UDim2.new(1,-302,0,16);versionLabel.Text="VISUAL SUITE  /  NATIVE V5.1.5"
        closeButton.Size=UDim2.fromOffset(60,30);closeButton.Position=UDim2.new(1,-12,.5,0)
        PresetUI.minimize.Size=UDim2.fromOffset(34,30);PresetUI.minimize.Position=UDim2.new(1,-78,.5,0)
        PresetUI.switch.Size=UDim2.fromOffset(86,30);PresetUI.switch.Position=UDim2.new(1,-118,.5,0)
    end
    if wasCompact~=compact then nav.CanvasSize=UDim2.new();nav.CanvasPosition=Vector2.zero end
    PresetUI.filter()
    PresetUI.updateLauncher()
end
PresetUI.resize=resize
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
        if Suite.MapIndex.ready then Suite.MapIndex.add(item) end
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
    if Suite.Creator.before and layers[obj] then Suite.Creator.dirty=true end
    Suite.MapIndex.remove(obj)
    if Suite.Shafts.entries[obj] then Suite.Shafts.drop(obj) end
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
                if layer==obj then
                    if layers[obj]~=obj then restoreManaged(obj,"Reflectance") end
                elseif layer then pcall(function() layer:Destroy() end) end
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
    if obj==wetRoot or obj:IsDescendantOf(wetRoot) then return end
    if Suite.MapIndex.ready then Suite.MapIndex.add(obj) end
    if Suite.Creator.before and (obj:IsA("BasePart") or obj:IsA("Humanoid")) then Suite.Creator.dirty=true end
    if not autoActive() then return end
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

-- Bounded visual updates: original roof sample plus up to four GI surface samples per half-second; extra sun probes only in owned places.
-- No full-map scans; dynamic properties yield to authored changes.
task.spawn(function()
    while Suite.Alive do
        task.wait(S.directorInterval)
        if Suite.Alive and S.enabled and S.lightingEnabled and S.dynamicLighting then
            local ok,err=pcall(updateDynamicLighting)
            if not ok then Suite.LastVisualError=tostring(err) end
        end
        if Suite.Alive and S.enabled and S.lightingEnabled then
            if S.adaptiveAtmosphere and not S.exposureLock then
                local ok,err=pcall(AtmosphereEngine.update,false)
                if not ok then Suite.LastVisualError=tostring(err) end
            end
            local giOk,giErr=pcall(Suite.GI.update)
            if not giOk then Suite.LastVisualError=tostring(giErr) end
            if S.lensFlareEnabled or S.motionBlurEnabled then
                local opticsOk,opticsErr=pcall(Suite.Optics.sync)
                if not opticsOk then Suite.LastVisualError=tostring(opticsErr) end
            end
            if (Suite.V4.active() or (S.waterLightGuard and math.abs(Suite.Water.factor(Suite.Water.coverage,S.waterGuardStrength)-(Suite.Water.lastBloomGuard or 1))>.025)) and not S.exposureLock then
                local bloomOK,bloomErr=pcall(Performance.applyBloom)
                if not bloomOK then Suite.LastVisualError=tostring(bloomErr) end
            end
            local ok,err=pcall(gradeState.sync,Suite.GetModeProfile())
            if not ok then Suite.LastVisualError=tostring(err) end
        end
    end
end)

-- Track this single connection so Destroy disconnects it with the other resources.
track(RunService.Heartbeat:Connect(stepColorGrade))
track(RunService.Heartbeat:Connect(function(dt)
    CameraEngine.step(dt)
    if S.lensFlareEnabled or S.motionBlurEnabled then
        local ok,err=pcall(Suite.Optics.step,dt)
        if not ok then Suite.LastVisualError=tostring(err) end
    end
end))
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

-- Shaft maintenance is decoupled from RenderStepped and reuses indexed windows.
task.spawn(function()
    while Suite.Alive do
        task.wait(({.65,.9,1.25,1.6})[Performance.opticalLevel()+1])
        if not Suite.Alive then break end
        if S.shaftEnabled or Suite.Shafts.count>0 then
            Suite.Shafts.safeUpdate()
        end
    end
end)

-- Weather effects sample only a small camera-local region. Lens uses bounded 15 Hz updates.
task.spawn(function()
    local last=os.clock()
    while Suite.Alive do
        task.wait(.32+Performance.level()*.15)
        if not Suite.Alive then break end
        local now=os.clock();local dt=math.min(1,now-last);last=now
        if S.rainEnabled or S.rainDynamicWet or next(Suite.Rain.particles) then
            local ok,err=pcall(Suite.Rain.step,dt)
            if not ok then Suite.LastVisualError=tostring(err);Suite.Rain.reset();S.rainEnabled=false end
            if main.Visible and S.selectedTab=="rain" and Suite.Rain.draw then Suite.Rain.draw() end
        end
    end
end)
task.spawn(function()
    local last=os.clock()
    while Suite.Alive do
        task.wait(if Performance.opticalLevel()>=2 then .12 else .066)
        if not Suite.Alive then break end
        local now=os.clock();local dt=math.min(.2,now-last);last=now
        if S.lensRainEnabled or Suite.LensRain.gui then
            local ok,err=pcall(Suite.LensRain.step,dt)
            if not ok then Suite.LastVisualError=tostring(err);Suite.LensRain.reset();S.lensRainEnabled=false end
        end
    end
end)
-- Independent low-frequency maintenance; stops after Suite:Destroy().
task.spawn(function()
    while Suite.Alive do
        task.wait(2+Performance.level())
        if Suite.Alive and S.enabled and next(layers) then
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
    if Suite.Benchmark then Suite.Benchmark.cancel() end
    if Suite.Freecam then Suite.Freecam.stop("Suite closed") end
    S.enabled=false;PresetUI.setMenuOpen(false)
    scanRequested=false
    table.clear(pendingMapParts)
    table.clear(Suite.MapIndex.parts);table.clear(Suite.MapIndex.humanoids);table.clear(Suite.MapIndex.windows)
    table.clear(Suite.MapIndex.partList);table.clear(Suite.MapIndex.partSlots);Suite.MapIndex.wetCursor=0
    for _,conn in pairs(characterConnections) do conn:Disconnect() end
    table.clear(characterConnections)
    for _,conn in ipairs(connections)do pcall(function()conn:Disconnect()end)end
    table.clear(connections)
    if cameraConn then pcall(function()cameraConn:Disconnect()end)end
    clearLayers()
    restoreParts()
    restoreLighting()
    if PresetUI.toastTween then PresetUI.toastTween:Cancel() end
    if gui then gui:Destroy()end
    if Suite.Brand then Suite.Brand.destroy() end
    if wetRoot then wetRoot:Destroy()end
    if rawget(_G,"XandMeWetVisualSuite")==self then _G.XandMeWetVisualSuite=nil end
end
Suite.Brand.stage("Restoring visual preferences",.75,true)
showTab(S.selectedTab)
syncControls()
Suite.Brand.stage("Initializing visual effects",.9,true)
if S.enabled and S.quality~="Off" then fullApply() else S.enabled=false end
syncControls()
Suite.Brand.finish(S.uiMotion,S.enabled and "Interface ready • visual effects scheduled" or "Interface ready")
print("[XandMe Wet Visual Suite v5.1.5] Menu key: "..S.menuKey)
