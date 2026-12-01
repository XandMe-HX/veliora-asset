# STEP 8.6 — Studio storage setup

Use a separate published test experience that you own. This development preview
is intentionally Studio-only. Do not install the old v1.7 LocalScript alongside it.

## Explorer layout

- ReplicatedStorage
  - WVSStorage (Folder)
    - StorageSchema (ModuleScript, StorageSchema.lua)
    - Storage (RemoteFunction, created by the server automatically)
- ServerScriptService
  - Storage (Script, Storage.server.lua)
- StarterPlayer > StarterPlayerScripts
  - WetVisualSuite (Folder)
    - StudioPreview (LocalScript, StudioPreview.client.lua)
    - VisualEngineStudio (ModuleScript)
    - UIFoundation (ModuleScript)
    - VisualPages (ModuleScript)
    - ThemeManager (ModuleScript)
    - Components (ModuleScript)
      - UIClick (optional Sound, use an audio asset you own or have permission to use)
    - MotionController (ModuleScript)
    - LayoutController (ModuleScript)
    - PreviewLifecycle (ModuleScript)
    - PresetStore (ModuleScript)
    - PresetPanel (ModuleScript)

For persistence tests, publish a separate test experience, then enable Studio
Access to API Services in its Game Settings > Security. Do not enable this on
a production experience just for testing. Without a working server storage
connection, the client explicitly shows Session only; those changes do not
survive a restart. A failed persistent save is not reported as successful,
and does not silently switch to session storage.

DataStore keys are derived only from the calling player's UserId on the server.
Visual presets and UI preferences use separate stores. Writes validate data,
are throttled, and check the previous revision using UpdateAsync. If there is
a revision conflict, reopen the Studio session before attempting another write.
No server effects are controlled by the storage remote.

The Presets page supports five slots, explicit Load, Save Current (confirmation
for overwrite), Rename, Duplicate into the first empty slot, and confirmed
Delete. Loading a preset never changes the UI theme. UI preferences autosave
after a 2.5-second idle period, and can also be saved explicitly in Settings >
Interface. If autosave fails, use Save UI Preferences again; allow it to finish
before ending the session. The preview starts with effects disabled.

## Legacy migration

Copy the content of your existing v1.7 JSON backup into Presets > Advanced >
Import v1.7 JSON. Native Roblox does not automatically read arbitrary local
files. Slots 1–3 retain their numbers; slots 4–5 are left untouched. Import
rejects occupied destination slots rather than overwriting them. Legacy
container versions 1–2 convert Sun Rays strength by 5.1 (clamped to 1);
version 3 preserves the value. Missing legacy visual keys use v1.7 defaults.
The original JSON is not altered and old autoLoad is intentionally ignored.

## Testing

Install PresetStore.spec.lua as a sibling ModuleScript named PresetStore.spec.
From a temporary LocalScript in the same folder call:
```lua
require(script.Parent["PresetStore.spec"])()
```
The test uses session-only storage and a fake engine boundary; it does not
write a DataStore. It is not a substitute for live Studio testing. For a
persistent test, save a preset and UI preferences, end the Studio session and
start it again. Check five slots, explicit load, theme independence, failed
writes, and a rejected conflicting legacy import.

References:
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/scripting/security/client-server-boundary

## STEP 8.7 motion testing

F3 opens/closes the window when no TextBox is focused, the input is not consumed and no modal is active. Reduced Motion or animation speed zero completes transitions immediately. Sound Feedback defaults Off; it plays only if the developer supplies the optional UIClick Sound template. The main window uses scale motion rather than a full CanvasGroup fade to avoid large offscreen textures. Drag, resize and position persistence are integrated in STEP 8.8.

Run the MotionController.spec ModuleScript from a temporary LocalScript with PlayerGui to test rapid reversals and cleanup. Actual runtime verification is still required.

## STEP 8.8 responsive and recovery testing

Settings > Interface includes UI Scale (70–130%), Remember Window, Snap Launcher and Reset Window Position. The actual scale is capped to fit the safe viewport. Drag the breadcrumb in the top bar to move the window; resize from the bottom-right corner on desktop. On narrow or short viewports the sidebar collapses automatically, and the header compacts. The launcher supports touch and mouse dragging; a tap opens the window, and snap aligns it to a horizontal edge. Window geometry is normalized across resolutions; Remember Window Off resets window geometry on the next session, not during a GUI rebuild. Launcher position remains independent.

Run LayoutController.spec with PlayerGui and PreviewLifecycle.spec without arguments from temporary LocalScripts. For a manual rebuild test remove only WetVisualSuiteV2Foundation from PlayerGui during Play mode. Confirm that the same engine remains alive, with the previous page, tab, theme and geometry. Recovery is scoped to the owned ScreenGui while the LocalScript is alive; it pauses after three rebuilds within ten seconds. Do not use it to circumvent game or platform controls. A destroyed LocalScript is not recovered. Test mouse/touch and different Studio device emulations; the static checks do not replace these tests.
