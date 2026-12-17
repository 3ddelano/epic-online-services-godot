extends "../../scenario.gd"

const TITLE := "Two players connect EOSGMultiplayerPeer in mesh mode, with no server, and send each other RPCs"
const PLAYERS := {"first": "device", "second": "device"}
const COVERS := []
const EXPECTED_ERRORS := ["Failed to add mesh peer"]
const SOCKET := "E2EMesh"

var _greetings: Array[String] = []


func first() -> void:
	await _play("second")


func second() -> void:
	await _play("first")


func _play(other: String) -> void:
	when("%s creates a mesh peer" % role)
	var peer := EOSGMultiplayerPeer.new()
	then_equal("create_mesh returns OK", peer.create_mesh(SOCKET), OK)
	cleanup("%s closes its peer" % role, _close.bind(peer))
	then("the peer is in mesh mode, connected, with a peer id of its own above 1", peer.get_active_mode() == EOSGMultiplayerPeer.MODE_MESH and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and peer.get_unique_id() > 1)
	multiplayer.multiplayer_peer = peer
	then("add_mesh_peer fails for an id that is not a product user id and for the player's own id", peer.add_mesh_peer("bad") == ERR_INVALID_PARAMETER and peer.add_mesh_peer(HAuth.product_user_id) == ERR_INVALID_PARAMETER)
	publish(role + "_id", HAuth.product_user_id)
	var other_id: String = await receive_text(other + "_id")
	if other_id == "":
		return

	when("%s adds %s as a mesh peer" % [role, other])
	then_equal("add_mesh_peer returns OK", peer.add_mesh_peer(other_id), OK)
	if not await then_eventually("%s is connected to %s" % [role, other], func() -> bool: return peer.has_user_id(other_id) and peer.get_peer_id(other_id) in multiplayer.get_peers(), 60.0):
		return
	then_equal("adding the same player again fails", peer.add_mesh_peer(other_id), ERR_ALREADY_EXISTS)
	var other_peer: int = peer.get_peer_id(other_id)
	then("the other player's peer id is not 1, since a mesh has no server", other_peer > 1 and not multiplayer.is_server())

	when("%s sends %s an RPC" % [role, other])
	then_equal("rpc_id accepts it", rpc_id(other_peer, &"greet", "hello from " + role), OK)
	await then_eventually("%s receives the one from %s" % [role, other], func() -> bool: return ("hello from " + other) in _greetings, 30.0)
	publish(role + "_done")
	await receive(other + "_done")


func _close(peer: EOSGMultiplayerPeer) -> bool:
	if multiplayer.multiplayer_peer == peer:
		multiplayer.multiplayer_peer = null
	peer.close()
	return true


@rpc("any_peer", "call_remote", "reliable")
func greet(text: String) -> void:
	_greetings.append(text)
