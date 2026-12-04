# Multiplayer

The `HMultiplayer` autoload hosts and joins games over one of two networks, with the same calls:

- **ENet**: Godot's `ENetMultiplayerPeer` on an address and port. It needs no EOS platform or login, so two instances on your machine can test the game.
- **EOS**: `EOSGMultiplayerPeer` over EOS P2P. Players gather in an EOS lobby and connect to its owner, through NAT or a relay, with no server or port forwarding.

Both are Godot `MultiplayerPeer`s, and `HMultiplayer` sets the scene tree's `multiplayer.multiplayer_peer`, so `@rpc`, `MultiplayerSpawner` and `MultiplayerSynchronizer` work the same on either.

## Switch between ENet and EOS

Pick the network with the `eosg/multiplayer/transport` Project Setting (**Eosg > Multiplayer > Transport** in the Project Settings dialog). It defaults to ENet. Override it for one run with a command line flag:

```
godot --path . --eosg-transport=enet
godot --path . --eosg-transport=eos
```

Develop with ENet: run the game twice (in Godot 4.3 and later, **Debug > Customize Run Instances**), and the same code connects the two instances. When the game is ready for EOS, set the Transport to EOS. Nothing else changes.

The other settings are `eosg/multiplayer/enet_port` (default `7777`) and `eosg/multiplayer/eos_socket_name` (default `EOSGGame`, the same for every player).

## Host and join

On EOS, set up the platform and log in first (see [Initialization](./initialization.md)). On ENet, call these right away.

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

- `quick_join_async(settings)` joins a game with free slots or hosts one. On ENet it hosts when the port is free and otherwise joins `127.0.0.1`. On EOS it searches the lobby bucket.
- `host_async(settings)` hosts. `settings` takes `max_players`, `port` (ENet), `bucket` and `attributes` (EOS lobby).
- `join_async(target)` joins: an address such as `"192.168.1.5:7777"` on ENet (empty joins `127.0.0.1`), an `HLobby` or a lobby id on EOS.
- `leave_async()` leaves. The host's lobby is destroyed.
- `get_peer_display_name(peer_id)` works on both networks. Set `HMultiplayer.display_name` to choose the local player's name; on EOS it defaults to the logged in user's display name.
- `get_peer_user_id(peer_id)` returns the product user id on EOS and an empty string on ENet.
- `lobby` is the `HLobby` on EOS and `null` on ENet.

Every call that fails sets `HMultiplayer.last_result` to an `EOS.Result`.
