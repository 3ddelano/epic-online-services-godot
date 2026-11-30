enum LoginCredentialType {
	None = -1,
	Password = 0,
	ExchangeCode = 1,
	PersistentAuth = 2,
	DeviceCode = 3,
	Developer = 4,
	RefreshToken = 5,
	AccountPortal = 6,
	ExternalAuth = 7
}

enum LoginFlags {
	None = 0,
	NoUserInterface = 1
}

class Credentials extends BaseClass:
	func _init():
		super._init("Credentials")

	var external_type: ExternalCredentialType = -1
	var id: String
	var token: String
	var type: LoginCredentialType = -1

class LoginOptions extends BaseClass:
	func _init():
		super._init("LoginOptions")

	var credentials: Credentials
	var login_flags: LoginFlags = LoginFlags.None
	var scope_flags: ScopeFlags = ScopeFlags.NoFlags

	var client_data = null

class CopyUserAuthTokenOptions extends BaseClass:
	func _init():
		super._init("CopyUserAuthTokenOptions")

class IdToken extends BaseClass:
	func _init():
		super._init("IdToken")

	var account_id: String
	var json_web_token: String

class VerifyIdTokenOptions extends BaseClass:
	func _init():
		super._init("VerifyIdTokenOptions")

	var id_token: IdToken

	var client_data = null

class Token extends BaseClass:
	func _init():
		super._init("Token")

	var access_token: String
	var account_id: String
	var app: String
	var auth_type: int
	var client_id: String
	var expires_at: String
	var expires_in: float
	var refresh_expires_at: String
	var refresh_expires_in: float
	var refresh_token: String

class VerifyUserAuthOptions extends BaseClass:
	func _init():
		super._init("VerifyUserAuthOptions")

	var auth_token: Token

	var client_data = null

class AuthInterface:
	static func login(options: LoginOptions) -> void:
		IEOS.auth_interface_login(options)

	static func copy_user_auth_token(options: CopyUserAuthTokenOptions, local_user_id: String = EOSGRuntime.local_epic_account_id) -> Dictionary:
		var func_result: Dictionary = IEOS.auth_interface_copy_user_auth_token(
			options, local_user_id
		)
		var token: Token = Token.new()
		if func_result.token:
			var token_dict = func_result.token
			token.access_token = token_dict.access_token
			token.account_id = token_dict.account_id
			token.app = token_dict.app
			token.auth_type = token_dict.auth_type
			token.client_id = token_dict.client_id
			token.expires_at = token_dict.expires_at
			token.expires_in = token_dict.expires_in
			token.refresh_expires_at = token_dict.refresh_expires_at
			token.refresh_expires_in = token_dict.refresh_expires_in
			token.refresh_token = token_dict.refresh_token

		return {result_code = func_result.result_code, token = token}

	static func verify_id_token(options: VerifyIdTokenOptions) -> void:
		IEOS.auth_interface_verify_id_token(options)

	static func verify_user_auth(options: VerifyUserAuthOptions) -> void:
		IEOS.auth_interface_verify_user_auth(options)
