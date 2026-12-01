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
    local root=Instance.new("Frame")
    root.Name="SafeViewport";root.Size=UDim2.fromScale(1,1)
    root.BackgroundTransparency=1;root.BorderSizePixel=0;root.Parent=ui.Gui
    self.Root=root
    ui.Layout=self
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
    self.UI.Theme:Unregister(self.ResizeHandle)
end
return Layout
