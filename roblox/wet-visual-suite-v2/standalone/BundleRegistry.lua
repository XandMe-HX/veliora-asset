-- A.2: lexical module registry for a native Studio static bundle.
local Registry={}
Registry.__index=Registry

function Registry.new()
    return setmetatable({_definitions={},_cache={},_resolved={},_loading={},_stack={},_sealed=false},Registry)
end

function Registry:Register(name,dependencies,factory)
    assert(not self._sealed,"Bundle registry is sealed")
    assert(type(name)=="string" and name~="","Invalid module name")
    assert(not self._definitions[name],"Duplicate module: "..name)
    assert(type(dependencies)=="table" and type(factory)=="function","Invalid module definition: "..name)
    local allowed={}
    local ordered={}
    for _,dependency in ipairs(dependencies) do
        assert(type(dependency)=="string" and dependency~="" and not allowed[dependency],"Invalid or duplicate dependency in "..name)
        allowed[dependency]=true
        ordered[#ordered+1]=dependency
    end
    self._definitions[name]={allowed=allowed,ordered=ordered,factory=factory}
end

function Registry:Validate()
    local active,done,stack={},{},{}
    local function visit(name)
        local definition=self._definitions[name]
        assert(definition,"Missing module: "..name)
        if done[name] then return end
        if active[name] then
            error("Circular dependency: "..table.concat(stack," -> ").." -> "..name,0)
        end
        active[name]=true
        stack[#stack+1]=name
        for _,dependency in ipairs(definition.ordered) do visit(dependency) end
        stack[#stack]=nil
        active[name]=nil
        done[name]=true
    end
    for name in pairs(self._definitions) do visit(name) end
    return true
end

function Registry:Seal()
    self:Validate()
    self._sealed=true
    return self
end

function Registry:Resolve(name)
    assert(type(name)=="string","Invalid module name")
    local definition=self._definitions[name]
    assert(definition,"Unknown module: "..name)
    if self._resolved[name] then return self._cache[name] end
    local current=coroutine.running()
    if self._loading[name] then
        if self._loading[name]==current then
            error("Circular dependency: "..table.concat(self._stack," -> ").." -> "..name,0)
        end
        error("Concurrent initialization is unsupported: "..name,0)
    end
    if self._owner and self._owner~=current then
        error("Concurrent module resolution is unsupported: "..name,0)
    end
    self._owner=current
    self._loading[name]=current
    self._stack[#self._stack+1]=name
    local ok,value=pcall(function()
        local function import(dependency)
            assert(type(dependency)=="string" and definition.allowed[dependency],
                "Undeclared dependency in "..name..": "..tostring(dependency))
            return self:Resolve(dependency)
        end
        return definition.factory(import)
    end)
    self._stack[#self._stack]=nil
    self._loading[name]=nil
    if #self._stack==0 then self._owner=nil end
    if not ok then error("Module "..name.." failed: "..tostring(value),0) end
    assert(value~=nil,"Module returned nil: "..name)
    self._cache[name]=value
    self._resolved[name]=true
    return value
end

return Registry
