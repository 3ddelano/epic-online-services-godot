## Finds the logged in user that the [code]EOS.*[/code] Options fields and arguments such as [code]local_user_id[/code] default to
extends RefCounted


## Returns what [method EOS.get_local_product_user_id] returns.
static func product_user_id() -> String:
	var runtime: Node = _runtime()
	if runtime != null:
		return runtime.get(&"local_product_user_id")
	if not IEOS.platform_interface_get_interface_availability().get("Connect", false) or IEOS.connect_interface_get_logged_in_users_count() != 1:
		return ""
	return IEOS.connect_interface_get_logged_in_user_by_index(0)


## Returns what [method EOS.get_local_epic_account_id] returns.
static func epic_account_id() -> String:
	var runtime: Node = _runtime()
	if runtime != null:
		return runtime.get(&"local_epic_account_id")
	if not IEOS.platform_interface_get_interface_availability().get("Auth", false) or IEOS.auth_interface_get_logged_in_accounts_count() != 1:
		return ""
	return IEOS.auth_interface_get_logged_in_account_by_index(0)


static func _runtime() -> Node:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null(^"EOSGRuntime")
