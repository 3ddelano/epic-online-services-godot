---
title: HLogMessage
sidebar_position: 26
description: "A log message from the EOS SDK, emitted by HPlatform.log_msg"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hlog_message.gd
---

# HLogMessage

Class, defined in `heos/hlog_message.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HLogMessage`. Generated from the script's `##` comments.

Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md). Low-level API: [Platform](../api/platform.md), [Logging](../api/logging.md), [Version](../api/version.md).

A log message from the EOS SDK, emitted by [`HPlatform.log_msg`](./hplatform.md#log_msg)

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`category`](#category) |  |
| [`EOS.Logging.LogLevel`](../api/logging.md#loglevel) | [`level`](#level) |  |
| `String` | [`message`](#message) |  |

## Property descriptions

### category {#category}

```gdscript
var category: String
```

C#: `HLogMessage.Category`

Category of the message, such as `LogEOSAuth`

### level {#level}

```gdscript
var level: EOS.Logging.LogLevel
```

C#: `HLogMessage.Level`

Severity of the message

### message {#message}

```gdscript
var message: String
```

C#: `HLogMessage.Message`

Text of the message
