---
title: HLogMessage
sidebar_position: 20
---

# HLogMessage

Class, defined in `heos/hlog_message.gd`, extends `BaseClass`. Generated from the script's `##` comments.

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
