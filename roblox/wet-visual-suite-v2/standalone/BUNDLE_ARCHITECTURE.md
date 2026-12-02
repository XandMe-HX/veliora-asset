# STEP A.1 — Bundle Architecture

Status: architecture contract, not an executable build. Source remains modular and is the canonical implementation. All changes are scoped to development/wet-visual-suite-v2.0. See bundle-plan.json for the exact audited blobs.

## A.1 scope

Produce one native client LocalScript for installation under StarterPlayer/StarterPlayerScripts in an owned Studio test experience. The output is generated offline from source, not fetched or evaluated at runtime. Do not remove either Studio/client guard, add executor APIs, HTTP code loading, dynamic evaluation, or external asset requires. The existing Alpha.1 model remains intact. No new runtime is shipped in A.1.

## Module boundaries

Use a lexical registry of named factories in a single file. Each original ModuleScript body is wrapped in its own function scope with the original return value retained. Registration is complete before any module runs. Resolve only explicit names in the allowlist, cache the returned value for the lifetime of this LocalScript, fail on an unknown module or dependency cycle, and report the module name in initialization errors. Cache only successful results; initialization failure aborts startup and disposes partial owned state. No shared global environment or script.Parent emulation.

The graph contains eleven client modules and one client entry point. UIFoundation depends on ThemeManager, Components, MotionController and LayoutController. PreviewLifecycle depends on UIFoundation, VisualPages and PresetPanel. VisualEngineStudio and PresetStore depend on StorageSchema. StudioPreview depends on VisualEngineStudio, PresetStore and PreviewLifecycle. See the manifest for the ordered graph. Native services remain runtime dependencies, not bundled substitutes.

## Explicit integration work for A.2 / A.3

| Source | Current boundary | Target boundary |
| --- | --- | --- |
| UIFoundation | Four sibling ModuleScript requires | Named internal imports |
| PreviewLifecycle | Three sibling ModuleScript requires | Named internal imports |
| StudioPreview.client | Three sibling requires | Named internal imports, retaining guard and cleanup |
| VisualEngineStudio | LoadSnapshot reads shared schema from ReplicatedStorage | Inject bundled schema, preserve validation and visual formulas |
| PresetStore | Requires WVSStorage folder at module initialization | Use bundled schema; optional native remote discovery at Store.new |
| Components | Looks for UIClick child of its ModuleScript | Optional Sound child of the installed bundle, no supplied asset |
| Storage.server | Requires shared server-side schema | Remains separate, unchanged in A.1 |

Use exact, checked source transformations at the known sites. Reject changed blob hashes or unexpected require/script references rather than silently patching. No broad textual replacement of every require or script token. Source annotations such as --!nocheck must be handled at file scope, not treated as independent module directives inside a factory. Track source line offsets in a build manifest to make stack traces actionable.

## Storage contract

Default mode is session-only and must not require any additional Instances. Persisted storage is opt-in: install the separate server Script and matching StorageSchema ModuleScript in the appropriate Roblox services. Client uses the existing validated RemoteFunction protocol, with the existing per-player identity, revision checking, and distinct UI/visual DataStores. Missing server means explicit session-only status. Failed persistent writes remain errors. Old JSON migration remains manual. Do not enable Studio API access automatically.

## Lifecycle contract

A.4 will implement a non-destructive duplicate-start check tied to the installed LocalScript and its owned controller. Never delete unrelated instances by name. Initialize storage, engine, then UI lifecycle; dispose UI and subscriptions before restoring and destroying the engine. Duplicate preview must be rejected, not silently replace another controller. Retain bounded owned-GUI recovery only while the original Studio controller is alive. Retain F3 text-focus guard, visual restore behavior, and independent theme/preset state.

## Build and verification gates

A.2: rewrite and inspect all listed dependency sites, test missing modules/cycles/caching.
A.3: verify session-only startup without shared storage objects; separately verify server storage setup.
A.4: verify single initialization, cleanup on failure, and no duplicate connections.
A.5: compile with native Luau tooling, inspect engine formula and schema diffs; run regression tests where available.
A.6: generate the standalone LocalScript and source mapping/manifest, pin input SHA values, preserve all source modules.
A.7: execute native Studio runtime tests, compare themes, performance, storage, and restore behavior. Keep main unchanged until release approval and verification.

A.1 does not claim that any of these runtime gates passed. No standalone output is generated in this step.

## Official references

- https://create.roblox.com/docs/reference/engine/classes/ModuleScript
- https://create.roblox.com/docs/reference/engine/classes/RunService
- https://create.roblox.com/docs/scripting/locations
- https://create.roblox.com/docs/cloud-services/data-stores
