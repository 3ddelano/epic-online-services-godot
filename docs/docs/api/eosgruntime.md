---
title: EOSGRuntime
sidebar_position: 0
description: "Runtime controller for Epic Online Services. This is available as the EOSGRuntime autoload. It ticks EOS every frame, also while the scene tree is paused."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/runtime.gd
---

# EOSGRuntime

Autoload, defined in `runtime.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.Runtime`. Generated from the script's `##` comments.

Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md). High-level API: [HPlatform](../heos/hplatform.md).

Runtime controller for Epic Online Services. This is available as the EOSGRuntime autoload. It ticks EOS every frame, also while the scene tree is paused.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`local_product_user_id`](#local_product_user_id) |  |
| `String` | [`local_epic_account_id`](#local_epic_account_id) |  |
| `bool` | [`handle_application_status`](#handle_application_status) | `true` |

## Property descriptions

### local_product_user_id {#local_product_user_id}

```gdscript
var local_product_user_id: String
```

The Product User ID of the most recent logged in user.

### local_epic_account_id {#local_epic_account_id}

```gdscript
var local_epic_account_id: String
```

The Epic Account ID of the most recent logged in user.

### handle_application_status {#handle_application_status}

```gdscript
var handle_application_status: bool = true
```

When `true`, the runtime tells EOS when the OS suspends and resumes the game on Android and iOS: it sets the application status to `BackgroundSuspended` on `Node.NOTIFICATION_APPLICATION_PAUSED` and back to `Foreground` on `Node.NOTIFICATION_APPLICATION_RESUMED`. Set it to `false` to call [`EOS.Platform.PlatformInterface.set_application_status()`](./platform.md#set_application_status) yourself.
