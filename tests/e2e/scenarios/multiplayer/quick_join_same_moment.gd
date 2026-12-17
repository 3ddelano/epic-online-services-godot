extends "../../scenario.gd"

const TITLE := "Two players who quick join on EOS at the same moment end up in one game"
const PLAYERS := {"first": "device", "second": "device"}
const COVERS := ["HMultiplayer.quick_join_async", "HMultiplayer.is_host", "HMultiplayer.get_peer_ids", "HMultiplayer.leave_async"]
const TIMEOUT := 180


func first() -> void:
	await _play("second")


func second() -> void:
	await _play("first")


func _play(other: String) -> void:
	HMultiplayer.transport = HMultiplayer.Transport.EOS
	var events := {"hosted": 0, "joined": 0, "join_failed": 0}
	HMultiplayer.hosted.connect(func() -> void: events.hosted += 1)
	HMultiplayer.joined.connect(func() -> void: events.joined += 1)
	HMultiplayer.join_failed.connect(func() -> void: events.join_failed += 1)
	publish(role + "_ready", HAuth.product_user_id)
	var other_id: String = await receive_text(other + "_ready")
	if other_id == "":
		return
	if role == "first":
		publish("start_at", Time.get_unix_time_from_system() + 2.0)
	var start_at: Variant = await receive("start_at")
	if start_at == null:
		return
	await wait_until(func() -> bool: return Time.get_unix_time_from_system() >= float(start_at), 30.0, 0.01)

	when("%s quick joins an empty bucket at the same moment as %s" % [role, other])
	if not then_done("quick_join_async returns true", await HMultiplayer.quick_join_async({max_players = 2, bucket_id = tag}), HMultiplayer):
		return
	cleanup("%s leaves the game" % role, _leave)
	then("exactly one of hosted and joined was emitted, and join_failed not", events.hosted + events.joined == 1 and events.join_failed == 0, str(events))
	publish(role + "_hosts", HMultiplayer.is_host())
	await then_eventually("%s has %s as its only peer" % [role, other], func() -> bool: return HMultiplayer.get_peer_ids().size() == 1 and HMultiplayer.get_peer_user_id(HMultiplayer.get_peer_ids()[0]) == other_id, 60.0)
	var other_hosts: Variant = await receive(other + "_hosts", 90.0)
	if other_hosts == null:
		return
	then("one of the two hosts the game", HMultiplayer.is_host() != bool(other_hosts))
	then_no_failures("no call reported a failure")
	publish(role + "_done")
	await receive(other + "_done")


func _leave() -> bool:
	if not HMultiplayer.is_active():
		return true
	return await HMultiplayer.leave_async()
