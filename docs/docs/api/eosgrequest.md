---
title: EOSGRequest
sidebar_position: 0
description: "An EOS call that completes later, returned by each async binding such as EOS.Lobby.LobbyInterface.create_lobby()."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/scripts/gen/classes.toml
---

# EOSGRequest

Class, defined in `src/eosg_request.h`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.Request<T>`. Generated from `scripts/gen/classes.toml`.

Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md). High-level API: [HPlatform](../heos/hplatform.md).

An EOS call that completes later, returned by each async binding such as [`EOS.Lobby.LobbyInterface.create_lobby()`](./lobby.md#create_lobby).

Await [`completed`](#completed) to get the result Dictionary, whose keys each binding lists. The request keeps itself alive until it completes, so you don't need to hold a reference to it. A request that fails before it reaches the SDK, such as one made without a platform, completes right after the call returns, with its `result_code` set. To await a request that may already be done, use [`EOS.wait()`](./eos.md#wait).

```gdscript
var request: EOSGRequest = EOS.Lobby.LobbyInterface.destroy_lobby(options)
var result: Dictionary = await request.completed
if not EOS.is_success(result):
	print("Failed: ", EOS.result_str(result))
```

## Methods

| Returns | Method |
| --- | --- |
| `Dictionary` | [`get_result`](#get_result)`()` |
| `bool` | [`is_done`](#is_done)`()` |

## Signals

### completed {#completed}

```gdscript
signal completed(result: Dictionary)
```

Emitted once, when the SDK finished the call, with the result Dictionary. `result` always has a `result_code` ([`EOS.Result`](./enums.md#result)).

### progressed {#progressed}

```gdscript
signal progressed(result: Dictionary)
```

Emitted when the SDK calls back with a result that doesn't end the operation, such as [`EOS.Result.OperationWillRetry`](./enums.md#result). The request keeps waiting for [`completed`](#completed).

## Method descriptions

### get_result {#get_result}

```gdscript
func get_result() -> Dictionary
```

The Dictionary [`completed`](#completed) was emitted with, or an empty Dictionary while the request is not done.

### is_done {#is_done}

```gdscript
func is_done() -> bool
```

Whether [`completed`](#completed) was emitted. Stays `false` while the SDK reports progress with [`progressed`](#progressed).
