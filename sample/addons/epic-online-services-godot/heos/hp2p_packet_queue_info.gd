## The P2P packet queue sizes, returned by [code]HP2P.get_packet_queue_info[/code]
class_name HP2PPacketQueueInfo
extends RefCounted


## Number of packets in the incoming queue
var incoming_packet_queue_current_packet_count: int

## Bytes in the incoming queue
var incoming_packet_queue_current_size_bytes: int

## Maximum bytes of the incoming queue
var incoming_packet_queue_max_size_bytes: int

## Number of packets in the outgoing queue
var outgoing_packet_queue_current_packet_count: int

## Bytes in the outgoing queue
var outgoing_packet_queue_current_size_bytes: int

## Maximum bytes of the outgoing queue
var outgoing_packet_queue_max_size_bytes: int


## Creates an [HP2PPacketQueueInfo] from a packet queue info [Dictionary] of the low-level API
static func from_packet_queue_info(info: Dictionary) -> HP2PPacketQueueInfo:
	var ret := HP2PPacketQueueInfo.new()
	ret.incoming_packet_queue_current_packet_count = info.get("incoming_packet_queue_current_packet_count", 0)
	ret.incoming_packet_queue_current_size_bytes = info.get("incoming_packet_queue_current_size_bytes", 0)
	ret.incoming_packet_queue_max_size_bytes = info.get("incoming_packet_queue_max_size_bytes", 0)
	ret.outgoing_packet_queue_current_packet_count = info.get("outgoing_packet_queue_current_packet_count", 0)
	ret.outgoing_packet_queue_current_size_bytes = info.get("outgoing_packet_queue_current_size_bytes", 0)
	ret.outgoing_packet_queue_max_size_bytes = info.get("outgoing_packet_queue_max_size_bytes", 0)
	return ret


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HP2PPacketQueueInfo")
