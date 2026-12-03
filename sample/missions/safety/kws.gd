extends Mission

var _dob: LineEdit
var _parent_email: LineEdit
var _keys: LineEdit
var _table: DataTable


func lead() -> String:
	return "Kids Web Services (KWS) handles age gates and parental consent. Your game learns the age of consent where the player lives, registers the player's age, and then asks which features (chat, voice, purchases) a parent has allowed."


func how_it_works() -> String:
	return "[b]query_age_gate[/b] returns the player's country and its age of consent. If the player is younger, [b]create_user[/b] registers them with their date of birth and a parent's email; KWS emails the parent, who approves or rejects each permission.\n\nPermissions are keys you define for your product in the KWS settings of the Developer Portal. [b]query_permissions[/b] loads their status (Granted, Rejected or Pending), and [b]request_permissions[/b] asks the parent for more. Changes arrive later through the [code]permissions_update_received[/code] notification.\n\nKWS has to be enabled and configured for your product in the Developer Portal first; until then these calls fail."


func docs() -> Array:
	return [
		["EOS_KWS_QueryAgeGate", "https://dev.epicgames.com/docs/api-ref/functions/eos-kws-query-age-gate"],
		["EOS_KWS_CreateUser", "https://dev.epicgames.com/docs/api-ref/functions/eos-kws-create-user"],
		["EOS_KWS_QueryPermissions", "https://dev.epicgames.com/docs/api-ref/functions/eos-kws-query-permissions"],
	]


func build() -> void:
	var gate := add_step("age_gate", "Check the age gate", "Find the age of consent for the player's country.")
	gate.add_action("Query age gate", _query_age_gate, true)
	var user := add_step("create_user", "Register the player's age", "A young player gives a date of birth and a parent's email.")
	_dob = text_input("YYYY-MM-DD", "2014-06-01")
	_parent_email = text_input("parent@example.com", "parent@example.com")
	user.add_body(row([field("Date of birth", _dob), field("Parent's email", _parent_email)]))
	user.add_action("Create KWS user", _create_user, true)
	var perms := add_step("permissions", "Read the permissions", "See which features the parent has allowed.")
	_table = table(["Permission", "Status"], "No permissions loaded yet.")
	perms.add_body(_table)
	perms.add_action("Query permissions", _query_permissions, true)
	perms.repeatable = true
	var request := add_step("request", "Ask for more", "Request permission keys from the parent, separated by commas.")
	_keys = text_input("chat, voice", "chat")
	request.add_body(field("Permission keys", _keys))
	request.add_action("Request", _request_permissions, true)
	request.repeatable = true


func _explain(ret: Dictionary) -> String:
	return "Failed: %s. KWS must be enabled and configured for this product in the Developer Portal." % result_text(ret)


func _query_age_gate() -> void:
	waiting("age_gate", "Asking KWS…")
	#region age_gate
	var ret: Dictionary = await track(EOS.KWS.KWSInterface.query_age_gate(), "query_age_gate").completed
	#endregion
	if ok(ret):
		done("age_gate", "Age of consent in %s is %d." % [ret.country_code, ret.age_of_consent])
	else:
		failed("age_gate", _explain(ret))


func _create_user() -> void:
	waiting("create_user", "Registering the player with KWS…")
	#region create_user
	var opts := EOS.KWS.CreateUserOptions.new()
	opts.date_of_birth = _dob.text.strip_edges()
	opts.parent_email = _parent_email.text.strip_edges()
	var ret: Dictionary = await track(EOS.KWS.KWSInterface.create_user(opts), "create_user").completed
	#endregion
	if ok(ret):
		done("create_user", "Registered. KWS treats this player as %s." % ("a minor" if ret.get("is_minor", false) else "an adult"))
	else:
		failed("create_user", _explain(ret))


func _query_permissions() -> void:
	waiting("permissions", "Loading permissions…")
	#region permissions
	var ret: Dictionary = await track(EOS.KWS.KWSInterface.query_permissions(EOS.KWS.QueryPermissionsOptions.new()), "query_permissions").completed
	var permissions: Array[Dictionary] = []
	if EOS.is_success(ret):
		for i in EOS.KWS.KWSInterface.get_permissions_count(EOS.KWS.GetPermissionsCountOptions.new()):
			var copy_opts := EOS.KWS.CopyPermissionByIndexOptions.new()
			copy_opts.index = i
			var copy_ret := EOS.KWS.KWSInterface.copy_permission_by_index(copy_opts)
			if EOS.is_success(copy_ret):
				permissions.append(copy_ret.permission)
	#endregion
	if not ok(ret):
		failed("permissions", _explain(ret))
		return
	_table.clear()
	for p in permissions:
		_table.add_row([p.name, EOS.KWS.KWSPermissionStatus.find_key(p.status)])
	done("permissions", "%d permission%s for this player." % [permissions.size(), "" if permissions.size() == 1 else "s"])


func _request_permissions() -> void:
	var keys := []
	for key in _keys.text.split(",", false):
		if key.strip_edges() != "":
			keys.append(key.strip_edges())
	if keys.is_empty():
		failed("request", "Enter at least one permission key.")
		return
	waiting("request", "Asking the parent…")
	#region request
	var opts := EOS.KWS.RequestPermissionsOptions.new()
	opts.permission_keys = keys
	var ret: Dictionary = await track(EOS.KWS.KWSInterface.request_permissions(opts), "request_permissions").completed
	#endregion
	if ok(ret):
		done("request", "Requested %s. The parent gets an email; the status changes when they answer." % ", ".join(keys))
		_query_permissions()
	else:
		failed("request", _explain(ret))
