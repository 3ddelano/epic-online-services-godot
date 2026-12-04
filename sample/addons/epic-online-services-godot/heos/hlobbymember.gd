## A high-level lobby member wrapper for EOSG
class_name HLobbyMember
extends BaseClass


#region Signals

## Emitted when the member's rtc state changes
signal rtc_state_updated

#endregion


#region Public vars

## Result of the last call on this member that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

var product_user_id: String

## The member's Epic account id, or empty if they have no linked Epic account.[br]
## Filled in asynchronously after the member is first seen. [signal HLobby.lobby_updated] is emitted when it arrives.[br]
## Stays empty in lobbies returned by a search, which carry no member ids.
var epic_account_id: String

## The member's display name, or empty if they have none.[br]
## Filled in asynchronously after the member is first seen. [signal HLobby.lobby_updated] is emitted when it arrives.[br]
## Stays empty in lobbies returned by a search, which carry no member ids.
var display_name: String

## [Array] of [Dictionary] having {"key": String, "value": Variant, "visibility": [enum EOS.Lobby.LobbyAttributeVisibility] }
var attributes: Array[Dictionary] = []

## The member's voice state: [code]is_in_rtc_room[/code], [code]is_talking[/code], [code]is_locally_muted[/code], [code]is_hard_muted[/code] and [code]is_audio_output_disabled[/code] ([bool] each)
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

var _log := HLog.logger("HLobbyMember")

#endregion


#region Built-in methods

func _init(p_lobby: HLobby) -> void:
	super._init("HLobbyMember")

	_lobby_ref = weakref(p_lobby)

#endregion


#region Public methods

## Returns the member's attribute [param key] as a [Dictionary] with [code]key[/code], [code]value[/code] and [code]visibility[/code], or an empty [Dictionary] if not found. Keys are case-insensitive
func get_attribute(key: String) -> Dictionary:
	for attr: Dictionary in attributes:
		if attr.key.nocasecmp_to(key) == 0:
			return attr
	return {}


## Returns the value of the member's attribute [param key], or [param default] if the member has none
func get_attribute_value(key: String, default: Variant = null) -> Variant:
	var attr: Dictionary = get_attribute(key)
	return attr.value if attr else default


## Returns true if this member is muted
func is_muted() -> bool:
	if HAuth.product_user_id == product_user_id:
		return rtc_state.is_audio_output_disabled
	else:
		return rtc_state.is_locally_muted


## Returns true if this member is hard muted
func is_hard_muted() -> bool:
	return rtc_state.is_hard_muted


## Returns true if this member is the lobby owner
func is_owner() -> bool:
	var lobby := get_lobby()
	return lobby != null and lobby.owner_product_user_id == product_user_id


## Mute/Unmute this member.
## If the member is the current user, it will mute/unmute the audio output.
## If the member is a remote user, it will locally mute/unmute the remote user's audio.
func toggle_mute_member_async() -> bool:
	var _is_muted := is_muted()
	var action: String = "Unmuting" if _is_muted else "Muting"

	var lobby := get_lobby()
	if not lobby or not lobby.rtc_room_name:
		return HUtil._report_result(self, "HLobbyMember.toggle_mute_member_async", EOS.Result.InvalidState)
	
	if HAuth.product_user_id == product_user_id:
		_log.debug("%s ourself" % action)
		
		var opts: EOS.RTCAudio.UpdateSendingOptions = EOS.RTCAudio.UpdateSendingOptions.new()
		opts.room_name = lobby.rtc_room_name
		opts.audio_status = EOS.RTCAudio.RTCAudioStatus.Enabled if _is_muted else EOS.RTCAudio.RTCAudioStatus.Disabled
		
		var ret: Dictionary = await EOS.RTCAudio.RTCAudioInterface.update_sending(opts).completed
		if not EOS.is_success(ret):
			_log.error("Failed to update audio sending: result_code=%s" % EOS.result_str(ret))
			return HUtil._report_result(self, "HLobbyMember.toggle_mute_member_async", ret.result_code)
		
		var did_update: bool = HUtil._check_diff_and_set_dict(rtc_state, "is_audio_output_disabled", ret.audio_status == EOS.RTCAudio.RTCAudioStatus.Disabled, "member:" + product_user_id)
		if did_update:
			rtc_state_updated.emit()
			lobby.lobby_updated.emit()

		return HUtil._report_result(self, "HLobbyMember.toggle_mute_member_async", EOS.Result.Success)
	else:
		_log.debug("%s member: product_user_id=%s" % [action, product_user_id])
		var opts: EOS.RTCAudio.UpdateReceivingOptions = EOS.RTCAudio.UpdateReceivingOptions.new()
		opts.room_name = lobby.rtc_room_name
		opts.participant_id = product_user_id
		opts.audio_enabled = _is_muted

		var ret: Dictionary = await EOS.RTCAudio.RTCAudioInterface.update_receiving(opts).completed
		if not EOS.is_success(ret):
			_log.error("Failed to update audio receiving: result_code=%s" % EOS.result_str(ret))
			return HUtil._report_result(self, "HLobbyMember.toggle_mute_member_async", ret.result_code)
		
		var did_update: bool = HUtil._check_diff_and_set_dict(rtc_state, "is_locally_muted", ret.audio_enabled == false, "member:" + product_user_id)
		if did_update:
			rtc_state_updated.emit()
			lobby.lobby_updated.emit()
	
	return HUtil._report_result(self, "HLobbyMember.toggle_mute_member_async", EOS.Result.Success)


## Hard mute this member in the lobby, can't speak but can hear other members of the lobby
func toggle_hard_mute_member_async() -> bool:
	var lobby := get_lobby()
	if not lobby:
		return HUtil._report_result(self, "HLobbyMember.toggle_hard_mute_member_async", EOS.Result.InvalidState)
	if not lobby.is_owner():
		return HUtil._report_result(self, "HLobbyMember.toggle_hard_mute_member_async", EOS.Result.LobbyNotOwner)
	var _is_hard_muted := is_hard_muted()
	var action: String = "Un hard-muting" if _is_hard_muted else "Hard-muting"
	_log.debug("%s member: product_user_id=%s" % [action, product_user_id])

	var opts: EOS.Lobby.HardMuteMemberOptions = EOS.Lobby.HardMuteMemberOptions.new()
	opts.lobby_id = lobby.lobby_id
	opts.target_user_id = product_user_id
	opts.hard_mute = not _is_hard_muted
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.hard_mute_member(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to %s member: result_code=%s" % [action, EOS.result_str(ret)])
		return HUtil._report_result(self, "HLobbyMember.toggle_hard_mute_member_async", ret.result_code)
	
	rtc_state.is_hard_muted = not _is_hard_muted
	rtc_state_updated.emit()
	lobby.lobby_updated.emit()
	
	return HUtil._report_result(self, "HLobbyMember.toggle_hard_mute_member_async", EOS.Result.Success)


## Kick this member from the lobby. Only lobby owner can kick a member.
func kick_member_async() -> bool:
	var lobby := get_lobby()
	if not lobby:
		return HUtil._report_result(self, "HLobbyMember.kick_member_async", EOS.Result.InvalidState)
	if not lobby.is_owner():
		return HUtil._report_result(self, "HLobbyMember.kick_member_async", EOS.Result.LobbyNotOwner)
	
	_log.debug("Kicking member: product_user_id=%s" % product_user_id)

	var opts := EOS.Lobby.KickMemberOptions.new()
	opts.lobby_id = lobby.lobby_id
	opts.target_user_id = product_user_id

	var ret: Dictionary = await EOS.Lobby.LobbyInterface.kick_member(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to kick member: result_code=%s" % EOS.result_str(ret))
		return HUtil._report_result(self, "HLobbyMember.kick_member_async", ret.result_code)
	
	_log.debug("Kick member was successful: product_user_id=%s" % product_user_id)

	return HUtil._report_result(self, "HLobbyMember.kick_member_async", EOS.Result.Success)


## Promote another member to the lobby owner. Only the lobby owner can promote a member.
func promote_member_async() -> bool:
	var lobby := get_lobby()
	if not lobby:
		return HUtil._report_result(self, "HLobbyMember.promote_member_async", EOS.Result.InvalidState)
	if not lobby.is_owner():
		return HUtil._report_result(self, "HLobbyMember.promote_member_async", EOS.Result.LobbyNotOwner)
	
	_log.debug("Promoting member: product_user_id=%s" % product_user_id)

	var opts := EOS.Lobby.PromoteMemberOptions.new()
	opts.lobby_id = lobby.lobby_id
	opts.target_user_id = product_user_id
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.promote_member(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to promote member: result_code=%s" % EOS.result_str(ret))
		return HUtil._report_result(self, "HLobbyMember.promote_member_async", ret.result_code)
	
	_log.debug("Promote member was successful: product_user_id=%s" % product_user_id)
	
	return HUtil._report_result(self, "HLobbyMember.promote_member_async", EOS.Result.Success)


## Returns true if the member is the current logged in user
func is_self() -> bool:
	return product_user_id == HAuth.product_user_id


## Returns the [HLobby] this member belongs to, or [code]null[/code] if the lobby no longer exists.
func get_lobby() -> HLobby:
	return _lobby_ref.get_ref()

#endregion
