## Matches EOS completion callbacks to the request that started them
class_name HRequest
extends RefCounted


## Gives [param opts] a unique [code]client_data[/code] unless it already has one, and returns [param opts].[br]
## Start the request with the returned options, then call [method wait_async] with the same options.
static func tag(opts):
	if opts.client_data == null:
		opts.client_data = RefCounted.new()
	return opts


## Waits until [param callback] delivers the final result of the request started with [param opts], and returns it.[br]
## Results of other requests are skipped. Results of this request that are not final (see [method EOS.is_operation_complete])
## are passed to [param on_pending] when it is valid, and the wait continues.
static func wait_async(callback: Signal, opts, on_pending := Callable()) -> Dictionary:
	var ret: Dictionary = await callback
	while not (is_same(ret.client_data, opts.client_data) and EOS.is_operation_complete(ret)):
		if on_pending.is_valid() and is_same(ret.client_data, opts.client_data):
			on_pending.call(ret)
		ret = await callback
	return ret
