# Update Guide

Follow these steps to update to a newer version of the plugin:

1. Disable the plugin in the Editor in `Project -> Project Settings -> Plugins`.
2. Delete the `res://addons/epic-online-services-godot` folder.
3. Now you can install the newer version using any of the methods described in [Installation](/docs/installation) section
4. After installing, enable the plugin and restart the Editor.

If you replace the addon files without disabling the plugin, the plugin registers the autoloads added in the new version (`HPresence`, `HStorage`, `HMultiplayer`, `HEcom` and `HUI` in 3.1.0) the next time the Editor loads it. It adds them after your own autoloads and keeps their order. It remembers which autoloads it added in the `eosg/editor/registered_autoloads` Project Setting, so an `H*` autoload you removed yourself stays removed.

Each version's section lists what changed since the version before it. When you skip versions, follow the sections of every version after the one you have.

## Breaking changes in 3.1.0

Updating from 3.0.0 to 3.1.0. Every "Before" below is how 3.0.0 behaved. Things that were added in 3.1 and changed again before the release are described as they are now in [New in 3.1](#new-in-31).

### Where to start

- **You use the `H*` autoloads** (`HAuth`, `HLobbies`, ...): read [All `H*` autoloads](#all-h-autoloads), [Deprecated names](#deprecated-names), and the areas you use: [Setup and platform](#setup-and-platform), [Login and accounts](#login-and-accounts), [Lobbies](#lobbies), [Sessions](#sessions), [P2P and multiplayer](#p2p-and-multiplayer), [Storage](#storage), [Stats, achievements and leaderboards](#stats-achievements-and-leaderboards).
- **You call `EOS.*`, `IEOS` or the `EOSG*` handle classes directly**: read [Low-level `EOS.*` and `IEOS`](#low-level-eos-and-ieos), [`Dataclass` and `BaseClass` are removed](#dataclass-and-baseclass-are-removed), [Storage](#storage) for file transfers, and [P2P and multiplayer](#p2p-and-multiplayer) for `EOSGMultiplayerPeer`.
- **You use C#**: read [C# wrappers](#c-wrappers), then the rows marked "C#:" in [Low-level `EOS.*` and `IEOS`](#low-level-eos-and-ieos) and [Storage](#storage).
- **You export to Android**: read [Build and export](#build-and-export).

### New in 3.1

These are additions. Nothing here breaks 3.0.0 code, but some of it changed during the 3.1 cycle, so the notes below describe the final version.

- New autoloads: `HPresence` (presence and join info), `HStorage` (cloud saves), `HMultiplayer` (one API to host or join a game over ENet or EOS), `HEcom` (ownership, entitlements, offers and checkout) and `HUI` (social overlay). See the [high-level API reference](/docs/heos-reference).
- Every `H*` autoload, `HLobby`, `HLobbyMember` and `HSession` has `last_result`, and `HPlatform.operation_failed(operation, result_code)` reports every failed call. See [Error handling](/docs/topics/error-handling).
- Typed result classes: `HStat`, `HLeaderboard`, `HLeaderboardRecord`, `HLeaderboardUserScore`, `HUserInfo`, `HExternalAccount`, `HPresenceInfo`, `HStorageFile`, `HOffer`, `HEntitlement`, `HP2PPortRange`, `HP2PPacketQueueInfo` and `HLogMessage`.
- `HAuth.is_logged_in()` and `has_epic_account()` (both `false` again after the platform is released), `login_auto_async()`, `cancel_login_async()` (ends a waiting Account Portal login) and the `login_refreshed` signal. `HPlatform.is_ready()`, `is_interface_available()`, `set_network_status()`, and `setup_eos_async()` without arguments reads the credentials from Project Settings.
- `HLobbies.create_lobby_async()` also takes a settings Dictionary (`max_players`, `bucket_id`, `attributes`, ...; `max_members` is accepted as an old name for `max_players`). A bad attribute in it (an empty key, or a value that isn't a `bool`, `int`, `float` or `String`) fails with `InvalidParameters` before the lobby is created. Lobby invites (`query_invites_async()`, `join_by_invite_async()`, `reject_invite_async()`, `lobby_invite_received`, `join_requested`), `get_joined_lobbies()`, `HLobby.left(reason)`, `set_attribute()`, `remove_attribute()` and `invite_async()`.
- `HSessions` works with `HSession` objects, see [Sessions](#sessions). `search_by_session_id_async()` returns an empty array with `Success` when no session matches, and `HSession.invite_async()`, `register_players_async()` and `unregister_players_async()` fail with `InvalidParameters` for an id that isn't a product user id. Registering players who are already registered, or unregistering players who aren't, returns `true`. On a search result, `HSession.set_attribute()`, `remove_attribute()`, `update_async()`, `leave_async()` and `destroy_async()` fail with `InvalidState`. `search_by_product_user_id_async()` needs a logged in player, so it fails on a dedicated server.
- `HMultiplayer.host_async()` and `quick_join_async()` take a settings Dictionary with `bucket_id` (`bucket` is accepted as an old name). On ENet, a `port` outside 1 to 65535, or a `join_async()` address that isn't a host name or IP address with an optional port, fails with `InvalidParameters` before connecting, and a host name that doesn't resolve fails with `NoConnection`. On EOS, `HAuth.logout_async()` ends the game first: `HMultiplayer` emits `peer_left` and `ended` (`LEFT`, or `DISCONNECTED` when the SDK logged the player out) and can host or join again after the next login.
- `HPresence` keeps the join info in `HPresenceInfo.join_info`, not in `HPresenceInfo.data`. `set_join_info_async("")` removes it, and `set_data_async({})` and `remove_data_async([])` change nothing and return `true`. `presence_changed` is emitted only while an Epic account is logged in.
- `HStats.get_stat_async()`, `ingest_async()` for several stats, and `get_stats_async(product_user_id, stat_names)` for another player. `HLeaderboards.get_user_rank_async()` and `get_user_scores_async()`. These, like the other calls that take a product user id, fail with `InvalidParameters` for an id that isn't one.
- Lookups that find nothing follow one rule, see [Results that aren't failures](/docs/topics/error-handling#results-that-arent-failures): `HSessions.get_session()` for a session the player isn't in and `HStorage.load_title_file_async()` for a missing file return `null` or empty bytes with `NotFound`, without an error line or `operation_failed`. `HMultiplayer.leave_async()` during `host_async()`, `join_async()` or `quick_join_async()` logs the cancel at the info level without `operation_failed`, and returns at once while the call searches for a lobby. `HStats.get_stats_async()` with a name that isn't a stat names only the missing stats in its error.
- `HAchievements.unlocked(achievement_id, unlock_time)`, `HFriends.friends` (an `Array[HUserInfo]`), `friends_updated` and friend requests.
- Account Portal login on iOS: `EOS.Auth.AuthInterface.login()` passes the window to show the login in, and the iOS export adds the `eos.<client id>` URL scheme from the new **Client ID** export option under **Epic Online Services**. See [Exporting on iOS](/docs/topics/exporting#ios). The sign-in sheet opens on an iPhone; a finished sign-in isn't tested yet.
- C# wrappers for the `H*` autoloads and classes in `csharp/heos/`. Their events are delegates named after the event, such as `HLobbies.LobbyInviteReceivedEventHandler(string inviteId, string senderProductUserId)`, they keep every handler you add, like any C# event, and `HPlatform.InitializeAsync()` and `CreatePlatformAsync()` take `Platform.InitializeOptions` and `Platform.CreateOptions`.
- Low-level: `add_notify_*` and `remove_notify_*` for every notification, `EOS.Platform.PlatformInterface.get_notification_ids()`, `is_initialized()`, `is_created()`, `copy_all_*` helpers on the handle classes (`EOSGLobbySearch.copy_all_search_results()`, ...), `EOS.get_local_product_user_id()` and `EOS.get_local_epic_account_id()`. In C#, `Lobby.SearchBucketId` and the other `Search*` constants of `Lobby` and `Sessions`, `Lobby.GetRtcRoomNameOptions` and `Lobby.AddNotifyRtcRoomConnectionChangedOptions`.

### Deprecated names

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
| `HPlatform.INITIALIZE_RETRY_DElAY_SEC`, `CREATE_RETRY_DElAY_SEC` | `HPlatform.INITIALIZE_RETRY_DELAY_SEC`, `CREATE_RETRY_DELAY_SEC` |
| C#: `Platform.NewCreateOptions()`, `Platform.NewInitializeOptions()` | `new Platform.CreateOptions { ... }`, `new Platform.InitializeOptions { ... }`, see [C# wrappers](#c-wrappers) |
| C#: `OnReadFileData()`, `OnWriteFileData()`, `OnFileTransferProgress()` of a file transfer request, `Request<T>.OnProgressed()` | The `ReadFileData`, `WriteFileData`, `FileTransferProgress` and `Progressed` events |

### All `H*` autoloads

#### heos actions return `bool` and report failures in one place

`HAuth.logout_async()`, `HStats.ingest_stat_async()`, `HPlatform.initialize_async()`, `HPlatform.set_eos_log_level()` and the `HP2P` setters returned an `EOS.Result`. They now return `true` when the call worked, like the other `H*` actions. The result code of the last call is in `last_result` on every `H*` autoload, `HLobby` and `HLobbyMember`, and every failed call also emits `HPlatform.operation_failed(operation, result_code)`. Code that only awaited these calls keeps working. The rows for each call are in their area below.

Every failed heos call now logs one error line that starts with its name, like `HP2P.set_port_range failed: ...`. Some failures, like an owner-only lobby call from a member, used to log nothing.

```gdscript
# Before
var res := await HAuth.logout_async()
if not EOS.is_success(res):
	printerr("Logout failed: ", EOS.result_str(res))

# After
if not await HAuth.logout_async():
	printerr("Logout failed: ", EOS.result_str(HAuth.last_result))
```

#### heos queries return typed objects

Stats, leaderboards, user info, external accounts and the `HP2P` getters return objects instead of Dictionaries, so the editor autocompletes them and a typo fails when the script loads. Reading a field with a dot (`info.display_name`) keeps working with the same names, except on leaderboard records (see [Stats, achievements and leaderboards](#stats-achievements-and-leaderboards)). What breaks is using the result as a Dictionary: `result["key"]`, `result.get("key")`, `result.has("key")`, `result.keys()`, iterating over it, `result.is_empty()`, and comparing with `{}`. A query that fails returns `null` (or an empty array) instead of an empty Dictionary, and the result code is in `last_result`, not in a `result_code` key.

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

#### heos members have static types

Every public member of the `H*` autoloads and objects now has a static type, so the editor autocompletes and checks them. Searches return an empty typed array on failure instead of `null`: `if lobbies:` and `for lobby in lobbies:` keep working, but `lobbies == null` no longer catches a failure (check `is_empty()` and `last_result`). Lists of results are typed arrays such as `Array[HLobby]` and `Array[HStat]`. The rows for each member are in their area below.

#### `Dataclass` and `BaseClass` are removed

`dataclass.gd` and `base_class.gd` are gone. The `EOS.*` Options classes and the heos objects that extended `BaseClass` (`HCredentials`, `HLobby`, `HLobbyMember` and `HAchievementData`) extend `RefCounted`, so they no longer have the dataclass helpers. Their fields and methods are unchanged. The result classes new in 3.1 are `RefCounted` too.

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
| `print(object)` printed every field, secrets included | Prints the class and its public fields on one line, like `HCredentials(product_name="My Game", ..., client_secret=<hidden>, ...)` or `EOS.Connect.LoginOptions(credentials=EOS.Connect.Credentials(token=<hidden>, ...), ...)`. Tokens, `client_secret` and `encryption_key` show `<hidden>` |

### Setup and platform

#### `set_eos_log_level()` checks its arguments

| Before | After |
| --- | --- |
| `HPlatform.set_eos_log_level(9999, level)`, or a level that isn't an `EOS.Logging.LogLevel`, succeeded and changed nothing | Fails with `InvalidParameters`, and the log names the argument |

#### Calls after the platform is released fail with `NotConfigured`

After `EOS.Platform.PlatformInterface.release()` or `shutdown()`, `HPlatform.is_ready()` returns `false`, so the `H*` calls fail before they reach the SDK.

| Before | After |
| --- | --- |
| `HLobbies.search_by_bucket_id_async()`, `HSessions`, `HP2P` and the other calls printed an engine error (`The Lobby interface is not available...`) and failed | Fail with `NotConfigured` in `last_result` and log `<call> failed: the EOS platform was released` |
| `setup_eos_async()` after a release said the platform already exists | Still fails with `AlreadyConfigured`, as HEOS creates the platform once per run, and says that it was released |

#### A second platform setup fails with `AlreadyConfigured`

`HPlatform.setup_eos_async()` and `HPlatform.create_platform_async()` no longer retry failures that can't go away. Before, they retried for about 2 seconds, printed an engine error per try and returned `false`.

| Before | After |
| --- | --- |
| A second `setup_eos_async()` or `create_platform_async()` printed 11 `An EOS platform already exists` errors and returned `false` after about 2 seconds | Returns `false` at once with `AlreadyConfigured` in `HPlatform.last_result` and logs two lines, `HPlatform.setup_eos_async: the EOS platform already exists. ...` and `HPlatform.setup_eos_async failed: result_code=AlreadyConfigured` (or the same for `create_platform_async`). Check `HPlatform.is_ready()` before setting up again |
| An empty product, sandbox, deployment or client id or client secret in `HCredentials` or `CreateOptions` failed after the retries | Fails at once with `InvalidParameters`, and the log names the empty option |
| `create_platform_async()` before the SDK was initialized crashed the game | Fails with `NotConfigured` and one log line, without calling `EOS.Platform.PlatformInterface.create()` (which returns `false` with an engine error) |
| `initialize_async()` retried `InvalidParameters` (an empty product name) 10 times and printed `Failed to set logging callback` on every try | Fails at once with `InvalidParameters` |
| `CreateOptions.rtc_options = null` crashed the game | Creates the platform with RTC turned off |

#### HPlatform members and results are typed

| Before | After |
| --- | --- |
| `HPlatform.initialize_async(opts) -> EOS.Result` | `-> bool`, `true` also when the SDK was already initialized, code in `HPlatform.last_result` |
| `HPlatform.set_eos_log_level(category, level) -> EOS.Result` | `-> bool`, code in `HPlatform.last_result` |
| `HPlatform.task_network_timeout_seconds = null` | `HPlatform.task_network_timeout_seconds = 0.0`, a `float` where `0` (the default) uses the SDK default |
| `HPlatform.rtc_options_background_mode = null` | `HPlatform.rtc_options_background_mode = EOS.Platform.RTCBackgroundMode.LeaveRooms`, the default, which is what the SDK used before |
| `HPlatform.log_msg` sent an `EOS.Logging.LogMessage` | Sends an `HLogMessage` with the same `category`, `level` and `message`, see [Non-SDK helpers moved out of `eos.gd`](#non-sdk-helpers-moved-out-of-eosgd) |

Code that checked the result of `initialize_async()` with `EOS.is_success()` still parses, but no longer sets up: `EOS.is_success()` gets a `bool`, logs `EOS.is_success expects a Result or a Dictionary with a result_code, got bool` and returns `false`, so the code returns before creating the platform. Check the `bool` instead:

```gdscript
# Before
var init_opts := EOS.Platform.InitializeOptions.new()
init_opts.product_name = "My Game"
init_opts.product_version = "1.0"
var init_res := await HPlatform.initialize_async(init_opts)
if not EOS.is_success(init_res):
	printerr("Failed to initialize EOS SDK: ", EOS.result_str(init_res))
	return

# After
var init_opts := EOS.Platform.InitializeOptions.new()
init_opts.product_name = "My Game"
init_opts.product_version = "1.0"
if not await HPlatform.initialize_async(init_opts):
	printerr("Failed to initialize EOS SDK: ", EOS.result_str(HPlatform.last_result))
	return
```

#### EOSGRuntime keeps EOS running while the game is paused

`EOSGRuntime` runs with `process_mode = PROCESS_MODE_ALWAYS`, so it keeps calling `IEOS.tick()` while the scene tree is paused. On Android and iOS it also tells EOS when the OS suspends and resumes the game; set `EOSGRuntime.handle_application_status = false` to do that yourself.

| Before | After |
| --- | --- |
| Pausing the scene tree stopped every pending request, P2P traffic and token refresh until the game unpaused, so a game that paused for the social overlay never saw it close | EOS keeps running while the tree is paused |

### Login and accounts

#### Deleting a device id or a stored login that isn't there succeeds

Deleting something that isn't there now returns `true`, like `HStorage.delete_async()` for a missing file. The same goes for `HLobby.leave_async()`, `HLobby.destroy_async()` and `HMultiplayer.leave_async()` when EOS no longer has the lobby, for example because its owner destroyed it at the same moment: they return `true` and `left` is emitted. See [Results that aren't failures](/docs/topics/error-handling#results-that-arent-failures).

| Before | After |
| --- | --- |
| `HAuth.delete_device_id_async()` on a device without a device id, and `delete_persistent_auth_async()` without a stored Epic login, failed with `NotFound` | Return `true` with `Success` in `last_result`, without an error line |

#### A login while logged in fails with `InvalidState`

The `HAuth` login calls no longer log in a second time while a user is logged in. Log out with `HAuth.logout_async()` first to switch users.

| Before | After |
| --- | --- |
| `login_devtool_async()`, `login_anonymous_async()`, `login_account_portal_async()`, `login_launcher_async()`, `login_persistent_auth_async()` and `login_async()` while logged in logged in again, returned `true` and emitted `logged_in`, `logged_in_auth`, `display_name_changed` and `external_account_info_changed` again. An anonymous login after an Epic account login replaced `HAuth.product_user_id` | Return `false` at once with `last_result` `InvalidState`, emit `login_error` and `HPlatform.operation_failed`, and keep the current login. The new `login_auto_async()` returns `true` without doing anything |
| `login_game_services_async()` after `connect_auth_expiring` emitted `logged_in` again | Emits the new `login_refreshed`, like the refreshes `HAuth` makes itself. With credentials of another type than the current login, it fails with `InvalidState` |

#### A login refresh with another account's credentials fails

`HAuth.login_game_services_async()` while a player is logged in, with credentials of the same type as their login, is a refresh after `connect_auth_expiring`. When the credentials belonged to another account, it logged that account in next to the player, replaced `HAuth.product_user_id` and emitted `logged_in` again, without leaving the player's lobbies. It now fails with `InvalidState` and changes nothing. The refresh `HAuth` makes itself after a device id login does the same when the device id now belongs to another product user.

| Before | After |
| --- | --- |
| A refresh with another product user's credentials returned `true`, switched `HAuth.product_user_id` and emitted `logged_in` without `logged_out`; the first user stayed logged in to the SDK and in their lobbies | Returns `false` with `InvalidState` and emits `login_error`. The player keeps their ids, lobbies, sessions and game, and the other account is logged out of the SDK again. To switch accounts, call `HAuth.logout_async()` first, then log in |
| A refresh with credentials that have no product user yet created one and logged it in the same way | Returns `false` with `InvalidState` without creating a product user |

#### Logging out leaves lobbies

`HAuth.logout_async()` now leaves every lobby `HLobbies` tracks before it logs out, and destroys the lobbies the player owns. It does the same for the sessions `HSessions` tracks. Each `HLobby` emits `left`, and `HLobbies.get_joined_lobbies()` is empty afterwards. Before, the lobbies stayed in EOS with the logged-out player in them, and their `HLobby` objects failed with `NotFound` after the next login.

| Before | After |
| --- | --- |
| `logout_async()` kept the player in their lobbies, and the other members still saw them, as owner too | Leaves each lobby, or destroys it when the player owns it, and the other members see the player leave or the lobby close |
| The `HLobby` objects kept their `lobby_id` and emitted nothing | Each emits `left` with `LEFT` or `DESTROYED`, or `DISCONNECTED` when the SDK logged the player out on its own |

#### Account calls return `bool` and typed objects

See [heos queries return typed objects](#heos-queries-return-typed-objects).

| Before | After |
| --- | --- |
| `HAuth.get_user_info_async()` returned a Dictionary, empty on failure | Returns `HUserInfo` (same fields), `null` on failure |
| `HFriends.get_friends_async()` returned an `Array` of user info Dictionaries | Returns `Array[HUserInfo]` |
| `HAuth.get_external_account_by_type_async()` and `get_product_user_info_async()` returned a Dictionary, empty on failure | Return `HExternalAccount` (same fields), `null` on failure |
| `HAuth.get_external_accounts_async()` returned an `Array` of external account Dictionaries | Returns `Array[HExternalAccount]` |
| `HAuth.external_account_info` was a Dictionary, empty when unknown | `HExternalAccount`, `null` when unknown |
| `HAuth.logout_async() -> EOS.Result` | `HAuth.logout_async() -> bool`, code in `HAuth.last_result` |

#### Product user ids are checked

Calls that take a product user id fail when it isn't one. A product user id has 32 hexadecimal characters.

| Before | After |
| --- | --- |
| `HAuth.get_external_accounts_async("notauser")` returned an empty array, and `get_external_account_by_type_async()` and `get_product_user_info_async()` an empty Dictionary | Fail with `InvalidParameters` and log it. The same check runs in `HLobbies.search_by_product_user_id_async()` and the calls new in 3.1 that take a product user id |

#### Epic account ids are checked, and a missing external account isn't an error

| Before | After |
| --- | --- |
| `HAuth.get_user_info_async()`, `HFriends.send_invite_async()`, `accept_invite_async()` and `reject_invite_async()` passed any id to EOS, which failed, for `HFriends` with `NotConfigured` | Fail with `InvalidParameters` and log why when the id isn't an Epic account id (32 hexadecimal characters), like `HPresence.get_presence_async()`. A product user id has the same form and still reaches EOS; `NotConfigured` from the `HFriends` calls then logs that hint |
| `HAuth.get_external_account_by_type_async()` for an account type the player hasn't linked, and `get_product_user_info_async()` for a player without an external account (a Device ID login), logged errors | Return `null` with `NotFound` in `HAuth.last_result`, log only at the debug level and don't emit `HPlatform.operation_failed`, like a missing saved file. See [Results that aren't failures](/docs/topics/error-handling#results-that-arent-failures) |

### Lobbies

See also [Logging out leaves lobbies](#logging-out-leaves-lobbies) and the `CreateLobbyOptions` defaults in [Options no longer default to the local user as a target or turn on lobby features](#options-no-longer-default-to-the-local-user-as-a-target-or-turn-on-lobby-features).

#### Lobby calls check the lobby and their arguments before they reach EOS

| Before | After |
| --- | --- |
| `HLobby.leave_async()` on a search result asked EOS to leave: it failed with `NotFound`, or left the lobby when the player was in it through another `HLobby` | Fails with `InvalidState` without asking EOS, like `HSession.leave_async()`. Leave with the `HLobby` that `create_lobby_async()` or a join call returned |
| `HLobby.can_invite(id)` returned `true` for an id that isn't a product user id | Returns `false`, as `invite_async()` fails for it |
| `HLobby.rtc_send_data()` and `rtc_send_data_raw()` returned `true` for a message of 1161 to 1170 bytes, which never reached the other members | Fail with `InvalidParameters` for a message of more than `HLobby.RTC_DATA_MAX_SIZE_BYTES` (1160) bytes, without sending it |
| `HLobbies.search_by_bucket_id_async("")` returned an empty array with `Success` | Fails with `InvalidParameters`, like an empty attribute search. So does `HSessions.search_by_bucket_id_async("")` |
| `kick_async()`, `promote_async()` and `set_hard_muted_async()` on a member of a lobby the player left or destroyed failed with `InvalidParameters` from the SDK (and the deprecated `kick_member_async()`, `promote_member_async()` and `toggle_hard_mute_member_async()` with them) | Fail with `InvalidState`, and the log says the lobby was left or destroyed. `set_muted_async()` does the same, where it failed with `NotFound` |
| `create_lobby_async()` with `max_players` outside 1 to 64 or an empty `bucket_id` failed with `InvalidParameters` and no reason | Still `InvalidParameters`, without a request to EOS, and the log names the setting. The same goes for `HSessions.create_session_async()` (`max_players` 1 to 1000) |
| After joining with `local_audio_device_input_starts_muted = true` in `HLobbies.local_rtc_options`, the local member's `is_muted()` was `false` | `true`, until `set_muted_async(false)` |

#### Kicking yourself fails without leaving the lobby

| Before | After |
| --- | --- |
| `lobby.get_current_member().kick_async()` removed the owner from the lobby (`left` with `KICKED`) but returned `false` with `Canceled` | Returns `false` with `InvalidParameters`, emits `operation_failed` and leaves the lobby alone. Use `lobby.leave_async()` to leave |

#### Lobby attributes are checked when you set them

`HLobby.set_attribute()` (and the deprecated `add_attribute()`) and the member attribute calls now check the key and value when you call them, and report failures like the other calls. `HLobby.update_async()` fails when the SDK rejects a change, instead of skipping it.

| Before | After |
| --- | --- |
| `add_attribute("", 1)` or `add_attribute("pos", Vector2.ONE)` returned `true`, and `update_async()` logged `Skipping this attribute` and returned `true` | `set_attribute()` and `add_attribute()` return `false` with `InvalidParameters` in `last_result`, emit `operation_failed` and log the attribute. A value is a `bool`, `int`, `float` or `String` |
| `update_async()` with an attribute the SDK rejects, such as a 100-character key (`LimitExceeded`), logged `Skipping this attribute`, returned `true` and dropped the change | Returns `false` with that result in `last_result`, sends nothing and keeps the pending changes |
| `add_current_member_attribute()` returned `false` without a reason when the player wasn't in the lobby | `set_current_member_attribute()` and `add_current_member_attribute()` set `last_result` to `InvalidState` there, and to `InvalidParameters` for an empty key or a bad value |

#### Lobby writes by a member who isn't the owner fail

| Before | After |
| --- | --- |
| A member's `add_attribute()` returned `true`, and the change waited until they became the owner | `set_attribute()`, `add_attribute()` and `remove_attribute()` return `false` with `LobbyNotOwner` |
| A member who changed `bucket_id`, `max_members`, `allow_invites`, `permission_level` or `allowed_platform_ids` got `true` from `update_async()`, and the change was dropped without an error | `update_async()` returns `false` with `LobbyNotOwner`, sends nothing and resets those settings to the lobby's values. A member can still change their own member attributes |

#### Joining several lobbies without an Epic account works

`HLobbies.join_by_id_async()` and `join_async()` enable presence only when `HLobbies.presence_enabled` is on and the player has an Epic account, like `create_lobby_async()`.

| Before | After |
| --- | --- |
| An anonymous or other Connect-only player joined with presence on, so joining a second lobby failed with `LobbyPresenceLobbyExists` | They join without presence and can be in several lobbies. Players with an Epic account still join with presence, and can be in one presence lobby |

#### Lobby searches return typed arrays and succeed when nothing matches

| Before | After |
| --- | --- |
| `HLobbies.search_by_product_user_id_async()`, `search_by_attribute_async()`, `search_by_lobby_id_async()`, `search_by_bucket_id_async()` and `search_async()` returned an `Array` or `null` | Return `Array[HLobby]`, empty on failure |
| `HLobbies.search_by_lobby_id_async()` for a lobby that doesn't exist returned `null` and logged an error | Returns an empty array with `Success`, like a bucket or attribute search with no match. Check `lobbies.is_empty()` |
| `HLobbies.search_async(null)` printed a script error; `HLobbies.create_search(null)` crashed the game | Return an empty array and `null` with `InvalidParameters` |
| `HLobbies.join_async(lobby)` and `create_search(opts)` were untyped | Return `HLobby` and `EOSGLobbySearch` |

#### HLobby members are typed

| Before | After |
| --- | --- |
| `HLobbies.max_search_results`, `presence_enabled`, `local_rtc_options` were untyped | `int`, `bool`, `Dictionary` |
| `HLobby.attributes`, `HLobbyMember.attributes` were untyped arrays | `Array[Dictionary]` |
| `HLobbyMember.rtc_state` was untyped | `Dictionary` |
| `HLobby.is_owner(product_user_id)` and the `visibility` argument of `HLobby.add_attribute()`, `add_current_member_attribute()` and `make_attribute()` were untyped | `String` and `EOS.Lobby.LobbyAttributeVisibility` |
| `HLobby.get_attribute()`, `get_current_member_attribute()` and `HLobbyMember.get_attribute()` were untyped | Return `Dictionary`, empty when not found, as before |
| `HLobby.init_from_id(lobby_id)` returned nothing, and set `lobby_id` even when it failed, so `is_valid()` was `true` | Returns `true` when the lobby details were copied. On failure the lobby stays as it was |
| `HLobby.new().is_owner()` was `true` before login | `false` when the user id is empty, also for `HLobbyMember.is_owner()` |

### Sessions

#### HSessions returns `HSession` objects

`HSessions` passed the SDK handles (`EOSGSessionModification`, `EOSGSessionDetails`, `EOSGActiveSession`) through and could not start, end, leave or destroy a session or register players. It now works like `HLobbies`: sessions are `HSession` objects with their info, attributes, `update_async()`, `start_async()`, `end_async()`, `register_players_async()`, `unregister_players_async()`, `invite_async()`, `refresh_async()`, `leave_async()`, `destroy_async()` and the `updated` and `left(reason: HSession.LeaveReason)` signals. Searches return an `Array[HSession]`, empty when nothing matches or the search failed. See [Sessions](/docs/topics/sessions).

```gdscript
# Before
var opts := EOS.Sessions.CreateSessionModificationOptions.new()
opts.session_name = "Match"
opts.bucket_id = "deathmatch"
opts.max_players = 4
var mod := HSessions.create_session(opts)
mod.add_attribute("map", "desert", EOS.Sessions.SessionAttributeAdvertisementType.Advertise)
await HSessions.update_session_async(mod)

# After
var session := await HSessions.create_session_async("Match", {bucket_id = "deathmatch", max_players = 4, attributes = {map = "desert"}})
```

| Before | After |
| --- | --- |
| `HSessions.create_session(opts) -> EOSGSessionModification`, then `HSessions.update_session_async(modification) -> bool` | Removed. `HSessions.create_session_async(session_name, settings) -> HSession` |
| `HSessions.update_session_async(modification) -> bool` on a created session | Removed. `HSession.set_attribute()`, `remove_attribute()` or its settings, then `HSession.update_async() -> bool` |
| `HSessions.get_active_session(session_name) -> EOSGActiveSession` | Removed. `HSessions.get_session(session_name) -> HSession` |
| `HSessions.join_async(session: EOSGSessionDetails, session_name, presence_enabled) -> bool`, with `presence_enabled` untyped | `HSessions.join_async(session: HSession, session_name, presence_enabled: bool) -> HSession` |
| `HSessions.search_by_attribute_async(attributes)` returned an `Array` of `EOSGSessionDetails` or `null` | Returns `Array[HSession]`, empty on failure |
| `HSessions.search_async(session_search)` returned an `Array` of `EOSGSessionDetails` or `null` | Returns `Array[HSession]`, empty on failure |
| `HSessions.create_search(null)` crashed the game | Returns `null` with `InvalidParameters` |
| `HSessions.max_search_results` was untyped | `int` |
| `EOS.Sessions.SessionsInterface.register_players()` and the other calls `HSessions` did not wrap | `HSession.register_players_async()`, `unregister_players_async()`, `start_async()`, `end_async()`, `leave_async()`, `destroy_async()`, `invite_async()` |

### P2P and multiplayer

#### HP2P returns `bool` and typed objects, and checks its values

`HP2P.set_port_range()` and `HP2P.set_packet_queue_size()` passed any value to the SDK, which cut it to the size of its field. They now fail with `InvalidParameters` for values outside the SDK's range, and log which value is wrong.

| Before | After |
| --- | --- |
| `HP2P.set_relay_control(relay_control) -> EOS.Result` | `-> bool`, code in `HP2P.last_result` |
| `HP2P.set_port_range(port, max_additional_ports_to_try) -> EOS.Result` | `-> bool`, code in `HP2P.last_result` |
| `HP2P.set_packet_queue_size(incoming, outgoing) -> EOS.Result` | `-> bool`, code in `HP2P.last_result` |
| `set_port_range(70000, 5)` returned `Success` and set port 4464 | Returns `false` with `InvalidParameters`. `port` is `0` to `65535`, and `port + max_additional_ports_to_try` must not be above `65535` |
| `set_packet_queue_size(-5, -5)` returned `Success` and set a size of `-5` | Returns `false` with `InvalidParameters`. `0` still means no limit |
| `HP2P.get_port_range()` returned a Dictionary with `result_code`, `port` and `max_additional_ports_to_try`, `0` on failure | Returns `HP2PPortRange` (`port`, `max_additional_ports_to_try`), `null` on failure, code in `HP2P.last_result` |
| `HP2P.get_packet_queue_info()` returned a Dictionary with `result_code` and the six queue values, `0` on failure | Returns `HP2PPacketQueueInfo` (the same six fields), `null` on failure, code in `HP2P.last_result` |

#### EOSGMultiplayerPeer sends large packets, checks ids and tells a denied client

A 3.1 player and a 3.0.0 player can still play together: packets of up to 1164 bytes are sent as before. A 3.0.0 player ignores the larger packets a 3.1 player sends. See [Packet sizes and transfer modes](/docs/topics/multiplayer#packet-sizes-and-transfer-modes).

| Before | After |
| --- | --- |
| A packet over 1164 bytes (an `@rpc` with a large argument, a large spawn or synchronizer update) failed with `Failed to send packet. Packet size exceeds limits.` and was never sent | Packets of up to 16 MiB are split and put together again on the other side. All parts must fit in EOS's outgoing packet queue (5 MiB by default, see `HP2P.set_packet_queue_size()`), otherwise the send fails with one error |
| `create_client()` and `add_mesh_peer()` with a `remote_user_id` that isn't a product user id (`""`, `"bad"`) returned `OK`, and the client timed out about a minute later | Return `ERR_INVALID_PARAMETER` at once |
| A client the host denied with `deny_connection_request()` stayed connecting for about 45 seconds | It fails to connect within about a second, and the host's `peer_connection_closed` is emitted for it with the reason `ClosedByLocalUser` |
| `EOSGMultiplayerPeer does not support unreliable ordered` was printed for every `unreliable_ordered` packet | Printed once per run. The packets are sent reliable, as before |
| `HMultiplayer.host_async()` on a busy ENet port printed the engine error `Couldn't create an ENet host.` | Only `HMultiplayer`'s own error is logged. The result is `NoConnection` as before |

#### EOSGMultiplayerPeer rejects the local user's own id

| Before | After |
| --- | --- |
| `EOSGMultiplayerPeer.create_client()` and `add_mesh_peer()` with the local user's own product user id returned `OK`, and the peer stayed `CONNECTING` until a later, misleading failure | Return `ERR_INVALID_PARAMETER` with an error that says why |
| `EOSGMultiplayerPeer.get_active_mode()` returned an `int` | Returns `EOSGMultiplayerPeer.Mode`. `EOS.P2P.Mode` and `EOS.P2P.ConnectionStatus` are removed, see [Removed `eos.gd` members](#removed-eosgd-members) |

### Storage

`HStorage` is new in 3.1 for cloud saves. If you use the low-level storage calls:

#### Storage file transfers are generated

`EOS.PlayerDataStorage.PlayerDataStorageInterface.read_file()`, `write_file()` and `EOS.TitleStorage.TitleStorageInterface.read_file()` are generated like the other bindings. They keep their names, Options fields, request classes, signals and Dictionary keys, except for the write offset: `write_file()` used to store how many bytes it had sent in `written_buffer_length_bytes` on the caller's `WriteFileOptions`, so two writes started with the same Options object overwrote each other's offset. The offset now lives with the pending request, and `write_file()` keeps the `data` it was called with, so changing `data` on the same Options object for another write no longer changes a write in progress. `read_chunk_length_bytes` and `chunk_length_bytes` are typed `int`, still defaulting to 4096. File names with non-ASCII characters are decoded as UTF-8.

In C#, the transfers take the generated `ReadFileOptions` and `WriteFileOptions` classes and return a `FileTransferRequest<T>` with a typed result.

```csharp
using EOSG;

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
| C#: `FileTransferRequest.OnReadFileData()`, `OnWriteFileData()` and `OnFileTransferProgress()` with `Action<Dictionary>`, which could not be removed | The `ReadFileData`, `WriteFileData` and `FileTransferProgress` events with `ReadFileDataInfo`, `WriteFileDataInfo` and `FileTransferProgressInfo`. The old methods still work and are marked obsolete |

### Stats, achievements and leaderboards

#### Stats and leaderboard queries return typed objects

See [heos queries return typed objects](#heos-queries-return-typed-objects). The achievement calls already returned `HAchievementData`.

| Before | After |
| --- | --- |
| `HStats.get_stats_async()` returned an `Array` of stat Dictionaries | Returns `Array[HStat]` (`name`, `value`, `start_time`, `end_time`, and the new `product_user_id`) |
| `HStats.ingest_stat_async(stat_name, amount) -> EOS.Result` | `HStats.ingest_stat_async(stat_name, amount) -> bool`, code in `HStats.last_result` |
| `HLeaderboards.get_leaderboard_definitions_async()` returned an `Array` of definition Dictionaries | Returns `Array[HLeaderboard]` (`leaderboard_id`, `stat_name`, `aggregation`, `start_time`, `end_time`) |
| `HLeaderboards.get_leaderboard_records_async()` returned record Dictionaries with `user_id` and `user_display_name` | Returns `Array[HLeaderboardRecord]`, like the new `get_user_rank_async()`: `user_id` is `product_user_id` and `user_display_name` is `display_name`; `leaderboard_id`, `rank` and `score` are unchanged |
| `HAchievementData.stats` was an untyped array | `Array[Dictionary]` |

The low-level achievements and leaderboards Options now default to the logged in user in more places, see [More user id options default to the local user](#more-user-id-options-default-to-the-local-user-and-eosgd-works-without-eosgruntime).

### Low-level `EOS.*` and `IEOS`

#### Removed `eos.gd` members

These members had no EOS SDK counterpart and are removed from `eos.gd` and the C# wrappers:

| Before | After |
| --- | --- |
| `EOS.get_instance()` | Use the `IEOS` singleton directly |
| `EOS.LogicalCombineOp` | Removed, no replacement. No EOS call takes it |
| `EOS.P2P.ConnectionStatus` | `MultiplayerPeer.ConnectionStatus` (`MultiplayerPeer.CONNECTION_DISCONNECTED`, ...), returned by `EOSGMultiplayerPeer.get_connection_status()` |
| `EOS.P2P.Mode` | `EOSGMultiplayerPeer.Mode` (`EOSGMultiplayerPeer.MODE_SERVER`, ...), returned by `EOSGMultiplayerPeer.get_active_mode()` |

#### Non-SDK helpers moved out of `eos.gd`

The low-level API now only has EOS SDK calls and shapes:

| Before | After |
| --- | --- |
| `EOS.is_success(value)` accepted a `bool` and returned it | Takes only an `EOS.Result` or a result Dictionary with `result_code`. Any other value logs an error and returns `false`. `EOS.Platform.PlatformInterface.create()` and `HPlatform.create_platform_async()` return a `bool`: test it directly |
| `EOS.Logging.LogMessage` | `HLogMessage`, emitted by `HPlatform.log_msg` with the same `category`, `level` and `message`. `IEOS.logging_interface_log_message` still sends the SDK's Dictionary. `print()` shows `category \| level \| message`, with the level by name (`Warning`) |
| `EOS.Logging.LogMessage.from(dict)` | `HLogMessage.new()` with its `category`, `level` and `message` set from the Dictionary |
| `EOS.Auth.AuthInterface.copy_user_auth_token()` returned `token` as an `EOS.Auth.Token` | `user_auth_token` is a Dictionary with the same keys, like other copy results, and `null` when the SDK returns no token. To pass it to `verify_user_auth`, create an `EOS.Auth.Token` and set its fields from the Dictionary, such as `token.set(key, ret.user_auth_token[key])` for each key |
| `EOS.AntiCheatClient.AntiCheatClientInterface.is_available()` and `IEOS.anticheat_client_interface_is_available()` | Removed. `HPlatform.is_anticheat_client_available()` returns whether the game was started through the anti-cheat bootstrapper, without logging an error |
| C#: `EOSG.Auth.CopyUserAuthTokenResult.Token` was an `Options` | `UserAuthToken`, a `TokenData` |

#### `EOS.result_str()`, `is_operation_complete()` and `is_success()` check their argument

They take a `Result` or a Dictionary with an int `result_code`. Anything else now logs an error naming the call and returns a failure value instead of stopping the script.

| Before | After |
| --- | --- |
| `EOS.result_str({})`, `EOS.is_operation_complete({})` and `EOS.is_success({})` raised `Invalid access to property or key 'result_code'` | Log an error and return `""`, `false` and `false` |
| `EOS.result_str(null)` returned `"<null>"`, and `EOS.is_operation_complete("x")` raised a type error | Log an error and return `""` and `false` |

#### Result, LogCategory and the shared enums follow the SDK

`EOS.Result`, `EOS.Logging.LogCategory`, `EOS.Logging.LogLevel` and the top-level enums of `eos.gd` (`ExternalAccountType`, `ExternalCredentialType`, `OnlinePlatformType`, `LoginStatus`, `AttributeType`, `AntiCheatCommon*`, `AntiCheatClientMode`) are generated from the EOS SDK headers, and so is `EOS.Auth.LoginCredentialType`. A few members had drifted from the SDK names and are renamed: every `Result` member now keeps its SDK group (`EOS_UI_SocialOverlayLoadError` is `UISocialOverlayLoadError`, like `EOS_Auth_InvalidToken` is `AuthInvalidToken`). `EOS.Result` also gains the SDK's deprecated `MissingParametersDeprecated` (25) and `ConnectLinkAccountFailedMissingNintendoIdAccountDeprecated` (7008). The C# names are in [C# wrappers](#c-wrappers).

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
| C#: `EOSG.Logging.SetLogLevel(long category, long level)` | `EOSG.Logging.LoggingInterface.SetLogLevel(Logging.LogCategory category, Logging.LogLevel level)` |

#### Logging and Version are generated like the other interfaces

`EOS.Logging` and `EOS.Version` are generated from the EOS SDK headers. Their functions sit in an `<Interface>Interface` class like every other interface, and the version macros are constants. `HPlatform.set_eos_log_level()` keeps its arguments. The SDK log signal is renamed to `IEOS.logging_interface_log_message`, see [Notification signals use one naming rule](#notification-signals-use-one-naming-rule).

| Before | After |
| --- | --- |
| `EOS.Logging.set_log_level(category, level)` | `EOS.Logging.LoggingInterface.set_log_level(category, level)` |
| `EOS.Version.VersionInterface.get_constants()` | The constants `EOS.Version.COMPANY_NAME`, `COPYRIGHT_STRING`, `PRODUCT_NAME`, `PRODUCT_IDENTIFIER` (Strings), `MAJOR_VERSION`, `MINOR_VERSION`, `PATCH_VERSION` and `HOTFIX_VERSION` (ints), named like the old Dictionary keys in upper case |
| `IEOS.version_interface_get_constants()` | Removed, use the `EOS.Version` constants |
| C#: `EOSG.Logging.SetLogLevel(category, level)` | `EOSG.Logging.LoggingInterface.SetLogLevel(category, level)` |
| C#: `EOSG.Version.GetVersion()` | `EOSG.Version.VersionInterface.GetVersion()` |
| C#: `EOSG.Version.GetConstants()` | The constants `EOSG.Version.CompanyName`, `CopyrightString`, `ProductName`, `ProductIdentifier` (`string`), `MajorVersion`, `MinorVersion`, `PatchVersion` and `HotfixVersion` (`long`) |

#### Interface enums keep their SDK name

Generated interface enums are named after their SDK enum without `EOS_E`, so a few that had dropped part of it are renamed. Their members and values are unchanged. Enums the SDK declares inside an interface namespace keep the name after it (`EOS_UI_EKeyCombination` is `EOS.UI.KeyCombination`, `EOS_Presence_EStatus` is `EOS.Presence.Status`). C# uses the same names under `EOSG` (`EOSG.Auth.AuthScopeFlags`), with `RTC` written `Rtc` (see [C# wrappers](#c-wrappers)).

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

`EOS.RTC.JoinRoomFlags` adds `None`, `ReservedVoiceFeature` and `ReservedVoiceFeature2`.

#### Lobby, Sessions and Transaction bindings use their SDK names

A few Lobby and Sessions functions, their Options classes and two `EOSGTransaction` methods had kept older names. They now follow their SDK function like every other binding. Arguments, result keys (`lobby_details`, `session_details`, `active_session`) and behavior are unchanged. The `IEOS` methods behind them are renamed the same way (`IEOS.lobby_interface_copy_lobby_details_handle()`).

| Before | After |
| --- | --- |
| `EOS.Lobby.LobbyInterface.copy_lobby_details()` | `EOS.Lobby.LobbyInterface.copy_lobby_details_handle()` |
| `EOS.Lobby.LobbyInterface.copy_lobby_details_by_invite_id()` | `EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_invite_id()` |
| `EOS.Lobby.LobbyInterface.copy_lobby_details_by_ui_event_id()` | `EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_ui_event_id()` |
| `EOS.Lobby.CopyLobbyDetailsOptions` | `EOS.Lobby.CopyLobbyDetailsHandleOptions` |
| `EOS.Lobby.CopyLobbyDetailsByInviteIdOptions` | `EOS.Lobby.CopyLobbyDetailsHandleByInviteIdOptions` |
| `EOS.Lobby.CopyLobbyDetailsByUiEventIdOptions` | `EOS.Lobby.CopyLobbyDetailsHandleByUiEventIdOptions` |
| `EOS.Lobby.IsRtcRoomConnectedOptions` | `EOS.Lobby.IsRTCRoomConnectedOptions`. In C# it keeps the name `Lobby.IsRtcRoomConnectedOptions` |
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

#### Result keys follow the SDK out parameter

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

#### Notification signals use one naming rule

Every notification signal on `IEOS` is named `<interface>_interface_<event>`, with the same interface prefix as the methods and the event from the SDK's `AddNotify<Event>` function. The `_callback` suffix is gone, AntiCheatServer signals use `anticheat_server_interface_` like its methods, and RTC Audio and RTC Data signals gain `_interface`. The SDK log signal, which has no `AddNotify` function, is named after the SDK's `EOS_LogMessage`. Signal arguments are unchanged. The C# events keep their names, apart from the [C# naming rule](#c-wrappers) (`RTCRoomConnectionChanged` is `RtcRoomConnectionChanged`).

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

#### Notifications subscribed at platform creation can be removed

No change is needed. EOSG still subscribes to the notifications it always did (Auth and Connect login status, Lobby, Sessions, CustomInvites, Friends, Presence, UI, AntiCheat and the others) when the platform is created, and their `IEOS` signals fire once per SDK notification as before.

Each of them now also has `add_notify_*` and `remove_notify_*` in `eos.gd` and C#, like the RTC notifications. `EOS.Platform.PlatformInterface.get_notification_ids()` (C#: `Platform.PlatformInterface.GetNotificationIds()`) returns the ids of the default subscriptions by signal name, until the platform is released. It doesn't change after the platform is created: a removed id stays in it and an id from your own `add_notify_*` call isn't added, so keep those yourself. To manage a notification yourself, remove its default subscription first, or its signal fires once per subscription:

```gdscript
var ids := EOS.Platform.PlatformInterface.get_notification_ids()
var default_id: int = ids.lobby_interface_lobby_update_received
EOS.Lobby.LobbyInterface.remove_notify_lobby_update_received(default_id)
var my_id := EOS.Lobby.LobbyInterface.add_notify_lobby_update_received()
```

`EOSGRuntime` and P2P (`EOSGMultiplayerPeer`) need `auth_interface_login_status_changed` and `connect_interface_login_status_changed`, so keep a subscription to both.

#### Options no longer default to the local user as a target or turn on lobby features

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

`HLobbies.create_lobby_async(opts)` with an `EOS.Lobby.CreateLobbyOptions` passes `opts` to the SDK as is, so the three `CreateLobbyOptions` changes apply to it too. Set the fields you rely on:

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

#### More user id options default to the local user, and `eos.gd` works without `EOSGRuntime`

Options fields for the local player's own achievements and leaderboard records now default to the logged in user, like `local_user_id` and the stats and presence targets already did. The defaults are read through the new `EOS.get_local_product_user_id()` and `EOS.get_local_epic_account_id()` when the Options object is made, so `eos.gd` compiles in a `--script` run or a project where the plugin isn't enabled yet, and the defaults there are the user logged in through `EOS.Connect` or `EOS.Auth` when exactly one is. `EOSGRuntime.local_product_user_id` and `local_epic_account_id` keep working.

| Before | After |
| --- | --- |
| `EOS.Achievements.UnlockAchievementsOptions.user_id` and `GetPlayerAchievementCountOptions.user_id` were empty, so `unlock_achievements()` with only `achievement_ids` set failed with `InvalidUser` | Default to the logged in user, so it unlocks for them |
| `CopyPlayerAchievementByIndexOptions.target_user_id` and `CopyAllPlayerAchievementsOptions.target_user_id` were empty, so copying with default options returned nothing | Default to the logged in user, like `CopyPlayerAchievementByAchievementIdOptions` and `QueryPlayerAchievementsOptions` |
| `EOS.Leaderboards.CopyLeaderboardRecordByUserIdOptions.user_id` and `CopyLeaderboardUserScoreByUserIdOptions.user_id` were empty | Default to the logged in user. Set them to read another player's record |
| A script naming `EOS` without the `EOSGRuntime` autoload failed to compile with `Identifier "EOSGRuntime" not declared` | Compiles. Options user id fields, `start_time`, `end_time` and `CreateOptions.cache_directory` are typed |

#### Handle class methods take Options and an explicit attribute type

Methods of the `EOSG*` handle classes (`EOSGLobbyModification`, `EOSGLobbySearch`, `EOSGLobbyDetails`, `EOSGSessionModification`, `EOSGSessionSearch`, `EOSGSessionDetails`, `EOSGActiveSession`, `EOSGPresenceModification` and `EOSGTransaction`) now take one Options object, like the `EOS.<Interface>.<Interface>Interface` functions, instead of positional arguments. Each Options class is named after the handle and the SDK function, in the class of the interface that owns the handle (`EOS.Lobby.LobbyModificationAddAttributeOptions` for `EOS_LobbyModification_AddAttributeOptions`), and its fields are the old parameter names. `local_user_id` in `LobbySearchFindOptions` and `SessionSearchFindOptions` defaults to the signed-in user.

Attribute values no longer pick their type from the Variant. `LobbyModificationAddAttributeOptions`, `LobbyModificationAddMemberAttributeOptions`, `SessionModificationAddAttributeOptions`, `LobbySearchSetParameterOptions` and `SessionSearchSetParameterOptions` have a `value_type` (`EOS.AttributeType`), and `PresenceModificationSetTemplateDataOptions` has a `value_type` (`EOS.Presence.PresenceModificationTemplateType`). The value is sent as that type, so `5` with `value_type = EOS.AttributeType.Double` is `5.0`. A value that does not fit (a String for `Int64`) fails with `EOS.Result.InvalidParameters`. `value_type` defaults to `Boolean`, so set it for every other value. `heos/` keeps picking the type from the value: `HLobby.set_attribute()`, `HLobby.set_current_member_attribute()`, `HLobbies.search_by_attribute_async()` and `HSessions.search_by_attribute_async()` send an `int` as `Int64`, a `float` as `Double`, a `bool` as `Boolean` and a `String` as `String`, as before.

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

#### Options fields that take lists are typed

Options fields that hold a list of strings or ids are `PackedStringArray`, and the lists of platform ids are `PackedInt64Array`, so the editor checks and completes them. Assigning an `Array` still works: Godot converts it, so `opts.achievement_ids = ["a", "b"]` is unchanged. Code that reads such a field back into an `Array` variable needs the new type. The Options classes new in 3.1 for the handle methods (such as `EOS.Lobby.LobbyModificationSetAllowedPlatformIdsOptions` and `EOS.Presence.PresenceModificationDeleteDataOptions.records`) use the same types.

| Before | After |
| --- | --- |
| `var achievement_ids: Array` in `EOS.Achievements.UnlockAchievementsOptions`, and the same for `Connect.QueryExternalAccountMappingsOptions.external_account_ids`, `QueryProductUserIdMappingsOptions.product_user_ids`, `CustomInvites.SendCustomInviteOptions.target_user_ids`, `Ecom.QueryEntitlementsOptions.entitlement_names`, `QueryEntitlementTokenOptions.entitlement_names`, `QueryOwnershipOptions.catalog_item_ids`, `QueryOwnershipBySandboxIdsOptions.sandbox_ids`, `QueryOwnershipTokenOptions.catalog_item_ids`, `RedeemEntitlementsOptions.entitlement_ids`, `KWS.RequestPermissionsOptions.permission_keys`, `Leaderboards.QueryLeaderboardUserScoresOptions.user_ids`, `RTCAdmin.QueryJoinRoomTokenOptions.target_user_ids` and `target_user_ip_addresses`, `Sessions.RegisterPlayersOptions.players_to_register`, `UnregisterPlayersOptions.players_to_unregister`, `Stats.QueryStatsOptions.stat_names` and `TitleStorage.QueryFileListOptions.list_of_tags` | `PackedStringArray` |
| `var allowed_platform_ids: Array` in `EOS.Lobby.CreateLobbyOptions` and `EOS.Sessions.CreateSessionModificationOptions` | `PackedInt64Array` |
| `buffer.frames` of the `IEOS.rtc_audio_audio_before_render` and `rtc_audio_audio_before_send` signals was an `Array` of `int` | A `PackedInt32Array` on the renamed `rtc_audio_interface_*` signals, the type `EOS.RTCAudio.AudioBuffer.frames` takes, so a buffer can be passed on to `send_audio()` as is. `var frames: Array = data.buffer.frames` now fails; use `PackedInt32Array` |
| `HAchievements.unlock_achievements_async(achievement_ids: Array)` | Takes a `PackedStringArray`. An `Array` of Strings still works |

#### RTC Audio sends its audio buffer as an `AudioBuffer`

`EOS.RTCAudio.RTCAudioInterface.send_audio()`, `add_notify_audio_before_render()`, `add_notify_audio_before_send()`, `query_input_devices_information()` and `query_output_devices_information()` are generated like the other bindings. `SendAudioOptions` now follows `EOS_RTCAudio_SendAudioOptions`: the samples, sample rate and channel count move from the Options into its `buffer`, an `EOS.RTCAudio.AudioBuffer` named after `EOS_RTCAudio_AudioBuffer`. Its fields keep their names and defaults (`sample_rate` 48000, `channels` 1). `local_user_id` and `room_name` stay on `SendAudioOptions`. `send_audio()` returns a `Result`. The `buffer` Dictionary of the audio signals (`frames_count`, `frames`, `sample_rate`, `channels`) and the `input_devices` and `output_devices` result keys are unchanged, apart from the `frames` type above.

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
| `EOS.RTCAudio.RTCAudioInterface.send_audio()` returning `int` | `send_audio()` returning `EOS.Result` |
| Samples outside the 16-bit range wrapped, so 40000 became a negative sample | Clamped to -32768..32767 |
| C#: `RTCAudio.RTCAudioInterface.QueryInputDevicesInformation()` returning `Request<Data>` | `RtcAudio.RtcAudioInterface.QueryInputDevicesInformation(RtcAudio.QueryInputDevicesInformationOptions? options = null)` returning `Request<RtcAudio.QueryInputDevicesInformationResult>` |
| C#: `RTCAudio.RTCAudioInterface.QueryOutputDevicesInformation()` returning `Request<Data>` | `RtcAudio.RtcAudioInterface.QueryOutputDevicesInformation(RtcAudio.QueryOutputDevicesInformationOptions? options = null)` returning `Request<RtcAudio.QueryOutputDevicesInformationResult>` |

#### Platform desktop crossplay status uses its SDK name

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

#### Low-level calls with `null` options fail with `InvalidParameters`

A low-level `EOS.*` call given `null` instead of its Options object crashed the game once the platform existed. It now logs `options is null` and returns its failure value, with or without a platform. Calls whose Options class has no fields still accept `null`. The `EOSG*` handle methods, which take Options now, do the same.

| Before | After |
| --- | --- |
| `EOS.Sessions.SessionsInterface.create_session_search(null)` after the platform setup crashed the game, and returned `InvalidState` before it | Returns `{result_code = InvalidParameters}` |
| An async call such as `EOS.Lobby.LobbyInterface.create_lobby(null)` crashed the game once the platform existed | Returns an `EOSGRequest` already completed with `InvalidParameters` |
| `EOS.Platform.PlatformInterface.initialize(null)` crashed the game | Returns `InvalidParameters`; `create(null)` returns `false` |

#### Low-level calls check integer ranges and anti-cheat ids

Options fields that the SDK stores in fewer than 64 bits, and anti-cheat client and peer ids, are now checked before the SDK is called. A failed check logs which field is wrong and returns the call's `InvalidParameters` value.

| Before | After |
| --- | --- |
| A value outside the field's C type was cut to fit: `EOS.P2P.SetPortRangeOptions.port = 70000` set port 4464, and `max_results = -1` became 4294967295 | Fails with `InvalidParameters`, for example `SetPortRangeOptions.port must be between 0 and 65535.` |
| An anti-cheat call with an id that was never registered (`log_player_spawn`, `receive_message_from_client`, `unregister_client`, ...) made up a new handle and usually returned `Success` | Fails with `InvalidParameters`: register it with `register_client` (server) or `register_peer` (client) first. An empty id is still passed on as no player, for optional fields such as `LogEventOptions.client_handle` |
| Registered anti-cheat ids lived on after `IEOS.platform_interface_release()` | Forgotten on release; register them again on the new platform |
| A call before the platform exists logged `Parameter "s_lobbyInterface" is null.` | Logs `The Lobby interface is not available: create the platform first, or check HPlatform.is_interface_available("Lobby").` |

#### Handles from a released platform fail instead of crashing

An `EOSG*` handle (`EOSGLobbySearch`, `EOSGLobbyDetails`, ...), a file transfer request or a continuance token belongs to the platform it came from. After `IEOS.platform_interface_release()` its methods now log `<class> has no EOS handle, or the platform it came from was released.` and return their failure value, and passing it in an Options object fails with `InvalidParameters`. This holds after a new platform is created too, so create new handles instead.

| Before | After |
| --- | --- |
| `search.set_lobby_id(lobby_id)` on a search from a released platform returned `Success`, and `await search.find(local_user_id).completed` crashed the game | `set_lobby_id(opts)` returns `InvalidState`, and `find(opts)` returns an `EOSGRequest` already completed with `InvalidState` |
| A handle with no EOS handle logged `Parameter "m_internal" is null.` | Logs `<class> has no EOS handle, or the platform it came from was released.` |

#### Anti-cheat client callbacks name the local peer `"self"`

The anti-cheat client signals sent an empty `client_handle` when the SDK meant the local player (`EOS_ANTICHEATCLIENT_PEER_SELF`).

| Before | After |
| --- | --- |
| `IEOS.anticheat_client_interface_peer_action_required_callback`, `peer_auth_status_changed_callback` and `message_to_peer_callback` gave `client_handle = ""` for the local player | The renamed `anticheat_client_interface_peer_action_required`, `peer_auth_status_changed` and `message_to_peer` give `client_handle = "self"` |

#### Text from the SDK is decoded as UTF-8

| Before | After |
| --- | --- |
| SDK log messages, P2P socket names, storage file names and anti-cheat ids with non-ASCII characters were decoded as Latin-1, so `café` arrived as `cafÃ©`, and an anti-cheat id like that didn't match the one you registered | Decoded as UTF-8 |

### C# wrappers

#### C# names follow Godot's C# style, and more C# types are typed

The C# wrappers name everything with one rule, the one Godot's C# API uses: GDScript snake_case names become PascalCase word by word, SCREAMING_CASE constants become PascalCase, and in names that come from the SDK an acronym of three or more letters is written as a word (`RTC` becomes `Rtc`), while two-letter acronyms such as `UI` stay upper case. Methods already followed it, so only classes, enums, events, enum members and constants change. GDScript names are unchanged by this rule; the GDScript renames are in [Low-level `EOS.*` and `IEOS`](#low-level-eos-and-ieos).

| Before | After |
| --- | --- |
| C#: `EOSG.RTC`, `RTC.RTCInterface` | `EOSG.Rtc`, `Rtc.RtcInterface`. The classes inside keep their names |
| C#: `EOSG.RTCAdmin`, `RTCAdmin.RTCAdminInterface` | `EOSG.RtcAdmin`, `RtcAdmin.RtcAdminInterface` |
| C#: `EOSG.RTCAudio`, `RTCAudio.RTCAudioInterface` | `EOSG.RtcAudio`, `RtcAudio.RtcAudioInterface` |
| C#: `EOSG.RTCData`, `RTCData.RTCDataInterface` | `EOSG.RtcData`, `RtcData.RtcDataInterface` |
| C#: `EOSG.KWS`, `KWS.KWSInterface`, `KWS.KWSPermissionStatus` | `EOSG.Kws`, `Kws.KwsInterface`, `Kws.KwsPermissionStatus` |
| C#: `Lobby.JoinRTCRoomOptions`, `LeaveRTCRoomOptions`, `RTCRoomConnectionChangedInfo`, `LobbyRTCRoomJoinActionType` | `Lobby.JoinRtcRoomOptions`, `LeaveRtcRoomOptions`, `RtcRoomConnectionChangedInfo`, `LobbyRtcRoomJoinActionType`. `Lobby.IsRtcRoomConnectedOptions` keeps its name |
| C#: event `Lobby.LobbyInterface.RTCRoomConnectionChanged` | `Lobby.LobbyInterface.RtcRoomConnectionChanged` |
| C#: `P2P.GetNATTypeOptions`, `QueryNATTypeOptions`, `NATType` | `P2P.GetNatTypeOptions`, `QueryNatTypeOptions`, `NatType` |
| C#: `Platform.RTCBackgroundMode` | `Platform.RtcBackgroundMode` |
| C#: `RTC.ParticipantStatus` | `Rtc.RtcParticipantStatus` |
| C#: `RTCAudio.AudioInputStatus`, `AudioOutputStatus`, `AudioStatus` | `RtcAudio.RtcAudioInputStatus`, `RtcAudioOutputStatus`, `RtcAudioStatus` |
| C#: `RTCData.DataStatus` | `RtcData.RtcDataStatus` |
| C#: `Result.AllocationFailed`, `DuplicateSession`, `EmptyRecord`, `ReconnectionTimegateExpired`, `RoomAlreadyExists`, `RoomNotFound`, `RoomOptionsMismatch`, `RoomWasLeft`, `ShutdownInvoked`, `TooManyParticipants`, `UserBanned`, `UserIsInBlocklist`, `UserKicked`, `VoiceModerationModeMismatch` | `Result.RtcAllocationFailed`, `RtcDuplicateSession`, `RtcEmptyRecord`, `RtcReconnectionTimegateExpired`, `RtcRoomAlreadyExists`, `RtcRoomNotFound`, `RtcRoomOptionsMismatch`, `RtcRoomWasLeft`, `RtcShutdownInvoked`, `RtcTooManyParticipants`, `RtcUserBanned`, `RtcUserIsInBlocklist`, `RtcUserKicked`, `RtcVoiceModerationModeMismatch` |
| C#: `Result.ParentEmailMissing`, `UserGraduated` | `Result.KwsParentEmailMissing`, `KwsUserGraduated` |
| C#: `Result.SocialOverlayLoadError`, `InconsistentVirtualMemoryFunctions` | `Result.UISocialOverlayLoadError`, `UIInconsistentVirtualMemoryFunctions` |
| C#: `Result.ReservedMustReferenceLocalVM`, `ReservedMustBeNull` | `Result.AndroidReservedMustReferenceLocalVM`, `AndroidReservedMustBeNull` |
| C#: `Result.OnNetworkRequestedDeprecatedCallbackNotSet`, `CacheStorageSizeKBNotMultipleOf16`, `CacheStorageSizeKBBelowMinimumSize`, `CacheStorageSizeKBExceedsMaximumSize`, `CacheStorageIndexOutOfRangeRange` | `Result.ConsoleInitOnNetworkRequestedDeprecatedCallbackNotSet`, `ConsoleInitCacheStorageSizeKBNotMultipleOf16`, `ConsoleInitCacheStorageSizeKBBelowMinimumSize`, `ConsoleInitCacheStorageSizeKBExceedsMaximumSize`, `ConsoleInitCacheStorageIndexOutOfRangeRange` |
| C#: `Result.AuthMFARequired`, `EcomCheckoutCTCUnavailable`, `ModsIPCFailure`, `ModsInvalidIPCResponse`, `ModsURILaunchFailure`, `PermissionUGCRestriction` | `Result.AuthMfaRequired`, `EcomCheckoutCtcUnavailable`, `ModsIpcFailure`, `ModsInvalidIpcResponse`, `ModsUriLaunchFailure`, `PermissionUgcRestriction` |
| C#: `OnlinePlatformType.PSN`, `XBL` | `OnlinePlatformType.Psn`, `Xbl` |
| C#: `AntiCheatCommonClientSystemConfig.IOMMU` | `AntiCheatCommonClientSystemConfig.Iommu` |
| C#: `UI.OnScreenKeyboardType.URL` | `UI.OnScreenKeyboardType.Url` |
| C#: `Achievements.UNLOCK_TIME_UNDEFINED`, `Connect.CONNECT_TIME_UNDEFINED`, `Leaderboards.LEADERBOARD_TIME_UNDEFINED`, `Stats.STATS_TIME_UNDEFINED` | `Achievements.UnlockTimeUndefined`, `Connect.ConnectTimeUndefined`, `Leaderboards.LeaderboardTimeUndefined`, `Stats.StatsTimeUndefined` |
| C#: `RTCData.MAX_PACKET_SIZE_BYTES` | `RtcData.MaxPacketSizeBytes` |

The other GDScript renames reach C# the same way: the [interface enums](#interface-enums-keep-their-sdk-name) (`Auth.AuthScopeFlags`, ...), the [`Result` members](#result-logcategory-and-the-shared-enums-follow-the-sdk) above, the [Lobby, Sessions and Transaction bindings](#lobby-sessions-and-transaction-bindings-use-their-sdk-names), and the [result properties](#result-keys-follow-the-sdk-out-parameter).

Some C# types changed as well:

```csharp
using EOSG;
using Godot;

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
| C#: `FileTransferRequest.OnReadFileData()`, `OnWriteFileData()` and `OnFileTransferProgress()` with `Action<Dictionary>`, which could not be removed | The `ReadFileData`, `WriteFileData` and `FileTransferProgress` events with `ReadFileDataInfo`, `WriteFileDataInfo` and `FileTransferProgressInfo`. The old methods still work and are marked obsolete |
| C#: `Request<T>.OnProgressed(handler)`, which could not be removed | The `Progressed` event. `OnProgressed()` still works and is marked obsolete |
| C#: `AntiCheatClient.AntiCheatClientInterface.GetSystemRequirementStatus(config)` and `GetPersistentSetting(setting)` returning `Data` | Return `GetSystemRequirementStatusResult` and `GetPersistentSettingResult`. Overloads that take the generated `GetSystemRequirementStatusOptions` and `GetPersistentSettingOptions` are new |
| C#: `Lobby.LobbyInterface.GetRtcRoomName(lobbyId, localUserId)` returning `Data` | Returns `Lobby.GetRtcRoomNameResult` |
| C#: `Lobby.LobbyDetailsMemberInfo.Platform` was a `long` | `OnlinePlatformType`. These are typed enums now too: `ClientAction` and `ActionReasonCode` of `AntiCheatClient.PeerActionRequiredInfo` and `AntiCheatServer.ClientActionRequiredInfo`, `ClientAuthStatus` of `AntiCheatClient.PeerAuthStatusChangedInfo` and `AntiCheatServer.ClientAuthStatusChangedInfo`, and `Auth.VerifyIdTokenResult.ExternalAccountIdType` |
| C#: handle wrappers such as `Lobby.LobbyDetails` released their SDK handle only when .NET collected them | `Handle` implements `IDisposable`: `Dispose()` or `using` releases it right away |

#### C# events behave like other C# events

The low-level notification events now keep every handler you add, and drop handlers of freed objects. The heos C# wrappers, new in 3.1, work the same way.

| Before | After |
| --- | --- |
| `Lobby.LobbyInterface.LobbyUpdateReceived += OnUpdate` twice and `-=` twice kept calling `OnUpdate` | Two `-=` remove both, and each `-=` removes one, like any C# event |
| A `Node` that added one of its methods to a low-level notification event and was freed without `-=` was still called, and threw `ObjectDisposedException` | Its handler is not called and the connection is removed |

#### C# `UI.KeyCombination` and `UI.InputStateButtonFlags` have their SDK values

In C#, `EOSG.UI.KeyCombination` had the wrong modifier values (`Shift` was `1` instead of `65536`, and `Control_`, `Alt`, `Meta`, `AltGr` and `ValidModifierMask` were wrong too) and no key members, and `EOSG.UI.InputStateButtonFlags` only had `None`. Both are now generated from the SDK, so they match `EOS.UI.KeyCombination` and `EOS.UI.InputStateButtonFlags` in GDScript. Code that compared a key combination against the old C# values must use the SDK values. C# also gains the `EOSG.UI` modifier constants (`Shift`, `Control_`, ...). GDScript names and values are unchanged.

### Build and export

#### Android exports

The plugin now sets up Android exports itself (see [Initialization on Android](/docs/topics/initialization#initialization-on-android)). If you added the EOS SDK to `res://android/build` by hand for an older version, delete the `res://android` folder, install the Android build template again, and set **Client ID** under **Epic Online Services** in your Android export preset.

#### macOS builds load on older macOS

The 3.0.0 macOS library required macOS 26. It is now built for macOS 10.13 and newer on Intel Macs and macOS 11 and newer on Apple silicon, like Godot. Nothing to change in your project.

#### macOS exports are smaller

The macOS export no longer adds a second copy of `libEOSSDK-Mac-Shipping.dylib` (about 50 MB) to `Contents/Frameworks`; the one inside the plugin's framework is the one that loads. The plugin's frameworks now have an `Info.plist`, so the export no longer warns `Info.plist missing or invalid`. Nothing to change in your project.

#### New autoloads are registered for you

3.1.0 adds the `HPresence`, `HStorage`, `HMultiplayer`, `HEcom` and `HUI` autoloads. If you replace the addon files without disabling the plugin, the editor registers them the next time it loads the plugin, as the top of this page explains.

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
