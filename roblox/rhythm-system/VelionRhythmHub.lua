-- Velion Rhythm Hub V1.1 | native UI, five-lane GUI rhythm prototype
-- For local testing in experiences where automation is permitted.
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local Run = game:GetService('RunService')
local Tween = game:GetService('TweenService')
local player = Players.LocalPlayer
if game.PlaceId ~= 92723157678288 then warn('[Velion Rhythm] Unsupported place'); return end
local pg = player:WaitForChild('PlayerGui')
local previous = pg:FindFirstChild('VelionRhythmHub')
if previous then previous:Destroy() end
local C = {bg=Color3.fromRGB(7,7,7), side=Color3.fromRGB(12,12,12), row=Color3.fromRGB(21,21,21), button=Color3.fromRGB(32,32,32), border=Color3.fromRGB(49,49,49), text=Color3.fromRGB(245,245,245), muted=Color3.fromRGB(165,165,165), green=Color3.fromRGB(126,222,167), red=Color3.fromRGB(249,90,113)}
local cfg = {enabled=false, lead=15, window=12, tap=25, hold=false, keys={}}
local names={'1','2','3','4','5'}
local keyCodes={}
local colorNames={HIJAU=1,GREEN=1,MERAH=2,RED=2,KUNING=3,YELLOW=3,BIRU=4,BLUE=4,ORANYE=5,ORANGE=5}
local aliases={['0']='Zero',['1']='One',['2']='Two',['3']='Three',['4']='Four',['5']='Five',['6']='Six',['7']='Seven',['8']='Eight',['9']='Nine'}
local keyLookup={}
for _,key in ipairs(Enum.KeyCode:GetEnumItems()) do
    if key~=Enum.KeyCode.Unknown then keyLookup[key.Name:upper()]=key end
end
local function parseKey(text)
    text=text:upper():match('^%s*(.-)%s*
local laneColors={Color3.fromRGB(80,180,95),Color3.fromRGB(215,70,70),Color3.fromRGB(220,190,55),Color3.fromRGB(75,150,220),Color3.fromRGB(235,135,55)}
local connections={}
local alive=true
local function connect(signal,fn)
    local c=signal:Connect(fn); connections[#connections+1]=c; return c
end
local function new(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=parent; return o
end
local function decorate(o,radius)
    new('UICorner',o,{CornerRadius=UDim.new(0,radius or 7)})
    new('UIStroke',o,{Color=C.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    return o
end
local function label(p,t,x,y,w,h,size,color)
    return new('TextLabel',p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,Text=t,TextSize=size or 13,Font=Enum.Font.Gotham,TextColor3=color or C.text,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
end
local function button(p,t,x,y,w,h,fn)
    local b=decorate(new('TextButton',p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.button,BorderSizePixel=0,Text=t,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.text}))
    if fn then connect(b.Activated,fn) end; return b
end
local gui=new('ScreenGui',pg,{Name='VelionRhythmHub',ResetOnSpawn=false,DisplayOrder=10000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local root=decorate(new('Frame',gui,{Position=UDim2.new(.5,-260,.5,-170),Size=UDim2.fromOffset(520,340),BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true}),10)
local header=new('Frame',root,{Size=UDim2.new(1,0,0,48),BackgroundColor3=C.side,BorderSizePixel=0,Active=true})
label(header,'VELION  /  RHYTHM HUB',14,4,260,23,15)
label(header,'XANDME  •  V1.1',14,26,220,16,10,C.muted)
local badge=label(header,'OFF',322,8,65,32,12,C.red)
local sidebar=new('Frame',root,{Position=UDim2.fromOffset(0,48),Size=UDim2.new(0,130,1,-48),BackgroundColor3=C.side,BorderSizePixel=0})
local body=new('Frame',root,{Position=UDim2.fromOffset(142,60),Size=UDim2.new(1,-154,1,-72),BackgroundTransparency=1})
local pages,nav={},{}
for i,name in ipairs({'Home','Timing','Keybinds'}) do
    local p=new('Frame',body,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=i==1})
    pages[name]=p
    nav[name]=button(sidebar,name,8,12+(i-1)*40,114,32,function()
        for n,page in pairs(pages) do page.Visible=n==name end
        for n,b in pairs(nav) do b.BackgroundColor3=n==name and C.border or C.button end
    end)
end
nav.Home.BackgroundColor3=C.border
label(sidebar,'NATIVE UI',12,150,108,22,10,C.muted)
local home=pages.Home
label(home,'Rhythm engine',0,0,340,26,19)
local auto=button(home,'Auto Play  |  OFF',0,38,354,38)
local hold=button(home,'Auto Hold  |  OFF (experimental)',0,84,354,34)
local status=label(home,'Waiting for rhythm UI',0,125,354,40,12,C.muted)
local counts=label(home,'Lanes: 0/5   |   Notes: 0   |   Inputs: 0',0,171,354,24,11,C.muted)
local lamps={}
for i,name in ipairs(names) do
    local l=decorate(new('TextLabel',home,{Position=UDim2.fromOffset((i-1)*72,211),Size=UDim2.fromOffset(62,36),BackgroundColor3=C.row,Text=name,Font=Enum.Font.GothamBold,TextSize=15,TextColor3=laneColors[i],BorderSizePixel=0}))
    lamps[i]=l
end
local collapsed=false
local mini
local anim
local function setCollapsed(v)
    collapsed=v; sidebar.Visible=not v; body.Visible=not v
    mini.Text=v and '+' or '-'
    if anim then anim:Cancel() end
    anim=Tween:Create(root,TweenInfo.new(.14),{Size=UDim2.fromOffset(520,v and 48 or 340)})
    anim:Play()
end
mini=button(header,'-',430,9,32,30,function() setCollapsed(not collapsed) end)
local close=button(header,'×',470,9,36,30)
-- Drag from the title bar; window position remains independent of gameplay.
local dragStart,dragOrigin
connect(header.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then dragStart=input.Position; dragOrigin=root.Position end
end)
connect(UIS.InputChanged,function(input)
    if dragStart and input.UserInputType==Enum.UserInputType.MouseMovement then
        local d=input.Position-dragStart
        root.Position=UDim2.new(dragOrigin.X.Scale,dragOrigin.X.Offset+d.X,dragOrigin.Y.Scale,dragOrigin.Y.Offset+d.Y)
    end
end)
connect(UIS.InputEnded,function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 then dragStart=nil end end)
local timing=pages.Timing
label(timing,'Timing calibration',0,0,354,26,19)
local refreshTiming
local function adjust(field,delta)
    local bounds={lead={-150,150},window={4,40},tap={10,100}}
    cfg[field]=math.clamp(cfg[field]+delta,bounds[field][1],bounds[field][2]); refreshTiming()
end
local values={}
for i,item in ipairs({{'lead','Latency offset','ms',5},{'window','Hit window','px',2},{'tap','Tap duration','ms',5}}) do
    local field,title,unit,step=table.unpack(item)
    local y=36+(i-1)*52
    label(timing,title,0,y,158,32,13)
    button(timing,'-',164,y,38,32,function() adjust(field,-step) end)
    values[field]=label(timing,'',208,y,87,32,12,C.text)
    values[field].TextXAlignment=Enum.TextXAlignment.Center
    button(timing,'+',302,y,50,32,function() adjust(field,step) end)
end
refreshTiming=function()
    values.lead.Text=cfg.lead..' ms'; values.window.Text=cfg.window..' px'; values.tap.Text=cfg.tap..' ms'
end
refreshTiming()
button(timing,'Reset timing',0,200,354,34,function() cfg.lead=15; cfg.window=12; cfg.tap=25; refreshTiming() end)
local kb=pages.Keybinds
label(kb,'Feature shortcuts',0,0,354,26,19)
local captures,waiting={},nil
local function refreshKeys()
    for k,b in pairs(captures) do b.Text=waiting==k and 'Press a key...' or (cfg.keys[k] and cfg.keys[k].Name or 'Unassigned') end
end
for i,item in ipairs({{'menu','Minimize / restore'},{'play','Auto Play'},{'earlier','Earlier +5 ms'},{'later','Later -5 ms'}}) do
    local id,title=table.unpack(item); local y=36+(i-1)*45
    label(kb,title,0,y,180,32,13)
    captures[id]=button(kb,'',190,y,164,32,function() waiting=id; refreshKeys() end)
end
local keyHint=label(kb,'Click to assign. Esc cancels; Backspace clears.',0,219,354,30,11,C.muted)
refreshKeys()
-- Input adapter. Internal input may not be available in a given client.
local vim
pcall(function() vim=game:GetService('VirtualInputManager') end)
local pressed={}
local inputCount=0
local lastError=nil
local function send(index,down)
    if not vim then return false,'VirtualInputManager unavailable' end
    if not keyCodes[index] then return false,'Lane key unavailable' end
    return pcall(function() vim:SendKeyEvent(down,keyCodes[index],false,game) end)
end
local function release(index)
    if pressed[index] then send(index,false); pressed[index]=nil end
    lamps[index].BackgroundColor3=C.row
end
local function releaseAll() for i=1,5 do release(i) end end
local tracks={}
local candidates={}
local lanes=nil
local laneRoot=nil
local lastScan=-math.huge
local function updateState()
    auto.Text='Auto Play  |  '..(cfg.enabled and 'ON' or 'OFF'); auto.TextColor3=cfg.enabled and C.green or C.text
    badge.Text=cfg.enabled and 'ON' or 'OFF'; badge.TextColor3=cfg.enabled and C.green or C.red
    hold.Text='Auto Hold  |  '..(cfg.hold and 'ON' or 'OFF')..' (experimental)'
    hold.TextColor3=cfg.hold and C.green or C.text
end
local function setEnabled(v)
    cfg.enabled=v; lastError=nil; tracks={}; candidates={}; lastScan=-math.huge
    if not v then releaseAll() end
    updateState()
end
connect(auto.Activated,function() setEnabled(not cfg.enabled) end)
connect(hold.Activated,function() cfg.hold=not cfg.hold; releaseAll(); updateState() end)
local function visible(o)
    while o and o~=pg do
        if o:IsA('GuiObject') and not o.Visible then return false end
        if o:IsA('ScreenGui') and not o.Enabled then return false end
        o=o.Parent
    end
    return o==pg
end
local function center(o) return o.AbsolutePosition+o.AbsoluteSize/2 end
local function screen(o) return o:FindFirstAncestorWhichIsA('ScreenGui') end
-- Infer five lane keys from visible colour captions and nearby key labels.
local function scan()
    local groups={}
    for _,o in ipairs(pg:GetDescendants()) do
        if (o:IsA('TextLabel') or o:IsA('TextButton')) and not o:IsDescendantOf(gui) and visible(o) then
            local t=o.Text:upper():match('^%s*(.-)%s*$')
            local sc=screen(o)
            if sc then
                local idx=colorNames[t]
                local key=not idx and parseKey(t) or nil
                if idx or key then
                    groups[sc]=groups[sc] or {colors={},keys={}}
                    local g=groups[sc]
                    if idx then
                        g.colors[idx]=g.colors[idx] or {}
                        table.insert(g.colors[idx],o)
                    elseif key then
                        table.insert(g.keys,{object=o,key=key})
                    end
                end
            end
        end
    end
    local best,bestRoot,bestKeys,bestScore=nil,nil,nil,math.huge
    for sc,g in pairs(groups) do
        if g.colors[1] and g.colors[2] and g.colors[3] and g.colors[4] and g.colors[5] then
            for _,left in ipairs(g.colors[1]) do
                for _,right in ipairs(g.colors[5]) do
                    local l,r=center(left),center(right)
                    local gap=(r.X-l.X)/4
                    if gap>=15 and math.abs(l.Y-r.Y)<gap*.35 then
                        local set,keys,used={}, {}, {}
                        local valid,score=true,0
                        for i=1,5 do
                            local caption,ce=nil,math.huge
                            local target=Vector2.new(l.X+gap*(i-1),l.Y)
                            for _,o in ipairs(g.colors[i]) do
                                local e=(center(o)-target).Magnitude
                                if e<ce then caption,ce=o,e end
                            end
                            if not caption or ce>gap*.4 then valid=false;break end
                            local p=center(caption)
                            local choice,err=nil,math.huge
                            for _,entry in ipairs(g.keys) do
                                local q=center(entry.object)
                                local dx,dy=math.abs(q.X-p.X),p.Y-q.Y
                                if not used[entry.key] and dx<gap*.28 and dy>gap*.12 and dy<gap*1.6 then
                                    local e=dx+math.abs(dy-gap*.65)*.35
                                    if e<err then choice,err=entry,e end
                                end
                            end
                            if not choice then valid=false;break end
                            set[i]=center(choice.object);keys[i]=choice.key;used[choice.key]=true
                            score=score+ce+err
                        end
                        if valid and score<bestScore then
                            best,bestRoot,bestKeys,bestScore=set,sc,keys,score
                        end
                    end
                end
            end
        end
    end
    local changed=laneRoot~=bestRoot
    for i=1,5 do if keyCodes[i]~=(bestKeys and bestKeys[i] or nil) then changed=true end end
    if changed then tracks={};releaseAll() end
    lanes,laneRoot=best,bestRoot
    keyCodes=bestKeys or {}
    for i=1,5 do lamps[i].Text=keyCodes[i] and keyCodes[i].Name or '-' end
    candidates={}
    if not lanes then return end
    local gap=(lanes[5].X-lanes[1].X)/4
    for _,o in ipairs(laneRoot:GetDescendants()) do
        if (o:IsA('ImageLabel') or o:IsA('ImageButton') or o:IsA('Frame')) and visible(o) then
            local z=o.AbsoluteSize; local p=center(o)
            local near=false
            for i=1,5 do if math.abs(p.X-lanes[i].X)<gap*.23 then near=true; break end end
            local ratio=z.Y/math.max(1,z.X)
            local long=cfg.hold and ratio>1.45 and z.Y<gap*10
            if near and z.X>=gap*.18 and z.X<=gap*.85 and z.Y>=gap*.18 and (ratio>=.65 and ratio<=1.45 or long) and p.Y-z.Y/2<lanes[1].Y+gap*.5 then
                candidates[#candidates+1]={obj=o,long=long}
            end
        end
    end
end
local function trigger(i,now,obj,long)
    if pressed[i] then return false end
    local ok,err=send(i,true)
    if not ok then
        cfg.enabled=false; releaseAll(); lastError=tostring(err); updateState(); return false
    end
    pressed[i]={untilTime=now+cfg.tap/1000,obj=long and obj or nil,started=now}
    inputCount=inputCount+1; lamps[i].BackgroundColor3=C.border
    return true
end
local lastUI=0
connect(Run.RenderStepped,function()
    local now=os.clock()
    if now-lastScan>=(cfg.enabled and .10 or .75) then lastScan=now; scan() end
    if cfg.enabled and lanes and not UIS:GetFocusedTextBox() then
        local gap=(lanes[5].X-lanes[1].X)/4
        for i,p in pairs(pressed) do
            local o=p.obj
            if o then
                if not o.Parent or not visible(o) or o.AbsolutePosition.Y>=lanes[i].Y or now-p.started>12 then release(i) end
            elseif now>=p.untilTime then release(i) end
        end
        local frameHits={}
        for _,candidate in ipairs(candidates) do
            local o=candidate.obj
            if o.Parent and visible(o) then
                local p=center(o); local y=candidate.long and p.Y+o.AbsoluteSize.Y/2 or p.Y
                local t=tracks[o]
                if not t then
                    tracks[o]={y=y,time=now,speed=0,hit=false,seen=now,frames=0}
                else
                    local dt=now-t.time
                    if dt>0 then
                        local delta=y-t.y
                        if delta < -gap*.6 then t.hit=false; t.speed=0; t.frames=0 end
                        local lastPred=t.y+t.speed*cfg.lead/1000
                        local speed=delta/dt
                        t.speed=t.speed*.6+speed*.4; t.frames=t.frames+1
                        t.y=y; t.time=now; t.seen=now
                        if not t.hit and t.frames>=2 and t.speed>20 then
                            for i=1,5 do
                                local lane=lanes[i]; local pred=y+t.speed*cfg.lead/1000
                                local distance=lane.Y-pred
                                local crossed=lastPred<lane.Y and pred>=lane.Y and pred-lane.Y<gap*.65
                                if math.abs(p.X-lane.X)<gap*.23 and (math.abs(distance)<=cfg.window or crossed) then
                                    if frameHits[i] then t.hit=true
                                    elseif trigger(i,now,o,candidate.long) then t.hit=true; frameHits[i]=true end
                                    break
                                end
                            end
                        end
                    end
                end
            end
            if not cfg.enabled then break end
        end
        for o,t in pairs(tracks) do if not o.Parent or now-t.seen>1 then tracks[o]=nil end end
    elseif next(pressed) then releaseAll() end
    if now-lastUI>.18 then
        lastUI=now
        counts.Text=string.format('Lanes: %d/5   |   Candidates: %d   |   Inputs: %d',lanes and 5 or 0,#candidates,inputCount)
        status.Text=lastError and ('Input error: '..lastError:sub(1,105)) or (not cfg.enabled and 'Auto Play disabled. Enable in the rhythm screen.' or (lanes and 'Tracking moving GUI notes.' or 'Searching for visible lane colours and key labels...'))
        status.TextColor3=lastError and C.red or C.muted
    end
end)
connect(UIS.InputBegan,function(input,processed)
    if input.UserInputType~=Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
    local key=input.KeyCode
    if waiting then
        if key==Enum.KeyCode.Escape then waiting=nil; refreshKeys(); return end
        if key==Enum.KeyCode.Backspace then cfg.keys[waiting]=nil;waiting=nil;keyHint.Text='Shortcut cleared.';refreshKeys();return end
        if key==Enum.KeyCode.Unknown or table.find(keyCodes,key) then keyHint.Text='Choose a key outside the detected rhythm lanes.'; return end
        for id,k in pairs(cfg.keys) do if id~=waiting and k==key then keyHint.Text='Key already assigned.'; return end end
        cfg.keys[waiting]=key; waiting=nil; keyHint.Text='Shortcut updated.'; refreshKeys(); return
    end
    if table.find(keyCodes,key) then return end
    if key==cfg.keys.menu then setCollapsed(not collapsed); return end
    if processed then return end
    if key==cfg.keys.play then setEnabled(not cfg.enabled)
    elseif key==cfg.keys.earlier then adjust('lead',5)
    elseif key==cfg.keys.later then adjust('lead',-5) end
end)
local function cleanup()
    if not alive then return end
    alive=false; cfg.enabled=false; releaseAll()
    if anim then anim:Cancel() end
    for _,c in ipairs(connections) do c:Disconnect() end
end
connect(gui.Destroying,cleanup)
connect(close.Activated,function() cleanup(); gui:Destroy() end)
updateState())
    return keyLookup[(aliases[text] or text):upper()]
end
local laneColors={Color3.fromRGB(80,180,95),Color3.fromRGB(215,70,70),Color3.fromRGB(220,190,55),Color3.fromRGB(75,150,220),Color3.fromRGB(235,135,55)}
local connections={}
local alive=true
local function connect(signal,fn)
    local c=signal:Connect(fn); connections[#connections+1]=c; return c
end
local function new(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=parent; return o
end
local function decorate(o,radius)
    new('UICorner',o,{CornerRadius=UDim.new(0,radius or 7)})
    new('UIStroke',o,{Color=C.border,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    return o
end
local function label(p,t,x,y,w,h,size,color)
    return new('TextLabel',p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,Text=t,TextSize=size or 13,Font=Enum.Font.Gotham,TextColor3=color or C.text,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
end
local function button(p,t,x,y,w,h,fn)
    local b=decorate(new('TextButton',p,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.button,BorderSizePixel=0,Text=t,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=C.text}))
    if fn then connect(b.Activated,fn) end; return b
end
local gui=new('ScreenGui',pg,{Name='VelionRhythmHub',ResetOnSpawn=false,DisplayOrder=10000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local root=decorate(new('Frame',gui,{Position=UDim2.new(.5,-260,.5,-170),Size=UDim2.fromOffset(520,340),BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true}),10)
local header=new('Frame',root,{Size=UDim2.new(1,0,0,48),BackgroundColor3=C.side,BorderSizePixel=0,Active=true})
label(header,'VELION  /  RHYTHM HUB',14,4,260,23,15)
label(header,'XANDME  •  V1.0',14,26,220,16,10,C.muted)
local badge=label(header,'OFF',322,8,65,32,12,C.red)
local sidebar=new('Frame',root,{Position=UDim2.fromOffset(0,48),Size=UDim2.new(0,130,1,-48),BackgroundColor3=C.side,BorderSizePixel=0})
local body=new('Frame',root,{Position=UDim2.fromOffset(142,60),Size=UDim2.new(1,-154,1,-72),BackgroundTransparency=1})
local pages,nav={},{}
for i,name in ipairs({'Home','Timing','Keybinds'}) do
    local p=new('Frame',body,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=i==1})
    pages[name]=p
    nav[name]=button(sidebar,name,8,12+(i-1)*40,114,32,function()
        for n,page in pairs(pages) do page.Visible=n==name end
        for n,b in pairs(nav) do b.BackgroundColor3=n==name and C.border or C.button end
    end)
end
nav.Home.BackgroundColor3=C.border
label(sidebar,'NATIVE UI',12,150,108,22,10,C.muted)
local home=pages.Home
label(home,'Rhythm engine',0,0,340,26,19)
local auto=button(home,'Auto Play  |  OFF',0,38,354,38)
local hold=button(home,'Auto Hold  |  OFF (experimental)',0,84,354,34)
local status=label(home,'Waiting for rhythm UI',0,125,354,40,12,C.muted)
local counts=label(home,'Lanes: 0/5   |   Notes: 0   |   Inputs: 0',0,171,354,24,11,C.muted)
local lamps={}
for i,name in ipairs(names) do
    local l=decorate(new('TextLabel',home,{Position=UDim2.fromOffset((i-1)*72,211),Size=UDim2.fromOffset(62,36),BackgroundColor3=C.row,Text=name,Font=Enum.Font.GothamBold,TextSize=15,TextColor3=laneColors[i],BorderSizePixel=0}))
    lamps[i]=l
end
local collapsed=false
local mini
local anim
local function setCollapsed(v)
    collapsed=v; sidebar.Visible=not v; body.Visible=not v
    mini.Text=v and '+' or '-'
    if anim then anim:Cancel() end
    anim=Tween:Create(root,TweenInfo.new(.14),{Size=UDim2.fromOffset(520,v and 48 or 340)})
    anim:Play()
end
mini=button(header,'-',430,9,32,30,function() setCollapsed(not collapsed) end)
local close=button(header,'×',470,9,36,30)
-- Drag from the title bar; window position remains independent of gameplay.
local dragStart,dragOrigin
connect(header.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then dragStart=input.Position; dragOrigin=root.Position end
end)
connect(UIS.InputChanged,function(input)
    if dragStart and input.UserInputType==Enum.UserInputType.MouseMovement then
        local d=input.Position-dragStart
        root.Position=UDim2.new(dragOrigin.X.Scale,dragOrigin.X.Offset+d.X,dragOrigin.Y.Scale,dragOrigin.Y.Offset+d.Y)
    end
end)
connect(UIS.InputEnded,function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 then dragStart=nil end end)
local timing=pages.Timing
label(timing,'Timing calibration',0,0,354,26,19)
local refreshTiming
local function adjust(field,delta)
    local bounds={lead={-150,150},window={4,40},tap={10,100}}
    cfg[field]=math.clamp(cfg[field]+delta,bounds[field][1],bounds[field][2]); refreshTiming()
end
local values={}
for i,item in ipairs({{'lead','Latency offset','ms',5},{'window','Hit window','px',2},{'tap','Tap duration','ms',5}}) do
    local field,title,unit,step=table.unpack(item)
    local y=36+(i-1)*52
    label(timing,title,0,y,158,32,13)
    button(timing,'-',164,y,38,32,function() adjust(field,-step) end)
    values[field]=label(timing,'',208,y,87,32,12,C.text)
    values[field].TextXAlignment=Enum.TextXAlignment.Center
    button(timing,'+',302,y,50,32,function() adjust(field,step) end)
end
refreshTiming=function()
    values.lead.Text=cfg.lead..' ms'; values.window.Text=cfg.window..' px'; values.tap.Text=cfg.tap..' ms'
end
refreshTiming()
button(timing,'Reset timing',0,200,354,34,function() cfg.lead=15; cfg.window=12; cfg.tap=25; refreshTiming() end)
local kb=pages.Keybinds
label(kb,'Feature shortcuts',0,0,354,26,19)
local captures,waiting={},nil
local function refreshKeys()
    for k,b in pairs(captures) do b.Text=waiting==k and 'Press a key...' or cfg.keys[k].Name end
end
for i,item in ipairs({{'menu','Minimize / restore'},{'play','Auto Play'},{'earlier','Earlier +5 ms'},{'later','Later -5 ms'}}) do
    local id,title=table.unpack(item); local y=36+(i-1)*45
    label(kb,title,0,y,180,32,13)
    captures[id]=button(kb,'',190,y,164,32,function() waiting=id; refreshKeys() end)
end
local keyHint=label(kb,'Click a shortcut to rebind. Esc cancels.',0,219,354,30,11,C.muted)
refreshKeys()
-- Input adapter. Internal input may not be available in a given client.
local vim
pcall(function() vim=game:GetService('VirtualInputManager') end)
local pressed={}
local inputCount=0
local lastError=nil
local function send(index,down)
    if not vim then return false,'VirtualInputManager unavailable' end
    return pcall(function() vim:SendKeyEvent(down,keyCodes[index],false,game) end)
end
local function release(index)
    if pressed[index] then send(index,false); pressed[index]=nil end
    lamps[index].BackgroundColor3=C.row
end
local function releaseAll() for i=1,5 do release(i) end end
local tracks={}
local candidates={}
local lanes=nil
local laneRoot=nil
local lastScan=-math.huge
local function updateState()
    auto.Text='Auto Play  |  '..(cfg.enabled and 'ON' or 'OFF'); auto.TextColor3=cfg.enabled and C.green or C.text
    badge.Text=cfg.enabled and 'ON' or 'OFF'; badge.TextColor3=cfg.enabled and C.green or C.red
    hold.Text='Auto Hold  |  '..(cfg.hold and 'ON' or 'OFF')..' (experimental)'
    hold.TextColor3=cfg.hold and C.green or C.text
end
local function setEnabled(v)
    cfg.enabled=v; lastError=nil; tracks={}; candidates={}; lastScan=-math.huge
    if not v then releaseAll() end
    updateState()
end
connect(auto.Activated,function() setEnabled(not cfg.enabled) end)
connect(hold.Activated,function() cfg.hold=not cfg.hold; releaseAll(); updateState() end)
local function visible(o)
    while o and o~=pg do
        if o:IsA('GuiObject') and not o.Visible then return false end
        if o:IsA('ScreenGui') and not o.Enabled then return false end
        o=o.Parent
    end
    return o==pg
end
local function center(o) return o.AbsolutePosition+o.AbsoluteSize/2 end
local function screen(o) return o:FindFirstAncestorWhichIsA('ScreenGui') end
-- Find a horizontal set of five matching labels in the same ScreenGui.
local function scan()
    local groups={}
    for _,o in ipairs(pg:GetDescendants()) do
        if (o:IsA('TextLabel') or o:IsA('TextButton')) and not o:IsDescendantOf(gui) and visible(o) then
            local t=string.upper(o.Text):match('^%s*(.-)%s*$')
            local s=screen(o)
            if s and table.find(names,t) then
                groups[s]=groups[s] or {}; groups[s][t]=groups[s][t] or {}; table.insert(groups[s][t],o)
            end
        end
    end
    local best,bestRoot,bestScore=nil,nil,math.huge
    for s,g in pairs(groups) do
        if g.X and g.C and g.V and g.B and g.N then
            for _,x in ipairs(g.X) do
                for _,n in ipairs(g.N) do
                    local a,b=center(x),center(n); local gap=(b.X-a.X)/4
                    if gap>=15 and math.abs(a.Y-b.Y)<gap*.35 then
                        local set={a}; local score=math.abs(a.Y-b.Y); local good=true
                        for i=2,4 do
                            local chosen,err=nil,math.huge
                            for _,o in ipairs(g[names[i]]) do
                                local q=center(o); local e=math.abs(q.X-(a.X+gap*(i-1)))+math.abs(q.Y-a.Y)
                                if e<err then chosen=q; err=e end
                            end
                            if not chosen or err>gap*.4 then good=false; break end
                            set[i]=chosen; score=score+err
                        end
                        if good and score<bestScore then set[5]=b; best=set; bestRoot=s; bestScore=score end
                    end
                end
            end
        end
    end
    if laneRoot~=bestRoot then tracks={}; releaseAll() end
    lanes,laneRoot=best,bestRoot; candidates={}
    if not lanes then return end
    local gap=(lanes[5].X-lanes[1].X)/4
    for _,o in ipairs(laneRoot:GetDescendants()) do
        if (o:IsA('ImageLabel') or o:IsA('ImageButton') or o:IsA('Frame')) and visible(o) then
            local z=o.AbsoluteSize; local p=center(o)
            local near=false
            for i=1,5 do if math.abs(p.X-lanes[i].X)<gap*.23 then near=true; break end end
            local ratio=z.Y/math.max(1,z.X)
            local long=cfg.hold and ratio>1.45 and z.Y<gap*10
            if near and z.X>=gap*.18 and z.X<=gap*.85 and z.Y>=gap*.18 and (ratio>=.65 and ratio<=1.45 or long) and p.Y-z.Y/2<lanes[1].Y+gap*.5 then
                candidates[#candidates+1]={obj=o,long=long}
            end
        end
    end
end
local function trigger(i,now,obj,long)
    if pressed[i] then return false end
    local ok,err=send(i,true)
    if not ok then
        cfg.enabled=false; releaseAll(); lastError=tostring(err); updateState(); return false
    end
    pressed[i]={untilTime=now+cfg.tap/1000,obj=long and obj or nil,started=now}
    inputCount=inputCount+1; lamps[i].BackgroundColor3=C.border
    return true
end
local lastUI=0
connect(Run.RenderStepped,function()
    local now=os.clock()
    if cfg.enabled and now-lastScan>=.10 then lastScan=now; scan() end
    if cfg.enabled and lanes then
        local gap=(lanes[5].X-lanes[1].X)/4
        for i,p in pairs(pressed) do
            local o=p.obj
            if o then
                if not o.Parent or not visible(o) or o.AbsolutePosition.Y>=lanes[i].Y or now-p.started>12 then release(i) end
            elseif now>=p.untilTime then release(i) end
        end
        local frameHits={}
        for _,candidate in ipairs(candidates) do
            local o=candidate.obj
            if o.Parent and visible(o) then
                local p=center(o); local y=candidate.long and p.Y+o.AbsoluteSize.Y/2 or p.Y
                local t=tracks[o]
                if not t then
                    tracks[o]={y=y,time=now,speed=0,hit=false,seen=now,frames=0}
                else
                    local dt=now-t.time
                    if dt>0 then
                        local delta=y-t.y
                        if delta < -gap*.6 then t.hit=false; t.speed=0; t.frames=0 end
                        local lastPred=t.y+t.speed*cfg.lead/1000
                        local speed=delta/dt
                        t.speed=t.speed*.6+speed*.4; t.frames=t.frames+1
                        t.y=y; t.time=now; t.seen=now
                        if not t.hit and t.frames>=2 and t.speed>20 then
                            for i=1,5 do
                                local lane=lanes[i]; local pred=y+t.speed*cfg.lead/1000
                                local distance=lane.Y-pred
                                local crossed=lastPred<lane.Y and pred>=lane.Y and pred-lane.Y<gap*.65
                                if math.abs(p.X-lane.X)<gap*.23 and (math.abs(distance)<=cfg.window or crossed) then
                                    if frameHits[i] then t.hit=true
                                    elseif trigger(i,now,o,candidate.long) then t.hit=true; frameHits[i]=true end
                                    break
                                end
                            end
                        end
                    end
                end
            end
            if not cfg.enabled then break end
        end
        for o,t in pairs(tracks) do if not o.Parent or now-t.seen>1 then tracks[o]=nil end end
    elseif next(pressed) then releaseAll() end
    if now-lastUI>.18 then
        lastUI=now
        counts.Text=string.format('Lanes: %d/5   |   Candidates: %d   |   Inputs: %d',lanes and 5 or 0,#candidates,inputCount)
        status.Text=lastError and ('Input error: '..lastError:sub(1,105)) or (not cfg.enabled and 'Auto Play disabled. Enable in the rhythm screen.' or (lanes and 'Tracking moving GUI notes.' or 'Searching for X / C / V / B / N labels...'))
        status.TextColor3=lastError and C.red or C.muted
    end
end)
connect(UIS.InputBegan,function(input,processed)
    if input.UserInputType~=Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
    local key=input.KeyCode
    if waiting then
        if key==Enum.KeyCode.Escape then waiting=nil; refreshKeys(); return end
        if key==Enum.KeyCode.Unknown or table.find(keyCodes,key) then keyHint.Text='Choose a key outside X / C / V / B / N.'; return end
        for id,k in pairs(cfg.keys) do if id~=waiting and k==key then keyHint.Text='Key already assigned.'; return end end
        cfg.keys[waiting]=key; waiting=nil; keyHint.Text='Shortcut updated.'; refreshKeys(); return
    end
    if key==cfg.keys.menu then setCollapsed(not collapsed); return end
    if processed then return end
    if key==cfg.keys.play then setEnabled(not cfg.enabled)
    elseif key==cfg.keys.earlier then adjust('lead',5)
    elseif key==cfg.keys.later then adjust('lead',-5) end
end)
local function cleanup()
    if not alive then return end
    alive=false; cfg.enabled=false; releaseAll()
    if anim then anim:Cancel() end
    for _,c in ipairs(connections) do c:Disconnect() end
end
connect(gui.Destroying,cleanup)
connect(close.Activated,function() cleanup(); gui:Destroy() end)
updateState()