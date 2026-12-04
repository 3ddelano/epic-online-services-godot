---
title: Platform
---

# Platform

GDScript: `EOS.Platform`. C#: `EOSG.Platform`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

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

### get_active_country_code

```gdscript
EOS.Platform.PlatformInterface.get_active_country_code(local_user_id: String = EOSGRuntime.local_epic_account_id) -> Dictionary
```

C#: `Platform.PlatformInterface.GetActiveCountryCode` returns `GetActiveCountryCodeResult`.

SDK: [EOS_Platform_GetActiveCountryCode](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-get-active-country-code)

### get_active_locale_code

```gdscript
EOS.Platform.PlatformInterface.get_active_locale_code(local_user_id: String = EOSGRuntime.local_epic_account_id) -> Dictionary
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
| `result_code` | Result |
| `desktop_crossplay_status_info` | Dictionary (EOS_Platform_DesktopCrossplayStatusInfo) |

### get_network_status

```gdscript
EOS.Platform.PlatformInterface.get_network_status() -> NetworkStatus
```

C#: `Platform.PlatformInterface.GetNetworkStatus` returns `long`.

SDK: [EOS_Platform_GetNetworkStatus](https://dev.epicgames.com/docs/api-ref/functions/eos-platform-get-network-status)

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
