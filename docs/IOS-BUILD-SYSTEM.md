# RZX-GOW-iOS Build System

## Selected architecture

RZX-GOW-iOS uses a hybrid architecture:

- **SwiftUI** owns the iOS application UI and app lifecycle.
- **C/C++** contains the reusable God of War recompilation/runtime code.
- **SDL3** provides the host integration layer where appropriate, including input and audio.
- **Metal** is the target graphics backend for iOS.
- **CMake + Xcode** configure, compile, link, sign, and package the iOS application.

## Build-system refactor status

The root `CMakeLists.txt` now separates the runtime source set from the desktop command-line entry point:

- `gow_runtime` — static library containing the runtime and generated game sources, excluding `runtime/rt_main.c`.
- `gow_rt` — desktop executable containing `runtime/rt_main.c`, linked against `gow_runtime`.
- `gow_disc` — optional desktop disc/EBOOT utility and its PRX-only dependency.

Two switches were added:

- `GOW_BUILD_DESKTOP_RUNTIME` (default `ON`) controls the desktop `gow_rt` executable.
- `GOW_BUILD_DISC_TOOL` (default `ON`) controls `gow_disc` and its PRX decryption-only dependency.

For an iOS-oriented CMake configuration, the intended direction is to disable desktop-only executables while retaining the runtime library:

```sh
-DGOW_BUILD_DESKTOP_RUNTIME=OFF \
-DGOW_BUILD_DISC_TOOL=OFF
```

This is a source/target separation step only. The `gow_runtime` static library is **not yet confirmed iOS-buildable**. Runtime sources still need platform work, including the fiber/context implementation, host/input integration, GPU backend, audio lifecycle, and sandbox storage.

## iOS device toolchain

`cmake/ios/ios-arm64-toolchain.cmake` selects:

- iOS device SDK (`iphoneos`)
- ARM64 architecture
- iOS 15.0 deployment target
- Xcode-compatible cross-compilation settings

The toolchain is intended for the Xcode generator on macOS:

```sh
cmake -S . -B build/ios-device -G Xcode \
  -DCMAKE_TOOLCHAIN_FILE=cmake/ios/ios-arm64-toolchain.cmake \
  -DGOW_BUILD_DESKTOP_RUNTIME=OFF \
  -DGOW_BUILD_DISC_TOOL=OFF
```

**Do not treat this command as a completed app build.** There is not yet an iOS app target or SwiftUI entry point, and all third-party dependencies still need iOS ARM64 validation.

## Remaining work

1. Create an explicit iOS app target and SwiftUI app entry point.
2. Confirm the runtime library can compile for iOS ARM64; resolve fiber/context and platform API incompatibilities.
3. Integrate SDL3 as an iOS-compatible framework/xcframework and validate the required SDL subsystems.
4. Add the Metal renderer path and required shader assets.
5. Add the Swift/Objective-C++ bridge between SwiftUI and the C runtime.
6. Configure signing, bundle identifier, app resources, and physical-device testing.

## Host requirements

A real iOS SDK build and signing workflow requires macOS and Xcode. GitHub Codespaces on Linux or an iPhone terminal can edit source and run suitable host-side checks, but cannot perform Apple's native iOS SDK build/signing workflow.

## Validation policy

- Validate the final Metal renderer on a physical iPhone/iPad; do not assume simulator support.
- Keep all port work on `feature/rzx-gow-ios-port`.
- Do not add copyrighted game images, disc dumps, decrypted EBOOT files, or other proprietary game assets to Git.
