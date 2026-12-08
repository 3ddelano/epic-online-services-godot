# Installation

Requires Godot 4.2 or newer (Godot 4.5 or newer for Android).

## Method 1: Install from Asset Library (Recommended)

[View the plugin on Godot Asset Library](https://godotengine.org/asset-library/asset/2453)

1. In the Godot editor, navigate to the `AssetLib` tab at the top, and in the search bar type `EOSG`.
2. Click on the plugin with name `Epic Online Services Godot (EOSG)` by `3ddelano`
3. In the popup that opens, click the `Download` button.
4. Once the download is done, click the `Install` button.
5. On Godot 4.2 and 4.3, restart the Godot editor now: these versions load the plugin's native library only when the editor starts, and enabling the plugin before that fails with script errors.
6. Goto `Project -> Project Settings -> Plugins` and enable the `Epic Online Services Godot 4.2+ (EOSG)` plugin.
7. **Restart the godot editor.**
8. The plugin is now installed. Check out [Getting started](/docs/getting-started) next.

## Method 2: Install from GitHub

1. Goto the [Releases](https://github.com/3ddelano/epic-online-services-godot/releases) section and download the latest release. Here there are separate zip files for each platform which you can download if you are only looking to release on one platform or download the `epic-online-services-godot-all` that supports all platforms.
2. Extract the zip file and copy the `addons/epic-online-services-godot` folder into the `res://addons/` folder of your project. If the `res://addons` does not exist, create it.
3. On Godot 4.2 and 4.3, open the project in the Godot editor and restart it once before the next step, for the same reason as in Method 1 (see [Troubleshooting](./topics/troubleshooting.md#hauth-ieos-or-eos-is-not-declared)).
4. In the Godot editor, goto `Project -> Project Settings -> Plugins` and enable the `Epic Online Services Godot 4.2+ (EOSG)` plugin.
5. **Restart the godot editor.**
6. The plugin is now installed. Check out [Getting started](/docs/getting-started) next.