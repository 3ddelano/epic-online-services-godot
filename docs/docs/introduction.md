# Introduction

Epic Online Services Godot (EOSG) is the easiest way to integrate Epic Online Services into your Godot project.

The plugin supports the following platforms:

- Windows x64
- Linux x64/arm64
- Android x64/arm64 (requires Godot 4.5+)
- MacOS universal
- iOS arm64 (iPhone/simulator)

The plugin requires Godot 4.2 or newer, except on Android, which requires Godot 4.5 or newer.

The plugin gives you two ways to use Epic Online Services:

1. The high-level API (recommended)
2. The low-level API

### High-level API (recommended)

The high-level API provides easy-to-use methods and signals to interact with EOS, making it ideal for beginners. It hides many of the complexities of the EOS SDK while giving access to its core features. See the [high-level API reference](./heos-reference.md) for its autoloads (`HPlatform`, `HAuth`, `HLobbies`, ...) and classes.

### Low-level API

The low-level API gives direct access to the Epic Online Services SDK through the `EOS` and `IEOS` classes, close to one to one with the SDK's C functions. It is not recommended for beginners, but it gives you all of the SDK. See the [low-level API reference](./api-reference.md).

## Next steps

- To start using the plugin, follow the [Installation](/docs/installation) guide, then [Getting started](/docs/getting-started).
- Check out the [Games Showcase](/showcase).
