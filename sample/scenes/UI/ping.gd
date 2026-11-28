extends Label

const SAMPLE_COUNT = 5


var _samples := {}


#region built-in methods

func _ready() -> void:
	hide()
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.server_disconnected.connect(_reset)

#endregion


#region private methods

func _on_timer_timeout() -> void:
	var peer := multiplayer.multiplayer_peer
	if peer == null or peer is OfflineMultiplayerPeer or \
	peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		_reset()
		return

	var now := Time.get_ticks_msec()
	if multiplayer.is_server():
		for peer_id in multiplayer.get_peers():
			_ping.rpc_id(peer_id, now)
	else:
		_ping.rpc_id(1, now)


## Each ping carries its send time, so lost or late packets don't skew the RTT
@rpc("any_peer", "call_remote", "unreliable")
func _ping(sent_at_msec: int) -> void:
	_pong.rpc_id(multiplayer.get_remote_sender_id(), sent_at_msec)


@rpc("any_peer", "call_remote", "unreliable")
func _pong(sent_at_msec: int) -> void:
	var peer_id := multiplayer.get_remote_sender_id()
	# Only accept pongs from the peers we ping
	if not multiplayer.is_server() and peer_id != 1:
		return

	var peer_samples: Array = _samples.get_or_add(peer_id, [])
	peer_samples.append(Time.get_ticks_msec() - sent_at_msec)
	if peer_samples.size() > SAMPLE_COUNT:
		peer_samples.pop_front()

	_update_text()


func _update_text() -> void:
	var worst_avg := -1.0
	for peer_samples: Array in _samples.values():
		var avg: float = peer_samples.reduce(func(acc, rtt): return acc + rtt, 0.0) / peer_samples.size()
		worst_avg = maxf(worst_avg, avg)

	if worst_avg < 0:
		hide()
		return

	text = "Ping: %d ms" % ceili(worst_avg)
	show()


func _on_peer_disconnected(peer_id: int) -> void:
	_samples.erase(peer_id)
	_update_text()


func _reset() -> void:
	if _samples.is_empty() and not visible:
		return
	_samples.clear()
	hide()

#endregion
