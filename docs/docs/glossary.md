# Glossary

The EOS terms these docs use. Epic's [Developer Portal introduction](https://dev.epicgames.com/docs/dev-portal/dev-portal-intro), [Product Settings, Sandbox, and Deployment](https://dev.epicgames.com/docs/dev-portal/product-management) and [Glossary](https://dev.epicgames.com/docs/glossary) pages cover them in full.

## Developer Portal

**Organization**: your studio's account in the [EOS Developer Portal](https://dev.epicgames.com/portal). It owns your products, and its members get access to them.

**Product**: one game in the Developer Portal. Its **product id** goes in `HCredentials.product_id`.

**Sandbox**: an environment of the product, used to keep development, testing and the released game apart. Every product has a public `Live` sandbox; `Dev` and `Stage` sandboxes can be added for your organization's own builds. The **sandbox id** goes in `HCredentials.sandbox_id`.

**Deployment**: a set of player data in a sandbox: unlocked achievements, stats, cloud saves, lobbies and sessions. A sandbox can have several deployments, for example one for playtests and one for the release, and they don't see each other's data. The **deployment id** goes in `HCredentials.deployment_id`.

**Client**: the credentials a copy of your game uses to talk to EOS, a **client id** and **client secret** (`HCredentials.client_id` and `client_secret`). The game ships them, so they are not a secret from players. A [dedicated server](./topics/dedicated-servers.md) uses a client of its own.

**Client policy**: what a client is allowed to do: which features and actions it can use, and whether a logged in player is required. A game's client gets the features the game uses; a server's client gets a trusted server policy. A call the policy doesn't allow fails. See Epic's [Client policies](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/client-and-client-policy/client-policy-guide).

**Trusted server policy**: a client policy for a game server you run, not for players: the `TrustedServer` policy type, or a custom one with **User is required** turned off. A server uses it to make calls without a logged in player, like creating sessions. Its client secret stays on the server and never ships with the game. See [Dedicated servers](./topics/dedicated-servers.md).

**Identity provider**: a service whose accounts can log in to your game, like Steam, PlayStation Network, Apple or your own OpenID provider. Each one is set up in the Developer Portal. See [External logins](./topics/external-logins.md).

**Epic Account Services application**: the settings for logging in with Epic accounts: the permissions the game asks players for and the clients that may ask. See [Log in with Epic accounts](./getting-started.md#6-optional-log-in-with-epic-accounts).

## Players and logins

**Epic Game Services**: the services every login can use: lobbies, sessions, P2P, cloud saves, achievements, stats and leaderboards. EOS logs players in to them through its Connect interface.

**Epic Account Services**: the services that need an Epic account: friends, presence, the social overlay, the store and user info. EOS logs players in to them through its Auth interface.

**Product user**: a player of your product, as Epic Game Services knows them. Its **product user id** (`HAuth.product_user_id`) is what lobbies, sessions, P2P and stats use. Every login gives one, also an anonymous one; `HAuth.is_logged_in()` tells whether there is one. Several external accounts can be linked to one product user.

**Epic account**: a player's account with Epic Games, the one they use in the Epic Games Store. Its **Epic account id** (`HAuth.epic_account_id`) is what friends and presence use. Only logins through Epic Account Services give one; `HAuth.has_epic_account()` tells whether there is one. After an Epic account login, `HAuth` also logs the player in to Epic Game Services, so they get a product user id too.

**Connect login**: a login to Epic Game Services with any credentials the Connect interface accepts: a device id, an Epic account, or an external account. `HAuth.login_anonymous_async()` and `HAuth.login_game_services_async()` make one.

**Auth login**: a login to Epic Account Services, which gives an Epic account. `HAuth.login_account_portal_async()`, `login_persistent_auth_async()`, `login_launcher_async()`, `login_devtool_async()` and `login_async()` make one.

**Device id**: an id EOS creates and stores for the user account of the device, used by the anonymous login. It keeps the same product user id on that device until `HAuth.delete_device_id_async()`.

**External account**: a player's account with an identity provider, like their Steam account. See [External logins](./topics/external-logins.md).

**Display name**: the name shown for a player. For an Epic account it is their Epic display name; for an anonymous login it is the name the game passed to `login_anonymous_async()`.

## Features

**Lobby**: a group of players who are together before or during a match. Every member sees the others and the lobby's attributes, one member owns it, and it can have a voice room. `HLobbies` creates and joins lobbies; see [Lobbies](./topics/lobbies.md).

**Session**: an advertised game, often one on a dedicated server, that players find by its attributes and connect to at its `host_address`. Use a lobby when players gather before a match, and a session to list games to join. `HSessions` creates and joins sessions; see [Sessions](./topics/sessions.md).

**P2P**: the EOS service that connects players directly, or through Epic's relays when a direct connection isn't possible, addressed by product user id. `HMultiplayer` uses it when the transport is EOS, and `HP2P` holds its settings; see [Multiplayer](./topics/multiplayer.md).

**Socket name**: the name of a P2P connection. Both players must use the same one to connect. `HMultiplayer` uses the `eosg/multiplayer/eos_socket_name` Project Setting (`EOSGGame` by default).

**Transport**: the network `HMultiplayer` plays over: ENet (IP addresses, handy during development) or EOS (P2P through a lobby). Set it with the `eosg/multiplayer/transport` Project Setting; see [Multiplayer](./topics/multiplayer.md).

**RTC**: Real Time Communication, EOS's voice chat. A lobby created with `rtc_room_enabled` has a voice room and a data channel; see [Voice and data](./topics/lobbies.md#voice-and-data).

**Presence**: what a player's friends see next to their name: online status, a rich text like "Racing in Margao", and join info. It needs an Epic account. `HPresence` sets and reads it; see [Presence](./topics/presence.md).

**Player Data Storage**: cloud files that belong to one player, which the game writes and reads for them, like save games. See [Cloud saves](./topics/cloud-saves.md).

**Title Storage**: read-only files that you upload in the Developer Portal for every player, like configuration or news. The game can only list and download them. See [Cloud saves](./topics/cloud-saves.md).

**Catalog item**: something a player can own in the Epic Games Store, like the game, a DLC or a pack of coins. Its id comes from the Developer Portal; `HEcom.owns_item_async()` checks ownership of one. See [Store](./topics/store.md).

**Offer**: how one or more catalog items are sold, with a title and a price. `HEcom.get_offers_async()` lists them, and `HEcom.checkout_async()` buys one.

**Entitlement**: a player's ownership of a catalog item, created when they buy it. A consumable one, like coins, is redeemed once the game has given its contents. See [Ownership, entitlements and checkout](./topics/store.md#ownership-entitlements-and-checkout).

## The plugin

**High-level API**: the `H*` autoloads and classes (`HAuth`, `HLobbies`, `HLobby`, ...). They wrap the EOS calls in async methods, signals and typed objects, report failures through `last_result` and `HPlatform.operation_failed`, and are what most games use. See the [High-level API reference](./heos-reference.md).

**Low-level API**: the `EOS.*` classes in `eos.gd`, close to one to one with the EOS C SDK: Options objects in, an `EOS.Result` or a Dictionary with a `result_code` out. Use it for what the high-level API doesn't cover; see [Features without a high-level class](./topics/low-level-features.md) and the [Low-level API reference](./api-reference.md).

**EOSGRequest**: what an async low-level call returns. `await request.completed` gives the call's result Dictionary. Some calls also emit `progressed` with results that aren't final, like the PIN of a login on another device.

**Notification**: an event the SDK sends without a call, like a lobby update or a received invite. The plugin subscribes to every notification when the platform is created and emits each one as a signal on `IEOS`, like `IEOS.lobby_interface_lobby_update_received`. The `H*` autoloads turn the ones they use into their own signals.

## Other terms

**Bucket id**: a string that groups lobbies or sessions for searches, like a game mode and region (`"deathmatch:eu"`). See [Lobbies](./topics/lobbies.md) and [Sessions](./topics/sessions.md).

**Dev Auth Tool**: a tool from the EOS SDK download that keeps Epic accounts logged in during development, so a game can log in without a browser. See [Test with two players](./topics/authentication.md#test-with-two-players).

**EOS bootstrapper**: the launcher a Windows game outside the Epic Games Store is started through, so the EOS overlay is installed. See [Initialization on Windows](./topics/initialization.md#initialization-on-windows).
