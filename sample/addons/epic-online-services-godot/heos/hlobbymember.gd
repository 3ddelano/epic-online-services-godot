## A member of an [HLobby], in [member HLobby.members]: their ids, display name, member attributes and voice room state.
class_name HLobbyMember
extends RefCounted


#region Signals

## Emitted when the member's rtc state changes
signal rtc_state_updated

#endregion


#region Public vars

## Read-only. Result of the last call on this member that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

## Read-only. The member's product user id
var product_user_id: String

## Read-only. The member's Epic account id, or empty if they have no linked Epic account.[br]
## Filled in asynchronously after the member is first seen. [signal HLobby.lobby_updated] is emitted when it arrives.[br]
## Stays empty in lobbies returned by a search, which carry no member ids.
var epic_account_id: String

## Read-only. The member's display name, or empty if they have none.[br]
## For the local member it is [member HAuth.display_name]. For other members it is filled in asynchronously after the member is first seen, and [signal HLobby.lobby_updated] is emitted when it arrives.[br]
## EOS has no name for players who logged in anonymously or with a Device ID, so it stays empty for them on every other device. To show their names, have each player send theirs as a member attribute, e.g. [code]lobby.set_current_member_attribute("name", HAuth.display_name)[/code] and [method HLobby.update_async], and read it with [code]member.get_attribute_value("name", member.display_name)[/code].[br]
## Stays empty in lobbies returned by a search, which carry no member ids.
var display_name: String

## [Array] of [Dictionary] having {"key": String, "value": Variant, "visibility": [enum EOS.Lobby.LobbyAttributeVisibility] }
var attributes: Array[Dictionary] = []

## Read-only. The member's voice state: [code]is_in_rtc_room[/code], [code]is_talking[/code], [code]is_locally_muted[/code], [code]is_hard_muted[/code] and [code]is_audio_output_disabled[/code] ([bool] each)
var rtc_state: Dictionary = {
	is_in_rtc_room = false,
	is_talking = false,
	is_locally_muted = false,
	is_hard_muted = false,
	is_audio_output_disabled = false,
}

#endregion


#region Private vars

var _attributes_to_add: Dictionary = {}
var _attributes_to_remove: Array[String] = []

var _lobby_ref: WeakRef

const _LOBBY_GONE := "the local player is no longer in the lobby of this member: it was left or destroyed"

var _log := HLog.logger("HLobbyMember")

#endregion


#region Built-in methods

func _init(p_lobby: HLobby) -> void:
	_lobby_ref = weakref(p_lobby)


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HLobbyMember")

#endregion


#region Public methods

## Returns the member's attribute [param key] as a [Dictionary] with [code]key[/code], [code]value[/code] and [code]visibility[/code], or an empty [Dictionary] if not found. Keys are case-insensitive
func get_attribute(key: String) -> Dictionary:
	return HUtil._find_attribute(attributes, key)


## Returns the value of the member's attribute [param key], or [param default] if the member has none
func get_attribute_value(key: String, default: Variant = null) -> Variant:
	var attr: Dictionary = get_attribute(key)
	return attr.value if attr else default


## Returns [code]true[/code] if this member is muted: for the local member, whether it sends no audio, which is so from the start when it joined with [code]local_audio_device_input_starts_muted[/code] in [member HLobbies.local_rtc_options]; for another member, whether the local player muted them with [method set_muted_async]
func is_muted() -> bool:
	if HUtil._local_user_id() == product_user_id:
		return rtc_state.is_audio_output_disabled
	else:
		return rtc_state.is_locally_muted


## Returns true if this member is hard muted
func is_hard_muted() -> bool:
	return rtc_state.is_hard_muted


## Returns true if this member is the lobby owner
func is_owner() -> bool:
	var lobby := get_lobby()
	return lobby != null and product_user_id != "" and lobby.owner_product_user_id == product_user_id


## Mute or unmute this member, depending on [param muted]. Needs the lobby's RTC room ([member HLobby.rtc_room_enabled]).[br]
## For the local member it stops or resumes sending its audio; for another member it stops or resumes playing their audio on this device only. Another member has to be in the voice room ([code]rtc_state.is_in_rtc_room[/code]), otherwise it fails with [code]EOS.Result.NotFound[/code]; wait for [signal rtc_state_updated].[br]
## Returns [code]true[/code] when it worked
func set_muted_async(muted: bool) -> bool:
	var operation := "HLobbyMember.set_muted_async"
	if not HUtil._check_ready(self, operation):
		return false
	var lobby := get_lobby()
	if not lobby or lobby.lobby_id == "":
		return HUtil._report_problem(self, operation, EOS.Result.InvalidState, _LOBBY_GONE)
	if not lobby.rtc_room_name:
		return HUtil._report_problem(self, operation, EOS.Result.InvalidState, "the lobby has no RTC room. Create it with rtc_room_enabled")

	if HUtil._local_user_id() == product_user_id:
		_log.debug("%s ourself" % ("Muting" if muted else "Unmuting"))
		var opts := EOS.RTCAudio.UpdateSendingOptions.new()
		opts.room_name = lobby.rtc_room_name
		opts.audio_status = EOS.RTCAudio.RTCAudioStatus.Disabled if muted else EOS.RTCAudio.RTCAudioStatus.Enabled
		var ret: Dictionary = await EOS.RTCAudio.RTCAudioInterface.update_sending(opts).completed
		if not EOS.is_success(ret):
			return HUtil._report_result(self, operation, ret.result_code)
		if HUtil._check_diff_and_set_dict(rtc_state, "is_audio_output_disabled", ret.audio_status == EOS.RTCAudio.RTCAudioStatus.Disabled, "member:" + product_user_id):
			rtc_state_updated.emit()
			lobby.lobby_updated.emit()
		return HUtil._report_result(self, operation, EOS.Result.Success)

	_log.debug("%s member: product_user_id=%s" % ["Muting" if muted else "Unmuting", product_user_id])
	var receive_opts := EOS.RTCAudio.UpdateReceivingOptions.new()
	receive_opts.room_name = lobby.rtc_room_name
	receive_opts.participant_id = product_user_id
	receive_opts.audio_enabled = not muted
	var receive_ret: Dictionary = await EOS.RTCAudio.RTCAudioInterface.update_receiving(receive_opts).completed
	if not EOS.is_success(receive_ret):
		return HUtil._report_result(self, operation, receive_ret.result_code)
	if HUtil._check_diff_and_set_dict(rtc_state, "is_locally_muted", receive_ret.audio_enabled == false, "member:" + product_user_id):
		rtc_state_updated.emit()
		lobby.lobby_updated.emit()
	return HUtil._report_result(self, operation, EOS.Result.Success)


## Hard mute or unhard mute this member for everyone in the lobby, depending on [param muted]. A hard muted member can't speak but still hears the others. Only the lobby owner can do this.[br]
## Returns [code]true[/code] when it worked
func set_hard_muted_async(muted: bool) -> bool:
	var operation := "HLobbyMember.set_hard_muted_async"
	if not HUtil._check_ready(self, operation):
		return false
	var lobby := get_lobby()
	if not lobby or lobby.lobby_id == "":
		return HUtil._report_problem(self, operation, EOS.Result.InvalidState, _LOBBY_GONE)
	if not lobby.is_owner():
		return HUtil._report_result(self, operation, EOS.Result.LobbyNotOwner)
	_log.debug("%s member: product_user_id=%s" % ["Hard-muting" if muted else "Un hard-muting", product_user_id])

	var opts := EOS.Lobby.HardMuteMemberOptions.new()
	opts.lobby_id = lobby.lobby_id
	opts.target_user_id = product_user_id
	opts.hard_mute = muted
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.hard_mute_member(opts).completed
	if not EOS.is_success(ret):
		return HUtil._report_result(self, operation, ret.result_code)

	if HUtil._check_diff_and_set_dict(rtc_state, "is_hard_muted", muted, "member:" + product_user_id):
		rtc_state_updated.emit()
		lobby.lobby_updated.emit()
	return HUtil._report_result(self, operation, EOS.Result.Success)


## Kick this member from the lobby. Only the lobby owner can kick a member. Returns [code]true[/code] when it worked.[br]
## The local player can't kick themselves: on the local member ([method is_self]) it fails with [code]EOS.Result.InvalidParameters[/code] without changing the lobby. Use [method HLobby.leave_async] to leave
func kick_async() -> bool:
	var operation := "HLobbyMember.kick_async"
	if not HUtil._check_ready(self, operation):
		return false
	var lobby := get_lobby()
	if not lobby or lobby.lobby_id == "":
		return HUtil._report_problem(self, operation, EOS.Result.InvalidState, _LOBBY_GONE)
	if is_self():
		_log.error("%s failed: the local player can't kick themselves. Use HLobby.leave_async() to leave the lobby" % operation)
		return HUtil._report_result(self, operation, EOS.Result.InvalidParameters, false)
	if not lobby.is_owner():
		return HUtil._report_result(self, operation, EOS.Result.LobbyNotOwner)

	_log.debug("Kicking member: product_user_id=%s" % product_user_id)
	var opts := EOS.Lobby.KickMemberOptions.new()
	opts.lobby_id = lobby.lobby_id
	opts.target_user_id = product_user_id
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.kick_member(opts).completed
	if not EOS.is_success(ret):
		return HUtil._report_result(self, operation, ret.result_code)

	_log.debug("Kick member was successful: product_user_id=%s" % product_user_id)
	return HUtil._report_result(self, operation, EOS.Result.Success)


## Make this member the lobby owner. Only the lobby owner can promote a member. Returns [code]true[/code] when it worked.[br]
## It returns when EOS has accepted the change, a moment before the lobby has it: [method is_owner] and [method HLobby.is_owner] change when [signal HLobby.lobby_owner_changed] is emitted
func promote_async() -> bool:
	var operation := "HLobbyMember.promote_async"
	if not HUtil._check_ready(self, operation):
		return false
	var lobby := get_lobby()
	if not lobby or lobby.lobby_id == "":
		return HUtil._report_problem(self, operation, EOS.Result.InvalidState, _LOBBY_GONE)
	if not lobby.is_owner():
		return HUtil._report_result(self, operation, EOS.Result.LobbyNotOwner)

	_log.debug("Promoting member: product_user_id=%s" % product_user_id)
	var opts := EOS.Lobby.PromoteMemberOptions.new()
	opts.lobby_id = lobby.lobby_id
	opts.target_user_id = product_user_id
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.promote_member(opts).completed
	if not EOS.is_success(ret):
		return HUtil._report_result(self, operation, ret.result_code)

	_log.debug("Promote member was successful: product_user_id=%s" % product_user_id)
	return HUtil._report_result(self, operation, EOS.Result.Success)


## Deprecated: use [method set_muted_async] instead.
func toggle_mute_member_async() -> bool:
	return await set_muted_async(not is_muted())


## Deprecated: use [method set_hard_muted_async] instead.
func toggle_hard_mute_member_async() -> bool:
	return await set_hard_muted_async(not is_hard_muted())


## Deprecated: use [method kick_async] instead.
func kick_member_async() -> bool:
	return await kick_async()


## Deprecated: use [method promote_async] instead.
func promote_member_async() -> bool:
	return await promote_async()


## Returns true if the member is the current logged in user
func is_self() -> bool:
	return product_user_id == HUtil._local_user_id()


## Returns the [HLobby] this member belongs to, or [code]null[/code] if the lobby no longer exists.
func get_lobby() -> HLobby:
	return _lobby_ref.get_ref()

#endregion
