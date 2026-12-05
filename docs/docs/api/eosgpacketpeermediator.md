---
title: EOSGPacketPeerMediator
sidebar_position: 0
description: "An engine singleton that receives the P2P packets of every EOSGMultiplayerPeer and sorts them into a queue per socket."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/scripts/gen/classes.toml
---

# EOSGPacketPeerMediator

Class, defined in `src/eosg_packet_peer_mediator.h`, extends [`Object`](https://docs.godotengine.org/en/stable/classes/class_object.html). Generated from `scripts/gen/classes.toml`.

Guide: [Multiplayer](../topics/multiplayer.md). High-level API: [HMultiplayer](../heos/hmultiplayer.md), [HP2P](../heos/hp2p.md).

An engine singleton that receives the P2P packets of every [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and sorts them into a queue per socket.

It lets several peers run on different sockets. It starts when a user logs in with `EOS.Connect` and stops when they log out. Most games never use it; it helps to watch the queues, or to see connection requests that arrive before a peer is listening on their socket.

## Methods

| Returns | Method |
| --- | --- |
| `int` | [`get_connection_request_count`](#get_connection_request_count)`()` |
| `int` | [`get_packet_count_for_socket`](#get_packet_count_for_socket)`(socket_id: String)` |
| `int` | [`get_packet_count_from_remote_user`](#get_packet_count_from_remote_user)`(remote_user_id: String, socket_id: String)` |
| `int` | [`get_queue_size_limit`](#get_queue_size_limit)`()` |
| `Array` | [`get_sockets`](#get_sockets)`()` |
| `int` | [`get_total_packet_count`](#get_total_packet_count)`()` |
| `bool` | [`has_socket`](#has_socket)`(socket_id: String)` |
| `void` | [`set_queue_size_limit`](#set_queue_size_limit)`(limit: int)` |

## Signals

### connection_request_received {#connection_request_received}

```gdscript
signal connection_request_received(callback_data: Dictionary)
```

Emitted when a player asks to connect on a socket no peer is active on yet. `callback_data` has `local_user_id`, `remote_user_id` and `socket_id`.

### connection_request_removed {#connection_request_removed}

```gdscript
signal connection_request_removed(callback_data: Dictionary)
```

Emitted when a request from [`connection_request_received`](#connection_request_received) goes away: the player closed it, a peer took it, or the user logged out. `callback_data` has the same keys.

### packet_queue_full {#packet_queue_full}

```gdscript
signal packet_queue_full()
```

Emitted when the queues hold [`get_queue_size_limit()`](#get_queue_size_limit) packets.

## Method descriptions

### get_connection_request_count {#get_connection_request_count}

```gdscript
func get_connection_request_count() -> int
```

How many connection requests arrived for a socket no peer is active on yet. They go to the peer that starts on that socket.

### get_packet_count_for_socket {#get_packet_count_for_socket}

```gdscript
func get_packet_count_for_socket(socket_id: String) -> int
```

How many received packets wait for the socket `socket_id`.

### get_packet_count_from_remote_user {#get_packet_count_from_remote_user}

```gdscript
func get_packet_count_from_remote_user(remote_user_id: String, socket_id: String) -> int
```

How many received packets from `remote_user_id` wait for the socket `socket_id`.

### get_queue_size_limit {#get_queue_size_limit}

```gdscript
func get_queue_size_limit() -> int
```

The most received packets the queues hold, 5000 by default. See [`set_queue_size_limit()`](#set_queue_size_limit).

### get_sockets {#get_sockets}

```gdscript
func get_sockets() -> Array
```

The socket names of the active [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) instances.

### get_total_packet_count {#get_total_packet_count}

```gdscript
func get_total_packet_count() -> int
```

How many received packets wait in all the queues.

### has_socket {#has_socket}

```gdscript
func has_socket(socket_id: String) -> bool
```

Whether an [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) is active on the socket `socket_id`.

### set_queue_size_limit {#set_queue_size_limit}

```gdscript
func set_queue_size_limit(limit: int) -> void
```

Sets the most received packets the queues hold to `limit`. Once they are full, the mediator stops receiving packets until the peers read some, and [`packet_queue_full`](#packet_queue_full) is emitted.
