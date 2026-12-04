## A gadget made by [signal HWidgets.changed]
class_name HGadget
extends RefCounted

## Label shown with [code]`backticks`[/code]
var label: String

## Spins it, see [constant HWidgets.Kind.FANCY] and [constant HWidgets.MAX_SIZE]
func spin(times: int = 1) -> bool:
	return times > 0
