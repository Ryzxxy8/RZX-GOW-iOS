# RZX-GOW-iOS Build System

## Selected architecture

RZX-GOW-iOS uses a hybrid architecture:

- **SwiftUI** owns the iOS application UI and app lifecycle.
- **C/C++** contains the reusable God of War recompilation/runtime code.
- **SDL3** provides the host integration layer where appropriate, including input and audio.
- **Metal** is the target graphics backend for iOS.
- **CMake + Xcode** configure, compile, link, sign, and package the iOS application.

## Current implementation status

This is an incremental port. The upstream root `CMakeLists.txt` currently defines desktop-oriented executable targets, including `gow_rt` and `gow_disc`. Selecting an iOS toolchain alone does **not** turn those executables into an iOS app.

The first build-system step adds:

- `cmake/ios/ios-arm64-toolchain.cmake` — selects the iOS device SDK, ARM64 architecture, and iOS 15.0 deployment target.

Still required before a successful app build:

1. Refactor reusable runtime code into a library instead of linking all runtime sources directly into the desktop `gow_rt` executable.
2. Keep desktop-only tools such as `gow_disc` out of the iOS app target unless a specific supported use is designed.
3. Add an iOS application target and SwiftUI app entry point.
4. Integrate SDL3 as an iOS-compatible framework/xcframework and verify every dependency for iOS ARM64.
5. Add the Metal renderer path and required shader assets.
6. Configure signing, bundle identifier, app resources, and device testing in Xcode.

## Host requirements

A real iOS build requires macOS, Xcode, and the matching iOS SDK. GitHub Codespaces on Linux or an iPhone terminal can edit the source and run host-side checks, but cannot perform Apple's native iOS SDK build/signing workflow.

## Device toolchain

The toolchain file is intended for the Xcode generator on macOS:

```sh
cmake -S . -B build/ios-device -G Xcode \
  -DCMAKE_TOOLCHAIN_FILE=cmake/ios/ios-arm64-toolchain.cmake
```

**Do not treat this command as a completed app build yet.** The current desktop CMake targets still need the refactor listed above. Run the configure/build workflow only after the iOS app target and dependency integration are in place.

## Validation policy

- Validate the final Metal renderer on a physical iPhone/iPad; do not assume simulator support.
- Keep all port work on `feature/rzx-gow-ios-port`.
- Do not add copyrighted game images, disc dumps, decrypted EBOOT files, or other proprietary game assets to Git.
