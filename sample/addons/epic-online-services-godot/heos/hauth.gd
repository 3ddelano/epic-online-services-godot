extends Node

#region Signals

## Emitted when the user logs in to Epic Game Services. If the [auto_connect_account] option is false, this will also be emitted when the user logs in to Epic Account Services
signal logged_in

## Emitted when the user logs out of Epic Game Services
signal logged_out

## Emitted when an error occurs while loggin in
signal login_error(result_code: EOS.Result)

## Related to Epic Account Services
signal logged_in_auth

## Related to Epic Account Services
signal logged_out_auth

## Related to Epic Account Services
signal login_auth_error(result_code: EOS.Result)

## Related to Epic Game Services
signal logged_in_connect

## Related to Epic Game Services
signal logged_out_connect

## Related to Epic Game Services
signal login_connect_error(result_code: EOS.Result)

## Emitted when the Epic Game Services login is about to expire and HAuth cannot refresh it itself.
## This happens when the user logged in with [method login_game_services_async] using external credentials (Steam, OpenID, Apple, ...).
## Get fresh credentials from the identity provider and call [method login_game_services_async] again to keep the session.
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

## Emitted when the display name is changed. Get the display name using HAuth.display_name.
## When user logs in, this event will be emitted when we receive the user's display name.
## When user logs out, this event will be emitted as display name will be empty string.
signal display_name_changed

## Emitted when the external account info is changed.
## When user logs in, this event will be emitted when we receive the user's external account info.
## When user logs out, this event will be emitted as external account info will be empty.
signal external_account_info_changed

#endregion


#region Public vars

## The epic account id of the logged in user (Used for Epic Account Services)
var epic_account_id: String = ""

## The product user id of the logged in user (Used for Epic Game Services)
var product_user_id: String = ""

## The display name of the logged in user
var display_name: String


## Whether to automatically fetch the external account linked with Epic Game Services (default true)
var auto_fetch_external_account: bool = true

## The external account linked with Epic Game Services
## See [method get_external_account_by_type_async] for return type
var external_account_info: Dictionary = {}


## Whether to automatically link an epic account for external identity provider (default true)
var auto_link_account: bool = true

## Whether to automatically login to Epic Game Services after logging in to Epic Account Services (default true)
var auto_connect_account: bool = true

## Default scope flags used when logging in with Epic Account Services[br]
## Flags from [enum EOS.Auth.ScopeFlags]
var auth_login_scope_flags: int = EOS.Auth.ScopeFlags.BasicProfile | EOS.Auth.ScopeFlags.Presence | EOS.Auth.ScopeFlags.FriendsList

## Default login flags used when logging in with Epic Account Services.[br]
## Flags from [enum EOS.Auth.LoginFlags]
var auth_login_flags: int = EOS.Auth.LoginFlags.None

#endregion


#region Private vars 

var _log = HLog.logger("HAuth")
var _last_connect_login_opts: EOS.Connect.LoginOptions
#endregion


#region Built-in methods

func _ready() -> void:
	IEOS.connect_interface_auth_expiration.connect(_on_connect_interface_auth_expiration)

#endregion


#region Public methods


## Login using the Epic Dev Auth tool
func login_devtool_async(server_url: String, credential_name: String) -> bool:
	_log.debug("Logging in using Epic Dev Auth tool...")
	var opts = EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.Developer
	opts.credentials.id = server_url
	opts.credentials.token = credential_name
	opts.scope_flags = auth_login_scope_flags
	opts.login_flags = auth_login_flags

	return await login_async(opts)


## Login using Epic Account Portal
func login_account_portal_async() -> bool:
	_log.debug("Logging in using Epic Account Portal...")
	var opts = EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.AccountPortal
	opts.scope_flags = auth_login_scope_flags
	opts.login_flags = auth_login_flags

	return await login_async(opts)


## Login using credentials provided by the Epic Games Launcher[br]
## To test this locally provide the cli argument -AUTH_PASSWORD=<exchange_code> when running your game like [code]godot4 . -AUTH_PASSWORD=1234[/code][br]
## You can generate an exchange code by using the DevAuthTool and accessing the following link on a browser: [code]http://localhost:<PORT>/<credential_name>/exchange_code[/code]
func login_launcher_async() -> bool:
	_log.debug("Logging in using Epic Games Launcher...")
	var cli_opts = _get_command_line_options()
	var auth_password = cli_opts.get("AUTH_PASSWORD", "")

	if "" == auth_password:
		_log.error("Missing -AUTH_PASSWORD=<exchange_code> cli argument. Please see usage docs.")
		return false

	var opts = EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.ExchangeCode
	opts.credentials.token = auth_password
	opts.scope_flags = auth_login_scope_flags
	opts.login_flags = auth_login_flags

	return await login_async(opts)


## Login using EOS Auth by either using an Identity provider or Epic games Account.
## Allows you to use Epic Account Services: Friends, Presence, Social Overlay, ECom, etc.
## This is the recommended way of logging in as you get many additional features compared to [login_game_services_async]
func login_async(opts: EOS.Auth.LoginOptions) -> bool:
	_log.debug("Logging into Epic Account Services (AuthInterface)...")
	EOS.Auth.AuthInterface.login(HRequest.tag(opts))

	var auth_login_ret: Dictionary = await HRequest.wait_async(IEOS.auth_interface_login_callback, opts, _on_auth_login_pending)
	var auth_res: EOS.Result = auth_login_ret.result_code
	
	if auth_res == EOS.Result.AuthMFARequired:
		_log.error("Auth requires MFA - This is not supported by the EOS SDK. Please use an account without MFA or use an alternative login method")
		_emit_login_auth_error(auth_res)
		return false
	
	if auth_res == EOS.Result.InvalidUser:
		if not auth_login_ret.continuance_token:
			_log.error("Auth login failed - Continuance token is invalid")
			_emit_login_auth_error(EOS.Result.InvalidState)
			return false
		
		if not auto_link_account:
			_log.error("Auth login failed - External account not connected")
			_emit_login_auth_error(EOS.Result.InvalidUser)
			return false
		
		_log.debug("External account not found. Proceeding to connect account...")
		var continue_success = await _continue_login_async(auth_login_ret.continuance_token)
		if not continue_success:
			return false
	
	elif not EOS.is_success(auth_res):
		_log.error("Failed to login with EOS Auth: result_code=%s" % EOS.result_str(auth_res))
		_emit_login_auth_error(auth_res)
		return false
	
	if auth_login_ret.selected_account_id:
		epic_account_id = auth_login_ret.selected_account_id
	
	if epic_account_id:
		_log.info("Logged into Epic Account Services with Epic Account ID: %s" % epic_account_id)

	logged_in_auth.emit()

	if not auto_connect_account:
		logged_in.emit()
		return true

	return await _connect_account_async()


## Logout from EOS Auth and or EOS Connect
func logout_async() -> EOS.Result:
	_log.verbose("Logging out from EOS...")
	var ret: EOS.Result = EOS.Result.InvalidAuth
	var _logged_out = false

	if product_user_id:
		_log.debug("Logging out from EOS Connect")
		var logout_connect_opts = EOS.Connect.LogoutOptions.new()
		EOS.Connect.ConnectInterface.logout(HRequest.tag(logout_connect_opts))
		var logout_connect_ret = await HRequest.wait_async(IEOS.connect_interface_logout_callback, logout_connect_opts)
		ret = logout_connect_ret.result_code

		if not EOS.is_success(ret):
			_log.error("Failed to logout of EOS Connect. result_code=%s" % EOS.result_str(ret))
			return ret
		else:
			_log.debug("Logged out from EOS connect: product_user_id=%s" % product_user_id)
			product_user_id = ""
			_last_connect_login_opts = null
			_logged_out = true
			logged_out_connect.emit()


	if epic_account_id:
		_log.debug("Logging out from EOS Auth")
		var logout_auth_opts = EOS.Auth.LogoutOptions.new()
		EOS.Auth.AuthInterface.logout(HRequest.tag(logout_auth_opts))
		var logout_auth_ret = await HRequest.wait_async(IEOS.auth_interface_logout_callback, logout_auth_opts)
		ret = logout_auth_ret.result_code
	
		if not EOS.is_success(ret):
			_log.error("Failed to logout of EOS Auth. result_code=%s" % EOS.result_str(ret))
		else:
			_log.debug("Logged out from EOS Auth: epic_account_id=%s" % epic_account_id)
			epic_account_id = ""
			_logged_out = true
			logged_out_auth.emit()


	if _logged_out:
		display_name = ""
		external_account_info = {}
		display_name_changed.emit()
		external_account_info_changed.emit()
		logged_out.emit()

	return ret
	

## Login with EOS Connect by using external credentials
func login_game_services_async(opts: EOS.Connect.LoginOptions) -> bool:
	_log.debug("Logging into Epic Game Services (ConnectInterface)...")
	_last_connect_login_opts = opts
	EOS.Connect.ConnectInterface.login(HRequest.tag(opts))

	var login_ret: Dictionary = await HRequest.wait_async(IEOS.connect_interface_login_callback, opts)
	var login_res: EOS.Result = login_ret.result_code
	
	if login_res == EOS.Result.InvalidUser:
		_log.debug("Epic Game Services user not found. Proceeding to create user...")
		var create_success: bool = await _create_user_async(login_ret.continuance_token)
		if not create_success:
			return false
	
	elif not EOS.is_success(login_ret):
		_log.error("Failed to login to Epic Game Services: result_code=%s" % EOS.result_str(login_res))
		_emit_login_connect_error(login_res)
		return false

	if login_ret.local_user_id:
		product_user_id = login_ret.local_user_id
	
	if product_user_id:
		_log.info("Logged into Epic Games Services with Product User ID: %s" % product_user_id)
		if auto_fetch_external_account and EOS.ExternalCredentialType.DeviceidAccessToken != opts.credentials.type:
			get_product_user_info_async()

	logged_in_connect.emit()
	logged_in.emit()
	return true


## Login automatically if an Epic refresh token is stored by a previous login with Epic Account Portal
func login_persistent_auth_async() -> bool:
	_log.debug("Logging in with persistent auth...")
	var opts = EOS.Auth.LoginOptions.new()
	opts.credentials = EOS.Auth.Credentials.new()
	opts.credentials.type = EOS.Auth.LoginCredentialType.PersistentAuth
	opts.scope_flags = auth_login_scope_flags
	opts.login_flags = auth_login_flags

	return await login_async(opts)


## Delete the internally stored Epic refresh token
func delete_persistent_auth_async(refresh_token: String = "") -> bool:
	_log.debug("Deleting persistent auth...")
	var opts = EOS.Auth.DeletePersistentAuthOptions.new()
	opts.refresh_token = refresh_token
	EOS.Auth.AuthInterface.delete_persistent_auth(HRequest.tag(opts))

	var ret = await HRequest.wait_async(IEOS.auth_interface_delete_persistent_auth_callback, opts)
	if not EOS.is_success(ret):
		_log.error("Failed to delete persistent auth: result_code=%s" % EOS.result_str(ret))
		return false
	
	return true


## Login to Epic Game Services without any credentials.
## You must provide a user display name.[br]
## The same Product User ID is used on every login from this device, until the device id is deleted with [method delete_device_id_async].
func login_anonymous_async(p_user_display_name: String) -> bool:
	var user_display_name: String = p_user_display_name.strip_edges()
	if not user_display_name:
		_log.error("User display name is empty")
		return false
	_log.debug("Logging in anonymously...")

	var opts = EOS.Connect.CreateDeviceIdOptions.new()
	opts.device_model = " ".join(PackedStringArray([OS.get_name(), OS.get_model_name()]))
	EOS.Connect.ConnectInterface.create_device_id(HRequest.tag(opts))

	var create_ret: Dictionary = await HRequest.wait_async(IEOS.connect_interface_create_device_id_callback, opts)
	if create_ret.result_code == EOS.Result.DuplicateNotAllowed:
		_log.debug("Device id already exists. Using existing device id")
	elif not EOS.is_success(create_ret):
		_log.error("Failed to create device id: result_code=%s" % EOS.result_str(create_ret))
		return false
	
	var login_opts = EOS.Connect.LoginOptions.new()
	login_opts.credentials = EOS.Connect.Credentials.new()
	login_opts.credentials.type = EOS.ExternalCredentialType.DeviceidAccessToken
	login_opts.credentials.token = null
	login_opts.user_login_info = EOS.Connect.UserLoginInfo.new()
	login_opts.user_login_info.display_name = user_display_name
	display_name = user_display_name
	display_name_changed.emit()
	
	return await login_game_services_async(login_opts)


## Delete the device id stored on this device.
## The next [method login_anonymous_async] will create a new device id and a new Product User ID.
func delete_device_id_async() -> bool:
	_log.debug("Deleting device id...")
	var opts = EOS.Connect.DeleteDeviceIdOptions.new()
	EOS.Connect.ConnectInterface.delete_device_id(HRequest.tag(opts))

	var ret: Dictionary = await HRequest.wait_async(IEOS.connect_interface_delete_device_id_callback, opts)
	if not EOS.is_success(ret):
		_log.error("Failed to delete device id: result_code=%s" % EOS.result_str(ret))
		return false

	return true


## Get the user info from epic account id.[br]
## Returns a [Dictionary] with the following keys or empty dictionary if error occurred:[codeblock]
## user_id: String
## country: String
## display_name: String
## display_name_sanitized: String
## preferred_language: String
## nickname: String
## [/codeblock]
func get_user_info_async(p_epic_account_id: String = epic_account_id) -> Dictionary:
	_log.verbose("Querying user info: epic_account_id=%s" % p_epic_account_id)
	var query_opts = EOS.UserInfo.QueryUserInfoOptions.new()
	query_opts.local_user_id = epic_account_id
	query_opts.target_user_id = p_epic_account_id
	EOS.UserInfo.UserInfoInterface.query_user_info(HRequest.tag(query_opts))

	var ret: Dictionary = await HRequest.wait_async(IEOS.user_info_interface_query_user_info_callback, query_opts)
	if not EOS.is_success(ret):
		_log.error("Failed to query user info: result_code=%s" % EOS.result_str(ret))
		return {}
	
	var copy_opts = EOS.UserInfo.CopyUserInfoOptions.new()
	copy_opts.local_user_id = epic_account_id
	copy_opts.target_user_id = p_epic_account_id
	var copy_ret = EOS.UserInfo.UserInfoInterface.copy_user_info(copy_opts)
	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy user info: result_code=%s" % EOS.result_str(copy_ret))
		return {}

	return copy_ret.user_info


## Get the external user account linked with Epic Game Services[br]
## Returns a [Dictionary] with the following keys or empty dictionary if error occurred:
## [codeblock]
## product_user_id: String - the product user ID of the external account
## display_name: String - external account display name or empty string
## account_id: String - external account id
## account_id_type: EOS.ExternalAccountType - type of external account
## last_login_time: int - unix timestamp when the user last logged in or -1
## [/codeblock]
func get_external_account_by_type_async(p_external_account_type: EOS.ExternalAccountType, p_product_user_id: String = product_user_id) -> Dictionary:
	_log.debug("Getting external account by type: external_account_type=%s product_user_id=%s" % [p_external_account_type, p_product_user_id])

	var opts = EOS.Connect.QueryProductUserIdMappingsOptions.new()
	opts.product_user_ids = [p_product_user_id]
	EOS.Connect.ConnectInterface.query_product_user_id_mappings(HRequest.tag(opts))
	var ret = await HRequest.wait_async(IEOS.connect_interface_query_product_user_id_mappings_callback, opts)
	if not EOS.is_success(ret):
		_log.error("Failed to query product user id mappings: result_code=%s" % EOS.result_str(ret))
		return {}

	var copy_opts = EOS.Connect.CopyProductUserExternalAccountByAccountTypeOptions.new()
	copy_opts.account_id_type = p_external_account_type
	copy_opts.target_user_id = p_product_user_id
	var copy_ret = EOS.Connect.ConnectInterface.copy_product_user_external_account_by_account_type(copy_opts)
	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy external account: result_code=%s" % EOS.result_str(copy_ret))
		return {}
	
	_log.debug("Got external account info: product_user_id=%s" % p_product_user_id)
	
	var acc_info = copy_ret.external_account_info
	if not acc_info:
		acc_info = {}
		_log.error("Failed to get external account info")
	
	return acc_info


## Get all external accounts linked with Epic Games Services[br]
## Returns a [Dictionary] with same keys as [method get_external_account_by_type_async][br]
func get_external_accounts_async(p_product_user_id: String = product_user_id) -> Array:
	_log.debug("Getting all external accounts: product_user_id=%s" % p_product_user_id)

	var opts = EOS.Connect.QueryProductUserIdMappingsOptions.new()
	opts.product_user_ids = [p_product_user_id]
	EOS.Connect.ConnectInterface.query_product_user_id_mappings(HRequest.tag(opts))
	var ret = await HRequest.wait_async(IEOS.connect_interface_query_product_user_id_mappings_callback, opts)
	if not EOS.is_success(ret):
		_log.error("Failed to query product user id mappings: result_code=%s" % EOS.result_str(ret))
		return []


	var count_opts = EOS.Connect.GetProductUserExternalAccountCountOptions.new()
	count_opts.target_user_id = p_product_user_id
	var count = EOS.Connect.ConnectInterface.get_product_user_external_account_count(count_opts)

	var ext_accs = []
	for i: int in range(count):
		var copy_opts = EOS.Connect.CopyProductUserExternalAccountByIndexOptions.new()
		copy_opts.target_user_id = p_product_user_id
		copy_opts.external_account_info_index = i

		var copy_ret = EOS.Connect.ConnectInterface.copy_product_user_external_account_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy external account: result_code=%s, index=%s" % [EOS.result_str(copy_ret), i])
			continue
		if copy_ret.external_account_info:
			ext_accs.append(copy_ret.external_account_info)

	return ext_accs


## Get the external account linked with Epic Game Services that the user most recently logged in with.[br]
## Returns a [Dictionary] with same keys as [method get_external_account_by_type_async]
func get_product_user_info_async(p_product_user_id: String = product_user_id):
	_log.debug("Getting product user info: product_user_id=%s" % p_product_user_id)

	var opts = EOS.Connect.QueryProductUserIdMappingsOptions.new()
	opts.product_user_ids = [p_product_user_id]
	EOS.Connect.ConnectInterface.query_product_user_id_mappings(HRequest.tag(opts))
	var ret = await HRequest.wait_async(IEOS.connect_interface_query_product_user_id_mappings_callback, opts)
	if not EOS.is_success(ret):
		_log.error("Failed to query product user id mappings: result_code=%s" % EOS.result_str(ret))
		return {}

	var copy_opts = EOS.Connect.CopyProductUserInfoOptions.new()
	copy_opts.target_user_id = p_product_user_id
	var copy_ret = EOS.Connect.ConnectInterface.copy_product_user_info(copy_opts)
	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy product user info: result_code=%s" % EOS.result_str(copy_ret))
		return {}
	
	_log.debug("Got product user info: product_user_id=%s" % p_product_user_id)

	var ext_acc = copy_ret.external_account_info
	if not ext_acc:
		_log.error("Failed to get external account info")
	if ext_acc and ext_acc.product_user_id == product_user_id:
		external_account_info = ext_acc
		external_account_info_changed.emit()

		if ext_acc.display_name:
			display_name = ext_acc.display_name
			display_name_changed.emit()

	return ext_acc

#endregion


#region Private methods

func _on_connect_interface_auth_expiration(data: Dictionary):
	_log.debug("Connect Auth Expiring...")
	if not _last_connect_login_opts or not _last_connect_login_opts.credentials:
		return

	var credential_type = _last_connect_login_opts.credentials.type
	if credential_type == EOS.ExternalCredentialType.Epic:
		_connect_account_async()
	elif credential_type == EOS.ExternalCredentialType.DeviceidAccessToken:
		login_game_services_async(_last_connect_login_opts)
	else:
		connect_auth_expiring.emit()


func _on_auth_login_pending(ret: Dictionary) -> void:
	_log.debug("Login pending: result_code=%s" % EOS.result_str(ret.result_code))
	if ret.get("pin_grant_info"):
		pin_grant_requested.emit(ret.pin_grant_info)


func _connect_account_async() -> bool:
	_log.debug("Connecting account to Epic Game Services...")

	var auth_token_ret = EOS.Auth.AuthInterface.copy_user_auth_token(EOS.Auth.CopyUserAuthTokenOptions.new(), epic_account_id)
	if not EOS.is_success(auth_token_ret):
		_log.error("Failed to get user auth token: result_code=%s" % EOS.result_str(auth_token_ret))
		_emit_login_auth_error(auth_token_ret.result_code)
		return false

	var token = auth_token_ret.token

	var login_options = EOS.Connect.LoginOptions.new()
	login_options.credentials = EOS.Connect.Credentials.new()
	login_options.credentials.type = EOS.ExternalCredentialType.Epic
	login_options.credentials.token = token.access_token

	return await login_game_services_async(login_options)


func _continue_login_async(continuance_token: EOSGContinuanceToken) -> bool:
	_log.debug("Continuing login...")
	var link_opts = EOS.Auth.LinkAccountOptions.new()
	link_opts.continuance_token = continuance_token
	EOS.Auth.AuthInterface.link_account(HRequest.tag(link_opts))

	var link_ret: Dictionary = await HRequest.wait_async(IEOS.auth_interface_link_account_callback, link_opts, _on_auth_login_pending)
	if not EOS.is_success(link_ret):
		_log.error("Failed to link account: result_code=%s" % EOS.result_str(link_ret))
		_emit_login_auth_error(link_ret.result_code)
		return false
	
	if link_ret.selected_account_id:
		epic_account_id = link_ret.selected_account_id

	return true
	

func _create_user_async(continuance_token: EOSGContinuanceToken) -> bool:
	_log.debug("Creating user...")
	var create_opts = EOS.Connect.CreateUserOptions.new()
	create_opts.continuance_token = continuance_token
	EOS.Connect.ConnectInterface.create_user(HRequest.tag(create_opts))

	var create_ret: Dictionary = await HRequest.wait_async(IEOS.connect_interface_create_user_callback, create_opts)

	if not EOS.is_success(create_ret):
		_log.error("Failed to create user: result_code=%s" % EOS.result_str(create_ret))
		_emit_login_connect_error(create_ret.result_code)
		return false
	
	if create_ret.local_user_id:
		product_user_id = create_ret.local_user_id
	
	return true


func _emit_login_auth_error(result_code: EOS.Result):
	login_auth_error.emit(result_code)
	login_error.emit(result_code)


func _emit_login_connect_error(result_code: EOS.Result):
	login_connect_error.emit(result_code)
	login_error.emit(result_code)


func _get_command_line_options():
	var options = {}
	var args = OS.get_cmdline_args()
	for arg in args:
		arg = arg.trim_prefix("--").trim_prefix("-")
		var kvp = arg.split("=")
		if len(kvp) > 1:
			options[kvp[0]] = kvp[1]
	return options

#endregion
