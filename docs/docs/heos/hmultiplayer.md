---
title: HMultiplayer
sidebar_position: 12
description: "Autoload that hosts, joins and leaves multiplayer games with the same calls over Godot's ENet or over EOS P2P (an EOS lobby and EOSGMultiplayerPeer), picked by the eosg/multiplayer/transport Project Setting."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hmultiplayer.gd
---

# HMultiplayer

Autoload, defined in `heos/hmultiplayer.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that hosts, joins and leaves multiplayer games with the same calls over Godot's ENet or over EOS P2P (an EOS lobby and `EOSGMultiplayerPeer`), picked by the `eosg/multiplayer/transport` Project Setting.

## Properties

### transport {#transport}

```gdscript
var transport: Transport = Transport.ENET
```

The network [`host_async()`](#host_async), [`join_async()`](#join_async) and [`quick_join_async()`](#quick_join_async) use. Defaults to the `eosg/multiplayer/transport` Project Setting, overridden by the `--eosg-transport=enet|eos` command line flag. Change it only while no game is running.

### enet_port {#enet_port}

```gdscript
var enet_port: int = DEFAULT_ENET_PORT
```

The ENet port, from the `eosg/multiplayer/enet_port` Project Setting.

### eos_socket_name {#eos_socket_name}

```gdscript
var eos_socket_name: String = DEFAULT_EOS_SOCKET_NAME
```

The EOS P2P socket name, from the `eosg/multiplayer/eos_socket_name` Project Setting. Every player must use the same one.

### join_timeout {#join_timeout}

```gdscript
var join_timeout: float = 10.0
```

Seconds [`join_async()`](#join_async) waits for the host to answer before it fails with `EOS.Result.TimedOut`. On EOS it first waits at most as long for a host that lost its connection to its lobby (for example while its app was in the background) to reconnect, and fails with `EOS.Result.NoConnection` when it is not back in time.

### quick_join_max_attempts {#quick_join_max_attempts}

```gdscript
var quick_join_max_attempts: int = 3
```

EOS only: the most lobbies [`quick_join_async()`](#quick_join_async) tries to join before it hosts, so lobbies left behind by a host that crashed or lost its connection don't block it.

### quick_join_timeout {#quick_join_timeout}

```gdscript
var quick_join_timeout: float = 15.0
```

EOS only: seconds [`quick_join_async()`](#quick_join_async) spends searching and trying lobbies before it hosts. Each try waits at most [`join_timeout`](#join_timeout) seconds, and less when this time is almost up.

### quick_join_recheck_time {#quick_join_recheck_time}

```gdscript
var quick_join_recheck_time: float = 10.0
```

EOS only: the most seconds [`quick_join_async()`](#quick_join_async) keeps searching after it hosted, to find a player who hosted at the same moment. Of two such players, the one whose product user id sorts higher leaves its lobby and joins the other's. It stops early when another player joins, or one search after its own lobby shows up in the results. `0` turns this off, so [`quick_join_async()`](#quick_join_async) returns right after hosting.

### display_name {#display_name}

```gdscript
var display_name: String = ""
```

The local player's name shown to other players by [`get_peer_display_name()`](#get_peer_display_name). When empty, it is [`HAuth.display_name`](./hauth.md#display_name) on EOS and `Player <peer id>` otherwise.

### lobby {#lobby}

```gdscript
var lobby: HLobby
```

Read-only. The EOS lobby of the current game, or `null` on ENet or when no game is running.

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Read-only. The result of the last public call, `EOS.Result.Success` when it worked. Failures are also reported through [`HPlatform.operation_failed`](./hplatform.md#operation_failed). On ENet, `EOS.Result.NoConnection` means the port was busy or the host could not be reached. On EOS, `EOS.Result.NoConnection` from [`join_async()`](#join_async) means the host lost its connection to its lobby and was not back within [`join_timeout`](#join_timeout) seconds, so joining again a bit later can work, and `EOS.Result.InvalidUser` means no user is logged in.

## Methods

### host_async {#host_async}

```gdscript
func host_async(settings: Dictionary = {}) -> bool
```

Host a game. On ENet it listens on [`enet_port`](#enet_port). On EOS it creates a public lobby and listens for P2P connections from its members.<br /> `settings` keys, all optional:

- `max_players`: `int`, the host included (default [`DEFAULT_MAX_PLAYERS`](#DEFAULT_MAX_PLAYERS))
- `port`: `int`, ENet only (default [`enet_port`](#enet_port))
- `bucket_id`: `String`, EOS only, the lobby bucket id (default [`DEFAULT_BUCKET`](#DEFAULT_BUCKET)). `bucket` is a deprecated name for it
- `attributes`: `Dictionary` of lobby attributes, EOS only

These keys mean the same as in [`HLobbies.create_lobby_async()`](./hlobbies.md#create_lobby_async). No other key is taken: it fails with `EOS.Result.InvalidParameters`. The other lobby options are fixed, since the game's lobby must be public and searchable (`PublicAdvertised`), without presence and without host migration. A game that needs other lobby options (invites, presence, voice) uses [`HLobbies`](./hlobbies.md) and `EOSGMultiplayerPeer` directly.<br /> Returns `true` and emits [`hosted`](#hosted) when the game is hosted.

### join_async {#join_async}

```gdscript
func join_async(target: Variant = null) -> bool
```

Join a hosted game.<br /> On ENet `target` is an address `String`, optionally with a port (`"192.168.1.5:7777"`); empty or `null` joins `127.0.0.1` on [`enet_port`](#enet_port).<br /> On EOS `target` is an [`HLobby`](./hlobby.md) (e.g. from [`HLobbies.search_by_bucket_id_async()`](./hlobbies.md#search_by_bucket_id_async)) or a lobby id `String`. It joins the lobby and connects to its owner over P2P. When the owner has lost its connection to the lobby, for example while its app is in the background, it waits at most [`join_timeout`](#join_timeout) seconds for the owner to reconnect, and fails with `EOS.Result.NoConnection` when it is not back in time.<br /> Returns `true` and emits [`joined`](#joined) when connected, otherwise emits [`join_failed`](#join_failed).

### quick_join_async {#quick_join_async}

```gdscript
func quick_join_async(settings: Dictionary = {}) -> bool
```

Join any game with free slots, or host one when there is none.<br /> On ENet it hosts when the port is free and otherwise joins `127.0.0.1`, so two local instances find each other.<br /> On EOS it searches the bucket for lobbies with free slots whose attributes equal `settings.attributes`, joins the first that works, and hosts when none does. It tries at most [`quick_join_max_attempts`](#quick_join_max_attempts) lobbies within [`quick_join_timeout`](#quick_join_timeout) seconds. After hosting it searches again for up to [`quick_join_recheck_time`](#quick_join_recheck_time) seconds, so two players that call it at the same moment end up in one game: the one whose product user id sorts higher joins the other's lobby.<br /> `settings` takes the same keys as [`host_async()`](#host_async), and no other. Lobbies it tried to join before hosting are not reported as failures. Returns `true` and emits [`hosted`](#hosted) or [`joined`](#joined) when hosting or connected, otherwise emits [`join_failed`](#join_failed).

### leave_async {#leave_async}

```gdscript
func leave_async() -> bool
```

Leave the game. Closes the connection and emits [`ended`](#ended) with [`EndReason.LEFT`](#EndReason), then destroys the host's lobby or leaves a client's.<br /> It is also called when the game window is closed (`Node.NOTIFICATION_WM_CLOSE_REQUEST`) while `SceneTree.auto_accept_quit` is `true`: the game then quits once the lobby call is done, or after two seconds. A game that quits another way should await it first.<br /> Called while [`host_async()`](#host_async), [`join_async()`](#join_async) or [`quick_join_async()`](#quick_join_async) runs, it cancels that call, which returns `false` with `EOS.Result.Canceled` in [`last_result`](#last_result) (and emits [`join_failed`](#join_failed) for a join), and [`ended`](#ended) is not emitted.<br /> On EOS, [`HAuth.logout_async()`](./hauth.md#logout_async) leaves the game the same way before it logs out, and when the SDK logs the user out the game ends with [`EndReason.DISCONNECTED`](#EndReason). Either way it can host or join again after the next login.<br /> Returns `true` when there was a game or call to stop and its lobby call (if any) worked.

### is_active {#is_active}

```gdscript
func is_active() -> bool
```

Returns whether a game is hosted or joined.

### is_host {#is_host}

```gdscript
func is_host() -> bool
```

Returns whether the local player hosts the current game.

### get_peer_user_id {#get_peer_user_id}

```gdscript
func get_peer_user_id(peer_id: int) -> String
```

Returns the product user id of `peer_id` on EOS, or an empty `String` on ENet or for an unknown peer.

### get_peer_display_name {#get_peer_display_name}

```gdscript
func get_peer_display_name(peer_id: int) -> String
```

Returns the display name of `peer_id` on both transports, or an empty `String` for an unknown peer. It is the [`display_name`](#display_name) that player set, else its EOS display name (on EOS, from the lobby member when the player has not introduced itself yet).

### get_peer_ids {#get_peer_ids}

```gdscript
func get_peer_ids() -> Array[int]
```

Returns the peer ids of the other players that emitted [`peer_joined`](#peer_joined).

## Signals

### hosted {#hosted}

```gdscript
signal hosted
```

Emitted when [`host_async()`](#host_async) or [`quick_join_async()`](#quick_join_async) started hosting a game.

### joined {#joined}

```gdscript
signal joined
```

Emitted when [`join_async()`](#join_async) or [`quick_join_async()`](#quick_join_async) connected to a host.

### join_failed {#join_failed}

```gdscript
signal join_failed
```

Emitted when [`join_async()`](#join_async) or [`quick_join_async()`](#quick_join_async) returns `false`: it could not connect to a host or host a game, was called while a game runs, or was cancelled by [`leave_async()`](#leave_async). [`last_result`](#last_result) tells why.

### peer_joined {#peer_joined}

```gdscript
signal peer_joined(peer_id: int)
```

Emitted when another player is connected and has introduced itself, so [`get_peer_display_name()`](#get_peer_display_name) and [`get_peer_user_id()`](#get_peer_user_id) already work for `peer_id`.

### peer_left {#peer_left}

```gdscript
signal peer_left(peer_id: int)
```

Emitted when a player that emitted [`peer_joined`](#peer_joined) disconnects, and for every remaining player when the game ends. [`get_peer_display_name()`](#get_peer_display_name) and [`get_peer_user_id()`](#get_peer_user_id) still work for `peer_id` while it is emitted.

### ended {#ended}

```gdscript
signal ended(reason: EndReason)
```

Emitted once when a game that emitted [`hosted`](#hosted) or [`joined`](#joined) ends, with the [`EndReason`](#EndReason), right after the connection closes and before the lobby is left.

## Enumerations

### Transport {#Transport}

```gdscript
enum Transport {
	ENET,
	EOS,
}
```

The network a game runs on.

- `ENET` = `0`: Godot's `ENetMultiplayerPeer` over an address and port. Needs no EOS platform or login, for local testing.
- `EOS` = `1`: `EOSGMultiplayerPeer` over EOS P2P, with players gathered in an EOS lobby. Needs a logged in user.

### EndReason {#EndReason}

```gdscript
enum EndReason {
	LEFT,
	HOST_LEFT,
	KICKED,
	DISCONNECTED,
}
```

Why a game ended. See [`ended`](#ended).

- `LEFT` = `0`: The local player called [`leave_async()`](#leave_async), or logged out with [`HAuth.logout_async()`](./hauth.md#logout_async) on EOS.
- `HOST_LEFT` = `1`: The host left the game, closed its lobby, or the connection to it was lost.
- `KICKED` = `2`: EOS only: the host kicked the local player from the lobby.
- `DISCONNECTED` = `3`: EOS only: the local player lost its connection to the lobby, or the SDK logged them out.

## Constants

### SETTING_TRANSPORT {#SETTING_TRANSPORT}

```gdscript
const SETTING_TRANSPORT: String = "eosg/multiplayer/transport"
```

Project Setting that picks the default [`transport`](#transport): `0` for ENet, `1` for EOS.

### SETTING_ENET_PORT {#SETTING_ENET_PORT}

```gdscript
const SETTING_ENET_PORT: String = "eosg/multiplayer/enet_port"
```

Project Setting with the default ENet port.

### SETTING_EOS_SOCKET_NAME {#SETTING_EOS_SOCKET_NAME}

```gdscript
const SETTING_EOS_SOCKET_NAME: String = "eosg/multiplayer/eos_socket_name"
```

Project Setting with the default EOS P2P socket name.

### TRANSPORT_FLAG {#TRANSPORT_FLAG}

```gdscript
const TRANSPORT_FLAG: String = "--eosg-transport="
```

Command line flag that overrides the transport Project Setting, as `--eosg-transport=enet` or `--eosg-transport=eos`.

### DEFAULT_ENET_PORT {#DEFAULT_ENET_PORT}

```gdscript
const DEFAULT_ENET_PORT: int = 7777
```

Default ENet port.

### DEFAULT_EOS_SOCKET_NAME {#DEFAULT_EOS_SOCKET_NAME}

```gdscript
const DEFAULT_EOS_SOCKET_NAME: String = "EOSGGame"
```

Default EOS P2P socket name.

### DEFAULT_BUCKET {#DEFAULT_BUCKET}

```gdscript
const DEFAULT_BUCKET: String = "eosg:game"
```

Default EOS lobby bucket id.

### DEFAULT_MAX_PLAYERS {#DEFAULT_MAX_PLAYERS}

```gdscript
const DEFAULT_MAX_PLAYERS: int = 4
```

Default maximum number of players, the host included.
