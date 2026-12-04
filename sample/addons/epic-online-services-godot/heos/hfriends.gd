extends Node

#region Signals

#endregion


#region Public vars

## Result of the last call on HFriends that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars 

var _log = HLog.logger("HFriends")

#endregion


#region Built-in methods

func _ready() -> void:
	pass

#endregion


#region Public methods

## Returns an [Array] of user info [Dictionary] representing all the user's friends, in the SDK's friend order.
## The user info of all friends is queried at the same time. A friend whose user info can't be queried is left out.
## See [method HAuth.get_user_info_async] for the return type of user info
func get_friends_async() -> Array:
	_log.debug("Getting friends...")

	var query_opts = EOS.Friends.QueryFriendsOptions.new()
	var ret = await EOS.Friends.FriendsInterface.query_friends(query_opts).completed

	if not EOS.is_success(ret):
		_log.error("Failed to query friends: result_code=%s" % EOS.result_str(ret))
		HUtil._report_result(self, "HFriends.get_friends_async", ret.result_code)
		return []
	
	var get_count_opts = EOS.Friends.GetFriendsCountOptions.new()
	var friends_count: int = EOS.Friends.FriendsInterface.get_friends_count(get_count_opts)

	var friend_ids: Array[String] = []
	var requests: Array[EOSGRequest] = []
	for i: int in friends_count:
		var opts = EOS.Friends.GetFriendAtIndexOptions.new()
		opts.index = i

		var friend_epic_account_id: String = EOS.Friends.FriendsInterface.get_friend_at_index(opts)
		friend_ids.append(friend_epic_account_id)
		requests.append(HAuth._query_user_info(friend_epic_account_id))

	var user_infos = []
	for i: int in requests.size():
		var request: EOSGRequest = requests[i]
		var query_ret: Dictionary = request.get_result() if request.is_done() else await request.completed
		var user_info_ret: Dictionary = HAuth._copy_user_info(query_ret, friend_ids[i])
		if user_info_ret.user_info:
			user_infos.append(user_info_ret.user_info)
	HUtil._report_result(self, "HFriends.get_friends_async", EOS.Result.Success)
	return user_infos

#endregion


#region Private methods


#endregion
