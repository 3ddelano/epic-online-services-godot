---
title: HP2PPortRange
sidebar_position: 29
description: "The P2P port range, returned by HP2P.get_port_range()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hp2p_port_range.gd
---

# HP2PPortRange

Class, defined in `heos/hp2p_port_range.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HP2PPortRange`. Generated from the script's `##` comments.

Guide: [Multiplayer](../topics/multiplayer.md). Low-level API: [P2P](../api/p2p.md).

The P2P port range, returned by [`HP2P.get_port_range()`](./hp2p.md#get_port_range).

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `int` | [`port`](#port) |  |
| `int` | [`max_additional_ports_to_try`](#max_additional_ports_to_try) |  |

## Property descriptions

### port {#port}

```gdscript
var port: int
```

C#: `HP2PPortRange.Port`

The port P2P tries first

### max_additional_ports_to_try {#max_additional_ports_to_try}

```gdscript
var max_additional_ports_to_try: int
```

C#: `HP2PPortRange.MaxAdditionalPortsToTry`

How many ports above [`port`](#port) P2P tries when [`port`](#port) is unavailable
