# Update Guide

Follow these steps to update to a newer version of the plugin:

1. Disable the plugin in the Editor in `Project -> Project Settings -> Plugins`.
2. Delete the `res://addons/epic-online-services-godot` folder.
3. Now you can install the newer version using any of the methods described in [Installation](/docs/installation) section
4. After installing, enable the plugin and restart the Editor.

If you replace the addon files without disabling the plugin, the plugin registers the autoloads added in the new version (`HPresence`, `HStorage`, `HMultiplayer`, `HEcom` and `HUI` in 3.1.0) the next time the Editor loads it. It adds them after your own autoloads and keeps their order. It remembers which autoloads it added in the `eosg/editor/registered_autoloads` Project Setting, so an `H*` autoload you removed yourself stays removed.

Each version's section lists what changed since the version before it. When you skip versions, follow the sections of every version after the one you have.

## Deprecated names in 3.1.0

These names still work and forward to the new ones, so existing games keep running. Move to the new names; the old ones will be removed in a later major version.

| Deprecated | Use instead |
| --- | --- |
| `HLobbyMember.toggle_mute_member_async()` | `HLobbyMember.set_muted_async(muted)` |
| `HLobbyMember.toggle_hard_mute_member_async()` | `HLobbyMember.set_hard_muted_async(muted)` |
| `HLobbyMember.kick_member_async()` | `HLobbyMember.kick_async()` |
| `HLobbyMember.promote_member_async()` | `HLobbyMember.promote_async()` |
| `HLobby.kicked_from_lobby` | `HLobby.left(reason)`. It is also emitted after `leave_async()` (`LeaveReason.LEFT`); check `reason` to tell a kick (`KICKED`), a closed or destroyed lobby (`DESTROYED`) and a lost connection (`DISCONNECTED`) apart. `kicked_from_lobby` keeps firing where it did |
| `HAchievements.get_all_achievements_async()` | `HAchievements.get_achievement_definitions_async()` |
| `HAchievements.achievement_unlocked(data: Dictionary)` | `HAchievements.unlocked(achievement_id: String, unlock_time: int)` |
| `HLobby.add_attribute()` | `HLobby.set_attribute()` |
| `HLobby.add_current_member_attribute()` | `HLobby.set_current_member_attribute()` |
| `HLobby.is_valid()` | `HLobby.is_active()`, like `HSession.is_active()`. It is `false` for a search result the local player is not in, where `is_valid()` is `true` |
| `HLobby.available_slots` | `HLobby.open_slots`, like `HSession.open_slots` |
| The `max_members` key of `HLobbies.create_lobby_async()` | `max_players`, like `HSessions.create_session_async()` and `HMultiplayer.host_async()` |
| The `bucket` key of `HMultiplayer.host_async()` and `quick_join_async()` | `bucket_id`, like `HLobbies` and `HSessions` |

## Breaking changes in 3.1.0

Updating from 3.0.0 to 3.1.0.

### Options fields that take lists are typed, and audio samples arrive as `PackedInt32Array`

Options fields that hold a list of strings or ids are `PackedStringArray`, and the lists of platform ids are `PackedInt64Array`, so the editor checks and completes them. Assigning an `Array` still works: Godot converts it, so `opts.achievement_ids = ["a", "b"]` is unchanged. Code that reads such a field back into an `Array` variable needs the new type.

| Before | After |
| --- | --- |
| `var achievement_ids: Array` in `EOS.Achievements.UnlockAchievementsOptions`, and the same for `Connect.QueryExternalAccountMappingsOptions.external_account_ids`, `QueryProductUserIdMappingsOptions.product_user_ids`, `CustomInvites.SendCustomInviteOptions.target_user_ids`, `Ecom.QueryEntitlementsOptions.entitlement_names`, `QueryEntitlementTokenOptions.entitlement_names`, `QueryOwnershipOptions.catalog_item_ids`, `QueryOwnershipBySandboxIdsOptions.sandbox_ids`, `QueryOwnershipTokenOptions.catalog_item_ids`, `RedeemEntitlementsOptions.entitlement_ids`, `KWS.RequestPermissionsOptions.permission_keys`, `Leaderboards.QueryLeaderboardUserScoresOptions.user_ids`, `Presence.PresenceModificationDeleteDataOptions.records`, `RTCAdmin.QueryJoinRoomTokenOptions.target_user_ids` and `target_user_ip_addresses`, `Sessions.RegisterPlayersOptions.players_to_register`, `UnregisterPlayersOptions.players_to_unregister`, `Stats.QueryStatsOptions.stat_names` and `TitleStorage.QueryFileListOptions.list_of_tags` | `PackedStringArray` |
| `var allowed_platform_ids: Array` in `EOS.Lobby.CreateLobbyOptions`, `LobbyModificationSetAllowedPlatformIdsOptions`, `EOS.Sessions.CreateSessionModificationOptions` and `SessionModificationSetAllowedPlatformIdsOptions` | `PackedInt64Array` |
| `buffer.frames` of the `IEOS.rtc_audio_interface_audio_before_render` and `rtc_audio_interface_audio_before_send` signals was an `Array` of `int` | A `PackedInt32Array`, the type `EOS.RTCAudio.AudioBuffer.frames` already takes, so a buffer can be passed on to `send_audio()` as is. `var frames: Array = data.buffer.frames` now fails; use `PackedInt32Array` |

### C# names follow Godot's C# style, and more C# types are typed

The C# wrappers name everything with one rule, the one Godot's C# API uses: GDScript snake_case names become PascalCase word by word, SCREAMING_CASE constants become PascalCase, and in names that come from the SDK an acronym of three or more letters is written as a word (`RTC` becomes `Rtc`), while two-letter acronyms such as `UI` stay upper case. Methods already followed it, so only classes, enums, events, enum members and constants change. GDScript names are unchanged.

| Before | After |
| --- | --- |
| C#: `EOSG.RTC`, `RTC.RTCInterface` | `EOSG.Rtc`, `Rtc.RtcInterface`. The classes inside keep their names |
| C#: `EOSG.RTCAdmin`, `RTCAdmin.RTCAdminInterface` | `EOSG.RtcAdmin`, `RtcAdmin.RtcAdminInterface` |
| C#: `EOSG.RTCAudio`, `RTCAudio.RTCAudioInterface` | `EOSG.RtcAudio`, `RtcAudio.RtcAudioInterface` |
| C#: `EOSG.RTCData`, `RTCData.RTCDataInterface` | `EOSG.RtcData`, `RtcData.RtcDataInterface` |
| C#: `EOSG.KWS`, `KWS.KWSInterface`, `KWS.KWSPermissionStatus` | `EOSG.Kws`, `Kws.KwsInterface`, `Kws.KwsPermissionStatus` |
| C#: `Lobby.AddNotifyRTCRoomConnectionChangedOptions`, `GetRTCRoomNameOptions`, `IsRTCRoomConnectedOptions`, `JoinRTCRoomOptions`, `LeaveRTCRoomOptions`, `RTCRoomConnectionChangedInfo`, `LobbyRTCRoomJoinActionType` | `Lobby.AddNotifyRtcRoomConnectionChangedOptions`, `GetRtcRoomNameOptions`, `IsRtcRoomConnectedOptions`, `JoinRtcRoomOptions`, `LeaveRtcRoomOptions`, `RtcRoomConnectionChangedInfo`, `LobbyRtcRoomJoinActionType` |
| C#: event `Lobby.LobbyInterface.RTCRoomConnectionChanged` | `Lobby.LobbyInterface.RtcRoomConnectionChanged` |
| C#: `P2P.GetNATTypeOptions`, `QueryNATTypeOptions`, `NATType` | `P2P.GetNatTypeOptions`, `QueryNatTypeOptions`, `NatType` |
| C#: `Platform.RTCBackgroundMode` | `Platform.RtcBackgroundMode` |
| C#: `RTC.RTCParticipantStatus` | `Rtc.RtcParticipantStatus` |
| C#: `RTCAudio.RTCAudioInputStatus`, `RTCAudioOutputStatus`, `RTCAudioStatus` | `RtcAudio.RtcAudioInputStatus`, `RtcAudioOutputStatus`, `RtcAudioStatus` |
| C#: `RTCData.RTCDataStatus` | `RtcData.RtcDataStatus` |
| C#: `Result.RTCAllocationFailed`, `RTCDuplicateSession`, `RTCEmptyRecord`, `RTCReconnectionTimegateExpired`, `RTCRoomAlreadyExists`, `RTCRoomNotFound`, `RTCRoomOptionsMismatch`, `RTCRoomWasLeft`, `RTCShutdownInvoked`, `RTCTooManyParticipants`, `RTCUserBanned`, `RTCUserIsInBlocklist`, `RTCUserKicked`, `RTCVoiceModerationModeMismatch` | `Result.RtcAllocationFailed`, `RtcDuplicateSession`, `RtcEmptyRecord`, `RtcReconnectionTimegateExpired`, `RtcRoomAlreadyExists`, `RtcRoomNotFound`, `RtcRoomOptionsMismatch`, `RtcRoomWasLeft`, `RtcShutdownInvoked`, `RtcTooManyParticipants`, `RtcUserBanned`, `RtcUserIsInBlocklist`, `RtcUserKicked`, `RtcVoiceModerationModeMismatch` |
| C#: `Result.AuthMFARequired`, `EcomCheckoutCTCUnavailable`, `KWSParentEmailMissing`, `KWSUserGraduated`, `ModsIPCFailure`, `ModsInvalidIPCResponse`, `ModsURILaunchFailure`, `PermissionUGCRestriction` | `Result.AuthMfaRequired`, `EcomCheckoutCtcUnavailable`, `KwsParentEmailMissing`, `KwsUserGraduated`, `ModsIpcFailure`, `ModsInvalidIpcResponse`, `ModsUriLaunchFailure`, `PermissionUgcRestriction` |
| C#: `Logging.LogCategory.HTTP`, `KWS`, `RTC`, `RTCAdmin` | `Logging.LogCategory.Http`, `Kws`, `Rtc`, `RtcAdmin` |
| C#: `OnlinePlatformType.PSN`, `XBL` | `OnlinePlatformType.Psn`, `Xbl` |
| C#: `AntiCheatCommonClientSystemConfig.IOMMU` | `AntiCheatCommonClientSystemConfig.Iommu` |
| C#: `UI.OnScreenKeyboardType.URL` | `UI.OnScreenKeyboardType.Url` |
| C#: `Achievements.UNLOCK_TIME_UNDEFINED`, `Connect.CONNECT_TIME_UNDEFINED`, `Leaderboards.LEADERBOARD_TIME_UNDEFINED`, `Stats.STATS_TIME_UNDEFINED` | `Achievements.UnlockTimeUndefined`, `Connect.ConnectTimeUndefined`, `Leaderboards.LeaderboardTimeUndefined`, `Stats.StatsTimeUndefined` |
| C#: `Lobby.SEARCH_BUCKET_ID`, `SEARCH_MINCURRENT_MEMBERS`, `SEARCH_MINSLOTSAVAILABLE` | `Lobby.SearchBucketId`, `SearchMincurrentMembers`, `SearchMinslotsavailable` |
| C#: `Sessions.SEARCH_BUCKET_ID`, `SEARCH_EMPTY_SERVERS_ONLY`, `SEARCH_MINSLOTSAVAILABLE`, `SEARCH_NONEMPTY_SERVERS_ONLY` | `Sessions.SearchBucketId`, `SearchEmptyServersOnly`, `SearchMinslotsavailable`, `SearchNonemptyServersOnly` |
| C#: `RTCData.MAX_PACKET_SIZE_BYTES` | `RtcData.MaxPacketSizeBytes` |
| C#: `Version.COMPANY_NAME`, `COPYRIGHT_STRING`, `PRODUCT_NAME`, `PRODUCT_IDENTIFIER`, `MAJOR_VERSION`, `MINOR_VERSION`, `PATCH_VERSION`, `HOTFIX_VERSION` | `Version.CompanyName`, `CopyrightString`, `ProductName`, `ProductIdentifier`, `MajorVersion`, `MinorVersion`, `PatchVersion`, `HotfixVersion` |

Some C# types changed as well:

```csharp
// Before
var options = Platform.NewCreateOptions();
options["product_id"] = "...";
request.OnReadFileData(chunk => GD.Print(chunk["data_chunk"].AsByteArray().Length));

// After
var options = new Platform.CreateOptions { ProductId = "..." };
var request = PlayerDataStorage.PlayerDataStorageInterface.ReadFile(new PlayerDataStorage.ReadFileOptions { Filename = "save.json" });
request.ReadFileData += chunk => GD.Print(chunk.DataChunk.Length);
```

| Before | After |
| --- | --- |
| C#: every result, struct and notification class had `ResultCode` and `IsSuccess` from `Data`, so `Lobby.LobbyDetailsInfo.IsSuccess` was always `true` | Only the `...Result` classes have them, from their new base class `CallResult`. Structs and notification payloads are plain `Data` |
| C#: `Platform.PlatformInterface.Create(Options)` and `Initialize(Options)`, with `Platform.NewCreateOptions()` and `NewInitializeOptions()` indexed by GDScript field names | `Create(Platform.CreateOptions)` and `Initialize(Platform.InitializeOptions)` with typed properties, and `Platform.RtcOptions` for `CreateOptions.RtcOptions`. `NewCreateOptions()` and `NewInitializeOptions()` still work, are marked obsolete and return the typed classes |
| C#: `HPlatform.InitializeAsync(Options)` and `CreatePlatformAsync(Options)` | Take `Platform.InitializeOptions` and `Platform.CreateOptions` |
| C#: `FileTransferRequest<T>.OnReadFileData()`, `OnWriteFileData()` and `OnFileTransferProgress()` with `Action<Dictionary>`, which could not be removed | The `ReadFileData`, `WriteFileData` and `FileTransferProgress` events with `ReadFileDataInfo`, `WriteFileDataInfo` and `FileTransferProgressInfo`. The old methods still work and are marked obsolete |
| C#: `Request<T>.OnProgressed(handler)`, which could not be removed | The `Progressed` event. `OnProgressed()` still works and is marked obsolete |
| C#: `AntiCheatClient.AntiCheatClientInterface.GetSystemRequirementStatus(config)` and `GetPersistentSetting(setting)` returning `Data` | Return `GetSystemRequirementStatusResult` and `GetPersistentSettingResult` |
| C#: `Lobby.LobbyDetailsMemberInfo.Platform` was a `long` | `OnlinePlatformType`. These are typed enums now too: `ClientAction` and `ActionReasonCode` of `AntiCheatClient.PeerActionRequiredInfo` and `AntiCheatServer.ClientActionRequiredInfo`, `ClientAuthStatus` of `AntiCheatClient.PeerAuthStatusChangedInfo` and `AntiCheatServer.ClientAuthStatusChangedInfo`, and `Auth.VerifyIdTokenResult.ExternalAccountIdType` |
| C#: heos events with arguments were `Action<...>`, such as `Action<string, string>` for `HLobbies.LobbyInviteReceived` | A delegate named after the event, such as `HLobbies.LobbyInviteReceivedEventHandler(string inviteId, string senderProductUserId)`. Lambdas and methods subscribe as before; a variable that holds a handler needs the delegate type |
| C#: handle wrappers such as `Lobby.LobbyDetails` released their SDK handle only when .NET collected them | `Handle` implements `IDisposable`: `Dispose()` or `using` releases it right away |

### Low-level calls check integer ranges and anti-cheat ids

Options fields that the SDK stores in fewer than 64 bits, and anti-cheat client and peer ids, are now checked before the SDK is called. A failed check logs which field is wrong and returns the call's `InvalidParameters` value.

| Before | After |
| --- | --- |
| A value outside the field's C type was cut to fit: `EOS.P2P.SetPortRangeOptions.port = 70000` set port 4464, and `max_results = -1` became 4294967295 | Fails with `InvalidParameters`, for example `SetPortRangeOptions.port must be between 0 and 65535.` |
| RTC audio samples outside the 16-bit range wrapped, so 40000 became a negative sample | Clamped to -32768..32767 |
| An anti-cheat call with an id that was never registered (`log_player_spawn`, `receive_message_from_client`, `unregister_client`, ...) made up a new handle and usually returned `Success` | Fails with `InvalidParameters`: register it with `register_client` (server) or `register_peer` (client) first. An empty id is still passed on as no player, for optional fields such as `LogEventOptions.client_handle` |
| Registered anti-cheat ids lived on after `IEOS.platform_interface_release()` | Forgotten on release; register them again on the new platform |
| A call before the platform exists logged `Parameter "s_lobbyInterface" is null.` | Logs `The Lobby interface is not available: create the platform first, or check HPlatform.is_interface_available("Lobby").` |

### `EOS.result_str()`, `is_operation_complete()` and `is_success()` check their argument

They take a `Result` or a Dictionary with an int `result_code`. Anything else now logs an error naming the call and returns a failure value instead of stopping the script.

| Before | After |
| --- | --- |
| `EOS.result_str({})`, `EOS.is_operation_complete({})` and `EOS.is_success({})` raised `Invalid access to property or key 'result_code'` | Log an error and return `""`, `false` and `false` |
| `EOS.result_str(null)` returned `"<null>"`, and `EOS.is_operation_complete("x")` raised a type error | Log an error and return `""` and `false` |

### C# events behave like other C# events

The C# events of the heos wrappers and the low-level notification events now keep every handler you add, and drop handlers of freed objects.

| Before | After |
| --- | --- |
| `HPlatform.OperationFailed += OnFailed` twice called `OnFailed` once, and one `-=` removed it | Calls it twice, and each `-=` removes one, like any C# event |
| `Lobby.LobbyInterface.LobbyUpdateReceived += OnUpdate` twice and `-=` twice kept calling `OnUpdate` | Two `-=` remove both |
| A `Node` that added one of its methods to a low-level notification event and was freed without `-=` was still called, and threw `ObjectDisposedException` | Its handler is not called and the connection is removed, as the heos events already did |

### Anti-cheat client callbacks name the local peer `"self"`

The anti-cheat client signals sent an empty `client_handle` when the SDK meant the local player (`EOS_ANTICHEATCLIENT_PEER_SELF`), as they did before 3.0.0.

| Before | After |
| --- | --- |
| `IEOS.anticheat_client_interface_peer_action_required`, `peer_auth_status_changed` and `message_to_peer` gave `client_handle = ""` for the local player | Give `client_handle = "self"` |

### Handles from a released platform fail instead of crashing

An `EOSG*` handle (`EOSGLobbySearch`, `EOSGLobbyDetails`, ...), a file transfer request or a continuance token belongs to the platform it came from. After `IEOS.platform_interface_release()` its methods now log `<class> has no EOS handle, or the platform it came from was released.` and return their failure value, and passing it in an Options object fails with `InvalidParameters`. This holds after a new platform is created too, so create new handles instead.

| Before | After |
| --- | --- |
| `search.set_lobby_id(opts)` on a search from a released platform returned `Success` and `await search.find(opts).completed` crashed the game | Return `InvalidState` and an `EOSGRequest` already completed with `InvalidState` |
| A handle with no EOS handle logged `Parameter "m_internal" is null.` | Logs `<class> has no EOS handle, or the platform it came from was released.` |

### More user id options default to the local user, and `eos.gd` works without `EOSGRuntime`

Options fields for the local player's own achievements and leaderboard records now default to the logged in user, like `local_user_id` and the stats and presence targets already did. The defaults are read through `EOS.get_local_product_user_id()` and `EOS.get_local_epic_account_id()` when the Options object is made, so `eos.gd` compiles in a `--script` run or a project where the plugin isn't enabled yet, and the defaults there are the user logged in through `EOS.Connect` or `EOS.Auth` when exactly one is. `EOSGRuntime.local_product_user_id` and `local_epic_account_id` keep working.

| Before | After |
| --- | --- |
| `EOS.Achievements.UnlockAchievementsOptions.user_id` and `GetPlayerAchievementCountOptions.user_id` were empty, so `unlock_achievements()` with only `achievement_ids` set failed with `InvalidUser` | Default to the logged in user, so it unlocks for them |
| `CopyPlayerAchievementByIndexOptions.target_user_id` and `CopyAllPlayerAchievementsOptions.target_user_id` were empty, so `copy_all_player_achievements()` with default options returned nothing | Default to the logged in user, like `CopyPlayerAchievementByAchievementIdOptions` and `QueryPlayerAchievementsOptions` |
| `EOS.Leaderboards.CopyLeaderboardRecordByUserIdOptions.user_id` and `CopyLeaderboardUserScoreByUserIdOptions.user_id` were empty | Default to the logged in user. Set them to read another player's record |
| A script naming `EOS` without the `EOSGRuntime` autoload failed to compile with `Identifier "EOSGRuntime" not declared` | Compiles. Options user id fields, `start_time`, `end_time` and `CreateOptions.cache_directory` are typed |

### A login refresh with another account's credentials fails

`HAuth.login_game_services_async()` while a player is logged in, with credentials of the same type as their login, is a refresh after `connect_auth_expiring`. When the credentials belonged to another account, it logged that account in next to the player, replaced `HAuth.product_user_id` and emitted `logged_in` again, without leaving the player's lobbies, sessions or `HMultiplayer` game. It now fails with `InvalidState` and changes nothing. The refresh `HAuth` makes itself after a device id login does the same when the device id now belongs to another product user.

| Before | After |
| --- | --- |
| A refresh with another product user's credentials returned `true`, switched `HAuth.product_user_id` and emitted `logged_in` without `logged_out`; the first user stayed logged in to the SDK and in their lobbies | Returns `false` with `InvalidState` and emits `login_error`. The player keeps their ids, lobbies, sessions and game, and the other account is logged out of the SDK again. To switch accounts, call `HAuth.logout_async()` first, then log in |
| A refresh with credentials that have no product user yet created one and logged it in the same way | Returns `false` with `InvalidState` without creating a product user |

### Id searches that find nothing succeed, and product user ids are checked

A search that finds nothing now always returns an empty array with `Success`, and calls that take a product user id fail when it isn't one.

| Before | After |
| --- | --- |
| `HLobbies.search_by_lobby_id_async()` and `HSessions.search_by_session_id_async()` for a lobby or session that doesn't exist returned an empty array with `NotFound`, emitted `HPlatform.operation_failed` and logged an error | Return an empty array with `Success`, like a bucket or attribute search with no match. Check `lobbies.is_empty()` |
| `HStats.get_stats_async("notauser")` and `HAuth.get_external_accounts_async("notauser")` returned an empty array with `Success`; `HLobby.invite_async()`, `HSession.invite_async()`, `register_players_async()` and `unregister_players_async()` returned `true` | Fail with `InvalidParameters` and log it. The same check runs in `HStats.get_stat_async()`, `HAuth.get_external_account_by_type_async()`, `get_product_user_info_async()`, `HLeaderboards.get_user_rank_async()`, `get_user_scores_async()` and the `search_by_product_user_id_async()` calls. A product user id has 32 hexadecimal characters |

### Low-level calls with `null` options fail with `InvalidParameters`

A low-level `EOS.*` call or `EOSG*` handle method given `null` instead of its Options object crashed the game once the platform existed. It now logs `options is null` and returns its failure value, with or without a platform. Calls whose Options class has no fields still accept `null`.

| Before | After |
| --- | --- |
| `EOS.Sessions.SessionsInterface.create_session_search(null)` after the platform setup crashed the game, and returned `InvalidState` before it | Returns `{result_code = InvalidParameters}` |
| An async call such as `EOS.Lobby.LobbyInterface.create_lobby(null)` crashed the game once the platform existed | Returns an `EOSGRequest` already completed with `InvalidParameters` |
| `EOS.Platform.PlatformInterface.initialize(null)` crashed the game | Returns `InvalidParameters`; `create(null)` returns `false` |
| Handle methods that return a Dictionary, such as `EOSGLobbyDetails.copy_attribute_by_key(null)`, returned `InvalidState` | Return `{result_code = InvalidParameters}` |

### HP2P checks its port range and packet queue sizes

`HP2P.set_port_range()` and `HP2P.set_packet_queue_size()` passed any value to the SDK, which cut it to the size of its field. They now fail with `InvalidParameters` for values outside the SDK's range, and log which value is wrong.

Every failed heos call now logs one error line that starts with its name, like `HP2P.set_port_range failed: ...`. Some failures, like an owner-only lobby call from a member, used to log nothing.

| Before | After |
| --- | --- |
| `set_port_range(70000, 5)` returned `true` and set port 4464 | Returns `false` with `InvalidParameters`. `port` is `0` to `65535`, and `port + max_additional_ports_to_try` must not be above `65535` |
| `set_packet_queue_size(-5, -5)` returned `true` and set a size of `-5` | Returns `false` with `InvalidParameters`. `0` still means no limit |

### A login while logged in fails with `InvalidState`

The `HAuth` login calls no longer log in a second time while a user is logged in. Log out with `HAuth.logout_async()` first to switch users.

| Before | After |
| --- | --- |
| `login_devtool_async()`, `login_anonymous_async()`, `login_account_portal_async()`, `login_launcher_async()`, `login_persistent_auth_async()` and `login_async()` while logged in logged in again, returned `true` and emitted `logged_in`, `logged_in_auth`, `display_name_changed` and `external_account_info_changed` again. An anonymous login after an Epic account login replaced `HAuth.product_user_id` | Return `false` at once with `last_result` `InvalidState`, emit `login_error` and `HPlatform.operation_failed`, and keep the current login. `login_auto_async()` still returns `true` without doing anything |
| `login_game_services_async()` after `connect_auth_expiring` emitted `logged_in` again | Emits `login_refreshed`, like the refreshes `HAuth` makes itself. With credentials of another type than the current login, it fails with `InvalidState` |

### `HPresenceInfo.data` no longer holds the join info

The join info set with `HPresence.set_join_info_async()` is now in the new `HPresenceInfo.join_info` field. EOS stores it as presence data under the `EOS_JoinInfo` key, which `HPresenceInfo.data` no longer includes.

| Before | After |
| --- | --- |
| `info.data.get("EOS_JoinInfo", "")` | `info.join_info` |
| `set_join_info_async("")` failed with `NotConfigured` | Removes the join info |
| `set_data_async({})` and `remove_data_async([])` failed with `PresenceDataLengthInvalid` | Change nothing and return `true` |

### A second platform setup fails with `AlreadyConfigured`

`HPlatform.setup_eos_async()` and `HPlatform.create_platform_async()` no longer retry failures that can't go away. Before, they retried for about 2 seconds, printed an engine error per try and failed with `UnexpectedError`.

| Before | After |
| --- | --- |
| A second `setup_eos_async()` or `create_platform_async()` printed 11 `An EOS platform already exists` errors and failed with `UnexpectedError` | Fails at once with `AlreadyConfigured` and one log line. Check `HPlatform.is_ready()` before setting up again |
| An empty product, sandbox, deployment or client id or client secret in `HCredentials` or `CreateOptions` failed with `UnexpectedError` after the retries | Fails at once with `InvalidParameters`, and the log names the empty option |
| `create_platform_async()` before the SDK was initialized crashed the game | Fails with `NotConfigured` (`EOS.Platform.PlatformInterface.create()` returns `false` with an engine error) |
| `initialize_async()` retried `InvalidParameters` (an empty product name) 10 times and printed `Failed to set logging callback` on every try | Fails at once with `InvalidParameters` |

### Lobby and session attributes of an unsupported type fail

`HLobbies.create_lobby_async()` used to drop an attribute or member attribute with an empty key or a value that isn't a `bool`, `int`, `float` or `String`, and return the lobby without it. It now returns `null` with `EOS.Result.InvalidParameters` before it creates the lobby, like `HSessions.create_session_async()`, and logs the attribute. The attribute setters of `HLobby` and `HSession` now report their failures like the other calls.

| Before | After |
| --- | --- |
| `create_lobby_async({attributes = {pos = Vector2.ONE}})` returned the lobby without `pos` | Returns `null`, `last_result` is `InvalidParameters`, `HPlatform.operation_failed` is emitted and the log names `pos` |
| `HLobby.set_attribute()`, `remove_attribute()`, `set_current_member_attribute()`, `remove_current_member_attribute()`, `HSession.set_attribute()` and `remove_attribute()` returned `false` for an empty key or a bad value and left `last_result` as it was | Set `last_result` to `InvalidParameters` (`InvalidState` for a member attribute when the player isn't in the lobby), emit `operation_failed` and log the attribute; `Success` when they worked |
| `HLobbies.search_async(null)` printed script errors and returned an empty array with `Success`; `HLobbies.create_search(null)` and `HSessions.create_search(null)` crashed the game | Return an empty array or `null` with `InvalidParameters` |

### Logging out leaves lobbies

`HAuth.logout_async()` now leaves every lobby `HLobbies` tracks before it logs out, like it already did for sessions, and destroys the lobbies the player owns. Each `HLobby` emits `left`, and `HLobbies.get_joined_lobbies()` is empty afterwards. Before, the lobbies stayed in EOS with the logged-out player in them and their `HLobby` objects failed with `NotFound` after the next login.

| Before | After |
| --- | --- |
| `logout_async()` kept the player in their lobbies, and the other members still saw them, as owner too | Leaves each lobby, or destroys it when the player owns it, and the other members see the player leave or the lobby close |
| No `left` signal; `get_joined_lobbies()` still returned the lobbies after logout and the next login | `left` with `LEFT` or `DESTROYED`, or `DISCONNECTED` when the SDK logged the player out on its own; `get_joined_lobbies()` is empty |
| On EOS, `HMultiplayer` kept its peer and `lobby` after logout, and `host_async()` failed with `AlreadyPending` until the game called `leave_async()` | `HMultiplayer` leaves the game first: it emits `peer_left` and `ended` (`LEFT`, or `DISCONNECTED` when the SDK logged the player out), and can host or join again after the next login. ENet games are not affected |

### `Dataclass` and `BaseClass` are removed

`dataclass.gd` and `base_class.gd` are gone. The `EOS.*` Options classes and the heos objects (`HLobby`, `HLobbyMember`, `HSession`, `HCredentials`, `HLogMessage` and the result classes `HStat`, `HAchievementData`, `HLeaderboard`, `HLeaderboardRecord`, `HLeaderboardUserScore`, `HUserInfo`, `HExternalAccount`, `HPresenceInfo`, `HStorageFile`, `HOffer`, `HEntitlement`, `HP2PPortRange`, `HP2PPacketQueueInfo`) extend `RefCounted`, so they no longer have the dataclass helpers. Their fields and methods are unchanged.

```gdscript
# Before
var credentials := HCredentials.new().from_dict({product_id = "...", sandbox_id = "..."})
print(credentials.to_dict())
var options := EOS.Achievements.QueryDefinitionsOptions.new().from_dict({local_user_id = "..."})

# After
var credentials := HCredentials.new()
credentials.product_id = "..."
credentials.sandbox_id = "..."
print(credentials)
var options := EOS.Achievements.QueryDefinitionsOptions.new()
options.local_user_id = "..."
```

| Before | After |
| --- | --- |
| `from_dict(dict)` | Removed. Set the fields, or use the heos `from_*` constructors such as `HStat.from_stat()` |
| `to_dict()` | Removed. Read the fields |
| `__name__`, `__options__` | Removed |
| `get_class()` returned the class name, such as `"LoginOptions"` | Returns `"RefCounted"`. `print(object)` shows the class name |
| `print(object)` printed every field, secrets included | Prints the class and its public fields on one line, like `HStat(name="KILLS", value=3, ...)` or `EOS.Connect.LoginOptions(credentials=EOS.Connect.Credentials(token=<hidden>, ...), ...)`. Tokens, `client_secret` and `encryption_key` show `<hidden>`, and `HLogMessage` keeps its `category \| level \| message` text, with the level by name (`Warning`) |

### HSessions returns `HSession` objects

`HSessions` passed the SDK handles (`EOSGSessionModification`, `EOSGSessionDetails`, `EOSGActiveSession`) through and could not start, end, leave or destroy a session or register players. It now works like `HLobbies`: sessions are `HSession` objects with their info, attributes, `update_async()`, `start_async()`, `end_async()`, `register_players_async()`, `unregister_players_async()`, `invite_async()`, `refresh_async()`, `leave_async()`, `destroy_async()` and the `updated` and `left(reason: HSession.LeaveReason)` signals. Searches return an `Array[HSession]`, empty when nothing matches or the search failed. See [Sessions](/docs/topics/sessions).

```gdscript
# Before
var opts := EOS.Sessions.CreateSessionModificationOptions.new()
opts.session_name = "Match"
opts.bucket_id = "deathmatch"
opts.max_players = 4
var mod := HSessions.create_session(opts)
var attr := EOS.Sessions.SessionModificationAddAttributeOptions.new()
attr.key = "map"
attr.value = "desert"
attr.value_type = EOS.AttributeType.String
attr.advertisement_type = EOS.Sessions.SessionAttributeAdvertisementType.Advertise
mod.add_attribute(attr)
await HSessions.update_session_async(mod)

# After
var session := await HSessions.create_session_async("Match", {bucket_id = "deathmatch", max_players = 4, attributes = {map = "desert"}})
```

| Before | After |
| --- | --- |
| `HSessions.create_session(opts) -> EOSGSessionModification`, then `HSessions.update_session_async(modification) -> bool` | Removed. `HSessions.create_session_async(session_name, settings) -> HSession` |
| `HSessions.update_session_async(modification) -> bool` on a created session | Removed. `HSession.set_attribute()`, `remove_attribute()` or its settings, then `HSession.update_async() -> bool` |
| `HSessions.get_active_session(session_name) -> EOSGActiveSession` | Removed. `HSessions.get_session(session_name) -> HSession` |
| `HSessions.join_async(session: EOSGSessionDetails, session_name, presence_enabled) -> bool` | `HSessions.join_async(session: HSession, session_name, presence_enabled) -> HSession` |
| `HSessions.search_by_attribute_async(attributes)` returned an `Array` of `EOSGSessionDetails` or `null` | Returns `Array[HSession]`, empty on failure |
| `HSessions.search_async(session_search)` returned an `Array` of `EOSGSessionDetails` or `null` | Returns `Array[HSession]`, empty on failure |
| `EOS.Sessions.SessionsInterface.register_players()` and the other calls `HSessions` did not wrap | `HSession.register_players_async()`, `unregister_players_async()`, `start_async()`, `end_async()`, `leave_async()`, `destroy_async()`, `invite_async()` |

### heos queries return typed objects

Stats, leaderboards, user info, external accounts and the `HP2P` getters return objects instead of Dictionaries, so the editor autocompletes them and a typo fails when the script loads. Reading a field with a dot (`info.display_name`) keeps working with the same names, except on leaderboard records (below). What breaks is using the result as a Dictionary: `result["key"]`, `result.get("key")`, `result.has("key")`, `result.keys()`, iterating over it, `result.is_empty()`, and comparing with `{}`. A query that fails returns `null` (or an empty array) instead of an empty Dictionary, and the result code is in `last_result` instead of a `result_code` key.

```gdscript
# Before
var info := await HAuth.get_user_info_async()
if not info.is_empty():
	print(info["display_name"])

# After
var info := await HAuth.get_user_info_async()
if info:
	print(info.display_name)
```

| Before | After |
| --- | --- |
| `HStats.get_stats_async()` returned stat Dictionaries | Returns `Array[HStat]` (`name`, `value`, `start_time`, `end_time`, and the new `product_user_id`) |
| `HLeaderboards.get_leaderboard_definitions_async()` returned definition Dictionaries | Returns `Array[HLeaderboard]` (`leaderboard_id`, `stat_name`, `aggregation`, `start_time`, `end_time`) |
| `HLeaderboards.get_leaderboard_records_async()` returned record Dictionaries with `user_id` and `user_display_name` | Returns `Array[HLeaderboardRecord]`, like `get_user_rank_async()`: `user_id` is `product_user_id` and `user_display_name` is `display_name`; `leaderboard_id`, `rank` and `score` are unchanged |
| `HAuth.get_user_info_async()` returned a Dictionary, empty on failure | Returns `HUserInfo` (same fields), `null` on failure |
| `HFriends.get_friends_async()` and `HFriends.friends` held user info Dictionaries | `Array[HUserInfo]` |
| `HAuth.get_external_account_by_type_async()` and `get_product_user_info_async()` returned a Dictionary, empty on failure | Return `HExternalAccount` (same fields), `null` on failure |
| `HAuth.get_external_accounts_async()` returned external account Dictionaries | Returns `Array[HExternalAccount]` |
| `HAuth.external_account_info` was a Dictionary, empty when unknown | `HExternalAccount`, `null` when unknown |
| `HP2P.get_port_range()` returned `result_code`, `port` and `max_additional_ports_to_try`, `0` on failure | Returns `HP2PPortRange` (`port`, `max_additional_ports_to_try`), `null` on failure, code in `HP2P.last_result` |
| `HP2P.get_packet_queue_info()` returned `result_code` and the six queue values, `0` on failure | Returns `HP2PPacketQueueInfo` (the same six fields), `null` on failure, code in `HP2P.last_result` |
| `HPlatform.initialize_async(opts) -> EOS.Result` | `-> bool`, `true` also when the SDK was already initialized, code in `HPlatform.last_result` |
| `HPlatform.set_eos_log_level(category, level) -> EOS.Result` | `-> bool`, code in `HPlatform.last_result` |

### heos members have static types

Every public member of the `H*` autoloads and objects now has a static type, so the editor autocompletes and checks them. Searches return an empty typed array on failure instead of `null`: `if lobbies:` and `for lobby in lobbies:` keep working, `lobbies == null` no longer catches a failure (check `is_empty()` and `HLobbies.last_result`). `HPlatform.task_network_timeout_seconds` is a `float` where `0` (the default) uses the SDK default, and `HPlatform.rtc_options_background_mode` defaults to `EOS.Platform.RTCBackgroundMode.LeaveRooms`, which is what the SDK used before.

| Before | After |
| --- | --- |
| `HLobbies.search_by_product_user_id_async()`, `search_by_attribute_async()`, `search_by_lobby_id_async()`, `search_by_bucket_id_async()`, `search_async()` returned an `Array` or `null` | Return `Array[HLobby]`, empty on failure |
| `HLobbies.query_invites_async()` returned an `Array` or `null` | Returns `Array[String]`, empty on failure |
| `HLobbies.max_search_results`, `presence_enabled`, `local_rtc_options` were untyped | `int`, `bool`, `Dictionary` |
| `HSessions.max_search_results` was untyped | `int` |
| `HPlatform.task_network_timeout_seconds = null` | `HPlatform.task_network_timeout_seconds = 0.0` (the SDK default) |
| `HPlatform.rtc_options_background_mode = null` | `HPlatform.rtc_options_background_mode = EOS.Platform.RTCBackgroundMode.LeaveRooms` |
| `HLobby.attributes`, `HLobbyMember.attributes`, `HAchievementData.stats` were untyped arrays | `Array[Dictionary]` |
| `HLobbyMember.rtc_state` was untyped | `Dictionary` |
| `HLobby.is_owner(product_user_id)`, `HSessions.join_async(..., presence_enabled)` and the `visibility` argument of `HLobby.add_attribute()`, `add_current_member_attribute()` and `make_attribute()` were untyped | `String`, `bool` and `EOS.Lobby.LobbyAttributeVisibility` |
| `HAuth.get_external_accounts_async()`, `HFriends.get_friends_async()`, `HStats.get_stats_async()` and `HLeaderboards.get_leaderboard_definitions_async()` / `get_leaderboard_records_async()` returned `Array` | Return `Array[HExternalAccount]`, `Array[HUserInfo]`, `Array[HStat]`, `Array[HLeaderboard]` and `Array[HLeaderboardRecord]`, see [heos queries return typed objects](#heos-queries-return-typed-objects) |

### heos actions return `bool` and report failures in one place

`HAuth.logout_async()`, `HStats.ingest_stat_async()` and the `HP2P` setters returned an `EOS.Result`; they now return `true` when the call worked, like the other `H*` actions. The result code of the last call is in `last_result` on every `H*` autoload, `HLobby` and `HLobbyMember`, and every failed call also emits `HPlatform.operation_failed(operation, result_code)`. Code that only awaited these calls keeps working.

```gdscript
# Before
var res := await HAuth.logout_async()
if not EOS.is_success(res):
	printerr("Logout failed: ", EOS.result_str(res))

# After
if not await HAuth.logout_async():
	printerr("Logout failed: ", EOS.result_str(HAuth.last_result))
```

| Before | After |
| --- | --- |
| `HAuth.logout_async() -> EOS.Result` | `HAuth.logout_async() -> bool`, code in `HAuth.last_result` |
| `HStats.ingest_stat_async(stat_name, amount) -> EOS.Result` | `HStats.ingest_stat_async(stat_name, amount) -> bool`, code in `HStats.last_result` |
| `HP2P.set_relay_control(relay_control) -> EOS.Result` | `HP2P.set_relay_control(relay_control) -> bool`, code in `HP2P.last_result` |
| `HP2P.set_port_range(port, max_additional_ports_to_try) -> EOS.Result` | `HP2P.set_port_range(port, max_additional_ports_to_try) -> bool`, code in `HP2P.last_result` |
| `HP2P.set_packet_queue_size(incoming, outgoing) -> EOS.Result` | `HP2P.set_packet_queue_size(incoming, outgoing) -> bool`, code in `HP2P.last_result` |
| `HLobby.init_from_id(lobby_id)` returned nothing | Returns `true` when the lobby details were copied |

### C# `UI.KeyCombination` and `UI.InputStateButtonFlags` have their SDK values

In C#, `EOSG.UI.KeyCombination` had the wrong modifier values (`Shift` was `1` instead of `65536`, and `Control_`, `Alt`, `Meta`, `AltGr` and `ValidModifierMask` were wrong too) and no key members, and `EOSG.UI.InputStateButtonFlags` only had `None`. Both are now generated from the SDK, so they match `EOS.UI.KeyCombination` and `EOS.UI.InputStateButtonFlags` in GDScript. Code that compared a key combination against the old C# values must use the SDK values. C# also gains the `EOSG.UI` modifier constants (`Shift`, `Control_`, ...) and the `SEARCH_*` constants of `EOSG.Lobby` and `EOSG.Sessions`. GDScript names and values are unchanged; `EOS.RTC.JoinRoomFlags` adds `None`, `ReservedVoiceFeature` and `ReservedVoiceFeature2`.

### RTC Audio sends its audio buffer as an `AudioBuffer`

`EOS.RTCAudio.RTCAudioInterface.send_audio()`, `add_notify_audio_before_render()`, `add_notify_audio_before_send()`, `query_input_devices_information()` and `query_output_devices_information()` are generated like the other bindings. `SendAudioOptions` now follows `EOS_RTCAudio_SendAudioOptions`: the samples, sample rate and channel count move from the Options into its `buffer`, an `EOS.RTCAudio.AudioBuffer` named after `EOS_RTCAudio_AudioBuffer`. Its fields keep their names, types and defaults (`sample_rate` 48000, `channels` 1). `send_audio()` returns a `Result`. The `rtc_audio_interface_audio_before_render` and `rtc_audio_interface_audio_before_send` signals, their `buffer` Dictionary (`frames_count`, `frames`, `sample_rate`, `channels`) and the `input_devices` and `output_devices` result keys are unchanged.

```gdscript
# Before
var opts := EOS.RTCAudio.SendAudioOptions.new()
opts.room_name = room_name
opts.frames = samples

# After
var buffer := EOS.RTCAudio.AudioBuffer.new()
buffer.frames = samples

var opts := EOS.RTCAudio.SendAudioOptions.new()
opts.room_name = room_name
opts.buffer = buffer
```

In C#, the device queries take an optional Options object and complete with a typed result, and `SendAudio`, `AddNotifyAudioBeforeRender`, `AddNotifyAudioBeforeSend` and the `AudioBeforeRender` and `AudioBeforeSend` events are new.

| Before | After |
| --- | --- |
| `EOS.RTCAudio.SendAudioOptions.frames` | `EOS.RTCAudio.SendAudioOptions.buffer.frames` |
| `EOS.RTCAudio.SendAudioOptions.sample_rate` | `EOS.RTCAudio.SendAudioOptions.buffer.sample_rate` |
| `EOS.RTCAudio.SendAudioOptions.channels` | `EOS.RTCAudio.SendAudioOptions.buffer.channels` |
| `EOS.RTCAudio.SendAudioOptions.local_user_id: String` | `local_user_id`, untyped like the other Options |
| `EOS.RTCAudio.RTCAudioInterface.send_audio()` returning `int` | `send_audio()` returning `EOS.Result` |
| C#: `RTCAudio.RTCAudioInterface.QueryInputDevicesInformation()` returning `Request<Data>` | `RtcAudio.RtcAudioInterface.QueryInputDevicesInformation(RtcAudio.QueryInputDevicesInformationOptions? options = null)` returning `Request<RtcAudio.QueryInputDevicesInformationResult>` |
| C#: `RTCAudio.RTCAudioInterface.QueryOutputDevicesInformation()` returning `Request<Data>` | `RtcAudio.RtcAudioInterface.QueryOutputDevicesInformation(RtcAudio.QueryOutputDevicesInformationOptions? options = null)` returning `Request<RtcAudio.QueryOutputDevicesInformationResult>` |

### Storage file transfers are generated

`EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file()`, `write_file()` and `EOS.TitleStorage.TitleStorageInterface.read_file()` are generated like the other bindings. They keep their names, Options fields, request classes, signals and Dictionary keys, except for the write offset: `write_file()` used to store how many bytes it had sent in `written_buffer_length_bytes` on the caller's `WriteFileOptions`, so two writes started with the same Options object overwrote each other's offset. The offset now lives with the pending request, and `write_file()` keeps the `data` it was called with, so changing `data` on the same Options object for another write no longer changes a write in progress. `read_chunk_length_bytes` and `chunk_length_bytes` are typed `int`, still defaulting to 4096.

In C#, the transfers take the generated `ReadFileOptions` and `WriteFileOptions` classes and return a `FileTransferRequest<T>` with a typed result.

```csharp
// Before
var read = PlayerDataStorage.NewReadFileOptions();
read["filename"] = "save.json";
var request = PlayerDataStorage.PlayerDataStorageInterface.ReadFile(read);

// After
var request = PlayerDataStorage.PlayerDataStorageInterface.ReadFile(new PlayerDataStorage.ReadFileOptions { Filename = "save.json" });
```

| Before | After |
| --- | --- |
| `EOS.PlayerDataStorage.WriteFileOptions.written_buffer_length_bytes` | Removed, the offset is kept with the pending request |
| `file_transfer_progress_callback` signal of `EOSGPlayerDataStorageFileTransferRequest` and `EOSGTitleStorageFileTransferRequest`, which was never emitted | Removed. Progress arrives on the request's `file_transfer_progress` signal |
| C#: `EOSG.PlayerDataStorage.NewReadFileOptions()`, `NewWriteFileOptions()` and `EOSG.TitleStorage.NewReadFileOptions()` | `new PlayerDataStorage.ReadFileOptions()`, `new PlayerDataStorage.WriteFileOptions()` and `new TitleStorage.ReadFileOptions()` |
| C#: `ReadFile(Options options)` and `WriteFile(Options options)` returning `FileTransferRequest` | `ReadFile(ReadFileOptions options)` returning `FileTransferRequest<ReadFileResult>`, `WriteFile(WriteFileOptions options)` returning `FileTransferRequest<WriteFileResult>` |

### Platform desktop crossplay status uses its SDK name

`EOS.Platform.PlatformInterface.get_desktop_crossplay_status_info()` is now generated as `get_desktop_crossplay_status()`, named after `EOS_Platform_GetDesktopCrossplayStatus`. It takes an optional `EOS.Platform.GetDesktopCrossplayStatusOptions` and returns the status under `desktop_crossplay_status_info`, named after the SDK out parameter. The value holds `status` (`EOS.Platform.DesktopCrossplayStatus`) and `service_init_result` as before, and is `null` instead of an empty Dictionary when `result_code` is not `EOS.Result.Success`.

```gdscript
# Before
var status = EOS.Platform.PlatformInterface.get_desktop_crossplay_status_info().desktop_crossplay_status.status

# After
var status = EOS.Platform.PlatformInterface.get_desktop_crossplay_status().desktop_crossplay_status_info.status
```

| Before | After |
| --- | --- |
| `EOS.Platform.PlatformInterface.get_desktop_crossplay_status_info()` | `EOS.Platform.PlatformInterface.get_desktop_crossplay_status(options: EOS.Platform.GetDesktopCrossplayStatusOptions)` |
| `get_desktop_crossplay_status_info()`: `desktop_crossplay_status` | `get_desktop_crossplay_status()`: `desktop_crossplay_status_info` |
| `IEOS.platform_interface_get_desktop_crossplay_status_info()` | `IEOS.platform_interface_get_desktop_crossplay_status(options)` |
| C#: `EOSG.Platform.PlatformInterface.GetDesktopCrossplayStatusInfo()` returning `Data` | `GetDesktopCrossplayStatus(Platform.GetDesktopCrossplayStatusOptions? options = null)` returning `Platform.GetDesktopCrossplayStatusResult` |

### Handle class methods take Options and an explicit attribute type

Methods of the `EOSG*` handle classes (`EOSGLobbyModification`, `EOSGLobbySearch`, `EOSGLobbyDetails`, `EOSGSessionModification`, `EOSGSessionSearch`, `EOSGSessionDetails`, `EOSGActiveSession`, `EOSGPresenceModification` and `EOSGTransaction`) now take one Options object, like the `EOS.<Interface>.<Interface>Interface` functions, instead of positional arguments. Each Options class is named after the handle and the SDK function, in the class of the interface that owns the handle (`EOS.Lobby.LobbyModificationAddAttributeOptions` for `EOS_LobbyModification_AddAttributeOptions`), and its fields are the old parameter names. `local_user_id` in `LobbySearchFindOptions` and `SessionSearchFindOptions` defaults to the signed-in user.

Attribute values no longer pick their type from the Variant. `LobbyModificationAddAttributeOptions`, `LobbyModificationAddMemberAttributeOptions`, `SessionModificationAddAttributeOptions`, `LobbySearchSetParameterOptions` and `SessionSearchSetParameterOptions` have a `value_type` (`EOS.AttributeType`), and `PresenceModificationSetTemplateDataOptions` has a `value_type` (`EOS.Presence.PresenceModificationTemplateType`). The value is sent as that type, so `5` with `value_type = EOS.AttributeType.Double` is `5.0`. A value that does not fit (a String for `Int64`) fails with `EOS.Result.InvalidParameters`. `value_type` defaults to `Boolean`, so set it for every other value. `heos/` keeps picking the type from the value: `HLobby.add_attribute()`, `HLobby.add_current_member_attribute()`, `HLobbies.search_by_attribute_async()` and `HSessions.search_by_attribute_async()` send an `int` as `Int64`, a `float` as `Double`, a `bool` as `Boolean` and a `String` as `String`, as before.

```gdscript
# Before
modification.add_attribute("level", 5, EOS.Lobby.LobbyAttributeVisibility.Public)

# After
var opts := EOS.Lobby.LobbyModificationAddAttributeOptions.new()
opts.key = "level"
opts.value = 5
opts.value_type = EOS.AttributeType.Int64
opts.visibility = EOS.Lobby.LobbyAttributeVisibility.Public
modification.add_attribute(opts)
```

Methods whose SDK Options struct has no fields take `options` as an optional argument and are called as before: `copy_info()`, `get_attribute_count()`, `get_lobby_owner()`, `get_member_count()`, `get_search_result_count()`, `get_registered_player_count()`, `get_session_attribute_count()` and `get_entitlements_count()`. `EOSGTransaction.get_transaction_id()` has no SDK Options struct and is unchanged. In C#, each handle method takes the matching Options class (`Lobby.LobbyModificationAddAttributeOptions`), and `PresenceModificationSetDataOptions.Records` is a `Godot.Collections.Dictionary` and `PresenceModificationDeleteDataOptions.Records` a `string[]`.

| Before | After |
| --- | --- |
| `EOSGActiveSession.get_registered_player_by_index(player_index)` | `get_registered_player_by_index(options: EOS.Sessions.ActiveSessionGetRegisteredPlayerByIndexOptions)` |
| `EOSGLobbyDetails.copy_attribute_by_index(attr_index)` | `copy_attribute_by_index(options: EOS.Lobby.LobbyDetailsCopyAttributeByIndexOptions)` |
| `EOSGLobbyDetails.copy_attribute_by_key(attr_key)` | `copy_attribute_by_key(options: EOS.Lobby.LobbyDetailsCopyAttributeByKeyOptions)` |
| `EOSGLobbyDetails.copy_member_attribute_by_index(target_user_id, attr_index)` | `copy_member_attribute_by_index(options: EOS.Lobby.LobbyDetailsCopyMemberAttributeByIndexOptions)` |
| `EOSGLobbyDetails.copy_member_attribute_by_key(target_user_id, attr_key)` | `copy_member_attribute_by_key(options: EOS.Lobby.LobbyDetailsCopyMemberAttributeByKeyOptions)` |
| `EOSGLobbyDetails.copy_member_info(target_user_id)` | `copy_member_info(options: EOS.Lobby.LobbyDetailsCopyMemberInfoOptions)` |
| `EOSGLobbyDetails.get_member_attribute_count(target_user_id)` | `get_member_attribute_count(options: EOS.Lobby.LobbyDetailsGetMemberAttributeCountOptions)` |
| `EOSGLobbyDetails.get_member_by_index(member_index)` | `get_member_by_index(options: EOS.Lobby.LobbyDetailsGetMemberByIndexOptions)` |
| `EOSGLobbyModification.add_attribute(key, value, visibility)` | `add_attribute(options: EOS.Lobby.LobbyModificationAddAttributeOptions)` |
| `EOSGLobbyModification.add_member_attribute(key, value, visibility)` | `add_member_attribute(options: EOS.Lobby.LobbyModificationAddMemberAttributeOptions)` |
| `EOSGLobbyModification.remove_attribute(key)` | `remove_attribute(options: EOS.Lobby.LobbyModificationRemoveAttributeOptions)` |
| `EOSGLobbyModification.remove_member_attribute(key)` | `remove_member_attribute(options: EOS.Lobby.LobbyModificationRemoveMemberAttributeOptions)` |
| `EOSGLobbyModification.set_allowed_platform_ids(allowed_platform_ids)` | `set_allowed_platform_ids(options: EOS.Lobby.LobbyModificationSetAllowedPlatformIdsOptions)` |
| `EOSGLobbyModification.set_bucket_id(bucket_id)` | `set_bucket_id(options: EOS.Lobby.LobbyModificationSetBucketIdOptions)` |
| `EOSGLobbyModification.set_invites_allowed(invites_allowed)` | `set_invites_allowed(options: EOS.Lobby.LobbyModificationSetInvitesAllowedOptions)` |
| `EOSGLobbyModification.set_max_members(max_members)` | `set_max_members(options: EOS.Lobby.LobbyModificationSetMaxMembersOptions)` |
| `EOSGLobbyModification.set_permission_level(permission_level)` | `set_permission_level(options: EOS.Lobby.LobbyModificationSetPermissionLevelOptions)` |
| `EOSGLobbySearch.copy_search_result_by_index(lobby_index)` | `copy_search_result_by_index(options: EOS.Lobby.LobbySearchCopySearchResultByIndexOptions)` |
| `EOSGLobbySearch.find(local_user_id)` | `find(options: EOS.Lobby.LobbySearchFindOptions)` |
| `EOSGLobbySearch.remove_parameter(key, comparison_op)` | `remove_parameter(options: EOS.Lobby.LobbySearchRemoveParameterOptions)` |
| `EOSGLobbySearch.set_lobby_id(lobby_id)` | `set_lobby_id(options: EOS.Lobby.LobbySearchSetLobbyIdOptions)` |
| `EOSGLobbySearch.set_max_results(max_results)` | `set_max_results(options: EOS.Lobby.LobbySearchSetMaxResultsOptions)` |
| `EOSGLobbySearch.set_parameter(key, value, comparison_op)` | `set_parameter(options: EOS.Lobby.LobbySearchSetParameterOptions)` |
| `EOSGLobbySearch.set_target_user_id(target_user_id)` | `set_target_user_id(options: EOS.Lobby.LobbySearchSetTargetUserIdOptions)` |
| `EOSGPresenceModification.delete_data(records)` | `delete_data(options: EOS.Presence.PresenceModificationDeleteDataOptions)` |
| `EOSGPresenceModification.set_data(records)` | `set_data(options: EOS.Presence.PresenceModificationSetDataOptions)` |
| `EOSGPresenceModification.set_join_info(join_info)` | `set_join_info(options: EOS.Presence.PresenceModificationSetJoinInfoOptions)` |
| `EOSGPresenceModification.set_raw_rich_text(rich_text)` | `set_raw_rich_text(options: EOS.Presence.PresenceModificationSetRawRichTextOptions)` |
| `EOSGPresenceModification.set_status(status)` | `set_status(options: EOS.Presence.PresenceModificationSetStatusOptions)` |
| `EOSGPresenceModification.set_template_data(key, value)` | `set_template_data(options: EOS.Presence.PresenceModificationSetTemplateDataOptions)` |
| `EOSGPresenceModification.set_template_id(template_id)` | `set_template_id(options: EOS.Presence.PresenceModificationSetTemplateIdOptions)` |
| `EOSGSessionDetails.copy_session_attribute_by_index(attr_index)` | `copy_session_attribute_by_index(options: EOS.Sessions.SessionDetailsCopySessionAttributeByIndexOptions)` |
| `EOSGSessionDetails.copy_session_attribute_by_key(attr_key)` | `copy_session_attribute_by_key(options: EOS.Sessions.SessionDetailsCopySessionAttributeByKeyOptions)` |
| `EOSGSessionModification.add_attribute(key, value, advertisement_type)` | `add_attribute(options: EOS.Sessions.SessionModificationAddAttributeOptions)` |
| `EOSGSessionModification.remove_attribute(key)` | `remove_attribute(options: EOS.Sessions.SessionModificationRemoveAttributeOptions)` |
| `EOSGSessionModification.set_allowed_platform_ids(allowed_platform_ids)` | `set_allowed_platform_ids(options: EOS.Sessions.SessionModificationSetAllowedPlatformIdsOptions)` |
| `EOSGSessionModification.set_bucket_id(bucket_id)` | `set_bucket_id(options: EOS.Sessions.SessionModificationSetBucketIdOptions)` |
| `EOSGSessionModification.set_host_address(host_address)` | `set_host_address(options: EOS.Sessions.SessionModificationSetHostAddressOptions)` |
| `EOSGSessionModification.set_invites_allowed(invites_allowed)` | `set_invites_allowed(options: EOS.Sessions.SessionModificationSetInvitesAllowedOptions)` |
| `EOSGSessionModification.set_join_in_progress_allowed(allow_join_in_progress)` | `set_join_in_progress_allowed(options: EOS.Sessions.SessionModificationSetJoinInProgressAllowedOptions)` |
| `EOSGSessionModification.set_max_players(max_players)` | `set_max_players(options: EOS.Sessions.SessionModificationSetMaxPlayersOptions)` |
| `EOSGSessionModification.set_permission_level(permission_level)` | `set_permission_level(options: EOS.Sessions.SessionModificationSetPermissionLevelOptions)` |
| `EOSGSessionSearch.copy_search_result_by_index(session_index)` | `copy_search_result_by_index(options: EOS.Sessions.SessionSearchCopySearchResultByIndexOptions)` |
| `EOSGSessionSearch.find(local_user_id)` | `find(options: EOS.Sessions.SessionSearchFindOptions)` |
| `EOSGSessionSearch.remove_parameter(key, comparison_op)` | `remove_parameter(options: EOS.Sessions.SessionSearchRemoveParameterOptions)` |
| `EOSGSessionSearch.set_max_results(max_search_results)` | `set_max_results(options: EOS.Sessions.SessionSearchSetMaxResultsOptions)` |
| `EOSGSessionSearch.set_parameter(key, value, comparison_op)` | `set_parameter(options: EOS.Sessions.SessionSearchSetParameterOptions)` |
| `EOSGSessionSearch.set_session_id(session_id)` | `set_session_id(options: EOS.Sessions.SessionSearchSetSessionIdOptions)` |
| `EOSGSessionSearch.set_target_user_id(target_user_id)` | `set_target_user_id(options: EOS.Sessions.SessionSearchSetTargetUserIdOptions)` |
| `EOSGTransaction.copy_entitlement_by_index(entitlement_index)` | `copy_entitlement_by_index(options: EOS.Ecom.TransactionCopyEntitlementByIndexOptions)` |


### Options no longer default to the local user as a target or turn on lobby features

These Options fields defaulted to a value the SDK does not pick. They now start like a zeroed SDK struct: an empty user id or `false`. `local_user_id` still defaults to the signed-in user in every Options class, and so do target user ids where reading your own data is a usual call, such as `EOS.Stats.QueryStatsOptions.target_user_id`. Field types follow the other user id fields: the user ids below are now typed `String`. C# options follow the GDScript defaults, and `Connect.ConnectInterface.GetProductUserExternalAccountCount(options)` also needs its `options`.

| Field | Before | After | To keep the old behavior |
| --- | --- | --- | --- |
| `EOS.Friends.AcceptInviteOptions.target_user_id` | The signed-in Epic account | `""` | Set it to the Epic account id whose invite you accept |
| `EOS.Friends.RejectInviteOptions.target_user_id` | The signed-in Epic account | `""` | Set it to the Epic account id whose invite you reject |
| `EOS.Friends.SendInviteOptions.target_user_id` | The signed-in Epic account | `""` | Set it to the Epic account id you invite |
| `EOS.Friends.GetStatusOptions.target_user_id` | The signed-in Epic account | `""` | Set it to the friend's Epic account id |
| `EOS.Connect.TransferDeviceIdAccountOptions.primary_local_user_id` | The signed-in product user | `""` | Set it to the product user id of the primary account |
| `EOS.Connect.TransferDeviceIdAccountOptions.local_device_user_id` | The signed-in product user | `""` | Set it to the product user id of the Device ID account |
| `EOS.Lobby.CreateLobbyOptions.presence_enabled` | `true` | `false` | Set it to `true` |
| `EOS.Lobby.CreateLobbyOptions.allow_invites` | `true` | `false` | Set it to `true` |
| `EOS.Lobby.CreateLobbyOptions.enable_join_by_id` | `true` | `false` | Set it to `true` |
| `EOS.Connect.ConnectInterface.get_product_user_external_account_count(options = GetProductUserExternalAccountCountOptions.new())` | `options` could be left out | `options` is required | Pass `EOS.Connect.GetProductUserExternalAccountCountOptions.new()`; its `target_user_id` still defaults to the signed-in product user |

`HLobbies.create_lobby_async(opts)` passes `opts` to the SDK as is, so the three `CreateLobbyOptions` changes apply to it too. Set the fields you rely on:

```gdscript
var opts := EOS.Lobby.CreateLobbyOptions.new()
opts.bucket_id = "my_bucket"
opts.max_lobby_members = 4
opts.presence_enabled = true
opts.allow_invites = true
opts.enable_join_by_id = true
var lobby: HLobby = await HLobbies.create_lobby_async(opts)
```

`HLobbies.create_lobby_async` also takes a Dictionary of settings with defaults, such as `{max_players = 4, bucket_id = "my_bucket", allow_invites = true}`. Its `presence_enabled` defaults to `true` for a player with an Epic account and `allow_invites` to `true`.

### Notifications subscribed at platform creation can be removed

No change is needed. EOSG still subscribes to the notifications it always did (Auth and Connect login status, Lobby, Sessions, CustomInvites, Friends, Presence, UI, AntiCheat and the others) when the platform is created, and their `IEOS` signals fire once per SDK notification as before.

Each of them now also has `add_notify_*` and `remove_notify_*` in `eos.gd` and C#, like the RTC notifications. `EOS.Platform.PlatformInterface.get_notification_ids()` (C#: `Platform.PlatformInterface.GetNotificationIds()`) returns the ids of the default subscriptions by signal name, until the platform is released. To manage a notification yourself, remove its default subscription first, or its signal fires once per subscription:

```gdscript
var ids := EOS.Platform.PlatformInterface.get_notification_ids()
var default_id: int = ids.lobby_interface_lobby_update_received
EOS.Lobby.LobbyInterface.remove_notify_lobby_update_received(default_id)
var my_id := EOS.Lobby.LobbyInterface.add_notify_lobby_update_received()
```

`EOSGRuntime` and P2P (`EOSGMultiplayerPeer`) need `auth_interface_login_status_changed` and `connect_interface_login_status_changed`, so keep a subscription to both.

### Notification signals use one naming rule

Every notification signal on `IEOS` is named `<interface>_interface_<event>`, with the same interface prefix as the methods and the event from the SDK's `AddNotify<Event>` function. The `_callback` suffix is gone, AntiCheatServer signals use `anticheat_server_interface_` like its methods, and RTC Audio and RTC Data signals gain `_interface`. The SDK log signal, which has no `AddNotify` function, is named after the SDK's `EOS_LogMessage`. Signal arguments are unchanged, and C# events keep their names.

| Before | After |
| --- | --- |
| `IEOS.achievements_interface_achievements_unlocked_v2_callback` | `IEOS.achievements_interface_achievements_unlocked_v2` |
| `IEOS.anticheat_client_interface_client_integrity_violated_callback` | `IEOS.anticheat_client_interface_client_integrity_violated` |
| `IEOS.anticheat_client_interface_message_to_peer_callback` | `IEOS.anticheat_client_interface_message_to_peer` |
| `IEOS.anticheat_client_interface_message_to_server_callback` | `IEOS.anticheat_client_interface_message_to_server` |
| `IEOS.anticheat_client_interface_peer_action_required_callback` | `IEOS.anticheat_client_interface_peer_action_required` |
| `IEOS.anticheat_client_interface_peer_auth_status_changed_callback` | `IEOS.anticheat_client_interface_peer_auth_status_changed` |
| `IEOS.anticheatserver_interface_client_action_required_callback` | `IEOS.anticheat_server_interface_client_action_required` |
| `IEOS.anticheatserver_interface_client_auth_status_changed_callback` | `IEOS.anticheat_server_interface_client_auth_status_changed` |
| `IEOS.anticheatserver_interface_message_to_client_callback` | `IEOS.anticheat_server_interface_message_to_client` |
| `IEOS.custom_invites_interface_custom_invite_accepted_callback` | `IEOS.custom_invites_interface_custom_invite_accepted` |
| `IEOS.custom_invites_interface_custom_invite_received_callback` | `IEOS.custom_invites_interface_custom_invite_received` |
| `IEOS.custom_invites_interface_custom_invite_rejected_callback` | `IEOS.custom_invites_interface_custom_invite_rejected` |
| `IEOS.custom_invites_interface_request_to_join_accepted_callback` | `IEOS.custom_invites_interface_request_to_join_accepted` |
| `IEOS.custom_invites_interface_request_to_join_received_callback` | `IEOS.custom_invites_interface_request_to_join_received` |
| `IEOS.custom_invites_interface_request_to_join_rejected_callback` | `IEOS.custom_invites_interface_request_to_join_rejected` |
| `IEOS.custom_invites_interface_request_to_join_response_received_callback` | `IEOS.custom_invites_interface_request_to_join_response_received` |
| `IEOS.custom_invites_interface_send_custom_native_invite_requested_callback` | `IEOS.custom_invites_interface_send_custom_native_invite_requested` |
| `IEOS.friends_interface_blocked_users_update_callback` | `IEOS.friends_interface_blocked_users_update` |
| `IEOS.friends_interface_friends_update_callback` | `IEOS.friends_interface_friends_update` |
| `IEOS.kws_interface_permissions_update_received_callback` | `IEOS.kws_interface_permissions_update_received` |
| `IEOS.lobby_interface_join_lobby_accepted_callback` | `IEOS.lobby_interface_join_lobby_accepted` |
| `IEOS.lobby_interface_leave_lobby_requested_callback` | `IEOS.lobby_interface_leave_lobby_requested` |
| `IEOS.lobby_interface_lobby_invite_accepted_callback` | `IEOS.lobby_interface_lobby_invite_accepted` |
| `IEOS.lobby_interface_lobby_invite_received_callback` | `IEOS.lobby_interface_lobby_invite_received` |
| `IEOS.lobby_interface_lobby_invite_rejected_callback` | `IEOS.lobby_interface_lobby_invite_rejected` |
| `IEOS.lobby_interface_lobby_member_status_received_callback` | `IEOS.lobby_interface_lobby_member_status_received` |
| `IEOS.lobby_interface_lobby_member_update_received_callback` | `IEOS.lobby_interface_lobby_member_update_received` |
| `IEOS.lobby_interface_lobby_update_received_callback` | `IEOS.lobby_interface_lobby_update_received` |
| `IEOS.lobby_interface_rtc_room_connection_changed_callback` | `IEOS.lobby_interface_rtc_room_connection_changed` |
| `IEOS.lobby_interface_send_lobby_native_invite_requested_callback` | `IEOS.lobby_interface_send_lobby_native_invite_requested` |
| `IEOS.logging_interface_callback` | `IEOS.logging_interface_log_message` |
| `IEOS.presence_interface_join_game_accepted_callback` | `IEOS.presence_interface_join_game_accepted` |
| `IEOS.presence_interface_presence_changed_callback` | `IEOS.presence_interface_on_presence_changed` |
| `IEOS.rtc_audio_audio_before_render` | `IEOS.rtc_audio_interface_audio_before_render` |
| `IEOS.rtc_audio_audio_before_send` | `IEOS.rtc_audio_interface_audio_before_send` |
| `IEOS.rtc_audio_audio_devices_changed` | `IEOS.rtc_audio_interface_audio_devices_changed` |
| `IEOS.rtc_audio_audio_input_state` | `IEOS.rtc_audio_interface_audio_input_state` |
| `IEOS.rtc_audio_audio_output_state` | `IEOS.rtc_audio_interface_audio_output_state` |
| `IEOS.rtc_audio_participant_updated` | `IEOS.rtc_audio_interface_participant_updated` |
| `IEOS.rtc_data_data_received` | `IEOS.rtc_data_interface_data_received` |
| `IEOS.rtc_data_participant_updated` | `IEOS.rtc_data_interface_participant_updated` |
| `IEOS.sessions_interface_join_session_accepted_callback` | `IEOS.sessions_interface_join_session_accepted` |
| `IEOS.sessions_interface_leave_session_requested_callback` | `IEOS.sessions_interface_leave_session_requested` |
| `IEOS.sessions_interface_send_session_native_invite_requested_callback` | `IEOS.sessions_interface_send_session_native_invite_requested` |
| `IEOS.sessions_interface_session_invite_accepted_callback` | `IEOS.sessions_interface_session_invite_accepted` |
| `IEOS.sessions_interface_session_invite_received_callback` | `IEOS.sessions_interface_session_invite_received` |
| `IEOS.sessions_interface_session_invite_rejected_callback` | `IEOS.sessions_interface_session_invite_rejected` |
| `IEOS.ui_interface_display_settings_updated_callback` | `IEOS.ui_interface_display_settings_updated` |
| `IEOS.ui_interface_memory_monitor_callback` | `IEOS.ui_interface_memory_monitor` |

### Result keys follow the SDK out parameter

Copied structs and named string buffers are now returned under the name of their SDK out parameter without `Out`, in snake_case, instead of a name kept from older versions or taken from the struct. `EOS_Presence_CopyPresence` fills `OutPresence`, so `copy_presence()` returns `presence`. The three `copy_info()` handle methods follow their own out parameters, so their keys differ. Handle results (`lobby_details`, `session_details`) and string buffers that fill the SDK's generic `OutBuffer` (`country_code`, `invite_id`) keep their keys. The C# result properties are renamed the same way.

| Before | After |
| --- | --- |
| `EOS.Achievements.AchievementsInterface.copy_achievement_definition_v2_by_achievement_id()`, `copy_achievement_definition_v2_by_index()`: `definition_v2` | `definition` |
| `EOS.Achievements.AchievementsInterface.copy_player_achievement_by_achievement_id()`, `copy_player_achievement_by_index()`: `player_achievement` | `achievement` |
| `EOS.Auth.AuthInterface.copy_user_auth_token()`: `token` | `user_auth_token` |
| `EOS.Ecom.EcomInterface.copy_last_redeemed_entitlement_by_index()`: `entitlement_id` | `redeemed_entitlement_id` |
| `EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_definition_by_index()`, `copy_leaderboard_definition_by_leaderboard_id()`: `definition` | `leaderboard_definition` |
| `EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_record_by_index()`, `copy_leaderboard_record_by_user_id()`: `record` | `leaderboard_record` |
| `EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_user_score_by_index()`, `copy_leaderboard_user_score_by_user_id()`: `user_score` | `leaderboard_user_score` |
| `EOS.Mods.ModsInterface.copy_mod_info()`: `mods` (`ret.mods.mods`) | `enumerated_mods` (`ret.enumerated_mods.mods`) |
| `EOS.Presence.PresenceInterface.copy_presence()`: `presence_info` | `presence` |
| `EOSGLobbyDetails.copy_info()`: `lobby_details` | `lobby_details_info` |
| `EOSGLobbyDetails.copy_member_info()`: `member_info` | `lobby_details_member_info` |
| `EOSGSessionDetails.copy_info()`: `info` | `session_info` |
| `EOSGSessionDetails.copy_session_attribute_by_index()`, `copy_session_attribute_by_key()`: `attribute` | `session_attribute` |
| `EOSGActiveSession.copy_info()`: `info` | `active_session_info` |
| C#: `EOSG.Achievements.CopyAchievementDefinitionV2ByAchievementIdResult.DefinitionV2`, `CopyAchievementDefinitionV2ByIndexResult.DefinitionV2` | `Definition` |
| C#: `EOSG.Achievements.CopyPlayerAchievementByAchievementIdResult.PlayerAchievement`, `CopyPlayerAchievementByIndexResult.PlayerAchievement` | `Achievement` |
| C#: `EOSG.Auth.CopyUserAuthTokenResult.Token` | `UserAuthToken` |
| C#: `EOSG.Ecom.CopyLastRedeemedEntitlementByIndexResult.EntitlementId` | `RedeemedEntitlementId` |
| C#: `EOSG.Leaderboards.CopyLeaderboardDefinitionByIndexResult.Definition`, `CopyLeaderboardDefinitionByLeaderboardIdResult.Definition` | `LeaderboardDefinition` |
| C#: `EOSG.Leaderboards.CopyLeaderboardRecordByIndexResult.Record`, `CopyLeaderboardRecordByUserIdResult.Record` | `LeaderboardRecord` |
| C#: `EOSG.Leaderboards.CopyLeaderboardUserScoreByIndexResult.UserScore`, `CopyLeaderboardUserScoreByUserIdResult.UserScore` | `LeaderboardUserScore` |
| C#: `EOSG.Mods.CopyModInfoResult.Mods` | `EnumeratedMods` |
| C#: `EOSG.Presence.CopyPresenceResult.PresenceInfo` | `Presence` |
| C#: `EOSG.Lobby.LobbyDetailsCopyInfoResult.LobbyDetails` | `LobbyDetailsInfo` |
| C#: `EOSG.Lobby.LobbyDetailsCopyMemberInfoResult.MemberInfo` | `LobbyDetailsMemberInfo` |
| C#: `EOSG.Sessions.SessionDetailsCopyInfoResult.Info` | `SessionInfo` |
| C#: `EOSG.Sessions.SessionDetailsCopySessionAttributeByIndexResult.Attribute`, `SessionDetailsCopySessionAttributeByKeyResult.Attribute` | `SessionAttribute` |
| C#: `EOSG.Sessions.ActiveSessionCopyInfoResult.Info` | `ActiveSessionInfo` |

### Lobby, Sessions and Transaction bindings use their SDK names

A few Lobby and Sessions functions, their Options classes and two `EOSGTransaction` methods had kept older names. They now follow their SDK function like every other binding. Arguments, result keys (`lobby_details`, `session_details`, `active_session`) and behavior are unchanged. The `IEOS` methods behind them are renamed the same way (`IEOS.lobby_interface_copy_lobby_details_handle()`).

| Before | After |
| --- | --- |
| `EOS.Lobby.LobbyInterface.copy_lobby_details()` | `EOS.Lobby.LobbyInterface.copy_lobby_details_handle()` |
| `EOS.Lobby.LobbyInterface.copy_lobby_details_by_invite_id()` | `EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_invite_id()` |
| `EOS.Lobby.LobbyInterface.copy_lobby_details_by_ui_event_id()` | `EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_ui_event_id()` |
| `EOS.Lobby.CopyLobbyDetailsOptions` | `EOS.Lobby.CopyLobbyDetailsHandleOptions` |
| `EOS.Lobby.CopyLobbyDetailsByInviteIdOptions` | `EOS.Lobby.CopyLobbyDetailsHandleByInviteIdOptions` |
| `EOS.Lobby.CopyLobbyDetailsByUiEventIdOptions` | `EOS.Lobby.CopyLobbyDetailsHandleByUiEventIdOptions` |
| `EOS.Lobby.IsRtcRoomConnectedOptions` | `EOS.Lobby.IsRTCRoomConnectedOptions` |
| `EOS.Lobby.GetRtcRoomNameOptions` | `EOS.Lobby.GetRTCRoomNameOptions` |
| `EOS.Sessions.SessionsInterface.copy_active_session_details()` | `EOS.Sessions.SessionsInterface.copy_active_session_handle()` |
| `EOS.Sessions.SessionsInterface.copy_session_details_by_invite_id()` | `EOS.Sessions.SessionsInterface.copy_session_handle_by_invite_id()` |
| `EOS.Sessions.SessionsInterface.copy_session_details_by_ui_event_id()` | `EOS.Sessions.SessionsInterface.copy_session_handle_by_ui_event_id()` |
| `EOS.Sessions.SessionsInterface.copy_session_details_for_presence()` | `EOS.Sessions.SessionsInterface.copy_session_handle_for_presence()` |
| `EOS.Sessions.CopyActiveSessionDetailsOptions` | `EOS.Sessions.CopyActiveSessionHandleOptions` |
| `EOS.Sessions.CopySessionDetailsByInviteIdOptions` | `EOS.Sessions.CopySessionHandleByInviteIdOptions` |
| `EOS.Sessions.CopySessionDetailsByUiEventIdOptions` | `EOS.Sessions.CopySessionHandleByUiEventIdOptions` |
| `EOS.Sessions.CopySessionDetailsForPresenceOptions` | `EOS.Sessions.CopySessionHandleForPresenceOptions` |
| `EOSGTransaction.get_id()` | `EOSGTransaction.get_transaction_id()` |
| `EOSGTransaction.get_entitlement_count()` | `EOSGTransaction.get_entitlements_count()` |
| C#: `EOSG.Lobby.LobbyInterface.CopyLobbyDetails()`, `CopyLobbyDetailsByInviteId()`, `CopyLobbyDetailsByUiEventId()` | `CopyLobbyDetailsHandle()`, `CopyLobbyDetailsHandleByInviteId()`, `CopyLobbyDetailsHandleByUiEventId()` |
| C#: `EOSG.Lobby.CopyLobbyDetailsOptions`, `CopyLobbyDetailsByInviteIdOptions`, `CopyLobbyDetailsByUiEventIdOptions` | `CopyLobbyDetailsHandleOptions`, `CopyLobbyDetailsHandleByInviteIdOptions`, `CopyLobbyDetailsHandleByUiEventIdOptions` |
| C#: `EOSG.Lobby.CopyLobbyDetailsResult`, `CopyLobbyDetailsByInviteIdResult`, `CopyLobbyDetailsByUiEventIdResult` | `CopyLobbyDetailsHandleResult`, `CopyLobbyDetailsHandleByInviteIdResult`, `CopyLobbyDetailsHandleByUiEventIdResult` |
| C#: `EOSG.Sessions.SessionsInterface.CopyActiveSessionDetails()`, `CopySessionDetailsByInviteId()`, `CopySessionDetailsByUiEventId()`, `CopySessionDetailsForPresence()` | `CopyActiveSessionHandle()`, `CopySessionHandleByInviteId()`, `CopySessionHandleByUiEventId()`, `CopySessionHandleForPresence()` |
| C#: `EOSG.Sessions.CopyActiveSessionDetailsOptions`, `CopySessionDetailsByInviteIdOptions`, `CopySessionDetailsByUiEventIdOptions`, `CopySessionDetailsForPresenceOptions` | `CopyActiveSessionHandleOptions`, `CopySessionHandleByInviteIdOptions`, `CopySessionHandleByUiEventIdOptions`, `CopySessionHandleForPresenceOptions` |
| C#: `EOSG.Sessions.CopyActiveSessionDetailsResult`, `CopySessionDetailsByInviteIdResult`, `CopySessionDetailsByUiEventIdResult`, `CopySessionDetailsForPresenceResult` | `CopyActiveSessionHandleResult`, `CopySessionHandleByInviteIdResult`, `CopySessionHandleByUiEventIdResult`, `CopySessionHandleForPresenceResult` |
| C#: `EOSG.Ecom.Transaction.GetId()`, `GetEntitlementCount()` | `GetTransactionId()`, `GetEntitlementsCount()` |

### Interface enums keep their SDK name

Generated interface enums are named after their SDK enum without `EOS_E`, so a few that had dropped part of it are renamed. Their members and values are unchanged. Enums the SDK declares inside an interface namespace keep the name after it (`EOS_UI_EKeyCombination` is `EOS.UI.KeyCombination`, `EOS_Presence_EStatus` is `EOS.Presence.Status`). C# uses the same names under `EOSG` (`EOSG.Auth.AuthScopeFlags`).

| Before | After |
| --- | --- |
| `EOS.AntiCheatClient.PersistentSetting` | `EOS.AntiCheatClient.AntiCheatClientPersistentSetting` |
| `EOS.AntiCheatClient.SystemRequirementStatus` | `EOS.AntiCheatClient.AntiCheatClientSystemRequirementStatus` |
| `EOS.AntiCheatClient.ViolationType` | `EOS.AntiCheatClient.AntiCheatClientViolationType` |
| `EOS.Auth.ScopeFlags` | `EOS.Auth.AuthScopeFlags` |
| `EOS.Ecom.ItemType` | `EOS.Ecom.EcomItemType` |
| `EOS.P2P.NetworkType` | `EOS.P2P.NetworkConnectionType` |
| `EOS.RTC.ParticipantStatus` | `EOS.RTC.RTCParticipantStatus` |
| `EOS.RTCAudio.AudioStatus` | `EOS.RTCAudio.RTCAudioStatus` |
| `EOS.RTCAudio.AudioInputStatus` | `EOS.RTCAudio.RTCAudioInputStatus` |
| `EOS.RTCAudio.AudioOutputStatus` | `EOS.RTCAudio.RTCAudioOutputStatus` |
| `EOS.RTCData.DataStatus` | `EOS.RTCData.RTCDataStatus` |
| `EOS.Sanctions.AppealReason` | `EOS.Sanctions.SanctionAppealReason` |

### Logging and Version are generated like the other interfaces

`EOS.Logging` and `EOS.Version` are generated from the EOS SDK headers. Their functions sit in an `<Interface>Interface` class like every other interface, and the version macros are constants. `HPlatform.set_eos_log_level()` is unchanged. The SDK log signal is renamed to `IEOS.logging_interface_log_message`, see [Notification signals use one naming rule](#notification-signals-use-one-naming-rule).

| Before | After |
| --- | --- |
| `EOS.Logging.set_log_level(category, level)` | `EOS.Logging.LoggingInterface.set_log_level(category, level)` |
| `EOS.Version.VersionInterface.get_constants()` | The constants `EOS.Version.COMPANY_NAME`, `COPYRIGHT_STRING`, `PRODUCT_NAME`, `PRODUCT_IDENTIFIER` (Strings), `MAJOR_VERSION`, `MINOR_VERSION`, `PATCH_VERSION` and `HOTFIX_VERSION` (ints), named like the old Dictionary keys in upper case |
| `IEOS.version_interface_get_constants()` | Removed, use the `EOS.Version` constants |
| C#: `EOSG.Logging.SetLogLevel(category, level)` | `EOSG.Logging.LoggingInterface.SetLogLevel(category, level)` |
| C#: `EOSG.Version.GetVersion()` | `EOSG.Version.VersionInterface.GetVersion()` |
| C#: `EOSG.Version.GetConstants()` | The constants `EOSG.Version.CompanyName`, ..., `HotfixVersion` (`string` and `long`) |

### Result, LogCategory and the shared enums follow the SDK

`EOS.Result`, `EOS.Logging.LogCategory`, `EOS.Logging.LogLevel` and the top-level enums of `eos.gd` (`ExternalAccountType`, `ExternalCredentialType`, `OnlinePlatformType`, `LoginStatus`, `AttributeType`, `AntiCheatCommon*`, `AntiCheatClientMode`) are generated from the EOS SDK headers, and so is `EOS.Auth.LoginCredentialType`. A few members had drifted from the SDK names and are renamed: every `Result` member now keeps its SDK group (`EOS_UI_SocialOverlayLoadError` is `UISocialOverlayLoadError`, like `EOS_Auth_InvalidToken` is `AuthInvalidToken`). `EOS.Result` also gains the SDK's deprecated `MissingParametersDeprecated` (25) and `ConnectLinkAccountFailedMissingNintendoIdAccountDeprecated` (7008). C# uses the same names.

| Before | After |
| --- | --- |
| `EOS.Logging.LogCategory.Ui` | `EOS.Logging.LogCategory.UI` |
| `EOS.Logging.LogCategory.Kws` | `EOS.Logging.LogCategory.KWS` |
| `EOS.Logging.LogCategory.Rtc` | `EOS.Logging.LogCategory.RTC` |
| `EOS.Logging.LogCategory.Http` | `EOS.Logging.LogCategory.HTTP` |
| `EOS.Result.SocialOverlayLoadError` | `EOS.Result.UISocialOverlayLoadError` |
| `EOS.Result.InconsistentVirtualMemoryFunctions` | `EOS.Result.UIInconsistentVirtualMemoryFunctions` |
| `EOS.Result.TooManyParticipants` | `EOS.Result.RTCTooManyParticipants` |
| `EOS.Result.RoomAlreadyExists` | `EOS.Result.RTCRoomAlreadyExists` |
| `EOS.Result.UserKicked` | `EOS.Result.RTCUserKicked` |
| `EOS.Result.UserBanned` | `EOS.Result.RTCUserBanned` |
| `EOS.Result.RoomWasLeft` | `EOS.Result.RTCRoomWasLeft` |
| `EOS.Result.ReconnectionTimegateExpired` | `EOS.Result.RTCReconnectionTimegateExpired` |
| `EOS.Result.ShutdownInvoked` | `EOS.Result.RTCShutdownInvoked` |
| `EOS.Result.UserIsInBlocklist` | `EOS.Result.RTCUserIsInBlocklist` |
| `EOS.Result.AllocationFailed` | `EOS.Result.RTCAllocationFailed` |
| `EOS.Result.VoiceModerationModeMismatch` | `EOS.Result.RTCVoiceModerationModeMismatch` |
| `EOS.Result.EmptyRecord` | `EOS.Result.RTCEmptyRecord` |
| `EOS.Result.RoomOptionsMismatch` | `EOS.Result.RTCRoomOptionsMismatch` |
| `EOS.Result.RoomNotFound` | `EOS.Result.RTCRoomNotFound` |
| `EOS.Result.DuplicateSession` | `EOS.Result.RTCDuplicateSession` |
| `EOS.Result.ParentEmailMissing` | `EOS.Result.KWSParentEmailMissing` |
| `EOS.Result.UserGraduated` | `EOS.Result.KWSUserGraduated` |
| `EOS.Result.ReservedMustReferenceLocalVM` | `EOS.Result.AndroidReservedMustReferenceLocalVM` |
| `EOS.Result.ReservedMustBeNull` | `EOS.Result.AndroidReservedMustBeNull` |
| `EOS.Result.OnNetworkRequestedDeprecatedCallbackNotSet` | `EOS.Result.ConsoleInitOnNetworkRequestedDeprecatedCallbackNotSet` |
| `EOS.Result.CacheStorageSizeKBNotMultipleOf16` | `EOS.Result.ConsoleInitCacheStorageSizeKBNotMultipleOf16` |
| `EOS.Result.CacheStorageSizeKBBelowMinimumSize` | `EOS.Result.ConsoleInitCacheStorageSizeKBBelowMinimumSize` |
| `EOS.Result.CacheStorageSizeKBExceedsMaximumSize` | `EOS.Result.ConsoleInitCacheStorageSizeKBExceedsMaximumSize` |
| `EOS.Result.CacheStorageIndexOutOfRangeRange` | `EOS.Result.ConsoleInitCacheStorageIndexOutOfRangeRange` |
| `EOS.ExternalCredentialType.None` | Removed, it is not in the SDK. `EOS.Connect.Credentials.type` now defaults to `0` (`Epic`) like a zeroed SDK struct instead of `-1`: set it to the credential type you log in with |
| `EOS.Auth.LoginCredentialType.None` | Removed, it is not in the SDK. `EOS.Auth.Credentials.type` now defaults to `0` (`PasswordDeprecated`) like a zeroed SDK struct instead of `-1`: set it to the credential type you log in with. `HAuth` already does |
| `EOS.Auth.LoginCredentialType.Password` | `EOS.Auth.LoginCredentialType.PasswordDeprecated`, after the SDK's `EOS_LCT_Password_DEPRECATED` |
| `EOS.AntiCheatCommonPlayerTakeDamageResult.Downed_DEPRECATED`, `Eliminated_DEPRECATED` | `DownedDeprecated`, `EliminatedDeprecated`: a `_DEPRECATED` suffix becomes `Deprecated` in every enum, as in `EOS.Result` |
| C#: `EOSG.Logging.SetLogLevel(long category, long level)` | `SetLogLevel(Logging.LogCategory category, Logging.LogLevel level)` |

### Non-SDK helpers moved out of `eos.gd`

The low-level API now only has EOS SDK calls and shapes:

| Before | After |
| --- | --- |
| `EOS.is_success(value)` accepted a `bool` and returned it | Takes only an `EOS.Result` or a result Dictionary with `result_code`. Any other value logs an error and returns `false`. `EOS.Platform.PlatformInterface.create()` and `HPlatform.create_platform_async()` return a `bool`: test it directly |
| `EOS.Logging.LogMessage` | `HLogMessage`, emitted by `HPlatform.log_msg` with the same `category`, `level` and `message`. `IEOS.logging_interface_log_message` still sends the SDK's Dictionary |
| `EOS.Logging.LogMessage.from(dict)` | `HLogMessage.new()` with its `category`, `level` and `message` set from the Dictionary |
| `EOS.Auth.AuthInterface.copy_user_auth_token()` returned `token` as an `EOS.Auth.Token` | `user_auth_token` is a Dictionary with the same keys, like other copy results, and `null` when the SDK returns no token. To pass it to `verify_user_auth`, create an `EOS.Auth.Token` and set its fields from the Dictionary, such as `token.set(key, ret.user_auth_token[key])` for each key |
| `EOS.AntiCheatClient.AntiCheatClientInterface.is_available()` and `IEOS.anticheat_client_interface_is_available()` | Removed. `HPlatform.is_anticheat_client_available()` returns whether the game was started through the anti-cheat bootstrapper, without logging an error |
| C#: `EOSG.Auth.CopyUserAuthTokenResult.Token` was an `Options` | `TokenData` |

### Removed `eos.gd` members

These members had no EOS SDK counterpart and are removed from `eos.gd` and the C# wrappers:

| Before | After |
| --- | --- |
| `EOS.get_instance()` | Use the `IEOS` singleton directly |
| `EOS.LogicalCombineOp` | Removed, no replacement. No EOS call takes it |
| `EOS.P2P.ConnectionStatus` | `MultiplayerPeer.ConnectionStatus` (`MultiplayerPeer.CONNECTION_DISCONNECTED`, ...), returned by `EOSGMultiplayerPeer.get_connection_status()` |
| `EOS.P2P.Mode` | `EOSGMultiplayerPeer.Mode` (`EOSGMultiplayerPeer.MODE_SERVER`, ...), returned by `EOSGMultiplayerPeer.get_active_mode()` |

### Android exports

The plugin now sets up Android exports itself (see [Initialization on Android](/docs/topics/initialization#initialization-on-android)). If you added the EOS SDK to `res://android/build` by hand for an older version, delete the `res://android` folder, install the Android build template again, and set **Client ID** under **Epic Online Services** in your Android export preset.

## Breaking changes in 3.0.0

Updating from 2.x to 3.0.0.

### EOS SDK 1.20.1.2

The plugin now ships EOS SDK 1.20.1.2. Changes to existing APIs:

| Before | After |
| --- | --- |
| `selected_account_id` in the results of `EOS.Auth.AuthInterface.login` and `link_account` | Removed: the SDK no longer fills it. Use `local_user_id`, the Epic account that signed in. `HAuth` already does |
| `EOS.UI.ValidModifierMask` and `EOS.UI.KeyCombination.ValidModifierMask` were `983040` | Include the new `AltGr` modifier: `2031616` |
| `EOS.AntiCheatServer.RegisterClientOptions` had no system requirements | New `required_system_config` (`EOS.AntiCheatCommonClientSystemConfig` flags), `None` by default |

New calls: `EOS.Auth.AuthInterface.cancel_login`, `EOS.Presence.PresenceInterface.has_explicit_presence`, and in `EOS.AntiCheatClient.AntiCheatClientInterface`, `get_system_config`, `get_system_requirement_status`, `get_persistent_setting` and `set_persistent_setting`. The Ecom checkout result adds `ctc_token`, `ctc_token_type` and `catalog_region`, `EOS.Auth.LoginFlags` adds `NoInternalRetry`, and `EOS.Result` adds `EcomCheckoutCTCUnavailable`, `RoomNotFound` and `DuplicateSession`.

### Async calls return requests

Every async `EOS.*` call now returns an `EOSGRequest` instead of reporting its result through an `IEOS` signal. Await the request's `completed` signal for that call's result:

```gdscript
# Before
var opts = EOS.Friends.QueryFriendsOptions.new()
EOS.Friends.FriendsInterface.query_friends(opts)
var ret: Dictionary = await IEOS.friends_interface_query_friends_callback

# After
var opts := EOS.Friends.QueryFriendsOptions.new()
var ret: Dictionary = await EOS.Friends.FriendsInterface.query_friends(opts).completed
```

The result Dictionary is the same, except for the removed keys below. Other changes:

| Before | After |
| --- | --- |
| `IEOS.<interface>_interface_<call>_callback` signals | Removed. Use `completed` on the returned request. Notification signals remain, renamed in [Notification signals use one naming rule](#notification-signals-use-one-naming-rule) (`IEOS.lobby_interface_lobby_update_received`, ...) |
| Results that are not final (`EOS.Result.OperationWillRetry`) arrived through the same signal | They arrive as the request's `progressed` signal. `completed` is emitted once, with the final result |
| `client_data` on Options and in results | Removed. Each request only reports its own result, so there is nothing to match |
| `HRequest.tag()` and `HRequest.wait_async()` | Removed with `HRequest`. Use `await call(opts).completed` |
| `success` and `pending` keys in the Auth and Connect login results | Removed. Connect to `progressed` to see a pending login, such as a PIN grant |
| `lobby_search.find()` and `session_search.find()` emitted `IEOS.lobby_search_find_callback` and `IEOS.session_search_find_callback` with the search under `lobby_search`/`session_search` | They return a request: `await lobby_search.find(opts).completed`, with `opts` an `EOS.Lobby.LobbySearchFindOptions` (see [Handle class methods take Options and an explicit attribute type](#handle-class-methods-take-options-and-an-explicit-attribute-type)) |
| `delete_cache()` returned a `Result` and then emitted a signal | Returns a request, completed with the error right away when the SDK rejects the call |
| `read_file()` and `write_file()` returned `EOSGFileTransferRequest` and also emitted `IEOS.*_read_file_data_callback`, `*_file_transfer_progress_callback` and `*_read_file_callback` | Only the request's `read_file_data`, `write_file_data`, `file_transfer_progress` and `completed` signals remain |
| A call made while the platform or interface was missing logged an error and never reported a result | The request completes with `EOS.Result.InvalidState` |

### Lobby native invite requests

The `lobby_interface_send_lobby_native_invite_requested` Dictionary now names the native account id `target_user_native_account_id`, like the matching Sessions and Custom Invites signals and the SDK field `TargetUserNativeAccountId`. It used to be `target_native_account_id`.

### Low-level `EOS.P2P` API

The `EOS.P2P.P2PInterface` functions are now generated from the EOS SDK headers, like the other interfaces. The high-level `HP2P` API is unchanged. If you call `EOS.P2P` directly, update these calls:

| Before | After |
| --- | --- |
| `set_relay_control(relay_control)` | `set_relay_control(options)`, with an `EOS.P2P.SetRelayControlOptions` whose `relay_control` is set |
| `query_nat_type()` | Unchanged call. It now takes an optional `EOS.P2P.QueryNATTypeOptions` and returns a request |
| `get_relay_control()` returned `relay_control` as `NoRelays` on failure | `relay_control` is `null` when `result_code` is not `Success` |
| `get_nat_type()` returned `nat_type` as `Unknown` on failure | `nat_type` is `null` when `result_code` is not `Success` |
| `get_port_range()` returned `port` and `max_additional_ports_to_try`, `0` on failure | Returns `port` and `num_additional_ports_to_try`, `null` when `result_code` is not `Success` |
| `get_packet_queue_info()` returned the six queue values next to `result_code` | Returns them in a `packet_queue_info` Dictionary, `null` when `result_code` is not `Success` |

The getters also take an optional Options object, such as `EOS.P2P.GetRelayControlOptions`.
