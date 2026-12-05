extends Mission

const MAPS := ["Margao", "Bellandur", "NewYork"]
const MAP_KEY := "LEVEL"

var _bucket: LineEdit
var _max_members: SpinBox
var _public: CheckBox
var _map: OptionButton
var _results: DataTable
var _lobby_id := ""
var _lobby_public := true


func lead() -> String:
	return "A lobby is a small shared space for players before a match: it has an owner, a member limit and attributes every member can read. Here you host one on your own, give it a map, find it with a search and close it again."


func how_it_works() -> String:
	return "[b]create_lobby[/b] makes you the owner of a new lobby in a bucket (a free-form string that groups lobbies, like a game mode and region). Changes go through a [b]lobby modification[/b]: you get one with [code]update_lobby_modification[/code], add or remove attributes on it, then send it with [code]update_lobby[/code].\n\nOther players find lobbies with a [b]lobby search[/b]: set parameters such as the bucket or an attribute, call [code]find[/code], then copy each result into an [code]EOSGLobbyDetails[/code] to read its info and attributes. Only the owner can change the lobby; [code]destroy_lobby[/code] closes it for everyone."


func docs() -> Array:
	return [
		["Lobby interface", "https://dev.epicgames.com/docs/game-services/lobbies-and-sessions/lobbies"],
		["Lobby API reference", "https://dev.epicgames.com/docs/api-ref/interfaces/lobby"],
	]


func build() -> void:
	var create := add_step("create", "Create a lobby", "Pick a bucket and a size. You become the owner.")
	_bucket = text_input("eosg-sample:lobby", "eosg-sample:lobby")
	_max_members = number_input(2, 16, 4)
	_public = check_input("Public, so searches can find it", true)
	create.add_body(row([field("Bucket", _bucket), field("Max members", _max_members)]))
	create.add_body(_public)
	create.add_action("Create lobby", _create, true)

	var map := add_step("map", "Set the map", "Store the map as a lobby attribute every member can read.")
	_map = option_input(MAPS)
	map.add_body(field("Map", _map))
	map.add_action("Update lobby", _set_map, true)
	map.repeatable = true

	var search := add_step("search", "Find it in a search", "Search the bucket like another player would.")
	_results = table(["Lobby", "Map", "Members", "Owner"], "Search to list the lobbies in this bucket.")
	search.add_body(_results)
	search.add_action("Search", _search, true)
	search.repeatable = true

	var close := add_step("close", "Close the lobby", "Destroy it so it disappears from searches.")
	close.add_action("Destroy lobby", _destroy, true)


func _create() -> void:
	if _bucket.text.strip_edges() == "":
		failed("create", "Type a bucket ID. Every lobby needs one, and searches use it to find the lobby.")
		return
	waiting("create", "Creating the lobby")
	#region create
	var opts := EOS.Lobby.CreateLobbyOptions.new()
	opts.bucket_id = _bucket.text.strip_edges()
	opts.max_lobby_members = int(_max_members.value)
	opts.permission_level = EOS.Lobby.LobbyPermissionLevel.PublicAdvertised if _public.button_pressed else EOS.Lobby.LobbyPermissionLevel.InviteOnly
	opts.presence_enabled = false
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.create_lobby(opts), "create_lobby").completed
	#endregion
	if not ok(ret):
		failed("create", ret)
		return
	_lobby_id = ret.lobby_id
	_lobby_public = _public.button_pressed
	done("create", "Lobby %s created. You are its owner." % short_id(_lobby_id))


func _set_map() -> void:
	var map_name: String = MAPS[_map.selected]
	waiting("map", "Updating the lobby")
	#region map
	var mod_opts := EOS.Lobby.UpdateLobbyModificationOptions.new()
	mod_opts.lobby_id = _lobby_id
	var mod_ret := EOS.Lobby.LobbyInterface.update_lobby_modification(mod_opts)
	if not ok(mod_ret):
		failed("map", mod_ret)
		return
	var modification: EOSGLobbyModification = mod_ret.lobby_modification
	var attr_opts := EOS.Lobby.LobbyModificationAddAttributeOptions.new()
	attr_opts.key = MAP_KEY
	attr_opts.value = map_name
	attr_opts.value_type = EOS.AttributeType.String
	attr_opts.visibility = EOS.Lobby.LobbyAttributeVisibility.Public
	modification.add_attribute(attr_opts)
	var update_opts := EOS.Lobby.UpdateLobbyOptions.new()
	update_opts.lobby_modification = modification
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.update_lobby(update_opts), "update_lobby").completed
	#endregion
	if not ok(ret):
		failed("map", ret)
		return
	done("map", "%s = %s" % [MAP_KEY, map_name])


func _search() -> void:
	waiting("search", "Searching")
	_results.clear()
	#region search
	var search_opts := EOS.Lobby.CreateLobbySearchOptions.new()
	search_opts.max_results = 10
	var search: EOSGLobbySearch = EOS.Lobby.LobbyInterface.create_lobby_search(search_opts).lobby_search
	var param_opts := EOS.Lobby.LobbySearchSetParameterOptions.new()
	param_opts.key = EOS.Lobby.SEARCH_BUCKET_ID
	param_opts.value = _bucket.text.strip_edges()
	param_opts.value_type = EOS.AttributeType.String
	param_opts.comparison_op = EOS.ComparisonOp.Equal
	search.set_parameter(param_opts)
	var find_opts := EOS.Lobby.LobbySearchFindOptions.new()
	find_opts.local_user_id = local_user_id()
	var ret: Dictionary = await track(search.find(find_opts), "lobby_search_find").completed
	var found := false
	var map_opts := EOS.Lobby.LobbyDetailsCopyAttributeByKeyOptions.new()
	map_opts.attr_key = MAP_KEY
	for details in search.copy_all_search_results():
		var info: Dictionary = details.copy_info().lobby_details_info
		var map_attr: Dictionary = details.copy_attribute_by_key(map_opts)
		var map_name = map_attr.attribute.data.value if ok(map_attr) else "-"
		var members := "%d / %d" % [info.max_members - info.available_slots, info.max_members]
		_results.add_row([short_id(info.lobby_id), map_name, members, who(info.lobby_owner_user_id)])
		found = found or info.lobby_id == _lobby_id
	#endregion
	if not ok(ret) and ret.get("result_code") != EOS.Result.NotFound:
		failed("search", ret)
	elif found:
		done("search", "Your lobby is in the results.")
	elif not _lobby_public:
		done("search", "Your lobby is not in the results, as expected: it is invite-only, and searches never list invite-only lobbies. Players join it through an invite instead, as in Invite and join.")
	else:
		failed("search", "Your lobby is not in the results yet. New lobbies can take a few seconds to show up; search again.")


func _destroy() -> void:
	waiting("close", "Destroying the lobby")
	#region close
	var opts := EOS.Lobby.DestroyLobbyOptions.new()
	opts.lobby_id = _lobby_id
	var ret: Dictionary = await track(EOS.Lobby.LobbyInterface.destroy_lobby(opts), "destroy_lobby").completed
	#endregion
	if not ok(ret):
		failed("close", ret)
		return
	_lobby_id = ""
	step("map").repeatable = false
	step("search").repeatable = false
	done("close", "Lobby destroyed. Start over to host another one.")


func cleanup() -> void:
	if _lobby_id != "":
		var opts := EOS.Lobby.DestroyLobbyOptions.new()
		opts.lobby_id = _lobby_id
		Activity.track(EOS.Lobby.LobbyInterface.destroy_lobby(opts), "destroy_lobby")
