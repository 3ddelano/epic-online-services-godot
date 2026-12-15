# Multiplayer

The `HMultiplayer` autoload hosts and joins games over one of two networks, with the same calls:

- **ENet**: Godot's `ENetMultiplayerPeer` on an address and port. It needs no EOS platform or login, so two instances on your machine can test the game.
- **EOS**: [`EOSGMultiplayerPeer`](../api/eosgmultiplayerpeer.md) over EOS P2P. Players gather in an EOS lobby and connect to its owner, through NAT or a relay, with no server or port forwarding.

Both are Godot `MultiplayerPeer`s, and `HMultiplayer` sets the scene tree's `multiplayer.multiplayer_peer`, so `@rpc`, `MultiplayerSpawner` and `MultiplayerSynchronizer` work the same on either.

## Switch between ENet and EOS

Pick the network with the `eosg/multiplayer/transport` Project Setting (**Eosg > Multiplayer > Transport** in the Project Settings dialog). It defaults to ENet. Override it for one run with a command line flag:

```
godot --path . --eosg-transport=enet
godot --path . --eosg-transport=eos
```

Develop with ENet: run the game twice (in Godot 4.3 and later, **Debug > Customize Run Instances**), and the same code connects the two instances. When the game is ready for EOS, set the Transport to EOS. The calls and signals stay the same, but EOS needs two things ENet doesn't: the platform set up (`HPlatform.setup_eos_async()`) and a logged in player before the game hosts or joins. Two copies of the game on one computer also log in as the same anonymous player, so they can't play each other; see [Two players over EOS](#two-players-over-eos).

The other settings are `eosg/multiplayer/enet_port` (default `7777`) and `eosg/multiplayer/eos_socket_name` (default `EOSGGame`, the same for every player).

## Host and join

On EOS, set up the platform and log in first; any login works, also an anonymous one (see [Getting started](../getting-started.md)). On ENet, call these right away.

```gdscript
extends Node

func _ready() -> void:
	HMultiplayer.peer_joined.connect(_on_peer_joined)
	HMultiplayer.peer_left.connect(_on_peer_left)
	HMultiplayer.ended.connect(_on_ended)
	if not await HMultiplayer.quick_join_async({max_players = 4}):
		print("Could not start: ", EOS.result_str(HMultiplayer.last_result))


func _on_peer_joined(peer_id: int) -> void:
	print("%s joined" % HMultiplayer.get_peer_display_name(peer_id))
	if HMultiplayer.is_host():
		greet.rpc_id(peer_id, "Welcome!")


func _on_peer_left(peer_id: int) -> void:
	print("%s left" % HMultiplayer.get_peer_display_name(peer_id))


func _on_ended(reason: HMultiplayer.EndReason) -> void:
	print("Game ended: ", HMultiplayer.EndReason.find_key(reason))


@rpc("authority", "call_remote", "reliable")
func greet(text: String) -> void:
	print(text)
```

- `quick_join_async(settings)` joins a game with free slots or hosts one. On ENet it hosts when the port is free and otherwise joins `127.0.0.1`. On EOS it searches the lobby bucket and tries at most `quick_join_max_attempts` lobbies (default 3) within `quick_join_timeout` seconds (default 15) before it hosts, so lobbies left behind by a host that crashed or lost its connection don't hold it up for long. After hosting it keeps searching for a few seconds (at most `quick_join_recheck_time`, default 10): when two players call it at the same moment and both host, the one whose product user id sorts higher leaves its lobby and joins the other's, so they end up in one game. Set `quick_join_recheck_time` to `0` to skip this and get `hosted` right away. Only two `quick_join_async()` calls are moved together this way: a `quick_join_async()` started soon after another player's `host_async()` may not find that new lobby yet (see [Lobbies](./lobbies.md#find-and-join-a-lobby)) and host a second game. Its recheck then joins the other lobby only when that host's product user id sorts lower, and `host_async()` never moves. EOS gives no time after which a search is sure to find a new lobby: it is usually a few seconds, but in our tests a quick join 3 seconds after the host still hosted its own game once. So don't rely on a fixed wait: use `quick_join_async()` on every player, or give the others the host's lobby id for `join_async()`.
- `host_async(settings)` hosts. `settings` takes `max_players`, `port` (ENet), `bucket_id` and `attributes` (EOS lobby), and `quick_join_async(settings)` takes the same. They mean the same as in `HLobbies.create_lobby_async()`, but no other `create_lobby_async()` key is taken: another key fails with `EOS.Result.InvalidParameters`. The game's lobby is always public and searchable, without presence and without host migration. A game that needs other lobby options, such as invites, presence or voice, uses [`HLobbies`](../heos/hlobbies.md) and [`EOSGMultiplayerPeer`](../api/eosgmultiplayerpeer.md) directly: create the lobby, start the peer with `create_server(socket_name)` on the owner and `create_client(socket_name, lobby.owner_product_user_id)` on the others, and set it as `multiplayer.multiplayer_peer`.
- `join_async(target)` joins: an address such as `"192.168.1.5:7777"` on ENet (empty joins `127.0.0.1`), an `HLobby` or a lobby id on EOS. On EOS, when the host has lost its connection to its lobby, for example while its app is in the background on a phone, `join_async` first waits at most `join_timeout` seconds for the host to reconnect, without joining the lobby in the meantime, and then waits for the host to answer over P2P.
- `get_peer_ids()` lists the players that emitted `peer_joined`, so it is still empty when `join_async()` or `quick_join_async()` returns: the host's `peer_joined` follows a moment later. Use `peer_joined` to start talking to a player, not a list read right after joining.
- When a player accepts an invite to the game's lobby in the [social overlay](./overlay.md), `HLobbies.join_requested(lobby, invite_id)` is emitted; pass the `lobby` to `HMultiplayer.join_async(lobby)` to join the game.
- `leave_async()` leaves. The host's lobby is destroyed. `HMultiplayer` also leaves when the game window is closed, and quits once that is done; a game that quits with `get_tree().quit()` should await `leave_async()` first. Called while `host_async`, `join_async` or `quick_join_async` is still running, it cancels that call, which returns `false` with `EOS.Result.Canceled`. While that call searches for a lobby, `leave_async()` returns at once, and a new host or join call waits until the canceled one has returned. On EOS, `HAuth.logout_async()` leaves the game the same way before it logs out (`ended` with `LEFT`), and when the SDK logs the player out the game ends with `DISCONNECTED`. After the next login, `HMultiplayer` can host or join again. On ENet a logout changes nothing.
- `get_peer_display_name(peer_id)` works on both networks. Set `HMultiplayer.display_name` to choose the local player's name; on EOS it defaults to the logged in user's display name.
- `get_peer_user_id(peer_id)` returns the product user id on EOS and an empty string on ENet.
- `lobby` is the `HLobby` on EOS and `null` on ENet.

## Spawn players

`MultiplayerSpawner` and `MultiplayerSynchronizer` work on both networks. The host spawns a player for itself when it starts hosting and one for each player that joins, and the spawner creates them on every client, also on players who join later:

```gdscript
extends Node

@export var player_scene: PackedScene
@onready var spawner: MultiplayerSpawner = $MultiplayerSpawner
@onready var players: Node = $Players


func _ready() -> void:
	spawner.spawn_function = _spawn_player
	HMultiplayer.hosted.connect(func() -> void: spawner.spawn(multiplayer.get_unique_id()))
	HMultiplayer.peer_joined.connect(_on_peer_joined)
	HMultiplayer.peer_left.connect(_on_peer_left)
	HMultiplayer.ended.connect(func(_reason: HMultiplayer.EndReason) -> void:
		for player: Node in players.get_children():
			player.queue_free()
	)


func _on_peer_joined(peer_id: int) -> void:
	if HMultiplayer.is_host():
		spawner.spawn(peer_id)


func _on_peer_left(peer_id: int) -> void:
	var player := players.get_node_or_null(str(peer_id))
	if HMultiplayer.is_host() and player:
		player.queue_free()


func _spawn_player(peer_id: int) -> Node:
	var player := player_scene.instantiate()
	player.name = str(peer_id)
	player.set_multiplayer_authority(peer_id)
	return player
```

The scene has a `Players` node and a `MultiplayerSpawner` whose **Spawn Path** points at it. Each player node is named after its peer id and owned by that peer, so a `MultiplayerSynchronizer` in the player scene sends its position from the player who controls it. `ended` clears the players, as the game's connection is gone.

## Two players over EOS

To try the game over EOS with two players on one computer, each copy needs its own login. The Dev Auth Tool gives each copy an Epic account (see [Test with two players](./authentication.md#test-with-two-players)):

```gdscript
extends Node

func _ready() -> void:
	if not HPlatform.is_ready() and not await HPlatform.setup_eos_async():
		return
	var credential := "Player2" if "--player2" in OS.get_cmdline_user_args() else "Player1"
	if not HAuth.is_logged_in() and not await HAuth.login_devtool_async("localhost:4545", credential):
		return
	if not await HMultiplayer.quick_join_async({max_players = 2}):
		print("Could not start: ", EOS.result_str(HMultiplayer.last_result))
```

Start the two copies with the EOS transport:

```
godot --path . --eosg-transport=eos
godot --path . --eosg-transport=eos -- --player2
```

The first copy finds no game and hosts one, and the second joins it. When both start at the same moment, both may host first, and `quick_join_async()` moves one of them into the other's game. On two devices, an anonymous login (`HAuth.login_anonymous_async()`) on each works too, as each device has its own device id.

## Packet sizes and transfer modes

A game that works on ENet sends the same packets on EOS, with these differences:

- **Large packets.** EOS P2P carries at most 1170 bytes per packet. `EOSGMultiplayerPeer` splits anything larger into parts and puts them together again on the other side, so an `@rpc` with a large argument, a spawn with a lot of data or a `MultiplayerSynchronizer` update arrives whole, and reliable packets stay in order. A packet can be up to 16 MiB, as on ENet.
- **The outgoing queue.** All parts of a packet are handed to EOS at once, and they must fit in its outgoing packet queue, which holds 5 MiB by default. A packet that doesn't fit prints one error (`Failed to send packet. Its ... bytes don't fit in the outgoing EOS P2P packet queue`) and none of it is sent. Send several MB in pieces over a few frames, or raise the limit first with `HP2P.set_packet_queue_size()` (see [P2P network settings](#p2p-network-settings)). On one machine, 5 MB took one to three seconds to leave the queue.
- **Unreliable packets.** An unreliable packet over 1164 bytes is split too, and is lost when any one of its parts is lost, as on ENet. Keep packets you send every frame small.
- **`unreliable_ordered`.** EOS P2P has no such mode. `EOSGMultiplayerPeer` sends these packets reliable, and prints `EOSGMultiplayerPeer does not support unreliable ordered` once per run. Use `unreliable` for state you send every frame.
- **Players on 3.0.0.** A 3.1 player and a 3.0.0 player can still connect and exchange packets of up to 1164 bytes. The 3.0.0 player can't send larger packets and ignores the ones a 3.1 player sends.

Godot's own limit for a `MultiplayerSynchronizer` is the same on both networks: the state of one node can be about 1350 bytes per update, and a larger one isn't sent (`Node states bigger than MTU will not be sent`).

## P2P network settings

Over EOS, players connect peer to peer: directly when their routers allow it, and through Epic's relay servers otherwise. The `HP2P` autoload reads and changes how, for the whole game. The defaults suit most games; change them before hosting or joining.

```gdscript
var nat_type := await HP2P.get_nat_type_async()
print("NAT type: ", EOS.P2P.NATType.find_key(nat_type))

HP2P.set_relay_control(EOS.P2P.RelayControl.ForceRelays)
HP2P.set_port_range(7777, 10)
```

- `get_nat_type_async()` returns the local player's NAT type: `Open`, `Moderate`, `Strict` or `Unknown`. A player with a `Strict` NAT often needs a relay to connect.
- `set_relay_control(relay_control)` picks when relays are used: `AllowRelays` (the default) when a direct connection fails, `ForceRelays` always, which hides the players' IP addresses from each other, or `NoRelays` never.
- `set_port_range(port, max_additional_ports_to_try)` sets the UDP port P2P uses first and how many ports above it it tries, for players behind a firewall. `get_port_range()` returns it as an `HP2PPortRange`. `port` is `0` to `65535`, `0` lets the operating system pick one and then needs `max_additional_ports_to_try` to be `0`, and `port + max_additional_ports_to_try` must not be above `65535`; other values fail with `InvalidParameters` (see Epic's [EOS_P2P_SetPortRangeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-p-2-p-set-port-range-options)).
- `set_packet_queue_size(incoming_bytes, outgoing_bytes)` caps the memory of the packets waiting to be sent or received, and `get_packet_queue_info()` returns their current sizes as an `HP2PPacketQueueInfo`. `0` means no limit and a negative size fails with `InvalidParameters` (see Epic's [EOS_P2P_SetPacketQueueSizeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-p-2-p-set-packet-queue-size-options)).

## When a call fails

A failed call returns `false`, `HMultiplayer.last_result` (or `HP2P.last_result`) holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HMultiplayer.join_async"`). `join_failed` is also emitted whenever `join_async` or `quick_join_async` returns `false`, also when it was called during a game or cancelled. `ended` is only emitted for a game that emitted `hosted` or `joined`. Common results:

- `EOS.Result.NoConnection` on ENet: the port was busy, the host name didn't resolve, or the host could not be reached. `host_async()` checks the port first, so a busy port is logged by `HMultiplayer` only.
- `EOS.Result.InvalidParameters` on ENet: the `join_async` address isn't a host name or IP address with an optional port from 1 to 65535, or the `port` setting is outside that range.
- `EOS.Result.NoConnection` from `join_async` on EOS: the host has lost its connection to its lobby and was not back within `HMultiplayer.join_timeout` seconds. Its app may have just come back from the background; joining again a few seconds later can work.
- `EOS.Result.InvalidUser` on EOS: no player is logged in.
- `EOS.Result.TimedOut`: the host didn't answer within `HMultiplayer.join_timeout` seconds.
- `EOS.Result.Canceled`: `leave_async` (or a logout) was called before the call finished. The game asked for it, so it is logged at the info level and doesn't emit `HPlatform.operation_failed`; `join_failed` is still emitted for a join.
- `EOS.Result.AlreadyPending`: a game is running or another call is still starting one.

## Reference

- [HMultiplayer](../heos/hmultiplayer.md), [HP2P](../heos/hp2p.md), [HP2PPortRange](../heos/hp2pportrange.md) and [HP2PPacketQueueInfo](../heos/hp2ppacketqueueinfo.md)
- [Lobbies](./lobbies.md), for the EOS lobby `HMultiplayer` creates (`HMultiplayer.lobby`)
- The [P2P](../api/p2p.md) interface of the low-level API
