## Autoload that logs the local user in and out: anonymously with a device id, with an Epic account, or with an external identity provider.
##
## Holds the logged in user's ids and display name, and emits signals when the login state changes.
extends Node

#region Signals

## Emitted when the user is logged in: after the Epic Game Services login (so [member product_user_id] is set), which every login method ends with, also after an Epic account login. With [member auto_connect_account] off, an Epic account login emits it right after [signal logged_in_auth] instead, without a product user id. [member display_name] and [member external_account_info] are already filled.[br]
## Not emitted when the login is refreshed, by HAuth or by a [method login_game_services_async] call after [signal connect_auth_expiring], see [signal login_refreshed]. A login call made while a user is logged in fails and doesn't emit it either
signal logged_in

## Emitted when the user logs out of Epic Game Services: after [method logout_async], and when the SDK logs the user out, for example when a login refresh fails or the game logs out through [code]EOS.Connect[/code] directly
signal logged_out

## Emitted once with [param result_code] when a login call fails, whatever the step: a check HAuth makes before calling the SDK (like an empty display name, a missing [code]-AUTH_PASSWORD[/code], a platform that isn't set up or a user that is already logged in), a failed device id creation in [method login_anonymous_async], or the SDK rejecting the login. It comes after [signal login_auth_error] or [signal login_connect_error] when the SDK rejected a step, with the same [param result_code] as [member last_result] and [signal HPlatform.operation_failed].[br]
## Also emitted when HAuth fails to refresh the login before it expires. Not emitted for the attempt at the stored login in [method login_auto_async], which is expected to fail when there is none
signal login_error(result_code: EOS.Result)

## Emitted when the user logged in to Epic Account Services with an Epic account, so [member epic_account_id] is set. It comes before the Epic Game Services login, and before [signal logged_in]
signal logged_in_auth

## Emitted when the Epic account logged out of Epic Account Services, after [method logout_async] or when the SDK logged it out. [member epic_account_id] is empty again
signal logged_out_auth

## Emitted with [param result_code] when the Epic Account Services part of a login failed: the SDK rejected the Epic account login, linking an external account to an Epic account failed, or the Epic account had no token for the Epic Game Services login. [signal login_error] follows when the login call returns
signal login_auth_error(result_code: EOS.Result)

## Emitted when the user logged in to Epic Game Services, so [member product_user_id] is set, right before [signal logged_in]. Not emitted when HAuth refreshes the login
signal logged_in_connect

## Emitted when the user logged out of Epic Game Services, after [method logout_async] or when the SDK logged them out. [member product_user_id] is empty again. [signal logged_out] follows
signal logged_out_connect

## Emitted with [param result_code] when the SDK rejected the Epic Game Services login, or could not create the product user on a first login. [signal login_error] follows when the login call returns
signal login_connect_error(result_code: EOS.Result)

## Emitted when the Epic Game Services login was refreshed before it expired: by HAuth itself, about once an hour after a device id or Epic account login, or by a [method login_game_services_async] call with fresh external credentials after [signal connect_auth_expiring]. The user stays logged in with the same ids; [signal logged_in] is not emitted again
signal login_refreshed

## Emitted when the Epic Game Services login is about to expire and HAuth cannot refresh it itself.
## This happens when the user logged in with [method login_game_services_async] using external credentials (Steam, OpenID, Apple, ...).
## Get fresh credentials from the identity provider and call [method login_game_services_async] again to keep the session; it emits [signal login_refreshed].
signal connect_auth_expiring

## Emitted while logging in to Epic Account Services when the user has to finish the login on another device (PIN grant, used on consoles).
## Show the code and the URL to the user. The pending [method login_async] call returns once they complete it, or with an error when it expires.[br]
## [param pin_grant_info] has the following keys:[codeblock]
## user_code: String - code the user enters on the other device
## verification_uri: String - URL where the user enters the code
## verification_uri_complete: String - URL with the code already filled in
## expires_in: int - seconds the user has to complete the login
## [/codeblock]
signal pin_grant_requested(pin_grant_info: Dictionary)

## Emitted when [member display_name] changed: after an anonymous login, when the account's name arrives after a login with an Epic account or external credentials (with [member auto_fetch_external_account] on), and when it is cleared on logout
signal display_name_changed

## Emitted when [member external_account_info] changed: when it arrives after a login with an Epic account or external credentials (with [member auto_fetch_external_account] on), and when it is cleared on logout
signal external_account_info_changed

#endregion


#region Enums

## How [method login_auto_async] logs in when no Epic login is stored on the device
enum AutoLoginMode {
	## Log in with the stored Epic login, else open the Epic Account Portal in the browser. The default on desktop
	EPIC_ACCOUNT,
	## Log in with the stored Epic login, else log in anonymously with the device id. The default on mobile
	EPIC_ACCOUNT_IF_STORED,
	## Always log in anonymously with the device id, for games that don't use Epic accounts
	ANONYMOUS,
}

#endregion


#region Public vars

## Read-only. The epic account id of the logged in user (Used for Epic Account Services). Stored in [code]EOSGRuntime.local_epic_account_id[/code], so it also follows logins and logouts made through [code]EOS.Auth[/code] directly
var epic_account_id: String:
	get:
		var runtime: Node = HUtil._autoload(^"/root/EOSGRuntime")
		return runtime.local_epic_account_id if runtime else ""
	set(value):
		var runtime: Node = HUtil._autoload(^"/root/EOSGRuntime")
		if runtime:
			runtime.local_epic_account_id = value

## Read-only. The product user id of the logged in user (Used for Epic Game Services). Stored in [code]EOSGRuntime.local_product_user_id[/code], so it also follows logins and logouts made through [code]EOS.Connect[/code] directly
var product_user_id: String:
	get:
		var runtime: Node = HUtil._autoload(^"/root/EOSGRuntime")
		return runtime.local_product_user_id if runtime else ""
	set(value):
		var runtime: Node = HUtil._autoload(^"/root/EOSGRuntime")
		if runtime:
			runtime.local_product_user_id = value

## Read-only. The display name of the logged in user
var display_name: String

## Read-only. Result of the last call on HAuth that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success


## Whether to automatically fetch the external account linked with Epic Game Services (default true)
var auto_fetch_external_account: bool = true

## Read-only. The external account the logged in user last logged in to Epic Game Services with, or [code]null[/code]. Filled after a login with external credentials when [member auto_fetch_external_account] is true. See [signal external_account_info_changed]
var external_account_info: HExternalAccount


## Whether to automatically link an epic account for external identity provider (default true)
var auto_link_account: bool = true

## Whether to automatically login to Epic Game Services after logging in to Epic Account Services (default true)
var auto_connect_account: bool = true

## Default scope flags used when logging in with Epic Account Services[br]
## Flags from [enum EOS.Auth.AuthScopeFlags]
var auth_login_scope_flags: int = EOS.Auth.AuthScopeFlags.BasicProfile | EOS.Auth.AuthScopeFlags.Presence | EOS.Auth.AuthScopeFlags.FriendsList

## Default login flags used when logging in with Epic Account Services.[br]
## Flags from [enum EOS.Auth.LoginFlags]
var auth_login_flags: int = EOS.Auth.LoginFlags.None

## How [method login_auto_async] logs in when no Epic login is stored: [constant EPIC_ACCOUNT] on desktop, [constant EPIC_ACCOUNT_IF_STORED] on mobile
var auto_login_mode: AutoLoginMode = AutoLoginMode.EPIC_ACCOUNT_IF_STORED if OS.has_feature("mobile") else AutoLoginMode.EPIC_ACCOUNT

#endregion


#region Private vars 

var _log := HLog.logger("HAuth")
var _last_connect_login_opts: EOS.Connect.LoginOptions
var _connect_user_id: String
var _auth_user_id: String
var _logging_out := false
var _trying_stored_login := false
var _cancel_requested := false
#endregion


#region Built-in methods

func _ready() -> void:
	IEOS.connect_interface_auth_expiration.connect(_on_connect_interface_auth_expiration)
	IEOS.connect_interface_login_status_changed.connect(_on_connect_login_status_changed)
	IEOS.auth_interface_login_status_changed.connect(_on_auth_login_status_changed)

#endregion


#region Public methods

## Whether a user is logged in to Epic Game Services, which lobbies, sessions, P2P, stats, achievements and the other Game Services features need. It is [code]false[/code] again after the platform is released (see [method HPlatform.is_ready]), even though [member product_user_id] keeps its value
func is_logged_in() -> bool:
	return product_user_id != "" and _is_platform_ready()


## Whether the logged in user has an Epic account, logged in to Epic Account Services. Friends, presence and user info need one; an anonymous (device id) login has none. Like [method is_logged_in], it is [code]false[/code] after the platform is released
func has_epic_account() -> bool:
	return epic_account_id != "" and _is_platform_ready()


## Log in the way that fits the platform, without picking a login function. Returns [code]true[/code] when the user is logged in, also when they already were: then it changes nothing and emits no signal.[br]
## It tries the Epic login stored by an earlier Epic Account Portal login first (see [method login_persistent_auth_async]). Without one it follows [member auto_login_mode]: the Epic Account Portal on desktop, or an anonymous device id login on mobile or for games without Epic accounts.[br]
## [param p_display_name] is the name for an anonymous login, [code]"Player"[/code] when empty. A failed attempt at the stored login is expected and is not reported through [signal login_error] or [signal HPlatform.operation_failed]; a stored login the SDK rejects is deleted.
func login_auto_async(p_display_name: String = "") -> bool:
	if not _check_login_ready("HAuth.login_auto_async", false):
		return false
	return _report_login("HAuth.login_auto_async", await _login_auto_async(p_display_name))


## Login using the Epic Dev Auth tool[br]
## Fails with [code]EOS.Result.InvalidState[/code] when a user is already logged in, without logging in again: call [method logout_async] first to switch users, or use [method login_auto_async], which returns [code]true[/code] when a user is logged in
func login_devtool_async(server_url: String, credential_name: String) -> bool:
	if not _check_login_ready("HAuth.login_devtool_async", _has_any_login()):
		return false
	_log.debug("Logging in using Epic Dev Auth tool...")
	var opts := EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.Developer
	opts.credentials.id = server_url
	opts.credentials.token = credential_name
	opts.scope_flags = auth_login_scope_flags
	opts.login_flags = auth_login_flags

	return _report_login("HAuth.login_devtool_async", await _login_async(opts))


## Login using Epic Account Portal[br]
## Fails with [code]EOS.Result.InvalidState[/code] when a user is already logged in, without logging in again: call [method logout_async] first to switch users, or use [method login_auto_async], which returns [code]true[/code] when a user is logged in
func login_account_portal_async() -> bool:
	if not _check_login_ready("HAuth.login_account_portal_async", _has_any_login()):
		return false
	return _report_login("HAuth.login_account_portal_async", await _login_account_portal_async())


## Login using credentials provided by the Epic Games Launcher[br]
## To test this locally provide the cli argument -AUTH_PASSWORD=<exchange_code> when running your game like [code]godot4 . -AUTH_PASSWORD=1234[/code][br]
## You can generate an exchange code by using the DevAuthTool and accessing the following link on a browser: [code]http://localhost:<PORT>/<credential_name>/exchange_code[/code][br]
## Fails with [code]EOS.Result.InvalidState[/code] when a user is already logged in, without logging in again: call [method logout_async] first to switch users, or use [method login_auto_async], which returns [code]true[/code] when a user is logged in
func login_launcher_async() -> bool:
	if not _check_login_ready("HAuth.login_launcher_async", _has_any_login()):
		return false
	_log.debug("Logging in using Epic Games Launcher...")
	var cli_opts: Dictionary = _get_command_line_options()
	var auth_password: String = cli_opts.get("AUTH_PASSWORD", "")

	if "" == auth_password:
		_log.error("Missing -AUTH_PASSWORD=<exchange_code> cli argument. Please see usage docs.")
		return _report_login("HAuth.login_launcher_async", EOS.Result.InvalidParameters)

	var opts := EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.ExchangeCode
	opts.credentials.token = auth_password
	opts.scope_flags = auth_login_scope_flags
	opts.login_flags = auth_login_flags

	return _report_login("HAuth.login_launcher_async", await _login_async(opts))


## Login using EOS Auth by either using an Identity provider or Epic games Account.
## Allows you to use Epic Account Services: Friends, Presence, Social Overlay, ECom, etc.
## Use it for an Epic Account Services login with your own [code]EOS.Auth.LoginOptions[/code]. For the common cases, [method login_auto_async], [method login_account_portal_async], [method login_persistent_auth_async] and [method login_launcher_async] build the options for you; a game that doesn't need those features can log in without an Epic account with [method login_anonymous_async] or [method login_game_services_async].[br]
## Fails with [code]EOS.Result.InvalidState[/code] when a user is already logged in, without logging in again: call [method logout_async] first to switch users, or use [method login_auto_async], which returns [code]true[/code] when a user is logged in
func login_async(opts: EOS.Auth.LoginOptions) -> bool:
	if not _check_login_ready("HAuth.login_async", _has_any_login()):
		return false
	return _report_login("HAuth.login_async", await _login_async(opts))


## Logout from EOS Auth and or EOS Connect. It first leaves the [code]HMultiplayer[/code] game on EOS (which emits its [code]ended[/code] signal), then every session [HSessions] tracks and every lobby [HLobbies] tracks, which destroys the ones the user owns, and each emits its [code]left[/code] signal. Returns true when it logged out. Returns false with [member last_result] [code]EOS.Result.InvalidUser[/code] when no user is logged in
func logout_async() -> bool:
	if not HUtil._check_ready(self, "HAuth.logout_async", HUtil._NEEDS_PLATFORM):
		return false
	return HUtil._report_result(self, "HAuth.logout_async", await _logout_async())


## Login with EOS Connect by using external credentials.[br]
## While a user is logged in, it only takes credentials of the same type as the current Epic Game Services login, to refresh that login with a fresh token after [signal connect_auth_expiring]: the player keeps the same product user id and it emits [signal login_refreshed] instead of [signal logged_in]. Other credentials fail with [code]EOS.Result.InvalidState[/code]; call [method logout_async] first to switch users.[br]
## Credentials of the same type that belong to another account (another product user, or none yet) fail with [code]EOS.Result.InvalidState[/code] too, without changing anything: the player stays logged in with the same ids, in the same lobbies, sessions and [code]HMultiplayer[/code] game, and no product user is created for them
func login_game_services_async(opts: EOS.Connect.LoginOptions) -> bool:
	var refresh := _is_same_connect_login(opts)
	if not _check_login_ready("HAuth.login_game_services_async", is_logged_in() and not refresh):
		return false
	return _report_login("HAuth.login_game_services_async", await _login_game_services_async(opts, "", refresh))


## Login automatically if an Epic refresh token is stored by a previous login with Epic Account Portal[br]
## Fails with [code]EOS.Result.InvalidState[/code] when a user is already logged in, without logging in again: call [method logout_async] first to switch users, or use [method login_auto_async], which returns [code]true[/code] when a user is logged in
func login_persistent_auth_async() -> bool:
	if not _check_login_ready("HAuth.login_persistent_auth_async", _has_any_login()):
		return false
	return _report_login("HAuth.login_persistent_auth_async", await _login_persistent_auth_async())


## Cancels a pending Epic account login that waits for the player: an Account Portal login in the browser ([method login_account_portal_async], or [method login_auto_async] when it opens the Account Portal), or a device code login waiting for [signal pin_grant_requested]. Returns [code]true[/code] when no such login is waiting any more, also when none was.[br]
## The pending login call then returns [code]false[/code] with [member last_result] [code]EOS.Result.Canceled[/code], and emits [signal login_auth_error], [signal login_error] and [signal HPlatform.operation_failed] once each, like any failed login. A [method login_auto_async] that is still trying the stored login is cancelled the same way when that attempt fails, before it opens the Account Portal or logs in anonymously.[br]
## Use it for a Cancel button while the browser is open, or when the player closed the browser without logging in, which the SDK does not notice.[br]
## A login that no longer waits for the player is not cancelled: one that already finished, or that is logging in to Epic Game Services after the Epic account login, finishes as usual
func cancel_login_async() -> bool:
	var operation := "HAuth.cancel_login_async"
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_PLATFORM):
		return false
	_log.debug("Cancelling the pending login...")
	if _trying_stored_login:
		_cancel_requested = true
	var ret: Dictionary = await EOS.Auth.AuthInterface.cancel_login().completed
	var result_code: EOS.Result = ret.result_code
	if result_code == EOS.Result.NoChange:
		_log.debug("No login waits for the player, nothing to cancel")
		result_code = EOS.Result.Success
	return HUtil._report_result(self, operation, result_code)


## Delete the internally stored Epic refresh token. Returns [code]true[/code] when it worked, including when no token was stored
func delete_persistent_auth_async(refresh_token: String = "") -> bool:
	if not HUtil._check_ready(self, "HAuth.delete_persistent_auth_async", HUtil._NEEDS_PLATFORM):
		return false
	_log.debug("Deleting persistent auth...")
	var opts := EOS.Auth.DeletePersistentAuthOptions.new()
	opts.refresh_token = refresh_token
	var ret: Dictionary = await EOS.Auth.AuthInterface.delete_persistent_auth(opts).completed
	if ret.result_code == EOS.Result.NotFound:
		_log.debug("No stored Epic login to delete")
		return HUtil._report_result(self, "HAuth.delete_persistent_auth_async", EOS.Result.Success)
	return HUtil._report_result(self, "HAuth.delete_persistent_auth_async", ret.result_code)


## Login to Epic Game Services without any credentials.
## You must provide a user display name.[br]
## The same Product User ID is used on every login from this device, until the device id is deleted with [method delete_device_id_async].[br]
## Fails with [code]EOS.Result.InvalidState[/code] when a user is already logged in, without logging in again: call [method logout_async] first to switch users, or use [method login_auto_async], which returns [code]true[/code] when a user is logged in
func login_anonymous_async(p_user_display_name: String) -> bool:
	if not _check_login_ready("HAuth.login_anonymous_async", _has_any_login()):
		return false
	return _report_login("HAuth.login_anonymous_async", await _login_anonymous_async(p_user_display_name))


## Delete the device id stored on this device. Returns [code]true[/code] when it worked, including when the device had none.[br]
## The next [method login_anonymous_async] will create a new device id and a new Product User ID.
func delete_device_id_async() -> bool:
	if not HUtil._check_ready(self, "HAuth.delete_device_id_async", HUtil._NEEDS_PLATFORM):
		return false
	_log.debug("Deleting device id...")
	var opts := EOS.Connect.DeleteDeviceIdOptions.new()
	var ret: Dictionary = await EOS.Connect.ConnectInterface.delete_device_id(opts).completed
	if ret.result_code == EOS.Result.NotFound:
		_log.debug("No device id to delete")
		return HUtil._report_result(self, "HAuth.delete_device_id_async", EOS.Result.Success)
	return HUtil._report_result(self, "HAuth.delete_device_id_async", ret.result_code)


## Returns the user info of the Epic account [param p_epic_account_id] as an [HUserInfo], or [code]null[/code] on failure. Needs a user logged in with an Epic account. An id that isn't an Epic account id fails with [code]EOS.Result.InvalidParameters[/code]. A product user id has the same form, so EOS gets it and fails with [code]EOS.Result.NotFound[/code]
func get_user_info_async(p_epic_account_id: String = epic_account_id) -> HUserInfo:
	if not HUtil._check_ready(self, "HAuth.get_user_info_async", HUtil._NEEDS_EPIC_ACCOUNT) or not HUtil._check_epic_account_ids(self, "HAuth.get_user_info_async", PackedStringArray([p_epic_account_id])):
		return null
	var ret: Dictionary = await _get_user_info_async(p_epic_account_id)
	HUtil._report_result(self, "HAuth.get_user_info_async", ret.result_code)
	return ret.user_info


## Returns the external account of type [param p_external_account_type] linked to the product user [param p_product_user_id] as an [HExternalAccount], or [code]null[/code] on failure.[br]
## Returns [code]null[/code] with [member last_result] [code]EOS.Result.NotFound[/code] when they have no account of that type. That is expected, so it does not emit [signal HPlatform.operation_failed] and is not logged as an error
func get_external_account_by_type_async(p_external_account_type: EOS.ExternalAccountType, p_product_user_id: String = product_user_id) -> HExternalAccount:
	if not HUtil._check_ready(self, "HAuth.get_external_account_by_type_async", HUtil._NEEDS_PLATFORM) or not HUtil._check_product_user_ids(self, "HAuth.get_external_account_by_type_async", PackedStringArray([p_product_user_id])):
		return null
	_log.debug("Getting external account by type: external_account_type=%s product_user_id=%s" % [p_external_account_type, p_product_user_id])

	var opts := EOS.Connect.QueryProductUserIdMappingsOptions.new()
	opts.product_user_ids = [p_product_user_id]
	var ret: Dictionary = await EOS.Connect.ConnectInterface.query_product_user_id_mappings(opts).completed
	if not EOS.is_success(ret):
		HUtil._report_result(self, "HAuth.get_external_account_by_type_async", ret.result_code)
		return null

	var copy_opts := EOS.Connect.CopyProductUserExternalAccountByAccountTypeOptions.new()
	copy_opts.account_id_type = p_external_account_type
	copy_opts.target_user_id = p_product_user_id
	var copy_ret: Dictionary = EOS.Connect.ConnectInterface.copy_product_user_external_account_by_account_type(copy_opts)
	var acc_info: Variant = copy_ret.get("external_account_info") if EOS.is_success(copy_ret) else null
	var copy_result: EOS.Result = copy_ret.result_code if not EOS.is_success(copy_ret) or acc_info else EOS.Result.NotFound
	if not HUtil._report_lookup(self, "HAuth.get_external_account_by_type_async", copy_result, "the player has no %s account" % str(EOS.ExternalAccountType.find_key(p_external_account_type))):
		return null
	
	_log.debug("Got external account info: product_user_id=%s" % p_product_user_id)
	
	HUtil._report_result(self, "HAuth.get_external_account_by_type_async", EOS.Result.Success)
	return HExternalAccount.from_external_account_info(acc_info)


## Returns all external accounts linked to the product user [param p_product_user_id] as an [Array] of [HExternalAccount], or an empty [Array] on failure. An id that is not a product user id fails with [code]EOS.Result.InvalidParameters[/code]
func get_external_accounts_async(p_product_user_id: String = product_user_id) -> Array[HExternalAccount]:
	if not HUtil._check_ready(self, "HAuth.get_external_accounts_async", HUtil._NEEDS_PLATFORM) or not HUtil._check_product_user_ids(self, "HAuth.get_external_accounts_async", PackedStringArray([p_product_user_id])):
		return []
	_log.debug("Getting all external accounts: product_user_id=%s" % p_product_user_id)

	var opts := EOS.Connect.QueryProductUserIdMappingsOptions.new()
	opts.product_user_ids = [p_product_user_id]
	var ret: Dictionary = await EOS.Connect.ConnectInterface.query_product_user_id_mappings(opts).completed
	if not EOS.is_success(ret):
		HUtil._report_result(self, "HAuth.get_external_accounts_async", ret.result_code)
		return []


	var copy_opts := EOS.Connect.CopyAllProductUserExternalAccountsOptions.new()
	copy_opts.target_user_id = p_product_user_id
	var ext_accs: Array[HExternalAccount] = []
	for external_account_info: Dictionary in EOS.Connect.ConnectInterface.copy_all_product_user_external_accounts(copy_opts):
		ext_accs.append(HExternalAccount.from_external_account_info(external_account_info))

	HUtil._report_result(self, "HAuth.get_external_accounts_async", EOS.Result.Success)
	return ext_accs


## Returns the external account the product user [param p_product_user_id] most recently logged in to Epic Game Services with, as an [HExternalAccount], or [code]null[/code] on failure.[br]
## Returns [code]null[/code] with [member last_result] [code]EOS.Result.NotFound[/code] when there is none, as for a Device ID login. That is expected, so it does not emit [signal HPlatform.operation_failed] and is not logged as an error
func get_product_user_info_async(p_product_user_id: String = product_user_id) -> HExternalAccount:
	if not HUtil._check_ready(self, "HAuth.get_product_user_info_async", HUtil._NEEDS_PLATFORM) or not HUtil._check_product_user_ids(self, "HAuth.get_product_user_info_async", PackedStringArray([p_product_user_id])):
		return null
	var ret: Dictionary = await _get_product_user_info_async(p_product_user_id)
	HUtil._report_lookup(self, "HAuth.get_product_user_info_async", ret.result_code, "the player has no external account")
	return ret.external_account_info

#endregion


#region Private methods

func _login_auto_async(p_display_name: String) -> EOS.Result:
	if _has_any_login():
		_log.debug("Already logged in")
		return EOS.Result.Success

	if auto_login_mode != AutoLoginMode.ANONYMOUS:
		_cancel_requested = false
		_trying_stored_login = true
		var persistent_res: EOS.Result = await _login_persistent_auth_async(false)
		_trying_stored_login = false
		if persistent_res == EOS.Result.Success or has_epic_account():
			return persistent_res
		if not persistent_res in [EOS.Result.NotFound, EOS.Result.NoConnection, EOS.Result.TimedOut, EOS.Result.ServiceFailure, EOS.Result.TooManyRequests]:
			_log.debug("Deleting the stored Epic login the SDK rejected")
			await EOS.Auth.AuthInterface.delete_persistent_auth(EOS.Auth.DeletePersistentAuthOptions.new()).completed
		if _cancel_requested:
			_cancel_requested = false
			_log.debug("Login cancelled after trying the stored login")
			_emit_login_auth_error(EOS.Result.Canceled)
			return EOS.Result.Canceled
		if auto_login_mode == AutoLoginMode.EPIC_ACCOUNT:
			return await _login_account_portal_async()

	return await _login_anonymous_async(p_display_name if p_display_name.strip_edges() else "Player")


func _login_account_portal_async() -> EOS.Result:
	_log.debug("Logging in using Epic Account Portal...")
	var opts := EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.AccountPortal
	opts.scope_flags = auth_login_scope_flags
	opts.login_flags = auth_login_flags
	return await _login_async(opts)


func _login_persistent_auth_async(p_emit_errors: bool = true) -> EOS.Result:
	_log.debug("Logging in with persistent auth...")
	var opts := EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.PersistentAuth
	opts.scope_flags = auth_login_scope_flags
	opts.login_flags = auth_login_flags
	return await _login_async(opts, p_emit_errors)


func _login_anonymous_async(p_user_display_name: String) -> EOS.Result:
	var user_display_name: String = p_user_display_name.strip_edges()
	if not user_display_name:
		_log.error("User display name is empty")
		return EOS.Result.InvalidParameters
	_log.debug("Logging in anonymously...")

	var opts := EOS.Connect.CreateDeviceIdOptions.new()
	opts.device_model = " ".join(PackedStringArray([OS.get_name(), OS.get_model_name()]))
	var create_ret: Dictionary = await EOS.Connect.ConnectInterface.create_device_id(opts).completed
	if create_ret.result_code == EOS.Result.DuplicateNotAllowed:
		_log.debug("Device id already exists. Using existing device id")
	elif not EOS.is_success(create_ret):
		_log.error("Failed to create device id: result_code=%s" % EOS.result_str(create_ret))
		return create_ret.result_code
	
	var login_opts := EOS.Connect.LoginOptions.new()
	login_opts.credentials = EOS.Connect.Credentials.new()
	login_opts.credentials.type = EOS.ExternalCredentialType.DeviceidAccessToken
	login_opts.credentials.token = null
	login_opts.user_login_info = EOS.Connect.UserLoginInfo.new()
	login_opts.user_login_info.display_name = user_display_name
	
	return await _login_game_services_async(login_opts, user_display_name)


func _login_async(opts: EOS.Auth.LoginOptions, p_emit_errors: bool = true) -> EOS.Result:
	_log.debug("Logging into Epic Account Services (AuthInterface)...")
	var auth_login_request := EOS.Auth.AuthInterface.login(opts)
	auth_login_request.progressed.connect(_on_auth_login_pending)
	var auth_login_ret: Dictionary = await auth_login_request.completed
	var auth_res: EOS.Result = auth_login_ret.result_code
	
	if auth_res == EOS.Result.AuthMFARequired:
		_log.error("Auth requires MFA - This is not supported by the EOS SDK. Please use an account without MFA or use an alternative login method")
		_emit_login_auth_error(auth_res, p_emit_errors)
		return auth_res
	
	if auth_res == EOS.Result.InvalidUser:
		if not auth_login_ret.continuance_token:
			_log.error("Auth login failed - Continuance token is invalid")
			_emit_login_auth_error(EOS.Result.InvalidState, p_emit_errors)
			return EOS.Result.InvalidState
		
		if not auto_link_account:
			_log.error("Auth login failed - External account not connected")
			_emit_login_auth_error(EOS.Result.InvalidUser, p_emit_errors)
			return EOS.Result.InvalidUser
		
		_log.debug("External account not found. Proceeding to connect account...")
		var continue_res: EOS.Result = await _continue_login_async(auth_login_ret.continuance_token)
		if not EOS.is_success(continue_res):
			return continue_res
	
	elif not EOS.is_success(auth_res):
		if p_emit_errors:
			_log.error("Failed to login with EOS Auth: result_code=%s" % EOS.result_str(auth_res))
			_emit_login_auth_error(auth_res)
		else:
			_log.debug("Login with EOS Auth did not work: result_code=%s" % EOS.result_str(auth_res))
		return auth_res
	
	if auth_login_ret.local_user_id:
		epic_account_id = auth_login_ret.local_user_id
	
	if epic_account_id:
		_auth_user_id = epic_account_id
		_log.info("Logged into Epic Account Services")
		_log.debug("Epic account id: %s" % epic_account_id)

	logged_in_auth.emit()

	if not auto_connect_account:
		await _fetch_epic_display_name_async()
		logged_in.emit()
		return EOS.Result.Success

	return await _connect_account_async()


func _logout_async() -> EOS.Result:
	_log.verbose("Logging out from EOS...")
	_logging_out = true
	if is_logged_in():
		for path: NodePath in [^"/root/HMultiplayer", ^"/root/HSessions", ^"/root/HLobbies"]:
			var node: Node = get_node_or_null(path)
			if node:
				await node.call(&"_leave_all_async")
	var ret: EOS.Result = await _logout_connect_and_auth_async()
	_logging_out = false
	return ret


func _logout_connect_and_auth_async() -> EOS.Result:
	var ret: EOS.Result = EOS.Result.InvalidUser
	var logged_out_any := false

	if product_user_id:
		_log.debug("Logging out from EOS Connect")
		_connect_user_id = product_user_id
		var logout_connect_ret: Dictionary = await EOS.Connect.ConnectInterface.logout(EOS.Connect.LogoutOptions.new()).completed
		ret = logout_connect_ret.result_code
		if not EOS.is_success(ret):
			_log.error("Failed to logout of EOS Connect. result_code=%s" % EOS.result_str(ret))
			return ret
		_log.debug("Logged out from EOS connect")
		_on_connect_logged_out(_connect_user_id)
		logged_out_any = true

	if epic_account_id:
		_log.debug("Logging out from EOS Auth")
		_auth_user_id = epic_account_id
		var logout_auth_ret: Dictionary = await EOS.Auth.AuthInterface.logout(EOS.Auth.LogoutOptions.new()).completed
		ret = logout_auth_ret.result_code
		if not EOS.is_success(ret):
			_log.error("Failed to logout of EOS Auth. result_code=%s" % EOS.result_str(ret))
		else:
			_log.debug("Logged out from EOS Auth")
			_on_auth_logged_out(_auth_user_id)
			logged_out_any = true

	if logged_out_any:
		_clear_login()

	return ret


func _on_connect_logged_out(p_product_user_id: String) -> bool:
	if not _connect_user_id or p_product_user_id != _connect_user_id:
		return false
	_connect_user_id = ""
	_last_connect_login_opts = null
	if product_user_id == p_product_user_id:
		product_user_id = ""
	logged_out_connect.emit()
	return true


func _on_auth_logged_out(p_epic_account_id: String) -> bool:
	if not _auth_user_id or p_epic_account_id != _auth_user_id:
		return false
	_auth_user_id = ""
	if epic_account_id == p_epic_account_id:
		epic_account_id = ""
	logged_out_auth.emit()
	return true


func _clear_login() -> void:
	display_name = ""
	external_account_info = null
	display_name_changed.emit()
	external_account_info_changed.emit()
	logged_out.emit()


func _on_connect_login_status_changed(data: Dictionary) -> void:
	if data.current_status != EOS.LoginStatus.NotLoggedIn or not _on_connect_logged_out(data.local_user_id):
		return
	_log.debug("Logged out of Epic Game Services by the SDK")
	if not _logging_out:
		_clear_login()


func _on_auth_login_status_changed(data: Dictionary) -> void:
	if data.current_status != EOS.LoginStatus.NotLoggedIn or not _on_auth_logged_out(data.local_user_id):
		return
	_log.debug("Logged out of Epic Account Services by the SDK")
	if not _logging_out and not is_logged_in():
		_clear_login()


func _login_game_services_async(opts: EOS.Connect.LoginOptions, p_display_name: String = "", p_refresh: bool = false) -> EOS.Result:
	_log.debug("Refreshing the Epic Game Services login..." if p_refresh else "Logging into Epic Game Services (ConnectInterface)...")
	var previous_user_id: String = product_user_id
	var login_ret: Dictionary = await EOS.Connect.ConnectInterface.login(opts).completed
	var login_res: EOS.Result = login_ret.result_code

	if p_refresh and (login_res == EOS.Result.InvalidUser or (EOS.is_success(login_ret) and login_ret.local_user_id != previous_user_id)):
		return await _reject_other_user_refresh_async(login_ret, previous_user_id)

	if login_res == EOS.Result.InvalidUser:
		_log.debug("Epic Game Services user not found. Proceeding to create user...")
		var create_res: EOS.Result = await _create_user_async(login_ret.continuance_token)
		if not EOS.is_success(create_res):
			return create_res
	
	elif not EOS.is_success(login_ret):
		_log.error("Failed to login to Epic Game Services: result_code=%s" % EOS.result_str(login_res))
		_emit_login_connect_error(login_res)
		return login_res

	if login_ret.local_user_id:
		product_user_id = login_ret.local_user_id
	_connect_user_id = product_user_id
	_last_connect_login_opts = opts

	if p_refresh:
		login_refreshed.emit()
		return EOS.Result.Success

	if p_display_name:
		display_name = p_display_name
		display_name_changed.emit()
	
	if product_user_id:
		_log.info("Logged into Epic Games Services")
		_log.debug("Product user id: %s" % product_user_id)
		if auto_fetch_external_account and EOS.ExternalCredentialType.DeviceidAccessToken != opts.credentials.type:
			await _get_product_user_info_async(product_user_id)

	logged_in_connect.emit()
	logged_in.emit()
	return EOS.Result.Success


func _reject_other_user_refresh_async(login_ret: Dictionary, p_product_user_id: String) -> EOS.Result:
	_log.error("Failed to refresh the Epic Game Services login: the credentials belong to another account. Call logout_async() first to log in as someone else")
	if EOS.is_success(login_ret) and login_ret.local_user_id:
		var logout_opts := EOS.Connect.LogoutOptions.new()
		logout_opts.local_user_id = login_ret.local_user_id
		var logout_ret: Dictionary = await EOS.Connect.ConnectInterface.logout(logout_opts).completed
		if not EOS.is_success(logout_ret):
			_log.error("Failed to log out the other product user: result_code=%s" % EOS.result_str(logout_ret))
	if _connect_user_id == p_product_user_id:
		product_user_id = p_product_user_id
	return EOS.Result.InvalidState


func _fetch_epic_display_name_async() -> void:
	var ret: Dictionary = await _get_user_info_async(epic_account_id)
	var user_info: HUserInfo = ret.user_info
	if user_info and user_info.display_name:
		display_name = user_info.display_name
		display_name_changed.emit()


func _get_user_info_async(p_epic_account_id: String) -> Dictionary:
	var ret: Dictionary = await _query_user_info(p_epic_account_id).completed
	return _copy_user_info(ret, p_epic_account_id)


func _query_user_info(p_epic_account_id: String) -> EOSGRequest:
	_log.verbose("Querying user info: epic_account_id=%s" % p_epic_account_id)
	var query_opts := EOS.UserInfo.QueryUserInfoOptions.new()
	query_opts.local_user_id = epic_account_id
	query_opts.target_user_id = p_epic_account_id
	return EOS.UserInfo.UserInfoInterface.query_user_info(query_opts)


func _copy_user_info(query_ret: Dictionary, p_epic_account_id: String) -> Dictionary:
	if not EOS.is_success(query_ret):
		_log.error("Failed to query user info: result_code=%s" % EOS.result_str(query_ret))
		return {result_code = query_ret.result_code, user_info = null}
	
	var copy_opts := EOS.UserInfo.CopyUserInfoOptions.new()
	copy_opts.local_user_id = epic_account_id
	copy_opts.target_user_id = p_epic_account_id
	var copy_ret: Dictionary = EOS.UserInfo.UserInfoInterface.copy_user_info(copy_opts)
	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy user info: result_code=%s" % EOS.result_str(copy_ret))
		return {result_code = copy_ret.result_code, user_info = null}

	return {result_code = EOS.Result.Success, user_info = HUserInfo.from_user_info(copy_ret.user_info)}


func _get_product_user_info_async(p_product_user_id: String) -> Dictionary:
	_log.debug("Getting product user info: product_user_id=%s" % p_product_user_id)

	var opts := EOS.Connect.QueryProductUserIdMappingsOptions.new()
	opts.product_user_ids = [p_product_user_id]
	var ret: Dictionary = await EOS.Connect.ConnectInterface.query_product_user_id_mappings(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to query product user id mappings: result_code=%s" % EOS.result_str(ret))
		return {result_code = ret.result_code, external_account_info = null}

	var copy_opts := EOS.Connect.CopyProductUserInfoOptions.new()
	copy_opts.target_user_id = p_product_user_id
	var copy_ret: Dictionary = EOS.Connect.ConnectInterface.copy_product_user_info(copy_opts)
	if copy_ret.result_code == EOS.Result.NotFound or (EOS.is_success(copy_ret) and not copy_ret.external_account_info):
		return {result_code = EOS.Result.NotFound, external_account_info = null}
	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy product user info: result_code=%s" % EOS.result_str(copy_ret))
		return {result_code = copy_ret.result_code, external_account_info = null}
	
	_log.debug("Got product user info: product_user_id=%s" % p_product_user_id)
	var ext_acc := HExternalAccount.from_external_account_info(copy_ret.external_account_info)
	if ext_acc.product_user_id == product_user_id:
		external_account_info = ext_acc
		external_account_info_changed.emit()

		if ext_acc.display_name:
			display_name = ext_acc.display_name
			display_name_changed.emit()

	return {result_code = EOS.Result.Success, external_account_info = ext_acc}


func _on_connect_interface_auth_expiration(_data: Dictionary) -> void:
	_log.debug("Connect Auth Expiring...")
	if not _last_connect_login_opts or not _last_connect_login_opts.credentials:
		return

	var credential_type: EOS.ExternalCredentialType = _last_connect_login_opts.credentials.type
	if credential_type == EOS.ExternalCredentialType.Epic or credential_type == EOS.ExternalCredentialType.DeviceidAccessToken:
		_refresh_login_async(credential_type)
	else:
		connect_auth_expiring.emit()


func _refresh_login_async(credential_type: EOS.ExternalCredentialType) -> void:
	var res: EOS.Result
	if credential_type == EOS.ExternalCredentialType.Epic:
		res = await _connect_account_async(true)
	else:
		res = await _login_game_services_async(_last_connect_login_opts, "", true)
	if res != EOS.Result.Success:
		login_error.emit(res)


func _on_auth_login_pending(ret: Dictionary) -> void:
	_log.debug("Login pending: result_code=%s" % EOS.result_str(ret.result_code))
	if ret.get("pin_grant_info"):
		pin_grant_requested.emit(ret.pin_grant_info)


func _connect_account_async(p_refresh: bool = false) -> EOS.Result:
	_log.debug("Connecting account to Epic Game Services...")

	var auth_token_ret: Dictionary = EOS.Auth.AuthInterface.copy_user_auth_token(EOS.Auth.CopyUserAuthTokenOptions.new(), epic_account_id)
	if not EOS.is_success(auth_token_ret):
		_log.error("Failed to get user auth token: result_code=%s" % EOS.result_str(auth_token_ret))
		_emit_login_auth_error(auth_token_ret.result_code)
		return auth_token_ret.result_code

	var token: Dictionary = auth_token_ret.user_auth_token

	var login_options := EOS.Connect.LoginOptions.new()
	login_options.credentials = EOS.Connect.Credentials.new()
	login_options.credentials.type = EOS.ExternalCredentialType.Epic
	login_options.credentials.token = token.access_token

	return await _login_game_services_async(login_options, "", p_refresh)


func _continue_login_async(continuance_token: EOSGContinuanceToken) -> EOS.Result:
	_log.debug("Continuing login...")
	var link_opts := EOS.Auth.LinkAccountOptions.new()
	link_opts.continuance_token = continuance_token
	var link_request := EOS.Auth.AuthInterface.link_account(link_opts)
	link_request.progressed.connect(_on_auth_login_pending)
	var link_ret: Dictionary = await link_request.completed
	if not EOS.is_success(link_ret):
		_log.error("Failed to link account: result_code=%s" % EOS.result_str(link_ret))
		_emit_login_auth_error(link_ret.result_code)
		return link_ret.result_code
	
	if link_ret.local_user_id:
		epic_account_id = link_ret.local_user_id

	return EOS.Result.Success
	

func _create_user_async(continuance_token: EOSGContinuanceToken) -> EOS.Result:
	_log.debug("Creating user...")
	var create_opts := EOS.Connect.CreateUserOptions.new()
	create_opts.continuance_token = continuance_token
	var create_ret: Dictionary = await EOS.Connect.ConnectInterface.create_user(create_opts).completed

	if not EOS.is_success(create_ret):
		_log.error("Failed to create user: result_code=%s" % EOS.result_str(create_ret))
		_emit_login_connect_error(create_ret.result_code)
		return create_ret.result_code
	
	if create_ret.local_user_id:
		product_user_id = create_ret.local_user_id
	
	return EOS.Result.Success


func _emit_login_auth_error(result_code: EOS.Result, p_emit: bool = true) -> void:
	if p_emit:
		login_auth_error.emit(result_code)


func _emit_login_connect_error(result_code: EOS.Result) -> void:
	login_connect_error.emit(result_code)


func _check_login_ready(operation: String, p_already_logged_in: bool) -> bool:
	var result_code := HUtil._ready_result(operation, HUtil._NEEDS_PLATFORM)
	if result_code == EOS.Result.Success and p_already_logged_in:
		_log.error("%s failed: a user is already logged in. Call logout_async() first to log in as someone else" % operation)
		result_code = EOS.Result.InvalidState
	return result_code == EOS.Result.Success or _report_login(operation, result_code, false)


func _is_platform_ready() -> bool:
	var platform: Node = get_node_or_null(^"/root/HPlatform")
	return platform != null and platform.call(&"is_ready")


func _has_any_login() -> bool:
	return is_logged_in() or has_epic_account()


func _is_same_connect_login(opts: EOS.Connect.LoginOptions) -> bool:
	if not is_logged_in() or opts == null or opts.credentials == null or _last_connect_login_opts == null or _last_connect_login_opts.credentials == null:
		return false
	return opts.credentials.type == _last_connect_login_opts.credentials.type


func _report_login(operation: String, result_code: EOS.Result, log_failure: bool = true) -> bool:
	if result_code != EOS.Result.Success:
		login_error.emit(result_code)
	return HUtil._report_result(self, operation, result_code, log_failure)


func _get_command_line_options() -> Dictionary:
	var options: Dictionary = {}
	for cli_arg: String in OS.get_cmdline_args():
		var arg: String = cli_arg.trim_prefix("--").trim_prefix("-")
		var kvp: PackedStringArray = arg.split("=")
		if len(kvp) > 1:
			options[kvp[0]] = kvp[1]
	return options

#endregion
