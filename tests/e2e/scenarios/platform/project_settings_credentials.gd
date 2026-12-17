extends "../../scenario.gd"

const TITLE := "A game sets up the platform from the credentials in its Project Settings"
const PLAYERS := {"player": "device"}
const SIGN_IN := false
const COVERS := ["HCredentials.from_project_settings", "HPlatform.setup_eos_async"]
const KEYS: Array[String] = ["product_id", "sandbox_id", "deployment_id", "client_id", "client_secret", "encryption_key"]


func player() -> void:
	given("the Project Settings hold no credentials")
	var empty: HCredentials = HCredentials.from_project_settings()
	then("from_project_settings returns empty ids", empty.product_id == "" and empty.client_id == "" and empty.client_secret == "")
	then_equal("the product name falls back to the application's name", empty.product_name, str(ProjectSettings.get_setting("application/config/name", "")))
	then("the product version is never empty", empty.product_version != "")

	when("the credentials are put in the eosg/credentials Project Settings, with spaces around them")
	var creds: HCredentials = credentials()
	for key: String in KEYS:
		ProjectSettings.set_setting(HCredentials.PROJECT_SETTINGS_PREFIX + key, "  %s " % str(creds.get(key)))
	ProjectSettings.set_setting(HCredentials.PROJECT_SETTINGS_PREFIX + "product_name", "eosg-e2e")
	var stored: HCredentials = HCredentials.from_project_settings()
	var same := true
	for key: String in KEYS:
		same = same and stored.get(key) == creds.get(key)
	then("from_project_settings returns them trimmed", same)
	then_equal("the product name is the stored one", stored.product_name, "eosg-e2e")
	then("printing the credentials hides the client secret and the encryption key", not str(stored).contains(creds.client_secret) and not str(stored).contains(creds.encryption_key))

	when("the game calls setup_eos_async without credentials")
	then_done("setup_eos_async returns true", await HPlatform.setup_eos_async(), HPlatform)
	then("the platform is ready", HPlatform.is_ready())

	when("a player signs in")
	then_done("the player is signed in", await sign_in(), HAuth)
	then_done("cloud storage works, so the encryption key was used", await HStorage.exists_async(tag + "-none.dat") or HStorage.last_result == EOS.Result.Success, HStorage)
