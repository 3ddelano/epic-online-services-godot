## Autoload that makes [HGadget] objects.
##
## Second paragraph with [b]bold[/b], [i]italic[/i], [kbd]Ctrl+S[/kbd] and a [url=https://example.com/a]link[/url].[br]
## MDX text such as {braces}, <tags>, a*b, snake_case_name and a | pipe stays literal.
@tool
extends Node

#region Signals

## Emitted when [param gadget] changed. See [member size].
signal changed(gadget: HGadget, reason: String)

## Emitted with no arguments
signal reset

signal _private_signal

#endregion


#region Constants

## Largest [member size]
const MAX_SIZE: int = 10
## @deprecated: use [constant MAX_SIZE]
const MAX_SIZ: int = MAX_SIZE
const _HIDDEN := 1

enum { LOOSE_A, LOOSE_B = 4 }

## Widget kinds
enum Kind {
	## A plain widget
	PLAIN,
	FANCY = 5, ## Inline doc for [constant Kind.FANCY]
	HUGE,
	DERIVED = HUGE * 2, ## Not a literal
	AFTER,
}

enum Flags { NONE = 0, BIG = 0x2 }

#endregion


#region Public vars

## Current size, from 0 to [constant MAX_SIZE]
var size: int = 0:
	set(value):
		size = clampi(value, 0, MAX_SIZE)

var untyped = 25 # trailing comment
var options = {
	flags = Flags.BIG,
	nested = [1, 2],
}
var inline_doc: String = "#not a comment" ## Inline doc

## Read-only. How many gadgets [method make_async] made
var made: int

static var counter: int

@export var exported: bool

var _private: int

#endregion


#region Public methods

## Make a gadget. Returns [HGadget] or [code]null[/code]. Emits [signal changed].[br]
## [param opts] keys:[codeblock]
## name: String
##     indented: int
## [/codeblock]
## Uses [enum Kind] and [enum EOS.Widgets.WidgetShape], see [method HGadget.spin] and [member HGadget.label].
func make_async(
	opts: Dictionary,
	kind: Kind = Kind.PLAIN,
	tags: Array[String] = [],
) -> HGadget:
	return null


static func create(a, b := 2) -> void:
	pass


func undocumented():
	pass


func _private_method() -> void:
	pass

#endregion


class Inner extends RefCounted:
	## Not part of the page
	func hidden() -> void:
		pass
