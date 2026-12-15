# 36. EOSGMultiplayerPeer splits large packets

Status: Accepted

## Context

EOS P2P carries at most `EOS_P2P_MAX_PACKET_SIZE` (1170) bytes per packet. `EOSGMultiplayerPeer` puts a 6 byte header in front of the payload (event, reliability, sender peer id) and refused anything over 1164 bytes with an engine error, so an `@rpc` with a large argument, a large `MultiplayerSpawner` spawn or a `MultiplayerSynchronizer` update of more than one EOS packet (Godot sends up to about 1350 bytes) worked on ENet and was dropped on EOS (#684). ENet splits both reliable and unreliable packets, and reports 16 MiB as its largest packet.

A client the host denied also was not told: `EOS_P2P_CloseConnection` on a request that was never accepted sends nothing to the other side, and the client stayed connecting until the SDK gave up after about 45 seconds.

## Decision

- A packet of up to 1164 bytes is sent exactly as before (event `EVENT_STORE_PACKET`), so a 3.1 peer and a 3.0.0 peer still talk.
- A larger packet, up to 16 MiB, is sent as parts with the new event `EVENT_FRAGMENT` (3). After the 6 byte header each part has a 16 bit message id, a 16 bit part index and a 16 bit part count, little endian, then up to 1158 bytes of payload. Every part but the last is full. A 3.0.0 peer has no case for event 3 and ignores it.
- Parts go out on the packet's own EOS channel with its own reliability. Reliable parts arrive in order between the packets sent before and after, so the whole packet keeps its place. Unreliable parts are put together by message id in any order, and the packet is lost when a part is, as on ENet.
- The receiver keeps unfinished packets per sender, channel and message id. A new reliable packet on a channel replaces an unfinished one on it, unfinished unreliable packets are dropped after 10 seconds, and those of one sender hold at most 16 MiB, oldest dropped first. A part that doesn't fit its packet (wrong count, wrong size) is ignored. All of it is cleared when the sender disconnects.
- All parts are handed to `EOS_P2P_SendPacket` in the same call. Before sending, the peer checks that they fit in the SDK's outgoing packet queue (5 MiB by default) and fails with one error when they don't, so the other side never gets half a packet. A game that sends more raises the queue with `HP2P.set_packet_queue_size()`.
- `deny_connection_request()` accepts the request and closes the connection in the same call. The SDK then tells the client, which fails with `ClosedByPeer` within about a second. Packets already received from that user are dropped.

## Consequences

- `@rpc`, `MultiplayerSpawner` and `MultiplayerSynchronizer` behave on EOS as on ENet for any packet size a game sends. Checked live in both directions with reliable packets from 500 bytes to 16 MB mixed with small ones.
- The peer doesn't queue parts itself: a packet that doesn't fit the SDK queue fails, it isn't sent later. Sending several MB per call needs a larger queue or smaller pieces.
- A 3.0.0 peer silently ignores packets over 1164 bytes from a 3.1 peer. It could not send or receive them before either.
- A denied request is accepted for a moment, so the host's `peer_connection_closed` is emitted for it, with the reason `ClosedByLocalUser`.
- The mediator still holds at most `get_queue_size_limit()` (5000) received EOS packets, so the parts of a very large packet are read over several frames.
