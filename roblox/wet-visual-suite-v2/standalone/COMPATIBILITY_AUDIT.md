# A.5 compatibility audit

Candidate: BundleEntry.client.lua, blob 1eba57b1e24ebf9638a65aef2b944169d813ace6. 3540 lines.
Only standalone files changed. 33 recorded source transformations across 7 bundled modules; not 33 separate bugs.

## Changes
- Engine construction: rollback tracked startup connections, folder and bindable event on failure; keep visual formulas unchanged.
- Foundation/components/layout/pages/preset panel: expose partial handles early and guard partial cleanup.
- Lifecycle: propagate and remember teardown failure; stop recovery after unsuccessful teardown; protect deferred remount.
- Preset panel: cancel replaced, explicitly superseded and pending teardown debounce timers.

## Evidence
13/13 static checks: source mapping and hashes, 11 original module bodies reconstructed from exact documented edits, dependency references, pinned bundle/manifest/bootstrap, exact embedded bootstrap, Studio guard, absence of unresolved require calls, rollback markers, teardown failure state, debounce cancellation, default session and regression spec. Exact source comparison also confirmed character gloss, overlay update, applyLighting and quality/mode profiles unchanged relative to the pinned modular engine. Main and backup commit remain 987abccfe66ce42ed7fc5c94429290f09451de07. Alpha.1 blob remains 2eec866f8275c93f42cb6a9f18ac8496d13e1a88. Server storage blob remains c76ab36bcbaec9facd1773fdf033c1bd655f7e86.

## Open verification gates
No native Luau compiler was found in this environment. No Studio runtime, failure injection, DataStore persistence, visual rendering comparison or memory/FPS profiling was executed. BundleCleanup.spec.lua is a written test, not a passing test. Red-green evidence is unavailable. Constructor rollback tracks known acquisitions; allocation failures before ownership is recorded and forced script destruction still require testing. Explicit shutdown remains the supported path. Deferred script self-destruction callbacks may not run; RemoteFunction calls yield until a response and have no adapter-enforced deadline. Do not run Alpha.1 and standalone concurrently. A.6 may package an explicitly unverified alpha for Studio testing only; do not merge to main or call it a stable release.

API references:
- https://create.roblox.com/docs/reference/engine/classes/Instance
- https://create.roblox.com/docs/scripting/events/deferred
- https://create.roblox.com/docs/reference/engine/classes/RemoteFunction
- https://create.roblox.com/docs/reference/engine/classes/GuiObject
