---
title: HWidgets
sidebar_position: 1
description: "Autoload that makes HGadget objects."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hwidgets.gd
---

# HWidgets

Autoload, defined in `heos/hwidgets.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that makes [`HGadget`](./hgadget.md) objects.

Second paragraph with **bold**, *italic*, <kbd>Ctrl+S</kbd> and a [link](https://example.com/a).<br /> MDX text such as \{braces\}, &lt;tags&gt;, a\*b, snake\_case\_name and a \| pipe stays literal.

## Properties

### size {#size}

```gdscript
var size: int = 0
```

Current size, from 0 to [`MAX_SIZE`](#MAX_SIZE)

### untyped {#untyped}

```gdscript
var untyped = 25
```

### options {#options}

```gdscript
var options = {
	flags = Flags.BIG,
	nested = [1, 2],
}
```

### inline_doc {#inline_doc}

```gdscript
var inline_doc: String = "#not a comment"
```

Inline doc

### made {#made}

```gdscript
var made: int
```

Read-only. How many gadgets [`make_async()`](#make_async) made

### counter {#counter}

```gdscript
static var counter: int
```

### exported {#exported}

```gdscript
var exported: bool
```

## Methods

### make_async {#make_async}

```gdscript
func make_async(opts: Dictionary, kind: Kind = Kind.PLAIN, tags: Array[String] = []) -> HGadget
```

Make a gadget. Returns [`HGadget`](./hgadget.md) or `null`. Emits [`changed`](#changed).<br /> `opts` keys:

```gdscript
name: String
    indented: int
```

Uses [`Kind`](#Kind) and `EOS.Widgets.Shape`, see [`HGadget.spin()`](./hgadget.md#spin) and [`HGadget.label`](./hgadget.md#label).

### create {#create}

```gdscript
static func create(a, b := 2) -> void
```

### undocumented {#undocumented}

```gdscript
func undocumented()
```

## Signals

### changed {#changed}

```gdscript
signal changed(gadget: HGadget, reason: String)
```

Emitted when `gadget` changed. See [`size`](#size).

### reset {#reset}

```gdscript
signal reset
```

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

## Constants

### MAX_SIZE {#MAX_SIZE}

```gdscript
const MAX_SIZE: int = 10
```

Largest [`size`](#size)

### MAX_SIZ {#MAX_SIZ}

```gdscript
const MAX_SIZ: int = MAX_SIZE
```

**Deprecated.** use [`MAX_SIZE`](#MAX_SIZE)

### LOOSE_A {#LOOSE_A}

```gdscript
const LOOSE_A = 0
```

### LOOSE_B {#LOOSE_B}

```gdscript
const LOOSE_B = 4
```
