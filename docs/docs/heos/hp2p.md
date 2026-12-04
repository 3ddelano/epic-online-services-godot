---
title: HP2P
sidebar_position: 8
---

# HP2P

Autoload, defined in `heos/hp2p.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload for the P2P interface settings: NAT type, relay control, port range and packet queue size.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Result of the last call on HP2P that talked to EOS: `EOS.Result.Success` when it worked

## Methods

### get_nat_type_async {#get_nat_type_async}

```gdscript
func get_nat_type_async() -> EOS.P2P.NATType
```

Returns the current user's NAT type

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
func get_port_range() -> Dictionary
```

Get the current chosen port and the amount of other ports to try above the chosen port if the chosen port is unavailable. Returns a `Dictionary` with the following keys: - result\_code: EOS.Result - port: int - max\_additional\_ports\_to\_try: int

### set_port_range {#set_port_range}

```gdscript
func set_port_range(port: int, max_additional_ports_to_try: int) -> bool
```

Set configuration options related to network ports. Returns true if it worked

### get_packet_queue_info {#get_packet_queue_info}

```gdscript
func get_packet_queue_info() -> Dictionary
```

Gets the current cached information related to the incoming and outgoing packet queues Returns a `Dictionary` with the following keys: - result\_code: EOS.Result - incoming\_packet\_queue\_current\_packet\_count: int - incoming\_packet\_queue\_current\_size\_bytes: int - incoming\_packet\_queue\_max\_size\_bytes: int - outgoing\_packet\_queue\_current\_packet\_count: int - outgoing\_packet\_queue\_current\_size\_bytes: int - outgoing\_packet\_queue\_max\_size\_bytes: int

### set_packet_queue_size {#set_packet_queue_size}

```gdscript
func set_packet_queue_size(incoming_packet_queue_max_size_bytes: int, outgoing_packet_queue_max_size_bytes: int) -> bool
```

Sets the maximum packet queue sizes that packets waiting to be sent or received can use. Returns true if it worked
