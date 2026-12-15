## Autoload that creates, searches and joins lobbies, which it returns as [HLobby] objects, and handles lobby invites.
extends Node


#region Signals

## Emitted when the local user receives a lobby invite.[br]
## [param invite_id] is passed to [method join_by_invite_async] or [method get_lobby_by_invite_id].[br]
## [param sender_product_user_id] is the product user id of the player who sent the invite.[br]
## An invite sent within about a second of sign-in, before EOS has started delivering notifications to this player, is stored without emitting this signal, so also call [method query_invites_async] after sign-in.
signal lobby_invite_received(invite_id: String, sender_product_user_id: String)

## Emitted when the local player accepts a lobby invite in the Epic social overlay, or clicks Join on a friend who is in a lobby.[br]
## [param lobby] is the lobby to join, like a search result: pass it to [method join_async]. HLobbies doesn't join it on its own, so the game can first leave its current lobby or match, or ask the player.[br]
## [param invite_id] is the id of the accepted invite, or empty when the player clicked Join.
signal join_requested(lobby: HLobby, invite_id: String)

#endregion


#region Public vars

## Read-only. Result of the last call on HLobbies that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

## The maximum number of lobbies to return in search calls.[br]
## Except for [method create_search] and [method search_async]
var max_search_results: int = 25

## Whether lobbies the player creates or joins show in their Epic presence. Used only when the player has an Epic account (see [method HAuth.has_epic_account]): a player without one is never in a presence lobby, so they can be in several lobbies at once. A player with one can be in only one presence lobby at a time.
var presence_enabled: bool = true

## Local RTC options for the lobby[br]
## (Optional) You can override any of the below keys.[br]
## A [Dictionary] with keys:[br]
## - flags: A bitwise-or union of [enum EOS.RTC.JoinRoomFlags][br]
## - use_manual_audio_input: [bool][br]
## - use_manual_audio_output: [bool][br]
## - local_audio_device_input_starts_muted: [bool]
var local_rtc_options: Dictionary = {
	flags = EOS.RTC.JoinRoomFlags.EnableDataChannel
}

#endregion


#region Private vars 

const _MEMBER_INFO_BATCH_SIZE := 128
const _MAX_LOBBY_MEMBERS := 64
const _LOBBY_SETTING_KEYS: Array[String] = ["max_players", "max_members", "bucket_id", "permission_level", "allow_invites", "presence_enabled", "allow_join_by_id", "rtc_room_enabled", "allow_host_migration", "rejoin_after_kick_requires_invite", "allowed_platform_ids", "attributes", "member_attributes"]

var _log := HLog.logger("HLobbies")

var _lobbies: Dictionary = {}
var _member_infos: Dictionary = {}
var _member_info_queue: Array[String] = []
var _member_info_in_flight: Dictionary = {}
var _member_info_lobbies: Array[WeakRef] = []
var _member_info_flush_queued := false
var _ui_event_ids: Dictionary = {}

#endregion


#region Built-in methods

func _ready() -> void:
	var auth: Node = HUtil._autoload(^"/root/HAuth")
	auth.logged_out.connect(_on_logged_out)
	auth.display_name_changed.connect(_on_display_name_changed)
	IEOS.lobby_interface_lobby_invite_received.connect(_on_lobby_invite_received)
	IEOS.lobby_interface_lobby_invite_accepted.connect(_on_lobby_invite_accepted)
	IEOS.lobby_interface_join_lobby_accepted.connect(_on_join_lobby_accepted)

#endregion


#region Public methods

## Create a new lobby and join it. Returns [HLobby] or [code]null[/code].[br]
## [param settings] is a [Dictionary] with any of these keys, or an [code]EOS.Lobby.CreateLobbyOptions[/code] passed to the SDK as is:[br]
## - max_players: [int], the most members the lobby allows, 1 to 64 (default [code]4[/code]). [code]max_members[/code] is a deprecated name for it[br]
## - bucket_id: [String], used to find the lobby with [method search_by_bucket_id_async], not empty (default [code]"default"[/code])[br]
## - permission_level: [enum EOS.Lobby.LobbyPermissionLevel] (default [code]PublicAdvertised[/code])[br]
## - allow_invites: [bool] (default [code]true[/code])[br]
## - presence_enabled: [bool], show the lobby in the player's Epic presence (default [member presence_enabled] when the player has an Epic account, else [code]false[/code])[br]
## - allow_join_by_id: [bool], let [method join_by_id_async] join an [code]InviteOnly[/code] lobby, e.g. to support a platform's own invites (default [code]false[/code]). It doesn't keep players out of other lobbies: EOS lets anyone with the id join a lobby that isn't [code]InviteOnly[/code].[br]
## - rtc_room_enabled: [bool], create a voice and data room for the lobby, joined with [member local_rtc_options] (default [code]false[/code])[br]
## - allow_host_migration: [bool] (default [code]true[/code])[br]
## - rejoin_after_kick_requires_invite: [bool] (default [code]false[/code])[br]
## - allowed_platform_ids: [Array] of [int] (default empty, every platform)[br]
## - attributes: [Dictionary] of public lobby attributes, key to value ([bool], [int], [float] or [String])[br]
## - member_attributes: [Dictionary] of public attributes for the local member, key to value[br]
## The attributes are set right after the lobby is created, so the returned lobby has them. An attribute with an empty key or a value of another type fails with [code]EOS.Result.InvalidParameters[/code] before the lobby is created. If EOS rejects one, e.g. a key longer than 64 characters, the lobby is destroyed and [code]null[/code] is returned.[br]
## Example: [code]await HLobbies.create_lobby_async({max_players = 2, bucket_id = "deathmatch", attributes = {map = "desert"}})[/code]
func create_lobby_async(settings: Variant = {}) -> HLobby:
	if not HUtil._check_ready(self, "HLobbies.create_lobby_async"):
		return null
	return await _create_lobby_async(settings, "HLobbies.create_lobby_async")


## Returns the lobbies the local player created or joined through [HLobbies] and is still in. A lobby is forgotten when it emits [signal HLobby.left].[br]
## It returns the same [HLobby] objects the create and join calls returned, so a game can drop its own reference and get the lobby back here.
func get_joined_lobbies() -> Array[HLobby]:
	var lobbies: Array[HLobby] = []
	for lobby: HLobby in _lobbies.values():
		lobbies.append(lobby)
	return lobbies


## Returns the lobby with [param lobby_id] that the local player created or joined and is still in, or [code]null[/code]. See [method get_joined_lobbies].
func get_lobby(lobby_id: String) -> HLobby:
	return _lobbies.get(lobby_id)


## Join a lobby by its id, without a search. EOS allows it for any lobby that isn't [code]InviteOnly[/code], and for an [code]InviteOnly[/code] lobby only when it was created with [code]allow_join_by_id[/code]; otherwise it fails with [code]EOS.Result.LobbyNoPermission[/code].[br]
## Returns [HLobby] or [code]null[/code]
func join_by_id_async(lobby_id: String) -> HLobby:
	if not HUtil._check_ready(self, "HLobbies.join_by_id_async"):
		return null
	_log.debug("Joining lobby by id: lobby_id=%s" % lobby_id)

	var opts := EOS.Lobby.JoinLobbyByIdOptions.new()
	opts.lobby_id = lobby_id
	opts.presence_enabled = presence_enabled and HUtil._has_epic_account()
	opts.local_rtc_options = local_rtc_options
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.join_lobby_by_id(opts).completed
	_acknowledge_join(lobby_id, ret.result_code)
	if not EOS.is_success(ret):
		HUtil._report_result(self, "HLobbies.join_by_id_async", ret.result_code)
		return null

	_log.debug("Lobby joined: lobby_id=%s" % lobby_id)

	var lobby := HLobby.new()
	lobby._init_from_id(lobby_id)
	lobby._apply_local_rtc_options(opts.local_rtc_options)
	_track(lobby)
	HUtil._report_result(self, "HLobbies.join_by_id_async", EOS.Result.Success)
	return lobby


## Join an existing lobby e.g. one returned from search. 
## Returns [HLobby] or [code]null[/code]
func join_async(lobby: HLobby) -> HLobby:
	if not HUtil._check_ready(self, "HLobbies.join_async"):
		return null
	return await _join_async(lobby, "HLobbies.join_async")


## Query the lobby invites the local user has received.[br]
## Call it after sign-in: an invite sent before sign-in or within about a second of it is stored without emitting [signal lobby_invite_received]. Such an invite can take several seconds to show up here, so call it again later too, e.g. when showing the player their invites.[br]
## Returns an [Array] of invite ids ([String]), empty on failure
func query_invites_async() -> Array[String]:
	if not HUtil._check_ready(self, "HLobbies.query_invites_async"):
		return []
	_log.debug("Querying lobby invites...")
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.query_invites(EOS.Lobby.QueryInvitesOptions.new()).completed
	if not EOS.is_success(ret):
		HUtil._report_result(self, "HLobbies.query_invites_async", ret.result_code)
		return []

	var invite_ids: Array[String] = []
	invite_ids.assign(Array(EOS.Lobby.LobbyInterface.get_all_invite_ids(EOS.Lobby.GetAllInviteIdsOptions.new())))

	_log.debug("Found lobby invites: count=%s" % invite_ids.size())
	HUtil._report_result(self, "HLobbies.query_invites_async", EOS.Result.Success)
	return invite_ids


## Get the lobby an invite is for, without joining it, like a search result. Use [method join_async] or [method join_by_invite_async] to join it.[br]
## Returns [HLobby] or [code]null[/code]
func get_lobby_by_invite_id(invite_id: String) -> HLobby:
	if not HUtil._check_ready(self, "HLobbies.get_lobby_by_invite_id"):
		return null
	return _get_lobby_by_invite_id(invite_id, "HLobbies.get_lobby_by_invite_id")


## Join the lobby an invite is for, e.g. one from [signal lobby_invite_received] or [method query_invites_async].[br]
## Returns [HLobby] or [code]null[/code]
func join_by_invite_async(invite_id: String) -> HLobby:
	if not HUtil._check_ready(self, "HLobbies.join_by_invite_async"):
		return null
	_log.debug("Joining lobby by invite: invite_id=%s" % invite_id)
	var lobby := _get_lobby_by_invite_id(invite_id, "HLobbies.join_by_invite_async")
	if not lobby:
		return null
	return await _join_async(lobby, "HLobbies.join_by_invite_async")


## Decline a lobby invite, e.g. one from [signal lobby_invite_received] or [method query_invites_async]. EOS deletes it, so [method query_invites_async] no longer returns it.[br]
## Returns [code]true[/code] if it worked, [code]false[/code] with [code]EOS.Result.InvalidParameters[/code] if [param invite_id] is empty, or with the EOS result, e.g. [code]EOS.Result.NotFound[/code] for an invite EOS doesn't know.
func reject_invite_async(invite_id: String) -> bool:
	if not HUtil._check_ready(self, "HLobbies.reject_invite_async"):
		return false
	if invite_id == "":
		return HUtil._report_problem(self, "HLobbies.reject_invite_async", EOS.Result.InvalidParameters, "invite_id is empty")
	_log.debug("Rejecting lobby invite: invite_id=%s" % invite_id)
	var opts := EOS.Lobby.RejectInviteOptions.new()
	opts.invite_id = invite_id
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.reject_invite(opts).completed
	return HUtil._report_result(self, "HLobbies.reject_invite_async", ret.result_code)


## Search for the public lobbies the player [param product_user_id] is in.[br]
## Returns an [Array] of [HLobby], empty if none match or the search failed. Fails with [code]EOS.Result.InvalidParameters[/code] when [param product_user_id] is not a product user id
func search_by_product_user_id_async(product_user_id: String) -> Array[HLobby]:
	if not HUtil._check_ready(self, "HLobbies.search_by_product_user_id_async") or not HUtil._check_product_user_ids(self, "HLobbies.search_by_product_user_id_async", PackedStringArray([product_user_id])):
		return []
	_log.debug("Searching for lobbies by product user id: product_user_id=%s" % product_user_id)
	var opts := EOS.Lobby.CreateLobbySearchOptions.new()
	opts.max_results = max_search_results
	
	var search: EOSGLobbySearch = _create_search(opts, "HLobbies.search_by_product_user_id_async")
	if not search:
		return []
	
	var target_opts := EOS.Lobby.LobbySearchSetTargetUserIdOptions.new()
	target_opts.target_user_id = product_user_id
	search.set_target_user_id(target_opts)

	return await _search_async(search, "HLobbies.search_by_product_user_id_async")



## Search for public lobbies with the given attributes, all of which must match.[br]
## [param attributes] takes the same form as the [code]attributes[/code] setting of [method create_lobby_async], attribute key to value ([bool], [int], [float] or [String]), each compared with [code]Equal[/code]: [code]{map = "desert", mode = "ranked"}[/code].[br]
## For another comparison, pass a filter [Dictionary] with the keys [code]key[/code], [code]value[/code] and [code]comparison[/code] ([enum EOS.ComparisonOp], default [code]Equal[/code]), or an [Array] of such filters and attribute Dictionaries: [code][{key = "level", value = 10, comparison = EOS.ComparisonOp.GreaterThanOrEqual}][/code]. A Dictionary with a [code]key[/code] entry is read as a filter, so an attribute named [code]key[/code] needs the filter form.[br]
## Fails with [code]EOS.Result.InvalidParameters[/code] for an empty or malformed filter. Returns an [Array] of [HLobby], empty if none match or the search failed
func search_by_attribute_async(attributes: Variant) -> Array[HLobby]:
	if not HUtil._check_ready(self, "HLobbies.search_by_attribute_async"):
		return []
	return await _search_by_attribute_async(attributes, "HLobbies.search_by_attribute_async")


## Search for a lobby by its id. Returns an [Array] with at most one [HLobby], empty if none match or the search failed. A lobby that doesn't exist is no match: [member last_result] is [code]EOS.Result.Success[/code]
func search_by_lobby_id_async(lobby_id: String) -> Array[HLobby]:
	if not HUtil._check_ready(self, "HLobbies.search_by_lobby_id_async"):
		return []
	return await _search_by_lobby_id_async(lobby_id, "HLobbies.search_by_lobby_id_async")


## Search for lobbies in a bucket, set with the [code]bucket_id[/code] setting of [method create_lobby_async].[br]
## Returns an [Array] of [HLobby], empty if none match or the search failed. Fails with [code]EOS.Result.InvalidParameters[/code] when [param bucket_id] is empty, as no lobby has an empty bucket id
func search_by_bucket_id_async(bucket_id: String) -> Array[HLobby]:
	if not HUtil._check_ready(self, "HLobbies.search_by_bucket_id_async"):
		return []
	if bucket_id.is_empty():
		HUtil._report_problem(self, "HLobbies.search_by_bucket_id_async", EOS.Result.InvalidParameters, "bucket_id is empty")
		return []
	_log.debug("Searching for lobbies by bucket id: bucket_id=%s" % bucket_id)
	return await _search_by_attribute_async({
		key = EOS.Lobby.SEARCH_BUCKET_ID,
		value = bucket_id,
		comparison = EOS.ComparisonOp.Equal
	}, "HLobbies.search_by_bucket_id_async")


## (Advanced) Create a new lobby search. Returns [EOSGLobbySearch] or [code]null[/code]. Use [method search_async] to perform the search.
func create_search(opts: EOS.Lobby.CreateLobbySearchOptions) -> EOSGLobbySearch:
	if not HUtil._check_ready(self, "HLobbies.create_search"):
		return null
	return _create_search(opts, "HLobbies.create_search")


## (Advanced) Perform the lobby search. Returns an [Array] of [HLobby], empty if none match or the search failed, with [code]EOS.Result.InvalidParameters[/code] when [param lobby_search] is [code]null[/code]
func search_async(lobby_search: EOSGLobbySearch) -> Array[HLobby]:
	if not HUtil._check_ready(self, "HLobbies.search_async"):
		return []
	return await _search_async(lobby_search, "HLobbies.search_async")

#endregion


#region Private methods

func _create_lobby_async(settings: Variant, operation: String) -> HLobby:
	var ret: Dictionary = await _try_create_lobby_async(settings)
	HUtil._report_result(self, operation, ret.result_code)
	return ret.lobby


func _try_create_lobby_async(settings: Variant) -> Dictionary:
	var opts: EOS.Lobby.CreateLobbyOptions
	var attributes: Dictionary = {}
	var member_attributes: Dictionary = {}
	if settings is EOS.Lobby.CreateLobbyOptions:
		opts = settings
	elif settings is Dictionary:
		opts = _lobby_options_from_settings(settings)
		if opts == null:
			return {result_code = EOS.Result.InvalidParameters, lobby = null}
		attributes = settings.get("attributes", {})
		member_attributes = settings.get("member_attributes", {})
	else:
		_log.error("Failed to create lobby: settings must be a Dictionary or EOS.Lobby.CreateLobbyOptions")
		return {result_code = EOS.Result.InvalidParameters, lobby = null}
	var max_name := "max_players" if settings is Dictionary else "max_lobby_members"
	if opts.max_lobby_members < 1 or opts.max_lobby_members > _MAX_LOBBY_MEMBERS:
		_log.error("Failed to create lobby: %s must be 1 to %d, got %d" % [max_name, _MAX_LOBBY_MEMBERS, opts.max_lobby_members])
		return {result_code = EOS.Result.InvalidParameters, lobby = null}
	if opts.bucket_id.is_empty():
		_log.error("Failed to create lobby: bucket_id is empty")
		return {result_code = EOS.Result.InvalidParameters, lobby = null}

	_log.debug("Creating lobby...")
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.create_lobby(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to create lobby: %s" % EOS.result_str(ret))
		return {result_code = ret.result_code, lobby = null}

	_log.debug("Lobby created: lobby_id=%s" % ret.lobby_id)

	var lobby := HLobby.new()
	lobby._init_from_id(ret.lobby_id)
	if opts.enable_rtc_room:
		lobby._apply_local_rtc_options(opts.local_rtc_options)
	if attributes.is_empty() and member_attributes.is_empty():
		_track(lobby)
		return {result_code = EOS.Result.Success, lobby = lobby}

	var update_result: EOS.Result = EOS.Result.Success
	for key: Variant in attributes:
		lobby._queue_attribute(lobby._attributes_to_add, lobby._attributes_to_remove, str(key), attributes[key], EOS.Lobby.LobbyAttributeVisibility.Public, "HLobbies.create_lobby_async")
	for key: Variant in member_attributes:
		if update_result == EOS.Result.Success:
			update_result = lobby._set_current_member_attribute(str(key), member_attributes[key], EOS.Lobby.LobbyAttributeVisibility.Public, "HLobbies.create_lobby_async")
	if update_result == EOS.Result.Success:
		update_result = await lobby._update_async()
	if update_result != EOS.Result.Success:
		_log.error("Failed to set the attributes of the new lobby, destroying it: result_code=%s" % EOS.result_str(update_result))
		var destroy_opts := EOS.Lobby.DestroyLobbyOptions.new()
		destroy_opts.lobby_id = lobby.lobby_id
		await EOS.Lobby.LobbyInterface.destroy_lobby(destroy_opts).completed
		lobby.lobby_id = ""
		lobby._disconnect_from_signals()
		return {result_code = update_result, lobby = null}

	_track(lobby)
	return {result_code = EOS.Result.Success, lobby = lobby}


func _lobby_options_from_settings(settings: Dictionary) -> EOS.Lobby.CreateLobbyOptions:
	for key: Variant in settings:
		if not str(key) in _LOBBY_SETTING_KEYS:
			_log.error("Failed to create lobby: unknown setting %s" % str(key))
			return null
	for key: String in ["attributes", "member_attributes"]:
		if not settings.get(key, {}) is Dictionary:
			_log.error("Failed to create lobby: %s must be a Dictionary" % key)
			return null
	var problem := HUtil._attributes_problem(settings.get("attributes", {}))
	if problem.is_empty():
		problem = HUtil._attributes_problem(settings.get("member_attributes", {}), "member attribute")
	if not problem.is_empty():
		_log.error("Failed to create lobby: %s" % problem)
		return null

	var opts := EOS.Lobby.CreateLobbyOptions.new()
	opts.max_lobby_members = settings.get("max_players", settings.get("max_members", 4))
	opts.bucket_id = settings.get("bucket_id", "default")
	opts.permission_level = settings.get("permission_level", EOS.Lobby.LobbyPermissionLevel.PublicAdvertised)
	opts.allow_invites = settings.get("allow_invites", true)
	opts.presence_enabled = settings.get("presence_enabled", presence_enabled and HUtil._has_epic_account())
	opts.enable_join_by_id = settings.get("allow_join_by_id", false)
	opts.enable_rtc_room = settings.get("rtc_room_enabled", false)
	if opts.enable_rtc_room:
		opts.local_rtc_options = local_rtc_options
	opts.disable_host_migration = not settings.get("allow_host_migration", true)
	opts.rejoin_after_kick_requires_invite = settings.get("rejoin_after_kick_requires_invite", false)
	opts.allowed_platform_ids = settings.get("allowed_platform_ids", [])
	return opts


func _search_by_lobby_id_async(lobby_id: String, operation: String) -> Array[HLobby]:
	return _reported_lobbies(await _try_search_by_lobby_id_async(lobby_id), operation)


func _try_search_by_lobby_id_async(lobby_id: String) -> Dictionary:
	_log.debug("Searching for lobbies by lobby id: lobby_id=%s" % lobby_id)
	var opts := EOS.Lobby.CreateLobbySearchOptions.new()
	opts.max_results = max_search_results

	var create_ret: Dictionary = _try_create_search(opts)
	if not EOS.is_success(create_ret):
		return _no_lobbies(create_ret.result_code)
	var search: EOSGLobbySearch = create_ret.lobby_search

	var lobby_id_opts := EOS.Lobby.LobbySearchSetLobbyIdOptions.new()
	lobby_id_opts.lobby_id = lobby_id
	search.set_lobby_id(lobby_id_opts)

	return await _try_search_async(search)


func _search_by_attribute_async(attributes: Variant, operation: String) -> Array[HLobby]:
	return _reported_lobbies(await _try_search_by_attribute_async(attributes), operation)


func _try_search_by_attribute_async(attributes: Variant) -> Dictionary:
	var filters := HUtil._search_filters(attributes)
	if filters.is_empty():
		_log.error("Failed to search for lobbies: the attributes must be a Dictionary of attribute values or search filters, or an Array of them")
		return _no_lobbies(EOS.Result.InvalidParameters)
	_log.debug("Searching for lobbies by attributes: attributes=%s" % str(filters))
	var opts := EOS.Lobby.CreateLobbySearchOptions.new()
	opts.max_results = max_search_results

	var create_ret: Dictionary = _try_create_search(opts)
	if not EOS.is_success(create_ret):
		return _no_lobbies(create_ret.result_code)
	var search: EOSGLobbySearch = create_ret.lobby_search

	for attr: Dictionary in filters:
		var param_res := HUtil._set_search_parameter(search, EOS.Lobby.LobbySearchSetParameterOptions, attr)
		if param_res != EOS.Result.Success:
			_log.error("Failed to set lobby search parameter: result_code=%s, key=%s" % [EOS.result_str(param_res), attr.key])
			return _no_lobbies(param_res)

	return await _try_search_async(search)


func _create_search(opts: EOS.Lobby.CreateLobbySearchOptions, operation: String) -> EOSGLobbySearch:
	if opts == null:
		_log.error("Failed to create lobby search: opts is null")
		HUtil._report_result(self, operation, EOS.Result.InvalidParameters)
		return null
	var create_ret: Dictionary = _try_create_search(opts)
	HUtil._report_result(self, operation, create_ret.result_code)
	return create_ret.get("lobby_search")


func _try_create_search(opts: EOS.Lobby.CreateLobbySearchOptions) -> Dictionary:
	_log.debug("Creating lobby search...")
	var create_ret: Dictionary = EOS.Lobby.LobbyInterface.create_lobby_search(opts)
	if not EOS.is_success(create_ret):
		_log.error("Failed to create lobby search: result_code=%s" % EOS.result_str(create_ret))
	return create_ret


func _search_async(lobby_search: EOSGLobbySearch, operation: String) -> Array[HLobby]:
	return _reported_lobbies(await _try_search_async(lobby_search), operation)


func _try_search_async(lobby_search: EOSGLobbySearch) -> Dictionary:
	if not lobby_search:
		_log.error("Failed to search for lobbies: lobby_search is null")
		return _no_lobbies(EOS.Result.InvalidParameters)
	_log.debug("Searching for lobbies...")

	var find_opts := EOS.Lobby.LobbySearchFindOptions.new()
	find_opts.local_user_id = HUtil._local_user_id()
	var search_ret: Dictionary = await lobby_search.find(find_opts).completed
	if search_ret.result_code == EOS.Result.NotFound:
		_log.debug("Found no lobbies")
		return _no_lobbies(EOS.Result.Success)
	if not EOS.is_success(search_ret):
		_log.error("Failed to search for lobbies: result_code=%s" % EOS.result_str(search_ret))
		return _no_lobbies(search_ret.result_code)

	var lobbies: Array[HLobby] = []
	for lobby_details: EOSGLobbyDetails in lobby_search.copy_all_search_results():
		var lobby := HLobby.new()
		lobby._init_from_details(lobby_details)
		lobbies.append(lobby)
	_log.debug("Found lobbies: count=%s" % lobbies.size())

	return {result_code = EOS.Result.Success, lobbies = lobbies}


func _no_lobbies(result_code: EOS.Result) -> Dictionary:
	var lobbies: Array[HLobby] = []
	return {result_code = result_code, lobbies = lobbies}


func _reported_lobbies(ret: Dictionary, operation: String) -> Array[HLobby]:
	HUtil._report_result(self, operation, ret.result_code)
	return ret.lobbies


func _join_async(lobby: HLobby, operation: String) -> HLobby:
	if not lobby or not lobby._lobby_details:
		HUtil._report_problem(self, operation, EOS.Result.InvalidParameters, "lobby must be an HLobby from a search or an invite")
		return null
	_log.debug("Joining lobby...")

	var opts := EOS.Lobby.JoinLobbyOptions.new()
	opts.lobby_details = lobby._lobby_details
	opts.presence_enabled = presence_enabled and HUtil._has_epic_account()
	opts.local_rtc_options = local_rtc_options
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.join_lobby(opts).completed
	_acknowledge_join(lobby.lobby_id, ret.result_code)
	if not EOS.is_success(ret):
		HUtil._report_result(self, operation, ret.result_code)
		return null
	
	_log.debug("Lobby joined: lobby_id=%s" % ret.lobby_id)

	var new_lobby := HLobby.new()
	new_lobby._init_from_id(ret.lobby_id)
	new_lobby._apply_local_rtc_options(opts.local_rtc_options)
	_track(new_lobby)
	HUtil._report_result(self, operation, EOS.Result.Success)
	return new_lobby


func _get_lobby_by_invite_id(invite_id: String, operation: String) -> HLobby:
	var opts := EOS.Lobby.CopyLobbyDetailsHandleByInviteIdOptions.new()
	opts.invite_id = invite_id
	var ret: Dictionary = EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_invite_id(opts)
	if not EOS.is_success(ret):
		HUtil._report_result(self, operation, ret.result_code)
		return null

	var lobby := HLobby.new()
	lobby._init_from_details(ret.lobby_details)
	HUtil._report_result(self, operation, EOS.Result.Success)
	return lobby


func _track(lobby: HLobby) -> void:
	if lobby.lobby_id == "":
		return
	_lobbies[lobby.lobby_id] = lobby
	lobby.left.connect(_on_lobby_left.bind(lobby.lobby_id, weakref(lobby)))


func _on_lobby_left(_reason: HLobby.LeaveReason, lobby_id: String, lobby_ref: WeakRef) -> void:
	if _lobbies.get(lobby_id) == lobby_ref.get_ref():
		_lobbies.erase(lobby_id)


func _fill_member_info(lobby: HLobby) -> void:
	if not HUtil._is_logged_in():
		return

	var waiting := false
	for member: HLobbyMember in lobby.members:
		var puid: String = member.product_user_id
		if not puid:
			continue
		_set_member_display_name(member, member.display_name)
		if _member_infos.has(puid):
			_apply_member_info(member)
			continue
		waiting = true
		if not _member_info_in_flight.has(puid) and not _member_info_queue.has(puid):
			_member_info_queue.append(puid)

	if not waiting:
		return
	if not _member_info_lobbies.any(func(ref: WeakRef) -> bool: return ref.get_ref() == lobby):
		_member_info_lobbies.append(weakref(lobby))
	if _member_info_queue.size() > 0 and not _member_info_flush_queued:
		_member_info_flush_queued = true
		_flush_member_info_queue.call_deferred()


func _flush_member_info_queue() -> void:
	_member_info_flush_queued = false
	while _member_info_queue.size() > 0:
		var batch: Array[String] = _member_info_queue.slice(0, _MEMBER_INFO_BATCH_SIZE)
		_member_info_queue = _member_info_queue.slice(_MEMBER_INFO_BATCH_SIZE)
		_query_member_info_async(batch)


func _query_member_info_async(product_user_ids: Array[String]) -> void:
	_log.debug("Querying lobby member info: count=%d" % product_user_ids.size())
	for puid: String in product_user_ids:
		_member_info_in_flight[puid] = true

	var opts := EOS.Connect.QueryProductUserIdMappingsOptions.new()
	opts.local_user_id = HUtil._local_user_id()
	opts.product_user_ids = product_user_ids
	var ret: Dictionary = await EOS.Connect.ConnectInterface.query_product_user_id_mappings(opts).completed

	for puid: String in product_user_ids:
		_member_info_in_flight.erase(puid)
	if ret.result_code == EOS.Result.Canceled or opts.local_user_id != HUtil._local_user_id():
		_log.debug("Dropped lobby member info queried before a logout: result_code=%s" % EOS.result_str(ret))
		return
	if EOS.is_success(ret):
		for puid: String in product_user_ids:
			_member_infos[puid] = _copy_member_info(puid)
	else:
		_log.error("Failed to query lobby member info: result_code=%s" % EOS.result_str(ret))

	_update_member_info_lobbies()


func _copy_member_info(product_user_id: String) -> Dictionary:
	var info: Dictionary = {epic_account_id = "", display_name = ""}

	var epic_opts := EOS.Connect.CopyProductUserExternalAccountByAccountTypeOptions.new()
	epic_opts.target_user_id = product_user_id
	epic_opts.account_id_type = EOS.ExternalAccountType.Epic
	var epic_ret: Dictionary = EOS.Connect.ConnectInterface.copy_product_user_external_account_by_account_type(epic_opts)
	if EOS.is_success(epic_ret) and epic_ret.external_account_info:
		var epic_acc: Dictionary = epic_ret.external_account_info
		info.epic_account_id = epic_acc.account_id if epic_acc.account_id else ""
		info.display_name = epic_acc.display_name if epic_acc.display_name else ""

	if not info.display_name:
		var user_opts := EOS.Connect.CopyProductUserInfoOptions.new()
		user_opts.target_user_id = product_user_id
		var user_ret: Dictionary = EOS.Connect.ConnectInterface.copy_product_user_info(user_opts)
		if EOS.is_success(user_ret) and user_ret.external_account_info and user_ret.external_account_info.display_name:
			info.display_name = user_ret.external_account_info.display_name

	return info


func _apply_member_info(member: HLobbyMember) -> bool:
	var info: Dictionary = _member_infos[member.product_user_id]
	var did_change: bool = member.epic_account_id != info.epic_account_id
	member.epic_account_id = info.epic_account_id
	return _set_member_display_name(member, info.display_name) or did_change


func _set_member_display_name(member: HLobbyMember, p_display_name: String) -> bool:
	var new_name := p_display_name
	var auth: Node = HUtil._autoload(^"/root/HAuth")
	if auth and member.product_user_id == auth.product_user_id and auth.display_name != "":
		new_name = auth.display_name
	if member.display_name == new_name:
		return false
	member.display_name = new_name
	return true


func _update_member_info_lobbies() -> void:
	var still_waiting: Array[WeakRef] = []
	for ref: WeakRef in _member_info_lobbies:
		var lobby: HLobby = ref.get_ref()
		if lobby == null:
			continue

		var did_change := false
		var waiting := false
		for member: HLobbyMember in lobby.members:
			var puid: String = member.product_user_id
			if _member_infos.has(puid):
				did_change = _apply_member_info(member) or did_change
			elif _member_info_in_flight.has(puid) or _member_info_queue.has(puid):
				waiting = true

		if waiting:
			still_waiting.append(ref)
		if did_change:
			lobby.lobby_updated.emit()

	_member_info_lobbies = still_waiting


func _on_lobby_invite_received(data: Dictionary) -> void:
	_log.debug("Lobby invite received: invite_id=%s" % data.invite_id)
	lobby_invite_received.emit(data.invite_id, data.target_user_id)


func _acknowledge_join(lobby_id: String, result_code: EOS.Result) -> void:
	if _ui_event_ids.has(lobby_id):
		HUtil._acknowledge_ui_event(_ui_event_ids[lobby_id], result_code)
		_ui_event_ids.erase(lobby_id)


func _on_lobby_invite_accepted(data: Dictionary) -> void:
	_log.debug("Lobby invite accepted from the overlay: invite_id=%s" % data.invite_id)
	var lobby := _get_lobby_by_invite_id(data.invite_id, "HLobbies.join_requested")
	if lobby:
		join_requested.emit(lobby, data.invite_id)


func _on_join_lobby_accepted(data: Dictionary) -> void:
	_log.debug("Lobby join accepted from the overlay")
	var opts := EOS.Lobby.CopyLobbyDetailsHandleByUiEventIdOptions.new()
	opts.ui_event_id = data.ui_event_id
	var ret: Dictionary = EOS.Lobby.LobbyInterface.copy_lobby_details_handle_by_ui_event_id(opts)
	var lobby := HLobby.new()
	var result_code: EOS.Result = ret.result_code
	if result_code == EOS.Result.Success:
		result_code = lobby._init_from_details(ret.lobby_details)
	if result_code != EOS.Result.Success:
		_log.error("Failed to copy the lobby to join from the overlay: result_code=%s" % EOS.result_str(result_code))
		HUtil._acknowledge_ui_event(data.ui_event_id, result_code)
		HUtil._report_result(self, "HLobbies.join_requested", result_code)
		return
	HUtil._report_result(self, "HLobbies.join_requested", EOS.Result.Success)
	_ui_event_ids[lobby.lobby_id] = data.ui_event_id
	join_requested.emit(lobby, "")


func _on_display_name_changed() -> void:
	if not HUtil._is_logged_in():
		return
	for lobby: HLobby in _lobbies.values():
		var member := lobby.get_current_member()
		if member == null:
			continue
		var info: Dictionary = _member_infos.get(member.product_user_id, {})
		if _set_member_display_name(member, info.get("display_name", "")):
			lobby.lobby_updated.emit()


func _on_logged_out() -> void:
	_member_infos.clear()
	_member_info_queue.clear()
	_member_info_lobbies.clear()
	for lobby_id: String in _ui_event_ids.keys():
		_acknowledge_join(lobby_id, EOS.Result.Canceled)
	for lobby: HLobby in _lobbies.values():
		_log.debug("Lost lobby on logout: lobby_id=%s" % lobby.lobby_id)
		lobby._mark_left(HLobby.LeaveReason.DISCONNECTED)
	_lobbies.clear()


func _leave_all_async() -> void:
	for lobby: HLobby in _lobbies.values():
		_log.debug("Leaving lobby on logout: lobby_id=%s" % lobby.lobby_id)
		if lobby.is_owner():
			await lobby._destroy_async(true)
		else:
			await lobby._leave_async(true)

#endregion
