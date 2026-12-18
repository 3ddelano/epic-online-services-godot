## Autoload that hosts, joins and leaves multiplayer games with the same calls over Godot's ENet or over EOS P2P (an EOS lobby and [EOSGMultiplayerPeer]), picked by the [code]eosg/multiplayer/transport[/code] Project Setting.
extends Node

#region Signals

## Emitted when [method host_async] or [method quick_join_async] started hosting a game.
signal hosted

## Emitted when [method join_async] or [method quick_join_async] connected to a host.
signal joined

## Emitted when [method join_async] or [method quick_join_async] returns [code]false[/code]: it could not connect to a host or host a game, was called while a game runs, or was cancelled by [method leave_async]. [member last_result] tells why.
signal join_failed

## Emitted when another player is connected and has introduced itself, so [method get_peer_display_name] and [method get_peer_user_id] already work for [param peer_id].
signal peer_joined(peer_id: int)

## Emitted when a player that emitted [signal peer_joined] disconnects, and for every remaining player when the game ends. [method get_peer_display_name] and [method get_peer_user_id] still work for [param peer_id] while it is emitted.
signal peer_left(peer_id: int)

## Emitted once when a game that emitted [signal hosted] or [signal joined] ends, with the [enum EndReason], right after the connection closes and before the lobby is left.
signal ended(reason: EndReason)

signal _connection_settled(success: bool)
signal _start_finished

#endregion


#region Enums

## The network a game runs on.
enum Transport {
	## Godot's [ENetMultiplayerPeer] over an address and port. Needs no EOS platform or login, for local testing.
	ENET,
	## [EOSGMultiplayerPeer] over EOS P2P, with players gathered in an EOS lobby. Needs a logged in user.
	EOS,
}

## Why a game ended. See [signal ended].
enum EndReason {
	## The local player called [method leave_async], or logged out with [method HAuth.logout_async] on EOS.
	LEFT,
	## The host left the game, closed its lobby, or the connection to it was lost.
	HOST_LEFT,
	## EOS only: the host kicked the local player from the lobby.
	KICKED,
	## EOS only: the local player lost its connection to the lobby, or the SDK logged them out.
	DISCONNECTED,
}

#endregion


#region Constants

## Project Setting that picks the default [member transport]: [code]0[/code] for ENet, [code]1[/code] for EOS.
const SETTING_TRANSPORT: String = "eosg/multiplayer/transport"
## Project Setting with the default ENet port.
const SETTING_ENET_PORT: String = "eosg/multiplayer/enet_port"
## Project Setting with the default EOS P2P socket name.
const SETTING_EOS_SOCKET_NAME: String = "eosg/multiplayer/eos_socket_name"
## Command line flag that overrides the transport Project Setting, as [code]--eosg-transport=enet[/code] or [code]--eosg-transport=eos[/code].
const TRANSPORT_FLAG: String = "--eosg-transport="

## Default ENet port.
const DEFAULT_ENET_PORT: int = 7777
## Default EOS P2P socket name.
const DEFAULT_EOS_SOCKET_NAME: String = "EOSGGame"
## Default EOS lobby bucket id.
const DEFAULT_BUCKET: String = "eosg:game"
## Default maximum number of players, the host included.
const DEFAULT_MAX_PLAYERS: int = 4

const _MAX_NAME_LENGTH: int = 64
const _SETTING_KEYS: Array[String] = ["max_players", "port", "bucket_id", "bucket", "attributes"]
const _QUIT_LEAVE_TIMEOUT: float = 2.0
const _RECHECK_INTERVAL: float = 1.0
const _RECHECK_JOIN_TIMEOUT: float = 5.0
const _HOST_WAIT_INTERVAL: float = 1.0

#endregion


#region Public vars

## The network [method host_async], [method join_async] and [method quick_join_async] use. Defaults to the [code]eosg/multiplayer/transport[/code] Project Setting, overridden by the [code]--eosg-transport=enet|eos[/code] command line flag. Change it only while no game is running.
var transport: Transport = Transport.ENET

## The ENet port, from the [code]eosg/multiplayer/enet_port[/code] Project Setting.
var enet_port: int = DEFAULT_ENET_PORT

## The EOS P2P socket name, from the [code]eosg/multiplayer/eos_socket_name[/code] Project Setting. Every player must use the same one.
var eos_socket_name: String = DEFAULT_EOS_SOCKET_NAME

## Seconds [method join_async] waits for the host to answer before it fails with [constant EOS.TimedOut]. On EOS it first waits at most as long for a host that lost its connection to its lobby (for example while its app was in the background) to reconnect, and fails with [constant EOS.NoConnection] when it is not back in time.
var join_timeout: float = 10.0

## EOS only: the most lobbies [method quick_join_async] tries to join before it hosts, so lobbies left behind by a host that crashed or lost its connection don't block it.
var quick_join_max_attempts: int = 3

## EOS only: seconds [method quick_join_async] spends searching and trying lobbies before it hosts. Each try waits at most [member join_timeout] seconds, and less when this time is almost up.
var quick_join_timeout: float = 15.0

## EOS only: the most seconds [method quick_join_async] keeps searching after it hosted, to find a player who hosted at the same moment. Of two such players, the one whose product user id sorts higher leaves its lobby and joins the other's. It stops early when another player joins, or one search after its own lobby shows up in the results. [code]0[/code] turns this off, so [method quick_join_async] returns right after hosting.
var quick_join_recheck_time: float = 10.0

## The local player's name shown to other players by [method get_peer_display_name]. When empty, it is [member HAuth.display_name] on EOS and [code]Player <peer id>[/code] otherwise.
var display_name: String = ""

## Read-only. The EOS lobby of the current game, or [code]null[/code] on ENet or when no game is running.
var lobby: HLobby

## Read-only. The result of the last public call, [constant EOS.Success] when it worked. Failures are also reported through [signal HPlatform.operation_failed]. On ENet, [constant EOS.NoConnection] means the port was busy or the host could not be reached. On EOS, [constant EOS.NoConnection] from [method join_async] means the host lost its connection to its lobby and was not back within [member join_timeout] seconds, so joining again a bit later can work, and [constant EOS.InvalidUser] means no user is logged in.
var last_result: EOS.Result = EOS.Result.Success

#endregion


#region Private vars

var _log: HLog.HEOSLogger = HLog.logger("HMultiplayer")

var _api: MultiplayerAPI
var _peer: MultiplayerPeer
var _peers: Dictionary = {}
var _lobby_id: String = ""
var _hosting: bool = false
var _local_id: int = 0
var _connecting: bool = false
var _starting: bool = false
var _cancelled: bool = false
var _cancel_requested: bool = false
var _searching: bool = false
var _ending: bool = false

#endregion


#region Built-in methods

func _ready() -> void:
	enet_port = int(ProjectSettings.get_setting(SETTING_ENET_PORT, DEFAULT_ENET_PORT))
	eos_socket_name = str(ProjectSettings.get_setting(SETTING_EOS_SOCKET_NAME, DEFAULT_EOS_SOCKET_NAME))
	transport = _transport_from_settings()
	HUtil._autoload(^"/root/HAuth").logged_out.connect(_on_logged_out)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and (is_active() or _starting) and get_tree().auto_accept_quit:
		_leave_before_quit()

#endregion


#region Public methods

## Host a game. On ENet it listens on [member enet_port]. On EOS it creates a public lobby and listens for P2P connections from its members.[br]
## [param settings] keys, all optional:[br]
## - [code]max_players[/code]: [int], the host included (default [constant DEFAULT_MAX_PLAYERS])[br]
## - [code]port[/code]: [int] from 1 to 65535, ENet only (default [member enet_port])[br]
## - [code]bucket_id[/code]: [String], EOS only, the lobby bucket id (default [constant DEFAULT_BUCKET]). [code]bucket[/code] is a deprecated name for it[br]
## - [code]attributes[/code]: [Dictionary] of lobby attributes, EOS only[br]
## These keys mean the same as in [method HLobbies.create_lobby_async]. No other key is taken: it fails with [code]EOS.Result.InvalidParameters[/code]. The other lobby options are fixed, since the game's lobby must be public and searchable ([code]PublicAdvertised[/code]), without presence and without host migration. A game that needs other lobby options (invites, presence, voice) uses [HLobbies] and [EOSGMultiplayerPeer] directly.[br]
## Returns [code]true[/code] and emits [signal hosted] when the game is hosted.
func host_async(settings: Dictionary = {}) -> bool:
	var operation: String = "HMultiplayer.host_async"
	await _wait_for_canceled_start()
	if not _check_settings(settings, operation) or not _can_start(operation):
		return false
	_starting = true
	var success: bool = await _host(settings, operation)
	_finish_start(success, false)
	return success


## Join a hosted game.[br]
## On ENet [param target] is a host name or IP address [String], optionally with a port from 1 to 65535 ([code]"192.168.1.5:7777"[/code], [code]"[::1]:7777"[/code]); empty or [code]null[/code] joins [code]127.0.0.1[/code] on [member enet_port]. Any other value fails with [constant EOS.InvalidParameters] before connecting, and a host name that doesn't resolve with [constant EOS.NoConnection].[br]
## On EOS [param target] is an [HLobby] (e.g. from [method HLobbies.search_by_bucket_id_async]) or a lobby id [String]. It joins the lobby and connects to its owner over P2P. When the owner has lost its connection to the lobby, for example while its app is in the background, it waits at most [member join_timeout] seconds for the owner to reconnect, and fails with [constant EOS.NoConnection] when it is not back in time.[br]
## Returns [code]true[/code] and emits [signal joined] when connected, otherwise emits [signal join_failed].
func join_async(target: Variant = null) -> bool:
	var operation: String = "HMultiplayer.join_async"
	await _wait_for_canceled_start()
	if not _can_start(operation):
		join_failed.emit()
		return false
	_starting = true
	var success: bool = await _join(target, operation)
	_finish_start(success, true)
	return success


## Join any game with free slots, or host one when there is none.[br]
## On ENet it hosts when the port is free and otherwise joins [code]127.0.0.1[/code], so two local instances find each other.[br]
## On EOS it searches the bucket for lobbies with free slots whose attributes equal [code]settings.attributes[/code], joins the first that works, and hosts when none does. It tries at most [member quick_join_max_attempts] lobbies within [member quick_join_timeout] seconds. After hosting it searches again for up to [member quick_join_recheck_time] seconds, so two players that call it at the same moment end up in one game: the one whose product user id sorts higher joins the other's lobby.[br]
## [param settings] takes the same keys as [method host_async], and no other. Lobbies it tried to join before hosting are not reported as failures. Returns [code]true[/code] and emits [signal hosted] or [signal joined] when hosting or connected, otherwise emits [signal join_failed].
func quick_join_async(settings: Dictionary = {}) -> bool:
	var operation: String = "HMultiplayer.quick_join_async"
	await _wait_for_canceled_start()
	if not _check_settings(settings, operation) or not _can_start(operation):
		join_failed.emit()
		return false
	_starting = true
	var success: bool = await _quick_join(settings, operation)
	_finish_start(success, true)
	return success


## Leave the game. Closes the connection and emits [signal ended] with [constant LEFT], then destroys the host's lobby or leaves a client's.[br]
## It is also called when the game window is closed ([constant Node.NOTIFICATION_WM_CLOSE_REQUEST]) while [member SceneTree.auto_accept_quit] is [code]true[/code]: the game then quits once the lobby call is done, or after two seconds. A game that quits another way should await it first.[br]
## Called while [method host_async], [method join_async] or [method quick_join_async] runs, it cancels that call, which returns [code]false[/code] with [constant EOS.Canceled] in [member last_result] (and emits [signal join_failed] for a join), and [signal ended] is not emitted. The game asked for it, so the cancel is logged at the info level and doesn't emit [signal HPlatform.operation_failed]. While the call searches for a lobby, [method leave_async] returns at once and the canceled call returns when the search is done; a new host or join call made before then waits for it.[br]
## On EOS, [method HAuth.logout_async] leaves the game the same way before it logs out, and when the SDK logs the user out the game ends with [constant DISCONNECTED]. Either way it can host or join again after the next login.[br]
## Returns [code]true[/code] when there was a game or call to stop and its lobby call (if any) worked.
func leave_async() -> bool:
	var operation: String = "HMultiplayer.leave_async"
	if _starting:
		await _cancel_start_async()
		if not is_active():
			return HUtil._report_result(self, operation, EOS.Result.Success)
	if not is_active() or _ending:
		return _fail(operation, EOS.Result.InvalidState)
	var was_host: bool = is_host()
	var left_lobby: HLobby = _stop(EndReason.LEFT)
	return HUtil._report_result(self, operation, await _close_lobby_async(left_lobby, was_host))


## Returns whether a game is hosted or joined.
func is_active() -> bool:
	return _peer != null


## Returns whether the local player hosts the current game.
func is_host() -> bool:
	return _peer != null and _hosting


## Returns the product user id of [param peer_id] on EOS, or an empty [String] on ENet or for an unknown peer.
func get_peer_user_id(peer_id: int) -> String:
	if transport != Transport.EOS or _peer == null:
		return ""
	if peer_id == _local_id:
		return HUtil._local_user_id()
	if _peer is EOSGMultiplayerPeer:
		var user_id: String = (_peer as EOSGMultiplayerPeer).get_peer_user_id(peer_id)
		if user_id != "":
			return user_id
	return _peers.get(peer_id, {}).get("user_id", "")


## Returns the display name of [param peer_id] on both transports, or an empty [String] for an unknown peer. It is the [member display_name] that player set, else its EOS display name (on EOS, from the lobby member when the player has not introduced itself yet).
func get_peer_display_name(peer_id: int) -> String:
	if _peer == null:
		return ""
	if peer_id == _local_id:
		return _local_display_name()
	var introduced: String = _peers.get(peer_id, {}).get("display_name", "")
	if introduced != "" or lobby == null:
		return introduced
	var member: HLobbyMember = lobby.get_member_by_product_user_id(get_peer_user_id(peer_id))
	return member.display_name if member else ""


## Returns the peer ids of the other players that emitted [signal peer_joined]. It is still empty when [method join_async] returns: the host's [signal peer_joined] follows a moment later.
func get_peer_ids() -> Array[int]:
	var ret: Array[int] = []
	for peer_id: int in _peers:
		if _peers[peer_id].joined:
			ret.append(peer_id)
	return ret

#endregion


#region Private methods

func _transport_from_settings() -> Transport:
	var ret: Transport = Transport.EOS if int(ProjectSettings.get_setting(SETTING_TRANSPORT, Transport.ENET)) == Transport.EOS else Transport.ENET
	for arg: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if not arg.begins_with(TRANSPORT_FLAG):
			continue
		var value: String = arg.trim_prefix(TRANSPORT_FLAG).to_lower()
		if value == "enet":
			ret = Transport.ENET
		elif value == "eos":
			ret = Transport.EOS
		else:
			_log.warn("Unknown %s value: %s (use enet or eos)" % [TRANSPORT_FLAG, value])
	return ret


func _check_settings(settings: Dictionary, operation: String) -> bool:
	for key: Variant in settings:
		if not str(key) in _SETTING_KEYS:
			_log.error("Unknown setting %s, expected one of %s. Use HLobbies and EOSGMultiplayerPeer for other lobby options" % [str(key), ", ".join(_SETTING_KEYS)])
			return _fail(operation, EOS.Result.InvalidParameters)
	if not settings.get("attributes", {}) is Dictionary:
		_log.error("The attributes setting must be a Dictionary")
		return _fail(operation, EOS.Result.InvalidParameters)
	if transport == Transport.ENET and not _is_valid_port(int(settings.get("port", enet_port))):
		_log.error("%s failed: the ENet port must be from 1 to 65535, got %s" % [operation, str(settings.get("port", enet_port))])
		return _fail(operation, EOS.Result.InvalidParameters, true, false)
	return true


func _bucket_id(settings: Dictionary) -> String:
	return str(settings.get("bucket_id", settings.get("bucket", DEFAULT_BUCKET)))


func _can_start(operation: String) -> bool:
	if is_active() or _starting:
		return _fail(operation, EOS.Result.AlreadyPending)
	return transport != Transport.EOS or HUtil._check_ready(self, operation)


func _finish_start(success: bool, is_join: bool) -> void:
	var start_result: EOS.Result = last_result
	_starting = false
	_cancelled = false
	_cancel_requested = false
	_searching = false
	if success and _hosting:
		hosted.emit()
	elif success:
		joined.emit()
	elif is_join:
		join_failed.emit()
	if success:
		_emit_held_peer_joined()
	_start_finished.emit()
	last_result = start_result


func _emit_held_peer_joined() -> void:
	for peer_id: int in _peers.keys():
		var info: Dictionary = _peers[peer_id]
		if info.has("display_name") and not info.joined:
			info.joined = true
			peer_joined.emit(peer_id)


func _host(settings: Dictionary, operation: String) -> bool:
	if transport == Transport.ENET:
		return _host_enet(settings, operation)
	return await _host_eos(settings, operation)


func _join(target: Variant, operation: String) -> bool:
	if transport == Transport.ENET:
		return await _join_enet(target, operation)
	return await _join_eos(target, operation, true, join_timeout)


func _quick_join(settings: Dictionary, operation: String) -> bool:
	if transport == Transport.ENET:
		var port: int = int(settings.get("port", enet_port))
		if _host_enet(settings, operation, false):
			return true
		return await _join("127.0.0.1:%d" % port, operation)

	var deadline: int = Time.get_ticks_msec() + int(quick_join_timeout * 1000.0)
	_searching = true
	var found: Dictionary = await _lobbies()._try_search_by_attribute_async(_search_filters(settings))
	_searching = false
	if found.result_code != EOS.Result.Success:
		return _fail(operation, found.result_code)
	var attempts: int = 0
	var known_lobby_ids: Array[String] = []
	for candidate: HLobby in found.lobbies:
		known_lobby_ids.append(candidate.lobby_id)
	for candidate: HLobby in found.lobbies:
		var seconds_left: float = _seconds_left(deadline)
		if _cancelled or attempts >= quick_join_max_attempts or seconds_left <= 0.0:
			break
		if candidate.open_slots <= 0 or not _has_host(candidate):
			continue
		attempts += 1
		if await _join_eos(candidate, operation, false, minf(join_timeout, seconds_left)):
			return true
	if _cancelled:
		return _fail(operation, EOS.Result.Canceled)
	if not await _host(settings, operation):
		return false
	return await _recheck_after_hosting(settings, operation, known_lobby_ids)


func _recheck_after_hosting(settings: Dictionary, operation: String, known_lobby_ids: Array[String]) -> bool:
	var deadline: int = Time.get_ticks_msec() + int(quick_join_recheck_time * 1000.0)
	var seen_own_lobby: bool = false
	while Time.get_ticks_msec() < deadline:
		await get_tree().create_timer(_RECHECK_INTERVAL).timeout
		if _cancelled or not is_host():
			break
		if _has_other_players():
			return true
		var found: Dictionary = await _lobbies()._try_search_by_attribute_async(_search_filters(settings))
		if _cancelled or not is_host():
			break
		if _has_other_players():
			return true
		if found.result_code != EOS.Result.Success:
			continue
		var winner: HLobby = _tie_break_winner(found.lobbies, known_lobby_ids)
		if winner == null:
			if seen_own_lobby:
				break
			seen_own_lobby = _has_lobby(found.lobbies, _lobby_id)
			continue
		_log.debug("Another player hosted at the same time, joining lobby %s" % winner.lobby_id)
		await _abandon_start()
		if await _join_eos(winner, operation, false, minf(join_timeout, _RECHECK_JOIN_TIMEOUT)):
			return true
		if _cancelled:
			return _fail(operation, EOS.Result.Canceled)
		return await _host(settings, operation)
	if is_host() and not _cancelled:
		return true
	await _abandon_start()
	return _fail(operation, EOS.Result.Canceled if _cancelled else EOS.Result.NoConnection)


func _has_lobby(lobbies: Array, lobby_id: String) -> bool:
	for candidate: HLobby in lobbies:
		if candidate.lobby_id == lobby_id:
			return true
	return false


func _has_other_players() -> bool:
	return not _peers.is_empty() or (lobby != null and lobby.members.size() > 1)


func _tie_break_winner(lobbies: Array, known_lobby_ids: Array[String]) -> HLobby:
	var winner: HLobby = null
	for candidate: HLobby in lobbies:
		var owner_id: String = candidate.owner_product_user_id
		if candidate.lobby_id == _lobby_id or candidate.lobby_id in known_lobby_ids or candidate.open_slots <= 0 or owner_id == "" or owner_id >= HUtil._local_user_id():
			continue
		if winner == null or owner_id < winner.owner_product_user_id:
			winner = candidate
	return winner


func _cancel_start_async() -> void:
	_cancelled = true
	_cancel_requested = true
	_on_connection_failed()
	if _starting and not _searching:
		await _start_finished


func _wait_for_canceled_start() -> void:
	if _starting and _cancelled:
		await _start_finished


func _leave_all_async() -> void:
	if transport != Transport.EOS or not (is_active() or _starting):
		return
	_log.debug("Leaving the game before logging out")
	if _starting:
		await _cancel_start_async()
	if not is_active() or _ending:
		return
	var was_host: bool = is_host()
	await _close_lobby_async(_stop(EndReason.LEFT), was_host)


func _abandon_start() -> void:
	var was_host: bool = is_host()
	var own_lobby: HLobby = lobby
	_close_peer()
	lobby = null
	await _close_lobby_async(own_lobby, was_host)


func _host_enet(settings: Dictionary, operation: String, report: bool = true) -> bool:
	var port: int = int(settings.get("port", enet_port))
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_server(port, maxi(1, int(settings.get("max_players", DEFAULT_MAX_PLAYERS)) - 1)) if _is_port_free(port) else ERR_ALREADY_IN_USE
	if err != OK:
		_log_failure("Failed to host on ENet port %d: %s" % [port, error_string(err)], report)
		return _fail(operation, EOS.Result.NoConnection, report)
	_start_peer(peer, true)
	_log.debug("Hosting on ENet port %d" % port)
	return HUtil._report_result(self, operation, EOS.Result.Success)


func _join_enet(target: Variant, operation: String) -> bool:
	if target != null and not (target is String):
		_log.error("%s failed: the target must be an address String on ENet, got %s" % [operation, type_string(typeof(target))])
		return _fail(operation, EOS.Result.InvalidParameters, true, false)
	var text: String = str(target) if target != null else ""
	var host: String = "127.0.0.1"
	var port_text: String = str(enet_port)
	if text.begins_with("["):
		host = text.get_slice("]", 0).trim_prefix("[")
		port_text = text.get_slice("]", 1).trim_prefix(":") if text.get_slice("]", 1) != "" else port_text
	elif text.count(":") == 1:
		host = text.get_slice(":", 0)
		port_text = text.get_slice(":", 1)
	elif text != "":
		host = text
	var port: int = port_text.to_int() if port_text.is_valid_int() else 0
	if host == "" or not _is_valid_port(port) or (host.contains(":") and not host.is_valid_ip_address()):
		_log.error("%s failed: %s is not an address, use a host name or IP address with an optional port from 1 to 65535, like 192.168.1.5:7777" % [operation, text])
		return _fail(operation, EOS.Result.InvalidParameters, true, false)
	var address: String = host if host.is_valid_ip_address() else IP.resolve_hostname(host)
	if address == "":
		_log.error("%s failed: could not resolve the host name %s" % [operation, host])
		return _fail(operation, EOS.Result.NoConnection, true, false)
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var err: Error = peer.create_client(address, port)
	if err != OK:
		_log.error("Failed to join %s:%d over ENet: %s" % [address, port, error_string(err)])
		return _fail(operation, EOS.Result.NoConnection)
	_start_peer(peer, false)
	return await _await_connection(operation, EOS.Result.NoConnection, true, join_timeout)


func _is_valid_port(port: int) -> bool:
	return port >= 1 and port <= 65535


func _is_port_free(port: int) -> bool:
	var probe: PacketPeerUDP = PacketPeerUDP.new()
	var free: bool = probe.bind(port, "*") == OK
	probe.close()
	return free


func _host_eos(settings: Dictionary, operation: String) -> bool:
	var created: Dictionary = await _lobbies()._try_create_lobby_async({
		bucket_id = _bucket_id(settings),
		max_players = int(settings.get("max_players", DEFAULT_MAX_PLAYERS)),
		permission_level = EOS.Lobby.LobbyPermissionLevel.PublicAdvertised,
		presence_enabled = false,
		allow_host_migration = false,
		attributes = settings.get("attributes", {}),
	})
	if created.result_code != EOS.Result.Success:
		return _fail(operation, created.result_code)
	var new_lobby: HLobby = created.lobby
	if _cancelled:
		await new_lobby._destroy_async()
		return _fail(operation, EOS.Result.Canceled)

	var peer: EOSGMultiplayerPeer = EOSGMultiplayerPeer.new()
	var err: int = peer.create_server(eos_socket_name)
	if err != OK:
		_log.error("Failed to start the EOS P2P server: %s" % error_string(err))
		await new_lobby._destroy_async()
		return _fail(operation, EOS.Result.InvalidParameters)
	_use_lobby(new_lobby)
	_start_peer(peer, true)
	_log.debug("Hosting lobby %s" % new_lobby.lobby_id)
	return HUtil._report_result(self, operation, EOS.Result.Success)


func _join_eos(target: Variant, operation: String, report: bool, timeout: float) -> bool:
	var given: HLobby = target if target is HLobby else null
	var lobby_id: String = given.lobby_id if given else (str(target) if target is String else "")
	if lobby_id == "" or (given != null and given._lobby_details == null):
		_log_failure("%s failed: the target must be a lobby id or an HLobby from a search or an invite" % operation, report)
		return _fail(operation, EOS.Result.InvalidParameters, report, false)

	var deadline: int = Time.get_ticks_msec() + int(timeout * 1000.0)
	var joined_lobby: HLobby = null
	while true:
		var found: Dictionary = await _find_lobby_async(lobby_id, given)
		given = null
		if found.result_code == EOS.Result.Success and _cancelled:
			found.result_code = EOS.Result.Canceled
		if found.result_code != EOS.Result.Success:
			return _fail(operation, found.result_code, report)
		if _has_host(found.lobby):
			var joined: Dictionary = await _try_join_lobby_async(found.lobby)
			if joined.result_code != EOS.Result.Success:
				return _fail(operation, joined.result_code, report)
			joined_lobby = joined.lobby
		if joined_lobby != null:
			break
		var seconds_left: float = _seconds_left(deadline)
		if seconds_left <= 0.0:
			_log_failure("The host of lobby %s is not connected to it" % lobby_id, report)
			return _fail(operation, EOS.Result.NoConnection, report)
		_log.debug("Waiting for the host of lobby %s to reconnect to it" % lobby_id)
		await get_tree().create_timer(minf(_HOST_WAIT_INTERVAL, seconds_left)).timeout
		if _cancelled:
			return _fail(operation, EOS.Result.Canceled, report)

	_lobbies()._track(joined_lobby)
	var peer: EOSGMultiplayerPeer = EOSGMultiplayerPeer.new()
	var err: int = peer.create_client(eos_socket_name, joined_lobby.owner_product_user_id)
	if err != OK:
		_log_failure("Failed to start the EOS P2P client: %s" % error_string(err), report)
		await joined_lobby._leave_async()
		return _fail(operation, EOS.Result.InvalidParameters, report)
	_use_lobby(joined_lobby)
	_start_peer(peer, false)
	return await _await_connection(operation, EOS.Result.TimedOut, report, timeout)


func _find_lobby_async(lobby_id: String, given: HLobby) -> Dictionary:
	_searching = true
	var search: Dictionary = await _lobbies()._try_search_by_lobby_id_async(lobby_id)
	_searching = false
	if search.result_code == EOS.Result.Success and not search.lobbies.is_empty():
		return {result_code = EOS.Result.Success, lobby = search.lobbies[0]}
	if given != null:
		return {result_code = EOS.Result.Success, lobby = given}
	if search.result_code != EOS.Result.Success:
		return {result_code = search.result_code, lobby = null}
	return {result_code = EOS.Result.NotFound, lobby = null}


func _try_join_lobby_async(found: HLobby) -> Dictionary:
	var join_opts: EOS.Lobby.JoinLobbyOptions = EOS.Lobby.JoinLobbyOptions.new()
	join_opts.lobby_details = found._lobby_details
	join_opts.presence_enabled = false
	var ret: Dictionary = await EOS.Lobby.LobbyInterface.join_lobby(join_opts).completed
	_lobbies()._acknowledge_join(found.lobby_id, ret.result_code)
	if not EOS.is_success(ret):
		return {result_code = ret.result_code, lobby = null}
	var joined_lobby: HLobby = HLobby.new()
	var result: EOS.Result = joined_lobby._init_from_id(ret.lobby_id)
	if result == EOS.Result.Success and _cancelled:
		result = EOS.Result.Canceled
	if result == EOS.Result.Success and _has_host(joined_lobby):
		return {result_code = result, lobby = joined_lobby}
	if joined_lobby.lobby_id != "":
		await joined_lobby._leave_async()
	else:
		var leave_opts: EOS.Lobby.LeaveLobbyOptions = EOS.Lobby.LeaveLobbyOptions.new()
		leave_opts.lobby_id = ret.lobby_id
		await EOS.Lobby.LobbyInterface.leave_lobby(leave_opts).completed
	return {result_code = result, lobby = null}


func _lobbies() -> Node:
	return HUtil._autoload(^"/root/HLobbies")


func _has_host(p_lobby: HLobby) -> bool:
	return p_lobby.owner_product_user_id != "" and not p_lobby.is_owner()


func _seconds_left(deadline: int) -> float:
	return (deadline - Time.get_ticks_msec()) / 1000.0


func _search_filters(settings: Dictionary) -> Array:
	var filters: Array = [{key = EOS.Lobby.SEARCH_BUCKET_ID, value = _bucket_id(settings)}]
	var attributes: Dictionary = settings.get("attributes", {})
	for key: String in attributes:
		filters.append({key = key, value = attributes[key]})
	return filters


func _await_connection(operation: String, timeout_result: EOS.Result, report: bool, timeout: float) -> bool:
	_connecting = true
	var timer: SceneTreeTimer = get_tree().create_timer(timeout)
	timer.timeout.connect(_on_connect_timeout)
	var success: bool = await _connection_settled
	if timer.timeout.is_connected(_on_connect_timeout):
		timer.timeout.disconnect(_on_connect_timeout)
	if success:
		return HUtil._report_result(self, operation, EOS.Result.Success)
	if _peer != null:
		var failed_lobby: HLobby = lobby
		_close_peer()
		lobby = null
		if failed_lobby:
			await failed_lobby._leave_async()
	return _fail(operation, EOS.Result.Canceled if _cancelled else timeout_result, report)


func _start_peer(peer: MultiplayerPeer, hosting: bool) -> void:
	_peer = peer
	_hosting = hosting
	_peers.clear()
	_api = get_tree().get_multiplayer()
	_api.peer_connected.connect(_on_peer_connected)
	_api.peer_disconnected.connect(_on_peer_disconnected)
	_api.connected_to_server.connect(_on_connected_to_server)
	_api.connection_failed.connect(_on_connection_failed)
	_api.server_disconnected.connect(_on_server_disconnected)
	_api.multiplayer_peer = peer
	_local_id = peer.get_unique_id()


func _close_peer() -> void:
	for peer_id: int in get_peer_ids():
		peer_left.emit(peer_id)
	if _api:
		_api.peer_connected.disconnect(_on_peer_connected)
		_api.peer_disconnected.disconnect(_on_peer_disconnected)
		_api.connected_to_server.disconnect(_on_connected_to_server)
		_api.connection_failed.disconnect(_on_connection_failed)
		_api.server_disconnected.disconnect(_on_server_disconnected)
		if _api.multiplayer_peer == _peer:
			_api.multiplayer_peer = null
	if _peer:
		_peer.close()
	if IEOS.lobby_interface_lobby_member_status_received.is_connected(_on_lobby_member_status_received):
		IEOS.lobby_interface_lobby_member_status_received.disconnect(_on_lobby_member_status_received)
	_lobby_id = ""
	_peers.clear()
	_peer = null
	_hosting = false
	_local_id = 0
	_api = null
	if _connecting:
		_connecting = false
		_connection_settled.emit(false)


func _use_lobby(p_lobby: HLobby) -> void:
	lobby = p_lobby
	_lobby_id = p_lobby.lobby_id
	IEOS.lobby_interface_lobby_member_status_received.connect(_on_lobby_member_status_received)


func _end(reason: EndReason) -> void:
	if _ending or not is_active():
		return
	if _starting:
		await _abandon_start()
		return
	var was_host: bool = is_host()
	var left_lobby: HLobby = _stop(reason)
	await _close_lobby_async(left_lobby, was_host)


func _stop(reason: EndReason) -> HLobby:
	_ending = true
	var left_lobby: HLobby = lobby
	_close_peer()
	lobby = null
	_log.debug("Game ended: %s" % EndReason.find_key(reason))
	ended.emit(reason)
	_ending = false
	return left_lobby


func _close_lobby_async(left_lobby: HLobby, was_host: bool) -> EOS.Result:
	if left_lobby == null or left_lobby.lobby_id == "":
		return EOS.Result.Success
	if was_host:
		return await left_lobby._destroy_async()
	return await left_lobby._leave_async()


func _leave_before_quit() -> void:
	var tree: SceneTree = get_tree()
	tree.auto_accept_quit = false
	tree.create_timer(_QUIT_LEAVE_TIMEOUT).timeout.connect(tree.quit)
	await leave_async()
	tree.quit()


func _local_display_name() -> String:
	if display_name != "":
		return display_name
	var auth: Node = HUtil._autoload(^"/root/HAuth")
	if transport == Transport.EOS and auth and auth.display_name != "":
		return auth.display_name
	return "Player %d" % _local_id


func _fail(operation: String, result_code: EOS.Result, report: bool = true, log_failure: bool = true) -> bool:
	if result_code == EOS.Result.Canceled and _cancel_requested:
		if report:
			_log.info("%s was canceled by leave_async() or a logout" % operation)
		last_result = result_code
		return false
	if log_failure:
		_log_failure("%s failed: %s" % [operation, EOS.result_str(result_code)], report)
	if report:
		return HUtil._report_result(self, operation, result_code, false)
	last_result = result_code
	return false


func _log_failure(message: String, report: bool) -> void:
	if report:
		_log.error(message)
	else:
		_log.debug(message)

#endregion


#region RPCs

@rpc("any_peer", "call_remote", "reliable")
func _introduce(p_display_name: String, p_user_id: String) -> void:
	if _api == null:
		return
	var peer_id: int = _api.get_remote_sender_id()
	if peer_id == 0:
		return
	var info: Dictionary = _peers.get(peer_id, {joined = false})
	info.display_name = p_display_name.strip_edges().left(_MAX_NAME_LENGTH)
	info.user_id = p_user_id.left(_MAX_NAME_LENGTH)
	_peers[peer_id] = info
	if not info.joined and not _starting:
		info.joined = true
		_log.debug("Peer joined: %d" % peer_id)
		peer_joined.emit(peer_id)

#endregion


#region Signal callbacks

func _on_peer_connected(peer_id: int) -> void:
	if not _peers.has(peer_id):
		_peers[peer_id] = {joined = false}
	var user_id: String = HUtil._local_user_id() if transport == Transport.EOS else ""
	_introduce.rpc_id(peer_id, _local_display_name(), user_id)


func _on_peer_disconnected(peer_id: int) -> void:
	if _peers.get(peer_id, {}).get("joined", false):
		_log.debug("Peer left: %d" % peer_id)
		peer_left.emit(peer_id)
	_peers.erase(peer_id)


func _on_connected_to_server() -> void:
	if _connecting:
		_connecting = false
		_connection_settled.emit(true)


func _on_connection_failed() -> void:
	if _connecting:
		_connecting = false
		_connection_settled.emit(false)


func _on_connect_timeout() -> void:
	if _connecting:
		_log.debug("Timed out waiting for the host")
		_connecting = false
		_connection_settled.emit(false)


func _on_server_disconnected() -> void:
	if _connecting:
		_on_connection_failed()
	else:
		_end(EndReason.HOST_LEFT)


func _on_logged_out() -> void:
	if transport != Transport.EOS:
		return
	if _starting:
		_cancelled = true
		_on_connection_failed()
	elif is_active() and not _ending:
		_log.debug("Logged out by the SDK, ending the game")
		_stop(EndReason.DISCONNECTED)


func _on_lobby_member_status_received(data: Dictionary) -> void:
	if data.lobby_id != _lobby_id or data.target_user_id != HUtil._local_user_id():
		return
	var reason: EndReason
	match data.current_status:
		EOS.Lobby.LobbyMemberStatus.Closed:
			reason = EndReason.DISCONNECTED if is_host() else EndReason.HOST_LEFT
		EOS.Lobby.LobbyMemberStatus.Kicked:
			reason = EndReason.KICKED
		EOS.Lobby.LobbyMemberStatus.Disconnected:
			reason = EndReason.DISCONNECTED
		_:
			return
	if _connecting:
		_on_connection_failed.call_deferred()
	else:
		_end.call_deferred(reason)

#endregion
