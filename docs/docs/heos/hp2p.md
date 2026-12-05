---
title: HP2P
sidebar_position: 8
description: "Autoload for the P2P interface settings: NAT type, relay control, port range and packet queue size."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hp2p.gd
---

# HP2P

Autoload, defined in `heos/hp2p.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HP2P`. Generated from the script's `##` comments.

Guide: [Multiplayer](../topics/multiplayer.md). Low-level API: [P2P](../api/p2p.md).

Autoload for the P2P interface settings: NAT type, relay control, port range and packet queue size.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |

## Methods

| Returns | Method |
| --- | --- |
| [`EOS.P2P.NATType`](../api/p2p.md#nattype) | [`get_nat_type_async`](#get_nat_type_async)`()` |
| [`EOS.P2P.RelayControl`](../api/p2p.md#relaycontrol) | [`get_relay_control`](#get_relay_control)`()` |
| `bool` | [`set_relay_control`](#set_relay_control)`(relay_control: EOS.P2P.RelayControl)` |
| [`HP2PPortRange`](./hp2pportrange.md) | [`get_port_range`](#get_port_range)`()` |
| `bool` | [`set_port_range`](#set_port_range)`(port: int, max_additional_ports_to_try: int)` |
| [`HP2PPacketQueueInfo`](./hp2ppacketqueueinfo.md) | [`get_packet_queue_info`](#get_packet_queue_info)`()` |
| `bool` | [`set_packet_queue_size`](#set_packet_queue_size)`(incoming_packet_queue_max_size_bytes: int, outgoing_packet_queue_max_size_bytes: int)` |

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HP2P.LastResult`

Read-only. Result of the last call on HP2P that talked to EOS: `EOS.Result.Success` when it worked

## Method descriptions

### get_nat_type_async {#get_nat_type_async}

```gdscript
func get_nat_type_async() -> EOS.P2P.NATType
```

C#: `HP2P.GetNatTypeAsync`

Returns the current user's [`EOS.P2P.NATType`](../api/p2p.md#nattype), or its `Unknown` value on failure

### get_relay_control {#get_relay_control}

```gdscript
func get_relay_control() -> EOS.P2P.RelayControl
```

C#: `HP2P.GetRelayControl`

Get the current relay control setting

### set_relay_control {#set_relay_control}

```gdscript
func set_relay_control(relay_control: EOS.P2P.RelayControl) -> bool
```

C#: `HP2P.SetRelayControl`

Set how relay servers are to be used. Returns true if it worked

### get_port_range {#get_port_range}

```gdscript
func get_port_range() -> HP2PPortRange
```

C#: `HP2P.GetPortRange`

Returns the port P2P tries first and how many ports above it it tries when that port is unavailable, as an [`HP2PPortRange`](./hp2pportrange.md), or `null` on failure

### set_port_range {#set_port_range}

```gdscript
func set_port_range(port: int, max_additional_ports_to_try: int) -> bool
```

C#: `HP2P.SetPortRange`

Set the UDP port P2P tries first, `port`, and how many ports above it it tries when that port is in use, `max_additional_ports_to_try`. Returns true if it worked.<br /> `port` is `0` to `65535`, where `0` lets the operating system pick a port and then `max_additional_ports_to_try` must be `0` too. The last port tried, `port + max_additional_ports_to_try`, must not be above `65535`. Other values fail with `EOS.Result.InvalidParameters`

### get_packet_queue_info {#get_packet_queue_info}

```gdscript
func get_packet_queue_info() -> HP2PPacketQueueInfo
```

C#: `HP2P.GetPacketQueueInfo`

Returns the current sizes of the incoming and outgoing packet queues as an [`HP2PPacketQueueInfo`](./hp2ppacketqueueinfo.md), or `null` on failure

### set_packet_queue_size {#set_packet_queue_size}

```gdscript
func set_packet_queue_size(incoming_packet_queue_max_size_bytes: int, outgoing_packet_queue_max_size_bytes: int) -> bool
```

C#: `HP2P.SetPacketQueueSize`

Sets the maximum packet queue sizes that packets waiting to be sent or received can use. Returns true if it worked.<br /> A size of `0` lets that queue grow without a limit. A negative size fails with `EOS.Result.InvalidParameters`
