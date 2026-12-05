---
title: HEOSLogger
sidebar_position: 17
description: "Used internally by HEOS classes for logging. Get one with HLog.logger(). A message is printed when its level is at most HLog.log_level"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hlog.gd
---

# HEOSLogger

Class, defined in `heos/hlog.gd` inside [`HLog`](./hlog.md), extends `RefCounted`. Generated from the script's `##` comments.

Used internally by HEOS classes for logging. Get one with [`HLog.logger()`](./hlog.md#logger). A message is printed when its level is at most [`HLog.log_level`](./hlog.md#log_level)

## Properties

### clazz_name {#clazz_name}

```gdscript
var clazz_name: String
```

The name printed with each message

## Methods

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
