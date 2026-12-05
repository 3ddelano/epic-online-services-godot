---
title: Logging
---

# Logging

GDScript: `EOS.Logging`. C#: `EOSG.Logging`. Generated from `scripts/gen/specs`. Each entry links to Epic's API reference for what the call does.

High-level API: [HPlatform](../heos/hplatform.md). Classes: [EOS](./eos.md), [EOSGRuntime](./eosgruntime.md), [IEOS](./ieos.md), [EOSGRequest](./eosgrequest.md). Guide: [Initialization](../topics/initialization.md), [Logging](../topics/logging.md), [Error handling](../topics/error-handling.md).

## Enums

### LogCategory

SDK: [EOS_ELogCategory](https://dev.epicgames.com/docs/api-ref/enums/eos-e-log-category)

| Name | Value |
| --- | --- |
| `Core` | 0 |
| `Auth` | 1 |
| `Friends` | 2 |
| `Presence` | 3 |
| `UserInfo` | 4 |
| `HttpSerialization` | 5 |
| `Ecom` | 6 |
| `P2P` | 7 |
| `Sessions` | 8 |
| `RateLimiter` | 9 |
| `PlayerDataStorage` | 10 |
| `Analytics` | 11 |
| `Messaging` | 12 |
| `Connect` | 13 |
| `Overlay` | 14 |
| `Achievements` | 15 |
| `Stats` | 16 |
| `UI` | 17 |
| `Lobby` | 18 |
| `Leaderboards` | 19 |
| `Keychain` | 20 |
| `IntegratedPlatform` | 21 |
| `TitleStorage` | 22 |
| `Mods` | 23 |
| `AntiCheat` | 24 |
| `Reports` | 25 |
| `Sanctions` | 26 |
| `ProgressionSnapshots` | 27 |
| `KWS` | 28 |
| `RTC` | 29 |
| `RTCAdmin` | 30 |
| `CustomInvites` | 31 |
| `HTTP` | 41 |
| `AllCategories` | 2147483647 |

### LogLevel

SDK: [EOS_ELogLevel](https://dev.epicgames.com/docs/api-ref/enums/eos-e-log-level)

| Name | Value |
| --- | --- |
| `Off` | 0 |
| `Fatal` | 100 |
| `Error` | 200 |
| `Warning` | 300 |
| `Info` | 400 |
| `Verbose` | 500 |
| `VeryVerbose` | 600 |

## Functions

### set_log_level

```gdscript
EOS.Logging.LoggingInterface.set_log_level(log_category: LogCategory, log_level: LogLevel) -> Result
```

C#: `Logging.LoggingInterface.SetLogLevel` returns `Result`.

SDK: [EOS_Logging_SetLogLevel](https://dev.epicgames.com/docs/api-ref/functions/eos-logging-set-log-level)

## Hand-written SDK calls

These SDK functions have no generated binding; the plugin's own code calls them.

| SDK function | Where |
| --- | --- |
| [EOS_Logging_SetCallback](https://dev.epicgames.com/docs/api-ref/functions/eos-logging-set-callback) | Set by [`EOS.Platform.PlatformInterface.initialize()`](./platform.md#initialize). Each line the SDK logs is emitted as [`IEOS.logging_interface_log_message`](./ieos.md#logging_interface_log_message). |
