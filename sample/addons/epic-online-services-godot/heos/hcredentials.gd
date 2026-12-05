## Credentials required by Epic Online Services. Get these values from the [url=https://dev.epicgames.com/portal/en-US/]Dev Portal[/url].[br]
## [method HPlatform.setup_eos_async] reads them from the [code]eosg/credentials/*[/code] Project Settings when no [HCredentials] is passed. See [method from_project_settings]
class_name HCredentials
extends RefCounted


## The Project Settings section the plugin adds the credentials to, one setting per member, like [code]eosg/credentials/product_id[/code]
const PROJECT_SETTINGS_PREFIX := "eosg/credentials/"



## Game name (max 64 characters)[br]Eg. "My Awesome Game"
var product_name: String

## Game version[br]Eg. "1.0"
var product_version: String

## Product ID of the game, provided by Epic Games
var product_id: String

## Sandbox ID of the game, provided by Epic Games
var sandbox_id: String

## Deployment ID of the game, provided by Epic Games
var deployment_id: String

## Client ID to use for the game, provided by Epic Games
var client_id: String

## Client Secret to use for the game, provided by Epic Games
var client_secret: String

## 256-bit encryption key in hexadecimal format (64 hex characters). EOS encrypts cloud saves with it, so keep it the same for every release. Optional, but without it the SDK provides no Player Data Storage or Title Storage, and every [HStorage] call fails with [code]EOS.Result.NotConfigured[/code]
var encryption_key: String


## Returns the credentials stored in the [code]eosg/credentials/*[/code] Project Settings.[br]
## An empty product name uses [code]application/config/name[/code], and an empty product version uses [code]application/config/version[/code], or [code]"1.0"[/code] when that is empty too.[br]
## Project Settings are exported with the game, so the client secret and encryption key end up in the exported game, as they do when set in a script.
static func from_project_settings() -> HCredentials:
	var creds := HCredentials.new()
	for key: String in ["product_name", "product_version", "product_id", "sandbox_id", "deployment_id", "client_id", "client_secret", "encryption_key"]:
		creds.set(key, str(ProjectSettings.get_setting(PROJECT_SETTINGS_PREFIX + key, "")).strip_edges())
	if not creds.product_name:
		creds.product_name = str(ProjectSettings.get_setting("application/config/name", ""))
	if not creds.product_version:
		creds.product_version = str(ProjectSettings.get_setting("application/config/version", ""))
	if not creds.product_version:
		creds.product_version = "1.0"
	return creds


func _to_string() -> String:
	return preload("res://addons/epic-online-services-godot/object_string.gd").describe(self, "HCredentials", PackedStringArray(["client_secret", "encryption_key"]))
