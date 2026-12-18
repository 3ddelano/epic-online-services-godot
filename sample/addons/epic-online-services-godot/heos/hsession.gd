## A session from HSessions: one the local player is in, which it can update, start, end and leave, or a search result to join with [method HSessions.join_async].
class_name HSession
extends RefCounted


#region Signals

## Emitted when the session's info, attributes or registered players change after a call on this session.[br]
## EOS doesn't tell other players when the owner changes a session, so call [method refresh_async] to see the owner's changes.
signal updated

## Emitted once when the local player is no longer in the session, with the [enum LeaveReason]: after [method leave_async] or [method destroy_async], when the social overlay asks to leave it, or when the local player logs out, which leaves every session [HSessions] tracks.[br]
## EOS doesn't tell other players when the owner destroys the session: for them [method refresh_async] returns [code]false[/code].
signal left(reason: LeaveReason)

#endregion


#region Enums

## Why the local player is no longer in the session. See [signal left].
enum LeaveReason {
	## The local player left with [method leave_async], or from the social overlay, and doesn't own the session.
	LEFT,
	## The local player destroyed the session with [method destroy_async], or the owner left it with [method leave_async], which destroys it.
	DESTROYED,
}

#endregion


#region Public vars

## Read-only. Result of the last call on this session that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

## Read-only. The local name of the session, given to [method HSessions.create_session_async] or [method HSessions.join_async]. Empty for a search result.
var session_name: String = ""

## Read-only. The id EOS gave the session
var session_id: String = ""

## Read-only. The product user id of the player who owns the session. Empty when a dedicated server owns it.
var owner_product_user_id: String = ""

## Read-only. The client id of the dedicated server that owns the session, or empty
var owner_server_client_id: String = ""

## The address players connect to, set with the [code]host_address[/code] setting. Empty if none was set.
var host_address: String = ""

## The bucket the session is in, searched with [method HSessions.search_by_bucket_id_async]
var bucket_id: String = ""

## The number of players the session allows
var max_players: int = 0

## Read-only. The number of free player slots: [member max_players] minus the registered players. EOS doesn't count joins, so a player can join a session with no open slots; [method register_players_async] is what fails then
var open_slots: int = 0

## Who can find and join the session
var permission_level: EOS.Sessions.OnlineSessionPermissionLevel = EOS.Sessions.OnlineSessionPermissionLevel.PublicAdvertised

## Whether players can join after [method start_async]. When [code]false[/code], a started session is left out of bucket and attribute searches, and only players registered before it started can join it
var allow_join_in_progress: bool = true

## Whether players in the session can invite others
var allow_invites: bool = true

## Read-only. Whether players sanctioned by Epic are kept out of the session
var sanctions_enabled: bool = false

## The platforms that can join, or empty for every platform.[br]
## After the session is created, platforms can be added but not removed: EOS adds the ids it gets to the session's list instead of replacing it. [method update_async] sends only the ids added since the session was last read, and returns [code]false[/code] with [code]EOS.Result.InvalidParameters[/code] if an id was removed or the list was cleared. When an update fails for any reason, this goes back to the session's list.[br]
## EOS may reject an id, depending on the product and the login, for example [code]100[/code] ([code]EOS.OnlinePlatformType.Epic[/code]) for an anonymous login, with [code]EOS.Result.SessionsInvalidSession[/code]. EOS then keeps the rejected id in its own copy of the session and sends it with every later update, so every later [method update_async] fails the same way: destroy the session and create a new one.
var allowed_platform_ids: Array = []

## Read-only. The state of the session for the local player. [code]NoSession[/code] for a search result.
var state: EOS.Sessions.OnlineSessionState = EOS.Sessions.OnlineSessionState.NoSession

## The product user ids of the players registered with [method register_players_async] on this device. EOS keeps the registered players only where they were registered, which is the owner for a real registration: for other players this stays empty, even after [method refresh_async], unless they mirror the owner's calls.
var registered_players: Array[String] = []

## The session attributes, each a [Dictionary] with [code]key[/code], [code]value[/code] and [code]advertisement_type[/code] ([enum EOS.Sessions.SessionAttributeAdvertisementType])
var attributes: Array[Dictionary] = []

#endregion


#region Private vars

const _NOT_IN_SESSION := "the local player is not in this session: it is a search result or was left"

var _log := HLog.logger("HSession")

var _session_details: EOSGSessionDetails
var _known_allowed_platform_ids: Array = []
var _attributes_to_add: Dictionary = {}
var _attributes_to_remove: Array[String] = []

#endregion


#region Built-in methods

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_session_details = null


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HSession")

#endregion


#region Public methods

## Returns [code]true[/code] if the local player is in this session, [code]false[/code] for a search result or a session that was left
func is_active() -> bool:
	return session_name != ""


## Returns [code]true[/code] if [param product_user_id] owns the session. Empty means the local player, or on a dedicated server where nobody is logged in, this server: then it is [code]true[/code] when [member owner_server_client_id] is the client id the platform was set up with.
func is_owner(product_user_id: String = "") -> bool:
	if product_user_id == "" and not HUtil._is_logged_in():
		var platform: Node = HUtil._autoload(^"/root/HPlatform")
		return owner_server_client_id != "" and platform != null and owner_server_client_id == platform._client_id
	var user_id: String = product_user_id if product_user_id != "" else HUtil._local_user_id()
	return user_id != "" and owner_product_user_id == user_id


## Returns the session attribute [param key] as a [Dictionary] with [code]key[/code], [code]value[/code] and [code]advertisement_type[/code], or an empty [Dictionary] if the session has none.[br]
## Keys are case-insensitive: EOS sends them to other players in upper case.
func get_attribute(key: String) -> Dictionary:
	return HUtil._find_attribute(attributes, key)


## Returns the value of the session attribute [param key], or [param default] if the session has none.[br]
## A change made with [method set_attribute] or [method remove_attribute] shows here after [method update_async].
func get_attribute_value(key: String, default: Variant = null) -> Variant:
	var attr: Dictionary = get_attribute(key)
	return attr.value if attr else default


## Set a session attribute, replacing any earlier value for [param key].[br]
## [param value] is a [bool], [int], [float] or [String]. An advertised attribute can be searched with [method HSessions.search_by_attribute_async]. Call [method update_async] to send the change.[br]
## Returns [code]false[/code] with [code]EOS.Result.InvalidParameters[/code] in [member last_result] if [param key] is empty or [param value] has another type. Only the owner can change attributes: in a session the local player doesn't own it fails with [code]EOS.Result.SessionsNoPermission[/code], and on a search result or a session that was left (see [method is_active]) with [code]EOS.Result.InvalidState[/code].
func set_attribute(key: String, value: Variant, advertisement_type: EOS.Sessions.SessionAttributeAdvertisementType = EOS.Sessions.SessionAttributeAdvertisementType.Advertise) -> bool:
	if not is_active():
		return HUtil._report_problem(self, "HSession.set_attribute", EOS.Result.InvalidState, _NOT_IN_SESSION)
	var res := _owner_write_result()
	if res == EOS.Result.Success:
		var problem := HUtil._attribute_problem(key, value)
		if not problem.is_empty():
			_log.error("HSession.set_attribute: %s" % problem)
			res = EOS.Result.InvalidParameters
		else:
			HUtil._queue_attribute(_attributes_to_add, _attributes_to_remove, HUtil._new_attribute(key, value, &"advertisement_type", advertisement_type))
	return HUtil._report_result(self, "HSession.set_attribute", res)


## Remove the session attribute [param key]. Call [method update_async] to send the change.[br]
## Returns [code]false[/code] with [code]EOS.Result.InvalidParameters[/code] in [member last_result] if [param key] is empty. Only the owner can change attributes: in a session the local player doesn't own it fails with [code]EOS.Result.SessionsNoPermission[/code], and on a search result or a session that was left (see [method is_active]) with [code]EOS.Result.InvalidState[/code].
func remove_attribute(key: String) -> bool:
	if not is_active():
		return HUtil._report_problem(self, "HSession.remove_attribute", EOS.Result.InvalidState, _NOT_IN_SESSION)
	var res := _owner_write_result()
	if res == EOS.Result.Success:
		if key.is_empty():
			_log.error("HSession.remove_attribute: attribute keys must not be empty")
			res = EOS.Result.InvalidParameters
		else:
			HUtil._queue_attribute_removal(_attributes_to_add, _attributes_to_remove, key)
	return HUtil._report_result(self, "HSession.remove_attribute", res)


## Send the pending attribute changes and the current [member bucket_id], [member max_players], [member permission_level], [member allow_join_in_progress], [member allow_invites], [member host_address], and the platforms added to [member allowed_platform_ids].[br]
## Returns [code]true[/code] if it worked, [code]false[/code] with [code]EOS.Result.InvalidParameters[/code] if a platform was removed from [member allowed_platform_ids], which EOS can't do, and then nothing is sent. When it fails, [member allowed_platform_ids] goes back to the session's list; the other settings and the attribute changes stay as they are, to fix and send again.[br]
## Only the owner can update a session. For a player who doesn't own it, EOS would change only the copy on this device, so it fails with [code]EOS.Result.SessionsNoPermission[/code], nothing is sent, the settings go back to the session's values and pending attribute changes are dropped.
func update_async() -> bool:
	if not HUtil._check_ready(self, "HSession.update_async", HUtil._NEEDS_PLATFORM):
		return false
	if not is_active():
		return HUtil._report_problem(self, "HSession.update_async", EOS.Result.InvalidState, _NOT_IN_SESSION)
	return HUtil._report_result(self, "HSession.update_async", await _update_async())


## Start the session, e.g. when the match begins. Players can still join if [member allow_join_in_progress] is [code]true[/code].[br]
## For a player who doesn't own the session, EOS changes only the session on this device, which lets other players mirror the owner's calls: the backend, other players and searches don't see it.[br]
## Returns [code]true[/code] if it worked
func start_async() -> bool:
	if not HUtil._check_ready(self, "HSession.start_async", HUtil._NEEDS_PLATFORM):
		return false
	if not is_active():
		return HUtil._report_result(self, "HSession.start_async", EOS.Result.InvalidState)
	_log.debug("Starting session: session_name=%s" % session_name)
	var opts := EOS.Sessions.StartSessionOptions.new()
	opts.session_name = session_name
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.start_session(opts).completed
	if not EOS.is_success(ret):
		return HUtil._report_result(self, "HSession.start_async", ret.result_code)
	_refresh_active()
	updated.emit()
	return HUtil._report_result(self, "HSession.start_async", EOS.Result.Success)


## End the session, e.g. when the match is over. It can be started again with [method start_async].[br]
## For a player who doesn't own the session, EOS changes only the session on this device, which lets other players mirror the owner's calls: the backend, other players and searches don't see it.[br]
## Returns [code]true[/code] if it worked
func end_async() -> bool:
	if not HUtil._check_ready(self, "HSession.end_async", HUtil._NEEDS_PLATFORM):
		return false
	if not is_active():
		return HUtil._report_result(self, "HSession.end_async", EOS.Result.InvalidState)
	_log.debug("Ending session: session_name=%s" % session_name)
	var opts := EOS.Sessions.EndSessionOptions.new()
	opts.session_name = session_name
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.end_session(opts).completed
	if not EOS.is_success(ret):
		return HUtil._report_result(self, "HSession.end_async", ret.result_code)
	_refresh_active()
	updated.emit()
	return HUtil._report_result(self, "HSession.end_async", EOS.Result.Success)


## Register players with the session, e.g. when they connect to the game server. Registered players count towards [member max_players].[br]
## For a player who doesn't own the session, EOS changes only the session on this device, which lets other players mirror the owner's calls: the backend, other players and searches don't see it.[br]
## Returns [code]true[/code] if it worked, also when the players were already registered. Players sanctioned by Epic are not registered when [member sanctions_enabled] is [code]true[/code]. An empty [param product_user_ids] fails with [code]EOS.Result.InvalidParameters[/code]. It fails with [code]EOS.Result.SessionsTooManyPlayers[/code] when the session is full, and with [code]EOS.Result.SessionsSessionInProgress[/code] after [method start_async] when [member allow_join_in_progress] is [code]false[/code].
func register_players_async(product_user_ids: PackedStringArray) -> bool:
	if not HUtil._check_ready(self, "HSession.register_players_async", HUtil._NEEDS_PLATFORM):
		return false
	if not is_active():
		return HUtil._report_result(self, "HSession.register_players_async", EOS.Result.InvalidState)
	if product_user_ids.is_empty():
		return HUtil._report_problem(self, "HSession.register_players_async", EOS.Result.InvalidParameters, "product_user_ids is empty")
	if not HUtil._check_product_user_ids(self, "HSession.register_players_async", product_user_ids):
		return false
	_log.debug("Registering players: session_name=%s, count=%d" % [session_name, product_user_ids.size()])
	var opts := EOS.Sessions.RegisterPlayersOptions.new()
	opts.session_name = session_name
	opts.players_to_register = product_user_ids
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.register_players(opts).completed
	if ret.result_code == EOS.Result.NoChange:
		_log.debug("The players were already registered: session_name=%s" % session_name)
		return HUtil._report_result(self, "HSession.register_players_async", EOS.Result.Success)
	if not EOS.is_success(ret):
		return HUtil._report_result(self, "HSession.register_players_async", ret.result_code)
	_refresh_active()
	updated.emit()
	return HUtil._report_result(self, "HSession.register_players_async", EOS.Result.Success)


## Unregister players from the session, e.g. when they leave the game server.[br]
## For a player who doesn't own the session, EOS changes only the session on this device, which lets other players mirror the owner's calls: the backend, other players and searches don't see it.[br]
## Returns [code]true[/code] if it worked, also when the players were not registered. An empty [param product_user_ids] fails with [code]EOS.Result.InvalidParameters[/code]
func unregister_players_async(product_user_ids: PackedStringArray) -> bool:
	if not HUtil._check_ready(self, "HSession.unregister_players_async", HUtil._NEEDS_PLATFORM):
		return false
	if not is_active():
		return HUtil._report_result(self, "HSession.unregister_players_async", EOS.Result.InvalidState)
	if product_user_ids.is_empty():
		return HUtil._report_problem(self, "HSession.unregister_players_async", EOS.Result.InvalidParameters, "product_user_ids is empty")
	if not HUtil._check_product_user_ids(self, "HSession.unregister_players_async", product_user_ids):
		return false
	_log.debug("Unregistering players: session_name=%s, count=%d" % [session_name, product_user_ids.size()])
	var opts := EOS.Sessions.UnregisterPlayersOptions.new()
	opts.session_name = session_name
	opts.players_to_unregister = product_user_ids
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.unregister_players(opts).completed
	if ret.result_code == EOS.Result.NoChange:
		_log.debug("The players were not registered: session_name=%s" % session_name)
		return HUtil._report_result(self, "HSession.unregister_players_async", EOS.Result.Success)
	if not EOS.is_success(ret):
		return HUtil._report_result(self, "HSession.unregister_players_async", ret.result_code)
	_refresh_active()
	updated.emit()
	return HUtil._report_result(self, "HSession.unregister_players_async", EOS.Result.Success)


## Invite another player to this session. The session must allow invites (see [member allow_invites]).[br]
## Their game gets [signal HSessions.session_invite_received] and joins with [method HSessions.join_by_invite_async].[br]
## Returns [code]true[/code] if EOS sent the invite. An id that is not a product user id fails with [code]EOS.Result.InvalidParameters[/code]; EOS doesn't tell whether a well-formed id belongs to a player. A player who is registered in this session can't be invited: it fails with [code]EOS.Result.SessionsInviteFailed[/code]
func invite_async(product_user_id: String) -> bool:
	if not HUtil._check_ready(self, "HSession.invite_async"):
		return false
	if not is_active():
		return HUtil._report_result(self, "HSession.invite_async", EOS.Result.InvalidState)
	if not HUtil._check_product_user_ids(self, "HSession.invite_async", PackedStringArray([product_user_id])):
		return false
	_log.debug("Sending session invite: session_name=%s" % session_name)
	var opts := EOS.Sessions.SendInviteOptions.new()
	opts.session_name = session_name
	opts.target_user_id = product_user_id
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.send_invite(opts).completed
	if not EOS.is_success(ret):
		return HUtil._report_result(self, "HSession.invite_async", ret.result_code)
	return HUtil._report_result(self, "HSession.invite_async", EOS.Result.Success)


## Read the session again from EOS, including its attributes, and emit [signal updated] if it worked. Use it to see changes the owner made.[br]
## Returns [code]true[/code] if it worked, [code]false[/code] if the session can't be found (e.g. it was destroyed)
func refresh_async() -> bool:
	if not HUtil._check_ready(self, "HSession.refresh_async", HUtil._NEEDS_PLATFORM):
		return false
	return HUtil._report_result(self, "HSession.refresh_async", await _refresh_async())


## Leave the session. For the owner this destroys it, the same as [method destroy_async].[br]
## Returns [code]true[/code] if it worked. On a search result or a session that was already left (see [method is_active]) it fails with [code]EOS.Result.InvalidState[/code], like [method HLobby.leave_async]
func leave_async() -> bool:
	if not HUtil._check_ready(self, "HSession.leave_async", HUtil._NEEDS_PLATFORM):
		return false
	if not is_active():
		return HUtil._report_problem(self, "HSession.leave_async", EOS.Result.InvalidState, _NOT_IN_SESSION)
	var reason := LeaveReason.DESTROYED if is_owner() else LeaveReason.LEFT
	return HUtil._report_result(self, "HSession.leave_async", await _destroy_async(reason))


## Destroy the session for every player. Only the owner can destroy it; other players use [method leave_async].[br]
## Returns [code]true[/code] if it worked
func destroy_async() -> bool:
	if not HUtil._check_ready(self, "HSession.destroy_async", HUtil._NEEDS_PLATFORM):
		return false
	if not is_active():
		return HUtil._report_problem(self, "HSession.destroy_async", EOS.Result.InvalidState, _NOT_IN_SESSION)
	if not is_owner():
		return HUtil._report_result(self, "HSession.destroy_async", EOS.Result.SessionsNoPermission)
	return HUtil._report_result(self, "HSession.destroy_async", await _destroy_async(LeaveReason.DESTROYED))

#endregion


#region Private methods

func _init_from_details(details: EOSGSessionDetails) -> EOS.Result:
	_session_details = details
	var info_ret: Dictionary = details.copy_info()
	if not EOS.is_success(info_ret):
		_log.error("Failed to copy session info: result_code=%s" % EOS.result_str(info_ret))
		return info_ret.result_code
	_set_info(info_ret.session_info)

	attributes.clear()
	for attr: Dictionary in details.copy_all_session_attributes():
		attributes.append({key = attr.data.key, value = attr.data.value, advertisement_type = attr.advertisement_type})
	return EOS.Result.Success


func _init_active(p_session_name: String, log_missing: bool = true) -> EOS.Result:
	session_name = p_session_name
	var res := _refresh_active(log_missing)
	if res != EOS.Result.Success:
		session_name = ""
	return res


func _refresh_active(log_missing: bool = true) -> EOS.Result:
	var opts := EOS.Sessions.CopyActiveSessionHandleOptions.new()
	opts.session_name = session_name
	var ret: Dictionary = EOS.Sessions.SessionsInterface.copy_active_session_handle(opts)
	if not EOS.is_success(ret):
		if log_missing or ret.result_code != EOS.Result.NotFound:
			_log.error("Failed to copy active session: result_code=%s" % EOS.result_str(ret))
		return ret.result_code

	var active: EOSGActiveSession = ret.active_session
	var info_ret: Dictionary = active.copy_info()
	if not EOS.is_success(info_ret):
		_log.error("Failed to copy active session info: result_code=%s" % EOS.result_str(info_ret))
		return info_ret.result_code
	var info: Dictionary = info_ret.active_session_info
	state = info.state
	var details: Dictionary = info.session_details
	if session_id == "" or details.owner_user_id == HUtil._local_user_id():
		_set_info(details)

	registered_players.clear()
	for product_user_id: String in active.get_all_registered_players():
		if product_user_id != "":
			registered_players.append(product_user_id)
	if is_owner():
		open_slots = maxi(0, max_players - registered_players.size())
	return EOS.Result.Success


func _set_info(info: Dictionary) -> void:
	session_id = info.session_id
	host_address = info.host_address
	open_slots = info.num_open_public_connections
	owner_product_user_id = info.owner_user_id
	owner_server_client_id = info.owner_server_client_id
	var settings: Dictionary = info.settings
	bucket_id = settings.bucket_id
	max_players = settings.num_public_connections
	allow_join_in_progress = settings.allow_join_in_progress
	permission_level = settings.permission_level
	allow_invites = settings.invites_allowed
	sanctions_enabled = settings.sanctions_enabled
	_known_allowed_platform_ids = settings.allowed_platform_ids.duplicate()
	allowed_platform_ids = settings.allowed_platform_ids.duplicate()


func _refresh_async() -> EOS.Result:
	if session_id == "":
		return EOS.Result.InvalidState
	_log.debug("Refreshing session: session_id=%s" % session_id)
	var search_opts := EOS.Sessions.CreateSessionSearchOptions.new()
	search_opts.max_search_results = 1
	var search_ret: Dictionary = EOS.Sessions.SessionsInterface.create_session_search(search_opts)
	if not EOS.is_success(search_ret):
		_log.error("Failed to create session search: result_code=%s" % EOS.result_str(search_ret))
		return search_ret.result_code
	var search: EOSGSessionSearch = search_ret.session_search
	var id_opts := EOS.Sessions.SessionSearchSetSessionIdOptions.new()
	id_opts.session_id = session_id
	search.set_session_id(id_opts)
	var find_ret: Dictionary = await search.find(EOS.Sessions.SessionSearchFindOptions.new()).completed
	if not EOS.is_success(find_ret):
		_log.error("Failed to find session: result_code=%s" % EOS.result_str(find_ret))
		return find_ret.result_code
	if search.get_search_result_count() == 0:
		_log.error("Failed to find session: a search by its id found none")
		return EOS.Result.NotFound
	var copy_opts := EOS.Sessions.SessionSearchCopySearchResultByIndexOptions.new()
	copy_opts.session_index = 0
	var copy_ret: Dictionary = search.copy_search_result_by_index(copy_opts)
	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy session search result: result_code=%s" % EOS.result_str(copy_ret))
		return copy_ret.result_code
	var res := _init_from_details(copy_ret.session_details)
	if res != EOS.Result.Success:
		return res
	if is_active():
		_refresh_active()
	updated.emit()
	return EOS.Result.Success


func _update_async() -> EOS.Result:
	var res: EOS.Result = await _send_update_async()
	if res != EOS.Result.Success:
		allowed_platform_ids = _known_allowed_platform_ids.duplicate()
		if _has_rejected_platform_ids():
			_log.error("EOS keeps platform ids it rejected in its copy of the session and sends them with every later update, so this session can't be updated any more: destroy it and create a new one")
	return res


func _has_rejected_platform_ids() -> bool:
	if not is_active():
		return false
	var opts := EOS.Sessions.CopyActiveSessionHandleOptions.new()
	opts.session_name = session_name
	var ret: Dictionary = EOS.Sessions.SessionsInterface.copy_active_session_handle(opts)
	if not EOS.is_success(ret):
		return false
	var info_ret: Dictionary = (ret.active_session as EOSGActiveSession).copy_info()
	if not EOS.is_success(info_ret):
		return false
	for platform_id: Variant in info_ret.active_session_info.session_details.settings.allowed_platform_ids:
		if not platform_id in _known_allowed_platform_ids:
			return true
	return false


func _send_update_async() -> EOS.Result:
	if not is_active():
		return EOS.Result.InvalidState
	if not is_owner():
		_log.error("Failed to update session: only the owner can update it")
		_restore_settings()
		_attributes_to_add.clear()
		_attributes_to_remove.clear()
		return EOS.Result.SessionsNoPermission
	for platform_id: Variant in _known_allowed_platform_ids:
		if not platform_id in allowed_platform_ids:
			_log.error("Failed to update session: platforms can't be removed from allowed_platform_ids after the session is created")
			return EOS.Result.InvalidParameters
	var added_platform_ids: Array = []
	for platform_id: Variant in allowed_platform_ids:
		if not platform_id in _known_allowed_platform_ids and not platform_id in added_platform_ids:
			added_platform_ids.append(platform_id)
	_log.debug("Updating session: session_name=%s" % session_name)
	var mod_opts := EOS.Sessions.UpdateSessionModificationOptions.new()
	mod_opts.session_name = session_name
	var mod_ret: Dictionary = EOS.Sessions.SessionsInterface.update_session_modification(mod_opts)
	if not EOS.is_success(mod_ret):
		_log.error("Failed to create session modification: result_code=%s" % EOS.result_str(mod_ret))
		return mod_ret.result_code
	var mod: EOSGSessionModification = mod_ret.session_modification

	var res := _apply_settings(mod, {
		bucket_id = bucket_id,
		max_players = max_players,
		permission_level = permission_level,
		allow_join_in_progress = allow_join_in_progress,
		allow_invites = allow_invites,
		host_address = host_address,
		allowed_platform_ids = added_platform_ids,
	})
	if res != EOS.Result.Success:
		return res

	var sent_attributes: Dictionary = _attributes_to_add.duplicate()
	var sent_removals: Array[String] = _attributes_to_remove.duplicate()
	res = _apply_attribute_changes(mod, sent_attributes, sent_removals)
	if res != EOS.Result.Success:
		return res

	var update_opts := EOS.Sessions.UpdateSessionOptions.new()
	update_opts.session_modification = mod
	var update_ret: Dictionary = await EOS.Sessions.SessionsInterface.update_session(update_opts).completed
	if not EOS.is_success(update_ret):
		_log.error("Failed to update session: result_code=%s" % EOS.result_str(update_ret))
		return update_ret.result_code

	_apply_sent_attributes(sent_attributes, sent_removals)
	HUtil._clear_sent_attributes(_attributes_to_add, _attributes_to_remove, sent_attributes, sent_removals)
	_refresh_active()
	updated.emit()
	return EOS.Result.Success


func _owner_write_result() -> EOS.Result:
	if is_active() and not is_owner():
		return EOS.Result.SessionsNoPermission
	return EOS.Result.Success


func _restore_settings() -> void:
	if not _session_details:
		return
	var info_ret: Dictionary = _session_details.copy_info()
	if not EOS.is_success(info_ret):
		return
	var info: Dictionary = info_ret.session_info
	var settings: Dictionary = info.settings
	host_address = info.host_address
	bucket_id = settings.bucket_id
	max_players = settings.num_public_connections
	permission_level = settings.permission_level
	allow_join_in_progress = settings.allow_join_in_progress
	allow_invites = settings.invites_allowed
	_known_allowed_platform_ids = settings.allowed_platform_ids.duplicate()
	allowed_platform_ids = settings.allowed_platform_ids.duplicate()


func _destroy_async(reason: LeaveReason, p_always_leave: bool = false) -> EOS.Result:
	if not is_active():
		return EOS.Result.InvalidState
	_log.debug("Destroying session: session_name=%s" % session_name)
	var opts := EOS.Sessions.DestroySessionOptions.new()
	opts.session_name = session_name
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.destroy_session(opts).completed
	if not EOS.is_success(ret) and not p_always_leave:
		_log.error("Failed to destroy session: result_code=%s" % EOS.result_str(ret))
		return ret.result_code
	session_name = ""
	state = EOS.Sessions.OnlineSessionState.NoSession
	registered_players.clear()
	left.emit(reason)
	return EOS.Result.Success


func _apply_settings(mod: EOSGSessionModification, settings: Dictionary) -> EOS.Result:
	var steps: Array = []
	if settings.has("bucket_id"):
		var opts := EOS.Sessions.SessionModificationSetBucketIdOptions.new()
		opts.bucket_id = settings.bucket_id
		steps.append(["bucket_id", mod.set_bucket_id(opts)])
	if settings.has("max_players"):
		var opts := EOS.Sessions.SessionModificationSetMaxPlayersOptions.new()
		opts.max_players = settings.max_players
		steps.append(["max_players", mod.set_max_players(opts)])
	if settings.has("permission_level"):
		var opts := EOS.Sessions.SessionModificationSetPermissionLevelOptions.new()
		opts.permission_level = settings.permission_level
		steps.append(["permission_level", mod.set_permission_level(opts)])
	if settings.has("allow_join_in_progress"):
		var opts := EOS.Sessions.SessionModificationSetJoinInProgressAllowedOptions.new()
		opts.allow_join_in_progress = settings.allow_join_in_progress
		steps.append(["allow_join_in_progress", mod.set_join_in_progress_allowed(opts)])
	if settings.has("allow_invites"):
		var opts := EOS.Sessions.SessionModificationSetInvitesAllowedOptions.new()
		opts.invites_allowed = settings.allow_invites
		steps.append(["allow_invites", mod.set_invites_allowed(opts)])
	if settings.get("host_address", "") != "":
		var opts := EOS.Sessions.SessionModificationSetHostAddressOptions.new()
		opts.host_address = settings.host_address
		steps.append(["host_address", mod.set_host_address(opts)])
	if not settings.get("allowed_platform_ids", []).is_empty():
		var opts := EOS.Sessions.SessionModificationSetAllowedPlatformIdsOptions.new()
		opts.allowed_platform_ids = settings.allowed_platform_ids
		steps.append(["allowed_platform_ids", mod.set_allowed_platform_ids(opts)])
	for step: Array in steps:
		if step[1] != EOS.Result.Success:
			_log.error("Failed to set %s on session modification: result_code=%s" % [step[0], EOS.result_str(step[1])])
			return step[1]
	return EOS.Result.Success


func _apply_attribute_changes(mod: EOSGSessionModification, to_add: Dictionary, to_remove: Array[String]) -> EOS.Result:
	for attr: Dictionary in to_add.values():
		var add_opts := EOS.Sessions.SessionModificationAddAttributeOptions.new()
		add_opts.key = attr.key
		add_opts.value = attr.value
		add_opts.value_type = HUtil._attribute_type(attr.value)
		add_opts.advertisement_type = attr.advertisement_type
		var add_res: EOS.Result = mod.add_attribute(add_opts)
		if add_res != EOS.Result.Success:
			_log.error("Failed to add attribute on session modification: result_code=%s, key=%s" % [EOS.result_str(add_res), attr.key])
			return add_res
	for key: String in to_remove:
		if get_attribute(key).is_empty():
			continue
		var remove_opts := EOS.Sessions.SessionModificationRemoveAttributeOptions.new()
		remove_opts.key = key
		var remove_res: EOS.Result = mod.remove_attribute(remove_opts)
		if remove_res != EOS.Result.Success:
			_log.error("Failed to remove attribute on session modification: result_code=%s, key=%s" % [EOS.result_str(remove_res), key])
			return remove_res
	return EOS.Result.Success


func _apply_sent_attributes(sent: Dictionary, removals: Array[String]) -> void:
	var kept: Array[Dictionary] = []
	for attr: Dictionary in attributes:
		var upper_key: String = attr.key.to_upper()
		if not sent.has(upper_key) and not upper_key in removals:
			kept.append(attr)
	for attr: Dictionary in sent.values():
		kept.append(attr.duplicate())
	attributes = kept

#endregion
