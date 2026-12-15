## Autoload that creates, searches and joins sessions, which it returns as [HSession] objects, and handles session invites.
extends Node


#region Signals

## Emitted when the local user receives a session invite.[br]
## [param invite_id] is passed to [method join_by_invite_async] or [method get_session_by_invite_id].[br]
## [param sender_product_user_id] is the product user id of the player who sent the invite.[br]
## An invite sent within about a second of sign-in, before EOS has started delivering notifications to this player, is stored without emitting this signal, so also call [method query_invites_async] after sign-in.
signal session_invite_received(invite_id: String, sender_product_user_id: String)

## Emitted when the local player accepts a session invite in the Epic social overlay, or clicks Join on a friend who is in a session.[br]
## [param session] is the session to join, like a search result: pass it to [method join_async] with a local session name. HSessions doesn't join it on its own, so the game can pick the name, first leave its current session or match, or ask the player.[br]
## [param invite_id] is the id of the accepted invite, or empty when the player clicked Join.
signal join_requested(session: HSession, invite_id: String)

#endregion


#region Public vars

## Read-only. Result of the last call on HSessions that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

## The maximum number of sessions to return in search calls, except [method create_search] and [method search_async]
var max_search_results: int = 25

#endregion


#region Private vars

const _SESSION_ID_MIN_LENGTH := 16
const _SESSION_ID_MAX_LENGTH := 64
const _MAX_PLAYERS := 1000
const _SESSION_SETTING_KEYS: Array[String] = ["max_players", "bucket_id", "permission_level", "allow_join_in_progress", "allow_invites", "presence_enabled", "sanctions_enabled", "allowed_platform_ids", "host_address", "session_id", "attributes"]

var _log := HLog.logger("HSessions")

var _sessions: Dictionary = {}
var _ui_event_ids: Dictionary = {}

#endregion


#region Built-in methods

func _ready() -> void:
	IEOS.sessions_interface_session_invite_received.connect(_on_session_invite_received)
	IEOS.sessions_interface_leave_session_requested.connect(_on_leave_session_requested)
	IEOS.sessions_interface_session_invite_accepted.connect(_on_session_invite_accepted)
	IEOS.sessions_interface_join_session_accepted.connect(_on_join_session_accepted)
	HUtil._autoload(^"/root/HAuth").logged_out.connect(_on_logged_out)

#endregion


#region Public methods

## Create a session and join it. Returns [HSession] or [code]null[/code].[br]
## [param session_name] is the local name of the session, unique among the sessions the local player is in. [method get_session] finds it by this name.[br]
## [param settings] is a [Dictionary] with any of these keys:[br]
## - max_players: [int], 1 to 1000 (default [code]4[/code])[br]
## - bucket_id: [String], used to find the session with [method search_by_bucket_id_async], not empty (default [code]"default"[/code])[br]
## - permission_level: [enum EOS.Sessions.OnlineSessionPermissionLevel] (default [code]PublicAdvertised[/code])[br]
## - allow_join_in_progress: [bool], let players join after [method HSession.start_async] (default [code]true[/code])[br]
## - allow_invites: [bool] (default [code]true[/code])[br]
## - presence_enabled: [bool], show the session in the player's Epic presence. Only one session can have it (default [code]false[/code])[br]
## - sanctions_enabled: [bool], keep out players sanctioned by Epic (default [code]false[/code])[br]
## - allowed_platform_ids: [Array] of [int] (default empty, every platform). Platforms can be added later but not removed, see [member HSession.allowed_platform_ids].[br]
## - host_address: [String], the address players connect to, e.g. a dedicated server's [code]"ip:port"[/code] (default none)[br]
## - session_id: [String], a globally unique id of 16 to 64 characters to use instead of the one EOS makes (default none)[br]
## - attributes: [Dictionary] of advertised session attributes, key to value ([bool], [int], [float] or [String])[br]
## Example: [code]await HSessions.create_session_async("Match", {max_players = 8, bucket_id = "deathmatch", attributes = {map = "desert"}})[/code]
func create_session_async(session_name: String, settings: Dictionary = {}) -> HSession:
	if not HUtil._check_ready(self, "HSessions.create_session_async", HUtil._NEEDS_PLATFORM):
		return null
	return await _create_session_async(session_name, settings, "HSessions.create_session_async")


## Returns the session the local player is in under [param session_name], created with [method create_session_async] or joined with [method join_async], or [code]null[/code].[br]
## It returns the same [HSession] each time, read again from EOS.[br]
## Returns [code]null[/code] with [member last_result] [code]EOS.Result.NotFound[/code] when the player is in no session by that name. That is expected, so it does not emit [signal HPlatform.operation_failed] and is not logged as an error: use it to check whether the player is in a match.
func get_session(session_name: String) -> HSession:
	var operation := "HSessions.get_session"
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_PLATFORM):
		return null
	var missing := "the player is in no session named %s" % session_name
	var session: HSession = _sessions.get(session_name)
	if session:
		if not HUtil._report_lookup(self, operation, session._refresh_active(false), missing):
			return null
		HUtil._report_result(self, operation, EOS.Result.Success)
		return session

	session = HSession.new()
	if not HUtil._report_lookup(self, operation, session._init_active(session_name, false), missing):
		return null
	_track(session)
	HUtil._report_result(self, "HSessions.get_session", EOS.Result.Success)
	return session


## Join a session, e.g. one from a search, under the local name [param session_name].[br]
## Returns a new [HSession] for the joined session, which [method get_session] also returns, or [code]null[/code]. [param session] stays a search result.[br]
## Fails with [code]EOS.Result.SessionsSessionAlreadyExists[/code] if the local player is already in this session, under any local name: use that [HSession] instead. Joining also deletes the invites to this session that this device received or queried, so [method query_invites_async] no longer returns them.
func join_async(session: HSession, session_name: String, presence_enabled: bool = false) -> HSession:
	if not HUtil._check_ready(self, "HSessions.join_async", HUtil._NEEDS_PLATFORM):
		return null
	return await _join_async(session, session_name, presence_enabled, "HSessions.join_async")


## Search for sessions with the given attributes, all of which must match.[br]
## [param attributes] takes the same form as the [code]attributes[/code] setting of [method create_session_async], attribute key to value ([bool], [int], [float] or [String]), each compared with [code]Equal[/code]: [code]{map = "desert", mode = "ranked"}[/code].[br]
## For another comparison, pass a filter [Dictionary] with the keys [code]key[/code], [code]value[/code] and [code]comparison[/code] ([enum EOS.ComparisonOp], default [code]Equal[/code]), or an [Array] of such filters and attribute Dictionaries: [code][{key = "level", value = 10, comparison = EOS.ComparisonOp.GreaterThanOrEqual}][/code]. A Dictionary with a [code]key[/code] entry is read as a filter, so an attribute named [code]key[/code] needs the filter form.[br]
## Fails with [code]EOS.Result.InvalidParameters[/code] for an empty or malformed filter. Returns an [Array] of [HSession], empty if none match or the search failed
func search_by_attribute_async(attributes: Variant) -> Array[HSession]:
	if not HUtil._check_ready(self, "HSessions.search_by_attribute_async", HUtil._NEEDS_PLATFORM):
		return []
	return await _search_by_attribute_async(attributes, "HSessions.search_by_attribute_async")


## Search for sessions in a bucket, set with the [code]bucket_id[/code] setting of [method create_session_async].[br]
## Returns an [Array] of [HSession], empty if none match or the search failed. Fails with [code]EOS.Result.InvalidParameters[/code] when [param bucket_id] is empty, as no session has an empty bucket id
func search_by_bucket_id_async(bucket_id: String) -> Array[HSession]:
	if not HUtil._check_ready(self, "HSessions.search_by_bucket_id_async", HUtil._NEEDS_PLATFORM):
		return []
	if bucket_id.is_empty():
		HUtil._report_problem(self, "HSessions.search_by_bucket_id_async", EOS.Result.InvalidParameters, "bucket_id is empty")
		return []
	return await _search_by_attribute_async({key = EOS.Sessions.SEARCH_BUCKET_ID, value = bucket_id}, "HSessions.search_by_bucket_id_async")


## Search for a session by its id. Returns an [Array] with at most one [HSession], empty if none match or the search failed. A session that doesn't exist is no match: [member last_result] is [code]EOS.Result.Success[/code]
func search_by_session_id_async(session_id: String) -> Array[HSession]:
	if not HUtil._check_ready(self, "HSessions.search_by_session_id_async", HUtil._NEEDS_PLATFORM):
		return []
	var search := _create_search(_search_options(), "HSessions.search_by_session_id_async")
	if not search:
		return []
	var id_opts := EOS.Sessions.SessionSearchSetSessionIdOptions.new()
	id_opts.session_id = session_id
	search.set_session_id(id_opts)
	return await _search_async(search, "HSessions.search_by_session_id_async")


## Search for the public sessions a player is registered in with [method HSession.register_players_async]. Creating or joining a session doesn't register the player.[br]
## Returns an [Array] of [HSession], empty if none match or the search failed. Fails with [code]EOS.Result.InvalidParameters[/code] when [param product_user_id] is not a product user id.[br]
## EOS runs this search only for a logged in player: on a dedicated server, where nobody is logged in, it fails with [code]EOS.Result.InvalidParameters[/code] for any id. The other searches work there
func search_by_product_user_id_async(product_user_id: String) -> Array[HSession]:
	if not HUtil._check_ready(self, "HSessions.search_by_product_user_id_async", HUtil._NEEDS_PLATFORM) or not HUtil._check_product_user_ids(self, "HSessions.search_by_product_user_id_async", PackedStringArray([product_user_id])):
		return []
	var search := _create_search(_search_options(), "HSessions.search_by_product_user_id_async")
	if not search:
		return []
	var target_opts := EOS.Sessions.SessionSearchSetTargetUserIdOptions.new()
	target_opts.target_user_id = product_user_id
	search.set_target_user_id(target_opts)
	var hint := "" if HUtil._is_logged_in() else "EOS searches for a player's sessions only for a logged in player, so this search can't run on a dedicated server"
	return await _search_async(search, "HSessions.search_by_product_user_id_async", hint)


## Query the session invites the local user has received, including ones sent before sign-in or that didn't emit [signal session_invite_received]. Joining a session with [method join_async] or [method join_by_invite_async] deletes the invites to it, and [method reject_invite_async] deletes a declined one.[br]
## Returns an [Array] of invite ids, empty if there are none or the query failed
func query_invites_async() -> Array[String]:
	var invite_ids: Array[String] = []
	if not HUtil._check_ready(self, "HSessions.query_invites_async"):
		return invite_ids
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.query_invites(EOS.Sessions.QueryInvitesOptions.new()).completed
	if not EOS.is_success(ret):
		HUtil._report_result(self, "HSessions.query_invites_async", ret.result_code)
		return invite_ids

	invite_ids.assign(Array(EOS.Sessions.SessionsInterface.get_all_invite_ids(EOS.Sessions.GetAllInviteIdsOptions.new())))
	HUtil._report_result(self, "HSessions.query_invites_async", EOS.Result.Success)
	return invite_ids


## Get the session an invite is for, without joining it, like a search result. Returns [HSession] or [code]null[/code]
func get_session_by_invite_id(invite_id: String) -> HSession:
	if not HUtil._check_ready(self, "HSessions.get_session_by_invite_id"):
		return null
	var session := _get_session_by_invite_id(invite_id, "HSessions.get_session_by_invite_id")
	if session:
		HUtil._report_result(self, "HSessions.get_session_by_invite_id", EOS.Result.Success)
	return session


## Join the session an invite is for, e.g. one from [signal session_invite_received], under the local name [param session_name]. It works like [method join_async] and deletes the invite.[br]
## Returns [HSession] or [code]null[/code]
func join_by_invite_async(invite_id: String, session_name: String, presence_enabled: bool = false) -> HSession:
	if not HUtil._check_ready(self, "HSessions.join_by_invite_async"):
		return null
	var session := _get_session_by_invite_id(invite_id, "HSessions.join_by_invite_async")
	if not session:
		return null
	return await _join_async(session, session_name, presence_enabled, "HSessions.join_by_invite_async")


## Decline a session invite, e.g. one from [signal session_invite_received] or [method query_invites_async]. EOS deletes it, so [method query_invites_async] no longer returns it.[br]
## Returns [code]true[/code] if it worked, [code]false[/code] with [code]EOS.Result.InvalidParameters[/code] if [param invite_id] is empty, or with the EOS result, e.g. [code]EOS.Result.NotFound[/code] for an invite EOS doesn't know.
func reject_invite_async(invite_id: String) -> bool:
	if not HUtil._check_ready(self, "HSessions.reject_invite_async"):
		return false
	if invite_id == "":
		return HUtil._report_problem(self, "HSessions.reject_invite_async", EOS.Result.InvalidParameters, "invite_id is empty")
	_log.debug("Rejecting session invite: invite_id=%s" % invite_id)
	return HUtil._report_result(self, "HSessions.reject_invite_async", await _reject_invite_async(invite_id))


## (Advanced) Create a session search to set up with the [EOSGSessionSearch] methods. Returns [EOSGSessionSearch] or [code]null[/code]. Run it with [method search_async].
func create_search(opts: EOS.Sessions.CreateSessionSearchOptions) -> EOSGSessionSearch:
	if not HUtil._check_ready(self, "HSessions.create_search", HUtil._NEEDS_PLATFORM):
		return null
	var search := _create_search(opts, "HSessions.create_search")
	if search:
		HUtil._report_result(self, "HSessions.create_search", EOS.Result.Success)
	return search


## (Advanced) Run a session search from [method create_search]. Returns an [Array] of [HSession], empty if none match or the search failed
func search_async(session_search: EOSGSessionSearch) -> Array[HSession]:
	if not HUtil._check_ready(self, "HSessions.search_async", HUtil._NEEDS_PLATFORM):
		return []
	return await _search_async(session_search, "HSessions.search_async")

#endregion


#region Private methods

func _create_session_async(session_name: String, settings: Dictionary, operation: String) -> HSession:
	if session_name == "":
		_log.error("Failed to create session: session_name is empty")
		return _failed_session(operation, EOS.Result.InvalidParameters)
	for key: Variant in settings:
		if not str(key) in _SESSION_SETTING_KEYS:
			_log.error("Failed to create session: unknown setting %s" % str(key))
			return _failed_session(operation, EOS.Result.InvalidParameters)
	var attributes: Variant = settings.get("attributes", {})
	if not attributes is Dictionary:
		_log.error("Failed to create session: attributes must be a Dictionary")
		return _failed_session(operation, EOS.Result.InvalidParameters)
	var problem := HUtil._attributes_problem(attributes)
	if not problem.is_empty():
		_log.error("Failed to create session: %s" % problem)
		return _failed_session(operation, EOS.Result.InvalidParameters)
	var session_id := str(settings.get("session_id", ""))
	if session_id != "" and (session_id.length() < _SESSION_ID_MIN_LENGTH or session_id.length() > _SESSION_ID_MAX_LENGTH):
		_log.error("Failed to create session: session_id must be %d to %d characters, got %d" % [_SESSION_ID_MIN_LENGTH, _SESSION_ID_MAX_LENGTH, session_id.length()])
		return _failed_session(operation, EOS.Result.InvalidParameters)
	var max_players: Variant = settings.get("max_players", 4)
	if not max_players is int or max_players < 1 or max_players > _MAX_PLAYERS:
		_log.error("Failed to create session: max_players must be an int from 1 to %d, got %s" % [_MAX_PLAYERS, str(max_players)])
		return _failed_session(operation, EOS.Result.InvalidParameters)
	if str(settings.get("bucket_id", "default")).is_empty():
		_log.error("Failed to create session: bucket_id is empty")
		return _failed_session(operation, EOS.Result.InvalidParameters)

	var opts := EOS.Sessions.CreateSessionModificationOptions.new()
	opts.session_name = session_name
	opts.bucket_id = settings.get("bucket_id", "default")
	opts.max_players = settings.get("max_players", 4)
	opts.presence_enabled = settings.get("presence_enabled", false)
	opts.session_id = session_id
	opts.sanctions_enabled = settings.get("sanctions_enabled", false)
	opts.allowed_platform_ids = settings.get("allowed_platform_ids", [])
	_log.debug("Creating session: session_name=%s" % session_name)
	var mod_ret: Dictionary = EOS.Sessions.SessionsInterface.create_session_modification(opts)
	if not EOS.is_success(mod_ret):
		_log.error("Failed to create session modification: result_code=%s" % EOS.result_str(mod_ret))
		return _failed_session(operation, mod_ret.result_code)
	var mod: EOSGSessionModification = mod_ret.session_modification

	var session := HSession.new()
	var res := session._apply_settings(mod, {
		permission_level = settings.get("permission_level", EOS.Sessions.OnlineSessionPermissionLevel.PublicAdvertised),
		allow_join_in_progress = settings.get("allow_join_in_progress", true),
		allow_invites = settings.get("allow_invites", true),
		host_address = settings.get("host_address", ""),
	})
	if res != EOS.Result.Success:
		return _failed_session(operation, res)

	var sent: Dictionary = {}
	for key: Variant in attributes:
		sent[str(key).to_upper()] = HUtil._new_attribute(str(key), attributes[key], &"advertisement_type", EOS.Sessions.SessionAttributeAdvertisementType.Advertise)
	var no_removals: Array[String] = []
	res = session._apply_attribute_changes(mod, sent, no_removals)
	if res != EOS.Result.Success:
		return _failed_session(operation, res)

	var update_opts := EOS.Sessions.UpdateSessionOptions.new()
	update_opts.session_modification = mod
	var update_ret: Dictionary = await EOS.Sessions.SessionsInterface.update_session(update_opts).completed
	if not EOS.is_success(update_ret):
		_log.error("Failed to create session: result_code=%s" % EOS.result_str(update_ret))
		return _failed_session(operation, update_ret.result_code)
	_log.debug("Session created: session_name=%s, session_id=%s" % [session_name, update_ret.session_id])

	res = session._init_active(session_name)
	if res != EOS.Result.Success:
		return _failed_session(operation, res)
	session._apply_sent_attributes(sent, no_removals)
	_track(session)
	HUtil._report_result(self, operation, EOS.Result.Success)
	return session


func _failed_session(operation: String, result_code: EOS.Result) -> HSession:
	HUtil._report_result(self, operation, result_code)
	return null


func _join_async(session: HSession, session_name: String, presence_enabled: bool, operation: String) -> HSession:
	if not session or not session._session_details or session_name == "":
		HUtil._report_problem(self, operation, EOS.Result.InvalidParameters, "session_name is empty" if session and session._session_details else "session must be an HSession from a search or an invite")
		return null
	for joined_session: HSession in _sessions.values():
		if joined_session.session_id == session.session_id and joined_session.is_active():
			_log.error("Failed to join session: the local player is already in it as session_name=%s" % joined_session.session_name)
			HUtil._report_result(self, operation, EOS.Result.SessionsSessionAlreadyExists)
			return null
	var invite_ids := _invite_ids_for(session.session_id)
	_log.debug("Joining session: session_name=%s, session_id=%s" % [session_name, session.session_id])
	var opts := EOS.Sessions.JoinSessionOptions.new()
	opts.session_name = session_name
	opts.session_details = session._session_details
	opts.presence_enabled = presence_enabled
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.join_session(opts).completed
	_acknowledge_join(session.session_id, ret.result_code)
	if not EOS.is_success(ret):
		HUtil._report_result(self, operation, ret.result_code)
		return null

	var joined := HSession.new()
	joined._init_from_details(session._session_details)
	var res := joined._init_active(session_name)
	if res != EOS.Result.Success:
		HUtil._report_result(self, operation, res)
		return null
	_track(joined)
	if not invite_ids.is_empty():
		await _delete_invites_async(invite_ids)
	HUtil._report_result(self, operation, EOS.Result.Success)
	return joined


func _reject_invite_async(invite_id: String) -> EOS.Result:
	var opts := EOS.Sessions.RejectInviteOptions.new()
	opts.invite_id = invite_id
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.reject_invite(opts).completed
	return ret.result_code


func _delete_invites_async(invite_ids: Array[String]) -> void:
	var query_ret: Dictionary = await EOS.Sessions.SessionsInterface.query_invites(EOS.Sessions.QueryInvitesOptions.new()).completed
	if not EOS.is_success(query_ret):
		_log.error("Failed to query the invites to the joined session: result_code=%s" % EOS.result_str(query_ret))
		return
	for invite_id: String in invite_ids:
		var res := await _reject_invite_async(invite_id)
		if res != EOS.Result.Success:
			_log.error("Failed to delete the invite to the joined session: result_code=%s" % EOS.result_str(res))


func _invite_ids_for(session_id: String) -> Array[String]:
	var invite_ids: Array[String] = []
	if not HUtil._is_logged_in():
		return invite_ids
	for invite_id: String in EOS.Sessions.SessionsInterface.get_all_invite_ids(EOS.Sessions.GetAllInviteIdsOptions.new()):
		var opts := EOS.Sessions.CopySessionHandleByInviteIdOptions.new()
		opts.invite_id = invite_id
		var ret: Dictionary = EOS.Sessions.SessionsInterface.copy_session_handle_by_invite_id(opts)
		if not EOS.is_success(ret):
			continue
		var info_ret: Dictionary = (ret.session_details as EOSGSessionDetails).copy_info()
		if EOS.is_success(info_ret) and info_ret.session_info.session_id == session_id:
			invite_ids.append(invite_id)
	return invite_ids


func _search_options() -> EOS.Sessions.CreateSessionSearchOptions:
	var opts := EOS.Sessions.CreateSessionSearchOptions.new()
	opts.max_search_results = max_search_results
	return opts


func _search_by_attribute_async(attributes: Variant, operation: String) -> Array[HSession]:
	var params := HUtil._search_filters(attributes)
	if params.is_empty():
		_log.error("Failed to search for sessions: the attributes must be a Dictionary of attribute values or search filters, or an Array of them")
		HUtil._report_result(self, operation, EOS.Result.InvalidParameters)
		return []
	var search := _create_search(_search_options(), operation)
	if not search:
		return []
	for attr: Dictionary in params:
		var param_res := HUtil._set_search_parameter(search, EOS.Sessions.SessionSearchSetParameterOptions, attr)
		if param_res != EOS.Result.Success:
			_log.error("Failed to set session search parameter: result_code=%s, key=%s" % [EOS.result_str(param_res), attr.key])
			HUtil._report_result(self, operation, param_res)
			return []
	return await _search_async(search, operation)


func _create_search(opts: EOS.Sessions.CreateSessionSearchOptions, operation: String) -> EOSGSessionSearch:
	if opts == null:
		_log.error("Failed to create session search: opts is null")
		HUtil._report_result(self, operation, EOS.Result.InvalidParameters)
		return null
	var ret: Dictionary = EOS.Sessions.SessionsInterface.create_session_search(opts)
	if not EOS.is_success(ret):
		HUtil._report_result(self, operation, ret.result_code)
		return null
	return ret.session_search


func _search_async(session_search: EOSGSessionSearch, operation: String, invalid_parameters_hint: String = "") -> Array[HSession]:
	var sessions: Array[HSession] = []
	if not session_search:
		HUtil._report_problem(self, operation, EOS.Result.InvalidParameters, "session_search is null")
		return sessions
	_log.debug("Searching for sessions...")
	var ret: Dictionary = await session_search.find(EOS.Sessions.SessionSearchFindOptions.new()).completed
	if ret.result_code == EOS.Result.NotFound:
		_log.debug("Found no sessions")
		HUtil._report_result(self, operation, EOS.Result.Success)
		return sessions
	if ret.result_code == EOS.Result.InvalidParameters and invalid_parameters_hint != "":
		HUtil._report_problem(self, operation, ret.result_code, "result_code=InvalidParameters. %s" % invalid_parameters_hint)
		return sessions
	if not EOS.is_success(ret):
		HUtil._report_result(self, operation, ret.result_code)
		return sessions

	for session_details: EOSGSessionDetails in session_search.copy_all_search_results():
		var session := HSession.new()
		if session._init_from_details(session_details) == EOS.Result.Success:
			sessions.append(session)
	_log.debug("Found sessions: count=%d" % sessions.size())
	HUtil._report_result(self, operation, EOS.Result.Success)
	return sessions


func _get_session_by_invite_id(invite_id: String, operation: String) -> HSession:
	var opts := EOS.Sessions.CopySessionHandleByInviteIdOptions.new()
	opts.invite_id = invite_id
	var ret: Dictionary = EOS.Sessions.SessionsInterface.copy_session_handle_by_invite_id(opts)
	if not EOS.is_success(ret):
		HUtil._report_result(self, operation, ret.result_code)
		return null
	var session := HSession.new()
	var res := session._init_from_details(ret.session_details)
	if res != EOS.Result.Success:
		HUtil._report_result(self, operation, res)
		return null
	return session


func _track(session: HSession) -> void:
	_sessions[session.session_name] = session
	session.left.connect(_on_session_left.bind(session.session_name, weakref(session)))


func _on_session_left(_reason: HSession.LeaveReason, session_name: String, session_ref: WeakRef) -> void:
	if _sessions.get(session_name) == session_ref.get_ref():
		_sessions.erase(session_name)


func _on_session_invite_received(data: Dictionary) -> void:
	_log.debug("Session invite received: invite_id=%s" % data.invite_id)
	session_invite_received.emit(data.invite_id, data.target_user_id)


func _acknowledge_join(session_id: String, result_code: EOS.Result) -> void:
	if _ui_event_ids.has(session_id):
		HUtil._acknowledge_ui_event(_ui_event_ids[session_id], result_code)
		_ui_event_ids.erase(session_id)


func _on_session_invite_accepted(data: Dictionary) -> void:
	_log.debug("Session invite accepted from the overlay: invite_id=%s" % data.invite_id)
	var session := _get_session_by_invite_id(data.invite_id, "HSessions.join_requested")
	if session:
		HUtil._report_result(self, "HSessions.join_requested", EOS.Result.Success)
		join_requested.emit(session, data.invite_id)


func _on_join_session_accepted(data: Dictionary) -> void:
	_log.debug("Session join accepted from the overlay")
	var opts := EOS.Sessions.CopySessionHandleByUiEventIdOptions.new()
	opts.ui_event_id = data.ui_event_id
	var ret: Dictionary = EOS.Sessions.SessionsInterface.copy_session_handle_by_ui_event_id(opts)
	var session := HSession.new()
	var result_code: EOS.Result = ret.result_code
	if result_code == EOS.Result.Success:
		result_code = session._init_from_details(ret.session_details)
	if result_code != EOS.Result.Success:
		_log.error("Failed to copy the session to join from the overlay: result_code=%s" % EOS.result_str(result_code))
		HUtil._acknowledge_ui_event(data.ui_event_id, result_code)
		HUtil._report_result(self, "HSessions.join_requested", result_code)
		return
	HUtil._report_result(self, "HSessions.join_requested", EOS.Result.Success)
	_ui_event_ids[session.session_id] = data.ui_event_id
	join_requested.emit(session, "")


func _on_logged_out() -> void:
	for session_id: String in _ui_event_ids.keys():
		_acknowledge_join(session_id, EOS.Result.Canceled)
	_leave_all_async()


func _leave_all_async() -> void:
	for session: HSession in _sessions.values():
		_log.debug("Leaving session on logout: session_name=%s" % session.session_name)
		await session._destroy_async(HSession.LeaveReason.DESTROYED if session.is_owner() else HSession.LeaveReason.LEFT, true)


func _on_leave_session_requested(data: Dictionary) -> void:
	var session: HSession = _sessions.get(data.session_name)
	if session:
		_log.debug("Session leave requested from the overlay: session_name=%s" % data.session_name)
		session.leave_async()

#endregion
