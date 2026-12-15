## Autoload that ingests the local user's stats and reads any player's stats.
extends Node

#region Public vars

## Read-only. Result of the last call on HStats that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars

const _MAX_INGEST_STATS := 3000

var _log := HLog.logger("HStats")

#endregion


#region Public methods

## Returns the stats of a player as an [Array] of [HStat], or an empty [Array] on failure.[br]
## [param product_user_id] is the player to read; empty means the local player. Whether a game client can read another player's stats depends on the client policy in the Developer Portal. An id that is not a product user id fails with [code]EOS.Result.InvalidParameters[/code].[br]
## [param stat_names] limits the result to those stats, leaving out the ones the player has no value for; empty returns every stat the player has. A name that is not a stat of this product makes the call fail with [code]EOS.Result.NotFound[/code].
func get_stats_async(product_user_id: String = "", stat_names: PackedStringArray = PackedStringArray()) -> Array[HStat]:
	var operation := "HStats.get_stats_async"
	var target_user_id: String = product_user_id if product_user_id != "" else HUtil._local_user_id()
	if not await _query_stats_async(operation, target_user_id, stat_names):
		return []

	var stats: Array[HStat] = []
	if not stat_names.is_empty():
		for stat_name: String in stat_names:
			var name_opts := EOS.Stats.CopyStatByNameOptions.new()
			name_opts.target_user_id = target_user_id
			name_opts.name = stat_name
			var name_ret: Dictionary = EOS.Stats.StatsInterface.copy_stat_by_name(name_opts)
			if EOS.is_success(name_ret):
				stats.append(HStat.from_stat(target_user_id, name_ret.stat))
			elif name_ret.result_code != EOS.Result.NotFound:
				_log.error("Failed to copy stat: result_code=%s" % EOS.result_str(name_ret))
		HUtil._report_result(self, operation, EOS.Result.Success)
		return stats

	var copy_opts := EOS.Stats.CopyAllStatsOptions.new()
	copy_opts.target_user_id = target_user_id
	for stat: Dictionary in EOS.Stats.StatsInterface.copy_all_stats(copy_opts):
		stats.append(HStat.from_stat(target_user_id, stat))
	_log.debug("Got stats: count=%s" % stats.size())
	HUtil._report_result(self, operation, EOS.Result.Success)
	return stats


## Returns the stat [param stat_name] of a player as an [HStat], or [code]null[/code].[br]
## [param product_user_id] is the player to read; empty means the local player.[br]
## Returns [code]null[/code] with [member last_result] [code]EOS.Result.NotFound[/code] when the player has no value for the stat yet. That is expected, so it does not emit [signal HPlatform.operation_failed]. A name that is not a stat of this product fails the same way as in [method get_stats_async].
func get_stat_async(stat_name: String, product_user_id: String = "") -> HStat:
	var operation := "HStats.get_stat_async"
	var target_user_id: String = product_user_id if product_user_id != "" else HUtil._local_user_id()
	if not await _query_stats_async(operation, target_user_id, PackedStringArray([stat_name])):
		return null
	var name_opts := EOS.Stats.CopyStatByNameOptions.new()
	name_opts.target_user_id = target_user_id
	name_opts.name = stat_name
	var name_ret: Dictionary = EOS.Stats.StatsInterface.copy_stat_by_name(name_opts)
	if name_ret.result_code == EOS.Result.NotFound:
		_log.debug("Player has no value for stat: stat_name=%s" % stat_name)
		last_result = EOS.Result.NotFound
		return null
	if not EOS.is_success(name_ret):
		HUtil._report_result(self, operation, name_ret.result_code)
		return null
	HUtil._report_result(self, operation, EOS.Result.Success)
	return HStat.from_stat(target_user_id, name_ret.stat)


## Ingest several stats for the local player in one request. Returns true if it worked.[br]
## [param stats] maps each stat name ([String]) to the amount to ingest ([int]), e.g. [code]{"kills": 1, "wins": 1}[/code]. EOS applies each stat's aggregation to the amount.[br]
## EOS doesn't check the names: an ingest of a name that is not a stat of this product succeeds and changes nothing, and reading it with [method get_stat_async] then fails with [code]EOS.Result.NotFound[/code].
func ingest_async(stats: Dictionary) -> bool:
	if not HUtil._check_ready(self, "HStats.ingest_async"):
		return false
	return _report_ingest("HStats.ingest_async", await _ingest_async(stats))


## Ingest a stat by the specified amount. Returns true if it worked. Like [method ingest_async], it succeeds for a name that is not a stat of this product
func ingest_stat_async(stat_name: String, ingest_amount: int) -> bool:
	if not HUtil._check_ready(self, "HStats.ingest_stat_async"):
		return false
	return _report_ingest("HStats.ingest_stat_async", await _ingest_async({stat_name: ingest_amount}))


#endregion


#region Private methods

func _query_stats_async(operation: String, target_user_id: String, stat_names: PackedStringArray) -> bool:
	if not HUtil._check_ready(self, operation) or not HUtil._check_product_user_ids(self, operation, PackedStringArray([target_user_id])):
		return false
	_log.debug("Getting stats for user...")
	var query_opts := EOS.Stats.QueryStatsOptions.new()
	query_opts.target_user_id = target_user_id
	query_opts.stat_names = stat_names
	var ret: Dictionary = await EOS.Stats.StatsInterface.query_stats(query_opts).completed
	if ret.result_code == EOS.Result.NotFound and not stat_names.is_empty():
		var missing: PackedStringArray = await _missing_stats_async(target_user_id, stat_names)
		_log.error("%s failed: result_code=NotFound. This product has no stat named %s; the names are the ones under Stats in the Developer Portal" % [operation, " or ".join(missing)])
		HUtil._report_result(self, operation, ret.result_code, false)
		return false
	if not EOS.is_success(ret):
		HUtil._report_result(self, operation, ret.result_code)
		return false
	return true


func _missing_stats_async(target_user_id: String, stat_names: PackedStringArray) -> PackedStringArray:
	if stat_names.size() == 1:
		return stat_names
	var requests: Array[EOSGRequest] = []
	for stat_name: String in stat_names:
		var query_opts := EOS.Stats.QueryStatsOptions.new()
		query_opts.target_user_id = target_user_id
		query_opts.stat_names = PackedStringArray([stat_name])
		requests.append(EOS.Stats.StatsInterface.query_stats(query_opts))
	var missing: PackedStringArray = []
	for i: int in requests.size():
		var ret: Dictionary = await EOS.wait(requests[i])
		if ret.result_code == EOS.Result.NotFound:
			missing.append(stat_names[i])
	return missing if not missing.is_empty() else stat_names


func _report_ingest(operation: String, ret: Dictionary) -> bool:
	if ret.problem != "":
		return HUtil._report_problem(self, operation, ret.result_code, ret.problem)
	return HUtil._report_result(self, operation, ret.result_code)


func _ingest_async(stats: Dictionary) -> Dictionary:
	if stats.is_empty():
		return {result_code = EOS.Result.InvalidParameters, problem = "stats is empty, pass at least one stat name and amount"}
	if stats.size() > _MAX_INGEST_STATS:
		return {result_code = EOS.Result.InvalidParameters, problem = "stats has %d entries, EOS takes up to %d in one request" % [stats.size(), _MAX_INGEST_STATS]}

	var ingest_data: Array[Dictionary] = []
	for stat_name: Variant in stats:
		var amount: Variant = stats[stat_name]
		if not (stat_name is String or stat_name is StringName) or str(stat_name) == "":
			return {result_code = EOS.Result.InvalidParameters, problem = "stat names must be non-empty Strings, got %s" % var_to_str(stat_name)}
		if typeof(amount) != TYPE_INT:
			return {result_code = EOS.Result.InvalidParameters, problem = "the amount of %s must be an int, got %s" % [stat_name, type_string(typeof(amount))]}
		ingest_data.append({stat_name = str(stat_name), ingest_amount = amount})

	_log.debug("Ingesting stats: %s" % [stats])
	var opts := EOS.Stats.IngestStatOptions.new()
	opts.local_user_id = HUtil._local_user_id()
	opts.target_user_id = HUtil._local_user_id()
	opts.stats = ingest_data
	var ret: Dictionary = await EOS.Stats.StatsInterface.ingest_stat(opts).completed
	return {result_code = ret.result_code, problem = ""}

#endregion
