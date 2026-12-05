---
title: HGadget
sidebar_position: 2
description: "A gadget made by HWidgets.changed"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hgadget.gd
---

# HGadget

Class, defined in `heos/hgadget.gd`, extends `RefCounted`. Generated from the script's `##` comments.

A gadget made by [`HWidgets.changed`](./hwidgets.md#changed)

## Properties

### label {#label}

```gdscript
var label: String
```

Label shown with `` `backticks` ``

### mode {#mode}

```gdscript
var mode: Mode = Mode.IDLE
```

Current mode, named like its enum

### children {#children}

```gdscript
var children: Array[HGadget] = []
```

Child gadgets

### details {#details}

```gdscript
var details: EOSGWidgetDetails
```

Details handle

### ratio {#ratio}

```gdscript
var ratio := 0.5
```

Inferred from its value

### parent {#parent}

```gdscript
var parent: HGadget
```

Read-only. The gadget it was made from, or `null`

## Methods

### spin {#spin}

```gdscript
func spin(times: int = 1) -> bool
```

Spins it, see [`HWidgets.Kind.FANCY`](./hwidgets.md#Kind) and [`HWidgets.MAX_SIZE`](./hwidgets.md#MAX_SIZE)

### find_async {#find_async}

```gdscript
func find_async(names: PackedStringArray = PackedStringArray(), shape: EOS.Widgets.WidgetShape = EOS.Widgets.WidgetShape.Round, owner_id: String = label) -> Array[HGadget]
```

Finds gadgets by name

### build {#build}

```gdscript
static func build(opts: EOS.Widgets.CreateWidgetOptions, settings: Variant = {}, mode_hint: HWidgets.Kind = HWidgets.Kind.FANCY) -> EOS.Result
```

Builds a widget

### twirl {#twirl}

```gdscript
func twirl() -> bool
```

Deprecated: use [`spin()`](#spin) instead.

## Signals

### spun {#spun}

```gdscript
signal spun(times: int, shape: EOS.Widgets.WidgetShape)
```

Emitted when it spun

## Enumerations

### Mode {#Mode}

```gdscript
enum Mode { IDLE, RUNNING }
```

Gadget modes
