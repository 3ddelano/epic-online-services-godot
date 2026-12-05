---
title: HP2PPacketQueueInfo
sidebar_position: 28
description: "The P2P packet queue sizes, returned by HP2P.get_packet_queue_info()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hp2p_packet_queue_info.gd
---

# HP2PPacketQueueInfo

Class, defined in `heos/hp2p_packet_queue_info.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HP2PPacketQueueInfo`. Generated from the script's `##` comments.

Guide: [Multiplayer](../topics/multiplayer.md). Low-level API: [P2P](../api/p2p.md).

The P2P packet queue sizes, returned by [`HP2P.get_packet_queue_info()`](./hp2p.md#get_packet_queue_info).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `int` | [`incoming_packet_queue_current_packet_count`](#incoming_packet_queue_current_packet_count) |  |
| `int` | [`incoming_packet_queue_current_size_bytes`](#incoming_packet_queue_current_size_bytes) |  |
| `int` | [`incoming_packet_queue_max_size_bytes`](#incoming_packet_queue_max_size_bytes) |  |
| `int` | [`outgoing_packet_queue_current_packet_count`](#outgoing_packet_queue_current_packet_count) |  |
| `int` | [`outgoing_packet_queue_current_size_bytes`](#outgoing_packet_queue_current_size_bytes) |  |
| `int` | [`outgoing_packet_queue_max_size_bytes`](#outgoing_packet_queue_max_size_bytes) |  |

## Methods

| Returns | Method |
| --- | --- |
| [`HP2PPacketQueueInfo`](./hp2ppacketqueueinfo.md) | [`from_packet_queue_info`](#from_packet_queue_info)`(info: Dictionary)` static |

## Property descriptions

### incoming_packet_queue_current_packet_count {#incoming_packet_queue_current_packet_count}

```gdscript
var incoming_packet_queue_current_packet_count: int
```

C#: `HP2PPacketQueueInfo.IncomingPacketQueueCurrentPacketCount`

Number of packets in the incoming queue

### incoming_packet_queue_current_size_bytes {#incoming_packet_queue_current_size_bytes}

```gdscript
var incoming_packet_queue_current_size_bytes: int
```

C#: `HP2PPacketQueueInfo.IncomingPacketQueueCurrentSizeBytes`

Bytes in the incoming queue

### incoming_packet_queue_max_size_bytes {#incoming_packet_queue_max_size_bytes}

```gdscript
var incoming_packet_queue_max_size_bytes: int
```

C#: `HP2PPacketQueueInfo.IncomingPacketQueueMaxSizeBytes`

Maximum bytes of the incoming queue

### outgoing_packet_queue_current_packet_count {#outgoing_packet_queue_current_packet_count}

```gdscript
var outgoing_packet_queue_current_packet_count: int
```

C#: `HP2PPacketQueueInfo.OutgoingPacketQueueCurrentPacketCount`

Number of packets in the outgoing queue

### outgoing_packet_queue_current_size_bytes {#outgoing_packet_queue_current_size_bytes}

```gdscript
var outgoing_packet_queue_current_size_bytes: int
```

C#: `HP2PPacketQueueInfo.OutgoingPacketQueueCurrentSizeBytes`

Bytes in the outgoing queue

### outgoing_packet_queue_max_size_bytes {#outgoing_packet_queue_max_size_bytes}

```gdscript
var outgoing_packet_queue_max_size_bytes: int
```

C#: `HP2PPacketQueueInfo.OutgoingPacketQueueMaxSizeBytes`

Maximum bytes of the outgoing queue

## Method descriptions

### from_packet_queue_info {#from_packet_queue_info}

```gdscript
static func from_packet_queue_info(info: Dictionary) -> HP2PPacketQueueInfo
```

C#: `HP2PPacketQueueInfo.FromPacketQueueInfo`

Creates an [`HP2PPacketQueueInfo`](./hp2ppacketqueueinfo.md) from a packet queue info `Dictionary` of the low-level API
