# Authentication

Every online feature acts for a logged in player. The `HAuth` autoload logs the player in and out, holds their ids and display name, and emits signals when the login changes. Set up the platform first (see [Initialization](./initialization.md)).

EOS has two kinds of login. Any login gives the player a product user id (`HAuth.product_user_id`), which lobbies, sessions, P2P, cloud saves, stats and achievements need; `HAuth.is_logged_in()` tells whether there is one. A login with an Epic account also gives an Epic account id (`HAuth.epic_account_id`), which friends, presence, the store and user info need; `HAuth.has_epic_account()` tells whether there is one. [Which login a feature needs](../getting-started.md#which-login-a-feature-needs) lists every feature.

## Quick start

```gdscript
func _ready() -> void:
	HAuth.logged_in.connect(_on_logged_in)
	HAuth.logged_out.connect(_on_logged_out)
	if not await HAuth.login_auto_async("Player 1"):
		print("Could not log in: ", EOS.result_str(HAuth.last_result))


func _on_logged_in() -> void:
	print("Logged in as ", HAuth.display_name, ", Epic account: ", HAuth.has_epic_account())


func _on_logged_out() -> void:
	print("Logged out")
```

## Log in without picking a method

`HAuth.login_auto_async(display_name)` logs in the way that fits the platform:

1. With the Epic login stored on the device by an earlier Epic Account Portal login (persistent auth). A failed attempt here is expected and is not reported through `HAuth.login_error` or `HPlatform.operation_failed`. A stored login the SDK rejects is deleted.
2. Without one, it follows `HAuth.auto_login_mode`:
   - `HAuth.AutoLoginMode.EPIC_ACCOUNT` (default on desktop): opens the Epic Account Portal in the browser.
   - `HAuth.AutoLoginMode.EPIC_ACCOUNT_IF_STORED` (default on mobile): logs in anonymously with the device id.
   - `HAuth.AutoLoginMode.ANONYMOUS`: skips the stored login and always logs in anonymously, for games that don't use Epic accounts.

`display_name` is only used for an anonymous login, and is `"Player"` when empty. It returns `true` once the player is logged in, also when they already were.

```gdscript
HAuth.auto_login_mode = HAuth.AutoLoginMode.EPIC_ACCOUNT_IF_STORED
if await HAuth.login_auto_async("Player 1"):
	print("Epic account: ", HAuth.has_epic_account())
```

## Other ways to log in

| Call | Epic account | Use it for |
| --- | --- | --- |
| `login_anonymous_async(display_name)` | No | Players without an Epic account. The device id keeps the same product user id on this device until `delete_device_id_async()` |
| `login_account_portal_async()` | Yes | Logging in through the Epic Account Portal in the browser. The login is stored on the device for next time |
| `login_persistent_auth_async()` | Yes | Logging in with the login stored by an earlier Account Portal login, without a browser |
| `login_launcher_async()` | Yes | A game started from the Epic Games Launcher or the Epic Games Store |
| `login_devtool_async(server_url, credential_name)` | Yes | Development: logs in with a credential of the Dev Auth Tool |
| `login_async(opts)` | Yes | Any Epic Account Services login, with an `EOS.Auth.LoginOptions` |
| `login_game_services_async(opts)` | No | Any login with external credentials (Steam, PlayStation, Apple, OpenID, ...), with an `EOS.Connect.LoginOptions`. See [External logins](./external-logins.md) |

After an Epic account login, `HAuth` also logs the player in to Epic Game Services, so they get a product user id too. `logout_async()` logs out of both. Before that it ends the player's online activity: it leaves the `HMultiplayer` game on EOS (`ended` with `LEFT`), then every session and lobby that `HSessions` and `HLobbies` track, destroying the ones the player owns, and each emits `left`.

## Cancel an Account Portal login

An Account Portal login waits until the player finishes logging in in the browser. If they close the browser, or it never opens, the login keeps waiting, so give the player a way out: `HAuth.cancel_login_async()` ends it. The pending `login_account_portal_async()` or `login_auto_async()` call then returns `false` with `EOS.Result.Canceled`, and emits `login_error` and `HPlatform.operation_failed` once, like any failed login. It also cancels a device code login waiting after `pin_grant_requested`.

```gdscript
func _on_cancel_pressed() -> void:
	await HAuth.cancel_login_async()
```

`cancel_login_async()` returns `true` when no such login is waiting any more, also when none was. A login that no longer waits for the player, because it already finished or is logging in to Epic Game Services, finishes as usual.

On Linux, the SDK opens the browser with `xdg-open`, from the `xdg-utils` package that desktop distributions install. Without it, the browser never opens and the login waits until it is cancelled; see [Troubleshooting](./troubleshooting.md#account-portal-login-never-finishes-on-linux).

## Test with two players

An anonymous login uses the device id, which is stored for the user account of the computer. Two copies of the game on one computer therefore log in as the same player and can't see each other as two players in a lobby. To test with two players on one computer, use the Dev Auth Tool:

1. Get the Dev Auth Tool. It is not part of the plugin: it comes with the EOS SDK, which you download from the [Developer Portal](https://dev.epicgames.com/portal). In the download, unzip `EOS_DevAuthTool-<platform>-<version>.zip` from the `SDK/Tools` folder. See Epic's [Developer Authentication Tool](https://dev.epicgames.com/docs/epic-online-services/accounts-and-social/eos-epic-account-services/developer-authentication-tool) page.
2. Run it, start it on port `4545`, and log in to two Epic accounts in it, with the credential names `Player1` and `Player2`. The Epic accounts need the [Epic Account Services setup](../getting-started.md#6-optional-log-in-with-epic-accounts) like any Epic account login.
3. Log in each copy of the game with its own credential:

```gdscript
var credential := "Player2" if "--player2" in OS.get_cmdline_user_args() else "Player1"
await HAuth.login_devtool_async("localhost:4545", credential)
```

To test networked gameplay without any login, use the ENet transport of [Multiplayer](./multiplayer.md).

## Login state and signals

- `logged_in` is emitted when the player has logged in to Epic Game Services, and `logged_out` when they logged out: after `logout_async()`, and also when the SDK logs them out, for example when a login refresh fails. `login_error(result_code)` is emitted when a login failed.
- The Epic Game Services login expires about once an hour. After a device id or Epic account login, `HAuth` logs in again before it expires and emits `login_refreshed`, not `logged_in`. After a login with other external credentials (Steam, OpenID, ...) it emits `connect_auth_expiring`: get fresh credentials and call `login_game_services_async()` again, which emits `login_refreshed` too (see [Keep the login alive](./external-logins.md#keep-the-login-alive)).
- Log out before logging in as someone else. A login call while a player is logged in fails with `EOS.Result.InvalidState` and emits `login_error`, without logging in again or emitting `logged_in`. `login_auto_async()` returns `true` instead, without doing anything, so it is safe to call on every start. `login_game_services_async()` only takes credentials of the same type as the current login then, for the same account, to refresh an external login; credentials of another account fail with `InvalidState` too.
- `display_name_changed` is emitted when `HAuth.display_name` is set during a login, and when it is cleared on logout. The login fetches the display name before it emits `logged_in` and returns, so `HAuth.display_name` is ready in a `logged_in` handler.
- `HAuth.product_user_id` and `HAuth.epic_account_id` are empty while nobody is logged in. They follow logins made with `EOS.Connect` and `EOS.Auth` directly too.
- `get_user_info_async(epic_account_id)` returns an Epic account's `HUserInfo` (display name, nickname, country, preferred language). It needs an Epic account login.
- `get_external_accounts_async(product_user_id)` returns the external accounts (Epic, Steam, ...) linked to a product user, as `HExternalAccount`.

## When a call fails

A failed login returns `false`, `HAuth.last_result` holds the `EOS.Result`, `HAuth.login_error` is emitted, and `HPlatform.operation_failed` is emitted with the call's name (`"HAuth.login_account_portal_async"`). A failed `login_auto_async()` attempt at the stored login is expected and not reported.

With the Dev Auth Tool, `login_devtool_async()` fails with:

- `EOS.Result.NoConnection` when nothing answers at `server_url`: start the tool and check the port.
- `EOS.Result.UnexpectedError` when the tool has no credential with that name: check the spelling against the names the tool shows.
- `EOS.Result.InvalidParameters` when the credential name is empty.

## Reference

- [HAuth](../heos/hauth.md), [HUserInfo](../heos/huserinfo.md) and [HExternalAccount](../heos/hexternalaccount.md)
- The [Auth](../api/auth.md) and [Connect](../api/connect.md) interfaces of the low-level API
