# iOS device toolchain for RZX-GOW-iOS.
# Use with the Xcode generator on macOS with Xcode and its iOS SDK installed.
#
# This file only selects the iOS ARM64 target platform. It does not yet make
# the upstream desktop runtime an iOS application; the root CMake targets
# still need to be split into reusable runtime libraries and iOS app targets.

set(CMAKE_SYSTEM_NAME iOS)

# Physical iPhone/iPad build. Simulator builds should use a separate toolchain
# configuration and are intentionally not mixed with this device toolchain.
set(CMAKE_OSX_SYSROOT iphoneos CACHE STRING "iOS device SDK")
set(CMAKE_OSX_ARCHITECTURES arm64 CACHE STRING "iOS device architecture")
set(CMAKE_OSX_DEPLOYMENT_TARGET "15.0" CACHE STRING "Minimum iOS version")

# Avoid trying to link executable test programs while CMake probes the
# cross-compilation toolchain.
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# Host tools run on macOS; headers, libraries and packages must come from the
# selected iOS SDK/sysroot.
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

set(CMAKE_XCODE_ATTRIBUTE_IPHONEOS_DEPLOYMENT_TARGET "15.0")
