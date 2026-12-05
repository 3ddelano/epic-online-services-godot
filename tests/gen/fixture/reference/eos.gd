## The low-level API, see [enum Result].
class_name EOS
extends RefCounted

enum Result { Success = 0 }

## Whether [param code] is [constant Result.Success].
static func is_success(code: int) -> bool:
	return code == 0


class Widgets:
	const Size = 1
