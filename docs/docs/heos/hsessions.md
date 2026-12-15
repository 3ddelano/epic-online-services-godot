---
title: HSessions
sidebar_position: 9
description: "Autoload that creates, searches and joins sessions, which it returns as HSession objects, and handles session invites."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hsessions.gd
---

# HSessions

Autoload, defined in `heos/hsessions.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HSessions`. Generated from the script's `##` comments.

Guide: [Sessions](../topics/sessions.md), [Dedicated servers](../topics/dedicated-servers.md). Low-level API: [Sessions](../api/sessions.md).

Autoload that creates, searches and joins sessions, which it returns as [`HSession`](./hsession.md) objects, and handles session invites.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`EOS.Result`](../api/enums.md#result) | [`last_result`](#last_result) | `EOS.Result.Success` |
| `int` | [`max_search_results`](#max_search_results) | `25` |

## Methods

| Returns | Method |
| --- | --- |
| [`HSession`](./hsession.md) | [`create_session_async`](#create_session_async)`(session_name: String, settings: Dictionary = {})` |
| [`HSession`](./hsession.md) | [`get_session`](#get_session)`(session_name: String)` |
| [`HSession`](./hsession.md) | [`join_async`](#join_async)`(session: HSession, session_name: String, presence_enabled: bool = false)` |
| [`Array[HSession]`](./hsession.md) | [`search_by_attribute_async`](#search_by_attribute_async)`(attributes: Variant)` |
| [`Array[HSession]`](./hsession.md) | [`search_by_bucket_id_async`](#search_by_bucket_id_async)`(bucket_id: String)` |
| [`Array[HSession]`](./hsession.md) | [`search_by_session_id_async`](#search_by_session_id_async)`(session_id: String)` |
| [`Array[HSession]`](./hsession.md) | [`search_by_product_user_id_async`](#search_by_product_user_id_async)`(product_user_id: String)` |
| `Array[String]` | [`query_invites_async`](#query_invites_async)`()` |
| [`HSession`](./hsession.md) | [`get_session_by_invite_id`](#get_session_by_invite_id)`(invite_id: String)` |
| [`HSession`](./hsession.md) | [`join_by_invite_async`](#join_by_invite_async)`(invite_id: String, session_name: String, presence_enabled: bool = false)` |
| `bool` | [`reject_invite_async`](#reject_invite_async)`(invite_id: String)` |
| [`EOSGSessionSearch`](../api/sessions.md#eosgsessionsearch) | [`create_search`](#create_search)`(opts: EOS.Sessions.CreateSessionSearchOptions)` |
| [`Array[HSession]`](./hsession.md) | [`search_async`](#search_async)`(session_search: EOSGSessionSearch)` |

## Signals

### session_invite_received {#session_invite_received}

```gdscript
signal session_invite_received(invite_id: String, sender_product_user_id: String)
```

C#: `HSessions.SessionInviteReceived`

Emitted when the local user receives a session invite.<br /> `invite_id` is passed to [`join_by_invite_async()`](#join_by_invite_async) or [`get_session_by_invite_id()`](#get_session_by_invite_id).<br /> `sender_product_user_id` is the product user id of the player who sent the invite.<br /> An invite sent within about a second of sign-in, before EOS has started delivering notifications to this player, is stored without emitting this signal, so also call [`query_invites_async()`](#query_invites_async) after sign-in.

### join_requested {#join_requested}

```gdscript
signal join_requested(session: HSession, invite_id: String)
```

C#: `HSessions.JoinRequested`

Emitted when the local player accepts a session invite in the Epic social overlay, or clicks Join on a friend who is in a session.<br /> `session` is the session to join, like a search result: pass it to [`join_async()`](#join_async) with a local session name. HSessions doesn't join it on its own, so the game can pick the name, first leave its current session or match, or ask the player.<br /> `invite_id` is the id of the accepted invite, or empty when the player clicked Join.

## Property descriptions

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

C#: `HSessions.LastResult`

Read-only. Result of the last call on HSessions that talked to EOS: `EOS.Result.Success` when it worked

### max_search_results {#max_search_results}

```gdscript
var max_search_results: int = 25
```

C#: `HSessions.MaxSearchResults`

The maximum number of sessions to return in search calls, except [`create_search()`](#create_search) and [`search_async()`](#search_async)

## Method descriptions

### create_session_async {#create_session_async}

```gdscript
func create_session_async(session_name: String, settings: Dictionary = {}) -> HSession
```

C#: `HSessions.CreateSessionAsync`

Create a session and join it. Returns [`HSession`](./hsession.md) or `null`.<br /> `session_name` is the local name of the session, unique among the sessions the local player is in. [`get_session()`](#get_session) finds it by this name.<br /> `settings` is a `Dictionary` with any of these keys:

- `max_players`: `int`, 1 to 1000 (default `4`)
- `bucket_id`: `String`, used to find the session with [`search_by_bucket_id_async()`](#search_by_bucket_id_async), not empty (default `"default"`)
- `permission_level`: [`EOS.Sessions.OnlineSessionPermissionLevel`](../api/sessions.md#onlinesessionpermissionlevel) (default `PublicAdvertised`)
- `allow_join_in_progress`: `bool`, let players join after [`HSession.start_async()`](./hsession.md#start_async) (default `true`)
- `allow_invites`: `bool` (default `true`)
- `presence_enabled`: `bool`, show the session in the player's Epic presence. Only one session can have it (default `false`)
- `sanctions_enabled`: `bool`, keep out players sanctioned by Epic (default `false`)
- `allowed_platform_ids`: `Array` of `int` (default empty, every platform). Platforms can be added later but not removed, see [`HSession.allowed_platform_ids`](./hsession.md#allowed_platform_ids).
- `host_address`: `String`, the address players connect to, e.g. a dedicated server's `"ip:port"` (default none)
- `session_id`: `String`, a globally unique id of 16 to 64 characters to use instead of the one EOS makes (default none)
- `attributes`: `Dictionary` of advertised session attributes, key to value (`bool`, `int`, `float` or `String`)

Example: `await HSessions.create_session_async("Match", {max_players = 8, bucket_id = "deathmatch", attributes = {map = "desert"}})`

### get_session {#get_session}

```gdscript
func get_session(session_name: String) -> HSession
```

C#: `HSessions.GetSession`

Returns the session the local player is in under `session_name`, created with [`create_session_async()`](#create_session_async) or joined with [`join_async()`](#join_async), or `null`.<br /> It returns the same [`HSession`](./hsession.md) each time, read again from EOS.<br /> Returns `null` with [`last_result`](#last_result) `EOS.Result.NotFound` when the player is in no session by that name. That is expected, so it does not emit [`HPlatform.operation_failed`](./hplatform.md#operation_failed) and is not logged as an error: use it to check whether the player is in a match.

### join_async {#join_async}

```gdscript
func join_async(session: HSession, session_name: String, presence_enabled: bool = false) -> HSession
```

C#: `HSessions.JoinAsync`

Join a session, e.g. one from a search, under the local name `session_name`.<br /> Returns a new [`HSession`](./hsession.md) for the joined session, which [`get_session()`](#get_session) also returns, or `null`. `session` stays a search result.<br /> Fails with `EOS.Result.SessionsSessionAlreadyExists` if the local player is already in this session, under any local name: use that [`HSession`](./hsession.md) instead. Joining also deletes the invites to this session that this device received or queried, so [`query_invites_async()`](#query_invites_async) no longer returns them.

### search_by_attribute_async {#search_by_attribute_async}

```gdscript
func search_by_attribute_async(attributes: Variant) -> Array[HSession]
```

C#: `HSessions.SearchByAttributeAsync`

Search for sessions with the given attributes, all of which must match.<br /> `attributes` takes the same form as the `attributes` setting of [`create_session_async()`](#create_session_async), attribute key to value (`bool`, `int`, `float` or `String`), each compared with `Equal`: `{map = "desert", mode = "ranked"}`.<br /> For another comparison, pass a filter `Dictionary` with the keys `key`, `value` and `comparison` ([`EOS.ComparisonOp`](../api/enums.md#comparisonop), default `Equal`), or an `Array` of such filters and attribute Dictionaries: `[{key = "level", value = 10, comparison = EOS.ComparisonOp.GreaterThanOrEqual}]`. A Dictionary with a `key` entry is read as a filter, so an attribute named `key` needs the filter form.<br /> Fails with `EOS.Result.InvalidParameters` for an empty or malformed filter. Returns an `Array` of [`HSession`](./hsession.md), empty if none match or the search failed

### search_by_bucket_id_async {#search_by_bucket_id_async}

```gdscript
func search_by_bucket_id_async(bucket_id: String) -> Array[HSession]
```

C#: `HSessions.SearchByBucketIdAsync`

Search for sessions in a bucket, set with the `bucket_id` setting of [`create_session_async()`](#create_session_async).<br /> Returns an `Array` of [`HSession`](./hsession.md), empty if none match or the search failed. Fails with `EOS.Result.InvalidParameters` when `bucket_id` is empty, as no session has an empty bucket id

### search_by_session_id_async {#search_by_session_id_async}

```gdscript
func search_by_session_id_async(session_id: String) -> Array[HSession]
```

C#: `HSessions.SearchBySessionIdAsync`

Search for a session by its id. Returns an `Array` with at most one [`HSession`](./hsession.md), empty if none match or the search failed. A session that doesn't exist is no match: [`last_result`](#last_result) is `EOS.Result.Success`

### search_by_product_user_id_async {#search_by_product_user_id_async}

```gdscript
func search_by_product_user_id_async(product_user_id: String) -> Array[HSession]
```

C#: `HSessions.SearchByProductUserIdAsync`

Search for the public sessions a player is registered in with [`HSession.register_players_async()`](./hsession.md#register_players_async). Creating or joining a session doesn't register the player.<br /> Returns an `Array` of [`HSession`](./hsession.md), empty if none match or the search failed. Fails with `EOS.Result.InvalidParameters` when `product_user_id` is not a product user id.<br /> EOS runs this search only for a logged in player: on a dedicated server, where nobody is logged in, it fails with `EOS.Result.InvalidParameters` for any id. The other searches work there

### query_invites_async {#query_invites_async}

```gdscript
func query_invites_async() -> Array[String]
```

C#: `HSessions.QueryInvitesAsync`

Query the session invites the local user has received, including ones sent before sign-in or that didn't emit [`session_invite_received`](#session_invite_received). Joining a session with [`join_async()`](#join_async) or [`join_by_invite_async()`](#join_by_invite_async) deletes the invites to it, and [`reject_invite_async()`](#reject_invite_async) deletes a declined one.<br /> Returns an `Array` of invite ids, empty if there are none or the query failed

### get_session_by_invite_id {#get_session_by_invite_id}

```gdscript
func get_session_by_invite_id(invite_id: String) -> HSession
```

C#: `HSessions.GetSessionByInviteId`

Get the session an invite is for, without joining it, like a search result. Returns [`HSession`](./hsession.md) or `null`

### join_by_invite_async {#join_by_invite_async}

```gdscript
func join_by_invite_async(invite_id: String, session_name: String, presence_enabled: bool = false) -> HSession
```

C#: `HSessions.JoinByInviteAsync`

Join the session an invite is for, e.g. one from [`session_invite_received`](#session_invite_received), under the local name `session_name`. It works like [`join_async()`](#join_async) and deletes the invite.<br /> Returns [`HSession`](./hsession.md) or `null`

### reject_invite_async {#reject_invite_async}

```gdscript
func reject_invite_async(invite_id: String) -> bool
```

C#: `HSessions.RejectInviteAsync`

Decline a session invite, e.g. one from [`session_invite_received`](#session_invite_received) or [`query_invites_async()`](#query_invites_async). EOS deletes it, so [`query_invites_async()`](#query_invites_async) no longer returns it.<br /> Returns `true` if it worked, `false` with `EOS.Result.InvalidParameters` if `invite_id` is empty, or with the EOS result, e.g. `EOS.Result.NotFound` for an invite EOS doesn't know.

### create_search {#create_search}

```gdscript
func create_search(opts: EOS.Sessions.CreateSessionSearchOptions) -> EOSGSessionSearch
```

C#: `HSessions.CreateSearch`

(Advanced) Create a session search to set up with the [`EOSGSessionSearch`](../api/sessions.md#eosgsessionsearch) methods. Returns [`EOSGSessionSearch`](../api/sessions.md#eosgsessionsearch) or `null`. Run it with [`search_async()`](#search_async).

### search_async {#search_async}

```gdscript
func search_async(session_search: EOSGSessionSearch) -> Array[HSession]
```

C#: `HSessions.SearchAsync`

(Advanced) Run a session search from [`create_search()`](#create_search). Returns an `Array` of [`HSession`](./hsession.md), empty if none match or the search failed
