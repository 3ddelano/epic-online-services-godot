## A player's stat, returned by [method HStats.get_stats_async] and [method HStats.get_stat_async].
class_name HStat
extends RefCounted


## Name of the stat
var name: String

## Current value of the stat, aggregated the way the stat aggregates ingested amounts
var value: int

## Unix timestamp of the start of the stat's time window, or [constant EOS.Stats.STATS_TIME_UNDEFINED]
var start_time: int = EOS.Stats.STATS_TIME_UNDEFINED

## Unix timestamp of the end of the stat's time window, or [constant EOS.Stats.STATS_TIME_UNDEFINED]
var end_time: int = EOS.Stats.STATS_TIME_UNDEFINED

## Product user id of the player the stat belongs to
var product_user_id: String


## Creates an [HStat] from a stat [Dictionary] of the low-level API
static func from_stat(p_product_user_id: String, stat: Dictionary) -> HStat:
	var ret := HStat.new()
	ret.product_user_id = p_product_user_id
	ret.name = stat.get("name", "")
	ret.value = stat.get("value", 0)
	ret.start_time = stat.get("start_time", EOS.Stats.STATS_TIME_UNDEFINED)
	ret.end_time = stat.get("end_time", EOS.Stats.STATS_TIME_UNDEFINED)
	return ret


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HStat")
