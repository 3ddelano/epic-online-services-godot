extends "../../scenario.gd"

const TITLE := "A player saves every kind of built-in value to cloud files and loads each back unchanged"
const PLAYERS := {"player": "device"}
const COVERS := ["HStorage.save_async", "HStorage.load_async", "HStorage.delete_async"]


func player() -> void:
	var values := {
		"null": null,
		"bool": true,
		"int": -9007199254740993,
		"float": 0.1,
		"string": "héllo wörld ✓ \n tab\t",
		"empty-string": "",
		"vector": Vector3(1.5, -2.0, 3.25),
		"color": Color(0.1, 0.2, 0.3, 0.4),
		"array": [1, "two", 3.0, [4, [5]], null],
		"bytes": PackedByteArray([0, 1, 254, 255]),
		"empty-dictionary": {},
		"dictionary": {
			"level": 7,
			7: "an int key",
			"inventory": [{"id": "sword", "count": 1}, {"id": "arrow", "count": 64}],
			"position": Vector2(3.5, -2.0),
			"cell": Vector3i(1, 2, 3),
			"name": &"hero",
			"path": ^"World/Player",
			"transform": Transform3D.IDENTITY.translated(Vector3(1, 2, 3)),
			"rect": Rect2(1, 2, 3, 4),
			"ints": PackedInt32Array([1, -2, 3]),
			"floats": PackedFloat64Array([0.5, -1.25]),
			"strings": PackedStringArray(["a", "b"]),
			"points": PackedVector2Array([Vector2.ZERO, Vector2.ONE]),
			"nested": {"a": {"b": {"c": [true, false]}}},
		},
	}
	var names := {}
	for kind: String in values:
		names[kind] = "%s-kind-%s.dat" % [tag, kind]
	cleanup("the player deletes the files", func() -> bool: return await _delete(names.values()))

	when("the player saves each value to its own file")
	var unsaved := PackedStringArray()
	for kind: String in values:
		if not await HStorage.save_async(names[kind], values[kind]):
			unsaved.append("%s: %s" % [kind, result_of(HStorage)])
	then("save_async returns true for each", unsaved.is_empty(), ", ".join(unsaved))

	when("the player loads each file")
	forget_failures()
	var different := PackedStringArray()
	for kind: String in values:
		var loaded: Variant = await HStorage.load_async(names[kind])
		if HStorage.last_result != EOS.Result.Success or typeof(loaded) != typeof(values[kind]) or var_to_bytes(loaded) != var_to_bytes(values[kind]):
			different.append("%s: %s" % [kind, result_of(HStorage)])
	then_quiet("load_async returns the same value with the same type for each", different.is_empty(), HStorage, EOS.Result.Success)
	then("none differs", different.is_empty(), ", ".join(different))
	then_quiet("a saved null loads as null with Success, unlike a missing file", await HStorage.load_async(names["null"]) == null, HStorage, EOS.Result.Success)

	when("the player saves another kind of value over a file")
	then_done("save_async returns true", await HStorage.save_async(names["int"], "now a string"), HStorage)
	then_equal("load_async returns the new value", await HStorage.load_async(names["int"]), "now a string")


func _delete(file_names: Array) -> bool:
	var ok := HAuth.is_logged_in()
	for file_name: String in file_names:
		ok = ok and await HStorage.delete_async(file_name)
	return ok
