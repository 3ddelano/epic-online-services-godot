---
title: Gadgets
---

# Gadgets

GDScript: `EOS.Gadgets`. C#: `EOSG.Gadgets`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

## Enums

### GadgetLevel

SDK: [EOS_EGadgetLevel](https://dev.epicgames.com/docs/api-ref/enums/eos-e-gadget-level)

| Name | Value |
| --- | --- |
| `Off` | 0 |
| `Loud` | 100 |

### GadgetFlags

SDK: bit flags, the `EOS_GF_*` defines

| Name | Value |
| --- | --- |
| `None` | 0 |
| `NoSound` | 1 |
| `LowPowerUSB` | 2 |
| `WifiOnly` | 4 |

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `VENDOR` | String | `"Gadget Works"` |
| `MAJOR` | int | `3` |
| `LOUD` | int | `100` |

## Functions

### get_vendor

```gdscript
EOS.Gadgets.GadgetsInterface.get_vendor() -> String
```

C#: `Gadgets.GadgetsInterface.GetVendor` returns `string`.

SDK: [EOS_Gadgets_GetVendor](https://dev.epicgames.com/docs/api-ref/functions/eos-gadgets-get-vendor)

### set_level

```gdscript
EOS.Gadgets.GadgetsInterface.set_level(level: GadgetLevel) -> Result
```

C#: `Gadgets.GadgetsInterface.SetLevel` returns `Result`.

SDK: [EOS_Gadgets_SetLevel](https://dev.epicgames.com/docs/api-ref/functions/eos-gadgets-set-level)

Takes effect on the next frame.
