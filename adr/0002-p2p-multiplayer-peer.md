# 2. P2P multiplayer peer and packet mediator

Status: Accepted

## Context

`EOSGMultiplayerPeer` implements Godot's `MultiplayerPeer` on top of the EOS P2P interface. EOS identifies remote users by product user id and routes traffic by socket name. Godot identifies peers by integer peer id and expects a server/client model. EOS delivers every received packet and notification for the local user through one queue, whichever multiplayer instance it belongs to. NAT punch-through and relay fallback are handled by EOS.

## Decision

### Modes

- **Server**: opens a socket, listens for connection requests and accepts or rejects them. Requests are auto-accepted by default (`set_auto_accept_connection_requests`).
- **Client**: connects to exactly one peer, which must be a server. A client never accepts connection requests.
- **Mesh**: mesh instances connect to each other with `add_mesh_peer` on a socket id that must be identical on every instance. They can also connect to a server. Mesh instances do not relay. A mesh peer only reaches peers it is directly connected to, so `_is_server_relay_supported()` is true only for server and client.

### Peer id handshake

Godot peer ids are exchanged in-band, in the packet header event byte:

- A client sends its peer id (`EVENT_RECIEVE_PEER_ID`) with its connection request.
- When a server or mesh instance sees `EOS_CET_NewConnection`, it sends its own peer id to the new peer. This is how server and mesh peers learn each other's ids.
- `_poll` handles `EVENT_RECIEVE_PEER_ID` by adding the sender as a peer, and queues `EVENT_STORE_PACKET` for the MultiplayerAPI. `EVENT_MESH_CONNECTION_REQUEST` only opens the EOS connection, and its payload is discarded.
- Until the handshake completes (`polling == false`), only peer id packets are consumed. The mediator puts peer id packets at the front of a socket's queue.
- A peer id that is below 1, already in use, or equal to our own id gets the connection closed.
- If a known remote user arrives with a new peer id, it reconnected from a new multiplayer instance: its old peer id is removed.

### Packet sender verification

The peer id in a data packet header is written by the remote side, so it is not trusted on its own. `_poll` accepts an `EVENT_STORE_PACKET` only if the header peer id is the one mapped to the EOS remote user the packet arrived from. Packets that fail the check are dropped, including packets from users who are connected at the EOS level but have not completed the peer id handshake.

This does not break server relay. A server forwards client-to-client traffic by sending it again through `_put_packet`, which writes the server's own peer id (1) in the header; the original sender is carried inside the MultiplayerAPI payload. So the header always names the directly connected sender, in server, client and mesh modes.

### Transfer modes

EOS has no unreliable-ordered reliability. `_set_transfer_mode(TRANSFER_MODE_UNRELIABLE_ORDERED)` warns and stores `TRANSFER_MODE_RELIABLE`. `_convert_transfer_mode_to_eos_reliability` also maps unreliable-ordered to `EOS_PR_ReliableOrdered` as a defensive fallback.

### Packet mediator

`EOSGPacketPeerMediator` is a singleton that owns EOS P2P receiving and notifications for all multiplayer instances.

- Instances register their socket when they become active and unregister when they close.
- Every process frame it drains EOS's receive queue into per-socket queues. It stops once the total queued count reaches `queue_size_limit` (default 5000) and emits `packet_queue_full`, leaving the rest in EOS's queue.
- It forwards connection established, interrupted and closed notifications to the instance that owns the notification's socket.
- A connection request for a socket that no instance has open is held. It is forwarded when an instance registers that socket, and dropped (`connection_request_removed`) when EOS reports the connection closed, for example on timeout.
- It initializes on Connect login, because P2P needs the local product user id. `EOSGMultiplayerPeer.set_local_user_id` must be set before any mode is created.
- It terminates when that user logs out of Connect, when a different user logs in, and when the platform is released: it removes its notifications, drops held connection requests and clears the local user id. The next login initializes it again, even for the same user.

### Lifecycle

- `_close` sets `polling = false`, unregisters from the mediator, closes the socket's connections and drops all peers, all at once. As Godot documents for `MultiplayerPeer.close()`, dropped peers get no `peer_disconnected`. It does not wait for EOS close notifications, which never arrive if the local product user changed in between. The instance can be reused or freed right after.
- Unregistering only removes the mediator entry if it belongs to that instance, and the destructor always unregisters, so the mediator never keeps a pointer to a freed instance.
- A client that receives a remote close for any reason other than `EOS_CCR_ClosedByLocalUser` treats it as losing the server and closes.

### Socket ids

Socket ids are 1 to 32 characters of `[A-Za-z0-9]`. This is stricter than EOS, which also allows `- _ space + = .`.

### Native-only P2P entry points

`IEOS::_p2p_*` methods are not bound to GDScript. They exist for `EOSGMultiplayerPeer` and `EOSGPacketPeerMediator`. GDScript reaches P2P through the bound `p2p_interface_*` methods and the multiplayer peer.

## Consequences

- Games use Godot's high-level multiplayer API unchanged, with EOS NAT traversal and relays.
- Unreliable-ordered RPCs silently become reliable-ordered, with a warning.
- With `refuse_new_connections` enabled, incoming requests are ignored rather than closed, so the remote side waits for the EOS timeout.
