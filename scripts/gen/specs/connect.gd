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

class CreateUserOptions extends BaseClass:
	func _init():
		super._init("CreateUserOptions")

	var continuance_token: EOSGContinuanceToken

	var client_data = null

class GetProductUserIdMappingOptions extends BaseClass:
	func _init():
		super._init("GetProductUserIdMappingOptions")

	var account_id_type: ExternalAccountType
	var local_user_id = EOSGRuntime.local_product_user_id
	var target_product_user_id = EOSGRuntime.local_product_user_id

class LinkAccountOptions extends BaseClass:
	func _init():
		super._init("LinkAccountOptions")

	var continuance_token: EOSGContinuanceToken
	var local_user_id = EOSGRuntime.local_product_user_id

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

	static func create_user(options: CreateUserOptions) -> void:
		IEOS.connect_interface_create_user(options)

	static func get_logged_in_user_by_index(index: int) -> String:
		return IEOS.connect_interface_get_logged_in_user_by_index(index)

	static func get_logged_in_users_count() -> int:
		return IEOS.connect_interface_get_logged_in_users_count()

	static func get_login_status(local_user_id: String = EOSGRuntime.local_product_user_id) -> LoginStatus:
		return IEOS.connect_interface_get_login_status(local_user_id)

	static func get_product_user_id_mapping(options: GetProductUserIdMappingOptions) -> Dictionary:
		return IEOS.connect_interface_get_product_user_id_mapping(options)

	static func link_account(options: LinkAccountOptions) -> void:
		IEOS.connect_interface_link_account(options)

	static func verify_id_token(options: VerifyIdTokenOptions) -> void:
		IEOS.connect_interface_verify_id_token(options)
