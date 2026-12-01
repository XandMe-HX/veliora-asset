-- Studio client test. Run from a LocalScript with all modules installed.
return function()
    local Schema=require(game:GetService("ReplicatedStorage").WVSStorage.StorageSchema)
    local Store=require(script.Parent.PresetStore)
    local Http=game:GetService("HttpService")
    local legacy={version=3,selectedSlot=2,slots={["1"]={name="Original",data={charReflectance=.65,sunRaysIntensity=.2}},["2"]={name="Second",data={charGlossBias=.85}}}}
    local unsupported=table.clone(legacy);unsupported.version="invalid"
    assert(not Schema.Migrate(unsupported),"Malformed version must not be treated as v1")
    local migrated=assert(Schema.Migrate(legacy))
    assert(migrated.version==4 and migrated.selectedSlot==2)
    assert(migrated.slots["1"].data.sunRaysIntensity==.2)
    assert(migrated.slots["4"]==nil and migrated.slots["5"]==nil)
    legacy.version=2
    assert(math.abs(Schema.Migrate(legacy).slots["1"].data.sunRaysIntensity-1)<.001)
    assert(legacy.slots["1"].data.sunRaysIntensity==.2)
    legacy.version=3
    local store=Store.new(true)
    assert(store:Status("presets")=="Session only")
    assert(store:ImportLegacy(Http:JSONEncode(legacy)))
    assert(not store:ImportLegacy(Http:JSONEncode(legacy)))
    local snap=migrated.slots["1"].data
    assert(not store:Save(1,"Overwrite",snap,false))
    assert(store:Save(3,"Third",snap,false))
    assert(store:Duplicate(3))
    assert(store:Rename(4,"Fourth"))
    assert(store:Save(5,"Fifth",snap,false))
    assert(not store:Duplicate(1))
    assert(not store:Delete(4,false))
    assert(store:Delete(4,true))
    assert(store:Get("presets").slots["4"]==nil)
    local loaded
    assert(store:Load(1,{LoadSnapshot=function(_,data) loaded=data;return true end}))
    assert(loaded.charReflectance==.65)
    assert(not store:Save(6,"Invalid",snap,false))
    local bad=table.clone(snap);bad.charReflectance=0/0
    assert(not Schema.Visual(bad,false))
    assert(store:SaveUI({theme="Aurora Glass",rememberTheme=true}))
    assert(store:Get("ui").theme=="Aurora Glass")
    assert(store:Get("presets").slots["1"].data.theme==nil)
    assert(store:SaveUI({theme="Aurora Glass",rememberTheme=false}))
    assert(store:Get("ui").theme=="Noir Native")
    print("[WVS] Storage smoke tests passed")
end
