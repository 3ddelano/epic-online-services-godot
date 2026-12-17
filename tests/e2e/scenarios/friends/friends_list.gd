extends "../../scenario.gd"

const TITLE := "A player with an Epic account reads its friends list"
const PLAYERS := {"player": "epic"}
const COVERS := ["HFriends.get_friends_async", "HUserInfo.is_friend"]


func player() -> void:
	when("the player reads its friends list")
	var friends: Array[HUserInfo] = await HFriends.get_friends_async()
	then_equal("get_friends_async succeeds", result_of(HFriends), "Success")
	then("the autoload keeps the same list", HFriends.friends.size() == friends.size())
	var complete: bool = true
	var known_status: bool = true
	for friend: HUserInfo in friends:
		complete = complete and friend.user_id != "" and friend.display_name != ""
		known_status = known_status and (friend.is_friend() or friend.friend_status != EOS.Friends.FriendsStatus.NotFriends)
	then("every entry has an Epic account id and a display name", complete)
	then("every entry is a friend or a pending invite", known_status)
