---
title: HLog
sidebar_position: 21
---

# HLog

Class, defined in `heos/hlog.gd`, extends `RefCounted`. Generated from the script's `##` comments.

Used for logging by HEOS classes

See also `EOS.Logging` for EOS SDK logging

## Properties

### log_level {#log_level}

```gdscript
static var log_level: LogLevel
```

Current log level

## Methods

### logger {#logger}

```gdscript
static func logger(clazz_name: String) -> HEOSLogger
```

Returns a new logger for the given class name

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
