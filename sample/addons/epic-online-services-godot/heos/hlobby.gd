## A lobby, returned by [HLobbies]: one the local user created or joined, which keeps itself up to date and emits signals when it changes, or a search result to join with [method HLobbies.join_async].
class_name HLobby
extends RefCounted


#region Signals

## Emitted when anything about the lobby changes, except when the local user stops being in it: see [signal left] for that.
signal lobby_updated

## Emitted once when the local user stops being in the lobby, with the [enum LeaveReason]: after [method leave_async] or [method destroy_async], when the owner kicks them, the lobby is closed, the connection to it is lost, or the local user logs out. [member lobby_id] is already empty when it is emitted
signal left(reason: LeaveReason)

## Deprecated: use [signal left] instead. Emitted when the local user is kicked, the lobby is closed or destroyed, or the connection to it is lost
signal kicked_from_lobby

## Emitted when another member is promoted to the lobby owner. Use [method get_owner] to get the new owner.
signal lobby_owner_changed

## Emitted when the current user in the lobby receives data through the RTC data channel.[br]
## [param data] is the raw bytes sent with [method rtc_send_data_raw] (use [method @GlobalScope.bytes_to_var] for [method rtc_send_data]),
## and [param participant_id] is the product user id of the member who sent it.
signal rtc_data_received(data: PackedByteArray, participant_id: String)

#endregion


#region Enums

## Why the local user stopped being in the lobby. See [signal left].
enum LeaveReason {
	## The local user left with [method leave_async], from the social overlay, or by logging out with [method HAuth.logout_async].
	LEFT,
	## The lobby owner kicked the local user.
	KICKED,
	## The lobby was destroyed, by the local user with [method destroy_async] or by logging out of a lobby they own, or by its owner.
	DESTROYED,
	## The local user lost its connection to the lobby, or the SDK logged them out, for example when a login refresh failed.
	DISCONNECTED,
}

#endregion


#region Constants

## The most bytes [method rtc_send_data] and [method rtc_send_data_raw] send in one message. The SDK takes up to [constant EOS.RTCData.MAX_PACKET_SIZE_BYTES] (1170) bytes and reports success, but a message of more than 1160 bytes never reaches the other members.
const RTC_DATA_MAX_SIZE_BYTES: int = 1160

#endregion


#region Public vars

## Read-only. Result of the last call on this lobby that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

## Read-only. The id of the lobby, empty once it was left or destroyed
var lobby_id: String
## Read-only. The product user id of the lobby owner. See [method is_owner] and [method get_owner].
var owner_product_user_id: String
## The bucket the lobby is in, searched with [method HLobbies.search_by_bucket_id_async]. The owner can change it and send it with [method update_async].
var bucket_id: String

## The most members the lobby allows. The owner can change it and send it with [method update_async].
var max_members: int
## Read-only. The number of free member slots
var open_slots: int
## Deprecated: use [member open_slots] instead.
var available_slots: int:
	get:
		return open_slots
## Read-only. The members of the lobby, the local player included
var members: Array[HLobbyMember] = []
## Whether members can invite other players with [method invite_async]. The owner can change it and send it with [method update_async].
var allow_invites: bool
## Who can find and join the lobby. The owner can change it and send it with [method update_async].
var permission_level: EOS.Lobby.LobbyPermissionLevel

## Read-only. Whether the lobby shows in its members' presence
var presence_enabled: bool
## Read-only. Whether another member becomes the owner when the owner leaves
var allow_host_migration: bool

## Read-only. The lobby attributes, an [Array] of [Dictionary] having {"key": String, "value": Variant, "visibility": [enum EOS.Lobby.LobbyAttributeVisibility] }. Change them with [method set_attribute] and [method remove_attribute].
var attributes: Array[Dictionary] = []

## Read-only. Whether the lobby has a voice chat room
var rtc_room_enabled: bool
## Read-only. The name of the lobby's voice chat room, empty when it has none
var rtc_room_name: String
## Read-only. Whether the local user is connected to the lobby's voice chat room. The data channel can take longer to open. See [method rtc_send_data].
var rtc_room_connected: bool

## Read-only. Whether players can join the lobby with [method HLobbies.join_by_id_async]. EOS reports [code]true[/code] for every lobby that isn't [code]InviteOnly[/code], whatever [code]allow_join_by_id[/code] it was created with.
var allow_join_by_id: bool
## Read-only. Whether a kicked member needs an invite to join again
var rejoin_after_kick_requires_invite: bool
## The platform ids that can join, or empty for every platform. The owner can change it and send it with [method update_async].
var allowed_platform_ids: Array

#endregion


#region Private vars

const _LEAVE_REASONS: Dictionary = {
	EOS.Lobby.LobbyMemberStatus.Left: LeaveReason.LEFT,
	EOS.Lobby.LobbyMemberStatus.Kicked: LeaveReason.KICKED,
	EOS.Lobby.LobbyMemberStatus.Closed: LeaveReason.DESTROYED,
	EOS.Lobby.LobbyMemberStatus.Disconnected: LeaveReason.DISCONNECTED,
}

var _log := HLog.logger("HLobby")

var _attributes_to_add: Dictionary = {}
var _attributes_to_remove: Array[String] = []
var _lobby_details: EOSGLobbyDetails

var _connected_to_lobby_events := false
var _connected_to_rtc_events := false
var _notif_rtc_parti_status_changed: int = EOS.NotificationIdInvalid
var _notif_rtc_audio_parti_updated: int = EOS.NotificationIdInvalid
var _notif_rtc_data_parti_updated: int = EOS.NotificationIdInvalid
var _notif_rtc_data_data_received: int = EOS.NotificationIdInvalid
var _rtc_states_before_member_join: Dictionary = {}

#endregion


#region Built-in methods

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_lobby_details = null
		if _connected_to_rtc_events and _is_platform_ready():
			_remove_rtc_notification_ids(_notif_rtc_parti_status_changed, _notif_rtc_audio_parti_updated, _notif_rtc_data_parti_updated, _notif_rtc_data_data_received)


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HLobby")

#endregion


#region Public methods

## Returns [code]true[/code] if the local player is in this lobby: it was created or joined and not left. [code]false[/code] for a search result the local player is not a member of, and after [signal left]. After [signal left], calls on the lobby fail with [code]EOS.Result.InvalidState[/code], except [method rtc_send_data] and [method rtc_send_data_raw], which fail with [code]EOS.Result.NotFound[/code]
func is_active() -> bool:
	return lobby_id != "" and get_current_member() != null


## Deprecated: use [method is_active] instead. Returns [code]true[/code] while the lobby has a [member lobby_id], also for a search result
func is_valid() -> bool:
	return lobby_id != ""


## Returns [code]true[/code] if [param product_user_id] owns the lobby. Empty means the local player, so it is [code]false[/code] when nobody is logged in.
func is_owner(product_user_id: String = "") -> bool:
	var user_id: String = product_user_id if product_user_id != "" else HUtil._local_user_id()
	return user_id != "" and owner_product_user_id == user_id


## Returns a [HLobbyMember] based on product user id or null
func get_member_by_product_user_id(product_user_id: String) -> HLobbyMember:
	for mem: HLobbyMember in members:
		if mem.product_user_id == product_user_id:
			return mem
	return null


## Returns the current lobby member [HLobbyMember] or null
func get_current_member() -> HLobbyMember:
	for mem: HLobbyMember in members:
		if mem.product_user_id == HUtil._local_user_id():
			return mem
	return null


## Returns [HLobbyMember] or null
func get_owner() -> HLobbyMember:
	for mem: HLobbyMember in members:
		if mem.product_user_id == owner_product_user_id:
			return mem
	return null


## Fill the lobby from [param p_lobby_id], a lobby the local player is in. Returns [code]true[/code] if it worked; on failure the lobby is left as it was.
func init_from_id(p_lobby_id: String) -> bool:
	if not HUtil._check_ready(self, "HLobby.init_from_id"):
		return false
	return HUtil._report_result(self, "HLobby.init_from_id", _init_from_id(p_lobby_id))


## Returns the lobby attribute [param key] as a [Dictionary] with [code]key[/code], [code]value[/code] and [code]visibility[/code], or an empty [Dictionary] if the lobby has none.[br]
## Keys are case-insensitive: EOS sends them to other players in upper case, so [code]"map"[/code] arrives as [code]"MAP"[/code].
func get_attribute(key: String) -> Dictionary:
	return HUtil._find_attribute(attributes, key)


## Returns the value of the lobby attribute [param key], or [param default] if the lobby has none.[br]
## A change made with [method set_attribute] or [method remove_attribute] shows here after [method update_async].
func get_attribute_value(key: String, default: Variant = null) -> Variant:
	var attr: Dictionary = get_attribute(key)
	return attr.value if attr else default


## Set a lobby attribute, replacing any earlier value for [param key]. Call [method update_async] to send the change.[br]
## [param value] is a [bool], [int], [float] or [String].[br]
## Returns [code]false[/code] with [code]EOS.Result.InvalidParameters[/code] in [member last_result] if [param key] is empty or [param value] has another type. Only the lobby owner can set lobby attributes: for anyone else it fails with [code]EOS.Result.LobbyNotOwner[/code].
func set_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> bool:
	var res := _owner_write_result()
	if res == EOS.Result.Success:
		res = _queue_attribute(_attributes_to_add, _attributes_to_remove, key, value, visibility, "HLobby.set_attribute")
	return HUtil._report_result(self, "HLobby.set_attribute", res)


## Remove the lobby attribute [param key]. Call [method update_async] to send the change.[br]
## Returns [code]false[/code] with [code]EOS.Result.InvalidParameters[/code] in [member last_result] if [param key] is empty. Only the lobby owner can remove lobby attributes: for anyone else it fails with [code]EOS.Result.LobbyNotOwner[/code].
func remove_attribute(key: String) -> bool:
	var res := _owner_write_result()
	if res == EOS.Result.Success:
		res = _queue_attribute_removal(_attributes_to_add, _attributes_to_remove, key, "HLobby.remove_attribute")
	return HUtil._report_result(self, "HLobby.remove_attribute", res)


## Deprecated: use [method set_attribute] instead.
func add_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> bool:
	return set_attribute(key, value, visibility)


## Returns the local member's attribute [param key] as a [Dictionary], or an empty [Dictionary] if not found
func get_current_member_attribute(key: String) -> Dictionary:
	var member: HLobbyMember = get_current_member()
	if not member:
		return {}
	return member.get_attribute(key)


## Returns the value of the local member's attribute [param key], or [param default] if it has none.[br]
## A change made with [method set_current_member_attribute] or [method remove_current_member_attribute] shows here after [method update_async].
func get_current_member_attribute_value(key: String, default: Variant = null) -> Variant:
	var member: HLobbyMember = get_current_member()
	if not member:
		return default
	return member.get_attribute_value(key, default)


## Set an attribute on the local member, replacing any earlier value for [param key].[br]
## [param value] is a [bool], [int], [float] or [String]. Call [method update_async] to send the change.[br]
## Returns [code]false[/code] with [code]EOS.Result.InvalidState[/code] in [member last_result] if the local user is not in the lobby, or [code]EOS.Result.InvalidParameters[/code] if [param key] is empty or [param value] has another type
func set_current_member_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> bool:
	return HUtil._report_result(self, "HLobby.set_current_member_attribute", _set_current_member_attribute(key, value, visibility, "HLobby.set_current_member_attribute"))


## Remove the local member's attribute [param key]. Call [method update_async] to send the change.[br]
## Returns [code]false[/code] with [code]EOS.Result.InvalidState[/code] in [member last_result] if the local user is not in the lobby, or [code]EOS.Result.InvalidParameters[/code] if [param key] is empty
func remove_current_member_attribute(key: String) -> bool:
	var member: HLobbyMember = get_current_member()
	if lobby_id == "" or not member:
		return HUtil._report_result(self, "HLobby.remove_current_member_attribute", EOS.Result.InvalidState)
	return HUtil._report_result(self, "HLobby.remove_current_member_attribute", _queue_attribute_removal(member._attributes_to_add, member._attributes_to_remove, key, "HLobby.remove_current_member_attribute"))


## Deprecated: use [method set_current_member_attribute] instead.
func add_current_member_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> bool:
	return set_current_member_attribute(key, value, visibility)


## Helper function to create an attribute with key, value and visibility
static func make_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility = EOS.Lobby.LobbyAttributeVisibility.Public) -> Dictionary:
	return {
		key = key,
		value = value,
		visibility = visibility
	}


## Send the pending changes to the lobby: the local member's attributes, and for the owner the lobby attributes and the current [member max_members], [member bucket_id], [member permission_level], [member allow_invites] and [member allowed_platform_ids]. Returns [code]true[/code] if it worked.[br]
## If any change fails, e.g. an attribute key longer than 64 characters, nothing is sent, [member last_result] holds the first failing result and the changes stay pending.[br]
## If a member who is not the owner changed one of those settings, it fails with [code]EOS.Result.LobbyNotOwner[/code], nothing is sent and the settings go back to the lobby's values.
func update_async() -> bool:
	if not HUtil._check_ready(self, "HLobby.update_async"):
		return false
	return HUtil._report_result(self, "HLobby.update_async", await _update_async())


## Leave the lobby. Returns [code]true[/code] if it worked.[br]
## On a search result the local player is not a member of, or a lobby that was already left (see [method is_active]), it fails with [code]EOS.Result.InvalidState[/code] without asking EOS, like [method HSession.leave_async]. When EOS no longer has the lobby, for example because its owner destroyed it at the same moment, the local player is out of it as asked: it returns [code]true[/code] and emits [signal left]
func leave_async() -> bool:
	if not HUtil._check_ready(self, "HLobby.leave_async"):
		return false
	if not is_active():
		return HUtil._report_problem(self, "HLobby.leave_async", EOS.Result.InvalidState, "the local player is not in this lobby: it is a search result or was left")
	return HUtil._report_result(self, "HLobby.leave_async", await _leave_async())


## Destroy the lobby. Only the owner can call this.
## Returns true if the destroy was successful, or EOS no longer has the lobby
func destroy_async() -> bool:
	if not HUtil._check_ready(self, "HLobby.destroy_async"):
		return false
	return HUtil._report_result(self, "HLobby.destroy_async", await _destroy_async())


## Returns [code]true[/code] if the local player can invite the player [param p_product_user_id] with [method invite_async]: the local player is in the lobby, it allows invites and has an open slot, and [param p_product_user_id] is a product user id of a player who is not in it yet
func can_invite(p_product_user_id: String) -> bool:
	if lobby_id == "" or not HUtil._is_id(p_product_user_id):
		return false
	
	if not get_current_member():
		return false
	
	if (not allow_invites) or (not open_slots) or (members.size() >= max_members):
		return false
	
	if get_member_by_product_user_id(p_product_user_id):
		return false
	
	return true


## Invite another player to this lobby. The lobby must allow invites (see [member allow_invites]).[br]
## [param product_user_id] is the product user id of the player to invite. Their game gets [signal HLobbies.lobby_invite_received] and joins with [method HLobbies.join_by_invite_async].[br]
## Returns [code]true[/code] if EOS sent the invite. An id that is not a product user id fails with [code]EOS.Result.InvalidParameters[/code]; EOS doesn't tell whether a well-formed id belongs to a player.
func invite_async(product_user_id: String) -> bool:
	if not HUtil._check_ready(self, "HLobby.invite_async"):
		return false
	if lobby_id == "":
		return HUtil._report_result(self, "HLobby.invite_async", EOS.Result.InvalidState)

	if not HUtil._check_product_user_ids(self, "HLobby.invite_async", PackedStringArray([product_user_id])):
		return false

	_log.debug("Sending lobby invite: lobby_id=%s" % lobby_id)
	var opts := EOS.Lobby.SendInviteOptions.new()
	opts.lobby_id = lobby_id
	opts.target_user_id = product_user_id
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.send_invite(opts).completed
	if not EOS.is_success(ret):
		return HUtil._report_result(self, "HLobby.invite_async", ret.result_code)

	_log.debug("Lobby invite sent: lobby_id=%s" % lobby_id)
	return HUtil._report_result(self, "HLobby.invite_async", EOS.Result.Success)


## Send data as a Variant to all users in the lobby's RTC data channel.
## Just after joining, the data channel can still be opening even when [member rtc_room_connected] is [code]true[/code]. If the first send returns [code]false[/code] with [constant EOS.UnexpectedError], wait briefly and retry with a time limit.
## The value is encoded with [method @GlobalScope.var_to_bytes], which adds a few bytes and does not encode objects, and the encoded message can have at most [constant RTC_DATA_MAX_SIZE_BYTES] bytes: a larger one fails with [constant EOS.InvalidParameters] and is not sent.
## Use [method rtc_send_data_raw] to encode the data yourself.
func rtc_send_data(data: Variant) -> bool:
	return _rtc_send_data("HLobby.rtc_send_data", var_to_bytes(data))


## Send raw bytes as PackedByteArray to all users in the lobby's RTC data channel.
## Like [method rtc_send_data], the first send can fail with [constant EOS.UnexpectedError] while the data channel opens. Wait briefly and retry with a time limit.
## [param data] can have at most [constant RTC_DATA_MAX_SIZE_BYTES] bytes: a larger message fails with [constant EOS.InvalidParameters] and is not sent.
func rtc_send_data_raw(data: PackedByteArray) -> bool:
	return _rtc_send_data("HLobby.rtc_send_data_raw", data)

#endregion


#region Private methods

func _init_from_id(p_lobby_id: String) -> EOS.Result:
	_log.debug("Initializing from lobby id: %s" % p_lobby_id)
	var res: EOS.Result = _copy_lobby_data(p_lobby_id)

	if lobby_id != "" and get_current_member() and not _connected_to_lobby_events:
		_connected_to_lobby_events = true
		IEOS.lobby_interface_lobby_update_received.connect(_on_lobby_update_received)
		IEOS.lobby_interface_lobby_member_update_received.connect(_on_lobby_interface_lobby_member_update_received)
		IEOS.lobby_interface_lobby_member_status_received.connect(_on_lobby_member_status_received)
		IEOS.lobby_interface_rtc_room_connection_changed.connect(_on_lobby_interface_rtc_room_connection_changed)
		IEOS.lobby_interface_leave_lobby_requested.connect(_on_lobby_interface_leave_lobby_requested)

		IEOS.rtc_interface_participant_status_changed.connect(_on_rtc_interface_participant_status_changed)
		IEOS.rtc_audio_interface_participant_updated.connect(_on_rtc_audio_interface_participant_updated)
		IEOS.rtc_data_interface_participant_updated.connect(_on_rtc_data_interface_participant_updated)
		IEOS.rtc_data_interface_data_received.connect(_on_rtc_data_interface_data_received)

	return res


func _leave_async(p_always_leave: bool = false) -> EOS.Result:
	if lobby_id == "":
		return EOS.Result.InvalidState

	_log.debug("Leaving lobby: lobby_id=%s" % lobby_id)
	var opts := EOS.Lobby.LeaveLobbyOptions.new()
	opts.lobby_id = lobby_id
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.leave_lobby(opts).completed
	if ret.result_code == EOS.Result.NotFound:
		_log.debug("The lobby is already gone, nothing to leave: lobby_id=%s" % lobby_id)
	elif not EOS.is_success(ret):
		_log.error("Failed to leave lobby: result_code=%s" % EOS.result_str(ret))
		if not p_always_leave:
			return ret.result_code
	else:
		_log.debug("Leave lobby successful: lobby_id=%s" % lobby_id)
	_mark_left(LeaveReason.LEFT)
	return EOS.Result.Success


func _destroy_async(p_always_leave: bool = false) -> EOS.Result:
	if lobby_id == "":
		return EOS.Result.InvalidState
	
	if not is_owner():
		return EOS.Result.LobbyNotOwner

	_log.debug("Destroying lobby: lobby_id=%s" % lobby_id)
	var opts := EOS.Lobby.DestroyLobbyOptions.new()
	opts.lobby_id = lobby_id
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.destroy_lobby(opts).completed
	if ret.result_code == EOS.Result.NotFound:
		_log.debug("The lobby is already gone, nothing to destroy: lobby_id=%s" % lobby_id)
	elif not EOS.is_success(ret):
		_log.error("Failed to destroy lobby: result_code=%s" % EOS.result_str(ret))
		if not p_always_leave:
			return ret.result_code
	else:
		_log.debug("Destroy lobby successful: lobby_id=%s" % lobby_id)
	_mark_left(LeaveReason.DESTROYED)
	return EOS.Result.Success


func _mark_left(reason: LeaveReason) -> void:
	if lobby_id == "":
		return
	lobby_id = ""
	_disconnect_from_signals()
	if reason != LeaveReason.LEFT:
		kicked_from_lobby.emit()
	left.emit(reason)


func _update_async() -> EOS.Result:
	_log.debug("Updating lobby: lobby_id=%s" % lobby_id)
	if lobby_id == "":
		_log.error("Cannot update invalid lobby")
		return EOS.Result.InvalidState

	var opts := EOS.Lobby.UpdateLobbyModificationOptions.new()
	opts.lobby_id = lobby_id

	var lobby_mod_ret: Dictionary = EOS.Lobby.LobbyInterface.update_lobby_modification(opts)
	if not EOS.is_success(lobby_mod_ret):
		_log.error("Failed to create lobby modification: result_code=%s" % EOS.result_str(lobby_mod_ret))
		return lobby_mod_ret.result_code
	
	var lobby_mod: EOSGLobbyModification = lobby_mod_ret.lobby_modification
	var sent_attributes: Dictionary = {}
	var sent_removals: Array[String] = []
	var sent_member_attributes: Dictionary = {}
	var sent_member_removals: Array[String] = []

	if is_owner():
		_log.debug("Updating lobby as owner...")
		sent_attributes = _attributes_to_add.duplicate()
		sent_removals = _attributes_to_remove.duplicate()
		var platform_ids_opts := EOS.Lobby.LobbyModificationSetAllowedPlatformIdsOptions.new()
		platform_ids_opts.allowed_platform_ids = allowed_platform_ids
		var set_allowed_platform_ids_ret: EOS.Result = lobby_mod.set_allowed_platform_ids(platform_ids_opts)
		if not EOS.is_success(set_allowed_platform_ids_ret):
			_log.error("Failed to set allowed platform ids on lobby modification: result_code=%s" % EOS.result_str(set_allowed_platform_ids_ret))
			return set_allowed_platform_ids_ret

		var bucket_opts := EOS.Lobby.LobbyModificationSetBucketIdOptions.new()
		bucket_opts.bucket_id = bucket_id
		var set_bucket_ret: EOS.Result = lobby_mod.set_bucket_id(bucket_opts)
		if not EOS.is_success(set_bucket_ret):
			_log.error("Failed to set bucket id on lobby modification: result_code=%s" % EOS.result_str(set_bucket_ret))
			return set_bucket_ret

		var invites_opts := EOS.Lobby.LobbyModificationSetInvitesAllowedOptions.new()
		invites_opts.invites_allowed = allow_invites
		var set_invites_allowed_ret: EOS.Result = lobby_mod.set_invites_allowed(invites_opts)
		if not EOS.is_success(set_invites_allowed_ret):
			_log.error("Failed to set invites allowed on lobby modification: result_code=%s" % EOS.result_str(set_invites_allowed_ret))
			return set_invites_allowed_ret

		var max_members_opts := EOS.Lobby.LobbyModificationSetMaxMembersOptions.new()
		max_members_opts.max_members = max_members
		var set_max_members_ret: EOS.Result = lobby_mod.set_max_members(max_members_opts)
		if not EOS.is_success(set_max_members_ret):
			_log.error("Failed to set max members on lobby modification: result_code=%s" % EOS.result_str(set_max_members_ret))
			return set_max_members_ret
		
		var perm_opts := EOS.Lobby.LobbyModificationSetPermissionLevelOptions.new()
		perm_opts.permission_level = permission_level
		var set_perm_ret: EOS.Result = lobby_mod.set_permission_level(perm_opts)
		if not EOS.is_success(set_perm_ret):
			_log.error("Failed to set permission level on lobby modification: result_code=%s" % EOS.result_str(set_perm_ret))
			return set_perm_ret

		var attr_ret: EOS.Result = _apply_attribute_changes(lobby_mod, attributes, sent_attributes, sent_removals, false)
		if not EOS.is_success(attr_ret):
			return attr_ret

	else:
		_log.debug("Updating lobby as user...")
		if _restore_owner_settings():
			_log.error("Only the lobby owner can change the lobby settings")
			return EOS.Result.LobbyNotOwner

	var member: HLobbyMember = get_current_member()
	if member:
		sent_member_attributes = member._attributes_to_add.duplicate()
		sent_member_removals = member._attributes_to_remove.duplicate()
		var member_attr_ret: EOS.Result = _apply_attribute_changes(lobby_mod, member.attributes, sent_member_attributes, sent_member_removals, true)
		if not EOS.is_success(member_attr_ret):
			return member_attr_ret

	var update_opts := EOS.Lobby.UpdateLobbyOptions.new()
	update_opts.lobby_modification = lobby_mod
	var update_ret: Dictionary = await EOS.Lobby.LobbyInterface.update_lobby(update_opts).completed
	if not EOS.is_success(update_ret):
		_log.error("Failed to update lobby: result_code=%s" % EOS.result_str(update_ret))
		return update_ret.result_code
	
	_log.debug("Lobby updated successfully: lobby_id=%s" % lobby_id)

	HUtil._clear_sent_attributes(_attributes_to_add, _attributes_to_remove, sent_attributes, sent_removals)
	if member:
		HUtil._clear_sent_attributes(member._attributes_to_add, member._attributes_to_remove, sent_member_attributes, sent_member_removals)

	_copy_lobby_data(lobby_id)
	lobby_updated.emit()

	return EOS.Result.Success


func _set_current_member_attribute(key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility, operation: String) -> EOS.Result:
	var member: HLobbyMember = get_current_member()
	if lobby_id == "" or not member:
		return EOS.Result.InvalidState
	return _queue_attribute(member._attributes_to_add, member._attributes_to_remove, key, value, visibility, operation)


func _queue_attribute(to_add: Dictionary, to_remove: Array[String], key: String, value: Variant, visibility: EOS.Lobby.LobbyAttributeVisibility, operation: String) -> EOS.Result:
	var problem := HUtil._attribute_problem(key, value)
	if not problem.is_empty():
		_log.error("%s: %s" % [operation, problem])
		return EOS.Result.InvalidParameters
	HUtil._queue_attribute(to_add, to_remove, HUtil._new_attribute(key, value, &"visibility", visibility))
	return EOS.Result.Success


func _queue_attribute_removal(to_add: Dictionary, to_remove: Array[String], key: String, operation: String) -> EOS.Result:
	if key.is_empty():
		_log.error("%s: attribute keys must not be empty" % operation)
		return EOS.Result.InvalidParameters
	HUtil._queue_attribute_removal(to_add, to_remove, key)
	return EOS.Result.Success


func _owner_write_result() -> EOS.Result:
	if lobby_id == "":
		return EOS.Result.InvalidState
	if not is_owner():
		return EOS.Result.LobbyNotOwner
	return EOS.Result.Success


func _restore_owner_settings() -> bool:
	if _lobby_details == null:
		return false
	var info_ret: Dictionary = _lobby_details.copy_info()
	if not EOS.is_success(info_ret):
		return false
	var info: Dictionary = info_ret.lobby_details_info
	var lobby_platform_ids: Array = Array(info.allowed_platform_ids)
	var changed: bool = max_members != info.max_members or bucket_id != info.bucket_id or permission_level != info.permission_level or allow_invites != info.allow_invites or allowed_platform_ids != lobby_platform_ids
	if changed:
		max_members = info.max_members
		bucket_id = info.bucket_id
		permission_level = info.permission_level
		allow_invites = info.allow_invites
		allowed_platform_ids = lobby_platform_ids
	return changed


func _apply_attribute_changes(lobby_mod: EOSGLobbyModification, current: Array[Dictionary], to_add: Dictionary, to_remove: Array[String], for_member: bool) -> EOS.Result:
	var current_keys: Array[String] = []
	for attr: Dictionary in current:
		current_keys.append(attr.key.to_upper())

	for attr: Dictionary in to_add.values():
		var add_opts: Variant
		if for_member:
			add_opts = EOS.Lobby.LobbyModificationAddMemberAttributeOptions.new()
		else:
			add_opts = EOS.Lobby.LobbyModificationAddAttributeOptions.new()
		add_opts.key = attr.key
		add_opts.value = attr.value
		add_opts.value_type = HUtil._attribute_type(attr.value)
		add_opts.visibility = attr.visibility
		var add_ret: EOS.Result = lobby_mod.add_member_attribute(add_opts) if for_member else lobby_mod.add_attribute(add_opts)
		if not EOS.is_success(add_ret):
			_log.error("Failed to add attribute on lobby modification: result_code=%s, key=%s, member=%s" % [EOS.result_str(add_ret), attr.key, for_member])
			return add_ret

	for key: String in to_remove:
		if not key in current_keys:
			continue
		var remove_opts: Variant
		if for_member:
			remove_opts = EOS.Lobby.LobbyModificationRemoveMemberAttributeOptions.new()
		else:
			remove_opts = EOS.Lobby.LobbyModificationRemoveAttributeOptions.new()
		remove_opts.key = key
		var remove_ret: EOS.Result = lobby_mod.remove_member_attribute(remove_opts) if for_member else lobby_mod.remove_attribute(remove_opts)
		if not EOS.is_success(remove_ret):
			_log.error("Failed to remove attribute on lobby modification: result_code=%s, key=%s, member=%s" % [EOS.result_str(remove_ret), key, for_member])
			return remove_ret
	return EOS.Result.Success


func _rtc_send_data(operation: String, data: PackedByteArray) -> bool:
	if not HUtil._check_ready(self, operation):
		return false
	if lobby_id == "":
		return HUtil._report_result(self, operation, EOS.Result.NotFound)
	if data.size() > RTC_DATA_MAX_SIZE_BYTES:
		return HUtil._report_problem(self, operation, EOS.Result.InvalidParameters, "the message has %d bytes, and one of more than %d bytes never arrives" % [data.size(), RTC_DATA_MAX_SIZE_BYTES])
	var opts := EOS.RTCData.SendDataOptions.new()
	opts.room_name = rtc_room_name
	opts.data = data
	return HUtil._report_result(self, operation, EOS.RTCData.RTCDataInterface.send_data(opts))


func _copy_lobby_data(p_lobby_id: String) -> EOS.Result:
	var copy_opts := EOS.Lobby.CopyLobbyDetailsHandleOptions.new()
	copy_opts.lobby_id = p_lobby_id
	var copy_ret: Dictionary = EOS.Lobby.LobbyInterface.copy_lobby_details_handle(copy_opts)

	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy lobby details: result_code=%s" % EOS.result_str(copy_ret))
		return copy_ret.result_code

	return _init_from_details(copy_ret.lobby_details)


func _apply_local_rtc_options(rtc_options: Dictionary) -> void:
	var member := get_current_member()
	if member and rtc_room_enabled and rtc_options.get("local_audio_device_input_starts_muted", false):
		member.rtc_state.is_audio_output_disabled = true


func _init_from_details(lobby_details: EOSGLobbyDetails) -> EOS.Result:
	_log.debug("Initializing from EOSGLobbyDetails")

	_lobby_details = lobby_details
	var copy_ret: Dictionary = lobby_details.copy_info()
	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy lobby info: result_code=%s" % EOS.result_str(copy_ret))
		return copy_ret.result_code

	var details: Dictionary = copy_ret.lobby_details_info

	HUtil._check_diff_and_set(self, "lobby_id", details.lobby_id)
	HUtil._check_diff_and_set(self, "owner_product_user_id", details.lobby_owner_user_id)
	HUtil._check_diff_and_set(self, "permission_level", details.permission_level)
	HUtil._check_diff_and_set(self, "open_slots", details.available_slots)
	HUtil._check_diff_and_set(self, "max_members", details.max_members)
	HUtil._check_diff_and_set(self, "allow_invites", details.allow_invites)
	HUtil._check_diff_and_set(self, "bucket_id", details.bucket_id)
	HUtil._check_diff_and_set(self, "allow_host_migration", details.allow_host_migration)
	HUtil._check_diff_and_set(self, "rtc_room_enabled", details.rtc_room_enabled)
	HUtil._check_diff_and_set(self, "allow_join_by_id", details.allow_join_by_id)
	HUtil._check_diff_and_set(self, "rejoin_after_kick_requires_invite", details.rejoin_after_kick_requires_invite)
	HUtil._check_diff_and_set(self, "presence_enabled", details.presence_enabled)
	HUtil._check_diff_and_set(self, "allowed_platform_ids", details.allowed_platform_ids)

	var orig_attributes: Array[Dictionary] = attributes.duplicate(true)
	attributes = []
	for attr: Dictionary in lobby_details.copy_all_attributes():
		attributes.append(make_attribute(attr.data.key, attr.data.value, attr.visibility))
	
	HUtil._check_attr_diff(orig_attributes, attributes, "lobby")

	var old_members: Array[HLobbyMember] = members.duplicate()
	
	members = []
	for member_product_user_id: String in lobby_details.get_all_members():
		
		var member: HLobbyMember = null
		for old_member: HLobbyMember in old_members:
			if old_member.product_user_id == member_product_user_id:
				member = old_member
				break
		if member:
			_log.verbose("Updating existing lobby member")
		else:
			_log.verbose("Creating new lobby member")
			member = HLobbyMember.new(self)
			member.product_user_id = member_product_user_id
			member.rtc_state.merge(_rtc_states_before_member_join.get(member_product_user_id, {}), true)
		
		members.append(member)
		_rtc_states_before_member_join.erase(member_product_user_id)

		var mem_attr_opts := EOS.Lobby.LobbyDetailsCopyAllMemberAttributesOptions.new()
		mem_attr_opts.target_user_id = member_product_user_id
		var orig_mem_attr: Array[Dictionary] = member.attributes.duplicate(true)
		member.attributes = []
		for attr: Dictionary in lobby_details.copy_all_member_attributes(mem_attr_opts):
			member.attributes.append(make_attribute(attr.data.key, attr.data.value, attr.visibility))
		HUtil._check_attr_diff(orig_mem_attr, member.attributes, "member:%s" % member.product_user_id)
	
	var lobbies: Node = HUtil._autoload(^"/root/HLobbies")
	if lobbies:
		lobbies._fill_member_info(self)
	_subscribe_rtc_events()
	return EOS.Result.Success


func _on_lobby_update_received(data: Dictionary) -> void:
	if lobby_id == "" or data.lobby_id != lobby_id:
		return
	_log.verbose("Got lobby update: lobby_id=%s" % lobby_id)
	_copy_lobby_data(lobby_id)
	lobby_updated.emit()


func _on_lobby_interface_lobby_member_update_received(data: Dictionary) -> void:
	if lobby_id == "" or data.lobby_id != lobby_id:
		return
	_log.verbose("Got lobby member update: lobby_id=%s" % lobby_id)
	_copy_lobby_data(lobby_id)
	lobby_updated.emit()


func _on_lobby_member_status_received(data: Dictionary) -> void:
	if lobby_id == "" or data.lobby_id != lobby_id:
		return
	var member_id: String = data.target_user_id
	var status: EOS.Lobby.LobbyMemberStatus = data.current_status

	_log.verbose("Got lobby member status: member_id=%s, status=%s" % [member_id, EOS.Lobby.LobbyMemberStatus.find_key(status)])

	if HUtil._local_user_id() == data.target_user_id and _LEAVE_REASONS.has(status):
		_log.debug("Not in lobby anymore: lobby_id=%s, status=%s" % [lobby_id, EOS.Lobby.LobbyMemberStatus.find_key(status)])
		_mark_left(_LEAVE_REASONS[status])
		return

	_copy_lobby_data(lobby_id)
	lobby_updated.emit()

	if status == EOS.Lobby.LobbyMemberStatus.Promoted:
		_log.debug("Lobby owner changed: lobby_id=%s" % lobby_id)
		lobby_owner_changed.emit()


func _on_lobby_interface_rtc_room_connection_changed(data: Dictionary) -> void:
	if lobby_id == "" or data.lobby_id != lobby_id:
		return
	
	if data.local_user_id != HUtil._local_user_id():
		return

	var new_rtc_room_connected: bool = data.is_connected
	var disconnect_reason: EOS.Result = data.disconnect_reason
	_log.debug("Lobby rtc room connection changed: lobby_id=%s, is_connected=%s, disconnect_reason=%s" % [lobby_id, new_rtc_room_connected, EOS.result_str(disconnect_reason)])

	HUtil._check_diff_and_set(self, "rtc_room_connected", new_rtc_room_connected)

	var mem: HLobbyMember = get_current_member()
	if mem:
		var did_update: bool = HUtil._check_diff_and_set_dict(mem.rtc_state, "is_in_rtc_room", new_rtc_room_connected, "member:" + mem.product_user_id)
		if not new_rtc_room_connected:
			did_update = HUtil._check_diff_and_set_dict(mem.rtc_state, "is_talking", false, "member:" + mem.product_user_id) or did_update
		if did_update:
			mem.rtc_state_updated.emit()
		
	lobby_updated.emit()


func _on_lobby_interface_leave_lobby_requested(data: Dictionary) -> void:
	if lobby_id == "" or data.lobby_id != lobby_id:
		return

	_log.debug("Lobby leave requested from UI: lobby_id=%s" % lobby_id)
	leave_async()


func _subscribe_rtc_events() -> void:
	if lobby_id == "" or not rtc_room_enabled:
		return
	
	if get_member_by_product_user_id(HUtil._local_user_id()) == null:
		return
	
	_log.verbose("Subscribing to rtc events")
	
	
	var did_update := false

	var opts := EOS.Lobby.GetRTCRoomNameOptions.new()
	opts.lobby_id = lobby_id
	var ret: Dictionary = EOS.Lobby.LobbyInterface.get_rtc_room_name(opts)
	if not EOS.is_success(ret):
		_log.error("Failed to get rtc room name: result_code=%s" % EOS.result_str(ret))
	else:
		did_update = HUtil._check_diff_and_set(self, "rtc_room_name", ret.rtc_room_name) or did_update
	
	var is_conn_opts := EOS.Lobby.IsRTCRoomConnectedOptions.new()
	is_conn_opts.lobby_id = lobby_id
	var is_conn_ret: Dictionary = EOS.Lobby.LobbyInterface.is_rtc_room_connected(is_conn_opts)
	if not EOS.is_success(is_conn_ret):
		_log.error("Failed to get rtc room connection status: result_code=%s" % EOS.result_str(is_conn_ret))
	else:
		did_update = HUtil._check_diff_and_set(self, "rtc_room_connected", is_conn_ret.is_connected) or did_update
	

	if rtc_room_name and not _connected_to_rtc_events:
		_connected_to_rtc_events = true
	
		var notify_parti_status_opts := EOS.RTC.AddNotifyParticipantStatusChangedOptions.new()
		notify_parti_status_opts.room_name = rtc_room_name
		_notif_rtc_parti_status_changed = EOS.RTC.RTCInterface.add_notify_participant_status_changed(notify_parti_status_opts)
		
		var notify_audio_parti_updated := EOS.RTCAudio.AddNotifyParticipantUpdatedOptions.new()
		notify_audio_parti_updated.room_name = rtc_room_name
		_notif_rtc_audio_parti_updated = EOS.RTCAudio.RTCAudioInterface.add_notify_participant_updated(notify_audio_parti_updated)


		var notify_rtc_data_parti_updated := EOS.RTCData.AddNotifyParticipantUpdatedOptions.new()
		notify_rtc_data_parti_updated.room_name = rtc_room_name
		_notif_rtc_data_parti_updated = EOS.RTCData.RTCDataInterface.add_notify_participant_updated(notify_rtc_data_parti_updated)

		var notify_data_received_opts := EOS.RTCData.AddNotifyDataReceivedOptions.new()
		notify_data_received_opts.room_name = rtc_room_name
		_notif_rtc_data_data_received = EOS.RTCData.RTCDataInterface.add_notify_data_received(notify_data_received_opts)
		
	if did_update:
		lobby_updated.emit()


func _on_rtc_interface_participant_status_changed(data: Dictionary) -> void:
	if lobby_id == "" or data.room_name != rtc_room_name:
		return
	
	var participant_id: String = data.participant_id
	var participant_status: EOS.RTC.RTCParticipantStatus = data.participant_status

	var is_in_rtc_room: bool = participant_status == EOS.RTC.RTCParticipantStatus.Joined

	var mem: HLobbyMember = get_member_by_product_user_id(participant_id)
	if not mem:
		if is_in_rtc_room:
			_log.verbose("Got rtc participant joined before lobby member joined: participant_id=%s" % participant_id)
			_rtc_states_before_member_join[participant_id] = {is_in_rtc_room = true}
		else:
			_log.verbose("Got rtc participant left after lobby member left: participant_id=%s" % participant_id)
			_rtc_states_before_member_join.erase(participant_id)
		return

	mem.rtc_state.is_in_rtc_room = is_in_rtc_room
	mem.rtc_state_updated.emit()
	lobby_updated.emit()


func _on_rtc_audio_interface_participant_updated(data: Dictionary) -> void:
	if lobby_id == "" or data.room_name != rtc_room_name:
		return
	
	var participant_puid: String = data.participant_id
	var audio_state: Dictionary = {is_talking = data.speaking}
	if participant_puid != HUtil._local_user_id():
		audio_state.is_audio_output_disabled = data.audio_status != EOS.RTCAudio.RTCAudioStatus.Enabled
	else:
		audio_state.is_hard_muted = data.audio_status == EOS.RTCAudio.RTCAudioStatus.AdminDisabled

	var mem: HLobbyMember = get_member_by_product_user_id(participant_puid)
	if mem == null:
		if _rtc_states_before_member_join.has(participant_puid):
			_log.verbose("Got rtc audio participant update before lobby member joined: participant_id=%s" % participant_puid)
			_rtc_states_before_member_join[participant_puid].merge(audio_state, true)
		else:
			_log.verbose("Got rtc audio participant update for participant not in the rtc room: participant_id=%s" % participant_puid)
		return

	var did_change := false
	for key: String in audio_state:
		did_change = HUtil._check_diff_and_set_dict(mem.rtc_state, key, audio_state[key], "member:" + mem.product_user_id) or did_change

	if did_change:
		mem.rtc_state_updated.emit()
		lobby_updated.emit()


func _on_rtc_data_interface_participant_updated(data: Dictionary) -> void:
	if lobby_id == "" or data.room_name != rtc_room_name:
		return
	
	var participant_puid: String = data.participant_id
	var data_status: EOS.RTCData.RTCDataStatus = data.data_status

	_log.debug("Got rtc data participant update: participant_id=%s, data_status=%s" % [participant_puid, EOS.RTCData.RTCDataStatus.find_key(data_status)])


func _on_rtc_data_interface_data_received(p_data: Dictionary) -> void:
	if lobby_id == "" or p_data.room_name != rtc_room_name:
		return
	
	rtc_data_received.emit(p_data.data, p_data.participant_id)


func _disconnect_from_signals() -> void:
	_disconnect_signal_if_connected(IEOS, "lobby_interface_lobby_update_received", _on_lobby_update_received)
	_disconnect_signal_if_connected(IEOS, "lobby_interface_lobby_member_update_received", _on_lobby_interface_lobby_member_update_received)
	_disconnect_signal_if_connected(IEOS, "lobby_interface_lobby_member_status_received", _on_lobby_member_status_received)
	_disconnect_signal_if_connected(IEOS, "lobby_interface_rtc_room_connection_changed", _on_lobby_interface_rtc_room_connection_changed)
	_disconnect_signal_if_connected(IEOS, "lobby_interface_leave_lobby_requested", _on_lobby_interface_leave_lobby_requested)

	_disconnect_signal_if_connected(IEOS, "rtc_interface_participant_status_changed", _on_rtc_interface_participant_status_changed)
	_disconnect_signal_if_connected(IEOS, "rtc_audio_interface_participant_updated", _on_rtc_audio_interface_participant_updated)
	_disconnect_signal_if_connected(IEOS, "rtc_data_interface_participant_updated", _on_rtc_data_interface_participant_updated)
	_disconnect_signal_if_connected(IEOS, "rtc_data_interface_data_received", _on_rtc_data_interface_data_received)

	_remove_rtc_notifications()
	_connected_to_lobby_events = false
	_rtc_states_before_member_join.clear()


func _remove_rtc_notifications() -> void:
	_remove_rtc_notification_ids(_notif_rtc_parti_status_changed, _notif_rtc_audio_parti_updated, _notif_rtc_data_parti_updated, _notif_rtc_data_data_received)
	_notif_rtc_parti_status_changed = EOS.NotificationIdInvalid
	_notif_rtc_audio_parti_updated = EOS.NotificationIdInvalid
	_notif_rtc_data_parti_updated = EOS.NotificationIdInvalid
	_notif_rtc_data_data_received = EOS.NotificationIdInvalid
	_connected_to_rtc_events = false


static func _remove_rtc_notification_ids(participant_status_changed: int, audio_participant_updated: int, data_participant_updated: int, data_received: int) -> void:
	if participant_status_changed != EOS.NotificationIdInvalid:
		EOS.RTC.RTCInterface.remove_notify_participant_status_changed(participant_status_changed)
	if audio_participant_updated != EOS.NotificationIdInvalid:
		EOS.RTCAudio.RTCAudioInterface.remove_notify_participant_updated(audio_participant_updated)
	if data_participant_updated != EOS.NotificationIdInvalid:
		EOS.RTCData.RTCDataInterface.remove_notify_participant_updated(data_participant_updated)
	if data_received != EOS.NotificationIdInvalid:
		EOS.RTCData.RTCDataInterface.remove_notify_data_received(data_received)


static func _is_platform_ready() -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return false
	var platform: Node = tree.root.get_node_or_null(^"/root/HPlatform")
	return platform != null and platform.is_ready()


func _disconnect_signal_if_connected(p_obj: Object, p_signal_name: StringName, p_callback: Callable) -> void:
	if p_obj.is_connected(p_signal_name, p_callback):
		p_obj.disconnect(p_signal_name, p_callback)

#endregion
