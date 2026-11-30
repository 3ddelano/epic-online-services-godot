enum LobbyPermissionLevel { PublicAdvertised = 0, JoinViaPresence = 1, InviteOnly = 2}

const SEARCH_BUCKET_ID: String = "bucket"
const SEARCH_MINCURRENT_MEMBERS: String = "mincurrentmembers"
const SEARCH_MINSLOTSAVAILABLE: String = "minslotsavailable"

class GetRtcRoomNameOptions extends BaseClass:
	func _init():
		super._init("GetRtcRoomNameOptions")

	var local_user_id = EOSGRuntime.local_product_user_id
	var lobby_id: String

class LobbyInterface:
	static func get_rtc_room_name(options: GetRtcRoomNameOptions) -> Dictionary:
		return IEOS.lobby_interface_get_rtc_room_name(options)
