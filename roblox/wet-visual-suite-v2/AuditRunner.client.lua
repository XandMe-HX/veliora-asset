-- STEP 8.9: opt-in native Studio smoke runner for an owned blank test place.
-- Disable StudioPreview before running. Set the RunAudit attribute true.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() or not RunService:IsClient() or script:GetAttribute("RunAudit")~=true then return end
local parent=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
assert(not parent:FindFirstChild("WetVisualSuiteV2Foundation"),"Disable StudioPreview before running the audit")
local tests={
    {"UIFoundation.spec",true},{"ThemeManager.spec",true},{"Components.spec",true},
    {"VisualPages.spec",true},{"PresetStore.spec",false},{"MotionController.spec",true},
    {"LayoutController.spec",true},{"PreviewLifecycle.spec",false},
}
local failed={}
for _,entry in ipairs(tests) do
    local name=entry[1]
    local ok,err=pcall(function()
        local module=assert(script.Parent:FindFirstChild(name),"Missing test ModuleScript: "..name)
        local test=require(module)
        if entry[2] then test(parent) else test() end
    end)
    if ok then print("[WVS AUDIT PASS] "..name)
    else table.insert(failed,name);warn("[WVS AUDIT FAIL] "..name..": "..tostring(err)) end
end
print(("[WVS AUDIT] %d/%d suites passed"):format(#tests-#failed,#tests))
assert(#failed==0,"Failed suites: "..table.concat(failed,", "))
