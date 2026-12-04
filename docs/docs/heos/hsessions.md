---
title: HSessions
sidebar_position: 9
---

# HSessions

Autoload, defined in `heos/hsessions.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that creates, updates, searches and joins sessions.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Result of the last call on HSessions that talked to EOS: `EOS.Result.Success` when it worked

### max_search_results {#max_search_results}

```gdscript
var max_search_results: int = 25
```

The maximum number of sessions to return in [`search_by_attribute_async()`](#search_by_attribute_async)

## Methods

### create_session {#create_session}

```gdscript
func create_session(opts: EOS.Sessions.CreateSessionModificationOptions) -> EOSGSessionModification
```

Create a session modification for a new session. Returns `EOSGSessionModification` or `null`. Pass it to [`update_session_async()`](#update_session_async) to create the session

### update_session_async {#update_session_async}

```gdscript
func update_session_async(p_session: EOSGSessionModification) -> bool
```

Create or update a session from a session modification. Returns true if it worked

### get_active_session {#get_active_session}

```gdscript
func get_active_session(p_session_name: String) -> EOSGActiveSession
```

Returns the `EOSGActiveSession` for a session name, or `null`

### join_async {#join_async}

```gdscript
func join_async(session: EOSGSessionDetails, session_name: String, presence_enabled: bool = false) -> bool
```

Join a session, e.g. one returned from a search, under a local session name. Returns true if it worked

### search_by_attribute_async {#search_by_attribute_async}

```gdscript
func search_by_attribute_async(attributes: Variant) -> Array[EOSGSessionDetails]
```

Search for sessions based on attributes, like [`HLobbies.search_by_attribute_async()`](./hlobbies.md#search_by_attribute_async). Returns an `Array` of `EOSGSessionDetails`, empty on failure

### create_search {#create_search}

```gdscript
func create_search(opts: EOS.Sessions.CreateSessionSearchOptions) -> EOSGSessionSearch
```

(Advanced) Create a new session search. Returns `EOSGSessionSearch` or null. Use [`search_async()`](#search_async) to perform the search

### search_async {#search_async}

```gdscript
func search_async(session_search: EOSGSessionSearch) -> Array[EOSGSessionDetails]
```

(Advanced) Perform the session search. Returns an `Array` of `EOSGSessionDetails`, empty on failure
