class_name SessionsView
extends VBoxContainer


#region Constants
const BUCKET_ID = "eosg-sample:sessions"
const MAX_PLAYERS = 4
const PrimaryButtonScene = preload("res://scenes/UI/PrimaryButton.tscn")
#endregion


#region Private vars
var _busy := false
var _active_session_name := ""
var _search: EOSGSessionSearch
var _search_results: Array[EOSGSessionDetails] = []
#endregion


#region Onready vars
@onready var session_name_line_edit = %SessionNameLineEdit
@onready var create_btn = %CreateBtn
@onready var destroy_btn = %DestroyBtn
@onready var active_session_label = %ActiveSessionLabel
@onready var search_btn = %SearchBtn
@onready var search_status_label = %SearchStatusLabel
@onready var results_vb = %ResultsVB
@onready var result_label = %ResultLabel
#endregion


#region Built-in methods
func _ready() -> void:
	HAuth.logged_out.connect(_on_logged_out)

	session_name_line_edit.text_changed.connect(_on_session_name_text_changed)
	create_btn.pressed.connect(_on_create_btn_pressed)
	destroy_btn.pressed.connect(_on_destroy_btn_pressed)
	search_btn.pressed.connect(_on_search_btn_pressed)

	_show_active_session()
	_show_search_results()
#endregion


#region Private methods
func _on_logged_out():
	_active_session_name = ""
	_search = null
	_search_results = []
	search_status_label.text = ""
	result_label.text = ""
	_show_active_session()
	_show_search_results()


func _on_session_name_text_changed(_new_text: String):
	_update_buttons()


func _session_name() -> String:
	return session_name_line_edit.text.strip_edges()


func _set_busy(busy: bool):
	_busy = busy
	_update_buttons()


func _update_buttons():
	var in_session = _active_session_name != ""
	session_name_line_edit.editable = not in_session
	create_btn.disabled = _busy or in_session or _session_name() == ""
	destroy_btn.disabled = _busy or not in_session
	search_btn.disabled = _busy
	for row in results_vb.get_children():
		var join_btn = row.get_node_or_null("JoinBtn")
		if join_btn:
			join_btn.disabled = _busy or in_session


func _on_create_btn_pressed():
	var session_name = _session_name()
	_set_busy(true)
	result_label.text = "Creating %s..." % session_name

	var create_opts = EOS.Sessions.CreateSessionModificationOptions.new()
	create_opts.session_name = session_name
	create_opts.bucket_id = BUCKET_ID
	create_opts.max_players = MAX_PLAYERS
	var create_ret = EOS.Sessions.SessionsInterface.create_session_modification(create_opts)
	if not EOS.is_success(create_ret):
		_set_busy(false)
		result_label.text = "Create session modification: " + EOS.result_str(create_ret)
		return

	var session_mod: EOSGSessionModification = create_ret.session_modification
	session_mod.set_permission_level(EOS.Sessions.OnlineSessionPermissionLevel.PublicAdvertised)
	session_mod.set_join_in_progress_allowed(true)
	session_mod.add_attribute(EOS.Sessions.SEARCH_BUCKET_ID, BUCKET_ID, EOS.Sessions.SessionAttributeAdvertisementType.Advertise)

	var update_opts = EOS.Sessions.UpdateSessionOptions.new()
	update_opts.session_modification = session_mod
	EOS.Sessions.SessionsInterface.update_session(update_opts)
	var ret: Dictionary = await IEOS.sessions_interface_update_session_callback
	if EOS.is_success(ret):
		_active_session_name = session_name
	_set_busy(false)
	result_label.text = "Create %s: %s" % [session_name, EOS.result_str(ret)]
	_show_active_session()


func _on_destroy_btn_pressed():
	var session_name = _active_session_name
	_set_busy(true)
	result_label.text = "Destroying %s..." % session_name

	var opts = EOS.Sessions.DestroySessionOptions.new()
	opts.session_name = session_name
	EOS.Sessions.SessionsInterface.destroy_session(opts)
	var ret: Dictionary = await IEOS.sessions_interface_destroy_session_callback
	if EOS.is_success(ret):
		_active_session_name = ""
	_set_busy(false)
	result_label.text = "Destroy %s: %s" % [session_name, EOS.result_str(ret)]
	_show_active_session()


func _on_search_btn_pressed():
	_set_busy(true)
	search_status_label.text = "Searching..."
	_search_results = []
	_show_search_results()

	var create_opts = EOS.Sessions.CreateSessionSearchOptions.new()
	var create_ret = EOS.Sessions.SessionsInterface.create_session_search(create_opts)
	if not EOS.is_success(create_ret):
		_set_busy(false)
		search_status_label.text = "Create session search: " + EOS.result_str(create_ret)
		return

	_search = create_ret.session_search
	_search.set_parameter(EOS.Sessions.SEARCH_BUCKET_ID, BUCKET_ID, EOS.ComparisonOp.Equal)
	_search.find(HAuth.product_user_id)
	var ret: Dictionary = await IEOS.session_search_find_callback
	while not (is_same(ret.session_search, _search) and EOS.is_operation_complete(ret)):
		ret = await IEOS.session_search_find_callback
	_set_busy(false)
	if not EOS.is_success(ret):
		search_status_label.text = "Search: " + EOS.result_str(ret)
		return

	for i in _search.get_search_result_count():
		var copy_ret = _search.copy_search_result_by_index(i)
		if EOS.is_success(copy_ret):
			_search_results.append(copy_ret.session_details)
	search_status_label.text = "Search: Success, %d session(s)" % _search_results.size()
	_show_search_results()


func _on_join_btn_pressed(session_details: EOSGSessionDetails):
	var session_name = _session_name()
	_set_busy(true)
	result_label.text = "Joining..."

	var opts = EOS.Sessions.JoinSessionOptions.new()
	opts.session_name = session_name
	opts.session_details = session_details
	EOS.Sessions.SessionsInterface.join_session(opts)
	var ret: Dictionary = await IEOS.sessions_interface_join_session_callback
	if EOS.is_success(ret):
		_active_session_name = session_name
	_set_busy(false)
	result_label.text = "Join as %s: %s" % [session_name, EOS.result_str(ret)]
	_show_active_session()


func _show_active_session():
	_update_buttons()
	if _active_session_name == "":
		active_session_label.text = "Not in a session"
		return

	var opts = EOS.Sessions.CopyActiveSessionDetailsOptions.new()
	opts.session_name = _active_session_name
	var ret = EOS.Sessions.SessionsInterface.copy_active_session_details(opts)
	if not EOS.is_success(ret):
		active_session_label.text = "%s: copy active session details: %s" % [_active_session_name, EOS.result_str(ret)]
		return

	var info = ret.active_session.copy_info().info
	active_session_label.text = "In %s (%s): %s" % [_active_session_name, EOS.Sessions.OnlineSessionState.find_key(info.state), _describe_details(info.session_details)]


func _describe_details(details: Dictionary) -> String:
	return "id %s, %d of %d slots open" % [details.session_id, details.num_open_public_connections, details.settings.num_public_connections]


func _show_search_results():
	for row in results_vb.get_children():
		results_vb.remove_child(row)
		row.queue_free()

	if _search_results.is_empty():
		var empty_label = Label.new()
		empty_label.name = "NoResultsLabel"
		empty_label.text = "No sessions"
		results_vb.add_child(empty_label)
		return

	for i in _search_results.size():
		var session_details = _search_results[i]
		var row = HBoxContainer.new()
		row.name = "Result%d" % i
		row.add_theme_constant_override("separation", 16)

		var join_btn: Button = PrimaryButtonScene.instantiate()
		join_btn.name = "JoinBtn"
		join_btn.text = "Join"
		join_btn.pressed.connect(_on_join_btn_pressed.bind(session_details))
		row.add_child(join_btn)

		var info_label = Label.new()
		info_label.name = "InfoLabel"
		var info_ret = session_details.copy_info()
		info_label.text = _describe_details(info_ret.info) if EOS.is_success(info_ret) else "Copy info: " + EOS.result_str(info_ret)
		row.add_child(info_label)

		results_vb.add_child(row)
	_update_buttons()
#endregion
