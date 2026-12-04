extends SceneTree


func _initialize() -> void:
	for file in DirAccess.get_files_at("res://snippets"):
		if not file.ends_with(".gd"):
			continue
		var script: Script = ResourceLoader.load("res://snippets/" + file, "", ResourceLoader.CACHE_MODE_IGNORE)
		if script == null or not script.can_instantiate():
			print("SNIPPET FAIL %s" % file.get_basename())
	print("SNIPPETS DONE")
	quit()
