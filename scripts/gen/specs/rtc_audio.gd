class AddNotifyAudioBeforeRenderOptions extends BaseClass:
	func _init():
		super._init("AddNotifyAudioBeforeRenderOptions")

	var local_user_id = EOSGRuntime.local_product_user_id
	var room_name: String
	var unmixed_audio: bool

class AddNotifyAudioBeforeSendOptions extends BaseClass:
	func _init():
		super._init("AddNotifyAudioBeforeSendOptions")

	var local_user_id = EOSGRuntime.local_product_user_id
	var room_name: String

class SendAudioOptions extends BaseClass:
	func _init():
		super._init("SendAudioOptions")

	var local_user_id: String = EOSGRuntime.local_product_user_id
	var room_name: String
	var frames: PackedInt32Array ## Interleaved signed 16-bit samples, [member channels] values per frame
	var sample_rate = 48000
	var channels = 1

class QueryInputDevicesInformationOptions extends BaseClass:
	func _init():
		super._init("QueryInputDevicesInformationOptions")


class QueryOutputDevicesInformationOptions extends BaseClass:
	func _init():
		super._init("QueryOutputDevicesInformationOptions")


class RTCAudioInterface:
	static func add_notify_audio_before_render(options: AddNotifyAudioBeforeRenderOptions) -> int:
		return IEOS.rtc_audio_interface_add_notify_audio_before_render(options)

	static func add_notify_audio_before_send(options: AddNotifyAudioBeforeSendOptions) -> int:
		return IEOS.rtc_audio_interface_add_notify_audio_before_send(options)

	static func send_audio(options: SendAudioOptions) -> int:
		return IEOS.rtc_audio_interface_send_audio(options)

	## Returns an [EOSGRequest] whose result lists the devices in [code]input_devices[/code], an Array of Dictionaries with [code]default_device[/code], [code]device_id[/code] and [code]device_name[/code].
	## The SDK keeps the list only while its callback runs, so [method get_input_devices_count] and [method copy_input_device_information_by_index] return nothing once the request completes.
	static func query_input_devices_information(options: QueryInputDevicesInformationOptions = QueryInputDevicesInformationOptions.new()) -> EOSGRequest:
		return IEOS.rtc_audio_interface_query_input_devices_information(options)

	## Returns an [EOSGRequest] whose result lists the devices in [code]output_devices[/code], an Array of Dictionaries with [code]default_device[/code], [code]device_id[/code] and [code]device_name[/code].
	## The SDK keeps the list only while its callback runs, so [method get_output_devices_count] and [method copy_output_device_information_by_index] return nothing once the request completes.
	static func query_output_devices_information(options: QueryOutputDevicesInformationOptions = QueryOutputDevicesInformationOptions.new()) -> EOSGRequest:
		return IEOS.rtc_audio_interface_query_output_devices_information(options)
