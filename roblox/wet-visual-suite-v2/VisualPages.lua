-- Wet Visual Suite v2.0 / STEP 8.5
-- Bind the approved pages to the native Studio engine; no direct world mutations.
local Pages={}
Pages.__index=Pages

local function fields(...)
    return {...}
end
-- Each entry is an existing v1.7 key; numeric bounds are read from the engine.
local SCHEMA={
    Overview={General={
        {"Quick Settings",fields({"toggle","enabled","Visual Engine"},{"slider","charReflectance","Character Gloss",.01,"charEnabled",true},{"slider","shadowTone","Shadow Tone",.01,"lightingEnabled"},{"toggle","varnishEnabled","Wet Overlay"})},
    },Advanced={}},
    Looks={General={},Advanced={
        {"Color Grading",fields({"slider","contrast","Contrast",.01,"lightingEnabled"},{"slider","saturation","Saturation",.01,"lightingEnabled"},{"slider","ccBrightness","Color Brightness",.005,"lightingEnabled"})},
    }},
    Lighting={General={
        {"Light Balance",fields({"toggle","lightingEnabled","Enable Lighting"},{"slider","brightness","Brightness",.01,"lightingEnabled"},{"slider","exposure","Exposure",.01,"lightingEnabled"},{"slider","envDiffuse","Environment Diffuse",.01,"lightingEnabled"})},
        {"Bloom",fields({"slider","bloomIntensity","Bloom Intensity",.01,"lightingEnabled"},{"slider","bloomSize","Bloom Radius",1,"lightingEnabled"})},
    },Advanced={
        {"Highlights",fields({"slider","highlightProtection","Highlight Protection",.01,"lightingEnabled"},{"slider","highlightSoftness","Highlight Softness",.01,"lightingEnabled"},{"slider","specularRetention","Specular Retention (Global)",.01,"lightingEnabled"},{"slider","bloomThreshold","Bloom Threshold",.01,"lightingEnabled"})},
    }},
    Shadows={General={
        {"Shadow Properties",fields({"slider","shadowLift","Shadow Lift",.01,"lightingEnabled"},{"slider","shadowSoftness","Shadow Softness",.01,"lightingEnabled"},{"slider","shadowDetail","Shadow Detail",.01,"lightingEnabled"},{"slider","shadowTone","Cinematic Shadow Tone",.01,"lightingEnabled"})},
    },Advanced={}},
    Characters={General={
        {"Surface Properties",fields({"toggle","charEnabled","Character Gloss"},{"slider","charReflectance","Gloss Intensity",.01,"charEnabled",true},{"slider","charGlossBias","Gloss Boost",.01,"charEnabled",true},{"toggle","shinyAccessories","Accessories",nil,"charEnabled"},{"slider","charAccessoryBoost","Accessory Boost",.01,{"charEnabled","shinyAccessories"},true})},
    },Advanced={
        {"Material",fields({"select","charMaterial","Surface Material",nil,"charEnabled"})},
    }},
    Reflection={General={
        {"Wet Surfaces",fields({"toggle","varnishEnabled","Wet Overlay"},{"toggle","applyToFloors","Floor Reflection",nil,"varnishEnabled"},{"toggle","applyToWalls","Wall Reflection",nil,"varnishEnabled"},{"toggle","applyToNamedObjects","Named Objects",nil,"varnishEnabled"},{"slider","overlayReflectance","Overlay Reflectance",.01,"varnishEnabled",true})},
    },Advanced={
        {"Surface Properties",fields({"slider","envSpecular","Environment Specular",.01,"lightingEnabled"},{"slider","overlayTransparency","Overlay Transparency",.01,"varnishEnabled",true},{"slider","overlayDarkness","Overlay Darkness",.01,"varnishEnabled",true},{"slider","overlayExpand","Overlay Thickness",.005,"varnishEnabled",true},{"slider","maxLayers","Maximum Layers",50,"varnishEnabled",true})},
    }},
    Water={General={
        {"Terrain Water",fields({"slider","terrainWaterReflectance","Water Reflectance",.01,"lightingEnabled"},{"slider","terrainWaterTransparency","Water Transparency",.01,"lightingEnabled"})},
    },Advanced={
        {"Water Motion",fields({"slider","terrainWaterWaveSize","Wave Size",.01,"lightingEnabled"},{"slider","terrainWaterWaveSpeed","Wave Speed",1,"lightingEnabled"})},
    }},
    Atmosphere={General={
        {"Atmospheric Fog",fields({"toggle","fogEnabled","Enable Atmosphere",nil,"lightingEnabled"},{"slider","atmosphereDensity","Fog Density",.01,{"lightingEnabled","fogEnabled"}},{"slider","atmosphereHaze","Fog Haze",.05,{"lightingEnabled","fogEnabled"}},{"slider","fogDistance","Fog Distance (Approx.)",.01,{"lightingEnabled","fogEnabled"}})},
        {"Sun Rays",fields({"toggle","sunRaysEnabled","Enable Sun Rays",nil,"lightingEnabled"},{"slider","sunRaysIntensity","Light Shafts Strength",.01,{"lightingEnabled","sunRaysEnabled"}})},
    },Advanced={
        {"Atmospheric Details",fields({"slider","atmosphereOffset","Fog Offset",.01,{"lightingEnabled","fogEnabled"}},{"slider","fogTint","Fog Tint",.01,{"lightingEnabled","fogEnabled"}},{"slider","atmosphereGlare","Fog Glare",.01,{"lightingEnabled","fogEnabled"}},{"slider","sunRaysSpread","Light Shafts Spread",.01,{"lightingEnabled","sunRaysEnabled"}},{"slider","sunlightGlow","Sunlight Glow",.01,{"lightingEnabled","sunRaysEnabled"}})},
    }},
    Camera={General={
        {"Depth of Field",fields({"toggle","dofEnabled","Enable DOF",nil,"lightingEnabled"},{"slider","dofFocusDistance","Focus Distance (studs)",1,{"lightingEnabled","dofEnabled"}},{"slider","dofInFocusRadius","In-Focus Radius (studs)",1,{"lightingEnabled","dofEnabled"}})},
    },Advanced={
        {"Lens Focus",fields({"slider","dofNearIntensity","Near Blur",.01,{"lightingEnabled","dofEnabled"}},{"slider","dofFarIntensity","Far Blur",.01,{"lightingEnabled","dofEnabled"}})},
    }},
    Presets={General={},Advanced={}},
    Settings={Engine={
        {"Engine",fields({"toggle","autoApply","Auto Apply / Map Recovery"})},
    }},
}
-- Exact existing named profiles (new shadow alternatives are not fabricated).
local PROFILES={
    softShadow={shadowTone=.60,shadowDetail=.70,contrast=.15,ccBrightness=0},
    strongGloss={charGlossBias=.85,specularRetention=1},
    resetDOF={dofEnabled=false,dofFocusDistance=24,dofInFocusRadius=20,dofNearIntensity=0,dofFarIntensity=.12},
    cinematicFog={fogEnabled=true,atmosphereDensity=.32,atmosphereHaze=1.50,atmosphereGlare=.13,atmosphereOffset=.04,fogDistance=.52,fogTint=.45,sunRaysEnabled=true,sunRaysIntensity=.55,sunRaysSpread=.89,sunlightGlow=.40},
    mistyFog={fogEnabled=true,atmosphereDensity=.46,atmosphereHaze=2.25,atmosphereGlare=.12,atmosphereOffset=-.03,fogDistance=.25,fogTint=.50,sunRaysEnabled=true,sunRaysIntensity=.50,sunRaysSpread=.90,sunlightGlow=.43},
    strongRays={fogEnabled=true,sunRaysEnabled=true,sunRaysIntensity=.85,sunRaysSpread=.95,sunlightGlow=.63,atmosphereDensity=.30,atmosphereHaze=1.45,atmosphereGlare=.20,atmosphereOffset=.04,fogDistance=.58,highlightProtection=.64},
    sunbeams={fogEnabled=true,sunRaysEnabled=true,sunRaysIntensity=.72,sunRaysSpread=.90,sunlightGlow=.51,atmosphereDensity=.28,atmosphereHaze=1.30,atmosphereGlare=.22,highlightProtection=.67},
}
function Pages.new(ui,engine,hasPresetPanel)
    local self=setmetatable({_alive=true,UI=ui,Engine=engine,C=ui.Components,_cards={},_bindings={},_labels={},_orders={}},Pages)
    for _,page in ipairs(ui:GetPages()) do
        local tabs=SCHEMA[page]
        if tabs then
            local order=page=="Settings" and {"Engine"} or {"General","Advanced"}
            for _,tab in ipairs(order) do
                for _,section in ipairs(tabs[tab] or {}) do
                    local card=self:_card(page,tab,section[1])
                    for _,field in ipairs(section[2]) do self:_control(card,field) end
                    self:_reset(card,section[2])
                end
            end
        end
    end
    self:_extras(hasPresetPanel)
    self._connection=engine:Subscribe(function() self:Sync() end)
    self:Sync()
    return self
end
function Pages:_card(page,tab,title,description)
    local view=assert(self.UI:GetContent(page,tab),page.."/"..tab)
    local card=self.C:SectionCard(view,title,description)
    local order=(self._orders[view] or 0)+1
    self._orders[view]=order
    card.Root.LayoutOrder=order
    table.insert(self._cards,card)
    return card
end
function Pages:_note(card,content,reader)
    local l=Instance.new("TextLabel")
    l.Name="Information";l.BackgroundTransparency=1
    l.Size=UDim2.new(1,0,0,0);l.AutomaticSize=Enum.AutomaticSize.Y
    l.TextWrapped=true;l.TextXAlignment=Enum.TextXAlignment.Left
    l.Font=Enum.Font.Gotham;l.TextSize=12;l.Text=content
    l.Parent=card.Content
    card:Bind(l,{TextColor3="muted"})
    if reader then table.insert(self._labels,{object=l,read=reader}) end
    return l
end
function Pages:_button(card,label,callback)
    return self.C:Button(card.Content,{label=label,onClick=callback})
end
function Pages:_run(callback)
    if not self._alive then return false end
    local ok=callback()
    self:Sync()
    if ok==false then
        self.C:Notification({title="Not applied",message="Enable the required effect or choose a supported value."})
    end
    return ok
end
function Pages:_control(card,field)
    local kind,key,label,step,depends,heavy=table.unpack(field,1,6)
    local E=self.Engine
    local opts={label=label,default=E:GetDefault(key)}
    local function change(value) self:_run(function() return E:Set(key,value) end) end
    if kind=="slider" then
        opts.min,opts.max=E:GetRange(key)
        assert(opts.min~=nil,"Missing range: "..key)
        opts.step=step
        if heavy then opts.onCommit=change else opts.onChange=change end
    else opts.onChange=change end
    local control
    if kind=="slider" then control=self.C:Slider(card.Content,opts)
    elseif kind=="toggle" then control=self.C:Toggle(card.Content,opts)
    elseif kind=="select" then opts.options=E:GetOptions(key);control=self.C:Dropdown(card.Content,opts)
    else error("Unknown control: "..kind) end
    table.insert(self._bindings,{key=key,handle=control,depends=depends,disabled=false})
end
function Pages:_reset(card,entries)
    local values={}
    for _,field in ipairs(entries) do
        local key=field[2]
        if key~="enabled" and key~="autoApply" then values[key]=self.Engine:GetDefault(key) end
    end
    if not next(values) then return end
    self:_button(card,"Reset Section",function()
        self:_run(function() return self.Engine:SetMany(values) end)
    end)
end
function Pages:_profile(card,label,name)
    self:_button(card,label,function()
        self:_run(function() return self.Engine:SetMany(PROFILES[name]) end)
    end)
end
function Pages:_action(card,label,name,confirm)
    self:_button(card,label,function()
        local run=function() self:_run(function() return self.Engine:Action(name) end) end
        if confirm then
            self.C:Modal({title=label.."?",message="Restore the original visual properties in this Studio session.",onConfirm=run})
        else run() end
    end)
end
function Pages:_quality(card)
    self:_note(card,"",function() return "Current quality: "..self.Engine:Get("quality") end)
    for _,name in ipairs(self.Engine:GetOptions("quality")) do
        local key=name
        self:_button(card,key,function() self:_run(function() return self.Engine:Set("quality",key) end) end)
    end
end
function Pages:_extras(hasPresetPanel)
    local E=self.Engine
    local overview=self:_card("Overview","General","Engine Status","Studio-only preview. Effects start disabled.")
    overview.Root.LayoutOrder=0
    self:_note(overview,"",function() return (E:Get("enabled") and "Active" or "Off").." | "..E:Get("quality").." | "..E:Get("mode") end)
    local diagnostic=self:_card("Overview","Advanced","Diagnostics","Counts are sampled from the current engine state.")
    self:_note(diagnostic,"",function()
        local d=E:GetDiagnostics()
        return ("Tracked characters: %d\nWet layers: %d\nScan running: %s"):format(d.characters,d.layers,tostring(d.scanning))
    end)
    self:_button(diagnostic,"Refresh Diagnostics",function() self:Sync() end)
    self:_quality(self:_card("Looks","General","Graphics Quality","Native visual profiles, not renderer resolution or upscaling."))
    local looks=self:_card("Looks","General","Visual Mode")
    self:_control(looks,{"select","mode","Visual Mode"})
    self:_profile(self:_card("Shadows","Advanced","Shadow Profile"),"Soft Cinematic Shadows","softShadow")
    local char=self:_card("Characters","Advanced","Actions","Gloss uses native material reflection, not added illumination.")
    self:_profile(char,"Gloss Boost - Strong","strongGloss")
    self:_action(char,"Reapply Character Gloss","reapplyCharacters")
    local wet=self:_card("Reflection","Advanced","Wet Map","Clear Wet Layers also disables Wet Overlay, preventing immediate regeneration.")
    self:_action(wet,"Apply Wet Map","applyWet")
    self:_action(wet,"Clear Wet Layers","clearWet")
    local fog=self:_card("Atmosphere","Advanced","Atmosphere Profiles","Sun rays are native directional scattering, not per-lamp volumetric beams.")
    self:_profile(fog,"Cinematic Fog","cinematicFog")
    self:_profile(fog,"Misty Fog","mistyFog")
    self:_profile(fog,"God Rays Strong","strongRays")
    self:_button(fog,"Sunbeams",function()
        self:_run(function()
            if not E:SetMany(PROFILES.sunbeams) then return false end
            return E:Set("mode","Golden Hour")
        end)
    end)
    self:_profile(self:_card("Camera","Advanced","Restore Lens Defaults","Existing external enabled DOF is respected."),"Reset DOF","resetDOF")
    self:_quality(self:_card("Presets","General","Built-in Visual Presets","These are actual v1.7 quality presets."))
    if not hasPresetPanel then
        self:_note(self:_card("Presets","Advanced","Personal Preset Storage"),"Preset panel is not mounted in this test.")
    end
    local sys=self:_card("Settings","Engine","Actions","Map recovery follows Auto Apply. No continuous property override loop.")
    self:_action(sys,"Refresh Map Effects","refresh")
    self:_action(sys,"Restore Original","restore",true)
end
function Pages:Sync()
    if not self._alive then return end
    local E=self.Engine
    for _,b in ipairs(self._bindings) do
        local disabled=false
        if type(b.depends)=="table" then
            for _,key in ipairs(b.depends) do if not E:Get(key) then disabled=true end end
        elseif b.depends then disabled=not E:Get(b.depends) end
        local value=E:Get(b.key)
        if b.disabled and b.handle:GetValue()~=value then b.handle:SetDisabled(false);b.disabled=false end
        if b.handle:GetValue()~=value then b.handle:SetValue(value,true) end
        if b.disabled~=disabled then b.handle:SetDisabled(disabled);b.disabled=disabled end
    end
    for _,item in ipairs(self._labels) do item.object.Text=item.read() end
    self.UI:SetStatus(E:GetStatus().." | "..E:Get("quality").." | "..E:Get("mode"))
end
function Pages:Destroy()
    if not self._alive then return end
    self._alive=false
    if self._connection then self._connection:Disconnect() end
    for _,card in ipairs(self._cards) do card:Destroy() end
    table.clear(self._cards);table.clear(self._bindings);table.clear(self._labels)
end
return Pages
