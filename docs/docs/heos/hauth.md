---
title: HAuth
sidebar_position: 2
description: "Autoload that logs the local user in and out: anonymously with a device id, with an Epic account, or with an external identity provider."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hauth.gd
---

# HAuth

Autoload, defined in `heos/hauth.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HAuth`. Generated from the script's `##` comments.

Guide: [Authentication](../topics/authentication.md), [External logins](../topics/external-logins.md). Low-level API: [Auth](../api/auth.md), [Connect](../api/connect.md), [UserInfo](../api/userinfo.md).

Autoload that logs the local user in and out: anonymously with a device id, with an Epic account, or with an external identity provider.

Holds the logged in user's ids and display name, and emits signals when the login state changes.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`epic_account_id`](#epic_account_id) |  |
| `String` | [`product_user_id`](#product_user_id) |  |
| `String` | [`display_name`](#display_name) |  |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |
| `bool` | [`auto_fetch_external_account`](#auto_fetch_external_account) | `true` |
| [`HExternalAccount`](./hexternalaccount.md) | [`external_account_info`](#external_account_info) |  |
| `bool` | [`auto_link_account`](#auto_link_account) | `true` |
| `bool` | [`auto_connect_account`](#auto_connect_account) | `true` |
| `int` | [`auth_login_scope_flags`](#auth_login_scope_flags) | `EOS.Auth.AuthScopeFlags.BasicProfile \| EOS.Auth.AuthScopeFlags.Presence \| EOS.Auth.AuthScopeFlags.FriendsList` |
| `int` | [`auth_login_flags`](#auth_login_flags) | `EOS.Auth.LoginFlags.None` |
| [`AutoLoginMode`](#AutoLoginMode) | [`auto_login_mode`](#auto_login_mode) | `AutoLoginMode.EPIC_ACCOUNT_IF_STORED if OS.has_feature("mobile") else AutoLoginMode.EPIC_ACCOUNT` |

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`is_logged_in`](#is_logged_in)`()` |
| `bool` | [`has_epic_account`](#has_epic_account)`()` |
| `bool` | [`login_auto_async`](#login_auto_async)`(p_display_name: String = "")` |
| `bool` | [`login_devtool_async`](#login_devtool_async)`(server_url: String, credential_name: String)` |
| `bool` | [`login_account_portal_async`](#login_account_portal_async)`()` |
| `bool` | [`login_launcher_async`](#login_launcher_async)`()` |
| `bool` | [`login_async`](#login_async)`(opts: EOS.Auth.LoginOptions)` |
| `bool` | [`logout_async`](#logout_async)`()` |
| `bool` | [`login_game_services_async`](#login_game_services_async)`(opts: EOS.Connect.LoginOptions)` |
| `bool` | [`login_persistent_auth_async`](#login_persistent_auth_async)`()` |
| `bool` | [`cancel_login_async`](#cancel_login_async)`()` |
| `bool` | [`delete_persistent_auth_async`](#delete_persistent_auth_async)`(refresh_token: String = "")` |
| `bool` | [`login_anonymous_async`](#login_anonymous_async)`(p_user_display_name: String)` |
| `bool` | [`delete_device_id_async`](#delete_device_id_async)`()` |
| [`HUserInfo`](./huserinfo.md) | [`get_user_info_async`](#get_user_info_async)`(p_epic_account_id: String = epic_account_id)` |
| [`HExternalAccount`](./hexternalaccount.md) | [`get_external_account_by_type_async`](#get_external_account_by_type_async)`(p_external_account_type: EOS.ExternalAccountType, p_product_user_id: String = product_user_id)` |
| [`Array[HExternalAccount]`](./hexternalaccount.md) | [`get_external_accounts_async`](#get_external_accounts_async)`(p_product_user_id: String = product_user_id)` |
| [`HExternalAccount`](./hexternalaccount.md) | [`get_product_user_info_async`](#get_product_user_info_async)`(p_product_user_id: String = product_user_id)` |

## Signals

### logged_in {#logged_in}

```gdscript
signal logged_in
```

C#: `HAuth.LoggedIn`

Emitted when the user is logged in: after the Epic Game Services login (so [`product_user_id`](#product_user_id) is set), which every login method ends with, also after an Epic account login. With [`auto_connect_account`](#auto_connect_account) off, an Epic account login emits it right after [`logged_in_auth`](#logged_in_auth) instead, without a product user id. [`display_name`](#display_name) and [`external_account_info`](#external_account_info) are already filled.<br /> Not emitted when the login is refreshed, by HAuth or by a [`login_game_services_async()`](#login_game_services_async) call after [`connect_auth_expiring`](#connect_auth_expiring), see [`login_refreshed`](#login_refreshed). A login call made while a user is logged in fails and doesn't emit it either

### logged_out {#logged_out}

```gdscript
signal logged_out
```

C#: `HAuth.LoggedOut`

Emitted when the user logs out of Epic Game Services: after [`logout_async()`](#logout_async), and when the SDK logs the user out, for example when a login refresh fails or the game logs out through `EOS.Connect` directly

### login_error {#login_error}

```gdscript
signal login_error(result_code: EOS.Result)
```

C#: `HAuth.LoginError`

Emitted once with `result_code` when a login call fails, whatever the step: a check HAuth makes before calling the SDK (like an empty display name, a missing `-AUTH_PASSWORD`, a platform that isn't set up or a user that is already logged in), a failed device id creation in [`login_anonymous_async()`](#login_anonymous_async), or the SDK rejecting the login. It comes after [`login_auth_error`](#login_auth_error) or [`login_connect_error`](#login_connect_error) when the SDK rejected a step, with the same `result_code` as [`last_result`](#last_result) and [`HPlatform.operation_failed`](./hplatform.md#operation_failed).<br /> Also emitted when HAuth fails to refresh the login before it expires. Not emitted for the attempt at the stored login in [`login_auto_async()`](#login_auto_async), which is expected to fail when there is none

### logged_in_auth {#logged_in_auth}

```gdscript
signal logged_in_auth
```

C#: `HAuth.LoggedInAuth`

Emitted when the user logged in to Epic Account Services with an Epic account, so [`epic_account_id`](#epic_account_id) is set. It comes before the Epic Game Services login, and before [`logged_in`](#logged_in)

### logged_out_auth {#logged_out_auth}

```gdscript
signal logged_out_auth
```

C#: `HAuth.LoggedOutAuth`

Emitted when the Epic account logged out of Epic Account Services, after [`logout_async()`](#logout_async) or when the SDK logged it out. [`epic_account_id`](#epic_account_id) is empty again

### login_auth_error {#login_auth_error}

```gdscript
signal login_auth_error(result_code: EOS.Result)
```

C#: `HAuth.LoginAuthError`

Emitted with `result_code` when the Epic Account Services part of a login failed: the SDK rejected the Epic account login, linking an external account to an Epic account failed, or the Epic account had no token for the Epic Game Services login. [`login_error`](#login_error) follows when the login call returns

### logged_in_connect {#logged_in_connect}

```gdscript
signal logged_in_connect
```

C#: `HAuth.LoggedInConnect`

Emitted when the user logged in to Epic Game Services, so [`product_user_id`](#product_user_id) is set, right before [`logged_in`](#logged_in). Not emitted when HAuth refreshes the login

### logged_out_connect {#logged_out_connect}

```gdscript
signal logged_out_connect
```

C#: `HAuth.LoggedOutConnect`

Emitted when the user logged out of Epic Game Services, after [`logout_async()`](#logout_async) or when the SDK logged them out. [`product_user_id`](#product_user_id) is empty again. [`logged_out`](#logged_out) follows

### login_connect_error {#login_connect_error}

```gdscript
signal login_connect_error(result_code: EOS.Result)
```

C#: `HAuth.LoginConnectError`

Emitted with `result_code` when the SDK rejected the Epic Game Services login, or could not create the product user on a first login. [`login_error`](#login_error) follows when the login call returns

### login_refreshed {#login_refreshed}

```gdscript
signal login_refreshed
```

C#: `HAuth.LoginRefreshed`

Emitted when the Epic Game Services login was refreshed before it expired: by HAuth itself, about once an hour after a device id or Epic account login, or by a [`login_game_services_async()`](#login_game_services_async) call with fresh external credentials after [`connect_auth_expiring`](#connect_auth_expiring). The user stays logged in with the same ids; [`logged_in`](#logged_in) is not emitted again

### connect_auth_expiring {#connect_auth_expiring}

```gdscript
signal connect_auth_expiring
```

C#: `HAuth.ConnectAuthExpiring`

Emitted when the Epic Game Services login is about to expire and HAuth cannot refresh it itself. This happens when the user logged in with [`login_game_services_async()`](#login_game_services_async) using external credentials (Steam, OpenID, Apple, ...). Get fresh credentials from the identity provider and call [`login_game_services_async()`](#login_game_services_async) again to keep the session; it emits [`login_refreshed`](#login_refreshed).

### pin_grant_requested {#pin_grant_requested}

```gdscript
signal pin_grant_requested(pin_grant_info: Dictionary)
```

C#: `HAuth.PinGrantRequested`

Emitted while logging in to Epic Account Services when the user has to finish the login on another device (PIN grant, used on consoles). Show the code and the URL to the user. The pending [`login_async()`](#login_async) call returns once they complete it, or with an error when it expires.<br /> `pin_grant_info` has the following keys:

```gdscript
user_code: String - code the user enters on the other device
verification_uri: String - URL where the user enters the code
verification_uri_complete: String - URL with the code already filled in
expires_in: int - seconds the user has to complete the login
```

### display_name_changed {#display_name_changed}

```gdscript
signal display_name_changed
```

C#: `HAuth.DisplayNameChanged`

Emitted when [`display_name`](#display_name) changed: after an anonymous login, when the account's name arrives after a login with an Epic account or external credentials (with [`auto_fetch_external_account`](#auto_fetch_external_account) on), and when it is cleared on logout

### external_account_info_changed {#external_account_info_changed}

```gdscript
signal external_account_info_changed
```

C#: `HAuth.ExternalAccountInfoChanged`

Emitted when [`external_account_info`](#external_account_info) changed: when it arrives after a login with an Epic account or external credentials (with [`auto_fetch_external_account`](#auto_fetch_external_account) on), and when it is cleared on logout

## Enumerations

### AutoLoginMode {#AutoLoginMode}

```gdscript
enum AutoLoginMode {
	EPIC_ACCOUNT,
	EPIC_ACCOUNT_IF_STORED,
	ANONYMOUS,
}
```

C#: `HAuth.AutoLoginModeEnum`

How [`login_auto_async()`](#login_auto_async) logs in when no Epic login is stored on the device

- `EPIC_ACCOUNT` = `0`: Log in with the stored Epic login, else open the Epic Account Portal in the browser. The default on desktop
- `EPIC_ACCOUNT_IF_STORED` = `1`: Log in with the stored Epic login, else log in anonymously with the device id. The default on mobile
- `ANONYMOUS` = `2`: Always log in anonymously with the device id, for games that don't use Epic accounts

## Property descriptions

### epic_account_id {#epic_account_id}

```gdscript
var epic_account_id: String
```

C#: `HAuth.EpicAccountId`

Read-only. The epic account id of the logged in user (Used for Epic Account Services). Stored in `EOSGRuntime.local_epic_account_id`, so it also follows logins and logouts made through `EOS.Auth` directly

### product_user_id {#product_user_id}

```gdscript
var product_user_id: String
```

C#: `HAuth.ProductUserId`

Read-only. The product user id of the logged in user (Used for Epic Game Services). Stored in `EOSGRuntime.local_product_user_id`, so it also follows logins and logouts made through `EOS.Connect` directly

### display_name {#display_name}

```gdscript
var display_name: String
```

C#: `HAuth.DisplayName`

Read-only. The display name of the logged in user

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HAuth.LastResult`

Read-only. Result of the last call on HAuth that talked to EOS: `EOS.Result.Success` when it worked

### auto_fetch_external_account {#auto_fetch_external_account}

```gdscript
var auto_fetch_external_account: bool = true
```

C#: `HAuth.AutoFetchExternalAccount`

Whether to automatically fetch the external account linked with Epic Game Services (default true)

### external_account_info {#external_account_info}

```gdscript
var external_account_info: HExternalAccount
```

C#: `HAuth.ExternalAccountInfo`

Read-only. The external account the logged in user last logged in to Epic Game Services with, or `null`. Filled after a login with external credentials when [`auto_fetch_external_account`](#auto_fetch_external_account) is true. See [`external_account_info_changed`](#external_account_info_changed)

### auto_link_account {#auto_link_account}

```gdscript
var auto_link_account: bool = true
```

C#: `HAuth.AutoLinkAccount`

Whether to automatically link an epic account for external identity provider (default true)

### auto_connect_account {#auto_connect_account}

```gdscript
var auto_connect_account: bool = true
```

C#: `HAuth.AutoConnectAccount`

Whether to automatically login to Epic Game Services after logging in to Epic Account Services (default true)

### auth_login_scope_flags {#auth_login_scope_flags}

```gdscript
var auth_login_scope_flags: int = EOS.Auth.AuthScopeFlags.BasicProfile | EOS.Auth.AuthScopeFlags.Presence | EOS.Auth.AuthScopeFlags.FriendsList
```

C#: `HAuth.AuthLoginScopeFlags`

Default scope flags used when logging in with Epic Account Services<br /> Flags from [`EOS.Auth.AuthScopeFlags`](../api/auth.md#authscopeflags)

### auth_login_flags {#auth_login_flags}

```gdscript
var auth_login_flags: int = EOS.Auth.LoginFlags.None
```

C#: `HAuth.AuthLoginFlags`

Default login flags used when logging in with Epic Account Services.<br /> Flags from [`EOS.Auth.LoginFlags`](../api/auth.md#loginflags)

### auto_login_mode {#auto_login_mode}

```gdscript
var auto_login_mode: AutoLoginMode = AutoLoginMode.EPIC_ACCOUNT_IF_STORED if OS.has_feature("mobile") else AutoLoginMode.EPIC_ACCOUNT
```

C#: `HAuth.AutoLoginMode`

How [`login_auto_async()`](#login_auto_async) logs in when no Epic login is stored: [`AutoLoginMode.EPIC_ACCOUNT`](#AutoLoginMode) on desktop, [`AutoLoginMode.EPIC_ACCOUNT_IF_STORED`](#AutoLoginMode) on mobile

## Method descriptions

### is_logged_in {#is_logged_in}

```gdscript
func is_logged_in() -> bool
```

C#: `HAuth.IsLoggedIn`

Whether a user is logged in to Epic Game Services, which lobbies, sessions, P2P, stats, achievements and the other Game Services features need. It is `false` again after the platform is released (see [`HPlatform.is_ready()`](./hplatform.md#is_ready)), even though [`product_user_id`](#product_user_id) keeps its value

### has_epic_account {#has_epic_account}

```gdscript
func has_epic_account() -> bool
```

C#: `HAuth.HasEpicAccount`

Whether the logged in user has an Epic account, logged in to Epic Account Services. Friends, presence and user info need one; an anonymous (device id) login has none. Like [`is_logged_in()`](#is_logged_in), it is `false` after the platform is released

### login_auto_async {#login_auto_async}

```gdscript
func login_auto_async(p_display_name: String = "") -> bool
```

C#: `HAuth.LoginAutoAsync`

Log in the way that fits the platform, without picking a login function. Returns `true` when the user is logged in, also when they already were: then it changes nothing and emits no signal.<br /> It tries the Epic login stored by an earlier Epic Account Portal login first (see [`login_persistent_auth_async()`](#login_persistent_auth_async)). Without one it follows [`auto_login_mode`](#auto_login_mode): the Epic Account Portal on desktop, or an anonymous device id login on mobile or for games without Epic accounts.<br /> `p_display_name` is the name for an anonymous login, `"Player"` when empty. A failed attempt at the stored login is expected and is not reported through [`login_error`](#login_error) or [`HPlatform.operation_failed`](./hplatform.md#operation_failed); a stored login the SDK rejects is deleted.

### login_devtool_async {#login_devtool_async}

```gdscript
func login_devtool_async(server_url: String, credential_name: String) -> bool
```

C#: `HAuth.LoginDevtoolAsync`

Login using the Epic Dev Auth tool<br /> Fails with `EOS.Result.InvalidState` when a user is already logged in, without logging in again: call [`logout_async()`](#logout_async) first to switch users, or use [`login_auto_async()`](#login_auto_async), which returns `true` when a user is logged in

### login_account_portal_async {#login_account_portal_async}

```gdscript
func login_account_portal_async() -> bool
```

C#: `HAuth.LoginAccountPortalAsync`

Login using Epic Account Portal<br /> Fails with `EOS.Result.InvalidState` when a user is already logged in, without logging in again: call [`logout_async()`](#logout_async) first to switch users, or use [`login_auto_async()`](#login_auto_async), which returns `true` when a user is logged in

### login_launcher_async {#login_launcher_async}

```gdscript
func login_launcher_async() -> bool
```

C#: `HAuth.LoginLauncherAsync`

Login using credentials provided by the Epic Games Launcher<br /> To test this locally provide the cli argument -AUTH\_PASSWORD=&lt;exchange\_code&gt; when running your game like `godot4 . -AUTH_PASSWORD=1234`<br /> You can generate an exchange code by using the DevAuthTool and accessing the following link on a browser: `http://localhost:<PORT>/<credential_name>/exchange_code`<br /> Fails with `EOS.Result.InvalidState` when a user is already logged in, without logging in again: call [`logout_async()`](#logout_async) first to switch users, or use [`login_auto_async()`](#login_auto_async), which returns `true` when a user is logged in

### login_async {#login_async}

```gdscript
func login_async(opts: EOS.Auth.LoginOptions) -> bool
```

C#: `HAuth.LoginAsync`

Login using EOS Auth by either using an Identity provider or Epic games Account. Allows you to use Epic Account Services: Friends, Presence, Social Overlay, ECom, etc. Use it for an Epic Account Services login with your own `EOS.Auth.LoginOptions`. For the common cases, [`login_auto_async()`](#login_auto_async), [`login_account_portal_async()`](#login_account_portal_async), [`login_persistent_auth_async()`](#login_persistent_auth_async) and [`login_launcher_async()`](#login_launcher_async) build the options for you; a game that doesn't need those features can log in without an Epic account with [`login_anonymous_async()`](#login_anonymous_async) or [`login_game_services_async()`](#login_game_services_async).<br /> Fails with `EOS.Result.InvalidState` when a user is already logged in, without logging in again: call [`logout_async()`](#logout_async) first to switch users, or use [`login_auto_async()`](#login_auto_async), which returns `true` when a user is logged in

### logout_async {#logout_async}

```gdscript
func logout_async() -> bool
```

C#: `HAuth.LogoutAsync`

Logout from EOS Auth and or EOS Connect. It first leaves the `HMultiplayer` game on EOS (which emits its `ended` signal), then every session [`HSessions`](./hsessions.md) tracks and every lobby [`HLobbies`](./hlobbies.md) tracks, which destroys the ones the user owns, and each emits its `left` signal. Returns true when it logged out. Returns false with [`last_result`](#last_result) `EOS.Result.InvalidUser` when no user is logged in

### login_game_services_async {#login_game_services_async}

```gdscript
func login_game_services_async(opts: EOS.Connect.LoginOptions) -> bool
```

C#: `HAuth.LoginGameServicesAsync`

Login with EOS Connect by using external credentials.<br /> While a user is logged in, it only takes credentials of the same type as the current Epic Game Services login, to refresh that login with a fresh token after [`connect_auth_expiring`](#connect_auth_expiring): the player keeps the same product user id and it emits [`login_refreshed`](#login_refreshed) instead of [`logged_in`](#logged_in). Other credentials fail with `EOS.Result.InvalidState`; call [`logout_async()`](#logout_async) first to switch users.<br /> Credentials of the same type that belong to another account (another product user, or none yet) fail with `EOS.Result.InvalidState` too, without changing anything: the player stays logged in with the same ids, in the same lobbies, sessions and `HMultiplayer` game, and no product user is created for them

### login_persistent_auth_async {#login_persistent_auth_async}

```gdscript
func login_persistent_auth_async() -> bool
```

C#: `HAuth.LoginPersistentAuthAsync`

Login automatically if an Epic refresh token is stored by a previous login with Epic Account Portal<br /> Fails with `EOS.Result.InvalidState` when a user is already logged in, without logging in again: call [`logout_async()`](#logout_async) first to switch users, or use [`login_auto_async()`](#login_auto_async), which returns `true` when a user is logged in

### cancel_login_async {#cancel_login_async}

```gdscript
func cancel_login_async() -> bool
```

C#: `HAuth.CancelLoginAsync`

Cancels a pending Epic account login that waits for the player: an Account Portal login in the browser ([`login_account_portal_async()`](#login_account_portal_async), or [`login_auto_async()`](#login_auto_async) when it opens the Account Portal), or a device code login waiting for [`pin_grant_requested`](#pin_grant_requested). Returns `true` when no such login is waiting any more, also when none was.<br /> The pending login call then returns `false` with [`last_result`](#last_result) `EOS.Result.Canceled`, and emits [`login_auth_error`](#login_auth_error), [`login_error`](#login_error) and [`HPlatform.operation_failed`](./hplatform.md#operation_failed) once each, like any failed login. A [`login_auto_async()`](#login_auto_async) that is still trying the stored login is cancelled the same way when that attempt fails, before it opens the Account Portal or logs in anonymously.<br /> Use it for a Cancel button while the browser is open, or when the player closed the browser without logging in, which the SDK does not notice.<br /> A login that no longer waits for the player is not cancelled: one that already finished, or that is logging in to Epic Game Services after the Epic account login, finishes as usual

### delete_persistent_auth_async {#delete_persistent_auth_async}

```gdscript
func delete_persistent_auth_async(refresh_token: String = "") -> bool
```

C#: `HAuth.DeletePersistentAuthAsync`

Delete the internally stored Epic refresh token. Returns `true` when it worked, including when no token was stored

### login_anonymous_async {#login_anonymous_async}

```gdscript
func login_anonymous_async(p_user_display_name: String) -> bool
```

C#: `HAuth.LoginAnonymousAsync`

Login to Epic Game Services without any credentials. You must provide a user display name.<br /> The same Product User ID is used on every login from this device, until the device id is deleted with [`delete_device_id_async()`](#delete_device_id_async).<br /> Fails with `EOS.Result.InvalidState` when a user is already logged in, without logging in again: call [`logout_async()`](#logout_async) first to switch users, or use [`login_auto_async()`](#login_auto_async), which returns `true` when a user is logged in

### delete_device_id_async {#delete_device_id_async}

```gdscript
func delete_device_id_async() -> bool
```

C#: `HAuth.DeleteDeviceIdAsync`

Delete the device id stored on this device. Returns `true` when it worked, including when the device had none.<br /> The next [`login_anonymous_async()`](#login_anonymous_async) will create a new device id and a new Product User ID.

### get_user_info_async {#get_user_info_async}

```gdscript
func get_user_info_async(p_epic_account_id: String = epic_account_id) -> HUserInfo
```

C#: `HAuth.GetUserInfoAsync`

Returns the user info of the Epic account `p_epic_account_id` as an [`HUserInfo`](./huserinfo.md), or `null` on failure. Needs a user logged in with an Epic account. An id that isn't an Epic account id fails with `EOS.Result.InvalidParameters`. A product user id has the same form, so EOS gets it and fails with `EOS.Result.NotFound`

### get_external_account_by_type_async {#get_external_account_by_type_async}

```gdscript
func get_external_account_by_type_async(p_external_account_type: EOS.ExternalAccountType, p_product_user_id: String = product_user_id) -> HExternalAccount
```

C#: `HAuth.GetExternalAccountByTypeAsync`

Returns the external account of type `p_external_account_type` linked to the product user `p_product_user_id` as an [`HExternalAccount`](./hexternalaccount.md), or `null` on failure.<br /> Returns `null` with [`last_result`](#last_result) `EOS.Result.NotFound` when they have no account of that type. That is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed) and is not logged as an error

### get_external_accounts_async {#get_external_accounts_async}

```gdscript
func get_external_accounts_async(p_product_user_id: String = product_user_id) -> Array[HExternalAccount]
```

C#: `HAuth.GetExternalAccountsAsync`

Returns all external accounts linked to the product user `p_product_user_id` as an `Array` of [`HExternalAccount`](./hexternalaccount.md), or an empty `Array` on failure. An id that is not a product user id fails with `EOS.Result.InvalidParameters`

### get_product_user_info_async {#get_product_user_info_async}

```gdscript
func get_product_user_info_async(p_product_user_id: String = product_user_id) -> HExternalAccount
```

C#: `HAuth.GetProductUserInfoAsync`

Returns the external account the product user `p_product_user_id` most recently logged in to Epic Game Services with, as an [`HExternalAccount`](./hexternalaccount.md), or `null` on failure.<br /> Returns `null` with [`last_result`](#last_result) `EOS.Result.NotFound` when there is none, as for a Device ID login. That is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed) and is not logged as an error
