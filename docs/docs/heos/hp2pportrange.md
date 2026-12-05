---
title: HP2PPortRange
sidebar_position: 29
description: "The P2P port range, returned by HP2P.get_port_range"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hp2p_port_range.gd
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
