# STEP A.3 — Standalone Storage Adapter

The standalone bundle now contains the exact pinned StorageSchema and a modified PresetStore factory. The existing modular source, server-side storage implementation, and Alpha.1 package have not been modified.

## Default: session only

The internal Store.new() and Store.new(true) create independent in-memory stores. Neither looks up WVSStorage nor calls a RemoteFunction. Five preset slots, save/load/rename/duplicate/delete, manual legacy JSON import (versions 1–3), validation, and separate UI preferences use the same schema as Alpha.1. Changes are retained while the store instance lives, including an owned UI rebuild that reuses the store. Stopping Play clears session-only data. Remember Theme/Window follow the existing export policy.

## Optional persistence

A.4 bootstrap must pass Store.new(false) only when explicitly configured for persistence, otherwise use Store.new(). Do not call a DataStore API from the client. The existing Storage.server.lua and matching StorageSchema.lua are the optional native server dependencies:

- ReplicatedStorage/WVSStorage (Folder), containing StorageSchema (ModuleScript)
- ServerScriptService/WVSAlphaServer/Storage (Script)

Use a separate published Studio test experience that you own, and enable Studio Access to API Services only if needed. The existing server creates Storage (RemoteFunction) in WVSStorage, validates payloads and player identity, checks revisions, rate-limits requests, and uses separate UI and visual-preset DataStores. No change to that protocol is required. The standalone client never creates the server, accesses the DataStore directly, or enables API access.

If persistence was requested but the folder/remote is missing or an initial read fails, the affected section reports Session only and StorageDetail returns a reason. A successful read establishes DataStore mode for that section. Failed persistent writes do not modify the local snapshot or silently switch to session-only. Successful save responses must include the expected next revision and a valid payload. Discovery waits at most three seconds each for folder and remote; RemoteFunction invocation duration is not bounded by this adapter. Server rate-limit or revision conflict errors are returned to the caller; no automatic overwrite or retry. The two sections can have different modes.

## Tests and verification

BundleStorage.spec.lua is a native Studio test contract accepting the sealed BundleModules registry. For A.3, it is not automatically run: require the registry and spec as ModuleScripts in a temporary, owned blank test place without WVSStorage, then call the test in a client LocalScript. Test default and explicit session-only mode, optional-backend absence, five-slot operations, validation, isolated copies, independent store instances, UI preference separation, and legacy import/conflicts. Use a separate test place for live DataStore read/write/restart checks. Do not delete unrelated storage folders to run a test.

The integration manifest records source blob IDs, exact transformations, and updated source line ranges. A.3 is not the final standalone executable; A.4 must attach bootstrap and cleanup. Native Studio runtime, Luau compiler and actual DataStore operations remain unverified.
