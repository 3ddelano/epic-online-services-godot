## The P2P port range, returned by [code]HP2P.get_port_range[/code]
class_name HP2PPortRange
extends RefCounted


## The port P2P tries first
var port: int

## How many ports above [member port] P2P tries when [member port] is unavailable
var max_additional_ports_to_try: int


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HP2PPortRange")
