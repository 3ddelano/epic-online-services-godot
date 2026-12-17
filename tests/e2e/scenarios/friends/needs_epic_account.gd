extends "../../scenario.gd"

const TITLE := "Friends, presence, user info and the friends overlay fail with InvalidUser for a player without an Epic account"
const PLAYERS := {"player": "device"}
const COVERS := ["HFriends.get_friends_async", "HPresence.get_presence_async", "HPresence.set_presence_async", "HPresence.set_status_async", "HPresence.set_rich_text_async", "HPresence.set_data_async", "HPresence.remove_data_async", "HPresence.set_join_info_async", "HAuth.get_user_info_async", "HAuth.has_epic_account", "HUI.show_friends_async", "HUI.hide_friends_async", "HUI.is_friends_visible"]
const SOME_ACCOUNT := "0123456789abcdef0123456789abcdef"


func player() -> void:
	then("the Device ID player is logged in without an Epic account", HAuth.is_logged_in() and not HAuth.has_epic_account() and HAuth.epic_account_id == "")

	when("the player reads its friends list")
	var friends: Array[HUserInfo] = await HFriends.get_friends_async()
	then_failed("get_friends_async returns an empty list with InvalidUser", friends.is_empty(), HFriends, "HFriends.get_friends_async", EOS.Result.InvalidUser)

	when("the player reads and sets presence")
	then_failed("get_presence_async fails with InvalidUser", await HPresence.get_presence_async(SOME_ACCOUNT) == null, HPresence, "HPresence.get_presence_async", EOS.Result.InvalidUser)
	then_failed("set_presence_async fails with InvalidUser", not await HPresence.set_presence_async(EOS.Presence.Status.Online, "Testing"), HPresence, "HPresence.set_presence_async", EOS.Result.InvalidUser)
	then_failed("set_status_async fails with InvalidUser", not await HPresence.set_status_async(EOS.Presence.Status.Away), HPresence, "HPresence.set_status_async", EOS.Result.InvalidUser)
	then_failed("set_rich_text_async fails with InvalidUser", not await HPresence.set_rich_text_async("Testing"), HPresence, "HPresence.set_rich_text_async", EOS.Result.InvalidUser)
	then_failed("set_data_async fails with InvalidUser", not await HPresence.set_data_async({"e2e": "1"}), HPresence, "HPresence.set_data_async", EOS.Result.InvalidUser)
	then_failed("remove_data_async fails with InvalidUser", not await HPresence.remove_data_async(PackedStringArray(["e2e"])), HPresence, "HPresence.remove_data_async", EOS.Result.InvalidUser)
	then_failed("set_join_info_async fails with InvalidUser", not await HPresence.set_join_info_async("lobby"), HPresence, "HPresence.set_join_info_async", EOS.Result.InvalidUser)

	when("the player reads user info")
	then_failed("get_user_info_async fails with InvalidUser", await HAuth.get_user_info_async(SOME_ACCOUNT) == null, HAuth, "HAuth.get_user_info_async", EOS.Result.InvalidUser)

	when("the player opens and hides the friends list of the overlay")
	then_failed("show_friends_async fails with InvalidUser", not await HUI.show_friends_async(), HUI, "HUI.show_friends_async", EOS.Result.InvalidUser)
	then_failed("hide_friends_async fails with InvalidUser", not await HUI.hide_friends_async(), HUI, "HUI.hide_friends_async", EOS.Result.InvalidUser)
	then_failed("is_friends_visible returns false with InvalidUser", not HUI.is_friends_visible(), HUI, "HUI.is_friends_visible", EOS.Result.InvalidUser)

	when("the player creates a lobby, which needs no Epic account")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag})
	if not then_done("create_lobby_async returns the lobby", lobby != null, HLobbies):
		return
	cleanup("the player destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	then("the lobby is not in the player's presence, whatever HLobbies.presence_enabled says", HLobbies.presence_enabled and not lobby.presence_enabled)
