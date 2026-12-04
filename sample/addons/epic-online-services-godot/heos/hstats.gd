## Autoload that ingests the local user's stats and reads any player's stats.
extends Node

#region Signals

#endregion


#region Public vars

## Result of the last call on HStats that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars 

const _MAX_INGEST_STATS := 3000

var _log := HLog.logger("HStats")

#endregion


#region Built-in methods

func _ready() -> void:
	pass

#endregion


#region Public methods

## Returns an [Array] of stats for a player, or an empty [Array] on failure.[br]
## [param product_user_id] is the player to read; empty means the local player. Whether a game client can read another player's stats depends on the client policy in the Developer Portal.[br]
## [param stat_names] limits the result to those stats, leaving out the ones the player has no value for; empty returns every stat the player has. A name that is not a stat of this product makes the call fail with [code]EOS.Result.NotFound[/code].[br]
## Each stat has:[codeblock]
## name: String - name of the stat
## value: int - current value for the stat
## start_time: int - unix timestamp or EOS.Stats.STATS_TIME_UNDEFINED
## end_time: int - unix timestamp or EOS.Stats.STATS_TIME_UNDEFINED
## [/codeblock]
func get_stats_async(product_user_id: String = "", stat_names: Array[String] = []) -> Array[Dictionary]:
	var operation := "HStats.get_stats_async"
	if not HAuth.is_logged_in():
		HUtil._report_result(self, operation, EOS.Result.InvalidUser)
		return []
	var target_user_id: String = product_user_id if product_user_id != "" else HAuth.product_user_id

	_log.debug("Getting stats for user...")
	var query_opts := EOS.Stats.QueryStatsOptions.new()
	query_opts.target_user_id = target_user_id
	query_opts.stat_names = stat_names
	var ret: Dictionary = await EOS.Stats.StatsInterface.query_stats(query_opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to query stats: result_code=%s" % EOS.result_str(ret))
		HUtil._report_result(self, operation, ret.result_code)
		return []

	var stats: Array[Dictionary] = []
	if not stat_names.is_empty():
		for stat_name: String in stat_names:
			var name_opts := EOS.Stats.CopyStatByNameOptions.new()
			name_opts.target_user_id = target_user_id
			name_opts.name = stat_name
			var name_ret: Dictionary = EOS.Stats.StatsInterface.copy_stat_by_name(name_opts)
			if EOS.is_success(name_ret):
				stats.append(name_ret.stat)
			elif name_ret.result_code != EOS.Result.NotFound:
				_log.error("Failed to copy stat: result_code=%s" % EOS.result_str(name_ret))
		HUtil._report_result(self, operation, EOS.Result.Success)
		return stats

	var count_opts := EOS.Stats.GetStatsCountOptions.new()
	count_opts.target_user_id = target_user_id
	var stats_count: int = EOS.Stats.StatsInterface.get_stats_count(count_opts)
	_log.debug("Got stats: count=%s" % stats_count)

	for i: int in range(stats_count):
		var copy_opts := EOS.Stats.CopyStatByIndexOptions.new()
		copy_opts.target_user_id = target_user_id
		copy_opts.stat_index = i
		var copy_ret: Dictionary = EOS.Stats.StatsInterface.copy_stat_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy stat: result_code=%s" % EOS.result_str(copy_ret))
		else:
			stats.append(copy_ret.stat)
	HUtil._report_result(self, operation, EOS.Result.Success)
	return stats


## Ingest several stats for the local player in one request. Returns true if it worked.[br]
## [param stats] maps each stat name ([String]) to the amount to ingest ([int]), e.g. [code]{"kills": 1, "wins": 1}[/code]. EOS applies each stat's aggregation to the amount.
func ingest_async(stats: Dictionary) -> bool:
	return HUtil._report_result(self, "HStats.ingest_async", await _ingest_async(stats))


## Ingest a stat by the specified amount. Returns true if it worked
func ingest_stat_async(stat_name: String, ingest_amount: int) -> bool:
	return HUtil._report_result(self, "HStats.ingest_stat_async", await _ingest_async({stat_name: ingest_amount}))


#endregion


#region Private methods

func _ingest_async(stats: Dictionary) -> EOS.Result:
	if not HAuth.is_logged_in():
		return EOS.Result.InvalidUser
	if stats.is_empty() or stats.size() > _MAX_INGEST_STATS:
		return EOS.Result.InvalidParameters

	var ingest_data: Array[Dictionary] = []
	for stat_name: Variant in stats:
		var amount: Variant = stats[stat_name]
		if not (stat_name is String or stat_name is StringName) or str(stat_name) == "" or typeof(amount) != TYPE_INT:
			_log.error("Invalid stat to ingest: name=%s, amount=%s" % [stat_name, amount])
			return EOS.Result.InvalidParameters
		ingest_data.append({stat_name = str(stat_name), ingest_amount = amount})

	_log.debug("Ingesting stats: %s" % [stats])
	var opts := EOS.Stats.IngestStatOptions.new()
	opts.local_user_id = HAuth.product_user_id
	opts.target_user_id = HAuth.product_user_id
	opts.stats = ingest_data
	var ret: Dictionary = await EOS.Stats.StatsInterface.ingest_stat(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to ingest stats: result_code=%s" % EOS.result_str(ret))
	return ret.result_code

#endregion
