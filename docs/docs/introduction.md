# Introduction

Epic Online Services Godot (EOSG) is the easiest way to integrate Epic Online Services into your Godot project.

The plugin supports the following platforms:

- Windows x64
- Linux x64/arm64
- Android x64/arm64 (requires Godot 4.5+)
- MacOS universal
- iOS arm64 (iPhone/simulator)

The plugin requires Godot 4.2 or newer, except on Android, which requires Godot 4.5 or newer.

This plugin has two main ways in which you can interact with Epic Online Services:

1. High Level EOS (Recommended)
2. GDExtension EOS


### High Level EOS (Recommended)

The High Level Epic Online Services provides easy-to-use methods and signals to interact with EOS, making it ideal for beginners. This simplified API abstracts away many of the complexities of the EOS SDK while providing access to its core functionality. See the [high-level API reference](./heos-reference.md) for its autoloads (`HPlatform`, `HAuth`, `HLobbies`, ...) and classes.


### GDExtension EOS

The GDExtension EOS provides low-level access to the Epic Online Services SDK. This interface is not recommended for beginners but gives you full access to the underlying EOS functionality through the `EOS` and `IEOS` classes in Godot. See the [low-level API reference](./api-reference.md).

<br></br>

Here's the next steps;

- To get started with using the plugin, check out the [Installation](/docs/installation) guide, then [Getting started](/docs/getting-started).
- Checkout the [Games Showcase](/showcase)