# 33. Account Portal login on iOS

Status: Accepted

## Context

On iOS the EOS SDK shows the Account Portal login in an `ASWebAuthenticationSession`. `EOS_Auth_Login` needs `EOS_Auth_Credentials.SystemAuthCredentialsOptions` to point at an `EOS_IOS_Auth_CredentialsOptions` whose `PresentationContextProviding` is an object that implements `ASWebAuthenticationPresentationContextProviding` (Epic's [EOS SDK for iOS](https://dev.epicgames.com/docs/epic-online-services/platforms/i-os) page, and `eos_ios.h`). The SDK releases that object with `CFBridgingRelease()` once it uses it. The field was left `NULL`, and the iOS SDK library has an invalid parameter message for a login without it (`SystemAuthCredentialsOptions reason: Must be set`). `EOS_Auth_Login` is generated (`adr/0009-generated-bindings.md`), and `eos.gd` has no way to pass an Objective-C object.

## Decision

- The generator has a `native` spec key: a `void*` field of a struct option set from a hand-written `eosg_*` C++ function with no arguments. The Auth spec sets `Credentials.SystemAuthCredentialsOptions` from `eosg_system_auth_credentials_options()`, declared in `src/eosg_system_auth.h`, which `ieos.h` includes.
- On every platform except iOS the header defines the function inline to return `NULL`, as before. On iOS, `src/ios/eosg_system_auth.mm` (compiled only for iOS by `SConstruct`) returns a static `EOS_IOS_Auth_CredentialsOptions` whose provider is one shared `EOSGPresentationContextProvider`, retained again with `CFBridgingRetain()` for each call, so the SDK's release never frees it. The provider returns the key window of the app's window scenes, else the first window, else the app delegate's window, so it works with and without a scene manifest (Godot 4.7 has one, 4.2 doesn't).
- The options are passed for every Auth login, not only the Account Portal one, so persistent and exchange code logins that may end in the Account Portal have them too. A login that doesn't use them leaves one extra retain on the shared provider, which lives as long as the app anyway.
- `export_plugin.gd` adds the `eos.<client id>` URL scheme to the iOS `Info.plist` with `add_ios_plist_content()`, from an `epic_online_services/client_id` export option, the same option the Android export plugin uses (`adr/0022-android-export-plugin.md`). `ASWebAuthenticationSession` receives its callback without a registered scheme, so the scheme matches Android and is left out, with a warning, when the client id is empty or the preset's own plist content already has `CFBundleURLTypes`, since a second key would replace the game's.

## Consequences

- iOS builds compile one Objective-C++ file and link UIKit, Foundation and CoreFoundation in addition to AuthenticationServices.
- Universal Links (`AccountPortalRedirectURL`, `EOS_IOS_Auth_HandleRedirectURL`) and the background snapshot view are not supported; the options leave them zero, which the SDK treats as unset.
- Nothing here runs outside iOS. On an iPhone and in the simulator the sheet opens over the game and closing it returns `Canceled`; a finished sign-in isn't tested yet.
- `SConstruct` sets godot-cpp's `ios_min_version` to 15.0 unless the build passes another one, so the compiler targets the same iOS version as the linker (`IPHONEOS_DEPLOYMENT_TARGET`). With godot-cpp's default of 12.0, `src/ios/eosg_system_auth.mm` gets availability warnings for the scene APIs, which exist since iOS 13.
- The scheme is written in lower case. The SDK's redirect URI keeps the client id's case; iOS compares URL schemes without case, so both match.
