---
title: Platform
---

# Platform

GDScript: `EOS.Platform`. C#: `EOSG.Platform`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HPlatform](../heos/hplatform.md). Classes: [EOS](./eos.md), [EOSGRuntime](./eosgruntime.md), [IEOS](./ieos.md), [EOSGRequest](./eosgrequest.md). Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md).

On failure only `result_code` is set reliably: the other keys can be missing or null, or hold what the request sent, so read them only when it is `EOS.Result.Success`, unless their description says they are set on failure.

## Enums

### ApplicationStatus

SDK: [EOS_EApplicationStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-e-application-status)

| Name | Value |
| --- | --- |
| `BackgroundConstrained` | 0 |
| `BackgroundUnconstrained` | 1 |
| `BackgroundSuspended` | 2 |
| `Foreground` | 3 |

### DesktopCrossplayStatus

SDK: [EOS_EDesktopCrossplayStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-e-desktop-crossplay-status)

| Name | Value |
| --- | --- |
| `OK` | 0 |
| `ApplicationNotBootstrapped` | 1 |
| `ServiceNotInstalled` | 2 |
| `ServiceStartFailed` | 3 |
| `ServiceNotRunning` | 4 |
| `OverlayDisabled` | 5 |
| `OverlayNotInstalled` | 6 |
| `OverlayTrustCheckFailed` | 7 |
| `OverlayLoadFailed` | 8 |

### NetworkStatus

SDK: [EOS_ENetworkStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-e-network-status)

| Name | Value |
| --- | --- |
| `Disabled` | 0 |
| `Offline` | 1 |
| `Online` | 2 |

### RTCBackgroundMode

SDK: [EOS_ERTCBackgroundMode](https://dev.epicgames.com/docs/api-ref/enums/eos-ertc-background-mode)

| Name | Value |
| --- | --- |
| `LeaveRooms` | 0 |
| `KeepRoomsAlive` | 1 |

### PlatformFlags

SDK: bit flags, the `EOS_PF_*` defines

| Name | Value |
| --- | --- |
| `None` | 0 |
| `LoadingInEditor` | 1 |
| `DisableOverlay` | 2 |
| `DisableSocialOverlay` | 4 |
| `Reserved1` | 8 |
| `WindowsEnableOverlayD3D9` | 16 |
| `WindowsEnableOverlayD3D10` | 32 |
| `WindowsEnableOverlayOpengl` | 64 |
| `ConsoleEnableOverlayAutomaticUnloading` | 128 |
| `EnableOverlayDebugLogging` | 256 |

## Functions

### check_for_launcher_and_restart

```gdscript
EOS.Platform.PlatformInterface.check_for_launcher_and_restart() -> Result
```

C#: `Platform.PlatformInterface.CheckForLauncherAndRestart` returns `Result`.

SDK: [EOS_Platform_CheckForLauncherAndRestart](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-check-for-launcher-and-restart)

### create

```gdscript
EOS.Platform.PlatformInterface.create(options: CreateOptions) -> bool
```

C#: `Platform.PlatformInterface.Create`. Hand-written in `scripts/gen/specs/platform.gd`.

Creates the platform with [EOS\_Platform\_Create](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-create) after [`initialize()`](#initialize), and gets every interface. Returns `false` when the SDK could not create it, or when a platform already exists. [`HPlatform.setup_eos_async()`](../heos/hplatform.md#setup_eos_async) calls it for you.

Options: [CreateOptions](#createoptions)

### get_active_country_code

```gdscript
EOS.Platform.PlatformInterface.get_active_country_code(local_user_id: String = EOS.get_local_epic_account_id()) -> Dictionary
```

C#: `Platform.PlatformInterface.GetActiveCountryCode` returns `GetActiveCountryCodeResult`.

SDK: [EOS_Platform_GetActiveCountryCode](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-get-active-country-code)

### get_active_locale_code

```gdscript
EOS.Platform.PlatformInterface.get_active_locale_code(local_user_id: String = EOS.get_local_epic_account_id()) -> Dictionary
```

C#: `Platform.PlatformInterface.GetActiveLocaleCode` returns `GetActiveLocaleCodeResult`.

SDK: [EOS_Platform_GetActiveLocaleCode](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-get-active-locale-code)

### get_application_status

```gdscript
EOS.Platform.PlatformInterface.get_application_status() -> ApplicationStatus
```

C#: `Platform.PlatformInterface.GetApplicationStatus` returns `long`.

SDK: [EOS_Platform_GetApplicationStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-get-application-status)

### get_desktop_crossplay_status

```gdscript
EOS.Platform.PlatformInterface.get_desktop_crossplay_status(options: GetDesktopCrossplayStatusOptions = new()) -> Dictionary
```

C#: `Platform.PlatformInterface.GetDesktopCrossplayStatus` returns `GetDesktopCrossplayStatusResult`.

SDK: [EOS_Platform_GetDesktopCrossplayStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-get-desktop-crossplay-status)

Returns:

| Key | Type |
| --- | --- |
| `result_code` | [Result](./enums.md#result) |
| `desktop_crossplay_status_info` | [Dictionary (EOS_Platform_DesktopCrossplayStatusInfo)](#eos_platform_desktopcrossplaystatusinfo) |

### get_interface_availability

```gdscript
EOS.Platform.PlatformInterface.get_interface_availability() -> Dictionary
```

C#: `Platform.PlatformInterface.GetInterfaceAvailability`. Hand-written in `scripts/gen/specs/platform.gd`.

Whether the SDK gave the plugin each interface, by the interface's name in `EOS` (`"Mods"`, `"AntiCheatClient"`, ...). An interface the platform doesn't provide, such as Mods on Linux, is `false`, and calling it prints an engine error. Every interface is `false` while no platform exists.

### get_network_status

```gdscript
EOS.Platform.PlatformInterface.get_network_status() -> NetworkStatus
```

C#: `Platform.PlatformInterface.GetNetworkStatus` returns `long`.

SDK: [EOS_Platform_GetNetworkStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-get-network-status)

### get_notification_ids

```gdscript
EOS.Platform.PlatformInterface.get_notification_ids() -> Dictionary
```

C#: `Platform.PlatformInterface.GetNotificationIds`. Hand-written in `scripts/gen/specs/platform.gd`.

Ids of the notifications subscribed when the platform was created, by signal name. Pass one to the interface's `remove_notify_*` function to stop that signal. A notification the SDK could not subscribe to is left out, and the Dictionary is empty while no platform exists. It lists only those default subscriptions and doesn't change after creation: an id you removed stays in it, and an id from your own `add_notify_*` call isn't added, so keep those yourself.

### get_override_country_code

```gdscript
EOS.Platform.PlatformInterface.get_override_country_code() -> Dictionary
```

C#: `Platform.PlatformInterface.GetOverrideCountryCode` returns `GetOverrideCountryCodeResult`.

SDK: [EOS_Platform_GetOverrideCountryCode](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-get-override-country-code)

### get_override_locale_code

```gdscript
EOS.Platform.PlatformInterface.get_override_locale_code() -> Dictionary
```

C#: `Platform.PlatformInterface.GetOverrideLocaleCode` returns `GetOverrideLocaleCodeResult`.

SDK: [EOS_Platform_GetOverrideLocaleCode](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-get-override-locale-code)

### initialize

```gdscript
EOS.Platform.PlatformInterface.initialize(options: InitializeOptions) -> Result
```

C#: `Platform.PlatformInterface.Initialize`. Hand-written in `scripts/gen/specs/platform.gd`.

Initializes the SDK with [EOS\_Initialize](https://dev.epicgames.com/docs/api-ref/functions/eos-initialize), once per run before [`create()`](#create), and forwards its log as [`IEOS.logging_interface_log_message`](./ieos.md#logging_interface_log_message).

Options: [InitializeOptions](#initializeoptions)

### is_created

```gdscript
EOS.Platform.PlatformInterface.is_created() -> bool
```

C#: `Platform.PlatformInterface.IsCreated`. Hand-written in `scripts/gen/specs/platform.gd`.

Whether a platform exists: [`create()`](#create) worked and [`release()`](#release) or [`shutdown()`](#shutdown) wasn't called since.

### is_initialized

```gdscript
EOS.Platform.PlatformInterface.is_initialized() -> bool
```

C#: `Platform.PlatformInterface.IsInitialized`. Hand-written in `scripts/gen/specs/platform.gd`.

Whether the SDK is initialized: [`initialize()`](#initialize) worked and [`shutdown()`](#shutdown) wasn't called since.

### release

```gdscript
EOS.Platform.PlatformInterface.release() -> void
```

C#: `Platform.PlatformInterface.Release`. Hand-written in `scripts/gen/specs/platform.gd`.

Releases the platform with [EOS\_Platform\_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-release), stops the P2P packet mediator and drops the interface handles and pending requests. The SDK stays initialized, so [`create()`](#create) can make a new platform.

### set_application_status

```gdscript
EOS.Platform.PlatformInterface.set_application_status(new_status: ApplicationStatus) -> Result
```

C#: `Platform.PlatformInterface.SetApplicationStatus` returns `Result`.

SDK: [EOS_Platform_SetApplicationStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-set-application-status)

### set_network_status

```gdscript
EOS.Platform.PlatformInterface.set_network_status(new_status: NetworkStatus) -> Result
```

C#: `Platform.PlatformInterface.SetNetworkStatus` returns `Result`.

SDK: [EOS_Platform_SetNetworkStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-set-network-status)

### set_override_country_code

```gdscript
EOS.Platform.PlatformInterface.set_override_country_code(new_country_code: String) -> Result
```

C#: `Platform.PlatformInterface.SetOverrideCountryCode` returns `Result`.

SDK: [EOS_Platform_SetOverrideCountryCode](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-set-override-country-code)

### set_override_locale_code

```gdscript
EOS.Platform.PlatformInterface.set_override_locale_code(new_locale_code: String) -> Result
```

C#: `Platform.PlatformInterface.SetOverrideLocaleCode` returns `Result`.

SDK: [EOS_Platform_SetOverrideLocaleCode](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-set-override-locale-code)

### shutdown

```gdscript
EOS.Platform.PlatformInterface.shutdown() -> Result
```

C#: `Platform.PlatformInterface.Shutdown`. Hand-written in `scripts/gen/specs/platform.gd`.

Releases the platform, then shuts the SDK down with [EOS\_Shutdown](https://dev.epicgames.com/docs/api-ref/functions/eos-shutdown). The SDK can't be initialized again in the same run.

## Hand-written SDK calls

These SDK functions have no generated binding; the plugin's own code calls them.

| SDK function | Where |
| --- | --- |
| [EOS_Platform_Release](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-release) | Bound as [`EOS.Platform.PlatformInterface.release()`](#release). |
| [EOS_Platform_Tick](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-tick) | Called by [`IEOS.tick()`](./ieos.md#tick), which the [`EOSGRuntime`](./eosgruntime.md) autoload runs every frame. |

## Classes

Classes that Options fields take.

### InitializeOptions

GDScript: `EOS.Platform.InitializeOptions`. Hand-written in `scripts/gen/specs/platform.gd`.

| Field | Type | Notes |
| --- | --- | --- |
| `product_name` | String | The game's name. Required. |
| `product_version` | String | The game's version, such as `"1.0"`. Required. |
| `android_internal_directory` | String | Android only. Full path of the internal directory the SDK uses. Leave empty to let the SDK choose. |
| `android_external_directory` | String | Android only. Full path of the external directory the SDK uses. Leave empty to let the SDK choose. |

### RTCOptions

GDScript: `EOS.Platform.RTCOptions`. Hand-written in `scripts/gen/specs/platform.gd`.

| Field | Type | Notes |
| --- | --- | --- |
| `background_mode` | Variant | See [`EOS.Platform.RTCBackgroundMode`](#rtcbackgroundmode). |

### CreateOptions

GDScript: `EOS.Platform.CreateOptions`. Hand-written in `scripts/gen/specs/platform.gd`.

| Field | Type | Notes |
| --- | --- | --- |
| `client_id` | String | The client id from the Developer Portal. |
| `client_secret` | String | The client secret from the Developer Portal. |
| `deployment_id` | String | The deployment id from the Developer Portal. |
| `encryption_key` | String | A 64 character hex string that encrypts Player Data Storage and Title Storage files. Leave it empty to go without those interfaces. |
| `product_id` | String | The product id from the Developer Portal. |
| `sandbox_id` | String | The sandbox id from the Developer Portal. |
| `cache_directory` | String | The absolute path of the folder where the SDK caches data, such as storage files. It is created when missing. Defaults to `ProjectSettings.globalize_path("user://eosg-cache")`. |
| `flags` | int | See [`EOS.Platform.PlatformFlags`](#platformflags). Defaults to `0`. |
| `is_server` | bool | `true` for a dedicated server, which has no local user. |
| `override_country_code` | String | A country code to use for the logged in user instead of theirs. |
| `override_locale_code` | String | A locale code, such as `"en"`, to use for the logged in user instead of theirs. |
| `tick_budget_in_milliseconds` | int | The most milliseconds each tick may spend on the SDK's work, or `0` for no limit. |
| `task_network_timeout_seconds` | Variant | A float: how many seconds the SDK waits for the network before a task fails. `null` keeps the SDK's default. |
| `rtc_options` | [RTCOptions](#rtcoptions) | Options of the voice interfaces. Set it to `null` to create the platform without them. Defaults to `RTCOptions.new()`. |

## Dictionaries

The keys of the Dictionaries that the entries above take and return.

### EOS_Platform_DesktopCrossplayStatusInfo

SDK: [EOS_Platform_DesktopCrossplayStatusInfo](https://dev.epicgames.com/docs/api-ref/structs/eos-platform-desktop-crossplay-status-info)

| Key | Type |
| --- | --- |
| `status` | [DesktopCrossplayStatus](#desktopcrossplaystatus) |
| `service_init_result` | int |
