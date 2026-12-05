# External logins

A game sold on Steam, a console or a mobile store can log players in with the account they already have there, instead of an Epic account or a device id. EOS calls these external accounts, and an identity provider is the service that vouches for them (Steam, PlayStation Network, Apple, an OpenID provider of your own, ...). See [Authentication](./authentication.md) for the other ways to log in, and the [Glossary](../glossary.md) for the terms.

There are two ways to use an external account:

| | `HAuth.login_game_services_async(opts)` | `HAuth.login_async(opts)` with `ExternalAuth` |
| --- | --- | --- |
| EOS interface | [Connect](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/connect-interface) (Epic Game Services) | [Auth](https://dev.epicgames.com/docs/epic-online-services/accounts-and-social/eos-epic-account-services/auth-interface) (Epic Account Services), then Connect |
| Options | `EOS.Connect.LoginOptions` | `EOS.Auth.LoginOptions` |
| Player gets | A product user id | An Epic account linked to the external account, and a product user id |
| `HAuth.has_epic_account()` | `false` | `true` |
| Friends, presence, overlay, store | No | Yes |
| First login | `HAuth` creates the product user | The player logs in to or creates an Epic account to link, once |

Both need the identity provider set up for your product and its sandbox in the Developer Portal. See Epic's [Identity Provider Management](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/identity-provider-management). Getting the token from the platform (Steamworks, Sign in with Apple, ...) is up to your game or another plugin; EOS only checks it.

## Log in to Epic Game Services

`login_game_services_async()` logs in with an `EOS.Connect.LoginOptions`. Set `credentials.type` to the provider's `EOS.ExternalCredentialType` and `credentials.token` to the token as a `String`. For Steam, use a session ticket for the Web API, made with the identity you entered for the Steam identity provider in the Developer Portal, and pass it hex-encoded. In this script, `get_steam_ticket_async()` stands for your code that asks Steam for that ticket:

```gdscript
extends Node

func _ready() -> void:
	HAuth.connect_auth_expiring.connect(_on_connect_auth_expiring)


func login_with_steam() -> bool:
	var opts := EOS.Connect.LoginOptions.new()
	opts.credentials = EOS.Connect.Credentials.new()
	opts.credentials.type = EOS.ExternalCredentialType.SteamSessionTicket
	opts.credentials.token = await get_steam_ticket_async()
	if not await HAuth.login_game_services_async(opts):
		print("Could not log in: ", EOS.result_str(HAuth.last_result))
		return false
	return true


func _on_connect_auth_expiring() -> void:
	await login_with_steam()


func get_steam_ticket_async() -> String:
	return ""
```

For an OpenID provider, use `EOS.ExternalCredentialType.OpenidAccessToken` and the access token your provider issued. Apple, Google, Amazon, Oculus and Nintendo account logins also need a display name: set `opts.user_login_info = EOS.Connect.UserLoginInfo.new()` and its `display_name`. The token format of each type is described with [`EOS_EExternalCredentialType`](https://dev.epicgames.com/docs/api-ref/enums/eos-e-external-credential-type) in Epic's API reference.

- The first time an external account logs in, EOS has no product user for it, and `HAuth` creates one. The next logins with the same external account get the same `HAuth.product_user_id`.
- After the login, `HAuth` reads which external account the player used into `HAuth.external_account_info` (an `HExternalAccount`), sets `HAuth.display_name` from it when it has one, and emits `external_account_info_changed` and `display_name_changed`. Set `HAuth.auto_fetch_external_account = false` to skip this.
- `HAuth.get_external_accounts_async(product_user_id)` returns every external account linked to a product user.

## Keep the login alive

An Epic Game Services login expires after about an hour. After a device id or Epic account login, `HAuth` logs in again on its own. It can't do that with an external token, because it can't get a fresh one: about a minute before the login expires it emits `HAuth.connect_auth_expiring`. Get a fresh token from the platform and call `login_game_services_async()` again with it, as `_on_connect_auth_expiring()` does in the script above. The player keeps the same product user id, and `HAuth` emits `login_refreshed`, not `logged_in`. While the player is logged in, `login_game_services_async()` only takes credentials of the same type, for the same account. Credentials of another type fail with `EOS.Result.InvalidState`. So do credentials of the same type for another account, for example when the player switched accounts on the platform: the call returns `false` and emits `login_error`, and nothing changes. The player stays logged in with the same ids, in the same lobbies, sessions and `HMultiplayer` game, and no product user is created for the other account. To log in as someone else, call `logout_async()` first, which leaves those and emits `logged_out`, then log in again.

## Log in with an Epic account through the external account

To also give the player an Epic account, log in through Epic Account Services with the `ExternalAuth` credential type. This needs the [Epic Account Services setup](../getting-started.md#6-optional-log-in-with-epic-accounts) as well as the identity provider:

```gdscript
func login_epic_with_steam(ticket_hex: String) -> bool:
	var opts := EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.ExternalAuth
	opts.credentials.external_type = EOS.ExternalCredentialType.SteamSessionTicket
	opts.credentials.token = ticket_hex
	opts.scope_flags = HAuth.auth_login_scope_flags
	return await HAuth.login_async(opts)
```

- When the external account is already linked to an Epic account, the player is logged in without seeing anything.
- When it isn't, and `HAuth.auto_link_account` is `true` (the default), `HAuth` starts linking: the SDK asks the player to log in to their Epic account or create one, and links the external account to it. A link can't be undone from the game. With `auto_link_account = false` the login fails with `EOS.Result.InvalidUser` instead.
- Once logged in, `HAuth` logs the player in to Epic Game Services with the Epic account and refreshes that login itself, as for any Epic account login. `connect_auth_expiring` isn't emitted.

On Windows this login type needs the EOS bootstrapper, like the Account Portal; see [Initialization on Windows](./initialization.md#initialization-on-windows).

## Signals

| Signal | Emitted when |
| --- | --- |
| `logged_in` | The player is logged in to Epic Game Services |
| `login_refreshed` | A new `login_game_services_async()` call refreshed an external login, or `HAuth` refreshed a device id or Epic account login |
| `login_error(result_code)` | The SDK rejected the login |
| `connect_auth_expiring` | An external login is about to expire; log in again with a fresh token |
| `external_account_info_changed` | `HAuth.external_account_info` was read after the login, or cleared on logout |
| `logged_out` | The player logged out, or the SDK logged them out |

## When a call fails

A failed login returns `false`, `HAuth.last_result` holds the `EOS.Result`, `HAuth.login_error` is emitted, and `HPlatform.operation_failed` is emitted with the call's name (`"HAuth.login_game_services_async"`). Common results:

- `EOS.Result.ConnectExternalServiceConfigurationFailure`: the identity provider isn't set up for the product or its sandbox.
- `EOS.Result.ConnectExternalTokenValidationFailed`: the provider rejected the token. Get a fresh one.
- `EOS.Result.InvalidParameters`: a field the credential type needs is missing, like the display name for Apple.
- `EOS.Result.InvalidRequest` from `login_async()`: the SDK could not use the external token for an Epic account login.

## Reference

- [HAuth](../heos/hauth.md) and [HExternalAccount](../heos/hexternalaccount.md)
- The [Connect](../api/connect.md) and [Auth](../api/auth.md) interfaces of the low-level API
