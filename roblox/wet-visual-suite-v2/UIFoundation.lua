-- Wet Visual Suite v2.0 / STEP 8.4
-- Native Roblox Studio client UI foundation. No visual-engine side effects.
-- ModuleScript: require it from a LocalScript in an experience you own.
local ThemeManager = require(script.Parent:WaitForChild("ThemeManager"))
local Components = require(script.Parent:WaitForChild("Components"))
local UIS=game:GetService("UserInputService")
local MotionController=require(script.Parent:WaitForChild("MotionController"))
local LayoutController=require(script.Parent:WaitForChild("LayoutController"))
local Foundation = {}
Foundation.__index = Foundation

local PAGES = {
    {"Overview", "Visual engine at a glance."},
    {"Looks", "Graphics quality and visual profiles."},
    {"Lighting", "Light balance and color grading."},
    {"Shadows", "Shadow properties and tone."},
    {"Characters", "Surface and material appearance."},
    {"Reflection", "Surface reflections and wet overlays."},
    {"Water", "Terrain water properties."},
    {"Atmosphere", "Fog and atmospheric effects."},
    {"Camera", "Optical focus and depth of field."},
    {"Presets", "Personal visual configurations."},
    {"Settings", "Appearance, interface and engine preferences."},
}
local COLORS = {
    window = Color3.fromRGB(17,17,17),
    sidebar = Color3.fromRGB(28,28,28),
    surface = Color3.fromRGB(36,36,36),
    selected = Color3.fromRGB(54,54,54),
    text = Color3.fromRGB(245,245,245),
    muted = Color3.fromRGB(163,163,163),
}
local function make(class, parent, name, props)
    local item = Instance.new(class)
    item.Name = name
    for key, value in pairs(props or {}) do
        item[key] = value
    end
    item.Parent = parent
    return item
end
local function corner(parent, radius)
    make("UICorner", parent, "Corner", {CornerRadius = UDim.new(0, radius)})
end
local function label(parent, name, text, size, props)
    local values = {
        BackgroundTransparency = 1, Text = text,
        TextColor3 = COLORS.text, TextSize = size,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }
    for key, value in pairs(props or {}) do values[key] = value end
    return make("TextLabel", parent, name, values)
end
local function button(parent, name, text, props)
    local values = {
        Text = text, TextColor3 = COLORS.text, TextSize = 13,
        Font = Enum.Font.GothamMedium, AutoButtonColor = false,
        BorderSizePixel = 0, BackgroundColor3 = COLORS.surface,
        Selectable = true, TextTruncate = Enum.TextTruncate.AtEnd,
    }
    for key, value in pairs(props or {}) do values[key] = value end
    local item = make("TextButton", parent, name, values)
    corner(item, 8)
    return item
end
local function connect(self, signal, callback)
    local connection = signal:Connect(callback)
    self._connections[#self._connections + 1] = connection
end
local function tabsFor(name)
    if name == "Settings" then return {"Appearance", "Interface", "Engine"} end
    return {"General", "Advanced"}
end

function Foundation.new(parent, preferences)
    assert(typeof(parent) == "Instance" and parent:IsA("PlayerGui"),
        "UIFoundation.new expects a PlayerGui")
    local self = setmetatable({
        _alive = true, _open = true, _collapsed = false,
        _page = "Overview", _pages = {}, _order = {},
        _connections = {}, _nav = {}, _tabs = {}, _selectedTabs = {},
    }, Foundation)
    self.Theme = ThemeManager.new(preferences)
    self.Gui = make("ScreenGui", nil, "WetVisualSuiteV2Foundation", {
        ResetOnSpawn = false, IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    self.Motion=MotionController.new(self.Theme)
    self.Components = Components.new(self.Theme,self.Gui,self.Motion)
    self._appearanceControls = {}
    self._navIcons = {}
    self._navLabels = {}
    self.Window = make("Frame", self.Gui, "Window", {
        Size = UDim2.new(1, -32, 1, -32),
        Position = UDim2.fromScale(.5,.5), AnchorPoint = Vector2.new(.5,.5),
        BackgroundColor3 = COLORS.window, BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    make("UISizeConstraint", self.Window, "DesktopBounds", {
        MaxSize = Vector2.new(960,620),
    })
    corner(self.Window, 18)
    self.WindowStroke = make("UIStroke", self.Window, "ThemeBorder", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1,
    })
    self.WindowScale = make("UIScale", self.Window, "ThemeScale", {Scale=1})
    self.Sidebar = make("Frame", self.Window, "Sidebar", {
        Size = UDim2.new(0,210,1,0),
        BackgroundColor3 = COLORS.sidebar, BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    self.Brand = label(self.Sidebar, "Brand", "Wet Visual Suite", 16, {
        Size = UDim2.new(1,-24,0,30), Position = UDim2.fromOffset(12,12),
        Font = Enum.Font.GothamBold,
    })
    self.Version = label(self.Sidebar, "Version", "VISUAL ENGINE / 2.0", 10, {
        Size = UDim2.new(1,-24,0,18), Position = UDim2.fromOffset(12,42),
        TextColor3 = COLORS.muted,
    })
    local nav = make("ScrollingFrame", self.Sidebar, "Navigation", {
        Position = UDim2.fromOffset(8,70), Size = UDim2.new(1,-16,1,-126),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y,
    })
    make("UIListLayout", nav, "NavLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,4),
    })
    self.CollapseButton = button(self.Sidebar, "Collapse", "Collapse sidebar", {
        Position = UDim2.new(0,8,1,-46), Size = UDim2.new(1,-16,0,36),
    })
    self.Main = make("Frame", self.Window, "Main", {
        Position = UDim2.fromOffset(210,0), Size = UDim2.new(1,-210,1,0),
        BackgroundTransparency = 1,
    })
    self.Topbar = make("Frame", self.Main, "Topbar", {
        Size = UDim2.new(1,0,0,53), BackgroundColor3 = COLORS.sidebar,
        BorderSizePixel = 0,
    })
    self.Crumb = label(self.Topbar, "Breadcrumb", "Wet Visual Suite / Overview", 12, {
        Size = UDim2.new(1,-128,1,0), Position = UDim2.fromOffset(16,0),
        TextColor3 = COLORS.muted,
    })
    self.ThemeButton = button(self.Topbar, "Theme", "Theme", {
        AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-48,.5,0),
        Size = UDim2.fromOffset(64,30), TextSize=11,
    })
    local close = button(self.Topbar, "Close", "X", {
        AnchorPoint = Vector2.new(1,.5), Position = UDim2.new(1,-12,.5,0),
        Size = UDim2.fromOffset(30,30),
    })
    self.Title = label(self.Main, "Title", "", 24, {
        Position = UDim2.fromOffset(16,65), Size = UDim2.new(1,-32,0,32),
        Font = Enum.Font.GothamBold,
    })
    self.Description = label(self.Main, "Description", "", 12, {
        Position = UDim2.fromOffset(16,99), Size = UDim2.new(1,-32,0,22),
        TextColor3 = COLORS.muted,
    })
    self.TabBar = make("Frame", self.Main, "Tabs", {
        Position = UDim2.fromOffset(16,131), Size = UDim2.new(1,-32,0,34),
        BackgroundTransparency = 1,
    })
    self.Body = make("Frame", self.Main, "Body", {
        Position = UDim2.fromOffset(16,177), Size = UDim2.new(1,-32,1,-221),
        BackgroundTransparency = 1, ClipsDescendants = true,
    })
    self.Status = label(self.Main, "Status", "UI foundation / visual controls not connected", 11, {
        Position = UDim2.new(0,16,1,-33), Size = UDim2.new(1,-32,0,22),
        TextColor3 = COLORS.muted,
    })
    self.Launcher = button(self.Gui, "Launcher", "W", {
        Size = UDim2.fromOffset(46,46), AnchorPoint = Vector2.new(1,.5),
        Position = UDim2.new(1,-12,.5,0), TextSize = 22, Visible = false,
    })
    self.Launcher.Corner.CornerRadius = UDim.new(1,0)

    for index, entry in ipairs(PAGES) do
        local name, description = entry[1], entry[2]
        local tabNames = tabsFor(name)
        self._order[index] = name
        self._selectedTabs[name] = tabNames[1]
        local record = {description = description, tabs = tabNames, views = {}}
        self._pages[name] = record
        local navButton = button(nav, name, name, {
            Size = UDim2.new(1,-4,0,36), LayoutOrder = index,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
        navButton.Text=""
        local key=name
        local icon=self.Components:Icon(navButton,key,18,function(t)
            return self._page==key and t.text or t.muted
        end)
        icon.Root.AnchorPoint=Vector2.new(0,.5)
        icon.Root.Position=UDim2.new(0,10,.5,0)
        self._navIcons[name]=icon
        local navLabel=label(navButton,"NavLabel",name,13,{
            Size=UDim2.new(1,-40,1,0),Position=UDim2.fromOffset(36,0),
        })
        self._navLabels[name]=navLabel
        self.Theme:Register(navLabel,{TextColor3=function(t)
            return self._page==key and t.text or t.muted
        end})
        self._nav[name] = navButton
        connect(self, navButton.Activated, function() self:SetPage(name,true) end)
        for tabIndex, tabName in ipairs(tabNames) do
            local view = make("ScrollingFrame", self.Body, name .. "_" .. tabName, {
                Size = UDim2.fromScale(1,1), BackgroundTransparency = 1,
                BorderSizePixel = 0, ScrollBarThickness = 4,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(), Visible = false,
            })
            make("UIListLayout", view, "ContentLayout", {
                Padding = UDim.new(0,12), SortOrder = Enum.SortOrder.LayoutOrder,
            })
            local tabButton = button(self.TabBar, name .. "_" .. tabName, tabName, {
                Position = UDim2.new((tabIndex-1)/#tabNames, 0, 0, 0),
                Size = UDim2.new(1/#tabNames,-6,1,0), Visible = false,
            })
            record.views[tabName] = view
            self._tabs[tabButton] = {page = name, tab = tabName}
            connect(self, tabButton.Activated, function()
                if self._page == name then self:SetTab(tabName,true) end
            end)
        end
    end
    self.CloseButton = close
    connect(self, self.ThemeButton.Activated, function()
        self:SetTheme(self:GetTheme()=="Noir Native" and "Aurora Glass" or "Noir Native")
    end)
    connect(self, close.Activated, function() self:SetOpen(false,true) end)
    connect(self, UIS.InputBegan, function(input,processed)
        self:HandleShortcut(input.KeyCode,processed,UIS:GetFocusedTextBox()~=nil)
    end)
    connect(self, self.CollapseButton.Activated, function()
        self:SetCollapsed(not self._collapsed,true)
    end)
    self:_registerTheme()
    self:_buildThemePicker()
    self:_refresh()
    self.Gui.Parent = parent
    self.Layout=LayoutController.new(self)
    self.Layout:Apply()
    return self
end


-- Semantic bindings keep active states correct after a theme change.
function Foundation:_registerTheme()
    local theme = self.Theme
    local function surface(role)
        return function(_,_,manager) return manager:SurfaceTransparency(role) end
    end
    local function register(object, spec) theme:Register(object,spec) end
    register(self.Window,{
        BackgroundColor3="window",
        BackgroundTransparency=surface("window"),
    })
    register(self.Window.Corner,{
        CornerRadius=function(_,p) return UDim.new(0,p.round) end,
    })
    register(self.WindowStroke,{
        Color=function(tokens,p,manager) return manager:IsAurora() and tokens.border:Lerp(tokens.glow,p.glow/100) or tokens.border end,
        Transparency=function(_,p,manager)
            local amount=p.border/100
            if manager:IsAurora() then amount=math.max(amount,p.glow/100*.35) end
            return 1-amount
        end,
        Thickness=function(_,p,manager) return manager:IsAurora() and (1+2*p.glow/100) or 1 end,
    })
    -- The requested scale is capped by available space in STEP 8.8.
    -- Until then retain the responsive foundation size, avoiding clipping.
    register(self.Sidebar,{BackgroundColor3="sidebar",BackgroundTransparency=surface("sidebar")})
    register(self.Topbar,{BackgroundColor3="sidebar",BackgroundTransparency=surface("sidebar")})
    for _, item in ipairs({self.Brand,self.Title}) do register(item,{TextColor3="text"}) end
    for _, item in ipairs({self.Version,self.Crumb,self.Description,self.Status}) do register(item,{TextColor3="muted"}) end
    for _, item in ipairs({self.CollapseButton,self.CloseButton,self.ThemeButton,self.Launcher}) do
        register(item,{BackgroundColor3="surface",TextColor3="text",BackgroundTransparency=surface("surface")})
    end
    local nav=self.Sidebar.Navigation
    register(nav,{ScrollBarImageColor3="scrollbar"})
    for page,item in pairs(self._nav) do
        local key=page
        register(item,{
            BackgroundColor3=function(t) return self._page==key and t.selected or t.sidebar end,
            TextColor3=function(t) return self._page==key and t.text or t.muted end,
            BackgroundTransparency=surface("sidebar"),
        })
    end
    for item, info in pairs(self._tabs) do
        local key,tab=info.page,info.tab
        local function active() return self._page==key and self._selectedTabs[key]==tab end
        register(item,{
            BackgroundColor3=function(t) return active() and t.accent or t.surface end,
            TextColor3=function(t) return active() and t.ink or t.text end,
            BackgroundTransparency=function(_,_,manager) return active() and 0 or manager:SurfaceTransparency("surface") end,
        })
    end
    for _,record in pairs(self._pages) do
        for _,view in pairs(record.views) do register(view,{ScrollBarImageColor3="scrollbar"}) end
    end
end

-- Appearance uses the same reusable controls as later visual pages.
function Foundation:_buildThemePicker()
    local view=self:GetContent("Settings","Appearance")
    local card=self.Components:SectionCard(view,"Interface Theme","Choose appearance and adjust the interface. These settings do not change the world.")
    local prefs=self.Theme:GetPreferences()
    self._themeChoice=self.Components:Tab(card.Content,{
        options={"Noir Native","Aurora Glass"},default=prefs.theme,
        onChange=function(name) self:SetTheme(name) end,
    })
    local appearance=self.Components:SectionCard(view,"Window Appearance","Glass and glow are available in Aurora Glass.")
    appearance.Root.LayoutOrder=2
    local function slider(parent,key,name,min,max,step)
        local control=self.Components:Slider(parent,{
            label=name,min=min,max=max,step=step,default=prefs[key],
            onChange=function(value) self:SetThemePreference(key,value,false) end,
        })
        self._appearanceControls[key]=control
    end
    slider(appearance.Content,"opacity","Window Opacity (%)",40,100,1)
    slider(appearance.Content,"glass","Glass Intensity (%)",0,100,1)
    slider(appearance.Content,"glow","Glow Intensity (%)",0,100,1)
    slider(appearance.Content,"border","Border Intensity (%)",0,100,1)
    slider(appearance.Content,"round","Corner Radius (px)",8,24,1)
    local remember=self.Components:Toggle(appearance.Content,{
        label="Remember Theme",default=prefs.rememberTheme,
        onChange=function(value) self:SetThemePreference("rememberTheme",value,false) end,
    })
    self._appearanceControls.rememberTheme=remember
    local interface=self:GetContent("Settings","Interface")
    local motion=self.Components:SectionCard(interface,"Motion","Smooth Premium motion. Reduced Motion disables interface transitions.")
    self._appearanceControls.animations=self.Components:Toggle(motion.Content,{
        label="Enable Animations",default=prefs.animations,
        onChange=function(value) self:SetThemePreference("animations",value,false) end,
    })
    slider(motion.Content,"speed","Animation Speed (%)",0,200,10)
    for _,entry in ipairs({{"reducedMotion","Reduced Motion"},{"sound","Sound Feedback (requires local UI sound)"}}) do
        local key=entry[1]
        self._appearanceControls[key]=self.Components:Toggle(motion.Content,{
            label=entry[2],default=prefs[key],
            onChange=function(value) self:SetThemePreference(key,value,false) end,
        })
    end
    local layout=self.Components:SectionCard(interface,"Window & Layout","Scale is limited automatically to available screen space.")
    slider(layout.Content,"scale","UI Scale (%)",70,130,5)
    for _,entry in ipairs({{"rememberWindow","Remember Window"},{"snapLauncher","Snap Launcher"}}) do
        local key=entry[1]
        self._appearanceControls[key]=self.Components:Toggle(layout.Content,{
            label=entry[2],default=prefs[key],
            onChange=function(value) self:SetThemePreference(key,value,false) end,
        })
    end
    self.Components:Button(layout.Content,{label="Reset Window Position",onClick=function() self:ResetWindowPosition() end})
    self:_syncAppearance()
end
function Foundation:_syncAppearance()
    local p=self.Theme:GetPreferences()
    if self._themeChoice then self._themeChoice:SetValue(p.theme,true) end
    for key,control in pairs(self._appearanceControls) do
        local disabled=((key=="glass" or key=="glow") and p.theme~="Aurora Glass")
            or (key=="speed" and (not p.animations or p.reducedMotion))
        -- Temporarily enable only if needed to sync a disabled control.
        self._appearanceDisabled=self._appearanceDisabled or {}
        if self._appearanceDisabled[key] and control:GetValue()~=p[key] then
            control:SetDisabled(false)
            self._appearanceDisabled[key]=false
        end
        if control:GetValue()~=p[key] then control:SetValue(p[key],true) end
        if self._appearanceDisabled[key]~=disabled then
            control:SetDisabled(disabled)
            self._appearanceDisabled[key]=disabled
        end
    end
end
function Foundation:GetTheme() return self.Theme:GetTheme() end
function Foundation:SetTheme(name,animate)
    if not self._alive then return false end
    local ok=self.Theme:SetTheme(name,animate)
    if ok then
        self:_syncAppearance()
        if self.OnPreferencesChanged then self.OnPreferencesChanged() end
    end
    return ok
end
function Foundation:SetThemePreference(key,value,animate)
    if not self._alive then return false end
    local ok=self.Theme:SetPreference(key,value,animate)
    if ok then
        if self.Motion:Duration(.25)==0 then self.Motion:FinishAll() end
        if self.Layout and (key=="scale" or key=="snapLauncher" or key=="rememberWindow" or key=="windowX" or key=="windowY" or key=="windowW" or key=="windowH" or key=="launcherX" or key=="launcherY") then self.Layout:CancelDrag();self.Layout:Apply() end
        self:_syncAppearance()
        if self.OnPreferencesChanged then self.OnPreferencesChanged() end
    end
    return ok
end
function Foundation:ExportThemePreferences()
    return self.Theme:ExportPreferences()
end

function Foundation:_refresh()
    local name = self._page
    local selectedTab = self._selectedTabs[name]
    self.Crumb.Text = "Wet Visual Suite / " .. name
    self.Title.Text = name
    self.Description.Text = self._pages[name].description
    for page, record in pairs(self._pages) do
        local active = page == name
        for tab, view in pairs(record.views) do
            view.Visible = active and tab == selectedTab
        end
    end
    for item, info in pairs(self._tabs) do
        item.Visible = info.page == name
    end
    self.Theme:Apply(false)
end

function Foundation:GetPages() return table.clone(self._order) end
function Foundation:GetPage() return self._page end
function Foundation:GetTab() return self._selectedTabs[self._page] end
function Foundation:GetContent(page, tab)
    if not self._alive then return nil end
    local record = self._pages[page]
    return record and record.views[tab] or nil
end
function Foundation:_animatePage(animate)
    local base=self._bodyPosition or UDim2.fromOffset(16,177)
    self.Motion:Cancel(self.Body,false)
    self.Body.Position=base
    if not animate or self.Motion:Duration(.18)==0 then return end
    self.Body.Position=base+UDim2.fromOffset(0,5)
    self.Motion:Play(self.Body,{Position=base},.18)
end
function Foundation:_applyHeader(short)
    self.Motion:Cancel(self.Body,false)
    self.Topbar.Size=UDim2.new(1,0,0,short and 40 or 53)
    self.Title.Position=UDim2.fromOffset(16,short and 44 or 65)
    self.Description.Visible=not short
    self.TabBar.Position=UDim2.fromOffset(16,short and 80 or 131)
    local y=short and 120 or 177
    self._bodyPosition=UDim2.fromOffset(16,y)
    self.Body.Position=self._bodyPosition
    self.Body.Size=UDim2.new(1,-32,1,-(y+38))
end
function Foundation:SetGeometryPreferences(values)
    if not self._alive or not self.Theme:SetGeometry(values) then return false end
    if self.Layout then self.Layout:Apply() end
    if self.OnPreferencesChanged then self.OnPreferencesChanged() end
    return true
end
function Foundation:ResetWindowPosition()
    if self.Layout then self.Layout:CancelDrag() end
    return self:SetGeometryPreferences({windowX=.5,windowY=.5,windowW=960,windowH=620})
end
function Foundation:CaptureUIState()
    -- In-session geometry survives rebuilding even when persistence is disabled.
    return {preferences=self.Theme:GetPreferences(),page=self._page,tabs=table.clone(self._selectedTabs),collapsed=self._collapsed,open=self._open}
end
function Foundation:RestoreUIState(state)
    if not self._alive or type(state)~="table" then return end
    for page,tab in pairs(state.tabs or {}) do
        if self._pages[page] and self._pages[page].views[tab] then self._selectedTabs[page]=tab end
    end
    local prefs=state.preferences or {}
    local geometry={}
    for _,key in ipairs({"windowX","windowY","windowW","windowH","launcherX","launcherY"}) do geometry[key]=prefs[key] end
    self.Theme:SetGeometry(geometry)
    if self.Layout then self.Layout:Apply() end
    self:SetCollapsed(state.collapsed,false)
    self:SetPage(state.page,false)
    self:SetOpen(state.open,false)
end
function Foundation:SetPage(name,animate)
    if not self._alive or not self._pages[name] then return false end
    local changed=self._page~=name
    self._page = name
    self.Components:DismissTransient()
    self:_refresh()
    if changed then self:_animatePage(animate) end
    return true
end
function Foundation:SetTab(name,animate)
    if not self._alive or not self._pages[self._page].views[name] then return false end
    local changed=self._selectedTabs[self._page]~=name
    self._selectedTabs[self._page] = name
    self.Components:DismissTransient()
    self:_refresh()
    if changed then self:_animatePage(animate) end
    return true
end
function Foundation:HandleShortcut(key,processed,typing)
    if not self._alive or processed or typing or key~=Enum.KeyCode.F3 then return false end
    if self.Components:HasModal() then return false end
    self:SetOpen(not self._open,true)
    return true
end
function Foundation:IsOpen() return self._open end
function Foundation:SetOpen(open,animate)
    if not self._alive then return false end
    open=open==true
    self._open=open
    if self.Layout then self.Layout:CancelDrag() end
    local scale=self.Layout and self.Layout:GetScale() or 1
    self.Motion:Cancel(self.WindowScale,false)
    if open then
        if not self.Window.Visible then self.WindowScale.Scale=scale*.96 end
        self.Window.Visible=true
        self.Launcher.Visible=false
        self.Components:SetVisible(true)
        self.Motion:Play(self.WindowScale,{Scale=scale},.26,nil,not animate)
    else
        self.Components:SetVisible(false)
        self.Launcher.Visible=true
        self.Motion:Play(self.WindowScale,{Scale=scale*.96},.18,function()
            if self._alive and not self._open then self.Window.Visible=false end
        end,not animate)
    end
    return true
end
function Foundation:IsCollapsed() return self._collapsed end
function Foundation:SetCollapsed(collapsed,animate)
    if not self._alive then return false end
    self._collapsed = collapsed == true
    self:_applySidebar(animate)
    return true
end
function Foundation:_applySidebar(animate)
    local forced=self.Layout and self.Layout:IsCompact() or false
    local collapsed=self._collapsed or forced
    local width=collapsed and 56 or 210
    self.CollapseButton.Visible=not forced
    self.Motion:Play(self.Sidebar,{Size=UDim2.new(0,width,1,0)},.24,nil,not animate,Enum.EasingStyle.Sine)
    self.Motion:Play(self.Main,{Position=UDim2.fromOffset(width,0),Size=UDim2.new(1,-width,1,0)},.24,nil,not animate,Enum.EasingStyle.Sine)
    self.Brand.Text = collapsed and "W" or "Wet Visual Suite"
    self.Version.Visible = not collapsed
    self.CollapseButton.Text = collapsed and ">" or "Collapse sidebar"
    for _, name in ipairs(self._order) do
        self._navLabels[name].Visible=not collapsed
        local icon=self._navIcons[name].Root
        icon.AnchorPoint=collapsed and Vector2.new(.5,.5) or Vector2.new(0,.5)
        icon.Position=collapsed and UDim2.fromScale(.5,.5) or UDim2.new(0,10,.5,0)
    end
    return true
end
function Foundation:SetStatus(message)
    if not self._alive then return false end
    self.Status.Text = tostring(message)
    return true
end
function Foundation:Destroy()
    if not self._alive then return end
    self._alive = false
    for _, connection in ipairs(self._connections) do connection:Disconnect() end
    table.clear(self._connections)
    if self.Layout then self.Layout:Destroy() end
    self.Components:Destroy()
    self.Motion:Destroy()
    self.Theme:Destroy()
    self.Gui:Destroy()
    table.clear(self._pages)
    table.clear(self._nav)
    table.clear(self._navIcons)
    table.clear(self._navLabels)
    table.clear(self._appearanceControls)
    table.clear(self._tabs)
end

return Foundation
