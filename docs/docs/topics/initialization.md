import ReactPlayer from 'react-player'

# Initialization

The `HPlatform` autoload sets up EOS: it initializes the SDK and creates the platform, which every other call needs. This page covers the credentials, the options and the setup for each platform. For the shortest path from a new project to a logged in player, see [Getting started](../getting-started.md).

Check out the below video for a quick walkthrough.

<ReactPlayer controls url='https://www.youtube.com/watch?v=ENyvF4yVjKg' />

<br></br>

1. You will need the following from the EOS Developer Portal:
- `PRODUCT_ID`
- `SANDBOX_ID`
- `DEPLOYMENT_ID`
- `CLIENT_ID`
- `CLIENT_SECRET`

2. You also need to provide these values yourself:
- `PRODUCT_NAME` - A name chosen by you for the project
- `PRODUCT_VERSION` - A version chosen by you for the project
- `ENCRYPTION_KEY` - A random 64 character long string

## Credentials in Project Settings

The plugin adds these settings under **Project > Project Settings > General > Eosg > Credentials**:

| Setting | Value |
| --- | --- |
| `eosg/credentials/product_name` | `PRODUCT_NAME`. Empty uses `application/config/name` |
| `eosg/credentials/product_version` | `PRODUCT_VERSION`. Empty uses `application/config/version`, or `1.0` |
| `eosg/credentials/product_id` | `PRODUCT_ID` |
| `eosg/credentials/sandbox_id` | `SANDBOX_ID` |
| `eosg/credentials/deployment_id` | `DEPLOYMENT_ID` |
| `eosg/credentials/client_id` | `CLIENT_ID` |
| `eosg/credentials/client_secret` | `CLIENT_SECRET` |
| `eosg/credentials/encryption_key` | `ENCRYPTION_KEY`. Needed for cloud saves (`HStorage`) |

Fill them in, then call `HPlatform.setup_eos_async()` without arguments. It initializes the SDK and creates the platform with those values:

```gdscript
extends Node

func _ready() -> void:
	if not await HPlatform.setup_eos_async():
		printerr("Failed to set up EOS: ", EOS.result_str(HPlatform.last_result))
		return
	await HAuth.login_auto_async("DISPLAY_NAME_HERE")
```

Called without arguments, `setup_eos_async()` fails with `EOS.Result.InvalidParameters` when the product, sandbox, deployment or client id or the client secret setting is empty. To read the credentials from somewhere else (an `.env` file, like the sample project, or your own config), build an `HCredentials` and pass it: `await HPlatform.setup_eos_async(credentials)`. `HCredentials.from_project_settings()` returns the values of the settings above. With `HCredentials`, an empty `product_name`, product, sandbox, deployment or client id or client secret also fails with `InvalidParameters`, without trying to create the platform.

The platform is created once per run. A second `setup_eos_async()` or `create_platform_async()` fails at once with `EOS.Result.AlreadyConfigured`, even with the same credentials, and the first platform stays in use with its settings. If your game can reach the setup code twice (a main scene that is reloaded), check `HPlatform.is_ready()` first. Initializing and creating are retried a few times only when the failure may go away (`HPlatform.INITIALIZE_RETRY_COUNT`, `HPlatform.CREATE_RETRY_COUNT`).

The editor hides the client secret and encryption key in the Project Settings dialog, but they are stored as plain text in `project.godot` and are exported with the game, like any value set in a script. Every EOS game ships its client credentials; set up the client policy in the Developer Portal to allow only what the game needs. A [dedicated server](./dedicated-servers.md) uses a client of its own, which is never shipped. The [Glossary](../glossary.md) explains the product, sandbox, deployment and client.

## Initialization with options

To set the initialize and create options yourself, use `HPlatform.initialize_async()` and `HPlatform.create_platform_async()`. At the start of your game, or when you want to initialize EOS, use the following script:

```gdscript
extends Node

func _ready() -> void:
	# This will control which logs you get from EOSG
	HLog.log_level = HLog.LogLevel.INFO

	var init_opts := EOS.Platform.InitializeOptions.new()
	init_opts.product_name = "PRODUCT_NAME_HERE" # Change this
	init_opts.product_version = "PRODUCT_VERSION_HERE" # Change this

	var create_opts := EOS.Platform.CreateOptions.new()
	create_opts.product_id = "PRODUCT_ID_HERE" # Change this
	create_opts.sandbox_id = "SANDBOX_ID_HERE" # Change this
	create_opts.deployment_id = "DEPLOYMENT_ID_HERE" # Change this
	create_opts.client_id = "CLIENT_ID_HERE" # Change this
	create_opts.client_secret = "CLIENT_SECRET_HERE" # Change this
	create_opts.encryption_key = "ENCRYPTION_KEY_HERE" # Change this

	# Enable Social Overlay on Windows
	if OS.get_name() == "Windows":
		create_opts.flags = EOS.Platform.PlatformFlags.WindowsEnableOverlayOpengl

	# Initialize the SDK
	if not await HPlatform.initialize_async(init_opts):
		printerr("Failed to initialize EOS SDK: ", EOS.result_str(HPlatform.last_result))
		return
	
	# Create platform
	var create_success := await HPlatform.create_platform_async(create_opts)
	if not create_success:
		printerr("Failed to create EOS Platform")
		return

	# Setup Logs from EOS
	HPlatform.log_msg.connect(_on_eos_log_msg)
	# This will control which logs you get from EOS SDK
	if not HPlatform.set_eos_log_level(EOS.Logging.LogCategory.AllCategories, EOS.Logging.LogLevel.Info):
		printerr("Failed to set logging level")
		return

	HAuth.logged_in.connect(_on_logged_in)

	# During development use the devauth tool to login
	HAuth.login_devtool_async("localhost:4545", "CREDENTIAL_NAME_HERE")

	# Login without any credentials. The same Product User ID is reused on this device
	# await HAuth.login_anonymous_async("DISPLAY_NAME_HERE")

	# Or let HAuth pick: the stored Epic login, then the Epic Account Portal (anonymous on mobile)
	# await HAuth.login_auto_async("DISPLAY_NAME_HERE")


func _on_logged_in():
	print("Logged in successfully: product_user_id=%s" % HAuth.product_user_id)

# This method is called when we get a log message from EOS SDK
func _on_eos_log_msg(msg: HLogMessage) -> void:
	print("SDK %s | %s" % [msg.category, msg.message])
```

## Checking the setup and login state

- `HPlatform.is_ready()` is `true` once `setup_eos_async()` or `create_platform_async()` created the platform, and `false` again after `EOS.Platform.PlatformInterface.release()` or `shutdown()`. `H*` calls then fail with `NotConfigured`.
- `HAuth.is_logged_in()` is `true` while a user is logged in to Epic Game Services, which lobbies, sessions, P2P, stats and achievements need. It is `false` again after the platform is released.
- `HAuth.has_epic_account()` is `true` when that user also has an Epic account. Friends, presence and user info need one; an anonymous login has none.
- `HPlatform.is_interface_available(interface_name)` is `true` when the platform provides an EOS interface, named as in `EOS` (`"Mods"`, `"AntiCheatClient"`, `"Lobby"`, ...). Some exist only on some platforms or setups: Mods only on Windows and macOS, the anti-cheat client only in a game started through the Easy Anti-Cheat bootstrapper. Calling a missing interface prints an engine error, so check first and hide the feature:

```gdscript
@export var mods_button: Button


func _ready() -> void:
	await HPlatform.setup_eos_async()
	mods_button.visible = HPlatform.is_interface_available("Mods")
```

  An available interface can still fail its calls, for example when the feature isn't set up in the Developer Portal. `EOS.Platform.PlatformInterface.get_interface_availability()` returns the whole list as a Dictionary.

`HAuth.product_user_id` and `HAuth.epic_account_id` are the same values as `EOSGRuntime.local_product_user_id` and `EOSGRuntime.local_epic_account_id`, so they also follow logins and logouts made with `EOS.Connect` or `EOS.Auth` directly.

The low-level Options fields that mean the local player, such as `local_user_id`, default to `EOS.get_local_product_user_id()` or `EOS.get_local_epic_account_id()` when the Options object is made. These return the `EOSGRuntime` values, and in a `--script` run without the autoload, the one user logged in through `EOS.Connect` or `EOS.Auth`.

## Handling failures and logs

The `H*` autoloads return `false`, `null` or an empty array when a call fails, store the reason in `last_result`, and emit `HPlatform.operation_failed`. See [Error handling](./error-handling.md). [Logging](./logging.md) covers `HLog.log_level` for the plugin's log and `HPlatform.set_eos_log_level()` and `HPlatform.log_msg` for the SDK's.

## Application and network status

EOS needs to know when the game is suspended and whether it can reach the internet.

- On Android and iOS, `EOSGRuntime` sets the application status to `BackgroundSuspended` when the OS pauses the game and back to `Foreground` when it resumes. Set `EOSGRuntime.handle_application_status = false` to call `EOS.Platform.PlatformInterface.set_application_status()` yourself. Desktop games stay in `Foreground`.
- `HPlatform.set_network_status(status)` tells EOS whether the game is online. Desktop platforms start `Online`. While the status is `Offline` or `Disabled`, calls that need the backend wait for `Online` and fail with `EOS.Result.TimedOut` after `HPlatform.task_network_timeout_seconds` (30 seconds by default). Set `task_network_timeout_seconds` before `setup_eos_async()`: it is read when the platform is created, so a later change has no effect. `HPlatform.get_network_status()` returns the current status.

```gdscript
func _on_connection_lost() -> void:
	HPlatform.set_network_status(EOS.Platform.NetworkStatus.Offline)


func _on_connection_restored() -> void:
	HPlatform.set_network_status(EOS.Platform.NetworkStatus.Online)
```

## Initialization on Windows

On Windows, the Account Portal login (`HAuth.login_account_portal_async()`, and `HAuth.login_auto_async()` when it opens the Account Portal), logins with an external account through Epic Account Services, and the [social overlay](./overlay.md) need the EOS overlay. The EOS redistributable installs and updates it, and the game has to be started through the EOS bootstrapper, which makes sure the redistributable is installed. A game started from the Epic Games Launcher or the Epic Games Store already has it. The anonymous login and the Epic Game Services features don't need it.

### Bootstrapping Godot with EOS for Windows

Follow Epic's [Redistributable Installer](https://dev.epicgames.com/docs/epic-online-services/accounts-and-social/crossplay/redistributable-installer) guide and also see the below steps.

A sample of the generated `.ini` file for the Godot Editor is shown below (during game development):
```
ApplicationPath=APPLICATION_PATH_HERE
WorkingDirectory=
WaitForExit=0
NoOperation=0
```

In the above `.ini` file, the `APPLICATION_PATH_HERE` can either be the path to your Godot Editor executable (Eg. `Godot_v4.2.0-stable_win64.exe`) when you are in development or the path to the exported game (Eg. `MyAmazingGame.exe`)

## Initialization on Android

The plugin supports Android on Godot 4.5 or newer. You can open a project in the **Godot Android editor** and edit scripts that use EOSG without installing a build template.

To use EOS on the device, run a **Gradle export**. The editor's Play button runs the game inside the editor app, which lacks the Java code that calls `EOSSDK.init`. In that app, initializing EOS returns `EOS.Result.AndroidJavaVMNotStored`.

To export for Android:

1. In Godot, use **Project > Install Android Build Template**. This creates the Gradle project in `res://android/build`.
2. In **Project > Export**, add an Android preset. Under **Epic Online Services**, set **Client ID** to your product's Client ID from the [EOS Developer Portal](https://dev.epicgames.com/portal).
3. Export the project.

The plugin's export plugin sets up the Gradle build for the EOS SDK on every Android export:

- It turns on **Use Gradle Build**, which the EOS SDK needs.
- It adds the EOS SDK library (`bin/android/eossdk-StaticSTDC-release.aar`) and the AndroidX libraries it depends on.
- It turns on core library desugaring in `res://android/build/build.gradle`, which the EOS SDK requires.
- It adds the `eos_login_protocol_scheme` string (`eos.<client id>`), so Account Portal sign-in can return to your game.
- It adds a small Godot Android plugin, `EOSGAndroidPlugin.java`, that loads the EOS SDK library and calls `EOSSDK.init` when the app starts.
- It adds the `INTERNET`, `ACCESS_NETWORK_STATE` and `ACCESS_WIFI_STATE` permissions.

If your Android build template still has the manual EOS setup from an older version of the plugin, the export stops with an error. Delete the `res://android` folder and install the Android build template again.

### Storage directories

On Android, `EOS.Platform.InitializeOptions` has two extra fields that are passed to the SDK as `EOS_Android_InitializeOptions`. Leave them empty to let the SDK pick its default directories.

```gdscript
init_opts.android_internal_directory = OS.get_user_data_dir()
init_opts.android_external_directory = ""
```

Both fields are ignored on other platforms.


## Initialization on iOS

Export the project from Godot editor for iOS target. **You might get a build error during this process, ignore it.** Open the generated iOS project in XCode and build the project. The build should be successful. EOSG has support for `iOS arm64 device` and `iOS arm64 simulator`.

In **Project > Export**, set **Client ID** under **Epic Online Services** in the iOS preset to your product's Client ID from the [EOS Developer Portal](https://dev.epicgames.com/portal). The export adds the `eos.<client id>` URL scheme for the Account Portal login to the app's `Info.plist`; see [Exporting on iOS](./exporting.md#ios).

## Reference

- [HPlatform](../heos/hplatform.md), [HCredentials](../heos/hcredentials.md), [HLog](../heos/hlog.md) and [HLogMessage](../heos/hlogmessage.md)
- The [Platform](../api/platform.md) and [Logging](../api/logging.md) interfaces of the low-level API
