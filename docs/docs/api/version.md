---
title: Version
---

# Version

GDScript: `EOS.Version`. C#: `EOSG.Version`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HPlatform](../heos/hplatform.md). Classes: [EOS](./eos.md), [EOSGRuntime](./eosgruntime.md), [IEOS](./ieos.md), [EOSGRequest](./eosgrequest.md). Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md).

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `COMPANY_NAME` | String | `"Epic Games, Inc."` |
| `COPYRIGHT_STRING` | String | `"Copyright Epic Games, Inc. All Rights Reserved."` |
| `PRODUCT_NAME` | String | `"Epic Online Services SDK"` |
| `PRODUCT_IDENTIFIER` | String | `"Epic Online Services SDK"` |
| `MAJOR_VERSION` | int | `1` |
| `MINOR_VERSION` | int | `20` |
| `PATCH_VERSION` | int | `1` |
| `HOTFIX_VERSION` | int | `2` |

## Functions

### get_version

```gdscript
EOS.Version.VersionInterface.get_version() -> String
```

C#: `Version.VersionInterface.GetVersion` returns `string`.

SDK: [EOS_GetVersion](https://dev.epicgames.com/docs/api-ref/functions/eos-get-version)
