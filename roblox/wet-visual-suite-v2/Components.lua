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

function C.new(theme,screen,motion)
    assert(theme and screen:IsA("ScreenGui"),"Expected ThemeManager and ScreenGui")
    local self=setmetatable({_alive=true,Theme=theme,Screen=screen,_handles={},_roots={},_connections={}},C)
    self.Motion=motion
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
    self.Overlay:Destroy()
    if self.ClickSound then self.ClickSound:Destroy() end
end
return C
