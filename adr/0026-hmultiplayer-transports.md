# 26. One multiplayer API over ENet and EOS

Status: Accepted

## Context

`EOSGMultiplayerPeer` and Godot's `ENetMultiplayerPeer` are both `MultiplayerPeer`s, so `@rpc`, `MultiplayerSpawner` and `MultiplayerSynchronizer` work on either. What differs is how players find each other (a lobby and the host's product user id on EOS, an address and port on ENet) and how a game names a peer. Testing two local instances over EOS needs credentials and two logins, so games want to develop on ENet and ship on EOS without changing their game code.

## Decision

- `HMultiplayer` (autoload) hosts, joins and leaves with the same calls on both transports and sets the scene tree's `multiplayer.multiplayer_peer`. The transport comes from the `eosg/multiplayer/transport` Project Setting, registered by the plugin and defaulting to ENet so a new game runs two local instances without EOS setup, and the `--eosg-transport=enet|eos` command line flag overrides it.
- On EOS, a game is one public lobby with host migration off. The lobby owner runs `create_server`, members `create_client` to the owner. When the host leaves, it destroys the lobby.
- On `NOTIFICATION_WM_CLOSE_REQUEST`, while `auto_accept_quit` is on, `HMultiplayer` turns it off, awaits `leave_async` and then quits (after two seconds at most), so closing the window destroys the host's lobby instead of leaving it for others to find. The lobby call can't finish inside the notification because request results are emitted deferred.
- A lobby whose host crashed or lost its connection stays searchable until EOS notices, and joining it only fails after `join_timeout`. So `quick_join_async` tries at most `quick_join_max_attempts` lobbies within `quick_join_timeout` seconds, each try capped by the time left, and then hosts.
- On ENet, `quick_join_async` hosts when a UDP bind on the port succeeds and otherwise joins `127.0.0.1`.
- On EOS, two players that call `quick_join_async` at the same moment both find no lobby and both host, because a new lobby takes several seconds to show up in searches (3 to 7 seconds in our tests, and a search that finds nothing takes about 3 seconds). So after hosting, `quick_join_async` searches the bucket again once a second, for at most `quick_join_recheck_time` seconds (default 10). If it finds an open lobby that its first search didn't return (so not a stale one it already tried or skipped) whose owner's product user id sorts lower than its own, it destroys its lobby and joins that one, waiting at most 5 seconds for the connection (the other player is alive, unlike a crashed host whose lobby only showed up late in searches), and hosts again if that fails. Both players compare the same ids, so exactly one of them moves. It stops early when another player joins its lobby, or one search after its own lobby shows up in the results, since a lobby made at the same moment is visible by then. Until it stops, `hosted` and `peer_joined` are held back, so a game never sees a host that then turns into a client. This makes a quick join that ends up hosting a few seconds slower; `quick_join_recheck_time = 0` turns it off.
- Peers introduce themselves with one reliable RPC on `/root/HMultiplayer` (display name, and product user id on EOS). `peer_joined` is emitted when that RPC arrives, so `get_peer_display_name` and `get_peer_user_id` work inside its handlers on both transports, including for other clients, whose product user ids the client's `EOSGMultiplayerPeer` does not know. The introduced name wins over the lobby member's name, so `HMultiplayer.display_name` changes what others see on both transports. On EOS it defaults to `HAuth.display_name`.
- `ended` is emitted right after the peer closes and before the lobby is left or destroyed, so a game can free its networked nodes before they run without a peer. `peer_left` is emitted for every remaining peer before `ended`. It is only emitted for a game that emitted `hosted` or `joined`: `leave_async` during `host_async`, `join_async` or `quick_join_async` cancels that call, which fails with `Canceled`.
- Every `join_async` and `quick_join_async` that returns `false` emits `join_failed`, also when it is rejected before it starts.
- Failures follow ADR 0025. Joins that `quick_join_async` tries before falling back to hosting are not reported and are logged at debug level; only the outcome of the call is reported. `HMultiplayer` uses private `HLobbies` calls that return a result code without reporting, so it never changes `HLobbies.last_result`.

## Consequences

- Both sides must use `HMultiplayer`: a peer that never sends the introduction RPC gets no `peer_joined`.
- The introduced name and, for other clients, the introduced product user id are what that player sent. The host's own view of a client's product user id comes from EOS P2P.
- Games that need more lobby options (invites, presence, voice) use `HLobbies` and `EOSGMultiplayerPeer` directly.
