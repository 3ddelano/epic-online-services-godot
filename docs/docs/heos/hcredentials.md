---
title: HCredentials
sidebar_position: 16
description: "Credentials required by Epic Online Services. Get these values from the Dev Portal. HPlatform.setup_eos_async() reads them from the eosg/credentials/* Project Settings when no HCredentials is passed. See from_project_settings()"
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/sample/addons/epic-online-services-godot/heos/hcredentials.gd
---

# HCredentials

Class, defined in `heos/hcredentials.gd`, extends `RefCounted`. Generated from the script's `##` comments.

Credentials required by Epic Online Services. Get these values from the [Dev Portal](https://dev.epicgames.com/portal/en-US/).<br /> [`HPlatform.setup_eos_async()`](./hplatform.md#setup_eos_async) reads them from the `eosg/credentials/*` Project Settings when no [`HCredentials`](./hcredentials.md) is passed. See [`from_project_settings()`](#from_project_settings)

## Properties

### product_name {#product_name}

```gdscript
var product_name: String
```

Game name (max 64 characters)<br />Eg. "My Awesome Game"

### product_version {#product_version}

```gdscript
var product_version: String
```

Game version<br />Eg. "1.0"

### product_id {#product_id}

```gdscript
var product_id: String
```

Product ID of the game, provided by Epic Games

### sandbox_id {#sandbox_id}

```gdscript
var sandbox_id: String
```

Sandbox ID of the game, provided by Epic Games

### deployment_id {#deployment_id}

```gdscript
var deployment_id: String
```

Deployment ID of the game, provided by Epic Games

### client_id {#client_id}

```gdscript
var client_id: String
```

Client ID to use for the game, provided by Epic Games

### client_secret {#client_secret}

```gdscript
var client_secret: String
```

Client Secret to use for the game, provided by Epic Games

### encryption_key {#encryption_key}

```gdscript
var encryption_key: String
```

256-bit encryption key in hexadecimal format (64 hex characters). EOS encrypts cloud saves with it, so keep it the same for every release. Optional, but without it the SDK provides no Player Data Storage or Title Storage, and every [`HStorage`](./hstorage.md) call fails with `EOS.Result.NotConfigured`

## Methods

### from_project_settings {#from_project_settings}

```gdscript
static func from_project_settings() -> HCredentials
```

Returns the credentials stored in the `eosg/credentials/*` Project Settings.<br /> An empty product name uses `application/config/name`, and an empty product version uses `application/config/version`, or `"1.0"` when that is empty too.<br /> Project Settings are exported with the game, so the client secret and encryption key end up in the exported game, as they do when set in a script.

## Constants

### PROJECT_SETTINGS_PREFIX {#PROJECT_SETTINGS_PREFIX}

```gdscript
const PROJECT_SETTINGS_PREFIX := "eosg/credentials/"
```

The Project Settings section the plugin adds the credentials to, one setting per member, like `eosg/credentials/product_id`
