---
title: EOSGMultiplayerPeer
sidebar_position: 0
description: "A MultiplayerPeer that runs Godot's high-level multiplayer over EOS P2P."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/scripts/gen/classes.toml
---

# EOSGMultiplayerPeer

Class, defined in `src/eosg_multiplayer_peer.h`, extends [`MultiplayerPeerExtension`](https://docs.godotengine.org/en/stable/classes/class_multiplayerpeerextension.html). Generated from `scripts/gen/classes.toml`.

Guide: [Multiplayer](../topics/multiplayer.md). High-level API: [HMultiplayer](../heos/hmultiplayer.md), [HP2P](../heos/hp2p.md).

A [MultiplayerPeer](https://docs.godotengine.org/en/stable/classes/class_multiplayerpeer.html) that runs Godot's high-level multiplayer over EOS P2P.

`@rpc`, `MultiplayerSpawner` and `MultiplayerSynchronizer` work between players with no server and no port forwarding: EOS connects the players directly through NAT, or through a relay. Each player is identified by their product user id, so a peer needs a logged in user ([`EOS.Connect.ConnectInterface.login()`](./connect.md#login) or [`HAuth`](../heos/hauth.md)) before it can start.

[`HMultiplayer`](../heos/hmultiplayer.md) creates and runs this peer for you, together with a lobby. Use the class directly for a game that needs other lobby options, such as invites, presence or voice, or that finds the host some other way:

```gdscript
var peer := EOSGMultiplayerPeer.new()
var err: Error = peer.create_server("GameSocket")
if err == OK:
	multiplayer.multiplayer_peer = peer
```

A client calls [`create_client()`](#create_client) with the same socket name and the host's product user id, which it can read from the lobby ([`HLobby.owner_product_user_id`](../heos/hlobby.md#owner_product_user_id)). Every method and signal of `MultiplayerPeer` works as on any other peer, including `peer_connected` and `peer_disconnected` with Godot peer ids; the methods below map them to product user ids.

Packets can be as large as on ENet. One of up to 1164 bytes goes out as a single EOS packet. A larger one, up to 16 MiB (16777216 bytes), is split into parts of 1158 bytes and put together again on the other side, so a large `@rpc` argument or spawn arrives whole, and a reliable one in order with the packets around it. All parts are handed to EOS at once and must fit in its outgoing packet queue, 5 MiB by default: a packet that doesn't fit fails with one error and none of it is sent, so send less at a time or raise the limit with [`HP2P.set_packet_queue_size()`](../heos/hp2p.md#set_packet_queue_size). A large unreliable packet is split the same way and is lost when one of its parts is lost, as on ENet. A player on 3.0.0 can't read split packets and ignores them.

EOS P2P has no `unreliable_ordered` mode: such packets are sent reliable, and a warning says so once.

## Methods

| Returns | Method |
| --- | --- |
| `void` | [`accept_all_connection_requests`](#accept_all_connection_requests)`()` |
| `void` | [`accept_connection_request`](#accept_connection_request)`(remote_user_id: String)` |
| `Error` | [`add_mesh_peer`](#add_mesh_peer)`(remote_user_id: String)` |
| `Error` | [`create_client`](#create_client)`(socket_id: String, remote_user_id: String)` |
| `Error` | [`create_mesh`](#create_mesh)`(socket_id: String)` |
| `Error` | [`create_server`](#create_server)`(socket_id: String)` |
| `void` | [`deny_all_connection_requests`](#deny_all_connection_requests)`()` |
| `void` | [`deny_connection_request`](#deny_connection_request)`(remote_user_id: String)` |
| [`EOSGMultiplayerPeer.Mode`](#Mode) | [`get_active_mode`](#get_active_mode)`()` |
| `Array` | [`get_all_connection_requests`](#get_all_connection_requests)`()` |
| `Dictionary` | [`get_all_peers`](#get_all_peers)`()` |
| `String` | [`get_local_user_id`](#get_local_user_id)`()` static |
| `int` | [`get_peer_id`](#get_peer_id)`(remote_user_id: String)` |
| `String` | [`get_peer_user_id`](#get_peer_user_id)`(peer_id: int)` |
| `String` | [`get_socket`](#get_socket)`()` |
| `bool` | [`has_peer`](#has_peer)`(peer_id: int)` |
| `bool` | [`has_user_id`](#has_user_id)`(remote_user_id: String)` |
| `bool` | [`is_allowing_delayed_delivery`](#is_allowing_delayed_delivery)`()` |
| `bool` | [`is_auto_accepting_connection_requests`](#is_auto_accepting_connection_requests)`()` |
| `bool` | [`is_polling`](#is_polling)`()` |
| `void` | [`set_allow_delayed_delivery`](#set_allow_delayed_delivery)`(allow: bool)` |
| `void` | [`set_auto_accept_connection_requests`](#set_auto_accept_connection_requests)`(enable: bool)` |
| `void` | [`set_is_polling`](#set_is_polling)`(polling: bool)` |

## Signals

### incoming_connection_request {#incoming_connection_request}

```gdscript
signal incoming_connection_request(callback_data: Dictionary)
```

Emitted when a player asks to connect. `callback_data` has `local_user_id`, `remote_user_id` and `socket`. See [`set_auto_accept_connection_requests()`](#set_auto_accept_connection_requests).

### peer_connection_closed {#peer_connection_closed}

```gdscript
signal peer_connection_closed(callback_data: Dictionary)
```

Emitted when the EOS connection to a player closes. `callback_data` has `local_user_id`, `remote_user_id`, `socket` and `reason` ([`EOS.P2P.ConnectionClosedReason`](./p2p.md#connectionclosedreason)). A client closes when its connection to the host closes.

### peer_connection_established {#peer_connection_established}

```gdscript
signal peer_connection_established(callback_data: Dictionary)
```

Emitted when the EOS connection to a player opens. `callback_data` has `local_user_id`, `remote_user_id`, `socket`, `connection_type` ([`EOS.P2P.ConnectionEstablishedType`](./p2p.md#connectionestablishedtype)) and `network_type` ([`EOS.P2P.NetworkConnectionType`](./p2p.md#networkconnectiontype)).

### peer_connection_interrupted {#peer_connection_interrupted}

```gdscript
signal peer_connection_interrupted(callback_data: Dictionary)
```

Emitted when the EOS connection to a player drops for a moment. EOS tries to restore it; [`peer_connection_established`](#peer_connection_established) follows when it does and [`peer_connection_closed`](#peer_connection_closed) when it can't. `callback_data` has `local_user_id`, `remote_user_id` and `socket`.

## Enumerations

### Mode {#Mode}

```gdscript
enum Mode { MODE_NONE = 0, MODE_SERVER = 1, MODE_CLIENT = 2, MODE_MESH = 3 }
```

What the peer was started as.

- `MODE_NONE` = `0`: Not started.
- `MODE_SERVER` = `1`: Started with [`create_server()`](#create_server).
- `MODE_CLIENT` = `2`: Started with [`create_client()`](#create_client).
- `MODE_MESH` = `3`: Started with [`create_mesh()`](#create_mesh).

## Method descriptions

### accept_all_connection_requests {#accept_all_connection_requests}

```gdscript
func accept_all_connection_requests() -> void
```

Accepts every waiting connection request.

### accept_connection_request {#accept_connection_request}

```gdscript
func accept_connection_request(remote_user_id: String) -> void
```

Accepts the connection request from `remote_user_id`. Does nothing when there is no such request.

### add_mesh_peer {#add_mesh_peer}

```gdscript
func add_mesh_peer(remote_user_id: String) -> Error
```

Connects to `remote_user_id` in a mesh started with [`create_mesh()`](#create_mesh). Fails with `ERR_INVALID_PARAMETER` when `remote_user_id` isn't a product user id (32 hexadecimal characters) or is the local user's own id.

### create_client {#create_client}

```gdscript
func create_client(socket_id: String, remote_user_id: String) -> Error
```

Connects to the host whose product user id is `remote_user_id` on the socket `socket_id`. `peer_connected` is emitted once the host answers. Fails with `ERR_INVALID_PARAMETER` when `remote_user_id` isn't a product user id (32 hexadecimal characters) or is the local user's own id. When the host denies the request, the peer fails to connect within about a second; when the host neither accepts nor denies it, or isn't hosting on that socket, the peer stays connecting until EOS gives up after about 45 seconds.

### create_mesh {#create_mesh}

```gdscript
func create_mesh(socket_id: String) -> Error
```

Starts a mesh on the socket `socket_id`, where every player connects to every other one. Add the others with [`add_mesh_peer()`](#add_mesh_peer).

### create_server {#create_server}

```gdscript
func create_server(socket_id: String) -> Error
```

Starts hosting on the socket `socket_id`, with Godot peer id 1. The socket name is 1 to 32 letters and digits, the same for every player. Fails with `ERR_UNCONFIGURED` without a logged in user, `ERR_ALREADY_IN_USE` when the peer is already active and `ERR_CANT_CREATE` for an invalid socket name.

### deny_all_connection_requests {#deny_all_connection_requests}

```gdscript
func deny_all_connection_requests() -> void
```

Denies every waiting connection request.

### deny_connection_request {#deny_connection_request}

```gdscript
func deny_connection_request(remote_user_id: String) -> void
```

Denies the connection request from `remote_user_id` and closes the connection, so that player's peer fails to connect right away instead of waiting for a timeout. [`peer_connection_closed`](#peer_connection_closed) is emitted for it. Does nothing when there is no such request.

### get_active_mode {#get_active_mode}

```gdscript
func get_active_mode() -> EOSGMultiplayerPeer.Mode
```

Whether the peer is a server, a client or a mesh, or [`MODE_NONE`](#Mode) while it isn't started.

### get_all_connection_requests {#get_all_connection_requests}

```gdscript
func get_all_connection_requests() -> Array
```

The product user ids of the players waiting for [`accept_connection_request()`](#accept_connection_request) or [`deny_connection_request()`](#deny_connection_request).

### get_all_peers {#get_all_peers}

```gdscript
func get_all_peers() -> Dictionary
```

Every connected peer: Godot peer ids as keys and product user ids as values.

### get_local_user_id {#get_local_user_id}

```gdscript
static func get_local_user_id() -> String
```

The product user id the peers use, of the user who most recently logged in with `EOS.Connect`, or an empty String when no one is logged in.

### get_peer_id {#get_peer_id}

```gdscript
func get_peer_id(remote_user_id: String) -> int
```

The Godot peer id of the peer whose product user id is `remote_user_id`, or `0` when it isn't connected.

### get_peer_user_id {#get_peer_user_id}

```gdscript
func get_peer_user_id(peer_id: int) -> String
```

The product user id of the peer `peer_id`, or an empty String when it isn't connected.

### get_socket {#get_socket}

```gdscript
func get_socket() -> String
```

The socket name the peer was started with.

### has_peer {#has_peer}

```gdscript
func has_peer(peer_id: int) -> bool
```

Whether a peer with the Godot peer id `peer_id` is connected.

### has_user_id {#has_user_id}

```gdscript
func has_user_id(remote_user_id: String) -> bool
```

Whether a peer with the product user id `remote_user_id` is connected.

### is_allowing_delayed_delivery {#is_allowing_delayed_delivery}

```gdscript
func is_allowing_delayed_delivery() -> bool
```

Whether packets wait for a connection that isn't open yet. See [`set_allow_delayed_delivery()`](#set_allow_delayed_delivery).

### is_auto_accepting_connection_requests {#is_auto_accepting_connection_requests}

```gdscript
func is_auto_accepting_connection_requests() -> bool
```

Whether connection requests are accepted as they arrive. See [`set_auto_accept_connection_requests()`](#set_auto_accept_connection_requests).

### is_polling {#is_polling}

```gdscript
func is_polling() -> bool
```

Whether the peer polls for packets. See [`set_is_polling()`](#set_is_polling).

### set_allow_delayed_delivery {#set_allow_delayed_delivery}

```gdscript
func set_allow_delayed_delivery(allow: bool) -> void
```

When `allow` is `true` (the default), packets sent to a peer whose connection isn't open yet wait for it instead of being dropped.

### set_auto_accept_connection_requests {#set_auto_accept_connection_requests}

```gdscript
func set_auto_accept_connection_requests(enable: bool) -> void
```

When `enable` is `true` (the default), connection requests are accepted as they arrive. When `false`, they wait in [`get_all_connection_requests()`](#get_all_connection_requests) until the game accepts or denies them. [`incoming_connection_request`](#incoming_connection_request) is emitted for each request either way.

### set_is_polling {#set_is_polling}

```gdscript
func set_is_polling(polling: bool) -> void
```

Turns the peer's polling for packets on or off. The peer turns it on when it starts and off when it closes.
