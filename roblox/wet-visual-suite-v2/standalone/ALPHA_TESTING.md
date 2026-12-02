# Wet Visual Suite 2.0.0-standalone-alpha.1

A.6 packaged candidate for native Roblox Studio testing in an experience you own. Not a stable release. Import, Luau compilation, native runtime, persistent storage, rendering and performance remain unverified.

## Install (choose one method)

**Model:** Download the actual WetVisualSuite-v2.0-standalone-alpha.1.rbxmx using GitHub's Download raw file. In Studio Edit mode use a separate blank Baseplate. Import the model using Explorer > Insert from File, then move the imported WetVisualSuiteStandalone LocalScript under StarterPlayer > StarterPlayerScripts. The package contains exactly one LocalScript, disabled initially. Enable that script in Properties (Enabled=true or Disabled=false depending on the displayed property). Do not run the modular Alpha.1 preview concurrently.

**Source:** Alternatively create a LocalScript named WetVisualSuiteStandalone under StarterPlayer > StarterPlayerScripts. Paste the complete XandMe-Wet-Visual-Suite-v2-ALL-IN-ONE.lua source into it. Do not install both methods.

Keep EnablePersistence absent or false for the initial test. No additional ModuleScripts, server scripts, or storage folder are needed in session-only mode. EnableDiagnostics is on unless explicitly set false. Press F5 (Play), not Run, and open Output.

## Diagnostics

The first log is the build version and pinned A.5 source blob. Bootstrap errors report their actual reason. After successful startup the read-only diagnostic snapshot reports ownership, state, GUI presence, requested and actual storage modes, engine enabled/quality, layer and character counts, scan state, viewport. It adds no background loops or connections. Expected clean-start observations (examples, not recorded test output):
- [WVS bootstrap] Running (Studio client)
- [WVS alpha] OBSERVATION state=Running owned=true gui=true
- [WVS alpha] STORAGE requested=false presets=Session only ui=Session only
- [WVS alpha] ENGINE enabled=false quality=Off ... 
- [WVS alpha] Startup observations only; no regression tests executed by diagnostics.

If any startup error occurs, stop Play and capture the complete Output error and stack trace, along with the build/version and the Explorer placement. Do not report a pass from diagnostics alone.

## A.7 manual test matrix (all pending)

1. Startup: one owned GUI and marker, initial engine Off, no startup error.
2. UI: F3, launcher, 11 pages, both themes, sliders, dropdowns, keyboard focus, resize and mobile emulator.
3. Engine: enable then disable visual effects; verify lighting, character, overlays, atmosphere, water and camera return to baseline in a disposable test place.
4. Presets: fill five slots, rename, duplicate into empty slot, delete with confirmation, load; import legacy JSON without overwriting an occupied slot.
5. Preferences: theme and window settings remain distinct from visual presets. Session-only settings reset after stopping Play.
6. Recovery: remove only the owned WetVisualSuiteV2Foundation GUI during Play; verify bounded rebuild and retained settings. Do not delete unrelated GUI.
7. Duplicate: in a separate clean test session with two copies of the standalone LocalScript, verify second startup is rejected and does not replace the first controller. Remove the extra copy after testing.
8. Shutdown: fire the owned RequestStop BindableEvent before disabling/deleting the script. See BOOTSTRAP_CLEANUP.md. Verify the marker, UI and wet-layer folder are cleaned and baseline visuals restored.
9. Optional persistence: use a separate published test place, install original Storage.server.lua and matching StorageSchema as described in STORAGE_ADAPTER.md, explicitly set Boolean EnablePersistence=true before Play. Check observed mode, writes and restart persistence; never enable Studio API access in a production experience for this test.
10. Profile: record device, viewport, FPS/frame time and memory with engine disabled and enabled, repeat open/close and rebuild. No numerical performance threshold has been established.
11. Run the existing registry, storage, bootstrap and constructor cleanup specs independently in temporary native client test setups, per each source's interface. They are not automatically invoked by this package.

Record actual result, Output, reproduction steps and environment for each case. Native compile and import remain open gates. Explicit stop is preferred to forced script destruction. Optional RemoteFunction calls have no adapter-enforced timeout.

## Provenance

ALPHA_MANIFEST.json records both artifact Git blob hashes, pinned A.5 commit and source line mappings. All eleven bundled module bodies are identical to A.5. Changes are restricted to header, bootstrap diagnostics getter and entry logging/protection. The XML embedded source was decoded and compared exactly against the Lua artifact. The model was generated as XML and has not yet been imported or exported by Studio. No changes to main, backup v1.7, original modular source, server storage or original Alpha.1 package.
