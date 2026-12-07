# Exporting and shipping

What the plugin adds to an exported game on each platform, and what to check before you ship. Export as usual with **Project > Export** and Godot's [Exporting projects](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html) guide; the plugin's export plugins run on every export.

## Every platform

- **Credentials ship with the game.** The `eosg/credentials/*` Project Settings, including the client secret and encryption key, are stored in `project.godot` and exported with it, like any value in a script. That is expected for a game's client; set up its client policy to allow only what the game needs, and never ship a [dedicated server](./dedicated-servers.md)'s client. See [Credentials in Project Settings](./initialization.md#credentials-in-project-settings).
- **Use the release libraries for a release build.** `eosg.gdextension` names a debug and a release library for each platform. A release zip of the plugin has both; a plugin you built yourself has only the targets you built. Without the release library, a release export fails with `GDExtension: Failed to copy shared object`, and the files it leaves behind can't load the plugin.
- **Supported targets**: Windows x86_64, Linux x86_64 and arm64, macOS, iOS arm64, and Android arm64 and x86_64 (Godot 4.5 or newer), as listed in `eosg.gdextension`.
- **Features differ per platform.** Some EOS interfaces exist only on some platforms, like Mods on Windows and macOS. Check `HPlatform.is_interface_available()` before showing such a feature; see [Features without a high-level class](./low-level-features.md).
- **Run the exported game once** with the same login you ship, before uploading it. [Troubleshooting](./troubleshooting.md) lists the errors a missing library or a stale class cache prints.

## Windows

The export puts the plugin's `libeosg` library, `EOSSDK-Win64-Shipping.dll` and `xaudio2_9redist.dll` next to the game's `.exe`. Keep them there when you package the game.

Outside the Epic Games Store, the Account Portal login, Epic account logins through an external account and the social overlay need the EOS overlay, which a game gets when it is started through the EOS bootstrapper. Things to check before you ship:

- The bootstrapper and its `.ini` are generated for your exported `.exe` and ship with the game, and your store or launcher starts the bootstrapper instead of the `.exe`. Follow [Initialization on Windows](./initialization.md#initialization-on-windows) and Epic's [Redistributable Installer](https://dev.epicgames.com/docs/epic-online-services/accounts-and-social/crossplay/redistributable-installer) guide, which also covers installing the EOS redistributable.
- A game that uses Easy Anti-Cheat is started through the anti-cheat bootstrapper instead; see Epic's [Using anti-cheat](https://dev.epicgames.com/docs/game-services/anti-cheat/using-anti-cheat).
- A game sold in the Epic Games Store is started by the Epic Games Launcher, which provides the overlay.

## Linux

The export puts `libeosg.linux.<target>.x86_64.so` and `libEOSSDK-Linux-Shipping.so` next to the game's executable (`libEOSSDK-LinuxArm64-Shipping.so` for arm64). The game finds them there when it is started from its folder; keep them next to the executable when you package it.

## macOS

The plugin's macOS library is a framework, `bin/macos/libeosg.macos.<target>.framework`, with an `Info.plist` and the EOS SDK's `libEOSSDK-Mac-Shipping.dylib` inside it. The plugin's library loads the dylib from its own folder, so the export puts only the framework in the app's `Contents/Frameworks`. The plugin's library is built for macOS 10.13 and newer on Intel Macs, and macOS 11 and newer on Apple silicon, like Godot itself. A build on a Mac signs the framework ad hoc. We have exported the sample with ad-hoc signing and run it on an Apple silicon Mac with macOS 26, but haven't notarized it or run it on an older macOS, so treat this as a list of things to check:

- Open the exported `.app` (**Show Package Contents**) and check that the framework and the `libEOSSDK-Mac-Shipping.dylib` inside it are there, then start the app from a Mac other than the one you built on.
- A game you distribute outside the Mac App Store has to be signed with a Developer ID and notarized, or macOS blocks it. Godot's [Exporting for macOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html) page covers signing and notarizing from the export dialog, and recommends the **Disable Library Validation** entitlement for games that use GDExtension add-ons like this one.
- After signing, check that every library in the bundle is signed: `codesign --verify --deep --strict --verbose=2 YourGame.app`. Apple's [Notarizing macOS software before distribution](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) explains what notarization requires.
- Godot's [Running Godot apps on macOS](https://docs.godotengine.org/en/stable/tutorials/export/running_on_macos.html) page explains what players see for an app that isn't signed or notarized, and how the quarantine attribute affects it.
- Epic's [EOS SDK for Mac](https://dev.epicgames.com/docs/epic-online-services/platforms/mac) page lists the macOS versions the SDK supports.

## iOS

The iOS export writes an Xcode project, which you build and sign in Xcode on a Mac, as Godot's [Exporting for iOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html) page describes. The plugin's iOS libraries are xcframeworks for arm64 devices and the arm64 simulator, and `eosg.gdextension` adds `EOSSDK.xcframework` and `libgodot-cpp` to the export. The plugin's library is built for iOS 15 and links Apple's `AuthenticationServices` framework, which the EOS SDK uses for logins. Set **Min iOS Version** (`application/min_ios_version`) in the iOS export preset to 15.0 or higher; with a lower value Xcode warns that the plugin's libraries were built for a newer iOS.

For the Account Portal login, the plugin sets up what Epic's [EOS SDK for iOS](https://dev.epicgames.com/docs/epic-online-services/platforms/i-os) page describes, plus the URL scheme the Android export adds:

- Every `EOS.Auth.AuthInterface.login()` on iOS, which `HAuth` uses, passes `EOS_IOS_Auth_CredentialsOptions` with a presentation context provider that returns the game's key window, so the SDK knows where to show the login.
- The export adds the `eos.<client id>` URL scheme to the app's `Info.plist`, in lower case. The SDK's redirect keeps the Client ID's case, which works because iOS compares URL schemes without case. Set **Client ID** under **Epic Online Services** in the iOS export preset to your product's Client ID; the export dialog warns while it is empty, and the export then leaves the scheme out. If the preset's **Additional Plist Content** has its own `CFBundleURLTypes`, the export doesn't add a second one: add `eos.<client id>` to your `CFBundleURLSchemes` there.

We have built the exported sample in Xcode and run it in the iOS simulator and on an iPhone: the Account Portal login shows Epic's sign-in sheet over the game and returns `EOS.Result.Canceled` when it is closed, and in the simulator the anonymous login works. A finished Epic sign-in isn't tested yet, so check these:

- The project builds in Xcode and links `EOSSDK.xcframework`. [Initialization on iOS](./initialization.md#initialization-on-ios) notes an error during the export from Godot that doesn't stop the Xcode build.
- The Account Portal login returns to the game after you sign in. If Epic's page says "Invalid Client", check in the Developer Portal that the client is linked to your Epic Account Services application. Until you have tried it, you can use a login that doesn't open a browser, like the anonymous login or an [external login](./external-logins.md).
- On a Mac with Apple silicon, the iOS simulator needs an arm64 simulator slice in Godot's iOS export template. The Godot 4.7 template's simulator library is x86_64 only, so its Xcode build fails with `Undefined symbols ... _main` for the arm64 simulator; test on a device, or build the template from Godot's source.
- Epic's page also lists the iOS versions and devices the SDK supports.

## Android

The plugin's Android export plugin sets up the Gradle build the EOS SDK needs on every export: the SDK library, its dependencies, core library desugaring, the `eos.<client id>` URL scheme for the Account Portal login, a small Android plugin that starts the SDK, and the network permissions. Install the Android build template and set the **Client ID** under **Epic Online Services** in the export preset; see [Initialization on Android](./initialization.md#initialization-on-android).

- Android needs Godot 4.5 or newer and a minimum SDK of 23; the export dialog warns below that.
- The plugin's Android libraries are linked with 16 KB page alignment, which Google Play requires.
- [Troubleshooting](./troubleshooting.md#android-export-fails) lists the export errors and their fixes.

## Reference

- [Initialization](./initialization.md) for each platform's setup
- [Dedicated servers](./dedicated-servers.md) for exporting a server build
