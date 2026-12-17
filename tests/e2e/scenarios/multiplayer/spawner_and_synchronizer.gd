extends "../../scenario.gd"

const TITLE := "A MultiplayerSpawner and a MultiplayerSynchronizer replicate nodes over EOS, with spawn data larger than one P2P packet"
const PLAYERS := {"host": "device", "guest": "device"}
const COVERS := ["HMultiplayer.host_async", "HMultiplayer.join_async", "HMultiplayer.get_peer_ids"]
const STORY_SIZE := 5000

var _units: Node
var _spawner: MultiplayerSpawner


func host() -> void:
	_build()
	given("the host has a game with the guest in it, and both have the same spawner")
	if not done(await HMultiplayer.host_async({max_players = 2, bucket_id = tag}), HMultiplayer):
		return
	cleanup("the host leaves the game", _leave)
	publish("lobby_id", HMultiplayer.lobby.lobby_id)
	if not await then_eventually("the host sees the guest", func() -> bool: return HMultiplayer.get_peer_ids().size() == 1, 40.0):
		return
	var guest_peer: int = HMultiplayer.get_peer_ids()[0]

	when("the host spawns a unit it controls, with %d bytes of spawn data, and a unit the guest controls" % STORY_SIZE)
	var mine: Node2D = _spawner.spawn({"name": "HostUnit", "authority": 1, "story": _story(), "x": 10.0})
	var theirs: Node2D = _spawner.spawn({"name": "GuestUnit", "authority": guest_peer, "story": "", "x": 20.0})
	then("both units exist on the host", mine != null and theirs != null and _units.get_child_count() == 2)
	if await receive("guest_has_units") == null:
		return

	when("the host moves its unit")
	mine.position = Vector2(111.0, 222.0)
	mine.rotation = 1.5
	publish("host_moved")
	await then_eventually("the host sees the guest's unit where the guest moved it", func() -> bool: return theirs.position.is_equal_approx(Vector2(333.0, 444.0)), 40.0)
	if await receive("guest_saw_move") == null:
		return

	when("the host frees its unit")
	mine.queue_free()
	publish("host_freed")
	await receive("guest_done")


func guest() -> void:
	_build()
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	if not done(await HMultiplayer.join_async(lobby_id), HMultiplayer):
		return
	cleanup("the guest leaves the game", _leave)

	given("the host spawned two units")
	if not await then_eventually("both appear on the guest", func() -> bool: return _units.get_child_count() == 2, 40.0):
		return
	var host_unit: Node2D = _units.get_node_or_null(^"HostUnit")
	var guest_unit: Node2D = _units.get_node_or_null(^"GuestUnit")
	if not then("under the names the host gave them", host_unit != null and guest_unit != null):
		return
	then_equal("the spawn data arrived whole", str(host_unit.get_meta(&"story", "")) == _story(), true)
	then("each unit starts where it was spawned", is_equal_approx(host_unit.position.x, 10.0) and is_equal_approx(guest_unit.position.x, 20.0))
	then("the host controls its unit and the guest the other", host_unit.get_multiplayer_authority() == 1 and guest_unit.get_multiplayer_authority() == multiplayer.get_unique_id())
	publish("guest_has_units")

	when("the guest moves the unit it controls")
	guest_unit.position = Vector2(333.0, 444.0)
	if await receive("host_moved") == null:
		return
	await then_eventually("the guest sees the host's unit where the host moved it", func() -> bool: return host_unit.position.is_equal_approx(Vector2(111.0, 222.0)) and is_equal_approx(host_unit.rotation, 1.5), 40.0)
	publish("guest_saw_move")

	given("the host freed its unit")
	if await receive("host_freed") == null:
		return
	await then_eventually("it disappears on the guest and the other unit stays", func() -> bool: return _units.get_child_count() == 1 and _units.get_node_or_null(^"GuestUnit") != null, 40.0)
	publish("guest_done")


func _build() -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	_units = Node.new()
	_units.name = "Units"
	add_child(_units)
	_spawner = MultiplayerSpawner.new()
	_spawner.name = "Spawner"
	_spawner.spawn_function = _spawn_unit
	add_child(_spawner)
	_spawner.spawn_path = _spawner.get_path_to(_units)


func _spawn_unit(data: Variant) -> Node:
	var info: Dictionary = data
	var unit := Node2D.new()
	unit.name = info.name
	unit.position.x = info.x
	unit.set_meta(&"story", info.story)
	var config := SceneReplicationConfig.new()
	for property: NodePath in [^".:position", ^".:rotation"]:
		config.add_property(property)
		config.property_set_spawn(property, true)
		config.property_set_replication_mode(property, SceneReplicationConfig.REPLICATION_MODE_ALWAYS)
	var synchronizer := MultiplayerSynchronizer.new()
	synchronizer.name = "Synchronizer"
	synchronizer.replication_config = config
	unit.add_child(synchronizer)
	unit.set_multiplayer_authority(info.authority)
	return unit


func _story() -> String:
	var text := ""
	for index: int in STORY_SIZE:
		text += char(97 + (index * 7 + index / 26) % 26)
	return text


func _leave() -> bool:
	if not HMultiplayer.is_active():
		return true
	return await HMultiplayer.leave_async()
