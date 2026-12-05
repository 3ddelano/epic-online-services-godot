---
title: Achievements
---

# Achievements

GDScript: `EOS.Achievements`. C#: `EOSG.Achievements`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HAchievements](../heos/hachievements.md). Guide: [Achievements](../topics/achievements.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Constants

| Name | Type | Value |
| --- | --- | --- |
| `UNLOCK_TIME_UNDEFINED` | int | `-1` |

## Functions

### add_notify_achievements_unlocked_v2

```gdscript
EOS.Achievements.AchievementsInterface.add_notify_achievements_unlocked_v2(options: AddNotifyAchievementsUnlockedV2Options = new()) -> int
```

C#: `Achievements.AchievementsInterface.AddNotifyAchievementsUnlockedV2` returns `long`.

SDK: [EOS_Achievements_AddNotifyAchievementsUnlockedV2](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-add-notify-achievements-unlocked-v-2)

Emits [`achievements_interface_achievements_unlocked_v2`](#achievements_interface_achievements_unlocked_v2) on each event until the returned id is passed to [`remove_notify_achievements_unlocked()`](#remove_notify_achievements_unlocked).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"achievements_interface_achievements_unlocked_v2"`, to [`remove_notify_achievements_unlocked()`](#remove_notify_achievements_unlocked). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### copy_achievement_definition_v2_by_achievement_id

```gdscript
EOS.Achievements.AchievementsInterface.copy_achievement_definition_v2_by_achievement_id(options: CopyAchievementDefinitionV2ByAchievementIdOptions) -> Dictionary
```

C#: `Achievements.AchievementsInterface.CopyAchievementDefinitionV2ByAchievementId` returns `CopyAchievementDefinitionV2ByAchievementIdResult`.

SDK: [EOS_Achievements_CopyAchievementDefinitionV2ByAchievementId](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-copy-achievement-definition-v-2-by-achievement-id)

Options: `CopyAchievementDefinitionV2ByAchievementIdOptions` ([EOS_Achievements_CopyAchievementDefinitionV2ByAchievementIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-copy-achievement-definition-v-2-by-achievement-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `achievement_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `definition` | [Dictionary (EOS_Achievements_DefinitionV2)](#eos_achievements_definitionv2) |

### copy_achievement_definition_v2_by_index

```gdscript
EOS.Achievements.AchievementsInterface.copy_achievement_definition_v2_by_index(options: CopyAchievementDefinitionV2ByIndexOptions) -> Dictionary
```

C#: `Achievements.AchievementsInterface.CopyAchievementDefinitionV2ByIndex` returns `CopyAchievementDefinitionV2ByIndexResult`.

SDK: [EOS_Achievements_CopyAchievementDefinitionV2ByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-copy-achievement-definition-v-2-by-index)

Options: `CopyAchievementDefinitionV2ByIndexOptions` ([EOS_Achievements_CopyAchievementDefinitionV2ByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-copy-achievement-definition-v-2-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `achievement_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `definition` | [Dictionary (EOS_Achievements_DefinitionV2)](#eos_achievements_definitionv2) |

### copy_all_achievement_definitions_v2

```gdscript
EOS.Achievements.AchievementsInterface.copy_all_achievement_definitions_v2(options: CopyAllAchievementDefinitionsV2Options = new()) -> Array[Dictionary]
```

C#: `Achievements.AchievementsInterface.CopyAllAchievementDefinitionsV2` returns `DefinitionV2[]`.

SDK: [EOS_Achievements_CopyAchievementDefinitionV2ByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-copy-achievement-definition-v-2-by-index)

Calls `get_achievement_definition_count`, then `copy_achievement_definition_v2_by_index` for each index, and returns every item, each a [Dictionary (EOS_Achievements_DefinitionV2)](#eos_achievements_definitionv2). An item the SDK fails to copy is left out with a warning.

### copy_all_player_achievements

```gdscript
EOS.Achievements.AchievementsInterface.copy_all_player_achievements(options: CopyAllPlayerAchievementsOptions) -> Array[Dictionary]
```

C#: `Achievements.AchievementsInterface.CopyAllPlayerAchievements` returns `PlayerAchievement[]`.

SDK: [EOS_Achievements_CopyPlayerAchievementByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-copy-player-achievement-by-index)

Calls `get_player_achievement_count`, then `copy_player_achievement_by_index` for each index, and returns every item, each a [Dictionary (EOS_Achievements_PlayerAchievement)](#eos_achievements_playerachievement). An item the SDK fails to copy is left out with a warning.

Options: `CopyAllPlayerAchievementsOptions` ([EOS_Achievements_CopyPlayerAchievementByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-copy-player-achievement-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

### copy_player_achievement_by_achievement_id

```gdscript
EOS.Achievements.AchievementsInterface.copy_player_achievement_by_achievement_id(options: CopyPlayerAchievementByAchievementIdOptions) -> Dictionary
```

C#: `Achievements.AchievementsInterface.CopyPlayerAchievementByAchievementId` returns `CopyPlayerAchievementByAchievementIdResult`.

SDK: [EOS_Achievements_CopyPlayerAchievementByAchievementId](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-copy-player-achievement-by-achievement-id)

Options: `CopyPlayerAchievementByAchievementIdOptions` ([EOS_Achievements_CopyPlayerAchievementByAchievementIdOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-copy-player-achievement-by-achievement-id-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |
| `achievement_id` | String |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `achievement` | [Dictionary (EOS_Achievements_PlayerAchievement)](#eos_achievements_playerachievement) |

### copy_player_achievement_by_index

```gdscript
EOS.Achievements.AchievementsInterface.copy_player_achievement_by_index(options: CopyPlayerAchievementByIndexOptions) -> Dictionary
```

C#: `Achievements.AchievementsInterface.CopyPlayerAchievementByIndex` returns `CopyPlayerAchievementByIndexResult`.

SDK: [EOS_Achievements_CopyPlayerAchievementByIndex](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-copy-player-achievement-by-index)

Options: `CopyPlayerAchievementByIndexOptions` ([EOS_Achievements_CopyPlayerAchievementByIndexOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-copy-player-achievement-by-index-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |
| `achievement_index` | int |  |

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `achievement` | [Dictionary (EOS_Achievements_PlayerAchievement)](#eos_achievements_playerachievement) |

### get_achievement_definition_count

```gdscript
EOS.Achievements.AchievementsInterface.get_achievement_definition_count(options: GetAchievementDefinitionCountOptions = new()) -> int
```

C#: `Achievements.AchievementsInterface.GetAchievementDefinitionCount` returns `long`.

SDK: [EOS_Achievements_GetAchievementDefinitionCount](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-get-achievement-definition-count)

### get_player_achievement_count

```gdscript
EOS.Achievements.AchievementsInterface.get_player_achievement_count(options: GetPlayerAchievementCountOptions) -> int
```

C#: `Achievements.AchievementsInterface.GetPlayerAchievementCount` returns `long`.

SDK: [EOS_Achievements_GetPlayerAchievementCount](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-get-player-achievement-count)

Options: `GetPlayerAchievementCountOptions` ([EOS_Achievements_GetPlayerAchievementCountOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-get-player-achievement-count-options))

| Field | Type | Notes |
| --- | --- | --- |
| `user_id` | String | defaults to the local user |

### query_definitions

```gdscript
EOS.Achievements.AchievementsInterface.query_definitions(options: QueryDefinitionsOptions) -> EOSGRequest
```

C#: `Achievements.AchievementsInterface.QueryDefinitions` returns `Request<QueryDefinitionsResult>`.

SDK: [EOS_Achievements_QueryDefinitions](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-query-definitions)

Options: `QueryDefinitionsOptions` ([EOS_Achievements_QueryDefinitionsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-query-definitions-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |

### query_player_achievements

```gdscript
EOS.Achievements.AchievementsInterface.query_player_achievements(options: QueryPlayerAchievementsOptions) -> EOSGRequest
```

C#: `Achievements.AchievementsInterface.QueryPlayerAchievements` returns `Request<QueryPlayerAchievementsResult>`.

SDK: [EOS_Achievements_QueryPlayerAchievements](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-query-player-achievements)

Options: `QueryPlayerAchievementsOptions` ([EOS_Achievements_QueryPlayerAchievementsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-query-player-achievements-options))

| Field | Type | Notes |
| --- | --- | --- |
| `local_user_id` | String | defaults to the local user |
| `target_user_id` | String | defaults to the local user |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `local_user_id` | String |
| `target_user_id` | String |

### remove_notify_achievements_unlocked

```gdscript
EOS.Achievements.AchievementsInterface.remove_notify_achievements_unlocked(notification_id: int) -> void
```

C#: `Achievements.AchievementsInterface.RemoveNotifyAchievementsUnlocked` returns `void`.

SDK: [EOS_Achievements_RemoveNotifyAchievementsUnlocked](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-remove-notify-achievements-unlocked)

### unlock_achievements

```gdscript
EOS.Achievements.AchievementsInterface.unlock_achievements(options: UnlockAchievementsOptions) -> EOSGRequest
```

C#: `Achievements.AchievementsInterface.UnlockAchievements` returns `Request<UnlockAchievementsResult>`.

SDK: [EOS_Achievements_UnlockAchievements](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-unlock-achievements)

Options: `UnlockAchievementsOptions` ([EOS_Achievements_UnlockAchievementsOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-unlock-achievements-options))

| Field | Type | Notes |
| --- | --- | --- |
| `user_id` | String | defaults to the local user |
| `achievement_ids` | PackedStringArray |  |

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `user_id` | String |
| `achievements_count` | int |

## Notifications

### achievements_interface_achievements_unlocked_v2

Signal on [`IEOS`](./ieos.md). C#: event `Achievements.AchievementsInterface.AchievementsUnlockedV2`.

SDK: [EOS_Achievements_AddNotifyAchievementsUnlockedV2](https://dev.epicgames.com/docs/api-ref/functions/eos-achievements-add-notify-achievements-unlocked-v-2)

Subscribed when the platform is created, so connect to it without calling `add_notify_achievements_unlocked_v2()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["achievements_interface_achievements_unlocked_v2"]`.

| Key | Type |
| --- | --- |
| `user_id` | String |
| `achievement_id` | String |
| `unlock_time` | int |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Achievements_DefinitionV2

SDK: [EOS_Achievements_DefinitionV2](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-definition-v-2)

| Key | Type |
| --- | --- |
| `achievement_id` | String |
| `unlocked_display_name` | String |
| `unlocked_description` | String |
| `locked_display_name` | String |
| `locked_description` | String |
| `flavor_text` | String |
| `unlocked_icon_url` | String |
| `locked_icon_url` | String |
| `is_hidden` | bool |
| `stat_thresholds` | Array of Dictionary with `name` (String), `threshold` (int) |

### EOS_Achievements_PlayerAchievement

SDK: [EOS_Achievements_PlayerAchievement](https://dev.epicgames.com/docs/api-ref/structs/eos-achievements-player-achievement)

| Key | Type |
| --- | --- |
| `achievement_id` | String |
| `progress` | float |
| `unlock_time` | int |
| `display_name` | String |
| `description` | String |
| `icon_url` | String |
| `flavor_text` | String |
| `stat_infos` | Array of Dictionary with `name` (String), `current_value` (int), `threshold_value` (int) |
