# iOS Compatibility Audit

Repository: DrummingBird1/gow-psp-recomp
Target fork: Ryzxxy8/RZX-GOW-iOS
Working branch: feature/rzx-gow-ios-port
Audit status: Initial source review; no iOS build has been run.

## Summary

The upstream project is currently structured as a desktop command-line/runtime executable. It is not yet an iOS app. The core recompilation/runtime code may be reusable, but the host, renderer, entry point, build targets, and storage integration need platform work.

## Findings

| Area | Upstream observation | iOS work / validation |
|---|---|---|
| CMake | Builds `gow_rt` as an executable and fetches pinned third-party dependencies during configuration. | Add an iOS-specific build configuration and app integration target. Review dependency build flags and static-library linkage. |
| SDL3 host | Runtime is built with SDL3 when `GOW_WINDOW=ON`; host code is desktop-oriented. | Integrate SDL3 with the iOS application lifecycle and add touch-to-PSP-button mapping. Validate SDL3 iOS packaging. |
| GPU | `rt_gpu.c` currently requests SPIR-V and DXIL shader formats. No Metal shader path was identified in the reviewed initialization path. | Add and test Metal-compatible shader assets/format handling, or initially use the software renderer as a bring-up path. |
| Save data | POSIX save-data path reads `st.st_mtim`. | Verify Apple SDK struct compatibility and route save files into the app's sandbox Documents/Application Support directory. |
| Fibers | Non-Windows implementation uses `ucontext.h`, `getcontext`, `makecontext`, and `swapcontext`. | Confirm availability and correctness on iOS ARM64. If unsuitable, design an ARM64-compatible context-switch implementation before relying on it. |
| Main/threading | Runtime has a desktop `main(argc, argv)` and uses pthread watchdog logic on non-Windows platforms. | Separate runtime startup from CLI argument parsing; provide an iOS app entry/lifecycle bridge. Test thread behavior under iOS suspension/resume. |
| Audio | Audio is initialized through the host/runtime path. | Validate SDL audio device behavior and iOS audio-session lifecycle, including interruption/resume. |
| Dependencies | CMake downloads pinned sources and builds several static libraries, including libchdr, OpenH264, ATRAC, and other support code. | Verify every dependency builds for iOS arm64 and review platform-specific flags/linkage. Avoid assuming desktop dependency settings are portable. |

## Recommended implementation order

1. Add an iOS build configuration and separate reusable runtime libraries from desktop-only command-line tools.
2. Establish a minimal iOS app launch path with SDL3 and a software-renderer smoke test.
3. Validate fiber/context switching on a physical iOS ARM64 device.
4. Add touch controls and sandboxed save-data paths.
5. Implement and validate the Metal renderer.
6. Test audio, lifecycle interruptions, performance, and save/load on a physical device.

## Important validation notes

- This is a source-level audit, not a successful iOS compile or runtime test.
- SDL GPU Metal testing should be performed on a physical iOS device; do not rely on the simulator for that renderer.
- Do not commit copyrighted game images, disc dumps, decrypted EBOOT files, or other game assets to the repository. Use legally obtained local files for testing.
- Keep all port work on `feature/rzx-gow-ios-port`; do not modify `main`.

## Current branch state at audit start

The fork's `feature/rzx-gow-ios-port` branch was identical to `main` before this audit document was added. No runtime source files have been modified.
