## Autoload for the P2P interface settings: NAT type, relay control, port range and packet queue size.
extends Node


#region Public vars

## Read-only. Result of the last call on HP2P that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success


#endregion


#region Private vars 

const _MAX_PORT := 65535

var _log := HLog.logger("HP2P")

#endregion


#region Public methods


## Returns the current user's [enum EOS.P2P.NATType], or its [code]Unknown[/code] value on failure
func get_nat_type_async() -> EOS.P2P.NATType:
	if not HUtil._check_ready(self, "HP2P.get_nat_type_async", HUtil._NEEDS_PLATFORM):
		return EOS.P2P.NATType.Unknown
	_log.debug("Getting nat type...")
	var opts := EOS.P2P.QueryNATTypeOptions.new()
	var ret: Dictionary = await EOS.P2P.P2PInterface.query_nat_type(opts).completed
	if not EOS.is_success(ret):
		HUtil._report_result(self, "HP2P.get_nat_type_async", ret.result_code)
		return EOS.P2P.NATType.Unknown

	_log.debug("Got nat type: %s" % ret.nat_type)
	HUtil._report_result(self, "HP2P.get_nat_type_async", EOS.Result.Success)
	return ret.nat_type


## Get the current relay control setting
func get_relay_control() -> EOS.P2P.RelayControl:
	if not HUtil._check_ready(self, "HP2P.get_relay_control", HUtil._NEEDS_PLATFORM):
		return EOS.P2P.RelayControl.NoRelays
	var ret: Dictionary = EOS.P2P.P2PInterface.get_relay_control()
	if not EOS.is_success(ret):
		HUtil._report_result(self, "HP2P.get_relay_control", ret.result_code)
		return EOS.P2P.RelayControl.NoRelays

	HUtil._report_result(self, "HP2P.get_relay_control", EOS.Result.Success)
	return ret.relay_control


## Set how relay servers are to be used. Returns true if it worked
func set_relay_control(relay_control: EOS.P2P.RelayControl) -> bool:
	if not HUtil._check_ready(self, "HP2P.set_relay_control", HUtil._NEEDS_PLATFORM):
		return false
	var opts := EOS.P2P.SetRelayControlOptions.new()
	opts.relay_control = relay_control
	return HUtil._report_result(self, "HP2P.set_relay_control", EOS.P2P.P2PInterface.set_relay_control(opts))


## Returns the port P2P tries first and how many ports above it it tries when that port is unavailable, as an [HP2PPortRange], or [code]null[/code] on failure
func get_port_range() -> HP2PPortRange:
	if not HUtil._check_ready(self, "HP2P.get_port_range", HUtil._NEEDS_PLATFORM):
		return null
	var ret: Dictionary = EOS.P2P.P2PInterface.get_port_range()
	if not EOS.is_success(ret):
		HUtil._report_result(self, "HP2P.get_port_range", ret.result_code)
		return null

	var port_range := HP2PPortRange.new()
	port_range.port = ret.port
	port_range.max_additional_ports_to_try = ret.num_additional_ports_to_try
	HUtil._report_result(self, "HP2P.get_port_range", EOS.Result.Success)
	return port_range


## Set the UDP port P2P tries first, [param port], and how many ports above it it tries when that port is in use, [param max_additional_ports_to_try]. Returns true if it worked.[br]
## [param port] is [code]0[/code] to [code]65535[/code], where [code]0[/code] lets the operating system pick a port and then [param max_additional_ports_to_try] must be [code]0[/code] too. The last port tried, [code]port + max_additional_ports_to_try[/code], must not be above [code]65535[/code]. Other values fail with [code]EOS.Result.InvalidParameters[/code]
func set_port_range(port: int, max_additional_ports_to_try: int) -> bool:
	if not HUtil._check_ready(self, "HP2P.set_port_range", HUtil._NEEDS_PLATFORM):
		return false
	var problem := ""
	if port < 0 or port > _MAX_PORT:
		problem = "port must be 0 to %d, got %d" % [_MAX_PORT, port]
	elif max_additional_ports_to_try < 0 or port + max_additional_ports_to_try > _MAX_PORT:
		problem = "max_additional_ports_to_try must be 0 to %d for port %d, got %d" % [_MAX_PORT - port, port, max_additional_ports_to_try]
	elif port == 0 and max_additional_ports_to_try != 0:
		problem = "max_additional_ports_to_try must be 0 when port is 0, got %d" % max_additional_ports_to_try
	if not problem.is_empty():
		_log.error("HP2P.set_port_range failed: %s" % problem)
		return HUtil._report_result(self, "HP2P.set_port_range", EOS.Result.InvalidParameters, false)
	var opts := EOS.P2P.SetPortRangeOptions.new()
	opts.port = port
	opts.max_additional_ports_to_try = max_additional_ports_to_try
	return HUtil._report_result(self, "HP2P.set_port_range", EOS.P2P.P2PInterface.set_port_range(opts))


## Returns the current sizes of the incoming and outgoing packet queues as an [HP2PPacketQueueInfo], or [code]null[/code] on failure
func get_packet_queue_info() -> HP2PPacketQueueInfo:
	if not HUtil._check_ready(self, "HP2P.get_packet_queue_info", HUtil._NEEDS_PLATFORM):
		return null
	var ret: Dictionary = EOS.P2P.P2PInterface.get_packet_queue_info()
	if not EOS.is_success(ret) or ret.packet_queue_info == null:
		HUtil._report_result(self, "HP2P.get_packet_queue_info", ret.result_code if not EOS.is_success(ret) else EOS.Result.UnexpectedError)
		return null

	HUtil._report_result(self, "HP2P.get_packet_queue_info", EOS.Result.Success)
	return HP2PPacketQueueInfo.from_packet_queue_info(ret.packet_queue_info)


## Sets the maximum packet queue sizes that packets waiting to be sent or received can use. Returns true if it worked.[br]
## A size of [code]0[/code] lets that queue grow without a limit. A negative size fails with [code]EOS.Result.InvalidParameters[/code]
func set_packet_queue_size(incoming_packet_queue_max_size_bytes: int, outgoing_packet_queue_max_size_bytes: int) -> bool:
	if not HUtil._check_ready(self, "HP2P.set_packet_queue_size", HUtil._NEEDS_PLATFORM):
		return false
	if incoming_packet_queue_max_size_bytes < 0 or outgoing_packet_queue_max_size_bytes < 0:
		_log.error("HP2P.set_packet_queue_size failed: the sizes must not be negative, got %d and %d" % [incoming_packet_queue_max_size_bytes, outgoing_packet_queue_max_size_bytes])
		return HUtil._report_result(self, "HP2P.set_packet_queue_size", EOS.Result.InvalidParameters, false)
	var opts := EOS.P2P.SetPacketQueueSizeOptions.new()
	opts.incoming_packet_queue_max_size_bytes = incoming_packet_queue_max_size_bytes
	opts.outgoing_packet_queue_max_size_bytes = outgoing_packet_queue_max_size_bytes
	return HUtil._report_result(self, "HP2P.set_packet_queue_size", EOS.P2P.P2PInterface.set_packet_queue_size(opts))

#endregion
