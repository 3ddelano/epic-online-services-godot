# Features without a high-level class

Some EOS features have no `H*` autoload: anti-cheat, mods, player reports and sanctions, progression snapshots and custom invites. Use them through the [low-level API](../api-reference.md) (`EOS.*`), next to the high-level one. The [sample project](../sample-project.md) has a mission for each, and the code on this page comes from those missions:

| Feature | Interface | Needs | Sample mission |
| --- | --- | --- | --- |
| [Anti-cheat](#anti-cheat) | `AntiCheatClient` | A game started through the Easy Anti-Cheat bootstrapper, and Easy Anti-Cheat set up in the Developer Portal | [`safety/anticheat.gd`](https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/missions/safety/anticheat.gd) |
| [Mods](#mods) | `Mods` | An Epic account login, a game on the Epic Games Store started from the Epic Games Launcher, Windows or macOS | [`save/mods.gd`](https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/missions/save/mods.gd) |
| [Reports](#reports-and-sanctions) | `Reports` | Any login | [`safety/reports.gd`](https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/missions/safety/reports.gd) |
| [Sanctions](#reports-and-sanctions) | `Sanctions` | Any login; sanctions are placed in the Developer Portal | [`safety/sanctions.gd`](https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/missions/safety/sanctions.gd) |
| [Progression snapshots](#progression-snapshots) | `ProgressionSnapshot` | Any login, and the feature enabled for the deployment in the Developer Portal | [`progress/progression_snapshot.gd`](https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/missions/progress/progression_snapshot.gd) |
| [Custom invites](#custom-invites) | `CustomInvites` | Any login | [`friends/custom_invites.gd`](https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/missions/friends/custom_invites.gd) |

"Any login" includes an anonymous one; the client policy of your client must still allow the feature (see the [Glossary](../glossary.md#developer-portal)).

## How low-level calls work

- Each call takes an Options object, like `EOS.Sanctions.QueryActivePlayerSanctionsOptions.new()`. Fields named `local_user_id` (and `reporter_user_id`) start with the logged in user's id from `HAuth`, so you rarely set them.
- A call returns an `EOS.Result`, a Dictionary with a `result_code`, or an `EOSGRequest`. Await `request.completed` to get the Dictionary of an async call. `EOS.is_success()` and `EOS.result_str()` take any of them. See [Low-level calls](./error-handling.md#low-level-calls).
- Low-level calls don't set `last_result` or emit `HPlatform.operation_failed`; check each result yourself.
- SDK notifications arrive as signals on `IEOS`, named after the interface and the notification, like `IEOS.custom_invites_interface_custom_invite_received`. They are subscribed when the platform is created; connect to them any time.
- Some interfaces exist only on some platforms or setups. Calling an interface that is missing prints an engine error, so check `HPlatform.is_interface_available()` first and hide the feature. In a game run from the editor on Linux, `"Mods"` and `"AntiCheatClient"` are missing, and the other interfaces on this page are available. See [Checking the setup and login state](./initialization.md#checking-the-setup-and-login-state).

## Anti-cheat

Easy Anti-Cheat watches each game client and passes integrity messages between the players of a match. The SDK provides the anti-cheat client interface only to a game started through the Easy Anti-Cheat bootstrapper, so a game run from the Godot editor doesn't have it: `HPlatform.is_anticheat_client_available()` returns `false` there, without the engine error an `EOS.AntiCheatClient` call prints. Set up Easy Anti-Cheat for your product in the Developer Portal and package the game with the bootstrapper, as Epic's [Anti-cheat](https://dev.epicgames.com/docs/game-services/anti-cheat) and [Using anti-cheat](https://dev.epicgames.com/docs/game-services/anti-cheat/using-anti-cheat) pages describe.

In a peer-to-peer match every player begins a session in `PeerToPeer` mode and registers each other player. The SDK emits `message_to_peer` with bytes your game delivers to that player over its own connection (for example [P2P](../heos/hp2p.md)), and the player who receives them passes them to `receive_message_from_peer()`:

```gdscript
extends Node


func _ready() -> void:
	IEOS.anticheat_client_interface_message_to_peer.connect(_on_message_to_peer)


func begin_match(peer_product_user_ids: Array[String]) -> bool:
	if not HPlatform.is_anticheat_client_available():
		return false
	var opts := EOS.AntiCheatClient.BeginSessionOptions.new()
	opts.mode = EOS.AntiCheatClientMode.PeerToPeer
	if not EOS.is_success(EOS.AntiCheatClient.AntiCheatClientInterface.begin_session(opts)):
		return false
	for peer: String in peer_product_user_ids:
		var register := EOS.AntiCheatClient.RegisterPeerOptions.new()
		register.peer_handle = peer
		register.peer_product_user_id = peer
		register.client_type = EOS.AntiCheatCommonClientType.ProtectedClient
		register.client_platform = EOS.AntiCheatCommonClientPlatform.Windows
		EOS.AntiCheatClient.AntiCheatClientInterface.register_peer(register)
	return true


func receive_from_peer(peer: String, bytes: PackedByteArray) -> void:
	var opts := EOS.AntiCheatClient.ReceiveMessageFromPeerOptions.new()
	opts.peer_handle = peer
	opts.data = bytes
	EOS.AntiCheatClient.AntiCheatClientInterface.receive_message_from_peer(opts)


func end_match(peer_product_user_ids: Array[String]) -> void:
	for peer: String in peer_product_user_ids:
		var unregister := EOS.AntiCheatClient.UnregisterPeerOptions.new()
		unregister.peer_handle = peer
		EOS.AntiCheatClient.AntiCheatClientInterface.unregister_peer(unregister)
	EOS.AntiCheatClient.AntiCheatClientInterface.end_session()


func _on_message_to_peer(data: Dictionary) -> void:
	var peer: String = data.client_handle
	var bytes: PackedByteArray = data.message_data
	send_to_peer(peer, bytes)


func send_to_peer(_peer: String, _bytes: PackedByteArray) -> void:
	pass
```

Set `client_platform` to the other player's platform; the mission picks it from `OS.get_name()`. `send_to_peer()` stands for your game's own networking. A game with a dedicated server uses `EOS.AntiCheatServer` on the server instead; see Epic's [Anti-cheat interfaces](https://dev.epicgames.com/docs/game-services/anti-cheat/anti-cheat-interfaces).

## Mods

The Mods interface lists, installs, updates and removes mods of a game on the Epic Games Store. Every call acts for the player's Epic account (`local_user_id` is `HAuth.epic_account_id`), so an anonymous or device id login can't use it; check `HAuth.has_epic_account()`. The SDK provides the interface only on Windows and macOS, where the Epic Games Launcher runs, and the calls only work in a game published on the store and started from the launcher. See Epic's [Mods interface](https://dev.epicgames.com/docs/epic-games-store/services/mods).

```gdscript
func list_installed_mods() -> Array[Dictionary]:
	var mods: Array[Dictionary] = []
	if not HPlatform.is_interface_available("Mods") or not HAuth.has_epic_account():
		return mods
	var opts := EOS.Mods.EnumerateModsOptions.new()
	opts.type = EOS.Mods.ModEnumerationType.Installed
	var ret: Dictionary = await EOS.Mods.ModsInterface.enumerate_mods(opts).completed
	if not EOS.is_success(ret):
		printerr("Could not list mods: ", EOS.result_str(ret))
		return mods
	var copy_opts := EOS.Mods.CopyModInfoOptions.new()
	copy_opts.type = EOS.Mods.ModEnumerationType.Installed
	var info: Dictionary = EOS.Mods.ModsInterface.copy_mod_info(copy_opts)
	var enumerated: Dictionary = info.get("enumerated_mods", {}) if info.get("enumerated_mods") is Dictionary else {}
	for mod: Dictionary in enumerated.get("mods", []):
		mods.append(mod)
	return mods
```

Each mod is a Dictionary with `namespace_id`, `item_id`, `artifact_id`, `title` and `version`. `ModEnumerationType.AllAvailable` lists the mods the player could install, and `install_mod()`, `update_mod()` and `uninstall_mod()` take one of these Dictionaries as their `mod`.

## Reports and sanctions

A player can report another player for cheating or abuse with `send_player_behavior_report()`. The player never sees what happens to the report; your team reviews reports in the Developer Portal, as Epic's [Reports interface](https://dev.epicgames.com/docs/game-services/reports-interface) page describes.

```gdscript
func report_player(reported_product_user_id: String, message: String) -> bool:
	var opts := EOS.Reports.SendPlayerBehaviorReportOptions.new()
	opts.reported_user_id = reported_product_user_id
	opts.category = EOS.Reports.PlayerReportsCategory.Cheating
	opts.message = message
	opts.context = JSON.stringify({match_id = "match-42"})
	var ret: Dictionary = await EOS.Reports.ReportsInterface.send_player_behavior_report(opts).completed
	return EOS.is_success(ret)
```

`context` is optional data from your game, like a match id. The reporter is the logged in player (`reporter_user_id`).

A sanction is a ban or restriction your team places on a player; Epic's [Sanctions interface](https://dev.epicgames.com/docs/game-services/sanctions-interface) page describes how. Its `action` is a string you choose, like `BAN_MATCHMAKING`. Read the active ones after the login and decide what the player may do:

```gdscript
func get_sanction_actions() -> PackedStringArray:
	var actions := PackedStringArray()
	var ret: Dictionary = await EOS.Sanctions.SanctionsInterface.query_active_player_sanctions(EOS.Sanctions.QueryActivePlayerSanctionsOptions.new()).completed
	if not EOS.is_success(ret):
		printerr("Could not read sanctions: ", EOS.result_str(ret))
		return actions
	var count := EOS.Sanctions.SanctionsInterface.get_player_sanction_count(EOS.Sanctions.GetPlayerSanctionCountOptions.new())
	for i in count:
		var copy_opts := EOS.Sanctions.CopyPlayerSanctionByIndexOptions.new()
		copy_opts.sanction_index = i
		var copy_ret := EOS.Sanctions.SanctionsInterface.copy_player_sanction_by_index(copy_opts)
		if EOS.is_success(copy_ret):
			var sanction: Dictionary = copy_ret.sanction
			var action: String = sanction.action
			actions.append(action)
	return actions
```

Each sanction also has `time_placed`, `time_expires` (`0` when it doesn't expire) and a `reference_id`. A player appeals one with `create_player_sanction_appeal()`, passing its `reference_id` and an `EOS.Sanctions.SanctionAppealReason`.

## Progression snapshots

A progression snapshot is a set of key and value strings that describes how far a player has got, uploaded to Epic for the player. The feature has to be enabled for the deployment in the Developer Portal: until it is, the snapshot is built locally but `submit_snapshot()` fails (with `EOS.Result.NotFound` on a deployment we tested). See Epic's [Progression Snapshot interface](https://dev.epicgames.com/docs/game-services/progression-snapshot).

```gdscript
func submit_progress(progress: Dictionary) -> bool:
	var begin := EOS.ProgressionSnapshot.ProgressionSnapshotInterface.begin_snapshot(EOS.ProgressionSnapshot.BeginSnapshotOptions.new())
	if not EOS.is_success(begin):
		return false
	var snapshot_id: int = begin.snapshot_id
	for key: String in progress:
		var add := EOS.ProgressionSnapshot.AddProgressionOptions.new()
		add.snapshot_id = snapshot_id
		add.key = key
		add.value = str(progress[key])
		EOS.ProgressionSnapshot.ProgressionSnapshotInterface.add_progression(add)
	var submit := EOS.ProgressionSnapshot.SubmitSnapshotOptions.new()
	submit.snapshot_id = snapshot_id
	var ret: Dictionary = await EOS.ProgressionSnapshot.ProgressionSnapshotInterface.submit_snapshot(submit).completed
	var end := EOS.ProgressionSnapshot.EndSnapshotOptions.new()
	end.snapshot_id = snapshot_id
	EOS.ProgressionSnapshot.ProgressionSnapshotInterface.end_snapshot(end)
	return EOS.is_success(ret)
```

`end_snapshot()` frees the local copy, whether it was submitted or not. `delete_snapshot()` removes the player's stored progression, for example when they ask you to erase their data.

## Custom invites

Custom invites carry a string of your own (a lobby id, a party code, a server address) from one player to others, without a lobby or a session. The sender sets the payload with `set_custom_invite()` and sends it to product user ids with `send_custom_invite()`. The receiver gets `IEOS.custom_invites_interface_custom_invite_received`, whose `target_user_id` is the sender, acts on the payload and calls `finalize_invite()`. Treat a payload you receive as untrusted input. See Epic's [Custom Invites interface](https://dev.epicgames.com/docs/game-services/custom-invites).

```gdscript
extends Node


func _ready() -> void:
	IEOS.custom_invites_interface_custom_invite_received.connect(_on_custom_invite_received)


func invite(product_user_ids: PackedStringArray, payload: String) -> bool:
	var set_opts := EOS.CustomInvites.SetCustomInviteOptions.new()
	set_opts.payload = payload
	if not EOS.is_success(EOS.CustomInvites.CustomInvitesInterface.set_custom_invite(set_opts)):
		return false
	var send_opts := EOS.CustomInvites.SendCustomInviteOptions.new()
	send_opts.target_user_ids = product_user_ids
	var ret: Dictionary = await EOS.CustomInvites.CustomInvitesInterface.send_custom_invite(send_opts).completed
	return EOS.is_success(ret)


func _on_custom_invite_received(data: Dictionary) -> void:
	var payload: String = data.payload
	print("Invite from %s: %s" % [data.target_user_id, payload])
	var opts := EOS.CustomInvites.FinalizeInviteOptions.new()
	opts.target_user_id = data.target_user_id
	opts.custom_invite_id = data.custom_invite_id
	opts.processing_result = EOS.Result.Success
	EOS.CustomInvites.CustomInvitesInterface.finalize_invite(opts)
```

A request to join goes the other way: `send_request_to_join()` sends one to a player, who gets `IEOS.custom_invites_interface_request_to_join_received` (with `from_user_id`) and answers with `accept_request_to_join()` or `reject_request_to_join()`. The asker then gets `IEOS.custom_invites_interface_request_to_join_response_received`, whose `response` is an `EOS.CustomInvites.RequestToJoinResponse`.

## Other interfaces

Kids Web Services (`EOS.KWS`, age gates and parental consent) and Metrics (`EOS.Metrics`, when a player starts and stops playing) have sample missions too: `safety/kws.gd` and `run/metrics.gd`. KWS has to be set up for the product in the Developer Portal; without that its calls fail. Every interface is listed in the [low-level API reference](../api-reference.md).
