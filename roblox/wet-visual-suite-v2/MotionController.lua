-- STEP 8.7: owned UI tween lifecycle. No world effects.
local TweenService=game:GetService("TweenService")
local Motion={}
Motion.__index=Motion
function Motion.new(theme)
    return setmetatable({Theme=theme,_alive=true,_active={}},Motion)
end
function Motion:Duration(seconds)
    local p=self.Theme:GetPreferences()
    if not p.animations or p.reducedMotion or p.speed==0 then return 0 end
    return math.min(2,seconds*100/p.speed)
end
function Motion:Cancel(object,finish)
    local r=self._active[object]
    if not r then return end
    self._active[object]=nil
    r.connection:Disconnect()
    r.destroying:Disconnect()
    r.tween:Cancel();r.tween:Destroy()
    if finish and object.Parent then
        for k,v in pairs(r.goals) do object[k]=v end
        if r.done then r.done() end
    end
end
function Motion:Play(object,goals,seconds,done,instant,easing)
    if not self._alive then return false end
    self:Cancel(object,false)
    local duration=instant and 0 or self:Duration(seconds)
    if duration==0 then
        for k,v in pairs(goals) do object[k]=v end
        if done then done() end
        return true
    end
    local tween=TweenService:Create(object,TweenInfo.new(duration,easing or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goals)
    local record={tween=tween,goals=goals,done=done}
    self._active[object]=record
    record.destroying=object.Destroying:Connect(function() self:Cancel(object,false) end)
    record.connection=tween.Completed:Connect(function(state)
        if self._active[object]~=record then return end
        self._active[object]=nil
        record.connection:Disconnect();record.destroying:Disconnect();tween:Destroy()
        if state==Enum.PlaybackState.Completed and self._alive and done then done() end
    end)
    tween:Play()
    return true
end
function Motion:FinishAll()
    local objects={}
    for object in pairs(self._active) do table.insert(objects,object) end
    for _,object in ipairs(objects) do self:Cancel(object,true) end
end
function Motion:Count()
    local count=0
    for _ in pairs(self._active) do count+=1 end
    return count
end
function Motion:Destroy()
    if not self._alive then return end
    self._alive=false
    local objects={}
    for object in pairs(self._active) do table.insert(objects,object) end
    for _,object in ipairs(objects) do self:Cancel(object,false) end
end
return Motion
