extends "../../scenario.gd"

const TITLE := "A game that uses EOSGMultiplayerPeer directly accepts and denies connection requests itself, and bad ids fail at once"
const PLAYERS := {"server": "device", "client": "device"}
const COVERS := ["HLobbies.create_lobby_async", "HLobbies.join_by_id_async"]
const TIMEOUT := 300
const EXPECTED_ERRORS := ["Failed to create socket", "Failed to create server", "Failed to create client"]
const SOCKET := "E2ESocket"
const UNKNOWN_ID := "0123456789abcdef0123456789abcdef"

var _pings: Array[String] = []
var _pongs: Array[String] = []


func server() -> void:
	when("the server player creates a peer with a socket name EOS does not take")
	for bad: String in ["", "bad socket!", "a".repeat(33)]:
		var broken := EOSGMultiplayerPeer.new()
		then("create_server fails for a name of %d characters and the peer stays inactive" % bad.length(), broken.create_server(bad) != OK and broken.get_active_mode() == EOSGMultiplayerPeer.MODE_NONE)

	given("the server player has a lobby and a server peer that does not accept requests on its own")
	var lobby: HLobby = await HLobbies.create_lobby_async({max_players = 2, bucket_id = tag})
	if not done(lobby != null, HLobbies):
		return
	cleanup("the server player destroys the lobby", func() -> bool: return not lobby.is_active() or await lobby.destroy_async())
	var peer := EOSGMultiplayerPeer.new()
	then_equal("create_server returns OK", peer.create_server(SOCKET), OK)
	cleanup("the server player closes its peer", _close.bind(peer))
	then("the peer is a server on the socket, connected as peer 1", peer.get_active_mode() == EOSGMultiplayerPeer.MODE_SERVER and peer.get_socket() == SOCKET and peer.get_unique_id() == 1 and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED)
	then_equal("a second create_server on the active peer fails", peer.create_server(SOCKET), ERR_ALREADY_IN_USE)
	then("requests are accepted automatically by default", peer.is_auto_accepting_connection_requests())
	peer.set_auto_accept_connection_requests(false)
	multiplayer.multiplayer_peer = peer
	var requests := {"count": 0}
	peer.incoming_connection_request.connect(func(_data: Dictionary) -> void: requests.count += 1)
	publish("lobby_id", lobby.lobby_id)
	var client_id: String = await receive_text("client_connecting")
	if client_id == "":
		return

	if not await then_eventually("the server gets a connection request from the client", func() -> bool: return peer.get_all_connection_requests().size() == 1, 60.0):
		return
	then("it is waiting, with the client's id, and nobody is connected yet", peer.get_all_connection_requests()[0] == client_id and peer.get_all_peers().is_empty() and requests.count >= 1)

	when("the server accepts or denies an id that sent no request")
	peer.accept_connection_request(UNKNOWN_ID)
	peer.deny_connection_request(UNKNOWN_ID)
	then("the client's request is still waiting", peer.get_all_connection_requests().size() == 1 and peer.get_all_peers().is_empty())

	when("the server accepts the client's request")
	peer.accept_connection_request(client_id)
	if not await then_eventually("the client is connected", func() -> bool: return peer.get_all_peers().size() == 1, 40.0):
		return
	var peer_id: int = peer.get_peer_id(client_id)
	then("the peer maps the client's peer id and product user id both ways", peer_id > 1 and peer.get_peer_user_id(peer_id) == client_id and peer.has_peer(peer_id) and peer.has_user_id(client_id))
	then("and knows nothing of an unknown peer or id", peer.get_peer_user_id(12345) == "" and peer.get_peer_id(UNKNOWN_ID) == 0 and not peer.has_peer(12345) and not peer.has_user_id(UNKNOWN_ID))
	then("no request is waiting", peer.get_all_connection_requests().is_empty())
	then_equal("an RPC to the client is accepted", rpc_id(peer_id, &"ping", "from server"), OK)
	await then_eventually("the client answers it", func() -> bool: return "from server" in _pongs, 30.0)
	publish("connected")

	given("the client closed its peer")
	if await receive("client_closed") == null:
		return
	await then_eventually("the server has no peer left", func() -> bool: return peer.get_all_peers().is_empty(), 60.0)

	given("the client connects again")
	publish("server_saw_close")
	if await receive("client_connecting_again") == null:
		return
	if not await then_eventually("the server gets a second request", func() -> bool: return peer.get_all_connection_requests().size() == 1, 90.0):
		return

	when("the server denies it")
	peer.deny_connection_request(client_id)
	then("no request is waiting and nobody is connected", peer.get_all_connection_requests().is_empty() and peer.get_all_peers().is_empty())
	publish("denied")
	await receive("client_done")

	when("the server closes its peer")
	peer.close()
	then("the peer is inactive", peer.get_active_mode() == EOSGMultiplayerPeer.MODE_NONE and peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED)


func client() -> void:
	var lobby_id: String = await receive_text("lobby_id")
	if lobby_id == "":
		return
	given("the client player is in the server player's lobby")
	var lobby: HLobby = await HLobbies.join_by_id_async(lobby_id)
	if not done(lobby != null, HLobbies):
		return
	cleanup("the client player leaves the lobby", func() -> bool: return not lobby.is_active() or await lobby.leave_async())
	var host_id: String = lobby.owner_product_user_id

	when("the client creates a peer to an id that is not a product user id, or to itself")
	for bad: String in ["", "bad", "0123456789abcdef0123456789abcdeg", HAuth.product_user_id]:
		var broken := EOSGMultiplayerPeer.new()
		var text: String = "its own id" if bad == HAuth.product_user_id else "an id of %d characters" % bad.length()
		then("create_client fails at once for %s and the peer stays inactive" % text, broken.create_client(SOCKET, bad) == ERR_INVALID_PARAMETER and broken.get_active_mode() == EOSGMultiplayerPeer.MODE_NONE)

	when("the client creates a peer to the lobby owner")
	var peer := EOSGMultiplayerPeer.new()
	then_equal("create_client returns OK", peer.create_client(SOCKET, host_id), OK)
	cleanup("the client player closes its peer", _close.bind(peer))
	then("the peer is a client that is connecting", peer.get_active_mode() == EOSGMultiplayerPeer.MODE_CLIENT and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING)
	multiplayer.multiplayer_peer = peer
	publish("client_connecting", HAuth.product_user_id)
	if not await then_eventually("the client is connected once the server accepted", func() -> bool: return peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED, 90.0):
		return
	then("the server is peer 1 with the owner's id, and the client's own peer id is above 1", peer.get_peer_user_id(1) == host_id and peer.get_peer_id(host_id) == 1 and peer.get_unique_id() > 1)
	await then_eventually("the client gets the server's RPC", func() -> bool: return "from server" in _pings, 30.0)
	if await receive("connected") == null:
		return

	when("the client closes its peer")
	peer.close()
	multiplayer.multiplayer_peer = null
	then("the peer is inactive", peer.get_active_mode() == EOSGMultiplayerPeer.MODE_NONE)
	publish("client_closed")
	if await receive("server_saw_close") == null:
		return

	when("the client connects again with a new peer")
	var second := EOSGMultiplayerPeer.new()
	then_equal("create_client returns OK", second.create_client(SOCKET, host_id), OK)
	cleanup("the client player closes its second peer", _close.bind(second))
	multiplayer.multiplayer_peer = second
	publish("client_connecting_again")
	if await receive("denied", 120.0) == null:
		return
	await sleep(5.0)
	then("the denied client is not connected", second.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED and second.get_all_peers().is_empty())
	second.close()
	multiplayer.multiplayer_peer = null
	publish("client_done")


func _close(peer: EOSGMultiplayerPeer) -> bool:
	if multiplayer.multiplayer_peer == peer:
		multiplayer.multiplayer_peer = null
	peer.close()
	return true


@rpc("any_peer", "call_remote", "reliable")
func ping(text: String) -> void:
	_pings.append(text)
	rpc_id(multiplayer.get_remote_sender_id(), &"pong", text)


@rpc("any_peer", "call_remote", "reliable")
func pong(text: String) -> void:
	_pongs.append(text)
