-- A.2 registry contract. Pure Lua/Luau; execute only in the owned Studio test project.
return function(Registry)
    local r=Registry.new()
    local calls=0
    local value={}
    r:Register("A",{},function(import)
        calls=calls+1
        return value
    end)
    r:Register("B",{"A"},function(import)
        return {dependency=import("A")}
    end)
    assert(r:Resolve("B").dependency==value,"dependency identity")
    assert(r:Resolve("A")==value and calls==1,"cache identity and once-only execution")
    assert(r:Resolve("B")==r:Resolve("B"),"cache B")
    assert(not pcall(function() r:Resolve("Missing") end),"unknown name")
    assert(not pcall(function() r:Register("A",{},function() return {} end) end),"duplicate")
    local bad=Registry.new()
    bad:Register("A",{"B"},function(import) return import("B") end)
    bad:Register("B",{"A"},function(import) return import("A") end)
    local ok,err=pcall(function() bad:Resolve("A") end)
    assert(not ok and tostring(err):find("A -> B -> A",1,true),"cycle path")
    local undeclared=Registry.new()
    undeclared:Register("A",{},function() return {} end)
    undeclared:Register("B",{},function(import) return import("A") end)
    assert(not pcall(function() undeclared:Resolve("B") end),"undeclared import")
    local fails=Registry.new()
    local attempts=0
    fails:Register("A",{},function()
        attempts=attempts+1
        if attempts==1 then error("fixture") end
        return false
    end)
    assert(not pcall(function() fails:Resolve("A") end),"factory failure")
    assert(fails:Resolve("A")==false and fails:Resolve("A")==false and attempts==2,"failure not cached; false cached")
    local empty=Registry.new()
    empty:Register("A",{},function() return nil end)
    assert(not pcall(function() empty:Resolve("A") end),"nil rejected")
    local missing=Registry.new()
    missing:Register("A",{"B"},function() return {} end)
    assert(not pcall(function() missing:Validate() end),"missing declared dependency")
    assert(r:Validate())
    print("[WVS A.2] Registry contract passed")
end
