# iOS C API Boundary Assessment

Status: design/audit only. No iOS launch API is implemented by this document.

Branch: `feature/rzx-gow-ios-port`

## Why a direct Swift bridge is not safe yet

The current runtime is a command-line prototype, not a reusable application core:

- `runtime/rt_main.c` owns the boot sequence in a file-local `run_boot(const BootOptions *)`; its configuration type is private and startup is driven by `main(argc, argv)`.
- The boot path assumes a desktop host: `rt_host_init()`, optional SDL window/GPU setup, frame pacing, audio init/shutdown, and a desktop watchdog thread.
- `runtime/rt_core.c:rt_mem_init()` reserves a 512 MiB guest-memory arena. It now returns a success/failure result instead of terminating the process on allocation failure, has a matching `rt_mem_shutdown()`, and only enables `MAP_NORESERVE` when the platform defines it. This is a portability foundation, not proof that the 512 MiB allocation is acceptable under iOS memory pressure.
- `runtime/rt_fiber.c` uses `ucontext.h`, `getcontext`, `makecontext`, and `swapcontext` on non-Windows. Availability/behavior on iOS ARM64 must be proven or replaced.
- `runtime/rt_gpu.c` is explicitly SDL3 GPU with Vulkan / Direct3D 12 assumptions and selects SPIR-V or DXIL shaders. It has no Metal backend.
- `runtime/rt_host.c` creates an SDL desktop window and polls desktop/gamepad input. It is not yet a UIKit/SwiftUI view or touch-input adapter.
- `runtime/rt_io.c` and save-data code use host filesystem paths. iOS sandbox URLs and security-scoped document access are not integrated.
- Audio initialization/shutdown is currently tied to the one-shot boot path; iOS audio-session interruptions and app background/foreground transitions are not represented.

## Recommended boundary

Do not expose internal structs such as `RtCtx`, `KThread`, SDL handles, or guest-memory pointers to Swift.

Introduce an opaque handle and a narrow C ABI only after the lifecycle is separated from the CLI:

```c
typedef struct RZXGOWCore RZXGOWCore;

typedef enum {
    RZX_GOW_OK = 0,
    RZX_GOW_INVALID_ARGUMENT = 1,
    RZX_GOW_NOT_READY = 2,
    RZX_GOW_OUT_OF_MEMORY = 3,
    RZX_GOW_IO_ERROR = 4,
    RZX_GOW_UNSUPPORTED = 5,
    RZX_GOW_RUNTIME_ERROR = 6
} RZXGOWResult;

RZXGOWResult rzx_gow_create(RZXGOWCore **out_core);
RZXGOWResult rzx_gow_load(RZXGOWCore *core, const char *image_path,
                          const char *disc_path, const char *save_directory);
RZXGOWResult rzx_gow_start(RZXGOWCore *core);
RZXGOWResult rzx_gow_pause(RZXGOWCore *core);
RZXGOWResult rzx_gow_resume(RZXGOWCore *core);
void rzx_gow_stop(RZXGOWCore *core);
void rzx_gow_destroy(RZXGOWCore *core);
```

This is a proposed ABI, not a declaration to ship yet. The implementation must define thread ownership, error propagation, cancellation, and resource teardown before these functions are exported.

## Implementation order

1. Extract boot configuration and lifecycle from `main()` into a reusable runtime session without changing desktop CLI behavior.
2. Add an iOS memory allocator strategy and verify the 512 MiB guest arena against iOS memory pressure.
3. Replace remaining process termination paths (including fatal guest abort handling) with session-scoped error propagation and deterministic cleanup.
4. Replace/validate fiber switching for arm64 iOS; do not assume `ucontext` is available.
5. Add an iOS host adapter: Metal renderer, UIKit/SwiftUI presentation, touch-to-PSP input mapping, sandboxed storage, and AVAudioSession lifecycle.
6. Add the Objective-C/Objective-C++ bridge and Swift wrapper only after steps 1–5 have compilable implementations.
7. Validate with an iOS Simulator build and a physical-device Metal/audio/input test on macOS with Xcode.

## Acceptance checks

- Desktop `gow_rt` and `gow_disc` remain buildable with default options.
- The runtime can be created, loaded, started, paused, resumed, stopped, and destroyed without calling `exit()`.
- Memory allocation failure is returned to the caller rather than terminating the process; full session failure cleanup remains to be implemented.
- No SDL desktop window or Vulkan/D3D12 device is required by the iOS target.
- Swift sees only opaque handles, fixed-width scalar values, and owned strings/buffers.
- No game disc image, decrypted executable, or copyrighted game asset is committed to the repository.

## Current validation

Source inspection only. No CMake configure, compiler build, Xcode build, simulator run, or device test has been performed for this phase.
