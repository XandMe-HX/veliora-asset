--!strict
--[[
    VELION DISTRICT HUB V5.5.0 - MONOCHROME PRO UI
    For Roblox Violence District - client-side utility module.
    Native Roblox UI; no external interface library.
    IMPORTANT: Does not spoof server state or grant server-side immunity.
    Existing observational features remain unverified; no game security bypass.
    User-supplied controllers; runtime compatibility is unverified.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui",10)
if not playerGui then warn("[Velion VD] PlayerGui unavailable"); return end

local environment = (type(getgenv)=="function" and getgenv()) or _G
if type(environment.VelionVDCleanup)=="function" then
    pcall(environment.VelionVDCleanup)
end
for _,name in ipairs({"VelionDistrictHub","VelionDistrictHubV2"}) do
    local previousGui=playerGui:FindFirstChild(name)
    if previousGui then previousGui:Destroy() end
end

local state = {
    alive=true, playerESP=false, objectiveESP=false, npcESP=false,
    fullbright=false, lightIntensity=100, noFog=false, noClip=false, noCollisionPlayer=false, playerCollisionStatus="OFF",
    speed=false, speedValue=24, fov=114,
    crosshair=false,crosshairLength=6,crosshairGap=4,crosshairThickness=2,crosshairDot=true,
    crosshairStyle="Classic",crosshairDynamic=false,crosshairSpread=5,crosshairRainbow=false,crosshairRainbowSpeed=1,
    crosshairOpacity=100,crosshairOutline=true,crosshairOutlineThickness=1,crosshairRotation=0,crosshairPositionX=0,crosshairPositionY=0,
    fastVaultAssist=false,fastVaultStatus="OFF",fastVaultThreshold=90,fastVaultDistance=6,
    customFov=false, fovSmoothness=10,fovTurnBoost=5,fovStep=3,fovHotkeys=false,
    smoothCamera=false, cameraTurnTime=0.08,
    smoothZoom=false, cameraZoomTime=0.18,
    moonwalk=false, moonwalkResponsiveness=28, moonwalkMaxTorque=50000, moonwalkWiggleSpeed=48, moonwalkWiggleAngle=18,
    moonwalkStatus="OFF | assign a shortcut in Settings",
    killerAlert=false, offscreenESP=false, hidden=false, scanProgress="Disabled",
    expanded=true, activeTab="Home", sceneBlur=false,
    killerESP=false, survivorESP=false, unknownESP=false,
    survivorItemsESP=false, worldItemsESP=false,
    abilityNotify=false, roleTracking=false,
    playerNames=false, playerDistance=false,
    playerMask=false, chaseStatus=false, knockedStatus=false, hookedStatus=false,
    playerHighlight=false, objectHighlight=false, highlightMode="Outline", nextKiller=false, skillMonitor=false,
    autoSkillCheck=false, whiteZoneOffset=109, skillInputLead=6, skillQAStatus="OFF",
    autoParry=false, antiBlind=false, antiAFK=false, noFall=false, noSlow=false, parryQAStatus="OFF",
    inputStatus="User-supplied input controller",
    generatorESP=false, palletESP=false, windowESP=false, hookESP=false,
    gateESP=false, generatorProgressESP=false, espDistance=650,
    identifiedObjectives=0, unknownRoles=0,
    progressScale="Auto", progressUnknown=0,
    worldItemsFound=0, scanMapCount=0, scanInteractableCount=0,
    abilityStatus="Waiting for replicated ability signals",
    abilityLast="No verified activation",
    abilitySignalsObserved=0, abilityNotificationCount=0,
    lastRoleTransition="None detected",
    roleTransitions=0, trackedPlayers=0,
    maxWorldLabels=22, maxWorldHighlights=20, objectLabels=false,
    generatorNameESP=true,palletNameESP=true,windowNameESP=true,
    hookNameESP=true,gateNameESP=true,itemNameESP=true,
    scanCandidates=0, scanScanned=0, scanDurationMs=0,
    visibleLabels=0, visibleHighlights=0, fps=60,
    highlightBudgetAvailable=20, objectiveOrder=0, npcFound=0, npcVisible=0,
}
local palette = {
    bg=Color3.fromRGB(26,28,27),
    side=Color3.fromRGB(43,45,42),
    surface=Color3.fromRGB(67,69,66),
    accent=Color3.fromRGB(220,230,220),
    green=Color3.fromRGB(126,222,167),
    white=Color3.fromRGB(241,242,250),
    muted=Color3.fromRGB(164,170,191),
    yellow=Color3.fromRGB(248,186,68),
    red=Color3.fromRGB(249,90,113)
}
local connections = {}
-- Local UI diagnostics only: no game security interception or global hooks.
local runtimeLog=(function()
    local log={entries={},total=0,started=os.clock(),lastUpdate=0}
    function log.record(source,err)
        log.total+=1
        local message=tostring(err):sub(1,240)
        local last=log.entries[#log.entries]
        if last and last.source==source and last.message==message then
            last.count+=1
            last.time=os.clock()
        else
            log.entries[#log.entries+1]={source=source,message=message,count=1,time=os.clock()}
        end
        if #log.entries>32 then table.remove(log.entries,1) end
    end
    function log.clear()
        table.clear(log.entries)
        log.total=0
    end
    function log.snapshot()
        local lines={}
        for i=math.max(1,#log.entries-3),#log.entries do
            local item=log.entries[i]
            lines[#lines+1]=string.format("+%.1fs | %s x%d: %s",item.time-log.started,item.source,item.count,item.message)
        end
        return #lines==0 and "No local UI errors recorded." or table.concat(lines,"\n")
    end
    return log
end)()
local function connect(signal,callback)
    local connection=signal:Connect(callback)
    connections[#connections+1]=connection
    return connection
end
local function create(class,parent,props)
    local item=Instance.new(class)
    for name,value in pairs(props or {}) do item[name]=value end
    item.Parent=parent
    return item
end
local function round(item,radius)
    create("UICorner",item,{CornerRadius=UDim.new(0,radius or 8)})
end
local function label(parent,text,x,y,w,h,size,color)
    return create("TextLabel",parent,{
        BackgroundTransparency=1,
        Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        Text=text,TextColor3=color or palette.white,
        TextXAlignment=Enum.TextXAlignment.Left,
        TextYAlignment=Enum.TextYAlignment.Center,
        TextWrapped=true,Font=Enum.Font.Gotham,TextSize=size or 12
    })
end
local function button(parent,text,x,y,w,h)
    local item=create("TextButton",parent,{
        Text=text,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h),
        BackgroundColor3=palette.surface,
        TextColor3=palette.white,Font=Enum.Font.GothamBold,
        TextSize=12,AutoButtonColor=true,BorderSizePixel=0
    })
    round(item,8)
    return item
end

-- ============================================================
-- MINI HUD UI: collapsible, responsive, game-first overlay.
-- No external UI library, no extra render loops for decoration.
-- ============================================================

-- Glass appearance values live in this typed table.

-- Main panel: same feature dashboard in all three glass styles.
-- Roblox has NO per-UI backdrop blur or real refraction. Tint, rim and sheen
-- emulate the surface. The optional Lighting blur affects the whole scene.

local espColors={
    Killer=Color3.fromRGB(255,45,55),
    Survivor=Color3.fromRGB(70,235,120),
    Unassigned=Color3.fromRGB(255,218,70),
    Generator=Color3.fromRGB(194,108,255),
    Pallet=Color3.fromRGB(255,196,86),
    Window=Color3.fromRGB(95,233,223),
    Hook=Color3.fromRGB(248,122,170),
    Gate=Color3.fromRGB(122,244,165),
    Chased=Color3.fromRGB(255,155,80),
    Knocked=Color3.fromRGB(244,199,78),
    Hooked=Color3.fromRGB(255,134,195),
    Unknown=Color3.fromRGB(184,180,205),
    Item=Color3.fromRGB(246,213,104),
    Crosshair=Color3.fromRGB(255,255,255),
}
local function highlightStyle(h: Highlight,color: Color3)
    h.FillColor=color
    h.OutlineColor=color
    h.FillTransparency=(state.highlightMode=="Outline") and 1 or .79
    h.OutlineTransparency=(state.highlightMode=="Fill") and 1 or 0
end
local function categoryName(key: string): string
    if key=="palletwrong" or key=="pallet" then return "Pallet" end
    if key=="generator" then return "Generator" end
    if key=="window" then return "Window" end
    if key=="hook" then return "Hook" end
    if key=="gate" then return "Gate" end
    if key=="item" then return "Item" end
    return "Unknown"
end
local function categoryColor(key: string): Color3
    return espColors[categoryName(key)] or espColors.Unknown
end

-- Native window is the only menu. This ScreenGui contains ESP overlays
-- only, so no hidden large Frame can block mouse/touch interactions.
local existingOverlay=playerGui:FindFirstChild("VelionDistrictOverlayV4")
if existingOverlay then existingOverlay:Destroy() end
local gui=create("ScreenGui",playerGui,{
    Name="VelionDistrictOverlayV4",ResetOnSpawn=false,
    IgnoreGuiInset=true,DisplayOrder=9999,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling
})
-- Non-interactive screen-center overlay; inherits existing lobby recovery.
local crosshairStyles={"Classic","Plus","Dot","Circle","Circle + Dot","T-Shape","X-Shape","Diamond","Square","Chevron","Four Corners","Minimal"}
local crosshairUI=(function()
    local holder=create("Frame",gui,{
        Name="VelionCrosshair",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
        Size=UDim2.fromOffset(160,160),BackgroundTransparency=1,BorderSizePixel=0,
        Active=false,ClipsDescendants=false,Visible=false,ZIndex=20
    })
    local lines={}
    for i=1,8 do
        local line=create("Frame",holder,{
            Name="Segment"..i,AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,
            BackgroundColor3=espColors.Crosshair,Active=false,Visible=false,ZIndex=21
        })
        local stroke=create("UIStroke",line,{Color=Color3.new(0,0,0),Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
        lines[i]={part=line,stroke=stroke}
    end
    local function roundShape(name,z)
        local part=create("Frame",holder,{
            Name=name,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
            BackgroundTransparency=1,BorderSizePixel=0,Active=false,Visible=false,ZIndex=z
        })
        create("UICorner",part,{CornerRadius=UDim.new(1,0)})
        return part
    end
    local dot=roundShape("Dot",22)
    local dotStroke=create("UIStroke",dot,{Color=Color3.new(0,0,0),ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    local ringOutline=roundShape("RingOutline",20)
    local ringBackStroke=create("UIStroke",ringOutline,{Color=Color3.new(0,0,0),ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    local ring=roundShape("Ring",21)
    local ringStroke=create("UIStroke",ring,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    local spread=0
    local count=0
    local color=espColors.Crosshair
    local alpha=1
    local thickness=2
    local outline=1
    local function line(x1,y1,x2,y2)
        count+=1
        local entry=lines[count]
        if not entry then return end
        local dx,dy=x2-x1,y2-y1
        local part=entry.part
        part.Position=UDim2.new(.5,(x1+x2)/2,.5,(y1+y2)/2)
        part.Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),thickness)
        part.Rotation=math.deg(math.atan2(dy,dx))
        part.BackgroundColor3=color
        part.BackgroundTransparency=1-alpha
        entry.stroke.Enabled=state.crosshairOutline
        entry.stroke.Thickness=outline
        entry.stroke.Transparency=1-alpha
        part.Visible=true
    end
    local function update(dt)
        holder.Visible=state.alive and state.crosshair
        if not holder.Visible then spread=0;return end
        local target=0
        if state.crosshairDynamic then
            local char=player.Character
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health>0 then
                target=math.clamp(hum.MoveDirection.Magnitude,0,1)*state.crosshairSpread
            end
        end
        spread=dt and (spread+(target-spread)*(1-math.exp(-16*dt))) or target
        local l=state.crosshairLength
        local g=state.crosshairGap+spread
        thickness=state.crosshairThickness
        outline=state.crosshairOutlineThickness
        alpha=state.crosshairOpacity/100
        color=state.crosshairRainbow and Color3.fromHSV((os.clock()*state.crosshairRainbowSpeed*.18)%1,1,1) or espColors.Crosshair
        holder.Position=UDim2.new(.5,state.crosshairPositionX,.5,state.crosshairPositionY)
        holder.Rotation=state.crosshairRotation
        count=0
        dot.Visible=false;ring.Visible=false;ringOutline.Visible=false
        local style=state.crosshairStyle
        if style=="Classic" or style=="T-Shape" or style=="Minimal" then
            local len=style=="Minimal" and math.max(2,l*.5) or l
            line(-g-len,0,-g,0);line(g,0,g+len,0)
            if style~="T-Shape" then line(0,-g-len,0,-g) end
            line(0,g,0,g+len)
        elseif style=="Plus" then
            local e=l+g
            line(-e,0,e,0);line(0,-e,0,e)
        elseif style=="Dot" then
            -- Dot is handled independently below.
        elseif style=="Circle" or style=="Circle + Dot" then
            local diameter=math.max(4,2*(l+g))
            ring.Size=UDim2.fromOffset(diameter,diameter);ringOutline.Size=ring.Size
            ringStroke.Color=color;ringStroke.Thickness=thickness;ringStroke.Transparency=1-alpha
            ringBackStroke.Thickness=thickness+2*outline;ringBackStroke.Transparency=1-alpha
            ring.Visible=true;ringOutline.Visible=state.crosshairOutline
        elseif style=="X-Shape" then
            local a,b=g/math.sqrt(2),(g+l)/math.sqrt(2)
            for _,sx in ipairs({-1,1}) do
                for _,sy in ipairs({-1,1}) do line(sx*a,sy*a,sx*b,sy*b) end
            end
        elseif style=="Diamond" then
            local e=l+g
            line(0,-e,e,0);line(e,0,0,e);line(0,e,-e,0);line(-e,0,0,-e)
        elseif style=="Square" then
            local e=l+g
            line(-e,-e,e,-e);line(e,-e,e,e);line(e,e,-e,e);line(-e,e,-e,-e)
        elseif style=="Chevron" then
            local e=l+g
            line(-e,e*.5,0,-e*.5);line(0,-e*.5,e,e*.5)
        elseif style=="Four Corners" then
            local e=l+g
            for _,sx in ipairs({-1,1}) do
                for _,sy in ipairs({-1,1}) do
                    line(sx*e,sy*e,sx*g,sy*e);line(sx*e,sy*e,sx*e,sy*g)
                end
            end
        end
        for i=count+1,#lines do lines[i].part.Visible=false end
        dot.Visible=style=="Dot" or style=="Circle + Dot" or (state.crosshairDot and style~="Circle")
        dot.Size=UDim2.fromOffset(style=="Dot" and math.max(2,thickness*2) or thickness,style=="Dot" and math.max(2,thickness*2) or thickness)
        dot.BackgroundColor3=color;dot.BackgroundTransparency=1-alpha
        dotStroke.Enabled=state.crosshairOutline;dotStroke.Thickness=outline;dotStroke.Transparency=1-alpha
    end
    local elapsed=0
    connect(RunService.Heartbeat,function(dt)
        if not state.alive or not state.crosshair then elapsed=0;return end
        if not state.crosshairDynamic and not state.crosshairRainbow then return end
        elapsed+=dt
        if elapsed<1/30 then return end
        local step=elapsed;elapsed=0
        update(step)
    end)
    return {update=function() update(nil) end}
end)()
local alert=create("TextLabel",gui,{
    Name="KillerWarning",Text="",Visible=false,
    AnchorPoint=Vector2.new(.5,0),
    Position=UDim2.new(.5,0,0,12),
    Size=UDim2.new(.92,0,0,43),
    TextColor3=espColors.Killer,TextSize=14,
    Font=Enum.Font.GothamBold,
    BackgroundColor3=Color3.fromRGB(26,28,33),
    BackgroundTransparency=.15,BorderSizePixel=0,
    TextStrokeTransparency=.6
})
round(alert,12)
create("UISizeConstraint",alert,{
    MinSize=Vector2.new(220,43),MaxSize=Vector2.new(410,43)
})
create("UIStroke",alert,{
    Color=espColors.Killer,Thickness=1,Transparency=.35
})

-- XandMe Native UI: opaque grayscale surfaces, native Roblox widgets.
-- No external loader, library theme, or global input hooks.
local Native,Window=(function()
    local ui={Options={}}
    -- UI preferences are independent from the gameplay and shortcut state.
    local prefs={theme="Dark",motion="Balanced",compact=false,width=880,height=600}
    local saved=environment.VelionVDUIPrefs
    local appearancePath="VelionDistrict/xandme-appearance.json"
    local appearanceService=game:GetService("HttpService")
    local appearanceDisk=type(isfolder)=="function" and type(makefolder)=="function" and type(writefile)=="function" and type(readfile)=="function" and type(isfile)=="function"
    if appearanceDisk then pcall(function()
        if isfile(appearancePath) then local raw=readfile(appearancePath);if type(raw)=="string" and #raw<=16384 then local decoded=appearanceService:JSONDecode(raw);if type(decoded)=="table" then saved=decoded end end end
    end) end
    local function validSize(v,lo,hi)
        return type(v)=="number" and v==v and math.abs(v)<math.huge and v>=lo and v<=hi
    end
    if type(saved)=="table" then
        if table.find({"Dark","AMOLED","Glass"},saved.theme) then prefs.theme=saved.theme end
        if table.find({"Premium","Balanced","Performance"},saved.motion) then prefs.motion=saved.motion end
        if type(saved.compact)=="boolean" then prefs.compact=saved.compact end
        if validSize(saved.width,420,1280) then prefs.width=saved.width end
        if validSize(saved.height,360,900) then prefs.height=saved.height end
    end
    local saveSerial=0
    local function saveAppearance()
        environment.VelionVDUIPrefs=table.clone(prefs)
        if not appearanceDisk then return end
        saveSerial+=1;local serial=saveSerial
        task.delay(.35,function()
            if not state.alive or serial~=saveSerial then return end
            local ok,err=pcall(function()
                if not isfolder("VelionDistrict") then makefolder("VelionDistrict") end
                writefile(appearancePath,appearanceService:JSONEncode(prefs))
            end)
            if not ok then runtimeLog.record("appearance save",err) end
        end)
    end
    local activeUITweens=setmetatable({},{__mode="k"})
    local fixedColors=setmetatable({},{__mode="k"})
    local rowMetrics=setmetatable({},{__mode="k"})
    local recent={}
    local repainters={}
    local rowOrder={}
    local function nextRowOrder(container)
        rowOrder[container]=(rowOrder[container] or 0)+1
        return rowOrder[container]
    end
    local C={
        black=Color3.fromRGB(16,16,16),sidebar=Color3.fromRGB(20,20,20),
        row=Color3.fromRGB(26,26,26),button=Color3.fromRGB(34,34,34),
        border=Color3.fromRGB(49,49,49),text=Color3.fromRGB(245,245,245),
        muted=Color3.fromRGB(165,165,165),white=Color3.fromRGB(255,255,255),
    }
    local screen=create("ScreenGui",playerGui,{
        Name="VelionDistrictHubV2",ResetOnSpawn=false,IgnoreGuiInset=false,
        DisplayOrder=10000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    })
    local function motionDuration()
        local panel=screen:FindFirstChild("XandMeWindow")
        if prefs.motion=="Performance" or (panel and not panel.Visible) then return 0 end
        return prefs.motion=="Premium" and .19 or .10
    end
    local function animate(obj,goals,style)
        local channel=goals.BackgroundTransparency~=nil and "hover" or goals.Position~=nil and "position" or goals.Size~=nil and "size" or "color"
        local bucket=activeUITweens[obj]
        if not bucket then bucket={};activeUITweens[obj]=bucket end
        local old=bucket[channel]
        if old then old:Cancel();bucket[channel]=nil end
        local duration=motionDuration()
        if duration==0 then
            for key,value in pairs(goals) do obj[key]=value end
            return
        end
        local tween=TweenService:Create(obj,TweenInfo.new(duration,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goals)
        bucket[channel]=tween
        tween:Play()
    end
    local ripples=setmetatable({},{__mode="k"})
    local function buttonMotion(b)
        b.AutoButtonColor=false
        connect(b.MouseEnter,function() animate(b,{BackgroundTransparency=.14}) end)
        connect(b.MouseLeave,function() animate(b,{BackgroundTransparency=0}) end)
        connect(b.Activated,function()
            if prefs.motion~="Premium" or not b.Visible or not b.Parent then return end
            if ripples[b] then ripples[b]:Destroy() end
            local ripple=create("Frame",b,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(4,4),
                BackgroundColor3=Color3.fromRGB(175,175,175),BackgroundTransparency=.7,BorderSizePixel=0,ZIndex=b.ZIndex+1})
            ripples[b]=ripple;round(ripple,100);b.ClipsDescendants=true
            TweenService:Create(ripple,TweenInfo.new(.24),{Size=UDim2.fromOffset(b.AbsoluteSize.X*1.5,b.AbsoluteSize.X*1.5),BackgroundTransparency=1}):Play()
            task.delay(.26,function() if ripples[b]==ripple then ripples[b]=nil end;if ripple.Parent then ripple:Destroy() end end)
        end)
    end
    local function stroke(item)
        create("UIStroke",item,{Color=C.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    end
    local function text(parent,caption,size,medium,color)
        return create("TextLabel",parent,{
            BackgroundTransparency=1,Text=caption,TextColor3=color or C.text,
            TextSize=size,Font=medium and Enum.Font.BuilderSansMedium or Enum.Font.BuilderSans,
            TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,
            TextWrapped=true,BorderSizePixel=0,
            Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y
        })
    end
    local function btn(parent,caption,width,height)
        local b=create("TextButton",parent,{
            Text=caption,TextSize=12,Font=Enum.Font.BuilderSansMedium,TextColor3=C.text,
            BackgroundColor3=C.button,BackgroundTransparency=0,AutoButtonColor=true,
            BorderSizePixel=0,Size=UDim2.fromOffset(width,height)
        })
        round(b,6);stroke(b);buttonMotion(b)
        return b
    end
    local function list(parent,padding,direction)
        return create("UIListLayout",parent,{
            FillDirection=direction or Enum.FillDirection.Vertical,
            SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,padding)
        })
    end
    local function pad(parent,n)
        create("UIPadding",parent,{
            PaddingTop=UDim.new(0,n),PaddingBottom=UDim.new(0,n),
            PaddingLeft=UDim.new(0,n),PaddingRight=UDim.new(0,n)
        })
    end
    local function safe(name,fn,...)
        if not fn then return end
        local ok,err=pcall(fn,...)
        if not ok then
            runtimeLog.record("native UI / "..name,err)
            warn("[XandMe UI] "..name..": "..tostring(err))
        end
        return ok
    end
    local function bindClick(b,name,fn)
        connect(b.Activated,function()
            if state.alive then safe(name,fn) end
        end)
    end
    local root=create("Frame",screen,{
        Name="XandMeWindow",AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.94,.88),
        BackgroundColor3=C.black,BackgroundTransparency=0,BorderSizePixel=0,
        ClipsDescendants=true,Visible=true
    })
    round(root,12);stroke(root)
    local bounds=create("UISizeConstraint",root,{MaxSize=Vector2.new(prefs.width,prefs.height)})
    local header=create("Frame",root,{Size=UDim2.new(1,0,0,62),BackgroundColor3=C.black,BorderSizePixel=0,Active=true})
    local brand=text(header,"XandMe.",26,true)
    brand.Position=UDim2.fromOffset(16,7);brand.Size=UDim2.new(1,-144,0,30);brand.AutomaticSize=Enum.AutomaticSize.None
    local subtitle=text(header,"VELION DISTRICT  /  NATIVE V5.5.0",10,false,C.muted)
    subtitle.Position=UDim2.fromOffset(17,38);subtitle.Size=UDim2.new(1,-144,0,15);subtitle.AutomaticSize=Enum.AutomaticSize.None
    local minimize=btn(header,"−",34,30)
    minimize.AnchorPoint=Vector2.new(1,.5);minimize.Position=UDim2.new(1,-78,.5,0)
    local close=btn(header,"Close",60,30)
    close.AnchorPoint=Vector2.new(1,.5);close.Position=UDim2.new(1,-12,.5,0)
    close.BackgroundColor3=Color3.fromRGB(82,31,36)
    close.TextColor3=Color3.fromRGB(255,230,230)
    create("Frame",root,{Position=UDim2.fromOffset(0,62),Size=UDim2.new(1,0,0,1),BackgroundColor3=C.border,BorderSizePixel=0})
    local sidebar=create("ScrollingFrame",root,{
        Name="Navigation",Position=UDim2.fromOffset(0,63),Size=UDim2.new(.24,0,1,-63),
        BackgroundColor3=C.sidebar,BackgroundTransparency=0,BorderSizePixel=0,
        ScrollBarThickness=2,ScrollBarImageColor3=C.border,CanvasSize=UDim2.new(),
        AutomaticCanvasSize=Enum.AutomaticSize.Y
    })
    pad(sidebar,8);list(sidebar,5)
    local navTitle=text(sidebar,"NAVIGATION",10,true,C.muted);navTitle.LayoutOrder=0
    local content=create("Frame",root,{
        Position=UDim2.new(.24,0,0,63),Size=UDim2.new(.76,0,1,-63),
        BackgroundColor3=C.black,BackgroundTransparency=0,BorderSizePixel=0
    })
    local window={Root=root,Screen=screen,Minimized=false,Tabs={}}
    function window:MotionDuration() return motionDuration() end
    function window:Open()
        self:ResetPosition()
        self.Minimized=false
        root.Visible=true
    end
    function window:Minimize()
        if root.Visible then
            self.Minimized=true
            root.Visible=false
            self:ResetPosition()
        else
            self:Open()
        end
    end
    function window:Close()
        local cleanup=environment.VelionVDCleanup
        if type(cleanup)=="function" then cleanup() end
    end
    local reopen=btn(screen,"XandMe",86,34)
    reopen.Name="XandMeReopen"
    reopen.Position=UDim2.new(0,12,.5,-17)
    reopen.Visible=false
    local function updateLauncher()
        local pos=header.AbsolutePosition-screen.AbsolutePosition
        local size=header.AbsoluteSize
        local viewport=screen.AbsoluteSize
        local headerClipped=pos.X<0 or pos.Y<0 or pos.X+size.X>viewport.X or pos.Y+size.Y>viewport.Y
        reopen.Text=root.Visible and "Center" or "XandMe"
        reopen.Visible=not root.Visible or headerClipped
    end
    bindClick(reopen,"reopen",function()
        window:Open()
    end)
    connect(root:GetPropertyChangedSignal("Visible"),updateLauncher)
    connect(header:GetPropertyChangedSignal("AbsolutePosition"),updateLauncher)
    connect(screen:GetPropertyChangedSignal("AbsoluteSize"),updateLauncher)
    bindClick(minimize,"minimize",function() window:Minimize() end)
    bindClick(close,"unload",function() window:Close() end)
    connect(UserInputService.InputBegan,function(input)
        if state.alive and input.KeyCode==Enum.KeyCode.RightControl and not UserInputService:GetFocusedTextBox() then
            window:Minimize()
        end
    end)
    local Methods={}
    local drag=nil
    local windowDrag=nil
    local resizeDrag=nil
    local grip=create("TextButton",root,{AnchorPoint=Vector2.new(1,1),Position=UDim2.fromScale(1,1),Size=UDim2.fromOffset(22,22),Text="◢",TextSize=15,TextColor3=C.muted,BackgroundTransparency=1,ZIndex=25})
    connect(grip.InputBegan,function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            resizeDrag={input=input,start=Vector2.new(input.Position.X,input.Position.Y),size=root.AbsoluteSize}
        end
    end)
    local searchRows={}
    local searchBox=nil
    local function moveWindowPosition(point)
        root.Position=UDim2.fromOffset(point.X,point.Y)
    end
    function window:ResetPosition()
        windowDrag=nil;root.Position=UDim2.fromScale(.5,.5)
    end
    connect(screen:GetPropertyChangedSignal("AbsoluteSize"),function() window:ResetPosition() end)
    connect(root:GetPropertyChangedSignal("Visible"),function() if not root.Visible then windowDrag=nil;drag=nil;resizeDrag=nil;brand.Position=UDim2.fromOffset(16,7) end end)
    connect(header.InputBegan,function(input)
        if not state.alive or not root.Visible or windowDrag then return end
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        for _,control in ipairs({minimize,close}) do
            local pos,size=control.AbsolutePosition,control.AbsoluteSize
            if input.Position.X>=pos.X and input.Position.X<=pos.X+size.X
                and input.Position.Y>=pos.Y and input.Position.Y<=pos.Y+size.Y then return end
        end
        windowDrag={input=input,start=Vector2.new(input.Position.X,input.Position.Y),center=root.AbsolutePosition-screen.AbsolutePosition+root.AbsoluteSize/2}
    end)
    connect(UserInputService.InputChanged,function(input)
        if not state.alive then return end
        if resizeDrag then
            local held=resizeDrag.input
            if input==held or (held.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
                local delta=Vector2.new(input.Position.X,input.Position.Y)-resizeDrag.start
                prefs.width=math.clamp(resizeDrag.size.X+2*delta.X,420,1280)
                prefs.height=math.clamp(resizeDrag.size.Y+2*delta.Y,360,900)
                bounds.MaxSize=Vector2.new(prefs.width,prefs.height)
            end
        elseif root.Visible and prefs.motion=="Premium" and input.UserInputType==Enum.UserInputType.MouseMovement then
            local x=math.clamp((input.Position.X-root.AbsolutePosition.X)/math.max(1,root.AbsoluteSize.X),0,1)
            brand.Position=UDim2.fromOffset(16+(x-.5)*5,7)
        end
        if windowDrag then
            local held=windowDrag.input
            if input==held or (held.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
                local point=Vector2.new(input.Position.X,input.Position.Y)
                moveWindowPosition(windowDrag.center+point-windowDrag.start)
            end
        end
        if not drag then return end
        if input==drag.input or (drag.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
            drag.update(input.Position.X)
        end
    end)
    connect(UserInputService.InputEnded,function(input)
        if resizeDrag and (input==resizeDrag.input or input.UserInputType==Enum.UserInputType.MouseButton1) then resizeDrag=nil;saveAppearance();if window.RecordResize then window:RecordResize() end;if window.RefreshAppearance then window:RefreshAppearance() end end
        if drag and (input==drag.input or input.UserInputType==Enum.UserInputType.MouseButton1) then drag=nil end
        if windowDrag and (input==windowDrag.input or input.UserInputType==Enum.UserInputType.MouseButton1) then windowDrag=nil end
    end)
    local function applySettingsSearch()
        if not searchBox then return end
        local query=searchBox.Text:lower():match("^%s*(.-)%s*$") or ""
        for _,entry in ipairs(searchRows) do
            entry.frame.Visible=query=="" or string.find(entry.title:lower(),query,1,true)~=nil
        end
    end
    local function newRow(container,title,desc,rightWidth)
        local frame=create("Frame",container,{
            LayoutOrder=nextRowOrder(container),BackgroundColor3=C.row,BackgroundTransparency=0,BorderSizePixel=0,
            Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y
        })
        round(frame,8);stroke(frame);pad(frame,10)
        local minSize=create("UISizeConstraint",frame,{MinSize=Vector2.new(0,prefs.compact and 42 or 54)})
        local rowList=list(frame,prefs.compact and 5 or 8)
        local rowPadding=frame:FindFirstChildOfClass("UIPadding")
        rowMetrics[frame]={constraint=minSize,layout=rowList,padding=rowPadding}
        if prefs.compact and rowPadding then for _,key in ipairs({"PaddingTop","PaddingBottom","PaddingLeft","PaddingRight"}) do rowPadding[key]=UDim.new(0,7) end end
        local top=create("Frame",frame,{LayoutOrder=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1})
        create("UISizeConstraint",top,{MinSize=Vector2.new(0,34)})
        local left=create("Frame",top,{
            BackgroundTransparency=1,Size=UDim2.new(1,-rightWidth,0,0),
            AutomaticSize=Enum.AutomaticSize.Y
        })
        list(left,4)
        local heading=text(left,title,13,true);heading.LayoutOrder=1
        local detail=text(left,desc or "",11,false,C.muted);detail.LayoutOrder=2;detail.Visible=detail.Text~=""
        local result={Frame=frame}
        if container.Name=="Settings" then
            searchRows[#searchRows+1]={frame=frame,title=title.." "..(desc or "")}
            applySettingsSearch()
        end
        function result:SetDesc(value)
            detail.Text=tostring(value or "")
            detail.Visible=detail.Text~=""
        end
        function result:SetTitle(value) heading.Text=tostring(value) end
        if rightWidth>0 then
            local actions=create("Frame",top,{
                AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,0,.5,0),
                Size=UDim2.fromOffset(rightWidth-6,34),BackgroundTransparency=1
            })
            local layout=list(actions,5,Enum.FillDirection.Horizontal)
            layout.HorizontalAlignment=Enum.HorizontalAlignment.Right
            layout.VerticalAlignment=Enum.VerticalAlignment.Center
            result.Actions=actions
        end
        return result
    end
    function Methods:AddParagraph(cfg)
        return newRow(self.Container,cfg.Title,cfg.Content,0)
    end
    function Methods:AddButton(cfg)
        local obj=newRow(self.Container,cfg.Title,cfg.Description,88)
        local b=btn(obj.Actions,cfg.ButtonText or "OPEN",74,30)
        bindClick(b,cfg.Title,cfg.Callback)
        return obj
    end
    function Methods:AddSection(title)
        local heading=text(self.Container,title,15,true)
        heading.LayoutOrder=nextRowOrder(self.Container)
        heading.Size=UDim2.new(1,0,0,26);heading.AutomaticSize=Enum.AutomaticSize.None
        return setmetatable({Container=self.Container},{__index=Methods})
    end
    function Methods:AddToggle(id,cfg)
        local obj=newRow(self.Container,cfg.Title,cfg.Description,150)
        obj.Value=cfg.Default==true;obj.Type="Toggle"
        local key=btn(obj.Actions,"Unbound",67,30);key.LayoutOrder=1
        local toggle=btn(obj.Actions,"OFF",43,30);toggle.LayoutOrder=3
        function obj:SetBindText(value) key.Text=value or "Unbound" end
        function obj:SetBindCallback(fn) self._bind=fn end
        bindClick(key,id.." shortcut",function() if obj._bind then obj._bind() end end)
        local function paint(shouldAnimate)
            toggle.Text=obj.Value and "ON" or "OFF"
            local goal={BackgroundColor3=obj.Value and C.white or C.button,TextColor3=obj.Value and C.black or C.muted}
            if shouldAnimate then
                animate(toggle,goal)
                if prefs.motion=="Premium" and motionDuration()>0 then toggle.Size=UDim2.fromOffset(39,27);animate(toggle,{Size=UDim2.fromOffset(43,30)},Enum.EasingStyle.Back) end
            else
                toggle.BackgroundColor3=goal.BackgroundColor3;toggle.TextColor3=goal.TextColor3
            end
        end
        function obj:SetValue(value)
            self.Value=value==true;paint(true);safe(id,cfg.Callback,self.Value)
        end
        bindClick(toggle,id,function() obj:SetValue(not obj.Value) end)
        repainters[#repainters+1]=function() paint(false);toggle.Size=UDim2.fromOffset(43,30) end
        paint();ui.Options[id]=obj;self.lastToggle=obj
        return obj
    end
    function Methods:AddSlider(id,cfg)
        local row=newRow(self.Container,cfg.Title,cfg.Description,65)
        local valueText=text(row.Actions,"",12,true)
        valueText.AutomaticSize=Enum.AutomaticSize.None;valueText.Size=UDim2.fromOffset(54,26)
        valueText.TextXAlignment=Enum.TextXAlignment.Right
        local railFrame=create("Frame",row.Frame,{
            LayoutOrder=2,BackgroundColor3=C.row,BackgroundTransparency=0,BorderSizePixel=0,
            Size=UDim2.new(1,0,0,31)
        })
        round(railFrame,6)
        local rail=create("Frame",railFrame,{
            Position=UDim2.new(0,12,.5,-4),Size=UDim2.new(1,-24,0,8),
            BackgroundColor3=C.border,BorderSizePixel=0,Active=true
        })
        round(rail,4)
        local fill=create("Frame",rail,{Size=UDim2.fromScale(0,1),BackgroundColor3=C.white,BorderSizePixel=0})
        round(fill,4)
        local knob=create("Frame",rail,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(0,.5),Size=UDim2.fromOffset(15,15),BackgroundColor3=C.white,BorderSizePixel=0})
        round(knob,8)
        rowMetrics[row.Frame].rail=railFrame
        if prefs.compact then railFrame.Size=UDim2.new(1,0,0,25) end
        connect(rail.MouseEnter,function() animate(knob,{Size=UDim2.fromOffset(19,19)}) end)
        connect(rail.MouseLeave,function() animate(knob,{Size=UDim2.fromOffset(15,15)}) end)
        local obj={Type="Slider",Value=cfg.Default}
        local min,max,precision=cfg.Min,cfg.Max,math.clamp(cfg.Rounding or 0,0,3)
        local function normalize(v)
            local number=tonumber(v)
            if not number or number~=number or math.abs(number)==math.huge then return obj.Value end
            local factor=10^precision
            return math.clamp(math.floor(number*factor+.5)/factor,min,max)
        end
        local function paint()
            local t=(obj.Value-min)/math.max(.00001,max-min)
            fill.Size=UDim2.fromScale(t,1);knob.Position=UDim2.fromScale(t,.5)
            valueText.Text=string.format("%."..precision.."f",obj.Value)
        end
        function obj:SetValue(v)
            self.Value=normalize(v);paint();safe(id,cfg.Callback,self.Value)
        end
        local function move(x)
            if rail.AbsoluteSize.X<=0 then return end
            obj:SetValue(min+math.clamp((x-rail.AbsolutePosition.X)/rail.AbsoluteSize.X,0,1)*(max-min))
        end
        connect(rail.InputBegan,function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                drag={input=input,update=move};move(input.Position.X)
            end
        end)
        obj.Value=normalize(cfg.Default);paint();ui.Options[id]=obj
        return obj
    end
    function Methods:AddDropdown(id,cfg)
        local row=newRow(self.Container,cfg.Title,cfg.Description,116)
        local b=btn(row.Actions,"",104,30)
        local panel=create("Frame",row.Frame,{
            LayoutOrder=2,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
            BackgroundColor3=C.button,BorderSizePixel=0,Visible=false
        })
        round(panel,7);pad(panel,8);list(panel,4)
        local obj={Type="Dropdown",Value=type(cfg.Default)=="number" and cfg.Values[cfg.Default] or cfg.Default}
        if not table.find(cfg.Values,obj.Value) then obj.Value=cfg.Values[1] end
        function obj:SetValue(v)
            if not table.find(cfg.Values,v) then return end
            self.Value=v;b.Text=tostring(v);panel.Visible=false;safe(id,cfg.Callback,v)
        end
        for _,value in ipairs(cfg.Values) do
            local v=value
            local option=btn(panel,tostring(v),100,30);option.Size=UDim2.new(1,0,0,30)
            bindClick(option,id,function() obj:SetValue(v) end)
        end
        b.Text=tostring(obj.Value)
        bindClick(b,id,function() panel.Visible=not panel.Visible end)
        ui.Options[id]=obj;return obj
    end
    function Methods:AddColorpicker(id,cfg)
        local parentRow=self.lastToggle
        local row=parentRow and parentRow.Actions and parentRow or newRow(self.Container,cfg.Title,cfg.Description,54)
        local swatch=btn(row.Actions,"",22,24);swatch.LayoutOrder=2;swatch.AutoButtonColor=false;fixedColors[swatch]=true
        local panel=create("Frame",row.Frame,{
            LayoutOrder=2,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
            BackgroundColor3=C.button,BorderSizePixel=0,Visible=false
        })
        round(panel,7);pad(panel,9);list(panel,6)
        text(panel,cfg.Title.." / color",12,true)
        local chips=create("Frame",panel,{Size=UDim2.new(1,0,0,29),BackgroundTransparency=1})
        list(chips,5,Enum.FillDirection.Horizontal)
        local hex=create("TextBox",panel,{
            Size=UDim2.new(1,0,0,30),BackgroundColor3=C.button,TextColor3=C.text,
            Font=Enum.Font.BuilderSans,TextSize=12,ClearTextOnFocus=false,
            PlaceholderText="#RRGGBB",Text="",BorderSizePixel=0
        })
        round(hex,5)
        local feedback=text(panel,"Enter six hexadecimal digits, e.g. #FFFFFF.",11,false,C.muted)
        local reset=btn(panel,"Reset color",92,28);reset.Size=UDim2.new(1,0,0,28)
        local obj={Type="Colorpicker",Value=cfg.Default}
        local function hexString(c)
            return string.format("#%02X%02X%02X",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5))
        end
        function obj:SetValue(v)
            if typeof(v)=="string" then
                local raw=v:match("^%s*(.-)%s*$"):gsub("^#","")
                if not raw:match("^%x%x%x%x%x%x$") then
                    hex.Text=hexString(self.Value);feedback.Text="Invalid HEX. Previous color retained.";return
                end
                v=Color3.fromRGB(tonumber(raw:sub(1,2),16),tonumber(raw:sub(3,4),16),tonumber(raw:sub(5,6),16))
            end
            if typeof(v)~="Color3" then return end
            self.Value=v;swatch.BackgroundColor3=v;hex.Text=hexString(v)
            local ok=safe(id,cfg.Callback,v)
            feedback.Text=ok==false and "Color callback error. See Diagnostics." or "Selected: "..hexString(v)
        end
        for _,v in ipairs({cfg.Default,Color3.fromRGB(255,80,91),Color3.fromRGB(78,173,252),Color3.fromRGB(112,222,154),Color3.fromRGB(244,203,85),Color3.fromRGB(190,128,255),C.white}) do
            local color=v;local chip=btn(chips,"",23,25);chip.BackgroundColor3=color;fixedColors[chip]=true
            bindClick(chip,id,function() obj:SetValue(color) end)
        end
        connect(hex.FocusLost,function() obj:SetValue(hex.Text) end)
        bindClick(reset,id.." reset color",function() obj:SetValue(cfg.Default) end)
        swatch.BackgroundColor3=cfg.Default;hex.Text=hexString(cfg.Default)
        bindClick(swatch,id,function() panel.Visible=not panel.Visible end)
        ui.Options[id]=obj;return obj
    end
    function window:AddTab(cfg)
        local index=#self.Tabs+1
        if cfg.Group then
            local sectionLabel=text(sidebar,cfg.Group,10,true,C.muted)
            sectionLabel.LayoutOrder=index*10-1
            sectionLabel.AutomaticSize=Enum.AutomaticSize.None
            sectionLabel.Size=UDim2.new(1,0,0,19)
        end
        local nav=btn(sidebar,cfg.Title,100,32)
        nav.Size=UDim2.new(1,0,0,32);nav.LayoutOrder=index*10
        nav.TextSize=11;nav.TextWrapped=true;nav.TextXAlignment=Enum.TextXAlignment.Left
        create("UIPadding",nav,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,4)})
        local page=create("ScrollingFrame",content,{
            Name=cfg.Title,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
            BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
            ScrollBarThickness=3,ScrollBarImageColor3=C.muted,Visible=false
        })
        pad(page,11);list(page,8)
        local heading=text(page,cfg.Title,23,true);heading.LayoutOrder=nextRowOrder(page);heading.Size=UDim2.new(1,0,0,36);heading.AutomaticSize=Enum.AutomaticSize.None
        if cfg.Title=="Settings" then
            searchBox=create("TextBox",page,{
                Name="SettingsSearch",Size=UDim2.new(1,0,0,34),BackgroundColor3=C.row,BackgroundTransparency=0,
                Text="",PlaceholderText="Search settings...",PlaceholderColor3=C.muted,TextColor3=C.text,
                Font=Enum.Font.BuilderSans,TextSize=14,ClearTextOnFocus=false,BorderSizePixel=0
            })
            searchBox.LayoutOrder=nextRowOrder(page)
            round(searchBox,7);stroke(searchBox)
            connect(searchBox:GetPropertyChangedSignal("Text"),applySettingsSearch)
        end
        local tab=setmetatable({Container=page,Nav=nav},{__index=Methods})
        self.Tabs[index]=tab
        bindClick(nav,"navigation",function() window:SelectTab(index) end)
        return tab
    end
    function window:SelectTab(index)
        local changed=self.SelectedTab~=index;self.SelectedTab=index
        for i,tab in ipairs(self.Tabs) do
            local active=i==index
            tab.Container.Visible=active
            tab.Nav.BackgroundColor3=active and C.white or C.sidebar
            tab.Nav.TextColor3=active and C.black or C.muted
            if active and changed and root.Visible and motionDuration()>0 then tab.Container.Position=UDim2.fromOffset(5,0);animate(tab.Container,{Position=UDim2.fromOffset(0,0)}) else tab.Container.Position=UDim2.fromOffset(0,0) end
        end
    end
    local notice=nil
    local noticeTween=nil
    function ui:Notify(cfg)
        if not state.alive then return end
        if noticeTween then noticeTween:Cancel();noticeTween=nil end
        if notice then notice:Destroy() end
        local toast=create("CanvasGroup",screen,{
            Name="XandMeToast",GroupTransparency=1,
            AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-12,1,-12),
            Size=UDim2.new(.85,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
            BackgroundColor3=C.black,BorderSizePixel=0
        })
        notice=toast;round(toast,8);stroke(toast);pad(toast,12);list(toast,5)
        create("UISizeConstraint",toast,{MaxSize=Vector2.new(340,1000)})
        text(toast,cfg.Title or "XandMe",13,true)
        text(toast,cfg.Content or "",11,false,C.muted)
        local duration=motionDuration()
        if duration>0 then noticeTween=TweenService:Create(toast,TweenInfo.new(duration),{GroupTransparency=0});noticeTween:Play() else toast.GroupTransparency=0 end
        task.delay(cfg.Duration or 3,function()
            if not state.alive or notice~=toast or not toast.Parent then return end
            if noticeTween then noticeTween:Cancel() end
            if duration>0 then noticeTween=TweenService:Create(toast,TweenInfo.new(duration),{GroupTransparency=1});noticeTween:Play() else toast.GroupTransparency=1 end
            task.delay(duration,function()
                if notice==toast then notice=nil;noticeTween=nil end
                if toast.Parent then toast:Destroy() end
            end)
        end)
    end
    -- Monochrome Pro presentation controls, isolated from all feature state.
    local activeTheme="Dark"
    local function record(key,value)
        for i=#recent,1,-1 do if recent[i].key==key then table.remove(recent,i) end end
        table.insert(recent,1,{key=key,value=tostring(value)})
        if #recent>12 then table.remove(recent) end
    end
    local function applyTheme()
        if activeTheme==prefs.theme then return end
        -- Cancel in-flight cosmetic tweens before remapping the palette.
        for _,bucket in pairs(activeUITweens) do for _,t in pairs(bucket) do t:Cancel() end end
        table.clear(activeUITweens)
        local slots={"black","sidebar","row","button","border","text","muted","white"}
        local rgb=prefs.theme=="AMOLED" and {0,4,9,19,37,247,163,255}
            or prefs.theme=="Glass" and {25,30,36,48,67,248,180,255} or {16,20,26,34,49,245,165,255}
        local previous,new={},{}
        for i,key in ipairs(slots) do previous[key]=C[key];new[key]=Color3.fromRGB(rgb[i],rgb[i],rgb[i]) end
        for _,item in ipairs(screen:GetDescendants()) do
            for _,prop in ipairs({"BackgroundColor3","TextColor3","Color","ScrollBarImageColor3","PlaceholderColor3"}) do
                if not (prop=="BackgroundColor3" and fixedColors[item]) then
                    local ok,value=pcall(function() return item[prop] end)
                    if ok then for _,key in ipairs(slots) do if value==previous[key] then pcall(function() item[prop]=new[key] end);break end end end
                end
            end
        end
        for _,key in ipairs(slots) do C[key]=new[key] end
        root.BackgroundTransparency=prefs.theme=="Glass" and .18 or 0
        header.BackgroundTransparency=prefs.theme=="Glass" and .26 or 0
        sidebar.BackgroundTransparency=prefs.theme=="Glass" and .24 or 0
        content.BackgroundTransparency=prefs.theme=="Glass" and .58 or 0
        activeTheme=prefs.theme
        for _,paint in ipairs(repainters) do paint() end
        if window.SelectedTab then window:SelectTab(window.SelectedTab) end
    end
    function window:BuildAppearance(tab)
        local section=tab:AddSection("MONOCHROME PRO")
        local info=section:AddParagraph({Title="Appearance",Content=""})
        local sample=create("Frame",section.Container,{Size=UDim2.new(1,0,0,56),BackgroundColor3=C.row,BorderSizePixel=0,LayoutOrder=nextRowOrder(section.Container)})
        round(sample,8);stroke(sample)
        local swatches={}
        for i,key in ipairs({"black","sidebar","row","white"}) do
            local chip=create("Frame",sample,{Position=UDim2.new((i-1)/4,6,0,6),Size=UDim2.new(.25,-12,1,-12),BorderSizePixel=0,BackgroundColor3=C[key]})
            round(chip,5);fixedColors[chip]=true;swatches[key]=chip
        end
        local history=tab:AddParagraph({Title="Recently Changed",Content="No appearance changes in this session."})
        local widthControl,heightControl
        local updating=false
        local lastCompact=nil
        function window:RecordResize() record("window",string.format("%d × %d",math.floor(prefs.width+.5),math.floor(prefs.height+.5))) end
        function window:RefreshAppearance()
            applyTheme()
            bounds.MaxSize=Vector2.new(prefs.width,prefs.height)
            if lastCompact~=prefs.compact then
            for frame,m in pairs(rowMetrics) do
                m.constraint.MinSize=Vector2.new(0,prefs.compact and 42 or 54)
                m.layout.Padding=UDim.new(0,prefs.compact and 5 or 8)
                if m.padding then for _,key in ipairs({"PaddingTop","PaddingBottom","PaddingLeft","PaddingRight"}) do m.padding[key]=UDim.new(0,prefs.compact and 7 or 10) end end
                if m.rail then m.rail.Size=UDim2.new(1,0,0,prefs.compact and 25 or 31) end
            end
            lastCompact=prefs.compact
            end
            for key,chip in pairs(swatches) do chip.BackgroundColor3=C[key] end
            info:SetDesc(string.format("%s  •  %s  •  %s  •  %d × %d",prefs.theme,prefs.motion,prefs.compact and "Compact" or "Comfortable",math.floor(prefs.width+.5),math.floor(prefs.height+.5)))
            local lines={}
            for _,entry in ipairs(recent) do lines[#lines+1]=entry.key.."  ·  "..entry.value end
            history:SetDesc(#lines>0 and table.concat(lines,"\n") or "No appearance changes in this session.")
            if not updating then
                updating=true
                if widthControl and widthControl.Value~=math.floor(prefs.width+.5) then widthControl:SetValue(prefs.width) end
                if heightControl and heightControl.Value~=math.floor(prefs.height+.5) then heightControl:SetValue(prefs.height) end
                updating=false
            end
        end
        local function change(key,value)
            if prefs[key]~=value then prefs[key]=value;record(key,value);saveAppearance() end
            window:RefreshAppearance()
        end
        for _,name in ipairs({"Dark","AMOLED","Glass"}) do
            local theme=name
            section:AddButton({Title=theme,Description=theme=="Glass" and "Translucent panels. Does not blur the game." or "Apply the monochrome theme.",ButtonText="APPLY",Callback=function() change("theme",theme) end})
        end
        for _,name in ipairs({"Premium","Balanced","Performance"}) do
            local mode=name
            section:AddButton({Title=mode,Description=mode=="Premium" and "Spring, ripple and subtle parallax." or mode=="Balanced" and "Short, subtle transitions." or "Disable decorative motion.",ButtonText="APPLY",Callback=function()
                change("motion",mode)
                if mode=="Performance" then
                    for _,bucket in pairs(activeUITweens) do for _,t in pairs(bucket) do t:Cancel() end end
                    table.clear(activeUITweens)
                    for _,paint in ipairs(repainters) do paint() end
                    for _,entry in ipairs(window.Tabs) do entry.Container.Position=UDim2.fromOffset(0,0);entry.Nav.BackgroundTransparency=0 end
                end
                brand.Position=UDim2.fromOffset(16,7)
            end})
        end
        section:AddButton({Title="Compact Mode",Description="Toggle reduced control spacing.",ButtonText="TOGGLE",Callback=function() change("compact",not prefs.compact) end})
        widthControl=section:AddSlider("AppearanceWidth",{Title="Window Width",Description="Or drag the lower-right corner.",Default=prefs.width,Min=420,Max=1280,Rounding=0,Callback=function(v) if not updating then change("width",v) end end})
        heightControl=section:AddSlider("AppearanceHeight",{Title="Window Height",Description="Or drag the lower-right corner.",Default=prefs.height,Min=360,Max=900,Rounding=0,Callback=function(v) if not updating then change("height",v) end end})
        for _,item in ipairs({{"theme","Dark"},{"motion","Balanced"},{"compact",false},{"width",880},{"height",600}}) do
            local key,value=item[1],item[2]
            section:AddButton({Title="Reset "..key,Description="Restore this appearance setting only.",ButtonText="RESET",Callback=function() change(key,value) end})
        end
        section:AddButton({Title="Reset Window",Description="Restore the default size and center position.",ButtonText="RESET",Callback=function()
            prefs.width=880;prefs.height=600;record("window","880 × 600");saveAppearance();window:RefreshAppearance();window:ResetPosition()
        end})
        section:AddButton({Title="Clear Recently Changed",Description="Clears only the appearance history.",ButtonText="CLEAR",Callback=function() table.clear(recent);window:RefreshAppearance() end})
        section:AddParagraph({Title="Preference storage",Content=appearanceDisk and "Saved independently to the local appearance file." or "Retained for this client session."})
        window:RefreshAppearance()
    end
    function ui:Destroy()
        drag=nil;windowDrag=nil;resizeDrag=nil
        if noticeTween then noticeTween:Cancel();noticeTween=nil end
        for _,bucket in pairs(activeUITweens) do for _,tween in pairs(bucket) do pcall(function() tween:Cancel() end) end end
        table.clear(activeUITweens);table.clear(rowOrder);table.clear(searchRows);table.clear(repainters);table.clear(rowMetrics);screen:Destroy()
    end
    return ui,window
end)()
local Tabs={
    Main=Window:AddTab({Title="Dashboard",Icon="layout-dashboard",Group="OVERVIEW"}),
    Players=Window:AddTab({Title="Player ESP",Icon="users",Group="ESP"}),
    Objects=Window:AddTab({Title="Object ESP",Icon="scan"}),
    ESPSettings=Window:AddTab({Title="ESP Settings",Icon="sliders-horizontal"}),
    Generator=Window:AddTab({Title="Generator",Icon="zap",Group="GAMEPLAY"}),
    Survivor=Window:AddTab({Title="Survivor",Icon="shield"}),
    Killer=Window:AddTab({Title="Killer",Icon="skull"}),
    Movement=Window:AddTab({Title="Movement",Icon="footprints"}),
    Vault=Window:AddTab({Title="Fast Vault",Icon="door-open"}),
    Moonwalk=Window:AddTab({Title="Moonwalk",Icon="move"}),
    Visual=Window:AddTab({Title="Visual",Icon="eye",Group="APPEARANCE"}),
    Camera=Window:AddTab({Title="Camera",Icon="camera"}),
    Crosshair=Window:AddTab({Title="Crosshair",Icon="crosshair"}),
    Keybinds=Window:AddTab({Title="Keybinds",Icon="keyboard",Group="SYSTEM"}),
    Settings=Window:AddTab({Title="Settings",Icon="settings"}),
    Appearance=Window:AddTab({Title="Appearance",Icon="palette"}),
    Diagnostics=Window:AddTab({Title="Diagnostics",Icon="activity"})
}
Window:BuildAppearance(Tabs.Appearance)
local Options=Native.Options
local controls={}
local toggles={}
local toggleTitles={}
local toggleOrder={}
local toggleStateKeys={}
local function registerToggle(tab:any,id:string,title:string,description:string,
    stateKey:string,onValue:((boolean)->())?)
    local obj=tab:AddToggle(id,{
        Title=title,Description=description,
        Default=state[stateKey]==true,
        Callback=function(value)
            state[stateKey]=value
            if onValue then onValue(value) end
        end
    })
    toggles[id]=obj
    toggleTitles[id]=title
    toggleStateKeys[id]=stateKey
    toggleOrder[#toggleOrder+1]=id
    return obj
end
local function registerColor(tab:any,id:string,label:string,colorKey:string)
    local colorPicker=tab:AddColorpicker(id,{
        Title=label,
        Description="Outline / Fill color for this ESP category",
        Default=espColors[colorKey],
        Callback=function(color)
            if typeof(color)=="Color3" then
                espColors[colorKey]=color
            end
        end
    })
    controls[id]=colorPicker
    return colorPicker
end
local function registerSlider(tab:any,id:string,label:string,description:string,
    init:number,minimum:number,maximum:number,rounding:number,onValue:(number)->())
    local item=tab:AddSlider(id,{
        Title=label,Description=description,
        Default=init,Min=minimum,Max=maximum,Rounding=rounding,
        Callback=onValue
    })
    controls[id]=item
    return item
end

local lightingOriginal={
    Brightness=Lighting.Brightness,ClockTime=Lighting.ClockTime,
    Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,
    FogEnd=Lighting.FogEnd,FogStart=Lighting.FogStart,
    GlobalShadows=Lighting.GlobalShadows
}
local atmosphereOriginal=setmetatable({}, {__mode="k"})
local function updateLighting()
    local intensity=state.fullbright and math.clamp(state.lightIntensity/100,0,1) or 0
    Lighting.Brightness=lightingOriginal.Brightness+(3-lightingOriginal.Brightness)*intensity
    Lighting.ClockTime=lightingOriginal.ClockTime+(14-lightingOriginal.ClockTime)*intensity
    Lighting.Ambient=lightingOriginal.Ambient:Lerp(Color3.fromRGB(235,235,235),intensity)
    Lighting.OutdoorAmbient=lightingOriginal.OutdoorAmbient:Lerp(Color3.fromRGB(235,235,235),intensity)
    if state.fullbright and intensity>0 then
        Lighting.GlobalShadows=false
    else
        Lighting.GlobalShadows=lightingOriginal.GlobalShadows
    end
    Lighting.FogEnd=state.noFog and 100000 or lightingOriginal.FogEnd
    Lighting.FogStart=state.noFog and 0 or lightingOriginal.FogStart
    for _,child in ipairs(Lighting:GetChildren()) do
        if child:IsA("Atmosphere") then
            if not atmosphereOriginal[child] then
                atmosphereOriginal[child]={
                    Density=child.Density,Haze=child.Haze,Glare=child.Glare
                }
            end
            local original=atmosphereOriginal[child]
            child.Density=state.noFog and 0 or original.Density
            child.Haze=state.noFog and 0 or original.Haze
            child.Glare=state.noFog and 0 or original.Glare
        end
    end
end

local playerVisuals={}
local objectiveVisuals={}
local originalsCollision=setmetatable({}, {__mode="k"})
local function gameValue(object,name)
    if not object then return nil end
    local value=object:GetAttribute(name)
    if value~=nil then return value end
    local child=object:FindFirstChild(name)
    if child and child:IsA("ValueBase") then return child.Value end
    return nil
end
local maskNames={
    Richard="Rooster",Tony="Tiger",Brandon="Panther",Cobra="Cobra",
    Richter="Rat",Rabbit="Rabbit",Alex="Chainsaw"
}
local function maskLabel(other)
    local raw=gameValue(other,"Mask") or gameValue(other.Character,"Mask")
    if raw==nil then return nil end
    for k,v in pairs(maskNames) do
        if tostring(raw):lower()==k:lower() then return v end
    end
    return tostring(raw)
end
local function roleOf(other)
    local character=other.Character
    -- Prefer explicit replicated state over guesses from names or cosmetics.
    if gameValue(other,"IsKiller")==true
        or gameValue(character,"IsKiller")==true then
        return "Killer",espColors.Killer
    end
    if gameValue(other,"IsSurvivor")==true
        or gameValue(character,"IsSurvivor")==true then
        return "Survivor",espColors.Survivor
    end
    local fields={
        tostring(other.Team and other.Team.Name or ""),
        tostring(gameValue(other,"Role") or ""),
        tostring(gameValue(other,"role") or ""),
        tostring(gameValue(other,"TeamRole") or ""),
        tostring(gameValue(character,"Role") or ""),
        tostring(gameValue(character,"TeamRole") or "")
    }
    for _,value in ipairs(fields) do
        local field=value:lower()
        if field=="killer" or field=="killers"
            or field=="hunter" or field=="hunters" then
            return "Killer",espColors.Killer
        elseif field=="survivor" or field=="survivors"
            or field=="innocent" or field=="innocents" then
            return "Survivor",espColors.Survivor
        end
    end
    return "Unknown",espColors.Unknown
end

local roleCache={}
local abilityCache={}
local abilityNotifyCooldown=7
local function monitorPlayerRole(other,now)
    local role=roleOf(other)
    local previous=roleCache[other]
    if previous and previous.role~=role then
        state.roleTransitions+=1
        state.lastRoleTransition=other.DisplayName..": "
            ..previous.role.." → "..role
    end
    roleCache[other]={role=role,char=other.Character,updated=now}
    return role
end
local function booleanAbilitySignal(other)
    local char=other.Character
    for _,key in ipairs({
        "IsUsingAbility","UsingAbility","AbilityActive","AbilityInUse"
    }) do
        local raw=gameValue(char,key)
        if raw==nil then raw=gameValue(other,key) end
        if type(raw)=="boolean" then
            return raw,key
        end
    end
    local phase=gameValue(char,"AbilityState")
        or gameValue(other,"AbilityState")
    if type(phase)=="string" then
        local lower=phase:lower()
        local active=lower=="using" or lower=="active"
            or lower=="casting" or lower=="triggered"
        return active,"AbilityState: "..phase
    end
    return nil,nil
end
local function monitorKillerAbility(other,role,now)
    if role~="Killer" or not other.Character then
        abilityCache[other]=nil
        return
    end
    local value,signalName=booleanAbilitySignal(other)
    local prev=abilityCache[other]
    if value==nil then
        -- No replicated signal: do not invent ability activations.
        if not prev then abilityCache[other]={value=nil,lastAt=-1e9} end
        return
    end
    state.abilitySignalsObserved+=1
    if prev and prev.value==false and value==true
        and now-(prev.lastAt or -1e9)>=abilityNotifyCooldown then
        state.abilityLast=other.DisplayName.." activated ability ("
            ..tostring(signalName)..")"
        state.abilityNotificationCount+=1
        if state.abilityNotify then
            pcall(function()
                Native:Notify({
                    Title="Killer Ability",
                    Content=state.abilityLast,
                    Duration=4
                })
            end)
        end
        prev.lastAt=now
    end
    abilityCache[other]={
        value=value,signal=signalName,
        lastAt=prev and prev.lastAt or -1e9
    }
end

local function removePlayerVisual(other)
    local v=playerVisuals[other]
    if not v then return end
    if v.highlight then v.highlight:Destroy() end
    if v.billboard then v.billboard:Destroy() end
    if v.pointer then v.pointer:Destroy() end
    playerVisuals[other]=nil
end
local function ensurePlayerVisual(other)
    if other==player then removePlayerVisual(other);return end
    local isNPC=other:IsA("Model")
    if isNPC then
        if not state.npcESP or not other:IsDescendantOf(Workspace)
            or Players:GetPlayerFromCharacter(other)
            or not (other:FindFirstChildOfClass("Humanoid") or other:FindFirstChildOfClass("AnimationController")) then
            removePlayerVisual(other);return
        end
    elseif not state.playerESP then
        removePlayerVisual(other);return
    end
    local character=isNPC and other or other.Character
    local head=character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
        or character.PrimaryPart or character:FindFirstChildWhichIsA("BasePart",true))
    if not head or not head:IsA("BasePart") then
        removePlayerVisual(other);return
    end
    local role,color="NPC",espColors.Unknown
    if not isNPC then
        role,color=roleOf(other)
        if role=="Unknown" then color=espColors.Unassigned end
    end
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local targetRoot=character:FindFirstChild("HumanoidRootPart") or head
    local distance=(root and root:IsA("BasePart") and targetRoot:IsA("BasePart"))
        and math.floor((root.Position-targetRoot.Position).Magnitude) or nil
    if distance and distance>state.espDistance then
        removePlayerVisual(other)
        return
    end
    local existing=playerVisuals[other]
    if existing and existing.character~=character then
        removePlayerVisual(other)
        existing=nil
    end
    if not existing then
        local billboard=create("BillboardGui",playerGui,{
            Name="VelionVDPlayerTag",Adornee=head,
            AlwaysOnTop=not isNPC,Size=UDim2.fromOffset(180,52),
            StudsOffsetWorldSpace=Vector3.new(0,2.5,0),
            MaxDistance=650
        })
        local textLabel=label(billboard,"",0,0,180,52,10)
        textLabel.Font=Enum.Font.GothamBold
        textLabel.TextXAlignment=Enum.TextXAlignment.Center
        textLabel.TextStrokeTransparency=.25
        local pointer=label(gui,"",0,0,185,43,10,espColors.Killer)
        pointer.Font=Enum.Font.GothamBold
        pointer.TextXAlignment=Enum.TextXAlignment.Center
        pointer.TextStrokeTransparency=.2
        pointer.Visible=false
        existing={character=character,highlight=nil,
            billboard=billboard,text=textLabel,pointer=pointer}
        playerVisuals[other]=existing
    end
    local isHooked=gameValue(character,"IsHooked")==true
        or gameValue(other,"IsHooked")==true
    local isKnocked=gameValue(character,"Knocked")==true
        or gameValue(other,"Knocked")==true
    local isChased=gameValue(character,"IsChased")==true
        or gameValue(other,"IsChased")==true
    if isHooked and state.hookedStatus then color=espColors.Hooked
    elseif isKnocked and state.knockedStatus then color=espColors.Knocked
    elseif isChased and state.chaseStatus then color=espColors.Chased end
    local selectedKiller=gameValue(other,"SelectedKiller")
    local nick=(role=="Killer" and selectedKiller)
        and tostring(selectedKiller) or (isNPC and other.Name or other.DisplayName)
    local mask=(state.playerMask and role=="Killer") and maskLabel(other) or nil
    local status=(isHooked and state.hookedStatus and "HOOKED")
        or (isKnocked and state.knockedStatus and "KNOCKED")
        or (isChased and state.chaseStatus and "CHASED") or nil
    local heldItem=nil
    if state.survivorItemsESP and role=="Survivor" then
        local item=character:FindFirstChildWhichIsA("Tool")
        if item then heldItem=item.Name end
    end
    if state.playerESP or (isNPC and state.npcESP) then
        if not existing.highlight then
            existing.highlight=create("Highlight",Workspace,{
                Name="VelionVDPlayerOutline",Adornee=character,
                DepthMode=isNPC and Enum.HighlightDepthMode.Occluded
                    or Enum.HighlightDepthMode.AlwaysOnTop,
                FillTransparency=.82,OutlineTransparency=0
            })
        end
        highlightStyle(existing.highlight,color)
    elseif existing.highlight then
        existing.highlight:Destroy()
        existing.highlight=nil
    end
    if existing.billboard.Adornee~=head then existing.billboard.Adornee=head end
    existing.billboard.MaxDistance=state.espDistance
    existing.billboard.Enabled=true
    existing.text.TextColor3=color
    existing.text.Text=nick
        ..(state.playerDistance and distance and
            ("\n"..distance.." studs") or "")
        ..(mask and ("\nMask: "..mask) or "")
        ..(status and ("\n"..status) or "")
        ..(heldItem and ("\nHeld item: "..heldItem) or "")
    local cam=Workspace.CurrentCamera
    if not cam or not state.offscreenESP or
        (not (isChased and state.chaseStatus) and role~="Killer")
        or not targetRoot then
        existing.pointer.Visible=false
    else
        local pos,onScreen=cam:WorldToViewportPoint(targetRoot.Position)
        existing.pointer.Visible=not onScreen
        if not onScreen then
            local viewport=cam.ViewportSize
            local center=Vector2.new(viewport.X/2,viewport.Y/2)
            local direction=Vector2.new(pos.X,pos.Y)-center
            if pos.Z<0 then direction=-direction end
            if direction.Magnitude<.01 then direction=Vector2.new(1,0) end
            local maxScale=math.min((center.X-100)/math.max(math.abs(direction.X),1),
                (center.Y-60)/math.max(math.abs(direction.Y),1))
            local point=center+direction*math.clamp(maxScale,0,1)
            existing.pointer.Position=UDim2.fromOffset(point.X-92,point.Y-21)
            existing.pointer.Text=nick
                ..(distance and ("\n"..distance.." studs") or "")
            existing.pointer.TextColor3=color
        end
    end
end

-- Untagged rig discovery is available in Studio for local developer testing.
-- Published experiences use explicit developer tags.
local npcDebug=(function()
    local cached: {[Model]: boolean}={}
    local lastScan=-math.huge
    local collection=game:GetService("CollectionService")
    local function valid(model: Instance): boolean
        if not model:IsA("Model") or not model:IsDescendantOf(Workspace) then return false end
        if Players:GetPlayerFromCharacter(model) then return false end
        if not (model:FindFirstChildOfClass("Humanoid") or model:FindFirstChildOfClass("AnimationController")) then return false end
        local node: Instance?=model
        while node and node~=Workspace do
            local name=node.Name:lower()
            if name:find("preview",1,true) or name:find("fakecharacter",1,true) or name:find("lobby",1,true) then return false end
            node=node.Parent
        end
        return true
    end
    local function collect(now: number)
        if now-lastScan>=1.5 then
            lastScan=now
            table.clear(cached)
            for _,model in ipairs(collection:GetTagged("VelionDebugNPC")) do
                if valid(model) then cached[model]=true end
            end
            if RunService:IsStudio() then
                for _,node in ipairs(Workspace:GetDescendants()) do
                    if node:IsA("Humanoid") or node:IsA("AnimationController") then
                        local model=node.Parent
                        if model and valid(model) then cached[model]=true end
                    end
                end
            end
        end
        for model in pairs(cached) do if not valid(model) then cached[model]=nil end end
        return cached
    end
    return {collect=collect,reset=function() table.clear(cached);lastScan=-math.huge end}
end)()

-- WORLD ESP V2: map-only discovery, lazy rendering and strict visibility caps.
-- High-instance-count lobby objects, cosmetic preview models and fake
-- characters are deliberately excluded by the Workspace.Map scope.
-- V4.2 World ESP: two verified Workspace scopes (Map + Interactables).
-- No full Workspace scans, preview-model targeting or arbitrary 90-object cap.
local objectiveKinds={
    {name="Generator",key="generator",priority=145},
    {name="ExitGate",key="gate",priority=115},
    {name="Gate",key="gate",priority=115},
    {name="Hook",key="hook",priority=80},
    {name="Palletwrong",key="pallet",priority=55},
    {name="Pallet",key="pallet",priority=55},
    {name="Window",key="window",priority=18},
    {name="Medkit",key="item",priority=65},
    {name="Bandage",key="item",priority=65},
    {name="Flashlight",key="item",priority=65},
    {name="Battery",key="item",priority=65},
    {name="Item",key="item",priority=65},
    {name="Pickup",key="item",priority=65},
}
local currentMap: Instance?=nil
local activeInteractables: Instance?=nil
local sourceConnections: {RBXScriptConnection}={}
local scanGeneration=0
local lastObjectiveRefresh=0
local cachedNameKinds={}
for _,kind in ipairs(objectiveKinds) do
    cachedNameKinds[kind.name:lower()]=kind
end
local itemKind={name="ITEM",key="item",priority=65}
local repairKind=cachedNameKinds.generator
local windowKind=cachedNameKinds.window

local function objectiveEnabled(key: string): boolean
    if key=="generator" then return state.generatorESP end
    if key=="pallet" then return state.palletESP end
    if key=="window" then return state.windowESP end
    if key=="hook" then return state.hookESP end
    if key=="gate" then return state.gateESP end
    if key=="item" then return state.worldItemsESP end
    return false
end
local function objectiveNameEnabled(key: string): boolean
    if key=="generator" then return state.generatorNameESP end
    if key=="pallet" then return state.palletNameESP end
    if key=="window" then return state.windowNameESP end
    if key=="hook" then return state.hookNameESP end
    if key=="gate" then return state.gateNameESP end
    if key=="item" then return state.itemNameESP end
    return false
end
local function inScope(item: Instance): boolean
    local root: Instance?=nil
    if currentMap and item:IsDescendantOf(currentMap) then
        root=currentMap
    elseif activeInteractables and item:IsDescendantOf(activeInteractables) then
        root=activeInteractables
    end
    if not root then return false end
    local node=item
    while node and node~=root do
        local lower=node.Name:lower()
        if lower:find("lobby",1,true)
            or lower:find("preview",1,true)
            or lower:find("fakecharacter",1,true) then
            return false
        end
        node=node.Parent
    end
    return true
end
local function classifyNamed(item: Instance)
    if not item:IsA("Model") and not item:IsA("BasePart")
        and not item:IsA("Tool") then return nil end
    if item:IsA("Tool") then return itemKind end
    local canonical=item.Name:lower():gsub("[%s_%-]","")
    for _,kind in ipairs(objectiveKinds) do
        local target=kind.name:lower()
        if canonical==target or canonical:match("^"..target.."%d+$") then
            return kind
        end
    end
    return nil
end
local function promptKind(item: Instance)
    if not item:IsA("ProximityPrompt") then return nil end
    local action=item.ActionText:lower()
    if action:find("repair",1,true) then return repairKind end
    if action:find("vault",1,true) then return windowKind end
    if action:find("pick up",1,true) or action:find("pickup",1,true)
        or action:find("collect",1,true) or action=="take" then
        return itemKind
    end
    return nil
end
local function getObjective(item: Instance)
    if not inScope(item) then return nil,nil,nil end
    local kind=classifyNamed(item)
    local original=item
    if item:IsA("ProximityPrompt") then
        kind=promptKind(item)
        if not kind then return nil,nil,nil end
        -- Follow the nearest physical owner. Generic House/Room models
        -- must not absorb multiple prompts into giant ESP markers.
        local cursor=item.Parent
        local nearestPart: BasePart?=nil
        local namedModel: Model?=nil
        local toolOwner: Tool?=nil
        while cursor and cursor~=currentMap
            and cursor~=activeInteractables do
            if cursor:IsA("BasePart") and not nearestPart then
                nearestPart=cursor
            elseif cursor:IsA("Tool") and not toolOwner then
                toolOwner=cursor
            elseif cursor:IsA("Model") and not namedModel then
                local match=classifyNamed(cursor)
                if match and match.key==kind.key then namedModel=cursor end
            end
            cursor=cursor.Parent
        end
        if namedModel then
            item=namedModel
        elseif toolOwner and kind.key=="item" then
            item=toolOwner
        elseif nearestPart then
            item=nearestPart
        else
            return nil,nil,nil
        end
    end
    if not kind then return nil,nil,nil end
    -- Model gets one marker even when its nested part shares the same name.
    if original:IsA("BasePart") then
        local parent=original.Parent
        if parent and parent:IsA("Model") and classifyNamed(parent)
            and inScope(parent) then
            return nil,nil,nil
        end
    end
    local part: BasePart?=nil
    if item:IsA("BasePart") then
        part=item
    elseif item:IsA("Model") then
        part=item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart",true)
    elseif item:IsA("Tool") then
        part=item:FindFirstChild("Handle")
        if not part or not part:IsA("BasePart") then
            part=item:FindFirstChildWhichIsA("BasePart")
        end
    end
    if not part then return nil,nil,nil end
    return item,part,kind
end

local function destroyObjectiveNodes(record)
    if record.gui then record.gui:Destroy();record.gui=nil end
    if record.highlight then record.highlight:Destroy();record.highlight=nil end
    record.text=nil
end
local function removeObjectiveRecord(obj: Instance)
    local rec=objectiveVisuals[obj]
    if not rec then return end
    destroyObjectiveNodes(rec)
    objectiveVisuals[obj]=nil
    state.identifiedObjectives=math.max(0,state.identifiedObjectives-1)
    if rec.kind.key=="item" then
        state.worldItemsFound=math.max(0,state.worldItemsFound-1)
    end
end
local function clearObjectives()
    for obj in pairs(objectiveVisuals) do removeObjectiveRecord(obj) end
    state.identifiedObjectives=0
    state.visibleLabels=0
    state.visibleHighlights=0
    state.worldItemsFound=0
end
local function considerObjective(candidate: Instance)
    if not state.alive or not candidate.Parent then return end
    local obj,part,kind=getObjective(candidate)
    if not obj or not part or not kind then return end
    if objectiveVisuals[obj] then return end
    state.objectiveOrder+=1
    objectiveVisuals[obj]={
        obj=obj,part=part,kind=kind,gui=nil,order=state.objectiveOrder,
        highlight=nil,text=nil,lastVisible=0,
        progressRef=nil,progressMaxRef=nil
    }
    state.identifiedObjectives+=1
    if kind.key=="item" then state.worldItemsFound+=1 end
end
local function makeObjectiveNodes(rec,showLabel,showOutline)
    if showLabel and not rec.gui then
        local board=create("BillboardGui",playerGui,{
            Name="VelionVDObjective",Adornee=rec.part,
            Size=UDim2.fromOffset(140,24),AlwaysOnTop=true,
            Enabled=false,MaxDistance=state.espDistance,
            StudsOffsetWorldSpace=Vector3.new(0,3,0)
        })
        local tag=label(board,rec.kind.name:upper(),
            0,0,140,24,10,categoryColor(rec.kind.key))
        tag.Font=Enum.Font.GothamBold
        tag.TextXAlignment=Enum.TextXAlignment.Center
        tag.TextStrokeTransparency=.25
        rec.gui=board
        rec.text=tag
    end
    if showOutline and not rec.highlight then
        rec.highlight=create("Highlight",Workspace,{
            Name="VelionVDObjectiveOutline",Adornee=rec.obj,
            Enabled=false,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,
            FillTransparency=1,OutlineTransparency=0,
            FillColor=categoryColor(rec.kind.key),
            OutlineColor=categoryColor(rec.kind.key)
        })
    end
end

local function asNumber(target: Instance?,field: string): number?
    if not target then return nil end
    local raw=gameValue(target,field)
    if type(raw)=="number" then return raw end
    return nil
end
-- Only sample plausible progress fields, not arbitrary "Progress" GUI text.
-- A missing maximum for 0 < x < 1 is intentionally not guessed as percent.
local function generatorProgress(rec): string
    local obj=rec.obj
    local part=rec.part
    local progress=asNumber(obj,"RepairProgress")
        or asNumber(obj,"Progress")
        or asNumber(part,"RepairProgress")
        or asNumber(part,"Progress")
    local maxValue=asNumber(obj,"MaxRepairProgress")
        or asNumber(obj,"MaxProgress")
        or asNumber(part,"MaxRepairProgress")
        or asNumber(part,"MaxProgress")
    if progress==nil and obj:IsA("Model") then
        if not rec.progressRef or not rec.progressRef.Parent then
            rec.progressRef=obj:FindFirstChild("RepairProgress",true)
                or obj:FindFirstChild("Progress",true)
        end
        local node=rec.progressRef
        if node and node:IsA("ValueBase") and type(node.Value)=="number" then
            progress=node.Value
        end
    end
    if not maxValue and obj:IsA("Model") then
        if not rec.progressMaxRef or not rec.progressMaxRef.Parent then
            rec.progressMaxRef=obj:FindFirstChild("MaxRepairProgress",true)
                or obj:FindFirstChild("MaxProgress",true)
        end
        local node=rec.progressMaxRef
        if node and node:IsA("ValueBase") and type(node.Value)=="number" then
            maxValue=node.Value
        end
    end
    if type(progress)~="number" then
        state.progressUnknown+=1
        return "GEN • progress unavailable"
    end
    local value: number?=nil
    if maxValue and maxValue>0 and state.progressScale~="Raw" then
        value=progress/maxValue*100
    elseif state.progressScale=="Fraction" then
        value=progress*100
    elseif state.progressScale=="Percent" then
        value=progress
    elseif state.progressScale=="Auto" then
        if progress==0 or (progress>=1 and progress<=100) then
            value=progress
        end
    end
    if value then
        return string.format("GEN %.0f%%",math.clamp(value,0,100))
    end
    state.progressUnknown+=1
    return string.format("GEN %.2f (raw)",progress)
end

local function refreshObjectiveVisibility()
    local now=os.clock()
    if now-lastObjectiveRefresh<.25 then return end
    lastObjectiveRefresh=now
    local root=player.Character and
        player.Character:FindFirstChild("HumanoidRootPart")
    local candidates={}
    local cacheCount=0
    for obj,rec in pairs(objectiveVisuals) do
        if not obj.Parent or not inScope(obj) then
            removeObjectiveRecord(obj)
        else
            -- Streaming may replace a model's original anchor.
            if not rec.part.Parent or not rec.part:IsDescendantOf(Workspace) then
                local _,replacement=getObjective(obj)
                if replacement then
                    rec.part=replacement
                    if rec.gui then rec.gui.Adornee=replacement end
                else
                    removeObjectiveRecord(obj)
                    continue
                end
            end
            cacheCount+=1
            if state.objectiveESP and objectiveEnabled(rec.kind.key)
                and root and root:IsA("BasePart") then
                local d=(root.Position-rec.part.Position).Magnitude
                if d<=state.espDistance then
                    candidates[#candidates+1]={
                        rec=rec,priority=d-rec.kind.priority
                    }
                end
            end
        end
    end
    -- Camera rotation does not change which records occupy the budget.
    -- Native BillboardGui and Highlight rendering handles the camera frustum.
    table.sort(candidates,function(a,b)
        if a.priority==b.priority then return a.rec.order<b.rec.order end
        return a.priority<b.priority
    end)
    local selectedLabels,selectedHighlights={},{}
    local labels,highlights=0,0
    local playerHighlights=0
    for _,data in pairs(playerVisuals) do
        if data.highlight then playerHighlights+=1 end
    end
    local safeHighlightLimit=math.min(state.maxWorldHighlights,
        math.max(0,28-playerHighlights))
    state.highlightBudgetAvailable=safeHighlightLimit
    state.progressUnknown=0
    for _,entry in ipairs(candidates) do
        local rec=entry.rec
        if state.objectLabels and objectiveNameEnabled(rec.kind.key) and labels<state.maxWorldLabels then
            selectedLabels[rec]=true
            labels+=1
        end
        if state.objectHighlight and highlights<safeHighlightLimit then
            selectedHighlights[rec]=true
            highlights+=1
        end
    end
    -- Release unselected slots before creating replacements.
    -- Disabled Highlight instances still reserve engine slots.
    for _,rec in pairs(objectiveVisuals) do
        if rec.highlight and not selectedHighlights[rec] then
            rec.highlight:Destroy()
            rec.highlight=nil
        end
        if rec.gui and not selectedLabels[rec] and rec.gui.Enabled then
            rec.gui.Enabled=false
        end
    end
    for _,entry in ipairs(candidates) do
        local rec=entry.rec
        local showLabel=selectedLabels[rec]==true
        local showOutline=selectedHighlights[rec]==true
        if showLabel or showOutline then
            makeObjectiveNodes(rec,showLabel,showOutline)
            local color=categoryColor(rec.kind.key)
            if showLabel and rec.text then
                rec.text.TextColor3=color
                if rec.kind.key=="generator" and state.generatorProgressESP then
                    rec.text.Text=generatorProgress(rec)
                elseif rec.kind.key=="item" then
                    rec.text.Text="ITEM • "..rec.obj.Name
                else
                    rec.text.Text=rec.kind.name:upper()
                end
            end
            if rec.gui then
                rec.gui.MaxDistance=state.espDistance
                if rec.gui.Enabled~=showLabel then rec.gui.Enabled=showLabel end
            end
            if rec.highlight then
                highlightStyle(rec.highlight,color)
                if not rec.highlight.Enabled then rec.highlight.Enabled=true end
            end
            rec.lastVisible=now
        end
    end
    for _,rec in pairs(objectiveVisuals) do
        if rec.gui and not selectedLabels[rec] and now-rec.lastVisible>5 then
            rec.gui:Destroy()
            rec.gui=nil
            rec.text=nil
        end
    end
    state.scanCandidates=cacheCount
    state.visibleLabels=labels
    state.visibleHighlights=highlights
end

local function stopSourceWatchers()
    for _,c in ipairs(sourceConnections) do c:Disconnect() end
    table.clear(sourceConnections)
end
local function startObjectiveScan()
    if not state.objectiveESP then return end
    scanGeneration+=1
    local token=scanGeneration
    stopSourceWatchers()
    clearObjectives()
    currentMap=Workspace:FindFirstChild("Map")
    activeInteractables=Workspace:FindFirstChild("Interactables")
    state.scanScanned=0
    state.scanMapCount=0
    state.scanInteractableCount=0
    state.scanDurationMs=0
    lastObjectiveRefresh=0
    local sources={}
    if currentMap then sources[#sources+1]=currentMap end
    if activeInteractables and activeInteractables~=currentMap then
        sources[#sources+1]=activeInteractables
    end
    -- No round map means no active objective ESP; don't tag the lobby.
    if not currentMap then
        state.scanProgress="Waiting for Workspace.Map"
        activeInteractables=nil
        return
    end
    for _,source in ipairs(sources) do
        sourceConnections[#sourceConnections+1]=source.DescendantAdded:Connect(
            function(item) considerObjective(item) end)
        sourceConnections[#sourceConnections+1]=source.DescendantRemoving:Connect(
            function(item)
                if objectiveVisuals[item] then removeObjectiveRecord(item) end
            end)
    end
    state.scanProgress="Scanning Map + Interactables"
    task.spawn(function()
        local start=os.clock()
        for _,source in ipairs(sources) do
            local descendants=source:GetDescendants()
            state.scanScanned+=#descendants
            if source==currentMap then state.scanMapCount=#descendants
            else state.scanInteractableCount=#descendants end
            for i,node in ipairs(descendants) do
                if not state.alive or scanGeneration~=token then return end
                considerObjective(node)
                if i%120==0 then task.wait() end
            end
        end
        if not state.alive or scanGeneration~=token then return end
        state.scanDurationMs=math.floor((os.clock()-start)*1000)
        state.scanProgress="Map + Interactables ready"
    end)
end
connect(Workspace.ChildAdded,function(item)
    if item.Name=="Map" or item.Name=="Interactables" then
        task.defer(function()
            if state.alive then startObjectiveScan() end
        end)
    end
end)
connect(Workspace.ChildRemoved,function(item)
    if item==currentMap or item==activeInteractables then
        task.defer(function()
            if state.alive then startObjectiveScan() end
        end)
    end
end)


local function setNoClip(active)
    state.noClip=active
    if not active then
        for part,wasCollidable in pairs(originalsCollision) do
            if part.Parent then
                pcall(function() part.CanCollide=wasCollidable end)
            end
            originalsCollision[part]=nil
        end
    end
end
local function updateNoClip()
    if not state.noClip then return end
    local character=player.Character
    if not character then return end
    for _,item in ipairs(character:GetDescendants()) do
        if item:IsA("BasePart") then
            if originalsCollision[item]==nil then
                originalsCollision[item]=item.CanCollide
            end
            if item.CanCollide then item.CanCollide=false end
        end
    end
end
-- Pairwise local character constraints; never change map or body CanCollide.
local playerCollision=(function()
    local conn: RBXScriptConnection?=nil
    local folder: Folder?=nil
    local pairsByPart: {[BasePart]: {[BasePart]: NoCollisionConstraint}}={}
    local lastUpdate=-math.huge
    local function clear()
        if folder then folder:Destroy();folder=nil end
        table.clear(pairsByPart)
    end
    local function bodyParts(character: Model): {BasePart}
        local parts={}
        for _,part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide
                and not part:FindFirstAncestorOfClass("Tool")
                and not part:FindFirstAncestorOfClass("Accessory") then
                parts[#parts+1]=part
            end
        end
        return parts
    end
    local function refresh()
        if not state.alive or not state.noCollisionPlayer then return end
        local now=os.clock()
        if now-lastUpdate<.15 then return end
        lastUpdate=now
        local char=player.Character
        if not char or not char:IsDescendantOf(Workspace) then
            clear();state.playerCollisionStatus="WAITING | character";return
        end
        if folder and folder.Parent~=char then clear() end
        if not folder then
            folder=Instance.new("Folder")
            folder.Name="VelionPlayerCollision"
            folder.Parent=char
        end
        local localParts=bodyParts(char)
        local keep={}
        local count=0
        for _,other in ipairs(Players:GetPlayers()) do
            local target=other.Character
            if other~=player and target and target:IsDescendantOf(Workspace) then
                local targetParts=bodyParts(target)
                for _,a in ipairs(localParts) do
                    local row=pairsByPart[a]
                    if not row then row={};pairsByPart[a]=row end
                    local wanted=keep[a]
                    if not wanted then wanted={};keep[a]=wanted end
                    for _,b in ipairs(targetParts) do
                        wanted[b]=true
                        local constraint=row[b]
                        if not constraint or not constraint.Parent then
                            constraint=Instance.new("NoCollisionConstraint")
                            constraint.Part0=a
                            constraint.Part1=b
                            constraint.Parent=folder
                            row[b]=constraint
                        end
                        count+=1
                    end
                end
            end
        end
        for a,row in pairs(pairsByPart) do
            for b,constraint in pairs(row) do
                if not keep[a] or not keep[a][b] then constraint:Destroy();row[b]=nil end
            end
            if next(row)==nil then pairsByPart[a]=nil end
        end
        state.playerCollisionStatus=string.format("LOCAL | %d pairs",count)
    end
    local function setEnabled(value: boolean)
        state.noCollisionPlayer=value and state.alive
        if not state.noCollisionPlayer then
            if conn then conn:Disconnect();conn=nil end
            clear();state.playerCollisionStatus="OFF";return
        end
        lastUpdate=-math.huge
        state.playerCollisionStatus="READY"
        if not conn then
            conn=RunService.Heartbeat:Connect(function()
                local ok,err=pcall(refresh)
                if not ok then runtimeLog.record("player collision",err);state.playerCollisionStatus="ERROR | diagnostics" end
            end)
        end
    end
    return {setEnabled=setEnabled}
end)()

-- Camera comfort: native camera remains responsible for position, input and occlusion.
-- Only angular presentation and inward-clamped zoom recovery are filtered.
local cameraController=(function()
    local suffix=tostring(player.UserId)
    local lensBinding="VelionCameraLens_"..suffix
    local beforeBinding="VelionCameraBefore_"..suffix
    local afterBinding="VelionCameraComfort_"..suffix
    local lensCamera: Camera?=nil
    local filtered=state.fov
    local lastCamLook: Vector3?=nil
    local lensBound=false
    local poseBound=false
    local poseCamera: Camera?=nil
    local rawPose: CFrame?=nil
    local shownPose: CFrame?=nil
    local smoothedRotation: CFrame?=nil
    local smoothedDistance: number?=nil
    local lastFocus: Vector3?=nil
    local function alpha(dt,seconds)
        return seconds<=0 and 1 or 1-math.exp(-math.clamp(dt,0,0.25)/seconds)
    end
    local function eligible(cam)
        if not cam or cam.CameraType~=Enum.CameraType.Custom then return false end
        local character=player.Character
        local subject=cam.CameraSubject
        if not character or not subject or not subject:IsDescendantOf(character) then return false end
        local hum=character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health<=0 then return false end
        if game:GetService("VRService").VREnabled then return false end
        return true
    end
    local function restoreLens()
        if lensCamera then lensCamera.FieldOfView=70 end
        lensCamera=nil
        lastCamLook=nil
    end
    local function lensStep(dt)
        if not state.alive or game.GameId~=6739698191 then return end
        local cam=Workspace.CurrentCamera
        if not cam then return end
        if lensCamera~=cam then
            restoreLens()
            lensCamera=cam
        end
        if not state.customFov then
            filtered=filtered+(70-filtered)*math.clamp(dt*state.fovSmoothness,0,1)
            cam.FieldOfView=filtered
            lastCamLook=cam.CFrame.LookVector
            if math.abs(filtered-70)<.01 then
                cam.FieldOfView=70
                RunService:UnbindFromRenderStep(lensBinding)
                lensBound=false
                lensCamera=nil
                lastCamLook=nil
            end
            return
        end
        local look=cam.CFrame.LookVector
        local turnBonus=0
        if lastCamLook then
            local dot=math.clamp(lastCamLook:Dot(look),-1,1)
            local angleDelta=math.acos(dot)
            local turnSpeed=angleDelta/math.max(dt,.001)
            turnBonus=math.clamp(turnSpeed*.8,0,state.fovTurnBoost)
        end
        lastCamLook=look
        local targetFov=math.clamp(state.fov+turnBonus,70,120)
        filtered=filtered+(targetFov-filtered)*math.clamp(dt*state.fovSmoothness,0,1)
        cam.FieldOfView=filtered
    end
    local function restorePose()
        if poseCamera and rawPose and shownPose and poseCamera.CFrame==shownPose then
            poseCamera.CFrame=rawPose
        end
        rawPose=nil
        shownPose=nil
    end
    local function clearPose()
        restorePose()
        poseCamera=nil
        smoothedRotation=nil
        smoothedDistance=nil
        lastFocus=nil
    end
    local function beforePose()
        -- Do not feed our visual pose back into the native camera controller.
        restorePose()
    end
    local function afterPose(dt)
        local cam=Workspace.CurrentCamera
        if not state.alive or not eligible(cam) then clearPose(); return end
        if poseCamera~=cam then clearPose(); poseCamera=cam end
        local raw=cam.CFrame
        local focus=cam.Focus.Position
        local offset=raw.Position-focus
        local distance=offset.Magnitude
        local rawRotation=raw.Rotation
        if distance<2.5 or (lastFocus and (focus-lastFocus).Magnitude>12) then
            smoothedRotation=rawRotation
            smoothedDistance=distance
            lastFocus=focus
            return
        end
        lastFocus=focus
        local previousRotation=smoothedRotation or rawRotation
        local previousDistance=smoothedDistance or distance
        local rotation=rawRotation
        if state.smoothCamera then
            rotation=previousRotation:Lerp(rawRotation,alpha(dt,state.cameraTurnTime))
            local _,lag=(rotation:ToObjectSpace(rawRotation)):ToAxisAngle()
            -- Limit visual lag; rapid direction changes remain responsive.
            if math.abs(lag)>math.rad(12) then
                rotation=rawRotation:Lerp(rotation,math.rad(12)/math.abs(lag))
            end
        end
        local newDistance=distance
        if state.smoothZoom and distance>previousDistance then
            newDistance=math.min(distance,previousDistance+(distance-previousDistance)*alpha(dt,state.cameraZoomTime))
        end
        -- Occlusion or deliberate zoom-in always wins immediately.
        newDistance=math.clamp(newDistance,0,distance)
        smoothedRotation=rotation
        smoothedDistance=newDistance
        local position=focus+offset.Unit*newDistance
        rawPose=raw
        cam.CFrame=CFrame.new(position)*rotation
        shownPose=cam.CFrame
    end
    local function setEnabled(enabled: boolean)
        state.customFov=enabled
        if enabled and not lensBound and game.GameId==6739698191 then
            filtered=state.fov
            lastCamLook=nil
            RunService:BindToRenderStep(lensBinding,Enum.RenderPriority.Camera.Value+10,lensStep)
            lensBound=true
        end
    end
    local function refreshPose()
        local enabled=state.smoothCamera or state.smoothZoom
        if enabled and not poseBound then
            RunService:BindToRenderStep(beforeBinding,Enum.RenderPriority.Camera.Value-1,beforePose)
            RunService:BindToRenderStep(afterBinding,Enum.RenderPriority.Camera.Value+1,afterPose)
            poseBound=true
        elseif not enabled then
            if poseBound then
                RunService:UnbindFromRenderStep(beforeBinding)
                RunService:UnbindFromRenderStep(afterBinding)
                poseBound=false
            end
            clearPose()
        end
    end
    local function nativeFreeLookInfo()
        local ok,mode=pcall(function() return UserSettings().GameSettings.ComputerCameraMovementMode end)
        if not ok then return "Read unavailable; use Roblox Settings > Camera Mode." end
        if player.DevComputerCameraMode~=Enum.DevComputerCameraMovementMode.UserChoice
            and player.DevComputerCameraMode~=Enum.DevComputerCameraMovementMode.CameraToggle then
            return "Camera mode is controlled by this experience. No override applied."
        end
        if mode==Enum.ComputerCameraMovementMode.CameraToggle
            or player.DevComputerCameraMode==Enum.DevComputerCameraMovementMode.CameraToggle then
            return "CameraToggle selected. Click RMB once to enter or exit free-look."
        end
        return "Open Roblox Settings > Camera Mode > CameraToggle if available; click RMB once. Current: "..tostring(mode.Name)
    end
    local function shutdown()
        state.smoothCamera=false
        state.smoothZoom=false
        refreshPose()
        state.customFov=false
        if lensBound then RunService:UnbindFromRenderStep(lensBinding);lensBound=false end
        restoreLens()
    end
    local function status()
        -- Read-only diagnostics. Do not change camera ownership or eligibility.
        local cam=Workspace.CurrentCamera
        if not cam then return "No active camera. Waiting for the experience." end
        local function onOff(value) return value and "ON" or "OFF" end
        local info=string.format("Actual FOV: %.1f° | configured: %.1f° | type: %s",cam.FieldOfView,state.fov,cam.CameraType.Name)
        info=info.."\nFOV: "..onOff(state.customFov).." | rotation: "..onOff(state.smoothCamera).." | zoom: "..onOff(state.smoothZoom)
        if not state.customFov and not state.smoothCamera and not state.smoothZoom then
            return info.."\nAll camera options OFF. Native camera is unchanged."
        end
        if state.customFov and game.GameId~=6739698191 then return info.."\nFOV: unsupported GameId" end
        if (state.smoothCamera or state.smoothZoom) and not eligible(cam) then
            return info.."\nRotation/zoom smoothing unavailable for this camera type."
        end
        return info.."\nOptions requested. Runtime behavior has not been verified."
    end
    return {setEnabled=setEnabled,refreshPose=refreshPose,shutdown=shutdown,nativeFreeLookInfo=nativeFreeLookInfo,status=status}
end)()
local Features = (function()
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local VirtualUser = game:GetService("VirtualUser")

    local player = Players.LocalPlayer

    local M = {}

    local options = {
        AutoParry = false,
        AntiBlind = false,
        AntiAFK = false,
        NoFall = false,
        NoSlow = false,
        Speed = false,
        SpeedValue = 24
    }

    local connections = {}
    local active = true

    local speedBackup
    local slowBackup
    local slowWritten
    local trackedHumanoid

    local lastParry = -math.huge
    local blindConnections = {}

    local fallHumanoid=nil
    local fallBaseSpeed=nil
    local fallPeakY=nil
    local fallMinYSpeed=0
    local fallHealth=0
    local fallSprint=false
    local fallUntil=0
    local fallLandings=0
    local fallRecoveries=0
    local fallCounted=false
    local fallStatus="OFF"

    local function findRemote(...)
        local object = ReplicatedStorage:FindFirstChild("Remotes")

        for _, name in ipairs({...}) do
            if not object then return nil end
            object = object:FindFirstChild(name)
        end

        return object
    end

    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
        return connection
    end

    -- AUTO PARRY

    local function autoParry()
        if not options.AutoParry then return end

        if not player.Team or player.Team.Name ~= "Survivors" then
            return
        end

        if player:GetAttribute("EquippedItem") ~= "Parrying Dagger" then
            return
        end

        local character = player.Character
        if not character then return end

        if character:GetAttribute("Knocked")
            or character:GetAttribute("IsHooked")
            or character:GetAttribute("IsCarried") then
            return
        end

        local root = character:FindFirstChild("HumanoidRootPart")
        if not root then return end

        local killerRoot

        for _, target in ipairs(Players:GetPlayers()) do
            if target.Team and target.Team.Name == "Killer" then
                killerRoot = target.Character
                    and target.Character:FindFirstChild("HumanoidRootPart")
                break
            end
        end

        if not killerRoot then return end

        local offset = root.Position - killerRoot.Position
        local distance = offset.Magnitude

        if distance > 14 then return end

        local closing = distance > 0
            and killerRoot.AssemblyLinearVelocity:Dot(offset.Unit)
            or 0

        if distance > 6 and closing < 12 then return end
        if os.clock() - lastParry < 1 then return end

        local remote = findRemote("Items", "Parrying Dagger", "parry")

        if remote and remote:IsA("RemoteEvent") then
            lastParry = os.clock()
            remote:FireServer()
        end
    end

    -- ANTI BLIND

    local function scanBlind()
        if not options.AntiBlind then return end
        if type(getconnections) ~= "function" then return end

        local remote = findRemote("Items", "Flashlight", "GotBlinded")
        if not remote then return end

        local signal

        if remote:IsA("BindableEvent") then
            signal = remote.Event
        elseif remote:IsA("RemoteEvent") then
            signal = remote.OnClientEvent
        end

        if not signal then return end

        for _, connection in ipairs(getconnections(signal)) do
            pcall(function()
                if connection.Enabled then
                    connection:Disable()
                    blindConnections[connection] = true
                end
            end)
        end
    end

    local function restoreBlind()
        for connection in pairs(blindConnections) do
            pcall(function()
                connection:Enable()
            end)
        end

        table.clear(blindConnections)
    end

    -- ANTI AFK

    connect(player.Idled, function()
        if not active or not options.AntiAFK then return end

        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.zero)
        end)
    end)

    -- NO FALL
    -- Native local landing recovery; never suppress network events.
    local function resetFall()
        fallHumanoid=nil
        fallBaseSpeed=nil
        fallPeakY=nil
        fallMinYSpeed=0
        fallHealth=0
        fallSprint=false
        fallUntil=0
        fallCounted=false
        fallStatus=options.NoFall and "READY | local landing recovery" or "OFF"
    end
    local function updateFallRecovery()
        if not active or not options.NoFall then return end
        local char=player.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health<=0 or not root or not root:IsA("BasePart") then
            resetFall();fallStatus="WAITING | character";return
        end
        if fallHumanoid~=hum then resetFall();fallHumanoid=hum end
        local role=roleOf(player)
        if role~="Survivor" and role~="Killer" then
            resetFall();fallStatus="WAITING | active match";return
        end
        if options.Speed or options.NoSlow then
            resetFall();fallStatus="WAITING | Speed / No Slow active";return
        end
        local mode=hum:GetState()
        if root.Anchored or hum.Sit or hum.PlatformStand
            or mode==Enum.HumanoidStateType.Swimming or mode==Enum.HumanoidStateType.Climbing
            or mode==Enum.HumanoidStateType.Seated or mode==Enum.HumanoidStateType.Ragdoll
            or mode==Enum.HumanoidStateType.FallingDown
            or gameValue(char,"Knocked")==true or gameValue(char,"IsHooked")==true
            or gameValue(char,"IsCarried")==true or gameValue(char,"Vaulting")==true
            or gameValue(char,"IsVaulting")==true or gameValue(char,"Stunned")==true
            or gameValue(char,"IsStunned")==true then
            resetFall();fallStatus="WAITING | native movement restriction";return
        end
        local now=os.clock()
        local sprint=gameValue(char,"Sprinting")==true or gameValue(player,"Sprinting")==true
        local inAir=hum.FloorMaterial==Enum.Material.Air or mode==Enum.HumanoidStateType.Freefall
        if inAir then
            if not fallPeakY then
                fallPeakY=root.Position.Y
                fallMinYSpeed=0
                fallHealth=hum.Health
                fallUntil=0
                fallCounted=false
            end
            fallPeakY=math.max(fallPeakY,root.Position.Y)
            fallMinYSpeed=math.min(fallMinYSpeed,root.AssemblyLinearVelocity.Y)
            fallStatus="AIRBORNE | observing descent"
            return
        end
        if fallPeakY then
            local drop=fallPeakY-root.Position.Y
            fallPeakY=nil
            if (drop>=8 or fallMinYSpeed<=-28) and fallBaseSpeed and fallBaseSpeed>0
                and hum.Health>=fallHealth and sprint==fallSprint then
                fallLandings+=1
                fallUntil=now+.8
                fallStatus="LANDED | checking local speed"
            else
                fallUntil=0
                fallStatus="READY | normal landing"
            end
            fallMinYSpeed=0
        end
        if fallUntil>0 and now<=fallUntil then
            if fallHumanoid.Health<fallHealth or sprint~=fallSprint then
                fallUntil=0;fallStatus="WAITING | native state changed";return
            end
            local current=fallHumanoid.WalkSpeed
            if current>0 and fallBaseSpeed and current<fallBaseSpeed-.25
                and fallBaseSpeed<=30 and hum.MoveDirection.Magnitude>.1 then
                fallHumanoid.WalkSpeed=fallBaseSpeed
                if not fallCounted then fallRecoveries+=1;fallCounted=true end
                fallStatus="RECOVERED | local WalkSpeed"
            elseif current<=0 then
                fallStatus="LANDED | native movement lock"
            end
            return
        end
        fallUntil=0
        if hum.WalkSpeed>0 and hum.WalkSpeed<=30 then
            fallBaseSpeed=hum.WalkSpeed
            fallSprint=sprint
        else
            fallBaseSpeed=nil
        end
        fallStatus="READY | local landing recovery"
    end

    -- MOVEMENT

    local function getBaseSpeed(character)
        if player.Team and player.Team.Name == "Killer" then
            return tonumber(character:GetAttribute("Speed")) or 18.7
        end

        return 21
    end

    local function restoreMovement()
        if trackedHumanoid and trackedHumanoid.Parent then
            if speedBackup then
                trackedHumanoid.WalkSpeed = speedBackup
            elseif slowBackup and trackedHumanoid.WalkSpeed == slowWritten then
                trackedHumanoid.WalkSpeed = slowBackup
            end
        end

        speedBackup = nil
        slowBackup = nil
        slowWritten = nil
    end

    local function updateMovement()
        local character = player.Character
        local humanoid = character
            and character:FindFirstChildOfClass("Humanoid")

        if humanoid ~= trackedHumanoid then
            restoreMovement()
            trackedHumanoid = humanoid
        end

        if not humanoid or humanoid.Health <= 0 then return end

        -- SPEED

        if options.Speed then
            if not speedBackup then
                speedBackup = slowBackup or humanoid.WalkSpeed
                slowBackup = nil
                slowWritten = nil
            end

            humanoid.WalkSpeed = options.SpeedValue
            return
        end

        if speedBackup then
            humanoid.WalkSpeed = speedBackup
            speedBackup = nil
        end

        -- NO SLOW

        if options.NoSlow then
            local base = getBaseSpeed(character)

            if humanoid.WalkSpeed > 0 and humanoid.WalkSpeed < base then
                slowBackup = humanoid.WalkSpeed
                slowWritten = base
                humanoid.WalkSpeed = base
            end
        elseif slowBackup then
            if not character:GetAttribute("Sprinting")
                and humanoid.WalkSpeed == slowWritten then
                humanoid.WalkSpeed = slowBackup
            end

            slowBackup = nil
            slowWritten = nil
        end
    end

    -- SCHEDULER

    connect(RunService.Stepped, function()
        if active then
            updateMovement()
        end
    end)

    local parryTimer = 0
    local blindTimer = 0

    connect(RunService.Heartbeat, function(dt)
        if not active then return end
        if options.NoFall then
            local ok,err=pcall(updateFallRecovery)
            if not ok then fallStatus="ERROR | diagnostics";runtimeLog.record("No Fall",err) end
        end

        parryTimer += dt
        blindTimer += dt

        if parryTimer >= 0.05 then
            parryTimer = 0
            pcall(autoParry)
        end

        if blindTimer >= 1 then
            blindTimer = 0
            pcall(scanBlind)
        end
    end)

    -- PUBLIC API

    function M:Set(name, enabled)
        if not active then
            return false, "Module destroyed"
        end

        if type(options[name]) ~= "boolean" then
            return false, "Unknown feature"
        end

        enabled = enabled == true

        if name == "AntiBlind" and enabled then
            if type(getconnections) ~= "function" then
                return false, "Executor tidak mendukung getconnections"
            end
        end

        options[name] = enabled
        if name=="NoFall" then
            resetFall()
            fallLandings=0;fallRecoveries=0
        end

        if name == "AntiBlind" then
            if enabled then
                pcall(scanBlind)
            else
                restoreBlind()
            end
        end

        return true
    end

    function M:Get(name)
        return options[name]
    end

    function M:FallStatus()
        if not options.NoFall then return "OFF" end
        return fallStatus.." | landings: "..tostring(fallLandings).." | recoveries: "..tostring(fallRecoveries)
    end

    function M:SetSpeed(value)
        options.SpeedValue = math.clamp(tonumber(value) or 24, 16, 60)
    end

    function M:Destroy()
        if not active then return end
        active = false

        for name, value in pairs(options) do
            if type(value) == "boolean" then
                options[name] = false
            end
        end

        restoreMovement()
        restoreBlind()
        resetFall()

        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end

        table.clear(connections)
    end

    return M
end)()

-- Hub adapter; original Features module above is unchanged.
local function setFeature(name: string,key: string,value: boolean)
    local enabled=value and state.alive
    local ok,result,reason
    if enabled and game.GameId~=6739698191 then
        ok=true;result=false;reason="Unsupported GameId"
    else
        ok,result,reason=pcall(function() return Features:Set(name,enabled) end)
    end
    if not ok or not result then
        state[key]=false
        if enabled then
            local message=tostring(ok and reason or result)
            runtimeLog.record(name,message)
            Native:Notify({Title=name,Content=message,Duration=4})
            local toggle=toggles[name]
            if toggle and toggle.Value then toggle:SetValue(false) end
            if name=="AutoParry" then state.parryQAStatus="ERROR | "..message end
        end
        return
    end
    state[key]=enabled
    if name=="AutoParry" then state.parryQAStatus=enabled and "READY | Parrying Dagger" or "OFF" end
end
local function setSpeed(value)
    setFeature("Speed","speed",value)
end

-- ============================================================






-- User-supplied AlignOrientation moonwalk, integrated with hub lifecycle.
-- Original input, orientation, fallback and wave logic. Only lifecycle/settings wrappers.
local setMoonwalk=(function()
    local renderName = "VD_CleanMoonwalkWiggle"
    local bound = false
    local character: Model? = nil
    local humanoidRef: Humanoid? = nil
    local rootRef: BasePart? = nil
    local attachment: Attachment? = nil
    local alignOrientation: AlignOrientation? = nil
    local wiggleTimer = 0
    local function destroyRig()
        if humanoidRef and humanoidRef.Parent then humanoidRef.AutoRotate = true end
        if alignOrientation then alignOrientation:Destroy();alignOrientation=nil end
        if attachment then attachment:Destroy();attachment=nil end
        character=nil;humanoidRef=nil;rootRef=nil;wiggleTimer=0
    end
    local function setupMoonwalk(char: Model, humanoid: Humanoid, root: BasePart)
        destroyRig()
        character=char
        humanoidRef=humanoid
        rootRef=root
        local att = Instance.new("Attachment")
        att.Name = "MoonwalkAttachment"
        att.Parent = root
        attachment=att
        local orientation = Instance.new("AlignOrientation")
        orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
        orientation.Attachment0 = att
        orientation.RigidityEnabled = false
        orientation.Responsiveness = state.moonwalkResponsiveness
        orientation.MaxTorque = 0
        orientation.Parent = root
        alignOrientation=orientation
        wiggleTimer=0
    end
    local function update(dt: number)
        if not state.alive or not state.moonwalk then return end
        local char=player.Character
        local humanoid=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if not char or not char.Parent or not humanoid or humanoid.Health<=0 or not root or not root:IsA("BasePart") then
            if character then destroyRig() end
            state.moonwalkStatus="WAITING | character"
            return
        end
        if character~=char or humanoidRef~=humanoid or rootRef~=root or not alignOrientation or not alignOrientation.Parent or not attachment or not attachment.Parent then
            setupMoonwalk(char,humanoid,root)
        end
        local alignOrientation=alignOrientation
        if not alignOrientation or not workspace.CurrentCamera then return end
        local TURN_RESPONSIVENESS = state.moonwalkResponsiveness
        local MAX_TORQUE = state.moonwalkMaxTorque
        local WIGGLE_SPEED = state.moonwalkWiggleSpeed
        local WIGGLE_ANGLE = state.moonwalkWiggleAngle
        alignOrientation.Responsiveness = TURN_RESPONSIVENESS

        local w = UserInputService:IsKeyDown(Enum.KeyCode.W)
        local s = UserInputService:IsKeyDown(Enum.KeyCode.S)
        local a = UserInputService:IsKeyDown(Enum.KeyCode.A)
        local d = UserInputService:IsKeyDown(Enum.KeyCode.D)

        local onlyS = s and not w
        local bothAD = a and d
        local camLook = workspace.CurrentCamera.CFrame.LookVector
        local flatCamLook = Vector3.new(camLook.X, 0, camLook.Z).Unit

        if onlyS or bothAD then
            humanoid.AutoRotate = false
            alignOrientation.MaxTorque = MAX_TORQUE

            -- Jika menahan A+D tanpa S, otomatis bantu dorong mundur agar kaki tetap melangkah moonwalk
            if bothAD and not s and not w then
                humanoid:Move(-flatCamLook, false)
            end

            -- Arah dasar membelakangi kamera/gerakan
            local moveDir = humanoid.MoveDirection
            local baseReverseDir
            if moveDir.Magnitude > 0.05 then
                baseReverseDir = Vector3.new(-moveDir.X, 0, -moveDir.Z).Unit
            else
                baseReverseDir = -flatCamLook
            end

            local targetCFrame = CFrame.lookAt(Vector3.zero, baseReverseDir)

            -- Efek getaran bahu (hanya sumbu Y agar kaki tetap rata di tanah)
            if bothAD then
                wiggleTimer = wiggleTimer + (dt * WIGGLE_SPEED)
                local wave = math.sin(wiggleTimer) + (math.sin(wiggleTimer * 2.1) * 0.2)
                local yawOffset = math.rad(wave * WIGGLE_ANGLE)

                targetCFrame = targetCFrame * CFrame.Angles(0, yawOffset, 0)
            else
                wiggleTimer = 0
            end

            alignOrientation.CFrame = targetCFrame
        else
            wiggleTimer = 0
            alignOrientation.MaxTorque = 0
            humanoid.AutoRotate = true
        end
        state.moonwalkStatus=bothAD and "ACTIVE | A+D wiggle" or onlyS and "ACTIVE | S reverse" or "READY | hold S or A+D"
    end
    return function(enabled: boolean)
        state.moonwalk=enabled and state.alive
        if state.moonwalk then
            state.moonwalkStatus="READY | hold S or A+D"
            if not bound then
                RunService:BindToRenderStep(renderName, Enum.RenderPriority.Character.Value + 10, function(dt)
                    local ok,err=pcall(update,dt)
                    if not ok then
                        state.moonwalkStatus="ERROR | see runtime diagnostics"
                        runtimeLog.record("moonwalk",err)
                    end
                end)
                bound=true
            end
        else
            if bound then RunService:UnbindFromRenderStep(renderName);bound=false end
            destroyRig()
            state.moonwalkStatus="OFF | native rotation"
        end
    end
end)()

-- =========================================
-- Native controls.
-- =========================================
local statusMain=Tabs.Main:AddParagraph({
    Title="CURRENT SESSION",Content="Reading players and map..."
})
local statusKiller=Tabs.Main:AddParagraph({
    Title="KILLER DISTANCE",Content="Waiting for known killer..."
})
local statusSkill=Tabs.Main:AddParagraph({
    Title="SKILL CHECK",Content="UI not active"
})
local statusNext=Tabs.Main:AddParagraph({
    Title="NEXT KILLER (ESTIMATE)",Content="Waiting for lobby"
})
-- One toggle per feature. Name labels and outlines are enabled together.
registerToggle(Tabs.Players,"PlayerESPMaster","Player ESP",
    "Name + body highlight; automatic role colors","playerESP",
    function(value)
        if not value then
            for subject in pairs(playerVisuals) do
                if subject:IsA("Player") then removePlayerVisual(subject) end
            end
        end
    end)
registerToggle(Tabs.Players,"NPCESP","NPC / Bot ESP",
    "Name + outline; Studio rigs or developer-tagged NPCs","npcESP",
    function(value)
        npcDebug.reset()
        if not value then
            for subject in pairs(playerVisuals) do
                if subject:IsA("Model") then removePlayerVisual(subject) end
            end
            state.npcFound=0
            state.npcVisible=0
        end
    end)
local npcStatus=Tabs.Players:AddParagraph({
    Title="NPC STATUS",Content="OFF"
})
local function syncObjectESP()
    local active=state.generatorESP or state.palletESP or state.windowESP
        or state.hookESP or state.gateESP or state.worldItemsESP
    local previous=state.objectiveESP
    state.objectiveESP=active
    state.objectLabels=active
    state.objectHighlight=active
    state.generatorProgressESP=state.generatorESP
    if active and not previous then
        startObjectiveScan()
    elseif not active then
        scanGeneration+=1
        stopSourceWatchers()
        clearObjectives()
        state.scanProgress="Disabled"
    end
    lastObjectiveRefresh=0
    refreshObjectiveVisibility()
end
local function refreshObjectNames()
    lastObjectiveRefresh=-math.huge
    refreshObjectiveVisibility()
end
registerToggle(Tabs.Objects,"GeneratorESP","Generator ESP",
    "Show object highlight; name controlled separately","generatorESP",syncObjectESP)
registerToggle(Tabs.Objects,"GeneratorNameESP","Generator Name ESP",
    "Show name and repair progress when available","generatorNameESP",refreshObjectNames)
registerToggle(Tabs.Objects,"PalletESP","Pallet ESP",
    "Show object highlight; name controlled separately","palletESP",syncObjectESP)
registerToggle(Tabs.Objects,"PalletNameESP","Pallet Name ESP",
    "Show pallet text without changing its highlight","palletNameESP",refreshObjectNames)
registerToggle(Tabs.Objects,"WindowESP","Window ESP",
    "Show object highlight; name controlled separately","windowESP",syncObjectESP)
registerToggle(Tabs.Objects,"WindowNameESP","Window Name ESP",
    "Show window text without changing its highlight","windowNameESP",refreshObjectNames)
registerToggle(Tabs.Objects,"HookESP","Hook ESP",
    "Show object highlight; name controlled separately","hookESP",syncObjectESP)
registerToggle(Tabs.Objects,"HookNameESP","Hook Name ESP",
    "Show hook text without changing its highlight","hookNameESP",refreshObjectNames)
registerToggle(Tabs.Objects,"GateESP","Gate ESP",
    "Show object highlight; name controlled separately","gateESP",syncObjectESP)
registerToggle(Tabs.Objects,"GateNameESP","Gate Name ESP",
    "Show gate text without changing its highlight","gateNameESP",refreshObjectNames)
registerToggle(Tabs.Objects,"WorldItems","Item ESP",
    "Show object highlight; name controlled separately","worldItemsESP",syncObjectESP)
registerToggle(Tabs.Objects,"ItemNameESP","Item Name ESP",
    "Show item text without changing its highlight","itemNameESP",refreshObjectNames)
local espSettings=Tabs.ESPSettings:AddSection("ESP Settings")
for _,category in ipairs({"Killer","Survivor","Unassigned","Unknown","Generator","Pallet","Window","Hook","Gate","Item"}) do
    local colorName=category=="Unknown" and "Neutral / NPC" or category=="Unassigned" and "Unassigned Player" or category
    registerColor(espSettings,category.."Color",colorName.." Color",category)
end
local itemInfo=espSettings:AddParagraph({
    Title="SURVIVOR ITEMS ESP",
    Content="Replicated world Tools and pickup prompts only. Unreplicated inventories are unavailable."
})
espSettings:AddButton({
    Title="Rescan Map",Description="Refresh Workspace map references",
    Callback=function() startObjectiveScan() end
})
local objectStatus=espSettings:AddParagraph({
    Title="WORLD ESP V2",Content="Waiting for active map..."
})
local perfStatus=espSettings:AddParagraph({
    Title="WORLD ESP DIAGNOSTICS",
    Content="Map status, cache, visible labels, highlights and FPS"
})
local progressStatus=espSettings:AddParagraph({
    Title="GENERATOR PROGRESS",
    Content="Auto detects percentage where possible; ambiguous values show raw."
})
local progressDropdown=espSettings:AddDropdown("GeneratorProgressScale",{
    Title="Generator Progress Units",
    Description="Auto / percent 0-100 / fraction 0-1 / raw value",
    Values={"Auto","Percent","Fraction","Raw"},Default="Auto",
    Callback=function(v)
        if v=="Auto" or v=="Percent" or v=="Fraction" or v=="Raw" then
            state.progressScale=v
            lastObjectiveRefresh=0
        end
    end
})
controls.GeneratorProgressScale=progressDropdown
registerSlider(espSettings,"MaxLabels","Maximum Object Labels",
    "Render nearest prioritized labels; 0 hides labels",
    state.maxWorldLabels,0,40,0,
    function(v)
        state.maxWorldLabels=v
        lastObjectiveRefresh=0
        refreshObjectiveVisibility()
    end)
registerSlider(espSettings,"MaxHighlights","Maximum Object Highlights",
    "Caps simultaneous highlights to protect FPS (max 26)",
    state.maxWorldHighlights,0,26,0,
    function(v)
        state.maxWorldHighlights=v
        lastObjectiveRefresh=0
        refreshObjectiveVisibility()
    end)
registerSlider(espSettings,"ESPRange","ESP Distance",
    "Max object and player visibility range (studs)",
    state.espDistance,100,2000,0,
    function(v) state.espDistance=v;refreshObjectiveVisibility() end)
local hMode=espSettings:AddDropdown("HighlightMode",{
    Title="Highlight Mode",
    Description="Choose between outline, fill or both",
    Values={"Outline","Fill","Both"},Default=1,
    Callback=function(v)
        if v=="Outline" or v=="Fill" or v=="Both" then
            state.highlightMode=v
        end
    end
})
controls.HighlightMode=hMode

-- Killer ability notifications are observational, not synthetic remote calls.
registerToggle(Tabs.Killer,"KillerAbilityNotify","Killer Ability Notifications",
    "Alerts on replicated false-to-true ability status changes only",
    "abilityNotify")
local abilityStatus=Tabs.Killer:AddParagraph({
    Title="ABILITY SIGNAL MONITOR",
    Content="Waiting for replicated ability state; no remote hooks are assumed."
})
local roleStatus=Tabs.Killer:AddParagraph({
    Title="KILLER / SURVIVOR ROLE TRACKING",
    Content="Updates roles from Team and explicit replicated flags."
})
Tabs.Killer:AddParagraph({
    Title="LIMITATIONS",
    Content="No server ability packets are captured. Unknown states produce no speculative alerts."
})

-- Adaptive Auto Generator controller; Auto Parry is managed by Features.
local userActions=(function()
    local generatorConn: RBXScriptConnection?=nil
    local watchers={}
    local watchedCheck,watchedLine,watchedGoal
    local activeGoal=nil
    local prevLine,prevAt=nil,nil
    local speed=0
    local alreadyHit=false
    local samples=0
    local sentCount=0
    local checkCount=0
    local lastError=nil
    local releaseAction=nil
    local releaseToken=0
    local deferred=false
    local function angleDelta(a,b)
        return (a-b+180)%360-180
    end
    local function releaseInput()
        releaseToken+=1
        local action=releaseAction
        releaseAction=nil
        if action then
            local ok,err=pcall(action)
            if not ok then runtimeLog.record("Auto Generator release",err) end
        end
    end
    local function resetCheck(clearGoal)
        alreadyHit=false
        prevLine=nil;prevAt=nil;speed=0;samples=0
        if clearGoal then activeGoal=nil end
    end
    local function disconnectWatchers()
        for _,connection in ipairs(watchers) do connection:Disconnect() end
        table.clear(watchers)
        watchedCheck=nil;watchedLine=nil;watchedGoal=nil
    end
    local function pressSkillCheck()
        releaseInput()
        local ok,err=pcall(function()
            local vim=game:GetService("VirtualInputManager")
            if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
                local cam=Workspace.CurrentCamera
                local x=cam and cam.ViewportSize.X/2 or 500
                local y=cam and cam.ViewportSize.Y/2 or 300
                vim:SendTouchEvent(1,0,x,y)
                releaseAction=function() vim:SendTouchEvent(1,2,x,y) end
            else
                vim:SendKeyEvent(true,Enum.KeyCode.Space,false,game)
                releaseAction=function() vim:SendKeyEvent(false,Enum.KeyCode.Space,false,game) end
            end
            local token=releaseToken
            task.delay(.015,function()
                if releaseToken==token then releaseInput() end
            end)
        end)
        if ok then
            sentCount+=1;lastError=nil
            state.skillQAStatus=string.format("INPUT SENT | %d/%d checks | %.0f deg/s",sentCount,checkCount,math.abs(speed))
        else
            lastError=tostring(err)
            runtimeLog.record("Auto Generator",err)
            state.skillQAStatus="ERROR | input unavailable"
            releaseInput()
        end
    end
    local function generatorStep()
        if not state.alive or not state.autoSkillCheck then return end
        if game.GameId~=6739698191 then state.skillQAStatus="Unsupported GameId";return end
        local currentGui=player:FindFirstChildOfClass("PlayerGui")
        local promptGui=currentGui and currentGui:FindFirstChild("SkillCheckPromptGui")
        local check=promptGui and promptGui:IsA("ScreenGui") and promptGui.Enabled and promptGui:FindFirstChild("Check")
        if not check or not check:IsA("GuiObject") or not check.Visible then
            if watchedCheck then disconnectWatchers();resetCheck(true);releaseInput() end
            state.skillQAStatus=string.format("READY | sent %d/%d | waiting",sentCount,checkCount)
            return
        end
        local line=check:FindFirstChild("Line")
        local goal=check:FindFirstChild("Goal")
        if not line or not goal or not line:IsA("GuiObject") or not goal:IsA("GuiObject") then
            if watchedCheck then disconnectWatchers();resetCheck(true) end
            state.skillQAStatus="WAITING | Line/Goal unavailable";return
        end
        if watchedCheck~=check or watchedLine~=line or watchedGoal~=goal then
            disconnectWatchers();resetCheck(true)
            watchedCheck=check;watchedLine=line;watchedGoal=goal
            local function changed()
                if deferred or not state.autoSkillCheck then return end
                deferred=true
                task.defer(function()
                    deferred=false
                    if not state.alive or not state.autoSkillCheck then return end
                    local ok,err=pcall(generatorStep)
                    if not ok then runtimeLog.record("Auto Generator",err) end
                end)
            end
            watchers[#watchers+1]=line:GetPropertyChangedSignal("Rotation"):Connect(changed)
            watchers[#watchers+1]=goal:GetPropertyChangedSignal("Rotation"):Connect(changed)
            watchers[#watchers+1]=check:GetPropertyChangedSignal("Visible"):Connect(changed)
        end
        local now=os.clock()
        local lineRot=line.Rotation%360
        local goalRot=goal.Rotation%360
        if activeGoal==nil or math.abs(angleDelta(goalRot,activeGoal))>1 then
            activeGoal=goalRot
            resetCheck(false)
            checkCount+=1
        end
        if prevLine~=nil then
            local delta=angleDelta(lineRot,prevLine)
            local elapsed=now-prevAt
            if math.abs(delta)<.001 then return end
            if elapsed<.001 then return end
            local expected=speed*elapsed
            local discontinuity=samples>=2 and elapsed<.2 and
                (delta*speed<0 and math.abs(delta)>3 or math.abs(delta-expected)>math.max(24,math.abs(expected)*2+5))
            if discontinuity then
                -- Same GUI/goal can be reused by a special sequence.
                if alreadyHit then checkCount+=1;resetCheck(false) else speed=0;samples=0 end
            elseif elapsed<=.2 then
                local measured=delta/elapsed
                if math.abs(measured)<=5000 then
                    speed=samples<2 and measured or speed*.65+measured*.35
                end
            else
                speed=0;samples=0
            end
        end
        prevLine=lineRot;prevAt=now;samples+=1
        if alreadyHit then return end
        local phase=(lineRot-goalRot-state.whiteZoneOffset)%360
        local predicted=(phase+speed*state.skillInputLead/1000)%360
        local valid=predicted>=0 and predicted<=8
        -- Do not fire on the first stale sample of a newly reused check.
        if samples>=2 and valid then
            alreadyHit=true
            pressSkillCheck()
        elseif not lastError then
            state.skillQAStatus=string.format("TRACKING | sent %d/%d | %.0f deg/s | phase %.1f",sentCount,checkCount,math.abs(speed),phase)
        end
    end
    local function guarded(name,fn)
        local ok,err=pcall(fn)
        if not ok then runtimeLog.record(name,err) end
    end
    local function setGenerator(value: boolean)
        state.autoSkillCheck=value and state.alive
        disconnectWatchers();releaseInput();resetCheck(true)
        sentCount=0;checkCount=0;lastError=nil
        if state.autoSkillCheck then
            state.skillQAStatus="READY"
            if not generatorConn then generatorConn=RunService.RenderStepped:Connect(function() guarded("Auto Generator",generatorStep) end) end
        else
            if generatorConn then generatorConn:Disconnect();generatorConn=nil end
            state.skillQAStatus="OFF"
        end
    end
    local function setParry(value: boolean)
        setFeature("AutoParry","autoParry",value)
    end
    return {setGenerator=setGenerator,setParry=setParry,stop=function() setGenerator(false);setParry(false) end}
end)()

-- Survivor mechanics only where source references are available.
registerToggle(Tabs.Generator,"MonitorSkill","Skill Check Monitor",
    "Read Line / Goal rotation from the game UI","skillMonitor")
registerToggle(Tabs.Generator,"AutoGenerator","Auto Generator",
    "Adaptive rotation tracking and sequential-check reset.","autoSkillCheck",userActions.setGenerator)
registerSlider(Tabs.Generator,"WhiteZoneOffset","White Zone Offset",
    "Calibration in degrees; supplied default 109.",
    state.whiteZoneOffset,90,130,0,function(v) state.whiteZoneOffset=v end)
registerSlider(Tabs.Generator,"SkillInputLead","Input Lead",
    "Estimated input delay compensation (ms); 0 disables prediction.",
    state.skillInputLead,0,30,0,function(v) state.skillInputLead=v end)
registerToggle(Tabs.Survivor,"AutoParry","Auto Parry",
    "User module: equipped Parrying Dagger, fixed range and cooldown","autoParry",userActions.setParry)
local qaStatus=Tabs.Generator:AddParagraph({
    Title="GENERATOR STATUS",Content="OFF"
})
local parryStatusBox=Tabs.Survivor:AddParagraph({Title="PARRY STATUS",Content="OFF"})
registerToggle(Tabs.Survivor,"NextKiller","Next Killer Estimate",
    "Based on AllowKiller and KillerChance","nextKiller")
local inputStatus=Tabs.Survivor:AddParagraph({
    Title="INPUT STATUS",Content="Manual input only"
})
local skillStatus=Tabs.Generator:AddParagraph({
    Title="SKILL CHECK STATUS",Content="Reading..."
})

local movementDiagnostics=Tabs.Movement:AddParagraph({
    Title="MOVEMENT DIAGNOSTICS",
    Content="Player-only local collision and optional movement assists."
})
registerToggle(Tabs.Movement,"NoCollisionPlayer","No Collision Player",
    "Local character-to-character collision only; server behavior unverified.",
    "noCollisionPlayer",playerCollision.setEnabled)
local collisionStatusBox=Tabs.Movement:AddParagraph({Title="PLAYER COLLISION",Content="OFF"})
registerToggle(Tabs.Movement,"NoFall","No Fall",
    "LOCAL LANDING RECOVERY | no executor hook required; server penalties not bypassed.","noFall",function(v) setFeature("NoFall","noFall",v) end)
local fallStatusBox=Tabs.Movement:AddParagraph({Title="NO FALL STATUS",Content="OFF"})
registerToggle(Tabs.Vault,"FastVaultAssist","Fast Vault",
    "Close-range native momentum assist with scoped prompt discovery.","fastVaultAssist",
    function(v) if not v then state.fastVaultStatus="OFF" end end)
registerSlider(Tabs.Vault,"FastVaultThreshold","Vault Readiness Threshold",
    "Estimated percentage of current native WalkSpeed.",
    state.fastVaultThreshold,70,100,0,function(v) state.fastVaultThreshold=v end)
registerSlider(Tabs.Vault,"FastVaultDistance","Vault Assist Distance",
    "Maximum assist distance in studs; restricted to native prompt range.",
    state.fastVaultDistance,2,8,0,function(v) state.fastVaultDistance=v end)
local vaultStatusBox=Tabs.Vault:AddParagraph({Title="FAST VAULT STATUS",Content="OFF"})
local vaultHud=create("TextLabel",gui,{
    Name="VelionVaultReadiness",AnchorPoint=Vector2.new(.5,.5),
    Position=UDim2.new(.5,0,.5,35),Size=UDim2.fromOffset(230,22),
    BackgroundTransparency=1,Text="",TextSize=11,Font=Enum.Font.GothamBold,
    TextStrokeTransparency=.2,TextColor3=palette.muted,Visible=false,Active=false,ZIndex=21
})
do
    local promptService=game:GetService("ProximityPromptService")
    local shown={}
    local knownPrompts={}
    local consumed={}
    local lastScan=-math.huge
    local lastTriggered=-math.huge
    local wasEnabled=false
    local trackedCharacter=nil
    local lastStatus=""
    local function vaultPoint(prompt)
        if not prompt.Parent or not prompt.Enabled or not prompt:IsDescendantOf(Workspace) then return nil end
        if not prompt.ActionText:lower():find("vault",1,true) then return nil end
        local map=Workspace:FindFirstChild("Map")
        local interactables=Workspace:FindFirstChild("Interactables")
        if not ((map and prompt:IsDescendantOf(map)) or (interactables and prompt:IsDescendantOf(interactables))) then return nil end
        local node=prompt.Parent
        local window=prompt.ObjectText:lower():find("window",1,true)~=nil
        if prompt.ObjectText:lower():find("pallet",1,true) then return nil end
        while node and node~=map and node~=interactables and node~=Workspace do
            local name=node.Name:lower()
            if name:find("pallet",1,true) or name:find("lobby",1,true) or name:find("preview",1,true) then return nil end
            if name:find("window",1,true) then window=true end
            if gameValue(node,"Blocked")==true or gameValue(node,"IsBlocked")==true then return nil end
            node=node.Parent
        end
        if not window then return nil end
        local parent=prompt.Parent
        if parent:IsA("Attachment") then return parent.WorldPosition end
        if parent:IsA("BasePart") then return parent.Position end
        if parent:IsA("Model") then return parent:GetPivot().Position end
        return nil
    end
    local function refreshPrompts(now)
        if now-lastScan<2 then return end
        lastScan=now
        table.clear(knownPrompts)
        for _,name in ipairs({"Map","Interactables"}) do
            local source=Workspace:FindFirstChild(name)
            if source then
                for _,obj in ipairs(source:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") and vaultPoint(obj) then knownPrompts[obj]=true end
                end
            end
        end
        for prompt in pairs(consumed) do
            if not prompt.Parent or not prompt.Enabled then consumed[prompt]=nil end
        end
    end
    local function canUsePrompt(prompt,point,char,root)
        if shown[prompt] or not prompt.RequiresLineOfSight then return true end
        local cam=Workspace.CurrentCamera
        local origin=cam and cam.CFrame.Position or root.Position
        local ray=point-origin
        if ray.Magnitude<.05 then return true end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={char}
        local hit=Workspace:Raycast(origin,ray,params)
        if not hit then return true end
        local owner=prompt.Parent
        if owner:IsA("Attachment") then owner=owner.Parent end
        return hit.Instance==owner or (owner:IsA("Model") and hit.Instance:IsDescendantOf(owner))
    end
    connect(promptService.PromptShown,function(prompt)
        if prompt.ActionText:lower():find("vault",1,true) then shown[prompt]=true end
    end)
    connect(promptService.PromptHidden,function(prompt)
        shown[prompt]=nil
        consumed[prompt]=nil
    end)
    connect(promptService.PromptTriggered,function(prompt,who)
        if who==player and (shown[prompt] or knownPrompts[prompt]) then
            consumed[prompt]=true
            lastTriggered=os.clock()
        end
    end)
    connect(player.CharacterRemoving,function()
        table.clear(shown);table.clear(knownPrompts);table.clear(consumed);trackedCharacter=nil
        lastScan=-math.huge;lastTriggered=-math.huge
    end)
    local function status(message,ready,visible)
        state.fastVaultStatus=message
        if lastStatus~=message then
            lastStatus=message
            vaultHud.Text=message
        end
        vaultHud.TextColor3=ready and palette.green or palette.muted
        vaultHud.Visible=visible
    end
    local function updateVaultReadiness()
        if not state.alive or not state.fastVaultAssist then
            wasEnabled=false;status("OFF",false,false);return
        end
        if not wasEnabled then lastScan=-math.huge;table.clear(consumed);wasEnabled=true end
        if game.GameId~=6739698191 then status("WAITING | unsupported game",false,false);return end
        local char=player.Character
        if trackedCharacter~=char then
            trackedCharacter=char
            table.clear(consumed)
        end
        local role=roleOf(player)
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local root=char and char:FindFirstChild("HumanoidRootPart")
        if role~="Survivor" or not hum or hum.Health<=0 or not root or not root:IsA("BasePart") then
            status("WAITING | survivor",false,false);return
        end
        if root.Anchored or hum.Sit or hum.FloorMaterial==Enum.Material.Air
            or gameValue(char,"Knocked")==true or gameValue(char,"IsHooked")==true
            or gameValue(char,"IsCarried")==true or gameValue(char,"Vaulting")==true
            or gameValue(char,"IsVaulting")==true then
            status("WAITING | grounded movement",false,false);return
        end
        if state.speed then status("WAITING | disable Speed override",false,true);return end
        local sprintValue=gameValue(char,"Sprinting")
        if sprintValue==nil then sprintValue=gameValue(player,"Sprinting") end
        local sprint=sprintValue==true
        if sprintValue==nil and UserInputService.KeyboardEnabled and not UserInputService:GetFocusedTextBox() then
            sprint=UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
        end
        if not sprint then
            status(sprintValue==nil and "SPRINT NOT DETECTED | hold Shift" or "HOLD SPRINT",false,true);return
        end
        local now=os.clock()
        if now-lastTriggered<.45 then status("NATIVE VAULT | wait",false,false);return end
        refreshPrompts(now)
        local direction=hum.MoveDirection
        local move=Vector3.new(direction.X,0,direction.Z)
        if move.Magnitude<.1 then status("MOVE TOWARD WINDOW",false,true);return end
        local nearest=nil
        local nearestDistance=math.huge
        local promptCount=0
        local candidates={}
        for prompt in pairs(knownPrompts) do candidates[prompt]=true end
        for prompt in pairs(shown) do candidates[prompt]=true end
        for prompt in pairs(candidates) do
            if not prompt.Parent then shown[prompt]=nil;knownPrompts[prompt]=nil;consumed[prompt]=nil
            else
                promptCount+=1
                if consumed[prompt] then
                    local p=vaultPoint(prompt)
                    if not p or (p-root.Position).Magnitude>prompt.MaxActivationDistance+1 then consumed[prompt]=nil end
                end
            end
            if prompt.Parent and not consumed[prompt] then
                local point=vaultPoint(prompt)
                if point then
                    local delta=point-root.Position
                    local offset=Vector3.new(delta.X,0,delta.Z)
                    local distance=delta.Magnitude
                    if distance<=math.min(state.fastVaultDistance,prompt.MaxActivationDistance)
                        and math.abs(delta.Y)<=4 and offset.Magnitude>.1
                        and move.Unit:Dot(offset.Unit)>=.55 and distance<nearestDistance
                        and canUsePrompt(prompt,point,char,root) then
                        nearest=prompt;nearestDistance=distance
                    end
                end
            end
        end
        if not nearest then status(promptCount==0 and "NO VAULT PROMPTS" or "APPROACH WINDOW",false,true);return end
        local cap=hum.WalkSpeed
        if cap<=0 or cap>30 then status("WAITING | native speed",false,true);return end
        local velocity=root.AssemblyLinearVelocity
        local horizontal=Vector3.new(velocity.X,0,velocity.Z)
        local forward=horizontal:Dot(move.Unit)
        local threshold=cap*state.fastVaultThreshold/100
        if horizontal.Magnitude>cap then status("NATIVE MOMENTUM READY",true,true);return end
        if forward>=threshold then status("NATIVE MOMENTUM READY",true,true);return end
        -- Local acceleration only: preserve vertical motion and native maximum.
        -- No position change, synthetic vault input, animation edits or cooldown edits.
        local target=move.Unit*cap
        root.AssemblyLinearVelocity=Vector3.new(target.X,velocity.Y,target.Z)
        status("CLOSE RANGE ASSIST | LOCAL",true,true)
    end
    connect(RunService.Heartbeat,function()
        if not state.alive then return end
        local ok,err=pcall(function() updateVaultReadiness() end)
        if not ok then
            status("ERROR | diagnostics",false,false)
            runtimeLog.record("Fast Vault",err)
        end
    end)
end
registerToggle(Tabs.Movement,"NoSlow","No Slow",
    "User-supplied role speed controller","noSlow",function(v) setFeature("NoSlow","noSlow",v) end)
registerToggle(Tabs.Movement,"Speed","Speed",
    "Override WalkSpeed while enabled","speed",setSpeed)
registerSlider(Tabs.Movement,"SpeedValue","Speed Value",
    "WalkSpeed; default 24",state.speedValue,16,60,0,function(v) state.speedValue=v;Features:SetSpeed(v) end)
Tabs.Movement:AddButton({
    Title="Reset Movement",
    Description="Disable local movement assists and restore their original settings.",
    Callback=function()
        setNoClip(false)
        for _,id in ipairs({"Speed","NoSlow","NoFall","FastVaultAssist"}) do
            if toggles[id] then toggles[id]:SetValue(false) end
        end
        if toggles.NoCollisionPlayer then toggles.NoCollisionPlayer:SetValue(false) end
        if toggles.MoonwalkAD then toggles.MoonwalkAD:SetValue(false) end
    end
})
registerToggle(Tabs.Moonwalk,
    "MoonwalkAD","Moonwalk DBD",
    "Original user controller: hold S or A+D.",
    "moonwalk",setMoonwalk)
registerSlider(Tabs.Moonwalk,"MoonwalkResponsiveness","Turn Responsiveness","Original default: 28.",state.moonwalkResponsiveness,5,100,0,function(v) state.moonwalkResponsiveness=v end)
registerSlider(Tabs.Moonwalk,"MoonwalkMaxTorque","Max Torque","Original default: 50000.",state.moonwalkMaxTorque,0,100000,0,function(v) state.moonwalkMaxTorque=v end)
registerSlider(Tabs.Moonwalk,"MoonwalkWiggleSpeed","Wiggle Speed","Original default: 48.",state.moonwalkWiggleSpeed,0,100,0,function(v) state.moonwalkWiggleSpeed=v end)
registerSlider(Tabs.Moonwalk,"MoonwalkWiggleAngle","Wiggle Angle","Original default: 18 degrees.",state.moonwalkWiggleAngle,0,90,0,function(v) state.moonwalkWiggleAngle=v end)
local moonwalkStatusBox=Tabs.Moonwalk:AddParagraph({
    Title="MOONWALK STATUS",Content="OFF | native rotation"
})


do
    local crosshairSection=Tabs.Crosshair:AddSection("Crosshair")
    registerToggle(crosshairSection,"Crosshair","Crosshair",
        "Non-interactive screen-center overlay.","crosshair",crosshairUI.update)
    local styleControl=crosshairSection:AddDropdown("CrosshairStyle",{
        Title="Crosshair Style",Description="Choose one of 12 shapes.",
        Values=crosshairStyles,Default=state.crosshairStyle,
        Callback=function(v) state.crosshairStyle=v;crosshairUI.update() end
    })
    controls.CrosshairStyle=styleControl
    local defaults={
        CrosshairStyle="Classic",CrosshairLength=6,CrosshairGap=4,CrosshairThickness=2,
        CrosshairColor="#FFFFFF",CrosshairDot=true,CrosshairDynamic=false,CrosshairSpread=5,
        CrosshairRainbow=false,CrosshairRainbowSpeed=1,CrosshairOpacity=100,CrosshairOutline=true,
        CrosshairOutlineThickness=1,CrosshairRotation=0,CrosshairPositionX=0,CrosshairPositionY=0
    }
    local function slider(id,title,desc,key,min,max,precision)
        registerSlider(crosshairSection,id,title,desc,state[key],min,max,precision,
            function(v) state[key]=v;crosshairUI.update() end)
    end
    slider("CrosshairLength","Length","Size in pixels.","crosshairLength",2,20,0)
    slider("CrosshairGap","Gap","Spacing / shape radius.","crosshairGap",0,15,0)
    slider("CrosshairThickness","Thickness","Line width in pixels.","crosshairThickness",1,5,0)
    registerToggle(crosshairSection,"CrosshairDot","Center Dot",
        "Optional dot; Dot and Circle + Dot always include it.","crosshairDot",crosshairUI.update)
    local crosshairColor=crosshairSection:AddColorpicker("CrosshairColor",{
        Title="Crosshair Color",Description="Static HEX color",Default=espColors.Crosshair,
        Callback=function(v) if typeof(v)=="Color3" then espColors.Crosshair=v;crosshairUI.update() end end
    })
    controls.CrosshairColor=crosshairColor
    registerToggle(crosshairSection,"CrosshairDynamic","Dynamic Crosshair",
        "Visual spread reacts to movement; no gameplay changes.","crosshairDynamic",crosshairUI.update)
    slider("CrosshairSpread","Dynamic Spread","Maximum extra spread in pixels.","crosshairSpread",0,20,0)
    registerToggle(crosshairSection,"CrosshairRainbow","Rainbow RGB",
        "Cycle overlay colors.","crosshairRainbow",crosshairUI.update)
    slider("CrosshairRainbowSpeed","Rainbow Speed","Color cycle multiplier.","crosshairRainbowSpeed",.1,5,1)
    slider("CrosshairOpacity","Opacity","100 = fully visible.","crosshairOpacity",0,100,0)
    registerToggle(crosshairSection,"CrosshairOutline","Outline",
        "Black outline around the shape.","crosshairOutline",crosshairUI.update)
    slider("CrosshairOutlineThickness","Outline Thickness","Outline width in pixels.","crosshairOutlineThickness",1,4,0)
    slider("CrosshairRotation","Rotation","Degrees clockwise.","crosshairRotation",-180,180,0)
    slider("CrosshairPositionX","Position X","Horizontal pixel offset.","crosshairPositionX",-200,200,0)
    slider("CrosshairPositionY","Position Y","Vertical pixel offset.","crosshairPositionY",-200,200,0)

    local presetSection=Tabs.Crosshair:AddSection("Crosshair Presets")
    local slot="Slot 1"
    presetSection:AddDropdown("CrosshairPresetSlot",{
        Title="Preset Slot",Description="Three independent profiles.",
        Values={"Slot 1","Slot 2","Slot 3"},Default=slot,
        Callback=function(v) slot=v end
    })
    local memory={}
    local presetPath="VelionDistrict/xandme-crosshair-presets.json"
    local service=game:GetService("HttpService")
    local persistent=type(isfolder)=="function" and type(makefolder)=="function"
        and type(writefile)=="function" and type(readfile)=="function" and type(isfile)=="function"
    local function readPresets()
        if not persistent or not isfile(presetPath) then return end
        local data=service:JSONDecode(readfile(presetPath))
        if type(data)~="table" then error("Invalid crosshair preset file") end
        memory=data
    end
    local function apply(values)
        for id,default in pairs(defaults) do
            local value=values[id]
            if type(value)==type(default) then
                local obj=controls[id] or toggles[id]
                if obj then obj:SetValue(value) end
            end
        end
        crosshairUI.update()
    end
    local function notice(message)
        Native:Notify({Title="Crosshair Presets",Content=message,Duration=3})
    end
    presetSection:AddButton({Title="Save Preset",ButtonText="SAVE",Description="Store the current style and appearance in the selected slot.",Callback=function()
        local ok,err=pcall(function()
            readPresets()
            local values={}
            for id in pairs(defaults) do
                local obj=controls[id] or toggles[id]
                if obj then
                    local v=obj.Value
                    if typeof(v)=="Color3" then v=string.format("#%02X%02X%02X",math.floor(v.R*255+.5),math.floor(v.G*255+.5),math.floor(v.B*255+.5)) end
                    values[id]=v
                end
            end
            memory[slot]=values
            if persistent then
                if not isfolder("VelionDistrict") then makefolder("VelionDistrict") end
                writefile(presetPath,service:JSONEncode(memory))
            end
        end)
        notice(ok and ("Saved "..slot..(persistent and " to file." or " for this session only.")) or ("Save failed: "..tostring(err):sub(1,100)))
    end})
    presetSection:AddButton({Title="Load Preset",ButtonText="LOAD",Description="Restore saved appearance without changing Crosshair ON/OFF.",Callback=function()
        local ok,err=pcall(function()
            readPresets()
            if type(memory[slot])~="table" then error("Selected slot is empty") end
            apply(memory[slot])
        end)
        notice(ok and ("Loaded "..slot) or ("Load failed: "..tostring(err):sub(1,100)))
    end})
    presetSection:AddButton({Title="Reset Crosshair Defaults",ButtonText="RESET",Description="Restore Classic, white, center position and original dimensions.",Callback=function()
        apply(defaults)
        notice("Default appearance restored.")
    end})
    crosshairUI.update()
end

registerToggle(Tabs.Visual,"AntiBlind","Anti Blind",
    "User-supplied flashlight effect controller","antiBlind",function(v) setFeature("AntiBlind","antiBlind",v) end)
registerToggle(Tabs.Visual,"Fullbright","Fullbright",
    "Lighten environment locally","fullbright",
    function() updateLighting() end)
registerSlider(Tabs.Visual,"LightIntensity","Lighting Intensity",
    "0 = native lighting, 100 = full brightness. Enable Fullbright first.",
    state.lightIntensity,0,100,0,function(v) state.lightIntensity=v;if state.fullbright then updateLighting() end end)
registerToggle(Tabs.Visual,"NoFog","Remove Fog",
    "Reduce atmosphere density and fog","noFog",
    function() updateLighting() end)
Tabs.Camera:AddParagraph({
    Title="CAMERA / LENS",
    Content="70-degree reference lens. Optional angular smoothing and conservative zoom recovery; native collision remains the limit."
})
registerToggle(Tabs.Camera,"CustomFov","Custom FOV",
    "0.5x wide lens with smooth turn boost; OFF restores native FOV.",
    "customFov",cameraController.setEnabled)
local cameraStatusBox=Tabs.Camera:AddParagraph({Title="Camera status",Content="Waiting for camera..."})
local fovSlider=registerSlider(Tabs.Camera,"CameraFov","Field of View",
    "Vertical FOV in degrees (native maximum 120).",
    state.fov,70,118,0,function(v) state.fov=v end)
local lensPresets={["1.0x"]=1,["0.8x"]=0.8,["0.7x"]=0.7,["0.6x"]=0.6,["0.5x"]=0.5}
-- Buttons avoid persisting a second, conflicting FOV source in SaveManager.
for _,preset in ipairs({"1.0x","0.8x","0.7x","0.6x","0.5x"}) do
    local factor=lensPresets[preset]
    local degrees=preset=="0.5x" and 114 or math.floor(math.deg(2*math.atan(math.tan(math.rad(35))/factor))+0.5)
    Tabs.Camera:AddButton({
        Title="Lens "..preset.." / "..tostring(degrees).." deg",
        Description="Set target FOV; enable Custom FOV to apply.",
        Callback=function()
            state.fov=degrees
            fovSlider:SetValue(degrees)
        end
    })
end
registerSlider(Tabs.Camera,"FovSmoothness","FOV Smoothness",
    "Lower is slower and more cinematic; 10 is the supplied default.",
    state.fovSmoothness,1,25,0,function(v) state.fovSmoothness=v end)
registerSlider(Tabs.Camera,"FovTurnBoost","Turn Dynamic Boost",
    "Extra degrees during rapid camera rotation.",
    state.fovTurnBoost,0,6,0,function(v) state.fovTurnBoost=v end)
registerSlider(Tabs.Camera,"FovStep","FOV Key Step",
    "Degrees per Z / X press.",
    state.fovStep,1,10,0,function(v) state.fovStep=v end)
registerToggle(Tabs.Camera,"FovHotkeys","FOV Shortcuts (Z / X / V)",
    "Optional keys; existing hub bindings take priority","fovHotkeys")
registerToggle(Tabs.Camera,"SmoothCamera","Smooth Camera Rotation",
    "Optional visual angular smoothing; native camera still handles movement.",
    "smoothCamera",function() cameraController.refreshPose() end)
registerSlider(Tabs.Camera,"CameraTurnTime","Rotation Smoothing",
    "Transition time in seconds; 0 = native response.",
    state.cameraTurnTime,0,0.3,2,function(v) state.cameraTurnTime=v end)
registerToggle(Tabs.Camera,"SmoothZoom","Smooth Zoom Recovery",
    "Smooth zoom-out only; zoom-in remains immediate for native occlusion.",
    "smoothZoom",function() cameraController.refreshPose() end)
registerSlider(Tabs.Camera,"CameraZoomTime","Zoom Recovery Time",
    "Transition time in seconds; 0 = instant.",
    state.cameraZoomTime,0,0.6,2,function(v) state.cameraZoomTime=v end)
Tabs.Camera:AddButton({
    Title="Native Free-Look Setup",
    Description="Check whether Roblox CameraToggle is available. No forced camera mode.",
    Callback=function()
        Native:Notify({Title="Native Free-Look",Content=cameraController.nativeFreeLookInfo(),Duration=8})
    end
})
Tabs.Camera:AddButton({
    Title="Reset Camera Lens",
    Description="Disable all camera comfort overrides and restore the native camera.",
    Callback=function()
        fovSlider:SetValue(70)
        toggles.SmoothCamera:SetValue(false)
        toggles.SmoothZoom:SetValue(false)
        toggles.CustomFov:SetValue(false)
        cameraController.shutdown()
    end
})

-- Fixed dark theme and native menu shortcut. Gameplay preferences never auto-enable.
local glassModeStatus="Native opaque monochrome"
Tabs.Settings:AddButton({Title="Reset Window Position",Description="Return the draggable interface to the center of the viewport.",ButtonText="RESET",Callback=function() Window:ResetPosition() end})
Tabs.Settings:AddParagraph({
    Title="XANDME / MONOCHROME",
    Content="Right Ctrl or − hides the menu without disabling features. Close unloads the entire hub and restores native controls. Features start OFF."
})
local manualCursor=false
local cursorModal=create("TextButton",Window.Root,{
    Name="XandMeCursorModal",Text="",Size=UDim2.fromOffset(1,1),
    Position=UDim2.fromOffset(0,0),BackgroundTransparency=1,
    TextTransparency=1,AutoButtonColor=false,Modal=true,Visible=true
})
local cursorRelease=create("TextButton",gui,{
    Name="XandMeManualCursor",Text="",Size=UDim2.fromOffset(1,1),
    BackgroundTransparency=1,TextTransparency=1,AutoButtonColor=false,
    Modal=true,Visible=false
})
local savedMouseBehavior=nil
local savedMouseIcon=nil
local function syncCursor()
    local open=Window.Root.Parent~=nil and Window.Screen.Parent~=nil and Window.Screen.Enabled and Window.Root.Visible
    local release=state.alive and (open or manualCursor)
    cursorModal.Visible=state.alive and open
    cursorRelease.Visible=state.alive and manualCursor and not open
    if release then
        if savedMouseBehavior==nil then
            savedMouseBehavior=UserInputService.MouseBehavior
            savedMouseIcon=UserInputService.MouseIconEnabled
        end
        UserInputService.MouseBehavior=Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled=true
    elseif savedMouseBehavior~=nil then
        if UserInputService.MouseBehavior==Enum.MouseBehavior.Default then
            UserInputService.MouseBehavior=savedMouseBehavior
        end
        if UserInputService.MouseIconEnabled==true then UserInputService.MouseIconEnabled=savedMouseIcon end
        savedMouseBehavior=nil
        savedMouseIcon=nil
    end
end
registerToggle(Tabs.Settings,"AntiAFK","Anti AFK",
    "User-supplied idle-event controller","antiAFK",function(v) setFeature("AntiAFK","antiAFK",v) end)
registerToggle(Tabs.Settings,"ReleaseCursor","Release Cursor Outside Menu",
    "Uses Roblox modal UI; OFF returns control to the native camera.",
    "manualCursor",function(v) manualCursor=v;syncCursor() end)
local menuScale=create("UIScale",Window.Root,{Scale=1})
local openTween=nil
local captureId=nil
local bindings={}
local keyRows={}
local safetyActionId="EmergencyDisable"
local safetyBusy=false
local emergencyDisable
local HttpService=game:GetService("HttpService")
local keyPath="VelionDistrict/xandme-keybinds.json"
local canSave=type(isfolder)=="function" and type(makefolder)=="function" and type(writefile)=="function" and type(readfile)=="function" and type(isfile)=="function"
local function keyAllowed(name)
    if type(name)~="string" or name=="RightControl" or name=="Unknown" or name=="Escape" or name=="Backspace" or name=="Delete" then return false end
    local ok,key=pcall(function() return Enum.KeyCode[name] end)
    return ok and key~=nil and key~=Enum.KeyCode.Unknown
end
local function saveBindings()
    if not canSave then return end
    pcall(function()
        if not isfolder("VelionDistrict") then makefolder("VelionDistrict") end
        writefile(keyPath,HttpService:JSONEncode(bindings))
    end)
end
local function refreshKeyRows()
    for id,row in pairs(keyRows) do
        local value=bindings[id] or "Unbound"
        row:SetDesc(captureId==id and "Press a key... Esc cancels / Backspace clears" or value)
        local toggle=toggles[id]
        if toggle and toggle.SetBindText then toggle:SetBindText(captureId==id and "Press key" or value) end
    end
end
if canSave then
    pcall(function()
        if not isfile(keyPath) then return end
        local data=HttpService:JSONDecode(readfile(keyPath))
        if type(data)~="table" then return end
        local used={}
        local ids=table.clone(toggleOrder)
        ids[#ids+1]=safetyActionId
        for _,id in ipairs(ids) do
            local name=data[id]
            if keyAllowed(name) and not used[name] then bindings[id]=name;used[name]=true end
        end
    end)
end
local keySection=Tabs.Keybinds:AddSection("Feature shortcuts")
keySection:AddParagraph({Title="Press to bind",Content="Click any row and press a keyboard key (including Numpad). Esc cancels; Backspace/Delete clears. Right Ctrl is reserved."})
for _,id in ipairs(toggleOrder) do
    local featureId=id
    local function beginCapture() captureId=featureId;refreshKeyRows() end
    toggles[featureId]:SetBindCallback(beginCapture)
    keyRows[featureId]=keySection:AddButton({
        Title=toggleTitles[featureId],ButtonText="BIND",
        Description=bindings[featureId] or "Unbound",
        Callback=beginCapture
    })
end
refreshKeyRows()
toggleTitles[safetyActionId]="Emergency Disable"
keyRows[safetyActionId]=keySection:AddButton({
    Title="Emergency Disable",ButtonText="BIND",
    Description=bindings[safetyActionId] or "Unbound",
    Callback=function() captureId=safetyActionId;refreshKeyRows() end
})
keySection:AddButton({Title="Clear all shortcuts",Description="Keeps Right Ctrl reserved.",Callback=function()
    table.clear(bindings);captureId=nil;saveBindings();refreshKeyRows()
end})
connect(UserInputService.InputBegan,function(input,processed)
    if not state.alive or input.UserInputType~=Enum.UserInputType.Keyboard then return end
    local name=input.KeyCode.Name
    if captureId then
        if name=="RightControl" then captureId=nil;refreshKeyRows();return end
        if name=="Escape" then captureId=nil;refreshKeyRows();return end
        if name=="Backspace" or name=="Delete" then
            bindings[captureId]=nil;captureId=nil;saveBindings();refreshKeyRows();return
        end
        if not keyAllowed(name) then return end
        for id,existing in pairs(bindings) do
            if id~=captureId and existing==name then
                Native:Notify({Title="Shortcut conflict",Content="Already assigned to "..toggleTitles[id],Duration=3})
                return
            end
        end
        bindings[captureId]=name
        captureId=nil
        saveBindings();refreshKeyRows()
        return -- assigning a key does not activate its feature
    end
    if processed or UserInputService:GetFocusedTextBox() or name=="RightControl" then return end
    if bindings[safetyActionId]==name and emergencyDisable then emergencyDisable();return end
    if safetyBusy then return end
    for id,key in pairs(bindings) do
        if key==name and toggles[id] then toggles[id]:SetValue(not toggles[id].Value);return end
    end
    if state.fovHotkeys then
        if name=="X" or name=="Z" then
            fovSlider:SetValue(math.clamp(state.fov+(name=="X" and state.fovStep or -state.fovStep),70,118))
        elseif name=="V" then toggles.CustomFov:SetValue(not toggles.CustomFov.Value) end
    end
end)
connect(Window.Root:GetPropertyChangedSignal("Visible"),function()
    local ok,err=pcall(function()
        if not Window.Root.Visible then captureId=nil;refreshKeyRows() end
        if openTween then openTween:Cancel() end
        if Window.Root.Visible and Window:MotionDuration()>0 then
            menuScale.Scale=.96
            openTween=TweenService:Create(menuScale,TweenInfo.new(Window:MotionDuration(),Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Scale=1})
            openTween:Play()
        else menuScale.Scale=1 end
    end)
    if not ok then runtimeLog.record("menu animation",err);pcall(function() menuScale.Scale=1 end) end
    ok,err=pcall(syncCursor)
    if not ok then runtimeLog.record("cursor",err) end
end)
-- Revalidate only our UI after lobby/round transitions. Do not modify game UI.
local menuCursorBinding="VelionMenuCursor_"..player.UserId
local function recoverMenu()
    if not state.alive then return end
    local currentGui=player:FindFirstChildOfClass("PlayerGui")
    if not currentGui then return end
    local ok,err=pcall(function()
        if Window.Screen.Parent~=currentGui then Window.Screen.Parent=currentGui end
        if gui.Parent~=currentGui then gui.Parent=currentGui end
        Window.Screen.Enabled=true
        gui.Enabled=true
        Window.Screen.ResetOnSpawn=false
        gui.ResetOnSpawn=false
        Window.Screen.DisplayOrder=10000
        gui.DisplayOrder=9999
        if Window.Root.Parent~=Window.Screen then Window.Root.Parent=Window.Screen end
        syncCursor()
    end)
    if not ok then runtimeLog.record("lobby UI recovery",err) end
end
local function queueMenuRecovery()
    task.defer(recoverMenu)
    task.delay(.35,recoverMenu)
    task.delay(1,recoverMenu)
end
connect(player.CharacterAdded,queueMenuRecovery)
connect(player.CharacterRemoving,queueMenuRecovery)
connect(player:GetPropertyChangedSignal("Team"),queueMenuRecovery)
connect(player.ChildAdded,function(child)
    if child:IsA("PlayerGui") then queueMenuRecovery() end
end)
local lastMenuRecovery=0
connect(RunService.Heartbeat,function()
    if not state.alive then return end
    local now=os.clock()
    if now-lastMenuRecovery<.5 then return end
    lastMenuRecovery=now
    if not Window.Screen.Parent or not Window.Screen.Enabled or not gui.Parent or not gui.Enabled then recoverMenu() end
end)
RunService:BindToRenderStep(menuCursorBinding,Enum.RenderPriority.Last.Value+5,function()
    if not state.alive then return end
    if Window.Root.Visible and Window.Screen.Parent and Window.Screen.Enabled or manualCursor then
        if UserInputService.MouseEnabled then
            if UserInputService.MouseBehavior~=Enum.MouseBehavior.Default then
                savedMouseBehavior=UserInputService.MouseBehavior
            end
            if not UserInputService.MouseIconEnabled then savedMouseIcon=false end
            syncCursor()
        end
    end
end)
local function stopCursor()
    manualCursor=false
    state.manualCursor=false
    if openTween then openTween:Cancel() end
    syncCursor()
end
local safetySection=Tabs.Settings:AddSection("Session Safety")
local safetyStatus=safetySection:AddParagraph({Title="Session status",Content="Manual recovery controls only. No moderator detection."})
local function restoreNativeControls(closeMenu)
    local failures={}
    local function attempt(name,fn)
        local ok,err=pcall(fn)
        if not ok then failures[#failures+1]=name..": "..tostring(err):sub(1,100) end
    end
    for _,id in ipairs({"CustomFov","SmoothCamera","SmoothZoom","MoonwalkAD","NoCollisionPlayer","Speed","NoSlow","NoFall","FastVaultAssist","ReleaseCursor"}) do
        local toggle=toggles[id]
        if toggle then
            state[toggleStateKeys[id]]=false
            attempt(id,function() toggle:SetValue(false) end)
        end
    end
    attempt("camera",cameraController.shutdown)
    attempt("moonwalk",function() setMoonwalk(false) end)
    attempt("collision",function() setNoClip(false) end)
    attempt("player collision",function() playerCollision.setEnabled(false) end)
    attempt("speed",function() setSpeed(false) end)
    manualCursor=false
    state.manualCursor=false
    if closeMenu then attempt("menu",function() if Window.Root.Visible then Window:Minimize() end end) end
    attempt("cursor",stopCursor)
    return failures
end
emergencyDisable=function()
    if not state.alive or safetyBusy then return end
    safetyBusy=true
    captureId=nil
    local failures={}
    local function attempt(name,fn)
        local ok,err=pcall(fn)
        if not ok then failures[#failures+1]=name..": "..tostring(err):sub(1,100) end
    end
    -- Reset registered feature state before callbacks; cleanup is independent of UI success.
    for _,id in ipairs(toggleOrder) do
        if toggleStateKeys[id] then state[toggleStateKeys[id]]=false end
    end
    state.roleTracking=false
    state.objectiveESP=false
    state.objectLabels=false
    state.objectHighlight=false
    state.generatorProgressESP=false
    state.sceneBlur=false
    for _,id in ipairs(toggleOrder) do
        attempt(id,function() toggles[id]:SetValue(false) end)
    end
    scanGeneration+=1
    attempt("watchers",stopSourceWatchers)
    attempt("object visuals",clearObjectives)
    state.scanProgress="Disabled"
    attempt("player visuals",function()
        for other in pairs(playerVisuals) do removePlayerVisual(other) end
    end)
    alert.Visible=false
    state.inputStatus="Disabled manually"
    userActions.stop()
    attempt("lighting",updateLighting)
    for _,err in ipairs(restoreNativeControls(true)) do failures[#failures+1]=err end
    local message=#failures==0 and "Feature reset requested; native controls restored where supported." or ("Recovery errors: "..table.concat(failures," | "))
    attempt("keybind display",refreshKeyRows)
    attempt("status",function() safetyStatus:SetDesc(message) end)
    safetyBusy=false
    if #failures>0 then warn("[XandMe Safety] "..table.concat(failures," | ")) end
end
safetySection:AddButton({Title="Emergency Disable",Description="Manually turn features off and return to native controls. Your key assignments are kept.",Callback=emergencyDisable})
safetySection:AddButton({Title="Restore Native Controls",Description="Disable camera and movement overrides and close the menu.",Callback=function()
    local failures=restoreNativeControls(true)
    safetyStatus:SetDesc(#failures==0 and "Native control restoration requested." or table.concat(failures," | "))
end})
-- Diagnostics use only this interface's counters and errors.
local diagnosticSection=Tabs.Diagnostics:AddSection("Runtime Diagnostics")
local diagnosticStatus=diagnosticSection:AddParagraph({Title="Runtime Diagnostics",Content="Waiting for local sample..."})
local diagnosticErrors=diagnosticSection:AddParagraph({Title="Local UI Error Log",Content="No local UI errors recorded."})
local function refreshDiagnostics()
    if not state.alive or not Window.Root.Visible then return end
    local count=0
    for _,connection in ipairs(connections) do if connection.Connected then count+=1 end end
    local memory="Unavailable"
    local ok,kb=pcall(function() return collectgarbage("count") end)
    if ok and type(kb)=="number" then memory=string.format("%.1f MiB (Lua heap)",kb/1024) end
    local rows=0
    for _ in pairs(keyRows) do rows+=1 end
    local assigned=0
    for _ in pairs(bindings) do assigned+=1 end
    diagnosticStatus:SetDesc(string.format("Uptime: %.0fs | FPS: %d\nLua memory: %s\nTracked connections: %d | shortcut rows: %d | assigned: %d\nUI errors: %d | retained records: %d",os.clock()-runtimeLog.started,state.fps,memory,count,rows,assigned,runtimeLog.total,#runtimeLog.entries))
    diagnosticErrors:SetDesc(runtimeLog.snapshot())
end
diagnosticSection:AddButton({Title="Reset UI Presentation",Description="Cancel the menu animation, reset scale, cancel key capture and refresh cursor state. Does not change gameplay.",Callback=function()
    local ok,err=pcall(function()
        if openTween then openTween:Cancel();openTween=nil end
        menuScale.Scale=1
        captureId=nil
        refreshKeyRows()
        syncCursor()
    end)
    if not ok then runtimeLog.record("UI presentation",err) end
    pcall(refreshDiagnostics)
end})
diagnosticSection:AddButton({Title="Clear Diagnostic Log",Description="Clear only the local UI error history.",Callback=function()
    runtimeLog.clear()
    pcall(refreshDiagnostics)
end})
connect(RunService.Heartbeat,function()
    if not state.alive or not Window.Root.Visible then return end
    local now=os.clock()
    if now-runtimeLog.lastUpdate<1 then return end
    runtimeLog.lastUpdate=now
    local ok,err=pcall(refreshDiagnostics)
    if not ok then runtimeLog.record("diagnostic display",err) end
    local okCamera,cameraText=pcall(cameraController.status)
    if not okCamera then
        runtimeLog.record("camera status",cameraText)
        cameraText="Camera status unavailable. See Runtime Diagnostics."
    end
    local okDisplay,displayErr=pcall(function() cameraStatusBox:SetDesc(cameraText) end)
    if not okDisplay then runtimeLog.record("camera status display",displayErr) end
end)
-- Use the real logo when the owner supplies a published Roblox image asset ID.
-- A typographic fallback is intentional; no fabricated asset ID.
local function playIntro()
    local intro=create("CanvasGroup",gui,{
        Name="XandMeIntro",Size=UDim2.fromScale(1,1),
        BackgroundColor3=Color3.fromRGB(5,5,5),BackgroundTransparency=0,
        GroupTransparency=0,ZIndex=100
    })
    local asset=environment.XandMeLogoAssetId
    local rawId=type(asset)=="number" and tostring(asset) or type(asset)=="string" and asset or ""
    local id=rawId:match("^rbxassetid://(%d+)$") or rawId:match("^(%d+)$")
    local mark
    if id then
        mark=create("ImageLabel",intro,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.46),Size=UDim2.fromScale(.46,.32),BackgroundTransparency=1,Image="rbxassetid://"..id,ScaleType=Enum.ScaleType.Fit,ImageTransparency=1,ZIndex=101})
        TweenService:Create(mark,TweenInfo.new(.45),{ImageTransparency=0}):Play()
    else
        mark=create("TextLabel",intro,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.46),Size=UDim2.fromScale(.82,.23),BackgroundTransparency=1,Text="XandMe.",Font=Enum.Font.GothamMedium,TextScaled=true,TextColor3=Color3.fromRGB(245,245,245),TextTransparency=1,ZIndex=101})
        create("UITextSizeConstraint",mark,{MaxTextSize=72})
        TweenService:Create(mark,TweenInfo.new(.45),{TextTransparency=0}):Play()
    end
    create("TextLabel",intro,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.64),Size=UDim2.fromOffset(260,20),BackgroundTransparency=1,Text="M O N O C H R O M E",Font=Enum.Font.Gotham,TextSize=11,TextColor3=Color3.fromRGB(155,155,155),ZIndex=101})
    local line=create("Frame",intro,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.70),Size=UDim2.fromOffset(0,1),BackgroundColor3=Color3.fromRGB(245,245,245),BorderSizePixel=0,ZIndex=101})
    TweenService:Create(line,TweenInfo.new(1.05,Enum.EasingStyle.Quint),{Size=UDim2.fromOffset(125,1)}):Play()
    task.delay(1.2,function()
        if not state.alive or not intro.Parent then return end
        local fade=TweenService:Create(intro,TweenInfo.new(.48,Enum.EasingStyle.Quad),{GroupTransparency=1})
        fade:Play()
        connect(fade.Completed,function()
            if intro.Parent then intro:Destroy() end
        end)
    end)
end
syncCursor()

Tabs.Settings:AddButton({
    Title="Unload Velion Hub",
    Description="Disconnect features and close the native window",
    Callback=function() Window:Close() end
})
-- Native preferences: persist only non-toggle values. Features always start OFF.
do
    local configStatusBox=Tabs.Settings:AddParagraph({
        Title="Preferences",Content=canSave and "Local keybind and preference storage available." or "Local storage unavailable; settings apply to this session only."
    })
    local prefPath="VelionDistrict/xandme-preferences.json"
    local function savePreferences()
        if not canSave then return end
        local ok,err=pcall(function()
            local data={}
            for id,obj in pairs(controls) do
                if obj.Type=="Slider" or obj.Type=="Dropdown" then data[id]=obj.Value
                elseif obj.Type=="Colorpicker" then
                    local c=obj.Value
                    data[id]=string.format("#%02X%02X%02X",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5))
                end
            end
            if not isfolder("VelionDistrict") then makefolder("VelionDistrict") end
            writefile(prefPath,HttpService:JSONEncode(data))
        end)
        configStatusBox:SetDesc(ok and "Preferences saved. Feature toggles were not saved." or "Save failed: "..tostring(err):sub(1,120))
    end
    local function loadPreferences()
        if not canSave then return end
        local ok,err=pcall(function()
            if not isfile(prefPath) then return end
            local data=HttpService:JSONDecode(readfile(prefPath))
            if type(data)~="table" then return end
            for id,obj in pairs(controls) do
                local v=data[id]
                -- Migrate only previous stock role colors, preserving other custom colors.
                if id=="SurvivorColor" and type(v)=="string" and v:upper()=="#4EADFC" then v="#46EB78" end
                if id=="KillerColor" and type(v)=="string" and v:upper()=="#FF505B" then v="#FF2D37" end
                if obj.Type=="Slider" and type(v)=="number" then obj:SetValue(v)
                elseif (obj.Type=="Dropdown" or obj.Type=="Colorpicker") and type(v)=="string" then obj:SetValue(v) end
            end
        end)
        if not ok then configStatusBox:SetDesc("Load failed: "..tostring(err):sub(1,120)) end
    end
    Tabs.Settings:AddButton({Title="Save Preferences",Description="Save color, slider and dropdown values, not feature ON/OFF state.",ButtonText="SAVE",Callback=savePreferences})
    Tabs.Settings:AddButton({Title="Load Preferences",Description="Reload saved visual preferences only.",ButtonText="LOAD",Callback=loadPreferences})
    loadPreferences()
    local status=Tabs.Diagnostics:AddParagraph({Title="Native UI health",Content="Static interface setup complete; Roblox runtime is not verified."})
    Tabs.Diagnostics:AddButton({
        Title="Check UI Registration",Description="Count native tabs and controls without enabling any feature.",ButtonText="CHECK",
        Callback=function()
            local count,optionCount=0,0
            for _ in pairs(toggles) do count+=1 end
            for _ in pairs(controls) do optionCount+=1 end
            status:SetDesc(string.format("%d tabs | %d toggles | %d settings | Native monochrome",#Window.Tabs,count,optionCount))
        end
    })
end
Window:SelectTab(1)
Native:Notify({Title="XandMe Native",Content="Right Ctrl: menu. All features start OFF.",Duration=4})

local function estimateNextKiller()
    local candidates=Players:GetPlayers()
    table.sort(candidates,function(a,b)
        local ax=gameValue(a,"AllowKiller")==true
        local bx=gameValue(b,"AllowKiller")==true
        if ax~=bx then return ax end
        return (tonumber(gameValue(a,"KillerChance")) or 0)>
            (tonumber(gameValue(b,"KillerChance")) or 0)
    end)
    return candidates[1] and candidates[1].DisplayName or "unknown"
end
local function checkSkillUi()
    local prompt=playerGui:FindFirstChild("SkillCheckPromptGui")
    local check=prompt and prompt:FindFirstChild("Check")
    if not check then return "Skill Check: UI not found" end
    if not check.Visible then return "Skill Check: inactive" end
    local line=check:FindFirstChild("Line")
    local goal=check:FindFirstChild("Goal")
    if not line or not goal or not line:IsA("GuiObject")
        or not goal:IsA("GuiObject") then
        return "Skill Check: Line/Goal missing"
    end
    local current=line.Rotation%360
    local startAngle=(goal.Rotation+101)%360
    local endAngle=(goal.Rotation+115)%360
    local hit=(startAngle>endAngle)
        and (current>=startAngle or current<=endAngle)
        or (current>=startAngle and current<=endAngle)
    return string.format("Skill Check: %s\nangle %.0f / goal %.0f",
        hit and "TARGET WINDOW" or "outside",current,goal.Rotation%360)
end





-- Polling gameplay data at 4 Hz; UI paragraphs at 2 Hz.
-- FPS sample uses the existing Heartbeat connection (no extra render loop).
local lastTick=0
local lastUI=-1e9
local frameCounter=0
local fpsFrom=os.clock()
connect(RunService.Heartbeat,function()
    if not state.alive then return end
    frameCounter+=1
    local now=os.clock()
    if now-fpsFrom>=1 then
        state.fps=math.floor(frameCounter/math.max(.001,now-fpsFrom)+.5)
        fpsFrom=now
        frameCounter=0
    end
    if now-lastTick<.25 then return end
    lastTick=now
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local closest=math.huge
    local killerName=""
    local list=Players:GetPlayers()
    local knownRoles=0
    state.abilitySignalsObserved=0
    for _,other in ipairs(list) do
        if other~=player then
            local role="Unknown"
            if state.playerESP or state.killerAlert or state.abilityNotify or state.roleTracking then
                role=monitorPlayerRole(other,now)
                if state.abilityNotify then monitorKillerAbility(other,role,now) end
            end
            if role~="Unknown" then knownRoles+=1 end
            if state.playerESP then ensurePlayerVisual(other)
            elseif playerVisuals[other] then removePlayerVisual(other) end
            if state.killerAlert and root then
                if role=="Killer" then
                    local target=other.Character and
                        other.Character:FindFirstChild("HumanoidRootPart")
                    if target then
                        local d=(root.Position-target.Position).Magnitude
                        if d<closest then closest=d;killerName=other.DisplayName end
                    end
                end
            end
        end
    end
    do
        local seen={}
        state.npcFound=0
        state.npcVisible=0
        if state.npcESP then
            for model in pairs(npcDebug.collect(now)) do
                seen[model]=true
                state.npcFound+=1
                ensurePlayerVisual(model)
                if playerVisuals[model] then state.npcVisible+=1 end
            end
        end
        for subject in pairs(playerVisuals) do
            if subject:IsA("Model") and not seen[subject] then removePlayerVisual(subject) end
        end
    end
    state.trackedPlayers=#list-1
    state.unknownRoles=math.max(0,state.trackedPlayers-knownRoles)
    refreshObjectiveVisibility()
    local danger=state.killerAlert and closest<99
    alert.Visible=danger
    alert.Text=danger and ("KILLER NEARBY: "..killerName
        .." ("..math.floor(closest).." studs)") or ""
    alert.TextColor3=espColors.Killer
    if now-lastUI<.50 then return end
    lastUI=now
    local total=#list
    local near=danger and (killerName.." - "..math.floor(closest).." studs")
        or "Not detected / beyond 99 studs"
    local msg=total.." players  |  "..state.identifiedObjectives.." map objects"
    statusMain:SetDesc(msg)
    statusKiller:SetDesc(near)
    local team=player.Team and player.Team.Name:lower() or ""
    local lobby=(team:find("lobby",1,true)
        or team:find("spectator",1,true))~=nil
    statusNext:SetDesc(state.nextKiller
        and (lobby and estimateNextKiller() or "Available while in lobby")
        or "Disabled")
    local skill=state.skillMonitor and checkSkillUi() or "Monitor disabled"
    statusSkill:SetDesc(skill)
    objectStatus:SetDesc(state.scanProgress..
        " | "..state.identifiedObjectives.." cached objectives")
    itemInfo:SetDesc("World item markers: "..state.worldItemsFound..
        " | Character equipped Tool names: "..
        (state.survivorItemsESP and "ON" or "OFF")..
        " | No access to unreplicated inventories")
    progressStatus:SetDesc("Units: "..state.progressScale..
        " | Unknown/ambiguous visible generators: "..state.progressUnknown..
        " | Percentages are shown only with recognized numeric scales")
    abilityStatus:SetDesc(state.abilityLast..
        " | Observed ability signals: "..state.abilitySignalsObserved..
        " | Notifications: "..state.abilityNotificationCount)
    roleStatus:SetDesc("Tracked: "..state.trackedPlayers..
        " | Unknown: "..state.unknownRoles..
        " | Role changes: "..state.roleTransitions..
        " | Latest: "..state.lastRoleTransition)
    perfStatus:SetDesc(string.format(
        "Map: %s | Interactables: %s | scan: %d ms\n"
        .."Scanned Map: %d / Interactables: %d | cache: %d\n"
        .."Labels: %d/%d | highlights: %d/%d | FPS: %d",
        currentMap and currentMap.Name or "not loaded",
        activeInteractables and activeInteractables.Name or "not loaded",
        state.scanDurationMs,state.scanMapCount,
        state.scanInteractableCount,state.scanCandidates,
        state.visibleLabels,state.maxWorldLabels,
        state.visibleHighlights,state.maxWorldHighlights,state.fps))
    skillStatus:SetDesc(skill)
    inputStatus:SetDesc(state.inputStatus)
    qaStatus:SetDesc("Generator: "..state.skillQAStatus)
    parryStatusBox:SetDesc("Parry: "..state.parryQAStatus)
    npcStatus:SetDesc(state.npcESP and string.format("%s | detected: %d | marked: %d",RunService:IsStudio() and "Studio rig discovery" or "Tagged NPCs",state.npcFound,state.npcVisible) or "OFF")
    moonwalkStatusBox:SetDesc(state.moonwalkStatus)
    collisionStatusBox:SetDesc(state.playerCollisionStatus)
    fallStatusBox:SetDesc(Features:FallStatus())
    vaultStatusBox:SetDesc(state.fastVaultStatus)
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local velocity=root and root:IsA("BasePart") and root.AssemblyLinearVelocity or Vector3.zero
    local horizontal=Vector3.new(velocity.X,0,velocity.Z).Magnitude
    local pingText="unavailable"
    local pingOK,ping=pcall(function() return player:GetNetworkPing() end)
    if pingOK and type(ping)=="number" then pingText=string.format("%.0f ms (one-way estimate)",ping*1000) end
    movementDiagnostics:SetDesc(string.format("FPS: %d | Network: %s\nNative WalkSpeed: %.1f | Horizontal velocity: %.1f studs/s\nPlayer collision: "..state.playerCollisionStatus.."",state.fps,pingText,hum and hum.WalkSpeed or 0,horizontal))
end)

-- Existing session event cleanup.
connect(Players.PlayerRemoving,function(leaving)
    removePlayerVisual(leaving)
    roleCache[leaving]=nil
    abilityCache[leaving]=nil
end)
connect(Lighting.ChildAdded,function()
    if state.alive and (state.fullbright or state.noFog) then
        task.defer(function()
            if state.alive and (state.fullbright or state.noFog) then updateLighting() end
        end)
    end
end)

local function cleanup()
    if not state.alive then return end
    state.alive=false
    local restoreLighting=state.fullbright or state.noFog
    for _,key in pairs(toggleStateKeys) do state[key]=false end
    local function attempt(name,fn)
        local ok,err=pcall(fn)
        if not ok then
            runtimeLog.record("cleanup / "..name,err)
            warn("[XandMe cleanup] "..name..": "..tostring(err))
        end
    end
    attempt("moonwalk",function() setMoonwalk(false) end)
    attempt("user actions",userActions.stop)
    npcDebug.reset()
    state.objectiveESP=false
    scanGeneration+=1
    attempt("source watchers",stopSourceWatchers)
    for _,conn in ipairs(connections) do
        attempt("disconnect",function() conn:Disconnect() end)
    end
    table.clear(connections)
    for other in pairs(playerVisuals) do
        attempt("player visual",function() removePlayerVisual(other) end)
    end
    for obj,item in pairs(objectiveVisuals) do
        if item.gui then attempt("object label",function() item.gui:Destroy() end) end
        if item.highlight then attempt("object highlight",function() item.highlight:Destroy() end) end
        objectiveVisuals[obj]=nil
    end
    attempt("collision",function() setNoClip(false) end)
    attempt("player collision",function() playerCollision.setEnabled(false) end)
    state.fullbright=false
    state.noFog=false
    if restoreLighting then attempt("lighting",updateLighting) end
    attempt("feature module",function() Features:Destroy() end)
    attempt("camera",cameraController.shutdown)
    attempt("menu cursor binding",function() RunService:UnbindFromRenderStep(menuCursorBinding) end)
    attempt("cursor",stopCursor)
    attempt("crosshair",function() state.crosshair=false;crosshairUI.update();vaultHud.Visible=false end)
    attempt("overlay",function() gui:Destroy() end)
    attempt("interface",function() Native:Destroy() end)
    if environment.VelionVDCleanup==cleanup then
        environment.VelionVDCleanup=nil
    end
end
environment.VelionVDCleanup=cleanup
playIntro()
print("[XandMe V5.5.0] Monochrome Pro UI; gameplay controllers unchanged; Roblox runtime not tested.")
