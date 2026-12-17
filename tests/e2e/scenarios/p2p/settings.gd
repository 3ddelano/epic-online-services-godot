extends "../../scenario.gd"

const TITLE := "A player reads its NAT type and changes the relay control, the port range and the packet queue sizes"
const PLAYERS := {"player": "device"}
const COVERS := ["HP2P.get_nat_type_async", "HP2P.get_relay_control", "HP2P.set_relay_control", "HP2P.get_port_range", "HP2P.set_port_range", "HP2P.get_packet_queue_info", "HP2P.set_packet_queue_size", "HP2PPacketQueueInfo.from_packet_queue_info"]


func player() -> void:
	when("the player asks for its NAT type")
	var nat_type: EOS.P2P.NATType = await HP2P.get_nat_type_async()
	then_done("get_nat_type_async reports no failure", HP2P.last_result == EOS.Result.Success, HP2P)
	then("the type is Open, Moderate or Strict", nat_type in [EOS.P2P.NATType.Open, EOS.P2P.NATType.Moderate, EOS.P2P.NATType.Strict], str(EOS.P2P.NATType.find_key(nat_type)))

	when("the player reads the relay control")
	var relays: EOS.P2P.RelayControl = HP2P.get_relay_control()
	then_done("get_relay_control reports no failure", HP2P.last_result == EOS.Result.Success, HP2P)
	then_equal("the default allows relays", relays, EOS.P2P.RelayControl.AllowRelays)

	when("the player turns relays off and forces them")
	for wanted: EOS.P2P.RelayControl in [EOS.P2P.RelayControl.NoRelays, EOS.P2P.RelayControl.ForceRelays, EOS.P2P.RelayControl.AllowRelays]:
		var set_ok: bool = HP2P.set_relay_control(wanted)
		then("set_relay_control(%s) returns true and get_relay_control returns it" % EOS.P2P.RelayControl.find_key(wanted), set_ok and HP2P.get_relay_control() == wanted, result_of(HP2P))

	when("the player reads the port range")
	var before: HP2PPortRange = HP2P.get_port_range()
	if not then_done("get_port_range returns the range", before != null, HP2P):
		return
	then("the port and the number of extra ports are in range", before.port >= 0 and before.port <= 65535 and before.max_additional_ports_to_try >= 0, "%d +%d" % [before.port, before.max_additional_ports_to_try])

	when("the player sets the port range to 7790 with 10 extra ports")
	then_done("set_port_range returns true", HP2P.set_port_range(7790, 10), HP2P)
	var changed: HP2PPortRange = HP2P.get_port_range()
	then("get_port_range returns the new range", changed != null and changed.port == 7790 and changed.max_additional_ports_to_try == 10)
	then_done("port 0, which lets the system pick, is taken without extra ports", HP2P.set_port_range(0, 0), HP2P)

	when("the player sets port ranges that cannot be")
	then_failed("a port above 65535 fails with InvalidParameters", not HP2P.set_port_range(65536, 0), HP2P, "HP2P.set_port_range", EOS.Result.InvalidParameters)
	then_failed("a negative port fails with InvalidParameters", not HP2P.set_port_range(-1, 0), HP2P, "HP2P.set_port_range", EOS.Result.InvalidParameters)
	then_failed("a range that ends above 65535 fails with InvalidParameters", not HP2P.set_port_range(65530, 10), HP2P, "HP2P.set_port_range", EOS.Result.InvalidParameters)
	then_failed("port 0 with extra ports fails with InvalidParameters", not HP2P.set_port_range(0, 5), HP2P, "HP2P.set_port_range", EOS.Result.InvalidParameters)
	var kept: HP2PPortRange = HP2P.get_port_range()
	then("the range is what the last good call set", kept != null and kept.port == 0 and kept.max_additional_ports_to_try == 0)
	then_done("the player restores the first range", HP2P.set_port_range(before.port, before.max_additional_ports_to_try), HP2P)

	when("the player reads the packet queues")
	var queues: HP2PPacketQueueInfo = HP2P.get_packet_queue_info()
	if not then_done("get_packet_queue_info returns them", queues != null, HP2P):
		return
	then("both queues are empty and have a size limit", queues.incoming_packet_queue_current_packet_count == 0 and queues.outgoing_packet_queue_current_size_bytes == 0 and queues.incoming_packet_queue_max_size_bytes > 0 and queues.outgoing_packet_queue_max_size_bytes > 0)

	when("the player sets the queue sizes to 1 MiB and 2 MiB")
	then_done("set_packet_queue_size returns true", HP2P.set_packet_queue_size(1048576, 2097152), HP2P)
	var resized: HP2PPacketQueueInfo = HP2P.get_packet_queue_info()
	then("get_packet_queue_info returns the new limits", resized != null and resized.incoming_packet_queue_max_size_bytes == 1048576 and resized.outgoing_packet_queue_max_size_bytes == 2097152)
	then_failed("a negative size fails with InvalidParameters", not HP2P.set_packet_queue_size(-1, 0), HP2P, "HP2P.set_packet_queue_size", EOS.Result.InvalidParameters)
	then_done("the player restores the first sizes", HP2P.set_packet_queue_size(queues.incoming_packet_queue_max_size_bytes, queues.outgoing_packet_queue_max_size_bytes), HP2P)

	when("a game builds the queue info from a low-level Dictionary")
	var built: HP2PPacketQueueInfo = HP2PPacketQueueInfo.from_packet_queue_info(EOS.P2P.P2PInterface.get_packet_queue_info().packet_queue_info)
	then("from_packet_queue_info fills the same limits", built != null and built.incoming_packet_queue_max_size_bytes == queues.incoming_packet_queue_max_size_bytes and built.outgoing_packet_queue_max_size_bytes == queues.outgoing_packet_queue_max_size_bytes)
