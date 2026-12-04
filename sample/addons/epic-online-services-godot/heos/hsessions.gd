extends Node


#region Public vars

var max_search_results = 25

#endregion


#region Private vars 

var _log = HLog.logger("HSessions")

#endregion


#region Public methods

func create_session(opts: EOS.Sessions.CreateSessionModificationOptions) -> EOSGSessionModification:
	_log.debug("Creating session...")
	var ret = EOS.Sessions.SessionsInterface.create_session_modification(opts)
	if not EOS.is_success(ret):
		_log.error("Failed to create session: %s" % EOS.result_str(ret))
		return null
	
	var session_mod = ret.session_modification
	
	_log.debug("Session created session_name=%s, session_id=%s" % [opts.session_name, opts.session_id])
	
	return session_mod


func update_session_async(p_session: EOSGSessionModification) -> bool:
	_log.debug("Updating session...")
	
	var opts: EOS.Sessions.UpdateSessionOptions = EOS.Sessions.UpdateSessionOptions.new()
	opts.session_modification = p_session
	var ret = await EOS.Sessions.SessionsInterface.update_session(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to update session: %s" % EOS.result_str(ret))
		return false
	
	_log.debug("Session updated session_name=%s, session_id=%s" % [ret.session_name, ret.session_id])
	return true


func get_active_session(p_session_name: String) -> EOSGActiveSession:
	_log.debug("Getting active session... session_name=%s" % p_session_name)
	
	var opts = EOS.Sessions.CopyActiveSessionHandleOptions.new()
	opts.session_name = p_session_name
	var ret = EOS.Sessions.SessionsInterface.copy_active_session_handle(opts)
	if not EOS.is_success(ret):
		_log.error("Failed to get active session: %s" % EOS.result_str(ret))
		return null
	
	_log.debug("Got active session session_name=%s" % p_session_name)
	return ret.active_session


func join_async(session: EOSGSessionDetails, session_name: String, presence_enabled = false) -> bool:
	if not session:
		return false
	var info_ret: Dictionary = session.copy_info()
	if not info_ret.get("session_info"):
		_log.error("Failed to copy session info: result_code=%s" % EOS.result_str(info_ret.get("result_code", EOS.Result.InvalidParameters)))
		return false
	var session_id = info_ret.session_info.session_id
	_log.debug("Joining session... session_name=%s, session_id=%s" % [session_name, session_id])

	var opts = EOS.Sessions.JoinSessionOptions.new()
	opts.session_details = session
	opts.presence_enabled = presence_enabled
	opts.session_name = session_name
	var ret = await EOS.Sessions.SessionsInterface.join_session(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to join session session_id=%s: result_code=%s" % [session_id, EOS.result_str(ret)])
		return false

	_log.debug("Session joined: session_id=%s" % session_id)
	return true


func search_by_attribute_async(attributes):
	if typeof(attributes) == TYPE_DICTIONARY:
		attributes = [attributes]
	
	_log.debug("Searching for session by attributes: attributes=%s" % str(attributes))
	var opts = EOS.Sessions.CreateSessionSearchOptions.new()
	opts.max_search_results = max_search_results
	
	var search: EOSGSessionSearch = create_search(opts)
	if not search:
		return null
	
	for attr in attributes:
		var param_opts := EOS.Sessions.SessionSearchSetParameterOptions.new()
		param_opts.key = attr.key
		param_opts.value = attr.value
		param_opts.value_type = _attribute_type(attr.value)
		param_opts.comparison_op = attr.get("comparison", EOS.ComparisonOp.Equal)
		search.set_parameter(param_opts)

	return await search_async(search)


## (Advanced)
func create_search(opts: EOS.Sessions.CreateSessionSearchOptions) -> EOSGSessionSearch:
	_log.debug("Creating session search...")
	
	var create_ret = EOS.Sessions.SessionsInterface.create_session_search(opts)
	if not EOS.is_success(create_ret):
		_log.error("Failed to create session search: result_code=%s" % EOS.result_str(create_ret))
		return null
	
	return create_ret.session_search


## (Advanced)
func search_async(session_search: EOSGSessionSearch):
	_log.debug("Searching for sessions...")

	var find_opts := EOS.Sessions.SessionSearchFindOptions.new()
	find_opts.local_user_id = HAuth.product_user_id
	var search_ret: Dictionary = await session_search.find(find_opts).completed
	if not EOS.is_success(search_ret):
		_log.error("Failed to search for sessions: result_code=%s" % EOS.result_str(search_ret))
		return null
	
	var count = session_search.get_search_result_count()
	_log.debug("Found sessions: count=%s" % count)
	
	var sessions: Array = []
	for search_idx in count:
		var copy_opts := EOS.Sessions.SessionSearchCopySearchResultByIndexOptions.new()
		copy_opts.session_index = search_idx
		var copy_ret = session_search.copy_search_result_by_index(copy_opts)
		if not EOS.is_success(copy_ret):
			_log.error("Failed to copy session search result by index: result_code=%s" % EOS.result_str(copy_ret))
			continue
	
		var details = copy_ret.session_details
		sessions.append(details)
	
	return sessions

#endregion


#region Private methods

func _attribute_type(value: Variant) -> EOS.AttributeType:
	match typeof(value):
		TYPE_BOOL:
			return EOS.AttributeType.Boolean
		TYPE_INT:
			return EOS.AttributeType.Int64
		TYPE_FLOAT:
			return EOS.AttributeType.Double
	return EOS.AttributeType.String

#endregion
