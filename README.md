<a href="https://3ddelano.github.io/epic-online-services-godot/">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./_media/banner-dark.png" />
    <img src="./_media/banner-light.png" width="100%" alt="Epic Online Services Godot: auth, lobbies, P2P, voice and more in Godot 4.2+" />
  </picture>
</a>

<p align="center">
  <a href="https://3ddelano.github.io/epic-online-services-godot/docs/introduction"><strong>Docs</strong></a> ·
  <a href="#install"><strong>Install</strong></a> ·
  <a href="https://3ddelano.github.io/epic-online-services-godot/docs/sample-project"><strong>Sample project</strong></a> ·
  <a href="https://3ddelano.github.io/epic-online-services-godot/showcase"><strong>Showcase</strong></a> ·
  <a href="https://discord.gg/FZY9TqW"><strong>Discord</strong></a>
</p>

<p align="center">
  <a href="https://godotengine.org/download"><img alt="Godot 4.2+" src="https://img.shields.io/badge/Godot-4.2%2B-478CBF?logo=godotengine&logoColor=white" /></a>
  <a href="https://dev.epicgames.com/docs"><img alt="EOS SDK 1.20.1.2" src="https://img.shields.io/badge/EOS%20SDK-1.20.1.2-313131?logo=epicgames&logoColor=white" /></a>
  <a href="https://github.com/3ddelano/epic-online-services-godot/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/3ddelano/epic-online-services-godot?color=3b82f6" /></a>
  <a href="./LICENSE.md"><img alt="MIT license" src="https://img.shields.io/github/license/3ddelano/epic-online-services-godot" /></a>
</p>

**EOSG** brings [Epic Online Services](https://dev.epicgames.com/en-US/services) to Godot 4. It's a GDExtension over the EOS C SDK with an easy high-level API on top, for GDScript and C#. EOS is free for any game, on any store.

## Features

<table>
<tr>
<td width="33%" valign="top">

### Accounts
Epic accounts, device IDs, and external accounts like Steam and Discord, linked to one Product User ID.

</td>
<td width="33%" valign="top">

### Multiplayer
Lobbies, sessions and P2P. `EOSGMultiplayerPeer` runs Godot's RPCs over EOS, with NAT traversal and relays.

</td>
<td width="33%" valign="top">

### Voice
Voice chat in lobbies, with mute and volume per player.

</td>
</tr>
<tr>
<td valign="top">

### Social
Friends, presence, custom invites and the Epic overlay.

</td>
<td valign="top">

### Progress
Achievements, stats, leaderboards and progression snapshots.

</td>
<td valign="top">

### Store & safety
Player and title storage, Epic Games Store purchases, reports, sanctions and Easy Anti-Cheat.

</td>
</tr>
</table>

## Install

1. In the editor's **AssetLib** tab, search **EOSG** and install it. Or download the [latest release](https://github.com/3ddelano/epic-online-services-godot/releases/latest) and copy `addons/epic-online-services-godot` into your project.
2. Enable it in **Project Settings > Plugins** and restart the editor.
3. Create a free product on the [Epic Developer Portal](https://dev.epicgames.com/portal) and copy its IDs.

EOSG needs Godot 4.2 or newer, or 4.5 or newer for Android.

## Quick start

```gdscript
extends Node

func _ready() -> void:
	var creds := HCredentials.new()
	creds.product_name = "My Game"
	creds.product_version = "1.0"
	creds.product_id = "PRODUCT_ID"
	creds.sandbox_id = "SANDBOX_ID"
	creds.deployment_id = "DEPLOYMENT_ID"
	creds.client_id = "CLIENT_ID"
	creds.client_secret = "CLIENT_SECRET"

	if not await HPlatform.setup_eos_async(creds):
		return

	await HAuth.login_anonymous_async("Player")
	print("Signed in as ", HAuth.product_user_id)

	await HAchievements.unlock_achievement_async("first_win")
```

Next: [Initialization](https://3ddelano.github.io/epic-online-services-godot/docs/topics/initialization) covers logging, the overlay, and Windows, Android and iOS setup. [Authentication](https://3ddelano.github.io/epic-online-services-godot/docs/topics/authentication) covers every login type.

## Try the sample

The [sample project](https://3ddelano.github.io/epic-online-services-godot/docs/sample-project) is a playground of short missions that call the plugin for real: sign in, invite a friend, join a lobby, talk over voice, play a P2P match. Add a second player in another window, or pair a phone with a 6-digit code.

## Made with EOSG

<p align="center">
  <a href="https://store.epicgames.com/en-US/p/kamaeru-0c301e"><img src="./docs/static/img/showcase/kamaeru-logo.png" height="64" alt="Kamaeru: A Frog Refuge" /></a>
  &nbsp;&nbsp;&nbsp;
  <a href="https://play.google.com/store/apps/details?id=com.kitchentogether"><img src="./docs/static/img/showcase/kitchen-together-logo.webp" height="64" alt="Kitchen Together" /></a>
  &nbsp;&nbsp;&nbsp;
  <a href="https://2wheelerdev.itch.io/hamsteria"><img src="./docs/static/img/showcase/hamsteria-logo.webp" height="64" alt="Hamsteria" /></a>
</p>

<p align="center">Shipped a game with EOSG? <a href="https://discord.gg/FZY9TqW">Tell us on Discord</a> to get it in the <a href="https://3ddelano.github.io/epic-online-services-godot/showcase">showcase</a>.</p>

<details>
<summary><strong>Supported EOS interfaces</strong></summary>

| Area | Interfaces |
| --- | --- |
| Accounts | Auth, Connect, UserInfo, KWS |
| Social | Friends, Presence, CustomInvites, UI |
| Progress | Achievements, Stats, Leaderboards, ProgressionSnapshot |
| Multiplayer | Lobby, Sessions, P2P, RTC, RTCAudio |
| Data | PlayerDataStorage, TitleStorage, Mods |
| Store and safety | Ecom, Reports, Sanctions, AntiCheatClient, AntiCheatServer |
| Other | Metrics, Version |

Not yet: Integrated Platform.

</details>

<details>
<summary><strong>Build from source</strong></summary>

1. Clone the repo and run `git submodule update --init godot-cpp`.
2. Download the [EOS C SDK](https://dev.epicgames.com/portal/sdk) and extract it so `thirdparty/eos-sdk/SDK/` exists.
3. Run `scons platform=<platform> target=template_debug dev_build=yes` from the repo root. iOS uses `./build-ios.sh`.

The libraries go to `sample/addons/epic-online-services-godot/bin/`. To attach a debugger on macOS, re-sign Godot first: `codesign --entitlements debug-entitlements.plist -f -s - <Godot.app>/Contents/MacOS/Godot`.

</details>

## Support

<a href="https://github.com/sponsors/3ddelano"><img alt="GitHub Sponsors" src="https://img.shields.io/badge/Sponsor-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" /></a>
<a href="https://www.buymeacoffee.com/3ddelano"><img alt="Buy Me a Coffee" src="https://img.shields.io/badge/Buy%20me%20a%20coffee-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black" /></a>

Also from the author: **[GDAI MCP](https://gdaimcp.com?ref=eosg-readme)**, a Godot MCP server for Claude, Cursor, VS Code and more.

<sub>MIT licensed. Not affiliated with Epic Games or the Godot Foundation. Read Epic's [Design Guidelines](https://dev.epicgames.com/docs/services/en-US/EpicAccountServices/DesignGuidelines/index.html) before releasing a game.</sub>
