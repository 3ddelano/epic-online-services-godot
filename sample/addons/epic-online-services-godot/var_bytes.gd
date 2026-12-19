## Checks, without decoding them, that bytes hold one value written by [method @GlobalScope.var_to_bytes], so [method @GlobalScope.bytes_to_var] can decode them without printing an engine error
extends RefCounted

const _PACKED_VECTOR4_ARRAY := 38
const _SHORT_STRING := 64
const _UTF8_CHUNK := 4096
const _64_BIT_TYPES := [TYPE_INT, TYPE_FLOAT, TYPE_VECTOR2, TYPE_RECT2, TYPE_VECTOR3, TYPE_TRANSFORM2D, TYPE_VECTOR4, TYPE_PLANE, TYPE_QUATERNION, TYPE_AABB, TYPE_BASIS, TYPE_TRANSFORM3D, TYPE_PROJECTION, TYPE_PACKED_VECTOR2_ARRAY, TYPE_PACKED_VECTOR3_ARRAY, _PACKED_VECTOR4_ARRAY]

static var _fixed_words: PackedInt32Array = _words_by_type({TYPE_NIL: 0, TYPE_BOOL: 4, TYPE_INT: 4, TYPE_FLOAT: 4, TYPE_VECTOR2: 8, TYPE_VECTOR2I: 8, TYPE_RECT2: 16, TYPE_RECT2I: 16, TYPE_VECTOR3: 12, TYPE_VECTOR3I: 12, TYPE_TRANSFORM2D: 24, TYPE_VECTOR4: 16, TYPE_VECTOR4I: 16, TYPE_PLANE: 16, TYPE_QUATERNION: 16, TYPE_AABB: 24, TYPE_BASIS: 36, TYPE_TRANSFORM3D: 48, TYPE_PROJECTION: 64, TYPE_COLOR: 16, TYPE_RID: 8, TYPE_CALLABLE: 0})
static var _element_words: PackedInt32Array = _words_by_type({TYPE_PACKED_INT32_ARRAY: 4, TYPE_PACKED_INT64_ARRAY: 8, TYPE_PACKED_FLOAT32_ARRAY: 4, TYPE_PACKED_FLOAT64_ARRAY: 8, TYPE_PACKED_VECTOR2_ARRAY: 8, TYPE_PACKED_VECTOR3_ARRAY: 12, TYPE_PACKED_COLOR_ARRAY: 16, _PACKED_VECTOR4_ARRAY: 16})
static var _unknown_flags: PackedInt32Array = _unknown_flags_by_type()
static var _format_checked := false
static var _format_known := false


## Returns [code]true[/code] when [param bytes] hold exactly one value as [method @GlobalScope.var_to_bytes] writes it on this Godot version, with no objects and nested at most [param max_depth] levels deep. Strings must be valid UTF-8, and the elements of a typed [Array] or [Dictionary] must have its type
static func is_value(bytes: PackedByteArray, max_depth: int) -> bool:
	if bytes.size() < 4 or bytes.size() % 4:
		return false
	var words := bytes.to_int32_array()
	var size := words.size()
	var index := 0
	var top := 0
	var left := PackedInt64Array([1])
	var types := PackedInt32Array([-1, -1])
	while true:
		if left[top] == 0:
			if top == 0:
				return index == size
			top -= 1
			left.resize(top + 1)
			types.resize(top * 2 + 2)
			continue
		var required: int = types[top * 2 + (left[top] & 1)]
		left[top] -= 1
		if index >= size or top > max_depth:
			return false
		var header: int = words[index]
		var type: int = header & 0xFF
		index += 1
		if header < 0 or type >= TYPE_MAX or header & _unknown_flags[type] or (required >= 0 and type != required):
			return false
		if _fixed_words[type] >= 0:
			index += _fixed_words[type] << (header >> 16 & 1)
			continue
		if type == TYPE_STRING or type == TYPE_STRING_NAME:
			index = _string_end(bytes, words, index)
			if index < 0:
				return false
			continue
		match type:
			TYPE_SIGNAL:
				index = _string_end(bytes, words, index)
				if index >= 0:
					index += 2
			TYPE_NODE_PATH:
				if index + 3 > size or words[index] >= 0 or words[index + 1] < 0 or words[index + 2] & ~1:
					return false
				index = _strings_end(bytes, words, index + 3, (words[index] & 0x7FFFFFFF) + words[index + 1])
			TYPE_PACKED_STRING_ARRAY:
				if index >= size:
					return false
				index = _strings_end(bytes, words, index + 1, words[index])
			TYPE_PACKED_BYTE_ARRAY:
				if index >= size or words[index] < 0:
					return false
				index += 1 + ((words[index] + 3) >> 2)
			TYPE_ARRAY, TYPE_DICTIONARY:
				var first := _container_type(bytes, words, index, header >> 16 & 0b11)
				var second := first
				if type == TYPE_DICTIONARY:
					second = _container_type(bytes, words, first.y, header >> 18 & 0b11)
				index = second.y
				if index < 0 or index >= size or words[index] < 0:
					return false
				var count: int = words[index] * (2 if type == TYPE_DICTIONARY else 1)
				index += 1
				if count > size - index:
					return false
				top += 1
				left.append(count)
				types.append(first.x)
				types.append(second.x)
			_:
				if _element_words[type] < 0 or index >= size or words[index] < 0:
					return false
				index += 1 + words[index] * (_element_words[type] << (header >> 16 & 1))
		if index < 0:
			return false
	return false


static func _container_type(bytes: PackedByteArray, words: PackedInt32Array, index: int, kind: int) -> Vector2i:
	if index < 0:
		return Vector2i(0, -1)
	match kind:
		0:
			return Vector2i(-1, index)
		1:
			if index >= words.size() or words[index] <= TYPE_NIL or words[index] == TYPE_OBJECT or words[index] >= TYPE_MAX:
				return Vector2i(0, -1)
			return Vector2i(words[index], index + 1)
		2:
			return Vector2i(TYPE_NIL, _string_end(bytes, words, index))
	return Vector2i(0, -1)


static func _strings_end(bytes: PackedByteArray, words: PackedInt32Array, index: int, count: int) -> int:
	if count < 0 or count > words.size() - index:
		return -1
	for _string: int in count:
		index = _string_end(bytes, words, index)
		if index < 0:
			return -1
	return index


static func _string_end(bytes: PackedByteArray, words: PackedInt32Array, index: int) -> int:
	if index >= words.size() or words[index] < 0:
		return -1
	var length: int = words[index]
	var start := index * 4 + 4
	var end := index + 1 + ((length + 3) >> 2)
	if end > words.size():
		return -1
	if length > _SHORT_STRING:
		return end if _is_utf8(bytes, start, start + length) else -1
	for word: int in range(index + 1, end):
		if words[word] & 0x80808080:
			return end if _utf8_end(bytes, start, start + length, start + length) >= 0 else -1
	return end


static func _is_utf8(bytes: PackedByteArray, from: int, to: int) -> bool:
	var index := from
	while index < to:
		var chunk_end := mini(index + _UTF8_CHUNK, to)
		var chunk := bytes.slice(index, chunk_end)
		var latin1 := chunk.get_string_from_ascii()
		if latin1.length() == chunk.size() and latin1.to_utf8_buffer().size() == chunk.size():
			index = chunk_end
		else:
			index = _utf8_end(bytes, index, chunk_end, to)
			if index < 0:
				return false
	return true


static func _utf8_end(bytes: PackedByteArray, index: int, stop: int, to: int) -> int:
	while index < stop:
		var lead: int = bytes[index]
		index += 1
		if lead < 0x80:
			continue
		var extra := 0
		var low := 0x80
		var high := 0xBF
		if lead < 0xC2 or lead > 0xF4:
			return -1
		elif lead < 0xE0:
			extra = 1
		elif lead < 0xF0:
			extra = 2
			low = 0xA0 if lead == 0xE0 else 0x80
			high = 0x9F if lead == 0xED else 0xBF
		else:
			extra = 3
			low = 0x90 if lead == 0xF0 else 0x80
			high = 0x8F if lead == 0xF4 else 0xBF
		if index + extra > to or bytes[index] < low or bytes[index] > high:
			return -1
		for next: int in range(index + 1, index + extra):
			if bytes[next] & 0xC0 != 0x80:
				return -1
		index += extra
	return index


## Returns [code]false[/code] when this Godot version writes values in a way [method is_value] doesn't know, so it would turn down a value that [method @GlobalScope.var_to_bytes] wrote. It checks one value of every kind once, the first time it is called
static func knows_format() -> bool:
	if not _format_checked:
		_format_checked = true
		_format_known = TYPE_MAX <= _PACKED_VECTOR4_ARRAY + 1 and _samples().all(func(value: Variant) -> bool: return is_value(var_to_bytes(value), 2))
	return _format_known


static func _samples() -> Array:
	var samples: Array = [null, true, 1, 1 << 40, 1.5, 0.1, "é", "x".repeat(_SHORT_STRING + 1), &"name", NodePath("/root/node:property"), Vector2(1, 2), Vector2i(1, 2), Rect2(), Rect2i(), Vector3(), Vector3i(), Transform2D(), Vector4(), Vector4i(), Plane(), Quaternion(), AABB(), Basis(), Transform3D(), Projection(), Color(), RID(), Callable(), Signal(),
		PackedByteArray([1]), PackedInt32Array([1]), PackedInt64Array([1]), PackedFloat32Array([1]), PackedFloat64Array([1]), PackedStringArray(["a"]), PackedVector2Array([Vector2()]), PackedVector3Array([Vector3()]), PackedColorArray([Color()]),
		[1, ["a"]], {"a": {1: null}}, Array([1], TYPE_INT, &"", null), Array([null], TYPE_OBJECT, &"Node", null)]
	var version: int = Engine.get_version_info().hex
	if version >= 0x040300:
		samples.append(str_to_var("PackedVector4Array(1, 2, 3, 4)"))
	if version >= 0x040400:
		samples.append(str_to_var("Dictionary[int, String]({1: \"a\"})"))
		samples.append(str_to_var("Dictionary[String, Node]({\"a\": null})"))
	return samples


static func _words_by_type(sizes: Dictionary) -> PackedInt32Array:
	var words := PackedInt32Array()
	words.resize(TYPE_MAX)
	words.fill(-1)
	for type: int in sizes:
		if type < TYPE_MAX:
			words[type] = int(sizes[type]) >> 2
	return words


static func _unknown_flags_by_type() -> PackedInt32Array:
	var version: int = Engine.get_version_info().hex
	var flags := PackedInt32Array()
	flags.resize(TYPE_MAX)
	for type: int in TYPE_MAX:
		var known := 0
		if type in _64_BIT_TYPES:
			known = 1 << 16
		elif type == TYPE_ARRAY and version >= 0x040300:
			known = 0b11 << 16
		elif type == TYPE_DICTIONARY and version >= 0x040400:
			known = 0b1111 << 16
		flags[type] = 0x7FFFFF00 & ~known
	return flags
