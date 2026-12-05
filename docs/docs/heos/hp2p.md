---
title: HP2P
sidebar_position: 8
description: "Autoload for the P2P interface settings: NAT type, relay control, port range and packet queue size."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hp2p.gd
---

# HP2P

Autoload, defined in `heos/hp2p.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload for the P2P interface settings: NAT type, relay control, port range and packet queue size.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Read-only. Result of the last call on HP2P that talked to EOS: `EOS.Result.Success` when it worked

## Methods

### get_nat_type_async {#get_nat_type_async}

```gdscript
func get_nat_type_async() -> EOS.P2P.NATType
```

Returns the current user's NAT type, or `EOS.P2P.NATType.Unknown` on failure

### get_relay_control {#get_relay_control}

```gdscript
func get_relay_control() -> EOS.P2P.RelayControl
```

Get the current relay control setting

### set_relay_control {#set_relay_control}

```gdscript
func set_relay_control(relay_control: EOS.P2P.RelayControl) -> bool
```

Set how relay servers are to be used. Returns true if it worked

### get_port_range {#get_port_range}

```gdscript
func get_port_range() -> HP2PPortRange
```

Returns the port P2P tries first and how many ports above it it tries when that port is unavailable, as an [`HP2PPortRange`](./hp2pportrange.md), or `null` on failure

### set_port_range {#set_port_range}

```gdscript
func set_port_range(port: int, max_additional_ports_to_try: int) -> bool
```

Set the UDP port P2P tries first, `port`, and how many ports above it it tries when that port is in use, `max_additional_ports_to_try`. Returns true if it worked.<br /> `port` is `0` to `65535`, where `0` lets the operating system pick a port and then `max_additional_ports_to_try` must be `0` too. The last port tried, `port + max_additional_ports_to_try`, must not be above `65535`. Other values fail with `EOS.Result.InvalidParameters`

### get_packet_queue_info {#get_packet_queue_info}

```gdscript
func get_packet_queue_info() -> HP2PPacketQueueInfo
```

Returns the current sizes of the incoming and outgoing packet queues as an [`HP2PPacketQueueInfo`](./hp2ppacketqueueinfo.md), or `null` on failure

### set_packet_queue_size {#set_packet_queue_size}

```gdscript
func set_packet_queue_size(incoming_packet_queue_max_size_bytes: int, outgoing_packet_queue_max_size_bytes: int) -> bool
```

Sets the maximum packet queue sizes that packets waiting to be sent or received can use. Returns true if it worked.<br /> A size of `0` lets that queue grow without a limit. A negative size fails with `EOS.Result.InvalidParameters`
