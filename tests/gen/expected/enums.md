---
title: Shared enums
---

# Shared enums

Enums used by several interfaces, generated from `scripts/gen/enums.toml`. SDK enums link to Epic's API reference.

## Top level

GDScript: `EOS.<Enum>`. C#: `EOSG.<Enum>`, with acronyms of three or more letters written as words in C# (`RTCAllocationFailed` is `RtcAllocationFailed`).

### Result

SDK: [EOS_EResult](https://dev.epicgames.com/docs/api-ref/enums/eos-e-result)

| Name | Value |
| --- | --- |
| `Success` | 0 |
| `InvalidParameters` | 10 |
| `BadState` | 38 |
| `WidgetsBroken` | 1000 |

### WidgetPlatformType

SDK: `EOS_WidgetPlatformType` and the `EOS_WPT_*` defines

| Name | Value |
| --- | --- |
| `Unknown` | 0 |
| `Big` | 100 |

### AttributeType

SDK: [EOS_EAttributeType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-attribute-type)

| Name | Value |
| --- | --- |
| `Boolean` | 0 |
| `Int64` | 1 |
| `Double` | 2 |
| `String` | 3 |
