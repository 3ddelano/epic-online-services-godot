---
title: HGadget
sidebar_position: 2
description: "A gadget made by HWidgets.changed"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hgadget.gd
---

# HGadget

Class, defined in `heos/hgadget.gd`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.HGadget`. Generated from the script's `##` comments.

Guide: [Widgets](../topics/widgets.md), [Advanced use](../topics/widgets.md#advanced-use). Low-level API: [Widgets](../api/widgets.md).

A gadget made by [`HWidgets.changed`](./hwidgets.md#changed)

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `String` | [`label`](#label) |  |
| [`Mode`](#Mode) | [`mode`](#mode) | `Mode.IDLE` |
| [`Array[HGadget]`](./hgadget.md) | [`children`](#children) | `[]` |
| [`EOSGWidgetDetails`](../api/widgets.md#eosgwidgetdetails) | [`details`](#details) |  |
| `Variant` | [`ratio`](#ratio) | `0.5` |
| [`HGadget`](./hgadget.md) | [`parent`](#parent) |  |

## Methods

| Returns | Method |
| --- | --- |
| `bool` | [`spin`](#spin)`(times: int = 1)` |
| [`Array[HGadget]`](./hgadget.md) | [`find_async`](#find_async)`(names: PackedStringArray = PackedStringArray(), shape: EOS.Widgets.WidgetShape = EOS.Widgets.WidgetShape.Round, owner_id: String = label)` |
| [`EOS.Result`](../api/enums.md#result) | [`build`](#build)`(opts: EOS.Widgets.CreateWidgetOptions, settings: Variant = {}, mode_hint: HWidgets.Kind = HWidgets.Kind.FANCY)` static |
| `bool` | [`twirl`](#twirl)`()` <span className="badge badge--warning">Deprecated</span> |

## Signals

### spun {#spun}

```gdscript
signal spun(times: int, shape: EOS.Widgets.WidgetShape)
```

C#: `HGadget.Spun`

Emitted when it spun

## Enumerations

### Mode {#Mode}

```gdscript
enum Mode { IDLE, RUNNING }
```

C#: `HGadget.ModeEnum`

Gadget modes

## Property descriptions

### label {#label}

```gdscript
var label: String
```

C#: `HGadget.Label`

Label shown with `` `backticks` ``

### mode {#mode}

```gdscript
var mode: Mode = Mode.IDLE
```

C#: `HGadget.Mode`

Current mode, named like its enum

### children {#children}

```gdscript
var children: Array[HGadget] = []
```

C#: `HGadget.Children`

Child gadgets

### details {#details}

```gdscript
var details: EOSGWidgetDetails
```

C#: `HGadget.Details`

Details handle

### ratio {#ratio}

```gdscript
var ratio := 0.5
```

C#: `HGadget.Ratio`

Inferred from its value

### parent {#parent}

```gdscript
var parent: HGadget
```

C#: `HGadget.Parent`

Read-only. The gadget it was made from, or `null`

## Method descriptions

### spin {#spin}

```gdscript
func spin(times: int = 1) -> bool
```

C#: `HGadget.Spin`

Spins it, see [`HWidgets.Kind.FANCY`](./hwidgets.md#Kind) and [`HWidgets.MAX_SIZE`](./hwidgets.md#MAX_SIZE)

### find_async {#find_async}

```gdscript
func find_async(names: PackedStringArray = PackedStringArray(), shape: EOS.Widgets.WidgetShape = EOS.Widgets.WidgetShape.Round, owner_id: String = label) -> Array[HGadget]
```

C#: `HGadget.FindAsync`

Finds gadgets by name

### build {#build}

```gdscript
static func build(opts: EOS.Widgets.CreateWidgetOptions, settings: Variant = {}, mode_hint: HWidgets.Kind = HWidgets.Kind.FANCY) -> EOS.Result
```

C#: `HGadget.Build`

Builds a widget

### twirl <span className="badge badge--warning">Deprecated</span> {#twirl}

```gdscript
func twirl() -> bool
```

Deprecated: use [`spin()`](#spin) instead.
