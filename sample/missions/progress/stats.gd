extends Mission

var _name: LineEdit
var _amount: SpinBox
var _stats_table: DataTable


func lead() -> String:
	return "Stats are numbers the backend keeps for each player: kills, wins, distance run. Your game sends increments, and EOS combines them the way the stat is set up in the Developer Portal."


func how_it_works() -> String:
	return "You never set a stat directly. You [b]ingest[/b] an amount, and the backend applies the stat's aggregation (sum, max, min or latest) to the stored value. Stats also feed achievements and leaderboards, so one ingest can unlock an achievement and move you up a ranking.\n\nReading works in two steps, like most EOS data: [b]query_stats[/b] fetches the values into the SDK's cache, then [b]copy_stat_by_index[/b] or [b]copy_stat_by_name[/b] reads them from the cache without another round trip. [b]ingest_stat[/b] takes several stats at once, and [b]query_stats[/b] can read another player's stats when the client policy allows it.\n\nThe high-level [code]HStats[/code] wraps these as [code]ingest_async({\"kills\": 1, \"wins\": 1})[/code] and [code]get_stats_async(product_user_id, stat_names)[/code]."


func docs() -> Array:
	return [
		["Stats interface", "https://dev.epicgames.com/docs/game-services/stats"],
		["Set up stats in the Developer Portal", "https://dev.epicgames.com/docs/dev-portal/game-services/stats"],
	]


func build() -> void:
	var ingest := add_step("ingest", "Send a stat", "Add an amount to a stat set up for this product. The sample's portal has stat_sum.")
	_name = text_input("Stat name", "stat_sum")
	_amount = number_input(1, 1000, 10)
	ingest.add_body(row([field("Stat name", _name), field("Amount", _amount)]))
	ingest.add_action("Ingest", _ingest, true)
	ingest.repeatable = true

	var query := add_step("query", "Read your stats back", "Fetch every stat this player has and list them.")
	_stats_table = table(["Stat", "Value"], "Query to see your stats.")
	query.add_body(_stats_table)
	query.add_action("Query stats", _query, true)
	query.repeatable = true

	var copy := add_step("copy", "Read one stat by name", "Copy a single stat from the cache you just filled.")
	copy.add_action("Copy stat", _copy, true)
	copy.repeatable = true


func _stat_name() -> String:
	return _name.text.strip_edges()


func _ingest() -> void:
	var stat_name := _stat_name()
	if stat_name == "":
		failed("ingest", "Enter the name of a stat from the Developer Portal.")
		return
	var amount := int(_amount.value)
	#region ingest
	var opts := EOS.Stats.IngestStatOptions.new()
	opts.stats = [{stat_name = stat_name, ingest_amount = amount}]
	var ret: Dictionary = await track(EOS.Stats.StatsInterface.ingest_stat(opts), "ingest_stat").completed
	#endregion
	if ok(ret):
		done("ingest", "Sent +%d to %s." % [amount, stat_name])
	else:
		failed("ingest", "Failed: %s. Check that %s exists under Stats in the Developer Portal." % [result_text(ret), stat_name])


func _query() -> void:
	#region query
	var ret: Dictionary = await track(EOS.Stats.StatsInterface.query_stats(EOS.Stats.QueryStatsOptions.new()), "query_stats").completed
	var count := EOS.Stats.StatsInterface.get_stats_count(EOS.Stats.GetStatsCountOptions.new())
	var stats := []
	for i in count:
		var copy_opts := EOS.Stats.CopyStatByIndexOptions.new()
		copy_opts.stat_index = i
		var copy_ret := EOS.Stats.StatsInterface.copy_stat_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			stats.append(copy_ret.stat)
	#endregion
	if not ok(ret):
		failed("query", ret)
		return
	_stats_table.clear()
	for stat in stats:
		_stats_table.add_row([stat.name, stat.value])
	done("query", "%d stat%s for this player." % [stats.size(), "" if stats.size() == 1 else "s"])


func _copy() -> void:
	var stat_name := _stat_name()
	#region copy
	var opts := EOS.Stats.CopyStatByNameOptions.new()
	opts.name = stat_name
	var ret := EOS.Stats.StatsInterface.copy_stat_by_name(opts)
	#endregion
	record("copy_stat_by_name", ret.result_code, stat_name)
	if ok(ret):
		done("copy", "%s is %d." % [stat_name, ret.stat.value])
	elif ret.result_code == EOS.Result.NotFound:
		failed("copy", "No value for %s in the cache. Query after an ingest, and check the name under Stats in the Developer Portal: an ingest of a name that isn't a stat succeeds too." % stat_name)
	else:
		failed("copy", ret)
