# STEP A.4 — Bootstrap & Cleanup

BundleEntry.client.lua is the native single-file **entry candidate**, not the A.6 release artifact. It includes the A.3 module factories, the A.4 Bootstrap and a native entry point. No external code is downloaded or evaluated. Source remains pinned by bootstrap-manifest.json and integration-manifest.json.

## Test placement

In a separate owned blank Studio experience, install the candidate as a LocalScript in StarterPlayer > StarterPlayerScripts. Do not run the modular Alpha.1 preview in the same session. The script returns before module registration outside Studio/client mode. The default EnablePersistence attribute is absent/false, so session-only storage needs no WVSStorage folder. Set the Boolean attribute EnablePersistence=true before Play only when the optional native server storage described in STORAGE_ADAPTER.md is installed.

## Startup

Validate Studio/client, LocalPlayer, LocalScript placement and PlayerGui (bounded wait). Check for a reserved WVSStandaloneOwner marker and existing preview GUI before claiming ownership. The marker is created on the local Player, with Owner (ObjectValue), State (StringValue) and RequestStop (BindableEvent); it is separate from PlayerGui. It is held while the storage constructor may yield. Resolve dependencies, initialize storage, create engine, construct lifecycle, mount UI, set State=Running. Check ownership again after storage initialization. An existing marker is never removed by a new controller. Detecting an existing GUI is not a cross-build concurrency lock: never launch both distributions together.

## Explicit shutdown

From the client Command Bar in the owned Studio Play session, request stop while the script is still active:

```lua
local owner = game:GetService("Players").LocalPlayer:FindFirstChild("WVSStandaloneOwner")
if owner and owner:IsA("Folder") then
    local request = owner:FindFirstChild("RequestStop")
    if request and request:IsA("BindableEvent") then request:Fire() end
end
```

Wait for [WVS bootstrap] Stopped in Output. Stop is idempotent. Disconnect owned bootstrap connections first, destroy UI lifecycle and its subscriptions, then destroy the engine to restore visuals. Drop the store reference; do not promise a final persistent write. Destroy only the owned marker after cleanup succeeds. On cleanup error, warn and leave the marker when possible to reject new startup until Play restarts.

Owner removal/Destroying and marker removal callbacks are best effort. In Roblox Deferred signal mode, a script's own Destroying callback may not run. Use explicit stop before disabling or deleting it; restart Play after forced deletion. Removing only the owned preview GUI still delegates to the existing bounded PreviewLifecycle recovery and reuses the original engine and store.

## Verification

BundleBootstrap.spec.lua exercises duplicate start, ordered idempotent cleanup, failed mount cleanup and foreign marker preservation using actual Studio Instances and fixture dependencies. Run the spec from a temporary LocalScript under StarterPlayerScripts, with BundleBootstrap installed as a ModuleScript and no active preview, and pass the test LocalScript as owner. Neither the spec nor native compilation/Studio runtime was run while authoring this step. Constructor failures before a returned handle may leave partial internal allocations; the outer bootstrap can clean only resources it acquired. A.5 should inspect this and deferred cleanup behavior before final release. Optional RemoteFunction calls can yield indefinitely; bounded folder discovery is not a bounded network invocation.

Official references:
- https://create.roblox.com/docs/reference/engine/classes/Instance#Destroying
- https://create.roblox.com/docs/reference/engine/classes/PlayerScripts
- https://create.roblox.com/docs/reference/engine/classes/BindableEvent
