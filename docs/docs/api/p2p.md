---
title: P2P
---

# P2P

GDScript: `EOS.P2P`. C#: `EOSG.P2P`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HMultiplayer](../heos/hmultiplayer.md), [HP2P](../heos/hp2p.md). Classes: [EOSGMultiplayerPeer](./eosgmultiplayerpeer.md), [EOSGPacketPeerMediator](./eosgpacketpeermediator.md). Guide: [Multiplayer](../topics/multiplayer.md).

## Enums

### ConnectionClosedReason

SDK: [EOS_EConnectionClosedReason](https://dev.epicgames.com/docs/api-ref/enums/eos-e-connection-closed-reason)

| Name | Value |
| --- | --- |
| `Unknown` | 0 |
| `ClosedByLocalUser` | 1 |
| `ClosedByPeer` | 2 |
| `TimedOut` | 3 |
| `TooManyConnections` | 4 |
| `InvalidMessage` | 5 |
| `InvalidData` | 6 |
| `ConnectionFailed` | 7 |
| `ConnectionClosed` | 8 |
| `NegotiationFailed` | 9 |
| `UnexpectedError` | 10 |
| `ConnectionIgnored` | 11 |

### ConnectionEstablishedType

SDK: [EOS_EConnectionEstablishedType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-connection-established-type)

| Name | Value |
| --- | --- |
| `NewConnection` | 0 |
| `Reconnection` | 1 |

### NATType

SDK: [EOS_ENATType](https://dev.epicgames.com/docs/api-ref/enums/eos-enat-type)

| Name | Value |
| --- | --- |
| `Unknown` | 0 |
| `Open` | 1 |
| `Moderate` | 2 |
| `Strict` | 3 |

### NetworkConnectionType

SDK: [EOS_ENetworkConnectionType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-network-connection-type)

| Name | Value |
| --- | --- |
| `NoConnection` | 0 |
| `DirectConnection` | 1 |
| `RelayedConnection` | 2 |

### PacketReliability

SDK: [EOS_EPacketReliability](https://dev.epicgames.com/docs/api-ref/enums/eos-e-packet-reliability)

| Name | Value |
| --- | --- |
| `UnreliableUnordered` | 0 |
| `ReliableUnordered` | 1 |
| `ReliableOrdered` | 2 |

### RelayControl

SDK: [EOS_ERelayControl](https://dev.epicgames.com/docs/api-ref/enums/eos-e-relay-control)

| Name | Value |
| --- | --- |
| `NoRelays` | 0 |
| `AllowRelays` | 1 |
| `ForceRelays` | 2 |

## Functions

### add_notify_incoming_packet_queue_full

```gdscript
EOS.P2P.P2PInterface.add_notify_incoming_packet_queue_full(options: AddNotifyIncomingPacketQueueFullOptions = new()) -> int
```

C#: `P2P.P2PInterface.AddNotifyIncomingPacketQueueFull` returns `long`.

SDK: [EOS_P2P_AddNotifyIncomingPacketQueueFull](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-add-notify-incoming-packet-queue-full)

Emits [`p2p_interface_incoming_packet_queue_full`](#p2p_interface_incoming_packet_queue_full) on each event until the returned id is passed to [`remove_notify_incoming_packet_queue_full()`](#remove_notify_incoming_packet_queue_full).

The platform already subscribes this notification when it is created, so connect to the signal instead of calling this: a second subscription makes the signal fire twice per event. To manage it yourself, first pass the default id, which `EOS.Platform.PlatformInterface.get_notification_ids()` holds under `"p2p_interface_incoming_packet_queue_full"`, to [`remove_notify_incoming_packet_queue_full()`](#remove_notify_incoming_packet_queue_full). While no subscription exists, nothing connected to the signal gets these events, the `H*` autoloads included.

### get_nat_type

```gdscript
EOS.P2P.P2PInterface.get_nat_type(options: GetNATTypeOptions = new()) -> Dictionary
```

C#: `P2P.P2PInterface.GetNatType` returns `GetNatTypeResult`.

SDK: [EOS_P2P_GetNATType](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-get-nat-type)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `nat_type` | [NATType](#nattype) |

### get_packet_queue_info

```gdscript
EOS.P2P.P2PInterface.get_packet_queue_info(options: GetPacketQueueInfoOptions = new()) -> Dictionary
```

C#: `P2P.P2PInterface.GetPacketQueueInfo` returns `GetPacketQueueInfoResult`.

SDK: [EOS_P2P_GetPacketQueueInfo](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-get-packet-queue-info)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `packet_queue_info` | [Dictionary (EOS_P2P_PacketQueueInfo)](#eos_p2p_packetqueueinfo) |

### get_port_range

```gdscript
EOS.P2P.P2PInterface.get_port_range(options: GetPortRangeOptions = new()) -> Dictionary
```

C#: `P2P.P2PInterface.GetPortRange` returns `GetPortRangeResult`.

SDK: [EOS_P2P_GetPortRange](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-get-port-range)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `port` | int |
| `num_additional_ports_to_try` | int |

### get_relay_control

```gdscript
EOS.P2P.P2PInterface.get_relay_control(options: GetRelayControlOptions = new()) -> Dictionary
```

C#: `P2P.P2PInterface.GetRelayControl` returns `GetRelayControlResult`.

SDK: [EOS_P2P_GetRelayControl](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-get-relay-control)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `relay_control` | [RelayControl](#relaycontrol) |

### query_nat_type

```gdscript
EOS.P2P.P2PInterface.query_nat_type(options: QueryNATTypeOptions = new()) -> EOSGRequest
```

C#: `P2P.P2PInterface.QueryNatType` returns `Request<QueryNatTypeResult>`.

SDK: [EOS_P2P_QueryNATType](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-query-nat-type)

Returns [EOSGRequest](./eosgrequest.md), which completes with:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `nat_type` | int |

### remove_notify_incoming_packet_queue_full

```gdscript
EOS.P2P.P2PInterface.remove_notify_incoming_packet_queue_full(notification_id: int) -> void
```

C#: `P2P.P2PInterface.RemoveNotifyIncomingPacketQueueFull` returns `void`.

SDK: [EOS_P2P_RemoveNotifyIncomingPacketQueueFull](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-remove-notify-incoming-packet-queue-full)

### set_packet_queue_size

```gdscript
EOS.P2P.P2PInterface.set_packet_queue_size(options: SetPacketQueueSizeOptions) -> Result
```

C#: `P2P.P2PInterface.SetPacketQueueSize` returns `Result`.

SDK: [EOS_P2P_SetPacketQueueSize](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-set-packet-queue-size)

Options: `SetPacketQueueSizeOptions` ([EOS_P2P_SetPacketQueueSizeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-p-2-p-set-packet-queue-size-options))

| Field | Type | Notes |
| --- | --- | --- |
| `incoming_packet_queue_max_size_bytes` | int |  |
| `outgoing_packet_queue_max_size_bytes` | int |  |

### set_port_range

```gdscript
EOS.P2P.P2PInterface.set_port_range(options: SetPortRangeOptions) -> Result
```

C#: `P2P.P2PInterface.SetPortRange` returns `Result`.

SDK: [EOS_P2P_SetPortRange](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-set-port-range)

Options: `SetPortRangeOptions` ([EOS_P2P_SetPortRangeOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-p-2-p-set-port-range-options))

| Field | Type | Notes |
| --- | --- | --- |
| `port` | int |  |
| `max_additional_ports_to_try` | int |  |

### set_relay_control

```gdscript
EOS.P2P.P2PInterface.set_relay_control(options: SetRelayControlOptions) -> Result
```

C#: `P2P.P2PInterface.SetRelayControl` returns `Result`.

SDK: [EOS_P2P_SetRelayControl](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-set-relay-control)

Options: `SetRelayControlOptions` ([EOS_P2P_SetRelayControlOptions](https://dev.epicgames.com/docs/api-ref/structs/eos-p-2-p-set-relay-control-options))

| Field | Type | Notes |
| --- | --- | --- |
| `relay_control` | [RelayControl](#relaycontrol) |  |

## Hand-written SDK calls

These SDK functions have no generated binding; the plugin's own code calls them.

| SDK function | Where |
| --- | --- |
| [EOS_P2P_AcceptConnection](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-accept-connection) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_AddNotifyPeerConnectionClosed](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-add-notify-peer-connection-closed) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_AddNotifyPeerConnectionEstablished](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-add-notify-peer-connection-established) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_AddNotifyPeerConnectionInterrupted](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-add-notify-peer-connection-interrupted) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_AddNotifyPeerConnectionRequest](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-add-notify-peer-connection-request) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_ClearPacketQueue](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-clear-packet-queue) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_CloseConnection](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-close-connection) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_CloseConnections](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-close-connections) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_GetNextReceivedPacketSize](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-get-next-received-packet-size) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_ReceivePacket](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-receive-packet) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_RemoveNotifyPeerConnectionClosed](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-remove-notify-peer-connection-closed) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_RemoveNotifyPeerConnectionEstablished](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-remove-notify-peer-connection-established) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_RemoveNotifyPeerConnectionInterrupted](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-remove-notify-peer-connection-interrupted) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_RemoveNotifyPeerConnectionRequest](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-remove-notify-peer-connection-request) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |
| [EOS_P2P_SendPacket](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-send-packet) | Used by [`EOSGMultiplayerPeer`](./eosgmultiplayerpeer.md) and [`EOSGPacketPeerMediator`](./eosgpacketpeermediator.md) to run Godot's high-level multiplayer over P2P. Not bound to GDScript. |

## Notifications

### p2p_interface_incoming_packet_queue_full

Signal on [`IEOS`](./ieos.md). C#: event `P2P.P2PInterface.IncomingPacketQueueFull`.

SDK: [EOS_P2P_AddNotifyIncomingPacketQueueFull](https://dev.epicgames.com/docs/api-ref/functions/eos-p-2-p-add-notify-incoming-packet-queue-full)

Subscribed when the platform is created, so connect to it without calling `add_notify_incoming_packet_queue_full()`, which would make it fire twice per event. Its id is `EOS.Platform.PlatformInterface.get_notification_ids()["p2p_interface_incoming_packet_queue_full"]`.

| Key | Type |
| --- | --- |
| `packet_queue_max_size_bytes` | int |
| `packet_queue_current_size_bytes` | int |
| `overflow_packet_local_user_id` | String |
| `overflow_packet_channel` | int |
| `overflow_packet_size_bytes` | int |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_P2P_PacketQueueInfo

SDK: [EOS_P2P_PacketQueueInfo](https://dev.epicgames.com/docs/api-ref/structs/eos-p-2-p-packet-queue-info)

| Key | Type |
| --- | --- |
| `incoming_packet_queue_max_size_bytes` | int |
| `incoming_packet_queue_current_size_bytes` | int |
| `incoming_packet_queue_current_packet_count` | int |
| `outgoing_packet_queue_max_size_bytes` | int |
| `outgoing_packet_queue_current_size_bytes` | int |
| `outgoing_packet_queue_current_packet_count` | int |
