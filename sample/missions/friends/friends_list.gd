extends Mission

var _friends: DataTable
var _friend_ids: Array = []


func lead() -> String:
	return "Friends come from the player's Epic account, so they are the same in every game that uses Epic Account Services. You fetch the list, read each friend's name, and check how you stand with Player 2."


func how_it_works() -> String:
	return "The Friends interface keeps a local copy of the friends list. [b]query_friends[/b] refreshes it from the backend; after that the count and index getters read the copy without another request.\n\nFriends only hands out Epic account IDs. To show names you ask [b]UserInfo[/b] for each one.\n\nWhen the list changes (a request is accepted, a friend is removed), the SDK raises [code]friends_update[/code] so you can refresh just that friend.\n\nThis mission shows the SDK calls. In a game, the plugin's [b]HFriends[/b] autoload does this for you: [b]HFriends.get_friends_async[/b] returns the friends with their names, [b]HFriends.friends[/b] keeps that list up to date, and its [b]friends_updated[/b] signal reports each change."


func docs() -> Array:
	return [
		["Friends interface", "https://dev.epicgames.com/docs/epic-account-services/eos-friends-interface"],
		["UserInfo interface", "https://dev.epicgames.com/docs/epic-account-services/eos-user-info-interface"],
	]


func build() -> void:
	var query := add_step("query", "Fetch your friends list", "Ask the backend for the latest list.")
	query.add_action("Query friends", _query, true)

	var list := add_step("list", "Show names and status", "Read each friend from the local copy and look up their display name.")
	_friends = table(["Friend", "Status"], "No friends read yet. Add some in the Epic Games Launcher to see them here.")
	list.add_body(_friends)
	list.add_action("Read list", _read_list, true)

	var partner := add_step("partner", "Check how you stand with Player 2", "Read your friendship status with the player in the other window.")
	partner.add_action("Check status", _check_partner, true)

	IEOS.friends_interface_friends_update.connect(_on_friends_update)


func on_start() -> void:
	if not HAuth.has_epic_account():
		for id in ["query", "list", "partner"]:
			skip(id, "Signed in without an Epic account. Sign in with the Dev Auth Tool or Account Portal to use Friends.")


func _query() -> void:
	waiting("query", "Querying friends…")
	#region query
	var opts := EOS.Friends.QueryFriendsOptions.new()
	var ret: Dictionary = await track(EOS.Friends.FriendsInterface.query_friends(opts), "query_friends").completed
	#endregion
	if not ok(ret):
		failed("query", ret)
		return
	var count := EOS.Friends.FriendsInterface.get_friends_count(EOS.Friends.GetFriendsCountOptions.new())
	done("query", "%d friend%s on this account." % [count, "" if count == 1 else "s"])


func _read_list() -> void:
	waiting("list", "Reading friends…")
	_friends.clear()
	_friend_ids.clear()
	#region list
	var count := EOS.Friends.FriendsInterface.get_friends_count(EOS.Friends.GetFriendsCountOptions.new())
	for i in count:
		var at := EOS.Friends.GetFriendAtIndexOptions.new()
		at.index = i
		var friend_id := EOS.Friends.FriendsInterface.get_friend_at_index(at)
		var status_opts := EOS.Friends.GetStatusOptions.new()
		status_opts.target_user_id = friend_id
		var status := EOS.Friends.FriendsInterface.get_status(status_opts)
		_friend_ids.append(friend_id)
		var name := await _display_name(friend_id)
		_friends.add_row([name, str(EOS.Friends.FriendsStatus.find_key(status))])
	#endregion
	done("list", "%d friend%s listed." % [count, "" if count == 1 else "s"] if count > 0 else "Your friends list is empty. Add friends in the Epic Games Launcher and query again.")


func _display_name(friend_id: String) -> String:
	if PlayerLink.anonymize:
		return "Friend %d" % _friend_ids.size()
	#region list
	var query := EOS.UserInfo.QueryUserInfoOptions.new()
	query.target_user_id = friend_id
	await track(EOS.UserInfo.UserInfoInterface.query_user_info(query), "query_user_info").completed
	var copy := EOS.UserInfo.CopyUserInfoOptions.new()
	copy.target_user_id = friend_id
	var info = EOS.UserInfo.UserInfoInterface.copy_user_info(copy).get("user_info")
	#endregion
	return info.get("display_name", "Unknown") if info is Dictionary else "Unknown"


func _check_partner() -> void:
	var partner_epic := PlayerLink.partner_epic_account_id()
	if partner_epic == "":
		failed("partner", "Add Player 2 with an Epic account (Dev Auth credential) first, then check again.")
		return
	#region partner
	var opts := EOS.Friends.GetStatusOptions.new()
	opts.target_user_id = partner_epic
	var status := EOS.Friends.FriendsInterface.get_status(opts)
	#endregion
	var text := str(EOS.Friends.FriendsStatus.find_key(status))
	Activity.note("get_status", "%s: %s" % [partner_name(), text])
	if status == EOS.Friends.FriendsStatus.Friends:
		done("partner", "You and %s are friends." % partner_name())
	else:
		done("partner", "Status with %s: %s. Friend requests are sent from the Epic Games Launcher or the overlay." % [partner_name(), text])


func _on_friends_update(data: Dictionary) -> void:
	if is_step_done("list"):
		toast("Friends list changed for %s. Read the list again to refresh." % who(data.get("target_user_id", "")))
