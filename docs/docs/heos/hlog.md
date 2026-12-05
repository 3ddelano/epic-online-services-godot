---
title: HLog
sidebar_position: 25
description: "Sets how much the H* autoloads and classes log, and makes loggers for your own scripts."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hlog.gd
---

# HLog

Class, defined in `heos/hlog.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HLog`. Generated from the script's `##` comments.

Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md). Low-level API: [Platform](../api/platform.md), [Logging](../api/logging.md), [Version](../api/version.md).

Sets how much the `H*` autoloads and classes log, and makes loggers for your own scripts.

See also [`EOS.Logging`](../api/logging.md) for EOS SDK logging

## Properties

| Type | Name | Default |
| --- | --- | --- |
| [`LogLevel`](#LogLevel) | [`log_level`](#log_level) |  |

## Methods

| Returns | Method |
| --- | --- |
| [`HEOSLogger`](./heoslogger.md) | [`logger`](#logger)`(clazz_name: String)` static |

## Enumerations

### LogLevel {#LogLevel}

```gdscript
enum LogLevel {
	OFF,
	ERROR,
	WARN,
	INFO,
	DEBUG,
	VERBOSE,
}
```

C#: `HLog.LogLevelEnum`

How much the heos classes log. Each level also logs the levels above it

## Property descriptions

### log_level {#log_level}

```gdscript
static var log_level: LogLevel
```

C#: `HLog.LogLevel`

Current log level

## Method descriptions

### logger {#logger}

```gdscript
static func logger(clazz_name: String) -> HEOSLogger
```

C#: `HLog.Logger`

Returns a new logger for the given class name
