# Dedicated servers

A dedicated server is a copy of your game that runs on a machine you control, without a player. It uses EOS without logging in: it creates a [session](./sessions.md) that players find, checks who connects, and registers them in the session. The players connect to the server with Godot's own networking, such as `ENetMultiplayerPeer`.

The sample project has a working example in `sample/dedicated_server_example/`: `server_main.tscn` is the server and `client_main.tscn` a player. This page walks through it.

## Set up a server client

A server uses its own client, separate from the one you ship in the game:

1. In the Developer Portal, open your product's **Product Settings > Clients** and add a client.
2. Give it a client policy for a trusted server: the `TrustedServer` policy type, or a custom policy with **User is required** turned off and the features the server uses, such as sessions, turned on. See Epic's [Client policies](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/client-and-client-policy/client-policy-guide).
3. Keep that client's secret on the server only. A trusted server's client can do more than a player's, so never ship it in the game.

In the sample, the server's client id and secret are `SERVER_CLIENT_ID` and `SERVER_CLIENT_SECRET` in `sample/.env`.

## Start the server

Set `HPlatform.is_server` before setting up EOS, and pass the server's credentials:

```gdscript
extends Node

const PORT := 5412


func _ready() -> void:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT) != OK:
		return
	multiplayer.multiplayer_peer = peer

	var credentials := HCredentials.new()
	credentials.product_name = "My Game Server"
	credentials.product_version = "1.0"
	credentials.product_id = "PRODUCT_ID"
	credentials.sandbox_id = "SANDBOX_ID"
	credentials.deployment_id = "DEPLOYMENT_ID"
	credentials.client_id = "SERVER_CLIENT_ID"
	credentials.client_secret = "SERVER_CLIENT_SECRET"

	HPlatform.is_server = true
	HPlatform.flags = EOS.Platform.PlatformFlags.DisableOverlay
	HPlatform.cache_directory = ProjectSettings.globalize_path("user://eosg-server-cache")
	if not await HPlatform.setup_eos_async(credentials):
		return

	var session := await HSessions.create_session_async("Match", {
		max_players = 4,
		bucket_id = "deathmatch",
		host_address = "203.0.113.5:%d" % PORT,
		attributes = {map = "desert"},
	})
	if not session:
		printerr("Could not create the session: ", EOS.result_str(HSessions.last_result))
```

- `HPlatform.is_server = true` creates the platform as a server, which never logs in. The calls that act for the local player (`HAuth`, `HStorage`, `HFriends`, ...) don't apply; use the ones that take a product user id, like `HSession.register_players_async()`. One of those doesn't work on a server: EOS runs `HSessions.search_by_product_user_id_async()` only for a logged in player, so it fails with `InvalidParameters`.
- `EOS.Platform.PlatformFlags.DisableOverlay` turns off the [social overlay](./overlay.md), which a server has no use for.
- A separate `cache_directory` keeps the server's cache apart from a player's, when both run on one machine.
- `host_address` is how players reach the server. Use its public address, as `host:port`. A session created without one gets its creator's public IP address, without a port, and any session can have a malformed one, so a player checks it before connecting, as below.
- Read the credentials from the environment or a file on the server (the sample uses `Env.get_var()`) rather than writing them in the script.

To run it without a window, start Godot with `--headless` and the server scene, for example `godot --headless --path sample res://dedicated_server_example/server_main.tscn`, or export a [dedicated server build](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html).

## Players find and join

A player logs in as usual (any login works, also an anonymous one), searches for the session, joins it, and connects to its `host_address`:

```gdscript
func join_server() -> void:
	var sessions := await HSessions.search_by_attribute_async({map = "desert"})
	if sessions.is_empty():
		return
	var session := await HSessions.join_async(sessions[0], "Match")
	if not session:
		return
	var address := session.host_address.rsplit(":", true, 1)
	var peer := ENetMultiplayerPeer.new()
	if address.size() != 2 or not address[1].is_valid_int() or peer.create_client(address[0], address[1].to_int()) != OK:
		printerr("Could not connect to the session's host_address")
		await session.leave_async()
		return
	multiplayer.multiplayer_peer = peer
```

A session the server just created may not show up in searches right away, so the sample's client searches again with a growing delay. A server that was killed leaves its session listed until it expires (see [End a match](#end-a-match)), so the sample's server also stores its start time in a `started_at` attribute, and the client tries the sessions with open slots newest first, moving on to the next one when its `host_address` isn't a valid `host:port` or it can't connect.

To try the sample, start the server as above, then the client with `godot --path sample res://dedicated_server_example/client_main.tscn`. It logs in anonymously, or with the Dev Auth Tool when you add `-- --devuser=<credential>`.

## Check who connected

Anyone can connect to the server's address, so the server shouldn't trust a product user id a client sends. The player sends an ID token instead: a signed token that says which product user they are. The server checks it with EOS and then registers that player in the session.

On the player, once connected:

```gdscript
func _on_connected_to_server() -> void:
	var ret := EOS.Connect.ConnectInterface.copy_id_token(EOS.Connect.CopyIdTokenOptions.new())
	if EOS.is_success(ret):
		register_player.rpc_id(1, ret.id_token.product_user_id, ret.id_token.json_web_token)


@rpc("any_peer", "reliable")
func register_player(_product_user_id: String, _json_web_token: String) -> void:
	pass
```

On the server:

```gdscript
@rpc("any_peer", "reliable")
func register_player(product_user_id: String, json_web_token: String) -> void:
	var id_token := EOS.Connect.IdToken.new()
	id_token.product_user_id = product_user_id
	id_token.json_web_token = json_web_token
	var verify_opts := EOS.Connect.VerifyIdTokenOptions.new()
	verify_opts.id_token = id_token
	var ret: Dictionary = await EOS.Connect.ConnectInterface.verify_id_token(verify_opts).completed
	if not EOS.is_success(ret):
		multiplayer.multiplayer_peer.disconnect_peer(multiplayer.get_remote_sender_id())
		return

	var session := HSessions.get_session("Match")
	if session and not await session.register_players_async([ret.product_user_id]):
		printerr("Could not register the player: ", EOS.result_str(session.last_result))
```

`verify_id_token()` also returns the `client_id`, `product_id`, `sandbox_id` and `deployment_id` the token was issued for, so the server can check that the player runs your game, and the `platform` and `device_type` the player logged in from. EOS doesn't fill those two for every login: for a player who logged in anonymously or with a Device ID they are empty, so don't turn a player away for an empty one. Call `session.unregister_players_async([product_user_id])` when a player disconnects (`multiplayer.peer_disconnected`), so the session's `open_slots` stays right; otherwise the session fills up with players who left. The sample's server keeps the product user id of each peer it registered for this. See Epic's [Sessions](https://dev.epicgames.com/docs/epic-online-services/multiplayer/lobbies-and-sessions/sessions-interface/sessions-intro) page for how a server-owned session behaves.

## End a match

The server owns the sessions it creates, so `session.is_owner()` is `true` on the server. To close a match and keep the server running, for example to host the next one, destroy the session and create a new one:

```gdscript
func end_match() -> void:
	var session := HSessions.get_session("Match")
	if session and not await session.destroy_async():
		printerr("Could not destroy the session: ", EOS.result_str(session.last_result))
```

When the server exits normally, it removes its sessions too. A server stopped by a signal, such as Ctrl+C (`SIGINT`), `SIGTERM` (`systemctl stop`, `docker stop`) or `SIGKILL`, leaves its session listed until it expires: Godot ends at once on these signals without `NOTIFICATION_WM_CLOSE_REQUEST`, so no script runs to destroy the session. To stop a server cleanly, have it destroy its session and call `get_tree().quit()` itself, for example from an admin command or when the last match ends.

## When a call fails

Failures are reported like everywhere else: `false` or `null`, `last_result` on `HSessions` or the `HSession`, and `HPlatform.operation_failed` (see [Error handling](./error-handling.md)). `setup_eos_async()` fails with `EOS.Result.InvalidParameters` when a credential is empty, like the client id, and with `EOS.Result.UnexpectedError` when the SDK could not create the platform. With a client whose policy requires a user, like the game's own client, `create_session_async()` on a server fails with `EOS.Result.InvalidAuth`.

## Reference

- [HPlatform](../heos/hplatform.md), [HSessions](../heos/hsessions.md) and [HSession](../heos/hsession.md)
- The [Sessions](../api/sessions.md) and [Connect](../api/connect.md) interfaces of the low-level API
