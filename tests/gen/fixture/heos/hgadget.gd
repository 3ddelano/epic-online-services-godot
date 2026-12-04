## A gadget made by [signal HWidgets.changed]
class_name HGadget
extends RefCounted

## Emitted when it spun
signal spun(times: int, shape: EOS.Widgets.WidgetShape)

## Gadget modes
enum Mode { IDLE, RUNNING }

## Label shown with [code]`backticks`[/code]
var label: String

## Current mode, named like its enum
var mode: Mode = Mode.IDLE

## Child gadgets
var children: Array[HGadget] = []

## Details handle
var details: EOSGWidgetDetails

## Inferred from its value
var ratio := 0.5

## Read-only. The gadget it was made from, or [code]null[/code]
var parent: HGadget


func _init(p_label: String) -> void:
	label = p_label


## Spins it, see [constant HWidgets.Kind.FANCY] and [constant HWidgets.MAX_SIZE]
func spin(times: int = 1) -> bool:
	return times > 0


## Finds gadgets by name
func find_async(names: PackedStringArray = PackedStringArray(), shape: EOS.Widgets.WidgetShape = EOS.Widgets.WidgetShape.Round, owner_id: String = label) -> Array[HGadget]:
	return []


## Builds a widget
static func build(opts: EOS.Widgets.CreateWidgetOptions, settings: Variant = {}, mode_hint: HWidgets.Kind = HWidgets.Kind.FANCY) -> EOS.Result:
	return EOS.Result.Success


## Deprecated: use [method spin] instead.
func twirl() -> bool:
	return spin()
