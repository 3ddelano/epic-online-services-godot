# Lobbies

A lobby is a group of up to 64 players who are together before or during a match. Everyone in it sees its members and its attributes (key and value pairs like the map or the game mode), one member owns it and can kick or promote the others, and it can have a voice room and a data channel. Players find a lobby with a search or join it from an invite.

The `HLobbies` autoload creates, searches and joins lobbies, and returns each one as an `HLobby`. The `HLobby` keeps itself up to date and emits signals when something changes, and its `members` are `HLobbyMember` objects. To play a game over a lobby with `@rpc`, use [Multiplayer](./multiplayer.md), which creates and joins the lobby for you. To advertise a game that players find by its attributes and connect to by address, often on a dedicated server, use [Sessions](./sessions.md) instead; its introduction compares the two.

Lobbies work with any login, also an anonymous one (see [Which login a feature needs](../getting-started.md#which-login-a-feature-needs)). Two copies of the game on one machine log in as the same anonymous player; see [Authentication](./authentication.md#test-with-two-players) to test with two.

## Quick start

```gdscript
extends Node

var lobby: HLobby


func host() -> void:
	lobby = await HLobbies.create_lobby_async({
		max_players = 4,
		bucket_id = "deathmatch",
		attributes = {map = "desert", mode = "ffa"},
		member_attributes = {name = HAuth.display_name},
	})
	if not lobby:
		printerr("Could not create the lobby: ", EOS.result_str(HLobbies.last_result))
		return
	_watch(lobby)


func join_any() -> void:
	var found := await HLobbies.search_by_bucket_id_async("deathmatch")
	if found.is_empty():
		print("No lobby found")
		return
	lobby = await HLobbies.join_async(found[0])
	if lobby:
		_watch(lobby)
		lobby.set_current_member_attribute("name", HAuth.display_name)
		await lobby.update_async()


func _watch(p_lobby: HLobby) -> void:
	p_lobby.lobby_updated.connect(_on_lobby_updated)
	p_lobby.left.connect(_on_left)


func _on_lobby_updated() -> void:
	for member in lobby.members:
		print(member.get_attribute_value("name", member.display_name), " owner: ", member.is_owner())


func _on_left(reason: HLobby.LeaveReason) -> void:
	print("Not in the lobby anymore: ", HLobby.LeaveReason.find_key(reason))
	lobby = null
```

## Create a lobby

`HLobbies.create_lobby_async(settings)` creates a lobby, joins it and returns the `HLobby`, or `null`. `settings` is a Dictionary; every key is optional:

| Key | Type | Default |
| --- | --- | --- |
| `max_players` | `int` from 1 to 64, the most members the lobby allows, `HLobby.max_members` (`max_members` is a deprecated name for this key) | `4` |
| `bucket_id` | `String`, not empty, the group searched by `search_by_bucket_id_async()` | `"default"` |
| `permission_level` | `EOS.Lobby.LobbyPermissionLevel`: `PublicAdvertised` (anyone can find it), `JoinViaPresence` (friends) or `InviteOnly` | `PublicAdvertised` |
| `allow_invites` | `bool` | `true` |
| `presence_enabled` | `bool`, show the lobby in the player's Epic presence (needs an Epic account) | `HLobbies.presence_enabled` with an Epic account, else `false` |
| `allow_join_by_id` | `bool`, let `join_by_id_async()` join an `InviteOnly` lobby, e.g. for a platform's own invites. Other lobbies can always be joined by id. | `false` |
| `rtc_room_enabled` | `bool`, give the lobby a voice room and data channel (see [Voice and data](#voice-and-data)) | `false` |
| `allow_host_migration` | `bool`, make another member the owner when the owner leaves | `true` |
| `rejoin_after_kick_requires_invite` | `bool` | `false` |
| `allowed_platform_ids` | `Array` of `int`, the `EOS.OnlinePlatformType` values that can join. EOS checks them against the product and the login, and can reject a list, for example `100` (`Epic`) for an anonymous login with `EOS.Result.LobbyInvalidSession`, or a list without the player's own platform (`0` on desktop) with `EOS.Result.LobbyPlatformNotAllowed`. Test the ids your game uses | every platform |
| `attributes` | `Dictionary` of lobby attributes, key to value | none |
| `member_attributes` | `Dictionary` of the local member's attributes | none |

Attribute values are `bool`, `int`, `float` or `String`. An attribute with an empty key or a value of another type makes `create_lobby_async()` return `null` with `EOS.Result.InvalidParameters` before it creates the lobby, and the log names the attribute. The returned lobby already has the attributes; when EOS rejects one, like a key longer than 64 characters, the lobby is destroyed and `null` is returned. For an option this table doesn't have, pass an `EOS.Lobby.CreateLobbyOptions` instead of the Dictionary.

## Find and join a lobby

```gdscript
var in_bucket := await HLobbies.search_by_bucket_id_async("deathmatch")
var desert := await HLobbies.search_by_attribute_async({map = "desert", mode = "ffa"})
var with_room := await HLobbies.search_by_attribute_async([
	{map = "desert"},
	{key = EOS.Lobby.SEARCH_MINSLOTSAVAILABLE, value = 1, comparison = EOS.ComparisonOp.GreaterThanOrEqual},
])
for result in desert:
	print(result.get_attribute_value("mode"), " ", result.open_slots, " free")
if not desert.is_empty():
	var joined := await HLobbies.join_async(desert[0])
```

- `search_by_bucket_id_async(bucket_id)` finds the lobbies in a bucket, `search_by_attribute_async(attributes)` the lobbies whose attributes match all of them. It takes attributes like `create_lobby_async()`, key to value, compared with `Equal`; for another comparison pass a filter Dictionary with `key`, `value` and `comparison` (an `EOS.ComparisonOp`), or an Array of filters and attribute Dictionaries, `search_by_lobby_id_async(lobby_id)` one known lobby, and `search_by_product_user_id_async(product_user_id)` the public lobbies a player is in.
- A search returns at most `HLobbies.max_search_results` lobbies (25). A search result has the lobby's settings, `attributes` and `open_slots`; join it to follow its members and changes.
- A new lobby can take a few seconds to show up in searches, so search again after a short wait before you host your own.
- `join_async(lobby)` joins a search result and returns a new `HLobby` for the joined lobby. `join_by_id_async(lobby_id)` joins without a search. EOS allows it for any lobby that isn't `InviteOnly`, whatever its `allow_join_by_id`, and for an `InviteOnly` lobby only when it was created with `allow_join_by_id`. To keep players who only know the id out, make the lobby `InviteOnly`.
- While a lobby's owner has lost its connection to the lobby service, for example while its app is in the background on a phone, searches by bucket or attribute leave the lobby out. A search by lobby id still finds it, with an empty `owner_product_user_id`, and a player who joins it then, also with `join_by_id_async()` or with a search result found earlier, becomes the owner. When the old owner reconnects, it is an ordinary member and doesn't get ownership back. To avoid this, check that `owner_product_user_id` isn't empty in a fresh search by id before you join, and try again a few seconds later if it is. [Multiplayer](./multiplayer.md)'s `join_async` already waits for the host to reconnect.
- `HLobbies.get_joined_lobbies()` returns the lobbies the player created or joined and is still in, and `HLobbies.get_lobby(lobby_id)` one of them, as the same `HLobby` objects the calls returned. A lobby is dropped from them when it emits `left`.
- Joined lobbies show in the player's Epic presence when `HLobbies.presence_enabled` is `true` and the player has an Epic account. Such a player can be in only one presence lobby at a time; set `HLobbies.presence_enabled = false` to join more. A player without an Epic account never gets presence, so they can be in several lobbies.

## Invites

```gdscript
func invite(product_user_id: String) -> void:
	if lobby.can_invite(product_user_id) and not await lobby.invite_async(product_user_id):
		printerr("Could not invite: ", EOS.result_str(lobby.last_result))


func _ready() -> void:
	HLobbies.lobby_invite_received.connect(_on_lobby_invite_received)


func _on_lobby_invite_received(invite_id: String, _sender_product_user_id: String) -> void:
	var invited := HLobbies.get_lobby_by_invite_id(invite_id)
	if invited:
		show_invite(invite_id, invited.max_members - invited.open_slots)


func accept_invite(invite_id: String) -> void:
	if lobby and not await lobby.leave_async():
		return
	lobby = await HLobbies.join_by_invite_async(invite_id)
```

- `lobby.invite_async(product_user_id)` invites a player by their product user id, for example a member of another lobby or a player your game server knows. The lobby must allow invites.
- The invited player's game gets `HLobbies.lobby_invite_received(invite_id, sender_product_user_id)`. `HLobbies.get_lobby_by_invite_id(invite_id)` reads the lobby without joining it, so the game can show the invite (`show_invite()` above is the game's own UI), and `HLobbies.join_by_invite_async(invite_id)` joins it when the player accepts. Don't join every invite on its own: anyone who knows the player's product user id can send one, and joining would pull the player out of what they are doing.
- An invite sent before the player logged in, or within about a second after, doesn't emit `lobby_invite_received`. Call `HLobbies.query_invites_async()` after login, and again when you show the player their invites; it returns the invite ids.
- `HLobbies.reject_invite_async(invite_id)` declines an invite. EOS deletes it, so `query_invites_async()` no longer returns it.

### Join from the social overlay

When the player accepts a lobby invite in the [social overlay](./overlay.md), or clicks Join on a friend who is in a lobby with presence, `HLobbies.join_requested(lobby, invite_id)` is emitted. `lobby` is the lobby to join, like a search result, and `invite_id` is empty when the player clicked Join. HLobbies doesn't join on its own, so the game can leave its current lobby or match first:

```gdscript
func _ready() -> void:
	HLobbies.join_requested.connect(_on_join_requested)


func _on_join_requested(requested: HLobby, _invite_id: String) -> void:
	if lobby:
		await lobby.leave_async()
	lobby = await HLobbies.join_async(requested)
```

`join_async()` tells the overlay whether the join worked, so it can update its Join button. A player who joins lobbies with `HLobbies.presence_enabled` shows a Join button to their friends; this needs an Epic account.

## Attributes

The owner sets the lobby's attributes, and every member sets its own member attributes, like a ready flag or a chosen character. Changes are sent together with `update_async()`:

```gdscript
if lobby.is_owner():
	lobby.set_attribute("map", "snow")
	lobby.remove_attribute("mode")
lobby.set_current_member_attribute("ready", true)
if not await lobby.update_async():
	print("Could not update: ", EOS.result_str(lobby.last_result))

print(lobby.get_attribute_value("map"))
for member in lobby.members:
	print(member.display_name, " ready: ", member.get_attribute_value("ready", false))
```

- `set_attribute(key, value, visibility)` and `remove_attribute(key)` change a lobby attribute. Only the owner can: for anyone else they return `false` and `last_result` is `EOS.Result.LobbyNotOwner`. `set_current_member_attribute()` and `remove_current_member_attribute()` change the local member's. An empty key or a value of another type returns `false` with `EOS.Result.InvalidParameters`, and the log names the attribute.
- The owner can also change `max_members`, `bucket_id`, `permission_level`, `allow_invites` and `allowed_platform_ids` on the `HLobby` and send them with `update_async()`. When another member changes them, `update_async()` fails with `EOS.Result.LobbyNotOwner` and puts them back. The other settings are read-only after the lobby is created.
- `visibility` is `EOS.Lobby.LobbyAttributeVisibility.Public` (the default: every member sees the attribute, and a lobby attribute is searchable) or `Private`. EOS shows a `Private` attribute only to the player who set it: other members don't get it, searches don't find it, and a new owner doesn't get the old owner's. Use `Public` for anything another player has to read.
- If one change fails, like a key longer than 64 characters, `update_async()` sends nothing and returns `false`, and the changes stay pending. Fix or remove the bad one and call it again.
- `get_attribute_value(key, default)` on an `HLobby` or `HLobbyMember` reads a value, or `default` when there is none. Keys are case-insensitive: EOS sends them to other players in upper case.
- When another member changes something, the `HLobby` reads the lobby again and emits `lobby_updated`.

## Members

- `lobby.members` is an `Array[HLobbyMember]`, the local player included. `lobby.get_current_member()` is the local player, `lobby.get_owner()` the owner, and `lobby.get_member_by_product_user_id(product_user_id)` any member.
- An `HLobbyMember` has `product_user_id`, `display_name` and `epic_account_id` (empty without an Epic account), its `attributes`, and `is_owner()` and `is_self()`.
- `display_name` is `HAuth.display_name` for the local member. For another member, EOS sends the name of their Epic account or external account a moment after they join, with another `lobby_updated`. Players who logged in anonymously or with a Device ID have no name in EOS, so their `display_name` is empty on every other device. To show every player's name, have each one send theirs as a member attribute, as the quick start does: `member_attributes = {name = HAuth.display_name}` when creating the lobby, or `lobby.set_current_member_attribute("name", HAuth.display_name)` and `update_async()` after joining. Then read it with `member.get_attribute_value("name", member.display_name)`.
- `lobby_updated` is emitted when a member joins, leaves or changes an attribute, and when the lobby changes.

## Kick and promote

Only the owner can kick or promote a member:

```gdscript
var member := lobby.get_member_by_product_user_id(product_user_id)
if lobby.is_owner() and member and not member.is_self():
	if not await member.kick_async():
		print("Could not kick: ", EOS.result_str(member.last_result))
```

- `member.kick_async()` removes the member from the lobby. Their `HLobby` emits `left` with `LeaveReason.KICKED`. When the lobby has `rejoin_after_kick_requires_invite`, they can only come back with an invite. Kicking the local member fails with `InvalidParameters` and leaves the lobby alone; use `lobby.leave_async()` to leave.
- `member.promote_async()` makes the member the owner. Every member's `HLobby` emits `lobby_owner_changed`; `lobby.get_owner()` returns the new owner. `promote_async()` returns when EOS has accepted the change, which is before it reaches the lobby: for a moment after, up to a second or two, `lobby.is_owner()` is still `true` on the old owner. Wait for `lobby_owner_changed` before reading the owner.
- When the owner leaves a lobby with `allow_host_migration`, EOS makes another member the owner, and `lobby_owner_changed` is emitted.

## Leave a lobby

`lobby.leave_async()` leaves the lobby, and the owner can close it for everyone with `lobby.destroy_async()`. However the player stops being in the lobby, its `HLobby` emits `left(reason)` once, with an `HLobby.LeaveReason`:

| Reason | When |
| --- | --- |
| `LEFT` | The player called `leave_async()` or `HAuth.logout_async()`, or left from the social overlay |
| `KICKED` | The owner kicked the player |
| `DESTROYED` | The owner destroyed the lobby, also when that was the local player, with `destroy_async()` or by logging out |
| `DISCONNECTED` | The player lost the connection to the lobby, or the SDK logged them out |

```gdscript
func _on_left(reason: HLobby.LeaveReason) -> void:
	match reason:
		HLobby.LeaveReason.KICKED:
			print("You were kicked")
		HLobby.LeaveReason.DESTROYED:
			print("The lobby was closed")
		HLobby.LeaveReason.DISCONNECTED:
			print("Lost the connection to the lobby")
	lobby = null
```

After `left`, `lobby.lobby_id` is empty and `lobby.is_active()` is `false`, so drop the `HLobby`.

`HAuth.logout_async()` first leaves every lobby in `HLobbies.get_joined_lobbies()` and destroys the ones the player owns, so the other members see the player leave or the lobby close. When the SDK logs the player out on its own, for example when a login refresh fails, the lobbies can no longer be left, and they emit `left` with `DISCONNECTED`.

## Voice and data

A lobby created with `rtc_room_enabled = true` has a voice room, and every member joins it when they join the lobby. The room also has a data channel to send small messages to every member, for chat or game events.

```gdscript
func host_with_voice() -> void:
	lobby = await HLobbies.create_lobby_async({max_players = 4, rtc_room_enabled = true})
	if not lobby:
		return
	lobby.rtc_data_received.connect(_on_rtc_data_received)


func send_chat(text: String) -> bool:
	var room := lobby
	var deadline := Time.get_ticks_msec() + 3000
	while room != null and room.is_active() and Time.get_ticks_msec() < deadline:
		if room.rtc_room_connected:
			if room.rtc_send_data({"chat": text}):
				return true
			if room.last_result != EOS.Result.UnexpectedError:
				return false
		await get_tree().create_timer(0.2).timeout
	return false


func _on_rtc_data_received(data: PackedByteArray, participant_id: String) -> void:
	var message: Variant = bytes_to_var(data)
	if not message is Dictionary:
		return
	var fields: Dictionary = message
	var sender := lobby.get_member_by_product_user_id(participant_id)
	print("%s: %s" % [sender.display_name if sender else "?", fields.get("chat", "")])


func mute(member: HLobbyMember, muted: bool) -> void:
	await member.set_muted_async(muted)
```

- `lobby.rtc_room_connected` is `true` while the local player is in the voice room. Each member's `rtc_state` Dictionary has `is_in_rtc_room`, `is_talking`, `is_locally_muted`, `is_hard_muted` and `is_audio_output_disabled`; the member emits `rtc_state_updated` (and the lobby `lobby_updated`) when it changes, for example to show who is talking.
- `member.set_muted_async(muted)` on the local member stops or resumes sending their microphone; on another member it stops or resumes playing their voice on this device only. Another member has to be in the voice room first (`member.rtc_state.is_in_rtc_room`), otherwise it fails with `NotFound`. `member.set_hard_muted_async(muted)` mutes a member for everyone; only the owner can do it.
- `lobby.rtc_send_data(value)` sends any built-in value (no objects) to the other members, and `rtc_send_data_raw(bytes)` sends raw bytes. A message is at most `HLobby.RTC_DATA_MAX_SIZE_BYTES` (1160) bytes, counted after `rtc_send_data()` has encoded the value with `var_to_bytes()`; a larger one fails with `EOS.Result.InvalidParameters` and isn't sent. The SDK's own `EOS.RTCData.MAX_PACKET_SIZE_BYTES` is 1170, but `EOS.RTCData.RTCDataInterface.send_data()` reports success for a message of 1161 to 1170 bytes that never arrives. The other members get `rtc_data_received(data, participant_id)`; decode a value sent with `rtc_send_data()` with `bytes_to_var()`.
- The data channel can open a little later than the voice room. Just after joining, either send can return `false` with `EOS.Result.UnexpectedError` even when `rtc_room_connected` is true. Retry a rejected message briefly, as in `send_chat`. Stop once EOS accepts it. The channel is unreliable and a successful send only means EOS queued the message.
- `HLobbies.local_rtc_options` sets how the local player joins the voice room, for example `local_audio_device_input_starts_muted = true` to join muted: the local member's `is_muted()` is then `true` until `set_muted_async(false)`. Set it before creating or joining the lobby. Its default `flags`, `EOS.RTC.JoinRoomFlags.EnableDataChannel`, turn on the data channel; keep that flag when you change it.
- The microphone and speakers are the system defaults. To list and pick devices, use `EOS.RTCAudio.RTCAudioInterface` from the [low-level API](../api/rtcaudio.md).

## When a call fails

A failed call returns `false`, `null` or an empty array. `last_result` on `HLobbies`, the `HLobby` or the `HLobbyMember` that made the call holds the `EOS.Result`, and `HPlatform.operation_failed` is emitted with the call's name (`"HLobbyMember.kick_async"`). Common results:

- `EOS.Result.InvalidUser`: no player is logged in.
- `EOS.Result.LobbyNotOwner`: a call only the owner can make, like `destroy_async()` or `kick_async()`.
- `EOS.Result.NotFound`: the player is not in the lobby, for example a search result they haven't joined. Owner-only calls on it fail with `LobbyNotOwner` first.
- `EOS.Result.InvalidState`: the `HLobby` emitted `left`, so `is_active()` is `false`. `rtc_send_data()` and `rtc_send_data_raw()` fail with `EOS.Result.NotFound` then.
- `EOS.Result.LobbyLobbyAlreadyExists` or `EOS.Result.LobbyTooManyPlayers` when joining.

## Reference

- [HLobbies](../heos/hlobbies.md), [HLobby](../heos/hlobby.md) and [HLobbyMember](../heos/hlobbymember.md)
- The [Lobby](../api/lobby.md), [RTC](../api/rtc.md), [RTC Audio](../api/rtcaudio.md) and [RTC Data](../api/rtcdata.md) interfaces of the low-level API
