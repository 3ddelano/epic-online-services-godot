# Copyright (c) 2023-present Delano Lourenco
# https://github.com/3ddelano/epic-online-services-godot/
# MIT License
@tool
extends EditorExportPlugin

#region Constants

const CLIENT_ID_OPTION := "epic_online_services/client_id"
const PLIST_CONTENT_OPTION := "application/additional_plist_content"

#endregion


#region Built-in methods

func _get_name() -> String:
	return "Epic Online Services Godot 4.2+ (EOSG)"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform.get_os_name() == "iOS"


func _get_export_options(platform: EditorExportPlatform) -> Array[Dictionary]:
	if not _supports_platform(platform):
		return []
	return [{
		option = {name = CLIENT_ID_OPTION, type = TYPE_STRING},
		default_value = "",
	}]


func _get_export_option_warning(platform: EditorExportPlatform, option: String) -> String:
	if option == CLIENT_ID_OPTION and _client_id().is_empty():
		return "Set the Client ID of your EOS product. Account Portal sign-in returns to the game through the eos.<client id> URL scheme."
	if option == PLIST_CONTENT_OPTION and _has_own_url_types():
		return "This adds its own CFBundleURLTypes, so EOSG doesn't add the eos.<client id> URL scheme. Add it to your CFBundleURLSchemes."
	return ""


func _export_begin(features: PackedStringArray, is_debug: bool, path: String, flags: int) -> void:
	if not features.has("ios"):
		return
	if _client_id().is_empty():
		push_warning("EOSG iOS export: %s is empty, so the eos.<client id> URL scheme isn't added." % CLIENT_ID_OPTION)
		return
	if _has_own_url_types():
		push_warning("EOSG iOS export: %s has its own CFBundleURLTypes, so the eos.<client id> URL scheme isn't added. Add it to your CFBundleURLSchemes." % PLIST_CONTENT_OPTION)
		return
	add_ios_plist_content(_url_types_plist())

#endregion


#region Private methods

func _client_id() -> String:
	return str(get_option(CLIENT_ID_OPTION)).strip_edges()


func _has_own_url_types() -> bool:
	return str(get_option(PLIST_CONTENT_OPTION)).contains("CFBundleURLTypes")


func _url_types_plist() -> String:
	var scheme := "eos." + _client_id().to_lower()
	return "<key>CFBundleURLTypes</key>\n<array>\n\t<dict>\n\t\t<key>CFBundleURLName</key>\n\t\t<string>%s</string>\n\t\t<key>CFBundleURLSchemes</key>\n\t\t<array>\n\t\t\t<string>%s</string>\n\t\t</array>\n\t</dict>\n</array>\n" % [scheme.xml_escape(), scheme.xml_escape()]

#endregion
