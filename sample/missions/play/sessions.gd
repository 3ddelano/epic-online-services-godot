extends Mission

const BUCKET := "eosg-sample:sessions"
const SESSION_NAME := "Match"
const MAP_KEY := "MAP"

var _in_session := false
var _results: DataTable
var _status: Label


func lead() -> String:
	return "Sessions describe a match that is being played: who hosts it, how many slots are open and whether it has started. You create one, %s finds it by searching and joins, and you register them as a player." % partner_name()


func guest_lead() -> String:
	return "Player 1 creates a session. Find it with a search, join it, then leave when Player 1 ends the match."


func how_it_works() -> String:
	return "Every session has a local name you choose (here [code]Match[/code]) so one game can be in several at once. The host builds it with [code]create_session_modification[/code], sets permission and attributes on the [code]EOSGSessionModification[/code] and sends it with [code]update_session[/code].\n\nOther players search with [code]create_session_search[/code] (here by bucket), [code]find[/code] the results, copy one into an [code]EOSGSessionDetails[/code] and call [code]join_session[/code]. [code]start_session[/code] and [code]end_session[/code] mark the match as in progress or over, and [code]register_players[/code] records who actually plays, which is what sanctions and player reports refer to. Unlike lobbies, sessions send no member notifications: the game server or host keeps track of players itself."


func docs() -> Array:
	return [
		["Sessions interface", "https://dev.epicgames.com/docs/game-services/lobbies-and-sessions/sessions"],
		["Sessions API reference", "https://dev.epicgames.com/docs/api-ref/interfaces/sessions"],
	]


func build() -> void:
	var create := add_step("create", "Create a session", "Public, four slots, joinable while in progress.")
	create.add_action("Create session", _create, true)
	var start := add_step("start", "Start the match", "Mark the session as in progress.")
	start.add_action("Start session", _start, true)
	var register := add_step("register", "Register %s" % partner_name(), "Sessions don't tell the host who joined, so a game registers players as they connect to it. Wait until %s joins in the other window, then record them as a player." % partner_name())
	register.add_action("Register player", _register, true)
	var finish := add_step("finish", "End and close", "End the match, then destroy the session.")
	finish.add_action("End and destroy", _finish, true)
	_add_status_panel()


func build_guest() -> void:
	var search := add_step("search", "Find the session", "Search the bucket Player 1's session is in.")
	_results = table(["Session", "Map", "Open slots", "Host", ""], "Search to list sessions.")
	search.add_body(_results)
	search.add_action("Search", _search, true)
	search.repeatable = true
	add_step("join", "Join it", "Use Join on a result. You join under the local name Match.")
	var leave := add_step("leave", "Leave the session", "Destroying your local copy of the session leaves it.")
	leave.add_action("Leave", _leave, true)
	_add_status_panel()


func _add_status_panel() -> void:
	_status = note_label("Not in a session.")
	page.add_extra(_status)


func _set_status() -> void:
	var label := _status
	if not _in_session:
		label.text = "Not in a session."
		return
	var opts := EOS.Sessions.CopyActiveSessionHandleOptions.new()
	opts.session_name = SESSION_NAME
	var ret := EOS.Sessions.SessionsInterface.copy_active_session_handle(opts)
	var active: EOSGActiveSession = ret.get("active_session")
	var info: Dictionary = active.copy_info().active_session_info if active else {}
	if info.is_empty():
		label.text = "In %s." % SESSION_NAME
		return
	var players: PackedStringArray = []
	for player in active.get_all_registered_players():
		players.append(who(player))
	label.text = "%s is %s, %d of %d slots open. Registered players: %s." % [SESSION_NAME, EOS.Sessions.OnlineSessionState.find_key(info.state), info.session_details.num_open_public_connections, info.session_details.settings.num_public_connections, ", ".join(players) if players.size() > 0 else "none"]


func _create() -> void:
	waiting("create", "Creating the session")
	#region create
	var create_opts := EOS.Sessions.CreateSessionModificationOptions.new()
	create_opts.session_name = SESSION_NAME
	create_opts.bucket_id = BUCKET
	create_opts.max_players = 4
	var modification: EOSGSessionModification = EOS.Sessions.SessionsInterface.create_session_modification(create_opts).session_modification
	var permission_opts := EOS.Sessions.SessionModificationSetPermissionLevelOptions.new()
	permission_opts.permission_level = EOS.Sessions.OnlineSessionPermissionLevel.PublicAdvertised
	modification.set_permission_level(permission_opts)
	var join_opts := EOS.Sessions.SessionModificationSetJoinInProgressAllowedOptions.new()
	join_opts.allow_join_in_progress = true
	modification.set_join_in_progress_allowed(join_opts)
	for attr in [[EOS.Sessions.SEARCH_BUCKET_ID, BUCKET], [MAP_KEY, "Margao"]]:
		var attr_opts := EOS.Sessions.SessionModificationAddAttributeOptions.new()
		attr_opts.key = attr[0]
		attr_opts.value = attr[1]
		attr_opts.value_type = EOS.AttributeType.String
		attr_opts.advertisement_type = EOS.Sessions.SessionAttributeAdvertisementType.Advertise
		modification.add_attribute(attr_opts)
	var update_opts := EOS.Sessions.UpdateSessionOptions.new()
	update_opts.session_modification = modification
	var ret: Dictionary = await track(EOS.Sessions.SessionsInterface.update_session(update_opts), "update_session").completed
	#endregion
	if not ok(ret):
		failed("create", ret)
		return
	_in_session = true
	_set_status()
	done("create", "Session %s %s created." % [SESSION_NAME, short_id(ret.session_id)])


func _start() -> void:
	waiting("start", "Starting")
	#region start
	var opts := EOS.Sessions.StartSessionOptions.new()
	opts.session_name = SESSION_NAME
	var ret: Dictionary = await track(EOS.Sessions.SessionsInterface.start_session(opts), "start_session").completed
	#endregion
	if not ok(ret):
		failed("start", ret)
		return
	_set_status()
	done("start", "The session is in progress. It still shows in searches because join in progress is allowed.")


func _register() -> void:
	if partner_user_id() == "":
		failed("register", "Add Player 2 from the top bar and wait until it is signed in.")
		return
	waiting("register", "Registering")
	#region register
	var opts := EOS.Sessions.RegisterPlayersOptions.new()
	opts.session_name = SESSION_NAME
	opts.players_to_register = [partner_user_id()]
	var ret: Dictionary = await track(EOS.Sessions.SessionsInterface.register_players(opts), "register_players").completed
	#endregion
	if not ok(ret):
		failed("register", ret)
		return
	_set_status()
	var names: PackedStringArray = []
	for player in ret.get("registered_players", []):
		names.append(who(player))
	done("register", "Registered: %s. EOS takes the host's word for it and doesn't check that they joined." % (", ".join(names) if names.size() > 0 else partner_name()))


func _finish() -> void:
	waiting("finish", "Ending the match")
	#region finish
	var end_opts := EOS.Sessions.EndSessionOptions.new()
	end_opts.session_name = SESSION_NAME
	var end_ret: Dictionary = await track(EOS.Sessions.SessionsInterface.end_session(end_opts), "end_session").completed
	var destroy_opts := EOS.Sessions.DestroySessionOptions.new()
	destroy_opts.session_name = SESSION_NAME
	var ret: Dictionary = await track(EOS.Sessions.SessionsInterface.destroy_session(destroy_opts), "destroy_session").completed
	#endregion
	if not ok(ret):
		failed("finish", ret)
		return
	_in_session = false
	_set_status()
	done("finish", "Ended (%s) and destroyed." % result_text(end_ret))


func _search() -> void:
	waiting("search", "Searching")
	_results.clear()
	#region search
	var search_opts := EOS.Sessions.CreateSessionSearchOptions.new()
	search_opts.max_search_results = 10
	var search: EOSGSessionSearch = EOS.Sessions.SessionsInterface.create_session_search(search_opts).session_search
	var param_opts := EOS.Sessions.SessionSearchSetParameterOptions.new()
	param_opts.key = EOS.Sessions.SEARCH_BUCKET_ID
	param_opts.value = BUCKET
	param_opts.value_type = EOS.AttributeType.String
	param_opts.comparison_op = EOS.ComparisonOp.Equal
	search.set_parameter(param_opts)
	var find_opts := EOS.Sessions.SessionSearchFindOptions.new()
	find_opts.local_user_id = local_user_id()
	var ret: Dictionary = await track(search.find(find_opts), "session_search_find").completed
	var result_opts := EOS.Sessions.SessionSearchCopySearchResultByIndexOptions.new()
	var map_opts := EOS.Sessions.SessionDetailsCopySessionAttributeByKeyOptions.new()
	map_opts.attr_key = MAP_KEY
	for i in search.get_search_result_count():
		result_opts.session_index = i
		var details: EOSGSessionDetails = search.copy_search_result_by_index(result_opts).session_details
		var info: Dictionary = details.copy_info().session_info
		var map_attr := details.copy_session_attribute_by_key(map_opts)
		var map_name = map_attr.session_attribute.data.value if ok(map_attr) else "-"
		_results.add_row([short_id(info.session_id), map_name, info.num_open_public_connections, who(info.owner_user_id), small_button("Join", _join.bind(details))])
	#endregion
	if not ok(ret) and ret.get("result_code") != EOS.Result.NotFound:
		failed("search", ret)
	elif _results.row_count() == 0:
		failed("search", "No sessions yet. Create one in Player 1's window, then search again.")
	else:
		done("search", "%d session%s found." % [_results.row_count(), "" if _results.row_count() == 1 else "s"])


func _join(details: EOSGSessionDetails) -> void:
	if _in_session:
		return
	waiting("join", "Joining")
	#region join
	var opts := EOS.Sessions.JoinSessionOptions.new()
	opts.session_name = SESSION_NAME
	opts.session_details = details
	opts.presence_enabled = false
	var ret: Dictionary = await track(EOS.Sessions.SessionsInterface.join_session(opts), "join_session").completed
	#endregion
	if ret.get("result_code") == EOS.Result.NotFound:
		_results.clear()
		step("search").set_state(StepRow.State.TODO)
		failed("join", "Failed: NotFound. That session is gone because Player 1 closed it after your search. Search again to find Player 1's current session.")
		return
	if not ok(ret):
		failed("join", ret)
		return
	_in_session = true
	_set_status()
	done("join", "Joined as %s. Player 1 can register you now." % SESSION_NAME)


func _leave() -> void:
	waiting("leave", "Leaving")
	#region leave
	var opts := EOS.Sessions.DestroySessionOptions.new()
	opts.session_name = SESSION_NAME
	var ret: Dictionary = await track(EOS.Sessions.SessionsInterface.destroy_session(opts), "destroy_session").completed
	#endregion
	if not ok(ret):
		failed("leave", ret)
		return
	_in_session = false
	_set_status()
	done("leave", "Left the session.")


func cleanup() -> void:
	if not _in_session:
		return
	var opts := EOS.Sessions.DestroySessionOptions.new()
	opts.session_name = SESSION_NAME
	Activity.track(EOS.Sessions.SessionsInterface.destroy_session(opts), "destroy_session")
