## Autoload that creates, updates, searches and joins sessions.
extends Node


#region Public vars

## Result of the last call on HSessions that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success

## The maximum number of sessions to return in [method search_by_attribute_async]
var max_search_results: int = 25

#endregion


#region Private vars 

var _log := HLog.logger("HSessions")

#endregion


#region Public methods

## Create a session modification for a new session. Returns [EOSGSessionModification] or [code]null[/code]. Pass it to [method update_session_async] to create the session
func create_session(opts: EOS.Sessions.CreateSessionModificationOptions) -> EOSGSessionModification:
	_log.debug("Creating session...")
	var ret: Dictionary = EOS.Sessions.SessionsInterface.create_session_modification(opts)
	if not EOS.is_success(ret):
		_log.error("Failed to create session: %s" % EOS.result_str(ret))
		HUtil._report_result(self, "HSessions.create_session", ret.result_code)
		return null
	
	var session_mod: EOSGSessionModification = ret.session_modification
	
	_log.debug("Session created session_name=%s, session_id=%s" % [opts.session_name, opts.session_id])
	
	HUtil._report_result(self, "HSessions.create_session", EOS.Result.Success)
	return session_mod


## Create or update a session from a session modification. Returns true if it worked
func update_session_async(p_session: EOSGSessionModification) -> bool:
	_log.debug("Updating session...")
	
	var opts: EOS.Sessions.UpdateSessionOptions = EOS.Sessions.UpdateSessionOptions.new()
	opts.session_modification = p_session
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.update_session(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to update session: %s" % EOS.result_str(ret))
		return HUtil._report_result(self, "HSessions.update_session_async", ret.result_code)
	
	_log.debug("Session updated session_name=%s, session_id=%s" % [ret.session_name, ret.session_id])
	return HUtil._report_result(self, "HSessions.update_session_async", EOS.Result.Success)


## Returns the [EOSGActiveSession] for a session name, or [code]null[/code]
func get_active_session(p_session_name: String) -> EOSGActiveSession:
	_log.debug("Getting active session... session_name=%s" % p_session_name)
	
	var opts := EOS.Sessions.CopyActiveSessionHandleOptions.new()
	opts.session_name = p_session_name
	var ret: Dictionary = EOS.Sessions.SessionsInterface.copy_active_session_handle(opts)
	if not EOS.is_success(ret):
		_log.error("Failed to get active session: %s" % EOS.result_str(ret))
		HUtil._report_result(self, "HSessions.get_active_session", ret.result_code)
		return null
	
	_log.debug("Got active session session_name=%s" % p_session_name)
	HUtil._report_result(self, "HSessions.get_active_session", EOS.Result.Success)
	return ret.active_session


## Join a session, e.g. one returned from a search, under a local session name. Returns true if it worked
func join_async(session: EOSGSessionDetails, session_name: String, presence_enabled: bool = false) -> bool:
	if not session:
		return HUtil._report_result(self, "HSessions.join_async", EOS.Result.InvalidParameters)
	var info_ret: Dictionary = session.copy_info()
	if not info_ret.get("session_info"):
		var info_res: EOS.Result = info_ret.get("result_code", EOS.Result.InvalidParameters)
		_log.error("Failed to copy session info: result_code=%s" % EOS.result_str(info_res))
		return HUtil._report_result(self, "HSessions.join_async", EOS.Result.InvalidParameters if info_res == EOS.Result.Success else info_res)
	var session_id: String = info_ret.session_info.session_id
	_log.debug("Joining session... session_name=%s, session_id=%s" % [session_name, session_id])

	var opts := EOS.Sessions.JoinSessionOptions.new()
	opts.session_details = session
	opts.presence_enabled = presence_enabled
	opts.session_name = session_name
	var ret: Dictionary = await EOS.Sessions.SessionsInterface.join_session(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to join session session_id=%s: result_code=%s" % [session_id, EOS.result_str(ret)])
		return HUtil._report_result(self, "HSessions.join_async", ret.result_code)

	_log.debug("Session joined: session_id=%s" % session_id)
	return HUtil._report_result(self, "HSessions.join_async", EOS.Result.Success)


## Search for sessions based on attributes, like [method HLobbies.search_by_attribute_async]. Returns an [Array] of [EOSGSessionDetails], empty on failure
func search_by_attribute_async(attributes: Variant) -> Array[EOSGSessionDetails]:
	return await _search_by_attribute_async(attributes, "HSessions.search_by_attribute_async")


## (Advanced) Create a new session search. Returns [EOSGSessionSearch] or null. Use [method search_async] to perform the search
func create_search(opts: EOS.Sessions.CreateSessionSearchOptions) -> EOSGSessionSearch:
	return _create_search(opts, "HSessions.create_search")


## (Advanced) Perform the session search. Returns an [Array] of [EOSGSessionDetails], empty on failure
func search_async(session_search: EOSGSessionSearch) -> Array[EOSGSessionDetails]:
	return await _search_async(session_search, "HSessions.search_async")

#endregion


#region Private methods

func _search_by_attribute_async(attributes: Variant, operation: String) -> Array[EOSGSessionDetails]:
	var filters: Array = [attributes] if attributes is Dictionary else attributes
	_log.debug("Searching for session by attributes: attributes=%s" % str(filters))
	var opts := EOS.Sessions.CreateSessionSearchOptions.new()
	opts.max_search_results = max_search_results
	
	var search: EOSGSessionSearch = _create_search(opts, operation)
	if not search:
		return []
	
	for attr: Dictionary in filters:
		var param_opts := EOS.Sessions.SessionSearchSetParameterOptions.new()
		param_opts.key = attr.key
		param_opts.value = attr.value
		param_opts.value_type = HUtil._attribute_type(attr.value)
		param_opts.comparison_op = attr.get("comparison", EOS.ComparisonOp.Equal)
		search.set_parameter(param_opts)

	return await _search_async(search, operation)


func _create_search(opts: EOS.Sessions.CreateSessionSearchOptions, operation: String) -> EOSGSessionSearch:
	_log.debug("Creating session search...")
	
	var create_ret: Dictionary = EOS.Sessions.SessionsInterface.create_session_search(opts)
	if not EOS.is_success(create_ret):
		_log.error("Failed to create session search: result_code=%s" % EOS.result_str(create_ret))
		HUtil._report_result(self, operation, create_ret.result_code)
		return null
	
	HUtil._report_result(self, operation, EOS.Result.Success)
	return create_ret.session_search


func _search_async(session_search: EOSGSessionSearch, operation: String) -> Array[EOSGSessionDetails]:
	_log.debug("Searching for sessions...")

	var find_opts := EOS.Sessions.SessionSearchFindOptions.new()
	find_opts.local_user_id = HAuth.product_user_id
	var search_ret: Dictionary = await session_search.find(find_opts).completed
	if not EOS.is_success(search_ret):
		_log.error("Failed to search for sessions: result_code=%s" % EOS.result_str(search_ret))
		HUtil._report_result(self, operation, search_ret.result_code)
		return []
	
	var count: int = session_search.get_search_result_count()
	_log.debug("Found sessions: count=%s" % count)
	
	var sessions: Array[EOSGSessionDetails] = []
	for search_idx: int in count:
		var copy_opts := EOS.Sessions.SessionSearchCopySearchResultByIndexOptions.new()
		copy_opts.session_index = search_idx
		var copy_ret: Dictionary = session_search.copy_search_result_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy session search result by index: result_code=%s" % EOS.result_str(copy_ret))
			continue
	
		sessions.append(copy_ret.session_details)
	
	HUtil._report_result(self, operation, EOS.Result.Success)
	return sessions

#endregion
