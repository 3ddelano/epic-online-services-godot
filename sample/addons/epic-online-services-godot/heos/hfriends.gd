## Autoload that gets the friends list of the logged in Epic account.
extends Node

#region Signals

## Emitted when the local user's friend list changes: a friend request is sent or received, accepted or rejected, or a friend is removed.[br]
## [param epic_account_id] is the other user. [param previous_status] and [param current_status] tell what changed, for example [code]EOS.Friends.FriendsStatus.InviteReceived[/code] for a new friend request, or [code]Friends[/code] to [code]NotFriends[/code] for a removed friend.[br]
## [member friends] is already updated when it is emitted.[br]
## Within a few seconds of a login, EOS sometimes reports a friend as removed and, about half a second later, as a friend again. This is emitted for both changes, so wait a moment before acting on a removal, for example before taking the friend off the screen
signal friends_updated(epic_account_id: String, previous_status: EOS.Friends.FriendsStatus, current_status: EOS.Friends.FriendsStatus)

#endregion


#region Public vars

## Read-only. Result of the last call on HFriends that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

## The local user's friend list as [HUserInfo], the same entries [method get_friends_async] returns: friends and pending friend requests, told apart by [member HUserInfo.friend_status]. Filled by [method get_friends_async], then kept up to date as [signal friends_updated] is emitted, and cleared on logout
var friends: Array[HUserInfo] = []

#endregion


#region Private vars 

var _log := HLog.logger("HFriends")

#endregion


#region Built-in methods

func _ready() -> void:
	IEOS.friends_interface_friends_update.connect(_on_friends_interface_friends_update)
	HUtil._autoload(^"/root/HAuth").logged_out.connect(_on_auth_logged_out)

#endregion


#region Public methods

## Returns the user's friends as an [Array] of [HUserInfo], in the SDK's friend order, and stores it in [member friends]. Returns an empty [Array] on failure.[br]
## The list also has the friend requests the user sent or received: [member HUserInfo.friend_status] is [code]Friends[/code] for a friend, and [code]InviteSent[/code] or [code]InviteReceived[/code] for a request. [method HUserInfo.is_friend] checks for a friend.[br]
## The user info of all friends is queried at the same time. A friend whose user info can't be queried is left out.[br]
## A list read while EOS reports a friend as removed for a moment after a login (see [signal friends_updated]) doesn't have that friend, and [signal friends_updated] is emitted when the friend is back.
func get_friends_async() -> Array[HUserInfo]:
	if not HUtil._check_ready(self, "HFriends.get_friends_async", HUtil._NEEDS_EPIC_ACCOUNT):
		return []
	_log.debug("Getting friends...")

	var query_opts := EOS.Friends.QueryFriendsOptions.new()
	var ret: Dictionary = await EOS.Friends.FriendsInterface.query_friends(query_opts).completed

	if not EOS.is_success(ret):
		HUtil._report_result(self, "HFriends.get_friends_async", ret.result_code)
		return []
	
	var friend_ids: PackedStringArray = EOS.Friends.FriendsInterface.get_all_friends(EOS.Friends.GetAllFriendsOptions.new())
	var auth: Node = HUtil._autoload(^"/root/HAuth")
	var requests: Array[EOSGRequest] = []
	for friend_epic_account_id: String in friend_ids:
		requests.append(auth._query_user_info(friend_epic_account_id))

	var user_infos: Array[HUserInfo] = []
	for i: int in requests.size():
		var request: EOSGRequest = requests[i]
		var query_ret: Dictionary = request.get_result() if request.is_done() else await request.completed
		var user_info_ret: Dictionary = auth._copy_user_info(query_ret, friend_ids[i])
		if user_info_ret.user_info:
			var user_info: HUserInfo = user_info_ret.user_info
			user_info.friend_status = _get_status(friend_ids[i])
			user_infos.append(user_info)
	friends = user_infos
	HUtil._report_result(self, "HFriends.get_friends_async", EOS.Result.Success)
	return user_infos.duplicate()


## Sends a friend request to the user with [param epic_account_id]. Returns [code]true[/code] when EOS sent it, not when the user accepted it: [signal friends_updated] is emitted when they do.[br]
## [param epic_account_id] is an Epic account id, like [member HUserInfo.user_id]: an id that isn't one fails with [code]EOS.Result.InvalidParameters[/code]. A product user id has the same form, so EOS gets it and fails with [code]EOS.Result.NotConfigured[/code]
func send_invite_async(epic_account_id: String) -> bool:
	var operation := "HFriends.send_invite_async"
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT) or not HUtil._check_epic_account_ids(self, operation, PackedStringArray([epic_account_id])):
		return false
	var opts := EOS.Friends.SendInviteOptions.new()
	opts.target_user_id = epic_account_id
	var ret: Dictionary = await EOS.Friends.FriendsInterface.send_invite(opts).completed
	return _report_invite_result(operation, ret.result_code)


## Accepts the friend request from the user with [param epic_account_id]. Returns [code]true[/code] when it worked.[br]
## [param epic_account_id] is an Epic account id, like [member HUserInfo.user_id]: an id that isn't one fails with [code]EOS.Result.InvalidParameters[/code]. A product user id has the same form, so EOS gets it and fails as for a user who sent no request, with [code]EOS.Result.FriendsNoInvitation[/code]
func accept_invite_async(epic_account_id: String) -> bool:
	var operation := "HFriends.accept_invite_async"
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT) or not HUtil._check_epic_account_ids(self, operation, PackedStringArray([epic_account_id])):
		return false
	var opts := EOS.Friends.AcceptInviteOptions.new()
	opts.target_user_id = epic_account_id
	var ret: Dictionary = await EOS.Friends.FriendsInterface.accept_invite(opts).completed
	return _report_invite_result(operation, ret.result_code)


## Rejects the friend request from the user with [param epic_account_id]. Returns [code]true[/code] when it worked.[br]
## [param epic_account_id] is an Epic account id, like [member HUserInfo.user_id]: an id that isn't one fails with [code]EOS.Result.InvalidParameters[/code]. A product user id has the same form, so EOS gets it and fails as for a user who sent no request, with [code]EOS.Result.FriendsNoInvitation[/code]
func reject_invite_async(epic_account_id: String) -> bool:
	var operation := "HFriends.reject_invite_async"
	if not HUtil._check_ready(self, operation, HUtil._NEEDS_EPIC_ACCOUNT) or not HUtil._check_epic_account_ids(self, operation, PackedStringArray([epic_account_id])):
		return false
	var opts := EOS.Friends.RejectInviteOptions.new()
	opts.target_user_id = epic_account_id
	var ret: Dictionary = await EOS.Friends.FriendsInterface.reject_invite(opts).completed
	return _report_invite_result(operation, ret.result_code)

#endregion


#region Private methods


func _report_invite_result(operation: String, result_code: EOS.Result) -> bool:
	if result_code != EOS.Result.NotConfigured:
		return HUtil._report_result(self, operation, result_code)
	_log.error("%s failed: result_code=NotConfigured. EOS also returns it for an id that is not an Epic account id, such as a product user id" % operation)
	return HUtil._report_result(self, operation, result_code, false)


func _get_status(epic_account_id: String) -> EOS.Friends.FriendsStatus:
	var opts := EOS.Friends.GetStatusOptions.new()
	opts.target_user_id = epic_account_id
	return EOS.Friends.FriendsInterface.get_status(opts)


func _find_friend(epic_account_id: String) -> int:
	for i: int in friends.size():
		if friends[i].user_id == epic_account_id:
			return i
	return -1


func _on_friends_interface_friends_update(data: Dictionary) -> void:
	var epic_account_id: String = data.get("target_user_id", "")
	var previous_status: EOS.Friends.FriendsStatus = data.get("previous_status", EOS.Friends.FriendsStatus.NotFriends)
	var current_status: EOS.Friends.FriendsStatus = data.get("current_status", EOS.Friends.FriendsStatus.NotFriends)
	var index := _find_friend(epic_account_id)
	if current_status == EOS.Friends.FriendsStatus.NotFriends:
		if index != -1:
			friends.remove_at(index)
	elif index != -1:
		friends[index].friend_status = current_status
	else:
		var user_info_ret: Dictionary = await HUtil._autoload(^"/root/HAuth")._get_user_info_async(epic_account_id)
		var found := _find_friend(epic_account_id)
		if found != -1:
			friends[found].friend_status = current_status
		elif user_info_ret.user_info:
			var user_info: HUserInfo = user_info_ret.user_info
			user_info.friend_status = current_status
			friends.append(user_info)
	friends_updated.emit(epic_account_id, previous_status, current_status)


func _on_auth_logged_out() -> void:
	friends.clear()

#endregion
