---
title: Mods
---

# Mods

GDScript: `EOS.Mods`. C#: `EOSG.Mods`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

Guide: [Mods](../topics/low-level-features.md#mods).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### ModEnumerationType

SDK: [EOS_EModEnumerationType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-mod-enumeration-type)

| Name | Value |
| --- | --- |
| `Installed` | 0 |
| `AllAvailable` | 1 |

## Functions

### copy_mod_info

```gdscript
EOS.Mods.ModsInterface.copy_mod_info(options: CopyModInfoOptions) -> Dictionary
```

C#: `Mods.ModsInterface.CopyModInfo` returns `CopyModInfoResult`.

SDK: [EOS_Mods_CopyModInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-mods-copy-mod-info)

Options: `CopyModInfoOptions` ([EOS_Mods_CopyModInfoOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-mods-copy-mod-info-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `type` | [ModEnumerationType](#modenumerationtype) |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `enumerated_mods` | [Dictionary (EOS_Mods_ModInfo)](#eos_mods_modinfo) |

### enumerate_mods

```gdscript
EOS.Mods.ModsInterface.enumerate_mods(options: EnumerateModsOptions) -> EOSGRequest
```

C#: `Mods.ModsInterface.EnumerateMods` returns `Request<EnumerateModsResult>`.

SDK: [EOS_Mods_EnumerateMods](https://dev.epicgames.com/docs/api-ref/functions/eos-mods-enumerate-mods)

Options: `EnumerateModsOptions` ([EOS_Mods_EnumerateModsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-mods-enumerate-mods-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `type` | [ModEnumerationType](#modenumerationtype) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `type` | int |

### install_mod

```gdscript
EOS.Mods.ModsInterface.install_mod(options: InstallModOptions) -> EOSGRequest
```

C#: `Mods.ModsInterface.InstallMod` returns `Request<InstallModResult>`.

SDK: [EOS_Mods_InstallMod](https://dev.epicgames.com/docs/api-ref/functions/eos-mods-install-mod)

Options: `InstallModOptions` ([EOS_Mods_InstallModOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-mods-install-mod-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `mod` | [Dictionary (EOS_Mod_Identifier)](#eos_mod_identifier) |  |
| `remove_after_exit` | bool |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `mod` | Dictionary, the `mod` passed in the Options |

### uninstall_mod

```gdscript
EOS.Mods.ModsInterface.uninstall_mod(options: UninstallModOptions) -> EOSGRequest
```

C#: `Mods.ModsInterface.UninstallMod` returns `Request<UninstallModResult>`.

SDK: [EOS_Mods_UninstallMod](https://dev.epicgames.com/docs/api-ref/functions/eos-mods-uninstall-mod)

Options: `UninstallModOptions` ([EOS_Mods_UninstallModOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-mods-uninstall-mod-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `mod` | [Dictionary (EOS_Mod_Identifier)](#eos_mod_identifier) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `mod` | Dictionary, the `mod` passed in the Options |

### update_mod

```gdscript
EOS.Mods.ModsInterface.update_mod(options: UpdateModOptions) -> EOSGRequest
```

C#: `Mods.ModsInterface.UpdateMod` returns `Request<UpdateModResult>`.

SDK: [EOS_Mods_UpdateMod](https://dev.epicgames.com/docs/api-ref/functions/eos-mods-update-mod)

Options: `UpdateModOptions` ([EOS_Mods_UpdateModOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-mods-update-mod-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `mod` | [Dictionary (EOS_Mod_Identifier)](#eos_mod_identifier) |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `mod` | Dictionary, the `mod` passed in the Options |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Mod_Identifier

SDK: [EOS_Mod_Identifier](https://dev.epicgames.com/docs/api-ref/structs/eos-mod-identifier)

| Key | Type |
| --- | --- |
| `namespace_id` | String |
| `item_id` | String |
| `artifact_id` | String |
| `title` | String |
| `version` | String |

### EOS_Mods_ModInfo

SDK: [EOS_Mods_ModInfo](https://dev.epicgames.com/docs/api-ref/structs/eos-mods-mod-info)

| Key | Type |
| --- | --- |
| `type` | [ModEnumerationType](#modenumerationtype) |
| `mods` | Array of Dictionary with `namespace_id` (String), `item_id` (String), `artifact_id` (String), `title` (String), `version` (String) |
