---
title: HWidgets
sidebar_position: 1
description: "Autoload that makes HGadget objects."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hwidgets.gd
---

# HWidgets

Autoload, defined in `heos/hwidgets.gd`, extends [`Node`](https://docs.godotengine.org/en/stable/classes/class_node.html). C#: `EOSG.HWidgets`. Generated from the script's `##` comments.

Guide: [Widgets](../topics/widgets.md), [Advanced use](../topics/widgets.md#advanced-use). Low-level API: [Widgets](../api/widgets.md).

Autoload that makes [`HGadget`](./hgadget.md) objects.

Second paragraph with **bold**, *italic*, <kbd>Ctrl+S</kbd> and a [link](https://example.com/a).<br /> MDX text such as \{braces\}, &lt;tags&gt;, a\*b, snake\_case\_name and a \| pipe stays literal.

## Properties

| Type | Name | Default |
| --- | --- | --- |
| `int` | [`size`](#size) | `0` |
| `Variant` | [`untyped`](#untyped) | `25` |
| `Variant` | [`options`](#options) | `{` |
| `String` | [`inline_doc`](#inline_doc) | `"#not a comment"` |
| `int` | [`made`](#made) |  |
| `int` | [`counter`](#counter) |  |
| `bool` | [`exported`](#exported) |  |

## Methods

| Returns | Method |
| --- | --- |
| [`HGadget`](./hgadget.md) | [`make_async`](#make_async)`(opts: Dictionary, kind: Kind = Kind.PLAIN, tags: Array[String] = [])` |
| `void` | [`create`](#create)`(a, b := 2)` static |
| `Variant` | [`undocumented`](#undocumented)`()` |

## Signals

### changed {#changed}

```gdscript
signal changed(gadget: HGadget, reason: String)
```

C#: `HWidgets.Changed`

Emitted when `gadget` changed. See [`size`](#size).

### reset {#reset}

```gdscript
signal reset
```

C#: `HWidgets.Reset`

Emitted with no arguments

## Enumerations

### Kind {#Kind}

```gdscript
enum Kind {
	PLAIN,
	FANCY = 5,
	HUGE,
	DERIVED = HUGE * 2,
	AFTER,
}
```

C#: `HWidgets.Kind`

Widget kinds

- `PLAIN` = `0`: A plain widget
- `FANCY` = `5`: Inline doc for [`Kind.FANCY`](#Kind)
- `HUGE` = `6`
- `DERIVED` = `HUGE * 2`: Not a literal
- `AFTER`

### Flags {#Flags}

```gdscript
enum Flags { NONE = 0, BIG = 0x2 }
```

C#: `HWidgets.Flags`

## Constants

### MAX_SIZE {#MAX_SIZE}

```gdscript
const MAX_SIZE: int = 10
```

C#: `HWidgets.MaxSize`

Largest [`size`](#size)

### LOOSE_A {#LOOSE_A}

```gdscript
const LOOSE_A = 0
```

C#: `HWidgets.LooseA`

### LOOSE_B {#LOOSE_B}

```gdscript
const LOOSE_B = 4
```

C#: `HWidgets.LooseB`

### MAX_SIZ <span className="badge badge--warning">Deprecated</span> {#MAX_SIZ}

```gdscript
const MAX_SIZ: int = MAX_SIZE
```

**Deprecated.** use [`MAX_SIZE`](#MAX_SIZE)

## Property descriptions

### size {#size}

```gdscript
var size: int = 0
```

C#: `HWidgets.Size`

Current size, from 0 to [`MAX_SIZE`](#MAX_SIZE)

### untyped {#untyped}

```gdscript
var untyped = 25
```

C#: `HWidgets.Untyped`

### options {#options}

```gdscript
var options = {
	flags = Flags.BIG,
	nested = [1, 2],
}
```

C#: `HWidgets.Options`

### inline_doc {#inline_doc}

```gdscript
var inline_doc: String = "#not a comment"
```

C#: `HWidgets.InlineDoc`

Inline doc

### made {#made}

```gdscript
var made: int
```

C#: `HWidgets.Made`

Read-only. How many gadgets [`make_async()`](#make_async) made

### counter {#counter}

```gdscript
static var counter: int
```

C#: `HWidgets.Counter`

### exported {#exported}

```gdscript
var exported: bool
```

C#: `HWidgets.Exported`

## Method descriptions

### make_async {#make_async}

```gdscript
func make_async(opts: Dictionary, kind: Kind = Kind.PLAIN, tags: Array[String] = []) -> HGadget
```

C#: `HWidgets.MakeAsync`

Make a gadget. Returns [`HGadget`](./hgadget.md) or `null`. Emits [`changed`](#changed).<br /> `opts` keys:

```gdscript
name: String
    indented: int
```

Uses [`Kind`](#Kind) and [`EOS.Widgets.WidgetShape`](../api/widgets.md#widgetshape), see [`HGadget.spin()`](./hgadget.md#spin) and [`HGadget.label`](./hgadget.md#label).

### create {#create}

```gdscript
static func create(a, b := 2) -> void
```

C#: `HWidgets.Create`

### undocumented {#undocumented}

```gdscript
func undocumented()
```

C#: `HWidgets.Undocumented`
