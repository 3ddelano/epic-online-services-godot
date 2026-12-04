## Autoload for the P2P interface settings: NAT type, relay control, port range and packet queue size.
extends Node


#region Public vars

## Read-only. Result of the last call on HP2P that talked to EOS: [code]EOS.Result.Success[/code] when it worked
var last_result: EOS.Result = EOS.Result.Success


#endregion


#region Private vars 

var _log := HLog.logger("HP2P")

#endregion


#region Public methods


## Returns the current user's NAT type, or [constant EOS.P2P.NATType.Unknown] on failure
func get_nat_type_async() -> EOS.P2P.NATType:
	if not HUtil._check_ready(self, "HP2P.get_nat_type_async", HUtil._NEEDS_PLATFORM):
		return EOS.P2P.NATType.Unknown
	_log.debug("Getting nat type...")
	var opts := EOS.P2P.QueryNATTypeOptions.new()
	var ret: Dictionary = await EOS.P2P.P2PInterface.query_nat_type(opts).completed
	if not EOS.is_success(ret):
		_log.error("Failed to get nat type: %s" % EOS.result_str(ret))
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
		_log.error("Failed to get relay control: %s" % EOS.result_str(ret))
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
		_log.error("Failed to get port range: %s" % EOS.result_str(ret))
		HUtil._report_result(self, "HP2P.get_port_range", ret.result_code)
		return null

	var port_range := HP2PPortRange.new()
	port_range.port = ret.port
	port_range.max_additional_ports_to_try = ret.num_additional_ports_to_try
	HUtil._report_result(self, "HP2P.get_port_range", EOS.Result.Success)
	return port_range


## Set configuration options related to network ports. Returns true if it worked
func set_port_range(port: int, max_additional_ports_to_try: int) -> bool:
	if not HUtil._check_ready(self, "HP2P.set_port_range", HUtil._NEEDS_PLATFORM):
		return false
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
		_log.error("Failed to get packet queue info: %s" % EOS.result_str(ret))
		HUtil._report_result(self, "HP2P.get_packet_queue_info", ret.result_code if not EOS.is_success(ret) else EOS.Result.UnexpectedError)
		return null

	HUtil._report_result(self, "HP2P.get_packet_queue_info", EOS.Result.Success)
	return HP2PPacketQueueInfo.from_packet_queue_info(ret.packet_queue_info)


## Sets the maximum packet queue sizes that packets waiting to be sent or received can use. Returns true if it worked
func set_packet_queue_size(incoming_packet_queue_max_size_bytes: int, outgoing_packet_queue_max_size_bytes: int) -> bool:
	if not HUtil._check_ready(self, "HP2P.set_packet_queue_size", HUtil._NEEDS_PLATFORM):
		return false
	var opts := EOS.P2P.SetPacketQueueSizeOptions.new()
	opts.incoming_packet_queue_max_size_bytes = incoming_packet_queue_max_size_bytes
	opts.outgoing_packet_queue_max_size_bytes = outgoing_packet_queue_max_size_bytes
	return HUtil._report_result(self, "HP2P.set_packet_queue_size", EOS.P2P.P2PInterface.set_packet_queue_size(opts))

#endregion
