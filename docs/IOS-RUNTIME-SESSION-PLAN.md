# iOS Runtime Session Refactor Plan

## Status

This document records the source-level assessment for extracting a reusable runtime session from the desktop command-line driver. It is a design checkpoint, not an implemented C API. The desktop executable remains the only supported boot entry point until the lifecycle work below is complete.

## Verified current structure

- `runtime/rt_main.c` owns the private `BootOptions` type and a file-local `run_boot(const BootOptions *)` function. The same file owns command-line parsing and `main(argc, argv)`.
- `run_boot` performs image loading, HLE initialization, optional ms0/disc setup, module-start thread creation, host initialization, audio initialization, frame initialization, scheduler execution, reporting, and shutdown.
- `run_boot` returns immediately when image loading, disc opening, host initialization, or audio initialization fails. Those early exits do not currently share a common unwind path.
- `k_run_scheduler(cpu_ms)` is a synchronous call. The scheduler and its state are global in `runtime/rt_thread.c`: `k_now`, `k_cur`, scheduler fiber, sequence counters, dispatch flags, stopping state, and thread/object tables. The public scheduler header exposes run/start/wait functions, but no session reset or pause/resume API.
- Runtime abort handling is also global. `rt_abort` calls a configured hook, then a configured jump buffer, and otherwise terminates the process with `exit(2)`.
- The memory arena is global (`rt_mem`) and now has `rt_mem_init()` / `rt_mem_shutdown()`; the allocator change alone does not reset the rest of the runtime.
- Host, GPU, audio, frames, HLE subsystems, IO, and savedata maintain module-level state. Their public headers expose subsystem init/shutdown functions, but there is not yet a coordinated owner that guarantees reverse-order cleanup and a complete reset for a second run.
- The desktop watchdog is a detached/infinite worker. In boot mode it may terminate the process with `_exit(EXIT_CASE_HUNG)`; this process-oriented behavior cannot be reused as-is inside an iOS application.

## Why the public API is not being added yet

A thin wrapper around `run_boot` would not be a safe iOS API:

1. `run_boot` blocks inside `k_run_scheduler`, so it cannot currently provide responsive SwiftUI pause/resume/stop controls.
2. The scheduler's global state and per-thread fibers have no complete reset/destroy contract.
3. Error paths do not consistently unwind initialized subsystems.
4. Process-exit and watchdog behavior can terminate the whole iOS app rather than report a recoverable runtime error.
5. The host implementation is SDL-oriented; an iOS Metal/UIKit host adapter is still a separate task.

## Required refactor sequence

### Step 1 — Separate configuration from CLI parsing

- Move the reusable boot configuration into an internal runtime header.
- Keep command-line parsing in `rt_main.c`.
- Preserve the existing `gow_rt` command-line behavior and defaults.
- Do not expose SDL types, `KThread`, `RtCtx`, guest-memory pointers, or internal subsystem structures to Swift.

### Step 2 — Introduce a single-owner internal session

- Add an internal `RtSession` object that owns the boot configuration and tracks which initialization stages succeeded.
- Convert boot initialization into explicit stages with a single failure path.
- Unwind only successfully initialized stages, in reverse order.
- Keep global runtime internals behind this owner for the first iteration; do not claim multi-instance support.

### Step 3 — Make scheduler execution controllable

- Design a cooperative stop request that the scheduler checks at safe dispatch/idle boundaries.
- Define pause/resume semantics without switching or destroying a fiber while it is executing.
- Keep watchdogs out of the app runtime; use a session error/status result instead of `_exit`.
- Ensure a stop request can wake a scheduler waiting for virtual-time progress.

### Step 4 — Complete reset and teardown

- Add explicit reset/teardown functions for scheduler objects, threads, fibers, HLE tables/state, IO/disc state, savedata state, audio buffers, frame capture state, host state, and GPU resources.
- Verify repeated create/load/run/stop/destroy cycles in a host test before exposing the API.
- Ensure `rt_mem_shutdown()` is called only after every subsystem has stopped accessing guest memory.

### Step 5 — Add the stable C boundary

Only after the internal lifecycle is reliable, add opaque-handle functions for create, load, start, pause, resume, stop, and destroy. Return structured error codes; never call `exit()` from an app-facing path.

### Step 6 — Add iOS-specific host integration

Implement and test the Metal renderer, touch/controller input, sandbox paths, audio-session interruptions, and foreground/background lifecycle. Then add the Objective-C++ bridge and Swift wrapper.

## Acceptance checks before the C API is considered usable

- Desktop `gow_rt --boot` behavior and existing CLI flags remain unchanged.
- Every partial initialization failure releases all resources acquired earlier in the sequence.
- Stop and pause requests are cooperative and do not interrupt a fiber in an unsafe state.
- No app-facing execution path can call `exit()` or `_exit()`.
- A completed or failed session can be destroyed and a new session can be created in the same process.
- Host-side tests cover normal stop, initialization failure at each stage, runtime abort, and repeated lifecycle cycles.
- Native iOS build and device validation are performed on macOS/Xcode before claiming iOS compatibility.

## Current limitation

No `RtSession`, public iOS C API, Swift bridge, Metal backend, or working iPhone build is implemented by this document. The next code change should begin with Step 1 and preserve the desktop CLI as a compatibility wrapper.
