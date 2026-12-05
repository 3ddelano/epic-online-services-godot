---
title: HLogMessage
sidebar_position: 26
description: "A log message from the EOS SDK, emitted by HPlatform.log_msg"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hlog_message.gd
---

# HLogMessage

Class, defined in `heos/hlog_message.gd`, extends `RefCounted`. Generated from the script's `##` comments.

A log message from the EOS SDK, emitted by [`HPlatform.log_msg`](./hplatform.md#log_msg)

## Properties

### category {#category}

```gdscript
var category: String
```

Category of the message, such as `LogEOSAuth`

### level {#level}

```gdscript
var level: EOS.Logging.LogLevel
```

Severity of the message

### message {#message}

```gdscript
var message: String
```

Text of the message
