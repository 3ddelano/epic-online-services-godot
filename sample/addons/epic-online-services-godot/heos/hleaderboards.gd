## Autoload that queries leaderboard definitions and records.
extends Node

#region Signals

signal _query_finished

#endregion


#region Public vars

## Read-only. Result of the last call on HLeaderboards that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars 

var _log := HLog.logger("HLeaderboards")
var _query_running := false

#endregion


#region Built-in methods

func _ready() -> void:
	pass

#endregion


#region Public methods

## Returns all the leaderboards of the game as an [Array] of [HLeaderboard], or an empty [Array] on failure
func get_leaderboard_definitions_async() -> Array[HLeaderboard]:
	if not HUtil._check_ready(self, "HLeaderboards.get_leaderboard_definitions_async", HUtil._NEEDS_PLATFORM):
		return []
	_log.debug("Getting leaderboards...")
	var query_opts := EOS.Leaderboards.QueryLeaderboardDefinitionsOptions.new()
	var ret: Dictionary = await EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_definitions(query_opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to query leaderboards: result_code=%s" % EOS.result_str(ret))
		HUtil._report_result(self, "HLeaderboards.get_leaderboard_definitions_async", ret.result_code)
		return []
	
	var count_opts := EOS.Leaderboards.GetLeaderboardDefinitionCountOptions.new()
	var count: int = EOS.Leaderboards.LeaderboardsInterface.get_leaderboard_definition_count(count_opts)

	_log.debug("Got leaderboards: count=%s" % count)

	var leaderboards: Array[HLeaderboard] = []
	for i: int in count:
		var copy_opts := EOS.Leaderboards.CopyLeaderboardDefinitionByIndexOptions.new()
		copy_opts.leaderboard_index = i

		var copy_ret: Dictionary = EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_definition_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy leaderboard: result_code=%s" % EOS.result_str(copy_ret))
			continue
		
		leaderboards.append(HLeaderboard.from_definition(copy_ret.leaderboard_definition))

	HUtil._report_result(self, "HLeaderboards.get_leaderboard_definitions_async", EOS.Result.Success)
	return leaderboards


## Returns the top records of the leaderboard [param leaderboard_id] as an [Array] of [HLeaderboardRecord], best first, or an empty [Array] on failure.[br]
## [param limit] caps the number of records returned; [code]0[/code] returns every record EOS sends. EOS has no limit on the query itself, so this only saves copying.[br]
## Calls made at the same time run one after another, because EOS keeps the records of one leaderboard at a time.
func get_leaderboard_records_async(leaderboard_id: String, limit: int = 0) -> Array[HLeaderboardRecord]:
	if not HUtil._check_ready(self, "HLeaderboards.get_leaderboard_records_async", HUtil._NEEDS_PLATFORM):
		return []
	await _begin_query_async()
	var result: EOS.Result = await _query_ranks_async(leaderboard_id)
	var records: Array[HLeaderboardRecord] = _get_leaderboard_records(leaderboard_id, limit, result)
	_end_query()
	return records


## Returns a player's rank and score on the leaderboard [param leaderboard_id] as an [HLeaderboardRecord], or [code]null[/code].[br]
## [param product_user_id] defaults to the local player.[br]
## Returns [code]null[/code] with [member last_result] [code]EOS.Result.NotFound[/code] when the player is not in the ranked records EOS returns: they have no score yet, or rank below the top records. That is expected, so it does not emit [signal HPlatform.operation_failed]. Use [method get_user_scores_async] for the score of such a player.[br]
## Leaderboards are recalculated by EOS in the background, so a stat ingested a moment ago may not show up yet.
func get_user_rank_async(leaderboard_id: String, product_user_id: String = "") -> HLeaderboardRecord:
	if not HUtil._check_ready(self, "HLeaderboards.get_user_rank_async", HUtil._NEEDS_PLATFORM if product_user_id != "" else HUtil._NEEDS_LOGIN):
		return null
	var user_id: String = product_user_id if product_user_id != "" else HAuth.product_user_id

	await _begin_query_async()
	var result: EOS.Result = await _query_ranks_async(leaderboard_id)
	var record: HLeaderboardRecord = _get_user_rank(leaderboard_id, user_id, result)
	_end_query()
	return record


## Returns the scores of players on the leaderboard [param leaderboard_id], whatever their rank, as an [Array] of [HLeaderboardUserScore].[br]
## [param product_user_ids] are the players to look up; empty means the local player. A player with no score is left out.[br]
## The score is computed from the leaderboard's stat, aggregation and time window. Returns an empty [Array] on failure.
func get_user_scores_async(leaderboard_id: String, product_user_ids: PackedStringArray = PackedStringArray()) -> Array[HLeaderboardUserScore]:
	if not HUtil._check_ready(self, "HLeaderboards.get_user_scores_async", HUtil._NEEDS_PLATFORM if not product_user_ids.is_empty() else HUtil._NEEDS_LOGIN):
		return []
	await _begin_query_async()
	var scores: Array[HLeaderboardUserScore] = await _get_user_scores_async(leaderboard_id, product_user_ids)
	_end_query()
	return scores


#endregion


#region Private methods

func _begin_query_async() -> void:
	while _query_running:
		await _query_finished
	_query_running = true


func _end_query() -> void:
	_query_running = false
	_query_finished.emit()


func _get_leaderboard_records(leaderboard_id: String, limit: int, result: EOS.Result) -> Array[HLeaderboardRecord]:
	if result != EOS.Result.Success:
		HUtil._report_result(self, "HLeaderboards.get_leaderboard_records_async", result)
		return []

	var count_opts := EOS.Leaderboards.GetLeaderboardRecordCountOptions.new()
	var count: int = EOS.Leaderboards.LeaderboardsInterface.get_leaderboard_record_count(count_opts)
	if limit > 0:
		count = mini(count, limit)

	var records: Array[HLeaderboardRecord] = []
	for i: int in count:
		var copy_opts := EOS.Leaderboards.CopyLeaderboardRecordByIndexOptions.new()
		copy_opts.leaderboard_record_index = i
		var copy_ret: Dictionary = EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_record_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy leaderboard record: result_code=%s" % EOS.result_str(copy_ret))
			continue
		records.append(HLeaderboardRecord.from_record(leaderboard_id, copy_ret.leaderboard_record))

	HUtil._report_result(self, "HLeaderboards.get_leaderboard_records_async", EOS.Result.Success)
	return records


func _get_user_rank(leaderboard_id: String, user_id: String, result: EOS.Result) -> HLeaderboardRecord:
	var operation := "HLeaderboards.get_user_rank_async"
	if result != EOS.Result.Success:
		HUtil._report_result(self, operation, result)
		return null

	var copy_opts := EOS.Leaderboards.CopyLeaderboardRecordByUserIdOptions.new()
	copy_opts.user_id = user_id
	var copy_ret := EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_record_by_user_id(copy_opts)
	if copy_ret.result_code == EOS.Result.NotFound:
		_log.debug("Player has no rank on leaderboard: leaderboard_id=%s" % leaderboard_id)
		last_result = EOS.Result.NotFound
		return null
	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy leaderboard record: result_code=%s" % EOS.result_str(copy_ret))
		HUtil._report_result(self, operation, copy_ret.result_code)
		return null

	HUtil._report_result(self, operation, EOS.Result.Success)
	return HLeaderboardRecord.from_record(leaderboard_id, copy_ret.leaderboard_record)


func _get_user_scores_async(leaderboard_id: String, product_user_ids: PackedStringArray) -> Array[HLeaderboardUserScore]:
	var operation := "HLeaderboards.get_user_scores_async"
	var scores: Array[HLeaderboardUserScore] = []
	var user_ids := Array(product_user_ids)
	if user_ids.is_empty():
		user_ids.append(HAuth.product_user_id)

	var def_ret: Dictionary = await _get_definition_async(leaderboard_id)
	if def_ret.result_code != EOS.Result.Success:
		HUtil._report_result(self, operation, def_ret.result_code)
		return scores
	var definition: Dictionary = def_ret.definition

	_log.debug("Getting leaderboard user scores: leaderboard_id=%s, count=%s" % [leaderboard_id, user_ids.size()])
	var query_opts := EOS.Leaderboards.QueryLeaderboardUserScoresOptions.new()
	query_opts.user_ids = user_ids
	query_opts.stat_info = [{stat_name = definition.stat_name, aggregation = definition.aggregation}]
	query_opts.start_time = definition.start_time
	query_opts.end_time = definition.end_time
	var ret: Dictionary = await EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_user_scores(query_opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to query leaderboard user scores: result_code=%s" % EOS.result_str(ret))
		HUtil._report_result(self, operation, ret.result_code)
		return scores

	var count_opts := EOS.Leaderboards.GetLeaderboardUserScoreCountOptions.new()
	count_opts.stat_name = definition.stat_name
	var count := EOS.Leaderboards.LeaderboardsInterface.get_leaderboard_user_score_count(count_opts)
	for i: int in count:
		var copy_opts := EOS.Leaderboards.CopyLeaderboardUserScoreByIndexOptions.new()
		copy_opts.leaderboard_user_score_index = i
		copy_opts.stat_name = definition.stat_name
		var copy_ret := EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_user_score_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy leaderboard user score: result_code=%s" % EOS.result_str(copy_ret))
			continue
		scores.append(HLeaderboardUserScore.from_user_score(leaderboard_id, definition.stat_name, copy_ret.leaderboard_user_score))

	HUtil._report_result(self, operation, EOS.Result.Success)
	return scores


func _query_ranks_async(leaderboard_id: String) -> EOS.Result:
	_log.debug("Getting leaderboard ranks: leaderboard_id=%s" % leaderboard_id)
	var query_opts := EOS.Leaderboards.QueryLeaderboardRanksOptions.new()
	query_opts.leaderboard_id = leaderboard_id
	var ret: Dictionary = await EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_ranks(query_opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to query leaderboard ranks: result_code=%s" % EOS.result_str(ret))
	return ret.result_code


func _get_definition_async(leaderboard_id: String) -> Dictionary:
	var copy_opts := EOS.Leaderboards.CopyLeaderboardDefinitionByLeaderboardIdOptions.new()
	copy_opts.leaderboard_id = leaderboard_id
	var copy_ret := EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_definition_by_leaderboard_id(copy_opts)
	if not EOS.is_success(copy_ret):
		var query_ret: Dictionary = await EOS.Leaderboards.LeaderboardsInterface.query_leaderboard_definitions(EOS.Leaderboards.QueryLeaderboardDefinitionsOptions.new()).completed
		if not EOS.is_success(query_ret):
			_log.error("Failed to query leaderboards: result_code=%s" % EOS.result_str(query_ret))
			return {result_code = query_ret.result_code}
		copy_ret = EOS.Leaderboards.LeaderboardsInterface.copy_leaderboard_definition_by_leaderboard_id(copy_opts)
	if not EOS.is_success(copy_ret):
		_log.error("Failed to copy leaderboard definition: result_code=%s, leaderboard_id=%s" % [EOS.result_str(copy_ret), leaderboard_id])
		return {result_code = copy_ret.result_code}
	return {result_code = EOS.Result.Success, definition = copy_ret.leaderboard_definition}

#endregion
