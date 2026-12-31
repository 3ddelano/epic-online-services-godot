# 41. Load the native EOS SDK in the Android editor

Status: Accepted

## Context

Gradle packages the EOS SDK from its AAR when exporting a game. The Godot Android editor opens a project directly from device storage. Without a separate `libEOSSDK.so`, it fails to load the extension and scripts that use `IEOS` and `EOSG*` fail to parse (#728).

## Decision

SCons extracts the target ABI's `libEOSSDK.so` from the AAR into the addon and links against that copy. The `android.editor` dependencies in `eosg.gdextension` tell Godot to load it before the extension. Export templates use the AAR alone so Gradle packages the library once per ABI.

## Consequences

The Android and all-platform downloads grow by a compressed copy of the library for each ABI. Editing a project needs no build template. Play still runs in the stock editor app, which lacks Epic's Java classes and the startup hook from [ADR 22](0022-android-export-plugin.md). When the SDK reports `AndroidJavaVMNotStored` there, `HPlatform` explains how to run the game and returns the error without retrying.
