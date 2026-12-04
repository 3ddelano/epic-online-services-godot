@tool
extends EditorExportPlugin

#region Constants

const CLIENT_ID_OPTION := "epic_online_services/client_id"
const EOS_SDK_AAR := "bin/android/eossdk-StaticSTDC-release.aar"
const JAVA_PLUGIN := "android/EOSGAndroidPlugin.java"
const JAVA_PLUGIN_CLASS := "com.godot.game.EOSGAndroidPlugin"
const RESOURCE_FILE := "res/values/eosg.xml"
const MIN_SDK := 23
const DESUGAR_LIBRARY := "com.android.tools:desugar_jdk_libs:2.0.3"
const DEPENDENCIES: PackedStringArray = [
	"androidx.appcompat:appcompat:1.5.1",
	"androidx.constraintlayout:constraintlayout:2.1.4",
	"androidx.security:security-crypto:1.0.0",
	"androidx.browser:browser:1.4.0",
	"androidx.webkit:webkit:1.7.0",
]
const PERMISSIONS: PackedStringArray = [
	"android.permission.INTERNET",
	"android.permission.ACCESS_NETWORK_STATE",
	"android.permission.ACCESS_WIFI_STATE",
]
const MANUAL_SETUP_MARKERS: PackedStringArray = ["eossdk-StaticSTDC-release.aar", "EOSSDK.init"]

#endregion


#region Built-in methods

func _get_name() -> String:
	return "EOSG Android"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform.get_os_name() == "Android"


func _get_export_options(platform: EditorExportPlatform) -> Array[Dictionary]:
	if not _supports_platform(platform):
		return []
	return [{
		option = {name = CLIENT_ID_OPTION, type = TYPE_STRING},
		default_value = "",
	}]


func _get_export_options_overrides(platform: EditorExportPlatform) -> Dictionary:
	if not _supports_platform(platform):
		return {}
	return {"gradle_build/use_gradle_build": true}


func _get_export_option_warning(platform: EditorExportPlatform, option: String) -> String:
	if option == CLIENT_ID_OPTION and _client_id().is_empty():
		return "Set the Client ID of your EOS product. Account Portal sign-in returns to the game through the eos.<client id> URL scheme."
	if option == "gradle_build/min_sdk":
		var min_sdk := str(get_option("gradle_build/min_sdk"))
		if min_sdk.is_valid_int() and min_sdk.to_int() < MIN_SDK:
			return "The EOS Android SDK needs a minimum SDK of %d or higher." % MIN_SDK
	return ""


func _get_android_libraries(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
	return [_addon_path(EOS_SDK_AAR)]


func _get_android_dependencies(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
	return DEPENDENCIES


func _get_android_manifest_element_contents(platform: EditorExportPlatform, debug: bool) -> String:
	var lines := PackedStringArray()
	for permission in PERMISSIONS:
		lines.append('<uses-permission android:name="%s" />' % permission)
	return "\n".join(lines)


func _get_android_manifest_application_element_contents(platform: EditorExportPlatform, debug: bool) -> String:
	return '<meta-data android:name="org.godotengine.plugin.v2.EOSG" android:value="%s" />' % JAVA_PLUGIN_CLASS


func _export_begin(features: PackedStringArray, is_debug: bool, path: String, flags: int) -> void:
	if not features.has("android"):
		return
	var build_dir := _build_dir()
	if not FileAccess.file_exists(build_dir.path_join("build.gradle")):
		_fail("No Android build template in %s. Use Project > Install Android Build Template, then export again." % build_dir)
		return
	var java_dir := _java_dir(build_dir)
	if java_dir.is_empty():
		_fail("GodotApp.java was not found under %s/src. Reinstall the Android build template." % build_dir)
		return
	if _has_manual_setup(build_dir, java_dir):
		_fail("%s still has the manual EOS setup from an older EOSG version, which the EOSG export plugin now does for you. Delete %s and reinstall the Android build template." % [build_dir, build_dir.get_base_dir()])
		return
	if not _enable_desugaring(build_dir.path_join("build.gradle")):
		return
	_write_text(build_dir.path_join(RESOURCE_FILE), _resource_xml())
	_write_text(java_dir.path_join(JAVA_PLUGIN.get_file()), FileAccess.get_file_as_string(_addon_path(JAVA_PLUGIN)))

#endregion


#region Private methods

func _addon_path(relative: String) -> String:
	return (get_script() as Script).resource_path.get_base_dir().path_join(relative)


func _client_id() -> String:
	return str(get_option(CLIENT_ID_OPTION)).strip_edges()


func _build_dir() -> String:
	var custom := str(get_option("gradle_build/gradle_build_directory")).strip_edges()
	return custom.path_join("build") if custom != "" else "res://android/build"


func _java_dir(build_dir: String) -> String:
	for dir in ["src/main/java/com/godot/game", "src/com/godot/game"]:
		if FileAccess.file_exists(build_dir.path_join(dir).path_join("GodotApp.java")):
			return build_dir.path_join(dir)
	return ""


func _has_manual_setup(build_dir: String, java_dir: String) -> bool:
	var text := FileAccess.get_file_as_string(build_dir.path_join("build.gradle")) + FileAccess.get_file_as_string(java_dir.path_join("GodotApp.java"))
	for marker in MANUAL_SETUP_MARKERS:
		if text.contains(marker):
			return true
	return false


func _enable_desugaring(gradle_path: String) -> bool:
	var text := FileAccess.get_file_as_string(gradle_path)
	var patched := text
	if not patched.contains("coreLibraryDesugaringEnabled"):
		patched = _insert_after_line(patched, "compileOptions {", "        coreLibraryDesugaringEnabled true")
	if not patched.contains("coreLibraryDesugaring "):
		patched = _insert_after_line(patched, "\ndependencies {", "    coreLibraryDesugaring \"%s\"" % DESUGAR_LIBRARY)
	if patched.is_empty():
		_fail("Could not turn on core library desugaring in %s. Add coreLibraryDesugaringEnabled true to compileOptions and coreLibraryDesugaring \"%s\" to dependencies." % [gradle_path, DESUGAR_LIBRARY])
		return false
	if patched != text:
		_write_text(gradle_path, patched)
	return true


func _insert_after_line(text: String, anchor: String, line: String) -> String:
	if text.is_empty():
		return ""
	var at := text.find(anchor)
	if at == -1:
		return ""
	var end := text.find("\n", at + anchor.length())
	if end == -1:
		return ""
	return text.insert(end + 1, line + "\n")


func _resource_xml() -> String:
	var scheme := "eos." + _client_id().to_lower()
	return '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n\t<string name="eos_login_protocol_scheme" translatable="false">%s</string>\n</resources>\n' % scheme.xml_escape()


func _write_text(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_fail("Could not write %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return
	file.store_string(text)


func _fail(message: String) -> void:
	push_error("EOSG Android export: " + message)

#endregion
