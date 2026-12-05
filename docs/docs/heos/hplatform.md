---
title: HPlatform
sidebar_position: 1
description: "Autoload that sets up the EOS platform: initializes the SDK, creates the platform from HCredentials and forwards the SDK log."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hplatform.gd
---

# HPlatform

Autoload, defined in `heos/hplatform.gd`, extends `Node`. Generated from the script's `##` comments.

Autoload that sets up the EOS platform: initializes the SDK, creates the platform from [`HCredentials`](./hcredentials.md) and forwards the SDK log.

[`operation_failed`](#operation_failed) reports every failed HEOS call in one place.

## Properties

### last_result {#last_result}

```gdscript
var last_result: EOS.Result = EOS.Result.Success
```

Read-only. Result of the last call on HPlatform that talked to EOS: `EOS.Result.Success` when it worked

### cache_directory {#cache_directory}

```gdscript
var cache_directory: String = ProjectSettings.globalize_path("user://eosg-cache")
```

Absolute path to the folder that is going to be used for caching temporary data

### flags {#flags}

```gdscript
var flags: int = 0
```

Platform creation flags. This is a bitwise (union) of `EOS.Platform.PlatformFlags`

### is_server {#is_server}

```gdscript
var is_server: bool
```

Set to true if its a dedicated game server

### override_country_code {#override_country_code}

```gdscript
var override_country_code: String
```

Override country code for the logged-in user

### override_locale_code {#override_locale_code}

```gdscript
var override_locale_code: String
```

Override local code for the logged-in user

### tick_budget_in_milliseconds {#tick_budget_in_milliseconds}

```gdscript
var tick_budget_in_milliseconds: int
```

Budget, measured in milliseconds, for EOS\_Platform\_Tick to do its work. Set it according to your desired FPS.

### task_network_timeout_seconds {#task_network_timeout_seconds}

```gdscript
var task_network_timeout_seconds: float = 0.0
```

Number of seconds for a task to wait for the network to become available before timing out with an EOS\_TimedOut error. `0` uses the SDK default (30 seconds). Set it before [`setup_eos_async()`](#setup_eos_async): it is read when the platform is created, so a later change has no effect

### rtc_options_background_mode {#rtc_options_background_mode}

```gdscript
var rtc_options_background_mode: EOS.Platform.RTCBackgroundMode = EOS.Platform.RTCBackgroundMode.LeaveRooms
```

Configures RTC behavior upon entering to any background application statuses. See `EOS.Platform.RTCBackgroundMode`

## Methods

### setup_eos_async {#setup_eos_async}

```gdscript
func setup_eos_async(p_creds: HCredentials = null) -> bool
```

Easy setup for EOS: initializes the SDK and creates the platform. Returns true if EOS setup is success.<br /> Without `p_creds` it reads the credentials from the `eosg/credentials/*` Project Settings that the plugin adds (see [`HCredentials.from_project_settings()`](./hcredentials.md#from_project_settings)).<br /> The platform is created once per run. When it already exists this fails at once with `EOS.Result.AlreadyConfigured`, even with the same credentials, since it keeps the settings it was created with; check [`is_ready()`](#is_ready) first when the game may call it twice. Missing credentials fail with `EOS.Result.InvalidParameters`.

### initialize_async {#initialize_async}

```gdscript
func initialize_async(opts: EOS.Platform.InitializeOptions) -> bool
```

Initialize the EOS SDK. Returns `true` when it worked, also when the SDK was already initialized

### set_eos_log_level {#set_eos_log_level}

```gdscript
func set_eos_log_level(log_category: EOS.Logging.LogCategory, log_level: EOS.Logging.LogLevel) -> bool
```

Set the logging level for the EOS SDK. Returns `true` when it worked

### create_platform_async {#create_platform_async}

```gdscript
func create_platform_async(opts: EOS.Platform.CreateOptions) -> bool
```

Create the EOS Platform. Returns `true` when it worked. On failure [`last_result`](#last_result) is `EOS.Result.AlreadyConfigured` when the platform already exists, `EOS.Result.NotConfigured` when the SDK isn't initialized (see [`initialize_async()`](#initialize_async)), `EOS.Result.InvalidParameters` when `product_id`, `sandbox_id`, `deployment_id`, `client_id` or `client_secret` is empty, and `EOS.Result.UnexpectedError` otherwise, as the SDK gives no reason

### is_ready {#is_ready}

```gdscript
func is_ready() -> bool
```

Whether the EOS platform is set up: [`setup_eos_async()`](#setup_eos_async) or [`create_platform_async()`](#create_platform_async) created it. Other HEOS calls need it

### set_network_status {#set_network_status}

```gdscript
func set_network_status(status: EOS.Platform.NetworkStatus) -> bool
```

Tell EOS whether the game can reach the internet. Backend calls wait for `Online` (up to [`task_network_timeout_seconds`](#task_network_timeout_seconds)) while the status is `Offline` or `Disabled`. Desktop platforms start `Online`; on consoles, and when the game knows the connection dropped, set it yourself. Returns `true` when it worked; fails with `EOS.Result.NotConfigured` before [`setup_eos_async()`](#setup_eos_async)

### get_network_status {#get_network_status}

```gdscript
func get_network_status() -> EOS.Platform.NetworkStatus
```

The network status EOS last got from [`set_network_status()`](#set_network_status). Returns `Disabled` before [`setup_eos_async()`](#setup_eos_async)

### is_interface_available {#is_interface_available}

```gdscript
func is_interface_available(interface_name: String) -> bool
```

Whether the platform provides the EOS interface `interface_name`, named as in `EOS`: `"Mods"`, `"AntiCheatClient"`, `"Lobby"`, ... Some interfaces exist only on some platforms or setups, for example Mods only on Windows and macOS, and the anti-cheat client only in a game started through the Easy Anti-Cheat bootstrapper. Calling a missing interface prints an engine error, so check first to hide a feature instead.<br /> An available interface can still fail its calls, for example when the feature isn't set up in the Developer Portal, or the social overlay outside Windows.<br /> Returns `false` for a missing interface. Also fails with `EOS.Result.NotConfigured` before [`setup_eos_async()`](#setup_eos_async), and with `EOS.Result.InvalidParameters` for a name that isn't an interface.

### is_anticheat_client_available {#is_anticheat_client_available}

```gdscript
func is_anticheat_client_available() -> bool
```

Whether the platform has the anti-cheat client interface. The SDK provides it only to a game started through the Easy Anti-Cheat bootstrapper. Unlike calling an `EOS.AntiCheatClient` function, this logs no error when the interface is missing. The same as `is_interface_available("AntiCheatClient")`, but without reporting a failure before [`setup_eos_async()`](#setup_eos_async)

## Signals

### platform_initialized {#platform_initialized}

```gdscript
signal platform_initialized
```

Emitted when the EOS platform was initialized successfully

### platform_created {#platform_created}

```gdscript
signal platform_created
```

Emitted when the EOS platform was created successfully

### log_msg {#log_msg}

```gdscript
signal log_msg(msg: HLogMessage)
```

Emitted when the EOS SDK produces a log message Use this signal to handle the log however you want

### operation_failed {#operation_failed}

```gdscript
signal operation_failed(operation: String, result_code: EOS.Result)
```

Emitted once whenever an HEOS call that talks to EOS fails, so a game can show errors in one place.<br /> `operation` names the failed call, like `"HLobbies.search_by_lobby_id_async"`, and `result_code` is why it failed. The object that made the call also stores `result_code` in its `last_result`.

## Constants

### INITIALIZE_RETRY_COUNT {#INITIALIZE_RETRY_COUNT}

```gdscript
const INITIALIZE_RETRY_COUNT: int = 10
```

Number of times to retry initializing the EOS SDK after a failure that may go away. `InvalidParameters` and `IncompatibleVersion` are not retried

### INITIALIZE_RETRY_DELAY_SEC {#INITIALIZE_RETRY_DELAY_SEC}

```gdscript
const INITIALIZE_RETRY_DELAY_SEC: float = 0.2
```

Delay between retries initializing the EOS SDK in seconds

### INITIALIZE_RETRY_DElAY_SEC {#INITIALIZE_RETRY_DElAY_SEC}

```gdscript
const INITIALIZE_RETRY_DElAY_SEC: float = INITIALIZE_RETRY_DELAY_SEC
```

Deprecated: use [`INITIALIZE_RETRY_DELAY_SEC`](#INITIALIZE_RETRY_DELAY_SEC)

### CREATE_RETRY_COUNT {#CREATE_RETRY_COUNT}

```gdscript
const CREATE_RETRY_COUNT: int = 10
```

Number of times to retry creating the EOS platform after a failure that may go away. A platform that already exists, an SDK that isn't initialized and missing credentials are not retried

### CREATE_RETRY_DELAY_SEC {#CREATE_RETRY_DELAY_SEC}

```gdscript
const CREATE_RETRY_DELAY_SEC: float = 0.2
```

Delay between retries creating the EOS platform in seconds

### CREATE_RETRY_DElAY_SEC {#CREATE_RETRY_DElAY_SEC}

```gdscript
const CREATE_RETRY_DElAY_SEC: float = CREATE_RETRY_DELAY_SEC
```

Deprecated: use [`CREATE_RETRY_DELAY_SEC`](#CREATE_RETRY_DELAY_SEC)
