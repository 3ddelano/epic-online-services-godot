# Sample Project

The sample project is made with Godot 4.7 and needs Godot 4.7 or newer, even though the plugin itself supports Godot 4.2 and newer.

To run the sample project which showcases most of the EOS features, follow these steps:

1. Get the repo at the version of the plugin you use. For a release, check out its tag (for example `git checkout 3.0.0`, or download the source from the [release page](https://github.com/3ddelano/epic-online-services-godot/releases)). The `main` branch, which these docs follow, tracks the next release, and its sample uses API that the released plugin doesn't have.

2. Add the plugin binaries, which are not in git:
   - On a release tag, download the same release and replace the `sample/addons/epic-online-services-godot` folder with the one from the release (it includes the built libraries). See [Installation](/docs/installation).
   - On `main`, build the plugin from source as described in the [README](https://github.com/3ddelano/epic-online-services-godot#readme) (**Build from source**). A release's addon folder doesn't work here: its scripts are older than the sample.

3. Copy `./sample/.env.example` to `./sample/.env` and fill in the credentials (`Product Id`, `Sandbox Id`, `Deployment Id`, `Client Id`, `Client Secret`) of your Epic Games "Product" from the Epic Games Dev Portal. The `SERVER_CLIENT_*` values are only needed for the dedicated server example. The encryption key is a random 64 character long string. `./sample/.env` is gitignored; never commit it. In your own game, keep these credentials as private as possible. One way is to encrypt all scripts when exporting the final game. (See [Compiling with script key encryption](https://docs.godotengine.org/en/stable/development/compiling/compiling_with_script_encryption_key.html))

4. Configure your Product on the [EOS Dev Portal](https://dev.epicgames.com/portal) with the following configuration:
   - In the `Client Policies` section in `Product Settings`, for the Client policy type choose `Custom policy`, enable the `User is required` and enable every features and action except `Connect` (Trusted Server Required). This will allow the sample to access the different services provided by Epic Online Services. In your actual game, the client policy is important and you should give minimal permissions to features.
   - In the `Permissions` section of `Epic Account Services`, enable all three: `Basic Profile`, `Online Presence` and `Friends`. 
   - (Optional if you want some pre-made achievements)
   In the `Achievements` section in `Game Services`, use the `Bulk Import` option and import the `HelloProduct.zip` file located at `res://HelloProduct.zip`

5. Finally open the `./sample` folder in Godot.

To run an exported build of the sample, on desktop as well as on a phone, add `.env` to the export preset's include filter (in the **Resources** tab), so the credentials are packed into the app. Godot doesn't export the file otherwise: the exported sample then logs `res://.env not found. Copy sample/.env.example to sample/.env...`, although the file is in the project, and setting up EOS fails with `EOS.Result.InvalidParameters`. For Android, also install the Android build template and set the **Client ID**, as described in [Initialization on Android](/docs/topics/initialization#initialization-on-android). Only do this for development builds; anyone with the app can read the packed `.env`.

## Using the sample

The sample is a playground of short missions, grouped into chapters in the sidebar: Get connected, Friends, Play together, Progress, Save & content, Store, Keep it safe and Run your game. Each mission is a few steps that call the plugin for real. A step is marked done when the SDK's result or notification arrives, and the code panel under the steps shows the GDScript that ran.

![The sample on Linux: the mission list in the sidebar, the completed Invite and join mission, and the Activity panel](/img/screenshots/linux_playground.png)

- **Sign in first.** Most missions act for a signed-in player. Click your player card at the bottom of the sidebar (or open Get connected › Sign in), or start the sample with a Dev Auth credential: `godot --path sample -- --devuser=<credential>`. The Sign in mission remembers what you used, and can sign you in that way every time the sample starts. When you are signed in, the player card opens your account details and Sign out.
- **Find a mission** with the search box at the top of the sidebar (Ctrl+K, or ⌘K on macOS). Enter opens the first match. The sample reopens the mission you were on last time, and **Reset progress** in Setup check starts over.
- **Two-player missions** (invites, lobbies, sessions, P2P, voice) need a second player. Click **Add Player 2** in the top bar.
   - **Open a window** on this computer: it signs in with a different Dev Auth credential, or with a device ID if you leave the credential empty.
   - **Pair another device**, such as a phone, a tablet or another computer: one device shows a 6-digit code and the other enters it. Pairing goes through an EOS lobby, so it works across networks.
- **Phones and small windows** get a compact layout: the missions open from the menu button, Activity opens as a sheet from the bottom, and the current step's button sits at the bottom of the screen.

  <div style={{display: "flex", flexWrap: "wrap", gap: "1rem"}}>
    <img src={require("@site/static/img/screenshots/phone_missions.png").default} width="260" alt="The mission list opened from the menu button on a phone" />
    <img src={require("@site/static/img/screenshots/ios_phone_mission.png").default} width="260" alt="The Talk over voice mission on an iPhone, with the step's button at the bottom" />
  </div>

- **Light and dark:** the button next to the progress count in the sidebar switches between System, Light and Dark.
- **Activity** on the right lists every call and every notification from both windows. **SDK log** adds the SDK's own log messages, with ids masked.
- **Setup check** in the top bar shows what this machine can run. Missions that need Developer Portal setup, the Epic overlay or the Epic Games Store still open and say what is missing.

Command-line options, passed after `--`:

| Option | Effect |
| --- | --- |
| `--devuser=<credential>` | Sign in with the Dev Auth Tool on `localhost:4545`. |
| `--deviceid=<name>` | Sign in with a device ID and this display name. |
| `--mission=<id>` | Open this mission at start, for example `host_lobby`. |
| `--anonymize` | Show "Player 1", "Player 2" instead of display names, for screenshots. |
| `--theme=light` or `--theme=dark` | Start in that theme instead of the saved one. |
| `--ui-scale=<n>` | Override the UI scale (points per pixel), for example to try the phone layout on a desktop. |
| `--eos-logs-stdout` | Also print the SDK's log to the terminal. |
