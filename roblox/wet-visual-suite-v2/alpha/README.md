# Wet Visual Suite v2.0 Alpha.1 — Studio Testing Build

**Status:** Alpha for owned Roblox Studio test experiences. Native import, Luau compilation, Studio runtime and DataStore persistence are not yet verified. Not a production release.

Pinned source: `f1fddac163a2e0218891134f807c45a7393b1b50`.
`MANIFEST.json` records all 22 source files and their Git blob SHAs. The model also includes a generated optional AlphaDiagnostics LocalScript. The legacy v1.7 file is not installed.

## Quick installation (no Rojo or external executor)

1. Download `WetVisualSuite-v2.0-alpha.1.rbxmx` using GitHub's download raw file option. Do not save the GitHub HTML page.
2. Open a new blank Baseplate in Roblox Studio, in Edit mode. Use an experience you own, separate from production. Ensure no earlier Wet Visual Suite preview is installed.
3. In Explorer, right-click Workspace > Insert from File and choose the downloaded model. If the menu is absent, drag the model file into the Studio window.
4. Expand `WVS_Alpha_Import` and move the three folders, **without renaming them**:

| Folder | Destination |
| --- | --- |
| WVSStorage | ReplicatedStorage |
| WVSAlphaServer | ServerScriptService |
| WetVisualSuite | StarterPlayer > StarterPlayerScripts |

5. Remove the now-empty WVS_Alpha_Import folder from Workspace. All four executable scripts initially have Disabled=true. Keep AuditRunner disabled for normal preview. In WetVisualSuite select StudioPreview and AlphaDiagnostics and enable them using Properties (Enabled=true, or Disabled=false depending on Studio display). For a basic session-only test leave WVSAlphaServer/Storage disabled.
6. Press Play (F5), not Run. Open View > Output. The normal preview starts with visual effects Off. F3 toggles its window, and the W launcher reopens it.

If import fails, use the original ModuleScripts and the manual layout documented in ../STORAGE_SETUP.md. The generated model is XML, not a Studio-exported binary.

## Explorer layout

```text
ReplicatedStorage
  WVSStorage
    StorageSchema (ModuleScript)
    Storage (RemoteFunction, only created if server is enabled)
ServerScriptService
  WVSAlphaServer
    Storage (Script)
StarterPlayer
  StarterPlayerScripts
    WetVisualSuite
      StudioPreview (LocalScript)
      AlphaDiagnostics (LocalScript)
      AuditRunner (LocalScript)
      UIFoundation
      ThemeManager
      Components
      VisualEngineStudio
      VisualPages
      PresetStore
      PresetPanel
      MotionController
      LayoutController
      PreviewLifecycle
      UIFoundation.spec
      ThemeManager.spec
      Components.spec
      VisualPages.spec
      PresetStore.spec
      MotionController.spec
      LayoutController.spec
      PreviewLifecycle.spec
```

All entries after the three LocalScripts are ModuleScripts. Do not enable both StudioPreview and AuditRunner.

## Run the native audit

1. Stop Play mode and disable StudioPreview. AlphaDiagnostics may also be disabled to avoid mixing output.
2. In Edit mode select AuditRunner. In Properties > Attributes add a Boolean attribute named **RunAudit**, value true. Enable AuditRunner.
3. Press Play (F5) and inspect Output. It runs eight suites in order, with explicit pass/fail logging. Do not assume that the expected output below has already happened.

```text
[WVS AUDIT PASS] UIFoundation.spec
...
[WVS AUDIT] 8/8 suites passed
```

If any suite fails, copy the exact error and stack trace from Output; include the suite name and device emulation setting. Stop Play before changing scripts. Restore normal preview mode afterwards: disable AuditRunner, set RunAudit=false, enable StudioPreview.

## Manual verification

- Overview: start Off; enable Visual Engine, change quality and mode, Restore Original.
- UI: switch Noir Native / Aurora Glass; navigate 11 pages, collapse sidebar, test F3 with and without a focused TextBox.
- Components: drag and enter slider numbers; test toggle/dropdown, modal cancel/confirm, toast, reduced motion.
- Character / reflection / lighting / fog / water / camera: test in a small controlled map containing your own test geometry, character and terrain water; compare effects on/off.
- Presets: save/load/rename/duplicate/delete, test overwrite confirmation and import from a COPY of old v1.7 JSON. Check theme independence.
- Mobile: use device emulator in portrait and landscape; check scroll, touch, bounds, launcher position and scale.
- GUI lifecycle: in Play mode remove ONLY WetVisualSuiteV2Foundation from PlayerGui, while the preview controller remains alive. Check restored UI state and same visual settings. Recovery is bounded.
- Performance: use Studio performance tools and compare the same scene/camera before and after activation. Record FPS/frame time and memory; repeat toggle/close/reopen and map refresh. Do not declare no leak from a short smoke test.

## Optional persistent storage

Only for a separate published test experience you own. Enable Studio Access to API Services in its security settings, and enable WVSAlphaServer/Storage before Play. Storage namespaces are separated from other projects. Verify the UI displays DataStore rather than Session only, save a preset and UI preferences, stop and restart, then verify they were restored. A RemoteFunction's presence alone is not proof that saving succeeded. Do not enable API access on a production place just for this alpha.

## Diagnostics and reporting

AlphaDiagnostics logs the source commit, dependency presence, viewport, storage remote presence and preview GUI presence to Output. These are status snapshots, not assertion passes. The Overview Advanced tab samples tracked character/wet-layer counts. If preview fails, send the full Output error with stack trace, screenshot, device resolution, storage mode and steps to reproduce.

This build preserves the pinned source verbatim; no visual formula changes or changes to main are part of packaging. It is intentionally Studio-only.
