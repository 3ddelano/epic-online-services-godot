---
title: EOS
sidebar_position: 0
description: "The low-level API: one inner class per EOS interface, such as EOS.Lobby, the enums the interfaces share, such as Result, and helpers for results and the local user."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/eos.gd
---

# EOS

Class, defined in `eos.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). Generated from the script's `##` comments.

Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md). High-level API: [HPlatform](../heos/hplatform.md).

The low-level API: one inner class per EOS interface, such as `EOS.Lobby`, the enums the interfaces share, such as [`Result`](./enums.md#result), and helpers for results and the local user.

## Methods

| Returns | Method |
| --- | --- |
| `void` | [`print_result`](#print_result)`(p_result: Variant)` static |
| `String` | [`result_str`](#result_str)`(p_result: Variant)` static |
| `bool` | [`is_operation_complete`](#is_operation_complete)`(p_result: Variant)` static |
| `Dictionary` | [`wait`](#wait)`(request: EOSGRequest)` static |
| `bool` | [`is_success`](#is_success)`(p_result: Variant)` static |
| `String` | [`get_local_product_user_id`](#get_local_product_user_id)`()` static |
| `String` | [`get_local_epic_account_id`](#get_local_epic_account_id)`()` static |

## Method descriptions

### print_result {#print_result}

```gdscript
static func print_result(p_result: Variant) -> void
```

Pretty prints the [`Result`](./enums.md#result) code and its string representation.<br /> `p_result` is a [`Result`](./enums.md#result) or a `Dictionary` with a `result_code` key

### result_str {#result_str}

```gdscript
static func result_str(p_result: Variant) -> String
```

Returns the name of the [`Result`](./enums.md#result) code, such as `"Success"`, or the number when it isn't a known code.<br /> `p_result` is a [`Result`](./enums.md#result) or a `Dictionary` with a `result_code` key. Anything else logs an error and returns an empty String.

### is_operation_complete {#is_operation_complete}

```gdscript
static func is_operation_complete(p_result: Variant) -> bool
```

Returns whether the operation was completed.<br /> `p_result` is a [`Result`](./enums.md#result) or a `Dictionary` with a `result_code` key. Anything else logs an error and returns `false`.

### wait {#wait}

```gdscript
static func wait(request: EOSGRequest) -> Dictionary
```

Waits for `request` and returns its final result, also when it already completed.<br /> Use it instead of `await request.completed` when the request may have completed before you await it, such as when you start several requests and then await them one by one.

### is_success {#is_success}

```gdscript
static func is_success(p_result: Variant) -> bool
```

Returns whether the operation was successful.<br /> `p_result` is a [`Result`](./enums.md#result) or a `Dictionary` with a `result_code` key. Anything else logs an error and returns `false`.

### get_local_product_user_id {#get_local_product_user_id}

```gdscript
static func get_local_product_user_id() -> String
```

Returns the Product User ID of the logged in user, which Options fields and arguments such as `local_user_id` default to.<br /> While the `EOSGRuntime` autoload runs, this is [`EOSGRuntime_.local_product_user_id`](./eosgruntime.md#local_product_user_id), the user who most recently logged in with `EOS.Connect`. Without it, as in a `--script` run or a project where the plugin isn't enabled, it is the user logged in with `EOS.Connect` when exactly one is, and otherwise empty.

### get_local_epic_account_id {#get_local_epic_account_id}

```gdscript
static func get_local_epic_account_id() -> String
```

Returns the Epic Account ID of the logged in user, which Options fields and arguments such as `local_user_id` default to.<br /> While the `EOSGRuntime` autoload runs, this is [`EOSGRuntime_.local_epic_account_id`](./eosgruntime.md#local_epic_account_id), the account that most recently logged in with `EOS.Auth`. Without it, it is the account logged in with `EOS.Auth` when exactly one is, and otherwise empty.
