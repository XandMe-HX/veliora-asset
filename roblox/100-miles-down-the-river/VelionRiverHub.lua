-- VELION RIVER HUB V1.1
-- Native UI port from Velion District V5.4.9.
-- Local tool activation / authorized testing. No remote discovery or server bypass.
-- Game-specific object names, animation and success of actions are unverified.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local Workspace=game:GetService("Workspace")
local Lighting=game:GetService("Lighting")
local PPS=game:GetService("ProximityPromptService")
local player=Players.LocalPlayer
if not player then return end
local playerGui=player:WaitForChild("PlayerGui",10)
if not playerGui then return end
local environment=(type(getgenv)=="function" and getgenv()) or _G
if type(environment.VelionRiverCleanup)=="function" then pcall(environment.VelionRiverCleanup) end
local old=playerGui:FindFirstChild("VelionRiverHubV1")
if old then old:Destroy() end
local state={alive=true,tree=false,paddle=false,instant=false,walk=false,swim=false,players=false,trees=false,items=false,bright=false,manualCursor=false,treeRange=14,chopDelay=.35,paddleDelay=.30,walkSpeed=24,swimSpeed=24,espDistance=180,brightness=1,fastTree=false,manualSwim=false}
local connections={}
local logs={}
local function log(kind,message)
    local line=string.format("[%.2f] %s | %s",os.clock(),kind,tostring(message))
    logs[#logs+1]=line
    if #logs>300 then table.remove(logs,1) end
    print("[Velion River] "..line)
end
local runtimeLog={}
function runtimeLog.record(source,err) log("ERROR "..source,err) end
local function connect(signal,fn)
    local c=signal:Connect(fn)
    connections[#connections+1]=c
    return c
end
local function create(class,parent,props)
    local obj=Instance.new(class)
    for k,v in pairs(props or {}) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local function round(obj,r)
    create("UICorner",obj,{CornerRadius=UDim.new(0,r or 8)})
end
local Native,Window=(function()
    local ui={Options={}}
    local animationDuration=.14
    local activeUITweens={}
    local rowOrder={}
    local function nextRowOrder(container)
        rowOrder[container]=(rowOrder[container] or 0)+1
        return rowOrder[container]
    end
    local C={
        black=Color3.fromRGB(7,7,7),sidebar=Color3.fromRGB(12,12,12),
        row=Color3.fromRGB(21,21,21),button=Color3.fromRGB(32,32,32),
        border=Color3.fromRGB(49,49,49),text=Color3.fromRGB(245,245,245),
        muted=Color3.fromRGB(165,165,165),white=Color3.fromRGB(255,255,255),
    }
    local screen=create("ScreenGui",playerGui,{
        Name="VelionRiverHubV1",ResetOnSpawn=false,IgnoreGuiInset=false,
        DisplayOrder=10000,ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    })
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
        round(b,6);stroke(b)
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
    create("UISizeConstraint",root,{MaxSize=Vector2.new(810,570)})
    local header=create("Frame",root,{Size=UDim2.new(1,0,0,62),BackgroundColor3=C.black,BorderSizePixel=0,Active=true})
    local brand=text(header,"XandMe.",26,true)
    brand.Position=UDim2.fromOffset(16,7);brand.Size=UDim2.new(1,-144,0,30);brand.AutomaticSize=Enum.AutomaticSize.None
    local subtitle=text(header,"VELION RIVER  /  NATIVE V1.1",10,false,C.muted)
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
        local cleanup=environment.VelionRiverCleanup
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
    local searchRows={}
    local searchBox=nil
    local function moveWindowPosition(point)
        root.Position=UDim2.fromOffset(point.X,point.Y)
    end
    function window:ResetPosition()
        windowDrag=nil;root.Position=UDim2.fromScale(.5,.5)
    end
    connect(screen:GetPropertyChangedSignal("AbsoluteSize"),function() window:ResetPosition() end)
    connect(root:GetPropertyChangedSignal("Visible"),function() if not root.Visible then windowDrag=nil;drag=nil end end)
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
        create("UISizeConstraint",frame,{MinSize=Vector2.new(0,54)})
        list(frame,8)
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
        local toggleTween=nil
        local function paint(animate)
            toggle.Text=obj.Value and "ON" or "OFF"
            local goal={BackgroundColor3=obj.Value and C.white or C.button,TextColor3=obj.Value and C.black or C.muted}
            if toggleTween then activeUITweens[toggleTween]=nil;toggleTween:Cancel();toggleTween=nil end
            if animate then
                toggleTween=TweenService:Create(toggle,TweenInfo.new(animationDuration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goal)
                activeUITweens[toggleTween]=true;toggleTween:Play()
            else
                toggle.BackgroundColor3=goal.BackgroundColor3;toggle.TextColor3=goal.TextColor3
            end
        end
        function obj:SetValue(value)
            self.Value=value==true;paint(true);safe(id,cfg.Callback,self.Value)
        end
        bindClick(toggle,id,function() obj:SetValue(not obj.Value) end)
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
        local swatch=btn(row.Actions,"",22,24);swatch.LayoutOrder=2;swatch.AutoButtonColor=false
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
            local color=v;local chip=btn(chips,"",23,25);chip.BackgroundColor3=color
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
        nav.TextSize=11;nav.TextWrapped=true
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
        for i,tab in ipairs(self.Tabs) do
            local active=i==index
            tab.Container.Visible=active
            tab.Nav.BackgroundColor3=active and C.white or C.sidebar
            tab.Nav.TextColor3=active and C.black or C.muted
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
        noticeTween=TweenService:Create(toast,TweenInfo.new(animationDuration),{GroupTransparency=0});noticeTween:Play()
        task.delay(cfg.Duration or 3,function()
            if not state.alive or notice~=toast or not toast.Parent then return end
            if noticeTween then noticeTween:Cancel() end
            noticeTween=TweenService:Create(toast,TweenInfo.new(animationDuration),{GroupTransparency=1});noticeTween:Play()
            task.delay(animationDuration,function()
                if notice==toast then notice=nil;noticeTween=nil end
                if toast.Parent then toast:Destroy() end
            end)
        end)
    end
    function ui:Destroy()
        drag=nil;windowDrag=nil
        if noticeTween then noticeTween:Cancel();noticeTween=nil end
        for tween in pairs(activeUITweens) do pcall(function() tween:Cancel() end) end
        table.clear(activeUITweens);table.clear(rowOrder);table.clear(searchRows);screen:Destroy()
    end
    return ui,window
end)()

local Tabs={
    Home=Window:AddTab({Title="Dashboard",Group="OVERVIEW"}),
    Tree=Window:AddTab({Title="Tree",Group="GAMEPLAY"}),
    Paddle=Window:AddTab({Title="Paddle"}),
    Prompt=Window:AddTab({Title="Interaction"}),
    Movement=Window:AddTab({Title="Movement"}),
    ESP=Window:AddTab({Title="ESP",Group="VISUAL"}),
    Visual=Window:AddTab({Title="Lighting"}),
    Keys=Window:AddTab({Title="Keybinds",Group="SYSTEM"}),
    Settings=Window:AddTab({Title="Settings"}),
    Diagnostics=Window:AddTab({Title="Diagnostics"})
}
local toggles, titles, order, bindings, keyRows={},{},{},{},{}
local capture=nil
local function toggle(tab,id,title,desc,field,callback)
    local obj=tab:AddToggle(id,{Title=title,Description=desc,Default=false,Callback=function(v)
        state[field]=v
        if callback then callback(v) end
        log("TOGGLE",title.." = "..tostring(v))
    end})
    toggles[id]=obj; titles[id]=title; order[#order+1]=id
    return obj
end
local function slider(tab,id,title,desc,field,min,max,precision)
    return tab:AddSlider(id,{Title=title,Description=desc,Default=state[field],Min=min,Max=max,Rounding=precision,Callback=function(v) state[field]=v end})
end
local function character()
    local c=player.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    local root=c and c:FindFirstChild("HumanoidRootPart")
    if h and root and h.Health>0 then return c,h,root end
end
local function named(name,words)
    name=name:lower()
    for _,word in ipairs(words) do if name:find(word,1,true) then return true end end
    return false
end
local selectedTool={Tree=nil,Paddle=nil}
local mouse=player:GetMouse()
local learnedTree=nil
local learnNext=false
local function equipped(c)
    for _,obj in ipairs(c:GetChildren()) do
        if obj:IsA("Tool") then return obj end
    end
end
local function toolFor(c,words,kind)
    local selected=selectedTool[kind]
    if selected then
        local t=c:FindFirstChild(selected)
        if t and t:IsA("Tool") then return t end
    end
    for _,obj in ipairs(c:GetChildren()) do
        if obj:IsA("Tool") and named(obj.Name,words) then return obj end
    end
end
local function classify(part)
    local obj=part
    if learnedTree and learnedTree.Parent and (part==learnedTree or part:IsDescendantOf(learnedTree)) then
        return learnedTree,"Tree"
    end
    for _=1,5 do
        if not obj or obj==Workspace then break end
        if named(obj.Name,{"tree","trunk","pohon"}) then return obj,"Tree" end
        if named(obj.Name,{"raft","boat","chest","crate","log","wood","loot"}) then return obj,"Resource" end
        if obj:IsA("Folder") then break end
        obj=obj.Parent
    end
end
local params=OverlapParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
params.MaxParts=256
local function scan(c,root,range)
    params.FilterDescendantsInstances={c}
    local found={}
    for _,part in ipairs(Workspace:GetPartBoundsInRadius(root.Position,range,params)) do
        local obj,kind=classify(part)
        if obj then
            local dist=(part.Position-root.Position).Magnitude
            if not found[obj] or dist<found[obj].distance then found[obj]={part=part,kind=kind,distance=dist} end
        end
    end
    return found
end
local treeStatus,paddleStatus,promptStatus="OFF","OFF","OFF"
local chops,paddles,promptsChanged=0,0,0
local pendingTool=nil
local pendingUntil=0
local function releaseTool()
    local t=pendingTool
    pendingTool=nil;pendingUntil=0
    if t and t.Parent then pcall(function() t:Deactivate() end) end
end
local function activate(tool)
    if pendingTool or not tool.Enabled then return false end
    tool:Activate()
    pendingTool=tool
    pendingUntil=os.clock()+.10
    return true
end
-- Retain game-owned animation and tool activation. Do not fabricate animation IDs.
local lastChop,lastPaddle=0,0
local function actions()
    local c,h,root=character()
    local t=os.clock()
    if pendingTool and (t>=pendingUntil or not c or pendingTool.Parent~=c or not (state.tree or state.fastTree or state.paddle)) then releaseTool() end
    if not c then return end
    if Window.Root.Visible or UserInputService:GetFocusedTextBox() then return end
    local chopInterval=state.fastTree and .20 or state.chopDelay
    if (state.tree or state.fastTree) and t-lastChop>=chopInterval then
        lastChop=t
        local axe=toolFor(c,{"axe","hatchet","kapak"},"Tree")
        if not axe then treeStatus="Equip axe first" else
            local best,dist=nil,math.huge
            local target=mouse.Target
            if target then
                local obj,kind=classify(target)
                local localHit=target.CFrame:PointToObjectSpace(root.Position)
                local half=target.Size/2
                local edge=Vector3.new(math.clamp(localHit.X,-half.X,half.X),math.clamp(localHit.Y,-half.Y,half.Y),math.clamp(localHit.Z,-half.Z,half.Z))
                local d=(target.CFrame:PointToWorldSpace(edge)-root.Position).Magnitude
                if kind=="Tree" and d<=state.treeRange then best,dist=obj,d end
            end
            if not best then treeStatus="Aim at a nearby tree or use Learn Tree"
            else
                if activate(axe) then chops+=1;treeStatus="Tool activated near "..best.Name.." | "..math.floor(dist).." studs"
                else treeStatus="Native cooldown / tool disabled" end
            end
        end
    end
    if state.paddle and t-lastPaddle>=state.paddleDelay then
        lastPaddle=t
        local paddle=toolFor(c,{"paddle","oar","dayung"},"Paddle")
        if not paddle then paddleStatus="Equip paddle first"
        elseif activate(paddle) then paddles+=1;paddleStatus="Tool activation requested"
        else paddleStatus="Native cooldown / tool disabled" end
    end
end
local originalPrompts=setmetatable({},{__mode="k"})
local shown=setmetatable({},{__mode="k"})
local function adjustPrompt(prompt)
    if not state.instant or not prompt.Parent then return end
    if originalPrompts[prompt]==nil then originalPrompts[prompt]=prompt.HoldDuration end
    if prompt.HoldDuration~=0 then prompt.HoldDuration=0;promptsChanged+=1 end
    promptStatus="Local hold: 0 | "..prompt.Name
end
local function restorePrompts()
    for prompt,v in pairs(originalPrompts) do
        if prompt.Parent and prompt.HoldDuration==0 then prompt.HoldDuration=v end
    end
    table.clear(originalPrompts)
end
connect(PPS.PromptShown,function(p) shown[p]=true;adjustPrompt(p) end)
connect(PPS.PromptHidden,function(p) shown[p]=nil end)
local speedHum,speedOriginal,speedWritten=nil,nil,nil
local function restoreSpeed()
    if speedHum and speedHum.Parent and speedWritten and speedHum.WalkSpeed==speedWritten then speedHum.WalkSpeed=speedOriginal end
    speedHum,speedOriginal,speedWritten=nil,nil,nil
end
local function updateSpeed()
    local _,h=character()
    if not h then restoreSpeed();return end
    if speedHum and speedHum~=h then restoreSpeed() end
    local swimming=h:GetState()==Enum.HumanoidStateType.Swimming
    local desired=nil
    if swimming and state.swim then desired=state.swimSpeed/.875
    elseif state.swim and state.manualSwim then desired=state.swimSpeed
    elseif not swimming and state.walk then desired=state.walkSpeed end
    if not desired or h.Sit then restoreSpeed();return end
    if not speedHum then speedHum=h;speedOriginal=h.WalkSpeed end
    if speedWritten and h.WalkSpeed~=speedWritten then speedOriginal=h.WalkSpeed end
    h.WalkSpeed=desired;speedWritten=desired
end
local exposureOriginal,exposureWritten
local function lighting()
    if state.bright then
        if exposureOriginal==nil then exposureOriginal=Lighting.ExposureCompensation end
        Lighting.ExposureCompensation=state.brightness;exposureWritten=state.brightness
    elseif exposureOriginal~=nil then
        if Lighting.ExposureCompensation==exposureWritten then Lighting.ExposureCompensation=exposureOriginal end
        exposureOriginal,exposureWritten=nil,nil
    end
end
local overlay=create("Folder",Window.Screen,{Name="RiverVisuals"})
local visuals={}
local function removeVisual(obj)
    local v=visuals[obj]
    if v then v.highlight:Destroy();v.billboard:Destroy();visuals[obj]=nil end
end
local function clearVisuals()
    for obj in pairs(visuals) do removeVisual(obj) end
end
local function mark(obj,part,title,distance,color)
    if not obj.Parent or not part.Parent then return end
    local adornee=obj:IsA("Model") and obj or part
    local v=visuals[obj]
    if v and (v.highlight.Adornee~=adornee or v.billboard.Adornee~=part) then removeVisual(obj);v=nil end
    if not v then
        local h=create("Highlight",overlay,{Adornee=adornee,FillTransparency=1,OutlineColor=color,DepthMode=Enum.HighlightDepthMode.Occluded})
        local g=create("BillboardGui",overlay,{Adornee=part,Size=UDim2.fromOffset(150,30),StudsOffsetWorldSpace=Vector3.new(0,2,0),AlwaysOnTop=false,MaxDistance=state.espDistance})
        local text=create("TextLabel",g,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,TextColor3=color,TextStrokeTransparency=.3,Font=Enum.Font.GothamBold,TextSize=12})
        v={highlight=h,billboard=g,text=text};visuals[obj]=v
    end
    v.text.Text=title.." | "..math.floor(distance).." studs"
    v.billboard.MaxDistance=state.espDistance
end
local function updateESP()
    if not (state.players or state.trees or state.items) then clearVisuals();return end
    local c,_,root=character()
    if not c then clearVisuals();return end
    local wanted={}
    if state.players then
        for _,p in ipairs(Players:GetPlayers()) do
            local pc=p.Character
            local pr=pc and pc:FindFirstChild("HumanoidRootPart")
            if p~=player and pr then
                local d=(root.Position-pr.Position).Magnitude
                if d<=state.espDistance then wanted[#wanted+1]={obj=pc,part=pr,title=p.DisplayName,d=d,color=Color3.fromRGB(220,220,255)} end
            end
        end
    end
    if state.trees or state.items then
        for obj,rec in pairs(scan(c,root,state.espDistance)) do
            if (rec.kind=="Tree" and state.trees) or (rec.kind=="Resource" and state.items) then
                wanted[#wanted+1]={obj=obj,part=rec.part,title=obj.Name,d=rec.distance,color=rec.kind=="Tree" and Color3.fromRGB(100,235,145) or Color3.fromRGB(250,200,100)}
            end
        end
    end
    table.sort(wanted,function(a,b) return a.d<b.d end)
    local keep={}
    for i=1,math.min(24,#wanted) do
        local v=wanted[i];keep[v.obj]=true;mark(v.obj,v.part,v.title,v.d,v.color)
    end
    for obj in pairs(visuals) do if not keep[obj] then removeVisual(obj) end end
end
Tabs.Home:AddParagraph({Title="VELION RIVER V1.1",Content="Native UI from VD. All gameplay features default OFF. Tool requests are not confirmed harvests or paddle strokes."})
local dashboard=Tabs.Home:AddParagraph({Title="Session",Content="Waiting for character"})
toggle(Tabs.Tree,"Tree","Auto Tree","Nearby tree name detection; equip axe and aim normally. Native animation if tool supports it.","tree")
slider(Tabs.Tree,"TreeRange","Tree Range","Detection radius in studs; not increased hit range.","treeRange",5,30,0)
slider(Tabs.Tree,"ChopDelay","Chop Interval","Native cooldown still applies.","chopDelay",.20,1.5,2)
toggle(Tabs.Tree,"FastTree","Fast Tree Attack","Shorter tool request interval; native cooldown still applies. Aim at tree.","fastTree")
Tabs.Tree:AddButton({Title="Use equipped axe",Description="Select the exact equipped Tool name if auto-detection fails.",ButtonText="SELECT",Callback=function()
    local c=character()
    local t=c and equipped(c)
    if not t then log("TREE","No native Tool equipped");return end
    selectedTool.Tree=t.Name
    log("TREE","Selected "..t.Name)
    Native:Notify({Title="Tree Tool",Content=t.Name})
end})
Tabs.Tree:AddButton({Title="Learn Tree",Description="Close menu and click a trunk once. Learns only that replicated object.",ButtonText="LEARN",Callback=function()
    learnNext=true;Window:Minimize()
end})
connect(UserInputService.InputBegan,function(input,processed)
    if not learnNext or processed or Window.Root.Visible or input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
    learnNext=false
    local p=mouse.Target
    if not p then log("TREE","No target");return end
    local obj,kind=classify(p)
    learnedTree=kind=="Tree" and obj or p
    log("TREE","Learned "..learnedTree:GetFullName())
end)
local treeBox=Tabs.Tree:AddParagraph({Title="Tree status",Content="OFF"})
toggle(Tabs.Paddle,"Paddle","Auto Paddle","Repeated equipped paddle activation; native boat physics.","paddle")
slider(Tabs.Paddle,"PaddleDelay","Paddle Interval","Requests per interval; native cooldown still applies.","paddleDelay",.20,1.5,2)
Tabs.Paddle:AddButton({Title="Use equipped paddle",Description="Select exact equipped Tool name.",ButtonText="SELECT",Callback=function()
    local c=character()
    local t=c and equipped(c)
    if not t then log("PADDLE","No native Tool equipped");return end
    selectedTool.Paddle=t.Name
    Native:Notify({Title="Paddle Tool",Content=t.Name})
end})
local paddleBox=Tabs.Paddle:AddParagraph({Title="Paddle status",Content="OFF"})
toggle(Tabs.Prompt,"Prompt","Instant Proximity","Local HoldDuration only; no forced prompt trigger.","instant",function(v)
    if v then for p in pairs(shown) do adjustPrompt(p) end else restorePrompts();promptStatus="OFF" end
end)
local promptBox=Tabs.Prompt:AddParagraph({Title="Prompt status",Content="OFF"})
toggle(Tabs.Movement,"Walk","WalkSpeed","Local Humanoid speed; independent from swimming.","walk",updateSpeed)
slider(Tabs.Movement,"WalkValue","WalkSpeed value","Studs per second.","walkSpeed",8,50,0)
toggle(Tabs.Movement,"Swim","SwimSpeed","Native swimming or manual fallback below.","swim",updateSpeed)
toggle(Tabs.Movement,"ManualSwim","Manual Swim Fallback","If game uses custom water, apply local WalkSpeed while enabled. Turn off on land.","manualSwim",updateSpeed)
local swimBox=Tabs.Movement:AddParagraph({Title="Swim diagnostics",Content="Waiting for character"})
slider(Tabs.Movement,"SwimValue","Swim WalkSpeed","Native swim rate is engine dependent.","swimSpeed",8,50,0)
toggle(Tabs.ESP,"Players","Player ESP","Visible player labels and outlines.","players")
toggle(Tabs.ESP,"Trees","Tree ESP","Nearby objects matched by tree / trunk / pohon.","trees")
toggle(Tabs.ESP,"Items","Resource ESP","Nearby named raft, chest, wood or resource objects.","items")
slider(Tabs.ESP,"Distance","ESP Distance","Limited to 24 visible markers.","espDistance",30,200,0)
toggle(Tabs.Visual,"Bright","Brightness","Local exposure control.","bright",lighting)
slider(Tabs.Visual,"Exposure","Exposure","Local lighting exposure.","brightness",-3,3,1)
local savedMouse,savedIcon
local manualModal=create("TextButton",Window.Screen,{Text="",Size=UDim2.fromOffset(1,1),BackgroundTransparency=1,TextTransparency=1,Modal=true,Visible=false})
local menuModal=create("TextButton",Window.Root,{Text="",Size=UDim2.fromOffset(1,1),BackgroundTransparency=1,TextTransparency=1,Modal=true})
local function syncCursor()
    local open=state.alive and Window.Root.Visible and Window.Screen.Enabled
    local release=state.alive and (open or state.manualCursor)
    menuModal.Visible=open;manualModal.Visible=release and not open
    if release then
        if savedMouse==nil then savedMouse=UserInputService.MouseBehavior;savedIcon=UserInputService.MouseIconEnabled end
        UserInputService.MouseBehavior=Enum.MouseBehavior.Default;UserInputService.MouseIconEnabled=true
    elseif savedMouse~=nil then
        if UserInputService.MouseBehavior==Enum.MouseBehavior.Default then UserInputService.MouseBehavior=savedMouse end
        if UserInputService.MouseIconEnabled then UserInputService.MouseIconEnabled=savedIcon end
        savedMouse,savedIcon=nil,nil
    end
end
toggle(Tabs.Settings,"Cursor","Free Cursor","Right Alt also toggles cursor outside the menu.","manualCursor",syncCursor)
Tabs.Settings:AddButton({Title="Center Window",ButtonText="RESET",Callback=function() Window:ResetPosition() end})
local cursorBinding="VelionRiverCursor_"..player.UserId
RunService:BindToRenderStep(cursorBinding,Enum.RenderPriority.Last.Value+5,syncCursor)
connect(Window.Root:GetPropertyChangedSignal("Visible"),function() capture=nil;syncCursor() end)
local function refreshKeys()
    for id,obj in pairs(toggles) do
        local value=capture==id and "Press key" or bindings[id] or "Unbound"
        obj:SetBindText(value)
        if keyRows[id] then keyRows[id]:SetDesc(value) end
    end
end
local function bind(id) capture=id;refreshKeys() end
Tabs.Keys:AddParagraph({Title="Custom keybinds",Content="Click BIND then press a key. Escape cancels, Backspace clears. Right Ctrl / Right Alt reserved."})
for _,id in ipairs(order) do
    local k=id
    toggles[k]:SetBindCallback(function() bind(k) end)
    keyRows[k]=Tabs.Keys:AddButton({Title=titles[k],Description="Unbound",ButtonText="BIND",Callback=function() bind(k) end})
end
connect(UserInputService.InputBegan,function(input,processed)
    if input.UserInputType~=Enum.UserInputType.Keyboard then return end
    local name=input.KeyCode.Name
    if capture then
        if name=="Escape" or name=="RightControl" or name=="RightAlt" then capture=nil
        elseif name=="Backspace" or name=="Delete" then bindings[capture]=nil;capture=nil
        elseif name~="Unknown" then
            for id,v in pairs(bindings) do if id~=capture and v==name then Native:Notify({Title="Key conflict",Content=titles[id]});return end end
            bindings[capture]=name;capture=nil
        end
        refreshKeys();return
    end
    if processed or UserInputService:GetFocusedTextBox() then return end
    if name=="RightAlt" then toggles.Cursor:SetValue(not toggles.Cursor.Value);return end
    for id,v in pairs(bindings) do if name==v then toggles[id]:SetValue(not toggles[id].Value);return end end
end)
Tabs.Settings:AddButton({Title="Disable all features",ButtonText="OFF",Callback=function()
    for _,id in ipairs(order) do if toggles[id].Value then toggles[id]:SetValue(false) end end
    clearVisuals()
end})
local diag=Tabs.Diagnostics:AddParagraph({Title="Runtime diagnostics",Content="Ready"})
local observedHum=nil
local observedConnections={}
local function observeCharacter()
    local c,h=character()
    if h==observedHum then return end
    for _,conn in ipairs(observedConnections) do conn:Disconnect() end
    table.clear(observedConnections)
    observedHum=h
    if not h then return end
    observedConnections[#observedConnections+1]=h.StateChanged:Connect(function(a,b) log("STATE",a.Name.." -> "..b.Name) end)
    local animator=h:FindFirstChildOfClass("Animator")
    if animator then
        observedConnections[#observedConnections+1]=animator.AnimationPlayed:Connect(function(track)
            if state.tree or state.fastTree or state.paddle or state.swim then
                log("ANIMATION",track.Name.." | "..(track.Animation and track.Animation.AnimationId or "unknown").." | "..tostring(track.Speed))
            end
        end)
    end
end
Tabs.Diagnostics:AddButton({Title="Copy diagnostics",Description="Includes equipped tool, native humanoid state, requests and recent errors.",ButtonText="COPY",Callback=function()
    local c,h=character()
    local details={"VELION RIVER V1.1","PlaceId="..game.PlaceId,"ChopRequests="..chops,"PaddleRequests="..paddles,"PromptChanges="..promptsChanged,"Tree="..treeStatus,"Paddle="..paddleStatus,"Humanoid="..(h and h:GetState().Name or "none")}
    if c then for _,obj in ipairs(c:GetChildren()) do if obj:IsA("Tool") then details[#details+1]="EquippedTool="..obj.Name end end end
    for _,line in ipairs(logs) do details[#details+1]=line end
    local out=table.concat(details,"\n")
    if type(setclipboard)=="function" then setclipboard(out) else print(out) end
end})
Tabs.Diagnostics:AddButton({Title="Inspect nearby objects",Description="Reports actual replicated object names to the console; no full workspace scan.",ButtonText="SCAN",Callback=function()
    local c,_,root=character()
    if not c then log("SCAN","No character");return end
    local names={}
    params.FilterDescendantsInstances={c}
    for _,p in ipairs(Workspace:GetPartBoundsInRadius(root.Position,25,params)) do
        local n=p:GetFullName()
        if not names[n] then names[n]=true;log("OBJECT",n) end
    end
end})
local function guarded(name,fn)
    local ok,err=pcall(fn)
    if not ok then runtimeLog.record(name,err) end
end
task.spawn(function()
    local lastVisual,lastStatus=0,0
    while state.alive and Window.Screen.Parent do
        task.wait(.12)
        if not state.alive then break end
        guarded("observe",observeCharacter)
        guarded("actions",actions)
        guarded("movement",updateSpeed)
        if os.clock()-lastVisual>=.65 then
            lastVisual=os.clock();guarded("ESP",updateESP);guarded("lighting",lighting)
        end
        if os.clock()-lastStatus>=.5 then
            lastStatus=os.clock()
            local _,h=character()
            local count=0
            for _ in pairs(visuals) do count+=1 end
            dashboard:SetDesc("Character: "..(h and h:GetState().Name or "unavailable").." | WalkSpeed: "..(h and tostring(h.WalkSpeed) or "-"))
            treeBox:SetDesc((state.tree or state.fastTree) and treeStatus or "OFF")
            local c,hh,root=character()
            local speed=root and root.AssemblyLinearVelocity or Vector3.zero
            swimBox:SetDesc(string.format("State: %s | WalkSpeed: %.1f | Horizontal: %.1f studs/s | Fallback: %s",hh and hh:GetState().Name or "none",hh and hh.WalkSpeed or 0,Vector3.new(speed.X,0,speed.Z).Magnitude,tostring(state.manualSwim)))
            paddleBox:SetDesc(state.paddle and paddleStatus or "OFF")
            promptBox:SetDesc(state.instant and promptStatus or "OFF")
            diag:SetDesc(string.format("Chop requests: %d | Paddle requests: %d | Prompt changes: %d | ESP markers: %d",chops,paddles,promptsChanged,count))
        end
    end
end)
local function cleanup()
    if not state.alive then return end
    state.alive=false;state.bright=false;state.manualCursor=false;learnNext=false
    RunService:UnbindFromRenderStep(cursorBinding)
    guarded("release tool",releaseTool)
    for _,conn in ipairs(observedConnections) do conn:Disconnect() end
    table.clear(observedConnections)
    guarded("restore cursor",syncCursor)
    guarded("restore speed",restoreSpeed)
    guarded("restore prompts",restorePrompts)
    guarded("restore lighting",lighting)
    guarded("clear visuals",clearVisuals)
    for _,c in ipairs(connections) do c:Disconnect() end
    if environment.VelionRiverCleanup==cleanup then environment.VelionRiverCleanup=nil end
    Native:Destroy()
end
environment.VelionRiverCleanup=cleanup
connect(Window.Screen.Destroying,cleanup)
Window:SelectTab(1)
syncCursor()
log("SYSTEM","Loaded. All features OFF. Runtime unverified.")
