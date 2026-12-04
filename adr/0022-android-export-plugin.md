# 22. Android export plugin

Status: Accepted

## Context

The EOS Android SDK is an AAR. Before this change, every Android export needed nine manual steps in the Gradle build template:

- Add the AAR and its AndroidX dependencies to `build.gradle`.
- Turn on core library desugaring. SDK 1.20's AAR metadata requires it, and Gradle fails the build without it.
- Add an `eos_login_protocol_scheme` string resource.
- Load `libEOSSDK.so` and call `EOSSDK.init` in `GodotApp.java`.
- Add the network permissions.

Godot moves files in that template between versions (`GodotApp.java` moved from `src/` to `src/main/java/` in 4.6). The steps drifted from the template, and the docs went out of date.

## Decision

`android_export_plugin.gd`, an `EditorExportPlugin` for Android, does the setup on every export. Where Godot has an API, the plugin uses it instead of editing the template:

- **Libraries:** `_get_android_libraries` returns the EOS AAR, and `_get_android_dependencies` returns its AndroidX libraries.
- **Permissions and plugin registration:** `_get_android_manifest_*` add the permissions and the `org.godotengine.plugin.v2.EOSG` meta-data.
- **SDK init:** that meta-data registers `EOSGAndroidPlugin`, a `GodotPlugin` copied next to `GodotApp.java`. It loads `libEOSSDK.so` and calls `EOSSDK.init` in `onMainCreate`, so `GodotApp.java` stays untouched.
- **Scheme resource:** written to `res/values/eosg.xml`, which the template already compiles. The Client ID comes from a new export option, `epic_online_services/client_id`.
- **Gradle build:** `_get_export_options_overrides` forces `gradle_build/use_gradle_build` on, because the AAR is only packaged by Gradle builds.

Desugaring has no API. The plugin inserts `coreLibraryDesugaringEnabled true` after `compileOptions {` and the `coreLibraryDesugaring` dependency after the top-level `dependencies {`, only when they are missing, and reports an error with the manual lines if either anchor is gone.

A template that still has the old manual setup (the AAR in `build.gradle` or `EOSSDK.init` in `GodotApp.java`) would package the SDK twice. The plugin reports an error and asks the user to reinstall the template instead of trying to undo the edits.

## Consequences

- Exporting for Android is: install the build template, set the Client ID, export.
- The plugin owns `res/values/eosg.xml` and `EOSGAndroidPlugin.java` in the build directory and rewrites them on every export.
- A Godot release that renames `compileOptions` or the top-level `dependencies` block in `build.gradle`, or moves `GodotApp.java` again, needs a plugin update. The error message names what is missing.
- Projects set up by hand for an older version must reinstall the Android build template once.
