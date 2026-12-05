---
title: EOS
sidebar_position: 0
description: "The low-level API, see Result."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/eos.gd
---

# EOS

Class, defined in `eos.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). Generated from the script's `##` comments.

Guide: [Widgets](../topics/widgets.md), [Advanced use](../topics/widgets.md#advanced-use). High-level API: [HWidgets](../heos/hwidgets.md).

The low-level API, see [`Result`](./enums.md#result).

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`is_success`](#is_success)`(code: int)` static |

## Method descriptions

### is_success {#is_success}

```gdscript
static func is_success(code: int) -> bool
```

Whether `code` is [`Result.Success`](./enums.md#result).
