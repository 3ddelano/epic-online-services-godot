class Credentials extends BaseClass:
	func _init():
		super._init("Credentials")

	var type: ExternalCredentialType = -1
	var token = null

class UserLoginInfo extends BaseClass:
	func _init():
		super._init("UserLoginInfo")

	var display_name: String
	var nsa_id_token: String

class LoginOptions extends BaseClass:
	func _init():
		super._init("LoginOptions")

	var credentials: Credentials
	var user_login_info: UserLoginInfo

	var client_data = null

class IdToken extends BaseClass:
	func _init():
		super._init("IdToken")

	var product_user_id: String
	var json_web_token: String

class VerifyIdTokenOptions extends BaseClass:
	func _init():
		super._init("VerifyIdTokenOptions")

	var id_token: IdToken

	var client_data = null

class ConnectInterface:
	static func login(options: LoginOptions) -> void:
		IEOS.connect_interface_login(options)

	static func verify_id_token(options: VerifyIdTokenOptions) -> void:
		IEOS.connect_interface_verify_id_token(options)
