extends Node

signal state_changed

enum State { IDLE, HOSTING, JOINING, PAIRED, FAILED }

const BUCKET := "eosg-playground-pairing"
const CODE_KEY := "PAIR_CODE"
const NAME_KEY := "NAME"
const MISSION_KEY := "MISSION"
const EPIC_KEY := "EPIC_ID"

var state := State.IDLE
var code := ""
var error := ""
var lobby_id := ""
var _owner := false
var _original_slot := 0


func _ready() -> void:
	IEOS.lobby_interface_lobby_member_status_received.connect(_on_member_status)
	IEOS.lobby_interface_lobby_member_update_received.connect(_on_member_update)
	Playground.mission_opened.connect(func(_id): _publish_member())
	HAuth.logged_out.connect(func(): _reset(State.IDLE))


func is_paired() -> bool:
	return state == State.PAIRED


func host() -> void:
	if state in [State.HOSTING, State.PAIRED]:
		return
	_set_state(State.JOINING)
	code = "%06d" % randi_range(0, 999999)
	var opts := EOS.Lobby.CreateLobbyOptions.new()
	opts.bucket_id = BUCKET
	opts.max_lobby_members = 2
	opts.permission_level = EOS.Lobby.LobbyPermissionLevel.PublicAdvertised
	opts.presence_enabled = false
	opts.allow_invites = false
	opts.enable_rtc_room = false
	var ret: Dictionary = await Activity.track(EOS.Lobby.LobbyInterface.create_lobby(opts), "create_lobby", "pairing").completed
	if not EOS.is_success(ret.result_code):
		_fail("Could not open a pairing lobby: %s" % EOS.result_str(ret.result_code))
		return
	lobby_id = ret.lobby_id
	_owner = true
	var modification := _modification()
	if modification == null:
		_fail("Could not edit the pairing lobby.")
		return
	var code_opts := EOS.Lobby.LobbyModificationAddAttributeOptions.new()
	code_opts.key = CODE_KEY
	code_opts.value = code
	code_opts.value_type = EOS.AttributeType.String
	code_opts.visibility = EOS.Lobby.LobbyAttributeVisibility.Public
	modification.add_attribute(code_opts)
	_add_member_info(modification)
	var update := EOS.Lobby.UpdateLobbyOptions.new()
	update.lobby_modification = modification
	var up: Dictionary = await Activity.track(EOS.Lobby.LobbyInterface.update_lobby(update), "update_lobby", "pairing code").completed
	if not EOS.is_success(up.result_code):
		_fail("Could not publish the pairing code: %s" % EOS.result_str(up.result_code))
		return
	_set_state(State.HOSTING)


func join(entered_code: String) -> void:
	var wanted := entered_code.strip_edges().replace(" ", "")
	if wanted.length() != 6 or not wanted.is_valid_int():
		_fail("Enter the 6-digit code shown on the other device.")
		return
	_set_state(State.JOINING)
	var search_opts := EOS.Lobby.CreateLobbySearchOptions.new()
	search_opts.max_results = 1
	var search: EOSGLobbySearch = EOS.Lobby.LobbyInterface.create_lobby_search(search_opts).lobby_search
	for param in [[EOS.Lobby.SEARCH_BUCKET_ID, BUCKET], [CODE_KEY, wanted]]:
		var param_opts := EOS.Lobby.LobbySearchSetParameterOptions.new()
		param_opts.key = param[0]
		param_opts.value = param[1]
		param_opts.value_type = EOS.AttributeType.String
		param_opts.comparison_op = EOS.ComparisonOp.Equal
		search.set_parameter(param_opts)
	var find_opts := EOS.Lobby.LobbySearchFindOptions.new()
	find_opts.local_user_id = HAuth.product_user_id
	var found: Dictionary = await Activity.track(search.find(find_opts), "lobby_search_find", "pairing code").completed
	if search.get_search_result_count() == 0:
		_fail("No device is waiting with that code. Check the code, and that both devices use the same product." if EOS.is_success(found.result_code) or found.result_code == EOS.Result.NotFound else "Search failed: %s" % EOS.result_str(found.result_code))
		return
	var details: EOSGLobbyDetails = search.copy_search_result_by_index(EOS.Lobby.LobbySearchCopySearchResultByIndexOptions.new()).lobby_details
	var opts := EOS.Lobby.JoinLobbyOptions.new()
	opts.lobby_details = details
	opts.presence_enabled = false
	var ret: Dictionary = await Activity.track(EOS.Lobby.LobbyInterface.join_lobby(opts), "join_lobby", "pairing").completed
	if not EOS.is_success(ret.result_code):
		_fail("Could not join: %s" % EOS.result_str(ret.result_code))
		return
	lobby_id = ret.lobby_id
	code = wanted
	_owner = false
	_original_slot = PlayerLink.slot
	PlayerLink.set_slot(2)
	await _publish_member()
	_read_partner()
	_set_state(State.PAIRED)


func leave() -> void:
	var left_lobby_id := lobby_id
	var was_owner := _owner
	_reset(State.IDLE)
	if left_lobby_id == "":
		return
	if was_owner:
		var d := EOS.Lobby.DestroyLobbyOptions.new()
		d.lobby_id = left_lobby_id
		await Activity.track(EOS.Lobby.LobbyInterface.destroy_lobby(d), "destroy_lobby", "pairing").completed
	else:
		var l := EOS.Lobby.LeaveLobbyOptions.new()
		l.lobby_id = left_lobby_id
		await Activity.track(EOS.Lobby.LobbyInterface.leave_lobby(l), "leave_lobby", "pairing").completed


func _reset(new_state: State) -> void:
	lobby_id = ""
	code = ""
	_owner = false
	PlayerLink.clear_remote()
	if _original_slot > 0:
		PlayerLink.set_slot(_original_slot)
		_original_slot = 0
	_set_state(new_state)


func _publish_member() -> void:
	if lobby_id == "":
		return
	var modification := _modification()
	if modification == null:
		return
	_add_member_info(modification)
	var update := EOS.Lobby.UpdateLobbyOptions.new()
	update.lobby_modification = modification
	await EOS.Lobby.LobbyInterface.update_lobby(update).completed


func _add_member_info(modification: EOSGLobbyModification) -> void:
	for attr in [[NAME_KEY, HAuth.display_name], [MISSION_KEY, Playground.current_mission], [EPIC_KEY, HAuth.epic_account_id]]:
		var opts := EOS.Lobby.LobbyModificationAddMemberAttributeOptions.new()
		opts.key = attr[0]
		opts.value = attr[1]
		opts.value_type = EOS.AttributeType.String
		opts.visibility = EOS.Lobby.LobbyAttributeVisibility.Public
		modification.add_member_attribute(opts)


func _modification() -> EOSGLobbyModification:
	var opts := EOS.Lobby.UpdateLobbyModificationOptions.new()
	opts.lobby_id = lobby_id
	var ret := EOS.Lobby.LobbyInterface.update_lobby_modification(opts)
	if not EOS.is_success(ret.result_code):
		return null
	return ret.lobby_modification


func _details() -> EOSGLobbyDetails:
	var opts := EOS.Lobby.CopyLobbyDetailsHandleOptions.new()
	opts.lobby_id = lobby_id
	var ret := EOS.Lobby.LobbyInterface.copy_lobby_details_handle(opts)
	if not EOS.is_success(ret.result_code):
		return null
	return ret.lobby_details


func _read_partner() -> void:
	var details := _details()
	if details == null:
		return
	var member_opts := EOS.Lobby.LobbyDetailsGetMemberByIndexOptions.new()
	var attr_opts := EOS.Lobby.LobbyDetailsCopyMemberAttributeByKeyOptions.new()
	for i in details.get_member_count():
		member_opts.member_index = i
		var member := details.get_member_by_index(member_opts)
		if member == HAuth.product_user_id:
			continue
		var info := {product_user_id = member}
		attr_opts.target_user_id = member
		for pair in [[NAME_KEY, "name"], [MISSION_KEY, "mission"], [EPIC_KEY, "epic_account_id"]]:
			attr_opts.attr_key = pair[0]
			var attr := details.copy_member_attribute_by_key(attr_opts)
			if EOS.is_success(attr.result_code):
				info[pair[1]] = str(attr.attribute.data.value)
		PlayerLink.set_remote(2 if _owner else 1, info)
		return
	PlayerLink.clear_remote()


func _on_member_status(data: Dictionary) -> void:
	if data.lobby_id != lobby_id or lobby_id == "":
		return
	match data.current_status:
		EOS.Lobby.LobbyMemberStatus.Joined:
			_read_partner()
			_set_state(State.PAIRED)
		EOS.Lobby.LobbyMemberStatus.Left, EOS.Lobby.LobbyMemberStatus.Disconnected, EOS.Lobby.LobbyMemberStatus.Kicked:
			if data.target_user_id == HAuth.product_user_id:
				_reset(State.IDLE)
			elif _owner:
				PlayerLink.clear_remote()
				_set_state(State.HOSTING)
			else:
				leave()
		EOS.Lobby.LobbyMemberStatus.Closed:
			_reset(State.IDLE)


func _on_member_update(data: Dictionary) -> void:
	if data.lobby_id == lobby_id and lobby_id != "" and data.target_user_id != HAuth.product_user_id:
		_read_partner()


func _fail(message: String) -> void:
	error = message
	if lobby_id == "":
		_set_state(State.FAILED)
	else:
		leave()
		_set_state(State.FAILED)


func _set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit()
