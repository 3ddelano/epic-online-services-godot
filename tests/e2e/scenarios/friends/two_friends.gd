extends "../../scenario.gd"

const TITLE := "Two Epic accounts that are friends find each other in their friends lists and read each other's user info"
const PLAYERS := {"first": "epic", "second": "epic"}
const COVERS := ["HFriends.get_friends_async", "HUserInfo.is_friend", "HUserInfo.from_user_info", "HAuth.get_user_info_async", "HAuth.has_epic_account"]


func first() -> void:
	await _play("second")


func second() -> void:
	await _play("first")


func _play(other: String) -> void:
	then("%s is logged in with an Epic account" % role, HAuth.has_epic_account() and HAuth.epic_account_id != "" and HAuth.display_name != "")
	publish(role + "_account", {"id": HAuth.epic_account_id, "name": HAuth.display_name})
	var account: Variant = await receive(other + "_account")
	if not account is Dictionary:
		return
	var other_id: String = account.id
	if not await given_friends_with(other_id):
		return
	var other_name: String = account.name
	leaves_private(other_name)
	var changes := {"count": 0, "other": EOS.Friends.FriendsStatus.Friends}
	HFriends.friends_updated.connect(func(id: String, _previous: EOS.Friends.FriendsStatus, current: EOS.Friends.FriendsStatus) -> void:
		changes.count += 1
		if id == other_id:
			changes.other = current
	)

	when("%s reads its friends list, again while EOS reports %s as removed for a moment after the login" % [role, other])
	var read := {"friends": [] as Array[HUserInfo], "failed": false}
	var lists_other := func() -> bool:
		read.friends = await HFriends.get_friends_async()
		read.failed = read.failed or HFriends.last_result != EOS.Result.Success
		return read.friends.any(func(friend: HUserInfo) -> bool: return friend.user_id == other_id)
	if not await then_eventually("the list has %s" % other, lists_other, 10.0):
		return
	then("get_friends_async reported no failure on any read", not read.failed, result_of(HFriends))
	var friends: Array[HUserInfo] = read.friends
	var entries: Array[HUserInfo] = friends.filter(func(friend: HUserInfo) -> bool: return friend.user_id == other_id)
	then_equal("%s is in it once" % other, entries.size(), 1)
	var friend: HUserInfo = entries[0]
	then("as a friend, not a pending request", friend.is_friend() and friend.friend_status == EOS.Friends.FriendsStatus.Friends)
	then("with the display name %s signed in with" % other, friend.display_name == other_name and friend.display_name_sanitized != "")
	then("HFriends.friends holds the same entries", HFriends.friends.map(func(entry: HUserInfo) -> String: return entry.user_id) == friends.map(func(entry: HUserInfo) -> String: return entry.user_id))
	friends.clear()
	then("the returned list is a copy: clearing it leaves HFriends.friends alone", not HFriends.friends.is_empty())

	when("%s reads the user info of %s" % [role, other])
	var info: HUserInfo = await HAuth.get_user_info_async(other_id)
	if then_done("get_user_info_async returns it", info != null, HAuth):
		then("with the id and display name of %s" % other, info.user_id == other_id and info.display_name == other_name)
		then_equal("friend_status is NotFriends here, since only HFriends fills it", info.friend_status, EOS.Friends.FriendsStatus.NotFriends)

	when("%s reads its own user info" % role)
	var own: HUserInfo = await HAuth.get_user_info_async()
	then("get_user_info_async returns the local account by default", own != null and own.user_id == HAuth.epic_account_id and own.display_name == HAuth.display_name, result_of(HAuth))

	when("%s reads the user info of an id that is not an Epic account id" % role)
	then_failed("get_user_info_async fails with InvalidParameters", await HAuth.get_user_info_async("not-an-id") == null, HAuth, "HAuth.get_user_info_async", EOS.Result.InvalidParameters)

	when("%s passes its product user id, which has the form of an Epic account id" % role)
	then_failed("get_user_info_async fails with NotFound", await HAuth.get_user_info_async(HAuth.product_user_id) == null, HAuth, "HAuth.get_user_info_async", EOS.Result.NotFound)

	when("%s sends, accepts and rejects a friend request with an id that is not an Epic account id" % role)
	then_failed("send_invite_async fails with InvalidParameters before it reaches EOS", not await HFriends.send_invite_async("not-an-id"), HFriends, "HFriends.send_invite_async", EOS.Result.InvalidParameters)
	then_failed("accept_invite_async too", not await HFriends.accept_invite_async("not-an-id"), HFriends, "HFriends.accept_invite_async", EOS.Result.InvalidParameters)
	then_failed("reject_invite_async too", not await HFriends.reject_invite_async(""), HFriends, "HFriends.reject_invite_async", EOS.Result.InvalidParameters)

	when("a game builds an HUserInfo from a low-level Dictionary")
	var built: HUserInfo = HUserInfo.from_user_info({"user_id": other_id, "display_name": other_name, "country": "IN"})
	then("from_user_info fills the fields it has and leaves the others empty", built.user_id == other_id and built.display_name == other_name and built.country == "IN" and built.nickname == "" and not built.is_friend())
	await then_eventually("friends_updated leaves %s a friend, since nothing changed for good" % other, func() -> bool: return changes.other == EOS.Friends.FriendsStatus.Friends, 5.0, "%d updates" % changes.count)
	publish(role + "_done")
	await receive(other + "_done")
