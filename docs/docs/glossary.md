# Glossary

The EOS terms these docs use. Epic's [Developer Portal introduction](https://dev.epicgames.com/docs/dev-portal/dev-portal-intro), [Product Settings, Sandbox, and Deployment](https://dev.epicgames.com/docs/dev-portal/product-management) and [Glossary](https://dev.epicgames.com/docs/glossary) pages cover them in full.

## Developer Portal

**Organization**: your studio's account in the [EOS Developer Portal](https://dev.epicgames.com/portal). It owns your products, and its members get access to them.

**Product**: one game in the Developer Portal. Its **product id** goes in `HCredentials.product_id`.

**Sandbox**: an environment of the product, used to keep development, testing and the released game apart. Every product has a public `Live` sandbox; `Dev` and `Stage` sandboxes can be added for your organization's own builds. The **sandbox id** goes in `HCredentials.sandbox_id`.

**Deployment**: a set of player data in a sandbox: unlocked achievements, stats, cloud saves, lobbies and sessions. A sandbox can have several deployments, for example one for playtests and one for the release, and they don't see each other's data. The **deployment id** goes in `HCredentials.deployment_id`.

**Client**: the credentials a copy of your game uses to talk to EOS, a **client id** and **client secret** (`HCredentials.client_id` and `client_secret`). The game ships them, so they are not a secret from players. A [dedicated server](./topics/dedicated-servers.md) uses a client of its own.

**Client policy**: what a client is allowed to do: which features and actions it can use, and whether a logged in player is required. A game's client gets the features the game uses; a server's client gets a trusted server policy. A call the policy doesn't allow fails. See Epic's [Client policies](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/client-and-client-policy/client-policy-guide).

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

## Other terms

**Bucket id**: a string that groups lobbies or sessions for searches, like a game mode and region (`"deathmatch:eu"`). See [Lobbies](./topics/lobbies.md) and [Sessions](./topics/sessions.md).

**Dev Auth Tool**: a tool from the EOS SDK download that keeps Epic accounts logged in during development, so a game can log in without a browser. See [Test with two players](./topics/authentication.md#test-with-two-players).

**EOS bootstrapper**: the launcher a Windows game outside the Epic Games Store is started through, so the EOS overlay is installed. See [Initialization on Windows](./topics/initialization.md#initialization-on-windows).
