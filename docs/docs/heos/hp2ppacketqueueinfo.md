---
title: HP2PPacketQueueInfo
sidebar_position: 28
description: "The P2P packet queue sizes, returned by HP2P.get_packet_queue_info"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hp2p_packet_queue_info.gd
---

# HP2PPacketQueueInfo

Class, defined in `heos/hp2p_packet_queue_info.gd`, extends `RefCounted`. Generated from the script's `##` comments.

The P2P packet queue sizes, returned by `HP2P.get_packet_queue_info`

## Properties

### incoming_packet_queue_current_packet_count {#incoming_packet_queue_current_packet_count}

```gdscript
var incoming_packet_queue_current_packet_count: int
```

Number of packets in the incoming queue

### incoming_packet_queue_current_size_bytes {#incoming_packet_queue_current_size_bytes}

```gdscript
var incoming_packet_queue_current_size_bytes: int
```

Bytes in the incoming queue

### incoming_packet_queue_max_size_bytes {#incoming_packet_queue_max_size_bytes}

```gdscript
var incoming_packet_queue_max_size_bytes: int
```

Maximum bytes of the incoming queue

### outgoing_packet_queue_current_packet_count {#outgoing_packet_queue_current_packet_count}

```gdscript
var outgoing_packet_queue_current_packet_count: int
```

Number of packets in the outgoing queue

### outgoing_packet_queue_current_size_bytes {#outgoing_packet_queue_current_size_bytes}

```gdscript
var outgoing_packet_queue_current_size_bytes: int
```

Bytes in the outgoing queue

### outgoing_packet_queue_max_size_bytes {#outgoing_packet_queue_max_size_bytes}

```gdscript
var outgoing_packet_queue_max_size_bytes: int
```

Maximum bytes of the outgoing queue

## Methods

### from_packet_queue_info {#from_packet_queue_info}

```gdscript
static func from_packet_queue_info(info: Dictionary) -> HP2PPacketQueueInfo
```

Creates an [`HP2PPacketQueueInfo`](./hp2ppacketqueueinfo.md) from a packet queue info `Dictionary` of the low-level API
