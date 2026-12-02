class PresenceModificationSetDataOptions extends BaseClass:
	func _init():
		super._init("PresenceModificationSetDataOptions")

	## Array[Dictionary] {key: String, value: String}
	var records: Array[Dictionary]

class PresenceModificationDeleteDataOptions extends BaseClass:
	func _init():
		super._init("PresenceModificationDeleteDataOptions")

	## Array of String
	var records: Array

class PresenceModificationSetJoinInfoOptions extends BaseClass:
	func _init():
		super._init("PresenceModificationSetJoinInfoOptions")

	var join_info: String

class PresenceModificationSetRawRichTextOptions extends BaseClass:
	func _init():
		super._init("PresenceModificationSetRawRichTextOptions")

	var rich_text: String

class PresenceModificationSetStatusOptions extends BaseClass:
	func _init():
		super._init("PresenceModificationSetStatusOptions")

	var status: int

class PresenceInterface:
