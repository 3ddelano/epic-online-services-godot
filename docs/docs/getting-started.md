---
title: Getting started
---

# Getting started

This page takes a new Godot project to a logged in player that saves to the cloud, using the high-level API: the `H*` autoloads the plugin adds (`HPlatform`, `HAuth`, `HStorage`, ...). You don't need to know the EOS SDK to follow it.

## 1. Create a product in the Developer Portal

Sign in to the [EOS Developer Portal](https://dev.epicgames.com/portal) and create a product. From its **Product Settings** you need:

- the product id, sandbox id and deployment id,
- the client id and client secret of a client. Give the client a client policy that allows the features your game uses. For development, the [Sample project](./sample-project.md) page describes a policy that allows them all.

You also pick three values yourself: a product name, a product version, and an encryption key of 64 hexadecimal characters. EOS encrypts cloud saves with the key, so keep it the same for every release. To make one, run this once and copy the output:

```gdscript
print(Crypto.new().generate_random_bytes(32).hex_encode())
```

## 2. Install the plugin

Install the plugin from the Asset Library or GitHub and enable it, as described in [Installation](./installation.md), then restart the editor. The plugin registers its autoloads, and `EOSGRuntime` ticks EOS every frame, so there is nothing else to set up.

## 3. Fill in the credentials

Open **Project > Project Settings > General > Eosg > Credentials** and fill in the values from step 1. The [Initialization](./topics/initialization.md#credentials-in-project-settings) guide lists each setting, and shows how to pass the credentials from code instead.

## 4. Set up EOS and log in

Add this script to your first scene, or to an autoload of your own:

```gdscript
extends Node

func _ready() -> void:
	HPlatform.operation_failed.connect(_on_operation_failed)
	if not await HPlatform.setup_eos_async():
		return
	if not await HAuth.login_auto_async("Player"):
		return
	print("Logged in, with an Epic account: ", HAuth.has_epic_account())


func _on_operation_failed(operation: String, result_code: EOS.Result) -> void:
	printerr("%s failed: %s" % [operation, EOS.result_str(result_code)])
```

- `HPlatform.setup_eos_async()` initializes the SDK and creates the platform from the Project Settings.
- `HAuth.login_auto_async()` logs in with the Epic account stored on the device. Without one it opens the Epic Account Portal in the browser on desktop, and logs in anonymously with the device id on mobile. For a game that doesn't use Epic accounts, set `HAuth.auto_login_mode = HAuth.AutoLoginMode.ANONYMOUS` before the call. See [Authentication](./topics/authentication.md) for the other ways to log in.
- `HPlatform.operation_failed` is emitted once for every high-level call that fails, with the call's name and the `EOS.Result`, so one handler can log or show every error. See [Handling failures](#handling-failures).

## 5. Use a feature

Once the player is logged in, every guide's calls work. For example, save the player's progress to the cloud and read it back:

```gdscript
func save_progress(level: int) -> void:
	if not await HStorage.save_async("progress.dat", {"level": level}):
		print("Could not save: ", EOS.result_str(HStorage.last_result))


func load_progress() -> int:
	var progress: Variant = await HStorage.load_async("progress.dat")
	if not progress is Dictionary:
		return 1
	var saved: Dictionary = progress
	return saved.get("level", 1)
```

Next, pick a guide for what your game needs:

- [Lobbies](./topics/lobbies.md): gather players, with attributes, invites, voice and chat data.
- [Multiplayer](./topics/multiplayer.md): host and join a game with `@rpc`, over Godot's ENet while you develop and over EOS P2P when you ship.
- [Sessions](./topics/sessions.md): advertise a game, often on a dedicated server, so players can find it.
- [Cloud saves](./topics/cloud-saves.md), [Achievements](./topics/achievements.md) and [Stats and leaderboards](./topics/stats-and-leaderboards.md).
- [Friends](./topics/friends.md), [Presence](./topics/presence.md), [Social overlay](./topics/overlay.md) and [Store and ownership](./topics/store.md), which need an Epic account.

## Which login a feature needs

EOS has two kinds of login, and `HAuth` does both for you:

- **Any login** (Epic Game Services): every login gives the player a product user id, `HAuth.product_user_id`. An anonymous login with the device id (`HAuth.login_anonymous_async()`) is enough. `HAuth.is_logged_in()` tells whether the player has one.
- **Epic account** (Epic Account Services): the player also logged in with an Epic account, through the Account Portal, a stored login, the Epic Games Launcher or the Dev Auth Tool. `HAuth.has_epic_account()` tells whether they did. Without one, these calls fail with `EOS.Result.InvalidUser`.

| Feature | Autoload | Login |
| --- | --- | --- |
| [Cloud saves](./topics/cloud-saves.md) | `HStorage` | Any login |
| [Achievements](./topics/achievements.md) | `HAchievements` | Any login |
| [Stats and leaderboards](./topics/stats-and-leaderboards.md) | `HStats`, `HLeaderboards` | Any login |
| [Lobbies](./topics/lobbies.md), voice and chat data | `HLobbies` | Any login |
| [Sessions](./topics/sessions.md) | `HSessions` | Any login. A dedicated server sets `HPlatform.is_server` and doesn't log in |
| [Multiplayer](./topics/multiplayer.md) | `HMultiplayer`, `HP2P` | Any login over EOS. None over ENet |
| [Friends](./topics/friends.md) | `HFriends` | Epic account |
| [Presence](./topics/presence.md) | `HPresence` | Epic account |
| [Store and ownership](./topics/store.md) | `HEcom` | Epic account |
| [Social overlay](./topics/overlay.md) friends list | `HUI` | Epic account |
| User info (`HAuth.get_user_info_async()`) | `HAuth` | Epic account |

## Handling failures

Every high-level call reports a failure the same way:

- It returns `false` (actions), `null` (a query for one object) or an empty array (a query for a list).
- The autoload or object that made the call stores the reason in `last_result`, an `EOS.Result`. It is `EOS.Result.Success` after a call that worked.
- `HPlatform.operation_failed(operation, result_code)` is emitted once, with the call's name, like `"HLobbies.create_lobby_async"`.

```gdscript
var lobby := await HLobbies.create_lobby_async({max_members = 4})
if not lobby:
	match HLobbies.last_result:
		EOS.Result.InvalidUser:
			print("Log in first")
		_:
			print("Could not create the lobby: ", EOS.result_str(HLobbies.last_result))
```

Some results are expected and are not reported through `operation_failed`, like loading a cloud save that doesn't exist yet. Each guide says which.

## Reference

- [High-level API reference](./heos-reference.md): every `H*` autoload and class, with each method, signal and property.
- [Low-level API reference](./api-reference.md): the `EOS.*` bindings of the C SDK, for what the high-level API doesn't cover.
- [Sample project](./sample-project.md): a playground with a mission for each feature.
