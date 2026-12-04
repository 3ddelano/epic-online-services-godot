---
title: HP2PPortRange
sidebar_position: 29
---

# HP2PPortRange

Class, defined in `heos/hp2p_port_range.gd`, extends `RefCounted`. Generated from the script's `##` comments.

The P2P port range, returned by `HP2P.get_port_range`

## Properties

### port {#port}

```gdscript
var port: int
```

The port P2P tries first

### max_additional_ports_to_try {#max_additional_ports_to_try}

```gdscript
var max_additional_ports_to_try: int
```

How many ports above [`port`](#port) P2P tries when [`port`](#port) is unavailable
