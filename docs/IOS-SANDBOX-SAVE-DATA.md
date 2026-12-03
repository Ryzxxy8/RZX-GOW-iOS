# iOS Sandbox Save-Data Integration

## Status

The runtime I/O layer can now be pointed at an app-owned writable directory. This is a native C-side foundation only: the Swift/Objective-C++ caller has not yet been implemented, and no iOS device test has been run.

## Runtime API

`rt_io_set_ms0(const char *dir)` configures the host directory used for PSP `ms0:` paths.

- The path must be a non-empty, NUL-terminated UTF-8 filesystem path.
- The path must fit in the runtime's 512-byte save-root buffer.
- The directory tree is created before the root is accepted.
- Invalid paths or directory-creation failures leave the previous root unchanged and are logged.
- `rt_io_ms0()` returns the currently configured root.

The runtime creates missing parent directories beneath the configured root when opening a save file for creation, and when handling `sceIoMkdir`. Host path construction is bounds-checked.

## Recommended iOS location

The future Swift wrapper should obtain an app-container URL from Foundation, preferably:

`FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first`

Append an app-specific directory such as `RZX-GOW-iOS/ms0`, create/resolve the URL with Foundation, then pass its filesystem path to `rt_io_set_ms0` through the Objective-C++ bridge.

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

1. Add the Swift/Objective-C++ bridge call using the app's Application Support URL.
2. On simulator/device, verify root creation and write/read/delete of a test file.
3. Verify nested directory creation for `PSP/SAVEDATA/<game-id>`.
4. Terminate and relaunch the app; confirm the save remains.
5. Verify two game IDs remain isolated and no path escapes the app-owned root.
6. Test backup policy. If saves should not be included in iCloud/device backups, apply the appropriate Foundation backup-exclusion resource value in the Swift layer.
7. Confirm the runtime does not retain file descriptors across stop/destroy; `rt_io_shutdown()` closes descriptors and disc-image resources.

## Scope and limitations

This change does not yet implement the Swift bridge, savedata migration, cloud sync, Files app export, or a native iOS build. It does not include any game image or copyrighted game data.
