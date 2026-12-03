# iOS Sandbox Save-Data Integration

## Status

The runtime I/O layer can now be pointed at an app-owned writable directory. The native C-side foundation and an Objective-C++/Swift source-level bridge have been added. The bridge is not yet wired into an Xcode project or called from the app lifecycle, and no iOS device test has been run.

## Runtime API

`rt_io_set_ms0(const char *dir)` configures the host directory used for PSP `ms0:` paths.

- The path must be a non-empty, NUL-terminated UTF-8 filesystem path.
- The path must fit in the runtime's 512-byte save-root buffer.
- The directory tree is created before the root is accepted.
- Invalid paths or directory-creation failures leave the previous root unchanged and are logged.
- `rt_io_ms0()` returns the currently configured root.

The runtime creates missing parent directories beneath the configured root when opening a save file for creation, and when handling `sceIoMkdir`. Host path construction is bounds-checked.

## Recommended iOS location

The Objective-C++ bridge in `ios/RZXRuntimeBridge.mm` obtains the app-container URL from Foundation using `NSApplicationSupportDirectory`.

`FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first`

It appends `RZX-GOW-iOS/ms0`, creates the directory, validates the path length, and passes its filesystem representation to `rt_io_set_ms0`. `ios/RZXSaveData.swift` exposes `configure()` and a development diagnostic `verifyStorage()` that writes, reads, compares, and deletes a temporary file.

Do not hard-code a simulator/device container path. iOS assigns a different sandbox container path per installation and may change it between installs/restores.

Application Support is appropriate for emulator-managed saves and metadata. If users should see or export saves in the Files app, implement a separate document-export/import workflow rather than exposing the private Application Support directory.

## Expected PSP path mapping

For a configured root such as `<Application Support>/RZX-GOW-iOS/ms0`:

| PSP path | Host path |
|---|---|
| `ms0:/PSP/SAVEDATA` | `<root>/PSP/SAVEDATA` |
| `ms0:/PSP/SAVEDATA/<game-id>/PARAM.SFO` | `<root>/PSP/SAVEDATA/<game-id>/PARAM.SFO` |

Relative components are normalized by the runtime path resolver. Attempts to traverse above the device root using `..` are clamped at the root.

## Validation still required

1. Add `ios/RZXRuntimeBridge.mm` and `ios/RZXSaveData.swift` to the Xcode app target, and set the target's Objective-C Bridging Header to `ios/RZXGOW-Bridging-Header.h`.
2. Call `try RZXSaveData.configure()` before starting the runtime session; call `try RZXSaveData.verifyStorage()` from a development-only diagnostics action.
3. On simulator/device, verify root creation and write/read/delete of a test file.
4. Verify nested directory creation for `PSP/SAVEDATA/<game-id>`.
5. Terminate and relaunch the app; confirm the save remains.
6. Verify two game IDs remain isolated and no path escapes the app-owned root.
7. Test backup policy. If saves should not be included in iCloud/device backups, apply the appropriate Foundation backup-exclusion resource value in the Swift layer.
8. Confirm the runtime does not retain file descriptors across stop/destroy; `rt_io_shutdown()` closes descriptors and disc-image resources.

## Scope and limitations

This change does not yet wire the bridge into an Xcode project/app lifecycle, implement savedata migration, cloud sync, Files app export, or produce a native iOS build. It does not include any game image or copyrighted game data.
