---
title: IEOS
sidebar_position: 0
description: "The engine singleton that holds the EOS platform and that eos.gd calls."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/scripts/gen/classes.toml
---

# IEOS

Class, defined in `src/ieos.h`, extends [`Object`](https://docs.godotengine.org/en/stable/classes/class_object.html). Generated from `scripts/gen/classes.toml`.

Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md). High-level API: [HPlatform](../heos/hplatform.md).

The engine singleton that holds the EOS platform and that `eos.gd` calls.

Each `EOS.<Interface>.<Interface>Interface.<function>()` binding calls the `IEOS` method named `<interface>_interface_<function>`. Call the bindings under `EOS.*` or the `H*` autoloads instead of these methods: they take typed Options and fill in defaults.

SDK notifications arrive as signals on `IEOS`, named `<interface>_interface_<notification>`, like `lobby_interface_lobby_update_received`. Each interface page lists its signals under Notifications. This page lists the members that are not generated from an interface.

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`is_operation_complete`](#is_operation_complete)`(result_code: int)` |
| `bool` | [`platform_interface_create`](#platform_interface_create)`(options: RefCounted)` |
| `Dictionary` | [`platform_interface_get_interface_availability`](#platform_interface_get_interface_availability)`()` |
| `Dictionary` | [`platform_interface_get_notification_ids`](#platform_interface_get_notification_ids)`()` |
| `int` | [`platform_interface_initialize`](#platform_interface_initialize)`(options: RefCounted)` |
| `bool` | [`platform_interface_is_created`](#platform_interface_is_created)`()` |
| `bool` | [`platform_interface_is_initialized`](#platform_interface_is_initialized)`()` |
| `void` | [`platform_interface_release`](#platform_interface_release)`()` |
| `int` | [`platform_interface_shutdown`](#platform_interface_shutdown)`()` |
| `void` | [`tick`](#tick)`()` static |

## Signals

### logging_interface_log_message {#logging_interface_log_message}

```gdscript
signal logging_interface_log_message(log_message: Dictionary)
```

Emitted for each line the SDK logs, from [`EOS.Platform.PlatformInterface.initialize()`](./platform.md#initialize) on. `log_message` has `category` (String), `message` (String) and `level` ([`EOS.Logging.LogLevel`](./logging.md#loglevel)). [`HPlatform`](../heos/hplatform.md) forwards it as [`HPlatform.log_msg`](../heos/hplatform.md#log_msg); set the level with [`EOS.Logging.LoggingInterface.set_log_level()`](./logging.md#set_log_level).

## Method descriptions

### is_operation_complete {#is_operation_complete}

```gdscript
func is_operation_complete(result_code: int) -> bool
```

Whether `result_code` ends an operation, the SDK's `EOS_EResult_IsOperationComplete`. [`EOS.is_operation_complete()`](./eos.md#is_operation_complete) calls it.

### platform_interface_create {#platform_interface_create}

```gdscript
func platform_interface_create(options: RefCounted) -> bool
```

Creates the platform. Called by [`EOS.Platform.PlatformInterface.create()`](./platform.md#create).

### platform_interface_get_interface_availability {#platform_interface_get_interface_availability}

```gdscript
func platform_interface_get_interface_availability() -> Dictionary
```

Called by [`EOS.Platform.PlatformInterface.get_interface_availability()`](./platform.md#get_interface_availability).

### platform_interface_get_notification_ids {#platform_interface_get_notification_ids}

```gdscript
func platform_interface_get_notification_ids() -> Dictionary
```

Called by [`EOS.Platform.PlatformInterface.get_notification_ids()`](./platform.md#get_notification_ids).

### platform_interface_initialize {#platform_interface_initialize}

```gdscript
func platform_interface_initialize(options: RefCounted) -> int
```

Initializes the SDK. Called by [`EOS.Platform.PlatformInterface.initialize()`](./platform.md#initialize).

### platform_interface_is_created {#platform_interface_is_created}

```gdscript
func platform_interface_is_created() -> bool
```

Called by [`EOS.Platform.PlatformInterface.is_created()`](./platform.md#is_created).

### platform_interface_is_initialized {#platform_interface_is_initialized}

```gdscript
func platform_interface_is_initialized() -> bool
```

Called by [`EOS.Platform.PlatformInterface.is_initialized()`](./platform.md#is_initialized).

### platform_interface_release {#platform_interface_release}

```gdscript
func platform_interface_release() -> void
```

Releases the platform. Called by [`EOS.Platform.PlatformInterface.release()`](./platform.md#release).

### platform_interface_shutdown {#platform_interface_shutdown}

```gdscript
func platform_interface_shutdown() -> int
```

Shuts the SDK down. Called by [`EOS.Platform.PlatformInterface.shutdown()`](./platform.md#shutdown).

### tick {#tick}

```gdscript
static func tick() -> void
```

Ticks the EOS platform: runs the SDK's work and calls the callbacks of finished requests and notifications. The [`EOSGRuntime`](./eosgruntime.md) autoload calls it every frame; call it yourself only without that autoload, such as in a `--script` run.
