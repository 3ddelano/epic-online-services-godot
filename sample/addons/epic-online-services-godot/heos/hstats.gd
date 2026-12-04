## Autoload that queries and ingests the local user's stats.
extends Node

#region Signals

#endregion


#region Public vars

## Result of the last call on HStats that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars 

var _log = HLog.logger("HStats")

#endregion


#region Built-in methods

func _ready() -> void:
	pass

#endregion


#region Public methods

## Returns an [Array] of stats for the current user.
## Each stat has:[codeblock]
## name: String - name of the stat
## value: int - current value for the stat
## start_time: int - unix timestamp or EOS.Stats.STATS_TIME_UNDEFINED
## end_time: int - unix timestamp or EOS.Stats.STATS_TIME_UNDEFINED
## [/codeblock]
func get_stats_async() -> Array:
	_log.debug("Getting stats for user...")
	var query_opts = EOS.Stats.QueryStatsOptions.new()
	var ret = await EOS.Stats.StatsInterface.query_stats(query_opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to query stats: result_code=%s" % EOS.result_str(ret))
		HUtil._report_result(self, "HStats.get_stats_async", ret.result_code)
		return []

	var stats_count: int = EOS.Stats.StatsInterface.get_stats_count(EOS.Stats.GetStatsCountOptions.new())
	_log.debug("Got stats: count=%s" % stats_count)

	var stats = []
	for i: int in range(stats_count):
		var copy_opts = EOS.Stats.CopyStatByIndexOptions.new()
		copy_opts.stat_index = i
		var copy_ret = EOS.Stats.StatsInterface.copy_stat_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy stat: result_code=%s" % EOS.result_str(copy_ret))
		else:
			stats.append(copy_ret.stat)
	HUtil._report_result(self, "HStats.get_stats_async", EOS.Result.Success)
	return stats


## Ingest a stat by the specified amount. Returns true if it worked
func ingest_stat_async(stat_name: String, _ingest_amount: int) -> bool:
	_log.debug("Ingesting stat: name=%s, amount=%s" % [stat_name, _ingest_amount])
	var opts = EOS.Stats.IngestStatOptions.new()
	opts.local_user_id = HAuth.product_user_id
	opts.target_user_id = HAuth.product_user_id
	opts.stats = [
		{stat_name = stat_name, ingest_amount = _ingest_amount},
	]
	var ret = await EOS.Stats.StatsInterface.ingest_stat(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to ingest stat: result_code=%s" % EOS.result_str(ret))
	return HUtil._report_result(self, "HStats.ingest_stat_async", ret.result_code)
	

#endregion


#region Private methods


#endregion
