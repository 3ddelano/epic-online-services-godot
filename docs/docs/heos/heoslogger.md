---
title: HEOSLogger
sidebar_position: 17
description: "A named logger, used by the H* classes and available to your own scripts. Get one with HLog.logger(). A message is printed when its level is at most HLog.log_level"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hlog.gd
---

# HEOSLogger

Class, defined in `heos/hlog.gd` inside [`HLog`](./hlog.md), extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). Generated from the script's `##` comments.

Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md). Low-level API: [Platform](../api/platform.md), [Logging](../api/logging.md), [Version](../api/version.md).

A named logger, used by the `H*` classes and available to your own scripts. Get one with [`HLog.logger()`](./hlog.md#logger). A message is printed when its level is at most [`HLog.log_level`](./hlog.md#log_level)

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`clazz_name`](#clazz_name) |  |

## Methods

| Returns | Method |
| --- | --- |
| `void` | [`verbose`](#verbose)`(msg: String)` |
| `void` | [`debug`](#debug)`(msg: String)` |
| `void` | [`info`](#info)`(msg: String)` |
| `void` | [`warn`](#warn)`(msg: String)` |
| `void` | [`error`](#error)`(msg: String)` |

## Property descriptions

### clazz_name {#clazz_name}

```gdscript
var clazz_name: String
```

The name printed with each message

## Method descriptions

### verbose {#verbose}

```gdscript
func verbose(msg: String) -> void
```

Logs `msg` at [`HLog.LogLevel.VERBOSE`](./hlog.md#LogLevel)

### debug {#debug}

```gdscript
func debug(msg: String) -> void
```

Logs `msg` at [`HLog.LogLevel.DEBUG`](./hlog.md#LogLevel)

### info {#info}

```gdscript
func info(msg: String) -> void
```

Logs `msg` at [`HLog.LogLevel.INFO`](./hlog.md#LogLevel)

### warn {#warn}

```gdscript
func warn(msg: String) -> void
```

Logs `msg` at [`HLog.LogLevel.WARN`](./hlog.md#LogLevel)

### error {#error}

```gdscript
func error(msg: String) -> void
```

Logs `msg` at [`HLog.LogLevel.ERROR`](./hlog.md#LogLevel)
