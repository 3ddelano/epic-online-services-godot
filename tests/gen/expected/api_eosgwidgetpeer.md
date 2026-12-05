---
title: EOSGWidgetPeer
sidebar_position: 0
description: "Connects widgets over HWidgets."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/scripts/gen/classes.toml
---

# EOSGWidgetPeer

Class, defined in `src/eosg_widget_peer.h`, extends [`MultiplayerPeerExtension`](https://docs.godotengine.org/en/stable/classes/class_multiplayerpeerextension.html). Generated from `scripts/gen/classes.toml`.

Guide: [Widgets](../topics/widgets.md), [Advanced use](../topics/widgets.md#advanced-use). High-level API: [HWidgets](../heos/hwidgets.md).

Connects widgets over [`HWidgets`](../heos/hwidgets.md).

Started with [`connect_to()`](#connect_to). See [`EOS.Widgets.WidgetShape`](./widgets.md#widgetshape) and [`EOSGWidgetDetails`](./widgets.md#eosgwidgetdetails).

## Methods

| Returns | Method |
| --- | --- |
| `int` | [`cancel`](#cancel)`()` |
| `Error` | [`connect_to`](#connect_to)`(remote_user_id: String)` |
| `String` | [`local_id`](#local_id)`()` static |

## Signals

### connected {#connected}

```gdscript
signal connected(data: Dictionary)
```

Emitted with `data` once connected.

## Enumerations

### Mode {#Mode}

```gdscript
enum Mode { MODE_A = 0, MODE_B = 1 }
```

How it was started.

- `MODE_A` = `0`: Started with [`connect_to()`](#connect_to).
- `MODE_B` = `1`

## Method descriptions

### cancel {#cancel}

```gdscript
func cancel() -> int
```

Cancels it, returning an [`EOS.Result`](./enums.md#result).

### connect_to {#connect_to}

```gdscript
func connect_to(remote_user_id: String) -> Error
```

Connects to `remote_user_id`. Emits [`connected`](#connected).

### local_id {#local_id}

```gdscript
static func local_id() -> String
```

The local user id.
