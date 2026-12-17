# Troubleshooting

Problems people run into when they set up the plugin, update it or export a game, and what to check for each. For a call that fails at runtime, start with [Error handling](./error-handling.md): every failed `H*` call logs one line that starts with its name, sets `last_result` and emits `HPlatform.operation_failed`.

## `HAuth`, `IEOS` or `EOS` is not declared

Errors like these when the game or a script loads:

```
Parse Error: Identifier "HAuth" not declared in the current scope.
Parse Error: Identifier "IEOS" not declared in the current scope.
Parse Error: Could not find type "EOS" in the current scope.
```

- Right after installing: restart the editor, as the [Installation](../installation.md) steps say. A project the editor hasn't opened since the plugin was copied in fails with the `IEOS` and `EOS` errors when it is run from the command line, because the editor hasn't loaded the plugin's library and scripts yet. Open it in the editor once.
- Godot 4.2 and 4.3, in the first editor session after the plugin was copied in: these versions load a new native library only when the editor starts ([godotengine/godot#93972](https://github.com/godotengine/godot/pull/93972) changed this in 4.4), so opening the project prints these errors together with `GDScript bug: Native class "EOSGRequest" not found`, and the plugin's autoloads don't work until the editor restarts. Restart the editor; the plugin works from the next start, also if you enabled it in that first session.
- Only the `H*` names (`HAuth`, `HPlatform`, `HLobbies`, ...) are unknown: the plugin's autoloads are missing. Open **Project > Project Settings** and look at the **Autoload** tab (**Globals > Autoload** in Godot 4.3 and newer). `EOSGRuntime` and the `H*` autoloads should be listed. If they aren't, for example because the addon folder was copied into a project whose `project.godot` already had the plugin turned on, turn the plugin off and on again in **Project Settings > Plugins**: turning it on registers every autoload.
- `IEOS` is unknown while the `H*` names are known: the plugin's native library didn't load. Look further up in the output for `Can't open dynamic library` or `Error loading extension`, see [The native library doesn't load](#the-native-library-doesnt-load).

## `Could not find type "HLobby"` after an update

```
Parse Error: Could not find type "HLobby" in the current scope.
```

Godot keeps a list of the scripts that have a `class_name` (`HLobby`, `HSession`, `HCredentials`, ...) in the project's `.godot/` folder. A new version of the plugin can add classes, and until the editor scans the project again, scripts that use them fail to load with this error, also when the game is run from the command line. Open the project in the Godot editor once after updating the plugin, then run or export it again. Running `godot --headless --path <project> --editor --quit` does the same scan without opening a window, for a build machine; on a fresh checkout, see [The first headless run crashes](#the-first-headless-run-crashes).

When the editor starts with a new version of the plugin, it also registers the autoloads that version added. The [Update guide](../update-guide.md) lists what changed between versions.

## `Failed to instantiate an autoload` without a `.godot/` folder

```
ERROR: Resource file not found: res:// (expected type: unknown)
ERROR: Failed to instantiate an autoload, can't load from path: .
```

Recent Godot versions, such as 4.7, save the autoloads the editor adds, like the plugin's, as `uid://` paths in `project.godot`, and look those up in the project's `.godot/` folder. A project run without that folder, such as a fresh clone or a CI checkout, prints these two lines once per autoload, and `EOSGRuntime` and the `H*` autoloads don't exist. Open the project in the editor once, or run `godot --headless --path <project> --import` (see [The first headless run crashes](#the-first-headless-run-crashes)), before running or exporting it.

## The first headless run crashes

```
Aborted (core dumped)
```

The first `godot --headless --path <project> --editor --quit` or `--import` of a project that has the plugin but was never opened in the editor can stop with exit code 134 (`Aborted`), or 139 with the .NET build, right after `Loading docks... DONE` or the import, without a crash message. This is a Godot bug from 4.5 on, [godotengine/godot#111048](https://github.com/godotengine/godot/issues/111048), with any GDExtension that registers a class: on this first run the editor finds the plugin's native library and builds its help in the background, and quitting before that is done crashes it. The windowed editor isn't affected.

The run still finishes its work and records the library in `.godot/extension_list.cfg`, so every later run loads it at startup and exits normally. On a build machine or in CI, run the command again when the first one fails:

```bash
godot --headless --path <project> --import || godot --headless --path <project> --import
```

## The game takes long to close on Godot 4.2

On Godot 4.2, closing a game takes longer the more of its scripts name `EOS` in code, such as `EOS.is_success(result)` or `EOS.Lobby.LobbyInterface`. On our test machine it was about 0.1 seconds per script, so 16 seconds for a game with 200 such scripts, and the process uses a full CPU core until it exits. When Godot 4.2 frees the scripts at exit, it collects what every loaded script depends on once per script, and a script that names `EOS` depends on all of its more than 500 inner classes. Godot 4.3 and newer skip this step when the game closes.

- Use Godot 4.3 or newer if you can.
- On the 4.2 line, use 4.2.2. On Godot 4.2.0 a game with only the plugin enabled took about 12 seconds to close on a Mac, where 4.2.2 took under a second.
- On Godot 4.2, keep the low-level `EOS.*` calls in a few scripts. Calls on the `H*` autoloads, such as `HAuth.is_logged_in()`, don't add to it.

## The native library doesn't load

```
Can't open dynamic library: addons/epic-online-services-godot/bin/linux/libeosg.linux.template_debug.dev.x86_64.so. Error: libEOSSDK-Linux-Shipping.so: cannot open shared object file: No such file or directory.
Error loading extension: 'res://addons/epic-online-services-godot/eosg.gdextension'.
```

The plugin's library (`libeosg`) needs the EOS SDK library next to it, and an exported game needs both next to the executable. Check that:

- The `bin/<platform>/` folder of the addon has the files that `eosg.gdextension` names for your platform. A release zip made for one platform only has that platform's files; the `epic-online-services-godot-all` zip has every platform.
- An exported game's folder has the SDK library: `EOSSDK-Win64-Shipping.dll` and `xaudio2_9redist.dll` on Windows, `libEOSSDK-Linux-Shipping.so` on Linux. The plugin's export plugin adds them; see [Exporting](./exporting.md).
- On macOS, the files weren't blocked by Gatekeeper, see [macOS blocks the plugin's library](#macos-blocks-the-plugins-library).

## `NotConfigured` or `InvalidUser` from every call

- `NotConfigured`, with `... failed: the EOS platform is not set up. Call HPlatform.setup_eos_async() first` in the log: the call ran before `HPlatform.setup_eos_async()` finished, or the setup failed. Await the setup before anything else, and check its result. `HPlatform.is_ready()` tells whether the platform exists.
- `InvalidUser`, with `... failed: no user is logged in`: the call needs a logged in player. Log in first and wait for `HAuth.logged_in`.
- `InvalidUser`, with `... failed: it needs a user logged in with an Epic account`: friends, presence, the store, user info and the overlay's friends list need an Epic account, which an anonymous login doesn't have. See [Which login a feature needs](../getting-started.md#which-login-a-feature-needs).
- `NotConfigured` from `HStorage` after a successful setup: the platform was created without an encryption key. See [Cloud saves](./cloud-saves.md).

[Error handling](./error-handling.md#common-results) lists the other common results.

## The first login fails with `AuthWrongClient`

`HPlatform.setup_eos_async()` doesn't check the client secret with Epic, so a wrong one (a typo, or the secret of another client) passes the setup: it returns `true` and `HPlatform.is_ready()` is `true`. The first login then fails with `EOS.Result.AuthWrongClient`. Copy the client id and the client secret again from **Product Settings > Clients** in the Developer Portal; see [Initialization](./initialization.md).

## Two copies of the game are the same player

Two copies of the game on one computer that log in anonymously share the device id, so they log in as the same product user. See [Test with two players](./authentication.md#test-with-two-players).

## Account Portal login or the overlay doesn't work on Windows

The Account Portal login, Epic account logins through an external account, and the social overlay need the EOS overlay, which a game outside the Epic Games Store gets only when it is started through the EOS bootstrapper. Check that:

- The game (or the Godot editor, while developing) is started through the bootstrapper, as described in [Initialization on Windows](./initialization.md#initialization-on-windows) and Epic's [Redistributable Installer](https://dev.epicgames.com/docs/epic-online-services/accounts-and-social/crossplay/redistributable-installer) guide.
- The platform was created with an overlay flag. `HPlatform.setup_eos_async()` sets `EOS.Platform.PlatformFlags.WindowsEnableOverlayOpengl` on Windows when `HPlatform.flags` is `0` (the default); if you set `HPlatform.flags` or create the platform with your own `EOS.Platform.CreateOptions`, include an overlay flag yourself.

The anonymous login and the Epic Game Services features don't need the overlay. To test an Epic account login without it, use the [Dev Auth Tool](./authentication.md#test-with-two-players).

## Account Portal login never finishes on Linux

On Linux, the SDK opens the Epic sign-in page with `xdg-open`. It starts it in a copy of the game's process, so when `xdg-open` is missing (a minimal install, a container, a server without a desktop), that copy exits through Godot's shutdown and the game's log gets 20 to 30 lines like `ERROR: BUG: Unreferenced static string to 0: ...`, `RID allocations ... were leaked at exit` and `Pages in use exist at exit in PagedAllocator`. Now and then the copy prints a crash backtrace instead. Either way the lines come from the copy, not from the game, which keeps running. The browser never opens, and the login waits until it is cancelled.

- Install `xdg-utils` (`sudo apt install xdg-utils` on Debian and Ubuntu), and make sure `/usr/bin/xdg-open https://dev.epicgames.com` opens a browser. The SDK starts `/usr/bin/xdg-open` by that full path and doesn't look in `PATH`, so an `xdg-open` somewhere else, such as `/usr/local/bin`, passes a check with plain `xdg-open` while the login still fails.
- Cancel the waiting login with `HAuth.cancel_login_async()`; see [Cancel an Account Portal login](./authentication.md#cancel-an-account-portal-login).
- To log in without a browser, use the [Dev Auth Tool](./authentication.md#test-with-two-players) while developing, or the anonymous login.

## Android export fails

The plugin's Android export plugin stops the export with an `EOSG Android export:` error when it can't set up the Gradle build:

| Error | Fix |
| --- | --- |
| `No Android build template in res://android/build` | Use **Project > Install Android Build Template**, then export again |
| `GodotApp.java was not found` | Reinstall the Android build template |
| `... still has the manual EOS setup from an older EOSG version` | Delete the `res://android` folder and install the Android build template again |
| `Could not turn on core library desugaring` | Add the two lines the error names to `res://android/build/build.gradle` by hand |

The export dialog also warns when the **Client ID** under **Epic Online Services** is empty, which the Account Portal login needs to return to the game, and when the minimum SDK is below 23. Android needs Godot 4.5 or newer. See [Initialization on Android](./initialization.md#initialization-on-android) for what the export plugin sets up.

## macOS blocks the plugin's library

macOS can refuse to load a library that was downloaded from the internet and isn't notarized, both in the editor and in an exported game. We haven't checked this on macOS ourselves; if macOS says the library can't be opened or that it can't verify the developer:

- Check whether the addon's files carry the quarantine attribute that macOS adds to downloads: `xattr -lr addons/epic-online-services-godot/bin/macos`.
- Godot's [Running Godot apps on macOS](https://docs.godotengine.org/en/stable/tutorials/export/running_on_macos.html) page explains Gatekeeper and how to remove the attribute with `xattr -dr com.apple.quarantine`. Epic's [EOS SDK for Mac](https://dev.epicgames.com/docs/epic-online-services/platforms/mac) page and release notes say which SDK versions ship notarized binaries.
- For a game you ship, sign and notarize it, see [Exporting](./exporting.md#macos).

## Interface missing or a feature fails at once

An `EOS.*` call to an interface the platform doesn't provide prints an engine error. Some interfaces exist only on some platforms or setups, like Mods (Windows and macOS) and the anti-cheat client (a game started through the Easy Anti-Cheat bootstrapper). Check `HPlatform.is_interface_available()` before you show the feature. See [Features without a high-level class](./low-level-features.md).

A call the client policy doesn't allow fails with `AccessDenied` or `InvalidAuth`, see [Client policy](../glossary.md#developer-portal).

## Reference

- [Logging](./logging.md): turn up `HLog.log_level` and the SDK's log level to see more
- [Error handling](./error-handling.md)
